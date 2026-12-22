--[[
	Blox Fruits · Hub Venice (farm + boss + raid)
	Host: súbelo como bf.lua en un repo PÚBLICO y usa la URL raw.

	Cargador:
		loadstring(game:HttpGet("https://raw.githubusercontent.com/TU_USER/TU_REPO/main/bf.lua"))()

	Para raids: guarda esa línea en la carpeta auto-exec del executor.
]]

if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(1)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")

local VERSION = "1.3"
local SAVE_FILE = "VeniceBF_config.txt"
local MAIN_PLACES = { [2753915549] = true, [4442272183] = true, [7449423635] = true }

local Config = {
	AutoFarm = false,
	AutoQuest = false,
	KillAura = false,
	BringMobs = false,
	AutoHaki = false,
	AutoObs = false,
	AutoCollect = false,
	AutoBoss = false,
	AutoTravel = true,
	AutoRaid = false,
	AutoBuyChip = true,
	Range = 160,
	Delay = 0.12,
	BossRespawn = 5,
}

local State = { Chip = "Flame", Boss = nil }
local SelectedBoss = nil

local Chips = {
	"Flame", "Ice", "Sand", "Dark", "Light", "Rubber", "Barrier", "Magma",
	"Quake", "Buddha", "Rumble", "Door", "Dough", "Blizzard", "Gravity",
	"Phoenix", "Spider", "Sound", "Creation", "Venom", "Control", "Spirit",
}

local Quests = {
	{ "Bandits", 5 }, { "Monkeys", 15 }, { "Gorillas", 25 }, { "Pirates", 35 },
	{ "Brutes", 45 }, { "Desert Bandits", 60 }, { "Snow Bandits", 90 },
	{ "Marines", 120 }, { "Frost Bandits", 150 }, { "Sky Bandits", 175 },
}

local Bosses = {
	{ "The Gorilla King", "Jungle" }, { "Bobby", "Jungle" }, { "Saber Expert", "Jungle" },
	{ "The Saw", "Snow Mountain" }, { "Mob Leader", "Kingdom of Rose" },
	{ "The Strongest", "Kingdom of Rose" }, { "Vice Admiral", "Marine Fortress" },
	{ "Wysper", "Skypiea" }, { "Thunder God", "Skypiea" }, { "Cyborg", "Fountain City" },
	{ "Cursed Captain", "Cursed Ship" }, { "Order", "Cursed Ship" },
	{ "Greybeard", "Haunted Castle" }, { "Soul Reaper", "Haunted Castle" },
	{ "Cake Queen", "Cake Land" }, { "Dough King", "Cake Land" },
	{ "Diamond", "Second Sea" }, { "Don Swan", "Second Sea" },
	{ "Stone", "Third Sea" }, { "Captain Elephant", "Third Sea" },
	{ "Longma", "Third Sea" }, { "Beautiful Pirate", "Third Sea" },
}

------------------------------------------------------------
-- Guardado / carga de config
------------------------------------------------------------
local function saveConfig()
	if not writefile then return end
	local lines = {}
	for k, v in pairs(Config) do
		if type(v) == "boolean" or type(v) == "number" then
			table.insert(lines, k .. "=" .. tostring(v))
		end
	end
	table.insert(lines, "Chip=" .. tostring(State.Chip))
	if State.Boss then table.insert(lines, "Boss=" .. State.Boss) end
	pcall(writefile, SAVE_FILE, table.concat(lines, "\n"))
end

local function loadConfig()
	if not (isfile and readfile and isfile(SAVE_FILE)) then return end
	local ok, raw = pcall(readfile, SAVE_FILE)
	if not ok or not raw then return end
	for line in raw:gmatch("[^\r\n]+") do
		local k, v = line:match("^([%w_]+)=(.*)$")
		if k then
			if k == "Chip" then
				State.Chip = v
			elseif k == "Boss" then
				State.Boss = v
			elseif Config[k] ~= nil then
				if type(Config[k]) == "boolean" then
					Config[k] = (v == "true")
				elseif type(Config[k]) == "number" then
					Config[k] = tonumber(v) or Config[k]
				end
			end
		end
	end
end

loadConfig()
SelectedBoss = State.Boss

-- Overrides opcionales desde el cargador: getgenv().BF_AutoRaid = true
local g = getgenv and getgenv() or _G
for k in pairs(Config) do
	if g["BF_" .. k] ~= nil then Config[k] = g["BF_" .. k] end
end

if getgenv and getgenv().VeniceBF_Gui then
	pcall(function() getgenv().VeniceBF_Gui:Destroy() end)
end

------------------------------------------------------------
-- Helpers
------------------------------------------------------------
local function getChar() return LP.Character end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
	local c = getChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function isAlive()
	local h = getHum()
	return h and h.Health > 0
end
local function inRaidPlace()
	return not MAIN_PLACES[game.PlaceId]
end

local function getMobs()
	local list = {}
	local folder = workspace:FindFirstChild("Enemies")
	local root = getRoot()
	if not (folder and root) then return list end
	for _, mob in ipairs(folder:GetChildren()) do
		local hum = mob:FindFirstChildOfClass("Humanoid")
		local hrp = mob:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0
			and (hrp.Position - root.Position).Magnitude <= Config.Range then
			table.insert(list, mob)
		end
	end
	return list
end

local function nearestMob()
	local best, bestDist = nil, math.huge
	local root = getRoot()
	if not root then return nil end
	for _, mob in ipairs(getMobs()) do
		local hrp = mob:FindFirstChild("HumanoidRootPart")
		if hrp then
			local d = (hrp.Position - root.Position).Magnitude
			if d < bestDist then best, bestDist = mob, d end
		end
	end
	return best
end

local function nearestRaidTarget()
	local best, bestDist = nil, math.huge
	local root = getRoot()
	if not root then return nil end
	local function check(m)
		if m == getChar() or Players:GetPlayerFromCharacter(m) then return end
		local hum = m:FindFirstChildOfClass("Humanoid")
		local hrp = m:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then
			local d = (hrp.Position - root.Position).Magnitude
			if d < bestDist then best, bestDist = m, d end
		end
	end
	for _, c in ipairs(workspace:GetChildren()) do
		if c:IsA("Model") then check(c) end
	end
	local folder = workspace:FindFirstChild("Enemies")
	if folder then
		for _, c in ipairs(folder:GetChildren()) do
			if c:IsA("Model") then check(c) end
		end
	end
	return best
end

local function findBoss(name)
	if not name then return nil end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name == name and d:IsA("Model") then
			local hum = d:FindFirstChildOfClass("Humanoid")
			local hrp = d:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then return d end
		end
	end
	return nil
end

local function attack()
	local c = getChar()
	if not c then return end
	local tool = c:FindFirstChildOfClass("Tool")
	if tool then pcall(function() tool:Activate() end) end
end

local function tpTo(cf)
	local root = getRoot()
	if root then root.CFrame = cf end
end

local function bestQuest()
	local lvl
	pcall(function() lvl = LP.Data.Level.Value end)
	if not lvl then return nil end
	local pick
	for _, q in ipairs(Quests) do
		if lvl >= q[2] then pick = q end
	end
	return pick
end

local function islandOf(bossName)
	for _, b in ipairs(Bosses) do
		if b[1] == bossName then return b[2] end
	end
end

------------------------------------------------------------
-- Raid
------------------------------------------------------------
local function hasChip()
	local inv
	pcall(function() inv = CommF:InvokeServer("getInventory") end)
	if type(inv) ~= "table" then return false end
	for name, data in pairs(inv) do
		if type(name) == "string" and name:find("Microchip") then
			if type(data) == "table" and (tonumber(data.Count) or 0) > 0 then
				return true
			end
		end
	end
	return false
end

local function beli()
	local v
	pcall(function() v = LP.Data.Beli.Value end)
	return tonumber(v) or 0
end

local function startRaid()
	if not hasChip() then
		if not Config.AutoBuyChip then return end
		if beli() < 100000 then return end
		pcall(function() CommF:InvokeServer("RaidsNpc", "Buy", State.Chip) end)
		task.wait(1)
	end
	if hasChip() then
		pcall(function() CommF:InvokeServer("RaidsNpc", "Select", State.Chip) end)
	end
end

------------------------------------------------------------
-- Bucle principal
------------------------------------------------------------
local lastQuest = ""
local bossTarget = nil
local lastSearch = 0
local lastTravel = 0

task.spawn(function()
	while task.wait(Config.Delay) do
		if not isAlive() then continue end

		if Config.AutoHaki then
			pcall(function() CommF:InvokeServer("BuyHaki", "Busoshoku") end)
			Config.AutoHaki = false
		end
		if Config.AutoObs then
			pcall(function() CommF:InvokeServer("BuyHaki", "Kenbunshoku") end)
			Config.AutoObs = false
		end

		if Config.AutoQuest then
			local q = bestQuest()
			if q and q[1] ~= lastQuest then
				lastQuest = q[1]
				pcall(function() CommF:InvokeServer("StartQuest", q[1], q[2]) end)
			end
		end

		local busyWithBoss = false

		if Config.AutoBoss and SelectedBoss then
			busyWithBoss = true
			if bossTarget and bossTarget.Parent then
				local bhum = bossTarget:FindFirstChildOfClass("Humanoid")
				local bhrp = bossTarget:FindFirstChild("HumanoidRootPart")
				if bhum and bhrp and bhum.Health > 0 then
					tpTo(bhrp.CFrame * CFrame.new(0, 3, 4))
					attack()
				else
					bossTarget = nil
					task.wait(Config.BossRespawn)
				end
			else
				bossTarget = nil
				if tick() - lastSearch > 0.6 then
					lastSearch = tick()
					bossTarget = findBoss(SelectedBoss)
					if not bossTarget and Config.AutoTravel and tick() - lastTravel > 12 then
						lastTravel = tick()
						local island = islandOf(SelectedBoss)
						if island then
							pcall(function() CommF:InvokeServer("FastTravel", island) end)
						end
					end
				end
			end
		end

		local busyWithRaid = Config.AutoRaid and inRaidPlace()

		if not busyWithBoss and not busyWithRaid then
			local mobs = getMobs()
			if Config.BringMobs then
				local root = getRoot()
				if root then
					for _, mob in ipairs(mobs) do
						local hrp = mob:FindFirstChild("HumanoidRootPart")
						if hrp then hrp.CFrame = root.CFrame * CFrame.new(0, 0, -4) end
					end
				end
			end
			if Config.KillAura and #mobs > 0 then attack() end
			if Config.AutoFarm then
				local mob = nearestMob()
				if mob then
					local hrp = mob:FindFirstChild("HumanoidRootPart")
					if hrp then tpTo(hrp.CFrame * CFrame.new(0, 3, 4)) end
					attack()
				end
			end
		end

		if Config.AutoCollect then
			local root = getRoot()
			if root then
				for _, obj in ipairs(workspace:GetChildren()) do
					if obj:IsA("Tool") then
						local handle = obj:FindFirstChild("Handle")
						if handle and (handle.Position - root.Position).Magnitude < 400 then
							tpTo(handle.CFrame * CFrame.new(0, 2, 0))
							attack()
							break
						end
					end
				end
			end
		end
	end
end)

------------------------------------------------------------
-- Bucle de raid
------------------------------------------------------------
local raidIdle = 0
local lastRaidStart = 0
local statusLabel

task.spawn(function()
	while task.wait(0.2) do
		if not Config.AutoRaid or not isAlive() then continue end

		if inRaidPlace() then
			local target = nearestRaidTarget()
			if target then
				raidIdle = 0
				local hrp = target:FindFirstChild("HumanoidRootPart")
				if hrp then tpTo(hrp.CFrame * CFrame.new(0, 3, 4)) end
				attack()
			else
				raidIdle = raidIdle + 0.2
				if raidIdle > 8 and raidIdle < 24 then attack() end
				if raidIdle >= 24 then
					raidIdle = 0
					pcall(function() CommF:InvokeServer("RaidsNpc", "Leave") end)
					task.wait(4)
				end
			end
			if statusLabel then statusLabel.Text = "En raid · limpiando" end
		else
			if statusLabel then statusLabel.Text = "Fuera de raid · iniciando" end
			if tick() - lastRaidStart > 10 then
				lastRaidStart = tick()
				startRaid()
			end
		end
	end
end)

------------------------------------------------------------
-- Drops y anti-AFK
------------------------------------------------------------
workspace.ChildAdded:Connect(function(obj)
	if obj:IsA("Tool") and (Config.AutoBoss or Config.AutoRaid) then
		print("[Venice] Objeto en el suelo: " .. obj.Name)
	end
end)

LP.Idled:Connect(function()
	VirtualUser:CaptureController()
	VirtualUser:ClickButton2(Vector2.new())
end)

------------------------------------------------------------
-- GUI
------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "BF_Farm"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")
if getgenv then getgenv().VeniceBF_Gui = gui end

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(240, 580)
main.Position = UDim2.new(0, 20, 0, 60)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = "BF FARM · Venice v" .. VERSION
title.Parent = main

local holder = Instance.new("Frame")
holder.Size = UDim2.new(1, -20, 1, -45)
holder.Position = UDim2.fromOffset(10, 40)
holder.BackgroundTransparency = 1
holder.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 6)
list.Parent = holder

local function addToggle(text, key)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.BackgroundColor3 = Config[key] and Color3.fromRGB(60, 150, 90) or Color3.fromRGB(45, 45, 55)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(230, 230, 230)
	btn.Text = text .. (Config[key] and ": ON" or ": OFF")
	btn.Parent = holder

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = btn

	btn.MouseButton1Click:Connect(function()
		Config[key] = not Config[key]
		btn.Text = text .. (Config[key] and ": ON" or ": OFF")
		btn.BackgroundColor3 = Config[key]
			and Color3.fromRGB(60, 150, 90)
			or Color3.fromRGB(45, 45, 55)
		saveConfig()
	end)
end

addToggle("Auto Farm", "AutoFarm")
addToggle("Auto Quest", "AutoQuest")
addToggle("Kill Aura", "KillAura")
addToggle("Traer Mobs", "BringMobs")
addToggle("Auto Haki", "AutoHaki")
addToggle("Auto Observation", "AutoObs")
addToggle("Auto Recoger Frutas", "AutoCollect")
addToggle("Auto Boss", "AutoBoss")
addToggle("Fast Travel Boss", "AutoTravel")

local bossLabel = Instance.new("TextLabel")
bossLabel.Size = UDim2.new(1, 0, 0, 22)
bossLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
bossLabel.BorderSizePixel = 0
bossLabel.Font = Enum.Font.GothamBold
bossLabel.TextSize = 11
bossLabel.TextColor3 = Color3.fromRGB(255, 210, 120)
bossLabel.Text = "Boss: " .. (SelectedBoss or "ninguno")
bossLabel.Parent = holder

local blc = Instance.new("UICorner")
blc.CornerRadius = UDim.new(0, 6)
blc.Parent = bossLabel

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, 0, 0, 130)
scroll.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.new(0, 0, 0, #Bosses * 28)
scroll.Parent = holder

local slc = Instance.new("UICorner")
slc.CornerRadius = UDim.new(0, 6)
slc.Parent = scroll

local slist = Instance.new("UIListLayout")
slist.Padding = UDim.new(0, 2)
slist.Parent = scroll

local bossButtons = {}

for _, b in ipairs(Bosses) do
	local name, island = b[1], b[2]
	local bb = Instance.new("TextButton")
	bb.Size = UDim2.new(1, -6, 0, 26)
	bb.BackgroundColor3 = (name == SelectedBoss)
		and Color3.fromRGB(120, 90, 40)
		or Color3.fromRGB(40, 40, 48)
	bb.BorderSizePixel = 0
	bb.Font = Enum.Font.Gotham
	bb.TextSize = 11
	bb.TextColor3 = Color3.fromRGB(220, 220, 220)
	bb.Text = name .. "  ·  " .. island
	bb.TextXAlignment = Enum.TextXAlignment.Left
	bb.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.Parent = bb

	bb.MouseButton1Click:Connect(function()
		for _, other in pairs(bossButtons) do
			other.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
		end
		bb.BackgroundColor3 = Color3.fromRGB(120, 90, 40)
		SelectedBoss = name
		State.Boss = name
		bossTarget = nil
		bossLabel.Text = "Boss: " .. name
		saveConfig()
	end)

	bossButtons[name] = bb
end

local chipBtn = Instance.new("TextButton")
chipBtn.Size = UDim2.new(1, 0, 0, 28)
chipBtn.BackgroundColor3 = Color3.fromRGB(70, 55, 110)
chipBtn.BorderSizePixel = 0
chipBtn.Font = Enum.Font.GothamBold
chipBtn.TextSize = 11
chipBtn.TextColor3 = Color3.fromRGB(235, 225, 255)
chipBtn.Text = "Chip: " .. State.Chip .. "  (toca para cambiar)"
chipBtn.Parent = holder

local clc = Instance.new("UICorner")
clc.CornerRadius = UDim.new(0, 6)
clc.Parent = chipBtn

chipBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, c in ipairs(Chips) do
		if c == State.Chip then idx = i break end
	end
	idx = idx % #Chips + 1
	State.Chip = Chips[idx]
	chipBtn.Text = "Chip: " .. State.Chip .. "  (toca para cambiar)"
	saveConfig()
end)

addToggle("Auto Raid", "AutoRaid")
addToggle("Comprar Chip (100k)", "AutoBuyChip")

local raidStatus = Instance.new("TextLabel")
raidStatus.Size = UDim2.new(1, 0, 0, 20)
raidStatus.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
raidStatus.BorderSizePixel = 0
raidStatus.Font = Enum.Font.Gotham
raidStatus.TextSize = 10
raidStatus.TextColor3 = Color3.fromRGB(170, 170, 180)
raidStatus.Text = "Raid: inactivo"
raidStatus.Parent = holder
statusLabel = raidStatus

local rsc = Instance.new("UICorner")
rsc.CornerRadius = UDim.new(0, 6)
rsc.Parent = raidStatus

print("[Venice] BF Hub v" .. VERSION .. " cargado.")