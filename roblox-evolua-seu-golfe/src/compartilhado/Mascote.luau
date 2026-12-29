-- MASCOTE: enfeita uma bola de raio 1 para virar a Bia, a abelhinha do tutorial.
local V, C = Vector3.new, CFrame.new
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function A(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local BRANCO, NEON = rgb(255, 255, 255), Enum.Material.Neon

type Peca = (Vector3, Color3, CFrame, string?, Enum.Material?) -> BasePart
-- colar de pecinhas em volta: anel bonito que não tampa a esfera
local function orbita(P: Peca, quantas: number, raio: number, giro: CFrame, tam: Vector3, cores: { Color3 })
	for k = 0, quantas - 1 do
		P(tam, cores[k % #cores + 1], giro * A(0, k * 360 / quantas, 0) * C(raio, 0, 0), "bolha", NEON)
	end
end
-- olhos grandes com brilho, na frente (Z)
local function olhos(P: Peca, iris: Color3, y: number, tam: number, afasta: number)
	for _, l in { -1, 1 } do
		P(V(0.42, 0.52, 0.2) * tam, BRANCO, C(l * afasta, y, 0.88), "bolha")
		P(V(0.27, 0.37, 0.16) * tam, iris, C(l * (afasta - 0.02), y - 0.01, 0.97), "bolha")
		P(V(0.15, 0.23, 0.12) * tam, rgb(20, 12, 35), C(l * (afasta - 0.02), y - 0.01, 1.03), "bolha")
		P(V(0.09, 0.09, 0.07) * tam, BRANCO, C(l * (afasta - 0.02) + 0.05, y + 0.08, 1.08), "bolha", NEON)
	end
end
local function sorriso(P: Peca, y: number, largura: number, cor: Color3)
	for k = -3, 3 do
		P(V(0.13, 0.09, 0.09), cor, C(k / 3 * largura, y + (k / 3) ^ 2 * 0.13, 1 - (k / 3) ^ 2 * largura * 0.3), "bolha")
	end
end
local function bochechas(P: Peca, y: number)
	for _, l in { -1, 1 } do
		P(V(0.25, 0.15, 0.1), rgb(255, 130, 160), C(l * 0.62, y, 0.77), "bolha")
	end
end

return function(P: Peca, i: any)
	for k = -1, 1 do
		local r = math.sqrt(1 - (k * 0.5) ^ 2) * 2.05
		P(V(0.24, r, r), rgb(70, 45, 40), A(0, 90, 0) * C(k * 0.5 + 0.28, 0, 0), "cilindro")
	end
	olhos(P, rgb(120, 70, 30), 0.22, 0.95, 0.34)
	sorriso(P, -0.3, 0.26, rgb(90, 45, 35))
	bochechas(P, -0.1)
	for _, l in { -1, 1 } do
		P(V(1.2, 0.72, 0.1), rgb(205, 245, 255), C(l * 0.95, 1.08, -0.25) * A(0, l * 20, l * 38), "bolha", NEON)
		P(V(0.8, 0.5, 0.1), BRANCO, C(l * 1.12, 0.5, -0.3) * A(0, l * 20, l * 8), "bolha")
		P(V(0.07, 0.62, 0.07), rgb(70, 45, 40), C(l * 0.3, 1.2, 0.35) * A(20, 0, l * -20), "cilindro")
		P(V(0.22, 0.22, 0.22), i.aura, C(l * 0.42, 1.5, 0.47), "bolha", NEON)
	end
	P(V(0.3, 0.3, 0.62), rgb(70, 45, 40), C(0, 0, -1.12) * A(0, 0, 45))
	orbita(P, 12, 1.6, A(12, 0, -14), V(0.18, 0.18, 0.18), { rgb(255, 180, 30), rgb(255, 235, 110) })
end
