
-- TORNADO HUB | ROLE SCANNER
-- On-screen diagnostic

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
frame.Size = UDim2.new(0.85, 0, 0.55, 0)
frame.Position = UDim2.new(0.075, 0, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundColor3 = Color3.fromRGB(35,35,35)
title.TextColor3 = Color3.new(1,1,1)
title.Text = "TORNADO ROLE SCANNER"
title.TextScaled = true
title.Parent = frame

local output = Instance.new("TextLabel")
output.Position = UDim2.new(0,8,0,45)
output.Size = UDim2.new(1,-16,1,-90)
output.BackgroundTransparency = 1
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextSize = 13
output.TextWrapped = true
output.Parent = frame

local function scan()
    local lines = {}

    local function inspect(root)
        for _, obj in ipairs(root:GetDescendants()) do
            local n = obj.Name:lower()

            if n:find("role") or n:find("murder")
            or n:find("sheriff") or n:find("innocent") then
                table.insert(lines, obj:GetFullName())
            end
        end
    end

    inspect(ReplicatedStorage)

    for _, p in ipairs(Players:GetPlayers()) do
        inspect(p)
    end

    if #lines == 0 then
        return "Данные ролей не найдены.\n"
            .. "Проверь игру и повтори сканирование."
    end

    return table.concat(lines, "\n")
end

output.Text = "Сканирование...\n"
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
