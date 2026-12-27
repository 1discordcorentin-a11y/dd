-- oink.industries
-- lua source: addons/marnal_centaure_lvs/lua/autorun/marnal_centaure_bleus.lua
if SERVER then AddCSLuaFile() end
local function register()
    if not LVS or not LVS.AddKey or not LVS.KEYS_REGISTERED then return end
    for _,key in ipairs(LVS.KEYS_REGISTERED) do if key.id=="CENTAURE_BLEUS" then return end end
    LVS:AddKey("CENTAURE_BLEUS","LVS-Car","Centaure : feux bleus","lvs_centaure_bleus",KEY_G)
end
hook.Add("LVS:Initialize","Centaure.CommandeBleus",register)
register()

