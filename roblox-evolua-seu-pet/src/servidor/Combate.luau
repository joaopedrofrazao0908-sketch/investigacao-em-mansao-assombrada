-- COMBATE: todo dano do jogo passa por aqui, sempre calculado no servidor.
-- O servidor guarda só a posição de cada lutador; o cliente desenha o movimento suave.
local CollectionService = game:GetService("CollectionService")
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Pets = require(Compartilhado.Pets)
local Remotos = require(script.Parent.Remotos)
local Combate = {}

export type Lutador = {
	tipo: string, -- "pet", "inimigo" ou "jogador"
	zona: any, -- número do mundo ou "arena"
	sessao: any?, -- dono (pets e jogadores)
	modelo: Model?, hum: Humanoid?,
	pos: Vector3, altura: number, raio: number,
	vida: number, vidaMax: number, dano: number, velocidade: number, elemento: string?,
	morto: boolean, invulneravelAte: number, lentoAte: number, atordoadoAte: number,
	queimaAte: number, queimaDano: number, queimaPor: Lutador?, proximaQueima: number, ultimoDano: number,
	aoMorrer: ((Lutador?) -> ())?, aoSofrer: ((Lutador?, number) -> ())?,
}

Combate.lutadores = {} :: { [Lutador]: boolean }
Combate.pvpLigado = false
local contadorProjetil = 0

function Combate.registrar(info: any): Lutador
	info.invulneravelAte = info.invulneravelAte or 0
	info.lentoAte, info.atordoadoAte, info.queimaAte = 0, 0, 0
	info.queimaDano, info.proximaQueima, info.ultimoDano = 0, 0, 0
	info.morto = false
	Combate.lutadores[info] = true
	if info.modelo then
		info.modelo:SetAttribute("Vida", info.vida)
		info.modelo:SetAttribute("VidaMax", info.vidaMax)
		info.modelo:SetAttribute("Pos", info.pos)
		CollectionService:AddTag(info.modelo, "Criatura")
	end
	return info
end

function Combate.remover(l: Lutador)
	l.morto = true
	Combate.lutadores[l] = nil
end

function Combate.definirVida(l: Lutador, vida: number)
	l.vida = math.clamp(vida, 0, l.vidaMax)
	if l.modelo then
		l.modelo:SetAttribute("Vida", math.ceil(l.vida))
		l.modelo:SetAttribute("VidaMax", l.vidaMax)
	end
end

function Combate.podeAtacar(a: Lutador, b: Lutador): boolean
	if a == b or a.morto or b.morto or a.zona ~= b.zona then
		return false
	end
	if a.tipo == "inimigo" then
		return b.tipo ~= "inimigo"
	end
	if b.tipo == "inimigo" then
		return true
	end
	return a.zona == "arena" and Combate.pvpLigado and b.tipo == "pet" and a.sessao ~= b.sessao
end

function Combate.centro(l: Lutador): Vector3
	return l.pos + Vector3.new(0, l.altura, 0)
end

-- Envia o efeito só para quem está perto
function Combate.efeito(tipo: string, posicao: Vector3, dados: any?)
	for l in Combate.lutadores do
		if l.tipo == "jogador" and (l.pos - posicao).Magnitude < 300 then
			Remotos.Efeito:FireClient(l.sessao.jogador, tipo, posicao, dados or {})
		end
	end
end

function Combate.animar(l: Lutador, qual: string)
	if l.modelo then
		l.modelo:SetAttribute("Golpe", qual)
		l.modelo:SetAttribute("GolpeN", ((l.modelo:GetAttribute("GolpeN") or 0) :: number) + 1)
	end
end

local function curarTime(autor: Lutador, quanto: number)
	local pior: Lutador?
	for l in Combate.lutadores do
		if l.tipo == "pet" and l.sessao == autor.sessao and l.vida < l.vidaMax and (not pior or l.vida / l.vidaMax < pior.vida / pior.vidaMax) then
			pior = l
		end
	end
	if pior then
		Combate.definirVida(pior, pior.vida + quanto)
	end
end

function Combate.dano(vitima: Lutador, quantidade: number, autor: Lutador?, semEfeito: boolean?): boolean
	local agora = os.clock()
	if vitima.morto or agora < vitima.invulneravelAte then
		return false
	end
	-- o personagem do jogador perde uma parte fixa da vida: o perigo é igual em todos os mundos
	if vitima.tipo == "jogador" then
		vitima.ultimoDano = agora
		local hum = vitima.hum
		if hum and hum.Health > 0 then
			hum.Health = math.max(0, hum.Health - hum.MaxHealth * (if semEfeito then 0.3 else 0.12))
		end
		return false
	end

	quantidade *= 0.9 + math.random() * 0.2
	local critico = false
	if autor and autor.elemento and not semEfeito then
		if autor.elemento == "trevas" and vitima.vida < vitima.vidaMax * 0.4 then
			quantidade *= 1.4
		elseif autor.elemento == "luz" and math.random() < 0.2 then
			quantidade *= 2
			critico = true
		elseif autor.elemento == "fogo" then
			vitima.queimaAte = agora + 3
			vitima.queimaDano = autor.dano * 0.15
			vitima.queimaPor = autor
			vitima.proximaQueima = math.max(vitima.proximaQueima, agora + 1)
		elseif autor.elemento == "gelo" then
			vitima.lentoAte = math.max(vitima.lentoAte, agora + 2)
		end
	end
	quantidade = math.max(1, math.floor(quantidade))
	vitima.ultimoDano = agora
	local efetivo = math.min(quantidade, vitima.vida)
	if autor and autor.elemento == "natureza" and autor.tipo == "pet" and not semEfeito then
		curarTime(autor, efetivo * 0.15)
	end
	if vitima.aoSofrer then
		vitima.aoSofrer(autor, efetivo)
	end
	Combate.efeito("numero", Combate.centro(vitima) + Vector3.new(0, vitima.raio + 1, 0), { valor = quantidade, inimigo = vitima.tipo == "inimigo", critico = critico })
	Combate.definirVida(vitima, vitima.vida - quantidade)
	if vitima.vida <= 0 then
		Combate.remover(vitima)
		if vitima.aoMorrer then
			vitima.aoMorrer(autor)
		end
		return true
	end
	return false
end

function Combate.alvosNaArea(autor: Lutador, centro: Vector3, raio: number): { Lutador }
	local lista = {}
	for l in Combate.lutadores do
		if Combate.podeAtacar(autor, l) then
			local d = l.pos - centro
			if Vector3.new(d.X, 0, d.Z).Magnitude <= raio + l.raio and l.pos.Y < 14 then
				table.insert(lista, l)
			end
		end
	end
	return lista
end

function Combate.maisPerto(autor: Lutador, centro: Vector3, raio: number): Lutador?
	local melhor, menor = nil, raio
	for l in Combate.lutadores do
		if Combate.podeAtacar(autor, l) then
			local d = l.pos - centro
			local dist = Vector3.new(d.X, 0, d.Z).Magnitude - l.raio
			if dist < menor then
				melhor, menor = l, dist
			end
		end
	end
	return melhor
end

function Combate.plano(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Anda em linha reta até o destino. Devolve a distância que ainda falta.
function Combate.mover(l: Lutador, destino: Vector3, dt: number, velocidade: number?): number
	local d = Combate.plano(destino - l.pos)
	local falta = d.Magnitude
	local agora = os.clock()
	if agora < l.atordoadoAte then
		return falta
	end
	local passo = (velocidade or l.velocidade) * dt * (if agora < l.lentoAte then 0.5 else 1)
	if falta > 0.3 then
		l.pos = Combate.plano(l.pos) + d.Unit * math.min(passo, falta)
		if l.modelo then
			l.modelo:SetAttribute("Pos", l.pos)
		end
	end
	return math.max(0, falta - passo)
end

function Combate.olhar(l: Lutador, ponto: Vector3)
	if l.modelo then
		l.modelo:SetAttribute("Olhar", Combate.plano(ponto))
	end
end

function Combate.lancarProjetil(autor: Lutador, alvo: Vector3, alcance: number, raio: number, dano: number, cor: Color3, area: number?)
	local d = Combate.plano(alvo - autor.pos)
	if d.Magnitude < 0.1 then
		d = Vector3.new(0, 0, -1)
	end
	contadorProjetil += 1
	local id = contadorProjetil
	local velocidade = 90
	local origem = autor.pos + Vector3.new(0, math.max(1.5, autor.altura), 0)
	Combate.efeito("projetil", origem, { id = id, direcao = d.Unit, velocidade = velocidade, duracao = alcance / velocidade, raio = raio, cor = cor })
	task.spawn(function()
		local andou = 0
		while andou < alcance do
			andou += velocidade * task.wait(0.05)
			local pos = origem + d.Unit * math.min(andou, alcance)
			if #Combate.alvosNaArea(autor, pos, raio) > 0 then
				local estouro = area or raio * 2
				Combate.efeito("explosao", pos, { id = id, raio = estouro, cor = cor })
				for _, l in Combate.alvosNaArea(autor, pos, estouro) do
					Combate.dano(l, dano, autor)
				end
				return
			end
		end
	end)
end

-- HABILIDADE ESPECIAL DO PET ---------------------------------------------------
function Combate.habilidade(autor: Lutador, tipoCorpo: string, alvo: Lutador?)
	local h = Pets.habilidades[tipoCorpo]
	local cor = Pets.elementos[autor.elemento :: string].cor
	local tam = 1 + autor.raio * 0.25
	Combate.animar(autor, "especial")
	if h.escudo then
		for l in table.clone(Combate.lutadores) do
			if l.sessao == autor.sessao and l.tipo == "pet" then
				l.invulneravelAte = os.clock() + h.escudo
				Combate.definirVida(l, l.vida + l.vidaMax * h.cura)
				Combate.efeito("escudo", l.pos, { raio = l.raio * 2 + 1, altura = l.altura, duracao = h.escudo, cor = cor })
			end
		end
		return
	end
	if not alvo then
		return
	end
	if h.projetil then
		Combate.lancarProjetil(autor, alvo.pos, 90, 2 * tam, autor.dano * h.dano, cor, h.raio * tam)
		return
	end
	local raio = h.raio * tam
	task.spawn(function()
		for golpe = 1, h.golpes or 1 do
			if autor.morto then
				return
			end
			local centro = if alvo.morto then autor.pos else alvo.pos
			Combate.efeito(if golpe == 1 then "onda" else "golpe", centro + Vector3.new(0, 1, 0), { raio = raio, cor = cor })
			local agora = os.clock()
			for _, l in Combate.alvosNaArea(autor, centro, raio) do
				if h.atordoa then
					l.atordoadoAte = agora + h.atordoa * (if l.tipo == "pet" then 0.5 else 1)
				end
				if h.lento then
					l.lentoAte = agora + h.lento
				end
				if h.veneno then
					l.queimaAte, l.queimaDano, l.queimaPor = agora + h.veneno, autor.dano * 0.8, autor
				end
				Combate.dano(l, autor.dano * h.dano, autor)
			end
			task.wait(0.4)
		end
	end)
end

-- Queimadura e veneno
function Combate.atualizar()
	local agora = os.clock()
	for l in table.clone(Combate.lutadores) do
		if not l.morto and agora < l.queimaAte and agora >= l.proximaQueima then
			l.proximaQueima = agora + 1
			Combate.dano(l, l.queimaDano, l.queimaPor, true)
		end
	end
end

return Combate
