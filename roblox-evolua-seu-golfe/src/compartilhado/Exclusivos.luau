-- EXCLUSIVOS: os elementos das skins de taco da loja. Recebe as ferramentas do Elementos, como o Lendarios.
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
	local OURO = F.OURO
	return {
		imperador = { mat = M.Marble, cor = rgb(34, 128, 96), reflexo = 0.12, metal = OURO, forma = "redondo", magia = "fogo", -- dragão de jade e ouro
			efeito = function(t) return { F.chama(t, rgb(210, 255, 190), rgb(20, 200, 130), 13), F.brasas(t * 1.1, rgb(255, 236, 150), rgb(255, 180, 50), 13), F.estrelas(t, BRANCO, rgb(120, 255, 190), 6) } end,
			vestir = function(x)
				local u = x.u
				F.escamas(x, 26 * x.q, rgb(46, 164, 122), OURO, M.Metal)
				-- cabeça de dragão virada para a frente: a cabeça do taco mede (1.24, 0.84, 1.56) x u do meio até a borda
				local jade, claro = rgb(30, 116, 88), rgb(255, 246, 220)
				x.P(V(1.3, 0.62, 1.1) * u, rgb(52, 176, 130), x.topo * C(0, 0.16 * u, -1.6 * u) * A(8, 0, 0), "bolha", M.Metal) -- focinho
				x.P(V(1.1, 0.34, 1) * u, jade, x.topo * C(0, -0.28 * u, -1.5 * u) * A(-14, 0, 0), "bolha", M.Metal) -- queixo
				x.P(V(0.7, 0.2, 0.7) * u, rgb(255, 90, 40), x.topo * C(0, -0.08 * u, -1.66 * u), "bolha", M.Neon) -- fogo na boca
				for _, l in { -1, 1 } do
					x.P(V(0.42, 0.34, 0.44) * u, OURO, x.topo * C(l * 0.66 * u, 0.56 * u, -1.02 * u) * A(-16, l * 14, l * -24), "bolha", M.Metal) -- sobrancelha
					x.P(V(0.3, 0.26, 0.34) * u, rgb(255, 226, 80), x.topo * C(l * 0.78 * u, 0.42 * u, -1.12 * u), "bolha", M.Neon) -- olho
					x.P(V(0.1, 0.22, 0.1) * u, rgb(24, 14, 8), x.topo * C(l * 0.86 * u, 0.42 * u, -1.24 * u), "bolha")
					x.P(V(0.16, 0.12, 0.16) * u, OURO, x.topo * C(l * 0.28 * u, 0.38 * u, -2 * u), "bolha", M.Metal) -- narina
					for k = 0, 2 do -- presas
						x.P(V(0.1, 0.3 - k * 0.06, 0.12) * u, claro, x.topo * C(l * (0.36 + k * 0.1) * u, -0.1 * u, (-1.98 + k * 0.26) * u), "bolha", M.Marble)
					end
					for k = 0, 5 do -- chifres curvos para trás
						local a = math.rad(k * 15)
						x.P(V(0.3 - k * 0.042, 0.3 - k * 0.042, 0.46) * u, OURO:Lerp(claro, k * 0.13), x.topo * C(l * (0.5 + k * 0.1) * u, (0.74 + math.sin(a) * 0.95) * u, (-0.42 + k * 0.27) * u) * A(-52 + k * 9, l * 14, 0), "bolha", M.Metal)
					end
					local base = x.topo * C(l * 0.52 * u, 0.06 * u, -1.84 * u)
					x.anima("balanca", base, 0.22) -- bigodes compridos ao vento
					for k = 0, 7 do
						local g = 0.13 - k * 0.012
						x.P(V(g, g, 0.36) * u, OURO:Lerp(claro, k * 0.09), base * C(l * (0.16 + k * 0.2) * u, math.sin(k * 0.8) * 0.24 * u, k * 0.2 * u) * A(math.cos(k * 0.8) * -28, l * 45, 0), "bolha", M.Metal)
					end
					x.anima()
				end
				for k = 0, 6 do -- crista de chamas nas costas
					local z = -0.7 + k * 0.32
					x.P(V(0.13, 0.62 - math.abs(k - 3) * 0.07, 0.4) * u, if k % 2 == 0 then rgb(255, 206, 90) else rgb(255, 130, 50), x.topo * C(0, (0.84 * math.sqrt(1 - (z / 1.56) ^ 2) + 0.16) * u, z * u) * A(34, 0, 0), "bolha", M.Neon)
				end
			end,
		},
		diamanterosa = { mat = M.Glass, cor = rgb(255, 176, 218), trans = 0.3, reflexo = 0.35, nucleo = rgb(255, 90, 170), aceso = true, metal = rgb(236, 196, 178), forma = "redondo", magia = "gelo", -- ouro rosé
			efeito = function(t) return { F.estrelas(t * 1.4, BRANCO, rgb(255, 150, 215), 18), F.flocos(t * 0.9, rgb(255, 220, 240), rgb(255, 120, 200), 8), F.nevoa(t, rgb(255, 170, 220), 3, 0.3, 0.78) } end,
			vestir = function(x)
				local u = x.u
				F.cristais(x, 14 * x.q, { rgb(255, 200, 230), rgb(255, 130, 195), rgb(255, 236, 248), rgb(226, 130, 255) }, M.Glass, 0.55)
				F.bolinhas(x, 9 * x.q, { BRANCO }, 0.13, M.Neon, 0.06)
				x.anima("orbita", x.topo, 0.9) -- diamantes lapidados girando em volta
				for k = 0, 5 do
					local c = x.topo * A(0, k * 60, 0) * C(1.55 * u, math.sin(k * 2) * 0.16 * u, 0) * A(0, 45, 0)
					local p = x.P(V(0.2, 0.2, 0.2) * u, rgb(255, 210, 236), c * A(45, 0, 35), nil, M.Glass)
					p.Reflectance = 0.4
					x.P(V(0.1, 0.1, 0.1) * u, BRANCO, c, "bolha", M.Neon)
				end
				x.anima()
			end,
		},
		samurai = { mat = M.Metal, cor = rgb(176, 28, 34), reflexo = 0.15, metal = rgb(36, 34, 40), forma = "hex", magia = "fogo", -- laca vermelha, preto e ouro
			efeito = function(t) return { F.flocos(t * 1.2, rgb(255, 190, 205), rgb(255, 90, 110), 12), F.brasas(t, rgb(255, 210, 120), rgb(255, 50, 30), 11), F.faiscas(t * 0.7, BRANCO, rgb(255, 120, 90), 5) } end,
			vestir = function(x)
				local u = x.u
				F.lascas(x, 11 * x.q, rgb(38, 34, 40), rgb(150, 24, 30), M.Metal, 0.12) -- placas da armadura
				for _, l in { -1, 1 } do -- chifres do capacete, em lua crescente, e o brasão dos dois lados
					for k = 0, 7 do
						local a = math.rad(8 + k * 14)
						local g = 0.34 - k * 0.035
						x.P(V(g * 0.6, 0.62, g) * u, OURO:Lerp(BRANCO, k * 0.07), x.topo * C(0, (1.06 + (1 - math.cos(a)) * 1.6) * u, l * math.sin(a) * 1.55 * u) * A(l * math.deg(math.atan2(math.cos(a), math.sin(a))), 0, 0), "bolha", M.Metal)
					end
					x.P(V(0.08, 1.24, 1.24) * u, OURO, x.topo * C(l * 0.33 * u, -0.02 * u, 0), "cilindro", M.Metal)
					x.P(V(0.08, 1.04, 1.04) * u, rgb(30, 26, 32), x.topo * C(l * 0.36 * u, -0.02 * u, 0), "cilindro", M.Metal)
					x.P(V(0.08, 0.5, 0.5) * u, rgb(255, 80, 50), x.topo * C(l * 0.4 * u, -0.02 * u, 0), "cilindro", M.Neon)
					for k = 0, 5 do
						x.P(V(0.08, 0.2, 0.2) * u, OURO, x.topo * C(l * 0.4 * u, -0.02 * u, 0) * A(k * 60, 0, 0) * C(0, 0.38 * u, 0), "bolha", M.Metal)
					end
				end
				x.P(V(0.2, 0.66, 0.66) * u, OURO, x.topo * C(0, 1.16 * u, 0), "cilindro", M.Metal) -- sol do capacete
				x.anima("roda", x.topo * C(0, 1.16 * u, 0) * A(0, 90, 0), 1.2)
				for k = 0, 7 do
					x.P(V(0.12, 0.34, 0.2) * u, rgb(255, 70, 40), x.topo * C(0, 1.16 * u, 0) * A(k * 45, 0, 0) * C(0, 0.42 * u, 0), "bolha", M.Neon)
				end
				x.anima()
			end,
		},
		cyber = { mat = M.DiamondPlate, cor = rgb(52, 56, 78), metal = rgb(150, 156, 176), forma = "anilha", magia = "digital", -- máquina do futuro
			efeito = function(t) return { F.faiscas(t * 0.9, BRANCO, rgb(60, 240, 255), 14), F.bolhas(t * 0.8, rgb(255, 90, 230), rgb(60, 240, 255), 13), F.estrelas(t * 0.8, BRANCO, rgb(255, 80, 220), 5) } end,
			vestir = function(x)
				local u = x.u
				F.circuito(x, 14 * x.q, { rgb(60, 240, 255), rgb(255, 60, 210) })
				for q, giro in { A(0, 0, 0), A(70, 0, 20) } do -- anéis de holograma
					x.anima("gira", x.topo * giro, if q == 1 then 1.3 else -1)
					for k = 0, 15 do
						if k % 4 ~= 3 then
							x.P(V(0.05, 0.12, 0.56) * u, if q == 1 then rgb(60, 240, 255) else rgb(255, 60, 210), x.topo * giro * A(0, k * 22.5, 0) * C((1.95 + q * 0.16) * u, 0, 0), nil, M.Neon)
						end
					end
					x.anima()
				end
				for _, l in { -1, 1 } do -- asas de luz abertas para trás
					for k = 0, 3 do
						local c = x.topo * C(l * 1.02 * u, (0.1 + k * 0.1) * u, (-0.3 + k * 0.12) * u) * A(0, l * 62, 0) * A(-10 - k * 15, 0, 0)
						x.anima("balanca", x.topo * C(l * 1.02 * u, 0, 0), 0.14)
						x.P(V(0.06, 0.24 - k * 0.03, 1.5 - k * 0.24) * u, if k % 2 == 0 then rgb(120, 250, 255) else rgb(255, 120, 230), c * C(0, 0, (0.75 - k * 0.12) * u), nil, M.Neon)
						x.P(V(0.1, 0.12, 1.3 - k * 0.22) * u, rgb(70, 76, 100), c * C(0, -0.14 * u, (0.65 - k * 0.11) * u), nil, M.Metal)
					end
				end
				-- visor com olhos digitais na ponta
				x.P(V(1.5, 0.5, 0.12) * u, rgb(18, 20, 34), x.topo * C(0, 0.06 * u, -1.66 * u), nil, M.Glass)
				for _, l in { -1, 1 } do
					x.P(V(0.4, 0.13, 0.1) * u, rgb(60, 240, 255), x.topo * C(l * 0.36 * u, 0.1 * u, -1.73 * u) * A(0, 0, l * 14), nil, M.Neon)
				end
				x.anima()
			end,
		},
	}
end
