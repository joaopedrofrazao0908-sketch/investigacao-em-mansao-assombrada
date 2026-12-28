-- EFEITOS: ondas, projéteis, números de dano, tremor de câmera e sons.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Efeitos = {}

local pasta = Instance.new("Folder")
pasta.Name = "Efeitos"
pasta.Parent = workspace

local DEITADO = CFrame.Angles(0, 0, math.pi / 2)
local projeteis: { [number]: any } = {}
local tremor = 0

-- sons que já vêm com o Roblox (não dependem de permissão)
local SONS = {
	golpe = { "rbxasset://sounds/swordslash.wav", 0.35 },
	onda = { "rbxasset://sounds/collide.wav", 0.8 },
	projetil = { "rbxasset://sounds/Rocket shot.wav", 0.35 },
	explosao = { "rbxasset://sounds/collide.wav", 0.6 },
	rugido = { "rbxasset://sounds/bass.wav", 0.8 },
	rastro = { "rbxasset://sounds/swordlunge.wav", 0.5 },
	xp = { "rbxasset://sounds/electronicpingshort.wav", 0.25 },
	subiu = { "rbxasset://sounds/victory.wav", 0.5 },
	evolucao = { "rbxasset://sounds/victory.wav", 0.8 },
}
local function som(nome: string)
	local s = SONS[nome]
	if s then
		local som_ = Instance.new("Sound")
		som_.SoundId = s[1]
		som_.Volume = s[2]
		som_.PlaybackSpeed = 0.9 + math.random() * 0.2
		som_.Parent = pasta
		som_:Play()
		Debris:AddItem(som_, 4)
	end
end

local function parte(tamanho: Vector3, cf: CFrame, cor: Color3, forma: Enum.PartType, transparencia: number): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Size = tamanho
	p.CFrame = cf
	p.Color = cor
	p.Shape = forma
	p.Transparency = transparencia
	p.Parent = pasta
	return p
end

local function sumir(p: Instance, tempo: number, metas: any)
	TweenService:Create(p, TweenInfo.new(tempo, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), metas):Play()
	Debris:AddItem(p, tempo + 0.05)
end

local function disco(pos: Vector3, raio: number, cor: Color3, tempo: number)
	local p = parte(Vector3.new(0.4, 1, 1), CFrame.new(pos.X, 0.4, pos.Z) * DEITADO, cor, Enum.PartType.Cylinder, 0.35)
	sumir(p, tempo, { Size = Vector3.new(0.4, raio * 2, raio * 2), Transparency = 1 })
end

local function esfera(pos: Vector3, raio: number, cor: Color3, tempo: number)
	local p = parte(Vector3.one, CFrame.new(pos), cor, Enum.PartType.Ball, 0.3)
	sumir(p, tempo, { Size = Vector3.one * raio * 2, Transparency = 1 })
end

local function faiscas(pos: Vector3, raio: number, cor: Color3, quantas: number)
	for _ = 1, quantas do
		local t = raio * (0.12 + math.random() * 0.15)
		local p = parte(Vector3.one * t, CFrame.new(pos), cor, Enum.PartType.Ball, 0)
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5) * raio * 3
		sumir(p, 0.5 + math.random() * 0.4, { Position = pos + dir, Size = Vector3.one * 0.05, Transparency = 0.6 })
	end
end

local function numero(pos: Vector3, texto: string, cor: Color3, tamanho: number)
	local p = parte(Vector3.one * 0.2, CFrame.new(pos + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 3), cor, Enum.PartType.Ball, 1)
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(160, tamanho)
	g.AlwaysOnTop = true
	g.LightInfluence = 0
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = texto
	t.TextColor3 = cor
	t.TextStrokeTransparency = 0.1
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.Parent = g
	TweenService:Create(t, TweenInfo.new(0.8), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	sumir(p, 0.8, { Position = p.Position + Vector3.new(0, 5, 0) })
end

local function tremer(pos: Vector3, forca: number)
	local camera = workspace.CurrentCamera
	if camera then
		local d = (camera.CFrame.Position - pos).Magnitude
		tremor = math.min(1.2, tremor + forca * math.clamp(1 - d / 160, 0, 1))
	end
end

local mostrar: { [string]: (Vector3, any) -> () } = {
	golpe = function(pos, d)
		esfera(pos, d.raio, d.cor, 0.18)
	end,
	numero = function(pos, d)
		numero(pos, tostring(d.valor), if d.inimigo then Color3.fromRGB(255, 240, 130) else Color3.fromRGB(255, 90, 80), 34)
	end,
	xp = function(pos, d)
		numero(pos + Vector3.new(0, 3, 0), "+" .. d.valor .. " XP", Color3.fromRGB(130, 255, 170), 38)
	end,
	onda = function(pos, d)
		disco(pos, d.raio, d.cor, 0.45)
		faiscas(Vector3.new(pos.X, 1, pos.Z), d.raio * 0.4, d.cor, 8)
		tremer(pos, 0.5)
	end,
	perigo = function(pos, d)
		local vermelho = Color3.fromRGB(255, 50, 40)
		local borda = parte(Vector3.new(0.3, d.raio * 2, d.raio * 2), CFrame.new(pos.X, 0.3, pos.Z) * DEITADO, vermelho, Enum.PartType.Cylinder, 0.75)
		Debris:AddItem(borda, d.duracao)
		local dentro = parte(Vector3.new(0.4, 1, 1), CFrame.new(pos.X, 0.36, pos.Z) * DEITADO, vermelho, Enum.PartType.Cylinder, 0.5)
		TweenService:Create(dentro, TweenInfo.new(d.duracao, Enum.EasingStyle.Linear), { Size = Vector3.new(0.4, d.raio * 2, d.raio * 2) }):Play()
		Debris:AddItem(dentro, d.duracao)
	end,
	projetil = function(pos, d)
		local p = parte(Vector3.one * d.raio * 1.6, CFrame.new(pos), d.cor, Enum.PartType.Ball, 0.05)
		projeteis[d.id] = { peca = p, origem = pos, d = d, tempo = 0, rastro = 0 }
	end,
	explosao = function(pos, d)
		local p = projeteis[d.id]
		if p then
			p.peca:Destroy()
			projeteis[d.id] = nil
		end
		esfera(pos, d.raio, d.cor, 0.35)
		faiscas(pos, d.raio * 0.6, d.cor, 8)
		tremer(pos, 0.25)
	end,
	rastro = function(pos, d)
		for i = 0, 5 do
			esfera(pos + d.direcao * d.alcance * i / 5, d.raio * 1.2, d.cor, 0.3 + i * 0.05)
		end
	end,
	rugido = function(pos, d)
		for i = 1, 3 do
			task.delay((i - 1) * 0.12, disco, pos, d.raio * i / 3, d.cor, 0.5)
		end
		tremer(pos, 0.7)
	end,
	cataclismo = function(pos, d)
		disco(pos, d.raio, d.cor, 2.2)
		for i = 1, 26 do
			task.delay(i * 0.075, function()
				local a, r = math.random() * math.pi * 2, math.sqrt(math.random()) * d.raio
				local alvo = Vector3.new(pos.X + math.cos(a) * r, 0.5, pos.Z + math.sin(a) * r)
				local m = parte(Vector3.one * 5, CFrame.new(alvo + Vector3.new(20, 70, 10)), d.cor, Enum.PartType.Ball, 0)
				TweenService:Create(m, TweenInfo.new(0.35, Enum.EasingStyle.Linear), { Position = alvo }):Play()
				task.delay(0.35, function()
					m:Destroy()
					esfera(alvo, 9, d.cor, 0.35)
					tremer(alvo, 0.25)
				end)
			end)
		end
	end,
	morte = function(pos, d)
		esfera(pos, d.raio * 1.3, d.cor, 0.35)
		faiscas(pos, d.raio, d.cor, 14)
	end,
	subiu = function(pos, d)
		disco(pos, d.raio * 2, d.cor, 0.8)
		faiscas(pos, d.raio, d.cor, 16)
	end,
	evolucao = function(pos, d)
		local pilar = parte(Vector3.new(220, d.raio, d.raio), CFrame.new(pos + Vector3.new(0, 100, 0)) * DEITADO, d.cor, Enum.PartType.Cylinder, 0.2)
		sumir(pilar, 1.3, { Size = Vector3.new(220, 0.1, 0.1), Transparency = 1 })
		for i = 1, 3 do
			task.delay((i - 1) * 0.2, disco, pos, d.raio * (1 + i * 0.4), d.cor, 0.9)
		end
		faiscas(pos, d.raio, d.cor, 26)
		tremer(pos, 1)
	end,
	impulso = function(_, d)
		local corpo = Players.LocalPlayer.Character
		local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart")
		local centro = raiz and raiz:FindFirstChild("Centro")
		if raiz and centro then
			local forca = Instance.new("LinearVelocity")
			forca.Attachment0 = centro :: Attachment
			forca.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
			forca.PrimaryTangentAxis = Vector3.xAxis
			forca.SecondaryTangentAxis = Vector3.zAxis
			forca.PlaneVelocity = Vector2.new(d.direcao.X, d.direcao.Z) * d.velocidade
			forca.MaxForce = math.huge
			forca.Parent = raiz
			Debris:AddItem(forca, d.duracao)
		end
	end,
}

function Efeitos.mostrar(tipo: string, pos: Vector3, dados: any)
	local f = mostrar[tipo]
	if f then
		f(pos, dados)
		som(tipo)
	end
end

function Efeitos.iniciar()
	RunService.RenderStepped:Connect(function(dt)
		for id, p in projeteis do
			p.tempo += dt
			if p.tempo > p.d.duracao then
				p.peca:Destroy()
				projeteis[id] = nil
			else
				p.peca.CFrame = CFrame.new(p.origem + p.d.direcao * p.d.velocidade * p.tempo)
				p.rastro += dt
				if p.rastro > 0.04 then
					p.rastro = 0
					local r = parte(p.peca.Size * 0.7, p.peca.CFrame, p.d.cor, Enum.PartType.Ball, 0.5)
					sumir(r, 0.3, { Size = Vector3.one * 0.1, Transparency = 1 })
				end
			end
		end
	end)
	-- depois da câmera padrão, para o tremor aparecer
	RunService:BindToRenderStep("Tremor", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if tremor > 0.01 then
			tremor *= math.exp(-6 * dt)
			local camera = workspace.CurrentCamera
			camera.CFrame *= CFrame.new((math.random() - 0.5) * tremor * 1.5, (math.random() - 0.5) * tremor * 1.5, 0)
		end
	end)
end

return Efeitos
