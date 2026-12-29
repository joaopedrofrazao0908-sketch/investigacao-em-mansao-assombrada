-- CONFIG: tacos, bolas, melhorias e biomas. É o melhor lugar para personalizar o jogo!
local Loja = require(script.Parent.Loja)
local Config = {}
local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

Config.VELOCIDADE = 24
Config.VAGAS = 6 -- pistas lado a lado em cada bioma, uma para cada jogador
Config.LARGURA_PISTA = 76
Config.ANGULO = 10 -- a mira balança de -10 a +10 graus
Config.TEMPO_MIRA = 2 -- segundos para a mira ir de um lado ao outro
Config.TEMPO_FORCA = 2.1
Config.FREIO = 0.45 -- a mira e a barra ficam lentas quando passam por um buraco (1 = sem ajuda)
Config.RECARGA_TREINO = 1 -- tempo de uma levantada completa
Config.TREINO_POR_LEVANTADA = 2.5 -- a levantada é mais longa que a antiga (0.4 s) e vale mais
Config.SERIE, Config.CIRCUITO = 5, 30 -- levantadas por exercício e no circuito inteiro
Config.BONUS_CIRCUITO = 10 -- fechar o circuito vale 10 levantadas de uma vez
Config.PRESENTE_TUTORIAL = 100 -- dinheiro para a primeira evolução
Config.BONUS_RENASCER = 1 -- +100% de dinheiro e treino por renascimento

Config.VERSAO = "versão 6" -- aparece no canto da tela: aumente a cada arquivo novo
-- giro do taco na mão: para a frente e para cima. Apontado para baixo, a cabeça dele entra no chão
Config.PUNHO = math.rad(135)
Config.RAIO_BOLA = 0.42 -- pequena, na proporção de uma bola de golfe de verdade perto do taco

-- poder = deixa a tacada mais longe
Config.tacos = {
	{ nome = "Taco Simples", preco = 0, poder = 1, cabo = cor(120, 82, 50), cabeca = cor(105, 70, 42), brilho = cor(120, 200, 80), aura = cor(120, 230, 90) },
	{ nome = "Taco de Madeira", preco = 60, poder = 1.6, cabo = cor(190, 135, 80), cabeca = cor(140, 80, 45), brilho = cor(255, 220, 150), aura = cor(255, 190, 90) },
	{ nome = "Taco de Ferro", preco = 680, poder = 2.5, cabo = cor(70, 75, 85), cabeca = cor(185, 192, 205), brilho = cor(230, 240, 255), aura = cor(170, 205, 255) },
	{ nome = "Taco de Ouro", preco = 10000, poder = 4, cabo = cor(120, 50, 45), cabeca = cor(255, 200, 50), brilho = cor(255, 235, 120), aura = cor(255, 215, 60) },
	{ nome = "Taco de Cristal", preco = 105000, poder = 6.5, cabo = cor(235, 240, 255), cabeca = cor(110, 220, 255), brilho = cor(190, 250, 255), aura = cor(110, 235, 255) },
	{ nome = "Martelo de Lava", preco = 880000, poder = 10, cabo = cor(55, 40, 45), cabeca = cor(150, 70, 60), brilho = cor(255, 110, 25), aura = cor(255, 110, 25) },
	{ nome = "Taco do Trovão", preco = 7.2e6, poder = 16, cabo = cor(50, 55, 110), cabeca = cor(255, 225, 60), brilho = cor(255, 250, 140), aura = cor(255, 240, 90) },
	{ nome = "Taco Neon", preco = 5.5e7, poder = 25, cabo = cor(30, 28, 50), cabeca = cor(255, 60, 200), brilho = cor(70, 255, 240), aura = cor(255, 60, 200) },
	{ nome = "Taco Galáctico", preco = 4.2e8, poder = 40, cabo = cor(60, 35, 130), cabeca = cor(120, 70, 230), brilho = cor(255, 130, 240), aura = cor(190, 100, 255) },
	{ nome = "Taco do Dragão", preco = 3.2e9, poder = 65, cabo = cor(150, 25, 35), cabeca = cor(225, 50, 40), brilho = cor(255, 190, 50), aura = cor(255, 80, 35) },
	{ nome = "Taco de Obsidiana", preco = 1.2e10, poder = 105, cabo = cor(95, 65, 160), cabeca = cor(95, 55, 175), brilho = cor(170, 60, 255), aura = cor(150, 50, 255) },
	{ nome = "Taco do Inferno", preco = 4e10, poder = 170, cabo = cor(150, 35, 40), cabeca = cor(205, 40, 40), brilho = cor(255, 60, 15), aura = cor(255, 35, 15) },
	{ nome = "Taco Cósmico", preco = 1.4e11, poder = 280, cabo = cor(90, 75, 200), cabeca = cor(85, 60, 215), brilho = cor(90, 200, 255), aura = cor(110, 90, 255) },
	{ nome = "Taco Celestial", preco = 5e11, poder = 450, cabo = cor(250, 245, 255), cabeca = cor(255, 255, 255), brilho = cor(255, 215, 90), aura = cor(255, 235, 150) },
	{ nome = "Taco Arco-Íris Supremo", preco = 2e12, poder = 730, cabo = cor(255, 255, 255), cabeca = cor(255, 255, 255), brilho = cor(255, 90, 210), aura = cor(255, 255, 255) },
	{ nome = "Taco da Geada Real", preco = 5e12, poder = 1150, cabo = cor(150, 225, 255), cabeca = cor(150, 225, 255), cor = cor(150, 225, 255), brilho = cor(225, 248, 255), detalhe = cor(225, 248, 255), aura = cor(90, 220, 255) },
	{ nome = "Taco Sakura", preco = 1.2e13, poder = 1840, cabo = cor(255, 175, 210), cabeca = cor(255, 175, 210), cor = cor(255, 175, 210), brilho = cor(255, 115, 180), detalhe = cor(255, 115, 180), aura = cor(255, 130, 195) },
	{ nome = "Taco Doce", preco = 2.9e13, poder = 2944, cabo = cor(255, 225, 165), cabeca = cor(255, 225, 165), cor = cor(255, 225, 165), brilho = cor(255, 105, 175), detalhe = cor(255, 105, 175), aura = cor(255, 125, 190) },
	{ nome = "Taco de Água", preco = 6.9e13, poder = 4710, cabo = cor(40, 140, 255), cabeca = cor(40, 140, 255), cor = cor(40, 140, 255), brilho = cor(235, 250, 255), detalhe = cor(235, 250, 255), aura = cor(60, 210, 255) },
	{ nome = "Taco de Esmeralda", preco = 1.7e14, poder = 7536, cabo = cor(45, 215, 125), cabeca = cor(45, 215, 125), cor = cor(45, 215, 125), brilho = cor(90, 255, 160), detalhe = cor(90, 255, 160), aura = cor(70, 255, 150) },
	{ nome = "Taco da Aurora", preco = 4e14, poder = 12058, cabo = cor(75, 95, 225), cabeca = cor(75, 95, 225), cor = cor(75, 95, 225), brilho = cor(90, 255, 190), detalhe = cor(90, 255, 190), aura = cor(80, 255, 190) },
	{ nome = "Taco de Fogo", preco = 9.6e14, poder = 19293, cabo = cor(255, 130, 45), cabeca = cor(255, 130, 45), cor = cor(255, 130, 45), brilho = cor(255, 75, 45), detalhe = cor(255, 75, 45), aura = cor(255, 150, 50) },
	{ nome = "Taco da Tempestade", preco = 2.3e15, poder = 30870, cabo = cor(75, 120, 255), cabeca = cor(75, 120, 255), cor = cor(75, 120, 255), brilho = cor(110, 235, 255), detalhe = cor(110, 235, 255), aura = cor(110, 190, 255) },
	{ nome = "Taco Supernova", preco = 5.5e15, poder = 49392, cabo = cor(150, 80, 255), cabeca = cor(150, 80, 255), cor = cor(150, 80, 255), brilho = cor(255, 120, 230), detalhe = cor(255, 120, 230), aura = cor(200, 120, 255) },
	{ nome = "Taco Rei do Universo", preco = 1.3e16, poder = 79027, cabo = cor(255, 253, 245), cabeca = cor(255, 253, 245), cor = cor(255, 253, 245), brilho = cor(255, 210, 60), detalhe = cor(255, 210, 60), aura = cor(255, 225, 110) },
	{ nome = "Taco Abelha", preco = 1.9e16, poder = 106686, cabo = cor(255, 205, 50), cabeca = cor(255, 205, 50), cor = cor(255, 205, 50), brilho = cor(255, 240, 150), detalhe = cor(255, 240, 150), aura = cor(255, 215, 70) },
	{ nome = "Taco do Amor", preco = 2.8e16, poder = 144026, cabo = cor(255, 110, 160), cabeca = cor(255, 110, 160), cor = cor(255, 110, 160), brilho = cor(255, 60, 120), detalhe = cor(255, 60, 120), aura = cor(255, 110, 170) },
	{ nome = "Taco de Natal", preco = 4.2e16, poder = 194436, cabo = cor(225, 45, 60), cabeca = cor(225, 45, 60), cor = cor(225, 45, 60), brilho = cor(60, 200, 90), detalhe = cor(60, 200, 90), aura = cor(255, 225, 110) },
	{ nome = "Taco Fantasma", preco = 6.2e16, poder = 262488, cabo = cor(240, 240, 255), cabeca = cor(240, 240, 255), cor = cor(240, 240, 255), brilho = cor(180, 110, 255), detalhe = cor(180, 110, 255), aura = cor(190, 130, 255) },
	{ nome = "Taco Dinossauro", preco = 9.2e16, poder = 354359, cabo = cor(85, 205, 95), cabeca = cor(85, 205, 95), cor = cor(85, 205, 95), brilho = cor(255, 140, 50), detalhe = cor(255, 140, 50), aura = cor(150, 255, 110) },
	{ nome = "Taco Polvo Real", preco = 1.4e17, poder = 478385, cabo = cor(190, 85, 235), cabeca = cor(190, 85, 235), cor = cor(190, 85, 235), brilho = cor(255, 150, 225), detalhe = cor(255, 150, 225), aura = cor(110, 240, 255) },
	{ nome = "Taco Robô", preco = 2e17, poder = 645820, cabo = cor(215, 225, 245), cabeca = cor(215, 225, 245), cor = cor(215, 225, 245), brilho = cor(255, 150, 50), detalhe = cor(255, 150, 50), aura = cor(80, 255, 240) },
	{ nome = "Taco Unicórnio", preco = 3e17, poder = 871857, cabo = cor(255, 248, 255), cabeca = cor(255, 248, 255), cor = cor(255, 248, 255), brilho = cor(255, 170, 225), detalhe = cor(255, 170, 225), aura = cor(255, 160, 235) },
	{ nome = "Taco Dragão de Gelo", preco = 4.4e17, poder = 1177007, cabo = cor(75, 165, 255), cabeca = cor(75, 165, 255), cor = cor(75, 165, 255), brilho = cor(170, 245, 255), detalhe = cor(170, 245, 255), aura = cor(110, 220, 255) },
	{ nome = "Taco Dragão Supremo", preco = 6.6e17, poder = 1588960, cabo = cor(255, 190, 45), cabeca = cor(255, 190, 45), cor = cor(255, 190, 45), brilho = cor(255, 70, 50), detalhe = cor(255, 70, 50), aura = cor(255, 200, 60) },
}

-- treino = força ganha em cada levantada; aura = cor da energia em volta
Config.halteres = {
	{ nome = "Halter de Madeira", preco = 0, treino = 1, cor = cor(190, 125, 65), brilho = cor(130, 78, 40), aura = cor(120, 230, 90) },
	{ nome = "Halter de Pedra", preco = 45, treino = 2, cor = cor(160, 165, 180), brilho = cor(110, 115, 135), aura = cor(190, 200, 235) },
	{ nome = "Halter de Ferro", preco = 480, treino = 4, cor = cor(120, 130, 160), brilho = cor(220, 40, 60), aura = cor(255, 60, 80) },
	{ nome = "Halter de Ouro", preco = 7000, treino = 8, cor = cor(255, 200, 45), brilho = cor(255, 240, 130), aura = cor(255, 215, 60) },
	{ nome = "Halter de Gelo", preco = 75000, treino = 16, cor = cor(90, 205, 255), brilho = cor(215, 250, 255), aura = cor(110, 225, 255) },
	{ nome = "Halter de Lava", preco = 620000, treino = 32, cor = cor(150, 65, 60), brilho = cor(255, 110, 25), aura = cor(255, 110, 25) },
	{ nome = "Halter do Trovão", preco = 5e6, treino = 65, cor = cor(255, 220, 50), brilho = cor(80, 110, 255), aura = cor(120, 150, 255) },
	{ nome = "Halter Neon", preco = 3.8e7, treino = 130, cor = cor(85, 65, 170), brilho = cor(70, 255, 240), aura = cor(70, 255, 240) },
	{ nome = "Halter Galáctico", preco = 2.9e8, treino = 260, cor = cor(125, 70, 240), brilho = cor(255, 130, 240), aura = cor(255, 120, 240) },
	{ nome = "Halter do Dragão", preco = 2.2e9, treino = 520, cor = cor(230, 45, 45), brilho = cor(255, 195, 50), aura = cor(255, 70, 40) },
	{ nome = "Halter Venenoso", preco = 8e9, treino = 1100, cor = cor(125, 70, 200), brilho = cor(120, 255, 50), aura = cor(120, 255, 50) },
	{ nome = "Halter do Inferno", preco = 2.5e10, treino = 2300, cor = cor(205, 40, 40), brilho = cor(255, 60, 15), aura = cor(255, 35, 15) },
	{ nome = "Halter do Espaço", preco = 8e10, treino = 5000, cor = cor(80, 55, 205), brilho = cor(150, 80, 255), aura = cor(140, 70, 255) },
	{ nome = "Halter do Sol", preco = 2.5e11, treino = 11000, cor = cor(255, 200, 40), brilho = cor(255, 120, 15), aura = cor(255, 180, 30) },
	{ nome = "Halter Arco-Íris", preco = 8e11, treino = 25000, cor = cor(255, 255, 255), brilho = cor(255, 90, 210), aura = cor(255, 255, 255) },
	{ nome = "Halter da Geada Real", preco = 2e12, treino = 55000, cor = cor(150, 225, 255), brilho = cor(225, 248, 255), detalhe = cor(225, 248, 255), aura = cor(90, 220, 255) },
	{ nome = "Halter Sakura", preco = 4.6e12, treino = 121000, cor = cor(255, 175, 210), brilho = cor(255, 115, 180), detalhe = cor(255, 115, 180), aura = cor(255, 130, 195) },
	{ nome = "Halter Doce", preco = 1.1e13, treino = 266200, cor = cor(255, 225, 165), brilho = cor(255, 105, 175), detalhe = cor(255, 105, 175), aura = cor(255, 125, 190) },
	{ nome = "Halter de Água", preco = 2.4e13, treino = 585640, cor = cor(40, 140, 255), brilho = cor(235, 250, 255), detalhe = cor(235, 250, 255), aura = cor(60, 210, 255) },
	{ nome = "Halter de Esmeralda", preco = 5.6e13, treino = 1288408, cor = cor(45, 215, 125), brilho = cor(90, 255, 160), detalhe = cor(90, 255, 160), aura = cor(70, 255, 150) },
	{ nome = "Halter da Aurora", preco = 1.3e14, treino = 2834497, cor = cor(75, 95, 225), brilho = cor(90, 255, 190), detalhe = cor(90, 255, 190), aura = cor(80, 255, 190) },
	{ nome = "Halter de Fogo", preco = 3e14, treino = 6235894, cor = cor(255, 130, 45), brilho = cor(255, 75, 45), detalhe = cor(255, 75, 45), aura = cor(255, 150, 50) },
	{ nome = "Halter da Tempestade", preco = 6.8e14, treino = 13718968, cor = cor(75, 120, 255), brilho = cor(110, 235, 255), detalhe = cor(110, 235, 255), aura = cor(110, 190, 255) },
	{ nome = "Halter Supernova", preco = 1.6e15, treino = 30181730, cor = cor(150, 80, 255), brilho = cor(255, 120, 230), detalhe = cor(255, 120, 230), aura = cor(200, 120, 255) },
	{ nome = "Halter Rei do Universo", preco = 3.6e15, treino = 66399806, cor = cor(255, 253, 245), brilho = cor(255, 210, 60), detalhe = cor(255, 210, 60), aura = cor(255, 225, 110) },
	{ nome = "Halter Abelha", preco = 5.3e15, treino = 96279718, cabo = cor(255, 205, 50), cabeca = cor(255, 205, 50), cor = cor(255, 205, 50), brilho = cor(255, 240, 150), detalhe = cor(255, 240, 150), aura = cor(255, 215, 70) },
	{ nome = "Halter do Amor", preco = 7.9e15, treino = 139605592, cabo = cor(255, 110, 160), cabeca = cor(255, 110, 160), cor = cor(255, 110, 160), brilho = cor(255, 60, 120), detalhe = cor(255, 60, 120), aura = cor(255, 110, 170) },
	{ nome = "Halter de Natal", preco = 1.2e16, treino = 202428108, cabo = cor(225, 45, 60), cabeca = cor(225, 45, 60), cor = cor(225, 45, 60), brilho = cor(60, 200, 90), detalhe = cor(60, 200, 90), aura = cor(255, 225, 110) },
	{ nome = "Halter Fantasma", preco = 1.7e16, treino = 293520757, cabo = cor(240, 240, 255), cabeca = cor(240, 240, 255), cor = cor(240, 240, 255), brilho = cor(180, 110, 255), detalhe = cor(180, 110, 255), aura = cor(190, 130, 255) },
	{ nome = "Halter Dinossauro", preco = 2.6e16, treino = 425605098, cabo = cor(85, 205, 95), cabeca = cor(85, 205, 95), cor = cor(85, 205, 95), brilho = cor(255, 140, 50), detalhe = cor(255, 140, 50), aura = cor(150, 255, 110) },
	{ nome = "Halter Polvo Real", preco = 3.8e16, treino = 617127392, cabo = cor(190, 85, 235), cabeca = cor(190, 85, 235), cor = cor(190, 85, 235), brilho = cor(255, 150, 225), detalhe = cor(255, 150, 225), aura = cor(110, 240, 255) },
	{ nome = "Halter Robô", preco = 5.6e16, treino = 894834719, cabo = cor(215, 225, 245), cabeca = cor(215, 225, 245), cor = cor(215, 225, 245), brilho = cor(255, 150, 50), detalhe = cor(255, 150, 50), aura = cor(80, 255, 240) },
	{ nome = "Halter Unicórnio", preco = 8.3e16, treino = 1297510342, cabo = cor(255, 248, 255), cabeca = cor(255, 248, 255), cor = cor(255, 248, 255), brilho = cor(255, 170, 225), detalhe = cor(255, 170, 225), aura = cor(255, 160, 235) },
	{ nome = "Halter Dragão de Gelo", preco = 1.2e17, treino = 1881389996, cabo = cor(75, 165, 255), cabeca = cor(75, 165, 255), cor = cor(75, 165, 255), brilho = cor(170, 245, 255), detalhe = cor(170, 245, 255), aura = cor(110, 220, 255) },
	{ nome = "Halter Dragão Supremo", preco = 1.8e17, treino = 2728015495, cabo = cor(255, 190, 45), cabeca = cor(255, 190, 45), cor = cor(255, 190, 45), brilho = cor(255, 70, 50), detalhe = cor(255, 70, 50), aura = cor(255, 200, 60) },
}

-- dinheiro = multiplica o prêmio dos buracos; renda = dinheiro por segundo, sem fazer nada
Config.bolas = {
	{ nome = "Bola Comum", preco = 0, poder = 1, dinheiro = 1, renda = 1, raio = Config.RAIO_BOLA, cor = cor(250, 250, 250), detalhe = cor(205, 210, 220), aura = cor(200, 225, 255) },
	{ nome = "Bola Laranja", preco = 80, poder = 1.2, dinheiro = 1.5, renda = 3, raio = Config.RAIO_BOLA, cor = cor(255, 150, 40), detalhe = cor(225, 105, 20), aura = cor(255, 150, 40) },
	{ nome = "Bola Melancia", preco = 1020, poder = 1.5, dinheiro = 2.2, renda = 12, raio = Config.RAIO_BOLA, cor = cor(75, 185, 75), detalhe = cor(30, 105, 50), aura = cor(90, 255, 100) },
	{ nome = "Bola de Ouro", preco = 16000, poder = 1.9, dinheiro = 3.3, renda = 50, raio = Config.RAIO_BOLA, cor = cor(255, 205, 55), detalhe = cor(220, 150, 20), aura = cor(255, 215, 60) },
	{ nome = "Bola de Gelo", preco = 168000, poder = 2.4, dinheiro = 5, renda = 220, raio = Config.RAIO_BOLA, cor = cor(140, 220, 255), detalhe = cor(230, 250, 255), aura = cor(120, 225, 255) },
	{ nome = "Bola de Fogo", preco = 1.4e6, poder = 3, dinheiro = 7.5, renda = 1000, raio = Config.RAIO_BOLA, cor = cor(255, 90, 25), detalhe = cor(255, 210, 60), aura = cor(255, 100, 25) },
	{ nome = "Bola Arco-Íris", preco = 1.1e7, poder = 3.8, dinheiro = 11, renda = 4500, raio = Config.RAIO_BOLA, cor = cor(255, 255, 255), detalhe = cor(255, 90, 170), aura = cor(255, 255, 255) },
	{ nome = "Bola Planeta", preco = 8.8e7, poder = 4.8, dinheiro = 16, renda = 20000, raio = Config.RAIO_BOLA, cor = cor(230, 170, 105), detalhe = cor(255, 225, 160), aura = cor(255, 200, 120) },
	{ nome = "Bola Buraco Negro", preco = 6.6e8, poder = 6, dinheiro = 24, renda = 90000, raio = Config.RAIO_BOLA, cor = cor(95, 50, 150), detalhe = cor(255, 120, 60), aura = cor(255, 110, 50) },
	{ nome = "Bola Sol", preco = 4.8e9, poder = 8, dinheiro = 36, renda = 400000, raio = Config.RAIO_BOLA, cor = cor(255, 215, 60), detalhe = cor(255, 130, 20), aura = cor(255, 190, 40) },
	{ nome = "Bola de Obsidiana", preco = 1.8e10, poder = 10.5, dinheiro = 54, renda = 1.5e6, raio = Config.RAIO_BOLA, cor = cor(95, 55, 175), detalhe = cor(170, 60, 255), aura = cor(150, 50, 255) },
	{ nome = "Bola do Inferno", preco = 6e10, poder = 14, dinheiro = 80, renda = 6e6, raio = Config.RAIO_BOLA, cor = cor(215, 45, 40), detalhe = cor(255, 60, 15), aura = cor(255, 35, 15) },
	{ nome = "Bola Cósmica", preco = 2e11, poder = 18, dinheiro = 120, renda = 2.4e7, raio = Config.RAIO_BOLA, cor = cor(80, 60, 215), detalhe = cor(90, 200, 255), aura = cor(110, 90, 255) },
	{ nome = "Bola Celestial", preco = 7e11, poder = 24, dinheiro = 180, renda = 9e7, raio = Config.RAIO_BOLA, cor = cor(255, 252, 245), detalhe = cor(255, 210, 80), aura = cor(255, 235, 150) },
	{ nome = "Diamante Arco-Íris", preco = 3e12, poder = 32, dinheiro = 270, renda = 3.5e8, raio = Config.RAIO_BOLA, cor = cor(235, 250, 255), detalhe = cor(255, 90, 210), aura = cor(255, 255, 255) },
	{ nome = "Bola da Geada Real", preco = 7e12, poder = 42, dinheiro = 400, renda = 8e08, raio = Config.RAIO_BOLA, cor = cor(150, 225, 255), detalhe = cor(225, 248, 255), aura = cor(90, 220, 255) },
	{ nome = "Bola Sakura", preco = 1.7e13, poder = 55, dinheiro = 600, renda = 1.8e09, raio = Config.RAIO_BOLA, cor = cor(255, 175, 210), detalhe = cor(255, 115, 180), aura = cor(255, 130, 195) },
	{ nome = "Bola Doce", preco = 4e13, poder = 71, dinheiro = 900, renda = 3.9e09, raio = Config.RAIO_BOLA, cor = cor(255, 225, 165), detalhe = cor(255, 105, 175), aura = cor(255, 125, 190) },
	{ nome = "Bola de Água", preco = 9.7e13, poder = 92, dinheiro = 1350, renda = 8.5e09, raio = Config.RAIO_BOLA, cor = cor(40, 140, 255), detalhe = cor(235, 250, 255), aura = cor(60, 210, 255) },
	{ nome = "Bola de Esmeralda", preco = 2.3e14, poder = 120, dinheiro = 2025, renda = 1.9e10, raio = Config.RAIO_BOLA, cor = cor(45, 215, 125), detalhe = cor(90, 255, 160), aura = cor(70, 255, 150) },
	{ nome = "Bola da Aurora", preco = 5.6e14, poder = 156, dinheiro = 3037, renda = 4.1e10, raio = Config.RAIO_BOLA, cor = cor(75, 95, 225), detalhe = cor(90, 255, 190), aura = cor(80, 255, 190) },
	{ nome = "Bola da Fênix", preco = 1.3e15, poder = 203, dinheiro = 4556, renda = 9.1e10, raio = Config.RAIO_BOLA, cor = cor(255, 130, 45), detalhe = cor(255, 75, 45), aura = cor(255, 150, 50) },
	{ nome = "Bola da Tempestade", preco = 3.2e15, poder = 264, dinheiro = 6834, renda = 2e11, raio = Config.RAIO_BOLA, cor = cor(75, 120, 255), detalhe = cor(110, 235, 255), aura = cor(110, 190, 255) },
	{ nome = "Bola Supernova", preco = 7.7e15, poder = 343, dinheiro = 10251, renda = 4.4e11, raio = Config.RAIO_BOLA, cor = cor(150, 80, 255), detalhe = cor(255, 120, 230), aura = cor(200, 120, 255) },
	{ nome = "Bola Rei do Universo", preco = 1.8e16, poder = 445, dinheiro = 15377, renda = 9.7e11, raio = Config.RAIO_BOLA, cor = cor(255, 253, 245), detalhe = cor(255, 210, 60), aura = cor(255, 225, 110) },
	{ nome = "Bola Abelha", preco = 2.7e16, poder = 600, dinheiro = 19221, renda = 1.4e12, raio = Config.RAIO_BOLA, cabo = cor(255, 205, 50), cabeca = cor(255, 205, 50), cor = cor(255, 205, 50), brilho = cor(255, 240, 150), detalhe = cor(255, 240, 150), aura = cor(255, 215, 70) },
	{ nome = "Bola do Amor", preco = 3.9e16, poder = 811, dinheiro = 24026, renda = 1.9e12, raio = Config.RAIO_BOLA, cabo = cor(255, 110, 160), cabeca = cor(255, 110, 160), cor = cor(255, 110, 160), brilho = cor(255, 60, 120), detalhe = cor(255, 60, 120), aura = cor(255, 110, 170) },
	{ nome = "Bola de Natal", preco = 5.8e16, poder = 1094, dinheiro = 30033, renda = 2.7e12, raio = Config.RAIO_BOLA, cabo = cor(225, 45, 60), cabeca = cor(225, 45, 60), cor = cor(225, 45, 60), brilho = cor(60, 200, 90), detalhe = cor(60, 200, 90), aura = cor(255, 225, 110) },
	{ nome = "Bola Fantasma", preco = 8.6e16, poder = 1478, dinheiro = 37541, renda = 3.7e12, raio = Config.RAIO_BOLA, cabo = cor(240, 240, 255), cabeca = cor(240, 240, 255), cor = cor(240, 240, 255), brilho = cor(180, 110, 255), detalhe = cor(180, 110, 255), aura = cor(190, 130, 255) },
	{ nome = "Bola Dinossauro", preco = 1.3e17, poder = 1995, dinheiro = 46926, renda = 5.2e12, raio = Config.RAIO_BOLA, cabo = cor(85, 205, 95), cabeca = cor(85, 205, 95), cor = cor(85, 205, 95), brilho = cor(255, 140, 50), detalhe = cor(255, 140, 50), aura = cor(150, 255, 110) },
	{ nome = "Bola Polvo Real", preco = 1.9e17, poder = 2693, dinheiro = 58658, renda = 7.3e12, raio = Config.RAIO_BOLA, cabo = cor(190, 85, 235), cabeca = cor(190, 85, 235), cor = cor(190, 85, 235), brilho = cor(255, 150, 225), detalhe = cor(255, 150, 225), aura = cor(110, 240, 255) },
	{ nome = "Bola Robô", preco = 2.8e17, poder = 3636, dinheiro = 73323, renda = 1e13, raio = Config.RAIO_BOLA, cabo = cor(215, 225, 245), cabeca = cor(215, 225, 245), cor = cor(215, 225, 245), brilho = cor(255, 150, 50), detalhe = cor(255, 150, 50), aura = cor(80, 255, 240) },
	{ nome = "Bola Unicórnio", preco = 4.1e17, poder = 4909, dinheiro = 91654, renda = 1.4e13, raio = Config.RAIO_BOLA, cabo = cor(255, 248, 255), cabeca = cor(255, 248, 255), cor = cor(255, 248, 255), brilho = cor(255, 170, 225), detalhe = cor(255, 170, 225), aura = cor(255, 160, 235) },
	{ nome = "Bola Dragão de Gelo", preco = 6.1e17, poder = 6627, dinheiro = 114567, renda = 2e13, raio = Config.RAIO_BOLA, cabo = cor(75, 165, 255), cabeca = cor(75, 165, 255), cor = cor(75, 165, 255), brilho = cor(170, 245, 255), detalhe = cor(170, 245, 255), aura = cor(110, 220, 255) },
	{ nome = "Bola Dragão Supremo", preco = 9.1e17, poder = 8947, dinheiro = 143209, renda = 2.8e13, raio = Config.RAIO_BOLA, cabo = cor(255, 190, 45), cabeca = cor(255, 190, 45), cor = cor(255, 190, 45), brilho = cor(255, 70, 50), detalhe = cor(255, 70, 50), aura = cor(255, 200, 60) },
}

-- o elemento de cada item, na ordem das listas acima: decide material, detalhes e partículas (veja Elementos)
local ESPECIAIS = " geada sakura doce agua esmeralda aurora fogo tempestade supernova divino mel amor natal fantasma dino abismo robo unicornio dragaogelo dragaosupremo"
for campo, nomes in {
	halteres = "madeira pedra ferro ouro gelo lava raio neon galaxia dragao veneno inferno cosmico sol arcoiris",
	tacos = "madeira madeira ferro ouro gelo lava raio neon galaxia dragao obsidiana inferno cosmico divino arcoiris",
	bolas = "golfe golfe melancia ouro gelo fogo arcoiris planeta buraco sol obsidiana inferno cosmico divino arcoiris",
} do
	for n, nome in (nomes .. ESPECIAIS):split(" ") do
		(Config :: any)[campo][n].elemento = nome
	end
end

-- LENDÁRIOS: { nome, elemento, cor, detalhe, aura }. Cada tema vira um taco, um halter e uma bola,
-- na ordem da lista e um pouco mais fortes que o anterior
local LENDARIOS = {
	{ "Cosmos", "cosmos", cor(60, 130, 240), cor(255, 206, 100), cor(90, 170, 255) },
	{ "Nebulosa", "nebulosa", cor(236, 120, 210), cor(60, 210, 220), cor(255, 110, 200) },
	{ "Hyperion", "hyperion", cor(232, 150, 60), cor(255, 224, 150), cor(255, 190, 70) },
	{ "Celestia", "celestia", cor(214, 232, 252), cor(255, 214, 100), cor(170, 220, 255) },
	{ "Astral", "astral", cor(110, 90, 235), cor(200, 200, 255), cor(150, 140, 255) },
	{ "Singularity", "singularity", cor(76, 72, 124), cor(255, 255, 255), cor(190, 220, 255) },
	{ "Infinity", "infinity", cor(80, 200, 240), cor(220, 90, 255), cor(120, 200, 255) },
	{ "Void", "void", cor(84, 62, 130), cor(190, 90, 255), cor(170, 80, 255) },
	{ "Eclipse", "eclipse", cor(88, 78, 112), cor(255, 214, 110), cor(255, 200, 90) },
	{ "Zenith", "zenith", cor(246, 248, 255), cor(255, 214, 100), cor(160, 215, 255) },
	{ "Quasar", "quasar", cor(110, 170, 255), cor(255, 180, 110), cor(100, 170, 255) },
	{ "Andromeda", "andromeda", cor(120, 110, 240), cor(255, 170, 220), cor(200, 130, 255) },
	{ "Elysium", "elysium", cor(248, 244, 232), cor(240, 196, 90), cor(255, 220, 150) },
	{ "Astralis", "astralis", cor(60, 180, 200), cor(200, 250, 255), cor(90, 250, 230) },
	{ "Omniverse", "omniverse", cor(230, 236, 255), cor(255, 150, 230), cor(230, 200, 255) },
	{ "Genesis", "genesis", cor(50, 130, 220), cor(122, 178, 90), cor(130, 230, 170) },
	{ "Oblivion", "oblivion", cor(128, 122, 150), cor(220, 190, 255), cor(190, 170, 230) },
	{ "Event Horizon", "eventhorizon", cor(50, 40, 74), cor(255, 176, 80), cor(255, 160, 70) },
	{ "Stellar Abyss", "stellarabyss", cor(30, 110, 170), cor(120, 255, 240), cor(70, 200, 255) },
	{ "Eternal Void", "eternalvoid", cor(86, 74, 156), cor(190, 180, 255), cor(150, 130, 255) },
	{ "Bloodmoon", "bloodmoon", cor(176, 40, 44), cor(255, 120, 100), cor(255, 60, 60) },
	{ "Nightfall", "nightfall", cor(50, 74, 160), cor(240, 240, 255), cor(130, 150, 255) },
	{ "Dread", "dread", cor(92, 62, 92), cor(255, 60, 60), cor(230, 50, 80) },
	{ "Revenant", "revenant", cor(196, 190, 168), cor(70, 255, 170), cor(70, 240, 160) },
	{ "Nemesis", "nemesis", cor(88, 84, 100), cor(255, 40, 60), cor(255, 50, 70) },
	{ "Desolation", "desolation", cor(190, 158, 116), cor(255, 176, 80), cor(230, 180, 110) },
	{ "Cataclysm", "cataclysm", cor(116, 96, 88), cor(255, 150, 40), cor(255, 130, 50) },
	{ "Armageddon", "armageddon", cor(236, 96, 40), cor(255, 232, 140), cor(255, 110, 40) },
	{ "Nether", "nether", cor(146, 44, 56), cor(200, 80, 255), cor(200, 80, 255) },
	{ "Maledict", "maledict", cor(86, 104, 84), cor(150, 255, 90), cor(140, 250, 90) },
	{ "Black Sun", "blacksun", cor(92, 74, 88), cor(255, 196, 70), cor(255, 180, 60) },
	{ "Doomsday", "doomsday", cor(214, 180, 50), cor(170, 255, 60), cor(180, 255, 70) },
	{ "Forsaken", "forsaken", cor(156, 104, 74), cor(100, 180, 255), cor(100, 170, 255) },
	{ "Ruination", "ruination", cor(140, 148, 142), cor(70, 255, 200), cor(70, 245, 195) },
	{ "Extinction", "extinction", cor(232, 142, 40), cor(244, 234, 204), cor(255, 170, 70) },
}
local function redondo(n: number): number -- só os 2 primeiros números
	local casas = 10 ^ (math.floor(math.log10(n)) - 1)
	return math.floor(n / casas + 0.5) * casas
end
local TACO, HALTER, BOLA = Config.tacos[#Config.tacos], Config.halteres[#Config.halteres], Config.bolas[#Config.bolas]
for k, l in LENDARIOS do
	local function item(tipo: string, extra: any): any
		extra.nome, extra.elemento = tipo .. " " .. l[1], l[2]
		extra.cor, extra.cabeca, extra.cabo, extra.detalhe, extra.brilho, extra.aura = l[3], l[3], l[3], l[4], l[4], l[5]
		return extra
	end
	local preco = 1.4 ^ k
	table.insert(Config.tacos, item("Taco", { preco = redondo(TACO.preco * preco), poder = redondo(TACO.poder * 1.35 ^ k) }))
	table.insert(Config.halteres, item("Halter", { preco = redondo(HALTER.preco * preco), treino = redondo(HALTER.treino * 1.45 ^ k) }))
	table.insert(Config.bolas, item("Bola", { preco = redondo(BOLA.preco * preco), poder = redondo(BOLA.poder * 1.3 ^ k), dinheiro = redondo(BOLA.dinheiro * 1.25 ^ k), renda = redondo(BOLA.renda * 1.4 ^ k), raio = BOLA.raio }))
end

for _, h in Config.halteres do
	h.treino = math.ceil(redondo(h.treino * Config.TREINO_POR_LEVANTADA))
end

-- melhorias com vários níveis
Config.ordemMelhorias = { "treino", "alvo", "dinheiro" }
Config.melhorias = {
	treino = { nome = "Músculos", texto = "+20% de força por treino", preco = 40, cresce = 1.9, maximo = 25, valor = 0.2 },
	alvo = { nome = "Mira", texto = "+3% no tamanho do alvo dos buracos", preco = 100, cresce = 2.6, maximo = 12, valor = 0.03 },
	dinheiro = { nome = "Sorte Grande", texto = "+15% de dinheiro nos buracos", preco = 60, cresce = 2, maximo = 25, valor = 0.15 },
}

-- Cada bioma tem 3 buracos: perto, médio e DOURADO (longe). O dourado libera o próximo bioma.
local function bioma(nome: string, longe: number, premio: number, enfeite: string, chao: Color3, chao2: Color3, material: Enum.Material, enfeiteCor: Color3, ceu: Color3, hora: number, neblina: number, angulos: { number })
	-- a distância escrita na tela é maior que a do mapa: as pistas ficam juntas e fáceis de ver
	local metros = longe
	longe = 130 + (metros - 130) * 0.1
	local buracos = {}
	for k, fracao in { 0.46, 0.72, 1 } do
		local a = math.rad(angulos[k] * 0.4)
		buracos[k] = { pos = Vector3.new(math.sin(a), 0, -math.cos(a)) * longe * fracao, raio = longe * fracao * 0.115, premio = ({ 1, 2.5, 6 })[k], dourado = k == 3 }
	end
	-- laguinhos nos cantos de cada pista
	local lagos = {}
	for k, l in { { 1, 0.32 }, { -1, 0.6 } } do
		lagos[k] = { pos = Vector3.new(l[1] * 28, 0, -longe * l[2]), raio = 8 }
	end
	-- bancas de areia: do lado de cada buraco que fica longe do caminho, dos lagos e da cerca
	local areias = {}
	local ouro: Vector3 = buracos[3].pos
	for k, b in buracos do
		for _, a in { 0.4, 2.7, -0.4, 3.5, 0, math.pi, 1, 2.1, -0.9, 4 } do
			local r = b.raio * 0.3 + 1.6
			local p = b.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * (b.raio * 1.2 + r * 1.7)
			local livre = math.abs(p.X) + r * 1.6 < Config.LARGURA_PISTA / 2 - 3 and (k == 3 or math.abs(p.X - ouro.X * p.Z / ouro.Z) > r * 1.6 + 9)
			for _, o in buracos do
				livre = livre and (o.pos - p).Magnitude > o.raio * 1.15 + r * 1.6
			end
			for _, l in lagos do
				livre = livre and (l.pos - p).Magnitude > l.raio * 1.4 + r * 1.6
			end
			if livre then
				table.insert(areias, { pos = p, raio = r })
				break
			end
		end
	end
	return { areias = areias, lagos = lagos, nome = nome, longe = longe, metros = metros, escala = longe / metros, premio = premio, enfeite = enfeite, chao = chao, chao2 = chao2, material = material, enfeiteCor = enfeiteCor, ceu = ceu, hora = hora, neblina = neblina, buracos = buracos }
end
local M = Enum.Material
-- cor do mar (ou da lava, do chocolate...) em volta de cada bioma
Config.mares = { cor(70, 140, 170), cor(66, 120, 118), cor(38, 160, 186), cor(64, 146, 150), cor(176, 216, 236), cor(112, 66, 44), cor(255, 106, 32), cor(96, 110, 210), cor(28, 96, 132), cor(60, 214, 236) }
Config.biomas = {
	bioma("Campo Verde", 130, 10, "cogumelo", cor(99, 146, 66), cor(86, 131, 57), M.Grass, cor(84, 126, 58), cor(150, 215, 255), 9.3, 0.24, { -2, 4, -3 }),
	bioma("Floresta Gigante", 190, 45, "arvore", cor(84, 138, 64), cor(74, 124, 56), M.Grass, cor(66, 108, 62), cor(150, 200, 190), 15.2, 0.32, { 3, -5, 4 }),
	bioma("Praia Tropical", 260, 200, "palmeira", cor(234, 212, 164), cor(224, 200, 150), M.Sand, cor(98, 150, 70), cor(130, 225, 255), 9.6, 0.22, { -5, 3, -7 }),
	bioma("Deserto Dourado", 340, 900, "cacto", cor(220, 172, 108), cor(210, 160, 96), M.Sand, cor(92, 134, 82), cor(255, 215, 160), 15.5, 0.28, { 5, -7, 2 }),
	bioma("Montanha de Neve", 430, 4200, "cristal", cor(238, 243, 250), cor(224, 233, 243), M.Snow, cor(160, 212, 240), cor(205, 232, 252), 9.4, 0.36, { -7, 6, -3 }),
	bioma("Reino dos Doces", 530, 20000, "doce", cor(250, 184, 218), cor(244, 168, 206), M.Snow, cor(240, 110, 160), cor(255, 215, 240), 13, 0.28, { 6, -4, 7 }),
	bioma("Vulcão Furioso", 650, 100000, "lava", cor(130, 112, 108), cor(117, 100, 97), M.Basalt, cor(255, 110, 36), cor(165, 75, 50), 17.8, 0.38, { -4, 7, -5 }),
	bioma("Espaço Sideral", 800, 550000, "obelisco", cor(126, 114, 164), cor(112, 100, 150), M.Slate, cor(190, 120, 255), cor(50, 30, 95), 0, 0.28, { 4, -7, 1 }),
	bioma("Reino Submarino", 1050, 3000000, "coral", cor(112, 168, 158), cor(98, 154, 148), M.Sand, cor(255, 128, 122), cor(62, 158, 186), 12.6, 0.42, { -6, 5, -4 }),
	bioma("Cidade Neon", 1500, 17000000, "predio", cor(74, 80, 104), cor(64, 70, 94), M.Concrete, cor(86, 220, 255), cor(74, 44, 120), 0, 0.3, { 5, -6, 3 }),
}

function Config.centro(i: number): Vector3
	return Vector3.new((i - 1) * 900, 0, 0)
end
-- onde fica a bola de cada pista
function Config.tee(i: number, vaga: number): Vector3
	return Config.centro(i) + Vector3.new((vaga - (Config.VAGAS + 1) / 2) * Config.LARGURA_PISTA, 0, 0)
end
function Config.buraco(i: number, vaga: number, k: number): Vector3
	return Config.tee(i, vaga) + Config.biomas[i].buracos[k].pos
end
-- pista mais perto de uma posição
function Config.pista(i: number, pos: Vector3): number
	return math.clamp(math.floor((pos.X - Config.centro(i).X) / Config.LARGURA_PISTA + (Config.VAGAS + 1) / 2 + 0.5), 1, Config.VAGAS)
end
-- cada pista tem a sua academia, atrás da bola: só ali dá para levantar halteres
Config.ACADEMIA = Vector3.new(0, 0, 28)
Config.ACADEMIA_TAM = Vector3.new(34, 0, 22)
function Config.naAcademia(i: number, pos: Vector3, folga: number, vaga: number?): boolean
	local p = pos - Config.tee(i, vaga or Config.pista(i, pos)) - Config.ACADEMIA
	return math.abs(p.X) <= Config.ACADEMIA_TAM.X / 2 + folga and math.abs(p.Z) <= Config.ACADEMIA_TAM.Z / 2 + folga
end
function Config.larguraBioma(_i: number): number
	return Config.VAGAS * Config.LARGURA_PISTA + 50
end
-- cor de cada pista
Config.coresPistas = { cor(255, 75, 90), cor(255, 160, 40), cor(255, 225, 60), cor(70, 220, 100), cor(60, 165, 255), cor(185, 95, 255) }

-- o taco de um número: os do jogo ou uma skin da loja
function Config.taco(n: number): any
	return if n > Loja.PRIMEIRA then Loja.skin(n) else Config.tacos[n]
end

return Config
