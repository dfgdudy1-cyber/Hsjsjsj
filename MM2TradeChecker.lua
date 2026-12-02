-- DUDOXA MM2 TRADE CHECKER
-- MOBILE BLACK & WHITE

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")

local old = gui:FindFirstChild("DUDOXA_SCAN")
if old then old:Destroy() end

local screen = Instance.new("ScreenGui")
screen.Name = "DUDOXA_SCAN"
screen.ResetOnSpawn = false
screen.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(300, 330)
frame.Position = UDim2.new(0.5, -150, 0.5, -165)
frame.BackgroundColor3 = Color3.fromRGB(12,12,12)
frame.BorderColor3 = Color3.fromRGB(255,255,255)
frame.Parent = screen

local top = Instance.new("TextButton")
top.Size = UDim2.new(1,0,0,38)
top.BackgroundColor3 = Color3.fromRGB(30,30,30)
top.Text = "DUDOXA  |  MM2"
top.TextColor3 = Color3.new(1,1,1)
top.TextSize = 16
top.Parent = frame

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(35,30)
minimize.Position = UDim2.new(1,-39,0,4)
minimize.BackgroundColor3 = Color3.fromRGB(55,55,55)
minimize.Text = "_"
minimize.TextColor3 = Color3.new(1,1,1)
minimize.Parent = frame

local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1,-16,0,34)
scan.Position = UDim2.fromOffset(8,44)
scan.BackgroundColor3 = Color3.fromRGB(45,45,45)
scan.Text = "SCAN TRADE"
scan.TextColor3 = Color3.new(1,1,1)
scan.TextSize = 14
scan.Parent = frame

local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1,-16,1,-88)
output.Position = UDim2.fromOffset(8,82)
output.BackgroundColor3 = Color3.fromRGB(22,22,22)
output.BorderSizePixel = 0
output.ScrollBarThickness = 4
output.CanvasSize = UDim2.new()
output.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,3)
layout.Parent = output

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(48,48)
mini.Position = UDim2.new(0,20,0.5,0)
mini.BackgroundColor3 = Color3.fromRGB(15,15,15)
mini.BorderColor3 = Color3.new(1,1,1)
mini.Text = "T"
mini.TextColor3 = Color3.new(1,1,1)
mini.TextSize = 22
mini.Visible = false
mini.Parent = screen

-- DRAG WINDOW
local dragging = false
local dragStart
local startPos

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- MINIMIZE
minimize.MouseButton1Click:Connect(function()
    frame.Visible = false
    mini.Visible = true
end)

mini.MouseButton1Click:Connect(function()
    frame.Visible = true
    mini.Visible = false
end)

-- OUTPUT
local function clearOutput()
    for _,v in ipairs(output:GetChildren()) do
        if v:IsA("TextLabel") then
            v:Destroy()
        end
    end
end

local function addLine(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,-5,0,27)
    label.BackgroundColor3 = Color3.fromRGB(38,38,38)
    label.TextColor3 = Color3.new(1,1,1)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = "  "..text
    label.Parent = output
end

-- SCAN
scan.MouseButton1Click:Connect(function()
    clearOutput()

    local count = 0
    local images = 0

    for _,v in ipairs(gui:GetDescendants()) do
        if v:IsA("ImageLabel") or v:IsA("ImageButton") then
            if v.Image and v.Image ~= "" then
                images += 1
                if count < 35 then
                    addLine("IMAGE: "..v.Name)
                    count += 1
                end
            end
        elseif v:IsA("TextLabel") or v:IsA("TextButton") then
            local t = v.Text
            if t and t ~= "" and count < 35 then
                addLine("TEXT: "..string.sub(t,1,35))
                count += 1
            end
        end
    end

    addLine("IMAGES FOUND: "..images)
    addLine("SCAN COMPLETE")
    output.CanvasSize = UDim2.new(
        0,0,0,layout.AbsoluteContentSize.Y + 8
    )
end)

print("DUDOXA MM2 LOADED")
