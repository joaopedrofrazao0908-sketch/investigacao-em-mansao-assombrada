-- MAGIA: as animações grandes. Cada elemento tem a sua explosão (furacão de fogo, coroa de água, raios, galáxia...),
-- e aqui também ficam a cerimônia de evolução, a carga da tacada, a subida de nível e a chegada num bioma.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Compartilhado = game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Modelos = require(Compartilhado:WaitForChild("Modelos"))
local Elementos = require(Compartilhado:WaitForChild("Elementos"))
local Magia = {}
Magia.tremor = 0 -- quanto a câmera treme agora (a câmera do Golfe usa)

local V, C = Vector3.new, CFrame.new
local M = Enum.Material
local BRANCO, PRETO, OURO = Color3.new(1, 1, 1), Color3.new(), Color3.fromRGB(255, 205, 60)
local ARCO = Elementos.ARCO
local seno, cosseno, PI = math.sin, math.cos, math.pi
local pasta = Instance.new("Folder")
pasta.Name = "Magia"
pasta.Parent = workspace

---------------------------------------------------------------- ferramentas
-- roda f(t de 0 a 1, segundos) a cada quadro e apaga o grupo no fim
type Cena = { inicio: number, dura: number, f: (number, number) -> (), grupo: Instance }
local cenas: { Cena } = {}
local function cena(dura: number, montar: (Instance) -> (number, number) -> ()): Cena
	local grupo = Instance.new("Folder")
	local f = montar(grupo)
	f(0, 0)
	grupo.Parent = pasta
	local c = { inicio = os.clock(), dura = dura, f = f, grupo = grupo }
	table.insert(cenas, c)
	return c
end
local function peca(pai: Instance, forma: string, tam: Vector3, cor: Color3, transparencia: number?, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Transparency, p.Size = material or M.Neon, cor, transparencia or 0, tam
	if forma == "gota" then
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
	elseif forma == "cilindro" then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Parent = pai
	return p
end
local function trecho(t: number, de: number, ate: number): number -- parte de t, de 0 a 1
	return math.clamp((t - de) / (ate - de), 0, 1)
end
local function solta(t: number): number -- começa rápido e termina devagar
	return 1 - (1 - t) ^ 3
end
local function mola(t: number): number -- passa um pouco do ponto e volta
	local u = t - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end
-- some no fim da cena
local function fim(t: number, base: number): number
	return base + (1 - base) * trecho(t, 0.72, 1)
end
local function onda(pos: Vector3, cor: Color3, tam: number, dura: number, espera: number?)
	task.delay(espera or 0, function()
		cena(dura, function(g)
			local ps = {}
			for k = 1, 20 do
				ps[k] = peca(g, "gota", Vector3.one, if k % 2 == 0 then cor else cor:Lerp(BRANCO, 0.5))
			end
			return function(t)
				local r = tam * solta(t)
				for k, p in ps do
					local a = k / 20 * 2 * PI
					p.Size = V(math.max(0.05, tam * 0.08 * (1 - t)), math.max(0.05, tam * 0.1 * (1 - t)), r * 0.33 + 0.1)
					p.CFrame = C(pos) * CFrame.Angles(0, a, 0) * C(r, 0, 0)
					p.Transparency = t * t
				end
			end
		end)
	end)
end
Magia.onda = onda
-- luz que acende e apaga
local function clarao(pos: Vector3, cor: Color3, alcance: number, dura: number)
	cena(dura, function(g)
		local p = peca(g, "gota", Vector3.one * 0.1, cor, 1)
		p.CFrame = C(pos)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Shadows = cor, math.min(60, alcance), false
		l.Parent = p
		return function(t)
			l.Brightness = 6 * (1 - t)
		end
	end)
end
-- furacão: peças subindo em espiral
local function furacao(pos: Vector3, T: number, cores: { Color3 }, n: number, dura: number, forma: string, material: Enum.Material?, trans: number?, grosso: number?)
	cena(dura, function(g)
		local ps = {}
		for k = 1, n do
			ps[k] = peca(g, forma, Vector3.one, cores[k % #cores + 1], trans, material)
		end
		return function(t, s)
			local cresce = solta(trecho(t, 0, 0.35))
			for k, p in ps do
				local h = (k / n + s * 0.35) % 1
				local a = k * 2.4 + s * (9 - h * 3)
				local r = T * (0.35 + h * 1.5) * cresce
				local tam = T * (0.75 - h * 0.35) * seno(math.max(0.06, h) * PI) * cresce * (grosso or 1) + 0.05
				p.Size = V(tam * 0.4, tam * 0.75, tam * 1.35)
				p.CFrame = C(pos + V(cosseno(a) * r, h * T * 6 * cresce, seno(a) * r)) * CFrame.Angles(0, -a, 0) * CFrame.Angles(-0.45, 0, 0)
				p.Transparency = fim(t, trans or 0.08)
			end
		end
	end)
end
-- pedaços lançados para cima que caem com o peso
local function chafariz(pos: Vector3, T: number, cores: { Color3 }, n: number, dura: number, forma: string, tam: Vector3, material: Enum.Material?)
	cena(dura, function(g)
		local ps, vs = {}, {}
		for k = 1, n do
			ps[k] = peca(g, forma, tam * T * (0.7 + k % 4 * 0.15), cores[k % #cores + 1], 0, material)
			local a = k * 2.4
			vs[k] = V(cosseno(a) * (1.6 + k % 3 * 0.9), 7.5 + k % 5 * 0.9, seno(a) * (1.6 + k % 3 * 0.9)) * T
		end
		return function(t, s)
			for k, p in ps do
				local v = vs[k]
				p.CFrame = C(pos + V(v.X * s, math.max(0, v.Y * s - 6.5 * T * s * s), v.Z * s)) * CFrame.Angles(s * (3 + k % 4), s * (5 - k % 3), k)
				p.Transparency = fim(t, 0)
			end
		end
	end)
end

---------------------------------------------------------------- uma explosão para cada elemento
-- pos = chão, T = tamanho, a = cor da aura, b = cor dos detalhes
local EXPLOSOES: { [string]: (Vector3, number, Color3, Color3) -> () } = {
	fogo = function(pos, T, a, b) -- furacão de fogo
		furacao(pos, T, { a, Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 120, 30), b }, 64, 2.3, "gota", nil, 0.12, 1.75)
		cena(2.1, function(g) -- labaredas em roda
			local ps = {}
			for k = 1, 24 do
				ps[k] = peca(g, "gota", Vector3.one, if k % 2 == 0 then a else Color3.fromRGB(255, 200, 70), 0.1)
			end
			return function(t, s)
				for k, p in ps do
					local ang = k / 24 * 2 * PI + s * 0.8
					local alto = T * (2.5 + k % 3 * 0.7 + seno(s * 13 + k * 2) * 0.55) * solta(trecho(t, 0, 0.2)) * (1 - trecho(t, 0.75, 1)) + 0.05
					p.Size = V(T * 0.8, alto, T * 0.8)
					p.CFrame = C(pos + V(cosseno(ang) * T * 2.3, alto * 0.42, seno(ang) * T * 2.3)) * CFrame.Angles(seno(s * 9 + k) * 0.14, 0, cosseno(s * 8 + k) * 0.14)
					p.Transparency = fim(t, 0.1)
				end
			end
		end)
	end,
	agua = function(pos, T, a, b) -- coroa de água e respingos
		cena(2.2, function(g)
			local ps = {}
			for k = 1, 28 do
				ps[k] = peca(g, "gota", Vector3.one, a:Lerp(BRANCO, k % 4 * 0.2), 0.3, M.Glass)
			end
			return function(t, s)
				for k, p in ps do
					local volta = if k <= 16 then 1 else 0
					local n = if volta == 1 then 16 else 12
					local ang = k / n * 2 * PI + s * (if volta == 1 then 0.7 else -1.1)
					local alto = T * (if volta == 1 then 4.2 else 6.4) * seno(PI * trecho(t, volta * 0.05, 0.85 + volta * 0.1)) * (0.85 + seno(k * 3 + s * 5) * 0.15) + 0.05
					local r = T * (if volta == 1 then 1.9 + t * 1.6 else 0.8 + t * 0.6)
					p.Size = V(T * 0.7, alto, T * 0.5)
					p.CFrame = C(pos + V(cosseno(ang) * r, alto * 0.42, seno(ang) * r)) * CFrame.Angles(0, -ang, 0) * CFrame.Angles(0, 0, -0.3 * volta)
					p.Transparency = fim(t, 0.3)
				end
			end
		end)
		chafariz(pos, T, { BRANCO, a, b }, 22, 1.9, "gota", V(0.3, 0.45, 0.3))
	end,
	gelo = function(pos, T, a, b) -- cristais rompendo o chão
		cena(2.3, function(g)
			local ps = {}
			for k = 1, 26 do
				local cor = if k % 3 == 0 then b:Lerp(BRANCO, 0.4) else a:Lerp(BRANCO, k % 4 * 0.2)
				ps[k] = peca(g, "bloco", Vector3.one, cor, 0.1, if k % 5 == 0 then M.Neon else M.Glass)
			end
			return function(t)
				for k, p in ps do
					local dentro = k <= 9
					local ang = k * 2.4
					local r = T * (if dentro then 0.5 + k * 0.07 else 1.5 + k % 4 * 0.45)
					local sobe = mola(trecho(t, r / T * 0.05, r / T * 0.05 + 0.16)) * (1 - trecho(t, 0.8, 1))
					local alto = T * (if dentro then 5.2 - k * 0.3 else 2.6 - k % 4 * 0.4)
					p.Size = V(T * 0.55, alto, T * 0.55)
					p.CFrame = C(pos + V(cosseno(ang) * r, alto * (sobe - 0.55), seno(ang) * r)) * CFrame.Angles(0, -ang, 0) * CFrame.Angles(0, 0, -r / T * 0.24) * CFrame.Angles(0, k, 0)
					p.Transparency = fim(t, 0.1)
				end
			end
		end)
		furacao(pos, T * 0.9, { BRANCO, a }, 18, 2.3, "gota")
	end,
	raio = function(pos, T, a, b) -- raios caindo do céu
		cena(2, function(g)
			local ps = {}
			for k = 1, 48 do
				ps[k] = peca(g, "bloco", Vector3.one, if k % 8 < 4 then a:Lerp(BRANCO, 0.55) else b:Lerp(BRANCO, 0.3), 1)
			end
			local sorteio = 0
			return function(t, s)
				local vez = math.floor(s * 14)
				if vez == sorteio and s > 0 then
					return
				end
				sorteio = vez -- cada estalo desenha raios novos
				for r = 0, 5 do
					local aceso = t < 0.85 and (vez + r * 2) % 5 < 2
					local ang, longe = r * 1.05 + vez, if r == 0 then 0 else T * 2.4
					local de = pos + V(cosseno(ang) * longe * 1.6, T * 11, seno(ang) * longe * 1.6)
					local ate = pos + V(cosseno(ang) * longe, 0, seno(ang) * longe)
					local antes = de
					for q = 1, 8 do
						local p = ps[r * 8 + q]
						local ponto = de:Lerp(ate, q / 8) + (if q < 8 then V(math.random() - 0.5, 0, math.random() - 0.5) * T * 1.7 else Vector3.zero)
						p.Transparency = if aceso then 0 else 1
						p.Size = V(T * 0.2, T * 0.2, (ponto - antes).Magnitude + 0.1)
						p.CFrame = CFrame.lookAt((antes + ponto) / 2, ponto + V(0.01, 0, 0))
						antes = ponto
					end
				end
			end
		end)
		for k = 0, 3 do
			task.delay(k * 0.35, function()
				clarao(pos + V(0, T * 2, 0), a, T * 12, 0.25)
				onda(pos + V(0, 0.4, 0), a, T * 3.6, 0.5)
			end)
		end
	end,
	cosmico = function(pos, T, a, b) -- galáxia que é engolida e explode
		local meio = pos + V(0, T * 2.6, 0)
		cena(2.6, function(g)
			local ps = {}
			for k = 1, 54 do
				ps[k] = peca(g, "gota", Vector3.one, if k % 5 == 0 then BRANCO elseif k % 2 == 0 then a else b)
			end
			local nucleo = peca(g, "gota", Vector3.one, Color3.fromRGB(24, 12, 40), 0, M.Glass)
			local disco = peca(g, "gota", Vector3.one, b:Lerp(BRANCO, 0.4), 0.2)
			return function(t, s)
				local puxa, estoura = trecho(t, 0, 0.55), trecho(t, 0.55, 1)
				for k, p in ps do
					local f = k / 54
					if estoura == 0 then -- três braços girando para dentro
						local r = T * (0.8 + f * 3.6) * (1 - puxa * puxa * 0.86)
						local ang = k % 3 * 2.094 + f * 3 + s * (2 + 7 * puxa)
						p.CFrame = C(meio) * CFrame.Angles(0.42, 0, 0.2) * C(cosseno(ang) * r, 0, seno(ang) * r) * CFrame.Angles(0, -ang, 0)
						p.Size = V(0.2, 0.2, 0.5 + puxa) * T * (0.5 + 0.4 * trecho(t, 0, 0.1))
					else
						local y = 1 - f * 2
						local w = math.sqrt(1 - y * y)
						local dir = V(cosseno(k * 2.4) * w, y, seno(k * 2.4) * w)
						p.CFrame = CFrame.lookAt(meio + dir * T * 6.5 * solta(estoura), meio + dir * T * 20)
						p.Size = V(0.24, 0.24, 1.5) * T * (1 - estoura * 0.8)
					end
					p.Transparency = trecho(t, 0.8, 1)
				end
				local n = if estoura == 0 then T * 1.7 * solta(puxa) else T * (1.7 + 5 * solta(estoura))
				nucleo.Size, nucleo.CFrame = Vector3.one * (n + 0.05), C(meio)
				nucleo.Color = if estoura > 0 then BRANCO:Lerp(a, estoura) else nucleo.Color
				nucleo.Material = if estoura > 0 then M.Neon else M.Glass
				nucleo.Transparency = if estoura > 0 then 0.3 + 0.7 * trecho(estoura, 0, 0.6) else 0
				disco.Size = V(n * 2.1 + 0.05, T * 0.12, n * 2.1 + 0.05)
				disco.CFrame = C(meio) * CFrame.Angles(0.42, 0, 0.2)
				disco.Transparency = if estoura > 0 then 1 else 0.25
			end
		end)
		task.delay(1.43, function()
			Magia.tremer(0.5)
			onda(meio, a, T * 7, 0.8)
			onda(meio, BRANCO, T * 5, 0.6, 0.12)
			clarao(meio, a, T * 14, 0.7)
		end)
	end,
	natureza = function(pos, T, a, b) -- flor gigante que se abre
		cena(2.5, function(g)
			local ps = {}
			for k = 1, 17 do
				local folha = k > 12
				ps[k] = peca(g, "gota", Vector3.one, if folha then Color3.fromRGB(90, 190, 80) elseif k % 2 == 0 then a else b:Lerp(BRANCO, 0.25), 0, if folha then M.Grass else M.SmoothPlastic)
			end
			local miolo = peca(g, "gota", Vector3.one, Color3.fromRGB(255, 214, 80))
			return function(t, s)
				local nasce, abre = solta(trecho(t, 0, 0.25)), mola(trecho(t, 0.18, 0.55))
				local some = 1 - trecho(t, 0.85, 1)
				local base = pos + V(0, T * 1.1 * nasce, 0)
				for k, p in ps do
					local folha, fora = k > 12, k <= 7
					local n = if folha then 5 elseif fora then 7 else 5
					local ang = k / n * 2 * PI + s * 0.5 + (if fora then 0 else 0.4)
					local abrir = if folha then 1.45 else (if fora then 1.15 else 0.7) * abre
					local alto = T * (if folha then 3 elseif fora then 3.1 else 2.3) * nasce * some + 0.05
					p.Size = V(T * (if folha then 0.7 else 1.35) * nasce * some + 0.05, alto, T * 0.24)
					p.CFrame = C(if folha then pos + V(0, T * 0.3, 0) else base) * CFrame.Angles(0, ang, 0) * CFrame.Angles(abrir, 0, 0) * C(0, alto * 0.48, 0)
				end
				miolo.Size = Vector3.one * (T * 1.2 * nasce * some * (1 + seno(s * 8) * 0.06) + 0.05)
				miolo.CFrame = C(base + V(0, T * 0.35, 0))
			end
		end)
		furacao(pos, T, { a, b, Color3.fromRGB(150, 220, 100), a:Lerp(BRANCO, 0.5) }, 26, 2.5, "gota", M.SmoothPlastic)
	end,
	sombra = function(pos, T, a, b) -- tentáculos de sombra e um olho de energia
		cena(2.5, function(g)
			local ps = {}
			for k = 1, 63 do
				local q = (k - 1) % 9
				ps[k] = peca(g, "gota", Vector3.one, if q >= 7 then a else a:Lerp(Color3.fromRGB(44, 26, 62), 0.8 - q * 0.06), 0, if q >= 7 then M.Neon else M.SmoothPlastic)
			end
			local orbe = peca(g, "gota", Vector3.one, a)
			return function(t, s)
				local sobe = solta(trecho(t, 0, 0.35)) * (1 - trecho(t, 0.78, 1))
				local function ponto(braco: number, h: number): Vector3
					local ang = braco / 7 * 2 * PI + s * 0.5 + seno(s * 3 + h * 5.6 + braco) * 0.35 * h
					local r = T * (2.4 - h * 1.5 + seno(s * 2.6 + h * 6.4 + braco * 2) * 0.35 * h)
					return pos + V(cosseno(ang) * r, (h * 5.4 + 0.2) * T * sobe - T * 0.5 * (1 - sobe), seno(ang) * r)
				end
				for k, p in ps do -- cada pedaço aponta para o seguinte: vira um tentáculo contínuo
					local braco, h = math.floor((k - 1) / 9), (k - 1) % 9 / 8
					local de, ate = ponto(braco, h), ponto(braco, h + 0.125)
					local tam = T * (0.85 - h * 0.68) * (0.1 + 0.9 * sobe)
					p.Size = V(tam, tam, (ate - de).Magnitude * 1.7 + tam * 0.6)
					p.CFrame = CFrame.lookAt((de + ate) / 2, ate + V(0.01, 0, 0))
				end
				local o = T * (1.3 + seno(s * 11) * 0.14) * sobe + 0.05
				orbe.Size = V(o, o, o)
				orbe.CFrame = C(pos + V(0, T * 3.6 * sobe, 0))
			end
		end)
		furacao(pos, T * 0.8, { a:Lerp(PRETO, 0.35), b }, 16, 2.4, "gota", nil, 0.35)
	end,
	luz = function(pos, T, a, b) -- raios de luz girando e chuva de moedas
		cena(2.4, function(g)
			local ps = {}
			for k = 1, 12 do
				ps[k] = peca(g, "gota", Vector3.one, if k % 2 == 0 then a else OURO:Lerp(BRANCO, 0.4), 0.45)
			end
			local pontas = {}
			for k = 1, 4 do
				pontas[k] = peca(g, "gota", Vector3.one, if k <= 2 then BRANCO else OURO)
			end
			return function(t, s)
				local abre = solta(trecho(t, 0, 0.4)) * (1 - trecho(t, 0.8, 1))
				for k, p in ps do
					local alto = T * (9 + k % 3 * 2) * abre + 0.05
					p.Size = V(T * 0.5, alto, T * 0.5)
					p.CFrame = C(pos) * CFrame.Angles(0, k / 12 * 2 * PI + s * 1.3, 0) * CFrame.Angles(0.32 + k % 2 * 0.28, 0, 0) * C(0, alto * 0.5, 0)
					p.Transparency = fim(t, 0.5)
				end
				for k, p in pontas do -- estrela
					local tam = T * (if k <= 2 then 4 else 2.6) * abre * (1 + seno(s * 9) * 0.08) + 0.05
					p.Size = V(T * 0.42, tam, T * 0.42)
					p.CFrame = C(pos + V(0, T * 3, 0)) * CFrame.Angles(0, s * 2.4, 0) * CFrame.Angles(0, 0, k * PI / 2 + (if k > 2 then PI / 4 else 0))
				end
			end
		end)
		chafariz(pos, T, { OURO, OURO:Lerp(BRANCO, 0.35) }, 24, 2, "cilindro", V(0.12, 0.62, 0.62), M.Metal)
	end,
	terra = function(pos, T, a, b) -- meteoro
		cena(0.45, function(g)
			local rocha = peca(g, "gota", V(2, 1.8, 2) * T, Color3.fromRGB(96, 80, 74), 0, M.Rock)
			local cauda = {}
			for k = 1, 9 do
				cauda[k] = peca(g, "gota", Vector3.one * T * (2.1 - k * 0.2), Color3.fromRGB(255, 220, 110):Lerp(a, k / 9), k * 0.08)
			end
			return function(t, s)
				local vem = V(6, 13, 3) * T
				local p = pos + vem * (1 - t)
				rocha.CFrame = C(p) * CFrame.Angles(s * 9, s * 7, 0)
				for k, x in cauda do
					x.CFrame = C(p + vem.Unit * k * T * 0.75)
				end
			end
		end)
		task.delay(0.45, function()
			Magia.tremer(1)
			clarao(pos + V(0, T, 0), a, T * 13, 0.6)
			onda(pos + V(0, 0.4, 0), a, T * 5.5, 0.8)
			onda(pos + V(0, 0.4, 0), BRANCO, T * 3.5, 0.5, 0.1)
			chafariz(pos, T, { Color3.fromRGB(120, 104, 94), Color3.fromRGB(84, 72, 68), a }, 26, 1.9, "bloco", V(0.6, 0.5, 0.55), M.Rock)
			cena(2, function(g) -- chão rachado em brasa
				local ps = {}
				for k = 1, 27 do
					ps[k] = peca(g, "bloco", Vector3.one, a:Lerp(BRANCO, k % 3 * 0.18))
				end
				return function(t, s)
					local abre = solta(trecho(t, 0, 0.2))
					for k, p in ps do
						local ramo, q = math.floor((k - 1) / 3), (k - 1) % 3
						local ang = ramo / 9 * 2 * PI + (q - 1) * 0.16 * (if ramo % 2 == 0 then 1 else -1)
						p.Size = V(T * (0.34 - q * 0.09), 0.12, T * 1.4 * abre + 0.05)
						p.CFrame = C(pos + V(0, 0.95, 0)) * CFrame.Angles(0, ang, 0) * C(0, 0, (0.8 + q * 1.25) * T * abre) * CFrame.Angles(0, (q - 1) * 0.5, 0)
						p.Transparency = fim(t, 0.05 + 0.15 * seno(s * 10 + k))
					end
				end
			end)
		end)
	end,
	digital = function(pos, T, a, b) -- cubos que montam uma torre e viram pixels
		cena(2.4, function(g)
			local ps = {}
			for k = 1, 60 do
				ps[k] = peca(g, "bloco", Vector3.one, if k % 4 == 0 then BRANCO elseif k % 2 == 0 then a else b)
			end
			return function(t, s)
				for k, p in ps do
					local andar, q = math.floor((k - 1) / 10), (k - 1) % 10
					local chega = mola(trecho(t, andar * 0.06, andar * 0.06 + 0.2))
					local vai = trecho(t, 0.66, 1)
					local ang = q / 10 * 2 * PI + s * (if andar % 2 == 0 then 1.7 else -1.7)
					local r = T * (1.7 + (1 - chega) * 4 + vai * vai * 5)
					local tam = T * 0.6 * chega * (1 - vai) * (0.8 + 0.2 * seno(s * 12 + q * 2 + andar)) + 0.05
					p.Size = V(tam, tam, tam)
					p.CFrame = C(pos + V(cosseno(ang) * r, T * (0.5 + andar * 1.0) + vai * T * 2 * (k % 3), seno(ang) * r)) * CFrame.Angles(vai * k, -ang + vai * 4, 0)
				end
			end
		end)
	end,
	arco = function(pos, T, a, b) -- arco-íris nascendo e estrelas de todas as cores
		cena(2.5, function(g)
			local ps = {}
			for k = 1, 72 do
				ps[k] = peca(g, "bloco", Vector3.one, ARCO[(k - 1) % 6 + 1], 0.1)
			end
			return function(t, s)
				local cresce = solta(trecho(t, 0, 0.45))
				for k, p in ps do
					local faixa, q = (k - 1) % 6, math.floor((k - 1) / 6)
					local f = (q + 0.5) / 12
					local r = T * (5.2 - faixa * 0.42)
					local ang = f * PI * cresce
					p.Size = V(T * 0.42, r * PI / 12 * 1.1 * cresce + 0.05, T * 0.7)
					p.CFrame = C(pos) * CFrame.Angles(0, 0.35 + s * 0.35, 0) * CFrame.Angles(0, 0, ang) * C(r, 0, 0)
					p.Transparency = fim(t, 0.12)
				end
			end
		end)
		furacao(pos, T * 0.85, ARCO, 30, 2.5, "gota")
	end,
}

function Magia.explodir(info: any, pos: Vector3, tam: number, especial: boolean)
	local a, b = info.aura, info.detalhe or info.brilho or BRANCO
	EXPLOSOES[Elementos.de(info).magia or "luz"](pos, tam, a, b)
	for k = 0, if especial then 3 else 1 do
		onda(pos + V(0, 0.5 + k * 0.1, 0), if k % 2 == 0 then a else b, tam * (4 + k), 0.9, k * 0.2)
	end
	clarao(pos + V(0, tam, 0), a, tam * 10, 0.8)
	Magia.tremer(if especial then 0.7 else 0.4)
end

---------------------------------------------------------------- câmera
Magia.treme = true -- opção do jogador
function Magia.tremer(forca: number)
	if not Magia.treme then
		return
	end
	Magia.tremor = math.max(Magia.tremor, forca)
end
function Magia.balanco(): CFrame -- pequeno desvio para a câmera
	local f = Magia.tremor * 0.022
	return CFrame.Angles((math.random() - 0.5) * f, (math.random() - 0.5) * f, (math.random() - 0.5) * f)
end
-- a lente abre e volta: dá sensação de velocidade
function Magia.zunido(quanto: number, volta: number)
	local c = workspace.CurrentCamera
	c.FieldOfView = 70 + quanto
	TweenService:Create(c, TweenInfo.new(volta, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = 70 }):Play()
end

---------------------------------------------------------------- tacada
-- anel de energia em volta da bola enquanto escolhe a força; valor nil apaga
local carga: { grupo: Instance, ps: { Part } }?
function Magia.carga(pos: Vector3?, info: any, valor: number)
	if not pos then
		if carga then
			carga.grupo:Destroy()
			carga = nil
		end
		return
	end
	if not carga then
		local g = Instance.new("Folder")
		local ps = {}
		for k = 1, 30 do
			ps[k] = peca(g, "gota", Vector3.one, info.aura)
		end
		g.Parent = pasta
		carga = { grupo = g, ps = ps }
	end
	local t = os.clock()
	local quente = info.aura:Lerp(Color3.fromRGB(255, 70, 40), valor * 0.6)
	for k, p in (carga :: any).ps do
		if k <= 18 then -- anel no chão, mais rápido com mais força
			local a = k / 18 * 2 * PI + t * (1 + valor * 7)
			local r = 2.6 + valor * 1.6
			p.Size = V(0.14 + valor * 0.2, 0.12, 0.7)
			p.CFrame = C(pos + V(cosseno(a) * r, 0.55, seno(a) * r)) * CFrame.Angles(0, -a, 0)
		else -- energia subindo e sendo puxada para a bola
			local h = (t * (0.8 + valor * 1.6) + k * 0.37) % 1
			local a = k * 2.4 + t * 3
			local r = (1 - h) * (3.6 + valor * 2)
			p.Size = V(0.12, 0.12, 0.5 + valor * 0.8) * (0.4 + h)
			p.CFrame = CFrame.lookAt(pos + V(cosseno(a) * r, 0.4 + (1 - h) * 3 + 0.8, seno(a) * r), pos + V(0, 1.2, 0))
		end
		p.Color = quente
		p.Transparency = 0.15 + (1 - valor) * 0.35
	end
end
-- luzes em espiral e argolas que a bola vai deixando no caminho; devolve a função para chamar a cada quadro
function Magia.rastro(info: any, pai: Instance): (Vector3, Vector3, number) -> ()
	local luzes = {}
	local tam = math.max(0.9, info.raio) -- a bola é pequena: o rastro ajuda a ver onde ela está
	for k = 1, 4 do
		luzes[k] = peca(pai, "gota", Vector3.one * tam * 0.32, if k % 2 == 0 then info.aura else (info.detalhe or BRANCO))
	end
	local proxima = 0.12
	return function(pos, dir, t)
		local olhar = CFrame.lookAt(pos, pos + dir)
		for k, p in luzes do
			local a = t * 15 + k * PI / 2
			p.CFrame = olhar * C(cosseno(a) * tam * 0.95, seno(a) * tam * 0.95, 0)
		end
		if t > proxima and t < 1.6 then
			proxima += 0.16
			local cor = info.aura
			cena(0.55, function(g)
				local ps = {}
				for k = 1, 12 do
					ps[k] = peca(g, "gota", Vector3.one, if k % 2 == 0 then cor else cor:Lerp(BRANCO, 0.5))
				end
				return function(q)
					local r = tam * (0.8 + 2.2 * solta(q))
					for k, p in ps do
						p.Size = V(0.16, 0.16, r * 0.55) * (1 - q * 0.6)
						p.CFrame = olhar * CFrame.Angles(0, 0, k / 12 * 2 * PI) * C(r, 0, 0) * CFrame.Angles(PI / 2, 0, 0)
						p.Transparency = q
					end
				end
			end)
		end
	end
end

---------------------------------------------------------------- treino, nível e chegada
-- no alto da levantada: argola no chão e energia entrando no corpo
function Magia.levantou(raiz: BasePart, info: any)
	local pe = raiz.Position - V(0, 2.7, 0)
	onda(pe, info.aura, 6, 0.55)
	cena(0.5, function(g)
		local ps = {}
		for k = 1, 12 do
			ps[k] = peca(g, "gota", Vector3.one, if k % 3 == 0 then BRANCO else info.aura)
		end
		return function(t)
			local meio = raiz.Position
			for k, p in ps do
				local a = k * 2.4 + t * 4
				local r = 5 * (1 - t) + 0.4
				p.Size = V(0.16, 0.16, 0.9) * (1 - t * 0.5)
				p.CFrame = CFrame.lookAt(meio + V(cosseno(a) * r, (k % 5 - 2) * (1 - t), seno(a) * r), meio)
				p.Transparency = t * 0.5
			end
		end
	end)
end
-- colunas e argolas subindo em volta do corpo
function Magia.coluna(raiz: BasePart, cor: Color3, cor2: Color3)
	cena(1.6, function(g)
		local ps = {}
		for k = 1, 42 do
			ps[k] = peca(g, "gota", Vector3.one, if k % 2 == 0 then cor else cor2)
		end
		local luz = peca(g, "cilindro", Vector3.one, cor:Lerp(BRANCO, 0.4), 0.6)
		return function(t, s)
			local pe = raiz.Position - V(0, 2.8, 0)
			for k, p in ps do
				if k <= 24 then -- duas fitas em espiral
					local f = (k - 1) // 2 / 12
					local h = f * 9 * solta(trecho(t, 0, 0.5))
					local a = (k % 2) * PI + f * 7 + s * 8
					local r = 2.6 - f * 1.2
					p.Size = V(0.2, 0.35, 1.1) * (1 - trecho(t, 0.7, 1) * 0.9)
					p.CFrame = C(pe + V(cosseno(a) * r, h, seno(a) * r)) * CFrame.Angles(0, -a, 0) * CFrame.Angles(-0.5, 0, 0)
				else -- argola que sobe
					local a = k / 18 * 2 * PI
					p.Size = V(0.16, 0.16, 1.1)
					p.CFrame = C(pe + V(cosseno(a) * 3, solta(t) * 9, seno(a) * 3)) * CFrame.Angles(0, -a, 0)
				end
				p.Transparency = fim(t, 0.05)
			end
			luz.Size = V(22 * solta(trecho(t, 0, 0.3)) + 0.1, 4.6 * (1 - t) + 0.05, 4.6 * (1 - t) + 0.05)
			luz.CFrame = C(pe + V(0, luz.Size.X / 2, 0)) * CFrame.Angles(0, 0, PI / 2)
			luz.Transparency = 0.6 + 0.4 * t
		end
	end)
	onda(raiz.Position - V(0, 2.7, 0), cor, 9, 0.8)
end

---------------------------------------------------------------- cerimônia de evolução
-- o item antigo sobe girando, puxa energia, explode e vira o novo. "livre" diz se ainda pode mexer na câmera
local vezEvolucao = 0
function Magia.evoluir(campo: string, n: number, pos: Vector3, livre: () -> boolean, devolver: () -> (), aoNascer: () -> ())
	vezEvolucao += 1
	local vez = vezEvolucao
	local lista = if campo == "taco" then Config.tacos elseif campo == "halter" then Config.halteres else Config.bolas
	local info = lista[n]
	local criar = (if campo == "taco" then Modelos.taco elseif campo == "halter" then Modelos.halter else function(k: number): Model
		return Modelos.bola(k, 2.2) -- grande, para ver de perto
	end) :: (number) -> Model
	local palco = pos + V(0, 8, -17)
	local chao = pos + V(0, 0.3, -17)
	local function lugar(giro: number, sobe: number): CFrame
		local cf = C(palco + V(0, sobe, 0)) * CFrame.Angles(0, giro, 0)
		return if campo == "taco" then cf * CFrame.Angles(0, 0, 0.5) * C(0, 1.9 * (0.9 + math.min(n, 15) * 0.055), 0) else cf * CFrame.Angles(0.2, 0, 0)
	end
	local grupo = Instance.new("Folder")
	grupo.Name = "Evolucao"
	local velho, novo = criar(math.max(1, n - 1)), nil :: Model?
	local vr = (velho.PrimaryPart :: BasePart).CFrame.Rotation
	velho.Parent = grupo
	local fios = {}
	for k = 1, 26 do
		fios[k] = peca(grupo, "gota", Vector3.one, if k % 3 == 0 then BRANCO else info.aura)
	end
	local casulo = peca(grupo, "gota", Vector3.one * 0.05, BRANCO, 0.2)
	casulo.CFrame = C(palco)
	grupo.Parent = pasta
	task.spawn(function()
		local ini = os.clock()
		local minhaCamera = livre()
		local NASCE, TOTAL = 1.05, 3.1
		while true do
			RunService.RenderStepped:Wait()
			local s = os.clock() - ini
			if s > TOTAL or vez ~= vezEvolucao then
				break
			end
			if s < NASCE then
				local t = s / NASCE
				velho:PivotTo(lugar(s * s * 13, (1 - solta(math.min(1, t * 2))) * -6) * vr)
				casulo.Size = Vector3.one * (0.05 + 7.5 * t ^ 4)
				casulo.Transparency = 0.75 - 0.75 * t
				for k, p in fios do
					local h = (s * 1.7 + k * 0.37) % 1
					local y = 1 - (k % 13) / 6
					local w = math.sqrt(math.max(0, 1 - y * y))
					local a = k * 2.4 + s * 2
					local dir = V(cosseno(a) * w, y, seno(a) * w)
					p.Size = V(0.13, 0.13, 1.6) * (0.3 + t)
					p.CFrame = CFrame.lookAt(palco + dir * (11 * (1 - h) + 1), palco)
					p.Transparency = 1 - h * t
				end
			else
				if not novo then
					velho:Destroy()
					local m = criar(n)
					vr = (m.PrimaryPart :: BasePart).CFrame.Rotation
					Modelos.contornar(m, info.aura)
					m:PivotTo(lugar(0, 0) * vr)
					m.Parent = grupo
					novo = m
					for _, p in fios do
						p:Destroy()
					end
					table.clear(fios)
					Magia.explodir(info, chao - V(0, 0, 8), 1.7, true) -- atrás do item, para não tampar
					onda(palco, info.aura, 11, 0.8)
					onda(palco, BRANCO, 8, 0.6, 0.1)
					if minhaCamera and livre() then
						Magia.zunido(18, 0.7)
					end
					aoNascer()
				end
				local q = trecho(s, NASCE, NASCE + 0.5)
				casulo.Size = Vector3.one * (7.5 + 9 * solta(q))
				casulo.Transparency = math.min(1, 0.1 + q)
				local sai = trecho(s, TOTAL - 0.35, TOTAL);
				(novo :: Model):PivotTo(lugar((s - NASCE) * 1.5 + (1 - q) ^ 2 * 9, seno(s * 2.4) * 0.3 + sai * sai * 22) * vr)
			end
			if minhaCamera then
				if livre() then -- a câmera dá uma volta em torno do item
					local c = workspace.CurrentCamera
					c.CameraType = Enum.CameraType.Scriptable
					local a = 0.75 - s * 0.42
					local longe = 13.5 - 2.5 * trecho(s, 0, NASCE)
					c.CFrame = c.CFrame:Lerp(CFrame.lookAt(palco + V(seno(a) * longe, 2.4, cosseno(a) * longe), palco - V(0, 0.6, 0)), if s < 0.3 then 0.14 else 0.3) * Magia.balanco()
				else
					minhaCamera = false -- começou uma tacada: solta a câmera
				end
			end
		end
		grupo:Destroy()
		if minhaCamera and vez == vezEvolucao and livre() then
			devolver()
		end
	end)
end

function Magia.iniciar()
	RunService.RenderStepped:Connect(function(dt)
		Magia.tremor = math.max(0, Magia.tremor - dt * 1.3)
		local agora = os.clock()
		for k = #cenas, 1, -1 do
			local c = cenas[k]
			local s = agora - c.inicio
			if s >= c.dura then
				table.remove(cenas, k)
				c.grupo:Destroy()
			else
				c.f(s / c.dura, s)
			end
		end
	end)
end

return Magia
