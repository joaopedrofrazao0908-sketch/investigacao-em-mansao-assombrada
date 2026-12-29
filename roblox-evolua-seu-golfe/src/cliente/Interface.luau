-- INTERFACE: tudo que aparece na tela.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Compartilhado = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Modelos = require(Compartilhado:WaitForChild("Modelos"))
local Som = require(script.Parent:WaitForChild("Som"))
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Interface = {}
Interface.segurando = false

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local FUNDO, FUNDO2 = rgb(42, 36, 98), rgb(70, 60, 150)
local FONTE = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
local PRETO = rgb(12, 10, 24)
local CLARO, FRACO = rgb(255, 255, 255), rgb(200, 210, 255)
local VERDE, AZUL, ROXO, LARANJA = rgb(75, 230, 70), rgb(45, 165, 255), rgb(175, 75, 255), rgb(255, 140, 30)
local ROSA = rgb(255, 70, 160)
local OURO, VERMELHO, CINZA = rgb(255, 210, 50), rgb(255, 55, 100), rgb(125, 125, 155)
local ESQ = Enum.TextXAlignment.Left

local tela: ScreenGui
local estado: any
local enviar: (string, any?) -> ()
local ui: any = {}
local painelAberto: Frame?
local girando: { any } = {}
local autoTreino = false

local function novo(classe: string, pai: Instance?, props: any): any
	local i: any = Instance.new(classe :: any)
	for k, v in props do
		i[k] = v
	end
	if i:IsA("GuiObject") and props.BorderSizePixel == nil then
		i.BorderSizePixel = 0
	end
	i.Parent = pai
	return i
end

local function quadro(pai: Instance, pos: UDim2, tam: UDim2, cor: Color3, raio: number?): Frame
	local f = novo("Frame", pai, { Position = pos, Size = tam, BackgroundColor3 = cor })
	novo("UICorner", f, { CornerRadius = UDim.new(0, raio or 12) })
	return f
end

-- contorno preto grosso em volta das letras
local function tracar(t: Instance, grossura: number): UIStroke
	return novo("UIStroke", t, { Color = PRETO, Thickness = grossura, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, LineJoinMode = Enum.LineJoinMode.Round })
end

local function rotulo(pai: Instance, texto: string, pos: UDim2, tam: UDim2, tamanho: number, cor: Color3?, alinhar: Enum.TextXAlignment?): TextLabel
	local t = novo("TextLabel", pai, {
		Text = texto, Position = pos, Size = tam, TextSize = tamanho, TextColor3 = cor or CLARO, BackgroundTransparency = 1,
		FontFace = FONTE, TextXAlignment = alinhar or Enum.TextXAlignment.Center, TextWrapped = true,
	})
	tracar(t, math.clamp(tamanho * 0.09, 1.4, 6))
	return t
end

local function contorno(pai: Instance, cor: Color3, grossura: number): UIStroke
	return novo("UIStroke", pai, { Color = cor, Thickness = grossura, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function brilho(pai: Instance)
	novo("UIGradient", pai, { Rotation = 90, Color = ColorSequence.new(CLARO, rgb(195, 190, 215)) })
end

-- reflexo de vidro na metade de cima e um filete claro por dentro
local function reflexo(pai: Instance, raio: number)
	local r = quadro(pai, UDim2.fromOffset(4, 3), UDim2.new(1, -8, 0.42, 0), CLARO, raio)
	r.Name = "Reflexo"
	r.BackgroundTransparency = 0.8
	r.Active = false
end
-- faixa de luz que passa por cima do botão
local varreduras: { UIGradient } = {}
local function varredura(pai: Instance)
	local v = quadro(pai, UDim2.new(), UDim2.fromScale(1, 1), CLARO, 12)
	v.Active = false
	local g = novo("UIGradient", v, { Rotation = 20, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) })
	table.insert(varreduras, g)
end

local function botao(pai: Instance, texto: string, pos: UDim2, tam: UDim2, cor: Color3, tamanho: number, aoClicar: () -> ()): TextButton
	local b = novo("TextButton", pai, {
		Text = texto, Position = pos, Size = tam, BackgroundColor3 = cor, TextSize = tamanho, TextColor3 = CLARO,
		FontFace = FONTE, AutoButtonColor = true, TextWrapped = true,
	})
	novo("UICorner", b, { CornerRadius = UDim.new(0, 12) })
	contorno(b, PRETO, 4)
	tracar(b, math.clamp(tamanho * 0.09, 1.5, 4))
	brilho(b)
	reflexo(b, 9)
	local escala = novo("UIScale", b, {})
	b.Activated:Connect(function()
		-- apertãozinho
		escala.Scale = 0.9
		TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		aoClicar()
	end)
	return b
end

local function abrir(painel: Frame?)
	if painelAberto then
		painelAberto.Visible = false
	end
	painelAberto = if painel ~= painelAberto then painel else nil
	local p = painelAberto
	if p then
		p.Visible = true
		local e = p:FindFirstChildOfClass("UIScale") :: UIScale
		e.Scale = 0.75
		TweenService:Create(e, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	ui.escuro.Visible = p ~= nil
	TweenService:Create(ui.desfoque, TweenInfo.new(0.25), { Size = if p then 16 else 0 }):Play()
end

local function criarPainel(titulo: string, largura: number, altura: number, cor: Color3): (Frame, ScrollingFrame)
	local p = quadro(ui.escala, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(largura, altura), FUNDO, 20)
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Visible = false
	p.Active = true
	p.ZIndex = 5
	contorno(p, PRETO, 5)
	novo("UIScale", p, {})
	novo("UIGradient", p, { Rotation = 90, Color = ColorSequence.new(CLARO, rgb(150, 140, 215)) })
	local topo = quadro(p, UDim2.new(), UDim2.new(1, 0, 0, 52), cor, 20)
	brilho(topo)
	reflexo(topo, 16)
	rotulo(p, titulo, UDim2.fromOffset(20, 10), UDim2.new(1, -90, 0, 36), 28, nil, ESQ)
	botao(p, "X", UDim2.new(1, -52, 0, 10), UDim2.fromOffset(40, 36), VERMELHO, 22, function()
		abrir(nil)
	end)
	local rolagem = novo("ScrollingFrame", p, {
		Position = UDim2.fromOffset(14, 56), Size = UDim2.new(1, -28, 1, -68), BackgroundTransparency = 1,
		ScrollBarThickness = 8, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	})
	return p, rolagem
end

-- Modelo 3D girando dentro da tela
local function vitrine(pai: Instance, pos: UDim2, tam: UDim2): ViewportFrame
	return novo("ViewportFrame", pai, { Position = pos, Size = tam, BackgroundTransparency = 1, Ambient = rgb(165, 165, 180), LightColor = CLARO, LightDirection = Vector3.new(-0.4, -1, 0.7) })
end
local function mostrar(v: ViewportFrame, campo: string, n: number)
	for _, f in v:GetChildren() do
		if not f:IsA("UIScale") then
			f:Destroy()
		end
	end
	local m = if campo == "taco" then Modelos.taco(n) elseif campo == "halter" then Modelos.halter(n) else Modelos.bola(n)
	m.Parent = v
	local camera = novo("Camera", v, { FieldOfView = 34 })
	if campo == "taco" then
		-- mostra a cabeça do taco de perto
		local s = 0.9 + math.min(n, 15) * 0.055
		camera.CFrame = CFrame.lookAt(Vector3.new(6.2, -1, -4) * s, Vector3.new(0, -2.8, -0.3) * s)
	elseif campo == "halter" then
		camera.CFrame = CFrame.lookAt(Vector3.new(5.4, 2.2, -2.6) * (0.85 + math.min(n, 15) * 0.05), Vector3.zero)
	else
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 1.8, -7.6) * Config.bolas[n].raio, Vector3.zero)
	end
	v.CurrentCamera = camera
	for i = #girando, 1, -1 do
		if girando[i].v == v then
			table.remove(girando, i)
		end
	end
	if campo == "bola" then
		table.insert(girando, { v = v, m = m })
	end
end

---------------------------------------------------------------- CARTÕES DE EVOLUÇÃO (direita)
local function cartaoEvoluir(campo: string, titulo: string, y: number, acao: string)
	local f = quadro(ui.escala, UDim2.new(1, -14, 0, y), UDim2.fromOffset(236, 186), FUNDO, 18)
	f.AnchorPoint = Vector2.new(1, 0)
	f.BackgroundColor3 = if campo == "taco" then rgb(255, 120, 50) else rgb(70, 130, 255)
	contorno(f, PRETO, 4)
	brilho(f)
	reflexo(f, 14)
	local c: any = { campo = campo, quadro = f }
	rotulo(f, titulo, UDim2.fromOffset(10, 5), UDim2.new(1, -20, 0, 18), 14, OURO)
	-- brilho da aura atrás de cada modelo
	for nome, x in { luzAtual = 8, luzProximo = 134 } do
		local luz = quadro(f, UDim2.fromOffset(x, 24), UDim2.fromOffset(94, 80), CLARO, 16)
		c[nome] = novo("UIGradient", luz, { Rotation = 45, Transparency = NumberSequence.new(0.2, 0.7) })
	end
	c.atual = vitrine(f, UDim2.fromOffset(6, 22), UDim2.fromOffset(98, 84))
	c.seta = rotulo(f, ">", UDim2.fromOffset(104, 44), UDim2.fromOffset(28, 34), 30, OURO)
	c.proximo = vitrine(f, UDim2.fromOffset(132, 22), UDim2.fromOffset(98, 84))
	c.nome = rotulo(f, "", UDim2.fromOffset(6, 104), UDim2.new(1, -12, 0, 18), 15)
	c.bonus = rotulo(f, "", UDim2.fromOffset(6, 121), UDim2.new(1, -12, 0, 17), 13, FRACO)
	c.botao = botao(f, "", UDim2.new(0, 10, 1, -45), UDim2.new(1, -20, 0, 37), VERDE, 17, function()
		enviar(acao)
	end)
	c.botao.AnchorPoint, c.botao.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 1, -26) -- pulsa a partir do meio
	c.pulso = c.botao:FindFirstChildOfClass("UIScale")
	ui["evo_" .. campo] = c
end

local function atualizarEvoluir(campo: string, lista: { any })
	local c = ui["evo_" .. campo]
	local n = estado[campo]
	local atual, prox = lista[n], lista[n + 1]
	if c.n ~= n then
		c.n = n
		mostrar(c.atual, campo, n)
		c.luzAtual.Color = Modelos.corAura(atual)
		c.luzProximo.Color = Modelos.corAura(prox or atual)
		c.seta.Visible = prox ~= nil
		if prox then
			mostrar(c.proximo, campo, n + 1)
		else
			for _, f in c.proximo:GetChildren() do
				f:Destroy()
			end
		end
	end
	if prox then
		c.nome.Text = prox.nome
		c.bonus.Text = if campo == "taco" then "Tacada x" .. prox.poder else "Prêmio x" .. prox.dinheiro .. "   $" .. Formulas.curto(prox.renda) .. "/s"
		c.botao.Text = "EVOLUIR  $" .. Formulas.curto(prox.preco)
		c.pode = estado.dinheiro >= prox.preco
		c.botao.BackgroundColor3 = if c.pode then VERDE else CINZA
	else
		c.pode = false
		c.nome.Text, c.bonus.Text = atual.nome, "Forma máxima!"
		c.botao.Text, c.botao.BackgroundColor3 = "MÁXIMO", CINZA
	end
end

---------------------------------------------------------------- PAINÉIS
-- COLEÇÃO: todos os tacos, bolas e halteres, para usar ou testar
local ABAS = { { "bola", "⚪ Bolas", rgb(60, 140, 255) }, { "taco", "🏌️ Tacos", rgb(255, 120, 50) }, { "halter", "🏋️ Halteres", rgb(170, 70, 255) } }
local LISTAS: { [string]: { any } } = { taco = Config.tacos, bola = Config.bolas, halter = Config.halteres }
local cartoes: { any } = {}
local aba, vezAba = "", 0
local function atualizarColecao()
	if not estado then
		return
	end
	for n, c in cartoes do
		local usando = Formulas.visual(estado, aba) == n
		local meu = n <= estado[aba]
		c.botao.Text = if usando then (if meu then "USANDO" else "TESTANDO") elseif meu then "USAR" else "TESTAR"
		c.botao.BackgroundColor3 = if usando then rgb(170, 70, 255) elseif meu then VERDE else LARANJA
	end
end
local function abrirAba(campo: string)
	if aba == campo then
		return
	end
	aba = campo
	vezAba += 1
	local vez = vezAba
	for k, a in ABAS do
		ui.abas[k].BackgroundColor3 = if a[1] == campo then a[3] else CINZA
	end
	for _, f in ui.colecao:GetChildren() do
		f:Destroy()
	end
	for k = #girando, 1, -1 do
		if not girando[k].v.Parent then
			table.remove(girando, k)
		end
	end
	cartoes = {}
	ui.colecao.CanvasPosition = Vector2.new(0, 0)
	for n, info in LISTAS[campo] do
		local f = quadro(ui.colecao, UDim2.fromOffset((n - 1) % 4 * 178, (n - 1) // 4 * 206), UDim2.fromOffset(168, 196), FUNDO2, 14)
		contorno(f, info.aura:Lerp(PRETO, 0.25), 3)
		local luz = quadro(f, UDim2.fromOffset(6, 6), UDim2.new(1, -12, 0, 110), CLARO, 12)
		novo("UIGradient", luz, { Color = Modelos.corAura(info), Transparency = NumberSequence.new(0.35, 0.8), Rotation = 60 })
		cartoes[n] = { v = vitrine(f, UDim2.fromOffset(6, 6), UDim2.new(1, -12, 0, 110)) }
		rotulo(f, info.nome, UDim2.fromOffset(4, 118), UDim2.new(1, -8, 0, 32), 14)
		cartoes[n].botao = botao(f, "", UDim2.new(0, 12, 1, -42), UDim2.new(1, -24, 0, 34), VERDE, 16, function()
			enviar("visual", { campo = campo, n = n })
		end)
	end
	atualizarColecao()
	task.spawn(function()
		for n, c in cartoes do
			if vez ~= vezAba then
				return
			end
			mostrar(c.v, campo, n)
			task.wait()
		end
	end)
end
local function montarColecao()
	local lista
	ui.painelColecao, lista = criarPainel("🎨 Coleção", 760, 570, ROSA)
	lista.Position, lista.Size = UDim2.fromOffset(20, 116), UDim2.new(1, -34, 1, -130)
	ui.colecao, ui.abas = lista, {}
	for k, a in ABAS do
		ui.abas[k] = botao(ui.painelColecao, a[2], UDim2.fromOffset(20 + (k - 1) * 242, 62), UDim2.fromOffset(232, 42), CINZA, 19, function()
			abrirAba(a[1])
		end)
	end
end

local linhasMelhorias: { [string]: any }, linhasBiomas: { any }, linhasHalteres: { any } = {}, {}, {}
local function montarPaineis()
	local lista
	ui.painelMelhorias, lista = criarPainel("Melhorias", 560, 330, LARANJA)
	for i, id in Config.ordemMelhorias do
		local m = Config.melhorias[id]
		local f = quadro(lista, UDim2.fromOffset(0, (i - 1) * 84), UDim2.new(1, -14, 0, 76), FUNDO2, 14)
		local nome = rotulo(f, "", UDim2.fromOffset(16, 10), UDim2.new(1, -190, 0, 28), 21, nil, ESQ)
		rotulo(f, m.texto, UDim2.fromOffset(16, 40), UDim2.new(1, -190, 0, 24), 14, FRACO, ESQ)
		local b = botao(f, "", UDim2.new(1, -158, 0, 16), UDim2.fromOffset(144, 44), VERDE, 18, function()
			enviar("melhorar", id)
		end)
		linhasMelhorias[id] = { nome = nome, botao = b }
	end
	ui.painelBiomas, lista = criarPainel("Biomas", 640, 540, VERDE)
	for i, b in Config.biomas do
		local f = quadro(lista, UDim2.fromOffset(0, (i - 1) * 74), UDim2.new(1, -14, 0, 66), FUNDO2, 14)
		quadro(f, UDim2.fromOffset(8, 8), UDim2.fromOffset(50, 50), b.chao:Lerp(b.enfeiteCor, 0.3), 25)
		rotulo(f, tostring(i), UDim2.fromOffset(8, 8), UDim2.fromOffset(50, 50), 26)
		rotulo(f, b.nome, UDim2.fromOffset(70, 8), UDim2.new(1, -230, 0, 26), 20, nil, ESQ)
		rotulo(f, "Buraco dourado a " .. b.metros .. " m   |   Prêmio $" .. Formulas.curto(b.premio * 6), UDim2.fromOffset(70, 34), UDim2.new(1, -230, 0, 24), 14, FRACO, ESQ)
		linhasBiomas[i] = botao(f, "", UDim2.new(1, -150, 0, 14), UDim2.fromOffset(138, 38), VERDE, 16, function()
			enviar("viajar", i)
			if estado and i <= estado.liberado then
				abrir(nil)
			end
		end)
	end
	ui.painelHalteres, lista = criarPainel("🏋️ Halteres", 600, 540, ROXO)
	local vitrines: { ViewportFrame } = {}
	for i, h in Config.halteres do
		local f = quadro(lista, UDim2.fromOffset(0, (i - 1) * 84), UDim2.new(1, -14, 0, 76), FUNDO2, 14)
		-- brilho da aura atrás do halter
		local luz = quadro(f, UDim2.fromOffset(5, 5), UDim2.fromOffset(94, 66), CLARO, 14)
		novo("UIGradient", luz, { Color = Modelos.corAura(h), Transparency = NumberSequence.new(0.25, 0.75), Rotation = 45 })
		vitrines[i] = vitrine(f, UDim2.fromOffset(6, 3), UDim2.fromOffset(92, 70))
		rotulo(f, h.nome, UDim2.fromOffset(106, 10), UDim2.new(1, -266, 0, 28), 19, nil, ESQ)
		rotulo(f, "+" .. Formulas.curto(h.treino) .. " força por treino", UDim2.fromOffset(106, 40), UDim2.new(1, -266, 0, 24), 15, rgb(255, 190, 90), ESQ)
		linhasHalteres[i] = botao(f, "", UDim2.new(1, -150, 0, 16), UDim2.fromOffset(138, 44), VERDE, 17, function()
			if estado and i == estado.halter + 1 then
				enviar("evoluirHalter")
			end
		end)
	end
	task.spawn(function() -- monta aos poucos, para não travar a entrada
		for i, v in vitrines do
			mostrar(v, "halter", i)
			task.wait()
		end
	end)
	montarColecao()
	ui.painelRenascer, lista = criarPainel("Renascer", 460, 260, ROXO)
	rotulo(lista, "Você volta ao começo com o Graveto e a Bola Comum, mas ganha +100% de dinheiro e de força nos treinos PARA SEMPRE!", UDim2.new(), UDim2.new(1, -10, 0, 100), 18)
	botao(lista, "Renascer agora", UDim2.new(0.5, -110, 0, 116), UDim2.fromOffset(220, 48), ROXO, 20, function()
		enviar("renascer")
		abrir(nil)
	end)
end

---------------------------------------------------------------- AVISOS
local CORES_AVISO = { novo = OURO, erro = rgb(255, 135, 125), buraco = rgb(130, 255, 120) }
local avisos: { TextLabel } = {}
function Interface.avisar(texto: string, tipo: string)
	local t = rotulo(ui.avisos, texto, UDim2.new(), UDim2.new(1, 0, 0, 30), 23, CORES_AVISO[tipo] or CLARO)
	t.LayoutOrder = math.floor(os.clock() * 100)
	table.insert(avisos, t)
	if #avisos > 3 then
		table.remove(avisos, 1):Destroy()
	end
	task.delay(3.5, function()
		if t.Parent then
			local i = table.find(avisos, t)
			if i then
				table.remove(avisos, i)
			end
			t:Destroy()
		end
	end)
end

-- letreiro grande no meio da tela: resultado da tacada e evoluções
function Interface.letreiro(texto: string, menor: string, corTexto: Color3, festa: boolean?)
	ui.grande.Text, ui.grande.TextColor3, ui.pequeno.Text = texto, corTexto, menor
	for _, t in { ui.grande, ui.pequeno } do
		t.TextTransparency = 0;
		(t:FindFirstChildOfClass("UIStroke") :: UIStroke).Transparency = 0
	end
	ui.grandeEscala.Scale = 0.5
	TweenService:Create(ui.grandeEscala, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	ui.raios.Visible = festa == true
	ui.letreiroN = (ui.letreiroN or 0) + 1
	local n = ui.letreiroN
	task.delay(1.4, function()
		if ui.letreiroN == n then
			ui.raios.Visible = false
			for _, t in { ui.grande, ui.pequeno } do
				TweenService:Create(t, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
				TweenService:Create(t:FindFirstChildOfClass("UIStroke") :: UIStroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end
	end)
end

function Interface.evoluiu(d: any)
	local info = (if d.campo == "taco" then Config.tacos elseif d.campo == "halter" then Config.halteres else Config.bolas)[d.n]
	Interface.letreiro("EVOLUIU!", info.nome, OURO, true)
	-- mostra o item novo girando, bem grande
	mostrar(ui.trofeu, d.campo, d.n)
	for k = #girando, 1, -1 do
		if girando[k].v == ui.trofeu then
			table.remove(girando, k)
		end
	end
	ui.premio = ui.trofeu:FindFirstChildOfClass("Model")
	ui.trofeu.Visible = true
	ui.trofeuEscala.Scale = 0.2
	TweenService:Create(ui.trofeuEscala, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	ui.trofeuN = (ui.trofeuN or 0) + 1
	local n = ui.trofeuN
	task.delay(1.9, function()
		if ui.trofeuN == n then
			ui.trofeu.Visible = false
		end
	end)
end

-- notas voando do meio da tela até o dinheiro
function Interface.chuvaDeDinheiro(quantas: number)
	for k = 1, quantas do
		task.delay(k * 0.04, function()
			local x, y = 0.5 + (math.random() - 0.5) * 0.3, 0.45 + (math.random() - 0.5) * 0.2
			local nota = rotulo(ui.escala, "💵", UDim2.new(0.5, -25, 0.45, 0), UDim2.fromOffset(50, 50), 40)
			TweenService:Create(nota, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(x, -25, y, 0), Rotation = math.random(-40, 40) }):Play()
			task.wait(0.4)
			TweenService:Create(nota, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0, 24, 1, -90), Rotation = 0 }):Play()
			task.wait(0.45)
			nota:Destroy()
			ui.dinheiroEscala.Scale = 1.15
			TweenService:Create(ui.dinheiroEscala, TweenInfo.new(0.2), { Scale = 1 }):Play()
		end)
	end
end

-- números que pulam na tela
local numeros = 0
local function pular(texto: string, cor: Color3, tamanho: number)
	if numeros >= 8 then
		return
	end
	numeros += 1
	local x, y = 0.5 + (math.random() - 0.5) * 0.24, 0.6 + (math.random() - 0.5) * 0.06
	local t = rotulo(ui.escala, texto, UDim2.new(x, -150, y, 0), UDim2.fromOffset(300, 60), tamanho, cor)
	local traco = t:FindFirstChildOfClass("UIStroke") :: UIStroke
	TweenService:Create(t, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(x, -150, y - 0.13, 0) }):Play()
	task.delay(0.45, function()
		TweenService:Create(t, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		TweenService:Create(traco, TweenInfo.new(0.35), { Transparency = 1 }):Play()
		task.wait(0.4)
		t:Destroy()
		numeros -= 1
	end)
end
-- o halter chegou ao alto: o ganho de força sai dele e a barra de XP dá um pulinho
function Interface.treinou(pos: Vector3)
	if not estado then
		return
	end
	local ganho = Formulas.treino(estado)
	pular("+" .. Formulas.curto(ganho) .. " 💪", rgb(215, 110, 255), 40)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Transparency, p.Size, p.Position = 1, Vector3.one, pos + Vector3.new(0, 1.2, 0)
	local g = novo("BillboardGui", p, { Size = UDim2.fromScale(4, 1.4), LightInfluence = 0, AlwaysOnTop = true })
	local t = novo("TextLabel", g, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "+" .. Formulas.curto(ganho), TextScaled = true, FontFace = FONTE, TextColor3 = Config.halteres[estado.halter].aura })
	tracar(t, 2.5)
	p.Parent = workspace
	TweenService:Create(p, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = pos + Vector3.new(0, 4, 0) }):Play()
	Debris:AddItem(p, 0.7)
	ui.xpEscala.Scale = 1.06
	TweenService:Create(ui.xpEscala, TweenInfo.new(0.25), { Scale = 1 }):Play()
end

---------------------------------------------------------------- ESTADO
local function dica(): string
	local b = Config.biomas[estado.bioma]
	if Formulas.podeRenascer(estado) then
		return "Abra RENASCER e fique o dobro mais forte!"
	elseif estado.liberado > estado.bioma then
		return "Vá para " .. Config.biomas[estado.bioma + 1].nome .. " em BIOMAS: prêmios maiores!"
	elseif Formulas.alcance(estado) < b.longe * 1.03 then
		return "Treine e evolua até alcançar " .. b.metros .. " m: o buraco DOURADO libera o próximo bioma"
	end
	return "Acerte o buraco DOURADO para liberar o próximo bioma!"
end

function Interface.atualizar(novoEstado: any)
	local nivelAntes = estado and estado.renascimentos == novoEstado.renascimentos and Formulas.nivel(estado)
	estado = novoEstado
	local nivel = Formulas.nivel(estado)
	local de, ate = Formulas.forcaPara(nivel), Formulas.forcaPara(nivel + 1)
	ui.nivel.Text = "Nível " .. nivel
	ui.xp.Text = Formulas.curto(estado.forca) .. "/" .. Formulas.curto(math.ceil(ate))
	TweenService:Create(ui.xpBarra, TweenInfo.new(0.15), { Size = UDim2.fromScale(math.clamp((estado.forca - de) / (ate - de), 0.04, 1), 1) }):Play()
	ui.ganho.Text = "+" .. Formulas.curto(Formulas.treino(estado)) .. " 💪"
	if nivelAntes and nivel > nivelAntes and Golfe.fase == "livre" then
		Interface.letreiro("SUBIU DE NÍVEL!", "Prêmios +" .. nivel - 1 .. "%", OURO, true)
		Som.tocar("nivel")
	end
	ui.contado = ui.contado or estado.dinheiro
	ui.renda.Text = "+$" .. Formulas.curto(Formulas.renda(estado)) .. "/s"
	ui.forca.Text = "💪 " .. Formulas.curto(estado.forca)
	ui.alcance.Text = "⛳ até " .. math.floor(Formulas.alcance(estado)) .. " m"
	ui.dica.Text = dica()
	ui.renascer.Visible = Formulas.podeRenascer(estado)
	atualizarColecao()
	atualizarEvoluir("taco", Config.tacos)
	atualizarEvoluir("bola", Config.bolas)
	for id, l in linhasMelhorias do
		local m = Config.melhorias[id]
		local preco = Formulas.precoMelhoria(estado, id)
		l.nome.Text = m.nome .. "   " .. estado.melhorias[id] .. "/" .. m.maximo
		l.botao.Text = if preco then "$" .. Formulas.curto(preco) else "MÁXIMO"
		l.botao.BackgroundColor3 = if preco and estado.dinheiro >= preco then VERDE else CINZA
	end
	for i, b in linhasHalteres do
		local h = Config.halteres[i]
		b.Text = if i == estado.halter then "Usando" elseif i < estado.halter then "Já tem" else "$" .. Formulas.curto(h.preco)
		b.BackgroundColor3 = if i == estado.halter then ROXO elseif i == estado.halter + 1 and estado.dinheiro >= h.preco then VERDE else CINZA
	end
	local proximo = Config.halteres[estado.halter + 1]
	local podeComprar = proximo and estado.dinheiro >= proximo.preco
	ui.alerta.Visible = podeComprar == true
	ui.halteres.BackgroundColor3 = if podeComprar then VERDE else ROXO
	for i, b in linhasBiomas do
		b.Text = if i == estado.bioma then "Você está aqui" elseif i <= estado.liberado then "Jogar" else "Bloqueado"
		b.BackgroundColor3 = if i == estado.bioma then ROXO elseif i <= estado.liberado then VERDE else CINZA
	end
end

-- Chamado a cada quadro
function Interface.quadro(naAcademia: boolean)
	if estado then
		-- fora da academia, o botão leva até ela
		local texto = if naAcademia then "TREINAR\n+" .. Formulas.curto(Formulas.treino(estado)) .. " força" else "🏋️ IR PARA\nACADEMIA"
		if ui.treinar.Text ~= texto then
			ui.treinar.Text = texto
			ui.treinar.BackgroundColor3 = if naAcademia then LARANJA else ROXO
		end
		ui.naAcademia = naAcademia
	end
	for _, g in girando do
		g.m:PivotTo(CFrame.Angles(0.25, os.clock() * 0.8, 0))
	end
	if ui.raios.Visible then
		ui.raios.Rotation = os.clock() * 40 % 360
	end
	local fase, valor = Golfe.fase, Golfe.valor
	local livre = fase == "livre"
	ui.baixo.Visible = livre
	ui.toque.Visible = fase == "mira" or fase == "forca"
	ui.medidor.Visible = fase == "forca"
	ui.instrucao.Visible = ui.toque.Visible
	if fase == "mira" then
		ui.instrucao.Text = "TOQUE para escolher a DIREÇÃO"
	elseif fase == "forca" then
		ui.instrucao.Text = "TOQUE para escolher a FORÇA"
		ui.nivelForca.Size = UDim2.fromScale(1, valor)
		ui.nivelForca.BackgroundColor3 = rgb(80, 220, 90):Lerp(rgb(255, 60, 50), valor)
	end
	if estado and ui.contado then
		-- o dinheiro sobe contando até o valor certo
		local falta = estado.dinheiro - ui.contado
		ui.contado = if math.abs(falta) < math.max(1, estado.dinheiro * 0.002) then estado.dinheiro else ui.contado + falta * 0.16
		local texto = "💵 $" .. Formulas.curto(math.floor(ui.contado))
		if ui.dinheiro.Text ~= texto then
			ui.dinheiro.Text = texto
		end
	end
	local t = os.clock()
	for k, g in varreduras do
		g.Offset = Vector2.new(((t + k * 0.8) % 3) * 1.6 - 1.2, 0)
	end
	-- o botão de evoluir pulsa quando dá para comprar
	for _, campo in { "taco", "bola" } do
		local c = ui["evo_" .. campo]
		c.pulso.Scale = if c.pode then 1 + math.sin(t * 6) * 0.025 else 1
	end
	if ui.trofeu.Visible and ui.premio then
		ui.premio:PivotTo(CFrame.Angles(0, t * 2.4, 0))
	end
	ui.auto.BackgroundColor3 = if autoTreino then VERDE else CINZA
	ui.auto.Text = if autoTreino then "Auto\nLIGADO" else "Auto\ndeslig."
end

function Interface.abrirHalteres()
	if painelAberto ~= ui.painelHalteres then
		abrir(ui.painelHalteres)
	end
end
function Interface.livre(): boolean
	return painelAberto == nil
end
function Interface.auto(): boolean
	return autoTreino
end

function Interface.iniciar(funcaoEnviar: (string, any?) -> ())
	enviar = funcaoEnviar
	tela = novo("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), { Name = "JogoTela", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	-- durante a mira, a tela inteira vira um botão (funciona igual no celular e no computador)
	ui.toque = novo("TextButton", tela, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Visible = false, AutoButtonColor = false, ZIndex = 20 })
	ui.toque.Activated:Connect(function()
		Golfe.travar()
	end)
	-- "escala" encolhe tudo em telas pequenas (celular)
	ui.escala = novo("Frame", tela, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	local uiScale = novo("UIScale", ui.escala, {})
	local function ajustar()
		local t = tela.AbsoluteSize
		local s = math.clamp(math.min(t.Y / 680, t.X / 1000), 0.4, 1.4)
		uiScale.Scale = s
		ui.escala.Size = UDim2.fromScale(1 / s, 1 / s)
	end
	tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
	ajustar()

	-- raios girando atrás do letreiro
	ui.raios = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.31), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, Visible = false })
	for k = 0, 7 do
		local raio = novo("Frame", ui.raios, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(620, 34), Rotation = k * 22.5, BackgroundColor3 = rgb(255, 235, 120) })
		novo("UIGradient", raio, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) }) })
	end

	-- fundo escuro atrás dos painéis
	ui.escuro = novo("Frame", ui.escala, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(10, 5, 40), BackgroundTransparency = 0.5, Visible = false, ZIndex = 4 })
	ui.desfoque = novo("BlurEffect", game:GetService("Lighting"), { Size = 0 })
	ui.trofeu = vitrine(ui.escala, UDim2.new(0.5, 0, 0.6, 0), UDim2.fromOffset(300, 230))
	ui.trofeu.AnchorPoint = Vector2.new(0.5, 0.5)
	ui.trofeu.Visible = false
	ui.trofeuEscala = novo("UIScale", ui.trofeu, {})

	-- dinheiro e força, embaixo à esquerda
	-- plaquinha escura para os números aparecerem bem em qualquer bioma
	local fundoNumeros = quadro(ui.escala, UDim2.new(0, 8, 1, -8), UDim2.fromOffset(212, 144), rgb(20, 12, 60), 18)
	fundoNumeros.AnchorPoint = Vector2.new(0, 1)
	fundoNumeros.BackgroundTransparency = 0.45
	contorno(fundoNumeros, PRETO, 3)
	local c = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -12), Size = UDim2.fromOffset(230, 134), BackgroundTransparency = 1 })
	ui.alcance = rotulo(c, "", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 24), 18, rgb(120, 220, 255), ESQ)
	ui.forca = rotulo(c, "", UDim2.fromOffset(0, 26), UDim2.new(1, 0, 0, 34), 28, rgb(255, 155, 50), ESQ)
	ui.dinheiro = rotulo(c, "", UDim2.fromOffset(0, 62), UDim2.new(1, 0, 0, 38), 32, rgb(70, 255, 60), ESQ)
	ui.dinheiroEscala = novo("UIScale", ui.dinheiro, {})
	ui.renda = rotulo(c, "", UDim2.fromOffset(4, 104), UDim2.new(1, 0, 0, 26), 20, OURO, ESQ)

	-- barra de nível
	local x = quadro(ui.escala, UDim2.new(0.5, 0, 1, -14), UDim2.fromOffset(470, 40), rgb(34, 32, 66), 14)
	x.AnchorPoint = Vector2.new(0.5, 1)
	contorno(x, PRETO, 4)
	ui.xpEscala = novo("UIScale", x, {})
	ui.xpBarra = quadro(x, UDim2.new(), UDim2.fromScale(0.04, 1), rgb(200, 80, 255), 14)
	brilho(ui.xpBarra)
	reflexo(ui.xpBarra, 10)
	varredura(ui.xpBarra)
	ui.nivel = rotulo(x, "", UDim2.fromOffset(40, 0), UDim2.new(0.5, -40, 1, 0), 21, nil, ESQ)
	ui.xp = rotulo(x, "", UDim2.fromScale(0.5, 0), UDim2.new(0.5, -14, 1, 0), 19, nil, Enum.TextXAlignment.Right)
	ui.ganho = rotulo(x, "", UDim2.new(1, 10, 0, 0), UDim2.new(0, 130, 1, 0), 24, rgb(255, 155, 50), ESQ)
	local losango = quadro(x, UDim2.new(0, 2, 0.5, 0), UDim2.fromOffset(42, 42), rgb(30, 165, 255), 10)
	losango.AnchorPoint = Vector2.new(0.5, 0.5)
	losango.Rotation = 45
	contorno(losango, PRETO, 4)
	local letras = rotulo(x, "XP", UDim2.new(0, -28, 0, 0), UDim2.new(0, 60, 1, 0), 22)
	letras.ZIndex = 3

	ui.dica = rotulo(ui.escala, "", UDim2.new(0.5, -260, 0, 6), UDim2.fromOffset(520, 40), 16, rgb(255, 245, 170))

	local function menu(i: number, texto: string, cor: Color3, f: () -> ()): TextButton
		-- quadradinho com o desenho grande em cima e o nome embaixo
		local icone, nome = string.match(texto, "^(%S+) (.+)$")
		local b = botao(ui.escala, "", UDim2.fromOffset(16 + (i - 1) % 2 * 94, 152 + (i - 1) // 2 * 84), UDim2.fromOffset(84, 74), cor, 18, f)
		b.Name = texto
		rotulo(b, icone or "", UDim2.fromOffset(0, 4), UDim2.new(1, 0, 0, 42), 34)
		local t = rotulo(b, nome or "", UDim2.new(0, 2, 1, -28), UDim2.new(1, -4, 0, 24), 14)
		t.Name = "Nome"
		return b
	end
	local loja = botao(ui.escala, "", UDim2.fromOffset(16, 84), UDim2.fromOffset(178, 56), CLARO, 24, function()
		abrir(ui.painelMelhorias)
	end)
	loja:FindFirstChildOfClass("UIGradient"):Destroy()
	novo("UIGradient", loja, { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 60, 200)), ColorSequenceKeypoint.new(0.35, rgb(255, 150, 40)), ColorSequenceKeypoint.new(0.6, rgb(240, 235, 60)), ColorSequenceKeypoint.new(1, rgb(50, 235, 130)) }) })
	rotulo(loja, "🛒 MELHORIAS", UDim2.new(), UDim2.fromScale(1, 1), 20)
	varredura(loja)
	ui.halteres = menu(1, "🏋️ Halteres", ROXO, function()
		abrir(ui.painelHalteres)
	end)
	-- bolinha vermelha: tem halter novo para comprar
	ui.alerta = quadro(ui.halteres, UDim2.new(1, -8, 0, 8), UDim2.fromOffset(28, 28), rgb(255, 45, 70), 14)
	ui.alerta.AnchorPoint = Vector2.new(0.5, 0.5)
	contorno(ui.alerta, PRETO, 3)
	rotulo(ui.alerta, "!", UDim2.new(), UDim2.fromScale(1, 1), 20)
	menu(6, "🎨 Coleção", ROSA, function()
		abrir(ui.painelColecao)
		if aba == "" then
			abrirAba("bola")
		end
	end)
	menu(2, "🌎 Biomas", LARANJA, function()
		abrir(ui.painelBiomas)
	end)
	menu(3, "⛳ Saída", AZUL, function()
		enviar("saida")
	end)
	local botaoSom: TextButton
	botaoSom = menu(4, "🎵 " .. Som.nomes[1], rgb(255, 80, 160), function()
		(botaoSom:FindFirstChild("Nome") :: TextLabel).Text = Som.trocar()
	end)

	-- a lista de jogadores do Roblox usa o mesmo canto dos cartões: mostra um de cada vez
	local placar = false
	local function trocarPlacar(ligar: boolean)
		placar = ligar
		ui.evo_taco.quadro.Visible, ui.evo_bola.quadro.Visible = not ligar, not ligar
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, ligar)
		end)
	end
	menu(5, "🏆 Placar", rgb(40, 200, 200), function()
		trocarPlacar(not placar)
	end)
	ui.renascer = menu(7, "🌟 Renascer", rgb(255, 170, 30), function()
		abrir(ui.painelRenascer)
	end)
	ui.renascer.Visible = false

	cartaoEvoluir("taco", "PRÓXIMO TACO", 10, "evoluirTaco")
	cartaoEvoluir("bola", "PRÓXIMA BOLA", 204, "evoluirBola")
	trocarPlacar(false)

	-- botões principais
	ui.baixo = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -68), Size = UDim2.fromOffset(470, 76), BackgroundTransparency = 1 })
	-- segurar o botão continua treinando
	ui.treinar = botao(ui.baixo, "TREINAR", UDim2.fromOffset(0, 0), UDim2.fromOffset(160, 76), LARANJA, 19, function()
		enviar(if ui.naAcademia then "treinar" else "academia")
	end)
	local function toque(entrada: InputObject, sim: boolean)
		if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.UserInputType == Enum.UserInputType.Touch then
			Interface.segurando = sim and ui.naAcademia == true
		end
	end
	ui.treinar.InputBegan:Connect(function(entrada)
		toque(entrada, true)
	end)
	ui.treinar.InputEnded:Connect(function(entrada)
		toque(entrada, false)
	end)
	local tacada = botao(ui.baixo, "TACADA!", UDim2.fromOffset(170, 0), UDim2.fromOffset(210, 76), VERDE, 32, function()
		if estado and painelAberto == nil then
			Golfe.comecar(estado)
		end
	end)
	varredura(tacada)
	ui.auto = botao(ui.baixo, "", UDim2.fromOffset(390, 0), UDim2.fromOffset(80, 76), CINZA, 14, function()
		autoTreino = not autoTreino
	end)

	-- barra de força
	ui.medidor = quadro(ui.escala, UDim2.new(0.5, 170, 0.5, 0), UDim2.fromOffset(46, 300), rgb(20, 25, 30), 14)
	ui.medidor.AnchorPoint = Vector2.new(0, 0.5)
	contorno(ui.medidor, PRETO, 5)
	ui.nivelForca = quadro(ui.medidor, UDim2.fromScale(0, 1), UDim2.fromScale(1, 0), VERDE, 12)
	ui.nivelForca.AnchorPoint = Vector2.new(0, 1)
	ui.instrucao = rotulo(ui.escala, "", UDim2.new(0, 0, 1, -110), UDim2.new(1, 0, 0, 50), 32, OURO)

	ui.avisos = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 50), Size = UDim2.fromOffset(500, 100), BackgroundTransparency = 1 })
	novo("UIListLayout", ui.avisos, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
	ui.grande = rotulo(ui.escala, "", UDim2.fromScale(0, 0.24), UDim2.fromScale(1, 0.13), 74, OURO)
	ui.pequeno = rotulo(ui.escala, "", UDim2.fromScale(0, 0.37), UDim2.fromScale(1, 0.07), 38)
	ui.grandeEscala = novo("UIScale", ui.grande, {})
	for _, t in { ui.grande, ui.pequeno } do
		t.TextTransparency = 1;
		(t:FindFirstChildOfClass("UIStroke") :: UIStroke).Transparency = 1
	end
	montarPaineis()
end

return Interface
