--=======================================================
-- CHRISTIAN PRO 67 | Panel personal para Ema
-- LocalScript: StarterPlayer > StarterPlayerScripts
--=======================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")
local mouse = LP:GetMouse()

local VERSION = 3

local GRIS       = Color3.fromRGB(180, 180, 180)
local BLANCO     = Color3.fromRGB(255, 255, 255)
local NOCHE      = Color3.fromRGB(10, 10, 10)
local AZUL       = Color3.fromRGB(40, 40, 40)
local AZUL_CLARO = Color3.fromRGB(75, 75, 75)
local VERDE      = Color3.fromRGB(90, 200, 90)

local httprequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

local ScriptWhitelist = {}
local ForceWhitelist  = {}
local TargetedPlayer  = nil
local FlySpeed        = 50
local PotionTool      = nil
local SavedCheckpoint = nil
local MinesFolder     = nil
local CannonsFolders  = {}
local FreeEmotesEnabled = false

pcall(function()
	MinesFolder = workspace.Landmines
	for _, v in pairs(workspace:GetChildren()) do
		if v.Name == "Cannons" then table.insert(CannonsFolders, v) end
	end
end)

_G.shield = function(id)
	if not table.find(ForceWhitelist, id) then table.insert(ForceWhitelist, id) end
end

--=================== UTILIDADES UI ===================
local function crear(clase, props, padre)
	local obj = Instance.new(clase)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = padre
	return obj
end

local function redondear(obj, r)
	return crear("UICorner", {CornerRadius = UDim.new(0, r)}, obj)
end

local function borde(obj, grosor, color)
	return crear("UIStroke", {Color = color or GRIS, Thickness = grosor, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, obj)
end

local function animar(obj, t, props)
	TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Quad), props):Play()
end

local function texto(txt, props, padre)
	local base = {
		BackgroundTransparency = 1,
		Text = txt,
		Font = Enum.Font.Garamond,
		TextSize = 16,
		TextColor3 = BLANCO,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in pairs(props) do base[k] = v end
	return crear("TextLabel", base, padre)
end

local function avisar(msg, dur)
	pcall(function()
		StarterGui:SetCore("SendNotification", {Title = "Christian Pro 67", Text = msg, Duration = dur or 5})
	end)
end

--=================== LÓGICA DEL JUEGO ===================
local function GetPing()
	return (Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) / 1000
end

local function GetPlayer(display)
	if display == "" then return nil end
	for _, v in pairs(Players:GetPlayers()) do
		if v.Name:lower():match(display) or v.DisplayName:lower():match(display) then
			return v
		end
	end
	return nil
end

local function GetRoot(player)
	local char = player.Character
	if char and char:FindFirstChild("HumanoidRootPart") then
		return char.HumanoidRootPart
	end
end

local function TeleportTO(x, y, z, player, metodo)
	pcall(function()
		if metodo == "safe" then
			task.spawn(function()
				for _ = 1, 30 do
					task.wait()
					GetRoot(LP).Velocity = Vector3.zero
					if player == "pos" then
						GetRoot(LP).CFrame = CFrame.new(x, y, z)
					else
						GetRoot(LP).CFrame = CFrame.new(GetRoot(player).Position) + Vector3.new(0, 2, 0)
					end
				end
			end)
		else
			GetRoot(LP).Velocity = Vector3.zero
			if player == "pos" then
				GetRoot(LP).CFrame = CFrame.new(x, y, z)
			else
				GetRoot(LP).CFrame = CFrame.new(GetRoot(player).Position) + Vector3.new(0, 2, 0)
			end
		end
	end)
end

local function PredictionTP(player, metodo)
	local root = GetRoot(player)
	if not root then return end
	local pos, vel = root.Position, root.Velocity
	local ping = GetPing()
	local destino = CFrame.new(pos.X + vel.X * ping * 3.5, pos.Y + vel.Y * ping * 2, pos.Z + vel.Z * ping * 3.5)
	GetRoot(LP).CFrame = destino
	if metodo == "safe" then
		task.wait()
		GetRoot(LP).CFrame = CFrame.new(pos)
		task.wait()
		GetRoot(LP).CFrame = destino
	end
end

local function Touch(x, root)
	pcall(function()
		x = x:FindFirstAncestorWhichIsA("Part")
		if x and firetouchinterest then
			task.spawn(function()
				firetouchinterest(x, root, 1)
				task.wait()
				firetouchinterest(x, root, 0)
			end)
		end
	end)
end

local function GetPush()
	local temp = nil
	pcall(function()
		if LP.Backpack:FindFirstChild("Push") then
			LP.Backpack.Push.Parent = LP.Character
			temp = LP.Character.Push
		end
		for _, v in pairs(Players:GetPlayers()) do
			if v.Character and v.Character:FindFirstChild("Push") then
				temp = v.Character.Push
			end
		end
	end)
	return temp
end

local function CheckPotion()
	if LP.Backpack:FindFirstChild("potion") then
		PotionTool = LP.Backpack:FindFirstChild("potion")
		return true
	elseif LP.Character and LP.Character:FindFirstChild("potion") then
		PotionTool = LP.Character:FindFirstChild("potion")
		return true
	end
	return false
end

local function Push(Target)
	local pushTool = GetPush()
	if pushTool then
		pcall(function() pushTool.PushTool:FireServer(Target.Character) end)
	end
	for _, nombre in pairs({"Push", "ModdedPush", "ClickTarget", "potion"}) do
		local t = LP.Character and LP.Character:FindFirstChild(nombre)
		if t then
			t.Parent = LP.Backpack
			t.Parent = LP.Character
		end
	end
end

local function ToggleRagdoll(bool)
	pcall(function()
		for _, nombre in pairs({"Falling down", "Swimming", "StartRagdoll", "Pushed", "RagdollMe"}) do
			LP.Character[nombre].Disabled = bool
		end
	end)
end

local function ToggleVoidProtection(bool)
	workspace.FallenPartsDestroyHeight = bool and (0 / 0) or -500
end

local function PlayAnim(id, time, speed)
	pcall(function()
		local hum = LP.Character.Humanoid
		LP.Character.Animate.Disabled = false
		for _, track in pairs(hum:GetPlayingAnimationTracks()) do track:Stop() end
		LP.Character.Animate.Disabled = true
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. id
		local loadanim = hum:LoadAnimation(anim)
		loadanim:Play()
		loadanim.TimePosition = time
		loadanim:AdjustSpeed(speed)
		loadanim.Stopped:Connect(function()
			LP.Character.Animate.Disabled = false
		end)
	end)
end

local function StopAnim()
	pcall(function()
		LP.Character.Animate.Disabled = false
		for _, track in pairs(LP.Character.Humanoid:GetPlayingAnimationTracks()) do track:Stop() end
	end)
end

--=================== REINICIO LIMPIO ===================
local anterior = PlayerGui:FindFirstChild("PanelChristian")
if anterior then anterior:Destroy() end

local gui = crear("ScreenGui", {
	Name = "PanelChristian",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local ANCHO, ALTO = 560, 400

local frame = crear("Frame", {
	Size = UDim2.new(0, ANCHO, 0, ALTO),
	Position = UDim2.new(0, 20, 0, 20),
	BackgroundColor3 = NOCHE,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
}, gui)
redondear(frame, 10)
local marco = borde(frame, 2)

local header = crear("Frame", {
	Size = UDim2.new(1, 0, 0, 58),
	BackgroundColor3 = AZUL,
	BorderSizePixel = 0,
	Active = true,
}, frame)
redondear(header, 10)

texto("PANEL DE CHRISTIAN PRO 67", {
	Position = UDim2.new(0, 14, 0, 8),
	Size = UDim2.new(1, -100, 0, 22),
	Font = Enum.Font.Antique,
	TextSize = 20,
	TextColor3 = GRIS,
}, header)

texto("para que mires quien es pro, Ema — v" .. VERSION, {
	Position = UDim2.new(0, 14, 0, 31),
	Size = UDim2.new(1, -100, 0, 18),
	Font = Enum.Font.Garamond,
	TextSize = 15,
	TextColor3 = BLANCO,
}, header)

local function botonChico(txt, x)
	local b = crear("TextButton", {
		Size = UDim2.new(0, 20, 0, 20),
		Position = UDim2.new(1, x, 0, 6),
		BackgroundColor3 = NOCHE,
		Text = txt,
		TextColor3 = GRIS,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
	}, header)
	redondear(b, 10)
	return b
end

local cerrar = botonChico("X", -26)
local mini   = botonChico("-", -50)

crear("Frame", {
	Size = UDim2.new(1, -30, 0, 1),
	Position = UDim2.new(0, 15, 0, 62),
	BackgroundColor3 = GRIS,
	BorderSizePixel = 0,
}, frame)

--=================== TABS ===================
local tabsFrame = crear("Frame", {
	Size = UDim2.new(0, 106, 1, -76),
	Position = UDim2.new(0, 14, 0, 72),
	BackgroundColor3 = AZUL,
	BorderSizePixel = 0,
}, frame)
redondear(tabsFrame, 8)
borde(tabsFrame, 1)

local secciones = {}
local seccionActiva = nil

local function crearSeccion(nombre, titulo, y)
	local boton = crear("TextButton", {
		Size = UDim2.new(1, -14, 0, 32),
		Position = UDim2.new(0, 7, 0, y),
		BackgroundColor3 = AZUL,
		AutoButtonColor = false,
		Text = titulo,
		TextColor3 = BLANCO,
		Font = Enum.Font.Garamond,
		TextSize = 17,
	}, tabsFrame)
	redondear(boton, 6)

	local scroller = crear("ScrollingFrame", {
		Size = UDim2.new(1, -146, 1, -76),
		Position = UDim2.new(0, 130, 0, 72),
		BackgroundColor3 = AZUL,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = GRIS,
		Visible = false,
	}, frame)
	redondear(scroller, 8)

	secciones[nombre] = {boton = boton, frame = scroller}
	boton.Activated:Connect(function()
		for n, s in pairs(secciones) do
			s.frame.Visible = (n == nombre)
			animar(s.boton, 0.15, {BackgroundColor3 = (n == nombre) and GRIS or AZUL})
			s.boton.TextColor3 = (n == nombre) and NOCHE or BLANCO
		end
		seccionActiva = nombre
	end)
	return scroller
end

local secInicio = crearSeccion("Inicio", "Inicio", 8)
local secJuego = crearSeccion("Juego", "Juego", 46)
local secPersonaje = crearSeccion("Personaje", "Personaje", 84)
local secTarget = crearSeccion("Target", "Target", 122)
local secAnims = crearSeccion("Animaciones", "Animaciones", 160)
local secMisc = crearSeccion("Misc", "Misc", 198)
local secCreditos = crearSeccion("Creditos", "Créditos", 236)

--=================== REJILLA / BOTONES ===================
local function rejilla(padre, canvas)
	local filas = {1, 1}
	padre.CanvasSize = UDim2.new(0, 0, 0, canvas)
	return function(col)
		local y = 14 + (filas[col] - 1) * 42
		filas[col] = filas[col] + 1
		return UDim2.new(0, (col == 1) and 14 or 210, 0, y)
	end
end

local function botonBase(nombre, pos, padre)
	local b = crear("TextButton", {
		Size = UDim2.new(0, 180, 0, 34),
		Position = pos,
		BackgroundColor3 = AZUL,
		AutoButtonColor = false,
		Text = "  " .. nombre,
		TextColor3 = BLANCO,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Garamond,
		TextSize = 17,
	}, padre)
	redondear(b, 6)
	borde(b, 1)
	b.MouseEnter:Connect(function() animar(b, 0.15, {BackgroundColor3 = AZUL_CLARO}) end)
	b.MouseLeave:Connect(function()
		animar(b, 0.15, {BackgroundColor3 = (b.Activo and AZUL_CLARO) or AZUL})
	end)
	return b
end

local function botonToggle(nombre, pos, padre, callback)
	local b = botonBase(nombre, pos, padre)
	b.Activo = false
	local ind = crear("Frame", {
		Size = UDim2.new(0, 10, 0, 10),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundColor3 = GRIS,
		BorderSizePixel = 0,
	}, b)
	redondear(ind, 5)
	b.Activated:Connect(function()
		b.Activo = not b.Activo
		animar(ind, 0.15, {BackgroundColor3 = b.Activo and VERDE or GRIS})
		animar(b, 0.15, {BackgroundColor3 = b.Activo and AZUL_CLARO or AZUL})
		callback(b.Activo)
	end)
	return b
end

local function botonClick(nombre, pos, padre, callback)
	local b = botonBase(nombre, pos, padre)
	b.Activated:Connect(callback)
	return b
end

local function campo(placeholder, pos, padre, ancho)
	local t = crear("TextBox", {
		Size = UDim2.new(0, ancho or 180, 0, 34),
		Position = pos,
		BackgroundColor3 = NOCHE,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = AZUL_CLARO,
		TextColor3 = BLANCO,
		Font = Enum.Font.Garamond,
		TextSize = 16,
	}, padre)
	redondear(t, 6)
	borde(t, 1)
	return t
end

--=================== INICIO ===================
texto("Hola @" .. LP.Name, {
	Position = UDim2.new(0, 16, 0, 16),
	Size = UDim2.new(1, -32, 0, 30),
	Font = Enum.Font.Antique,
	TextSize = 24,
	TextColor3 = GRIS,
}, secInicio)

texto("Panel para ver quien es pro de verdad.\n\nAbre y cierra con la tecla B o con el botón de la derecha de tu pantalla.\n\nTodo lo que actives aquí es solo en tu pantalla, no molesta a nadie.", {
	Position = UDim2.new(0, 16, 0, 54),
	Size = UDim2.new(1, -32, 0, 170),
	Font = Enum.Font.Garamond,
	TextSize = 17,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
}, secInicio)

texto("Hecho por Christian — v" .. VERSION, {
	Position = UDim2.new(0, 16, 0, 240),
	Size = UDim2.new(1, -32, 0, 24),
	Font = Enum.Font.Garamond,
	TextSize = 15,
	TextColor3 = GRIS,
}, secInicio)
secInicio.CanvasSize = UDim2.new(0, 0, 0, 280)

--=================== JUEGO ===================
local posJuego = rejilla(secJuego, 520)

botonToggle("Anti ragdoll", posJuego(1), secJuego, function(on)
	local conexion
	if on then
		ToggleRagdoll(true)
		conexion = GetRoot(LP).ChildAdded:Connect(function(f)
			if f.Name == "PushForce" then
				f.MaxForce = Vector3.zero
				f.Velocity = Vector3.zero
			end
		end)
		secJuego.AntiRagdollConn = conexion
	else
		ToggleRagdoll(false)
		if secJuego.AntiRagdollConn then secJuego.AntiRagdollConn:Disconnect() end
	end
end)

botonToggle("Push aura", posJuego(2), secJuego, function(on)
	if on then
		task.spawn(function()
			repeat
				task.wait(0.3)
				pcall(function()
					for _, v in pairs(Players:GetPlayers()) do
						if v ~= LP and not table.find(ScriptWhitelist, v.UserId) and not table.find(ForceWhitelist, v.UserId) then
							Push(v)
						end
					end
				end)
			until not secJuego.PushAuraActivo
		end)
		secJuego.PushAuraActivo = true
	else
		secJuego.PushAuraActivo = false
	end
end)

botonToggle("Spam mines", posJuego(1), secJuego, function(on)
	local conexion
	if on then
		conexion = LP.Character.Head.ChildAdded:Connect(function(f)
			if f.Name == "BodyVelocity" then
				f.MaxForce = Vector3.zero
				f.Velocity = Vector3.zero
			end
		end)
		secJuego.MinesConn = conexion
		task.spawn(function()
			repeat
				task.wait(1)
				if MinesFolder then
					for _, v in pairs(MinesFolder:GetChildren()) do
						if v.Name == "Landmine" and v:FindFirstChild("HitPart") then
							pcall(function() Touch(v.HitPart.TouchInterest, GetRoot(LP)) end)
						end
					end
				end
			until not secJuego.SpamMinesActivo
		end)
		secJuego.SpamMinesActivo = true
	else
		secJuego.SpamMinesActivo = false
		if secJuego.MinesConn then secJuego.MinesConn:Disconnect() end
	end
end)

botonToggle("Potion fling", posJuego(2), secJuego, function(on)
	if on then
		if CheckPotion() then
			if secJuego.PotionDiActivo then
				secJuego.PotionDiActivo = false
				secJuego.PotionDiBoton.Activo = false
			end
			PotionTool.Parent = LP.Character
			pcall(function()
				PotionTool.InSide.Massless = true
				PotionTool.Cap.Massless = true
				PotionTool.Handle.Massless = true
				PotionTool.GripUp = Vector3.new(0, 1, 0)
				PotionTool.GripPos = Vector3.new(5000, -25, 5000)
				PotionTool.Parent = LP.Backpack
				PotionTool.Parent = LP.Character
			end)
		else
			secJuego.PotionFlingBoton.Activo = false
			avisar("No tienes poción equipada")
		end
	else
		if PotionTool then
			PotionTool.Parent = LP.Character
			pcall(function()
				PotionTool.InSide.Massless = false
				PotionTool.Cap.Massless = false
				PotionTool.Handle.Massless = false
				PotionTool.GripUp = Vector3.new(0, 1, 0)
				PotionTool.GripPos = Vector3.new(0.1, -0.5, 0)
				PotionTool.Parent = LP.Backpack
				PotionTool.Parent = LP.Character
			end)
		end
	end
end)
secJuego.PotionFlingBoton = secJuego:FindFirstChildWhichIsA("TextButton")

botonToggle("Potion dick", posJuego(1), secJuego, function(on)
	if on then
		if CheckPotion() then
			PotionTool.Parent = LP.Character
			PotionTool.GripUp = Vector3.new(1, 0, 0)
			PotionTool.GripPos = Vector3.new(1.5, 0.5, -1.5)
			PotionTool.Parent = LP.Backpack
			PotionTool.Parent = LP.Character
			secJuego.PotionDiActivo = true
		else
			secJuego.PotionDiActivo = false
			avisar("No tienes poción equipada")
		end
	else
		if PotionTool then
			PotionTool.Parent = LP.Character
			PotionTool.GripUp = Vector3.new(0, 1, 0)
			PotionTool.GripPos = Vector3.new(0.1, -0.5, 0)
			PotionTool.Parent = LP.Backpack
			PotionTool.Parent = LP.Character
		end
		secJuego.PotionDiActivo = false
	end
end)

botonToggle("Touch fling", posJuego(2), secJuego, function(on)
	if on then
		local fix = GetRoot(LP).Position
		ToggleVoidProtection(true)
		secJuego.TouchFlingActivo = true
		task.spawn(function()
			repeat
				pcall(function()
					local rv = GetRoot(LP).Velocity
					GetRoot(LP).Velocity = Vector3.new(math.random(-150, 150), -25000, math.random(-150, 150))
					RunService.RenderStepped:Wait()
					GetRoot(LP).Velocity = rv
				end)
				RunService.Heartbeat:Wait()
			until not secJuego.TouchFlingActivo
		end)
		TeleportTO(fix.X, fix.Y, fix.Z, "pos", "safe")
		ToggleVoidProtection(false)
		if secJuego.VoidActivo then ToggleVoidProtection(true) end
	else
		secJuego.TouchFlingActivo = false
	end
end)

botonToggle("Void protection", posJuego(1), secJuego, function(on)
	secJuego.VoidActivo = on
	ToggleVoidProtection(on)
end)

botonClick("Modded push", posJuego(2), secJuego, function()
	local tool = Instance.new("Tool")
	tool.Name = "ModdedPush"
	tool.RequiresHandle = false
	tool.TextureId = "rbxassetid://14478599909"
	tool.ToolTip = "Push de Christian"
	tool.Activated:Connect(function()
		local hit = mouse.Target
		local persona = nil
		if hit and hit.Parent then
			if hit.Parent:IsA("Model") then
				persona = Players:GetPlayerFromCharacter(hit.Parent)
			elseif hit.Parent:IsA("Accessory") then
				persona = Players:GetPlayerFromCharacter(hit.Parent.Parent)
			end
			if persona then
				local pos = GetRoot(LP).CFrame
				PredictionTP(persona)
				task.wait(GetPing() + 0.05)
				Push(persona)
				GetRoot(LP).CFrame = pos
			end
		end
	end)
	tool.Parent = LP.Backpack
end)

botonClick("Push all", posJuego(1), secJuego, function()
	local vieja = GetRoot(LP).Position
	for _, v in pairs(Players:GetPlayers()) do
		pcall(function()
			if v ~= LP and not table.find(ScriptWhitelist, v.UserId) and not table.find(ForceWhitelist, v.UserId) then
				PredictionTP(v)
				task.wait(GetPing() + 0.05)
				Push(v)
			end
		end)
	end
	TeleportTO(vieja.X, vieja.Y, vieja.Z, "pos", "safe")
end)

botonClick("Break cannons", posJuego(2), secJuego, function()
	ToggleVoidProtection(true)
	TeleportTO(0, -10000, 0, "pos")
	task.wait(GetPing() + 0.1)
	ToggleVoidProtection(false)
	task.wait(GetPing() + 0.1)
	for _, folder in pairs(CannonsFolders) do
		for _, v in pairs(folder:GetChildren()) do
			if v.Name == "Cannon" then
				pcall(function() fireclickdetector(v.Cannon_Part.ClickDetector) end)
			end
		end
	end
	if secJuego.VoidActivo then ToggleVoidProtection(true) end
end)

botonClick("Lethal cannons", posJuego(1), secJuego, function()
	for _, folder in pairs(CannonsFolders) do
		for _, v in pairs(folder:GetChildren()) do
			if v.Name == "Cannon" then
				pcall(function()
					LP.Character.Humanoid:ChangeState(15)
					task.wait(GetPing())
					fireclickdetector(v.Cannon_Part.ClickDetector)
					LP.CharacterAdded:Wait()
					task.wait(1)
				end)
			end
		end
	end
end)

botonClick("Chat alert", posJuego(2), secJuego, function()
	for _ = 1, 3 do
		game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer("\u{205F}", "All")
	end
end)

botonClick("TP Cannon 1", posJuego(1), secJuego, function() TeleportTO(-61, 34, -228, "pos", "safe") end)
botonClick("TP Cannon 2", posJuego(2), secJuego, function() TeleportTO(50, 34, -228, "pos", "safe") end)
botonClick("TP Cannon 3", posJuego(1), secJuego, function() TeleportTO(-6, 35, -106, "pos", "safe") end)
botonClick("TP Minefield", posJuego(2), secJuego, function() TeleportTO(-65, 23, -151, "pos", "safe") end)
botonClick("TP Balloon", posJuego(1), secJuego, function() TeleportTO(-118, 23, -126, "pos", "safe") end)
botonClick("TP Stairs", posJuego(2), secJuego, function() TeleportTO(-6, 203, -496, "pos", "safe") end)
botonClick("TP Moving stairs", posJuego(1), secJuego, function() TeleportTO(-210, 87, -224, "pos", "safe") end)
botonClick("TP Spiral stairs", posJuego(2), secJuego, function() TeleportTO(151, 847, -306, "pos", "safe") end)
botonClick("TP Skyscraper", posJuego(1), secJuego, function() TeleportTO(142, 1033, -192, "pos", "safe") end)
botonClick("TP Pool", posJuego(2), secJuego, function() TeleportTO(-133, 65, -321, "pos", "safe") end)

local cmdBar = campo("Comando / chat...", UDim2.new(0, 14, 0, 450), secJuego, 376)
cmdBar.FocusLost:Connect(function()
	if cmdBar.Text ~= "" then
		Players:Chat(cmdBar.Text)
		avisar("Ejecutado: " .. cmdBar.Text)
		cmdBar.Text = ""
	end
end)

--=================== PERSONAJE ===================
local posChar = rejilla(secPersonaje, 300)

botonClick("Walk speed", posChar(1), secPersonaje, function()
	local s = tonumber((secPersonaje.WS.Text:gsub("%D", ""))) or 16
	LP.Character.Humanoid.WalkSpeed = s
	avisar("Velocidad: " .. s)
end)
secPersonaje.WS = campo("Número", posChar(2), secPersonaje)

botonClick("Jump power", posChar(1), secPersonaje, function()
	local p = tonumber((secPersonaje.JP.Text:gsub("%D", ""))) or 50
	LP.Character.Humanoid.JumpPower = p
	avisar("Salto: " .. p)
end)
secPersonaje.JP = campo("Número", posChar(2), secPersonaje)

botonClick("Fly speed", posChar(1), secPersonaje, function()
	FlySpeed = tonumber((secPersonaje.FS.Text:gsub("%D", ""))) or 50
	avisar("Velocidad de vuelo: " .. FlySpeed)
end)
secPersonaje.FS = campo("Número", posChar(2), secPersonaje)

botonClick("Guardar checkpoint", posChar(1), secPersonaje, function()
	SavedCheckpoint = GetRoot(LP).Position
	avisar("Checkpoint guardado")
end)

botonClick("Borrar checkpoint", posChar(2), secPersonaje, function()
	SavedCheckpoint = nil
	avisar("Checkpoint borrado")
end)

botonClick("Respawn", posChar(1), secPersonaje, function()
	local p = GetRoot(LP).Position
	LP.Character.Humanoid.Health = 0
	LP.CharacterAdded:Wait()
	task.wait(GetPing() + 0.1)
	TeleportTO(p.X, p.Y, p.Z, "pos", "safe")
end)

-- FLY
local volando = false
local ctrl = {f = 0, b = 0, l = 0, r = 0}
local lastctrl = {f = 0, b = 0, l = 0, r = 0}
local keyDownConn, keyUpConn

local flyPad = crear("Frame", {
	Size = UDim2.new(0, 100, 0, 100),
	Position = UDim2.new(0, 20, 0, 430),
	BackgroundTransparency = 1,
	Visible = false,
}, gui)

local function padBoton(txt, pos)
	local b = crear("TextButton", {
		Size = UDim2.new(0, 32, 0, 32),
		Position = pos,
		BackgroundColor3 = AZUL,
		BackgroundTransparency = 0.2,
		Text = txt,
		TextColor3 = BLANCO,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
	}, flyPad)
	redondear(b, 16)
	borde(b, 1)
	return b
end

local pW = padBoton("W", UDim2.new(0, 34, 0, 0))
local pA = padBoton("A", UDim2.new(0, 0, 0, 34))
local pS = padBoton("S", UDim2.new(0, 34, 0, 68))
local pD = padBoton("D", UDim2.new(0, 68, 0, 34))

for boton, tecla in pairs({[pW] = "0x57", [pA] = "0x41", [pS] = "0x53", [pD] = "0x44"}) do
	boton.MouseButton1Down:Connect(function() pcall(function() keypress(tecla) end) end)
	boton.MouseButton1Up:Connect(function() pcall(function() keyrelease(tecla) end) end)
end

local flyBoton = botonToggle("Fly", posChar(2), secPersonaje, function(on)
	if on then
		volando = true
		if UIS.TouchEnabled then flyPad.Visible = true end
		local torso = LP.Character.UpperTorso
		task.spawn(function()
			local speed = 0
			local bg = Instance.new("BodyGyro", torso)
			bg.P = 9e4
			bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			bg.CFrame = torso.CFrame
			local bv = Instance.new("BodyVelocity", torso)
			bv.Velocity = Vector3.new(0, 0.1, 0)
			bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			repeat
				task.wait()
				LP.Character.Humanoid.PlatformStand = true
				if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
					speed = math.min(speed + FlySpeed * 0.1, FlySpeed)
				elseif speed ~= 0 then
					speed = math.max(speed - FlySpeed * 0.1, 0)
				end
				if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
					bv.Velocity = ((workspace.CurrentCamera.CFrame.LookVector * (ctrl.f + ctrl.b)) + ((workspace.CurrentCamera.CFrame * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * 0.2, 0).Position) - workspace.CurrentCamera.CFrame.Position)) * speed
					lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
				elseif speed ~= 0 then
					bv.Velocity = ((workspace.CurrentCamera.CFrame.LookVector * (lastctrl.f + lastctrl.b)) + ((workspace.CurrentCamera.CFrame * CFrame.new(lastctrl.l + lastctrl.r, (lastctrl.f + lastctrl.b) * 0.2, 0).Position) - workspace.CurrentCamera.CFrame.Position)) * speed
				else
					bv.Velocity = Vector3.new(0, 0.1, 0)
				end
				bg.CFrame = workspace.CurrentCamera.CFrame * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * speed / FlySpeed), 0, 0)
			until not volando
			ctrl = {f = 0, b = 0, l = 0, r = 0}
			lastctrl = {f = 0, b = 0, l = 0, r = 0}
			bg:Destroy()
			bv:Destroy()
			if LP.Character then LP.Character.Humanoid.PlatformStand = false end
		end)
		keyDownConn = UIS.InputBegan:Connect(function(i, gp)
			if gp then return end
			local k = i.KeyCode.Name:lower()
			if k == "w" then ctrl.f = 1 elseif k == "s" then ctrl.b = -1 elseif k == "a" then ctrl.l = -1 elseif k == "d" then ctrl.r = 1 end
		end)
		keyUpConn = UIS.InputEnded:Connect(function(i)
			local k = i.KeyCode.Name:lower()
			if k == "w" then ctrl.f = 0 elseif k == "s" then ctrl.b = 0 elseif k == "a" then ctrl.l = 0 elseif k == "d" then ctrl.r = 0 end
		end)
	else
		volando = false
		flyPad.Visible = false
		if keyDownConn then keyDownConn:Disconnect() end
		if keyUpConn then keyUpConn:Disconnect() end
	end
end)

--=================== TARGET ===================
local posT = rejilla(secTarget, 400)

local targetImg = crear("ImageLabel", {
	Size = UDim2.new(0, 84, 0, 84),
	Position = UDim2.new(0, 14, 0, 14),
	BackgroundColor3 = NOCHE,
	BorderSizePixel = 0,
	Image = "rbxassetid://10818605405",
}, secTarget)
redondear(targetImg, 8)
borde(targetImg, 1)

local targetNombre = campo("@target...", UDim2.new(0, 108, 0, 14), secTarget, 180)
targetNombre.TextXAlignment = Enum.TextXAlignment.Left

local targetInfo = texto("UserID:\nDisplay:\nJoined:", {
	Position = UDim2.new(0, 108, 0, 54),
	Size = UDim2.new(0, 240, 0, 50),
	Font = Enum.Font.Garamond,
	TextSize = 15,
	TextColor3 = GRIS,
	TextYAlignment = Enum.TextYAlignment.Top,
}, secTarget)

local function actualizarTarget(player)
	if player then
		TargetedPlayer = player.Name
		targetNombre.Text = player.Name
		targetInfo.Text = "UserID: " .. player.UserId .. "\nDisplay: " .. player.DisplayName .. "\nJoined: " .. os.date("%d-%m-%Y", os.time() - player.AccountAge * 86400)
		targetImg.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
	else
		TargetedPlayer = nil
		targetNombre.Text = "@target..."
		targetInfo.Text = "UserID:\nDisplay:\nJoined:"
		targetImg.Image = "rbxassetid://10818605405"
	end
end

botonClick("Elegir target", posT(2), secTarget, function()
	local tool = Instance.new("Tool")
	tool.Name = "ClickTarget"
	tool.RequiresHandle = false
	tool.TextureId = "rbxassetid://2716591855"
	tool.Activated:Connect(function()
		local hit = mouse.Target
		if hit and hit.Parent then
			local persona
			if hit.Parent:IsA("Model") then
				persona = Players:GetPlayerFromCharacter(hit.Parent)
			elseif hit.Parent:IsA("Accessory") then
				persona = Players:GetPlayerFromCharacter(hit.Parent.Parent)
			end
			if persona then actualizarTarget(persona) end
		end
	end)
	tool.Parent = LP.Backpack
end)

targetNombre.FocusLost:Connect(function()
	actualizarTarget(GetPlayer(targetNombre.Text))
end)

local posT2 = rejilla(secTarget, 400)
posT2(1); posT2(1); posT2(1) -- avanza filas ya usadas por imagen/inputs
secTarget.CanvasSize = UDim2.new(0, 0, 0, 400)

botonToggle("View", UDim2.new(0, 14, 0, 120), secTarget, function(on)
	if not TargetedPlayer then return end
	if on then
		task.spawn(function()
			repeat
				pcall(function()
					workspace.CurrentCamera.CameraSubject = Players[TargetedPlayer].Character.Humanoid
				end)
				task.wait(0.5)
			until not secTarget.ViewActivo
			workspace.CurrentCamera.CameraSubject = LP.Character.Humanoid
		end)
		secTarget.ViewActivo = true
	else
		secTarget.ViewActivo = false
	end
end)

botonToggle("Fling", UDim2.new(0, 210, 0, 120), secTarget, function(on)
	if not TargetedPlayer then return end
	if on then
		local vieja = GetRoot(LP).Position
		secTarget.FlingActivo = true
		task.spawn(function()
			repeat
				pcall(function() PredictionTP(Players[TargetedPlayer], "safe") end)
				task.wait()
			until not secTarget.FlingActivo
		end)
		task.spawn(function()
			repeat
				pcall(function()
					local rv = GetRoot(LP).Velocity
					GetRoot(LP).Velocity = Vector3.new(math.random(-150, 150), -25000, math.random(-150, 150))
					RunService.RenderStepped:Wait()
					GetRoot(LP).Velocity = rv
				end)
				RunService.Heartbeat:Wait()
			until not secTarget.FlingActivo
			TeleportTO(vieja.X, vieja.Y, vieja.Z, "pos", "safe")
		end)
	else
		secTarget.FlingActivo = false
	end
end)

botonToggle("Focus", UDim2.new(0, 14, 0, 162), secTarget, function(on)
	if not TargetedPlayer then return end
	if on then
		secTarget.FocusActivo = true
		task.spawn(function()
			repeat
				pcall(function()
					TeleportTO(0, 0, 0, Players[TargetedPlayer])
					Push(Players[TargetedPlayer])
				end)
				task.wait(0.2)
			until not secTarget.FocusActivo
		end)
	else
		secTarget.FocusActivo = false
	end
end)

local function pegar(offset, animId)
	if not TargetedPlayer then return end
	if animId then PlayAnim(animId, 0, 0) end
	local rv = Instance.new("BodyAngularVelocity")
	rv.MaxTorque = Vector3.new(50000, 50000, 50000)
	rv.Parent = GetRoot(LP)
	rv.Name = "Pegado"
	local activo = true
	rv:SetAttribute("Activo", true)
	task.spawn(function()
		repeat
			pcall(function()
				local root = GetRoot(Players[TargetedPlayer])
				GetRoot(LP).CFrame = root.CFrame * offset
				GetRoot(LP).Velocity = Vector3.zero
			end)
			task.wait()
		until not rv:GetAttribute("Activo")
		StopAnim()
		rv:Destroy()
	end)
	secTarget.UltimoPegado = rv
end

local function soltar()
	local rv = secTarget.UltimoPegado
	if rv then rv:SetAttribute("Activo", false) end
end

botonClick("Bang", UDim2.new(0, 210, 0, 162), secTarget, function()
	pegar(CFrame.new(0, 0, 1.1), 5918726674)
end)
botonClick("Stand", UDim2.new(0, 14, 0, 204), secTarget, function()
	pegar(CFrame.new(-3, 1, 0), 13823324057)
end)
botonClick("Headsit", UDim2.new(0, 210, 0, 204), secTarget, function()
	pcall(function() LP.Character.Humanoid.Sit = true end)
	pegar(CFrame.new(0, 2, 0))
end)
botonClick("Backpack", UDim2.new(0, 14, 0, 246), secTarget, function()
	pcall(function() LP.Character.Humanoid.Sit = true end)
	pegar(CFrame.new(0, 0, 1.2) * CFrame.Angles(0, -3, 0))
end)
botonClick("Doggy", UDim2.new(0, 210, 0, 246), secTarget, function()
	pegar(CFrame.new(0, 0.23, 0), 13694096724)
end)
botonClick("Drag", UDim2.new(0, 14, 0, 288), secTarget, function()
	pegar(CFrame.new(0, -2.5, 1) * CFrame.Angles(-2, -3, 0), 10714360343)
end)
botonClick("Soltar", UDim2.new(0, 210, 0, 288), secTarget, soltar)

botonClick("Push", UDim2.new(0, 14, 0, 330), secTarget, function()
	if not TargetedPlayer then return end
	local pos = GetRoot(LP).CFrame
	PredictionTP(Players[TargetedPlayer])
	task.wait(GetPing() + 0.05)
	Push(Players[TargetedPlayer])
	GetRoot(LP).CFrame = pos
end)

botonClick("Whitelist", UDim2.new(0, 210, 0, 330), secTarget, function()
	if not TargetedPlayer then return end
	local id = Players[TargetedPlayer].UserId
	if table.find(ScriptWhitelist, id) then
		table.remove(ScriptWhitelist, table.find(ScriptWhitelist, id))
		avisar(TargetedPlayer .. " fuera de la whitelist")
	else
		table.insert(ScriptWhitelist, id)
		avisar(TargetedPlayer .. " en la whitelist")
	end
end)

botonClick("Teleport", UDim2.new(0, 14, 0, 372), secTarget, function()
	if TargetedPlayer then TeleportTO(0, 0, 0, Players[TargetedPlayer], "safe") end
end)

Players.PlayerRemoving:Connect(function(p)
	if p.Name == TargetedPlayer then
		actualizarTarget(nil)
		avisar("El target se fue")
	end
end)

--=================== ANIMACIONES ===================
local posA = rejilla(secAnims, 640)

local animaciones = {
	{"Vampire", {1083445855, 1083450166, 1083473930, 1083462077, 1083455352, 1083439238, 1083443587}},
	{"Hero", {616111295, 616113536, 616122287, 616117076, 616115533, 616104706, 616108001}},
	{"Zombie", {616158929, 616160636, 616168032, 616163682, 616161997, 616156119, 616157476}},
	{"Mage", {707742142, 707855907, 707897309, 707861613, 707853694, 707826056, 707829716}},
	{"Ghost", {616006778, 616008087, 616010382, 616013216, 616008936, 616003713, 616005863}},
	{"Elder", {845397899, 845400520, 845403856, 845386501, 845398858, 845392038, 845396048}},
	{"Levitation", {616006778, 616008087, 616013216, 616010382, 616008936, 616003713, 616005863}},
	{"Astronaut", {891621366, 891633237, 891667138, 891636393, 891627522, 891609353, 891617961}},
	{"Ninja", {656117400, 656118341, 656121766, 656118852, 656117878, 656114359, 656115606}},
	{"Werewolf", {1083195517, 1083214717, 1083178339, 1083216690, 1083218792, 1083182000, 1083189019}},
	{"Cartoon", {742637544, 742638445, 742640026, 742638842, 742637942, 742636889, 742637151}},
	{"Pirate", {750781874, 750782770, 750785693, 750783738, 750782230, 750779899, 750780242}},
	{"Sneaky", {1132473842, 1132477671, 1132510133, 1132494274, 1132489853, 1132461372, 1132469004}},
	{"Toy", {782841498, 782845736, 782843345, 782842708, 782847020, 782843869, 782846423}},
	{"Knight", {657595757, 657568135, 657552124, 657564596, 658409194, 658360781, 657600338}},
	{"Confident", {1069977950, 1069987858, 1070017263, 1070001516, 1069984524, 1069946257, 1069973677}},
	{"Popstar", {1212900985, 1212900985, 1212980338, 1212980348, 1212954642, 1213044953, 1212900995}},
	{"Princess", {941003647, 941013098, 941028902, 941015281, 941008832, 940996062, 941000007}},
	{"Cowboy", {1014390418, 1014398616, 1014421541, 1014401683, 1014394726, 1014380606, 1014384571}},
	{"Patrol", {1149612882, 1150842221, 1151231493, 1150967949, 1150944216, 1148811837, 1148863382}},
	{"FE Zombie", {3489171152, 3489171152, 3489174223, 3489173414, 616161997, 616156119, 616157476}},
}

local columna = 1
for _, datos in ipairs(animaciones) do
	local nombre, ids = datos[1], datos[2]
	local pos = posA(columna)
	columna = (columna == 1) and 2 or 1
	botonClick(nombre, pos, secAnims, function()
		pcall(function()
			local a = LP.Character.Animate
			a.Disabled = true
			StopAnim()
			a.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=" .. ids[1]
			a.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=" .. ids[2]
			a.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=" .. ids[3]
			a.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=" .. ids[4]
			a.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=" .. ids[5]
			a.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=" .. ids[6]
			a.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=" .. ids[7]
			LP.Character.Humanoid:ChangeState(3)
			a.Disabled = false
		end)
	end)
end

--=================== MISC ===================
local posM = rejilla(secMisc, 360)

botonToggle("Anti fling", posM(1), secMisc, function(on)
	if on then
		_G.AntiFlingToggled = true
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/H20CalibreYT/SystemBroken/main/AntiFling"))()
		end)
	else
		_G.AntiFlingToggled = false
	end
end)

botonToggle("Anti chat spy", posM(2), secMisc, function(on)
	if on then
		secMisc.ChatSpyActivo = true
		task.spawn(function()
			repeat
				task.wait()
				Players:Chat(string.char(math.random(32, 126)))
			until not secMisc.ChatSpyActivo
		end)
	else
		secMisc.ChatSpyActivo = false
	end
end)

botonToggle("Anti AFK", posM(1), secMisc, function(on)
	if on then
		secMisc.AntiAfkConn = LP.Idled:Connect(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	else
		if secMisc.AntiAfkConn then secMisc.AntiAfkConn:Disconnect() end
	end
end)

botonToggle("Shaders", posM(2), secMisc, function(on)
	if on then
		local sky = Instance.new("Sky")
		sky.SkyboxBk = "rbxassetid://144933338"
		sky.SkyboxDn = "rbxassetid://144931530"
		sky.SkyboxFt = "rbxassetid://144933262"
		sky.SkyboxLf = "rbxassetid://144933244"
		sky.SkyboxRt = "rbxassetid://144933299"
		sky.SkyboxUp = "rbxassetid://144931564"
		sky.StarCount = 5000
		sky.SunAngularSize = 5
		sky.Parent = Lighting

		Lighting.Brightness = 2.25
		Lighting.ExposureCompensation = 0.1
		Lighting.ClockTime = 17.55

		crear("BloomEffect", {Intensity = 0.3, Size = 10, Threshold = 0.8, Parent = Lighting})
		crear("BlurEffect", {Size = 5, Parent = Lighting})
		crear("ColorCorrectionEffect", {Contrast = 0.1, Saturation = 0.25, Parent = Lighting})
		crear("SunRaysEffect", {Intensity = 0.1, Spread = 0.8, Parent = Lighting})
	else
		for _, v in pairs(Lighting:GetChildren()) do v:Destroy() end
		Lighting.Brightness = 2
		Lighting.ExposureCompensation = 0
	end
end)

botonClick("Día", posM(1), secMisc, function()
	Lighting.ClockTime = 14
	avisar("Modo día")
end)

botonClick("Noche", posM(2), secMisc, function()
	Lighting.ClockTime = 19
	avisar("Modo noche")
end)

botonClick("Infinite Yield", posM(1), secMisc, function()
	pcall(function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
	end)
end)

botonClick("CMD-X", posM(2), secMisc, function()
	pcall(function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source", true))()
	end)
end)

botonClick("Explode", posM(1), secMisc, function()
	ToggleRagdoll(false)
	task.wait()
	LP.Character.Humanoid:ChangeState(0)
	local bav = Instance.new("BodyAngularVelocity", GetRoot(LP))
	bav.Name = "Spin"
	bav.MaxTorque = Vector3.new(0, math.huge, 0)
	bav.AngularVelocity = Vector3.new(0, 150, 0)
	task.wait(3)
	LP.Character.Humanoid:ChangeState(15)
end)

botonClick("Free emotes", posM(2), secMisc, function()
	if not FreeEmotesEnabled then
		FreeEmotesEnabled = true
		avisar("Cargando emotes...")
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/H20CalibreYT/SystemBroken/main/AllEmotes"))()
		end)
	end
end)

botonClick("Rejoin", posM(1), secMisc, function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end)

botonClick("Server hop", posM(2), secMisc, function()
	if httprequest then
		local ok, cuerpo = pcall(function()
			local r = httprequest({Url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100", game.PlaceId)})
			return HttpService:JSONDecode(r.Body)
		end)
		if ok and cuerpo and cuerpo.data then
			local servidores = {}
			for _, v in pairs(cuerpo.data) do
				if tonumber(v.playing) and tonumber(v.maxPlayers) and v.playing < v.maxPlayers and v.id ~= game.JobId then
					table.insert(servidores, v.id)
				end
			end
			if #servidores > 0 then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, servidores[math.random(1, #servidores)], LP)
			end
		end
	end
end)

local chatBox = campo("Mensaje sin límite de chat...", UDim2.new(0, 14, 0, 310), secMisc, 376)
chatBox.FocusLost:Connect(function()
	if chatBox.Text ~= "" then
		game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(chatBox.Text, "All")
		chatBox.Text = ""
	end
end)

--=================== CRÉDITOS ===================
texto("CHRISTIAN PRO 67", {
	Position = UDim2.new(0, 16, 0, 20),
	Size = UDim2.new(1, -32, 0, 30),
	Font = Enum.Font.Antique,
	TextSize = 24,
	TextColor3 = GRIS,
}, secCreditos)

texto("Hecho por Christian.\nPara Ema.\n\nVersión " .. VERSION .. "\nLógica base: SystemBroken (reescrita y rebrandeada).", {
	Position = UDim2.new(0, 16, 0, 60),
	Size = UDim2.new(1, -32, 0, 160),
	Font = Enum.Font.Garamond,
	TextSize = 17,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
}, secCreditos)
secCreditos.CanvasSize = UDim2.new(0, 0, 0, 240)

--=================== ARRASTRE / MIN / CERRAR ===================
local arrastrando, inicio, posInicial
header.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		arrastrando, inicio, posInicial = true, i.Position, frame.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then arrastrando = false end
		end)
	end
end)

UIS.InputChanged:Connect(function(i)
	if arrastrando and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - inicio
		frame.Position = UDim2.new(posInicial.X.Scale, posInicial.X.Offset + d.X, posInicial.Y.Scale, posInicial.Y.Offset + d.Y)
	end
end)

local minimizado = false
mini.Activated:Connect(function()
	minimizado = not minimizado
	mini.Text = minimizado and "+" or "-"
	animar(frame, 0.3, {Size = UDim2.new(0, ANCHO, 0, minimizado and 58 or ALTO)})
end)

local abrir = crear("TextButton", {
	Size = UDim2.new(0, 90, 0, 40),
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.5, 0),
	BackgroundColor3 = AZUL,
	Text = "Cerrar",
	TextColor3 = BLANCO,
	Font = Enum.Font.Garamond,
	TextSize = 20,
}, gui)
redondear(abrir, 8)
borde(abrir, 2)

local function mostrar(ver)
	frame.Visible = ver
	abrir.Text = ver and "Cerrar" or "Abrir"
end

abrir.Activated:Connect(function() mostrar(not frame.Visible) end)
cerrar.Activated:Connect(function() mostrar(false) end)

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.B then mostrar(not frame.Visible) end
end)

--=================== RESPAWN / LIMPIEZA ===================
LP.CharacterAdded:Connect(function(char)
	task.wait(GetPing() + 0.1)
	char:WaitForChild("Humanoid")
	if SavedCheckpoint then
		TeleportTO(SavedCheckpoint.X, SavedCheckpoint.Y, SavedCheckpoint.Z, "pos", "safe")
	end
	if secJuego.PotionDiActivo then
		secJuego.PotionDiActivo = false
		avisar("Potion dick se desactivó por el respawn")
	end
	if secJuego.PotionFlingActivo then
		secJuego.PotionFlingActivo = false
		avisar("Potion fling se desactivó por el respawn")
	end
	if secJuego.SpamMinesActivo then
		secJuego.SpamMinesActivo = false
		avisar("Spam mines se desactivó por el respawn")
	end
	if volando then
		volando = false
		flyPad.Visible = false
		if flyBoton.Activo then
			flyBoton.Activo = false
			avisar("Fly se desactivó por el respawn")
		end
	end
	char.Humanoid.Died:Connect(function()
		pcall(function()
			char.Pushed.Disabled = false
			char.RagdollMe.Disabled = false
		end)
	end)
end)

secciones["Inicio"].boton.Activated:Connect(function() end)
-- arranca en la primera pestaña
task.defer(function()
	for n, s in pairs(secciones) do
		s.frame.Visible = (n == "Inicio")
		s.boton.TextColor3 = (n == "Inicio") and NOCHE or BLANCO
		if n == "Inicio" then s.boton.BackgroundColor3 = GRIS end
	end
end)

avisar("Panel de Christian Pro 67 cargado", 8)
