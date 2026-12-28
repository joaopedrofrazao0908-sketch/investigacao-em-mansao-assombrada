-- INTERFACE: tudo que aparece na tela.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Compartilhado = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Construtor = require(Compartilhado:WaitForChild("Construtor"))
local Interface = {}

local FUNDO = Color3.fromRGB(28, 24, 40)
local FUNDO2 = Color3.fromRGB(46, 40, 64)
local CLARO = Color3.fromRGB(245, 240, 255)
local FRACO = Color3.fromRGB(175, 165, 200)
local VERDE = Color3.fromRGB(80, 190, 110)
local ROXO = Color3.fromRGB(125, 85, 230)
local OURO = Color3.fromRGB(255, 205, 80)
local VERMELHO = Color3.fromRGB(225, 70, 75)

local tela: ScreenGui
local estado: any
local enviar: (string, any?) -> ()
local ui: any = {}
local recargas: { [string]: number } = {}
local cartoes: { [string]: any } = {}
local linhasMundos: { any } = {}
local painelAberto: Frame?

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
	novo("UICorner", f, { CornerRadius = UDim.new(0, raio or 10) })
	return f
end

local function rotulo(pai: Instance, texto: string, pos: UDim2, tam: UDim2, tamanho: number, cor: Color3?, alinhar: Enum.TextXAlignment?): TextLabel
	return novo("TextLabel", pai, {
		Text = texto, Position = pos, Size = tam, TextSize = tamanho, TextColor3 = cor or CLARO, BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne, TextXAlignment = alinhar or Enum.TextXAlignment.Center, TextWrapped = true,
	})
end

local function botao(pai: Instance, texto: string, pos: UDim2, tam: UDim2, cor: Color3, tamanho: number, aoClicar: () -> ()): TextButton
	local b = novo("TextButton", pai, {
		Text = texto, Position = pos, Size = tam, BackgroundColor3 = cor, TextSize = tamanho, TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.FredokaOne, AutoButtonColor = true, TextWrapped = true,
	})
	novo("UICorner", b, { CornerRadius = UDim.new(0, 10) })
	b.Activated:Connect(aoClicar)
	return b
end

local function barra(pai: Instance, y: number, altura: number, cor: Color3): (Frame, TextLabel)
	local f = quadro(pai, UDim2.new(0, 12, 0, y), UDim2.new(1, -24, 0, altura), Color3.fromRGB(15, 12, 22), 8)
	local cheio = quadro(f, UDim2.new(), UDim2.fromScale(1, 1), cor, 8)
	local t = rotulo(f, "", UDim2.new(), UDim2.fromScale(1, 1), altura - 5)
	t.TextStrokeTransparency = 0.5
	return cheio, t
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

local function criarPainel(titulo: string, largura: number, altura: number): (Frame, ScrollingFrame)
	local p = quadro(ui.escala, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(largura, altura), FUNDO, 16)
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Visible = false
	p.Active = true
	p.ZIndex = 5
	novo("UIStroke", p, { Color = ROXO, Thickness = 3 })
	rotulo(p, titulo, UDim2.fromOffset(20, 10), UDim2.new(1, -90, 0, 36), 28, nil, Enum.TextXAlignment.Left)
	botao(p, "X", UDim2.new(1, -52, 0, 10), UDim2.fromOffset(40, 36), VERMELHO, 22, function()
		abrir(nil)
	end)
	local rolagem = novo("ScrollingFrame", p, {
		Position = UDim2.fromOffset(14, 56), Size = UDim2.new(1, -28, 1, -68), BackgroundTransparency = 1,
		ScrollBarThickness = 8, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	})
	return p, rolagem
end

---------------------------------------------------------------- EVOLUÇÕES
local function miniatura(pai: Instance, evo: any): ViewportFrame
	local v = novo("ViewportFrame", pai, {
		Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 88), BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(150, 145, 160), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-0.4, -1, 0.7),
	})
	local modelo = Construtor.criar(evo.visual, 1, evo.id)
	modelo.Parent = v
	local camera = novo("Camera", v, { FieldOfView = 40 })
	local altura = modelo:GetAttribute("Altura") :: number
	local meio = Vector3.new(0, altura * 0.08, 0.2)
	camera.CFrame = CFrame.lookAt(meio + Vector3.new(0.55, 0.3, -0.85).Unit * (5.5 + altura * 1.1), meio)
	v.CurrentCamera = camera
	return v
end

local function montarEvolucoes()
	if next(cartoes) then
		return
	end
	local y = 0
	local function linha(titulo: string, cor: Color3, ids: { string })
		rotulo(ui.listaEvo, titulo, UDim2.fromOffset(4, y), UDim2.new(1, -20, 0, 26), 18, cor, Enum.TextXAlignment.Left)
		y += 30
		for i, id in ids do
			local evo = Config.evolucoes[id]
			local c = quadro(ui.listaEvo, UDim2.fromOffset((i - 1) * 148, y), UDim2.fromOffset(140, 176), FUNDO2, 12)
			local borda = novo("UIStroke", c, { Color = cor, Thickness = 2, Transparency = 0.6 })
			local mini = miniatura(c, evo)
			rotulo(c, evo.nome, UDim2.fromOffset(4, 92), UDim2.new(1, -8, 0, 36), 15)
			local b = botao(c, "", UDim2.new(0, 8, 1, -40), UDim2.new(1, -16, 0, 32), VERDE, 15, function()
				if estado and Formulas.podeEvoluir(estado.evolucao, id, estado.nivel) then
					enviar("evoluir", id)
					abrir(nil)
				end
			end)
			cartoes[id] = { botao = b, borda = borda, mini = mini, evo = evo }
		end
		y += 186
	end
	linha("Começo da jornada", CLARO, { "gosma", "larva", "lagarto" })
	for _, l in Config.ordemLinhagens do
		local info = Config.linhagens[l]
		linha("Linhagem " .. info.nome .. ": " .. info.passiva, info.cor, { l .. 1, l .. 2, l .. 3, l .. 4, l .. 5 })
	end
end

local function atualizarEvolucoes()
	if not estado then
		return
	end
	local atual = Config.evolucoes[estado.evolucao]
	for id, c in cartoes do
		local evo = c.evo
		local texto, cor, apagado = "Nível " .. evo.nivel, Color3.fromRGB(80, 74, 100), false
		if id == estado.evolucao then
			texto, cor = "VOCÊ", ROXO
		elseif Formulas.podeEvoluir(estado.evolucao, id, estado.nivel) then
			texto, cor = "EVOLUIR!", VERDE
		elseif evo.estagio < atual.estagio and (not evo.linhagem or evo.linhagem == atual.linhagem) then
			texto = "Superada"
		elseif atual.linhagem and evo.linhagem and evo.linhagem ~= atual.linhagem then
			texto, apagado = "Outro caminho", true
		end
		c.botao.Text = texto
		c.botao.BackgroundColor3 = cor
		c.borda.Transparency = if id == estado.evolucao or cor == VERDE then 0 else 0.7
		c.mini.ImageTransparency = if apagado then 0.65 else 0
	end
end

---------------------------------------------------------------- MUNDOS
local function montarMundos()
	for i, m in Config.mundos do
		local f = quadro(ui.listaMundos, UDim2.fromOffset(0, (i - 1) * 74), UDim2.new(1, -14, 0, 66), FUNDO2, 12)
		quadro(f, UDim2.fromOffset(8, 8), UDim2.fromOffset(50, 50), m.chao:Lerp(m.enfeiteCor, 0.35), 25)
		rotulo(f, tostring(i), UDim2.fromOffset(8, 8), UDim2.fromOffset(50, 50), 26)
		rotulo(f, m.nome, UDim2.fromOffset(70, 8), UDim2.new(1, -230, 0, 26), 20, nil, Enum.TextXAlignment.Left)
		local detalhe = rotulo(f, "", UDim2.fromOffset(70, 34), UDim2.new(1, -230, 0, 24), 14, FRACO, Enum.TextXAlignment.Left)
		local b = botao(f, "", UDim2.new(1, -150, 0, 14), UDim2.fromOffset(138, 38), VERDE, 17, function()
			enviar("viajar", i)
			if estado and Formulas.mundoLiberado(i, estado.nivel, estado.chefes) then
				abrir(nil)
			end
		end)
		linhasMundos[i] = { botao = b, detalhe = detalhe }
	end
end

local function atualizarMundos()
	for i, l in linhasMundos do
		local m = Config.mundos[i]
		local livre = Formulas.mundoLiberado(i, estado.nivel, estado.chefes)
		local venceu = estado.chefes[tostring(i)]
		l.detalhe.Text = "Nível " .. m.niveis[1] .. " a " .. m.niveis[2] .. "  |  " .. (if venceu then "Chefão derrotado" else "Chefão: " .. m.chefe.nome)
		if estado.zona == i then
			l.botao.Text, l.botao.BackgroundColor3 = "Você está aqui", ROXO
		elseif livre then
			l.botao.Text, l.botao.BackgroundColor3 = "Viajar", VERDE
		else
			l.botao.Text = if estado.nivel < m.nivel then "Nível " .. m.nivel else "Vença o chefão"
			l.botao.BackgroundColor3 = Color3.fromRGB(80, 74, 100)
		end
	end
end

---------------------------------------------------------------- HABILIDADES
function Interface.usar(id: string)
	if not estado then
		return
	end
	local hab = Config.habilidades[id]
	local agora = os.clock()
	if Config.evolucoes[estado.evolucao].estagio < hab.estagio or agora < (recargas[id] or 0) then
		return
	end
	local corpo = Players.LocalPlayer.Character
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return
	end
	recargas[id] = agora + hab.recarga
	enviar("habilidade", id)
end

local function montarHabilidades()
	local toque = UserInputService.TouchEnabled
	local n = #Config.ordemHabilidades
	local faixa = novo("Frame", ui.escala, {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(n * 86 - 8, 78), BackgroundTransparency = 1,
	})
	ui.habilidades = {}
	for i, id in Config.ordemHabilidades do
		local hab = Config.habilidades[id]
		local b = botao(faixa, "", UDim2.fromOffset((i - 1) * 86, 0), UDim2.fromOffset(78, 78), FUNDO2, 14, function()
			Interface.usar(id)
		end)
		b.ClipsDescendants = true
		local borda = novo("UIStroke", b, { Color = ROXO, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		local sombra = novo("Frame", b, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.45 })
		local nome = rotulo(b, "", UDim2.fromOffset(3, 24), UDim2.new(1, -6, 0, 34), 13)
		rotulo(b, if toque then "" else hab.tecla, UDim2.fromOffset(6, 3), UDim2.new(1, -12, 0, 18), 13, OURO, Enum.TextXAlignment.Left)
		local tempo = rotulo(b, "", UDim2.fromOffset(0, 58), UDim2.new(1, 0, 0, 18), 14, FRACO)
		ui.habilidades[id] = { nome = nome, tempo = tempo, sombra = sombra, borda = borda, botao = b }
	end
end

local function atualizarHabilidades()
	local evo = Config.evolucoes[estado.evolucao]
	for id, h in ui.habilidades do
		local hab = Config.habilidades[id]
		h.livre = evo.estagio >= hab.estagio
		h.nome.Text = if h.livre then Formulas.nomeHabilidade(id, evo) else "Bloqueada"
		h.nome.TextColor3 = if h.livre then CLARO else FRACO
		h.borda.Color = if h.livre then (if evo.linhagem then Config.linhagens[evo.linhagem].cor else VERDE) else Color3.fromRGB(70, 65, 85)
		h.tempo.Text = if h.livre then "" else "Forma " .. hab.estagio
	end
end

---------------------------------------------------------------- AVISOS
local CORES_AVISO = { nivel = OURO, evolucao = Color3.fromRGB(150, 255, 170), chefe = OURO, mundo = Color3.fromRGB(140, 215, 255), erro = Color3.fromRGB(255, 125, 115), arena = Color3.fromRGB(255, 165, 95) }
local avisos: { TextLabel } = {}

function Interface.avisar(texto: string, tipo: string)
	if tipo == "contagem" then
		ui.contagem.Text = texto
		ui.contagem.TextTransparency = 0
		ui.contagem.TextStrokeTransparency = 0
		TweenService:Create(ui.contagem, TweenInfo.new(0.9), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		return
	end
	local t = rotulo(ui.avisos, texto, UDim2.new(), UDim2.new(1, 0, 0, 32), 25, CORES_AVISO[tipo] or CLARO)
	t.TextStrokeTransparency = 0.2
	t.LayoutOrder = math.floor(os.clock() * 100)
	table.insert(avisos, t)
	if #avisos > 4 then
		table.remove(avisos, 1):Destroy()
	end
	task.delay(3.5, function()
		if t.Parent then
			TweenService:Create(t, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			task.wait(0.5)
			local i = table.find(avisos, t)
			if i then
				table.remove(avisos, i)
			end
			t:Destroy()
		end
	end)
end

function Interface.morri()
	Interface.avisar("Você foi derrotado! Renascendo em 3 segundos...", "erro")
end

---------------------------------------------------------------- ESTADO
local function objetivo(): string
	if estado.zona == "arena" then
		return "Seja o último de pé!"
	end
	local opcoes = Formulas.proximasEvolucoes(estado.evolucao)
	if opcoes[1] and estado.nivel >= opcoes[1].nivel then
		return "Evolua para sua próxima forma!"
	end
	if Formulas.podeRenascer(estado.nivel, estado.chefes) then
		return "Renasça para ficar ainda mais forte"
	end
	local i = estado.zona
	local m = Config.mundos[i]
	if not estado.chefes[tostring(i)] then
		if estado.nivel >= m.niveis[2] then
			return "Derrote o chefão " .. m.chefe.nome
		end
	else
		local seguinte = Config.mundos[i + 1]
		if seguinte and estado.nivel >= seguinte.nivel then
			return "Viaje para " .. seguinte.nome
		end
	end
	if opcoes[1] then
		return "Derrote criaturas: nova forma no nível " .. opcoes[1].nivel
	end
	return "Derrote criaturas e ganhe XP"
end

function Interface.atualizar(novoEstado: any)
	estado = novoEstado
	local evo = Config.evolucoes[estado.evolucao]
	ui.nome.Text = evo.nome
	ui.nivel.Text = "Nível " .. estado.nivel
	local meta = Formulas.xpProximo(estado.nivel)
	local maximo = estado.nivel >= Config.NIVEL_MAXIMO
	ui.xp.Size = UDim2.fromScale(if maximo then 1 else math.clamp(estado.xp / meta, 0, 1), 1)
	ui.xpTexto.Text = if maximo then "NÍVEL MÁXIMO" else estado.xp .. " / " .. meta .. " XP"
	ui.objetivo.Text = objetivo()
	ui.extras.Text = "Troféus: " .. estado.trofeus .. (if estado.renascimentos > 0 then "   Renascimentos: " .. estado.renascimentos else "")
	ui.arena.Text = if estado.naFila then "Sair da fila" else "Arena"
	ui.arena.Visible = estado.zona ~= "arena"
	ui.renascer.Visible = estado.zona ~= "arena" and Formulas.podeRenascer(estado.nivel, estado.chefes)

	local opcoes = Formulas.proximasEvolucoes(estado.evolucao)
	local pode = opcoes[1] ~= nil and estado.nivel >= opcoes[1].nivel and estado.zona ~= "arena"
	ui.evoluir.Visible = pode
	if pode then
		ui.evoluir.Text = if #opcoes > 1 then "ESCOLHA SUA EVOLUÇÃO!" else "EVOLUIR: " .. opcoes[1].nome
	end
	atualizarHabilidades()
	atualizarEvolucoes()
	atualizarMundos()
end

-- Chamado a cada quadro: vida, recargas e barra do chefão
function Interface.quadro()
	local corpo = Players.LocalPlayer.Character
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if hum then
		ui.vida.Size = UDim2.fromScale(math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1), 1)
		ui.vidaTexto.Text = math.ceil(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
	end
	local agora = os.clock()
	for id, h in ui.habilidades do
		if h.livre then
			local falta = (recargas[id] or 0) - agora
			h.sombra.Size = UDim2.fromScale(1, math.clamp(falta / Config.habilidades[id].recarga, 0, 1))
			h.tempo.Text = if falta > 1 then tostring(math.ceil(falta)) else ""
		else
			h.sombra.Size = UDim2.fromScale(1, 1)
		end
	end
	local mostrar = false
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raiz and ui.chefeModelo and ui.chefeModelo.Parent then
		local h = ui.chefeModelo:FindFirstChildOfClass("Humanoid")
		local r = ui.chefeModelo:FindFirstChild("HumanoidRootPart")
		if h and r and (r.Position - raiz.Position).Magnitude < 130 then
			mostrar = true
			ui.chefeNome.Text = ui.chefeModelo.Name .. "  Nv " .. tostring(ui.chefeModelo:GetAttribute("Nivel"))
			ui.chefeVida.Size = UDim2.fromScale(math.clamp(h.Health / math.max(1, h.MaxHealth), 0, 1), 1)
			ui.chefeTexto.Text = math.ceil(h.Health) .. " / " .. math.floor(h.MaxHealth)
		end
	end
	ui.chefe.Visible = mostrar
end

function Interface.iniciar(funcaoEnviar: (string, any?) -> ())
	enviar = funcaoEnviar
	tela = novo("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), { Name = "JogoTela", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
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

	-- cartão do jogador
	local c = quadro(ui.escala, UDim2.fromOffset(14, 10), UDim2.fromOffset(300, 122), FUNDO, 14)
	c.BackgroundTransparency = 0.15
	ui.nome = rotulo(c, "", UDim2.fromOffset(12, 6), UDim2.new(1, -110, 0, 26), 19, nil, Enum.TextXAlignment.Left)
	ui.nome.TextTruncate = Enum.TextTruncate.AtEnd
	ui.nome.TextWrapped = false
	ui.nivel = rotulo(c, "", UDim2.new(1, -102, 0, 6), UDim2.fromOffset(90, 26), 19, OURO, Enum.TextXAlignment.Right)
	ui.vida, ui.vidaTexto = barra(c, 36, 24, VERMELHO)
	ui.xp, ui.xpTexto = barra(c, 66, 20, ROXO)
	ui.extras = rotulo(c, "", UDim2.fromOffset(12, 92), UDim2.new(1, -24, 0, 22), 14, FRACO, Enum.TextXAlignment.Left)
	local o = quadro(ui.escala, UDim2.fromOffset(14, 138), UDim2.fromOffset(300, 40), FUNDO, 10)
	o.BackgroundTransparency = 0.35
	ui.objetivo = rotulo(o, "", UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0), 15, CLARO, Enum.TextXAlignment.Left)

	-- botões de menu
	botao(ui.escala, "Evoluções", UDim2.fromOffset(14, 188), UDim2.fromOffset(120, 42), ROXO, 17, function()
		montarEvolucoes()
		atualizarEvolucoes()
		abrir(ui.painelEvo)
	end)
	botao(ui.escala, "Mundos", UDim2.fromOffset(14, 236), UDim2.fromOffset(120, 42), Color3.fromRGB(50, 130, 200), 17, function()
		abrir(ui.painelMundos)
	end)
	ui.arena = botao(ui.escala, "Arena", UDim2.fromOffset(14, 284), UDim2.fromOffset(120, 42), Color3.fromRGB(205, 95, 50), 17, function()
		enviar("arena")
	end)
	ui.renascer = botao(ui.escala, "Renascer", UDim2.fromOffset(14, 332), UDim2.fromOffset(120, 42), Color3.fromRGB(190, 140, 30), 17, function()
		abrir(ui.painelRenascer)
	end)
	ui.renascer.Visible = false

	-- botão grande de evoluir
	ui.evoluir = botao(ui.escala, "", UDim2.new(0.5, 0, 1, -112), UDim2.fromOffset(330, 52), VERDE, 21, function()
		local opcoes = Formulas.proximasEvolucoes(estado.evolucao)
		if #opcoes == 1 then
			enviar("evoluir", opcoes[1].id)
		else
			montarEvolucoes()
			atualizarEvolucoes()
			abrir(ui.painelEvo)
		end
	end)
	ui.evoluir.AnchorPoint = Vector2.new(0.5, 1)
	ui.evoluir.Visible = false
	novo("UIStroke", ui.evoluir, { Color = OURO, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })

	-- barra do chefão
	ui.chefe = quadro(ui.escala, UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(340, 66), FUNDO, 12)
	ui.chefe.AnchorPoint = Vector2.new(0.5, 0)
	ui.chefe.BackgroundTransparency = 0.15
	ui.chefe.Visible = false
	ui.chefeNome = rotulo(ui.chefe, "", UDim2.fromOffset(8, 4), UDim2.new(1, -16, 0, 26), 18, Color3.fromRGB(255, 140, 125))
	ui.chefeVida, ui.chefeTexto = barra(ui.chefe, 34, 22, VERMELHO)
	-- o próprio mundo tem um chefe só; os outros não ficam por perto
	local function anotarChefe(m: Instance)
		if m:GetAttribute("Chefe") and estado and m:GetAttribute("Mundo") == estado.zona then
			ui.chefeModelo = m
		end
	end
	CollectionService:GetInstanceAddedSignal("Criatura"):Connect(anotarChefe)
	task.spawn(function()
		while true do
			task.wait(1)
			for _, m in CollectionService:GetTagged("Criatura") do
				anotarChefe(m)
			end
		end
	end)

	-- avisos e contagem
	ui.avisos = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 84), Size = UDim2.fromOffset(360, 180), BackgroundTransparency = 1 })
	novo("UIListLayout", ui.avisos, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
	ui.contagem = rotulo(ui.escala, "", UDim2.fromScale(0, 0.35), UDim2.fromScale(1, 0.2), 90, OURO)
	ui.contagem.TextTransparency = 1

	montarHabilidades()
	ui.painelEvo, ui.listaEvo = criarPainel("Evoluções", 790, 540)
	ui.painelMundos, ui.listaMundos = criarPainel("Mundos", 620, 530)
	montarMundos()
	local lista
	ui.painelRenascer, lista = criarPainel("Renascer", 460, 260)
	rotulo(lista, "Você volta a ser uma Gosminha no nível 1 e refaz a jornada, mas com +25% de vida, dano e XP para sempre. Dá até para escolher outra linhagem!", UDim2.new(), UDim2.new(1, -10, 0, 100), 18)
	botao(lista, "Renascer agora", UDim2.new(0.5, -110, 0, 116), UDim2.fromOffset(220, 48), Color3.fromRGB(190, 140, 30), 20, function()
		enviar("renascer")
		abrir(nil)
	end)
end

return Interface
