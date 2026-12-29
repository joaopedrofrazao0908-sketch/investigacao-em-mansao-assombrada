-- OPÇÕES do jogador (tela Opções do menu). O servidor guarda só o número da escolha.
local Opcoes = {}
local SIM_NAO = { "Não", "Sim" }
Opcoes.lista = {
	{ id = "graficos", icone = "🖥️", nome = "Gráficos", niveis = { "Auto", "Leve", "Médio", "Bonito", "Ultra" }, padrao = 1 },
	{ id = "musica", icone = "🎵", nome = "Música", niveis = { "Sem", "Baixa", "Normal", "Alta" }, padrao = 3 },
	{ id = "efeitos", icone = "🔊", nome = "Sons do jogo", niveis = { "Sem", "Baixo", "Normal", "Alto" }, padrao = 3 },
	{ id = "tamanho", icone = "📐", nome = "Tamanho dos botões", niveis = { "Pequeno", "Normal", "Grande" }, padrao = 2 },
	{ id = "animacoes", icone = "✨", nome = "Animação dos itens", niveis = { "Leve", "Completa" }, padrao = 2 },
	{ id = "cenas", icone = "🎬", nome = "Ceninhas especiais", niveis = SIM_NAO, padrao = 2 },
	{ id = "tremor", icone = "📳", nome = "Câmera treme na tacada", niveis = SIM_NAO, padrao = 2 },
	{ id = "numeros", icone = "💪", nome = "Números do treino", niveis = SIM_NAO, padrao = 2 },
	{ id = "fps", icone = "⏱️", nome = "Mostrar FPS", niveis = SIM_NAO, padrao = 1 },
	{ id = "dicas", icone = "💡", nome = "Dicas no alto da tela", niveis = SIM_NAO, padrao = 2 },
}
Opcoes.VOLUME = { 0, 0.45, 1, 1.7 }
Opcoes.TAMANHO = { 0.86, 1, 1.15 }

-- escolha válida ou nil
function Opcoes.conferir(id: any, n: any): number?
	for _, o in Opcoes.lista do
		if o.id == id and type(n) == "number" and o.niveis[n] then
			return n
		end
	end
	return nil
end
function Opcoes.valor(escolhas: { [string]: number }?, id: string): number
	for _, o in Opcoes.lista do
		if o.id == id then
			return Opcoes.conferir(id, escolhas and escolhas[id]) or o.padrao
		end
	end
	error("opção desconhecida: " .. id)
end

return Opcoes
