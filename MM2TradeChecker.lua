
-- DUDOXA MM2 TRADE CHECKER
-- MOBILE BLACK & WHITE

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

local function makeDraggable(button, object, onTap)
    local dragging = false
    local moved = false
    local startInput
    local startPosition

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            startInput = input.Position
            startPosition = object.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - startInput

            if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
                moved = true
            end

            object.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1
        ) then
            dragging = false
            if not moved and onTap then
                onTap()
            end
        end
    end)
end

makeDraggable(top, frame)

makeDraggable(mini, mini, function()
    frame.Visible = true
    mini.Visible = false
end)

hide.MouseButton1Click:Connect(function()
    frame.Visible = false
    mini.Visible = true
end)

local function clearOutput()
    for _,v in ipairs(output:GetChildren()) do
        if v:IsA("TextLabel") then
            v:Destroy()
        end
    end
end

local function addLine(text)
    local label = create("TextLabel", {
        Size = UDim2.new(1,-5,0,32),
        BackgroundColor3 = Color3.fromRGB(38,38,38),
        TextColor3 = Color3.new(1,1,1),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Text = text,
        ZIndex = 12
    }, output)
end

scan.MouseButton1Click:Connect(function()
    clearOutput()

    local count = 0
    local images = 0

    addLine("SCAN STARTED")

    for _,v in ipairs(gui:GetDescendants()) do
        if v:IsA("ImageLabel") or v:IsA("ImageButton") then
            if v.Image and v.Image ~= "" then
                images += 1
                count += 1
                addLine("IMAGE: "..v.Name.." | "..v.Image.." | "..v:GetFullName())
            end
        elseif v:IsA("TextLabel") or v:IsA("TextButton") then
            if v.Text and v.Text ~= "" then
                count += 1
                addLine("TEXT: "..v.Text.." | "..v:GetFullName())
            end
        end
    end

    addLine("IMAGES FOUND: "..images)
    addLine("TOTAL: "..count)
    addLine("SCAN COMPLETE")

    task.wait()
    output.CanvasSize = UDim2.new(
        0,0,0,layout.AbsoluteContentSize.Y + 10
    )
end)

copy.MouseButton1Click:Connect(function()
    local lines = {}

    for _,v in ipairs(output:GetChildren()) do
        if v:IsA("TextLabel") then
            table.insert(lines, v.Text)
        end
    end

    local result = table.concat(lines,"\n")

    if setclipboard then
        pcall(setclipboard,result)
    elseif toclipboard then
        pcall(toclipboard,result)
    end
end)

print("DUDOXA MM2 CHECKER LOADED")
