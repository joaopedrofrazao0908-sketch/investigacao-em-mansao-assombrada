-- AMBIENTE: céu, luz e cores vivas de cada bioma.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Vida = require(script.Parent:WaitForChild("Vida"))
local Ambiente = {}
Ambiente.zona = 1

local atmosfera: Atmosphere
local cores: any, nuvens: any, sol: any

local function efeito(classe: string, props: any): any
	local e: any = Instance.new(classe :: any)
	for k, v in props do
		e[k] = v
	end
	e.Parent = Lighting
	return e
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

-- luz de cada bioma: { cor do filtro, cor da luz do sol, claridade, nuvens no céu, cor das nuvens }
local LUZ = {
	{ c(255, 252, 240), c(255, 225, 160), 2.7, 0.55, c(255, 255, 255) },
	{ c(248, 255, 240), c(230, 255, 170), 2.5, 0.6, c(245, 255, 245) },
	{ c(255, 253, 242), c(255, 230, 170), 2.9, 0.5, c(255, 255, 255) },
	{ c(255, 244, 222), c(255, 180, 90), 2.8, 0.4, c(255, 225, 185) },
	{ c(244, 250, 255), c(200, 225, 255), 2.5, 0.65, c(250, 252, 255) },
	{ c(255, 244, 252), c(255, 190, 225), 2.7, 0.6, c(255, 205, 235) },
	{ c(255, 232, 218), c(255, 110, 50), 2.4, 0.72, c(130, 60, 55) },
	{ c(244, 238, 255), c(170, 130, 255), 2.2, 0, c(255, 255, 255) },
}

local vigiar: () -> ()
-- mar com ondas de verdade em volta do bioma (só neste aparelho); no de doces é chocolate e no do vulcão é lava
local function encherMar(zona: number)
	local terreno: any = workspace:FindFirstChildOfClass("Terrain")
	if not terreno then
		return
	end
	pcall(function()
		terreno:Clear()
		if zona == 6 or zona == 7 then
			return
		end
		local cor = Config.mares[zona]
		terreno.WaterColor, terreno.WaterTransparency, terreno.WaterReflectance = cor, 0.35, 0.5
		terreno.WaterWaveSize, terreno.WaterWaveSpeed = 0.22, 12
		terreno:FillBlock(CFrame.new(Config.centro(zona) + Vector3.new(0, -12, -Config.biomas[zona].longe * 0.5)), Vector3.new(1400, 8, 1400), Enum.Material.Water)
	end)
end
function Ambiente.iniciar()
	iniciarAr()
	atmosfera = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosfera.Parent = Lighting
	efeito("BloomEffect", { Intensity = 0.55, Size = 22, Threshold = 1.5 })
	cores = efeito("ColorCorrectionEffect", { Saturation = 0.3, Contrast = 0.07, Brightness = 0.04 })
	sol = efeito("SunRaysEffect", { Intensity = 0.1, Spread = 0.8 })
	-- o fundo fica levemente desfocado, como numa foto
	efeito("DepthOfFieldEffect", { FocusDistance = 60, InFocusRadius = 160, NearIntensity = 0, FarIntensity = 0.12 })
	efeito("Sky", { StarCount = 5000, SunAngularSize = 14, MoonAngularSize = 16 })
	-- nuvens de verdade no céu
	local terreno = workspace:FindFirstChildOfClass("Terrain")
	if terreno then
		nuvens = terreno:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
		nuvens.Parent = terreno
	end
	-- reflexos e sombras mais bonitos
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness = 0.6, 0.8, 0.25
	Vida.iniciar()
	task.spawn(function()
		vigiar()
	end)
end

-- só o bioma atual aparece neste aparelho: deixa o jogo leve no celular
local vistos: { [Instance]: boolean } = {}
local guardados = Instance.new("Folder") -- fora do mapa
local function mostrarSo(zona: number)
	local pasta = workspace:WaitForChild("Biomas")
	for i = 1, #Config.biomas do
		local nome = "Bioma" .. i
		local chao = pasta:FindFirstChild(nome .. "Chao")
		if chao then
			(chao :: BasePart).Transparency = if i == zona then 0 else 1
		end
		local m = pasta:FindFirstChild(nome) or guardados:FindFirstChild(nome)
		if m then
			m.Parent = if i == zona then pasta else guardados
			if i == zona then
				Vida.mostrar(m, zona)
			end
		end
	end
end

-- bioma que o servidor acabou de montar: mostra o seu e esconde os dos outros
function vigiar()
	local pasta = workspace:WaitForChild("Biomas")
	pasta.ChildAdded:Connect(function(m)
		if m:IsA("Model") and not vistos[m] then
			vistos[m] = true
			task.wait(0.6) -- espera as peças chegarem
			mostrarSo(Ambiente.zona)
		end
	end)
end

function Ambiente.mudar(zona: number, vaga: number)
	Vida.vaga = vaga
	Ambiente.zona = zona
	task.spawn(function()
		if not game:IsLoaded() then
			game.Loaded:Wait()
		end
		mostrarSo(Ambiente.zona)
	end)
	task.spawn(encherMar, zona)
	local b = Config.biomas[zona]
	local a = AR[zona]
	poeira.Color = ColorSequence.new(a[1], a[2])
	poeira.Size = NumberSequence.new(a[3])
	poeira.Rate = a[4]
	poeira.Acceleration = Vector3.new(0.4, a[5] * 0.25, 0)
	Lighting.ClockTime = b.hora
	local l = LUZ[zona]
	TweenService:Create(cores, TweenInfo.new(1), { TintColor = l[1] }):Play()
	TweenService:Create(Lighting, TweenInfo.new(1), { ColorShift_Top = l[2]:Lerp(c(0, 0, 0), 0.72), Brightness = l[3] }):Play()
	sol.Enabled = zona ~= 8
	if nuvens then
		nuvens.Enabled = l[4] > 0
		nuvens.Cover, nuvens.Density, nuvens.Color = l[4], 0.5, l[5]
	end
	local ambiente = Color3.fromRGB(170, 170, 182):Lerp(b.ceu, 0.3)
	TweenService:Create(Lighting, TweenInfo.new(1), { Ambient = ambiente, OutdoorAmbient = ambiente:Lerp(Color3.new(1, 1, 1), 0.15) }):Play()
	TweenService:Create(atmosfera, TweenInfo.new(1), { Color = b.ceu, Decay = b.ceu:Lerp(Color3.new(0, 0, 0), 0.3), Density = b.neblina * 0.55, Haze = 0.6 }):Play()
end

return Ambiente
