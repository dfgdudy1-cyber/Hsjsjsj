
-- TORNADO HUB | INSTRUCTIONS SCANNER

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local gui = Instance.new("ScreenGui")
gui.Name = "InstructionsScanner"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.9, 0, 0.7, 0)
frame.Position = UDim2.new(0.05, 0, 0.15, 0)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.Parent = gui

local output = Instance.new("TextLabel")
output.Size = UDim2.new(1,-16,1,-55)
output.Position = UDim2.new(0,8,0,8)
output.BackgroundTransparency = 1
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextSize = 13
output.TextWrapped = true
output.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.new(1,-16,0,35)
close.Position = UDim2.new(0,8,1,-42)
close.Text = "CLOSE"
close.Parent = frame

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local folder = RS:FindFirstChild("MainGUI")
if folder then
    folder = folder:FindFirstChild("Game")
end
if folder then
    folder = folder:FindFirstChild("Instructions")
end

if not folder then
    output.Text = "Instructions folder not found."
    return
end

local lines = {}

local function inspect(obj)
    table.insert(lines, "OBJECT: " .. obj:GetFullName())
    table.insert(lines, "CLASS: " .. obj.ClassName)

    if obj:IsA("GuiObject") then
        table.insert(lines, "VISIBLE: " .. tostring(obj.Visible))
    end

    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
        table.insert(lines, "TEXT: " .. obj.Text)
    end

    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        table.insert(lines, "IMAGE: " .. obj.Image)
    end

    table.insert(lines, "----------")
end

inspect(folder)

for _, obj in ipairs(folder:GetDescendants()) do
    inspect(obj)
end

output.Text = table.concat(lines, "\n")
