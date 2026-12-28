-- DADOS: salva o progresso. Se o carregamento falhar, NÃO salva por cima (evita perder progresso).
local DataStoreService = game:GetService("DataStoreService")
local Config = require(game:GetService("ReplicatedStorage").Compartilhado.Config)
local Dados = {}

local okStore, store = pcall(function()
	return DataStoreService:GetDataStore("EvolucaoMonstro_v1")
end)

local function novo()
	return { nivel = 1, xp = 0, evolucao = "gosma", chefes = {}, trofeus = 0, renascimentos = 0, mundo = 1 }
end

local function validar(salvo: any)
	local d = novo()
	if type(salvo) ~= "table" then
		return d
	end
	local function inteiro(v: any, min: number, max: number, padrao: number): number
		return if type(v) == "number" and v == v then math.clamp(math.floor(v), min, max) else padrao
	end
	d.nivel = inteiro(salvo.nivel, 1, Config.NIVEL_MAXIMO, 1)
	d.xp = inteiro(salvo.xp, 0, 1e9, 0)
	d.trofeus = inteiro(salvo.trofeus, 0, 1e9, 0)
	d.renascimentos = inteiro(salvo.renascimentos, 0, 1e6, 0)
	d.mundo = inteiro(salvo.mundo, 1, #Config.mundos, 1)
	if type(salvo.evolucao) == "string" and Config.evolucoes[salvo.evolucao] then
		d.evolucao = salvo.evolucao
	end
	if type(salvo.chefes) == "table" then
		for i = 1, #Config.mundos do
			if salvo.chefes[tostring(i)] == true then
				d.chefes[tostring(i)] = true
			end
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

function Dados.salvar(jogador: Player, dados: any, seguro: boolean)
	if not seguro then
		return
	end
	local copia = table.clone(dados)
	copia.chefes = table.clone(dados.chefes)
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
