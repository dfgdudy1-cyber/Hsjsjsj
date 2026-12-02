-- DUDOXA MM2 ITEM SCANNER
-- DELTA MOBILE

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")

local old = gui:FindFirstChild("DUDOXA_SCAN")
if old then old:Destroy() end

local screen = Instance.new("ScreenGui")
screen.Name = "DUDOXA_SCAN"
screen.ResetOnSpawn = false
screen.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 310, 0, 350)
frame.Position = UDim2.new(0.5, -155, 0.5, -175)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.Parent = screen

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,35)
title.BackgroundTransparency = 1
title.Text = "DUDOXA | MM2 SCANNER"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 17
title.Parent = frame

local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1,-20,0,35)
scan.Position = UDim2.new(0,10,0,40)
scan.Text = "SCAN TRADE"
scan.TextColor3 = Color3.new(1,1,1)
scan.BackgroundColor3 = Color3.fromRGB(45,45,45)
scan.Parent = frame

local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1,-20,1,-90)
output.Position = UDim2.new(0,10,0,80)
output.BackgroundColor3 = Color3.fromRGB(25,25,25)
output.CanvasSize = UDim2.new(0,0,0,0)
output.ScrollBarThickness = 5
output.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,4)
layout.Parent = output

local function addLine(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,-5,0,35)
    label.BackgroundColor3 = Color3.fromRGB(40,40,40)
    label.TextColor3 = Color3.new(1,1,1)
    label.TextSize = 11
    label.TextWrapped = true
    label.Text = text
    label.Parent = output
end

scan.MouseButton1Click:Connect(function()
    for _,v in ipairs(output:GetChildren()) do
        if v:IsA("TextLabel") then
            v:Destroy()
        end
    end

    local count = 0

    for _,v in ipairs(gui:GetDescendants()) do
        if v:IsA("ImageLabel") or v:IsA("ImageButton") then
            local image = v.Image
            if image and image ~= "" then
                count += 1
                addLine("IMAGE "..count.." | "..image.." | "..v:GetFullName())
            end
        elseif v:IsA("TextLabel") or v:IsA("TextButton") then
            local t = v.Text
            if t and t ~= "" then
                count += 1
                addLine("TEXT "..count.." | "..t.." | "..v:GetFullName())
            end
        end
    end

    addLine("TOTAL FOUND: "..count)
    output.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 10)
end)
