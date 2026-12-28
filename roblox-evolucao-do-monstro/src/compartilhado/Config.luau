-- CONFIG: todos os números e nomes do jogo ficam aqui. É o melhor lugar para personalizar!
local Config = {}

local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

Config.NIVEL_MAXIMO = 100
Config.NIVEL_RENASCER = 80
Config.BONUS_RENASCER = 0.25 -- +25% de vida, dano e XP por renascimento

export type Visual = {
	corpo: Color3, detalhe: Color3, brilho: Color3,
	pernas: number, emPe: boolean?, chifres: number?, asas: boolean?,
	cauda: number?, espinhos: number?, olhos: number?, coroa: boolean?, aura: boolean?,
	feroz: boolean?, -- boca aberta, presas, armadura e rachaduras brilhantes
}
export type Evolucao = {
	id: string, nome: string, estagio: number, nivel: number, linhagem: string?,
	escala: number, vida: number, dano: number, velocidade: number,
	descricao: string, visual: Visual,
}

---------------------------------------------------------------- LINHAGENS
Config.ordemLinhagens = { "fogo", "gelo", "sombra" }
Config.linhagens = {
	fogo = {
		nome = "Fogo", cor = cor(255, 110, 30), vida = 1, dano = 1.1, velocidade = 1,
		passiva = "Seus golpes queimam os inimigos.",
		habilidades = { disparo = "Sopro de Fogo", cataclismo = "Chuva de Meteoros" },
	},
	gelo = {
		nome = "Gelo", cor = cor(110, 210, 255), vida = 1.15, dano = 1, velocidade = 1,
		passiva = "Mais vida. Seus golpes deixam os inimigos lentos.",
		habilidades = { disparo = "Lança de Gelo", cataclismo = "Era Glacial" },
	},
	sombra = {
		nome = "Sombra", cor = cor(170, 80, 255), vida = 1, dano = 1, velocidade = 1.1,
		passiva = "Mais rápido. Seus golpes roubam vida.",
		habilidades = { disparo = "Esfera Sombria", cataclismo = "Eclipse Total" },
	},
}

---------------------------------------------------------------- EVOLUÇÕES
-- Multiplicadores de cada estágio (1 = gosma ... 8 = titã)
local estagios = {
	{ nivel = 1, escala = 0.8, vida = 1, dano = 1, velocidade = 18 },
	{ nivel = 5, escala = 1.15, vida = 1.15, dano = 1.15, velocidade = 20 },
	{ nivel = 10, escala = 1.6, vida = 1.35, dano = 1.35, velocidade = 22 },
	{ nivel = 18, escala = 2.2, vida = 1.6, dano = 1.6, velocidade = 24 },
	{ nivel = 28, escala = 2.9, vida = 1.9, dano = 1.9, velocidade = 26 },
	{ nivel = 40, escala = 3.7, vida = 2.25, dano = 2.25, velocidade = 28 },
	{ nivel = 55, escala = 4.7, vida = 2.7, dano = 2.7, velocidade = 30 },
	{ nivel = 75, escala = 6.2, vida = 3.5, dano = 3.5, velocidade = 34 },
}
Config.TOTAL_ESTAGIOS = #estagios

Config.evolucoes = {} :: { [string]: Evolucao }
Config.ordemEvolucoes = {} :: { string }

local function evolucao(id: string, nome: string, estagio: number, linhagem: string?, descricao: string, visual: Visual)
	local e = estagios[estagio]
	local l = linhagem and Config.linhagens[linhagem] or { vida = 1, dano = 1, velocidade = 1 }
	Config.evolucoes[id] = {
		id = id, nome = nome, estagio = estagio, nivel = e.nivel, linhagem = linhagem,
		escala = e.escala, vida = e.vida * l.vida, dano = e.dano * l.dano,
		velocidade = e.velocidade * l.velocidade, descricao = descricao, visual = visual,
	}
	table.insert(Config.ordemEvolucoes, id)
end

evolucao("gosma", "Gosminha", 1, nil, "Minúscula, mole e com muita fome.",
	{ corpo = cor(105, 230, 80), detalhe = cor(70, 160, 80), brilho = cor(200, 255, 170), pernas = 0, olhos = 2 })
evolucao("larva", "Larva Mordedora", 2, nil, "Ganhou perninhas e dentes.",
	{ corpo = cor(190, 230, 60), detalhe = cor(110, 80, 50), brilho = cor(255, 230, 120), pernas = 6, cauda = 2, chifres = 1, olhos = 2 })
evolucao("lagarto", "Lagarto Selvagem", 3, nil, "Rápido, espinhoso e pronto para escolher um caminho.",
	{ corpo = cor(40, 185, 110), detalhe = cor(230, 190, 90), brilho = cor(255, 220, 80), pernas = 4, cauda = 4, espinhos = 4, olhos = 2 })

local nomes = {
	fogo = { "Salamandra em Brasa", "Fera Vulcânica", "Dragão Infernal", "Senhor das Chamas" },
	gelo = { "Lobo Congelado", "Fera Glacial", "Dragão Polar", "Senhor do Inverno" },
	sombra = { "Espreitador", "Fera do Vazio", "Dragão Sombrio", "Senhor das Trevas" },
}
local corpos = {
	fogo = { cor(245, 95, 45), cor(230, 65, 40), cor(215, 40, 40), cor(170, 25, 35) },
	gelo = { cor(130, 215, 255), cor(75, 180, 255), cor(40, 135, 245), cor(35, 90, 215) },
	sombra = { cor(150, 95, 225), cor(125, 65, 210), cor(100, 45, 190), cor(75, 30, 155) },
}
for _, linhagem in Config.ordemLinhagens do
	local brilho = Config.linhagens[linhagem].cor
	local detalhe = brilho:Lerp(Color3.new(1, 1, 1), 0.35)
	evolucao(linhagem .. "1", nomes[linhagem][1], 4, linhagem, "O poder do seu elemento desperta.",
		{ corpo = corpos[linhagem][1], detalhe = detalhe, brilho = brilho, pernas = 4, cauda = 4, espinhos = 5, chifres = 2 })
	evolucao(linhagem .. "2", nomes[linhagem][2], 5, linhagem, "De pé, com garras e um rugido que paralisa.",
		{ corpo = corpos[linhagem][2], detalhe = detalhe, brilho = brilho, pernas = 2, emPe = true, cauda = 4, espinhos = 4, chifres = 2 })
	evolucao(linhagem .. "3", nomes[linhagem][3], 6, linhagem, "Abriu as asas. O chão treme quando pousa.",
		{ corpo = corpos[linhagem][3], detalhe = detalhe, brilho = brilho, pernas = 4, cauda = 6, espinhos = 6, chifres = 2, asas = true })
	evolucao(linhagem .. "4", nomes[linhagem][4], 7, linhagem, "Um monstro lendário, dono de um cataclismo.",
		{ corpo = corpos[linhagem][4], detalhe = detalhe, brilho = brilho, pernas = 2, emPe = true, cauda = 6, espinhos = 6, chifres = 4, asas = true, aura = true })
	evolucao(linhagem .. "5", "Titã Primordial " .. (linhagem == "sombra" and "da Sombra" or "do " .. Config.linhagens[linhagem].nome), 8, linhagem,
		"A forma final. Os mundos tremem diante de você.",
		{ corpo = corpos[linhagem][4]:Lerp(Color3.new(0, 0, 0), 0.3), detalhe = cor(255, 205, 60), brilho = brilho, pernas = 2, emPe = true, cauda = 7, espinhos = 8, chifres = 4, asas = true, olhos = 4, coroa = true, aura = true })
end

for _, e in Config.evolucoes do
	e.visual.feroz = e.estagio >= 5
end

---------------------------------------------------------------- HABILIDADES
-- dano = multiplicador do seu dano base; alcance e raio crescem com o tamanho da criatura
Config.ordemHabilidades = { "golpe", "investida", "pisao", "disparo", "rugido", "cataclismo" }
Config.habilidades = {
	golpe = { nome = "Mordida", tecla = "Clique", estagio = 1, recarga = 0.55, dano = 1, alcance = 5 },
	investida = { nome = "Investida", tecla = "Q", estagio = 2, recarga = 5, dano = 1.8, alcance = 26 },
	pisao = { nome = "Pisão", tecla = "E", estagio = 3, recarga = 8, dano = 2.2, alcance = 10 },
	disparo = { nome = "Disparo", tecla = "R", estagio = 4, recarga = 4, dano = 2.4, alcance = 80 },
	rugido = { nome = "Rugido", tecla = "F", estagio = 5, recarga = 16, dano = 0.5, alcance = 16 },
	cataclismo = { nome = "Cataclismo", tecla = "X", estagio = 7, recarga = 35, dano = 2.2, alcance = 34 },
}

---------------------------------------------------------------- MUNDOS
local function inimigo(nome: string, escala: number, visual: Visual)
	return { nome = nome, escala = escala, visual = visual }
end

Config.TAMANHO_MUNDO = 420
Config.INIMIGOS_POR_MUNDO = 14
Config.mundos = {
	{
		nome = "Pântano dos Pequeninos", nivel = 1, niveis = { 1, 8 }, enfeite = "cogumelo",
		chao = cor(95, 190, 75), material = Enum.Material.Grass, enfeiteCor = cor(240, 65, 75), ceu = cor(160, 215, 255), hora = 10, neblina = 0.28,
		inimigos = {
			inimigo("Mosquinha", 0.6, { corpo = cor(90, 90, 110), detalhe = cor(190, 220, 230), brilho = cor(255, 80, 80), pernas = 6, asas = true }),
			inimigo("Sapo Bolha", 0.9, { corpo = cor(90, 150, 200), detalhe = cor(60, 100, 160), brilho = cor(255, 230, 90), pernas = 4 }),
			inimigo("Besouro Casca", 1.1, { corpo = cor(120, 70, 50), detalhe = cor(70, 45, 40), brilho = cor(255, 160, 60), pernas = 6, chifres = 1, espinhos = 3 }),
		},
		chefe = { nome = "Rei Sapo Colossal", nivel = 10, escala = 4.5, visual = { corpo = cor(70, 140, 80), detalhe = cor(230, 200, 90), brilho = cor(255, 230, 80), pernas = 4, espinhos = 5, coroa = true } },
	},
	{
		nome = "Floresta Sombria", nivel = 10, niveis = { 10, 18 }, enfeite = "arvore",
		chao = cor(65, 135, 65), material = Enum.Material.LeafyGrass, enfeiteCor = cor(55, 165, 75), ceu = cor(105, 135, 130), hora = 17.6, neblina = 0.4,
		inimigos = {
			inimigo("Aranha Saltadora", 1.3, { corpo = cor(60, 50, 60), detalhe = cor(160, 50, 60), brilho = cor(255, 60, 60), pernas = 8, olhos = 4 }),
			inimigo("Lobo Espinhoso", 1.6, { corpo = cor(95, 95, 105), detalhe = cor(60, 60, 70), brilho = cor(255, 200, 60), pernas = 4, cauda = 3, espinhos = 4 }),
			inimigo("Ent Raivoso", 2, { corpo = cor(100, 70, 45), detalhe = cor(80, 140, 60), brilho = cor(170, 255, 90), pernas = 2, emPe = true, chifres = 4 }),
		},
		chefe = { nome = "Aranha-Rainha Tecelã", nivel = 20, escala = 5.5, visual = { corpo = cor(45, 30, 50), detalhe = cor(200, 50, 80), brilho = cor(255, 50, 90), pernas = 8, espinhos = 6, olhos = 4, coroa = true } },
	},
	{
		nome = "Deserto Escaldante", nivel = 19, niveis = { 19, 30 }, enfeite = "cacto",
		chao = cor(245, 205, 120), material = Enum.Material.Sand, enfeiteCor = cor(80, 180, 80), ceu = cor(250, 215, 160), hora = 13, neblina = 0.3,
		inimigos = {
			inimigo("Escorpião Dourado", 1.9, { corpo = cor(210, 150, 60), detalhe = cor(140, 80, 30), brilho = cor(255, 90, 50), pernas = 6, cauda = 6 }),
			inimigo("Lagarto de Areia", 2.2, { corpo = cor(200, 160, 110), detalhe = cor(150, 90, 60), brilho = cor(80, 230, 255), pernas = 4, cauda = 5, espinhos = 6 }),
			inimigo("Guardião de Pedra", 2.8, { corpo = cor(170, 135, 95), detalhe = cor(230, 190, 80), brilho = cor(80, 230, 255), pernas = 2, emPe = true, chifres = 2 }),
		},
		chefe = { nome = "Escorpião Faraó", nivel = 33, escala = 6.5, visual = { corpo = cor(150, 95, 35), detalhe = cor(255, 210, 80), brilho = cor(70, 230, 255), pernas = 8, cauda = 7, chifres = 2, coroa = true } },
	},
	{
		nome = "Tundra Congelada", nivel = 31, niveis = { 31, 45 }, enfeite = "cristal",
		chao = cor(225, 238, 248), material = Enum.Material.Snow, enfeiteCor = cor(130, 210, 255), ceu = cor(205, 230, 250), hora = 9, neblina = 0.42,
		inimigos = {
			inimigo("Raposa de Gelo", 2.3, { corpo = cor(215, 235, 250), detalhe = cor(120, 190, 235), brilho = cor(60, 170, 255), pernas = 4, cauda = 5 }),
			inimigo("Mamute Jovem", 3, { corpo = cor(125, 95, 80), detalhe = cor(240, 235, 215), brilho = cor(130, 220, 255), pernas = 4, chifres = 2 }),
			inimigo("Yeti", 3.5, { corpo = cor(235, 240, 245), detalhe = cor(95, 125, 165), brilho = cor(80, 190, 255), pernas = 2, emPe = true, chifres = 2 }),
		},
		chefe = { nome = "Yeti Ancestral", nivel = 48, escala = 7.5, visual = { corpo = cor(210, 225, 240), detalhe = cor(70, 120, 190), brilho = cor(80, 200, 255), pernas = 2, emPe = true, chifres = 4, espinhos = 6, coroa = true } },
	},
	{
		nome = "Vulcão Furioso", nivel = 46, niveis = { 46, 62 }, enfeite = "lava",
		chao = cor(92, 62, 62), material = Enum.Material.Basalt, enfeiteCor = cor(255, 100, 25), ceu = cor(150, 65, 45), hora = 18, neblina = 0.45,
		inimigos = {
			inimigo("Cão de Magma", 3, { corpo = cor(70, 40, 40), detalhe = cor(255, 130, 40), brilho = cor(255, 110, 20), pernas = 4, cauda = 3, espinhos = 5 }),
			inimigo("Morcego de Cinzas", 3.2, { corpo = cor(80, 70, 75), detalhe = cor(200, 60, 30), brilho = cor(255, 150, 40), pernas = 2, asas = true, chifres = 2 }),
			inimigo("Golem de Lava", 4, { corpo = cor(55, 40, 42), detalhe = cor(255, 90, 20), brilho = cor(255, 160, 40), pernas = 2, emPe = true, espinhos = 6 }),
		},
		chefe = { nome = "Dragão de Magma", nivel = 65, escala = 8.5, visual = { corpo = cor(95, 25, 22), detalhe = cor(255, 140, 40), brilho = cor(255, 120, 20), pernas = 4, cauda = 7, chifres = 4, espinhos = 8, asas = true, coroa = true } },
	},
	{
		nome = "Abismo Cósmico", nivel = 63, niveis = { 63, 78 }, enfeite = "obelisco",
		chao = cor(80, 60, 135), material = Enum.Material.Slate, enfeiteCor = cor(190, 90, 255), ceu = cor(50, 30, 95), hora = 0, neblina = 0.38,
		inimigos = {
			inimigo("Devorador Estelar", 3.8, { corpo = cor(45, 35, 85), detalhe = cor(110, 220, 255), brilho = cor(110, 230, 255), pernas = 6, olhos = 4, cauda = 4 }),
			inimigo("Serafim Caído", 4.3, { corpo = cor(90, 70, 130), detalhe = cor(255, 215, 110), brilho = cor(255, 110, 220), pernas = 2, emPe = true, asas = true }),
			inimigo("Colosso do Vazio", 5, { corpo = cor(25, 20, 45), detalhe = cor(150, 80, 255), brilho = cor(200, 90, 255), pernas = 2, emPe = true, chifres = 4, espinhos = 6 }),
		},
		chefe = { nome = "O Devorador de Mundos", nivel = 80, escala = 11, visual = { corpo = cor(18, 12, 32), detalhe = cor(255, 200, 80), brilho = cor(255, 60, 160), pernas = 2, emPe = true, cauda = 7, chifres = 4, espinhos = 8, olhos = 4, asas = true, coroa = true, aura = true } },
	},
}

for _, m in Config.mundos do
	(m.chefe.visual :: any).feroz = true
end

---------------------------------------------------------------- ARENA
Config.arena = {
	minimo = 2, maximo = 8, espera = 12, preparo = 3, duracao = 120, raio = 90,
	nivelIgualado = 40, -- todos lutam com as estatísticas deste nível, para ser justo
	vidaExtra = 3, trofeusVitoria = 3, trofeusParticipacao = 1,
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

return Config
