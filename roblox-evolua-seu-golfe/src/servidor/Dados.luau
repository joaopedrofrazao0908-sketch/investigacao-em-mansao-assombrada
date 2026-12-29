-- DADOS: salva o progresso. Se o carregamento falhar, NÃO salva por cima (evita perder progresso).
local DataStoreService = game:GetService("DataStoreService")
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Loja = require(Compartilhado.Loja)
local Opcoes = require(Compartilhado.Opcoes)
local Dados = {}

local okStore, store = pcall(function()
	return DataStoreService:GetDataStore("EvoluaSeuGolfe_v1")
end)

local function novo(): any
	return { dinheiro = 0, forca = 10, taco = 1, bola = 1, halter = 1, melhorias = { treino = 0, alvo = 0, dinheiro = 0 }, liberado = 1, bioma = 1, buracos = 0, renascimentos = 0, visual = {}, tutorial = 0, passes = {}, opcoes = {} }
end
Dados.novo = novo

local function validar(salvo: any): any
	local d = novo()
	if type(salvo) ~= "table" then
		return d
	end
	local function inteiro(v: any, min: number, max: number, padrao: number): number
		return if type(v) == "number" and v == v then math.clamp(math.floor(v), min, max) else padrao
	end
	d.dinheiro = inteiro(salvo.dinheiro, 0, 1e27, 0)
	d.forca = inteiro(salvo.forca, 10, 1e24, 10)
	d.taco = inteiro(salvo.taco, 1, #Config.tacos, 1)
	d.bola = inteiro(salvo.bola, 1, #Config.bolas, 1)
	-- quem jogava antes dos halteres recebe um do mesmo nível do taco
	d.halter = inteiro(salvo.halter, 1, #Config.halteres, d.taco)
	d.liberado = inteiro(salvo.liberado, 1, #Config.biomas + 1, 1)
	d.bioma = inteiro(salvo.bioma, 1, math.min(d.liberado, #Config.biomas), 1)
	d.buracos = inteiro(salvo.buracos, 0, 1e12, 0)
	d.renascimentos = inteiro(salvo.renascimentos, 0, 1e6, 0)
	-- 0 = ainda não viu, 1 = já ganhou o presente, 2 = terminou (quem já jogava não precisa ver)
	d.tutorial = inteiro(salvo.tutorial, 0, 2, if d.buracos > 0 then 2 else 0)
	if type(salvo.melhorias) == "table" then
		for id, m in Config.melhorias do
			d.melhorias[id] = inteiro(salvo.melhorias[id], 0, m.maximo, 0)
		end
	end
	if type(salvo.opcoes) == "table" then
		for _, o in Opcoes.lista do
			d.opcoes[o.id] = Opcoes.conferir(o.id, salvo.opcoes[o.id])
		end
	end
	if type(salvo.visual) == "table" then
		for _, campo in { "taco", "bola", "halter" } do
			local n = inteiro(salvo.visual[campo], 0, d[campo], 0)
			d.visual[campo] = if n > 0 then n else nil
		end
		local skin = salvo.visual.taco -- só aparece depois que o Roblox confirma a compra
		if type(skin) == "number" and Loja.skin(skin) then
			d.visual.taco = skin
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
	copia.passes = nil -- as compras ficam guardadas no Roblox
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
