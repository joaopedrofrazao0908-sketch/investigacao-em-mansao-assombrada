-- PAISAGENS: a "foto" de cada bioma no menu. É uma maquete em 3D dentro de uma ViewportFrame,
-- por isso não precisa enviar imagem nenhuma para o Roblox.
local Paisagens = {}
local V, C = Vector3.new, CFrame.new
local M = Enum.Material
local function A(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local BRANCO, OURO = rgb(255, 255, 255), rgb(255, 200, 50)
local ARCO = { rgb(255, 80, 90), rgb(255, 165, 60), rgb(255, 230, 80), rgb(90, 215, 110), rgb(80, 160, 255), rgb(180, 110, 255) }

-- céu de cada bioma: cor de cima e cor do horizonte
Paisagens.ceu = {
	{ rgb(70, 160, 255), rgb(205, 238, 255) },
	{ rgb(80, 165, 190), rgb(214, 240, 200) },
	{ rgb(40, 170, 255), rgb(255, 236, 190) },
	{ rgb(255, 150, 70), rgb(255, 232, 170) },
	{ rgb(110, 170, 240), rgb(240, 248, 255) },
	{ rgb(190, 130, 255), rgb(255, 214, 236) },
	{ rgb(70, 20, 34), rgb(255, 120, 40) },
	{ rgb(18, 10, 54), rgb(130, 60, 190) },
}

type Peca = (string, Vector3, CFrame, Color3, Enum.Material?) -> Part
-- monte triangular: duas cunhas de costas uma para a outra
local function monte(P: Peca, larg: number, alto: number, cf: CFrame, cor: Color3, topo: Color3?, material: Enum.Material?)
	for _, l in { -1, 1 } do
		local lado = cf * A(0, l * 90, 0)
		P("cunha", V(3, alto, larg / 2), lado * C(0, alto / 2, -larg / 4) * C(0, 0, 0), if l == 1 then cor else cor:Lerp(BRANCO, 0.12), material)
		if topo then
			P("cunha", V(3.1, alto * 0.36, larg * 0.18), lado * C(0, alto * 0.83, -larg * 0.09), topo, M.Snow)
		end
	end
end
local function cone(P: Peca, larg: number, alto: number, cf: CFrame, cor: Color3, cor2: Color3, n: number, material: Enum.Material?)
	for k = 0, n - 1 do
		local d = larg * (1 - k / n)
		P("cilindro", V(alto / n * 1.04, d, d), cf * C(0, alto * (k + 0.5) / n, 0) * A(0, 0, 90), if k % 2 == 0 then cor else cor2, material)
	end
end
local function pinheiro(P: Peca, cf: CFrame, s: number, cor: Color3, neve: boolean)
	P("cilindro", V(1, 0.3, 0.3) * s, cf * C(0, 0.4 * s, 0) * A(0, 0, 90), rgb(110, 78, 52), M.Wood)
	for k = 0, 2 do
		P("bola", V(1.9 - k * 0.5, 1.2, 1.9 - k * 0.5) * s, cf * C(0, (1.1 + k * 0.75) * s, 0), cor:Lerp(BRANCO, if neve then 0.35 + k * 0.25 else k * 0.1), if neve then M.Snow else M.LeafyGrass)
	end
end
local function arvore(P: Peca, cf: CFrame, s: number, cor: Color3)
	P("cilindro", V(1.6, 0.35, 0.35) * s, cf * C(0, 0.7 * s, 0) * A(0, 0, 90), rgb(120, 84, 54), M.Wood)
	P("bola", V(1.9, 1.7, 1.9) * s, cf * C(0, 1.9 * s, 0), cor, M.LeafyGrass)
	P("bola", V(1.3, 1.2, 1.3) * s, cf * C(0.6 * s, 1.6 * s, 0.4 * s), cor:Lerp(BRANCO, 0.14), M.LeafyGrass)
end

local CENAS: { (Peca) -> () } = {
	function(P) -- campo: moinho, casinha e arco-íris
		for k = 1, 6 do
			for q = 0, 8 do
				local a = 180 / 8 * q
				P("bloco", V(0.36, 2.6 - k * 0.1, 0.3), C(-1, 0, -9) * A(0, 0, a) * C(7.2 - k * 0.36, 0, 0), ARCO[k], M.Neon)
			end
		end
		P("bola", V(16, 5, 8), C(-7, 0, -6), rgb(112, 176, 74), M.Grass)
		P("bola", V(14, 4, 8), C(8, 0, -6), rgb(96, 158, 64), M.Grass)
		cone(P, 2.4, 3.6, C(3.8, 1.3, -3), rgb(250, 244, 232), rgb(236, 226, 208), 2)
		P("cilindro", V(3.8, 1.5, 1.5), C(3.8, 3, -3) * A(0, 0, 90), rgb(250, 244, 232), M.Plaster)
		cone(P, 2.1, 1.3, C(3.8, 4.8, -3), rgb(216, 84, 66), rgb(196, 70, 56), 4)
		for k = 0, 3 do
			P("bloco", V(0.5, 2.5, 0.1), C(3.8, 4.7, -1.9) * A(0, 0, 25 + k * 90) * C(0, 1.35, 0), rgb(255, 250, 240), M.Fabric)
		end
		P("bola", V(0.5, 0.5, 0.5), C(3.8, 4.7, -1.8), rgb(216, 84, 66))
		arvore(P, C(-4.6, 1.7, -3), 1.2, rgb(88, 160, 62))
		arvore(P, C(-6.6, 1.4, -1), 1, rgb(104, 176, 70))
	end,
	function(P) -- floresta: árvore gigante
		for k = 0, 5 do
			pinheiro(P, C(-9 + k * 3.6, 0.3, -6 - k % 2 * 2), 1.7, rgb(58, 116, 64):Lerp(BRANCO, k % 2 * 0.1), false)
		end
		P("cilindro", V(5, 1.7, 1.7), C(2.6, 2.6, -3) * A(0, 0, 90), rgb(122, 86, 56), M.Wood)
		for k = 0, 4 do
			local a = k * 1.256
			P("bola", V(3.4, 2.5, 3.4), C(2.6 + math.cos(a) * 1.7, 5.1 + k % 2 * 0.7, -3 + math.sin(a) * 1.5), rgb(76, 152, 70):Lerp(BRANCO, k % 3 * 0.08), M.LeafyGrass)
		end
		P("bola", V(3, 2.4, 3), C(2.6, 6.7, -3), rgb(110, 184, 86), M.LeafyGrass)
		P("bloco", V(1.3, 1.1, 1), C(1.3, 3.2, -2.1), rgb(196, 144, 88), M.WoodPlanks)
		P("bloco", V(0.45, 0.45, 0.1), C(1.3, 3.2, -1.56), rgb(255, 222, 110), M.Neon)
		for k, q in { { -4.4, 0.4, 1 }, { -5.6, 0.4, 0.7 }, { 5.6, 1.4, 0.8 } } do
			P("cilindro", V(1, 0.45, 0.45) * q[3], C(q[1], 0.5 * q[3], q[2]) * A(0, 0, 90), rgb(248, 240, 224))
			P("bola", V(1.6, 1, 1.6) * q[3], C(q[1], 1.15 * q[3], q[2]), if k == 2 then rgb(255, 176, 60) else rgb(226, 62, 62))
		end
	end,
	function(P) -- praia: farol, mar, palmeiras e barco
		P("bloco", V(60, 0.2, 14), C(0, 0.35, -10), rgb(48, 178, 214), M.Glass)
		P("bloco", V(60, 0.24, 0.8), C(0, 0.35, -3), rgb(240, 252, 255), M.Neon)
		P("bola", V(6, 2.6, 4), C(5, 0, -5), rgb(240, 214, 160), M.Sand)
		for k = 0, 4 do
			P("cilindro", V(1, 1.9 - k * 0.16, 1.9 - k * 0.16), C(5, 1.6 + k, -5) * A(0, 0, 90), if k % 2 == 0 then rgb(232, 66, 62) else BRANCO)
		end
		P("cilindro", V(0.8, 0.9, 0.9), C(5, 6.5, -5) * A(0, 0, 90), rgb(255, 236, 130), M.Neon)
		cone(P, 1.7, 0.8, C(5, 6.9, -5), rgb(232, 66, 62), rgb(206, 52, 52), 3)
		for _, q in { { -5, 0, 1.2, -9 }, { -3.2, -1.6, 0.9, 10 } } do
			local pe = C(q[1], 0.2, q[2]) * A(0, 0, q[4])
			for k = 0, 3 do
				P("cilindro", V(1.1, 0.4, 0.4) * q[3], pe * C(0, (0.5 + k) * q[3], 0) * A(0, 0, 90), rgb(168, 124, 78):Lerp(BRANCO, k % 2 * 0.1), M.Wood)
			end
			for k = 0, 5 do
				P("bola", V(2.5, 0.16, 0.7) * q[3], pe * C(0, 4.1 * q[3], 0) * A(0, k * 60, 0) * A(0, 0, -20) * C(1.1 * q[3], 0, 0), rgb(76, 172, 78):Lerp(BRANCO, k % 2 * 0.12), M.Grass)
			end
		end
		P("bola", V(2.4, 0.8, 1), C(-0.6, 0.6, -7), rgb(150, 94, 60), M.Wood)
		P("cunha", V(0.1, 2.2, 1.3), C(-0.2, 2, -7) * A(0, -90, 0), BRANCO, M.Fabric)
	end,
	function(P) -- deserto: pirâmides de topo dourado
		P("bola", V(2.6, 2.6, 0.4), C(-5.6, 6.2, -14), rgb(255, 244, 190), M.Neon)
		P("bola", V(20, 4, 8), C(-8, 0, -8), rgb(226, 170, 100), M.Sand)
		P("bola", V(18, 3, 8), C(9, 0, -9), rgb(212, 156, 90), M.Sand)
		for _, q in { { 2.8, -4.5, 1 }, { -2.4, -6.5, 0.7 } } do
			for k = 0, 7 do
				local d = (6.6 - k * 0.82) * q[3]
				P("bloco", V(d, 0.72 * q[3], d), C(q[1], (0.5 + k * 0.7) * q[3], q[2]) * A(0, 34, 0), if k >= 6 then OURO else rgb(232, 188, 120):Lerp(rgb(200, 150, 90), k % 2 * 0.35), if k >= 6 then M.Metal else M.Sandstone)
			end
		end
		for _, q in { { -5.2, 0.6, 1.1 }, { 6.4, 0.2, 0.8 } } do
			local cor = rgb(92, 156, 84)
			P("cilindro", V(2.6, 0.7, 0.7) * q[3], C(q[1], 1.3 * q[3], q[2]) * A(0, 0, 90), cor, M.Grass)
			P("bola", V(0.7, 0.7, 0.7) * q[3], C(q[1], 2.6 * q[3], q[2]), cor, M.Grass)
			for _, l in { -1, 1 } do
				P("cilindro", V(0.9, 0.42, 0.42) * q[3], C(q[1] + l * 0.55 * q[3], (1.4 + l * 0.2) * q[3], q[2]), cor, M.Grass)
				P("cilindro", V(0.9, 0.42, 0.42) * q[3], C(q[1] + l * 0.9 * q[3], (1.75 + l * 0.2) * q[3], q[2]) * A(0, 0, 90), cor, M.Grass)
			end
		end
	end,
	function(P) -- neve: montanhas, castelo de gelo e boneco de neve
		monte(P, 11, 7, C(-5.5, 0, -11), rgb(126, 146, 178), BRANCO, M.Rock)
		monte(P, 9, 5.4, C(7.6, 0, -11), rgb(140, 160, 190), BRANCO, M.Rock)
		local gelo = rgb(150, 214, 248)
		P("bloco", V(3.4, 2.4, 1.6), C(2.8, 1.4, -4.6), gelo, M.Ice)
		for k = -1, 1 do
			local alto = if k == 0 then 4.4 else 3.2
			P("cilindro", V(alto, 1.2, 1.2), C(2.8 + k * 1.8, alto / 2, -4.2 - (1 - math.abs(k)) * 0.8) * A(0, 0, 90), gelo:Lerp(BRANCO, 0.25), M.Ice)
			cone(P, 1.5, 1.7, C(2.8 + k * 1.8, alto, -4.2 - (1 - math.abs(k)) * 0.8), rgb(86, 150, 236), rgb(120, 180, 250), 4)
		end
		P("bloco", V(0.8, 1.2, 0.1), C(2.8, 0.8, -3.75), rgb(60, 110, 190))
		for k = 0, 2 do -- boneco de neve
			P("bola", Vector3.one * (1.7 - k * 0.42), C(-4, 0.8 + k * 1.05, 0.4), rgb(252, 254, 255), M.Snow)
		end
		P("bola", V(0.2, 0.2, 0.7), C(-4, 2.95, 1), rgb(255, 140, 40))
		for _, l in { -1, 1 } do
			P("bola", V(0.13, 0.13, 0.13), C(-4 + l * 0.2, 3.12, 0.84), rgb(30, 30, 40))
		end
		P("cilindro", V(0.6, 0.7, 0.7), C(-4, 3.6, 0.4) * A(0, 0, 90), rgb(50, 50, 66))
		P("cilindro", V(0.1, 1.1, 1.1), C(-4, 3.3, 0.4) * A(0, 0, 90), rgb(50, 50, 66))
		pinheiro(P, C(-7, 0.2, -3), 1.3, rgb(80, 130, 110), true)
		pinheiro(P, C(7, 0.2, -2), 1.1, rgb(80, 130, 110), true)
	end,
	function(P) -- doces: castelo, pirulitos e sorvete
		P("bola", V(16, 4, 8), C(-8, 0, -8), rgb(255, 170, 214), M.Snow)
		P("bola", V(16, 5, 8), C(9, 0, -9), rgb(206, 170, 255), M.Snow)
		P("bloco", V(4, 2.4, 1.6), C(1.8, 1.4, -4.6), rgb(255, 236, 214))
		for k = -1, 1 do
			local alto = if k == 0 then 4.6 else 3.2
			for q = 0, 3 do
				P("cilindro", V(alto / 4, 1.3, 1.3), C(1.8 + k * 2, alto * (q + 0.5) / 4, -4.2) * A(0, 0, 90), if q % 2 == 0 then BRANCO else rgb(255, 110, 160))
			end
			cone(P, 1.8, 1.7, C(1.8 + k * 2, alto, -4.2), if k == 0 then rgb(120, 220, 210) else rgb(255, 214, 90), if k == 0 then rgb(90, 200, 190) else rgb(255, 190, 70), 4)
		end
		P("bloco", V(1, 1.4, 0.1), C(1.8, 0.8, -3.5), rgb(140, 84, 56))
		for k, q in { { -4.6, 0.2, 1.1 }, { 6.6, -0.4, 0.9 } } do
			P("cilindro", V(2.8, 0.22, 0.22) * q[3], C(q[1], 1.4 * q[3], q[2]) * A(0, 0, 90), BRANCO)
			for r = 0, 2 do
				local d = (2.3 - r * 0.7) * q[3]
				P("cilindro", V(0.4 + r * 0.06, d, d), C(q[1], 3.4 * q[3], q[2]) * A(0, 90, 0), if r == 1 then BRANCO elseif k == 1 then rgb(255, 84, 130) else rgb(100, 190, 255))
			end
		end
		cone(P, 0.3, 0.1, C(-6.8, 0, -2.4), BRANCO, BRANCO, 1)
		for k = 0, 3 do -- casquinha
			local d = 0.4 + k * 0.32
			P("cilindro", V(0.42, d, d), C(-6.8, 0.4 + k * 0.4, -2.4) * A(0, 0, 90), rgb(222, 160, 92))
		end
		for k = 0, 2 do
			P("bola", Vector3.one * (1.7 - k * 0.35), C(-6.8, 2.3 + k * 0.85, -2.4), ({ rgb(255, 150, 190), rgb(255, 244, 214), rgb(150, 230, 200) })[k + 1])
		end
	end,
	function(P) -- vulcão em erupção
		for k = 0, 8 do
			local d = 11 - k * 1.02
			P("cilindro", V(0.76, d, d), C(1.4, 0.3 + k * 0.7, -8) * A(0, 0, 90), rgb(84, 62, 62):Lerp(rgb(50, 38, 42), k % 2 * 0.5), M.Basalt)
		end
		P("cilindro", V(0.3, 2.3, 2.3), C(1.4, 6.35, -8) * A(0, 0, 90), rgb(255, 196, 60), M.Neon)
		for _, a in { -34, 4, 40 } do -- rios de lava
			for k = 0, 10 do
				P("bola", V(0.7 + k * 0.05, 1.3, 0.8), C(1.4, 6 - k * 0.55, -8) * A(0, a + math.sin(k * 0.9) * 6, 0) * C(0, 0, 1.3 + k * 0.42) * A(-34, 0, 0), rgb(255, 176 - k * 9, 40), M.Neon)
			end
		end
		for k = 0, 8 do -- fogo e fumaça
			local cor = if k < 5 then rgb(255, 214 - k * 32, 60) else rgb(92, 72, 78)
			P("bola", Vector3.one * (0.9 + k * 0.17), C(1.4 + math.sin(k * 2.3) * (0.4 + k * 0.16), 6.8 + k * 0.42, -8), cor, if k < 5 then M.Neon else nil)
		end
		P("bola", V(5, 0.3, 2.6), C(-4.6, 0.45, -1.2), rgb(255, 128, 34), M.Neon)
		for k = 0, 6 do
			P("bola", V(1.6, 1.1 + k % 3 * 0.5, 1.3), C(-8 + k * 2.6, 0.5, -3.4 + k % 2 * 1.4), rgb(74, 58, 60), M.Basalt)
		end
	end,
	function(P) -- espaço: foguete, planeta com anel e estrelas
		for k = 1, 22 do
			local t = 0.09 + k % 4 * 0.06
			P("bola", V(t, t, t), C((k * 5.7) % 20 - 10, 2.4 + (k * 3.1) % 6.4, -13), BRANCO, M.Neon)
		end
		local planeta = C(-5.2, 5.4, -10) * A(24, 0, 20)
		P("bola", Vector3.one * 3.6, planeta, rgb(255, 160, 90), M.Marble)
		P("bola", V(3.64, 0.8, 3.64), planeta, rgb(255, 206, 130), M.Marble)
		for k = 0, 23 do
			P("bola", V(0.8, 0.1, 0.8), planeta * A(0, k * 15, 0) * C(2.9, 0, 0), if k % 2 == 0 then rgb(190, 140, 255) else rgb(130, 220, 255), M.Neon)
		end
		P("bola", Vector3.one * 1.4, C(6.8, 6.8, -11), rgb(120, 200, 255), M.Marble)
		P("cilindro", V(3.4, 1.6, 1.6), C(3.2, 2.9, -3) * A(0, 0, 90), rgb(244, 246, 252)) -- foguete
		cone(P, 1.6, 1.6, C(3.2, 4.6, -3), rgb(255, 84, 92), rgb(232, 66, 78), 5)
		P("bola", V(0.8, 0.8, 0.4), C(3.2, 3.6, -2.25), rgb(90, 210, 255), M.Neon)
		for k = 0, 2 do
			P("cunha", V(0.2, 1.5, 1), C(3.2, 1.5, -3) * A(0, k * 120 + 90, 0) * C(0, 0, -1.15), rgb(255, 84, 92))
		end
		P("bola", V(1.1, 1.4, 1.1), C(3.2, 0.8, -3), rgb(255, 196, 70), M.Neon)
		for _, q in { { -5.4, 0, 2.6 }, { 6.8, -1, 1.8 }, { -1.4, -4.6, 2 } } do -- crateras
			P("cilindro", V(0.6, q[3], q[3]), C(q[1], 0.36, q[2]) * A(0, 0, 90), rgb(166, 148, 214), M.Slate)
			P("cilindro", V(0.64, q[3] * 0.7, q[3] * 0.7), C(q[1], 0.36, q[2]) * A(0, 0, 90), rgb(78, 62, 122), M.Slate)
		end
	end,
}

local CHAO = {
	{ rgb(124, 190, 82), M.Grass }, { rgb(92, 154, 72), M.Grass }, { rgb(244, 220, 168), M.Sand }, { rgb(236, 186, 116), M.Sand },
	{ rgb(244, 248, 254), M.Snow }, { rgb(255, 196, 226), M.Snow }, { rgb(96, 76, 76), M.Basalt }, { rgb(134, 114, 182), M.Slate },
} :: { any }

-- monta a maquete dentro da tela v e devolve a câmera
function Paisagens.montar(v: ViewportFrame, i: number): Camera
	local m = Instance.new("Model")
	m.Name = "Paisagem"
	local function P(forma: string, tam: Vector3, cf: CFrame, cor: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CastShadow = true, false, false
		p.Size, p.CFrame, p.Color, p.Material = tam, cf, cor, material or M.SmoothPlastic
		if forma == "bola" then
			Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		elseif forma == "cilindro" then
			p.Shape = Enum.PartType.Cylinder
		elseif forma == "cunha" then
			p.Shape = Enum.PartType.Wedge
		end
		p.Parent = m
		return p
	end
	local chao = CHAO[i]
	P("bloco", V(60, 1, 30), C(0, -0.25, -4), chao[1], chao[2])
	-- caminho até o buraco dourado, com a bandeira
	local claro = chao[1]:Lerp(BRANCO, 0.28)
	for k = 0, 3 do
		P("bloco", V(3.4, 0.1, 1.9), C(-0.6 - k * 0.1, 0.27, 5.6 - k * 1.9), if k % 2 == 0 then claro else chao[1]:Lerp(BRANCO, 0.14), chao[2])
	end
	P("cilindro", V(0.2, 3.6, 3.6), C(-1, 0.32, -1.6) * A(0, 0, 90), OURO)
	P("cilindro", V(0.26, 2.9, 2.9), C(-1, 0.36, -1.6) * A(0, 0, 90), claro, chao[2])
	P("cilindro", V(3.8, 0.14, 0.14), C(-1, 2.2, -1.6) * A(0, 0, 90), BRANCO)
	P("cunha", V(0.12, 1.1, 1.8), C(-0.05, 3.5, -1.6) * A(0, -90, 0), OURO, M.Neon)
	P("bola", V(0.75, 0.75, 0.75), C(-0.9, 0.7, 4), BRANCO)
	CENAS[i](P)
	m.Parent = v
	local camera = Instance.new("Camera")
	camera.FieldOfView = 38
	camera.CFrame = CFrame.lookAt(V(0, 4.4, 14.5), V(0, 3.2, -3))
	camera.Parent = v
	v.CurrentCamera = camera
	-- a luz acompanha o clima do bioma
	v.Ambient = if i == 7 then rgb(190, 130, 120) elseif i == 8 then rgb(170, 150, 215) else rgb(175, 175, 185)
	v.LightColor = if i == 7 then rgb(255, 190, 140) else BRANCO
	return camera
end

return Paisagens
