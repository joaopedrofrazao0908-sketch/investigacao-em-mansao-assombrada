-- FESTIVAL: a parte dos eventos que se vê. Monta o palco na sua pista, muda o clima, solta as estrelas e os
-- cristais e desmonta tudo no fim. Existe só no seu aparelho: não pesa para os outros.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Compartilhado = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Eventos = require(Compartilhado:WaitForChild("Eventos"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Magia = require(script.Parent:WaitForChild("Magia"))
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Festival = {}
Festival.aoComecar = nil :: ((any, CFrame) -> ())?
Festival.aoPegar = nil :: ((number, Vector3) -> ())?

local V, C, PI = Vector3.new, CFrame.new, math.pi
local M = Enum.Material
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new()
local BOLA, CIL, CUNHA = Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.PartType.Wedge
local R = Magia.receitas

local filtro: ColorCorrectionEffect
local palco: any = nil -- o que está montado agora

local function parte(pai: Instance, tam: Vector3, cf: CFrame, cor: Color3, material: Enum.Material?, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Size, p.CFrame, p.Color, p.Material = tam, cf, cor, material or M.SmoothPlastic
	if forma then
		p.Shape = forma
	end
	p.Parent = pai
	return p
end
-- fita de luz ou de pano entre dois pontos do mundo
local function fita(pai: BasePart, de: Vector3, ate: Vector3, cor: ColorSequence, l0: number, l1: number, transparencia: NumberSequence, emissao: number, queda: number?): Beam
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = de - pai.Position, ate - pai.Position
	a.Parent, b.Parent = pai, pai
	local f = Instance.new("Beam")
	f.Attachment0, f.Attachment1, f.FaceCamera = a, b, true
	f.Color, f.Width0, f.Width1, f.Transparency = cor, l0, l1, transparencia
	f.LightEmission, f.LightInfluence = emissao, if emissao > 0 then 0 else 0.7
	if queda then -- barriga de pano pendurado
		a.CFrame = CFrame.fromMatrix(a.Position, V(0, -1, 0), V(1, 0, 0))
		b.CFrame = CFrame.fromMatrix(b.Position, V(0, 1, 0), V(1, 0, 0))
		f.CurveSize0, f.CurveSize1, f.Segments = queda, queda, 14
	end
	f.Parent = pai
	return f
end

---------------------------------------------------------------- símbolos gigantes, um para cada evento
-- cada função monta o símbolo em volta da origem, com uns 8 de largura
local function estrela5(pai: Instance, cf: CFrame, t: number, cor: Color3, material: Enum.Material)
	for k = 0, 4 do -- cinco pontas, cada uma com duas cunhas
		local ponta = cf * CFrame.Angles(0, 0, k * PI * 0.4)
		for _, l in { -1, 1 } do
			parte(pai, V(0.24 * t, 0.62 * t, 0.24 * t), ponta * C(l * 0.12 * t, 0.62 * t, 0) * CFrame.Angles(0, -l * PI / 2, 0), if l > 0 then cor else cor:Lerp(PRETO, 0.12), material, CUNHA)
		end
	end
	parte(pai, V(0.22 * t, 0.78 * t, 0.78 * t), cf * CFrame.Angles(0, PI / 2, 0), cor, material, CIL)
end
local function cristal(pai: Instance, cf: CFrame, t: number, cor: Color3)
	for k = 0, 4 do
		local lado = cf * CFrame.Angles(0, k * 1.26, 0) * CFrame.Angles(if k == 0 then 0 else 0.42, 0, 0)
		local h = (if k == 0 then 2.6 else 1.5 + k % 2 * 0.3) * t
		parte(pai, V(0.62 * t, h, 0.62 * t), lado * C(0, h / 2, 0), cor:Lerp(BRANCO, k * 0.09), if k == 0 then M.Glass else M.Ice)
		parte(pai, V(0.44 * t, 0.44 * t, 0.44 * t), lado * C(0, h, 0) * CFrame.Angles(PI / 4, 0, PI / 4), cor:Lerp(BRANCO, 0.4), M.Ice)
	end
end
local SIMBOLOS: { [string]: (Instance, any) -> () } = {
	estrelas = function(pai, e)
		estrela5(pai, C(), 4.6, e.cor, M.Foil)
		estrela5(pai, C(5, -2.2, 0.6) * CFrame.Angles(0, 0, 0.4), 1.7, BRANCO, M.Foil)
		estrela5(pai, C(-4.8, 2.2, 0.6) * CFrame.Angles(0, 0, -0.3), 1.4, e.cor2, M.Foil)
	end,
	dourada = function(pai, e)
		for k = 0, 2 do -- moeda com degraus e um cifrão
			parte(pai, V(1.1 + k * 0.22, 8 - k * 1.2, 8 - k * 1.2), CFrame.Angles(0, PI / 2, 0), if k == 1 then e.cor:Lerp(PRETO, 0.22) else e.cor, M.Metal, CIL)
		end
		for _, l in { -1, 1 } do
			local z = C(0, 0, l * 0.82)
			for q = -1, 1 do
				parte(pai, V(2.5, 0.55, 0.3), z * C(0, q * 1.45, 0), BRANCO:Lerp(e.cor, 0.25), M.Metal)
			end
			parte(pai, V(0.55, 1.5, 0.3), z * C(-l * 1, 0.72, 0), BRANCO:Lerp(e.cor, 0.25), M.Metal)
			parte(pai, V(0.55, 1.5, 0.3), z * C(l * 1, -0.72, 0), BRANCO:Lerp(e.cor, 0.25), M.Metal)
			parte(pai, V(0.45, 4.6, 0.26), z, BRANCO:Lerp(e.cor, 0.25), M.Metal)
		end
	end,
	turbo = function(pai, e)
		parte(pai, V(8, 0.9, 0.9), C(), Color3.fromRGB(196, 200, 208), M.DiamondPlate, CIL)
		for _, l in { -1, 1 } do
			for k = 0, 2 do
				parte(pai, V(1.1, 6.4 - k * 1.4, 6.4 - k * 1.4), C(l * (2.7 + k * 1.05), 0, 0), if k == 1 then e.cor else Color3.fromRGB(52, 52, 60), if k == 1 then M.Metal else M.Rubber, CIL)
			end
		end
	end,
	gigante = function(pai, e)
		parte(pai, V(0.8, 9, 9), C(0, -4, 0) * CFrame.Angles(0, 0, PI / 2), e.cor, M.Grass, CIL)
		parte(pai, V(0.9, 3.4, 3.4), C(0, -3.9, 0) * CFrame.Angles(0, 0, PI / 2), Color3.fromRGB(26, 26, 32), nil, CIL)
		parte(pai, V(8.4, 0.35, 0.35), C(0, 0.3, 0) * CFrame.Angles(0, 0, PI / 2), BRANCO, M.Metal, CIL)
		parte(pai, V(0.2, 3, 4.4), C(2.2, 3, 0) * CFrame.Angles(0, PI / 2, 0) * CFrame.Angles(PI, 0, 0), Color3.fromRGB(255, 86, 92), M.Fabric, CUNHA)
		parte(pai, V(1.7, 1.7, 1.7), C(-2.8, -2.8, 1.6), BRANCO, nil, BOLA)
	end,
	meteoros = function(pai, e)
		parte(pai, V(4.6, 4.6, 4.6), C(), Color3.fromRGB(96, 82, 88), M.Basalt, BOLA)
		for k = 0, 6 do
			local a = CFrame.Angles(k * 0.9, k * 2.4, 0)
			parte(pai, V(1.9, 1.5, 1.7), a * C(0, 1.9, 0) * CFrame.Angles(k, 0, k), Color3.fromRGB(116, 98, 104), M.Rock)
			if k % 2 == 0 then
				cristal(pai, a * CFrame.Angles(0.5, 0, 0.4) * C(0, 1.9, 0), 0.85, e.cor)
			end
		end
	end,
	festa = function(pai, e)
		parte(pai, V(5.6, 5.6, 5.6), C(), Color3.fromRGB(206, 212, 224), M.Glass, BOLA).Reflectance = 0.45
		for k = 0, 27 do -- espelhinhos
			local a = CFrame.Angles(0, k * 2.4, 0) * CFrame.Angles(math.asin(1 - (k + 0.5) / 14), 0, 0)
			parte(pai, V(0.95, 0.95, 0.16), a * C(0, 0, -2.78), if k % 3 == 0 then e.cor elseif k % 3 == 1 then e.cor2 else BRANCO, M.Foil)
		end
		parte(pai, V(1.2, 0.9, 0.9), C(0, 3, 0) * CFrame.Angles(0, 0, PI / 2), Color3.fromRGB(150, 156, 168), M.Metal, CIL)
	end,
}
Festival.SIMBOLOS = SIMBOLOS

---------------------------------------------------------------- estrelas e cristais que caem
local function criarCoisa(s: any, k: number)
	local pos, quando = Eventos.coisa(s.e.semente, s.vaga, k, s.info.longe)
	return { k = k, pos = s.tee + pos, quando = quando, fase = "espera" }
end
local function cair(s: any, c: any)
	c.fase, c.desde = "caindo", os.clock()
	local m = Instance.new("Model")
	if s.e.info.cai == "estrela" then
		estrela5(m, C(), 1.5, s.cor, M.Foil)
	else
		cristal(m, C(0, -1.2, 0), 1, s.cor)
	end
	local corpo = parte(m, Vector3.one * 0.2, C(), BRANCO)
	corpo.Transparency = 1
	m.PrimaryPart = corpo
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V(0, 0.7, 0), V(0, -0.7, 0)
	a0.Parent, a1.Parent = corpo, corpo
	local r = Instance.new("Trail")
	r.Attachment0, r.Attachment1, r.Lifetime, r.FaceCamera = a0, a1, 0.7, true
	r.Color, r.LightEmission, r.LightInfluence = ColorSequence.new(s.cor:Lerp(BRANCO, 0.5), s.cor2), 0.45, 0
	r.Transparency, r.WidthScale = NumberSequence.new(0.15, 1), NumberSequence.new(1, 0.1)
	r.Parent = corpo
	m.Parent = s.pasta
	c.m, c.rastro = m, r
end
local function pousar(s: any, c: any)
	c.fase = "chao"
	c.rastro.Enabled = false
	local base = c.pos + V(0, 0.75, 0)
	Magia.onda(base, s.cor, 7, 0.8)
	Magia.lancar(base, V(1.4, 0.3, 1.4), R.fumaca(1.1, s.info.chao:Lerp(BRANCO, 0.5), 0.6), 9)
	Magia.lancar(base, V(0.6, 0.3, 0.6), R.risco(0.9, BRANCO, s.cor), 12)
	-- círculo no chão e um facho fraco, para achar de longe
	local pe = parte(s.pasta, Vector3.one * 0.1, C(base), BRANCO)
	pe.Transparency = 1
	c.pe, c.aro = pe, Magia.aro(pe, s.cor, true)
	fita(pe, base, base + V(0, 34, 0), ColorSequence.new(s.cor), 1.5, 2.6, NumberSequence.new(0.62, 1), 0.4)
end
local function sumir(c: any)
	c.fase = "pego"
	if c.m then
		c.m:Destroy()
	end
	if c.pe then
		c.pe:Destroy()
	end
end
local function cuidarDasCoisas(s: any, t: number, raiz: BasePart?)
	for _, c in s.coisas do
		if c.fase == "espera" and t >= c.quando - 1 then
			cair(s, c)
		elseif c.fase == "caindo" then
			local q = math.clamp((os.clock() - c.desde) / 1, 0, 1)
			local de = c.pos + V(26, 74, -30)
			c.m:PivotTo(C(de:Lerp(c.pos + V(0, 2.6, 0), q)) * CFrame.Angles(0, os.clock() * 6, 0))
			if q >= 1 then
				pousar(s, c)
			end
		elseif c.fase == "chao" then
			local z = os.clock()
			c.m:PivotTo(C(c.pos + V(0, 2.8 + math.sin(z * 2.4 + c.k) * 0.35, 0)) * CFrame.Angles(0, z * 1.8 + c.k, 0))
			c.pe.CFrame = C(c.pe.Position) * CFrame.Angles(0, z * 2.4, 0)
			c.aro(2.3 + math.sin(z * 3 + c.k) * 0.2, 0.26, 0.25)
			if raiz and ((raiz.Position - c.pos) * V(1, 0, 1)).Magnitude < 5.5 then
				sumir(c)
				Magia.lancar(c.pos + V(0, 2.8, 0), Vector3.one, R.estrela(1.5, BRANCO, s.cor), 18)
				Magia.onda(c.pos + V(0, 0.8, 0), s.cor, 6, 0.5)
				if Festival.aoPegar then
					Festival.aoPegar(c.k, c.pos)
				end
			end
		end
	end
end

---------------------------------------------------------------- fogos de artifício
local FOGOS = { Color3.fromRGB(255, 104, 120), Color3.fromRGB(255, 206, 92), Color3.fromRGB(112, 214, 255), Color3.fromRGB(180, 130, 255), Color3.fromRGB(130, 240, 150) }
function Festival.fogo(pos: Vector3, n: number)
	local a, b = FOGOS[n % #FOGOS + 1], FOGOS[(n + 2) % #FOGOS + 1]
	local base = pos - V(0, 46, 0)
	Magia.fitas(1, 0.9, { a:Lerp(BRANCO, 0.5) }, 0.6, function(_, t)
		return base:Lerp(pos, 1 - (1 - t) ^ 2) + V(math.sin(t * 9 + n) * 0.6, 0, 0)
	end, 0.35)
	task.delay(0.88, function()
		-- bola de riscos que param no ar e caem brilhando
		local r = R.risco(5, BRANCO:Lerp(a, 0.25), a)
		r.Size, r.SpreadAngle, r.Speed, r.Drag = NumberSequence.new(1.7, 0.4), Vector2.new(180, 180), NumberRange.new(30, 42), 2.4
		r.Acceleration, r.Lifetime = V(0, -7, 0), NumberRange.new(1, 1.7)
		Magia.lancar(pos, Vector3.one, r, 46)
		if n % 2 == 0 then
			local d = table.clone(r)
			d.Color, d.Speed = ColorSequence.new(b), NumberRange.new(14, 20)
			Magia.lancar(pos, Vector3.one, d, 26)
		end
		Magia.lancar(pos, Vector3.one * 5, R.estrela(2.6, BRANCO, b), 10)
	end)
end

---------------------------------------------------------------- o que cada evento faz enquanto dura
local CLIMA: { [string]: any } = { -- cor da tela inteira, bem de leve
	estrelas = Color3.fromRGB(226, 230, 255), dourada = Color3.fromRGB(255, 240, 206), turbo = Color3.fromRGB(255, 236, 226), gigante = Color3.fromRGB(238, 255, 236), meteoros = Color3.fromRGB(240, 228, 255), festa = Color3.fromRGB(228, 226, 255),
}
local AGIR: { [string]: (any, number, number) -> () } = {
	estrelas = function(s, _t, n) -- estrelas cadentes ao longe
		if n % 3 == 0 then
			local x, y = math.random(-120, 120), math.random(80, 120)
			Magia.fitas(1, 1.1, { s.cor }, 0.9, function(_, t)
				return s.tee + V(x + t * 90, y - t * 46, -s.info.longe - 30)
			end, 0.5)
		end
	end,
	dourada = function(s, _t, n) -- pó de ouro e moedas subindo dos buracos
		local b = s.info.buracos[n % 3 + 1]
		Magia.lancar(s.tee + b.pos + V(0, 0.8, 0), V(b.raio * 1.5, 0.2, b.raio * 1.5), R.brasa(2.4, BRANCO:Lerp(s.cor, 0.4), s.cor), 12, 1)
		if n % 4 == 0 then
			Magia.onda(s.tee + b.pos + V(0, 0.9, 0), s.cor, b.raio * 1.5, 1.2)
		end
	end,
	turbo = function(s, _t, n) -- a academia solta brasas e ondas
		local p = s.tee + Config.ACADEMIA
		Magia.lancar(p + V(0, 0.8, 0), V(Config.ACADEMIA_TAM.X, 0.2, Config.ACADEMIA_TAM.Z), R.brasa(1.9, s.cor2, s.cor), 14, 1)
		if n % 3 == 0 then
			Magia.onda(p + V(0, 0.9, 0), s.cor, 17, 1.1)
		end
	end,
	gigante = function(s, t) -- círculos do tamanho novo em volta de cada buraco
		if s.estado() then
			for k, a in s.aros do
				local raio = Formulas.raioAlvo(s.estado(), s.bioma, k)
				a.giro(raio * (1 + math.sin(t * 2.4 + k) * 0.015), 0.7, 0.2)
			end
		end
	end,
	meteoros = function(s, _t, n) -- pedras passando ao fundo
		if n % 4 == 1 then
			local x = math.random(-90, 90)
			Magia.fitas(2, 1.4, { s.cor2, s.cor }, 2.2, function(k, t)
				return s.tee + V(x - t * 60 + k, 110 - t * 96, -s.info.longe - 50 - k)
			end, 0.6)
		end
	end,
	festa = function(s, _t, n)
		if n % 2 == 0 then
			Festival.fogo(s.tee + V(math.random(-70, 70), math.random(62, 92), -s.info.longe * (0.55 + math.random() * 0.4)), n // 2)
		end
	end,
}

local function montar(e: any, bioma: number, vaga: number, estado: () -> any, meio: boolean)
	local info = Config.biomas[bioma]
	local g = Instance.new("Folder")
	g.Name = "Festival"
	local tee = Config.tee(bioma, vaga)
	local s: any = { e = e, id = e.info.id, info = info, cor = e.info.cor, cor2 = e.info.cor2, tee = tee, bioma = bioma, vaga = vaga, pasta = g, estado = estado, coisas = {}, aros = {}, nasceu = os.clock(), pulso = 0 }
	-- arco do evento: dois mastros com panos, luzes e o símbolo gigante girando no meio
	local centro = tee + V(0, 25, -15)
	for _, l in { -1, 1 } do
		local pe = tee + V(l * 34.4, 0, -15)
		parte(g, V(1.2, 5.4, 5.4), C(pe + V(0, 0.4, 0)) * CFrame.Angles(0, 0, PI / 2), Color3.fromRGB(70, 66, 82), M.Marble, CIL)
		parte(g, V(30, 1.3, 1.3), C(pe + V(0, 15.5, 0)) * CFrame.Angles(0, 0, PI / 2), Color3.fromRGB(222, 224, 232), M.Metal, CIL)
		for k = 0, 2 do
			parte(g, V(0.7, 2.1, 2.1), C(pe + V(0, 5 + k * 9.6, 0)) * CFrame.Angles(0, 0, PI / 2), s.cor, M.Metal, CIL)
		end
		parte(g, Vector3.one * 2.6, C(pe + V(0, 31.6, 0)), s.cor2, M.Foil, BOLA)
		-- bandeirola comprida pendurada, com ponta
		parte(g, V(3.6, 11, 0.25), C(pe + V(-l * 2.6, 22, 0)), s.cor, M.Fabric)
		parte(g, V(3.7, 1.2, 0.3), C(pe + V(-l * 2.6, 26.6, 0)), s.cor2, M.Fabric)
		for _, q in { -1, 1 } do
			parte(g, V(0.25, 2, 1.8), C(pe + V(-l * 2.6 + q * 0.9, 15.5, 0)) * CFrame.Angles(0, q * PI / 2, 0) * CFrame.Angles(PI, 0, 0), s.cor, M.Fabric, CUNHA)
		end
	end
	local base = parte(g, Vector3.one * 0.1, C(centro), BRANCO)
	base.Transparency = 1
	for k = 0, 1 do -- dois panos cruzando a pista
		local y = 31 - k * 3 - centro.Y + tee.Y
		for _, l in { -1, 1 } do
			fita(base, centro + V(l * 34, y, 0), centro + V(0, y + 1, -k * 0.6), ColorSequence.new(if k == 0 then s.cor else s.cor2), 1.7, 1.7, NumberSequence.new(0.05), 0, 7)
		end
	end
	-- símbolo
	local simbolo = Instance.new("Model")
	SIMBOLOS[s.id](simbolo, e.info)
	local eixo = parte(simbolo, Vector3.one * 0.2, C(), BRANCO)
	eixo.Transparency = 1
	simbolo.PrimaryPart = eixo
	simbolo.Parent = g
	s.simbolo, s.centro, s.base = simbolo, centro, base
	s.volta1, s.volta2 = Magia.aro(eixo, s.cor, true), nil
	local eixo2 = parte(g, Vector3.one * 0.1, C(centro), BRANCO)
	eixo2.Transparency = 1
	s.eixo2, s.volta2 = eixo2, Magia.aro(eixo2, s.cor2, true)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = s.cor, 40, 0.9, false
	luz.Parent = base
	-- feixes de luz abrindo atrás do símbolo
	if Qualidade.atual().efeitos >= 1 then
		for k = -2, 2 do
			fita(base, centro + V(0, -2, -2), centro + V(k * 17, 58 - math.abs(k) * 5, -30), ColorSequence.new(if k % 2 == 0 then s.cor else s.cor2, BRANCO), 1.2, 13, NumberSequence.new(0.72, 1), 0.4)
		end
	end
	if s.id == "gigante" then
		for k = 1, 3 do
			local p = parte(g, Vector3.one * 0.1, C(tee + info.buracos[k].pos + V(0, 0.95, 0)), BRANCO)
			p.Transparency = 1
			s.aros[k] = { p = p, giro = Magia.aro(p, if k == 3 then Color3.fromRGB(255, 214, 90) else s.cor2) }
		end
	end
	if e.info.cai then
		for k = 1, Eventos.COISAS do
			s.coisas[k] = criarCoisa(s, k)
		end
	end
	g.Parent = workspace
	TweenService:Create(filtro, TweenInfo.new(1.5), { TintColor = CLIMA[s.id] }):Play()
	palco = s
	if not meio and Festival.aoComecar then
		Festival.aoComecar(e.info, C(centro))
	end
end

function Festival.desmontar()
	if palco then
		for _, c in palco.coisas do
			c.fase = "pego"
		end
		palco.pasta:Destroy()
		palco = nil
		TweenService:Create(filtro, TweenInfo.new(1.5), { TintColor = BRANCO }):Play()
	end
end

function Festival.iniciar(estado: () -> any)
	filtro = Instance.new("ColorCorrectionEffect")
	filtro.Name = "FestaClima"
	filtro.Parent = Lighting
	RunService.Heartbeat:Connect(function()
		local d = estado()
		if not d then
			return
		end
		local e = Eventos.agora()
		Formulas.evento = e and e.info -- a mira e os números da tela já contam com o evento
		if palco and (not e or palco.e ~= e or palco.bioma ~= d.bioma or palco.vaga ~= d.vaga) then
			if e == nil then
				Magia.onda(palco.centro, palco.cor, 30, 1.2)
			end
			Festival.desmontar()
		end
		if not e then
			return
		end
		local t = workspace:GetServerTimeNow() - e.inicio
		if not palco then
			montar(e, d.bioma, d.vaga, estado, t > 4) -- quem chega no meio não vê a abertura
		end
		local s = palco
		local z = os.clock()
		-- o símbolo desce do céu, quica e fica girando
		local q = math.clamp((z - s.nasceu) / 1.5, 0, 1)
		local desce = (1 - q) ^ 2 * 60 - math.sin(q * PI) * 2.4 * q
		local pos = s.centro + V(0, desce + math.sin(z * 1.3) * 0.7, 0)
		s.simbolo:PivotTo(C(pos) * CFrame.Angles(0, z * 0.9 + (1 - q) * 9, 0) * CFrame.Angles(0, 0, math.sin(z * 0.8) * 0.06))
		s.volta1(7.4, 0.5, 0.3)
		s.eixo2.CFrame = C(pos) * CFrame.Angles(0.5 + math.sin(z * 0.7) * 0.2, -z * 1.5, 0.25)
		s.volta2(9, 0.36, 0.35)
		if not s.chegou and q >= 1 then
			s.chegou = true
			Magia.onda(s.centro, s.cor, 26, 1, 0, CFrame.Angles(PI / 2, 0, 0))
			Magia.lancar(s.centro, Vector3.one * 5, R.estrela(3.4, BRANCO, s.cor), 30)
		end
		local corpo = game:GetService("Players").LocalPlayer.Character
		cuidarDasCoisas(s, t, corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?)
		if s.id == "gigante" then
			AGIR.gigante(s, z, 0)
		elseif z - s.nasceu > s.pulso then
			s.pulso += 0.7
			AGIR[s.id](s, z, math.floor(s.pulso / 0.7 + 0.5))
		end
	end)
end

return Festival
