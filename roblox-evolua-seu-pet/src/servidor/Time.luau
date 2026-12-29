-- TIME: os pets que acompanham o jogador. Seguem, atacam, desmaiam e voltam.
local Compartilhado = game:GetService("ReplicatedStorage").Compartilhado
local Config = require(Compartilhado.Config)
local Pets = require(Compartilhado.Pets)
local Formulas = require(Compartilhado.Formulas)
local Animais = require(Compartilhado.Animais)
local Combate = require(script.Parent.Combate)
local Time = {}

Time.aoCair = nil :: any -- usado pela arena

local pasta = Instance.new("Folder")
pasta.Name = "Pets"
pasta.Parent = workspace

local VAGAS = { Vector3.new(-5, 0, 6), Vector3.new(5, 0, 6), Vector3.new(0, 0, 10) }

function Time.achar(sessao: any, u: any): (any, number?)
	for i, p in sessao.dados.pets do
		if p.u == u then
			return p, i
		end
	end
	return nil, nil
end

local function estatisticas(sessao: any, pet: any): (number, number)
	if sessao.zona == "arena" then
		return Formulas.vidaArena(pet), Formulas.danoArena(pet)
	end
	return Formulas.vidaPet(pet), Formulas.danoPet(pet)
end

local function remover(sessao: any, vaga: number)
	local a = sessao.ativos[vaga]
	if a then
		if sessao.montado == a.pet.u then
			Time.desmontar(sessao)
		end
		Combate.remover(a.lutador)
		a.modelo:Destroy()
		sessao.ativos[vaga] = nil
	end
end

local function lutadorDe(sessao: any, a: any, fracao: number)
	local vida, dano = estatisticas(sessao, a.pet)
	a.caidoAte = nil
	a.modelo:SetAttribute("Caido", false)
	a.lutador = Combate.registrar({
		tipo = "pet", zona = sessao.zona, sessao = sessao, modelo = a.modelo, pos = a.lutador and a.lutador.pos or a.inicio,
		altura = a.modelo:GetAttribute("AlturaRaiz"), raio = Pets.formas[a.pet.f].escala * 1.2,
		vida = math.ceil(vida * fracao), vidaMax = vida, dano = dano, velocidade = 30, elemento = Pets.especies[a.pet.e].elemento,
		aoMorrer = function(autor: any)
			a.caidoAte = os.clock() + 8
			a.modelo:SetAttribute("Caido", true)
			if sessao.montado == a.pet.u then
				Time.desmontar(sessao)
			end
			if sessao.zona == "arena" and Time.aoCair then
				Time.aoCair(sessao, autor)
			end
		end,
	})
end

local function criar(sessao: any, vaga: number, pet: any, onde: Vector3?)
	local modelo = Animais.criar(pet.e, pet.f, { dourado = pet.d })
	local a: any = { pet = pet, modelo = modelo, proximoGolpe = 0, proximaHabilidade = 0, inicio = Combate.plano(onde or (sessao.lutador and sessao.lutador.pos) or Config.nascimento(sessao.dados.mundo)) + VAGAS[vaga] }
	modelo:SetAttribute("Dono", sessao.jogador.UserId)
	modelo:SetAttribute("Uid", pet.u)
	modelo:SetAttribute("Nivel", pet.n)
	modelo:SetAttribute("Raridade", Pets.especies[pet.e].raridade)
	modelo:PivotTo(CFrame.new(a.inicio + Vector3.new(0, modelo:GetAttribute("AlturaRaiz") :: number, 0)))
	sessao.ativos[vaga] = a
	lutadorDe(sessao, a, 1)
	modelo.Parent = pasta
	return a
end

-- Deixa os modelos iguais ao time salvo. "refazer" recria todos (troca de mundo, arena)
function Time.sincronizar(sessao: any, refazer: boolean?)
	for vaga = 1, Pets.TIME do
		local u = sessao.dados.time[vaga]
		local a = sessao.ativos[vaga]
		if a and (refazer or a.pet.u ~= u) then
			remover(sessao, vaga)
			a = nil
		end
		if u and not a and sessao.lutador then
			criar(sessao, vaga, (Time.achar(sessao, u)))
		end
	end
end

function Time.limpar(sessao: any)
	for vaga = 1, Pets.TIME do
		remover(sessao, vaga)
	end
end

function Time.vagaDe(sessao: any, u: any): number?
	for vaga, a in sessao.ativos do
		if a.pet.u == u then
			return vaga
		end
	end
	return nil
end

-- Troca o corpo depois de evoluir ou virar dourado
function Time.recriar(sessao: any, u: any)
	local vaga = Time.vagaDe(sessao, u)
	if vaga then
		local onde = sessao.ativos[vaga].lutador.pos
		remover(sessao, vaga)
		local a = criar(sessao, vaga, (Time.achar(sessao, u)))
		a.lutador.pos = onde
		a.modelo:SetAttribute("Pos", onde)
		return a
	end
	return nil
end

-- Atualiza vida e dano depois de subir de nível
function Time.subiu(sessao: any, a: any)
	a.modelo:SetAttribute("Nivel", a.pet.n)
	if sessao.zona ~= "arena" then
		local vida, dano = estatisticas(sessao, a.pet)
		a.lutador.vidaMax, a.lutador.dano = vida, dano
		if not a.lutador.morto then
			Combate.definirVida(a.lutador, vida)
		end
	end
	Combate.efeito("subiu", Combate.centro(a.lutador), { raio = a.lutador.raio * 2.5, cor = Color3.fromRGB(255, 225, 90) })
end

---------------------------------------------------------------- MONTARIA
function Time.desmontar(sessao: any)
	local vaga = sessao.montado and Time.vagaDe(sessao, sessao.montado)
	sessao.montado = nil
	if vaga then
		sessao.ativos[vaga].modelo:SetAttribute("Montado", nil)
	end
	local corpo = sessao.jogador.Character
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if corpo and hum then
		corpo:SetAttribute("Montado", nil)
		hum.HipHeight = sessao.quadril or hum.HipHeight
		hum.WalkSpeed = Config.VELOCIDADE
	end
end

function Time.montar(sessao: any, u: any): boolean
	local vaga = Time.vagaDe(sessao, u)
	local a = vaga and sessao.ativos[vaga]
	local corpo = sessao.jogador.Character
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart")
	if not a or a.lutador.morto or not Formulas.podeMontar(a.pet) or not corpo or not hum or not raiz or hum.Health <= 0 then
		return false
	end
	Time.desmontar(sessao)
	sessao.montado = u
	sessao.quadril = hum.HipHeight
	local assento = (a.modelo:GetAttribute("AlturaRaiz") :: number) + (a.modelo:GetAttribute("TopoCorpo") :: number) + 0.9
	hum.HipHeight = math.max(0, assento - (if hum.RigType == Enum.HumanoidRigType.R6 then 3 else raiz.Size.Y / 2))
	hum.WalkSpeed = Config.VELOCIDADE + 10 + a.pet.f * 4
	corpo:SetAttribute("Montado", if Pets.especies[a.pet.e].corpo == "dragao" or Pets.especies[a.pet.e].corpo == "ave" then "voa" else "anda")
	a.modelo:SetAttribute("Montado", sessao.jogador.Name)
	return true
end

---------------------------------------------------------------- INTELIGÊNCIA
local function escolherAlvo(sessao: any, eu: any): any
	local foco = sessao.foco
	local naArena = sessao.zona == "arena"
	if foco then
		if Combate.podeAtacar(eu, foco) and (naArena or (foco.pos - sessao.lutador.pos).Magnitude < 90) then
			return foco
		end
		sessao.foco = nil
	end
	if sessao.dados.auto or naArena then
		return Combate.maisPerto(eu, sessao.lutador.pos, if naArena then 250 else 38)
	end
	return nil
end
Time.escolherAlvo = escolherAlvo

local function atacar(a: any, alvo: any)
	local eu = a.lutador
	local dragao = Pets.especies[a.pet.e].corpo == "dragao"
	a.proximoGolpe = os.clock() + 1
	Combate.animar(eu, "golpe")
	if dragao then
		Combate.lancarProjetil(eu, alvo.pos, 40, 0.6 + eu.raio * 0.25, eu.dano, Pets.elementos[eu.elemento].cor, 1 + eu.raio * 0.3)
		return
	end
	task.delay(0.2, function()
		if Combate.podeAtacar(eu, alvo) then
			Combate.efeito("golpe", Combate.centro(alvo), { raio = 1 + eu.raio * 0.8, cor = Pets.elementos[eu.elemento].cor })
			Combate.dano(alvo, eu.dano, eu)
		end
	end)
end

function Time.usarHabilidade(sessao: any, vaga: any): boolean
	local a = sessao.ativos[vaga]
	local agora = os.clock()
	if not a or a.lutador.morto or a.pet.f < 2 or agora < a.proximaHabilidade or agora < a.lutador.atordoadoAte or not sessao.lutador then
		return false
	end
	if sessao.zona == "arena" and not Combate.pvpLigado then
		return false
	end
	local corpo = Pets.especies[a.pet.e].corpo
	local h = Pets.habilidades[corpo]
	local alvo = escolherAlvo(sessao, a.lutador) or Combate.maisPerto(a.lutador, a.lutador.pos, 45)
	if not alvo and not h.escudo then
		return false
	end
	a.proximaHabilidade = agora + h.recarga * 0.93 -- pequena folga para a internet do jogador
	Combate.habilidade(a.lutador, corpo, alvo)
	return true
end

function Time.atualizar(sessao: any, dt: number)
	local dono = sessao.lutador
	local corpo = sessao.jogador.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart")
	if not dono or not raiz then
		return
	end
	dono.pos = raiz.Position - Vector3.new(0, math.min(3, raiz.Position.Y), 0)
	local chao = Combate.plano(raiz.Position)
	local agora = os.clock()
	for vaga, a in sessao.ativos do
		local eu = a.lutador
		if eu.morto then
			if a.caidoAte and agora > a.caidoAte and sessao.zona ~= "arena" then
				lutadorDe(sessao, a, 0.6)
			end
			continue
		end
		local montado = sessao.montado == a.pet.u
		if montado then
			eu.pos = dono.pos
		end
		local alvo = escolherAlvo(sessao, eu)
		if (eu.pos - chao).Magnitude > 100 and not montado then
			eu.pos = chao + VAGAS[vaga]
			a.modelo:SetAttribute("Pos", eu.pos)
		elseif alvo then
			local dragao = Pets.especies[a.pet.e].corpo == "dragao"
			local alcance = alvo.raio + eu.raio + (if dragao then 11 elseif montado then 7 else 1.5)
			local d = Combate.plano(eu.pos - alvo.pos)
			if not montado then
				Combate.olhar(eu, alvo.pos)
				if d.Magnitude > alcance then
					-- cada pet cerca o alvo por um lado
					local dir = if d.Magnitude > 0.1 then d.Unit else Vector3.new(0, 0, 1)
					Combate.mover(eu, alvo.pos + CFrame.Angles(0, (vaga - 2) * 0.7, 0):VectorToWorldSpace(dir) * alcance * 0.85, dt)
				end
			end
			if Combate.plano(eu.pos - alvo.pos).Magnitude <= alcance + 0.8 and agora >= a.proximoGolpe and agora >= eu.atordoadoAte then
				atacar(a, alvo)
			end
		elseif not montado then
			local frente = Combate.plano(raiz.CFrame.LookVector)
			local giro = if frente.Magnitude > 0.05 then CFrame.lookAt(Vector3.zero, frente) else CFrame.new()
			local vagaPos = chao + giro:VectorToWorldSpace(VAGAS[vaga] * (0.8 + Pets.formas[a.pet.f].escala * 0.35))
			local falta = Combate.plano(vagaPos - eu.pos).Magnitude
			if falta > 1.5 then
				Combate.mover(eu, vagaPos, dt, math.clamp(falta * 3, 10, 60))
				Combate.olhar(eu, vagaPos)
			end
		end
		-- recupera a vida fora da luta
		if sessao.zona ~= "arena" and eu.vida < eu.vidaMax then
			Combate.definirVida(eu, eu.vida + eu.vidaMax * (if agora - eu.ultimoDano > 4 then 0.12 else 0.01) * dt)
		end
	end
end

return Time
