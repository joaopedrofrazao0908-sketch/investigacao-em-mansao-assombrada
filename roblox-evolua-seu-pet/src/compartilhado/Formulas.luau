-- FÓRMULAS: contas puras de progresso e combate (testadas em testes/).
-- Pet salvo = { u = número único, e = espécie, n = nível, x = xp, f = forma, d = dourado }
local Config = require(script.Parent.Config)
local Pets = require(script.Parent.Pets)
local Formulas = {}

function Formulas.forca(pet: any): number
	local e = Pets.especies[pet.e]
	return Pets.raridades[e.raridade].forca * Pets.formas[pet.f].forca * (if pet.d then Pets.FORCA_DOURADO else 1)
end
function Formulas.vidaPet(pet: any): number
	return math.floor((90 + 14 * pet.n) * Formulas.forca(pet))
end
function Formulas.danoPet(pet: any): number
	return (6 + 2 * pet.n) * Formulas.forca(pet)
end
function Formulas.poder(pet: any): number
	return math.floor(Formulas.danoPet(pet) * 3 + Formulas.vidaPet(pet) / 5)
end
-- Na arena o nível é igualado; raridade e forma ainda ajudam, mas pouco.
function Formulas.vidaArena(pet: any): number
	return math.floor((90 + 14 * Config.arena.nivelIgualado) * Formulas.forca(pet) ^ 0.25 * Config.arena.vidaExtra)
end
function Formulas.danoArena(pet: any): number
	return (6 + 2 * Config.arena.nivelIgualado) * Formulas.forca(pet) ^ 0.25
end

function Formulas.vidaInimigo(nivel: number, chefe: boolean?): number
	return math.floor((25 + 10 * nivel) * (1 + nivel / 26) * (1 + math.min(nivel, 10) / 6) * (if chefe then 14 else 1))
end
function Formulas.danoInimigo(nivel: number, chefe: boolean?): number
	return (4 + 1.5 * nivel) * (1 + nivel / 45) * (if chefe then 1.7 else 1)
end
function Formulas.xpInimigo(nivel: number, chefe: boolean?): number
	return (8 + 4 * nivel) * (if chefe then 15 else 1)
end
function Formulas.moedasInimigo(nivel: number, chefe: boolean?): number
	return math.floor((3 + 1.4 * nivel) * (if chefe then 15 else 1))
end
function Formulas.xpProximo(nivel: number): number
	return math.floor((8 + 4 * nivel) * (4 + 0.25 * nivel))
end
-- Inimigos muito mais fracos que o pet rendem pouca XP.
function Formulas.xpRecebida(nivelPet: number, nivelInimigo: number, chefe: boolean?): number
	local xp = Formulas.xpInimigo(nivelInimigo, chefe)
	if nivelPet > nivelInimigo + 12 then
		xp *= 0.25
	end
	return math.max(1, math.floor(xp))
end
function Formulas.somarXp(nivel: number, xp: number, ganho: number): (number, number)
	xp += ganho
	while nivel < Pets.NIVEL_MAXIMO and xp >= Formulas.xpProximo(nivel) do
		xp -= Formulas.xpProximo(nivel)
		nivel += 1
	end
	return nivel, if nivel >= Pets.NIVEL_MAXIMO then 0 else xp
end

function Formulas.podeEvoluir(pet: any): boolean
	local proxima = Pets.formas[pet.f + 1]
	return proxima ~= nil and pet.n >= proxima.nivel
end
function Formulas.podeMontar(pet: any): boolean
	return pet.f >= Pets.FORMA_MONTAR
end
function Formulas.precoVenda(pet: any): number
	local e = Pets.especies[pet.e]
	return math.floor((5 + 2 * pet.n) * Pets.raridades[e.raridade].forca * (if pet.d then 3 else 1))
end

-- Os 2 pets que seriam gastos para deixar "pet" dourado (nunca os do time)
function Formulas.paraFundir(pet: any, pets: { any }, time_: { number }): { any }?
	if pet.d then
		return nil
	end
	local iguais = {}
	for _, p in pets do
		if p.u ~= pet.u and p.e == pet.e and not p.d and not table.find(time_, p.u) then
			table.insert(iguais, p)
		end
	end
	if #iguais < 2 then
		return nil
	end
	table.sort(iguais, function(a, b)
		return if a.n ~= b.n then a.n < b.n else a.u < b.u
	end)
	return { iguais[1], iguais[2] }
end

-- sorteio entre 0 e 1 -> espécie do ovo
function Formulas.sortearOvo(ovo: any, sorteio: number): string
	local alvo = sorteio * 100
	for _, id in ovo.pets do
		alvo -= Pets.raridades[Pets.especies[id].raridade].chance
		if alvo < 0 then
			return id
		end
	end
	return ovo.pets[1]
end

function Formulas.mundoLiberado(indice: number, chefes: { [string]: boolean }): boolean
	return Config.mundos[indice] ~= nil and (indice == 1 or chefes[tostring(indice - 1)] == true)
end

return Formulas
