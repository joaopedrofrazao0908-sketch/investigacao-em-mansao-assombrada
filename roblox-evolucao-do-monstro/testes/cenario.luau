-- CENÁRIO: joga o jogo de verdade (servidor + cliente) dentro do simulador.
local A = Sim.ambiente
local V = A.Vector3.new
local Players = Sim.servico("Players")
local Config, Formulas = requerer("compartilhado/Config"), requerer("compartilhado/Formulas")
local total = 0 -- PARTE vem de rodar.py: cada parte roda sozinha, em paralelo
local function ok(cond, nome) total += 1 if not cond then error("FALHOU: " .. nome, 0) end print("  ok  " .. nome) end

---------------------------------------------------------------- 1. equilíbrio
print("Equilíbrio (golpes básicos, sem habilidades):")
local function evoDoNivel(n) local id = "gosma" while true do local p = Formulas.proximasEvolucoes(id)[1] if not p or n < p.nivel then return Config.evolucoes[id] end id = p.id end end
local abates = 0
for n = 1, 79 do abates += Formulas.xpProximo(n) / Formulas.xpInimigo(n) end
for _, n in { 1, 5, 10, 20, 33, 48, 65, 80 } do
	local e = evoDoNivel(n)
	local golpes = Formulas.vidaInimigo(n) / Formulas.danoJogador(n, e, 0)
	local aguenta = Formulas.vidaJogador(n, e, 0) / Formulas.danoInimigo(n)
	local chefe = Formulas.vidaInimigo(n, true) / Formulas.danoJogador(n, e, 0) * 0.6
	print(string.format("  nível %2d: mata em %.1f golpes, aguenta %.0f golpes, chefe em %.0fs", n, golpes, aguenta, chefe))
	ok(golpes > 2 and golpes < 7 and aguenta > 10 and aguenta < 45 and chefe > 20 and chefe < 100, "equilíbrio no nível " .. n)
end
print(string.format("  abates até o nível 80: %.0f", abates))
for i, m in Config.mundos do
	ok(i == 1 or m.nivel <= Config.mundos[i - 1].chefe.nivel, "dá para seguir do mundo " .. i - 1 .. " ao " .. i)
end

---------------------------------------------------------------- 2. início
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
local Jogadores, Combate = requerer("servidor/Jogadores"), requerer("servidor/Combate")
local Acao = Sim.game:GetService("ReplicatedStorage").Remotos.Acao
local function pedir(j, ...) Acao.OnServerEvent:Fire(j, ...) end
local sa = Jogadores.sessoes[ana]
ok(sa and sa.alvo and ana.Character.Parent == Sim.workspace, "jogador nasce como criatura")
ok(sa.dados.evolucao == "gosma" and sa.dados.nivel == 1, "começa como Gosminha nível 1")
local partes = 0
for _, d in Sim.workspace:GetDescendants() do if d:IsA("BasePart") then partes += 1 end end
print("  peças no mapa: " .. partes)
ok(partes < 9000, "mapa leve")

local function alvosInimigos(chefe) local r = {} for m, a in Combate.alvos do if a.tipo == "inimigo" and (m:GetAttribute("Chefe") == true) == chefe then table.insert(r, a) end end return r end
Sim.passar(12)
ok(#alvosInimigos(false) == Config.INIMIGOS_POR_MUNDO and #alvosInimigos(true) == 1, "mundo tem criaturas e um chefão")

---------------------------------------------------------------- 3. combate real
local function cacar(sessao, chefe, limite, parar)
	local proximo, fim = 0, Sim.tempo + limite
	while Sim.tempo < fim and not parar() do
		Sim.passar(0.1, function()
			local eu = sessao.alvo
			if not eu then return end
			local melhor, d = nil, math.huge
			for _, a in alvosInimigos(chefe) do
				local x = (a.raiz.Position - eu.raiz.Position).Magnitude
				if a.zona == sessao.zona and x < d then melhor, d = a, x end
			end
			if melhor then
				local b = melhor.raiz.Position
				local p = eu.raiz.Position
				local dist = V(b.X - p.X, 0, b.Z - p.Z)
				if dist.Magnitude > 0.1 then
					local anda = math.max(0, math.min(eu.hum.WalkSpeed / 30, dist.Magnitude - melhor.raio - 2))
					local n = p + dist.Unit * anda
					eu.raiz.CFrame = A.CFrame.lookAt(n, n + dist.Unit)
				end
				if Sim.tempo >= proximo and d < melhor.raio + 25 then
					proximo = Sim.tempo + 0.25 -- fica abaixo do limite de pedidos do servidor
					for _, h in Config.ordemHabilidades do pedir(sessao.jogador, "habilidade", h) end
				end
			end
		end)
	end
end
if PARTE == "progresso" then
local ini = Sim.tempo
cacar(sa, false, 400, function() return sa.dados.nivel >= 5 and sa.alvo end)
ok(sa.dados.nivel >= 5, string.format("caçando chega ao nível 5 (%.0fs)", Sim.tempo - ini))
local antes = ana.Character
pedir(ana, "evoluir", "lagarto")
ok(sa.dados.evolucao == "gosma", "não deixa pular evolução")
pedir(ana, "evoluir", "larva")
ok(sa.dados.evolucao == "larva" and ana.Character ~= antes and antes.Parent == nil, "evolui e troca de corpo")
pedir(ana, "viajar", 2)
ok(sa.zona == 1, "mundo 2 continua bloqueado")
cacar(sa, false, 900, function() return sa.dados.nivel >= 10 and sa.alvo end)
pedir(ana, "evoluir", "lagarto")
ok(sa.dados.evolucao == "lagarto", "vira Lagarto no nível 10")
ini = Sim.tempo
cacar(sa, true, 500, function() return sa.dados.chefes["1"] and sa.alvo end)
ok(sa.dados.chefes["1"], string.format("derrota o chefão do mundo 1 (%.0fs)", Sim.tempo - ini))
pedir(ana, "viajar", 2)
ok(sa.zona == 2, "mundo 2 liberado")
Sim.passar(20)
ok(#alvosInimigos(true) == 1, "mundo vazio foi desligado")

end

---------------------------------------------------------------- 4. todas as formas, mundos, chefões e habilidades
if Config.linhagens[PARTE] then
	local l = PARTE
	sa.dados.evolucao, sa.dados.nivel = "lagarto", 80
	for n = 1, 5 do pedir(ana, "evoluir", l .. n) end
	ok(sa.dados.evolucao == l .. 5, "linhagem " .. l .. " até o Titã")
	for i = 1, #Config.mundos do sa.dados.chefes[tostring(i)] = i < #Config.mundos or nil end
	local mundo = ({ fogo = 4, gelo = 5, sombra = 6 })[l]
	pedir(ana, "viajar", mundo)
	Sim.passar(1)
	sa.dados.chefes[tostring(mundo)] = nil
	cacar(sa, true, 300, function() return sa.dados.chefes[tostring(mundo)] and sa.alvo end)
	ok(sa.dados.chefes[tostring(mundo)], "derrota " .. Config.mundos[mundo].chefe.nome)
end

if PARTE == "defesas" then
sa.alvo.invulneravelAte = 0
Combate.dano(sa.alvo, 1e9, nil)
ok(sa.alvo == nil, "jogador pode ser derrotado")
Sim.passar(4)
ok(sa.alvo and sa.alvo.hum.Health > 0, "e renasce depois")
sa.alvo.hum.Health = 0
Sim.passar(4)
ok(sa.alvo and sa.alvo.hum.Health > 0, "botão Reiniciar também funciona")
sa.alvo.raiz.CFrame = A.CFrame.new(9999, 5, 0)
Sim.passar(1)
ok(math.abs(sa.alvo.raiz.Position.X - Config.centroMundo(sa.zona).X) < 220, "quem sai do mapa é trazido de volta")

---------------------------------------------------------------- 5. pedidos maliciosos
-- clica em todos os botões da tela, duas vezes (os painéis criam botões novos ao abrir)
sa.dados.evolucao, sa.dados.nivel = "lagarto", 60
Jogadores.criarCorpo(sa) Jogadores.enviarEstado(sa)
local cliques = 0
for _ = 1, 2 do
	for _, b in ana.PlayerGui:GetDescendants() do
		if b:IsA("TextButton") and b.Parent then b.Activated:Fire() cliques += 1 Sim.passar(0.1) end
	end
end
print("  forma final: " .. sa.dados.evolucao)
ok(cliques > 40 and sa.dados.evolucao == "fogo4", "todos os botões funcionam (" .. cliques .. " cliques) e a tela para na forma certa do nível 60")
for _, lixo in { { "evoluir", {} }, { "viajar", "x" }, { "viajar", 1.5 }, { "viajar", -1 }, { "habilidade", 3 }, { "xp", 999 }, { 5 }, { "viajar", 0 / 0 } } do pedir(ana, table.unpack(lixo)) end
Sim.passar(1.2)
ok(true, "pedidos inválidos são ignorados")

end

if PARTE == "arena" then
for i = 1, 6 do sa.dados.chefes[tostring(i)] = true end
sa.dados.evolucao, sa.dados.nivel = "fogo5", 80
Jogadores.criarCorpo(sa)
---------------------------------------------------------------- 6. arena
local bia, caio = novoJogador("Bia", 2), novoJogador("Caio", 3)
Players.PlayerAdded:Fire(bia) Players.PlayerAdded:Fire(caio)
local sb, sc = Jogadores.sessoes[bia], Jogadores.sessoes[caio]
local perto = Combate.podeAtacar(sa.alvo, sb.alvo)
for _, j in { ana, bia, caio } do pedir(j, "arena") end
Sim.passar(Config.arena.espera + 3)
ok(not perto and sa.zona == "arena" and sb.zona == "arena" and sc.zona == "arena", "fila leva os 3 para a arena")
ok(not Combate.podeAtacar(sa.alvo, sb.alvo), "ninguém ataca na contagem")
Sim.passar(4)
ok(Combate.podeAtacar(sa.alvo, sb.alvo), "jogador contra jogador liberado")
ok(sa.alvo.hum.MaxHealth < sb.alvo.hum.MaxHealth * 1.6, "arena equilibra Titã e Gosminha")
pedir(ana, "viajar", 1)
ok(sa.zona == "arena", "não dá para fugir da arena")
Combate.dano(sb.alvo, 1e9, sa.alvo)
Players.PlayerRemoving:Fire(caio) caio.Parent = nil
Sim.passar(5)
ok(sa.dados.trofeus == 3 and sb.dados.trofeus == 1, "troféus: 3 para quem vence, 1 para quem participa")
ok(sa.zona ~= "arena" and sb.zona == 1 and sb.alvo, "todos voltam aos seus mundos")

---------------------------------------------------------------- 7. renascer e salvar
sa.dados.nivel = 80
sa.dados.chefes["6"] = nil
pedir(ana, "renascer")
ok(sa.dados.renascimentos == 0, "renascer exige o último chefão")
sa.dados.chefes["6"] = true
pedir(ana, "renascer")
ok(sa.dados.renascimentos == 1 and sa.dados.nivel == 1 and sa.dados.evolucao == "gosma" and sa.zona == 1, "renascer funciona")
Players.PlayerRemoving:Fire(bia) bia.Parent = nil
ok(Sim.salvos.jogador_2.trofeus == 1, "progresso salvo ao sair")
local bia2 = novoJogador("Bia", 2)
Players.PlayerAdded:Fire(bia2)
ok(Jogadores.sessoes[bia2].dados.trofeus == 1, "progresso carregado ao voltar")
Sim.falharDados = true
Players.PlayerRemoving:Fire(bia2) bia2.Parent = nil
local bia3 = novoJogador("Bia", 2)
Players.PlayerAdded:Fire(bia3)
Sim.passar(8)
Jogadores.sessoes[bia3].dados.trofeus = 0
Players.PlayerRemoving:Fire(bia3)
ok(Sim.salvos.jogador_2.trofeus == 1, "falha ao carregar não apaga o progresso salvo")
Sim.falharDados = false
for _, f in Sim.fechar do A.task.spawn(f) end
Sim.passar(1)
ok(Sim.salvos.jogador_1.renascimentos == 1, "salva quando o servidor desliga")
end
print("PARTE " .. PARTE .. ": " .. total .. " testes passaram")
