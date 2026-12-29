-- FÓRMULAS: contas puras do jogo (testadas em testes/). "d" são os dados salvos do jogador.
local Config = require(script.Parent.Config)
local Formulas = {}

function Formulas.bonusRenascer(d: any): number
	return 1 + d.renascimentos * Config.BONUS_RENASCER
end
local function melhoria(d: any, id: string): number
	return 1 + d.melhorias[id] * Config.melhorias[id].valor
end

-- aparência escolhida na Coleção (só visual); sem escolha, mostra o item que você tem
function Formulas.visual(d: any, campo: string): number
	return d.visual and d.visual[campo] or d[campo]
end

function Formulas.poder(d: any): number
	return d.forca * Config.tacos[d.taco].poder * Config.bolas[d.bola].poder
end
-- distância máxima da tacada, em passos do Roblox
function Formulas.alcance(d: any): number
	return 58 * Formulas.poder(d) ^ 0.13
end
-- num bioma pequeno a barra de força não passa muito do fim do campo
function Formulas.alcanceNoBioma(d: any, i: number): number
	local b = Config.biomas[i]
	return math.min(Formulas.alcance(d), b.metros * 1.12) * b.escala
end
function Formulas.treino(d: any): number
	return math.max(1, math.floor(Config.halteres[d.halter].treino * melhoria(d, "treino") * Formulas.bonusRenascer(d)))
end
-- NÍVEL: sobe com a força; cada nível dá +1% de prêmio nos buracos
function Formulas.forcaPara(nivel: number): number
	return 10 + 75 * (1.2 ^ (nivel - 1) - 1)
end
function Formulas.nivel(d: any): number
	return math.max(1, math.floor(math.log((d.forca - 10) / 75 + 1) / math.log(1.2) + 1e-9) + 1)
end
function Formulas.premioBuraco(d: any, i: number, k: number): number
	local b = Config.biomas[i]
	return math.floor(b.premio * b.buracos[k].premio * Config.bolas[d.bola].dinheiro * melhoria(d, "dinheiro") * Formulas.bonusRenascer(d) * (1 + (Formulas.nivel(d) - 1) * 0.01))
end
function Formulas.premioErro(d: any, i: number): number
	return math.max(1, math.floor(Formulas.premioBuraco(d, i, 1) * 0.15))
end
function Formulas.renda(d: any): number
	return math.floor(Config.bolas[d.bola].renda * Formulas.bonusRenascer(d))
end
function Formulas.raioAlvo(d: any, i: number, k: number): number
	return Config.biomas[i].buracos[k].raio * melhoria(d, "alvo")
end
function Formulas.precoMelhoria(d: any, id: string): number?
	local m = Config.melhorias[id]
	local n = d.melhorias[id]
	return if n >= m.maximo then nil else math.floor(m.preco * m.cresce ^ n)
end
function Formulas.podeRenascer(d: any): boolean
	return d.liberado > #Config.biomas
end

-- direção central da mira: do lugar do jogador até o buraco do meio
function Formulas.direcao(i: number, vaga: number, graus: number): Vector3
	local d = Config.buraco(i, vaga, 2) - Config.tee(i, vaga)
	return CFrame.Angles(0, math.rad(-graus), 0):VectorToWorldSpace(Vector3.new(d.X, 0, d.Z).Unit)
end
function Formulas.queda(d: any, i: number, vaga: number, graus: number, forca: number): Vector3
	return Config.tee(i, vaga) + Formulas.direcao(i, vaga, graus) * Formulas.alcanceNoBioma(d, i) * math.max(0.08, forca)
end
-- qual buraco a bola acertou e se foi bem no meio
function Formulas.acerto(d: any, i: number, vaga: number, queda: Vector3): (number?, boolean)
	for k = 1, #Config.biomas[i].buracos do
		local raio = Formulas.raioAlvo(d, i, k)
		local longe = (Config.buraco(i, vaga, k) - queda).Magnitude
		if longe <= raio then
			return k, longe <= raio * 0.35
		end
	end
	return nil, false
end
function Formulas.duracaoVoo(distancia: number): number
	return math.min(3.1, 1.25 + distancia / 320) -- inclui o tempo do taco subir e descer
end

local SUFIXOS = { "", "K", "M", "B", "T", "Qa", "Qi" }
function Formulas.curto(n: number): string
	local i = 1
	while n >= 1000 and i < #SUFIXOS do
		n /= 1000
		i += 1
	end
	return if i == 1 then tostring(math.floor(n)) else (string.format(if n >= 100 then "%.0f" else "%.1f", n):gsub("%.0$", "")) .. SUFIXOS[i]
end

return Formulas
