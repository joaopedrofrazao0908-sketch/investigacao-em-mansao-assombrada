-- VENDAS: confere no Roblox quem comprou cada passe da loja. Só o servidor liga as vantagens.
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local Loja = require(game:GetService("ReplicatedStorage").Compartilhado.Loja)
local Remotos = require(script.Parent.Remotos)
local Vendas = {}

-- chamado quando o jogador ganha um item: (jogador, id, acabou de comprar?)
Vendas.aoGanhar = nil :: any

-- ao entrar no jogo: procura os passes que a pessoa já tem
function Vendas.conferir(jogador: Player)
	for id, passe in Loja.IDS do
		if passe > 0 then
			task.spawn(function()
				for tentativa = 1, 4 do
					local ok, tem = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(jogador.UserId, passe)
					end)
					if ok then
						if tem then
							Vendas.aoGanhar(jogador, id, false)
						end
						return
					end
					task.wait(tentativa * 3)
				end
				Remotos.avisar(jogador, "Não consegui conferir as suas compras. Entre de novo no jogo.", "erro")
			end)
		end
	end
end

-- abre a janela de compra do próprio Roblox; quem cobra é ele
function Vendas.comprar(jogador: Player, id: string)
	local passe = Loja.IDS[id]
	if passe > 0 then
		MarketplaceService:PromptGamePassPurchase(jogador, passe)
	elseif RunService:IsStudio() then
		Remotos.avisar(jogador, "Teste do Studio: item ligado de graça!", "novo")
		Vendas.aoGanhar(jogador, id, true)
	else
		Remotos.avisar(jogador, "Este item ainda não está à venda.", "erro")
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(jogador, passe, comprou)
	if not comprou then
		return
	end
	for id, numero in Loja.IDS do
		if numero == passe and passe > 0 then
			Vendas.aoGanhar(jogador, id, true)
		end
	end
end)

return Vendas
