-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/shared/functions.lua
Aeris.Inventory.Config.Items = Aeris.Items

function Aeris.Inventory:CanPlayerUseType(pPlayer, sUseType)
    if not IsValid(pPlayer) or not sUseType then return false end

    local sRequired = self.Config.UseTypeAllowedCharacter and self.Config.UseTypeAllowedCharacter[sUseType]
    if not sRequired then return true end

    return pPlayer:GetCharacterType() == sRequired
end

function Aeris.Inventory:IsPreventDrop(sClass)
    if not sClass or not Aeris.Items then return false end

    local tDef = Aeris.Items[sClass]
    return istable(tDef) and tDef.preventDrop == true
end

function Aeris.Inventory:CanLeaveInventory(sClass)
    return not self:IsPreventDrop(sClass)
end

function Aeris.Inventory:CanTransfer(pPlayer)
    return not Aeris.Bosses:IsPlayerInDungeon(pPlayer)
end

function Aeris.Inventory:GetBagBonus(tItems)
    local iBonus = 0
    for sClass, iCount in pairs(tItems or {}) do
        local tDef = Aeris.Items[sClass]
        if iCount and iCount > 0 and tDef and tDef.bagSlots then
            iBonus = iBonus + tDef.bagSlots
        end
    end
    return iBonus
end

function Aeris.Inventory:GetMaxSlots(pPlayer)
    if CLIENT then
        pPlayer = pPlayer or LocalPlayer()
        return IsValid(pPlayer) and pPlayer:GetNWInt("AerisInvMaxSlots", self.Config.BaseSlots) or self.Config.BaseSlots
    end

    local iBase = self.Config.BaseSlots
    if Aeris:IsVIPPlus(pPlayer) then
        iBase = self.Config.VIPPlusSlots
    elseif Aeris:IsVIP(pPlayer) then
        iBase = self.Config.VIPSlots
    end

    local tState = pPlayer.AerisInventory
    return iBase + self:GetBagBonus(tState and tState.items)
end

function Aeris.Inventory:CountUsedSlots(tItems)
    local iUsed = 0
    for sClass, iCount in pairs(tItems or {}) do
        local tDef = Aeris.Items[sClass]
        if iCount and iCount > 0 and not (tDef and tDef.bagSlots) then
            iUsed = iUsed + 1
        end
    end
    return iUsed
end

