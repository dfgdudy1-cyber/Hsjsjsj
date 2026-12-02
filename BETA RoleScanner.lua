
-- TORNADO HUB | ROLE SCANNER BETA 2

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("RoleScanner")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RoleScanner"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.9, 0, 0.65, 0)
frame.Position = UDim2.new(0.05, 0, 0.15, 0)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundColor3 = Color3.fromRGB(40,40,40)
title.TextColor3 = Color3.new(1,1,1)
title.Text = "TORNADO ROLE SCANNER BETA 2"
title.TextScaled = true
title.Parent = frame

local output = Instance.new("TextLabel")
output.Position = UDim2.new(0,8,0,45)
output.Size = UDim2.new(1,-16,1,-95)
output.BackgroundTransparency = 1
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextSize = 12
output.TextWrapped = true
output.Parent = frame

local function inspect(obj, lines)
    table.insert(lines, "OBJECT: " .. obj:GetFullName())
    table.insert(lines, "CLASS: " .. obj.ClassName)

    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
        table.insert(lines, "TEXT: " .. obj.Text)
    end

    if obj:IsA("GuiObject") then
        table.insert(lines, "VISIBLE: " .. tostring(obj.Visible))
    end

    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        table.insert(lines, "IMAGE: " .. obj.Image)
    end

    for _, child in ipairs(obj:GetChildren()) do
        table.insert(lines, "CHILD: " .. child.Name .. " [" .. child.ClassName .. "]")
    end

    table.insert(lines, "----------------")
end

local function scan()
    local lines = {}
    local scoreboard = ReplicatedStorage:FindFirstChild("MainGUI")

    if not scoreboard then
        return "MainGUI не найден."
    end

    local targets = {
        "Murderer",
        "Sheriff"
    }

    for _, name in ipairs(targets) do
        for _, obj in ipairs(scoreboard:GetDescendants()) do
            if obj.Name == name then
                inspect(obj, lines)
            end
        end
    end

    if #lines == 0 then
        return "Объекты не найдены."
    end

    return table.concat(lines, "\n")
end

output.Text = "Проверка объектов..."
task.wait(1)
output.Text = scan()

local close = Instance.new("TextButton")
close.Size = UDim2.new(1,-16,0,35)
close.Position = UDim2.new(0,8,1,-40)
close.BackgroundColor3 = Color3.fromRGB(55,55,55)
close.TextColor3 = Color3.new(1,1,1)
close.Text = "ЗАКРЫТЬ"
close.Parent = frame

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
