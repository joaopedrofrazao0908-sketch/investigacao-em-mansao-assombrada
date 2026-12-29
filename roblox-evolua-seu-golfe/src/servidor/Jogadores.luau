-- JOGADORES: treino, tacadas, evolução do taco e da bola, biomas e renascimento.
-- O cliente só diz a direção e a força da barra; quem decide se entrou no buraco é o servidor.
local Players = game:GetService("Players")
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Formulas = require(Compartilhado.Formulas)
local Modelos = require(Compartilhado.Modelos)
local Remotos = require(script.Parent.Remotos)
local Dados = require(script.Parent.Dados)
local Jogadores = {}

Jogadores.sessoes = {} :: { [Player]: any }
-- item que aparece no jogo: primeiro o que está em teste, depois o escolhido na Coleção
local function aparencia(sessao: any, campo: string): number
	return sessao.teste[campo] or Formulas.visual(sessao.dados, campo)
end
local pastaBolas = Instance.new("Folder")
pastaBolas.Name = "Bolas"
pastaBolas.Parent = workspace

function Jogadores.enviarEstado(sessao: any)
	sessao.sujo = false
	local d = sessao.dados
	local j: Player = sessao.jogador
	local copia = table.clone(d)
	copia.vaga = sessao.vaga
	copia.visual = { taco = aparencia(sessao, "taco"), bola = aparencia(sessao, "bola"), halter = aparencia(sessao, "halter") }
	copia.teste = table.clone(sessao.teste)
	Remotos.Estado:FireClient(j, copia)
	local corpo = j.Character
	if corpo then
		corpo:SetAttribute("Nivel", Formulas.nivel(d)) -- os braços crescem com o nível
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
	g.Size = UDim2.fromScale(6, 1.6)
	g.StudsOffsetWorldSpace = Vector3.new(0, info.raio + 1.4, 0)
	g.MaxDistance = 90
	g.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = "$" .. Formulas.curto(Formulas.renda(d)) .. "/s"
	t.TextColor3 = Color3.fromRGB(120, 255, 90)
	t.TextScaled = true
	t.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
	Instance.new("UIStroke", t).Thickness = 2.5
	t.Parent = g
	g.Parent = m.PrimaryPart
	m.Parent = pastaBolas
	sessao.bola = m
end

local function equipar(sessao: any)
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
	solda.C0 = CFrame.new(0, if mao.Name == "RightHand" then -0.15 else -0.95, 0) * CFrame.Angles(math.rad(62), 0, 0)
	solda.Parent = m.PrimaryPart
	Modelos.contornar(m, Config.tacos[aparencia(sessao, "taco")].aura)
	m.Name = "Taco"
	m.Parent = corpo
	table.insert(sessao.equipado, m)
	corpo:SetAttribute("Halter", aparencia(sessao, "halter"))
	corpo:SetAttribute("Taco", aparencia(sessao, "taco"))
	corpo:SetAttribute("Nivel", Formulas.nivel(sessao.dados))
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
	hum.WalkSpeed = Config.VELOCIDADE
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
	if not corpo or not raiz or not Config.naAcademia(sessao.dados.bioma, raiz.Position, 4) then
		return -- fora da academia não dá para puxar o halter
	end
	sessao.proximoTreino = agora + Config.RECARGA_TREINO * 0.85 -- folga para a internet do jogador
	sessao.dados.forca += Formulas.treino(sessao.dados)
	sessao.sujo = true
	corpo:SetAttribute("TreinoN", ((corpo:GetAttribute("TreinoN") or 0) :: number) + 1)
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
	local queda = Formulas.queda(d, i, vaga, graus, forca)
	local distancia = (queda - Config.tee(i, vaga)).Magnitude
	local k, perfeito = Formulas.acerto(d, i, queda)
	local duracao = Formulas.duracaoVoo(distancia)
	sessao.proximaTacada = agora + duracao + 0.6
	local corpo = sessao.jogador.Character
	if corpo then
		corpo:SetAttribute("TacadaN", ((corpo:GetAttribute("TacadaN") or 0) :: number) + 1)
	end
	local premio = if k then Formulas.premioBuraco(d, i, k) * (if perfeito then 2 else 1) else Formulas.premioErro(d, i)
	-- quem está no mesmo bioma vê a bola voar
	for outro, s in Jogadores.sessoes do
		if s.dados.bioma == i then
			Remotos.Efeito:FireClient(outro, "voo", queda, { dono = sessao.jogador.UserId, bola = aparencia(sessao, "bola"), inicio = Config.tee(i, vaga), duracao = duracao, buraco = k or 0, bioma = i, perfeito = perfeito, premio = premio, metros = math.floor(distancia) })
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
	local d = sessao.dados
	local proximo = lista[d[campo] + 1]
	if not proximo then
		return
	end
	if d.dinheiro < proximo.preco then
		Remotos.avisar(sessao.jogador, "Faltam $" .. Formulas.curto(proximo.preco - d.dinheiro) .. " para evoluir.", "erro")
		return
	end
	d.dinheiro -= proximo.preco
	d[campo] += 1
	d.visual[campo], sessao.teste[campo] = nil, nil -- mostra logo o item novo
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
	if type(campo) ~= "string" or not LISTAS[campo] or type(n) ~= "number" or not LISTAS[campo][n] then
		return
	end
	local d = sessao.dados
	if n <= d[campo] then
		sessao.teste[campo] = nil
		d.visual[campo] = if n < d[campo] then n else nil
	else
		sessao.teste[campo] = n
		local livre = game:GetService("RunService"):IsStudio() or sessao.jogador.UserId == game.CreatorId
		Remotos.avisar(sessao.jogador, "Testando: " .. LISTAS[campo][n].nome .. (if livre then "!" else " por 2 minutos!"), "novo")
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
	local d = sessao.dados
	if type(id) ~= "string" or not Config.melhorias[id] then
		return
	end
	local preco = Formulas.precoMelhoria(d, id)
	if not preco then
		return
	end
	if d.dinheiro < preco then
		Remotos.avisar(sessao.jogador, "Faltam $" .. Formulas.curto(preco - d.dinheiro) .. " para melhorar.", "erro")
		return
	end
	d.dinheiro -= preco
	d.melhorias[id] += 1
	Jogadores.enviarEstado(sessao)
end

function acoes.viajar(sessao, i)
	local d = sessao.dados
	-- não troca de bioma com a bola no ar
	if type(i) ~= "number" or not Config.biomas[i] or os.clock() < sessao.proximaTacada - 0.5 then
		return
	end
	if i > d.liberado then
		Remotos.avisar(sessao.jogador, "Acerte o buraco DOURADO de " .. Config.biomas[i - 1].nome .. " para liberar.", "erro")
		return
	end
	d.bioma = i
	Jogadores.levarParaSaida(sessao)
	atualizarBola(sessao)
	Jogadores.enviarEstado(sessao)
	Remotos.avisar(sessao.jogador, Config.biomas[i].nome, "novo")
end

function acoes.academia(sessao)
	local corpo = sessao.jogador.Character
	if corpo and os.clock() >= sessao.proximaTacada then
		local x = (sessao.vaga - (Config.VAGAS + 1) / 2) * 3.6
		corpo:PivotTo(CFrame.new(Config.centro(sessao.dados.bioma) + Config.ACADEMIA + Vector3.new(x, 3.8, -3)) * CFrame.Angles(0, math.pi, 0))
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
	sessao.teste = {}
	sessao.dados = novo
	Jogadores.levarParaSaida(sessao)
	atualizarBola(sessao)
	equipar(sessao)
	Jogadores.enviarEstado(sessao)
	Remotos.avisar(sessao.jogador, "Você renasceu! Dinheiro e treino x" .. Formulas.bonusRenascer(novo), "novo")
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
	local sessao = { jogador = jogador, dados = dados, seguro = seguro, vaga = vaga, pedidos = 0, proximoTreino = 0, proximaTacada = 0, teste = {} }
	Jogadores.sessoes[jogador] = sessao
	atualizarBola(sessao)
	Jogadores.enviarEstado(sessao)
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
	Dados.salvar(jogador, sessao.dados, sessao.seguro)
end

-- 1x por segundo: a bola rende dinheiro sozinha
function Jogadores.pagarRenda()
	for _, sessao in Jogadores.sessoes do
		sessao.dados.dinheiro += Formulas.renda(sessao.dados)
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
			if p.Y < -15 or p.Y > 200 or math.abs(p.X) > Config.larguraBioma(sessao.dados.bioma) / 2 + 10 or p.Z > 75 or p.Z < -Config.biomas[sessao.dados.bioma].longe * 1.12 - 65 then
				Jogadores.levarParaSaida(sessao)
			end
		end
	end
end

return Jogadores
