-- MATO: capim e pedrinhas no chão, em volta do jogador. Só existe perto da câmera, para o jogo ficar leve.
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Mato = {}
local N, PASSO = 26, 4.6
-- o que nasce no chão de cada bioma: capim (cunhas finas) ou pedrinhas
local CAPIM = { [1] = true, [2] = true }
local QUANTO = { 1, 1, 0.35, 0.35, 0.3, 0.3, 0.5, 0.5 }

local pecas: { any } = {}
local ultimoX, ultimoZ, ultimoBioma = nil :: number?, nil :: number?, 0

local function posicionar(q: any, i: number)
	local b = Config.biomas[i]
	local x, z = q.x * PASSO, q.z * PASSO -- em relação ao centro do bioma
	local livre = math.abs(x) < Config.larguraBioma(i) / 2 - 2 and z < 56 and z > -b.longe * 1.12 - 46
	-- posição dentro da pista mais perto
	local vaga = Config.pista(i, Config.centro(i) + Vector3.new(x, 0, z))
	local px = x - (Config.tee(i, vaga) - Config.centro(i)).X
	livre = livre and not (math.abs(px) < 13 and z > -14 and z < 15)
	livre = livre and not (math.abs(px) < Config.ACADEMIA_TAM.X / 2 + 2 and math.abs(z - Config.ACADEMIA.Z) < Config.ACADEMIA_TAM.Z / 2 + 2)
	livre = livre and math.abs(px) < Config.LARGURA_PISTA / 2 - 3
	-- o caminho até o buraco dourado fica liso
	local ouro = b.buracos[3].pos
	if z < 0 and z > ouro.Z then
		livre = livre and math.abs(px - ouro.X * z / ouro.Z) > 10.5
	end
	for _, h in b.buracos do
		livre = livre and (h.pos - Vector3.new(px, 0, z)).Magnitude > h.raio * 1.05 + 2
	end
	for _, l in b.lagos do
		livre = livre and (l.pos - Vector3.new(px, 0, z)).Magnitude > l.raio + 3
	end
	-- sorteio fixo por lugar: o mesmo canto tem sempre o mesmo mato
	local a, c = math.noise(x * 0.37, z * 0.37, 1.7), math.noise(x * 0.41, z * 0.41, 8.3)
	livre = livre and math.abs(a * 2.7) % 1 < QUANTO[i]
	local capim = CAPIM[i] == true
	if q.capim ~= capim then
		q.capim = capim
		q.p.Shape = if capim then Enum.PartType.Wedge else Enum.PartType.Ball
		q.p.Material = if capim then Enum.Material.Grass else Enum.Material.Rock
	end
	local t = 0.75 + math.abs(c) * 1.3
	q.p.Size = if capim then Vector3.new(0.14, 1.5 * t, 0.5) else Vector3.one * 0.85 * t
	local lugar = CFrame.new(Config.centro(i) + Vector3.new(x + a * 4, if not livre then -8 elseif capim then 0.65 * t else 0.1, z + c * 4))
	q.p.CFrame = lugar * CFrame.Angles(c * 0.5, a * 9, a * 0.5)
	q.p.Color = if capim then b.chao:Lerp(Color3.fromRGB(150, 190, 80), 0.25 + a * 0.5) else b.chao2:Lerp(Color3.fromRGB(120, 115, 112), 0.4)
end

function Mato.iniciar(bioma: () -> number?)
	local pasta = Instance.new("Folder")
	pasta.Name = "Mato"
	pasta.Parent = workspace
	for a = 0, N - 1 do
		for c = 0, N - 1 do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
			p.Parent = pasta
			table.insert(pecas, { p = p, a = a, c = c })
		end
	end
	RunService.RenderStepped:Connect(function()
		local i = bioma()
		local camera = workspace.CurrentCamera
		if not i or not camera then
			return
		end
		local cf = camera.CFrame
		local olhar = cf.LookVector
		local foco = cf.Position + Vector3.new(olhar.X, 0, olhar.Z) * 48 - Config.centro(i)
		local x, z = math.floor(foco.X / PASSO), math.floor(foco.Z / PASSO)
		if x == ultimoX and z == ultimoZ and i == ultimoBioma then
			return
		end
		local tudo = i ~= ultimoBioma
		ultimoX, ultimoZ, ultimoBioma = x, z, i
		for _, q in pecas do
			-- quem sai por um lado reaparece do outro
			local nx = x - N / 2 + (q.a - x) % N
			local nz = z - N / 2 + (q.c - z) % N
			if tudo or nx ~= q.x or nz ~= q.z then
				q.x, q.z = nx, nz
				posicionar(q, i)
			end
		end
	end)
end

return Mato
