--[[ BUILD A CAR TO GO FAR | by chrixsLx
     Dive Speed = velocidad | Set Height = altura | Set Studs = distancia
     Controller = arranca / para | Auto Drive = conduce solo
]]

local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")
local VIM     = game:GetService("VirtualInputManager")
local LP      = Players.LocalPlayer

local CFG = { height = 86, speed = 335, studs = 100000, autoDrive = false }
local bv, bg, active, traveling, baseY, done, target = nil, nil, false, false, 0, 0, 0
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
    local car = getCar(); if not car then return end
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

local function killForces()
    if bv then bv:Destroy(); bv = nil end
    if bg then bg:Destroy(); bg = nil end
end

local function startFlight()
    local car = getCar(); if not car then return end
    local root = carRoot(); if not root then return end
    setAnchor(false); task.wait(0.05)
    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6); bv.Velocity = Vector3.zero; bv.Parent = root
    bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6); bg.P = 4000; bg.D = 600
    bg.CFrame = car:GetPivot(); bg.Parent = root
end

local function toggleController(on)
    if on then
        local car = getCar(); if not car then return end
        baseY = car:GetPivot().Position.Y
        done = 0; target = math.clamp(tonumber(CFG.studs) or 0, 0, 400000)
        setAnchor(true); task.wait(0.05)
        startFlight()
        traveling = target > 0
        active = true
    else
        traveling = false; active = false
        killForces(); setAnchor(false)
    end
end

-- bucle de vuelo: velocidad real, el contador no se corta
task.spawn(function()
    while task.wait(0.05) do
        if active and bv then
            local car = getCar(); local root = carRoot()
            if car and root then
                local wantY = baseY + CFG.height
                local vy = math.clamp((wantY - root.Position.Y) * 4, -90, 90)
                local hx, hz = 0, 0
                if traveling then
                    local d = car:GetPivot().LookVector
                    hx, hz = d.X, d.Z
                    local m = math.sqrt(hx * hx + hz * hz)
                    if m > 0 then hx, hz = hx / m * CFG.speed, hz / m * CFG.speed end
                    done = done + CFG.speed * 0.05
                    if done >= target then traveling = false end
                end
                bv.Velocity = Vector3.new(hx, vy, hz)
            end
        end
    end
end)

-- Auto Drive
local function doBuy()
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    for _, d in ipairs(workspace:GetDescendants()) do
        local part = d.Parent
        if part and part:IsA("BasePart") and (part.Position - hrp.Position).Magnitude < 28 then
            if d:IsA("ProximityPrompt") and d.Enabled then pcall(fireproximityprompt, d)
            elseif d:IsA("ClickDetector") then pcall(fireclickdetector, d) end
        end
    end
end

local function clickPatterns(words, cd)
    local pg = LP:FindFirstChild("PlayerGui"); if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextButton") and d.Visible then
            local t = string.lower(d.Text or "")
            for _, w in ipairs(words) do
                if string.find(t, w, 1, true) and canClick(d, cd) then pcall(clickGui, d); break end
            end
        end
    end
end

task.spawn(function()
    while task.wait(0.4) do
        if CFG.autoDrive and not active then
            pcall(doBuy)
            pcall(clickPatterns, { "drive", "launch", "start", "race", "go" }, 2.5)
            local c = LP.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if h and h.Sit then VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game) end
            pcall(clickPatterns, { "flip", "recover", "reset" }, 3)
        end
    end
end)

-- ===== UI =====
local parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local sg = Instance.new("ScreenGui")
sg.Name = "chrixsLx"; sg.ResetOnSpawn = false; sg.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 430); frame.Position = UDim2.new(0, 20, 0.1, 0)
frame.BackgroundColor3 = Color3.fromRGB(12, 12, 12); frame.BorderSizePixel = 0
frame.Active = true; frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34); header.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
header.BorderSizePixel = 0; header.Active = true; header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 6)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -46, 1, 0); title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold
title.TextSize = 15; title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "BUILD A CAR TO GO FAR"; title.Parent = header

local arrow = Instance.new("TextButton")
arrow.Size = UDim2.fromOffset(30, 34); arrow.Position = UDim2.new(1, -34, 0, 0)
arrow.BackgroundTransparency = 1; arrow.Font = Enum.Font.GothamBold
arrow.TextSize = 18; arrow.TextColor3 = Color3.new(1, 1, 1); arrow.Text = "▾"; arrow.Parent = header

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -34); body.Position = UDim2.fromOffset(0, 34)
body.BackgroundTransparency = 1; body.Parent = frame

arrow.MouseButton1Click:Connect(function()
    body.Visible = not body.Visible
    arrow.Text = body.Visible and "▾" or "▴"
    frame.Size = body.Visible and UDim2.fromOffset(340, 430) or UDim2.fromOffset(340, 34)
end)

-- arrastrar
local dragging, startPos, startMouse = false, nil, nil
header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; startPos = frame.Position; startMouse = i.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - startMouse
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local function makeSlider(y, labelText, min, max, def, cfgKey)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromOffset(210, 22); lbl.Position = UDim2.fromOffset(12, y)
    lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 16; lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = labelText; lbl.Parent = body

    local val = Instance.new("TextBox")
    val.Size = UDim2.fromOffset(70, 22); val.Position = UDim2.fromOffset(340 - 82, y)
    val.BackgroundColor3 = Color3.fromRGB(45, 45, 45); val.BorderSizePixel = 0
    val.Font = Enum.Font.GothamBold; val.TextSize = 14; val.TextColor3 = Color3.new(1, 1, 1)
    val.Text = tostring(def); val.ClearTextOnFocus = false; val.Parent = body
    Instance.new("UICorner", val).CornerRadius = UDim.new(0, 4)

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 4); track.Position = UDim2.fromOffset(12, y + 30)
    track.BackgroundColor3 = Color3.fromRGB(62, 62, 62); track.BorderSizePixel = 0; track.Parent = body
    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale((def - min) / (max - min), 1)
    fill.BackgroundColor3 = Color3.fromRGB(235, 235, 235); fill.BorderSizePixel = 0; fill.Parent = track
    local thumb = Instance.new("Frame")
    thumb.Size = UDim2.fromOffset(13, 13); thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(fill.Size.X.Scale, 0, 0.5, 0)
    thumb.BackgroundColor3 = Color3.new(1, 1, 1); thumb.Parent = track
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

    local function set(v)
        v = math.clamp(math.floor(v), min, max)
        val.Text = tostring(v)
        CFG[cfgKey] = v
        local a = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(a, 1)
        thumb.Position = UDim2.new(a, 0, 0.5, 0)
    end
    local function fromX(x)
        set(min + (x - track.AbsolutePosition.X) / track.AbsoluteSize.X * (max - min))
    end

    local hold = false
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            hold = true; fromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if hold and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then hold = false end
    end)
    val.FocusLost:Connect(function() set(tonumber(val.Text) or def) end)
    CFG[cfgKey] = def
end

makeSlider(6,  "Dive Speed", 50, 1500, 335, "speed")
makeSlider(64, "Set Height", 10, 500,  86,  "height")

local studsBox = Instance.new("Frame")
studsBox.Size = UDim2.new(1, -24, 0, 52); studsBox.Position = UDim2.fromOffset(12, 122)
studsBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20); studsBox.BorderSizePixel = 0; studsBox.Parent = body
Instance.new("UICorner", studsBox).CornerRadius = UDim.new(0, 4)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(120, 120, 120); stroke.Thickness = 1; stroke.Parent = studsBox

local studsLbl = Instance.new("TextLabel")
studsLbl.Size = UDim2.new(1, -16, 0, 16); studsLbl.Position = UDim2.fromOffset(8, 5)
studsLbl.BackgroundTransparency = 1; studsLbl.Font = Enum.Font.GothamBold
studsLbl.TextSize = 11; studsLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
studsLbl.TextXAlignment = Enum.TextXAlignment.Left; studsLbl.Text = "Set Studs"; studsLbl.Parent = studsBox

local studsInput = Instance.new("TextBox")
studsInput.Size = UDim2.new(1, -16, 0, 26); studsInput.Position = UDim2.fromOffset(8, 21)
studsInput.BackgroundTransparency = 1; studsInput.Font = Enum.Font.GothamBold
studsInput.TextSize = 22; studsInput.TextColor3 = Color3.new(1, 1, 1)
studsInput.TextXAlignment = Enum.TextXAlignment.Left
studsInput.Text = "100000"; studsInput.ClearTextOnFocus = false; studsInput.Parent = studsBox
studsInput.FocusLost:Connect(function()
    CFG.studs = math.clamp(tonumber(studsInput.Text) or 100000, 0, 400000)
    studsInput.Text = tostring(CFG.studs)
end)
CFG.studs = 100000

local function bigButton(y, text, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -24, 0, 34); b.Position = UDim2.fromOffset(12, y)
    b.BackgroundColor3 = Color3.fromRGB(42, 42, 42); b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold; b.TextSize = 16; b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text; b.Parent = body
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    b.MouseButton1Click:Connect(function() pcall(fn, b) end)
    return b
end

local ctrlBtn = bigButton(182, "Controller", function(b)
    if active then
        toggleController(false)
        b.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
    else
        toggleController(true)
        b.BackgroundColor3 = Color3.fromRGB(40, 140, 90)
    end
end)

local driveBtn = bigButton(220, "Auto Drive", function(b)
    CFG.autoDrive = not CFG.autoDrive
    b.BackgroundColor3 = CFG.autoDrive and Color3.fromRGB(40, 140, 90) or Color3.fromRGB(42, 42, 42)
end)

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -24, 0, 30); footer.Position = UDim2.fromOffset(12, 264)
footer.BackgroundTransparency = 1; footer.Font = Enum.Font.GothamBold
footer.TextSize = 15; footer.TextColor3 = Color3.new(1, 1, 1)
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Text = "YouTube: chrixsLx"; footer.Parent = body
        end
        if CFG.autoFlip and not moving then
            pcall(clickPatterns, { "flip", "recover", "reset" }, 3)
        end
    end
end)    
