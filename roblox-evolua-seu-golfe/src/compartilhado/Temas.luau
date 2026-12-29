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
}
return Temas
