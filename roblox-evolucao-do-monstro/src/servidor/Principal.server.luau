-- PRINCIPAL: liga tudo na ordem certa.
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")

Players.CharacterAutoLoads = false
PhysicsService:RegisterCollisionGroup("Criaturas")
PhysicsService:CollisionGroupSetCollidable("Criaturas", "Criaturas", false)

local Remotos = require(script.Parent.Remotos)
local Mundos = require(script.Parent.Mundos)
local Combate = require(script.Parent.Combate)
local Inimigos = require(script.Parent.Inimigos)
local Jogadores = require(script.Parent.Jogadores)
local Arena = require(script.Parent.Arena)
local Dados = require(script.Parent.Dados)

Mundos.construir()

Players.PlayerAdded:Connect(Jogadores.entrar)
for _, jogador in Players:GetPlayers() do
	task.spawn(Jogadores.entrar, jogador)
end
Players.PlayerRemoving:Connect(function(jogador)
	Arena.sair(jogador)
	Jogadores.sair(jogador)
end)

Remotos.Acao.OnServerEvent:Connect(function(jogador, nome, valor)
	local sessao = Jogadores.sessoes[jogador]
	if not sessao or type(nome) ~= "string" then
		return
	end
	-- limite de pedidos por segundo contra trapaças
	sessao.pedidos += 1
	if sessao.pedidos > 40 then
		return
	end
	if nome == "pronto" then
		Jogadores.enviarEstado(sessao)
		return
	end
	local acao = Jogadores.acoes[nome]
	if acao then
		acao(sessao, valor)
	end
end)

Arena.iniciar()

-- um erro em um ciclo nunca deve parar o jogo inteiro
local function repetir(intervalo: number, funcao: (number) -> ())
	task.spawn(function()
		while true do
			local dt = task.wait(intervalo)
			local ok, erro = pcall(funcao, dt)
			if not ok then
				warn("[Jogo]", erro)
			end
		end
	end)
end
repetir(0.15, Inimigos.atualizar)
repetir(0.1, Combate.atualizar)
repetir(0.25, Jogadores.atualizar)
repetir(1, function()
	for _, sessao in Jogadores.sessoes do
		sessao.pedidos = 0
	end
end)
repetir(90, function()
	for jogador, sessao in table.clone(Jogadores.sessoes) do
		task.spawn(Dados.salvar, jogador, sessao.dados, sessao.seguro)
	end
end)

game:BindToClose(function()
	local faltam = 0
	for jogador, sessao in table.clone(Jogadores.sessoes) do
		faltam += 1
		task.spawn(function()
			Dados.salvar(jogador, sessao.dados, sessao.seguro)
			faltam -= 1
		end)
	end
	local limite = os.clock() + 25
	while faltam > 0 and os.clock() < limite do
		task.wait(0.1)
	end
end)
