
-- DUDOXA MM2 TRADE CHECKER
-- MOBILE BLACK & WHITE EDITION

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")

local old = gui:FindFirstChild("MM2TradeChecker")
if old then old:Destroy() end

local screen = Instance.new("ScreenGui")
screen.Name = "MM2TradeChecker"
screen.ResetOnSpawn = false
screen.DisplayOrder = 999999
screen.ZIndexBehavior = Enum.ZIndexBehavior.Global
screen.Parent = gui

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local frame = create("Frame", {
    Size = UDim2.fromOffset(300,350),
    Position = UDim2.new(0.5,-150,0.5,-175),
    BackgroundColor3 = Color3.fromRGB(12,12,12),
    BorderColor3 = Color3.new(1,1,1),
    Active = true,
    ZIndex = 10
}, screen)

local top = create("TextButton", {
    Size = UDim2.new(1,0,0,38),
    BackgroundColor3 = Color3.fromRGB(30,30,30),
    Text = "DUDOXA | MM2",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 16,
    ZIndex = 11
}, frame)

local hide = create("TextButton", {
    Size = UDim2.fromOffset(35,30),
    Position = UDim2.new(1,-39,0,4),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    Text = "_",
    TextColor3 = Color3.new(1,1,1),
    ZIndex = 12
}, frame)

local scan = create("TextButton", {
    Size = UDim2.new(0.58,-12,0,34),
    Position = UDim2.fromOffset(8,44),
    BackgroundColor3 = Color3.fromRGB(45,45,45),
    Text = "SCAN",
    TextColor3 = Color3.new(1,1,1),
    ZIndex = 11
}, frame)

local copy = create("TextButton", {
    Size = UDim2.new(0.42,-12,0,34),
    Position = UDim2.new(0.58,4,0,44),
    BackgroundColor3 = Color3.fromRGB(45,45,45),
    Text = "COPY",
    TextColor3 = Color3.new(1,1,1),
    ZIndex = 11
}, frame)

local output = create("ScrollingFrame", {
    Size = UDim2.new(1,-16,1,-88),
    Position = UDim2.fromOffset(8,82),
    BackgroundColor3 = Color3.fromRGB(22,22,22),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 11
}, frame)

local layout = create("UIListLayout", {
    Padding = UDim.new(0,3)
}, output)

local mini = create("TextButton", {
    Size = UDim2.fromOffset(48,48),
    Position = UDim2.new(0,20,0.5,0),
    BackgroundColor3 = Color3.fromRGB(15,15,15),
    BorderColor3 = Color3.new(1,1,1),
    Text = "T",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 22,
    Visible = false,
    Active = true,
    ZIndex = 20
}, screen)

-- DRAG WINDOW
local dragging = false
local dragStart
local startPos

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- DRAG MINI BUTTON
local miniDragging = false
local miniStart
local miniPos

mini.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        miniDragging = true
        miniStart = input.Position
        miniPos = mini.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if miniDragging and (input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - miniStart
        mini.Position = UDim2.new(
            miniPos.X.Scale, miniPos.X.Offset + delta.X,
            miniPos.Y.Scale, miniPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        miniDragging = false
    end
end)

-- MINIMIZE / RESTORE
hide.MouseButton1Click:Connect(function()
    frame.Visible = false
    mini.Visible = true
end)

mini.MouseButton1Click:Connect(function()
    frame.Visible = true
    mini.Visible = false
end)

-- CLEAR OUTPUT
local function clearOutput()
    for _,v in ipairs(output:GetChildren()) do
        if v:IsA("TextLabel") then
            v:Destroy()
        end
    end
end

local function addLine(text)
    create("TextLabel", {
        Size = UDim2.new(1,-8,0,22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 12
    }, output)
end

-- SCAN PLAYER GUI
scan.MouseButton1Click:Connect(function()
    clearOutput()
    scan.Text = "SCANNING..."

    local count = 0

    for _,v in ipairs(gui:GetDescendants()) do
        if v:IsA("ImageLabel") or v:IsA("ImageButton") then
            if v.Image and v.Image ~= "" then
                addLine("IMAGE: "..v.Image.." | "..v:GetFullName())
                count = count + 1
            end
        elseif v:IsA("TextLabel") or v:IsA("TextButton") then
            if v.Text and v.Text ~= "" then
                addLine("TEXT: "..v.Text.." | "..v:GetFullName())
                count = count + 1
            end
        end
    end

    addLine("TOTAL: "..count)
    scan.Text = "SCAN"
end)

-- SAFE COPY
copy.MouseButton1Click:Connect(function()
    local lines = {}

    for _,v in ipairs(output:GetChildren()) do
        if v:IsA("TextLabel") then
            table.insert(lines, v.Text)
        end
    end

    local result = table.concat(lines, "\n")
    if #result > 15000 then
        result = string.sub(result, 1, 15000)
    end

    local success = pcall(function()
        if type(setclipboard) == "function" then
            setclipboard(result)
        elseif type(toclipboard) == "function" then
            toclipboard(result)
        else
            error("Clipboard unavailable")
        end
    end)

    copy.Text = success and "COPIED!" or "ERROR"
    task.wait(1.5)
    copy.Text = "COPY"
end)

addLine("DUDOXA MM2 CHECKER READY")
addLine("Press SCAN to inspect PlayerGui")
