-- FÓRMULAS: contas puras de progresso e combate (testadas em testes/).
local Config = require(script.Parent.Config)
local Formulas = {}

function Formulas.multiplicadorRenascer(renascimentos: number): number
	return 1 + renascimentos * Config.BONUS_RENASCER
end

function Formulas.vidaJogador(nivel: number, evolucao: any, renascimentos: number): number
	return math.floor((90 + 14 * nivel) * evolucao.vida * Formulas.multiplicadorRenascer(renascimentos))
end

function Formulas.danoJogador(nivel: number, evolucao: any, renascimentos: number): number
	return (6 + 2 * nivel) * evolucao.dano * Formulas.multiplicadorRenascer(renascimentos)
end

-- Na arena o nível é igualado; evoluir ainda ajuda, mas pouco.
function Formulas.vidaArena(evolucao: any): number
	return math.floor((90 + 14 * Config.arena.nivelIgualado) * evolucao.vida ^ 0.25 * Config.arena.vidaExtra)
end
function Formulas.danoArena(evolucao: any): number
	return (6 + 2 * Config.arena.nivelIgualado) * evolucao.dano ^ 0.25
end

function Formulas.vidaInimigo(nivel: number, chefe: boolean?): number
	return math.floor((25 + 10 * nivel) * (1 + nivel / 45) * (chefe and 16 or 1))
end
function Formulas.danoInimigo(nivel: number, chefe: boolean?): number
	return (4 + 1.1 * nivel) * (1 + nivel / 90) * (chefe and 1.5 or 1)
end

function Formulas.xpInimigo(nivel: number, chefe: boolean?): number
	return (8 + 4 * nivel) * (chefe and 15 or 1)
end
function Formulas.xpProximo(nivel: number): number
	return math.floor((8 + 4 * nivel) * (4 + 0.25 * nivel))
end
-- Inimigos muito mais fracos que você rendem pouca XP.
function Formulas.xpRecebida(nivelJogador: number, nivelInimigo: number, chefe: boolean?, renascimentos: number): number
	local xp = Formulas.xpInimigo(nivelInimigo, chefe) * Formulas.multiplicadorRenascer(renascimentos)
	if nivelJogador > nivelInimigo + 12 then
		xp *= 0.25
	end
	return math.max(1, math.floor(xp))
end

function Formulas.somarXp(nivel: number, xp: number, ganho: number): (number, number)
	xp += ganho
	while nivel < Config.NIVEL_MAXIMO and xp >= Formulas.xpProximo(nivel) do
		xp -= Formulas.xpProximo(nivel)
		nivel += 1
	end
	if nivel >= Config.NIVEL_MAXIMO then
		xp = 0
	end
	return nivel, xp
end

-- Próximas formas possíveis (3 opções quando chega a hora de escolher a linhagem)
function Formulas.proximasEvolucoes(id: string): { any }
	local atual = Config.evolucoes[id]
	local opcoes = {}
	for _, outroId in Config.ordemEvolucoes do
		local e = Config.evolucoes[outroId]
		if e.estagio == atual.estagio + 1 and (atual.linhagem == nil or e.linhagem == atual.linhagem) then
			table.insert(opcoes, e)
		end
	end
	return opcoes
end

function Formulas.podeEvoluir(idAtual: string, idNovo: string, nivel: number): boolean
	for _, e in Formulas.proximasEvolucoes(idAtual) do
		if e.id == idNovo then
			return nivel >= e.nivel
		end
	end
	return false
end

function Formulas.mundoLiberado(indice: number, nivel: number, chefes: { [string]: boolean }): boolean
	local mundo = Config.mundos[indice]
	if not mundo then
		return false
	end
	return indice == 1 or (nivel >= mundo.nivel and chefes[tostring(indice - 1)] == true)
end

function Formulas.podeRenascer(nivel: number, chefes: { [string]: boolean }): boolean
	return nivel >= Config.NIVEL_RENASCER and chefes[tostring(#Config.mundos)] == true
end

function Formulas.nomeHabilidade(id: string, evolucao: any): string
	local l = evolucao.linhagem and Config.linhagens[evolucao.linhagem]
	return l and l.habilidades[id] or Config.habilidades[id].nome
end

return Formulas
