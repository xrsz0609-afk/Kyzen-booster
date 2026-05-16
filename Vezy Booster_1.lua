-- ===============================================================
-- VEZY BOOSTER
-- Standalone FPS booster + sky effects + cleanup utility
-- Made By TooZe  |  discord.gg/vezyhub
-- ===============================================================

-- // [1] SERVICES //
local Players          = game:GetService("Players")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- Kill any existing instance of this UI before re-creating
pcall(function()
    local old = CoreGui:FindFirstChild("VezyBoosterGui")
    if old then old:Destroy() end
    local oldWm = CoreGui:FindFirstChild("VezyBoosterWatermark")
    if oldWm then oldWm:Destroy() end
end)

-- // [2] THEME //
local THEME = {
    BG       = Color3.fromRGB(10, 10, 14),
    HEADER   = Color3.fromRGB(6, 6, 10),
    CARD     = Color3.fromRGB(20, 20, 26),
    CARD2    = Color3.fromRGB(32, 32, 40),
    CYAN     = Color3.fromRGB(0, 200, 255),
    CYAN_DIM = Color3.fromRGB(0, 130, 175),
    TEXT     = Color3.fromRGB(245, 245, 248),
    DIM      = Color3.fromRGB(135, 140, 155),
    STROKE   = Color3.fromRGB(32, 32, 40),
    SW_OFF   = Color3.fromRGB(38, 40, 48),
    SW_OFF_S = Color3.fromRGB(40, 60, 90),
    SW_ON_S  = Color3.fromRGB(150, 220, 255),
    KNOB_OFF = Color3.fromRGB(100, 140, 180),
    WHITE    = Color3.fromRGB(255, 255, 255),
    RED      = Color3.fromRGB(230, 90, 90),
    GREEN_OK = Color3.fromRGB(120, 220, 150),
}

-- // [3] UTILITY //
local function tween(obj, time, props)
    return TweenService:Create(obj, TweenInfo.new(time), props)
end
local function make(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    return inst
end
local function corner(parent, r)
    make("UICorner", {CornerRadius = UDim.new(0, r or 8), Parent = parent})
end
local function stroke(parent, color, t, thick)
    return make("UIStroke", {Color = color or THEME.STROKE, Thickness = thick or 1, Transparency = t or 0.4, Parent = parent})
end

-- Drag handler
local function makeDraggable(handle, target)
    local dragging, dragStart, panelStart
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; panelStart = target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            target.Position = UDim2.new(panelStart.X.Scale, panelStart.X.Offset + d.X,
                                        panelStart.Y.Scale, panelStart.Y.Offset + d.Y)
        end
    end)
end

-- // [4] ROOT GUI //
local gui = make("ScreenGui", {
    Name = "VezyBoosterGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local PANEL_W, PANEL_H = 290, 540
local panel = make("Frame", {
    Parent = gui,
    Size = UDim2.new(0, PANEL_W, 0, PANEL_H),
    Position = UDim2.new(0.5, -PANEL_W/2, 0, 50),
    BackgroundColor3 = THEME.BG,
    BorderSizePixel = 0,
    Active = true,
})
corner(panel, 14)
stroke(panel, THEME.CYAN, 0.4, 1.2)

-- // [5] HEADER (logo + title + FPS + close) //
local header = make("Frame", {
    Parent = panel,
    Size = UDim2.new(1, 0, 0, 66),
    BackgroundColor3 = THEME.HEADER,
    BorderSizePixel = 0,
})
corner(header, 14)
make("Frame", {Parent = header, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = THEME.HEADER, BorderSizePixel = 0})

-- Logo (fills entire frame, no padding)
local logoBg = make("Frame", {
    Parent = header,
    Size = UDim2.new(0, 42, 0, 42),
    Position = UDim2.new(0, 12, 0.5, -21),
    BackgroundColor3 = THEME.CARD,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(logoBg, 8)
stroke(logoBg, THEME.CYAN, 0.4, 1)
make("ImageLabel", {
    Parent = logoBg,
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundTransparency = 1,
    Image = "rbxassetid://112080525137409",
    ScaleType = Enum.ScaleType.Crop,
})

-- Title
make("TextLabel", {
    Parent = header,
    Size = UDim2.new(1, -110, 0, 18),
    Position = UDim2.new(0, 62, 0, 12),
    BackgroundTransparency = 1,
    Text = "Vezy Booster",
    TextColor3 = THEME.TEXT,
    Font = Enum.Font.GothamBlack,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
})

-- FPS display
local fpsLbl = make("TextLabel", {
    Parent = header,
    Size = UDim2.new(1, -110, 0, 14),
    Position = UDim2.new(0, 62, 0, 32),
    BackgroundTransparency = 1,
    Text = "FPS: 60  |  discord.gg/vezyhub",
    TextColor3 = THEME.CYAN,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
})

-- Close button (red round)
local closeBtn = make("TextButton", {
    Parent = header,
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -36, 0.5, -13),
    BackgroundColor3 = THEME.RED,
    BorderSizePixel = 0,
    Text = "x",
    TextColor3 = THEME.WHITE,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
})
corner(closeBtn, 999)
closeBtn.MouseEnter:Connect(function() tween(closeBtn, 0.15, {BackgroundColor3 = Color3.fromRGB(255, 110, 110)}):Play() end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, 0.15, {BackgroundColor3 = THEME.RED}):Play() end)

-- Drag from header
makeDraggable(header, panel)

-- // [6] WATERMARK (corner FPS counter) //
local wmGui = make("ScreenGui", {
    Name = "VezyBoosterWatermark",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() wmGui.Parent = CoreGui end)
if not wmGui.Parent then wmGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local wmFrame = make("Frame", {
    Parent = wmGui,
    Size = UDim2.new(0, 320, 0, 26),
    Position = UDim2.new(1, -325, 0, 5),
    BackgroundColor3 = THEME.BG,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    Active = true,
})
corner(wmFrame, 8)
stroke(wmFrame, THEME.CYAN, 0.5, 1)
local wmLabel = make("TextLabel", {
    Parent = wmFrame,
    Size = UDim2.new(1, -16, 1, 0),
    Position = UDim2.new(0, 8, 0, 0),
    BackgroundTransparency = 1,
    Text = "VEZY  |  " .. LocalPlayer.Name .. "  |  FPS: 60  |  PING: 0ms",
    TextColor3 = THEME.CYAN,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Center,
})
makeDraggable(wmFrame, wmFrame)

-- Live FPS counter + Ping (updates both watermark + panel header)
local Stats = game:GetService("Stats")
local currentFps = 60
local currentPing = 0
local lastFpsUpdate = 0
RunService.RenderStepped:Connect(function(dt)
    local now = tick()
    if now - lastFpsUpdate >= 0.4 then
        currentFps = math.floor(1 / math.max(dt, 0.0001))
        -- Get ping from Network Stats
        pcall(function()
            local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
            if pingItem then
                currentPing = math.floor(pingItem:GetValue())
            end
        end)
        wmLabel.Text = "VEZY  |  " .. LocalPlayer.Name .. "  |  FPS: " .. currentFps .. "  |  PING: " .. currentPing .. "ms"
        if fpsLbl and fpsLbl.Parent then
            fpsLbl.Text = "FPS: " .. currentFps .. "  |  PING: " .. currentPing .. "ms"
        end
        lastFpsUpdate = now
    end
end)

-- // [7] SCROLLING CONTENT //
local scroll = make("ScrollingFrame", {
    Parent = panel,
    Size = UDim2.new(1, -12, 1, -78),
    Position = UDim2.new(0, 6, 0, 72),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = THEME.CYAN,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
})
local list = make("UIListLayout", {Parent = scroll, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
local pad = make("UIPadding", {Parent = scroll})
pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 12)
pad.PaddingLeft = UDim.new(0, 6); pad.PaddingRight = UDim.new(0, 6)

-- // [8] BUILDERS //
local _order = 0
local function nextOrder() _order = _order + 1; return _order end

local function sectionHeader(text)
    make("TextLabel", {
        Parent = scroll,
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = THEME.DIM,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = nextOrder(),
    })
end

local function spacer(h)
    make("Frame", {
        Parent = scroll,
        Size = UDim2.new(1, 0, 0, h or 4),
        BackgroundTransparency = 1,
        LayoutOrder = nextOrder(),
    })
end

-- Toggle row (returns setVisual fn so caller can sync state externally)
local function makeToggle(label, defaultOn, onChange)
    local row = make("Frame", {
        Parent = scroll,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = THEME.CARD,
        BorderSizePixel = 0,
        LayoutOrder = nextOrder(),
    })
    corner(row, 8)
    local rSt = stroke(row, THEME.STROKE, 0.3, 1)

    local lbl = make("TextLabel", {
        Parent = row,
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = THEME.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    -- Switch background
    local swBg = make("Frame", {
        Parent = row,
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -48, 0.5, -10),
        BackgroundColor3 = defaultOn and THEME.CYAN or THEME.SW_OFF,
        BorderSizePixel = 0,
    })
    corner(swBg, 999)
    local swSt = stroke(swBg, defaultOn and THEME.SW_ON_S or THEME.SW_OFF_S, 0, 1)

    local knob = make("Frame", {
        Parent = swBg,
        Size = UDim2.new(0, 14, 0, 14),
        Position = defaultOn and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = defaultOn and THEME.WHITE or THEME.KNOB_OFF,
        BorderSizePixel = 0,
    })
    corner(knob, 999)

    local isOn = defaultOn or false
    local function setV(on, fire)
        isOn = on
        tween(swBg, 0.2, {BackgroundColor3 = on and THEME.CYAN or THEME.SW_OFF}):Play()
        tween(swSt, 0.2, {Color = on and THEME.SW_ON_S or THEME.SW_OFF_S}):Play()
        tween(knob, 0.2, {
            Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = on and THEME.WHITE or THEME.KNOB_OFF,
        }):Play()
        if fire and onChange then pcall(onChange, on) end
    end

    local clk = make("TextButton", {
        Parent = row,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    })
    clk.MouseEnter:Connect(function()
        tween(row, 0.15, {BackgroundColor3 = THEME.CARD2}):Play()
        tween(rSt, 0.15, {Transparency = 0.1}):Play()
    end)
    clk.MouseLeave:Connect(function()
        tween(row, 0.15, {BackgroundColor3 = THEME.CARD}):Play()
        tween(rSt, 0.15, {Transparency = 0.3}):Play()
    end)
    clk.MouseButton1Click:Connect(function() setV(not isOn, true) end)

    return setV, function() return isOn end
end

-- Action button (one-shot)
local function makeAction(label, onClick)
    local btn = make("TextButton", {
        Parent = scroll,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = THEME.CARD,
        BorderSizePixel = 0,
        Text = label,
        TextColor3 = THEME.TEXT,
        Font = Enum.Font.GothamBlack,
        TextSize = 12,
        AutoButtonColor = false,
        LayoutOrder = nextOrder(),
    })
    corner(btn, 8)
    local bSt = stroke(btn, THEME.CYAN, 0.5, 1)
    btn.MouseEnter:Connect(function()
        tween(btn, 0.15, {BackgroundColor3 = THEME.CARD2}):Play()
        tween(bSt, 0.15, {Transparency = 0.1}):Play()
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, 0.15, {BackgroundColor3 = THEME.CARD}):Play()
        tween(bSt, 0.15, {Transparency = 0.5}):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        local orig = btn.Text
        pcall(onClick)
        tween(btn, 0.1, {BackgroundColor3 = THEME.CYAN}):Play()
        btn.Text = "DONE!"; btn.TextColor3 = Color3.fromRGB(0, 0, 0)
        task.delay(1.0, function()
            if btn.Parent then
                tween(btn, 0.3, {BackgroundColor3 = THEME.CARD}):Play()
                btn.Text = orig; btn.TextColor3 = THEME.TEXT
            end
        end)
    end)
end

-- Sky color button (selectable - cyan when active, dim when off)
local skyBtns = {}
local activeSky = nil

local function makeSkyBtn(label, kind, applyFn)
    local btn = make("TextButton", {
        Parent = scroll,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = THEME.CARD,
        BorderSizePixel = 0,
        Text = label,
        TextColor3 = THEME.TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        LayoutOrder = nextOrder(),
    })
    corner(btn, 8)
    local bSt = stroke(btn, THEME.STROKE, 0.3, 1)
    skyBtns[kind] = {btn = btn, stroke = bSt}

    local function setActive(on)
        if on then
            tween(btn, 0.15, {BackgroundColor3 = THEME.CYAN, TextColor3 = Color3.fromRGB(0,0,0)}):Play()
            tween(bSt, 0.15, {Color = THEME.CYAN, Transparency = 0}):Play()
        else
            tween(btn, 0.15, {BackgroundColor3 = THEME.CARD, TextColor3 = THEME.TEXT}):Play()
            tween(bSt, 0.15, {Color = THEME.STROKE, Transparency = 0.3}):Play()
        end
    end
    skyBtns[kind].setActive = setActive

    btn.MouseEnter:Connect(function()
        if activeSky ~= kind then tween(btn, 0.15, {BackgroundColor3 = THEME.CARD2}):Play() end
    end)
    btn.MouseLeave:Connect(function()
        if activeSky ~= kind then tween(btn, 0.15, {BackgroundColor3 = THEME.CARD}):Play() end
    end)
    btn.MouseButton1Click:Connect(function()
        if activeSky == kind then
            -- Toggle off → restore defaults
            applyFn(nil)
            for k, ref in pairs(skyBtns) do ref.setActive(false) end
            activeSky = nil
        else
            applyFn(kind)
            for k, ref in pairs(skyBtns) do ref.setActive(k == kind) end
            activeSky = kind
        end
    end)
end

-- // [9] LIGHTING STATE (for restore) //
local origLighting = {
    Ambient = Lighting.Ambient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogColor = Lighting.FogColor,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    GlobalShadows = Lighting.GlobalShadows,
    Technology = Lighting.Technology,
    EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
    EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
}
local activeColorCorr = nil

local function clearColorCorr()
    if activeColorCorr then
        pcall(function() activeColorCorr:Destroy() end)
        activeColorCorr = nil
    end
end

local function restoreLighting()
    clearColorCorr()
    pcall(function()
        Lighting.Ambient    = origLighting.Ambient
        Lighting.Brightness = origLighting.Brightness
        Lighting.ClockTime  = origLighting.ClockTime
        Lighting.FogColor   = origLighting.FogColor
    end)
end

-- =====================================================
-- POWERFUL ANTI-LAG ENGINE (ported from main Vezy Hub)
-- Two-tier system: Anti-Lag (clean) + Ultra Mode (extreme)
-- =====================================================
local _antiLagDescConn = nil
local _antiLagActive = false
local _ultraModeActive = false

-- Core anti-lag application
local function applyAntiLag(ultra)
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e10
        Lighting.Brightness = 1
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
    end)
    -- Disable post-processing effects
    for _, e in pairs(Lighting:GetChildren()) do
        if e:IsA("BlurEffect") or e:IsA("SunRaysEffect")
           or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
            pcall(function() e.Enabled = false end)
        end
    end
    -- Strip materials/decals/textures from world
    for _, obj in pairs(Workspace:GetDescendants()) do
        pcall(function()
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.Plastic
                obj.Reflectance = 0
                if ultra then obj.CastShadow = false end
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                if ultra then obj:Destroy() else obj.Transparency = 1 end
            elseif ultra and (obj:IsA("ParticleEmitter") or obj:IsA("Trail")
                              or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke")
                              or obj:IsA("Sparkles")) then
                obj.Enabled = false
            end
        end)
    end
    if ultra then
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    end
end

local function enableAntiLag()
    _antiLagActive = true
    applyAntiLag(false)
    if _antiLagDescConn then _antiLagDescConn:Disconnect() end
    _antiLagDescConn = Workspace.DescendantAdded:Connect(function(obj)
        if not _antiLagActive then return end
        pcall(function()
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.Plastic
                obj.Reflectance = 0
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 1
            end
        end)
    end)
end

local function disableAntiLag()
    _antiLagActive = false
    if _antiLagDescConn then _antiLagDescConn:Disconnect(); _antiLagDescConn = nil end
end

local function enableUltraMode()
    _ultraModeActive = true
    applyAntiLag(true)
end

local function disableUltraMode()
    _ultraModeActive = false
    -- Note: Ultra Mode destroys textures/decals - can't fully undo
end

-- =====================================================
-- NO CAMERA COLLISION (camera passes through walls)
-- =====================================================
local noCamCollisionEnabled = false
local noCamCollisionConn = nil
local noCamParts = {}

local function enableNoCameraCollision()
    noCamCollisionEnabled = true
    if noCamCollisionConn then noCamCollisionConn:Disconnect() end
    noCamCollisionConn = RunService.RenderStepped:Connect(function()
        if not noCamCollisionEnabled then return end
        local ch = LocalPlayer.Character; if not ch then return end
        local cam = Workspace.CurrentCamera; if not cam then return end
        local hrp = ch:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local camPos = cam.CFrame.Position
        local charPos = hrp.Position + Vector3.new(0, 1.5, 0)
        local toChar = charPos - camPos
        local dist = toChar.Magnitude
        if dist < 0.3 then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {ch}
        params.IgnoreWater = true
        local hit = {}
        local origin = camPos; local remaining = toChar
        for _ = 1, 12 do
            if remaining.Magnitude < 0.2 then break end
            local res = Workspace:Raycast(origin, remaining, params)
            if not res then break end
            local p = res.Instance
            if p and p:IsA("BasePart") and not p:IsDescendantOf(ch) then
                hit[p] = true
                if noCamParts[p] == nil then noCamParts[p] = p.LocalTransparencyModifier end
                p.LocalTransparencyModifier = 1
            end
            origin = res.Position + remaining.Unit * 0.02
            remaining = charPos - origin
        end
        for p, orig in pairs(noCamParts) do
            if not hit[p] then
                pcall(function() if p and p.Parent then p.LocalTransparencyModifier = orig end end)
                noCamParts[p] = nil
            end
        end
    end)
end

local function disableNoCameraCollision()
    noCamCollisionEnabled = false
    if noCamCollisionConn then noCamCollisionConn:Disconnect(); noCamCollisionConn = nil end
    for p, orig in pairs(noCamParts) do
        pcall(function() if p and p.Parent then p.LocalTransparencyModifier = orig end end)
    end
    noCamParts = {}
end

-- =====================================================
-- STRETCH REZ (CFrame stretch + FOV 120)
-- =====================================================
local stretchRezEnabled = false
local stretchRezConn = nil
local stretchFovConn = nil

local function enableStretchRez()
    stretchRezEnabled = true
    local cam = Workspace.CurrentCamera; if not cam then return end
    if stretchRezConn then stretchRezConn:Disconnect(); stretchRezConn = nil end
    if stretchFovConn then stretchFovConn:Disconnect(); stretchFovConn = nil end
    stretchFovConn = RunService.RenderStepped:Connect(function()
        if not stretchRezEnabled then
            if stretchFovConn then stretchFovConn:Disconnect(); stretchFovConn = nil end
            return
        end
        if cam then cam.FieldOfView = 120 end
    end)
    stretchRezConn = RunService.RenderStepped:Connect(function()
        if not stretchRezEnabled then
            stretchRezConn:Disconnect(); stretchRezConn = nil; return
        end
        if cam then
            cam.CFrame = cam.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, 0.7, 0, 0, 0, 1)
        end
    end)
end

local function disableStretchRez()
    stretchRezEnabled = false
    if stretchRezConn then stretchRezConn:Disconnect(); stretchRezConn = nil end
    if stretchFovConn then stretchFovConn:Disconnect(); stretchFovConn = nil end
    pcall(function() Workspace.CurrentCamera.FieldOfView = 70 end)
end

-- =====================================================
-- REMOVE ACCESSORIES (hats/accessories from your character)
-- =====================================================
local removeAccessoriesEnabled = false
local removeAccConn = nil
local removedAccessories = {}

local function removeAccessoriesNow()
    if not removeAccessoriesEnabled then return end
    local char = LocalPlayer.Character; if not char then return end
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("Accessory") or obj:IsA("Hat") then
            if not removedAccessories[obj] then
                removedAccessories[obj] = true
                pcall(function() obj:Destroy() end)
            end
        end
    end
end

local function enableRemoveAccessories()
    removeAccessoriesEnabled = true
    removeAccessoriesNow()
    if not removeAccConn then
        removeAccConn = LocalPlayer.CharacterAdded:Connect(function()
            task.wait(0.5)
            if removeAccessoriesEnabled then removeAccessoriesNow() end
        end)
    end
end

local function disableRemoveAccessories()
    removeAccessoriesEnabled = false
    if removeAccConn then removeAccConn:Disconnect(); removeAccConn = nil end
    removedAccessories = {}
end

local function applySky(kind)
    if kind == nil then
        restoreLighting()
        return
    end
    clearColorCorr()
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Parent = Lighting
    activeColorCorr = cc
    if kind == "blue" then
        Lighting.Ambient = Color3.fromRGB(30, 60, 120)
        Lighting.FogColor = Color3.fromRGB(40, 80, 160)
        cc.TintColor = Color3.fromRGB(140, 180, 255); cc.Saturation = 0.4; cc.Contrast = 0.1
    elseif kind == "red" then
        Lighting.Ambient = Color3.fromRGB(120, 30, 30)
        Lighting.FogColor = Color3.fromRGB(160, 40, 40)
        cc.TintColor = Color3.fromRGB(255, 140, 140); cc.Saturation = 0.5; cc.Contrast = 0.15
    elseif kind == "pink" then
        Lighting.Ambient = Color3.fromRGB(120, 50, 100)
        Lighting.FogColor = Color3.fromRGB(220, 100, 180)
        cc.TintColor = Color3.fromRGB(255, 180, 220); cc.Saturation = 0.5; cc.Contrast = 0.1
    elseif kind == "purple" then
        Lighting.Ambient = Color3.fromRGB(60, 30, 90)
        Lighting.FogColor = Color3.fromRGB(80, 40, 120)
        cc.TintColor = Color3.fromRGB(180, 140, 255); cc.Saturation = 0.6; cc.Contrast = 0.15
    elseif kind == "green" then
        Lighting.Ambient = Color3.fromRGB(40, 100, 60)
        Lighting.FogColor = Color3.fromRGB(50, 140, 80)
        cc.TintColor = Color3.fromRGB(160, 255, 180); cc.Saturation = 0.5; cc.Contrast = 0.1
    elseif kind == "orange" then
        Lighting.Ambient = Color3.fromRGB(130, 70, 20)
        Lighting.FogColor = Color3.fromRGB(220, 120, 40)
        cc.TintColor = Color3.fromRGB(255, 180, 100); cc.Saturation = 0.55; cc.Contrast = 0.1
    elseif kind == "night" then
        Lighting.ClockTime = 0; Lighting.Brightness = 0.2
        Lighting.Ambient = Color3.fromRGB(20, 20, 35)
        cc.TintColor = Color3.fromRGB(180, 180, 220); cc.Saturation = -0.2; cc.Contrast = 0.1
    elseif kind == "day" then
        Lighting.ClockTime = 14; Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(140, 140, 140)
        cc.TintColor = Color3.fromRGB(255, 255, 255); cc.Saturation = 0.1; cc.Contrast = 0
    end
end

-- // [10] BUILD UI //

-- === PERFORMANCE SECTION (powerful anti-lag from main Vezy Hub) ===
sectionHeader("PERFORMANCE")

makeToggle("Anti-Lag (recommended)", false, function(on)
    if on then enableAntiLag() else disableAntiLag() end
end)

makeToggle("Ultra Mode (extreme)", false, function(on)
    if on then enableUltraMode() else disableUltraMode() end
end)

makeToggle("No Cam Collision", false, function(on)
    if on then enableNoCameraCollision() else disableNoCameraCollision() end
end)

makeToggle("Remove Accessories", false, function(on)
    if on then enableRemoveAccessories() else disableRemoveAccessories() end
end)

makeToggle("Stretch Rez (FOV 120)", false, function(on)
    if on then enableStretchRez() else disableStretchRez() end
end)

makeToggle("FPS Booster (lighting)", false, function(on)
    pcall(function()
        if on then
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9000000000
            Lighting.Technology = Enum.Technology.Legacy
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
        else
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
            Lighting.GlobalShadows = origLighting.GlobalShadows
            Lighting.FogEnd = origLighting.FogEnd
            Lighting.Technology = origLighting.Technology
            Lighting.EnvironmentDiffuseScale = origLighting.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = origLighting.EnvironmentSpecularScale
        end
    end)
end)

makeAction("CLEAN PARTICLES & LIGHTS", function()
    local removed = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
           or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles")
           or obj:IsA("Explosion")
           or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
            pcall(function() obj:Destroy() end)
            removed = removed + 1
        end
    end
    print("[Vezy Booster] Cleaned " .. removed .. " effects/lights")
end)

spacer(4)

-- === SKY MODES SECTION ===
sectionHeader("SKY COLOR")

makeSkyBtn("Blue Sky", "blue", applySky)
makeSkyBtn("Red Sky", "red", applySky)
makeSkyBtn("Pink Sky", "pink", applySky)
makeSkyBtn("Purple Sky", "purple", applySky)
makeSkyBtn("Green Sky", "green", applySky)
makeSkyBtn("Orange Sky", "orange", applySky)
makeSkyBtn("Night Mode", "night", applySky)
makeSkyBtn("Day Mode", "day", applySky)

spacer(4)

-- === RESET ===
sectionHeader("RESET")

makeAction("RESTORE DEFAULT LIGHTING", function()
    restoreLighting()
    for k, ref in pairs(skyBtns) do ref.setActive(false) end
    activeSky = nil
end)

-- // [11] CLOSE LOGIC //
local minimized = false
local reopenBtn

local function hidePanel()
    panel.Visible = false
    if not reopenBtn then
        reopenBtn = make("TextButton", {
            Parent = gui,
            Size = UDim2.new(0, 170, 0, 36),
            Position = UDim2.new(0.5, -85, 0, 8),
            BackgroundColor3 = THEME.BG,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 200,
        })
        corner(reopenBtn, 999)
        stroke(reopenBtn, THEME.CYAN, 0.3, 1.2)
        local rpLogoBg = make("Frame", {
            Parent = reopenBtn,
            Size = UDim2.new(0, 26, 0, 26),
            Position = UDim2.new(0, 5, 0.5, -13),
            BackgroundColor3 = THEME.CARD,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        })
        corner(rpLogoBg, 999)
        stroke(rpLogoBg, THEME.CYAN, 0.5, 1)
        make("ImageLabel", {
            Parent = rpLogoBg,
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://112080525137409",
            ScaleType = Enum.ScaleType.Crop,
        })
        make("TextLabel", {
            Parent = reopenBtn,
            Size = UDim2.new(1, -36, 1, 0),
            Position = UDim2.new(0, 34, 0, 0),
            BackgroundTransparency = 1,
            Text = "VEZY BOOSTER",
            TextColor3 = THEME.WHITE,
            Font = Enum.Font.GothamBlack,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        reopenBtn.MouseButton1Click:Connect(function()
            panel.Visible = true
            if reopenBtn then reopenBtn:Destroy(); reopenBtn = nil end
        end)
    end
    reopenBtn.Visible = true
end

closeBtn.MouseButton1Click:Connect(hidePanel)

-- // [12] DONE //
print("[Vezy Booster] Loaded  |  discord.gg/vezyhub")
