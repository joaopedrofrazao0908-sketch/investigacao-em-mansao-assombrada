-- CENÁRIO: joga o jogo de verdade (servidor + cliente) dentro do simulador.
local A = Sim.ambiente
local Players = Sim.servico("Players")
local Config, Formulas = requerer("compartilhado/Config"), requerer("compartilhado/Formulas")
local total = 0 -- PARTE vem de rodar.py: cada parte roda sozinha, em paralelo
local function ok(cond, nome) total += 1 if not cond then error("FALHOU: " .. nome, 0) end print("  ok  " .. nome) end
local Dados = requerer("servidor/Dados")

-- acha a direção e a força que acertam um buraco (ou nil se estiver fora do alcance)
local function mirar(d, i, vaga, k)
	local v = Config.buraco(i, vaga, k) - Config.tee(i, vaga)
	local c = Formulas.direcao(i, vaga, 0)
	local g = math.deg(math.atan2(-v.X, -v.Z) - math.atan2(-c.X, -c.Z)) * -1
	return g, v.Magnitude / Formulas.alcanceNoBioma(d, i)
end

if PARTE == "mira" then
	local d = Dados.novo() d.forca = 1e9 d.taco, d.bola = 15, 15
	local pior = 99
	for i in Config.biomas do for vaga = 1, Config.VAGAS do for k = 1, 3 do
		local g, f = mirar(d, i, vaga, k)
		assert(math.abs(g) < Config.ANGULO - 1 and f <= 1, string.format("bioma %d vaga %d buraco %d: %.1f graus, força %.2f", i, vaga, k, g, f))
		assert(Formulas.acerto(d, i, vaga, Formulas.queda(d, i, vaga, g, f)) == k, "acerto")
		-- quanto tempo a barra fica na faixa certa, e se o ajuste de direção leva ao mesmo buraco
		local achou
		for _, z in Formulas.zonas(d, i, vaga, Formulas.ajustar(d, i, vaga, g)) do if z.k == k then achou = z end end
		assert(achou, "faixa do buraco aparece")
		pior = math.min(pior, (achou.ate - achou.de) * Config.TEMPO_FORCA / Config.FREIO)
	end end end
	ok(true, "todo buraco é alcançável de todas as vagas, em todos os biomas")
	print(string.format("  janela mais curta para acertar: %.2fs", pior))
	ok(pior > 0.4, "dá tempo de tocar com calma")
	for i, b in Config.biomas do for a = 1, 2 do for c = a + 1, 3 do assert((b.buracos[a].pos - b.buracos[c].pos).Magnitude > (b.buracos[a].raio + b.buracos[c].raio) * 1.36, "buracos juntos em " .. i) end end end
	ok(true, "os alvos não se misturam, nem com a Mira no máximo")
	ok(Formulas.curto(999) == "999" and Formulas.curto(1500) == "1.5K" and Formulas.curto(2e6) == "2M" and Formulas.curto(1.25e10) == "12.5B", "números grandes ficam curtos")
end

if PARTE == "progresso" then
	-- jogador mediano: treina 6s, dá uma tacada, acerta 75% e compra o que dá
	local d = Dados.novo()
	local t, chegou = 0, { 0 }
	local sorte = 7
	local function rnd() sorte = (sorte * 16807) % 2147483647 return sorte / 2147483647 end
	local primeira
	while d.liberado <= #Config.biomas and t < 36000 do
		d.forca += Formulas.treino(d) * 6 * 1.33 -- com o bônus do circuito
		local i = d.bioma
		local alvo
		for k = 3, 1, -1 do local _, f = mirar(d, i, 4, k) if f <= 1 then alvo = k break end end
		local gasto = 6 + 6
		t += gasto
		d.dinheiro += Formulas.renda(d) * gasto
		if alvo and rnd() < 0.75 then
			d.dinheiro += Formulas.premioBuraco(d, i, alvo)
			if alvo == 3 then d.liberado = math.max(d.liberado, i + 1) d.bioma = math.min(i + 1, #Config.biomas) chegou[i + 1] = t end
		else d.dinheiro += Formulas.premioErro(d, i) end
		while true do
			local compras = {}
			for _, c in { { "taco", Config.tacos }, { "bola", Config.bolas }, { "halter", Config.halteres } } do local p = c[2][d[c[1]] + 1] if p then table.insert(compras, { p.preco, function() d[c[1]] += 1 end }) end end
			for _, id in Config.ordemMelhorias do local p = Formulas.precoMelhoria(d, id) if p then table.insert(compras, { p * 1.5, function() d.melhorias[id] += 1 end, p }) end end
			table.sort(compras, function(a, b) return a[1] < b[1] end)
			local c = compras[1]
			if not c or d.dinheiro < (c[3] or c[1]) then break end
			d.dinheiro -= c[3] or c[1] c[2]() primeira = primeira or t
		end
	end
	for i = 2, #chegou do print(string.format("  %s em %.0f min", if i <= #Config.biomas then "bioma " .. i else "zerou", chegou[i] / 60)) end
	print("  final: taco " .. d.taco .. ", bola " .. d.bola .. ", força " .. Formulas.curto(d.forca) .. ", halter " .. d.halter)
	ok(primeira <= 90, "primeira compra em " .. primeira .. "s")
	ok(chegou[2] and chegou[2] < 600, "segundo bioma em menos de 10 minutos")
	ok(#chegou == 11 and chegou[11] > 2400 and chegou[11] < 14400, "jogo inteiro entre 40 minutos e 4 horas")
end

local function novoJogador(nome, id)
	local j = Sim.criarInst("Player")
	j.Name, j.DisplayName, j.UserId = nome, nome, id
	Sim.criarInst("PlayerGui").Parent = j
	j.Parent = Players
	return j
end
if PARTE == "mira" or PARTE == "progresso" then print("PARTE " .. PARTE .. ": " .. total .. " testes passaram") return end
local ana = novoJogador("Ana", 1)
Players.LocalPlayer = ana
Sim.local_ = ana
executar("servidor/Principal.server")
executar("cliente/Principal.client")
Sim.passar(2)
if PARTE ~= "eventos" then Sim.workspace:SetAttribute("EventoProximo", 1e9) end -- os eventos têm a parte deles
local Jogadores, Golfe = requerer("servidor/Jogadores"), requerer("cliente/Golfe")
local Acao = Sim.game:GetService("ReplicatedStorage").Remotos.Acao
local function pedir(j, ...) Acao.OnServerEvent:Fire(j, ...) end
local sa = Jogadores.sessoes[ana]
local uis = Sim.servico("UserInputService")
local function tecla(k) uis.InputBegan:Fire({ KeyCode = A.Enum.KeyCode[k], UserInputType = A.Enum.UserInputType.Keyboard }, false) end
local function achar(nome) for _, b in ana.PlayerGui:GetDescendants() do if b:IsA("TextButton") and (b.Text == nome or b.Name == nome) then return b end end end

if PARTE == "jogar" then
	local partes = 0
	-- só o que é desenhado: os halteres ficam invisíveis na mão até o treino começar
	for _, x in Sim.workspace:GetDescendants() do if x:IsA("BasePart") and (x.Transparency or 0) < 1 then partes += 1 end end
	print("  peças no mapa: " .. partes)
	ok(partes < 4600, "mapa leve: cada jogador carrega só o seu bioma")
	local marcas, panos = 0, 0
	for _, x in Sim.workspace.Biomas:GetDescendants() do
		if x.Name == "Marcas" then marcas += if x:GetAttribute("Vaga") == sa.vaga then 1 else 100 end
		if x:GetAttribute("Vida") == "pano" then panos += 1 end
	end
	do -- nada enterrado: o terreno do Roblox sobe além da altura pedida, então fica longe do piso, que é de peças
		local R, C = requerer("compartilhado/Relevo"), requerer("compartilhado/Config")
		local dentro, beira = -99, -99
		for i = 1, 8 do
			local meia, fundo = C.larguraBioma(i) / 2, 60 - R.comprimento(i)
			for x = -meia - 4, meia + 4, 4 do for z = fundo - 4, 64, 4 do
				local h, d = R.altura(i, x, z)
				if d <= 0 then dentro = math.max(dentro, h) elseif d <= 4 then beira = math.max(beira, h) end
			end end
		end
		ok(dentro <= -14, "não há terreno debaixo do campo: " .. dentro)
		ok(beira < -1.2, "na beirada o terreno começa abaixo do piso: " .. string.format("%.2f", beira))
		-- o piso cobre o campo todo, sem buraco, na altura 0
		local area, alto = 0, 0
		for _, x in Sim.workspace.Biomas.Bioma1:GetChildren() do
			if x.Name == "Gramado" then area += x.Size.X * x.Size.Z alto = math.max(alto, math.abs(x.CFrame.Position.Y + x.Size.Y / 2)) end
		end
		ok(alto < 1e-6 and area >= C.larguraBioma(1) * R.comprimento(1), "o gramado cobre o campo inteiro na altura do pé")
		Sim.agua = 0 requerer("cliente/Terreno").esculpir(3, 2) Sim.passar(4) ok(Sim.agua > 100, "o mar tem água de verdade: " .. Sim.agua)
		requerer("cliente/Terreno").esculpir(1, 1) Sim.passar(4)
	end
	ok(marcas == 1, "setas e fachos aparecem só na minha pista")
	ok(panos == 18, "todas as bandeiras são de pano: " .. panos)
	do -- cada jogador tem a sua pista
		local zeca = novoJogador("Zeca", 7)
		A.task.spawn(function() Players.PlayerAdded:Fire(zeca) end) Sim.passar(1)
		local sz = Jogadores.sessoes[zeca]
		ok(sz.vaga == 2 and (zeca.Character.HumanoidRootPart.Position - Config.tee(1, 2)).Magnitude < 12, "o segundo jogador ganha a pista do lado")
		ok(#Sim.workspace.Placas:GetChildren() == 2 and sz.placa.Parent, "cada pista mostra a placa do dono")
		zeca.Character:PivotTo(A.CFrame.new(Config.tee(1, 1) + Config.ACADEMIA + A.Vector3.new(0, 3, 0)))
		local f = sz.dados.forca pedir(zeca, "treinar")
		ok(sz.dados.forca == f, "não dá para treinar na academia do vizinho")
		sz.dados.forca = 1e7
		local gz, fz = mirar(sz.dados, 1, 2, 3)
		pedir(zeca, "tacada", { graus = gz, forca = fz }) Sim.passar(5)
		ok(sz.dados.liberado == 2 and sa.dados.liberado == 1, "acertar o seu buraco dourado só vale para você")
		pedir(zeca, "viajar", 2) Sim.passar(2)
		ok(not Sim.workspace.Biomas:FindFirstChild("Bioma2") and Sim.workspace.Biomas:FindFirstChild("Bioma1"), "o bioma dos outros não pesa no seu aparelho")
		Players.PlayerRemoving:Fire(zeca) zeca.Parent = nil Sim.passar(1)
		ok(#Sim.workspace.Placas:GetChildren() == 1, "quem sai libera a pista")
	end
	ok(ana.Character:FindFirstChild("Taco") and sa.bola.Parent, "começa com o Graveto na mão e a bola na saída")
	local antes = sa.dados.forca
	pedir(ana, "treinar")
	ok(sa.dados.forca == antes, "fora da academia não dá para puxar o halter")
	achar("🏋️ IR PARA\nACADEMIA").Activated:Fire()
	Sim.passar(0.2)
	achar("💪 TREINAR\n+3 força").Activated:Fire() achar("💪 TREINAR\n+3 força").Activated:Fire()
	ok(sa.dados.forca == antes + 3, "treinar dá força, com intervalo entre treinos")
	Sim.passar(0.2)
	local taco, halter = ana.Character.Taco.PrimaryPart, ana.Character.HalterDireita.PrimaryPart
	ok(taco.Transparency == 1 and halter.Transparency == 0 and ana.Character.HalterEsquerda, "treinando: guarda o taco e segura os halteres")
	ok(ana.Character.RightHand.RightShoulder.Transform.r[5] < 0.9999, "o braço se mexe com o halter")
	ok(ana.Character.JuntaNova.LeftElbow.Transform.r[5] < 0.9999, "bonecos novos (AnimationConstraint) também se mexem")
	ok(Sim.workspace:FindFirstChild("AuraTreino"), "aura aparece em volta do corpo no treino")
	Sim.passar(1.5)
	ok(not Sim.workspace:FindFirstChild("AuraTreino"), "aura some quando para")
	ok(taco.Transparency == 0 and halter.Transparency == 1, "depois do treino o taco volta para a mão")
	Sim.passar(1)
	local forca = sa.dados.forca
	uis.InputBegan:Fire({ KeyCode = A.Enum.KeyCode.Unknown, UserInputType = A.Enum.UserInputType.MouseButton1 }, false)
	Sim.passar(4)
	uis.InputEnded:Fire({ KeyCode = A.Enum.KeyCode.Unknown, UserInputType = A.Enum.UserInputType.MouseButton1 }, false)
	local ganhou = sa.dados.forca - forca
	ok(ganhou >= 9 and ganhou <= 15, "segurar continua levantando e ganhando força (" .. ganhou .. " em 4s)")
	Sim.passar(2)
	ok(sa.dados.forca == forca + ganhou, "soltar para o treino")
	-- começa a treinar e sai andando: solta o halter na hora
	achar("💪 TREINAR\n+3 força").Activated:Fire() Sim.passar(0.2)
	ok(halter.Transparency == 0, "halter na mão dentro da área")
	pedir(ana, "saida") Sim.passar(0.1)
	ok(halter.Transparency == 1 and taco.Transparency == 0, "saiu da área: solta o halter e volta o taco")
	local parada = sa.dados.forca
	uis.InputBegan:Fire({ KeyCode = A.Enum.KeyCode.Unknown, UserInputType = A.Enum.UserInputType.MouseButton1 }, false)
	Sim.passar(1)
	uis.InputEnded:Fire({ KeyCode = A.Enum.KeyCode.Unknown, UserInputType = A.Enum.UserInputType.MouseButton1 }, false)
	ok(sa.dados.forca == parada, "clicar fora da área não dá força")
	-- acerta um buraco usando a tela de verdade: espera a mira passar em cima do alvo
	local g, f = mirar(sa.dados, 1, sa.vaga, 1)
	achar("TACADA!").Activated:Fire()
	ok(Golfe.fase == "mira", "botão TACADA abre a mira")
	local limite = Sim.tempo + 6
	repeat Sim.passar(1 / 30) until (math.abs(Golfe.valor - g) < 1.3 and Sim.tempo > limite - 5.5) or Sim.tempo > limite
	Golfe.travar()
	ok(Golfe.fase == "forca", "primeiro toque trava a direção")
	limite = Sim.tempo + 6
	repeat Sim.passar(1 / 30) until math.abs(Golfe.valor - f) < 0.03 or Sim.tempo > limite
	local dinheiro = sa.dados.dinheiro
	Golfe.travar()
	ok(Golfe.fase == "voando", "segundo toque solta a tacada")
	Sim.passar(4)
	do -- o mundo se mexe
		local g for _, x in Sim.workspace.Biomas:GetDescendants() do if x:GetAttribute("Vida") == "gira" then g = x break end end
		local p = g:GetChildren()[2] local antes = p.CFrame.p Sim.passar(.5)
		ok((p.CFrame.p - antes).Magnitude > .5, "o moinho gira")
		ok(#Sim.workspace.Bichos:GetChildren() == 30, "borboletas e pássaros aparecem")
	end
	ok(Sim.workspace:FindFirstChild("AuraTreino"), "acertar liga a aura no jogador")
	Sim.passar(6)
	ok(not Sim.workspace:FindFirstChild("AuraTreino"), "a aura do acerto apaga sozinha")
	ok(sa.dados.buracos == 1 and sa.dados.dinheiro >= dinheiro + 10, "a bola cai no buraco e paga o prêmio")
	ok(Golfe.fase == "livre", "depois do voo o controle volta")
	local b = #Sim.workspace.Efeitos:GetChildren()
	ok(b <= 22, "efeitos são limpos")
	do -- o golpe mexe os dois braços e o taco, e depois volta ao normal
		local corpo = ana.Character
		local solda = corpo.Taco.PrimaryPart.Punho
		local normal, dois = solda.C0, 0
		local braco = corpo.LeftHand.LeftShoulder
		Sim.passar(4)
		pedir(ana, "tacada", { graus = 9, forca = 0.1 })
		for _ = 1, 12 do
			Sim.passar(0.1)
			if solda.C0 ~= normal and braco.Transform.r[5] < 0.99 then dois += 1 end
		end
		ok(dois >= 10, "a tacada mexe os braços e o taco")
		Sim.passar(3)
		ok(solda.C0 == normal, "depois da tacada o taco volta ao normal")
	end
	-- evoluir
	do -- coleção: testar não muda a força, não é salvo e não vale para o que não existe
		local tinha, forca = sa.dados.bola, Formulas.poder(sa.dados)
		do -- HUD: nada encostado em nada, em qualquer tela
			local I, Opcoes = requerer("cliente/Interface"), requerer("compartilhado/Opcoes")
			local ui = I.ui
			local antes = { ui.dono.Visible, ui.renascer.Visible, ui.sobe.Visible, ui.desce.Visible }
			ui.dono.Visible, ui.renascer.Visible, ui.sobe.Visible, ui.desce.Visible = true, true, true, true
			local menor, quem = 999, ""
			for _, t in { { 1920, 1080 }, { 1280, 720 }, { 1024, 768 }, { 844, 390 }, { 667, 375 }, { 1180, 820 } } do
				for _, fator in Opcoes.TAMANHO do
					local s = math.clamp(math.min(t[2] / 680, t[1] / 1040), 0.4, 1.4)
					s = math.min(s * fator, math.max(0.4, math.min(t[1] / 1040, t[2] / 602)))
					local caixas = {}
					local function por(i, x, y, w, h, fundo)
						for _, c in i:GetChildren() do
							if c:IsA("GuiObject") and c.Visible ~= false then
								local p, q, a = c.Position or { 0, 0, 0, 0 }, c.Size or { 0, 0, 0, 0 }, c.AnchorPoint or { X = 0, Y = 0 }
								local cw, ch = q[1] * w + q[2], q[3] * h + q[4]
								local cx, cy = x + p[1] * w + p[2] - a.X * cw, y + p[3] * h + p[4] - a.Y * ch
								if (c.BackgroundTransparency or 0) < 1 then -- o nome embaixo do ícone conta como parte dele
									table.insert(caixas, { cx, cy, cw, if c:FindFirstChild("Nome") then ch + 8 else ch, c.Name .. (if c:IsA("TextButton") then c.Text else "") })
								elseif fundo then
									por(c, cx, cy, cw, ch, false)
								end
							end
						end
					end
					local grupo = { GetChildren = function() return { ui.lateral, ui.baixo, ui.dinheiro.Parent.Parent, ui.barraNivel, ui.sobe, ui.desce } end }
					por(grupo, 0, 0, t[1] / s, t[2] / s, true)
					if #caixas ~= 19 then error("FALHOU: peças da tela medidas: " .. #caixas, 0) end
					for a = 1, #caixas do for b = a + 1, #caixas do
						local p, q = caixas[a], caixas[b]
						local d = math.max(p[1] - q[1] - q[3], q[1] - p[1] - p[3], p[2] - q[2] - q[4], q[2] - p[2] - p[4])
						if d < menor then menor, quem = d, p[5] .. " / " .. q[5] .. " em " .. t[1] .. "x" .. t[2] .. " x" .. fator end
					end end
					for _, c in caixas do if c[1] < 0 or c[2] < 0 or c[1] + c[3] > t[1] / s + 0.1 or c[2] + c[4] > t[2] / s + 0.1 then error("FALHOU: fora da tela: " .. c[5]) end end
				end
			end
			ok(menor >= 9, string.format("nenhum botão da tela encosta no outro (menor distância: %.0f, %s)", menor, quem))
			ui.dono.Visible, ui.renascer.Visible, ui.sobe.Visible, ui.desce.Visible = table.unpack(antes)
			-- menu e opções
			achar("☰ Menu").Activated:Fire() Sim.passar(0.3)
			ok(ui.painelMenu.Visible and not ui.lateral.Visible and not ui.baixo.Visible, "o menu abre e a tela fica limpa")
			achar("MenuOpções").Activated:Fire() Sim.passar(0.3) ok(ui.painelOpcoes.Visible and not ui.painelMenu.Visible, "o menu leva para as opções")
			local function escolher(texto, vez) for _, b in ui.painelOpcoes:GetDescendants() do if b:IsA("TextButton") and b.Text == texto then if (vez or 1) > 1 then vez -= 1 continue end b.Activated:Fire() Sim.passar(0.2) return end end end
			escolher("Sem") escolher("Pequeno") escolher("Leve", 2) -- a primeira é a dos gráficos
			ok(Sim.workspace.Sons.Musica.Volume == 0 and Sim.workspace.Sons.Efeitos.Volume > 0, "dá para desligar só a música")
			ok(sa.dados.opcoes.musica == 1 and sa.dados.opcoes.tamanho == 1 and sa.dados.opcoes.animacoes == 1, "o servidor guarda as opções")
			pedir(ana, "opcao", { id = "musica", n = 99 }) pedir(ana, "opcao", { id = "hack", n = 1 }) pedir(ana, "opcao", 5)
			ok(sa.dados.opcoes.musica == 1 and sa.dados.opcoes.hack == nil, "opção inválida é ignorada")
			for _, x in { { "musica", 3 }, { "tamanho", 2 }, { "animacoes", 2 } } do sa.dados.opcoes[x[1]] = x[2] end
			escolher("Normal") escolher("Completa") Sim.workspace.Sons.Musica.Volume = 0.3
			achar("✕").Activated:Fire()
			for _, b in ui.painelOpcoes:GetDescendants() do if b:IsA("TextButton") and b.Text == "✕" then b.Activated:Fire() end end Sim.passar(0.3)
			ok(I.livre() and ui.lateral.Visible, "fechar o painel traz a tela de volta")
			achar("MenuModo foto").Activated:Fire() ok(not ui.escala.Visible and ui.foto.Visible, "o modo foto esconde tudo")
			ui.foto.Activated:Fire() ok(ui.escala.Visible and not ui.foto.Visible, "e o botãozinho traz de volta")
		end
		achar("🎨 Coleção").Activated:Fire() Sim.passar(1.5)
		local prontos = 0
		for _, v in requerer("cliente/Interface").ui.colecao:GetDescendants() do if v:IsA("ViewportFrame") and v:FindFirstChildOfClass("Model") then prontos += 1 end end
		ok(prontos >= 8 and prontos <= 24, "a Coleção só monta os itens que aparecem na tela: " .. prontos)
		achar("🌎 Biomas").Activated:Fire() Sim.passar(1.5)
		local fotos = 0
		for _, v in requerer("cliente/Interface").ui.painelBiomas:GetDescendants() do if v:IsA("CanvasGroup") then local n = 0 for _, f in v:GetChildren() do if f.Name == "Faixa" and f:FindFirstChildOfClass("UIGradient") then n += 1 end end if n == requerer("cliente/Fotos").FAIXAS then fotos += 1 end end end
		ok(fotos >= 5, "o menu de biomas mostra a foto de cada um: " .. fotos)
		pedir(ana, "visual", { campo = "bola", n = 22 }) pedir(ana, "visual", { campo = "taco", n = 25 }) pedir(ana, "visual", { campo = "halter", n = 20 })
		ok(sa.bola.Name == Config.bolas[22].nome and ana.Character:GetAttribute("Taco") == 25 and ana.Character:GetAttribute("Halter") == 20, "dá para testar qualquer item")
		ok(sa.dados.bola == tinha and Formulas.poder(sa.dados) == forca and not sa.dados.visual.bola, "testar não dá força nem fica salvo")
		pedir(ana, "visual", { campo = "bola", n = 999 }) pedir(ana, "visual", { campo = "dinheiro", n = 1 }) pedir(ana, "visual", "x")
		ok(sa.bola.Name == Config.bolas[22].nome, "pedido inválido não muda nada")
		Sim.passar(125)
		ok(sa.bola.Name == Config.bolas[tinha].nome and ana.Character:GetAttribute("Taco") == sa.dados.taco, "o teste acaba depois de 2 minutos")
	end
	sa.dados.dinheiro = 1e30
	for _ = 1, #Config.tacos do pedir(ana, "evoluirTaco") pedir(ana, "evoluirBola") pedir(ana, "evoluirHalter") Sim.passar(0.2) end
	ok(#Config.tacos == 70 and sa.dados.taco == 70 and sa.dados.bola == 70 and sa.dados.halter == 70 and ana.Character.Taco, "taco e bola evoluem até a última forma")
	-- joga os 8 biomas até zerar, sempre no buraco dourado
	sa.dados.forca = 1e7
	for i = 1, #Config.biomas do
		ok(sa.dados.bioma == i, "jogando em " .. Config.biomas[i].nome)
		if i < 8 then pedir(ana, "viajar", i + 1) assert(sa.dados.bioma == i, "bloqueado") end
		local gg, ff = mirar(sa.dados, i, sa.vaga, 3)
		pedir(ana, "tacada", { graus = gg, forca = ff })
		Sim.passar(4.5)
		assert(sa.dados.liberado == i + 1, "libera")
		pedir(ana, "viajar", i + 1)
		Sim.passar(1)
	end
	pedir(ana, "renascer")
	ok(sa.dados.renascimentos == 1 and sa.dados.taco == 1 and sa.dados.bioma == 1 and Formulas.treino(sa.dados) == 2 * Config.halteres[1].treino, "renascer volta ao começo com o dobro de treino")
end

if PARTE == "loja" then
	local Loja = requerer("compartilhado/Loja")
	local mercado = Sim.servico("MarketplaceService")
	local function finge(id, passe, comprou) mercado.PromptGamePassPurchaseFinished:Fire(ana, passe, comprou) end
	for id, passe in Loja.IDS do ok(passe == 0 or passe % 1 == 0, "passe " .. id .. " é um número") Loja.IDS[id] = 0 end
	pedir(ana, "comprar", "forca2") Sim.passar(2)
	ok(not sa.dados.passes.forca2 and #Sim.janelas == 0, "sem o ID do passe, ninguém ganha nem compra")
	Sim.studio = true pedir(ana, "comprar", "forca2") Sim.studio = false Sim.passar(2)
	ok(sa.dados.passes.forca2, "no Studio dá para testar de graça")
	sa.dados.passes.forca2 = nil
	local n = 900 for _, l in { Loja.vantagens, Loja.skins } do for _, i in l do n += 1 Loja.IDS[i.id] = n end end
	local treino, alcance = Formulas.treino(sa.dados), Formulas.alcance(sa.dados)
	pedir(ana, "comprar", "forca2") Sim.passar(2)
	ok(#Sim.janelas == 1 and Sim.janelas[1] == Loja.IDS.forca2 and not sa.dados.passes.forca2, "comprar abre a janela do Roblox e não dá nada antes de pagar")
	finge("forca2", Loja.IDS.forca2, false) finge("x", 12345, true) finge("x", 0, true) Sim.passar(1)
	ok(next(sa.dados.passes) == nil, "cancelar ou outro passe não liga nada")
	finge("forca2", Loja.IDS.forca2, true) finge("taco2", Loja.IDS.taco2, true) Sim.passar(1)
	ok(Formulas.treino(sa.dados) == treino * 2 and Formulas.treino(Sim.ultimo[ana]) == treino * 2, "Força x2 dobra o treino, no servidor e na tela")
	local ganho = Formulas.alcance(sa.dados) / alcance
	ok(ganho > 1.085 and ganho < 1.1, string.format("Taco Forte x2: tacada %.1f%% mais longe", (ganho - 1) * 100))
	pedir(ana, "comprar", "forca2") Sim.passar(2) ok(#Sim.janelas == 1, "quem já tem não paga de novo")
	-- skins
	local n1 = Loja.PRIMEIRA + 1
	pedir(ana, "visual", { campo = "taco", n = n1 }) Sim.passar(1)
	ok(sa.teste.taco == n1 and not sa.dados.visual.taco and ana.Character:GetAttribute("Taco") == n1, "dá para experimentar a skin antes de comprar")
	Sim.passar(121) ok(not sa.teste.taco and ana.Character:GetAttribute("Taco") == sa.dados.taco, "e o teste acaba em 2 minutos")
	finge("dragao", Loja.IDS.dragao, true) Sim.passar(1)
	ok(sa.dados.visual.taco == n1 and ana.Character:GetAttribute("Taco") == n1, "a skin comprada vai para a mão")
	sa.dados.dinheiro = 1e6 pedir(ana, "evoluirTaco") Sim.passar(6)
	ok(sa.dados.taco == 2 and ana.Character:GetAttribute("Taco") == n1, "evoluir o taco não tira a skin")
	pedir(ana, "visual", { campo = "taco", n = 2 }) Sim.passar(1) ok(ana.Character:GetAttribute("Taco") == 2, "dá para voltar ao taco normal")
	pedir(ana, "visual", { campo = "taco", n = n1 }) Sim.passar(1)
	sa.dados.liberado = #Config.biomas + 1 pedir(ana, "renascer") Sim.passar(2)
	ok(sa.dados.renascimentos == 1 and sa.dados.passes.forca2 and sa.dados.visual.taco == n1, "renascer não apaga as compras")
	for _, lixo in { 0, n1, "nada", {}, true } do pedir(ana, "comprar", lixo) pedir(ana, "visual", { campo = "taco", n = 999 }) pedir(ana, "visual", { campo = "bola", n = n1 }) pedir(ana, "visual", { campo = "taco", n = 0 / 0 }) end
	Sim.passar(2) ok(sa.dados.visual.taco == n1 and not sa.dados.visual.bola, "pedidos inválidos na loja são ignorados")
	-- sai e volta: quem decide é o Roblox, não o que foi salvo
	Players.PlayerRemoving:Fire(ana) Sim.passar(1)
	ok(Sim.salvos.jogador_1.passes == nil and Sim.salvos.jogador_1.visual.taco == n1, "as compras não ficam no jogo salvo")
	A.task.spawn(Jogadores.entrar, ana) Sim.passar(2) sa = Jogadores.sessoes[ana]
	ok(not sa.dados.passes.dragao and ana.Character:GetAttribute("Taco") == 1, "sem a compra confirmada, a skin não aparece")
	Players.PlayerRemoving:Fire(ana) Sim.passar(1)
	Sim.comprados[Loja.IDS.dragao], Sim.comprados[Loja.IDS.forca2] = true, true Sim.falhasLoja = 5
	A.task.spawn(Jogadores.entrar, ana) Sim.passar(12) sa = Jogadores.sessoes[ana]
	ok(sa.dados.passes.dragao and sa.dados.passes.forca2 and not sa.dados.passes.taco2 and ana.Character:GetAttribute("Taco") == n1, "ao voltar, o jogo acha as compras mesmo se o Roblox falhar no começo")
	-- a tela
	local b = achar("💎 Loja") b.Activated:Fire() Sim.passar(1)
	local achou = {} for _, x in ana.PlayerGui:GetDescendants() do if x:IsA("TextButton") then achou[x.Text] = true end end
	ok(achou["✅ ATIVADO"] and achou["USANDO"] and achou[utf8.char(0xE002) .. " " .. Loja.IDS.taco2], "a loja mostra o preço, o que já é seu e o que está em uso")
	for k in Loja.skins do assert(requerer("compartilhado/Modelos").taco(Loja.PRIMEIRA + k, true).PrimaryPart) end
	ok(true, "todas as skins têm modelo")
end

if PARTE == "dono" then
	local Poderes, Loja, Voo = requerer("compartilhado/Poderes"), requerer("compartilhado/Loja"), requerer("cliente/Voo")
	local Dono = requerer("servidor/Dono")
	local function poder(id, ligar) pedir(ana, "poder", { id = id, ligar = ligar }) Sim.passar(0.5) end
	local function meu() return Sim.ultimo[ana] end
	local botao = achar("👑 Dono")
	-- quem não é dono
	poder("todos", true) poder("dinheiro", true)
	ok(next(sa.poderes) == nil and meu().dono == nil and meu().poderes == nil and not botao.Visible, "quem não é dono não vê o painel nem liga nada")
	-- quem é dono
	local jogo = Sim.game
	jogo.CreatorType, jogo.CreatorId = A.Enum.CreatorType.User, 77
	ok(not Dono.conferir(ana), "outra conta não é dona")
	jogo.CreatorId = 1 ok(Dono.conferir(ana), "quem criou o jogo é dono")
	jogo.CreatorType = A.Enum.CreatorType.Group
	ok(not Dono.conferir(ana), "jogo de grupo: o número igual não engana")
	Sim.grupos = { [1] = { { Id = 1, Rank = 254 } } } ok(not Dono.conferir(ana), "jogo de grupo: administrador não é dono")
	Sim.grupos = { [1] = { { Id = 1, Rank = 255 } } } ok(Dono.conferir(ana), "jogo de grupo: só o dono do grupo")
	jogo.CreatorType = A.Enum.CreatorType.User
	Players.PlayerRemoving:Fire(ana) Sim.passar(1)
	A.task.spawn(Jogadores.entrar, ana) Sim.passar(2) sa = Jogadores.sessoes[ana]
	ok(sa.dono and meu().dono and botao.Visible, "o dono vê o botão do painel")
	local bia = novoJogador("Bia", 2) A.task.spawn(Jogadores.entrar, bia) Sim.passar(2)
	pedir(bia, "poder", { id = "todos", ligar = true }) Sim.passar(1)
	ok(next(Jogadores.sessoes[bia].poderes) == nil and Sim.ultimo[bia].dono == nil, "outro jogador no mesmo servidor continua normal")
	for _, lixo in { 5, "voar", {}, { id = "voar" }, { id = "nada", ligar = true }, { id = 3, ligar = true }, { id = "voar", ligar = 1 } } do pedir(ana, "poder", lixo) end
	ok(next(sa.poderes) == nil, "pedidos inválidos são ignorados")
	-- dinheiro e força
	local d = sa.dados d.dinheiro, d.forca = 50, 10
	poder("dinheiro", true) pedir(ana, "evoluirBola") Sim.passar(5) pedir(ana, "melhorar", "alvo") Sim.passar(1)
	ok(d.bola == 2 and d.melhorias.alvo == 1 and d.dinheiro >= 50 and d.dinheiro < 1e6, "dinheiro infinito: compra sem gastar o dinheiro de verdade")
	ok(ana.leaderstats.Dinheiro.Value == "$∞", "a tela mostra ∞")
	poder("dinheiro", false) ok(meu().dinheiro < 1e6, "desligou: volta o dinheiro de verdade")
	poder("forca", true) ok(Formulas.nivel(meu()) == 999 and Formulas.alcanceNoBioma(meu(), 8) > 0 and d.forca == 10, "força infinita: nível 999, sem mudar a força salva")
	-- sempre dourado
	poder("mira", true) local b = d.buracos
	pedir(ana, "tacada", { graus = -Config.ANGULO, forca = 0 }) Sim.passar(5)
	ok(d.buracos == b + 1 and d.liberado == 2 and d.dinheiro < 1e12, "sempre dourado: tacada torta cai no buraco dourado")
	-- tudo liberado
	poder("tudo", true) pedir(ana, "viajar", #Config.biomas) Sim.passar(2)
	ok(d.bioma == #Config.biomas and meu().taco == #Config.tacos and ana.Character:GetAttribute("Taco") == #Config.tacos and meu().passes.dragao, "tudo liberado: itens, biomas e loja")
	pedir(ana, "visual", { campo = "bola", n = 40 }) Sim.passar(1) ok(d.visual.bola == 40, "pode usar qualquer item")
	Players.PlayerRemoving:Fire(ana) Sim.passar(1)
	local salvo = Sim.salvos.jogador_1
	ok(salvo.taco == 1 and salvo.forca < 1e27 and salvo.dinheiro < 1e60 and salvo.poderes == nil and not salvo.passes, "nada infinito é salvo")
	A.task.spawn(Jogadores.entrar, ana) Sim.passar(2) sa = Jogadores.sessoes[ana] d = sa.dados
	ok(next(sa.poderes) == nil and d.bioma == 2 and d.taco == 1 and ana.Character:GetAttribute("Taco") == 1, "ao voltar, está tudo como era de verdade")
	poder("todos", true) pedir(ana, "viajar", 5) Sim.passar(1) poder("todos", false)
	ok(d.bioma == 2 and next(sa.poderes) == nil and ana.Character:GetAttribute("Taco") == 1, "desligar tudo volta para o bioma e o taco de verdade")
	-- treino livre, velocidade e pulo
	pedir(ana, "saida") Sim.passar(1) local f = d.forca pedir(ana, "treinar") Sim.passar(1) ok(d.forca == f, "sem o poder, só treina na academia")
	poder("treino", true) pedir(ana, "treinar") Sim.passar(1) ok(d.forca > f, "treino livre funciona fora dela")
	poder("velocidade", true) poder("pulo", true)
	local hum = ana.Character:FindFirstChildOfClass("Humanoid")
	ok(hum.WalkSpeed == Poderes.VELOCIDADE and hum.JumpHeight == Poderes.PULO, "corre e pula mais")
	Sim.estadoCorpo = nil uis.JumpRequest:Fire() ok(Sim.estadoCorpo == "Jumping", "pula de novo no ar")
	-- voar
	local raiz = ana.Character.HumanoidRootPart
	hum.MoveDirection = A.Vector3.new(0, 0, -1)
	poder("voar", true)
	local lv = raiz:FindFirstChild("LinearVelocity")
	ok(Voo.voando and lv and hum.PlatformStand and lv.VectorVelocity.Magnitude > 50, "voa para onde anda")
	hum.MoveDirection = A.Vector3.zero Sim.teclas.Space = true Sim.passar(0.2)
	ok(raiz.LinearVelocity.VectorVelocity.Y > 40, "espaço sobe") Sim.teclas.Space = nil
	Sim.teclas.LeftControl = true raiz.CFrame = A.CFrame.new(raiz.Position.X, 3, raiz.Position.Z) Sim.passar(0.2) ok(raiz.LinearVelocity.VectorVelocity.Y >= 0, "voando rente ao chão, não entra na terra")
	raiz.CFrame += A.Vector3.new(0, 20, 0) Sim.passar(0.2) ok(raiz.LinearVelocity.VectorVelocity.Y < -40, "ctrl desce") Sim.teclas.LeftControl = nil
	Sim.passar(0.2) ok(raiz.LinearVelocity.VectorVelocity.Magnitude < 0.01, "parado, fica flutuando")
	raiz.CFrame = raiz.CFrame + A.Vector3.new(0, 300, 0) Sim.passar(0.6) ok(raiz.Position.Y > 250, "voando alto, o jogo não puxa de volta")
	Golfe.comecar(meu()) Sim.passar(0.3)
	ok(not Voo.voando and not raiz:FindFirstChild("LinearVelocity") and not hum.PlatformStand and raiz.Position.Y < 10, "na tacada, desce para o lado da bola")
	Golfe.cancelar() Sim.passar(0.3) ok(Voo.voando, "e volta a voar depois")
	hum.Health = 0 Sim.passar(4) ok(Voo.voando and ana.Character.HumanoidRootPart:FindFirstChild("LinearVelocity"), "morreu e nasceu de novo: continua voando")
	poder("voar", false) ok(not Voo.voando and not ana.Character:FindFirstChildOfClass("Humanoid").PlatformStand, "desligou: volta a andar")
	-- a tela
	botao.Activated:Fire() Sim.passar(1) local lig = 0
	for _, x in ana.PlayerGui:GetDescendants() do if x:IsA("TextButton") and x.Text == "LIGAR" then lig += 1 x.Activated:Fire() end end Sim.passar(1)
	ok(lig == 5 and sa.poderes.voar and sa.poderes.dinheiro and sa.poderes.tudo, "os botões do painel ligam cada poder")
	achar("DESLIGAR TUDO").Activated:Fire() Sim.passar(1) ok(next(sa.poderes) == nil, "e o botão desliga tudo")
end

if PARTE == "defesas" then
	pedir(ana, "tacada", { graus = 0, forca = 1 })
	local n = sa.proximaTacada
	pedir(ana, "tacada", { graus = 0, forca = 1 })
	ok(sa.proximaTacada == n, "não dá para dar duas tacadas ao mesmo tempo")
	Sim.passar(4)
	pedir(ana, "viajar", 2) pedir(ana, "evoluirTaco") pedir(ana, "renascer")
	ok(sa.dados.bioma == 1 and sa.dados.taco == 1 and sa.dados.renascimentos == 0, "sem dinheiro e sem liberar, nada muda")
	for _, nome in { "treinar", "tacada", "evoluirTaco", "evoluirHalter", "melhorar", "viajar", "academia", "saida", "renascer", "inventada" } do
		for _, lixo in { {}, "x", 1.5, -1, 0 / 0, true, 1e300, { graus = 0 / 0, forca = 1 }, { graus = 999, forca = 1 }, { graus = 0, forca = 50 }, { graus = "a", forca = {} } } do pedir(ana, nome, lixo) end
		pedir(ana, nome) pedir(ana, 5)
		Sim.passar(1.1)
	end
	ok(sa.dados.bioma == 1 and sa.dados.buracos == 0 and sa.dados.dinheiro < 200, "pedidos inválidos são ignorados")
	pedir(ana, "academia") Sim.passar(1.1)
	local f = sa.dados.forca
	for _ = 1, 100 do pedir(ana, "treinar") end
	ok(sa.dados.forca <= f + 3 and sa.pedidos > 40, "clicador rápido demais não ajuda")
	Sim.passar(1)
	ana.Character.Humanoid.Health = 0
	Sim.passar(4)
	ok(ana.Character.Humanoid.Health > 0 and ana.Character:FindFirstChild("Taco"), "botão Reiniciar devolve o corpo com o taco")
	ana.Character.HumanoidRootPart.CFrame = A.CFrame.new(9999, 5, 0)
	Sim.passar(1)
	ok(math.abs(ana.Character.HumanoidRootPart.Position.X - Config.tee(1, 1).X) < 30, "quem sai do campo volta para a saída")
	sa.dados.dinheiro, sa.dados.liberado = 1e7, 9
	Sim.passar(1)
	local cliques = 0
	for _ = 1, 2 do for _, b in ana.PlayerGui:GetDescendants() do if b:IsA("TextButton") and b.Parent then b.Activated:Fire() cliques += 1 Sim.passar(0.15) end end end
	ok(cliques > 40, "todos os botões funcionam (" .. cliques .. " cliques)")
	Sim.passar(8)
	for _, k in { "E", "Q", "E" } do tecla(k) Sim.passar(0.5) end
	tecla("E") Sim.passar(0.5) tecla("E") Sim.passar(5)
	uis.InputBegan:Fire({ KeyCode = A.Enum.KeyCode.Unknown, UserInputType = A.Enum.UserInputType.MouseButton1 }, false)
	uis.TouchTapInWorld:Fire(A.Vector2.new(5, 5), false)
	local pps = Sim.servico("ProximityPromptService")
	pps.PromptTriggered:Fire({ Name = "VerHalteres" })
	Sim.passar(1)
	ok(Golfe.fase == "livre", "teclado, mouse e toque funcionam")
	-- morrer no meio da mira não prende a câmera
	Golfe.comecar(Sim.ultimo[ana])
	ana.Character.Humanoid.Health = 0
	Sim.passar(4)
	ok(Golfe.fase == "livre", "cair no meio da mira não trava o jogo")
end

if PARTE == "tutorial" then
	local T, I = requerer("cliente/Tutorial"), requerer("cliente/Interface")
	local function apertar(b) b.Activated:Fire() Sim.passar(0.3) end
	local function bater(certo) -- toca na tela quando fica verde (ou erra de propósito)
		apertar(I.ui.tacada)
		ok(T.passo == 5, "a tacada começa e o tutorial explica a mira")
		local fim = Sim.tempo + 12
		repeat Sim.passar(1 / 30) until Golfe.noAlvo or Sim.tempo > fim
		I.ui.toque.Activated:Fire() Sim.passar(1 / 30)
		repeat Sim.passar(1 / 30) until ((Golfe.noAlvo ~= nil) == certo and (certo or Golfe.valor > 0.1)) or Sim.tempo > fim
		I.ui.toque.Activated:Fire()
		ok(Sim.tempo < fim and Golfe.fase == "voando", "tocou na hora certa")
		Sim.passar(8)
	end
	ok(T.passo == 1, "quem entra pela primeira vez vê o tutorial")
	for _, b in ana.PlayerGui:GetDescendants() do if b:IsA("TextButton") and b.Text == "BORA!" then apertar(b) break end end
	ok(T.passo == 2 and I.ui.treinar:FindFirstChild("Seta"), "a seta mostra o botão da academia")
	apertar(I.ui.treinar) Sim.passar(0.5)
	ok(T.passo == 3, "chegar na academia passa para o treino")
	for _ = 1, 12 do apertar(I.ui.treinar) Sim.passar(0.3) end
	ok(T.passo == 4 and I.ui.tacada:FindFirstChild("Seta") and not I.ui.treinar:FindFirstChild("Seta"), "ficou forte: a seta vai para a TACADA")
	bater(false)
	ok(T.passo == 4 and sa.dados.buracos == 0, "errou: o tutorial pede para tentar de novo")
	bater(true)
	ok(sa.dados.buracos == 1 and T.passo == 6, "tocar no verde acerta o buraco")
	ok(sa.dados.dinheiro >= 100 and sa.dados.tutorial == 1, "ganha o presente")
	local tinha = sa.dados.dinheiro pedir(ana, "tutorial", 1) pedir(ana, "tutorial", {}) pedir(ana, "tutorial")
	ok(sa.dados.dinheiro == tinha, "o presente vem uma vez só")
	apertar(I.ui.evo_taco.botao) Sim.passar(0.5)
	ok(sa.dados.taco == 2 and T.passo == 7, "comprou o taco novo")
	for _, b in ana.PlayerGui:GetDescendants() do if b:IsA("TextButton") and b.Text == "JOGAR!" then apertar(b) break end end
	ok(T.passo == 0 and sa.dados.tutorial == 2 and not I.ui.evo_taco.botao:FindFirstChild("Seta"), "o tutorial termina e não volta")
	achar("❓ Ajuda").Activated:Fire()
	ok(T.passo == 1, "o botão Ajuda mostra de novo")
	A.task.spawn(function() executar("primeiro/Abertura.client") end) Sim.passar(3)
	ok(not ana.PlayerGui:FindFirstChild("Abertura"), "a tela de abertura sai quando o jogo está pronto")
end

if PARTE == "salvar" then
	local bia = novoJogador("Bia", 2)
	A.task.spawn(function() Players.PlayerAdded:Fire(bia) end) Sim.passar(1)
	local sb = Jogadores.sessoes[bia]
	ok(sb.vaga ~= sa.vaga, "cada jogador tem seu lugar")
	pedir(bia, "tacada", { graus = 0, forca = 0.6 }) Sim.passar(0.6)
	ok(#Sim.workspace.Efeitos:GetChildren() > 20, "os outros veem a bola voar")
	Sim.passar(4)
	sb.dados.dinheiro, sb.dados.taco, sb.dados.melhorias.alvo = 777, 3, 4
	Players.PlayerRemoving:Fire(bia) bia.Parent = nil
	ok(Sim.salvos.jogador_2.taco == 3, "progresso salvo ao sair")
	local bia2 = novoJogador("Bia", 2)
	A.task.spawn(function() Players.PlayerAdded:Fire(bia2) end) Sim.passar(0.5)
	local s2 = Jogadores.sessoes[bia2].dados
	ok(s2.taco == 3 and s2.melhorias.alvo == 4 and s2.dinheiro >= 777, "progresso carregado ao voltar")
	-- sair com a bola no ar
	pedir(bia2, "tacada", { graus = 0, forca = 1 })
	Players.PlayerRemoving:Fire(bia2) bia2.Parent = nil
	Sim.passar(4)
	Sim.salvos.jogador_9 = { taco = 5, forca = 900 }
	local velho = novoJogador("Velho", 9)
	A.task.spawn(function() Players.PlayerAdded:Fire(velho) end) Sim.passar(0.5)
	ok(Jogadores.sessoes[velho].dados.halter == 5, "progresso antigo ganha um halter do nível do taco")
	Players.PlayerRemoving:Fire(velho) velho.Parent = nil
	ok(true, "sair com a bola no ar não dá erro")
	Sim.falharDados = true
	local bia3 = novoJogador("Bia", 2)
	A.task.spawn(function() Players.PlayerAdded:Fire(bia3) end) Sim.passar(8)
	Players.PlayerRemoving:Fire(bia3)
	ok(Sim.salvos.jogador_2.taco == 3, "falha ao carregar não apaga o progresso salvo")
	Sim.falharDados = false
	sa.dados.forca = 555
	for _, fechar in Sim.fechar do A.task.spawn(fechar) end
	Sim.passar(1)
	ok(Sim.salvos.jogador_1.forca == 555, "salva quando o servidor desliga")
end

if PARTE == "animacao" then
	do -- o taco não entra no chão, nem parado na mão nem durante a tacada (corpo com as medidas do R15)
		local T, Mo, Cfg = requerer("cliente/Tacada"), requerer("compartilhado/Modelos"), requerer("compartilhado/Config")
		local C, V = Sim.ambiente.CFrame, Sim.ambiente.Vector3.new
		local J = {}
		local function junta(nome, c0, c1)
			J[nome] = { C0 = c0, C1 = c1, Transform = C.new(), IsA = function(_, k) return k == "Motor6D" end }
		end
		junta("Waist", C.new(0, 0.2, 0), C.new(0, -0.8, 0))
		for nome, l in { Right = 1, Left = -1 } do
			junta(nome .. "Shoulder", C.new(l, 0.56, 0), C.new(-l * 0.5, 0.4, 0))
			junta(nome .. "Elbow", C.new(0, -0.33, 0), C.new(0, 0.26, 0))
			junta(nome .. "Wrist", C.new(0, -0.5, 0), C.new(0, 0.125, 0))
		end
		local function liga(j) return j.C0 * j.Transform * j.C1:Inverse() end
		local normal, solda = C.new(0, -0.15, 0) * C.Angles(Cfg.PUNHO, 0, 0), {}
		local pior, qual = 99, ""
		for n = 1, #Cfg.tacos + 4 do
			local id = if n <= #Cfg.tacos then n else 100 + n - #Cfg.tacos
			local m = Mo.taco(id, true)
			local function baixo(mao, onde)
				for _, p in m:GetChildren() do
					if p:IsA("BasePart") and (p.Transparency or 0) < 0.9 then
						local cf, t = mao * p.CFrame, p.Size
						local r = cf.r
						local redonda = p:FindFirstChildOfClass("SpecialMesh") or (p.ClassName == "Part" and p.Shape and p.Shape.Name == "Ball")
						local meia = if redonda then math.sqrt((r[4] * t.X) ^ 2 + (r[5] * t.Y) ^ 2 + (r[6] * t.Z) ^ 2) / 2 else (math.abs(r[4]) * t.X + math.abs(r[5]) * t.Y + math.abs(r[6]) * t.Z) / 2
						if cf.p.Y - meia < pior then
							pior, qual = cf.p.Y - meia, onde .. " " .. id
						end
					end
				end
			end
			for graus = -50, 50, 25 do -- o braço balança andando
				baixo(C.new(0, 3.2, 0) * C.Angles(math.rad(graus), 0, 0) * C.new(0, -1.1, 0) * normal, "na mão")
			end
			for q = 0, 34, 1 do
				local b, g, t = T.golpe(q * 0.05, 0, 1)
				T.pose(J, solda, normal, id, b, g, t, 1)
				baixo(C.new(0, 2.2, 0) * liga(J.Waist) * liga(J.RightShoulder) * liga(J.RightElbow) * liga(J.RightWrist) * solda.C0, "golpe")
			end
		end
		ok(pior > 0.15, string.format("nenhum taco entra no chão (mais baixo: %.2f, %s)", pior, qual))
	end
	local Magia, Encanto = requerer("cliente/Magia"), requerer("cliente/Encanto")
	local Modelos = requerer("compartilhado/Modelos")
	local E = A.Enum
	local magias = Sim.workspace.Magia
	Encanto.PERTO = 1e9 -- o simulador não leva as peças soldadas junto com o corpo
	-- todo item tem peças que se mexem
	for _, l in { { Config.tacos, Modelos.taco }, { Config.halteres, Modelos.halter }, { Config.bolas, Modelos.bola } } do
		for n, info in l[1] do
			local vivas = 0
			for _, p in l[2](n):GetChildren() do if p:GetAttribute("Anima") then vivas += 1 end end
			assert(vivas > 0, info.nome .. " está parado")
		end
	end
	ok(true, "os 210 itens têm partes que se mexem")
	local function foto(m, solda)
		local r = {}
		for _, p in m:GetChildren() do
			if p:GetAttribute("Anima") then
				local w = p:FindFirstChildOfClass("Weld")
				r[p] = if solda then w.C0 else p.CFrame
			end
		end
		return r
	end
	local function mudou(a, b)
		local n = 0
		for p, cf in a do if b[p] and ((cf.Position - b[p].Position).Magnitude > 0.001 or (cf.LookVector - b[p].LookVector).Magnitude > 0.001 or (cf:VectorToWorldSpace(A.Vector3.xAxis) - b[p]:VectorToWorldSpace(A.Vector3.xAxis)).Magnitude > 0.001) then n += 1 end end
		return n
	end
	pedir(ana, "visual", { campo = "taco", n = 48 }) pedir(ana, "visual", { campo = "bola", n = 48 }) pedir(ana, "visual", { campo = "halter", n = 48 })
	Sim.passar(1.5)
	Sim.workspace.CurrentCamera.CFrame = A.CFrame.new(sa.bola.PrimaryPart.Position + A.Vector3.new(0, 5, 10))
	Sim.passar(0.6)
	local taco, bola = ana.Character.Taco, sa.bola
	local t1, b1 = foto(taco, true), foto(bola)
	Sim.passar(0.4)
	ok(mudou(t1, foto(taco, true)) > 5, "o taco na mão se mexe")
	ok(mudou(b1, foto(bola)) > 5, "a bola na saída se mexe")
	local maior = 0
	for p in t1 do maior = math.max(maior, (p:FindFirstChildOfClass("Weld").C0.Position).Magnitude) end
	Sim.passar(20)
	local depois = 0
	for p in t1 do depois = math.max(depois, (p:FindFirstChildOfClass("Weld").C0.Position).Magnitude) end
	ok(math.abs(depois - maior) < 1.5, "as peças não escapam do taco com o tempo")
	-- cada explosão roda até o fim e não deixa nada para trás
	Golfe.cancelar()
	Sim.passar(4)
	assert(#magias:GetChildren() == 0, "sobrou magia antes")
	local vistas, pico = {}, 0
	for _, b in Config.bolas do
		local nome = requerer("compartilhado/Elementos").de(b).magia
		if not vistas[nome] then
			vistas[nome] = true
			Magia.explodir(b, A.Vector3.new(0, 0, 0), 3, true)
			Sim.passar(0.6)
			local n = 0
			for _, p in magias:GetDescendants() do if p:IsA("BasePart") then n += 1 end end
			pico = math.max(pico, n)
			Sim.passar(4)
			assert(#magias:GetChildren() == 0, "a explosão " .. nome .. " deixou peças")
		end
	end
	local quantas = 0 for _ in vistas do quantas += 1 end
	ok(quantas == 11 and pico < 260, "as 11 explosões funcionam e somem (no máximo " .. pico .. " peças)")
	-- cerimônia de evolução
	for _, l in { { "taco", "evoluirTaco" }, { "bola", "evoluirBola" }, { "halter", "evoluirHalter" } } do
		sa.dados.dinheiro = 1e9
		pedir(ana, l[2]) Sim.passar(0.5)
		assert(magias:FindFirstChild("Evolucao"), "cerimônia " .. l[1])
		Sim.passar(5)
		assert(#magias:GetChildren() == 0, "a cerimônia de " .. l[1] .. " deixou peças")
	end
	ok(Sim.workspace.CurrentCamera.CameraType == E.CameraType.Custom and Sim.workspace.CurrentCamera.FieldOfView == 70, "evoluir mostra a cerimônia e devolve a câmera")
	-- várias compras seguidas e uma tacada no meio
	sa.dados.dinheiro = 1e9
	pedir(ana, "evoluirTaco") Sim.passar(0.3) pedir(ana, "evoluirBola") Sim.passar(0.3)
	ok(#(function() local r = {} for _, x in magias:GetChildren() do if x.Name == "Evolucao" then table.insert(r, x) end end return r end)() == 1, "compras seguidas mostram só a última")
	Golfe.comecar(Sim.ultimo[ana]) Sim.passar(0.5)
	ok(Golfe.fase ~= "livre", "dá para começar a tacada no meio da cerimônia")
	Golfe.cancelar() Sim.passar(6)
	ok(#magias:GetChildren() == 0 and Sim.workspace.CurrentCamera.CameraType == E.CameraType.Custom, "e a câmera volta para o jogador")
	-- tacada inteira: carga, rastro, explosão e volta
	Golfe.comecar(Sim.ultimo[ana]) Sim.passar(0.3) Golfe.cancelar() Sim.passar(1)
	ok(#magias:GetChildren() == 0, "a energia da mira some quando cancela")
	sa.dados.forca = 1e7
	local g, f = mirar(sa.dados, 1, sa.vaga, 3)
	pedir(ana, "tacada", { graus = g, forca = f }) Sim.passar(12)
	ok(#magias:GetChildren() == 0 and Golfe.fase == "livre", "depois da tacada não sobra nada no campo")
	-- treino e viagem
	pedir(ana, "academia") Sim.passar(1.2) pedir(ana, "treinar") Sim.passar(4)
	pedir(ana, "viajar", 2) Sim.passar(5)
	ok(sa.dados.bioma == 2 and #magias:GetChildren() == 0, "treinar e viajar animam e limpam tudo")
end
if PARTE == "eventos" then
	local Eventos, Festa, I, Cinema, Festival = requerer("compartilhado/Eventos"), requerer("servidor/Festa"), requerer("cliente/Interface"), requerer("cliente/Cinema"), requerer("cliente/Festival")
	local ws, d = Sim.workspace, sa.dados
	for _, b in ana.PlayerGui:GetDescendants() do if b:IsA("TextButton") and b.Text == "Pular" then b.Activated:Fire() break end end Sim.passar(1)
	ok(not Eventos.agora() and Eventos.faltam() > 60 and Eventos.faltam() <= Eventos.PRIMEIRO, "o primeiro evento vem logo depois de entrar")
	-- um ciclo inteiro: seis eventos, um a cada 5 minutos, sem repetir
	local vistos, quantos, inicios, cenas, antes = {}, 0, {}, 0, false
	local function base() local e = Formulas.evento Formulas.evento = nil local a, b, c = Formulas.treino(d), Formulas.premioBuraco(d, 1, 3), Formulas.raioAlvo(d, 1, 3) Formulas.evento = e return a, b, c end
	for _ = 1, 6000 do
		Sim.passar(0.25)
		if Cinema.ativa and not antes then cenas += 1 end antes = Cinema.ativa
		local e = Eventos.agora()
		if e and #inicios < 1 or e and inicios[#inicios] ~= e.inicio then
			table.insert(inicios, e.inicio)
			ok(not vistos[e.info.id], "evento novo: " .. e.info.nome) vistos[e.info.id] = true quantos += 1
			Sim.passar(7)
			ok(ws:FindFirstChild("Festival") and #ws.Festival:GetDescendants() < 500, "o palco aparece na minha pista (" .. #ws.Festival:GetDescendants() .. " peças)")
			ok(I.ui.faixaDica.Visible and I.ui.dica.Text:find(Eventos.titulo(e.info), 1, true), "a faixa mostra o nome e o tempo: " .. I.ui.dica.Text)
			local a, b, c = base()
			ok(math.abs(Formulas.treino(d) - a * (e.info.treino or 1)) <= 1 and math.abs(Formulas.premioBuraco(d, 1, 3) - b * (e.info.dinheiro or 1)) <= 1 and math.abs(Formulas.raioAlvo(d, 1, 3) - c * (e.info.alvo or 1)) < 1e-6, "o bônus vale nas contas")
			if e.info.alvo then
				local g, f = mirar(d, 1, sa.vaga, 1) local v = table.clone(d) v.forca = 1e9
				for k = 1, 3 do local gg, ff = mirar(v, 1, 1, k) assert(Formulas.acerto(v, 1, 1, Formulas.queda(v, 1, 1, gg, ff)) == k, "com o buraco gigante cada alvo ainda é o seu") end
			end
			if e.info.cai then
				local pos, quando = Eventos.coisa(e.semente, sa.vaga, 3, Config.biomas[1].longe)
				local campo = if e.info.cai == "estrela" then "dinheiro" else "forca"
				local v = d[campo]
				pedir(ana, "pegar", 9) ok(d.forca == d.forca and not sa.pegos[9], "não dá para pegar o que ainda não caiu")
				for _, lixo in { 0, 17, 1.5, -3, 0 / 0, "1", {}, true } do pedir(ana, "pegar", lixo) end
				repeat Sim.passar(0.25) until ws:GetServerTimeNow() - e.inicio > quando + 1
				pedir(ana, "pegar", 3) ok(not sa.pegos[3], "de longe não dá para pegar")
				ana.Character:PivotTo(A.CFrame.new(Config.tee(1, sa.vaga) + pos + A.Vector3.new(0, 3, 0))) Sim.passar(0.4)
				ok(sa.pegos[3], "encostou, pegou") v = d[campo]
				for _ = 1, 5 do pedir(ana, "pegar", 3) end ok(d.forca == d.forca and (campo == "dinheiro" or d[campo] == v), "cada um só vale uma vez")
				pedir(ana, "saida")
			end
			Sim.tempo = math.max(Sim.tempo, e.fim - 1002) -- pula o meio do evento
		end
		if quantos == 6 and not e then break end
		if not Eventos.agora() and Eventos.faltam() > 4 then Sim.tempo += Eventos.faltam() - 2 end -- pula a espera
	end
	ok(quantos == 6, "os seis eventos aparecem antes de repetir")
	for k = 2, 6 do assert(math.abs(inicios[k] - inicios[k - 1] - 300) < 2, "intervalo") end
	ok(true, "um evento a cada 5 minutos")
	ok(cenas >= 5, "a abertura de cada evento tem uma ceninha (" .. cenas .. ")")
	Sim.passar(3)
	ok(not ws:FindFirstChild("Festival") and Formulas.evento == nil and not Cinema.ativa and ws.CurrentCamera.CameraType.Name == "Custom", "no fim o palco sai e a câmera volta")
	-- só o dono começa na hora
	pedir(ana, "evento", "festa") ok(not Eventos.agora(), "jogador comum não começa evento")
	sa.dono = true pedir(ana, "evento", "hack") ok(not Eventos.agora(), "evento que não existe é ignorado")
	pedir(ana, "evento", "festa") Sim.passar(1) ok(Eventos.agora().info.id == "festa" and Cinema.ativa, "o dono começa um evento pelo painel")
	pedir(ana, "evento", "turbo") Sim.passar(1) ok(Eventos.agora().info.id == "turbo", "e pode trocar no meio")
	Golfe.comecar(Sim.ultimo[ana]) Sim.passar(0.2) ok(not Cinema.ativa and Golfe.fase == "mira", "começar a tacada corta a ceninha") Golfe.cancelar() Sim.passar(1)
	pedir(ana, "viajar", 1) d.liberado = #Config.biomas + 1
	for i = 1, #Config.biomas do -- palco e coisas em todos os biomas
		pedir(ana, "viajar", i) pedir(ana, "evento", Eventos.lista[i % 6 + 1].id) Sim.passar(2) Sim.tempo += 6 Sim.passar(1.5)
		assert(ws:FindFirstChild("Festival"), "palco no bioma " .. i)
	end
	ok(true, "os eventos funcionam em todos os biomas")
	Sim.tempo += 90 Sim.passar(3)
	-- circuito de treino: na 30ª levantada vem o bônus, a pose e a ceninha
	pedir(ana, "viajar", 1) Sim.passar(2) pedir(ana, "academia") Sim.passar(0.5)
	Formulas.evento = nil
	local corpo = ana.Character
	corpo:SetAttribute("TreinoN", Config.CIRCUITO - 1)
	local f, g = d.forca, Formulas.treino(d)
	pedir(ana, "treinar") Sim.passar(0.4)
	ok(d.forca == f + g * (1 + Config.BONUS_CIRCUITO), "30 levantadas dão o bônus do circuito: +" .. Formulas.curto(g * Config.BONUS_CIRCUITO))
	ok(Cinema.ativa, "o circuito tem uma ceninha de campeão")
	f = d.forca pedir(ana, "treinar") ok(d.forca == f, "durante a pose não conta levantada")
	Sim.passar(4) ok(not Cinema.ativa and ws.CurrentCamera.CameraType.Name == "Custom", "a câmera volta depois da pose")
	I.aoMudarOpcao("cenas", 1) pedir(ana, "evento", "dourada") Sim.passar(1) ok(not Cinema.ativa and Eventos.agora(), "dá para desligar as ceninhas") I.aoMudarOpcao("cenas", 2)
	-- os seis exercícios
	local T = requerer("cliente/Treino") local nomes = {}
	for rep = 1, 30 do nomes[T.qual(rep).nome] = true end
	local n = 0 for _ in nomes do n += 1 end ok(n == 6, "o treino passa por seis exercícios")
end

if PARTE == "qualidade" then
	local Q, D = requerer("cliente/Qualidade"), requerer("cliente/Detalhes")
	Sim.passar(45) -- o simulador roda sempre a 30 quadros
	ok(Q.nivel == 2 and not Q.auto, "aparelho travado em 30 quadros volta para o Médio, em vez de ficar feio à toa")
	local function medir(fps, vezes) for _ = 1, vezes do Q.medir(fps) end end
	Q.nivel = 3 Q.escolher(1) medir(30, 3) ok(Q.nivel == 3, "carregar não conta como travada")
	medir(30, 3) ok(Q.nivel == 2, "travou: a qualidade desce sozinha")
	medir(60, 60) ok(Q.nivel == 2, "não fica subindo e descendo")
	medir(60, 300) ok(Q.nivel == 4, "com folga, a qualidade sobe de novo")
	Q.escolher(2) medir(60, 60) ok(Q.nivel == 1, "a escolha do jogador é respeitada")
	-- peças desenhadas em cada qualidade, com a câmera na saída
	local m = Sim.workspace.Biomas.Bioma1
	local C, V = Sim.ambiente.CFrame, Sim.ambiente.Vector3.new
	local tee = requerer("compartilhado/Config").tee(1, sa.vaga)
	Sim.workspace.CurrentCamera.CFrame = C.new(tee + V(0, 9, 18))
	local function contar() local n, s, v = 0, 0, 0 for _, p in m:GetDescendants() do if p:IsA("BasePart") then n += 1 if p.CastShadow ~= false then s += 1 end end end return n, s end
	local peca, sombra = {}, {}
	for n = 1, 4 do Q.escolher(n + 1) D.conferir(true) peca[n], sombra[n] = contar() end
	print("  peças com a câmera na saída:", table.concat(peca, " "), "com sombra:", table.concat(sombra, " "))
	ok(peca[1] < peca[2] and peca[2] < peca[3] and peca[3] <= peca[4] and sombra[1] < 40 and sombra[2] < sombra[3], "menos qualidade, menos peças e sombras")
	ok(peca[3] < 2900 and sombra[3] < 600, "no Bonito some o que está longe demais para ver")
	Sim.workspace.CurrentCamera.CFrame = C.new(tee + V(0, 9, -240)) D.conferir(true)
	local perto = contar()
	Sim.workspace.CurrentCamera.CFrame = C.new(tee + V(0, 9, 18)) D.conferir(true)
	ok(perto ~= peca[4] and contar() >= peca[4] and contar() < peca[4] + 250, "o que some volta quando a câmera volta")
	ok(m:FindFirstChild("Marcas") ~= nil, "alvos e setas nunca somem")
	-- os giros do corpo não se acumulam quando a animação do avatar não mexe na junta
	local P = requerer("cliente/Passos")
	local j = { C1 = C.new(), Transform = C.new(), IsA = function(_, k) return k == "Motor6D" end }
	local c = { juntas = { Neck = j }, somas = {} }
	for _ = 1, 200 do P.mexer(c, "Neck", C.Angles(0.1, 0, 0)) end
	ok(math.abs(j.Transform.r[8] - math.sin(0.1)) < 1e-3, "os movimentos do corpo não se acumulam")
end
print("PARTE " .. PARTE .. ": " .. total .. " testes passaram")
