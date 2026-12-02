
-- TORNADO HUB | MM2 ROLE SCANNER
-- Diagnostic version

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function scan()
    local results = {}

    local function inspect(root, path)
        for _, obj in ipairs(root:GetDescendants()) do
            local name = obj.Name:lower()

            if name:find("role")
            or name:find("murder")
            or name:find("sheriff")
            or name:find("innocent")
            or name:find("gun")
            or name:find("knife") then

                table.insert(results,
                    path .. "." .. obj:GetFullName()
                    .. " [" .. obj.ClassName .. "]"
                )
            end
        end
    end

    inspect(ReplicatedStorage, "ReplicatedStorage")

    for _, player in ipairs(Players:GetPlayers()) do
        inspect(player, "Player")
    end

    return results
end

local results = scan()

print("===== TORNADO ROLE SCANNER =====")

for _, result in ipairs(results) do
    print(result)
end

print("===== SCAN FINISHED =====")
