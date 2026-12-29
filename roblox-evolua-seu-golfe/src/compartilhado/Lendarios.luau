-- LENDÁRIOS: os 35 temas cósmicos e sombrios (Cosmos, Quasar, Bloodmoon, Nether...).
-- Recebe as ferramentas do Elementos e devolve os elementos prontos; veja lá o que cada campo faz.
local V, C = Vector3.new, CFrame.new
local M = Enum.Material
local BRANCO = Color3.new(1, 1, 1)
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function A(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

return function(F: any): { [string]: any }
	local veias, cristais, bolinhas, manchas, chifres, orbita, lascas = F.veias, F.cristais, F.bolinhas, F.manchas, F.chifres, F.orbita, F.lascas
	local chama, brasas, nevoa, pingos, flocos, estrelas, faiscas, bolhas = F.chama, F.brasas, F.nevoa, F.pingos, F.flocos, F.estrelas, F.faiscas, F.bolhas
	local ARCO, OURO, PRATA = F.ARCO, F.OURO, rgb(200, 206, 222)

	local DE_FRENTE = A(0, 45, 90) -- anel em pé, visto pela frente e pelo lado

	-- anel fechado em volta da peça
	local function anel(x, raio: number, grossura: number, giro: CFrame, cores: { Color3 }, n: number, material: Enum.Material?)
		local u = x.u
		local passo = 2 * math.pi * raio / n * 1.12
		x.anima("gira", x.topo * giro, if n % 4 == 0 then -0.9 else 0.9)
		for k = 0, n - 1 do
			x.P(V(grossura, grossura * 0.4, passo) * u, cores[k % #cores + 1], x.topo * giro * A(0, k * 360 / n, 0) * C(raio * u, 0, 0), nil, material or M.Neon)
		end
		x.anima()
	end
	-- raios pontudos para fora, como os de uma coroa solar
	local function raios(x, n: number, raio: number, alto: number, giro: CFrame, cores: { Color3 }, material: Enum.Material)
		local u = x.u
		x.anima("gira", x.topo * giro, 0.7)
		for k = 0, n - 1 do
			local h = alto * (if k % 2 == 0 then 1 else 0.6)
			x.P(V(h, 0.1, 0.24) * u, cores[k % #cores + 1], x.topo * giro * A(0, k * 360 / n, 0) * C((raio + h * 0.3) * u, 0, 0), "bolha", material)
		end
		x.anima()
	end
	-- braços em espiral de uma galáxia
	local function espiral(x, bracos: number, n: number, giro: CFrame, cores: { Color3 })
		local u = x.u
		x.anima("gira", x.topo * giro, -1.1)
		for b = 0, bracos - 1 do
			for k = 0, n - 1 do
				local t = 0.3 - k / n * 0.19
				x.P(V(t, t * 0.6, t * 1.7) * u, cores[(b + k // 3) % #cores + 1], x.topo * giro * A(0, b * 360 / bracos + k * 19, 0) * C((1.06 + k * 0.075) * u, 0, 0) * A(0, 14, 0), "bolha", M.Neon)
			end
		end
		x.anima()
	end
	-- pedaços flutuando em volta
	local function pedacos(x, n: number, raio: number, cores: { Color3 }, material: Enum.Material, tam: number)
		local u = x.u
		for k = 0, n - 1 do
			local t = tam * (0.6 + k * 5 % 4 * 0.2) * u
			x.anima("orbita", x.topo * A(0, k, 0), 0.5) -- cada pedaço no seu ritmo
			x.P(V(t, t * 0.8, t * 1.1), cores[k % #cores + 1], x.topo * A(k * 40 % 70 - 35, k * 137, 0) * C((raio + k % 3 * 0.12) * u, 0, 0) * A(k * 50, k * 70, k * 30), nil, material)
		end
		x.anima()
	end
	-- constelação: estrelas ligadas por linhas de luz
	local function constelacao(x, n: number, estrela: Color3, linha: Color3)
		local u = x.u
		if x.giro then
			x.anima("gira", x.giro, 0.35)
		end
		x.sup(n, function(cf, k)
			local c = cf * A(0, 0, k * 51)
			x.P(V(0.2, 0.2, 0.09) * u, estrela, c, "bolha", M.Neon)
			x.P(V(0.12, 0.12, 0.08) * u, estrela, c * C(0.16 * u, 0.5 * u, -0.05 * u), "bolha", M.Neon)
			x.P(V(0.035, 0.5, 0.05) * u, linha, c * C(0.08 * u, 0.25 * u, 0) * A(0, 0, -18), nil, M.Neon)
			x.P(V(0.035, 0.36, 0.05) * u, linha, c * C(-0.13 * u, -0.13 * u, 0) * A(0, 0, -46), nil, M.Neon)
		end)
		x.anima()
	end
	-- runas antigas: letras de luz com traços diferentes
	local function runas(x, n: number, cor: Color3)
		local u = x.u
		x.sup(n, function(cf, k)
			x.anima("respira", cf, 0.08 * u)
			x.P(V(0.055, 0.46, 0.07) * u, cor, cf, nil, M.Neon)
			x.P(V(0.05, 0.26, 0.07) * u, cor, cf * C(0.09 * u, 0.13 * u, 0) * A(0, 0, if k % 2 == 0 then 48 else -48), nil, M.Neon)
			if k % 3 ~= 0 then
				x.P(V(0.05, 0.24, 0.07) * u, cor, cf * C(-0.08 * u, -0.1 * u, 0) * A(0, 0, if k % 3 == 1 then 48 else -48), nil, M.Neon)
			end
		end)
		x.anima()
	end
	-- olhos que brilham no escuro
	local function olhos(x, n: number, cor: Color3, fundo: Color3)
		local u = x.u
		x.sup(n, function(cf, k)
			local t = (0.75 + k * 3 % 4 * 0.16) * u
			local c = cf * A(0, 0, k % 5 * 12 - 24)
			x.P(V(0.52, 0.3, 0.1) * t, fundo, c, "bolha")
			x.anima("pisca", c, 0.13 * u)
			x.P(V(0.42, 0.2, 0.14) * t, cor, c, "bolha", M.Neon)
			x.P(V(0.07, 0.19, 0.19) * t, rgb(20, 8, 12), c, "bolha")
			x.anima()
		end)
	end
	-- crateras de lua
	local function crateras(x, n: number, borda: Color3, fundo: Color3)
		local u = x.u
		x.sup(n, function(cf, k)
			local t = (0.24 + k * 5 % 6 * 0.07) * u
			x.P(V(t, t, 0.1 * u), borda, cf, "bolha", M.Slate)
			x.P(V(t * 0.74, t * 0.74, 0.12 * u), fundo, cf, "bolha", M.Slate)
		end)
	end
	-- lua crescente em cima
	local function lua(x, cor: Color3)
		local u = x.u
		x.anima("flutua", x.topo * C(0, 1.42 * u, 0), 0.08 * u)
		for k = -3, 3 do
			x.P(V(0.28 - math.abs(k) * 0.07, 0.24, 0.12) * u, cor, x.topo * C(0, 1.42 * u, 0) * A(0, 45, 0) * A(0, 0, k * 27) * C(0.32 * u, 0, 0), "bolha", M.Neon)
		end
		x.anima()
	end
	-- estrela de quatro pontas
	local function estrela(x, cf: CFrame, t: number, cor: Color3)
		local u = x.u
		x.anima("flutua", cf, 0.07 * u)
		x.P(V(0.13, 0.95, 0.13) * t * u, cor, cf, "bolha", M.Neon)
		x.P(V(0.7, 0.12, 0.13) * t * u, cor, cf, "bolha", M.Neon)
		x.P(V(0.13, 0.12, 0.7) * t * u, cor, cf, "bolha", M.Neon)
		x.anima()
	end
	-- corrente enrolada
	local function corrente(x, cor: Color3, giro: CFrame, n: number)
		local u = x.u
		x.anima("gira", x.topo * giro, 0.6)
		for k = 0, n - 1 do
			x.P(V(0.1, if k % 2 == 0 then 0.2 else 0.08, 0.34) * u, cor, x.topo * giro * A(0, k * 360 / n, 0) * C(1.06 * u, 0, 0), "bolha", M.Metal)
		end
		x.anima()
	end
	-- espinhos ou lâminas afiadas
	local function laminas(x, n: number, cor: Color3, fio: Color3, alto: number)
		local u = x.u
		x.sup(n, function(cf, k)
			local c = cf * A(k * 23 % 30 - 15, 0, k * 60)
			local h = alto * (0.75 + k % 3 * 0.18) * u
			x.anima("respira", c, 0.12 * u)
			x.P(V(0.09 * u, 0.34 * u, h), cor, c * C(0, 0, h * 0.3), "bolha", M.Metal)
			x.P(V(0.04 * u, 0.1 * u, h * 1.06), fio, c * C(0, 0.1 * u, h * 0.32), "bolha", M.Neon)
		end)
		x.anima()
	end
	-- costelas de osso abraçando a peça
	local function ossos(x, cor: Color3)
		local u = x.u
		for q = -1, 1 do
			for k = 0, 10 do
				if k % 11 < 9 then
					x.P(V(0.13, 0.17, 0.36) * u, cor, x.topo * C(0, q * 0.36 * u, 0) * A(0, k * 32 + q * 12, 0) * C(math.sqrt(1.08 - q * q * 0.13) * u, 0, 0), "bolha", M.Limestone)
				end
			end
		end
	end
	-- vidro com um miolo por dentro, mais o que é próprio do tema
	local function vidro(cor: Color3, nucleo: Color3, metal: Color3, extra: any): any
		local e: any = { mat = M.Glass, cor = cor, trans = 0.5, reflexo = 0.15, nucleo = nucleo, metal = metal, forma = "redondo" }
		for k, v in extra do
			e[k] = v
		end
		return e
	end

	return {
		------------------------------------------------ CÉU
		cosmos = vidro(rgb(60, 130, 240), rgb(18, 34, 96), rgb(150, 170, 214), { -- um sistema solar inteiro
			efeito = function(t) return { estrelas(t * 1.2, BRANCO, rgb(120, 190, 255), 15), nevoa(t * 1.1, rgb(50, 100, 230), 6, 0, 0.62), brasas(t * 0.8, rgb(255, 224, 130), rgb(255, 160, 60), 6) } end,
			vestir = function(x)
				local u = x.u
				manchas(x, 10 * x.q, { rgb(50, 120, 240), rgb(60, 200, 230), rgb(110, 90, 240) }, V(0.8, 0.4, 0.1), M.Neon, -0.17)
				bolinhas(x, 14 * x.q, { BRANCO }, 0.1, M.Neon, -0.08)
				anel(x, 1.42, 0.035, A(20, 0, 14), { rgb(150, 190, 255) }, 24)
				for k, cor in { rgb(255, 196, 80), rgb(236, 110, 70), rgb(90, 200, 160), rgb(200, 150, 240) } do
					local t = (0.16 + k % 3 * 0.06) * u
					x.anima("gira", x.topo * A(20, 0, 14), 1.9 - k * 0.35) -- cada planeta na sua velocidade
					x.P(V(t, t, t), cor, x.topo * A(20, 0, 14) * A(0, k * 90, 0) * C(1.42 * u, 0, 0), "bolha", M.Sandstone)
				end
				x.anima()
			end,
		}),
		nebulosa = vidro(rgb(236, 120, 210), rgb(74, 24, 92), rgb(190, 150, 200), { -- nuvens de gás coloridas
			trans = 0.6,
			efeito = function(t) return { nevoa(t * 1.3, rgb(255, 90, 190), 8, 0.1, 0.55), nevoa(t * 1.2, rgb(60, 210, 220), 7, 0.1, 0.6), estrelas(t, BRANCO, rgb(255, 190, 240), 10) } end,
			vestir = function(x)
				manchas(x, 16 * x.q, { rgb(240, 70, 170), rgb(60, 190, 210), rgb(150, 70, 220), rgb(255, 150, 110) }, V(0.7, 0.5, 0.2), M.Neon, -0.2)
				manchas(x, 9 * x.q, { rgb(255, 190, 235), rgb(170, 240, 245) }, V(0.5, 0.3, 0.2), M.Glass, 0.02)
				bolinhas(x, 10 * x.q, { BRANCO }, 0.09, M.Neon, -0.06)
			end,
		}),
		hyperion = { mat = M.Metal, cor = rgb(232, 150, 60), reflexo = 0.25, metal = rgb(255, 224, 150), forma = "anilha", -- o titã da luz
			efeito = function(t) return { brasas(t * 1.2, rgb(255, 246, 190), rgb(255, 160, 40), 16), estrelas(t * 1.2, BRANCO, rgb(255, 210, 110), 8) } end,
			vestir = function(x)
				raios(x, 14, 1.05, 0.7, DE_FRENTE, { rgb(255, 220, 110), rgb(255, 170, 60) }, M.Neon)
				veias(x, 8 * x.q, rgb(255, 244, 190))
				lascas(x, 7 * x.q, rgb(246, 180, 84), rgb(190, 110, 40), M.Metal, 0.3)
			end,
		},
		celestia = { mat = M.Marble, cor = rgb(214, 232, 252), reflexo = 0.1, metal = OURO, forma = "redondo", -- céu de dia, com nuvens e estrelas de ouro
			efeito = function(t) return { nevoa(t * 1.1, BRANCO, 7, 0.2, 0.62), estrelas(t * 1.2, rgb(255, 250, 220), rgb(255, 214, 110), 11) } end,
			vestir = function(x)
				manchas(x, 10 * x.q, { BRANCO, rgb(236, 244, 255) }, V(0.62, 0.42, 0.34), M.Snow, 0)
				x.sup(8 * x.q, function(cf, k) estrela(x, cf * A(90, k * 30, 0), 0.5, rgb(255, 214, 100)) end)
				lua(x, rgb(255, 226, 140))
			end,
		},
		astral = vidro(rgb(110, 90, 235), rgb(40, 26, 110), PRATA, { -- constelações ligadas por luz
			trans = 0.4,
			efeito = function(t) return { estrelas(t * 1.3, BRANCO, rgb(170, 160, 255), 18), nevoa(t, rgb(100, 80, 230), 5, 0, 0.68) } end,
			vestir = function(x)
				constelacao(x, 9 * x.q, BRANCO, rgb(160, 180, 255))
				orbita(x, 12, 1.4, A(-24, 0, 18), { rgb(200, 200, 255) })
			end,
		}),
		singularity = { mat = M.Glass, cor = rgb(76, 72, 124), reflexo = 0.25, metal = rgb(150, 150, 176), forma = "redondo", -- um ponto de luz que puxa tudo
			efeito = function(t) return { estrelas(t * 1.1, BRANCO, rgb(180, 220, 255), 16), nevoa(t * 1.1, rgb(80, 90, 160), 6, 0, 0.6), faiscas(t * 0.8, BRANCO, rgb(170, 210, 255), 8) } end,
			vestir = function(x)
				local u = x.u
				anel(x, 1.12, 0.1, DE_FRENTE, { BRANCO, rgb(200, 226, 255) }, 22)
				anel(x, 1.12, 0.06, A(90, 0, 0), { rgb(150, 200, 255) }, 22)
				x.sup(16 * x.q, function(cf, k) -- riscos de luz sendo puxados
					x.P(V(0.04, 0.55, 0.06) * u, if k % 2 == 0 then BRANCO else rgb(140, 190, 255), cf * A(0, 0, 60) * C(0, 0, 0.01 * u), "bolha", M.Neon)
				end)
			end,
		},
		infinity = vidro(rgb(80, 200, 240), rgb(40, 40, 130), PRATA, { -- o símbolo do infinito em volta
			efeito = function(t) return { brasas(t, rgb(120, 240, 255), rgb(200, 90, 255), 14), estrelas(t * 1.1, BRANCO, rgb(150, 200, 255), 9) } end,
			vestir = function(x)
				local u = x.u
				local n = 24
				x.anima("gira", x.topo, 0.8)
				for lado = 0, 1 do
					for k = 0, n - 1 do
						local function ponto(q: number): Vector3
							return V(1.36 - math.sin(q) ^ 2 * 0.34, math.sin(q * 2) * 0.46, math.sin(q) * 0.95) * u
						end
						local a = k / n * 2 * math.pi
						local cor = rgb(90, 240, 255):Lerp(rgb(220, 90, 255), math.abs(k / n * 2 - 1))
						x.P(V(0.13, 0.13, 0.36) * u, cor, x.topo * A(0, 45 + lado * 180, 0) * CFrame.lookAt(ponto(a), ponto(a + 0.1)), "bolha", M.Neon)
					end
				end
				x.anima()
				manchas(x, 10 * x.q, { rgb(70, 170, 240), rgb(170, 90, 240) }, V(0.9, 0.2, 0.1), M.Neon, -0.17)
			end,
		}),
		void = { mat = M.Slate, cor = rgb(84, 62, 130), metal = rgb(140, 124, 180), forma = "hex", -- rasgos no nada
			efeito = function(t) return { nevoa(t * 1.2, rgb(90, 40, 170), 8, 0.3, 0.52), brasas(t, rgb(224, 160, 255), rgb(140, 50, 255), 12) } end,
			vestir = function(x)
				local u = x.u
				x.sup(10 * x.q, function(cf, k) -- fendas abertas
					local c = cf * A(0, 0, k * 47)
					x.anima("respira", c, 0.06 * u)
					x.P(V(0.26, 0.8, 0.07) * u, rgb(190, 90, 255), c, "bolha", M.Neon)
					x.anima()
					x.P(V(0.15, 0.6, 0.1) * u, rgb(26, 10, 50), c, "bolha")
				end)
				pedacos(x, 10, 1.3, { rgb(110, 80, 170), rgb(70, 50, 116) }, M.Slate, 0.2)
			end,
		},
		eclipse = { mat = M.Slate, cor = rgb(88, 78, 112), metal = OURO, forma = "redondo", -- a lua na frente do sol
			efeito = function(t) return { chama(t, rgb(255, 250, 210), rgb(255, 170, 50), 14), brasas(t, rgb(255, 240, 180), rgb(255, 150, 40), 10), nevoa(t, rgb(70, 56, 90), 3, 0.4, 0.72) } end,
			vestir = function(x)
				crateras(x, 12 * x.q, rgb(124, 112, 146), rgb(66, 58, 84))
				anel(x, 1.1, 0.16, DE_FRENTE, { rgb(255, 244, 200), rgb(255, 214, 110) }, 24)
				raios(x, 16, 1.18, 0.42, DE_FRENTE, { rgb(255, 200, 80), rgb(255, 150, 40) }, M.Neon)
			end,
		},
		zenith = { mat = M.Marble, cor = rgb(246, 248, 255), reflexo = 0.15, metal = OURO, forma = "anilha", -- a estrela do ponto mais alto do céu
			efeito = function(t) return { estrelas(t * 1.5, BRANCO, rgb(150, 214, 255), 13), brasas(t, rgb(255, 250, 220), rgb(255, 210, 90), 9) } end,
			vestir = function(x)
				estrela(x, x.topo * C(0, 1.45 * x.u, 0), 1.3, rgb(255, 240, 170))
				anel(x, 1.12, 0.08, A(0, 0, 0), { rgb(255, 214, 100) }, 22, M.Metal)
				veias(x, 8 * x.q, rgb(110, 200, 255))
				bolinhas(x, 6 * x.q, { rgb(80, 170, 255) }, 0.24, M.Neon, 0.02)
			end,
		},
		quasar = vidro(rgb(110, 170, 255), rgb(214, 236, 255), PRATA, { -- disco e dois jatos de luz
			aceso = true,
			efeito = function(t) return { faiscas(t * 1.2, BRANCO, rgb(90, 170, 255), 20), estrelas(t * 1.2, BRANCO, rgb(140, 190, 255), 9), nevoa(t, rgb(70, 110, 255), 4, 0, 0.68) } end,
			vestir = function(x)
				local u = x.u
				for _, l in { -1, 1 } do
					for k = 0, 3 do
						x.anima("jorra", x.topo * C(0, k * 0.01, 0), l * (0.05 + k * 0.05) * u)
						x.P(V(0.36 - k * 0.075, 0.62, 0.36 - k * 0.075) * u, rgb(230, 244, 255):Lerp(rgb(80, 130, 255), k / 3), x.topo * C(0, l * (1.1 + k * 0.32) * u, 0), "bolha", M.Neon)
					end
				end
				x.anima()
				anel(x, 1.2, 0.2, A(0, 0, 12), { rgb(255, 230, 190), rgb(255, 180, 110) }, 22)
				anel(x, 1.44, 0.12, A(0, 0, 12), { rgb(110, 150, 255), rgb(150, 110, 255) }, 26)
				manchas(x, 8 * x.q, { rgb(70, 110, 240) }, V(0.8, 0.24, 0.1), M.Neon, -0.1)
			end,
		}),
		andromeda = vidro(rgb(120, 110, 240), rgb(255, 226, 190), rgb(170, 160, 210), { -- galáxia em espiral
			aceso = true, trans = 0.35,
			efeito = function(t) return { estrelas(t * 1.3, rgb(255, 240, 220), rgb(255, 130, 200), 16), nevoa(t * 1.2, rgb(90, 90, 240), 6, 0, 0.64), nevoa(t, rgb(255, 110, 190), 3, 0, 0.72) } end,
			vestir = function(x)
				espiral(x, 3, 12, A(16, 0, 16), { rgb(255, 170, 220), rgb(140, 150, 255), rgb(120, 220, 255) })
				manchas(x, 10 * x.q, { rgb(90, 80, 220), rgb(180, 90, 220) }, V(0.9, 0.22, 0.1), M.Neon, -0.05)
				bolinhas(x, 10 * x.q, { BRANCO }, 0.09, M.Neon, 0.01)
			end,
		}),
		elysium = { mat = M.Marble, cor = rgb(248, 244, 232), metal = OURO, forma = "redondo", -- jardim do paraíso
			efeito = function(t) return { flocos(t, rgb(255, 246, 214), rgb(255, 190, 210), 10), flocos(t * 0.9, rgb(200, 240, 140), rgb(120, 200, 110), 6), estrelas(t, BRANCO, rgb(255, 224, 130), 6) } end,
			vestir = function(x)
				local u = x.u
				for _, g in { A(14, 0, 24), A(-14, 60, -24) } do -- ramos de louro dourados
					for k = 0, 13 do
						x.P(V(0.07, 0.3, 0.15) * u, if k % 3 == 0 then rgb(120, 190, 100) else rgb(240, 196, 90), x.topo * g * A(0, k * 360 / 14, 0) * C(1.04 * u, 0, 0) * A(if k % 2 == 0 then 55 else 125, 0, 0), "bolha", M.Metal)
					end
				end
				x.sup(7 * x.q, function(cf, k) -- lírios
					x.anima("roda", cf, 0.8)
					for p = 0, 3 do
						x.P(V(0.14, 0.26, 0.07) * u, if k % 2 == 0 then rgb(255, 200, 216) else BRANCO, cf * A(0, 0, p * 90 + k * 25) * C(0, 0.13 * u, 0.03 * u) * A(20, 0, 0), "bolha")
					end
					x.P(V(0.1, 0.1, 0.12) * u, rgb(255, 210, 90), cf, "bolha", M.Neon)
				end)
				x.anima()
			end,
		},
		astralis = { mat = M.Glass, cor = rgb(60, 180, 200), reflexo = 0.2, trans = 0.35, nucleo = rgb(190, 255, 246), aceso = true, metal = PRATA, forma = "hex", -- cristais de luz de estrela
			efeito = function(t) return { estrelas(t * 1.3, BRANCO, rgb(90, 255, 230), 14), bolhas(t, rgb(190, 255, 245), rgb(80, 190, 255), 8) } end,
			vestir = function(x)
				cristais(x, 13 * x.q, { rgb(90, 230, 220), rgb(120, 190, 255), rgb(200, 250, 255) }, M.Glass, 0.7)
				orbita(x, 16, 1.5, A(30, 0, 0), { rgb(140, 255, 236), BRANCO })
			end,
		},
		omniverse = vidro(rgb(230, 236, 255), rgb(70, 50, 130), rgb(214, 206, 236), { -- vários universos em bolhas
			trans = 0.65,
			efeito = function(t) return { F.multicor(bolhas(t * 1.2, BRANCO, BRANCO, 12)), F.multicor(estrelas(t * 1.2, BRANCO, BRANCO, 12)) } end,
			vestir = function(x)
				local u = x.u
				x.sup(15 * x.q, function(cf, k)
					local t = (0.26 + k * 5 % 4 * 0.08) * u
					local cor = ARCO[k % 6 + 1]
					x.anima("respira", cf, 0.16 * u)
					x.P(V(t, t, t) * 0.62, cor, cf * C(0, 0, 0.02 * u), "bolha", M.Neon)
					local fora = x.P(V(t, t, t), cor:Lerp(BRANCO, 0.5), cf * C(0, 0, 0.02 * u), "bolha", M.Glass)
					fora.Transparency, fora.Reflectance = 0.55, 0.2
				end)
				x.anima()
				anel(x, 1.45, 0.05, A(24, 0, 0), ARCO, 24)
				anel(x, 1.45, 0.05, A(-24, 0, 60), ARCO, 24)
			end,
		}),
		genesis = { mat = M.Glass, cor = rgb(50, 130, 220), reflexo = 0.15, metal = PRATA, forma = "redondo", -- um mundo novo: mar, terra e nuvens
			efeito = function(t) return { estrelas(t * 1.1, BRANCO, rgb(170, 255, 170), 10), flocos(t * 0.8, rgb(190, 240, 130), rgb(90, 200, 110), 6), nevoa(t, rgb(230, 242, 255), 5, 0.1, 0.68) } end,
			vestir = function(x)
				local u = x.u
				manchas(x, 10 * x.q, { rgb(88, 160, 76), rgb(122, 178, 90), rgb(190, 170, 110) }, V(0.72, 0.52, 0.1), M.Grass, 0)
				manchas(x, 8 * x.q, { BRANCO }, V(0.7, 0.2, 0.12), M.Snow, 0.05)
				x.anima("balanca", x.topo * C(0, 0.95 * u, 0), 0.13)
				x.P(V(0.09, 0.6, 0.09) * u, rgb(110, 84, 54), x.topo * C(0, 1.2 * u, 0), "bolha", M.Wood) -- a primeira árvore
				for k = 0, 5 do
					x.P(V(0.4, 0.3, 0.4) * u, rgb(100, 190, 86):Lerp(rgb(200, 240, 130), k % 3 * 0.25), x.topo * C(0, 1.52 * u, 0) * A(0, k * 60, 0) * C(0.19 * u, k % 2 * 0.12 * u, 0), "bolha", M.LeafyGrass)
				end
				x.anima()
			end,
		},
		oblivion = { mat = M.Slate, cor = rgb(128, 122, 150), metal = rgb(160, 156, 180), forma = "hex", -- se desfazendo em pedaços
			efeito = function(t) return { nevoa(t * 1.1, rgb(140, 132, 170), 7, 0.6, 0.6), flocos(t, rgb(210, 200, 236), rgb(130, 120, 160), 12) } end,
			vestir = function(x)
				local u = x.u
				x.sup(20 * x.q, function(cf, k) -- cubos se soltando
					local t = (0.3 - k % 4 * 0.05) * u
					x.anima("solta", cf, 0.6 * u)
					x.P(V(t, t, t), rgb(150, 142, 176):Lerp(rgb(84, 76, 110), k % 3 * 0.4), cf * C(0, 0, k % 4 * 0.16 * u) * A(0, 0, k * 15), nil, M.Slate)
				end)
				x.anima()
				bolinhas(x, 9 * x.q, { rgb(220, 190, 255) }, 0.2, M.Neon, 0)
			end,
		},
		eventhorizon = { mat = M.Glass, cor = rgb(50, 40, 74), reflexo = 0.1, metal = rgb(190, 150, 110), forma = "redondo", -- o anel de luz dobrada do buraco negro
			efeito = function(t) return { brasas(t * 1.1, rgb(255, 236, 190), rgb(255, 130, 40), 14), nevoa(t * 1.1, rgb(255, 150, 70), 4, 0, 0.75), estrelas(t, BRANCO, rgb(255, 210, 150), 7) } end,
			vestir = function(x)
				anel(x, 1.06, 0.07, DE_FRENTE, { rgb(255, 250, 230) }, 24)
				anel(x, 1.24, 0.22, A(0, 0, 8), { rgb(255, 240, 200), rgb(255, 214, 150) }, 22)
				anel(x, 1.48, 0.22, A(0, 0, 8), { rgb(255, 176, 80), rgb(255, 150, 60) }, 24)
				anel(x, 1.7, 0.16, A(0, 0, 8), { rgb(230, 90, 40), rgb(200, 60, 40) }, 26)
			end,
		},
		stellarabyss = vidro(rgb(30, 110, 170), rgb(10, 34, 84), rgb(130, 160, 190), { -- mar profundo cheio de estrelas
			trans = 0.4,
			efeito = function(t) return { bolhas(t * 1.1, rgb(160, 255, 250), rgb(60, 150, 255), 13), estrelas(t * 1.1, BRANCO, rgb(110, 220, 255), 9), nevoa(t, rgb(30, 90, 170), 5, -0.3, 0.64) } end,
			vestir = function(x)
				local u = x.u
				bolinhas(x, 16 * x.q, { BRANCO, rgb(130, 236, 255) }, 0.13, M.Neon, 0)
				for k = 0, 5 do -- tentáculos com luzinhas
					for q = 0, 3 do
						x.anima("balanca", x.topo * A(0, k * 60, 0) * C(0, -0.6 * u, 0), 0.1 + q * 0.05)
						local p = x.topo * A(0, k * 60 + q * 13, 0) * C((0.72 + math.sin(q * 0.9) * 0.4) * u, (-0.72 - q * 0.17) * u, 0)
						local t = (0.32 - q * 0.05) * u
						x.P(V(t, t * 1.1, t), rgb(40, 130, 180):Lerp(rgb(130, 90, 230), q / 5), p, "bolha", M.Marble)
						if q % 2 == 1 then
							x.P(V(t, t, t) * 0.4, rgb(120, 255, 240), p * C(t * 0.45, 0, 0), "bolha", M.Neon)
						end
					end
				end
				x.anima()
			end,
		}),
		eternalvoid = { mat = M.Glass, cor = rgb(86, 74, 156), reflexo = 0.25, metal = PRATA, forma = "redondo", -- anéis de runas girando no vazio
			efeito = function(t) return { nevoa(t * 1.2, rgb(70, 60, 160), 7, 0.1, 0.56), estrelas(t * 1.2, BRANCO, rgb(180, 160, 255), 10), brasas(t * 0.8, rgb(210, 200, 255), rgb(110, 90, 255), 6) } end,
			vestir = function(x)
				runas(x, 11 * x.q, rgb(190, 180, 255))
				anel(x, 1.34, 0.12, A(28, 0, 0), { rgb(214, 218, 236), rgb(150, 150, 190) }, 22, M.Metal)
				anel(x, 1.5, 0.05, A(-28, 0, 30), { rgb(170, 140, 255) }, 24)
			end,
		},
		------------------------------------------------ TREVAS
		bloodmoon = { mat = M.Slate, cor = rgb(176, 40, 44), metal = rgb(150, 110, 116), forma = "redondo", -- lua de sangue
			efeito = function(t) return { nevoa(t * 1.2, rgb(190, 30, 40), 7, 0.1, 0.58), pingos(t * 0.9, rgb(255, 70, 70), rgb(150, 0, 14), 8), estrelas(t, rgb(255, 210, 200), rgb(255, 70, 70), 6) } end,
			vestir = function(x)
				crateras(x, 17 * x.q, rgb(206, 70, 66), rgb(122, 22, 32))
				anel(x, 1.16, 0.06, DE_FRENTE, { rgb(255, 90, 80) }, 24)
				lua(x, rgb(255, 120, 100))
			end,
		},
		nightfall = vidro(rgb(50, 74, 160), rgb(20, 26, 74), PRATA, { -- o cair da noite, com lua e estrelas
			trans = 0.3,
			efeito = function(t) return { estrelas(t * 1.2, BRANCO, rgb(190, 210, 255), 13), nevoa(t * 1.1, rgb(50, 60, 140), 6, -0.3, 0.6) } end,
			vestir = function(x)
				manchas(x, 9 * x.q, { rgb(80, 90, 190), rgb(214, 110, 130), rgb(110, 80, 180) }, V(1, 0.16, 0.1), M.Neon, -0.13)
				x.sup(9 * x.q, function(cf, k) estrela(x, cf * A(90, k * 40, 0), 0.4, rgb(255, 246, 210)) end)
				lua(x, rgb(240, 240, 255))
			end,
		}),
		dread = { mat = M.Leather, cor = rgb(92, 62, 92), metal = rgb(120, 104, 124), forma = "redondo", -- olhos que vigiam
			efeito = function(t) return { nevoa(t * 1.2, rgb(70, 40, 80), 8, 0.4, 0.52), brasas(t, rgb(255, 110, 90), rgb(200, 10, 40), 9) } end,
			vestir = function(x)
				olhos(x, 11 * x.q, rgb(255, 60, 60), rgb(56, 32, 54))
				chifres(x, rgb(70, 50, 72), rgb(200, 60, 80), false)
			end,
		},
		revenant = { mat = M.Limestone, cor = rgb(196, 190, 168), metal = rgb(130, 140, 134), forma = "redondo", -- ossos com fogo fantasma
			efeito = function(t) return { chama(t, rgb(210, 255, 220), rgb(30, 210, 140), 15), brasas(t, rgb(190, 255, 210), rgb(40, 220, 150), 9), nevoa(t, rgb(110, 190, 160), 4, 0.8, 0.68) } end,
			vestir = function(x)
				ossos(x, rgb(238, 232, 210))
				veias(x, 9 * x.q, rgb(70, 255, 170))
				bolinhas(x, 6 * x.q, { rgb(90, 255, 180) }, 0.24, M.Neon, 0)
			end,
		},
		nemesis = { mat = M.Metal, cor = rgb(88, 84, 100), reflexo = 0.22, metal = rgb(190, 60, 70), forma = "anilha", -- aço negro com lâminas vermelhas
			efeito = function(t) return { faiscas(t, rgb(255, 210, 200), rgb(255, 30, 50), 16), brasas(t, rgb(255, 110, 110), rgb(190, 0, 30), 9) } end,
			vestir = function(x)
				laminas(x, 11 * x.q, rgb(120, 118, 136), rgb(255, 40, 60), 0.9)
				veias(x, 6 * x.q, rgb(255, 50, 70))
			end,
		},
		desolation = { mat = M.Sandstone, cor = rgb(190, 158, 116), metal = rgb(140, 118, 92), forma = "hex", -- terra seca e galhos mortos
			efeito = function(t) return { nevoa(t * 1.2, rgb(210, 176, 126), 9, 0.1, 0.56), pingos(t * 0.8, rgb(236, 206, 150), rgb(170, 130, 84), 8) } end,
			vestir = function(x)
				local u = x.u
				x.sup(14 * x.q, function(cf, k) -- chão rachado
					local c = cf * A(0, 0, k * 44)
					x.P(V(0.045, 0.6, 0.06) * u, rgb(90, 62, 44), c)
					x.P(V(0.04, 0.4, 0.06) * u, rgb(90, 62, 44), c * C(0.13 * u, 0.12 * u, 0) * A(0, 0, -60))
				end)
				for k = 0, 4 do
					x.anima("balanca", x.topo * A(0, k * 72, 0) * C(0, 0.85 * u, 0), 0.1)
					x.P(V(0.08, 0.85 - k * 0.1, 0.08) * u, rgb(112, 84, 62), x.topo * A(0, k * 72, 0) * C(0.12 * u, 1.25 * u, 0) * A(0, 0, -12 - k * 13), "bolha", M.Wood)
				end
				x.anima()
				bolinhas(x, 6 * x.q, { rgb(255, 176, 80) }, 0.16, M.Neon, 0)
			end,
		},
		cataclysm = { mat = M.Rock, cor = rgb(116, 96, 88), metal = rgb(130, 110, 104), forma = "redondo", -- planeta partido
			efeito = function(t) return { pingos(t, rgb(255, 210, 90), rgb(255, 80, 20), 9), faiscas(t, BRANCO, rgb(120, 180, 255), 10), nevoa(t * 1.1, rgb(120, 90, 80), 5, 1, 0.65) } end,
			vestir = function(x)
				veias(x, 12 * x.q, rgb(255, 120, 30), rgb(255, 200, 80))
				anel(x, 1.04, 0.14, A(18, 0, 32), { rgb(255, 150, 40), rgb(255, 210, 90) }, 20)
				pedacos(x, 14, 1.36, { rgb(130, 106, 94), rgb(96, 78, 74), rgb(150, 124, 104) }, M.Rock, 0.3)
			end,
		},
		armageddon = { mat = M.CrackedLava, cor = rgb(236, 96, 40), metal = rgb(104, 96, 100), forma = "anilha", -- chuva de meteoros
			efeito = function(t) return { chama(t * 1.1, rgb(255, 230, 130), rgb(255, 70, 20), 16), pingos(t * 1.1, rgb(255, 190, 80), rgb(255, 60, 10), 10), nevoa(t, rgb(84, 70, 70), 4, 1.6, 0.68) } end,
			vestir = function(x)
				local u = x.u
				lascas(x, 9 * x.q, rgb(110, 90, 86), rgb(74, 58, 58), M.Basalt, 0)
				x.sup(7 * x.q, function(cf, k) -- meteoros com cauda de fogo
					local c = cf * A(35, 0, k * 60) * C(0, 0, 0.24 * u)
					x.anima("respira", c, 0.14 * u)
					x.P(V(0.28, 0.28, 0.28) * u, rgb(92, 72, 66), c, nil, M.Basalt)
					x.P(V(0.24, 0.24, 0.6) * u, rgb(255, 140, 40), c * C(0, 0, 0.26 * u), "bolha", M.Neon)
					x.P(V(0.12, 0.12, 0.5) * u, rgb(255, 232, 140), c * C(0, 0, 0.44 * u), "bolha", M.Neon)
				end)
				x.anima()
			end,
		},
		nether = { mat = M.Rock, cor = rgb(146, 44, 56), metal = rgb(120, 90, 130), forma = "hex", -- rocha do submundo com portais roxos
			efeito = function(t) return { bolhas(t, rgb(236, 150, 255), rgb(150, 40, 240), 13), nevoa(t * 1.1, rgb(130, 30, 60), 6, 0.6, 0.6), brasas(t * 0.9, rgb(255, 140, 60), rgb(220, 40, 30), 7) } end,
			vestir = function(x)
				local u = x.u
				x.sup(7 * x.q, function(cf, k) -- portais em redemoinho
					for q = 0, 2 do
						local d = (0.56 - q * 0.17) * u
						x.anima("roda", cf * C(0, 0, q * 0.001), 1.5 + q)
						x.P(V(d, d * 1.25, (0.08 + q * 0.03) * u), if q == 1 then rgb(90, 24, 160) else rgb(200, 80, 255):Lerp(BRANCO, q * 0.25), cf * A(0, 0, k * 40 + q * 25), "bolha", M.Neon)
					end
				end)
				x.anima()
				cristais(x, 8 * x.q, { rgb(210, 66, 70), rgb(120, 30, 50) }, M.Rock, 0.5)
			end,
		},
		maledict = { mat = M.Slate, cor = rgb(86, 104, 84), metal = rgb(130, 116, 146), forma = "redondo", -- maldição: runas e correntes
			efeito = function(t) return { nevoa(t * 1.1, rgb(110, 60, 160), 6, 0.6, 0.58), brasas(t, rgb(200, 255, 130), rgb(70, 220, 60), 12), estrelas(t * 0.8, rgb(230, 255, 190), rgb(120, 255, 90), 4) } end,
			vestir = function(x)
				runas(x, 11 * x.q, rgb(150, 255, 90))
				corrente(x, rgb(150, 140, 166), A(0, 0, 38), 18)
				corrente(x, rgb(130, 120, 150), A(0, 0, -38), 18)
			end,
		},
		blacksun = { mat = M.Basalt, cor = rgb(92, 74, 88), metal = OURO, forma = "redondo", -- sol negro com coroa de ouro
			efeito = function(t) return { chama(t * 1.1, rgb(255, 200, 90), rgb(130, 40, 160), 15), brasas(t * 1.1, rgb(255, 226, 130), rgb(255, 140, 30), 11), nevoa(t, rgb(60, 40, 70), 4, 1, 0.66) } end,
			vestir = function(x)
				raios(x, 12, 1.08, 0.85, DE_FRENTE, { rgb(255, 196, 70), rgb(120, 50, 150) }, M.Neon)
				raios(x, 12, 1.02, 0.6, A(90, 15, 0), { rgb(80, 66, 74), rgb(230, 170, 70) }, M.Metal)
				veias(x, 10 * x.q, rgb(255, 180, 60), rgb(255, 230, 140))
			end,
		},
		doomsday = { mat = M.DiamondPlate, cor = rgb(214, 180, 50), metal = rgb(74, 76, 82), forma = "anilha", -- máquina radioativa do fim do mundo
			efeito = function(t) return { bolhas(t, rgb(230, 255, 130), rgb(130, 255, 40), 11), faiscas(t * 0.9, rgb(255, 255, 210), rgb(180, 255, 60), 12), nevoa(t, rgb(150, 190, 70), 4, 0.6, 0.7) } end,
			vestir = function(x)
				local u = x.u
				x.sup(8 * x.q, function(cf, k) -- sinal de radiação
					x.P(V(0.54, 0.54, 0.07) * u, rgb(56, 58, 62), cf, "bolha", M.Metal)
					x.anima("roda", cf, 2.2)
					for p = 0, 2 do
						x.P(V(0.15, 0.2, 0.11) * u, rgb(170, 255, 60), cf * A(0, 0, p * 120) * C(0, 0.14 * u, 0), "bolha", M.Neon)
					end
					x.P(V(0.1, 0.1, 0.13) * u, rgb(240, 255, 180), cf, "bolha", M.Neon)
					x.anima()
				end)
				anel(x, 1.05, 0.2, A(0, 0, 0), { rgb(50, 52, 56), rgb(246, 200, 40) }, 20, M.Metal)
			end,
		},
		forsaken = { mat = M.CorrodedMetal, cor = rgb(156, 104, 74), metal = rgb(120, 112, 106), forma = "anilha", -- metal esquecido, com musgo e chama azul
			efeito = function(t) return { chama(t * 0.9, rgb(210, 240, 255), rgb(60, 130, 255), 12), nevoa(t, rgb(130, 140, 160), 5, 0.4, 0.66), brasas(t * 0.8, rgb(190, 230, 255), rgb(70, 140, 255), 6) } end,
			vestir = function(x)
				manchas(x, 9 * x.q, { rgb(108, 128, 72), rgb(86, 108, 64) }, V(0.62, 0.42, 0.14), M.Grass, 0)
				corrente(x, rgb(140, 116, 100), A(20, 0, 26), 18)
				veias(x, 8 * x.q, rgb(100, 180, 255))
			end,
		},
		ruination = { mat = M.Cobblestone, cor = rgb(140, 148, 142), metal = rgb(120, 140, 136), forma = "hex", -- ruínas antigas com luz verde-água
			efeito = function(t) return { nevoa(t * 1.2, rgb(60, 200, 170), 8, 0.2, 0.6), brasas(t, rgb(200, 255, 236), rgb(40, 230, 180), 11) } end,
			vestir = function(x)
				local u = x.u
				x.sup(13 * x.q, function(cf, k) -- tijolos soltos
					x.P(V(0.56, 0.32, 0.22) * u, rgb(158, 164, 154):Lerp(rgb(98, 108, 104), k % 4 * 0.25), cf * C(0, 0, k % 3 * 0.06 * u) * A(k * 11 % 14 - 7, 0, k * 90), nil, M.Brick)
				end)
				veias(x, 11 * x.q, rgb(70, 255, 200))
				pedacos(x, 7, 1.36, { rgb(150, 156, 146), rgb(110, 118, 114) }, M.Cobblestone, 0.22)
			end,
		},
		extinction = { mat = M.Glass, cor = rgb(232, 142, 40), trans = 0.35, reflexo = 0.2, nucleo = rgb(140, 66, 14), metal = rgb(150, 124, 96), forma = "redondo", -- fósseis presos no âmbar
			efeito = function(t) return { nevoa(t * 1.1, rgb(180, 130, 90), 5, 0.6, 0.64), brasas(t, rgb(255, 220, 130), rgb(255, 120, 30), 12), pingos(t * 0.7, rgb(255, 210, 110), rgb(210, 120, 30), 5) } end,
			vestir = function(x)
				local u = x.u
				local osso = rgb(244, 234, 204)
				for k = 0, 11 do -- espinha com costelas
					local c = x.topo * A(0, 0, 90) * A(0, k * 20 - 30, 0) * C(1 * u, 0, 0)
					x.P(V(0.2, 0.2, 0.17) * u, osso, c, "bolha", M.Limestone)
					if k % 2 == 0 then
						for _, l in { -1, 1 } do
							x.P(V(0.08, 0.56, 0.09) * u, osso, c * C(-0.07 * u, l * 0.32 * u, 0) * A(0, 0, l * 22), "bolha", M.Limestone)
						end
					end
				end
				bolinhas(x, 9 * x.q, { rgb(255, 200, 90) }, 0.15, M.Neon, -0.06)
				chifres(x, rgb(232, 220, 190), rgb(250, 242, 220), false)
			end,
		},
	}
end
