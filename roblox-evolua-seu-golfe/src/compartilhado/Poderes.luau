-- PODERES DO DONO: só funcionam para quem criou o jogo (o servidor confere em servidor/Dono.luau).
-- Os poderes não são salvos: ao desligar, o dinheiro, a força e os itens de verdade voltam.
-- Só fica o que foi comprado, ganho ou treinado enquanto eles estavam ligados.
local Config = require(script.Parent.Config)
local Loja = require(script.Parent.Loja)
local Poderes = {}

Poderes.INFINITO = 1e90 -- aparece como ∞ (veja Formulas.curto)
Poderes.VELOCIDADE = 80
Poderes.PULO = 30

Poderes.lista = {
	{ id = "voar", icone = "🕊️", nome = "VOAR", texto = "Ande para voar na direção da câmera. Espaço ou ▲ sobe, Ctrl ou ▼ desce." },
	{ id = "dinheiro", icone = "💰", nome = "DINHEIRO INFINITO", texto = "Compre e evolua tudo sem gastar nada." },
	{ id = "forca", icone = "💪", nome = "FORÇA INFINITA", texto = "Alcança qualquer buraco de qualquer bioma." },
	{ id = "tudo", icone = "🔓", nome = "TUDO LIBERADO", texto = "Todos os itens, biomas, melhorias e a loja inteira." },
	{ id = "mira", icone = "🎯", nome = "SEMPRE DOURADO", texto = "Toda tacada cai bem no meio do buraco dourado." },
	{ id = "velocidade", icone = "⚡", nome = "SUPER VELOCIDADE", texto = "Corre e voa muito mais rápido." },
	{ id = "pulo", icone = "🦘", nome = "PULO INFINITO", texto = "Pula alto e pode pular de novo no ar." },
	{ id = "treino", icone = "🏋️", nome = "TREINO LIVRE", texto = "Puxa os halteres em qualquer lugar do mapa." },
}
local existe = {}
for _, p in Poderes.lista do
	existe[p.id] = true
end
function Poderes.existe(id: any): boolean
	return type(id) == "string" and existe[id] == true
end

-- os dados como o jogo deve enxergar com os poderes ligados; "d" (o que é salvo) não muda
function Poderes.aplicar(d: any, ligados: { [string]: boolean }): any
	if not (ligados.dinheiro or ligados.forca or ligados.tudo) then
		return d
	end
	local v = table.clone(d)
	if ligados.dinheiro then
		v.dinheiro = Poderes.INFINITO
	end
	if ligados.forca then
		v.forca = Poderes.INFINITO
	end
	if ligados.tudo then
		v.taco, v.bola, v.halter = #Config.tacos, #Config.bolas, #Config.halteres
		v.liberado = math.max(d.liberado, #Config.biomas)
		v.melhorias, v.passes = {}, {}
		for id, m in Config.melhorias do
			v.melhorias[id] = m.maximo
		end
		for id in Loja.IDS do
			v.passes[id] = true
		end
	end
	return v
end

return Poderes
