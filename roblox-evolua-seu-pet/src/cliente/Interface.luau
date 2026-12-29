-- INTERFACE: tudo que aparece na tela.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Compartilhado = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Pets = require(Compartilhado:WaitForChild("Pets"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Animais = require(Compartilhado:WaitForChild("Animais"))
local Animacao = require(script.Parent:WaitForChild("Animacao"))
local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Interface = {}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local FUNDO, FUNDO2 = rgb(38, 44, 82), rgb(58, 66, 118)
local CLARO, FRACO = rgb(255, 255, 255), rgb(185, 195, 230)
local VERDE, AZUL, ROXO = rgb(70, 200, 95), rgb(55, 150, 240), rgb(150, 90, 240)
local OURO, VERMELHO, CINZA = rgb(255, 200, 55), rgb(240, 75, 80), rgb(95, 100, 130)
local ESQ = Enum.TextXAlignment.Left

local tela: ScreenGui
local estado: any
local enviar: (string, any?) -> ()
local ui: any = {}
local recargas: { [number]: number } = {} -- por pet (u)
local painelAberto: Frame?
local selecionado: number?
local retratos: { any } = {} -- retratos animados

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

local function barra(pai: Instance, pos: UDim2, tam: UDim2, cor: Color3): Frame
	local f = quadro(pai, pos, tam, rgb(20, 22, 45), 6)
	return quadro(f, UDim2.new(), UDim2.fromScale(1, 1), cor, 6)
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

-- Retrato 3D de um pet. silhueta = ainda não descoberto; vivo = anima na tela
local function retrato(pai: Instance, pos: UDim2, tam: UDim2, id: string, forma: number, op: any?): ViewportFrame
	local o = op or {}
	local v = novo("ViewportFrame", pai, {
		Position = pos, Size = tam, BackgroundTransparency = 1,
		Ambient = if o.silhueta then Color3.new() else rgb(165, 165, 180), LightColor = if o.silhueta then Color3.new() else CLARO, LightDirection = Vector3.new(-0.4, -1, 0.7),
	})
	if o.silhueta then
		v.ImageColor3 = rgb(25, 28, 55)
	end
	local modelo = Animais.criar(id, forma, { escala = 1, dourado = o.dourado })
	-- as juntas só se mexem dentro de um WorldModel
	modelo.Parent = if o.vivo then novo("WorldModel", v, {}) else v
	local camera = novo("Camera", v, { FieldOfView = 36 })
	local altura = modelo:GetAttribute("AlturaRaiz") :: number
	local corpo = Pets.especies[id].corpo
	local meio = Vector3.new(0, if corpo == "aranha" or corpo == "serpente" then 0.35 else 0.4, -0.2)
	local longe = if corpo == "dragao" then 9.6 elseif corpo == "aranha" or corpo == "tartaruga" then 7.8 else 6 + altura * 0.9
	camera.CFrame = CFrame.lookAt(meio + Vector3.new(0.62, 0.32, -1).Unit * longe, meio)
	v.CurrentCamera = camera
	if o.vivo then
		table.insert(retratos, { v = v, c = Animacao.preparar(modelo) })
	end
	return v
end

local function petDe(u: any): any
	for _, p in if estado then estado.pets else {} do
		if p.u == u then
			return p
		end
	end
	return nil
end

local function modeloDe(u: number): Model?
	for modelo, c in Animacao.criaturas do
		if c.meu and modelo:GetAttribute("Uid") == u then
			return modelo
		end
	end
	return nil
end

local function chave(p: any): string
	return p.e .. p.f .. tostring(p.d)
end
local function corDe(p: any): Color3
	return if p.d then OURO else Pets.raridades[Pets.especies[p.e].raridade].cor
end

---------------------------------------------------------------- TIME (cartões embaixo)
local cartoesTime: { any } = {}
function Interface.usarHabilidade(vaga: number)
	local p = estado and petDe(estado.time[vaga])
	if not p or p.f < 2 or os.clock() < (recargas[p.u] or 0) then
		return
	end
	local m = modeloDe(p.u)
	if not m or m:GetAttribute("Caido") then
		return
	end
	recargas[p.u] = os.clock() + Pets.habilidades[Pets.especies[p.e].corpo].recarga
	enviar("habilidade", vaga)
end

local function montarTime()
	local faixa = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(3 * 158 - 8, 108), BackgroundTransparency = 1 })
	for i = 1, Pets.TIME do
		local b = botao(faixa, "", UDim2.fromOffset((i - 1) * 158, 0), UDim2.fromOffset(150, 108), FUNDO, 14, function()
			Interface.usarHabilidade(i)
		end)
		b.BackgroundTransparency = 0.12
		local borda = b:FindFirstChildOfClass("UIStroke")
		local c: any = { botao = b, borda = borda }
		c.nome = rotulo(b, "", UDim2.fromOffset(62, 4), UDim2.new(1, -66, 0, 32), 13, nil, ESQ)
		c.nivel = rotulo(b, "", UDim2.fromOffset(62, 35), UDim2.new(1, -66, 0, 16), 14, OURO, ESQ)
		c.vida = barra(b, UDim2.fromOffset(8, 58), UDim2.new(1, -16, 0, 10), VERDE)
		c.xp = barra(b, UDim2.fromOffset(8, 71), UDim2.new(1, -16, 0, 6), AZUL)
		c.fundoHab = quadro(b, UDim2.fromOffset(6, 82), UDim2.new(1, -12, 0, 21), ROXO, 7)
		c.fundoHab.ClipsDescendants = true
		c.sombra = novo("Frame", c.fundoHab, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.45 })
		c.hab = rotulo(c.fundoHab, "", UDim2.new(), UDim2.fromScale(1, 1), 12)
		cartoesTime[i] = c
	end
	ui.auto = botao(ui.escala, "", UDim2.new(0.5, 3 * 79 + 6, 1, -60), UDim2.fromOffset(78, 48), VERDE, 14, function()
		enviar("auto")
	end)
	ui.montar = botao(ui.escala, "Montar", UDim2.new(0.5, 3 * 79 + 6, 1, -116), UDim2.fromOffset(78, 48), rgb(235, 130, 45), 15, function()
		Interface.montar()
	end)
end

function Interface.montar()
	if not estado then
		return
	end
	if estado.montado ~= 0 then
		enviar("montar", estado.montado)
		return
	end
	-- monta no maior pet do time
	local melhor: any
	for _, u in estado.time do
		local p = petDe(u)
		if p and Formulas.podeMontar(p) and (not melhor or p.f > melhor.f) then
			melhor = p
		end
	end
	if melhor then
		enviar("montar", melhor.u)
	end
end

local function atualizarTime()
	local podeMontar = false
	ui.paraEvoluir = nil
	for i, c in cartoesTime do
		local p = petDe(estado.time[i])
		c.pet = p
		local vazio = p == nil
		c.nome.Text = if vazio then "Vaga livre" else Pets.especies[p.e].nome
		c.nivel.Text = if vazio then "" else "Nv " .. p.n
		c.borda.Color = if vazio then CINZA else corDe(p)
		c.fundoHab.Visible = not vazio
		if vazio then
			c.vida.Size, c.xp.Size = UDim2.fromScale(0, 1), UDim2.fromScale(0, 1)
		else
			c.xp.Size = UDim2.fromScale(if p.n >= Pets.NIVEL_MAXIMO then 1 else math.clamp(p.x / Formulas.xpProximo(p.n), 0, 1), 1)
			c.hab.Text = if p.f < 2 then "Habilidade: Jovem" else (if UserInputService.TouchEnabled then "" else i .. ": ") .. Pets.habilidades[Pets.especies[p.e].corpo].nome
			c.fundoHab.BackgroundColor3 = if p.f < 2 then CINZA else ROXO
			podeMontar = podeMontar or Formulas.podeMontar(p)
			if Formulas.podeEvoluir(p) then
				ui.paraEvoluir = p
			end
		end
		local k = if vazio then "" else chave(p)
		if c.chave ~= k then
			c.chave = k
			if c.retrato then
				c.retrato:Destroy()
				c.retrato = nil
			end
			if not vazio then
				c.retrato = retrato(c.botao, UDim2.fromOffset(2, 0), UDim2.fromOffset(60, 56), p.e, p.f, { dourado = p.d, vivo = true })
			end
		end
	end
	local fora = estado.zona ~= "arena"
	ui.auto.Text = "Auto\n" .. (if estado.auto then "LIGADO" else "deslig.")
	ui.auto.BackgroundColor3 = if estado.auto then VERDE else CINZA
	ui.auto.Visible = fora
	ui.montar.Visible = fora and (podeMontar or estado.montado ~= 0)
	ui.montar.Text = if estado.montado ~= 0 then "Descer" else "Montar"
	ui.evoluir.Visible = fora and ui.paraEvoluir ~= nil
	if ui.paraEvoluir then
		ui.evoluir.Text = "EVOLUIR " .. Pets.especies[ui.paraEvoluir.e].nome .. "!"
	end
end

---------------------------------------------------------------- MOCHILA
local cartoesPets: { [number]: any } = {}
local montandoMochila = false
local atualizarDetalhe: () -> ()

local function atualizarMochila()
	if not estado or not ui.painelPets.Visible then
		return
	end
	local ordem = table.clone(estado.pets)
	table.sort(ordem, function(a, b)
		local ta, tb = table.find(estado.time, a.u) ~= nil, table.find(estado.time, b.u) ~= nil
		if ta ~= tb then
			return ta
		end
		local pa, pb = Formulas.poder(a), Formulas.poder(b)
		return if pa ~= pb then pa > pb else a.u < b.u
	end)
	local vivos = {}
	for i, p in ordem do
		vivos[p.u] = true
		local c = cartoesPets[p.u]
		if not c then
			local b = botao(ui.listaPets, "", UDim2.new(), UDim2.fromOffset(100, 118), FUNDO2, 14, function()
				selecionado = p.u
				ui.confirmar = nil
				atualizarMochila()
			end)
			c = { botao = b, borda = b:FindFirstChildOfClass("UIStroke") }
			c.nome = rotulo(b, "", UDim2.fromOffset(2, 74), UDim2.new(1, -4, 0, 26), 12)
			c.nivel = rotulo(b, "", UDim2.fromOffset(2, 99), UDim2.new(1, -4, 0, 16), 13, OURO)
			c.time = rotulo(b, "TIME", UDim2.fromOffset(4, 3), UDim2.fromOffset(40, 14), 12, VERDE, ESQ)
			cartoesPets[p.u] = c
		end
		c.pet = p
		c.botao.Position = UDim2.fromOffset(4 + ((i - 1) % 4) * 108, 4 + math.floor((i - 1) / 4) * 126)
		c.nome.Text = Pets.especies[p.e].nome
		c.nivel.Text = "Nv " .. p.n
		c.time.Visible = table.find(estado.time, p.u) ~= nil
		c.borda.Color = corDe(p)
		c.borda.Thickness = if selecionado == p.u then 5 else 2.5
	end
	for u, c in cartoesPets do
		if not vivos[u] then
			c.botao:Destroy()
			cartoesPets[u] = nil
		end
	end
	ui.quantos.Text = #estado.pets .. " / " .. Pets.MOCHILA
	if not petDe(selecionado) then
		selecionado = ordem[1] and ordem[1].u
	end
	atualizarDetalhe()
	-- desenha os retratos aos poucos para não travar o celular
	if not montandoMochila then
		montandoMochila = true
		task.spawn(function()
			local feitos = 0
			for _, c in table.clone(cartoesPets) do
				if c.botao.Parent and c.chave ~= chave(c.pet) then
					if c.retrato then
						c.retrato:Destroy()
					end
					c.chave = chave(c.pet)
					c.retrato = retrato(c.botao, UDim2.fromOffset(4, 4), UDim2.new(1, -8, 0, 72), c.pet.e, c.pet.f, { dourado = c.pet.d })
					feitos += 1
					if feitos % 2 == 0 then
						task.wait()
					end
				end
			end
			montandoMochila = false
		end)
	end
end

local function montarMochila()
	ui.painelPets, ui.listaPets = criarPainel("Meus Pets", 760, 520, AZUL)
	ui.listaPets.Size = UDim2.new(0, 446, 1, -68)
	ui.quantos = rotulo(ui.painelPets, "", UDim2.fromOffset(190, 14), UDim2.fromOffset(120, 30), 18, FRACO, ESQ)
	local d = quadro(ui.painelPets, UDim2.fromOffset(470, 58), UDim2.new(0, 276, 1, -72), FUNDO2, 16)
	ui.det = { quadro = d }
	ui.det.nome = rotulo(d, "", UDim2.fromOffset(8, 148), UDim2.new(1, -16, 0, 26), 22)
	ui.det.tipo = rotulo(d, "", UDim2.fromOffset(8, 174), UDim2.new(1, -16, 0, 18), 14)
	ui.det.info = rotulo(d, "", UDim2.fromOffset(10, 194), UDim2.new(1, -20, 0, 92), 14, FRACO)
	local function b(y: number, x: number, larg: number, cor: Color3, f: () -> ()): TextButton
		return botao(d, "", UDim2.new(x, 8, 0, y), UDim2.new(larg, -16, 0, 40), cor, 16, f)
	end
	ui.det.evoluir = b(290, 0, 1, VERDE, function()
		enviar("evoluir", selecionado)
	end)
	ui.det.equipar = b(336, 0, 0.5, AZUL, function()
		enviar("equipar", selecionado)
	end)
	ui.det.montar = b(336, 0.5, 0.5, rgb(235, 130, 45), function()
		enviar("montar", selecionado)
		abrir(nil)
	end)
	ui.det.fundir = b(382, 0, 0.5, OURO, function()
		enviar("fundir", selecionado)
	end)
	ui.det.soltar = b(382, 0.5, 0.5, VERMELHO, function()
		-- pede para tocar duas vezes: soltar não tem volta
		if ui.confirmar == selecionado then
			ui.confirmar = nil
			enviar("soltar", selecionado)
		else
			ui.confirmar = selecionado
			atualizarDetalhe()
		end
	end)
end

atualizarDetalhe = function()
	local p = petDe(selecionado)
	local d = ui.det
	d.quadro.Visible = p ~= nil
	if not p then
		return
	end
	local e = Pets.especies[p.e]
	local rar, elem = Pets.raridades[e.raridade], Pets.elementos[e.elemento]
	if d.chave ~= p.u .. chave(p) then
		d.chave = p.u .. chave(p)
		if d.retrato then
			d.retrato:Destroy()
		end
		d.retrato = retrato(d.quadro, UDim2.fromOffset(20, 4), UDim2.new(1, -40, 0, 146), p.e, p.f, { dourado = p.d, vivo = true })
	end
	local noTime = table.find(estado.time, p.u) ~= nil
	d.nome.Text = e.nome .. (if p.d then " Dourado" else "")
	d.nome.TextColor3 = corDe(p)
	d.tipo.Text = rar.nome .. "  |  " .. elem.nome .. "  |  " .. Pets.formas[p.f].nome
	d.tipo.TextColor3 = elem.cor
	d.info.Text = "Nível " .. p.n .. "   Poder " .. Formulas.poder(p) .. "\nVida " .. Formulas.vidaPet(p) .. "   Ataque " .. math.floor(Formulas.danoPet(p))
		.. "\n" .. elem.efeito .. "\n" .. Pets.habilidades[e.corpo].nome .. (if p.f < 2 then " (na forma Jovem)" else "")
	local proxima = Pets.formas[p.f + 1]
	local pode = Formulas.podeEvoluir(p)
	d.evoluir.Text = if not proxima then "FORMA MÁXIMA" elseif pode then "EVOLUIR: " .. proxima.nome else "Evolui no nível " .. proxima.nivel
	d.evoluir.BackgroundColor3 = if pode then VERDE else CINZA
	d.equipar.Text = if noTime then "Tirar do time" else "Pôr no time"
	d.montar.Text = if estado.montado == p.u then "Descer" elseif not Formulas.podeMontar(p) then "Monta: Adulto" elseif noTime then "Montar" else "Ponha no time"
	d.montar.BackgroundColor3 = if Formulas.podeMontar(p) and noTime then rgb(235, 130, 45) else CINZA
	local iguais = 0
	for _, o in estado.pets do
		if o.e == p.e and not o.d and (o.u == p.u or not table.find(estado.time, o.u)) then
			iguais += 1
		end
	end
	local funde = Formulas.paraFundir(p, estado.pets, estado.time) ~= nil
	d.fundir.Text = if p.d then "Já é dourado" elseif funde then "Fundir: DOURADO" else "Dourado " .. math.min(3, iguais) .. "/3"
	d.fundir.BackgroundColor3 = if funde then rgb(225, 165, 20) else CINZA
	d.soltar.Text = if noTime then "No time" elseif ui.confirmar == p.u then "Tem certeza?" else "Soltar +" .. Formulas.precoVenda(p)
	d.soltar.BackgroundColor3 = if noTime then CINZA else VERMELHO
end

---------------------------------------------------------------- COLEÇÃO
local cartoesColecao: { [string]: any } = {}
local function abrirColecao()
	abrir(ui.painelColecao)
	if not estado or not ui.painelColecao.Visible then
		return
	end
	local n = 0
	for i, id in Pets.ordem do
		local tem = estado.colecao[id] == true
		n += if tem then 1 else 0
		local c = cartoesColecao[id]
		if c and c.tem == tem then
			continue
		end
		if c then
			c.quadro:Destroy()
		end
		local e = Pets.especies[id]
		local q = quadro(ui.listaColecao, UDim2.fromOffset(4 + ((i - 1) % 6) * 118, 4 + math.floor((i - 1) / 6) * 132), UDim2.fromOffset(110, 124), FUNDO2)
		contorno(q, Pets.raridades[e.raridade].cor, 2.5)
		rotulo(q, if tem then e.nome else "???", UDim2.fromOffset(2, 82), UDim2.new(1, -4, 0, 24), 13)
		rotulo(q, Pets.raridades[e.raridade].nome, UDim2.fromOffset(2, 106), UDim2.new(1, -4, 0, 14), 12, Pets.raridades[e.raridade].cor)
		cartoesColecao[id] = { quadro = q, tem = tem }
		task.delay(i * 0.03, function()
			if q.Parent then
				retrato(q, UDim2.fromOffset(6, 4), UDim2.new(1, -12, 0, 80), id, 2, { silhueta = not tem })
			end
		end)
	end
	ui.textoColecao.Text = n .. " / " .. #Pets.ordem .. "   Bônus: +" .. n * 2 .. "% moedas"
end

---------------------------------------------------------------- MUNDOS
local linhasMundos: { any } = {}
local function montarMundos()
	local lista
	ui.painelMundos, lista = criarPainel("Mundos", 640, 530, VERDE)
	for i, m in Config.mundos do
		local f = quadro(lista, UDim2.fromOffset(0, (i - 1) * 74), UDim2.new(1, -14, 0, 66), FUNDO2, 14)
		quadro(f, UDim2.fromOffset(8, 8), UDim2.fromOffset(50, 50), m.chao:Lerp(m.enfeiteCor, 0.35), 25)
		rotulo(f, tostring(i), UDim2.fromOffset(8, 8), UDim2.fromOffset(50, 50), 26)
		rotulo(f, m.nome, UDim2.fromOffset(70, 8), UDim2.new(1, -230, 0, 26), 20, nil, ESQ)
		local detalhe = rotulo(f, "", UDim2.fromOffset(70, 34), UDim2.new(1, -230, 0, 24), 14, FRACO, ESQ)
		local b = botao(f, "", UDim2.new(1, -150, 0, 14), UDim2.fromOffset(138, 38), VERDE, 16, function()
			enviar("viajar", i)
			if estado and Formulas.mundoLiberado(i, estado.chefes) then
				abrir(nil)
			end
		end)
		linhasMundos[i] = { botao = b, detalhe = detalhe }
	end
end
local function atualizarMundos()
	for i, l in linhasMundos do
		local m = Config.mundos[i]
		l.detalhe.Text = "Nível " .. m.niveis[1] .. " a " .. m.niveis[2] .. "  |  " .. (if estado.chefes[tostring(i)] then "Chefão derrotado" else "Chefão: " .. m.chefe.bicho.nome)
		if estado.zona == i then
			l.botao.Text, l.botao.BackgroundColor3 = "Você está aqui", ROXO
		elseif Formulas.mundoLiberado(i, estado.chefes) then
			l.botao.Text, l.botao.BackgroundColor3 = "Viajar", VERDE
		else
			l.botao.Text, l.botao.BackgroundColor3 = "Vença o chefão", CINZA
		end
	end
end

---------------------------------------------------------------- OVOS
local function pertoDoOvo(): boolean
	local corpo = Players.LocalPlayer.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not estado or not raiz or not Config.mundos[estado.zona] or #estado.pets == 0 then
		return false
	end
	local d = raiz.Position - Config.posicaoOvo(estado.zona)
	return Vector3.new(d.X, 0, d.Z).Magnitude < 20
end

function Interface.chocarPerto()
	if pertoDoOvo() and not ui.choque.Visible then
		enviar("chocar")
	end
end

local function montarOvo()
	ui.ovo = quadro(ui.escala, UDim2.new(1, -16, 0.5, -20), UDim2.fromOffset(300, 262), FUNDO, 18)
	ui.ovo.AnchorPoint = Vector2.new(1, 0.5)
	ui.ovo.Visible = false
	contorno(ui.ovo, OURO, 4)
	ui.ovoNome = rotulo(ui.ovo, "", UDim2.fromOffset(8, 6), UDim2.new(1, -16, 0, 28), 21)
	ui.ovoPets = novo("Frame", ui.ovo, { Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -16, 0, 160), BackgroundTransparency = 1 })
	ui.ovoBotao = botao(ui.ovo, "", UDim2.new(0, 12, 1, -56), UDim2.new(1, -24, 0, 46), VERDE, 20, Interface.chocarPerto)
end

local function atualizarOvo()
	local i = estado.zona
	local ovo = Pets.ovos[i]
	if not ovo then
		return
	end
	if ui.ovoZona ~= i then
		ui.ovoZona = i
		ui.ovoNome.Text = ovo.nome
		for _, f in ui.ovoPets:GetChildren() do
			f:Destroy()
		end
		for k, id in ovo.pets do
			local e = Pets.especies[id]
			local r = Pets.raridades[e.raridade]
			local q = quadro(ui.ovoPets, UDim2.new(0.5 * ((k - 1) % 2), 3, 0, math.floor((k - 1) / 2) * 80), UDim2.new(0.5, -6, 0, 76), FUNDO2)
			contorno(q, r.cor, 2)
			retrato(q, UDim2.fromOffset(0, 2), UDim2.fromOffset(66, 72), id, 2)
			rotulo(q, r.chance .. "%", UDim2.fromOffset(66, 6), UDim2.new(1, -70, 0, 24), 19, r.cor)
			rotulo(q, e.nome, UDim2.fromOffset(62, 30), UDim2.new(1, -64, 0, 42), 12)
		end
	end
	ui.ovoBotao.Text = "CHOCAR  " .. ovo.preco .. " moedas" .. (if UserInputService.TouchEnabled then "" else " (E)")
	ui.ovoBotao.BackgroundColor3 = if estado.moedas >= ovo.preco then VERDE else CINZA
end

-- Cena do ovo chocando
function Interface.chocou(d: any)
	local info = Pets.ovos[d.ovo]
	local e = Pets.especies[d.especie]
	local r = Pets.raridades[e.raridade]
	local cena = ui.choque
	for _, f in cena:GetChildren() do
		f:Destroy()
	end
	cena.Visible = true
	ui.cenaN = (ui.cenaN or 0) + 1
	local esta = ui.cenaN
	local v = novo("ViewportFrame", cena, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(330, 330), BackgroundTransparency = 1, Ambient = rgb(170, 170, 180), LightColor = CLARO, LightDirection = Vector3.new(-0.4, -1, 0.7) })
	Animais.ovo(info, 1).Parent = v
	local camera = novo("Camera", v, { FieldOfView = 36 })
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 1, -8.5), Vector3.new(0, 0.2, 0))
	v.CurrentCamera = camera
	task.spawn(function()
		for k = 1, 7 do -- treme cada vez mais forte
			TweenService:Create(v, TweenInfo.new(0.13), { Rotation = (if k % 2 == 0 then 1 else -1) * (4 + k * 2.5) }):Play()
			task.wait(0.15)
		end
		if ui.cenaN ~= esta then
			return
		end
		v:Destroy()
		local clarao = novo("Frame", cena, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = r.cor })
		TweenService:Create(clarao, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
		Efeitos.som("subiu")
		retrato(cena, UDim2.new(0.5, -190, 0.45, -190), UDim2.fromOffset(380, 330), d.especie, 1, { vivo = true })
		local nome = rotulo(cena, e.nome, UDim2.new(0, 0, 0.45, 140), UDim2.new(1, 0, 0, 50), 44)
		nome.TextStrokeTransparency = 0
		rotulo(cena, r.nome:upper() .. (if d.nova then "   NOVO!" else ""), UDim2.new(0, 0, 0.45, 190), UDim2.new(1, 0, 0, 34), 28, r.cor).TextStrokeTransparency = 0
		task.wait(if e.raridade == "lendario" then 3 else 1.7)
		if ui.cenaN == esta then
			cena.Visible = false
			for _, f in cena:GetChildren() do
				f:Destroy()
			end
		end
	end)
end

---------------------------------------------------------------- PRIMEIRO PET
local function montarInicial()
	ui.inicial = quadro(ui.escala, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(660, 360), FUNDO, 24)
	ui.inicial.AnchorPoint = Vector2.new(0.5, 0.5)
	ui.inicial.Visible = false
	ui.inicial.ZIndex = 6
	contorno(ui.inicial, OURO, 5)
	rotulo(ui.inicial, "Escolha seu primeiro pet!", UDim2.fromOffset(0, 12), UDim2.new(1, 0, 0, 44), 34, OURO)
	for i, id in Pets.iniciais do
		local e = Pets.especies[id]
		local q = quadro(ui.inicial, UDim2.fromOffset(24 + (i - 1) * 208, 68), UDim2.fromOffset(196, 272), FUNDO2, 18)
		retrato(q, UDim2.fromOffset(4, 4), UDim2.new(1, -8, 0, 166), id, 1, { vivo = true })
		rotulo(q, e.nome, UDim2.fromOffset(0, 170), UDim2.new(1, 0, 0, 26), 21)
		rotulo(q, Pets.elementos[e.elemento].nome, UDim2.fromOffset(0, 195), UDim2.new(1, 0, 0, 18), 14, Pets.elementos[e.elemento].cor)
		botao(q, "ESCOLHER", UDim2.new(0, 14, 1, -50), UDim2.new(1, -28, 0, 40), VERDE, 19, function()
			enviar("inicial", id)
		end)
	end
end

---------------------------------------------------------------- AVISOS
local CORES_AVISO = { evolucao = rgb(150, 255, 170), chefe = OURO, mundo = rgb(140, 215, 255), erro = rgb(255, 135, 125), arena = rgb(255, 165, 95) }
local avisos: { TextLabel } = {}

function Interface.avisar(texto: string, tipo: string)
	if tipo == "contagem" then
		ui.contagem.Text = texto
		ui.contagem.TextTransparency = 0
		ui.contagem.TextStrokeTransparency = 0
		TweenService:Create(ui.contagem, TweenInfo.new(0.9), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		return
	end
	local t = rotulo(ui.avisos, texto, UDim2.new(), UDim2.new(1, 0, 0, 30), 23, CORES_AVISO[tipo] or CLARO)
	t.TextStrokeTransparency = 0.1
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

---------------------------------------------------------------- ESTADO
function Interface.marcar(modelo: Model)
	ui.marca.Adornee = modelo
end

function Interface.atualizar(novoEstado: any)
	estado = novoEstado
	ui.moedas.Text = estado.moedas .. " moedas"
	ui.trofeus.Text = "Troféus: " .. estado.trofeus
	ui.inicial.Visible = #estado.pets == 0
	local m = Config.missoes[estado.missao]
	if estado.zona == "arena" then
		ui.missao.Text, ui.missaoPremio.Text = "Derrote os pets dos outros jogadores!", ""
		ui.missaoBarra.Size = UDim2.fromScale(0, 1)
	elseif m then
		ui.missao.Text = m.texto
		ui.missaoPremio.Text = estado.missaoFeito .. "/" .. m.meta .. "   Prêmio: " .. m.premio
		ui.missaoBarra.Size = UDim2.fromScale(math.clamp(estado.missaoFeito / m.meta, 0, 1), 1)
	else
		ui.missao.Text, ui.missaoPremio.Text = "Todas as missões completas!", ""
		ui.missaoBarra.Size = UDim2.fromScale(1, 1)
	end
	ui.arena.Text = if estado.naFila then "Sair da fila" else "Arena"
	ui.arena.Visible = estado.zona ~= "arena" and #estado.pets > 0
	atualizarTime()
	atualizarMochila()
	atualizarMundos()
	atualizarOvo()
end

-- Chamado a cada quadro: vida, recargas, chefão, ovo e retratos vivos
function Interface.quadro(dt: number)
	for i = #retratos, 1, -1 do
		local r = retratos[i]
		if not r.v.Parent then
			table.remove(retratos, i)
		else
			Animacao.posar(r.c, dt)
		end
	end
	if not estado then
		return
	end
	local agora = os.clock()
	for _, c in cartoesTime do
		local p = c.pet
		if p then
			local modelo = modeloDe(p.u)
			local vida, max = 0, 1
			if modelo then
				vida, max = (modelo:GetAttribute("Vida") or 0) :: number, (modelo:GetAttribute("VidaMax") or 1) :: number
			end
			c.vida.Size = UDim2.fromScale(math.clamp(vida / math.max(1, max), 0, 1), 1)
			c.vida.BackgroundColor3 = if vida / math.max(1, max) < 0.3 then VERMELHO else VERDE
			local h = Pets.habilidades[Pets.especies[p.e].corpo]
			c.sombra.Size = UDim2.fromScale(math.clamp(((recargas[p.u] or 0) - agora) / h.recarga, 0, 1), 1)
		end
	end
	ui.ovo.Visible = painelAberto == nil and not ui.choque.Visible and pertoDoOvo()

	-- barra do chefão
	local corpo = Players.LocalPlayer.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	local chefe: Model?
	if raiz then
		for modelo, c in Animacao.criaturas do
			if modelo:GetAttribute("Chefe") and (c.pos - raiz.Position).Magnitude < 100 then
				chefe = modelo
			end
		end
	end
	ui.chefe.Visible = chefe ~= nil
	if chefe then
		local vida, max = chefe:GetAttribute("Vida") :: number, chefe:GetAttribute("VidaMax") :: number
		ui.chefeNome.Text = chefe.Name .. "  Nv " .. tostring(chefe:GetAttribute("Nivel"))
		ui.chefeVida.Size = UDim2.fromScale(math.clamp(vida / math.max(1, max), 0, 1), 1)
		ui.chefeTexto.Text = vida .. " / " .. max
	end
end

function Interface.iniciar(funcaoEnviar: (string, any?) -> ())
	enviar = funcaoEnviar
	tela = novo("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), { Name = "JogoTela", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	ui.marca = novo("Highlight", tela, { FillTransparency = 0.8, FillColor = VERMELHO, OutlineColor = VERMELHO, DepthMode = Enum.HighlightDepthMode.Occluded })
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

	-- moedas e missão
	local c = quadro(ui.escala, UDim2.fromOffset(14, 10), UDim2.fromOffset(290, 62), FUNDO, 16)
	c.BackgroundTransparency = 0.12
	contorno(c, OURO, 3)
	quadro(c, UDim2.fromOffset(10, 12), UDim2.fromOffset(26, 26), OURO, 13)
	ui.moedas = rotulo(c, "0 moedas", UDim2.fromOffset(46, 6), UDim2.new(1, -56, 0, 32), 25, OURO, ESQ)
	ui.trofeus = rotulo(c, "", UDim2.fromOffset(46, 37), UDim2.new(1, -56, 0, 18), 14, FRACO, ESQ)
	local o = quadro(ui.escala, UDim2.fromOffset(14, 80), UDim2.fromOffset(290, 74), FUNDO, 14)
	o.BackgroundTransparency = 0.2
	ui.missao = rotulo(o, "", UDim2.fromOffset(10, 4), UDim2.new(1, -20, 0, 36), 15, nil, ESQ)
	ui.missaoPremio = rotulo(o, "", UDim2.fromOffset(10, 40), UDim2.new(1, -20, 0, 16), 13, OURO, ESQ)
	ui.missaoBarra = barra(o, UDim2.fromOffset(10, 60), UDim2.new(1, -20, 0, 7), VERDE)

	-- botões de menu
	local function menu(i: number, texto: string, cor: Color3, f: () -> ()): TextButton
		return botao(ui.escala, texto, UDim2.fromOffset(14, 164 + (i - 1) * 50), UDim2.fromOffset(112, 42), cor, 17, f)
	end
	menu(1, "Pets", AZUL, function()
		abrir(ui.painelPets)
		atualizarMochila()
	end)
	menu(2, "Coleção", ROXO, abrirColecao)
	menu(3, "Mundos", VERDE, function()
		abrir(ui.painelMundos)
	end)
	ui.arena = menu(4, "Arena", VERMELHO, function()
		enviar("arena")
	end)

	ui.evoluir = botao(ui.escala, "", UDim2.new(0.5, 0, 1, -132), UDim2.fromOffset(330, 52), VERDE, 21, function()
		if ui.paraEvoluir then
			enviar("evoluir", ui.paraEvoluir.u)
		end
	end)
	ui.evoluir.AnchorPoint = Vector2.new(0.5, 1)
	ui.evoluir.Visible = false

	-- barra do chefão
	ui.chefe = quadro(ui.escala, UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(340, 62), FUNDO, 14)
	ui.chefe.AnchorPoint = Vector2.new(0.5, 0)
	ui.chefe.Visible = false
	contorno(ui.chefe, VERMELHO, 3)
	ui.chefeNome = rotulo(ui.chefe, "", UDim2.fromOffset(8, 4), UDim2.new(1, -16, 0, 26), 18, rgb(255, 160, 145))
	ui.chefeVida = barra(ui.chefe, UDim2.fromOffset(10, 33), UDim2.new(1, -20, 0, 20), VERMELHO)
	ui.chefeTexto = rotulo(ui.chefe, "", UDim2.fromOffset(10, 33), UDim2.new(1, -20, 0, 20), 14)

	ui.avisos = novo("Frame", ui.escala, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 80), Size = UDim2.fromOffset(380, 180), BackgroundTransparency = 1 })
	novo("UIListLayout", ui.avisos, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
	ui.contagem = rotulo(ui.escala, "", UDim2.fromScale(0, 0.35), UDim2.fromScale(1, 0.2), 90, OURO)
	ui.contagem.TextTransparency = 1

	montarTime()
	montarOvo()
	montarMochila()
	ui.painelColecao, ui.listaColecao = criarPainel("Coleção", 760, 530, ROXO)
	ui.textoColecao = rotulo(ui.painelColecao, "", UDim2.fromOffset(170, 14), UDim2.fromOffset(420, 30), 18, OURO, ESQ)
	montarMundos()
	montarInicial()
	ui.choque = novo("Frame", ui.escala, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(15, 15, 35), BackgroundTransparency = 0.35, Visible = false, ZIndex = 10 })
end

return Interface
