-- COMBATE: todo dano do jogo passa por aqui, sempre calculado no servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartilhado.Config)
local Remotos = require(script.Parent.Remotos)
local Combate = {}

export type Alvo = {
	modelo: Model, hum: Humanoid, raiz: BasePart, raio: number,
	tipo: string, -- "jogador" ou "inimigo"
	zona: any, -- número do mundo ou "arena"
	jogador: Player?, evolucao: any?,
	danoBase: number, velocidade: number,
	invulneravelAte: number, lentoAte: number, atordoadoAte: number,
	queimaAte: number, queimaDano: number, queimaPor: Alvo?, proximaQueima: number,
	ultimoDano: number, morto: boolean,
	aoMorrer: (Alvo?) -> (), aoSofrer: ((Alvo?, number) -> ())?,
}

Combate.alvos = {} :: { [Model]: Alvo }
Combate.pvpLigado = false
local contadorProjetil = 0

function Combate.registrar(info: any): Alvo
	info.invulneravelAte = info.invulneravelAte or 0
	info.lentoAte, info.atordoadoAte, info.queimaAte = 0, 0, 0
	info.queimaDano, info.proximaQueima, info.ultimoDano = 0, 0, 0
	info.morto = false
	Combate.alvos[info.modelo] = info
	return info
end

function Combate.remover(alvo: Alvo)
	alvo.morto = true
	Combate.alvos[alvo.modelo] = nil
end

function Combate.podeAtacar(a: Alvo, b: Alvo): boolean
	if a == b or a.morto or b.morto or a.zona ~= b.zona then
		return false
	end
	if a.tipo ~= b.tipo then
		return true
	end
	return a.tipo == "jogador" and a.zona == "arena" and Combate.pvpLigado
end

-- Envia o efeito só para quem está perto
function Combate.efeito(tipo: string, posicao: Vector3, dados: any?)
	for _, alvo in Combate.alvos do
		if alvo.jogador and (alvo.raiz.Position - posicao).Magnitude < 350 then
			Remotos.Efeito:FireClient(alvo.jogador, tipo, posicao, dados or {})
		end
	end
end

function Combate.dano(vitima: Alvo, quantidade: number, autor: Alvo?, semPassiva: boolean?): boolean
	local agora = os.clock()
	if vitima.morto or agora < vitima.invulneravelAte then
		return false
	end
	quantidade = math.max(1, math.floor(quantidade * (0.9 + math.random() * 0.2)))
	vitima.ultimoDano = agora
	local efetivo = math.min(quantidade, vitima.hum.Health)
	if vitima.aoSofrer then
		vitima.aoSofrer(autor, efetivo)
	end
	Combate.efeito("numero", vitima.raiz.Position + Vector3.new(0, vitima.raio + 1, 0), { valor = quantidade, inimigo = vitima.tipo == "inimigo" })

	-- Passivas da linhagem
	if autor and not semPassiva and autor.evolucao then
		local l = autor.evolucao.linhagem
		if l == "fogo" then
			vitima.queimaAte = agora + 3
			vitima.queimaDano = autor.danoBase * 0.15
			vitima.queimaPor = autor
			vitima.proximaQueima = math.max(vitima.proximaQueima, agora + 1)
		elseif l == "gelo" then
			vitima.lentoAte = agora + 2
		elseif l == "sombra" and not autor.morto then
			autor.hum.Health = math.min(autor.hum.MaxHealth, autor.hum.Health + efetivo * 0.12)
		end
	end

	if vitima.hum.Health - quantidade <= 0 then
		Combate.remover(vitima)
		vitima.aoMorrer(autor)
		return true
	end
	vitima.hum.Health -= quantidade
	return false
end

function Combate.alvosNaArea(autor: Alvo, centro: Vector3, raio: number): { Alvo }
	local lista = {}
	for _, alvo in Combate.alvos do
		if Combate.podeAtacar(autor, alvo) then
			local d = alvo.raiz.Position - centro
			if Vector3.new(d.X, 0, d.Z).Magnitude <= raio + alvo.raio and math.abs(d.Y) < raio + alvo.raio + 12 then
				table.insert(lista, alvo)
			end
		end
	end
	return lista
end

local function direcaoPlana(v: Vector3): Vector3
	local p = Vector3.new(v.X, 0, v.Z)
	return if p.Magnitude > 0.01 then p.Unit else Vector3.new(0, 0, -1)
end

local function animar(alvo: Alvo, qual: string)
	alvo.modelo:SetAttribute("Golpe", qual)
	alvo.modelo:SetAttribute("GolpeN", ((alvo.modelo:GetAttribute("GolpeN") or 0) :: number) + 1)
end
Combate.animar = animar

function Combate.lancarProjetil(autor: Alvo, direcao: Vector3, alcance: number, raio: number, dano: number, cor: Color3)
	contadorProjetil += 1
	local id = contadorProjetil
	local velocidade = 110
	local origem = autor.raiz.Position
	Combate.efeito("projetil", origem, { id = id, direcao = direcao, velocidade = velocidade, duracao = alcance / velocidade, raio = raio, cor = cor })
	task.spawn(function()
		local andou = 0
		while andou < alcance do
			andou += velocidade * task.wait(0.05)
			local pos = origem + direcao * math.min(andou, alcance)
			if #Combate.alvosNaArea(autor, pos, raio) > 0 then
				Combate.efeito("explosao", pos, { id = id, raio = raio * 2.2, cor = cor })
				for _, alvo in Combate.alvosNaArea(autor, pos, raio * 2.2) do
					Combate.dano(alvo, dano, autor)
				end
				return
			end
		end
	end)
end

-- HABILIDADES DOS JOGADORES --------------------------------------------------
local executar: { [string]: (Alvo, any, number, Color3) -> () } = {}

executar.golpe = function(autor, hab, escala, cor)
	local frente = direcaoPlana(autor.raiz.CFrame.LookVector)
	local alcance = hab.alcance + escala * 2.2
	Combate.efeito("golpe", autor.raiz.Position + frente * alcance * 0.6, { raio = alcance * 0.5, cor = cor })
	for _, alvo in Combate.alvosNaArea(autor, autor.raiz.Position, alcance) do
		local d = direcaoPlana(alvo.raiz.Position - autor.raiz.Position)
		if d:Dot(frente) > -0.1 then
			Combate.dano(alvo, autor.danoBase * hab.dano, autor)
		end
	end
end

executar.investida = function(autor, hab, escala, cor)
	local frente = direcaoPlana(autor.raiz.CFrame.LookVector)
	local origem = autor.raiz.Position
	local alcance = hab.alcance + escala * 3
	if autor.jogador then
		-- o cliente é dono da física do próprio corpo, então ele faz o impulso
		Remotos.Efeito:FireClient(autor.jogador, "impulso", origem, { direcao = frente, velocidade = alcance / 0.25, duracao = 0.25 })
	end
	Combate.efeito("rastro", origem, { direcao = frente, alcance = alcance, raio = escala, cor = cor })
	local atingidos = {}
	for passo = 0, 4 do
		for _, alvo in Combate.alvosNaArea(autor, origem + frente * alcance * passo / 4, 3 + escala * 1.5) do
			atingidos[alvo] = true
		end
	end
	for alvo in atingidos do
		Combate.dano(alvo, autor.danoBase * hab.dano, autor)
	end
end

executar.pisao = function(autor, hab, escala, cor)
	local raio = hab.alcance + escala * 3
	Combate.efeito("onda", autor.raiz.Position, { raio = raio, cor = cor })
	for _, alvo in Combate.alvosNaArea(autor, autor.raiz.Position, raio) do
		alvo.atordoadoAte = os.clock() + 0.6
		Combate.dano(alvo, autor.danoBase * hab.dano, autor)
	end
end

executar.disparo = function(autor, hab, escala, cor)
	-- mira automática no alvo mais próximo à frente
	local frente = direcaoPlana(autor.raiz.CFrame.LookVector)
	local direcao, melhor = frente, math.huge
	for _, alvo in Combate.alvosNaArea(autor, autor.raiz.Position, hab.alcance) do
		local v = alvo.raiz.Position - autor.raiz.Position
		if direcaoPlana(v):Dot(frente) > 0.5 and v.Magnitude < melhor and v.Magnitude > 0.1 then
			melhor, direcao = v.Magnitude, v.Unit
		end
	end
	Combate.lancarProjetil(autor, direcao, hab.alcance, 1.5 + escala * 0.7, autor.danoBase * hab.dano, cor)
end

executar.rugido = function(autor, hab, escala, cor)
	local raio = hab.alcance + escala * 4
	Combate.efeito("rugido", autor.raiz.Position, { raio = raio, cor = cor })
	autor.hum.Health = math.min(autor.hum.MaxHealth, autor.hum.Health + autor.hum.MaxHealth * 0.2)
	for _, alvo in Combate.alvosNaArea(autor, autor.raiz.Position, raio) do
		alvo.atordoadoAte = os.clock() + (if alvo.tipo == "jogador" then 1 else 2)
		Combate.dano(alvo, autor.danoBase * hab.dano, autor)
	end
end

executar.cataclismo = function(autor, hab, escala, cor)
	local raio = hab.alcance + escala * 3
	local centro = autor.raiz.Position
	Combate.efeito("cataclismo", centro, { raio = raio, cor = cor })
	task.spawn(function()
		for _ = 1, 4 do
			task.wait(0.5)
			if autor.morto then
				return
			end
			for _, alvo in Combate.alvosNaArea(autor, centro, raio) do
				Combate.dano(alvo, autor.danoBase * hab.dano, autor)
			end
		end
	end)
end

function Combate.usarHabilidade(autor: Alvo, id: string, recargas: { [string]: number }): boolean
	local hab = Config.habilidades[id]
	local evo = autor.evolucao
	local agora = os.clock()
	if not hab or not evo or autor.morto or evo.estagio < hab.estagio then
		return false
	end
	if agora < autor.atordoadoAte or agora < (recargas[id] or 0) then
		return false
	end
	recargas[id] = agora + hab.recarga * 0.92 -- pequena folga para a internet do jogador
	animar(autor, id)
	local cor = if evo.linhagem then Config.linhagens[evo.linhagem].cor else evo.visual.brilho
	executar[id](autor, hab, evo.escala, cor)
	return true
end

-- Atualiza lentidão, atordoamento e queimadura
function Combate.atualizar()
	local agora = os.clock()
	for _, alvo in table.clone(Combate.alvos :: any) do
		if alvo.morto then
			continue
		end
		local v = alvo.velocidade
		if agora < alvo.atordoadoAte then
			v = 0
		elseif agora < alvo.lentoAte then
			v *= 0.55
		end
		if alvo.hum.WalkSpeed ~= v then
			alvo.hum.WalkSpeed = v
		end
		if agora < alvo.queimaAte and agora >= alvo.proximaQueima then
			alvo.proximaQueima = agora + 1
			Combate.dano(alvo, alvo.queimaDano, alvo.queimaPor, true)
		end
	end
end

return Combate
