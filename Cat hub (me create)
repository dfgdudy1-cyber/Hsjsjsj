-- CatHack HUB | Evade (Rebranded from Mr Lite)
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local Hacks = {
    WalkSpeed = 16,
    JumpPower = 50,
    AutoLevel = false,
    AFKFarm = false,
    AutoBhop = false,
    BhopPower = 50,
    InfSlide = false,
    SlideSpeed = 85,
    EDash = false,
    EDashSpeed = 150,
    Noclip = false
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CatHackHUB"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")

-- === 1. Header (Draggable) ===
local MainContainer = Instance.new("Frame")
MainContainer.Size = UDim2.new(0, 300, 0, 36)
MainContainer.Position = UDim2.new(0.5, -150, 0.1, 0)
MainContainer.BackgroundTransparency = 1
MainContainer.ClipsDescendants = false
MainContainer.Parent = ScreenGui

local HeaderBtn = Instance.new("TextButton")
HeaderBtn.Size = UDim2.new(1, 0, 1, 0)
HeaderBtn.BackgroundColor3 = Color3.fromRGB(20, 12, 35)
HeaderBtn.Text = ""
HeaderBtn.AutoButtonColor = false
HeaderBtn.Active = true
HeaderBtn.Parent = MainContainer
Instance.new("UICorner", HeaderBtn).CornerRadius = UDim.new(0, 10)

local dragging, dragInput, dragStart, startPos
HeaderBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainContainer.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
HeaderBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainContainer.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -40, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "CatHack HUB"
TitleLabel.TextColor3 = Color3.fromRGB(220, 180, 255)
TitleLabel.Font = Enum.Font.LuckiestGuy
TitleLabel.TextSize = 18
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = HeaderBtn

local ArrowLabel = Instance.new("TextLabel")
ArrowLabel.Size = UDim2.new(0, 30, 0, 30)
ArrowLabel.Position = UDim2.new(1, -35, 0.5, -15)
ArrowLabel.BackgroundTransparency = 1
ArrowLabel.Text = "▼"
ArrowLabel.TextColor3 = Color3.fromRGB(220, 180, 255)
ArrowLabel.Font = Enum.Font.LuckiestGuy
ArrowLabel.TextSize = 14
ArrowLabel.Parent = HeaderBtn

-- === 2. Dropdown ===
local DropdownFrame = Instance.new("ScrollingFrame")
DropdownFrame.Size = UDim2.new(1, 0, 0, 0)
DropdownFrame.Position = UDim2.new(0, 0, 0, 36)
DropdownFrame.BackgroundColor3 = Color3.fromRGB(28, 18, 45)
DropdownFrame.BackgroundTransparency = 0.1
DropdownFrame.ClipsDescendants = true
DropdownFrame.Visible = false
DropdownFrame.ScrollBarThickness = 4
DropdownFrame.ScrollingDirection = Enum.ScrollingDirection.Y
DropdownFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
DropdownFrame.BorderSizePixel = 0
DropdownFrame.Parent = MainContainer
Instance.new("UICorner", DropdownFrame).CornerRadius = UDim.new(0, 10)

local DropdownLayout = Instance.new("UIListLayout")
DropdownLayout.Padding = UDim.new(0, 4)
DropdownLayout.SortOrder = Enum.SortOrder.LayoutOrder
DropdownLayout.Parent = DropdownFrame

local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingTop = UDim.new(0, 8)
UIPadding.PaddingBottom = UDim.new(0, 8)
UIPadding.PaddingLeft = UDim.new(0, 8)
UIPadding.PaddingRight = UDim.new(0, 12)
UIPadding.Parent = DropdownFrame

local isOpen = false

local function UpdateMainDropdown()
    local contentHeight = DropdownLayout.AbsoluteContentSize.Y + 16
    DropdownFrame.CanvasSize = UDim2.new(0, 0, 0, contentHeight)
    if isOpen and DropdownFrame.Visible then
        local targetHeight = math.min(contentHeight, 260)
        DropdownFrame.Size = UDim2.new(1, 0, 0, targetHeight)
    end
end
DropdownLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateMainDropdown)

HeaderBtn.MouseButton1Click:Connect(function()
    isOpen = not isOpen
    ArrowLabel.Text = isOpen and "▲" or "▼"
    if isOpen then
        DropdownFrame.Visible = true
        local contentHeight = DropdownLayout.AbsoluteContentSize.Y + 16
        local targetHeight = math.min(contentHeight, 260)
        TweenService:Create(DropdownFrame, TweenInfo.new(0.25), {Size = UDim2.new(1, 0, 0, targetHeight)}):Play()
    else
        local tw = TweenService:Create(DropdownFrame, TweenInfo.new(0.25), {Size = UDim2.new(1, 0, 0, 0)})
        tw:Play()
        tw.Completed:Connect(function()
            if not isOpen then DropdownFrame.Visible = false end
        end)
    end
end)

-- Helpers
local function AddTextBox(parent, placeholder, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 28)
    Frame.BackgroundTransparency = 1
    Frame.Parent = parent

    local Box = Instance.new("TextBox")
    Box.Size = UDim2.new(1, 0, 1, 0)
    Box.BackgroundColor3 = Color3.fromRGB(45, 30, 70)
    Box.PlaceholderText = placeholder
    Box.Text = ""
    Box.TextColor3 = Color3.fromRGB(255, 255, 255)
    Box.PlaceholderColor3 = Color3.fromRGB(170, 150, 200)
    Box.Font = Enum.Font.LuckiestGuy
    Box.TextSize = 13
    Box.Parent = Frame
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 6)

    Box.FocusLost:Connect(function() callback(Box.Text) end)
    return Frame
end

local function AddCheckbox(parent, text, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 30)
    Frame.BackgroundTransparency = 1
    Frame.Parent = parent

    local Box = Instance.new("TextButton")
    Box.Size = UDim2.new(0, 22, 0, 22)
    Box.Position = UDim2.new(0, 0, 0.5, -11)
    Box.BackgroundColor3 = Color3.fromRGB(45, 30, 70)
    Box.Text = ""
    Box.Parent = Frame
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 6)

    local CheckMark = Instance.new("TextLabel")
    CheckMark.Size = UDim2.new(1, 0, 1, 0)
    CheckMark.BackgroundTransparency = 1
    CheckMark.Text = "✓"
    CheckMark.TextColor3 = Color3.fromRGB(180, 120, 255)
    CheckMark.Font = Enum.Font.LuckiestGuy
    CheckMark.TextSize = 18
    CheckMark.Visible = false
    CheckMark.Parent = Box

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -30, 1, 0)
    Label.Position = UDim2.new(0, 30, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 220, 255)
    Label.Font = Enum.Font.LuckiestGuy
    Label.TextSize = 14
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local state = false
    Box.MouseButton1Click:Connect(function()
        state = not state
        CheckMark.Visible = state
        Box.BackgroundColor3 = state and Color3.fromRGB(80, 50, 130) or Color3.fromRGB(45, 30, 70)
        callback(state)
    end)
    return Frame
end

local function CreateAccordion(title)
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(1, 0, 0, 30)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 25, 65)
    ToggleBtn.Text = ""
    ToggleBtn.Parent = DropdownFrame
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Size = UDim2.new(1, -30, 1, 0)
    TitleLbl.Position = UDim2.new(0, 8, 0, 0)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text = title
    TitleLbl.TextColor3 = Color3.fromRGB(220, 180, 255)
    TitleLbl.Font = Enum.Font.LuckiestGuy
    TitleLbl.TextSize = 14
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.Parent = ToggleBtn

    local ArrowLbl = Instance.new("TextLabel")
    ArrowLbl.Size = UDim2.new(0, 20, 0, 20)
    ArrowLbl.Position = UDim2.new(1, -25, 0.5, -10)
    ArrowLbl.BackgroundTransparency = 1
    ArrowLbl.Text = "▼"
    ArrowLbl.TextColor3 = Color3.fromRGB(220, 180, 255)
    ArrowLbl.Font = Enum.Font.LuckiestGuy
    ArrowLbl.TextSize = 12
    ArrowLbl.Parent = ToggleBtn

    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 0)
    Container.BackgroundTransparency = 1
    Container.ClipsDescendants = true
    Container.Visible = false
    Container.Parent = DropdownFrame

    local InnerLayout = Instance.new("UIListLayout")
    InnerLayout.Padding = UDim.new(0, 4)
    InnerLayout.Parent = Container

    local isExpanded = false
    ToggleBtn.MouseButton1Click:Connect(function()
        isExpanded = not isExpanded
        ArrowLbl.Text = isExpanded and "▲" or "▼"
        local targetH = isExpanded and InnerLayout.AbsoluteContentSize.Y or 0
        Container.Visible = true
        TweenService:Create(Container, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, targetH)}):Play()
        task.delay(0.2, function()
            if not isExpanded then Container.Visible = false end
        end)
    end)
    InnerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if isExpanded then
            Container.Size = UDim2.new(1, 0, 0, InnerLayout.AbsoluteContentSize.Y)
        end
    end)
    return Container
end

-- === UI ELEMENTS ===
AddTextBox(DropdownFrame, "WalkSpeed (e.g. 100)", function(val)
    local num = tonumber(val)
    if num then Hacks.WalkSpeed = num end
end)
AddTextBox(DropdownFrame, "JumpHigh (e.g. 100)", function(val)
    local num = tonumber(val)
    if num then Hacks.JumpPower = num end
end)

AddCheckbox(DropdownFrame, "Auto Level", function(val) Hacks.AutoLevel = val end)
AddCheckbox(DropdownFrame, "Avoid NextBot", function(val) Hacks.AFKFarm = val end)

local MovingSettings = CreateAccordion("Moving Settings")
AddTextBox(MovingSettings, "Bhop Power (e.g. 60)", function(val)
    local num = tonumber(val)
    if num then Hacks.BhopPower = num end
end)
AddCheckbox(MovingSettings, "Auto BHop", function(val) Hacks.AutoBhop = val end)
AddTextBox(MovingSettings, "Inf Slide Speed (e.g. 100)", function(val)
    local num = tonumber(val)
    if num then Hacks.SlideSpeed = num end
end)
AddCheckbox(MovingSettings, "Inf Slide", function(val) Hacks.InfSlide = val end)
AddTextBox(MovingSettings, "E-Dash Speed (e.g. 150)", function(val)
    local num = tonumber(val)
    if num then Hacks.EDashSpeed = num end
end)
AddCheckbox(MovingSettings, "E-Dash", function(val) Hacks.EDash = val end)
AddCheckbox(MovingSettings, "Noclip", function(val) Hacks.Noclip = val end)

local FooterFrame = Instance.new("Frame")
FooterFrame.Size = UDim2.new(1, 0, 0, 36)
FooterFrame.BackgroundTransparency = 1
FooterFrame.Parent = DropdownFrame
local FooterLayout = Instance.new("UIListLayout")
FooterLayout.Parent = FooterFrame

local Footer1 = Instance.new("TextLabel")
Footer1.Size = UDim2.new(1, 0, 0, 18)
Footer1.BackgroundTransparency = 1
Footer1.Text = "CatHack HUB"
Footer1.TextColor3 = Color3.fromRGB(220, 180, 255)
Footer1.Font = Enum.Font.LuckiestGuy
Footer1.TextSize = 12
Footer1.TextXAlignment = Enum.TextXAlignment.Center
Footer1.Parent = FooterFrame

local Footer2 = Instance.new("TextLabel")
Footer2.Size = UDim2.new(1, 0, 0, 18)
Footer2.BackgroundTransparency = 1
Footer2.Text = "By CatHack"
Footer2.TextColor3 = Color3.fromRGB(220, 180, 255)
Footer2.Font = Enum.Font.LuckiestGuy
Footer2.TextSize = 12
Footer2.TextXAlignment = Enum.TextXAlignment.Center
Footer2.Parent = FooterFrame

-- === LOGIC ===
RunService.Stepped:Connect(function()
    if Hacks.Noclip then
        local char = LocalPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end

        local moveDir = hum.MoveDirection

        if Hacks.WalkSpeed ~= 16 and moveDir.Magnitude > 0 and not Hacks.EDash and not Hacks.InfSlide then
            local vel = moveDir * Hacks.WalkSpeed
            hrp.AssemblyLinearVelocity = Vector3.new(vel.X, hrp.AssemblyLinearVelocity.Y, vel.Z)
        end

        if Hacks.JumpPower ~= 50 then
            hum.UseJumpPower = true
            hum.JumpPower = Hacks.JumpPower
        end

        if Hacks.AutoBhop and hum.FloorMaterial ~= Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, Hacks.BhopPower, hrp.AssemblyLinearVelocity.Z)
        end

        if Hacks.InfSlide then
            hum.AutoRotate = false
            local vel = hrp.CFrame.LookVector * Hacks.SlideSpeed
            hrp.AssemblyLinearVelocity = Vector3.new(vel.X, hrp.AssemblyLinearVelocity.Y, vel.Z)
        else
            if hum.AutoRotate == false then hum.AutoRotate = true end
        end

        if Hacks.EDash and moveDir.Magnitude > 0 then
            local vel = moveDir * Hacks.EDashSpeed
            hrp.AssemblyLinearVelocity = Vector3.new(vel.X, hrp.AssemblyLinearVelocity.Y, vel.Z)
        end
    end)
end)

task.spawn(function()
    while task.wait(0.2) do
        pcall(function()
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            if Hacks.AutoLevel then
                hrp.CFrame = CFrame.new(0, 1500, 0)
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end

            if Hacks.AFKFarm then
                local bots = {}
                local closestBot = nil
                local minBotDist = math.huge

                for _, obj in pairs(Workspace:GetDescendants()) do
                    if obj:IsA("Model") and obj ~= char then
                        local isRealPlayer = Players:GetPlayerFromCharacter(obj) ~= nil
                        if not isRealPlayer then
                            for _, p in ipairs(Players:GetPlayers()) do
                                if obj.Name == p.Name or obj.Name == p.DisplayName then
                                    isRealPlayer = true
                                    break
                                end
                            end
                        end

                        local nLower = string.lower(obj.Name)
                        local isProp = string.find(nLower, "door") or string.find(nLower, "glass") or string.find(nLower, "window") or string.find(nLower, "prop") or string.find(nLower, "part")

                        if not isRealPlayer and not isProp then
                            local eHum = obj:FindFirstChildOfClass("Humanoid")
                            if eHum and eHum.Health > 0 then
                                local botHrp = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso") or obj.PrimaryPart
                                if botHrp and botHrp.AssemblyLinearVelocity.Magnitude > 2 then
                                    local dist = (hrp.Position - botHrp.Position).Magnitude
                                    if dist > 3 then
                                        table.insert(bots, botHrp)
                                        if dist < minBotDist then
                                            minBotDist = dist
                                            closestBot = botHrp
                                        end
                                    end
                                end
                            end
                        end
                    end
                end

                if closestBot and minBotDist < 35 then
                    local baseDir = (hrp.Position - closestBot.Position)
                    if baseDir.Magnitude == 0 then baseDir = Vector3.new(1, 0, 1) end
                    baseDir = Vector3.new(baseDir.X, 0, baseDir.Z).Unit

                    local testAngles = {0, 45, -45, 90, -90, 135, -135, 180}
                    local bestTargetPos = nil
                    local rayParams = RaycastParams.new()
                    rayParams.FilterType = Enum.RaycastFilterType.Exclude
                    rayParams.IgnoreWater = true
                    local ignoreList = {char}
                    for _, p in pairs(Players:GetPlayers()) do
                        if p.Character then table.insert(ignoreList, p.Character) end
                    end
                    for _, b in ipairs(bots) do table.insert(ignoreList, b.Parent) end
                    rayParams.FilterDescendantsInstances = ignoreList

                    for _, angle in ipairs(testAngles) do
                        local rad = math.rad(angle)
                        local cos, sin = math.cos(rad), math.sin(rad)
                        local testDir = Vector3.new(baseDir.X * cos - baseDir.Z * sin, 0, baseDir.X * sin + baseDir.Z * cos).Unit
                        local targetDist = 160
                        local testTarget = hrp.Position + (testDir * targetDist)
                        local hRay = Workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), testDir * targetDist, rayParams)
                        if hRay then
                            if (hRay.Position - hrp.Position).Magnitude < 15 then continue end
                            testTarget = hRay.Position - (testDir * 8)
                        end
                        local vRay = Workspace:Raycast(testTarget + Vector3.new(0, 15, 0), Vector3.new(0, -40, 0), rayParams)
                        if vRay then
                            local finalPos = vRay.Position + Vector3.new(0, 3, 0)
                            local safeFromOthers = true
                            for _, bot in ipairs(bots) do
                                if (finalPos - bot.Position).Magnitude < 120 then
                                    safeFromOthers = false
                                    break
                                end
                            end
                            if safeFromOthers then
                                bestTargetPos = finalPos
                                break
                            end
                        end
                    end

                    if bestTargetPos then
                        hrp.CFrame = CFrame.new(bestTargetPos)
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        task.wait(2.5)
                    end
                end
            end
        end)
    end
end)
