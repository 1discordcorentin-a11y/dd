-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/leveling/shared/player.lua
local PLAYER = FindMetaTable("Player")

function PLAYER:GetAerisLevel()
    return self:GetNWInt("AerisLevel", 1)
end

function PLAYER:GetAerisXP()
    return self:GetNWInt("AerisXP", 0)
end

function PLAYER:GetAerisXPProgress()
    return Aeris.Leveling:CalcXPProgress(self:GetAerisLevel(), self:GetAerisXP(), "global")
end

function PLAYER:GetAerisPokemonLevel()
    return self:GetNWInt("AerisPokemonLevel", 1)
end

function PLAYER:GetAerisPokemonXP()
    return self:GetNWInt("AerisPokemonXP", 0)
end

function PLAYER:GetAerisPokemonXPProgress()
    return Aeris.Leveling:CalcXPProgress(self:GetAerisPokemonLevel(), self:GetAerisPokemonXP(), "pokemon")
end

function PLAYER:IsXPRegulated()
    return self:GetNWBool("AerisXPRegulated", false)
end

function PLAYER:GetAerisSkillPoints()
    return self:GetNWInt("AerisSkillPoints", 0)
end

