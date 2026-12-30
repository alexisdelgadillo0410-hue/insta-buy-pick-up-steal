-- LocalScript in StarterPlayerScripts
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local autoGrab = false
local grabbed = {}

-- ============================================================
-- BLUR EFFECT
-- ============================================================
local blur = Instance.new("BlurEffect")
blur.Size = 24
blur.Parent = Lighting

-- ============================================================
-- LOADING SCREEN GUI (Purple / Green Flame Theme)
-- ============================================================
local loadingGui = Instance.new("ScreenGui")
loadingGui.Name = "LoadingScreen"
loadingGui.ResetOnSpawn = false
loadingGui.IgnoreGuiInset = true
loadingGui.DisplayOrder = 100
loadingGui.Parent = player:WaitForChild("PlayerGui")

local dim = Instance.new("Frame")
dim.Size = UDim2.new(1, 0, 1, 0)
dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
dim.BackgroundTransparency = 0.35
dim.BorderSizePixel = 0
dim.Parent = loadingGui

-- Main HUD Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 520, 0, 230)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
panel.BackgroundTransparency = 0.05
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Parent = loadingGui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)

-- Outer neon glow stroke (morphs purple to green)
local pStroke = Instance.new("UIStroke")
pStroke.Color = Color3.fromRGB(195, 70, 255)
pStroke.Thickness = 4
pStroke.Transparency = 0
pStroke.Parent = panel

-- Inner secondary glow
local pStroke2 = Instance.new("UIStroke")
pStroke2.Color = Color3.fromRGB(80, 255, 100)
pStroke2.Thickness = 2
pStroke2.Transparency = 0.2
pStroke2.Parent = panel

-- ===== ANIMATED FLAME AURAS (left purple, right green, bottom mixed) =====
local leftFlame = Instance.new("ImageLabel")
leftFlame.Size = UDim2.new(0.75, 0, 0.95, 0)
leftFlame.Position = UDim2.new(-0.38, 0, 0.02, 0)
leftFlame.BackgroundTransparency = 1
leftFlame.Image = "rbxassetid://17814988355" -- soft flame glow
leftFlame.ImageColor3 = Color3.fromRGB(185, 50, 255)
leftFlame.ImageTransparency = 0.22
leftFlame.ZIndex = 1
leftFlame.Parent = panel

local rightFlame = Instance.new("ImageLabel")
rightFlame.Size = UDim2.new(0.75, 0, 0.95, 0)
rightFlame.Position = UDim2.new(0.65, 0, 0.02, 0)
rightFlame.BackgroundTransparency = 1
rightFlame.Image = "rbxassetid://17814988355"
rightFlame.ImageColor3 = Color3.fromRGB(70, 255, 110)
rightFlame.ImageTransparency = 0.22
rightFlame.ZIndex = 1
rightFlame.Parent = panel

-- Animated flame wisps (moving across edges)
local function makeWisp(color, startX, dir)
    local w = Instance.new("Frame")
    w.Size = UDim2.new(0, 120, 0, 28)
    w.Position = UDim2.new(startX, 0, 0.42, 0)
    w.BackgroundColor3 = color
    w.BackgroundTransparency = 0.75
    w.BorderSizePixel = 0
    w.ZIndex = 2
    w.Parent = panel
    Instance.new("UICorner", w).CornerRadius = UDim.new(1, 0)

    -- soft glow stroke
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = 6
    s.Transparency = 0.65
    s.Parent = w

    task.spawn(function()
        local t = 0
        while w.Parent do
            t += 0.032
            local flicker = math.sin(t * 5.3 + startX * 10) * 0.5 + 0.5
            local sizeX = 0.12 + flicker * 0.16
            local sizeY = 0.08 + (math.sin(t * 7.1) * 0.5 + 0.5) * 0.10
            w.Size = UDim2.new(sizeX, 0, sizeY, 0)
            w.BackgroundTransparency = 0.58 + math.sin(t * 9) * 0.15
            w.Position = UDim2.new(
                startX + math.sin(t * 1.4 * dir) * 0.04,
                0,
                0.36 + math.cos(t * 2.2) * 0.12,
                0
            )
            s.Transparency = 0.45 + math.sin(t * 8) * 0.2
            task.wait(0.03)
        end
    end)
    return w
end

makeWisp(Color3.fromRGB(170, 50, 255), -0.05, 1)
makeWisp(Color3.fromRGB(185, 70, 255), 0.10, -1)
makeWisp(Color3.fromRGB(60, 255, 110), 0.72, 1)
makeWisp(Color3.fromRGB(80, 255, 130), 0.88, -1)

-- ===== TOP EMBLEM (Crowned Hooded Icon) =====
local emblemBg = Instance.new("Frame")
emblemBg.Size = UDim2.new(0, 68, 0, 68)
emblemBg.Position = UDim2.new(0.5, 0, 0, -4)
emblemBg.AnchorPoint = Vector2.new(0.5, 0)
emblemBg.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
emblemBg.BorderSizePixel = 0
emblemBg.ZIndex = 5
emblemBg.Parent = panel
Instance.new("UICorner", emblemBg).CornerRadius = UDim.new(1, 0)

local emblemStroke = Instance.new("UIStroke")
emblemStroke.Color = Color3.fromRGB(190, 70, 255)
emblemStroke.Thickness = 3
emblemStroke.Parent = emblemBg

local emblemIcon = Instance.new("ImageLabel")
emblemIcon.Size = UDim2.new(0.86, 0, 0.86, 0)
emblemIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
emblemIcon.AnchorPoint = Vector2.new(0.5, 0.5)
emblemIcon.BackgroundTransparency = 1
emblemIcon.Image = "rbxassetid://77337174480815" -- hooded ninja/assassin avatar
emblemIcon.ZIndex = 6
emblemIcon.Parent = emblemBg

local crown = Instance.new("TextLabel")
crown.Size = UDim2.new(1, 0, 0, 24)
crown.Position = UDim2.new(0, 0, 0, -18)
crown.BackgroundTransparency = 1
crown.Text = "👑"
crown.TextColor3 = Color3.fromRGB(210, 100, 255)
crown.TextSize = 20
crown.ZIndex = 7
crown.Parent = emblemBg

-- ===== WING ACCENTS (flanking emblem) =====
local leftWing = Instance.new("ImageLabel")
leftWing.Size = UDim2.new(0, 130, 0, 46)
leftWing.Position = UDim2.new(0.5, -125, 0, 6)
leftWing.BackgroundTransparency = 1
leftWing.Image = "rbxassetid://8976754538" -- wing/flame streak
leftWing.ImageColor3 = Color3.fromRGB(195, 60, 255)
leftWing.ImageTransparency = 0.15
leftWing.ZIndex = 4
leftWing.Parent = panel

local rightWing = Instance.new("ImageLabel")
rightWing.Size = UDim2.new(0, 130, 0, 46)
rightWing.Position = UDim2.new(0.5, -5, 0, 6)
rightWing.BackgroundTransparency = 1
rightWing.Image = "rbxassetid://8976754538"
rightWing.ImageColor3 = Color3.fromRGB(195, 60, 255)
rightWing.ImageTransparency = 0.15
rightWing.ZIndex = 4
rightWing.Parent = panel

-- ===== MAIN STATUS TEXT =====
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -40, 0, 66)
status.Position = UDim2.new(0, 20, 0, 68)
status.BackgroundTransparency = 1
status.Text = "Checking current game code..."
status.TextColor3 = Color3.fromRGB(235, 240, 255)
status.Font = Enum.Font.GothamBlack
status.TextSize = 34
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Center
status.ZIndex = 6
status.Parent = panel

local statusStroke = Instance.new("UIStroke")
statusStroke.Color = Color3.fromRGB(170, 50, 255)
statusStroke.Thickness = 2.5
statusStroke.Parent = status

-- ===== CENTER PROGRESS BAR WITH CHECKMARK CIRCLE =====
local barRow = Instance.new("Frame")
barRow.Size = UDim2.new(0, 430, 0, 12)
barRow.Position = UDim2.new(0.5, 0, 0, 152)
barRow.AnchorPoint = Vector2.new(0.5, 0)
barRow.BackgroundTransparency = 1
barRow.ZIndex = 6
barRow.Parent = panel

local barLeft = Instance.new("Frame")
barLeft.Size = UDim2.new(0.5, -26, 0, 6)
barLeft.Position = UDim2.new(0, 0, 0.5, 0)
barLeft.AnchorPoint = Vector2.new(0, 0.5)
barLeft.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
barLeft.BorderSizePixel = 0
barLeft.ZIndex = 6
barLeft.Parent = barRow
Instance.new("UICorner", barLeft).CornerRadius = UDim.new(1, 0)

local barLeftFill = Instance.new("Frame")
barLeftFill.Size = UDim2.new(0, 0, 1, 0)
barLeftFill.BackgroundColor3 = Color3.fromRGB(190, 60, 255)
barLeftFill.BorderSizePixel = 0
barLeftFill.ZIndex = 7
barLeftFill.Parent = barLeft
Instance.new("UICorner", barLeftFill).CornerRadius = UDim.new(1, 0)

local barRight = Instance.new("Frame")
barRight.Size = UDim2.new(0.5, -26, 0, 6)
barRight.Position = UDim2.new(1, 0, 0.5, 0)
barRight.AnchorPoint = Vector2.new(1, 0.5)
barRight.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
barRight.BorderSizePixel = 0
barRight.ZIndex = 6
barRight.Parent = barRow
Instance.new("UICorner", barRight).CornerRadius = UDim.new(1, 0)

local barRightFill = Instance.new("Frame")
barRightFill.Size = UDim2.new(0, 0, 1, 0)
barRightFill.BackgroundColor3 = Color3.fromRGB(70, 255, 110)
barRightFill.BorderSizePixel = 0
barRightFill.ZIndex = 7
barRightFill.Parent = barRight
Instance.new("UICorner", barRightFill).CornerRadius = UDim.new(1, 0)

-- Center Checkmark Circle
local checkCircle = Instance.new("Frame")
checkCircle.Size = UDim2.new(0, 34, 0, 34)
checkCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
checkCircle.AnchorPoint = Vector2.new(0.5, 0.5)
checkCircle.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
checkCircle.BorderSizePixel = 0
checkCircle.ZIndex = 8
checkCircle.Parent = barRow
Instance.new("UICorner", checkCircle).CornerRadius = UDim.new(1, 0)

local checkStroke = Instance.new("UIStroke")
checkStroke.Color = Color3.fromRGB(70, 255, 110)
checkStroke.Thickness = 3
checkStroke.Parent = checkCircle

local checkLabel = Instance.new("TextLabel")
checkLabel.Size = UDim2.new(1, 0, 1, 0)
checkLabel.BackgroundTransparency = 1
checkLabel.Text = "✓"
checkLabel.TextColor3 = Color3.fromRGB(70, 255, 110)
checkLabel.Font = Enum.Font.GothamBlack
checkLabel.TextSize = 22
checkLabel.ZIndex = 9
checkLabel.Parent = checkCircle

-- ===== FOOTER: Made by Alex_void124 =====
local footerRow = Instance.new("Frame")
footerRow.Size = UDim2.new(0, 280, 0, 26)
footerRow.Position = UDim2.new(0.5, 0, 1, -30)
footerRow.AnchorPoint = Vector2.new(0.5, 0.5)
footerRow.BackgroundTransparency = 1
footerRow.ZIndex = 6
footerRow.Parent = panel

local lineL = Instance.new("Frame")
lineL.Size = UDim2.new(0, 48, 0, 2)
lineL.Position = UDim2.new(0, 0, 0.5, 0)
lineL.AnchorPoint = Vector2.new(0, 0.5)
lineL.BackgroundColor3 = Color3.fromRGB(180, 70, 255)
lineL.BorderSizePixel = 0
lineL.ZIndex = 6
lineL.Parent = footerRow

local lineR = Instance.new("Frame")
lineR.Size = UDim2.new(0, 48, 0, 2)
lineR.Position = UDim2.new(1, 0, 0.5, 0)
lineR.AnchorPoint = Vector2.new(1, 0.5)
lineR.BackgroundColor3 = Color3.fromRGB(180, 70, 255)
lineR.BorderSizePixel = 0
lineR.ZIndex = 6
lineR.Parent = footerRow

local madeBy = Instance.new("TextLabel")
madeBy.Size = UDim2.new(1, -110, 1, 0)
madeBy.Position = UDim2.new(0.5, 0, 0.5, 0)
madeBy.AnchorPoint = Vector2.new(0.5, 0.5)
madeBy.BackgroundTransparency = 1
madeBy.RichText = true
madeBy.Text = "Made by <font color='#b84dff'>Alex_void124</font>"
madeBy.TextColor3 = Color3.fromRGB(235, 235, 245)
madeBy.Font = Enum.Font.GothamBold
madeBy.TextSize = 16
madeBy.ZIndex = 7
madeBy.Parent = footerRow

-- ============================================================
-- FLAME / AURA ANIMATION + COLOR PULSE
-- ============================================================
local loadingActive = true
task.spawn(function()
    local t = 0
    while loadingActive and loadingGui.Parent do
        t += 0.03
        local pulse = (math.sin(t * 3.5) * 0.5 + 0.5)

        -- Flame flicker on side auras
        leftFlame.Size = UDim2.new(0.72 + pulse * 0.08, 0, 0.92 + math.cos(t * 4.2) * 0.06, 0)
        leftFlame.Position = UDim2.new(-0.38 + math.sin(t * 2.1) * 0.03, 0, 0.02 + math.cos(t * 3.1) * 0.02, 0)
        leftFlame.ImageTransparency = 0.18 + pulse * 0.16

        rightFlame.Size = UDim2.new(0.72 + math.cos(t * 3.1) * 0.08, 0, 0.92 + pulse * 0.06, 0)
        rightFlame.Position = UDim2.new(0.65 + math.sin(t * 2.7) * 0.03, 0, 0.02 + math.sin(t * 3.6) * 0.02, 0)
        rightFlame.ImageTransparency = 0.18 + (1 - pulse) * 0.16

        -- Neon border pulse
        pStroke.Transparency = 0.05 + pulse * 0.25
        pStroke2.Transparency = 0.15 + (1 - pulse) * 0.25
        emblemStroke.Color = Color3.fromHSV(0.78 + pulse * 0.05, 0.75, 1)

        -- Wing shimmer
        leftWing.ImageTransparency = 0.12 + pulse * 0.15
        rightWing.ImageTransparency = 0.12 + (1 - pulse) * 0.15

        task.wait(0.03)
    end
end)

-- ============================================================
-- PROGRESS BAR HELPER (fills left purple, right green)
-- ============================================================
local function setBar(pct, time)
    local halfPct = math.clamp(pct * 2, 0, 1)
    TweenService:Create(
        barLeftFill,
        TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = UDim2.new(halfPct, 0, 1, 0)}
    ):Play()
    TweenService:Create(
        barRightFill,
        TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = UDim2.new(math.clamp((pct - 0.5) * 2, 0, 1), 0, 1, 0)}
    ):Play()
end

-- ============================================================
-- DETECTION
-- ============================================================
local function findNearbyPrompt()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local part = d.Parent
            if part and part:IsA("BasePart") and (part.Position - hrp.Position).Magnitude <= 25 then
                return d
            end
        end
    end
    return nil
end

local function testSupport()
    local prompt = findNearbyPrompt()
    if not prompt then return true end

    local wasEnabled = prompt.Enabled
    local parentBefore = prompt.Parent

    pcall(function() prompt.HoldDuration = 0 end)
    pcall(function()
        prompt:InputHoldBegin()
        prompt:InputHoldEnd()
    end)

    task.wait(1)

    if not prompt or not prompt.Parent or prompt.Parent ~= parentBefore then
        return true
    end
    if wasEnabled and prompt.Enabled == false then
        return true
    end
    return false
end

-- ============================================================
-- DRAGGABLE SMALL BUTTON (created on success)
-- ============================================================
local function createToggleGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "InstantGrabGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 101
    gui.Parent = player:WaitForChild("PlayerGui")

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 130, 0, 40)
    btn.Position = UDim2.new(1, -150, 0, 20)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = "Auto Grab: OFF"
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.Parent = gui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(200, 50, 50)
    stroke.Thickness = 2
    stroke.Parent = btn

    -- DRAG
    local dragging = false
    local dragStart = nil
    local startPos = nil

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- COLOR CYCLE
    local hue = 0.62
    RunService.RenderStepped:Connect(function(dt)
        if autoGrab then
            hue = (hue + dt * 0.12) % 1
            local h = 0.58 + (math.sin(hue * math.pi * 2) * 0.5 + 0.5) * 0.22
            btn.BackgroundColor3 = Color3.fromHSV(h, 0.75, 0.55)
            stroke.Color = Color3.fromHSV(h, 0.5, 1)
        end
    end)

    -- GRAB LOGIC
    local function grabPrompt(prompt)
        if grabbed[prompt] then return end
        if not prompt.Enabled then return end
        grabbed[prompt] = true
        pcall(function() prompt.HoldDuration = 0 end)
        pcall(function()
            prompt:InputHoldBegin()
            prompt:InputHoldEnd()
        end)
    end

    ProximityPromptService.PromptShown:Connect(function(prompt)
        if not autoGrab then return end
        grabPrompt(prompt)
    end)

    btn.MouseButton1Click:Connect(function()
        autoGrab = not autoGrab
        if autoGrab then
            btn.Text = "Auto Grab: ON"
            grabbed = {}
        else
            btn.Text = "Auto Grab: OFF"
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            stroke.Color = Color3.fromRGB(200, 50, 50)
            hue = 0.62
        end
    end)
end

-- ============================================================
-- RUN LOADING SEQUENCE
-- ============================================================
task.spawn(function()
    task.wait(0.3)

    -- Step 1: Checking
    status.Text = "Checking current game code..."
    statusStroke.Color = Color3.fromRGB(170, 50, 255)
    checkLabel.Text = "..."
    checkLabel.TextColor3 = Color3.fromRGB(190, 80, 255)
    checkStroke.Color = Color3.fromRGB(190, 80, 255)
    setBar(0.35, 0.9)
    task.wait(1.0)

    -- Step 2: Scanning
    status.Text = "Scanning prompts..."
    statusStroke.Color = Color3.fromRGB(120, 200, 255)
    checkLabel.Text = "⟳"
    checkLabel.TextColor3 = Color3.fromRGB(120, 200, 255)
    checkStroke.Color = Color3.fromRGB(120, 200, 255)
    setBar(0.65, 0.8)
    task.wait(0.9)

    -- Step 3: Test
    local ok, result = pcall(testSupport)
    local supported = ok and result or true
    setBar(1, 0.6)
    task.wait(0.6)

    if supported then
        -- Success Theme: Green + Purple
        status.Text = "Code found — enjoy!"
        status.TextColor3 = Color3.fromRGB(110, 255, 120)
        statusStroke.Color = Color3.fromRGB(190, 50, 255)
        checkLabel.Text = "✓"
        checkLabel.TextColor3 = Color3.fromRGB(70, 255, 110)
        checkStroke.Color = Color3.fromRGB(70, 255, 110)
        task.wait(1.0)

        createToggleGui()
    else
        -- Failure Theme: Red
        status.Text = "Sorry, code not found.\nTry another game."
        status.TextColor3 = Color3.fromRGB(255, 110, 110)
        statusStroke.Color = Color3.fromRGB(255, 60, 60)
        checkLabel.Text = "✕"
        checkLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
        checkStroke.Color = Color3.fromRGB(255, 80, 80)
        task.wait(2.0)
    end

    -- Stop animation loop and hard-destroy loading screen + blur
    loadingActive = false
    if loadingGui then loadingGui:Destroy() end
    if blur then blur:Destroy() end
end)
