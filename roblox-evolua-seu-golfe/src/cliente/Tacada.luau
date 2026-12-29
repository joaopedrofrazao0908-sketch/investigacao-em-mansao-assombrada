-- TACADA: a pose de golfe de verdade. As duas mãos seguram o taco, o corpo gira para trás,
-- desce acertando a bola e termina com o taco por cima do ombro.
-- Medidas no referencial do corpo: X direita, Y cima, -Z frente (a bola fica na frente e o campo à esquerda).
local Tacada = {}

Tacada.IMPACTO = 0.55 -- segundos entre o começo do golpe e o taco tocar na bola
Tacada.TOTAL = 1.75
-- quanto a cabeça do taco fica abaixo das mãos na hora da batida: chega na altura da bola sem encostar no chão
local DESCE = 1.35
local TOPO, FIM = 2.05, 2.15 -- quanto os braços giram para trás e para a frente (radianos)
local V = Vector3.new
local LADO = V(1, 0, 0)
local BRACOS = V(0, -0.88, -0.47) -- para onde os braços apontam na posição inicial

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Tacada.comprimento(taco: number): number
	return 3.4 * (0.92 + math.min(taco, 15) * 0.028)
end
-- distância entre o jogador e a bola para a cabeça do taco chegar nela
function Tacada.distancia(taco: number): number
	local l = Tacada.comprimento(taco)
	return 1.25 + math.sqrt(l * l - DESCE * DESCE)
end

-- onde está o golpe: giro dos braços, giro do taco e giro do tronco
function Tacada.golpe(t: number, de: number, topo: number): (number, number, number)
	topo = topo * TOPO
	if t < 0.3 then -- termina de subir e segura um instante
		local f = de + (topo - de) * suave(t / 0.24)
		return f, f * 2, f
	elseif t < Tacada.IMPACTO then -- desce acelerando: o tronco vai antes e o taco chega por último
		local u = (t - 0.3) / (Tacada.IMPACTO - 0.3)
		return topo * (1 - u ^ 1.6), topo * 2 * (1 - u ^ 2.5), topo * (1 - u) - 0.5 * u
	end
	local v = 1 - (1 - math.clamp((t - Tacada.IMPACTO) / 0.42, 0, 1)) ^ 2.3
	local fim = FIM * (0.6 + 0.4 * topo / TOPO)
	return -fim * v, -fim * 1.9 * v, -0.5 - (fim - 0.5) * v
end
Tacada.TOPO = TOPO

-- encaixes de uma junta, seja do boneco antigo ou do novo
local function encaixes(j: any): (CFrame, CFrame)
	if j:IsA("Motor6D") then
		return j.C0, j.C1
	end
	return if j.Attachment0 then j.Attachment0.CFrame else CFrame.new(), if j.Attachment1 then j.Attachment1.CFrame else CFrame.new()
end
-- gira a junta até a peça ficar na rotação pedida; peso mistura com a animação normal
local function posar(j: any, rotacao: CFrame, peso: number)
	local c0, c1 = encaixes(j)
	local alvo = c0.Rotation:Inverse() * rotacao * c1.Rotation
	j.Transform = (j.Transform :: CFrame):Lerp(alvo, peso)
end

-- leva a mão até um ponto do tronco, dobrando o cotovelo; devolve a rotação final da mão
local function braco(ombro: any, cotovelo: any, punho: any, ate: Vector3, polo: Vector3, peso: number): CFrame
	local s0, s1 = encaixes(ombro)
	local a, b = 1.45, 0
	if cotovelo and punho then
		local e0, e1 = encaixes(cotovelo)
		local p0, p1 = encaixes(punho)
		a = math.abs(s1.Y - e0.Y)
		b = math.abs(e1.Y - p0.Y) + math.abs(p1.Y) + 0.15
		if a < 0.2 or b < 0.2 then -- avatar com encaixes diferentes: usa as medidas comuns
			a, b = 0.73, 1.04
		end
	end
	local rot, dobra = CFrame.new(), 0
	for _ = 1, 4 do -- o braço fica um pouco para fora do ombro: ajusta até a mão chegar
		local de = s0.Position + rot * V(-s1.X, 0, -s1.Z)
		local vai = ate - de
		local d = math.clamp(vai.Magnitude, if b > 0 then math.abs(a - b) + 0.05 else 0.1, a + b - 0.01)
		local dir = vai.Unit
		local fora = polo - dir * polo:Dot(dir)
		fora = if fora.Magnitude > 0.05 then fora.Unit else V(0, 0, 1)
		local u = dir
		if b > 0 then
			local alfa = math.acos(math.clamp((a * a + d * d - b * b) / (2 * a * d), -1, 1))
			local beta = math.acos(math.clamp((b * b + d * d - a * a) / (2 * b * d), -1, 1))
			u = dir * math.cos(alfa) + fora * math.sin(alfa)
			dobra = alfa + beta
		end
		rot = CFrame.fromMatrix(Vector3.zero, fora:Cross(dir).Unit, -u)
	end
	posar(ombro, rot, peso)
	if cotovelo and punho then
		posar(cotovelo, CFrame.Angles(dobra, 0, 0), peso)
		posar(punho, CFrame.new(), peso)
	end
	return rot * CFrame.Angles(dobra, 0, 0)
end

-- coloca o corpo na pose; juntas = nome -> junta, solda = encaixe do taco na mão, normal = encaixe original
function Tacada.pose(juntas: { [string]: any }, solda: any, normal: CFrame, taco: number, bracos: number, giro: number, tronco: number, peso: number)
	local d, e = juntas["RightShoulder"] or juntas["Right Shoulder"], juntas["LeftShoulder"] or juntas["Left Shoulder"]
	if not d or not e then
		return
	end
	-- tronco inclinado para a bola e girando com o golpe
	local quadro = CFrame.new()
	local cintura = juntas["Waist"]
	if cintura then
		local _, c1 = encaixes(cintura)
		local w = CFrame.Angles(-0.3, 0, 0) * CFrame.Angles(0, -tronco * 0.42, 0)
		quadro = CFrame.new(c1.Position) * w * CFrame.new(-c1.Position)
		posar(cintura, w, peso)
	end
	if juntas["Neck"] then -- a cabeça fica olhando a bola e depois acompanha o voo
		posar(juntas["Neck"], CFrame.Angles(0, if tronco > 0 then tronco * 0.42 else -tronco * 0.25, 0) * CFrame.Angles(if tronco > 0 then -0.12 else 0.15, 0, 0), peso)
	end
	local volta = quadro:Inverse()
	local l = Tacada.comprimento(taco)
	local desce = DESCE / l
	local eixo = V(0, -desce, -math.sqrt(1 - desce * desce)) -- cabo apontando para a bola
	local ponta = V(0, eixo.Z, -eixo.Y) -- lado para onde a cabeça do taco aponta
	ponta = if ponta.Z > 0 then -ponta else ponta
	local cabo = eixo * math.cos(giro) + LADO * math.sin(giro)
	local mao = V(0, 0.45, -0.25) + (BRACOS * math.cos(bracos) + LADO * math.sin(bracos)) * 1.42
	local palma = braco(d, juntas["RightElbow"], juntas["RightWrist"], volta * mao, volta.Rotation * V(0.7, -1, 0.5), peso)
	braco(e, juntas["LeftElbow"], juntas["LeftWrist"], volta * (mao - cabo * 0.32), volta.Rotation * V(-0.7, -1, 0.5), peso)
	if solda then
		local alvo = CFrame.new(normal.Position) * (palma:Inverse() * volta.Rotation * CFrame.fromMatrix(Vector3.zero, (-cabo):Cross(-ponta), -cabo, -ponta))
		solda.C0 = normal:Lerp(alvo, peso)
	end
end

return Tacada
