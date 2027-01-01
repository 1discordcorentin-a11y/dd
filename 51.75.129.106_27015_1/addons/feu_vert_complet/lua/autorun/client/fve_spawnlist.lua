-- oink.industries
-- lua source: addons/feu_vert_complet/lua/autorun/client/fve_spawnlist.lua
local MODELES = {
    "models/feu_vert_enseigne/enseigne_murale.mdl",
    "models/feu_vert_enseigne/enseigne_totem.mdl",
}

hook.Add("PopulatePropMenu", "FeuVertEnseigne", function()
    local contenu = {}
    for _, modele in ipairs(MODELES) do
        contenu[#contenu + 1] = { type = "model", model = modele }
    end
    spawnmenu.AddPropCategory("feu_vert_enseigne", "Feu Vert - Enseignes", contenu, "icon16/lightbulb.png")
end)

