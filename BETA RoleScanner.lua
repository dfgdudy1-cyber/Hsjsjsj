
-- TORNADO HUB | PLAYER DATA INSPECTOR

local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local gui = Instance.new("ScreenGui")
gui.Name = "PlayerDataInspector"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.9,0,0.55,0)
frame.Position = UDim2.new(0.05,0,0.2,0)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.Parent = gui

local output = Instance.new("TextLabel")
output.Size = UDim2.new(1,-16,1,-50)
output.Position = UDim2.new(0,8,0,8)
output.BackgroundTransparency = 1
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextSize = 13
output.TextWrapped = true
output.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.new(1,-16,0,32)
close.Position = UDim2.new(0,8,1,-38)
close.Text = "CLOSE"
close.Parent = frame
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local lines = {}

local function add(s)
    table.insert(lines,s)
end

local obj = RS:FindFirstChild("GetPlayerData_REMOTE")

if not obj then
    add("GetPlayerData_REMOTE NOT FOUND")
else
    add("NAME: "..obj.Name)
    add("CLASS: "..obj.ClassName)
    add("FULL PATH: "..obj:GetFullName())

    for key,value in pairs(obj:GetAttributes()) do
        add("ATTRIBUTE: "..key.." = "..tostring(value))
    end

    for _,child in ipairs(obj:GetChildren()) do
        add("CHILD: "..child.Name.." ["..child.ClassName.."]")
    end

    add("")
    add("PLAYER LIST:")

    for _,p in ipairs(Players:GetPlayers()) do
        add(p.Name.." | "..p.DisplayName)
    end
end

output.Text = table.concat(lines,"\n")
