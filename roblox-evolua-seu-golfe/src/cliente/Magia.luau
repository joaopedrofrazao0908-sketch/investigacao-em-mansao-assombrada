-- MAGIA: as animações grandes. Cada elemento tem a sua explosão (furacão de fogo, coroa de água, raios, galáxia...),
-- e aqui também ficam a cerimônia de evolução, a carga da tacada, a subida de nível e a chegada num bioma.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Compartilhado = game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Modelos = require(Compartilhado:WaitForChild("Modelos"))
local Elementos = require(Compartilhado:WaitForChild("Elementos"))
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Cinema = require(script.Parent:WaitForChild("Cinema"))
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
---------------------------------------------------------------- luz macia
-- argola fina de luz, feita de quatro fitas curvas. Devolve a função que muda raio, largura e transparência.
-- cometa: cada fita vai sumindo na ponta, e a argola parece girar quando a peça gira
local ARCO90 = 0.5523 -- curva de um quarto de círculo
local function aro(pai: BasePart, cor: Color3, cometa: boolean?, emissao: number?): (number, number, number) -> ()
	local pontas, fitas = {}, {}
	for k = 1, 4 do
		pontas[k] = Instance.new("Attachment")
		pontas[k].Name = "Aro"
		pontas[k].Parent = pai
	end
	for k = 1, 4 do
		local f = Instance.new("Beam")
		f.Attachment0, f.Attachment1 = pontas[k], pontas[k % 4 + 1]
		f.Color, f.LightEmission, f.LightInfluence = ColorSequence.new(cor), emissao or 0.35, 0
		f.FaceCamera, f.Segments = true, 12
		f.Parent = pai
		fitas[k] = f
	end
	return function(raio, largura, trans)
		raio = math.max(raio, 0.02)
		for k, p in pontas do
			local a = k * PI / 2
			p.CFrame = CFrame.fromMatrix(V(cosseno(a) * raio, 0, seno(a) * raio), V(-seno(a), 0, cosseno(a)), Vector3.yAxis)
		end
		trans = math.clamp(trans, 0, 1)
		local seq = if cometa then NumberSequence.new(1, trans) else NumberSequence.new(trans)
		for _, f in fitas do
			f.CurveSize0, f.CurveSize1 = raio * ARCO90, raio * ARCO90
			f.Width0, f.Width1 = if cometa then largura * 0.2 else largura, largura
			f.Transparency = seq
		end
	end
end
Magia.aro = aro
local function vazia(pai: Instance, pos: Vector3): Part -- peça invisível que segura fitas e partículas
	local p = peca(pai, "bloco", Vector3.one * 0.1, BRANCO, 1, M.SmoothPlastic)
	p.CFrame = C(pos)
	return p
end

-- onda no chão: um fio claro na frente e uma faixa fraca e larga atrás
local function onda(pos: Vector3, cor: Color3, tam: number, dura: number, espera: number?, deita: CFrame?)
	task.delay(espera or 0, function()
		cena(dura, function(g)
			local p = vazia(g, pos)
			p.CFrame = C(pos) * (deita or CFrame.identity)
			local fio, faixa = aro(p, cor:Lerp(BRANCO, 0.45)), aro(p, cor)
			return function(t)
				local r = tam * solta(t)
				fio(r, tam * 0.05 * (1 - t * 0.6), 0.25 + 0.75 * t * t)
				faixa(r * 0.93, tam * 0.2 * (1 - t * 0.5), 0.72 + 0.28 * t)
			end
		end)
	end)
end
Magia.onda = onda
-- luz que acende e apaga, sem estourar o branco da tela
local function clarao(pos: Vector3, cor: Color3, alcance: number, dura: number)
	cena(dura, function(g)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Shadows = cor, math.min(45, alcance), false
		l.Parent = vazia(g, pos)
		return function(t)
			l.Brightness = 1.9 * (1 - t) ^ 1.5
		end
	end)
end

---------------------------------------------------------------- partículas
local FOGO, FUMACA, BRILHO = "rbxasset://textures/particles/fire_main.dds", "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local function curva(...: number): NumberSequence -- pares tempo, valor
	local x, ks = { ... }, {}
	for k = 1, #x, 2 do
		table.insert(ks, NumberSequenceKeypoint.new(x[k], x[k + 1]))
	end
	return NumberSequence.new(ks)
end
local function duas(a: Color3, b: Color3): ColorSequence
	return ColorSequence.new(a, b)
end
local GIRO, RODA = NumberRange.new(0, 360), NumberRange.new(-70, 70)
-- receitas: T = tamanho da explosão
local R = {}
function R.chama(T: number, a: Color3, b: Color3): any
	return { Texture = FOGO, Color = duas(a, b), Size = curva(0, T * 0.6, 0.3, T * 1.5, 1, T * 0.35), Transparency = curva(0, 1, 0.12, 0.35, 0.6, 0.55, 1, 1), Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(T * 3.5, T * 7.5), Acceleration = V(0, T * 3, 0), SpreadAngle = Vector2.new(24, 24), Drag = 1.2, LightEmission = 0.25, Rotation = GIRO, RotSpeed = RODA }
end
function R.fumaca(T: number, cor: Color3, opaca: number): any
	return { Texture = FUMACA, Color = duas(cor, cor:Lerp(PRETO, 0.25)), Size = curva(0, T * 0.6, 0.35, T * 1.7, 1, T * 2.7), Transparency = curva(0, 1, 0.12, opaca, 0.5, (opaca + 1) / 2, 1, 1), Lifetime = NumberRange.new(1.1, 2.1), Speed = NumberRange.new(T * 0.9, T * 2.6), Acceleration = V(0, T * 0.5, 0), SpreadAngle = Vector2.new(80, 80), Drag = 2.4, LightEmission = 0.08, Rotation = GIRO, RotSpeed = NumberRange.new(-28, 28) }
end
-- riscos finos que voam e apagam
function R.risco(T: number, a: Color3, b: Color3): any
	return { Texture = BRILHO, Color = duas(a, b), Size = curva(0, T * 0.5, 0.5, T * 0.3, 1, 0), Squash = curva(0, 1.6, 1, 0.6), Transparency = curva(0, 0.05, 0.6, 0.2, 1, 1), Lifetime = NumberRange.new(0.35, 0.8), Speed = NumberRange.new(T * 5, T * 11), Acceleration = V(0, -T * 5, 0), SpreadAngle = Vector2.new(75, 75), Drag = 2.6, LightEmission = 0.55, Orientation = Enum.ParticleOrientation.VelocityParallel }
end
-- brasas ou pontinhos que sobem dançando
function R.brasa(T: number, a: Color3, b: Color3): any
	return { Texture = BRILHO, Color = duas(a, b), Size = curva(0, T * 0.22, 0.4, T * 0.28, 1, 0), Transparency = curva(0, 1, 0.1, 0.1, 0.7, 0.3, 1, 1), Lifetime = NumberRange.new(1, 2.1), Speed = NumberRange.new(T * 0.9, T * 3.2), Acceleration = V(0, T * 1.1, 0), SpreadAngle = Vector2.new(70, 70), Drag = 1.3, LightEmission = 0.5, RotSpeed = RODA }
end
-- estrelinhas que piscam paradas no ar
function R.estrela(T: number, a: Color3, b: Color3): any
	return { Texture = BRILHO, Color = duas(a, b), Size = curva(0, 0, 0.2, T * 0.62, 0.45, T * 0.2, 0.65, T * 0.5, 1, 0), Transparency = curva(0, 0.1, 0.8, 0.2, 1, 1), Lifetime = NumberRange.new(0.7, 1.7), Speed = NumberRange.new(T * 1.2, T * 6.5), SpreadAngle = Vector2.new(180, 180), Drag = 2.2, LightEmission = 0.6, Rotation = GIRO, RotSpeed = NumberRange.new(-40, 40) }
end
-- gotas que sobem e caem com o peso
function R.gota(T: number, a: Color3, b: Color3): any
	return { Texture = BRILHO, Color = duas(a, b), Size = curva(0, T * 0.46, 1, T * 0.2), Squash = curva(0, 1.1, 1, 0.5), Transparency = curva(0, 0.1, 0.75, 0.25, 1, 1), Lifetime = NumberRange.new(0.8, 1.35), Speed = NumberRange.new(T * 4.5, T * 8), Acceleration = V(0, -T * 11, 0), SpreadAngle = Vector2.new(34, 34), LightEmission = 0.25, Orientation = Enum.ParticleOrientation.VelocityParallel }
end
-- flocos ou pétalas caindo de leve
function R.floco(T: number, a: Color3, b: Color3): any
	return { Texture = BRILHO, Color = duas(a, b), Size = curva(0, 0, 0.12, T * 0.38, 0.8, T * 0.3, 1, 0), Transparency = curva(0, 0.05, 0.75, 0.2, 1, 1), Lifetime = NumberRange.new(1.4, 2.6), Speed = NumberRange.new(T * 2, T * 5), Acceleration = V(T * 0.3, -T * 1.2, 0), SpreadAngle = Vector2.new(75, 75), Drag = 2, LightEmission = 0.25, Rotation = GIRO, RotSpeed = NumberRange.new(-160, 160) }
end
Magia.receitas = R

-- solta partículas num lugar: n de uma vez ou, com "dura", n por segundo durante esse tempo
local function lancar(pos: Vector3, area: Vector3, receita: any, n: number, dura: number?): Part?
	local q = Qualidade.atual().particulas
	n = math.floor(n * q + 0.5)
	if n < 1 then
		return nil
	end
	local p = vazia(pasta, pos)
	p.Name, p.Size = "Particulas", area
	local e: any = Instance.new("ParticleEmitter")
	for k, v in receita do
		e[k] = v
	end
	e.LightInfluence = if receita.Texture == FUMACA then 0.6 else 0.1
	e.Rate, e.Enabled = if dura then n else 0, dura ~= nil
	e.Parent = p
	if dura then
		task.delay(dura, function()
			e.Enabled = false
		end)
	else
		e:Emit(n)
	end
	Debris:AddItem(p, (dura or 0) + receita.Lifetime.Max + 0.1)
	return p
end
Magia.lancar = lancar

-- fitas de luz: cada uma corre por um caminho(k, t, s) e deixa um rastro macio
local function fitas(n: number, dura: number, cores: { Color3 }, largura: number, caminho: (number, number, number) -> Vector3, vida: number?)
	cena(dura, function(g)
		local ps = {}
		for k = 1, n do
			local p = vazia(g, caminho(k, 0, 0))
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position = V(0, largura / 2, 0), V(0, -largura / 2, 0)
			a0.Parent, a1.Parent = p, p
			local r = Instance.new("Trail")
			r.Attachment0, r.Attachment1, r.Lifetime, r.MinLength = a0, a1, vida or 0.55, 0.05
			r.Color, r.LightEmission, r.LightInfluence, r.FaceCamera = ColorSequence.new(cores[k % #cores + 1]:Lerp(BRANCO, 0.35), cores[k % #cores + 1]), 0.4, 0, true
			r.Transparency, r.WidthScale = curva(0, 0.2, 0.5, 0.6, 1, 1), NumberSequence.new(1, 0.15)
			r.Parent = p
			ps[k] = p
		end
		return function(t, s)
			for k, p in ps do
				p.CFrame = C(caminho(k, t, s))
			end
		end
	end)
end
Magia.fitas = fitas
-- caminho em espiral que sobe
local function espiral(pos: Vector3, T: number, n: number, alto: number, abre: number, voltas: number): (number, number, number) -> Vector3
	return function(k, t, _s)
		local h = solta(t)
		local a = k / n * 2 * PI + t * voltas * 2 * PI
		local r = T * (0.5 + abre * seno(math.min(1, t * 1.15) * PI * 0.85))
		return pos + V(cosseno(a) * r, h * T * alto + 0.3, seno(a) * r)
	end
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
	fogo = function(pos, T, a, b) -- coluna de fogo com fitas em espiral
		local claro, quente = Color3.fromRGB(255, 176, 72), a:Lerp(Color3.fromRGB(236, 66, 14), 0.55)
		lancar(pos + V(0, T * 0.3, 0), V(T * 1.6, 0.4, T * 1.6), R.chama(T * 1.5, claro, quente), 30, 1.2)
		lancar(pos + V(0, T * 0.2, 0), V(T * 4.4, 0.3, T * 4.4), R.chama(T * 0.8, claro, quente), 28, 0.8)
		lancar(pos + V(0, T * 2, 0), V(T * 1.5, T, T * 1.5), R.fumaca(T, Color3.fromRGB(74, 62, 60), 0.62), 12, 1.3)
		lancar(pos + V(0, T, 0), V(T, T, T), R.risco(T, claro, quente), 26)
		lancar(pos + V(0, T, 0), V(T * 2, T * 2, T * 2), R.brasa(T, claro, quente), 24, 1.5)
		fitas(5, 1.7, { a, quente, b }, T * 0.34, espiral(pos, T, 5, 4.6, 1.8, 1.7))
	end,
	agua = function(pos, T, a, _b) -- coroa de água que se abre, cai e deixa círculos
		cena(1.9, function(g)
			local base = vazia(g, pos + V(0, 0.3, 0))
			local folhas = {}
			for k = 1, 26 do -- cortinas de água: a de dentro sobe mais, a de fora se abre
				local pe, ponta = Instance.new("Attachment"), Instance.new("Attachment")
				pe.Parent, ponta.Parent = base, base
				local f = Instance.new("Beam")
				f.Attachment0, f.Attachment1, f.FaceCamera, f.Segments = pe, ponta, true, 8
				f.Color, f.LightEmission, f.LightInfluence = duas(a, a:Lerp(BRANCO, 0.8)), 0.15, 0.4
				f.Parent = base
				folhas[k] = { pe = pe, ponta = ponta, f = f }
			end
			return function(t, s)
				for k, x in folhas do
					local fora = k <= 16
					local n = if fora then 16 else 10
					local ang = k / n * 2 * PI + s * 0.25
					local sobe = seno(PI * trecho(t, if fora then 0.04 else 0, if fora then 0.95 else 0.85))
					local alto = T * (if fora then 3 else 5.2) * sobe * (0.82 + 0.18 * seno(k * 2.7))
					local r0 = T * (if fora then 1.2 + t * 1.5 else 0.5 + t * 0.4)
					local r1 = r0 + alto * (if fora then 0.55 else 0.12)
					local dir = V(cosseno(ang), 0, seno(ang))
					-- o eixo X de cada ponta aponta para cima: a cortina sai reta do chão e dobra para fora no alto
					x.pe.CFrame = CFrame.fromMatrix(dir * r0, Vector3.yAxis, dir)
					local cima = (dir * (if fora then 1.1 else 0.3) + V(0, 0.45, 0)).Unit
					x.ponta.CFrame = CFrame.fromMatrix(dir * r1 + V(0, alto + 0.02, 0), cima, cima:Cross(V(-dir.Z, 0, dir.X)))
					x.f.CurveSize0, x.f.CurveSize1 = alto * 0.55, alto * 0.35
					x.f.Width0, x.f.Width1 = r0 * 6.6 / n, r1 * 5 / n
					local some = trecho(t, 0.7, 1)
					x.f.Transparency = NumberSequence.new(0.35 + 0.65 * some, 0.75 + 0.25 * some)
				end
			end
		end)
		local claro = a:Lerp(BRANCO, 0.6)
		lancar(pos + V(0, 0.5, 0), V(T * 2.4, 0.4, T * 2.4), R.gota(T, claro, a), 46)
		task.delay(0.35, function()
			lancar(pos + V(0, 0.5, 0), V(T, 0.4, T), R.gota(T * 1.15, claro, a), 30)
		end)
		lancar(pos + V(0, T * 0.6, 0), V(T * 3, 0.6, T * 3), R.fumaca(T * 0.8, claro, 0.7), 14, 1.2)
		for k = 1, 3 do -- círculos na água
			onda(pos + V(0, 0.35, 0), claro, T * (3 + k * 1.3), 1.3, 0.25 + k * 0.28)
		end
	end,
	gelo = function(pos, T, a, b) -- cristais rompendo o chão
		cena(2.3, function(g)
			local ps = {}
			for k = 1, 26 do
				local cor = if k % 3 == 0 then b:Lerp(BRANCO, 0.4) else a:Lerp(BRANCO, k % 4 * 0.2)
				ps[k] = peca(g, "bloco", Vector3.one, cor, 0.1, if k % 3 == 0 then M.Ice else M.Glass)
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
		lancar(pos + V(0, T, 0), V(T * 3, T, T * 3), R.floco(T, BRANCO, a:Lerp(BRANCO, 0.4)), 38)
		lancar(pos + V(0, T * 0.4, 0), V(T * 4, 0.6, T * 4), R.fumaca(T * 0.9, a:Lerp(BRANCO, 0.75), 0.66), 14, 1)
		lancar(pos + V(0, T * 2.4, 0), V(T * 2, T * 3, T * 2), R.estrela(T, BRANCO, a), 16, 1.6)
	end,
	raio = function(pos, T, a, b) -- raios caindo do céu
		cena(1.8, function(g)
			local ps = {}
			for k = 1, 48 do -- em cada pedaço, um fio claro dentro de um brilho fraco
				ps[k] = peca(g, "bloco", Vector3.one, if k % 2 == 0 then a else a:Lerp(BRANCO, 0.75), 1)
			end
			local sorteio = 0
			return function(t, s)
				local vez = math.floor(s * 13)
				if vez == sorteio and s > 0 then
					return
				end
				sorteio = vez -- cada estalo desenha raios novos
				for r = 0, 2 do
					local aceso = t < 0.85 and (vez + r) % 3 ~= 0
					local ang, longe = r * 2.1 + vez * 0.7, if r == 0 then 0 else T * 2.2
					local de = pos + V(cosseno(ang) * longe * 1.8, T * 11, seno(ang) * longe * 1.8)
					local ate = pos + V(cosseno(ang) * longe, 0, seno(ang) * longe)
					local antes = de
					for q = 1, 8 do
						local ponto = de:Lerp(ate, q / 8) + (if q < 8 then V(math.random() - 0.5, 0, math.random() - 0.5) * T * 1.5 else Vector3.zero)
						local cf, tam = CFrame.lookAt((antes + ponto) / 2, ponto + V(0.01, 0, 0)), (ponto - antes).Magnitude
						for z = 1, 2 do
							local p = ps[r * 16 + q * 2 - 2 + z]
							local grosso = T * (if z == 1 then 0.07 else 0.26)
							p.Transparency = if not aceso then 1 elseif z == 1 then 0.05 else 0.78
							p.Size, p.CFrame = V(grosso, grosso, tam + grosso * 0.5), cf
						end
						antes = ponto
					end
				end
			end
		end)
		lancar(pos + V(0, T * 1.5, 0), V(T * 4, T * 1.5, T * 4), R.fumaca(T, a:Lerp(Color3.fromRGB(70, 78, 104), 0.7), 0.72), 10, 1.1)
		for k = 0, 3 do
			task.delay(k * 0.35, function()
				clarao(pos + V(0, T * 2, 0), a, T * 12, 0.3)
				onda(pos + V(0, 0.4, 0), a, T * 3.6, 0.55)
				lancar(pos + V(0, 0.6, 0), Vector3.one * T * 0.5, R.risco(T, BRANCO, a), 16)
			end)
		end
	end,
	cosmico = function(pos, T, a, b) -- uma galáxia é engolida e explode em estrelas
		local meio = pos + V(0, T * 2.8, 0)
		local plano = CFrame.Angles(0.42, 0, 0.2)
		-- braços da galáxia: fitas que giram para dentro cada vez mais rápido
		fitas(7, 1.45, { a, b, a:Lerp(BRANCO, 0.5) }, T * 0.3, function(k, t)
			local r = T * (4.6 - k % 3 * 0.7) * (1 - t ^ 1.6 * 0.92)
			local ang = k / 7 * 2 * PI + t * t * 13 + t * 3
			return meio + plano:VectorToWorldSpace(V(cosseno(ang) * r, 0, seno(ang) * r))
		end, 0.7)
		lancar(meio, V(T * 5, T * 2, T * 5), R.estrela(T * 0.8, BRANCO, b), 20, 1.3)
		lancar(meio, V(T * 3, T, T * 3), R.fumaca(T * 0.8, a:Lerp(PRETO, 0.35), 0.66), 9, 1.2)
		cena(2.5, function(g)
			local nucleo = peca(g, "gota", Vector3.one, Color3.fromRGB(16, 8, 30), 0, M.Glass)
			local disco = vazia(g, meio)
			local fora, dentro = aro(disco, a, true), aro(disco, b:Lerp(BRANCO, 0.5), true)
			return function(t, s)
				local puxa, estoura = trecho(t, 0, 0.56), trecho(t, 0.56, 0.72)
				local n = T * 1.5 * solta(puxa) * (1 - estoura) + 0.05
				nucleo.Size, nucleo.CFrame = Vector3.one * n, C(meio)
				nucleo.Transparency = estoura
				disco.CFrame = C(meio) * plano * CFrame.Angles(0, s * -9, 0)
				fora(n * 1.35, n * 0.34, if estoura > 0 then 1 else 0.25)
				dentro(n * 0.85, n * 0.2, if estoura > 0 then 1 else 0.1)
			end
		end)
		task.delay(1.42, function()
			Magia.tremer(0.5)
			onda(meio, a, T * 7, 1, 0, plano)
			onda(meio, b, T * 5, 0.9, 0.12, CFrame.Angles(-0.9, 0, 0.5))
			clarao(meio, a, T * 12, 0.8)
			lancar(meio, Vector3.one * T * 0.6, R.estrela(T * 1.1, BRANCO, a), 46)
			local riscos = R.risco(T * 1.1, BRANCO, b)
			riscos.SpreadAngle, riscos.Acceleration = Vector2.new(180, 180), Vector3.zero
			lancar(meio, Vector3.one * T * 0.4, riscos, 34)
			local nuvem = R.fumaca(T * 1.2, a, 0.6)
			nuvem.SpreadAngle = Vector2.new(180, 180)
			lancar(meio, Vector3.one * T, nuvem, 14)
		end)
	end,
	natureza = function(pos, T, a, b) -- flor gigante que se abre
		cena(2.5, function(g)
			local ps = {}
			for k = 1, 17 do
				local folha = k > 12
				ps[k] = peca(g, "gota", Vector3.one, if folha then Color3.fromRGB(90, 190, 80) elseif k % 2 == 0 then a else b:Lerp(BRANCO, 0.25), 0, if folha then M.Grass else M.SmoothPlastic)
			end
			local miolo = peca(g, "gota", Vector3.one, Color3.fromRGB(255, 206, 86), 0, M.SmoothPlastic)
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
		fitas(3, 1.9, { Color3.fromRGB(140, 205, 96), a }, T * 0.28, espiral(pos, T, 3, 5, 1.9, 1.3))
		task.delay(0.35, function() -- pétalas e pólen quando a flor abre
			lancar(pos + V(0, T * 2, 0), V(T * 2, T * 0.6, T * 2), R.floco(T * 1.2, a:Lerp(BRANCO, 0.4), b), 44)
			lancar(pos + V(0, T * 2, 0), V(T * 3, T, T * 3), R.brasa(T, Color3.fromRGB(255, 240, 170), a), 14, 1.4)
		end)
	end,
	sombra = function(pos, T, a, b) -- tentáculos de sombra e um olho de energia
		cena(2.5, function(g)
			local ps = {}
			for k = 1, 63 do
				local q = (k - 1) % 9
				ps[k] = peca(g, "gota", Vector3.one, if q >= 7 then a else a:Lerp(Color3.fromRGB(44, 26, 62), 0.8 - q * 0.06), 0, if q >= 8 then M.Neon else M.SmoothPlastic)
			end
			local orbe = peca(g, "gota", Vector3.one, a:Lerp(PRETO, 0.55), 0.1, M.Glass)
			local giro = vazia(g, pos)
			local halo = aro(giro, a:Lerp(BRANCO, 0.3), true)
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
				giro.CFrame = orbe.CFrame * CFrame.Angles(0.5, s * 6, 0.3)
				halo(o * 1.05, o * 0.2, if sobe < 0.05 then 1 else 0.2)
			end
		end)
		lancar(pos + V(0, T * 0.5, 0), V(T * 4, 0.6, T * 4), R.fumaca(T * 1.1, a:Lerp(Color3.fromRGB(38, 22, 54), 0.75), 0.42), 18, 1.6)
		lancar(pos + V(0, T * 1.5, 0), V(T * 3, T * 2, T * 3), R.brasa(T, a:Lerp(BRANCO, 0.35), a), 22, 1.7)
	end,
	luz = function(pos, T, a, b) -- feixes de luz girando e chuva de moedas
		cena(2.4, function(g)
			local base = vazia(g, pos)
			local feixes, meio = {}, Instance.new("Attachment")
			meio.Parent = base
			for k = 1, 9 do -- fitas largas que somem para cima, como sol entrando pela janela
				local ponta = Instance.new("Attachment")
				ponta.Parent = base
				local f = Instance.new("Beam")
				f.Attachment0, f.Attachment1, f.FaceCamera, f.Segments = meio, ponta, true, 1
				f.Color, f.LightEmission, f.LightInfluence = duas(if k % 2 == 0 then a else OURO:Lerp(BRANCO, 0.3), BRANCO), 0.5, 0
				f.Parent = base
				feixes[k] = { ponta = ponta, f = f }
			end
			return function(t, s)
				local abre = solta(trecho(t, 0, 0.35)) * (1 - trecho(t, 0.75, 1))
				base.CFrame = C(pos + V(0, 0.4, 0)) * CFrame.Angles(0, s * 0.8, 0)
				for k, x in feixes do
					local cai = 0.24 + k % 3 * 0.24
					x.ponta.Position = (CFrame.Angles(0, k / 9 * 2 * PI, 0) * CFrame.Angles(cai, 0, 0)):VectorToWorldSpace(V(0, T * (8 + k % 3 * 2) * abre + 0.1, 0))
					x.f.Width0, x.f.Width1 = T * 0.16, T * (1.1 + k % 2 * 0.5) * abre
					x.f.Transparency = NumberSequence.new(1 - 0.5 * abre, 1)
				end
			end
		end)
		lancar(pos + V(0, T * 2.4, 0), V(T * 2, T * 2, T * 2), R.estrela(T * 1.2, BRANCO, OURO), 26)
		lancar(pos + V(0, T, 0), V(T * 3, T, T * 3), R.brasa(T, Color3.fromRGB(255, 238, 180), OURO), 20, 1.6)
		chafariz(pos, T, { OURO, OURO:Lerp(BRANCO, 0.35) }, 24, 2, "cilindro", V(0.12, 0.62, 0.62), M.Metal)
	end,
	terra = function(pos, T, a, b) -- meteoro
		cena(0.45, function(g)
			local rocha = peca(g, "gota", V(2, 1.8, 2) * T, Color3.fromRGB(96, 80, 74), 0, M.Rock)
			local cauda = {}
			for k = 1, 9 do
				cauda[k] = peca(g, "gota", Vector3.one * T * (1.9 - k * 0.19), Color3.fromRGB(255, 190, 96):Lerp(a, k / 9), 0.35 + k * 0.07)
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
			chafariz(pos, T, { Color3.fromRGB(120, 104, 94), Color3.fromRGB(84, 72, 68), Color3.fromRGB(140, 122, 108) }, 24, 1.9, "bloco", V(0.6, 0.5, 0.55), M.Rock)
			lancar(pos + V(0, T * 0.5, 0), V(T * 2, 0.5, T * 2), R.fumaca(T * 1.3, Color3.fromRGB(150, 134, 118), 0.38), 26)
			lancar(pos + V(0, T * 0.6, 0), V(T, 0.5, T), R.risco(T * 1.1, Color3.fromRGB(255, 206, 120), a), 30)
			lancar(pos + V(0, T * 0.4, 0), V(T * 2.4, 0.4, T * 2.4), R.chama(T * 0.8, Color3.fromRGB(255, 200, 110), a), 22, 0.6)
			cena(2, function(g) -- chão rachado em brasa
				local ps = {}
				for k = 1, 27 do
					ps[k] = peca(g, "bloco", Vector3.one, a:Lerp(PRETO, 0.12))
				end
				return function(t, s)
					local abre = solta(trecho(t, 0, 0.2))
					for k, p in ps do
						local ramo, q = math.floor((k - 1) / 3), (k - 1) % 3
						local ang = ramo / 9 * 2 * PI + (q - 1) * 0.16 * (if ramo % 2 == 0 then 1 else -1)
						p.Size = V(T * (0.17 - q * 0.05), 0.12, T * 1.4 * abre + 0.05)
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
				ps[k] = peca(g, "bloco", Vector3.one, if k % 4 == 0 then BRANCO:Lerp(a, 0.3) elseif k % 2 == 0 then a else b, 0, if k % 4 == 0 then M.Neon else M.SmoothPlastic)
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
	arco = function(pos, T, _a, _b) -- arco-íris liso nascendo do chão
		cena(2.6, function(g)
			local base = vazia(g, pos)
			local faixas = {}
			for k = 1, 6 do
				local ps = {}
				for q = 1, 3 do
					ps[q] = Instance.new("Attachment")
					ps[q].Parent = base
				end
				local fs = {}
				for q = 1, 2 do
					local f = Instance.new("Beam")
					f.Attachment0, f.Attachment1, f.FaceCamera, f.Segments = ps[q], ps[q + 1], true, 16
					f.Color, f.LightEmission, f.LightInfluence = ColorSequence.new(ARCO[k]), 0.3, 0
					f.Parent = base
					fs[q] = f
				end
				faixas[k] = { ps = ps, fs = fs }
			end
			return function(t, s)
				local nasce = mola(trecho(t, 0, 0.35))
				base.CFrame = C(pos) * CFrame.Angles(0, 0.35 + s * 0.3, 0)
				for k, x in faixas do
					local r = T * (5.4 - k * 0.44) * nasce + 0.02
					for q, p in x.ps do
						local ang = (q - 1) * PI / 2
						p.CFrame = CFrame.fromMatrix(V(cosseno(ang) * r, seno(ang) * r, 0), V(-seno(ang), cosseno(ang), 0), V(cosseno(ang), seno(ang), 0))
					end
					for q, f in x.fs do
						f.CurveSize0, f.CurveSize1 = r * ARCO90, r * ARCO90
						f.Width0, f.Width1 = T * 0.46, T * 0.46
						local pe, alto = fim(t, 0.55), fim(t, 0.3) -- mais fraco perto do chão
						f.Transparency = if q == 1 then NumberSequence.new(pe, alto) else NumberSequence.new(alto, pe)
					end
				end
			end
		end)
		fitas(6, 1.8, ARCO, T * 0.26, espiral(pos, T, 6, 6, 1.5, 1.6))
		for k = 1, 3 do
			lancar(pos + V(0, T * 2.5, 0), V(T * 4, T * 3, T * 4), R.estrela(T, ARCO[k * 2 - 1]:Lerp(BRANCO, 0.4), ARCO[k * 2]), 12)
		end
	end,
}

function Magia.explodir(info: any, pos: Vector3, tam: number, especial: boolean)
	local a, b = info.aura, info.detalhe or info.brilho or BRANCO
	EXPLOSOES[Elementos.de(info).magia or "luz"](pos, tam, a, b)
	for k = 0, if especial then 2 else 1 do
		onda(pos + V(0, 0.5 + k * 0.1, 0), if k % 2 == 0 then a else b, tam * (3.2 + k * 0.7), 0.85, k * 0.22)
	end
	lancar(pos + V(0, 0.4, 0), V(tam * 2, 0.3, tam * 2), R.fumaca(tam * 0.7, a:Lerp(BRANCO, 0.7), 0.74), 10) -- poeira clara no pé
	clarao(pos + V(0, tam, 0), a, tam * 10, 0.9)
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
-- duas argolas de cometas em volta da bola e pontinhos sendo puxados para ela; pos nil apaga
local carga: any = nil
function Magia.carga(pos: Vector3?, info: any, valor: number)
	if not pos then
		if carga then
			carga.g:Destroy()
			carga = nil
		end
		return
	end
	local quente = Color3.fromRGB(255, 96, 50)
	if not carga then
		local g = Instance.new("Folder")
		local c: any = { g = g, a = vazia(g, pos), b = vazia(g, pos), giro = 0, antes = os.clock() }
		c.fora, c.dentro = aro(c.a, info.aura, true), aro(c.b, info.aura:Lerp(BRANCO, 0.55), true)
		local e: any = Instance.new("ParticleEmitter")
		for k, v in R.estrela(0.9, BRANCO, info.aura) do
			e[k] = v
		end
		e.Speed, e.Acceleration, e.Rate = NumberRange.new(0.4, 1.4), V(0, 5, 0), 0
		e.Parent = c.a
		c.a.Size, c.e = V(4, 0.3, 4), e
		g.Parent = pasta
		carga = c
	end
	local agora = os.clock()
	carga.giro += math.min(0.1, agora - carga.antes) * (1.5 + valor * 11) -- mais rápido com mais força
	carga.antes = agora
	carga.a.CFrame = C(pos + V(0, 0.6, 0)) * CFrame.Angles(0, -carga.giro, 0)
	carga.b.CFrame = C(pos + V(0, 0.9 + valor * 1.1, 0)) * CFrame.Angles(0.25 * valor, carga.giro * 1.3, 0.2 * valor)
	carga.fora(2.5 + valor * 1.5, 0.2 + valor * 0.25, 0.45 - valor * 0.3)
	carga.dentro(1.5 + valor * 0.6, 0.12 + valor * 0.16, 0.5 - valor * 0.35)
	carga.e.Rate = (6 + valor * 34) * Qualidade.atual().particulas
	local cor = ColorSequence.new(info.aura:Lerp(quente, valor * 0.55))
	for _, f in carga.a:GetChildren() do
		if f:IsA("Beam") then
			f.Color = cor
		end
	end
end
-- duas fitas em espiral e argolas que a bola vai deixando no caminho; devolve a função para chamar a cada quadro
function Magia.rastro(info: any, pai: Instance): (Vector3, Vector3, number) -> ()
	local tam = math.max(0.9, info.raio) -- a bola é pequena: o rastro ajuda a ver onde ela está
	local pontas = {}
	for k = 1, 2 do
		local p = vazia(pai, Vector3.zero)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = V(0, tam * 0.1, 0), V(0, -tam * 0.1, 0)
		a0.Parent, a1.Parent = p, p
		local r = Instance.new("Trail")
		local cor: Color3 = if k == 1 then info.aura else (info.detalhe or BRANCO)
		r.Attachment0, r.Attachment1, r.Lifetime = a0, a1, 0.5
		r.Color, r.LightEmission, r.LightInfluence, r.FaceCamera = ColorSequence.new(cor:Lerp(BRANCO, 0.3), cor), 0.4, 0, true
		r.Transparency, r.WidthScale = NumberSequence.new(0.2, 1), NumberSequence.new(1, 0.1)
		r.Parent = p
		pontas[k] = p
	end
	local proxima = 0.12
	return function(pos, dir, t)
		local olhar = CFrame.lookAt(pos, pos + dir)
		for k, p in pontas do
			local a = t * 13 + k * PI
			p.CFrame = olhar * C(cosseno(a) * tam * 0.95, seno(a) * tam * 0.95, 0)
		end
		if t > proxima and t < 1.6 then
			proxima += 0.22
			onda(pos, info.aura, tam * 2.8, 0.6, 0, olhar.Rotation * CFrame.Angles(PI / 2, 0, 0))
		end
	end
end

---------------------------------------------------------------- treino, nível e chegada
-- no alto da levantada: uma argola sobe pelo corpo
function Magia.levantou(raiz: BasePart, info: any)
	cena(0.6, function(g)
		local p = vazia(g, raiz.Position)
		local fio = aro(p, info.aura:Lerp(BRANCO, 0.25), true)
		return function(t, s)
			p.CFrame = C(raiz.Position + V(0, -2.6 + 4.6 * solta(t), 0)) * CFrame.Angles(0, s * 9, 0)
			fio(2.3 - t * 0.7, 0.24, 0.3 + 0.7 * t)
		end
	end)
	lancar(raiz.Position - V(0, 2.4, 0), V(2.6, 0.2, 2.6), R.brasa(1, info.aura:Lerp(BRANCO, 0.4), info.aura), 7)
end
-- fitas em espiral e argolas subindo em volta do corpo
function Magia.coluna(raiz: BasePart, cor: Color3, cor2: Color3)
	fitas(4, 1.5, { cor, cor2 }, 0.42, function(k, t)
		local a = k * PI / 2 + t * 11
		local r = 2.7 - t * 1.1
		return raiz.Position + V(cosseno(a) * r, -2.7 + solta(t) * 9, seno(a) * r)
	end, 0.6)
	for k = 0, 2 do
		task.delay(k * 0.2, function()
			cena(1, function(g)
				local p = vazia(g, raiz.Position)
				local fio = aro(p, if k % 2 == 0 then cor else cor2)
				return function(t)
					p.CFrame = C(raiz.Position + V(0, -2.7 + solta(t) * 7, 0))
					fio(3.1 - t, 0.16, 0.25 + 0.75 * t)
				end
			end)
		end)
	end
	local pe = raiz.Position - V(0, 2.6, 0)
	lancar(pe, V(5, 0.3, 5), R.brasa(1.5, cor:Lerp(BRANCO, 0.4), cor2), 26, 0.9)
	lancar(raiz.Position, V(4, 5, 4), R.estrela(1.4, BRANCO, cor), 14)
	onda(pe, cor, 9, 0.9)
	clarao(raiz.Position, cor, 16, 0.9)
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
	-- casulo: argolas de cometas que se fecham em volta do item
	local jaula = {}
	for k = 1, 3 do
		local p = vazia(grupo, palco)
		jaula[k] = { p = p, fio = aro(p, if k == 2 then info.detalhe or BRANCO else info.aura, true), giro = CFrame.Angles(k * 1.05, 0, k * 0.8) }
	end
	-- pedestal de luz no chão
	local pedestal = vazia(grupo, chao)
	local anel1, anel2 = aro(pedestal, info.aura), aro(pedestal, info.aura:Lerp(BRANCO, 0.4), true)
	grupo.Parent = pasta
	task.spawn(function()
		local ini = os.clock()
		local minhaCamera = livre()
		local NASCE, TOTAL = 1.35, 3.9
		if minhaCamera and Cinema.ligado and not Cinema.ativa then
			Cinema.abrir()
		end
		while true do
			RunService.RenderStepped:Wait()
			local s = os.clock() - ini
			if s > TOTAL or vez ~= vezEvolucao then
				break
			end
			if s < NASCE then
				local t = s / NASCE
				velho:PivotTo(lugar(s * s * 13, (1 - solta(math.min(1, t * 2))) * -6) * vr)
				for k, j in jaula do
					j.p.CFrame = C(palco) * j.giro * CFrame.Angles(0, s * (5 + s * 7) * (if k % 2 == 0 then -1 else 1), 0)
					j.fio(7.5 - 4.6 * t * t, 0.18 + 0.3 * t, 0.9 - 0.8 * t)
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
					for _, j in jaula do
						j.p:Destroy()
					end
					table.clear(jaula)
					Magia.explodir(info, chao - V(0, 0, 8), 1.7, true) -- atrás do item, para não tampar
					onda(palco, info.aura, 11, 0.9, 0, CFrame.Angles(PI / 2 - 0.3, 0, 0))
					lancar(palco, Vector3.one * 2, R.estrela(1.9, BRANCO, info.aura), 34)
					clarao(palco, info.aura, 26, 0.8)
					if minhaCamera and livre() then
						Magia.zunido(18, 0.7)
					end
					aoNascer()
				end
				local q = trecho(s, NASCE, NASCE + 0.5)
				local sai = trecho(s, TOTAL - 0.35, TOTAL);
				(novo :: Model):PivotTo(lugar((s - NASCE) * 1.5 + (1 - q) ^ 2 * 9, seno(s * 2.4) * 0.3 + sai * sai * 22) * vr)
			end
			pedestal.CFrame = C(chao) * CFrame.Angles(0, s * 2.5, 0)
			local aceso = math.min(1, s * 3, (TOTAL - s) * 3)
			anel1(4.2 + seno(s * 4) * 0.12, 0.16, 1 - 0.7 * aceso)
			anel2(3.3, 0.3, 1 - 0.6 * aceso)
			if minhaCamera then
				if livre() then -- a câmera dá uma volta em torno do item
					local c = workspace.CurrentCamera
					c.CameraType = Enum.CameraType.Scriptable
					local a = 0.75 - s * 0.36
					local longe = 13.5 - 2.5 * trecho(s, 0, NASCE)
					c.CFrame = c.CFrame:Lerp(CFrame.lookAt(palco + V(seno(a) * longe, 2.4, cosseno(a) * longe), palco - V(0, 0.6, 0)), if s < 0.3 then 0.14 else 0.3) * Magia.balanco()
				else
					Cinema.fechar()
					minhaCamera = false -- começou uma tacada: solta a câmera
				end
			end
		end
		grupo:Destroy()
		if vez == vezEvolucao then
			Cinema.fechar()
		end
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
