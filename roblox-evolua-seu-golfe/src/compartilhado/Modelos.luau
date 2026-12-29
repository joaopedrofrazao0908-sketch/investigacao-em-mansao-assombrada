-- MODELOS: constrói os tacos e as bolas em 3D, só com peças do próprio Roblox.
local Config = require(script.Parent.Config)
local Modelos = {}
local V, C = Vector3.new, CFrame.new
local BRANCO = Color3.fromRGB(255, 255, 255)
local function A(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- cria peças em volta de uma raiz. presa = soldada (na mão); senão, ancorada
local function oficina(nome: string, s: number, presa: boolean)
	local m = Instance.new("Model")
	m.Name = nome
	local raiz: BasePart
	local function P(tam: Vector3, cor: Color3, cf: CFrame, forma: string?, material: Enum.Material?): BasePart
		local p: any = Instance.new(if forma == "cunha" then "WedgePart" else "Part")
		p.Size = tam * s
		p.Color = cor
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
		p.Anchored = not presa
		p.CFrame = C(cf.Position * s) * cf.Rotation
		if forma == "cilindro" then
			p.Shape = Enum.PartType.Cylinder
		elseif forma == "bolha" then
			local malha = Instance.new("SpecialMesh")
			malha.MeshType = Enum.MeshType.Sphere
			malha.Parent = p
		end
		if raiz and presa then
			local solda = Instance.new("Weld")
			solda.Part0, solda.Part1, solda.C0 = raiz, p, p.CFrame
			solda.Parent = p
		end
		if not raiz then
			raiz = p
			m.PrimaryPart = p
		end
		p.Parent = m
		return p
	end
	return m, P
end
local function faiscas(p: BasePart, cor: Color3, tam: number, quantas: number)
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(cor)
	e.LightEmission = 0.8
	e.Rate = quantas
	e.Lifetime = NumberRange.new(0.4, 0.9)
	e.Speed = NumberRange.new(0.5, 2)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, tam), NumberSequenceKeypoint.new(1, 0) })
	e.Parent = p
end

local function contornar(m: Model)
	local h = Instance.new("Highlight")
	h.FillTransparency = 1
	h.OutlineColor = Color3.new(0, 0, 0)
	h.OutlineTransparency = 0
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = m
end
Modelos.contornar = contornar

local ARCO = { Color3.fromRGB(255, 60, 70), Color3.fromRGB(255, 160, 40), Color3.fromRGB(255, 240, 60), Color3.fromRGB(70, 230, 90), Color3.fromRGB(60, 150, 255), Color3.fromRGB(190, 80, 255) }
-- cor da aura (o Arco-Íris usa todas)
function Modelos.corAura(n: number): ColorSequence
	local h = Config.halteres[n]
	if h.estilo ~= "arcoiris" then
		return ColorSequence.new(h.aura:Lerp(BRANCO, 0.35), h.aura)
	end
	local pontos = {}
	for k, c in ARCO do
		pontos[k] = ColorSequenceKeypoint.new((k - 1) / (#ARCO - 1), c)
	end
	return ColorSequence.new(pontos)
end
-- chamas de energia subindo; quantas = partículas por segundo
function Modelos.chamas(pai: Instance, n: number, tam: number, quantas: number)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Aura"
	e.Texture = "rbxasset://textures/particles/fire_main.dds"
	e.Color = Modelos.corAura(n)
	e.LightEmission = 0.9
	e.LightInfluence = 0
	e.Rate = quantas
	e.Lifetime = NumberRange.new(0.4, 0.8)
	e.Speed = NumberRange.new(tam, tam * 2)
	e.Acceleration = V(0, tam * 5, 0)
	e.SpreadAngle = Vector2.new(35, 35)
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, tam * 0.7), NumberSequenceKeypoint.new(0.3, tam), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = pai
end

local DEITADO = A(0, 0, 90)
-- O punho fica na origem; o cabo desce até a cabeça, que aponta para a frente (-Z)
function Modelos.taco(n: number, presa: boolean?): Model
	local t = Config.tacos[n]
	local s = 0.9 + n * 0.055
	local m, P = oficina(t.nome, s, presa == true)
	local neon = Enum.Material.Neon
	P(V(0.8, 0.26, 0.26), Color3.fromRGB(35, 35, 45), C(0, 0, 0) * DEITADO, "cilindro") -- punho (raiz)
	for k = 0, 2 do
		P(V(0.08, 0.3, 0.3), t.brilho, C(0, 0.25 - k * 0.25, 0) * DEITADO, "cilindro")
	end
	P(V(3, 0.16, 0.16), t.cabo, C(0, -1.85, 0) * DEITADO, "cilindro")
	local y = -3.4
	local cabeca: BasePart
	if t.estilo == "graveto" then
		cabeca = P(V(0.3, 0.32, 1.1), t.cabeca, C(0, y, -0.35) * A(-14, 0, 0), "bolha", Enum.Material.Wood)
		P(V(0.8, 0.1, 0.1), t.cabo, C(0.22, -2, 0) * A(0, 0, 42), "cilindro", Enum.Material.Wood)
		P(V(0.4, 0.08, 0.28), t.brilho, C(0.55, -1.7, 0) * A(0, 0, 35), "bolha")
		P(V(0.36, 0.08, 0.24), t.brilho, C(0.42, -1.5, 0.1) * A(0, 40, 60), "bolha")
	elseif t.estilo == "madeira" then
		cabeca = P(V(0.7, 0.6, 1.3), t.cabeca, C(0, y, -0.4), "bolha", Enum.Material.Wood)
		P(V(0.74, 0.3, 0.5), t.brilho, C(0, y - 0.02, -0.75), "bolha")
	elseif t.estilo == "ferro" then
		cabeca = P(V(0.24, 0.75, 1.25), t.cabeca, C(0, y, -0.42) * A(-8, 0, 0), nil, Enum.Material.Metal)
		P(V(0.36, 0.22, 1.3), t.cabeca:Lerp(Color3.new(), 0.2), C(0, y - 0.3, -0.42) * A(-8, 0, 0), nil, Enum.Material.Metal)
		for k = 0, 2 do
			P(V(0.28, 0.05, 0.85), t.brilho, C(0, y - 0.05 + k * 0.14, -0.45) * A(-8, 0, 0))
		end
	elseif t.estilo == "cristal" then
		cabeca = P(V(0.5, 0.7, 1.2), t.cabeca, C(0, y, -0.4) * A(12, 0, 45), nil, Enum.Material.Glass)
		for k = 0, 4 do
			P(V(0.22, 0.75 - k * 0.07, 0.22), if k % 2 == 0 then t.brilho else t.cabeca, C((k % 2 - 0.5) * 0.4, y + 0.3, 0.1 - k * 0.26) * A(k * 14 - 25, 0, (k % 2 - 0.5) * -50), nil, if k % 2 == 0 then neon else Enum.Material.Glass)
		end
	elseif t.estilo == "martelo" then
		cabeca = P(V(1, 1, 1.9), t.cabeca, C(0, y, -0.1), nil, Enum.Material.Basalt)
		for _, z in { -1, 0.8 } do
			P(V(1.15, 1.15, 0.25), t.cabeca:Lerp(Color3.new(), 0.3), C(0, y, z), nil, Enum.Material.Slate)
		end
		for k = 0, 3 do
			P(V(1.05, 0.12, 0.55), t.brilho, C(0, y - 0.3 + k * 0.2, -0.6 + k * 0.35) * A(k * 50, 0, 0), nil, neon)
		end
	elseif t.estilo == "raio" then
		cabeca = P(V(0.4, 0.5, 1), t.cabeca, C(0, y, -0.25) * A(-20, 0, 0), nil, neon)
		P(V(0.36, 0.4, 0.9), t.cabeca, C(0, y + 0.22, -0.85) * A(28, 0, 0), nil, neon)
		P(V(0.3, 0.3, 0.8), t.brilho, C(0, y + 0.05, -1.45) * A(-25, 0, 0), "cunha", neon)
		for k = 0, 2 do
			P(V(0.1, 0.5, 0.1), t.brilho, C((k % 2 - 0.5) * 0.24, -1 - k * 0.7, 0) * A(0, 0, (k % 2 - 0.5) * 70), nil, neon)
		end
	elseif t.estilo == "neon" then
		cabeca = P(V(0.5, 0.75, 1.4), Color3.fromRGB(30, 28, 50), C(0, y, -0.45))
		for _, q in { -1, 1 } do
			P(V(0.56, 0.1, 1.46), if q > 0 then t.cabeca else t.brilho, C(0, y + q * 0.32, -0.45), nil, neon)
		end
		for k = 0, 4 do
			P(V(0.1, 0.26, 0.26), if k % 2 == 0 then t.cabeca else t.brilho, C(0, -0.7 - k * 0.5, 0) * DEITADO, "cilindro", neon)
		end
	elseif t.estilo == "galaxia" then
		cabeca = P(V(1.25, 1.25, 1.25), t.cabeca, C(0, y, -0.2), "bolha")
		P(V(0.06, 2.1, 2.1), t.brilho, C(0, y, -0.2) * A(0, 0, 72), "cilindro", neon)
		for k = 0, 7 do
			local a = k * 0.8
			P(V(0.13, 0.13, 0.13), BRANCO, C(math.cos(a) * 0.55, y + math.sin(a * 1.7) * 0.4, -0.2 + math.sin(a) * 0.55), "bolha", neon)
		end
	else -- dragão
		cabeca = P(V(0.95, 0.85, 1.1), t.cabeca, C(0, y, -0.15), "bolha")
		P(V(0.7, 0.45, 1), t.cabeca, C(0, y + 0.05, -0.85), "bolha")
		P(V(0.55, 0.2, 0.9), t.brilho, C(0, y - 0.32, -0.7) * A(-14, 0, 0), "bolha")
		for _, l in { -1, 1 } do
			P(V(0.2, 0.26, 0.2), Color3.fromRGB(255, 240, 90), C(l * 0.34, y + 0.24, -0.5), "bolha", neon)
			P(V(0.1, 0.16, 0.1), Color3.new(), C(l * 0.38, y + 0.24, -0.58), "bolha")
			P(V(0.2, 0.2, 0.9), t.brilho, C(l * 0.3, y + 0.5, 0.35) * A(-35, l * 14, 0), "bolha")
			for k = 0, 2 do
				P(V(0.1, 0.24, 0.1), BRANCO, C(l * (0.2 + k * 0.03), y - 0.14, -1.2 + k * 0.22), "bolha")
			end
			P(V(1.3, 0.08, 0.7), t.brilho, C(l * 0.7, y + 1, 0.15) * A(0, l * 20, l * 35), "bolha")
		end
		for k = 0, 4 do
			P(V(0.14, 0.3, 0.26), t.brilho, C(0, y + 0.9 + k * 0.42, 0.16) * A(-30, 0, 0), "bolha")
		end
	end
	if n >= 4 then
		faiscas(cabeca, t.brilho, 0.2 + n * 0.02, 4 + n)
	end
	return m
end

-- O punho fica na origem e a barra aponta para a frente (Z), com um peso em cada ponta
function Modelos.halter(n: number, presa: boolean?): Model
	local h = Config.halteres[n]
	local m, P = oficina(h.nome, if presa then 0.62 + n * 0.013 else 0.85 + n * 0.05, presa == true) -- menor na mão, para não tampar o boneco
	local neon = Enum.Material.Neon
	local EM_Z = A(0, 90, 0) -- cilindro deitado para a frente
	P(V(1.5, 0.24, 0.24), Color3.fromRGB(205, 210, 225), EM_Z, "cilindro", Enum.Material.Metal) -- barra (raiz)
	P(V(0.34, 0.34, 0.8), Color3.fromRGB(32, 30, 48), C(), "bolha") -- punho gordinho
	for k = -2, 2 do
		P(V(0.05, 0.34 - math.abs(k) * 0.02, 0.34 - math.abs(k) * 0.02), if k == 0 then h.aura else Color3.fromRGB(70, 68, 95), C(0, 0, k * 0.12) * EM_Z, "cilindro", if k == 0 then neon else nil)
	end
	-- prisma de seis lados, como os halteres de academia
	local function hexagono(tam: number, fundo: number, cor: Color3, z: number, material: Enum.Material?): BasePart
		local p: BasePart
		for k = 0, 2 do
			p = P(V(tam, tam * 0.577, fundo), cor, C(0, 0, z) * A(0, 0, 30 + k * 60), nil, material)
		end
		return p
	end
	local metal = Enum.Material.Metal
	for _, l in { -1, 1 } do
		local peso: BasePart
		-- presilha de metal com anel de energia
		P(V(0.14, 0.42, 0.42), Color3.fromRGB(225, 230, 245), C(0, 0, l * 0.44) * EM_Z, "cilindro", metal)
		P(V(0.05, 0.5, 0.5), h.aura, C(0, 0, l * 0.5) * EM_Z, "cilindro", neon)
		if h.estilo == "bloco" then -- hexágono em camadas
			local pedra = if n == 1 then Enum.Material.Wood elseif n == 2 then Enum.Material.Slate else Enum.Material.Basalt
			peso = hexagono(1.05, 0.12, h.cor:Lerp(BRANCO, 0.12), l * 0.58)
			hexagono(1.25, 0.4, h.cor, l * 0.84, pedra)
			hexagono(1.3, 0.1, h.brilho, l * 0.84, if n == 6 then neon else metal)
			hexagono(1.05, 0.12, h.cor:Lerp(BRANCO, 0.12), l * 1.1)
			hexagono(0.62, 0.08, h.aura, l * 1.17, neon)
			hexagono(0.46, 0.1, h.cor:Lerp(Color3.new(), 0.25), l * 1.19)
			if n == 6 then -- rachaduras de lava
				for k = 0, 5 do
					P(V(0.09, 0.42, 0.42), h.brilho, C(0, 0, l * 0.84) * A(0, 0, k * 60 + 12) * C(0, 0.4, 0) * A(0, 0, 24), nil, neon)
				end
			end
		elseif h.estilo == "disco" then -- anilhas com borda, parafusos e joia
			peso = P(V(0.24, 1.45, 1.45), h.cor, C(0, 0, l * 0.66) * EM_Z, "cilindro", metal)
			P(V(0.1, 1.52, 1.52), h.brilho, C(0, 0, l * 0.66) * EM_Z, "cilindro", if n == 8 then neon else metal)
			P(V(0.2, 1.15, 1.15), h.cor:Lerp(BRANCO, 0.18), C(0, 0, l * 0.88) * EM_Z, "cilindro", metal)
			P(V(0.08, 1.21, 1.21), h.aura, C(0, 0, l * 0.88) * EM_Z, "cilindro", neon)
			P(V(0.18, 0.85, 0.85), h.cor, C(0, 0, l * 1.06) * EM_Z, "cilindro", metal)
			for k = 0, 5 do
				local a = k * math.pi / 3
				P(V(0.13, 0.13, 0.13), if n == 8 then h.brilho else Color3.fromRGB(235, 238, 250), C(math.cos(a) * 0.32, math.sin(a) * 0.32, l * 1.15), "bolha", if n == 8 then neon else metal)
			end
			P(V(0.3, 0.3, 0.3), h.aura:Lerp(if n == 4 then Color3.fromRGB(255, 30, 70) else h.aura, 0.9), C(0, 0, l * 1.17) * A(45, 0, 45), nil, neon)
		elseif h.estilo == "cristal" then -- flor de cristais em volta de um núcleo brilhante
			peso = P(V(0.75, 0.75, 0.75), h.aura, C(0, 0, l * 0.85), "bolha", neon)
			for k = 0, 7 do
				local grande = k % 2 == 0
				local giro = C(0, 0, l * 0.85) * A(0, 0, k * 45)
				local cor = if grande then h.cor else h.brilho
				P(V(0.32, if grande then 0.75 else 0.5, 0.32), cor, giro * C(0, 0.42, 0) * A(0, 45, 0), nil, if n == 7 then neon else Enum.Material.Glass)
				P(V(0.2, 0.3, 0.2), cor:Lerp(BRANCO, 0.45), giro * C(0, if grande then 0.86 else 0.72, 0) * A(0, 45, 0), nil, neon)
			end
			P(V(0.34, 0.34, 0.6), h.cor, C(0, 0, l * 1.25) * A(0, 0, 45), nil, if n == 7 then neon else Enum.Material.Glass)
			P(V(0.2, 0.2, 0.3), h.brilho, C(0, 0, l * 1.6) * A(0, 0, 45), nil, neon)
		elseif h.estilo == "planeta" then -- planeta com faixas, anéis e uma lua
			peso = P(V(1.2, 1.2, 1.2), h.cor, C(0, 0, l * 1), "bolha")
			for k = -1, 1 do
				local r = math.sqrt(1 - (k * 0.55) ^ 2) * 1.215
				P(V(0.11, r, r), if k == 0 then h.brilho else h.cor:Lerp(BRANCO, 0.4), C(0, 0, l * 1) * A(0, l * 25, 65) * C(k * 0.33, 0, 0), "cilindro")
			end
			P(V(0.05, 1.75, 1.75), h.brilho, C(0, 0, l * 1) * A(0, l * 25, 65), "cilindro", neon)
			P(V(0.07, 1.5, 1.5), Color3.fromRGB(255, 225, 130), C(0, 0, l * 1) * A(0, l * 25, 65), "cilindro", neon)
			P(V(0.3, 0.3, 0.3), Color3.fromRGB(235, 235, 255), C(0.55, 0.7, l * 1.2), "bolha", neon)
		elseif h.estilo == "veneno" then -- caldeirão com bolhas e gosma escorrendo
			peso = P(V(1.2, 1.2, 1.2), h.cor, C(0, 0, l * 0.92), "bolha")
			P(V(1.24, 0.6, 1.24), h.brilho, C(0, 0.36, l * 0.92), "bolha", neon)
			for k = 0, 4 do
				local a = k * 1.257
				P(V(0.2, 0.55 + k % 2 * 0.3, 0.2), h.brilho, C(math.cos(a) * 0.55, 0.05 - k % 2 * 0.12, l * 0.92 + math.sin(a) * 0.55), "bolha", neon)
				P(V(1, 1, 1) * (0.16 + k * 0.04), h.brilho, C(math.cos(a * 2) * 0.35, 0.72 + k * 0.12, l * 0.92 + math.sin(a * 2) * 0.35), "bolha", neon)
			end
		elseif h.estilo == "inferno" then -- caveira em brasa com chifres
			peso = P(V(1.15, 1.1, 1.1), h.cor, C(0, 0.05, l * 0.95), "bolha")
			P(V(0.75, 0.45, 0.7), h.cor:Lerp(BRANCO, 0.08), C(0, -0.45, l * 1.05))
			for _, q in { -1, 1 } do
				P(V(0.32, 0.34, 0.2), h.brilho, C(q * 0.27, 0.08, l * 1.45) * A(0, 0, q * 25), nil, neon)
				P(V(0.28, 0.7, 0.28), Color3.fromRGB(255, 200, 90), C(q * 0.55, 0.55, l * 0.9) * A(0, 0, q * -50), "bolha")
				P(V(0.2, 0.7, 0.2), Color3.fromRGB(255, 235, 160), C(q * 0.78, 0.98, l * 0.9) * A(0, 0, q * 8), "bolha", neon)
				P(V(0.1, 0.9, 0.1), h.brilho, C(q * 0.5, 0, l * 0.6) * A(l * 20, 0, q * 25), nil, neon)
			end
			for k = -1, 1 do
				P(V(0.13, 0.24, 0.1), BRANCO, C(k * 0.2, -0.36, l * 1.42))
			end
		elseif h.estilo == "espaco" then -- buraco negro com anéis e estrelas
			peso = P(V(1.15, 1.15, 1.15), h.cor, C(0, 0, l * 0.95), "bolha")
			P(V(0.05, 1.75, 1.75), h.brilho, C(0, 0, l * 0.95) * A(0, l * 25, 70), "cilindro", neon)
			P(V(0.07, 1.45, 1.45), Color3.fromRGB(80, 220, 255), C(0, 0, l * 0.95) * A(0, l * 25, 70), "cilindro", neon)
			P(V(0.09, 1.25, 1.25), Color3.fromRGB(255, 130, 230), C(0, 0, l * 0.95) * A(0, l * 25, 70), "cilindro", neon)
			for k = 0, 8 do
				local y = 1 - (k + 0.5) / 4.5
				local a = k * 2.4
				local r = math.sqrt(1 - y * y) * 0.58
				P(V(0.1, 0.1, 0.1), BRANCO, C(math.cos(a) * r, y * 0.58, l * 0.95 + math.sin(a) * r), "bolha", neon)
			end
		elseif h.estilo == "sol" then -- sol com raios para todos os lados
			peso = P(V(1.1, 1.1, 1.1), h.cor, C(0, 0, l * 0.95), "bolha", neon)
			for k = 0, 9 do
				P(V(0.22, if k % 2 == 0 then 0.6 else 0.38, 0.22), if k % 2 == 0 then h.brilho else Color3.fromRGB(255, 240, 120), C(0, 0, l * 0.95) * A(0, 0, k * 36) * C(0, 0.72, 0) * A(0, 45, 0), nil, neon)
			end
			P(V(0.3, 0.3, 0.5), h.brilho, C(0, 0, l * 1.6) * A(0, 0, 45), nil, neon)
		elseif h.estilo == "arcoiris" then
			peso = P(V(0.12, 1.5, 1.5), ARCO[1], C(0, 0, l * 0.5) * EM_Z, "cilindro", neon)
			for k = 2, 6 do
				local t = 1.5 - (k - 1) * 0.17
				P(V(0.13, t, t), ARCO[k], C(0, 0, l * (0.38 + k * 0.12)) * EM_Z, "cilindro", neon)
			end
			P(V(0.4, 0.4, 0.4), BRANCO, C(0, 0, l * 1.3) * A(45, 0, 45), nil, neon)
		else -- cabeças de dragão nas duas pontas
			peso = P(V(1.05, 1, 1), h.cor, C(0, 0, l * 0.9), "bolha")
			P(V(0.75, 0.5, 0.8), h.cor, C(0, -0.08, l * 1.4), "bolha")
			P(V(0.6, 0.18, 0.7), h.brilho, C(0, -0.34, l * 1.3), "bolha")
			for _, q in { -1, 1 } do
				P(V(0.22, 0.28, 0.2), Color3.fromRGB(255, 245, 110), C(q * 0.34, 0.26, l * 1.2), "bolha", neon)
				P(V(0.1, 0.16, 0.1), Color3.new(), C(q * 0.37, 0.27, l * 1.29), "bolha")
				P(V(0.18, 0.75, 0.18), h.brilho, C(q * 0.32, 0.62, l * 0.75) * A(l * -25, 0, q * -18), "bolha")
			end
		end
		-- aura: brilho em volta, chamas e faíscas, mais forte a cada halter
		for k = 1, 2 do
			local casca = P(V(1, 1, 1) * (1.45 + k * 0.3), h.aura, C(0, 0, l * 0.9), "bolha", neon)
			casca.Transparency = 0.8 + k * 0.05
			casca.CastShadow = false
		end
		Modelos.chamas(peso, n, if presa then 0.7 + n * 0.04 else 0.9 + n * 0.08, if presa then 8 + n * 1.5 else 4)
		faiscas(peso, h.aura, 0.2 + n * 0.012, if presa then 4 + n else 2)
		if presa then
			local luz = Instance.new("PointLight")
			luz.Color, luz.Range, luz.Brightness, luz.Shadows = h.aura, 7 + n * 0.6, 1 + n * 0.12, false
			luz.Parent = peso
		end
	end
	for _, p in m:GetChildren() do
		p:SetAttribute("Transparencia", (p :: BasePart).Transparency) -- para esconder e mostrar sem perder o brilho
	end
	return m
end

function Modelos.bola(n: number): Model
	local b = Config.bolas[n]
	local m, P = oficina(b.nome, b.raio, false)
	local neon = Enum.Material.Neon
	local corpo = P(V(2, 2, 2), b.cor, C(), "bolha", if b.estilo == "fogo" then neon else nil)
	-- espalha detalhes pela superfície
	local function espalhar(quantos: number, f: (CFrame, number) -> ())
		for k = 0, quantos - 1 do
			local y = 1 - (k + 0.5) / quantos * 2
			local a = k * 2.39996
			local r = math.sqrt(1 - y * y)
			local d = V(math.cos(a) * r, y, math.sin(a) * r)
			f(CFrame.lookAt(d, d * 2), k)
		end
	end
	if b.estilo == "golfe" then
		espalhar(34, function(cf)
			P(V(0.27, 0.27, 0.06), b.detalhe, cf * C(0, 0, 0.012), "bolha")
		end)
	elseif b.estilo == "listras" then
		for k = 0, 4 do
			P(V(2.03, 2.03, 0.24), b.detalhe, A(0, k * 36, 0), "bolha")
		end
		P(V(0.16, 0.5, 0.16), Color3.fromRGB(120, 85, 50), C(0, 1.1, 0) * A(0, 0, 18), "bolha")
	elseif b.estilo == "espinhos" then
		espalhar(16, function(cf, k)
			P(V(0.3, 0.3, 0.75), if k % 2 == 0 then b.detalhe else b.cor, cf * A(0, 0, 45), nil, Enum.Material.Glass)
		end)
	elseif b.estilo == "fogo" then
		espalhar(20, function(cf, k)
			P(V(0.42, 0.42, 0.4), if k % 2 == 0 then b.detalhe else b.cor:Lerp(b.detalhe, 0.4), cf * C(0, 0, 0.1), "bolha", neon)
		end)
	elseif b.estilo == "arcoiris" then
		local cores = { Color3.fromRGB(255, 70, 80), Color3.fromRGB(255, 165, 50), Color3.fromRGB(255, 235, 70), Color3.fromRGB(80, 220, 100), Color3.fromRGB(70, 160, 255), Color3.fromRGB(175, 90, 255) }
		for k = 0, 17 do -- fatias finas deixam a bola redonda
			local y = (8.5 - k) * 0.106
			local r = math.sqrt(1 - y * y) * 2.02
			P(V(0.11, r, r), cores[math.floor(k / 3) + 1], C(0, y, 0) * DEITADO, "cilindro")
		end
	else -- planeta
		P(V(0.08, 3.4, 3.4), b.detalhe, A(0, 0, 70), "cilindro", if n >= 9 then neon else nil)
		P(V(0.1, 2.8, 2.8), b.cor:Lerp(b.detalhe, 0.5), A(0, 0, 70), "cilindro", if n >= 9 then neon else nil)
		for k = -1, 1 do
			local r = math.sqrt(1 - (k * 0.5) ^ 2) * 2.01
			P(V(0.12, r, r), b.cor:Lerp(b.detalhe, 0.25), C(0, k * 0.5, 0) * DEITADO, "cilindro")
		end
	end
	if n >= 4 then
		faiscas(corpo, b.detalhe, 0.25 + b.raio * 0.2, 4 + n * 2)
	end
	return m
end

return Modelos
