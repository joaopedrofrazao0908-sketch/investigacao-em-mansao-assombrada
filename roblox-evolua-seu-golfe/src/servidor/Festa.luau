-- FESTA: sorteia os eventos no servidor. Todos aparecem uma vez antes de repetir.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Eventos = require(ReplicatedStorage.Compartilhado.Eventos)
local Formulas = require(ReplicatedStorage.Compartilhado.Formulas)
local Festa = {}

local saco: { string } = {}
local anterior = ""
local sorteio = Random.new(os.time() % 100000 + 1)
local semente = 0

function Festa.comecar(id: string?)
	if not id then
		if #saco == 0 then
			for _, e in Eventos.lista do
				table.insert(saco, e.id)
			end
		end
		local k = math.clamp(math.floor(sorteio:NextNumber(1, #saco + 1)), 1, #saco)
		if saco[k] == anterior and #saco > 1 then
			k = k % #saco + 1
		end
		id = table.remove(saco, k)
	end
	anterior = id :: string
	semente = semente % 900 + 1
	local t = workspace:GetServerTimeNow()
	workspace:SetAttribute("EventoProximo", t + Eventos.INTERVALO)
	workspace:SetAttribute("Evento", table.concat({ id :: any, t, t + Eventos.DURA, semente }, "|"))
	Festa.atualizar()
end

function Festa.atualizar()
	local proximo = workspace:GetAttribute("EventoProximo") :: number?
	if not proximo then
		workspace:SetAttribute("EventoProximo", workspace:GetServerTimeNow() + Eventos.PRIMEIRO)
	elseif workspace:GetServerTimeNow() >= proximo then
		Festa.comecar()
	end
	local e = Eventos.agora(1.5)
	Formulas.evento = e and e.info -- vale para todas as contas do servidor
end

return Festa
