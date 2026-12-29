-- ENCANTO: dá vida aos itens. Anéis giram, cristais respiram, olhos piscam, veias de luz correm...
-- Funciona na mão, na bola, na vitrine e dentro das telas. Cada peça diz como se mexe (veja "anima" em Modelos).
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Qualidade = require(script.Parent:WaitForChild("Qualidade"))
local Encanto = {}
Encanto.PERTO = if game:GetService("UserInputService").TouchEnabled then 45 else 75 -- itens mais longe que isso ficam parados, para não pesar

type Grupo = { mover: (number, number, number) -> CFrame, eixo: CFrame, forca: number, fase: number, partes: { BasePart }, soldas: { any }, soltas: { CFrame } }
type Item = { m: Model, raiz: BasePart, grupos: { Grupo }, neons: { any }, palco: CFrame?, base: CFrame?, fixas: { BasePart }, soltas: { CFrame }, total: number, preso: boolean }

local seno = math.sin
-- quanto a peça sai do lugar: t = tempo, f = força, a = fase (cada grupo começa num momento diferente)
local MOVER: { [string]: (number, number, number) -> CFrame } = {
	gira = function(t, f)
		return CFrame.Angles(0, t * f, 0)
	end,
	roda = function(t, f, a)
		return CFrame.Angles(0, 0, t * f + a)
	end,
	orbita = function(t, f, a)
		return CFrame.new(0, seno(t * 1.7 + a) * 0.12, 0) * CFrame.Angles(0, t * f, 0)
	end,
	respira = function(t, f, a)
		return CFrame.new(0, 0, seno(t * 2.2 + a) * f)
	end,
	bate = function(t, f, a) -- tum-tum, como um coração
		local s = (t * 1.1 + a * 0.05) % 1
		return CFrame.new(0, 0, f * (math.max(0, 1 - math.abs(s - 0.12) * 9) + 0.6 * math.max(0, 1 - math.abs(s - 0.36) * 9)))
	end,
	solta = function(t, f, a) -- vai se soltando e volta
		local s = 0.5 - 0.5 * math.cos(t * 1.1 + a)
		return CFrame.new(0, 0, f * s * s) * CFrame.Angles(s * 0.8, s * 1.2, 0)
	end,
	pisca = function(t, f, a) -- olho que fecha de vez em quando
		return CFrame.new(0, 0, if (t + a * 1.3) % 3.4 < 0.16 then -f else 0)
	end,
	balanca = function(t, f, a)
		return CFrame.Angles(seno(t * 1.9 + a) * f, 0, seno(t * 1.4 + a * 2) * f)
	end,
	jorra = function(t, f, a)
		return CFrame.new(0, seno(t * 9 - a) * f, 0)
	end,
	flutua = function(t, f)
		return CFrame.new(0, seno(t * 2) * f, 0) * CFrame.Angles(0, t * 1.6, 0)
	end,
}

-- lugar e cor de nascença de cada peça: se o item for lido de novo, não parte da pose em que estava
local origens: { [Instance]: { rel: CFrame, cor: Color3 } } = setmetatable({}, { __mode = "k" }) :: any
local bases: { [Instance]: CFrame } = setmetatable({}, { __mode = "k" }) :: any
local function reunir(m: Model): Item?
	local raiz = m.PrimaryPart
	if not raiz then
		return nil
	end
	local filhos = m:GetChildren()
	local item: Item = { m = m, raiz = raiz, grupos = {}, neons = {}, palco = m:GetAttribute("Palco") :: CFrame?, base = nil, fixas = {}, soltas = {}, total = #filhos, preso = false }
	local volta = raiz.CFrame:Inverse()
	local ultimo: Grupo?, tipoAntes = nil, ""
	for _, p in filhos do
		if not p:IsA("BasePart") then
			continue
		end
		local solda = p:FindFirstChildOfClass("Weld") :: any
		local presa = solda and solda.Part0 == raiz
		local o = origens[p]
		if not o then
			o = { rel = if presa then solda.C0 else volta * p.CFrame, cor = p.Color }
			origens[p] = o
		end
		local rel = o.rel
		if presa then
			item.preso = true
		end
		local tipo = p:GetAttribute("Anima") :: string?
		if tipo and p ~= raiz then
			local eixo = p:GetAttribute("Eixo") :: CFrame
			local g = ultimo
			if not g or tipo ~= tipoAntes or g.eixo ~= eixo then
				g = { mover = MOVER[tipo], eixo = eixo, forca = p:GetAttribute("Forca") :: number, fase = #item.grupos * 1.7, partes = {}, soldas = {}, soltas = {} } :: Grupo
				table.insert(item.grupos, g :: Grupo)
				ultimo, tipoAntes = g, tipo
			end
			local gg = g :: Grupo
			table.insert(gg.partes, p)
			table.insert(gg.soldas, if presa then solda else false)
			table.insert(gg.soltas, eixo:Inverse() * rel)
		else
			table.insert(item.fixas, p)
			table.insert(item.soltas, rel)
		end
		if p.Material == Enum.Material.Neon then -- a luz corre pelas partes acesas
			table.insert(item.neons, { p = p, cor = o.cor, claro = o.cor:Lerp(Color3.new(1, 1, 1), 0.65), fase = (rel.Y + rel.Z) * 3.5 + rel.X * 2 })
		end
	end
	if item.palco then
		bases[m] = bases[m] or item.palco:Inverse() * raiz.CFrame
		item.base = bases[m]
	end
	return item
end

local itens: { [Model]: Item } = {}
local ativos: { Item } = {}

local function naTela(m: Instance): boolean -- só anima telas que estão abertas
	local i = m.Parent
	while i do
		if i:IsA("GuiObject") and i.Visible == false then
			return false
		end
		i = i.Parent
	end
	return true
end
-- de tempos em tempos escolhe quem está perto o bastante para se mexer
local function escolher()
	table.clear(ativos)
	local camera = workspace.CurrentCamera
	local olho = if camera then camera.CFrame.Position else Vector3.zero
	for m in itens do
		if not m.Parent then
			itens[m] = nil
		end
	end
	for _, inst in CollectionService:GetTagged("Item") do
		local m = inst :: Model
		local raiz = m.PrimaryPart
		if not raiz then
			continue
		end
		local vale
		if m:IsDescendantOf(workspace) then
			vale = raiz.Transparency < 1 and (raiz.Position - olho).Magnitude < Encanto.PERTO
		else
			vale = naTela(m)
		end
		if vale then
			local item = itens[m]
			if not item or item.total ~= #m:GetChildren() then -- as peças podem chegar aos poucos pela internet
				item = reunir(m)
				if item then
					itens[m] = item
				end
			end
			if item then
				table.insert(ativos, item)
			end
		end
	end
end

local partes: { BasePart }, lugares: { CFrame } = {}, {}
local passo = 0
local function quadro(t: number)
	passo += 1
	table.clear(partes)
	table.clear(lugares)
	for n, item in ativos do
		local raiz = item.raiz
		if not item.m.Parent then
			continue
		end
		local mundo = item.preso or item.m:IsDescendantOf(workspace)
		if not mundo and (passo + n) % 2 == 0 then
			continue -- as telas podem ir na metade do ritmo
		end
		local aqui = raiz.CFrame
		if item.palco and item.base then -- vitrine: o item inteiro gira e flutua
			aqui = item.palco * CFrame.new(0, 0.25 + seno(t * 1.5) * 0.3, 0) * CFrame.Angles(0, t * 0.7, 0) * item.base
			for k, p in item.fixas do
				table.insert(partes, p)
				table.insert(lugares, aqui * item.soltas[k])
			end
		end
		for _, g in item.grupos do
			local cf = g.eixo * g.mover(t, g.forca, g.fase)
			for k, p in g.partes do
				local novo = cf * g.soltas[k]
				if g.soldas[k] then
					g.soldas[k].C0 = novo
				elseif mundo then
					table.insert(partes, p)
					table.insert(lugares, aqui * novo)
				else
					p.CFrame = aqui * novo
				end
			end
		end
		if (passo + n) % 3 == 0 then
			for _, z in item.neons do
				local v = 0.5 + 0.5 * seno(t * 4 - z.fase)
				z.p.Color = z.cor:Lerp(z.claro, v * v)
			end
		end
	end
	if #partes > 0 then
		workspace:BulkMoveTo(partes, lugares, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Encanto.iniciar()
	local resto, busca = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		busca -= dt
		if busca <= 0 then
			busca = 0.3
			escolher()
		end
		resto += dt
		if resto >= 1 / (Qualidade.atual().ritmo + 1) then
			resto = 0
			quadro(os.clock())
		end
	end)
end

return Encanto
