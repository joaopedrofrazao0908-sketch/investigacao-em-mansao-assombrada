-- FOTOS: desenha a foto de cada bioma no menu.
-- O arquivo do jogo não pode levar imagens prontas (elas teriam de ser enviadas ao Roblox),
-- então cada foto é guardada como texto (Foto1...Foto10) e pintada com faixas finas de degradê.
local Fotos = {}

local LINHAS, PEDACOS, AMOSTRAS = 96, 4, 64
Fotos.FAIXAS = LINHAS * PEDACOS

-- cada letra vale de 0 a 90. A barra invertida (92) não é usada, e o "]" (93) vira "!" (33):
-- a sequência "]" "]" ">" dentro de um script estraga o arquivo .rbxlx e o Studio não abre
local function valor(s: string, i: number): number
	local b = string.byte(s, i)
	if b == 33 then
		return 57
	end
	return if b > 92 then b - 36 else b - 35
end

function Fotos.montar(tela: CanvasGroup, bioma: number)
	local dados: string = require(script.Parent:WaitForChild("Foto" .. bioma)) :: any
	local i = 1
	for y = 0, LINHAS - 1 do
		for p = 0, PEDACOS - 1 do
			local n = valor(dados, i)
			i += 1
			local cores = table.create(n)
			for k = 1, n do
				local cor = ((valor(dados, i + 1) * 91 + valor(dados, i + 2)) * 91 + valor(dados, i + 3)) * 91 + valor(dados, i + 4)
				cores[k] = ColorSequenceKeypoint.new(valor(dados, i) / (AMOSTRAS - 1), Color3.fromRGB(cor // 65536, cor // 256 % 256, cor % 256))
				i += 5
			end
			local f = Instance.new("Frame")
			f.Name = "Faixa"
			f.BorderSizePixel = 0
			f.BackgroundColor3 = Color3.new(1, 1, 1)
			f.Position = UDim2.fromScale(p / PEDACOS, y / LINHAS)
			f.Size = UDim2.new(1 / PEDACOS, 1, 1 / LINHAS, 1) -- 1 ponto a mais, para não abrir frestas
			f.ZIndex = y + 1
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(cores)
			g.Parent = f
			f.Parent = tela
		end
	end
end

return Fotos
