-- PRINCIPAL DO CLIENTE: liga a tela, os controles e os efeitos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Interface = require(script.Parent:WaitForChild("Interface"))
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Magia = require(script.Parent:WaitForChild("Magia"))
local Encanto = require(script.Parent:WaitForChild("Encanto"))
local Som = require(script.Parent:WaitForChild("Som"))
local Mato = require(script.Parent:WaitForChild("Mato"))
local Balanco = require(script.Parent:WaitForChild("Balanco"))
local Ambiente = require(script.Parent:WaitForChild("Ambiente"))
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Voo = require(script.Parent:WaitForChild("Voo"))
local Cinema = require(script.Parent:WaitForChild("Cinema"))
local Festival = require(script.Parent:WaitForChild("Festival"))
local Tutorial = require(script.Parent:WaitForChild("Tutorial"))
local Config = require(ReplicatedStorage:WaitForChild("Compartilhado"):WaitForChild("Config"))
local Formulas = require(ReplicatedStorage:WaitForChild("Compartilhado"):WaitForChild("Formulas"))
local Eventos = require(ReplicatedStorage:WaitForChild("Compartilhado"):WaitForChild("Eventos"))
local remotos = ReplicatedStorage:WaitForChild("Remotos")
local Acao = remotos:WaitForChild("Acao") :: RemoteEvent

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local estado: any
local proximoTreino, proximaDica, ultimoTreino = 0, 0, -9
local function naAcademia(): boolean
	local corpo = Players.LocalPlayer.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	return estado ~= nil and raiz ~= nil and (estado.poderes and estado.poderes.treino or Config.naAcademia(estado.bioma, raiz.Position, 1, estado.vaga)) == true
end
local function meuCorpo(): BasePart?
	local corpo = Players.LocalPlayer.Character
	return corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function enviar(nome: string, valor: any?)
	if nome == "treinar" then
		if os.clock() < proximoTreino or Golfe.fase ~= "livre" then
			return
		end
		if not naAcademia() then
			if valor ~= "automatico" and os.clock() > proximaDica then
				proximaDica = os.clock() + 4
				Interface.avisar("Entre na SUA academia para puxar os halteres!", "erro")
			end
			return
		end
		proximoTreino, ultimoTreino = os.clock() + Config.RECARGA_TREINO, os.clock()
		Balanco.levantar(Players.LocalPlayer.Character)
	end
	Acao:FireServer(nome, valor)
end
Qualidade.iniciar()
Magia.iniciar()
Encanto.iniciar()
Golfe.iniciar(enviar)
Interface.iniciar(enviar)
Balanco.iniciar()
local longe = Encanto.PERTO
Interface.aoMudarOpcao = function(id, n)
	if id == "tremor" then
		Magia.treme = n == 2
	elseif id == "animacoes" then
		Encanto.PERTO = if n == 2 then longe else 14 -- leve: só o que está na sua mão e bem perto
	elseif id == "cenas" then
		Cinema.ligado = n == 2
	elseif id == "graficos" then
		Qualidade.escolher(n)
	end
end
Balanco.aoLevantar = function(pos)
	Som.tocar("treino")
	Interface.treinou(pos)
	local raiz = meuCorpo()
	if raiz and estado then
		Magia.levantou(raiz, Config.halteres[Formulas.visual(estado, "halter")])
	end
end
Golfe.aoAcertar = function(dono, bola)
	local jogador = Players:GetPlayerByUserId(dono)
	Balanco.festejar(jogador and jogador.Character, bola)
end
Tutorial.iniciar(enviar)
Ambiente.iniciar()
Cinema.iniciar()

---------------------------------------------------------------- ceninhas
local function podeCena(): boolean
	return Golfe.fase == "livre" and Interface.livreParaCena()
end
local function fimDaCena()
	if Golfe.fase == "livre" then
		Golfe.devolverCamera()
	end
end
-- começou um evento: a câmera sobe da pista e mostra o símbolo chegando
Festival.aoComecar = function(e, lugar)
	Som.tocar("nivel")
	local centro = lugar.Position
	local function pode(): boolean
		return podeCena() and os.clock() - ultimoTreino > 1.6 -- não corta quem está treinando
	end
	Cinema.passar(4.2, function(t)
		local a = -0.62 + t * 0.95
		local longe = 47 - t * 9
		return centro + Vector3.new(math.sin(a) * longe, -17 + t * 12, math.cos(a) * longe), centro + Vector3.new(0, 9 * (1 - t) ^ 2 - 1, 0)
	end, pode, function(_, comecou)
		if comecou then
			fimDaCena()
		else
			Interface.letreiro(Eventos.titulo(e) .. "!", e.texto, e.cor)
		end
	end)
	if Cinema.ativa then
		Cinema.escrever(Eventos.titulo(e), e.texto, e.cor)
	end
end
Festival.aoPegar = function(k)
	Som.tocar("treino")
	enviar("pegar", k)
end
Festival.iniciar(function()
	return estado
end)
-- terminou um circuito de treino: pose de campeão, com a câmera dando a volta
local function circuito(d: any)
	local jogador = Players:GetPlayerByUserId(d.dono)
	local corpo = jogador and jogador.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return
	end
	Balanco.campeao(corpo)
	local info = Config.halteres[d.halter]
	Magia.coluna(raiz, info.aura, Color3.fromRGB(255, 214, 90))
	if jogador ~= Players.LocalPlayer then
		return
	end
	proximoTreino = os.clock() + 2.7
	Som.tocar("nivel")
	Interface.confete(26)
	local ganho = "+" .. Formulas.curto(d.bonus) .. " de força"
	Cinema.passar(2.6, function(t)
		local cf = raiz.CFrame
		local de = cf * CFrame.Angles(0, -0.75 + t * 1.2, 0) * CFrame.new(0, -1.5 + t * 0.9, -8.2 + t * 1.2)
		return de.Position, cf.Position + Vector3.new(0, 0.9, 0)
	end, function()
		return Golfe.fase == "livre" and Interface.livre()
	end, function(_, comecou)
		if comecou then
			fimDaCena()
		else
			Interface.letreiro("CIRCUITO COMPLETO!", ganho, info.aura)
		end
	end)
	if Cinema.ativa then
		Cinema.escrever("CIRCUITO COMPLETO!", ganho, info.aura:Lerp(Color3.new(1, 1, 1), 0.35))
	end
end
Voo.iniciar()
Som.iniciar()

Mato.iniciar(function()
	return estado and estado.bioma
end)
;(remotos:WaitForChild("Estado") :: RemoteEvent).OnClientEvent:Connect(function(novo)
	if not estado or estado.bioma ~= novo.bioma then
		Golfe.cancelar()
		if estado then
			Interface.viagem(novo.bioma)
		end
		Qualidade.pausar(8)
		Ambiente.mudar(novo.bioma, novo.vaga)
		task.delay(0.6, function() -- chega no meio de uma coluna de luz
			local raiz = meuCorpo()
			if raiz then
				local b = Config.biomas[novo.bioma]
				Magia.coluna(raiz, b.enfeiteCor:Lerp(Color3.new(1, 1, 1), 0.3), Color3.new(1, 1, 1))
			end
		end)
	elseif Formulas.nivel(novo) > Formulas.nivel(estado) and Golfe.fase == "livre" then
		local raiz = meuCorpo()
		if raiz then
			Magia.coluna(raiz, Color3.fromRGB(255, 214, 70), Color3.fromRGB(190, 100, 255))
		end
	end
	estado = novo
	Interface.atualizar(novo)
	Tutorial.atualizar(novo)
	Players.LocalPlayer:SetAttribute("Pronto", true) -- a tela de abertura pode sair
end)
;(remotos:WaitForChild("Aviso") :: RemoteEvent).OnClientEvent:Connect(Interface.avisar)
;(remotos:WaitForChild("Efeito") :: RemoteEvent).OnClientEvent:Connect(function(tipo, pos, dados)
	if tipo == "voo" then
		Golfe.voar(pos, dados)
	elseif tipo == "circuito" then
		circuito(dados)
	elseif tipo == "pegou" then
		if dados.cai == "estrela" then
			Interface.pular("+$" .. Formulas.curto(dados.ganho), Color3.fromRGB(255, 220, 100), 42)
		else
			Interface.pular("+" .. Formulas.curto(dados.ganho) .. " 💪", Color3.fromRGB(205, 150, 255), 42)
		end
	elseif tipo == "evoluiu" then
		if Interface.livre() and Golfe.fase == "livre" then
			local function livre(): boolean
				return Golfe.fase == "livre" and Interface.livre()
			end
			Magia.evoluir(dados.campo, dados.n, pos, livre, Golfe.devolverCamera, function()
				Interface.evoluiu(dados, true)
				Som.tocar("buraco")
			end)
		else -- com uma tela aberta, o item aparece por cima dela
			Interface.evoluiu(dados)
			Som.tocar("buraco")
		end
	end
end)
Golfe.aoTerminar = function(d)
	Tutorial.tacada(d.buraco)
	local premio = "+$" .. Formulas.curto(d.premio)
	if d.buraco > 0 then
		Interface.confete(if d.buraco == 3 or d.perfeito then 60 else 34)
		Interface.chuvaDeDinheiro(if d.buraco == 3 or d.perfeito then 16 else 9)
	end
	if d.buraco == 0 then
		Balanco.lamentar(Players.LocalPlayer.Character)
		Interface.letreiro(d.metros .. " m", "Errou o buraco   " .. premio, Color3.fromRGB(235, 235, 235))
	elseif d.perfeito then
		Interface.letreiro("PERFEITO! x2", premio, Color3.fromRGB(255, 120, 230))
	elseif d.buraco == 3 then
		Interface.letreiro("BURACO DOURADO!", premio, Color3.fromRGB(255, 205, 50))
	else
		Interface.letreiro("ACERTOU!", premio, Color3.fromRGB(120, 255, 110))
	end
end

---------------------------------------------------------------- controles
-- perto da academia, a tecla E abre os halteres em vez da tacada
local convitePerto = false
ProximityPromptService.PromptShown:Connect(function()
	convitePerto = true
end)
ProximityPromptService.PromptHidden:Connect(function()
	convitePerto = false
end)
UserInputService.InputBegan:Connect(function(entrada, usado)
	if usado then
		return
	end
	local mirando = Golfe.fase == "mira" or Golfe.fase == "forca"
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.KeyCode == Enum.KeyCode.ButtonR2 then
		if not mirando and Interface.livre() then
			Interface.segurando = true -- segurar o botão do mouse continua treinando
			enviar("treinar")
		end
	elseif entrada.KeyCode == Enum.KeyCode.E or entrada.KeyCode == Enum.KeyCode.ButtonX then
		if mirando then
			Golfe.travar()
		elseif estado and Interface.livre() and not convitePerto then
			Golfe.comecar(estado)
		end
	elseif entrada.KeyCode == Enum.KeyCode.Q or entrada.KeyCode == Enum.KeyCode.ButtonB then
		Golfe.cancelar()
	end
end)
UserInputService.InputEnded:Connect(function(entrada)
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.UserInputType == Enum.UserInputType.Touch or entrada.KeyCode == Enum.KeyCode.ButtonR2 then
		Interface.segurando = false
	end
end)
ProximityPromptService.PromptTriggered:Connect(function(convite)
	if convite.Name == "VerHalteres" and Golfe.fase == "livre" then
		Interface.abrirHalteres()
	end
end)
UserInputService.TouchTapInWorld:Connect(function(_, usado)
	if not usado and Interface.livre() then
		enviar("treinar")
	end
end)

RunService.RenderStepped:Connect(function()
	if Interface.auto() or (Interface.segurando and Interface.livre()) then
		enviar("treinar", "automatico")
	end
	local dentro = naAcademia()
	Voo.quadro(estado and estado.poderes, Golfe.fase == "livre")
	Interface.quadro(dentro)
	Tutorial.quadro(dentro)
end)
Acao:FireServer("pronto")
