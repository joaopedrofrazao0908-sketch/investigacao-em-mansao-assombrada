-- INIMIGOS E CHEFÕES: nascimento, inteligência e recompensas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartilhado.Config)
local Formulas = require(ReplicatedStorage.Compartilhado.Formulas)
local Construtor = require(ReplicatedStorage.Compartilhado.Construtor)
local Combate = require(script.Parent.Combate)
local Inimigos = {}

Inimigos.aoDerrotar = nil :: any -- definido em Jogadores: (alvo, contribuicoes, info)

local pasta = Instance.new("Folder")
pasta.Name = "Inimigos"
pasta.Parent = workspace

type Estado = { ativos: { [any]: boolean }, quantos: number, chefe: any, proximoChefe: number, proximoNascer: number, vazioDesde: number? }
local mundos: { Estado } = {}
for i = 1, #Config.mundos do
	mundos[i] = { ativos = {}, quantos = 0, chefe = nil, proximoChefe = 0, proximoNascer = 0 }
end

local function criar(indice: number, info: any, nivel: number, posicao: Vector3, chefe: boolean)
	local estado = mundos[indice]
	local modelo, hum, raiz = Construtor.criarViva(info.visual, info.escala, info.nome, Formulas.vidaInimigo(nivel, chefe), if chefe then 15 + info.escala * 0.5 else 11 + info.escala * 1.5)
	modelo:SetAttribute("Nivel", nivel)
	modelo:SetAttribute("Inimigo", true)
	modelo:SetAttribute("Chefe", chefe)
	modelo:SetAttribute("Mundo", indice)
	modelo:PivotTo(CFrame.new(posicao + Vector3.new(0, modelo:GetAttribute("AlturaRaiz") :: number + 0.2, 0)))
	modelo.Parent = pasta
	raiz:SetNetworkOwner(nil)

	local ia: any = {
		casa = posicao, chefe = chefe, nivel = nivel, nome = info.nome, indice = indice, contribuicoes = {},
		proximoGolpe = 0, proximoPasseio = 0, proximoEspecial = os.clock() + 4,
	}
	ia.alvo = Combate.registrar({
		modelo = modelo, hum = hum, raiz = raiz, raio = info.escala * 1.1, tipo = "inimigo", zona = indice,
		danoBase = Formulas.danoInimigo(nivel, chefe), velocidade = hum.WalkSpeed,
		aoSofrer = function(autor: any, quantidade: number)
			if autor and autor.jogador then
				ia.contribuicoes[autor.jogador] = (ia.contribuicoes[autor.jogador] or 0) + quantidade
				ia.perseguindo = autor
			end
		end,
		aoMorrer = function()
			estado.ativos[ia] = nil
			if chefe then
				estado.chefe = nil
				estado.proximoChefe = os.clock() + 45
			else
				estado.quantos -= 1
			end
			Combate.efeito("morte", raiz.Position, { raio = info.escala * 2, cor = info.visual.brilho })
			modelo:Destroy()
			if Inimigos.aoDerrotar then
				Inimigos.aoDerrotar(ia, hum.MaxHealth)
			end
		end,
	})
	estado.ativos[ia] = true
	if chefe then
		estado.chefe = ia
	else
		estado.quantos += 1
	end
	return ia
end

local function nascerComum(indice: number)
	local mundo = Config.mundos[indice]
	-- quanto mais longe do ponto de partida, mais forte
	local z = 115 - math.random() * 175
	local x = (math.random() * 2 - 1) * 165
	local t = math.clamp((115 - z) / 175, 0, 1)
	local nivel = math.floor(mundo.niveis[1] + (mundo.niveis[2] - mundo.niveis[1]) * t + 0.5)
	local especie = mundo.inimigos[math.clamp(math.floor(t * #mundo.inimigos) + 1, 1, #mundo.inimigos)]
	criar(indice, especie, nivel, Config.centroMundo(indice) + Vector3.new(x, 0, z), false)
end

local function plano(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Golpe de área com aviso no chão: dá tempo de fugir
local function areaAvisada(ia: any, centro: Vector3, raio: number, atraso: number, multiplicador: number)
	local cor = Color3.fromRGB(255, 60, 50)
	Combate.efeito("perigo", centro, { raio = raio, duracao = atraso })
	task.delay(atraso, function()
		if ia.alvo.morto then
			return
		end
		Combate.efeito("onda", centro, { raio = raio, cor = cor })
		for _, vitima in Combate.alvosNaArea(ia.alvo, centro, raio) do
			Combate.dano(vitima, ia.alvo.danoBase * multiplicador, ia.alvo)
		end
	end)
end

local function especialChefe(ia: any, vitima: any)
	local alvo = ia.alvo
	local escala = alvo.modelo:GetAttribute("Escala")
	local furioso = alvo.hum.Health < alvo.hum.MaxHealth * 0.5
	ia.proximoEspecial = os.clock() + (if furioso then 3.2 else 5)
	Combate.animar(alvo, "rugido")
	local sorteio = math.random(1, 3)
	local chao = Vector3.new(0, 0.2, 0)
	if sorteio == 1 then
		areaAvisada(ia, plano(alvo.raiz.Position) + chao, 14 + escala * 2.2, 1.1, 1.6)
	elseif sorteio == 2 then
		-- chuva de ataques em cada jogador próximo
		for _, v in Combate.alvosNaArea(alvo, alvo.raiz.Position, 120) do
			local p = plano(v.raiz.Position) + chao
			areaAvisada(ia, p, 11, 1, 1.3)
			for _ = 1, if furioso then 3 else 1 do
				areaAvisada(ia, p + Vector3.new(math.random(-24, 24), 0, math.random(-24, 24)), 10, 1.3, 1.3)
			end
		end
	else
		local d = vitima.raiz.Position - alvo.raiz.Position
		if d.Magnitude > 0.1 then
			for i = if furioso then -1 else 0, if furioso then 1 else 0 do
				local dir = CFrame.Angles(0, i * 0.35, 0):VectorToWorldSpace(d.Unit)
				Combate.lancarProjetil(alvo, dir, 110, 3 + escala * 0.35, alvo.danoBase * 1.3, Color3.fromRGB(255, 80, 60))
			end
		end
	end
end

local function pensar(ia: any)
	local alvo = ia.alvo
	local agora = os.clock()
	if alvo.morto or agora < alvo.atordoadoAte then
		return
	end
	local pos = alvo.raiz.Position
	if pos.Y < -20 then
		alvo.modelo:PivotTo(CFrame.new(ia.casa + Vector3.new(0, alvo.modelo:GetAttribute("AlturaRaiz") + 1, 0)))
		return
	end
	local visao = if ia.chefe then 85 else 38
	local limite = if ia.chefe then 130 else 80
	local vitima, menor = nil, visao
	if plano(pos - ia.casa).Magnitude < limite then
		for _, outro in Combate.alvos do
			if outro.tipo == "jogador" and Combate.podeAtacar(alvo, outro) and agora >= outro.invulneravelAte then
				local d = plano(outro.raiz.Position - pos).Magnitude
				-- quem atacou este inimigo é perseguido de mais longe
				if outro == ia.perseguindo then
					d *= 0.5
				end
				if d < menor then
					vitima, menor = outro, d
				end
			end
		end
	end

	if not vitima then
		ia.perseguindo = nil
		if agora >= ia.proximoPasseio then
			ia.proximoPasseio = agora + 3 + math.random() * 4
			local r = if ia.chefe then 8 else 18
			alvo.hum:MoveTo(ia.casa + Vector3.new(math.random(-r, r), 0, math.random(-r, r)))
		end
		-- o chefe só recupera a vida depois de 30s: quem morreu tem tempo de voltar
		if ia.chefe and agora - alvo.ultimoDano > 30 and alvo.hum.Health < alvo.hum.MaxHealth then
			alvo.hum.Health = alvo.hum.MaxHealth
			ia.contribuicoes = {}
		end
		return
	end

	local alcance = 3 + alvo.raio * 1.5 + vitima.raio
	local distancia = plano(vitima.raiz.Position - pos).Magnitude
	if ia.chefe and agora >= ia.proximoEspecial then
		especialChefe(ia, vitima)
	end
	if distancia > alcance * 0.8 then
		alvo.hum:MoveTo(vitima.raiz.Position)
	else
		alvo.hum:MoveTo(pos)
	end
	if distancia <= alcance and agora >= ia.proximoGolpe then
		ia.proximoGolpe = agora + (if ia.chefe then 2 else 1.4)
		Combate.animar(alvo, "golpe")
		task.delay(0.3, function()
			if not alvo.morto and not vitima.morto and Combate.podeAtacar(alvo, vitima)
				and plano(vitima.raiz.Position - alvo.raiz.Position).Magnitude <= alcance * 1.25 then
				Combate.dano(vitima, alvo.danoBase, alvo)
			end
		end)
	end
end

local function limpar(indice: number)
	local estado = mundos[indice]
	for ia in estado.ativos do
		Combate.remover(ia.alvo)
		ia.alvo.modelo:Destroy()
	end
	estado.ativos, estado.quantos, estado.chefe = {}, 0, nil
end

function Inimigos.atualizar()
	local ocupados = {}
	for _, alvo in Combate.alvos do
		if alvo.tipo == "jogador" then
			ocupados[alvo.zona] = true
		end
	end
	local agora = os.clock()
	for i, estado in mundos do
		if ocupados[i] then
			estado.vazioDesde = nil
			if estado.quantos < Config.INIMIGOS_POR_MUNDO and agora >= estado.proximoNascer then
				-- enche rápido o mundo vazio, depois repõe com calma
				estado.proximoNascer = agora + (if estado.quantos < Config.INIMIGOS_POR_MUNDO - 4 then 0.15 else 2.5)
				nascerComum(i)
			end
			if not estado.chefe and agora >= estado.proximoChefe then
				local c = Config.mundos[i].chefe
				criar(i, c, c.nivel, Config.posicaoChefe(i), true)
			end
			for ia in table.clone(estado.ativos) do
				pensar(ia)
			end
		elseif next(estado.ativos) then
			-- mundos sem ninguém são desligados para o servidor ficar leve
			estado.vazioDesde = estado.vazioDesde or agora
			if agora - (estado.vazioDesde :: number) > 15 then
				limpar(i)
			end
		end
	end
end

return Inimigos
