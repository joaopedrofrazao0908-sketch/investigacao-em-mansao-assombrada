-- DETALHES: peças pequenas só existem perto da câmera, e só o que está perto faz sombra. É o que mais ajuda o FPS.
-- As peças são juntadas em quadrados do campo; mostrar ou esconder um quadrado é uma mudança só.
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Detalhes = {}
local LADO = 40
local FOLGA = 14 -- some um pouco mais longe do que aparece: não fica piscando na beirada

type Grupo = { x: number, z: number, fator: number, dentro: Instance, visivel: boolean }
type Sombra = { x: number, z: number, partes: { BasePart }, ligada: boolean }
type Bioma = { grupos: { Grupo }, sombras: { Sombra }, lampadas: { Vector3 } }
local feitos: { [Instance]: Bioma } = {}
local atual: Bioma?, mapa: Instance? = nil, nil

local function quadrado(p: BasePart): (number, number)
	return math.floor(p.Position.X / LADO), math.floor(p.Position.Z / LADO)
end
-- quanto do alcance vale para a peça; nil = aparece sempre
local function fatorDe(p: BasePart): number?
	if p.CanCollide or p.Transparency >= 1 or #p:GetChildren() > 0 then
		return nil
	end
	if p.Name == "Ramo" then
		return 0.85 -- folhas de fora das copas: de longe o miolo da árvore basta
	end
	if p.Name == "Folhas" or p.Name == "Copa" or p.Name == "Folha" or p.Name == "Neve" then
		return nil
	end
	local maior = math.max(p.Size.X, p.Size.Y, p.Size.Z)
	return if maior < 3.2 then 0.6 elseif maior < 8 then 1 else nil
end

local function preparar(m: Instance): Bioma
	local b: Bioma = { grupos = {}, sombras = {}, lampadas = {} }
	local porChave: { [string]: Grupo }, sombraPor: { [string]: Sombra } = {}, {}
	local mudancas: { { any } } = {}
	local function olhar(pai: Instance)
		for _, d in pai:GetChildren() do
			if d:IsA("BasePart") then
				local x, z = quadrado(d)
				if d.Name == "Lampada" then
					table.insert(b.lampadas, d.Position)
				end
				local fator = fatorDe(d)
				if fator then
					local chave = x .. "_" .. z .. "_" .. fator
					local g = porChave[chave]
					if not g then
						local dentro = Instance.new("Folder")
						dentro.Name = "Detalhes"
						dentro.Parent = m
						g = { x = (x + 0.5) * LADO, z = (z + 0.5) * LADO, fator = fator, dentro = dentro, visivel = true }
						porChave[chave] = g
						table.insert(b.grupos, g)
					end
					table.insert(mudancas, { d, g.dentro })
				end
				if d.CastShadow then
					local chave = x .. "_" .. z
					local s = sombraPor[chave]
					if not s then
						s = { x = (x + 0.5) * LADO, z = (z + 0.5) * LADO, partes = {}, ligada = true }
						sombraPor[chave] = s
						table.insert(b.sombras, s)
					end
					table.insert(s.partes, d)
				end
			elseif d.Name ~= "Marcas" and d.Name ~= "Detalhes" and not d:GetAttribute("Vida") and not CollectionService:HasTag(d, "Item") then
				olhar(d)
			end
		end
	end
	olhar(m)
	for k, q in mudancas do
		q[1].Parent = q[2]
		if k % 400 == 0 then
			task.wait()
		end
	end
	return b
end

-- mostra e esconde conforme a câmera; "tudo" faz de uma vez só
function Detalhes.conferir(tudo: boolean?)
	local b, camera = atual, workspace.CurrentCamera
	if not b or not camera then
		return
	end
	local q = Qualidade.atual()
	local x, y, z = camera.CFrame.X, camera.CFrame.Y * 0.6, camera.CFrame.Z
	local function longe(g: any): number
		return math.sqrt((g.x - x) ^ 2 + y * y + (g.z - z) ^ 2) - LADO * 0.6
	end
	for _, g in b.grupos do
		local r = q.alcance * g.fator + (if g.visivel then FOLGA else 0)
		local perto = longe(g) < r
		if perto ~= g.visivel then
			g.visivel = perto
			g.dentro.Parent = if perto then mapa else nil
		end
	end
	local gasto = 0
	for _, s in b.sombras do
		local perto = longe(s) < q.sombra + (if s.ligada then FOLGA else 0)
		if perto ~= s.ligada and (tudo or gasto < 150) then
			s.ligada = perto
			gasto += #s.partes
			for _, p in s.partes do
				p.CastShadow = perto
			end
		end
	end
end

function Detalhes.mostrar(m: Instance)
	if not feitos[m] then
		feitos[m] = preparar(m)
	end
	atual, mapa = feitos[m], m
	Detalhes.conferir(true)
end

-- lampiões mais perto da câmera iluminam o chão de verdade
local luzes: { { ponto: Part, luz: PointLight } } = {}
Detalhes.claridade = 0.7
local function iluminar()
	local b, camera = atual, workspace.CurrentCamera
	if not b or not camera then
		return
	end
	local n = Qualidade.atual().luzes
	local foco = camera.CFrame.Position + camera.CFrame.LookVector * 25
	local perto: { { any } } = {}
	for _, p in if n > 0 then b.lampadas else {} do
		local d = (p - foco).Magnitude
		if d < 110 then
			table.insert(perto, { d, p })
		end
	end
	table.sort(perto, function(p, q)
		return p[1] < q[1]
	end)
	local usados: { Vector3 } = {}
	for _, p in perto do -- luzes espalhadas, e não todas no mesmo canto
		local livre = #usados < n
		for _, u in usados do
			livre = livre and (u - p[2]).Magnitude > 11
		end
		if livre then
			table.insert(usados, p[2])
		end
	end
	for k = 1, math.max(#luzes, #usados) do
		if not luzes[k] then
			local ponto = Instance.new("Part")
			ponto.Name = "Luz"
			ponto.Anchored, ponto.CanCollide, ponto.CanTouch, ponto.CanQuery, ponto.CastShadow = true, false, false, false, false
			ponto.Transparency, ponto.Size = 1, Vector3.one * 0.2
			local luz = Instance.new("PointLight")
			luz.Color, luz.Range, luz.Shadows = Color3.fromRGB(255, 205, 140), 20, false
			luz.Parent = ponto
			ponto.Parent = workspace
			luzes[k] = { ponto = ponto, luz = luz }
		end
		local l = luzes[k]
		l.luz.Enabled = usados[k] ~= nil
		if usados[k] then
			l.luz.Brightness = Detalhes.claridade
			l.ponto.CFrame = CFrame.new(usados[k])
		end
	end
end

function Detalhes.iniciar()
	local resto, vez = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		resto += dt
		if resto > 0.15 then
			resto = 0
			vez += 1
			Detalhes.conferir()
			if vez % 3 == 0 then
				iluminar()
			end
		end
	end)
end

return Detalhes
