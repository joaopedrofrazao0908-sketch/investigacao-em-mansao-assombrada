-- Canais de comunicação servidor <-> cliente
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local pasta = Instance.new("Folder")
pasta.Name = "Remotos"
local function evento(nome: string): RemoteEvent
	local r = Instance.new("RemoteEvent")
	r.Name = nome
	r.Parent = pasta
	return r
end

local Remotos = {
	Estado = evento("Estado"), -- servidor -> cliente: progresso do jogador
	Aviso = evento("Aviso"), -- servidor -> cliente: mensagem na tela
	Efeito = evento("Efeito"), -- servidor -> cliente: efeitos visuais
	Acao = evento("Acao"), -- cliente -> servidor: pedidos do jogador
}
pasta.Parent = ReplicatedStorage

function Remotos.avisar(jogador: Player, texto: string, tipo: string?)
	Remotos.Aviso:FireClient(jogador, texto, tipo or "info")
end
return Remotos
