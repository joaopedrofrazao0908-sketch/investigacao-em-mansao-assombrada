-- CONFIG: tacos, bolas, melhorias e biomas. É o melhor lugar para personalizar o jogo!
local Config = {}
local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

Config.VELOCIDADE = 24
Config.VAGAS = 8 -- jogadores lado a lado em cada bioma
Config.ANGULO = 18 -- a mira balança de -18 a +18 graus
Config.TEMPO_MIRA = 1.7 -- segundos para a mira ir de um lado ao outro
Config.TEMPO_FORCA = 1.7
Config.RECARGA_TREINO = 0.4 -- tempo entre uma levantada e outra
Config.BONUS_RENASCER = 1 -- +100% de dinheiro e treino por renascimento

-- poder = deixa a tacada mais longe
Config.tacos = {
	{ nome = "Graveto", preco = 0, poder = 1, estilo = "graveto", cabo = cor(120, 82, 50), cabeca = cor(105, 70, 42), brilho = cor(120, 200, 80), aura = cor(120, 230, 90) },
	{ nome = "Taco de Madeira", preco = 60, poder = 1.6, estilo = "madeira", cabo = cor(190, 135, 80), cabeca = cor(140, 80, 45), brilho = cor(255, 220, 150), aura = cor(255, 190, 90) },
	{ nome = "Taco de Ferro", preco = 680, poder = 2.5, estilo = "ferro", cabo = cor(70, 75, 85), cabeca = cor(185, 192, 205), brilho = cor(230, 240, 255), aura = cor(170, 205, 255) },
	{ nome = "Taco de Ouro", preco = 10000, poder = 4, estilo = "ferro", cabo = cor(120, 50, 45), cabeca = cor(255, 200, 50), brilho = cor(255, 235, 120), aura = cor(255, 215, 60) },
	{ nome = "Taco de Cristal", preco = 105000, poder = 6.5, estilo = "cristal", cabo = cor(235, 240, 255), cabeca = cor(110, 220, 255), brilho = cor(190, 250, 255), aura = cor(110, 235, 255) },
	{ nome = "Martelo de Lava", preco = 880000, poder = 10, estilo = "martelo", cabo = cor(55, 40, 45), cabeca = cor(75, 45, 45), brilho = cor(255, 110, 25), aura = cor(255, 110, 25) },
	{ nome = "Taco do Trovão", preco = 7.2e6, poder = 16, estilo = "raio", cabo = cor(50, 55, 110), cabeca = cor(255, 225, 60), brilho = cor(255, 250, 140), aura = cor(255, 240, 90) },
	{ nome = "Taco Neon", preco = 5.5e7, poder = 25, estilo = "neon", cabo = cor(30, 28, 50), cabeca = cor(255, 60, 200), brilho = cor(70, 255, 240), aura = cor(255, 60, 200) },
	{ nome = "Taco Galáctico", preco = 4.2e8, poder = 40, estilo = "galaxia", cabo = cor(60, 35, 130), cabeca = cor(120, 70, 230), brilho = cor(255, 130, 240), aura = cor(190, 100, 255) },
	{ nome = "Taco do Dragão", preco = 3.2e9, poder = 65, estilo = "dragao", cabo = cor(150, 25, 35), cabeca = cor(225, 50, 40), brilho = cor(255, 190, 50), aura = cor(255, 80, 35) },
	{ nome = "Taco de Obsidiana", preco = 1.2e10, poder = 105, estilo = "obsidiana", cabo = cor(28, 20, 42), cabeca = cor(24, 16, 38), brilho = cor(170, 60, 255), aura = cor(150, 50, 255) },
	{ nome = "Taco do Inferno", preco = 4e10, poder = 170, estilo = "inferno", cabo = cor(45, 12, 20), cabeca = cor(60, 14, 24), brilho = cor(255, 60, 15), aura = cor(255, 35, 15) },
	{ nome = "Taco Cósmico", preco = 1.4e11, poder = 280, estilo = "cosmico", cabo = cor(22, 16, 62), cabeca = cor(16, 10, 46), brilho = cor(90, 200, 255), aura = cor(110, 90, 255) },
	{ nome = "Taco Celestial", preco = 5e11, poder = 450, estilo = "celestial", cabo = cor(250, 245, 255), cabeca = cor(255, 255, 255), brilho = cor(255, 215, 90), aura = cor(255, 235, 150) },
	{ nome = "Taco Arco-Íris Supremo", preco = 2e12, poder = 730, estilo = "arcoiris", cabo = cor(255, 255, 255), cabeca = cor(255, 255, 255), brilho = cor(255, 90, 210), aura = cor(255, 255, 255) },
}

-- treino = força ganha em cada levantada; aura = cor da energia em volta
Config.halteres = {
	{ nome = "Halter de Madeira", preco = 0, treino = 1, estilo = "bloco", cor = cor(190, 125, 65), brilho = cor(130, 78, 40), aura = cor(120, 230, 90) },
	{ nome = "Halter de Pedra", preco = 45, treino = 2, estilo = "bloco", cor = cor(160, 165, 180), brilho = cor(110, 115, 135), aura = cor(190, 200, 235) },
	{ nome = "Halter de Ferro", preco = 480, treino = 4, estilo = "disco", cor = cor(60, 65, 85), brilho = cor(220, 40, 60), aura = cor(255, 60, 80) },
	{ nome = "Halter de Ouro", preco = 7000, treino = 8, estilo = "disco", cor = cor(255, 200, 45), brilho = cor(255, 240, 130), aura = cor(255, 215, 60) },
	{ nome = "Halter de Gelo", preco = 75000, treino = 16, estilo = "cristal", cor = cor(90, 205, 255), brilho = cor(215, 250, 255), aura = cor(110, 225, 255) },
	{ nome = "Halter de Lava", preco = 620000, treino = 32, estilo = "bloco", cor = cor(70, 38, 50), brilho = cor(255, 110, 25), aura = cor(255, 110, 25) },
	{ nome = "Halter do Trovão", preco = 5e6, treino = 65, estilo = "cristal", cor = cor(255, 220, 50), brilho = cor(80, 110, 255), aura = cor(120, 150, 255) },
	{ nome = "Halter Neon", preco = 3.8e7, treino = 130, estilo = "disco", cor = cor(35, 28, 70), brilho = cor(70, 255, 240), aura = cor(70, 255, 240) },
	{ nome = "Halter Galáctico", preco = 2.9e8, treino = 260, estilo = "planeta", cor = cor(125, 70, 240), brilho = cor(255, 130, 240), aura = cor(255, 120, 240) },
	{ nome = "Halter do Dragão", preco = 2.2e9, treino = 520, estilo = "dragao", cor = cor(230, 45, 45), brilho = cor(255, 195, 50), aura = cor(255, 70, 40) },
	{ nome = "Halter Venenoso", preco = 8e9, treino = 1100, estilo = "veneno", cor = cor(75, 40, 120), brilho = cor(120, 255, 50), aura = cor(120, 255, 50) },
	{ nome = "Halter do Inferno", preco = 2.5e10, treino = 2300, estilo = "inferno", cor = cor(50, 12, 22), brilho = cor(255, 60, 15), aura = cor(255, 35, 15) },
	{ nome = "Halter do Espaço", preco = 8e10, treino = 5000, estilo = "espaco", cor = cor(14, 8, 38), brilho = cor(150, 80, 255), aura = cor(140, 70, 255) },
	{ nome = "Halter do Sol", preco = 2.5e11, treino = 11000, estilo = "sol", cor = cor(255, 200, 40), brilho = cor(255, 120, 15), aura = cor(255, 180, 30) },
	{ nome = "Halter Arco-Íris", preco = 8e11, treino = 25000, estilo = "arcoiris", cor = cor(255, 255, 255), brilho = cor(255, 90, 210), aura = cor(255, 255, 255) },
}

-- dinheiro = multiplica o prêmio dos buracos; renda = dinheiro por segundo, sem fazer nada
Config.bolas = {
	{ nome = "Bola Comum", preco = 0, poder = 1, dinheiro = 1, renda = 1, raio = 0.55, estilo = "golfe", cor = cor(250, 250, 250), detalhe = cor(205, 210, 220), aura = cor(200, 225, 255) },
	{ nome = "Bola Laranja", preco = 80, poder = 1.2, dinheiro = 1.5, renda = 3, raio = 0.7, estilo = "golfe", cor = cor(255, 150, 40), detalhe = cor(225, 105, 20), aura = cor(255, 150, 40) },
	{ nome = "Bola Melancia", preco = 1020, poder = 1.5, dinheiro = 2.2, renda = 12, raio = 0.9, estilo = "listras", cor = cor(75, 185, 75), detalhe = cor(30, 105, 50), aura = cor(90, 255, 100) },
	{ nome = "Bola de Ouro", preco = 16000, poder = 1.9, dinheiro = 3.3, renda = 50, raio = 1.1, estilo = "ouro", cor = cor(255, 205, 55), detalhe = cor(220, 150, 20), aura = cor(255, 215, 60) },
	{ nome = "Bola de Gelo", preco = 168000, poder = 2.4, dinheiro = 5, renda = 220, raio = 1.3, estilo = "espinhos", cor = cor(140, 220, 255), detalhe = cor(230, 250, 255), aura = cor(120, 225, 255) },
	{ nome = "Bola de Fogo", preco = 1.4e6, poder = 3, dinheiro = 7.5, renda = 1000, raio = 1.5, estilo = "fogo", cor = cor(255, 90, 25), detalhe = cor(255, 210, 60), aura = cor(255, 100, 25) },
	{ nome = "Bola Arco-Íris", preco = 1.1e7, poder = 3.8, dinheiro = 11, renda = 4500, raio = 1.75, estilo = "arcoiris", cor = cor(255, 255, 255), detalhe = cor(255, 90, 170), aura = cor(255, 255, 255) },
	{ nome = "Bola Planeta", preco = 8.8e7, poder = 4.8, dinheiro = 16, renda = 20000, raio = 2, estilo = "planeta", cor = cor(230, 170, 105), detalhe = cor(255, 225, 160), aura = cor(255, 200, 120) },
	{ nome = "Bola Buraco Negro", preco = 6.6e8, poder = 6, dinheiro = 24, renda = 90000, raio = 2.3, estilo = "planeta", cor = cor(18, 12, 35), detalhe = cor(255, 120, 60), aura = cor(255, 110, 50) },
	{ nome = "Bola Sol", preco = 4.8e9, poder = 8, dinheiro = 36, renda = 400000, raio = 2.7, estilo = "sol", cor = cor(255, 215, 60), detalhe = cor(255, 130, 20), aura = cor(255, 190, 40) },
	{ nome = "Bola de Obsidiana", preco = 1.8e10, poder = 10.5, dinheiro = 54, renda = 1.5e6, raio = 2.2, estilo = "obsidiana", cor = cor(26, 18, 42), detalhe = cor(170, 60, 255), aura = cor(150, 50, 255) },
	{ nome = "Bola do Inferno", preco = 6e10, poder = 14, dinheiro = 80, renda = 6e6, raio = 2.3, estilo = "inferno", cor = cor(65, 14, 24), detalhe = cor(255, 60, 15), aura = cor(255, 35, 15) },
	{ nome = "Bola Cósmica", preco = 2e11, poder = 18, dinheiro = 120, renda = 2.4e7, raio = 2.4, estilo = "cosmico", cor = cor(20, 12, 58), detalhe = cor(90, 200, 255), aura = cor(110, 90, 255) },
	{ nome = "Bola Celestial", preco = 7e11, poder = 24, dinheiro = 180, renda = 9e7, raio = 2.4, estilo = "celestial", cor = cor(255, 252, 245), detalhe = cor(255, 210, 80), aura = cor(255, 235, 150) },
	{ nome = "Diamante Arco-Íris", preco = 3e12, poder = 32, dinheiro = 270, renda = 3.5e8, raio = 2.4, estilo = "diamante", cor = cor(235, 250, 255), detalhe = cor(255, 90, 210), aura = cor(255, 255, 255) },
}

-- melhorias com vários níveis
Config.ordemMelhorias = { "treino", "alvo", "dinheiro" }
Config.melhorias = {
	treino = { nome = "Músculos", texto = "+20% de força por treino", preco = 40, cresce = 1.9, maximo = 25, valor = 0.2 },
	alvo = { nome = "Mira", texto = "+5% no tamanho do alvo dos buracos", preco = 100, cresce = 2.6, maximo = 12, valor = 0.05 },
	dinheiro = { nome = "Sorte Grande", texto = "+15% de dinheiro nos buracos", preco = 60, cresce = 2, maximo = 25, valor = 0.15 },
}

-- Cada bioma tem 3 buracos: perto, médio e DOURADO (longe). O dourado libera o próximo bioma.
local function bioma(nome: string, longe: number, premio: number, enfeite: string, chao: Color3, chao2: Color3, material: Enum.Material, enfeiteCor: Color3, ceu: Color3, hora: number, neblina: number, angulos: { number })
	local buracos = {}
	for k, fracao in { 0.46, 0.72, 1 } do
		local a = math.rad(angulos[k])
		buracos[k] = { pos = Vector3.new(math.sin(a), 0, -math.cos(a)) * longe * fracao, raio = longe * fracao * 0.088, premio = ({ 1, 2.5, 6 })[k], dourado = k == 3 }
	end
	-- lagos nas laterais do campo
	local lagos = {}
	for k, l in { { 1, 0.3 }, { -1, 0.5 }, { 1, 0.78 }, { -1, 0.95 } } do
		lagos[k] = { pos = Vector3.new(l[1] * (longe * 0.21 + 24), 0, -longe * l[2]), raio = 9 + longe * (0.03 + k % 2 * 0.012) }
	end
	return { lagos = lagos, nome = nome, longe = longe, premio = premio, enfeite = enfeite, chao = chao, chao2 = chao2, material = material, enfeiteCor = enfeiteCor, ceu = ceu, hora = hora, neblina = neblina, buracos = buracos }
end
local M = Enum.Material
-- cor do mar (ou da lava, do chocolate...) em volta de cada bioma
Config.mares = { cor(50, 175, 255), cor(35, 150, 170), cor(30, 205, 235), cor(45, 190, 200), cor(120, 200, 255), cor(130, 70, 45), cor(255, 95, 20), cor(70, 90, 240) }
Config.biomas = {
	bioma("Campo Verde", 130, 10, "cogumelo", cor(85, 215, 60), cor(60, 195, 50), M.SmoothPlastic, cor(240, 65, 75), cor(150, 215, 255), 11, 0.24, { -2, 4, -3 }),
	bioma("Floresta Gigante", 190, 45, "arvore", cor(40, 175, 85), cor(28, 152, 72), M.SmoothPlastic, cor(25, 140, 65), cor(150, 200, 190), 14, 0.32, { 3, -5, 4 }),
	bioma("Praia Tropical", 260, 200, "palmeira", cor(255, 225, 120), cor(255, 208, 90), M.SmoothPlastic, cor(70, 190, 90), cor(130, 225, 255), 12, 0.22, { -5, 3, -7 }),
	bioma("Deserto Dourado", 340, 900, "cacto", cor(255, 175, 65), cor(245, 152, 45), M.SmoothPlastic, cor(80, 180, 80), cor(255, 215, 160), 15.5, 0.28, { 5, -7, 2 }),
	bioma("Montanha de Neve", 430, 4200, "cristal", cor(232, 243, 252), cor(208, 228, 246), M.SmoothPlastic, cor(130, 210, 255), cor(205, 232, 252), 10, 0.36, { -7, 6, -3 }),
	bioma("Reino dos Doces", 530, 20000, "doce", cor(255, 150, 215), cor(255, 120, 200), M.SmoothPlastic, cor(255, 80, 150), cor(255, 215, 240), 13, 0.28, { 6, -4, 7 }),
	bioma("Vulcão Furioso", 650, 100000, "lava", cor(115, 50, 58), cor(92, 38, 48), M.SmoothPlastic, cor(255, 100, 25), cor(165, 75, 50), 17.8, 0.38, { -4, 7, -5 }),
	bioma("Espaço Sideral", 800, 550000, "obelisco", cor(105, 65, 200), cor(85, 48, 175), M.SmoothPlastic, cor(190, 90, 255), cor(50, 30, 95), 0, 0.28, { 4, -7, 1 }),
}

function Config.centro(i: number): Vector3
	return Vector3.new((i - 1) * 900, 0, 0)
end
-- só dá para levantar halteres dentro da academia
function Config.naAcademia(i: number, pos: Vector3, folga: number): boolean
	local p = pos - Config.centro(i) - Config.ACADEMIA
	return math.abs(p.X) <= Config.ACADEMIA_TAM.X / 2 + folga and math.abs(p.Z) <= Config.ACADEMIA_TAM.Z / 2 + folga
end
function Config.larguraBioma(i: number): number
	return Config.biomas[i].longe * 0.66 + 90
end
-- academia ao lado da saída, em todos os biomas
Config.ACADEMIA = Vector3.new(-60, 0, 12)
Config.ACADEMIA_TAM = Vector3.new(36, 0, 26)
-- onde fica a bola de cada vaga
function Config.tee(i: number, vaga: number): Vector3
	return Config.centro(i) + Vector3.new((vaga - (Config.VAGAS + 1) / 2) * 7, 0, 0)
end

return Config
