
-- DUDOXA MM2 TRADE CHECKER
-- MOBILE BLACK & WHITE EDITION

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MM2TradeChecker")
if old then old:Destroy() end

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
    b.TextSize = 14
    b.Parent = parent
    corner(b, 8)
    return b
end

-- MAIN WINDOW
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300,390)
main.Position = UDim2.new(0.5,-150,0.5,-195)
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
    box.Size = UDim2.new(1,-20,0,30)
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

local your = makeInput(40,"YOUR VALUE")
local their = makeInput(76,"THEIR VALUE")

local result = Instance.new("TextLabel")
result.Size = UDim2.new(1,-20,0,28)
result.Position = UDim2.fromOffset(10,109)
result.BackgroundTransparency = 1
result.Text = "WAITING FOR TRADE"
result.TextColor3 = Color3.new(1,1,1)
result.Font = Enum.Font.GothamBold
result.TextSize = 19
result.Parent = main

local difference = Instance.new("TextLabel")
difference.Size = UDim2.new(1,-20,0,20)
difference.Position = UDim2.fromOffset(10,137)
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

-- SCAN BUTTON
local scanButton = makeButton(
    main,
    "SCAN TRADE",
    UDim2.new(1,-20,0,30),
    UDim2.fromOffset(10,163)
)

-- SCAN OUTPUT
local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1,-20,0,175)
output.Position = UDim2.fromOffset(10,201)
output.BackgroundColor3 = Color3.fromRGB(25,25,25)
output.BorderColor3 = Color3.fromRGB(90,90,90)
output.ScrollBarThickness = 5
output.CanvasSize = UDim2.new(0,0,0,0)
output.Parent = main
corner(output,6)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = output

local function clearOutput()
    for _, item in ipairs(output:GetChildren()) do
        if item:IsA("TextLabel") then
            item:Destroy()
        end
    end
end

local function addLine(text)
    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1,-8,0,38)
    line.BackgroundTransparency = 1
    line.TextColor3 = Color3.fromRGB(230,230,230)
    line.TextSize = 11
    line.Font = Enum.Font.Code
    line.TextWrapped = true
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.TextYAlignment = Enum.TextYAlignment.Top
    line.Text = text
    line.Parent = output
end

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    output.CanvasSize = UDim2.new(
        0,0,0,layout.AbsoluteContentSize.Y + 8
    )
end)

-- CHECK VISIBLE GUI
local function isVisible(obj)
    local current = obj

    while current and current ~= playerGui do
        if current:IsA("GuiObject") and not current.Visible then
            return false
        end
        current = current.Parent
    end

    return true
end

local keywords = {
    "trade", "offer", "item", "inventory",
    "player", "confirm", "cancel", "accept",
    "weapon", "weapon", "knife", "gun",
    "your", "their", "partner"
}

local function hasKeyword(name)
    local lower = string.lower(name)

    for _, word in ipairs(keywords) do
        if string.find(lower, word, 1, true) then
            return true
        end
    end

    return false
end

local function getPath(obj)
    local names = {}
    local current = obj

    for i = 1,5 do
        if not current or current == playerGui then break end
        table.insert(names,1,current.Name)
        current = current.Parent
    end

    return table.concat(names,"/")
end

local function scanTrade()
    clearOutput()
    addLine("DUDOXA SCAN STARTED...")

    local found = 0
    local examined = 0

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("GuiObject")
        and not obj:IsDescendantOf(gui)
        and isVisible(obj) then

            examined = examined + 1

            local text = ""

            if obj:IsA("TextLabel")
            or obj:IsA("TextButton")
            or obj:IsA("TextBox") then
                text = obj.Text
            end

            local hasText = text and text ~= ""
            local matchingName = hasKeyword(obj.Name)

            if hasText or matchingName then
                found = found + 1

                if found <= 55 then
                    local description =
                        obj.Name.." ["..obj.ClassName.."]"

                    if hasText then
                        description = description..
                            " TEXT: "..string.sub(text,1,65)
                    end

                    addLine(description)
                    addLine("PATH: "..getPath(obj))
                end
            end
        end
    end

    addLine(" ")
    addLine("SCAN FINISHED")
    addLine("VISIBLE ELEMENTS: "..examined)
    addLine("MATCHES FOUND: "..found)

    if found == 0 then
        addLine("No matching elements found.")
    end

    output.CanvasPosition = Vector2.new(0,0)
end

scanButton.MouseButton1Click:Connect(scanTrade)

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
