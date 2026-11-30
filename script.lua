--[[
    NEBULA X - Advanced Roblox Executor Script
    For Solara Executor
    Black & Purple Sleek GUI
]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Settings
local Settings = {
    ESP = {
        Enabled = false, Box = true, Names = true, Tracers = false,
        Skeleton = false, TeamCheck = true, MaxRange = 1000,
        Color = Color3.fromRGB(170, 0, 255), NameColor = Color3.fromRGB(255, 255, 255),
        Transparency = 0.5, Thickness = 1, ShowDistance = true, ShowHealth = true
    },
    Aimbot = {
        Enabled = false, TeamCheck = true, FOV = 90, MaxRange = 500,
        Prediction = 0.15, Smoothness = 0.2, InstantSnap = false,
        Ragebot = false, Legitbot = true, Triggerbot = false,
        WallPenetration = false, HitChance = 95, Keybind = Enum.KeyCode.F,
        LockPart = "Head", ShowFOV = true
    },
    Hitbox = { Enabled = false, Size = 5, ExpandHead = true, ExpandTorso = true, ExpandLimbs = true },
    Movement = { Fly = false, FlySpeed = 50, SwimFly = false, Noclip = false, InfiniteJump = false, FlyKeybind = Enum.KeyCode.X },
    Fling = { Enabled = false, WalkFling = false, AntiFling = false, Speed = 100 },
    Spinbot = { Enabled = false, Speed = 100 },
    CFrameSpeed = { Enabled = false, Speed = 100 },
    Combat = { HitSounds = false, HitMarkers = false, NoRecoil = false, AimAssist = false, SilentAim = false },
    Teleport = { Enabled = false, Keybind = Enum.KeyCode.T },
    ObjectESP = { Enabled = false, MaxRange = 500, Color = Color3.fromRGB(255, 170, 0), Include = {"Crate", "Chest", "Tool", "Money"} },
    ObjectAimbot = { Enabled = false, FOV = 90, MaxRange = 500, Keybind = Enum.KeyCode.G, Include = {"Crate", "Chest", "Tool", "Money"} }
}

-- Variables
local ESPObjects = {}
local FOVCircle
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local TabButtons = {}
local TabFrames = {}
local CurrentTab = "Combat"

-- UI Setup
ScreenGui.Name = "NebulaX"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Main Frame
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 700, 0, 500)
MainFrame.Position = UDim2.new(0.5, -350, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(0, 200, 1, 0)
TitleText.Position = UDim2.new(0, 10, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "NEBULA X"
TitleText.TextColor3 = Color3.fromRGB(0, 0, 0)
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 18
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 2.5)
CloseButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
CloseButton.BackgroundTransparency = 0.3
CloseButton.BorderSizePixel = 0
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 14
CloseButton.Parent = TitleBar

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Tab Container
local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(1, 0, 0, 40)
TabContainer.Position = UDim2.new(0, 0, 0, 35)
TabContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

-- Helper Functions for UI
local function CreateTab(name)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 80, 0, 30)
    button.Position = UDim2.new(0, 5 + (#TabButtons * 85), 0, 5)
    button.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    button.BorderSizePixel = 0
    button.Text = name
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.Gotham
    button.TextSize = 12
    button.Parent = TabContainer
    
    local frame = Instance.new("ScrollingFrame")
    frame.Size = UDim2.new(1, -20, 1, -50)
    frame.Position = UDim2.new(0, 10, 0, 45)
    frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    frame.BorderSizePixel = 0
    frame.ScrollBarThickness = 5
    frame.ScrollBarImageColor3 = Color3.fromRGB(170, 0, 255)
    frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    frame.CanvasSize = UDim2.new(0, 0, 0, 0)
    frame.Visible = false
    frame.Parent = MainFrame
    
    button.MouseButton1Click:Connect(function()
        for i, btn in pairs(TabButtons) do
            btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
        for i, frm in pairs(TabFrames) do
            frm.Visible = false
        end
        button.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
        button.TextColor3 = Color3.fromRGB(0, 0, 0)
        frame.Visible = true
        CurrentTab = name
    end)
    
    table.insert(TabButtons, button)
    table.insert(TabFrames, frame)
    return frame
end

local function CreateSection(parent, title)
    local section = Instance.new("TextLabel")
    section.Size = UDim2.new(1, -20, 0, 25)
    section.Position = UDim2.new(0, 10, 0, 5)
    section.BackgroundTransparency = 1
    section.Text = title
    section.TextColor3 = Color3.fromRGB(170, 0, 255)
    section.Font = Enum.Font.GothamBold
    section.TextSize = 14
    section.TextXAlignment = Enum.TextXAlignment.Left
    section.Parent = parent
    
    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, -20, 0, 1)
    line.Position = UDim2.new(0, 10, 0, 30)
    line.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
    line.BackgroundTransparency = 0.5
    line.BorderSizePixel = 0
    line.Parent = parent
    
    return section
end

local function CreateToggle(parent, name, default, callback)
    local toggle = Instance.new("Frame")
    toggle.Size = UDim2.new(1, -20, 0, 35)
    toggle.Position = UDim2.new(0, 10, 0, 40)
    toggle.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    toggle.BorderSizePixel = 0
    toggle.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 150, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggle
    
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 40, 0, 20)
    button.Position = UDim2.new(1, -50, 0.5, -10)
    button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    button.BorderSizePixel = 0
    button.Text = "OFF"
    button.TextColor3 = Color3.fromRGB(255, 100, 100)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.Parent = toggle
    
    local enabled = default
    if enabled then
        button.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
        button.Text = "ON"
        button.TextColor3 = Color3.fromRGB(0, 0, 0)
    end
    
    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        if enabled then
            button.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
            button.Text = "ON"
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            button.Text = "OFF"
            button.TextColor3 = Color3.fromRGB(255, 100, 100)
        end
        pcall(function() callback(enabled) end)
    end)
    
    return toggle
end

local function CreateSlider(parent, name, min, max, default, suffix, callback)
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, -20, 0, 45)
    slider.Position = UDim2.new(0, 10, 0, 40)
    slider.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    slider.BorderSizePixel = 0
    slider.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 150, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 2)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = slider
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 80, 0, 20)
    valueLabel.Position = UDim2.new(1, -90, 0, 2)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default) .. suffix
    valueLabel.TextColor3 = Color3.fromRGB(170, 0, 255)
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 12
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = slider
    
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 3)
    bar.Position = UDim2.new(0, 10, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    bar.BorderSizePixel = 0
    bar.Parent = slider
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    
    local value = default
    
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local pos = input.Position.X - bar.AbsolutePosition.X
            local percent = math.clamp(pos / bar.AbsoluteSize.X, 0, 1)
            value = math.floor(min + (max - min) * percent)
            fill.Size = UDim2.new(percent, 0, 1, 0)
            valueLabel.Text = tostring(value) .. suffix
            pcall(function() callback(value) end)
        end
    end)
    
    return slider
end

local function CreateKeybind(parent, name, default, callback)
    local keybind = Instance.new("Frame")
    keybind.Size = UDim2.new(1, -20, 0, 35)
    keybind.Position = UDim2.new(0, 10, 0, 40)
    keybind.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    keybind.BorderSizePixel = 0
    keybind.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 150, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = keybind
    
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 60, 0, 20)
    button.Position = UDim2.new(1, -70, 0.5, -10)
    button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    button.BorderSizePixel = 0
    button.Text = default.Name
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.Parent = keybind
    
    local waiting = false
    
    button.MouseButton1Click:Connect(function()
        waiting = true
        button.Text = "..."
        button.TextColor3 = Color3.fromRGB(170, 0, 255)
    end)
    
    UserInputService.InputBegan:Connect(function(input)
        if waiting and input.KeyCode ~= Enum.KeyCode.Unknown then
            button.Text = input.KeyCode.Name
            button.TextColor3 = Color3.fromRGB(255, 255, 255)
            waiting = false
            pcall(function() callback(input.KeyCode) end)
        end
    end)
    
    return keybind
end

local function CreateDropdown(parent, name, options, default, callback)
    local dropdown = Instance.new("Frame")
    dropdown.Size = UDim2.new(1, -20, 0, 35)
    dropdown.Position = UDim2.new(0, 10, 0, 40)
    dropdown.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    dropdown.BorderSizePixel = 0
    dropdown.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 150, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = dropdown
    
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 60, 0, 20)
    button.Position = UDim2.new(1, -70, 0.5, -10)
    button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    button.BorderSizePixel = 0
    button.Text = default
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.Gotham
    button.TextSize = 10
    button.Parent = dropdown
    
    local expanded = false
    local dropdownList = Instance.new("Frame")
    dropdownList.Size = UDim2.new(0, 60, 0, 0)
    dropdownList.Position = UDim2.new(1, -70, 0, 22)
    dropdownList.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    dropdownList.BorderSizePixel = 0
    dropdownList.Visible = false
    dropdownList.ZIndex = 10
    dropdownList.Parent = dropdown
    
    local currentValue = default
    
    button.MouseButton1Click:Connect(function()
        expanded = not expanded
        dropdownList.Visible = expanded
        if expanded then
            for _, child in ipairs(dropdownList:GetChildren()) do
                child:Destroy()
            end
            for i, option in ipairs(options) do
                local optionButton = Instance.new("TextButton")
                optionButton.Size = UDim2.new(1, -10, 0, 25)
                optionButton.Position = UDim2.new(0, 5, 0, (i - 1) * 25)
                optionButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
                optionButton.BorderSizePixel = 0
                optionButton.Text = option
                optionButton.TextColor3 = Color3.fromRGB(255, 255, 255)
                optionButton.Font = Enum.Font.Gotham
                optionButton.TextSize = 10
                optionButton.Parent = dropdownList
                
                optionButton.MouseButton1Click:Connect(function()
                    currentValue = option
                    button.Text = option
                    expanded = false
                    dropdownList.Visible = false
                    pcall(function() callback(option) end)
                end)
            end
            dropdownList.Size = UDim2.new(0, 60, 0, #options * 25)
        end
    end)
    
    return dropdown
end

-- Create Tabs
local CombatTab = CreateTab("Combat")
local VisualsTab = CreateTab("Visuals")
local MovementTab = CreateTab("Movement")
local ExploitTab = CreateTab("Exploits")

-- COMBAT TAB
CreateSection(CombatTab, "AIMBOT")

CreateToggle(CombatTab, "Aimbot Enabled", false, function(v)
    Settings.Aimbot.Enabled = v
end)

CreateToggle(CombatTab, "Team Check", true, function(v)
    Settings.Aimbot.TeamCheck = v
end)

CreateToggle(CombatTab, "Ragebot", false, function(v)
    Settings.Aimbot.Ragebot = v
    if v then Settings.Aimbot.InstantSnap = true end
end)

CreateToggle(CombatTab, "Legitbot", true, function(v)
    Settings.Aimbot.Legitbot = v
end)

CreateToggle(CombatTab, "Triggerbot", false, function(v)
    Settings.Aimbot.Triggerbot = v
end)

CreateToggle(CombatTab, "Instant Snap", false, function(v)
    Settings.Aimbot.InstantSnap = v
end)

CreateToggle(CombatTab, "Show FOV", true, function(v)
    Settings.Aimbot.ShowFOV = v
    if FOVCircle then FOVCircle.Visible = v end
end)

CreateSlider(CombatTab, "FOV Size", 10, 360, 90, "", function(v)
    Settings.Aimbot.FOV = v
    if FOVCircle then
        FOVCircle.Size = UDim2.new(0, v * 2, 0, v * 2)
    end
end)

CreateSlider(CombatTab, "Max Range", 10, 1000, 500, "", function(v)
    Settings.Aimbot.MaxRange = v
end)

CreateSlider(CombatTab, "Prediction", 0, 100, 15, "%", function(v)
    Settings.Aimbot.Prediction = v / 100
end)

CreateSlider(CombatTab, "Smoothness", 0, 100, 20, "%", function(v)
    Settings.Aimbot.Smoothness = v / 100
end)

CreateDropdown(CombatTab, "Aim Part", {"Head", "Torso", "HumanoidRootPart"}, "Head", function(v)
    Settings.Aimbot.LockPart = v
end)

CreateKeybind(CombatTab, "Aimbot Keybind", Enum.KeyCode.F, function(key)
    Settings.Aimbot.Keybind = key
end)

CreateSection(CombatTab, "HITBOX")

CreateToggle(CombatTab, "Hitbox Expander", false, function(v)
    Settings.Hitbox.Enabled = v
end)

CreateSlider(CombatTab, "Hitbox Size", 1, 10, 5, "x", function(v)
    Settings.Hitbox.Size = v
end)

CreateSection(CombatTab, "COMBAT")

CreateToggle(CombatTab, "Hit Sounds", false, function(v)
    Settings.Combat.HitSounds = v
end)

CreateToggle(CombatTab, "Hit Markers", false, function(v)
    Settings.Combat.HitMarkers = v
end)

CreateToggle(CombatTab, "No Recoil", false, function(v)
    Settings.Combat.NoRecoil = v
end)

CreateToggle(CombatTab, "Aim Assist", false, function(v)
    Settings.Combat.AimAssist = v
end)

CreateToggle(CombatTab, "Silent Aim", false, function(v)
    Settings.Combat.SilentAim = v
end)

CreateToggle(CombatTab, "Wall Penetration", false, function(v)
    Settings.Aimbot.WallPenetration = v
end)

-- VISUALS TAB
CreateSection(VisualsTab, "ESP")

CreateToggle(VisualsTab, "ESP Enabled", false, function(v)
    Settings.ESP.Enabled = v
end)

CreateToggle(VisualsTab, "Box ESP", true, function(v)
    Settings.ESP.Box = v
end)

CreateToggle(VisualsTab, "Names", true, function(v)
    Settings.ESP.Names = v
end)

CreateToggle(VisualsTab, "Tracers", false, function(v)
    Settings.ESP.Tracers = v
end)

CreateToggle(VisualsTab, "Skeleton", false, function(v)
    Settings.ESP.Skeleton = v
end)

CreateToggle(VisualsTab, "Team Check", true, function(v)
    Settings.ESP.TeamCheck = v
end)

CreateToggle(VisualsTab, "Show Distance", true, function(v)
    Settings.ESP.ShowDistance = v
end)

CreateToggle(VisualsTab, "Show Health", true, function(v)
    Settings.ESP.ShowHealth = v
end)

CreateSlider(VisualsTab, "ESP Range", 10, 1000, 1000, "", function(v)
    Settings.ESP.MaxRange = v
end)

CreateSlider(VisualsTab, "Transparency", 0, 100, 50, "%", function(v)
    Settings.ESP.Transparency = v / 100
end)

CreateSlider(VisualsTab, "Thickness", 1, 5, 1, "px", function(v)
    Settings.ESP.Thickness = v
end)

-- MOVEMENT TAB
CreateSection(MovementTab, "MOVEMENT")

CreateToggle(MovementTab, "Fly", false, function(v)
    Settings.Movement.Fly = v
end)

CreateToggle(MovementTab, "Swim Fly", false, function(v)
    Settings.Movement.SwimFly = v
end)

CreateToggle(MovementTab, "Noclip", false, function(v)
    Settings.Movement.Noclip = v
end)

CreateToggle(MovementTab, "Infinite Jump", false, function(v)
    Settings.Movement.InfiniteJump = v
end)

CreateSlider(MovementTab, "Fly Speed", 1, 200, 50, "", function(v)
    Settings.Movement.FlySpeed = v
end)

CreateKeybind(MovementTab, "Fly Keybind", Enum.KeyCode.X, function(key)
    Settings.Movement.FlyKeybind = key
end)

CreateSection(MovementTab, "FLING")

CreateToggle(MovementTab, "Fling", false, function(v)
    Settings.Fling.Enabled = v
end)

CreateToggle(MovementTab, "Walk Fling", false, function(v)
    Settings.Fling.WalkFling = v
end)

CreateToggle(MovementTab, "Anti Fling", false, function(v)
    Settings.Fling.AntiFling = v
end)

CreateSlider(MovementTab, "Fling Speed", 10, 500, 100, "", function(v)
    Settings.Fling.Speed = v
end)

CreateSection(MovementTab, "OTHER")

CreateToggle(MovementTab, "Spinbot", false, function(v)
    Settings.Spinbot.Enabled = v
end)

CreateSlider(MovementTab, "Spin Speed", 10, 360, 100, "", function(v)
    Settings.Spinbot.Speed = v
end)

CreateToggle(MovementTab, "CFrame Speed", false, function(v)
    Settings.CFrameSpeed.Enabled = v
end)

CreateSlider(MovementTab, "CFrame Speed", 1, 500, 100, "x", function(v)
    Settings.CFrameSpeed.Speed = v
end)

CreateToggle(MovementTab, "Teleport", false, function(v)
    Settings.Teleport.Enabled = v
end)

-- EXPLOITS TAB
CreateSection(ExploitTab, "EXPLOITS")

CreateToggle(ExploitTab, "Infinite Yield", false, function(v)
    if v then
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end
end)

CreateToggle(ExploitTab, "ESP for Tools", false, function(v)
    Settings.ObjectESP.Enabled = v
end)

CreateToggle(ExploitTab, "Aimbot for Tools", false, function(v)
    Settings.ObjectAimbot.Enabled = v
end)

CreateSlider(ExploitTab, "Object ESP Range", 10, 1000, 500, "", function(v)
    Settings.ObjectESP.MaxRange = v
end)

CreateSlider(ExploitTab, "Object Aimbot Range", 10, 1000, 500, "", function(v)
    Settings.ObjectAimbot.MaxRange = v
end)

-- FOV Circle
FOVCircle = Instance.new("Frame")
FOVCircle.Name = "FOVCircle"
FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV * 2, 0, Settings.Aimbot.FOV * 2)
FOVCircle.Position = UDim2.new(0.5, -Settings.Aimbot.FOV, 0.5, -Settings.Aimbot.FOV)
FOVCircle.BackgroundTransparency = 1
FOVCircle.BorderColor3 = Color3.fromRGB(170, 0, 255)
FOVCircle.BorderSizePixel = 2
FOVCircle.Visible = Settings.Aimbot.ShowFOV
FOVCircle.Parent = ScreenGui

-- Helper Functions
local function GetCharacter(player)
    return player.Character or player.CharacterAdded:Wait()
end

local function IsAlive(player)
    local character = player.Character
    if not character then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return humanoid and root and humanoid.Health > 0
end

local function IsTeamMate(player)
    if player == LocalPlayer then return true end
    if not Settings.ESP.TeamCheck and not Settings.Aimbot.TeamCheck then return false end
    local myTeam = LocalPlayer.Team
    local theirTeam = player.Team
    return myTeam and theirTeam and myTeam == theirTeam
end

local function GetClosestPlayer()
    local closest = nil
    local closestAngle = Settings.Aimbot.FOV
    local screenCenter = Camera.ViewportSize / 2
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and IsAlive(player) then
            if not IsTeamMate(player) then
                local character = player.Character
                local root = character:FindFirstChild("HumanoidRootPart")
                if root then
                    local distance = (root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if distance <= Settings.Aimbot.MaxRange then
                        local screenPos, onScreen = Camera:WorldToScreenPoint(root.Position)
                        if onScreen then
                            local angle = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                            if angle <= Settings.Aimbot.FOV then
                                if angle < closestAngle then
                                    closestAngle = angle
                                    closest = player
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    return closest
end

-- ESP Implementation
local function CreateESP(player)
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")
    local root = character:WaitForChild("HumanoidRootPart")
    
    local esp = {
        Box = Instance.new("Frame"),
        NameLabel = Instance.new("TextLabel"),
        HealthLabel = Instance.new("TextLabel"),
        DistanceLabel = Instance.new("TextLabel"),
        Player = player,
        Character = character,
        Humanoid = humanoid,
        Root = root
    }
    
    esp.Box.Size = UDim2.new(0, 100, 0, 150)
    esp.Box.BackgroundTransparency = 1
    esp.Box.BorderColor3 = Settings.ESP.Color
    esp.Box.BorderSizePixel = Settings.ESP.Thickness
    esp.Box.Visible = false
    esp.Box.Parent = ScreenGui
    
    esp.NameLabel.Size = UDim2.new(0, 100, 0, 20)
    esp.NameLabel.BackgroundTransparency = 1
    esp.NameLabel.Text = player.Name
    esp.NameLabel.TextColor3 = Settings.ESP.NameColor
    esp.NameLabel.Font = Enum.Font.GothamBold
    esp.NameLabel.TextSize = 12
    esp.NameLabel.Visible = false
    esp.NameLabel.Parent = ScreenGui
    
    esp.HealthLabel.Size = UDim2.new(0, 100, 0, 15)
    esp.HealthLabel.BackgroundTransparency = 1
    esp.HealthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
    esp.HealthLabel.Font = Enum.Font.Gotham
    esp.HealthLabel.TextSize = 10
    esp.HealthLabel.Visible = false
    esp.HealthLabel.Parent = ScreenGui
    
    esp.DistanceLabel.Size = UDim2.new(0, 100, 0, 15)
    esp.DistanceLabel.BackgroundTransparency = 1
    esp.DistanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    esp.DistanceLabel.Font = Enum.Font.Gotham
    esp.DistanceLabel.TextSize = 10
    esp.DistanceLabel.Visible = false
    esp.DistanceLabel.Parent = ScreenGui
    
    table.insert(ESPObjects, esp)
    
    -- Update loop
    RunService.RenderStepped:Connect(function()
        if not Settings.ESP.Enabled or not IsAlive(player) then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.HealthLabel.Visible = false
            esp.DistanceLabel.Visible = false
            return
        end
        
        if Settings.ESP.TeamCheck and IsTeamMate(player) then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.HealthLabel.Visible = false
            esp.DistanceLabel.Visible = false
            return
        end
        
        local rootPos = root.Position
        local distance = (rootPos - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
        
        if distance > Settings.ESP.MaxRange then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.HealthLabel.Visible = false
            esp.DistanceLabel.Visible = false
            return
        end
        
        local head = character:FindFirstChild("Head")
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        
        if not head or not torso then return end
        
        local headScreen, headOnScreen = Camera:WorldToScreenPoint(head.Position + Vector3.new(0, 0.5, 0))
        local torsoScreen, torsoOnScreen = Camera:WorldToScreenPoint(torso.Position)
        
        if not headOnScreen or not torsoOnScreen then
            esp.Box.Visible = false
            return
        end
        
        local height = math.abs(headScreen.Y - torsoScreen.Y) * 2.5
        local width = height * 0.6
        
        if Settings.ESP.Box then
            esp.Box.Size = UDim2.new(0, width, 0, height)
            esp.Box.Position = UDim2.new(0, torsoScreen.X - width / 2, 0, torsoScreen.Y - height / 2)
            esp.Box.BorderColor3 = Settings.ESP.Color
            esp.Box.BorderSizePixel = Settings.ESP.Thickness
            esp.Box.BackgroundTransparency = Settings.ESP.Transparency
            esp.Box.Visible = true
        else
            esp.Box.Visible = false
        end
        
        if Settings.ESP.Names then
            esp.NameLabel.Position = UDim2.new(0, torsoScreen.X - width / 2, 0, torsoScreen.Y - height / 2 - 20)
            esp.NameLabel.TextColor3 = Settings.ESP.NameColor
            esp.NameLabel.Visible = true
        else
            esp.NameLabel.Visible = false
        end
        
        if Settings.ESP.ShowHealth then
            local health = math.floor(humanoid.Health)
            local maxHealth = humanoid.MaxHealth
            local healthPercent = health / maxHealth
            local color = Color3.fromRGB(255 * (1 - healthPercent), 255 * healthPercent, 0)
            esp.HealthLabel.Text = health .. " HP"
            esp.HealthLabel.TextColor3 = color
            esp.HealthLabel.Position = UDim2.new(0, torsoScreen.X - width / 2, 0, torsoScreen.Y + height / 2)
            esp.HealthLabel.Visible = true
        else
            esp.HealthLabel.Visible = false
        end
        
        if Settings.ESP.ShowDistance then
            esp.DistanceLabel.Text = math.floor(distance) .. " studs"
            esp.DistanceLabel.Position = UDim2.new(0, torsoScreen.X - width / 2, 0, torsoScreen.Y + height / 2 + 15)
            esp.DistanceLabel.Visible = true
        else
            esp.DistanceLabel.Visible = false
        end
    end)
end

-- Aimbot Implementation
local function Aimbot()
    if not Settings.Aimbot.Enabled then return end
    
    local target = GetClosestPlayer()
    if target then
        local character = target.Character
        local part = character:FindFirstChild(Settings.Aimbot.LockPart)
        if part then
            local predictedPos = part.Position
            if Settings.Aimbot.Prediction > 0 then
                local velocity = part.Velocity or Vector3.new()
                predictedPos = part.Position + velocity * Settings.Aimbot.Prediction
            end
            
            if Settings.Aimbot.HitChance < 100 then
                if math.random(1, 100) > Settings.Aimbot.HitChance then
                    return
                end
            end
            
            if Settings.Aimbot.InstantSnap or Settings.Aimbot.Ragebot then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, predictedPos)
            else
                local currentLook = Camera.CFrame.LookVector
                local targetLook = (predictedPos - Camera.CFrame.Position).Unit
                local smoothLook = currentLook:Lerp(targetLook, Settings.Aimbot.Smoothness)
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + smoothLook)
            end
            
            if Settings.Aimbot.Triggerbot then
                local mousePos = Mouse.Hit.Position
                local distance = (mousePos - predictedPos).Magnitude
                if distance < 5 then
                    mouse1click()
                end
            end
        end
    end
end

-- Fly Implementation
local function Fly()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end
    
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)
    
    local bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.D = 50
    bodyGyro.P = 5000
    bodyGyro.Parent = root
    
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Parent = root
    
    local flyConnection = RunService.RenderStepped:Connect(function()
        if not Settings.Movement.Fly or not LocalPlayer.Character then
            bodyGyro:Destroy()
            bodyVelocity:Destroy()
            flyConnection:Disconnect()
            return
        end
        
        local moveDirection = Vector3.new()
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDirection = moveDirection + Camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - Camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - Camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + Camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            moveDirection = moveDirection - Vector3.new(0, 1, 0)
        end
        
        if moveDirection.Magnitude > 0 then
            moveDirection = moveDirection.Unit
        end
        
        bodyVelocity.Velocity = moveDirection * Settings.Movement.FlySpeed
        bodyGyro.CFrame = Camera.CFrame
    end)
end

-- Noclip
RunService.Stepped:Connect(function()
    if Settings.Movement.Noclip then
        local character = LocalPlayer.Character
        if character then
            for _, part in ipairs(character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if Settings.Movement.InfiniteJump then
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)

-- Fling
RunService.RenderStepped:Connect(function()
    if Settings.Fling.Enabled then
        local character = LocalPlayer.Character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                root.Velocity = Vector3.new(0, Settings.Fling.Speed, 0)
            end
        end
    end
end)

-- Anti Fling
RunService.Stepped:Connect(function()
    if Settings.Fling.AntiFling then
        local character = LocalPlayer.Character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                root.Velocity = Vector3.new()
                root.AssemblyLinearVelocity = Vector3.new()
            end
        end
    end
end)

-- Spinbot
RunService.RenderStepped:Connect(function()
    if Settings.Spinbot.Enabled then
        local character = LocalPlayer.Character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(Settings.Spinbot.Speed), 0)
            end
        end
    end
end)

-- CFrame Speed
RunService.RenderStepped:Connect(function()
    if Settings.CFrameSpeed.Enabled then
        local character = LocalPlayer.Character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                local moveDirection = Vector3.new()
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    moveDirection = moveDirection + Camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    moveDirection = moveDirection - Camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    moveDirection = moveDirection - Camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    moveDirection = moveDirection + Camera.CFrame.RightVector
                end
                
                if moveDirection.Magnitude > 0 then
                    root.CFrame = root.CFrame + moveDirection.Unit * Settings.CFrameSpeed.Speed * 0.01
                end
            end
        end
    end
end)

-- Teleport
Mouse.Button1Down:Connect(function()
    if Settings.Teleport.Enabled then
        local target = Mouse.Target
        if target then
            local character = LocalPlayer.Character
            if character then
                local root = character:FindFirstChild("HumanoidRootPart")
                if root then
                    root.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
                end
            end
        end
    end
end)

-- Hitbox Expander
RunService.Stepped:Connect(function()
    if Settings.Hitbox.Enabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local character = player.Character
                if character then
                    local parts = {
                        character:FindFirstChild("Head"),
                        character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso"),
                        character:FindFirstChild("Left Arm") or character:FindFirstChild("LeftUpperArm"),
                        character:FindFirstChild("Right Arm") or character:FindFirstChild("RightUpperArm"),
                        character:FindFirstChild("Left Leg") or character:FindFirstChild("LeftUpperLeg"),
                        character:FindFirstChild("Right Leg") or character:FindFirstChild("RightUpperLeg")
                    }
                    
                    for _, part in ipairs(parts) do
                        if part and part:IsA("BasePart") then
                            part.Size = part.Size * (1 + (Settings.Hitbox.Size - 1) * 0.1)
                        end
                    end
                end
            end
        end
    end
end)

-- Keybinds
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Settings.Aimbot.Keybind then
        Settings.Aimbot.Enabled = not Settings.Aimbot.Enabled
    end
    
    if input.KeyCode == Settings.Movement.FlyKeybind then
        Settings.Movement.Fly = not Settings.Movement.Fly
        if Settings.Movement.Fly then
            Fly()
        end
    end
    
    if input.KeyCode == Settings.Teleport.Keybind then
        Settings.Teleport.Enabled = not Settings.Teleport.Enabled
    end
    
    if input.KeyCode == Settings.ObjectAimbot.Keybind then
        Settings.ObjectAimbot.Enabled = not Settings.ObjectAimbot.Enabled
    end
end)

-- Main loop
RunService.RenderStepped:Connect(function()
    if Settings.Aimbot.Enabled then
        Aimbot()
    end
    
    -- Update FOV circle
    if FOVCircle and Settings.Aimbot.ShowFOV then
        local center = Camera.ViewportSize / 2
        FOVCircle.Position = UDim2.new(0, center.X - Settings.Aimbot.FOV, 0, center.Y - Settings.Aimbot.FOV)
        FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV * 2, 0, Settings.Aimbot.FOV * 2)
    end
end)

-- Player added
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        CreateESP(player)
    end)
end)

-- Existing players
for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        if player.Character then
            task.wait(0.5)
            CreateESP(player)
        end
    end
end

-- Set first tab as active
if TabButtons[1] then
    TabButtons[1].BackgroundColor3 = Color3.fromRGB(170, 0, 255)
    TabButtons[1].TextColor3 = Color3.fromRGB(0, 0, 0)
end
if TabFrames[1] then
    TabFrames[1].Visible = true
end
