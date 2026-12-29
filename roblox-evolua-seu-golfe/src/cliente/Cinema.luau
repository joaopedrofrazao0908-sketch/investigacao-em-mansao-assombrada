-- CINEMA: as ceninhas especiais. Faixas pretas em cima e embaixo, fundo desfocado e a câmera num trilho.
-- Se o jogador começar uma tacada ou abrir uma tela, a cena acaba na hora.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Cinema = {}
Cinema.ligado = true -- opção do jogador
Cinema.ativa = false

local FAIXA = 0.105 -- altura de cada faixa, em partes da tela
local faixas: { Frame } = {}
local titulo: TextLabel, linha: TextLabel
local foco: DepthOfFieldEffect, tom: ColorCorrectionEffect
local vez = 0

local function andar(o: Instance, tempo: number, props: any)
	TweenService:Create(o, TweenInfo.new(tempo, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end
local function texto(pai: Instance, y: number, alto: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position, t.Size, t.BackgroundTransparency = UDim2.fromScale(0.5, y), UDim2.fromScale(0.9, alto), 1
	t.Text, t.TextScaled, t.TextColor3, t.TextTransparency = "", true, cor, 1
	t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	local s = Instance.new("UIStroke")
	s.Thickness, s.Transparency = 3, 1
	s.Parent = t
	t.Parent = pai
	return t
end

function Cinema.iniciar()
	local tela = Instance.new("ScreenGui")
	tela.Name, tela.ResetOnSpawn, tela.IgnoreGuiInset, tela.DisplayOrder = "Cinema", false, true, -1
	for k = 1, 2 do
		local f = Instance.new("Frame")
		f.Name = "Faixa" .. k
		f.AnchorPoint = Vector2.new(0, k - 1)
		f.Position, f.Size = UDim2.fromScale(0, k - 1), UDim2.fromScale(1, 0)
		f.BackgroundColor3, f.BorderSizePixel = Color3.fromRGB(8, 8, 12), 0
		f.Parent = tela
		faixas[k] = f
	end
	titulo = texto(tela, 0.77, 0.095, Color3.new(1, 1, 1))
	linha = texto(tela, 0.845, 0.042, Color3.fromRGB(255, 226, 150))
	tela.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	foco = Instance.new("DepthOfFieldEffect")
	foco.Name, foco.Enabled = "CenaFoco", false
	foco.FarIntensity, foco.NearIntensity, foco.InFocusRadius = 0.35, 0.1, 14
	foco.Parent = Lighting
	tom = Instance.new("ColorCorrectionEffect")
	tom.Name = "CenaTom"
	tom.Parent = Lighting
end

function Cinema.abrir()
	vez += 1
	Cinema.ativa = true
	for _, f in faixas do
		andar(f, 0.5, { Size = UDim2.fromScale(1, FAIXA) })
	end
	foco.Enabled = Qualidade.atual().efeitos >= 2
	andar(tom, 0.5, { Contrast = 0.08, Saturation = 0.08 })
end
function Cinema.fechar()
	if not Cinema.ativa then
		return
	end
	Cinema.ativa = false
	for _, f in faixas do
		andar(f, 0.4, { Size = UDim2.fromScale(1, 0) })
	end
	foco.Enabled = false
	andar(tom, 0.4, { Contrast = 0, Saturation = 0 })
	Cinema.escrever("", "")
end
-- título na parte de baixo da cena; vazio apaga
function Cinema.escrever(grande: string, menor: string, cor: Color3?)
	for t, x in { [titulo] = grande, [linha] = menor } :: { [TextLabel]: string } do
		local some = if x == "" then 1 else 0
		if x ~= "" then
			t.Text = x
		end
		andar(t, 0.45, { TextTransparency = some })
		andar(t:FindFirstChildOfClass("UIStroke") :: UIStroke, 0.45, { Transparency = some })
	end
	if cor then
		titulo.TextColor3 = cor
	end
end

-- passa a cena inteira e chama fim(foi até o fim?, chegou a começar?). trilho(t de 0 a 1, segundos) devolve de onde se olha e para onde
function Cinema.passar(dura: number, trilho: (number, number) -> (Vector3, Vector3), pode: () -> boolean, fim: (boolean, boolean) -> ())
	if not Cinema.ligado or Cinema.ativa or not pode() then
		fim(false, false)
		return
	end
	Cinema.abrir()
	local minha = vez
	task.spawn(function()
		local camera = workspace.CurrentCamera
		local ini = os.clock()
		local inteira = true
		while os.clock() - ini < dura do
			local dt = RunService.RenderStepped:Wait()
			if minha ~= vez or not Cinema.ativa or not pode() then
				inteira = false
				break
			end
			local s = os.clock() - ini
			local de, para = trilho(s / dura, s)
			camera.CameraType = Enum.CameraType.Scriptable
			-- entra macio na cena e depois segue o trilho de perto
			camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(de, para), if s < 0.45 then math.min(1, dt * 7) else math.min(1, dt * 14))
			foco.FocusDistance = (para - de).Magnitude
		end
		if minha == vez then
			Cinema.fechar()
		end
		fim(inteira, true)
	end)
end

return Cinema
