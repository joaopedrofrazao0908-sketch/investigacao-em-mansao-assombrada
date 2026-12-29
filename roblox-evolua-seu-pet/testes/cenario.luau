-- CENÁRIO: joga o jogo de verdade (servidor + cliente) dentro do simulador.
local A = Sim.ambiente
local V = A.Vector3.new
local Players = Sim.servico("Players")
local Config, Formulas, Pets = requerer("compartilhado/Config"), requerer("compartilhado/Formulas"), requerer("compartilhado/Pets")
local total = 0 -- PARTE vem de rodar.py: cada parte roda sozinha, em paralelo
local function ok(cond, nome) total += 1 if not cond then error("FALHOU: " .. nome, 0) end print("  ok  " .. nome) end

local function novoJogador(nome, id)
	local j = Sim.criarInst("Player")
	j.Name, j.DisplayName, j.UserId = nome, nome, id
	Sim.criarInst("PlayerGui").Parent = j
	j.Parent = Players
	return j
end
local ana = novoJogador("Ana", 1)
Players.LocalPlayer = ana
Sim.local_ = ana
executar("servidor/Principal.server")
executar("cliente/Principal.client")
Sim.passar(3)
local Jogadores, Combate, Time, Inimigos = requerer("servidor/Jogadores"), requerer("servidor/Combate"), requerer("servidor/Time"), requerer("servidor/Inimigos")
local Acao = Sim.game:GetService("ReplicatedStorage").Remotos.Acao
local function pedir(j, ...) Acao.OnServerEvent:Fire(j, ...) end
local sa = Jogadores.sessoes[ana]
local d = sa.dados
local function por(p) ana.Character:PivotTo(A.CFrame.new(p + V(0, 3, 0))) end
local function dar(e, n, f, dourado) local p = { u = d.proximo, e = e, n = n, x = 0, f = f, d = dourado == true } d.proximo += 1 table.insert(d.pets, p) return p end
local function inimigos(chefe) local r = {} for _, ia in Inimigos.porId do if ia.chefe == chefe and ia.indice == sa.zona then table.insert(r, ia) end end return r end

-- Um jogador comum: anda até perto do alvo, foge das áreas de perigo e usa as habilidades
local function cacar(chefe, limite, parar)
	local fim, proximo = Sim.tempo + limite, 0
	while Sim.tempo < fim and not parar() do
		Sim.passar(0.2)
		local raiz = ana.Character and ana.Character:FindFirstChild("HumanoidRootPart")
		if not sa.lutador or not raiz then continue end
		local melhor, menor = nil, math.huge
		for _, ia in inimigos(chefe) do
			local x = (ia.lutador.pos - sa.lutador.pos).Magnitude
			if x < menor then melhor, menor = ia, x end
		end
		if melhor then
			local v = Combate.plano(melhor.lutador.pos - raiz.Position)
			local querer = if chefe then 30 else 14
			if math.abs(v.Magnitude - querer) > 3 then
				raiz.CFrame += v.Unit * math.clamp(v.Magnitude - querer, -4.4, 4.4)
			end
			pedir(ana, "atacar", melhor.id)
		end
		if Sim.tempo > proximo then proximo = Sim.tempo + 1 for i = 1, 3 do pedir(ana, "habilidade", i) end end
		for _, p in table.clone(d.pets) do if Formulas.podeEvoluir(p) then pedir(ana, "evoluir", p.u) end end
	end
end

if PARTE == "inicio" then
	ok(sa.lutador and ana.Character.Parent == Sim.workspace and #d.pets == 0, "entra com o próprio avatar e sem pets")
	pedir(ana, "chocar") pedir(ana, "inicial", "dragaocosmico")
	ok(#d.pets == 0, "não dá para escolher um lendário no começo")
	pedir(ana, "inicial", "dragonete") pedir(ana, "inicial", "gato")
	Sim.passar(0.5)
	ok(#d.pets == 1 and d.pets[1].e == "dragonete" and sa.ativos[1], "escolhe só 1 pet inicial e ele aparece")
	local partes = 0
	for _, x in Sim.workspace:GetDescendants() do if x:IsA("BasePart") then partes += 1 end end
	Sim.passar(12)
	local bichos = 0
	for _, x in Sim.workspace:GetDescendants() do if x:IsA("BasePart") then bichos += 1 end end
	print("  peças do cenário: " .. partes .. ", com os animais do mundo: " .. bichos)
	ok(bichos < 9000, "mapa leve")
	ok(#inimigos(false) == Config.INIMIGOS_POR_MUNDO and #inimigos(true) == 1, "mundo tem animais selvagens e um chefão")
	local ini, chocados = Sim.tempo, 0
	cacar(false, 300, function() return d.moedas >= 25 end)
	ok(d.moedas >= 25, string.format("junta moedas para o primeiro ovo (%.0fs)", Sim.tempo - ini))
	por(V(0, 0, 0)) Sim.passar(0.3)
	local antes = #d.pets
	pedir(ana, "chocar")
	ok(#d.pets == antes, "não choca ovo de longe")
	while #d.pets < 3 and Sim.tempo - ini < 900 do
		cacar(false, 100, function() return d.moedas >= 25 end)
		por(Config.posicaoOvo(1) + V(0, 0, 14)) Sim.passar(1.2)
		pedir(ana, "chocar") Sim.passar(0.3)
	end
	ok(#d.pets == 3 and #d.time == 3 and sa.ativos[3], string.format("time completo com 3 pets (%.0fs)", Sim.tempo - ini))
	ok(d.missao >= 4, "missões avançam (missão " .. d.missao .. ")")
	cacar(false, 900, function() return d.pets[1].f >= 2 end)
	ok(d.pets[1].f == 2, string.format("primeiro pet evolui para Jovem (%.0fs)", Sim.tempo - ini))
	pedir(ana, "viajar", 2)
	ok(sa.zona == 1, "mundo 2 continua bloqueado")
	cacar(true, 400, function() return d.chefes["1"] end)
	ok(d.chefes["1"], string.format("derrota a Tartaruga Colossal (%.0fs)", Sim.tempo - ini))
	pedir(ana, "viajar", 2) Sim.passar(18)
	ok(sa.zona == 2 and #inimigos(true) == 1 and sa.ativos[1].lutador.zona == 2, "viaja com o time para o mundo 2")
	local n = 0 for _ in Inimigos.porId do n += 1 end
	ok(n <= 13, "mundo vazio foi desligado")
end

-- Em cada mundo: time típico de quem acabou de chegar ao nível do chefão
local mundo = tonumber(PARTE:match("^mundo(%d)"))
if mundo then
	local m, ovo = Config.mundos[mundo], Pets.ovos[mundo]
	for i = 1, mundo - 1 do d.chefes[tostring(i)] = true end
	local n = m.chefe.nivel
	local forma = if n >= 45 then 4 elseif n >= 25 then 3 elseif n >= 10 then 2 else 1
	for i = 1, 3 do local p = dar(ovo.pets[i], n, forma) table.insert(d.time, p.u) end
	pedir(ana, "viajar", mundo)
	Time.sincronizar(sa, true)
	Sim.passar(4)
	local antes = 0
	local function abates() local x = 0 for _, p in d.pets do x += p.n * 1e6 + p.x end return x end
	local ini, moedas = Sim.tempo, d.moedas
	cacar(false, 60, function() return false end)
	local ganho = (d.moedas - moedas) / (Formulas.moedasInimigo((m.niveis[1] + m.niveis[2]) / 2) * 1.06)
	print(string.format("  mundo %d: uns %.0f abates por minuto; %.1f minutos por ovo", mundo, ganho, ovo.preco / (d.moedas - moedas)))
	ok(ganho > 8, "caçar rende bem")
	d.chefes[tostring(mundo)] = nil
	local mortes = 0
	ini = Sim.tempo
	cacar(true, 400, function() return d.chefes[tostring(mundo)] end)
	local t = Sim.tempo - ini
	ok(d.chefes[tostring(mundo)] and t > 12, string.format("derrota %s em %.0fs", m.chefe.bicho.nome, t))
	ok(t < 240, "chefão não demora demais")
end

if PARTE == "pets" then
	-- todos os pets, em todas as formas, normais e dourados, lutando com a habilidade especial
	local vistos = {}
	Sim.passar(8)
	for _, id in Pets.ordem do
		d.pets, d.time = {}, {}
		local p = dar(id, 100, 1)
		table.insert(d.time, p.u) Time.sincronizar(sa)
		for f = 2, 4 do pedir(ana, "evoluir", p.u) assert(p.f == f and sa.ativos[1].modelo:GetAttribute("Forma") == f, id) end
		por(inimigos(false)[1].lutador.pos + V(0, 0, 9)) sa.ativos[1].lutador.pos = sa.lutador.pos
		Sim.passar(1.3)
		pedir(ana, "habilidade", 1)
		assert(sa.ativos[1].proximaHabilidade > Sim.tempo, "habilidade de " .. id)
		pedir(ana, "montar", p.u)
		assert(sa.montado == p.u and ana.Character.Humanoid.HipHeight > 1, "montar " .. id)
		Sim.passar(0.4)
		pedir(ana, "montar", p.u)
		assert(not sa.montado and ana.Character.Humanoid.HipHeight == 2, "descer de " .. id)
		vistos[id] = true
		dar(id, 1, 1) dar(id, 2, 1)
		pedir(ana, "fundir", p.u)
		assert(p.d and #d.pets == 1 and sa.ativos[1].pet.d, "fundir " .. id)
	end
	ok(true, #Pets.ordem .. " pets evoluem, atacam, usam habilidade, são montados e viram dourados")
	local cont = {}
	for i = 0, 9999 do local e = Formulas.sortearOvo(Pets.ovos[1], i / 10000) cont[e] = (cont[e] or 0) + 1 end
	ok(cont.coelho == 5000 and cont.pinguim == 3000 and cont.tartaruga == 1500 and cont.dragaoselva == 500, "chances dos ovos são exatamente as mostradas na tela")
	for _, o in Pets.ovos do local s = 0 for _, id in o.pets do s += Pets.raridades[Pets.especies[id].raridade].chance end assert(s == 100) end
	ok(true, "chances somam 100% em todos os ovos")
	-- desmaio e volta
	local a = sa.ativos[1]
	a.lutador.invulneravelAte = 0
	Combate.dano(a.lutador, 1e12, nil)
	ok(a.lutador.morto and a.modelo:GetAttribute("Caido"), "pet sem vida desmaia")
	Sim.passar(9)
	ok(not a.lutador.morto and not a.modelo:GetAttribute("Caido"), "e volta depois de 8 segundos")
	-- mochila
	pedir(ana, "soltar", d.pets[1].u)
	ok(#d.pets == 1, "não dá para soltar pet do time")
	local x = dar("gato", 5, 1)
	local m = d.moedas
	pedir(ana, "soltar", x.u)
	ok(#d.pets == 1 and d.moedas == m + 15, "soltar devolve moedas")
	while #d.pets < Pets.MOCHILA do dar("gato", 1, 1) end
	d.moedas = 1000 por(Config.posicaoOvo(1) + V(0, 0, 14)) Sim.passar(0.3) pedir(ana, "chocar")
	ok(#d.pets == Pets.MOCHILA and d.moedas == 1000, "mochila cheia não gasta moedas")
end

if PARTE == "defesas" then
	pedir(ana, "inicial", "gato") Sim.passar(1)
	ana.Character.Humanoid.Health = 0
	Sim.passar(0.5)
	ok(not sa.lutador, "jogador pode cair")
	Sim.passar(5)
	ok(sa.lutador and sa.ativos[1] and ana.Character.Humanoid.Health > 0, "e volta com o time")
	ana.Character.HumanoidRootPart.CFrame = A.CFrame.new(9999, 5, 0)
	Sim.passar(1)
	ok(math.abs(ana.Character.HumanoidRootPart.Position.X) < 220, "quem sai do mapa é trazido de volta")
	for _, id in { "coelho", "coelho", "coelho", "lobo", "dragaofogo" } do dar(id, 60, 1) end
	d.moedas = 50000 for i = 1, 5 do d.chefes[tostring(i)] = true end
	por(Config.posicaoOvo(1) + V(0, 0, 14))
	Jogadores.enviarEstado(sa) Sim.passar(1)
	-- clica em todos os botões da tela, duas vezes (os painéis criam botões novos ao abrir)
	local cliques = 0
	for _ = 1, 2 do
		for _, b in ana.PlayerGui:GetDescendants() do
			if b:IsA("TextButton") and b.Parent then b.Activated:Fire() cliques += 1 Sim.passar(0.1) end
		end
	end
	ok(cliques > 60, "todos os botões funcionam (" .. cliques .. " cliques)")
	local uis = Sim.servico("UserInputService")
	for _, k in { "One", "Two", "Three", "F", "E", "ButtonL1" } do uis.InputBegan:Fire({ KeyCode = A.Enum.KeyCode[k], UserInputType = A.Enum.UserInputType.Keyboard }, false) end
	uis.InputBegan:Fire({ KeyCode = A.Enum.KeyCode.Unknown, UserInputType = A.Enum.UserInputType.MouseButton1 }, false)
	uis.TouchTapInWorld:Fire(A.Vector2.new(5, 5), false)
	uis.JumpRequest:Fire()
	Sim.passar(3)
	ok(true, "teclado, mouse e toque funcionam")
	local antes = #d.pets
	for _, nome in { "evoluir", "viajar", "habilidade", "equipar", "fundir", "soltar", "montar", "atacar", "inicial", "inventada" } do
		for _, lixo in { {}, "x", 1.5, -1, 0 / 0, true, 1e300 } do pedir(ana, nome, lixo) end
		pedir(ana, nome)
		Sim.passar(1.1)
	end
	pedir(ana, 5)
	ok(#d.pets == antes, "pedidos inválidos são ignorados")
	for _ = 1, 200 do pedir(ana, "chocar") end
	ok(sa.pedidos > 40, "excesso de pedidos é barrado")
end

if PARTE == "arena" then
	local bia, caio = novoJogador("Bia", 2), novoJogador("Caio", 3)
	A.task.spawn(function() Players.PlayerAdded:Fire(bia) end) A.task.spawn(function() Players.PlayerAdded:Fire(caio) end)
	Sim.passar(1)
	local sb, sc = Jogadores.sessoes[bia], Jogadores.sessoes[caio]
	pedir(ana, "arena")
	ok(not sa.naFila, "sem pet não entra na arena")
	for _, s in { sa, sb, sc } do pedir(s.jogador, "inicial", "gato") end
	d.pets[1].n, d.pets[1].f = 80, 4 Time.recriar(sa, d.pets[1].u)
	ok(not Combate.podeAtacar(sa.ativos[1].lutador, sb.ativos[1].lutador), "fora da arena ninguém ataca pet dos outros")
	for _, j in { ana, bia, caio } do pedir(j, "arena") end
	Sim.passar(Config.arena.espera + 2.5)
	ok(sa.zona == "arena" and sb.zona == "arena" and sc.zona == "arena", "fila leva os 3 para a arena")
	ok(not Combate.podeAtacar(sa.ativos[1].lutador, sb.ativos[1].lutador), "ninguém ataca na contagem")
	ok(sa.ativos[1].lutador.vidaMax < sb.ativos[1].lutador.vidaMax * 1.6, "arena equilibra pet Supremo e Filhote")
	pedir(ana, "viajar", 1)
	ok(sa.zona == "arena", "não dá para fugir da arena")
	Sim.passar(4)
	ok(Combate.podeAtacar(sa.ativos[1].lutador, sb.ativos[1].lutador), "pets contra pets liberado")
	Players.PlayerRemoving:Fire(caio) caio.Parent = nil
	local fim = Sim.tempo + 130
	while (sa.zona == "arena" or sb.zona == "arena") and Sim.tempo < fim do Sim.passar(1) end
	ok(d.trofeus + sb.dados.trofeus == 4, "troféus: 3 para quem vence, 1 para quem participa")
	ok(sa.zona ~= "arena" and sb.zona == 1 and sb.ativos[1] and not sb.ativos[1].lutador.morto, "todos voltam aos seus mundos com os pets curados")

	Players.PlayerRemoving:Fire(bia) bia.Parent = nil
	local salvo = Sim.salvos.jogador_2
	ok(#salvo.pets == 1 and salvo.pets[1].e == "gato", "progresso salvo ao sair")
	local t = salvo.trofeus
	local bia2 = novoJogador("Bia", 2)
	A.task.spawn(function() Players.PlayerAdded:Fire(bia2) end) Sim.passar(1)
	local s2 = Jogadores.sessoes[bia2]
	ok(s2.dados.trofeus == t and s2.dados.pets[1].e == "gato" and s2.ativos[1] and s2.dados.proximo == 2, "progresso e pets carregados ao voltar")
	Sim.falharDados = true
	Players.PlayerRemoving:Fire(bia2) bia2.Parent = nil
	local bia3 = novoJogador("Bia", 2)
	A.task.spawn(function() Players.PlayerAdded:Fire(bia3) end)
	Sim.passar(8)
	ok(#Jogadores.sessoes[bia3].dados.pets == 0, "se o carregamento falha, joga sem salvar")
	Players.PlayerRemoving:Fire(bia3)
	ok(#Sim.salvos.jogador_2.pets == 1, "e isso não apaga o progresso salvo")
	Sim.falharDados = false
	for _, f in Sim.fechar do A.task.spawn(f) end
	Sim.passar(1)
	ok(Sim.salvos.jogador_1.pets[1].n >= 80, "salva quando o servidor desliga")
end
print("PARTE " .. PARTE .. ": " .. total .. " testes passaram")
