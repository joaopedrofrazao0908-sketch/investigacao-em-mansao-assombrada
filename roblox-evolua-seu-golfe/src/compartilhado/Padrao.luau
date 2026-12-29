-- PADRÃO: o desenho que todo item segue, em qualquer tema: galáxias em espiral, constelações,
-- anéis de luz em órbita, fita de energia, runas e o pingente de estrela. Só as cores mudam.
local Elementos = require(script.Parent.Elementos)
local Padrao = {}
local V, C = Vector3.new, CFrame.new
local M = Enum.Material
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new()
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function A(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local DEITADO = A(0, 0, 90)

-- corpo = cor principal; fundo = tom mais escuro; claro = quinas; luz1 e luz2 = as duas cores do brilho
export type Cores = { corpo: Color3, fundo: Color3, claro: Color3, luz1: Color3, luz2: Color3, metal: Color3, mat: Enum.Material?, arco: boolean }
local COSMICOS = {
	cosmico = { rgb(74, 62, 176), rgb(92, 48, 150), rgb(92, 138, 236), rgb(84, 226, 255), rgb(226, 120, 255) },
	galaxia = { rgb(128, 66, 190), rgb(74, 46, 150), rgb(196, 112, 236), rgb(255, 130, 224), rgb(120, 190, 255) },
}
function Padrao.cores(info: any, base: Color3): Cores
	local e = Elementos.de(info)
	local certo = COSMICOS[info.elemento]
	local mat = if e.mat == M.Glass then nil else e.mat -- vidro empilhado some; a casca lisa mostra o desenho
	local metal = e.metal:Lerp(rgb(206, 212, 226), 0.25)
	if certo then
		return { corpo = certo[1], fundo = certo[2], claro = certo[3], luz1 = certo[4], luz2 = certo[5], metal = rgb(168, 172, 214), mat = mat, arco = false }
	end
	local cor = e.cor or base
	local luz1, luz2 = info.aura, info.detalhe or info.brilho or info.aura:Lerp(BRANCO, 0.5)
	return {
		corpo = cor, fundo = cor:Lerp(luz2, 0.15):Lerp(PRETO, 0.36), claro = cor:Lerp(luz1, 0.4):Lerp(BRANCO, 0.12),
		luz1 = luz1, luz2 = luz2, metal = metal, mat = mat,
		arco = info.elemento == "arcoiris" or info.elemento == "unicornio",
	}
end
-- vai de uma luz até a outra e volta (f de 0 a 1); o Arco-Íris passa por todas as cores
local function tom(c: Cores, f: number): Color3
	if c.arco then
		return Elementos.ARCO[math.floor(f * #Elementos.ARCO) % #Elementos.ARCO + 1]
	end
	-- no meio do caminho as duas cores juntas ficariam cinza: tira o branco para continuar vivo
	local x = c.luz1:Lerp(c.luz2, 0.5 - 0.5 * math.cos(f * math.pi * 2))
	local menor, maior = math.min(x.R, x.G, x.B) * 0.45, math.max(x.R, x.G, x.B, 0.01)
	local k = maior / (maior - menor)
	return Color3.new((x.R - menor) * k, (x.G - menor) * k, (x.B - menor) * k)
end
Padrao.tom = tom

-- anel de luz em volta do eixo Y; "largo" é a largura da faixa
function Padrao.anel(P: any, anima: any, eixo: CFrame, raio: number, partes: number, largo: number, some: number, c: Cores, giro: number)
	anima("gira", eixo, giro)
	local passo = 2 * math.pi * raio / partes
	for k = 0, partes - 1 do
		local p = P(V(passo * 1.06, largo * 0.3, largo), tom(c, k / partes), eixo * A(0, k * 360 / partes, 0) * C(0, 0, raio), nil, M.Neon)
		p.Transparency = some
	end
	anima()
end

-- galáxia em espiral no plano XY (o eixo Z aponta para fora)
function Padrao.galaxia(P: any, anima: any, cf: CFrame, r: number, pontos: number, c: Cores, gira: boolean)
	if gira then
		anima("roda", cf, 0.7)
	end
	for b = 0, 1 do
		for k = 1, pontos do
			local f = k / pontos
			local giro = cf * A(0, 0, b * 180 + f * 165)
			P(V(0.42, 0.2, 0.06) * r * (1.15 - f * 0.4), if k <= pontos / 2 then c.luz2:Lerp(BRANCO, 0.25) else c.luz1, giro * C(r * (0.18 + f * 0.8), 0, 0) * A(0, 0, 62), "bolha", M.Neon)
		end
	end
	P(V(0.5, 0.5, 0.14) * r, c.luz2:Lerp(BRANCO, 0.45), cf, "bolha", M.Neon)
	P(V(0.28, 0.28, 0.2) * r, rgb(255, 246, 226), cf, "bolha", M.Neon)
	anima()
end

-- estrelinha de quatro pontas (eixo Z para fora)
function Padrao.estrela(P: any, cf: CFrame, t: number, cor: Color3)
	P(V(0.24, 1, 0.24) * t, cor, cf, "bolha", M.Neon)
	P(V(0.8, 0.22, 0.22) * t, cor, cf, "bolha", M.Neon)
end

-- constelação: estrelas ligadas por linhas. onde(x, y) devolve o ponto na superfície, com Z para fora
local DESENHOS = {
	{ V(-0.5, 0.36, 0), V(-0.12, 0.05, 0), V(0.34, 0.2, 0), V(0.16, -0.44, 0) },
	{ V(-0.42, -0.36, 0), V(-0.2, 0.3, 0), V(0.24, 0.02, 0), V(0.5, 0.42, 0) },
}
function Padrao.constelacao(P: any, onde: (number, number) -> CFrame, t: number, desenho: number, u: number)
	local antes: Vector3?
	for k, d in DESENHOS[desenho % #DESENHOS + 1] do
		local cf = onde(d.X * t, d.Y * t)
		P(V(0.09, 0.09, 0.05) * u * (if k % 2 == 0 then 1.35 else 1), BRANCO, cf, "bolha", M.Neon)
		if antes then
			local p = cf.Position
			P(V(0.016, 0.016, (p - antes).Magnitude / u) * u, rgb(214, 232, 255), CFrame.lookAt((p + antes) / 2, p, cf.LookVector), nil, M.Neon)
		end
		antes = cf.Position
	end
end

-- pingente de estrela pendurado num elo
function Padrao.pingente(P: any, anima: any, gancho: CFrame, t: number, c: Cores)
	anima("balanca", gancho, 0.35)
	P(V(0.05, 0.2, 0.2) * t, c.metal, gancho * C(0, -0.08 * t, 0) * A(0, 90, 0), "cilindro", M.Metal)
	P(V(0.05, 0.16, 0.05) * t, c.metal, gancho * C(0, -0.22 * t, 0), nil, M.Metal)
	local meio = gancho * C(0, -0.62 * t, 0)
	Padrao.estrela(P, meio, 0.72 * t, c.luz1:Lerp(BRANCO, 0.4))
	P(V(0.24, 0.24, 0.26) * t, BRANCO, meio, "bolha", M.Neon)
	anima()
end

-- placa de oito lados deitada no eixo Z
local function octogono(P: any, z: number, d: number, grosso: number, cor: Color3, c: Cores): BasePart
	local primeira
	for k = 0, 3 do
		local p = P(V(d, d * 0.4142, grosso + k * 0.006), cor, C(0, 0, z) * A(0, 0, k * 45), nil, c.mat)
		p.Reflectance = math.max(p.Reflectance, 0.08)
		primeira = primeira or p
	end
	return primeira
end

-- halter: punho com painel aceso e três placas em degraus de cada lado. Devolve os pesos
function Padrao.halter(P: any, anima: any, c: Cores, simples: boolean): { BasePart }
	local EM_Z = A(0, 90, 0)
	P(V(2.3, 0.2, 0.2), c.metal, EM_Z, "cilindro", M.Metal) -- barra (raiz)
	P(V(0.78, 0.27, 0.27), c.fundo, EM_Z, "cilindro", c.mat)
	for k = -4, 4 do -- punho trançado
		if math.abs(k) > 1 and not simples then
			P(V(0.03, 0.29, 0.29), c.corpo:Lerp(PRETO, 0.3), C(0, 0, k * 0.085) * A(0, 0, k * 40) * A(12, 0, 0) * EM_Z, "cilindro", c.mat)
		end
	end
	for k = 0, 3 do -- painel aceso com moldura de metal
		local lado = A(0, 0, k * 90)
		P(V(0.13, 0.03, 0.42), c.metal, lado * C(0, 0.128, 0), nil, M.Metal)
		P(V(0.05, 0.035, 0.46), tom(c, k / 4), lado * C(0, 0.135, 0), nil, M.Neon)
	end
	local pesos = {}
	for _, l in { -1, 1 } do
		-- colar em dois degraus
		P(V(0.1, 0.36, 0.36), c.metal, C(0, 0, l * 0.4) * EM_Z, "cilindro", M.Metal)
		P(V(0.05, 0.41, 0.41), c.luz1, C(0, 0, l * 0.45) * EM_Z, "cilindro", M.Neon)
		P(V(0.08, 0.5, 0.5), c.metal, C(0, 0, l * 0.5) * EM_Z, "cilindro", M.Metal)
		for k, d in { { 0.69, 1.46, 0.27 }, { 0.93, 1.2, 0.2 }, { 1.1, 0.94, 0.14 } } do
			local quina = if k == 1 then c.claro elseif k == 2 then c.corpo:Lerp(c.claro, 0.35) else c.claro:Lerp(c.luz2, 0.3)
			local p = octogono(P, l * d[1], d[2], d[3], quina, c)
			if k == 1 then
				table.insert(pesos, p)
			end
			local face = P(V(d[3] + 0.05, d[2] * 0.84, d[2] * 0.84), if k == 2 then c.fundo else c.corpo:Lerp(c.fundo, 0.5), C(0, 0, l * d[1]) * EM_Z, "cilindro", c.mat)
			face.Reflectance = math.max(face.Reflectance, 0.06)
		end
		-- porca sextavada e cristal na ponta
		for k = 0, 2 do
			P(V(0.42, 0.2425, 0.16 + k * 0.006), c.metal, C(0, 0, l * 1.24) * A(0, 0, k * 60), nil, M.Metal)
		end
		P(V(0.2, 0.2, 0.18), c.luz1:Lerp(BRANCO, 0.3), C(0, 0, l * 1.37) * A(0, 0, 45), nil, M.Neon)
		-- galáxias viradas para o punho e uma na placa de fora
		local dentro = C(0, 0, l * 0.525) * A(0, if l > 0 then 180 else 0, 0)
		Padrao.galaxia(P, anima, dentro * C(0.34, 0.2, 0), 0.25, 3, c, true)
		if not simples then
			Padrao.galaxia(P, anima, dentro * C(-0.36, -0.2, 0), 0.22, 3, c, true)
			for k = 0, 4 do -- estrelas soltas na face
				local a = 2.1 + k * 0.42 + (if k > 2 then 2 else 0)
				P(V(0.05, 0.05, 0.03), BRANCO, dentro * C(math.cos(a) * 0.48, math.sin(a) * 0.48, 0.004), "bolha", M.Neon)
			end
		end
		for k = 0, if simples then 1 else 3 do -- constelações nas quinas
			local lado = C(0, 0, l * 0.69) * A(0, 0, (if simples then k * 180 else k * 90) + (if l > 0 then 0 else 45)) * C(0, 0.735, 0) * A(-90, 0, 0)
			if simples then
				Padrao.estrela(P, lado * A(0, 0, 45), 0.14, BRANCO)
			else
				Padrao.constelacao(P, function(x, y)
					return lado * C(x, y * 0.42, 0)
				end, 0.44, k, 0.6)
			end
		end
		-- anel em órbita, inclinado para lados opostos
		local eixo = C(0, 0, l * 0.86) * A(0, 0, l * 16) * A(l * 20, 0, 0)
		Padrao.anel(P, anima, eixo, 1.0, if simples then 14 else 20, 0.07, 0.25, c, l * 0.9)
		if not simples then
			Padrao.anel(P, anima, eixo, 1.13, 20, 0.03, 0.4, c, l * 0.9)
		end
	end
	Padrao.pingente(P, anima, C(0, -0.13, 1.4), 0.42, c)
	return pesos
end

-- taco: punho com runas, cabo em degradê com fita de energia e cabeça de driver com núcleo aceso. Devolve a cabeça
function Padrao.taco(P: any, anima: any, c: Cores, simples: boolean): (BasePart, CFrame, Vector3)
	-- punho enfaixado
	P(V(1.3, 0.24, 0.24), c.fundo, C(0, -0.18, 0) * DEITADO, "cilindro", c.mat) -- raiz
	for k = 0, 4 do
		P(V(0.21, 0.285 - k * 0.008, 0.285 - k * 0.008), if k % 2 == 0 then c.corpo else c.corpo:Lerp(c.luz2, 0.3):Lerp(PRETO, 0.15), C(0, 0.32 - k * 0.245, 0) * A(9, 0, 9) * DEITADO, "cilindro", c.mat)
	end
	for k = 0, if simples then 4 else 8 do -- runas acesas em volta do punho
		local a = k * 137
		local lado = C(0, 0.36 - k * (if simples then 0.24 else 0.122), 0) * A(0, a, 0) * C(0, 0, 0.142)
		if k % 3 == 0 then
			Padrao.estrela(P, lado, 0.13, c.luz1:Lerp(BRANCO, 0.5))
		else
			P(V(0.018, 0.1, 0.02), tom(c, k / 9), lado * A(0, 0, 32), nil, M.Neon)
			P(V(0.018, 0.07, 0.02), tom(c, k / 9), lado * C(0.03, 0.015, 0) * A(0, 0, -40), nil, M.Neon)
		end
	end
	P(V(0.16, 0.32, 0.32), c.metal, C(0, 0.54, 0) * DEITADO, "cilindro", M.Metal)
	P(V(0.03, 0.335, 0.335), c.luz1, C(0, 0.53, 0) * DEITADO, "cilindro", M.Neon)
	P(V(0.04, 0.25, 0.25), c.claro, C(0, 0.63, 0) * DEITADO, "cilindro", M.Metal)
	P(V(0.18, 0.28, 0.28), c.metal, C(0, -0.9, 0) * DEITADO, "cilindro", M.Metal)
	P(V(0.03, 0.295, 0.295), c.luz2, C(0, -0.9, 0) * DEITADO, "cilindro", M.Neon)
	Padrao.pingente(P, anima, C(0, 0.5, 0.19), 0.5, c)
	-- cabo em degradê, com faixas de metal na diagonal
	for k = 0, 5 do
		local d = 0.175 - k * 0.006
		local p = P(V(0.35, d, d), if k % 3 == 2 then tom(c, k * 0.1 - 0.1):Lerp(c.corpo, 0.3) else c.fundo:Lerp(c.corpo, k % 3 * 0.7), C(0, -1.13 - k * 0.335, 0) * DEITADO, "cilindro", if k % 3 == 2 then M.Neon else c.mat)
		p.Reflectance = if k % 3 == 2 then 0 else 0.12
		if k % 2 == 1 then
			for q = 0, if simples then 0 else 1 do
				P(V(0.05, d + 0.045, d + 0.075), c.metal, C(0, -1.06 - k * 0.335 - q * 0.12, 0) * A(0, 0, 28) * DEITADO, "cilindro", M.Metal)
			end
		end
	end
	-- fita de energia subindo em espiral
	anima("gira", C(0, -2, 0), 1.1)
	local partes = if simples then 18 else 30
	local function fita(f: number): Vector3
		local raio = 0.22 + math.sin(f * math.pi) * 0.2
		return V(math.sin(f * 13) * raio, -0.7 - f * 2.45, math.cos(f * 13) * raio)
	end
	for k = 0, partes - 1 do
		local a, b = fita(k / partes), fita((k + 1) / partes)
		local p = P(V(0.022, 0.03 + 0.1 * math.sin((k + 0.5) / partes * math.pi), (b - a).Magnitude * 1.12), tom(c, k / partes * 1.5 % 1), CFrame.lookAt((a + b) / 2, b), nil, M.Neon)
		p.Transparency = 0.3
	end
	anima()
	Padrao.anel(P, anima, C(0, -1.75, 0) * A(16, 0, 14), 0.52, if simples then 12 else 16, 0.05, 0.3, c, -1.3)
	-- encaixe de metal e pescoço
	P(V(0.2, 0.27, 0.27), c.metal, C(0, -3.0, 0) * DEITADO, "cilindro", M.Metal)
	P(V(0.03, 0.285, 0.285), c.luz1, C(0, -3.0, 0) * DEITADO, "cilindro", M.Neon)
	P(V(0.3, 0.62, 0.36), c.corpo, C(0, -3.2, -0.08) * A(18, 0, 0), "bolha", c.mat)
	-- cabeça: corpo redondo, sola de metal e, dos dois lados, a face com o núcleo aceso
	local base = C(0, -3.45, -0.56)
	local meio = V(0.58, 0.44, 0.92)
	local cabeca = P(meio * 2, c.corpo, base, "bolha", c.mat)
	cabeca.Reflectance = 0.1
	P(V(1.1, 0.5, 1.7), c.fundo, base * C(0, -0.13, 0), "bolha", c.mat)
	P(V(1.0, 0.2, 1.56), c.metal, base * C(0, -0.31, 0), "bolha", M.Metal)
	for _, l in { -1, 1 } do
		local face = base * C(l * 0.47, -0.02, 0) * A(0, l * 90, 0) * A(8, 0, 0) -- Z para fora
		P(V(1.36, 0.7, 0.16), c.metal, face, "bolha", M.Metal)
		P(V(1.24, 0.6, 0.2), c.fundo:Lerp(PRETO, 0.12), face * C(0, 0, 0.005), "bolha", c.mat)
		local fora = face * C(0, 0, 0.1)
		for k, d in { 0.36, 0.3, 0.21, 0.13 } do
			P(V(0.02 + k * 0.012, d, d), ({ c.luz1, c.fundo, c.luz1:Lerp(BRANCO, 0.25), BRANCO })[k], fora * A(0, 90, 0), "cilindro", if k == 2 then c.mat else M.Neon)
		end
		for _, q in { -1, 1 } do -- ranhuras acesas
			for k = -1, 1 do
				P(V(0.2 - math.abs(k) * 0.03, 0.022, 0.03), tom(c, 0.25 + q * 0.25), fora * C(q * (0.36 - math.abs(k) * 0.02), k * 0.1, -0.03) * A(0, q * 12, 0), nil, M.Neon)
			end
		end
	end
	for k, g in { { 0.2, -0.45 }, { -0.16, 0.42 } } do -- nebulosa na casca
		P(meio * 1.86, c.corpo:Lerp(if k == 1 then c.luz1 else c.luz2, 0.22), base * C(g[1] * 0.16, meio.Y * 0.075, g[2] * 0.16), "bolha", c.mat)
	end
	-- em cima: galáxia e constelações acompanhando a curva da cabeça
	local function casca(x: number, z: number, y: number): CFrame
		local alto = math.sqrt(math.max(0, 1 - (x / meio.X) ^ 2 - (z / meio.Z) ^ 2)) * meio.Y * y
		local p = V(x, alto, z)
		local n = V(x / meio.X ^ 2, alto / meio.Y ^ 2, z / meio.Z ^ 2).Unit
		return base * CFrame.lookAt(p + n * 0.012, p - n, V(0, 0, 1))
	end
	Padrao.galaxia(P, anima, casca(0, 0.02, 1), 0.36, if simples then 3 else 4, c, false)
	Padrao.constelacao(P, function(x, y)
		return casca(x * 0.8, -0.56 + y, 1)
	end, 0.42, 0, 0.7)
	if not simples then
		Padrao.constelacao(P, function(x, y)
			return casca(x * 0.6 + 0.02, 0.5 + y * 0.8, 1)
		end, 0.36, 1, 0.6)
	end
	-- anel em órbita da cabeça
	local eixo = base * A(0, 0, -34) * A(14, 0, 0)
	Padrao.anel(P, anima, eixo, 1.04, if simples then 18 else 24, 0.07, 0.25, c, 0.9)
	if not simples then
		Padrao.anel(P, anima, eixo, 1.17, 24, 0.03, 0.4, c, 0.9)
	end
	return cabeca, base, meio
end

-- bola: covinhas em degradê, galáxias, constelações, uma estrela acesa na frente e o anel em volta
function Padrao.bola(P: any, anima: any, c: Cores, simples: boolean): BasePart
	local corpo = P(V(2, 2, 2), c.corpo, C(), "bolha", c.mat)
	corpo.Reflectance = 0.08
	local LUZ = V(-0.45, 0.75, -0.5).Unit
	for k = 0, if simples then -1 else 6 do -- manchas de nebulosa debaixo das covinhas
		local d = V(math.cos(k * 2.4) * 0.8, 0.75 - k * 0.25, math.sin(k * 2.4) * 0.8).Unit
		P(V(1, 1, 1) * (1.88 - k % 3 * 0.07), c.corpo:Lerp(if k % 2 == 0 then c.luz1 else c.luz2, 0.22):Lerp(PRETO, 0.06), C(d * (0.072 + k % 3 * 0.035)), "bolha", c.mat)
	end
	local covas = if simples then 40 else 90
	for k = 0, covas - 1 do
		local y = 1 - (k + 0.5) / covas * 2
		local a, r = k * 2.39996, math.sqrt(1 - y * y)
		local d = V(math.cos(a) * r, y, math.sin(a) * r)
		local f = (d:Dot(LUZ) * 0.5 + 0.5) ^ 2
		P(V(1, 1, 0.2) * (if simples then 0.3 else 0.25), c.fundo:Lerp(c.luz2, k % 3 * 0.07):Lerp(c.claro, f * 0.9), CFrame.lookAt(d * 1.008, Vector3.zero) * A(0, 180, 0), "bolha", c.mat)
	end
	-- ponto da bola a "x" graus para o lado e "y" para cima, visto de frente (-Z)
	local function onde(x: number, y: number): CFrame
		local d = (A(0, x, 0) * A(-y, 0, 0) * V(0, 0, -1))
		return CFrame.lookAt(d * 1.02, Vector3.zero) * A(0, 180, 0)
	end
	for k, g in { { 50, 24, 0.32 }, { -36, -36, 0.36 }, { 170, 18, 0.36 } } do
		if simples and k == 2 then
			continue
		end
		Padrao.galaxia(P, anima, onde(g[1], g[2]) * A(0, 0, k * 50), g[3], 3, c, true)
	end
	for k, g in { { -40, 24 }, { 46, -28 }, { 116, -6 } } do
		if simples and k > 1 then
			break
		end
		Padrao.constelacao(P, function(x, y)
			return onde(g[1] + x * 57, g[2] + y * 57)
		end, 0.55, k, 1)
	end
	-- estrela principal
	local centro = onde(0, 0)
	P(V(0.03, 0.34, 0.34), c.luz1, centro * A(0, 90, 0), "cilindro", M.Neon)
	P(V(0.26, 0.26, 0.14), BRANCO, centro, "bolha", M.Neon)
	Padrao.estrela(P, centro * C(0, 0, 0.03), 0.62, c.luz1:Lerp(BRANCO, 0.6))
	-- anel de planeta: faixa larga e duas linhas finas
	local eixo = A(-14, 0, 24)
	Padrao.anel(P, anima, eixo, 1.42, if simples then 20 else 28, 0.13, 0.2, c, 0.5)
	if not simples then
		Padrao.anel(P, anima, eixo, 1.6, 28, 0.045, 0.3, c, 0.5)
	end
	anima("orbita", C(), -0.5)
	for k = 0, if simples then 2 else 5 do -- estrelinhas flutuando em volta
		local a = k * (if simples then 120 else 60) + 20
		local r = 1.5 + k % 3 * 0.14
		Padrao.estrela(P, A(0, a, 0) * C(0, 0.95 - k % 4 * 0.6, -r), 0.26 + k % 2 * 0.1, tom(c, k / 6):Lerp(BRANCO, 0.45))
	end
	anima()
	return corpo
end

return Padrao
