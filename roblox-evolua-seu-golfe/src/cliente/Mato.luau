-- MATO: capim e pedrinhas no chão, em volta do jogador. Só existe perto da câmera, para o jogo ficar leve.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Mato = {}
local N, PASSO, FOLHAS = 17, 6.1, 3
-- o que nasce no chão de cada bioma: moitas de capim (três folhas em leque) ou pedrinhas
local CAPIM = { [1] = true, [2] = true }
local QUANTO = { 1, 1, 0.35, 0.35, 0.3, 0.3, 0.5, 0.5, 0.7, 0 }
local NASCER = 0.35 -- segundos para a moita crescer: assim ela não aparece de repente

local moitas: { any } = {}
local nascendo: { any } = {}
local ultimoX, ultimoZ, ultimoBioma = nil :: number?, nil :: number?, 0

-- f vai de 0 (rente ao chão) a 1 (tamanho normal)
local function crescer(q: any, f: number)
	for k, p in q.ps do
		local alto = q.alto * (1 - (k - 1) * 0.16) * f + 0.05
		if q.capim then
			p.Size = Vector3.new(0.1, alto, 0.34)
			q.pe[k] = q.lugar * CFrame.Angles(0, q.giro + k * 2.1, 0) * CFrame.Angles(0.16 + k * 0.07, 0, 0)
			q.meio[k] = CFrame.new(0, alto / 2 - 0.12, 0.1)
			p.CFrame = q.pe[k] * q.meio[k]
		else
			p.Size = Vector3.one * alto * 0.7
			p.CFrame = q.lugar * CFrame.Angles(0, q.giro + k * 2.1, 0) * CFrame.new(0, 0.05, (k - 1) * 0.75) * CFrame.Angles(k, k * 2, 0)
		end
	end
end

local quanto = 1 -- quanto capim a qualidade escolhida permite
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
	for _, l in b.areias do
		livre = livre and (l.pos - Vector3.new(px, 0, z)).Magnitude > l.raio * 2
	end
	for _, l in b.lagos do
		livre = livre and (l.pos - Vector3.new(px, 0, z)).Magnitude > l.raio * 1.5 + 2
	end
	-- sorteio fixo por lugar: o mesmo canto tem sempre o mesmo mato
	local a, c = math.noise(x * 0.37, z * 0.37, 1.7), math.noise(x * 0.41, z * 0.41, 8.3)
	livre = livre and math.abs(a * 2.7) % 1 < QUANTO[i] and (quanto >= 1 or quanto > 0 and (q.a + q.c) % 2 == 0)
	q.livre = livre
	local capim = CAPIM[i] == true
	if q.capim ~= capim then
		q.capim = capim
		for _, p in q.ps do
			p.Shape = if capim then Enum.PartType.Wedge else Enum.PartType.Ball
			p.Material = if capim then Enum.Material.SmoothPlastic else Enum.Material.Rock
		end
	end
	q.alto, q.giro = 1.05 + math.abs(c) * 1.4, a * 9
	q.lugar = CFrame.new(Config.centro(i) + Vector3.new(x + a * 6, if livre then 0 else -30, z + c * 6))
	local cor = if capim then b.chao:Lerp(Color3.fromRGB(150, 196, 84), 0.3 + a * 0.4) else b.chao2:Lerp(Color3.fromRGB(120, 115, 112), 0.4)
	for k, p in q.ps do
		p.Color = cor:Lerp(Color3.new(), (k - 1) * 0.07)
	end
	if livre then
		if not q.nasceu then
			table.insert(nascendo, q)
		end
		q.nasceu = os.clock()
		crescer(q, 0)
	else
		crescer(q, 1)
	end
end

function Mato.iniciar(bioma: () -> number?)
	local pasta = Instance.new("Folder")
	pasta.Name = "Mato"
	pasta.Parent = workspace
	for a = 0, N - 1 do
		for c = 0, N - 1 do
			local ps = {}
			for k = 1, FOLHAS do
				local p = Instance.new("Part")
				p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
				p.Parent = pasta
				ps[k] = p
			end
			table.insert(moitas, { ps = ps, a = a, c = c, pe = {}, meio = {} })
		end
	end
	local ventando, resto = true, 0
	Qualidade.aoMudar(function(n)
		ventando = n.vento
		quanto = n.mato
		ultimoBioma = 0 -- refaz tudo com a quantidade nova
	end)
	-- o vento passa em ondas pelo capim, e ele se abre quando o boneco pisa
	local movidas: { BasePart }, lugares: { CFrame } = {}, {}
	local function ventar(agora: number, olho: Vector3)
		table.clear(movidas)
		table.clear(lugares)
		local eu = Players.LocalPlayer
		local corpo = eu and eu.Character
		local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
		local pisada = if raiz and raiz.Position.Y < 8 then raiz.Position else Vector3.new(0, 1e5, 0)
		for _, q in moitas do
			if not q.livre or not q.capim or q.nasceu then
				continue
			end
			local lugar = q.lugar.Position
			local dx, dz = lugar.X - olho.X, lugar.Z - olho.Z
			if dx * dx + dz * dz > 2300 then
				continue
			end
			local onda = math.sin(agora * 1.7 - lugar.X * 0.11 + lugar.Z * 0.05)
			local tomba = 0.05 + 0.09 * onda + 0.03 * math.sin(agora * 6.3 + q.giro * 5)
			local gx, gz = tomba * 0.4, -tomba
			local px, pz = lugar.X - pisada.X, lugar.Z - pisada.Z
			local perto = px * px + pz * pz
			if perto < 9 and pisada.Y < 1e4 then
				local f = (1 - perto / 9) * 0.95 / math.max(0.4, math.sqrt(perto))
				gx, gz = gx + pz * f, gz - px * f
			end
			local gira = CFrame.new(lugar) * CFrame.Angles(gx, 0, gz) * CFrame.new(-lugar)
			for k, p in q.ps do
				table.insert(movidas, p)
				table.insert(lugares, gira * q.pe[k] * q.meio[k])
			end
		end
		if #movidas > 0 then
			workspace:BulkMoveTo(movidas, lugares, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	RunService.RenderStepped:Connect(function(dt)
		local agora = os.clock()
		for k = #nascendo, 1, -1 do
			local q = nascendo[k]
			local f = math.min(1, (agora - q.nasceu) / NASCER)
			crescer(q, f)
			if f >= 1 then
				q.nasceu = nil
				table.remove(nascendo, k)
			end
		end
		local i = bioma()
		local camera = workspace.CurrentCamera
		if not i or not camera then
			return
		end
		local cf = camera.CFrame
		resto += dt
		if ventando and resto > 1 / 31 then
			resto = 0
			ventar(agora, cf.Position)
		end
		local olhar = cf.LookVector
		local foco = cf.Position + Vector3.new(olhar.X, 0, olhar.Z) * 40 - Config.centro(i)
		local x, z = math.floor(foco.X / PASSO), math.floor(foco.Z / PASSO)
		if x == ultimoX and z == ultimoZ and i == ultimoBioma then
			return
		end
		local tudo = i ~= ultimoBioma
		ultimoX, ultimoZ, ultimoBioma = x, z, i
		for _, q in moitas do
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
