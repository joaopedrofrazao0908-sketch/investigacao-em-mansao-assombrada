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
	p.CastShadow = tamanho.X * tamanho.Y * tamanho.Z > 30 -- peça pequena não faz sombra: fica leve
	p.Parent = pai
	return p
end

local DEITADO = CFrame.Angles(0, 0, math.pi / 2) -- cilindros do Roblox apontam para o eixo X
local M = Enum.Material

local LISO = M.SmoothPlastic
local LUZES = { Color3.fromRGB(255, 60, 70), Color3.fromRGB(255, 215, 50), Color3.fromRGB(60, 230, 90), Color3.fromRGB(50, 150, 255), Color3.fromRGB(255, 90, 220) }
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

-- bloco de montar: caixa com pinos quadrados em cima (n x n)
local function bloco(pai: Instance, nome: string, tam: Vector3, cf: CFrame, cor: Color3, n: number?): Part
	local p = parte(pai, nome, tam, cf, cor, LISO)
	local lado = math.min(n or 0, 2)
	for a = 1, lado do
		for c = 1, lado do
			local x, z = tam.X / lado, tam.Z / lado
			local pino = parte(pai, "Pino", Vector3.new(x * 0.55, math.min(x, z) * 0.14, z * 0.55), cf * CFrame.new((a - (lado + 1) / 2) * x, tam.Y / 2 + math.min(x, z) * 0.06, (c - (lado + 1) / 2) * z), cor:Lerp(BRANCO, 0.12), LISO)
			pino.CastShadow = false
		end
	end
	return p
end
local function lampada(pai: Instance, tam: number, cf: CFrame, k: number)
	parte(pai, "Lampada", Vector3.one * tam, cf * CFrame.Angles(math.pi / 4, 0, math.pi / 4), LUZES[k % #LUZES + 1], M.Neon).CastShadow = false
end
-- fio de luzinhas pendurado entre dois pontos
local function varal(pai: Instance, de: Vector3, ate: Vector3, quantas: number, tam: number)
	local barriga = (ate - de).Magnitude * 0.12
	local antes = de
	for k = 1, quantas do
		local t = k / quantas
		local p = de:Lerp(ate, t) - Vector3.new(0, barriga * 4 * t * (1 - t), 0)
		parte(pai, "Fio", Vector3.new(tam * 0.18, tam * 0.18, (p - antes).Magnitude), CFrame.lookAt((p + antes) / 2, p), Color3.fromRGB(25, 70, 40), LISO).CastShadow = false
		if k < quantas then
			lampada(pai, tam, CFrame.new(p - Vector3.new(0, tam * 0.6, 0)), k)
		end
		antes = p
	end
end
-- poste listrado de doce
local function poste(pai: Instance, pos: Vector3, altura: number, grossura: number)
	for k = 0, 7 do
		parte(pai, "Poste", Vector3.new(grossura, altura / 8, grossura), CFrame.new(pos + Vector3.new(0, altura * (k + 0.5) / 8, 0)) * CFrame.Angles(0, k * 0.2, 0), if k % 2 == 0 then Color3.fromRGB(235, 35, 55) else BRANCO, LISO)
	end
	lampada(pai, grossura * 1.3, CFrame.new(pos + Vector3.new(0, altura + grossura * 0.6, 0)), 1)
end
local function presente(pai: Instance, cf: CFrame, t: number, k: number)
	local fita = LUZES[(k + 1) % #LUZES + 1]
	bloco(pai, "Presente", Vector3.new(t, t * 0.8, t), cf * CFrame.new(0, t * 0.4, 0), LUZES[k % #LUZES + 1], 3)
	parte(pai, "Fita", Vector3.new(t * 1.04, t * 0.86, t * 0.2), cf * CFrame.new(0, t * 0.42, 0), fita, LISO)
	parte(pai, "Fita", Vector3.new(t * 0.2, t * 0.86, t * 1.04), cf * CFrame.new(0, t * 0.42, 0), fita, LISO)
	for _, l in { -1, 1 } do
		parte(pai, "Laco", Vector3.new(t * 0.4, t * 0.25, t * 0.18), cf * CFrame.new(l * t * 0.2, t * 0.98, 0) * CFrame.Angles(0, 0, l * 0.5), fita, LISO)
	end
end

local enfeites: { [string]: (Instance, CFrame, number, Color3) -> () } = {
	cogumelo = function(pai, cf, s, cor)
		if s > 0.95 then -- árvore de blocos
			parte(pai, "Tronco", Vector3.new(2.2, 8, 2.2) * s, cf * CFrame.new(0, 4 * s, 0), Color3.fromRGB(150, 88, 45), LISO)
			local verde = Color3.fromRGB(70, 205, 55)
			bloco(pai, "Copa", Vector3.new(10, 4.5, 10) * s, cf * CFrame.new(0, 9 * s, 0), verde, 3)
			bloco(pai, "Copa", Vector3.new(7, 4, 7) * s, cf * CFrame.new(0, 13 * s, 0), verde:Lerp(BRANCO, 0.12), 2)
			for k = 0, 3 do
				local a = k * math.pi / 2 + 0.6
				parte(pai, "Fruta", Vector3.one * 1.3 * s, cf * CFrame.new(math.cos(a) * 5 * s, (8 + k % 2 * 1.6) * s, math.sin(a) * 5 * s), cor, LISO)
			end
		else
			parte(pai, "Caule", Vector3.new(2, 5, 2) * s, cf * CFrame.new(0, 2.5 * s, 0), Color3.fromRGB(255, 240, 215), LISO)
			parte(pai, "Chapeu", Vector3.new(8, 2.4, 8) * s, cf * CFrame.new(0, 5.6 * s, 0), cor, LISO)
			bloco(pai, "Chapeu", Vector3.new(5.4, 1.8, 5.4) * s, cf * CFrame.new(0, 7.6 * s, 0), cor, 2)
			for k = 0, 3 do
				parte(pai, "Pinta", Vector3.new(1.8, 1.2, 0.3) * s, cf * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(1.2 * s, 5.7 * s, -4 * s), BRANCO, LISO)
			end
		end
	end,
	arvore = function(pai, cf, s, cor) -- pinheiro em degraus, com luzinhas e estrela
		parte(pai, "Tronco", Vector3.new(2.6, 5, 2.6) * s, cf * CFrame.new(0, 2.5 * s, 0), Color3.fromRGB(130, 75, 40), LISO)
		for k = 0, 4 do
			local d = (14 - k * 2.7) * s
			bloco(pai, "Folhas", Vector3.new(d, 3 * s, d), cf * CFrame.new(0, (6 + k * 3) * s, 0), cor:Lerp(BRANCO, k * 0.06), if k == 4 then nil elseif k < 2 then 3 else 2)
			if k < 4 then
				for c = 0, 3 do
					local a = c * math.pi / 2 + math.pi / 4
					lampada(pai, 0.9 * s, cf * CFrame.new(math.cos(a) * d * 0.7, (5 + k * 3) * s, math.sin(a) * d * 0.7), k + c)
				end
			end
		end
		for k = 0, 1 do
			parte(pai, "Estrela", Vector3.new(2.6, 2.6, 0.8) * s, cf * CFrame.new(0, 21.3 * s, 0) * CFrame.Angles(0, 0, k * math.pi / 4), Color3.fromRGB(255, 225, 60), M.Neon)
		end
	end,
	cacto = function(pai, cf, s, cor)
		bloco(pai, "Cacto", Vector3.new(3.4, 13, 3.4) * s, cf * CFrame.new(0, 6.5 * s, 0), cor, 2)
		for _, l in { -1, 1 } do
			parte(pai, "Braco", Vector3.new(3, 2, 2) * s, cf * CFrame.new(l * 3 * s, (5 + l) * s, 0), cor, LISO)
			bloco(pai, "Braco", Vector3.new(2, 5, 2) * s, cf * CFrame.new(l * 4.6 * s, (6.6 + l) * s, 0), cor, 1)
			for k = 0, 2 do
				parte(pai, "Risco", Vector3.new(0.3, 2, 3.6) * s, cf * CFrame.new(l * 0.9 * s, (3 + k * 3.8) * s, 0), cor:Lerp(PRETO, 0.25), LISO)
			end
		end
		parte(pai, "Flor", Vector3.new(2.2, 1.3, 2.2) * s, cf * CFrame.new(0, 13.8 * s, 0), Color3.fromRGB(255, 80, 170), LISO)
	end,
	palmeira = function(pai, cf, s, cor)
		for k = 0, 4 do
			parte(pai, "Tronco", Vector3.new(2.2 - k * 0.15, 3.3, 2.2 - k * 0.15) * s, cf * CFrame.new(k * k * 0.22 * s, (1.6 + k * 3.2) * s, 0) * CFrame.Angles(0, 0, -k * 0.08), if k % 2 == 0 then Color3.fromRGB(190, 125, 65) else Color3.fromRGB(150, 92, 48), LISO)
		end
		for k = 0, 5 do
			local folha = cf * CFrame.new(3.6 * s, 16.4 * s, 0) * CFrame.Angles(0, k * math.pi / 3, 0)
			parte(pai, "Folha", Vector3.new(2.6, 0.7, 5) * s, folha * CFrame.Angles(0.12, 0, 0) * CFrame.new(0, 0, -2.6 * s), cor, LISO)
			parte(pai, "Folha", Vector3.new(2, 0.7, 4.4) * s, folha * CFrame.new(0, -0.9 * s, -6.4 * s) * CFrame.Angles(-0.55, 0, 0), cor:Lerp(BRANCO, 0.15), LISO)
		end
		for k = 0, 2 do
			parte(pai, "Coco", Vector3.one * 1.5 * s, cf * CFrame.new((3.6 + math.cos(k * 2.1) * 1.4) * s, 15 * s, math.sin(k * 2.1) * 1.4 * s), Color3.fromRGB(120, 70, 40), LISO)
		end
	end,
	doce = function(pai, cf, s, cor)
		if s > 1.6 then -- pirulito
			parte(pai, "Palito", Vector3.new(1, 12, 1) * s, cf * CFrame.new(0, 6 * s, 0), BRANCO, LISO)
			for k = 0, 3 do
				local t = (8.5 - k * 2.2) * s
				parte(pai, "Pirulito", Vector3.new((1.4 + k * 0.12) * s, t, t), cf * CFrame.new(0, 14 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), if k % 2 == 0 then LUZES[math.floor(s * 50) % 5 + 1] else BRANCO, LISO, Enum.PartType.Cylinder)
			end
		else -- bolo em camadas
			bloco(pai, "Forminha", Vector3.new(6, 4, 6) * s, cf * CFrame.new(0, 2 * s, 0), Color3.fromRGB(80, 200, 255))
			bloco(pai, "Creme", Vector3.new(7, 2.4, 7) * s, cf * CFrame.new(0, 5.2 * s, 0), Color3.fromRGB(255, 240, 250), 3)
			bloco(pai, "Creme", Vector3.new(4.6, 2.2, 4.6) * s, cf * CFrame.new(0, 7.5 * s, 0), cor, 2)
			parte(pai, "Cereja", Vector3.one * 1.9 * s, cf * CFrame.new(0, 9.6 * s, 0), Color3.fromRGB(235, 25, 55), LISO)
		end
	end,
	cristal = function(pai, cf, s, cor)
		for k = 0, 3 do
			local a = k * 1.7
			local h = (12 - k * 2) * s
			local c = if k % 2 == 0 then cor else Color3.fromRGB(150, 110, 255)
			parte(pai, "Cristal", Vector3.new(2.4 * s, h, 2.4 * s), cf * CFrame.new(math.cos(a) * k * 1.2 * s, h * 0.4, math.sin(a) * k * 1.2 * s) * CFrame.Angles(math.sin(a) * 0.14 * k, a, -math.cos(a) * 0.14 * k), c, LISO).Reflectance = 0.15
		end
		bloco(pai, "Neve", Vector3.new(8, 1.4, 8) * s, cf * CFrame.new(0, 0.6 * s, 0), BRANCO, 3)
	end,
	lava = function(pai, cf, s, cor)
		parte(pai, "Poca", Vector3.new(13 * s, 0.7, 13 * s), cf * CFrame.new(0, 0.3, 0), cor, M.Neon)
		for k = 0, 2 do
			local a = k * 2.2
			local h = (6 + k * 3) * s
			local r = cf * CFrame.new(math.cos(a) * 7.5 * s, h / 2, math.sin(a) * 7.5 * s) * CFrame.Angles(0, a, 0)
			bloco(pai, "Rocha", Vector3.new(4.5 * s, h, 4.5 * s), r, Color3.fromRGB(62, 34, 48), 2)
			parte(pai, "Brasa", Vector3.new(4.7 * s, 0.7 * s, 4.7 * s), r, cor, M.Neon)
		end
	end,
	obelisco = function(pai, cf, s, cor)
		bloco(pai, "Base", Vector3.new(6, 2, 6) * s, cf * CFrame.new(0, s, 0), Color3.fromRGB(70, 40, 140), 3)
		parte(pai, "Obelisco", Vector3.new(3, 13, 3) * s, cf * CFrame.new(0, 8 * s, 0), Color3.fromRGB(52, 30, 105), LISO)
		for k = 0, 2 do
			parte(pai, "Runa", Vector3.new(3.3, 0.8, 3.3) * s, cf * CFrame.new(0, (5 + k * 3.4) * s, 0), if k % 2 == 0 then cor else Color3.fromRGB(60, 235, 255), M.Neon)
		end
		parte(pai, "Orbe", Vector3.one * 3 * s, cf * CFrame.new(0, 18.5 * s, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), cor, M.Neon)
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
	t.TextScaled = true
	t.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
	local contorno = Instance.new("UIStroke")
	contorno.Thickness = 3
	contorno.Parent = t
	t.Parent = g
end

local function parede(pai: Instance, tamanho: Vector3, pos: Vector3)
	local p = parte(pai, "Limite", tamanho, CFrame.new(pos), Color3.new(), M.SmoothPlastic)
	p.Transparency = 1
	p.CanCollide = true
end

-- grupo que se mexe na tela de cada jogador (veja cliente/Vida): tipo = flutua, deriva, gira, roda ou balanca
local function vivo(pai: Instance, tipo: string, pivo: CFrame, forca: number): Model
	local g = Instance.new("Model")
	g.Name = "Vivo"
	g:SetAttribute("Vida", tipo)
	g:SetAttribute("Pivo", pivo)
	g:SetAttribute("Forca", forca)
	g.Parent = pai
	return g
end
-- partículas saindo de uma peça invisível
local function soltar(pai: Instance, tam: Vector3, cf: CFrame, props: any)
	local p = parte(pai, "Emissor", tam, cf, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	p.Transparency = 1
	p.CastShadow = false
	local e: any = Instance.new("ParticleEmitter")
	for k, v in props do
		e[k] = v
	end
	e.Parent = p
end
local SUMIR = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.25), NumberSequenceKeypoint.new(1, 1) })
local FUMACA, ESTRELA = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"

---------------------------------------------------------------- MONUMENTOS: um gigante no fim de cada bioma
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local OURO = Color3.fromRGB(255, 205, 50)
local BOLA, CIL = Enum.PartType.Ball, Enum.PartType.Cylinder

-- torre de castelo com janelas acesas e telhado em degraus
local function torre(pai: Instance, cf: CFrame, l: number, h: number, cor: Color3, teto: Color3, janela: Color3)
	parte(pai, "Torre", Vector3.new(l, h, l), cf * CFrame.new(0, h / 2, 0), cor, LISO)
	bloco(pai, "Topo", Vector3.new(l * 1.25, l * 0.25, l * 1.25), cf * CFrame.new(0, h, 0), cor:Lerp(BRANCO, 0.3), 3)
	for k = 0, 3 do
		local f = 1.1 - k * 0.27
		parte(pai, "Telhado", Vector3.new(l * f, l * 0.36, l * f), cf * CFrame.new(0, h + l * (0.3 + k * 0.36), 0), teto:Lerp(BRANCO, k * 0.09), LISO)
	end
	parte(pai, "Ponta", Vector3.one * l * 0.22, cf * CFrame.new(0, h + l * 1.75, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), OURO, M.Neon)
	for k = 1, 2 do
		parte(pai, "Janela", Vector3.new(l * 0.28, l * 0.42, 0.3), cf * CFrame.new(0, h * (0.2 + k * 0.27), l / 2), janela, M.Neon)
	end
end
local function castelo(pai: Instance, cf: CFrame, s: number, cor: Color3, teto: Color3, janela: Color3)
	bloco(pai, "Muralha", Vector3.new(50, 16, 14) * s, cf * CFrame.new(0, 8 * s, 0), cor, nil)
	for k = -4, 4 do
		parte(pai, "Ameia", Vector3.new(3, 3, 3) * s, cf * CFrame.new(k * 5.6 * s, 17.5 * s, 6 * s), cor:Lerp(BRANCO, 0.25), LISO)
	end
	parte(pai, "Portao", Vector3.new(9, 11, 1) * s, cf * CFrame.new(0, 5.5 * s, 7 * s), teto:Lerp(PRETO, 0.45), LISO)
	parte(pai, "Portao", Vector3.new(7, 9, 1.2) * s, cf * CFrame.new(0, 4.5 * s, 7 * s), janela, M.Neon)
	for _, l in { -1, 1 } do
		torre(pai, cf * CFrame.new(l * 26 * s, 0, 2 * s), 10 * s, 28 * s, cor, teto, janela)
		torre(pai, cf * CFrame.new(l * 11 * s, 0, -6 * s), 8 * s, 38 * s, cor:Lerp(BRANCO, 0.12), teto, janela)
	end
	torre(pai, cf * CFrame.new(0, 0, -10 * s), 13 * s, 50 * s, cor, teto, janela)
end

local monumentos: { (Instance, CFrame, number) -> () } = {
	function(pai, cf, s) -- moinho, casinhas e arco-íris
		for k = 0, 4 do
			local l = (15 - k * 1.8) * s
			bloco(pai, "Moinho", Vector3.new(l, 7 * s, l), cf * CFrame.new(-20 * s, (3.5 + k * 7) * s, 0), if k % 2 == 0 then rgb(255, 250, 235) else rgb(255, 225, 190), nil)
		end
		for k = 0, 2 do
			parte(pai, "Telhado", Vector3.new(11 - k * 3, 3, 11 - k * 3) * s, cf * CFrame.new(-20 * s, (36.5 + k * 3) * s, 0), rgb(235, 60, 70), LISO)
		end
		local eixo = cf * CFrame.new(-20 * s, 31 * s, 6.5 * s)
		local helice = vivo(pai, "gira", eixo, 0.6)
		parte(helice, "Eixo", Vector3.new(3, 3, 3) * s, eixo, OURO, LISO)
		for k = 0, 3 do
			local pa = eixo * CFrame.Angles(0, 0, k * math.pi / 2 + 0.4) * CFrame.new(0, 11 * s, 1.4 * s)
			parte(helice, "Pa", Vector3.new(1, 20, 0.8) * s, pa, rgb(140, 85, 50), LISO)
			parte(helice, "Pa", Vector3.new(4, 15, 0.5) * s, pa * CFrame.new(2 * s, 1.5 * s, 0), BRANCO, LISO)
		end
		for k, cor in { rgb(255, 215, 90), rgb(120, 200, 255), rgb(255, 150, 190) } do
			local casa = cf * CFrame.new((-2 + k * 13) * s, 0, (k % 2) * 5 * s)
			parte(pai, "Casa", Vector3.new(9, 8, 8) * s, casa * CFrame.new(0, 4 * s, 0), cor, LISO)
			for q = 0, 2 do
				parte(pai, "Telhado", Vector3.new(11 - q * 3.4, 2, 10) * s, casa * CFrame.new(0, (9 + q * 2) * s, 0), rgb(215, 70, 65), LISO)
			end
			parte(pai, "Porta", Vector3.new(2.4, 4.6, 0.6) * s, casa * CFrame.new(0, 2.3 * s, 4 * s), rgb(120, 70, 40), LISO)
			for _, l in { -1, 1 } do
				parte(pai, "Janela", Vector3.new(1.8, 1.8, 0.6) * s, casa * CFrame.new(l * 2.9 * s, 5 * s, 4 * s), rgb(255, 245, 160), M.Neon)
			end
		end
		for q, cor in { rgb(255, 70, 80), rgb(255, 165, 50), rgb(255, 235, 70), rgb(80, 220, 100), rgb(70, 160, 255), rgb(175, 90, 255) } do
			for k = 0, 14 do
				local a = (k + 0.5) / 15 * math.pi
				local r = (66 - q * 3) * s
				local p = parte(pai, "ArcoIris", Vector3.new(3, r * 0.225, 2), cf * CFrame.new(math.cos(a) * r, math.sin(a) * r, -22 * s) * CFrame.Angles(0, 0, a), cor, M.Neon)
				p.Size = Vector3.new(3 * s, r * 0.225, 2 * s)
				p.Transparency = 0.35
				p.CastShadow = false
			end
		end
	end,
	function(pai, cf, s) -- árvore-mãe com casinhas e pontes
		for k = 0, 6 do
			local l = (17 - k * 1.3) * s
			parte(pai, "Tronco", Vector3.new(l, 8 * s, l), cf * CFrame.new(0, (4 + k * 8) * s, 0) * CFrame.Angles(0, k * 0.22, 0), rgb(135, 80, 45):Lerp(rgb(105, 60, 35), k % 2), LISO)
		end
		for k = 0, 5 do
			local a = k * math.pi / 3
			parte(pai, "Raiz", Vector3.new(5, 5, 20) * s, cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 2 * s, -12 * s) * CFrame.Angles(-0.25, 0, 0), rgb(120, 70, 40), LISO)
			bloco(pai, "Copa", Vector3.new(30, 13, 30) * s, cf * CFrame.Angles(0, a, 0) * CFrame.new(0, (54 + k % 2 * 7) * s, -20 * s), rgb(45, 175, 75):Lerp(rgb(100, 215, 70), k % 3 * 0.35), 3)
			varal(pai, (cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 48 * s, -33 * s)).Position, (cf * CFrame.Angles(0, a + math.pi / 3, 0) * CFrame.new(0, 48 * s, -33 * s)).Position, 6, 2 * s)
		end
		bloco(pai, "Copa", Vector3.new(36, 14, 36) * s, cf * CFrame.new(0, 69 * s, 0), rgb(95, 215, 75), 4)
		bloco(pai, "Copa", Vector3.new(20, 9, 20) * s, cf * CFrame.new(0, 80 * s, 0), rgb(140, 235, 90), 3)
		for k = 0, 2 do -- casas na árvore
			local casa = cf * CFrame.Angles(0, -0.9 + k * 0.9, 0) * CFrame.new(0, (17 + k % 2 * 13) * s, 12 * s)
			parte(pai, "Plataforma", Vector3.new(13, 1.2, 10) * s, casa, rgb(190, 130, 75), LISO)
			parte(pai, "Casa", Vector3.new(8, 7, 6) * s, casa * CFrame.new(0, 4 * s, -1 * s), rgb(235, 180, 110), LISO)
			parte(pai, "Janela", Vector3.new(3, 3, 0.6) * s, casa * CFrame.new(0, 4.2 * s, 2 * s), rgb(255, 235, 120), M.Neon)
			for q = 0, 1 do
				parte(pai, "Telhado", Vector3.new(10 - q * 4, 2, 8) * s, casa * CFrame.new(0, (8.4 + q * 2) * s, -1 * s), rgb(230, 80, 70), LISO)
			end
		end
	end,
	function(pai, cf, s) -- farol, castelo de areia e barcos
		for k = 0, 6 do
			local l = (14 - k * 1.1) * s
			parte(pai, "Farol", Vector3.new(7 * s, l, l), cf * CFrame.new(-26 * s, (3.5 + k * 7) * s, 0) * DEITADO, if k % 2 == 0 then rgb(235, 50, 60) else BRANCO, LISO, CIL)
		end
		parte(pai, "Varanda", Vector3.new(1.6 * s, 12 * s, 12 * s), cf * CFrame.new(-26 * s, 50 * s, 0) * DEITADO, rgb(50, 60, 90), LISO, CIL)
		parte(pai, "Luz", Vector3.new(6 * s, 6 * s, 6 * s), cf * CFrame.new(-26 * s, 54 * s, 0) * DEITADO, rgb(255, 245, 150), M.Neon, CIL)
		for k = 0, 2 do
			parte(pai, "Teto", Vector3.new(2 * s, (9 - k * 3) * s, (9 - k * 3) * s), cf * CFrame.new(-26 * s, (58 + k * 2) * s, 0) * DEITADO, rgb(235, 50, 60), LISO, CIL)
		end
		local lampiao = vivo(pai, "roda", cf * CFrame.new(-26 * s, 54 * s, 0), 0.5)
		for _, l in { -1, 1 } do -- fachos do farol
			local f = parte(lampiao, "Facho", Vector3.new(60, 3.5, 3.5) * s, cf * CFrame.new(-26 * s, 54 * s, 0) * CFrame.Angles(0, 0.5, 0) * CFrame.new(l * 32 * s, 0, 0), rgb(255, 245, 170), M.Neon)
			f.Transparency = 0.75
			f.CastShadow = false
		end
		castelo(pai, cf * CFrame.new(18 * s, 0, 0), s * 0.55, rgb(255, 215, 130), rgb(255, 120, 90), rgb(90, 225, 255))
		for k = 0, 2 do
			local b = cf * CFrame.new((-60 + k * 60) * s, -5, (-34 - k % 2 * 12) * s) * CFrame.Angles(0, k * 0.5, 0)
			local barco = vivo(pai, "flutua", b, 0.9)
			parte(barco, "Barco", Vector3.new(16, 4, 6) * s, b * CFrame.new(0, 1.5 * s, 0), ({ rgb(255, 90, 90), rgb(60, 150, 255), rgb(255, 200, 60) })[k + 1], LISO)
			parte(barco, "Mastro", Vector3.new(0.8, 20, 0.8) * s, b * CFrame.new(0, 12 * s, 0), rgb(130, 80, 45), LISO)
			for q = 0, 3 do
				parte(barco, "Vela", Vector3.new(11 - q * 2.6, 3.6, 0.5) * s, b * CFrame.new((6 - q * 1.3) * s, (7 + q * 3.6) * s, 0), BRANCO, LISO)
			end
		end
	end,
	function(pai, cf, s) -- pirâmides com topo de ouro e templo
		for p, q in { { 0, 0, 1 }, { -44, 12, 0.6 }, { 42, 8, 0.7 } } do
			local t = q[3] * s
			for k = 0, 8 do
				local l = (56 - k * 6.2) * t
				parte(pai, "Piramide", Vector3.new(l, 5.4 * t, l), cf * CFrame.new(q[1] * s, (2.7 + k * 5.4) * t, q[2] * s), if k == 8 then OURO else rgb(255, 205, 110):Lerp(rgb(235, 165, 75), k % 2), if k == 8 then M.Neon else LISO)
			end
			parte(vivo(pai, "roda", cf * CFrame.new(q[1] * s, 56 * t, q[2] * s), 0.8), "Olho", Vector3.new(5, 5, 5) * t, cf * CFrame.new(q[1] * s, 56 * t, q[2] * s) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), rgb(90, 230, 255), M.Neon)
			parte(pai, "Entrada", Vector3.new(9, 11, 2) * t, cf * CFrame.new(q[1] * s, 5.5 * t, q[2] * s + 28 * t), rgb(70, 40, 40), LISO)
		end
		for k = -3, 3 do
			if k ~= 0 then -- alameda de obeliscos
				local o = cf * CFrame.new(k * 9 * s, 0, 36 * s)
				parte(pai, "Obelisco", Vector3.new(3, 18, 3) * s, o * CFrame.new(0, 9 * s, 0), rgb(255, 225, 150), LISO)
				parte(pai, "Faixa", Vector3.new(3.3, 1.2, 3.3) * s, o * CFrame.new(0, 13 * s, 0), rgb(50, 170, 230), LISO)
				parte(pai, "Ponta", Vector3.new(2, 2, 2) * s, o * CFrame.new(0, 19 * s, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), OURO, M.Neon)
			end
		end
	end,
	function(pai, cf, s) -- castelo de gelo e bonecos de neve
		castelo(pai, cf, s, rgb(170, 220, 255), rgb(70, 130, 245), rgb(215, 250, 255))
		for k = 0, 7 do
			local a = k * 0.785
			parte(pai, "Cristal", Vector3.new(5, 26 + k % 3 * 9, 5) * s, cf * CFrame.new(math.cos(a) * 40 * s, 9 * s, math.sin(a) * 16 * s) * CFrame.Angles(math.sin(a) * 0.3, a, -math.cos(a) * 0.3), if k % 2 == 0 then rgb(120, 215, 255) else rgb(165, 140, 255), LISO).Reflectance = 0.15
		end
		for _, l in { -1, 1 } do
			local b = cf * CFrame.new(l * 17 * s, 0, 24 * s)
			for k = 0, 2 do
				local d = (9 - k * 2.3) * s
				parte(pai, "Neve", Vector3.one * d, b * CFrame.new(0, (4 + k * 5.6) * s, 0), BRANCO, LISO, BOLA)
			end
			parte(pai, "Cartola", Vector3.new(5, 4, 5) * s, b * CFrame.new(0, 20 * s, 0), rgb(40, 40, 70), LISO)
			parte(pai, "Cachecol", Vector3.new(6, 1.4, 6) * s, b * CFrame.new(0, 12.4 * s, 0), rgb(240, 50, 70), LISO)
			parte(pai, "Nariz", Vector3.new(0.9, 0.9, 3) * s, b * CFrame.new(0, 15.4 * s, 3 * s), rgb(255, 140, 30), LISO)
			for _, q in { -1, 1 } do
				parte(pai, "Olho", Vector3.one * 0.8 * s, b * CFrame.new(q * 1 * s, 16.4 * s, 2 * s), PRETO, LISO)
			end
		end
	end,
	function(pai, cf, s) -- castelo de doces com sorvetes gigantes
		castelo(pai, cf, s, rgb(255, 195, 225), rgb(190, 90, 255), rgb(255, 245, 140))
		for _, l in { -1, 1 } do
			local c = cf * CFrame.new(l * 46 * s, 0, 8 * s)
			for k = 0, 4 do
				parte(pai, "Casquinha", Vector3.new(4 * s, (5 + k * 2.6) * s, (5 + k * 2.6) * s), c * CFrame.new(0, (2 + k * 4) * s, 0) * DEITADO, rgb(235, 170, 90):Lerp(rgb(205, 135, 65), k % 2), LISO, CIL)
			end
			for k, cor in { rgb(255, 120, 180), rgb(150, 240, 210), rgb(255, 240, 190) } do
				parte(pai, "Sorvete", Vector3.one * (19 - k * 3) * s, c * CFrame.new(0, (18 + k * 8) * s, 0), cor, LISO, BOLA)
			end
			parte(pai, "Cereja", Vector3.one * 5 * s, c * CFrame.new(0, 53 * s, 0), rgb(235, 25, 55), LISO, BOLA)
		end
		for k = 0, 9 do -- balas coloridas na muralha
			parte(pai, "Bala", Vector3.one * 3.4 * s, cf * CFrame.new((k - 4.5) * 5 * s, 13 * s, 7.4 * s), LUZES[k % #LUZES + 1], LISO, BOLA)
		end
	end,
	function(pai, cf, s) -- vulcão em erupção
		for k = 0, 9 do
			local l = (92 - k * 7.6) * s
			parte(pai, "Vulcao", Vector3.new(l, 6.4 * s, l), cf * CFrame.new(0, (3.2 + k * 6.4) * s, -12 * s) * CFrame.Angles(0, k * 0.17, 0), rgb(82, 40, 52):Lerp(rgb(125, 55, 50), k / 9), LISO)
		end
		parte(pai, "Cratera", Vector3.new(19, 3, 19) * s, cf * CFrame.new(0, 64.5 * s, -12 * s), rgb(255, 190, 50), M.Neon)
		for q = 0, 4 do -- rios de lava descendo
			local a = -1.1 + q * 0.55
			for k = 0, 9 do
				local r = (46.5 - k * 3.8) * s
				parte(pai, "Lava", Vector3.new((6.5 - k * 0.3) * s, 7 * s, 3 * s), cf * CFrame.new(0, (3.4 + k * 6.4) * s, -12 * s) * CFrame.Angles(0, a + math.sin(k * 0.9 + q) * 0.07, 0) * CFrame.new(0, 0, r), rgb(255, 80, 15):Lerp(rgb(255, 185, 45), k / 9), M.Neon).CastShadow = false
			end
		end
		local topo = cf * CFrame.new(0, 66 * s, -12 * s)
		soltar(pai, Vector3.new(15, 1, 15) * s, topo, { Texture = "rbxasset://textures/particles/fire_main.dds", Color = ColorSequence.new(rgb(255, 225, 90), rgb(255, 60, 15)), Size = NumberSequence.new(9 * s, 0), Transparency = SUMIR, Lifetime = NumberRange.new(1, 2.2), Rate = 26, Speed = NumberRange.new(14 * s, 26 * s), SpreadAngle = Vector2.new(14, 14), LightEmission = 1, LightInfluence = 0 })
		soltar(pai, Vector3.new(12, 1, 12) * s, topo, { Texture = FUMACA, Color = ColorSequence.new(rgb(120, 60, 60), rgb(60, 45, 60)), Size = NumberSequence.new(12 * s, 34 * s), Transparency = SUMIR, Lifetime = NumberRange.new(5, 8), Rate = 6, Speed = NumberRange.new(12 * s, 18 * s), SpreadAngle = Vector2.new(10, 10), LightInfluence = 0.4 })
		local pedras = vivo(pai, "flutua", topo, 3 * s)
		for k = 0, 11 do -- pedras voando e fumaça
			local a = k * 2.4
			parte(pedras, "Pedra", Vector3.one * (2.5 + k % 3 * 1.6) * s, cf * CFrame.new(math.cos(a) * (8 + k * 2.4) * s, (76 + k % 5 * 7) * s, (math.sin(a) * (8 + k * 2) - 12) * s) * CFrame.Angles(a, a, 0), if k % 2 == 0 then rgb(255, 120, 30) else rgb(70, 35, 45), if k % 2 == 0 then M.Neon else LISO)
			parte(pedras, "Fumaca", Vector3.new(26, 11, 22) * (0.7 + k * 0.05) * s, cf * CFrame.new((math.cos(a * 1.3) * 9 + k * 3) * s, (88 + k * 5) * s, (math.sin(a) * 8 - 12) * s) * CFrame.Angles(0, a, 0), rgb(75, 50, 62):Lerp(rgb(150, 90, 85), k % 3 * 0.3), LISO).CastShadow = false
		end
	end,
	function(pai, cf, s) -- foguete e planetas gigantes no céu
		soltar(pai, Vector3.new(10, 1, 10) * s, cf * CFrame.new(0, 4 * s, 0) * CFrame.Angles(math.pi, 0, 0), { Texture = FUMACA, Color = ColorSequence.new(rgb(255, 200, 120), rgb(170, 140, 255)), Size = NumberSequence.new(6 * s, 17 * s), Transparency = SUMIR, Lifetime = NumberRange.new(1.5, 3), Rate = 14, Speed = NumberRange.new(6 * s, 12 * s), SpreadAngle = Vector2.new(65, 65), LightEmission = 0.5, LightInfluence = 0 })
		for k = 0, 5 do
			parte(pai, "Foguete", Vector3.new(9 * s, 15 * s, 15 * s), cf * CFrame.new(0, (13 + k * 9) * s, 0) * DEITADO, if k % 3 == 2 then rgb(255, 70, 90) else rgb(240, 242, 255), LISO, CIL)
		end
		for k = 0, 4 do
			local l = (13 - k * 2.6) * s
			parte(pai, "Bico", Vector3.new(4 * s, l, l), cf * CFrame.new(0, (64.5 + k * 4) * s, 0) * DEITADO, rgb(255, 70, 90), LISO, CIL)
		end
		for k = 0, 1 do
			parte(pai, "Moldura", Vector3.new(1 * s, 8 * s, 8 * s), cf * CFrame.new(0, (34 + k * 15) * s, 7.4 * s) * CFrame.Angles(0, math.pi / 2, 0), OURO, LISO, CIL)
			parte(pai, "Janela", Vector3.new(1.4 * s, 6 * s, 6 * s), cf * CFrame.new(0, (34 + k * 15) * s, 7.4 * s) * CFrame.Angles(0, math.pi / 2, 0), rgb(90, 230, 255), M.Neon, CIL)
		end
		for k = 0, 3 do
			local a = cf * CFrame.Angles(0, k * math.pi / 2 + math.pi / 4, 0)
			parte(pai, "Asa", Vector3.new(2, 20, 9) * s, a * CFrame.new(0, 13 * s, -11 * s) * CFrame.Angles(0.25, 0, 0), rgb(255, 70, 90), LISO)
			parte(pai, "Fogo", Vector3.new(4, 8, 4) * s, a * CFrame.new(0, 5 * s, -3.4 * s), if k % 2 == 0 then rgb(255, 150, 40) else rgb(255, 225, 80), M.Neon)
		end
		for k, q in { { -190, 190, -60, 105, rgb(255, 150, 80), rgb(255, 225, 150) }, { 170, 260, -140, 140, rgb(90, 160, 255), rgb(190, 235, 255) }, { 60, 340, -200, 70, rgb(255, 100, 190), rgb(255, 200, 240) } } do
			local p = cf * CFrame.new(q[1] * s / 2.4, q[2] * s / 2.4, q[3])
			local astro = vivo(pai, "flutua", p, 5)
			parte(astro, "Planeta", Vector3.one * q[4], p, q[5], LISO, BOLA)
			for r = 0, 2 do
				parte(astro, "Anel", Vector3.new(1 + r, q[4] * (2.1 - r * 0.25), q[4] * (2.1 - r * 0.25)), p * CFrame.Angles(0.35, 0, 1.25 + k * 0.4), q[6]:Lerp(q[5], r * 0.35), M.Neon, CIL).CastShadow = false
			end
		end
	end,
}

-- balão de ar quente
local function balao(pai: Instance, cf: CFrame, s: number, k: number)
	pai = vivo(pai, "flutua", cf, 4 * s)
	parte(pai, "Balao", Vector3.one * 16 * s, cf, LUZES[k % #LUZES + 1], LISO, BOLA)
	for q = 0, 1 do
		parte(pai, "Faixa", Vector3.new((2.4 + q * 5) * s, (16.2 - q * 1.4) * s, (16.2 - q * 1.4) * s), cf * CFrame.Angles(0, q * math.pi / 2, 0), if q == 0 then BRANCO else LUZES[(k + 2) % #LUZES + 1], LISO, CIL)
	end
	parte(pai, "Cesto", Vector3.new(5, 4, 5) * s, cf * CFrame.new(0, -14 * s, 0), rgb(165, 105, 55), LISO)
	for a = 0, 3 do
		parte(pai, "Corda", Vector3.new(0.3, 6, 0.3) * s, cf * CFrame.new((a % 2 * 2 - 1) * 2.2 * s, -9.5 * s, (math.floor(a / 2) * 2 - 1) * 2.2 * s), rgb(120, 80, 50), LISO)
	end
end

-- ilha flutuante com um enfeite do bioma em cima e uma cascata
local function ilha(pai: Instance, cf: CFrame, s: number, info: any, agua: Color3)
	bloco(pai, "Ilha", Vector3.new(26, 4, 22) * s, cf, info.chao, 4)
	for k = 0, 3 do
		parte(pai, "Rocha", Vector3.new(23 - k * 5.4, 5, 19 - k * 4.6) * s, cf * CFrame.new(k % 2 * 1.2 * s, (-4.2 - k * 4.8) * s, 0) * CFrame.Angles(0, k * 0.2, 0), rgb(135, 100, 90):Lerp(info.chao, 0.12 + k * 0.03):Lerp(PRETO, k * 0.09), LISO)
	end
	enfeites[info.enfeite](pai, cf * CFrame.new(-5 * s, 2 * s, 0), s * 0.95, info.enfeiteCor)
	enfeites[info.enfeite](pai, cf * CFrame.new(7 * s, 2 * s, 4 * s), s * 0.55, info.enfeiteCor)
	local cascata = parte(pai, "Cascata", Vector3.new(4, 34, 0.8) * s, cf * CFrame.new(4 * s, -15 * s, 11.2 * s), agua:Lerp(BRANCO, 0.45), M.Neon)
	cascata.Transparency = 0.35
	cascata.CastShadow = false
	soltar(pai, Vector3.new(5, 1, 2) * s, cf * CFrame.new(4 * s, -31 * s, 11.2 * s), { Texture = FUMACA, Color = ColorSequence.new(agua:Lerp(BRANCO, 0.7)), Size = NumberSequence.new(4 * s, 9 * s), Transparency = SUMIR, Lifetime = NumberRange.new(1, 2), Rate = 7, Speed = NumberRange.new(1, 4), SpreadAngle = Vector2.new(70, 70), LightEmission = 0.4, LightInfluence = 0.2 })
end

-- academia da pista: tablado aceso, estante de halteres e banco
local function academia(pai: Instance, cf: CFrame, cor: Color3)
	local escuro = Color3.fromRGB(45, 38, 85)
	local t = Config.ACADEMIA_TAM
	parte(pai, "Tablado", Vector3.new(t.X, 0.4, t.Z), cf * CFrame.new(0, 0.2, 0), escuro, LISO)
	-- borda acesa: mostra até onde dá para treinar
	parte(pai, "Borda", Vector3.new(t.X - 1, 0.1, t.Z - 1), cf * CFrame.new(0, 0.43, 0), cor:Lerp(BRANCO, 0.2), M.Neon)
	parte(pai, "Tapete", Vector3.new(t.X - 2, 0.16, t.Z - 2), cf * CFrame.new(0, 0.44, 0), cor:Lerp(escuro, 0.25), LISO)
	for a = 0, 3 do -- quadriculado
		for c = 0, 1 do
			if (a + c) % 2 == 0 then
				parte(pai, "Tapete", Vector3.new(7.9, 0.16, 9.9), cf * CFrame.new((a - 1.5) * 8, 0.46, (c - 0.5) * 10), cor:Lerp(escuro, 0.45), LISO)
			end
		end
	end
	for _, l in { -1, 1 } do
		parte(pai, "Poste", Vector3.new(1.3, 17, 1.3), cf * CFrame.new(l * 16, 8.5, 9.8), BRANCO, LISO)
		parte(pai, "Poste", Vector3.new(1.4, 3, 1.4), cf * CFrame.new(l * 16, 5, 9.8), cor, LISO)
		parte(pai, "Poste", Vector3.new(1.4, 3, 1.4), cf * CFrame.new(l * 16, 12, 9.8), cor, LISO)
		lampada(pai, 1.9, cf * CFrame.new(l * 16, 18, 9.8), 1 + l)
	end
	varal(pai, (cf * CFrame.new(-16, 17, 9.8)).Position, (cf * CFrame.new(16, 17, 9.8)).Position, 8, 1.1)
	for andar = 0, 1 do
		local y, z = 2.2 + andar * 3.6, 7.6 + andar * 1.6
		local prateleira = parte(pai, "Estante", Vector3.new(22, 0.6, 2.6), cf * CFrame.new(0, y, z), Color3.fromRGB(255, 140, 30), LISO)
		prateleira.CanCollide = true
		for _, l in { -1, 1 } do
			parte(pai, "Pe", Vector3.new(0.8, y, 0.8), cf * CFrame.new(l * 10, y / 2, z), escuro, LISO)
		end
		for k = 0, 4 do -- halteres leves, só de enfeite: os de verdade ficam na mão e na vitrine
			local info = Config.halteres[andar * 5 + k * 6 % 5 + k + 6]
			local h = cf * CFrame.new((k - 2) * 4.2, y + 1.25, z) * CFrame.Angles(0, 0.4, 0)
			parte(pai, "Peso", Vector3.new(2, 0.4, 0.4), h, rgb(225, 230, 245), M.Metal, CIL)
			for _, l in { -1, 1 } do
				parte(pai, "Peso", Vector3.new(0.7, 1.9, 1.9), h * CFrame.new(l * 1.05, 0, 0), info.aura, LISO, CIL)
			end
		end
	end
	parte(pai, "Banco", Vector3.new(2.6, 0.7, 7), cf * CFrame.new(-12, 2, -4), Color3.fromRGB(255, 60, 110), LISO)
	for _, l in { -1, 1 } do
		parte(pai, "Pe", Vector3.new(2, 1.8, 0.7), cf * CFrame.new(-12, 0.9, -4 + l * 2.4), escuro, LISO)
	end
	placa(pai, "ACADEMIA", cf * CFrame.new(0, 21, 9.8), cor:Lerp(BRANCO, 0.3), 110)
	local convite = parte(pai, "Convite", Vector3.new(24, 6, 4), cf * CFrame.new(0, 4, 6), cor, LISO)
	convite.Transparency = 1
	local botao = Instance.new("ProximityPrompt")
	botao.Name = "VerHalteres"
	botao.ActionText = "Ver halteres"
	botao.ObjectText = "Academia"
	botao.MaxActivationDistance = 12
	botao.RequiresLineOfSight = false
	botao.Parent = convite
end

-- número feito de blocos (1 a 6), para marcar cada pista no chão
local NUMEROS = { "010110010010111", "111001111100111", "111001111001111", "101101111001001", "111100111001111", "111100111101111" }
local function numero(pai: Instance, cf: CFrame, n: number, t: number, cor: Color3)
	for q = 0, 14 do
		if NUMEROS[n]:sub(q + 1, q + 1) == "1" then
			parte(pai, "Numero", Vector3.new(t, 0.12, t), cf * CFrame.new((q % 3 - 1) * t, 0, (q // 3 - 2) * t), cor, M.Neon).CastShadow = false
		end
	end
end

-- a pista de um jogador: saída, caminho, 3 buracos, laguinhos, cerca e academia
local function pista(m: Instance, i: number, v: number)
	local info = Config.biomas[i]
	local longe = info.longe
	local tee = Config.tee(i, v)
	local cor = Config.coresPistas[v]
	local agua = Config.mares[i]
	local lava = i == 7
	local meia = Config.LARGURA_PISTA / 2
	-- cerquinha colorida entre as pistas
	local lados = if v == Config.VAGAS then { -1, 1 } else { -1 }
	for _, l in lados do
		for k = 0, 8 do
			local z = 44 - k * (longe * 1.1 + 44) / 8
			local e = CFrame.new(tee + Vector3.new(l * meia, 0, z))
			parte(m, "Cerca", Vector3.new(1.8, 4.6, 1.8), e * CFrame.new(0, 2.3, 0), if k % 2 == 0 then cor else BRANCO, LISO)
			lampada(m, 1.5, e * CFrame.new(0, 5.5, 0), k + v)
			if k < 8 then
				local passo = (longe * 1.1 + 44) / 8
				for q = 0, 1 do
					parte(m, "Cerca", Vector3.new(0.6, 0.7, passo), e * CFrame.new(0, 1.5 + q * 1.8, -passo / 2), if q == 0 then BRANCO else cor:Lerp(BRANCO, 0.25), LISO).CastShadow = false
				end
				for q = 0, 1 do -- canteiro de flores no pé da cerca
					local fl = e * CFrame.new(1.8 - q * 3.6, 0, -passo * (0.3 + q * 0.4))
					parte(m, "Folhagem", Vector3.new(2.2, 1.3, passo * 0.38), fl * CFrame.new(0, 0.6, 0), if lava then rgb(95, 50, 60) elseif i == 5 then rgb(150, 215, 240) elseif i == 8 then rgb(130, 80, 230) else rgb(45, 165, 70):Lerp(info.chao, 0.25), LISO)
					for r = 0, 0 do
						parte(m, "Flor", Vector3.new(1.5, 0.9, 1.5), fl * CFrame.new(0, 1.6, 0) * CFrame.Angles(0, k, 0), LUZES[(k + q + r + 6) % #LUZES + 1], LISO).CastShadow = false
					end
				end
			end
		end
	end
	-- lagos com margem de pedra
	for k, l in info.lagos do
		local p = tee + l.pos
		parte(m, "Margem", Vector3.new(0.7, l.raio * 2.2, l.raio * 2.2), CFrame.new(p) * DEITADO, info.chao:Lerp(rgb(255, 240, 205), 0.6), LISO, CIL)
		local a = parte(m, "Agua", Vector3.new(0.8, l.raio * 1.95, l.raio * 1.95), CFrame.new(p) * DEITADO, agua, if lava then M.Neon else LISO, CIL)
		a.Reflectance = if lava then 0 else 0.2
		parte(m, "Agua", Vector3.new(0.86, l.raio * 1.3, l.raio * 1.3), CFrame.new(p) * DEITADO, agua:Lerp(BRANCO, 0.25), if lava then M.Neon else LISO, CIL)
		for q = 0, 4 do
			local g = q / 5 * math.pi * 2 + k
			local t = 1.2 + q % 3 * 0.5
			parte(m, "Pedra", Vector3.new(t, t * 0.7, t), CFrame.new(p + Vector3.new(math.cos(g), 0, math.sin(g)) * l.raio * 1.05) * CFrame.Angles(0, g * 2, 0), rgb(205, 205, 220):Lerp(info.chao, 0.35):Lerp(PRETO, q % 3 * 0.08), LISO)
		end
		for q = 0, 1 do -- vitórias-régias com flor
			local n = CFrame.new(p + Vector3.new(math.cos(q * 2.6 + k), 0, math.sin(q * 2.6 + k)) * l.raio * 0.55)
			parte(m, "Folha", Vector3.new(1.05, 2, 2), n * DEITADO, if lava then rgb(70, 35, 45) else rgb(70, 200, 95), LISO, CIL)
			parte(m, "Flor", Vector3.one * 0.8, n * CFrame.new(0, 0.7, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), LUZES[(q + k) % #LUZES + 1], M.Neon)
		end
	end
	-- caminho da saída até o buraco dourado, com lanternas dos dois lados
	local ouro = info.buracos[3]
	local ida = ouro.pos.Unit
	local comeco, fim = 10, ouro.pos.Magnitude - ouro.raio
	local reto = CFrame.lookAt(tee + ida * ((comeco + fim) / 2), tee + ouro.pos)
	parte(m, "Beira", Vector3.new(17.6, 0.1, fim - comeco), reto * CFrame.new(0, 0.06, 0), cor:Lerp(BRANCO, 0.45), LISO).CastShadow = false
	for k = 1, 9 do
		local passo = (fim - comeco) / 9
		parte(m, "Caminho", Vector3.new(16, 0.1, passo), reto * CFrame.new(0, 0.1, passo * (k - 5)), info.chao:Lerp(rgb(120, 240, 100), 0.35):Lerp(BRANCO, if k % 2 == 0 then 0.3 else 0.17), LISO).CastShadow = false
	end
	for k = 0, 4 do
		local z = (fim - comeco) * (k / 4.6 - 0.45)
		for _, l in { -1, 1 } do
			local pe = reto * CFrame.new(l * 10, 0, z)
			local livre = true
			for _, b in info.buracos do
				livre = livre and (tee + b.pos - pe.Position).Magnitude > b.raio * 1.12
			end
			if livre then
				parte(m, "Lanterna", Vector3.new(0.55, 3.6, 0.55), pe * CFrame.new(0, 1.8, 0), rgb(60, 50, 85), LISO)
				parte(m, "Lanterna", Vector3.new(1.6, 1.8, 1.6), pe * CFrame.new(0, 4.4, 0), cor:Lerp(BRANCO, 0.3), M.Neon)
			end
		end
	end
	-- buracos: green, copo, bandeira e facho de luz
	for k, b in info.buracos do
		local p = tee + b.pos
		local corB = if b.dourado then rgb(255, 200, 40) else ({ rgb(70, 170, 255), rgb(255, 80, 90) })[k]
		local t = 1 + longe / 260
		-- alvo colorido: o tamanho é exatamente onde a bola entra
		for q, a in { { 2.06, corB }, { 1.84, BRANCO }, { 1.62, corB:Lerp(BRANCO, 0.25) }, { 1.3, info.chao:Lerp(rgb(60, 190, 70), 0.6) }, { 0.86, info.chao:Lerp(rgb(130, 240, 105), 0.65) } } do
			parte(m, "Green", Vector3.new(0.1, b.raio * a[1], b.raio * a[1]), CFrame.new(p + Vector3.new(0, 0.12 + q * 0.03, 0)) * DEITADO, a[2] :: Color3, LISO, CIL).CastShadow = false
		end
		-- seta que flutua em cima do buraco
		local seta = vivo(m, "flutua", CFrame.new(p + Vector3.new(0, 25 * t, 0)), 1.6)
		for q = 0, 2 do
			parte(seta, "Seta", Vector3.new((1.4 + q * 1.7) * t, 1.5 * t, 1.6 * t), CFrame.new(p + Vector3.new(0, (24 + q * 1.5) * t, 0)), corB:Lerp(BRANCO, q * 0.2), M.Neon)
		end
		for q = 0, 3 do
			local a = q * math.pi / 2 + 0.8
			lampada(m, 1.1, CFrame.new(p + Vector3.new(math.cos(a) * b.raio * 1.08, 0.8, math.sin(a) * b.raio * 1.08)), q)
		end
		parte(m, "Copo", Vector3.new(0.12, 5.4 * t, 5.4 * t), CFrame.new(p + Vector3.new(0, 0.28, 0)) * DEITADO, BRANCO, LISO, CIL)
		parte(m, "Copo", Vector3.new(0.12, 4.6 * t, 4.6 * t), CFrame.new(p + Vector3.new(0, 0.34, 0)) * DEITADO, rgb(15, 15, 20), LISO, CIL)
		parte(m, "Mastro", Vector3.new(16 * t, 0.5 * t, 0.5 * t), CFrame.new(p + Vector3.new(0, 8 * t, 0)) * DEITADO, BRANCO, LISO, CIL)
		local bandeira = Instance.new("WedgePart")
		bandeira.Name, bandeira.Anchored, bandeira.CanCollide, bandeira.CanTouch, bandeira.CanQuery = "Bandeira", true, false, false, false
		bandeira.Size, bandeira.Color = Vector3.new(0.3, 4.5 * t, 7 * t), corB
		bandeira.CFrame = CFrame.new(p + Vector3.new(3.6 * t, 13.6 * t, 0)) * CFrame.Angles(0, -math.pi / 2, 0)
		bandeira.Parent = vivo(m, "balanca", CFrame.new(p + Vector3.new(0, 13.6 * t, 0)), 0.22)
		if b.dourado then
			soltar(m, Vector3.new(b.raio * 1.6, 0.4, b.raio * 1.6), CFrame.new(p + Vector3.new(0, 0.6, 0)), { Texture = ESTRELA, Color = ColorSequence.new(corB:Lerp(BRANCO, 0.35)), Size = NumberSequence.new(1.1, 0), Lifetime = NumberRange.new(1.2, 2.6), Rate = 12, Speed = NumberRange.new(4, 9), LightEmission = 1, LightInfluence = 0 })
		end
		local facho = parte(m, "Facho", Vector3.new(90, 2.2 * t, 2.2 * t), CFrame.new(p + Vector3.new(0, 45, 0)) * DEITADO, corB, M.Neon, CIL)
		facho.Transparency = 0.75
		facho.CastShadow = false
		placa(m, (if b.dourado then "DOURADO  " else "") .. "x" .. b.premio, CFrame.new(p + Vector3.new(0, 19 * t, 0)), corB, 240)
	end
	-- saída: tapete da cor da pista, com o número no chão
	parte(m, "Saida", Vector3.new(14.5, 0.3, 26), CFrame.new(tee + Vector3.new(0, 0.12, 1)), BRANCO, LISO)
	parte(m, "Saida", Vector3.new(13, 0.3, 24.5), CFrame.new(tee + Vector3.new(0, 0.16, 1)), cor, LISO)
	parte(m, "Saida", Vector3.new(11, 0.3, 11), CFrame.new(tee + Vector3.new(0, 0.2, 1)), rgb(80, 205, 100), LISO)
	numero(m, CFrame.new(tee + Vector3.new(0, 0.36, -8.2)), v, 1.1, BRANCO)
	parte(m, "Pino", Vector3.new(0.7, 0.35, 0.35), CFrame.new(tee + Vector3.new(0, 0.6, 0)) * DEITADO, rgb(255, 110, 60), LISO, CIL)
	academia(m, CFrame.new(tee + Config.ACADEMIA), cor)
	-- arco de balões na largada
	for q = 0, 12 do
		local a = q / 12 * math.pi
		local tam = 2.6 + q % 2 * 0.7
		parte(m, "Balao", Vector3.one * tam, CFrame.new(tee + Vector3.new(math.cos(a) * 11, 0.8 + math.sin(a) * 10.5, -13)), if q % 3 == 0 then BRANCO elseif q % 3 == 1 then cor else cor:Lerp(BRANCO, 0.4), LISO, Enum.PartType.Ball).Reflectance = 0.06
	end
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

	local agua = Config.mares[i]
	-- mar em volta de tudo e uma praia na beirada
	local mar = parte(m, "Mar", Vector3.new(2000, 2, 2000), CFrame.new(centro + Vector3.new(0, if i == 6 or i == 7 then -9 else -15, meioZ)), agua, if i == 7 then M.Neon else LISO)
	mar.CastShadow = false
	mar.Reflectance = if i == 7 then 0 else 0.12
	parte(m, "Praia", Vector3.new(larg + 200, 4, comp + 200), CFrame.new(centro + Vector3.new(0, -8.4, meioZ)), info.chao:Lerp(rgb(255, 235, 180), 0.55), LISO)
	for v = 1, Config.VAGAS do
		pista(m, i, v)
	end
	-- lugar sem nada importante da pista
	local function livre(p: Vector3): boolean
		local q = p - (Config.tee(i, Config.pista(i, centro + p)) - centro)
		if math.abs(q.X) < 26 and q.Z > -20 or math.abs(q.X) > 34 and math.abs(q.X) < 42 then
			return false
		end
		if math.abs(q.X - info.buracos[3].pos.X * math.clamp(q.Z / info.buracos[3].pos.Z, 0, 1)) < 13 then
			return false
		end
		for _, b in info.buracos do
			if (b.pos - q).Magnitude < b.raio * 1.1 + 2 then
				return false
			end
		end
		for _, l in info.lagos do
			if (l.pos - q).Magnitude < l.raio * 1.3 then
				return false
			end
		end
		return true
	end
	-- flores e tufos espalhados
	for k = 1, 90 do
		local p = Vector3.new(sorte:NextNumber(-larg / 2 + 5, larg / 2 - 5), 0, sorte:NextNumber(-longe * 1.1, 10))
		if livre(p) then
			local t = sorte:NextNumber(1.1, 1.9)
			local cf = CFrame.new(centro + p) * CFrame.Angles(0, k, 0)
			if k % 3 == 0 then
				parte(m, "Flor", Vector3.new(0.3, 1.8, 0.3) * t, cf * CFrame.new(0, 0.9 * t, 0), rgb(60, 170, 70), LISO)
				parte(m, "Petala", Vector3.new(1.5, 0.5, 1.5) * t, cf * CFrame.new(0, 1.9 * t, 0), LUZES[k // 3 % #LUZES + 1], LISO)
				parte(m, "Miolo", Vector3.new(0.6, 0.4, 0.6) * t, cf * CFrame.new(0, 2.2 * t, 0), rgb(255, 240, 120), M.Neon)
			else
				for _, l in { -1, 1 } do
					parte(m, "Tufo", Vector3.new(0.45, 1.7, 0.45) * t, cf * CFrame.new(l * 0.45 * t, 0.7 * t, 0) * CFrame.Angles(0, 0, -l * 0.3), info.chao:Lerp(if k % 2 == 0 then BRANCO else PRETO, 0.18), LISO).CastShadow = false
				end
			end
		end
	end
	-- monumento no fim do campo, serras ao fundo, ilhas e balões
	local g = 1 + longe / 330
	local fim = centro + Vector3.new(0, 0, meioZ - comp / 2 - 30 * g)
	local alto = 20 + 8 * g -- num morro, para aparecer por cima de tudo
	for k = 0, 3 do
		parte(m, "Base", Vector3.new((130 + k * 14) * g, alto / 4 + 0.2, (80 + k * 14) * g), CFrame.new(fim + Vector3.new(0, alto * (0.875 - k * 0.25), -12 * g)), if k % 2 == 0 then info.chao else info.chao2, LISO)
	end
	monumentos[i](m, CFrame.new(fim + Vector3.new(0, alto, 0)), g)
	for k = 0, 23 do
		local a = (k + 0.5) / 24 * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		if dir.Z > -0.93 then
			local h = sorte:NextNumber(90, 170) * (0.8 + longe / 900)
			local base = CFrame.new(centro + Vector3.new(dir.X * (larg / 2 + 215), 0, meioZ + dir.Z * (comp / 2 + 190))) * CFrame.Angles(0, sorte:NextNumber(0, 1.5), 0)
			local cor = info.chao:Lerp(PRETO, 0.3):Lerp(info.ceu, 0.42)
			for q = 0, 6 do
				local t = (125 - q * 17.5) * (0.8 + longe / 900)
				parte(m, "Serra", Vector3.new(t, h * 0.16, t), base * CFrame.new(0, h * (0.02 + q * 0.145), 0) * CFrame.Angles(0, q * 0.35, 0), if q >= 5 then cor:Lerp(BRANCO, 0.75) else cor:Lerp(BRANCO, q * 0.05), LISO).CastShadow = false
			end
		end
	end
	for k = 0, 5 do
		local l = k % 2 * 2 - 1
		local t = 1 + longe / 600
		ilha(m, CFrame.new(centro + Vector3.new(l * (larg / 2 + sorte:NextNumber(5, 45)), sorte:NextNumber(62, 95) + longe * 0.06, -longe * (0.18 + k * 0.16))) * CFrame.Angles(0, -l * 0.7, 0), t, info, agua)
		if k < 4 and i < 8 then
			balao(m, CFrame.new(centro + Vector3.new(-l * (larg * 0.4 + k * 6), 80 + k * 14 + longe * 0.1, -longe * (0.35 + k * 0.17))), 0.9 + longe / 700, k + i)
		end
	end
	-- faixas de grama cortada, com a distância escrita
	local passo = longe / 13
	for k = 0, 13 do
		if k % 2 == 0 then
			parte(m, "Faixa", Vector3.new(larg, 0.1, passo), CFrame.new(centro + Vector3.new(0, 0.02, -k * passo - passo / 2)), info.chao2, info.material)
		end
	end
	-- morros em volta
	for k = 0, 33 do
		local a = k / 34 * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local t = 1 / math.max(math.abs(dir.X) / (larg / 2 + 34), math.abs(dir.Z) / (comp / 2 + 34))
		local h = sorte:NextNumber(40, 90)
		if dir.Z < 0 and math.abs(dir.X * t) < 75 * g + 30 and math.abs(dir.Z * t) > comp / 2 then
			h = math.min(h, alto * 1.2) -- não tampa o monumento
		end
-- morro em degraus, como uma pilha de blocos
		local l1, l2 = sorte:NextNumber(60, 95), sorte:NextNumber(60, 95)
		local corMorro = info.chao:Lerp(PRETO, sorte:NextNumber(0.1, 0.28))
		local base = CFrame.new(centro + dir * t * 1.04 + Vector3.new(0, 0, meioZ))
		for q = 0, 2 do
			local f = 1 - q * 0.28
			bloco(m, "Morro", Vector3.new(l1 * f, h * 0.22, l2 * f), base * CFrame.new(0, h * (0.1 + q * 0.2), 0), corMorro:Lerp(BRANCO, q * 0.09), nil)
		end
	end
	-- enfeites: nas beiradas, no fundo e uns pequenos dentro das pistas
	for k = 1, 46 do
		local p, t
		if k <= 16 then
			p = Vector3.new((k % 2 * 2 - 1) * (larg / 2 - sorte:NextNumber(4, 14)), 0, 40 - (longe * 1.1 + 40) * (k - 1) / 15)
			t = sorte:NextNumber(0.9, 1.4)
		elseif k <= 32 then
			p = Vector3.new(((k - 17) / 15 - 0.5) * (larg - 30), 0, -longe * 1.12 - sorte:NextNumber(22, 42))
			t = sorte:NextNumber(1, 1.5)
		else
			local v = (k - 33) % Config.VAGAS + 1
			p = Config.tee(i, v) - centro + Vector3.new(if k % 2 == 0 then -28 else 28, 0, -longe * sorte:NextNumber(0.78, 0.95))
			t = sorte:NextNumber(0.55, 0.75)
		end
		if k <= 32 or livre(p) then
			enfeites[info.enfeite](m, CFrame.new(centro + p) * CFrame.Angles(0, sorte:NextNumber(0, 6), 0), t, info.enfeiteCor)
		end
	end
	for k = 1, if i == 8 then 0 else 9 do
		local p = centro + Vector3.new(sorte:NextNumber(-larg / 2, larg / 2), sorte:NextNumber(100, 140) + longe * 0.25, -k * comp / 9 + 50)
		local nuvem = vivo(m, "deriva", CFrame.new(p), 45)
		for q = -1, 1 do
			parte(nuvem, "Nuvem", Vector3.new(38 - math.abs(q) * 10, 14 - math.abs(q) * 3, 24), CFrame.new(p + Vector3.new(q * 16, -math.abs(q) * 2, 0)), Color3.new(1, 1, 1):Lerp(info.ceu, if i == 7 then 0.7 else 0.12), LISO).CastShadow = false
		end
	end
	-- festa na saída: postes de doce, luzinhas e presentes
	local function p3(x: number, y: number, z: number): Vector3
		return centro + Vector3.new(x, y, z)
	end
	for v = 0, Config.VAGAS do -- postes no começo de cada cerca, ligados por luzinhas
		local x = (v - Config.VAGAS / 2) * Config.LARGURA_PISTA
		poste(m, p3(x, 0, 47), 20, 2)
		if v > 0 then
			varal(m, p3(x - Config.LARGURA_PISTA, 20, 47), p3(x, 20, 47), 9, 1.7)
			presente(m, CFrame.new(p3(x - 6, 0, 44)) * CFrame.Angles(0, v, 0), 4, v)
			presente(m, CFrame.new(p3(x - 10.5, 0, 45)) * CFrame.Angles(0, v * 2, 0), 3, v + 3)
		end
	end
	-- portal com o nome do bioma
	for _, l in { -1, 1 } do
		bloco(m, "Portal", Vector3.new(6, 26, 6), CFrame.new(p3(l * 19, 13, 53)), LUZES[i % #LUZES + 1], 2)
		for k = 0, 2 do
			parte(m, "Faixa", Vector3.new(6.4, 1.2, 6.4), CFrame.new(p3(l * 19, 5 + k * 7, 53)), BRANCO, LISO)
		end
	end
	bloco(m, "Portal", Vector3.new(46, 8, 7), CFrame.new(p3(0, 30, 53)), LUZES[(i + 2) % #LUZES + 1], nil)
	for k = 0, 10 do
		lampada(m, 1.8, CFrame.new(p3((k - 5) * 4.2, 35, 53)), k)
	end
	soltar(m, Vector3.new(44, 1, 6), CFrame.new(p3(0, 35, 53)), { Texture = ESTRELA, Color = ColorSequence.new(rgb(255, 245, 150), rgb(255, 130, 220)), Size = NumberSequence.new(1.1, 0), Lifetime = NumberRange.new(1, 2.4), Rate = 20, Speed = NumberRange.new(1, 5), SpreadAngle = Vector2.new(60, 60), LightEmission = 1, LightInfluence = 0 })
	placa(m, info.nome, CFrame.new(centro + Vector3.new(0, 30.5, 47)), Color3.fromRGB(255, 255, 255))
	m.Parent = pasta
end

local feitos: { [number]: boolean } = {}
-- monta o bioma só quando o primeiro jogador chega nele: o jogo abre rápido
function Mundos.garantir(i: number)
	if not feitos[i] then
		feitos[i] = true
		construirBioma(i)
	end
end

function Mundos.construir()
	pasta = Instance.new("Folder")
	pasta.Name = "Biomas"
	-- o chão e as paredes de todos ficam prontos desde o começo, para ninguém cair
	for i, info in Config.biomas do
		local centro, larg = Config.centro(i), Config.larguraBioma(i)
		local comp = info.longe * 1.12 + 110
		local meioZ = 60 - comp / 2
		local chao = parte(pasta, "Bioma" .. i .. "Chao", Vector3.new(larg + 160, 20, comp + 160), CFrame.new(centro + Vector3.new(0, -10, meioZ)), info.chao, info.material)
		chao.CanCollide, chao.CanQuery = true, true
		for _, l in { -1, 1 } do
			parede(pasta, Vector3.new(4, 200, comp), centro + Vector3.new(l * larg / 2, 90, meioZ))
			parede(pasta, Vector3.new(larg, 200, 4), centro + Vector3.new(0, 90, meioZ + l * comp / 2))
		end
	end
	pasta.Parent = workspace
	local chaoPadrao = workspace:FindFirstChild("Baseplate")
	if chaoPadrao then
		chaoPadrao:Destroy()
	end
end

return Mundos
