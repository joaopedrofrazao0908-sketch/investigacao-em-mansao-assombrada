-- DESENHOS: ícones de cartoon feitos só com quadros da interface: cores vivas, brilho e contorno preto grosso.
-- Cada peça = { x, y, largura, altura, cor, redondo (0 a 0.5), giro } num quadro de 100 por 100; x e y são o meio dela.
-- Peças com "dentro = true" são detalhes: não ganham contorno.
local Desenhos = {}
local function c(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local PRETO, BRANCO = c(8, 8, 12), c(255, 255, 255)
local OURO, OURO2 = c(255, 205, 45), c(235, 150, 25)
local FERRO, FERRO2 = c(120, 132, 160), c(200, 210, 228)

local ICONES: { [string]: { giro: number?, [number]: any } } = {
	-- cesta de compras
	loja = {
		giro = -5,
		{ 50, 28, 62, 12, c(110, 185, 245), 0.5 }, { 23, 42, 12, 38, c(90, 165, 235), 0.4 }, { 77, 42, 12, 38, c(90, 165, 235), 0.4 },
		{ 50, 70, 60, 42, c(225, 35, 85), 0.18 }, { 50, 52, 80, 17, c(255, 75, 115), 0.4 },
		{ 36, 74, 7, 24, c(165, 15, 60), 0.5, 0, dentro = true }, { 50, 74, 7, 24, c(165, 15, 60), 0.5, 0, dentro = true }, { 64, 74, 7, 24, c(165, 15, 60), 0.5, 0, dentro = true },
		{ 42, 49, 48, 4, c(255, 170, 190), 0.5, 0, dentro = true },
	},
	-- livro
	colecao = {
		giro = -12,
		{ 54, 54, 62, 76, c(25, 75, 185), 0.12 }, { 55, 85, 54, 11, c(240, 240, 250), 0.2 }, { 50, 48, 62, 72, c(60, 135, 250), 0.12 },
		{ 25, 48, 9, 70, c(30, 90, 215), 0.4, 0, dentro = true }, { 56, 32, 34, 7, c(165, 215, 255), 0.5, 0, dentro = true }, { 56, 45, 34, 5, c(115, 180, 255), 0.5, 0, dentro = true },
		{ 56, 66, 16, 16, OURO, 0.5, 0, dentro = true }, { 66, 92, 11, 20, c(240, 45, 75), 0.15 },
	},
	halteres = {
		giro = -24,
		{ 50, 50, 88, 11, FERRO2, 0.5 }, { 12, 50, 11, 34, FERRO, 0.4 }, { 88, 50, 11, 34, FERRO, 0.4 },
		{ 26, 50, 18, 60, c(160, 85, 255), 0.32 }, { 74, 50, 18, 60, c(160, 85, 255), 0.32 },
		{ 22, 42, 5, 34, c(215, 180, 255), 0.5, 0, dentro = true }, { 70, 42, 5, 34, c(215, 180, 255), 0.5, 0, dentro = true },
	},
	-- setas para cima
	melhorias = {
		{ 34, 62, 48, 18, c(35, 175, 75), 0.35, -42 }, { 66, 62, 48, 18, c(35, 175, 75), 0.35, 42 }, { 50, 76, 20, 34, c(35, 175, 75), 0.3 },
		{ 34, 34, 50, 19, c(95, 235, 90), 0.35, -42 }, { 66, 34, 50, 19, c(95, 235, 90), 0.35, 42 },
		{ 34, 30, 30, 4, c(205, 255, 190), 0.5, -42, dentro = true },
	},
	-- planeta
	biomas = {
		{ 50, 50, 82, 82, c(50, 155, 255), 0.5 },
		{ 38, 34, 32, 21, c(80, 215, 85), 0.5, -18, dentro = true }, { 30, 46, 19, 22, c(80, 215, 85), 0.5, 0, dentro = true }, { 64, 60, 32, 26, c(80, 215, 85), 0.5, 20, dentro = true },
		{ 70, 32, 16, 12, c(80, 215, 85), 0.5, 0, dentro = true }, { 40, 74, 17, 11, c(80, 215, 85), 0.5, 0, dentro = true }, { 33, 23, 20, 7, BRANCO, 0.5, -30, dentro = true, claro = 0.35 },
	},
	-- engrenagem
	menu = {
		{ 50, 50, 20, 90, FERRO, 0.25, 0 }, { 50, 50, 20, 90, FERRO, 0.25, 45 }, { 50, 50, 20, 90, FERRO, 0.25, 90 }, { 50, 50, 20, 90, FERRO, 0.25, 135 },
		{ 50, 50, 64, 64, c(150, 162, 190), 0.5, 0, dentro = true }, { 50, 50, 28, 28, PRETO, 0.5, 0, dentro = true }, { 50, 50, 17, 17, c(70, 76, 98), 0.5, 0, dentro = true },
		{ 38, 32, 20, 6, BRANCO, 0.5, -30, dentro = true, claro = 0.3 },
	},
	coroa = {
		{ 20, 47, 25, 25, OURO2, 0.12, 45 }, { 80, 47, 25, 25, OURO2, 0.12, 45 }, { 50, 40, 36, 36, OURO, 0.12, 45 },
		{ 50, 65, 78, 36, OURO, 0.14 }, { 50, 78, 78, 10, OURO2, 0.3, 0, dentro = true },
		{ 18, 28, 13, 13, c(255, 70, 100), 0.5 }, { 82, 28, 13, 13, c(255, 70, 100), 0.5 }, { 50, 13, 15, 15, c(70, 185, 255), 0.5 }, { 50, 62, 16, 16, c(255, 60, 95), 0.5, 45, dentro = true },
	},
	estrela = {
		{ 50, 50, 60, 60, c(255, 175, 30), 0.12, 0 }, { 50, 50, 60, 60, c(255, 175, 30), 0.12, 45 }, { 50, 50, 46, 46, c(255, 230, 90), 0.5, 0, dentro = true },
		{ 41, 48, 7, 14, PRETO, 0.5, 0, dentro = true }, { 59, 48, 7, 14, PRETO, 0.5, 0, dentro = true },
	},
	-- notas de dinheiro
	dinheiro = {
		giro = -14,
		{ 54, 62, 84, 44, c(35, 145, 60), 0.14 }, { 50, 46, 84, 44, c(80, 215, 95), 0.14 }, { 50, 46, 26, 26, c(200, 255, 190), 0.5, 0, dentro = true }, { 50, 46, 8, 16, c(35, 145, 60), 0.4, 0, dentro = true },
		{ 20, 46, 9, 26, c(170, 245, 165), 0.4, 0, dentro = true }, { 80, 46, 9, 26, c(170, 245, 165), 0.4, 0, dentro = true },
	},
	-- raio: força
	forca = {
		{ 47, 30, 26, 50, c(255, 205, 45), 0.14, 26 }, { 51, 49, 56, 17, c(255, 205, 45), 0.2, 0 }, { 51, 71, 20, 50, c(255, 205, 45), 0.2, 26 },
		{ 45, 27, 6, 28, c(255, 248, 190), 0.5, 26, dentro = true },
	},
	-- bandeira de golfe
	bandeira = {
		{ 50, 86, 74, 20, c(70, 200, 80), 0.5 }, { 38, 48, 9, 80, c(240, 240, 250), 0.4 }, { 62, 26, 46, 32, c(255, 65, 80), 0.15 }, { 60, 18, 34, 5, c(255, 165, 170), 0.5, 0, dentro = true },
	},
	perfil = {
		{ 50, 80, 76, 40, c(60, 150, 255), 0.45 }, { 50, 38, 50, 52, c(255, 212, 150), 0.32 },
		{ 40, 37, 7, 13, PRETO, 0.5, 0, dentro = true }, { 60, 37, 7, 13, PRETO, 0.5, 0, dentro = true }, { 50, 52, 20, 5, c(190, 95, 70), 0.5, 0, dentro = true },
	},
	placar = {
		{ 50, 34, 88, 26, OURO2, 0.5 }, { 50, 64, 14, 30, OURO2, 0.2 }, { 50, 36, 54, 54, OURO, 0.3 }, { 50, 85, 54, 17, c(150, 85, 45), 0.25 }, { 36, 34, 7, 32, c(255, 245, 180), 0.5, 0, dentro = true },
	},
	camera = {
		{ 40, 26, 32, 22, FERRO, 0.25 }, { 50, 56, 88, 58, c(95, 105, 135), 0.2 }, { 50, 57, 44, 44, c(225, 232, 245), 0.5, 0, dentro = true }, { 50, 57, 32, 32, c(45, 125, 235), 0.5, 0, dentro = true },
		{ 44, 50, 10, 10, BRANCO, 0.5, 0, dentro = true }, { 82, 38, 9, 9, c(255, 80, 90), 0.5, 0, dentro = true },
	},
	opcoes = {
		{ 50, 24, 86, 13, FERRO2, 0.5 }, { 50, 51, 86, 13, FERRO2, 0.5 }, { 50, 78, 86, 13, FERRO2, 0.5 },
		{ 68, 24, 25, 25, c(80, 215, 95), 0.5 }, { 32, 51, 25, 25, c(255, 165, 45), 0.5 }, { 60, 78, 25, 25, c(255, 80, 120), 0.5 },
	},
}

local function redondo(f: Frame, raio: number)
	local u = Instance.new("UICorner")
	u.CornerRadius = UDim.new(raio, 0)
	u.Parent = f
end

-- desenha o ícone dentro de "pai"; o tamanho é o do quadro quadrado devolvido
function Desenhos.criar(pai: Instance, nome: string, pos: UDim2, lado: number): Frame
	local d = assert(ICONES[nome], "desenho desconhecido: " .. nome)
	local grossura = math.max(2, lado * 0.055)
	local quadro = Instance.new("Frame")
	quadro.Name = "Desenho"
	quadro.AnchorPoint = Vector2.new(0.5, 0.5)
	quadro.Position, quadro.Size = pos, UDim2.fromOffset(lado, lado)
	quadro.BackgroundTransparency, quadro.Active = 1, false
	quadro.Rotation = d.giro or 0
	local function peca(p: any, preta: boolean)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(p[1] / 100, p[2] / 100)
		local sobra = if preta then grossura * 2 else 0
		f.Size = UDim2.fromOffset(p[3] * lado / 100 + sobra, p[4] * lado / 100 + sobra)
		f.Rotation = p[7] or 0
		f.BackgroundColor3 = if preta then PRETO else p[5]
		f.BackgroundTransparency = if preta then 0 else p.claro or 0
		f.BorderSizePixel, f.Active = 0, false
		redondo(f, math.max(p[6] or 0, if preta then 0.16 else 0))
		if not preta and not p.dentro then
			local g = Instance.new("UIGradient")
			g.Rotation = 90 - (p[7] or 0)
			g.Color = ColorSequence.new(BRANCO, c(196, 188, 205))
			g.Parent = f
		end
		f.Parent = quadro
	end
	for _, p in d :: any do -- primeiro o contorno preto de tudo, depois as cores por cima
		if type(p) == "table" and not p.dentro then
			peca(p, true)
		end
	end
	for _, p in d :: any do
		if type(p) == "table" then
			peca(p, false)
		end
	end
	quadro.Parent = pai
	return quadro
end

return Desenhos
