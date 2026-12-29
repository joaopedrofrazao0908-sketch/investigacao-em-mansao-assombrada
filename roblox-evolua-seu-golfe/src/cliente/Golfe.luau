-- GOLFE: mira, barra de força, câmera e voo da bola.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Compartilhado = game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Modelos = require(Compartilhado:WaitForChild("Modelos"))
local Golfe = {}

Golfe.fase = "livre" -- livre, mira, forca, voando
Golfe.valor = 0
Golfe.aoTerminar = nil :: any -- (dados do voo)
local enviar: (string, any?) -> ()
local eu = Players.LocalPlayer
local estado: any
local inicio, graus = 0, 0
local pasta = Instance.new("Folder")
pasta.Name = "Efeitos"
pasta.Parent = workspace

local DEITADO = CFrame.Angles(0, 0, math.pi / 2)
local SONS = { tacada = { "rbxasset://sounds/swordslash.wav", 0.6 }, buraco = { "rbxasset://sounds/victory.wav", 0.7 }, erro = { "rbxasset://sounds/collide.wav", 0.4 }, treino = { "rbxasset://sounds/swordlunge.wav", 0.15 }, trava = { "rbxasset://sounds/electronicpingshort.wav", 0.4 } }
function Golfe.som(nome: string)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume = SONS[nome][1], SONS[nome][2]
	s.PlaybackSpeed = 0.95 + math.random() * 0.1
	s.Parent = pasta
	s:Play()
	Debris:AddItem(s, 4)
end

local function peca(tam: Vector3, cf: CFrame, cor: Color3, forma: Enum.PartType, transparencia: number): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.Neon
	p.Size, p.CFrame, p.Color, p.Shape, p.Transparency = tam, cf, cor, forma, transparencia
	p.Parent = pasta
	return p
end

-- marcas no chão que só aparecem mirando
local linha: { Part } = {}
local alvo: Part
local aneis: { Part } = {}
local function esconder()
	for _, p in linha do
		p.Transparency = 1
	end
	for _, p in aneis do
		p.Transparency = 1
	end
	alvo.Transparency = 1
end

local function camera(cf: CFrame, dt: number)
	local c = workspace.CurrentCamera
	c.CameraType = Enum.CameraType.Scriptable
	c.CFrame = c.CFrame:Lerp(cf, 1 - math.exp(-7 * dt))
end
local function devolverCamera()
	local c = workspace.CurrentCamera
	c.CameraType = Enum.CameraType.Custom
	local corpo = eu.Character
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if hum then
		c.CameraSubject = hum
	end
end

function Golfe.comecar(e: any)
	local corpo = eu.Character
	if Golfe.fase ~= "livre" or not corpo or not corpo:FindFirstChild("HumanoidRootPart") then
		return
	end
	estado = table.clone(e)
	Golfe.fase, Golfe.valor, inicio = "mira", 0, os.clock()
	for k, b in Config.biomas[estado.bioma].buracos do
		local r = Formulas.raioAlvo(estado, estado.bioma, k)
		aneis[k].Size = Vector3.new(0.14, r * 2, r * 2)
		aneis[k].CFrame = CFrame.new(Config.centro(estado.bioma) + b.pos + Vector3.new(0, 0.16, 0)) * DEITADO
		aneis[k].Transparency = 0.6
	end
end

function Golfe.travar()
	-- ignora o mesmo toque que abriu a mira
	if os.clock() - inicio < 0.2 then
		return
	end
	if Golfe.fase == "mira" then
		graus = Golfe.valor
		Golfe.fase, Golfe.valor, inicio = "forca", 0, os.clock()
		Golfe.som("trava")
	elseif Golfe.fase == "forca" then
		Golfe.fase, inicio = "voando", os.clock()
		Golfe.som("trava")
		enviar("tacada", { graus = graus, forca = Golfe.valor })
	end
end

function Golfe.cancelar()
	if Golfe.fase == "mira" or Golfe.fase == "forca" then
		Golfe.fase = "livre"
		esconder()
		devolverCamera()
	end
end

-- vai e volta entre 0 e 1
local function vaivem(tempo: number, duracao: number): number
	local t = (tempo / duracao) % 2
	return if t > 1 then 2 - t else t
end

local function mirando(dt: number)
	local i, vaga = estado.bioma, estado.vaga
	local tee = Config.tee(i, vaga)
	local corpo = eu.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not corpo or not raiz then
		Golfe.cancelar()
		return
	end
	local tempo = os.clock() - inicio
	if Golfe.fase == "mira" then
		Golfe.valor = (vaivem(tempo + Config.TEMPO_MIRA / 2, Config.TEMPO_MIRA) * 2 - 1) * Config.ANGULO
	else
		Golfe.valor = vaivem(tempo, Config.TEMPO_FORCA)
	end
	local g = if Golfe.fase == "mira" then Golfe.valor else graus
	local dir = Formulas.direcao(i, vaga, g)
	local alcance = Formulas.alcanceNoBioma(estado, i)
	-- o jogador fica ao lado da bola, de frente para o campo
	local lado = dir:Cross(Vector3.yAxis)
	local pe = tee - lado * 2.4 + dir * -1.4
	raiz.AssemblyLinearVelocity = Vector3.zero
	raiz.CFrame = CFrame.lookAt(Vector3.new(pe.X, raiz.Position.Y, pe.Z), Vector3.new(pe.X, raiz.Position.Y, pe.Z) + dir)
	-- linha de bolinhas até o alcance máximo
	for k, p in linha do
		p.CFrame = CFrame.new(tee + dir * alcance * k / #linha + Vector3.new(0, 0.5, 0))
		p.Size = Vector3.one * (0.7 + alcance * k / #linha * 0.012)
		p.Transparency = 0.15
	end
	local queda = Formulas.queda(estado, i, vaga, g, if Golfe.fase == "mira" then 1 else Golfe.valor)
	local r = 2 + (queda - tee).Magnitude * 0.018
	alvo.Size = Vector3.new(0.3, r * 2, r * 2)
	alvo.CFrame = CFrame.new(queda + Vector3.new(0, 0.4, 0)) * DEITADO
	alvo.Transparency = 0.1
	alvo.Color = if Formulas.acerto(estado, i, queda) then Color3.fromRGB(90, 255, 90) else Color3.fromRGB(255, 255, 255)
	-- câmera alta, atrás do jogador, enquadrando o campo
	local centro = Formulas.direcao(i, vaga, g * 0.35)
	local h = 9 + alcance * 0.2
	camera(CFrame.lookAt(tee - centro * (15 + alcance * 0.1) + Vector3.new(0, h, 0), tee + centro * alcance * 0.55), dt)
end

local function festa(pos: Vector3, cor: Color3, tam: number)
	for k = 1, 26 do
		local t = tam * (0.2 + math.random() * 0.25)
		local p = peca(Vector3.one * t, CFrame.new(pos), if k % 3 == 0 then Color3.new(1, 1, 1) else cor, Enum.PartType.Ball, 0)
		local a = math.random() * math.pi * 2
		TweenService:Create(p, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = pos + Vector3.new(math.cos(a), 1 + math.random() * 1.6, math.sin(a)) * tam * 3.4, Transparency = 1 }):Play()
		Debris:AddItem(p, 1)
	end
	local anel = peca(Vector3.new(0.4, 1, 1), CFrame.new(pos + Vector3.new(0, 0.5, 0)) * DEITADO, cor, Enum.PartType.Cylinder, 0.3)
	TweenService:Create(anel, TweenInfo.new(0.7), { Size = Vector3.new(0.4, tam * 7, tam * 7), Transparency = 1 }):Play()
	Debris:AddItem(anel, 0.8)
end
Golfe.festa = festa

local function esconderBola(dono: number, sumir: boolean)
	local bolas = workspace:FindFirstChild("Bolas")
	for _, m in if bolas then bolas:GetChildren() else {} do
		if m:GetAttribute("Dono") == dono then
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = if sumir then 1 else 0
				end
			end
		end
	end
end

-- Voo da bola (de qualquer jogador do bioma)
function Golfe.voar(queda: Vector3, d: any)
	local minha = d.dono == eu.UserId
	if minha then
		esconder()
		Golfe.fase = "voando"
	end
	local info = Config.bolas[d.bola]
	local ate = queda
	if d.buraco > 0 then
		ate = Config.centro(d.bioma) + Config.biomas[d.bioma].buracos[d.buraco].pos
	end
	local balanco = 0.28 -- tempo do taco descer até a bola
	task.spawn(function()
		task.wait(balanco)
		Golfe.som("tacada")
		esconderBola(d.dono, true)
		local m = Modelos.bola(d.bola)
		local origem = d.inicio + Vector3.new(0, 0.9 + info.raio, 0)
		local dist = (queda - d.inicio).Magnitude
		local altura = 6 + dist * 0.24
		m:PivotTo(CFrame.new(origem))
		m.Parent = pasta
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, info.raio * 0.6, 0), Vector3.new(0, -info.raio * 0.6, 0)
		a0.Parent, a1.Parent = m.PrimaryPart, m.PrimaryPart
		local rastro = Instance.new("Trail")
		rastro.Attachment0, rastro.Attachment1, rastro.Lifetime, rastro.LightEmission = a0, a1, 0.7, 0.6
		rastro.Color = ColorSequence.new(info.detalhe)
		rastro.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		rastro.Parent = m.PrimaryPart
		local total = d.duracao - balanco
		local noAr = total * 0.8
		local dir = (queda - d.inicio).Unit
		local t = 0
		while t < total do
			local dt = RunService.RenderStepped:Wait()
			t += dt
			local pos: Vector3
			if t < noAr then
				local f = t / noAr
				pos = origem:Lerp(queda + Vector3.new(0, info.raio, 0), f) + Vector3.new(0, 4 * altura * f * (1 - f), 0)
			else -- quica e rola até parar ou cair no buraco
				local f = math.min(1, (t - noAr) / (total - noAr))
				local fim = if d.buraco > 0 then ate else queda + dir * math.min(8, dist * 0.04)
				pos = queda:Lerp(fim, f) + Vector3.new(0, info.raio + math.abs(math.sin(f * math.pi * 2)) * (1 - f) * altura * 0.12, 0)
			end
			m:PivotTo(CFrame.new(pos) * CFrame.lookAt(Vector3.zero, dir).Rotation * CFrame.Angles(-t * 14, 0, 0))
			if minha then
				camera(CFrame.lookAt(pos - dir * (15 + info.raio * 5 + dist * 0.03) + Vector3.new(0, 9 + info.raio * 2, 0), pos + dir * 8), dt)
			end
		end
		if d.buraco > 0 then
			local dourado = d.buraco == 3
			festa(ate + Vector3.new(0, 1, 0), if dourado then Color3.fromRGB(255, 205, 50) else Color3.fromRGB(100, 255, 110), 3 + dist * 0.02)
			TweenService:Create(m.PrimaryPart :: BasePart, TweenInfo.new(0.25), { Position = ate - Vector3.new(0, 3, 0) }):Play()
			m:Destroy()
		end
		if minha then
			Golfe.som(if d.buraco > 0 then "buraco" else "erro")
			if Golfe.aoTerminar then
				Golfe.aoTerminar(d)
			end
			task.wait(if d.buraco > 0 then 0.9 else 0.45)
		end
		m:Destroy()
		esconderBola(d.dono, false)
		if minha then
			Golfe.fase = "livre"
			devolverCamera()
		end
	end)
end

function Golfe.iniciar(funcaoEnviar: (string, any?) -> ())
	enviar = funcaoEnviar
	for k = 1, 16 do
		linha[k] = peca(Vector3.one, CFrame.new(), Color3.fromRGB(255, 255, 255), Enum.PartType.Ball, 1)
	end
	for k = 1, 3 do
		aneis[k] = peca(Vector3.one, CFrame.new(), if k == 3 then Color3.fromRGB(255, 200, 40) else Color3.fromRGB(110, 255, 120), Enum.PartType.Cylinder, 1)
	end
	alvo = peca(Vector3.one, CFrame.new(), Color3.new(1, 1, 1), Enum.PartType.Cylinder, 1)
	RunService.RenderStepped:Connect(function(dt)
		if Golfe.fase == "mira" or Golfe.fase == "forca" then
			mirando(dt)
		elseif Golfe.fase == "voando" and os.clock() - inicio > 6 then
			-- o servidor não respondeu: nunca deixa o jogador preso
			Golfe.fase = "livre"
			esconder()
			devolverCamera()
		end
	end)
	eu.CharacterAdded:Connect(function()
		Golfe.cancelar()
		devolverCamera()
	end)
end

return Golfe
