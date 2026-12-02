-- DUDOXA RBLXVALUE API INPUT
local apiKey = ""

local keyFrame = Instance.new("Frame")
keyFrame.Name = "APIKeyFrame"
keyFrame.Size = UDim2.new(1, -20, 0, 90)
keyFrame.Position = UDim2.new(0, 10, 0, 390)
keyFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
keyFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
keyFrame.Parent = gui

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -20, 0, 35)
keyBox.Position = UDim2.new(0, 10, 0, 8)
keyBox.PlaceholderText = "RBLXValue API Key"
keyBox.Text = ""
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
keyBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
keyBox.Parent = keyFrame

local saveKey = Instance.new("TextButton")
saveKey.Size = UDim2.new(1, -20, 0, 30)
saveKey.Position = UDim2.new(0, 10, 0, 50)
saveKey.Text = "SAVE API KEY"
saveKey.TextColor3 = Color3.new(1, 1, 1)
saveKey.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
saveKey.Parent = keyFrame

saveKey.MouseButton1Click:Connect(function()
    apiKey = keyBox.Text
    keyBox.Text = ""
    keyBox.PlaceholderText = apiKey ~= "" and "KEY SAVED" or "ENTER KEY"
end)
