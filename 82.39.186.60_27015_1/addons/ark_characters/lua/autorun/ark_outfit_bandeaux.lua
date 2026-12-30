-- oink.industries
-- lua source: addons/ark_characters/lua/autorun/ark_outfit_bandeaux.lua
if SERVER then
    AddCSLuaFile("ark_characters/cl_outfit_bandeaux.lua")
    AddCSLuaFile("ark_characters/outfit_bandeaux_data.lua")
    return
end

include("ark_characters/cl_outfit_bandeaux.lua")

