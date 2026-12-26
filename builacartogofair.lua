--[[ Build a Car to Go Far | Farm + Vuelo por studs (v2)
     Usa velocidad real (BodyVelocity), no teleport. El contador no se atasca.
]]

local Players = game:GetService("Players")
local VIM     = game:GetService("VirtualInputManager")
local LP      = Players.LocalPlayer

local CFG = {
    autoBuy = true, autoDrive = true, autoFlip = true,
    lift = 60, speed = 420, step = 10, stepDelay = 0.02, tick = 0.4,
}
local flying, moving, bv = false, false, nil
local COOLDOWN = {}

local function canClick(b, s)
    if COOLDOWN[b] and os.clock() - COOLDOWN[b] < s then return false end
    COOLDOWN[b] = os.clock(); return true
end

local function clickGui(btn)
    local p = btn.AbsolutePosition + btn.AbsoluteSize / 2
    VIM:SendMouseButtonEvent(p.X, p.Y, 0, true,  game, 1)
    task.wait(0.03)
    VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
end

local function getCar()
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local seat = h and h.SeatPart
    return seat and seat:GetAncestorOfClass("Model")
end

local function carRoot()
    local car = getCar(); if not car then return nil end
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    local seat = h and h.SeatPart
    return seat or car.PrimaryPart or car:FindFirstChildWhichIsA("BasePart")
end

local function setAnchor(on)
    local car = getCar(); if not car then return end
    for _, p in ipairs(car:GetDescendants()) do
        if p:IsA("BasePart") then p.Anchored = on end
    end
end

local function lift()
    local car = getCar()
    if not car or flying then return end
    setAnchor(true); task.wait(0.1)
    car:PivotTo(car:GetPivot() + Vector3.new(0, CFG.lift, 0))
    flying = true
end

local function stopFly()
    if bv then bv.Velocity = Vector3.zero; task.wait(0.2); bv:Destroy(); bv = nil end
    moving = false
end

local function land()
    stopFly(); setAnchor(false); flying = false
end

-- vuelo por velocidad real: el odometro cuenta cada frame, no se corta
local function flyTo(target)
    if moving then return end
    local car = getCar(); if not car then return end
    if not flying then lift(); task.wait(0.15) end
    local root = carRoot(); if not root then return end

    setAnchor(false)
    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bv.Velocity = Vector3.zero
    bv.Parent = root

    moving = true
    local done, dt = 0, 0.05
    while done < target do
        car = getCar(); if not car or not bv then break end
        local d = car:GetPivot().LookVector
        bv.Velocity = Vector3.new(d.X, 0, d.Z).Unit * CFG.speed
        done = done + CFG.speed * dt
        task.wait(dt)
    end
    if bv then
        bv.Velocity = Vector3.zero
        task.wait(0.3)
        setAnchor(true)          -- se queda flotando quieto, no se estrella
        bv:Destroy(); bv = nil
    end
    moving = false
end

-- modo lento de respaldo (por si el BodyVelocity se descoloca)
local function stepTo(target)
    if moving then return end
    local car = getCar(); if not car then return end
    if not flying then lift(); task.wait(0.15) end
    moving = true
    local done = 0
    while done < target do
        car = getCar(); if not car then break end
        local s = math.min(CFG.step, target - done)
        local p = car:GetPivot()
        car:PivotTo(p + p.LookVector * s)
        done = done + s
        task.wait(CFG.stepDelay)
    end
    moving = false
end

local function doBuy()
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, d in ipairs(workspace:GetDescendants()) do
        local part = d.Parent
        if part and part:IsA("BasePart") and (part.Position - hrp.Position).Magnitude < 30 then
            if d:IsA("ProximityPrompt") and d.Enabled then
                pcall(fireproximityprompt, d)
            elseif d:IsA("ClickDetector") then
                pcall(fireclickdetector, d)
            end
        end
    end
end

local function clickPatterns(words, cd)
    local pg = LP:FindFirstChild("PlayerGui"); if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextButton") and d.Visible then
            local t = string.lower(d.Text or "")
            for _, w in ipairs(words) do
                if string.find(t, w, 1, true) and canClick(d, cd) then
                    pcall(clickGui, d); break
                end
            end
        end
    end
end

local function holdThrottle()
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if h and h.Sit and not flying then
        VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
    end
end

-- UI
local function toggle(parent, y, label, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 26); b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = CFG[key] and Color3.fromRGB(40, 140, 90) or Color3.fromRGB(48, 48, 54)
    b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.Gotham; b.TextSize = 13
    b.Text = label .. ": " .. (CFG[key] and "ON" or "OFF"); b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        b.Text = label .. ": " .. (CFG[key] and "ON" or "OFF")
        b.BackgroundColor3 = CFG[key] and Color3.fromRGB(40, 140, 90) or Color3.fromRGB(48, 48, 54)
    end)
end

local function action(parent, y, text, col, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 26); b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = col; b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.Text = text; b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function() pcall(fn) end)
end

local parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local sg = Instance.new("ScreenGui")
sg.Name = "VeniceFly"; sg.ResetOnSpawn = false; sg.Parent = parent

local f = Instance.new("Frame")
f.Size = UDim2.fromOffset(220, 372); f.Position = UDim2.new(0, 15, 0.15, 0)
f.BackgroundColor3 = Color3.fromRGB(22, 22, 26); f.BorderSizePixel = 0
f.Active = true; f.Draggable = true; f.Parent = sg
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)

local t = Instance.new("TextLabel")
t.Size = UDim2.new(1, -10, 0, 26); t.Position = UDim2.fromOffset(5, 4)
t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold
t.TextSize = 13; t.TextColor3 = Color3.fromRGB(120, 220, 160)
t.Text = "FARM + VUELO v2"; t.Parent = f

toggle(f, 32, "Auto Comprar",  "autoBuy")
toggle(f, 60, "Auto Conducir", "autoDrive")
toggle(f, 88, "Auto Voltear",  "autoFlip")

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -20, 0, 26); box.Position = UDim2.fromOffset(10, 122)
box.BackgroundColor3 = Color3.fromRGB(38, 38, 44); box.TextColor3 = Color3.new(1, 1, 1)
box.Font = Enum.Font.Gotham; box.TextSize = 13
box.PlaceholderText = "Studs (ej: 20000)"; box.Text = "20000"
box.ClearTextOnFocus = false; box.Parent = f
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

local sbox = Instance.new("TextBox")
sbox.Size = UDim2.new(1, -20, 0, 24); sbox.Position = UDim2.fromOffset(10, 152)
sbox.BackgroundColor3 = Color3.fromRGB(38, 38, 44); sbox.TextColor3 = Color3.new(1, 1, 1)
sbox.Font = Enum.Font.Gotham; sbox.TextSize = 12
sbox.PlaceholderText = "Velocidad studs/s"; sbox.Text = tostring(CFG.speed)
sbox.ClearTextOnFocus = false; sbox.Parent = f
Instance.new("UICorner", sbox).CornerRadius = UDim.new(0, 6)

action(f, 182, "FLOTAR", Color3.fromRGB(50, 90, 160), lift)
action(f, 212, "AVANZAR X STUDS", Color3.fromRGB(40, 140, 90), function()
    local n = tonumber(box.Text); local s = tonumber(sbox.Text)
    if s and s > 50 then CFG.speed = math.min(s, 1500) end
    if n and n > 0 then flyTo(math.min(n, 300000)) end
end)
action(f, 242, "MODO LENTO (respaldo)", Color3.fromRGB(90, 70, 150), function()
    local n = tonumber(box.Text); if n and n > 0 then stepTo(math.min(n, 200000)) end
end)
action(f, 272, "ATERRIZAR", Color3.fromRGB(150, 110, 40), land)

local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, -20, 0, 84); lbl.Position = UDim2.fromOffset(10, 300)
lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham
lbl.TextSize = 11; lbl.TextWrapped = true
lbl.TextColor3 = Color3.fromRGB(150, 150, 160)
lbl.Text = "Velocidad 300-500 = el contador sigue bien. Si se atasca, baja la velocidad. Al terminar queda flotando quieto: pulsa ATERRIZAR para bajar."
lbl.Parent = f

task.spawn(function()
    while task.wait(CFG.tick) do
        if CFG.autoBuy and not moving then pcall(doBuy) end
        if CFG.autoDrive and not flying and not moving then
            pcall(clickPatterns, { "drive", "launch", "start", "race", "go" }, 2.5)
            pcall(holdThrottle)
        end
        if CFG.autoFlip and not moving then
            pcall(clickPatterns, { "flip", "recover", "reset" }, 3)
        end
    end
end)    
