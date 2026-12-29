-- MODELOS: constrói os tacos e as bolas em 3D, só com peças do próprio Roblox.
local CollectionService = game:GetService("CollectionService")
local Config = require(script.Parent.Config)
local enfeitarMascote = require(script.Parent.Mascote)
local Elementos = require(script.Parent.Elementos)
local Padrao = require(script.Parent.Padrao)
local Loja = require(script.Parent.Loja)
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
		p.CastShadow = tam.Magnitude > 0.7 and material ~= Enum.Material.Neon -- enfeite pequeno sem sombra: mais leve no celular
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
		l.Color, l.Range, l.Brightness, l.Shadows = info.aura, 6 + tam * 3.4, 0.7, false
		l.Parent = alvo
	end
end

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
-- os enfeites do tema por cima do padrão (chifres, cristais, escamas...). Nos temas de vidro os
-- detalhes ficavam do lado de dentro: aqui eles sobem para a superfície
local PUROS = { cosmico = true, galaxia = true }
local function enfeitar(P: any, anima: any, info: any, sup: Ponto, u: number, topo: CFrame, q: number, giro: CFrame?)
	if PUROS[info.elemento] then
		return -- o padrão já é o desenho deles
	end
	local sobe = if (Elementos.de(info).trans or 0) > 0 then 0.15 * u else 0
	Elementos.vestir({ P = P, anima = anima, giro = giro, u = u, topo = topo, q = q, sup = function(quantos, f)
		sup(quantos, function(cf, k)
			f(cf * C(0, 0, sobe), k)
		end)
	end }, info)
end

-- O punho fica na origem; o cabo desce até a cabeça, que aponta para a frente (-Z)
function Modelos.taco(n: number, presa: boolean?, simples: boolean?): Model
	local t = Config.taco(n)
	local g = math.min(n, 15) -- a partir daqui não cresce mais
	local s = if presa then 0.92 + g * 0.028 else 0.9 + g * 0.055
	local m, P, anima = oficina(t.nome, s, presa == true)
	local cabeca, base, meio = Padrao.taco(P, anima, Padrao.cores(t, t.cabeca), presa == true or simples == true)
	enfeitar(P, anima, t, elipse(base, meio), if n > Loja.PRIMEIRA then 0.44 else 0.34, base, if n > Loja.PRIMEIRA then 0.6 elseif presa or simples then 0.35 else 0.5) -- as skins da loja têm mais enfeites
	aura(0.9 + g * 0.035, cabeca, t, 0.8 + g * 0.03, presa == true)
	if presa then -- rastro de luz quando o taco se mexe
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = V(0, 0.5, 0), V(0, -0.5, 0)
		a0.Parent, a1.Parent = cabeca, cabeca
		local r = Instance.new("Trail")
		r.Attachment0, r.Attachment1, r.Lifetime, r.LightEmission = a0, a1, 0.26, 0.4
		r.Color = Modelos.corAura(t)
		r.LightInfluence, r.WidthScale = 0, NumberSequence.new(1, 0.1)
		r.Transparency = NumberSequence.new(0.3, 1)
		r.Parent = cabeca
	end
	return pronto(m)
end

-- O punho fica na origem e a barra aponta para a frente (Z), com um peso em cada ponta
function Modelos.halter(n: number, presa: boolean?, simples: boolean?): Model
	local h = Config.halteres[n]
	local g = math.min(n, 15)
	local m, P, anima = oficina(h.nome, if presa then 0.62 + g * 0.013 else 0.85 + g * 0.05, presa == true) -- menor na mão, para não tampar o boneco
	local pesos = Padrao.halter(P, anima, Padrao.cores(h, h.cor), presa == true or simples == true)
	for k, l in { -1, 1 } do
		enfeitar(P, anima, h, barril(C(0, 0, l * 0.69), 0.72, 0.13, l), 0.42, C(0, 0.3, l * 0.72), if presa or simples then 0.3 else 0.55, C(0, 0, l * 0.69) * A(90, 0, 0))
		aura(if presa then 0.62 + g * 0.022 else 0.9 + g * 0.05, pesos[k], h, if presa then 0.7 + g * 0.02 else 0.45, presa == true)
	end
	return pronto(m)
end

-- sem "raio", sai do tamanho de verdade (pequena) e com menos detalhes; nos menus ela é grande e completa
function Modelos.bola(n: number, raio: number?): Model
	local b = Config.bolas[n]
	local r = raio or b.raio
	local m, P, anima = oficina(b.nome, r, false)
	local corpo = Padrao.bola(P, anima, Padrao.cores(b, b.cor), raio == nil)
	enfeitar(P, anima, b, elipse(C(), V(1, 1, 1)), 0.5, C(), if raio then 0.7 else 0.4, C())
	aura(0.3 + r * 0.9, corpo, b, 1, true)
	return pronto(m)
end

-- a abelhinha Bia, que ensina no tutorial
function Modelos.mascote(): Model
	local m, P = oficina("Bia", 1, false)
	local info = { cor = Color3.fromRGB(255, 205, 50), detalhe = Color3.fromRGB(255, 240, 150), aura = Color3.fromRGB(255, 215, 70) }
	P(V(2, 2, 2), info.cor, C(), "bolha")
	enfeitarMascote(P, info)
	return pronto(m)
end

return Modelos
