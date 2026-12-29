-- PINOS: chão de blocos de montar em volta do jogador. Só existe perto da câmera, para o jogo ficar leve.
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Pinos = {}
local N, PASSO = 24, 5

local pecas: { any } = {}
local ultimoX, ultimoZ, ultimoBioma = nil :: number?, nil :: number?, 0

local function posicionar(q: any, i: number)
	local b = Config.biomas[i]
	local x, z = q.x * PASSO, q.z * PASSO -- em relação ao centro do bioma
	local livre = math.abs(x) < Config.larguraBioma(i) / 2 + 60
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
	q.p.CFrame = CFrame.new(Config.centro(i) + Vector3.new(x, if livre then 0.16 else -8, z))
	local faixa = math.floor(-z / (b.longe / 13))
	q.p.Color = if faixa >= 0 and faixa <= 13 and faixa % 2 == 0 then b.chao2 else b.chao
end

function Pinos.iniciar(bioma: () -> number?)
	local pasta = Instance.new("Folder")
	pasta.Name = "Pinos"
	pasta.Parent = workspace
	for a = 0, N - 1 do
		for c = 0, N - 1 do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.SmoothPlastic
			p.Size = Vector3.new(2.7, 0.5, 2.7)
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

return Pinos
