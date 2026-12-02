
-- DUDOXA MM2 TRADE CHECKER
-- MOBILE BLACK & WHITE EDITION

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MM2TradeChecker")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MM2TradeChecker"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 310, 0, 390)
main.Position = UDim2.new(0.5, -155, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(10,10,10)
main.BorderColor3 = Color3.new(1,1,1)
main.Parent = gui

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local title = make("TextLabel", {
    Size = UDim2.new(1,0,0,35),
    BackgroundColor3 = Color3.fromRGB(25,25,25),
    Text = "DUDOXA | MM2 TRADE CHECKER",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, main)

local keyBox = make("TextBox", {
    Position = UDim2.new(0,10,0,45),
    Size = UDim2.new(1,-20,0,35),
    BackgroundColor3 = Color3.fromRGB(35,35,35),
    TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "RBLXValue API key",
    Text = "",
    TextSize = 13,
    ClearTextOnFocus = false
}, main)

local saveButton = make("TextButton", {
    Position = UDim2.new(0,10,0,85),
    Size = UDim2.new(1,-20,0,30),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    Text = "SAVE KEY",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 13
}, main)

local scanButton = make("TextButton", {
    Position = UDim2.new(0,10,0,122),
    Size = UDim2.new(1,-20,0,35),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    Text = "GET ITEM VALUE",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 13
}, main)

local itemBox = make("TextBox", {
    Position = UDim2.new(0,10,0,165),
    Size = UDim2.new(1,-20,0,32),
    BackgroundColor3 = Color3.fromRGB(35,35,35),
    TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "Item name (e.g. corrupt)",
    Text = "",
    TextSize = 13
}, main)

local output = make("TextLabel", {
    Position = UDim2.new(0,10,0,205),
    Size = UDim2.new(1,-20,0,170),
    BackgroundColor3 = Color3.fromRGB(20,20,20),
    TextColor3 = Color3.new(1,1,1),
    Text = "Waiting...",
    TextSize = 13,
    TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top
}, main)

local apiKey = ""

saveButton.MouseButton1Click:Connect(function()
    apiKey = keyBox.Text
    keyBox.Text = ""
    keyBox.PlaceholderText = apiKey ~= "" and "KEY SAVED" or "Enter key"
end)

local function requestValue(itemName)
    local requestFunction = request
        or http_request
        or (syn and syn.request)

    if not requestFunction then
        return nil, "Delta HTTP request unavailable"
    end

    local url = "https://api.rblxvalue.com/v2/items/" ..
        HttpService:UrlEncode(itemName:lower())

    local success, response = pcall(function()
        return requestFunction({
            Url = url,
            Method = "GET",
            Headers = {
                ["X-Api-Key"] = apiKey
            }
        })
    end)

    if not success then
        return nil, tostring(response)
    end

    if not response or response.StatusCode ~= 200 then
        return nil, "API error: " ..
            tostring(response and response.StatusCode or "unknown")
    end

    local decodedSuccess, data = pcall(function()
        return HttpService:JSONDecode(response.Body)
    end)

    if not decodedSuccess then
        return nil, "Invalid API response"
    end

    local item = data.item or data
    return item, nil
end

scanButton.MouseButton1Click:Connect(function()
    if apiKey == "" then
        output.Text = "Enter and save your API key first."
        return
    end

    local name = itemBox.Text
    if name == "" then
        output.Text = "Enter an item name."
        return
    end

    output.Text = "Loading value..."

    task.spawn(function()
        local item, err = requestValue(name)

        if not item then
            output.Text = "ERROR:\n" .. tostring(err)
            return
        end

        output.Text =
            "ITEM: " .. tostring(item.name or name) ..
            "\nVALUE: " .. tostring(item.value or "Unknown") ..
            "\nDEMAND: " .. tostring(item.demand or "Unknown") ..
            "\nSTABILITY: " .. tostring(item.stability or "Unknown")
    end)
end)

-- DRAG WINDOW
local dragging = false
local dragStart, startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

print("DUDOXA MM2 TRADE CHECKER loaded")
