-- BALANÇO: animação da tacada e dos halteres, por cima da animação normal do avatar.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Elementos = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Elementos"))
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Tacada = require(script.Parent:WaitForChild("Tacada"))
local Passos = require(script.Parent:WaitForChild("Passos"))
local Balanco = {}

local LEVANTADA = 0.8 -- segundos
local TOPO = 0.42 -- parte da levantada em que o halter chega ao ombro
Balanco.aoLevantar = nil :: any -- (posição do halter): avisa quando o MEU halter chega ao topo
local corpos: { [Model]: any } = {}

local function acompanhar(corpo: Model)
	local c = { tacada = -9, treino = -9, braco = { -9, -9 }, halteres = false, sujo = true, juntas = {} :: { [string]: any }, nasceu = os.clock(), musculo = 0, vez = 1, festa = -9, festaBola = 1, contou = { true, true }, peso = 0, volta = 0, de = 0, topo = 1, antes = os.clock() }
	corpos[corpo] = c
	local function guardar(d: Instance)
		-- bonecos antigos usam Motor6D; os novos, AnimationConstraint
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
			c.juntas[d.Name] = d
		end
		c.sujo = true -- chegou taco ou halter novo: conferir quem aparece
	end
	for _, d in corpo:GetDescendants() do
		guardar(d)
	end
	corpo.DescendantAdded:Connect(guardar)
	corpo:GetAttributeChangedSignal("TacadaN"):Connect(function()
		c.tacada, c.treino = os.clock(), -9
		c.de = if c.peso > 0.5 then c.volta else 0
		-- quanto mais força na barra, maior o movimento
		c.topo = if corpo == Players.LocalPlayer.Character then 0.55 + 0.45 * math.clamp(Golfe.valor, 0, 1) else 1
	end)
	corpo:GetAttributeChangedSignal("TreinoN"):Connect(function()
		if corpo ~= Players.LocalPlayer.Character then -- o meu já começou na hora do toque
			Balanco.levantar(corpo)
		end
	end)
end

-- liga a aura de comemoração por alguns segundos
function Balanco.festejar(corpo: Model?, bola: number)
	local c = corpo and corpos[corpo]
	if c then
		c.festa, c.festaBola = os.clock() + 6, bola
	end
end

-- errou o buraco: abaixa a cabeça
function Balanco.lamentar(corpo: Model?)
	local c = corpo and corpos[corpo]
	if c then
		Passos.entristecer(c)
	end
end

-- começa uma levantada, um braço de cada vez
function Balanco.levantar(corpo: Model?)
	local c = corpo and corpos[corpo]
	if c then
		local agora = os.clock()
		c.treino, c.tacada = agora, -9
		c.vez = 3 - c.vez
		c.braco[c.vez], c.contou[c.vez] = agora, false
	end
end

-- músculos: os braços engrossam com o nível e incham durante a levantada
local BRACOS = { { "RightUpperArm", "RightLowerArm", "Right Arm" }, { "LeftUpperArm", "LeftLowerArm", "Left Arm" } }
local function musculos(corpo: Model, c: any, subida: { number })
	if not c.bracos then
		if os.clock() - c.nasceu < 1.5 then
			return -- espera o avatar terminar de carregar
		end
		c.bracos = {}
		for k = 1, 2 do
			for _, nome in BRACOS[k] do
				local p = corpo:FindFirstChild(nome)
				if p and p:IsA("BasePart") then
					table.insert(c.bracos, { p = p, tam = p.Size, k = k, f = 1 })
				end
			end
		end
	end
	local nivel = (corpo:GetAttribute("Nivel") or 1) :: number
	local grossura = 1 + math.min(0.7, (nivel - 1) * 0.013)
	for _, b in c.bracos do
		local f = grossura + subida[b.k] * 0.16
		if math.abs(f - b.f) > 0.01 then
			b.f = f
			b.p.Size = Vector3.new(b.tam.X * f, b.tam.Y, b.tam.Z * f)
		end
	end
end

local function aparecer(m: Instance?, sim: boolean)
	for _, d in if m then m:GetDescendants() else {} do
		if d:IsA("BasePart") then
			d.Transparency = if sim then (d:GetAttribute("Transparencia") or 0) :: number else 1
		elseif d:IsA("ParticleEmitter") or d:IsA("Highlight") or d:IsA("PointLight") or d:IsA("Trail") then
			d.Enabled = sim
		end
	end
end

-- aura em volta do corpo no treino e ao acertar um buraco: chamas, luz e um anel no chão
local function auraCorpo(corpo: Model, c: any, h: any, n: number)
	if c.aura and c.auraInfo ~= h then
		c.aura:Destroy()
		c.aura = nil
	end
	local raiz = corpo:FindFirstChild("HumanoidRootPart")
	if not h or c.aura or not raiz then
		return
	end
	local anel = Instance.new("Part")
	anel.Name = "AuraTreino"
	anel.Shape = Enum.PartType.Cylinder
	anel.Material = Enum.Material.Neon
	anel.Color, anel.Transparency = h.aura, 0.55
	anel.Anchored, anel.CanCollide, anel.CanTouch, anel.CanQuery, anel.CastShadow = true, false, false, false, false
	local meio = Instance.new("Attachment")
	meio.CFrame = CFrame.Angles(0, 0, -math.pi / 2)
	meio.Parent = anel
	n = math.min(n, 15)
	Elementos.soltar(meio, h, 1.7 + n * 0.07, 0.7 + n * 0.03)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = h.aura, 10 + n, 1.2 + n * 0.1, false
	luz.Parent = meio
	anel.Parent = workspace
	c.aura, c.auraN, c.auraInfo = anel, math.min(n, 15), h
end

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local function girar(c: any, junta: string, cf: CFrame)
	if c.juntas[junta] then
		c.juntas[junta].Transform = cf
	end
end

-- pose de golfe: preparar, subir o taco com a barra de força, bater e terminar
local function golpear(corpo: Model, c: any, agora: number, mirando: boolean)
	local dt = math.min(0.1, agora - c.antes)
	c.antes = agora
	local taco = corpo:FindFirstChild("Taco") :: Model?
	local cabo = taco and taco.PrimaryPart
	local solda = cabo and cabo:FindFirstChild("Punho") :: any
	if solda and c.solda ~= solda then
		c.solda, c.normal = solda, solda.C0
	end
	local t = agora - c.tacada
	local esperando = mirando and (Golfe.fase ~= "voando" or c.tacada < Golfe.travou)
	local bracos, giro, tronco = c.volta, c.volta * 2, c.volta
	local alvo = 0
	if t < Tacada.TOTAL then
		bracos, giro, tronco = Tacada.golpe(t, c.de, c.topo)
		alvo = if t < Tacada.TOTAL - 0.3 then 1 else 0
	elseif esperando then
		alvo = 1
		if Golfe.fase == "mira" then -- mexe o taco de leve, preparando
			c.volta = 0
			bracos, tronco = math.sin(agora * 3) * 0.05, 0
			giro = math.sin(agora * 3) * 0.16
		else -- a força da barra levanta o taco
			c.volta += (Golfe.valor * Tacada.TOPO - c.volta) * math.min(1, dt * 16)
			bracos, giro, tronco = c.volta, c.volta * 2, c.volta
		end
	end
	c.peso = math.clamp(c.peso + (if alvo > c.peso then dt * 7 else -dt * 3.5), 0, 1)
	c.peso = if alvo == 1 and c.peso > 0.98 then 1 else c.peso
	if c.peso > 0 then
		c.volta = bracos
		Tacada.pose(c.juntas, c.solda, c.normal, (corpo:GetAttribute("Taco") or 1) :: number, bracos, giro, tronco, suave(c.peso))
	elseif c.solda and c.solda.C0 ~= c.normal then
		c.solda.C0 = c.normal
	end
end

local function animar(corpo: Model, c: any, dt: number)
	local agora = os.clock()
	local mirando = Golfe.fase ~= "livre" and Players.LocalPlayer.Character == corpo
	local pe = corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	local bioma = math.floor((if pe then pe.Position.X else 0) / 900 + 0.5) + 1
	local naArea = pe ~= nil and Config.biomas[bioma] ~= nil and (corpo:GetAttribute("TreinoLivre") or Config.naAcademia(bioma, pe.Position, 2))
	local halteres = agora - c.treino < 1 and not mirando and naArea -- saiu da área, solta o halter
	if c.sujo or halteres ~= c.halteres then
		c.sujo, c.halteres = false, halteres
		aparecer(corpo:FindFirstChild("Taco"), not halteres)
		aparecer(corpo:FindFirstChild("HalterDireita"), halteres)
		aparecer(corpo:FindFirstChild("HalterEsquerda"), halteres)
	end
	if agora < c.festa then -- acertou o buraco: aura da bola em volta do corpo
		auraCorpo(corpo, c, Config.bolas[c.festaBola], c.festaBola + 6)
	else
		local n = (corpo:GetAttribute("Halter") or 1) :: number
		auraCorpo(corpo, c, if halteres then Config.halteres[n] else nil, n)
	end
	local raiz = corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if c.aura and raiz then
		-- o anel acompanha os pés e pulsa
		local tam = 5 + c.auraN * 0.18 + math.sin(agora * 7) * 0.5
		c.aura.Size = Vector3.new(0.15, tam, tam)
		c.aura.CFrame = CFrame.new(raiz.Position - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	end
	local subida = { 0, 0 }
	if halteres then
		for k = 1, 2 do
			local t = math.clamp((agora - c.braco[k]) / LEVANTADA, 0, 1)
			subida[k] = suave(t / TOPO) * (1 - suave((t - 0.55) / 0.45)) -- sobe, segura no alto e desce
			if t >= TOPO and not c.contou[k] then
				c.contou[k] = true
				local halter = corpo:FindFirstChild(if k == 1 then "HalterDireita" else "HalterEsquerda") :: Model?
				if halter and halter.PrimaryPart then
					-- estouro de aura no alto da levantada
					for _, d in halter:GetDescendants() do
						if d:IsA("ParticleEmitter") then
							d:Emit(6)
						end
					end
					if corpo == Players.LocalPlayer.Character and Balanco.aoLevantar then
						Balanco.aoLevantar(halter.PrimaryPart.Position)
					end
				end
			end
		end
	end
	musculos(corpo, c, subida)
	if halteres then
		c.peso = 0
		local d, e = subida[1], subida[2]
		-- o cotovelo dobra e o halter vai da coxa até o ombro
		girar(c, "RightElbow", CFrame.Angles(0.15 + d * 2.25, 0, 0))
		girar(c, "LeftElbow", CFrame.Angles(0.15 + e * 2.25, 0, 0))
		girar(c, "RightShoulder", CFrame.Angles(d * 0.55 - e * 0.12, 0, 0.2))
		girar(c, "LeftShoulder", CFrame.Angles(e * 0.55 - d * 0.12, 0, -0.2))
		girar(c, "RightWrist", CFrame.Angles(d * 0.3, 0, 0))
		girar(c, "LeftWrist", CFrame.Angles(e * 0.3, 0, 0))
		-- o corpo joga o peso para trás e a cabeça olha para o halter
		girar(c, "Waist", CFrame.Angles(math.max(d, e) * 0.13, (e - d) * 0.22, 0))
		girar(c, "Neck", CFrame.Angles(-math.max(d, e) * 0.1, (e - d) * 0.35, 0))
		-- bonecos R6 não têm cotovelo: o braço inteiro sobe
		girar(c, "Right Shoulder", CFrame.Angles(0, 0, d * 2.1))
		girar(c, "Left Shoulder", CFrame.Angles(0, 0, -e * 2.1))
		return
	end
	golpear(corpo, c, agora, mirando)
	if c.peso < 1 then
		Passos.animar(corpo, c, agora, dt, 1 - c.peso)
	end
end

function Balanco.iniciar()
	local function jogador(j: Player)
		j.CharacterAdded:Connect(acompanhar)
		if j.Character then
			acompanhar(j.Character)
		end
	end
	Players.PlayerAdded:Connect(jogador)
	for _, j in Players:GetPlayers() do
		jogador(j)
	end
	RunService.PreSimulation:Connect(function(dt)
		for corpo, c in corpos do
			if corpo.Parent then
				animar(corpo, c, dt)
			else
				if c.aura then
					c.aura:Destroy()
				end
				corpos[corpo] = nil
			end
		end
	end)
end

return Balanco
