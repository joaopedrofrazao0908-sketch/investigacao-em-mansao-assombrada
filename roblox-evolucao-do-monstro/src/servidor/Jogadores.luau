-- JOGADORES: progresso, evolução, viagem entre mundos e renascimento.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartilhado.Config)
local Formulas = require(ReplicatedStorage.Compartilhado.Formulas)
local Construtor = require(ReplicatedStorage.Compartilhado.Construtor)
local Combate = require(script.Parent.Combate)
local Inimigos = require(script.Parent.Inimigos)
local Remotos = require(script.Parent.Remotos)
local Dados = require(script.Parent.Dados)
local Jogadores = {}

Jogadores.sessoes = {} :: { [Player]: any }
Jogadores.aoMorrerNaArena = nil :: any

function Jogadores.enviarEstado(sessao: any)
	local d = sessao.dados
	local j: Player = sessao.jogador
	Remotos.Estado:FireClient(j, {
		nivel = d.nivel, xp = d.xp, evolucao = d.evolucao, chefes = d.chefes,
		trofeus = d.trofeus, renascimentos = d.renascimentos,
		zona = sessao.zona, naFila = sessao.naFila == true, salvando = sessao.seguro,
	})
	local placar = j:FindFirstChild("leaderstats")
	if placar then
		(placar:FindFirstChild("Nível") :: IntValue).Value = d.nivel;
		(placar:FindFirstChild("Troféus") :: IntValue).Value = d.trofeus
	end
end

local function pontoNascimento(sessao: any): CFrame
	return CFrame.new(Config.nascimento(sessao.dados.mundo) + Vector3.new(math.random(-10, 10), 0, math.random(-5, 5)))
end

-- Cria (ou troca) o corpo do jogador conforme a evolução atual
function Jogadores.criarCorpo(sessao: any, onde: CFrame?, fracaoVida: number?)
	local jogador: Player = sessao.jogador
	local d = sessao.dados
	local evo = Config.evolucoes[d.evolucao]
	local naArena = sessao.zona == "arena"
	local vida = if naArena then Formulas.vidaArena(evo) else Formulas.vidaJogador(d.nivel, evo, d.renascimentos)
	local dano = if naArena then Formulas.danoArena(evo) else Formulas.danoJogador(d.nivel, evo, d.renascimentos)

	local antigo = sessao.alvo
	if antigo then
		Combate.remover(antigo)
	end
	local modelo, hum, raiz = Construtor.criarViva(evo.visual, evo.escala, jogador.Name, vida, evo.velocidade)
	hum.Health = math.max(1, vida * (fracaoVida or 1))
	modelo:SetAttribute("Nivel", d.nivel)
	modelo:SetAttribute("Apelido", jogador.DisplayName)
	modelo:SetAttribute("Forma", evo.nome)
	local base = onde or pontoNascimento(sessao)
	modelo:PivotTo(base.Rotation + base.Position + Vector3.new(0, modelo:GetAttribute("AlturaRaiz") :: number + 0.3, 0))

	local alvo: any
	alvo = Combate.registrar({
		modelo = modelo, hum = hum, raiz = raiz, raio = evo.escala * 1.1, tipo = "jogador", zona = sessao.zona,
		jogador = jogador, evolucao = evo, danoBase = dano, velocidade = evo.velocidade,
		invulneravelAte = os.clock() + 2.5,
		aoMorrer = function(autor: any)
			hum.Health = 0
			sessao.alvo = nil
			Combate.efeito("morte", raiz.Position, { raio = evo.escala * 2, cor = evo.visual.brilho })
			Remotos.Efeito:FireClient(jogador, "morri", raiz.Position, {})
			if sessao.zona == "arena" and Jogadores.aoMorrerNaArena then
				Jogadores.aoMorrerNaArena(sessao, autor)
			end
			task.delay(3, function()
				-- só renasce se ainda estiver no jogo e sem corpo novo
				if Jogadores.sessoes[jogador] == sessao and not sessao.alvo then
					Jogadores.criarCorpo(sessao)
				end
			end)
		end,
	})
	sessao.alvo = alvo
	-- botão "Reiniciar" do Roblox
	hum.Died:Connect(function()
		if not alvo.morto then
			Combate.remover(alvo)
			alvo.aoMorrer(nil)
		end
	end)

	local corpoAntigo = jogador.Character
	jogador.Character = modelo
	modelo.Parent = workspace
	pcall(function()
		raiz:SetNetworkOwner(jogador)
	end)
	if corpoAntigo and corpoAntigo ~= modelo then
		corpoAntigo:Destroy()
	end
end

function Jogadores.mudarZona(sessao: any, zona: any, onde: CFrame?)
	sessao.zona = zona
	Jogadores.criarCorpo(sessao, onde)
	Jogadores.enviarEstado(sessao)
end

function Jogadores.darXp(sessao: any, xp: number)
	local d = sessao.dados
	local antes = d.nivel
	d.nivel, d.xp = Formulas.somarXp(d.nivel, d.xp, xp)
	if d.nivel > antes then
		local evo = Config.evolucoes[d.evolucao]
		local alvo = sessao.alvo
		if alvo then
			alvo.modelo:SetAttribute("Nivel", d.nivel)
			if sessao.zona ~= "arena" then
				alvo.hum.MaxHealth = Formulas.vidaJogador(d.nivel, evo, d.renascimentos)
				alvo.hum.Health = alvo.hum.MaxHealth
				alvo.danoBase = Formulas.danoJogador(d.nivel, evo, d.renascimentos)
			end
			Combate.efeito("subiu", alvo.raiz.Position, { raio = evo.escala * 2.5, cor = Color3.fromRGB(255, 225, 90) })
		end
		Remotos.avisar(sessao.jogador, "Nível " .. d.nivel .. "!", "nivel")
		for _, e in Formulas.proximasEvolucoes(d.evolucao) do
			if antes < e.nivel and d.nivel >= e.nivel then
				Remotos.avisar(sessao.jogador, "Você já pode EVOLUIR!", "evolucao")
				break
			end
		end
	end
	Jogadores.enviarEstado(sessao)
end

Inimigos.aoDerrotar = function(ia: any, vidaMaxima: number)
	for jogador, dano in ia.contribuicoes do
		local sessao = Jogadores.sessoes[jogador]
		-- todos que ajudaram de verdade ganham a recompensa inteira
		if sessao and dano >= vidaMaxima * 0.05 then
			local d = sessao.dados
			local xp = Formulas.xpRecebida(d.nivel, ia.nivel, ia.chefe, d.renascimentos)
			if ia.chefe then
				local chave = tostring(ia.indice)
				local primeira = not d.chefes[chave]
				d.chefes[chave] = true
				Remotos.avisar(jogador, ia.nome .. " foi derrotado! +" .. xp .. " XP", "chefe")
				local proximo = Config.mundos[ia.indice + 1]
				if primeira and proximo then
					Remotos.avisar(jogador, if d.nivel >= proximo.nivel then "Novo mundo liberado: " .. proximo.nome .. "!"
						else "Alcance o nível " .. proximo.nivel .. " para entrar em " .. proximo.nome, "mundo")
				elseif primeira then
					Remotos.avisar(jogador, "Você venceu todos os mundos! No nível " .. Config.NIVEL_RENASCER .. " já pode RENASCER.", "mundo")
				end
			else
				Remotos.Efeito:FireClient(jogador, "xp", ia.alvo.raiz.Position, { valor = xp })
			end
			Jogadores.darXp(sessao, xp)
		end
	end
end

-- PEDIDOS DO JOGADOR (tudo é conferido aqui no servidor) ----------------------
local acoes: { [string]: (any, any) -> () } = {}

function acoes.habilidade(sessao, id)
	if sessao.alvo and type(id) == "string" then
		Combate.usarHabilidade(sessao.alvo, id, sessao.recargas)
	end
end

function acoes.evoluir(sessao, id)
	local d = sessao.dados
	if type(id) ~= "string" or sessao.zona == "arena" then
		return
	end
	if not sessao.alvo then
		Remotos.avisar(sessao.jogador, "Espere renascer para evoluir.", "erro")
		return
	end
	if not Formulas.podeEvoluir(d.evolucao, id, d.nivel) then
		return
	end
	d.evolucao = id
	local alvo = sessao.alvo
	local p = alvo.raiz.CFrame
	local altura = alvo.modelo:GetAttribute("AlturaRaiz") :: number
	Jogadores.criarCorpo(sessao, p.Rotation + Vector3.new(p.X, math.max(0, p.Y - altura), p.Z))
	local evo = Config.evolucoes[id]
	Combate.efeito("evolucao", sessao.alvo.raiz.Position, { raio = evo.escala * 4, cor = evo.visual.brilho })
	Remotos.avisar(sessao.jogador, "Você evoluiu para " .. evo.nome .. "!", "evolucao")
	Jogadores.enviarEstado(sessao)
end

function acoes.viajar(sessao, indice)
	local d = sessao.dados
	if type(indice) ~= "number" or not Config.mundos[indice] or sessao.zona == "arena" or not sessao.alvo then
		return
	end
	local mundo = Config.mundos[indice]
	if not Formulas.mundoLiberado(indice, d.nivel, d.chefes) then
		Remotos.avisar(sessao.jogador, "Bloqueado: chegue ao nível " .. mundo.nivel .. " e derrote " .. Config.mundos[indice - 1].chefe.nome, "erro")
		return
	end
	d.mundo = indice
	Jogadores.mudarZona(sessao, indice)
	Remotos.avisar(sessao.jogador, mundo.nome, "mundo")
end
Jogadores.viajar = acoes.viajar

function acoes.renascer(sessao)
	local d = sessao.dados
	if sessao.zona == "arena" or not Formulas.podeRenascer(d.nivel, d.chefes) then
		return
	end
	d.renascimentos += 1
	d.nivel, d.xp, d.evolucao, d.chefes, d.mundo = 1, 0, "gosma", {}, 1
	Jogadores.mudarZona(sessao, 1)
	Remotos.avisar(sessao.jogador, "Você renasceu! Bônus permanente: +" .. d.renascimentos * Config.BONUS_RENASCER * 100 .. "%", "evolucao")
end

Jogadores.acoes = acoes

function Jogadores.entrar(jogador: Player)
	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"
	for _, nome in { "Nível", "Troféus" } do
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
	if not Formulas.mundoLiberado(dados.mundo, dados.nivel, dados.chefes) then
		dados.mundo = 1
	end
	local sessao = { jogador = jogador, dados = dados, seguro = seguro, zona = dados.mundo, recargas = {}, pedidos = 0 }
	Jogadores.sessoes[jogador] = sessao
	Jogadores.criarCorpo(sessao)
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
	if sessao.alvo then
		Combate.remover(sessao.alvo)
		sessao.alvo.modelo:Destroy()
		sessao.alvo = nil
	end
	Dados.salvar(jogador, sessao.dados, sessao.seguro)
end

-- Regeneração, limites do mapa e portais (4x por segundo)
function Jogadores.atualizar(dt: number)
	local agora = os.clock()
	for jogador, sessao in table.clone(Jogadores.sessoes) do
		local alvo = sessao.alvo
		if not alvo or alvo.morto then
			continue
		end
		if sessao.zona ~= "arena" and alvo.hum.Health < alvo.hum.MaxHealth then
			local taxa = if agora - alvo.ultimoDano > 5 then 0.08 else 0.01
			alvo.hum.Health = math.min(alvo.hum.MaxHealth, alvo.hum.Health + alvo.hum.MaxHealth * taxa * dt)
		end
		local centro = if sessao.zona == "arena" then Config.CENTRO_ARENA else Config.centroMundo(sessao.zona)
		local limite = if sessao.zona == "arena" then Config.arena.raio + 15 else Config.TAMANHO_MUNDO / 2 + 15
		local p = alvo.raiz.Position - centro
		if p.Y < -15 or p.Y > 250 or math.abs(p.X) > limite or math.abs(p.Z) > limite then
			local volta = if sessao.zona == "arena" then centro else Config.nascimento(sessao.zona)
			alvo.modelo:PivotTo(CFrame.new(volta + Vector3.new(0, alvo.modelo:GetAttribute("AlturaRaiz") + 1, 0)))
		elseif sessao.zona ~= "arena" then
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

return Jogadores
