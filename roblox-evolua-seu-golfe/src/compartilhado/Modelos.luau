-- MODELOS: constrói os tacos e as bolas em 3D, só com peças do próprio Roblox.
local Config = require(script.Parent.Config)
local Temas = require(script.Parent.Temas)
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
		p.Reflectance = if material == Enum.Material.Metal then 0.18 elseif not material then 0.05 else 0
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
			solda.Part0, solda.Part1, solda.C0 = raiz, p, raiz.CFrame:Inverse() * p.CFrame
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

local function contornar(m: Model, cor: Color3)
	local h = Instance.new("Highlight")
	h.FillTransparency = 1
	h.OutlineColor = cor
	h.OutlineTransparency = 0.15
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = m
end
Modelos.contornar = contornar

local ARCO = { Color3.fromRGB(255, 60, 70), Color3.fromRGB(255, 160, 40), Color3.fromRGB(255, 240, 60), Color3.fromRGB(70, 230, 90), Color3.fromRGB(60, 150, 255), Color3.fromRGB(190, 80, 255) }
-- cor da aura (o Arco-Íris usa todas)
function Modelos.corAura(h: any): ColorSequence
	if h.estilo ~= "arcoiris" and h.estilo ~= "diamante" then
		return ColorSequence.new(h.aura:Lerp(BRANCO, 0.35), h.aura)
	end
	local pontos = {}
	for k, c in ARCO do
		pontos[k] = ColorSequenceKeypoint.new((k - 1) / (#ARCO - 1), c)
	end
	return ColorSequence.new(pontos)
end
-- chamas de energia subindo; quantas = partículas por segundo
function Modelos.chamas(pai: Instance, info: any, tam: number, quantas: number)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Aura"
	e.Texture = "rbxasset://textures/particles/fire_main.dds"
	e.Color = Modelos.corAura(info)
	e.LightEmission = 0.9
	e.LightInfluence = 0
	e.ZOffset = -tam * 1.6 -- desenha atrás do modelo, para nunca tampar
	e.Rate = quantas
	e.Lifetime = NumberRange.new(0.4, 0.8)
	e.Speed = NumberRange.new(tam, tam * 2)
	e.Acceleration = V(0, tam * 5, 0)
	e.SpreadAngle = Vector2.new(35, 35)
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, tam * 0.7), NumberSequenceKeypoint.new(0.3, tam), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = pai
end

local DEITADO = A(0, 0, 90)
-- guarda a transparência de cada peça, para esconder e mostrar sem perder o brilho
local function pronto(m: Model): Model
	for _, p in m:GetChildren() do
		p:SetAttribute("Transparencia", (p :: BasePart).Transparency)
	end
	return m
end
-- aura em volta de uma peça: chamas atrás, faíscas pequenas e luz. Nada fica por cima do modelo.
local function aura(tam: number, alvo: BasePart, info: any, nivel: number, escala: number, luz: boolean)
	Modelos.chamas(alvo, info, tam * escala * 0.55, 4 + nivel * 0.4)
	faiscas(alvo, info.aura, 0.2 + nivel * 0.01, 3 + nivel * 0.4)
	if luz then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = info.aura, 8 + nivel * 0.7, 1 + nivel * 0.1, false
		l.Parent = alvo
	end
end
-- esfera decorada com um dos temas especiais (veja Temas)
local function esferaTema(P: any, base: CFrame, r: number, info: any): BasePart
	local function Q(tam: Vector3, cor: Color3, cf: CFrame, forma: string?, material: Enum.Material?): BasePart
		return P(tam * r, cor, base * C(cf.Position * r) * cf.Rotation, forma, material)
	end
	local miolo = Q(V(2, 2, 2), info.cor, C(), "bolha")
	Temas[info.tema](Q, info)
	return miolo
end

-- O punho fica na origem; o cabo desce até a cabeça, que aponta para a frente (-Z)
function Modelos.taco(n: number, presa: boolean?): Model
	local t = Config.tacos[n]
	local g = math.min(n, 15) -- a partir daqui não cresce mais
	local s = if presa then 0.92 + g * 0.028 else 0.9 + g * 0.055
	local m, P = oficina(t.nome, s, presa == true)
	local neon, metal, vidro = Enum.Material.Neon, Enum.Material.Metal, Enum.Material.Glass
	local estilo = t.estilo
	local ESCURO = Color3.fromRGB(32, 30, 46)
	-- punho de couro com faixas acesas e uma joia na ponta
	P(V(0.95, 0.27, 0.27), ESCURO, DEITADO, "cilindro") -- raiz
	for k = -3, 3 do
		P(V(0.05, 0.31, 0.31), if k % 3 == 0 then t.aura else Color3.fromRGB(75, 70, 100), C(0, k * 0.13, 0) * DEITADO, "cilindro", if k % 3 == 0 then neon else nil)
	end
	P(V(0.26, 0.26, 0.26), t.brilho, C(0, 0.6, 0) * A(45, 0, 45), nil, neon)
	-- cabo com fio de energia enrolado
	P(V(2.8, 0.17, 0.17), t.cabo, C(0, -1.85, 0) * DEITADO, "cilindro", if n >= 3 then metal else nil)
	if n >= 3 then
		for k = 0, 8 do
			P(V(0.06, 0.08, 0.3), if estilo == "arcoiris" then ARCO[k % 6 + 1] else t.brilho, C(0, -0.75 - k * 0.26, 0) * A(0, k * 55, 0) * C(0.09, 0, 0) * A(35, 0, 0), nil, neon)
		end
	end
	P(V(0.34, 0.3, 0.3), if n >= 3 then t.brilho else t.cabo, C(0, -3.02, 0) * DEITADO, "cilindro", if n >= 3 then metal else nil)
	P(V(0.08, 0.36, 0.36), t.aura, C(0, -3.02, 0) * DEITADO, "cilindro", neon)
	local y = -3.4
	local cabeca: BasePart
	local foco, tam = V(0, y, -0.4), 1.7
	-- lâmina de taco de ferro com sulcos acesos
	local function lamina(cor: Color3, borda: Color3, material: Enum.Material, matBorda: Enum.Material): BasePart
		local inclinada = C(0, y, -0.42) * A(-8, 0, 0)
		local p = P(V(0.22, 0.78, 1.2), cor, inclinada, nil, material)
		P(V(0.3, 0.14, 1.32), borda, inclinada * C(0, -0.4, 0), nil, matBorda)
		P(V(0.3, 0.12, 1.32), borda, inclinada * C(0, 0.4, 0), nil, matBorda)
		P(V(0.3, 0.9, 0.12), borda, inclinada * C(0, 0, -0.62), nil, matBorda)
		for k = 0, 3 do
			P(V(0.27, 0.05, 0.85), t.aura, inclinada * C(0, -0.22 + k * 0.15, -0.02), nil, neon)
		end
		return p
	end
	if estilo == "graveto" then
		cabeca = P(V(0.34, 0.36, 1.15), t.cabeca, C(0, y, -0.35) * A(-14, 0, 0), "bolha", Enum.Material.Wood)
		P(V(0.8, 0.1, 0.1), t.cabo, C(0.22, -2, 0) * A(0, 0, 42), "cilindro", Enum.Material.Wood)
		for k = 0, 5 do
			P(V(0.42, 0.08, 0.26), t.brilho:Lerp(Color3.new(), k % 2 * 0.2), C(0.5 - k * 0.07, -1.72 + k * 0.1, (k % 2 - 0.5) * 0.35) * A(0, k * 60, 30), "bolha")
		end
		for k = 0, 4 do -- florzinha
			P(V(0.16, 0.06, 0.16), Color3.fromRGB(255, 130, 190), C(math.cos(k * 1.26) * 0.13, y + 0.24, -0.45 + math.sin(k * 1.26) * 0.13), "bolha")
		end
		P(V(0.12, 0.1, 0.12), Color3.fromRGB(255, 230, 80), C(0, y + 0.27, -0.45), "bolha", neon)
	elseif estilo == "madeira" then
		cabeca = P(V(0.95, 0.68, 1.35), t.cabeca, C(0, y, -0.4), "bolha", Enum.Material.Wood)
		P(V(0.97, 0.14, 1.37), Color3.fromRGB(255, 205, 90), C(0, y - 0.08, -0.4), "bolha", metal)
		P(V(0.62, 0.42, 0.1), Color3.fromRGB(255, 225, 150), C(0, y, -1.04), nil, metal)
		for k = -1, 1 do
			P(V(0.5, 0.04, 0.12), t.aura, C(0, y + k * 0.11, -1.06), nil, neon)
		end
		P(V(0.3, 0.1, 0.3), t.aura, C(0, y + 0.33, -0.45) * A(0, 45, 0), nil, neon)
	elseif estilo == "ferro" then
		cabeca = lamina(t.cabeca, if n == 4 then Color3.fromRGB(255, 240, 150) else Color3.fromRGB(110, 120, 145), metal, metal)
		if n == 4 then -- ouro: coroa e rubis
			for k = 0, 3 do
				P(V(0.16, 0.42 + k % 2 * 0.14, 0.16), t.cabeca, C(0, y + 0.62, 0 - k * 0.3) * A(0, 45, 0), nil, metal)
				P(V(0.17, 0.17, 0.17), Color3.fromRGB(255, 40, 80), C(0, y + 0.88 + k % 2 * 0.1, 0 - k * 0.3) * A(45, 0, 45), nil, neon)
			end
		end
	elseif estilo == "cristal" then
		cabeca = P(V(0.6, 0.6, 0.9), t.aura, C(0, y, -0.4), "bolha", neon)
		for k = 0, 9 do
			local giro = C(0, y, -0.95 + k * 0.12) * A(0, 0, k * 137)
			P(V(0.26, 0.75 - k % 3 * 0.14, 0.26), if k % 2 == 0 then t.cabeca else t.brilho, giro * C(0, 0.42, 0) * A(-22, 45, 0), nil, vidro)
			P(V(0.15, 0.22, 0.15), BRANCO, giro * C(0, 0.8 - k % 3 * 0.07, -0.13) * A(-22, 45, 0), nil, neon)
		end
	elseif estilo == "martelo" then
		tam = 2.2
		foco = V(0, y, -0.1)
		cabeca = P(V(0.95, 0.95, 1.5), t.cabeca, C(foco), nil, Enum.Material.Basalt)
		for _, z in { -0.95, 0.75 } do
			for k = 0, 2 do -- pontas de seis lados
				P(V(1.3, 0.75, 0.4), t.cabeca:Lerp(Color3.new(), 0.3), C(0, y, z) * A(0, 0, k * 60), nil, Enum.Material.Slate)
				P(V(1.34, 0.77, 0.1), t.brilho, C(0, y, z) * A(0, 0, k * 60), nil, neon)
			end
		end
		for k = 0, 5 do
			P(V(0.99, 0.09, 0.5), t.brilho, C(0, y - 0.35 + k * 0.14, -0.35 + k % 3 * 0.25) * A(k * 50, 0, 0), nil, neon)
		end
	elseif estilo == "raio" then
		cabeca = P(V(0.42, 0.55, 1), t.cabeca, C(0, y, -0.25) * A(-20, 0, 0), nil, neon)
		P(V(0.38, 0.44, 0.9), t.cabeca, C(0, y + 0.22, -0.85) * A(28, 0, 0), nil, neon)
		P(V(0.3, 0.32, 0.9), t.brilho, C(0, y + 0.05, -1.5) * A(-25, 0, 0), "cunha", neon)
		for _, l in { -1, 1 } do
			P(V(0.1, 0.62, 1.05), Color3.fromRGB(70, 80, 200), C(l * 0.24, y, -0.25) * A(-20, 0, 0), nil, metal)
			for k = 0, 2 do -- raios saindo dos lados
				P(V(0.5, 0.1, 0.1), Color3.fromRGB(130, 200, 255), C(l * (0.45 + k * 0.16), y + 0.1 + k % 2 * 0.2, 0.05 - k * 0.4) * A(0, 0, (k % 2 * 2 - 1) * 35), nil, neon)
			end
		end
	elseif estilo == "neon" then
		cabeca = P(V(0.5, 0.75, 1.4), ESCURO, C(0, y, -0.45), nil, metal)
		for _, q in { -1, 1 } do
			P(V(0.56, 0.1, 1.46), if q > 0 then t.cabeca else t.brilho, C(0, y + q * 0.36, -0.45), nil, neon)
			P(V(0.56, 0.75, 0.1), if q > 0 then t.brilho else t.cabeca, C(0, y, -0.45 + q * 0.68), nil, neon)
			for k = 0, 2 do -- circuitos
				P(V(0.05, 0.08, 0.7 - k * 0.15), if k % 2 == 0 then t.cabeca else t.brilho, C(q * 0.27, y - 0.17 + k * 0.17, -0.45), nil, neon)
			end
		end
	elseif estilo == "galaxia" then
		tam, foco = 1.9, V(0, y, -0.25)
		cabeca = P(V(1.2, 1.2, 1.2), t.cabeca, C(foco), "bolha")
		for k = 0, 2 do
			P(V(0.05 + k * 0.02, 2.2 - k * 0.27, 2.2 - k * 0.27), ({ t.brilho, Color3.fromRGB(110, 220, 255), Color3.fromRGB(255, 225, 140) })[k + 1], C(foco) * A(0, 25, 70), "cilindro", neon)
		end
		for k = 0, 9 do
			local a, h = k * 2.4, 1 - (k + 0.5) / 5
			local r = math.sqrt(1 - h * h) * 0.6
			P(V(0.11, 0.11, 0.11), BRANCO, C(foco) * C(math.cos(a) * r, h * 0.6, math.sin(a) * r), "bolha", neon)
		end
	elseif estilo == "dragao" then
		cabeca = P(V(0.95, 0.85, 1.1), t.cabeca, C(0, y, -0.15), "bolha")
		P(V(0.7, 0.45, 1), t.cabeca, C(0, y + 0.05, -0.85), "bolha")
		P(V(0.55, 0.2, 0.9), t.brilho, C(0, y - 0.32, -0.7) * A(-14, 0, 0), "bolha")
		P(V(0.35, 0.16, 0.7), Color3.fromRGB(255, 130, 20), C(0, y - 0.17, -0.95), "bolha", neon) -- fogo na boca
		for _, l in { -1, 1 } do
			P(V(0.22, 0.28, 0.22), Color3.fromRGB(255, 240, 90), C(l * 0.34, y + 0.24, -0.5), "bolha", neon)
			P(V(0.1, 0.2, 0.1), Color3.new(), C(l * 0.39, y + 0.24, -0.6), "bolha")
			P(V(0.2, 0.2, 0.95), t.brilho, C(l * 0.3, y + 0.5, 0.35) * A(-35, l * 14, 0), "bolha")
			for k = 0, 2 do
				P(V(0.1, 0.24, 0.1), BRANCO, C(l * (0.2 + k * 0.03), y - 0.14, -1.2 + k * 0.22), "bolha")
				P(V(1.1 - k * 0.2, 0.08, 0.42), if k % 2 == 0 then t.brilho else t.cabeca, C(l * (0.65 - k * 0.05), y + 1.05 - k * 0.16, 0.1 + k * 0.28) * A(0, l * (10 + k * 16), l * (42 - k * 14)), "bolha") -- asas
			end
		end
		for k = 0, 4 do
			P(V(0.14, 0.3, 0.26), t.brilho, C(0, y + 0.9 + k * 0.42, 0.16) * A(-30, 0, 0), "bolha")
		end
	elseif estilo == "obsidiana" then -- lascas de vidro negro com veias roxas
		tam = 2
		cabeca = P(V(0.45, 0.85, 1.25), t.cabeca, C(0, y, -0.4) * A(-12, 0, 12), nil, vidro)
		cabeca.Reflectance = 0.25
		for k = 0, 6 do
			local lasca = C(0, y + 0.15, 0.25 - k * 0.24) * A(-30 - k * 6, 0, (k % 2 * 2 - 1) * 24)
			P(V(0.28, 0.95 - math.abs(k - 3) * 0.12, 0.3), t.cabeca:Lerp(t.brilho, k % 2 * 0.18), lasca * C(0, 0.35, 0) * A(0, 45, 0), nil, vidro).Reflectance = 0.25
			P(V(0.1, 0.8 - math.abs(k - 3) * 0.1, 0.1), t.brilho, lasca * C(0, 0.38, -0.17), nil, neon)
		end
		for k = 0, 3 do
			P(V(0.5, 0.06, 0.4), t.brilho, C(0, y - 0.28 + k * 0.17, -0.75 + k * 0.22) * A(k * 40 - 50, 0, 12), nil, neon)
		end
	elseif estilo == "inferno" then -- caveira em chamas com chifres
		tam, foco = 2, V(0, y, -0.3)
		cabeca = P(V(1.05, 1, 1.1), t.cabeca, C(0, y + 0.05, -0.2), "bolha")
		P(V(0.72, 0.42, 0.7), t.cabeca:Lerp(BRANCO, 0.08), C(0, y - 0.38, -0.5))
		P(V(0.5, 0.14, 0.5), t.brilho, C(0, y - 0.24, -0.62), nil, neon)
		for _, l in { -1, 1 } do
			P(V(0.3, 0.3, 0.2), Color3.fromRGB(255, 190, 40), C(l * 0.25, y + 0.1, -0.68) * A(0, 0, l * 25), nil, neon)
			P(V(0.26, 0.7, 0.26), Color3.fromRGB(120, 25, 25), C(l * 0.58, y + 0.4, -0.15) * A(0, 0, l * -55), "bolha")
			P(V(0.22, 0.75, 0.22), Color3.fromRGB(255, 120, 40), C(l * 0.86, y + 0.82, -0.2) * A(-12, 0, l * 4), "bolha", neon)
			P(V(0.08, 0.7, 0.08), t.brilho, C(l * 0.47, y + 0.05, 0.02) * A(30, 0, l * 15), nil, neon)
		end
		for k = -2, 2 do
			P(V(0.1, 0.2, 0.08), BRANCO, C(k * 0.13, y - 0.24, -0.88))
		end
		for k = 0, 4 do -- crista de fogo
			P(V(0.2, 0.65 - k * 0.06, 0.3), if k % 2 == 0 then t.brilho else Color3.fromRGB(255, 200, 50), C(0, y + 0.62 - k * 0.04, -0.4 + k * 0.2) * A(25, 0, 0), "bolha", neon)
		end
	elseif estilo == "cosmico" then -- buraco negro com anéis cruzados e lâmina de lua
		tam, foco = 2.2, V(0, y, -0.35)
		cabeca = P(V(1.1, 1.1, 1.1), t.cabeca, C(foco), "bolha")
		for k, q in { { 2.3, A(0, 30, 72), t.brilho }, { 2.05, A(0, 30, 72), Color3.fromRGB(255, 90, 220) }, { 1.8, A(0, 30, 72), Color3.fromRGB(255, 225, 150) } } do
			P(V(0.04 + k * 0.012, q[1], q[1]), q[3], C(foco) * q[2], "cilindro", neon)
		end
		for k = 0, 15 do -- órbita de energia
			P(V(0.08, 0.08, 0.26), if k % 4 == 0 then BRANCO else Color3.fromRGB(170, 100, 255), C(foco) * A(50, 0, 25) * A(0, k * 22.5, 0) * C(1, 0, 0), "bolha", neon)
		end
		for k = 0, 6 do -- lua crescente na frente
			local a = math.rad(-66 + k * 22)
			P(V(0.2, 0.4, 0.42 - math.abs(k - 3) * 0.1), Color3.fromRGB(235, 240, 255), C(foco) * C(0, math.sin(a) * 1.15, -math.cos(a) * 1.15) * A(-math.deg(a), 0, 0), nil, neon)
		end
		for k = 0, 13 do
			local a, h = k * 2.4, 1 - (k + 0.5) / 7
			local r = math.sqrt(1 - h * h) * (if k % 3 == 0 then 1 else 0.56)
			local e = if k % 3 == 0 then 0.14 else 0.09
			P(V(e, e, e), BRANCO, C(foco) * C(math.cos(a) * r, h * (if k % 3 == 0 then 1 else 0.56), math.sin(a) * r) * A(45, 0, 45), nil, neon)
		end
	elseif estilo == "celestial" then -- asas de anjo, auréola e ouro
		tam = 2
		cabeca = lamina(t.cabeca, t.brilho, Enum.Material.SmoothPlastic, metal)
		P(V(0.4, 0.4, 0.4), Color3.fromRGB(120, 215, 255), C(0, y, -0.45) * A(45, 0, 45), nil, neon)
		for _, l in { -1, 1 } do
			for k = 0, 4 do
				P(V(0.1, 0.3, 1 - k * 0.13), if k % 2 == 0 then BRANCO else Color3.fromRGB(255, 240, 190), C(l * (0.25 + k * 0.1), y + 0.25 + k * 0.23, 0.35 + k * 0.05) * A(40 + k * 7, l * -28, 0), "bolha", if k % 2 == 0 then nil else neon)
			end
		end
		for k = 0, 11 do
			local a = k * math.pi / 6
			P(V(0.12, 0.1, 0.3), t.brilho, C(0, y + 1.45, 0) * A(0, k * 30, 0) * C(0.5, 0, 0), "bolha", neon)
			if k % 3 == 0 then
				P(V(0.12, 0.12, 0.12), BRANCO, C(math.cos(a) * 0.72, y + 1.45, math.sin(a) * 0.72) * A(45, 0, 45), nil, neon)
			end
		end
	elseif estilo == "tema" then -- a esfera do tema, grande, presa por garras de ouro
		tam, foco = 2, V(0, y - 0.1, -0.25)
		cabeca = esferaTema(P, C(foco) * A(0, 180, 0), 0.74, t)
		local ouro = Color3.fromRGB(255, 210, 60)
		for k = 0, 2 do -- gola entre o cabo e a cabeça
			P(V(0.1, 0.62 - k * 0.12, 0.62 - k * 0.12), if k == 1 then t.aura else ouro, C(0, y + 1.02 + k * 0.13, 0) * DEITADO, "cilindro", if k == 1 then neon else metal)
		end
		for _, l in { -1, 1 } do -- garras
			P(V(0.13, 0.62, 0.3), ouro, C(l * 0.46, y + 0.76, -0.14) * A(0, 0, l * 48), nil, metal)
			P(V(0.13, 0.62, 0.26), ouro, C(l * 0.76, y + 0.3, -0.2) * A(0, 0, l * 14), nil, metal)
			P(V(0.11, 0.42, 0.18), ouro, C(l * 0.8, y - 0.14, -0.24) * A(0, 0, l * -10), "bolha", metal)
			P(V(0.2, 0.2, 0.2), t.aura, C(l * 0.74, y + 0.56, -0.18) * A(45, 0, 45), nil, neon)
		end
	else -- arco-íris supremo: leque de cristais de todas as cores
		tam = 2.3
		cabeca = P(V(0.7, 0.7, 0.7), BRANCO, C(0, y, -0.35) * A(45, 0, 45), nil, neon)
		for k = 1, 6 do
			for _, l in { -1, 1 } do
				local giro = C(0, y, -0.35) * A(0, l * 24, 0) * A(-105 + k * 34, 0, 0)
				P(V(0.24, 0.9, 0.24), ARCO[k], giro * C(0, 0.6, 0) * A(0, 45, 0), nil, neon)
				P(V(0.14, 0.3, 0.14), BRANCO, giro * C(0, 1.12, 0) * A(0, 45, 0), nil, neon)
			end
		end
		P(V(0.05, 2, 2), Color3.fromRGB(255, 215, 90), C(0, y, -0.35) * A(0, 0, 80), "cilindro", metal)
	end
	aura(tam, cabeca, t, g, s, presa == true)
	if presa then -- rastro de luz quando o taco se mexe
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = V(0, 0.5, 0), V(0, -0.5, 0)
		a0.Parent, a1.Parent = cabeca, cabeca
		local r = Instance.new("Trail")
		r.Attachment0, r.Attachment1, r.Lifetime, r.LightEmission = a0, a1, 0.22, 0.9
		r.Color = Modelos.corAura(t)
		r.Transparency = NumberSequence.new(0.35, 1)
		r.Parent = cabeca
	end
	return pronto(m)
end

-- O punho fica na origem e a barra aponta para a frente (Z), com um peso em cada ponta
function Modelos.halter(n: number, presa: boolean?): Model
	local h = Config.halteres[n]
	local m, P = oficina(h.nome, if presa then 0.62 + math.min(n, 15) * 0.013 else 0.85 + math.min(n, 15) * 0.05, presa == true) -- menor na mão, para não tampar o boneco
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
		elseif h.estilo == "tema" then
			peso = esferaTema(P, C(0, 0, l * 1.08) * A(0, if l > 0 then 0 else 180, 0), 0.6, h)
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
		Modelos.chamas(peso, h, if presa then 0.7 + math.min(n, 15) * 0.03 else 0.9 + math.min(n, 15) * 0.06, if presa then 6 + math.min(n, 15) * 0.6 else 3)
		faiscas(peso, h.aura, 0.2 + math.min(n, 15) * 0.01, if presa then 4 + math.min(n, 15) * 0.4 else 2)
		if presa then
			local luz = Instance.new("PointLight")
			luz.Color, luz.Range, luz.Brightness, luz.Shadows = h.aura, 7 + math.min(n, 15) * 0.6, 1 + math.min(n, 15) * 0.08, false
			luz.Parent = peso
		end
	end
	return pronto(m)
end

function Modelos.bola(n: number): Model
	local b = Config.bolas[n]
	local m, P = oficina(b.nome, b.raio, false)
	local neon = Enum.Material.Neon
	local corpo = if b.estilo == "tema" then esferaTema(P, C(), 1, b) else P(V(2, 2, 2), b.cor, C(), "bolha", if b.estilo == "fogo" or b.estilo == "sol" then neon elseif b.estilo == "obsidiana" or b.estilo == "diamante" then Enum.Material.SmoothPlastic elseif b.estilo == "ouro" then Enum.Material.Metal else nil)
	-- espalha detalhes pela superfície
	local function espalhar(quantos: number, f: (CFrame, number) -> ())
		for k = 0, quantos - 1 do
			local y = 1 - (k + 0.5) / quantos * 2
			local a = k * 2.39996
			local r = math.sqrt(1 - y * y)
			local d = V(math.cos(a) * r, y, math.sin(a) * r)
			f(CFrame.lookAt(d, Vector3.zero), k) -- o eixo Z aponta para fora
		end
	end
	if b.estilo == "golfe" or b.estilo == "ouro" then
		espalhar(34, function(cf)
			P(V(0.27, 0.27, 0.06), b.detalhe, cf * C(0, 0, 0.012), "bolha")
		end)
		-- faixa acesa em volta
		P(V(0.09, 2.04, 2.04), b.aura, A(0, 0, 90 + (if n == 1 then 0 else 20)), "cilindro", neon)
		if b.estilo == "ouro" then -- coroa com rubis
			for k = 0, 7 do
				local cf = A(0, k * 45, 0) * C(0, 0, 0.6)
				P(V(0.36, 0.34 + k % 2 * 0.22, 0.12), b.cor, cf * C(0, 1 + k % 2 * 0.1, 0), nil, Enum.Material.Metal)
				P(V(0.15, 0.15, 0.15), if k % 2 == 0 then Color3.fromRGB(60, 200, 255) else Color3.fromRGB(255, 40, 80), cf * C(0, 1.22 + k % 2 * 0.2, 0) * A(45, 0, 45), nil, neon)
			end
		end
	elseif b.estilo == "listras" then
		for k = 0, 4 do
			P(V(2.03, 2.03, 0.24), b.detalhe, A(0, k * 36, 0), "bolha")
		end
		P(V(0.16, 0.5, 0.16), Color3.fromRGB(120, 85, 50), C(0, 1.1, 0) * A(0, 0, 18), "bolha")
	elseif b.estilo == "espinhos" then
		espalhar(16, function(cf, k)
			P(V(0.3, 0.3, 0.75), if k % 2 == 0 then b.detalhe else b.cor, cf * A(0, 0, 45), nil, Enum.Material.Glass)
			P(V(0.17, 0.17, 0.3), BRANCO, cf * C(0, 0, 0.42) * A(0, 0, 45), nil, neon)
		end)
	elseif b.estilo == "fogo" then
		espalhar(20, function(cf, k)
			P(V(0.42, 0.42, 0.7), if k % 2 == 0 then b.detalhe else b.cor:Lerp(b.detalhe, 0.4), cf * C(0, 0, 0.1), "bolha", neon)
		end)
	elseif b.estilo == "arcoiris" then
		espalhar(110, function(cf) -- escamas coloridas formam as faixas
			local faixa = math.clamp(math.floor((1 - cf.Y) * 3) + 1, 1, 6)
			P(V(0.52, 0.34, 0.12), ARCO[faixa], cf, "bolha", neon)
		end)
		for k = 0, 5 do
			local a = k * math.pi / 3
			P(V(0.2, 0.2, 0.2), BRANCO, C(math.cos(a) * 1.3, math.sin(a * 2) * 0.35, math.sin(a) * 1.3) * A(45, 0, 45), nil, neon)
		end
	elseif b.estilo == "sol" then
		espalhar(26, function(cf, k)
			local longo = if k % 2 == 0 then 0.85 else 0.5
			P(V(0.3, 0.3, longo), if k % 2 == 0 then b.detalhe else Color3.fromRGB(255, 245, 150), cf * C(0, 0, longo * 0.3) * A(0, 0, 45), nil, neon)
		end)
	elseif b.estilo == "obsidiana" then -- pedra negra lascada com veias roxas
		espalhar(18, function(cf, k)
			P(V(0.62, 0.62, 0.4), b.cor:Lerp(b.detalhe, k % 3 * 0.07), cf * C(0, 0, -0.1) * A(k * 13 % 20 - 10, 0, k * 37), nil, Enum.Material.Glass).Reflectance = 0.25
			if k % 2 == 0 then
				P(V(0.08, 0.75, 0.12), b.detalhe, cf * C(0.32, 0, 0) * A(0, 0, k * 40), nil, neon)
			end
		end)
		espalhar(7, function(cf)
			P(V(0.2, 0.2, 0.7), b.detalhe, cf * C(0, 0, 0.2) * A(0, 0, 45), nil, neon)
		end)
	elseif b.estilo == "inferno" then -- caveira de fogo
		for _, l in { -1, 1 } do
			P(V(0.5, 0.5, 0.3), Color3.fromRGB(255, 190, 40), C(l * 0.42, 0.18, 0.85) * A(0, l * 20, l * 22), nil, neon)
			P(V(0.4, 0.95, 0.4), Color3.fromRGB(130, 25, 25), C(l * 1, 0.7, 0) * A(0, 0, l * -48), "bolha")
			P(V(0.32, 0.95, 0.32), Color3.fromRGB(255, 120, 40), C(l * 1.42, 1.28, 0) * A(0, 0, l * 6), "bolha", neon)
		end
		P(V(0.95, 0.3, 0.3), b.detalhe, C(0, -0.42, 0.85), nil, neon)
		for k = -2, 2 do
			P(V(0.14, 0.3, 0.12), BRANCO, C(k * 0.19, -0.42, 1))
		end
		for k = 0, 6 do
			P(V(0.4, 0.8 - math.abs(k - 3) * 0.08, 0.42), if k % 2 == 0 then b.detalhe else Color3.fromRGB(255, 200, 50), A(-60 + k * 24 - 40, 0, 0) * C(0, 1.1, 0) * A(-20, 0, 0), "bolha", neon)
		end
		espalhar(9, function(cf, k)
			P(V(0.1, 0.6, 0.08), b.detalhe, cf * A(0, 0, k * 50), nil, neon)
		end)
	elseif b.estilo == "cosmico" then -- nebulosa, estrelas e anéis cruzados
		espalhar(12, function(cf, k)
			P(V(0.75, 0.5, 0.12), ({ Color3.fromRGB(255, 80, 210), Color3.fromRGB(70, 190, 255), Color3.fromRGB(140, 70, 255) })[k % 3 + 1], cf * C(0, 0, -0.02) * A(0, 0, k * 50), "bolha", neon)
		end)
		espalhar(22, function(cf, k)
			local e = 0.08 + k % 3 * 0.035
			P(V(e, e, e), BRANCO, cf * C(0, 0, 0.04) * A(45, 0, 45), nil, neon)
		end)
		P(V(0.05, 3.3, 3.3), b.detalhe, A(0, 25, 70), "cilindro", neon)
		P(V(0.07, 2.95, 2.95), Color3.fromRGB(255, 90, 220), A(0, 25, 70), "cilindro", neon)
		P(V(0.09, 2.6, 2.6), Color3.fromRGB(255, 225, 150), A(0, 25, 70), "cilindro", neon)
		for k = 0, 23 do -- órbita de energia
			P(V(0.1, 0.1, 0.32), if k % 4 == 0 then BRANCO else Color3.fromRGB(170, 100, 255), A(25, 0, 20) * A(0, k * 15, 0) * C(1.45, 0, 0), "bolha", neon)
		end
	elseif b.estilo == "celestial" then -- pérola com ouro, asas e auréola
		P(V(0.16, 2.06, 2.06), b.detalhe, DEITADO, "cilindro", Enum.Material.Metal)
		P(V(0.16, 2.06, 2.06), b.detalhe, A(0, 90, 0), "cilindro", Enum.Material.Metal)
		P(V(0.5, 0.5, 0.3), Color3.fromRGB(120, 215, 255), C(0, 0, 1) * A(0, 0, 45), nil, neon)
		for _, l in { -1, 1 } do
			for k = 0, 4 do
				P(V(1.5 - k * 0.2, 0.36, 0.12), if k % 2 == 0 then BRANCO else Color3.fromRGB(255, 235, 170), C(l * (1.35 - k * 0.08), 0.75 - k * 0.27, -0.15 - k * 0.04) * A(0, l * 14, l * (38 - k * 15)), "bolha", if k % 2 == 0 then nil else neon)
			end
		end
		for k = 0, 11 do
			P(V(0.14, 0.12, 0.42), b.detalhe, C(0, 1.45, 0) * A(0, k * 30, 0) * C(0.72, 0, 0), "bolha", neon)
		end
	elseif b.estilo == "diamante" then -- cristais de todas as cores
		espalhar(30, function(cf, k)
			local longo = 0.5 + k % 3 * 0.18
			P(V(0.34, 0.34, longo), ARCO[k % 6 + 1], cf * C(0, 0, longo * 0.3) * A(0, 0, 45), nil, neon)
			if k % 3 == 2 then
				P(V(0.18, 0.18, 0.3), BRANCO, cf * C(0, 0, longo * 0.85) * A(0, 0, 45), nil, neon)
			end
		end)
	elseif b.estilo ~= "tema" then -- planeta
		P(V(0.08, 3.4, 3.4), b.detalhe, A(0, 0, 70), "cilindro", if n >= 9 then neon else nil)
		if n >= 9 then -- anel quente do buraco negro
			P(V(0.12, 2.45, 2.45), Color3.fromRGB(255, 235, 150), A(0, 0, 70), "cilindro", neon)
		end
		P(V(0.1, 2.8, 2.8), b.cor:Lerp(b.detalhe, 0.5), A(0, 0, 70), "cilindro", if n >= 9 then neon else nil)
		for k = -1, 1 do
			local r = math.sqrt(1 - (k * 0.5) ^ 2) * 2.01
			P(V(0.12, r, r), b.cor:Lerp(b.detalhe, 0.25), C(0, k * 0.5, 0) * DEITADO, "cilindro")
		end
	end
	aura(2.2, corpo, b, math.min(n, 15), b.raio * 0.6, true)
	return pronto(m)
end

return Modelos
