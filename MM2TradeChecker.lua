-- MM2 TRADE CHECKER
-- Value Calculator Core

local Checker = {}

Checker.Items = {}

function Checker:AddItem(side, name, value, amount)
    if not self.Items[side] then
        self.Items[side] = {}
    end

    table.insert(self.Items[side], {
        Name = name,
        Value = value,
        Amount = amount or 1
    })
end

function Checker:GetTotal(side)
    local total = 0

    for _, item in ipairs(self.Items[side] or {}) do
        total = total + item.Value * item.Amount
    end

    return total
end

function Checker:Compare()
    local your = self:GetTotal("Your")
    local their = self:GetTotal("Their")

    if your < their then
        return "WIN", their - your
    elseif your > their then
        return "LOSE", your - their
    else
        return "FAIR", 0
    end
end

return Checker
