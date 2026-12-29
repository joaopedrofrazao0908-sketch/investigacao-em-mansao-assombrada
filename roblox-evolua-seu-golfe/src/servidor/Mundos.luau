-- MUNDOS: constrói os campos de golfe de cada bioma por código quando o servidor liga.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartilhado.Config)
local Relevo = require(ReplicatedStorage.Compartilhado.Relevo)
local Mundos = {}

local pasta: Folder

-- cada tipo de peça tem o seu material de verdade, em vez de plástico liso
local T = Enum.Material
local REAL: { [string]: Enum.Material } = {
	Tronco = T.Wood, Raiz = T.Wood, Caule = T.Wood, Porta = T.Wood, Mastro = T.Wood, Pa = T.WoodPlanks, Plataforma = T.WoodPlanks, Barco = T.WoodPlanks, Cesto = T.WoodPlanks, Cerca = T.WoodPlanks, Viga = T.Wood, Poste = T.Wood,
	Copa = T.LeafyGrass, Ramo = T.LeafyGrass, Folhas = T.LeafyGrass, Folhagem = T.LeafyGrass, Folha = T.Grass, Tufo = T.Grass, Cacto = T.Grass, Braco = T.Grass,
	Pedra = T.Rock, Rocha = T.Rock, Margem = T.Pebble, Pilar = T.Cobblestone, Ruina = T.Slate,
	Casa = T.Plaster, Moinho = T.Plaster, Farol = T.Plaster, Telhado = T.ClayRoofTiles, Teto = T.ClayRoofTiles,
	Torre = T.Limestone, Topo = T.Limestone, Muralha = T.Limestone, Ameia = T.Limestone, Piramide = T.Sandstone, Obelisco = T.Sandstone, Entrada = T.Slate, Portao = T.Wood,
	Neve = T.Snow, Vela = T.Fabric, Corda = T.Fabric, Balao = T.Fabric, Faixa = T.Fabric, Cachecol = T.Fabric, Cartola = T.Fabric, Cristal = T.Ice,
	Foguete = T.Metal, Bico = T.Metal, Asa = T.Metal, Moldura = T.Metal, Varanda = T.Metal, Lanterna = T.Metal, Estante = T.Metal, Pe = T.Metal, Metal = T.Metal,
	Tablado = T.Rubber, Tapete = T.Rubber, Pneu = T.Rubber, Banco = T.Leather, Planeta = T.Marble, Saida = T.Grass, Caminho = T.Grass, Beira = T.Grass, Green = T.Grass,
}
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
	p.Material = if material == Enum.Material.SmoothPlastic then REAL[nome] or material else material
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

local function bloco(pai: Instance, nome: string, tam: Vector3, cf: CFrame, cor: Color3, _n: number?): Part
	return parte(pai, nome, tam, cf, cor, LISO)
end
-- lâmpada redonda de luz quente
local function lampada(pai: Instance, tam: number, cf: CFrame, k: number)
	parte(pai, "Lampada", Vector3.one * tam, cf, if k % 2 == 0 then Color3.fromRGB(255, 222, 160) else Color3.fromRGB(255, 238, 200), M.Neon, Enum.PartType.Ball).CastShadow = false
end
-- cilindro em pé, bola e telhado de duas águas
local function coluna(pai: Instance, nome: string, altura: number, largura: number, cf: CFrame, cor: Color3, material: Enum.Material?): Part
	return parte(pai, nome, Vector3.new(altura, largura, largura), cf * DEITADO, cor, material or LISO, Enum.PartType.Cylinder)
end
local function bola(pai: Instance, nome: string, d: number, cf: CFrame, cor: Color3, material: Enum.Material?): Part
	return parte(pai, nome, Vector3.one * d, cf, cor, material or LISO, Enum.PartType.Ball)
end
local function telhado(pai: Instance, largura: number, altura: number, fundo: number, cf: CFrame, cor: Color3)
	for _, l in { -1, 1 } do
		parte(pai, "Telhado", Vector3.new(fundo, altura, largura / 2), cf * CFrame.new(l * largura / 4, altura / 2, 0) * CFrame.Angles(0, -l * math.pi / 2, 0), cor, LISO, Enum.PartType.Wedge)
	end
end
-- telhado redondo e pontudo
local function cone(pai: Instance, nome: string, largura: number, altura: number, cf: CFrame, cor: Color3, camadas: number)
	for k = 0, camadas - 1 do
		coluna(pai, nome, math.abs(altura / camadas) * 1.02, largura * (1 - k / camadas), cf * CFrame.new(0, altura * (k + 0.5) / camadas, 0), cor:Lerp(BRANCO, k / camadas * 0.1))
	end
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
-- poste de madeira com um lampião em cima
local function poste(pai: Instance, pos: Vector3, altura: number, grossura: number)
	coluna(pai, "Poste", altura + 1.5, grossura * 0.55, CFrame.new(pos + Vector3.new(0, altura / 2 - 0.75, 0)), Color3.fromRGB(128, 92, 62))
	parte(pai, "Metal", Vector3.new(1.7, 0.4, 1.7), CFrame.new(pos + Vector3.new(0, altura + 1.7, 0)), Color3.fromRGB(52, 52, 58), LISO)
	lampada(pai, grossura * 0.75, CFrame.new(pos + Vector3.new(0, altura + 0.7, 0)), 1)
end
-- carrinho de golfe
local function carrinho(pai: Instance, cf: CFrame, cor: Color3)
	local escuro, metal = Color3.fromRGB(44, 44, 50), Color3.fromRGB(200, 204, 212)
	parte(pai, "Metal", Vector3.new(4.6, 0.7, 8), cf * CFrame.new(0, 1.35, 0), escuro, LISO)
	parte(pai, "Lataria", Vector3.new(4.6, 1.5, 2.2), cf * CFrame.new(0, 2.3, -2.9), cor, LISO).Reflectance = 0.08
	parte(pai, "Lataria", Vector3.new(4.6, 1.5, 3), cf * CFrame.new(0, 2.3, 2.3), cor, LISO).Reflectance = 0.08
	parte(pai, "Banco", Vector3.new(4.2, 0.5, 1.9), cf * CFrame.new(0, 3.1, 1.2), Color3.fromRGB(236, 226, 206), LISO)
	parte(pai, "Banco", Vector3.new(4.2, 1.9, 0.5), cf * CFrame.new(0, 4.1, 2.2) * CFrame.Angles(0.15, 0, 0), Color3.fromRGB(236, 226, 206), LISO)
	for _, l in { -1, 1 } do
		for _, q in { -1, 1 } do
			parte(pai, "Pneu", Vector3.new(0.9, 2, 2), cf * CFrame.new(l * 2.2, 1, q * 2.7), escuro, LISO, Enum.PartType.Cylinder)
			coluna(pai, "Metal", 4.8, 0.2, cf * CFrame.new(l * 2.1, 5.2, q * 2.9), metal)
		end
		lampada(pai, 0.6, cf * CFrame.new(l * 1.5, 2.6, -4), 1)
	end
	parte(pai, "Capota", Vector3.new(5, 0.35, 7.4), cf * CFrame.new(0, 7.7, 0), Color3.fromRGB(245, 245, 240), LISO)
	local vidro = parte(pai, "Vidro", Vector3.new(4.2, 3.4, 0.12), cf * CFrame.new(0, 5.6, -2.95), Color3.fromRGB(200, 230, 245), M.Glass)
	vidro.Transparency = 0.6
	coluna(pai, "Metal", 0.2, 1.3, cf * CFrame.new(-1, 3.9, -1.5) * CFrame.Angles(0.9, 0, 0), escuro)
	coluna(pai, "Bolsa", 3, 1.3, cf * CFrame.new(1, 4, 3.7) * CFrame.Angles(0.15, 0, 0), cor:Lerp(PRETO, 0.35), M.Leather)
	for k = -1, 1 do
		coluna(pai, "Metal", 2.4, 0.14, cf * CFrame.new(1 + k * 0.32, 6.2, 4.05) * CFrame.Angles(0.15, 0, -k * 0.08), metal)
	end
end
local rgbSol = Color3.fromRGB(176, 196, 92) -- folha com sol batendo
-- árvore simples para as encostas: poucas peças
local function arvoreLonge(pai: Instance, cf: CFrame, s: number, tipo: number, cor: Color3)
	if tipo == 1 then -- pinheiro
		for k = 0, 4 do
			coluna(pai, "Folhas", 3.6 * s, (10.5 - k * 2.2) * s, cf * CFrame.new(0, (4 + k * 3) * s, 0) * CFrame.Angles(math.sin(k * 2.3) * 0.08, 0, math.cos(k * 2.3) * 0.08), cor:Lerp(BRANCO, k * 0.025))
		end
	else -- copa irregular: miolo escuro e tufos de folhas por fora
		bola(pai, "Copa", 9.6 * s, cf * CFrame.new(0, 10.4 * s, 0), cor:Lerp(PRETO, 0.2))
		for k = 0, 3 do
			local a, alto = k * 2.4 + s * 5, 8.6 + k * 1.8
			bola(pai, "Copa", (6.2 - k * 0.6) * s, cf * CFrame.new(math.cos(a) * (4.2 - k * 0.8) * s, alto * s, math.sin(a) * (4.2 - k * 0.8) * s), cor:Lerp(if k > 1 then BRANCO else PRETO, if k > 1 then 0.03 * k else 0.06))
		end
	end
	coluna(pai, "Tronco", 7 * s, 1.5 * s, cf * CFrame.new(0, 2 * s, 0), Color3.fromRGB(104, 78, 56))
end

local MADEIRA = Color3.fromRGB(112, 82, 58)
-- pinheiro de verdade: saias de galhos cada vez menores
local function pinheiro(pai: Instance, cf: CFrame, s: number, cor: Color3, neve: boolean)
	coluna(pai, "Tronco", 9 * s, 1.7 * s, cf * CFrame.new(0, 4 * s, 0), MADEIRA)
	-- muitas camadas finas e um pouco tortas formam um cone cheio, sem degraus grandes
	for k = 0, 11 do
		local t = k / 11
		local d = (13.4 * (1 - t) ^ 0.9 + 0.9) * (if k % 2 == 0 then 1 else 0.86) * s
		local saia = cf * CFrame.new(math.sin(k * 2) * 0.25 * s, (3.9 + k * 1.52) * s, math.cos(k * 2) * 0.25 * s) * CFrame.Angles(math.sin(k * 1.7) * 0.1, 0, math.cos(k * 1.7) * 0.1)
		local branca = neve and k % 2 == 1
		local tom = if branca then Color3.fromRGB(236, 242, 250) else cor:Lerp(PRETO, 0.24 - t * 0.24)
		for q = 0, 1 do -- dois quadrados cruzados: pontas de galho em volta, como num pinheiro
			parte(pai, if branca then "Neve" else "Folhas", Vector3.new(d * 0.8, (1.35 - q * 0.3) * s, d * 0.8), saia * CFrame.Angles(0, k * 1.1 + q * 0.79, 0), tom:Lerp(PRETO, q * 0.07), LISO)
		end
	end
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
local LUZES_CIDADE = { Color3.fromRGB(86, 220, 255), Color3.fromRGB(255, 110, 200), Color3.fromRGB(150, 120, 255), Color3.fromRGB(110, 240, 190) }
local enfeites: { [string]: (Instance, CFrame, number, Color3) -> () } = {
	carvalho = function(pai, cf, s, cor) -- árvore de copa redonda, com galhos
		if s < 0.8 then -- arbusto com flores
			for k = 0, 3 do
				local a = k * 1.7
				bola(pai, "Folhagem", (4.6 - k * 0.5) * s, cf * CFrame.new(math.cos(a) * 1.8 * s, 1.4 * s, math.sin(a) * 1.8 * s), cor:Lerp(BRANCO, k * 0.03))
				bola(pai, "Flor", 0.8 * s, cf * CFrame.new(math.cos(a) * 2.6 * s, 3 * s, math.sin(a) * 2.6 * s), if k % 2 == 0 then BRANCO else Color3.fromRGB(244, 190, 205))
			end
			return
		end
		coluna(pai, "Tronco", 5 * s, 2.5 * s, cf * CFrame.new(0, 2.3 * s, 0), MADEIRA)
		coluna(pai, "Tronco", 6 * s, 1.8 * s, cf * CFrame.new(0.3 * s, 6.5 * s, 0) * CFrame.Angles(0, 0, -0.1), MADEIRA)
		for k = 0, 2 do
			local a = k * 2.1 + 0.4
			coluna(pai, "Tronco", 5.4 * s, 0.9 * s, cf * CFrame.new(math.cos(a) * 1.8 * s, 8.2 * s, math.sin(a) * 1.8 * s) * CFrame.Angles(math.sin(a) * 0.75, 0, -math.cos(a) * 0.75), MADEIRA)
		end
		-- miolo escuro da copa e, por fora, tufos redondos de folhas: a borda fica recortada
		bola(pai, "Copa", 9.4 * s, cf * CFrame.new(0, 12.6 * s, 0), cor:Lerp(PRETO, 0.3))
		for k = 0, 2 do
			local a = k * 2.1 + 0.4
			bola(pai, "Copa", 6.4 * s, cf * CFrame.new(math.cos(a) * 3.7 * s, (10.6 + k * 0.7) * s, math.sin(a) * 3.7 * s), cor:Lerp(PRETO, 0.24))
		end
		for k = 0, 12 do
			local y = 1 - (k + 0.5) / 13 * 1.5 -- de cima (1) até quase embaixo
			local r, a = math.sqrt(math.max(0, 1 - y * y)), k * 2.4
			local d = (4.5 + math.sin(k * 5.1) * 1.2) * s
			bola(pai, "Copa", d, cf * CFrame.new((math.cos(a) * r * 5.7 + math.sin(k * 7) * 0.4) * s, (12.3 + y * 4.7) * s, math.sin(a) * r * 5.7 * s), cor:Lerp(if y > 0.1 then rgbSol else PRETO, if y > 0.1 then y * 0.34 else 0.08 - y * 0.12))
		end
		-- folhas em volta: quebram a borda lisa das bolas (somem de longe: veja cliente/Detalhes)
		for k = 0, 47 do
			local y = 1 - (k + 0.5) / 48 * 1.55
			local r, a = math.sqrt(math.max(0, 1 - y * y)), k * 2.4 + 0.7
			local fora = 0.97 + math.sin(k * 3.3) * 0.08
			local d = (1.9 + math.sin(k * 5.1) * 0.5) * s
			local folha = cf * CFrame.new(math.cos(a) * r * 7.5 * fora * s, (12.3 + y * 6.5 * fora) * s, math.sin(a) * r * 7.5 * fora * s) * CFrame.Angles(0, -a, 0) * CFrame.Angles(math.sin(k * 3.7) * 0.7, 0, -math.acos(y) + 0.5 + math.cos(k * 2.9) * 0.5)
			parte(pai, "Ramo", Vector3.new(d * 0.9, d * 0.16, d * 1.2), folha, cor:Lerp(if y > 0.1 then rgbSol else PRETO, if y > 0.1 then 0.05 + y * 0.32 else 0.05 - y * 0.12), LISO, if k % 3 == 0 then nil else Enum.PartType.Wedge).CastShadow = false
		end
	end,
	arvore = function(pai, cf, s, cor)
		pinheiro(pai, cf, s * 1.1, cor, false)
	end,
	cacto = function(pai, cf, s, cor) -- saguaro, com pedras no pé
		coluna(pai, "Cacto", 12 * s, 2.7 * s, cf * CFrame.new(0, 6 * s, 0), cor)
		bola(pai, "Cacto", 2.7 * s, cf * CFrame.new(0, 12 * s, 0), cor)
		for _, l in { -1, 1 } do
			local y = (5.4 + l * 1.1) * s
			parte(pai, "Braco", Vector3.new(3.2, 1.7, 1.7) * s, cf * CFrame.new(l * 2.2 * s, y, 0), cor, LISO, Enum.PartType.Cylinder)
			bola(pai, "Braco", 1.75 * s, cf * CFrame.new(l * 3.7 * s, y, 0), cor)
			coluna(pai, "Braco", 4 * s, 1.7 * s, cf * CFrame.new(l * 3.7 * s, y + 2 * s, 0), cor)
			bola(pai, "Braco", 1.7 * s, cf * CFrame.new(l * 3.7 * s, y + 4 * s, 0), cor)
			parte(pai, "Rocha", Vector3.new(2.6, 1.7, 2) * s, cf * CFrame.new(l * 2.5 * s, 0.4 * s, 1.6 * s) * CFrame.Angles(0.3, l, 0.4), Color3.fromRGB(176, 128, 92), LISO)
		end
		bola(pai, "Flor", 1 * s, cf * CFrame.new(0, 13.3 * s, 0), Color3.fromRGB(236, 120, 160))
	end,
	palmeira = function(pai, cf, s, cor)
		for k = 0, 5 do -- tronco curvo
			coluna(pai, "Tronco", 3.1 * s, (1.75 - k * 0.13) * s, cf * CFrame.new(k * k * 0.17 * s, (1.4 + k * 2.75) * s, 0) * CFrame.Angles(0, 0, -k * 0.075), Color3.fromRGB(158, 126, 92):Lerp(PRETO, k % 2 * 0.1))
		end
		for k = 0, 7 do -- folhas compridas que caem nas pontas
			local folha = cf * CFrame.new(4.6 * s, 17 * s, 0) * CFrame.Angles(0, k * math.pi / 4, 0)
			local tom = cor:Lerp(if k % 2 == 0 then PRETO else BRANCO, 0.07)
			parte(pai, "Folha", Vector3.new(1.9, 0.16, 4.4) * s, folha * CFrame.Angles(0.28, 0, 0) * CFrame.new(0, 0, -2.1 * s), tom, LISO)
			parte(pai, "Folha", Vector3.new(1.4, 0.14, 4.4) * s, folha * CFrame.new(0, 0.25 * s, -5.9 * s) * CFrame.Angles(-0.5, 0, 0), tom:Lerp(BRANCO, 0.06), LISO)
		end
		for k = 0, 2 do
			bola(pai, "Coco", 1.15 * s, cf * CFrame.new((4.4 + math.cos(k * 2.1) * 0.9) * s, 16 * s, math.sin(k * 2.1) * 0.9 * s), Color3.fromRGB(104, 70, 44), M.Wood)
		end
	end,
	doce = function(pai, cf, s, cor)
		if s > 1.2 then -- pirulito
			coluna(pai, "Palito", 12 * s, 0.8 * s, cf * CFrame.new(0, 6 * s, 0), BRANCO)
			for k = 0, 3 do
				local t = (8.5 - k * 2.2) * s
				parte(pai, "Pirulito", Vector3.new((1.2 + k * 0.12) * s, t, t), cf * CFrame.new(0, 14 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), if k % 2 == 0 then LUZES[math.floor(s * 50) % 5 + 1] else BRANCO, LISO, Enum.PartType.Cylinder).Reflectance = 0.1
			end
		else -- bolinho com creme
			coluna(pai, "Forminha", 4 * s, 5.6 * s, cf * CFrame.new(0, 2 * s, 0), Color3.fromRGB(196, 136, 84), M.Cardboard)
			for k = 0, 2 do
				coluna(pai, "Creme", 1.9 * s, (6.8 - k * 1.9) * s, cf * CFrame.new(0, (4.8 + k * 1.6) * s, 0), if k % 2 == 0 then Color3.fromRGB(255, 240, 246) else cor:Lerp(BRANCO, 0.3), M.Plaster)
			end
			bola(pai, "Cereja", 1.8 * s, cf * CFrame.new(0, 9.7 * s, 0), Color3.fromRGB(200, 24, 48)).Reflectance = 0.15
		end
	end,
	cristal = function(pai, cf, s, cor) -- pinheiro nevado; os pequenos são cristais de gelo
		if s > 0.8 then
			pinheiro(pai, cf, s * 1.05, Color3.fromRGB(62, 98, 82), true)
			return
		end
		for k = 0, 3 do
			local a, h = k * 1.7, (12 - k * 2) * s
			local c = parte(pai, "Cristal", Vector3.new(2 * s, h, 2 * s), cf * CFrame.new(math.cos(a) * k * 1.2 * s, h * 0.4, math.sin(a) * k * 1.2 * s) * CFrame.Angles(math.sin(a) * 0.16 * k, a, -math.cos(a) * 0.16 * k), cor, LISO)
			c.Transparency, c.Reflectance = 0.15, 0.12
		end
		bola(pai, "Neve", 5 * s, cf * CFrame.new(0, -1 * s, 0), Color3.fromRGB(240, 246, 252))
	end,
	lava = function(pai, cf, s, cor) -- colunas de basalto com brasa nas frestas
		coluna(pai, "Brasa", 0.5, 11 * s, cf * CFrame.new(0, 0.15, 0), cor, M.CrackedLava)
		for k = 0, 5 do
			local a = k * 1.13
			local h = (4 + (k * 7) % 5 * 2.1) * s
			parte(pai, "Basalto", Vector3.new(3, h, 2.6) * Vector3.new(s, 1, s), cf * CFrame.new(math.cos(a) * 3.4 * s, h * 0.42, math.sin(a) * 3.4 * s) * CFrame.Angles(math.sin(a) * 0.1, a, -math.cos(a) * 0.1), Color3.fromRGB(86, 76, 78):Lerp(PRETO, k % 3 * 0.08), M.Basalt)
		end
	end,
	obelisco = function(pai, cf, s, cor) -- monolito antigo com runas acesas
		parte(pai, "Ruina", Vector3.new(6, 1.4, 6) * s, cf * CFrame.new(0, 0.6 * s, 0), Color3.fromRGB(112, 102, 140), LISO)
		parte(pai, "Ruina", Vector3.new(3, 13, 2.4) * s, cf * CFrame.new(0, 7.5 * s, 0) * CFrame.Angles(0.04, 0, 0.06), Color3.fromRGB(100, 92, 128), LISO)
		for k = 0, 2 do
			parte(pai, "Runa", Vector3.new(1.5 - k * 0.3, 0.35, 2.7) * s, cf * CFrame.new(0, (5 + k * 3) * s, 0) * CFrame.Angles(0.04, 0, 0.06), if k % 2 == 0 then cor else Color3.fromRGB(110, 230, 250), M.Neon)
		end
		for k = 0, 1 do
			parte(pai, "Rocha", Vector3.new(3, 2, 2.4) * s, cf * CFrame.new((k * 2 - 1) * 4 * s, 0.6 * s, 2 * s) * CFrame.Angles(0.4, k * 2, 0.3), Color3.fromRGB(130, 120, 156), LISO)
		end
	end,
}
enfeites.cogumelo = enfeites.carvalho
-- fundo do mar: recife com corais de três tipos e algas compridas
function enfeites.coral(pai: Instance, cf: CFrame, s: number, cor: Color3)
	parte(pai, "Pedra", Vector3.new(8, 3.4, 7) * s, cf * CFrame.new(0, 0.7 * s, 0) * CFrame.Angles(0.1, 0.4, 0.06), Color3.fromRGB(92, 122, 128), LISO)
	for k = 0, 6 do -- galhos em leque
		local a = cf * CFrame.new(-1.4 * s, 2 * s, 0) * CFrame.Angles(0, k * 0.9, 0) * CFrame.Angles(0.24 + k % 3 * 0.2, 0, 0)
		local h = (7.5 - k % 3 * 1.4) * s
		coluna(pai, "Coral", h, 0.75 * s, a * CFrame.new(0, h / 2, 0), cor:Lerp(BRANCO, k * 0.03), M.Sandstone)
		bola(pai, "Coral", 1.25 * s, a * CFrame.new(0, h, 0), cor:Lerp(BRANCO, 0.35), M.Sandstone)
	end
	bola(pai, "Coral", 4.2 * s, cf * CFrame.new(3 * s, 2 * s, 1.6 * s), Color3.fromRGB(238, 190, 96), M.Pebble)
	for k = 0, 2 do -- tubos ocos
		local h = (4.6 - k) * s
		local t = cf * CFrame.new((2 + k * 1.1) * s, h / 2 + s, (-2.2 + k * 0.3) * s)
		coluna(pai, "Coral", h, 1.5 * s, t, Color3.fromRGB(168, 116, 200), M.Sandstone)
		coluna(pai, "Coral", 0.1 * s, 1 * s, t * CFrame.new(0, h / 2, 0), Color3.fromRGB(70, 40, 92))
	end
	for k = 0, 2 do -- algas balançando
		local pe = cf * CFrame.new((-3.6 + k * 0.5) * s, 0, (2.8 - k * 2.6) * s)
		local alga = vivo(pai, "balanca", pe, 0.1)
		for q = 0, 3 do
			parte(alga, "Alga", Vector3.new(0.9 - q * 0.16, 3.4, 0.16) * s, pe * CFrame.new(math.sin(q * 1.6 + k) * 0.35 * s, (1.6 + q * 3.1) * s, 0) * CFrame.Angles(0, 0, math.cos(q * 1.6 + k) * 0.16), Color3.fromRGB(56, 136, 92):Lerp(BRANCO, q * 0.05), M.Grass).CastShadow = false
		end
	end
end
-- cidade: prédio de vidro com andares acesos e um letreiro
function enfeites.predio(pai: Instance, cf: CFrame, s: number, cor: Color3)
	local n = math.floor(math.abs(cf.X * 7.3 + cf.Z * 3.1)) % 4
	local h = (22 + n * 7) * s
	local tom = LUZES_CIDADE[n + 1]
	parte(pai, "Predio", Vector3.new(9.6 * s, 1.6 * s, 9.6 * s), cf * CFrame.new(0, 0.6 * s, 0), Color3.fromRGB(92, 96, 122), M.Concrete)
	parte(pai, "Predio", Vector3.new(8 * s, h, 8 * s), cf * CFrame.new(0, h / 2, 0), Color3.fromRGB(44, 50, 78), M.Glass).Reflectance = 0.12
	for k = 0, 4 do
		parte(pai, "Andar", Vector3.new(8.16 * s, 0.9 * s, 8.16 * s), cf * CFrame.new(0, h * (0.16 + k * 0.17), 0), Color3.fromRGB(255, 226, 172):Lerp(tom, k % 2 * 0.3), M.Neon).CastShadow = false
		parte(pai, "Andar", Vector3.new(8.3 * s, 0.3 * s, 8.3 * s), cf * CFrame.new(0, h * (0.16 + k * 0.17) + 0.55 * s, 0), Color3.fromRGB(70, 76, 104), M.Metal).CastShadow = false
	end
	for a = 0, 3 do -- quinas acesas
		local q = cf * CFrame.Angles(0, a * math.pi / 2, 0)
		parte(pai, "Quina", Vector3.new(0.28 * s, h, 0.28 * s), q * CFrame.new(4.05 * s, h / 2, 4.05 * s), tom, M.Neon).CastShadow = false
	end
	parte(pai, "Topo", Vector3.new(5.4, 2.4, 5.4) * s, cf * CFrame.new(0, h + 1.2 * s, 0), Color3.fromRGB(62, 68, 96), M.Metal)
	coluna(pai, "Metal", 6 * s, 0.35 * s, cf * CFrame.new(0, h + 5 * s, 0), Color3.fromRGB(170, 176, 196))
	bola(pai, "Farolete", 0.9 * s, cf * CFrame.new(0, h + 8.2 * s, 0), cor, M.Neon)
	parte(pai, "Letreiro", Vector3.new(0.4, 7, 2.6) * s, cf * CFrame.new(4.4 * s, h * 0.55, 4.6 * s), tom:Lerp(BRANCO, 0.25), M.Neon)
end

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
	t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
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

-- torre redonda de pedra com telhado pontudo e janelas acesas
local function torre(pai: Instance, cf: CFrame, l: number, h: number, cor: Color3, teto: Color3, janela: Color3)
	coluna(pai, "Torre", h, l, cf * CFrame.new(0, h / 2, 0), cor)
	coluna(pai, "Topo", l * 0.3, l * 1.22, cf * CFrame.new(0, h, 0), cor:Lerp(BRANCO, 0.15))
	cone(pai, "Telhado", l * 1.3, l * 1.7, cf * CFrame.new(0, h + l * 0.15, 0), teto, 7)
	bola(pai, "Metal", l * 0.16, cf * CFrame.new(0, h + l * 1.9, 0), OURO)
	for k = 1, 2 do
		parte(pai, "Janela", Vector3.new(l * 0.2, l * 0.42, 0.4), cf * CFrame.new(0, h * (0.2 + k * 0.27), l / 2), janela, M.Neon)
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
		for k = 0, 6 do
			coluna(pai, "Moinho", 5.1 * s, (15 - k * 1.1) * s, cf * CFrame.new(-20 * s, (2.5 + k * 5) * s, 0), rgb(240, 232, 214))
		end
		cone(pai, "Telhado", 11 * s, 9 * s, cf * CFrame.new(-20 * s, 35 * s, 0), rgb(150, 74, 58), 6)
		parte(pai, "Porta", Vector3.new(4, 7, 1) * s, cf * CFrame.new(-20 * s, 3.5 * s, 7.2 * s), rgb(96, 66, 44), LISO)
		local eixo = cf * CFrame.new(-20 * s, 31 * s, 6.5 * s)
		local helice = vivo(pai, "gira", eixo, 0.6)
		parte(helice, "Eixo", Vector3.new(3, 3, 3) * s, eixo, OURO, LISO)
		for k = 0, 3 do
			local pa = eixo * CFrame.Angles(0, 0, k * math.pi / 2 + 0.4) * CFrame.new(0, 11 * s, 1.4 * s)
			parte(helice, "Pa", Vector3.new(1, 20, 0.8) * s, pa, rgb(140, 85, 50), LISO)
			parte(helice, "Pa", Vector3.new(4, 15, 0.5) * s, pa * CFrame.new(2 * s, 1.5 * s, 0), BRANCO, LISO)
		end
		for k, cor in { rgb(238, 220, 180), rgb(206, 220, 226), rgb(232, 206, 196) } do
			local casa = cf * CFrame.new((-2 + k * 13) * s, 0, (k % 2) * 5 * s)
			parte(pai, "Casa", Vector3.new(9, 8, 8) * s, casa * CFrame.new(0, 4 * s, 0), cor, LISO)
			telhado(pai, 12 * s, 5 * s, 10 * s, casa * CFrame.new(0, 8 * s, 0), rgb(166, 84, 64))
			parte(pai, "Pilar", Vector3.new(1.8, 5, 1.8) * s, casa * CFrame.new(3 * s, 11 * s, -2 * s), rgb(150, 142, 134), LISO)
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
				p.Transparency = 0.84
				p.CastShadow = false
			end
		end
	end,
	function(pai, cf, s) -- árvore-mãe com casinhas e pontes
		for k = 0, 6 do
			coluna(pai, "Tronco", 8.6 * s, (17 - k * 1.3) * s, cf * CFrame.new(math.sin(k) * 0.8 * s, (4 + k * 8) * s, 0) * CFrame.Angles(math.sin(k * 1.3) * 0.05, 0, math.cos(k * 1.7) * 0.05), rgb(108, 78, 54))
		end
		for k = 0, 5 do
			local a = k * math.pi / 3
			local lado = cf * CFrame.Angles(0, a, 0)
			coluna(pai, "Raiz", 20 * s, 4.6 * s, lado * CFrame.new(0, 2.4 * s, -11 * s) * CFrame.Angles(-1.2, 0, 0), rgb(100, 72, 50))
			coluna(pai, "Tronco", 26 * s, 4 * s, lado * CFrame.new(0, 51 * s, -11 * s) * CFrame.Angles(-0.95, 0, 0), rgb(108, 78, 54))
			bola(pai, "Copa", (27 + k % 2 * 5) * s, lado * CFrame.new(0, (58 + k % 2 * 6) * s, -21 * s), rgb(74, 122, 54):Lerp(rgb(110, 150, 66), k % 3 * 0.35))
			bola(pai, "Copa", 19 * s, lado * CFrame.Angles(0, 0.5, 0) * CFrame.new(0, (72 + k % 2 * 3) * s, -13 * s), rgb(96, 144, 62):Lerp(rgb(74, 122, 54), k % 2))
			varal(pai, (lado * CFrame.new(0, 46 * s, -30 * s)).Position, (lado * CFrame.Angles(0, math.pi / 3, 0) * CFrame.new(0, 46 * s, -30 * s)).Position, 6, 1.3 * s)
		end
		bola(pai, "Copa", 34 * s, cf * CFrame.new(0, 74 * s, 0), rgb(104, 152, 64))
		for k = 0, 2 do -- casas na árvore
			local casa = cf * CFrame.Angles(0, -0.9 + k * 0.9, 0) * CFrame.new(0, (17 + k % 2 * 13) * s, 12 * s)
			parte(pai, "Plataforma", Vector3.new(13, 1.2, 10) * s, casa, rgb(190, 130, 75), LISO)
			parte(pai, "Casa", Vector3.new(8, 7, 6) * s, casa * CFrame.new(0, 4 * s, -1 * s), rgb(235, 180, 110), LISO)
			parte(pai, "Janela", Vector3.new(3, 3, 0.6) * s, casa * CFrame.new(0, 4.2 * s, 2 * s), rgb(255, 235, 120), M.Neon)
			telhado(pai, 11 * s, 4.6 * s, 8 * s, casa * CFrame.new(0, 7.4 * s, -1 * s), rgb(140, 76, 56))
		end
	end,
	function(pai, cf, s) -- farol, castelo de areia e barcos
		for k = 0, 6 do
			local l = (14 - k * 1.1) * s
			parte(pai, "Farol", Vector3.new(7 * s, l, l), cf * CFrame.new(-26 * s, (3.5 + k * 7) * s, 0) * DEITADO, if k % 2 == 0 then rgb(196, 62, 56) else rgb(244, 240, 232), LISO, CIL)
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
		castelo(pai, cf * CFrame.new(18 * s, 0, 0), s * 0.55, rgb(226, 204, 164), rgb(170, 88, 66), rgb(255, 226, 160))
		for k = 0, 2 do
			-- procura um lugar de mar fundo, para o barco não ficar enterrado numa ilha
			local meio, x, z = Config.centro(3), (-150 + k * 150) * s, (-70 - k % 2 * 24) * s
			for _ = 1, 30 do
				local fundo = -99
				for _, q in { { 0, 0 }, { 11, 0 }, { -11, 0 }, { 0, 11 }, { 0, -11 } } do
					fundo = math.max(fundo, (Relevo.altura(3, cf.X - meio.X + x + q[1] * s, cf.Z - meio.Z + z + q[2] * s)))
				end
				if fundo < -8 then
					break
				end
				x, z = x + (k - 0.6) * 9, z - 6
			end
			local b = CFrame.new(cf.X + x, -5.5, cf.Z + z) * CFrame.Angles(0, k * 0.5, 0)
			local barco = vivo(pai, "flutua", b, 0.9)
			parte(barco, "Barco", Vector3.new(16, 4, 6) * s, b * CFrame.new(0, 1.5 * s, 0), ({ rgb(150, 70, 56), rgb(70, 98, 128), rgb(168, 132, 90) })[k + 1], LISO)
			parte(barco, "Mastro", Vector3.new(0.8, 20, 0.8) * s, b * CFrame.new(0, 12 * s, 0), rgb(130, 80, 45), LISO)
			for q = 0, 3 do
				parte(barco, "Vela", Vector3.new(11 - q * 2.6, 3.6, 0.5) * s, b * CFrame.new((6 - q * 1.3) * s, (7 + q * 3.6) * s, 0), BRANCO, LISO)
			end
		end
	end,
	function(pai, cf, s) -- pirâmides com topo de ouro e templo
		for p, q in { { 0, 0, 1 }, { -44, 12, 0.6 }, { 42, 8, 0.7 } } do
			local t = q[3] * s
			for k = 0, 15 do
				local l = (56 - k * 3.45) * t
				parte(pai, "Piramide", Vector3.new(l, 3.1 * t, l), cf * CFrame.new(q[1] * s, (1.5 + k * 3) * t, q[2] * s), if k == 15 then OURO else rgb(222, 184, 126):Lerp(rgb(204, 160, 104), k % 2), if k == 15 then M.Metal else LISO)
			end
			parte(vivo(pai, "roda", cf * CFrame.new(q[1] * s, 56 * t, q[2] * s), 0.8), "Olho", Vector3.new(5, 5, 5) * t, cf * CFrame.new(q[1] * s, 56 * t, q[2] * s) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), rgb(90, 230, 255), M.Neon)
			parte(pai, "Entrada", Vector3.new(9, 11, 2) * t, cf * CFrame.new(q[1] * s, 5.5 * t, q[2] * s + 28 * t), rgb(70, 40, 40), LISO)
		end
		for k = -3, 3 do
			if k ~= 0 then -- alameda de obeliscos
				local o = cf * CFrame.new(k * 9 * s, 0, 36 * s)
				parte(pai, "Obelisco", Vector3.new(3, 18, 3) * s, o * CFrame.new(0, 9 * s, 0), rgb(214, 176, 120), LISO)
				parte(pai, "Ouro", Vector3.new(3.3, 1.2, 3.3) * s, o * CFrame.new(0, 13 * s, 0), rgb(218, 170, 70), M.Metal)
				parte(pai, "Ponta", Vector3.new(2, 2, 2) * s, o * CFrame.new(0, 19 * s, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), OURO, M.Neon)
			end
		end
	end,
	function(pai, cf, s) -- castelo de gelo e bonecos de neve
		castelo(pai, cf, s, rgb(202, 216, 230), rgb(74, 98, 140), rgb(255, 232, 180))
		for k = 0, 7 do
			local a = k * 0.785
			parte(pai, "Cristal", Vector3.new(5, 26 + k % 3 * 9, 5) * s, cf * CFrame.new(math.cos(a) * 40 * s, 9 * s, math.sin(a) * 16 * s) * CFrame.Angles(math.sin(a) * 0.3, a, -math.cos(a) * 0.3), if k % 2 == 0 then rgb(150, 212, 240) else rgb(176, 190, 240), LISO).Reflectance = 0.15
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
		castelo(pai, cf, s, rgb(250, 212, 226), rgb(150, 98, 180), rgb(255, 240, 180))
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
		-- a montanha e os rios de lava são de terreno (veja Relevo); aqui ficam o fogo e a fumaça
		local vz, _, alto = Relevo.vulcao()
		local topo = CFrame.new(Config.centro(7) + Vector3.new(0, alto * 0.8, vz))
		cf = topo * CFrame.new(0, -66 * s, 12 * s)
		local brilho = parte(pai, "Cratera", Vector3.new(2, 20 * s, 20 * s), topo * DEITADO, rgb(255, 150, 50), M.Neon, CIL)
		local luz = Instance.new("PointLight")
		luz.Color, luz.Range, luz.Brightness = rgb(255, 120, 40), 60, 4
		luz.Parent = brilho
		soltar(pai, Vector3.new(15, 1, 15) * s, topo, { Texture = "rbxasset://textures/particles/fire_main.dds", Color = ColorSequence.new(rgb(255, 225, 90), rgb(255, 60, 15)), Size = NumberSequence.new(9 * s, 0), Transparency = SUMIR, Lifetime = NumberRange.new(1, 2.2), Rate = 26, Speed = NumberRange.new(14 * s, 26 * s), SpreadAngle = Vector2.new(14, 14), LightEmission = 0.5, LightInfluence = 0 })
		soltar(pai, Vector3.new(12, 1, 12) * s, topo, { Texture = FUMACA, Color = ColorSequence.new(rgb(120, 60, 60), rgb(60, 45, 60)), Size = NumberSequence.new(12 * s, 34 * s), Transparency = SUMIR, Lifetime = NumberRange.new(5, 8), Rate = 6, Speed = NumberRange.new(12 * s, 18 * s), SpreadAngle = Vector2.new(10, 10), LightInfluence = 0.4 })
		local pedras = vivo(pai, "flutua", topo, 3 * s)
		for k = 0, 11 do -- pedras voando
			local a = k * 2.4
			parte(pedras, "Pedra", Vector3.one * (2.5 + k % 3 * 1.6) * s, cf * CFrame.new(math.cos(a) * (8 + k * 2.4) * s, (76 + k % 5 * 7) * s, (math.sin(a) * (8 + k * 2) - 12) * s) * CFrame.Angles(a, a, 0), if k % 2 == 0 then rgb(255, 120, 30) else rgb(84, 70, 70), if k % 2 == 0 then M.CrackedLava else M.Basalt)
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
	function(pai, cf, s) -- palácio afundado, concha gigante com pérola, baleia e bolhas
		local pedra, claro = rgb(142, 176, 176), rgb(206, 226, 216)
		for k = 0, 2 do
			parte(pai, "Degrau", Vector3.new(74 - k * 6, 2.4, 44 - k * 6) * s, cf * CFrame.new(0, (1 + k * 2.4) * s, 0), pedra:Lerp(BRANCO, k * 0.1), M.Limestone)
		end
		for _, z in { -14, 14 } do
			for k = -3, 3 do
				local c = cf * CFrame.new(k * 9.4 * s, 7 * s, z * s)
				local h = if k == 2 and z > 0 then 11 else 26 -- uma coluna quebrada
				coluna(pai, "Coluna", h * s, 4 * s, c * CFrame.new(0, h / 2 * s, 0), claro, M.Marble)
				coluna(pai, "Coluna", 1.6 * s, 5.6 * s, c * CFrame.new(0, h * s, 0), claro:Lerp(PRETO, 0.08), M.Marble)
				coluna(pai, "Coluna", 1.6 * s, 5.4 * s, c * CFrame.new(0, 0.6 * s, 0), claro:Lerp(PRETO, 0.08), M.Marble)
			end
		end
		parte(pai, "Viga", Vector3.new(66, 4, 36) * s, cf * CFrame.new(0, 35.6 * s, 0), pedra, M.Limestone)
		parte(pai, "Viga", Vector3.new(62, 1.4, 36.6) * s, cf * CFrame.new(0, 35.6 * s, 0), OURO, M.Metal)
		telhado(pai, 68 * s, 13 * s, 38 * s, cf * CFrame.new(0, 37.4 * s, 0), rgb(98, 140, 150))
		for k = 0, 3 do -- cúpulas douradas subindo atrás
			torre(pai, cf * CFrame.new((k - 1.5) * 21 * s, 6 * s, -26 * s), (10 - k % 2 * 2) * s, (46 + k % 2 * 14) * s, claro, rgb(70, 170, 178), rgb(150, 244, 255))
		end
		-- concha aberta com a pérola
		local concha = cf * CFrame.new(0, 8 * s, 27 * s)
		for k = -3, 3 do
			local aba = concha * CFrame.Angles(0, 0, -k * 0.3)
			parte(pai, "Concha", Vector3.new(4.6, 15, 1.6) * s, aba * CFrame.new(0, 7.5 * s, -3 * s) * CFrame.Angles(0.35, 0, 0), rgb(250, 176, 184):Lerp(BRANCO, math.abs(k) % 2 * 0.3), M.Marble)
			parte(pai, "Concha", Vector3.new(4.6, 1.5, 11) * s, concha * CFrame.new(k * 3 * s, -1 * s, 1 * s) * CFrame.Angles(0, -k * 0.12, 0), rgb(246, 196, 200), M.Marble)
		end
		bola(pai, "Perola", 6.6 * s, concha * CFrame.new(0, 3 * s, 0), rgb(255, 246, 240), M.Foil).Reflectance = 0.2
		-- baleia nadando no alto
		local nado = cf * CFrame.new(-30 * s, 86 * s, 20 * s) * CFrame.Angles(0, 1.2, 0)
		local baleia = vivo(pai, "flutua", nado, 6)
		for k = 0, 6 do
			local d = ({ 12, 16, 17.5, 16, 12, 7.5, 4 })[k + 1] * s
			bola(baleia, "Baleia", d, nado * CFrame.new(0, k * 0.3 * s, (k * 7 - 18) * s), rgb(62, 92, 132), LISO)
			if k < 4 then
				bola(baleia, "Baleia", d * 0.92, nado * CFrame.new(0, -1.6 * s, (k * 7 - 18.4) * s), rgb(206, 218, 224), LISO)
			end
		end
		for _, l in { -1, 1 } do
			parte(baleia, "Baleia", Vector3.new(15, 1.2, 5) * s, nado * CFrame.new(l * 13 * s, -4 * s, -8 * s) * CFrame.Angles(0, l * 0.5, l * -0.3), rgb(54, 82, 120), LISO)
			parte(baleia, "Baleia", Vector3.new(11, 1.1, 5) * s, nado * CFrame.new(l * 5 * s, 2.6 * s, 29 * s) * CFrame.Angles(0, l * -0.55, 0), rgb(54, 82, 120), LISO)
			bola(baleia, "Olho", 1.3 * s, nado * CFrame.new(l * 6.4 * s, 0.4 * s, -20 * s), rgb(20, 22, 30))
		end
		for _, l in { -1, 1 } do
			soltar(pai, Vector3.new(6, 1, 6) * s, cf * CFrame.new(l * 34 * s, 6 * s, 12 * s), { Texture = ESTRELA, Color = ColorSequence.new(rgb(222, 248, 255)), Size = NumberSequence.new(1.6 * s, 2.8 * s), Transparency = SUMIR, Lifetime = NumberRange.new(4, 7), Rate = 8, Speed = NumberRange.new(9, 15), SpreadAngle = Vector2.new(8, 8), LightEmission = 0.3, LightInfluence = 0 })
		end
	end,
	function(pai, cf, s) -- centro da cidade: arranha-céus, anel de luz e carros voadores
		local vidro, metal = rgb(40, 46, 74), rgb(86, 92, 122)
		parte(pai, "Praca", Vector3.new(96, 2, 56) * s, cf * CFrame.new(0, 0.6 * s, 0), rgb(76, 80, 104), M.Concrete)
		parte(pai, "Praca", Vector3.new(97, 0.7, 57) * s, cf * CFrame.new(0, 1.1 * s, 0), LUZES_CIDADE[1], M.Neon).CastShadow = false
		for k, q in { { -38, -8, 13, 58 }, { -23, -14, 14, 84 }, { 23, -14, 14, 92 }, { 39, -8, 13, 64 }, { -31, 14, 10, 34 }, { 32, 15, 10, 40 } } do
			local p = cf * CFrame.new(q[1] * s, 0, q[2] * s)
			local l, h, tom = q[3] * s, q[4] * s, LUZES_CIDADE[k % 4 + 1]
			parte(pai, "Predio", Vector3.new(l, h, l), p * CFrame.new(0, h / 2, 0), vidro:Lerp(tom, 0.05), M.Glass).Reflectance = 0.14
			for a = 1, 9 do
				parte(pai, "Andar", Vector3.new(l * 1.015, h * 0.022, l * 1.015), p * CFrame.new(0, h * a / 10, 0), if (a + k) % 3 == 0 then tom else rgb(255, 222, 164), M.Neon).CastShadow = false
			end
			for a = 0, 3 do
				parte(pai, "Quina", Vector3.new(l * 0.05, h, l * 0.05), p * CFrame.Angles(0, a * math.pi / 2, 0) * CFrame.new(l * 0.505, h / 2, l * 0.505), tom, M.Neon).CastShadow = false
			end
			parte(pai, "Topo", Vector3.new(l * 0.7, 5 * s, l * 0.7), p * CFrame.new(0, h + 2.5 * s, 0), metal, M.Metal)
			coluna(pai, "Metal", 15 * s, 0.8 * s, p * CFrame.new(0, h + 12 * s, 0), rgb(180, 186, 204))
		end
		-- torre central com um anel que gira
		coluna(pai, "Predio", 104 * s, 15 * s, cf * CFrame.new(0, 52 * s, -6 * s), vidro, M.Glass).Reflectance = 0.16
		for a = 1, 8 do
			coluna(pai, "Andar", 1.6 * s, 15.3 * s, cf * CFrame.new(0, a * 12 * s, -6 * s), if a % 2 == 0 then LUZES_CIDADE[2] else LUZES_CIDADE[1], M.Neon).CastShadow = false
		end
		coluna(pai, "Topo", 5 * s, 24 * s, cf * CFrame.new(0, 105 * s, -6 * s), metal, M.Metal)
		coluna(pai, "Topo", 1.2 * s, 25 * s, cf * CFrame.new(0, 105 * s, -6 * s), LUZES_CIDADE[3], M.Neon)
		cone(pai, "Metal", 10 * s, 26 * s, cf * CFrame.new(0, 107 * s, -6 * s), metal, 5)
		local eixo = cf * CFrame.new(0, 74 * s, -6 * s)
		local anel = vivo(pai, "roda", eixo, 0.25)
		for k = 0, 19 do
			local a = eixo * CFrame.Angles(0, k / 20 * math.pi * 2, 0)
			parte(anel, "Anel", Vector3.new(5.6, 1.2, 1.6) * s, a * CFrame.new(0, 0, 17 * s), if k % 5 == 0 then LUZES_CIDADE[2] else rgb(120, 128, 160), if k % 5 == 0 then M.Neon else M.Metal)
		end
		-- carros voadores
		for k = 0, 3 do
			local c = cf * CFrame.new((k * 26 - 40) * s, (46 + k % 2 * 24) * s, (26 + k * 3) * s) * CFrame.Angles(0, math.pi / 2, 0)
			local carro = vivo(pai, "deriva", c, 34)
			parte(carro, "Carro", Vector3.new(4, 1.4, 8) * s, c, LUZES_CIDADE[k + 1]:Lerp(PRETO, 0.35), M.Metal)
			parte(carro, "Carro", Vector3.new(3.2, 1.2, 4) * s, c * CFrame.new(0, 1.2 * s, 0.4 * s), rgb(40, 44, 66), M.Glass)
			parte(carro, "Luz", Vector3.new(3.4, 0.4, 0.4) * s, c * CFrame.new(0, 0, -4.1 * s), rgb(255, 244, 210), M.Neon)
			parte(carro, "Luz", Vector3.new(3.4, 0.4, 0.4) * s, c * CFrame.new(0, 0, 4.1 * s), rgb(255, 80, 80), M.Neon)
			parte(carro, "Luz", Vector3.new(3, 0.25, 6) * s, c * CFrame.new(0, -0.85 * s, 0), LUZES_CIDADE[k + 1], M.Neon)
		end
	end,
}

-- balão de ar quente
local function balao(pai: Instance, cf: CFrame, s: number, k: number)
	pai = vivo(pai, "flutua", cf, 4 * s)
	parte(pai, "Balao", Vector3.one * 16 * s, cf, LUZES[k % #LUZES + 1]:Lerp(rgb(150, 120, 110), 0.25), LISO, BOLA)
	parte(pai, "Faixa", Vector3.new(4 * s, 16.1 * s, 16.1 * s), cf * DEITADO, rgb(246, 240, 226), LISO, CIL)
	cone(pai, "Balao", 5 * s, -5 * s, cf * CFrame.new(0, -7 * s, 0), LUZES[k % #LUZES + 1]:Lerp(PRETO, 0.12), 3)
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
	local escuro = Color3.fromRGB(62, 62, 68)
	local t = Config.ACADEMIA_TAM
	parte(pai, "Tablado", Vector3.new(t.X, 1.8, t.Z), cf * CFrame.new(0, -0.7, 0), escuro, LISO)
	-- borda acesa: mostra até onde dá para treinar
	parte(pai, "Borda", Vector3.new(t.X - 1, 0.1, t.Z - 1), cf * CFrame.new(0, 0.25, 0), cor:Lerp(BRANCO, 0.2), M.Neon)
	parte(pai, "Tapete", Vector3.new(t.X - 2, 0.16, t.Z - 2), cf * CFrame.new(0, 0.34, 0), cor:Lerp(escuro, 0.5), LISO)
	for a = 0, 3 do -- quadriculado
		for c = 0, 1 do
			if (a + c) % 2 == 0 then
				parte(pai, "Tapete", Vector3.new(7.9, 0.16, 9.9), cf * CFrame.new((a - 1.5) * 8, 0.46, (c - 0.5) * 10), cor:Lerp(escuro, 0.62), LISO)
			end
		end
	end
	for _, l in { -1, 1 } do
		coluna(pai, "Poste", 17, 0.9, cf * CFrame.new(l * 16, 8.5, 9.8), rgb(128, 92, 62))
		lampada(pai, 1.3, cf * CFrame.new(l * 16, 18, 9.8), 1 + l)
	end
	varal(pai, (cf * CFrame.new(-16, 17, 9.8)).Position, (cf * CFrame.new(16, 17, 9.8)).Position, 8, 1.1)
	for andar = 0, 1 do
		local y, z = 2.2 + andar * 3.6, 7.6 + andar * 1.6
		local prateleira = parte(pai, "Estante", Vector3.new(22, 0.6, 2.6), cf * CFrame.new(0, y, z), rgb(150, 154, 162), LISO)
		prateleira.CanCollide = true
		for _, l in { -1, 1 } do
			parte(pai, "Pe", Vector3.new(0.8, y, 0.8), cf * CFrame.new(l * 10, y / 2, z), escuro, LISO)
		end
		for k = 0, 4 do -- halteres leves, só de enfeite: os de verdade ficam na mão e na vitrine
			local info = Config.halteres[andar * 5 + k * 6 % 5 + k + 6]
			local h = cf * CFrame.new((k - 2) * 4.2, y + 1.25, z) * CFrame.Angles(0, 0.4, 0)
			parte(pai, "Peso", Vector3.new(2, 0.4, 0.4), h, rgb(225, 230, 245), M.Metal, CIL)
			for _, l in { -1, 1 } do
				parte(pai, "Peso", Vector3.new(0.7, 1.9, 1.9), h * CFrame.new(l * 1.05, 0, 0), info.aura:Lerp(escuro, 0.45), M.Rubber, CIL)
			end
		end
	end
	parte(pai, "Banco", Vector3.new(2.6, 0.7, 7), cf * CFrame.new(-12, 2, -4), rgb(70, 46, 40), LISO)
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
			parte(pai, "Numero", Vector3.new(t, 0.12, t), cf * CFrame.new((q % 3 - 1) * t, 0, (q // 3 - 2) * t), cor, M.SmoothPlastic).CastShadow = false
		end
	end
end

---------------------------------------------------------------- cantinhos: um detalhe diferente ao lado de cada pista
-- banco com guarda-sol, lavador de bolas e um balde de bolinhas
local function descanso(pai: Instance, cf: CFrame, cor: Color3)
	local madeira, metal = rgb(150, 108, 70), rgb(196, 200, 208)
	for k = 0, 1 do
		parte(pai, "Banco", Vector3.new(6, 0.3, 0.8), cf * CFrame.new(0, 1.7, k * 0.95 - 0.4), madeira, M.WoodPlanks)
		parte(pai, "Banco", Vector3.new(6, 0.7, 0.25), cf * CFrame.new(0, 2.6 + k * 0.9, 1.2 + k * 0.12), madeira, M.WoodPlanks)
		parte(pai, "Pe", Vector3.new(0.4, 1.7, 2), cf * CFrame.new(k * 4.6 - 2.3, 0.8, 0.2), rgb(60, 60, 68), LISO)
	end
	coluna(pai, "Metal", 9, 0.28, cf * CFrame.new(4.4, 4.4, 0.6), metal)
	for k = 0, 7 do -- gomos do guarda-sol
		parte(pai, "Vela", Vector3.new(2.7, 0.14, 3.6), cf * CFrame.new(4.4, 8.6, 0.6) * CFrame.Angles(0, k * math.pi / 4, 0) * CFrame.Angles(0.3, 0, 0) * CFrame.new(0, 0, -1.8), if k % 2 == 0 then cor else rgb(248, 246, 240), LISO).CastShadow = k % 2 == 0
	end
	coluna(pai, "Balde", 1.5, 1.5, cf * CFrame.new(-4.4, 0.75, 0), cor:Lerp(PRETO, 0.15), M.Metal)
	for k = 0, 4 do
		bola(pai, "Bolinha", 0.55, cf * CFrame.new(-4.4 + math.cos(k * 1.3) * 0.4, 1.6 + k % 2 * 0.2, math.sin(k * 1.3) * 0.4), rgb(250, 250, 250))
	end
end
local cantinhos: { (Instance, CFrame, number) -> () } = {
	function(pai, cf, k) -- Campo: rolos de feno, moinho de vento de jardim e cestinha
		for q = 0, 2 do
			parte(pai, "Feno", Vector3.new(4, 3.4, 3.4), cf * CFrame.new(q % 2 * 4.3 - 2, 1.6 + q // 2 * 2.7, q // 2 * 0.2) * CFrame.Angles(0, q * 0.12, 0), rgb(214, 178, 92), M.Grass, CIL)
		end
		coluna(pai, "Mastro", 5, 0.25, cf * CFrame.new(-6, 2.5, 0), rgb(240, 240, 236))
		local eixo = cf * CFrame.new(-6, 5, 0.4)
		local cata = vivo(pai, "gira", eixo, 1.6)
		for q = 0, 3 do
			parte(cata, "Vela", Vector3.new(0.15, 1.5, 1.5), eixo * CFrame.Angles(0, 0, q * math.pi / 2) * CFrame.new(0.7, 0.7, 0) * CFrame.Angles(0, math.pi / 2, 0), LUZES[(q + k) % #LUZES + 1]:Lerp(BRANCO, 0.2), LISO, Enum.PartType.Wedge)
		end
	end,
	function(pai, cf, k) -- Floresta: tronco caído com cogumelos e lanterna
		parte(pai, "Tronco", Vector3.new(9, 2.8, 2.8), cf * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0.25, 0), MADEIRA, LISO, CIL)
		parte(pai, "Tronco", Vector3.new(9.1, 2, 2), cf * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0.25, 0), rgb(214, 176, 128), M.Wood, CIL)
		for q = 0, 4 do
			local c = cf * CFrame.new(q * 1.9 - 4, 2.4 - q % 2 * 2.3, q % 2 * 2.2)
			coluna(pai, "Caule", 1.2, 0.45, c * CFrame.new(0, 0.6, 0), rgb(240, 230, 210), LISO)
			parte(pai, "Chapeu", Vector3.new(0.6, 1.7, 1.7), c * CFrame.new(0, 1.3, 0) * DEITADO, if (q + k) % 2 == 0 then rgb(206, 62, 50) else rgb(226, 152, 74), LISO, CIL)
			bola(pai, "Chapeu", 1.15, c * CFrame.new(0, 1.45, 0), if (q + k) % 2 == 0 then rgb(214, 72, 58) else rgb(232, 164, 88))
		end
	end,
	function(pai, cf, k) -- Praia: castelinho, prancha e bola
		for q = 0, 3 do
			coluna(pai, "Areia", 2.4 + q % 2, 1.7, cf * CFrame.new(q % 2 * 3 - 1.5, 1.2 + q % 2 * 0.5, q // 2 * 2.6 - 1.3), rgb(232, 206, 150), M.Sand)
			cone(pai, "Areia", 1.9, 1.3, cf * CFrame.new(q % 2 * 3 - 1.5, 2.4 + q % 2, q // 2 * 2.6 - 1.3), rgb(222, 192, 134), 3)
		end
		parte(pai, "Areia", Vector3.new(4.4, 1.8, 4), cf * CFrame.new(0, 0.9, 0), rgb(236, 212, 158), M.Sand)
		parte(pai, "Prancha", Vector3.new(0.35, 8.6, 2), cf * CFrame.new(-5, 3.8, 0) * CFrame.Angles(0, 0, 0.14), LUZES[k % #LUZES + 1]:Lerp(BRANCO, 0.25), LISO)
		parte(pai, "Prancha", Vector3.new(0.4, 8.6, 0.4), cf * CFrame.new(-5, 3.8, 0) * CFrame.Angles(0, 0, 0.14), BRANCO, LISO)
		bola(pai, "BolaPraia", 2.4, cf * CFrame.new(4.8, 1.2, 1.4), rgb(250, 250, 250))
		parte(pai, "BolaPraia", Vector3.new(0.7, 2.44, 2.44), cf * CFrame.new(4.8, 1.2, 1.4) * CFrame.Angles(0, 0.7, 0.4), rgb(236, 84, 84), LISO, CIL)
	end,
	function(pai, cf, k) -- Deserto: caravana com vasos, ossos e tapete
		for q = 0, 2 do
			local v = cf * CFrame.new(q * 2.7 - 3, 0, q % 2 * 1.4)
			bola(pai, "Vaso", 2.6 - q * 0.4, v * CFrame.new(0, 1.2 - q * 0.15, 0), rgb(186, 100, 62):Lerp(rgb(214, 160, 100), q * 0.4), M.Sandstone)
			coluna(pai, "Vaso", 1, 1.2 - q * 0.15, v * CFrame.new(0, 2.6 - q * 0.4, 0), rgb(170, 88, 54), M.Sandstone)
		end
		for q = 0, 3 do -- costelas na areia
			for _, l in { -1, 1 } do
				coluna(pai, "Osso", 3.4 - q * 0.4, 0.35, cf * CFrame.new(5 + l * 1.3, 1.3 - q * 0.15, q * 1.5 - 2) * CFrame.Angles(0, 0, l * 0.42), rgb(240, 230, 206), LISO)
			end
		end
		parte(pai, "Vela", Vector3.new(6.4, 0.14, 4), cf * CFrame.new(-1, 0.24, -3.2) * CFrame.Angles(0, 0.2 + k * 0.05, 0), rgb(164, 52, 56), LISO)
		parte(pai, "Vela", Vector3.new(5, 0.16, 2.8), cf * CFrame.new(-1, 0.26, -3.2) * CFrame.Angles(0, 0.2 + k * 0.05, 0), rgb(232, 180, 88), LISO)
	end,
	function(pai, cf, k) -- Neve: iglu e trenó
		for q = 0, 3 do
			local d = 8.4 * math.cos(q * 0.36)
			coluna(pai, "Neve", 1.4, d, cf * CFrame.new(0, 0.6 + q * 1.3, 0), rgb(236, 243, 252):Lerp(rgb(190, 216, 238), q % 2 * 0.4), M.Snow)
		end
		parte(pai, "Neve", Vector3.new(4, 3, 3), cf * CFrame.new(0, 1.3, 4), rgb(226, 236, 248), M.Snow)
		parte(pai, "Entrada", Vector3.new(2.4, 2.2, 0.3), cf * CFrame.new(0, 1.1, 5.45), rgb(44, 58, 86), LISO)
		for _, l in { -1, 1 } do
			parte(pai, "Metal", Vector3.new(0.25, 0.25, 6), cf * CFrame.new(7 + l, 0.35, 1), rgb(196, 200, 210), LISO)
		end
		parte(pai, "Plataforma", Vector3.new(2.6, 0.35, 5), cf * CFrame.new(7, 1.1, 1), rgb(176, 62, 56), LISO)
		bola(pai, "Presente", 1.6, cf * CFrame.new(7, 2, 1.6), LUZES[k % #LUZES + 1]:Lerp(BRANCO, 0.15))
	end,
	function(pai, cf, k) -- Doces: rosquinha, pirulito e cupcake
		local rosa = rgb(244, 130, 176)
		for q = 0, 11 do
			local a = cf * CFrame.new(-2.4, 2.5, 0) * CFrame.Angles(0, 0, q * math.pi / 6)
			bola(pai, "Rosca", 1.75, a * CFrame.new(1.75, 0, 0), rgb(214, 160, 100), M.Sandstone)
			bola(pai, "Rosca", 1.6, a * CFrame.new(1.75, 0, 0.25), if k % 2 == 0 then rosa else rgb(112, 70, 48))
		end
		coluna(pai, "Copinho", 2.4, 3.2, cf * CFrame.new(3.4, 1.2, 0), rgb(120, 200, 220), M.Fabric)
		for q = 0, 2 do
			bola(pai, "Creme", 3.4 - q * 0.9, cf * CFrame.new(3.4, 2.9 + q * 1.1, 0), rgb(255, 240, 244), M.Snow)
		end
		bola(pai, "Cereja", 1, cf * CFrame.new(3.4, 6.2, 0), rgb(214, 40, 60))
	end,
	function(pai, cf, k) -- Vulcão: poça de lava com pedras e um portalzinho de osso
		parte(pai, "Rocha", Vector3.new(0.9, 6.6, 6.6), cf * CFrame.new(0, 0, 0) * DEITADO, rgb(66, 56, 58), M.Basalt, CIL)
		parte(pai, "Lava", Vector3.new(0.95, 5, 5), cf * CFrame.new(0, 0.05, 0) * DEITADO, rgb(255, 120, 40), M.CrackedLava, CIL)
		for q = 0, 6 do
			parte(pai, "Rocha", Vector3.new(1.9, 1.6 + q % 3 * 0.8, 1.7), cf * CFrame.Angles(0, q * 0.9 + k, 0) * CFrame.new(3.4, 0.5, 0) * CFrame.Angles(q, q * 0.7, 0.3), rgb(92, 78, 78), M.Basalt)
		end
		soltar(pai, Vector3.new(4, 0.4, 4), cf * CFrame.new(0, 0.8, 0), { Texture = ESTRELA, Color = ColorSequence.new(rgb(255, 180, 80), rgb(255, 80, 30)), Size = NumberSequence.new(0.5, 0), Lifetime = NumberRange.new(1, 2.2), Rate = 6, Speed = NumberRange.new(2, 5), LightEmission = 0.5, LightInfluence = 0 })
	end,
	function(pai, cf, k) -- Espaço: robô explorador com antena
		local branco, metal = rgb(226, 228, 238), rgb(120, 122, 140)
		parte(pai, "Metal", Vector3.new(4, 1.6, 5.6), cf * CFrame.new(0, 2.2, 0), branco, LISO)
		for q = 0, 5 do
			parte(pai, "Pneu", Vector3.new(0.9, 1.9, 1.9), cf * CFrame.new((q % 2 * 2 - 1) * 2.4, 0.95, q // 2 * 2.2 - 2.2), rgb(54, 52, 66), LISO, CIL)
		end
		coluna(pai, "Metal", 2.4, 0.4, cf * CFrame.new(0, 4.2, -1.6), metal)
		parte(pai, "Metal", Vector3.new(1.9, 1.1, 1), cf * CFrame.new(0, 5.6, -1.6), branco, LISO)
		for _, l in { -1, 1 } do
			bola(pai, "Lente", 0.55, cf * CFrame.new(l * 0.5, 5.6, -2.15), rgb(110, 230, 255), M.Neon)
			parte(pai, "Vidro", Vector3.new(3.4, 0.15, 3.6), cf * CFrame.new(l * 3.8, 3.4, 0.8) * CFrame.Angles(0, 0, l * 0.25), rgb(46, 66, 130), M.Glass)
		end
		local prato = cf * CFrame.new(1, 4.6, 1.8)
		local antena = vivo(pai, "roda", prato, 0.5)
		parte(antena, "Metal", Vector3.new(0.4, 2.8, 2.8), prato * CFrame.Angles(0, k, 0.7), branco, LISO, CIL)
		bola(antena, "Lente", 0.6, prato * CFrame.Angles(0, k, 0.7) * CFrame.new(1.2, 0, 0), rgb(255, 130, 90), M.Neon)
	end,
	function(pai, cf, k) -- Submarino: baú de tesouro, âncora e estrela-do-mar
		parte(pai, "Plataforma", Vector3.new(5, 2.6, 3.2), cf * CFrame.new(0, 1.2, 0), rgb(124, 82, 52), LISO)
		parte(pai, "Plataforma", Vector3.new(5, 3.2, 3.2), cf * CFrame.new(0, 3.3, -1.7) * CFrame.Angles(-0.9, 0, 0), rgb(124, 82, 52), LISO, CIL)
		for q = -1, 1 do
			parte(pai, "Metal", Vector3.new(0.5, 2.7, 3.3), cf * CFrame.new(q * 2, 1.2, 0), OURO, LISO)
		end
		for q = 0, 8 do
			bola(pai, "Ouro", 0.9, cf * CFrame.new(math.cos(q * 2.4) * q * 0.24, 2.6, math.sin(q * 2.4) * q * 0.14), if q % 4 == 0 then rgb(226, 74, 96) else OURO, M.Foil)
		end
		coluna(pai, "Metal", 6, 0.7, cf * CFrame.new(6, 3, 0) * CFrame.Angles(0, 0, 0.3), rgb(96, 104, 116))
		for _, l in { -1, 1 } do
			parte(pai, "Metal", Vector3.new(3, 0.8, 0.8), cf * CFrame.new(6.9 + l * 1.3, 0.7, 0) * CFrame.Angles(0, 0, 0.3 + l * 0.6), rgb(96, 104, 116), LISO)
		end
		soltar(pai, Vector3.new(3, 0.4, 2), cf * CFrame.new(0, 3, 0), { Texture = ESTRELA, Color = ColorSequence.new(rgb(222, 248, 255)), Size = NumberSequence.new(0.4, 0.8), Transparency = SUMIR, Lifetime = NumberRange.new(2, 4), Rate = 5, Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(10, 10), LightEmission = 0.3, LightInfluence = 0 })
		local _ = k
	end,
	function(pai, cf, k) -- Cidade: máquina de bebidas, moto e placa acesa
		local tom = LUZES_CIDADE[k % 4 + 1]
		parte(pai, "Maquina", Vector3.new(3.4, 6.6, 2.6), cf * CFrame.new(-2.6, 3.3, 0), rgb(54, 60, 92), M.Metal)
		parte(pai, "Maquina", Vector3.new(2.6, 3.4, 0.2), cf * CFrame.new(-2.8, 4.2, 1.32), tom:Lerp(BRANCO, 0.4), M.Neon)
		for q = 0, 5 do
			coluna(pai, "Lata", 0.8, 0.45, cf * CFrame.new(-3.6 + q % 3 * 0.8, 3.7 + q // 3 * 1.2, 1.5), LUZES[q % #LUZES + 1], M.Metal)
		end
		parte(pai, "Maquina", Vector3.new(2.2, 0.7, 0.2), cf * CFrame.new(-2.6, 1.1, 1.32), rgb(20, 22, 34), LISO)
		for _, z in { -1.9, 1.9 } do -- moto com aros acesos
			parte(pai, "Pneu", Vector3.new(0.6, 2.3, 2.3), cf * CFrame.new(3.4, 1.15, z), rgb(36, 36, 46), LISO, CIL)
			parte(pai, "Luz", Vector3.new(0.66, 1.5, 1.5), cf * CFrame.new(3.4, 1.15, z), tom, M.Neon, CIL)
		end
		parte(pai, "Metal", Vector3.new(0.9, 1, 3.4), cf * CFrame.new(3.4, 2, 0), tom:Lerp(PRETO, 0.35), LISO)
		parte(pai, "Banco", Vector3.new(0.9, 0.4, 1.8), cf * CFrame.new(3.4, 2.7, 0.7), rgb(34, 34, 42), LISO)
		parte(pai, "Metal", Vector3.new(2.2, 0.25, 0.25), cf * CFrame.new(3.4, 3.2, -1.4), rgb(190, 194, 208), LISO)
	end,
}

-- cor do gramado aparado de cada bioma (caminho, greens e saída)
local GRAMADO = { rgb(104, 150, 68), rgb(92, 142, 66), rgb(112, 156, 76), rgb(122, 156, 76), rgb(198, 220, 236), rgb(255, 214, 232), rgb(142, 122, 112), rgb(158, 148, 200), rgb(116, 186, 160), rgb(92, 100, 132) }
local FLORES = { rgb(250, 250, 244), rgb(246, 206, 92), rgb(226, 96, 108), rgb(178, 130, 206), rgb(244, 170, 190) }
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
			parte(m, "Cerca", Vector3.new(1, 5.8, 1), e * CFrame.new(0, 1.5, 0), rgb(240, 236, 228), LISO)
			parte(m, "Cerca", Vector3.new(1.3, 0.35, 1.3), e * CFrame.new(0, 4.5, 0), cor:Lerp(rgb(150, 130, 110), 0.25), LISO)
			if k < 8 then
				local passo = (longe * 1.1 + 44) / 8
				for q = 0, 1 do
					parte(m, "Cerca", Vector3.new(0.3, 0.6, passo), e * CFrame.new(0, 1.5 + q * 1.8, -passo / 2), rgb(236, 230, 220), LISO).CastShadow = false
				end
				-- moita com flores no pé da cerca, uma de cada lado
				local q = k % 2
				local fl = e * CFrame.new(1.7 - q * 3.4, 0, -passo * (0.3 + q * 0.4)) * CFrame.Angles(0, k * 2 + v, 0)
				local verde = if lava then rgb(98, 78, 72) elseif i == 5 then rgb(214, 226, 234) elseif i == 8 then rgb(112, 92, 170) elseif i == 9 then rgb(58, 138, 118) elseif i == 10 then rgb(70, 90, 128) elseif i == 6 then rgb(150, 190, 120) elseif i == 4 then rgb(126, 132, 78) else rgb(78, 122, 56)
				for r = 0, 2 do
					bola(m, "Folhagem", 3 - r * 0.65, fl * CFrame.new(math.cos(r * 2.3) * r * 0.85, 0.75 - r * 0.12, math.sin(r * 2.3) * r * 0.85), verde:Lerp(if r == 1 then PRETO else BRANCO, r * 0.05), if i == 5 then M.Snow elseif lava then M.Rock else nil)
				end
				bola(m, "Flor", 0.5, fl * CFrame.new(-0.4, 2, 0.5), FLORES[(k + v) % #FLORES + 1]).CastShadow = false
			end
		end
	end
	-- lagos com margem de pedra
	for k, l in info.lagos do
		local p = tee + l.pos
		-- dois círculos juntos dão uma margem irregular, de pedrinhas molhadas
		local giro = k * 1.9 + v
		local p2 = p + Vector3.new(math.cos(giro), 0, math.sin(giro)) * l.raio * 0.62
		local beira = info.chao:Lerp(rgb(126, 112, 92), 0.55)
		for q, c in { { p2, 0.68, 0.36 }, { p, 1, 0.6 } } :: { any } do
			parte(m, "Margem", Vector3.new(c[3], l.raio * 2.25 * c[2], l.raio * 2.25 * c[2]), CFrame.new(c[1]) * DEITADO, beira, LISO, CIL).CastShadow = false
			local a = parte(m, "Agua", Vector3.new(if q == 1 and (lava or i == 5) then 0.9 else 1.12, l.raio * 1.98 * c[2], l.raio * 1.98 * c[2]), CFrame.new(c[1]) * DEITADO, if lava then agua else agua:Lerp(rgb(22, 52, 60), if i == 5 or i == 6 then 0 else 0.35), if lava then M.CrackedLava elseif i == 5 then M.Ice else M.SmoothPlastic, CIL)
			a.Reflectance = if lava then 0 elseif i == 6 then 0.12 else 0.42
			a.CastShadow = false
		end
		for q = 0, 5 do
			local g = q / 6 * math.pi * 2 + k
			local t = 0.8 + (q * 5 % 6) * 0.22
			parte(m, "Pedra", Vector3.new(t * 1.3, t, t * 1.1), CFrame.new(p + Vector3.new(math.cos(g) * l.raio * 1.08, 0.25, math.sin(g) * l.raio * 1.08)) * CFrame.Angles(g, g * 2, 0.3), rgb(140, 136, 130):Lerp(info.chao, 0.15):Lerp(PRETO, q % 3 * 0.1), LISO)
		end
		if i <= 3 then -- taboas na beira da água
			for q = 0, 3 do
				local n = CFrame.new(p - (p2 - p).Unit * l.raio * 0.98 + Vector3.new(q % 2 * 0.9, 0, q * 0.8 - 1.2)) * CFrame.Angles(math.sin(q * 2) * 0.1, q, math.cos(q * 3) * 0.1)
				local h = 3.4 + q % 3 * 0.8
				parte(m, "Taboa", Vector3.new(0.12, h, 0.3), n * CFrame.new(0, h / 2, 0), rgb(104, 136, 62), LISO, Enum.PartType.Wedge).CastShadow = false
				coluna(m, "Taboa", 0.9, 0.3, n * CFrame.new(0.25, h - 0.2, 0), rgb(98, 64, 40), M.Fabric)
			end
		end
		for q = 0, if i == 5 or i == 7 then -1 else 1 do -- vitórias-régias com flor
			local n = CFrame.new(p + Vector3.new(math.cos(q * 2.6 + k) * l.raio * 0.5, 0.64, math.sin(q * 2.6 + k) * l.raio * 0.5))
			parte(m, "Folha", Vector3.new(0.12, 2, 2), n * DEITADO, rgb(76, 122, 62), LISO, CIL)
			bola(m, "Flor", 0.6, n * CFrame.new(0, 0.2, 0), FLORES[(q + k) % #FLORES + 1])
		end
	end
	-- caminho da saída até o buraco dourado, com lanternas dos dois lados
	local ouro = info.buracos[3]
	local ida = ouro.pos.Unit
	local comeco, fim = 10, ouro.pos.Magnitude - ouro.raio
	local reto = CFrame.lookAt(tee + ida * ((comeco + fim) / 2), tee + ouro.pos)
	-- camadas do chão: uma fica pelo menos 0.1 acima da outra; mais perto que isso elas piscam de longe
	parte(m, "Beira", Vector3.new(17.6, 1.4, fim - comeco), reto * CFrame.new(0, -0.58, 0), GRAMADO[i]:Lerp(PRETO, 0.14), LISO).CastShadow = false
	for k = 1, 9 do
		local passo = (fim - comeco) / 9
		parte(m, "Caminho", Vector3.new(16, 0.1, passo), reto * CFrame.new(0, 0.19, passo * (k - 5)), GRAMADO[i]:Lerp(BRANCO, if k % 2 == 0 then 0.12 else 0), LISO).CastShadow = false
	end
	if i == 10 then -- na cidade, a pista tem linhas acesas nos dois lados
		for l = -1, 1, 2 do
			parte(m, "Risca", Vector3.new(0.35, 0.1, math.abs(fim - comeco) - 2), reto * CFrame.new(l * 7.6, 0.24, 0), LUZES_CIDADE[(v + (l + 1) // 2) % 4 + 1], M.Neon).CastShadow = false
		end
	end
	for k = 0, 2 do
		local z = (fim - comeco) * (k / 2.4 - 0.42)
		for _, l in { -1, 1 } do
			local pe = reto * CFrame.new(l * 10, 0, z)
			local livre = true
			for _, b in info.buracos do
				livre = livre and (tee + b.pos - pe.Position).Magnitude > b.raio * 1.12
			end
			if livre then
				coluna(m, "Lanterna", 5.4, 0.35, pe * CFrame.new(0, 1.3, 0), rgb(56, 56, 62))
				coluna(m, "Lanterna", 0.25, 1.5, pe * CFrame.new(0, 5.1, 0), rgb(56, 56, 62))
				lampada(m, 1.05, pe * CFrame.new(0, 4.5, 0), 1)
			end
		end
	end
	-- bancas de areia ao lado dos buracos (só enfeite)
	for _, b in info.areias do
		local p = tee + b.pos
		local areia = if lava then rgb(74, 66, 66) elseif i == 5 then rgb(196, 222, 240) elseif i == 6 then rgb(255, 240, 200) elseif i == 8 then rgb(206, 198, 226) elseif i == 9 then rgb(232, 224, 190) elseif i == 10 then rgb(150, 156, 186) elseif i == 3 or i == 4 then rgb(248, 232, 196) else rgb(232, 216, 172)
		for q = 0, 2 do -- três círculos juntos: contorno curvo, como nos campos de verdade
			local a = q * 2.1 + b.pos.X * 0.37
			local d = b.raio * (2 - q * 0.35)
			local lugar = CFrame.new(p + Vector3.new(math.cos(a), 0, math.sin(a)) * b.raio * (0.25 + q * 0.25)) * DEITADO
			if q < 2 then
				parte(m, "Beira", Vector3.new(0.22 + q * 0.02, d * 1.16, d * 1.16), lugar, GRAMADO[i]:Lerp(PRETO, 0.22), LISO, CIL).CastShadow = false
			end
			parte(m, "Areia", Vector3.new(0.46 + q * 0.2, d, d), lugar, areia, if i == 5 or i == 6 then M.Snow else M.Sand, CIL).CastShadow = false
		end
	end
	-- buracos: green, copo, bandeira e, só na tela do dono da pista, a seta e o facho de luz
	local marcas = Instance.new("Model")
	marcas.Name = "Marcas"
	marcas:SetAttribute("Vaga", v)
	marcas.Parent = m
	for k, b in info.buracos do
		local p = tee + b.pos
		local corB = if b.dourado then rgb(255, 200, 40) else ({ rgb(70, 170, 255), rgb(255, 80, 90) })[k]
		local t = 1 + longe / 260
		-- alvo colorido: o tamanho é exatamente onde a bola entra
		for q, a in { { 2.3, GRAMADO[i]:Lerp(PRETO, 0.16) }, { 2.04, corB:Lerp(BRANCO, 0.12) }, { 1.93, GRAMADO[i]:Lerp(BRANCO, 0.14) } } do
			parte(m, "Green", Vector3.new(if q == 1 then 1.7 else 0.1, b.raio * a[1], b.raio * a[1]), CFrame.new(p + Vector3.new(0, if q == 1 then -0.49 else 0.19 + q * 0.12, 0)) * DEITADO, a[2] :: Color3, if q == 2 then M.Carpet else LISO, CIL).CastShadow = false
		end
		-- seta que flutua em cima do buraco
		local seta = vivo(marcas, "flutua", CFrame.new(p + Vector3.new(0, 25 * t, 0)), 1.6)
		for _, l in { -1, 1 } do -- ponta para baixo, de duas cunhas
			parte(seta, "Seta", Vector3.new(0.5 * t, 2.6 * t, 2 * t), CFrame.new(p + Vector3.new(l * t, 24.4 * t, 0)) * CFrame.Angles(0, l * math.pi / 2, 0) * CFrame.Angles(math.pi, 0, 0), corB:Lerp(BRANCO, 0.15), M.Neon, Enum.PartType.Wedge)
		end
		parte(seta, "Seta", Vector3.new(1.5 * t, 2 * t, 0.5 * t), CFrame.new(p + Vector3.new(0, 26.6 * t, 0)), corB:Lerp(BRANCO, 0.15), M.Neon)
		parte(m, "Copo", Vector3.new(0.12, 5.4 * t, 5.4 * t), CFrame.new(p + Vector3.new(0, 0.64, 0)) * DEITADO, BRANCO, LISO, CIL)
		parte(m, "Copo", Vector3.new(0.12, 4.6 * t, 4.6 * t), CFrame.new(p + Vector3.new(0, 0.74, 0)) * DEITADO, rgb(15, 15, 20), LISO, CIL)
		parte(m, "Mastro", Vector3.new(16 * t, 0.32 * t, 0.32 * t), CFrame.new(p + Vector3.new(0, 8 * t, 0)) * DEITADO, BRANCO, LISO, CIL)
		-- bandeira de pano: quatro tiras que ondulam com o vento (veja cliente/Vida)
		local pano = vivo(m, "pano", CFrame.new(p + Vector3.new(0.16 * t, 13.7 * t, 0)), 1)
		for q = 1, 4 do
			parte(pano, "Tira" .. q, Vector3.new(1.62 * t, 4.1 * t, 0.12), CFrame.new(p + Vector3.new((0.16 + (q - 0.5) * 1.55) * t, 13.7 * t, 0)), corB:Lerp(PRETO, 0.04), M.Fabric)
		end
		if b.dourado then
			soltar(marcas, Vector3.new(b.raio * 1.6, 0.4, b.raio * 1.6), CFrame.new(p + Vector3.new(0, 0.6, 0)), { Texture = ESTRELA, Color = ColorSequence.new(corB:Lerp(BRANCO, 0.35)), Size = NumberSequence.new(1.1, 0), Lifetime = NumberRange.new(1.2, 2.6), Rate = 12, Speed = NumberRange.new(4, 9), LightEmission = 0.5, LightInfluence = 0 })
		end
		local facho = parte(marcas, "Facho", Vector3.new(90, 1.5 * t, 1.5 * t), CFrame.new(p + Vector3.new(0, 45, 0)) * DEITADO, corB, M.Neon, CIL)
		facho.Transparency = 0.9
		facho.CastShadow = false
		placa(marcas, (if b.dourado then "DOURADO  " else "") .. "x" .. b.premio, CFrame.new(p + Vector3.new(0, 19 * t, 0)), corB, 240)
	end
	-- saída: grama bem baixa, com uma linha pintada na cor da pista
	parte(m, "Saida", Vector3.new(15.4, 1.6, 27), CFrame.new(tee + Vector3.new(0, -0.6, 1)), GRAMADO[i]:Lerp(PRETO, 0.16), LISO)
	parte(m, "Pintura", Vector3.new(13, 0.3, 24.6), CFrame.new(tee + Vector3.new(0, 0.15, 1)), cor:Lerp(BRANCO, 0.15), M.SmoothPlastic)
	parte(m, "Saida", Vector3.new(12.3, 0.3, 23.9), CFrame.new(tee + Vector3.new(0, 0.25, 1)), GRAMADO[i]:Lerp(BRANCO, 0.1), LISO)
	parte(m, "Tapete", Vector3.new(6, 0.3, 6), CFrame.new(tee + Vector3.new(0, 0.35, 0.6)), rgb(74, 112, 66), M.Carpet)
	numero(m, CFrame.new(tee + Vector3.new(0, 0.47, -7.4)), v, 0.75, BRANCO)
	carrinho(m, CFrame.new(tee + Vector3.new(29, 0, 40)) * CFrame.Angles(0, 0.5, 0), cor:Lerp(rgb(120, 112, 108), 0.2))
	parte(m, "Pino", Vector3.new(0.7, 0.35, 0.35), CFrame.new(tee + Vector3.new(0, 0.6, 0)) * DEITADO, rgb(255, 110, 60), LISO, CIL)
	academia(m, CFrame.new(tee + Config.ACADEMIA), cor)
	-- cantinhos dos lados da saída
	descanso(m, CFrame.new(tee + Vector3.new(27, 0, -5)) * CFrame.Angles(0, 1.3, 0), cor)
	cantinhos[i](m, CFrame.new(tee + Vector3.new(-27.5, 0, -6)) * CFrame.Angles(0, -1.2, 0), v)
	-- plaquinhas com a distância na beirada do caminho
	for _, fracao in { 0.25, 0.6, 0.86 } do
		local p = tee + ida * longe * fracao + Vector3.new(if fracao == 0.6 then -11.5 else 11.5, 0, 0)
		local vago = true
		for _, b in info.buracos do
			vago = vago and (tee + b.pos - p).Magnitude > b.raio * 1.1 + 1
		end
		if vago then
			coluna(m, "Mastro", 2.6, 0.3, CFrame.new(p + Vector3.new(0, 1.2, 0)), rgb(236, 232, 224))
			local chapa = parte(m, "Metros", Vector3.new(3.6, 1.8, 0.3), CFrame.new(p + Vector3.new(0, 3, 0)), cor:Lerp(rgb(40, 44, 54), 0.55), M.Wood)
			local g = Instance.new("SurfaceGui")
			g.Face, g.CanvasSize, g.LightInfluence = Enum.NormalId.Back, Vector2.new(180, 90), 0.6
			local t = Instance.new("TextLabel")
			t.Size, t.BackgroundTransparency, t.TextScaled = UDim2.fromScale(1, 1), 1, true
			t.Text, t.TextColor3 = math.floor(info.metros * fracao + 0.5) .. " m", BRANCO
			t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
			t.Parent = g
			g.Parent = chapa
		end
	end
	-- marcadores de saída, um de cada lado da bola
	for _, l in { -1, 1 } do
		coluna(m, "Metal", 0.9, 0.22, CFrame.new(tee + Vector3.new(l * 5.2, 0.7, -2.4)), rgb(190, 192, 198))
		bola(m, "Marcador", 1.15, CFrame.new(tee + Vector3.new(l * 5.2, 1.45, -2.4)), cor, M.SmoothPlastic).Reflectance = 0.12
	end
end

-- árvores das encostas: { 1 = pinheiro / 2 = copa redonda, cor, quantas }
local MATA = { { 2, rgb(78, 120, 56), 64 }, { 1, rgb(62, 104, 60), 130 }, { 2, rgb(96, 142, 66), 36 }, nil :: any, { 1, rgb(74, 108, 94), 110 } } :: { any }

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
		for _, l in info.areias do
			if (l.pos - q).Magnitude < l.raio * 2 then
				return false
			end
		end
		for _, l in info.lagos do
			if (l.pos - q).Magnitude < l.raio * 1.75 then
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
				parte(m, "Caule", Vector3.new(0.12, 1.3, 0.12) * t, cf * CFrame.new(0, 0.6 * t, 0), rgb(84, 128, 62), M.Grass).CastShadow = false
				parte(m, "Petala", Vector3.new(0.1, 0.75, 0.75) * t, cf * CFrame.new(0, 1.28 * t, 0) * CFrame.Angles(0.3, 0, 0.2) * DEITADO, FLORES[k // 3 % #FLORES + 1], LISO, Enum.PartType.Cylinder)
				bola(m, "Miolo", 0.26 * t, cf * CFrame.new(0, 1.36 * t, 0), rgb(236, 190, 70))
			else
				for l = 1, 2 do -- folhas finas em leque
					parte(m, "Tufo", Vector3.new(0.13, 1.35 - l * 0.2, 0.45) * t, cf * CFrame.Angles(0, l * 2.6, 0) * CFrame.Angles(0.24, 0, 0) * CFrame.new(0, (0.6 - l * 0.1) * t, 0.12), info.chao:Lerp(if k % 2 == 0 then BRANCO else PRETO, 0.12), M.SmoothPlastic, Enum.PartType.Wedge).CastShadow = false
				end
			end
		end
	end
	-- monumento no alto do morro (o morro e as montanhas são de terreno: veja compartilhado/Relevo)
	local g, monumentoZ, alto = Relevo.monumento(i)
	monumentos[i](m, CFrame.new(centro + Vector3.new(0, alto - 0.6, monumentoZ)), g)
	-- mata subindo as encostas
	local mata = MATA[i]
	for _ = 1, if mata then mata[3] * 6 else 0 do
		if mata[3] <= 0 then
			break
		end
		local x, z = sorte:NextNumber(-larg / 2 - 125, larg / 2 + 125), sorte:NextNumber(meioZ - comp / 2 - 130, 75)
		local h, d = Relevo.altura(i, x, z)
		local queda = math.max(math.abs(Relevo.altura(i, x + 5, z) - h), math.abs(Relevo.altura(i, x, z + 5) - h)) / 5
		local noPlato = math.abs(x) < 72 * g and math.abs(z - monumentoZ) < 60 * g
		if d > 14 and d < 130 and h > 2 and h < 70 and queda < 0.95 and not noPlato then
			mata[3] -= 1
			arvoreLonge(m, CFrame.new(centro + Vector3.new(x, h - 1, z)) * CFrame.Angles(0, x, 0), sorte:NextNumber(1.1, 1.9), mata[1], (mata[2] :: Color3):Lerp(PRETO, sorte:NextNumber(0, 0.16)))
		end
	end
	for k = 0, 5 do
		local l = k % 2 * 2 - 1
		local t = 1 + longe / 600
		if i == 6 or i == 8 or i == 9 then -- ilhas voadoras só nos mundos de fantasia
			ilha(m, CFrame.new(centro + Vector3.new(l * (larg / 2 + sorte:NextNumber(5, 45)), sorte:NextNumber(62, 95) + longe * 0.06, -longe * (0.18 + k * 0.16))) * CFrame.Angles(0, -l * 0.7, 0), t, info, agua)
		end
		if k < 2 and i < 7 then
			balao(m, CFrame.new(centro + Vector3.new(-l * (larg * 0.4 + k * 6), 80 + k * 14 + longe * 0.1, -longe * (0.35 + k * 0.17))), 0.9 + longe / 700, k + i)
		end
	end
	-- faixas de grama cortada, uma ao lado da outra: juntas elas são o piso que se vê (altura 0)
	local comecoZ, fimZ = 63, 57 - comp
	local quantas = math.ceil((comecoZ - fimZ) / (longe / 13))
	local passo = (comecoZ - fimZ) / quantas
	local corte = info.chao:Lerp(info.chao2, 0.45) -- listras suaves, como grama cortada de verdade
	for k = 0, quantas - 1 do
		parte(m, "Gramado", Vector3.new(larg + 6, 1, passo), CFrame.new(centro + Vector3.new(0, -0.5, comecoZ - (k + 0.5) * passo)), if k % 2 == 0 then corte else info.chao, info.material).CastShadow = false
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
	for k = 1, if i == 6 then 9 else 0 do -- nuvens de algodão-doce; nos outros o céu já tem nuvens de verdade
		local p = centro + Vector3.new(sorte:NextNumber(-larg / 2, larg / 2), sorte:NextNumber(100, 140) + longe * 0.25, -k * comp / 9 + 50)
		local nuvem = vivo(m, "deriva", CFrame.new(p), 45)
		for q = -1, 1 do
			bola(nuvem, "Nuvem", 26 - math.abs(q) * 7, CFrame.new(p + Vector3.new(q * 15, -math.abs(q) * 3, q * 3)), rgb(255, 236, 246), M.Snow).CastShadow = false
		end
	end
	-- saída: postes de madeira ligados por luzinhas
	local function p3(x: number, y: number, z: number): Vector3
		return centro + Vector3.new(x, y, z)
	end
	for v = 0, Config.VAGAS do -- postes no começo de cada cerca, ligados por luzinhas
		local x = (v - Config.VAGAS / 2) * Config.LARGURA_PISTA
		poste(m, p3(x, 0, 47), 20, 2)
		if v > 0 then
			varal(m, p3(x - Config.LARGURA_PISTA, 20, 47), p3(x, 20, 47), 7, 1.5)
		end
	end
	-- portal com o nome do bioma
	for _, l in { -1, 1 } do
		parte(m, "Pilar", Vector3.new(6, 26, 6), CFrame.new(p3(l * 19, 13, 53)), rgb(176, 168, 158), LISO)
		parte(m, "Topo", Vector3.new(7.4, 1.4, 7.4), CFrame.new(p3(l * 19, 25.6, 53)), rgb(214, 206, 194), LISO)
		parte(m, "Topo", Vector3.new(7.6, 3.6, 7.6), CFrame.new(p3(l * 19, 0.6, 53)), rgb(200, 192, 180), LISO)
		lampada(m, 2.2, CFrame.new(p3(l * 19, 20, 49)), 1)
	end
	parte(m, "Viga", Vector3.new(48, 8, 4), CFrame.new(p3(0, 30, 53)), rgb(126, 88, 58), LISO)
	for _, y in { 25.8, 34.2 } do
		parte(m, "Viga", Vector3.new(50, 1, 5), CFrame.new(p3(0, y, 53)), rgb(96, 66, 44), LISO)
	end
	soltar(m, Vector3.new(44, 1, 6), CFrame.new(p3(0, 35, 53)), { Texture = ESTRELA, Color = ColorSequence.new(rgb(255, 245, 150), rgb(255, 130, 220)), Size = NumberSequence.new(1.1, 0), Lifetime = NumberRange.new(1, 2.4), Rate = 20, Speed = NumberRange.new(1, 5), SpreadAngle = Vector2.new(60, 60), LightEmission = 0.5, LightInfluence = 0 })
	placa(m, info.nome, CFrame.new(centro + Vector3.new(0, 30.5, 47)), Color3.fromRGB(255, 255, 255))
	m:SetAttribute("Total", #m:GetDescendants()) -- o aparelho do jogador espera chegar tudo (veja cliente/Ambiente)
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
		local chao = parte(pasta, "Bioma" .. i .. "Chao", Vector3.new(larg + 6, 20, comp + 6), CFrame.new(centro + Vector3.new(0, -10.6, meioZ)), info.chao, info.material)
		chao.CanCollide, chao.CanQuery = true, true
		-- onde se pisa: invisível, na altura das faixas
		parede(pasta, Vector3.new(larg + 6, 4, comp + 6), centro + Vector3.new(0, -2, meioZ))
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
