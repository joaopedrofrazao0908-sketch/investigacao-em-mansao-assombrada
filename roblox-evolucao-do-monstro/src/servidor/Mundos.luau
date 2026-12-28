-- MUNDOS: constrói os cenários por código quando o servidor liga.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartilhado.Config)
local Mundos = {}

local pasta: Folder

local function parte(pai: Instance, nome: string, tamanho: Vector3, cf: CFrame, cor: Color3, material: Enum.Material, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Size = tamanho
	p.CFrame = cf
	p.Color = cor
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if forma then
		p.Shape = forma
	end
	p.Parent = pai
	return p
end

local DEITADO = CFrame.Angles(0, 0, math.pi / 2) -- cilindros do Roblox apontam para o eixo X
local M = Enum.Material

local enfeites: { [string]: (Instance, CFrame, number, Color3) -> () } = {
	cogumelo = function(pai, cf, s, cor)
		parte(pai, "Caule", Vector3.new(7 * s, 1.6 * s, 1.6 * s), cf * CFrame.new(0, 3.5 * s, 0) * DEITADO, Color3.fromRGB(235, 225, 200), M.SmoothPlastic, Enum.PartType.Cylinder)
		parte(pai, "Chapeu", Vector3.new(2 * s, 8 * s, 8 * s), cf * CFrame.new(0, 7.5 * s, 0) * DEITADO, cor, M.SmoothPlastic, Enum.PartType.Cylinder)
		parte(pai, "Topo", Vector3.new(1.4 * s, 5.4 * s, 5.4 * s), cf * CFrame.new(0, 9 * s, 0) * DEITADO, cor:Lerp(Color3.new(1, 1, 1), 0.2), M.SmoothPlastic, Enum.PartType.Cylinder)
	end,
	arvore = function(pai, cf, s, cor)
		parte(pai, "Tronco", Vector3.new(16 * s, 2.4 * s, 2.4 * s), cf * CFrame.new(0, 8 * s, 0) * DEITADO, Color3.fromRGB(80, 58, 42), M.Wood, Enum.PartType.Cylinder)
		for k = 0, 2 do
			local d = (13 - k * 3.2) * s
			parte(pai, "Folhas", Vector3.new(d, d, d), cf * CFrame.new(0, (13 + k * 5) * s, 0), cor:Lerp(Color3.new(0, 0, 0), 0.2 - k * 0.1), M.Grass, Enum.PartType.Ball)
		end
	end,
	cacto = function(pai, cf, s, cor)
		parte(pai, "Cacto", Vector3.new(11 * s, 2.6 * s, 2.6 * s), cf * CFrame.new(0, 5.5 * s, 0) * DEITADO, cor, M.SmoothPlastic, Enum.PartType.Cylinder)
		for _, l in { -1, 1 } do
			parte(pai, "Braco", Vector3.new(3.6 * s, 1.6 * s, 1.6 * s), cf * CFrame.new(l * 2 * s, (5 + l) * s, 0), cor, M.SmoothPlastic, Enum.PartType.Cylinder)
			parte(pai, "Braco", Vector3.new(4 * s, 1.6 * s, 1.6 * s), cf * CFrame.new(l * 3.6 * s, (6.4 + l) * s, 0) * DEITADO, cor, M.SmoothPlastic, Enum.PartType.Cylinder)
		end
	end,
	cristal = function(pai, cf, s, cor)
		for k = 0, 3 do
			local a = k * 1.7
			local h = (12 - k * 2) * s
			local c = parte(pai, "Cristal", Vector3.new(2 * s, h, 2 * s), cf * CFrame.new(math.cos(a) * k * s, h * 0.4, math.sin(a) * k * s) * CFrame.Angles(math.sin(a) * 0.12 * k, a, -math.cos(a) * 0.12 * k), cor, M.Glass)
			c.Transparency = 0.25
		end
	end,
	lava = function(pai, cf, s, cor)
		parte(pai, "Poca", Vector3.new(0.3, 16 * s, 16 * s), cf * CFrame.new(0, 0.12, 0) * DEITADO, cor, M.Neon, Enum.PartType.Cylinder)
		for k = 0, 2 do
			local a = k * 2.2
			parte(pai, "Rocha", Vector3.new(4 * s, (7 + k * 3) * s, 4 * s), cf * CFrame.new(math.cos(a) * 8 * s, 2.5 * s, math.sin(a) * 8 * s) * CFrame.Angles(0.15, a, 0.12), Color3.fromRGB(45, 36, 38), M.Basalt)
		end
	end,
	obelisco = function(pai, cf, s, cor)
		parte(pai, "Obelisco", Vector3.new(3 * s, 16 * s, 3 * s), cf * CFrame.new(0, 7 * s, 0) * CFrame.Angles(0.06, 0, 0.08), Color3.fromRGB(35, 26, 60), M.Slate)
		parte(pai, "Runa", Vector3.new(3.2 * s, 1 * s, 3.2 * s), cf * CFrame.new(0, 10 * s, 0) * CFrame.Angles(0.06, 0, 0.08), cor, M.Neon)
		parte(pai, "Orbe", Vector3.new(2.6 * s, 2.6 * s, 2.6 * s), cf * CFrame.new(0, 18.5 * s, 0), cor, M.Neon, Enum.PartType.Ball)
	end,
}

local function placa(pai: Instance, texto: string, cf: CFrame, cor: Color3)
	local p = parte(pai, "Placa", Vector3.new(1, 1, 1), cf, cor, M.SmoothPlastic)
	p.Transparency = 1
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(26, 5)
	g.MaxDistance = 260
	g.LightInfluence = 0
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = texto
	t.TextColor3 = cor
	t.TextStrokeTransparency = 0.2
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.Parent = g
end

local function portal(pai: Instance, pos: Vector3, texto: string, cor: Color3)
	parte(pai, "Portal", Vector3.new(1, 17, 17), CFrame.new(pos + Vector3.new(0, 8.5, 0)) * CFrame.Angles(0, math.pi / 2, 0), cor, M.Neon, Enum.PartType.Cylinder).Transparency = 0.35
	for k = 0, 11 do
		local a = k / 12 * math.pi * 2
		parte(pai, "Aro", Vector3.new(4.8, 2.6, 2.6), CFrame.new(pos + Vector3.new(math.cos(a) * 9, 8.5 + math.sin(a) * 9, 0)) * CFrame.Angles(0, 0, a + math.pi / 2), Color3.fromRGB(70, 66, 80), M.Slate)
	end
	placa(pai, texto, CFrame.new(pos + Vector3.new(0, 22, 0)), Color3.new(1, 1, 1))
end

local function parede(pai: Instance, tamanho: Vector3, pos: Vector3)
	local p = parte(pai, "Limite", tamanho, CFrame.new(pos), Color3.new(), M.SmoothPlastic)
	p.Transparency = 1
	p.CanCollide = true
end

local function construirMundo(i: number)
	local info = Config.mundos[i]
	local centro = Config.centroMundo(i)
	local tam = Config.TAMANHO_MUNDO
	local meio = tam / 2
	local sorte = Random.new(1000 + i)
	local m = Instance.new("Model")
	m.Name = "Mundo" .. i

	local chao = parte(m, "Chao", Vector3.new(tam + 160, 20, tam + 160), CFrame.new(centro - Vector3.new(0, 10, 0)), info.chao, info.material)
	chao.CanCollide = true
	chao.CanQuery = true

	-- limites invisíveis + morros em volta
	for _, l in { -1, 1 } do
		parede(m, Vector3.new(4, 240, tam), centro + Vector3.new(l * (meio + 2), 110, 0))
		parede(m, Vector3.new(tam, 240, 4), centro + Vector3.new(0, 110, l * (meio + 2)))
	end
	for k = 0, 43 do
		local a = k / 44 * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local escala = (meio + 42) / math.max(math.abs(dir.X), math.abs(dir.Z))
		local h = sorte:NextNumber(38, 85)
		parte(m, "Morro", Vector3.new(sorte:NextNumber(40, 58), h, sorte:NextNumber(40, 58)),
			CFrame.new(centro + dir * escala + Vector3.new(0, h * 0.3, 0)) * CFrame.Angles(sorte:NextNumber(-0.2, 0.2), sorte:NextNumber(0, 3), sorte:NextNumber(-0.2, 0.2)),
			info.chao:Lerp(Color3.new(0, 0, 0), sorte:NextNumber(0.15, 0.4)), info.material)
	end

	-- trilha do ponto de partida até o chefe
	for k = 0, 17 do
		local d = sorte:NextNumber(12, 18)
		parte(m, "Trilha", Vector3.new(0.2, d, d), CFrame.new(centro + Vector3.new(math.sin(k * 0.7) * 14, 0.05 + k * 0.002, 140 - k * 12.5)) * DEITADO, info.chao:Lerp(Color3.new(1, 1, 1), 0.13), info.material, Enum.PartType.Cylinder)
	end

	-- enfeites do tema
	local criados = 0
	for _ = 1, 400 do
		if criados >= 60 then
			break
		end
		local x, z = sorte:NextNumber(-meio + 12, meio - 12), sorte:NextNumber(-meio + 12, meio - 12)
		local longeTrilha = math.abs(x) > 28
		local longeChefe = Vector2.new(x, z + 130).Magnitude > 58
		local longePortal = z < 135 or math.abs(x) > 75
		if longeTrilha and longeChefe and longePortal then
			criados += 1
			enfeites[info.enfeite](m, CFrame.new(centro + Vector3.new(x, 0, z)) * CFrame.Angles(0, sorte:NextNumber(0, 6), 0), sorte:NextNumber(0.6, 1.5), info.enfeiteCor)
		end
	end

	-- ninho do chefe
	local ninho = Config.posicaoChefe(i)
	parte(m, "Ninho", Vector3.new(0.4, 104, 104), CFrame.new(ninho + Vector3.new(0, 0.12, 0)) * DEITADO, info.chao:Lerp(Color3.new(0, 0, 0), 0.45), M.Slate, Enum.PartType.Cylinder)
	for k = 0, 13 do
		local a = k / 14 * math.pi * 2
		if math.abs(a - math.pi / 2) > 0.35 then -- deixa a entrada aberta
			local h = sorte:NextNumber(10, 22)
			parte(m, "Pilar", Vector3.new(5, h, 5), CFrame.new(ninho + Vector3.new(math.cos(a) * 53, h * 0.4, math.sin(a) * 53)) * CFrame.Angles(math.sin(a) * 0.18, -a, 0), Color3.fromRGB(70, 65, 75), M.Slate)
			parte(m, "Chama", Vector3.new(2.6, 2.6, 2.6), CFrame.new(ninho + Vector3.new(math.cos(a) * 52, h * 0.9 + 3, math.sin(a) * 52)), info.chefe.visual.brilho, M.Neon, Enum.PartType.Ball)
		end
	end
	placa(m, "CHEFÃO: " .. info.chefe.nome, CFrame.new(ninho + Vector3.new(0, 34, 50)), Color3.fromRGB(255, 90, 80))

	-- ponto de partida e portais
	parte(m, "Partida", Vector3.new(0.4, 34, 34), CFrame.new(Config.nascimento(i) + Vector3.new(0, 0.1, 0)) * DEITADO, info.enfeiteCor, M.SmoothPlastic, Enum.PartType.Cylinder)
	placa(m, info.nome, CFrame.new(centro + Vector3.new(0, 20, 192)), Color3.new(1, 1, 1))
	local seguinte, anterior = Config.mundos[i + 1], Config.mundos[i - 1]
	if seguinte then
		portal(m, centro + Vector3.new(45, 0, 185), seguinte.nome .. " (nível " .. seguinte.nivel .. ")", seguinte.enfeiteCor)
	end
	if anterior then
		portal(m, centro + Vector3.new(-45, 0, 185), "Voltar: " .. anterior.nome, anterior.enfeiteCor)
	end
	m.Parent = pasta
end

local function construirArena()
	local c, r = Config.CENTRO_ARENA, Config.arena.raio
	local m = Instance.new("Model")
	m.Name = "Arena"
	local base = parte(m, "Base", Vector3.new(r * 2 + 120, 20, r * 2 + 120), CFrame.new(c - Vector3.new(0, 10, 0)), Color3.fromRGB(70, 60, 85), M.Slate)
	base.CanCollide = true
	base.CanQuery = true
	parte(m, "Piso", Vector3.new(0.3, r * 2, r * 2), CFrame.new(c + Vector3.new(0, 0.1, 0)) * DEITADO, Color3.fromRGB(205, 175, 125), M.Sand, Enum.PartType.Cylinder)
	parte(m, "Marca", Vector3.new(0.3, 40, 40), CFrame.new(c + Vector3.new(0, 0.16, 0)) * DEITADO, Color3.fromRGB(180, 60, 60), M.Slate, Enum.PartType.Cylinder)
	local lados = 28
	for k = 0, lados - 1 do
		local a = k / lados * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local larg = 2 * math.pi * r / lados + 3
		-- barreira que segura os lutadores
		local b = parte(m, "Barreira", Vector3.new(larg, 220, 4), CFrame.lookAt(c + dir * (r + 2) + Vector3.new(0, 110, 0), c + Vector3.new(0, 110, 0)), Color3.new(), M.SmoothPlastic)
		b.Transparency = 1
		b.CanCollide = true
		for andar = 0, 2 do
			parte(m, "Arquibancada", Vector3.new(larg + andar * 3, 10 + andar * 9, 11), CFrame.lookAt(c + dir * (r + 9 + andar * 11) + Vector3.new(0, 5 + andar * 4.5, 0), c + Vector3.new(0, 5 + andar * 4.5, 0)),
				Color3.fromRGB(120, 105, 135):Lerp(Color3.fromRGB(60, 50, 80), andar / 3), M.Brick)
		end
		if k % 4 == 0 then
			parte(m, "Torre", Vector3.new(6, 48, 6), CFrame.new(c + dir * (r + 42) + Vector3.new(0, 24, 0)), Color3.fromRGB(75, 62, 95), M.Slate)
			parte(m, "Tocha", Vector3.new(6, 6, 6), CFrame.new(c + dir * (r + 42) + Vector3.new(0, 52, 0)), Color3.fromRGB(255, 150, 50), M.Neon, Enum.PartType.Ball)
		end
	end
	m.Parent = pasta
end

function Mundos.construir()
	pasta = Instance.new("Folder")
	pasta.Name = "Mundos"
	for i = 1, #Config.mundos do
		construirMundo(i)
	end
	construirArena()
	pasta.Parent = workspace
	local chaoPadrao = workspace:FindFirstChild("Baseplate")
	if chaoPadrao then
		chaoPadrao:Destroy()
	end
end

return Mundos
