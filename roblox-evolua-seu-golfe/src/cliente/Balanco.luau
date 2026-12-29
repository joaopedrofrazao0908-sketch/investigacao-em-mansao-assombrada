-- BALANÇO: movimento dos braços na tacada e no treino, por cima da animação normal do avatar.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Balanco = {}

local corpos: { [Model]: any } = {}

local function acompanhar(corpo: Model)
	local c = { quando = -9, duracao = 1, juntas = {} :: { [string]: Motor6D } }
	corpos[corpo] = c
	local function guardar(d: Instance)
		if d:IsA("Motor6D") then
			c.juntas[d.Name] = d
		end
	end
	for _, d in corpo:GetDescendants() do
		guardar(d)
	end
	corpo.DescendantAdded:Connect(guardar)
	corpo:GetAttributeChangedSignal("TacadaN"):Connect(function()
		c.quando, c.duracao = os.clock(), 0.75
	end)
	corpo:GetAttributeChangedSignal("TreinoN"):Connect(function()
		c.quando, c.duracao = os.clock(), 0.32
	end)
end

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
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
			if not corpo.Parent then
				corpos[corpo] = nil
				continue
			end
			local t = (os.clock() - c.quando) / c.duracao
			if t >= 1 then
				continue
			end
			-- sobe para trás até 25%, desce forte até 45% e termina na frente
			local sobe, desce, volta = suave(t / 0.25), suave((t - 0.25) / 0.2), suave((t - 0.7) / 0.3)
			local giro = (sobe * 1 - desce * 1.9) * (1 - volta)
			local braco = (sobe * 2.3 - desce * 1.7) * (1 - volta)
			local j = c.juntas
			for nome, cf in {
				RightShoulder = CFrame.Angles(braco, 0, -0.25), LeftShoulder = CFrame.Angles(braco * 0.9, 0, 0.45),
				Waist = CFrame.Angles(0, -giro * 0.7, 0),
				["Right Shoulder"] = CFrame.Angles(0, 0, braco), ["Left Shoulder"] = CFrame.Angles(0, 0, -braco * 0.9),
			} do
				if j[nome] then
					j[nome].Transform = cf
				end
			end
		end
	end)
end

return Balanco
