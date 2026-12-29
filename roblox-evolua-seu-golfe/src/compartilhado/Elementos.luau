-- ELEMENTOS: o material, os detalhes e as partículas de cada tema (água, fogo, inferno, cósmico...).
-- O mesmo elemento veste o halter, o taco e a bola. Quem escolhe o elemento de cada item é o Config.
local Elementos = {}
local V, C = Vector3.new, CFrame.new
local M = Enum.Material
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function A(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local ARCO = { rgb(255, 60, 70), rgb(255, 160, 40), rgb(255, 235, 60), rgb(70, 225, 95), rgb(60, 150, 255), rgb(185, 85, 255) }
Elementos.ARCO = ARCO
local ACO, OURO, LATAO = rgb(196, 202, 212), rgb(232, 184, 78), rgb(190, 152, 82)

-- x.P cria a peça; x.sup(n, f) espalha n pontos na superfície (o eixo Z do CFrame aponta para fora);
-- x.anima(tipo, eixo, força) faz as próximas peças se mexerem e x.anima() para; x.giro é o eixo em que a forma é redonda;
-- x.u é o tamanho dos detalhes; x.topo é o centro da peça com o eixo Y para cima
export type Forma = { P: any, anima: (string?, CFrame?, number?) -> (), giro: CFrame?, sup: (number, (CFrame, number) -> ()) -> (), u: number, topo: CFrame, q: number }

---------------------------------------------------------------- DETALHES
local function vidro(p: BasePart, transparencia: number, reflexo: number): BasePart
	p.Transparency, p.Reflectance = transparencia, reflexo
	return p
end
-- rachaduras acesas, com ramos
local function veias(x: Forma, n: number, cor: Color3, cor2: Color3?)
	local u = x.u
	x.sup(n, function(cf, k)
		local giro = cf * A(0, 0, k * 67)
		x.P(V(0.075, 0.6, 0.07) * u, cor, giro, nil, M.Neon)
		x.P(V(0.05, 0.36, 0.06) * u, cor2 or cor, giro * C(0.13 * u, 0.24 * u, -0.01 * u) * A(0, 0, -48), nil, M.Neon)
	end)
end
-- cristais lapidados: base larga e ponta fina
local function cristais(x: Forma, n: number, cores: { Color3 }, material: Enum.Material, alto: number)
	local u = x.u
	x.sup(n, function(cf, k)
		local h = alto * (0.7 + k * 7 % 5 * 0.15) * u
		local c = cf * A(k * 31 % 26 - 13, k * 47 % 26 - 13, k * 40)
		local cor = cores[k % #cores + 1]
		local t = (0.26 + k % 3 * 0.04) * u
		x.anima("respira", c, 0.07 * u)
		vidro(x.P(V(t, t, h * 0.75), cor, c * C(0, 0, h * 0.15), nil, material), 0.08, 0.15)
		for l = 0, 1 do -- ponta: duas cunhas juntas
			vidro(x.P(V(t, t / 2, h * 0.55), cor:Lerp(BRANCO, 0.2 + l * 0.2), c * A(0, 0, l * 180) * C(0, t / 4, h * 0.8) * A(0, 180, 0), "cunha", material), 0.08, 0.2)
		end
	end)
	x.anima()
end
-- gotas, bolhas, estrelas: bolinhas de vários tamanhos
local function bolinhas(x: Forma, n: number, cores: { Color3 }, tam: number, material: Enum.Material, fundo: number)
	local u = x.u
	x.sup(n, function(cf, k)
		local t = tam * (0.55 + k * 5 % 7 * 0.13) * u
		if x.giro and fundo < 0 then -- por dentro do vidro, tudo gira devagar
			x.anima("gira", x.giro, 0.45)
		else
			x.anima("respira", cf, 0.05 * u)
		end
		local p = x.P(V(t, t, t), cores[k % #cores + 1], cf * C(0, 0, fundo * u), "bolha", material)
		if material == M.Glass then
			vidro(p, 0.1, 0.25)
		end
	end)
	x.anima()
end
-- manchas achatadas: nebulosas, brilho de aurora, placas de pedra
local function manchas(x: Forma, n: number, cores: { Color3 }, tam: Vector3, material: Enum.Material?, fundo: number)
	local u = x.u
	if x.giro and (material == M.Neon or material == M.Glass) then -- nebulosas e correntes de água giram
		x.anima("gira", x.giro, if fundo < 0 then -0.6 else 0.3)
	end
	x.sup(n, function(cf, k)
		x.P(tam * u * (0.75 + k * 3 % 4 * 0.14), cores[k % #cores + 1], cf * C(0, 0, fundo * u) * A(0, 0, k * 53), "bolha", material)
	end)
	x.anima()
end
-- escamas sobrepostas, como pele de dragão
local function escamas(x: Forma, n: number, cor: Color3, borda: Color3, material: Enum.Material)
	local u = x.u
	x.sup(n, function(cf, k)
		x.anima("respira", cf, 0.035 * u) -- a pele do dragão respira
		local p = x.P(V(0.52, 0.6, 0.14) * u, if k % 4 == 0 then borda else cor:Lerp(PRETO, k % 3 * 0.09), cf * A(-20, 0, 0), "bolha", material)
		p.Reflectance = 0.12
	end)
	x.anima()
end
-- par de chifres curvos
local function chifres(x: Forma, cor: Color3, ponta: Color3, acesa: boolean)
	local u = x.u
	for _, l in { -1, 1 } do
		local base = x.topo * C(l * 0.62 * u, 0.72 * u, 0) * A(0, 0, l * -52)
		x.P(V(0.36, 0.5, 0.36) * u, cor, base, "bolha", M.Limestone)
		x.P(V(0.28, 0.52, 0.28) * u, cor:Lerp(ponta, 0.3), base * C(l * -0.06 * u, 0.34 * u, 0) * A(0, 0, l * 22), "bolha", M.Limestone)
		x.P(V(0.18, 0.6, 0.18) * u, ponta, base * C(l * -0.25 * u, 0.7 * u, 0) * A(0, 0, l * 46), "bolha", if acesa then M.Neon else M.Limestone)
	end
end
-- órbita de luzinhas em volta
local function orbita(x: Forma, n: number, raio: number, giro: CFrame, cores: { Color3 })
	local u = x.u
	x.anima("gira", x.topo * giro, 1.4)
	for k = 0, n - 1 do
		x.P(V(0.07, 0.07, 0.24) * u, cores[k % #cores + 1], x.topo * giro * A(0, k * 360 / n, 0) * C(raio * u, 0, 0), "bolha", M.Neon)
	end
	x.anima()
end
-- linhas de LED e parafusos
local function circuito(x: Forma, n: number, cores: { Color3 })
	local u = x.u
	x.sup(n, function(cf, k)
		local cor = cores[k % #cores + 1]
		local giro = cf * A(0, 0, k % 4 * 90)
		x.P(V(0.06, 0.5, 0.06) * u, cor, giro, nil, M.Neon)
		x.P(V(0.26, 0.06, 0.06) * u, cor, giro * C(0.12 * u, 0.24 * u, 0), nil, M.Neon)
		x.P(V(0.13, 0.13, 0.08) * u, ACO, giro * C(0, -0.32 * u, 0), "bolha", M.Metal)
	end)
end
-- faixas em espiral coladas na superfície
local function lascas(x: Forma, n: number, cor: Color3, cor2: Color3, material: Enum.Material, reflexo: number)
	local u = x.u
	x.sup(n, function(cf, k)
		local p = x.P(V(0.62, 0.5, 0.26) * u, cor:Lerp(cor2, k % 4 * 0.12), cf * C(0, 0, -0.03 * u) * A(k * 13 % 24 - 12, k * 29 % 24 - 12, k * 37), nil, material)
		p.Reflectance = reflexo
	end)
end

---------------------------------------------------------------- PARTÍCULAS
local FOGO, FUMACA, BRILHO = "rbxasset://textures/particles/fire_main.dds", "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local function some(de: number): NumberSequence -- aparece e some devagar
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, de), NumberSequenceKeypoint.new(0.65, de), NumberSequenceKeypoint.new(1, 1) })
end
local function cresce(t: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, t * 0.5), NumberSequenceKeypoint.new(0.4, t), NumberSequenceKeypoint.new(1, t * 0.15) })
end
local function incha(t: number): NumberSequence
	return NumberSequence.new(t * 0.5, t * 1.3)
end
type Emissor = { [string]: any }
-- cada um recebe o tamanho (t) e devolve os emissores; Rate é por segundo
local function chama(t: number, a: Color3, b: Color3, quantas: number): Emissor
	return { Texture = FOGO, Color = ColorSequence.new(a, b), Size = cresce(t * 0.85), Transparency = some(0.45), Lifetime = NumberRange.new(0.4, 0.8), Rate = quantas, Speed = NumberRange.new(t, t * 2), Acceleration = V(0, t * 5, 0), SpreadAngle = Vector2.new(30, 30), LightEmission = 0.9, ZOffset = -t * 1.4 }
end
local function brasas(t: number, a: Color3, b: Color3, quantas: number): Emissor
	return { Texture = BRILHO, Color = ColorSequence.new(a, b), Size = NumberSequence.new(t * 0.2, 0), Transparency = some(0), Lifetime = NumberRange.new(0.7, 1.5), Rate = quantas, Speed = NumberRange.new(t * 0.8, t * 2.4), Acceleration = V(0, t * 3, 0), SpreadAngle = Vector2.new(70, 70), Drag = 1, LightEmission = 1 }
end
local function nevoa(t: number, cor: Color3, quantas: number, sobe: number, opaca: number): Emissor
	return { Texture = FUMACA, Color = ColorSequence.new(cor), Size = incha(t), Transparency = some(opaca), Lifetime = NumberRange.new(0.9, 1.7), Rate = quantas, Speed = NumberRange.new(t * 0.2, t * 0.7), Acceleration = V(0, sobe * t, 0), SpreadAngle = Vector2.new(180, 180), LightEmission = 0.2, ZOffset = -t * 1.6 }
end
local function pingos(t: number, a: Color3, b: Color3, quantas: number): Emissor -- caem com o peso
	return { Texture = BRILHO, Color = ColorSequence.new(a, b), Size = NumberSequence.new(t * 0.24, t * 0.08), Transparency = some(0.05), Lifetime = NumberRange.new(0.45, 0.9), Rate = quantas, Speed = NumberRange.new(t * 1.2, t * 2.6), Acceleration = V(0, -t * 9, 0), SpreadAngle = Vector2.new(180, 180), LightEmission = 0.5 }
end
local function flocos(t: number, a: Color3, b: Color3, quantas: number): Emissor -- caem leves, girando
	return { Texture = BRILHO, Color = ColorSequence.new(a, b), Size = NumberSequence.new(t * 0.26, t * 0.16), Transparency = some(0), Lifetime = NumberRange.new(1.2, 2.2), Rate = quantas, Speed = NumberRange.new(t * 0.3, t * 0.9), Acceleration = V(t * 0.2, -t * 1.1, 0), SpreadAngle = Vector2.new(180, 180), Drag = 0.8, LightEmission = 0.6 }
end
local function estrelas(t: number, a: Color3, b: Color3, quantas: number): Emissor -- piscam quase paradas
	return { Texture = BRILHO, Color = ColorSequence.new(a, b), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, t * 0.34), NumberSequenceKeypoint.new(1, 0) }), Transparency = NumberSequence.new(0), Lifetime = NumberRange.new(0.6, 1.4), Rate = quantas, Speed = NumberRange.new(t * 0.2, t * 0.8), Acceleration = V(0, 0, 0), SpreadAngle = Vector2.new(180, 180), LightEmission = 1 }
end
local function faiscas(t: number, a: Color3, b: Color3, quantas: number): Emissor -- estalos rápidos
	return { Texture = BRILHO, Color = ColorSequence.new(a, b), Size = NumberSequence.new(t * 0.42, 0), Transparency = NumberSequence.new(0, 0.4), Lifetime = NumberRange.new(0.1, 0.28), Rate = quantas, Speed = NumberRange.new(t * 3, t * 7), Acceleration = V(0, 0, 0), SpreadAngle = Vector2.new(180, 180), LightEmission = 1 }
end
local function bolhas(t: number, a: Color3, b: Color3, quantas: number): Emissor -- sobem devagar
	return { Texture = BRILHO, Color = ColorSequence.new(a, b), Size = NumberSequence.new(t * 0.1, t * 0.3), Transparency = some(0.15), Lifetime = NumberRange.new(0.8, 1.6), Rate = quantas, Speed = NumberRange.new(t * 0.4, t * 1), Acceleration = V(0, t * 1.2, 0), SpreadAngle = Vector2.new(60, 60), LightEmission = 0.7 }
end

local function arcoIris(): ColorSequence
	local pontos = {}
	for k, cor in ARCO do
		pontos[k] = ColorSequenceKeypoint.new((k - 1) / (#ARCO - 1), cor)
	end
	return ColorSequence.new(pontos)
end
local function multicor(e: Emissor): Emissor
	e.Color = arcoIris()
	return e
end
local EFEITOS: { [string]: (number, Color3) -> { Emissor } } = {
	folhas = function(t) return { flocos(t, rgb(170, 220, 90), rgb(214, 170, 70), 6) } end,
	poeira = function(t) return { nevoa(t * 0.8, rgb(188, 180, 168), 4, 0.1, 0.7), pingos(t * 0.8, rgb(220, 214, 200), rgb(150, 140, 130), 5) } end,
	metal = function(t, cor) return { faiscas(t * 0.8, rgb(255, 236, 190), cor, 9) } end,
	brilho = function(t, cor) return { estrelas(t, BRANCO, cor, 9), flocos(t * 0.7, cor, cor, 4) } end,
	fogo = function(t) return { chama(t, rgb(255, 226, 120), rgb(255, 84, 16), 16), brasas(t, rgb(255, 210, 90), rgb(255, 80, 10), 12), nevoa(t * 0.9, rgb(90, 80, 78), 3, 2, 0.75) } end,
	inferno = function(t) return { chama(t * 1.1, rgb(255, 110, 30), rgb(150, 0, 8), 18), brasas(t, rgb(255, 90, 40), rgb(190, 0, 0), 16), nevoa(t * 1.1, rgb(46, 26, 30), 6, 2, 0.55) } end,
	lava = function(t) return { pingos(t, rgb(255, 214, 90), rgb(255, 70, 10), 9), brasas(t, rgb(255, 170, 60), rgb(255, 60, 0), 9), nevoa(t, rgb(80, 66, 64), 4, 1.6, 0.7) } end,
	sol = function(t) return { chama(t, rgb(255, 250, 190), rgb(255, 160, 30), 14), brasas(t * 1.2, rgb(255, 246, 170), rgb(255, 150, 20), 14), estrelas(t * 1.2, BRANCO, rgb(255, 214, 90), 5) } end,
	agua = function(t) return { pingos(t, rgb(220, 246, 255), rgb(60, 170, 240), 20), bolhas(t, rgb(230, 250, 255), rgb(120, 210, 255), 7), nevoa(t, rgb(170, 220, 245), 5, -0.4, 0.72) } end,
	abismo = function(t) return { bolhas(t, rgb(150, 255, 240), rgb(120, 90, 255), 13), nevoa(t, rgb(80, 50, 150), 5, 0.3, 0.68), estrelas(t * 0.8, rgb(110, 255, 235), rgb(180, 100, 255), 5) } end,
	neve = function(t) return { flocos(t, BRANCO, rgb(170, 226, 255), 15), nevoa(t, rgb(206, 234, 250), 6, -0.9, 0.68), estrelas(t * 0.8, BRANCO, rgb(150, 220, 255), 4) } end,
	raio = function(t) return { faiscas(t, BRANCO, rgb(110, 170, 255), 24), faiscas(t * 0.7, rgb(255, 250, 170), rgb(255, 220, 60), 10), estrelas(t * 1.3, BRANCO, rgb(130, 180, 255), 5) } end,
	tempestade = function(t) return { nevoa(t * 1.1, rgb(92, 104, 130), 7, 0.1, 0.55), pingos(t * 0.8, rgb(200, 224, 250), rgb(110, 150, 210), 12), faiscas(t, BRANCO, rgb(120, 180, 255), 14) } end,
	digital = function(t, cor) return { bolhas(t * 0.8, cor, cor, 12), faiscas(t * 0.6, BRANCO, cor, 10) } end,
	cosmico = function(t) return { estrelas(t * 1.1, BRANCO, rgb(150, 200, 255), 15), nevoa(t * 1.1, rgb(130, 60, 220), 6, 0, 0.62), nevoa(t, rgb(230, 80, 190), 4, 0, 0.7), brasas(t * 0.8, rgb(120, 210, 255), rgb(190, 90, 255), 7) } end,
	buraco = function(t) return { estrelas(t * 1.1, rgb(255, 230, 180), rgb(255, 130, 50), 12), nevoa(t * 1.2, rgb(70, 30, 110), 7, 0, 0.5), brasas(t, rgb(255, 190, 90), rgb(255, 80, 30), 7) } end,
	sombra = function(t) return { nevoa(t, rgb(62, 34, 92), 7, 0.6, 0.5), brasas(t, rgb(214, 130, 255), rgb(120, 30, 255), 11) } end,
	veneno = function(t) return { bolhas(t, rgb(210, 255, 110), rgb(80, 220, 40), 14), nevoa(t, rgb(110, 200, 60), 6, 0.4, 0.68), pingos(t * 0.8, rgb(180, 255, 90), rgb(70, 190, 30), 6) } end,
	petalas = function(t) return { flocos(t * 1.1, rgb(255, 236, 244), rgb(255, 150, 196), 14), estrelas(t * 0.7, BRANCO, rgb(255, 190, 216), 4) } end,
	aurora = function(t) return { nevoa(t * 1.1, rgb(70, 240, 170), 6, 0.9, 0.62), nevoa(t, rgb(150, 100, 255), 5, 0.9, 0.66), estrelas(t, BRANCO, rgb(140, 255, 214), 9) } end,
	espectro = function(t) return { nevoa(t * 1.1, rgb(226, 230, 255), 8, 0.7, 0.6), nevoa(t * 0.8, rgb(160, 110, 240), 4, 1, 0.65), estrelas(t * 0.7, BRANCO, rgb(200, 170, 255), 5) } end,
	mel = function(t) return { pingos(t * 0.7, rgb(255, 220, 110), rgb(236, 150, 20), 7), estrelas(t * 0.8, rgb(255, 246, 190), rgb(255, 200, 70), 8) } end,
	divino = function(t) return { estrelas(t * 1.3, BRANCO, rgb(255, 224, 130), 14), brasas(t * 0.9, rgb(255, 250, 220), rgb(255, 214, 100), 8), nevoa(t, rgb(255, 244, 214), 3, 0.4, 0.75) } end,
	arcoiris = function(t)
		return { multicor(estrelas(t * 1.2, BRANCO, BRANCO, 16)), multicor(brasas(t, BRANCO, BRANCO, 10)) }
	end,
}

---------------------------------------------------------------- LISTA
-- mat/cor = casca; trans = transparência; nucleo = miolo que aparece por dentro do vidro; metal = cor das partes de metal
export type Elemento = { mat: Enum.Material?, cor: Color3?, trans: number?, reflexo: number?, nucleo: Color3?, aceso: boolean?, metal: Color3, forma: string, efeito: any, magia: string?, vestir: ((Forma, any) -> ())? }
local ROXOS = { rgb(214, 70, 190), rgb(60, 130, 235), rgb(128, 66, 226) }
Elementos.lista = {
	golfe = { reflexo = 0.06, metal = ACO, forma = "redondo", efeito = "brilho" },
	madeira = { mat = M.Wood, cor = rgb(146, 98, 58), metal = LATAO, forma = "hex", efeito = "folhas" },
	pedra = { mat = M.Slate, cor = rgb(134, 132, 128), metal = ACO, forma = "hex", efeito = "poeira", vestir = function(x)
		lascas(x, 8 * x.q, rgb(142, 140, 136), rgb(98, 96, 94), M.Rock, 0)
	end },
	ferro = { mat = M.Metal, cor = rgb(96, 100, 110), metal = ACO, forma = "anilha", efeito = "metal" },
	ouro = { mat = M.Metal, cor = rgb(236, 186, 76), reflexo = 0.3, metal = rgb(255, 222, 140), forma = "anilha", efeito = "brilho" },
	melancia = { mat = M.Glass, cor = rgb(66, 150, 66), reflexo = 0.08, metal = ACO, forma = "redondo", efeito = "folhas", vestir = function(x)
		manchas(x, 14 * x.q, { rgb(28, 88, 42), rgb(44, 116, 52) }, V(0.3, 1, 0.1), nil, 0)
	end },
	gelo = { mat = M.Ice, cor = rgb(160, 214, 242), trans = 0.25, reflexo = 0.15, nucleo = rgb(214, 246, 255), aceso = true, metal = rgb(180, 206, 226), forma = "redondo", efeito = "neve", vestir = function(x)
		cristais(x, 11 * x.q, { rgb(168, 220, 246), rgb(212, 240, 252) }, M.Ice, 0.62)
	end },
	geada = { mat = M.Glacier, cor = rgb(206, 230, 246), metal = rgb(188, 212, 234), forma = "hex", efeito = "neve", vestir = function(x)
		cristais(x, 9 * x.q, { rgb(150, 210, 246), rgb(224, 244, 254) }, M.Glass, 0.8)
		manchas(x, 8 * x.q, { rgb(246, 250, 255) }, V(0.7, 0.5, 0.16), M.Snow, 0)
	end },
	lava = { mat = M.Basalt, cor = rgb(74, 62, 62), metal = rgb(84, 76, 78), forma = "hex", efeito = "lava", vestir = function(x)
		veias(x, 13 * x.q, rgb(255, 112, 24), rgb(255, 190, 60))
		lascas(x, 6 * x.q, rgb(84, 72, 72), rgb(52, 44, 46), M.Basalt, 0)
	end },
	fogo = { mat = M.CrackedLava, cor = rgb(255, 120, 40), metal = rgb(92, 66, 58), forma = "redondo", efeito = "fogo", vestir = function(x)
		lascas(x, 13 * x.q, rgb(76, 54, 48), rgb(52, 40, 38), M.Basalt, 0)
		veias(x, 8 * x.q, rgb(255, 176, 50), rgb(255, 90, 20))
	end },
	inferno = { mat = M.Basalt, cor = rgb(146, 44, 38), metal = rgb(70, 48, 50), forma = "redondo", efeito = "inferno", vestir = function(x)
		veias(x, 14 * x.q, rgb(255, 44, 16), rgb(255, 120, 30))
		chifres(x, rgb(70, 46, 42), rgb(255, 96, 30), true)
	end },
	sol = { mat = M.CrackedLava, cor = rgb(255, 196, 70), metal = OURO, forma = "redondo", efeito = "sol", vestir = function(x)
		veias(x, 12 * x.q, rgb(255, 250, 190), rgb(255, 214, 90))
		manchas(x, 9 * x.q, { rgb(255, 150, 30), rgb(255, 120, 20) }, V(0.5, 0.34, 0.08), M.Neon, 0)
	end },
	raio = { mat = M.Metal, cor = rgb(62, 74, 116), reflexo = 0.2, metal = rgb(230, 200, 90), forma = "redondo", efeito = "raio", vestir = function(x)
		veias(x, 14 * x.q, rgb(170, 214, 255), rgb(255, 236, 110))
	end },
	tempestade = { mat = M.Slate, cor = rgb(84, 98, 126), metal = rgb(150, 164, 190), forma = "redondo", efeito = "tempestade", vestir = function(x)
		manchas(x, 11 * x.q, { rgb(128, 142, 168), rgb(98, 112, 140), rgb(160, 172, 194) }, V(0.72, 0.6, 0.34), M.Snow, 0)
		veias(x, 8 * x.q, rgb(190, 226, 255), rgb(110, 190, 255))
	end },
	neon = { mat = M.Metal, cor = rgb(46, 46, 58), metal = rgb(110, 116, 132), forma = "anilha", efeito = "digital", vestir = function(x)
		circuito(x, 10 * x.q, { rgb(255, 60, 200), rgb(70, 255, 240) })
	end },
	robo = { mat = M.DiamondPlate, cor = rgb(178, 186, 200), metal = rgb(120, 128, 144), forma = "anilha", efeito = "digital", vestir = function(x)
		circuito(x, 9 * x.q, { rgb(80, 240, 255), rgb(255, 150, 50) })
	end },
	-- vidro com uma nebulosa e estrelas por dentro
	cosmico = { mat = M.Glass, cor = rgb(70, 90, 220), trans = 0.55, reflexo = 0.15, nucleo = rgb(26, 18, 74), metal = rgb(120, 124, 170), forma = "redondo", efeito = "cosmico", vestir = function(x)
		manchas(x, 12 * x.q, ROXOS, V(0.72, 0.44, 0.1), M.Neon, -0.17)
		bolinhas(x, 18 * x.q, { BRANCO, rgb(190, 220, 255), rgb(255, 230, 180) }, 0.1, M.Neon, -0.08)
		orbita(x, 14, 1.4, A(25, 0, 20), { rgb(120, 200, 255), rgb(190, 110, 255), BRANCO })
	end },
	galaxia = { mat = M.Glass, cor = rgb(150, 80, 220), trans = 0.5, reflexo = 0.15, nucleo = rgb(48, 22, 92), metal = rgb(150, 120, 190), forma = "redondo", efeito = "cosmico", vestir = function(x)
		manchas(x, 14 * x.q, { rgb(255, 120, 220), rgb(110, 200, 255), rgb(170, 90, 255), rgb(255, 214, 150) }, V(0.95, 0.24, 0.1), M.Neon, -0.17)
		bolinhas(x, 13 * x.q, { BRANCO }, 0.1, M.Neon, -0.08)
	end },
	supernova = { mat = M.Glass, cor = rgb(200, 110, 255), trans = 0.6, reflexo = 0.1, nucleo = rgb(255, 214, 246), aceso = true, metal = rgb(170, 130, 210), forma = "redondo", efeito = "cosmico", vestir = function(x)
		manchas(x, 11 * x.q, { rgb(150, 50, 230), rgb(236, 70, 180), rgb(90, 40, 190) }, V(0.8, 0.36, 0.12), M.Neon, -0.15)
		orbita(x, 16, 1.38, A(60, 0, 20), { rgb(255, 170, 235), rgb(255, 230, 170) })
		orbita(x, 16, 1.38, A(-30, 0, 50), { rgb(170, 130, 255), BRANCO })
	end },
	planeta = { mat = M.Sandstone, cor = rgb(214, 164, 112), metal = rgb(206, 180, 140), forma = "redondo", efeito = "poeira", vestir = function(x)
		manchas(x, 14 * x.q, { rgb(236, 200, 150), rgb(182, 122, 80), rgb(226, 184, 134) }, V(0.95, 0.2, 0.08), M.Sandstone, 0)
		orbita(x, 40, 1.45, A(18, 0, 14), { rgb(236, 210, 166), rgb(200, 164, 120) })
	end },
	buraco = { mat = M.Glass, cor = rgb(46, 30, 72), reflexo = 0.12, metal = rgb(110, 90, 130), forma = "redondo", efeito = "buraco", vestir = function(x)
		orbita(x, 34, 1.3, A(18, 0, 14), { rgb(255, 236, 190), rgb(255, 180, 90) })
		orbita(x, 34, 1.52, A(18, 0, 14), { rgb(255, 140, 50), rgb(220, 70, 40) })
	end },
	obsidiana = { mat = M.Glass, cor = rgb(70, 52, 100), reflexo = 0.3, metal = rgb(120, 104, 150), forma = "hex", efeito = "sombra", vestir = function(x)
		lascas(x, 15 * x.q, rgb(78, 58, 112), rgb(136, 98, 190), M.Glass, 0.3)
		veias(x, 9 * x.q, rgb(172, 80, 255))
	end },
	dragao = { mat = M.Slate, cor = rgb(116, 26, 28), metal = OURO, forma = "redondo", efeito = "fogo", vestir = function(x)
		escamas(x, 30 * x.q, rgb(172, 36, 34), rgb(228, 160, 60), M.Metal)
		chifres(x, rgb(224, 206, 170), rgb(110, 80, 60), false)
	end },
	dragaogelo = { mat = M.Glacier, cor = rgb(92, 150, 210), metal = rgb(186, 210, 234), forma = "redondo", efeito = "neve", vestir = function(x)
		escamas(x, 30 * x.q, rgb(116, 180, 232), rgb(224, 244, 255), M.Ice)
		chifres(x, rgb(196, 226, 246), rgb(150, 236, 255), true)
	end },
	dragaosupremo = { mat = M.CrackedLava, cor = rgb(255, 130, 40), metal = OURO, forma = "redondo", efeito = "sol", vestir = function(x)
		escamas(x, 30 * x.q, rgb(236, 180, 64), rgb(200, 44, 36), M.Metal)
		chifres(x, rgb(150, 30, 30), rgb(255, 200, 70), true)
	end },
	veneno = { mat = M.Glass, cor = rgb(90, 190, 50), trans = 0.4, reflexo = 0.15, nucleo = rgb(40, 110, 24), metal = rgb(96, 100, 92), forma = "redondo", efeito = "veneno", vestir = function(x)
		bolinhas(x, 13 * x.q, { rgb(190, 255, 80), rgb(130, 236, 50) }, 0.24, M.Neon, -0.12)
		bolinhas(x, 9 * x.q, { rgb(120, 214, 60) }, 0.3, M.Glass, 0.02)
	end },
	agua = { mat = M.Glass, cor = rgb(70, 170, 235), trans = 0.5, reflexo = 0.25, nucleo = rgb(18, 92, 170), metal = rgb(184, 206, 222), forma = "redondo", efeito = "agua", vestir = function(x)
		manchas(x, 10 * x.q, { rgb(60, 160, 226), rgb(130, 214, 250), rgb(34, 122, 204) }, V(1, 0.26, 0.1), M.Glass, -0.15)
		bolinhas(x, 13 * x.q, { rgb(224, 246, 255), rgb(160, 220, 250) }, 0.2, M.Glass, 0.03)
		bolinhas(x, 10 * x.q, { rgb(236, 252, 255) }, 0.09, M.Neon, -0.1)
	end },
	abismo = { mat = M.Glass, cor = rgb(104, 60, 180), trans = 0.45, reflexo = 0.2, nucleo = rgb(32, 18, 74), metal = rgb(130, 120, 170), forma = "redondo", efeito = "abismo", vestir = function(x)
		manchas(x, 12 * x.q, { rgb(150, 80, 214), rgb(96, 52, 170) }, V(0.46, 0.46, 0.12), M.Marble, 0)
		bolinhas(x, 12 * x.q, { rgb(110, 255, 236) }, 0.2, M.Neon, 0.03)
	end },
	esmeralda = { mat = M.Glass, cor = rgb(20, 132, 82), reflexo = 0.2, metal = OURO, forma = "hex", efeito = "brilho", vestir = function(x)
		cristais(x, 13 * x.q, { rgb(34, 174, 106), rgb(96, 222, 156), rgb(16, 128, 78) }, M.Glass, 0.52)
	end },
	aurora = { mat = M.Glass, cor = rgb(60, 110, 190), trans = 0.5, reflexo = 0.15, nucleo = rgb(16, 30, 76), metal = rgb(150, 170, 200), forma = "redondo", efeito = "aurora", vestir = function(x)
		manchas(x, 16 * x.q, { rgb(70, 246, 170), rgb(60, 200, 210), rgb(150, 90, 246) }, V(0.2, 1.1, 0.09), M.Neon, -0.16)
		bolinhas(x, 9 * x.q, { BRANCO }, 0.08, M.Neon, -0.07)
	end },
	sakura = { mat = M.Marble, cor = rgb(250, 222, 230), metal = rgb(214, 160, 150), forma = "redondo", efeito = "petalas", vestir = function(x)
		local u = x.u
		x.sup(9 * x.q, function(cf, k) -- florzinhas de cinco pétalas
			x.anima("roda", cf, 0.9)
			for p = 0, 4 do
				x.P(V(0.17, 0.26, 0.07) * u, if k % 2 == 0 then rgb(250, 164, 196) else rgb(255, 206, 222), cf * A(0, 0, p * 72 + k * 20) * C(0, 0.15 * u, 0.02 * u) * A(14, 0, 0), "bolha")
			end
			x.P(V(0.11, 0.11, 0.08) * u, rgb(240, 196, 90), cf * C(0, 0, 0.04 * u), "bolha")
		end)
		x.anima()
	end },
	doce = { mat = M.Glass, cor = rgb(240, 120, 176), reflexo = 0.15, metal = rgb(236, 214, 190), forma = "redondo", efeito = "petalas", vestir = function(x)
		local u = x.u
		x.sup(24 * x.q, function(cf, k) -- granulado
			x.P(V(0.08, 0.26, 0.08) * u, if k % 6 == 5 then BRANCO else ARCO[k % 6 + 1], cf * A(0, 0, k * 71), "bolha")
		end)
	end },
	mel = { mat = M.Glass, cor = rgb(244, 168, 36), trans = 0.3, reflexo = 0.2, nucleo = rgb(150, 82, 14), metal = OURO, forma = "hex", efeito = "mel", vestir = function(x)
		local u = x.u
		x.sup(13 * x.q, function(cf, k) -- favos
			x.P(V(0.08, 0.46, 0.46) * u, rgb(120, 70, 20), cf * A(0, 90, 0), "cilindro", M.Wood)
			x.P(V(0.1, 0.34, 0.34) * u, if k % 3 == 0 then rgb(255, 214, 90) else rgb(250, 176, 40), cf * A(0, 90, 0), "cilindro", if k % 3 == 0 then M.Neon else M.Glass)
		end)
	end },
	amor = { mat = M.Glass, cor = rgb(196, 20, 62), reflexo = 0.22, metal = rgb(236, 178, 160), forma = "redondo", efeito = "petalas", vestir = function(x)
		local u = x.u
		x.sup(9 * x.q, function(cf, k) -- corações de rubi
			local cor = if k % 2 == 0 then rgb(255, 90, 130) else rgb(255, 190, 206)
			x.anima("bate", cf, 0.16 * u)
			for _, l in { -1, 1 } do
				x.P(V(0.2, 0.34, 0.1) * u, cor, cf * C(l * 0.065 * u, 0, 0.02 * u) * A(0, 0, l * 40), "bolha", if k % 2 == 0 then M.Neon else nil)
			end
		end)
		x.anima()
	end },
	natal = { mat = M.Metal, cor = rgb(28, 102, 58), reflexo = 0.18, metal = OURO, forma = "redondo", efeito = "neve", vestir = function(x)
		bolinhas(x, 11 * x.q, { rgb(206, 32, 42), OURO, rgb(236, 240, 246) }, 0.28, M.Metal, 0.02)
		manchas(x, 8 * x.q, { rgb(246, 250, 255) }, V(0.62, 0.44, 0.16), M.Snow, 0)
	end },
	fantasma = { mat = M.Glass, cor = rgb(214, 218, 250), trans = 0.55, reflexo = 0.08, nucleo = rgb(196, 176, 255), aceso = true, metal = rgb(120, 116, 146), forma = "redondo", efeito = "espectro", vestir = function(x)
		manchas(x, 12 * x.q, { rgb(236, 238, 255), rgb(170, 130, 240) }, V(0.24, 0.86, 0.1), M.Glass, 0)
	end },
	dino = { mat = M.Rock, cor = rgb(98, 116, 76), metal = LATAO, forma = "redondo", efeito = "folhas", vestir = function(x)
		escamas(x, 24 * x.q, rgb(104, 128, 78), rgb(150, 160, 96), M.Slate)
		chifres(x, rgb(224, 212, 184), rgb(244, 236, 214), false)
	end },
	unicornio = { mat = M.Marble, cor = rgb(250, 242, 252), reflexo = 0.12, metal = OURO, forma = "redondo", efeito = "arcoiris", vestir = function(x)
		local u = x.u
		for k = 0, 4 do -- chifre em espiral
			x.P(V(0.24, 0.4 - k * 0.075, 0.4 - k * 0.075) * u, if k % 2 == 0 then rgb(250, 210, 110) else rgb(255, 238, 190), x.topo * C(0, (1.02 + k * 0.2) * u, 0) * A(0, 0, 96), "cilindro", M.Metal)
		end
		manchas(x, 16 * x.q, ARCO, V(0.14, 0.7, 0.07), M.Neon, 0)
	end },
	divino = { mat = M.Marble, cor = rgb(250, 246, 238), reflexo = 0.1, metal = OURO, forma = "anilha", efeito = "divino", vestir = function(x)
		bolinhas(x, 8 * x.q, { rgb(110, 206, 255), rgb(255, 226, 120) }, 0.24, M.Neon, 0.02)
		orbita(x, 18, 1.36, A(12, 0, 10), { rgb(255, 224, 120), BRANCO })
	end },
	arcoiris = { mat = M.Glass, cor = rgb(240, 246, 255), trans = 0.25, reflexo = 0.2, nucleo = BRANCO, aceso = true, metal = ACO, forma = "redondo", efeito = "arcoiris", vestir = function(x)
		cristais(x, 18 * x.q, ARCO, M.Glass, 0.6)
		orbita(x, 18, 1.42, A(20, 0, 16), ARCO)
	end },
} :: { [string]: Elemento }

local FERRAMENTAS = {
	veias = veias, cristais = cristais, bolinhas = bolinhas, manchas = manchas, chifres = chifres, orbita = orbita, lascas = lascas,
	chama = chama, brasas = brasas, nevoa = nevoa, pingos = pingos, flocos = flocos, estrelas = estrelas, faiscas = faiscas, bolhas = bolhas,
	escamas = escamas, circuito = circuito, multicor = multicor, ARCO = ARCO, OURO = OURO,
}
for _, modulo in { script.Parent.Lendarios, script.Parent.Exclusivos } do
	for nome, e in (require(modulo) :: any)(FERRAMENTAS) do
		Elementos.lista[nome] = e
	end
end

-- a explosão que cada elemento faz quando acerta o buraco ou evolui (veja Magia)
for magia, nomes in {
	luz = "golfe ferro ouro divino celestia hyperion zenith eclipse",
	natureza = "madeira melancia sakura doce mel amor elysium genesis dino",
	terra = "pedra lava desolation cataclysm armageddon oblivion ruination extinction",
	gelo = "gelo geada dragaogelo natal astralis esmeralda",
	fogo = "fogo inferno sol dragao dragaosupremo blacksun revenant forsaken",
	raio = "raio tempestade quasar nemesis",
	digital = "neon robo doomsday",
	agua = "agua abismo veneno stellarabyss",
	sombra = "obsidiana fantasma void bloodmoon dread nether maledict eternalvoid",
	arco = "arcoiris unicornio aurora omniverse infinity",
	cosmico = "cosmico galaxia supernova planeta buraco cosmos nebulosa astral singularity andromeda eventhorizon nightfall",
} do
	for _, nome in nomes:split(" ") do
		Elementos.lista[nome].magia = magia
	end
end

function Elementos.de(info: any): Elemento
	return Elementos.lista[info.elemento] or Elementos.lista.golfe
end

-- coloca os detalhes do elemento; se nada neles se mexe, ganha labaredas, raios ou uma órbita de luz
function Elementos.vestir(x: Forma, info: any)
	local e = Elementos.de(info)
	local mexe = false
	local anima = x.anima
	x.anima = function(tipo, eixo, forca)
		mexe = mexe or tipo ~= nil
		anima(tipo, eixo, forca)
	end
	if e.vestir then
		e.vestir(x, info)
	end
	if mexe then
		return
	end
	local u, claro = x.u, info.aura:Lerp(BRANCO, 0.45)
	if e.magia == "fogo" or e.magia == "terra" then -- labaredas que dançam
		for k = 0, 5 do
			local pe = x.topo * A(0, k * 60, 0) * C(0.72 * u, 0.72 * u, 0)
			x.anima("balanca", pe, 0.3)
			local fora = x.P(V(0.3, 0.8 + k % 3 * 0.2, 0.3) * u, info.aura, pe * C(0, 0.24 * u, 0), "bolha", M.Neon)
			fora.Transparency = 0.25
			x.P(V(0.16, 0.5 + k % 3 * 0.12, 0.16) * u, rgb(255, 225, 120), pe * C(0, 0.16 * u, 0), "bolha", M.Neon)
		end
	elseif e.magia == "raio" then -- dois raios correndo em volta
		for l = 0, 1 do
			x.anima("gira", x.topo * A(24 - l * 48, 0, 18), if l == 0 then 3 else -2.4)
			for k = 0, 5 do
				x.P(V(0.07, 0.34, 0.07) * u, claro, x.topo * A(24 - l * 48, 0, 18) * A(0, k * 15, 0) * C(1.34 * u, 0, 0) * A(if k % 2 == 0 then 52 else -52, 0, 0), nil, M.Neon)
			end
		end
	else
		orbita(x, 5, 1.32, A(24, 0, 16), { info.aura, claro })
		orbita(x, 4, 1.44, A(-30, 0, -20), { claro, info.detalhe or info.aura })
	end
	x.anima()
end

-- solta as partículas do elemento em volta de uma peça. forca = 1 é o normal
function Elementos.soltar(pai: Instance, info: any, t: number, forca: number)
	local efeito = Elementos.de(info).efeito
	local criar = if type(efeito) == "string" then EFEITOS[efeito] else efeito
	for _, props in criar(t, info.aura) do
		local e: any = Instance.new("ParticleEmitter")
		e.Name = "Aura"
		for k, v in props do
			e[k] = v
		end
		e.Rate = props.Rate * forca
		e.LightInfluence = if props.Texture == FUMACA then 0.5 else 0
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-90, 90)
		e.Parent = pai
	end
end

return Elementos
