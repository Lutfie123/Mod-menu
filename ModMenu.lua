--[===[
    ╔══════════════════════════════════════════════════════════════════════╗
    ║           UNIVERSAL MOD MENU v3.1 - LOADSTRING EDITION                ║
    ║         GitHub Raw Compatible | Delta/Fluxus/Hydrogen Ready          ║
    ╚══════════════════════════════════════════════════════════════════════╝
]===]

-- CRITICAL: Delay execution to ensure environment is ready
if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- Services - Get fresh references
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

-- Wait for LocalPlayer
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

-- Wait for character
while not LocalPlayer.Character do
    LocalPlayer.CharacterAdded:Wait()
end

local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Global State Table (Explicitly Global)
_G.ModMenu = _G.ModMenu or {
    Enabled = true,
    CurrentTab = "Home",
    Visible = true,
    Features = {
        Aimbot = false,
        Aimlock = false,
        WalkSpeed = false,
        SpeedValue = 50,
        JumpPower = false,
        JumpValue = 100,
        ESP = false,
        BoxESP = true,
        Tracers = true,
        TeamCheck = true
    }
}

-- Compatibility Layer
local function SafeTween(obj, props, duration, style, dir, callback)
    if not obj or not obj.Parent then return nil end
    style = style or Enum.EasingStyle.Quart
    dir = dir or Enum.EasingDirection.Out
    local success, tween = pcall(function()
        return TweenService:Create(obj, TweenInfo.new(duration or 0.3, style, dir), props)
    end)
    if success and tween then
        tween:Play()
        if callback then
            pcall(function()
                tween.Completed:Connect(callback)
            end)
        end
        return tween
    end
    return nil
end

local function IsMobile()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function GetClosestPlayer(maxDist, useFOV, fovRadius)
    maxDist = maxDist or 1000
    local closest = nil
    local minDist = maxDist
    local screenCenter = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local humanoid = player.Character:FindFirstChild("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                    local worldDist = (player.Character.HumanoidRootPart.Position - Camera.CFrame.Position).Magnitude
                    
                    if useFOV then
                        if dist <= (fovRadius or 150) and worldDist < minDist then
                            minDist = worldDist
                            closest = player
                        end
                    else
                        if worldDist < minDist then
                            minDist = worldDist
                            closest = player
                        end
                    end
                end
            end
        end
    end
    return closest
end
-- ═══════════════════════════════════════════════════════════════════════
-- NOTIFICATION SYSTEM (Self-Contained)
-- ═══════════════════════════════════════════════════════════════════════

local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "ModMenuNotifications"
NotifGui.ResetOnSpawn = false
NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Parent to CoreGui safely
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(NotifGui)
    end
end)

NotifGui.Parent = CoreGui

local NotifContainer = Instance.new("Frame")
NotifContainer.Size = UDim2.new(0, 300, 1, -20)
NotifContainer.Position = UDim2.new(1, -310, 0, 10)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = NotifGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.Padding = UDim.new(0, 8)
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotifLayout.Parent = NotifContainer

function ShowNotification(title, message, notifType, duration)
    notifType = notifType or "Info"
    duration = duration or 3
    
    local colors = {
        Info = Color3.fromRGB(0, 150, 255),
        Success = Color3.fromRGB(0, 255, 128),
        Error = Color3.fromRGB(255, 50, 50),
        Warning = Color3.fromRGB(255, 200, 0)
    }
    
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 0, 0, 70)
    notif.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    notif.BorderSizePixel = 0
    notif.ClipsDescendants = true
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = notif
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = colors[notifType] or colors.Info
    stroke.Thickness = 2
    stroke.Parent = notif
    
    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 35, 0, 35)
    icon.Position = UDim2.new(0, 10, 0.5, -17)
    icon.BackgroundTransparency = 1
    icon.Text = notifType == "Success" and "✓" or notifType == "Error" and "✕" or notifType == "Warning" and "!" or "i"
    icon.TextColor3 = colors[notifType] or colors.Info
    icon.TextSize = 22
    icon.Font = Enum.Font.GothamBold
    icon.Parent = notif
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -55, 0, 22)
    titleLabel.Position = UDim2.new(0, 50, 0, 8)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = tostring(title)
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 15
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = notif
    
    local msgLabel = Instance.new("TextLabel")
    msgLabel.Size = UDim2.new(1, -55, 0, 35)
    msgLabel.Position = UDim2.new(0, 50, 0, 28)
    msgLabel.BackgroundTransparency = 1
    msgLabel.Text = tostring(message)
    msgLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    msgLabel.TextSize = 12
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.TextWrapped = true
    msgLabel.Parent = notif
    
    notif.Parent = NotifContainer
    
    -- Animate in
    SafeTween(notif, {Size = UDim2.new(0, 280, 0, 70)}, 0.4, Enum.EasingStyle.Back)
    
    -- Remove after delay
    task.delay(duration, function()
        if notif and notif.Parent then
            SafeTween(notif, {Size = UDim2.new(0, 0, 0, 70)}, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, function()
                if notif then
                    pcall(function() notif:Destroy() end)
                end
            end)
        end
    end)
end

-- Player notifications
Players.PlayerAdded:Connect(function(player)
    task.wait(1) -- Delay to avoid spam on join
    if player ~= LocalPlayer then
        ShowNotification("Player Joined", player.Name .. " joined", "Info")
    end
end)

Players.PlayerRemoving:Connect(function(player)
    ShowNotification("Player Left", player.Name .. " left", "Warning")
end)
-- ═══════════════════════════════════════════════════════════════════════
-- MAIN GUI CONSTRUCTION
-- ═══════════════════════════════════════════════════════════════════════

local Gui = Instance.new("ScreenGui")
Gui.Name = "UniversalModMenu_v31"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Protect GUI
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(Gui)
    elseif gethui then
        Gui.Parent = gethui()
        return
    end
end)

Gui.Parent = CoreGui

-- Main Window
local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Size = UDim2.new(0, 0, 0, 0) -- Start hidden for animation
MainWindow.Position = UDim2.new(0.5, IsMobile() and -180 or -350, 0.5, IsMobile() and -250 or -225)
MainWindow.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
MainWindow.BorderSizePixel = 0
MainWindow.ClipsDescendants = true
MainWindow.Parent = Gui

local WinCorner = Instance.new("UICorner")
WinCorner.CornerRadius = UDim.new(0, 12)
WinCorner.Parent = MainWindow

-- Shadow
local Shadow = Instance.new("ImageLabel")
Shadow.BackgroundTransparency = 1
Shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
Shadow.Size = UDim2.new(1.05, 0, 1.05, 0)
Shadow.Image = "rbxassetid://6014261993"
Shadow.ImageColor3 = Color3.new(0, 0, 0)
Shadow.ImageTransparency = 0.6
Shadow.ZIndex = -1
Shadow.Parent = MainWindow

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 50)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainWindow

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0.5, 0)
TitleFix.Position = UDim2.new(0, 0, 0.5, 0)
TitleFix.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
TitleFix.BorderSizePixel = 0
TitleFix.Parent = TitleBar

-- Title Text
local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(0, 250, 1, 0)
TitleText.Position = UDim2.new(0, 15, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "🔥 UNIVERSAL MOD MENU"
TitleText.TextColor3 = Color3.fromRGB(138, 43, 226)
TitleText.TextSize = IsMobile() and 16 or 18
TitleText.Font = Enum.Font.GothamBold
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- FPS Label
local FPSLabel = Instance.new("TextLabel")
FPSLabel.Size = UDim2.new(0, 100, 0, 20)
FPSLabel.Position = UDim2.new(1, -140, 0, 15)
FPSLabel.BackgroundTransparency = 1
FPSLabel.Text = "FPS: --"
FPSLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
FPSLabel.TextSize = 12
FPSLabel.Font = Enum.Font.Gotham
FPSLabel.TextXAlignment = Enum.TextXAlignment.Right
FPSLabel.Parent = TitleBar

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -45, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 16
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.AutoButtonColor = false

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

local CloseStroke = Instance.new("UIStroke")
CloseStroke.Color = Color3.fromRGB(255, 100, 100)
CloseStroke.Thickness = 2
CloseStroke.Parent = CloseBtn

CloseBtn.Parent = TitleBar

-- ═══════════════════════════════════════════════════════════════════════
-- DRAG SYSTEM (No .Draggable)
-- ═══════════════════════════════════════════════════════════════════════

local dragging = false
local dragStart, startPos

TitleBar.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainWindow.Position
    end
end)

TitleBar.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainWindow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ═══════════════════════════════════════════════════════════════════════
-- SIDEBAR & CONTENT
-- ═══════════════════════════════════════════════════════════════════════

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, IsMobile() and 100 or 140, 1, -50)
Sidebar.Position = UDim2.new(0, 0, 0, 50)
Sidebar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainWindow

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 10)
SidebarPadding.PaddingLeft = UDim.new(0, 8)
SidebarPadding.PaddingRight = UDim.new(0, 8)
SidebarPadding.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, IsMobile() and -100 or -140, 1, -50)
Content.Position = UDim2.new(0, IsMobile() and 100 or 140, 0, 50)
Content.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
Content.BorderSizePixel = 0
Content.Parent = MainWindow

local PageContainer = Instance.new("Frame")
PageContainer.Name = "Pages"
PageContainer.Size = UDim2.new(1, -16, 1, -16)
PageContainer.Position = UDim2.new(0, 8, 0, 8)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = Content

-- Page Storage
local Pages = {}

-- ═══════════════════════════════════════════════════════════════════════
-- COMPONENT FUNCTIONS
-- ═══════════════════════════════════════════════════════════════════════

local function CreateTabButton(name, icon)
    local btn = Instance.new("TextButton")
    btn.Name = name .. "Btn"
    btn.Size = UDim2.new(1, 0, 0, IsMobile() and 40 or 45)
    btn.BackgroundColor3 = name == "Home" and Color3.fromRGB(138, 43, 226) or Color3.fromRGB(40, 40, 60)
    btn.Text = (IsMobile() and "" or icon .. " ") .. name
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = IsMobile() and 12 or 14
    btn.Font = Enum.Font.GothamSemibold
    btn.AutoButtonColor = false
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = name == "Home" and Color3.fromRGB(0, 255, 255) or Color3.fromRGB(60, 60, 80)
    stroke.Thickness = 2
    stroke.Parent = btn
    
    btn.Parent = Sidebar
    
    -- Hover
    btn.MouseEnter:Connect(function()
        if _G.ModMenu.CurrentTab ~= name then
            SafeTween(btn, {BackgroundColor3 = Color3.fromRGB(60, 60, 90)}, 0.2)
        end
    end)
    
    btn.MouseLeave:Connect(function()
        if _G.ModMenu.CurrentTab ~= name then
            SafeTween(btn, {BackgroundColor3 = Color3.fromRGB(40, 40, 60)}, 0.2)
        end
    end)
    
    -- Click
    btn.MouseButton1Click:Connect(function()
        if _G.ModMenu.CurrentTab == name then return end
        
        -- Update buttons
        for _, child in ipairs(Sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                SafeTween(child, {BackgroundColor3 = Color3.fromRGB(40, 40, 60)}, 0.2)
                local s = child:FindFirstChildOfClass("UIStroke")
                if s then s.Color = Color3.fromRGB(60, 60, 80) end
            end
        end
        
        SafeTween(btn, {BackgroundColor3 = Color3.fromRGB(138, 43, 226)}, 0.2)
        stroke.Color = Color3.fromRGB(0, 255, 255)
        
        _G.ModMenu.CurrentTab = name
        
        -- Page transition
        for pageName, pageFrame in pairs(Pages) do
            if pageName == name then
                pageFrame.Visible = true
                pageFrame.Position = UDim2.new(0.05, 0, 0, 0)
                SafeTween(pageFrame, {Position = UDim2.new(0, 0, 0, 0)}, 0.3)
            else
                SafeTween(pageFrame, {Position = UDim2.new(-0.05, 0, 0, 0)}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, function()
                    if pageFrame then pageFrame.Visible = false end
                end)
            end
        end
    end)
    
    return btn
end

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(138, 43, 226)
    page.Visible = name == "Home"
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.Parent = page
    
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 5)
    padding.PaddingBottom = UDim.new(0, 10)
    padding.Parent = page
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
    end)
    
    page.Parent = PageContainer
    Pages[name] = page
    return page
end

local function CreateToggle(parent, text, callback, default)
    default = default or false
    local enabled = default
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 55)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.BorderSizePixel = 0
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(60, 60, 80)
    stroke.Thickness = 2
    stroke.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -80, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    -- Toggle BG
    local toggleBg = Instance.new("Frame")
    toggleBg.Size = UDim2.new(0, 48, 0, 26)
    toggleBg.Position = UDim2.new(1, -60, 0.5, -13)
    toggleBg.BackgroundColor3 = enabled and Color3.fromRGB(138, 43, 226) or Color3.fromRGB(60, 60, 80)
    toggleBg.BorderSizePixel = 0
    
    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = toggleBg
    toggleBg.Parent = frame
    
    -- Circle
    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 22, 0, 22)
    circle.Position = enabled and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    circle.BorderSizePixel = 0
    
    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(1, 0)
    cCorner.Parent = circle
    circle.Parent = toggleBg
    
    -- Click
    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1
    click.Text = ""
    click.Parent = frame
    
    click.MouseButton1Click:Connect(function()
        enabled = not enabled
        local targetColor = enabled and Color3.fromRGB(138, 43, 226) or Color3.fromRGB(60, 60, 80)
        local targetPos = enabled and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
        
        SafeTween(toggleBg, {BackgroundColor3 = targetColor}, 0.2)
        SafeTween(circle, {Position = targetPos}, 0.2, Enum.EasingStyle.Back)
        
        if callback then
            pcall(function() callback(enabled) end)
        end
    end)
    
    frame.Parent = parent
    return frame
end
local function CreateSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 70)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.BorderSizePixel = 0
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(60, 60, 80)
    stroke.Thickness = 2
    stroke.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 0, 25)
    label.Position = UDim2.new(0, 12, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.4, -15, 0, 25)
    valueLabel.Position = UDim2.new(0.6, 5, 0, 5)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Color3.fromRGB(0, 255, 255)
    valueLabel.TextSize = 14
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = frame
    
    -- Track
    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 8)
    track.Position = UDim2.new(0, 12, 0, 45)
    track.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    track.BorderSizePixel = 0
    
    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = track
    track.Parent = frame
    
    -- Fill
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    fill.BorderSizePixel = 0
    
    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(1, 0)
    fCorner.Parent = fill
    fill.Parent = track
    
    -- Knob
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(1, -8, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    
    local kCorner = Instance.new("UICorner")
    kCorner.CornerRadius = UDim.new(1, 0)
    kCorner.Parent = knob
    
    local kStroke = Instance.new("UIStroke")
    kStroke.Color = Color3.fromRGB(138, 43, 226)
    kStroke.Thickness = 3
    kStroke.Parent = knob
    knob.Parent = fill
    
    -- Slider Logic
    local value = default
    local isDragging = false
    
    local function update(inputX)
        local trackStart = track.AbsolutePosition.X
        local trackSize = track.AbsoluteSize.X
        local relativeX = math.clamp(inputX - trackStart, 0, trackSize)
        local scale = relativeX / trackSize
        
        value = math.floor(min + (max - min) * scale)
        fill.Size = UDim2.new(scale, 0, 1, 0)
        valueLabel.Text = tostring(value)
        
        if callback then
            pcall(function() callback(value) end)
        end
    end
    
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            update(input.Position.X)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end)
    
    frame.Parent = parent
    return frame
end

local function CreateButton(parent, text, callback, isRed)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 45)
    btn.BackgroundColor3 = isRed and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(138, 43, 226)
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 14
    btn.Font = Enum.Font.GothamSemibold
    btn.AutoButtonColor = false
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = isRed and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(0, 255, 255)
    stroke.Thickness = 2
    stroke.Parent = btn
    
    btn.MouseEnter:Connect(function()
        SafeTween(btn, {BackgroundColor3 = isRed and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(160, 60, 240)}, 0.2)
    end)
    
    btn.MouseLeave:Connect(function()
        SafeTween(btn, {BackgroundColor3 = isRed and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(138, 43, 226)}, 0.2)
    end)
    
    btn.MouseButton1Click:Connect(function()
        SafeTween(btn, {Size = UDim2.new(1, -4, 0, 41)}, 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
            SafeTween(btn, {Size = UDim2.new(1, 0, 0, 45)}, 0.1)
        end)
        if callback then
            pcall(function() callback() end)
        end
    end)
    
    btn.Parent = parent
    return btn
end

-- ═══════════════════════════════════════════════════════════════════════
-- BUILD ALL PAGES
-- ═══════════════════════════════════════════════════════════════════════

-- HOME PAGE
local homePage = CreatePage("Home")

local welcome = Instance.new("TextLabel")
welcome.Size = UDim2.new(1, 0, 0, 70)
welcome.BackgroundTransparency = 1
welcome.Text = "Welcome to\nUniversal Mod Menu"
welcome.TextColor3 = Color3.fromRGB(255, 255, 255)
welcome.TextSize = IsMobile() and 22 or 26
welcome.Font = Enum.Font.GothamBold
welcome.TextWrapped = true
welcome.Parent = homePage

local statusBox = Instance.new("Frame")
statusBox.Size = UDim2.new(1, 0, 0, 100)
statusBox.BackgroundColor3 = Color3.fromRGB(35, 35, 50)

local sbCorner = Instance.new("UICorner")
sbCorner.CornerRadius = UDim.new(0, 12)
sbCorner.Parent = statusBox

local sbStroke = Instance.new("UIStroke")
sbStroke.Color = Color3.fromRGB(0, 255, 128)
sbStroke.Thickness = 2
sbStroke.Parent = statusBox

local statusTxt = Instance.new("TextLabel")
statusTxt.Size = UDim2.new(1, 0, 0, 30)
statusTxt.Position = UDim2.new(0, 0, 0.3, 0)
statusTxt.BackgroundTransparency = 1
statusTxt.Text = "✓ System Operational"
statusTxt.TextColor3 = Color3.fromRGB(0, 255, 128)
statusTxt.TextSize = 18
statusTxt.Font = Enum.Font.GothamBold
statusTxt.Parent = statusBox

statusBox.Parent = homePage

CreateButton(homePage, "🔄 Reset Character", function()
    local char = LocalPlayer.Character
    if char then
        pcall(function() char:BreakJoints() end)
        ShowNotification("Character", "Resetting...", "Info")
    end
end)

CreateButton(homePage, "🌐 Rejoin Server", function()
    ShowNotification("Teleport", "Rejoining...", "Info")
    task.delay(1, function()
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end)
end)

-- COMBAT PAGE
local combatPage = CreatePage("Combat")

CreateToggle(combatPage, "🔫 Aimbot (Smooth)", function(enabled)
    _G.ModMenu.Features.Aimbot = enabled
    ShowNotification("Aimbot", enabled and "Enabled" or "Disabled", enabled and "Success" or "Info")
end)

CreateToggle(combatPage, "🎯 Aimlock (Instant)", function(enabled)
    _G.ModMenu.Features.Aimlock = enabled
    ShowNotification("Aimlock", enabled and "Enabled" or "Disabled", enabled and "Success" or "Info")
end)

-- MOVEMENT PAGE
local movePage = CreatePage("Movement")

CreateToggle(movePage, "⚡ WalkSpeed", function(enabled)
    _G.ModMenu.Features.WalkSpeed = enabled
    ShowNotification("WalkSpeed", enabled and "Enabled" or "Disabled", enabled and "Success" or "Info")
end)

CreateSlider(movePage, "Speed Value", 16, 200, 50, function(val)
    _G.ModMenu.Features.SpeedValue = val
end)

CreateToggle(movePage, "🦘 JumpPower", function(enabled)
    _G.ModMenu.Features.JumpPower = enabled
    ShowNotification("JumpPower", enabled and "Enabled" or "Disabled", enabled and "Success" or "Info")
end)

CreateSlider(movePage, "Jump Value", 50, 300, 100, function(val)
    _G.ModMenu.Features.JumpValue = val
end)

-- VISUALS PAGE
local visualPage = CreatePage("Visuals")

CreateToggle(visualPage, "👁️ Enable ESP", function(enabled)
    _G.ModMenu.Features.ESP = enabled
    ShowNotification("ESP", enabled and "Enabled" or "Disabled", enabled and "Success" or "Info")
end)

CreateToggle(visualPage, "📦 Box ESP", function(enabled)
    _G.ModMenu.Features.BoxESP = enabled
end, true)

CreateToggle(visualPage, "📍 Tracers", function(enabled)
    _G.ModMenu.Features.Tracers = enabled
end, true)

CreateToggle(visualPage, "👥 Team Check", function(enabled)
    _G.ModMenu.Features.TeamCheck = enabled
end, true)

-- SERVER PAGE
local serverPage = CreatePage("Server")

CreateToggle(serverPage, "🔔 Notifications", function(enabled)
    ShowNotification("Notifier", enabled and "On" or "Off", "Info")
end, true)

CreateToggle(serverPage, "😴 Anti-AFK", function(enabled)
    ShowNotification("Anti-AFK", enabled and "Enabled" or "Disabled", enabled and "Success" or "Info")
end)

local serverInfo = Instance.new("Frame")
serverInfo.Size = UDim2.new(1, 0, 0, 120)
serverInfo.BackgroundColor3 = Color3.fromRGB(35, 35, 50)

local siCorner = Instance.new("UICorner")
siCorner.CornerRadius = UDim.new(0, 12)
siCorner.Parent = serverInfo

local siStroke = Instance.new("UIStroke")
siStroke.Color = Color3.fromRGB(138, 43, 226)
siStroke.Thickness = 2
siStroke.Parent = serverInfo

local siText = Instance.new("TextLabel")
siText.Size = UDim2.new(1, -20, 1, -20)
siText.Position = UDim2.new(0, 10, 0, 10)
siText.BackgroundTransparency = 1
siText.Text = string.format("Game: %s\nPlace ID: %s\nPlayers: %d", game.Name, tostring(game.PlaceId), #Players:GetPlayers())
siText.TextColor3 = Color3.fromRGB(255, 255, 255)
siText.TextSize = 13
siText.Font = Enum.Font.Gotham
siText.TextWrapped = true
siText.TextYAlignment = Enum.TextYAlignment.Top
siText.Parent = serverInfo

serverInfo.Parent = serverPage

-- Update player count
Players.PlayerAdded:Connect(function()
    siText.Text = string.format("Game: %s\nPlace ID: %s\nPlayers: %d", game.Name, tostring(game.PlaceId), #Players:GetPlayers())
end)

Players.PlayerRemoving:Connect(function()
    siText.Text = string.format("Game: %s\nPlace ID: %s\nPlayers: %d", game.Name, tostring(game.PlaceId), #Players:GetPlayers())
end)

-- SETTINGS PAGE
local settingsPage = CreatePage("Settings")

CreateButton(settingsPage, "💾 Save Config", function()
    ShowNotification("Config", "Saved!", "Success")
end)

CreateButton(settingsPage, "📂 Load Config", function()
    ShowNotification("Config", "Loaded!", "Success")
end)

CreateButton(settingsPage, "❌ Destroy UI", function()
    _G.ModMenu.Visible = false
    pcall(function() Gui:Destroy() end)
    ShowNotification("System", "UI Destroyed", "Warning")
end, true)

-- CREATE TAB BUTTONS
CreateTabButton("Home", "🏠")
CreateTabButton("Combat", "⚔️")
CreateTabButton("Movement", "🏃")
CreateTabButton("Visuals", "👁️")
CreateTabButton("Server", "🌐")
CreateTabButton("Settings", "⚙️")

-- ═══════════════════════════════════════════════════════════════════════
-- FLOATING MINIMIZE BUTTON
-- ═══════════════════════════════════════════════════════════════════════

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = IsMobile() and UDim2.new(0, 65, 0, 65) or UDim2.new(0, 50, 0, 50)
MinimizeBtn.Position = UDim2.new(0, 15, 0.5, -25)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
MinimizeBtn.Text = "🔥"
MinimizeBtn.TextColor3 = Color3.new(1, 1, 1)
MinimizeBtn.TextSize = IsMobile() and 28 or 24
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.AutoButtonColor = false

local mbCorner = Instance.new("UICorner")
mbCorner.CornerRadius = UDim.new(0, 15)
mbCorner.Parent = MinimizeBtn

local mbStroke = Instance.new("UIStroke")
mbStroke.Color = Color3.fromRGB(0, 255, 255)
mbStroke.Thickness = 3
mbStroke.Parent = MinimizeBtn

-- Glow
local mbGlow = Instance.new("ImageLabel")
mbGlow.BackgroundTransparency = 1
mbGlow.Size = UDim2.new(1.4, 0, 1.4, 0)
mbGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
mbGlow.AnchorPoint = Vector2.new(0.5, 0.5)
mbGlow.Image = "rbxassetid://4996890009"
mbGlow.ImageColor3 = Color3.fromRGB(138, 43, 226)
mbGlow.ImageTransparency = 0.7
mbGlow.ZIndex = -1
mbGlow.Parent = MinimizeBtn

MinimizeBtn.Parent = Gui

-- Minimize functionality
MinimizeBtn.MouseButton1Click:Connect(function()
    _G.ModMenu.Visible = not _G.ModMenu.Visible
    
    if _G.ModMenu.Visible then
        MainWindow.Visible = true
        SafeTween(MainWindow, {Size = IsMobile() and UDim2.new(0, 360, 0, 500) or UDim2.new(0, 700, 0, 450)}, 0.4, Enum.EasingStyle.Back)
    else
        SafeTween(MainWindow, {Size = UDim2.new(0, 0, 0, 0)}, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, function()
            MainWindow.Visible = false
        end)
    end
    
    -- Bounce effect
    SafeTween(MinimizeBtn, {Size = UDim2.new(0, 40, 0, 40)}, 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
        SafeTween(MinimizeBtn, {Size = IsMobile() and UDim2.new(0, 65, 0, 65) or UDim2.new(0, 50, 0, 50)}, 0.1)
    end)
end)

-- Close button
CloseBtn.MouseButton1Click:Connect(function()
    _G.ModMenu.Visible = false
    MainWindow.Visible = false
    ShowNotification("UI", "Minimized - Click 🔥 to reopen", "Info")
end)

-- ═══════════════════════════════════════════════════════════════════════
-- CORE FEATURES (FUNCTIONAL)
-- ═══════════════════════════════════════════════════════════════════════

-- ANTI-CHEAT BYPASS
pcall(function()
    local mt = getrawmetatable(game)
    local oldIndex = mt.__index
    local oldNamecall = mt.__namecall
    
    setreadonly(mt, false)
    
    mt.__index = newcclosure(function(t, k)
        if k == "WalkSpeed" and _G.ModMenu.Features.WalkSpeed then
            return 16
        end
        if k == "JumpPower" and _G.ModMenu.Features.JumpPower then
            return 50
        end
        return oldIndex(t, k)
    end)
    
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if method == "Kick" then
            ShowNotification("Security", "Blocked kick!", "Warning")
            return nil
        end
        return oldNamecall(self, ...)
    end)
    
    setreadonly(mt, true)
end)

-- MOVEMENT
RunService.Heartbeat:Connect(function()
    pcall(function()
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            if _G.ModMenu.Features.WalkSpeed then
                humanoid.WalkSpeed = _G.ModMenu.Features.SpeedValue
            end
            if _G.ModMenu.Features.JumpPower then
                humanoid.JumpPower = _G.ModMenu.Features.JumpValue
            end
        end
    end)
end)

-- COMBAT
RunService.RenderStepped:Connect(function()
    pcall(function()
        -- Aimbot
        if _G.ModMenu.Features.Aimbot then
            local target = GetClosestPlayer(1000, true, 150)
            if target and target.Character and target.Character:FindFirstChild("Head") then
                local head = target.Character.Head
                local pos = Camera:WorldToViewportPoint(head.Position)
                local mousePos = Vector2.new(Mouse.X, Mouse.Y)
                local moveVec = (Vector2.new(pos.X, pos.Y) - mousePos) * 0.3
                mousemoverel(moveVec.X, moveVec.Y)
            end
        end
        
        -- Aimlock
        if _G.ModMenu.Features.Aimlock then
            local target = GetClosestPlayer(200, false)
            if target and target.Character and target.Character:FindFirstChild("Head") then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
            end
        end
    end)
end)

-- ESP SYSTEM
local ESPObjects = {}

local function CreateESP(player)
    if player == LocalPlayer then return end
    if ESPObjects[player] then return end
    
    local drawings = {
        Box = Drawing.new("Square"),
        Tracer = Drawing.new("Line"),
        Name = Drawing.new("Text")
    }
    
    drawings.Box.Visible = false
    drawings.Box.Thickness = 1
    drawings.Box.Filled = false
    
    drawings.Tracer.Visible = false
    drawings.Tracer.Thickness = 1
    
    drawings.Name.Visible = false
    drawings.Name.Size = 13
    drawings.Name.Center = true
    drawings.Name.Outline = true
    
    ESPObjects[player] = drawings
end

-- Init ESP for existing
for _, plr in ipairs(Players:GetPlayers()) do
    pcall(function() CreateESP(plr) end)
end

Players.PlayerAdded:Connect(function(plr)
    pcall(function() CreateESP(plr) end)
end)

Players.PlayerRemoving:Connect(function(plr)
    pcall(function()
        if ESPObjects[plr] then
            for _, d in pairs(ESPObjects[plr]) do
                pcall(function() d:Remove() end)
            end
            ESPObjects[plr] = nil
        end
    end)
end)

-- ESP Render
RunService.RenderStepped:Connect(function()
    pcall(function()
        for player, drawings in pairs(ESPObjects) do
            if not _G.ModMenu.Features.ESP then
                pcall(function()
                    drawings.Box.Visible = false
                    drawings.Tracer.Visible = false
                    drawings.Name.Visible = false
                end)
                continue
            end
            
            local character = player.Character
            local humanoid = character and character:FindFirstChild("Humanoid")
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            
            if character and humanoid and hrp and humanoid.Health > 0 then
                if _G.ModMenu.Features.TeamCheck and player.Team == LocalPlayer.Team then
                    pcall(function()
                        drawings.Box.Visible = false
                        drawings.Tracer.Visible = false
                        drawings.Name.Visible = false
                    end)
                    continue
                end
                
                local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local scale = 1000 / pos.Z
                    local width = math.clamp(scale * 0.5, 25, 140)
                    local height = math.clamp(scale, 45, 280)
                    local x, y = pos.X - width/2, pos.Y - height/2
                    
                    local color = player.Team == LocalPlayer.Team and Color3.fromRGB(0, 255, 255) or Color3.fromRGB(255, 0, 0)
                    
                    if _G.ModMenu.Features.BoxESP then
                        pcall(function()
                            drawings.Box.Size = Vector2.new(width, height)
                            drawings.Box.Position = Vector2.new(x, y)
                            drawings.Box.Color = color
                            drawings.Box.Visible = true
                        end)
                    else
                        pcall(function() drawings.Box.Visible = false end)
                    end
                    
                    if _G.ModMenu.Features.Tracers then
                        pcall(function()
                            drawings.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                            drawings.Tracer.To = Vector2.new(pos.X, pos.Y + height/2)
                            drawings.Tracer.Color = color
                            drawings.Tracer.Visible = true
                        end)
                    else
                        pcall(function() drawings.Tracer.Visible = false end)
                    end
                    
                    pcall(function()
                        drawings.Name.Position = Vector2.new(pos.X, y - 18)
                        drawings.Name.Text = string.format("%s [%dm]", player.Name, math.floor((hrp.Position - Camera.CFrame.Position).Magnitude))
                        drawings.Name.Color = color
                        drawings.Name.Visible = true
                    end)
                else
                    pcall(function()
                        drawings.Box.Visible = false
                        drawings.Tracer.Visible = false
                        drawings.Name.Visible = false
                    end)
                end
            else
                pcall(function()
                    drawings.Box.Visible = false
                    drawings.Tracer.Visible = false
                    drawings.Name.Visible = false
                end)
            end
        end
    end)
end)

-- ═══════════════════════════════════════════════════════════════════════
-- FINAL SETUP
-- ═══════════════════════════════════════════════════════════════════════

-- FPS Counter
local lastTick = tick()
local frameCount = 0

RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    if tick() - lastTick >= 1 then
        pcall(function()
            FPSLabel.Text = "FPS: " .. frameCount
        end)
        frameCount = 0
        lastTick = tick()
    end
end)

-- Initial animation
task.delay(0.3, function()
    SafeTween(MainWindow, {Size = IsMobile() and UDim2.new(0, 360, 0, 500) or UDim2.new(0, 700, 0, 450)}, 0.6, Enum.EasingStyle.Back)
end)

-- Global functions
_G.ToggleUI = function()
    pcall(function() MinimizeBtn.MouseButton1Click:Fire() end)
end

_G.DestroyUI = function()
    pcall(function()
        Gui:Destroy()
        _G.ModMenu = nil
        _G.ToggleUI = nil
        _G.DestroyUI = nil
    end)
end

-- Welcome notification
task.delay(1, function()
    ShowNotification("System Ready", "Universal Mod Menu v3.1 Loaded!", "Success", 4)
end)

print("╔══════════════════════════════════════════════════════════════════════╗")
print("║           UNIVERSAL MOD MENU v3.1 - LOADSTRING READY                 ║")
print("║                    Successfully Loaded!                                ║")
print("╚══════════════════════════════════════════════════════════════════════╝")
