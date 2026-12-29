-- TREINO: os exercícios com halteres. Cada levantada dura 1 segundo; a cada 5 o boneco troca de exercício,
-- e 30 levantadas fecham o circuito (o servidor dá o bônus e o boneco faz a pose de campeão).
local Compartilhado = game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Passos = require(script.Parent:WaitForChild("Passos"))
local Treino = {}
local A = CFrame.Angles
local seno, rad = math.sin, math.rad
local LADOS = { { "Right", 1 }, { "Left", -1 } }

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
-- puxa com força, segura um instante no alto e desce controlando o peso
local function puxada(t: number): number
	return suave(t / 0.4) * (1 - suave((t - 0.52) / 0.46))
end

type Pose = { [string]: CFrame }
-- braço aberto para o lado: "abre" é o ângulo a partir do corpo; "torce" vira o antebraço para cima
local function braco(p: Pose, n: string, l: number, abre: number, torce: number, cotovelo: number, frente: number)
	p[n .. "Shoulder"] = A(rad(frente), 0, 0) * A(0, 0, l * rad(abre)) * A(0, -l * rad(torce), 0)
	p[n .. "Elbow"] = A(rad(cotovelo), 0, 0)
	p[n .. "Wrist"] = CFrame.new()
end
-- dobra as pernas sem tirar os pés do chão; "deita" inclina o tronco para a frente
local function pernas(p: Pose, dobra: number, deita: number, lado: number?)
	local quadril = deita * 0.55
	p.Root = CFrame.new(0, -Passos.PERNA * (1 - math.cos(dobra)), 0) * A(-quadril, 0, lado or 0)
	for _, l in LADOS do
		p[l[1] .. "Hip"] = A(dobra + quadril, 0, l[2] * 0.09 - (lado or 0))
		p[l[1] .. "Knee"] = A(-2 * dobra, 0, 0)
		p[l[1] .. "Ankle"] = A(dobra, 0, -l[2] * 0.09)
	end
	p.Waist = A(-deita * 0.45, 0, 0)
	p.Neck = A(deita * 0.6, 0, 0) -- continua olhando para a frente
end

-- cada exercício recebe k (0 = começo, 1 = força máxima) e o número da levantada, e devolve a pose
Treino.lista = {
	{ nome = "ROSCA", conta = 0.42, pose = function(p: Pose, k: number, _n: number)
		pernas(p, 0.1 + k * 0.04, -k * 0.13)
		for _, l in LADOS do
			braco(p, l[1], l[2], 13 + k * 4, 0, 14 + k * 108, k * 26 - 4)
			p[l[1] .. "Wrist"] = A(k * 0.3, 0, 0)
		end
		p.Neck = A(-k * 0.12, 0, 0)
	end },
	{ nome = "AGACHAMENTO", conta = 0.9, pose = function(p: Pose, k: number, _n: number)
		pernas(p, 0.08 + k * 0.9, 0.06 + k * 0.6)
		for _, l in LADOS do -- os pesos ficam pendurados, sempre na vertical
			braco(p, l[1], l[2], 12, 0, 8, 3 + k * 38)
		end
	end },
	{ nome = "DESENVOLVIMENTO", conta = 0.42, pose = function(p: Pose, k: number, _n: number)
		local impulso = seno(math.clamp(k, 0, 1) * math.pi) -- os joelhos dão um empurrãozinho
		pernas(p, 0.08 + impulso * 0.2, -0.05 - k * 0.05)
		for _, l in LADOS do
			local abre = 72 + k * 92
			braco(p, l[1], l[2], abre, 90, 180 - abre - (1 - k) * 4, 6)
		end
		p.Neck = A(k * 0.26, 0, 0)
	end },
	{ nome = "ROSCA ALTERNADA", conta = 0.42, pose = function(p: Pose, k: number, n: number)
		local vez = if n % 2 == 0 then 1 else -1
		pernas(p, 0.09, -k * 0.08, vez * k * 0.05)
		for _, l in LADOS do
			local q = if l[2] == vez then k else 0
			braco(p, l[1], l[2], 13 + q * 4, 0, 12 + q * 110, q * 34 - k * (if q == 0 then 9 else 0))
			p[l[1] .. "Wrist"] = A(q * 0.3, 0, 0)
		end
		p.Waist = A(k * 0.06, vez * k * -0.24, 0)
		p.Neck = A(-k * 0.2, vez * k * -0.32, 0)
	end },
	{ nome = "ELEVAÇÃO LATERAL", conta = 0.42, pose = function(p: Pose, k: number, _n: number)
		pernas(p, 0.12 + k * 0.03, 0.09 - k * 0.12)
		for _, l in LADOS do
			braco(p, l[1], l[2], 8 + k * 84, 0, 12, 6)
		end
	end },
	{ nome = "REMADA", conta = 0.42, pose = function(p: Pose, k: number, _n: number)
		pernas(p, 0.42, 1.02 - k * 0.1)
		for _, l in LADOS do -- pendurado e, na puxada, o cotovelo passa das costas
			braco(p, l[1], l[2], 8 + k * 10, 0, 6 + k * 92, 56 - k * 88)
		end
	end },
} :: { any }
Treino.SERIE = Config.SERIE

function Treino.qual(rep: number): (any, number)
	local serie = (rep - 1) // Treino.SERIE
	return Treino.lista[serie % #Treino.lista + 1], (rep - 1) % Treino.SERIE + 1
end

local PARADA = { "Root", "Waist", "Neck", "RightShoulder", "RightElbow", "RightWrist", "LeftShoulder", "LeftElbow", "LeftWrist", "RightHip", "RightKnee", "RightAnkle", "LeftHip", "LeftKnee", "LeftAnkle" }
Treino.JUNTAS = PARADA

-- pose de campeão: os dois braços dobrados, mostrando os músculos, com o corpo crescendo
function Treino.campeao(p: Pose, s: number, agora: number)
	local junta = suave(s / 0.45) -- primeiro se encolhe, depois abre com tudo
	local abre = suave((s - 0.5) / 0.28)
	pernas(p, 0.1 + junta * (1 - abre) * 0.6, junta * (1 - abre) * 0.75 - abre * 0.14)
	for _, l in LADOS do
		braco(p, l[1], l[2], 16 + abre * 80 + junta * (1 - abre) * 14, abre * 90, 40 * junta + abre * (58 + seno(agora * 9) * 7), (1 - abre) * junta * 40)
	end
	p.Neck = A(junta * (1 - abre) * -0.4 + abre * 0.24, abre * seno(agora * 2.4) * 0.4, 0)
end

-- aplica a pose no corpo. c.pose guarda a pose anterior: a troca de exercício fica macia
function Treino.aplicar(c: any, agora: number, dt: number, peso: number)
	c.somas = c.somas or {}
	c.pose = c.pose or {}
	local p: Pose = {}
	local k, cansaco = 0, 0
	local campeao = agora < (c.campeao or -9)
	if campeao then
		Treino.campeao(p, 2.6 - (c.campeao - agora), agora)
	else
		local ex, vez = Treino.qual(c.rep or 1)
		local t = math.clamp(agora - c.treino, 0, 1)
		k = puxada(t)
		cansaco = vez / Treino.SERIE
		ex.pose(p, k, c.rep or 1)
		-- respira parado e treme um pouco no esforço, mais no fim da série
		local treme = seno(agora * 43) * 0.012 * k * (0.4 + cansaco)
		p.RightElbow *= A(treme * 1.6, 0, 0)
		p.LeftElbow *= A(-treme * 1.6, 0, 0)
		p.Waist *= A(seno(agora * 2.6) * 0.02 * (1 - k) + treme * 0.5, 0, 0)
	end
	-- a pose só é suavizada na troca de exercício; no resto o movimento é exato
	local qual = if campeao then "campeao" else Treino.qual(c.rep or 1).nome
	if c.exercicio ~= qual then
		c.exercicio, c.trocou = qual, agora
	end
	local ritmo = if agora - c.trocou < 0.45 then math.min(1, dt * 15) else 1
	for _, nome in PARADA do
		if c.juntas[nome] then
			local alvo = p[nome] or CFrame.new()
			c.pose[nome] = if c.pose[nome] then c.pose[nome]:Lerp(alvo, ritmo) else alvo
		end
	end
	-- a altura do quadril sai do joelho de verdade, para o pé nunca sair do chão no meio do movimento
	if c.pose.Root and c.pose.RightKnee then
		local v = c.pose.RightKnee.LookVector
		local dobra = math.atan2(-v.Y, -v.Z) / 2
		c.pose.Root = c.pose.Root.Rotation + Vector3.new(0, -Passos.PERNA * (1 - math.cos(dobra)), 0)
	end
	for _, nome in PARADA do
		if c.pose[nome] then
			Passos.mexer(c, nome, CFrame.new(), c.pose[nome], peso)
		end
	end
	-- bonecos R6 não têm cotovelo nem joelho: o braço inteiro acompanha
	for _, l in LADOS do
		if c.juntas[l[1] .. " Shoulder"] then
			Passos.mexer(c, l[1] .. " Shoulder", CFrame.new(), p[l[1] .. "Shoulder"] * A(k * 0.7, 0, 0), peso)
		end
	end
	return k
end

---------------------------------------------------------------- plaquinha em cima da cabeça e suor
function Treino.placa(corpo: Model, c: any)
	local cabeca = corpo:FindFirstChild("Head")
	if not cabeca then
		return
	end
	if not c.placa or c.placa.Parent ~= cabeca then
		local g = Instance.new("BillboardGui")
		g.Name = "Serie"
		g.Size = UDim2.fromScale(7, 1.7)
		g.StudsOffsetWorldSpace = Vector3.new(0, 3.1, 0)
		g.LightInfluence, g.MaxDistance = 0, 70
		for q = 1, 2 do
			local t = Instance.new("TextLabel")
			t.Name = "Linha" .. q
			t.Position, t.Size, t.BackgroundTransparency = UDim2.fromScale(0, (q - 1) * 0.52), UDim2.fromScale(1, 0.5), 1
			t.TextScaled, t.TextColor3 = true, if q == 1 then Color3.new(1, 1, 1) else Color3.fromRGB(255, 200, 90)
			t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
			Instance.new("UIStroke", t).Thickness = 2
			t.Parent = g
		end
		g.Parent = cabeca
		c.placa = g
	end
	local ex, vez = Treino.qual(c.rep or 1);
	(c.placa:FindFirstChild("Linha1") :: TextLabel).Text = ex.nome;
	(c.placa:FindFirstChild("Linha2") :: TextLabel).Text = string.rep("●", vez) .. string.rep("○", Treino.SERIE - vez)
end
function Treino.suar(corpo: Model, c: any, quantas: number)
	local cabeca = corpo:FindFirstChild("Head")
	if not cabeca then
		return
	end
	if not c.suor or c.suor.Parent ~= cabeca then
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Enabled, e.Rate = "Suor", false, 0
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(190, 225, 245))
		e.Size, e.Transparency = NumberSequence.new(0.16, 0.05), NumberSequence.new(0.25, 0.9)
		e.Lifetime, e.Speed = NumberRange.new(0.35, 0.6), NumberRange.new(3, 6)
		e.SpreadAngle, e.Acceleration = Vector2.new(70, 70), Vector3.new(0, -22, 0)
		e.LightEmission, e.LightInfluence = 0.1, 0.7
		e.Parent = cabeca
		c.suor = e
	end
	c.suor:Emit(quantas)
end

return Treino
