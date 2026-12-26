-- oink.industries
-- lua source: addons/lbdh_icones/lua/autorun/icones_loader.lua
-- Icônes : une icône dans le menu Q pour chaque entité et chaque arme qui n'en a pas.
-- Celles des entités du serveur sont livrées toutes faites (materials/entities, envoyées par
-- autorun/server/icones_fichiers.lua). Pour les autres, l'icône est dessinée chez le joueur à partir du modèle
-- (ou d'un glyphe) et gardée en cache. Construit sur LimuleLib 3.0 (les icônes livrées marchent sans).

-- Filet si la lib n'est pas encore chargée : l'addon attend qu'elle arrive.
Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "Limule.Missing", function()
        if not Limule.Version then ErrorNoHalt("This addon requires Limule.\n") end
    end)
end

Limule.Addon({
    id = "icones",
    name = "icones.addon_name",
    version = "1.0.0",
    requires = "3.0",
    desc = "icones.addon_desc",
    author = "LBDH",
    icon = "images",
})

