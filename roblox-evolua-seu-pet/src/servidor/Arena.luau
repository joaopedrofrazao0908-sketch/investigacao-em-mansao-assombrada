-- ARENA: time de pets contra time de pets, com fila, contagem e último de pé.
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Formulas = require(Compartilhado.Formulas)
local Combate = require(script.Parent.Combate)
local Jogadores = require(script.Parent.Jogadores)
local Time = require(script.Parent.Time)
local Remotos = require(script.Parent.Remotos)
local Arena = {}

local cfg = Config.arena
local fila: { any } = {}
local lutadores: { any } = {} -- sessões ainda vivas
local participantes: { any } = {}
Arena.fase = "espera"

local function presente(sessao: any): boolean
	return Jogadores.sessoes[sessao.jogador] == sessao
end

local function sairDaFila(sessao: any)
	local i = table.find(fila, sessao)
	if i then
		table.remove(fila, i)
	end
	sessao.naFila = false
end

function Jogadores.acoes.arena(sessao: any)
	if sessao.zona == "arena" then
		return
	end
	if #sessao.dados.time == 0 then
		return
	end
	if sessao.naFila then
		sairDaFila(sessao)
		Remotos.avisar(sessao.jogador, "Você saiu da fila da arena.", "info")
	else
		table.insert(fila, sessao)
		sessao.naFila = true
		Remotos.avisar(sessao.jogador, if #fila < cfg.minimo then "Na fila da arena. Esperando mais jogadores..." else "Na fila da arena. A luta já vai começar!", "arena")
	end
	Jogadores.enviarEstado(sessao)
end

local function eliminar(sessao: any, autor: any)
	local i = table.find(lutadores, sessao)
	if not i then
		return
	end
	table.remove(lutadores, i)
	for _, s in participantes do
		if presente(s) then
			Remotos.avisar(s.jogador, (if autor and autor.sessao then autor.sessao.jogador.DisplayName .. " eliminou " else "Eliminado: ") .. sessao.jogador.DisplayName, "arena")
		end
	end
end

Jogadores.aoMorrerNaArena = function(sessao: any, autor: any)
	eliminar(sessao, autor)
	sessao.zona = sessao.dados.mundo -- vai renascer no seu mundo
	Jogadores.enviarEstado(sessao)
end

-- quando o último pet do time cai, o jogador sai da luta
Time.aoCair = function(sessao: any, autor: any)
	for _, a in sessao.ativos do
		if not a.lutador.morto then
			return
		end
	end
	eliminar(sessao, autor)
	task.delay(1.5, function()
		if presente(sessao) and sessao.zona == "arena" then
			Jogadores.mudarZona(sessao, sessao.dados.mundo)
		end
	end)
end

function Arena.sair(jogador: Player)
	for _, lista in { fila, lutadores } do
		for i = #lista, 1, -1 do
			if lista[i].jogador == jogador then
				table.remove(lista, i)
			end
		end
	end
end

local function avisarFila(texto: string)
	for _, s in fila do
		Remotos.avisar(s.jogador, texto, "arena")
	end
end

local function lutar()
	Arena.fase = "luta"
	lutadores, participantes = {}, {}
	while #fila > 0 and #lutadores < cfg.maximo do
		local s = table.remove(fila, 1)
		s.naFila = false
		if presente(s) then
			table.insert(lutadores, s)
			table.insert(participantes, s)
		end
	end
	Combate.pvpLigado = false
	for i, s in table.clone(lutadores) do
		local ang = i / #participantes * math.pi * 2
		local p = Config.CENTRO_ARENA + Vector3.new(math.cos(ang), 0, math.sin(ang)) * cfg.raio * 0.65
		Jogadores.mudarZona(s, "arena", CFrame.lookAt(p, Config.CENTRO_ARENA))
	end
	for n = cfg.preparo, 1, -1 do
		for _, s in lutadores do
			Remotos.avisar(s.jogador, tostring(n), "contagem")
		end
		task.wait(1)
	end
	Combate.pvpLigado = true
	for _, s in lutadores do
		Remotos.avisar(s.jogador, "LUTEM!", "contagem")
	end
	local fim = os.clock() + cfg.duracao
	while #lutadores > 1 and os.clock() < fim do
		task.wait(0.25)
	end
	Combate.pvpLigado = false

	-- Vence o último de pé ou, se o tempo acabar, quem tiver mais vida no time
	local vencedor, melhor = nil, -1
	for _, s in lutadores do
		local v = 0
		for _, a in s.ativos do
			v += if a.lutador.morto then 0 else a.lutador.vida / a.lutador.vidaMax
		end
		if v > melhor then
			vencedor, melhor = s, v
		end
	end
	for _, s in participantes do
		if presente(s) then
			local ganhou = s == vencedor
			local trofeus = if ganhou then cfg.trofeusVitoria else cfg.trofeusParticipacao
			s.dados.trofeus += trofeus
			Remotos.avisar(s.jogador, if ganhou then "VITÓRIA! +" .. trofeus .. " troféus" else (if vencedor then vencedor.jogador.DisplayName .. " venceu! " else "Empate! ") .. "+" .. trofeus .. " troféu", "chefe")
			s.dados.moedas += if ganhou then 400 else 100
			Jogadores.darXp(s, function(p)
				return Formulas.xpInimigo(p.n) * (if ganhou then 10 else 3)
			end)
		end
	end
	task.wait(3)
	for _, s in table.clone(lutadores) do
		if presente(s) and s.zona == "arena" then
			Jogadores.mudarZona(s, s.dados.mundo)
		end
	end
	lutadores, participantes = {}, {}
	Arena.fase = "espera"
end

function Arena.iniciar()
	task.spawn(function()
		while true do
			task.wait(1)
			if #fila >= cfg.minimo then
				Arena.fase = "contagem"
				for n = cfg.espera, 1, -1 do
					if #fila < cfg.minimo then
						break
					end
					if n % 5 == 0 or n <= 3 then
						avisarFila("A arena começa em " .. n .. "s")
					end
					task.wait(1)
				end
				if #fila >= cfg.minimo then
					lutar()
				else
					avisarFila("Alguém saiu. Esperando mais jogadores...")
					Arena.fase = "espera"
				end
			end
		end
	end)
end

return Arena
