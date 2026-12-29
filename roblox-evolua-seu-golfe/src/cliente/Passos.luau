-- PASSOS: dá vida ao corpo por cima da animação normal do avatar. Ele se inclina ao correr e nas curvas,
-- olha para onde a câmera olha, dobra os joelhos ao cair, respira, leva o taco no ombro, comemora e lamenta.
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Passos = {}
Passos.PERNA = 1.78 -- do quadril ao tornozelo, para os pés não saírem do chão ao dobrar os joelhos
local A = CFrame.Angles

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
-- sobe, fica e desce, entre 0 e 1
local function pulso(t: number, dura: number, ponta: number): number
	return suave(t / ponta) * (1 - suave((t - dura + ponta) / ponta))
end

-- a animação do avatar escreve a junta a cada quadro; se ela não escreveu, parte do último valor dela (senão o giro se acumula)
local function mexer(c: any, nome: string, cf: CFrame, alvo: CFrame?, peso: number?)
	local j = c.juntas[nome]
	if not j then
		return
	end
	local s = c.somas[nome]
	if not s then
		local eixo = CFrame.new()
		if j:IsA("Motor6D") then
			eixo = j.C1.Rotation
		elseif j.Attachment1 then
			eixo = j.Attachment1.CFrame.Rotation
		end
		s = { eixo = eixo, volta = eixo:Inverse() }
		c.somas[nome] = s
	end
	local agora = j.Transform
	if s.fim and agora == s.fim then
		agora = s.base
	end
	s.base = agora
	if alvo then
		agora = agora:Lerp(s.volta * alvo * s.eixo, peso or 1)
	end
	j.Transform = agora * s.volta * cf * s.eixo
	s.fim = j.Transform
end
Passos.mexer = mexer

local FUMACA = "rbxasset://textures/particles/smoke_main.dds"
local function criarPoeira(raiz: BasePart, altura: number): ParticleEmitter
	local ponto = Instance.new("Attachment")
	ponto.Name = "Pes"
	ponto.Position = Vector3.new(0, -altura, 0.3)
	ponto.Parent = raiz
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Enabled, e.Rate = FUMACA, false, 0
	e.Lifetime = NumberRange.new(0.35, 0.7)
	e.Speed = NumberRange.new(0.8, 2.6)
	e.SpreadAngle = Vector2.new(75, 75)
	e.Size = NumberSequence.new(0.35, 1.5)
	e.Transparency = NumberSequence.new(0.72, 1)
	e.Drag, e.Acceleration = 3, Vector3.new(0, 1.2, 0)
	e.RotSpeed = NumberRange.new(-60, 60)
	e.Rotation = NumberRange.new(0, 360)
	e.Parent = ponto
	return e
end

local function novo(corpo: Model): any
	local raiz = corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = corpo:FindFirstChildOfClass("Humanoid")
	if not raiz or not hum then
		return nil
	end
	return { raiz = raiz, hum = hum, frente = 0, lado = 0, vx = 0, vz = 0, rumo = nil, olhoX = 0, olhoY = 0, mola = 0, molaV = 0, queda = 0, noAr = false, andou = 0, parado = 0, pose = 0, gesto = 0, gestoEm = -9, proximo = os.clock() + 6 }
end

function Passos.entristecer(c: any)
	c.triste = os.clock()
end

-- c: dados do corpo guardados em Balanco; livre: quanto do corpo está solto (0 = dando a tacada)
function Passos.animar(corpo: Model, c: any, agora: number, dt: number, livre: number)
	c.somas = c.somas or {}
	local e = c.passos
	if not e or not e.raiz.Parent then
		e = novo(corpo)
		c.passos = e
		if not e then
			return
		end
	end
	local raiz, hum = e.raiz, e.hum
	local meu = Players.LocalPlayer ~= nil and corpo == Players.LocalPlayer.Character
	local camera = workspace.CurrentCamera
	if not meu and camera and (raiz.Position - camera.CFrame.Position).Magnitude > Qualidade.atual().corpos then
		return
	end
	local cf = raiz.CFrame
	local vel = raiz.AssemblyLinearVelocity
	local rel = cf:VectorToObjectSpace(vel)
	local veloc = math.sqrt(rel.X * rel.X + rel.Z * rel.Z)
	local corre = math.clamp(veloc / Config.VELOCIDADE, 0, 1.5)
	local k = math.min(1, dt * 9)
	-- inclina para a frente ao correr, mais ainda na arrancada, e para trás ao frear
	local arranca = math.clamp((rel.Z - e.vz) / math.max(dt, 0.004) * 0.0022, -0.2, 0.2)
	e.vx += (rel.X - e.vx) * k
	e.vz += (rel.Z - e.vz) * k
	e.frente += (math.clamp(rel.Z * 0.0065, -0.2, 0.1) + arranca - e.frente) * k
	-- nas curvas o corpo deita para o lado de dentro
	local rumo = math.atan2(-cf.LookVector.X, -cf.LookVector.Z)
	local virou = if e.rumo then (rumo - e.rumo + math.pi) % (2 * math.pi) - math.pi else 0
	e.rumo = rumo
	e.lado += (math.clamp(virou / math.max(dt, 0.004) * 0.05 * corre, -0.24, 0.24) - math.clamp(rel.X * 0.006, -0.1, 0.1) - e.lado) * math.min(1, dt * 7)

	-- queda: os joelhos dobram como uma mola
	local ar = hum.FloorMaterial == Enum.Material.Air
	if ar then
		e.queda = math.min(e.queda, vel.Y)
	elseif e.noAr then
		local forca = math.clamp((-e.queda - 12) / 60, 0, 1)
		e.molaV += forca * 9
		e.queda = 0
		if forca > 0.1 then
			Passos.poeira(e, corpo, 4 + math.floor(forca * 8))
		end
	end
	e.noAr = ar
	e.molaV += (-e.mola * 170 - e.molaV * 17) * math.min(dt, 0.033)
	e.mola = math.clamp(e.mola + e.molaV * math.min(dt, 0.033), -0.1, 0.75)

	-- poeirinha a cada passada
	if not ar and veloc > 9 then
		e.andou += veloc * dt
		if e.andou > 5.5 then
			e.andou = 0
			Passos.poeira(e, corpo, 1)
		end
	end

	-- a cabeça (e um pouco do peito) olha para onde a câmera olha
	local ox, oy = 0, 0
	if meu and camera and livre > 0.5 then
		local d = cf:VectorToObjectSpace(camera.CFrame.LookVector)
		local yaw = math.atan2(-d.X, -d.Z)
		if math.abs(yaw) < 2.1 then
			ox, oy = math.clamp(yaw, -1.05, 1.05), math.clamp(math.asin(math.clamp(d.Y, -1, 1)), -0.35, 0.45)
		end
	end
	e.olhoX += (ox - e.olhoX) * math.min(1, dt * 6)
	e.olhoY += (oy - e.olhoY) * math.min(1, dt * 6)

	-- parado: respira e, de vez em quando, olha em volta, troca o peso de perna ou alonga o ombro
	local quieto = if veloc < 1 and not ar then 1 else 0
	e.parado += (quieto - e.parado) * math.min(1, dt * 5)
	if quieto == 0 then
		e.proximo = agora + 6
	elseif agora > e.proximo then
		e.gesto = e.gesto % 3 + 1
		e.gestoEm, e.proximo = agora, agora + 9
	end
	local g = pulso(agora - e.gestoEm, 2.6, 0.5) * e.parado
	local ar1 = math.sin(agora * 1.9) * e.parado
	local cabecaY, cabecaX, cintura, quadril, ombro = 0, 0, 0, 0, 0
	if e.gesto == 1 then
		cabecaY = math.sin((agora - e.gestoEm) * 2.4) * 0.7 * g
		cintura = cabecaY * 0.3
	elseif e.gesto == 2 then
		quadril = 0.07 * g
	else
		ombro = math.sin((agora - e.gestoEm) * 4.8) * 0.3 * g
		cabecaX = 0.12 * g
	end

	-- comemoração (acertou) e lamento (errou)
	local festa = if veloc < 3 and not ar then pulso(agora - (c.festa - 6) - 0.2, 4.6, 0.35) * livre else 0
	local triste = pulso(agora - (c.triste or -9), 1.9, 0.35) * livre * (1 - festa)
	local bate = math.abs(math.sin(agora * 6.2))
	local salto = festa * bate * 0.85
	local dobra = math.max(0, e.mola) + festa * (1 - bate) ^ 2 * 0.42 + triste * 0.12

	local R = livre
	local r6 = c.juntas["Root"] == nil
	local desce = if r6 then 0 else Passos.PERNA * (1 - math.cos(dobra)) * R
	local base = CFrame.new(0, (salto - desce), 0) * A((e.frente + dobra * 0.1) * R, math.sin(agora * 3.1) * 0.3 * festa, (e.lado + quadril) * R)
	mexer(c, if r6 then "RootJoint" else "Root", base)
	if not r6 then
		for _, l in { "Left", "Right" } do
			mexer(c, l .. "Hip", A(dobra * R, 0, -quadril * R))
			mexer(c, l .. "Knee", A(-2 * dobra * R, 0, 0))
			mexer(c, l .. "Ankle", A(dobra * R, 0, 0))
		end
	end
	mexer(c, "Waist", A((ar1 * 0.02 + e.olhoY * 0.15 - triste * 0.2 - dobra * 0.25) * R, (e.olhoX * 0.25 + cintura - math.sin(agora * 3.1) * 0.15 * festa) * R, -e.lado * 0.4 * R))
	mexer(c, "Neck", A((e.olhoY * 0.7 - ar1 * 0.015 + cabecaX - triste * 0.34 + festa * 0.25) * R, (e.olhoX * 0.6 + cabecaY + math.sin(agora * 8) * 0.4 * triste) * R, -e.lado * 0.5 * R))
	-- braço direito leva o taco no ombro; o esquerdo continua balançando
	e.pose += ((0.35 + 0.35 * math.min(1, corre)) * (1 - festa) - e.pose) * math.min(1, dt * 6)
	local p = e.pose * R
	mexer(c, "RightShoulder", A((ombro + festa * 2.5) * R, 0, (0.05 * ar1 * 0.4 + festa * 0.6) * R), A(0.22, 0, 0.1), p)
	mexer(c, "RightElbow", A(festa * 0.25 * R, 0, 0), A(1.3, 0, 0), p)
	mexer(c, "RightWrist", A(-1.75 * festa * R, 0, 0)) -- na comemoração o taco aponta para o céu
	mexer(c, "LeftShoulder", A((festa * (2.35 + bate * 0.5) - triste * 0.1) * R, 0, (-0.02 * ar1 - festa * 0.55) * R))
	mexer(c, "LeftElbow", A(festa * (0.9 - bate * 0.6) * R, 0, 0))
	if meu and camera and camera.CameraType == Enum.CameraType.Custom and livre >= 1 then
		-- a visão abre um pouco na corrida
		local alvo = 70 + math.min(corre, 1.5) * 4
		if math.abs(camera.FieldOfView - 70) < 8 then
			camera.FieldOfView += (alvo - camera.FieldOfView) * math.min(1, dt * 4)
		end
	end
end

function Passos.poeira(e: any, corpo: Model, n: number)
	local q = Qualidade.atual()
	if q.particulas < 0.5 then
		return
	end
	if not e.pe then
		e.pe = criarPoeira(e.raiz, e.hum.HipHeight + e.raiz.Size.Y / 2)
	end
	local bioma = Config.biomas[math.floor(e.raiz.Position.X / 900 + 0.5) + 1]
	if bioma then
		e.pe.Color = ColorSequence.new(bioma.chao:Lerp(Color3.fromRGB(214, 200, 176), 0.6))
	end
	e.pe:Emit(n)
end

return Passos
