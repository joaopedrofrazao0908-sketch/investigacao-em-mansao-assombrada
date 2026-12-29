-- BALANÇO: animação da tacada e dos halteres, por cima da animação normal do avatar.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Elementos = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Elementos"))
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Tacada = require(script.Parent:WaitForChild("Tacada"))
local Passos = require(script.Parent:WaitForChild("Passos"))
local Treino = require(script.Parent:WaitForChild("Treino"))
local Magia = require(script.Parent:WaitForChild("Magia"))
local Balanco = {}

local SOLTA = 1.3 -- segundos sem treinar até guardar os halteres
Balanco.aoLevantar = nil :: any -- (posição do halter): avisa quando o MEU halter chega ao topo
local corpos: { [Model]: any } = {}

local function acompanhar(corpo: Model)
	local c = { tacada = -9, treino = -9, rep = 0, contou = true, campeao = -9, halteres = false, sujo = true, juntas = {} :: { [string]: any }, nasceu = os.clock(), musculo = 0, festa = -9, festaBola = 1, peso = 0, volta = 0, de = 0, topo = 1, antes = os.clock() }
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

-- começa uma levantada. O servidor conta todas (TreinoN), e esse número diz qual é o exercício
function Balanco.levantar(corpo: Model?)
	local c = corpo and corpos[corpo]
	if c and corpo then
		local feitas = (corpo:GetAttribute("TreinoN") or 0) :: number
		c.rep = if corpo == Players.LocalPlayer.Character then feitas + 1 else feitas
		c.treino, c.tacada, c.contou = os.clock(), -9, false
		if corpo == Players.LocalPlayer.Character then
			Treino.placa(corpo, c)
		end
	end
end
-- fechou o circuito: pose de campeão
function Balanco.campeao(corpo: Model?)
	local c = corpo and corpos[corpo]
	if c then
		c.campeao = os.clock() + 2.6
	end
end

-- músculos: os braços engrossam com o nível e incham durante a levantada
local BRACOS = { { "RightUpperArm", "RightLowerArm", "Right Arm" }, { "LeftUpperArm", "LeftLowerArm", "Left Arm" } }
local function musculos(corpo: Model, c: any, subida: number)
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
		local f = grossura + subida * 0.16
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
	anel.Transparency, anel.Size = 1, Vector3.one
	anel.Anchored, anel.CanCollide, anel.CanTouch, anel.CanQuery, anel.CastShadow = true, false, false, false, false
	-- duas argolas finas de luz no chão, uma dentro da outra
	c.argolas = { Magia.aro(anel, h.aura), Magia.aro(anel, (h.detalhe or h.aura):Lerp(Color3.new(1, 1, 1), 0.3)) }
	local meio = Instance.new("Attachment")
	meio.Parent = anel
	n = math.min(n, 15)
	Elementos.soltar(meio, h, 1.4 + n * 0.05, 0.55 + n * 0.02)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness, luz.Shadows = h.aura, 9 + n * 0.6, 0.5 + n * 0.03, false
	luz.Parent = meio
	anel.Parent = workspace
	c.aura, c.auraN, c.auraInfo = anel, math.min(n, 15), h
end

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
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
	local halteres = (agora - c.treino < SOLTA or agora < c.campeao) and not mirando and naArea -- saiu da área, solta o halter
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
		-- as argolas acompanham os pés, giram e respiram
		local r = 2.5 + c.auraN * 0.05
		c.argolas[1](r + math.sin(agora * 3) * 0.15, 0.16, 0.35)
		c.argolas[2](r * 0.72 - math.sin(agora * 3) * 0.12, 0.1, 0.5)
		c.aura.CFrame = CFrame.new(raiz.Position - Vector3.new(0, 2.7, 0)) * CFrame.Angles(0, agora * 0.8, 0)
	end
	local campeao = agora < c.campeao
	if halteres then
		c.peso = 0
		local passou = agora - c.treino
		-- nos últimos instantes os braços voltam sozinhos para a animação normal
		local forca = Treino.aplicar(c, agora, dt, if campeao then 1 else 1 - suave((passou - 1.08) / (SOLTA - 1.08)))
		musculos(corpo, c, if campeao then 1.4 else forca)
		if not c.contou and passou >= Treino.qual(c.rep).conta then
			c.contou = true
			local halter = corpo:FindFirstChild(if c.rep % 2 == 0 then "HalterDireita" else "HalterEsquerda") :: Model?
			if halter and halter.PrimaryPart then
				for _, d in halter:GetDescendants() do -- a aura responde à força
					if d:IsA("ParticleEmitter") then
						d:Emit(3)
					end
				end
				Treino.suar(corpo, c, 2 + (c.rep - 1) % Config.SERIE)
				if corpo == Players.LocalPlayer.Character and Balanco.aoLevantar then
					Balanco.aoLevantar(halter.PrimaryPart.Position)
				end
			end
		end
		return
	end
	c.pose = nil
	if c.placa then
		c.placa:Destroy()
		c.placa = nil
	end
	musculos(corpo, c, 0)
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
