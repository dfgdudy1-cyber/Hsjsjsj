
-- DUDOXA MM2 CHECKER
-- MOBILE BLACK & WHITE EDITION

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MM2TradeChecker")
if old then
    old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "MM2TradeChecker"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = playerGui

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function makeButton(parent, text, size, position)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = Color3.fromRGB(35,35,35)
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.Parent = parent
    corner(b, 8)
    return b
end

-- MAIN WINDOW

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(250,220)
main.Position = UDim2.new(0.5,-125,0.5,-110)
main.BackgroundColor3 = Color3.fromRGB(12,12,12)
main.BorderColor3 = Color3.new(1,1,1)
main.Active = true
main.Parent = gui
corner(main,12)

-- HEADER

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1,-55,0,35)
header.Position = UDim2.fromOffset(10,0)
header.BackgroundTransparency = 1
header.Text = "DUDOXA MM2"
header.TextColor3 = Color3.new(1,1,1)
header.Font = Enum.Font.GothamBold
header.TextSize = 17
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = main

local minimize = makeButton(
    main,"−",
    UDim2.fromOffset(35,28),
    UDim2.new(1,-43,0,4)
)

-- INPUTS

local function makeInput(y, placeholder)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1,-20,0,32)
    box.Position = UDim2.fromOffset(10,y)
    box.BackgroundColor3 = Color3.fromRGB(38,38,38)
    box.TextColor3 = Color3.new(1,1,1)
    box.PlaceholderColor3 = Color3.fromRGB(170,170,170)
    box.PlaceholderText = placeholder
    box.Text = ""
    box.ClearTextOnFocus = false
    box.Font = Enum.Font.Gotham
    box.TextSize = 14
    box.Parent = main
    corner(box,6)
    return box
end

local your = makeInput(45,"YOUR VALUE")
local their = makeInput(85,"THEIR VALUE")

local result = Instance.new("TextLabel")
result.Size = UDim2.new(1,-20,0,32)
result.Position = UDim2.fromOffset(10,127)
result.BackgroundTransparency = 1
result.Text = "WAITING FOR TRADE"
result.TextColor3 = Color3.new(1,1,1)
result.Font = Enum.Font.GothamBold
result.TextSize = 19
result.Parent = main

local difference = Instance.new("TextLabel")
difference.Size = UDim2.new(1,-20,0,24)
difference.Position = UDim2.fromOffset(10,160)
difference.BackgroundTransparency = 1
difference.Text = "VALUE DIFFERENCE: 0"
difference.TextColor3 = Color3.fromRGB(190,190,190)
difference.Font = Enum.Font.Gotham
difference.TextSize = 12
difference.Parent = main

-- CALCULATOR

local function calculate()
    local a = tonumber(your.Text)
    local b = tonumber(their.Text)

    if not a or not b then
        result.Text = "WAITING FOR VALUES"
        difference.Text = "VALUE DIFFERENCE: 0"
        return
    end

    local diff = math.abs(a-b)

    if a < b then
        result.Text = "WIN"
    elseif a > b then
        result.Text = "LOSE"
    else
        result.Text = "FAIR"
    end

    difference.Text = "VALUE DIFFERENCE: "..tostring(diff)
end

your:GetPropertyChangedSignal("Text"):Connect(calculate)
their:GetPropertyChangedSignal("Text"):Connect(calculate)

-- MINIMIZED T BUTTON

local tButton = Instance.new("TextButton")
tButton.Size = UDim2.fromOffset(52,52)
tButton.Position = UDim2.new(0.85,0,0.5,-26)
tButton.BackgroundColor3 = Color3.fromRGB(12,12,12)
tButton.Text = "T"
tButton.TextColor3 = Color3.new(1,1,1)
tButton.Font = Enum.Font.GothamBlack
tButton.TextSize = 25
tButton.Visible = false
tButton.Parent = gui
corner(tButton,26)

local tStroke = Instance.new("UIStroke")
tStroke.Color = Color3.new(1,1,1)
tStroke.Thickness = 2
tStroke.Parent = tButton

-- DRAG FUNCTION

local function makeDraggable(object, dragArea)
    local dragging = false
    local dragStart
    local startPosition
    local activeInput

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = object.Position
            activeInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input == activeInput
            or input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local delta = input.Position - dragStart
            object.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == activeInput
        or input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeDraggable(main,header)
makeDraggable(tButton,tButton)

-- MINIMIZE / RESTORE

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    tButton.Visible = true
end)

tButton.MouseButton1Click:Connect(function()
    main.Visible = true
    tButton.Visible = false
end)

print("DUDOXA MM2 CHECKER LOADED")
