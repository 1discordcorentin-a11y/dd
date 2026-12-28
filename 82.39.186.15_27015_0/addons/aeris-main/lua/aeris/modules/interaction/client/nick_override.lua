-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/client/nick_override.lua
local function GetPokemonName(ply)
    if not ply.GetCharacterType or ply:GetCharacterType() ~= "pokemon" then
        return
    end

    local sName = ply:GetPokemonName()
    if sName then return sName end

    local sId = ply.GetCharacterID and ply:GetCharacterID()
    if isstring(sId) and sId ~= "" then
        return sId
    end
end

local function GetRealName(ply)
    local sPokemonName = GetPokemonName(ply)
    if sPokemonName then
        return sPokemonName
    end

    local sRPName = ply:getDarkRPVar("rpname")
    if isstring(sRPName) and sRPName ~= "" then
        return sRPName
    end

    if ply.OldNick then
        return ply:OldNick()
    end

    return "Inconnu"
end

local function InitializeNickOverride()
    local pMeta = FindMetaTable("Player")

    pMeta.OldNick = pMeta.OldNick or pMeta.Nick

    function pMeta:Nick()
        if self == LocalPlayer() then
            return GetRealName(self)
        end

        local pLocal = LocalPlayer()
        if not IsValid(pLocal) then return "Inconnu" end

        if Aeris.IsAdmin and Aeris:IsAdmin(pLocal) then
            return GetRealName(self)
        end

        if pLocal:GetCharacterType() == "pokemon" then
            return GetRealName(self)
        end

        if self:GetCharacterType() ~= "trainer" then
            return GetRealName(self)
        end

        if pLocal.HasIntroducedPlayer and pLocal:HasIntroducedPlayer(self) then
            return GetRealName(self)
        end

        return "Inconnu"
    end
end

hook.Add("InitPostEntity", "Aeris.Interaction:NickOverride", function()
    InitializeNickOverride()

    timer.Create("Aeris.Interaction:NickOverride", 10, 0, function()
        InitializeNickOverride()
    end)
end)

