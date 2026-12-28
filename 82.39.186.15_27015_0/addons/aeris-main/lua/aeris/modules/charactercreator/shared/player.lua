-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/shared/player.lua
local PLAYER = FindMetaTable("Player")

function Aeris.CharacterCreator:GetPokemonType(sType)
    if istable(sType) then
        return sType[1]
    end

    return sType
end

function PLAYER:GetCharacterType()
    if SERVER then
        return self.AerisCharacter and self.AerisCharacter.type or nil
    end

    local sType = self:GetNWString("AerisCharacterType", "")
    return sType ~= "" and sType or nil
end

function PLAYER:GetCharacterID()
    if SERVER then
        return self.AerisCharacter and self.AerisCharacter.character_id or nil
    end

    local sId = self:GetNWString("AerisCharacterID", "")
    return sId ~= "" and sId or nil
end

function PLAYER:GetCharacterPokemon()
    if self:GetCharacterType() != "pokemon" then return nil end

    local sId = self:GetCharacterID()
    if not sId then return nil end

    return Aeris.CharacterCreator:GetPokemonByID(sId)
end

function PLAYER:HasCustomTrainerModel()
    return self:GetCharacterType() == "trainer" and self:GetNWString("AerisTrainerCustom", "") ~= ""
end

function PLAYER:GetTrainerDraft()
    if self:GetCharacterType() ~= "trainer" then return end

    if SERVER then
        return self.AerisTrainerDraft
    end

    return Aeris.CharacterCreator.PlayerTrainerDrafts[self:SteamID()]
end

if SERVER then
    function Aeris.CharacterCreator:GetCharacterRPName(ply, sType, sCharId, iSlot)
        if sType == "trainer" then
            local tDraft = ply.AerisTrainerDraft

            if iSlot and ply.AerisTrainerSlots then
                tDraft = ply.AerisTrainerSlots[iSlot] or tDraft
            end

            if not tDraft then return end

            local sFirst = string.Trim(tDraft.firstName or "")
            local sLast = string.Trim(tDraft.lastName or "")

            if sFirst == "" and sLast == "" then return end

            return string.Trim(sFirst .. " " .. sLast)
        end
    end

    function Aeris.CharacterCreator:ApplyCharacterRPName(ply, sType, sCharId, iSlot)
        if not IsValid(ply) or not ply.setRPName then return end

        local sName = self:GetCharacterRPName(ply, sType, sCharId, iSlot)
        if not sName or sName == "" then return end

        ply:setRPName(sName)
    end

    function Aeris.CharacterCreator:SyncCharacter(ply)
        if not IsValid(ply) then return end

        local tChar = ply.AerisCharacter
        if tChar then
            ply:SetNWString("AerisCharacterType", tChar.type)
            ply:SetNWString("AerisCharacterID", tChar.character_id)
        else
            ply:SetNWString("AerisCharacterType", "")
            ply:SetNWString("AerisCharacterID", "")
        end

        ply:SetNWInt("AerisCharacterSlot", ply.AerisActiveSlot or 0)
    end
end

function PLAYER:GetCharacterSlot()
    if SERVER then
        return self.AerisActiveSlot
    end

    local iSlot = self:GetNWInt("AerisCharacterSlot", 0)
    return iSlot > 0 and iSlot or nil
end

