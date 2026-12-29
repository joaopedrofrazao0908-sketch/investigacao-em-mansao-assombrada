-- DONO: diz se o jogador é quem criou o jogo. Só o servidor decide isso.
local RunService = game:GetService("RunService")
local GroupService = game:GetService("GroupService")
local Dono = {}

function Dono.conferir(jogador: Player): boolean
	if RunService:IsStudio() then
		return true -- no Studio só entra quem pode editar o jogo
	end
	if game.CreatorType == Enum.CreatorType.User then
		return jogador.UserId == game.CreatorId
	end
	-- jogo de um grupo: só o dono do grupo (cargo 255)
	local ok, cargo = pcall(function()
		for _, g in GroupService:GetGroupsAsync(jogador.UserId) do
			if g.Id == game.CreatorId then
				return g.Rank
			end
		end
		return 0
	end)
	return ok and cargo == 255
end

return Dono
