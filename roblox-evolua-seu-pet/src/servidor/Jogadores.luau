-- JOGADORES: moedas, ovos, evolução dos pets, missões e viagem entre mundos.
local Players = game:GetService("Players")
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Pets = require(Compartilhado.Pets)
local Formulas = require(Compartilhado.Formulas)
local Combate = require(script.Parent.Combate)
local Inimigos = require(script.Parent.Inimigos)
local Time = require(script.Parent.Time)
local Remotos = require(script.Parent.Remotos)
local Dados = require(script.Parent.Dados)
local Jogadores = {}

Jogadores.sessoes = {} :: { [Player]: any }
Jogadores.aoMorrerNaArena = nil :: any

local function contarColecao(d: any): number
	local n = 0
	for _ in d.colecao do
		n += 1
	end
	return n
end

-- marca para enviar; o envio de verdade acontece no máximo 5x por segundo
function Jogadores.mudou(sessao: any)
	sessao.sujo = true
end

function Jogadores.enviarEstado(sessao: any)
	sessao.sujo = false
	local d = sessao.dados
	local j: Player = sessao.jogador
	Remotos.Estado:FireClient(j, {
		moedas = d.moedas, pets = d.pets, time = d.time, chefes = d.chefes, colecao = d.colecao, trofeus = d.trofeus,
		missao = d.missao, missaoFeito = d.missaoFeito, auto = d.auto, montado = sessao.montado or 0,
		zona = sessao.zona, naFila = sessao.naFila == true,
	})
	local placar = j:FindFirstChild("leaderstats")
	if placar then
		(placar:FindFirstChild("Moedas") :: IntValue).Value = d.moedas;
		(placar:FindFirstChild("Pets") :: IntValue).Value = contarColecao(d);
		(placar:FindFirstChild("Troféus") :: IntValue).Value = d.trofeus
	end
end

---------------------------------------------------------------- MISSÕES
function Jogadores.missao(sessao: any, tipo: string, alvo: any?)
	local d = sessao.dados
	local m = Config.missoes[d.missao]
	if not m or m.tipo ~= tipo or (m.alvo and m.alvo ~= alvo) then
		return
	end
	d.missaoFeito += 1
	Jogadores.mudou(sessao)
	if d.missaoFeito >= m.meta then
		d.missao += 1
		d.missaoFeito = 0
		d.moedas += m.premio
		Remotos.avisar(sessao.jogador, "Missão completa! +" .. m.premio .. " moedas", "chefe")
		-- a próxima missão pode já ter sido cumprida antes
		local seguinte = Config.missoes[d.missao]
		if seguinte then
			if seguinte.tipo == "chefe" and d.chefes[tostring(seguinte.alvo)] then
				Jogadores.missao(sessao, "chefe", seguinte.alvo)
			elseif seguinte.tipo == "evoluir" or seguinte.tipo == "fundir" then
				for _, p in d.pets do
					if (seguinte.tipo == "evoluir" and p.f >= seguinte.alvo) or (seguinte.tipo == "fundir" and p.d) then
						Jogadores.missao(sessao, seguinte.tipo, seguinte.alvo)
						break
					end
				end
			end
		end
	end
end

---------------------------------------------------------------- CORPO DO JOGADOR
-- Usa o avatar de verdade do jogador
function Jogadores.criarCorpo(sessao: any)
	local jogador: Player = sessao.jogador
	Time.limpar(sessao)
	sessao.montado = nil
	if sessao.lutador then
		Combate.remover(sessao.lutador)
		sessao.lutador = nil
	end
	local ok, erro = pcall(function()
		jogador:LoadCharacterAsync()
	end)
	local corpo = jogador.Character
	if not ok or not corpo or Jogadores.sessoes[jogador] ~= sessao then
		if not ok then
			warn("[Jogadores] avatar não carregou", erro)
			-- tenta de novo em vez de deixar o jogador sem corpo
			task.delay(3, function()
				if Jogadores.sessoes[jogador] == sessao and not sessao.lutador then
					Jogadores.criarCorpo(sessao)
				end
			end)
		end
		return
	end
	local hum = corpo:WaitForChild("Humanoid", 10) :: Humanoid?
	local raiz = corpo:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not hum or not raiz then
		return
	end
	task.wait() -- espera o Roblox terminar de posicionar o avatar
	hum.WalkSpeed = Config.VELOCIDADE
	local pos = Config.nascimento(sessao.dados.mundo) + Vector3.new(math.random(-8, 8), 0, math.random(-4, 4))
	corpo:PivotTo(CFrame.new(pos + Vector3.new(0, 4, 0)))
	sessao.lutador = Combate.registrar({
		tipo = "jogador", zona = sessao.zona, sessao = sessao, hum = hum, pos = pos, altura = 3, raio = 1.2,
		vida = 100, vidaMax = 100, dano = 0, velocidade = Config.VELOCIDADE, invulneravelAte = os.clock() + 3,
	})
	hum.Died:Connect(function()
		if sessao.lutador and sessao.lutador.hum == hum then
			Combate.remover(sessao.lutador)
			sessao.lutador = nil
			Time.limpar(sessao)
			sessao.montado = nil
			Remotos.avisar(jogador, "Você caiu! Voltando em 3 segundos...", "erro")
			if sessao.zona == "arena" and Jogadores.aoMorrerNaArena then
				Jogadores.aoMorrerNaArena(sessao, nil)
			end
			task.delay(3, function()
				if Jogadores.sessoes[jogador] == sessao and not sessao.lutador then
					Jogadores.criarCorpo(sessao)
				end
			end)
		end
	end)
	Time.sincronizar(sessao)
	Jogadores.mudou(sessao)
end

function Jogadores.mudarZona(sessao: any, zona: any, onde: CFrame?)
	Time.desmontar(sessao)
	sessao.zona = zona
	sessao.foco = nil
	local corpo = sessao.jogador.Character
	if sessao.lutador and corpo then
		local cf = onde or CFrame.new(Config.nascimento(zona))
		sessao.lutador.zona = zona
		sessao.lutador.pos = cf.Position
		sessao.lutador.invulneravelAte = os.clock() + 3
		corpo:PivotTo(cf + Vector3.new(0, 4, 0))
		Time.sincronizar(sessao, true)
	end
	Jogadores.enviarEstado(sessao)
end

---------------------------------------------------------------- RECOMPENSAS
function Jogadores.darXp(sessao: any, calcular: (any) -> number)
	for _, a in sessao.ativos do
		local p = a.pet
		local antes = p.n
		p.n, p.x = Formulas.somarXp(p.n, p.x, calcular(p))
		if p.n > antes then
			Time.subiu(sessao, a)
			local proxima = Pets.formas[p.f + 1]
			if proxima and antes < proxima.nivel and p.n >= proxima.nivel then
				Remotos.avisar(sessao.jogador, Pets.especies[p.e].nome .. " já pode EVOLUIR!", "evolucao")
			end
		end
	end
	Jogadores.mudou(sessao)
end

Inimigos.aoDerrotar = function(ia: any, vidaMaxima: number)
	for jogador, dano in ia.contribuicoes do
		local sessao = Jogadores.sessoes[jogador]
		-- todos que ajudaram de verdade ganham a recompensa inteira
		if sessao and dano >= vidaMaxima * 0.05 then
			local d = sessao.dados
			local moedas = math.floor(Formulas.moedasInimigo(ia.nivel, ia.chefe) * (1 + contarColecao(d) * 0.02))
			d.moedas += moedas
			Remotos.Efeito:FireClient(jogador, "moedas", Combate.centro(ia.lutador), { valor = moedas })
			Jogadores.darXp(sessao, function(p)
				return Formulas.xpRecebida(p.n, ia.nivel, ia.chefe)
			end)
			Jogadores.missao(sessao, "abater")
			if ia.chefe then
				local chave = tostring(ia.indice)
				local primeira = not d.chefes[chave]
				d.chefes[chave] = true
				Remotos.avisar(jogador, ia.nome .. " foi derrotado! +" .. moedas .. " moedas", "chefe")
				local proximo = Config.mundos[ia.indice + 1]
				if primeira then
					Remotos.avisar(jogador, if proximo then "Novo mundo liberado: " .. proximo.nome .. "!" else "Você venceu todos os mundos! Complete sua coleção.", "mundo")
				end
				Jogadores.missao(sessao, "chefe", ia.indice)
			end
		end
	end
end

---------------------------------------------------------------- PEDIDOS DO JOGADOR (tudo é conferido aqui no servidor)
local acoes: { [string]: (any, any) -> () } = {}

local function darPet(sessao: any, especie: string, nivel: number): any
	local d = sessao.dados
	local forma = 1
	local pet = { u = d.proximo, e = especie, n = nivel, x = 0, f = forma, d = false }
	d.proximo += 1
	table.insert(d.pets, pet)
	local nova = not d.colecao[especie]
	d.colecao[especie] = true
	if #d.time < Pets.TIME and sessao.zona ~= "arena" then
		table.insert(d.time, pet.u)
		Time.sincronizar(sessao)
	end
	Jogadores.mudou(sessao)
	return pet, nova
end

function acoes.inicial(sessao, especie)
	if #sessao.dados.pets == 0 and table.find(Pets.iniciais, especie) then
		darPet(sessao, especie, 1)
		Remotos.avisar(sessao.jogador, "Agora leve seu pet até os animais selvagens!", "evolucao")
	end
end

function acoes.chocar(sessao)
	local d = sessao.dados
	local ovo = Pets.ovos[sessao.zona]
	if not ovo or not sessao.lutador or #d.pets == 0 then
		return
	end
	if Combate.plano(sessao.lutador.pos - Config.posicaoOvo(sessao.zona)).Magnitude > 26 then
		return
	end
	if d.moedas < ovo.preco then
		Remotos.avisar(sessao.jogador, "Faltam " .. ovo.preco - d.moedas .. " moedas para este ovo.", "erro")
	elseif #d.pets >= Pets.MOCHILA then
		Remotos.avisar(sessao.jogador, "Mochila cheia! Funda ou solte alguns pets.", "erro")
	elseif os.clock() >= (sessao.proximoOvo or 0) then
		sessao.proximoOvo = os.clock() + 1
		d.moedas -= ovo.preco
		local pet, nova = darPet(sessao, Formulas.sortearOvo(ovo, math.random()), ovo.nivel)
		Remotos.Efeito:FireClient(sessao.jogador, "chocou", Config.posicaoOvo(sessao.zona), { especie = pet.e, ovo = sessao.zona, nova = nova })
		Jogadores.missao(sessao, "chocar")
	end
end

function acoes.equipar(sessao, u)
	local d = sessao.dados
	if sessao.zona == "arena" or not Time.achar(sessao, u) then
		return
	end
	local i = table.find(d.time, u)
	if i then
		if #d.time == 1 then
			Remotos.avisar(sessao.jogador, "Deixe pelo menos 1 pet no time.", "erro")
			return
		end
		table.remove(d.time, i)
	elseif #d.time < Pets.TIME then
		table.insert(d.time, u)
	else
		Remotos.avisar(sessao.jogador, "Time cheio! Tire um pet antes.", "erro")
		return
	end
	Time.sincronizar(sessao)
	Jogadores.enviarEstado(sessao)
end

function acoes.evoluir(sessao, u)
	local pet = Time.achar(sessao, u)
	if not pet or sessao.zona == "arena" or not Formulas.podeEvoluir(pet) then
		return
	end
	pet.f += 1
	local forma = Pets.formas[pet.f]
	local a = Time.recriar(sessao, u)
	if a then
		Combate.efeito("evolucao", a.lutador.pos, { raio = 4 + forma.escala * 4, cor = Pets.elementos[Pets.especies[pet.e].elemento].cor })
	end
	Remotos.avisar(sessao.jogador, Pets.especies[pet.e].nome .. " evoluiu para " .. forma.nome .. "!", "evolucao")
	if pet.f == Pets.FORMA_MONTAR then
		Remotos.avisar(sessao.jogador, "Agora você pode MONTAR nele!", "mundo")
	elseif pet.f == 2 then
		Remotos.avisar(sessao.jogador, "Habilidade nova: " .. Pets.habilidades[Pets.especies[pet.e].corpo].nome, "mundo")
	end
	Jogadores.missao(sessao, "evoluir", pet.f)
	Jogadores.enviarEstado(sessao)
end

function acoes.fundir(sessao, u)
	local d = sessao.dados
	local pet = Time.achar(sessao, u)
	local gastos = pet and Formulas.paraFundir(pet, d.pets, d.time)
	if not gastos or sessao.zona == "arena" then
		return
	end
	for _, g in gastos do
		local _, i = Time.achar(sessao, g.u)
		table.remove(d.pets, i :: number)
	end
	pet.d = true
	local a = Time.recriar(sessao, u)
	if a then
		Combate.efeito("evolucao", a.lutador.pos, { raio = 8, cor = Color3.fromRGB(255, 205, 60) })
	end
	Remotos.avisar(sessao.jogador, Pets.especies[pet.e].nome .. " virou DOURADO!", "chefe")
	Jogadores.missao(sessao, "fundir")
	Jogadores.enviarEstado(sessao)
end

function acoes.soltar(sessao, u)
	local d = sessao.dados
	local pet, i = Time.achar(sessao, u)
	if not pet or table.find(d.time, u) then
		return
	end
	table.remove(d.pets, i :: number)
	local moedas = Formulas.precoVenda(pet)
	d.moedas += moedas
	Remotos.avisar(sessao.jogador, Pets.especies[pet.e].nome .. " voltou para a natureza. +" .. moedas .. " moedas", "info")
	Jogadores.enviarEstado(sessao)
end

function acoes.montar(sessao, u)
	if sessao.zona == "arena" then
		return
	end
	if sessao.montado then
		Time.desmontar(sessao)
	elseif Time.montar(sessao, u) then
		Jogadores.missao(sessao, "montar")
	end
	Jogadores.enviarEstado(sessao)
end

function acoes.habilidade(sessao, vaga)
	if type(vaga) == "number" and Time.usarHabilidade(sessao, vaga) then
		Jogadores.missao(sessao, "habilidade")
	end
end

function acoes.atacar(sessao, id)
	local ia = Inimigos.porId[id]
	if ia and ia.indice == sessao.zona then
		sessao.foco = ia.lutador
	end
end

function acoes.auto(sessao)
	sessao.dados.auto = not sessao.dados.auto
	Jogadores.enviarEstado(sessao)
end

function acoes.viajar(sessao, indice)
	local d = sessao.dados
	if type(indice) ~= "number" or not Config.mundos[indice] or sessao.zona == "arena" or not sessao.lutador then
		return
	end
	if not Formulas.mundoLiberado(indice, d.chefes) then
		Remotos.avisar(sessao.jogador, "Bloqueado: derrote " .. Config.mundos[indice - 1].chefe.bicho.nome, "erro")
		return
	end
	d.mundo = indice
	Jogadores.mudarZona(sessao, indice)
	Remotos.avisar(sessao.jogador, Config.mundos[indice].nome, "mundo")
end

Jogadores.acoes = acoes

---------------------------------------------------------------- ENTRAR E SAIR
function Jogadores.entrar(jogador: Player)
	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"
	for _, nome in { "Moedas", "Pets", "Troféus" } do
		local v = Instance.new("IntValue")
		v.Name = nome
		v.Parent = placar
	end
	placar.Parent = jogador
	local dados, seguro = Dados.carregar(jogador)
	if jogador.Parent ~= Players then
		return -- saiu enquanto carregava
	end
	-- nunca deixa alguém preso num mundo que não liberou
	if not Formulas.mundoLiberado(dados.mundo, dados.chefes) then
		dados.mundo = 1
	end
	local sessao = { jogador = jogador, dados = dados, seguro = seguro, zona = dados.mundo, ativos = {}, pedidos = 0 }
	Jogadores.sessoes[jogador] = sessao
	Jogadores.criarCorpo(sessao)
	if Jogadores.sessoes[jogador] ~= sessao then
		return
	end
	Jogadores.enviarEstado(sessao)
	if not seguro then
		Remotos.avisar(jogador, "Seu progresso não será salvo nesta partida.", "erro")
	end
end

function Jogadores.sair(jogador: Player)
	local sessao = Jogadores.sessoes[jogador]
	if not sessao then
		return
	end
	Jogadores.sessoes[jogador] = nil
	Time.limpar(sessao)
	if sessao.lutador then
		Combate.remover(sessao.lutador)
		sessao.lutador = nil
	end
	Dados.salvar(jogador, sessao.dados, sessao.seguro)
end

-- Limites do mapa, portais e envio do estado (5x por segundo)
function Jogadores.atualizar()
	local agora = os.clock()
	for jogador, sessao in table.clone(Jogadores.sessoes) do
		if sessao.sujo then
			Jogadores.enviarEstado(sessao)
		end
		local corpo = jogador.Character
		local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart")
		if not sessao.lutador or not corpo or not raiz then
			continue
		end
		local naArena = sessao.zona == "arena"
		local centro = if naArena then Config.CENTRO_ARENA else Config.centroMundo(sessao.zona)
		local limite = if naArena then Config.arena.raio + 15 else Config.TAMANHO_MUNDO / 2 + 15
		local p = raiz.Position - centro
		if p.Y < -15 or p.Y > 250 or math.abs(p.X) > limite or math.abs(p.Z) > limite then
			corpo:PivotTo(CFrame.new((if naArena then centro else Config.nascimento(sessao.zona)) + Vector3.new(0, 6, 0)))
		elseif not naArena then
			-- portais ao lado do ponto de partida: esquerda volta, direita avança
			local passo = 0
			if math.abs(p.Z - 185) < 9 then
				if math.abs(p.X - 45) < 8 then passo = 1 elseif math.abs(p.X + 45) < 8 then passo = -1 end
			end
			if passo ~= 0 and agora > (sessao.proximoPortal or 0) and Config.mundos[sessao.zona + passo] then
				sessao.proximoPortal = agora + 3
				acoes.viajar(sessao, sessao.zona + passo)
			end
		end
	end
end

function Jogadores.atualizarTimes(dt: number)
	for _, sessao in table.clone(Jogadores.sessoes) do
		Time.atualizar(sessao, dt)
	end
end

return Jogadores
