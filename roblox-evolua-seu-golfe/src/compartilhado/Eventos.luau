-- EVENTOS: um acontecimento especial a cada 5 minutos. O servidor sorteia e escreve tudo em um atributo do
-- workspace; todos os aparelhos leem o mesmo atributo e contam o tempo pelo relógio do servidor.
local Eventos = {}
Eventos.INTERVALO = 300 -- do começo de um até o começo do outro
Eventos.PRIMEIRO = 90 -- o primeiro vem logo, para quem acabou de entrar
Eventos.DURA = 75
Eventos.COISAS = 16 -- estrelas ou cristais que caem na pista de cada jogador

local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
-- dinheiro, treino e alvo multiplicam enquanto o evento dura; cai = o que cai na pista para pegar
Eventos.lista = {
	{ id = "estrelas", icone = "🌠", nome = "Chuva de Estrelas", texto = "Pegue as estrelas na sua pista: cada uma vale dinheiro!", curto = "Pegue as estrelas!", cor = cor(255, 214, 96), cor2 = cor(120, 150, 255), cai = "estrela" },
	{ id = "dourada", icone = "💰", nome = "Hora Dourada", texto = "Todos os buracos pagam o DOBRO!", curto = "Dinheiro x2", cor = cor(255, 196, 60), cor2 = cor(255, 240, 180), dinheiro = 2 },
	{ id = "turbo", icone = "💪", nome = "Treino Turbo", texto = "Cada levantada dá o DOBRO de força!", curto = "Força x2", cor = cor(255, 110, 70), cor2 = cor(255, 205, 90), treino = 2 },
	{ id = "gigante", icone = "⛳", nome = "Buraco Gigante", texto = "Os buracos ficaram enormes: aproveite para acertar!", curto = "Alvos maiores", cor = cor(96, 214, 120), cor2 = cor(200, 255, 170), alvo = 1.4 },
	{ id = "meteoros", icone = "☄️", nome = "Caça aos Meteoros", texto = "Corra até os cristais: cada um dá força!", curto = "Pegue os cristais!", cor = cor(178, 120, 255), cor2 = cor(255, 140, 80), cai = "cristal" },
	{ id = "festa", icone = "🎆", nome = "Noite de Festa", texto = "Fogos no céu! Dinheiro e força x1,5", curto = "Dinheiro e força x1,5", cor = cor(255, 110, 190), cor2 = cor(100, 210, 255), dinheiro = 1.5, treino = 1.5 },
} :: { any }
function Eventos.titulo(e: any): string -- em maiúsculas (upper não muda o ç)
	return (e.nome:upper():gsub("ç", "Ç"))
end
function Eventos.achar(id: any): any
	for _, e in Eventos.lista do
		if e.id == id then
			return e
		end
	end
	return nil
end

local lido, guardado = "", nil :: any
-- { info, inicio, fim, semente } do último evento sorteado, mesmo que já tenha acabado
function Eventos.ultimo(): any
	local s = workspace:GetAttribute("Evento") :: string?
	if s and s ~= lido then
		local p = string.split(s, "|")
		lido, guardado = s, { info = Eventos.achar(p[1]), inicio = tonumber(p[2]) or 0, fim = tonumber(p[3]) or 0, semente = tonumber(p[4]) or 1 }
	end
	return guardado
end
-- o que está acontecendo agora; folga = segundos a mais, para a tacada que saiu no finzinho
function Eventos.agora(folga: number?): any
	local e = Eventos.ultimo()
	local t = workspace:GetServerTimeNow()
	return if e and e.info and t >= e.inicio and t < e.fim + (folga or 0) then e else nil
end
function Eventos.faltam(): number -- segundos até o próximo
	return math.max(0, ((workspace:GetAttribute("EventoProximo") or 0) :: number) - workspace:GetServerTimeNow())
end

-- quando e onde cai a coisa número k: a conta é a mesma no servidor e no aparelho
local function sorte(n: number): number
	return math.sin(n * 127.1 + 311.7) * 43758.5453 % 1
end
function Eventos.coisa(semente: number, vaga: number, k: number, longe: number): (Vector3, number)
	local n = semente * 7.3 + vaga * 31 + k
	return Vector3.new((sorte(n) - 0.5) * 36, 0, -14 - sorte(n + 0.5) * math.min(longe * 0.8, 96)), 4 + (k - 1) * 3.7
end

return Eventos
