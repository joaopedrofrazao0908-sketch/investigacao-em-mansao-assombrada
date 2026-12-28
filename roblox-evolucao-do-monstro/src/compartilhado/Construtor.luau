-- CONSTRUTOR: monta o corpo 3D de qualquer criatura a partir de um "Visual" do Config.
-- Estilo Roblox clássico: só blocos e cunhas. Não usa modelos externos, então nada pode faltar ou ser bloqueado.
local CollectionService = game:GetService("CollectionService")
local Construtor = {}

local BRANCO = Color3.fromRGB(250, 248, 235)
local PRETO = Color3.fromRGB(15, 12, 18)

function Construtor.criar(visual: any, escala: number, nome: string): Model
	local s = escala
	local modelo = Instance.new("Model")
	modelo.Name = nome

	local function peca(nomePeca: string, tamanho: Vector3, corPeca: Color3, tipo: string?, material: Enum.Material?): BasePart
		local p: BasePart
		if tipo == "cunha" then
			p = Instance.new("WedgePart")
		else
			p = Instance.new("Part")
		end
		p.Name = nomePeca
		p.Size = tamanho * s
		p.Color = corPeca
		p.Material = material or Enum.Material.Plastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		return p
	end

	-- c0 = ponto no pai; c1 = ponto na peça. Juntas "Motor6D" são animadas no cliente.
	local function prender(pai: BasePart, p: BasePart, c0: CFrame, c1: CFrame?, animada: string?): BasePart
		local a = CFrame.new(c0.Position * s) * c0.Rotation
		local b = c1 and CFrame.new(c1.Position * s) * c1.Rotation or CFrame.new()
		p.CFrame = pai.CFrame * a * b:Inverse()
		local junta: any = Instance.new(animada and "Motor6D" or "Weld")
		junta.Name = animada or "Solda"
		junta.Part0 = pai
		junta.Part1 = p
		junta.C0 = a
		junta.C1 = b
		junta.Parent = p
		p.Parent = modelo
		return p
	end

	local emPe = visual.emPe == true
	local feroz = visual.feroz == true
	local ESCURO = visual.corpo:Lerp(PRETO, 0.45)
	local pernas = visual.pernas or 0
	local alturaPerna = if pernas == 0 then 0.1 elseif emPe then 1.3 elseif pernas >= 6 then 0.55 else 0.8
	local corpoTam = if emPe then Vector3.new(2, 2.5, 1.6) elseif pernas == 0 then Vector3.new(2, 1.6, 2) else Vector3.new(1.7, 1.5, 2.6)

	-- Raiz invisível: é ela que colide e que o Humanoid move
	local raiz = peca("HumanoidRootPart", Vector3.new(1.6, corpoTam.Y, 1.6), visual.corpo, "bloco")
	raiz.Transparency = 1
	raiz.CanCollide = true
	raiz.CanQuery = true
	raiz.Massless = false
	raiz.CFrame = CFrame.new()
	raiz.Parent = modelo
	modelo.PrimaryPart = raiz
	local centro = Instance.new("Attachment")
	centro.Name = "Centro"
	centro.Parent = raiz

	local corpo = prender(raiz, peca("Corpo", corpoTam, visual.corpo), CFrame.new(), nil, "Corpo")
	-- barriga mais clara
	prender(corpo, peca("Barriga", corpoTam * Vector3.new(0.8, 0.75, 0.8), visual.corpo:Lerp(BRANCO, 0.3)),
		if emPe then CFrame.new(0, -0.15, -0.25) else CFrame.new(0, -0.24, -0.1))

	-- CABEÇA (nos ferozes ela é maior: a escala muda só enquanto a cabeça é montada)
	local ampliar = if feroz then 1.3 else 1
	s *= ampliar
	local cabecaTam = if pernas == 0 then Vector3.new(1.5, 1.1, 1.3) else Vector3.new(1.35, 1.15, 1.4)
	local cabecaPos = if emPe then CFrame.new(0, 1.5, -0.35) elseif pernas == 0 then CFrame.new(0, 0.35, -0.55) else CFrame.new(0, if feroz then 0.95 else 0.55, -1.35)
	local cabeca = prender(raiz, peca("Head", cabecaTam, visual.corpo), CFrame.new(cabecaPos.Position / ampliar), CFrame.new(0, 0, 0.3), "Cabeca")
	local frente = -cabecaTam.Z / 2
	if pernas > 0 then
		prender(cabeca, peca("Focinho", Vector3.new(0.95, 0.6, 0.9), visual.corpo:Lerp(BRANCO, 0.12)), CFrame.new(0, -0.18, frente + 0.05))
		if feroz then
			-- boca aberta com presas em cima e embaixo
			prender(cabeca, peca("Garganta", Vector3.new(0.86, 0.5, 0.5), Color3.fromRGB(110, 15, 30)), CFrame.new(0, -0.55, frente + 0.3))
			local mandibula = prender(cabeca, peca("Mandibula", Vector3.new(0.95, 0.24, 1.05), visual.detalhe),
				CFrame.new(0, -0.68, frente + 0.4) * CFrame.Angles(math.rad(-24), 0, 0), CFrame.new(0, 0, 0.45), "Mandibula")
			prender(mandibula, peca("Lingua", Vector3.new(0.4, 0.1, 0.75), Color3.fromRGB(255, 95, 120)), CFrame.new(0, 0.16, -0.05))
			for i, x in { -0.4, -0.2, 0, 0.2, 0.4 } do
				local alt = if i == 1 or i == 5 then 0.42 else 0.2
				prender(cabeca, peca("Presa", Vector3.new(0.13, alt + 0.06, 0.13), BRANCO), CFrame.new(x, -0.46 - alt / 2, frente - 0.34))
				prender(mandibula, peca("Presa", Vector3.new(0.12, alt, 0.12), BRANCO), CFrame.new(x * 0.92, 0.1 + alt / 2, -0.45))
			end
			for _, lado in { -1, 1 } do
				for k = 0, 1 do
					prender(cabeca, peca("Presa", Vector3.new(0.12, 0.24, 0.13), BRANCO), CFrame.new(lado * 0.42, -0.57, frente - 0.1 + k * 0.24))
					-- pontas nas bochechas
					prender(cabeca, peca("Bochecha", Vector3.new(0.5 - k * 0.12, 0.2, 0.24), visual.detalhe),
						CFrame.new(lado * 0.78, 0.02 - k * 0.32, 0.15) * CFrame.Angles(0, lado * -0.55, lado * 0.35))
				end
				prender(cabeca, peca("Narina", Vector3.new(0.14, 0.12, 0.06), visual.brilho, nil, Enum.Material.Neon), CFrame.new(lado * 0.24, 0, frente - 0.4))
			end
		else
			prender(cabeca, peca("Mandibula", Vector3.new(0.85, 0.3, 0.85), visual.detalhe), CFrame.new(0, -0.46, frente + 0.24), CFrame.new(0, 0, 0.25), "Mandibula")
			for _, x in { -0.3, -0.1, 0.1, 0.3 } do
				prender(cabeca, peca("Dente", Vector3.new(0.14, 0.2, 0.1), BRANCO), CFrame.new(x, -0.5, frente - 0.43))
			end
		end
	else
		prender(cabeca, peca("Boca", Vector3.new(0.6, 0.16, 0.1), PRETO), CFrame.new(0, -0.3, frente - 0.02))
	end
	-- olhos quadrados: branco, cor e pupila; o par extra fica na testa
	for i = 1, visual.olhos or 2 do
		local lado = if i % 2 == 1 then -1 else 1
		local extra = i > 2
		local tam = if extra then 0.17 elseif pernas == 0 then 0.44 else 0.4
		local pos = if extra then CFrame.new(lado * 0.16, 0.42, frente - 0.03) else CFrame.new(lado * 0.4, if pernas == 0 then 0.12 else 0.26, frente - 0.02)
		local olho = prender(cabeca, peca("Olho", Vector3.new(tam, tam, 0.14), if extra then visual.brilho else BRANCO, nil, if extra then Enum.Material.Neon else nil), pos)
		if not extra then
			prender(olho, peca("Iris", Vector3.new(tam * 0.62, tam * 0.75, 0.1), visual.brilho, nil, Enum.Material.Neon), CFrame.new(-lado * 0.05, -0.02, -0.05))
			if pernas > 0 then -- sobrancelha de bravo
				prender(cabeca, peca("Sobrancelha", Vector3.new(0.52, 0.14, 0.22), visual.corpo:Lerp(PRETO, 0.5)), CFrame.new(lado * 0.38, 0.47, frente - 0.08) * CFrame.Angles(0, 0, lado * 0.32))
			end
		end
		prender(olho, peca("Pupila", Vector3.new(tam * 0.34, tam * 0.55, 0.08), PRETO), CFrame.new(-lado * 0.05, -0.02, -0.09))
	end
	local chifres = visual.chifres or 0
	for i = 1, chifres do
		local lado = if chifres == 1 then 0 elseif i % 2 == 1 then -1 else 1
		local fila = math.floor((i - 1) / 2)
		local comp = 1.1 - fila * 0.3
		local base = CFrame.new(lado * (0.4 + fila * 0.15), 0.4 - fila * 0.12, -0.05 + fila * 0.35) * CFrame.Angles(math.rad(if chifres == 1 then -30 else 28), 0, math.rad(-lado * 32))
		local chifre = prender(cabeca, peca("Chifre", Vector3.new(0.28, comp, 0.28), visual.detalhe), base, CFrame.new(0, -comp * 0.42, 0))
		prender(chifre, peca("Ponta", Vector3.new(0.17, comp * 0.7, 0.17), visual.detalhe:Lerp(BRANCO, 0.4)), CFrame.new(0, comp * 0.35, 0) * CFrame.Angles(math.rad(-18), 0, 0), CFrame.new(0, -comp * 0.2, 0))
	end
	if visual.coroa then
		local OURO = Color3.fromRGB(255, 200, 40)
		prender(cabeca, peca("Coroa", Vector3.new(1.1, 0.22, 1.1), OURO), CFrame.new(0, 0.66, 0.08))
		for _, x in { -0.45, 0, 0.45 } do
			for _, z in { -0.45, 0.45 } do
				prender(cabeca, peca("Coroa", Vector3.new(0.2, 0.42, 0.2), OURO), CFrame.new(x, 0.92, 0.08 + z))
			end
		end
	end

	s = escala

	-- ARMADURA E RACHADURAS
	if feroz then
		local function rachadura(x: number, y: number, z: number, comp: number, giro: number)
			prender(corpo, peca("Rachadura", Vector3.new(0.11, comp, 0.08), visual.brilho, nil, Enum.Material.Neon), CFrame.new(x, y, z) * CFrame.Angles(0, 0, giro))
		end
		if emPe then
			-- peito largo em duas placas e cintura com cinto
			for _, lado in { -1, 1 } do
				prender(corpo, peca("Peitoral", Vector3.new(1.24, 1, 0.5), visual.corpo:Lerp(BRANCO, 0.1)), CFrame.new(lado * 0.64, 0.62, -0.78))
				rachadura(lado * 0.72, 0.72, -1.05, 0.55, lado * 0.6)
				rachadura(lado * 0.5, 0.4, -1.05, 0.4, lado * -0.5)
				for k = 0, 1 do
					prender(corpo, peca("Abdomen", Vector3.new(0.68, 0.4, 0.2), visual.corpo:Lerp(BRANCO, 0.42)), CFrame.new(lado * 0.38, -0.14 - k * 0.46, -0.94))
				end
			end
			prender(corpo, peca("Costas", Vector3.new(2.5, 1.1, 1.1), visual.corpo), CFrame.new(0, 0.62, 0.12))
			prender(corpo, peca("Cinto", Vector3.new(2.15, 0.3, 1.8), visual.detalhe), CFrame.new(0, -1.05, 0))
			prender(corpo, peca("Fivela", Vector3.new(0.5, 0.5, 0.16), visual.brilho, nil, Enum.Material.Neon), CFrame.new(0, -1.05, -0.95) * CFrame.Angles(0, 0, math.pi / 4))
		else
			for _, lado in { -1, 1 } do
				prender(corpo, peca("Placa", Vector3.new(0.25, 0.95, 0.95), ESCURO), CFrame.new(lado * 0.86, 0.12, -0.75))
				prender(corpo, peca("Placa", Vector3.new(0.25, 0.85, 0.85), ESCURO), CFrame.new(lado * 0.86, 0.12, 0.75))
				for k = 0, 2 do
					prender(corpo, peca("Rachadura", Vector3.new(0.08, 0.6 - k * 0.1, 0.12), visual.brilho, nil, Enum.Material.Neon),
						CFrame.new(lado * 0.87, 0.12 + (k % 2) * 0.15, -0.16 + k * 0.17) * CFrame.Angles(0.45, 0, 0))
				end
			end
			prender(corpo, peca("Peito", Vector3.new(1.3, 1, 0.3), visual.detalhe:Lerp(visual.corpo, 0.35)), CFrame.new(0, -0.2, -1.3))
		end
	end

	-- PERNAS
	for i = 1, pernas do
		local lado = if i % 2 == 1 then -1 else 1
		local fileiras = pernas / 2
		local f = math.floor((i - 1) / 2)
		local z = if fileiras == 1 then (if emPe then 0 else 0.1) else -0.85 + 1.7 * f / (fileiras - 1)
		local inset = if pernas >= 6 then 0.5 else 0.55
		local grossura = if pernas >= 6 then 0.3 elseif emPe then 0.75 else 0.6
		local subida = corpoTam.Y * 0.25
		local comp = (alturaPerna + subida) * (if pernas >= 6 then 1.4 else 1) -- as de inseto são inclinadas
		local perna = prender(raiz, peca("Perna", Vector3.new(grossura, comp * 1.1, grossura), visual.corpo:Lerp(PRETO, 0.18)),
			CFrame.new(lado * inset, -corpoTam.Y / 2 + subida, z) * CFrame.Angles(0, 0, if pernas >= 6 then lado * 0.55 else 0),
			CFrame.new(0, comp * 0.5, 0), "Perna" .. i)
		if pernas < 6 then
			prender(perna, peca("Pe", Vector3.new(grossura * 1.2, 0.32, grossura * 1.5), visual.corpo:Lerp(PRETO, 0.3)), CFrame.new(0, -comp * 0.5 + 0.13, -0.12))
			for _, x in { -0.22, 0, 0.22 } do
				prender(perna, peca("Garra", Vector3.new(0.13, 0.15, 0.3), visual.detalhe), CFrame.new(x, -comp * 0.5 + 0.08, -grossura * 0.85))
			end
			if feroz then
				prender(perna, peca("Joelheira", Vector3.new(grossura * 0.8, 0.42, 0.2), visual.detalhe), CFrame.new(0, -comp * 0.05, -grossura * 0.52))
				prender(perna, peca("PontaJoelho", Vector3.new(0.2, 0.4, 0.3), visual.detalhe:Lerp(BRANCO, 0.3), "cunha"), CFrame.new(0, comp * 0.12, -grossura * 0.62))
			end
		end
	end

	-- BRAÇOS
	if emPe then
		local g = if feroz then 1.2 else 1 -- ferozes são mais fortes
		for i = 1, 2 do
			local lado = if i == 1 then -1 else 1
			local x = if feroz then 1.42 else 0.98
			local braco = prender(raiz, peca("Braco", Vector3.new(0.65 * g, 1.6, 0.65 * g), visual.corpo:Lerp(PRETO, 0.1)),
				CFrame.new(lado * x, 0.75, -0.1) * CFrame.Angles(math.rad(22), 0, math.rad(lado * 20)), CFrame.new(0, 0.6, 0), "Braco" .. i)
			prender(raiz, peca("Ombro", Vector3.new(0.95 * g, 0.75, 0.95 * g), visual.detalhe:Lerp(visual.corpo, if feroz then 0.1 else 0.5)), CFrame.new(lado * x, 0.95, 0) * CFrame.Angles(0, 0, if feroz then lado * -0.2 else 0))
			local mao = prender(braco, peca("Antebraco", Vector3.new(0.72 * g, 1.35, 0.72 * g), visual.corpo:Lerp(PRETO, 0.25)), CFrame.new(0, -0.7, 0) * CFrame.Angles(math.rad(35), 0, 0), CFrame.new(0, 0.5, 0))
			for _, gx in { -0.26, 0, 0.26 } do
				prender(mao, peca("Garra", Vector3.new(0.17, if feroz then 0.62 else 0.5, 0.2), if feroz then visual.detalhe:Lerp(BRANCO, 0.45) else visual.detalhe), CFrame.new(gx * g, -0.78, -0.12))
			end
			if feroz then
				for k = -1, 1 do -- pontas no ombro
					prender(raiz, peca("PontaOmbro", Vector3.new(0.24, 0.75 - math.abs(k) * 0.2, 0.3), visual.detalhe:Lerp(BRANCO, 0.35), "cunha"),
						CFrame.new(lado * (x + 0.2), 1.55 - math.abs(k) * 0.08, k * 0.36) * CFrame.Angles(0, 0, lado * -0.4))
				end
				prender(mao, peca("Bracelete", Vector3.new(1.02, 0.34, 1.02), visual.detalhe), CFrame.new(0, 0.12, 0))
				prender(mao, peca("Brilho", Vector3.new(1.06, 0.1, 1.06), visual.brilho, nil, Enum.Material.Neon), CFrame.new(0, 0.12, 0))
				prender(braco, peca("Rachadura", Vector3.new(0.1, 0.6, 0.06), visual.brilho, nil, Enum.Material.Neon), CFrame.new(lado * 0.1, -0.05, -0.4) * CFrame.Angles(0, 0, 0.5))
			end
		end
	end

	-- CAUDA (corrente de segmentos)
	local anterior: BasePart = raiz
	local cauda = visual.cauda or 0
	for i = 1, cauda do
		local t = 1 - (i - 1) / (cauda + 1)
		local c0 = if i == 1 then CFrame.new(0, if emPe then -0.8 else -0.05, if emPe then 0.55 else 1.05) else CFrame.new(0, 0, 0.3)
		local seg = prender(anterior, peca("Cauda", Vector3.new(0.75 * t, 0.7 * t, 0.85), visual.corpo:Lerp(PRETO, i * 0.03)),
			c0 * CFrame.Angles(math.rad(if i == 1 then (if emPe then 18 else 10) else -7), 0, 0), CFrame.new(0, 0, -0.3), "Cauda" .. i)
		if i == cauda then
			prender(seg, peca("PontaCauda", Vector3.new(0.35, 0.35, 0.7), visual.brilho, nil, Enum.Material.Neon), CFrame.new(0, 0, 0.45))
		end
		anterior = seg
	end

	-- ESPINHOS nas costas
	local espinhos = visual.espinhos or 0
	for i = 1, espinhos do
		local t = if espinhos == 1 then 0.5 else (i - 1) / (espinhos - 1)
		local alt = 0.55 + math.sin(t * math.pi) * 0.4
		local c0: CFrame
		if emPe then
			c0 = CFrame.new(0, 1 - 1.8 * t, 0.5 + math.sin(t * math.pi) * 0.22) * CFrame.Angles(math.rad(65), 0, 0)
		else
			c0 = CFrame.new(0, corpoTam.Y * 0.32 + math.sin(t * math.pi) * corpoTam.Y * 0.14, -0.8 + 1.7 * t) * CFrame.Angles(math.rad(18), 0, 0)
		end
		prender(corpo, peca("Espinho", Vector3.new(0.26, alt, 0.46), visual.detalhe, "cunha"), c0, CFrame.new(0, -alt * 0.35, 0))
	end

	-- ASAS
	if visual.asas then
		for i = 1, 2 do
			local lado = if i == 1 then -1 else 1
			local ombro = CFrame.new(lado * 0.55, if emPe then 0.8 else 0.5, if emPe then 0.6 else 0) * CFrame.Angles(0, 0, math.rad(lado * 28))
			local osso = prender(raiz, peca("Asa", Vector3.new(2.7, 0.24, 0.3), visual.detalhe), ombro, CFrame.new(-lado * 1.25, 0, 0), "Asa" .. i)
			-- membrana em gomos: larga perto do corpo, estreita na ponta
			for m = 0, 4 do
				local larg = 0.52
				local fundo = 1.9 - m * 0.3
				prender(osso, peca("Membrana", Vector3.new(larg + 0.12, 0.09, fundo), visual.brilho:Lerp(visual.corpo, 0.45 + (m % 2) * 0.12)),
					CFrame.new(lado * (-1.04 + m * larg), 0, fundo * 0.42) * CFrame.Angles(0, lado * m * 0.07, 0))
			end
			prender(osso, peca("GarraAsa", Vector3.new(0.18, 0.5, 0.18), visual.detalhe), CFrame.new(lado * 1.3, 0.2, 0))
		end
	end

	if visual.aura then
		local p = Instance.new("ParticleEmitter")
		p.Color = ColorSequence.new(visual.brilho)
		p.LightEmission = 0.8
		p.Rate = 18
		p.Lifetime = NumberRange.new(0.8, 1.4)
		p.Speed = NumberRange.new(1 * s, 2 * s)
		p.SpreadAngle = Vector2.new(180, 180)
		p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28 * s), NumberSequenceKeypoint.new(1, 0) })
		p.Transparency = NumberSequence.new(0.35)
		p.Parent = corpo
		local luz = Instance.new("PointLight")
		luz.Color = visual.brilho
		luz.Range = math.min(60, 7 * s)
		luz.Brightness = 1.2
		luz.Parent = corpo
	end

	modelo:SetAttribute("Escala", s)
	modelo:SetAttribute("Altura", (alturaPerna + corpoTam.Y + (if emPe then 1.4 else 0.8)) * s)
	modelo:SetAttribute("AlturaRaiz", (alturaPerna + corpoTam.Y / 2) * s)
	modelo:SetAttribute("AlturaPerna", alturaPerna * s)
	return modelo
end

-- Versão "viva": com Humanoid, pronta para andar no mundo.
function Construtor.criarViva(visual: any, escala: number, nome: string, vida: number, velocidade: number): (Model, Humanoid, BasePart)
	local modelo = Construtor.criar(visual, escala, nome)
	local hum = Instance.new("Humanoid")
	hum.RigType = Enum.HumanoidRigType.R15
	hum.AutomaticScalingEnabled = false
	hum.RequiresNeck = false
	hum.BreakJointsOnDeath = false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.HipHeight = modelo:GetAttribute("AlturaPerna") :: number
	hum.MaxHealth = vida
	hum.Health = vida
	hum.WalkSpeed = velocidade
	hum.UseJumpPower = true
	hum.JumpPower = 45 + escala * 5
	hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	hum.Parent = modelo
	local raiz = modelo.PrimaryPart :: BasePart
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") then
			p.CollisionGroup = "Criaturas"
		end
	end
	CollectionService:AddTag(modelo, "Criatura")
	return modelo, hum, raiz
end

return Construtor
