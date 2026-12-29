-- PETS: todas as espécies, raridades, elementos, formas e ovos do jogo.
local Pets = {}

local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

Pets.TIME = 3 -- quantos pets lutam juntos
Pets.MOCHILA = 40
Pets.NIVEL_MAXIMO = 100
Pets.FORMA_MONTAR = 3 -- a partir de Adulto dá para montar
Pets.FORCA_DOURADO = 1.5 -- 3 pets iguais viram 1 dourado

Pets.ordemRaridades = { "comum", "raro", "epico", "lendario" }
Pets.raridades = {
	comum = { nome = "Comum", cor = cor(190, 200, 210), forca = 1, chance = 50 },
	raro = { nome = "Raro", cor = cor(70, 160, 255), forca = 1.25, chance = 30 },
	epico = { nome = "Épico", cor = cor(185, 85, 255), forca = 1.6, chance = 15 },
	lendario = { nome = "Lendário", cor = cor(255, 185, 40), forca = 2.2, chance = 5 },
}

-- As 4 formas de todo pet
Pets.formas = {
	{ nome = "Filhote", nivel = 1, escala = 0.62, forca = 1 },
	{ nome = "Jovem", nivel = 10, escala = 1, forca = 1.35 },
	{ nome = "Adulto", nivel = 25, escala = 1.6, forca = 1.8 },
	{ nome = "Supremo", nivel = 45, escala = 2.5, forca = 2.5 },
}

Pets.elementos = {
	natureza = { nome = "Natureza", cor = cor(110, 235, 90), efeito = "Golpes curam o time" },
	fogo = { nome = "Fogo", cor = cor(255, 120, 30), efeito = "Golpes queimam" },
	gelo = { nome = "Gelo", cor = cor(110, 220, 255), efeito = "Golpes deixam lento" },
	trevas = { nome = "Trevas", cor = cor(190, 80, 255), efeito = "Mais dano em inimigos feridos" },
	luz = { nome = "Luz", cor = cor(255, 225, 90), efeito = "Chance de golpe crítico" },
}

-- Habilidade especial de cada tipo de corpo (libera na forma Jovem)
Pets.habilidades = {
	quadrupede = { nome = "Investida Brutal", recarga = 8, dano = 5, raio = 7, atordoa = 1.2 },
	dragao = { nome = "Sopro Devastador", recarga = 10, dano = 6, raio = 5, projetil = true },
	ave = { nome = "Chuva de Penas", recarga = 9, dano = 1.6, raio = 16, golpes = 4 },
	serpente = { nome = "Bote Venenoso", recarga = 9, dano = 3, raio = 5, veneno = 6 },
	aranha = { nome = "Teia Gigante", recarga = 11, dano = 3, raio = 18, atordoa = 2.5 },
	tartaruga = { nome = "Casco Protetor", recarga = 16, dano = 0, raio = 0, escudo = 4, cura = 0.4 },
	peixe = { nome = "Tsunami", recarga = 11, dano = 4, raio = 20, lento = 4 },
	dino = { nome = "Terremoto", recarga = 12, dano = 4.5, raio = 18, atordoa = 1.5 },
	primata = { nome = "Fúria Selvagem", recarga = 10, dano = 1.8, raio = 8, golpes = 5 },
}

Pets.especies = {} :: { [string]: any }
Pets.ordem = {} :: { string }
local function especie(id: string, nome: string, raridade: string, elemento: string, corpo: string, visual: any)
	Pets.especies[id] = { id = id, nome = nome, raridade = raridade, elemento = elemento, corpo = corpo, visual = visual }
	table.insert(Pets.ordem, id)
end

-- Iniciais ---------------------------------------------------------------------
especie("dragonete", "Dragãozinho", "comum", "fogo", "dragao", { cor = cor(255, 130, 60), barriga = cor(255, 225, 150), detalhe = cor(255, 235, 190), asa = cor(255, 190, 70) })
especie("gato", "Gato", "comum", "luz", "quadrupede", { cor = cor(245, 165, 75), barriga = cor(255, 240, 215), detalhe = cor(200, 105, 40), orelha = "ponta", cauda = "longa", listras = true })
especie("cachorro", "Cachorro", "comum", "natureza", "quadrupede", { cor = cor(190, 125, 70), barriga = cor(250, 230, 200), detalhe = cor(110, 65, 40), orelha = "caida", cauda = "curta", focinho = 0.55, manchas = true })
Pets.iniciais = { "dragonete", "gato", "cachorro" }
-- 1: Pântano -------------------------------------------------------------------
especie("coelho", "Coelho", "comum", "natureza", "quadrupede", { cor = cor(240, 235, 240), barriga = cor(255, 255, 255), detalhe = cor(255, 165, 190), orelha = "longa", cauda = "pompom", focinho = 0.2, pernas = 0.55 })
especie("pinguim", "Pinguim", "raro", "gelo", "ave", { cor = cor(45, 55, 80), barriga = cor(250, 250, 255), detalhe = cor(255, 170, 40), asa = cor(35, 45, 70), nadadeira = true })
especie("tartaruga", "Tartaruga", "epico", "natureza", "tartaruga", { cor = cor(130, 200, 95), barriga = cor(235, 225, 160), detalhe = cor(95, 70, 45), casco = cor(70, 130, 75) })
especie("dragaoselva", "Dragão da Selva", "lendario", "natureza", "dragao", { cor = cor(50, 185, 85), barriga = cor(215, 245, 140), detalhe = cor(245, 225, 160), asa = cor(150, 230, 70) })
-- 2: Floresta ------------------------------------------------------------------
especie("raposa", "Raposa", "comum", "fogo", "quadrupede", { cor = cor(240, 115, 40), barriga = cor(255, 245, 235), detalhe = cor(60, 40, 40), orelha = "ponta", cauda = "fofa", focinho = 0.55, meias = true })
especie("lobo", "Lobo", "raro", "trevas", "quadrupede", { cor = cor(105, 115, 135), barriga = cor(225, 230, 240), detalhe = cor(55, 60, 80), orelha = "ponta", cauda = "fofa", focinho = 0.65, juba = 0.5 })
especie("aranha", "Aranha", "epico", "trevas", "aranha", { cor = cor(75, 45, 105), barriga = cor(150, 60, 200), detalhe = cor(255, 70, 130) })
especie("gorila", "Gorila Ancestral", "lendario", "natureza", "primata", { cor = cor(70, 75, 85), barriga = cor(150, 145, 150), detalhe = cor(95, 175, 85) })
-- 3: Deserto -------------------------------------------------------------------
especie("naja", "Naja", "comum", "natureza", "serpente", { cor = cor(215, 175, 70), barriga = cor(255, 240, 180), detalhe = cor(130, 70, 40), capelo = true })
especie("escorpiao", "Escorpião", "raro", "trevas", "aranha", { cor = cor(200, 110, 45), barriga = cor(240, 175, 90), detalhe = cor(110, 45, 30), ferrao = true })
especie("leao", "Leão", "epico", "luz", "quadrupede", { cor = cor(235, 180, 85), barriga = cor(255, 235, 190), detalhe = cor(150, 75, 30), orelha = "redonda", cauda = "tufo", focinho = 0.45, juba = 1 })
especie("trex", "Tiranossauro", "lendario", "fogo", "dino", { cor = cor(165, 85, 60), barriga = cor(245, 210, 160), detalhe = cor(90, 40, 40) })
-- 4: Tundra --------------------------------------------------------------------
especie("coruja", "Coruja das Neves", "comum", "gelo", "ave", { cor = cor(235, 240, 250), barriga = cor(255, 255, 255), detalhe = cor(255, 190, 60), asa = cor(190, 205, 230), coruja = true })
especie("ursopolar", "Urso Polar", "raro", "gelo", "quadrupede", { cor = cor(240, 245, 250), barriga = cor(255, 255, 255), detalhe = cor(150, 185, 215), orelha = "redonda", cauda = "pompom", focinho = 0.45, gordo = 1.25 })
especie("tigre", "Tigre Dente-de-Sabre", "epico", "gelo", "quadrupede", { cor = cor(150, 195, 230), barriga = cor(245, 250, 255), detalhe = cor(35, 60, 110), orelha = "redonda", cauda = "longa", focinho = 0.45, listras = true, sabre = true })
especie("dragaogelo", "Dragão de Gelo", "lendario", "gelo", "dragao", { cor = cor(70, 150, 240), barriga = cor(215, 245, 255), detalhe = cor(235, 250, 255), asa = cor(150, 225, 255) })
-- 5: Vulcão --------------------------------------------------------------------
especie("touro", "Touro de Lava", "comum", "fogo", "quadrupede", { cor = cor(95, 55, 55), barriga = cor(200, 90, 50), detalhe = cor(255, 130, 40), orelha = "caida", cauda = "tufo", focinho = 0.5, gordo = 1.15, touro = true })
especie("serpentefogo", "Serpente de Magma", "raro", "fogo", "serpente", { cor = cor(190, 45, 35), barriga = cor(255, 190, 70), detalhe = cor(70, 25, 30), chifres = true })
especie("fenix", "Fênix", "epico", "fogo", "ave", { cor = cor(255, 95, 35), barriga = cor(255, 200, 70), detalhe = cor(255, 230, 110), asa = cor(255, 60, 40), crista = true, voa = true })
especie("dragaofogo", "Dragão Infernal", "lendario", "fogo", "dragao", { cor = cor(200, 35, 40), barriga = cor(255, 165, 60), detalhe = cor(60, 25, 35), asa = cor(255, 110, 30) })
-- 6: Abismo --------------------------------------------------------------------
especie("tubarao", "Tubarão Estelar", "comum", "trevas", "peixe", { cor = cor(65, 80, 165), barriga = cor(200, 215, 255), detalhe = cor(120, 230, 255) })
especie("unicornio", "Unicórnio Cósmico", "raro", "luz", "quadrupede", { cor = cor(250, 245, 255), barriga = cor(255, 255, 255), detalhe = cor(255, 120, 210), orelha = "ponta", cauda = "crina", focinho = 0.6, pernas = 1.2, unicornio = true })
especie("elefante", "Elefante Celestial", "epico", "luz", "quadrupede", { cor = cor(145, 150, 205), barriga = cor(205, 205, 245), detalhe = cor(255, 215, 100), orelha = "grande", cauda = "tufo", focinho = 0.1, gordo = 1.4, elefante = true })
especie("dragaocosmico", "Dragão Cósmico", "lendario", "trevas", "dragao", { cor = cor(75, 40, 150), barriga = cor(255, 130, 230), detalhe = cor(255, 220, 120), asa = cor(110, 235, 255) })

-- Um ovo por mundo. "nivel" = nível em que o pet nasce (para já ajudar naquele mundo)
Pets.ovos = {
	{ nome = "Ovo do Pântano", preco = 25, nivel = 1, cor = cor(130, 220, 100), pinta = cor(60, 150, 70), pets = { "coelho", "pinguim", "tartaruga", "dragaoselva" } },
	{ nome = "Ovo da Floresta", preco = 220, nivel = 8, cor = cor(150, 105, 70), pinta = cor(90, 190, 90), pets = { "raposa", "lobo", "aranha", "gorila" } },
	{ nome = "Ovo do Deserto", preco = 800, nivel = 16, cor = cor(245, 205, 110), pinta = cor(200, 110, 50), pets = { "naja", "escorpiao", "leao", "trex" } },
	{ nome = "Ovo de Gelo", preco = 1800, nivel = 28, cor = cor(170, 230, 255), pinta = cor(80, 150, 240), pets = { "coruja", "ursopolar", "tigre", "dragaogelo" } },
	{ nome = "Ovo de Magma", preco = 3400, nivel = 42, cor = cor(90, 45, 50), pinta = cor(255, 120, 30), pets = { "touro", "serpentefogo", "fenix", "dragaofogo" } },
	{ nome = "Ovo Cósmico", preco = 6000, nivel = 58, cor = cor(75, 45, 140), pinta = cor(120, 235, 255), pets = { "tubarao", "unicornio", "elefante", "dragaocosmico" } },
}

return Pets
