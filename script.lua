--[[
    NEBULA X - Advanced Roblox Executor Script
    For Solara Executor
    Black & Purple Sleek GUI
]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Settings
local Settings = {
    ESP = {
        Enabled = false,
        Box = true,
        Names = true,
        Tracers = false,
        Skeleton = false,
        TeamCheck = true,
        MaxRange = 1000,
        Color = Color3.fromRGB(170, 0, 255),
        BoxColor = Color3.fromRGB(170, 0, 255),
        NameColor = Color3.fromRGB(255, 255, 255),
        TracerColor = Color3.fromRGB(170, 0, 255),
        SkeletonColor = Color3.fromRGB(170, 0, 255),
        Transparency = 0.5,
        Thickness = 1,
        ShowDistance = true,
        ShowHealth = true,
        ShowName = true,
        Preview = true
    },
    
    Aimbot = {
        Enabled = false,
        TeamCheck = true,
        FOV = 90,
        MaxRange = 500,
        Prediction = 0.15,
        Smoothness = 0.2,
        InstantSnap = false,
        Ragebot = false,
        Legitbot = true,
        Triggerbot = false,
        WallPenetration = false,
        HitChance = 95,
        Keybind = Enum.KeyCode.F,
        LockPart = "Head",
        ShowFOV = true,
        FOVColor = Color3.fromRGB(170, 0, 255),
        FOVTransparency = 0.5,
        FOVThickness = 1
    },
    
    Hitbox = {
        Enabled = false,
        Size = 5,
        ExpandHead = true,
        ExpandTorso = true,
        ExpandLimbs = true
    },
    
    Movement = {
        Fly = false,
        FlySpeed = 50,
        SwimFly = false,
        Noclip = false,
        InfiniteJump = false,
        FlyKeybind = Enum.KeyCode.X
    },
    
    Fling = {
        Enabled = false,
        WalkFling = false,
        AntiFling = false,
        Speed = 100
    },
    
    Spinbot = {
        Enabled = false,
        Speed = 100
    },
    
    CFrameSpeed = {
        Enabled = false,
        Speed = 100
    },
    
    Combat = {
        HitSounds = false,
        HitMarkers = false,
        NoRecoil = false,
        AimAssist = false,
        SilentAim = false,
        HitSoundId = "rbxassetid://9113085178",
        HitMarkerSound = "rbxassetid://9113085178"
    },
    
    Teleport = {
        Enabled = false,
        Keybind = Enum.KeyCode.T
    },
    
    ObjectESP = {
        Enabled = false,
        MaxRange = 500,
        Color = Color3.fromRGB(255, 170, 0),
        ShowDistance = true,
        ShowName = true,
        Include = {"Crate", "Chest", "DroppedItem", "Tool", "Money"}
    },
    
    ObjectAimbot = {
        Enabled = false,
        FOV = 90,
        MaxRange = 500,
        Keybind = Enum.KeyCode.G,
        Include = {"Crate", "Chest", "DroppedItem", "Tool", "Money"}
    }
}

-- Variables
local ESPObjects = {}
local ObjectESPObjects = {}
local HitboxConnections = {}
local FOVCircle
local HitMarkerGUI
local FlyConnection
local SpinConnection
local CFrameConnection
local FlingConnection
local WalkFlingConnection
local AntiFlingConnection
local NoRecoilConnection
local AimAssistConnection
local TriggerConnection

-- UI Elements
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local TitleBar = Instance.new("Frame")
local TitleText = Instance.new("TextLabel")
local CloseButton = Instance.new("TextButton")
local MinimizeButton = Instance.new("TextButton")
local TabContainer = Instance.new("Frame")
local TabButtons = {}
local TabFrames = {}
local CurrentTab = "Combat"

-- Notification system
local NotificationHolder = Instance.new("Frame")
local Notifications = {}

-- Functions
local function CreateNotification(title, text, duration)
    duration = duration or 3
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 250, 0, 60)
    notif.Position = UDim2.new(1, -270, 0, 10)
    notif.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    notif.BorderSizePixel = 0
    notif.BackgroundTransparency = 0
    notif.Parent = NotificationHolder
    
    local notifTitle = Instance.new("TextLabel")
    notifTitle.Size = UDim2.new(1, -20, 0, 25)
    notifTitle.Position = UDim2.new(0, 10, 0, 5)
    notifTitle.BackgroundTransparency = 1
    notifTitle.Text = title
    notifTitle.TextColor3 = Color3.fromRGB(170, 0, 255)
    notifTitle.Font = Enum.Font.GothamBold
    notifTitle.TextSize = 14
    notifTitle.TextXAlignment = Enum.TextXAlignment.Left
    notifTitle.Parent = notif
    
    local notifText = Instance.new("TextLabel")
    notifText.Size = UDim2.new(1, -20, 0, 25)
    notifText.Position = UDim2.new(0, 10, 0, 30)
    notifText.BackgroundTransparency = 1
    notifText.Text = text
    notifText.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifText.Font = Enum.Font.Gotham
    notifText.TextSize = 12
    notifText.TextXAlignment = Enum.TextXAlignment.Left
    notifText.TextWrapped = true
    notifText.Parent = notif
    
    -- Animation
    notif.Position = UDim2.new(1, 0, 0, 10)
    local slideIn = TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(1, -270, 0, 10)
    })
    slideIn:Play()
    
    task.delay(duration, function()
        local slideOut = TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 0, 0, 10)
        })
        slideOut:Play()
        slideOut.Completed:Connect(function()
            notif:Destroy()
        end)
    end)
end

-- UI Creation
local function CreateTab(name, icon)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 80, 0, 30)
    button.Position = UDim2.new(0, 5 + (#TabButtons * 85), 0, 5)
    button.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    button.BorderSizePixel = 0
    button.Text = icon .. " " .. name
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
        callback(enabled)
    end)
    
    return toggle, function() return enabled end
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
    
    local dragging = false
    local value = default
    
    local function update(input)
        local pos = input.Position.X - bar.AbsolutePosition.X
        local percent = math.clamp(pos / bar.AbsoluteSize.X, 0, 1)
        value = math.floor(min + (max - min) * percent)
        fill.Size = UDim2.new(percent, 0, 1, 0)
        valueLabel.Text = tostring(value) .. suffix
        callback(value)
    end
    
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    return slider, function() return value end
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
    local currentKey = default
    
    button.MouseButton1Click:Connect(function()
        waiting = true
        button.Text = "..."
        button.TextColor3 = Color3.fromRGB(170, 0, 255)
    end)
    
    UserInputService.InputBegan:Connect(function(input)
        if waiting then
            if input.KeyCode ~= Enum.KeyCode.Unknown then
                currentKey = input.KeyCode
                button.Text = currentKey.Name
                button.TextColor3 = Color3.fromRGB(255, 255, 255)
                waiting = false
                callback(currentKey)
            end
        end
    end)
    
    return keybind, function() return currentKey end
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
                    callback(option)
                end)
            end
            dropdownList.Size = UDim2.new(0, 60, 0, #options * 25)
        end
    end)
    
    return dropdown, function() return currentValue end
end

local function CreateColorPicker(parent, name, default, callback)
    local colorPicker = Instance.new("Frame")
    colorPicker.Size = UDim2.new(1, -20, 0, 35)
    colorPicker.Position = UDim2.new(0, 10, 0, 40)
    colorPicker.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    colorPicker.BorderSizePixel = 0
    colorPicker.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 150, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = colorPicker
    
    local colorButton = Instance.new("TextButton")
    colorButton.Size = UDim2.new(0, 30, 0, 20)
    colorButton.Position = UDim2.new(1, -40, 0.5, -10)
    colorButton.BackgroundColor3 = default
    colorButton.BorderSizePixel = 0
    colorButton.Text = ""
    colorButton.Parent = colorPicker
    
    local currentColor = default
    
    colorButton.MouseButton1Click:Connect(function()
        -- Simple color picker (presets)
        local presets = {
            Color3.fromRGB(255, 0, 0),
            Color3.fromRGB(0, 255, 0),
            Color3.fromRGB(0, 0, 255),
            Color3.fromRGB(255, 255, 0),
            Color3.fromRGB(255, 0, 255),
            Color3.fromRGB(0, 255, 255),
            Color3.fromRGB(255, 255, 255),
            Color3.fromRGB(170, 0, 255),
            Color3.fromRGB(255, 128, 0),
            Color3.fromRGB(0, 255, 128)
        }
        
        local pickerFrame = Instance.new("Frame")
        pickerFrame.Size = UDim2.new(0, 120, 0, 110)
        pickerFrame.Position = UDim2.new(0, 0, 1, 5)
        pickerFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        pickerFrame.BorderSizePixel = 0
        pickerFrame.Parent = colorPicker
        
        for i, color in ipairs(presets) do
            local preset = Instance.new("TextButton")
            preset.Size = UDim2.new(0, 25, 0, 25)
            preset.Position = UDim2.new(0, ((i - 1) % 4) * 30, 0, math.floor((i - 1) / 4) * 30)
            preset.BackgroundColor3 = color
            preset.BorderSizePixel = 0
            preset.Text = ""
            preset.Parent = pickerFrame
            
            preset.MouseButton1Click:Connect(function()
                currentColor = color
                colorButton.BackgroundColor3 = color
                pickerFrame:Destroy()
                callback(color)
            end)
        end
    end)
    
    return colorPicker, function() return currentColor end
end

-- Create GUI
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
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

TitleText.Size = UDim2.new(0, 200, 1, 0)
TitleText.Position = UDim2.new(0, 10, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "NEBULA X"
TitleText.TextColor3 = Color3.fromRGB(0, 0, 0)
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 18
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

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

MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
MinimizeButton.Position = UDim2.new(1, -70, 0, 2.5)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
MinimizeButton.BackgroundTransparency = 0.3
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Text = "-"
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextSize = 14
MinimizeButton.Parent = TitleBar

local minimized = false
MinimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        MainFrame:TweenSize(UDim2.new(0, 700, 0, 35), "Out", "Quad", 0.3)
    else
        MainFrame:TweenSize(UDim2.new(0, 700, 0, 500), "Out", "Quad", 0.3)
    end
end)

-- Tab Container
TabContainer.Size = UDim2.new(1, 0, 0, 40)
TabContainer.Position = UDim2.new(0, 0, 0, 35)
TabContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

-- Notification Holder
NotificationHolder.Size = UDim2.new(0, 300, 1, 0)
NotificationHolder.Position = UDim2.new(1, -300, 0, 0)
NotificationHolder.BackgroundTransparency = 1
NotificationHolder.Parent = ScreenGui

-- Create Tabs
local CombatTab = CreateTab("Combat", "⚔")
local VisualsTab = CreateTab("Visuals", "👁")
local MovementTab = CreateTab("Movement", "🏃")
local ExploitTab = CreateTab("Exploits", "💥")
local MiscTab = CreateTab("Misc", "⚙")

-- COMBAT TAB
CreateSection(CombatTab, "AIMBOT")

CreateToggle(CombatTab, "Aimbot Enabled", false, function(v)
    Settings.Aimbot.Enabled = v
    if v then
        CreateNotification("Aimbot", "Enabled", 2)
    end
end)

CreateToggle(CombatTab, "Team Check", true, function(v)
    Settings.Aimbot.TeamCheck = v
end)

CreateToggle(CombatTab, "Ragebot", false, function(v)
    Settings.Aimbot.Ragebot = v
    if v then
        Settings.Aimbot.Legitbot = false
        Settings.Aimbot.InstantSnap = true
        CreateNotification("Aimbot", "Ragebot mode enabled", 2)
    end
end)

CreateToggle(CombatTab, "Legitbot", true, function(v)
    Settings.Aimbot.Legitbot = v
    if v then
        Settings.Aimbot.Ragebot = false
    end
end)

CreateToggle(CombatTab, "Triggerbot", false, function(v)
    Settings.Aimbot.Triggerbot = v
    if v then
        Settings.Aimbot.Enabled = true
        CreateNotification("Aimbot", "Triggerbot enabled - aim at target to shoot", 3)
    end
end)

CreateToggle(CombatTab, "Instant Snap", false, function(v)
    Settings.Aimbot.InstantSnap = v
end)

CreateToggle(CombatTab, "Show FOV Circle", true, function(v)
    Settings.Aimbot.ShowFOV = v
    if FOVCircle then
        FOVCircle.Visible = v
    end
end)

CreateSlider(CombatTab, "FOV Size", 10, 360, 90, "°", function(v)
    Settings.Aimbot.FOV = v
    if FOVCircle then
        FOVCircle.Size = UDim2.new(0, v * 2, 0, v * 2)
    end
end)

CreateSlider(CombatTab, "Max Range", 10, 1000, 500, " studs", function(v)
    Settings.Aimbot.MaxRange = v
end)

CreateSlider(CombatTab, "Prediction", 0, 100, 15, "%", function(v)
    Settings.Aimbot.Prediction = v / 100
end)

CreateSlider(CombatTab, "Smoothness", 0, 100, 20, "%", function(v)
    Settings.Aimbot.Smoothness = v / 100
end)

CreateSlider(CombatTab, "Hit Chance", 0, 100, 95, "%", function(v)
    Settings.Aimbot.HitChance = v
end)

CreateDropdown(CombatTab, "Aim Part", {"Head", "Torso", "HumanoidRootPart"}, "Head", function(v)
    Settings.Aimbot.LockPart = v
end)

CreateKeybind(CombatTab, "Aimbot Keybind", Enum.KeyCode.F, function(key)
    Settings.Aimbot.Keybind = key
    CreateNotification("Keybind", "Aimbot set to " .. key.Name, 2)
end)

CreateSection(CombatTab, "HITBOX")

CreateToggle(CombatTab, "Hitbox Expander", false, function(v)
    Settings.Hitbox.Enabled = v
    if v then
        CreateNotification("Hitbox", "Expander enabled", 2)
    end
end)

CreateSlider(CombatTab, "Hitbox Size", 1, 10, 5, "x", function(v)
    Settings.Hitbox.Size = v
end)

CreateToggle(CombatTab, "Expand Head", true, function(v)
    Settings.Hitbox.ExpandHead = v
end)

CreateToggle(CombatTab, "Expand Torso", true, function(v)
    Settings.Hitbox.ExpandTorso = v
end)

CreateToggle(CombatTab, "Expand Limbs", true, function(v)
    Settings.Hitbox.ExpandLimbs = v
end)

CreateSection(CombatTab, "COMBAT")

CreateToggle(CombatTab, "Hit Sounds", false, function(v)
    Settings.Combat.HitSounds = v
    if v then
        CreateNotification("Combat", "Hit sounds enabled", 2)
    end
end)

CreateToggle(CombatTab, "Hit Markers", false, function(v)
    Settings.Combat.HitMarkers = v
    if v then
        CreateNotification("Combat", "Hit markers enabled", 2)
    end
end)

CreateToggle(CombatTab, "No Recoil", false, function(v)
    Settings.Combat.NoRecoil = v
    if v then
        CreateNotification("Combat", "No recoil enabled", 2)
    end
end)

CreateToggle(CombatTab, "Aim Assist", false, function(v)
    Settings.Combat.AimAssist = v
    if v then
        CreateNotification("Combat", "Aim assist enabled", 2)
    end
end)

CreateToggle(CombatTab, "Silent Aim", false, function(v)
    Settings.Combat.SilentAim = v
    if v then
        CreateNotification("Combat", "Silent aim enabled", 2)
    end
end)

CreateToggle(CombatTab, "Wall Penetration", false, function(v)
    Settings.Aimbot.WallPenetration = v
end)

-- VISUALS TAB
CreateSection(VisualsTab, "ESP")

CreateToggle(VisualsTab, "ESP Enabled", false, function(v)
    Settings.ESP.Enabled = v
    if v then
        CreateNotification("ESP", "Enabled", 2)
    end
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

CreateSlider(VisualsTab, "ESP Max Range", 10, 1000, 1000, " studs", function(v)
    Settings.ESP.MaxRange = v
end)

CreateSlider(VisualsTab, "ESP Transparency", 0, 100, 50, "%", function(v)
    Settings.ESP.Transparency = v / 100
end)

CreateSlider(VisualsTab, "ESP Thickness", 1, 5, 1, "px", function(v)
    Settings.ESP.Thickness = v
end)

CreateColorPicker(VisualsTab, "ESP Color", Settings.ESP.Color, function(color)
    Settings.ESP.Color = color
    Settings.ESP.BoxColor = color
    Settings.ESP.TracerColor = color
    Settings.ESP.SkeletonColor = color
end)

CreateColorPicker(VisualsTab, "Name Color", Settings.ESP.NameColor, function(color)
    Settings.ESP.NameColor = color
end)

CreateSection(VisualsTab, "ESP PREVIEW")

-- ESP Preview with character
local PreviewFrame = Instance.new("Frame")
PreviewFrame.Size = UDim2.new(1, -20, 0, 200)
PreviewFrame.Position = UDim2.new(0, 10, 0, 40)
PreviewFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
PreviewFrame.BorderSizePixel = 0
PreviewFrame.Parent = VisualsTab

local PreviewTitle = Instance.new("TextLabel")
PreviewTitle.Size = UDim2.new(1, -20, 0, 25)
PreviewTitle.Position = UDim2.new(0, 10, 0, 5)
PreviewTitle.BackgroundTransparency = 1
PreviewTitle.Text = "ESP Preview"
PreviewTitle.TextColor3 = Color3.fromRGB(170, 0, 255)
PreviewTitle.Font = Enum.Font.GothamBold
PreviewTitle.TextSize = 14
PreviewTitle.TextXAlignment = Enum.TextXAlignment.Left
PreviewTitle.Parent = PreviewFrame

-- Create preview character
local PreviewCharacter = Instance.new("Model")
PreviewCharacter.Name = "PreviewCharacter"
PreviewCharacter.Parent = PreviewFrame

local PreviewHead = Instance.new("Part")
PreviewHead.Name = "Head"
PreviewHead.Size = Vector3.new(2, 1, 1)
PreviewHead.Position = Vector3.new(0, 5, 0)
PreviewHead.Anchored = true
PreviewHead.CanCollide = false
PreviewHead.BrickColor = BrickColor.new("Really black")
PreviewHead.Parent = PreviewCharacter

local PreviewTorso = Instance.new("Part")
PreviewTorso.Name = "Torso"
PreviewTorso.Size = Vector3.new(2, 2, 1)
PreviewTorso.Position = Vector3.new(0, 3, 0)
PreviewTorso.Anchored = true
PreviewTorso.CanCollide = false
PreviewTorso.BrickColor = BrickColor.new("Really black")
PreviewTorso.Parent = PreviewCharacter

local PreviewLeftArm = Instance.new("Part")
PreviewLeftArm.Name = "Left Arm"
PreviewLeftArm.Size = Vector3.new(1, 2, 1)
PreviewLeftArm.Position = Vector3.new(-1.5, 3, 0)
PreviewLeftArm.Anchored = true
PreviewLeftArm.CanCollide = false
PreviewLeftArm.BrickColor = BrickColor.new("Really black")
PreviewLeftArm.Parent = PreviewCharacter

local PreviewRightArm = Instance.new("Part")
PreviewRightArm.Name = "Right Arm"
PreviewRightArm.Size = Vector3.new(1, 2, 1)
PreviewRightArm.Position = Vector3.new(1.5, 3, 0)
PreviewRightArm.Anchored = true
PreviewRightArm.CanCollide = false
PreviewRightArm.BrickColor = BrickColor.new("Really black")
PreviewRightArm.Parent = PreviewCharacter

local PreviewLeftLeg = Instance.new("Part")
PreviewLeftLeg.Name = "Left Leg"
PreviewLeftLeg.Size = Vector3.new(1, 2, 1)
PreviewLeftLeg.Position = Vector3.new(-0.5, 1, 0)
PreviewLeftLeg.Anchored = true
PreviewLeftLeg.CanCollide = false
PreviewLeftLeg.BrickColor = BrickColor.new("Really black")
PreviewLeftLeg.Parent = PreviewCharacter

local PreviewRightLeg = Instance.new("Part")
PreviewRightLeg.Name = "Right Leg"
PreviewRightLeg.Size = Vector3.new(1, 2, 1)
PreviewRightLeg.Position = Vector3.new(0.5, 1, 0)
PreviewRightLeg.Anchored = true
PreviewRightLeg.CanCollide = false
PreviewRightLeg.BrickColor = BrickColor.new("Really black")
PreviewRightLeg.Parent = PreviewCharacter

-- Preview ESP box
local PreviewBox = Instance.new("Frame")
PreviewBox.Size = UDim2.new(0, 100, 0, 150)
PreviewBox.Position = UDim2.new(0.5, -50, 0.5, -75)
PreviewBox.BackgroundTransparency = 1
PreviewBox.BorderColor3 = Settings.ESP.BoxColor
PreviewBox.BorderSizePixel = 2
PreviewBox.Parent = PreviewFrame

local PreviewName = Instance.new("TextLabel")
PreviewName.Size = UDim2.new(0, 100, 0, 20)
PreviewName.Position = UDim2.new(0.5, -50, 0.5, -95)
PreviewName.BackgroundTransparency = 1
PreviewName.Text = "PlayerName"
PreviewName.TextColor3 = Settings.ESP.NameColor
PreviewName.Font = Enum.Font.Gotham
PreviewName.TextSize = 12
PreviewName.Parent = PreviewFrame

local PreviewDistance = Instance.new("TextLabel")
PreviewDistance.Size = UDim2.new(0, 100, 0, 20)
PreviewDistance.Position = UDim2.new(0.5, -50, 0.5, 80)
PreviewDistance.BackgroundTransparency = 1
PreviewDistance.Text = "100 studs"
PreviewDistance.TextColor3 = Color3.fromRGB(255, 255, 255)
PreviewDistance.Font = Enum.Font.Gotham
PreviewDistance.TextSize = 10
PreviewDistance.Parent = PreviewFrame

-- Update preview colors
local function UpdatePreview()
    PreviewBox.BorderColor3 = Settings.ESP.BoxColor
    PreviewName.TextColor3 = Settings.ESP.NameColor
    PreviewBox.Visible = Settings.ESP.Box
    PreviewName.Visible = Settings.ESP.Names
end

-- Connect color changes to preview
local oldBoxColor = Settings.ESP.BoxColor
local oldNameColor = Settings.ESP.NameColor

RunService.RenderStepped:Connect(function()
    if Settings.ESP.BoxColor ~= oldBoxColor or Settings.ESP.NameColor ~= oldNameColor then
        oldBoxColor = Settings.ESP.BoxColor
        oldNameColor = Settings.ESP.NameColor
        UpdatePreview()
    end
end)

-- MOVEMENT TAB
CreateSection(MovementTab, "MOVEMENT")

CreateToggle(MovementTab, "Fly", false, function(v)
    Settings.Movement.Fly = v
    if v then
        Settings.Movement.SwimFly = false
        CreateNotification("Movement", "Fly enabled - press " .. Settings.Movement.FlyKeybind.Name .. " to toggle", 3)
    end
end)

CreateToggle(MovementTab, "Swim Fly", false, function(v)
    Settings.Movement.SwimFly = v
    if v then
        Settings.Movement.Fly = false
        CreateNotification("Movement", "Swim fly enabled", 2)
    end
end)

CreateToggle(MovementTab, "Noclip", false, function(v)
    Settings.Movement.Noclip = v
    if v then
        CreateNotification("Movement", "Noclip enabled", 2)
    end
end)

CreateToggle(MovementTab, "Infinite Jump", false, function(v)
    Settings.Movement.InfiniteJump = v
    if v then
        CreateNotification("Movement", "Infinite jump enabled", 2)
    end
end)

CreateSlider(MovementTab, "Fly Speed", 1, 200, 50, " studs/s", function(v)
    Settings.Movement.FlySpeed = v
end)

CreateKeybind(MovementTab, "Fly Keybind", Enum.KeyCode.X, function(key)
    Settings.Movement.FlyKeybind = key
    CreateNotification("Keybind", "Fly set to " .. key.Name, 2)
end)

CreateSection(MovementTab, "FLING")

CreateToggle(MovementTab, "Fling", false, function(v)
    Settings.Fling.Enabled = v
    if v then
        CreateNotification("Fling", "Fling enabled", 2)
    end
end)

CreateToggle(MovementTab, "Walk Fling", false, function(v)
    Settings.Fling.WalkFling = v
    if v then
        CreateNotification("Fling", "Walk fling enabled", 2)
    end
end)

CreateToggle(MovementTab, "Anti Fling", false, function(v)
    Settings.Fling.AntiFling = v
    if v then
        CreateNotification("Fling", "Anti fling enabled", 2)
    end
end)

CreateSlider(MovementTab, "Fling Speed", 10, 500, 100, "", function(v)
    Settings.Fling.Speed = v
end)

CreateSection(MovementTab, "OTHER")

CreateToggle(MovementTab, "Spinbot", false, function(v)
    Settings.Spinbot.Enabled = v
    if v then
        CreateNotification("Movement", "Spinbot enabled", 2)
    end
end)

CreateSlider(MovementTab, "Spin Speed", 10, 360, 100, "°/s", function(v)
    Settings.Spinbot.Speed = v
end)

CreateToggle(MovementTab, "CFrame Speed", false, function(v)
    Settings.CFrameSpeed.Enabled = v
    if v then
        CreateNotification("Movement", "CFrame speed enabled", 2)
    end
end)

CreateSlider(MovementTab, "CFrame Speed Value", 1, 500, 100, "x", function(v)
    Settings.CFrameSpeed.Speed = v
end)

CreateToggle(MovementTab, "Teleport", false, function(v)
    Settings.Teleport.Enabled = v
    if v then
        CreateNotification("Teleport", "Click on a player to teleport", 3)
    end
end)

-- EXPLOITS TAB
CreateSection(ExploitTab, "EXPLOITS")

CreateToggle(ExploitTab, "Infinite Yield", false, function(v)
    if v then
        CreateNotification("Exploit", "Loading Infinite Yield...", 2)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
        CreateNotification("Exploit", "Infinite Yield loaded!", 2)
    end
end)

CreateToggle(ExploitTab, "Remote Spy", false, function(v)
    if v then
        CreateNotification("Exploit", "Remote spy not available", 2)
    end
end)

CreateToggle(ExploitTab, "ESP for Tools", false, function(v)
    Settings.ObjectESP.Enabled = v
    if v then
        CreateNotification("Exploit", "Tool ESP enabled", 2)
    end
end)

CreateToggle(ExploitTab, "Aimbot for Tools", false, function(v)
    Settings.ObjectAimbot.Enabled = v
    if v then
        CreateNotification("Exploit", "Tool aimbot enabled", 2)
    end
end)

CreateToggle(ExploitTab, "Bypass Anti-Cheat", false, function(v)
    if v then
        CreateNotification("Exploit", "Anti-cheat bypass not available", 2)
    end
end)

CreateToggle(ExploitTab, "Speed Hack", false, function(v)
    if v then
        CreateNotification("Exploit", "Speed hack not available", 2)
    end
end)

CreateToggle(ExploitTab, "Jump Power", false, function(v)
    if v then
        CreateNotification("Exploit", "Jump power not available", 2)
    end
end)

-- MISC TAB
CreateSection(MiscTab, "MISC")

CreateToggle(MiscTab, "ESP for Objects", false, function(v)
    Settings.ObjectESP.Enabled = v
end)

CreateToggle(MiscTab, "Aimbot for Objects", false, function(v)
    Settings.ObjectAimbot.Enabled = v
end)

CreateSlider(MiscTab, "Object ESP Range", 10, 1000, 500, " studs", function(v)
    Settings.ObjectESP.MaxRange = v
end)

CreateSlider(MiscTab, "Object Aimbot Range", 10, 1000, 500, " studs", function(v)
    Settings.ObjectAimbot.MaxRange = v
end)

CreateSlider(MiscTab, "Object Aimbot FOV", 10, 360, 90, "°", function(v)
    Settings.ObjectAimbot.FOV = v
end)

CreateColorPicker(MiscTab, "Object ESP Color", Settings.ObjectESP.Color, function(color)
    Settings.ObjectESP.Color = color
end)

-- Initialize FOV Circle
FOVCircle = Instance.new("Frame")
FOVCircle.Name = "FOVCircle"
FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV * 2, 0, Settings.Aimbot.FOV * 2)
FOVCircle.Position = UDim2.new(0.5, -Settings.Aimbot.FOV, 0.5, -Settings.Aimbot.FOV)
FOVCircle.BackgroundTransparency = 1
FOVCircle.BorderColor3 = Settings.Aimbot.FOVColor
FOVCircle.BorderSizePixel = 2
FOVCircle.Visible = Settings.Aimbot.ShowFOV
FOVCircle.Parent = ScreenGui

-- Update FOV circle position
RunService.RenderStepped:Connect(function()
    if FOVCircle and Settings.Aimbot.ShowFOV then
        local center = Camera.ViewportSize / 2
        FOVCircle.Position = UDim2.new(0, center.X - Settings.Aimbot.FOV, 0, center.Y - Settings.Aimbot.FOV)
        FOVCircle.Size = UDim2.new(0, Settings.Aimbot.FOV * 2, 0, Settings.Aimbot.FOV * 2)
    end
end)

-- Helper Functions
local function GetCharacter(player)
    return player.Character or player.CharacterAdded:Wait()
end

local function GetHumanoid(character)
    return character:FindFirstChildOfClass("Humanoid")
end

local function GetHumanoidRootPart(character)
    return character:FindFirstChild("HumanoidRootPart")
end

local function IsAlive(player)
    local character = player.Character
    if not character then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return humanoid and root and humanoid.Health > 0
end

local function IsTeamMate(player)
    if not Settings.ESP.TeamCheck and not Settings.Aimbot.TeamCheck then return false end
    if player == LocalPlayer then return true end
    local myTeam = LocalPlayer.Team
    local theirTeam = player.Team
    return myTeam and theirTeam and myTeam == theirTeam
end

local function IsVisible(part)
    if not Settings.Aimbot.WallPenetration then return true end
    local origin = Camera.CFrame.Position
    local target = part.Position
    local direction = (target - origin).Unit
    local ray = Ray.new(origin, direction * (target - origin).Magnitude)
    local hit, _ = Workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    return hit == nil or hit:IsDescendantOf(part.Parent)
end

local function GetClosestPlayer()
    local closest = nil
    local closestDistance = Settings.Aimbot.MaxRange
    local closestAngle = Settings.Aimbot.FOV
    local mousePos = Vector2.new(Mouse.X, Mouse.Y)
    local screenCenter = Camera.ViewportSize / 2
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and IsAlive(player) then
            if not IsTeamMate(player) then
                local character = player.Character
                local root = GetHumanoidRootPart(character)
                if root then
                    local distance = (root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if distance <= Settings.Aimbot.MaxRange then
                        local screenPos, onScreen = Camera:WorldToScreenPoint(root.Position)
                        if onScreen then
                            local angle = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                            if angle <= Settings.Aimbot.FOV then
                                if IsVisible(root) then
                                    if angle < closestAngle then
                                        closestAngle = angle
                                        closest = player
                                        closestDistance = distance
                                    end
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

local function GetClosestObject()
    local closest = nil
    local closestDistance = Settings.ObjectAimbot.MaxRange
    local closestAngle = Settings.ObjectAimbot.FOV
    local screenCenter = Camera.ViewportSize / 2
    
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("BasePart") and obj.Name ~= "Baseplate" then
            local name = obj.Name
            for _, keyword in ipairs(Settings.ObjectAimbot.Include) do
                if string.find(string.lower(name), string.lower(keyword)) then
                    local distance = (obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if distance <= Settings.ObjectAimbot.MaxRange then
                        local screenPos, onScreen = Camera:WorldToScreenPoint(obj.Position)
                        if onScreen then
                            local angle = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                            if angle <= Settings.ObjectAimbot.FOV then
                                if angle < closestAngle then
                                    closestAngle = angle
                                    closest = obj
                                    closestDistance = distance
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
        Tracer = Instance.new("Frame"),
        SkeletonLines = {},
        Player = player,
        Character = character,
        Humanoid = humanoid,
        Root = root
    }
    
    esp.Box.Size = UDim2.new(0, 100, 0, 150)
    esp.Box.BackgroundTransparency = 1
    esp.Box.BorderColor3 = Settings.ESP.BoxColor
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
    esp.HealthLabel.Text = "100 HP"
    esp.HealthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
    esp.HealthLabel.Font = Enum.Font.Gotham
    esp.HealthLabel.TextSize = 10
    esp.HealthLabel.Visible = false
    esp.HealthLabel.Parent = ScreenGui
    
    esp.DistanceLabel.Size = UDim2.new(0, 100, 0, 15)
    esp.DistanceLabel.BackgroundTransparency = 1
    esp.DistanceLabel.Text = "0 studs"
    esp.DistanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    esp.DistanceLabel.Font = Enum.Font.Gotham
    esp.DistanceLabel.TextSize = 10
    esp.DistanceLabel.Visible = false
    esp.DistanceLabel.Parent = ScreenGui
    
    esp.Tracer.Size = UDim2.new(0, 2, 0, 2)
    esp.Tracer.BackgroundColor3 = Settings.ESP.TracerColor
    esp.Tracer.BorderSizePixel = 0
    esp.Tracer.Visible = false
    esp.Tracer.Parent = ScreenGui
    
    -- Create skeleton lines
    local skeletonParts = {
        {"Head", "Torso"},
        {"Torso", "Left Arm"},
        {"Torso", "Right Arm"},
        {"Torso", "Left Leg"},
        {"Torso", "Right Leg"}
    }
    
    for _, pair in ipairs(skeletonParts) do
        local line = Instance.new("Frame")
        line.Size = UDim2.new(0, 2, 0, 2)
        line.BackgroundColor3 = Settings.ESP.SkeletonColor
        line.BorderSizePixel = 0
        line.Visible = false
        line.Parent = ScreenGui
        esp.SkeletonLines[pair[1] .. "_" .. pair[2]] = line
    end
    
    table.insert(ESPObjects, esp)
    
    -- Update loop
    RunService.RenderStepped:Connect(function()
        if not Settings.ESP.Enabled then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.HealthLabel.Visible = false
            esp.DistanceLabel.Visible = false
            esp.Tracer.Visible = false
            for _, line in pairs(esp.SkeletonLines) do
                line.Visible = false
            end
            return
        end
        
        if not IsAlive(player) then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.HealthLabel.Visible = false
            esp.DistanceLabel.Visible = false
            esp.Tracer.Visible = false
            for _, line in pairs(esp.SkeletonLines) do
                line.Visible = false
            end
            return
        end
        
        if Settings.ESP.TeamCheck and IsTeamMate(player) then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.HealthLabel.Visible = false
            esp.DistanceLabel.Visible = false
            esp.Tracer.Visible = false
            for _, line in pairs(esp.SkeletonLines) do
                line.Visible = false
            end
            return
        end
        
        local rootPos = root.Position
        local distance = (rootPos - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
        
        if distance > Settings.ESP.MaxRange then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.HealthLabel.Visible = false
            esp.DistanceLabel.Visible = false
            esp.Tracer.Visible = false
            for _, line in pairs(esp.SkeletonLines) do
                line.Visible = false
            end
            return
        end
        
        -- Get screen positions
        local headPos = character:FindFirstChild("Head")
        local torsoPos = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        
        if not headPos or not torsoPos then return end
        
        local headScreen, headOnScreen = Camera:WorldToScreenPoint(headPos.Position + Vector3.new(0, 0.5, 0))
        local torsoScreen, torsoOnScreen = Camera:WorldToScreenPoint(torsoPos.Position)
        
        if not headOnScreen or not torsoOnScreen then
            esp.Box.Visible = false
            return
        end
        
        local height = math.abs(headScreen.Y - torsoScreen.Y) * 2.5
        local width = height * 0.6
        
        -- Box ESP
        if Settings.ESP.Box then
            esp.Box.Size = UDim2.new(0, width, 0, height)
            esp.Box.Position = UDim2.new(0, torsoScreen.X - width / 2, 0, torsoScreen.Y - height / 2)
            esp.Box.BorderColor3 = Settings.ESP.BoxColor
            esp.Box.BorderSizePixel = Settings.ESP.Thickness
            esp.Box.BackgroundTransparency = Settings.ESP.Transparency
            esp.Box.Visible = true
        else
            esp.Box.Visible = false
        end
        
        -- Name ESP
        if Settings.ESP.Names then
            esp.NameLabel.Position = UDim2.new(0, torsoScreen.X - width / 2, 0, torsoScreen.Y - height / 2 - 20)
            esp.NameLabel.TextColor3 = Settings.ESP.NameColor
            esp.NameLabel.Visible = true
        else
            esp.NameLabel.Visible = false
        end
        
        -- Health ESP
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
        
        -- Distance ESP
        if Settings.ESP.ShowDistance then
            esp.DistanceLabel.Text = math.floor(distance) .. " studs"
            esp.DistanceLabel.Position = UDim2.new(0, torsoScreen.X - width / 2, 0, torsoScreen.Y + height / 2 + 15)
            esp.DistanceLabel.Visible = true
        else
            esp.DistanceLabel.Visible = false
        end
        
        -- Tracer
        if Settings.ESP.Tracers then
            local screenCenter = Camera.ViewportSize / 2
            local deltaX = torsoScreen.X - screenCenter.X
            local deltaY = torsoScreen.Y - screenCenter.Y
            local angle = math.atan2(deltaY, deltaX)
            local length = math.sqrt(deltaX^2 + deltaY^2)
            
            esp.Tracer.Size = UDim2.new(0, math.max(2, length), 0, Settings.ESP.Thickness)
            esp.Tracer.Position = UDim2.new(0, screenCenter.X, 0, screenCenter.Y)
            esp.Tracer.Rotation = math.deg(angle)
            esp.Tracer.BackgroundColor3 = Settings.ESP.TracerColor
            esp.Tracer.Visible = true
        else
            esp.Tracer.Visible = false
        end
        
        -- Skeleton
        if Settings.ESP.Skeleton then
            for name, line in pairs(esp.SkeletonLines) do
                local parts = string.split(name, "_")
                local part1 = character:FindFirstChild(parts[1])
                local part2 = character:FindFirstChild(parts[2])
                
                if part1 and part2 then
                    local pos1, onScreen1 = Camera:WorldToScreenPoint(part1.Position)
                    local pos2, onScreen2 = Camera:WorldToScreenPoint(part2.Position)
                    
                    if onScreen1 and onScreen2 then
                        local deltaX = pos2.X - pos1.X
                        local deltaY = pos2.Y - pos1.Y
                        local angle = math.atan2(deltaY, deltaX)
                        local length = math.sqrt(deltaX^2 + deltaY^2)
                        
                        line.Size = UDim2.new(0, math.max(2, length), 0, Settings.ESP.Thickness)
                        line.Position = UDim2.new(0, pos1.X, 0, pos1.Y)
                        line.Rotation = math.deg(angle)
                        line.BackgroundColor3 = Settings.ESP.SkeletonColor
                        line.Visible = true
                    else
                        line.Visible = false
                    end
                else
                    line.Visible = false
                end
            end
        else
            for _, line in pairs(esp.SkeletonLines) do
                line.Visible = false
            end
        end
    end)
end

-- Object ESP Implementation
local function CreateObjectESP(obj)
    local esp = {
        Box = Instance.new("Frame"),
        NameLabel = Instance.new("TextLabel"),
        DistanceLabel = Instance.new("TextLabel"),
        Object = obj
    }
    
    esp.Box.Size = UDim2.new(0, 50, 0, 50)
    esp.Box.BackgroundTransparency = 1
    esp.Box.BorderColor3 = Settings.ObjectESP.Color
    esp.Box.BorderSizePixel = 1
    esp.Box.Visible = false
    esp.Box.Parent = ScreenGui
    
    esp.NameLabel.Size = UDim2.new(0, 100, 0, 15)
    esp.NameLabel.BackgroundTransparency = 1
    esp.NameLabel.Text = obj.Name
    esp.NameLabel.TextColor3 = Settings.ObjectESP.Color
    esp.NameLabel.Font = Enum.Font.Gotham
    esp.NameLabel.TextSize = 10
    esp.NameLabel.Visible = false
    esp.NameLabel.Parent = ScreenGui
    
    esp.DistanceLabel.Size = UDim2.new(0, 100, 0, 15)
    esp.DistanceLabel.BackgroundTransparency = 1
    esp.DistanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    esp.DistanceLabel.Font = Enum.Font.Gotham
    esp.DistanceLabel.TextSize = 10
    esp.DistanceLabel.Visible = false
    esp.DistanceLabel.Parent = ScreenGui
    
    table.insert(ObjectESPObjects, esp)
    
    RunService.RenderStepped:Connect(function()
        if not Settings.ObjectESP.Enabled or not obj.Parent then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.DistanceLabel.Visible = false
            return
        end
        
        local distance = (obj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
        if distance > Settings.ObjectESP.MaxRange then
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
            esp.DistanceLabel.Visible = false
            return
        end
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(obj.Position)
        if onScreen then
            esp.Box.Position = UDim2.new(0, screenPos.X - 25, 0, screenPos.Y - 25)
            esp.Box.BorderColor3 = Settings.ObjectESP.Color
            esp.Box.Visible = true
            
            esp.NameLabel.Position = UDim2.new(0, screenPos.X - 50, 0, screenPos.Y - 40)
            esp.NameLabel.Visible = true
            
            esp.DistanceLabel.Text = math.floor(distance) .. " studs"
            esp.DistanceLabel.Position = UDim2.new(0, screenPos.X - 50, 0, screenPos.Y + 30)
            esp.DistanceLabel.Visible = true
        else
            esp.Box.Visible = false
            esp.NameLabel.Visible = false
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
            -- Prediction
            local predictedPos = part.Position
            if Settings.Aimbot.Prediction > 0 then
                local velocity = part.Velocity or Vector3.new()
                predictedPos = part.Position + velocity * Settings.Aimbot.Prediction
            end
            
            -- Hit chance
            if Settings.Aimbot.HitChance < 100 then
                if math.random(1, 100) > Settings.Aimbot.HitChance then
                    return
                end
            end
            
            if Settings.Aimbot.InstantSnap or Settings.Aimbot.Ragebot then
                -- Instant snap
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, predictedPos)
            else
                -- Smooth aim
                local currentLook = Camera.CFrame.LookVector
                local targetLook = (predictedPos - Camera.CFrame.Position).Unit
                local smoothLook = currentLook:Lerp(targetLook, Settings.Aimbot.Smoothness)
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + smoothLook)
            end
            
            -- Triggerbot
            if Settings.Aimbot.Triggerbot then
                local mousePos = Mouse.Hit.Position
                local distance = (mousePos - predictedPos).Magnitude
                if distance < 5 then
                    -- Simulate click
                    mouse1click()
                end
            end
        end
    end
end

-- Object Aimbot
local function ObjectAimbot()
    if not Settings.ObjectAimbot.Enabled then return end
    
    local target = GetClosestObject()
    if target then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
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
    
    FlyConnection = RunService.RenderStepped:Connect(function()
        if not Settings.Movement.Fly or not LocalPlayer.Character then
            bodyGyro:Destroy()
            bodyVelocity:Destroy()
            FlyConnection:Disconnect()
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

-- Swim Fly Implementation
local function SwimFly()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end
    
    humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
    
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Parent = root
    
    local swimConnection = RunService.RenderStepped:Connect(function()
        if not Settings.Movement.SwimFly or not LocalPlayer.Character then
            bodyVelocity:Destroy()
            swimConnection:Disconnect()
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
    end)
end

-- Noclip Implementation
local function Noclip()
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
end

-- Infinite Jump
local function InfiniteJump()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    UserInputService.JumpRequest:Connect(function()
        if Settings.Movement.InfiniteJump then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end

-- Fling Implementation
local function Fling()
    local character = LocalPlayer.Character
    if not character then return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Velocity = Vector3.new(0, 100, 0)
    bodyVelocity.Parent = root
    
    local flingConnection = RunService.RenderStepped:Connect(function()
        if not Settings.Fling.Enabled or not LocalPlayer.Character then
            bodyVelocity:Destroy()
            flingConnection:Disconnect()
            return
        end
        
        root.Velocity = Vector3.new(0, Settings.Fling.Speed, 0)
    end)
end

-- Walk Fling
local function WalkFling()
    local character = LocalPlayer.Character
    if not character then return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local walkConnection = RunService.RenderStepped:Connect(function()
        if not Settings.Fling.WalkFling or not LocalPlayer.Character then
            walkConnection:Disconnect()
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
        
        if moveDirection.Magnitude > 0 then
            root.CFrame = root.CFrame + moveDirection.Unit * 0.1
        end
    end)
end

-- Anti Fling
local function AntiFling()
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
end

-- Spinbot
local function Spinbot()
    local character = LocalPlayer.Character
    if not character then return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local spinConnection = RunService.RenderStepped:Connect(function()
        if Settings.Spinbot.Enabled then
            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(Settings.Spinbot.Speed), 0)
        end
    end)
end

-- CFrame Speed
local function CFrameSpeed()
    local character = LocalPlayer.Character
    if not character then return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local speedConnection = RunService.RenderStepped:Connect(function()
        if Settings.CFrameSpeed.Enabled then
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
    end)
end

-- Teleport
local function Teleport()
    Mouse.Button1Down:Connect(function()
        if Settings.Teleport.Enabled then
            local target = Mouse.Target
            if target then
                local character = LocalPlayer.Character
                if character then
                    local root = character:FindFirstChild("HumanoidRootPart")
                    if root then
                        root.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
                        CreateNotification("Teleport", "Teleported to " .. target.Name, 2)
                    end
                end
            end
        end
    end)
end

-- Hitbox Expander
local function HitboxExpander()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character then
                local parts = {
                    Head = character:FindFirstChild("Head"),
                    Torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso"),
                    ["Left Arm"] = character:FindFirstChild("Left Arm") or character:FindFirstChild("LeftUpperArm"),
                    ["Right Arm"] = character:FindFirstChild("Right Arm") or character:FindFirstChild("RightUpperArm"),
                    ["Left Leg"] = character:FindFirstChild("Left Leg") or character:FindFirstChild("LeftUpperLeg"),
                    ["Right Leg"] = character:FindFirstChild("Right Leg") or character:FindFirstChild("RightUpperLeg")
                }
                
                for name, part in pairs(parts) do
                    if part and part:IsA("BasePart") then
                        local connection = RunService.Stepped:Connect(function()
                            if Settings.Hitbox.Enabled and part.Parent then
                                local shouldExpand = false
                                if name == "Head" and Settings.Hitbox.ExpandHead then
                                    shouldExpand = true
                                elseif name == "Torso" and Settings.Hitbox.ExpandTorso then
                                    shouldExpand = true
                                elseif name ~= "Head" and name ~= "Torso" and Settings.Hitbox.ExpandLimbs then
                                    shouldExpand = true
                                end
                                
                                if shouldExpand then
                                    part.Size = part.Size:Lerp(part.Size * Settings.Hitbox.Size, 0.1)
                                end
                            end
                        end)
                        table.insert(HitboxConnections, connection)
                    end
                end
            end
        end
    end
end

-- Hit Sounds
local function HitSounds()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    humanoid:GetPropertyChangedSignal("Health"):Connect(function()
        if Settings.Combat.HitSounds and humanoid.Health < humanoid.MaxHealth then
            local sound = Instance.new("Sound")
            sound.SoundId = Settings.Combat.HitSoundId
            sound.Volume = 0.5
            sound.Parent = character
            sound:Play()
            sound.Ended:Connect(function()
                sound:Destroy()
            end)
        end
    end)
end

-- Hit Markers
local function HitMarkers()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    humanoid:GetPropertyChangedSignal("Health"):Connect(function()
        if Settings.Combat.HitMarkers and humanoid.Health < humanoid.MaxHealth then
            local marker = Instance.new("Frame")
            marker.Size = UDim2.new(0, 50, 0, 50)
            marker.Position = UDim2.new(0.5, -25, 0.5, -25)
            marker.BackgroundTransparency = 1
            marker.BorderColor3 = Color3.fromRGB(255, 0, 0)
            marker.BorderSizePixel = 3
            marker.Rotation = 45
            marker.Parent = ScreenGui
            
            local marker2 = marker:Clone()
            marker2.Rotation = -45
            marker2.Parent = ScreenGui
            
            task.delay(0.2, function()
                marker:Destroy()
                marker2:Destroy()
            end)
        end
    end)
end

-- No Recoil
local function NoRecoil()
    RunService.RenderStepped:Connect(function()
        if Settings.Combat.NoRecoil then
            local character = LocalPlayer.Character
            if character then
                local root = character:FindFirstChild("HumanoidRootPart")
                if root then
                    root.RotVelocity = Vector3.new()
                end
            end
        end
    end)
end

-- Aim Assist
local function AimAssist()
    RunService.RenderStepped:Connect(function()
        if Settings.Combat.AimAssist then
            local target = GetClosestPlayer()
            if target then
                local character = target.Character
                if character then
                    local head = character:FindFirstChild("Head")
                    if head then
                        local screenPos, onScreen = Camera:WorldToScreenPoint(head.Position)
                        if onScreen then
                            local center = Camera.ViewportSize / 2
                            local delta = Vector2.new(screenPos.X - center.X, screenPos.Y - center.Y)
                            if delta.Magnitude < 100 then
                                Camera.CFrame = Camera.CFrame:Lerp(
                                    CFrame.new(Camera.CFrame.Position, head.Position),
                                    0.1
                                )
                            end
                        end
                    end
                end
            end
        end
    end)
end

-- Silent Aim
local function SilentAim()
    RunService.RenderStepped:Connect(function()
        if Settings.Combat.SilentAim then
            local target = GetClosestPlayer()
            if target then
                local character = target.Character
                if character then
                    local part = character:FindFirstChild(Settings.Aimbot.LockPart)
                    if part then
                        -- Modify mouse position for silent aim
                        local screenPos = Camera:WorldToScreenPoint(part.Position)
                        Mouse.X = screenPos.X
                        Mouse.Y = screenPos.Y
                    end
                end
            end
        end
    end)
end

-- Keybind handling
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Settings.Aimbot.Keybind then
        Settings.Aimbot.Enabled = not Settings.Aimbot.Enabled
        CreateNotification("Aimbot", Settings.Aimbot.Enabled and "Enabled" or "Disabled", 2)
    end
    
    if input.KeyCode == Settings.Movement.FlyKeybind then
        Settings.Movement.Fly = not Settings.Movement.Fly
        if Settings.Movement.Fly then
            Fly()
        end
        CreateNotification("Fly", Settings.Movement.Fly and "Enabled" or "Disabled", 2)
    end
    
    if input.KeyCode == Settings.ObjectAimbot.Keybind then
        Settings.ObjectAimbot.Enabled = not Settings.ObjectAimbot.Enabled
        CreateNotification("Object Aimbot", Settings.ObjectAimbot.Enabled and "Enabled" or "Disabled", 2)
    end
    
    if input.KeyCode == Settings.Teleport.Keybind then
        Settings.Teleport.Enabled = not Settings.Teleport.Enabled
        CreateNotification("Teleport", Settings.Teleport.Enabled and "Enabled" or "Disabled", 2)
    end
end)

-- Main loops
RunService.RenderStepped:Connect(function()
    -- Aimbot
    if Settings.Aimbot.Enabled then
        Aimbot()
    end
    
    -- Object Aimbot
    if Settings.ObjectAimbot.Enabled then
        ObjectAimbot()
    end
end)

-- Initialize features
Noclip()
InfiniteJump()
AntiFling()
HitSounds()
HitMarkers()
NoRecoil()
AimAssist()
SilentAim()
Spinbot()
CFrameSpeed()
Teleport()
WalkFling()

-- Player added
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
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

-- Object ESP for existing objects
for _, obj in ipairs(Workspace:GetChildren()) do
    if obj:IsA("BasePart") and obj.Name ~= "Baseplate" then
        for _, keyword in ipairs(Settings.ObjectESP.Include) do
            if string.find(string.lower(obj.Name), string.lower(keyword)) then
                CreateObjectESP(obj)
                break
            end
        end
    end
end

-- Workspace child added
Workspace.ChildAdded:Connect(function(obj)
    if obj:IsA("BasePart") and obj.Name ~= "Baseplate" then
        for _, keyword in ipairs(Settings.ObjectESP.Include) do
            if string.find(string.lower(obj.Name), string.lower(keyword)) then
                CreateObjectESP(obj)
                break
            end
        end
    end
end)

-- FOV circle color update
RunService.RenderStepped:Connect(function()
    if FOVCircle then
        FOVCircle.BorderColor3 = Settings.Aimbot.FOVColor
    end
end)

-- Welcome notification
task.wait(1)
CreateNotification("NEBULA X", "Loaded successfully!", 3)
CreateNotification("Info", "Press F to toggle aimbot, X to toggle fly", 4)
