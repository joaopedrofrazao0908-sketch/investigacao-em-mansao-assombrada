-- MUNDOS: constrói os campos de golfe de cada bioma por código quando o servidor liga.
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

-- bolha: esfera que pode ser achatada (copas, nuvens, pedras)
local function bolha(pai: Instance, nome: string, tamanho: Vector3, cf: CFrame, cor: Color3, material: Enum.Material?): Part
	local p = parte(pai, nome, tamanho, cf, cor, material or Enum.Material.SmoothPlastic)
	local malha = Instance.new("SpecialMesh")
	malha.MeshType = Enum.MeshType.Sphere
	malha.Parent = p
	return p
end

local enfeites: { [string]: (Instance, CFrame, number, Color3) -> () } = {
	-- Vale dos Filhotes: árvores redondas, cogumelos e flores
	cogumelo = function(pai, cf, s, cor)
		if s > 0.95 then
			parte(pai, "Tronco", Vector3.new(9 * s, 1.8 * s, 1.8 * s), cf * CFrame.new(0, 4.5 * s, 0) * DEITADO, Color3.fromRGB(125, 85, 55), M.Wood, Enum.PartType.Cylinder)
			for k = 0, 3 do
				local a = k * 2.1
				bolha(pai, "Copa", Vector3.new(8, 7, 8) * s, cf * CFrame.new(math.cos(a) * 2.4 * s, (10 + k) * s, math.sin(a) * 2.4 * s), Color3.fromRGB(80 + k * 14, 185 + k * 10, 70), M.Grass)
			end
		else
			parte(pai, "Caule", Vector3.new(5 * s, 1.8 * s, 1.8 * s), cf * CFrame.new(0, 2.5 * s, 0) * DEITADO, Color3.fromRGB(250, 240, 220), M.SmoothPlastic, Enum.PartType.Cylinder)
			bolha(pai, "Chapeu", Vector3.new(8, 4.4, 8) * s, cf * CFrame.new(0, 5.6 * s, 0), cor)
			for k = 0, 4 do
				local a = k * 1.26
				bolha(pai, "Pinta", Vector3.new(1.4, 0.7, 1.4) * s, cf * CFrame.new(math.cos(a) * 2.3 * s, 7.1 * s, math.sin(a) * 2.3 * s), Color3.new(1, 1, 1))
			end
		end
	end,
	arvore = function(pai, cf, s, cor)
		parte(pai, "Tronco", Vector3.new(18 * s, 2.6 * s, 2.6 * s), cf * CFrame.new(0, 9 * s, 0) * DEITADO, Color3.fromRGB(92, 66, 46), M.Wood, Enum.PartType.Cylinder)
		for k = 0, 3 do
			local d = (14 - k * 3) * s
			bolha(pai, "Folhas", Vector3.new(d, d * 0.62, d), cf * CFrame.new(0, (11 + k * 4.4) * s, 0), cor:Lerp(Color3.new(0, 0, 0), 0.25 - k * 0.08), M.Grass)
		end
	end,
	cacto = function(pai, cf, s, cor)
		bolha(pai, "Cacto", Vector3.new(3.4, 13, 3.4) * s, cf * CFrame.new(0, 5.5 * s, 0), cor)
		for _, l in { -1, 1 } do
			bolha(pai, "Braco", Vector3.new(4.6, 1.9, 1.9) * s, cf * CFrame.new(l * 2.4 * s, (5 + l) * s, 0), cor)
			bolha(pai, "Braco", Vector3.new(1.9, 5, 1.9) * s, cf * CFrame.new(l * 4 * s, (6.8 + l) * s, 0), cor)
		end
		bolha(pai, "Flor", Vector3.new(1.8, 1.2, 1.8) * s, cf * CFrame.new(0, 12 * s, 0), Color3.fromRGB(255, 110, 170))
	end,
	palmeira = function(pai, cf, s, cor)
		for k = 0, 3 do
			parte(pai, "Tronco", Vector3.new(4.4 * s, (2 - k * 0.2) * s, (2 - k * 0.2) * s), cf * CFrame.new(k * k * 0.35 * s, (2 + k * 3.8) * s, 0) * CFrame.Angles(0, 0, math.pi / 2 - 0.1 - k * 0.09), Color3.fromRGB(165, 120, 75):Lerp(Color3.fromRGB(125, 88, 55), k % 2), M.Wood, Enum.PartType.Cylinder)
		end
		for k = 0, 6 do
			local folha = cf * CFrame.new(3.4 * s, 15.6 * s, 0) * CFrame.Angles(0, k * 0.9, 0)
			bolha(pai, "Folha", Vector3.new(2, 0.5, 7) * s, folha * CFrame.Angles(-0.12, 0, 0) * CFrame.new(0, 0, -3 * s), cor)
			bolha(pai, "Folha", Vector3.new(1.6, 0.4, 5) * s, folha * CFrame.Angles(-0.6, 0, 0) * CFrame.new(0, 2.2 * s, -6.6 * s), cor:Lerp(Color3.new(0, 0, 0), 0.12))
		end
		for k = 0, 2 do
			bolha(pai, "Coco", Vector3.new(1.4, 1.4, 1.4) * s, cf * CFrame.new((3.4 + math.cos(k * 2.1)) * s, 14.6 * s, math.sin(k * 2.1) * s), Color3.fromRGB(110, 70, 45))
		end
	end,
	doce = function(pai, cf, s, cor)
		if s > 1 then -- pirulito
			parte(pai, "Palito", Vector3.new(12 * s, 0.9 * s, 0.9 * s), cf * CFrame.new(0, 6 * s, 0) * DEITADO, Color3.new(1, 1, 1), M.SmoothPlastic, Enum.PartType.Cylinder)
			for k = 0, 3 do
				local t = (8.5 - k * 2.2) * s
				parte(pai, "Pirulito", Vector3.new((1.4 + k * 0.12) * s, t, t), cf * CFrame.new(0, 14 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), if k % 2 == 0 then cor else Color3.new(1, 1, 1), M.SmoothPlastic, Enum.PartType.Cylinder)
			end
		else -- cupcake
			parte(pai, "Forminha", Vector3.new(4 * s, 6 * s, 6 * s), cf * CFrame.new(0, 2 * s, 0) * DEITADO, Color3.fromRGB(150, 220, 255), M.SmoothPlastic, Enum.PartType.Cylinder)
			for k = 0, 2 do
				bolha(pai, "Creme", Vector3.new(7.4 - k * 2, 3.4, 7.4 - k * 2) * s, cf * CFrame.new(0, (4.8 + k * 1.9) * s, 0), Color3.fromRGB(255, 240, 250):Lerp(cor, k * 0.15))
			end
			bolha(pai, "Cereja", Vector3.new(1.9, 1.9, 1.9) * s, cf * CFrame.new(0, 11 * s, 0), Color3.fromRGB(230, 30, 60))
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

local function placa(pai: Instance, texto: string, cf: CFrame, cor: Color3, distancia: number?)
	local p = parte(pai, "Placa", Vector3.new(1, 1, 1), cf, cor, M.SmoothPlastic)
	p.Transparency = 1
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(26, 5)
	g.MaxDistance = distancia or 400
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

local function parede(pai: Instance, tamanho: Vector3, pos: Vector3)
	local p = parte(pai, "Limite", tamanho, CFrame.new(pos), Color3.new(), M.SmoothPlastic)
	p.Transparency = 1
	p.CanCollide = true
end

local function construirBioma(i: number)
	local info = Config.biomas[i]
	local centro = Config.centro(i)
	local larg, longe = Config.larguraBioma(i), info.longe
	local sorte = Random.new(500 + i)
	local m = Instance.new("Model")
	m.Name = "Bioma" .. i
	local comp = longe * 1.12 + 110 -- campo inteiro, com o espaço atrás da saída
	local meioZ = 60 - comp / 2

	local chao = parte(m, "Chao", Vector3.new(larg + 160, 20, comp + 160), CFrame.new(centro + Vector3.new(0, -10, meioZ)), info.chao, info.material)
	chao.CanCollide, chao.CanQuery = true, true
	for _, l in { -1, 1 } do
		parede(m, Vector3.new(4, 200, comp), centro + Vector3.new(l * larg / 2, 90, meioZ))
		parede(m, Vector3.new(larg, 200, 4), centro + Vector3.new(0, 90, meioZ + l * comp / 2))
	end
	-- faixas de grama cortada, com a distância escrita
	local passo = longe / 13
	for k = 0, 13 do
		if k % 2 == 0 then
			parte(m, "Faixa", Vector3.new(larg, 0.1, passo), CFrame.new(centro + Vector3.new(0, 0.02, -k * passo - passo / 2)), info.chao2, info.material)
		end
	end
	for k = 1, 4 do
		local z = longe * k / 4
		for _, l in { -1, 1 } do
			placa(m, math.floor(z) .. " m", CFrame.new(centro + Vector3.new(l * larg * 0.42 * (0.45 + k * 0.13), 5 + k * 2, -z)), Color3.new(1, 1, 1), 1000)
		end
	end
	-- morros em volta
	for k = 0, 33 do
		local a = k / 34 * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local t = 1 / math.max(math.abs(dir.X) / (larg / 2 + 34), math.abs(dir.Z) / (comp / 2 + 34))
		local h = sorte:NextNumber(40, 90)
		bolha(m, "Morro", Vector3.new(sorte:NextNumber(70, 120), h, sorte:NextNumber(70, 120)), CFrame.new(centro + dir * t + Vector3.new(0, 0, meioZ)) * CFrame.Angles(0, a, 0), info.chao:Lerp(Color3.new(0, 0, 0), sorte:NextNumber(0.08, 0.3)), info.material)
	end
	-- enfeites, longe dos buracos e do meio do campo
	local feitos = 0
	for _ = 1, 500 do
		if feitos >= 42 then
			break
		end
		local p = Vector3.new(sorte:NextNumber(-larg / 2 + 8, larg / 2 - 8), 0, sorte:NextNumber(meioZ - comp / 2 + 8, 40))
		local livre = math.abs(p.X) > 34 + math.max(0, -p.Z) * 0.2
		for _, b in info.buracos do
			livre = livre and (b.pos - p).Magnitude > b.raio * 1.8 + 8
		end
		if livre then
			feitos += 1
			enfeites[info.enfeite](m, CFrame.new(centro + p) * CFrame.Angles(0, sorte:NextNumber(0, 6), 0), sorte:NextNumber(0.6, 1.3) * (1 + longe / 700), info.enfeiteCor)
		end
	end
	for k = 1, 9 do
		local p = centro + Vector3.new(sorte:NextNumber(-larg / 2, larg / 2), sorte:NextNumber(100, 140) + longe * 0.25, -k * comp / 9 + 50)
		for q = -1, 1 do
			bolha(m, "Nuvem", Vector3.new(38 - math.abs(q) * 10, 14 - math.abs(q) * 3, 24), CFrame.new(p + Vector3.new(q * 16, -math.abs(q) * 2, 0)), Color3.new(1, 1, 1):Lerp(info.ceu, 0.2)).CastShadow = false
		end
	end
	-- buracos: green, copo, bandeira e facho de luz
	for k, b in info.buracos do
		local p = centro + b.pos
		local cor = if b.dourado then Color3.fromRGB(255, 200, 40) else ({ Color3.fromRGB(70, 170, 255), Color3.fromRGB(255, 80, 90) })[k]
		local t = 1 + longe / 260
		parte(m, "Green", Vector3.new(0.12, b.raio * 3.2, b.raio * 3.2), CFrame.new(p + Vector3.new(0, 0.08, 0)) * DEITADO, info.chao:Lerp(Color3.fromRGB(120, 235, 100), 0.6), M.SmoothPlastic, Enum.PartType.Cylinder)
		parte(m, "Borda", Vector3.new(0.12, 5.4 * t, 5.4 * t), CFrame.new(p + Vector3.new(0, 0.18, 0)) * DEITADO, Color3.new(1, 1, 1), M.SmoothPlastic, Enum.PartType.Cylinder)
		parte(m, "Copo", Vector3.new(0.12, 4.6 * t, 4.6 * t), CFrame.new(p + Vector3.new(0, 0.24, 0)) * DEITADO, Color3.fromRGB(15, 15, 20), M.SmoothPlastic, Enum.PartType.Cylinder)
		parte(m, "Mastro", Vector3.new(16 * t, 0.5 * t, 0.5 * t), CFrame.new(p + Vector3.new(0, 8 * t, 0)) * DEITADO, Color3.new(1, 1, 1), M.SmoothPlastic, Enum.PartType.Cylinder)
		local bandeira = Instance.new("WedgePart")
		bandeira.Name, bandeira.Anchored, bandeira.CanCollide, bandeira.CanTouch, bandeira.CanQuery = "Bandeira", true, false, false, false
		bandeira.Size, bandeira.Color = Vector3.new(0.3, 4.5 * t, 7 * t), cor
		bandeira.CFrame = CFrame.new(p + Vector3.new(3.6 * t, 13.6 * t, 0)) * CFrame.Angles(0, -math.pi / 2, 0)
		bandeira.Parent = m
		local facho = parte(m, "Facho", Vector3.new(130, 2.2 * t, 2.2 * t), CFrame.new(p + Vector3.new(0, 65, 0)) * DEITADO, cor, M.Neon, Enum.PartType.Cylinder)
		facho.Transparency = 0.75
		facho.CastShadow = false
		placa(m, (if b.dourado then "DOURADO  " else "") .. "x" .. b.premio, CFrame.new(p + Vector3.new(0, 19 * t, 0)), cor, 1200)
	end
	-- saída: um tapete para cada jogador
	parte(m, "Saida", Vector3.new(Config.VAGAS * 7 + 8, 0.3, 18), CFrame.new(centro + Vector3.new(0, 0.12, 2)), Color3.fromRGB(245, 245, 250), M.SmoothPlastic)
	for v = 1, Config.VAGAS do
		parte(m, "Tapete", Vector3.new(6, 0.2, 15), CFrame.new(Config.tee(i, v) + Vector3.new(0, 0.24, 2)), if v % 2 == 0 then Color3.fromRGB(70, 185, 90) else Color3.fromRGB(90, 205, 105), M.Grass)
		parte(m, "Pino", Vector3.new(0.7, 0.35, 0.35), CFrame.new(Config.tee(i, v) + Vector3.new(0, 0.6, 0)) * DEITADO, Color3.fromRGB(255, 110, 60), M.SmoothPlastic, Enum.PartType.Cylinder)
	end
	placa(m, info.nome, CFrame.new(centro + Vector3.new(0, 26, 34)), Color3.new(1, 1, 1))
	m.Parent = pasta
end

function Mundos.construir()
	pasta = Instance.new("Folder")
	pasta.Name = "Biomas"
	for i = 1, #Config.biomas do
		construirBioma(i)
	end
	pasta.Parent = workspace
	local chaoPadrao = workspace:FindFirstChild("Baseplate")
	if chaoPadrao then
		chaoPadrao:Destroy()
	end
end

return Mundos
