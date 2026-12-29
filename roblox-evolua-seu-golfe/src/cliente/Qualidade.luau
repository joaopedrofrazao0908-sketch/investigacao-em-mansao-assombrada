-- QUALIDADE: mede os quadros por segundo e escolhe quanto detalhe este aparelho aguenta.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Qualidade = {}

-- alcance: até onde aparecem os detalhes; sombra: até onde as peças fazem sombra; mato: quanto capim;
-- ritmo: quadros por segundo das animações do cenário; luzes: lampiões que iluminam de verdade
Qualidade.NIVEIS = {
	{ nome = "Leve", alcance = 75, sombra = 0, mato = 0, vento = false, ritmo = 20, luzes = 0, efeitos = 0, particulas = 0.35, corpos = 60 },
	{ nome = "Médio", alcance = 115, sombra = 90, mato = 0.5, vento = false, ritmo = 30, luzes = 3, efeitos = 1, particulas = 0.7, corpos = 90 },
	{ nome = "Bonito", alcance = 175, sombra = 165, mato = 1, vento = true, ritmo = 30, luzes = 6, efeitos = 2, particulas = 1, corpos = 140 },
	{ nome = "Ultra", alcance = 270, sombra = 280, mato = 1, vento = true, ritmo = 60, luzes = 8, efeitos = 2, particulas = 1.3, corpos = 220 },
}
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
Qualidade.nivel = if celular then 2 else 3
Qualidade.fps = 60
Qualidade.auto = true
local MAXIMO = if celular then 3 else 4
local teto = MAXIMO

local ouvintes: { (any) -> () } = {}
function Qualidade.atual(): any
	return Qualidade.NIVEIS[Qualidade.nivel]
end
-- chama agora e toda vez que a qualidade mudar
function Qualidade.aoMudar(f: (any) -> ())
	table.insert(ouvintes, f)
	f(Qualidade.atual())
end
local function mudar(n: number)
	n = math.clamp(n, 1, #Qualidade.NIVEIS)
	if n ~= Qualidade.nivel then
		Qualidade.nivel = n
		for _, f in ouvintes do
			f(Qualidade.atual())
		end
	end
end

local ruins, bons, espera, desdeQueda = 0, 0, 10, 0
local antesDeCair: number? = nil
-- carregar um bioma engasga um pouco: não vale como medida
function Qualidade.pausar(segundos: number)
	espera = math.max(espera, segundos)
	ruins, bons = 0, 0
end
-- escolha da tela Opções: 1 = automático, 2 em diante = nível fixo
function Qualidade.escolher(n: number)
	Qualidade.auto = n == 1
	teto, antesDeCair = MAXIMO, nil
	Qualidade.pausar(3)
	if n > 1 then
		mudar(n - 1)
	end
end

-- recebe a medida de cada segundo
function Qualidade.medir(fps: number)
	Qualidade.fps = fps
	if espera > 0 then
		espera -= 1
		return
	end
	if not Qualidade.auto then
		return
	end
	desdeQueda += 1
	ruins = if fps < 44 then ruins + 1 else 0
	bons = if fps > 55 then bons + 1 else 0
	if ruins >= 3 and Qualidade.nivel > 1 then
		antesDeCair = antesDeCair or fps
		desdeQueda = 0
		teto = Qualidade.nivel - 1
		mudar(teto)
		Qualidade.pausar(2)
	elseif ruins >= 3 and antesDeCair and math.abs(fps - antesDeCair) < 3 then
		-- ficou leve e não mudou nada: o aparelho está travado em 30 (economia de bateria, por exemplo)
		Qualidade.auto = false
		mudar(2)
	elseif bons >= 12 and Qualidade.nivel < teto then
		mudar(Qualidade.nivel + 1)
		Qualidade.pausar(2)
	elseif desdeQueda > 120 and teto < MAXIMO then
		teto += 1 -- de vez em quando tenta de novo
		desdeQueda = 0
	end
end

function Qualidade.iniciar()
	local quadros, tempo, engasgo = 0, 0, false
	RunService.RenderStepped:Connect(function(dt)
		quadros += 1
		tempo += dt
		engasgo = engasgo or dt > 0.4 -- janela escondida ou carregando
		if tempo >= 1 then
			if not engasgo then
				Qualidade.medir(quadros / tempo)
			end
			quadros, tempo, engasgo = 0, 0, false
		end
	end)
end

return Qualidade
