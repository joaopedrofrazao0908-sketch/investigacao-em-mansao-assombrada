-- LOJA COM ROBUX: o que está à venda e o número (ID) de cada passe.
--
-- COMO LIGAR AS VENDAS: em create.roblox.com, abra o jogo > Monetização > Passes, crie um passe para cada item
-- abaixo, ligue "Item à venda", escolha o preço e copie o ID do passe para cá, no lugar do 0.
-- Enquanto o número for 0, o item aparece como "EM BREVE" e ninguém consegue comprar (no Studio dá para testar de graça).
local Loja = {}
local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

Loja.IDS = {
	forca2 = 0, -- Força x2
	taco2 = 0, -- Taco Forte x2
	dragao = 0, -- skin Imperador Dragão
	diamante = 0, -- skin Diamante Rosa
	samurai = 0, -- skin Samurai
	cyber = 0, -- skin Cyber Neon
}

-- "preco" é só a sugestão; na loja aparece o preço de verdade, o que estiver no site do Roblox
Loja.vantagens = {
	{ id = "forca2", icone = "💪", nome = "FORÇA x2", texto = "Cada levantada de halter dá o DOBRO de força, para sempre!", preco = 149, cor = cor(150, 70, 255) },
	{ id = "taco2", icone = "🏌️", nome = "TACO FORTE x2", texto = "O dobro de poder em qualquer taco: a bola vai uns 9% mais longe, para sempre!", preco = 99, cor = cor(255, 120, 40) },
}

-- skins mudam só a aparência do taco; no jogo o número delas é PRIMEIRA + a posição na lista
Loja.PRIMEIRA = 100
Loja.skins = {
	{ id = "dragao", nome = "Imperador Dragão", preco = 199, elemento = "imperador", forma = "driver", cor = cor(40, 150, 110), aura = cor(90, 255, 180) },
	{ id = "diamante", nome = "Diamante Rosa", preco = 149, elemento = "diamanterosa", forma = "driver", cor = cor(255, 150, 205), aura = cor(255, 140, 215) },
	{ id = "samurai", nome = "Samurai", preco = 149, elemento = "samurai", forma = "ferro", cor = cor(176, 28, 34), aura = cor(255, 70, 60) },
	{ id = "cyber", nome = "Cyber Neon", preco = 99, elemento = "cyber", forma = "putter", cor = cor(46, 50, 70), aura = cor(60, 240, 255) },
} :: { any }
for _, s in Loja.skins do
	s.cabeca, s.cabo, s.detalhe, s.brilho = s.cor, s.cor, s.aura, s.aura
end

function Loja.skin(n: number): any
	return Loja.skins[n - Loja.PRIMEIRA]
end

return Loja
