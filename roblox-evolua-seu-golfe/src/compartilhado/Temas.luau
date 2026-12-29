-- TEMAS: os enfeites dos itens especiais. Cada tema decora uma esfera de raio 1 e serve
-- para a bola, para a cabeça do taco e para os dois pesos do halter.
local V, C = Vector3.new, CFrame.new
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function A(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local BRANCO, OURO = rgb(255, 255, 255), rgb(255, 210, 60)
local NEON, METAL = Enum.Material.Neon, Enum.Material.Metal
local PEDRAS = { rgb(255, 60, 90), rgb(60, 170, 255), rgb(70, 235, 120), rgb(255, 120, 230), rgb(255, 170, 40), rgb(170, 90, 255) }

type Peca = (Vector3, Color3, CFrame, string?, Enum.Material?) -> BasePart
-- f(posição na superfície com o eixo Z para fora, número)
local function espalhar(quantos: number, f: (CFrame, number) -> ())
	for k = 0, quantos - 1 do
		local y = 1 - (k + 0.5) / quantos * 2
		local a = k * 2.39996
		local r = math.sqrt(1 - y * y)
		f(CFrame.lookAt(V(math.cos(a) * r, y, math.sin(a) * r), Vector3.zero), k)
	end
end
-- colar de pecinhas em volta: anel bonito que não tampa a esfera
local function orbita(P: Peca, quantas: number, raio: number, giro: CFrame, tam: Vector3, cores: { Color3 })
	for k = 0, quantas - 1 do
		P(tam, cores[k % #cores + 1], giro * A(0, k * 360 / quantas, 0) * C(raio, 0, 0), "bolha", NEON)
	end
end
-- par de asas saindo dos lados
local function asas(P: Peca, penas: number, cor1: Color3, cor2: Color3)
	for _, l in { -1, 1 } do
		for k = 0, penas - 1 do
			P(V(1.5 - k * 0.17, 0.34, 0.12), if k % 2 == 0 then cor1 else cor2, C(l * (1.4 - k * 0.07), 0.8 - k * 0.27, -0.1 - k * 0.05) * A(0, l * 14, l * (46 - k * 16)), "bolha", if k % 2 == 0 then nil else NEON)
		end
	end
end
local function coroa(P: Peca, altura: number)
	for k = 0, 7 do
		local cf = A(0, k * 45, 0)
		local alto = 0.42 + k % 2 * 0.26
		P(V(0.46, alto, 0.12), OURO, cf * C(0, altura + alto / 2, 0.56), nil, METAL)
		P(V(0.17, 0.17, 0.17), PEDRAS[k % 6 + 1], cf * C(0, altura + alto + 0.06, 0.56) * A(45, 0, 45), nil, NEON)
	end
end

-- olhos grandes com brilho, na frente (Z)
local function olhos(P: Peca, iris: Color3, y: number, tam: number, afasta: number)
	for _, l in { -1, 1 } do
		P(V(0.42, 0.52, 0.2) * tam, BRANCO, C(l * afasta, y, 0.88), "bolha")
		P(V(0.27, 0.37, 0.16) * tam, iris, C(l * (afasta - 0.02), y - 0.01, 0.97), "bolha")
		P(V(0.15, 0.23, 0.12) * tam, rgb(20, 12, 35), C(l * (afasta - 0.02), y - 0.01, 1.03), "bolha")
		P(V(0.09, 0.09, 0.07) * tam, BRANCO, C(l * (afasta - 0.02) + 0.05, y + 0.08, 1.08), "bolha", NEON)
	end
end
local function sorriso(P: Peca, y: number, largura: number, cor: Color3)
	for k = -3, 3 do
		P(V(0.13, 0.09, 0.09), cor, C(k / 3 * largura, y + (k / 3) ^ 2 * 0.13, 1 - (k / 3) ^ 2 * largura * 0.3), "bolha")
	end
end
local function bochechas(P: Peca, y: number)
	for _, l in { -1, 1 } do
		P(V(0.25, 0.15, 0.1), rgb(255, 130, 160), C(l * 0.62, y, 0.77), "bolha")
	end
end
-- estrela de cinco pontas achatada
local function estrela(P: Peca, cf: CFrame, tam: number, cor: Color3)
	for q = 0, 4 do
		P(V(0.24, 0.62, 0.16) * tam, cor, cf * A(0, 0, q * 72) * C(0, 0.27 * tam, 0), "bolha", NEON)
	end
end
local function coracao(P: Peca, cf: CFrame, t: number, cor: Color3, material: Enum.Material?)
	for _, l in { -1, 1 } do
		P(V(0.3, 0.52, 0.2) * t, cor, cf * C(l * 0.11 * t, 0.02 * t, 0) * A(0, 0, l * 38), "bolha", material)
	end
end

local Temas: { [string]: (Peca, any) -> () } = {
	-- cristais de gelo e um floco de neve gigante atrás
	geada = function(P, i)
		espalhar(14, function(cf, k)
			local longo = 0.5 + k % 3 * 0.17
			P(V(0.3, 0.3, longo), if k % 2 == 0 then i.detalhe else BRANCO, cf * C(0, 0, longo * 0.3) * A(0, 0, 45))
			P(V(0.16, 0.16, 0.26), rgb(90, 225, 255), cf * C(0, 0, longo * 0.8) * A(0, 0, 45), nil, NEON)
		end)
		for k = 0, 5 do
			local braco = A(0, 0, k * 60)
			P(V(0.13, 1, 0.13), BRANCO, braco * C(0, 1.4, 0), nil, NEON)
			P(V(0.26, 0.26, 0.2), rgb(90, 225, 255), braco * C(0, 1.95, 0) * A(0, 0, 45), nil, NEON)
			for _, l in { -1, 1 } do
				P(V(0.1, 0.46, 0.1), BRANCO, braco * C(l * 0.17, 1.55, 0) * A(0, 0, l * -45), nil, NEON)
			end
		end
	end,
	-- flores de cerejeira com pétalas voando
	sakura = function(P, i)
		espalhar(12, function(cf, k)
			local cor = if k % 2 == 0 then i.detalhe else BRANCO
			for q = 0, 4 do
				P(V(0.26, 0.36, 0.12), cor, cf * A(0, 0, q * 72) * C(0, 0.2, 0.05), "bolha")
			end
			P(V(0.18, 0.18, 0.16), rgb(255, 225, 70), cf * C(0, 0, 0.09), "bolha", NEON)
		end)
		orbita(P, 14, 1.5, A(20, 0, 24), V(0.24, 0.07, 0.17), { i.aura, BRANCO, i.detalhe })
	end,
	-- sorvete com calda, granulado e cereja
	doce = function(P, i)
		espalhar(12, function(cf)
			if cf.Y > 0.1 then -- calda escorrendo
				P(V(0.85, 0.75, 0.24), i.detalhe, cf, "bolha")
			end
		end)
		for k = 0, 6 do
			P(V(0.32, 0.6 + k % 3 * 0.2, 0.2), i.detalhe, A(0, k * 51, 0) * C(0, 0.12, 0.95), "bolha")
		end
		espalhar(34, function(cf, k)
			P(V(0.08, 0.25, 0.08), PEDRAS[k % 6 + 1], cf * C(0, 0, 0.13) * A(0, 0, k * 47), "bolha", NEON)
		end)
		for k = 0, 2 do -- chantilly
			P(V(1.1 - k * 0.3, 0.34, 1.1 - k * 0.3), BRANCO, C(0, 1 + k * 0.23, 0), "bolha")
		end
		P(V(0.42, 0.42, 0.42), rgb(255, 35, 70), C(0, 1.78, 0), "bolha")
		P(V(0.05, 0.4, 0.05), rgb(80, 170, 60), C(0.05, 2.1, 0) * A(0, 0, -18))
	end,
	-- ondas com espuma, estrelas-do-mar e pérolas
	oceano = function(P, i)
		for k = -2, 2 do
			local r = math.sqrt(1 - (k * 0.36) ^ 2) * 2.05
			P(V(0.14, r, r), if k % 2 == 0 then i.detalhe else rgb(110, 235, 255), A(0, 0, 80) * C(k * 0.36, 0, 0), "cilindro")
		end
		espalhar(11, function(cf, k)
			if k % 2 == 0 then
				for q = 0, 4 do
					P(V(0.15, 0.36, 0.13), rgb(255, 145, 70), cf * A(0, 0, q * 72) * C(0, 0.17, 0.05), "bolha")
				end
			else
				P(V(0.3, 0.3, 0.3), rgb(255, 245, 250), cf * C(0, 0, 0.05), "bolha", NEON)
			end
		end)
		for k = 0, 8 do -- crista da onda
			local a = A(0, 0, -70 + k * 17)
			P(V(0.44, 0.36, 0.55), if k % 2 == 0 then BRANCO else rgb(120, 235, 255), a * C(0, 1.12 + k * 0.05, 0), "bolha")
		end
		orbita(P, 12, 1.5, A(-15, 0, -20), V(0.16, 0.16, 0.16), { BRANCO, rgb(110, 235, 255) })
	end,
	-- esmeraldas presas numa grade de ouro
	esmeralda = function(P, i)
		for k = 0, 2 do
			P(V(0.13, 2.1, 2.1), OURO, A(0, k * 60, 0), "cilindro", METAL)
		end
		P(V(0.13, 2.1, 2.1), OURO, A(0, 0, 90), "cilindro", METAL)
		espalhar(16, function(cf, k)
			P(V(0.4, 0.4, 0.34), OURO, cf * C(0, 0, 0.02) * A(0, 0, 45), nil, METAL)
			P(V(0.29, 0.29, 0.46), if k % 3 == 2 then BRANCO else i.aura, cf * C(0, 0, 0.09) * A(0, 0, 45), nil, NEON)
		end)
		for _, y in { -1, 1 } do
			P(V(0.42, 0.75, 0.42), i.detalhe, C(0, y * 1.25, 0) * A(0, 45, 0), nil, NEON)
		end
	end,
	-- fitas coloridas da aurora boreal dançando em volta
	aurora = function(P, i)
		local fita = { rgb(70, 255, 170), rgb(60, 220, 255), rgb(120, 130, 255), rgb(215, 100, 255) }
		for f = 1, 4 do
			for k = 0, 17 do
				local a = k * 20 + f * 11
				local y = math.sin(math.rad(a * 2 + f * 60)) * 0.24 + (f - 2.5) * 0.34
				P(V(0.09, 0.42, 0.46), fita[f], A(0, a, 0) * C(1.16 + f % 2 * 0.16, y, 0) * A(0, 0, 8), "bolha", NEON)
			end
		end
		espalhar(12, function(cf, k)
			P(V(0.13, 0.13, 0.13) * (1 + k % 2 * 0.5), BRANCO, cf * C(0, 0, 0.04) * A(45, 0, 45), nil, NEON)
		end)
	end,
	-- fênix: asas de fogo, crista e cauda
	fenix = function(P, i)
		asas(P, 5, i.detalhe, rgb(255, 235, 120))
		for k = 0, 4 do
			P(V(0.24, 0.85 - math.abs(k - 2) * 0.12, 0.3), if k % 2 == 0 then rgb(255, 80, 40) else rgb(255, 230, 90), C((k - 2) * 0.2, 1.22 - math.abs(k - 2) * 0.09, 0) * A(0, 0, (2 - k) * 15), "bolha", NEON)
		end
		for k = -2, 2 do -- cauda
			P(V(0.3, 1.4 - math.abs(k) * 0.2, 0.2), if k % 2 == 0 then rgb(255, 110, 40) else rgb(255, 215, 70), C(k * 0.26, -1.4 + math.abs(k) * 0.12, -0.2) * A(0, 0, k * 14), "bolha", if k % 2 == 0 then nil else NEON)
		end
		for _, l in { -1, 1 } do -- olhos e bico
			P(V(0.32, 0.4, 0.2), BRANCO, C(l * 0.36, 0.26, 0.87), "bolha")
			P(V(0.17, 0.25, 0.14), rgb(40, 20, 60), C(l * 0.34, 0.25, 0.99), "bolha")
		end
		P(V(0.34, 0.3, 0.6), OURO, C(0, -0.05, 1.08) * A(20, 0, 0), "bolha")
	end,
	-- nuvem de tempestade com raios em volta
	tempestade = function(P, i)
		for k = 0, 6 do
			local a = A(0, k * 51.4, 0)
			P(V(0.95, 0.62, 0.8), if k % 2 == 0 then BRANCO else rgb(215, 235, 255), a * C(0, 0.8, 0.62), "bolha")
		end
		P(V(1.2, 0.8, 1.2), BRANCO, C(0, 1.1, 0), "bolha")
		for k = 0, 5 do -- raios em zigue-zague descendo
			local a = A(0, k * 60 + 15, 0)
			local cor = if k % 2 == 0 then rgb(255, 235, 60) else i.detalhe
			P(V(0.15, 0.62, 0.12), cor, a * C(0.08, 0.3, 1.02) * A(0, 0, 26), nil, NEON)
			P(V(0.36, 0.13, 0.12), cor, a * C(0.02, 0.04, 1.08), nil, NEON)
			P(V(0.15, 0.7, 0.12), cor, a * C(-0.02, -0.3, 1.02) * A(0, 0, 26), nil, NEON)
		end
		orbita(P, 16, 1.55, A(28, 0, -18), V(0.09, 0.09, 0.34), { i.aura, rgb(255, 240, 110) })
	end,
	-- supernova: galáxia em espiral, estrelas e anéis de luz
	supernova = function(P, i)
		local cores = { rgb(255, 110, 225), rgb(90, 205, 255), rgb(255, 225, 120) }
		for f = 0, 2 do -- três braços da galáxia
			for k = 0, 10 do
				local g = 0.5 - k * 0.028
				P(V(g, g * 0.55, g), cores[f + 1]:Lerp(BRANCO, 0.45 - k * 0.04), A(18, 0, 22) * A(0, f * 120 + k * 15, 0) * C(1.1 + k * 0.1, 0, 0), "bolha", NEON)
			end
		end
		espalhar(16, function(cf, k)
			P(V(0.52, 0.34, 0.1), cores[k % 3 + 1], cf * A(0, 0, k * 50), "bolha", NEON)
			P(V(0.13, 0.13, 0.13), BRANCO, cf * C(0.2, 0.2, 0.07) * A(45, 0, 45), nil, NEON)
		end)
		for k = 0, 3 do -- estrela de quatro pontas
			local ponta = A(0, 0, k * 90)
			P(V(0.24, 0.4, 0.24), BRANCO, ponta * C(0, 1.1, 0) * A(0, 45, 0), nil, NEON)
			P(V(0.15, 0.42, 0.15), rgb(255, 215, 250), ponta * C(0, 1.42, 0) * A(0, 45, 0), nil, NEON)
			P(V(0.07, 0.4, 0.07), rgb(255, 150, 235), ponta * C(0, 1.74, 0) * A(0, 45, 0), nil, NEON)
		end
	end,
	-- rei do universo: coroa, asas, joias e anéis dourados
	divino = function(P, i)
		P(V(0.17, 2.08, 2.08), OURO, A(0, 0, 90), "cilindro", METAL)
		P(V(0.17, 2.08, 2.08), OURO, A(0, 90, 0), "cilindro", METAL)
		coroa(P, 0.78)
		asas(P, 5, BRANCO, rgb(255, 225, 120))
		for k = 0, 11 do
			P(V(0.24, 0.24, 0.2), PEDRAS[k % 6 + 1], A(0, k * 30, 0) * C(0, 0, 1.03) * A(0, 0, 45), nil, NEON)
		end
		P(V(0.5, 0.5, 0.36), rgb(90, 225, 255), C(0, -0.42, 0.93) * A(0, 0, 45), nil, NEON)
		orbita(P, 20, 1.62, A(14, 0, 16), V(0.1, 0.1, 0.32), { OURO, BRANCO })
	end,
	-- abelhinha com listras, asas de cristal e favos de mel
	abelha = function(P, i)
		for k = -1, 1 do
			local r = math.sqrt(1 - (k * 0.5) ^ 2) * 2.05
			P(V(0.24, r, r), rgb(70, 45, 40), A(0, 90, 0) * C(k * 0.5 + 0.28, 0, 0), "cilindro")
		end
		olhos(P, rgb(120, 70, 30), 0.22, 0.95, 0.34)
		sorriso(P, -0.3, 0.26, rgb(90, 45, 35))
		bochechas(P, -0.1)
		for _, l in { -1, 1 } do
			P(V(1.2, 0.72, 0.1), rgb(205, 245, 255), C(l * 0.95, 1.08, -0.25) * A(0, l * 20, l * 38), "bolha", NEON)
			P(V(0.8, 0.5, 0.1), BRANCO, C(l * 1.12, 0.5, -0.3) * A(0, l * 20, l * 8), "bolha")
			P(V(0.07, 0.62, 0.07), rgb(70, 45, 40), C(l * 0.3, 1.2, 0.35) * A(20, 0, l * -20), "cilindro")
			P(V(0.22, 0.22, 0.22), i.aura, C(l * 0.42, 1.5, 0.47), "bolha", NEON)
		end
		P(V(0.3, 0.3, 0.62), rgb(70, 45, 40), C(0, 0, -1.12) * A(0, 0, 45))
		orbita(P, 12, 1.6, A(12, 0, -14), V(0.18, 0.18, 0.18), { rgb(255, 180, 30), rgb(255, 235, 110) })
	end,
	-- corações de todos os tamanhos e laço
	amor = function(P, i)
		espalhar(16, function(cf, k)
			coracao(P, cf * C(0, 0, 0.05), 0.85 + k % 3 * 0.25, if k % 3 == 0 then BRANCO elseif k % 3 == 1 then i.detalhe else rgb(255, 195, 215), if k % 3 == 0 then NEON else nil)
		end)
		for _, l in { -1, 1 } do -- laço
			P(V(0.85, 0.6, 0.3), rgb(255, 60, 120), C(l * 0.45, 1.16, 0) * A(0, 0, l * 22), "bolha")
			P(V(0.5, 0.3, 0.34), rgb(255, 150, 190), C(l * 0.5, 1.17, 0) * A(0, 0, l * 22), "bolha")
		end
		P(V(0.32, 0.36, 0.38), OURO, C(0, 1.1, 0), "bolha", METAL)
		for k = 0, 5 do -- corações flutuando
			coracao(P, A(0, k * 60, 0) * C(0, math.sin(k * 2) * 0.3, 1.6), 0.9, if k % 2 == 0 then i.aura else rgb(255, 200, 220), NEON)
		end
	end,
	-- enfeite de Natal: luzinhas, neve e estrela no topo
	natal = function(P, i)
		P(V(0.34, 2.05, 2.05), BRANCO, A(0, 0, 90), "cilindro")
		for _, y in { -0.24, 0.24 } do
			P(V(0.09, 2.04, 2.04), OURO, C(0, y, 0) * A(0, 0, 90), "cilindro", METAL)
		end
		for k = 0, 4 do -- arvorezinhas na faixa
			local a = A(0, k * 72, 0) * C(0, 0, 1.03)
			for q = 0, 1 do
				P(V(0.3 - q * 0.12, 0.16, 0.08), rgb(40, 175, 80), a * C(0, -0.08 + q * 0.13, 0), "bolha")
			end
		end
		for f = 0, 1 do -- pisca-pisca
			for k = 0, 11 do
				local a = k * 30
				P(V(0.2, 0.2, 0.2), PEDRAS[k % 6 + 1], A(0, a, 0) * A(if f == 0 then 34 else -34, 0, 0) * C(0, math.sin(math.rad(a * 3)) * 0.07, 1.04), "bolha", NEON)
			end
		end
		P(V(1.25, 0.4, 1.25), BRANCO, C(0, 0.92, 0), "bolha")
		P(V(0.3, 0.42, 0.42), OURO, C(0, 1.18, 0) * A(0, 0, 90), "cilindro", METAL)
		estrela(P, C(0, 1.72, 0), 0.95, rgb(255, 235, 90))
		orbita(P, 14, 1.55, A(18, 0, 12), V(0.12, 0.12, 0.12), { BRANCO, rgb(200, 240, 255) })
	end,
	-- fantasminha fofo com chapéu de bruxa e abóboras
	fantasma = function(P, i)
		olhos(P, rgb(120, 60, 220), 0.18, 1.1, 0.36)
		P(V(0.34, 0.36, 0.14), rgb(90, 40, 140), C(0, -0.32, 0.93), "bolha")
		P(V(0.22, 0.15, 0.12), rgb(255, 120, 160), C(0, -0.4, 0.98), "bolha")
		bochechas(P, -0.12)
		for k = 0, 7 do -- barra do lençol
			P(V(0.62, 0.95, 0.5), i.cor, A(0, k * 45, 0) * C(0, -0.72 - k % 2 * 0.16, 0.62), "bolha")
		end
		P(V(0.14, 2, 2), rgb(105, 55, 190), C(0, 0.82, 0) * A(0, 0, 90) , "cilindro")
		P(V(0.2, 1.3, 1.3), rgb(255, 150, 40), C(0, 0.96, 0) * A(0, 0, 90), "cilindro", NEON)
		for k = 0, 3 do
			P(V(0.42, 1.2 - k * 0.28, 1.2 - k * 0.28), rgb(125, 70, 215), C(k * k * 0.045, 1.2 + k * 0.32, 0) * A(0, 0, 90 - k * 6), "cilindro")
		end
		for k = 0, 2 do -- abóboras
			local a = A(0, k * 120 + 60, 0) * C(0, -0.1, 1.6)
			P(V(0.46, 0.38, 0.46), rgb(255, 140, 35), a, "bolha")
			P(V(0.09, 0.2, 0.09), rgb(80, 180, 70), a * C(0, 0.22, 0))
			P(V(0.26, 0.1, 0.1), rgb(255, 240, 90), a * C(0, -0.02, 0.2), "bolha", NEON)
		end
	end,
	-- dinossauro com placas nas costas
	dino = function(P, i)
		olhos(P, rgb(255, 160, 30), 0.36, 1, 0.4)
		P(V(1.15, 0.72, 0.8), i.cor:Lerp(BRANCO, 0.18), C(0, -0.22, 0.88), "bolha")
		for _, l in { -1, 1 } do
			P(V(0.1, 0.12, 0.08), rgb(30, 90, 50), C(l * 0.16, -0.02, 1.25), "bolha")
			P(V(0.5, 0.36, 0.7), i.cor:Lerp(BRANCO, 0.12), C(l * 0.55, -0.98, 0.3), "bolha")
			for q = -1, 1 do
				P(V(0.13, 0.13, 0.2), BRANCO, C(l * 0.55 + q * 0.14, -1.04, 0.64), "bolha")
			end
		end
		for k = -2, 2 do
			P(V(0.12, 0.2, 0.1), BRANCO, C(k * 0.17, -0.44, 1.2 - math.abs(k) * 0.05), "bolha")
		end
		for k = 0, 6 do -- placas
			local a = A(28 - k * 26, 0, 0)
			local t = 0.62 - math.abs(k - 2.5) * 0.06
			P(V(0.15, t, t), if k % 2 == 0 then i.detalhe else rgb(255, 225, 80), a * C(0, 1.08, 0) * A(45, 0, 0), nil, if k % 2 == 0 then nil else NEON)
		end
		for k = 0, 3 do
			P(V(0.62, 0.55, 0.62) * (1 - k * 0.2), i.cor, C(0, -0.5 + k * k * 0.06, -1.02 - k * 0.32), "bolha")
		end
		espalhar(12, function(cf, k)
			if cf.Z < 0.45 then
				P(V(0.32, 0.28, 0.08), i.aura, cf * A(0, 0, k * 40), "bolha")
			end
		end)
	end,
	-- polvo das profundezas com tentáculos
	polvo = function(P, i)
		olhos(P, rgb(60, 200, 255), 0.2, 1.15, 0.38)
		sorriso(P, -0.28, 0.2, rgb(120, 30, 110))
		bochechas(P, -0.08)
		for k = 0, 7 do
			local a = A(0, k * 45 + 22, 0)
			for q = 0, 4 do
				local t = 0.52 - q * 0.075
				P(V(t, t, t * 1.35), if q % 2 == 0 then i.cor else i.detalhe, a * C(math.sin(q * 1.4 + k) * 0.1, -0.82 - math.sin(q * 0.75) * 0.38, 0.55 + q * 0.27), "bolha")
			end
			P(V(0.16, 0.16, 0.16), i.aura, a * C(0, -0.98, 1.74), "bolha", NEON)
		end
		espalhar(12, function(cf, k)
			if cf.Y > 0.35 then
				P(V(0.3, 0.3, 0.08), if k % 2 == 0 then i.detalhe else i.aura, cf, "bolha", if k % 2 == 0 then nil else NEON)
			end
		end)
		coroa(P, 0.88)
	end,
	-- robô com visor, antenas e propulsores
	robo = function(P, i)
		P(V(1.35, 0.68, 0.4), rgb(45, 50, 95), C(0, 0.18, 0.8), "bolha")
		for _, l in { -1, 1 } do
			P(V(0.28, 0.36, 0.14), rgb(80, 255, 240), C(l * 0.27, 0.2, 1.01), "bolha", NEON)
			P(V(0.26, 0.72, 0.72), rgb(255, 150, 50), C(l * 1.03, 0.05, 0), "cilindro", METAL)
			P(V(0.32, 0.42, 0.42), rgb(80, 255, 240), C(l * 1.06, 0.05, 0), "cilindro", NEON)
			P(V(0.62, 0.09, 0.09), rgb(190, 200, 225), C(l * 0.42, 1.2, 0) * A(0, 0, l * 58), "cilindro", METAL)
			P(V(0.24, 0.24, 0.24), rgb(255, 80, 120), C(l * 0.6, 1.5, 0), "bolha", NEON)
			P(V(0.4, 0.42, 0.42), rgb(120, 130, 170), C(l * 0.45, -1, -0.2) * A(0, 0, 90), "cilindro", METAL)
			P(V(0.3, 0.62, 0.3), rgb(90, 220, 255), C(l * 0.45, -1.42, -0.2), "bolha", NEON)
		end
		for k = -2, 2 do -- boca de luz
			P(V(0.1, 0.12 + (2 - math.abs(k)) * 0.05, 0.1), rgb(80, 255, 240), C(k * 0.15, -0.38, 0.95), nil, NEON)
		end
		P(V(0.09, 2.03, 2.03), rgb(255, 150, 50), C(0, -0.62, 0) * CFrame.new() * A(0, 0, 90), "cilindro", METAL)
		espalhar(18, function(cf, k)
			if cf.Z < 0.4 then
				P(V(0.5, 0.05, 0.06), i.aura, cf * A(0, 0, k % 4 * 45), nil, NEON)
				P(V(0.12, 0.12, 0.08), rgb(150, 160, 195), cf * C(0.24, 0.2, 0), "bolha", METAL)
			end
		end)
	end,
	-- unicórnio com crina de arco-íris
	unicornio = function(P, i)
		olhos(P, rgb(170, 90, 255), 0.14, 1.1, 0.4)
		P(V(0.78, 0.5, 0.45), rgb(255, 215, 230), C(0, -0.38, 0.88), "bolha")
		sorriso(P, -0.42, 0.16, rgb(200, 90, 140))
		bochechas(P, -0.08)
		for k = 0, 4 do -- chifre
			P(V(0.24, 0.36 - k * 0.065, 0.36 - k * 0.065), if k % 2 == 0 then OURO else rgb(255, 245, 170), C(0, 1.05 + k * 0.2, 0.45 + k * 0.08) * A(20, 0, 0) * A(0, 0, 90), "cilindro", if k % 2 == 0 then METAL else NEON)
		end
		for _, l in { -1, 1 } do
			P(V(0.32, 0.6, 0.16), i.cor, C(l * 0.56, 1, 0.2) * A(0, 0, l * -22), "bolha")
			P(V(0.18, 0.38, 0.18), rgb(255, 170, 205), C(l * 0.56, 0.99, 0.25) * A(0, 0, l * -22), "bolha")
		end
		for f = 0, 5 do -- crina
			for k = 0, 4 do
				local a = A(-8 - k * 34, 0, 0)
				P(V(0.24, 0.5, 0.62), PEDRAS[({ 1, 5, 3, 2, 6, 4 })[f + 1]], a * C((f - 2.5) * 0.17, 1.04 + math.abs(k - 1) * 0.03, 0) * A(0, 0, (2.5 - f) * 6), "bolha")
			end
		end
		asas(P, 4, BRANCO, rgb(255, 190, 235))
		orbita(P, 12, 1.62, A(16, 0, -14), V(0.15, 0.15, 0.15), PEDRAS)
	end,
	-- dragão de gelo: chifres de cristal, asas e escamas
	dragaogelo = function(P, i)
		olhos(P, rgb(255, 190, 40), 0.28, 1.05, 0.4)
		P(V(0.95, 0.6, 0.85), i.cor:Lerp(BRANCO, 0.3), C(0, -0.25, 0.9), "bolha")
		for _, l in { -1, 1 } do
			P(V(0.12, 0.14, 0.08), rgb(30, 70, 150), C(l * 0.17, -0.08, 1.29), "bolha")
			P(V(0.12, 0.26, 0.1), BRANCO, C(l * 0.24, -0.5, 1.17), "bolha")
			for k = 0, 2 do -- chifres
				P(V(0.32, 0.5, 0.32) * (1 - k * 0.24), if k == 2 then BRANCO else rgb(130, 235, 255), C(l * (0.48 + k * 0.13), 1.02 + k * 0.32, -0.15 - k * 0.14) * A(-20, 45, l * -18), nil, if k == 0 then nil else NEON)
			end
			for k = 0, 3 do -- asas
				P(V(1.55 - k * 0.24, 0.3, 0.1), if k % 2 == 0 then rgb(70, 130, 255) else rgb(170, 245, 255), C(l * (1.45 - k * 0.12), 0.95 - k * 0.32, -0.35) * A(0, l * 18, l * (48 - k * 20)), "bolha", if k % 2 == 0 then nil else NEON)
			end
		end
		for k = 0, 5 do
			P(V(0.26, 0.62 - k * 0.05, 0.26), if k % 2 == 0 then rgb(150, 240, 255) else BRANCO, A(-14 - k * 26, 0, 0) * C(0, 1.15, 0) * A(0, 45, 0), nil, NEON)
		end
		espalhar(20, function(cf, k)
			if cf.Z < 0.35 then
				P(V(0.42, 0.42, 0.1), i.cor:Lerp(rgb(40, 90, 230), k % 3 * 0.25), cf * A(0, 0, 45))
			end
		end)
		orbita(P, 12, 1.7, A(-12, 0, 18), V(0.12, 0.12, 0.3), { BRANCO, rgb(120, 230, 255) })
	end,
	-- dragão supremo: ouro, rubis, coroa e fogo
	dragaosupremo = function(P, i)
		olhos(P, rgb(255, 40, 60), 0.26, 1.05, 0.4)
		P(V(1, 0.62, 0.9), rgb(255, 225, 110), C(0, -0.27, 0.9), "bolha")
		P(V(0.62, 0.2, 0.5), rgb(255, 110, 30), C(0, -0.5, 1.02), "bolha", NEON)
		for _, l in { -1, 1 } do
			P(V(0.13, 0.15, 0.08), rgb(140, 50, 20), C(l * 0.18, -0.1, 1.32), "bolha")
			P(V(0.13, 0.3, 0.11), BRANCO, C(l * 0.27, -0.48, 1.2), "bolha")
			for k = 0, 3 do -- chifres curvos
				P(V(0.3, 0.42, 0.3) * (1 - k * 0.18), if k % 2 == 0 then rgb(215, 35, 50) else OURO, C(l * (0.78 + math.sin(k * 0.8) * 0.26), 0.82 + k * 0.29, -0.2 - k * 0.1) * A(-15, 0, l * (-35 + k * 20)), "bolha")
			end
			for k = 0, 4 do -- asas de fogo
				P(V(1.8 - k * 0.24, 0.34, 0.12), ({ rgb(215, 35, 50), rgb(255, 215, 70), rgb(255, 120, 40) })[k % 3 + 1], C(l * (1.5 - k * 0.11), 1.02 - k * 0.31, -0.35) * A(0, l * 18, l * (52 - k * 18)), "bolha", if k % 3 == 0 then nil else NEON)
			end
			P(V(0.62, 0.06, 0.06), OURO, C(l * 0.7, -0.22, 1.1) * A(0, l * -20, l * -18), "cilindro", METAL)
		end
		coroa(P, 0.84)
		for k = 0, 4 do -- crista de fogo nas costas
			P(V(0.24, 0.74 - k * 0.08, 0.36), if k % 2 == 0 then rgb(255, 80, 40) else rgb(255, 225, 80), A(-46 - k * 24, 0, 0) * C(0, 1.18, 0), "bolha", NEON)
		end
		espalhar(20, function(cf, k)
			if cf.Z < 0.4 and cf.Y < 0.75 then
				P(V(0.4, 0.4, 0.1), if k % 3 == 0 then rgb(255, 60, 80) else rgb(255, 235, 140), cf * A(0, 0, 45), nil, if k % 3 == 0 then NEON else METAL)
			end
		end)
		orbita(P, 18, 1.75, A(12, 0, 14), V(0.14, 0.14, 0.34), { rgb(255, 215, 70), rgb(255, 90, 50), BRANCO })
	end,
}
return Temas
