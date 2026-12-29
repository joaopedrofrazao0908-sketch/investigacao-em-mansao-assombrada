-- SIMULADOR: imita o mínimo do Roblox para executar o jogo fora do Studio.
-- NÃO imita física, gráficos nem rede de verdade. Usado só por testes/rodar.py.
local Sim = { tempo = 0, avisos = {}, criados = {} }
local rawtype, rawtypeof = type, typeof

---------------------------------------------------------------- vetores
local V3 = {}
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0, __t = "Vector3" }, V3) end
V3.__index = function(s, k)
	if k == "Magnitude" then return math.sqrt(s.X * s.X + s.Y * s.Y + s.Z * s.Z) end
	if k == "Unit" then local m = s.Magnitude return v3(s.X / m, s.Y / m, s.Z / m) end
	if k == "Cross" then return function(a, b) return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end end
	if k == "Dot" then return function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end end
	if k == "Lerp" then return function(a, b, t) return a + (b - a) * t end end
	error("Vector3 não tem " .. tostring(k), 2)
end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V3.__mul = function(a, b)
	if rawtype(a) == "number" then return v3(a * b.X, a * b.Y, a * b.Z) end
	if rawtype(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__div = function(a, b) return v3(a.X / b, a.Y / b, a.Z / b) end
local Vector3 = { new = v3, one = v3(1, 1, 1), zero = v3(), xAxis = v3(1, 0, 0), yAxis = v3(0, 1, 0), zAxis = v3(0, 0, 1) }
local V2 = {}
V2.__index = function(s, k) if k == "Magnitude" then return math.sqrt(s.X * s.X + s.Y * s.Y) end error("Vector2 " .. tostring(k), 2) end
local function v2(x, y) return setmetatable({ X = x or 0, Y = y or 0, __t = "Vector2" }, V2) end
V2.__mul = function(a, b) return v2(a.X * b, a.Y * b) end
local Vector2 = { new = v2 }

---------------------------------------------------------------- CFrame (matriz 3x3 + posição)
local CF = {}
local function cf(p, r) return setmetatable({ p = p or v3(), r = r or { 1, 0, 0, 0, 1, 0, 0, 0, 1 }, __t = "CFrame" }, CF) end
local function mm(a, b)
	local o = {}
	for i = 0, 2 do for j = 0, 2 do o[i * 3 + j + 1] = a[i * 3 + 1] * b[j + 1] + a[i * 3 + 2] * b[j + 4] + a[i * 3 + 3] * b[j + 7] end end
	return o
end
local function mv(r, v) return v3(r[1] * v.X + r[2] * v.Y + r[3] * v.Z, r[4] * v.X + r[5] * v.Y + r[6] * v.Z, r[7] * v.X + r[8] * v.Y + r[9] * v.Z) end
local function tr(r) return { r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9] } end
CF.__index = function(s, k)
	if k == "Position" then return s.p end
	if k == "X" or k == "Y" or k == "Z" then return s.p[k] end
	if k == "Rotation" then return cf(v3(), s.r) end
	if k == "LookVector" then return v3(-s.r[3], -s.r[6], -s.r[9]) end
	if k == "Inverse" then return function(a) local t = tr(a.r) return cf(-mv(t, a.p), t) end end
	if k == "VectorToWorldSpace" then return function(a, b) return mv(a.r, b) end end
	if k == "VectorToObjectSpace" then return function(a, b) return mv(tr(a.r), b) end end
	if k == "Lerp" then return function(a, b, t) -- mistura e endireita a matriz
		if t >= 1 then return b elseif t <= 0 then return a end
		local function col(n) return v3(a.r[n] + (b.r[n] - a.r[n]) * t, a.r[n + 3] + (b.r[n + 3] - a.r[n + 3]) * t, a.r[n + 6] + (b.r[n + 6] - a.r[n + 6]) * t) end
		local x = col(1).Unit local z = x:Cross(col(2)).Unit local y = z:Cross(x)
		return cf(a.p + (b.p - a.p) * t, { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z })
	end end
	if k == "VectorToWorldSpace" then return function(a, v) return mv(a.r, v) end end
	error("CFrame não tem " .. tostring(k), 2)
end
CF.__mul = function(a, b) if b.__t == "Vector3" then return mv(a.r, b) + a.p end return cf(mv(a.r, b.p) + a.p, mm(a.r, b.r)) end
CF.__add = function(a, b) return cf(a.p + b, a.r) end
CF.__sub = function(a, b) return cf(a.p - b, a.r) end
local CFrame = {
	new = function(x, y, z) if rawtype(x) == "table" then return cf(x) end return cf(v3(x, y, z)) end,
	Angles = function(x, y, z)
		local cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
		return cf(v3(), mm(mm({ 1, 0, 0, 0, cx, -sx, 0, sx, cx }, { cy, 0, sy, 0, 1, 0, -sy, 0, cy }), { cz, -sz, 0, sz, cz, 0, 0, 0, 1 }))
	end,
	fromMatrix = function(p, x, y, z) z = z or x:Cross(y) return cf(p, { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z }) end,
	lookAt = function(a, b)
		local f = (b - a).Unit
		local m = math.sqrt(f.X * f.X + f.Z * f.Z)
		local r = v3(-f.Z / m, 0, f.X / m)
		local u = v3(r.Y * f.Z - r.Z * f.Y, r.Z * f.X - r.X * f.Z, r.X * f.Y - r.Y * f.X)
		return cf(a, { r.X, u.X, -f.X, r.Y, u.Y, -f.Y, r.Z, u.Z, -f.Z })
	end,
}

CFrame.identity = cf()
---------------------------------------------------------------- outros tipos
local C3 = {}
local function c3(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0, __t = "Color3" }, C3) end
C3.__index = function(_, k)
	if k == "Lerp" then return function(a, b, t) return c3(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end end
	error("Color3 não tem " .. tostring(k), 2)
end
local Color3 = { new = c3, fromRGB = function(r, g, b) return c3(r / 255, g / 255, b / 255) end }
local function simples(nome) return { new = function(...) return { __t = nome, ... } end } end
local U2 = {}
local function u2(a, b, c, d) return setmetatable({ __t = "UDim2", a or 0, b or 0, c or 0, d or 0 }, U2) end
U2.__add = function(x, y) return u2(x[1] + y[1], x[2] + y[2], x[3] + y[3], x[4] + y[4]) end
local UDim2 = {
	new = u2,
	fromScale = function(a, b) return u2(a, 0, b, 0) end,
	fromOffset = function(a, b) return u2(0, a, 0, b) end,
}
local itens = {}
local Enum = setmetatable({}, { __index = function(_, tipo)
	return setmetatable({}, { __index = function(_, nome)
		local chave = tipo .. "." .. nome
		itens[chave] = itens[chave] or { __t = "EnumItem", Name = nome, EnumType = tipo, Value = 200 }
		return itens[chave]
	end })
end })
local Random = { new = function(semente)
	local s = semente
	return { NextNumber = function(_, a, b) s = (s * 16807) % 2147483647 return (a or 0) + ((b or 1) - (a or 0)) * s / 2147483647 end }
end }

---------------------------------------------------------------- agendador (tempo virtual)
local fila = {}
local function rodar(co, ...)
	local ok, e = coroutine.resume(co, ...)
	if not ok then error("ERRO NO JOGO: " .. tostring(e) .. "\n" .. debug.traceback(co), 0) end
end
local function agendar(t, co, ...) table.insert(fila, { t = t, co = co, args = { ... } }) end
local function comoCo(f) return if rawtype(f) == "thread" then f else coroutine.create(f) end
local task = {
	wait = function(t) local ini = Sim.tempo agendar(Sim.tempo + math.max(t or 0, 1 / 60), coroutine.running()) coroutine.yield() return Sim.tempo - ini end,
	spawn = function(f, ...) local co = comoCo(f) rodar(co, ...) return co end,
	delay = function(t, f, ...) agendar(Sim.tempo + t, comoCo(f), ...) end,
	defer = function(f, ...) agendar(Sim.tempo, comoCo(f), ...) end,
}
local os = { clock = function() return Sim.tempo end, time = function() return 0 end }

local function sinal()
	local s = { lista = {} }
	function s:Connect(f) table.insert(s.lista, f) return { Disconnect = function() local i = table.find(s.lista, f) if i then table.remove(s.lista, i) end end } end
	function s:Wait() local co, c = coroutine.running(), nil c = s:Connect(function(...) c.Disconnect() task.spawn(co, ...) end) return coroutine.yield() end
	function s:Fire(...) for _, f in table.clone(s.lista) do task.spawn(f, ...) end end
	return s
end

---------------------------------------------------------------- instâncias
local API = __API__ -- classe -> { pai, propriedades } gerado das definições oficiais
local function eh(classe, alvo) while classe do if classe == alvo then return true end classe = API[classe] and API[classe].pai end return false end
local function temProp(classe, k) while classe do local a = API[classe] if not a then return false end if a.p[k] then return true end classe = a.pai end return false end
local dados = setmetatable({}, { __mode = "k" })
local metodos, Inst = {}, {}
local marcas, sinaisMarca = {}, {}
local game, servico
local function noJogo(i) while i do if i == game then return true end i = dados[i].Parent end return false end
local function cadaUm(i, f) f(i) for _, c in table.clone(dados[i].filhos) do cadaUm(c, f) end end
local function marcar(i, entrou)
	for tag in dados[i].tags do
		marcas[tag] = marcas[tag] or {}
		if (marcas[tag][i] == true) ~= entrou then
			marcas[tag][i] = entrou or nil
			local s = sinaisMarca[tag .. (entrou and "+" or "-")]
			if s then s:Fire(i) end
		end
	end
end
local SINAIS = { Died = true, Activated = true, OnServerEvent = true, OnClientEvent = true, PlayerAdded = true, PromptGamePassPurchaseFinished = true, PlayerRemoving = true, CharacterAdded = true, DescendantAdded = true, ChildAdded = true, InputBegan = true, InputEnded = true, RenderStepped = true, Heartbeat = true, PreSimulation = true, JumpRequest = true, TouchTapInWorld = true, PromptTriggered = true, PromptShown = true, PromptHidden = true }
local PADRAO = {
	Part = { Transparency = 0, Anchored = false }, Humanoid = { MoveDirection = v3(), Health = 100, MaxHealth = 100, WalkSpeed = 16, HipHeight = 2, FloorMaterial = "Grass" },
	Camera = { FieldOfView = 70 },
	ScrollingFrame = { CanvasPosition = v2(0, 0) },
	ScreenGui = { AbsoluteSize = v2(1280, 720) }, IntValue = { Value = 0 }, StringValue = { Value = "" },
}
local function criarInst(classe)
	assert(API[classe], "classe inexistente: " .. tostring(classe))
	local i = setmetatable({ __t = "Instance" }, Inst)
	dados[i] = { classe = classe, Name = classe, filhos = {}, atr = {}, tags = {}, sinais = {}, props = {} }
	for k, v in PADRAO[classe] or {} do dados[i].props[k] = v end
	if eh(classe, "BasePart") then dados[i].props.CFrame = cf(v3()) dados[i].props.Size = v3(4, 1, 2) dados[i].props.AssemblyLinearVelocity = v3() end
	if classe == "Camera" then dados[i].props.CFrame = cf(v3()) end
	Sim.criados[classe] = (Sim.criados[classe] or 0) + 1
	return i
end
Inst.__index = function(i, k)
	local d = dados[i]
	if k == "Parent" or k == "Name" then return d[k] end
	if k == "ClassName" then return d.classe end
	if SINAIS[k] then assert(temProp(d.classe, k), d.classe .. " não tem evento " .. k) d.sinais[k] = d.sinais[k] or sinal() return d.sinais[k] end
	if metodos[k] then return metodos[k] end
	if k == "Position" and eh(d.classe, "BasePart") then return d.props.CFrame.p end
	if d.props[k] ~= nil then return d.props[k] end
	if temProp(d.classe, k) then return nil end
	for _, c in d.filhos do if dados[c].Name == k then return c end end
	error(d.classe .. " '" .. d.Name .. "' não tem '" .. tostring(k) .. "'", 2)
end
local NUMERICAS = { Size = true, CFrame = true }
Inst.__newindex = function(i, k, v)
	local d = dados[i]
	assert(not d.destruido or k ~= "Parent" or v == nil, "Parent de instância destruída: " .. d.Name)
	if k == "Name" then d.Name = v return end
	if k == "Parent" then
		local estava = noJogo(i)
		if d.Parent then local f = dados[d.Parent].filhos local p = table.find(f, i) if p then table.remove(f, p) end end
		d.Parent = v
		if v then table.insert(dados[v].filhos, i) if dados[v].Name == "Biomas" then v.ChildAdded:Fire(i) end end
		local esta = noJogo(i)
		if esta ~= estava then cadaUm(i, function(x) marcar(x, esta) end) end
		return
	end
	if not temProp(d.classe, k) then error("propriedade inexistente: " .. d.classe .. "." .. tostring(k), 2) end
	if v ~= v then error("NaN em " .. k, 2) end
	if NUMERICAS[k] and v == nil then error(k .. " nil", 2) end
	if k == "Position" and eh(d.classe, "BasePart") then d.props.CFrame = cf(v, d.props.CFrame.r) return end
	d.props[k] = v
	if k == "Health" then
		assert(rawtype(v) == "number", "Health inválido")
		if v <= 0 and not d.morto then d.morto = true i.Died:Fire() end
	elseif k == "Character" and v then i.CharacterAdded:Fire(v) end
end
Inst.__tostring = function(i) return dados[i].Name end
function metodos.FindFirstAncestor(i, nome) local p = i.Parent while p do if p.Name == nome then return p end p = p.Parent end return nil end
function metodos.IsDescendantOf(i, a) while i do i = dados[i].Parent if i == a then return true end end return false end
function metodos.IsA(i, c) return c == "Instance" or eh(dados[i].classe, c) end
function metodos.FindFirstChild(i, n) for _, c in dados[i].filhos do if dados[c].Name == n then return c end end return nil end
function metodos.FindFirstChildOfClass(i, n) for _, c in dados[i].filhos do if dados[c].classe == n then return c end end return nil end
function metodos.WaitForChild(i, n) if rawget(i, n) then return rawget(i, n) end local c = metodos.FindFirstChild(i, n) assert(c, "WaitForChild infinito: " .. n) return c end
function metodos.GetChildren(i) return table.clone(dados[i].filhos) end
function metodos.GetDescendants(i) local r = {} cadaUm(i, function(x) if x ~= i then table.insert(r, x) end end) return r end
function metodos.Destroy(i) i.Parent = nil cadaUm(i, function(x) dados[x].destruido = true end) end
function metodos.SetAttribute(i, k, v) dados[i].atr[k] = v local s = dados[i].sinais["@" .. k] if s then s:Fire() end end
function metodos.GetAttribute(i, k) return dados[i].atr[k] end
function metodos.GetAttributeChangedSignal(i, k) local s = dados[i].sinais k = "@" .. k s[k] = s[k] or sinal() return s[k] end
function metodos.GetPropertyChangedSignal() return sinal() end
function metodos.LoadCharacterAsync(j)
	if j.Character then j.Character:Destroy() end
	local m = criarInst("Model") m.Name = j.Name
	local raiz = criarInst("Part") raiz.Name = "HumanoidRootPart" raiz.Size = v3(2, 2, 1) raiz.Parent = m
	local mao = criarInst("Part") mao.Name = "RightHand" mao.Parent = m local mao2 = criarInst("Part") mao2.Name = "LeftHand" mao2.Parent = m
	local ombro = criarInst("Motor6D") ombro.C0, ombro.C1, ombro.Transform = cf(), cf(), cf() ombro.Name = "RightShoulder" ombro.Parent = mao
	local ombro2 = criarInst("Motor6D") ombro2.C0, ombro2.C1, ombro2.Transform = cf(), cf(), cf() ombro2.Name = "LeftShoulder" ombro2.Parent = mao2
	for _, o in { ombro, ombro2 } do o.C0, o.C1, o.Transform = cf(), cf(), cf() end
	local nova = criarInst("Folder") nova.Name = "JuntaNova" nova.Parent = m local jn = criarInst("AnimationConstraint") jn.Name = "LeftElbow" jn.Transform = cf() jn.Parent = nova
	local quadril = criarInst("Motor6D") quadril.C0, quadril.C1, quadril.Transform = cf(), cf(), cf() quadril.Name = "LeftHip" quadril.Parent = raiz
	local h = criarInst("Humanoid") h.Parent = m h.RigType = Enum.HumanoidRigType.R15
	m.PrimaryPart = raiz
	m.Parent = servico("Workspace")
	j.Character = m
	task.wait(0.1)
end
function metodos.ViewportPointToRay() return { Origin = v3(0, 50, 0), Direction = v3(0, -1, 0) } end
function metodos.GetMouseLocation() return v2(100, 100) end
function metodos.GetGuiInset() return v2(0, 36) end
function metodos.SetNetworkOwner(i) assert(noJogo(i), "SetNetworkOwner fora do workspace") end
function metodos.SetStateEnabled() end
function metodos.ChangeState(h, e) Sim.estadoCorpo = e.Name end
Sim.teclas = {}
function metodos.IsKeyDown(_, k) return Sim.teclas[k.Name] == true end
function metodos.GetFocusedTextBox() return nil end
function metodos.GetGroupsAsync(_, u) return Sim.grupos and Sim.grupos[u] or {} end
function metodos.Play() end
function metodos.MoveTo(i, p) dados[i].destino = p end
function metodos.PivotTo(m, alvo)
	local raiz = m.PrimaryPart
	local delta = alvo * raiz.CFrame:Inverse()
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame = delta * p.CFrame end end
	raiz.CFrame = alvo -- sem isto o erro de conta cresce até virar "nan" (o Roblox já cuida disso)
end
-- remotos: entrega direta, só com dados que o Roblox consegue transmitir
local function transmissivel(v)
	if rawtype(v) == "function" or rawtype(v) == "thread" then error("valor não transmissível") end
	if rawtype(v) == "table" and not v.__t then
		assert(getmetatable(v) == nil, "metatabela em remoto")
		local texto, num = false, false
		for k, x in v do if rawtype(k) == "string" then texto = true else num = true end transmissivel(x) end
		assert(not (texto and num), "tabela mista em remoto")
	end
end
function metodos.FireClient(i, j, ...)
	assert(j and j:IsA("Player"), "FireClient sem jogador")
	for _, a in { ... } do transmissivel(a) end
	Sim.ultimo = Sim.ultimo or {}
	if i.Name == "Aviso" then table.insert(Sim.avisos, (...)) end
	if i.Name == "Estado" then Sim.ultimo[j] = (...) end
	if j == Sim.local_ then i.OnClientEvent:Fire(...) end
end
function metodos.FireServer(i, ...) i.OnServerEvent:Fire(Sim.local_, ...) end

---------------------------------------------------------------- serviços
game = criarInst("DataModel")
Sim.fechar = {}
local servicos, salvos = {}, {}
local workspace
function servico(n)
	if not servicos[n] then servicos[n] = criarInst(n) servicos[n].Parent = game end
	return servicos[n]
end
function metodos.IsLoaded() return true end
function metodos.GetServerTimeNow() return 1000 + Sim.tempo end
function metodos.GetService(_, n) return servico(n) end
function metodos.BindToClose(_, f) table.insert(Sim.fechar, f) end
workspace = servico("Workspace")
criarInst("Terrain").Parent = workspace
local camera = criarInst("Camera") camera.Parent = workspace workspace.CurrentCamera = camera
function metodos.GetPlayers() local r = {} for _, c in servico("Players"):GetChildren() do if c:IsA("Player") then table.insert(r, c) end end return r end
function metodos.GetPlayerByUserId(i, id) for _, j in dados[i].filhos do if j.UserId == id then return j end end return nil end
Sim.emitidas = {} -- as prévias desenham isto
function metodos.Emit(e, n) assert(n >= 1) if #Sim.emitidas < 5000 then table.insert(Sim.emitidas, { e, n }) end end
Sim.voxels = 0
function metodos.Clear() Sim.voxels = 0 end
function metodos.SetMaterialColor(_, m, c) assert(m and m.Name and c) end
function metodos.FillBlock(_, a, b, m) assert(a.__t == "CFrame" and b.X and m.Name) end
function metodos.WriteVoxelChannels(t, r, v, k)
	assert(#k.LiquidOccupancy == #k.SolidOccupancy and #k.LiquidOccupancy[1] == #k.SolidOccupancy[1] and #k.LiquidOccupancy[1][1] == #k.SolidOccupancy[1][1], "água do tamanho errado")
	for a, x in k.LiquidOccupancy do for b, y in x do for c, o in y do
		assert(o >= 0 and o <= 1 and k.SolidOccupancy[a][b][c] >= 0 and k.SolidOccupancy[a][b][c] <= 1, "ocupação fora de 0 a 1")
		if o > 0 then Sim.agua = (Sim.agua or 0) + 1 end
	end end end
	metodos.WriteVoxels(t, r, v, k.SolidMaterial, k.SolidOccupancy)
end
function metodos.WriteVoxels(_, r, v, mats, ocup)
	assert(v == 4, "resolução")
	local a, b = r[1], r[2]
	local nx, ny, nz = (b.X - a.X) / 4, (b.Y - a.Y) / 4, (b.Z - a.Z) / 4
	assert(a.X % 4 == 0 and a.Y % 4 == 0 and a.Z % 4 == 0, "região fora da grade")
	assert(#mats == nx and #ocup == nx and #mats[1] == ny and #ocup[nx] == ny and #mats[nx][ny] == nz and #ocup[1][1] == nz, "tamanho dos voxels")
	Sim.voxels += nx * ny * nz
end
function metodos.GetPivot(m) return m.PrimaryPart.CFrame end
function metodos.BulkMoveTo(_, ps, cs) assert(#ps == #cs) for k, p in ps do assert(cs[k].__t == "CFrame") p.CFrame = cs[k] end end
function metodos.RegisterCollisionGroup() end
function metodos.CollisionGroupSetCollidable() end
function metodos.IsStudio() return Sim.studio == true end
Sim.comprados, Sim.janelas = {}, {}
function metodos.UserOwnsGamePassAsync(_, u, id) assert(u and id > 0) if (Sim.falhasLoja or 0) > 0 then Sim.falhasLoja -= 1 error("loja fora do ar") end return Sim.comprados[id] == true end
function metodos.PromptGamePassPurchase(_, j, id) assert(j:IsA("Player") and id > 0) table.insert(Sim.janelas, id) end
function metodos.GetProductInfoAsync(_, id) return { PriceInRobux = id } end
function metodos.SetCoreGuiEnabled() end
function metodos.AddTag(_, i, t) dados[i].tags[t] = true if noJogo(i) then marcar(i, true) end end
function metodos.GetTagged(_, t) local r = {} for i in marcas[t] or {} do table.insert(r, i) end return r end
function metodos.GetInstanceAddedSignal(_, t) t ..= "+" sinaisMarca[t] = sinaisMarca[t] or sinal() return sinaisMarca[t] end
function metodos.GetInstanceRemovedSignal(_, t) t ..= "-" sinaisMarca[t] = sinaisMarca[t] or sinal() return sinaisMarca[t] end
function metodos.AddItem(_, i, t) task.delay(t, function() i:Destroy() end) end
function metodos.Create(_, i, _, metas) for k in metas do assert(temProp(dados[i].classe, k), "tween " .. k) end return { Play = function() for k, v in metas do i[k] = v end end } end
function metodos.BindToRenderStep(_, _, _, f) servico("RunService").RenderStepped:Connect(f) end
function metodos.GetDataStore()
	return {
		GetAsync = function(_, k) if Sim.falharDados then error("DataStore fora do ar") end return salvos[k] end,
		UpdateAsync = function(_, k, f) transmissivel(f(salvos[k])) salvos[k] = f(salvos[k]) end,
	}
end
Sim.salvos, Sim.game, Sim.workspace, Sim.servico, Sim.criarInst = salvos, game, workspace, servico, criarInst
servico("UserInputService").TouchEnabled = false

---------------------------------------------------------------- passo de simulação
local dt = 1 / 30
function Sim.passar(segundos, aCadaPasso)
	local fim = Sim.tempo + segundos
	while Sim.tempo < fim do
		Sim.tempo += dt
		local prontos, resto = {}, {}
		for _, f in fila do table.insert(if f.t <= Sim.tempo then prontos else resto, f) end
		fila = resto
		table.sort(prontos, function(a, b) return a.t < b.t end)
		for _, f in prontos do rodar(f.co, table.unpack(f.args)) end
		servico("RunService").PreSimulation:Fire(dt)
		servico("RunService").Heartbeat:Fire(dt)
		servico("RunService").RenderStepped:Fire(dt)
		if aCadaPasso then aCadaPasso() end
	end
end

Sim.ambiente = {
	game = game, workspace = workspace, Vector3 = Vector3, Vector2 = Vector2, CFrame = CFrame, Color3 = Color3, UDim2 = UDim2, UDim = simples("UDim"),
	Enum = Enum, Random = Random, task = task, os = os, Instance = { new = function(c, p) local i = criarInst(c) if p then i.Parent = p end return i end },
	Font = { new = function(f, w) return { Family = f, Weight = w } end }, ColorSequenceKeypoint = simples("ColorSequenceKeypoint"),
	ColorSequence = simples("ColorSequence"), NumberSequence = simples("NumberSequence"), NumberSequenceKeypoint = simples("NumberSequenceKeypoint"),
	NumberRange = { new = function(a, b) return { __t = "NumberRange", a, b, Min = a, Max = b or a } end }, TweenInfo = simples("TweenInfo"), Region3 = simples("Region3"),
	warn = function(...) local t = table.concat({ ... }, " ", 1, 1) .. " " .. tostring((select(2, ...))) if not Sim.falharDados then error("warn: " .. t, 0) end end,
}
