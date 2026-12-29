-- INTERFACE: tudo que aparece na tela.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local Compartilhado = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Loja = require(Compartilhado:WaitForChild("Loja"))
local Poderes = require(Compartilhado:WaitForChild("Poderes"))
local Voo = require(script.Parent:WaitForChild("Voo"))
local Modelos = require(Compartilhado:WaitForChild("Modelos"))
local Fotos = require(script.Parent:WaitForChild("Fotos"))
local Som = require(script.Parent:WaitForChild("Som"))
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Interface = {}
Interface.segurando = false
Interface.aoPedirAjuda = nil :: (() -> ())?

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
local COR_BURACO = { rgb(70, 170, 255), rgb(255, 80, 90), rgb(255, 200, 40) }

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
-- filete claro por dentro da borda preta: deixa tudo com cara de peça brilhante
local function filete(pai: Instance, raio: number, forca: number?)
	local f = novo("Frame", pai, { Name = "Filete", Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, Active = false })
	novo("UICorner", f, { CornerRadius = UDim.new(0, raio) })
	novo("UIStroke", f, { Color = CLARO, Thickness = 2, Transparency = forca or 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
-- botão com altura: claro em cima e uma beirada escura embaixo
local function relevo(pai: Instance)
	novo("UIGradient", pai, { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, CLARO), ColorSequenceKeypoint.new(0.5, rgb(238, 236, 246)), ColorSequenceKeypoint.new(0.84, rgb(215, 210, 232)), ColorSequenceKeypoint.new(0.86, rgb(150, 142, 180)), ColorSequenceKeypoint.new(1, rgb(135, 126, 168)) }) })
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
	novo("UICorner", b, { CornerRadius = UDim.new(0, 14) })
	contorno(b, PRETO, 4)
	tracar(b, math.clamp(tamanho * 0.09, 1.5, 4))
	relevo(b)
	reflexo(b, 9)
	filete(b, 10)
	local escala = novo("UIScale", b, {})
	b.Activated:Connect(function()
		-- apertãozinho
		escala.Scale = 0.9
		TweenService:Create(escala, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		aoClicar()
	end)
	return b
end

-- os cartões de uma lista entram em cena um depois do outro
local function cascata(lista: ScrollingFrame)
	local k = 0
	for _, f in lista:GetChildren() do
		if f:IsA("Frame") then
			k += 1
			local lugar = (f:GetAttribute("Lugar") or f.Position) :: UDim2
			f:SetAttribute("Lugar", lugar)
			if k <= 14 then
				f.Position = lugar + UDim2.fromOffset(0, 90)
				TweenService:Create(f, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, k * 0.035), { Position = lugar }):Play()
			else
				f.Position = lugar
			end
		end
	end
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
	if p then
		local lista = p:FindFirstChildOfClass("ScrollingFrame")
		if lista then
			cascata(lista)
		end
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
	filete(p, 16, 0.65)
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
local function limpar(v: ViewportFrame)
	for _, f in v:GetChildren() do
		if not f:IsA("UIScale") and not f:IsA("UICorner") then
			f:Destroy()
		end
	end
	for i = #girando, 1, -1 do
		if girando[i].v == v then
			table.remove(girando, i)
		end
	end
end
local function mostrar(v: any, campo: string, n: number)
	limpar(v)
	if campo == "bioma" then
		Fotos.montar(v, n)
		return
	end
	local m = if campo == "taco" then Modelos.taco(n) elseif campo == "halter" then Modelos.halter(n) elseif campo == "mascote" then Modelos.mascote() else Modelos.bola(n, 1)
	m.Parent = v
	local camera = novo("Camera", v, { FieldOfView = 34 })
	if campo == "taco" then
		-- mostra a cabeça do taco de perto
		local s = 0.9 + math.min(n, 15) * 0.055
		camera.CFrame = CFrame.lookAt(Vector3.new(6.2, -1, -4) * s, Vector3.new(0, -2.8, -0.3) * s)
	elseif campo == "halter" then
		camera.CFrame = CFrame.lookAt(Vector3.new(5.4, 2.2, -2.6) * (0.85 + math.min(n, 15) * 0.05), Vector3.zero)
	else
		camera.CFrame = CFrame.lookAt(Vector3.new(if campo == "mascote" then 1.5 else 0, 1.8, if campo == "mascote" then 7.6 else -7.6), Vector3.zero)
	end
	v.CurrentCamera = camera
	table.insert(girando, { v = v, camera = camera, base = camera.CFrame, meio = if campo == "taco" then Vector3.new(0, -2.8, -0.3) * (0.9 + math.min(n, 15) * 0.055) else Vector3.zero, inteira = campo ~= "taco", mascote = campo == "mascote" })
end

-- Numa lista comprida, só os modelos que aparecem na tela existem. "itens" tem { v, campo, n, y } e
-- "vale" diz se a lista ainda está em uso
local function sobDemanda(lista: ScrollingFrame, painel: Frame, alto: number, itens: { any }, vale: () -> boolean)
	task.spawn(function()
		while vale() do
			local topo = lista.CanvasPosition.Y / ui.uiScale.Scale
			for _, c in itens do
				local perto = painel.Visible and c.y > topo - 230 and c.y < topo + alto + 40
				if perto and not c.pronto then
					c.pronto = true
					mostrar(c.v, c.campo, c.n)
					task.wait() -- um por quadro, para não travar
				elseif c.pronto and not perto and (c.y < topo - 900 or c.y > topo + alto + 900) then
					c.pronto = false
					limpar(c.v)
				end
				if not vale() then
					return
				end
			end
			task.wait(0.15)
		end
	end)
end

---------------------------------------------------------------- CARTÕES DE EVOLUÇÃO (direita)
local function cartaoEvoluir(campo: string, titulo: string, y: number, acao: string)
	local f = quadro(ui.escala, UDim2.new(1, -14, 0, y), UDim2.fromOffset(236, 186), FUNDO, 18)
	f.AnchorPoint = Vector2.new(1, 0)
	f.BackgroundColor3 = if campo == "taco" then rgb(255, 120, 50) else rgb(70, 130, 255)
	contorno(f, PRETO, 4)
	brilho(f)
	reflexo(f, 14)
	filete(f, 14, 0.4)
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
		c.bonus.Text = if campo == "taco" then "Tacada x" .. Formulas.curto(prox.poder) else "Prêmio x" .. Formulas.curto(prox.dinheiro) .. "   $" .. Formulas.curto(prox.renda) .. "/s"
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
		cartoes[n] = { campo = campo, n = n, y = (n - 1) // 4 * 206, v = vitrine(f, UDim2.fromOffset(6, 6), UDim2.new(1, -12, 0, 110)) }
		rotulo(f, info.nome, UDim2.fromOffset(4, 118), UDim2.new(1, -8, 0, 32), 14)
		cartoes[n].botao = botao(f, "", UDim2.new(0, 12, 1, -42), UDim2.new(1, -24, 0, 34), VERDE, 16, function()
			enviar("visual", { campo = campo, n = n })
		end)
	end
	atualizarColecao()
	cascata(ui.colecao)
	sobDemanda(ui.colecao, ui.painelColecao, 440, cartoes, function()
		return vez == vezAba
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

-- LOJA COM ROBUX: o preço mostrado é o que está no site do Roblox; a compra abre a janela do próprio Roblox
local ROBUX = utf8.char(0xE002)
local precos: { [string]: number } = {}
local botoesLoja: { any } = {}
local function atualizarLoja()
	for _, l in botoesLoja do
		local meu = estado and estado.passes[l.item.id]
		local b = l.botao
		if meu and l.n then
			b.Text = if estado.visual.taco == l.n then "USANDO" else "USAR"
			b.BackgroundColor3 = if estado.visual.taco == l.n then rgb(170, 70, 255) else VERDE
		elseif meu then
			b.Text, b.BackgroundColor3 = "✅ ATIVADO", rgb(170, 70, 255)
		elseif Loja.IDS[l.item.id] == 0 then
			local studio = RunService:IsStudio()
			b.Text = if studio then "TESTAR DE GRAÇA" else "EM BREVE"
			b.BackgroundColor3 = if studio then LARANJA else CINZA
		else
			b.Text = if precos[l.item.id] then ROBUX .. " " .. precos[l.item.id] else "COMPRAR"
			b.BackgroundColor3 = VERDE
		end
		if l.testar then
			l.testar.Visible = not meu
			l.testar.Text = if estado and estado.visual.taco == l.n then "TESTANDO" else "EXPERIMENTAR"
		end
	end
end
local function buscarPrecos()
	for id, passe in Loja.IDS do
		if passe > 0 and not precos[id] then
			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfoAsync(passe, Enum.InfoType.GamePass)
				end)
				if ok and info.PriceInRobux then
					precos[id] = info.PriceInRobux
					atualizarLoja()
				end
			end)
		end
	end
end
local function montarLoja()
	local lista
	ui.painelLoja, lista = criarPainel("💎 Loja", 760, 570, rgb(40, 170, 255))
	for k, item in Loja.vantagens do
		local f = quadro(lista, UDim2.fromOffset(4 + (k - 1) * 360, 4), UDim2.fromOffset(348, 176), item.cor, 16)
		contorno(f, PRETO, 3)
		brilho(f)
		filete(f, 13, 0.7)
		rotulo(f, item.icone, UDim2.fromOffset(12, 16), UDim2.fromOffset(84, 84), 64)
		rotulo(f, item.nome, UDim2.fromOffset(104, 12), UDim2.new(1, -112, 0, 34), 25, OURO, ESQ)
		rotulo(f, item.texto, UDim2.fromOffset(104, 48), UDim2.new(1, -114, 0, 66), 15, nil, ESQ)
		local b = botao(f, "", UDim2.new(0, 14, 1, -54), UDim2.new(1, -28, 0, 42), VERDE, 21, function()
			enviar("comprar", item.id)
		end)
		table.insert(botoesLoja, { item = item, botao = b })
	end
	rotulo(lista, "SKINS EXCLUSIVAS DE TACO", UDim2.fromOffset(4, 188), UDim2.fromOffset(708, 30), 20, OURO)
	local vitrines: { any } = {}
	for k, item in Loja.skins do
		local n = Loja.PRIMEIRA + k
		local f = quadro(lista, UDim2.fromOffset(4 + (k - 1) * 180, 224), UDim2.fromOffset(168, 262), FUNDO2, 14)
		contorno(f, item.aura:Lerp(PRETO, 0.2), 3)
		local luz = quadro(f, UDim2.fromOffset(6, 6), UDim2.new(1, -12, 0, 130), CLARO, 12)
		novo("UIGradient", luz, { Color = Modelos.corAura(item), Transparency = NumberSequence.new(0.3, 0.8), Rotation = 60 })
		vitrines[k] = { campo = "taco", n = n, y = 224, v = vitrine(f, UDim2.fromOffset(6, 6), UDim2.new(1, -12, 0, 130)) }
		rotulo(f, item.nome, UDim2.fromOffset(4, 138), UDim2.new(1, -8, 0, 28), 16)
		local b = botao(f, "", UDim2.fromOffset(12, 170), UDim2.new(1, -24, 0, 40), VERDE, 17, function()
			if estado and estado.passes[item.id] then -- já é sua: põe ou tira
				enviar("visual", { campo = "taco", n = if estado.visual.taco == n then estado.taco else n })
			else
				enviar("comprar", item.id)
			end
		end)
		local t = botao(f, "", UDim2.fromOffset(12, 216), UDim2.new(1, -24, 0, 34), rgb(90, 110, 255), 13, function()
			enviar("visual", { campo = "taco", n = if estado and estado.visual.taco == n then estado.taco else n })
		end)
		table.insert(botoesLoja, { item = item, botao = b, n = n, testar = t })
	end
	sobDemanda(lista, ui.painelLoja, 500, vitrines, function()
		return true
	end)
	atualizarLoja()
end

-- PAINEL DO DONO: os poderes que só quem criou o jogo tem. Os outros jogadores nem recebem o botão.
local botoesDono: { [string]: TextButton } = {}
local function atualizarDono()
	ui.dono.Visible = estado.dono == true
	if estado.dono then
		for id, b in botoesDono do
			local sim = estado.poderes[id] == true
			b.Text = if sim then "✅ LIGADO" else "LIGAR"
			b.BackgroundColor3 = if sim then VERDE else CINZA
		end
	end
	local voando = estado.dono == true and estado.poderes.voar == true
	ui.sobe.Visible, ui.desce.Visible = voando, voando
	if not voando then
		Voo.subindo, Voo.descendo = false, false
	end
end
local function montarDono()
	local lista
	ui.painelDono, lista = criarPainel("👑 Painel do Dono", 760, 570, rgb(255, 170, 30))
	botao(lista, "LIGAR TUDO", UDim2.fromOffset(6, 6), UDim2.fromOffset(346, 44), VERDE, 20, function()
		enviar("poder", { id = "todos", ligar = true })
	end)
	botao(lista, "DESLIGAR TUDO", UDim2.fromOffset(364, 6), UDim2.fromOffset(346, 44), VERMELHO, 20, function()
		enviar("poder", { id = "todos", ligar = false })
	end)
	for k, p in Poderes.lista do
		local f = quadro(lista, UDim2.fromOffset(4 + (k - 1) % 2 * 358, 62 + (k - 1) // 2 * 108), UDim2.fromOffset(350, 98), FUNDO2, 14)
		contorno(f, OURO:Lerp(PRETO, 0.35), 3)
		rotulo(f, p.icone, UDim2.fromOffset(6, 8), UDim2.fromOffset(58, 58), 40)
		rotulo(f, p.nome, UDim2.fromOffset(68, 6), UDim2.new(1, -74, 0, 24), 17, OURO, ESQ)
		rotulo(f, p.texto, UDim2.fromOffset(68, 30), UDim2.new(1, -76, 0, 32), 12, nil, ESQ)
		botoesDono[p.id] = botao(f, "LIGAR", UDim2.new(0, 68, 1, -34), UDim2.new(1, -80, 0, 28), CINZA, 15, function()
			if estado and estado.dono then
				enviar("poder", { id = p.id, ligar = not estado.poderes[p.id] })
			end
		end)
	end
	-- subir e descer no voo: segurar o botão
	for k, l in { { "sobe", "▲", "subindo" }, { "desce", "▼", "descendo" } } do
		local b = botao(ui.escala, l[2], UDim2.new(1, -182 + (k - 1) * 88, 0, 404), UDim2.fromOffset(78, 58), AZUL, 28, function() end)
		b.Visible = false
		ui[l[1]] = b
		local function apertar(sim: boolean)
			return function(entrada: InputObject)
				if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.UserInputType == Enum.UserInputType.Touch then
					(Voo :: any)[l[3]] = sim
				end
			end
		end
		b.InputBegan:Connect(apertar(true))
		b.InputEnded:Connect(apertar(false))
	end
end

local function linha(lista: Instance, y: number, alto: number): Frame
	local f = quadro(lista, UDim2.fromOffset(3, y + 3), UDim2.new(1, -18, 0, alto), FUNDO2, 14)
	contorno(f, rgb(28, 22, 72), 3)
	brilho(f)
	filete(f, 11, 0.75)
	return f
end
local linhasMelhorias: { [string]: any }, linhasBiomas: { any }, linhasHalteres: { any } = {}, {}, {}
local travas: { Frame } = {}
local function montarPaineis()
	local lista
	ui.painelMelhorias, lista = criarPainel("Melhorias", 560, 330, LARANJA)
	for i, id in Config.ordemMelhorias do
		local m = Config.melhorias[id]
		local f = linha(lista, (i - 1) * 84, 76)
		local nome = rotulo(f, "", UDim2.fromOffset(16, 10), UDim2.new(1, -190, 0, 28), 21, nil, ESQ)
		rotulo(f, m.texto, UDim2.fromOffset(16, 40), UDim2.new(1, -190, 0, 24), 14, FRACO, ESQ)
		local b = botao(f, "", UDim2.new(1, -158, 0, 16), UDim2.fromOffset(144, 44), VERDE, 18, function()
			enviar("melhorar", id)
		end)
		linhasMelhorias[id] = { nome = nome, botao = b }
	end
	ui.painelBiomas, lista = criarPainel("Biomas", 660, 560, VERDE)
	local fotos: { any } = {}
	for i, b in Config.biomas do
		local y = (i - 1) * 124
		local f = linha(lista, y, 116)
		local foto = quadro(f, UDim2.fromOffset(9, 9), UDim2.fromOffset(196, 98), b.chao, 12)
		contorno(foto, CLARO, 3)
		-- o CanvasGroup desenha a foto uma vez só e guarda pronta
		local v = novo("CanvasGroup", foto, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
		novo("UICorner", v, { CornerRadius = UDim.new(0, 12) })
		fotos[i] = { campo = "bioma", n = i, y = y, v = v }
		local trava = quadro(foto, UDim2.new(), UDim2.fromScale(1, 1), rgb(16, 10, 44), 12)
		trava.BackgroundTransparency = 0.6
		rotulo(trava, "🔒", UDim2.new(), UDim2.fromScale(1, 1), 34)
		local numero = quadro(foto, UDim2.fromOffset(-5, -5), UDim2.fromOffset(32, 32), b.chao:Lerp(b.enfeiteCor, 0.3), 16)
		contorno(numero, CLARO, 3)
		rotulo(numero, tostring(i), UDim2.new(), UDim2.fromScale(1, 1), 18)
		travas[i] = trava
		rotulo(f, b.nome, UDim2.fromOffset(220, 14), UDim2.new(1, -378, 0, 28), 20, nil, ESQ)
		rotulo(f, "⛳ Buraco dourado: " .. b.metros .. " m", UDim2.fromOffset(220, 48), UDim2.new(1, -378, 0, 22), 14, FRACO, ESQ)
		rotulo(f, "💵 Prêmio: $" .. Formulas.curto(b.premio * 6), UDim2.fromOffset(220, 74), UDim2.new(1, -378, 0, 22), 15, rgb(150, 255, 140), ESQ)
		linhasBiomas[i] = botao(f, "", UDim2.new(1, -150, 0, 39), UDim2.fromOffset(138, 38), VERDE, 16, function()
			enviar("viajar", i)
			if estado and i <= estado.liberado then
				abrir(nil)
			end
		end)
	end
	sobDemanda(lista, ui.painelBiomas, 500, fotos, function()
		return true
	end)
	ui.painelHalteres, lista = criarPainel("🏋️ Halteres", 600, 540, ROXO)
	local vitrines: { any } = {}
	for i, h in Config.halteres do
		local f = linha(lista, (i - 1) * 84, 76)
		-- brilho da aura atrás do halter
		local luz = quadro(f, UDim2.fromOffset(5, 5), UDim2.fromOffset(94, 66), CLARO, 14)
		novo("UIGradient", luz, { Color = Modelos.corAura(h), Transparency = NumberSequence.new(0.25, 0.75), Rotation = 45 })
		vitrines[i] = { campo = "halter", n = i, y = (i - 1) * 84, v = vitrine(f, UDim2.fromOffset(6, 3), UDim2.fromOffset(92, 70)) }
		rotulo(f, h.nome, UDim2.fromOffset(106, 10), UDim2.new(1, -266, 0, 28), 19, nil, ESQ)
		rotulo(f, "+" .. Formulas.curto(h.treino) .. " força por treino", UDim2.fromOffset(106, 40), UDim2.new(1, -266, 0, 24), 15, rgb(255, 190, 90), ESQ)
		linhasHalteres[i] = botao(f, "", UDim2.new(1, -150, 0, 16), UDim2.fromOffset(138, 44), VERDE, 17, function()
			if estado and i == estado.halter + 1 then
				enviar("evoluirHalter")
			end
		end)
	end
	sobDemanda(lista, ui.painelHalteres, 480, vitrines, function()
		return true
	end)
	montarColecao()
	montarLoja()
	montarDono()
	ui.painelRenascer, lista = criarPainel("Renascer", 460, 260, ROXO)
	rotulo(lista, "Você volta ao começo com o Taco Simples e a Bola Comum, mas ganha +100% de dinheiro e de força nos treinos PARA SEMPRE!", UDim2.new(), UDim2.new(1, -10, 0, 100), 18)
	botao(lista, "Renascer agora", UDim2.new(0.5, -110, 0, 116), UDim2.fromOffset(220, 48), ROXO, 20, function()
		enviar("renascer")
		abrir(nil)
	end)
end

---------------------------------------------------------------- VIAGEM
-- faixas coloridas cruzam a tela com o nome do bioma
function Interface.viagem(i: number)
	local b = Config.biomas[i]
	local tapa = novo("Frame", ui.escala, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20, ClipsDescendants = true })
	for k = 0, 8 do
		local lado = if k % 2 == 0 then 1 else -1
		local f = novo("Frame", tapa, { ZIndex = 20, Position = UDim2.fromScale(0, k / 9), Size = UDim2.new(1.02, 0, 1 / 9, 2), BackgroundColor3 = b.chao:Lerp(b.enfeiteCor, k / 9):Lerp(PRETO, k % 2 * 0.12) })
		brilho(f)
		TweenService:Create(f, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.In, 0, false, 0.75 + k * 0.03), { Position = UDim2.fromScale(lado * 1.1, k / 9) }):Play()
	end
	local t = rotulo(tapa, b.nome:upper(), UDim2.fromScale(0, 0.38), UDim2.fromScale(1, 0.2), 92)
	t.ZIndex = 21
	local e = novo("UIScale", t, { Scale = 0.3 })
	TweenService:Create(e, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(0.95, function()
		TweenService:Create(e, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 }):Play()
	end)
	Debris:AddItem(tapa, 1.7)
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

function Interface.evoluiu(d: any, noMundo: boolean?)
	local info = (if d.campo == "taco" then Config.tacos elseif d.campo == "halter" then Config.halteres else Config.bolas)[d.n]
	Interface.letreiro("EVOLUIU!", info.nome, OURO, true)
	if noMundo then
		return -- a cerimônia no campo já mostra o item (veja Magia.evoluir)
	end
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

-- confete colorido caindo quando a bola entra
function Interface.confete(quantos: number)
	for k = 1, quantos do
		local x = math.random()
		local cor = ({ ROSA, AZUL, OURO, VERDE, LARANJA, ROXO })[k % 6 + 1]
		local p = quadro(ui.escala, UDim2.new(x, 0, 0, -30), UDim2.fromOffset(10 + k % 3 * 4, 16), cor, if k % 4 == 0 then 8 else 3)
		p.Rotation = math.random(0, 180)
		local tempo = 1.3 + math.random() * 1.2
		TweenService:Create(p, TweenInfo.new(tempo, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Position = UDim2.new(x + (math.random() - 0.5) * 0.2, 0, 1, 40), Rotation = p.Rotation + math.random(-500, 500) }):Play()
		Debris:AddItem(p, tempo)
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
		return "👉 Vá para " .. Config.biomas[estado.bioma + 1].nome .. " em BIOMAS: prêmios maiores!"
	elseif Formulas.alcance(estado) < b.longe * 1.03 then
		return "💪 Treine e evolua até alcançar " .. b.metros .. " m: o buraco DOURADO libera o próximo bioma"
	end
	return "⛳ Acerte o buraco DOURADO para liberar o próximo bioma!"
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
	ui.forca.Text = Formulas.curto(estado.forca)
	ui.alcance.Text = "até " .. (if estado.forca >= Poderes.INFINITO then "∞" else tostring(math.floor(Formulas.alcance(estado)))) .. " m"
	ui.dica.Text = dica()
	ui.renascer.Visible = Formulas.podeRenascer(estado)
	atualizarColecao()
	atualizarLoja()
	atualizarDono()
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
		travas[i].Visible = i > estado.liberado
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
	for _, g in girando do -- a câmera dá a volta no item: bem mais leve do que girar todas as peças
		local a = if g.mascote then math.sin(os.clock() * 1.6) * 0.35 elseif g.inteira then os.clock() * 0.8 else math.sin(os.clock() * 0.9) * 0.6
		local centro = CFrame.new(g.meio)
		g.camera.CFrame = centro * CFrame.Angles(0, a, 0) * centro:Inverse() * g.base
	end
	if ui.raios.Visible then
		ui.raios.Rotation = os.clock() * 40 % 360
	end
	local fase, valor = Golfe.fase, Golfe.valor
	local livre = fase == "livre"
	ui.baixo.Visible = livre
	ui.toque.Visible = fase == "mira" or fase == "forca"
	ui.medidor.Visible = fase == "forca"
	ui.barraNivel.Visible = not ui.toque.Visible
	ui.instrucao.Visible = ui.toque.Visible
	if ui.toque.Visible then
		local k = Golfe.noAlvo
		local nome = if k == 3 then "DOURADO" elseif k then "x" .. Config.biomas[1].buracos[k].premio else ""
		if fase == "mira" then
			ui.instrucaoTexto.Text = if k then "👆 TOQUE AGORA!" else "Espere a linha ficar VERDE"
		else
			ui.instrucaoTexto.Text = if k then "👆 TOQUE! BURACO " .. nome else "Pare na faixa COLORIDA"
			ui.nivelForca.Size = UDim2.fromScale(1, valor)
			ui.agulha.Position = UDim2.fromScale(0.5, 1 - valor)
			ui.agulha.BackgroundColor3 = if k then rgb(120, 255, 110) else CLARO
			for q = 1, 3 do
				ui.faixas[q].Visible = false
			end
			for _, z in Golfe.zonas do
				local f = ui.faixas[z.k]
				f.Visible = true
				f.Position, f.Size = UDim2.fromScale(0, 1 - z.ate), UDim2.fromScale(1, z.ate - z.de)
			end
		end
		ui.instrucao.BackgroundColor3 = if k then VERDE else ROXO
		ui.instrucaoEscala.Scale = if k then 1.05 + math.sin(os.clock() * 14) * 0.03 else 1
	end
	if estado and ui.contado then
		-- o dinheiro sobe contando até o valor certo
		local falta = estado.dinheiro - ui.contado
		ui.contado = if math.max(ui.contado, estado.dinheiro) >= Poderes.INFINITO or math.abs(falta) < math.max(1, estado.dinheiro * 0.002) then estado.dinheiro else ui.contado + falta * 0.16
		local texto = "$" .. Formulas.curto(math.floor(ui.contado))
		if ui.dinheiro.Text ~= texto then
			ui.dinheiro.Text = texto
		end
	end
	local t = os.clock()
	for k, d in ui.desenhos do -- os desenhos do menu balançam, um de cada vez
		local s = (t * 0.8 - k * 0.35) % 3.2
		d.Rotation = if s < 0.6 then math.sin(s / 0.6 * math.pi * 4) * 14 * (1 - s / 0.6) else 0
		d.Position = UDim2.fromOffset(0, 4 + math.sin(t * 2 + k) * 1.5)
	end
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
	ui.uiScale = uiScale
	local function ajustar()
		local t = tela.AbsoluteSize
		local s = math.clamp(math.min(t.Y / 680, t.X / 1000), 0.4, 1.4)
		uiScale.Scale = s
		ui.escala.Size = UDim2.fromScale(1 / s, 1 / s)
	end
	tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
	-- versão do arquivo, para saber se é o mais novo
	local versao = rotulo(ui.escala, Config.VERSAO, UDim2.new(1, -8, 1, -4), UDim2.fromOffset(120, 18), 13, nil, Enum.TextXAlignment.Right)
	versao.Name, versao.AnchorPoint, versao.TextTransparency = "Versao", Vector2.new(1, 1), 0.25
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
	-- três pílulas com ícone redondo: dinheiro, força e distância
	local function pilula(y: number, largura: number, alto: number, icone: string, cor: Color3, tamanho: number): (TextLabel, Frame)
		local f = quadro(ui.escala, UDim2.new(0, 34, 1, y), UDim2.fromOffset(largura, alto), rgb(30, 22, 78), math.floor(alto / 2))
		f.AnchorPoint = Vector2.new(0, 1)
		f.BackgroundTransparency = 0.12
		contorno(f, PRETO, 4)
		brilho(f)
		filete(f, math.floor(alto / 2) - 4, 0.8)
		local t = rotulo(f, "", UDim2.fromOffset(alto * 0.5 + 16, 0), UDim2.new(1, -alto * 0.5 - 22, 1, 0), tamanho, cor:Lerp(CLARO, 0.35), ESQ)
		local bola = quadro(f, UDim2.new(0, 2, 0.5, 0), UDim2.fromOffset(alto + 10, alto + 10), cor, math.floor(alto / 2) + 5)
		bola.AnchorPoint = Vector2.new(0.5, 0.5)
		contorno(bola, PRETO, 4)
		brilho(bola)
		reflexo(bola, math.floor(alto / 2))
		filete(bola, math.floor(alto / 2) + 1, 0.4)
		rotulo(bola, icone, UDim2.new(), UDim2.fromScale(1, 1), math.floor(alto * 0.62))
		return t, f
	end
	local caixa: Frame
	ui.dinheiro, caixa = pilula(-18, 206, 50, "💵", rgb(60, 215, 75), 30)
	ui.dinheiroEscala = novo("UIScale", ui.dinheiro, {})
	ui.renda = rotulo(caixa, "", UDim2.new(1, 10, 0.5, -12), UDim2.fromOffset(100, 24), 17, OURO, ESQ)
	ui.forca = pilula(-88, 172, 40, "💪", rgb(255, 135, 40), 25)
	ui.alcance = pilula(-146, 150, 34, "⛳", rgb(50, 165, 255), 18)

	-- barra de nível
	local x = quadro(ui.escala, UDim2.new(0.5, 0, 1, -14), UDim2.fromOffset(470, 40), rgb(34, 32, 66), 14)
	x.AnchorPoint = Vector2.new(0.5, 1)
	contorno(x, PRETO, 4)
	ui.xpEscala = novo("UIScale", x, {})
	ui.barraNivel = x
	ui.xpBarra = quadro(x, UDim2.new(), UDim2.fromScale(0.04, 1), rgb(200, 80, 255), 14)
	brilho(ui.xpBarra)
	filete(x, 10, 0.7)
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

	ui.faixaDica = quadro(ui.escala, UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(500, 42), rgb(30, 22, 78), 21)
	ui.faixaDica.AnchorPoint = Vector2.new(0.5, 0)
	ui.faixaDica.BackgroundTransparency = 0.2
	contorno(ui.faixaDica, PRETO, 3)
	filete(ui.faixaDica, 17, 0.75)
	ui.dica = rotulo(ui.faixaDica, "", UDim2.fromOffset(16, 0), UDim2.new(1, -32, 1, 0), 15, rgb(255, 245, 170))

	ui.desenhos = {}
	local function menu(i: number, texto: string, cor: Color3, f: () -> ()): TextButton
		-- quadradinho com o desenho grande em cima e o nome embaixo
		local icone, nome = string.match(texto, "^(%S+) (.+)$")
		local b = botao(ui.escala, "", UDim2.fromOffset(16 + (i - 1) % 2 * 94, 152 + (i - 1) // 2 * 84), UDim2.fromOffset(84, 74), cor, 18, f)
		b.Name = texto
		table.insert(ui.desenhos, rotulo(b, icone or "", UDim2.fromOffset(0, 4), UDim2.new(1, 0, 0, 42), 34))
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
	menu(7, "❓ Ajuda", rgb(90, 110, 255), function()
		abrir(nil)
		if Interface.aoPedirAjuda then
			Interface.aoPedirAjuda()
		end
	end)
	varredura(menu(8, "💎 Loja", rgb(40, 170, 255), function()
		abrir(ui.painelLoja)
		buscarPrecos()
	end))
	-- só aparece para quem criou o jogo
	ui.dono = menu(10, "👑 Dono", rgb(255, 170, 30), function()
		abrir(ui.painelDono)
	end)
	ui.dono.Position, ui.dono.Visible = UDim2.fromOffset(206, 84), false
	ui.renascer = menu(9, "🌟 Renascer", rgb(255, 170, 30), function()
		abrir(ui.painelRenascer)
	end)
	ui.renascer.AnchorPoint, ui.renascer.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 60) -- em destaque, no alto da tela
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
	ui.tacada = botao(ui.baixo, "TACADA!", UDim2.fromOffset(170, 0), UDim2.fromOffset(210, 76), VERDE, 32, function()
		if estado and painelAberto == nil then
			Golfe.comecar(estado)
		end
	end)
	varredura(ui.tacada)
	ui.auto = botao(ui.baixo, "", UDim2.fromOffset(390, 0), UDim2.fromOffset(80, 76), CINZA, 14, function()
		autoTreino = not autoTreino
	end)

	-- barra de força: as faixas coloridas mostram onde parar para acertar cada buraco
	ui.medidor = quadro(ui.escala, UDim2.new(0.5, 210, 0.5, 16), UDim2.fromOffset(64, 340), rgb(38, 30, 92), 18)
	ui.medidor.AnchorPoint = Vector2.new(0, 0.5)
	contorno(ui.medidor, PRETO, 5)
	filete(ui.medidor, 14, 0.6)
	local trilho = novo("Frame", ui.medidor, { Position = UDim2.fromOffset(9, 9), Size = UDim2.new(1, -18, 1, -18), BackgroundTransparency = 1 })
	ui.nivelForca = quadro(trilho, UDim2.fromScale(0, 1), UDim2.fromScale(1, 0), CLARO, 8)
	ui.nivelForca.AnchorPoint = Vector2.new(0, 1)
	ui.nivelForca.BackgroundTransparency = 0.7
	ui.faixas = {}
	for k = 1, 3 do
		local z = quadro(trilho, UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.1), COR_BURACO[k], 8)
		contorno(z, PRETO, 2)
		brilho(z)
		rotulo(z, "x" .. ({ "1", "2.5", "6" })[k], UDim2.new(), UDim2.fromScale(1, 1), 17)
		z.Visible = false
		ui.faixas[k] = z
	end
	ui.agulha = quadro(trilho, UDim2.fromScale(0.5, 1), UDim2.new(1, 34, 0, 10), CLARO, 5)
	ui.agulha.AnchorPoint = Vector2.new(0.5, 0.5)
	ui.agulha.ZIndex = 4
	contorno(ui.agulha, PRETO, 4)
	ui.instrucao = quadro(ui.escala, UDim2.new(0.5, 0, 1, -34), UDim2.fromOffset(560, 74), ROXO, 24)
	ui.instrucao.AnchorPoint = Vector2.new(0.5, 1)
	contorno(ui.instrucao, PRETO, 5)
	relevo(ui.instrucao)
	filete(ui.instrucao, 20, 0.5)
	ui.instrucaoTexto = rotulo(ui.instrucao, "", UDim2.new(), UDim2.new(1, 0, 1, -8), 30)
	ui.instrucaoEscala = novo("UIScale", ui.instrucao, {})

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

-- peças usadas pelo tutorial
Interface.ui = ui
Interface.novo, Interface.quadro2, Interface.rotulo, Interface.botao = novo, quadro, rotulo, botao
Interface.contorno, Interface.filete, Interface.brilho, Interface.vitrine, Interface.mostrar = contorno, filete, brilho, vitrine, mostrar

return Interface
