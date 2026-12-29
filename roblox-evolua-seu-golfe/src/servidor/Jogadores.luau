-- JOGADORES: treino, tacadas, evolução do taco e da bola, biomas e renascimento.
-- O cliente só diz a direção e a força da barra; quem decide se entrou no buraco é o servidor.
local Players = game:GetService("Players")
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Opcoes = require(Compartilhado.Opcoes)
local Formulas = require(Compartilhado.Formulas)
local Eventos = require(Compartilhado.Eventos)
local Festa = require(script.Parent.Festa)
local Modelos = require(Compartilhado.Modelos)
local Remotos = require(script.Parent.Remotos)
local Mundos = require(script.Parent.Mundos)
local Dados = require(script.Parent.Dados)
local Loja = require(Compartilhado.Loja)
local Vendas = require(script.Parent.Vendas)
local Poderes = require(Compartilhado.Poderes)
local Dono = require(script.Parent.Dono)
local Jogadores = {}

Jogadores.sessoes = {} :: { [Player]: any }
-- os dados como o jogo enxerga: iguais aos salvos, a não ser com os poderes do dono ligados
local function ver(sessao: any): any
	return Poderes.aplicar(sessao.dados, sessao.poderes)
end
-- item que aparece no jogo: primeiro o que está em teste, depois o escolhido na Coleção
local function aparencia(sessao: any, campo: string): number
	local d = ver(sessao)
	local n = sessao.teste[campo] or Formulas.visual(d, campo)
	local skin = campo == "taco" and Loja.skin(n)
	if skin and not sessao.teste.taco and not d.passes[skin.id] then
		return d.taco -- a skin salva só aparece com a compra confirmada
	end
	return n
end
local pastaBolas = Instance.new("Folder")
pastaBolas.Name = "Bolas"
pastaBolas.Parent = workspace

function Jogadores.enviarEstado(sessao: any)
	sessao.sujo = false
	local d = ver(sessao)
	local j: Player = sessao.jogador
	local copia = table.clone(d)
	copia.vaga = sessao.vaga
	copia.visual = { taco = aparencia(sessao, "taco"), bola = aparencia(sessao, "bola"), halter = aparencia(sessao, "halter") }
	copia.teste = table.clone(sessao.teste)
	if sessao.dono then -- só o dono recebe o painel de poderes
		copia.dono, copia.poderes = true, table.clone(sessao.poderes)
	end
	Remotos.Estado:FireClient(j, copia)
	local corpo = j.Character
	if corpo then
		corpo:SetAttribute("Nivel", Formulas.nivel(d)) -- os braços crescem com o nível
	end
	if sessao.placaNivel then
		sessao.placaNivel.Text = "NÍVEL " .. Formulas.nivel(d)
	end
	local placar = j:FindFirstChild("leaderstats")
	if placar then
		(placar:FindFirstChild("Dinheiro") :: StringValue).Value = "$" .. Formulas.curto(d.dinheiro);
		(placar:FindFirstChild("Força") :: StringValue).Value = Formulas.curto(d.forca);
		(placar:FindFirstChild("Buracos") :: IntValue).Value = d.buracos
	end
end

---------------------------------------------------------------- MODELOS
-- bola esperando na saída, com o dinheiro por segundo em cima
local function atualizarBola(sessao: any)
	if sessao.bola then
		sessao.bola:Destroy()
	end
	local d = sessao.dados
	local n = aparencia(sessao, "bola")
	local info = Config.bolas[n]
	local m = Modelos.bola(n)
	Modelos.contornar(m, info.aura)
	m:SetAttribute("Dono", sessao.jogador.UserId)
	m:PivotTo(CFrame.new(Config.tee(d.bioma, sessao.vaga) + Vector3.new(0, 0.9 + info.raio, 0)))
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(4.5, 1.2)
	g.StudsOffsetWorldSpace = Vector3.new(0, info.raio + 1.4, 0)
	g.MaxDistance = 90
	g.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = "$" .. Formulas.curto(Formulas.renda(ver(sessao))) .. "/s"
	t.TextColor3 = Color3.fromRGB(120, 255, 90)
	t.TextScaled = true
	t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	Instance.new("UIStroke", t).Thickness = 2.5
	t.Parent = g
	g.Parent = m.PrimaryPart
	m.Parent = pastaBolas
	sessao.bola = m
end

-- a placa com o nome do dono e a vitrine com o taco e o halter dele, ao lado da bola
local pastaPlacas = Instance.new("Folder")
pastaPlacas.Name = "Placas"
pastaPlacas.Parent = workspace
local function peca(pai: Instance, tam: Vector3, cf: CFrame, cor: Color3, material: Enum.Material?, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Size, p.CFrame, p.Color, p.Material, p.Shape = tam, cf, cor, material or Enum.Material.SmoothPlastic, forma or Enum.PartType.Block
	p.Parent = pai
	return p
end
local function escrever(pai: Instance, texto: string, y: number, alto: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Position, t.Size, t.BackgroundTransparency = UDim2.fromScale(0.04, y), UDim2.fromScale(0.92, alto), 1
	t.Text, t.TextColor3, t.TextScaled = texto, cor, true
	t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	Instance.new("UIStroke", t).Thickness = 5
	t.Parent = pai
	return t
end
local function montarPlaca(sessao: any)
	if sessao.placa then
		sessao.placa:Destroy()
	end
	local cor = Config.coresPistas[sessao.vaga]
	local tee = Config.tee(sessao.dados.bioma, sessao.vaga)
	local m = Instance.new("Model")
	m.Name = "Placa" .. sessao.vaga
	-- placa virada para quem está na bola
	local cf = CFrame.lookAt(tee + Vector3.new(-23, 8, -9), tee + Vector3.new(0, 8, 9))
	for _, l in { -1, 1 } do
		peca(m, Vector3.new(0.9, 9.5, 0.9), cf * CFrame.new(l * 7.5, -4.75, 0.3), Color3.fromRGB(118, 84, 56), Enum.Material.Wood)
		peca(m, Vector3.new(1.1, 1.1, 1.1), cf * CFrame.new(l * 8.6, 4.4, 0), Color3.fromRGB(255, 226, 170), Enum.Material.Neon, Enum.PartType.Ball)
	end
	peca(m, Vector3.new(18, 8, 0.7), cf * CFrame.new(0, 0, 0.35), Color3.fromRGB(140, 98, 64), Enum.Material.WoodPlanks)
	local tela = peca(m, Vector3.new(16.8, 6.8, 0.4), cf, cor:Lerp(Color3.fromRGB(28, 34, 44), 0.8))
	local g = Instance.new("SurfaceGui")
	g.Face, g.LightInfluence, g.CanvasSize = Enum.NormalId.Front, 0, Vector2.new(840, 340)
	escrever(g, "PISTA DE", 0.06, 0.24, cor:Lerp(Color3.new(1, 1, 1), 0.35))
	escrever(g, sessao.jogador.DisplayName, 0.3, 0.38, Color3.new(1, 1, 1))
	sessao.placaNivel = escrever(g, "", 0.7, 0.24, Color3.fromRGB(255, 225, 90))
	g.Parent = tela
	-- vitrine: taco em pé e halter, cada um no seu pedestal
	for k, campo in { "taco", "halter" } do
		local base = CFrame.new(tee + Vector3.new(21, 0, 4 - k * 9))
		local n = aparencia(sessao, campo)
		local info = if campo == "taco" then Config.taco(n) else Config.halteres[n]
		for q = 0, 2 do
			peca(m, Vector3.new(if q == 0 then 2.3 else 0.9, 6.4 - q * 0.9, 6.4 - q * 0.9), base * CFrame.new(0, if q == 0 then -0.25 else 0.45 + q * 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2), if q == 1 then Color3.fromRGB(112, 80, 54) else Color3.fromRGB(206, 200, 190), if q == 1 then Enum.Material.Wood else Enum.Material.Limestone, Enum.PartType.Cylinder)
		end
		peca(m, Vector3.new(0.12, 4, 4), base * CFrame.new(0, 2.76, 0) * CFrame.Angles(0, 0, math.pi / 2), info.aura, Enum.Material.Neon, Enum.PartType.Cylinder)
		local modelo: Model
		if campo == "taco" then
			modelo = Modelos.taco(n, false, true)
			modelo:PivotTo(base * CFrame.new(0, 5.4, 0) * CFrame.Angles(0, -0.9, 0) * CFrame.Angles(math.pi, 0, 0) * (modelo.PrimaryPart :: BasePart).CFrame.Rotation)
		else
			modelo = Modelos.halter(n, false, true)
			modelo:PivotTo(base * CFrame.new(0, 5, 0) * CFrame.Angles(0, 0.9, 0) * (modelo.PrimaryPart :: BasePart).CFrame.Rotation)
		end
		modelo:SetAttribute("Palco", base * CFrame.new(0, 5.2, 0)) -- gira e flutua (veja Encanto)
		modelo.Parent = m
	end
	m.Parent = pastaPlacas
	sessao.placa = m
end

local function equipar(sessao: any)
	montarPlaca(sessao)
	for _, m in sessao.equipado or {} do
		m:Destroy()
	end
	sessao.equipado = {}
	local corpo = sessao.jogador.Character
	local mao = corpo and (corpo:FindFirstChild("RightHand") or corpo:FindFirstChild("Right Arm")) :: BasePart?
	if not corpo or not mao then
		return
	end
	local m = Modelos.taco(aparencia(sessao, "taco"), true)
	local solda = Instance.new("Weld")
	solda.Name = "Punho"
	solda.Part0 = mao
	solda.Part1 = m.PrimaryPart
	solda.C1 = (m.PrimaryPart :: BasePart).CFrame:Inverse() -- o punho do modelo já nasce girado
	-- na mão do R15 ou na ponta do braço do R6, com a cabeça do taco para a frente
	solda.C0 = CFrame.new(0, if mao.Name == "RightHand" then -0.15 else -0.95, 0) * CFrame.Angles(Config.PUNHO, 0, 0)
	solda.Parent = m.PrimaryPart
	Modelos.contornar(m, Config.taco(aparencia(sessao, "taco")).aura)
	m.Name = "Taco"
	m.Parent = corpo
	table.insert(sessao.equipado, m)
	corpo:SetAttribute("Halter", aparencia(sessao, "halter"))
	corpo:SetAttribute("Taco", aparencia(sessao, "taco"))
	corpo:SetAttribute("Nivel", Formulas.nivel(ver(sessao)))
	-- um halter em cada mão; o cliente só mostra durante o treino
	for lado, partes in { Direita = { "RightHand", "Right Arm" }, Esquerda = { "LeftHand", "Left Arm" } } do
		local palma = (corpo:FindFirstChild(partes[1]) or corpo:FindFirstChild(partes[2])) :: BasePart?
		if palma then
			local h = Modelos.halter(aparencia(sessao, "halter"), true)
			local s = Instance.new("Weld")
			s.Name = "Punho"
			s.Part0 = palma
			s.Part1 = h.PrimaryPart
			s.C1 = (h.PrimaryPart :: BasePart).CFrame:Inverse()
			s.C0 = CFrame.new(0, if palma.Name == partes[1] then -0.15 else -0.95, 0)
			s.Parent = h.PrimaryPart
			for _, p in h:GetDescendants() do
				if p:IsA("BasePart") then
					p.Transparency = 1
				elseif p:IsA("ParticleEmitter") or p:IsA("PointLight") then
					p.Enabled = false
				end
			end
			h.Name = "Halter" .. lado
			h.Parent = corpo
			table.insert(sessao.equipado, h)
		end
	end
end

-- velocidade, pulo e treino livre ficam no avatar
local function aplicarNoCorpo(sessao: any)
	local corpo = sessao.jogador.Character
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if not corpo or not hum then
		return
	end
	hum.WalkSpeed = if sessao.poderes.velocidade then Poderes.VELOCIDADE else Config.VELOCIDADE
	hum.UseJumpPower = false
	hum.JumpHeight = if sessao.poderes.pulo then Poderes.PULO else 7.2
	corpo:SetAttribute("TreinoLivre", sessao.poderes.treino == true)
end

function Jogadores.criarCorpo(sessao: any)
	local jogador: Player = sessao.jogador
	local ok, erro = pcall(function()
		jogador:LoadCharacterAsync()
	end)
	if Jogadores.sessoes[jogador] ~= sessao then
		return
	end
	local corpo = jogador.Character
	local hum = corpo and corpo:WaitForChild("Humanoid", 10) :: Humanoid?
	if not ok or not corpo or not hum then
		warn("[Jogadores] avatar não carregou", erro)
		task.delay(3, function()
			if Jogadores.sessoes[jogador] == sessao then
				Jogadores.criarCorpo(sessao)
			end
		end)
		return
	end
	task.wait() -- espera o Roblox terminar de posicionar o avatar
	aplicarNoCorpo(sessao)
	Jogadores.levarParaSaida(sessao)
	equipar(sessao)
	hum.Died:Connect(function()
		task.wait(2)
		if Jogadores.sessoes[jogador] == sessao and jogador.Character == corpo then
			Jogadores.criarCorpo(sessao)
		end
	end)
end

function Jogadores.levarParaSaida(sessao: any)
	Mundos.garantir(sessao.dados.bioma)
	local corpo = sessao.jogador.Character
	if corpo then
		corpo:PivotTo(CFrame.new(Config.tee(sessao.dados.bioma, sessao.vaga) + Vector3.new(0, 3.6, 7)))
	end
end

---------------------------------------------------------------- PEDIDOS DO JOGADOR (tudo é conferido aqui)
local acoes: { [string]: (any, any, any) -> () } = {}

local function numero(v: any, min: number, max: number): number?
	return if type(v) == "number" and v >= min and v <= max then v else nil
end

function acoes.treinar(sessao)
	local agora = os.clock()
	if agora < sessao.proximoTreino or agora < sessao.proximaTacada - 0.3 then
		return
	end
	local corpo = sessao.jogador.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not corpo or not raiz or not (sessao.poderes.treino or Config.naAcademia(sessao.dados.bioma, raiz.Position, 4, sessao.vaga)) then
		return -- fora da academia não dá para puxar o halter
	end
	sessao.proximoTreino = agora + Config.RECARGA_TREINO * 0.85 -- folga para a internet do jogador
	sessao.dados.forca += Formulas.treino(ver(sessao))
	sessao.sujo = true
	local feitas = ((corpo:GetAttribute("TreinoN") or 0) :: number) + 1
	corpo:SetAttribute("TreinoN", feitas)
	if feitas % Config.CIRCUITO == 0 then -- circuito completo: bônus e pose de campeão
		local bonus = Formulas.treino(ver(sessao)) * Config.BONUS_CIRCUITO
		sessao.dados.forca += bonus
		sessao.proximoTreino = agora + 2.5
		for outro, s in Jogadores.sessoes do
			if s.dados.bioma == sessao.dados.bioma then
				Remotos.Efeito:FireClient(outro, "circuito", raiz.Position, { dono = sessao.jogador.UserId, bonus = bonus, halter = aparencia(sessao, "halter") })
			end
		end
	end
end

-- pegou uma estrela ou um cristal do evento: confere se ele já caiu, se está perto e se é a primeira vez
function acoes.pegar(sessao, k)
	local e = Eventos.agora(1)
	local corpo = sessao.jogador.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not e or not e.info.cai or not raiz or type(k) ~= "number" or k % 1 ~= 0 or k < 1 or k > Eventos.COISAS then
		return
	end
	if sessao.pegoEm ~= e.semente then
		sessao.pegoEm, sessao.pegos = e.semente, {}
	end
	local i = sessao.dados.bioma
	local pos, quando = Eventos.coisa(e.semente, sessao.vaga, k, Config.biomas[i].longe)
	local longe = ((raiz.Position - Config.tee(i, sessao.vaga) - pos) * Vector3.new(1, 0, 1)).Magnitude
	if sessao.pegos[k] or workspace:GetServerTimeNow() - e.inicio < quando - 1 or longe > 14 then
		return
	end
	sessao.pegos[k] = true
	local v = ver(sessao)
	local ganho
	if e.info.cai == "estrela" then
		ganho = math.max(5, math.floor(Formulas.premioBuraco(v, i, 1) * 0.4))
		sessao.dados.dinheiro += ganho
	else
		ganho = Formulas.treino(v) * 5
		sessao.dados.forca += ganho
	end
	sessao.sujo = true
	Remotos.Efeito:FireClient(sessao.jogador, "pegou", nil, { cai = e.info.cai, ganho = ganho })
end
-- só o dono começa um evento na hora que quiser
function acoes.evento(sessao, id)
	if sessao.dono and Eventos.achar(id) then
		Festa.comecar(id)
	end
end

function acoes.tacada(sessao, valor)
	local d = sessao.dados
	local agora = os.clock()
	if type(valor) ~= "table" or agora < sessao.proximaTacada then
		return
	end
	local graus, forca = numero(valor.graus, -Config.ANGULO, Config.ANGULO), numero(valor.forca, 0, 1)
	if not graus or not forca then
		return
	end
	local i, vaga = d.bioma, sessao.vaga
	local v = ver(sessao)
	local queda = Formulas.queda(v, i, vaga, graus, forca)
	if sessao.poderes.mira then
		queda = Config.buraco(i, vaga, 3)
	end
	local distancia = (queda - Config.tee(i, vaga)).Magnitude
	local k, perfeito = Formulas.acerto(v, i, vaga, queda)
	local duracao = Formulas.duracaoVoo(distancia)
	sessao.proximaTacada = agora + duracao + 0.6
	local corpo = sessao.jogador.Character
	if corpo then
		corpo:SetAttribute("TacadaN", ((corpo:GetAttribute("TacadaN") or 0) :: number) + 1)
	end
	local premio = if k then Formulas.premioBuraco(v, i, k) * (if perfeito then 2 else 1) else Formulas.premioErro(v, i)
	-- quem está no mesmo bioma vê a bola voar
	for outro, s in Jogadores.sessoes do
		if s.dados.bioma == i then
			Remotos.Efeito:FireClient(outro, "voo", queda, { dono = sessao.jogador.UserId, bola = aparencia(sessao, "bola"), inicio = Config.tee(i, vaga), duracao = duracao, buraco = k or 0, bioma = i, vaga = vaga, perfeito = perfeito, premio = premio, metros = math.floor(distancia / Config.biomas[i].escala) })
		end
	end
	task.delay(duracao, function()
		if Jogadores.sessoes[sessao.jogador] ~= sessao then
			return
		end
		d.dinheiro += premio
		if k then
			d.buracos += 1
			if k == 3 and d.liberado == i then
				d.liberado = i + 1
				local novo = Config.biomas[i + 1]
				Remotos.avisar(sessao.jogador, if novo then "Bioma novo liberado: " .. novo.nome .. "!" else "Você zerou todos os biomas! Agora pode RENASCER!", "novo")
			end
		end
		Jogadores.enviarEstado(sessao)
	end)
end

local function evoluir(sessao: any, campo: string, lista: { any })
	local d, v = sessao.dados, ver(sessao)
	local proximo = lista[v[campo] + 1]
	if not proximo then
		return
	end
	if v.dinheiro < proximo.preco then
		Remotos.avisar(sessao.jogador, "Faltam $" .. Formulas.curto(proximo.preco - d.dinheiro) .. " para evoluir.", "erro")
		return
	end
	if not sessao.poderes.dinheiro then
		d.dinheiro -= proximo.preco
	end
	d[campo] += 1
	sessao.teste[campo] = nil
	if not (d.visual[campo] and d.visual[campo] > Loja.PRIMEIRA) then -- a skin comprada continua na mão
		d.visual[campo] = nil -- mostra logo o item novo
	end
	if campo == "bola" then
		atualizarBola(sessao)
	else
		equipar(sessao)
	end
	Remotos.Efeito:FireClient(sessao.jogador, "evoluiu", Config.tee(d.bioma, sessao.vaga), { campo = campo, n = d[campo] })
	Jogadores.enviarEstado(sessao)
end
function acoes.evoluirTaco(sessao)
	evoluir(sessao, "taco", Config.tacos)
end
function acoes.evoluirHalter(sessao)
	evoluir(sessao, "halter", Config.halteres)
end
function acoes.evoluirBola(sessao)
	evoluir(sessao, "bola", Config.bolas)
end

-- COLEÇÃO: usa a aparência de qualquer item que já é seu, ou testa um que ainda não é.
-- O teste dura 2 minutos; no Studio e para o dono do jogo, não acaba. A força não muda.
local LISTAS = { taco = Config.tacos, bola = Config.bolas, halter = Config.halteres }
local function trocarVisual(sessao: any, campo: string)
	if campo == "bola" then
		atualizarBola(sessao)
	else
		equipar(sessao)
	end
	Jogadores.enviarEstado(sessao)
end
function acoes.visual(sessao, valor)
	if type(valor) ~= "table" or os.clock() < sessao.proximaTacada then
		return
	end
	local campo, n = valor.campo, valor.n
	if type(campo) ~= "string" or not LISTAS[campo] or type(n) ~= "number" then
		return
	end
	local skin = campo == "taco" and Loja.skin(n)
	local item = skin or LISTAS[campo][n]
	if not item then
		return
	end
	local d, v = sessao.dados, ver(sessao)
	if (skin and v.passes[skin.id]) or (not skin and n <= v[campo]) then
		sessao.teste[campo] = nil
		d.visual[campo] = if n ~= v[campo] then n else nil
	else
		sessao.teste[campo] = n
		local livre = sessao.dono
		Remotos.avisar(sessao.jogador, "Testando: " .. item.nome .. (if livre then "!" else " por 2 minutos!"), "novo")
		if not livre then
			local ficha = {}
			sessao.fichas = sessao.fichas or {}
			sessao.fichas[campo] = ficha
			task.delay(120, function()
				if Jogadores.sessoes[sessao.jogador] == sessao and sessao.fichas[campo] == ficha and sessao.teste[campo] == n then
					while os.clock() < sessao.proximaTacada do
						task.wait(0.5) -- não troca no meio da tacada
					end
					sessao.teste[campo] = nil
					trocarVisual(sessao, campo)
				end
			end)
		end
	end
	trocarVisual(sessao, campo)
end

function acoes.melhorar(sessao, id)
	local d, v = sessao.dados, ver(sessao)
	if type(id) ~= "string" or not Config.melhorias[id] then
		return
	end
	local preco = Formulas.precoMelhoria(v, id)
	if not preco then
		return
	end
	if v.dinheiro < preco then
		Remotos.avisar(sessao.jogador, "Faltam $" .. Formulas.curto(preco - d.dinheiro) .. " para melhorar.", "erro")
		return
	end
	if not sessao.poderes.dinheiro then
		d.dinheiro -= preco
	end
	d.melhorias[id] += 1
	Jogadores.enviarEstado(sessao)
end

function acoes.viajar(sessao, i)
	local d = sessao.dados
	-- não troca de bioma com a bola no ar
	if type(i) ~= "number" or not Config.biomas[i] or os.clock() < sessao.proximaTacada - 0.5 then
		return
	end
	if i > ver(sessao).liberado then
		Remotos.avisar(sessao.jogador, "Acerte o buraco DOURADO de " .. Config.biomas[i - 1].nome .. " para liberar.", "erro")
		return
	end
	d.bioma = i
	Jogadores.levarParaSaida(sessao)
	atualizarBola(sessao)
	montarPlaca(sessao)
	Jogadores.enviarEstado(sessao)
	Remotos.avisar(sessao.jogador, Config.biomas[i].nome, "novo")
end

function acoes.academia(sessao)
	local corpo = sessao.jogador.Character
	if corpo and os.clock() >= sessao.proximaTacada then
		corpo:PivotTo(CFrame.new(Config.tee(sessao.dados.bioma, sessao.vaga) + Config.ACADEMIA + Vector3.new(0, 3.8, -4)))
	end
end
function acoes.saida(sessao)
	Jogadores.levarParaSaida(sessao)
end

function acoes.renascer(sessao)
	local d = sessao.dados
	if not Formulas.podeRenascer(d) or os.clock() < sessao.proximaTacada then
		return
	end
	local novo = Dados.novo()
	novo.renascimentos = d.renascimentos + 1
	novo.buracos = d.buracos
	novo.tutorial = d.tutorial
	novo.passes = d.passes
	novo.opcoes = d.opcoes
	if d.visual.taco and d.visual.taco > Loja.PRIMEIRA then
		novo.visual.taco = d.visual.taco
	end
	sessao.teste = {}
	sessao.dados = novo
	Jogadores.levarParaSaida(sessao)
	atualizarBola(sessao)
	equipar(sessao)
	Jogadores.enviarEstado(sessao)
	Remotos.avisar(sessao.jogador, "Você renasceu! Dinheiro e treino x" .. Formulas.bonusRenascer(novo), "novo")
end
function acoes.tutorial(sessao, passo)
	local d = sessao.dados
	if passo == 1 and d.tutorial == 0 and d.buracos > 0 then
		d.tutorial = 1
		d.dinheiro += Config.PRESENTE_TUTORIAL
	elseif passo == 2 then
		d.tutorial = 2
	else
		return
	end
	Jogadores.enviarEstado(sessao)
end
-- escolhas da tela de opções: só guarda; o aparelho do jogador já aplicou
function acoes.opcao(sessao, valor)
	local n = type(valor) == "table" and Opcoes.conferir(valor.id, valor.n)
	if n then
		sessao.dados.opcoes[valor.id] = n
	end
end
-- LOJA COM ROBUX
function acoes.comprar(sessao, id)
	if type(id) ~= "string" or not Loja.IDS[id] or ver(sessao).passes[id] or os.clock() < (sessao.proximaCompra or 0) then
		return
	end
	sessao.proximaCompra = os.clock() + 1.5
	Vendas.comprar(sessao.jogador, id)
end
function Vendas.aoGanhar(jogador: Player, id: string, agora: boolean)
	local sessao = Jogadores.sessoes[jogador]
	if not sessao or sessao.dados.passes[id] then
		return
	end
	sessao.dados.passes[id] = true
	for k, skin in Loja.skins do
		if skin.id == id and agora then
			while os.clock() < sessao.proximaTacada do
				task.wait(0.2) -- não troca o taco no meio da tacada
			end
			sessao.teste.taco, sessao.dados.visual.taco = nil, Loja.PRIMEIRA + k
		end
	end
	if Jogadores.sessoes[jogador] ~= sessao then
		return
	end
	equipar(sessao)
	Jogadores.enviarEstado(sessao)
	if agora then
		Remotos.avisar(jogador, "Obrigado pela compra! Já está valendo!", "novo")
	end
end

-- PAINEL DO DONO: liga e desliga os poderes. Pedido de qualquer outra pessoa é ignorado.
function acoes.poder(sessao, valor)
	if not sessao.dono or type(valor) ~= "table" or type(valor.ligar) ~= "boolean" or os.clock() < sessao.proximaTacada then
		return
	end
	local antes = ver(sessao)
	if valor.id == "todos" then
		for _, p in Poderes.lista do
			sessao.poderes[p.id] = valor.ligar or nil
		end
	elseif Poderes.existe(valor.id) then
		sessao.poderes[valor.id] = valor.ligar or nil
	else
		return
	end
	local d, v = sessao.dados, ver(sessao)
	aplicarNoCorpo(sessao)
	if v.taco ~= antes.taco then -- mudou o "tudo liberado"
		for _, campo in { "taco", "bola", "halter" } do
			local n = d.visual[campo]
			if n and n >= v[campo] and n <= Loja.PRIMEIRA then
				d.visual[campo] = nil -- item que só existia com o poder
			end
		end
		if d.bioma > v.liberado then
			d.bioma = v.liberado
			Jogadores.levarParaSaida(sessao)
		end
		atualizarBola(sessao)
		equipar(sessao)
	end
	Jogadores.enviarEstado(sessao)
end
Jogadores.acoes = acoes

---------------------------------------------------------------- ENTRAR E SAIR
function Jogadores.entrar(jogador: Player)
	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"
	for nome, classe in { ["Dinheiro"] = "StringValue", ["Força"] = "StringValue", ["Buracos"] = "IntValue" } do
		local v: any = Instance.new(classe :: any)
		v.Name = nome
		v.Parent = placar
	end
	placar.Parent = jogador
	local dados, seguro = Dados.carregar(jogador)
	if jogador.Parent ~= Players then
		return -- saiu enquanto carregava
	end
	local usadas = {}
	for _, s in Jogadores.sessoes do
		usadas[s.vaga] = true
	end
	local vaga = 1
	while usadas[vaga] and vaga < Config.VAGAS do
		vaga += 1
	end
	local sessao = { jogador = jogador, dados = dados, seguro = seguro, vaga = vaga, pedidos = 0, proximoTreino = 0, proximaTacada = 0, teste = {}, poderes = {}, dono = false }
	Jogadores.sessoes[jogador] = sessao
	Mundos.garantir(dados.bioma)
	atualizarBola(sessao)
	Jogadores.enviarEstado(sessao)
	Vendas.conferir(jogador)
	task.spawn(function() -- pode demorar um pouco quando o jogo é de um grupo
		if Dono.conferir(jogador) and Jogadores.sessoes[jogador] == sessao then
			sessao.dono = true
			Jogadores.enviarEstado(sessao)
		end
	end)
	Jogadores.criarCorpo(sessao)
	if not seguro then
		Remotos.avisar(jogador, "Seu progresso não será salvo nesta partida.", "erro")
	end
end

function Jogadores.sair(jogador: Player)
	local sessao = Jogadores.sessoes[jogador]
	if not sessao then
		return
	end
	Jogadores.sessoes[jogador] = nil
	if sessao.bola then
		sessao.bola:Destroy()
	end
	if sessao.placa then
		sessao.placa:Destroy()
	end
	Dados.salvar(jogador, sessao.dados, sessao.seguro)
end

-- 1x por segundo: a bola rende dinheiro sozinha
function Jogadores.pagarRenda()
	for _, sessao in Jogadores.sessoes do
		sessao.dados.dinheiro += Formulas.renda(ver(sessao))
		sessao.sujo = true
	end
end

function Jogadores.atualizar()
	for jogador, sessao in table.clone(Jogadores.sessoes) do
		if sessao.sujo then
			Jogadores.enviarEstado(sessao)
		end
		local corpo = jogador.Character
		local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
		if raiz then
			local p = raiz.Position - Config.centro(sessao.dados.bioma)
			if p.Y < -15 or p.Y > (if sessao.poderes.voar then 600 else 200) or math.abs(p.X) > Config.larguraBioma(sessao.dados.bioma) / 2 + 10 or p.Z > 75 or p.Z < -Config.biomas[sessao.dados.bioma].longe * 1.12 - 65 then
				Jogadores.levarParaSaida(sessao)
			end
		end
	end
end

return Jogadores
