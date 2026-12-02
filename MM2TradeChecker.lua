
-- DUDOXA MM2 TRADE CHECKER
-- AUTO SCAN V2 | MOBILE B&W

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MM2TradeChecker")
if old then old:Destroy() end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "MM2TradeChecker",
    ResetOnSpawn = false,
    DisplayOrder = 999999
}, playerGui)

local main = make("Frame", {
    Size = UDim2.fromOffset(310,365),
    Position = UDim2.new(0.5,-155,0.5,-182),
    BackgroundColor3 = Color3.fromRGB(10,10,10),
    BorderColor3 = Color3.new(1,1,1)
},gui)

local title = make("TextLabel", {
    Size = UDim2.new(1,0,0,36),
    BackgroundColor3 = Color3.fromRGB(25,25,25),
    Text = "DUDOXA | MM2 TRADE",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 13,
    Font = Enum.Font.GothamBold
},main)

local keyBox = make("TextBox", {
    Position = UDim2.fromOffset(10,45),
    Size = UDim2.new(1,-20,0,34),
    BackgroundColor3 = Color3.fromRGB(35,35,35),
    TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "RBLXValue API key",
    Text = "",
    TextSize = 12,
    ClearTextOnFocus = false
},main)

local saveButton = make("TextButton", {
    Position = UDim2.fromOffset(10,84),
    Size = UDim2.new(1,-20,0,30),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    Text = "SAVE API KEY",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 12
},main)

local output = make("TextLabel", {
    Position = UDim2.fromOffset(10,123),
    Size = UDim2.new(1,-20,0,190),
    BackgroundColor3 = Color3.fromRGB(20,20,20),
    TextColor3 = Color3.new(1,1,1),
    Text = "OPEN A TRADE TO START",
    TextSize = 12,
    TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top
},main)

local status = make("TextLabel", {
    Position = UDim2.fromOffset(10,320),
    Size = UDim2.new(1,-20,0,25),
    BackgroundTransparency = 1,
    Text = "SCANNER: WAITING",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 11
},main)

local apiKey = ""
local cache = {}
local busy = false

saveButton.MouseButton1Click:Connect(function()
    apiKey = keyBox.Text
    keyBox.Text = ""
    keyBox.PlaceholderText =
        apiKey ~= "" and "KEY SAVED" or "ENTER API KEY"
end)

-- DRAG

local dragging = false
local dragStart
local startPos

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

-- API

local function getValue(name)
    if cache[name] ~= nil then
        return cache[name]
    end

    local req = request or http_request or (syn and syn.request)
    if not req or apiKey == "" then return nil end

    local ok, response = pcall(function()
        return req({
            Url = "https://api.rblxvalue.com/v2/items/"
                .. HttpService:UrlEncode(name:lower()),
            Method = "GET",
            Headers = {
                ["X-Api-Key"] = apiKey
            }
        })
    end)

    if not ok or not response or response.StatusCode ~= 200 then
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

    if value then cache[name] = value end
    return value
end

-- FILTER TEXT

local ignored = {
    loading = true,
    weapons = true,
    pets = true,
    effects = true,
    powers = true,
    emotes = true,
    trade = true,
    accept = true,
    decline = true,
    confirm = true,
    cancel = true,
    inventory = true,
    youroffer = true,
    theiroffer = true
}

local function cleanName(text)
    if type(text) ~= "string" then return nil end

    text = text:gsub("^%s+",""):gsub("%s+$","")
    if #text < 2 or #text > 55 then return nil end

    local lower = text:lower()

    if ignored[lower] then return nil end
    if lower:match("^x%d+$") then return nil end
    if lower:match("^%d+%.?%d*$") then return nil end
    if lower:find("accept") or lower:find("decline") then
        return nil
    end

    return text
end

-- FIND TRADE LABELS

local function scanTrade()
    local tradeGui = playerGui:FindFirstChild("TradeGUI", true)

    if not tradeGui then
        return nil,nil,"TRADE GUI NOT FOUND"
    end

    local camera = workspace.CurrentCamera
    if not camera then
        return nil,nil,"CAMERA NOT FOUND"
    end

    local middle = camera.ViewportSize.X / 2
    local left = {}
    local right = {}
    local seen = {}
    local found = 0

    for _,obj in ipairs(tradeGui:GetDescendants()) do
        if obj:IsA("TextLabel") and obj.Visible then

            local insideInventory = false
            local parent = obj.Parent

            while parent and parent ~= tradeGui do
                if parent.Name == "Items" then
                    insideInventory = true
                    break
                end
                parent = parent.Parent
            end

            if not insideInventory then
                local name = cleanName(obj.Text)

                if name then
                    local pos = obj.AbsolutePosition
                    local size = obj.AbsoluteSize

                    if size.X > 0 and size.Y > 0 then
                        local key = name:lower()

                        if not seen[key .. tostring(pos.X)] then
                            seen[key .. tostring(pos.X)] = true
                            found = found + 1

                            if pos.X + size.X/2 < middle then
                                table.insert(left,name)
                            else
                                table.insert(right,name)
                            end
                        end
                    end
                end
            end
        end
    end

    return left,right,nil,found
end

-- CALCULATE

local function calculate(items)
    local total = 0
    local unknown = {}

    for _,name in ipairs(items) do
        local value = getValue(name)

        if value then
            total = total + value
        else
            table.insert(unknown,name)
        end
    end

    return total,unknown
end

local function listText(items)
    if #items == 0 then return "NONE" end
    return table.concat(items,", ")
end

local function scan()
    if busy then return end
    busy = true

    if apiKey == "" then
        output.Text = "ENTER YOUR API KEY"
        status.Text = "SCANNER: NO KEY"
        busy = false
        return
    end

    local left,right,err,found = scanTrade()

    if err then
        output.Text = err
        status.Text = "SCANNER: WAITING"
        busy = false
        return
    end

    local leftTotal,leftUnknown = calculate(left)
    local rightTotal,rightUnknown = calculate(right)

    local verdict = "WAITING FOR ITEMS"

    if #left > 0 or #right > 0 then
        if #leftUnknown > 0 or #rightUnknown > 0 then
            verdict = "UNKNOWN ITEM VALUE"
        elseif leftTotal > rightTotal then
            verdict = "YOU WIN"
        elseif leftTotal < rightTotal then
            verdict = "YOU LOSE"
        else
            verdict = "FAIR"
        end
    end

    output.Text =
        "YOUR SIDE: " .. string.format("%.2f",leftTotal) ..
        "\nOTHER SIDE: " .. string.format("%.2f",rightTotal) ..
        "\nDIFFERENCE: " .. string.format("%.2f",math.abs(leftTotal-rightTotal)) ..
        "\nRESULT: " .. verdict ..
        "\n\nYOUR ITEMS: " .. listText(left) ..
        "\nOTHER ITEMS: " .. listText(right) ..
        "\n\nUNKNOWN: " .. listText(leftUnknown) ..
        " | " .. listText(rightUnknown)

    status.Text = "TEXTS FOUND: " .. tostring(found or 0)
    busy = false
end

task.spawn(function()
    while gui.Parent do
        scan()
        task.wait(2)
    end
end)

print("DUDOXA MM2 TRADE CHECKER V2 LOADED")
