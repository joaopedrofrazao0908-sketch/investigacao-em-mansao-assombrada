-- ANIMAÇÃO: mexe pernas, asas, cauda e braços de todas as criaturas por código.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Animacao = {}

local criaturas: { [Model]: any } = {}

local function texto(pai: Instance, y: number, altura: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromScale(0, y)
	t.Size = UDim2.fromScale(1, altura)
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = cor
	t.TextStrokeTransparency = 0.3
	t.Parent = pai
	return t
end

-- Nome, nível e barra de vida em cima da criatura
local function criarPlaca(modelo: Model, raiz: BasePart): any
	local escala = modelo:GetAttribute("Escala") :: number
	local g = Instance.new("BillboardGui")
	g.Name = "Placa"
	g.Adornee = raiz
	g.Size = UDim2.new(3 + escala * 1.2, 40, 1 + escala * 0.35, 14)
	g.StudsOffsetWorldSpace = Vector3.new(0, (modelo:GetAttribute("Altura") :: number) * 0.75 + 1, 0)
	g.MaxDistance = if modelo:GetAttribute("Chefe") then 220 else 95
	g.LightInfluence = 0
	local inimigo = modelo:GetAttribute("Inimigo") == true
	local nome = texto(g, 0, 0.62, if inimigo then Color3.fromRGB(255, 215, 205) else Color3.fromRGB(160, 225, 255))
	local fundo = Instance.new("Frame")
	fundo.Size = UDim2.fromScale(0.9, 0.24)
	fundo.Position = UDim2.fromScale(0.05, 0.68)
	fundo.BackgroundColor3 = Color3.fromRGB(25, 20, 30)
	fundo.BorderSizePixel = 0
	fundo.Parent = g
	local barra = Instance.new("Frame")
	barra.Size = UDim2.fromScale(1, 1)
	barra.BorderSizePixel = 0
	barra.BackgroundColor3 = if inimigo then Color3.fromRGB(235, 75, 70) else Color3.fromRGB(90, 200, 255)
	barra.Parent = fundo
	g.Parent = modelo
	return { nome = nome, barra = barra }
end

local function adicionar(modelo: Instance)
	if not modelo:IsA("Model") or criaturas[modelo] then
		return
	end
	local raiz = modelo:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local hum = modelo:WaitForChild("Humanoid", 10) :: Humanoid?
	if not raiz or not hum or not modelo.Parent then
		return
	end
	local minha = not modelo:GetAttribute("Inimigo") and modelo.Name == Players.LocalPlayer.Name
	criaturas[modelo] = {
		raiz = raiz, hum = hum, juntas = {}, fase = math.random() * 6, golpe = 0, tipoGolpe = "golpe",
		escala = modelo:GetAttribute("Escala") or 1, placa = if minha then nil else criarPlaca(modelo, raiz),
	}
	local c = criaturas[modelo]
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

function Animacao.iniciar()
	CollectionService:GetInstanceAddedSignal("Criatura"):Connect(adicionar)
	CollectionService:GetInstanceRemovedSignal("Criatura"):Connect(function(m)
		criaturas[m :: Model] = nil
	end)
	for _, m in CollectionService:GetTagged("Criatura") do
		task.spawn(adicionar, m)
	end

	RunService.RenderStepped:Connect(function(dt)
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local foco = camera.CFrame.Position
		for modelo, c in criaturas do
			if (c.raiz.Position - foco).Magnitude > 230 then
				continue
			end
			local v = c.raiz.AssemblyLinearVelocity
			local rapidez = Vector3.new(v.X, 0, v.Z).Magnitude
			local andando = math.clamp(rapidez / 6, 0, 1)
			c.fase += dt * (2 + math.min(16, rapidez / c.escala * 1.1))
			c.golpe = math.max(0, c.golpe - dt * 3.2)
			local f = c.fase
			local g = math.sin(c.golpe * math.pi) -- sobe e desce uma vez por golpe
			local rugindo = c.tipoGolpe == "rugido" or c.tipoGolpe == "cataclismo"
			for junta, j in c.juntas do
				local n = j.n
				local lado = if n % 2 == 1 then -1 else 1
				local giro: CFrame
				if j.tipo == "Perna" then
					local fila = math.ceil(n / 2)
					giro = CFrame.Angles(math.sin(f + (n % 2) * math.pi + fila * math.pi) * 0.65 * andando, 0, 0)
				elseif j.tipo == "Asa" then
					giro = CFrame.Angles(0, 0, lado * (math.sin(f * 0.8) * 0.3 + g * 0.6))
				elseif j.tipo == "Cauda" then
					giro = CFrame.Angles(0, math.sin(f * 0.6 - n * 0.6) * 0.16, 0)
				elseif j.tipo == "Braco" then
					giro = CFrame.Angles(math.sin(f + (n % 2) * math.pi) * -0.45 * andando + g * (if rugindo then 2.4 else 1.7), 0, 0)
				elseif j.tipo == "Cabeca" then
					giro = CFrame.new(0, math.sin(f * 0.5) * 0.04 * c.escala, -g * 0.5 * c.escala) * CFrame.Angles(if rugindo then g * 0.6 else -g * 0.35, 0, 0)
				elseif j.tipo == "Mandibula" then
					giro = CFrame.Angles(-g * 0.7 - 0.05, 0, 0)
				else -- corpo: balança e respira
					giro = CFrame.new(0, math.abs(math.sin(f)) * 0.08 * c.escala * andando, 0) * CFrame.Angles(0, 0, math.sin(f) * 0.05 * andando)
				end
				junta.C0 = j.base * giro
			end
			if c.placa then
				c.placa.nome.Text = (modelo:GetAttribute("Apelido") or modelo.Name) .. "  Nv " .. tostring(modelo:GetAttribute("Nivel") or 1)
				c.placa.barra.Size = UDim2.fromScale(math.clamp(c.hum.Health / math.max(1, c.hum.MaxHealth), 0, 1), 1)
			end
		end
	end)
end

return Animacao
