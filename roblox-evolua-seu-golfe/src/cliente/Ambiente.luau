-- AMBIENTE: céu, luz e cores vivas de cada bioma.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Terreno = require(script.Parent:WaitForChild("Terreno"))
local Vida = require(script.Parent:WaitForChild("Vida"))
local Detalhes = require(script.Parent:WaitForChild("Detalhes"))
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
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
	{ c(210, 246, 255), c(140, 220, 240), 0.4, 38, 5 }, { c(120, 230, 255), c(255, 130, 220), 0.3, 18, 1 },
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
	poeira.LightEmission = 0.3
	poeira.LightInfluence = 0
	poeira.RotSpeed = NumberRange.new(-60, 60)
	poeira.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.3), NumberSequenceKeypoint.new(0.8, 0.3), NumberSequenceKeypoint.new(1, 1) })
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
	{ c(255, 232, 218), c(255, 130, 70), 3.1, 0.6, c(130, 60, 55) },
	{ c(244, 238, 255), c(170, 130, 255), 2.2, 0, c(255, 255, 255) },
	{ c(214, 242, 250), c(120, 214, 236), 2.3, 0, c(255, 255, 255) },
	{ c(240, 236, 255), c(150, 130, 255), 2.3, 0.35, c(96, 70, 150) },
}

local fundo: any, brilho: any = nil, nil
local rate = 0
local vigiar: () -> ()
function Ambiente.iniciar()
	iniciarAr()
	atmosfera = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosfera.Parent = Lighting
	brilho = efeito("BloomEffect", { Intensity = 0.16, Size = 26, Threshold = 1.95 })
	cores = efeito("ColorCorrectionEffect", { Saturation = 0.07, Contrast = 0.16, Brightness = 0.02 })
	sol = efeito("SunRaysEffect", { Intensity = 0.11, Spread = 0.85 })
	-- o fundo fica levemente desfocado, como numa foto
	fundo = efeito("DepthOfFieldEffect", { FocusDistance = 60, InFocusRadius = 160, NearIntensity = 0, FarIntensity = 0.12 })
	efeito("Sky", { StarCount = 5000, SunAngularSize = 9, MoonAngularSize = 16 })
	-- nuvens de verdade no céu
	local terreno = workspace:FindFirstChildOfClass("Terrain")
	if terreno then
		nuvens = terreno:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
		nuvens.Parent = terreno
	end
	-- reflexos e sombras mais bonitos
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness = 1, 1, 0.16
	Lighting.ExposureCompensation = 0.06
	Vida.iniciar()
	Detalhes.iniciar()
	Qualidade.aoMudar(function(q)
		Lighting.GlobalShadows = q.sombra > 0
		brilho.Enabled, sol.Enabled = q.efeitos >= 1, q.efeitos >= 1 and Ambiente.zona < 8
		fundo.Enabled = q.efeitos >= 2
		poeira.Rate = rate * q.particulas
	end)
	task.spawn(function()
		vigiar()
	end)
end

-- só o bioma atual aparece neste aparelho: deixa o jogo leve no celular
local vistos: { [Instance]: boolean } = {}
local completos: { [Instance]: boolean } = {}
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
			-- as peças chegam aos poucos pela internet: só mexe no bioma quando ele está completo
			local total = (m:GetAttribute("Total") or 0) :: number
			local limite = os.clock() + 30
			while not completos[m] and #m:GetDescendants() < total and os.clock() < limite do
				task.wait(0.25)
			end
			completos[m] = true
			if Ambiente.zona ~= zona then
				return -- viajou enquanto esperava
			end
			m.Parent = if i == zona then pasta else guardados
			if i == zona then
				Vida.mostrar(m, zona)
				Detalhes.mostrar(m)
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
	task.spawn(Terreno.esculpir, zona, vaga)
	local b = Config.biomas[zona]
	local a = AR[zona]
	poeira.Color = ColorSequence.new(a[1], a[2])
	poeira.Size = NumberSequence.new(a[3])
	rate = a[4]
	poeira.Rate = rate * Qualidade.atual().particulas
	poeira.Acceleration = Vector3.new(0.4, a[5] * 0.25, 0)
	Lighting.ClockTime = b.hora
	local l = LUZ[zona]
	TweenService:Create(cores, TweenInfo.new(1), { TintColor = l[1] }):Play()
	TweenService:Create(Lighting, TweenInfo.new(1), { ColorShift_Top = l[2]:Lerp(c(0, 0, 0), 0.72), Brightness = l[3] }):Play()
	sol.Enabled = zona < 8 and Qualidade.atual().efeitos >= 1
	Detalhes.claridade = if zona >= 7 or zona == 5 then 1.5 else 0.7
	if nuvens then
		nuvens.Enabled = l[4] > 0
		nuvens.Cover, nuvens.Density, nuvens.Color = l[4], 0.5, l[5]
	end
	local ambiente = Color3.fromRGB(112, 116, 126):Lerp(b.ceu, 0.22)
	TweenService:Create(Lighting, TweenInfo.new(1), { Ambient = ambiente, OutdoorAmbient = ambiente:Lerp(Color3.new(1, 1, 1), 0.15) }):Play()
	TweenService:Create(atmosfera, TweenInfo.new(1), { Color = b.ceu, Decay = b.ceu:Lerp(Color3.new(0, 0, 0), 0.3), Density = b.neblina * 0.95, Haze = 1.9, Glare = 0.45, Offset = 0.2 }):Play()
end

return Ambiente
