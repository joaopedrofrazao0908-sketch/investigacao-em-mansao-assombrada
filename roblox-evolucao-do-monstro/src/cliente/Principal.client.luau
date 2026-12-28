-- PRINCIPAL DO CLIENTE: liga a tela, os controles e os efeitos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local Interface = require(script.Parent:WaitForChild("Interface"))
local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Animacao = require(script.Parent:WaitForChild("Animacao"))
local Ambiente = require(script.Parent:WaitForChild("Ambiente"))
local remotos = ReplicatedStorage:WaitForChild("Remotos")
local Acao = remotos:WaitForChild("Acao") :: RemoteEvent

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

Interface.iniciar(function(nome, valor)
	Acao:FireServer(nome, valor)
end)
Efeitos.iniciar()
Ambiente.iniciar()
Animacao.iniciar()

local zonaAtual: any
;(remotos:WaitForChild("Estado") :: RemoteEvent).OnClientEvent:Connect(function(estado)
	Interface.atualizar(estado)
	if estado.zona ~= zonaAtual then
		zonaAtual = estado.zona
		Ambiente.mudar(zonaAtual)
	end
end)
;(remotos:WaitForChild("Aviso") :: RemoteEvent).OnClientEvent:Connect(Interface.avisar)
;(remotos:WaitForChild("Efeito") :: RemoteEvent).OnClientEvent:Connect(function(tipo, pos, dados)
	if tipo == "morri" then
		Interface.morri()
	else
		Efeitos.mostrar(tipo, pos, dados)
	end
end)

-- a câmera acompanha o tamanho da criatura
local function prepararCorpo(corpo: Model)
	local hum = corpo:WaitForChild("Humanoid", 10) :: Humanoid?
	if not hum then
		return
	end
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = hum
	local escala = (corpo:GetAttribute("Escala") or 1) :: number
	jogador.CameraMinZoomDistance = 0.5
	jogador.CameraMaxZoomDistance = 22 + escala * 13
	jogador.CameraMinZoomDistance = 8 + escala * 5
end
jogador.CharacterAdded:Connect(prepararCorpo)
if jogador.Character then
	task.spawn(prepararCorpo, jogador.Character)
end

-- controles
local segurando = false
local TECLAS = {
	[Enum.KeyCode.Q] = "investida", [Enum.KeyCode.E] = "pisao", [Enum.KeyCode.R] = "disparo",
	[Enum.KeyCode.F] = "rugido", [Enum.KeyCode.X] = "cataclismo",
	[Enum.KeyCode.ButtonR2] = "golpe", [Enum.KeyCode.ButtonX] = "investida", [Enum.KeyCode.ButtonB] = "pisao",
	[Enum.KeyCode.ButtonY] = "disparo", [Enum.KeyCode.ButtonL1] = "rugido", [Enum.KeyCode.ButtonR1] = "cataclismo",
}
UserInputService.InputBegan:Connect(function(entrada, usado)
	if usado then
		return
	end
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 then
		segurando = true
	elseif TECLAS[entrada.KeyCode] then
		Interface.usar(TECLAS[entrada.KeyCode])
	end
end)
UserInputService.InputEnded:Connect(function(entrada)
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 then
		segurando = false
	end
end)

RunService.RenderStepped:Connect(function()
	if segurando then
		Interface.usar("golpe")
	end
	Interface.quadro()
end)

Acao:FireServer("pronto")
