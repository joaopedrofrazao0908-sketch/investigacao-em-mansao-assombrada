-- VOO e PULO INFINITO do dono do jogo (veja compartilhado/Poderes.luau).
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Voo = { subindo = false, descendo = false, voando = false } -- subindo e descendo: botões da tela

local NORMAL = 55
local CHAO = 3.4 -- altura mínima do corpo voando: mais baixo que isso os pés entram no chão
local motor: { raiz: BasePart, hum: Humanoid, ponto: Attachment, forca: LinearVelocity, giro: AlignOrientation }?
local ligados: { [string]: boolean } = {}

local function parar()
	local m = motor
	motor = nil
	Voo.voando = false
	if m then
		m.forca:Destroy()
		m.giro:Destroy()
		m.ponto:Destroy()
		m.hum.PlatformStand = false
	end
end

local function comecar(raiz: BasePart, hum: Humanoid)
	local ponto = Instance.new("Attachment")
	ponto.Name = "PontoVoo"
	ponto.Parent = raiz
	local forca = Instance.new("LinearVelocity")
	forca.Attachment0 = ponto
	forca.RelativeTo = Enum.ActuatorRelativeTo.World
	forca.MaxForce = math.huge
	forca.VectorVelocity = Vector3.zero
	forca.Parent = raiz
	local giro = Instance.new("AlignOrientation")
	giro.Mode = Enum.OrientationAlignmentMode.OneAttachment
	giro.Attachment0 = ponto
	giro.MaxTorque = math.huge
	giro.Responsiveness = 30
	giro.CFrame = raiz.CFrame.Rotation
	giro.Parent = raiz
	hum.PlatformStand = true
	motor = { raiz = raiz, hum = hum, ponto = ponto, forca = forca, giro = giro }
	Voo.voando = true
end

local function tecla(k: Enum.KeyCode): boolean
	return UserInputService:IsKeyDown(k)
end

-- a cada quadro; "pode" é falso durante a tacada
function Voo.quadro(poderes: { [string]: boolean }?, pode: boolean)
	ligados = poderes or {}
	local corpo = Players.LocalPlayer.Character
	local raiz = corpo and corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if not ligados.voar or not pode or not raiz or not hum or hum.Health <= 0 then
		parar()
		return
	end
	if motor and motor.raiz ~= raiz then
		parar() -- o avatar nasceu de novo
	end
	if not motor then
		comecar(raiz, hum)
	end
	local m = motor :: any
	local olhar = workspace.CurrentCamera.CFrame.LookVector
	local reto = Vector3.new(olhar.X, 0, olhar.Z)
	reto = if reto.Magnitude > 0.05 then reto.Unit else Vector3.new(0, 0, -1)
	local andar = hum.MoveDirection -- teclado, controle ou o direcional do celular
	local frente = andar:Dot(reto)
	local escrevendo = UserInputService:GetFocusedTextBox() ~= nil
	local sobe = if Voo.subindo or (not escrevendo and (tecla(Enum.KeyCode.Space) or tecla(Enum.KeyCode.ButtonA))) then 1 else 0
	local desce = if Voo.descendo or (not escrevendo and tecla(Enum.KeyCode.LeftControl)) then 1 else 0
	local rapido = if ligados.velocidade then NORMAL * 2.2 else NORMAL
	-- olhar para cima e andar para a frente também sobe
	local vertical = (frente * olhar.Y + (sobe - desce) * 0.8) * rapido
	if raiz.Position.Y < CHAO + 1.5 then -- perto do chão para de descer
		vertical = math.max(vertical, (CHAO - raiz.Position.Y) * 6)
	end
	m.forca.VectorVelocity = Vector3.new(andar.X * rapido, vertical, andar.Z * rapido)
	m.giro.CFrame = CFrame.lookAt(Vector3.zero, reto) * CFrame.Angles(-0.7 * math.max(0, frente), 0, 0)
end

function Voo.iniciar()
	UserInputService.JumpRequest:Connect(function()
		local corpo = Players.LocalPlayer.Character
		local hum = corpo and corpo:FindFirstChildOfClass("Humanoid")
		if ligados.pulo and hum and not Voo.voando then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end)
end
Voo.parar = parar

return Voo
