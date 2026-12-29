-- DADOS: salva o progresso. Se o carregamento falhar, NÃO salva por cima (evita perder progresso).
local DataStoreService = game:GetService("DataStoreService")
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Pets = require(Compartilhado.Pets)
local Dados = {}

local okStore, store = pcall(function()
	return DataStoreService:GetDataStore("EvoluaSeuPet_v1")
end)

local function novo(): any
	return { moedas = 0, pets = {}, time = {}, proximo = 1, chefes = {}, colecao = {}, trofeus = 0, mundo = 1, missao = 1, missaoFeito = 0, auto = true }
end

local function validar(salvo: any): any
	local d = novo()
	if type(salvo) ~= "table" then
		return d
	end
	local function inteiro(v: any, min: number, max: number, padrao: number): number
		return if type(v) == "number" and v == v then math.clamp(math.floor(v), min, max) else padrao
	end
	d.moedas = inteiro(salvo.moedas, 0, 1e12, 0)
	d.trofeus = inteiro(salvo.trofeus, 0, 1e9, 0)
	d.mundo = inteiro(salvo.mundo, 1, #Config.mundos, 1)
	d.missao = inteiro(salvo.missao, 1, #Config.missoes + 1, 1)
	d.missaoFeito = inteiro(salvo.missaoFeito, 0, 1e6, 0)
	d.auto = salvo.auto ~= false
	local usados = {}
	for _, p in if type(salvo.pets) == "table" then salvo.pets else {} do
		if type(p) == "table" and Pets.especies[p.e] and type(p.u) == "number" and not usados[p.u] then
			usados[p.u] = true
			table.insert(d.pets, {
				u = p.u, e = p.e, n = inteiro(p.n, 1, Pets.NIVEL_MAXIMO, 1), x = inteiro(p.x, 0, 1e9, 0),
				f = inteiro(p.f, 1, #Pets.formas, 1), d = p.d == true,
			})
			d.proximo = math.max(d.proximo, p.u + 1)
			d.colecao[p.e] = true
		end
	end
	for _, u in if type(salvo.time) == "table" then salvo.time else {} do
		if usados[u] and #d.time < Pets.TIME and not table.find(d.time, u) then
			table.insert(d.time, u)
		end
	end
	if type(salvo.chefes) == "table" then
		for i = 1, #Config.mundos do
			d.chefes[tostring(i)] = salvo.chefes[tostring(i)] == true or nil
		end
	end
	if type(salvo.colecao) == "table" then
		for id in Pets.especies do
			d.colecao[id] = d.colecao[id] or salvo.colecao[id] == true or nil
		end
	end
	return d
end

-- Devolve os dados e se é seguro salvar depois
function Dados.carregar(jogador: Player): (any, boolean)
	if not okStore then
		return novo(), false
	end
	for tentativa = 1, 3 do
		local ok, resultado = pcall(function()
			return (store :: any):GetAsync("jogador_" .. jogador.UserId)
		end)
		if ok then
			return validar(resultado), true
		end
		if game:GetService("RunService"):IsStudio() then
			break -- no Studio, sem acesso à API, joga sem salvar
		end
		warn("[Dados] falha ao carregar, tentativa " .. tentativa, resultado)
		task.wait(tentativa)
	end
	return novo(), false
end

local function copiar(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local c = {}
	for k, x in v do
		c[k] = copiar(x)
	end
	return c
end

function Dados.salvar(jogador: Player, dados: any, seguro: boolean)
	if not seguro then
		return
	end
	local copia = copiar(dados)
	for tentativa = 1, 3 do
		local ok, erro = pcall(function()
			(store :: any):UpdateAsync("jogador_" .. jogador.UserId, function()
				return copia
			end)
		end)
		if ok then
			return
		end
		warn("[Dados] falha ao salvar", erro)
		task.wait(tentativa)
	end
end

return Dados
