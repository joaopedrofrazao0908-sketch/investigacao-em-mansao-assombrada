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
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local function enviar(nome: string, valor: any?)
	Acao:FireServer(nome, valor)
end
Interface.iniciar(enviar)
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
	if tipo == "chocou" then
		Interface.chocou(dados)
	else
		Efeitos.mostrar(tipo, pos, dados)
	end
end)

---------------------------------------------------------------- câmera
jogador.CameraMaxZoomDistance = 55
jogador.CharacterAdded:Connect(function(corpo)
	local hum = corpo:WaitForChild("Humanoid", 10)
	if hum then
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		workspace.CurrentCamera.CameraSubject = hum :: Humanoid
	end
end)

---------------------------------------------------------------- escolher um alvo tocando no animal
local function mirar(x: number, y: number)
	local raio = workspace.CurrentCamera:ViewportPointToRay(x, y)
	local melhor, menor = nil, math.huge
	for modelo, c in Animacao.criaturas do
		if modelo:GetAttribute("Inimigo") then
			local ate = c.raiz.Position - raio.Origin
			local ao = ate:Dot(raio.Direction)
			local desvio = (ate - raio.Direction * ao).Magnitude
			if ao > 0 and desvio < 2 + c.escala * 2 and ao < menor then
				melhor, menor = modelo, ao
			end
		end
	end
	if melhor then
		Interface.marcar(melhor)
		enviar("atacar", melhor:GetAttribute("Id"))
	end
end

local TECLAS = {
	[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.ButtonX] = 1, [Enum.KeyCode.ButtonY] = 2, [Enum.KeyCode.ButtonB] = 3,
}
UserInputService.InputBegan:Connect(function(entrada, usado)
	if usado then
		return
	end
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 then
		-- GetMouseLocation já conta a barra do topo, igual ao ViewportPointToRay
		local p = UserInputService:GetMouseLocation()
		mirar(p.X, p.Y)
	elseif TECLAS[entrada.KeyCode] then
		Interface.usarHabilidade(TECLAS[entrada.KeyCode])
	elseif entrada.KeyCode == Enum.KeyCode.F or entrada.KeyCode == Enum.KeyCode.ButtonL1 then
		Interface.montar()
	elseif entrada.KeyCode == Enum.KeyCode.E or entrada.KeyCode == Enum.KeyCode.ButtonR1 then
		Interface.chocarPerto()
	end
end)
UserInputService.TouchTapInWorld:Connect(function(pos, usado)
	if not usado then
		local canto = game:GetService("GuiService"):GetGuiInset()
		mirar(pos.X + canto.X, pos.Y + canto.Y)
	end
end)

---------------------------------------------------------------- voar: montado em dragão ou ave, cada pulo no ar bate as asas
local proximaBatida = 0
UserInputService.JumpRequest:Connect(function()
	local corpo = jogador.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not corpo or not raiz or corpo:GetAttribute("Montado") ~= "voa" or os.clock() < proximaBatida then
		return
	end
	proximaBatida = os.clock() + 0.3
	if raiz.Position.Y < 75 then
		local v = raiz.AssemblyLinearVelocity
		raiz.AssemblyLinearVelocity = Vector3.new(v.X, 48, v.Z)
	end
end)
RunService.Heartbeat:Connect(function()
	-- queda suave quando está voando
	local corpo = jogador.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if corpo and raiz and corpo:GetAttribute("Montado") == "voa" then
		local v = raiz.AssemblyLinearVelocity
		if v.Y < -16 then
			raiz.AssemblyLinearVelocity = Vector3.new(v.X, -16, v.Z)
		end
	end
end)

RunService.RenderStepped:Connect(Interface.quadro)
enviar("pronto")
