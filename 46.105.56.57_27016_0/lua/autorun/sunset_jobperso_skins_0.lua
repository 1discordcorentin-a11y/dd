-- oink.industries
-- lua source: lua/autorun/sunset_jobperso_skins.lua
local SKINS = {
    { "2869049993", "jobperso_2869049993_lucialotus_normal", "models/dih/lucialotus_normal.mdl", "models/dih/arms/c_arms_lucialotus_normal.mdl", 0, "10000000" },
    { "2869049993", "jobperso_2869049993_lucialotus_mod", "models/dih/lucialotus_mod.mdl", "models/dih/arms/c_arms_lucialotus_mod.mdl", 0, "10000000" },
    { "2869049993", "jobperso_2869049993_lucialotus_fin", "models/dih/lucialotus_fin.mdl", "models/dih/arms/c_arms_lucialotus_fin.mdl", 0, "10000000" },
}

SunsetJobPersoSkins = {}
for _, t in ipairs(SKINS) do
    local sWsid, sNom, sModele, sMains = t[1], t[2], t[3], t[4]
    SunsetJobPersoSkins[sWsid] = SunsetJobPersoSkins[sWsid] or {}
    table.insert(SunsetJobPersoSkins[sWsid], sModele)
    player_manager.AddValidModel(sNom, sModele)
    if sMains then player_manager.AddValidHands(sNom, sMains, t[5] or 0, t[6] or "00000000") end
end

