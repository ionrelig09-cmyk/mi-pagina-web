--[[
    =============================================
       OMINI-X HUB v1.1 - REDZ STYLE (ROXO)
       REVISADO PARA TESTES - MOBILE OPTIMIZED
    =============================================
--]]

-- ==================== SERVIÇOS ====================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ==================== VARIÁVEIS GLOBAIS ====================
local Settings = {
    AutoFarmEnabled = false, AutoFarmArea = "Training", AutoCollectEnabled = true,
    AutoLVMaxEnabled = false, AutoUnlockAlienXEnabled = false, AutoTransformEnabled = false,
    TargetAlien = "Alien X", AutoRelogioEnabled = false, AutoAttackEnabled = false,
    KillAuraRange = 30, GodModeEnabled = false, WalkSpeed = 16, JumpPower = 50,
    InfJumpEnabled = false, SelectedTeleport = nil, ThemeColor = Color3.fromRGB(138, 43, 226)
}

local Connections = {}

-- ==================== COORDENADAS CALIBRADAS ====================
local TeleportLocations = {
    ["Vilgax Raid (Entrada)"] = Vector3.new(122.1, 7.8, 1114.4),
    ["Portal Null Void"] = Vector3.new(8007.0, -1807.4, -462.0),
    ["Portal 1"] = Vector3.new(548.5, -250.5, -322.1),
    ["Portal 2"] = Vector3.new(2340.4, -2754.1, -3472.8),
    ["Portal 3"] = Vector3.new(2902.0, 338.4, -6625.0),
    ["Portal 4"] = Vector3.new(4931.5, -456.9, -623.3),
    ["World Teleport"] = Vector3.new(1241.5, 37.7, -65.1),
    ["Pakmar Shop"] = Vector3.new(5375.2, -460.5, -231.0),
    ["Tetrax Shop"] = Vector3.new(6913.9, 11.6, -1938.8),
    ["Kevin Shop"] = Vector3.new(-119.5, 58.0, 301.2),
    ["Fistrick Shop"] = Vector3.new(5408.3, -458.8, -554.3),
    ["IL Hover Shop"] = Vector3.new(1279.4, 47.3, -2165.5),
    ["OG Hoverboard Shop"] = Vector3.new(-6572.5, 13.8, -8953.6),
    ["Loja de Roupa"] = Vector3.new(4715.9, -469.2, -242.4),
    ["Max Loja"] = Vector3.new(-82.0, 28.8, -281.3),
    ["Training Place"] = Vector3.new(85.9, 3.9, -414.7),
    ["Entrada Aliens Vera"] = Vector3.new(122.1, 7.8, 1114.4),
    ["Entrance (Outra)"] = Vector3.new(21.5, 27.2, 2007.1),
    ["Spawn Principal"] = Vector3.new(-22471.0, 11373.7, -495.0),
    ["SpawnLocation 1"] = Vector3.new(297.0, 5.6, -65.4),
    ["Respawn"] = Vector3.new(-454.6, 4.4, -4494.7),
}

-- ==================== MAPEAMENTO DE REMOTOS ====================
local Remotes = {}
local function MapRemotes()
    local rs = ReplicatedStorage
    pcall(function() Remotes.Morph = { AlienMorph = rs.RemoteFunctions.Character.Morph.AlienMorph, AlienUnMorph = rs.RemoteFunctions.Character.Morph.AlienUnMorph } end)
    pcall(function() Remotes.Combat = { Punch = rs.RemoteFunctions.Character.PVP.Punch, SwordAttack = rs.RemoteFunctions.Character.PVP.Sword_Attack, MagicAttack = rs.RemoteFunctions.Character.PVP.Magic_Attack } end)
    pcall(function() Remotes.Omnitrix = { PowerMasterControl = rs.RemoteFunctions.Class_Utils.Ominitrix.Power_MasterControl, RequestUnlock = rs.RemoteFunctions.Class_Utils.Ominitrix.Request_Unlock } end)
end
MapRemotes()

-- ==================== NOTIFICAÇÕES ====================
local function Notify(title, message, duration)
    pcall(function()
        local gui = Instance.new("ScreenGui", PlayerGui)
        local frame = Instance.new("Frame", gui)
        frame.Size = UDim2.new(0, 280, 0, 50)
        frame.Position = UDim2.new(1, 20, 0.8, 0)
        frame.AnchorPoint = Vector2.new(1, 0.5)
        frame.BackgroundColor3 = Settings.ThemeColor
        frame.BackgroundTransparency = 0.1
        frame.BorderSizePixel = 0
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
        local stroke = Instance.new("UIStroke", frame)
        stroke.Color = Settings.ThemeColor
        stroke.Thickness = 1.5
        local label = Instance.new("TextLabel", frame)
        label.Size = UDim2.new(1, -20, 1, 0)
        label.Position = UDim2.new(0, 10, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = title .. ": " .. message
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        local tweenIn = TweenService:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Quart), {Position = UDim2.new(1, -20, 0.8, 0)})
        tweenIn:Play()
        task.delay(duration or 3, function()
            local tweenOut = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Position = UDim2.new(1, 20, 0.8, 0)})
            tweenOut:Play()
            tweenOut.Completed:Connect(function() gui:Destroy() end)
        end)
    end)
end

-- ==================== FUNCIONALIDADES ====================
local function TeleportTo(position)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(position)
        Notify("Teleporte", "Chegou ao destino!", 2)
    end
end

local function StartAutoFarm()
    if Connections.AutoFarm then Connections.AutoFarm:Disconnect() end
    Connections.AutoFarm = RunService.Heartbeat:Connect(function()
        if not Settings.AutoFarmEnabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        local nearestEnemy = nil
        local shortest = Settings.KillAuraRange
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj.Humanoid.Health > 0 and obj ~= char then
                local enemyRoot = obj:FindFirstChild("HumanoidRootPart")
                if enemyRoot then
                    local dist = (root.Position - enemyRoot.Position).Magnitude
                    if dist < shortest then
                        shortest = dist
                        nearestEnemy = obj
                    end
                end
            end
        end
        
        if nearestEnemy and Settings.AutoAttackEnabled then
            pcall(function()
                if Remotes.Combat and Remotes.Combat.Punch then
                    Remotes.Combat.Punch:InvokeServer()
                end
            end)
        end
    end)
end

local function StartAutoTransform()
    if Connections.AutoTransform then Connections.AutoTransform:Disconnect() end
    Connections.AutoTransform = RunService.Heartbeat:Connect(function()
        if not Settings.AutoTransformEnabled then return end
        pcall(function()
            if Remotes.Morph and Remotes.Morph.AlienMorph then
                Remotes.Morph.AlienMorph:InvokeServer(Settings.TargetAlien)
            end
        end)
    end)
end

local function StartAutoRelogio()
    if Connections.AutoRelogio then Connections.AutoRelogio:Disconnect() end
    Connections.AutoRelogio = RunService.Heartbeat:Connect(function()
        if not Settings.AutoRelogioEnabled then return end
        pcall(function()
            if Remotes.Omnitrix and Remotes.Omnitrix.PowerMasterControl then
                Remotes.Omnitrix.PowerMasterControl:InvokeServer()
            end
        end)
        task.wait(10)
    end)
end

local function ApplyPlayerMods()
    local char = LocalPlayer.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = Settings.WalkSpeed
            humanoid.JumpPower = Settings.JumpPower
        end
    end
end

-- ==================== BIBLIOTECA DE UI (FLUX LIB) ====================
local FluxLib = { Theme = { Primary = Settings.ThemeColor, Secondary = Color3.fromRGB(30, 30, 30), Background = Color3.fromRGB(20, 20, 20), Text = Color3.fromRGB(255, 255, 255) }, Tabs = {}, Gui = nil }

function FluxLib:CreateWindow(title)
    local screenGui = Instance.new("ScreenGui", PlayerGui)
    screenGui.Name = "FluxHub"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    local mainFrame = Instance.new("Frame", screenGui)
    mainFrame.Size = UDim2.new(0, 550, 0, 400)
    mainFrame.Position = UDim2.new(0.5, -275, 0.5, -200)
    mainFrame.BackgroundColor3 = self.Theme.Background
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", mainFrame)
    stroke.Color = self.Theme.Primary
    stroke.Thickness = 2
    
    local titleBar = Instance.new("Frame", mainFrame)
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundColor3 = self.Theme.Secondary
    titleBar.BorderSizePixel = 0
    Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)
    
    local titleLabel = Instance.new("TextLabel", titleBar)
    titleLabel.Size = UDim2.new(0.8, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 15, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = self.Theme.Text
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 18
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local closeButton = Instance.new("TextButton", titleBar)
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -40, 0, 0)
    closeButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.Font = Enum.Font.GothamBold
    closeButton.TextSize = 18
    closeButton.MouseButton1Click:Connect(function() screenGui:Destroy() self.Gui = nil end)
    
    local minimizeButton = Instance.new("TextButton", titleBar)
    minimizeButton.Size = UDim2.new(0, 40, 0, 40)
    minimizeButton.Position = UDim2.new(1, -85, 0, 0)
    minimizeButton.BackgroundColor3 = self.Theme.Primary
    minimizeButton.Text = "-"
    minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeButton.Font = Enum.Font.GothamBold
    minimizeButton.TextSize = 22
    local isMinimized = false
    minimizeButton.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        mainFrame.Size = isMinimized and UDim2.new(0, 550, 0, 40) or UDim2.new(0, 550, 0, 400)
    end)
    
    local tabContainer = Instance.new("Frame", mainFrame)
    tabContainer.Size = UDim2.new(0, 120, 1, -40)
    tabContainer.Position = UDim2.new(0, 0, 0, 40)
    tabContainer.BackgroundColor3 = self.Theme.Secondary
    tabContainer.BorderSizePixel = 0
    Instance.new("UICorner", tabContainer).CornerRadius = UDim.new(0, 8)
    
    local contentContainer = Instance.new("Frame", mainFrame)
    contentContainer.Size = UDim2.new(1, -120, 1, -40)
    contentContainer.Position = UDim2.new(0, 120, 0, 40)
    contentContainer.BackgroundTransparency = 1
    
    self.Gui = {ScreenGui = screenGui, MainFrame = mainFrame, TabContainer = tabContainer, ContentContainer = contentContainer}
    return self
end

function FluxLib:CreateTab(name)
    local tabButton = Instance.new("TextButton", self.Gui.TabContainer)
    tabButton.Size = UDim2.new(1, -10, 0, 35)
    tabButton.Position = UDim2.new(0, 5, 0, (#self.Tabs * 40) + 5)
    tabButton.BackgroundColor3 = self.Theme.Secondary
    tabButton.Text = name
    tabButton.TextColor3 = self.Theme.Text
    tabButton.Font = Enum.Font.Gotham
    tabButton.TextSize = 14
    Instance.new("UICorner", tabButton).CornerRadius = UDim.new(0, 6)
    
    local contentFrame = Instance.new("Frame", self.Gui.ContentContainer)
    contentFrame.Size = UDim2.new(1, -20, 1, -20)
    contentFrame.Position = UDim2.new(0, 10, 0, 10)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Visible = false
    
    local tab = {Button = tabButton, Content = contentFrame, Name = name}
    
    tabButton.MouseButton1Click:Connect(function()
        for _, t in ipairs(self.Tabs) do
            t.Content.Visible = false
            t.Button.BackgroundColor3 = self.Theme.Secondary
        end
        contentFrame.Visible = true
        tabButton.BackgroundColor3 = self.Theme.Primary
        self.CurrentTab = tab
    end)
    
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then
        contentFrame.Visible = true
        tabButton.BackgroundColor3 = self.Theme.Primary
        self.CurrentTab = tab
    end
    return tab
end

function FluxLib:CreateToggle(tab, name, default, callback)
    local frame = Instance.new("Frame", tab.Content)
    frame.Size = UDim2.new(1, 0, 0, 40)
    frame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = self.Theme.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local toggle = Instance.new("TextButton", frame)
    toggle.Size = UDim2.new(0, 40, 0, 20)
    toggle.Position = UDim2.new(1, -40, 0.5, -10)
    toggle.BackgroundColor3 = default and self.Theme.Primary or self.Theme.Secondary
    toggle.Text = ""
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)
    
    local state = default
    toggle.MouseButton1Click:Connect(function()
        state = not state
        toggle.BackgroundColor3 = state and self.Theme.Primary or self.Theme.Secondary
        pcall(function() callback(state) end)
    end)
    pcall(function() callback(default) end)
    return frame
end

function FluxLib:CreateSlider(tab, name, min, max, default, callback)
    local frame = Instance.new("Frame", tab.Content)
    frame.Size = UDim2.new(1, 0, 0, 55)
    frame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. default
    label.TextColor3 = self.Theme.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local bg = Instance.new("Frame", frame)
    bg.Size = UDim2.new(1, 0, 0, 6)
    bg.Position = UDim2.new(0, 0, 0, 25)
    bg.BackgroundColor3 = self.Theme.Secondary
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
    
    local fill = Instance.new("Frame", bg)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = self.Theme.Primary
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(0, 14, 0, 14)
    btn.Position = UDim2.new((default - min) / (max - min), -7, 0, -4)
    btn.BackgroundColor3 = self.Theme.Primary
    btn.Text = ""
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    
    local function update(input)
        local pos = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * pos)
        fill.Size = UDim2.new(pos, 0, 1, 0)
        btn.Position = UDim2.new(pos, -7, 0, -4)
        label.Text = name .. ": " .. val
        pcall(function() callback(val) end)
    end
    
    btn.MouseButton1Down:Connect(function()
        local conn
        conn = UserInputService.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then conn:Disconnect() end
        end)
    end)
    pcall(function() callback(default) end)
    return frame
end

function FluxLib:CreateDropdown(tab, name, options, default, callback)
    local frame = Instance.new("Frame", tab.Content)
    frame.Size = UDim2.new(1, 0, 0, 45)
    frame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = self.Theme.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1, 0, 0, 25)
    btn.Position = UDim2.new(0, 0, 0, 20)
    btn.BackgroundColor3 = self.Theme.Secondary
    btn.Text = default
    btn.TextColor3 = self.Theme.Text
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    local list = Instance.new("Frame", btn)
    list.Size = UDim2.new(1, 0, 0, #options * 25)
    list.Position = UDim2.new(0, 0, 1, 0)
    list.BackgroundColor3 = self.Theme.Secondary
    list.BorderSizePixel = 0
    list.Visible = false
    list.ZIndex = 2
    Instance.new("UICorner", list).CornerRadius = UDim.new(0, 4)
    
    for _, opt in ipairs(options) do
        local optBtn = Instance.new("TextButton", list)
        optBtn.Size = UDim2.new(1, 0, 0, 25)
        optBtn.BackgroundColor3 = self.Theme.Secondary
        optBtn.Text = opt
        optBtn.TextColor3 = self.Theme.Text
        optBtn.Font = Enum.Font.Gotham
        optBtn.TextSize = 12
        optBtn.MouseButton1Click:Connect(function()
            btn.Text = opt
            list.Visible = false
            pcall(function() callback(opt) end)
        end)
    end
    
    btn.MouseButton1Click:Connect(function()
        list.Visible = not list.Visible
    end)
    pcall(function() callback(default) end)
    return frame
end

function FluxLib:CreateButton(tab, name, callback)
    local frame = Instance.new("Frame", tab.Content)
    frame.Size = UDim2.new(1, 0, 0, 35)
    frame.BackgroundTransparency = 1
    
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundColor3 = self.Theme.Primary
    btn.Text = name
    btn.TextColor3 = self.Theme.Text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() pcall(callback) end)
    return frame
end

-- ==================== CRIAÇÃO DA UI ====================
local function CreateUI()
    if FluxLib.Gui then FluxLib.Gui.ScreenGui:Destroy() end
    local Window = FluxLib:CreateWindow("Omini-X Hub v1.1 | Roxo")
    
    local MainTab = FluxLib:CreateTab("⚔️ Main")
    FluxLib:CreateToggle(MainTab, "AutoFarm", false, function(v) Settings.AutoFarmEnabled = v; StartAutoFarm() end)
    FluxLib:CreateToggle(MainTab, "AutoCollect", true, function(v) Settings.AutoCollectEnabled = v end)
    FluxLib:CreateToggle(MainTab, "Auto LV Max", false, function(v) Settings.AutoLVMaxEnabled = v end)
    FluxLib:CreateToggle(MainTab, "Auto Unlock Alien X", false, function(v) Settings.AutoUnlockAlienXEnabled = v end)
    
    local CombatTab = FluxLib:CreateTab("🛡️ Combat")
    FluxLib:CreateToggle(CombatTab, "Auto Attack", false, function(v) Settings.AutoAttackEnabled = v end)
    FluxLib:CreateSlider(CombatTab, "Kill Aura", 10, 100, 30, function(v) Settings.KillAuraRange = v end)
    
    local PlayerTab = FluxLib:CreateTab("🏃 Player")
    FluxLib:CreateSlider(PlayerTab, "WalkSpeed", 16, 200, 16, function(v) Settings.WalkSpeed = v; ApplyPlayerMods() end)
    FluxLib:CreateSlider(PlayerTab, "JumpPower", 50, 300, 50, function(v) Settings.JumpPower = v; ApplyPlayerMods() end)
    FluxLib:CreateToggle(PlayerTab, "Infinite Jump", false, function(v) Settings.InfJumpEnabled = v end)
    FluxLib:CreateDropdown(PlayerTab, "Alien Alvo", {"Alien X", "Heatblast", "XLR8"}, "Alien X", function(v) Settings.TargetAlien = v end)
    FluxLib:CreateToggle(PlayerTab, "Auto Relógio", false, function(v) Settings.AutoRelogioEnabled = v; StartAutoRelogio() end)
    
    local TeleportTab = FluxLib:CreateTab("🗺️ Teleports")
    local teleportNames = {}
    for name, _ in pairs(TeleportLocations) do table.insert(teleportNames, name) end
    table.sort(teleportNames)
    FluxLib:CreateDropdown(TeleportTab, "Destino", teleportNames, teleportNames[1], function(v) Settings.SelectedTeleport = v end)
    FluxLib:CreateButton(TeleportTab, "Teleportar", function()
        if Settings.SelectedTeleport and TeleportLocations[Settings.SelectedTeleport] then
            TeleportTo(TeleportLocations[Settings.SelectedTeleport])
        end
    end)
    
    local SettingsTab = FluxLib:CreateTab("⚙️ Config")
    FluxLib:CreateButton(SettingsTab, "Resetar UI", function() CreateUI() end)
end

-- ==================== INICIALIZAÇÃO ====================
LocalPlayer.CharacterAdded:Connect(function(char) task.wait(1); ApplyPlayerMods() end)
ApplyPlayerMods()
CreateUI()
Notify("Omini-X Hub", "v1.1 carregada com sucesso!", 5)

-- ==================== LOOP DE INF JUMP ====================
RunService.Heartbeat:Connect(function()
    if Settings.InfJumpEnabled then
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid and humanoid.FloorMaterial == Enum.Material.Air then
                humanoid.Jump = true
            end
        end
    end
end)
