-- RELEVO: a forma das montanhas, dunas e praias em volta de cada campo.
-- O aparelho do jogador esculpe o terreno com isto (cliente/Terreno) e o servidor planta as árvores na altura certa.
local Config = require(script.Parent.Config)
local Relevo = {}
local M = Enum.Material
local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- morro = colinas perto do campo; serra = montanhas ao fundo; cores = tinta de cada material do terreno
Relevo.biomas = {
	{ morro = 24, serra = 135, cores = { [M.Grass] = cor(93, 139, 62), [M.LeafyGrass] = cor(88, 133, 59), [M.Rock] = cor(128, 124, 118), [M.Snow] = cor(240, 244, 250), [M.Sand] = cor(228, 212, 168), [M.Mud] = cor(116, 98, 72), [M.Ground] = cor(112, 108, 70) } },
	{ morro = 30, serra = 120, cores = { [M.Grass] = cor(74, 124, 58), [M.LeafyGrass] = cor(70, 116, 54), [M.Rock] = cor(112, 112, 106), [M.Sand] = cor(222, 206, 162), [M.Mud] = cor(98, 82, 60), [M.Ground] = cor(92, 84, 56) } },
	{ morro = 7, serra = 70, mar = -5, cores = { [M.Sand] = cor(232, 210, 162), [M.Grass] = cor(104, 156, 70), [M.LeafyGrass] = cor(104, 156, 70), [M.Rock] = cor(136, 124, 110), [M.Salt] = cor(248, 236, 206), [M.Ground] = cor(178, 152, 108) } },
	{ morro = 17, serra = 125, cores = { [M.Sand] = cor(220, 172, 108), [M.Sandstone] = cor(190, 120, 78), [M.Salt] = cor(246, 226, 186), [M.Ground] = cor(168, 122, 78) } },
	{ morro = 26, serra = 165, cores = { [M.Snow] = cor(240, 245, 252), [M.Rock] = cor(112, 120, 134), [M.Glacier] = cor(160, 206, 232), [M.Ice] = cor(150, 204, 228) } },
	{ morro = 28, serra = 95, cores = { [M.Snow] = cor(252, 186, 220), [M.Mud] = cor(122, 74, 50), [M.Salt] = cor(255, 248, 244) } },
	{ morro = 22, serra = 90, cores = { [M.Basalt] = cor(108, 94, 94), [M.Rock] = cor(132, 106, 98), [M.CrackedLava] = cor(255, 106, 32), [M.Sand] = cor(74, 66, 66) } },
	{ morro = 14, serra = 95, cores = { [M.Slate] = cor(124, 112, 156), [M.Limestone] = cor(152, 140, 186), [M.Sand] = cor(206, 198, 226), [M.Ground] = cor(92, 82, 124) } },
	{ morro = 20, serra = 105, cores = { [M.Sand] = cor(150, 190, 172), [M.Rock] = cor(78, 116, 126), [M.LeafyGrass] = cor(66, 142, 122), [M.Slate] = cor(92, 104, 142) } },
	{ morro = 16, serra = 80, cores = { [M.Slate] = cor(66, 68, 94), [M.Concrete] = cor(78, 82, 108), [M.Basalt] = cor(50, 50, 72) } },
} :: { any }

function Relevo.comprimento(i: number): number
	return Config.biomas[i].longe * 1.12 + 110
end
-- tamanho e lugar do monumento, no alto de um morro atrás do campo
function Relevo.monumento(i: number): (number, number, number)
	local g = 1 + Config.biomas[i].longe / 330
	return g, 60 - Relevo.comprimento(i) - 55 * g, 20 + 8 * g
end
-- vulcão de terreno: centro (z), raio e altura
function Relevo.vulcao(): (number, number, number)
	local g, z = Relevo.monumento(7)
	return z - 35 * g, 120 * g, 118 * g
end

local function suave(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local ruido = math.noise

-- O piso do campo é de peças (altura 0). A superfície do terreno do Roblox não é exata: ela pode subir mais de 1 ponto
-- além da altura pedida. Por isso debaixo do campo não há terreno, e na beirada ele começa bem abaixo do piso.
Relevo.FUNDO, Relevo.BEIRA = -14, -2.4

-- altura do terreno em um ponto (em relação ao centro do bioma) e a distância até a beirada do campo
function Relevo.altura(i: number, x: number, z: number): (number, number)
	local b = Relevo.biomas[i]
	local meia, fundo = Config.larguraBioma(i) / 2, 60 - Relevo.comprimento(i)
	local dx, dz = math.max(math.abs(x) - meia, 0), math.max(fundo - z, z - 60, 0)
	local d = math.sqrt(dx * dx + dz * dz)
	if d <= 0 then
		return Relevo.FUNDO, 0
	end
	local s = i * 7.31
	local n1 = ruido(x / 74, z / 74, s) + 0.5
	local n2 = ruido(x / 23, z / 23, s + 3)
	local crista = 1.12 - math.sqrt(ruido(x / 105, z / 105, s + 9) ^ 2 * 4.4 + 0.016) -- espinhaço das montanhas
	local h
	if i == 3 then -- dunas, praia descendo para o mar e ilhas no horizonte
		h = b.morro * suave(d / 22) * n1 + n2 * 1.4 * suave(d / 16) - suave((d - 26) / 50) * 24
		h += b.serra * suave((d - 105) / 60) * math.max(ruido(x / 80, z / 80, s + 5) - 0.02, 0) * 2.6
	else
		h = b.morro * suave(d / 48) * (0.35 + 0.85 * n1) + n2 * 4 * suave(d / 26)
		local serra = b.serra * suave((d - 42) / 125) * (0.3 + 0.8 * math.max(crista, 0) ^ 1.4) + ruido(x / 38, z / 38, s + 6) * 16 * suave((d - 60) / 60)
		-- vales e cristas menores, para a montanha não parecer um morro liso
		serra += (0.32 - math.abs(ruido(x / 29, z / 29, s + 12))) * 34 * suave((d - 50) / 70) + ruido(x / 11, z / 11, s + 14) * 7 * suave((d - 40) / 50)
		if i == 4 then -- paredões em andares, como um cânion
			local andar = 21
			local n = math.floor(serra / andar)
			serra = (n + suave((serra / andar - n) * 2.6)) * andar
			h += math.abs(ruido(x / 46 + n2 * 0.2, z / 90, s + 2)) * 12 * suave(d / 40)
		elseif i == 8 then -- crateras
			local cx, cz = (math.floor(x / 74) + 0.5) * 74, (math.floor(z / 74) + 0.5) * 74
			local raio = 17 + 13 * (ruido(cx / 50 + 0.3, cz / 50 + 0.7, s) + 0.5)
			local r = math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2) / raio
			if r < 1.5 then
				h += (if r < 1 then -9 + 14 * r * r else 5 * suave((1.5 - r) * 2)) * suave((d - 20) / 25)
			end
		end
		h += serra
	end
	if i == 7 then
		local vz, raio, alto = Relevo.vulcao()
		local r = math.sqrt(x * x + (z - vz) ^ 2) / raio
		if r < 1 then
			local cone = alto * (1 - math.max(r, 0.1)) ^ 1.45 - (if r < 0.1 then (0.1 - r) * 150 else 0) + n2 * 5 * r
			h = math.max(h * suave(r * 1.6), cone * suave(d / 24))
		end
	else -- platô do monumento
		local g, mz, alto = Relevo.monumento(i)
		local e = math.sqrt((x / (76 * g)) ^ 2 + ((z - mz + 6 * g) / (50 * g)) ^ 2)
		local k = 1 - suave((e - 0.86) / 0.5)
		h += (alto - 0.8 - h) * k * suave(d / 20) -- um pouco abaixo da base do monumento
	end
	return Relevo.BEIRA + (h - Relevo.BEIRA) * suave(d / 12), d
end

-- lava escorrendo pela encosta do vulcão
local function lava(x: number, z: number): boolean
	local vz, raio = Relevo.vulcao()
	local dx, dz = x, z - vz
	local r = math.sqrt(dx * dx + dz * dz) / raio
	if r > 0.94 then
		return false
	end
	local a = math.atan2(dx, dz) + ruido(r * 7, 3.7, 1) * 0.5
	return r < 0.1 or math.abs(((a / (math.pi * 2) * 9) % 1) - 0.5) < 0.05 + 0.03 / (r + 0.12)
end

-- material do terreno: depende da altura e de quanto a encosta é íngreme
function Relevo.material(i: number, x: number, z: number, h: number, queda: number): Enum.Material
	local v = ruido(x / 17, z / 17, 4.4)
	if i == 1 then
		return if queda > 1.05 + v * 0.3 then M.Rock elseif h > 92 + v * 26 then M.Snow elseif queda > 0.85 and v > 0.1 then M.Ground else M.Grass
	elseif i == 2 then
		return if queda > 1.2 + v * 0.3 then M.Rock elseif queda > 0.9 and v > 0 then M.Ground elseif v > 0.05 then M.LeafyGrass else M.Grass
	elseif i == 3 then
		return if h < 5 + v * 4 then M.Sand elseif queda > 1 then M.Rock else M.Grass
	elseif i == 4 then
		return if queda > 0.75 or h > 60 then M.Sandstone else M.Sand
	elseif i == 5 then
		return if queda > 1.25 + v * 0.4 then (if v > 0.12 then M.Glacier else M.Rock) else M.Snow
	elseif i == 6 then
		return if queda > 1.15 + v * 0.3 then M.Mud elseif h > 74 + v * 20 then M.Salt else M.Snow
	elseif i == 7 then
		return if lava(x, z) then M.CrackedLava elseif v > 0.1 then M.Rock else M.Basalt
	elseif i == 9 then
		return if queda > 1 + v * 0.3 then (if v > 0.1 then M.Slate else M.Rock) elseif v > 0.08 then M.LeafyGrass else M.Sand
	elseif i == 10 then
		return if queda > 0.9 then M.Basalt elseif v > 0 then M.Concrete else M.Slate
	end
	return if queda < 0.35 + v * 0.2 then M.Limestone else M.Slate
end

return Relevo
