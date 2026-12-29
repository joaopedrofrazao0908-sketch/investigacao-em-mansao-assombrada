-- TERRENO: esculpe montanhas, dunas e mar de verdade em volta do bioma. Só neste aparelho, e aos poucos para não travar.
local Compartilhado = game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Relevo = require(Compartilhado:WaitForChild("Relevo"))
local Terreno = {}
local V, N = 4, 16 -- tamanho do voxel e voxels por pedaço
local AR = Enum.Material.Air
local vez, atual = 0, 0

-- um pedaço de 64 x 64: calcula as alturas e escreve só a casca, com a água por cima onde houver
local function pedaco(terreno: any, i: number, centro: Vector3, x0: number, z0: number)
	local alt, mat, nivel = {}, {}, {}
	local mar = Relevo.biomas[i].mar
	local menor, maior = math.huge, -math.huge
	for a = 0, N + 1 do
		alt[a], mat[a], nivel[a] = {}, {}, {}
		for c = 0, N + 1 do
			local x, z = x0 + (a - 0.5) * V, z0 + (c - 0.5) * V
			local h
			if Relevo.dentro(i, x, z) then
				h, mat[a][c], nivel[a][c] = Relevo.campo(i, x, z)
			else
				h = Relevo.altura(i, x, z)
				nivel[a][c] = mar
			end
			alt[a][c] = h
			menor, maior = math.min(menor, h), math.max(maior, h, nivel[a][c] or h)
		end
	end
	local y0 = math.floor((menor - 9) / V) * V
	local ny = math.ceil((maior - y0) / V) + 1
	local mats, cheio, agua = {}, {}, {}
	for a = 1, N do
		mats[a], cheio[a], agua[a] = {}, {}, {}
		for y = 1, ny do
			mats[a][y], cheio[a][y], agua[a][y] = table.create(N, AR), table.create(N, 0), table.create(N, 0)
		end
		for c = 1, N do
			local h = alt[a][c]
			local material = mat[a][c]
			if not material then
				local queda = math.max(math.abs(alt[a + 1][c] - alt[a - 1][c]), math.abs(alt[a][c + 1] - alt[a][c - 1])) / (2 * V)
				material = Relevo.material(i, x0 + (a - 0.5) * V, z0 + (c - 0.5) * V, h, queda)
			end
			for y = 1, ny do
				local base = y0 + (y - 1) * V
				local o = math.clamp((h - base) / V, 0, 1)
				local w = if nivel[a][c] then math.clamp((nivel[a][c] - base) / V, 0, 1) else 0
				if o <= 0 and w <= 0 then
					break
				end
				if o > 0 then
					mats[a][y][c], cheio[a][y][c] = material, o
				end
				if w > o then
					agua[a][y][c] = w
				end
			end
		end
	end
	local canto = centro + Vector3.new(x0, y0, z0)
	terreno:WriteVoxelChannels(Region3.new(canto, canto + Vector3.new(N, ny, N) * V), V, {
		SolidMaterial = mats, SolidOccupancy = cheio, LiquidOccupancy = agua,
	})
end

function Terreno.esculpir(i: number, vaga: number)
	if i == atual then
		return
	end
	atual = i
	vez += 1
	local minha = vez
	local terreno: any = workspace:FindFirstChildOfClass("Terrain")
	if not terreno then
		return
	end
	terreno:Clear()
	local b = Relevo.biomas[i]
	for material, cor in b.cores do
		terreno:SetMaterialColor(material, cor)
	end
	local centro = Config.centro(i)
	-- água de verdade: o mar da Praia, os lagos e o chocolate dos Doces
	terreno.WaterColor, terreno.WaterTransparency, terreno.WaterReflectance = Config.mares[i], if i == 6 then 0.05 else 0.5, if i == 6 then 0.35 else 0.9
	terreno.WaterWaveSize, terreno.WaterWaveSpeed = if b.mar then 0.14 else 0.05, 8
	if b.mar then
		terreno:FillBlock(CFrame.new(centro + Vector3.new(0, b.mar - 8, -100)), Vector3.new(2000, 16, 2000), Enum.Material.Water)
	end
	-- começa perto do jogador e vai se afastando
	local lado = N * V
	local lista = {}
	local meuX = (Config.tee(i, vaga) - centro).X - lado / 2
	local fundo = 60 - Relevo.comprimento(i)
	for a = -7, 6 do
		for c = math.floor((fundo - 270) / lado), 2 do
			table.insert(lista, { a * lado, c * lado })
		end
	end
	table.sort(lista, function(p, q)
		return (p[1] - meuX) ^ 2 + (p[2] + 40) ^ 2 < (q[1] - meuX) ^ 2 + (q[2] + 40) ^ 2
	end)
	local comeco = os.clock()
	for _, p in lista do
		pedaco(terreno, i, centro, p[1], p[2])
		if os.clock() - comeco > 0.006 then
			task.wait()
			if vez ~= minha then
				return -- mudou de bioma no meio
			end
			comeco = os.clock()
		end
	end
end

return Terreno
