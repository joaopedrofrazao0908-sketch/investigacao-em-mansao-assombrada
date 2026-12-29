-- VIDA: faz o mundo se mexer (balões, nuvens, moinho, planetas, borboletas, pássaros e a bola na saída).
-- Tudo acontece só neste aparelho e só no bioma que está na tela.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado"):WaitForChild("Config"))
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Vida = {}
Vida.vaga = 1

type Grupo = { tipo: string, pivo: CFrame, forca: number, fase: number, partes: { BasePart }, soltas: { CFrame }, vaga: number? }
local prontos: { [Instance]: { Grupo } } = {} -- guardado por bioma, para não procurar de novo
local grupos: { Grupo } = {}
local marcas: { [Instance]: { Instance } } = {}
local pasta = Instance.new("Folder")
pasta.Name = "Bichos"

-- como cada tipo se mexe: devolve quanto ele saiu do lugar
local MOVER: { [string]: (number, number) -> CFrame } = {
	flutua = function(t, f)
		return CFrame.new(math.sin(t * 0.23) * f, math.sin(t * 0.6) * f, 0) * CFrame.Angles(0, math.sin(t * 0.3) * 0.12, 0)
	end,
	deriva = function(t, f)
		return CFrame.new(math.sin(t * 0.05) * f, math.sin(t * 0.21) * 1.5, 0)
	end,
	gira = function(t, f)
		return CFrame.Angles(0, 0, t * f)
	end,
	roda = function(t, f)
		return CFrame.Angles(0, t * f, 0)
	end,
	balanca = function(t, f)
		return CFrame.Angles(0, math.sin(t * 2.2) * f, math.sin(t * 3.1) * f * 0.25)
	end,
}

local function reunir(m: Instance): { Grupo }
	local lista: { Grupo } = {}
	for _, g in m:GetDescendants() do
		local tipo = g:GetAttribute("Vida") :: string?
		if tipo then
			local pivo = g:GetAttribute("Pivo") :: CFrame
			local novo: Grupo = { tipo = tipo, pivo = pivo, forca = (g:GetAttribute("Forca") or 1) :: number, fase = #lista * 1.7, partes = {}, soltas = {} }
			local marcas = g:FindFirstAncestor("Marcas")
			novo.vaga = marcas and marcas:GetAttribute("Vaga") :: number?
			local filhos = g:GetChildren()
			table.sort(filhos, function(p, q) -- as tiras da bandeira precisam estar em ordem
				return p.Name < q.Name
			end)
			for _, p in filhos do
				if p:IsA("BasePart") then
					table.insert(novo.partes, p)
					table.insert(novo.soltas, pivo:Inverse() * p.CFrame)
				end
			end
			table.insert(lista, novo)
		end
	end
	return lista
end

---------------------------------------------------------------- bichinhos
type Bicho = { a: Part, b: Part, centro: Vector3, passaro: boolean, fase: number, raio: number }
local bichos: { Bicho } = {}
local CORES = { Color3.fromRGB(255, 120, 200), Color3.fromRGB(90, 190, 255), Color3.fromRGB(255, 215, 70), Color3.fromRGB(190, 120, 255), Color3.fromRGB(255, 140, 60) }
local function asa(tam: Vector3, cor: Color3, neon: boolean): Part
	local p = Instance.new("Part")
	p.Name = "Asa"
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Size, p.Color = tam, cor
	p.Parent = pasta
	return p
end
-- borboletas nos biomas com flores; pássaros onde há céu aberto; vaga-lumes no Espaço; peixinhos e arraias no fundo do mar
local BORBOLETAS = { 9, 9, 6, 0, 0, 9, 0, 9, 9, 0 }
local PASSAROS = { 6, 6, 7, 5, 5, 5, 0, 0, 7, 0 }
local function criarBichos(zona: number)
	for _, b in bichos do
		b.a:Destroy()
		b.b:Destroy()
	end
	table.clear(bichos)
	local centro, longe = Config.tee(zona, Vida.vaga), Config.biomas[zona].longe
	for k = 1, BORBOLETAS[zona] do
		local cor = CORES[k % #CORES + 1]
		local lado = if k % 2 == 0 then 1 else -1
		table.insert(bichos, { a = asa(Vector3.new(0.9, 0.08, 1.1), cor, zona == 8), b = asa(Vector3.new(0.9, 0.08, 1.1), cor, zona == 8), centro = centro + Vector3.new(lado * (12 + k * 2.5), 4 + k % 3 * 1.5, -4 - k * 4), passaro = false, fase = k * 2.3, raio = 6 + k % 4 * 2 })
	end
	for k = 1, PASSAROS[zona] do
		local cor = if zona == 5 then Color3.fromRGB(120, 150, 200) elseif zona == 9 then Color3.fromRGB(70, 104, 146) else Color3.fromRGB(250, 250, 255)
		table.insert(bichos, { a = asa(Vector3.new(4.5, 0.25, 1.6), cor, false), b = asa(Vector3.new(4.5, 0.25, 1.6), cor, false), centro = centro + Vector3.new(0, 48 + k * 3, -longe * 0.45), passaro = true, fase = k * 0.32, raio = 45 + longe * 0.12 + k % 3 * 6 })
	end
end

function Vida.mostrar(m: Instance, zona: number)
	if not prontos[m] then
		prontos[m] = reunir(m)
		marcas[m] = {}
		for _, g in m:GetChildren() do
			if g.Name == "Marcas" then
				table.insert(marcas[m], g)
			end
		end
	end
	-- setas, fachos e placares só da sua pista: o campo dos outros fica limpo
	for _, g in marcas[m] do
		g.Parent = if g:GetAttribute("Vaga") == Vida.vaga then m else nil
	end
	grupos = {}
	for _, g in prontos[m] do
		if g.vaga == nil or g.vaga == Vida.vaga then
			table.insert(grupos, g)
		end
	end
	criarBichos(zona)
end

---------------------------------------------------------------- bola girando na saída
local bola: Model?, base: CFrame?
local function acharBola(): Model?
	local bolas = workspace:FindFirstChild("Bolas")
	for _, m in if bolas then bolas:GetChildren() else {} do
		if m:GetAttribute("Dono") == Players.LocalPlayer.UserId then
			return m :: Model
		end
	end
	return nil
end

local partes: { BasePart }, lugares: { CFrame } = {}, {}
local function quadro(t: number)
	table.clear(partes)
	table.clear(lugares)
	for _, g in grupos do
		if g.tipo == "pano" then
			-- cada tira começa onde a outra termina, e a onda corre do mastro para a ponta
			local ponta = g.pivo * CFrame.Angles(0, math.sin(t * 0.35 + g.fase) * 0.3, 0)
			for k, p in g.partes do
				local largo = p.Size.X * 0.955
				local a = math.sin(t * 4.4 + g.fase - k * 1.05) * (0.1 + k * 0.085)
				local virada = ponta * CFrame.Angles(0, a, 0)
				table.insert(partes, p)
				table.insert(lugares, virada * CFrame.new(largo / 2, 0, 0))
				ponta = virada * CFrame.new(largo, 0, 0) * CFrame.Angles(0, -a, 0)
			end
			continue
		end
		local cf = g.pivo * MOVER[g.tipo](t + g.fase, g.forca)
		for k, p in g.partes do
			table.insert(partes, p)
			table.insert(lugares, cf * g.soltas[k])
		end
	end
	for _, b in bichos do
		local v = if b.passaro then 0.16 else 0.5
		local a = t * v + b.fase
		local pos, dir
		if b.passaro then
			pos = b.centro + Vector3.new(math.cos(a) * b.raio, math.sin(t * 0.5 + b.fase) * 3, math.sin(a) * b.raio)
			dir = Vector3.new(-math.sin(a), 0, math.cos(a))
		else
			pos = b.centro + Vector3.new(math.sin(a) * b.raio, math.sin(a * 2.7) * 1.6, math.sin(a * 1.6) * b.raio * 0.7)
			dir = Vector3.new(math.cos(a), 0, 1.12 * math.cos(a * 1.6) + 0.01)
		end
		local cf = CFrame.lookAt(pos, pos + dir)
		local bate = math.sin(t * (if b.passaro then 7 else 17) + b.fase * 5) * (if b.passaro then 0.45 else 0.95)
		local meia = b.a.Size.X / 2
		table.insert(partes, b.a)
		table.insert(lugares, cf * CFrame.Angles(0, 0, bate) * CFrame.new(meia, 0, 0))
		table.insert(partes, b.b)
		table.insert(lugares, cf * CFrame.Angles(0, 0, -bate) * CFrame.new(-meia, 0, 0))
	end
	if #partes > 0 then
		workspace:BulkMoveTo(partes, lugares, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- a sua bola gira e flutua enquanto espera a tacada
	if not bola or not bola.Parent then
		bola = acharBola()
		base = bola and bola:GetPivot()
	end
	if bola and base then
		bola:PivotTo(base * CFrame.new(0, 0.18 + math.sin(t * 1.8) * 0.18, 0) * CFrame.Angles(0, t * 0.7, 0))
	end
end

function Vida.iniciar()
	pasta.Parent = workspace
	local resto = 0
	RunService.RenderStepped:Connect(function(dt)
		-- 30 vezes por segundo já fica suave e não pesa no celular
		resto += dt
		if resto >= 1 / (Qualidade.atual().ritmo + 1) then
			resto = 0
			quadro(os.clock())
		end
	end)
end

return Vida
