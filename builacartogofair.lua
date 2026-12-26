--[[ Build a Car to Go Far | Farm + Vuelo por studs
     Ejecuta en el garaje con Delta / Wave / Xeno / Solara ]]

local Players = game:GetService("Players")
local VIM     = game:GetService("VirtualInputManager")
local LP      = Players.LocalPlayer

local CFG = {
    autoBuy   = true,
    autoDrive = true,
    autoFlip  = true,
    lift      = 80,     -- altura de flotado (studs)
    step      = 30,     -- studs por salto
    stepDelay = 0.03,   -- pausa entre saltos
    tick      = 0.4,
}
local flying = false
local moving = false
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

-- ---------- FLOTAR ----------
local function setAnchor(model, on)
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then p.Anchored = on end
    end
end

local function lift()
    local car = getCar()
    if not car or flying then return end
    setAnchor(car, true)
    task.wait(0.1)
    car:PivotTo(car:GetPivot() + Vector3.new(0, CFG.lift, 0))
    flying = true
end

local function land()
    local car = getCar()
    if not car then return end
    setAnchor(car, false)
    flying = false
end

-- ---------- AVANZAR X STUDS ----------
local function travel(target)
    if moving then return end
    local car = getCar()
    if not car then return end
    if not flying then lift(); task.wait(0.15) end
    moving = true
    local done = 0
    while done < target do
        car = getCar()
        if not car then break end
        local s = math.min(CFG.step, target - done)
        local p = car:GetPivot()
        car:PivotTo(p + p.LookVector * s)
        done += s
        task.wait(CFG.stepDelay)
    end
    moving = false
end

-- ---------- COMPRAR / RECOGER ----------
local function doBuy()
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, d in ipairs(workspace:GetDescendants()) do
        local part = d.Parent
        if part and part:IsA("BasePart")
        and (part.Position - hrp.Position).Magnitude < 30 then
            if d:IsA("ProximityPrompt") and d.Enabled then
                pcall(fireproximityprompt, d)
            elseif d:IsA("ClickDetector") then
                pcall(fireclickdetector, d)
            end
        end
    end
end

local function clickPatterns(words, cd)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end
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

-- ---------- UI ----------
local function toggle(parent, y, label, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 26)
    b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = CFG[key] and Color3.fromRGB(40, 140, 90) or Color3.fromRGB(48, 48, 54)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.Gotham; b.TextSize = 13
    b.Text = label .. ": " .. (CFG[key] and "ON" or "OFF")
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        b.Text = label .. ": " .. (CFG[key] and "ON" or "OFF")
        b.BackgroundColor3 = CFG[key] and Color3.fromRGB(40, 140, 90) or Color3.fromRGB(48, 48, 54)
    end)
    return b
end

local function action(parent, y, text, col, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 26)
    b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = col
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13
    b.Text = text
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function() pcall(fn) end)
    return b
end

local parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local sg = Instance.new("ScreenGui")
sg.Name = "VeniceFly"; sg.ResetOnSpawn = false; sg.Parent = parent

local f = Instance.new("Frame")
f.Size = UDim2.fromOffset(215, 320)
f.Position = UDim2.new(0, 15, 0.2, 0)
f.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
f.BorderSizePixel = 0; f.Active = true; f.Draggable = true
f.Parent = sg
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)

local t = Instance.new("TextLabel")
t.Size = UDim2.new(1, -10, 0, 26); t.Position = UDim2.fromOffset(5, 4)
t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold
t.TextSize = 13; t.TextColor3 = Color3.fromRGB(120, 220, 160)
t.Text = "FARM + VUELO - Build a Car"; t.Parent = f

toggle(f, 32,  "Auto Comprar",   "autoBuy")
toggle(f, 60,  "Auto Conducir",  "autoDrive")
toggle(f, 88,  "Auto Voltear",   "autoFlip")

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -20, 0, 26); box.Position = UDim2.fromOffset(10, 122)
box.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
box.TextColor3 = Color3.new(1, 1, 1); box.Font = Enum.Font.Gotham
box.TextSize = 13; box.PlaceholderText = "Studs (ej: 5000)"
box.Text = "5000"; box.ClearTextOnFocus = false; box.Parent = f
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

action(f, 154, "FLOTAR", Color3.fromRGB(50, 90, 160), lift)
action(f, 184, "AVANZAR X STUDS", Color3.fromRGB(40, 140, 90), function()
    local n = tonumber(box.Text)
    if n and n > 0 then travel(math.min(n, 100000)) end
end)
action(f, 214, "ATERRIZAR", Color3.fromRGB(150, 110, 40), land)

local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, -20, 0, 40); lbl.Position = UDim2.fromOffset(10, 246)
lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham
lbl.TextSize = 11; lbl.TextWrapped = true
lbl.TextColor3 = Color3.fromRGB(150, 150, 160)
lbl.Text = "Sube al coche, pulsa FLOTAR y luego AVANZAR. Mas studs = mas monedas."
lbl.Parent = f

-- ---------- LOOP ----------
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
