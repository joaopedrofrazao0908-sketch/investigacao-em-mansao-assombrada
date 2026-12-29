-- GOLFE: mira, barra de força, câmera e voo da bola.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Compartilhado = game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado")
local Config = require(Compartilhado:WaitForChild("Config"))
local Formulas = require(Compartilhado:WaitForChild("Formulas"))
local Modelos = require(Compartilhado:WaitForChild("Modelos"))
local Som = require(script.Parent:WaitForChild("Som"))
local Magia = require(script.Parent:WaitForChild("Magia"))
local Cinema = require(script.Parent:WaitForChild("Cinema"))
local Tacada = require(script.Parent:WaitForChild("Tacada"))
local Golfe = {}

Golfe.fase = "livre" -- livre, mira, forca, voando
Golfe.valor = 0
Golfe.zonas = {} :: { any } -- buracos na direção da mira
Golfe.noAlvo = nil :: number? -- buraco que seria acertado se tocasse agora
Golfe.devagar = 1 -- o tutorial deixa a mira ainda mais lenta
Golfe.travou = 0 -- quando a força foi escolhida
Golfe.aoTerminar = nil :: any -- (dados do voo)
Golfe.aoAcertar = nil :: any -- (dono, bola): alguém do bioma acertou um buraco
local enviar: (string, any?) -> ()
local eu = Players.LocalPlayer
local estado: any
local inicio, graus = 0, 0
local andou = 0 -- caminho da mira (vai e volta entre 0 e 1)
local bateu = true -- a câmera mostra o golpe de perto até o taco acertar a bola
local pasta = Instance.new("Folder")
pasta.Name = "Efeitos"
pasta.Parent = workspace

local DEITADO = CFrame.Angles(0, 0, math.pi / 2)

local function peca(tam: Vector3, cf: CFrame, cor: Color3, forma: Enum.PartType, transparencia: number): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.Neon
	p.Size, p.CFrame, p.Color, p.Shape, p.Transparency = tam, cf, cor, forma, transparencia
	p.Parent = pasta
	return p
end

-- marcas no chão que só aparecem mirando
local linha: { Part } = {}
local alvo: Part
local aneis: { Part } = {}
local function esconder()
	for _, p in linha do
		p.Transparency = 1
	end
	for _, p in aneis do
		p.Transparency = 1
	end
	alvo.Transparency = 1
	Magia.carga(nil, nil, 0)
end

local function camera(cf: CFrame, dt: number)
	local c = workspace.CurrentCamera
	c.CameraType = Enum.CameraType.Scriptable
	c.CFrame = c.CFrame:Lerp(cf, 1 - math.exp(-7 * dt)) * Magia.balanco()
end
local function devolverCamera()
	local c = workspace.CurrentCamera
	c.CameraType = Enum.CameraType.Custom
	local corpo = eu.Character
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if hum then
		c.CameraSubject = hum
	end
end

Golfe.devolverCamera = devolverCamera

function Golfe.comecar(e: any)
	local corpo = eu.Character
	if Golfe.fase ~= "livre" or not corpo or not corpo:FindFirstChild("HumanoidRootPart") then
		return
	end
	estado = table.clone(e)
	Golfe.fase, Golfe.valor, inicio, andou = "mira", 0, os.clock(), 0.5
	for k = 1, #Config.biomas[estado.bioma].buracos do
		local r = Formulas.raioAlvo(estado, estado.bioma, k)
		aneis[k].Size = Vector3.new(0.14, r * 2, r * 2)
		aneis[k].CFrame = CFrame.new(Config.buraco(estado.bioma, estado.vaga, k) + Vector3.new(0, 0.84, 0)) * DEITADO
		aneis[k].Transparency = 0.6
	end
end

function Golfe.travar()
	-- ignora o mesmo toque que abriu a mira
	if os.clock() - inicio < 0.2 then
		return
	end
	if Golfe.fase == "mira" then
		graus = Formulas.ajustar(estado, estado.bioma, estado.vaga, Golfe.valor)
		Golfe.fase, Golfe.valor, inicio, andou = "forca", 0, os.clock(), 0
		Som.tocar("trava")
	elseif Golfe.fase == "forca" then
		Golfe.fase, inicio = "voando", os.clock()
		Golfe.travou = inicio
		bateu = false
		Som.tocar("trava")
		enviar("tacada", { graus = graus, forca = Golfe.valor })
	end
end

function Golfe.cancelar()
	if Golfe.fase == "mira" or Golfe.fase == "forca" then
		Golfe.fase = "livre"
		esconder()
		devolverCamera()
	end
end

-- vai e volta entre 0 e 1
local function vaivem(caminho: number): number
	local t = caminho % 2
	return if t > 1 then 2 - t else t
end

-- o jogador fica ao lado da bola, virado para ela, com o campo à esquerda, como no golfe de verdade
local function posicionar(raiz: BasePart, dir: Vector3)
	local lado = dir:Cross(Vector3.yAxis)
	local pe = Config.tee(estado.bioma, estado.vaga) - lado * Tacada.distancia(Formulas.visual(estado, "taco")) - dir * (Config.bolas[Formulas.visual(estado, "bola")].raio + 0.7)
	-- quem estava voando desce para o lado da bola
	local alto = if raiz.Position.Y > pe.Y + 6 then pe.Y + 3.6 else raiz.Position.Y
	local aqui = Vector3.new(pe.X, alto, pe.Z)
	raiz.AssemblyLinearVelocity = Vector3.zero
	raiz.CFrame = CFrame.lookAt(aqui, aqui + lado)
end

-- câmera de perto, de frente para o jogador, enquanto o golpe acontece
local function verGolpe(dt: number)
	local corpo = eu.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	local dir = Formulas.direcao(estado.bioma, estado.vaga, graus)
	local lado = dir:Cross(Vector3.yAxis)
	local tee = Config.tee(estado.bioma, estado.vaga)
	if raiz then
		posicionar(raiz, dir)
	end
	camera(CFrame.lookAt(tee + lado * 7 - dir * 10 + Vector3.new(0, 6, 0), tee - lado * 2 + dir * 1.5 + Vector3.new(0, 3, 0)), dt)
end

local function mirando(dt: number)
	local i, vaga = estado.bioma, estado.vaga
	local tee = Config.tee(i, vaga)
	local corpo = eu.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not corpo or not raiz then
		Golfe.cancelar()
		return
	end
	-- em cima de um buraco a mira passa devagar, para dar tempo de tocar
	local ritmo = dt * Golfe.devagar * (if Golfe.noAlvo then Config.FREIO else 1)
	if Golfe.fase == "mira" then
		andou += ritmo / Config.TEMPO_MIRA
		Golfe.valor = (vaivem(andou) * 2 - 1) * Config.ANGULO
	else
		andou += ritmo / Config.TEMPO_FORCA
		Golfe.valor = vaivem(andou)
	end
	local g = if Golfe.fase == "mira" then Golfe.valor else graus
	local dir = Formulas.direcao(i, vaga, g)
	local alcance = Formulas.alcanceNoBioma(estado, i)
	posicionar(raiz, dir)
	Golfe.zonas = Formulas.zonas(estado, i, vaga, g)
	Golfe.noAlvo = nil
	for _, z in Golfe.zonas do
		if Golfe.fase == "mira" or (Golfe.valor >= z.de and Golfe.valor <= z.ate) then
			Golfe.noAlvo = z.k
		end
	end
	local certo = Golfe.noAlvo ~= nil
	local pulso = math.sin(os.clock() * 7) * 0.15
	for k = 1, 3 do
		aneis[k].Transparency = (if Golfe.noAlvo == k then 0.25 else 0.62) + pulso * 0.6
	end
	-- linha de bolinhas até o alcance máximo
	for k, p in linha do
		p.CFrame = CFrame.new(tee + dir * alcance * k / #linha + Vector3.new(0, 0.95, 0))
		p.Size = Vector3.one * (0.7 + alcance * k / #linha * 0.012)
		p.Transparency = 0.15
		p.Color = if certo then Color3.fromRGB(90, 255, 90) else Color3.fromRGB(255, 255, 255)
	end
	local queda = Formulas.queda(estado, i, vaga, g, if Golfe.fase == "mira" then 1 else Golfe.valor)
	local r = 2 + (queda - tee).Magnitude * 0.018
	alvo.Size = Vector3.new(0.3, r * 2, r * 2)
	alvo.CFrame = CFrame.new(queda + Vector3.new(0, 0.9, 0)) * DEITADO
	alvo.Transparency = 0.1
	alvo.Color = if Formulas.acerto(estado, i, vaga, queda) then Color3.fromRGB(90, 255, 90) else Color3.fromRGB(255, 255, 255)
	if Golfe.fase == "forca" then
		Magia.carga(tee, Config.bolas[Formulas.visual(estado, "bola")], Golfe.valor)
	end
	-- câmera alta, atrás do jogador, enquadrando o campo
	local centro = Formulas.direcao(i, vaga, g * 0.35)
	local h = 9 + alcance * 0.2
	camera(CFrame.lookAt(tee - centro * (15 + alcance * 0.1) + Vector3.new(0, h, 0), tee + centro * alcance * 0.55), dt)
end

local function festa(pos: Vector3, cor: Color3, tam: number)
	local claro = cor:Lerp(Color3.new(1, 1, 1), 0.5)
	Magia.lancar(pos, Vector3.one * tam * 0.4, Magia.receitas.gota(tam * 0.7, claro, cor), 26)
	Magia.lancar(pos, Vector3.one * tam * 0.6, Magia.receitas.estrela(tam * 0.6, claro, cor), 14)
	Magia.onda(pos, cor, tam * 3.2, 0.8)
end
Golfe.festa = festa

local function esconderBola(dono: number, sumir: boolean)
	local bolas = workspace:FindFirstChild("Bolas")
	for _, m in if bolas then bolas:GetChildren() else {} do
		if m:GetAttribute("Dono") == dono then
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = if sumir then 1 else 0
				elseif p:IsA("ParticleEmitter") or p:IsA("PointLight") or p:IsA("Highlight") then
					p.Enabled = not sumir
				end
			end
		end
	end
end

-- Voo da bola (de qualquer jogador do bioma)
function Golfe.voar(queda: Vector3, d: any)
	local minha = d.dono == eu.UserId
	if minha then
		esconder()
		Golfe.fase = "voando"
	end
	local info = Config.bolas[d.bola]
	local ate = queda
	if d.buraco > 0 then
		ate = Config.buraco(d.bioma, d.vaga, d.buraco)
	end
	local balanco = Tacada.IMPACTO
	task.spawn(function()
		task.wait(balanco)
		Som.tocar("tacada")
		-- estalo de luz onde o taco pega na bola
		local onde = d.inicio + Vector3.new(0, 0.9 + info.raio, 0)
		local rumo = queda - d.inicio
		Magia.lancar(onde, Vector3.one * 0.3, Magia.receitas.risco(0.9, Color3.new(1, 1, 1), info.aura), 16)
		Magia.lancar(d.inicio + Vector3.new(0, 0.6, 0), Vector3.new(1.4, 0.2, 1.4), Magia.receitas.fumaca(0.9, Config.biomas[d.bioma].chao:Lerp(Color3.new(1, 1, 1), 0.45), 0.6), 8)
		Magia.onda(onde, info.aura, 5, 0.45, 0, CFrame.lookAt(Vector3.zero, rumo).Rotation * CFrame.Angles(math.pi / 2, 0, 0))
		Magia.onda(d.inicio + Vector3.new(0, 0.5, 0), info.aura, 6 + info.raio * 2, 0.6)
		if minha then
			Magia.tremer(0.6)
			Magia.zunido(16, 0.8)
		end
		esconderBola(d.dono, true)
		local m = Modelos.bola(d.bola)
		Modelos.contornar(m, info.aura)
		local origem = d.inicio + Vector3.new(0, 0.9 + info.raio, 0)
		local dist = (queda - d.inicio).Magnitude
		local altura = 6 + dist * 0.24
		m:PivotTo(CFrame.new(origem))
		m.Parent = pasta
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, info.raio * 0.6, 0), Vector3.new(0, -info.raio * 0.6, 0)
		a0.Parent, a1.Parent = m.PrimaryPart, m.PrimaryPart
		local rastro = Instance.new("Trail")
		rastro.Attachment0, rastro.Attachment1, rastro.Lifetime, rastro.LightEmission = a0, a1, 0.9, 0.4
		rastro.Color = Modelos.corAura(info)
		rastro.LightInfluence, rastro.FaceCamera, rastro.WidthScale = 0, true, NumberSequence.new(1, 0.2)
		rastro.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		rastro.Parent = m.PrimaryPart
		local seguir = Magia.rastro(info, m)
		local quicou = 0
		local total = d.duracao - balanco
		local noAr = total * 0.8
		local dir = (queda - d.inicio).Unit
		local t = 0
		while t < total do
			local dt = RunService.RenderStepped:Wait()
			t += dt
			local pos: Vector3
			if t < noAr then
				local f = t / noAr
				pos = origem:Lerp(queda + Vector3.new(0, info.raio, 0), f) + Vector3.new(0, 4 * altura * f * (1 - f), 0)
			else -- quica e rola até parar ou cair no buraco
				local f = math.min(1, (t - noAr) / (total - noAr))
				local fim = if d.buraco > 0 then ate else queda + dir * math.min(8, dist * 0.04)
				if quicou < 2 and f >= quicou * 0.5 then -- a cada quique, uma argola no chão
					Magia.onda(queda:Lerp(fim, f) + Vector3.new(0, 0.4, 0), info.aura, 5 - quicou * 2 + info.raio, 0.5)
					quicou += 1
				end
				pos = queda:Lerp(fim, f) + Vector3.new(0, 0.5 + info.raio + math.abs(math.sin(f * math.pi * 2)) * (1 - f) * altura * 0.12, 0)
			end
			m:PivotTo(CFrame.new(pos) * CFrame.lookAt(Vector3.zero, dir).Rotation * CFrame.Angles(-t * 14, 0, 0))
			seguir(pos, dir, t)
			if minha and t > 0.22 then -- ainda mostra o taco passando antes de seguir a bola
				bateu = true
				camera(CFrame.lookAt(pos - dir * (8.5 + dist * 0.025) + Vector3.new(0, 4.6, 0), pos + dir * 6), dt)
			end
		end
		local tam = 3 + dist * 0.012
		-- ACERTO ESPECIAL (dourado ou perfeito): a bola para na beirada, o tempo quase para, ela cai e tudo explode
		local especial = d.buraco == 3 or d.perfeito
		local cena = minha and d.buraco > 0 and especial and Cinema.ligado
		if cena then
			Cinema.abrir()
			local beira = 1.5 + tam * 0.55
			local ini = os.clock()
			local suspense = 1.15
			while os.clock() - ini < suspense do
				local dt = RunService.RenderStepped:Wait()
				inicio = os.clock() -- a cena não conta como espera do servidor
				local q = (os.clock() - ini) / suspense
				-- a bola dá meia volta na borda e escorrega para dentro
				local volta, dentro = q * 3.4, math.clamp((q - 0.72) / 0.28, 0, 1)
				local r = beira * (1 - dentro)
				local bola = ate + CFrame.Angles(0, volta, 0):VectorToWorldSpace(-dir) * r + Vector3.new(0, 0.6 + info.raio - dentro * dentro * 2, 0)
				m:PivotTo(CFrame.new(bola) * CFrame.Angles(-q * 6, volta, 0))
				local lado = CFrame.Angles(0, 0.9 - q * 0.5, 0):VectorToWorldSpace(-dir)
				camera(CFrame.lookAt(ate + lado * (beira + 5.5 - q * 1.6) + Vector3.new(0, 2.3 - q * 0.5, 0), ate + Vector3.new(0, 0.6, 0)), dt * 1.6)
			end
		end
		if d.buraco > 0 then
			local dourado = d.buraco == 3
			festa(ate + Vector3.new(0, 1, 0), if dourado then Color3.fromRGB(255, 205, 50) else Color3.fromRGB(100, 255, 110), 3 + dist * 0.02)
			Magia.explodir(info, ate, tam, especial)
			if Golfe.aoAcertar then
				Golfe.aoAcertar(d.dono, d.bola)
			end
			m:Destroy()
		end
		if minha then
			if d.buraco > 0 then -- errar não faz barulho
				Som.tocar("buraco")
			end
			if Golfe.aoTerminar then
				Golfe.aoTerminar(d)
			end
			if cena then
				Magia.zunido(14, 1)
			end
			local espera = if cena then 4.3 elseif d.buraco > 0 then 2.4 else 0.45
			local comeco = os.clock()
			local cortou = false
			while os.clock() - comeco < espera do -- a câmera sobe e dá a volta na explosão
				local dt = RunService.RenderStepped:Wait()
				inicio = os.clock()
				local q = os.clock() - comeco
				local raiz = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if cena and q > 2.5 and raiz then
					-- corta para o boneco comemorando, de baixo para cima, como na TV
					local cf = raiz.CFrame
					local a = -0.5 + (q - 2.5) * 0.35
					local de = (cf * CFrame.Angles(0, a, 0) * CFrame.new(0, -0.6, -8.5 + (q - 2.5) * 0.5)).Position
					local alvo = CFrame.lookAt(de, cf.Position + Vector3.new(0, 1.1, 0))
					if cortou then
						camera(alvo, dt)
					else
						cortou = true
						camera(alvo, 9)
						local corA, corB = info.aura:Lerp(Color3.new(1, 1, 1), 0.4), Color3.fromRGB(255, 214, 90)
						Magia.lancar(cf.Position + Vector3.new(0, 7, 0), Vector3.new(12, 1, 12), Magia.receitas.floco(1.6, corA, corB), 20, 1.4)
					end
				elseif d.buraco > 0 then
					local a = q * 0.45
					local atras = CFrame.Angles(0, a, 0):VectorToWorldSpace(-dir) * tam * 6.5
					camera(CFrame.lookAt(ate + atras + Vector3.new(0, tam * 3, 0), ate + Vector3.new(0, tam * 2.1, 0)), dt * (if cena then 1 else 0.7))
				end
			end
			if cena then
				Cinema.fechar()
			end
		end
		m:Destroy()
		esconderBola(d.dono, false)
		if minha then
			Golfe.fase = "livre"
			devolverCamera()
		end
	end)
end

function Golfe.iniciar(funcaoEnviar: (string, any?) -> ())
	enviar = funcaoEnviar
	for k = 1, 16 do
		linha[k] = peca(Vector3.one, CFrame.new(), Color3.fromRGB(255, 255, 255), Enum.PartType.Ball, 1)
	end
	for k = 1, 3 do
		aneis[k] = peca(Vector3.one, CFrame.new(), if k == 3 then Color3.fromRGB(255, 200, 40) else Color3.fromRGB(110, 255, 120), Enum.PartType.Cylinder, 1)
	end
	alvo = peca(Vector3.one, CFrame.new(), Color3.new(1, 1, 1), Enum.PartType.Cylinder, 1)
	RunService.RenderStepped:Connect(function(dt)
		if Golfe.fase == "mira" or Golfe.fase == "forca" then
			mirando(dt)
		elseif Golfe.fase == "voando" and not bateu and os.clock() - inicio < 2 then
			verGolpe(dt)
		elseif Golfe.fase == "voando" and os.clock() - inicio > 6 then
			-- o servidor não respondeu: nunca deixa o jogador preso
			Golfe.fase = "livre"
			esconder()
			devolverCamera()
		end
	end)
	eu.CharacterAdded:Connect(function()
		Golfe.cancelar()
		devolverCamera()
	end)
end

return Golfe
