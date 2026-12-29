-- MUNDOS: constrói os campos de golfe de cada bioma por código quando o servidor liga.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Compartilhado.Config)
local Modelos = require(ReplicatedStorage.Compartilhado.Modelos)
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

local LISO = M.SmoothPlastic
local LUZES = { Color3.fromRGB(255, 60, 70), Color3.fromRGB(255, 215, 50), Color3.fromRGB(60, 230, 90), Color3.fromRGB(50, 150, 255), Color3.fromRGB(255, 90, 220) }
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

-- bloco de montar: caixa com pinos quadrados em cima (n x n)
local function bloco(pai: Instance, nome: string, tam: Vector3, cf: CFrame, cor: Color3, n: number?): Part
	local p = parte(pai, nome, tam, cf, cor, LISO)
	local lado = n or 0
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

-- academia: tablado, estantes com todos os halteres e um banco
local function academia(pai: Instance, cf: CFrame)
	local roxo, escuro = Color3.fromRGB(150, 70, 255), Color3.fromRGB(45, 38, 85)
	local t = Config.ACADEMIA_TAM
	parte(pai, "Tablado", Vector3.new(t.X, 0.4, t.Z), cf * CFrame.new(0, 0.2, 0), escuro, LISO)
	-- borda acesa: mostra até onde dá para treinar
	parte(pai, "Borda", Vector3.new(t.X - 1, 0.1, t.Z - 1), cf * CFrame.new(0, 0.43, 0), Color3.fromRGB(255, 190, 40), M.Neon)
	parte(pai, "Tapete", Vector3.new(t.X - 2, 0.16, t.Z - 2), cf * CFrame.new(0, 0.44, 0), roxo, LISO)
	for a = 0, 3 do -- quadriculado
		for c = 0, 2 do
			if (a + c) % 2 == 0 then
				parte(pai, "Tapete", Vector3.new(8.4, 0.16, 7.9), cf * CFrame.new((a - 1.5) * 8.5, 0.46, (c - 1) * 8), roxo:Lerp(PRETO, 0.14), LISO)
			end
		end
	end
	for _, l in { -1, 1 } do
		poste(pai, (cf * CFrame.new(l * 17, 0, 12)).Position, 21, 1.4)
	end
	varal(pai, (cf * CFrame.new(-17, 21, 12)).Position, (cf * CFrame.new(17, 21, 12)).Position, 10, 1.2)
	for andar = 0, 2 do
		local y = 2 + andar * 3.6
		local prateleira = parte(pai, "Estante", Vector3.new(24, 0.6, 3.4), cf * CFrame.new(0, y, 7 + andar * 1.6), Color3.fromRGB(255, 140, 30), LISO)
		prateleira.CanCollide = true
		for _, l in { -1, 1 } do
			parte(pai, "Pe", Vector3.new(0.8, y, 0.8), cf * CFrame.new(l * 11, y / 2, 7 + andar * 1.6), escuro, LISO)
		end
		for k = 1, 5 do
			local h = Modelos.halter(andar * 5 + k)
			h:PivotTo(cf * CFrame.new((3 - k) * 4.6, y + 1.3, 7 + andar * 1.6) * CFrame.Angles(0, 0.35, 0))
			h.Parent = pai
		end
	end
	parte(pai, "Banco", Vector3.new(2.6, 0.7, 7), cf * CFrame.new(-9, 2, -2), Color3.fromRGB(255, 60, 110), LISO)
	for _, l in { -1, 1 } do
		parte(pai, "Pe", Vector3.new(2, 1.8, 0.7), cf * CFrame.new(-9, 0.9, -2 + l * 2.4), escuro, LISO)
	end
	placa(pai, "ACADEMIA - TREINE AQUI", cf * CFrame.new(0, 25, 9), Color3.fromRGB(255, 150, 50))
	local convite = parte(pai, "Convite", Vector3.new(24, 6, 4), cf * CFrame.new(0, 4, 5), roxo, LISO)
	convite.Transparency = 1
	local botao = Instance.new("ProximityPrompt")
	botao.Name = "VerHalteres"
	botao.ActionText = "Ver halteres"
	botao.ObjectText = "Academia"
	botao.MaxActivationDistance = 16
	botao.RequiresLineOfSight = false
	botao.Parent = convite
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
-- morro em degraus, como uma pilha de blocos
		local l1, l2 = sorte:NextNumber(60, 95), sorte:NextNumber(60, 95)
		local corMorro = info.chao:Lerp(PRETO, sorte:NextNumber(0.1, 0.28))
		local base = CFrame.new(centro + dir * t * 1.04 + Vector3.new(0, 0, meioZ))
		for q = 0, 2 do
			local f = 1 - q * 0.28
			bloco(m, "Morro", Vector3.new(l1 * f, h * 0.22, l2 * f), base * CFrame.new(0, h * (0.1 + q * 0.2), 0), corMorro:Lerp(BRANCO, q * 0.09), if q == 2 then 2 else nil)
		end
	end
	-- enfeites, longe dos buracos e do meio do campo
	local feitos = 0
	for _ = 1, 500 do
		if feitos >= 34 then
			break
		end
		local p = Vector3.new(sorte:NextNumber(-larg / 2 + 8, larg / 2 - 8), 0, sorte:NextNumber(meioZ - comp / 2 + 8, 40))
		local livre = math.abs(p.X) > 34 + math.max(0, -p.Z) * 0.2
		for _, b in info.buracos do
			livre = livre and (b.pos - p).Magnitude > b.raio * 1.8 + 8
		end
		livre = livre and not (math.abs(p.X - Config.ACADEMIA.X) < 28 and math.abs(p.Z - Config.ACADEMIA.Z) < 24)
		if livre then
			feitos += 1
			enfeites[info.enfeite](m, CFrame.new(centro + p) * CFrame.Angles(0, sorte:NextNumber(0, 6), 0), sorte:NextNumber(0.6, 1.3) * (1 + longe / 700), info.enfeiteCor)
		end
	end
	for k = 1, 9 do
		local p = centro + Vector3.new(sorte:NextNumber(-larg / 2, larg / 2), sorte:NextNumber(100, 140) + longe * 0.25, -k * comp / 9 + 50)
		for q = -1, 1 do
			parte(m, "Nuvem", Vector3.new(38 - math.abs(q) * 10, 14 - math.abs(q) * 3, 24), CFrame.new(p + Vector3.new(q * 16, -math.abs(q) * 2, 0)), Color3.new(1, 1, 1):Lerp(info.ceu, 0.12), LISO).CastShadow = false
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
		parte(m, "Tapete", Vector3.new(6, 0.2, 15), CFrame.new(Config.tee(i, v) + Vector3.new(0, 0.24, 2)), if v % 2 == 0 then Color3.fromRGB(70, 185, 90) else Color3.fromRGB(90, 205, 105), LISO)
		parte(m, "Pino", Vector3.new(0.7, 0.35, 0.35), CFrame.new(Config.tee(i, v) + Vector3.new(0, 0.6, 0)) * DEITADO, Color3.fromRGB(255, 110, 60), M.SmoothPlastic, Enum.PartType.Cylinder)
	end
	-- festa na saída: postes de doce, luzinhas e presentes
	local function p3(x: number, y: number, z: number): Vector3
		return centro + Vector3.new(x, y, z)
	end
	for _, l in { -1, 1 } do
		poste(m, p3(l * 38, 0, 24), 24, 2)
		poste(m, p3(l * 38, 0, -6), 15, 1.6)
		varal(m, p3(l * 38, 24, 24), p3(l * 38, 15, -6), 9, 1.2)
		varal(m, p3(l * 38, 24, 24), p3(0, 25, 34), 11, 1.4)
		for k = 0, 3 do
			presente(m, CFrame.new(p3(l * (31 - k % 2 * 6), 0, 23 + k * 3.2)) * CFrame.Angles(0, k * 0.7, 0), 4.2 - k * 0.4, k + l + 1)
		end
		-- luzinhas nas laterais do campo
		local t = 1 + longe / 300
		local antes: Vector3? = nil
		for k = 0, 5 do
			local p = p3(l * (larg / 2 - 4), 0, -longe * 1.05 * k / 5)
			poste(m, p, 13 * t, 1.5 * t)
			local topo = p + Vector3.new(0, 13 * t, 0)
			if antes then
				varal(m, antes, topo, 8, 1.3 * t)
			end
			antes = topo
		end
	end
	poste(m, p3(0, 0, 34), 25, 1.6)
	academia(m, CFrame.new(centro + Config.ACADEMIA))
	placa(m, info.nome, CFrame.new(centro + Vector3.new(0, 32, 34)), Color3.fromRGB(255, 220, 60))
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
