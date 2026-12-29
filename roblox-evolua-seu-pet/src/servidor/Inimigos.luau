-- ANIMAIS SELVAGENS E CHEFÕES: nascimento, inteligência e recompensas.
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Formulas = require(Compartilhado.Formulas)
local Animais = require(Compartilhado.Animais)
local Combate = require(script.Parent.Combate)
local Inimigos = {}

Inimigos.aoDerrotar = nil :: any -- definido em Jogadores: (ia, vidaMaxima)
Inimigos.porId = {} :: { [number]: any }

local pasta = Instance.new("Folder")
pasta.Name = "Inimigos"
pasta.Parent = workspace

local contador = 0
local mundos: { any } = {}
for i = 1, #Config.mundos do
	mundos[i] = { ativos = {}, quantos = 0, chefe = nil, proximoChefe = 0, proximoNascer = 0 }
end

local function criar(indice: number, info: any, nivel: number, posicao: Vector3, chefe: boolean)
	local estado = mundos[indice]
	contador += 1
	local modelo = Animais.montar(info, info.forma, { escala = info.escala, mau = true })
	local altura = modelo:GetAttribute("AlturaRaiz") :: number
	local ia: any = {
		id = contador, casa = posicao, chefe = chefe, nivel = nivel, nome = info.nome, indice = indice, contribuicoes = {},
		proximoGolpe = 0, proximoPasseio = 0, proximoEspecial = os.clock() + 4, destino = posicao, escala = info.escala,
	}
	modelo:SetAttribute("Id", ia.id)
	modelo:SetAttribute("Nivel", nivel)
	modelo:SetAttribute("Inimigo", true)
	modelo:SetAttribute("Chefe", chefe)
	modelo:SetAttribute("Mundo", indice)
	modelo:PivotTo(CFrame.new(posicao + Vector3.new(0, altura, 0)))
	local vida = Formulas.vidaInimigo(nivel, chefe)
	ia.lutador = Combate.registrar({
		tipo = "inimigo", zona = indice, modelo = modelo, pos = posicao, altura = altura, raio = info.escala * 1.3,
		vida = vida, vidaMax = vida, dano = Formulas.danoInimigo(nivel, chefe), velocidade = if chefe then 15 else 13 + info.escala,
		aoSofrer = function(autor: any, quantidade: number)
			if autor and autor.sessao then
				local j = autor.sessao.jogador
				ia.contribuicoes[j] = (ia.contribuicoes[j] or 0) + quantidade
				ia.bravo = os.clock() + 8
			end
		end,
		aoMorrer = function()
			estado.ativos[ia] = nil
			Inimigos.porId[ia.id] = nil
			if chefe then
				estado.chefe = nil
				estado.proximoChefe = os.clock() + 45
			else
				estado.quantos -= 1
			end
			Combate.efeito("morte", Combate.centro(ia.lutador), { raio = info.escala * 2, cor = info.visual.detalhe })
			modelo:Destroy()
			if Inimigos.aoDerrotar then
				Inimigos.aoDerrotar(ia, vida)
			end
		end,
	})
	modelo.Parent = pasta
	estado.ativos[ia] = true
	Inimigos.porId[ia.id] = ia
	if chefe then
		estado.chefe = ia
	else
		estado.quantos += 1
	end
end

local function nascerComum(indice: number)
	local mundo = Config.mundos[indice]
	-- quanto mais longe do ponto de partida, mais forte
	local z = 88 - math.random() * 150
	local x = (math.random() * 2 - 1) * 150
	local t = math.clamp((88 - z) / 150, 0, 1)
	local nivel = math.floor(mundo.niveis[1] + (mundo.niveis[2] - mundo.niveis[1]) * t + 0.5)
	local especie = mundo.inimigos[math.clamp(math.floor(t * #mundo.inimigos) + 1, 1, #mundo.inimigos)]
	criar(indice, especie, nivel, Config.centroMundo(indice) + Vector3.new(x, 0, z), false)
end

-- Golpe de área com aviso no chão: dá tempo de fugir
local function areaAvisada(ia: any, centro: Vector3, raio: number, atraso: number, multiplicador: number)
	Combate.efeito("perigo", centro, { raio = raio, duracao = atraso })
	task.delay(atraso, function()
		if ia.lutador.morto then
			return
		end
		Combate.efeito("onda", centro, { raio = raio, cor = Color3.fromRGB(255, 60, 50) })
		for _, vitima in Combate.alvosNaArea(ia.lutador, centro, raio) do
			Combate.dano(vitima, ia.lutador.dano * multiplicador, ia.lutador, true)
		end
	end)
end

local function especialChefe(ia: any, vitima: any)
	local eu = ia.lutador
	local furioso = eu.vida < eu.vidaMax * 0.5
	ia.proximoEspecial = os.clock() + (if furioso then 4 else 6)
	Combate.animar(eu, "especial")
	local sorteio = math.random(1, 3)
	if sorteio == 1 then
		areaAvisada(ia, eu.pos, 14 + ia.escala * 2, 1.3, 1.3)
	elseif sorteio == 2 then
		for l in table.clone(Combate.lutadores) do
			if l.tipo == "jogador" and l.zona == eu.zona and (l.pos - eu.pos).Magnitude < 110 then
				areaAvisada(ia, Combate.plano(l.pos), 10, 1.2, 1.2)
				for _ = 1, if furioso then 3 else 1 do
					areaAvisada(ia, Combate.plano(l.pos) + Vector3.new(math.random(-24, 24), 0, math.random(-24, 24)), 9, 1.5, 1.2)
				end
			end
		end
	else
		Combate.lancarProjetil(eu, vitima.pos, 110, 2.5 + ia.escala * 0.4, eu.dano * 1.2, Color3.fromRGB(255, 80, 60))
	end
end

local function pensar(ia: any, dt: number)
	local eu = ia.lutador
	local agora = os.clock()
	if eu.morto or agora < eu.atordoadoAte then
		return
	end
	local bravo = agora < (ia.bravo or 0)
	local visao = if ia.chefe then 65 elseif bravo then 60 else 20
	local vitima, menor = nil, visao
	if (eu.pos - ia.casa).Magnitude < (if ia.chefe then 80 else 75) then
		for l in Combate.lutadores do
			if Combate.podeAtacar(eu, l) then
				local d = Combate.plano(l.pos - eu.pos).Magnitude
				if l.tipo == "jogador" then
					d = d * 1.6 + 8 -- prefere brigar com os pets
				end
				if d < menor then
					vitima, menor = l, d
				end
			end
		end
	end
	if not vitima then
		if agora >= ia.proximoPasseio then
			ia.proximoPasseio = agora + 3 + math.random() * 4
			local r = if ia.chefe then 8 else 16
			ia.destino = ia.casa + Vector3.new(math.random(-r, r), 0, math.random(-r, r))
		end
		if Combate.mover(eu, ia.destino, dt, eu.velocidade * 0.4) > 0.5 then
			Combate.olhar(eu, ia.destino)
		end
		-- recupera a vida quando fica muito tempo sem lutar
		if agora - eu.ultimoDano > (if ia.chefe then 30 else 12) and eu.vida < eu.vidaMax then
			Combate.definirVida(eu, eu.vidaMax)
			ia.contribuicoes = {}
		end
		return
	end

	Combate.olhar(eu, vitima.pos)
	local alcance = 2.5 + eu.raio + vitima.raio
	local distancia = Combate.plano(vitima.pos - eu.pos).Magnitude
	if ia.chefe and agora >= ia.proximoEspecial then
		especialChefe(ia, vitima)
	end
	if distancia > alcance * 0.9 then
		Combate.mover(eu, vitima.pos, dt)
	end
	if distancia <= alcance and agora >= ia.proximoGolpe then
		ia.proximoGolpe = agora + (if ia.chefe then 1.8 else 1.5)
		Combate.animar(eu, "golpe")
		task.delay(0.25, function()
			if Combate.podeAtacar(eu, vitima) and Combate.plano(vitima.pos - eu.pos).Magnitude <= alcance * 1.4 then
				Combate.dano(vitima, eu.dano, eu)
			end
		end)
	end
end

function Inimigos.atualizar(dt: number)
	local ocupados = {}
	for l in Combate.lutadores do
		if l.tipo == "jogador" then
			ocupados[l.zona] = true
		end
	end
	local agora = os.clock()
	for i, estado in mundos do
		if ocupados[i] then
			estado.vazioDesde = nil
			if estado.quantos < Config.INIMIGOS_POR_MUNDO and agora >= estado.proximoNascer then
				-- enche rápido o mundo vazio, depois repõe com calma
				estado.proximoNascer = agora + (if estado.quantos < Config.INIMIGOS_POR_MUNDO - 4 then 0.2 else 2)
				nascerComum(i)
			end
			if not estado.chefe and agora >= estado.proximoChefe then
				local c = Config.mundos[i].chefe
				criar(i, c.bicho, c.nivel, Config.posicaoChefe(i), true)
			end
			for ia in table.clone(estado.ativos) do
				pensar(ia, dt)
			end
		elseif next(estado.ativos) then
			-- mundos sem ninguém são desligados para o servidor ficar leve
			estado.vazioDesde = estado.vazioDesde or agora
			if agora - estado.vazioDesde > 15 then
				for ia in estado.ativos do
					Combate.remover(ia.lutador)
					Inimigos.porId[ia.id] = nil
					ia.lutador.modelo:Destroy()
				end
				estado.ativos, estado.quantos, estado.chefe = {}, 0, nil
			end
		end
	end
end

return Inimigos
