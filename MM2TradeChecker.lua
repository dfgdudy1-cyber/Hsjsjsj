
-- DUDOXA MM2 TRADE CHECKER
-- MOBILE EDITION
-- AUTO SCANNER + CUSTOM VALUES
-- ROUND D BUTTON + MINIMIZE

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("MM2TradeChecker")
if old then old:Destroy() end

-- =====================================
-- ITEM DATABASE
-- =====================================

local Values = {}

local function add(names, value)
    for name in string.gmatch(names, "[^|]+") do
        Values[string.lower(name)] = value
    end
end

-- GODLY / KNIVES
add("Eternalcane",18)
add("Minty|Jinglegun|Iceblaster|Hallowgun",17)
add("Frostbite|Bioblade|Gemstone|Vampire's Edge|Hallow's Edge|Spider|BattleAxe II",15)
add("Pumpking|Boneblade|Gingerblade|Ginger Luger",14)
add("Hallow's Blade",13)
add("BattleAxe|Eternal IV",12)
add("Eternal III|Eternal II|Eternal|Ice Dragon|Frostsaber|Chill|Flames|Winter's Edge|Xmas",10)
add("Saw|Handsaw|Snowflake|Frostbird|Ice Shard|Ghostblade|Nebula",7)
add("Eggblade|Prismatic|Peppermint",5)
add("Cookieblade|Seer|Blue Seer|Red Seer|Purple Seer",4)
add("Orange Seer|Yellow Seer",3)

-- PETS
add("Ice Phoenix",10)
add("Fire Bat|Fire Bear|Fire Bunny|Fire Cat|Fire Dog|Fire Fox|Fire Pig",8)
add("Ghosty|Phoenix|Sammy|Steambird",7)
add("Electro|Deathspeaker",6)
add("Skelly|Traveller",5)

-- LEGENDARY
add("Prism|Pumpkin|Radioactive|Rainbow (Legendary)|Red Fire|Reindeer|Rift|Royal|Ruby",3)
add("Sakura (Legendary)|Shadow (Legendary)|Shiny|Silver|Skeleton|Skull",3)
add("Snowflake (Legendary)|Snowman|Solar|Soul|Sparkle|Spooky|Star|Steel|Storm",3)
add("Sun|Sunset|Sweet|Tidal|Toxic|Tree|Vampire|Venom|Void|Volcano|Webs|Winter|Witch|Wolf|Xmas (Legendary)|Zombie",3)

-- UNCOMMON
add("Potion (2017)",5)
add("Bats (Uncommon)|Ghosts (Uncommon)",4)
add("Snowy",4)
add("Lights (Нож)|Lights (Пистолет)",3)
add("Cheesy|Gingerbread (Нож)|Gingerbread (Пистолет)|Holly (Нож)|Holly (Пистолет)",2)
add("Jingle (Uncommon)|Present|Ribbon|Santa (Uncommon)|Snowflake (Uncommon)|Tree (Uncommon)|Wreath",2)

-- COMMON
add("Glitch 1",65)
add("Glitch 2",60)
add("Skool",30)
add("TNL",25)
add("Infected|Patrick",20)
add("Neon (Common)",15)
add("Reptile (Common)",12)
add("Grind",10)
add("Euro|Gifted",8)
add("Cane (2015)",6)
add("Coal (2015)|Elf (2016)|Santa (2016)|Snowman (2016)|Wrapped (Common)",5)
add("2016|2017|2018|2019",4)
add("Candy Corn (Common)|Sub",3)
add("Denis|Alex|Corl|Sketchy",2)

-- STANDARD
add("Torn|Trash|Twig|Varnish|Wall|Weathered|Whiteout|Worn|Wrapped (Standard)|Zinc",0.05)

-- =====================================
-- AMBIGUOUS ITEMS
-- =====================================

local ambiguous = {
    ["frostbird"] = true,
    ["santa"] = true,
    ["tree"] = true,
    ["snowflake"] = true,
    ["rainbow"] = true,
    ["sakura"] = true,
    ["shadow"] = true,
    ["xmas"] = true,
    ["gingerbread"] = true,
    ["lights"] = true,
    ["holly"] = true
}

-- =====================================
-- GUI
-- =====================================

local gui = Instance.new("ScreenGui")
gui.Name = "MM2TradeChecker"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = playerGui

local function round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function outline(obj)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255,255,255)
    s.Thickness = 1.3
    s.Parent = obj
end

local main = Instance.new("Frame")
main.Size = UDim2.new(0,290,0,270)
main.Position = UDim2.new(0.5,-145,0.5,-135)
main.BackgroundColor3 = Color3.fromRGB(12,12,12)
main.BorderSizePixel = 0
main.Parent = gui
round(main,12)
outline(main)

local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,38)
top.BackgroundColor3 = Color3.fromRGB(30,30,30)
top.BorderSizePixel = 0
top.Parent = main
round(top,10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-80,1,0)
title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1
title.Text = "DUDOXA MM2"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.new(0,30,0,28)
minimize.Position = UDim2.new(1,-36,0,5)
minimize.BackgroundColor3 = Color3.fromRGB(65,65,65)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1,1,1)
minimize.TextSize = 18
minimize.Parent = top
round(minimize,7)

local floating = Instance.new("TextButton")
floating.Size = UDim2.new(0,52,0,52)
floating.Position = UDim2.new(0,18,0.5,-26)
floating.BackgroundColor3 = Color3.fromRGB(10,10,10)
floating.Text = "D"
floating.TextColor3 = Color3.new(1,1,1)
floating.TextSize = 25
floating.Font = Enum.Font.GothamBold
floating.Visible = false
floating.Parent = gui
round(floating,100)
outline(floating)

local function label(text,y,height)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1,-20,0,height or 27)
    l.Position = UDim2.new(0,10,0,y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.new(1,1,1)
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = main
    return l
end

local yourLabel = label("YOUR SIDE: 0",52)
local theirLabel = label("THEIR SIDE: 0",83)
local diffLabel = label("DIFFERENCE: 0",114)

local resultLabel = label("RESULT: WAITING",151,30)
resultLabel.Font = Enum.Font.GothamBold
resultLabel.TextSize = 15

local statusLabel = label("Searching for trade...",190,35)
statusLabel.TextSize = 11
statusLabel.TextColor3 = Color3.fromRGB(180,180,180)

local unknownLabel = label("UNKNOWN: 0",226,25)
unknownLabel.TextSize = 11

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    floating.Visible = true
end)

floating.MouseButton1Click:Connect(function()
    floating.Visible = false
    main.Visible = true
end)

-- =====================================
-- DRAG
-- =====================================

local function draggable(object, handle)
    local dragging = false
    local startPos
    local startInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startInput = input.Position
            startPos = object.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local delta = input.Position - startInput
            object.Position = UDim2.new(
                startPos.X.Scale,startPos.X.Offset+delta.X,
                startPos.Y.Scale,startPos.Y.Offset+delta.Y
            )
        end
    end)
end

draggable(main,top)
draggable(floating,floating)

-- =====================================
-- SCANNER HELPERS
-- =====================================

local function clean(text)
    text = string.lower(text or "")
    text = text:gsub("^%s+",""):gsub("%s+$","")
    text = text:gsub("^x%d+%s*","")
    text = text:gsub("%s*x%d+$","")
    text = text:gsub("\n"," ")
    return text
end

local function isInventory(obj)
    local current = obj
    for i = 1,8 do
        if not current then break end
        if string.lower(current.Name) == "items" then
            return true
        end
        current = current.Parent
    end
    return false
end

local function isTradeObject(obj)
    local current = obj
    for i = 1,12 do
        if not current then break end
        if string.find(string.lower(current.Name),"tradegui") then
            return true
        end
        current = current.Parent
    end
    return false
end

local function getText(obj)
    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
        return obj.Text
    end
    return ""
end

local function findAnchors(objects)
    local yours, theirs

    for _,obj in ipairs(objects) do
        local text = string.lower(getText(obj))
        text = text:gsub("[%p]"," ")

        if string.find(text,"your offer",1,true) then
            yours = obj
        elseif string.find(text,"their offer",1,true) then
            theirs = obj
        end
    end

    return yours,theirs
end

local function distance(a,b)
    local ap = a.AbsolutePosition + a.AbsoluteSize/2
    local bp = b.AbsolutePosition + b.AbsoluteSize/2
    return (ap-bp).Magnitude
end

local function getSide(obj,yours,theirs)
    if not yours or not theirs then return nil end

    local dy = distance(obj,yours)
    local dt = distance(obj,theirs)

    if math.abs(dy-dt) < 1 then return nil end
    if dy < dt then return "YOUR" end
    return "THEIR"
end

-- =====================================
-- AUTO SCAN
-- =====================================

local lastScan = 0

local function scan()
    local tradeObjects = {}

    for _,obj in ipairs(playerGui:GetDescendants()) do
        if isTradeObject(obj) and not isInventory(obj) then
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                table.insert(tradeObjects,obj)
            end
        end
    end

    local yours,theirs = findAnchors(tradeObjects)

    if not yours or not theirs then
        statusLabel.Text = "Trade panels not detected"
        return
    end

    local yourTotal = 0
    local theirTotal = 0
    local yourItems = {}
    local theirItems = {}
    local unknown = {}
    local seen = {}

    for _,obj in ipairs(tradeObjects) do
        local raw = getText(obj)
        local name = clean(raw)

        if name ~= "" and Values[name] then
            if not seen[obj] then
                local side = getSide(obj,yours,theirs)

                if side then
                    seen[obj] = true
                    local value = Values[name]

                    if side == "YOUR" then
                        yourTotal = yourTotal + value
                        table.insert(yourItems,name)
                    else
                        theirTotal = theirTotal + value
                        table.insert(theirItems,name)
                    end
                end
            end
        elseif name ~= "" and ambiguous[name] then
            table.insert(unknown,name .. " (ambiguous)")
        end
    end

    local difference = yourTotal - theirTotal

    yourLabel.Text = "YOUR SIDE: " .. string.format("%.2f",yourTotal)
    theirLabel.Text = "THEIR SIDE: " .. string.format("%.2f",theirTotal)
    diffLabel.Text = "DIFFERENCE: " .. string.format("%.2f",difference)

    if difference > 0 then
        resultLabel.Text = "RESULT: YOU WIN"
    elseif difference < 0 then
        resultLabel.Text = "RESULT: YOU LOSE"
    else
        resultLabel.Text = "RESULT: FAIR"
    end

    unknownLabel.Text = "UNKNOWN: " .. #unknown
    statusLabel.Text = "Scanner active | " .. #yourItems .. " vs " .. #theirItems
end

task.spawn(function()
    while gui.Parent do
        pcall(scan)
        task.wait(0.7)
    end
end)

print("DUDOXA MM2 TRADE CHECKER loaded")
