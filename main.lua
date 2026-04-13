-- // Fuse Luck | Steal a Brainrot
-- // LocalScript — place inside StarterPlayerScripts or StarterCharacterScripts

local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ─────────────────────────────────────────────
--  SETTINGS
-- ─────────────────────────────────────────────
local CONFIG = {
    LuckMultiplier  = 5,      -- how many times the roll is boosted
    LuckDuration    = 10,     -- seconds luck stays active
    LuckCooldown    = 30,     -- seconds before luck can be used again
}

-- ─────────────────────────────────────────────
--  STATE
-- ─────────────────────────────────────────────
local luckActive   = false
local luckOnCD     = false
local luckTimer    = 0
local luckCDTimer  = 0

-- ─────────────────────────────────────────────
--  SCREEN GUI
-- ─────────────────────────────────────────────
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name            = "FuseLuckGui"
ScreenGui.ResetOnSpawn    = false
ScreenGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent          = PlayerGui

-- ─────────────────────────────────────────────
--  OPEN BUTTON  (always visible)
-- ─────────────────────────────────────────────
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name              = "OpenButton"
OpenBtn.Size              = UDim2.new(0, 110, 0, 36)
OpenBtn.Position          = UDim2.new(0, 16, 0.5, -18)
OpenBtn.BackgroundColor3  = Color3.fromRGB(212, 175, 55)   -- gold
OpenBtn.BorderSizePixel   = 0
OpenBtn.Text              = "✦ Fuse Luck"
OpenBtn.TextColor3        = Color3.fromRGB(255, 255, 255)
OpenBtn.TextSize          = 15
OpenBtn.Font              = Enum.Font.GothamBold
OpenBtn.ZIndex            = 10
OpenBtn.Parent            = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 8)
OpenCorner.Parent       = OpenBtn

local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color     = Color3.fromRGB(255, 235, 130)
OpenStroke.Thickness = 1.5
OpenStroke.Parent    = OpenBtn

-- ─────────────────────────────────────────────
--  MAIN FRAME
-- ─────────────────────────────────────────────
local MainFrame = Instance.new("Frame")
MainFrame.Name             = "MainFrame"
MainFrame.Size             = UDim2.new(0, 260, 0, 200)
MainFrame.Position         = UDim2.new(0.5, -130, 0.5, -100)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 14, 6)
MainFrame.BorderSizePixel  = 0
MainFrame.Visible          = false
MainFrame.ZIndex           = 5
MainFrame.Parent           = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent       = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color     = Color3.fromRGB(212, 175, 55)
MainStroke.Thickness = 2
MainStroke.Parent    = MainFrame

-- gold gradient bar at top
local TopBar = Instance.new("Frame")
TopBar.Name             = "TopBar"
TopBar.Size             = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
TopBar.BorderSizePixel  = 0
TopBar.ZIndex           = 6
TopBar.Parent           = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent       = TopBar

-- cover bottom-left/right corners of TopBar so they look flat
local TopCoverBottom = Instance.new("Frame")
TopCoverBottom.Size             = UDim2.new(1, 0, 0, 12)
TopCoverBottom.Position         = UDim2.new(0, 0, 1, -12)
TopCoverBottom.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
TopCoverBottom.BorderSizePixel  = 0
TopCoverBottom.ZIndex           = 6
TopCoverBottom.Parent           = TopBar

-- title label
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name            = "Title"
TitleLabel.Size            = UDim2.new(1, -50, 1, 0)
TitleLabel.Position        = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text            = "✦  Fuse Luck"
TitleLabel.TextColor3      = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize        = 16
TitleLabel.Font            = Enum.Font.GothamBold
TitleLabel.TextXAlignment  = Enum.TextXAlignment.Left
TitleLabel.ZIndex          = 7
TitleLabel.Parent          = TopBar

-- close button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name              = "CloseButton"
CloseBtn.Size              = UDim2.new(0, 28, 0, 28)
CloseBtn.Position          = UDim2.new(1, -34, 0, 6)
CloseBtn.BackgroundColor3  = Color3.fromRGB(255, 255, 255)
CloseBtn.BorderSizePixel   = 0
CloseBtn.Text              = "✕"
CloseBtn.TextColor3        = Color3.fromRGB(180, 130, 10)
CloseBtn.TextSize          = 14
CloseBtn.Font              = Enum.Font.GothamBold
CloseBtn.ZIndex            = 8
CloseBtn.Parent            = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1, 0)
CloseCorner.Parent       = CloseBtn

-- ─────────────────────────────────────────────
--  CONTENT  (below TopBar)
-- ─────────────────────────────────────────────
local Content = Instance.new("Frame")
Content.Name             = "Content"
Content.Size             = UDim2.new(1, -24, 1, -52)
Content.Position         = UDim2.new(0, 12, 0, 48)
Content.BackgroundTransparency = 1
Content.ZIndex           = 6
Content.Parent           = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.SortOrder    = Enum.SortOrder.LayoutOrder
UIList.Padding      = UDim.new(0, 10)
UIList.Parent       = Content

-- Status label
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name               = "StatusLabel"
StatusLabel.Size               = UDim2.new(1, 0, 0, 22)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text               = "Luck:  Inactive"
StatusLabel.TextColor3         = Color3.fromRGB(200, 200, 200)
StatusLabel.TextSize           = 13
StatusLabel.Font               = Enum.Font.Gotham
StatusLabel.TextXAlignment     = Enum.TextXAlignment.Left
StatusLabel.LayoutOrder        = 1
StatusLabel.ZIndex             = 7
StatusLabel.Parent             = Content

-- Timer label
local TimerLabel = Instance.new("TextLabel")
TimerLabel.Name               = "TimerLabel"
TimerLabel.Size               = UDim2.new(1, 0, 0, 18)
TimerLabel.BackgroundTransparency = 1
TimerLabel.Text               = ""
TimerLabel.TextColor3         = Color3.fromRGB(212, 175, 55)
TimerLabel.TextSize           = 12
TimerLabel.Font               = Enum.Font.Gotham
TimerLabel.TextXAlignment     = Enum.TextXAlignment.Left
TimerLabel.LayoutOrder        = 2
TimerLabel.ZIndex             = 7
TimerLabel.Parent             = Content

-- Luck Button
local LuckBtn = Instance.new("TextButton")
LuckBtn.Name              = "LuckButton"
LuckBtn.Size              = UDim2.new(1, 0, 0, 44)
LuckBtn.BackgroundColor3  = Color3.fromRGB(212, 175, 55)
LuckBtn.BorderSizePixel   = 0
LuckBtn.Text              = "⚡  Activate Luck"
LuckBtn.TextColor3        = Color3.fromRGB(255, 255, 255)
LuckBtn.TextSize          = 15
LuckBtn.Font              = Enum.Font.GothamBold
LuckBtn.LayoutOrder       = 3
LuckBtn.ZIndex            = 7
LuckBtn.Parent            = Content

local LuckCorner = Instance.new("UICorner")
LuckCorner.CornerRadius = UDim.new(0, 8)
LuckCorner.Parent       = LuckBtn

local LuckStroke = Instance.new("UIStroke")
LuckStroke.Color     = Color3.fromRGB(255, 235, 130)
LuckStroke.Thickness = 1.5
LuckStroke.Parent    = LuckBtn

-- Info label
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Name               = "InfoLabel"
InfoLabel.Size               = UDim2.new(1, 0, 0, 30)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text               = string.format("Boosts luck ×%d for %ds  |  Cooldown: %ds",
                                    CONFIG.LuckMultiplier, CONFIG.LuckDuration, CONFIG.LuckCooldown)
InfoLabel.TextColor3         = Color3.fromRGB(130, 130, 130)
InfoLabel.TextSize           = 11
InfoLabel.Font               = Enum.Font.Gotham
InfoLabel.TextXAlignment     = Enum.TextXAlignment.Left
InfoLabel.TextWrapped        = true
InfoLabel.LayoutOrder        = 4
InfoLabel.ZIndex             = 7
InfoLabel.Parent             = Content

-- ─────────────────────────────────────────────
--  DRAG  (TopBar)
-- ─────────────────────────────────────────────
do
    local dragging, dragInput, dragStart, startPos

    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = input.Position
            startPos  = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    TopBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ─────────────────────────────────────────────
--  HELPERS
-- ─────────────────────────────────────────────
local function tweenColor(obj, prop, target, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.25), {[prop] = target}):Play()
end

local function setLuckButtonReady()
    LuckBtn.Text            = "⚡  Activate Luck"
    LuckBtn.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
    LuckBtn.Active          = true
    LuckBtn.AutoButtonColor = true
end

local function setLuckButtonActive()
    LuckBtn.Text            = "✦  Luck Active!"
    LuckBtn.BackgroundColor3 = Color3.fromRGB(255, 210, 60)
    LuckBtn.Active          = false
    LuckBtn.AutoButtonColor = false
end

local function setLuckButtonCooldown()
    LuckBtn.Text            = "⏳  Cooldown…"
    LuckBtn.BackgroundColor3 = Color3.fromRGB(80, 65, 20)
    LuckBtn.Active          = false
    LuckBtn.AutoButtonColor = false
end

-- ─────────────────────────────────────────────
--  LUCK LOGIC
-- ─────────────────────────────────────────────
--[[
    "Fuse Luck" works by temporarily boosting the game's
    luck/rarity rolls.  Steal a Brainrot stores luck values
    inside the player's leaderstats or a RemoteEvent/Function.
    The snippet below is the recommended approach:

    1.  If the game exposes a "Luck" IntValue in leaderstats,
        we bump it by CONFIG.LuckMultiplier and restore it after.
    2.  Fallback: fire any RemoteEvent named "BoostLuck" if present.

    Adjust the paths below to match the live game's structure.
]]

local function tryBoostLuck()
    -- Attempt 1 – leaderstats IntValue
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        local luckStat = ls:FindFirstChild("Luck")
        if luckStat and luckStat:IsA("NumberValue") then
            local original = luckStat.Value
            luckStat.Value = original * CONFIG.LuckMultiplier

            task.delay(CONFIG.LuckDuration, function()
                if luckStat and luckStat.Parent then
                    luckStat.Value = original
                end
            end)
            return true
        end
    end

    -- Attempt 2 – RemoteEvent
    local re = game:GetService("ReplicatedStorage"):FindFirstChild("BoostLuck", true)
    if re and re:IsA("RemoteEvent") then
        re:FireServer(CONFIG.LuckMultiplier, CONFIG.LuckDuration)
        return true
    end

    return false   -- no known hook found (GUI still shows timer)
end

-- ─────────────────────────────────────────────
--  LUCK BUTTON  CLICK
-- ─────────────────────────────────────────────
LuckBtn.MouseButton1Click:Connect(function()
    if luckActive or luckOnCD then return end

    luckActive  = true
    luckTimer   = CONFIG.LuckDuration

    setLuckButtonActive()
    StatusLabel.Text       = "Luck:  ✦ ACTIVE"
    StatusLabel.TextColor3 = Color3.fromRGB(255, 215, 0)

    tryBoostLuck()

    -- count down duration
    task.spawn(function()
        while luckTimer > 0 do
            task.wait(1)
            luckTimer -= 1
            TimerLabel.Text = string.format("Active for  %ds…", luckTimer)
        end

        luckActive  = false
        luckOnCD    = true
        luckCDTimer = CONFIG.LuckCooldown

        StatusLabel.Text       = "Luck:  Cooldown"
        StatusLabel.TextColor3 = Color3.fromRGB(200, 165, 40)
        TimerLabel.Text        = ""
        setLuckButtonCooldown()

        -- count down cooldown
        while luckCDTimer > 0 do
            task.wait(1)
            luckCDTimer -= 1
            LuckBtn.Text = string.format("⏳  Cooldown  %ds", luckCDTimer)
        end

        luckOnCD = false
        StatusLabel.Text       = "Luck:  Inactive"
        StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        TimerLabel.Text        = ""
        setLuckButtonReady()
    end)
end)

-- hover glow on luck button
LuckBtn.MouseEnter:Connect(function()
    if not luckActive and not luckOnCD then
        tweenColor(LuckBtn, "BackgroundColor3", Color3.fromRGB(240, 200, 70))
    end
end)
LuckBtn.MouseLeave:Connect(function()
    if not luckActive and not luckOnCD then
        tweenColor(LuckBtn, "BackgroundColor3", Color3.fromRGB(212, 175, 55))
    end
end)

-- ─────────────────────────────────────────────
--  OPEN / CLOSE
-- ─────────────────────────────────────────────
local guiOpen = false

local function openGui()
    guiOpen = true
    MainFrame.Visible = true
    MainFrame:TweenPosition(
        UDim2.new(0.5, -130, 0.5, -100),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Back,
        0.35, true
    )
    OpenBtn.Visible = false
end

local function closeGui()
    guiOpen = false
    MainFrame:TweenPosition(
        UDim2.new(0.5, -130, 0.5, 300),
        Enum.EasingDirection.In,
        Enum.EasingStyle.Quad,
        0.25, true, function()
            MainFrame.Visible = false
            OpenBtn.Visible   = true
        end
    )
end

OpenBtn.MouseButton1Click:Connect(openGui)
CloseBtn.MouseButton1Click:Connect(closeGui)

-- hover on open button
OpenBtn.MouseEnter:Connect(function()
    tweenColor(OpenBtn, "BackgroundColor3", Color3.fromRGB(240, 200, 70))
end)
OpenBtn.MouseLeave:Connect(function()
    tweenColor(OpenBtn, "BackgroundColor3", Color3.fromRGB(212, 175, 55))
end)

-- ─────────────────────────────────────────────
--  INIT
-- ─────────────────────────────────────────────
setLuckButtonReady()
print("[FuseLuck] Loaded ✦")
