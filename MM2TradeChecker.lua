
-- DUDOXA MM2 TRADE CHECKER
-- MOBILE BLACK & WHITE
-- ROUND D BUTTON + MINIMIZE

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MM2TradeChecker")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MM2TradeChecker"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = playerGui

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function stroke(obj, thickness)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255,255,255)
    s.Thickness = thickness or 1
    s.Parent = obj
end

-- MAIN WINDOW
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 285, 0, 245)
main.Position = UDim2.new(0.5, -142, 0.5, -122)
main.BackgroundColor3 = Color3.fromRGB(12,12,12)
main.BorderSizePixel = 0
main.Parent = gui
corner(main, 12)
stroke(main, 1.5)

-- TITLE BAR
local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,38)
top.BackgroundColor3 = Color3.fromRGB(25,25,25)
top.BorderSizePixel = 0
top.Parent = main
corner(top, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-75,1,0)
title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1
title.Text = "DUDOXA MM2"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

-- MINIMIZE BUTTON
local minimize = Instance.new("TextButton")
minimize.Size = UDim2.new(0,30,0,28)
minimize.Position = UDim2.new(1,-38,0,5)
minimize.BackgroundColor3 = Color3.fromRGB(55,55,55)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1,1,1)
minimize.TextSize = 18
minimize.Font = Enum.Font.GothamBold
minimize.Parent = top
corner(minimize, 7)

-- ROUND D BUTTON
local floating = Instance.new("TextButton")
floating.Size = UDim2.new(0,52,0,52)
floating.Position = UDim2.new(0,18,0.5,-26)
floating.BackgroundColor3 = Color3.fromRGB(10,10,10)
floating.Text = "D"
floating.TextColor3 = Color3.new(1,1,1)
floating.TextSize = 25
floating.Font = Enum.Font.GothamBold
floating.Visible = false
floating.Parent = gui
corner(floating, 100)
stroke(floating, 2)

-- CONTENT
local function makeLabel(text, y, size)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,-20,0,size or 30)
    label.Position = UDim2.new(0,10,0,y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1,1,1)
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = main
    return label
end

makeLabel("YOUR SIDE: 0", 52).Name = "YourSide"
makeLabel("THEIR SIDE: 0", 87).Name = "TheirSide"
makeLabel("DIFFERENCE: 0", 122).Name = "Difference"

local result = makeLabel("RESULT: WAITING FOR TRADE", 163, 30)
result.Font = Enum.Font.GothamBold
result.TextSize = 13
result.Name = "Result"

local status = makeLabel("Waiting for trade...", 205, 25)
status.TextColor3 = Color3.fromRGB(170,170,170)
status.TextSize = 11
status.Name = "Status"

-- MINIMIZE / RESTORE
minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    floating.Visible = true
end)

floating.MouseButton1Click:Connect(function()
    floating.Visible = false
    main.Visible = true
end)

-- DRAG WINDOW
local function makeDraggable(object, handle)
    local dragging = false
    local dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = object.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart
            object.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(main, top)
makeDraggable(floating, floating)

-- STATUS
status.Text = "UI READY | TRADE SCANNER NOT CONNECTED"

print("DUDOXA MM2 Trade Checker loaded")
