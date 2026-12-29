-- ANIMAIS: monta o corpo 3D de cada pet. Cada forma (1 a 4) ganha mais detalhes.
-- Tudo é feito com peças do próprio Roblox: nada para baixar e nada que possa ser bloqueado.
local Pets = require(script.Parent.Pets)
local Animais = {}

local BRANCO, PRETO = Color3.fromRGB(255, 255, 255), Color3.fromRGB(22, 18, 28)
local OURO = Color3.fromRGB(255, 200, 50)
local V, C, A = Vector3.new, CFrame.new, function(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- op: escala (tamanho final), dourado (versão fundida), mau (inimigo de olhos vermelhos)
function Animais.montar(e: any, forma: number, op: any?): Model
	local opcoes = op or {}
	local v = e.visual
	if opcoes.dourado then
		v = table.clone(v)
		v.cor = v.cor:Lerp(Color3.fromRGB(255, 200, 40), 0.72)
		v.barriga = v.barriga:Lerp(Color3.fromRGB(255, 240, 170), 0.6)
		v.detalhe = v.detalhe:Lerp(Color3.fromRGB(200, 120, 20), 0.5)
		if v.asa then
			v.asa = v.asa:Lerp(Color3.fromRGB(255, 225, 110), 0.6)
		end
	end
	local s = opcoes.escala or Pets.formas[forma].escala
	local brilho = if opcoes.mau then Color3.fromRGB(255, 45, 40) else Pets.elementos[e.elemento].cor
	local escuro = v.cor:Lerp(PRETO, 0.28)
	local modelo = Instance.new("Model")
	modelo.Name = e.nome

	-- cria uma peça presa ao pai. tipo: nil = arredondada, "bloco", "cunha", "cilindro"
	local function P(pai: BasePart, nome: string, tam: Vector3, cor: Color3, c0: CFrame, op: any?): BasePart
		local o = op or {}
		local p: any = Instance.new(if o.tipo == "cunha" then "WedgePart" else "Part")
		p.Name = nome
		p.Size = tam * s
		p.Color = cor
		p.Material = if o.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
		if o.tipo == "cilindro" then
			p.Shape = Enum.PartType.Cylinder
		elseif o.tipo == nil then
			local malha = Instance.new("SpecialMesh")
			malha.MeshType = Enum.MeshType.Sphere
			malha.Parent = p
		end
		local a = C(c0.Position * s) * c0.Rotation
		local c1: CFrame = o.c1 or C()
		local b = C(c1.Position * s) * c1.Rotation
		p.CFrame = pai.CFrame * a * b:Inverse()
		local j: any = Instance.new(if o.junta then "Motor6D" else "Weld")
		j.Name = o.junta or "Solda"
		j.Part0, j.Part1, j.C0, j.C1 = pai, p, a, b
		j.Parent = p
		p.Parent = modelo
		return p
	end

	local raiz = Instance.new("Part")
	raiz.Name = "HumanoidRootPart"
	raiz.Size = V(1.5, 1.5, 1.5) * s
	raiz.Transparency = 1
	raiz.CanCollide, raiz.CanTouch, raiz.CanQuery = false, false, false
	raiz.Anchored = true
	raiz.CFrame = C()
	raiz.Parent = modelo
	modelo.PrimaryPart = raiz

	local LADOS = { -1, 1 }
	-- olhos grandes e brilhantes
	local function olhos(cabeca: BasePart, x: number, y: number, z: number, t: number, giro: number?)
		for _, l in LADOS do
			local olho = P(cabeca, "Olho", V(t, t * 1.2, t * 0.5), BRANCO, C(l * x, y, z) * A(0, l * -(giro or 18), 0))
			local iris = P(olho, "Iris", V(t * 0.78, t * 0.98, t * 0.4), brilho:Lerp(PRETO, 0.15), C(0, -t * 0.03, -t * 0.1))
			local pupila = P(iris, "Pupila", V(t * 0.52, t * 0.74, t * 0.36), PRETO, C(0, 0, -t * 0.06))
			P(pupila, "Reflexo", V(t * 0.24, t * 0.24, t * 0.16), BRANCO, C(t * 0.1, t * 0.18, -t * 0.12), { neon = true })
			if forma >= 3 or opcoes.mau then -- olhar de bravo
				P(cabeca, "Sobrancelha", V(t * 1.25, t * 0.32, t * 0.6), escuro, C(l * x, y + t * 0.62, z - 0.03) * A(0, l * -(giro or 18), l * 20))
			end
		end
	end
	-- enfeites que aparecem conforme evolui
	local function enfeites(corpo: BasePart, cabeca: BasePart, corpoTam: Vector3, topo: number)
		if forma >= 3 then
			for _, l in LADOS do
				P(corpo, "Ombreira", V(0.55, 0.75, 0.95), v.detalhe, C(l * corpoTam.X * 0.46, corpoTam.Y * 0.18, -corpoTam.Z * 0.24) * A(0, 0, l * -18))
				for k = 0, 1 do
					P(corpo, "Ponta", V(0.2, 0.62 - k * 0.16, 0.24), v.detalhe:Lerp(BRANCO, 0.45), C(l * corpoTam.X * 0.54, corpoTam.Y * 0.42, -corpoTam.Z * (0.32 - k * 0.17)) * A(0, 0, l * -35))
				end
			end
			P(corpo, "Colar", V(corpoTam.X * 0.8, 0.3, 0.3), OURO, C(0, corpoTam.Y * 0.05, -corpoTam.Z * 0.44))
			P(corpo, "Joia", V(0.42, 0.46, 0.3), brilho, C(0, -corpoTam.Y * 0.08, -corpoTam.Z * 0.49), { neon = true })
		end
		if forma == 4 then
			-- coroa
			P(cabeca, "Coroa", V(0.2, 0.9, 0.9), OURO, C(0, topo, 0.05) * A(0, 0, 90), { tipo = "cilindro" })
			for k = 0, 5 do
				local a = k / 6 * math.pi * 2
				P(cabeca, "CoroaPonta", V(0.17, 0.46, 0.17), OURO, C(math.cos(a) * 0.38, topo + 0.24, 0.05 + math.sin(a) * 0.38))
				P(cabeca, "CoroaJoia", V(0.13, 0.13, 0.13), brilho, C(math.cos(a) * 0.38, topo + 0.48, 0.05 + math.sin(a) * 0.38), { neon = true })
			end
			-- marcas brilhantes
			for _, l in LADOS do
				for k = 0, 2 do
					P(corpo, "Marca", V(0.1, 0.5 - k * 0.08, 0.15), brilho, C(l * corpoTam.X * (0.485 - k * 0.02), 0.02 + k * 0.06, corpoTam.Z * (0.02 + k * 0.13)) * A(28, 0, l * -8), { neon = true })
				end
			end
			local particulas = Instance.new("ParticleEmitter")
			particulas.Color = ColorSequence.new(brilho)
			particulas.LightEmission = 0.8
			particulas.Rate = 14
			particulas.Lifetime = NumberRange.new(0.8, 1.5)
			particulas.Speed = NumberRange.new(1, 3)
			particulas.SpreadAngle = Vector2.new(180, 180)
			particulas.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35 * s), NumberSequenceKeypoint.new(1, 0) })
			particulas.Parent = corpo
			local luz = Instance.new("PointLight")
			luz.Color = brilho
			luz.Range = 14
			luz.Brightness = 1
			luz.Parent = corpo
		end
	end
	local function asas(corpo: BasePart, y: number, z: number, tam: number, corOsso: Color3, corAsa: Color3, penas: boolean)
		for i, l in LADOS do
			local osso = P(corpo, "Asa", V(1.9, 0.2, 0.26) * tam, corOsso, C(l * 0.4, y, z) * A(0, l * 12, l * 32), { junta = "Asa" .. i, c1 = C(-l * 0.85 * tam, 0, 0) })
			for k = 0, 4 do
				local comp = (if penas then 1.15 + k * 0.12 else 1.65 - k * 0.2) * tam
				P(osso, "Membrana", V(if penas then 0.36 else 0.52, 0.08, comp) * V(tam, tam, 1), corAsa:Lerp(corOsso, (k % 2) * 0.18),
					C(l * (-0.66 + k * 0.36) * tam, -0.02, comp * 0.42) * A(4, l * (if penas then 4 + k * 9 else k * 5), 0))
			end
			P(osso, "PontaAsa", V(0.16, 0.42, 0.16) * tam, v.detalhe, C(l * 0.92 * tam, 0.14 * tam, 0))
		end
	end
	local function rabo(corpo: BasePart, n: number, c0: CFrame, larg: number, comp: number, cor: Color3, curva: number, fim: number?): BasePart
		local anterior = corpo
		for k = 1, n do
			local t = 1 - (k - 1) / n * (1 - (fim or 0.3))
			anterior = P(anterior, "Cauda", V(larg * t, larg * t, comp * 1.35), cor, if k == 1 then c0 else C(0, 0, comp * 0.5) * A(curva, 0, 0), { junta = "Cauda" .. k, c1 = C(0, 0, -comp * 0.5) })
		end
		return anterior
	end

	local altura, topoCorpo = 1.5, 0.7 -- altura do centro do corpo; topo para o cavaleiro
	local voa = false
	local tipo = e.corpo

	if tipo == "quadrupede" then
		local g = v.gordo or 1
		local ph = v.pernas or 0.85
		local bebe = if forma == 1 then 1.28 else 1 -- filhote cabeçudo
		local ct = V(1.35 * g, 1.3 * g, 2.15)
		altura, topoCorpo = ph + ct.Y * 0.4, ct.Y * 0.48
		local corpo = P(raiz, "Corpo", ct, v.cor, C(), { junta = "Corpo" })
		P(corpo, "Peito", V(ct.X * 0.98, ct.Y * 1.02, 1.15), v.cor, C(0, 0.06, -0.5))
		P(corpo, "Quadril", V(ct.X * 0.96, ct.Y * 0.98, 1.1), v.cor, C(0, 0, 0.55))
		P(corpo, "Barriga", V(ct.X * 0.74, ct.Y * 0.72, 1.7), v.barriga, C(0, -ct.Y * 0.18, -0.12))
		P(corpo, "PeitoClaro", V(ct.X * 0.62, ct.Y * 0.7, 0.4), v.barriga, C(0, -0.05, -0.93))
		-- pernas
		for i = 1, 4 do
			local l = if i % 2 == 1 then -1 else 1
			local z = if i <= 2 then -0.62 else 0.68
			local perna = P(raiz, "Perna", V(0.46 * g, ph + 0.62, 0.5 * g), if v.meias then v.detalhe else v.cor, C(l * ct.X * 0.32, -ct.Y * 0.12, z), { junta = "Perna" .. i, c1 = C(0, (ph + 0.3) * 0.5, 0) })
			P(perna, "Coxa", V(0.56 * g, 0.75, 0.68 * g), v.cor, C(0, ph * 0.32, 0))
			local pe = P(perna, "Pata", V(0.54 * g, 0.32, 0.66 * g), if v.meias or v.touro or v.unicornio then v.detalhe else v.barriga, C(0, -(ph + 0.62) * 0.42, -0.1))
			for _, x in { -0.14, 0, 0.14 } do
				P(pe, "Dedo", V(0.13, 0.13, 0.18), if forma >= 3 then PRETO else v.detalhe:Lerp(BRANCO, 0.35), C(x * g, -0.05, -0.28 * g))
			end
		end
		-- pescoço e cabeça
		local alto = if v.unicornio then 0.55 else 0
		if alto > 0 then
			P(corpo, "Pescoco", V(0.75, 1.5, 0.85), v.cor, C(0, 0.65, -0.95) * A(-28, 0, 0))
		end
		local ht = V(1.28, 1.15, 1.15) * bebe
		local cabeca = P(raiz, "Head", ht, v.cor, C(0, 0.62 * g + alto + (bebe - 1), -1.1 - (g - 1) * 0.5 - alto * 0.3), { junta = "Cabeca", c1 = C(0, -0.1, 0.2) })
		for _, l in LADOS do
			P(cabeca, "Bochecha", V(0.52, 0.46, 0.5) * bebe, v.barriga, C(l * 0.36 * bebe, -0.22 * bebe, -0.3 * bebe))
		end
		local f = v.focinho or 0.35
		if not v.elefante then
			P(cabeca, "Focinho", V(0.62, 0.44, 0.45 + f * 0.8) * bebe, v.barriga, C(0, -0.2 * bebe, (-0.5 - f * 0.25) * bebe))
			P(cabeca, "Nariz", V(0.26, 0.19, 0.18) * bebe, if e.id == "coelho" then v.detalhe else PRETO, C(0, -0.06 * bebe, (-0.74 - f * 0.62) * bebe))
			P(cabeca, "Mandibula", V(0.46, 0.2, 0.4 + f * 0.6) * bebe, v.barriga:Lerp(PRETO, 0.08), C(0, -0.42 * bebe, (-0.42 - f * 0.22) * bebe), { junta = "Mandibula" })
			P(cabeca, "Boca", V(0.3, 0.06, 0.1) * bebe, Color3.fromRGB(200, 70, 90), C(0, -0.33 * bebe, (-0.72 - f * 0.42) * bebe))
			if v.sabre or forma >= 3 then
				local d = if v.sabre then 0.75 else 0.34
				for _, l in LADOS do
					P(cabeca, "Presa", V(0.13, d, 0.13), BRANCO, C(l * 0.19 * bebe, (-0.3 * bebe) - d * 0.42, (-0.6 - f * 0.42) * bebe))
				end
			end
		else
			local tromba = cabeca
			for k = 1, 6 do
				tromba = P(tromba, "Tromba", V(0.52 - k * 0.045, 0.5 - k * 0.045, 0.52), v.cor:Lerp(v.barriga, (k % 2) * 0.25), if k == 1 then C(0, -0.18, -0.5 * bebe) * A(-52, 0, 0) else C(0, 0, -0.17) * A(if k < 4 then -9 else 30, 0, 0), { c1 = C(0, 0, 0.17), junta = "Tromba" .. k })
			end
			for _, l in LADOS do
				local presa = P(cabeca, "Presa", V(0.2, 0.2, 0.85 + forma * 0.12), BRANCO, C(l * 0.42, -0.38, -0.62) * A(-12, l * 8, 0))
				P(presa, "PontaPresa", V(0.14, 0.14, 0.55), OURO, C(0, 0.1, -0.5) * A(28, 0, 0))
			end
		end
		olhos(cabeca, 0.33 * bebe, 0.12 * bebe, -0.47 * bebe, 0.36 * bebe)
		-- orelhas
		for i, l in LADOS do
			local o = v.orelha
			if o == "longa" then
				local or1 = P(cabeca, "Orelha", V(0.34, 1.35, 0.24), v.cor, C(l * 0.27, 0.5 * bebe, 0.05) * A(8, 0, l * -12), { junta = "Orelha" .. i, c1 = C(0, -0.55, 0) })
				P(or1, "OrelhaDentro", V(0.19, 1.05, 0.12), v.detalhe, C(0, 0, -0.09))
			elseif o == "ponta" then
				local or1 = P(cabeca, "Orelha", V(0.44, 0.72, 0.24), v.cor, C(l * 0.38 * bebe, 0.44 * bebe, 0.05) * A(0, 0, l * -18), { junta = "Orelha" .. i, c1 = C(0, -0.2, 0) })
				P(or1, "OrelhaDentro", V(0.26, 0.5, 0.12), v.detalhe:Lerp(Color3.fromRGB(255, 170, 180), 0.5), C(0, -0.02, -0.09))
				P(or1, "OrelhaPonta", V(0.2, 0.32, 0.2), v.detalhe, C(0, 0.26, 0))
			elseif o == "caida" then
				P(cabeca, "Orelha", V(0.28, 0.85, 0.5), v.detalhe, C(l * 0.6 * bebe, 0.25 * bebe, 0.05) * A(0, 0, l * 22), { junta = "Orelha" .. i, c1 = C(0, 0.25, 0) })
			elseif o == "redonda" then
				local or1 = P(cabeca, "Orelha", V(0.46, 0.46, 0.24), v.cor, C(l * 0.46 * bebe, 0.5 * bebe, 0.08))
				P(or1, "OrelhaDentro", V(0.28, 0.28, 0.12), v.detalhe, C(0, 0, -0.09))
			else -- elefante
				local or1 = P(cabeca, "Orelha", V(1.2, 1.4, 0.18), v.cor, C(l * 0.55, 0.1, 0.12) * A(0, l * 28, l * 8), { junta = "Orelha" .. i, c1 = C(-l * 0.5, 0, 0) })
				P(or1, "OrelhaDentro", V(0.9, 1.05, 0.1), v.barriga, C(0, 0, -0.06))
			end
		end
		-- jubas
		if v.juba then
			local n = 13
			for k = 0, n - 1 do
				local a = k / n * math.pi * 2
				local r = 0.62 * bebe
				local t = 0.55 + v.juba * 0.5
				P(cabeca, "Juba", V(0.42, t, 0.5), if k % 2 == 0 then v.detalhe else v.detalhe:Lerp(v.cor, 0.35), C(math.sin(a) * r, math.cos(a) * r - 0.05, 0.28) * A(0, 0, -math.deg(a)))
			end
			P(corpo, "JubaPeito", V(1.2, 1.25, 0.8), v.detalhe, C(0, 0.05, -0.72))
		end
		if v.unicornio then
			for k = 0, 4 do
				P(cabeca, "Chifre", V(0.27 - k * 0.045, 0.27, 0.27 - k * 0.045), if k % 2 == 0 then OURO else BRANCO, C(0, 0.6 + k * 0.19, -0.3 - k * 0.07), { neon = forma == 4 })
			end
			local arco = { Color3.fromRGB(255, 110, 200), Color3.fromRGB(170, 120, 255), Color3.fromRGB(110, 210, 255) }
			for k = 0, 6 do
				P(cabeca, "Crina", V(0.34, 0.62, 0.5), arco[k % 3 + 1], C(0, 0.5 - k * 0.24, 0.42 + k * 0.1) * A(25, 0, 0))
			end
		end
		if v.touro then
			for _, l in LADOS do
				local ch = P(cabeca, "Chifre", V(0.72, 0.26, 0.26), Color3.fromRGB(245, 230, 200), C(l * 0.72, 0.36, 0) * A(0, 0, l * 18))
				P(ch, "PontaChifre", V(0.5, 0.17, 0.17), BRANCO, C(l * 0.38, 0.17, 0) * A(0, 0, l * 48))
			end
			P(cabeca, "Argola", V(0.08, 0.3, 0.3), OURO, C(0, -0.25, -1.12) * A(0, 90, 0), { tipo = "cilindro" })
			for k = 0, 3 do
				P(corpo, "Rachadura", V(0.7, 0.12, 0.12), brilho, C((k % 2 - 0.5) * 0.4, ct.Y * 0.47, -0.6 + k * 0.4) * A(0, k * 50, 0), { neon = true })
			end
		end
		-- pelagem
		if v.listras then
			for k = 0, 4 do
				P(corpo, "Listra", V(ct.X * 1.01, ct.Y * 0.62, 0.15), v.detalhe, C(0, ct.Y * 0.215, -0.72 + k * 0.36))
			end
			for k = -1, 1 do
				P(cabeca, "Listra", V(0.1, 0.12, 0.42), v.detalhe, C(k * 0.2, (0.53 - math.abs(k) * 0.05) * bebe, -0.12))
			end
		elseif v.manchas then
			P(corpo, "Mancha", V(0.9, 0.7, 0.9), v.detalhe, C(0.28, 0.32, 0.35))
			P(cabeca, "Mancha", V(0.55, 0.6, 0.35), v.detalhe, C(0.33 * bebe, 0.17 * bebe, -0.36 * bebe))
		end
		-- caudas
		local tr = C(0, ct.Y * 0.15, ct.Z * 0.46)
		if v.cauda == "pompom" then
			P(corpo, "Cauda", V(0.55, 0.55, 0.5), v.barriga, tr * C(0, 0, 0.12))
		elseif v.cauda == "longa" then
			local fim = rabo(corpo, 5, tr * A(-38, 0, 0), 0.26, 0.42, v.cor, -10, 0.8)
			P(fim, "PontaCauda", V(0.28, 0.28, 0.4), v.detalhe, C(0, 0, 0.18))
		elseif v.cauda == "fofa" then
			local r1 = P(corpo, "Cauda", V(0.62, 0.62, 1.4), v.cor, tr * A(-38, 0, 0), { junta = "Cauda1", c1 = C(0, 0, -0.6) })
			P(r1, "CaudaMeio", V(0.72, 0.72, 0.9), v.cor, C(0, 0.03, 0.15))
			P(r1, "PontaCauda", V(0.5, 0.5, 0.75), if v.juba then v.detalhe else v.barriga, C(0, 0.05, 0.62))
		elseif v.cauda == "crina" then
			for k = 0, 4 do
				P(corpo, "Cauda", V(0.34, 0.34, 1.25), ({ Color3.fromRGB(255, 110, 200), Color3.fromRGB(170, 120, 255), Color3.fromRGB(110, 210, 255) })[k % 3 + 1], tr * C((k - 2) * 0.1, 0, 0) * A(48 - math.abs(k - 2) * 8, (k - 2) * 8, 0), { junta = "Cauda" .. k + 1, c1 = C(0, 0, -0.55) })
			end
		elseif v.cauda == "tufo" then
			local fim = rabo(corpo, 4, tr * A(20, 0, 0), 0.2, 0.36, v.cor, -14, 0.9)
			P(fim, "PontaCauda", V(0.4, 0.4, 0.5), v.detalhe, C(0, 0, 0.25))
		else
			P(corpo, "Cauda", V(0.3, 0.3, 0.8), v.cor, tr * A(-50, 0, 0), { junta = "Cauda1", c1 = C(0, 0, -0.3) })
		end
		enfeites(corpo, cabeca, ct, 0.62 * bebe + 0.02)
		if forma == 4 then
			asas(corpo, ct.Y * 0.36, -0.2, 1.15, OURO, brilho:Lerp(BRANCO, 0.35), true)
		end

	elseif tipo == "dragao" then
		local bebe = if forma == 1 then 1.35 else 1
		local ct = V(1.35, 1.35, 2.2)
		altura, topoCorpo = 1.35, 0.6
		local corpo = P(raiz, "Corpo", ct, v.cor, C(), { junta = "Corpo" })
		P(corpo, "Peito", V(1.3, 1.4, 1.2), v.cor, C(0, 0.1, -0.5))
		for k = 0, 4 do -- placas da barriga
			P(corpo, "Barriga", V(0.95 - math.abs(k - 2) * 0.08, 0.5, 0.52), v.barriga:Lerp(v.cor, (k % 2) * 0.16), C(0, -0.48 + math.abs(k - 2) * 0.05, -0.8 + k * 0.38))
		end
		for i = 1, 4 do
			local l = if i % 2 == 1 then -1 else 1
			local z = if i <= 2 then -0.65 else 0.65
			local perna = P(raiz, "Perna", V(0.5, 1.35, 0.55), v.cor, C(l * 0.5, -0.15, z), { junta = "Perna" .. i, c1 = C(0, 0.45, 0) })
			P(perna, "Coxa", V(0.68, 0.95, 0.85), v.cor, C(l * 0.04, 0.3, 0.05))
			local pe = P(perna, "Pata", V(0.6, 0.32, 0.78), escuro, C(0, -0.6, -0.13))
			for _, x in { -0.18, 0, 0.18 } do
				P(pe, "Garra", V(0.15, 0.17, 0.34), v.detalhe, C(x, -0.04, -0.38))
			end
		end
		local p1 = P(corpo, "Pescoco", V(0.88, 1.15, 0.9), v.cor, C(0, 0.62, -0.95) * A(-32, 0, 0))
		P(p1, "PescocoClaro", V(0.6, 1.02, 0.4), v.barriga, C(0, 0, -0.3))
		local ht = V(1.12, 0.98, 1.2) * bebe
		local cabeca = P(raiz, "Head", ht, v.cor, C(0, 1.32 + (bebe - 1) * 0.4, -1.42), { junta = "Cabeca", c1 = C(0, -0.1, 0.25) })
		P(cabeca, "Focinho", V(0.78, 0.5, 0.95) * bebe, v.cor, C(0, -0.1 * bebe, -0.62 * bebe))
		P(cabeca, "FocinhoTopo", V(0.5, 0.24, 0.8) * bebe, escuro, C(0, 0.12 * bebe, -0.6 * bebe))
		local queixo = P(cabeca, "Mandibula", V(0.64, 0.24, 0.95) * bebe, v.barriga, C(0, -0.32 * bebe, -0.18 * bebe) * A(-12, 0, 0), { junta = "Mandibula", c1 = C(0, 0, 0.38 * bebe) })
		P(cabeca, "Garganta", V(0.5, 0.22, 0.75) * bebe, Color3.fromRGB(165, 40, 60), C(0, -0.24 * bebe, -0.5 * bebe))
		for _, l in LADOS do
			P(cabeca, "Narina", V(0.11, 0.09, 0.1) * bebe, PRETO, C(l * 0.15 * bebe, 0.08 * bebe, -1.02 * bebe))
			for k = 0, 2 do
				P(cabeca, "Dente", V(0.1, 0.24 - k * 0.03, 0.1) * bebe, BRANCO, C(l * (0.2 + k * 0.05) * bebe, -0.33 * bebe, (-0.95 + k * 0.2) * bebe))
			end
			P(queixo, "Dente", V(0.1, 0.22, 0.1) * bebe, BRANCO, C(l * 0.2 * bebe, 0.15 * bebe, -0.36 * bebe))
			-- chifres curvos
			local ch = P(cabeca, "Chifre", V(0.27, 0.27, 0.72), v.detalhe, C(l * 0.32 * bebe, 0.4 * bebe, 0.28 * bebe) * A(-38, l * 14, 0), { c1 = C(0, 0, -0.25) })
			local ch2 = P(ch, "Chifre", V(0.19, 0.19, 0.55 + forma * 0.08), v.detalhe:Lerp(BRANCO, 0.25), C(0, 0, 0.28) * A(24, 0, 0), { c1 = C(0, 0, -0.2) })
			if forma >= 3 then
				P(ch2, "Chifre", V(0.12, 0.12, 0.45), BRANCO, C(0, 0, 0.3) * A(24, 0, 0), { c1 = C(0, 0, -0.16) })
				P(cabeca, "ChifreLado", V(0.16, 0.16, 0.55), v.detalhe, C(l * 0.52, 0.02, 0.35) * A(-8, l * 38, 0), { c1 = C(0, 0, -0.2) })
			end
			P(cabeca, "OrelhaBarbatana", V(0.1, 0.5, 0.62) * bebe, v.asa, C(l * 0.55 * bebe, 0.08 * bebe, 0.3 * bebe) * A(-25, l * 38, 0))
		end
		olhos(cabeca, 0.4 * bebe, 0.2 * bebe, -0.33 * bebe, 0.34 * bebe, 34)
		-- crista do pescoço até a cauda
		for k = 0, 2 do
			P(p1, "Crista", V(0.13, 0.42, 0.36), v.asa, C(0, 0.4 - k * 0.32, 0.44) * A(62, 0, 0))
		end
		for k = 0, 4 do
			P(corpo, "Crista", V(0.14, 0.56 - math.abs(k - 1.5) * 0.06, 0.42), v.asa, C(0, 0.72 - (if k > 2 then (k - 2) * 0.08 else 0), -0.45 + k * 0.35) * A(24, 0, 0))
		end
		local n = 7
		local seg = corpo
		for k = 1, n do
			local t = 1 - (k - 1) / (n + 1.5)
			seg = P(seg, "Cauda", V(0.82 * t, 0.78 * t, 0.68), v.cor, if k == 1 then C(0, -0.05, 0.9) * A(12, 0, 0) else C(0, 0, 0.22) * A(-7, 0, 0), { junta = "Cauda" .. k, c1 = C(0, 0, -0.22) })
			P(seg, "Crista", V(0.12, 0.36 * t + 0.08, 0.3), v.asa, C(0, 0.42 * t, 0.05) * A(28, 0, 0))
		end
		for _, l in LADOS do
			P(seg, "PontaCauda", V(0.55, 0.12, 0.62), v.asa, C(l * 0.17, 0, 0.42) * A(0, l * 32, 0))
		end
		asas(corpo, 0.5, -0.3, if forma == 1 then 0.75 else 1.1 + forma * 0.13, escuro, v.asa, false)
		enfeites(corpo, cabeca, ct, 0.52 * bebe)

	elseif tipo == "ave" then
		local ct = V(1.35, 1.6, 1.3)
		altura, topoCorpo = 1.15, 0.7
		voa = v.voa == true
		local corpo = P(raiz, "Corpo", ct, v.cor, C() * A(if voa then -18 else 0, 0, 0), { junta = "Corpo" })
		P(corpo, "Barriga", V(1.08, 1.32, 0.9), v.barriga, C(0, -0.08, -0.28))
		if not v.nadadeira then
			for k = 0, 5 do
				P(corpo, "Pena", V(0.24, 0.3, 0.14), v.asa, C(((k % 3) - 1) * 0.26, 0.05 - math.floor(k / 3) * 0.32, -0.7))
			end
		end
		local ht = if v.coruja then V(1.35, 1.1, 1.1) else V(1.1, 1.02, 1.05)
		local cabeca = P(raiz, "Head", ht, v.cor, C(0, 0.98, -0.12), { junta = "Cabeca", c1 = C(0, -0.1, 0.1) })
		if v.coruja or v.nadadeira then
			for _, l in LADOS do
				P(cabeca, "Rosto", V(0.66, 0.74, 0.3), v.barriga, C(l * 0.27, -0.02, -0.4) * A(0, l * -14, 0))
			end
		end
		olhos(cabeca, if v.coruja then 0.3 else 0.27, 0.08, if v.coruja or v.nadadeira then -0.53 else -0.42, if v.coruja then 0.46 else 0.32)
		P(cabeca, "Bico", V(0.36, 0.27, if v.coruja then 0.34 else 0.62), v.detalhe, C(0, -0.12, -0.62) * A(-8, 0, 0))
		P(cabeca, "Mandibula", V(0.28, 0.14, 0.42), v.detalhe:Lerp(PRETO, 0.2), C(0, -0.25, -0.56), { junta = "Mandibula" })
		for i, l in LADOS do
			local pe = P(raiz, "Perna", V(0.18, 0.62, 0.18), v.detalhe, C(l * 0.32, -0.62, 0.02), { junta = "Perna" .. i, c1 = C(0, 0.2, 0) })
			for _, a in { -26, 0, 26 } do
				P(pe, "Garra", V(0.17, 0.13, 0.5), v.detalhe, C(0, -0.3, -0.05) * A(0, a, 0), { c1 = C(0, 0, 0.16) })
			end
			if v.coruja then
				P(cabeca, "Orelha", V(0.24, 0.55, 0.2), v.asa, C(l * 0.45, 0.52, 0) * A(0, 0, l * -32))
			end
			if v.nadadeira then
				P(corpo, "Asa", V(0.24, 1.2, 0.6), v.asa, C(l * 0.66, 0.35, 0) * A(0, 0, l * 16), { junta = "Asa" .. i, c1 = C(0, 0.45, 0) })
			end
		end
		if not v.nadadeira then
			asas(corpo, 0.35, 0.05, if voa then 1.4 else 1, v.cor, v.asa, true)
		end
		if v.crista or forma >= 3 then
			for k = -1, 2 do
				P(cabeca, "Crista", V(0.17, 0.75 - math.abs(k) * 0.1, 0.24), if k % 2 == 0 then v.detalhe else v.asa, C(0, 0.5, 0.1 + k * 0.15) * A(28 + k * 16, 0, 0), { c1 = C(0, -0.25, 0) })
			end
		end
		local np = if voa then 5 else 3
		for k = 1, np do
			local x = k - (np + 1) / 2
			local comp = if voa then 2.1 - math.abs(x) * 0.25 elseif v.nadadeira then 0.45 else 0.95
			local pena = P(corpo, "Cauda", V(0.34, 0.12, comp), if k % 2 == 0 then v.asa else v.cor, C(x * 0.17, -0.5, 0.45) * A(24, x * 13, 0), { junta = "Cauda" .. k, c1 = C(0, 0, -comp * 0.42) })
			if voa then
				P(pena, "PontaCauda", V(0.38, 0.16, 0.5), v.detalhe, C(0, 0, comp * 0.42), { neon = true })
			end
		end
		enfeites(corpo, cabeca, ct, 0.54)

	elseif tipo == "serpente" then
		altura, topoCorpo = 0.55, 0.4
		local corpo = P(raiz, "Corpo", V(0.95, 0.85, 1.1), v.cor, C(0, 0, 0.1), { junta = "Corpo" })
		-- corpo ondulado para trás
		local seg = corpo
		for k = 1, 9 do
			local t = 1 - (k - 1) / 11
			seg = P(seg, "Cauda", V(0.9 * t, 0.82 * t, 0.85), if k % 2 == 0 then v.detalhe:Lerp(v.cor, 0.35) else v.cor, C(0, 0, 0.3) * A(0, if k % 4 < 2 then 30 else -30, 0), { junta = "Cauda" .. k, c1 = C(0, 0, -0.3) })
			P(seg, "Barriga", V(0.7 * t, 0.4 * t, 0.7), v.barriga, C(0, -0.24 * t, 0))
		end
		P(seg, "PontaCauda", V(0.2, 0.2, 0.55), v.detalhe, C(0, 0, 0.4))
		-- pescoço erguido
		local pes = corpo
		for k = 1, 4 do
			pes = P(pes, "Pescoco", V(0.88, 0.85, 0.72), v.cor, if k == 1 then C(0, 0.1, -0.3) * A(48, 0, 0) else C(0, 0, -0.27) * A(if k < 4 then 12 else -20, 0, 0), { c1 = C(0, 0, 0.27) })
			P(pes, "BarrigaPlaca", V(0.66, 0.4, 0.56), v.barriga, C(0, -0.25, 0))
		end
		local cabeca = P(raiz, "Head", V(1.12, 0.85, 1.3), v.cor, C(0, 1.72, -0.95), { junta = "Cabeca", c1 = C(0, 0, 0.3) })
		P(cabeca, "Focinho", V(0.9, 0.52, 0.8), v.cor, C(0, -0.08, -0.5))
		P(cabeca, "Mandibula", V(0.78, 0.22, 1), v.barriga, C(0, -0.3, -0.05) * A(-14, 0, 0), { junta = "Mandibula", c1 = C(0, 0, 0.35) })
		for _, l in LADOS do
			P(cabeca, "Presa", V(0.11, 0.42, 0.11), BRANCO, C(l * 0.22, -0.4, -0.72))
			P(cabeca, "Lingua", V(0.07, 0.05, 0.4), Color3.fromRGB(255, 60, 90), C(l * 0.05, -0.28, -1.05) * A(-10, l * -14, 0))
			if v.capelo then
				P(cabeca, "Capelo", V(0.95, 1.55, 0.3), v.cor, C(l * 0.42, -0.55, 0.42) * A(-8, l * 10, l * 10))
				P(cabeca, "CapeloDentro", V(0.6, 1.1, 0.16), v.detalhe, C(l * 0.42, -0.55, 0.3) * A(-8, l * 10, l * 10))
			end
			if v.chifres or forma >= 3 then
				P(cabeca, "Chifre", V(0.2, 0.2, 0.85), v.detalhe, C(l * 0.34, 0.32, 0.4) * A(-30, l * 16, 0))
			end
		end
		olhos(cabeca, 0.4, 0.17, -0.4, 0.32, 32)
		enfeites(corpo, cabeca, V(0.95, 0.9, 1.1), 0.46)

	elseif tipo == "aranha" then
		altura, topoCorpo = 0.95, 0.5
		local corpo = P(raiz, "Corpo", V(1.25, 0.9, 1.3), v.cor, C(), { junta = "Corpo" })
		local cabeca = P(raiz, "Head", V(1.1, 0.9, 0.95), v.cor, C(0, 0.1, -0.85), { junta = "Cabeca" })
		olhos(cabeca, 0.24, 0.12, -0.4, 0.34)
		for _, l in LADOS do
			P(cabeca, "OlhoExtra", V(0.18, 0.18, 0.14), v.detalhe, C(l * 0.44, 0.24, -0.26), { neon = true })
			P(cabeca, "OlhoExtra", V(0.15, 0.15, 0.12), v.detalhe, C(l * 0.15, 0.38, -0.3), { neon = true })
			P(cabeca, "Presa", V(0.17, 0.45, 0.17), v.detalhe, C(l * 0.17, -0.42, -0.36) * A(14, 0, l * -8))
		end
		if v.ferrao then
			local seg = corpo
			for k = 1, 7 do
				seg = P(seg, "Cauda", V(0.62 - k * 0.04, 0.6 - k * 0.04, 0.68), if k % 2 == 0 then v.barriga else v.cor, if k == 1 then C(0, 0.1, 0.5) * A(-12, 0, 0) else C(0, 0, 0.25) * A(-29, 0, 0), { junta = "Cauda" .. k, c1 = C(0, 0, -0.25) })
			end
			P(seg, "Ferrao", V(0.42, 0.42, 0.5), v.detalhe, C(0, 0, 0.35))
			P(seg, "FerraoPonta", V(0.16, 0.16, 0.6), brilho, C(0, -0.1, 0.7) * A(35, 0, 0), { neon = true })
			for i, l in LADOS do -- pinças
				local br = P(cabeca, "Braco", V(0.3, 0.3, 1), v.cor, C(l * 0.42, -0.1, -0.2) * A(0, l * -38, 0), { junta = "Pinca" .. i, c1 = C(0, 0, 0.45) })
				local pin = P(br, "Pinca", V(0.6, 0.42, 0.72), v.detalhe, C(0, 0, -0.7) * A(0, l * 45, 0))
				for _, q in LADOS do
					P(pin, "PincaDedo", V(0.18, 0.22, 0.62), v.detalhe, C(q * 0.18, 0, -0.45) * A(0, q * 10, 0))
				end
			end
		else
			local abd = P(corpo, "Abdomen", V(1.75, 1.5, 1.85), v.cor, C(0, 0.28, 1.15) * A(-12, 0, 0), { junta = "Cauda1", c1 = C(0, 0, 0) })
			for k = 0, 2 do
				P(abd, "Desenho", V(0.65 - k * 0.15, 0.28, 0.4), v.detalhe, C(0, 0.7 - k * 0.1, -0.3 + k * 0.42), { neon = forma >= 3 })
			end
			P(abd, "Barriga", V(1.45, 0.9, 1.5), v.barriga, C(0, -0.32, 0))
		end
		for i = 1, 8 do
			local l = if i % 2 == 1 then -1 else 1
			local f = math.floor((i - 1) / 2)
			local coxa = P(raiz, "Perna", V(1.25, 0.24, 0.26), v.cor, C(l * 0.45, 0, -0.45 + f * 0.32) * A(0, l * (32 - f * 24), 0) * A(0, 0, l * 32), { junta = "Pata" .. i, c1 = C(-l * 0.5, 0, 0) })
			local can = P(coxa, "Canela", V(1.75, 0.18, 0.2), escuro, C(l * 0.55, 0, 0) * A(0, 0, l * -94), { c1 = C(-l * 0.75, 0, 0) })
			P(coxa, "Joelho", V(0.32, 0.32, 0.32), v.detalhe, C(l * 0.57, 0, 0))
			P(can, "Ponta", V(0.4, 0.13, 0.13), v.detalhe, C(l * 0.75, 0, 0))
		end
		enfeites(corpo, cabeca, V(1.2, 0.95, 1.3), 0.5)

	elseif tipo == "tartaruga" then
		altura, topoCorpo = 0.95, 1
		local corpo = P(raiz, "Corpo", V(2, 1, 2.35), v.barriga, C(0, -0.1, 0), { junta = "Corpo" })
		P(corpo, "BordaCasco", V(2.45, 0.42, 2.8), v.detalhe, C(0, 0.1, 0))
		P(corpo, "Casco", V(2.2, 1.95, 2.5), v.casco, C(0, 0.25, 0))
		for k = 0, 6 do -- placas do casco
			local a = k / 6 * math.pi * 2
			local c0 = if k == 6 then C(0, 1.2, 0) else C(math.cos(a) * 0.72, 0.85, math.sin(a) * 0.82) * CFrame.Angles(math.sin(a) * 0.72, 0, -math.cos(a) * 0.72)
			P(corpo, "Placa", V(0.72, 0.18, 0.78), v.casco:Lerp(BRANCO, 0.25), c0)
			if forma >= 2 then
				P(corpo, "Espinho", V(0.24, 0.42 + forma * 0.12, 0.24), if forma == 4 then brilho else v.detalhe:Lerp(BRANCO, 0.4), c0 * C(0, 0.22, 0), { neon = forma == 4 })
			end
		end
		for i = 1, 4 do
			local l = if i % 2 == 1 then -1 else 1
			local pe = P(raiz, "Perna", V(0.65, 0.95, 0.7), v.cor, C(l * 0.8, -0.25, if i <= 2 then -0.85 else 0.85), { junta = "Perna" .. i, c1 = C(0, 0.25, 0) })
			for _, x in { -0.18, 0, 0.18 } do
				P(pe, "Garra", V(0.14, 0.14, 0.22), BRANCO, C(x, -0.35, -0.3))
			end
		end
		P(corpo, "Pescoco", V(0.62, 0.62, 1), v.cor, C(0, 0.12, -1.3) * A(22, 0, 0))
		local cabeca = P(raiz, "Head", V(1.08, 0.98, 1.1), v.cor, C(0, 0.42, -1.75), { junta = "Cabeca", c1 = C(0, 0, 0.2) })
		olhos(cabeca, 0.3, 0.14, -0.4, 0.34)
		P(cabeca, "Bico", V(0.62, 0.34, 0.45), v.cor:Lerp(BRANCO, 0.2), C(0, -0.16, -0.48))
		P(cabeca, "Mandibula", V(0.52, 0.16, 0.4), v.barriga, C(0, -0.34, -0.36), { junta = "Mandibula" })
		P(corpo, "Cauda", V(0.32, 0.32, 0.75), v.cor, C(0, -0.05, 1.35), { junta = "Cauda1" })
		enfeites(corpo, cabeca, V(1.7, 1, 2.35), 0.5)

	elseif tipo == "peixe" then
		altura, topoCorpo, voa = 1.4, 0.75, true
		local corpo = P(raiz, "Corpo", V(1.35, 1.4, 2.7), v.cor, C(), { junta = "Corpo" })
		P(corpo, "Barriga", V(1.18, 1.05, 2.4), v.barriga, C(0, -0.22, -0.05))
		local cabeca = P(raiz, "Head", V(1.2, 1.15, 1.6), v.cor, C(0, 0.05, -1.15), { junta = "Cabeca", c1 = C(0, 0, 0.4) })
		P(cabeca, "Focinho", V(0.85, 0.6, 1), v.cor, C(0, 0.12, -0.6))
		P(cabeca, "Garganta", V(0.72, 0.42, 0.7), Color3.fromRGB(150, 35, 60), C(0, -0.26, -0.5))
		local queixo = P(cabeca, "Mandibula", V(0.85, 0.26, 1), v.barriga, C(0, -0.4, 0) * A(-16, 0, 0), { junta = "Mandibula", c1 = C(0, 0, 0.4) })
		for k = -3, 3 do
			P(cabeca, "Dente", V(0.12, 0.24, 0.1), BRANCO, C(k * 0.1, -0.2, -0.98 + math.abs(k) * 0.07))
			P(queixo, "Dente", V(0.11, 0.2, 0.1), BRANCO, C(k * 0.1, 0.15, -0.42 + math.abs(k) * 0.06))
		end
		olhos(cabeca, 0.5, 0.18, -0.32, 0.3, 58)
		P(corpo, "Barbatana", V(0.16, 1.2, 0.75), v.detalhe, C(0, 0.82, 0.12) * A(32, 0, 0))
		for i, l in LADOS do
			P(corpo, "Asa", V(1.35, 0.14, 0.62), v.detalhe, C(l * 0.5, -0.25, -0.3) * A(0, l * -28, l * -18), { junta = "Asa" .. i, c1 = C(-l * 0.55, 0, 0) })
			for k = 0, 2 do
				P(corpo, "Guelra", V(0.07, 0.48, 0.09), v.detalhe, C(l * 0.63, 0, -0.55 + k * 0.18) * A(14, 0, 0), { neon = true })
			end
		end
		local seg = corpo
		for k = 1, 3 do
			seg = P(seg, "Cauda", V(1 - k * 0.24, 1.05 - k * 0.24, 0.85), v.cor, if k == 1 then C(0, 0, 1.1) else C(0, 0, 0.28), { junta = "Cauda" .. k, c1 = C(0, 0, -0.28) })
		end
		P(seg, "Leque", V(0.14, 1.25, 0.5), v.detalhe, C(0, 0.42, 0.5) * A(38, 0, 0))
		P(seg, "Leque", V(0.14, 0.9, 0.42), v.detalhe, C(0, -0.32, 0.45) * A(-38, 0, 0))
		for k = 0, 9 do -- estrelas na pele
			P(corpo, "Estrela", V(0.1, 0.1, 0.1), BRANCO, C((if k % 2 == 0 then -1 else 1) * (0.48 + (k % 3) * 0.05), 0.42 - (k % 3) * 0.13, -0.8 + k * 0.19), { neon = true })
		end
		enfeites(corpo, cabeca, V(1.3, 1.3, 2.3), 0.6)

	elseif tipo == "dino" then
		altura, topoCorpo = 1.95, 0.75
		local bebe = if forma == 1 then 1.2 else 1
		local corpo = P(raiz, "Corpo", V(1.35, 1.5, 2.1), v.cor, C(0, 0, 0) * A(12, 0, 0), { junta = "Corpo" })
		P(corpo, "Barriga", V(1.08, 1.12, 1.85), v.barriga, C(0, -0.25, -0.14))
		P(corpo, "Pescoco", V(1, 1.3, 1.05), v.cor, C(0, 0.55, -0.85) * A(-35, 0, 0))
		local cabeca = P(raiz, "Head", V(1.2, 1.1, 1.3) * bebe, v.cor, C(0, 1.25, -1.5), { junta = "Cabeca", c1 = C(0, 0, 0.35) })
		P(cabeca, "Focinho", V(0.98, 0.68, 1.35) * bebe, v.cor, C(0, 0, -0.68) * C(0, -0.02, 0))
		P(cabeca, "Garganta", V(0.72, 0.4, 1.05) * bebe, Color3.fromRGB(150, 35, 55), C(0, -0.3, -0.55))
		local queixo = P(cabeca, "Mandibula", V(0.84, 0.32, 1.45) * bebe, v.barriga, C(0, -0.42, 0.05) * A(-17, 0, 0), { junta = "Mandibula", c1 = C(0, 0, 0.55) })
		for _, l in LADOS do
			for k = 0, 4 do
				P(cabeca, "Dente", V(0.13, 0.34 - (k % 2) * 0.1, 0.13) * bebe, BRANCO, C(l * (0.2 + k * 0.045) * bebe, -0.34 * bebe, (-1.22 + k * 0.2) * bebe))
				if k < 4 then
					P(queixo, "Dente", V(0.12, 0.26, 0.12) * bebe, BRANCO, C(l * (0.18 + k * 0.045) * bebe, 0.2 * bebe, (-0.6 + k * 0.2) * bebe))
				end
			end
			P(cabeca, "Narina", V(0.15, 0.13, 0.15), PRETO, C(l * 0.18, 0.2 * bebe, -1.25 * bebe))
			P(cabeca, "Crista", V(0.25, 0.3, 0.62), v.detalhe, C(l * 0.34 * bebe, 0.46 * bebe, -0.12) * A(12, 0, 0))
		end
		olhos(cabeca, 0.48 * bebe, 0.2 * bebe, -0.3 * bebe, 0.32 * bebe, 46)
		for i, l in LADOS do
			local coxa = P(raiz, "Perna", V(0.78, 1.45, 1.05), v.cor, C(l * 0.58, -0.05, 0.3), { junta = "Perna" .. i, c1 = C(0, 0.45, 0) })
			local can = P(coxa, "Canela", V(0.46, 1.1, 0.5), escuro, C(0, -0.72, 0.12) * A(-10, 0, 0))
			local pe = P(can, "Pata", V(0.68, 0.32, 0.95), v.cor, C(0, -0.5, -0.24) * A(10, 0, 0))
			for _, x in { -0.22, 0, 0.22 } do
				P(pe, "Garra", V(0.18, 0.2, 0.42), BRANCO, C(x, -0.04, -0.48))
			end
			local br = P(corpo, "Braco", V(0.26, 0.72, 0.28), v.cor, C(l * 0.58, -0.1, -0.85) * A(38, 0, 0), { junta = "Braco" .. i, c1 = C(0, 0.25, 0) })
			for _, x in LADOS do
				P(br, "Garra", V(0.1, 0.28, 0.1), BRANCO, C(x * 0.07, -0.42, -0.05))
			end
		end
		local seg = corpo
		for k = 1, 6 do
			local t = 1 - (k - 1) / 7
			seg = P(seg, "Cauda", V(1.05 * t, 1.05 * t, 0.85), v.cor, if k == 1 then C(0, 0.1, 0.8) * A(-14, 0, 0) else C(0, 0, 0.29) * A(-1, 0, 0), { junta = "Cauda" .. k, c1 = C(0, 0, -0.29) })
			P(seg, "Listra", V(1.07 * t, 0.7 * t, 0.2), v.detalhe, C(0, 0.18 * t, 0))
		end
		for k = 0, 4 do
			P(corpo, "Espinho", V(0.17, 0.5, 0.36), v.detalhe, C(0, 0.74 - math.abs(k - 2) * 0.05, -0.65 + k * 0.32) * A(18, 0, 0))
		end
		enfeites(corpo, cabeca, V(1.35, 1.45, 2.1), 0.6 * bebe)

	else -- primata
		altura, topoCorpo = 1.65, 1
		local corpo = P(raiz, "Corpo", V(1.85, 1.75, 1.35), v.cor, C(0, 0.1, 0) * A(-12, 0, 0), { junta = "Corpo" })
		P(corpo, "Quadril", V(1.35, 1.1, 1.15), v.cor, C(0, -0.72, 0.1))
		P(corpo, "PelagemCostas", V(1.55, 1.35, 0.8), v.barriga, C(0, 0.18, 0.4))
		for _, l in LADOS do
			P(corpo, "Peitoral", V(0.82, 0.7, 0.5), v.barriga, C(l * 0.36, 0.22, -0.48))
			P(corpo, "Abdomen", V(0.5, 0.36, 0.3), v.barriga, C(l * 0.23, -0.3, -0.55))
		end
		local cabeca = P(raiz, "Head", V(1.1, 1.12, 1.05), v.cor, C(0, 1.18, -0.55), { junta = "Cabeca", c1 = C(0, -0.1, 0.2) })
		P(cabeca, "Rosto", V(0.88, 0.72, 0.5), v.barriga, C(0, -0.08, -0.36))
		P(cabeca, "Testa", V(0.95, 0.3, 0.42), escuro, C(0, 0.3, -0.38))
		P(cabeca, "Focinho", V(0.76, 0.5, 0.5), v.barriga:Lerp(BRANCO, 0.15), C(0, -0.28, -0.5))
		P(cabeca, "Topete", V(0.6, 0.6, 0.85), v.cor, C(0, 0.48, 0.1))
		olhos(cabeca, 0.23, 0.08, -0.54, 0.27)
		P(cabeca, "Mandibula", V(0.62, 0.22, 0.42), v.barriga, C(0, -0.48, -0.42), { junta = "Mandibula" })
		for i, l in LADOS do
			P(cabeca, "Narina", V(0.13, 0.11, 0.1), PRETO, C(l * 0.1, -0.16, -0.73))
			P(cabeca, "Presa", V(0.12, 0.26, 0.12), BRANCO, C(l * 0.2, -0.36, -0.66))
			P(cabeca, "Orelha", V(0.18, 0.36, 0.3), v.barriga, C(l * 0.56, 0.05, 0))
			local br = P(raiz, "Braco", V(0.78, 1.35, 0.8), v.cor, C(l * 1.02, 0.6, -0.1) * A(12, 0, l * 12), { junta = "Braco" .. i, c1 = C(0, 0.45, 0) })
			P(raiz, "Ombro", V(0.98, 0.9, 0.95), v.cor, C(l * 0.95, 0.62, -0.05))
			local an = P(br, "Antebraco", V(0.86, 1.35, 0.88), escuro, C(0, -0.85, -0.05) * A(8, 0, 0))
			P(br, "Folhas", V(0.95, 0.3, 0.95), v.detalhe, C(0, -0.42, 0))
			local mao = P(an, "Mao", V(0.8, 0.5, 0.85), v.barriga, C(0, -0.65, -0.08))
			for k = -1, 1 do
				P(mao, "Dedo", V(0.24, 0.28, 0.4), v.barriga:Lerp(PRETO, 0.15), C(k * 0.24, -0.08, -0.36))
			end
			local pe = P(raiz, "Perna", V(0.68, 1.05, 0.75), escuro, C(l * 0.45, -0.75, 0.15), { junta = "Perna" .. i, c1 = C(0, 0.3, 0) })
			P(pe, "Pata", V(0.68, 0.32, 0.95), v.barriga, C(0, -0.45, -0.16))
		end
		for k = 0, 5 do -- musgo ancestral nas costas
			P(corpo, "Musgo", V(0.55, 0.32, 0.5), v.detalhe:Lerp(PRETO, (k % 2) * 0.2), C((k % 3 - 1) * 0.5, 0.72 - math.floor(k / 3) * 0.3, 0.3 + math.floor(k / 3) * 0.28))
		end
		enfeites(corpo, cabeca, V(1.85, 1.6, 1.3), 0.78)
	end

	modelo:SetAttribute("Escala", s)
	modelo:SetAttribute("AlturaRaiz", altura * s)
	modelo:SetAttribute("TopoCorpo", topoCorpo * s)
	modelo:SetAttribute("Altura", (altura + 1.9) * s)
	modelo:SetAttribute("Voa", voa)
	modelo:SetAttribute("Forma", forma)
	return modelo
end

function Animais.criar(id: string, forma: number, op: any?): Model
	return Animais.montar(Pets.especies[id], forma, op)
end

-- Ovo 3D decorado
function Animais.ovo(info: any, escala: number): Model
	local m = Instance.new("Model")
	m.Name = info.nome
	local function P(tam: Vector3, cor: Color3, cf: CFrame, neon: boolean?)
		local p = Instance.new("Part")
		p.Name = "Ovo"
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Size = tam * escala
		p.Color = cor
		p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.CFrame = C(cf.Position * escala) * cf.Rotation
		local malha = Instance.new("SpecialMesh")
		malha.MeshType = Enum.MeshType.Sphere
		malha.Parent = p
		p.Parent = m
		return p
	end
	m.PrimaryPart = P(V(3, 3.9, 3), info.cor, C())
	P(V(2.7, 3, 2.7), info.cor, C(0, 0.72, 0))
	for k = 0, 13 do -- pintas espalhadas
		local y = -0.75 + (k / 13) * 1.55
		local a = k * 2.4
		local r = math.sqrt(math.max(0, 1 - (y / 1.95) ^ 2)) * 1.47
		local t = 0.45 + (k % 3) * 0.16
		P(V(t, t, 0.2), info.pinta, CFrame.lookAt(V(math.cos(a) * r, y, math.sin(a) * r), V(math.cos(a) * r * 3, y * 1.6, math.sin(a) * r * 3)), k % 4 == 0)
	end
	return m
end

return Animais
