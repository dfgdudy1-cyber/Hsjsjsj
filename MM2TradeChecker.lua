
-- MM2 TRADE CHECKER
-- BLACK & WHITE UI

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "MM2TradeChecker"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(250, 190)
frame.Position = UDim2.new(0.5, -125, 0.5, -95)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.BorderSizePixel = 1
frame.BorderColor3 = Color3.new(1,1,1)
frame.Active = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0,10)
corner.Parent = frame

local function makeLabel(text, y, size)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1,-20,0,25)
    l.Position = UDim2.fromOffset(10,y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.new(1,1,1)
    l.Font = Enum.Font.GothamBold
    l.TextSize = size or 16
    l.Parent = frame
    return l
end

makeLabel("MM2 TRADE CHECKER", 8, 18)

local function makeInput(y, placeholder)
    local b = Instance.new("TextBox")
    b.Size = UDim2.new(1,-20,0,30)
    b.Position = UDim2.fromOffset(10,y)
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.TextColor3 = Color3.new(1,1,1)
    b.PlaceholderText = placeholder
    b.Text = ""
    b.ClearTextOnFocus = false
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.Parent = frame
    return b
end

local your = makeInput(40,"YOUR VALUE")
local their = makeInput(78,"THEIR VALUE")
local result = makeLabel("WAITING...", 116, 20)
local diff = makeLabel("", 140, 14)

local function calculate()
    local a = tonumber(your.Text)
    local b = tonumber(their.Text)

    if not a or not b then
        result.Text = "ENTER VALUES"
        diff.Text = ""
        return
    end

    if a < b then
        result.Text = "WIN"
    elseif a > b then
        result.Text = "LOSE"
    else
        result.Text = "FAIR"
    end

    diff.Text = "DIFFERENCE: "..math.abs(a-b)
end

your:GetPropertyChangedSignal("Text"):Connect(calculate)
their:GetPropertyChangedSignal("Text"):Connect(calculate)

print("MM2 CHECKER UI LOADED")
