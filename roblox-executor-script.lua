--===========================================================
-- CHRISTIAN 67 | panel personal para Ema  (version movil)
-- LocalScript: StarterPlayer > StarterPlayerScripts
--===========================================================

local Players       = game:GetService("Players")
local Lighting      = game:GetService("Lighting")
local TweenService  = game:GetService("TweenService")
local UIS           = game:GetService("UserInputService")
local RunService    = game:GetService("RunService")
local HttpService   = game:GetService("HttpService")
local Stats         = game:GetService("Stats")
local StarterGui    = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")

local LP = Players.LocalPlayer
local mouse
pcall(function() mouse = LP:GetMouse() end)

local NOMBRE_GUI = "Christian67"
local VERSION = 6

local NOCHE      = Color3.fromRGB(12, 12, 14)
local SUPERFICIE = Color3.fromRGB(22, 22, 26)
local TARJETA    = Color3.fromRGB(31, 31, 37)
local TARJETA2   = Color3.fromRGB(46, 46, 54)
local TEXTO      = Color3.fromRGB(235, 235, 242)
local TEXTO2     = Color3.fromRGB(140, 140, 152)
local ACENTO     = Color3.fromRGB(120, 200, 255)

local PRESETS = {
	Color3.fromRGB(120, 200, 255),
	Color3.fromRGB(255, 120, 170),
	Color3.fromRGB(140, 235, 150),
	Color3.fromRGB(255, 200, 110),
}

local objetosAcento, filasToggle = {}, {}
local httprequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

local ScriptWhitelist, ForceWhitelist = {}, {}
local TargetedPlayer, PotionTool, SavedCheckpoint, MinesFolder = nil, nil, nil, nil
local FlySpeed = 50
local CannonsFolders = {}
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

--======================== UTILIDADES ========================
local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in pairs(props) do o[k] = v end
	if padre then o.Parent = padre end
	return o
end

local function redondear(o, r)
	return crear("UICorner", {CornerRadius = UDim.new(0, r)}, o)
end

local function borde(o, grosor, color)
	return crear("UIStroke", {Color = color or TARJETA2, Thickness = grosor, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end

local function acento(o, prop)
	table.insert(objetosAcento, {o, prop})
	o[prop] = ACENTO
end

local function animar(o, t, props)
	TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), props):Play()
end

local function texto(txt, props, padre)
	local base = {
		BackgroundTransparency = 1,
		Text = txt,
		Font = Enum.Font.Gotham,
		TextSize = 14,
		TextColor3 = TEXTO,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in pairs(props) do base[k] = v end
	return crear("TextLabel", base, padre)
end

local function avisar(msg, dur)
	pcall(function()
		StarterGui:SetCore("SendNotification", {Title = "Christian 67", Text = msg, Duration = dur or 4})
	end)
end

--======================== LÓGICA ========================
local function GetPing()
	local ok, v = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
	end)
	return (ok and tonumber(v)) or 0.05
end

local function GetPlayer(d)
	if d == "" then return nil end
	for _, v in pairs(Players:GetPlayers()) do
		if v.Name:lower():match(d) or v.DisplayName:lower():match(d) then return v end
	end
end

local function GetRoot(p)
	local c = p and p.Character
	if c and c:FindFirstChild("HumanoidRootPart") then return c.HumanoidRootPart end
end

local function TeleportTO(x, y, z, player, metodo)
	pcall(function()
		local root = GetRoot(LP)
		if not root then return end
		if metodo == "safe" then
			task.spawn(function()
				for _ = 1, 30 do
					task.wait()
					root.Velocity = Vector3.zero
					if player == "pos" then root.CFrame = CFrame.new(x, y, z)
					else
						local otro = GetRoot(player)
						if otro then root.CFrame = CFrame.new(otro.Position) + Vector3.new(0, 2, 0) end
					end
				end
			end)
		else
			root.Velocity = Vector3.zero
			if player == "pos" then root.CFrame = CFrame.new(x, y, z)
			else
				local otro = GetRoot(player)
				if otro then root.CFrame = CFrame.new(otro.Position) + Vector3.new(0, 2, 0) end
			end
		end
	end)
end

local function PredictionTP(player, metodo)
	local root, mio = GetRoot(player), GetRoot(LP)
	if not root or not mio then return end
	local pos, vel, ping = root.Position, root.Velocity, GetPing()
	local destino = CFrame.new(pos.X + vel.X * ping * 3.5, pos.Y + vel.Y * ping * 2, pos.Z + vel.Z * ping * 3.5)
	mio.CFrame = destino
	if metodo == "safe" then
		task.wait(); mio.CFrame = CFrame.new(pos); task.wait(); mio.CFrame = destino
	end
end

local function Touch(x, root)
	pcall(function()
		x = x:FindFirstAncestorWhichIsA("Part")
		if x and firetouchinterest then
			task.spawn(function()
				firetouchinterest(x, root, 1); task.wait(); firetouchinterest(x, root, 0)
			end)
		end
	end)
end

local function GetPush()
	local temp
	pcall(function()
		if LP.Backpack:FindFirstChild("Push") then
			LP.Backpack.Push.Parent = LP.Character
			temp = LP.Character.Push
		end
		for _, v in pairs(Players:GetPlayers()) do
			if v.Character and v.Character:FindFirstChild("Push") then temp = v.Character.Push end
		end
	end)
	return temp
end

local function CheckPotion()
	if LP.Backpack:FindFirstChild("potion") then
		PotionTool = LP.Backpack.potion; return true
	elseif LP.Character and LP.Character:FindFirstChild("potion") then
		PotionTool = LP.Character.potion; return true
	end
	return false
end

local function Push(Target)
	local t = GetPush()
	if t then pcall(function() t.PushTool:FireServer(Target.Character) end) end
	for _, n in pairs({"Push", "ModdedPush", "ClickTarget", "potion"}) do
		local tool = LP.Character and LP.Character:FindFirstChild(n)
		if tool then tool.Parent = LP.Backpack; tool.Parent = LP.Character end
	end
end

local function ToggleRagdoll(b)
	pcall(function()
		for _, n in pairs({"Falling down", "Swimming", "StartRagdoll", "Pushed", "RagdollMe"}) do
			LP.Character[n].Disabled = b
		end
	end)
end

local function ToggleVoid(b)
	pcall(function() workspace.FallenPartsDestroyHeight = b and (0 / 0) or -500 end)
end

local function PlayAnim(id, t, s)
	pcall(function()
		local hum = LP.Character.Humanoid
		LP.Character.Animate.Disabled = false
		for _, tr in pairs(hum:GetPlayingAnimationTracks()) do tr:Stop() end
		LP.Character.Animate.Disabled = true
		local a = Instance.new("Animation")
		a.AnimationId = "rbxassetid://" .. id
		local l = hum:LoadAnimation(a)
		l:Play(); l.TimePosition = t; l:AdjustSpeed(s)
		l.Stopped:Connect(function() LP.Character.Animate.Disabled = false end)
	end)
end

local function StopAnim()
	pcall(function()
		LP.Character.Animate.Disabled = false
		for _, tr in pairs(LP.Character.Humanoid:GetPlayingAnimationTracks()) do tr:Stop() end
	end)
end

--======================== CONTENEDOR SEGURO ========================
local function contenedorSeguro()
	local candidatos = {}
	if gethui then table.insert(candidatos, gethui) end
	table.insert(candidatos, function() return game:GetService("CoreGui") end)
	table.insert(candidatos, function() return LP:WaitForChild("PlayerGui", 10) end)

	for _, obtener in ipairs(candidatos) do
		local ok, padre = pcall(obtener)
		if ok and typeof(padre) == "Instance" then
			pcall(function()
				local viejo = padre:FindFirstChild(NOMBRE_GUI)
				if viejo then viejo:Destroy() end
			end)
			local g = Instance.new("ScreenGui")
			g.Name = NOMBRE_GUI
			g.ResetOnSpawn = false
			g.IgnoreGuiInset = true
			g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			g.DisplayOrder = 50
			local ok2 = pcall(function() g.Parent = padre end)
			if ok2 and g.Parent then return g end
			pcall(function() g:Destroy() end)
		end
	end
end

local gui = contenedorSeguro()
if not gui then
	pcall(function()
		StarterGui:SetCore("SendNotification", {Title = "Christian 67", Text = "No se pudo crear la interfaz", Duration = 6})
	end)
	return
end

--======================== VENTANA (medidas relativas) ========================
local panel = crear("Frame", {
	Size = UDim2.new(0.95, 0, 0.8, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = NOCHE,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
}, gui)
redondear(panel, 14)
borde(panel, 1.5, TARJETA2)
crear("UISizeConstraint", {MaxSize = Vector2.new(640, 480), MinSize = Vector2.new(280, 330)}, panel)

local ALTO_HEADER = 78
local ALTO_TABS = 34

local header = crear("Frame", {
	Size = UDim2.new(1, 0, 0, ALTO_HEADER),
	BackgroundColor3 = SUPERFICIE,
	BorderSizePixel = 0,
	Active = true,
}, panel)
redondear(header, 14)

local linea = crear("Frame", {
	Size = UDim2.new(1, -24, 0, 2),
	Position = UDim2.new(0, 12, 0, ALTO_HEADER - 2),
	BackgroundColor3 = ACENTO,
	BorderSizePixel = 0,
}, header)
redondear(linea, 2)
acento(linea, "BackgroundColor3")

texto("⋮⋮", {
	Position = UDim2.new(0, 10, 0, 8),
	Size = UDim2.new(0, 26, 0, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = TEXTO2,
}, header)

texto("CHRISTIAN 67", {
	Position = UDim2.new(0, 38, 0, 7),
	Size = UDim2.new(0.55, 0, 0, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
}, header)

texto("para Ema  ·  v" .. VERSION, {
	Position = UDim2.new(0, 38, 0, 27),
	Size = UDim2.new(0.55, 0, 0, 14),
	TextSize = 11,
	TextColor3 = TEXTO2,
}, header)

local buscar = crear("TextBox", {
	Size = UDim2.new(0.6, 0, 0, 22),
	Position = UDim2.new(0.03, 0, 0, 48),
	BackgroundColor3 = TARJETA,
	BorderSizePixel = 0,
	PlaceholderText = "buscar...",
	PlaceholderColor3 = TEXTO2,
	Text = "",
	TextColor3 = TEXTO,
	Font = Enum.Font.Gotham,
	TextSize = 12,
}, header)
redondear(buscar, 8)
borde(buscar, 1)

for i, c in ipairs(PRESETS) do
	local p = crear("TextButton", {
		Size = UDim2.new(0, 18, 0, 18),
		Position = UDim2.new(0.66, (i - 1) * 21, 0, 50),
		BackgroundColor3 = c,
		Text = "",
		BorderSizePixel = 0,
	}, header)
	redondear(p, 9)
	p.Activated:Connect(function()
		ACENTO = c
		for _, d in pairs(objetosAcento) do pcall(function() d[1][d[2]] = c end) end
		for _, f in pairs(filasToggle) do if f.Activo then pcall(function() f.aplicar(true) end) end end
	end)
end

local function botonHeader(txt, x)
	local b = crear("TextButton", {
		Size = UDim2.new(0, 26, 0, 26),
		Position = UDim2.new(1, x, 0, 8),
		BackgroundColor3 = TARJETA,
		Text = txt,
		TextColor3 = TEXTO2,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		BorderSizePixel = 0,
	}, header)
	redondear(b, 13)
	return b
end
local cerrar = botonHeader("×", -32)
local mini   = botonHeader("–", -62)

--======================== PESTAÑAS ========================
local barraTabs = crear("ScrollingFrame", {
	Size = UDim2.new(1, -20, 0, ALTO_TABS),
	Position = UDim2.new(0, 10, 0, ALTO_HEADER + 6),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.X,
}, panel)

local secciones = {}
local seccionActual = "Inicio"

local function irA(clave)
	seccionActual = clave
	for k, s in pairs(secciones) do
		s.frame.Visible = (k == clave)
		animar(s.chip, 0.15, {BackgroundColor3 = (k == clave) and ACENTO or TARJETA})
		s.chip.TextColor3 = (k == clave) and NOCHE or TEXTO2
	end
end

local function nuevaSeccion(clave, etiqueta, x, descripcion)
	local chip = crear("TextButton", {
		Size = UDim2.new(0, 74, 0, 28),
		Position = UDim2.new(0, x, 0, 2),
		BackgroundColor3 = TARJETA,
		Text = etiqueta,
		TextColor3 = TEXTO2,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, barraTabs)
	redondear(chip, 14)

	local cont = crear("ScrollingFrame", {
		Size = UDim2.new(1, -20, 1, -(ALTO_HEADER + ALTO_TABS + 18)),
		Position = UDim2.new(0, 10, 0, ALTO_HEADER + ALTO_TABS + 10),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = TARJETA2,
		Visible = false,
	}, panel)

	if descripcion then
		texto(descripcion, {Size = UDim2.new(1, 0, 0, 16), TextSize = 11, TextColor3 = TEXTO2}, cont)
	end

	secciones[clave] = {chip = chip, frame = cont}
	chip.Activated:Connect(function() irA(clave) end)
	return cont
end

local secInicio = nuevaSeccion("Inicio", "Inicio", 0, nil)
local secJuego  = nuevaSeccion("Juego", "Juego", 80, "cannons, minas, fling y teletransportes")
local secPers   = nuevaSeccion("Personaje", "Pers.", 160, "movimiento, vuelo y checkpoints")
local secTarget = nuevaSeccion("Target", "Target", 240, "elige a alguien y hazle de todo")
local secAnim   = nuevaSeccion("Animaciones", "Anim", 320, "paquetes de animación")
local secMisc   = nuevaSeccion("Misc", "Misc", 400, "utilidades y servidores")
local secInfo   = nuevaSeccion("Info", "Info", 480, nil)

--======================== HELPERS ========================
local ESC_1, ESC_2, ANCHO_FILA = 0.02, 0.51, 0.47

local function rejilla(padre, canvas, desde)
	local filas = {1, 1}
	padre.CanvasSize = UDim2.new(0, 0, 0, canvas + (desde or 0))
	return function(col)
		local y = (desde or 0) + (filas[col] - 1) * 48
		filas[col] = filas[col] + 1
		return UDim2.new((col == 1) and ESC_1 or ESC_2, 0, 0, y)
	end
end

local function baseFila(nombre, pos, padre)
	local fila = crear("TextButton", {
		Size = UDim2.new(ANCHO_FILA, 0, 0, 42),
		Position = pos,
		BackgroundColor3 = TARJETA,
		Text = "",
		BorderSizePixel = 0,
		AutoButtonColor = false,
	}, padre)
	redondear(fila, 9)
	local st = borde(fila, 1, TARJETA2)
	fila.Nombre = nombre

	texto(nombre, {
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -58, 1, 0),
		TextSize = 13,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
	}, fila)

	fila.MouseEnter:Connect(function() animar(st, 0.15, {Color = TEXTO2}) end)
	fila.MouseLeave:Connect(function() animar(st, 0.15, {Color = TARJETA2}) end)
	return fila
end

local function filaToggle(nombre, pos, padre, callback)
	local fila = baseFila(nombre, pos, padre)
	fila.Activo = false

	local track = crear("Frame", {
		Size = UDim2.new(0, 34, 0, 20),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		BackgroundColor3 = TARJETA2,
		BorderSizePixel = 0,
	}, fila)
	redondear(track, 10)

	local knob = crear("Frame", {
		Size = UDim2.new(0, 16, 0, 16),
		Position = UDim2.new(0, 2, 0.5, -8),
		BackgroundColor3 = TEXTO2,
		BorderSizePixel = 0,
	}, track)
	redondear(knob, 8)

	function fila.aplicar(estado)
		fila.Activo = estado
		animar(track, 0.16, {BackgroundColor3 = estado and ACENTO or TARJETA2})
		animar(knob, 0.16, {
			Position = estado and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
			BackgroundColor3 = estado and NOCHE or TEXTO2,
		})
		local etiqueta = fila:FindFirstChildWhichIsA("TextLabel")
		if etiqueta then animar(etiqueta, 0.16, {TextColor3 = estado and ACENTO or TEXTO}) end
	end

	fila.Activated:Connect(function()
		fila.aplicar(not fila.Activo)
		local ok, err = pcall(callback, fila.Activo)
		if not ok then warn("[Christian67] " .. tostring(err)) end
	end)
	table.insert(filasToggle, fila)
	return fila
end

local function filaAccion(nombre, pos, padre, callback)
	local fila = baseFila(nombre, pos, padre)
	texto("›", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 14, 0, 20),
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = TEXTO2,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, fila)
	fila.Activated:Connect(function()
		local ok, err = pcall(callback)
		if not ok then warn("[Christian67] " .. tostring(err)) end
	end)
	return fila
end

local function chip(nombre, pos, padre, callback)
	local c = crear("TextButton", {
		Size = UDim2.new(0.31, 0, 0, 32),
		Position = pos,
		BackgroundColor3 = TARJETA,
		Text = nombre,
		TextColor3 = TEXTO,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		TextWrapped = true,
	}, padre)
	redondear(c, 8)
	borde(c, 1, TARJETA2)
	c.Nombre = nombre
	c.Activated:Connect(function()
		local ok, err = pcall(callback)
		if not ok then warn("[Christian67] " .. tostring(err)) end
	end)
	return c
end

local function campo(placeholder, pos, padre, ancho)
	local t = crear("TextBox", {
		Size = UDim2.new(ancho or ANCHO_FILA, 0, 0, 36),
		Position = pos,
		BackgroundColor3 = SUPERFICIE,
		BorderSizePixel = 0,
		PlaceholderText = placeholder,
		PlaceholderColor3 = TEXTO2,
		Text = "",
		TextColor3 = TEXTO,
		Font = Enum.Font.Gotham,
		TextSize = 13,
	}, padre)
	redondear(t, 8)
	borde(t, 1, TARJETA2)
	return t
end

--======================== INICIO ========================
texto("Hola, @" .. LP.Name, {
	Size = UDim2.new(1, 0, 0, 28),
	Font = Enum.Font.GothamBold,
	TextSize = 20,
}, secInicio)

texto("Toca las pestañas para cambiar de sección. Arrastra el panel desde la cabecera para moverlo. El botón de la derecha lo abre y lo cierra.", {
	Position = UDim2.new(0, 0, 0, 34),
	Size = UDim2.new(1, 0, 0, 70),
	TextSize = 13,
	TextColor3 = TEXTO2,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
}, secInicio)

local estadoBar = crear("Frame", {
	Size = UDim2.new(1, 0, 0, 40),
	Position = UDim2.new(0, 0, 0, 112),
	BackgroundColor3 = TARJETA,
	BorderSizePixel = 0,
}, secInicio)
redondear(estadoBar, 9)
borde(estadoBar, 1, TARJETA2)

local lblPing = texto("ping: -- ms", {
	Position = UDim2.new(0, 12, 0, 0),
	Size = UDim2.new(1, -24, 1, 0),
	TextSize = 12,
	TextColor3 = TEXTO2,
	TextYAlignment = Enum.TextYAlignment.Center,
}, estadoBar)

task.spawn(function()
	while gui.Parent do
		task.wait(1)
		pcall(function()
			lblPing.Text = string.format("ping: %d ms  ·  jugadores: %d", math.floor(GetPing() * 1000), #Players:GetPlayers())
		end)
	end
end)
secInicio.CanvasSize = UDim2.new(0, 0, 0, 170)

--======================== JUEGO ========================
local pJ = rejilla(secJuego, 480, 24)

filaToggle("Anti ragdoll", pJ(1), secJuego, function(on)
	if on then
		ToggleRagdoll(true)
		local r = GetRoot(LP)
		if r then
			secJuego.RagdollConn = r.ChildAdded:Connect(function(f)
				if f.Name == "PushForce" then f.MaxForce = Vector3.zero; f.Velocity = Vector3.zero end
			end)
		end
	else
		ToggleRagdoll(false)
		if secJuego.RagdollConn then secJuego.RagdollConn:Disconnect() end
	end
end)

local filaAura = filaToggle("Push aura", pJ(2), secJuego, function(on)
	if on then
		task.spawn(function()
			repeat
				task.wait(0.3)
				pcall(function()
					for _, v in pairs(Players:GetPlayers()) do
						if v ~= LP and not table.find(ScriptWhitelist, v.UserId) and not table.find(ForceWhitelist, v.UserId) then Push(v) end
					end
				end)
			until not filaAura.Activo
		end)
	end
end)

local filaMines = filaToggle("Spam mines", pJ(1), secJuego, function(on)
	if on then
		if LP.Character then
			secJuego.MinesConn = LP.Character.Head.ChildAdded:Connect(function(f)
				if f.Name == "BodyVelocity" then f.MaxForce = Vector3.zero; f.Velocity = Vector3.zero end
			end)
		end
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
			until not filaMines.Activo
		end)
	else
		if secJuego.MinesConn then secJuego.MinesConn:Disconnect() end
	end
end)

local filaPotionFling = filaToggle("Potion fling", pJ(2), secJuego, function(on)
	if on then
		if not CheckPotion() then filaPotionFling.aplicar(false); avisar("no tienes poción"); return end
		if filaPotionDi.Activo then filaPotionDi.aplicar(false) end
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
	elseif PotionTool then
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
end)

local filaPotionDi = filaToggle("Potion dick", pJ(1), secJuego, function(on)
	if on then
		if not CheckPotion() then filaPotionDi.aplicar(false); avisar("no tienes poción"); return end
		if filaPotionFling.Activo then filaPotionFling.aplicar(false) end
		PotionTool.Parent = LP.Character
		PotionTool.GripUp = Vector3.new(1, 0, 0)
		PotionTool.GripPos = Vector3.new(1.5, 0.5, -1.5)
		PotionTool.Parent = LP.Backpack
		PotionTool.Parent = LP.Character
	elseif PotionTool then
		PotionTool.Parent = LP.Character
		PotionTool.GripUp = Vector3.new(0, 1, 0)
		PotionTool.GripPos = Vector3.new(0.1, -0.5, 0)
		PotionTool.Parent = LP.Backpack
		PotionTool.Parent = LP.Character
	end
end)

local filaVoid = filaToggle("Void protection", pJ(1), secJuego, function(on)
	ToggleVoid(on)
end)

local filaTouchFling = filaToggle("Touch fling", pJ(2), secJuego, function(on)
	if on then
		local r = GetRoot(LP)
		if not r then filaTouchFling.aplicar(false); return end
		local p = r.Position
		ToggleVoid(true)
		task.spawn(function()
			repeat
				pcall(function()
					local rv = GetRoot(LP).Velocity
					GetRoot(LP).Velocity = Vector3.new(math.random(-150, 150), -25000, math.random(-150, 150))
					RunService.RenderStepped:Wait()
					GetRoot(LP).Velocity = rv
				end)
				RunService.Heartbeat:Wait()
			until not filaTouchFling.Activo
		end)
		TeleportTO(p.X, p.Y, p.Z, "pos", "safe")
		ToggleVoid(filaVoid.Activo)
	else
		ToggleVoid(filaVoid.Activo)
	end
end)

filaAccion("Modded push", pJ(2), secJuego, function()
	local tool = Instance.new("Tool")
	tool.Name = "ModdedPush"
	tool.RequiresHandle = false
	tool.TextureId = "rbxassetid://14478599909"
	tool.ToolTip = "push de Christian"
	tool.Activated:Connect(function()
		if not mouse then return end
		local hit = mouse.Target
		if not hit or not hit.Parent then return end
		local persona
		if hit.Parent:IsA("Model") then persona = Players:GetPlayerFromCharacter(hit.Parent)
		elseif hit.Parent:IsA("Accessory") then persona = Players:GetPlayerFromCharacter(hit.Parent.Parent) end
		if persona then
			local pos = GetRoot(LP).CFrame
			PredictionTP(persona)
			task.wait(GetPing() + 0.05)
			Push(persona)
			GetRoot(LP).CFrame = pos
		end
	end)
	tool.Parent = LP.Backpack
	avisar("push modded en la mochila")
end)

filaAccion("Push all", pJ(1), secJuego, function()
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

filaAccion("Break cannons", pJ(2), secJuego, function()
	ToggleVoid(true)
	TeleportTO(0, -10000, 0, "pos")
	task.wait(GetPing() + 0.1)
	ToggleVoid(false)
	task.wait(GetPing() + 0.1)
	for _, folder in pairs(CannonsFolders) do
		for _, v in pairs(folder:GetChildren()) do
			if v.Name == "Cannon" then pcall(function() fireclickdetector(v.Cannon_Part.ClickDetector) end) end
		end
	end
	ToggleVoid(filaVoid.Activo)
end)

filaAccion("Lethal cannons", pJ(1), secJuego, function()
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

filaAccion("Chat alert", pJ(2), secJuego, function()
	for _ = 1, 3 do
		game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer("\u{205F}", "All")
	end
end)

local cmdBar = campo("comando de chat...", pJ(1), secJuego)
cmdBar.FocusLost:Connect(function()
	if cmdBar.Text ~= "" then
		Players:Chat(cmdBar.Text)
		avisar("ejecutado: " .. cmdBar.Text)
		cmdBar.Text = ""
	end
end)

local pTP = rejilla(secJuego, 740, 420)
local tps = {
	{"Cannon 1", -61, 34, -228}, {"Cannon 2", 50, 34, -228}, {"Cannon 3", -6, 35, -106},
	{"Minefield", -65, 23, -151}, {"Balloon", -118, 23, -126}, {"Stairs", -6, 203, -496},
	{"Moving stairs", -210, 87, -224}, {"Spiral stairs", 151, 847, -306}, {"Skyscraper", 142, 1033, -192},
	{"Pool", -133, 65, -321},
}
local colTp = 1
for _, tp in ipairs(tps) do
	local pos = pTP(colTp)
	colTp = (colTp == 1) and 2 or 1
	filaAccion("TP " .. tp[1], pos, secJuego, function()
		TeleportTO(tp[2], tp[3], tp[4], "pos", "safe")
	end)
end
secJuego.CanvasSize = UDim2.new(0, 0, 0, 740)

--======================== PERSONAJE ========================
local pP = rejilla(secPers, 340, 24)

filaAccion("Aplicar walk speed", pP(1), secPers, function()
	local s = tonumber((secPers.WS.Text:gsub("%D", ""))) or 16
	LP.Character.Humanoid.WalkSpeed = s
	avisar("velocidad: " .. s)
end)
secPers.WS = campo("número", pP(2), secPers)

filaAccion("Aplicar jump power", pP(1), secPers, function()
	local j = tonumber((secPers.JP.Text:gsub("%D", ""))) or 50
	LP.Character.Humanoid.JumpPower = j
	avisar("salto: " .. j)
end)
secPers.JP = campo("número", pP(2), secPers)

filaAccion("Aplicar fly speed", pP(1), secPers, function()
	FlySpeed = tonumber((secPers.FS.Text:gsub("%D", ""))) or 50
	avisar("vuelo: " .. FlySpeed)
end)
secPers.FS = campo("número", pP(2), secPers)

filaAccion("Guardar checkpoint", pP(1), secPers, function()
	local r = GetRoot(LP)
	if r then SavedCheckpoint = r.Position; avisar("checkpoint guardado") end
end)

filaAccion("Borrar checkpoint", pP(2), secPers, function()
	SavedCheckpoint = nil
	avisar("checkpoint borrado")
end)

filaAccion("Respawn", pP(1), secPers, function()
	local r = GetRoot(LP)
	local p = r and r.Position
	LP.Character.Humanoid.Health = 0
	LP.CharacterAdded:Wait()
	task.wait(GetPing() + 0.1)
	if p then TeleportTO(p.X, p.Y, p.Z, "pos", "safe") end
end)

local volando = false
local ctrl = {f = 0, b = 0, l = 0, r = 0}
local lastctrl = {f = 0, b = 0, l = 0, r = 0}
local kd, ku

local pad = crear("Frame", {
	Size = UDim2.new(0, 96, 0, 96),
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	BackgroundTransparency = 1,
	Visible = false,
}, gui)

local function padBoton(txt, pos)
	local b = crear("TextButton", {
		Size = UDim2.new(0, 30, 0, 30),
		Position = pos,
		BackgroundColor3 = TARJETA,
		BackgroundTransparency = 0.15,
		Text = txt,
		TextColor3 = TEXTO,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		BorderSizePixel = 0,
	}, pad)
	redondear(b, 15)
	return b
end

for b, tecla in pairs({
	[padBoton("W", UDim2.new(0, 33, 0, 0))] = "0x57",
	[padBoton("A", UDim2.new(0, 0, 0, 33))] = "0x41",
	[padBoton("S", UDim2.new(0, 33, 0, 66))] = "0x53",
	[padBoton("D", UDim2.new(0, 66, 0, 33))] = "0x44",
}) do
	b.MouseButton1Down:Connect(function() pcall(function() keypress(tecla) end) end)
	b.MouseButton1Up:Connect(function() pcall(function() keyrelease(tecla) end) end)
end

local filaFly = filaToggle("Fly", pP(2), secPers, function(on)
	if on then
		local char = LP.Character
		if not char or not char:FindFirstChild("UpperTorso") then
			filaFly.aplicar(false); avisar("tu personaje no tiene UpperTorso"); return
		end
		volando = true
		pad.Visible = abierto
		local torso = char.UpperTorso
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
				if LP.Character then LP.Character.Humanoid.PlatformStand = true end
				if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
					speed = math.min(speed + FlySpeed * 0.1, FlySpeed)
				elseif speed ~= 0 then
					speed = math.max(speed - FlySpeed * 0.1, 0)
				end
				local cam = workspace.CurrentCamera.CFrame
				if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
					bv.Velocity = ((cam.LookVector * (ctrl.f + ctrl.b)) + ((cam * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * 0.2, 0).Position) - cam.Position)) * speed
					lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
				elseif speed ~= 0 then
					bv.Velocity = ((cam.LookVector * (lastctrl.f + lastctrl.b)) + ((cam * CFrame.new(lastctrl.l + lastctrl.r, (lastctrl.f + lastctrl.b) * 0.2, 0).Position) - cam.Position)) * speed
				else
					bv.Velocity = Vector3.new(0, 0.1, 0)
				end
				bg.CFrame = cam * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * speed / FlySpeed), 0, 0)
			until not volando
			ctrl = {f = 0, b = 0, l = 0, r = 0}
			lastctrl = {f = 0, b = 0, l = 0, r = 0}
			bg:Destroy(); bv:Destroy()
			if LP.Character then LP.Character.Humanoid.PlatformStand = false end
		end)
		kd = UIS.InputBegan:Connect(function(i, gp)
			if gp then return end
			local k = i.KeyCode.Name:lower()
			if k == "w" then ctrl.f = 1 elseif k == "s" then ctrl.b = -1 elseif k == "a" then ctrl.l = -1 elseif k == "d" then ctrl.r = 1 end
		end)
		ku = UIS.InputEnded:Connect(function(i)
			local k = i.KeyCode.Name:lower()
			if k == "w" then ctrl.f = 0 elseif k == "s" then ctrl.b = 0 elseif k == "a" then ctrl.l = 0 elseif k == "d" then ctrl.r = 0 end
		end)
	else
		volando = false
		pad.Visible = false
		if kd then kd:Disconnect() end
		if ku then ku:Disconnect() end
	end
end)
secPers.CanvasSize = UDim2.new(0, 0, 0, 340)

--======================== TARGET ========================
local targetImg = crear("ImageLabel", {
	Size = UDim2.new(0.27, 0, 0, 0),
	Position = UDim2.new(0, 0, 0, 24),
	BackgroundColor3 = SUPERFICIE,
	BorderSizePixel = 0,
	Image = "rbxassetid://10818605405",
}, secTarget)
redondear(targetImg, 10)
borde(targetImg, 1, TARJETA2)
crear("UIAspectRatioConstraint", {AspectRatio = 1}, targetImg)

local targetNombre = campo("@target...", UDim2.new(0.31, 0, 0, 24), secTarget, 0.4)
local targetInfo = texto("UserID:\nDisplay:\nJoined:", {
	Position = UDim2.new(0.31, 0, 0, 64),
	Size = UDim2.new(0.62, 0, 0, 54),
	TextSize = 11,
	TextColor3 = TEXTO2,
	TextYAlignment = Enum.TextYAlignment.Top,
}, secTarget)

local function actualizarTarget(p)
	if p then
		TargetedPlayer = p.Name
		targetNombre.Text = p.Name
		targetInfo.Text = "UserID: " .. p.UserId .. "\nDisplay: " .. p.DisplayName .. "\nJoined: " .. os.date("%d-%m-%Y", os.time() - p.AccountAge * 86400)
		pcall(function()
			targetImg.Image = Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
		end)
	else
		TargetedPlayer = nil
		targetNombre.Text = "@target..."
		targetInfo.Text = "UserID:\nDisplay:\nJoined:"
		targetImg.Image = "rbxassetid://10818605405"
	end
end

local btnElegir = crear("TextButton", {
	Size = UDim2.new(0.4, 0, 0, 34),
	Position = UDim2.new(0.31, 0, 0, 122),
	BackgroundColor3 = TARJETA,
	Text = "elegir target",
	TextColor3 = TEXTO,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	BorderSizePixel = 0,
}, secTarget)
redondear(btnElegir, 8)
borde(btnElegir, 1, TARJETA2)
btnElegir.Activated:Connect(function()
	local tool = Instance.new("Tool")
	tool.Name = "ClickTarget"
	tool.RequiresHandle = false
	tool.TextureId = "rbxassetid://2716591855"
	tool.Activated:Connect(function()
		if not mouse then return end
		local hit = mouse.Target
		if not hit or not hit.Parent then return end
		local persona
		if hit.Parent:IsA("Model") then persona = Players:GetPlayerFromCharacter(hit.Parent)
		elseif hit.Parent:IsA("Accessory") then persona = Players:GetPlayerFromCharacter(hit.Parent.Parent) end
		if persona then actualizarTarget(persona) end
	end)
	tool.Parent = LP.Backpack
end)
targetNombre.FocusLost:Connect(function() actualizarTarget(GetPlayer(targetNombre.Text)) end)

local pT = rejilla(secTarget, 460, 176)

local filaView = filaToggle("View", pT(1), secTarget, function(on)
	if not TargetedPlayer then filaView.aplicar(false); return end
	if on then
		task.spawn(function()
			repeat
				pcall(function() workspace.CurrentCamera.CameraSubject = Players[TargetedPlayer].Character.Humanoid end)
				task.wait(0.5)
			until not filaView.Activo
			if LP.Character then workspace.CurrentCamera.CameraSubject = LP.Character.Humanoid end
		end)
	end
end)

local filaFling = filaToggle("Fling", pT(2), secTarget, function(on)
	if not TargetedPlayer then filaFling.aplicar(false); return end
	if on then
		local r = GetRoot(LP)
		local vieja = r and r.Position
		task.spawn(function()
			repeat
				pcall(function() PredictionTP(Players[TargetedPlayer], "safe") end)
				task.wait()
			until not filaFling.Activo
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
			until not filaFling.Activo
			if vieja then TeleportTO(vieja.X, vieja.Y, vieja.Z, "pos", "safe") end
		end)
	end
end)

local filaFocus = filaToggle("Focus", pT(1), secTarget, function(on)
	if not TargetedPlayer then filaFocus.aplicar(false); return end
	if on then
		task.spawn(function()
			repeat
				pcall(function()
					TeleportTO(0, 0, 0, Players[TargetedPlayer])
					Push(Players[TargetedPlayer])
				end)
				task.wait(0.2)
			until not filaFocus.Activo
		end)
	end
end)

local pegado = nil
local function pegar(offset, animId)
	if not TargetedPlayer then return end
	if pegado then pcall(function() pegado:SetAttribute("Activo", false) end) end
	if animId then PlayAnim(animId, 0, 0) end
	local r = GetRoot(LP)
	if not r then return end
	local rv = Instance.new("BodyAngularVelocity")
	rv.MaxTorque = Vector3.new(50000, 50000, 50000)
	rv.Name = "Pegado"
	rv:SetAttribute("Activo", true)
	rv.Parent = r
	pegado = rv
	task.spawn(function()
		repeat
			pcall(function()
				local otro = GetRoot(Players[TargetedPlayer])
				if otro then
					GetRoot(LP).CFrame = otro.CFrame * offset
					GetRoot(LP).Velocity = Vector3.zero
				end
			end)
			task.wait()
		until not rv:GetAttribute("Activo")
		StopAnim()
		rv:Destroy()
	end)
end

local function soltar()
	if pegado then pcall(function() pegado:SetAttribute("Activo", false) end) end
end

filaAccion("Bang", pT(2), secTarget, function() pegar(CFrame.new(0, 0, 1.1), 5918726674) end)
filaAccion("Stand", pT(1), secTarget, function() pegar(CFrame.new(-3, 1, 0), 13823324057) end)
filaAccion("Headsit", pT(2), secTarget, function()
	pcall(function() LP.Character.Humanoid.Sit = true end)
	pegar(CFrame.new(0, 2, 0))
end)
filaAccion("Backpack", pT(1), secTarget, function()
	pcall(function() LP.Character.Humanoid.Sit = true end)
	pegar(CFrame.new(0, 0, 1.2) * CFrame.Angles(0, -3, 0))
end)
filaAccion("Doggy", pT(2), secTarget, function() pegar(CFrame.new(0, 0.23, 0), 13694096724) end)
filaAccion("Drag", pT(1), secTarget, function() pegar(CFrame.new(0, -2.5, 1) * CFrame.Angles(-2, -3, 0), 10714360343) end)
filaAccion("Soltar", pT(2), secTarget, soltar)

filaAccion("Push", pT(1), secTarget, function()
	if not TargetedPlayer then return end
	local r = GetRoot(LP)
	if not r then return end
	local pos = r.CFrame
	PredictionTP(Players[TargetedPlayer])
	task.wait(GetPing() + 0.05)
	Push(Players[TargetedPlayer])
	GetRoot(LP).CFrame = pos
end)

filaAccion("Whitelist", pT(2), secTarget, function()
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

filaAccion("Teleport", pT(1), secTarget, function()
	if TargetedPlayer then TeleportTO(0, 0, 0, Players[TargetedPlayer], "safe") end
end)

Players.PlayerRemoving:Connect(function(p)
	if p.Name == TargetedPlayer then actualizarTarget(nil); avisar("el target se fue") end
end)
secTarget.CanvasSize = UDim2.new(0, 0, 0, 470)

--======================== ANIMACIONES ========================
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

local yChip = 24
for i, datos in ipairs(animaciones) do
	local colIdx = (i - 1) % 3
	local filaIdx = math.floor((i - 1) / 3)
	local pos = UDim2.new(0.02 + colIdx * 0.32, 0, 0, 24 + filaIdx * 38)
	local ids = datos[2]
	chip(datos[1], pos, secAnim, function()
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
	yChip = 24 + math.floor((i - 1) / 3) * 38
end
secAnim.CanvasSize = UDim2.new(0, 0, 0, yChip + 60)

--======================== MISC ========================
local pM = rejilla(secMisc, 440, 24)

filaToggle("Anti fling", pM(1), secMisc, function(on)
	if on then
		_G.AntiFlingToggled = true
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/H20CalibreYT/SystemBroken/main/AntiFling"))()
		end)
	else
		_G.AntiFlingToggled = false
	end
end)

local filaSpy = filaToggle("Anti chat spy", pM(2), secMisc, function(on)
	if on then
		task.spawn(function()
			repeat
				task.wait()
				Players:Chat(string.char(math.random(32, 126)))
			until not filaSpy.Activo
		end)
	end
end)

filaToggle("Anti AFK", pM(1), secMisc, function(on)
	if on then
		secMisc.AfkConn = LP.Idled:Connect(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	elseif secMisc.AfkConn then
		secMisc.AfkConn:Disconnect()
	end
end)

filaToggle("Shaders", pM(2), secMisc, function(on)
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

filaAccion("Día", pM(1), secMisc, function() Lighting.ClockTime = 14; avisar("modo día") end)
filaAccion("Noche", pM(2), secMisc, function() Lighting.ClockTime = 19; avisar("modo noche") end)

filaAccion("Infinite Yield", pM(1), secMisc, function()
	pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))() end)
end)

filaAccion("CMD-X", pM(2), secMisc, function()
	pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source", true))() end)
end)

filaAccion("Explode", pM(1), secMisc, function()
	ToggleRagdoll(false)
	task.wait()
	LP.Character.Humanoid:ChangeState(0)
	local r = GetRoot(LP)
	if r then
		local bav = Instance.new("BodyAngularVelocity", r)
		bav.Name = "Spin"
		bav.MaxTorque = Vector3.new(0, math.huge, 0)
		bav.AngularVelocity = Vector3.new(0, 150, 0)
	end
	task.wait(3)
	LP.Character.Humanoid:ChangeState(15)
end)

filaAccion("Free emotes", pM(2), secMisc, function()
	if not FreeEmotesEnabled then
		FreeEmotesEnabled = true
		avisar("cargando emotes...")
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/H20CalibreYT/SystemBroken/main/AllEmotes"))()
		end)
	end
end)

filaAccion("Rejoin", pM(1), secMisc, function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end)

filaAccion("Server hop", pM(2), secMisc, function()
	if not httprequest then avisar("tu executor no soporta requests"); return end
	local ok, cuerpo = pcall(function()
		local r = httprequest({Url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100", game.PlaceId)})
		return HttpService:JSONDecode(r.Body)
	end)
	if ok and cuerpo and cuerpo.data then
		local lista = {}
		for _, v in pairs(cuerpo.data) do
			if tonumber(v.playing) and tonumber(v.maxPlayers) and v.playing < v.maxPlayers and v.id ~= game.JobId then
				table.insert(lista, v.id)
			end
		end
		if #lista > 0 then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, lista[math.random(1, #lista)], LP)
		else
			avisar("no hay servidores libres")
		end
	end
end)

local chatBox = campo("mensaje libre (sin límite)...", pM(1), secMisc, 0.96)
chatBox.FocusLost:Connect(function()
	if chatBox.Text ~= "" then
		game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(chatBox.Text, "All")
		chatBox.Text = ""
	end
end)
secMisc.CanvasSize = UDim2.new(0, 0, 0, 440)

--======================== INFO ========================
texto("Christian 67", {
	Position = UDim2.new(0, 0, 0, 24),
	Size = UDim2.new(1, 0, 0, 26),
	Font = Enum.Font.GothamBold,
	TextSize = 20,
}, secInfo)

texto("Hecho por Christian, para Ema.\nVersión " .. VERSION .. ".\n\nLógica base de SystemBroken, reescrita. Diseño, interruptores, buscador y acento de color propios.", {
	Position = UDim2.new(0, 0, 0, 56),
	Size = UDim2.new(1, 0, 0, 140),
	TextSize = 13,
	TextColor3 = TEXTO2,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
}, secInfo)
secInfo.CanvasSize = UDim2.new(0, 0, 0, 210)

--======================== BUSCADOR ========================
local function recolectar()
	local lista = {}
	for _, sec in pairs(secciones) do
		for _, obj in pairs(sec.frame:GetChildren()) do
			if obj:IsA("TextButton") and obj.Nombre then table.insert(lista, obj) end
		end
	end
	return lista
end

local todasLasFilas = recolectar()

buscar:GetPropertyChangedSignal("Text"):Connect(function()
	local q = buscar.Text:lower()
	if q == "" then
		for _, obj in pairs(todasLasFilas) do obj.Visible = true end
		irA(seccionActual)
	else
		for _, obj in pairs(todasLasFilas) do
			obj.Visible = obj.Nombre:lower():find(q, 1, true) ~= nil
		end
		for _, s in pairs(secciones) do s.frame.Visible = true end
	end
end)

--======================== BOTÓN FLOTANTE / ABRIR-CERRAR ========================
local botonFlotante = crear("TextButton", {
	Size = UDim2.new(0, 52, 0, 52),
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	BackgroundColor3 = ACENTO,
	Text = "×",
	TextColor3 = NOCHE,
	Font = Enum.Font.GothamBold,
	TextSize = 24,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	ZIndex = 20,
}, gui)
redondear(botonFlotante, 26)
acento(botonFlotante, "BackgroundColor3")

local abierto = true
local function mostrar(v)
	abierto = v
	panel.Visible = v
	botonFlotante.Text = v and "×" or "C"
	if not v then pad.Visible = false else pad.Visible = volando end
end

botonFlotante.Activated:Connect(function() mostrar(not abierto) end)
cerrar.Activated:Connect(function() mostrar(false) end)

local minimizado = false
mini.Activated:Connect(function()
	minimizado = not minimizado
	mini.Text = minimizado and "+" or "–"
	animar(panel, 0.25, {Size = minimizado and UDim2.new(0.95, 0, 0, ALTO_HEADER) or UDim2.new(0.95, 0, 0.8, 0)})
	barraTabs.Visible = not minimizado
	for _, s in pairs(secciones) do s.frame.Visible = false end
	if not minimizado then irA(seccionActual) end
end)

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.B then mostrar(not abierto) end
end)

--======================== ARRASTRE CON LÍMITES ========================
local arrastrando = false
local inicioTouch, posInicial

local function clampPos(x, y)
	local vp = workspace.CurrentCamera.ViewportSize
	local maxX = math.max(vp.X / 2 - 70, 40)
	local maxY = math.max(vp.Y / 2 - 60, 40)
	return math.clamp(x, -maxX, maxX), math.clamp(y, -maxY, maxY)
end

header.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		arrastrando = true
		inicioTouch = i.Position
		posInicial = panel.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
				arrastrando = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(i)
	if not arrastrando then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
		local d = i.Position - inicioTouch
		local nx = posInicial.X.Offset + d.X
		local ny = posInicial.Y.Offset + d.Y
		nx, ny = clampPos(nx, ny)
		panel.Position = UDim2.new(0.5, nx, 0.5, ny)
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		arrastrando = false
	end
end)

--======================== RESPAWN ========================
LP.CharacterAdded:Connect(function(char)
	task.wait(GetPing() + 0.1)
	char:WaitForChild("Humanoid")
	if SavedCheckpoint then
		TeleportTO(SavedCheckpoint.X, SavedCheckpoint.Y, SavedCheckpoint.Z, "pos", "safe")
	end
	for _, f in pairs({filaPotionDi, filaPotionFling, filaMines}) do
		if f.Activo then f.aplicar(false) end
	end
	if volando then
		volando = false
		pad.Visible = false
		filaFly.aplicar(false)
	end
	char.Humanoid.Died:Connect(function()
		pcall(function()
			char.Pushed.Disabled = false
			char.RagdollMe.Disabled = false
		end)
	end)
end)

-- arranque
irA("Inicio")
avisar("panel cargado · botón C o tecla B", 6)
