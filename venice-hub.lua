--[[
	Blox Fruits · venicehub / chrixsLx
	Cargador:
		loadstring(game:HttpGet("https://raw.githubusercontent.com/ionrelig09-cmyk/mi-pagina-web/refs/heads/main/venice-hub.lua"))()
]]

if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(1)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local LP = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")

local VERSION = "2.2"
local SAVE_FILE = "VeniceBF_config.txt"
local MAIN_PLACES = { [2753915549] = true, [4442272183] = true, [7449423635] = true }
local TP_EPSILON = 8

local Config = {
	AutoFarm = false, AutoQuest = false, AutoProgress = false, KillAura = false,
	BringMobs = false, AutoHaki = false, AutoObs = false, AutoCollect = false,
	AutoBoss = false, AutoTravel = true, AutoRaid = false, AutoBuyChip = true,
	Float = true, FloatSpeed = 140, HoverHeight = 6,
	Range = 160, Delay = 0.12, BossRespawn = 5,
}

local State = { Chip = "Flame", Boss = nil, InRaid = false }
local SelectedBoss = nil

local Chips = {
	"Flame", "Ice", "Sand", "Dark", "Light", "Rubber", "Barrier", "Magma",
	"Quake", "Buddha", "Rumble", "Door", "Dough", "Blizzard", "Gravity",
	"Phoenix", "Spider", "Sound", "Creation", "Venom", "Control", "Spirit",
}

-- { nombre, nivel, isla }. La isla se usa para FastTravel y para el vuelo.
-- Verifica los nombres marcados con * en el mapa antes de fiarte.
local Quests = {
	[2753915549] = {
		{ "Bandits", 5, "Jungle" }, { "Monkeys", 15, "Jungle" }, { "Gorillas", 25, "Jungle" },
		{ "Pirates", 35, "Pirate Village" }, { "Brutes", 45, "Pirate Village" },
		{ "Desert Bandits", 60, "Desert" }, { "Snow Bandits", 90, "Snow Island" },
		{ "Marines", 120, "Marine Fortress" }, { "Frost Bandits", 150, "Frost Island" },
		{ "Sky Bandits", 175, "Sky Island" },
	},
	[4442272183] = {
		{ "Pirate", 700, "Kingdom of Rose" }, { "Raider", 725, "Kingdom of Rose" },
		{ "Mercenary", 750, "Kingdom of Rose" }, { "Marine Captain", 800, "Kingdom of Rose" },
		{ "Swan Pirate", 1000, "Kingdom of Rose" }, { "Captain", 1050, "Cursed Ship" },
		{ "Reborn Skeleton", 1250, "Haunted Castle" }, { "Living Zombie", 1275, "Haunted Castle" },
		{ "Demonic Soul", 1300, "Haunted Castle" }, { "Posessed Mummy", 1325, "Haunted Castle" },
	},
	[7449423635] = {
		{ "Pirate Millionaire", 1500, "Port Town" }, { "Pistol Billionaire", 1525, "Port Town" },
		{ "Dragon Crew Warrior", 1575, "Hydra Island" }, { "Dragon Crew Archer", 1600, "Hydra Island" },
		{ "Female Islander", 1625, "Hydra Island" }, { "Giant Islander", 1650, "Hydra Island" },
		{ "Marine Commodore", 1700, "Castle on the Sea" }, { "Marine Rear Admiral", 1750, "Castle on the Sea" },
		{ "Marine Captain", 1800, "Castle on the Sea" }, { "Forest Pirate", 1850, "Great Tree" },
		{ "Mythological Pirate", 1900, "Great Tree" }, { "Jungle Pirate", 1975, "Tiki Outpost" },
		{ "Musketeer Pirate", 2025, "Haunted Castle" }, { "Reborn Skeleton", 2075, "Haunted Castle" },
		{ "Living Zombie", 2100, "Haunted Castle" }, { "Demonic Soul", 2125, "Haunted Castle" },
		{ "Posessed Mummy", 2150, "Haunted Castle" }, { "Peanut Scout", 2200, "Sea of Treats" },
		{ "Peanut President", 2225, "Sea of Treats" }, { "Ice Cream Chef", 2250, "Sea of Treats" },
		{ "Ice Cream Warrior", 2275, "Sea of Treats" }, { "Cake Guard", 2300, "Sea of Treats" },
		{ "Cookie Crafter", 2325, "Sea of Treats" },
	},
}

local Bosses = {
	{ "The Gorilla King", "Jungle" }, { "Bobby", "Jungle" }, { "Saber Expert", "Jungle" },
	{ "The Saw", "Snow Mountain" }, { "Mob Leader", "Kingdom of Rose" },
	{ "The Strongest", "Kingdom of Rose" }, { "Vice Admiral", "Marine Fortress" },
	{ "Wysper", "Skypiea" }, { "Thunder God", "Skypiea" }, { "Cyborg", "Fountain City" },
	{ "Cursed Captain", "Cursed Ship" }, { "Order", "Cursed Ship" },
	{ "Greybeard", "Haunted Castle" }, { "Soul Reaper", "Haunted Castle" },
	{ "Cake Queen", "Cake Land" }, { "Dough King", "Cake Land" },
	{ "Diamond", "Kingdom of Rose" }, { "Don Swan", "Kingdom of Rose" },
	{ "Stone", "Port Town" }, { "Captain Elephant", "Hydra Island" },
	{ "Longma", "Haunted Castle" }, { "Beautiful Pirate", "Haunted Castle" },
}

------------------------------------------------------------
-- Config en disco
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
	table.insert(lines, "InRaid=" .. tostring(State.InRaid))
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
			if k == "Chip" then State.Chip = v
			elseif k == "Boss" then State.Boss = v
			elseif k == "InRaid" then State.InRaid = (v == "true")
			elseif Config[k] ~= nil then
				if type(Config[k]) == "boolean" then Config[k] = (v == "true")
				elseif type(Config[k]) == "number" then Config[k] = tonumber(v) or Config[k] end
			end
		end
	end
end

loadConfig()
SelectedBoss = State.Boss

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
	if MAIN_PLACES[game.PlaceId] then return false end
	return State.InRaid or workspace:FindFirstChild("RaidEnemies") ~= nil
end

------------------------------------------------------------
-- Vuelo
------------------------------------------------------------
local moveGoal, moveHeight = nil, 6

local function stopMoving() moveGoal = nil end

local function tpTo(cf)
	local root = getRoot()
	if root and (root.Position - cf.Position).Magnitude > TP_EPSILON then
		root.CFrame = cf
	end
end

local function goTo(pos, height)
	if Config.Float then
		moveGoal = pos
		moveHeight = height or Config.HoverHeight
	else
		moveGoal = nil
		tpTo(CFrame.new(pos + Vector3.new(0, height or 3, 0)))
	end
end

RunService.RenderStepped:Connect(function(dt)
	if not moveGoal or not Config.Float then return end
	local root = getRoot()
	if not root then return end
	local goal = moveGoal + Vector3.new(0, moveHeight, 0)
	local rot = root.CFrame - root.Position
	local delta = goal - root.Position
	local dist = delta.Magnitude
	if dist < 1 then
		root.CFrame = CFrame.new(goal) * rot
		return
	end
	local step = math.min(Config.FloatSpeed * dt, dist)
	root.CFrame = CFrame.new(root.Position + delta.Unit * step) * rot
end)

------------------------------------------------------------
-- Selección de objetivos
------------------------------------------------------------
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

local function nearestNamedMob(name)
	local folder = workspace:FindFirstChild("Enemies")
	local root = getRoot()
	if not (folder and root) then return nil end
	local best, bestDist = nil, Config.Range
	for _, m in ipairs(folder:GetChildren()) do
		if m.Name == name then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local hrp = m:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then
				local d = (hrp.Position - root.Position).Magnitude
				if d < bestDist then best, bestDist = m, d end
			end
		end
	end
	return best
end

-- NPC de quest: mismo nombre que el mob, pero fuera de workspace.Enemies.
local function findQuestGiver(name)
	local enemies = workspace:FindFirstChild("Enemies")
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name == name and d:IsA("Model") and d:FindFirstChild("HumanoidRootPart") then
			if not (enemies and d:IsDescendantOf(enemies)) then return d end
		end
	end
	return nil
end

local function nearestRaidTarget()
	local best, bestDist = nil, math.huge
	local root = getRoot()
	if not root then return nil end
	local folders = { workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("RaidEnemies") }
	for _, folder in ipairs(folders) do
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if m:IsA("Model") then
					local hum = m:FindFirstChildOfClass("Humanoid")
					local hrp = m:FindFirstChild("HumanoidRootPart")
					if hum and hrp and hum.Health > 0 then
						local d = (hrp.Position - root.Position).Magnitude
						if d < bestDist then best, bestDist = m, d end
					end
				end
			end
		end
	end
	return best
end

local function findBoss(name)
	if not name then return nil end
	local d = workspace:FindFirstChild(name, true)
	if not d or not d:IsA("Model") then return nil end
	local hum = d:FindFirstChildOfClass("Humanoid")
	local hrp = d:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then return d end
	return nil
end

local WEAPON_HINTS = {
	"Sword", "Blade", "Saber", "Cutlass", "Katana", "Axe", "Spear",
	"Trident", "Scythe", "Claw", "Fist", "Gun", "Cannon",
}

local function pickWeapon(c)
	local fallback
	for _, t in ipairs(c:GetChildren()) do
		if t:IsA("Tool") then
			fallback = fallback or t
			for _, hint in ipairs(WEAPON_HINTS) do
				if t.Name:find(hint) then return t end
			end
		end
	end
	return fallback
end

local function attack()
	local c = getChar()
	if not c then return end
	local tool = pickWeapon(c)
	if tool then pcall(function() tool:Activate() end) end
end

-- Trae los mobs a un anillo justo debajo del punto de flotación.
local function bringMobsToMe(mobs)
	local root = getRoot()
	if not root or #mobs == 0 then return end
	local base = root.Position - Vector3.new(0, math.max(Config.HoverHeight - 2, 1), 0)
	for i, mob in ipairs(mobs) do
		local hrp = mob:FindFirstChild("HumanoidRootPart")
		if hrp then
			local ang = (i / #mobs) * math.pi * 2
			local off = Vector3.new(math.cos(ang) * 4, 0, math.sin(ang) * 4)
			hrp.CFrame = CFrame.new(base + off)
		end
	end
end

local function bestQuest()
	local lvl
	pcall(function() lvl = LP.Data.Level.Value end)
	if not lvl then return nil end
	local list = Quests[game.PlaceId]
	if not list then return nil end
	local pick = list[1]
	for i = 2, #list do
		if lvl >= list[i][2] then pick = list[i] end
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
local chipCache = { t = 0, v = false }

local function hasChip(force)
	if not force and tick() - chipCache.t < 3 then return chipCache.v end
	local inv
	pcall(function() inv = CommF:InvokeServer("getInventory") end)
	local found = false
	if type(inv) == "table" then
		for name, data in pairs(inv) do
			if type(name) == "string" and name:find("Microchip") then
				if type(data) == "table" and (tonumber(data.Count) or 0) > 0 then
					found = true
					break
				end
			end
		end
	end
	chipCache.t, chipCache.v = tick(), found
	return found
end

local function beli()
	local v
	pcall(function() v = LP.Data.Beli.Value end)
	return tonumber(v) or 0
end

local function startRaid()
	if not hasChip() then
		if not Config.AutoBuyChip then return false end
		if beli() < 100000 then return false end
		local ok = pcall(function() CommF:InvokeServer("RaidsNpc", "Buy", State.Chip) end)
		if not ok then
			pcall(function() CommF:InvokeServer("BuyItem", State.Chip .. " Microchip") end)
		end
		chipCache.t = 0
		task.wait(1)
	end
	if not hasChip(true) then return false end
	local ok = pcall(function() CommF:InvokeServer("RaidsNpc", "Select", State.Chip) end)
	if ok then
		State.InRaid = true
		saveConfig()
	end
	return ok
end

------------------------------------------------------------
-- Progresión automática por nivel
------------------------------------------------------------
local prog = {
	phase = "travel", quest = nil, giver = nil,
	lastTravel = 0, giverSearch = 0, retake = 0, noMobs = 0,
}

local function resetProgress()
	prog.phase = "travel"
	prog.giver = nil
	prog.noMobs = 0
	stopMoving()
end

local function runProgress()
	local q = bestQuest()
	if not q then
		if progLabel then progLabel.Text = "Sin quests para este mar" end
		stopMoving()
		return
	end

	if not prog.quest or prog.quest[1] ~= q[1] or prog.quest[2] ~= q[2] then
		prog.quest = q
		resetProgress()
		if progLabel then progLabel.Text = q[3] .. " · " .. q[1] .. " (" .. q[2] .. ")" end
	end

	local root = getRoot()
	if not root then return end

	if prog.phase == "travel" then
		if tick() - prog.lastTravel > 8 then
			prog.lastTravel = tick()
			pcall(function() CommF:InvokeServer("FastTravel", q[3]) end)
		end
		if tick() - prog.giverSearch > 1 then
			prog.giverSearch = tick()
			prog.giver = findQuestGiver(q[1])
		end
		if prog.giver then
			local hrp = prog.giver:FindFirstChild("HumanoidRootPart")
			if hrp then
				goTo(hrp.Position, 3)
				if (root.Position - hrp.Position).Magnitude < 14 then
					prog.phase = "quest"
					stopMoving()
				end
				return
			end
		end
		-- Sin NPC a la vista: si ya hay mobs, se farmea directamente.
		if nearestNamedMob(q[1]) then
			prog.phase = "farm"
			prog.retake = tick()
			stopMoving()
		end
		return
	end

	if prog.phase == "quest" then
		pcall(function() CommF:InvokeServer("StartQuest", q[1], q[2]) end)
		prog.retake = tick()
		prog.phase = "farm"
		return
	end

	if tick() - prog.retake > 45 then
		prog.retake = tick()
		pcall(function() CommF:InvokeServer("StartQuest", q[1], q[2]) end)
	end

	local mob = nearestNamedMob(q[1])
	if mob then
		prog.noMobs = 0
		local hrp = mob:FindFirstChild("HumanoidRootPart")
		if hrp then goTo(hrp.Position, Config.HoverHeight) end
		attack()
	else
		prog.noMobs = prog.noMobs + Config.Delay
		if prog.noMobs > 6 then resetProgress() end
		stopMoving()
	end
end

------------------------------------------------------------
-- Bucle principal
------------------------------------------------------------
local lastQuest = ""
local bossTarget = nil
local lastSearch = 0
local lastTravel = 0
local bossFails = 0
local hakiCd = 0
local obsCd = 0
local statusLabel
local bossState
local progLabel

task.spawn(function()
	while task.wait(Config.Delay) do
		if not isAlive() then continue end

		if Config.AutoHaki and tick() - hakiCd > 3 then
			hakiCd = tick()
			pcall(function() CommF:InvokeServer("BuyHaki", "Busoshoku") end)
		end
		if Config.AutoObs and tick() - obsCd > 3 then
			obsCd = tick()
			pcall(function() CommF:InvokeServer("BuyHaki", "Kenbunshoku") end)
		end

		if Config.AutoQuest and not Config.AutoProgress then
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
					goTo(bhrp.Position, 5)
					attack()
					bossFails = 0
					if bossState then bossState.Text = "Boss: " .. SelectedBoss .. " · en combate" end
				else
					bossTarget = nil
					stopMoving()
					task.wait(Config.BossRespawn)
				end
			else
				bossTarget = nil
				if tick() - lastSearch > 0.6 then
					lastSearch = tick()
					bossTarget = findBoss(SelectedBoss)
					if bossTarget then
						bossFails = 0
					elseif Config.AutoTravel and tick() - lastTravel > 12 then
						lastTravel = tick()
						bossFails = bossFails + 1
						local island = islandOf(SelectedBoss)
						if island then pcall(function() CommF:InvokeServer("FastTravel", island) end) end
						if bossState then bossState.Text = "Boss: buscando (" .. bossFails .. ")" end
					end
				end
				if bossFails >= 6 then
					busyWithBoss = false
					if bossState then bossState.Text = "Boss no encontrado · farm libre" end
				end
			end
		end

		local busyWithRaid = Config.AutoRaid and inRaidPlace()

		if busyWithBoss or busyWithRaid then
			stopMoving()
		elseif Config.AutoProgress then
			runProgress()
		else
			local mobs = getMobs()
			if Config.BringMobs then
				bringMobsToMe(mobs)
				stopMoving()
				if #mobs > 0 then attack() end
			elseif Config.AutoFarm then
				local mob = nearestMob()
				if mob then
					local hrp = mob:FindFirstChild("HumanoidRootPart")
					if hrp then goTo(hrp.Position, Config.HoverHeight) end
					attack()
				else
					stopMoving()
				end
			elseif Config.KillAura then
				stopMoving()
				if #mobs > 0 then attack() end
			else
				stopMoving()
			end
		end

		if Config.AutoCollect and not busyWithBoss and not busyWithRaid then
			local root = getRoot()
			if root then
				local best, bestDist = nil, 400
				for _, obj in ipairs(workspace:GetChildren()) do
					if obj:IsA("Tool") then
						local handle = obj:FindFirstChild("Handle")
						if handle then
							local d = (handle.Position - root.Position).Magnitude
							if d < bestDist then best, bestDist = handle, d end
						end
					end
				end
				if best then
					goTo(best.Position, 2)
					attack()
				end
			end
		end
	end
end)

local raidIdle = 0
local lastRaidStart = 0
local lastLeave = 0

task.spawn(function()
	while task.wait(0.2) do
		if not Config.AutoRaid or not isAlive() then continue end

		if inRaidPlace() then
			local target = nearestRaidTarget()
			if target then
				raidIdle = 0
				local hrp = target:FindFirstChild("HumanoidRootPart")
				if hrp then goTo(hrp.Position, Config.HoverHeight) end
				attack()
			else
				raidIdle = raidIdle + 0.2
				if raidIdle > 8 and raidIdle < 24 then attack() end
				if raidIdle >= 24 and tick() - lastLeave > 6 then
					lastLeave = tick()
					raidIdle = 0
					pcall(function() CommF:InvokeServer("RaidsNpc", "Leave") end)
					State.InRaid = false
					saveConfig()
					task.wait(4)
				end
			end
			if statusLabel then statusLabel.Text = "En raid · limpiando" end
		else
			State.InRaid = false
			if statusLabel then statusLabel.Text = "Fuera de raid · iniciando" end
			if tick() - lastRaidStart > 10 then
				lastRaidStart = tick()
				startRaid()
			end
		end
	end
end)

LP.Idled:Connect(function()
	VirtualUser:CaptureController()
	VirtualUser:ClickButton2(Vector2.new())
end)

------------------------------------------------------------
-- TEMA
------------------------------------------------------------
local T = {
	bg = Color3.fromRGB(12, 14, 19),
	card = Color3.fromRGB(21, 24, 32),
	cardHi = Color3.fromRGB(29, 33, 44),
	stroke = Color3.fromRGB(44, 49, 63),
	text = Color3.fromRGB(240, 243, 250),
	dim = Color3.fromRGB(138, 146, 166),
	accent = Color3.fromRGB(0, 216, 145),
	accent2 = Color3.fromRGB(92, 118, 255),
	off = Color3.fromRGB(46, 51, 64),
	danger = Color3.fromRGB(255, 92, 98),
}

local function new(class, props)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		if k ~= "Parent" then inst[k] = v end
	end
	inst.Parent = props.Parent
	return inst
end

local function corner(p, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 10), Parent = p })
end

local function stroke(p, c, th)
	return new("UIStroke", { Color = c or T.stroke, Thickness = th or 1, Parent = p })
end

------------------------------------------------------------
-- GUI base
------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "venicehub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 99,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = LP:WaitForChild("PlayerGui"),
})
if getgenv then getgenv().VeniceBF_Gui = gui end

local openBtn
local setOpen

local panel = new("CanvasGroup", {
	Size = UDim2.fromOffset(310, 520),
	Position = UDim2.new(0, 16, 0, 90),
	BackgroundColor3 = T.bg,
	BackgroundTransparency = 0.02,
	BorderSizePixel = 0,
	GroupTransparency = 0,
	Parent = gui,
})
corner(panel, 16)
stroke(panel, T.stroke, 1)

local uiScale = new("UIScale", { Scale = 1, Parent = panel })

local function updateScale()
	local vx = Camera.ViewportSize.X
	uiScale.Scale = math.clamp(vx / 780, 0.62, 1)
end
updateScale()
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

local topBar = new("Frame", {
	Size = UDim2.new(1, 0, 0, 3),
	BackgroundColor3 = T.accent,
	BorderSizePixel = 0,
	Parent = panel,
})
corner(topBar, 3)
new("UIGradient", {
	Color = ColorSequence.new(T.accent, T.accent2),
	Parent = topBar,
})

local header = new("Frame", {
	Size = UDim2.new(1, 0, 0, 56),
	BackgroundTransparency = 1,
	Parent = panel,
})

local logo = new("Frame", {
	Size = UDim2.fromOffset(30, 30),
	Position = UDim2.fromOffset(14, 13),
	BackgroundColor3 = T.accent,
	BorderSizePixel = 0,
	Parent = header,
})
corner(logo, 9)
new("UIGradient", { Color = ColorSequence.new(T.accent, T.accent2), Parent = logo })
new("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "V",
	Font = Enum.Font.GothamBlack,
	TextSize = 17,
	TextColor3 = T.bg,
	Parent = logo,
})

new("TextLabel", {
	Size = UDim2.new(1, -110, 0, 20),
	Position = UDim2.fromOffset(54, 12),
	BackgroundTransparency = 1,
	Text = "venicehub",
	Font = Enum.Font.GothamBlack,
	TextSize = 16,
	TextColor3 = T.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = header,
})

new("TextLabel", {
	Size = UDim2.new(1, -110, 0, 16),
	Position = UDim2.fromOffset(54, 31),
	BackgroundTransparency = 1,
	Text = "chrixsLx  ·  v" .. VERSION,
	Font = Enum.Font.GothamMedium,
	TextSize = 11,
	TextColor3 = T.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = header,
})

local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(30, 30),
	Position = UDim2.new(1, -44, 0, 13),
	BackgroundColor3 = T.cardHi,
	BorderSizePixel = 0,
	Text = "×",
	Font = Enum.Font.GothamBold,
	TextSize = 20,
	TextColor3 = T.text,
	AutoButtonColor = false,
	Parent = header,
})
corner(closeBtn, 9)
stroke(closeBtn, T.stroke, 1)

new("Frame", {
	Size = UDim2.new(1, -28, 0, 1),
	Position = UDim2.fromOffset(14, 56),
	BackgroundColor3 = T.stroke,
	BorderSizePixel = 0,
	Parent = panel,
})

------------------------------------------------------------
-- Pestañas
------------------------------------------------------------
local tabBar = new("Frame", {
	Size = UDim2.new(1, -28, 0, 30),
	Position = UDim2.fromOffset(14, 66),
	BackgroundTransparency = 1,
	Parent = panel,
})
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 6),
	Parent = tabBar,
})

local content = new("Frame", {
	Size = UDim2.new(1, -28, 1, -168),
	Position = UDim2.fromOffset(14, 104),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = panel,
})

local tabs = {}
local pages = {}
local selectTab

local function makePage(name, label)
	local btn = new("TextButton", {
		Size = UDim2.new(0.25, -5, 1, 0),
		BackgroundColor3 = T.card,
		BorderSizePixel = 0,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = T.dim,
		AutoButtonColor = false,
		Parent = tabBar,
	})
	corner(btn, 8)

	local page = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = T.accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = content,
	})
	new("UIListLayout", { Padding = UDim.new(0, 7), Parent = page })
	new("UIPadding", { PaddingBottom = UDim.new(0, 12), Parent = page })

	tabs[name] = btn
	pages[name] = page

	btn.MouseButton1Click:Connect(function()
		selectTab(name)
	end)

	return page
end

selectTab = function(name)
	for n, b in pairs(tabs) do
		b.BackgroundColor3 = T.card
		b.TextColor3 = T.dim
		pages[n].Visible = false
	end
	local btn = tabs[name]
	if not btn then return end
	btn.BackgroundColor3 = T.cardHi
	btn.TextColor3 = T.accent
	pages[name].Visible = true
end

local function section(parent, text)
	return new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = string.upper(text),
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = T.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

local function switch(parent, text, key, onChanged)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = T.card,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = parent,
	})
	corner(row, 9)
	stroke(row, T.stroke, 1)

	new("TextLabel", {
		Size = UDim2.new(1, -60, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})

	local track = new("Frame", {
		Size = UDim2.fromOffset(38, 20),
		Position = UDim2.new(1, -50, 0.5, -10),
		BackgroundColor3 = Config[key] and T.accent or T.off,
		BorderSizePixel = 0,
		Parent = row,
	})
	corner(track, 10)

	local knob = new("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = Config[key] and UDim2.new(1, -17, 0.5, -7) or UDim2.fromOffset(3, 3),
		BackgroundColor3 = T.text,
		BorderSizePixel = 0,
		Parent = track,
	})
	corner(knob, 7)

	local function refresh()
		TweenService:Create(track, TweenInfo.new(0.15), {
			BackgroundColor3 = Config[key] and T.accent or T.off,
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = Config[key] and UDim2.new(1, -17, 0.5, -7) or UDim2.fromOffset(3, 3),
		}):Play()
	end

	row.MouseButton1Click:Connect(function()
		Config[key] = not Config[key]
		refresh()
		saveConfig()
		if onChanged then onChanged() end
	end)

	return row, refresh
end

local function stepper(parent, text, key, min, max, step, unit)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = T.card,
		BorderSizePixel = 0,
		Parent = parent,
	})
	corner(row, 9)
	stroke(row, T.stroke, 1)

	local label = new("TextLabel", {
		Size = UDim2.new(1, -110, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})

	local function refresh()
		label.Text = text .. ": " .. tostring(Config[key]) .. (unit or "")
	end
	refresh()

	local function stepBtn(sym, delta, x)
		local b = new("TextButton", {
			Size = UDim2.fromOffset(28, 24),
			Position = UDim2.new(1, x, 0.5, -12),
			BackgroundColor3 = T.cardHi,
			BorderSizePixel = 0,
			Text = sym,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = T.text,
			AutoButtonColor = false,
			Parent = row,
		})
		corner(b, 7)
		b.MouseButton1Click:Connect(function()
			Config[key] = math.clamp(Config[key] + delta, min, max)
			refresh()
			saveConfig()
		end)
	end
	stepBtn("−", -step, -68)
	stepBtn("+", step, -36)

	return row, refresh
end

local function action(parent, text, callback)
	local btn = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = T.cardHi,
		BorderSizePixel = 0,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = T.text,
		AutoButtonColor = false,
		Parent = parent,
	})
	corner(btn, 9)
	stroke(btn, T.stroke, 1)

	btn.MouseButton1Click:Connect(function()
		callback()
		saveConfig()
	end)
	return btn
end

------------------------------------------------------------
-- Página Farm
------------------------------------------------------------
local farmPage = makePage("Farm", "Farm")
section(farmPage, "Progresión")
switch(farmPage, "Auto Progresión (por nivel)", "AutoProgress", function()
	if Config.AutoProgress then Config.AutoFarm = false end
	resetProgress()
	prog.quest = nil
end)

progLabel = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24),
	BackgroundTransparency = 1,
	Text = "Destino: —",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = T.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = farmPage,
})

section(farmPage, "Automatización")
switch(farmPage, "Auto Farm", "AutoFarm")
switch(farmPage, "Auto Quest", "AutoQuest")
switch(farmPage, "Kill Aura", "KillAura")
switch(farmPage, "Traer Mobs", "BringMobs")

section(farmPage, "Vuelo")
switch(farmPage, "Flotar", "Float")
stepper(farmPage, "Velocidad", "FloatSpeed", 40, 400, 20)
stepper(farmPage, "Altura", "HoverHeight", 2, 20, 1)

section(farmPage, "Ajustes")
stepper(farmPage, "Rango", "Range", 20, 600, 20)
stepper(farmPage, "Delay", "Delay", 0.05, 0.5, 0.01, "s")

------------------------------------------------------------
-- Página Boss
------------------------------------------------------------
local bossPage = makePage("Boss", "Boss")
section(bossPage, "Seleccionado")
local bossLabel = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = T.cardHi,
	BorderSizePixel = 0,
	Text = "Boss: " .. (SelectedBoss or "ninguno"),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = T.accent,
	Parent = bossPage,
})
corner(bossLabel, 9)
stroke(bossLabel, T.stroke, 1)

bossState = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24),
	BackgroundTransparency = 1,
	Text = "Boss: en espera",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = T.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = bossPage,
})

switch(bossPage, "Auto Boss", "AutoBoss")
switch(bossPage, "Fast Travel Boss", "AutoTravel")
stepper(bossPage, "Espera respawn", "BossRespawn", 1, 60, 1, "s")

section(bossPage, "Buscar boss")
local searchBox = new("TextBox", {
	Size = UDim2.new(1, 0, 0, 32),
	BackgroundColor3 = T.card,
	BorderSizePixel = 0,
	PlaceholderText = "Escribe para filtrar...",
	PlaceholderColor3 = T.dim,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = T.text,
	ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = bossPage,
})
corner(searchBox, 9)
stroke(searchBox, T.stroke, 1)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = searchBox })

local bossButtons = {}

for _, b in ipairs(Bosses) do
	local name, island = b[1], b[2]
	local bb = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = (name == SelectedBoss) and Color3.fromRGB(28, 62, 48) or T.card,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = bossPage,
	})
	corner(bb, 9)
	stroke(bb, T.stroke, 1)

	new("TextLabel", {
		Size = UDim2.new(1, -100, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = name,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = bb,
	})

	new("TextLabel", {
		Size = UDim2.new(0, 88, 1, 0),
		Position = UDim2.new(1, -94, 0, 0),
		BackgroundTransparency = 1,
		Text = island,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = T.dim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = bb,
	})

	bb.MouseButton1Click:Connect(function()
		for _, other in pairs(bossButtons) do
			other.BackgroundColor3 = T.card
		end
		bb.BackgroundColor3 = Color3.fromRGB(28, 62, 48)
		SelectedBoss = name
		State.Boss = name
		bossTarget = nil
		bossFails = 0
		bossLabel.Text = "Boss: " .. name
		bossState.Text = "Boss: buscando"
		saveConfig()
	end)

	bossButtons[name] = bb
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = searchBox.Text:lower()
	for name, bb in pairs(bossButtons) do
		bb.Visible = (q == "" or name:lower():find(q, 1, true) ~= nil)
	end
end)

------------------------------------------------------------
-- Página Raid
------------------------------------------------------------
local raidPage = makePage("Raid", "Raid")
section(raidPage, "Chip")
local chipBtn = action(raidPage, "Chip: " .. State.Chip, function()
	local idx = 1
	for i, c in ipairs(Chips) do
		if c == State.Chip then idx = i break end
	end
	idx = idx % #Chips + 1
	State.Chip = Chips[idx]
	chipBtn.Text = "Chip: " .. State.Chip
end)
chipBtn.BackgroundColor3 = Color3.fromRGB(34, 30, 58)
chipBtn.TextColor3 = Color3.fromRGB(214, 208, 255)

switch(raidPage, "Auto Raid", "AutoRaid")
switch(raidPage, "Comprar Chip (100k)", "AutoBuyChip")

section(raidPage, "Estado")
local raidStatus = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 28),
	BackgroundColor3 = T.card,
	BorderSizePixel = 0,
	Text = "Raid: inactivo",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = T.dim,
	Parent = raidPage,
})
corner(raidStatus, 9)
statusLabel = raidStatus

------------------------------------------------------------
-- Página Extras
------------------------------------------------------------
local extraPage = makePage("Extra", "Extra")
section(extraPage, "Utilidades")
switch(extraPage, "Auto Haki", "AutoHaki")
switch(extraPage, "Auto Observation", "AutoObs")
switch(extraPage, "Auto Recoger Frutas", "AutoCollect")

section(extraPage, "Panel")
action(extraPage, "Ocultar panel", function()
	if setOpen then setOpen(false) end
end)

new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundTransparency = 1,
	Text = "venicehub · chrixsLx",
	Font = Enum.Font.GothamMedium,
	TextSize = 10,
	TextColor3 = T.dim,
	Parent = extraPage,
})

selectTab("Farm")

------------------------------------------------------------
-- Abrir / cerrar
------------------------------------------------------------
openBtn = new("TextButton", {
	Size = UDim2.fromOffset(48, 48),
	Position = UDim2.new(1, -64, 1, -110),
	BackgroundColor3 = T.accent,
	BorderSizePixel = 0,
	Text = "V",
	Font = Enum.Font.GothamBlack,
	TextSize = 20,
	TextColor3 = T.bg,
	AutoButtonColor = false,
	Visible = false,
	Parent = gui,
})
corner(openBtn, 24)
new("UIGradient", { Color = ColorSequence.new(T.accent, T.accent2), Parent = openBtn })

setOpen = function(open)
	if open then
		panel.Visible = true
		openBtn.Visible = false
		panel.GroupTransparency = 1
		local target = uiScale.Scale
		uiScale.Scale = target * 0.88
		TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
			GroupTransparency = 0,
		}):Play()
		TweenService:Create(uiScale, TweenInfo.new(0.24, Enum.EasingStyle.Back), {
			Scale = target,
		}):Play()
	else
		local target = uiScale.Scale
		TweenService:Create(panel, TweenInfo.new(0.16), { GroupTransparency = 1 }):Play()
		TweenService:Create(uiScale, TweenInfo.new(0.16), { Scale = target * 0.88 }):Play()
		task.wait(0.17)
		panel.Visible = false
		openBtn.Visible = true
	end
end

closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
openBtn.MouseButton1Click:Connect(function() setOpen(true) end)

------------------------------------------------------------
-- Arrastre
------------------------------------------------------------
local dragging, dragStart, startPos

local function overClose(pos)
	local inset = UIS:GetGuiInset()
	local a = closeBtn.AbsolutePosition + inset
	local s = closeBtn.AbsoluteSize
	local p = pos + inset
	return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
end

header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		if overClose(input.Position) then return end
		dragging = true
		dragStart = input.Position
		startPos = panel.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		panel.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + d.X,
			startPos.Y.Scale, startPos.Y.Offset + d.Y
		)
	end
end)

print("[venicehub] v" .. VERSION .. " por chrixsLx cargado.")