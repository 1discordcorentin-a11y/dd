-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/equilibrage/shared/main.lua
Aeris.Equilibrage = Aeris.Equilibrage or {}
Aeris.Equilibrage.Overrides = Aeris.Equilibrage.Overrides or {}
Aeris.Equilibrage.AttackAttributes = Aeris.Equilibrage.AttackAttributes or {}

local META_KEYS = {
    ID = true,
    Name = true,
    Type = true,
    Icon = true,
    OnLaunch = true,
}

Aeris.Equilibrage.MetaKeys = META_KEYS

local function SortAttributeKeys(a, b)
    if a == "Cooldown" then return true end
    if b == "Cooldown" then return false end
    if a == "Damage" then return true end
    if b == "Damage" then return false end
    return a < b
end

function Aeris.Equilibrage:IsEditableKey(sKey)
    return isstring(sKey) and not META_KEYS[sKey]
end

function Aeris.Equilibrage:CollectAttackKeys(tAttack)
    local tKeys = {}

    for sKey, xValue in pairs(tAttack) do
        if self:IsEditableKey(sKey) and isnumber(xValue) then
            tKeys[#tKeys + 1] = sKey
        end
    end

    table.sort(tKeys, SortAttributeKeys)
    return tKeys
end

function Aeris.Equilibrage:BuildAttributeSchema()
    self.AttackAttributes = {}

    for sID, tAttack in pairs(Aeris.Fight and Aeris.Fight.Attacks or {}) do
        self.AttackAttributes[sID] = self:CollectAttackKeys(tAttack)
    end

    return self.AttackAttributes
end

function Aeris.Equilibrage:GetAttackAttributeKeys(sAttackID)
    return self.AttackAttributes[sAttackID] or {}
end

function Aeris.Equilibrage:IsAttackAttributeKey(sAttackID, sKey)
    local tKeys = self.AttackAttributes[sAttackID]
    if not tKeys then return false end

    for _, sAttr in ipairs(tKeys) do
        if sAttr == sKey then return true end
    end

    return false
end

function Aeris.Equilibrage:NormalizeAttack(tAttack, sAttackID)
    if not istable(tAttack) or not isstring(sAttackID) then return end

    local tAllowed = {}
    for _, sKey in ipairs(self:GetAttackAttributeKeys(sAttackID)) do
        tAllowed[sKey] = true
        if tAttack[sKey] == nil then
            tAttack[sKey] = 0
        end
    end

    for sKey, xValue in pairs(tAttack) do
        if self:IsEditableKey(sKey) and isnumber(xValue) and not tAllowed[sKey] then
            tAttack[sKey] = nil
        end
    end
end

function Aeris.Equilibrage:NormalizeAllAttacks()
    for sID, tAttack in pairs(Aeris.Fight and Aeris.Fight.Attacks or {}) do
        self:NormalizeAttack(tAttack, sID)
    end
end

function Aeris.Equilibrage:ApplyOverrides(sAttackID, tValues)
    local tAttack = Aeris.Fight and Aeris.Fight:GetAttack(sAttackID)
    if not tAttack or not istable(tValues) then return false end

    for sKey, xValue in pairs(tValues) do
        if self:IsEditableKey(sKey) and self:IsAttackAttributeKey(sAttackID, sKey) then
            tAttack[sKey] = tonumber(xValue) or 0
        end
    end

    self:NormalizeAttack(tAttack, sAttackID)
    return true
end

function Aeris.Equilibrage:ApplyAllOverrides()
    for sAttackID, tValues in pairs(self.Overrides) do
        self:ApplyOverrides(sAttackID, tValues)
    end
end

function Aeris.Equilibrage:GetAttacksByType()
    local tByType = {}

    for sID, tAttack in pairs(Aeris.Fight and Aeris.Fight.Attacks or {}) do
        local sType = tAttack.Type or "neutral"
        tByType[sType] = tByType[sType] or {}
        tByType[sType][#tByType[sType] + 1] = sID
    end

    for _, tList in pairs(tByType) do
        table.sort(tList)
    end

    return tByType
end

function Aeris.Equilibrage:HasAccess(pPlayer)
    if not IsValid(pPlayer) then return false end
    if pPlayer.HasPermission and pPlayer:HasPermission("aeris_equilibrage") then return true end
    return pPlayer:IsSuperAdmin()
end

hook.Add("Aeris:Loaded", "Aeris.Equilibrage:Init", function()
    Aeris.Equilibrage:BuildAttributeSchema()
    Aeris.Equilibrage:NormalizeAllAttacks()
    Aeris.Equilibrage:ApplyAllOverrides()

    MsgC(Color(69, 113, 208), "[Equilibrage] ", color_white,
        "Schema prêt (", table.Count(Aeris.Fight and Aeris.Fight.Attacks or {}), " attaques)\n")
end)

hook.Add("PostGamemodeLoaded", "Aeris.Equilibrage:Permission", function()
    if not sam or not sam.permissions or not sam.permissions.add then return end
    sam.permissions.add("aeris_equilibrage", "Aeris", "superadmin")
end)

