-- SOM: efeitos baixinhos e uma musiquinha calma, tocada nota por nota. Mude os volumes aqui!
local Som = {}
Som.VOLUME_MUSICA = 0.3
Som.VOLUME_EFEITOS = 0.45
Som.modo = 1 -- 1 = tudo, 2 = sem música, 3 = mudo
Som.nomes = { "Som: LIGADO", "Sem música", "Som: MUDO" }

local SINO = "rbxasset://sounds/electronicpingshort.wav"
local ARQUIVOS = {
	tacada = { "rbxasset://sounds/swordslash.wav", 0.4 }, erro = { "rbxasset://sounds/collide.wav", 0.25 },
	treino = { "rbxasset://sounds/swordlunge.wav", 0.07 }, trava = { SINO, 0.25 },
}
local pasta = Instance.new("Folder")
pasta.Name = "Sons"
pasta.Parent = workspace
local function grupo(nome: string, volume: number): SoundGroup
	local g = Instance.new("SoundGroup")
	g.Name, g.Volume = nome, volume
	g.Parent = pasta
	return g
end
local gMusica, gEfeitos = grupo("Musica", Som.VOLUME_MUSICA), grupo("Efeitos", Som.VOLUME_EFEITOS)

-- poucas caixas de som, usadas em rodízio
local function rodizio(g: SoundGroup, quantas: number): (string, number, number) -> ()
	local caixas: { Sound } = {}
	for k = 1, quantas do
		local s = Instance.new("Sound")
		s.SoundGroup = g
		s.Parent = pasta
		caixas[k] = s
	end
	local vez = 0
	return function(id, volume, tom)
		vez = vez % quantas + 1
		local s = caixas[vez]
		s.SoundId, s.Volume, s.PlaybackSpeed = id, volume, tom
		s.TimePosition = 0
		s:Play()
	end
end
local nota, efeito = rodizio(gMusica, 8), rodizio(gEfeitos, 6)
local function tom(semitons: number): number
	return 2 ^ (semitons / 12)
end

function Som.tocar(nome: string)
	if nome == "buraco" or nome == "nivel" then -- subidinha alegre no lugar da fanfarra
		task.spawn(function()
			for _, n in if nome == "buraco" then { 0, 4, 7, 12 } else { 7, 12 } do
				efeito(SINO, 0.22, tom(n))
				task.wait(0.09)
			end
		end)
		return
	end
	efeito(ARQUIVOS[nome][1], ARQUIVOS[nome][2], 0.95 + math.random() * 0.1)
end

function Som.trocar(): string
	Som.modo = Som.modo % 3 + 1
	gMusica.Volume = if Som.modo == 1 then Som.VOLUME_MUSICA else 0
	gEfeitos.Volume = if Som.modo <= 2 then Som.VOLUME_EFEITOS else 0
	return Som.nomes[Som.modo]
end

-- quatro acordes calmos; "false" é silêncio
local ACORDES = { { -12, 0, 4, 7 }, { -15, -3, 0, 4 }, { -19, -7, -3, 0 }, { -17, -5, -1, 2 } }
local MELODIAS = {
	{ 12, false, 7, false, 9, 7, false, false }, { 4, false, 7, false, 9, false, false, false },
	{ 12, false, 9, false, 7, false, 4, false }, { 7, false, 2, false, 4, false, false, false },
}
function Som.iniciar()
	task.spawn(function()
		local passo = 0
		while true do
			if Som.modo == 1 then
				local compasso, t = math.floor(passo / 8) % 4 + 1, passo % 8 + 1
				if t % 2 == 1 then
					nota(SINO, 0.13, tom(ACORDES[compasso][(t + 1) / 2]))
				end
				local n = MELODIAS[compasso][t]
				-- a melodia descansa de vez em quando para não enjoar
				if n and math.floor(passo / 32) % 3 ~= 2 then
					nota(SINO, 0.17, tom(n))
				end
			end
			passo += 1
			task.wait(0.3)
		end
	end)
end

return Som
