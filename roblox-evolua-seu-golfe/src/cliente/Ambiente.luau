-- AMBIENTE: céu, luz e cores vivas de cada bioma.
local Lighting = game:GetService("Lighting")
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

function Ambiente.iniciar()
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
				chao.Parent = pasta -- o chão fica sempre, para ninguém cair ao viajar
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
	Lighting.ClockTime = b.hora
	local ambiente = Color3.fromRGB(135, 135, 150):Lerp(b.ceu, 0.3)
	TweenService:Create(Lighting, TweenInfo.new(1), { Ambient = ambiente, OutdoorAmbient = ambiente:Lerp(Color3.new(1, 1, 1), 0.15) }):Play()
	TweenService:Create(atmosfera, TweenInfo.new(1), { Color = b.ceu, Decay = b.ceu:Lerp(Color3.new(0, 0, 0), 0.3), Density = b.neblina * 0.75, Haze = 0.6 }):Play()
end

return Ambiente
