
-- MOZZYSCRIPTZ V10
-- LocalScript
-- StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local purple = Color3.fromRGB(150, 80, 255)
local dark = Color3.fromRGB(20, 17, 28)
local lighter = Color3.fromRGB(34, 29, 45)
local white = Color3.fromRGB(245, 240, 255)

local states = {
    InfiniteJump = false,
    Noclip = false,
    Fly = false,
    AutoClick = false,
    Speed = false
}

local autoLoad = true
local flySpeed = 60
local walkSpeed = 32
local clickSpeed = 10
local mobileVertical = 0
local unloaded = false

local connections = {}
local humanoid
local root
local savedWalkSpeed
local flyVelocity
local flyGyro
local originalCollisions = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local oldGui = playerGui:FindFirstChild("Mozzyscriptz")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "Mozzyscriptz"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = playerGui

-- MAIN WINDOW
local main = Instance.new("Frame")
main.Name = "MainWindow"
main.Size = UDim2.fromOffset(330, 540)
main.Position = UDim2.new(0.5, -165, 0.5, -270)
main.BackgroundColor3 = dark
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local outline = Instance.new("UIStroke")
outline.Color = purple
outline.Thickness = 2
outline.Parent = main

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 0, 45)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "MOZZYSCRIPTZ V10"
title.TextColor3 = purple
title.Font = Enum.Font.GothamBold
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true
title.ZIndex = 5
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -42, 0, 5)
close.BackgroundColor3 = lighter
close.Text = "X"
close.TextColor3 = white
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.ZIndex = 6
close.Parent = main

Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)

-- WINDOW DRAGGING
local windowDragging = false
local windowDragStart
local windowStartPosition
local windowDragInput

local function beginWindowDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        windowDragging = true
        windowDragStart = input.Position
        windowStartPosition = main.Position
        windowDragInput = input
    end
end

connect(title.InputBegan, beginWindowDrag)

connect(UIS.InputChanged, function(input)
    if not windowDragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input == windowDragInput then
        local delta = input.Position - windowDragStart

        main.Position = UDim2.new(
            windowStartPosition.X.Scale,
            windowStartPosition.X.Offset + delta.X,
            windowStartPosition.Y.Scale,
            windowStartPosition.Y.Offset + delta.Y
        )
    end
end)

connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        windowDragging = false
        windowDragInput = nil
    end
end)

-- TABS
local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -20, 0, 38)
tabs.Position = UDim2.fromOffset(10, 48)
tabs.BackgroundTransparency = 1
tabs.Parent = main

local function makeTab(text, x)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.5, -4, 1, 0)
    button.Position = UDim2.new(x, 0, 0, 0)
    button.BackgroundColor3 = lighter
    button.Text = text
    button.TextColor3 = white
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = tabs

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    return button
end

local mainTab = makeTab("MAIN", 0)
local settingsTab = makeTab("SETTINGS", 0.5)

-- MAIN PAGE: SCROLLING FRAME
local mainPage = Instance.new("ScrollingFrame")
mainPage.Name = "MainPage"
mainPage.Size = UDim2.new(1, -20, 1, -105)
mainPage.Position = UDim2.fromOffset(10, 95)
mainPage.BackgroundTransparency = 1
mainPage.BorderSizePixel = 0
mainPage.ScrollBarThickness = 5
mainPage.ScrollBarImageColor3 = purple
mainPage.CanvasSize = UDim2.new(0, 0, 0, 460)
mainPage.Active = true
mainPage.Parent = main

-- SETTINGS PAGE: SEPARATE NORMAL FRAME
local settingsPage = Instance.new("Frame")
settingsPage.Name = "SettingsPage"
settingsPage.Size = UDim2.new(1, -20, 1, -105)
settingsPage.Position = UDim2.fromOffset(10, 95)
settingsPage.BackgroundTransparency = 1
settingsPage.BorderSizePixel = 0
settingsPage.Visible = false
settingsPage.ClipsDescendants = true
settingsPage.Parent = main

-- PAGE SWITCHING
local function showPage(name)
    mainPage.Visible = name == "Main"
    settingsPage.Visible = name == "Settings"

    mainTab.BackgroundColor3 =
        name == "Main" and purple or lighter

    settingsTab.BackgroundColor3 =
        name == "Settings" and purple or lighter

    print("Opened page:", name)
end

connect(mainTab.Activated, function()
    showPage("Main")
end)

connect(settingsTab.Activated, function()
    showPage("Settings")
end)

-- FLOATING M BUTTON
local floating = Instance.new("TextButton")
floating.Size = UDim2.fromOffset(48, 48)
floating.Position = UDim2.new(0, 20, 0.5, -24)
floating.BackgroundColor3 = purple
floating.Text = "M"
floating.TextColor3 = white
floating.Font = Enum.Font.GothamBold
floating.TextSize = 22
floating.Visible = false
floating.Active = true
floating.ZIndex = 20
floating.Parent = gui

Instance.new("UICorner", floating).CornerRadius = UDim.new(1, 0)

local floatingDragging = false
local floatingMoved = false
local floatingStart
local floatingPosition
local floatingInput

connect(floating.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatingDragging = true
        floatingMoved = false
        floatingStart = input.Position
        floatingPosition = floating.Position
        floatingInput = input
    end
end)

connect(UIS.InputChanged, function(input)
    if not floatingDragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input == floatingInput then
        local delta = input.Position - floatingStart

        if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
            floatingMoved = true
        end

        floating.Position = UDim2.new(
            floatingPosition.X.Scale,
            floatingPosition.X.Offset + delta.X,
            floatingPosition.Y.Scale,
            floatingPosition.Y.Offset + delta.Y
        )
    end
end)

connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if floatingDragging then
            floatingDragging = false
            floatingInput = nil

            if not floatingMoved then
                main.Visible = true
                floating.Visible = false
            end
        end
    end
end)

connect(close.Activated, function()
    main.Visible = false
    floating.Visible = true
end)

-- UI HELPERS
local function makeLabel(parent, text, y)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 25)
    label.Position = UDim2.fromOffset(5, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = white
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function makeToggle(parent, text, y, initial, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 38)
    button.Position = UDim2.fromOffset(5, y)
    button.BackgroundColor3 = lighter
    button.TextColor3 = white
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = parent

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    local enabled = initial or false

    local function refresh()
        button.Text = text .. ": " .. (enabled and "ON" or "OFF")
        button.BackgroundColor3 = enabled and purple or lighter
    end

    refresh()

    connect(button.Activated, function()
        enabled = not enabled
        refresh()
        callback(enabled)
    end)

    return {
        Set = function(value)
            enabled = value
            refresh()
        end
    }
end

local function makeSlider(parent, text, y, minimum, maximum, initial, callback)
    local label = makeLabel(parent, text .. ": " .. initial, y)

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -20, 0, 12)
    bar.Position = UDim2.fromOffset(10, y + 29)
    bar.BackgroundColor3 = lighter
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.Parent = parent

    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.new(
        (initial - minimum) / (maximum - minimum), 0, 1, 0
    )
    fill.BackgroundColor3 = purple
    fill.BorderSizePixel = 0
    fill.Parent = bar

    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local isDragging = false

    local function setValue(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )

        local value = math.floor(
            minimum + percent * (maximum - minimum)
        )

        fill.Size = UDim2.new(percent, 0, 1, 0)
        label.Text = text .. ": " .. value
        callback(value)
    end

    connect(bar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            setValue(input.Position.X)
        end
    end)

    connect(UIS.InputChanged, function(input)
        if isDragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            setValue(input.Position.X)
        end
    end)

    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end)
end

-- MAIN FEATURES
makeToggle(mainPage, "Infinite Jump", 5, false, function(on)
    states.InfiniteJump = on
end)

makeToggle(mainPage, "Noclip", 49, false, function(on)
    states.Noclip = on

    if not on then
        for part, original in pairs(originalCollisions) do
            if part and part.Parent then
                part.CanCollide = original
            end
        end
        table.clear(originalCollisions)
    end
end)

makeToggle(mainPage, "Walk Speed", 93, false, function(on)
    states.Speed = on

    if humanoid then
        if on then
            savedWalkSpeed = humanoid.WalkSpeed
            humanoid.WalkSpeed = walkSpeed
        else
            humanoid.WalkSpeed = savedWalkSpeed or 16
            savedWalkSpeed = nil
        end
    end
end)

makeToggle(mainPage, "Fly", 137, false, function(on)
    if on then
        local character = player.Character
        humanoid = character and character:FindFirstChildOfClass("Humanoid")
        root = character and character:FindFirstChild("HumanoidRootPart")

        if not humanoid or not root then
            return
        end

        states.Fly = true

        flyVelocity = Instance.new("BodyVelocity")
        flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        flyVelocity.Velocity = Vector3.zero
        flyVelocity.Parent = root

        flyGyro = Instance.new("BodyGyro")
        flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        flyGyro.P = 10000
        flyGyro.CFrame = root.CFrame
        flyGyro.Parent = root
    else
        states.Fly = false

        if flyVelocity then
            flyVelocity:Destroy()
            flyVelocity = nil
        end

        if flyGyro then
            flyGyro:Destroy()
            flyGyro = nil
        end
    end
end)

makeToggle(mainPage, "Auto Clicker", 181, false, function(on)
    states.AutoClick = on
end)

makeLabel(mainPage, "Click speed (CPS)", 228)

local cpsBox = Instance.new("TextBox")
cpsBox.Size = UDim2.new(1, -20, 0, 32)
cpsBox.Position = UDim2.fromOffset(10, 255)
cpsBox.BackgroundColor3 = lighter
cpsBox.TextColor3 = white
cpsBox.PlaceholderText = "Enter CPS (1-100)"
cpsBox.Text = tostring(clickSpeed)
cpsBox.Font = Enum.Font.Gotham
cpsBox.TextSize = 13
cpsBox.Parent = mainPage

Instance.new("UICorner", cpsBox).CornerRadius = UDim.new(0, 7)

connect(cpsBox.FocusLost, function()
    local number = tonumber(cpsBox.Text)

    if number then
        clickSpeed = math.clamp(math.floor(number), 1, 100)
    end

    cpsBox.Text = tostring(clickSpeed)
end)

makeSlider(mainPage, "Walk Speed", 305, 16, 200, walkSpeed, function(value)
    walkSpeed = value

    if states.Speed and humanoid then
        humanoid.WalkSpeed = value
    end
end)

makeSlider(mainPage, "Fly Speed", 365, 10, 150, flySpeed, function(value)
    flySpeed = value
end)

-- MOBILE FLY BUTTONS
local function makeFlyButton(text, x)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(55, 40)
    button.Position = UDim2.new(1, x, 1, -105)
    button.BackgroundColor3 = purple
    button.Text = text
    button.TextColor3 = white
    button.Font = Enum.Font.GothamBold
    button.Parent = gui

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    return button
end

local upButton = makeFlyButton("UP", -125)
local downButton = makeFlyButton("DOWN", -65)

connect(upButton.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        mobileVertical = 1
    end
end)

connect(downButton.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        mobileVertical = -1
    end
end)

connect(upButton.InputEnded, function()
    mobileVertical = 0
end)

connect(downButton.InputEnded, function()
    mobileVertical = 0
end)

-- SETTINGS PAGE
makeLabel(settingsPage, "SCRIPT SETTINGS", 5)

makeToggle(settingsPage, "Auto Load", 35, true, function(on)
    autoLoad = on
end)

makeLabel(settingsPage, "Show menu when your character loads.", 78)

makeLabel(settingsPage, "THEMES", 112)

local function themeButton(text, y, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 35)
    button.Position = UDim2.fromOffset(5, y)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = white
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = settingsPage

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    connect(button.Activated, function()
        purple = color
        outline.Color = color
        title.TextColor3 = color
        floating.BackgroundColor3 = color
        upButton.BackgroundColor3 = color
        downButton.BackgroundColor3 = color
        mainTab.BackgroundColor3 = color
        settingsTab.BackgroundColor3 = color

        for _, item in ipairs(gui:GetDescendants()) do
            if item:IsA("Frame") and item.Name == "Fill" then
                item.BackgroundColor3 = color
            end
        end
    end)
end

themeButton("PURPLE", 140, Color3.fromRGB(150, 80, 255))
themeButton("BLUE", 180, Color3.fromRGB(60, 130, 255))
themeButton("PINK", 220, Color3.fromRGB(255, 80, 170))
themeButton("GREEN", 260, Color3.fromRGB(50, 190, 120))

makeLabel(settingsPage, "MENU TRANSPARENCY (0-70)", 305)

local transparency = Instance.new("TextBox")
transparency.Size = UDim2.new(1, -20, 0, 32)
transparency.Position = UDim2.fromOffset(10, 332)
transparency.BackgroundColor3 = lighter
transparency.TextColor3 = white
transparency.Text = "0"
transparency.PlaceholderText = "0-70"
transparency.Font = Enum.Font.Gotham
transparency.TextSize = 13
transparency.Parent = settingsPage

Instance.new("UICorner", transparency).CornerRadius = UDim.new(0, 7)

connect(transparency.FocusLost, function()
    local value = math.clamp(tonumber(transparency.Text) or 0, 0, 70)
    transparency.Text = tostring(value)
    main.BackgroundTransparency = value / 100
end)

-- CHARACTER SETUP
local function setupCharacter(character)
    humanoid = character:WaitForChild("Humanoid")
    root = character:WaitForChild("HumanoidRootPart")

    savedWalkSpeed = humanoid.WalkSpeed

    if states.Speed then
        humanoid.WalkSpeed = walkSpeed
    end

    states.Fly = false
    mobileVertical = 0

    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end

    if flyGyro then
        flyGyro:Destroy()
        flyGyro = nil
    end

    if autoLoad then
        main.Visible = true
        floating.Visible = false
    end
end

if player.Character then
    task.spawn(setupCharacter, player.Character)
end

connect(player.CharacterAdded, setupCharacter)

-- INFINITE JUMP
connect(UIS.JumpRequest, function()
    if states.InfiniteJump and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- NOCLIP
connect(RunService.Stepped, function()
    if not states.Noclip then return end

    local character = player.Character
    if not character then return end

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if originalCollisions[part] == nil then
                originalCollisions[part] = part.CanCollide
            end

            part.CanCollide = false
        end
    end
end)

-- FLY CONTROLLER
connect(RunService.RenderStepped, function()
    if unloaded or not states.Fly or not root or not flyVelocity then
        return
    end

    local vertical = mobileVertical

    if UIS:IsKeyDown(Enum.KeyCode.Space) then
        vertical = 1
    elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        vertical = -1
    end

    local direction = humanoid and humanoid.MoveDirection or Vector3.zero

    flyVelocity.Velocity =
        direction * flySpeed + Vector3.new(0, vertical * flySpeed, 0)

    local camera = workspace.CurrentCamera

    if camera and flyGyro then
        flyGyro.CFrame = camera.CFrame
    end
end)

-- AUTO CLICKER
task.spawn(function()
    while not unloaded do
        if states.AutoClick then
            pcall(function()
                local packages = ReplicatedStorage:FindFirstChild("Packages")
                local knit = packages and packages:FindFirstChild("Knit")
                local services = knit and knit:FindFirstChild("Services")
                local clickService = services and services:FindFirstChild("ClickService")
                local rf = clickService and clickService:FindFirstChild("RF")
                local clickRemote = rf and rf:FindFirstChild("Click")

                if clickRemote and clickRemote:IsA("RemoteFunction") then
                    clickRemote:InvokeServer()
                end
            end)

            task.wait(1 / clickSpeed)
        else
            task.wait(0.1)
        end
    end
end)

-- UNLOAD BUTTON
local unloadButton = Instance.new("TextButton")
unloadButton.Size = UDim2.new(1, -10, 0, 40)
unloadButton.Position = UDim2.fromOffset(5, 380)
unloadButton.BackgroundColor3 = Color3.fromRGB(170, 45, 65)
unloadButton.Text = "UNLOAD SCRIPT"
unloadButton.TextColor3 = white
unloadButton.Font = Enum.Font.GothamBold
unloadButton.TextSize = 14
unloadButton.Parent = settingsPage

Instance.new("UICorner", unloadButton).CornerRadius = UDim.new(0, 7)

local function unloadScript()
    if unloaded then return end

    unloaded = true

    states.Fly = false
    states.Noclip = false
    states.Speed = false
    states.AutoClick = false
    states.InfiniteJump = false

    if humanoid then
        humanoid.WalkSpeed = savedWalkSpeed or 16
    end

    for part, original in pairs(originalCollisions) do
        if part and part.Parent then
            part.CanCollide = original
        end
    end

    table.clear(originalCollisions)

    if flyVelocity then
        flyVelocity:Destroy()
    end

    if flyGyro then
        flyGyro:Destroy()
    end

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    gui:Destroy()
end

connect(unloadButton.Activated, unloadScript)

-- START
showPage("Main")
print("MOZZYSCRIPTZ V10 loaded successfully!")
