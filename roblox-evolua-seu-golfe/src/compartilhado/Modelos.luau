-- MODELOS: constrói os tacos e as bolas em 3D, só com peças do próprio Roblox.
local CollectionService = game:GetService("CollectionService")
local Config = require(script.Parent.Config)
local enfeitarMascote = require(script.Parent.Mascote)
local Elementos = require(script.Parent.Elementos)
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
	local tipoAgora: string?, eixoAgora: CFrame, forcaAgora = nil, C(), 0
	-- as próximas peças se mexem deste jeito (veja MOVER em Encanto) em volta do eixo; sem tipo, ficam paradas
	local function anima(tipo: string?, eixo: CFrame?, forca: number?)
		tipoAgora = tipo
		if tipo and eixo then
			eixoAgora = raiz.CFrame:Inverse() * C(eixo.Position * s) * eixo.Rotation
			forcaAgora = (forca or 1) * (if tipo == "gira" or tipo == "roda" or tipo == "orbita" or tipo == "balanca" then 1 else s)
		end
	end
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
		elseif forma == "bolha" and tam.X == tam.Y and tam.Y == tam.Z then
			p.Shape = Enum.PartType.Ball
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
		if tipoAgora then
			p:SetAttribute("Anima", tipoAgora)
			p:SetAttribute("Eixo", eixoAgora)
			p:SetAttribute("Forca", forcaAgora)
		end
		p.Parent = m
		return p
	end
	return m, P, anima
end
local function contornar(m: Model, cor: Color3)
	local h = Instance.new("Highlight")
	h.FillTransparency = 1
	h.OutlineColor = cor
	h.OutlineTransparency = 0.7 -- contorno leve, para não parecer desenho
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = m
end
Modelos.contornar = contornar

local ARCO = Elementos.ARCO
-- cor da aura (o Arco-Íris usa todas)
function Modelos.corAura(h: any): ColorSequence
	if h.elemento ~= "arcoiris" and h.elemento ~= "unicornio" then
		return ColorSequence.new(h.aura:Lerp(BRANCO, 0.35), h.aura)
	end
	local pontos = {}
	for k, c in ARCO do
		pontos[k] = ColorSequenceKeypoint.new((k - 1) / (#ARCO - 1), c)
	end
	return ColorSequence.new(pontos)
end
local DEITADO = A(0, 0, 90)
-- guarda a transparência de cada peça, para esconder e mostrar sem perder o brilho
local function pronto(m: Model): Model
	for _, p in m:GetChildren() do
		p:SetAttribute("Transparencia", (p :: BasePart).Transparency)
	end
	CollectionService:AddTag(m, "Item") -- o Encanto procura por esta marca
	return m
end
-- partículas do elemento e uma luz da mesma cor
local function aura(tam: number, alvo: BasePart, info: any, forca: number, luz: boolean)
	Elementos.soltar(alvo, info, tam, forca)
	if luz then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = info.aura, 7 + tam * 4, 1.4, false
		l.Parent = alvo
	end
end
local METAL, NEON, BORRACHA = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.Rubber
local PRETO = Color3.new()
local COURO = Color3.fromRGB(40, 40, 46)

-- superfícies onde os detalhes do elemento são colocados: devolvem a posição com o eixo Z para fora
type Ponto = (number, (CFrame, number) -> ()) -> ()
local function elipse(centro: CFrame, meio: Vector3): Ponto
	return function(quantos, f)
		quantos = math.floor(quantos)
		for k = 0, quantos - 1 do
			local y = 1 - (k + 0.5) / quantos * 2
			local a = k * 2.39996
			local r = math.sqrt(1 - y * y)
			local d = V(math.cos(a) * r, y, math.sin(a) * r)
			local p = d * meio
			f(centro * CFrame.lookAt(p, p - V(d.X / meio.X, d.Y / meio.Y, d.Z / meio.Z).Unit), k)
		end
	end
end
-- cilindro deitado no eixo Z: a lateral e um pouco da tampa de fora
local function barril(centro: CFrame, raio: number, meio: number, fora: number): Ponto
	return function(quantos, f)
		quantos = math.floor(quantos)
		for k = 0, quantos - 1 do
			local a = k * 2.39996
			if k % 4 == 3 then
				local r = raio * (0.3 + k * 5 % 7 * 0.075)
				local p = V(math.cos(a) * r, math.sin(a) * r, fora * meio)
				f(centro * CFrame.lookAt(p, p - V(0, 0, fora), V(0, 1, 0)), k)
			else
				local d = V(math.cos(a), math.sin(a), 0)
				local p = d * raio + V(0, 0, (k * 0.618 % 1 - 0.5) * meio * 1.5)
				f(centro * CFrame.lookAt(p, p - d, V(0, 0, 1)), k)
			end
		end
	end
end
-- as duas faces de uma lâmina
local function faces(centro: CFrame, meio: Vector3): Ponto
	return function(quantos, f)
		quantos = math.floor(quantos)
		for k = 0, quantos - 1 do
			local l = if k % 2 == 0 then 1 else -1
			local p = V(l * meio.X, (k * 0.382 % 1 - 0.5) * 1.5 * meio.Y, (k * 0.618 % 1 - 0.5) * 1.7 * meio.Z)
			f(centro * CFrame.lookAt(p, p - V(l, 0, 0)), k)
		end
	end
end
-- pinta uma peça com a casca do elemento
local function casca(p: BasePart, e: any): BasePart
	p.Transparency, p.Reflectance = e.trans or 0, e.reflexo or 0
	return p
end

local FORMAS_TACO = { "graveto", "driver", "ferro", "ferro", "ferro", "driver", "ferro", "putter", "driver", "driver", "ferro", "driver", "driver", "ferro", "driver", "ferro", "driver", "driver", "driver", "ferro", "driver", "driver", "ferro", "driver", "ferro", "driver", "driver", "driver", "driver", "ferro", "driver", "putter", "driver", "ferro", "driver" }
-- O punho fica na origem; o cabo desce até a cabeça, que aponta para a frente (-Z)
function Modelos.taco(n: number, presa: boolean?): Model
	local t = Config.tacos[n]
	local e = Elementos.de(t)
	local g = math.min(n, 15) -- a partir daqui não cresce mais
	local s = if presa then 0.92 + g * 0.028 else 0.9 + g * 0.055
	local m, P, anima = oficina(t.nome, s, presa == true)
	local cor, mat, metal = e.cor or t.cabeca, e.mat, e.metal
	local y = -3.4
	local cabeca: BasePart
	local forma = t.forma or FORMAS_TACO[n]
	if forma == "graveto" then -- um galho de verdade
		local madeira = Enum.Material.Wood
		P(V(0.95, 0.22, 0.22), t.cabo, DEITADO, "cilindro", madeira) -- raiz
		for k = 0, 3 do
			P(V(0.9, 0.2 - k * 0.012, 0.2 - k * 0.012), t.cabo:Lerp(PRETO, k % 2 * 0.12), C(math.sin(k * 2) * 0.03, -0.8 - k * 0.76, math.cos(k * 2) * 0.03) * A(math.sin(k * 3) * 5, 0, math.cos(k * 2) * 5) * DEITADO, "cilindro", madeira)
		end
		P(V(0.8, 0.09, 0.09), t.cabo, C(0.24, -2, 0) * A(0, 0, 42), "cilindro", madeira)
		P(V(0.5, 0.07, 0.07), t.cabo, C(-0.14, -1.2, 0.05) * A(0, 0, -40), "cilindro", madeira)
		anima("balanca", C(0.24, -1.7, 0), 0.22) -- folhas ao vento
		for k = 0, 5 do
			P(V(0.34, 0.03, 0.18), Color3.fromRGB(104, 150, 66):Lerp(PRETO, k % 2 * 0.15), C(0.52 - k * 0.05, -1.72 + k * 0.05, (k % 2 - 0.5) * 0.3) * A(k * 20, k * 60, 30), "bolha", Enum.Material.Grass)
		end
		anima()
		cabeca = P(V(0.4, 0.42, 1.2), t.cabeca, C(0, y, -0.36) * A(-14, 0, 0), "bolha", madeira)
		P(V(0.3, 0.3, 0.34), t.cabeca:Lerp(PRETO, 0.2), C(0.1, y + 0.1, -0.1), "bolha", madeira)
		aura(0.9, cabeca, t, 1, presa == true)
	else
		-- punho de borracha com ranhuras, cabo de aço que afina e encaixe
		P(V(0.95, 0.25, 0.25), COURO, DEITADO, "cilindro", BORRACHA) -- raiz
		P(V(0.5, 0.21, 0.21), COURO, C(0, -0.68, 0) * DEITADO, "cilindro", BORRACHA)
		P(V(0.08, 0.29, 0.29), metal, C(0, 0.5, 0) * DEITADO, "cilindro", METAL)
		for k = 0, 8 do
			P(V(0.03, 0.265 - k * 0.004, 0.265 - k * 0.004), Color3.fromRGB(78, 78, 88), C(0, 0.36 - k * 0.13, 0) * DEITADO, "cilindro", BORRACHA)
		end
		P(V(0.05, 0.235, 0.235), t.aura, C(0, -0.95, 0) * DEITADO, "cilindro", NEON)
		for k = 0, 3 do -- cabo em degraus finos, como os de aço
			local d = 0.165 - k * 0.014
			P(V(0.56, d, d), metal:Lerp(Color3.fromRGB(210, 214, 222), 0.4), C(0, -1.23 - k * 0.55, 0) * DEITADO, "cilindro", METAL)
			P(V(0.03, d + 0.025, d + 0.025), metal, C(0, -1.5 - k * 0.55, 0) * DEITADO, "cilindro", METAL)
		end
		P(V(0.3, 0.19, 0.19), COURO, C(0, -3.05, 0) * DEITADO, "cilindro")
		P(V(0.04, 0.22, 0.22), t.aura, C(0, -2.92, 0) * DEITADO, "cilindro", NEON)
		if forma == "ferro" then -- lâmina de aço: calcanhar, ponta arredondada, sola grossa e ranhuras
			local base = C(0, y - 0.06, -0.5) * A(-10, 0, 0)
			P(V(0.5, 0.26, 0.26), metal, C(0, y + 0.16, -0.02) * DEITADO, "cilindro", METAL)
			cabeca = casca(P(V(0.24, 0.8, 1.05), cor, base, nil, mat), e)
			casca(P(V(0.24, 0.98, 0.98), cor, base * C(0, 0.09, -0.52), "cilindro", mat), e)
			P(V(0.3, 0.2, 1.5), metal, base * C(0, -0.4, -0.18), nil, METAL)
			P(V(0.32, 0.2, 0.2), metal, base * C(0, -0.4, -0.93), "cilindro", METAL)
			P(V(0.27, 0.07, 1.0), metal, base * C(0, 0.42, 0.02) * A(4, 0, 0), nil, METAL)
			for k = 0, 4 do
				P(V(0.255, 0.025, 0.72), if k == 2 then t.aura else COURO, base * C(0, -0.2 + k * 0.12, -0.28), nil, if k == 2 then NEON else nil)
			end
			Elementos.vestir({ P = P, anima = anima, sup = faces(base * C(0, 0.08, -0.28), V(0.12, 0.42, 0.72)), u = 0.4, topo = base * C(0, 0, -0.25), q = 0.6 }, t)
		elseif forma == "putter" then -- martelo de precisão
			local base = C(0, y - 0.05, -0.35)
			cabeca = casca(P(V(0.95, 0.42, 1.5), cor, base, nil, mat), e)
			P(V(1.03, 0.14, 1.58), metal, base * C(0, -0.17, 0), nil, METAL) -- sola
			P(V(0.08, 0.4, 0.8), metal, base * C(0.5, 0, 0), nil, METAL) -- face que bate na bola
			P(V(0.9, 0.05, 0.06), BRANCO, base * C(0, 0.23, 0), nil, NEON)
			for _, l in { -1, 1 } do
				P(V(0.5, 0.42, 0.42), metal, base * C(0, 0, l * 0.62) * DEITADO, "cilindro", METAL)
				P(V(0.53, 0.26, 0.26), t.aura, base * C(0, 0, l * 0.62) * DEITADO, "cilindro", NEON)
			end
			Elementos.vestir({ P = P, anima = anima, sup = elipse(base * C(0, 0.03, 0), V(0.5, 0.24, 0.78)), u = 0.46, topo = base, q = 0.9 }, t)
		else -- driver: cabeça grande e arredondada, sola de metal e placa de batida
			local base = C(0, y, -0.42)
			local meio = V(0.62, 0.42, 0.78)
			P(V(0.42, 0.24, 0.24), metal, C(0, y + 0.42, -0.06) * DEITADO, "cilindro", METAL)
			cabeca = casca(P(meio * 2, cor, base, "bolha", mat), e)
			if e.nucleo then
				P(meio * 1.62, e.nucleo, base, "bolha", if e.aceso then NEON else nil)
			end
			P(V(1.27, 0.34, 1.59), metal, base * C(0, -0.2, 0), "bolha", METAL)
			for _, l in { -1, 1 } do
				P(V(0.1, 0.46, 0.86), metal, base * C(l * 0.56, -0.02, 0) * A(0, 0, l * -6), nil, METAL)
				for k = -1, 1 do
					P(V(0.03, 0.025, 0.6), COURO, base * C(l * 0.615, k * 0.11 - 0.02, 0) * A(0, 0, l * -6))
				end
			end
			P(V(0.05, 0.03, 0.34), t.aura, base * C(0, 0.41, 0), nil, NEON) -- marca de mira
			Elementos.vestir({ P = P, anima = anima, sup = elipse(base, meio), u = 0.5, topo = base, q = 0.85 }, t)
		end
		aura(0.9 + g * 0.035, cabeca, t, 0.8 + g * 0.03, presa == true)
	end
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
	local e = Elementos.de(h)
	local g = math.min(n, 15)
	local m, P, anima = oficina(h.nome, if presa then 0.62 + g * 0.013 else 0.85 + g * 0.05, presa == true) -- menor na mão, para não tampar o boneco
	local EM_Z = A(0, 90, 0) -- cilindro deitado para a frente
	local cor, mat, metal = e.cor or h.cor, e.mat, e.metal
	P(V(1.5, 0.22, 0.22), Color3.fromRGB(196, 202, 212), EM_Z, "cilindro", METAL) -- barra (raiz)
	P(V(0.42, 0.27, 0.27), Color3.fromRGB(176, 182, 194), EM_Z, "cilindro", METAL) -- punho mais grosso no meio
	for k = -5, 5 do -- recartilhado: ranhuras para a mão não escorregar
		P(V(0.02, 0.265 - math.abs(k) * 0.004, 0.265 - math.abs(k) * 0.004), Color3.fromRGB(104, 108, 120), C(0, 0, k * 0.065) * EM_Z, "cilindro", METAL)
	end
	for _, l in { -1, 1 } do
		local z = l * 0.88 -- meio do peso
		local peso: BasePart
		local sup: Ponto
		-- colar cromado
		P(V(0.1, 0.46, 0.46), metal, C(0, 0, l * 0.42) * EM_Z, "cilindro", METAL)
		P(V(0.05, 0.54, 0.54), h.aura, C(0, 0, l * 0.48) * EM_Z, "cilindro", NEON)
		if e.forma == "hex" then -- halter sextavado de academia, com as quinas chanfradas
			for k = 0, 2 do
				local giro = C(0, 0, z) * A(0, 0, 30 + k * 60)
				local p = casca(P(V(1.24, 0.716, 0.52), cor, giro, nil, mat), e)
				peso = peso or p
				casca(P(V(1.04, 0.6, 0.74), cor:Lerp(PRETO, 0.12), giro, nil, mat), e)
			end
			P(V(0.78, 0.7, 0.7), metal, C(0, 0, z) * EM_Z, "cilindro", METAL)
			sup = barril(C(0, 0, z), 0.62, 0.36, l)
		elseif e.forma == "anilha" then -- anilhas de verdade, uma menor que a outra, presas por uma rosca
			for k = 0, 2 do
				local d = 1.46 - k * 0.24
				local onde = C(0, 0, l * (0.62 + k * 0.22)) * EM_Z
				local p = casca(P(V(0.19, d, d), cor:Lerp(PRETO, k * 0.07), onde, "cilindro", mat), e)
				peso = peso or p
				P(V(0.11, d + 0.05, d + 0.05), metal, onde, "cilindro", METAL)
				P(V(0.2, d * 0.72, d * 0.72), cor:Lerp(PRETO, 0.22), onde, "cilindro", mat)
			end
			P(V(0.3, 0.42, 0.42), metal, C(0, 0, l * 1.22) * EM_Z, "cilindro", METAL)
			for k = 0, 5 do
				P(V(0.1, 0.16, 0.24), metal, C(0, 0, l * 1.22) * A(0, 0, k * 60) * C(0, 0.22, 0), nil, METAL)
			end
			sup = barril(C(0, 0, l * 0.62), 0.73, 0.1, l)
		else -- halter redondo profissional: barril entre duas tampas de metal
			peso = casca(P(V(0.72, 1.3, 1.3), cor, C(0, 0, z) * EM_Z, "cilindro", mat), e)
			if e.nucleo then
				P(V(0.66, 1.02, 1.02), e.nucleo, C(0, 0, z) * EM_Z, "cilindro", if e.aceso then NEON else nil)
			end
			for _, q in { -1, 1 } do
				P(V(0.07, 1.36, 1.36), metal, C(0, 0, z + q * 0.36) * EM_Z, "cilindro", METAL)
				P(V(0.1, 1.16, 1.16), metal:Lerp(PRETO, 0.25), C(0, 0, z + q * 0.39) * EM_Z, "cilindro", METAL)
			end
			sup = barril(C(0, 0, z), 0.65, 0.38, l)
		end
		-- medalhão aceso na ponta
		local ponta = if e.forma == "anilha" then 1.38 elseif e.forma == "hex" then 1.27 else 1.33
		P(V(0.05, 0.56, 0.56), metal, C(0, 0, l * ponta) * EM_Z, "cilindro", METAL)
		P(V(0.06, 0.42, 0.42), h.aura, C(0, 0, l * ponta) * EM_Z, "cilindro", NEON)
		P(V(0.07, 0.3, 0.3), cor:Lerp(PRETO, 0.3), C(0, 0, l * ponta) * EM_Z, "cilindro", mat)
		Elementos.vestir({ P = P, anima = anima, giro = if e.forma == "redondo" then C(0, 0, z) * A(90, 0, 0) else nil, sup = sup, u = 0.6, topo = C(0, 0, z), q = 1.1 }, h)
		aura(if presa then 0.62 + g * 0.022 else 0.9 + g * 0.05, peso, h, if presa then 0.7 + g * 0.02 else 0.45, presa == true)
	end
	return pronto(m)
end

function Modelos.bola(n: number): Model
	local b = Config.bolas[n]
	local e = Elementos.de(b)
	local m, P, anima = oficina(b.nome, b.raio, false)
	local cor = e.cor or b.cor
	local corpo = casca(P(V(2, 2, 2), cor, C(), "bolha", e.mat), e)
	if e.nucleo then
		P(V(1.66, 1.66, 1.66), e.nucleo, C(), "bolha", if e.aceso then NEON else nil)
	else -- covinhas de bola de golfe
		elipse(C(), V(1, 1, 1))(if e.vestir then 34 else 72, function(cf)
			P(V(0.23, 0.23, 0.045), cor:Lerp(PRETO, 0.13), cf, "bolha", if e.mat == METAL then METAL else nil)
		end)
	end
	Elementos.vestir({ P = P, anima = anima, giro = C(), sup = elipse(C(), V(1, 1, 1)), u = 0.9, topo = C(), q = 1.35 }, b)
	aura(0.7 + b.raio * 0.5, corpo, b, 1, true)
	return pronto(m)
end

-- a abelhinha Bia, que ensina no tutorial
function Modelos.mascote(): Model
	local m, P = oficina("Bia", Config.bolas[26].raio, false)
	local info = { cor = Color3.fromRGB(255, 205, 50), detalhe = Color3.fromRGB(255, 240, 150), aura = Color3.fromRGB(255, 215, 70) }
	P(V(2, 2, 2), info.cor, C(), "bolha")
	enfeitarMascote(P, info)
	return pronto(m)
end

return Modelos
