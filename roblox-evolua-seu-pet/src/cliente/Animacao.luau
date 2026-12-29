-- ANIMAÇÃO: move os animais com suavidade e mexe pernas, asas, caudas e orelhas por código.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Pets = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Pets"))
local Animacao = {}

local criaturas: { [Model]: any } = {}
Animacao.criaturas = criaturas
local eu = Players.LocalPlayer

local function texto(pai: Instance, y: number, altura: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromScale(0, y)
	t.Size = UDim2.fromScale(1, altura)
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = cor
	t.TextStrokeTransparency = 0.25
	t.Parent = pai
	return t
end

-- Nome, nível e barra de vida em cima do animal
local function criarPlaca(modelo: Model, raiz: BasePart): any
	local escala = modelo:GetAttribute("Escala") :: number
	local inimigo = modelo:GetAttribute("Inimigo") == true
	local raridade = Pets.raridades[modelo:GetAttribute("Raridade") or "comum"]
	local g = Instance.new("BillboardGui")
	g.Name = "Placa"
	g.Adornee = raiz
	g.Size = UDim2.new(3 + escala, 40, 0.8 + escala * 0.25, 13)
	g.StudsOffsetWorldSpace = Vector3.new(0, (modelo:GetAttribute("Altura") :: number) * 0.62 + 0.8, 0)
	g.MaxDistance = if modelo:GetAttribute("Chefe") then 220 else 85
	g.LightInfluence = 0
	local nome = texto(g, 0, 0.62, if inimigo then Color3.fromRGB(255, 205, 195) else raridade.cor)
	local fundo = Instance.new("Frame")
	fundo.Size = UDim2.fromScale(0.9, 0.24)
	fundo.Position = UDim2.fromScale(0.05, 0.68)
	fundo.BackgroundColor3 = Color3.fromRGB(25, 20, 30)
	fundo.BorderSizePixel = 0
	fundo.Parent = g
	local barra = Instance.new("Frame")
	barra.Size = UDim2.fromScale(1, 1)
	barra.BorderSizePixel = 0
	barra.BackgroundColor3 = if inimigo then Color3.fromRGB(235, 75, 70) else Color3.fromRGB(95, 220, 120)
	barra.Parent = fundo
	g.Parent = modelo
	return { nome = nome, barra = barra, gui = g }
end

local function adicionar(modelo: Instance)
	if not modelo:IsA("Model") or criaturas[modelo] then
		return
	end
	local raiz = modelo:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not raiz or not modelo.Parent then
		return
	end
	local c: any = {
		raiz = raiz, juntas = {}, fase = math.random() * 6, golpe = 0, tipoGolpe = "golpe", rapidez = 0, giro = 0, caido = 0,
		escala = modelo:GetAttribute("Escala") or 1, altura = modelo:GetAttribute("AlturaRaiz") or 1, topo = modelo:GetAttribute("TopoCorpo") or 1,
		voa = modelo:GetAttribute("Voa") == true, pos = modelo:GetAttribute("Pos") or raiz.Position, meu = modelo:GetAttribute("Dono") == eu.UserId,
		placa = criarPlaca(modelo, raiz),
	}
	criaturas[modelo] = c
	local function guardar(d: Instance)
		if d:IsA("Motor6D") then
			c.juntas[d] = { base = d.C0, tipo = d.Name:match("^%a+"), n = tonumber(d.Name:match("%d+$")) or 0 }
		end
	end
	for _, d in modelo:GetDescendants() do
		guardar(d)
	end
	modelo.DescendantAdded:Connect(guardar)
	modelo:GetAttributeChangedSignal("GolpeN"):Connect(function()
		c.golpe = 1
		c.tipoGolpe = modelo:GetAttribute("Golpe") or "golpe"
	end)
end

-- Desenha a pose do animal. Também é usada nos retratos da tela.
function Animacao.posar(c: any, dt: number)
	local andando = math.clamp(c.rapidez / 5, 0, 1)
	c.fase += dt * (2 + math.min(15, c.rapidez / c.escala * 1.2))
	c.golpe = math.max(0, c.golpe - dt * (if c.tipoGolpe == "especial" then 1.8 else 3.4))
	local f = c.fase
	local g = math.sin(c.golpe * math.pi) -- sobe e desce uma vez por golpe
	local especial = c.tipoGolpe == "especial"
	local s = c.escala
	for junta, j in c.juntas do
		local n = j.n
		local lado = if n % 2 == 1 then -1 else 1
		local giro: CFrame
		if j.tipo == "Perna" then
			giro = CFrame.Angles(math.sin(f + (n + math.ceil(n / 2)) * math.pi) * 0.7 * andando, 0, 0)
		elseif j.tipo == "Pata" then -- aranhas
			giro = CFrame.Angles(0, math.sin(f * 1.3 + (n + math.ceil(n / 2)) * math.pi) * 0.4 * andando, lado * math.max(0, math.cos(f * 1.3 + n * math.pi)) * 0.25 * andando)
		elseif j.tipo == "Asa" then
			local forca = if c.voa or c.planando then 0.55 else 0.14 + 0.25 * andando
			giro = CFrame.Angles(0, 0, lado * (math.sin(f * (if c.voa or c.planando then 1.6 else 0.7)) * forca + g * 0.7))
		elseif j.tipo == "Cauda" then
			giro = CFrame.Angles(math.cos(f * 0.4 - n * 0.5) * 0.04, math.sin(f * 0.7 - n * 0.6) * (0.14 + 0.05 * andando), 0)
		elseif j.tipo == "Tromba" then
			giro = CFrame.Angles(math.sin(f * 0.5 - n * 0.4) * 0.06 - g * 0.18, math.sin(f * 0.4 - n * 0.4) * 0.07, 0)
		elseif j.tipo == "Orelha" then
			giro = CFrame.Angles(math.sin(f * 0.5 + n) * 0.06 + 0.18 * andando, 0, lado * math.max(0, math.sin(f * 0.37 + n * 2) - 0.85) * 1.6)
		elseif j.tipo == "Braco" or j.tipo == "Pinca" then
			giro = CFrame.Angles(math.sin(f + n * math.pi) * -0.45 * andando + g * (if especial then 2.2 else 1.5), 0, 0)
		elseif j.tipo == "Cabeca" then
			giro = CFrame.new(0, math.sin(f * 0.5) * 0.04 * s, -g * 0.45 * s) * CFrame.Angles(if especial then g * 0.5 else -g * 0.4 + math.sin(f * 0.5) * 0.03, math.sin(f * 0.23) * 0.12 * (1 - andando), 0)
		elseif j.tipo == "Mandibula" then
			giro = CFrame.Angles(-g * 0.55 - 0.03, 0, 0)
		else -- corpo: balança e respira
			giro = CFrame.new(0, (math.abs(math.sin(f)) * 0.1 * andando + math.sin(f * 0.5) * 0.025) * s, 0) * CFrame.Angles(math.sin(f * 2) * 0.03 * andando, 0, math.sin(f) * 0.04 * andando)
		end
		junta.C0 = j.base * giro
	end
end

function Animacao.preparar(modelo: Model): any
	local c: any = { juntas = {}, fase = math.random() * 6, golpe = 0, tipoGolpe = "golpe", rapidez = 0, escala = modelo:GetAttribute("Escala") or 1, voa = modelo:GetAttribute("Voa") }
	for _, d in modelo:GetDescendants() do
		if d:IsA("Motor6D") then
			c.juntas[d] = { base = d.C0, tipo = d.Name:match("^%a+"), n = tonumber(d.Name:match("%d+$")) or 0 }
		end
	end
	return c
end

local function anguloPara(d: Vector3): number
	return math.atan2(-d.X, -d.Z)
end

local function mover(modelo: Model, c: any, dt: number)
	local montador = modelo:GetAttribute("Montado")
	local dono = if montador then Players:FindFirstChild(montador) else nil
	local corpo = dono and (dono :: Player).Character
	local raizDono = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raizDono then
		-- montado: o animal fica exatamente embaixo do cavaleiro
		local v = raizDono.AssemblyLinearVelocity
		c.rapidez = Vector3.new(v.X, 0, v.Z).Magnitude
		local cf = raizDono.CFrame * CFrame.new(0, -(c.topo + 0.9), 0)
		c.planando = cf.Position.Y > c.altura + 1
		c.pos = Vector3.new(cf.Position.X, 0, cf.Position.Z)
		c.giro = anguloPara(raizDono.CFrame.LookVector)
		c.raiz.CFrame = cf
		return
	end
	c.planando = false
	local meta = (modelo:GetAttribute("Pos") or c.pos) :: Vector3
	local antes = c.pos
	if (meta - c.pos).Magnitude > 60 then
		c.pos = meta
		antes = meta
	else
		c.pos = c.pos:Lerp(meta, 1 - math.exp(-9 * dt))
	end
	local d = c.pos - antes
	c.rapidez += (d.Magnitude / math.max(dt, 1 / 240) - c.rapidez) * math.min(1, dt * 10)
	local olhar = modelo:GetAttribute("Olhar") :: Vector3?
	if olhar then
		local para = Vector3.new(olhar.X - c.pos.X, 0, olhar.Z - c.pos.Z)
		if para.Magnitude > 0.8 then
			local falta = (anguloPara(para) - c.giro + math.pi) % (math.pi * 2) - math.pi
			c.giro += falta * (1 - math.exp(-10 * dt))
		end
	end
	local caido = modelo:GetAttribute("Caido") == true
	c.caido += ((if caido then 1 else 0) - c.caido) * math.min(1, dt * 6)
	local altura = c.altura * (1 - c.caido * 0.45) + (if c.voa then (math.sin(c.fase * 0.5) * 0.25 + 0.7) * c.escala * (1 - c.caido) else 0)
	c.raiz.CFrame = CFrame.new(c.pos.X, altura, c.pos.Z) * CFrame.Angles(0, c.giro, 0) * CFrame.Angles(0, 0, c.caido * 1.45)
end

-- Pose de cavaleiro: dobra as pernas do avatar por cima da animação normal
local QUADRIS = {
	LeftHip = CFrame.Angles(1.35, 0, -0.35), RightHip = CFrame.Angles(1.35, 0, 0.35),
	["Left Hip"] = CFrame.Angles(0, 0, -1.4), ["Right Hip"] = CFrame.Angles(0, 0, 1.4),
	LeftKnee = CFrame.Angles(-1, 0, 0), RightKnee = CFrame.Angles(-1, 0, 0),
}
local function sentar()
	for _, j in Players:GetPlayers() do
		local corpo = j.Character
		if corpo and corpo:GetAttribute("Montado") then
			for _, d in corpo:GetDescendants() do
				if d:IsA("Motor6D") and QUADRIS[d.Name] then
					d.Transform = QUADRIS[d.Name]
				end
			end
		end
	end
end

function Animacao.iniciar()
	CollectionService:GetInstanceAddedSignal("Criatura"):Connect(adicionar)
	CollectionService:GetInstanceRemovedSignal("Criatura"):Connect(function(m)
		criaturas[m :: Model] = nil
	end)
	for _, m in CollectionService:GetTagged("Criatura") do
		task.spawn(adicionar, m)
	end
	RunService.PreSimulation:Connect(sentar)

	RunService.RenderStepped:Connect(function(dt)
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local foco = camera.CFrame.Position
		for modelo, c in criaturas do
			local meta = (modelo:GetAttribute("Pos") or c.pos) :: Vector3
			local longe = (meta - foco).Magnitude
			if longe > 260 then
				continue
			end
			mover(modelo, c, dt)
			if longe < 170 then
				Animacao.posar(c, dt)
			end
			local caido = modelo:GetAttribute("Caido") == true
			c.placa.gui.Enabled = not modelo:GetAttribute("Montado")
			c.placa.nome.Text = if caido then "Descansando..." else modelo.Name .. "  Nv " .. tostring(modelo:GetAttribute("Nivel") or 1)
			c.placa.barra.Size = UDim2.fromScale(math.clamp(((modelo:GetAttribute("Vida") or 1) :: number) / math.max(1, (modelo:GetAttribute("VidaMax") or 1) :: number), 0, 1), 1)
		end
	end)
end

return Animacao
