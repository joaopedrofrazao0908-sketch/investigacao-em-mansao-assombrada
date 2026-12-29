-- BALANÇO: animação da tacada e dos halteres, por cima da animação normal do avatar.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Balanco = {}

local TACADA, LEVANTADA = 0.75, 0.6 -- segundos
local corpos: { [Model]: any } = {}

local function acompanhar(corpo: Model)
	local c = { tacada = -9, treino = -9, braco = { -9, -9 }, halteres = false, sujo = true, juntas = {} :: { [string]: Motor6D } }
	corpos[corpo] = c
	local function guardar(d: Instance)
		if d:IsA("Motor6D") then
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
	end)
	corpo:GetAttributeChangedSignal("TreinoN"):Connect(function()
		c.treino = os.clock()
		-- um braço de cada vez
		c.braco[(corpo:GetAttribute("TreinoN") :: number) % 2 + 1] = c.treino
	end)
end

local function aparecer(m: Instance?, sim: boolean)
	for _, d in if m then m:GetDescendants() else {} do
		if d:IsA("BasePart") then
			d.Transparency = if sim then 0 else 1
		elseif d:IsA("ParticleEmitter") or d:IsA("Highlight") then
			d.Enabled = sim
		end
	end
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

local function animar(corpo: Model, c: any)
	local agora = os.clock()
	local mirando = Golfe.fase ~= "livre" and Players.LocalPlayer.Character == corpo
	local halteres = agora - c.treino < 1 and not mirando
	if c.sujo or halteres ~= c.halteres then
		c.sujo, c.halteres = false, halteres
		aparecer(corpo:FindFirstChild("Taco"), not halteres)
		aparecer(corpo:FindFirstChild("HalterDireita"), halteres)
		aparecer(corpo:FindFirstChild("HalterEsquerda"), halteres)
	end
	if halteres then
		local subida = {}
		for k = 1, 2 do
			local t = math.clamp((agora - c.braco[k]) / LEVANTADA, 0, 1)
			subida[k] = suave(t / 0.4) * (1 - suave((t - 0.5) / 0.5)) -- sobe rápido, segura e desce
		end
		-- cotovelo dobra e o halter sobe até o ombro
		girar(c, "RightElbow", CFrame.Angles(0.25 + subida[1] * 2.05, 0, 0))
		girar(c, "LeftElbow", CFrame.Angles(0.25 + subida[2] * 2.05, 0, 0))
		girar(c, "RightShoulder", CFrame.Angles(subida[1] * 0.35, 0, 0.16))
		girar(c, "LeftShoulder", CFrame.Angles(subida[2] * 0.35, 0, -0.16))
		-- o corpo balança com o esforço
		girar(c, "Waist", CFrame.Angles((subida[1] + subida[2]) * 0.07, (subida[2] - subida[1]) * 0.14, 0))
		girar(c, "Right Shoulder", CFrame.Angles(0, 0, subida[1] * 1.9))
		girar(c, "Left Shoulder", CFrame.Angles(0, 0, -subida[2] * 1.9))
		return
	end
	local t = (agora - c.tacada) / TACADA
	if t < 1 then
		-- sobe até 25%, desce forte até 45% e termina na frente
		local sobe, desce, volta = suave(t / 0.25), suave((t - 0.25) / 0.2), suave((t - 0.7) / 0.3)
		local giro = (sobe - desce * 1.9) * (1 - volta)
		local braco = (sobe * 2.3 - desce * 1.7) * (1 - volta)
		girar(c, "RightShoulder", CFrame.Angles(braco, 0, -0.25))
		girar(c, "LeftShoulder", CFrame.Angles(braco * 0.9, 0, 0.45))
		girar(c, "Waist", CFrame.Angles(0, -giro * 0.7, 0))
		girar(c, "Right Shoulder", CFrame.Angles(0, 0, braco))
		girar(c, "Left Shoulder", CFrame.Angles(0, 0, -braco * 0.9))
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
	RunService.PreSimulation:Connect(function()
		for corpo, c in corpos do
			if corpo.Parent then
				animar(corpo, c)
			else
				corpos[corpo] = nil
			end
		end
	end)
end

return Balanco
