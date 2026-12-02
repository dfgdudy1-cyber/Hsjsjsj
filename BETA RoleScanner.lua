
-- TORNADO HUB | MM2 DATA SCANNER
-- On-screen diagnostic

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("RoleScanner")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RoleScanner"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.9, 0, 0.72, 0)
frame.Position = UDim2.new(0.05, 0, 0.12, 0)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,35)
title.BackgroundColor3 = Color3.fromRGB(40,40,40)
title.TextColor3 = Color3.new(1,1,1)
title.Text = "TORNADO | MM2 DATA SCANNER"
title.TextScaled = true
title.Parent = frame

local output = Instance.new("TextLabel")
output.Position = UDim2.new(0,8,0,42)
output.Size = UDim2.new(1,-16,1,-90)
output.BackgroundTransparency = 1
output.TextColor3 = Color3.new(1,1,1)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextSize = 12
output.TextWrapped = true
output.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.new(1,-16,0,35)
close.Position = UDim2.new(0,8,1,-40)
close.Text = "CLOSE"
close.Parent = frame

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local keywords = {
    "role", "murder", "sheriff", "innocent",
    "playerdata", "killer", "traitor"
}

local lines = {}
local count = 0
local MAX_RESULTS = 55

local function relevant(name)
    name = name:lower()
    for _, word in ipairs(keywords) do
        if name:find(word, 1, true) then
            return true
        end
    end
    return false
end

local function add(text)
    if count >= MAX_RESULTS then return end
    count += 1
    table.insert(lines, text)
end

local function scan(root)
    for _, obj in ipairs(root:GetDescendants()) do
        if count >= MAX_RESULTS then break end

        if relevant(obj.Name) then
            add("\nOBJECT: " .. obj:GetFullName())
            add("CLASS: " .. obj.ClassName)

            if obj:IsA("StringValue")
            or obj:IsA("IntValue")
            or obj:IsA("NumberValue")
            or obj:IsA("BoolValue") then
                add("VALUE: " .. tostring(obj.Value))
            end

            if obj:IsA("TextLabel")
            or obj:IsA("TextButton") then
                add("TEXT: " .. obj.Text)
            end

            for key, value in pairs(obj:GetAttributes()) do
                add("ATTRIBUTE: " .. key .. " = " .. tostring(value))
            end
        end
    end
end

output.Text = "Scanning game data..."

task.wait(1)

scan(RS)
scan(Workspace)

for _, p in ipairs(Players:GetPlayers()) do
    scan(p)
end

if count == 0 then
    output.Text = "No matching objects found."
else
    output.Text = table.concat(lines, "\n")
end

