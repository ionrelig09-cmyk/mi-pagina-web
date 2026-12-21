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
local tabsFrame

boton("Speed 50", 125, function()
    local char = LP.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 50
    end
end)

boton("Reset Speed", 165, function()
    local char = LP.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 16
    end
end)

boton("Fullbright", 205, function()
    game:GetService("Lighting").Brightness = 5
    game:GetService("Lighting").ClockTime = 12
end)
