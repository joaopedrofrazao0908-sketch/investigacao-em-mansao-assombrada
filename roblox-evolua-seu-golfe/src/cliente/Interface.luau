-- INTERFACE: tudo que aparece na tela.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Compartilhado = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Modelos = require(Compartilhado:WaitForChild("Modelos"))
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Interface = {}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local FUNDO, FUNDO2 = rgb(30, 70, 60), rgb(48, 100, 84)
local CLARO, FRACO = rgb(255, 255, 255), rgb(185, 225, 205)
local VERDE, AZUL, ROXO, LARANJA = rgb(70, 205, 90), rgb(55, 150, 240), rgb(150, 90, 240), rgb(250, 135, 40)
local OURO, VERMELHO, CINZA = rgb(255, 205, 55), rgb(240, 75, 80), rgb(100, 118, 112)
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

local function rotulo(pai: Instance, texto: string, pos: UDim2, tam: UDim2, tamanho: number, cor: Color3?, alinhar: Enum.TextXAlignment?): TextLabel
	return novo("TextLabel", pai, {
		Text = texto, Position = pos, Size = tam, TextSize = tamanho, TextColor3 = cor or CLARO, BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne, TextXAlignment = alinhar or Enum.TextXAlignment.Center, TextWrapped = true,
	})
end

local function contorno(pai: Instance, cor: Color3, grossura: number): UIStroke
	return novo("UIStroke", pai, { Color = cor, Thickness = grossura, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function botao(pai: Instance, texto: string, pos: UDim2, tam: UDim2, cor: Color3, tamanho: number, aoClicar: () -> ()): TextButton
	local b = novo("TextButton", pai, {
		Text = texto, Position = pos, Size = tam, BackgroundColor3 = cor, TextSize = tamanho, TextColor3 = CLARO,
		Font = Enum.Font.FredokaOne, AutoButtonColor = true, TextWrapped = true,
	})
	novo("UICorner", b, { CornerRadius = UDim.new(0, 12) })
	contorno(b, rgb(20, 22, 45), 2.5)
	b.Activated:Connect(aoClicar)
	return b
end

local function abrir(painel: Frame?)
	if painelAberto then
		painelAberto.Visible = false
	end
	painelAberto = if painel ~= painelAberto then painel else nil
	if painelAberto then
		painelAberto.Visible = true
	end
end

local function criarPainel(titulo: string, largura: number, altura: number, cor: Color3): (Frame, ScrollingFrame)
	local p = quadro(ui.escala, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(largura, altura), FUNDO, 20)
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Visible = false
	p.Active = true
	p.ZIndex = 5
	contorno(p, cor, 4)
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
		f:Destroy()
	end
	local m = if campo == "taco" then Modelos.taco(n) else Modelos.bola(n)
	m.Parent = v
	local camera = novo("Camera", v, { FieldOfView = 34 })
	if campo == "taco" then
		-- mostra a cabeça do taco de perto
		local s = 0.9 + n * 0.055
		camera.CFrame = CFrame.lookAt(Vector3.new(5.4, -1, -3.4) * s, Vector3.new(0, -2.7, -0.3) * s)
	else
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 1.4, -5.6 - n * 0.12) * Config.bolas[n].raio, Vector3.zero)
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
	f.BackgroundTransparency = 0.1
	contorno(f, OURO, 3)
	local c: any = { campo = campo, quadro = f }
	rotulo(f, titulo, UDim2.fromOffset(10, 5), UDim2.new(1, -20, 0, 18), 14, OURO)
	c.atual = vitrine(f, UDim2.fromOffset(6, 22), UDim2.fromOffset(98, 84))
	c.seta = rotulo(f, ">", UDim2.fromOffset(104, 44), UDim2.fromOffset(28, 34), 30, OURO)
	c.proximo = vitrine(f, UDim2.fromOffset(132, 22), UDim2.fromOffset(98, 84))
	c.nome = rotulo(f, "", UDim2.fromOffset(6, 104), UDim2.new(1, -12, 0, 18), 15)
	c.bonus = rotulo(f, "", UDim2.fromOffset(6, 121), UDim2.new(1, -12, 0, 17), 13, FRACO)
	c.botao = botao(f, "", UDim2.new(0, 10, 1, -45), UDim2.new(1, -20, 0, 37), VERDE, 17, function()
		enviar(acao)
	end)
	ui["evo_" .. campo] = c
end

local function atualizarEvoluir(campo: string, lista: { any })
	local c = ui["evo_" .. campo]
	local n = estado[campo]
	local atual, prox = lista[n], lista[n + 1]
	if c.n ~= n then
		c.n = n
		mostrar(c.atual, campo, n)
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
		c.bonus.Text = if campo == "taco" then "Tacada x" .. prox.poder .. "   Treino +" .. prox.treino else "Prêmio x" .. prox.dinheiro .. "   $" .. Formulas.curto(prox.renda) .. "/s"
		c.botao.Text = "EVOLUIR  $" .. Formulas.curto(prox.preco)
		c.botao.BackgroundColor3 = if estado.dinheiro >= prox.preco then VERDE else CINZA
	else
		c.nome.Text, c.bonus.Text = atual.nome, "Forma máxima!"
		c.botao.Text, c.botao.BackgroundColor3 = "MÁXIMO", CINZA
	end
end

---------------------------------------------------------------- PAINÉIS
local linhasMelhorias: { [string]: any }, linhasBiomas: { any } = {}, {}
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
		rotulo(f, "Buraco dourado a " .. b.longe .. " m   |   Prêmio $" .. Formulas.curto(b.premio * 6), UDim2.fromOffset(70, 34), UDim2.new(1, -230, 0, 24), 14, FRACO, ESQ)
		linhasBiomas[i] = botao(f, "", UDim2.new(1, -150, 0, 14), UDim2.fromOffset(138, 38), VERDE, 16, function()
			enviar("viajar", i)
			if estado and i <= estado.liberado then
				abrir(nil)
			end
		end)
	end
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
	t.TextStrokeTransparency = 0.1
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
function Interface.letreiro(texto: string, menor: string, corTexto: Color3)
	ui.grande.Text, ui.grande.TextColor3, ui.pequeno.Text = texto, corTexto, menor
	for _, t in { ui.grande, ui.pequeno } do
		t.TextTransparency, t.TextStrokeTransparency = 0, 0
	end
	ui.letreiroN = (ui.letreiroN or 0) + 1
	local n = ui.letreiroN
	task.delay(1.4, function()
		if ui.letreiroN == n then
			for _, t in { ui.grande, ui.pequeno } do
				TweenService:Create(t, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end
	end)
end

function Interface.evoluiu(d: any)
	local info = (if d.campo == "taco" then Config.tacos else Config.bolas)[d.n]
	Interface.letreiro("EVOLUIU!", info.nome, OURO)
end

---------------------------------------------------------------- ESTADO
local function dica(): string
	local b = Config.biomas[estado.bioma]
	if Formulas.podeRenascer(estado) then
		return "Abra RENASCER e fique o dobro mais forte!"
	elseif estado.liberado > estado.bioma then
		return "Vá para " .. Config.biomas[estado.bioma + 1].nome .. " em BIOMAS: prêmios maiores!"
	elseif Formulas.alcance(estado) < b.longe * 1.03 then
		return "Treine e evolua até alcançar " .. b.longe .. " m: o buraco DOURADO libera o próximo bioma"
	end
	return "Acerte o buraco DOURADO para liberar o próximo bioma!"
end

function Interface.atualizar(novoEstado: any)
	estado = novoEstado
	ui.dinheiro.Text = "$" .. Formulas.curto(estado.dinheiro)
	ui.renda.Text = "+$" .. Formulas.curto(Formulas.renda(estado)) .. "/s"
	ui.forca.Text = "Força " .. Formulas.curto(estado.forca)
	ui.alcance.Text = "Tacada: até " .. math.floor(Formulas.alcance(estado)) .. " m"
	ui.dica.Text = dica()
	ui.treinar.Text = "TREINAR\n+" .. Formulas.curto(Formulas.treino(estado)) .. " força"
	ui.renascer.Visible = Formulas.podeRenascer(estado)
	atualizarEvoluir("taco", Config.tacos)
	atualizarEvoluir("bola", Config.bolas)
	for id, l in linhasMelhorias do
		local m = Config.melhorias[id]
		local preco = Formulas.precoMelhoria(estado, id)
		l.nome.Text = m.nome .. "   " .. estado.melhorias[id] .. "/" .. m.maximo
		l.botao.Text = if preco then "$" .. Formulas.curto(preco) else "MÁXIMO"
		l.botao.BackgroundColor3 = if preco and estado.dinheiro >= preco then VERDE else CINZA
	end
	for i, b in linhasBiomas do
		b.Text = if i == estado.bioma then "Você está aqui" elseif i <= estado.liberado then "Jogar" else "Bloqueado"
		b.BackgroundColor3 = if i == estado.bioma then ROXO elseif i <= estado.liberado then VERDE else CINZA
	end
end

-- Chamado a cada quadro
function Interface.quadro()
	for _, g in girando do
		g.m:PivotTo(CFrame.Angles(0.25, os.clock() * 0.8, 0))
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
	ui.auto.BackgroundColor3 = if autoTreino then VERDE else CINZA
	ui.auto.Text = if autoTreino then "Auto\nLIGADO" else "Auto\ndeslig."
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

	local c = quadro(ui.escala, UDim2.fromOffset(14, 10), UDim2.fromOffset(270, 106), FUNDO, 18)
	c.BackgroundTransparency = 0.1
	contorno(c, OURO, 3)
	ui.dinheiro = rotulo(c, "$0", UDim2.fromOffset(14, 6), UDim2.new(1, -110, 0, 36), 32, rgb(130, 255, 100), ESQ)
	ui.renda = rotulo(c, "", UDim2.new(1, -104, 0, 12), UDim2.fromOffset(92, 26), 16, OURO, Enum.TextXAlignment.Right)
	ui.forca = rotulo(c, "", UDim2.fromOffset(14, 46), UDim2.new(1, -28, 0, 26), 21, rgb(255, 170, 90), ESQ)
	ui.alcance = rotulo(c, "", UDim2.fromOffset(14, 74), UDim2.new(1, -28, 0, 22), 16, FRACO, ESQ)
	local o = quadro(ui.escala, UDim2.fromOffset(14, 124), UDim2.fromOffset(270, 58), FUNDO, 14)
	o.BackgroundTransparency = 0.25
	ui.dica = rotulo(o, "", UDim2.fromOffset(10, 3), UDim2.new(1, -20, 1, -6), 14, nil, ESQ)

	local function menu(i: number, texto: string, cor: Color3, f: () -> ()): TextButton
		return botao(ui.escala, texto, UDim2.fromOffset(14, 192 + (i - 1) * 50), UDim2.fromOffset(124, 42), cor, 17, f)
	end
	menu(1, "Biomas", VERDE, function()
		abrir(ui.painelBiomas)
	end)
	menu(2, "Melhorias", LARANJA, function()
		abrir(ui.painelMelhorias)
	end)
	menu(3, "Ir à saída", AZUL, function()
		enviar("saida")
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
	menu(4, "Placar", rgb(60, 175, 175), function()
		trocarPlacar(not placar)
	end)
	ui.renascer = menu(5, "RENASCER", ROXO, function()
		abrir(ui.painelRenascer)
	end)
	ui.renascer.Visible = false

	cartaoEvoluir("taco", "PRÓXIMO TACO", 10, "evoluirTaco")
	cartaoEvoluir("bola", "PRÓXIMA BOLA", 204, "evoluirBola")
	trocarPlacar(false)

	-- botões principais
	ui.baixo = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(470, 76), BackgroundTransparency = 1 })
	ui.treinar = botao(ui.baixo, "TREINAR", UDim2.fromOffset(0, 0), UDim2.fromOffset(160, 76), LARANJA, 19, function()
		enviar("treinar")
	end)
	botao(ui.baixo, "TACADA!", UDim2.fromOffset(170, 0), UDim2.fromOffset(210, 76), VERDE, 32, function()
		if estado and painelAberto == nil then
			Golfe.comecar(estado)
		end
	end)
	ui.auto = botao(ui.baixo, "", UDim2.fromOffset(390, 0), UDim2.fromOffset(80, 76), CINZA, 14, function()
		autoTreino = not autoTreino
	end)

	-- barra de força
	ui.medidor = quadro(ui.escala, UDim2.new(0.5, 170, 0.5, 0), UDim2.fromOffset(46, 300), rgb(20, 25, 30), 14)
	ui.medidor.AnchorPoint = Vector2.new(0, 0.5)
	contorno(ui.medidor, CLARO, 4)
	ui.nivelForca = quadro(ui.medidor, UDim2.fromScale(0, 1), UDim2.fromScale(1, 0), VERDE, 12)
	ui.nivelForca.AnchorPoint = Vector2.new(0, 1)
	ui.instrucao = rotulo(ui.escala, "", UDim2.new(0, 0, 1, -110), UDim2.new(1, 0, 0, 50), 32, OURO)
	ui.instrucao.TextStrokeTransparency = 0

	ui.avisos = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(440, 100), BackgroundTransparency = 1 })
	novo("UIListLayout", ui.avisos, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
	ui.grande = rotulo(ui.escala, "", UDim2.fromScale(0, 0.24), UDim2.fromScale(1, 0.13), 74, OURO)
	ui.pequeno = rotulo(ui.escala, "", UDim2.fromScale(0, 0.37), UDim2.fromScale(1, 0.07), 38)
	ui.grande.TextTransparency, ui.pequeno.TextTransparency = 1, 1
	montarPaineis()
end

return Interface
