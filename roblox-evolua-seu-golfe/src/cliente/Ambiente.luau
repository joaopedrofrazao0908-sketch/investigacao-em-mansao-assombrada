-- AMBIENTE: céu, luz e cores vivas de cada bioma.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Ambiente = {}
Ambiente.zona = 1

local atmosfera: Atmosphere

local function efeito(classe: string, props: any)
	local e: any = Instance.new(classe :: any)
	for k, v in props do
		e[k] = v
	end
	e.Parent = Lighting
end

-- partículas no ar em volta da câmera: pólen, folhas, neve, brasas, estrelas...
-- { cor 1, cor 2, tamanho, quantidade, velocidade para cima }
local function c(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local AR = {
	{ c(255, 250, 170), c(255, 170, 210), 0.35, 14, -1 }, { c(150, 255, 90), c(255, 230, 90), 0.4, 16, -2 }, { c(255, 255, 255), c(255, 235, 150), 0.3, 10, 1 }, { c(255, 215, 120), c(255, 180, 80), 0.35, 16, 0.5 },
	{ c(255, 255, 255), c(225, 242, 255), 0.45, 60, -8 }, { c(255, 120, 200), c(120, 220, 255), 0.45, 20, -2 }, { c(255, 150, 40), c(255, 60, 20), 0.45, 40, 6 }, { c(200, 150, 255), c(120, 230, 255), 0.5, 26, 0.5 },
}
local ar: Part, poeira: ParticleEmitter
local function iniciarAr()
	ar = Instance.new("Part")
	ar.Name = "Ar"
	ar.Anchored, ar.CanCollide, ar.CanTouch, ar.CanQuery, ar.Transparency = true, false, false, false, 1
	ar.Size = Vector3.new(110, 40, 110)
	poeira = Instance.new("ParticleEmitter")
	poeira.Lifetime = NumberRange.new(5, 8)
	poeira.SpreadAngle = Vector2.new(180, 180)
	poeira.Speed = NumberRange.new(0.5, 2)
	poeira.LightEmission = 0.7
	poeira.LightInfluence = 0
	poeira.RotSpeed = NumberRange.new(-60, 60)
	poeira.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(0.8, 0.1), NumberSequenceKeypoint.new(1, 1) })
	poeira.Parent = ar
	ar.Parent = workspace
	RunService.RenderStepped:Connect(function()
		local camera = workspace.CurrentCamera
		if camera then
			ar.CFrame = CFrame.new(camera.CFrame.Position + camera.CFrame.LookVector * 40 + Vector3.new(0, 10, 0))
		end
	end)
end

function Ambiente.iniciar()
	iniciarAr()
	atmosfera = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosfera.Parent = Lighting
	efeito("BloomEffect", { Intensity = 0.55, Size = 22, Threshold = 1.5 })
	efeito("ColorCorrectionEffect", { Saturation = 0.28, Contrast = 0.1, Brightness = 0.02 })
	efeito("SunRaysEffect", { Intensity = 0.06, Spread = 0.6 })
end

-- só o bioma atual aparece neste aparelho: deixa o jogo leve no celular
local guardados = Instance.new("Folder") -- fora do mapa
local function mostrarSo(zona: number)
	local pasta = workspace:WaitForChild("Biomas")
	for i = 1, #Config.biomas do
		local nome = "Bioma" .. i
		local m = pasta:FindFirstChild(nome) or guardados:FindFirstChild(nome)
		if m then
			local chao = m:FindFirstChild("Chao")
			if chao then
				chao.Name = nome .. "Chao"
				chao.Parent = pasta -- o chão fica sempre, para ninguém cair ao viajar
			end
			local chaoSolto = pasta:FindFirstChild(nome .. "Chao")
			if chaoSolto then
				(chaoSolto :: BasePart).Transparency = if i == zona then 0 else 1
			end
			m.Parent = if i == zona then pasta else guardados
		end
	end
end

function Ambiente.mudar(zona: number)
	Ambiente.zona = zona
	task.spawn(function()
		if not game:IsLoaded() then
			game.Loaded:Wait()
		end
		mostrarSo(Ambiente.zona)
	end)
	local b = Config.biomas[zona]
	local a = AR[zona]
	poeira.Color = ColorSequence.new(a[1], a[2])
	poeira.Size = NumberSequence.new(a[3])
	poeira.Rate = a[4]
	poeira.Acceleration = Vector3.new(0.4, a[5] * 0.25, 0)
	Lighting.ClockTime = b.hora
	local ambiente = Color3.fromRGB(135, 135, 150):Lerp(b.ceu, 0.3)
	TweenService:Create(Lighting, TweenInfo.new(1), { Ambient = ambiente, OutdoorAmbient = ambiente:Lerp(Color3.new(1, 1, 1), 0.15) }):Play()
	TweenService:Create(atmosfera, TweenInfo.new(1), { Color = b.ceu, Decay = b.ceu:Lerp(Color3.new(0, 0, 0), 0.3), Density = b.neblina * 0.55, Haze = 0.6 }):Play()
end

return Ambiente
