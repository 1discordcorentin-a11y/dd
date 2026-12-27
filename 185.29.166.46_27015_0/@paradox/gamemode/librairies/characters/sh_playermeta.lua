-- oink.industries
-- lua source: @paradox/gamemode/librairies/characters/sh_playermeta.lua
local PLAYER = FindMetaTable("Player")

function PLAYER:InChar()
return self:GetCharID() ~= 0
end

function PLAYER:GetChar()
return self.paradoxCharacters and self.paradoxCharacters[self:GetCharID()]
end

