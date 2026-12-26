--[[ Build a Car to Go Far | Auto Farm
     Uso: pegar en el executor estando en el garaje.
]]

local Players = game:GetService("Players")
local VIM     = game:GetService("VirtualInputManager")
local LP      = Players.LocalPlayer

local CFG = {
    autoBuy  = true,   -- compra/construye y abre cajas cercanas
    autoDrive = true,  -- pulsa Drive y mantiene el acelerador
    autoFlip = true,   -- endereza el coche si vuelca
    tick     = 0.4,
}

local COOLDOWN = {}
local function canClick(btn, secs)
    if COOLDOWN[btn] and os.clock() - COOLDOWN[btn] < secs then return false end
    COOLDOWN[btn] = os.clock()
    return true
end

local function clickGui(btn)
    local p = btn.AbsolutePosition + btn.AbsoluteSize / 2
    VIM:SendMouseButtonEvent(p.X, p.Y, 0, true,  game, 1)
    task.wait(0.03)
    VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
end

local function root()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- 1) Compra / construye / recoge
local function doBuy()
    local hrp = root()
    if not hrp then return end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local part = d.Parent
            if part and part:IsA("BasePart")
            and (part.Position - hrp.Position).Magnitude < 30 then
                pcall(fireproximityprompt, d)
            end
        elseif d:IsA("ClickDetector") then
            local part = d.Parent
            if part and part:IsA("BasePart")
            and (part.Position - hrp.Position).Magnitude < 30 then
                pcall(fireclickdetector, d)
            end
        end
    end
end

-- 2) Botones por texto (Drive / Flip / Recover)
local function clickPatterns(words, cd)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextButton") and d.Visible then
            local t = string.lower(d.Text or "")
            for _, w in ipairs(words) do
                if string.find(t, w, 1, true) and canClick(d, cd) then
                    pcall(clickGui, d)
                    break
                end
            end
        end
    end
end

-- 3) Acelerador mientras esté sentado
local function holdThrottle()
    local c = LP.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum and hum.Sit then
        VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
    end
end

-- Panel
local function buildGui()
    local parent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "VeniceFarm"
    sg.ResetOnSpawn = false
    sg.Parent = parent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(200, 150)
    frame.Position = UDim2.new(0, 15, 0.35, 0)
    frame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = sg
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -10, 0, 28)
    title.Position = UDim2.fromOffset(5, 4)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextColor3 = Color3.fromRGB(120, 220, 160)
    title.Text = "AUTO FARM - Build a Car"
    title.Parent = frame

    local keys = { { "autoBuy", "Auto Comprar" }, { "autoDrive", "Auto Conducir" }, { "autoFlip", "Auto Voltear" } }
    for i, k in ipairs(keys) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -20, 0, 28)
        b.Position = UDim2.fromOffset(10, 34 + (i - 1) * 32)
        b.BackgroundColor3 = CFG[k[1]] and Color3.fromRGB(40, 140, 90) or Color3.fromRGB(48, 48, 54)
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.Gotham
        b.TextSize = 13
        b.Text = k[2] .. ": " .. (CFG[k[1]] and "ON" or "OFF")
        b.Parent = frame
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.MouseButton1Click:Connect(function()
            CFG[k[1]] = not CFG[k[1]]
            b.Text = k[2] .. ": " .. (CFG[k[1]] and "ON" or "OFF")
            b.BackgroundColor3 = CFG[k[1]] and Color3.fromRGB(40, 140, 90) or Color3.fromRGB(48, 48, 54)
        end)
    end
    return sg
end

buildGui()

task.spawn(function()
    while task.wait(CFG.tick) do
        if CFG.autoBuy then pcall(doBuy) end
        if CFG.autoDrive then
            pcall(clickPatterns, { "drive", "launch", "start", "race", "go" }, 2.5)
            pcall(holdThrottle)
        end
        if CFG.autoFlip then
            pcall(clickPatterns, { "flip", "recover", "reset" }, 3)
        end
    end
end)
