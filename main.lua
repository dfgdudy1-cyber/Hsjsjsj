-- TORNADO HUB | MM2
-- STORM & FOG EDITION v2.1 (AIM)
-- Delta Mobile
-- Client-side utility UI. Some functions depend on executor support.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Remove previous copy
local previous = PlayerGui:FindFirstChild("TornadoHub")
if previous then previous:Destroy() end

local CONFIG_FILE = "TornadoHub_Config.json"
local Defaults = {
    Fog = true,
    Storm = true,
    LockMenu = false,
    ShowFPS = true,
    ShowPing = true,
    NoFling = false,
    AntiAFK = false,
    Transparency = 0.05,
    Scale = 1,
    ESP = true,
    Fill = true,
    Outline = true,
    AutoSave = false,
    AutoShot = false
}
local Config = {}
for k, v in pairs(Defaults) do Config[k] = v end

local Connections = {}
local Highlights = {}
local PlayerData = {}
local ToggleButtons = {}
local Unloaded = false
local CurrentTab = "MAIN"
local Collapsed = false
local dragging = false
local dragStart, startPos
local fps = 0
local frameCount, fpsClock = 0, 0

local Colors = {
    Murderer = Color3.fromRGB(255, 55, 55),
    Sheriff = Color3.fromRGB(55, 145, 255),
    Innocent = Color3.fromRGB(55, 245, 125),
    Unknown = Color3.fromRGB(55, 245, 125)
}

local function track(connection)
    table.insert(Connections, connection)
    return connection
end

local function notify(message)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "TORNADO HUB",
            Text = tostring(message),
            Duration = 3
        })
    end)
end

local function saveConfig()
    if type(writefile) ~= "function" then
        notify("Save Config недоступен в этом executor")
        return
    end
    local ok, err = pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
    end)
    notify(ok and "Настройки сохранены" or ("Ошибка сохранения: " .. tostring(err)))
end

local function loadConfig(silent)
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        if not silent then notify("Load Config недоступен в этом executor") end
        return
    end
    local ok, data = pcall(function()
        if not isfile(CONFIG_FILE) then error("Файл настроек не найден") end
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if ok and type(data) == "table" then
        for k, default in pairs(Defaults) do
            if data[k] ~= nil and type(data[k]) == type(default) then
                Config[k] = data[k]
            end
        end
        if not silent then notify("Настройки загружены") end
    elseif not silent then
        notify("Не удалось загрузить настройки")
    end
end

-- Load saved settings, if executor supports files
loadConfig(true)

local Gui = Instance.new("ScreenGui")
Gui.Name = "TornadoHub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(310, 390)
Main.Position = UDim2.new(0.5, -155, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(13, 17, 23)
Main.BackgroundTransparency = Config.Transparency
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Active = true
Main.Parent = Gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 13)
mainCorner.Parent = Main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(105, 125, 145)
mainStroke.Thickness = 1.4
mainStroke.Parent = Main

local Scale = Instance.new("UIScale")
Scale.Scale = Config.Scale
Scale.Parent = Main

local Background = Instance.new("Frame")
Background.Size = UDim2.fromScale(1, 1)
Background.BackgroundColor3 = Color3.fromRGB(20, 26, 34)
Background.BackgroundTransparency = 0.08
Background.BorderSizePixel = 0
Background.ZIndex = 1
Background.Parent = Main

local bgCorner = Instance.new("UICorner")
bgCorner.CornerRadius = UDim.new(0, 13)
bgCorner.Parent = Background

local bgGradient = Instance.new("UIGradient")
bgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 45, 57)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 16, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 36, 46))
})
bgGradient.Rotation = 35
bgGradient.Parent = Background

local FogLayers = {}
local function createFog(y, duration)
    local fog = Instance.new("Frame")
    fog.Size = UDim2.new(1.5, 0, 0, 48)
    fog.Position = UDim2.new(-0.5, 0, 0, y)
    fog.BackgroundColor3 = Color3.fromRGB(190, 210, 225)
    fog.BackgroundTransparency = 0.78
    fog.BorderSizePixel = 0
    fog.ZIndex = 2
    fog.Parent = Background

    local gradient = Instance.new("UIGradient")
    gradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.35),
        NumberSequenceKeypoint.new(1, 1)
    })
    gradient.Parent = fog

    local tween = TweenService:Create(
        fog,
        TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Position = UDim2.new(0, 0, 0, y + 18)}
    )
    table.insert(FogLayers, {Tween = tween})
    if Config.Fog then tween:Play() end
end

createFog(75, 5)
createFog(175, 7)
createFog(285, 6)

local Header = Instance.new("TextButton")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(27, 35, 45)
Header.BackgroundTransparency = 0.08
Header.Text = "  TORNADO HUB"
Header.TextColor3 = Color3.fromRGB(240, 245, 250)
Header.TextSize = 16
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Font = Enum.Font.GothamBold
Header.ZIndex = 5
Header.Parent = Main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = Header

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(0, 190, 0, 14)
Subtitle.Position = UDim2.new(0, 13, 0, 26)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "STORM & FOG  /  MM2"
Subtitle.TextColor3 = Color3.fromRGB(145, 165, 185)
Subtitle.TextSize = 9
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Font = Enum.Font.Gotham
Subtitle.ZIndex = 6
Subtitle.Parent = Main

local Tornado = Instance.new("TextLabel")
Tornado.Size = UDim2.fromOffset(40, 40)
Tornado.Position = UDim2.new(1, -47, 0, 2)
Tornado.BackgroundTransparency = 1
Tornado.Text = "🌪"
Tornado.TextSize = 25
Tornado.ZIndex = 6
Tornado.Parent = Main

local StormTween = TweenService:Create(
    Tornado,
    TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
    {Rotation = 360}
)
if Config.Storm then StormTween:Play() end

local CollapseButton = Instance.new("TextButton")
CollapseButton.Size = UDim2.fromOffset(28, 26)
CollapseButton.Position = UDim2.new(1, -82, 0, 9)
CollapseButton.BackgroundColor3 = Color3.fromRGB(55, 67, 82)
CollapseButton.Text = "—"
CollapseButton.TextColor3 = Color3.new(1, 1, 1)
CollapseButton.TextSize = 16
CollapseButton.Font = Enum.Font.GothamBold
CollapseButton.ZIndex = 7
CollapseButton.Parent = Main
Instance.new("UICorner", CollapseButton).CornerRadius = UDim.new(0, 6)

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 34)
TabBar.Position = UDim2.new(0, 10, 0, 53)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 5
TabBar.Parent = Main

local function makeButton(parent, text, size, position, z)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = Color3.fromRGB(42, 53, 66)
    b.TextColor3 = Color3.fromRGB(235, 241, 247)
    b.Text = text
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.ZIndex = z or 6
    b.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 7)
    c.Parent = b
    return b
end

-- Three tabs: MAIN | SETTINGS | AIM
local MainTab = makeButton(TabBar, "MAIN", UDim2.new(1 / 3, -4, 1, 0), UDim2.new(0, 0, 0, 0))
local SettingsTab = makeButton(TabBar, "SETTINGS", UDim2.new(1 / 3, -4, 1, 0), UDim2.new(1 / 3, 2, 0, 0))
local AimTab = makeButton(TabBar, "AIM", UDim2.new(1 / 3, -4, 1, 0), UDim2.new(2 / 3, 4, 0, 0))

local Pages = {}
local function makePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, -20, 1, -101)
    page.Position = UDim2.new(0, 10, 0, 94)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(110, 135, 155)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 5
    page.Parent = Main
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    Pages[name] = page
    return page
end

local MainPage = makePage("MainPage")
local SettingsPage = makePage("SettingsPage")
local AimPage = makePage("AimPage")

local PageByTab = {
    MAIN = MainPage,
    SETTINGS = SettingsPage,
    AIM = AimPage
}
local TabButtons = {
    MAIN = MainTab,
    SETTINGS = SettingsTab,
    AIM = AimTab
}

local function section(parent, text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -4, 0, 24)
    label.BackgroundTransparency = 1
    label.Text = "  " .. text
    label.TextColor3 = Color3.fromRGB(145, 175, 200)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamBold
    label.ZIndex = 6
    label.Parent = parent
    return label
end

local function actionRow(parent, title, description, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -3, 0, description and 55 or 42)
    row.BackgroundColor3 = Color3.fromRGB(29, 37, 47)
    row.BackgroundTransparency = 0.08
    row.BorderSizePixel = 0
    row.ZIndex = 6
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(1, -105, 0, description and 25 or 42)
    name.Position = UDim2.new(0, 10, 0, 0)
    name.BackgroundTransparency = 1
    name.Text = title
    name.TextColor3 = Color3.fromRGB(235, 241, 247)
    name.TextSize = 12
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Font = Enum.Font.GothamSemibold
    name.ZIndex = 7
    name.Parent = row

    if description then
        name.Position = UDim2.new(0, 10, 0, 4)
        name.Size = UDim2.new(1, -105, 0, 20)
        local desc = Instance.new("TextLabel")
        desc.Size = UDim2.new(1, -105, 0, 20)
        desc.Position = UDim2.new(0, 10, 0, 27)
        desc.BackgroundTransparency = 1
        desc.Text = description
        desc.TextColor3 = Color3.fromRGB(145, 160, 175)
        desc.TextSize = 9
        desc.TextXAlignment = Enum.TextXAlignment.Left
        desc.Font = Enum.Font.Gotham
        desc.ZIndex = 7
        desc.Parent = row
    end

    local button = makeButton(row, "ON", UDim2.fromOffset(76, 29), UDim2.new(1, -86, 0.5, -14), 8)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function refreshToggle(button, enabled)
    button.Text = enabled and "ON" or "OFF"
    button.BackgroundColor3 = enabled and Color3.fromRGB(38, 105, 75) or Color3.fromRGB(75, 55, 58)
end

local function refreshAllToggles()
    for key, button in pairs(ToggleButtons) do
        if button and button.Parent then
            refreshToggle(button, Config[key])
        end
    end
end

local function addToggle(parent, title, description, key, callback)
    local button
    button = actionRow(parent, title, description, function()
        Config[key] = not Config[key]
        refreshToggle(button, Config[key])
        if callback then callback(Config[key]) end
        if Config.AutoSave then saveConfig() end
    end)
    ToggleButtons[key] = button
    refreshToggle(button, Config[key])
    return button
end

-- Shows only the current tab's page (and hides everything when collapsed)
local function showTab(tab)
    CurrentTab = tab
    for name, page in pairs(PageByTab) do
        page.Visible = (not Collapsed) and name == tab
    end
    for name, button in pairs(TabButtons) do
        button.BackgroundColor3 = name == tab and Color3.fromRGB(65, 91, 112) or Color3.fromRGB(42, 53, 66)
    end
end

MainTab.MouseButton1Click:Connect(function() showTab("MAIN") end)
SettingsTab.MouseButton1Click:Connect(function() showTab("SETTINGS") end)
AimTab.MouseButton1Click:Connect(function() showTab("AIM") end)

-- ROLE ESP
section(MainPage, "PLAYER ESP")
addToggle(MainPage, "Role ESP", "Подсветка ролей игроков", "ESP", function()
    -- ESP refresh loop reads this setting
end)
addToggle(MainPage, "Fill", "Заливка подсветки", "Fill", function()
    for player, highlight in pairs(Highlights) do
        if highlight and highlight.Parent then
            highlight.FillTransparency = Config.Fill and 0.55 or 1
        end
    end
end)
addToggle(MainPage, "Outline", "Контур подсветки", "Outline", function()
    for player, highlight in pairs(Highlights) do
        if highlight and highlight.Parent then
            highlight.OutlineTransparency = Config.Outline and 0 or 1
        end
    end
end)

local function getRole(player)
    local data = PlayerData[player.Name]
    if type(data) == "table" then
        local role = data.Role or data.role
        if type(role) == "string" then
            role = string.lower(role)
            if role:find("murder") then return "Murderer" end
            if role:find("sheriff") or role:find("hero") then return "Sheriff" end
            if role:find("innocent") then return "Innocent" end
        end
    end

    local character = player.Character
    if character then
        for _, item in ipairs(character:GetChildren()) do
            if item:IsA("Tool") then
                local n = string.lower(item.Name)
                if n:find("knife") then return "Murderer" end
                if n:find("gun") or n:find("revolver") then return "Sheriff" end
            end
        end
    end
    return "Unknown"
end

local function updatePlayer(player)
    if player == LocalPlayer or not Config.ESP then
        if Highlights[player] then Highlights[player]:Destroy(); Highlights[player] = nil end
        return
    end
    local character = player.Character
    if not character then return end

    local highlight = Highlights[player]
    if not highlight or highlight.Parent ~= character then
        if highlight then highlight:Destroy() end
        highlight = Instance.new("Highlight")
        highlight.Name = "TornadoRoleESP"
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = character
        Highlights[player] = highlight
    end

    local role = getRole(player)
    local color = Colors[role] or Colors.Unknown
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = Config.Fill and 0.55 or 1
    highlight.OutlineTransparency = Config.Outline and 0 or 1
    highlight.Enabled = Config.ESP
end

local function refreshAll()
    for _, player in ipairs(Players:GetPlayers()) do
        updatePlayer(player)
    end
end

local roleRemote
pcall(function()
    roleRemote = ReplicatedStorage:WaitForChild("Remotes", 5)
        :WaitForChild("Gameplay", 5)
        :WaitForChild("PlayerDataChanged", 5)
end)
if roleRemote and roleRemote:IsA("RemoteEvent") then
    track(roleRemote.OnClientEvent:Connect(function(data)
        if type(data) == "table" then
            if data.PlayerData and type(data.PlayerData) == "table" then
                PlayerData = data.PlayerData
            elseif data.PlayerDataChanged and type(data.PlayerDataChanged) == "table" then
                PlayerData = data.PlayerDataChanged
            else
                PlayerData = data
            end
            refreshAll()
        end
    end))
end

track(Players.PlayerAdded:Connect(function(player)
    track(player.CharacterAdded:Connect(function()
        task.wait(0.5)
        updatePlayer(player)
    end))
end))
for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        track(player.CharacterAdded:Connect(function()
            task.wait(0.5)
            updatePlayer(player)
        end))
    end
end
track(Players.PlayerRemoving:Connect(function(player)
    if Highlights[player] then Highlights[player]:Destroy(); Highlights[player] = nil end
end))

-- ============================================================
-- AIM: AUTO SHOT MURDERER
-- Based on the Vertex MM2 module (ShootMurderer / isPlayerVisible /
-- Equip / Fetch). The auto-shot loop itself is written here.
-- Remote used: <Character>.Gun.Shoot:FireServer(CFrame1, CFrame2)
-- ============================================================
section(AimPage, "AUTO SHOT")
addToggle(AimPage, "Auto Shot Murderer", "Авто-выстрел по Murderer (только Sheriff)", "AutoShot", function(on)
    notify(on and "Auto Shot включён" or "Auto Shot выключен")
end)

section(AimPage, "STATUS")

local function statusRow(parent, title)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -3, 0, 36)
    row.BackgroundColor3 = Color3.fromRGB(29, 37, 47)
    row.BackgroundTransparency = 0.08
    row.BorderSizePixel = 0
    row.ZIndex = 6
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(0.42, 0, 1, 0)
    name.Position = UDim2.new(0, 10, 0, 0)
    name.BackgroundTransparency = 1
    name.Text = title
    name.TextColor3 = Color3.fromRGB(235, 241, 247)
    name.TextSize = 12
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Font = Enum.Font.GothamSemibold
    name.ZIndex = 7
    name.Parent = row

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(0.58, -18, 1, 0)
    value.Position = UDim2.new(0.42, 4, 0, 0)
    value.BackgroundTransparency = 1
    value.Text = "--"
    value.TextColor3 = Color3.fromRGB(145, 160, 175)
    value.TextSize = 11
    value.TextXAlignment = Enum.TextXAlignment.Right
    value.TextTruncate = Enum.TextTruncate.AtEnd
    value.Font = Enum.Font.GothamBold
    value.ZIndex = 7
    value.Parent = row
    return value
end

local RoleStatus = statusRow(AimPage, "Role")
local GunStatus = statusRow(AimPage, "Revolver")
local MurdererStatus = statusRow(AimPage, "Murderer")

local StatusGood = Color3.fromRGB(95, 220, 145)
local StatusBad = Color3.fromRGB(235, 95, 95)
local StatusNeutral = Color3.fromRGB(145, 160, 175)
local StatusWarn = Color3.fromRGB(240, 200, 90)

local function setStatus(label, text, color)
    if label.Text ~= text then label.Text = text end
    if label.TextColor3 ~= color then label.TextColor3 = color end
end

local function hasTool(player, toolName)
    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack and backpack:FindFirstChild(toolName) then return true end
    local character = player.Character
    return character ~= nil and character:FindFirstChild(toolName) ~= nil
end

-- Same idea as Vertex IsAlive: Killed/Dead flags from PlayerData,
-- HumanoidCloned is treated as still alive.
local function isAlive(player)
    local character = player.Character
    if not character then return false end
    local data = PlayerData[player.Name]
    if type(data) == "table" and (data.Killed or data.Dead) then
        return character:FindFirstChild("HumanoidCloned") ~= nil
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    return humanoid ~= nil and humanoid.Health > 0
end

local function getLocalRole()
    local role = getRole(LocalPlayer)
    if (role == "Unknown" or role == "Innocent") and hasTool(LocalPlayer, "Gun") then
        return "Sheriff"
    end
    if role == "Unknown" and hasTool(LocalPlayer, "Knife") then
        return "Murderer"
    end
    return role
end

local function findMurderer(originPosition)
    local best, bestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and getRole(player) == "Murderer" and isAlive(player) then
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if root and humanoid then
                local distance = (root.Position - originPosition).Magnitude
                if not bestDistance or distance < bestDistance then
                    best, bestDistance = player, distance
                end
            end
        end
    end
    return best
end

local aimRayParams = RaycastParams.new()
aimRayParams.FilterType = Enum.RaycastFilterType.Exclude

-- Line of sight from my root to target root. Any non-target part in the way blocks it.
local function isPlayerVisible(rootPart, targetPlayer)
    local targetCharacter = targetPlayer.Character
    local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
    if not targetRoot or not LocalPlayer.Character then return false end

    aimRayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    local direction = targetRoot.Position - rootPart.Position
    local hit = workspace:Raycast(rootPart.Position, direction, aimRayParams)
    return hit == nil or hit.Instance:IsDescendantOf(targetCharacter)
end

local lastAimTick = 0
local lastShot = 0
local lastEquip = 0

local function shootMurderer(character, rootPart, gunTool, murderer)
    local murdererCharacter = murderer.Character
    local murdererRoot = murdererCharacter and murdererCharacter:FindFirstChild("HumanoidRootPart")
    local murdererHumanoid = murdererCharacter and murdererCharacter:FindFirstChildOfClass("Humanoid")
    if not murdererRoot or not murdererHumanoid then return end

    local handle = gunTool:FindFirstChild("Handle")
    local reload = handle and handle:FindFirstChild("Reload")
    if not reload or not reload:IsA("Sound") or reload.Playing then return end

    local shootEvent = gunTool:FindFirstChild("Shoot")
    if not shootEvent or not shootEvent:IsA("RemoteEvent") then return end

    -- Target position prediction (same formula as Vertex ShootMurderer)
    local velocity = murdererRoot.AssemblyLinearVelocity
    local moveDirection = murdererHumanoid.MoveDirection
    local predictedPosition = murdererRoot.Position
        + (velocity * Vector3.new(0, 0.5, 0)) * (2.8 / 15)
        + moveDirection * 2.8

    local originCFrame
    local gunShoulder = rootPart:FindFirstChild("GunShoulderAttachment")
    if gunShoulder and gunShoulder:IsA("Attachment") then
        originCFrame = gunShoulder.WorldCFrame
    else
        originCFrame = rootPart.CFrame
    end

    pcall(function()
        shootEvent:FireServer(originCFrame, CFrame.new(predictedPosition))
    end)
end

local function aimStep()
    local now = os.clock()
    local tabVisible = (not Collapsed) and CurrentTab == "AIM"
    if not Config.AutoShot and not tabVisible then return end

    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    local alive = humanoid ~= nil and rootPart ~= nil and humanoid.Health > 0 and isAlive(LocalPlayer)

    local role = getLocalRole()
    local isSheriff = role == "Sheriff"

    local gunTool = character and character:FindFirstChild("Gun")
    if gunTool and not gunTool:IsA("Tool") then gunTool = nil end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local backpackGun = backpack and backpack:FindFirstChild("Gun")
    if backpackGun and not backpackGun:IsA("Tool") then backpackGun = nil end

    local murderer, visible
    if alive and isSheriff then
        murderer = findMurderer(rootPart.Position)
        visible = murderer ~= nil and isPlayerVisible(rootPart, murderer)
    end

    -- Status labels
    if tabVisible then
        setStatus(RoleStatus, alive and role or (role .. " (dead)"),
            (alive and isSheriff) and StatusGood or StatusNeutral)

        if gunTool then
            setStatus(GunStatus, "Equipped", StatusGood)
        elseif backpackGun then
            setStatus(GunStatus, "In backpack", StatusWarn)
        else
            setStatus(GunStatus, "None", StatusBad)
        end

        if not isSheriff then
            setStatus(MurdererStatus, "Sheriff only", StatusNeutral)
        elseif not murderer then
            setStatus(MurdererStatus, "Not found", StatusBad)
        elseif visible then
            setStatus(MurdererStatus, murderer.Name .. " • visible", StatusGood)
        else
            setStatus(MurdererStatus, murderer.Name .. " • hidden", StatusWarn)
        end
    end

    -- Shooting conditions: toggle, alive, Sheriff, Murderer found and visible
    if not Config.AutoShot then return end
    if not alive or not isSheriff or not murderer or not visible then return end

    if not gunTool then
        -- Equip the revolver only when there is a target to shoot at
        if backpackGun and humanoid and now - lastEquip > 0.5 then
            lastEquip = now
            pcall(function() humanoid:EquipTool(backpackGun) end)
        end
        return
    end

    if now - lastShot < 0.35 then return end
    lastShot = now
    shootMurderer(character, rootPart, gunTool, murderer)
end

track(RunService.Heartbeat:Connect(function()
    if Unloaded then return end
    local now = os.clock()
    if now - lastAimTick < 0.1 then return end
    lastAimTick = now
    local ok, err = pcall(aimStep)
    if not ok then
        warn("[TORNADO HUB] AutoShot error: " .. tostring(err))
    end
end))

-- SETTINGS
section(SettingsPage, "MENU")
addToggle(SettingsPage, "Fog Animation", "Движение тумана на фоне", "Fog", function(on)
    for _, item in ipairs(FogLayers) do
        if on then item.Tween:Play() else item.Tween:Cancel() end
    end
end)
addToggle(SettingsPage, "Storm Animation", "Вращение значка торнадо", "Storm", function(on)
    if on then StormTween:Play() else StormTween:Cancel(); Tornado.Rotation = 0 end
end)

addToggle(SettingsPage, "Lock Menu", "Отключить перемещение меню", "LockMenu")
addToggle(SettingsPage, "Show FPS", "Показывать FPS внизу меню", "ShowFPS")
addToggle(SettingsPage, "Show Ping", "Показывать сетевой пинг", "ShowPing")
addToggle(SettingsPage, "Auto Save", "Сохранять настройки при изменении", "AutoSave")

local function addAction(parent, title, label, callback)
    local button = actionRow(parent, title, nil, function() callback() end)
    button.Text = label
    return button
end

addAction(SettingsPage, "Menu Transparency", "CHANGE", function()
    local values = {0, 0.05, 0.15, 0.25, 0.35}
    local nextIndex = 1
    for i, v in ipairs(values) do
        if math.abs(v - Config.Transparency) < 0.001 then
            nextIndex = (i % #values) + 1
        end
    end
    Config.Transparency = values[nextIndex]
    Main.BackgroundTransparency = Config.Transparency
    notify("Прозрачность: " .. tostring(Config.Transparency))
    if Config.AutoSave then saveConfig() end
end)

addAction(SettingsPage, "UI Scale", "CHANGE", function()
    local values = {0.85, 0.95, 1, 1.1, 1.2}
    local nextIndex = 1
    for i, v in ipairs(values) do
        if math.abs(v - Config.Scale) < 0.001 then
            nextIndex = (i % #values) + 1
        end
    end
    Config.Scale = values[nextIndex]
    Scale.Scale = Config.Scale
    notify("Размер меню: " .. tostring(Config.Scale))
    if Config.AutoSave then saveConfig() end
end)

addAction(SettingsPage, "Recenter Menu", "RESET", function()
    Main.Position = UDim2.new(0.5, -155, 0.5, -195)
    notify("Меню перемещено в центр")
end)

section(SettingsPage, "PLAYER")
addToggle(SettingsPage, "No Fling", "Локальная защита от резких толчков", "NoFling")
addToggle(SettingsPage, "Anti AFK", "Попытка предотвратить AFK-кик", "AntiAFK", function(on)
    if on then
        notify("Anti AFK включён (если поддерживается executor)")
    end
end)

addAction(SettingsPage, "Save Config", "SAVE", saveConfig)
addAction(SettingsPage, "Load Config", "LOAD", function()
    loadConfig(false)
    Main.BackgroundTransparency = Config.Transparency
    Scale.Scale = Config.Scale

    refreshAllToggles()

    for _, item in ipairs(FogLayers) do
        if Config.Fog then item.Tween:Play() else item.Tween:Cancel() end
    end
    if Config.Storm then StormTween:Play() else StormTween:Cancel() end
    refreshAll()
end)

addAction(SettingsPage, "Reset Config", "RESET", function()
    for k, v in pairs(Defaults) do
        Config[k] = v
    end
    Main.BackgroundTransparency = Config.Transparency
    Scale.Scale = Config.Scale

    refreshAllToggles()

    for _, item in ipairs(FogLayers) do
        if Config.Fog then item.Tween:Play() else item.Tween:Cancel() end
    end
    if Config.Storm then StormTween:Play() else StormTween:Cancel() end
    refreshAll()
    notify("Настройки сброшены")
    if Config.AutoSave then saveConfig() end
end)

addAction(SettingsPage, "Unload Script", "UNLOAD", function()
    Unloaded = true
    Config.AutoShot = false
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    for _, highlight in pairs(Highlights) do
        pcall(function() highlight:Destroy() end)
    end
    for _, item in ipairs(FogLayers) do
        pcall(function() item.Tween:Cancel() end)
    end
    pcall(function() StormTween:Cancel() end)
    Gui:Destroy()
end)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -20, 0, 18)
Status.Position = UDim2.new(0, 10, 1, -21)
Status.BackgroundTransparency = 1
Status.Text = "TORNADO HUB  •  FPS: --  •  PING: --"
Status.TextColor3 = Color3.fromRGB(145, 165, 185)
Status.TextSize = 9
Status.Font = Enum.Font.Gotham
Status.TextXAlignment = Enum.TextXAlignment.Center
Status.ZIndex = 6
Status.Parent = Main

-- Drag menu (mobile + mouse)
track(Header.InputBegan:Connect(function(input)
    if Config.LockMenu then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end))

track(UserInputService.InputChanged:Connect(function(input)
    if dragging and not Config.LockMenu and
        (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end))

track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

CollapseButton.MouseButton1Click:Connect(function()
    Collapsed = not Collapsed
    CollapseButton.Text = Collapsed and "+" or "—"
    TabBar.Visible = not Collapsed
    Status.Visible = not Collapsed
    showTab(CurrentTab)

    Main:TweenSize(
        Collapsed and UDim2.fromOffset(310, 45)
        or UDim2.fromOffset(310, 390),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.18,
        true
    )
end)

-- FPS, ping, anti-fling and periodic ESP refresh
track(RunService.RenderStepped:Connect(function(dt)
    if Unloaded then return end
    frameCount = frameCount + 1
    fpsClock = fpsClock + dt

    if fpsClock >= 1 then
        fps = math.floor(frameCount / fpsClock + 0.5)
        frameCount, fpsClock = 0, 0

        local pingText = "--"
        if Config.ShowPing then
            pcall(function()
                pingText = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
            end)
        end

        local fpsText = Config.ShowFPS and tostring(fps) or "--"
        Status.Text = "TORNADO HUB  •  FPS: " .. fpsText
            .. "  •  PING: " .. (Config.ShowPing and pingText or "--")
    end
end))

local lastRefresh = 0
track(RunService.Heartbeat:Connect(function()
    if Unloaded then return end

    if os.clock() - lastRefresh > 1.2 then
        lastRefresh = os.clock()
        refreshAll()
    end

    if Config.NoFling then
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            pcall(function()
                local velocity = root.AssemblyLinearVelocity
                if velocity.Magnitude > 95 then
                    root.AssemblyLinearVelocity = velocity.Unit * 80
                end

                local angular = root.AssemblyAngularVelocity
                if angular.Magnitude > 45 then
                    root.AssemblyAngularVelocity = angular.Unit * 35
                end
            end)
        end
    end
end))

-- Anti-AFK, only if executor exposes VirtualUser
local VirtualUser
pcall(function()
    VirtualUser = game:GetService("VirtualUser")
end)

if LocalPlayer.Idled then
    track(LocalPlayer.Idled:Connect(function()
        if Config.AntiAFK and VirtualUser then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
        end
    end))
end

showTab("MAIN")
refreshAll()
notify("TORNADO HUB загружен")
