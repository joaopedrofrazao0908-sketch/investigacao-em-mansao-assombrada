-- CONFIG: mundos, missões, arena e posições. É o melhor lugar para personalizar o jogo!
-- (Os pets, ovos e raridades ficam em Pets.luau)
local Config = {}

local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function bicho(nome: string, corpo: string, forma: number, escala: number, elemento: string, visual: any)
	return { id = nome, nome = nome, corpo = corpo, forma = forma, escala = escala, elemento = elemento, visual = visual }
end

Config.VELOCIDADE = 22
---------------------------------------------------------------- MUNDOS
Config.TAMANHO_MUNDO = 420
Config.INIMIGOS_POR_MUNDO = 12
Config.mundos = {
	{
		nome = "Vale dos Filhotes", nivel = 1, niveis = { 1, 8 }, enfeite = "cogumelo",
		chao = cor(95, 190, 75), material = Enum.Material.Grass, enfeiteCor = cor(240, 65, 75), ceu = cor(160, 215, 255), hora = 10, neblina = 0.28,
		inimigos = {
			bicho("Ratão", "quadrupede", 2, 0.7, "natureza", { cor = cor(130, 120, 115), barriga = cor(215, 200, 190), detalhe = cor(230, 150, 160), orelha = "redonda", cauda = "longa", focinho = 0.6, pernas = 0.45 }),
			bicho("Cobra do Brejo", "serpente", 2, 0.85, "natureza", { cor = cor(90, 140, 60), barriga = cor(200, 215, 130), detalhe = cor(50, 80, 45) }),
			bicho("Javali Bravo", "quadrupede", 3, 1, "natureza", { cor = cor(110, 75, 60), barriga = cor(170, 125, 100), detalhe = cor(70, 45, 40), orelha = "ponta", cauda = "curta", focinho = 0.7, gordo = 1.2, sabre = true }),
		},
		chefe = { nivel = 10, bicho = bicho("Tartaruga Colossal", "tartaruga", 3, 4, "natureza", { cor = cor(110, 150, 80), barriga = cor(200, 205, 130), detalhe = cor(80, 60, 45), casco = cor(60, 95, 55) }) },
	},
	{
		nome = "Floresta Sombria", nivel = 10, niveis = { 10, 18 }, enfeite = "arvore",
		chao = cor(65, 135, 65), material = Enum.Material.LeafyGrass, enfeiteCor = cor(55, 165, 75), ceu = cor(105, 135, 130), hora = 17.6, neblina = 0.4,
		inimigos = {
			bicho("Aranha Saltadora", "aranha", 2, 1.1, "trevas", { cor = cor(70, 60, 55), barriga = cor(120, 70, 60), detalhe = cor(200, 60, 50) }),
			bicho("Corujão Noturno", "ave", 2, 1.4, "trevas", { cor = cor(95, 75, 65), barriga = cor(190, 165, 135), detalhe = cor(240, 170, 60), asa = cor(65, 50, 48), coruja = true }),
			bicho("Lobo Sombrio", "quadrupede", 3, 1.5, "trevas", { cor = cor(55, 55, 65), barriga = cor(110, 110, 125), detalhe = cor(25, 25, 35), orelha = "ponta", cauda = "fofa", focinho = 0.65, juba = 0.6 }),
		},
		chefe = { nivel = 20, bicho = bicho("Aranha-Rainha", "aranha", 4, 4.2, "trevas", { cor = cor(50, 30, 60), barriga = cor(120, 40, 110), detalhe = cor(255, 60, 110) }) },
	},
	{
		nome = "Deserto Escaldante", nivel = 19, niveis = { 19, 30 }, enfeite = "cacto",
		chao = cor(245, 205, 120), material = Enum.Material.Sand, enfeiteCor = cor(80, 180, 80), ceu = cor(250, 215, 160), hora = 13, neblina = 0.3,
		inimigos = {
			bicho("Escorpião Dourado", "aranha", 2, 1.4, "fogo", { cor = cor(205, 155, 60), barriga = cor(240, 205, 120), detalhe = cor(130, 75, 30), ferrao = true }),
			bicho("Hiena", "quadrupede", 3, 1.6, "luz", { cor = cor(175, 140, 95), barriga = cor(225, 200, 160), detalhe = cor(75, 55, 45), orelha = "redonda", cauda = "tufo", focinho = 0.6, manchas = true, juba = 0.3 }),
			bicho("Raptor das Dunas", "dino", 3, 1.6, "fogo", { cor = cor(195, 150, 85), barriga = cor(245, 225, 175), detalhe = cor(120, 60, 40) }),
		},
		chefe = { nivel = 33, bicho = bicho("Escorpião Faraó", "aranha", 4, 4.8, "fogo", { cor = cor(150, 95, 35), barriga = cor(230, 180, 80), detalhe = cor(255, 205, 70), ferrao = true }) },
	},
	{
		nome = "Tundra Congelada", nivel = 31, niveis = { 31, 45 }, enfeite = "cristal",
		chao = cor(225, 238, 248), material = Enum.Material.Snow, enfeiteCor = cor(130, 210, 255), ceu = cor(205, 230, 250), hora = 9, neblina = 0.42,
		inimigos = {
			bicho("Pinguim Guerreiro", "ave", 3, 1.6, "gelo", { cor = cor(35, 45, 75), barriga = cor(230, 240, 255), detalhe = cor(255, 150, 40), asa = cor(25, 35, 60), nadadeira = true }),
			bicho("Lobo Glacial", "quadrupede", 3, 2, "gelo", { cor = cor(165, 200, 230), barriga = cor(240, 250, 255), detalhe = cor(80, 120, 180), orelha = "ponta", cauda = "fofa", focinho = 0.65, juba = 0.8 }),
			bicho("Yeti", "primata", 3, 2.1, "gelo", { cor = cor(225, 235, 245), barriga = cor(150, 180, 215), detalhe = cor(110, 200, 255) }),
		},
		chefe = { nivel = 48, bicho = bicho("Mamute Ancestral", "quadrupede", 4, 5, "gelo", { cor = cor(120, 85, 70), barriga = cor(190, 165, 150), detalhe = cor(235, 225, 205), orelha = "grande", cauda = "tufo", focinho = 0.1, gordo = 1.4, elefante = true }) },
	},
	{
		nome = "Vulcão Furioso", nivel = 46, niveis = { 46, 62 }, enfeite = "lava",
		chao = cor(92, 62, 62), material = Enum.Material.Basalt, enfeiteCor = cor(255, 100, 25), ceu = cor(150, 65, 45), hora = 18, neblina = 0.45,
		inimigos = {
			bicho("Cão de Magma", "quadrupede", 3, 2.2, "fogo", { cor = cor(65, 42, 45), barriga = cor(255, 120, 40), detalhe = cor(255, 80, 30), orelha = "ponta", cauda = "longa", focinho = 0.6, juba = 0.6 }),
			bicho("Víbora de Lava", "serpente", 3, 2.4, "fogo", { cor = cor(85, 35, 35), barriga = cor(255, 150, 50), detalhe = cor(255, 95, 30), chifres = true }),
			bicho("Rex Vulcânico", "dino", 3, 2.4, "fogo", { cor = cor(70, 45, 48), barriga = cor(235, 100, 40), detalhe = cor(255, 130, 40) }),
		},
		chefe = { nivel = 65, bicho = bicho("Dragão de Magma", "dragao", 4, 5.6, "fogo", { cor = cor(95, 30, 30), barriga = cor(255, 140, 45), detalhe = cor(50, 25, 30), asa = cor(255, 95, 25) }) },
	},
	{
		nome = "Abismo Cósmico", nivel = 63, niveis = { 63, 78 }, enfeite = "obelisco",
		chao = cor(80, 60, 135), material = Enum.Material.Slate, enfeiteCor = cor(190, 90, 255), ceu = cor(50, 30, 95), hora = 0, neblina = 0.38,
		inimigos = {
			bicho("Raia Estelar", "peixe", 3, 2.6, "trevas", { cor = cor(60, 40, 110), barriga = cor(150, 120, 230), detalhe = cor(255, 110, 220) }),
			bicho("Aranha do Vazio", "aranha", 3, 2.6, "trevas", { cor = cor(35, 28, 70), barriga = cor(90, 60, 170), detalhe = cor(110, 235, 255) }),
			bicho("Guardião Cósmico", "primata", 3, 2.8, "luz", { cor = cor(60, 50, 120), barriga = cor(140, 110, 220), detalhe = cor(255, 210, 100) }),
		},
		chefe = { nivel = 80, bicho = bicho("Devorador de Mundos", "dragao", 4, 7, "trevas", { cor = cor(35, 22, 60), barriga = cor(200, 60, 190), detalhe = cor(255, 200, 80), asa = cor(150, 40, 220) }) },
	},
}

---------------------------------------------------------------- MISSÕES (em ordem)
-- tipo: abater, chocar, evoluir (alvo = forma), chefe (alvo = mundo), habilidade, fundir, montar
Config.missoes = {
	{ texto = "Derrote 5 animais selvagens", tipo = "abater", meta = 5, premio = 40 },
	{ texto = "Choque um ovo no Vale", tipo = "chocar", meta = 1, premio = 40 },
	{ texto = "Choque mais 2 ovos", tipo = "chocar", meta = 2, premio = 60 },
	{ texto = "Derrote 20 animais selvagens", tipo = "abater", meta = 20, premio = 100 },
	{ texto = "Evolua um pet para Jovem (nível 10)", tipo = "evoluir", alvo = 2, meta = 1, premio = 150 },
	{ texto = "Use habilidades especiais 5 vezes", tipo = "habilidade", meta = 5, premio = 120 },
	{ texto = "Derrote a Tartaruga Colossal", tipo = "chefe", alvo = 1, meta = 1, premio = 300 },
	{ texto = "Derrote a Aranha-Rainha", tipo = "chefe", alvo = 2, meta = 1, premio = 600 },
	{ texto = "Evolua um pet para Adulto (nível 25)", tipo = "evoluir", alvo = 3, meta = 1, premio = 900 },
	{ texto = "Monte em um pet Adulto", tipo = "montar", meta = 1, premio = 400 },
	{ texto = "Funda 3 pets iguais em um dourado", tipo = "fundir", meta = 1, premio = 1200 },
	{ texto = "Derrote o Escorpião Faraó", tipo = "chefe", alvo = 3, meta = 1, premio = 1500 },
	{ texto = "Derrote o Mamute Ancestral", tipo = "chefe", alvo = 4, meta = 1, premio = 3000 },
	{ texto = "Evolua um pet para Supremo (nível 45)", tipo = "evoluir", alvo = 4, meta = 1, premio = 4000 },
	{ texto = "Derrote o Dragão de Magma", tipo = "chefe", alvo = 5, meta = 1, premio = 6000 },
	{ texto = "Derrote o Devorador de Mundos", tipo = "chefe", alvo = 6, meta = 1, premio = 15000 },
}

---------------------------------------------------------------- ARENA
Config.arena = {
	minimo = 2, maximo = 6, espera = 12, preparo = 3, duracao = 120, raio = 90,
	nivelIgualado = 40, -- todos os pets lutam como se tivessem este nível, para ser justo
	vidaExtra = 4, trofeusVitoria = 3, trofeusParticipacao = 1,
}

---------------------------------------------------------------- POSIÇÕES
function Config.centroMundo(indice: number): Vector3
	return Vector3.new((indice - 1) * 1200, 0, 0)
end
Config.CENTRO_ARENA = Vector3.new(0, 0, 2000)
function Config.nascimento(indice: number): Vector3
	return Config.centroMundo(indice) + Vector3.new(0, 0, 165)
end
function Config.posicaoChefe(indice: number): Vector3
	return Config.centroMundo(indice) + Vector3.new(0, 0, -130)
end
function Config.posicaoOvo(indice: number): Vector3
	return Config.centroMundo(indice) + Vector3.new(0, 0, 128)
end

return Config
