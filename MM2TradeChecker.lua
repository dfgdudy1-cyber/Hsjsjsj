
-- DUDOXA MM2 TRADE CHECKER
-- FULL MOBILE BLACK & WHITE EDITION

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MM2TradeChecker")
if old then old:Destroy() end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "MM2TradeChecker",
    ResetOnSpawn = false,
    DisplayOrder = 999999
}, playerGui)

local main = make("Frame", {
    Size = UDim2.fromOffset(310, 365),
    Position = UDim2.new(0.5, -155, 0.5, -182),
    BackgroundColor3 = Color3.fromRGB(10,10,10),
    BorderColor3 = Color3.new(1,1,1)
}, gui)

local title = make("TextLabel", {
    Size = UDim2.new(1,0,0,36),
    BackgroundColor3 = Color3.fromRGB(25,25,25),
    Text = "DUDOXA | MM2 TRADE CHECKER",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, main)

local keyBox = make("TextBox", {
    Position = UDim2.fromOffset(10,45),
    Size = UDim2.new(1,-20,0,34),
    BackgroundColor3 = Color3.fromRGB(35,35,35),
    TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "RBLXValue API key",
    Text = "",
    TextSize = 12,
    ClearTextOnFocus = false
}, main)

local saveButton = make("TextButton", {
    Position = UDim2.fromOffset(10,84),
    Size = UDim2.new(1,-20,0,30),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    Text = "SAVE API KEY",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 12
}, main)

local output = make("TextLabel", {
    Position = UDim2.fromOffset(10,123),
    Size = UDim2.new(1,-20,0,190),
    BackgroundColor3 = Color3.fromRGB(20,20,20),
    TextColor3 = Color3.new(1,1,1),
    Text = "OPEN A TRADE TO START",
    TextSize = 13,
    Font = Enum.Font.Gotham,
    TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top
}, main)

local status = make("TextLabel", {
    Position = UDim2.fromOffset(10,320),
    Size = UDim2.new(1,-20,0,25),
    BackgroundTransparency = 1,
    Text = "SCANNER: WAITING",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 11
}, main)

local minimize = make("TextButton", {
    Position = UDim2.new(1,-35,0,4),
    Size = UDim2.fromOffset(28,28),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    Text = "-",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 20
}, title)

local miniButton = make("TextButton", {
    Size = UDim2.fromOffset(45,45),
    Position = UDim2.new(0,15,0.5,0),
    BackgroundColor3 = Color3.fromRGB(10,10,10),
    BorderColor3 = Color3.new(1,1,1),
    Text = "D",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 20,
    Visible = false
}, gui)

local apiKey = ""
local valueCache = {}
local busy = false
local lastResult = ""

saveButton.MouseButton1Click:Connect(function()
    apiKey = keyBox.Text
    keyBox.Text = ""
    keyBox.PlaceholderText =
        apiKey ~= "" and "KEY SAVED" or "ENTER API KEY"
    status.Text = apiKey ~= "" and "API KEY SAVED" or "NO API KEY"
end)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    miniButton.Visible = true
end)

miniButton.MouseButton1Click:Connect(function()
    main.Visible = true
    miniButton.Visible = false
end)

-- DRAG WINDOW

local function makeDraggable(frame, handle)
    local dragging = false
    local startPosition
    local startInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startInput = input.Position
            startPosition = frame.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local delta = input.Position - startInput
            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeDraggable(main, title)
makeDraggable(miniButton, miniButton)

-- HTTP REQUEST

local function getRequestFunction()
    return request or http_request or (syn and syn.request)
end

local function getItemValue(itemName)
    if valueCache[itemName] ~= nil then
        return valueCache[itemName]
    end

    local req = getRequestFunction()
    if not req or apiKey == "" then
        return nil
    end

    local url = "https://api.rblxvalue.com/v2/items/"
        .. HttpService:UrlEncode(itemName:lower())

    local success, response = pcall(function()
        return req({
            Url = url,
            Method = "GET",
            Headers = {
                ["X-Api-Key"] = apiKey
            }
        })
    end)

    if not success or not response
        or response.StatusCode ~= 200 then
        return nil
    end

    local decoded, data = pcall(function()
        return HttpService:JSONDecode(response.Body)
    end)

    if not decoded or type(data) ~= "table" then
        return nil
    end

    local item = data.item or data
    local value = tonumber(item.value)

    if value then
        valueCache[itemName] = value
    end

    return value
end

-- TRADE SCANNER

local function isInsideInventory(obj, tradeGui)
    local current = obj

    while current and current ~= tradeGui do
        if current.Name == "Items" then
            return true
        end
        current = current.Parent
    end

    return false
end

local function isValidItemName(name)
    if type(name) ~= "string" then
        return false
    end

    name = name:gsub("^%s+", ""):gsub("%s+$", "")

    if #name < 2 or #name > 60 then
        return false
    end

    local lower = name:lower()

    local ignored = {
        ["loading"] = true,
        ["weapons"] = true,
        ["pets"] = true,
        ["effects"] = true,
        ["powers"] = true,
        ["emotes"] = true,
        ["radio"] = true,
        ["trade"] = true,
        ["accept"] = true,
        ["decline"] = true,
        ["confirm"] = true,
        ["cancel"] = true
    }

    if ignored[lower] then
        return false
    end

    if lower:match("^x%d+$") then
        return false
    end

    return true
end

local function findTradeItems()
    local tradeGui = playerGui:FindFirstChild("TradeGUI", true)
    if not tradeGui then
        return nil, nil, "TRADE GUI NOT FOUND"
    end

    local leftItems = {}
    local rightItems = {}
    local seen = {}

    local camera = workspace.CurrentCamera
    local screenMiddle = camera and camera.ViewportSize.X / 2 or 0

    for _, obj in ipairs(tradeGui:GetDescendants()) do
        if obj:IsA("TextLabel")
            and obj.Name == "Label"
            and not isInsideInventory(obj, tradeGui) then

            local name = obj.Text

            if isValidItemName(name) then
                local key = name:lower()

                if not seen[obj] then
                    seen[obj] = true

                    local x = obj.AbsolutePosition.X
                    local target

                    if screenMiddle > 0 and x < screenMiddle then
                        target = leftItems
                    else
                        target = rightItems
                    end

                    table.insert(target, name)
                end
            end
        end
    end

    return leftItems, rightItems, nil
end

-- CALCULATE TOTALS

local function calculate(items)
    local total = 0
    local unknown = {}

    for _, name in ipairs(items) do
        local value = getItemValue(name)

        if value then
            total = total + value
        else
            table.insert(unknown, name)
        end
    end

    return total, unknown
end

local function formatList(items)
    if #items == 0 then
        return "None"
    end

    return table.concat(items, ", ")
end

local function scan()
    if busy then return end
    busy = true

    if apiKey == "" then
        output.Text = "ENTER YOUR RBLXVALUE API KEY"
        status.Text = "SCANNER: NO API KEY"
        busy = false
        return
    end

    status.Text = "SCANNER: READING TRADE..."

    local left, right, err = findTradeItems()

    if err then
        output.Text = err
        status.Text = "SCANNER: WAITING"
        busy = false
        return
    end

    local leftTotal, leftUnknown = calculate(left)
    local rightTotal, rightUnknown = calculate(right)

    local difference = math.abs(leftTotal - rightTotal)
    local verdict

    if #left == 0 and #right == 0 then
        verdict = "WAITING FOR ITEMS"
    elseif #leftUnknown > 0 or #rightUnknown > 0 then
        verdict = "SOME VALUES UNKNOWN"
    elseif leftTotal > rightTotal then
        verdict = "YOU WIN"
    elseif leftTotal < rightTotal then
        verdict = "YOU LOSE"
    else
        verdict = "FAIR"
    end

    local message =
        "YOUR SIDE: " .. string.format("%.2f", leftTotal) ..
        "\nOTHER SIDE: " .. string.format("%.2f", rightTotal) ..
        "\nDIFFERENCE: " .. string.format("%.2f", difference) ..
        "\n\nRESULT: " .. verdict ..
        "\n\nYOUR ITEMS: " .. formatList(left) ..
        "\n\nOTHER ITEMS: " .. formatList(right)

    if #leftUnknown > 0 or #rightUnknown > 0 then
        message = message ..
            "\n\nUNKNOWN ITEMS: " ..
            formatList(leftUnknown) .. " | " ..
            formatList(rightUnknown)
    end

    output.Text = message
    status.Text = "SCANNER: ACTIVE"

    busy = false
end

-- AUTOMATIC UPDATES

task.spawn(function()
    while gui.Parent do
        scan()
        task.wait(2)
    end
end)

print("DUDOXA MM2 TRADE CHECKER LOADED")
