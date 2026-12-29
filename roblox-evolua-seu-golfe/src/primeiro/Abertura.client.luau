-- ABERTURA: tela bonita enquanto o jogo carrega.
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local eu = game:GetService("Players").LocalPlayer
eu:SetAttribute("Abertura", true)

local function novo(classe: string, pai: Instance, props: any): any
	local i: any = Instance.new(classe :: any)
	for k, v in props do
		i[k] = v
	end
	if i:IsA("GuiObject") then
		i.BorderSizePixel = 0
	end
	i.Parent = pai
	return i
end
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local FONTE = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
local PRETO = rgb(12, 10, 24)
local MEIO = Vector2.new(0.5, 0.5)

local tela = novo("ScreenGui", eu:WaitForChild("PlayerGui"), { Name = "Abertura", IgnoreGuiInset = true, DisplayOrder = 100, ResetOnSpawn = false })
local fundo = novo("CanvasGroup", tela, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) })
novo("UIGradient", fundo, { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(45, 140, 255)), ColorSequenceKeypoint.new(0.62, rgb(150, 225, 255)), ColorSequenceKeypoint.new(0.63, rgb(110, 225, 80)), ColorSequenceKeypoint.new(1, rgb(45, 165, 60)) }) })
pcall(function()
	ReplicatedFirst:RemoveDefaultLoadingScreen()
end)

local raios = novo("Frame", fundo, { AnchorPoint = MEIO, Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 })
for k = 0, 11 do
	local r = novo("Frame", raios, { AnchorPoint = MEIO, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(2200, 70), Rotation = k * 15, BackgroundColor3 = rgb(255, 255, 255) })
	novo("UIGradient", r, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.72), NumberSequenceKeypoint.new(1, 1) }) })
end
local centro = novo("Frame", fundo, { AnchorPoint = MEIO, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(900, 560), BackgroundTransparency = 1 })
local escala = novo("UIScale", centro, {})
-- bola de golfe quicando
local bola = novo("Frame", centro, { AnchorPoint = MEIO, Position = UDim2.new(0.5, 0, 0, 90), Size = UDim2.fromOffset(120, 120), BackgroundColor3 = Color3.new(1, 1, 1) })
novo("UICorner", bola, { CornerRadius = UDim.new(1, 0) })
novo("UIStroke", bola, { Color = PRETO, Thickness = 7 })
novo("UIGradient", bola, { Rotation = 60, Color = ColorSequence.new(rgb(255, 255, 255), rgb(185, 200, 235)) })
for k = 0, 8 do
	local covinha = novo("Frame", bola, { AnchorPoint = MEIO, Position = UDim2.fromScale(0.5 + (k % 3 - 1) * 0.24, 0.5 + (k // 3 - 1) * 0.24), Size = UDim2.fromOffset(15, 15), BackgroundColor3 = rgb(200, 212, 240) })
	novo("UICorner", covinha, { CornerRadius = UDim.new(1, 0) })
end
local function letras(texto: string, y: number, tamanho: number, cima: Color3, baixo: Color3): TextLabel
	local t = novo("TextLabel", centro, { Text = texto, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, tamanho * 1.15), TextSize = tamanho, FontFace = FONTE, BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1) })
	novo("UIStroke", t, { Color = PRETO, Thickness = tamanho * 0.09, LineJoinMode = Enum.LineJoinMode.Round })
	novo("UIGradient", t, { Rotation = 90, Color = ColorSequence.new(cima, baixo) })
	return t
end
letras("EVOLUA SEU", 170, 78, rgb(255, 255, 255), rgb(170, 225, 255))
letras("GOLFE", 250, 138, rgb(255, 240, 90), rgb(255, 135, 25))
local barra = novo("Frame", centro, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 436), Size = UDim2.fromOffset(460, 34), BackgroundColor3 = rgb(38, 30, 92) })
novo("UICorner", barra, { CornerRadius = UDim.new(0, 17) })
novo("UIStroke", barra, { Color = PRETO, Thickness = 5 })
local cheio = novo("Frame", barra, { Size = UDim2.fromScale(0.05, 1), BackgroundColor3 = Color3.new(1, 1, 1) })
novo("UICorner", cheio, { CornerRadius = UDim.new(0, 17) })
novo("UIGradient", cheio, { Color = ColorSequence.new(rgb(255, 90, 200), rgb(255, 210, 60)) })
local frase = letras("Preparando o campo...", 482, 24, rgb(255, 255, 255), rgb(230, 240, 255))

local ligado = true
local passo = RunService.RenderStepped:Connect(function()
	local t = os.clock()
	raios.Rotation = t * 12 % 360
	bola.Position = UDim2.new(0.5, 0, 0, 100 - math.abs(math.sin(t * 3.2)) * 56)
	bola.Rotation = t * 90 % 360
	local tam = tela.AbsoluteSize
	escala.Scale = math.clamp(math.min(tam.X / 960, tam.Y / 620), 0.35, 1.5)
end)
TweenService:Create(cheio, TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(0.9, 1) }):Play()
-- sai quando o jogo está pronto; nunca prende o jogador por mais de 15 segundos
local comeco = os.clock()
while ligado do
	task.wait(0.1)
	local tempo = os.clock() - comeco
	ligado = not (tempo > 1.8 and eu:GetAttribute("Pronto") and game:IsLoaded()) and tempo < 15
end
frase.Text = "Vamos jogar!"
TweenService:Create(cheio, TweenInfo.new(0.25), { Size = UDim2.fromScale(1, 1) }):Play()
task.wait(0.35)
TweenService:Create(fundo, TweenInfo.new(0.5), { GroupTransparency = 1 }):Play()
task.wait(0.55)
passo:Disconnect()
tela:Destroy()
eu:SetAttribute("Abertura", nil)
