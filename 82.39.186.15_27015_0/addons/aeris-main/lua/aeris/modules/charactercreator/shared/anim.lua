-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/shared/anim.lua
local PLAYER = FindMetaTable("Player")

function Aeris.CharacterCreator:GetAnimSlot()
    return self.Config.Anim.Slot
end

function Aeris.CharacterCreator:CanUseAnimSlot(ply)
    return self.Config.Anim.Ranks[ply:GetUserGroup()] == true
end

function Aeris.CharacterCreator:GetSlotCount(ply)
    if self:CanUseAnimSlot(ply) then return self:GetAnimSlot() end

    return self.Config.MaxSlots
end

function Aeris.CharacterCreator:CanUseSlot(ply, iSlot)
    if iSlot < 1 then return false end
    if iSlot <= self:GetUnlockedSlots(ply) and iSlot <= self.Config.MaxSlots then return true end

    return iSlot == self:GetAnimSlot() and self:CanUseAnimSlot(ply)
end

function PLAYER:IsAnimCharacter()
    return self:GetCharacterSlot() == Aeris.CharacterCreator:GetAnimSlot()
end

