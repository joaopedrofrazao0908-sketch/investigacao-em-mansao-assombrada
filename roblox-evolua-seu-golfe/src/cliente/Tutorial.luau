-- TUTORIAL: a abelhinha ensina a treinar, dar a tacada e evoluir. Cada passo só termina quando o jogador faz.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Interface = require(script.Parent:WaitForChild("Interface"))
local Golfe = require(script.Parent:WaitForChild("Golfe"))
local Som = require(script.Parent:WaitForChild("Som"))
local Compartilhado = game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Tutorial = {}
Tutorial.passo = 0 -- 0 = desligado

local ui = Interface.ui
local enviar: (string, any?) -> ()
local estado: any
local cartao: any, texto: TextLabel, titulo: TextLabel, botao: TextButton, escala: UIScale
local pontos: { Frame } = {}
local seta: any
local esperando = false
local jaMostrou, forcaInicial, itensInicio = false, 0, 0
local TREINAR = 5 -- força que precisa ganhar no treino

local function evolucoes(): number
	return estado.taco + estado.bola + estado.halter
end
-- { título, texto, botão da tela que a seta mostra, texto do botão do cartão }
local PASSOS: { any } = {
	{ "Oi! Eu sou a Bia!", "Aqui você fica forte, acerta buracos e ganha tacos e bolas incríveis. Vou te ensinar rapidinho!", nil, "BORA!" },
	{ "1. Vá para a academia", "Toque no botão IR PARA ACADEMIA.", function() return ui.treinar end },
	{ "2. Fique forte", "SEGURE o botão TREINAR. Quanto mais força, mais longe vai a bola!", function() return ui.treinar end },
	{ "3. Hora da tacada", "Agora toque em TACADA!", function() return ui.tacada end },
	{ "4. Mire e bata", "", nil },
	{ "5. Evolua", "Você ganhou $" .. Config.PRESENTE_TUTORIAL .. " de presente! Compre um taco novo.", function() return ui.evo_taco.botao end },
	{ "Você já sabe jogar!", "Acerte o buraco DOURADO para abrir mundos novos. Na Coleção dá para testar todos os tacos e bolas!", nil, "JOGAR!" },
}

local function apontar(alvo: GuiObject?)
	if seta then
		seta:Destroy()
		seta = nil
	end
	if not alvo then
		return
	end
	-- moldura que pisca em volta do botão e uma mãozinha em cima
	seta = Interface.novo("Frame", alvo, { Name = "Seta", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 18, 1, 18), BackgroundTransparency = 1, Active = false, ZIndex = 8 })
	Interface.novo("UICorner", seta, { CornerRadius = UDim.new(0, 20) })
	Interface.contorno(seta, Color3.fromRGB(255, 240, 80), 6)
	local mao = Interface.rotulo(seta, "👇", UDim2.new(0.5, -40, 0, -70), UDim2.fromOffset(80, 70), 58)
	mao.Name, mao.ZIndex = "Mao", 9
end

local function escrever(novoTexto: string)
	if texto.Text ~= novoTexto then
		texto.Text = novoTexto
		texto.MaxVisibleGraphemes = 0
		TweenService:Create(texto, TweenInfo.new(math.min(1.2, #novoTexto * 0.014), Enum.EasingStyle.Linear), { MaxVisibleGraphemes = #novoTexto }):Play()
	end
end

local function ir(n: number)
	Tutorial.passo = n
	local p = PASSOS[n]
	Golfe.devagar = if n == 4 or n == 5 then 0.6 else 1
	cartao.Visible = p ~= nil
	ui.faixaDica.Visible = p == nil
	if not p then
		apontar(nil)
		return
	end
	Som.tocar("trava")
	titulo.Text = p[1]
	escrever(p[2])
	botao.Visible = p[4] ~= nil
	botao.Text = p[4] or ""
	for k, b in pontos do
		b.BackgroundColor3 = if k <= n then Color3.fromRGB(255, 210, 50) else Color3.fromRGB(105, 95, 175)
	end
	apontar(p[3] and p[3]())
	escala.Scale = 0.8
	TweenService:Create(escala, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	if estado then
		forcaInicial, itensInicio = estado.forca, evolucoes()
	end
end

local function acabar()
	ir(0)
	enviar("tutorial", 2)
end

function Tutorial.comecar()
	if Golfe.fase == "livre" then
		ir(1)
	end
end

-- resultado de uma tacada (buraco 0 = errou)
function Tutorial.tacada(buraco: number)
	if Tutorial.passo ~= 5 then
		return
	end
	-- deixa o letreiro da tacada aparecer antes de continuar
	esperando = true
	task.delay(1.9, function()
		esperando = false
		if Tutorial.passo ~= 5 then
			return
		end
		if buraco == 0 then
			ir(4)
			titulo.Text = "Quase!"
			escrever("Tente de novo: toque em TACADA! e espere tudo ficar VERDE.")
		elseif estado.tutorial == 0 then
			enviar("tutorial", 1) -- pede o presente
			ir(6)
		elseif estado.tutorial == 1 and Config.tacos[estado.taco + 1] and estado.dinheiro >= Config.tacos[estado.taco + 1].preco then
			ir(6)
		else
			ir(7)
		end
	end)
end

function Tutorial.atualizar(novo: any)
	estado = novo
	if not jaMostrou then
		jaMostrou = true
		if novo.tutorial < 2 then
			-- espera a tela de abertura sair
			task.delay(if Players.LocalPlayer:GetAttribute("Abertura") then 2.2 else 0.5, function()
				if Tutorial.passo == 0 then
					ir(1)
				end
			end)
		end
		return
	end
	if Tutorial.passo == 3 then
		escrever("SEGURE o botão TREINAR!  Força: " .. math.min(TREINAR, novo.forca - forcaInicial) .. " de " .. TREINAR)
		if novo.forca >= forcaInicial + TREINAR then
			ir(4)
		end
	elseif Tutorial.passo == 6 and evolucoes() > itensInicio then
		ir(7)
	end
end

function Tutorial.quadro(naAcademia: boolean)
	local passo = Tutorial.passo
	if passo == 0 or not estado then
		return
	end
	if passo == 2 and naAcademia then
		ir(3)
	elseif passo == 3 and not naAcademia then
		ir(2)
	elseif passo == 4 and Golfe.fase == "mira" then
		ir(5)
	elseif passo == 5 then
		if Golfe.fase == "mira" then
			escrever("A linha mostra para onde a bola vai. TOQUE quando ela ficar VERDE!")
		elseif Golfe.fase == "forca" then
			escrever("Agora a força! TOQUE quando a agulha passar por uma faixa COLORIDA.")
		elseif Golfe.fase == "livre" and not esperando then
			ir(4) -- cancelou a mira
		end
		if Tutorial.passo == 5 then
			cartao.Visible = Golfe.fase == "mira" or Golfe.fase == "forca"
		end
	end
	if seta then
		local pulo = math.abs(math.sin(os.clock() * 5))
		seta.Mao.Position = UDim2.new(0.5, -40, 0, -66 - pulo * 16)
		seta.Size = UDim2.new(1, 14 + pulo * 8, 1, 14 + pulo * 8)
	end
end

function Tutorial.iniciar(funcaoEnviar: (string, any?) -> ())
	enviar = funcaoEnviar
	Interface.aoPedirAjuda = Tutorial.comecar
	cartao = Interface.quadro2(ui.escala, UDim2.new(0.5, 30, 0, 12), UDim2.fromOffset(500, 138), Color3.fromRGB(88, 66, 205), 24)
	cartao.AnchorPoint = Vector2.new(0.5, 0)
	cartao.Name, cartao.Visible, cartao.ZIndex = "Tutorial", false, 7
	Interface.contorno(cartao, Color3.fromRGB(12, 10, 24), 5)
	Interface.brilho(cartao)
	Interface.filete(cartao, 20, 0.4)
	escala = Interface.novo("UIScale", cartao, {})
	-- a mascote num círculo, saindo um pouco do cartão
	local roda = Interface.quadro2(cartao, UDim2.new(0, 2, 0.5, 0), UDim2.fromOffset(132, 132), Color3.fromRGB(255, 205, 60), 66)
	roda.AnchorPoint = Vector2.new(0.5, 0.5)
	Interface.contorno(roda, Color3.fromRGB(12, 10, 24), 5)
	Interface.brilho(roda)
	Interface.filete(roda, 62, 0.3)
	local abelha = 1
	for n, b in Config.bolas do
		if b.tema == "abelha" then
			abelha = n
		end
	end
	local v = Interface.vitrine(roda, UDim2.fromOffset(2, 0), UDim2.new(1, -4, 1, -4))
	Interface.mostrar(v, "mascote", abelha)
	titulo = Interface.rotulo(cartao, "", UDim2.fromOffset(78, 12), UDim2.new(1, -168, 0, 30), 23, Color3.fromRGB(255, 220, 70), Enum.TextXAlignment.Left)
	texto = Interface.rotulo(cartao, "", UDim2.fromOffset(78, 42), UDim2.new(1, -94, 0, 62), 17, nil, Enum.TextXAlignment.Left)
	for k = 1, #PASSOS do
		pontos[k] = Interface.quadro2(cartao, UDim2.new(0, 78 + (k - 1) * 22, 1, -24), UDim2.fromOffset(16, 10), Color3.new(1, 1, 1), 5)
	end
	botao = Interface.botao(cartao, "", UDim2.new(1, -164, 1, -36), UDim2.fromOffset(150, 50), Color3.fromRGB(75, 230, 70), 24, function()
		if Tutorial.passo == 1 then
			ir(2)
		else
			acabar()
		end
	end)
	Interface.botao(cartao, "Pular", UDim2.new(1, -82, 0, 12), UDim2.fromOffset(70, 28), Color3.fromRGB(125, 125, 155), 14, acabar)
end

return Tutorial
