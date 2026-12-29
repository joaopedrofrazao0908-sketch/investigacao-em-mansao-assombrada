-- AMBIENTE: céu, luz e neblina de cada mundo.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Ambiente = {}

local atmosfera: Atmosphere

function Ambiente.iniciar()
	atmosfera = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosfera.Parent = Lighting
	local brilho = Instance.new("BloomEffect")
	brilho.Intensity = 0.5
	brilho.Size = 20
	brilho.Threshold = 1.4
	brilho.Parent = Lighting
end

function Ambiente.mudar(zona: any)
	local cor, hora, neblina = Color3.fromRGB(190, 150, 200), 18, 0.25
	local mundo = Config.biomas[zona]
	if mundo then
		cor, hora, neblina = mundo.ceu, mundo.hora, mundo.neblina
	end
	Lighting.ClockTime = hora
	local ambiente = Color3.fromRGB(95, 95, 105):Lerp(cor, 0.35)
	TweenService:Create(Lighting, TweenInfo.new(1), { Ambient = ambiente, OutdoorAmbient = ambiente:Lerp(Color3.new(1, 1, 1), 0.15) }):Play()
	TweenService:Create(atmosfera, TweenInfo.new(1), { Color = cor, Decay = cor:Lerp(Color3.new(0, 0, 0), 0.4), Density = neblina, Haze = 1.5 }):Play()
end

return Ambiente
