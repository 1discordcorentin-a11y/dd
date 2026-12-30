-- oink.industries
-- lua source: addons/ark_inventaire/lua/autorun/ark_inventaire_init.lua
-- ═══════════════════════════════════════════════════════════════
--  ARK_INV — chargement
-- ═══════════════════════════════════════════════════════════════
--
-- L'ORDRE COMPTE. cl_inv_reseau prend `ARK_INV.Etat` dans un local a la lecture
-- du fichier : si l'etat n'est pas encore la, il capture nil et la couche
-- optimiste ne repond plus jamais. C'est le piege d'ordre de chargement que le
-- depot a deja paye ailleurs.

local FICHIERS = {
    "ark_inventaire/sh_inv_catalogue.lua",
    "ark_inventaire/cl_inv_polices.lua",
    "ark_inventaire/cl_inv_etat.lua",
    "ark_inventaire/cl_inv_reseau.lua",
    "ark_inventaire/cl_inv_actions.lua",
    "ark_inventaire/cl_inv_menu.lua",
    "ark_inventaire/cl_inv_apercu.lua",
}

if SERVER then
    for _, f in ipairs(FICHIERS) do AddCSLuaFile(f) end
    -- Images, sons et police sont distribues par ArkaiaContent1 sur le Workshop.
    -- Pas de telechargement direct des assets par cet addon.
    return
end

for _, f in ipairs(FICHIERS) do
    local ok, err = pcall(include, f)
    if not ok then print("[ARK Inventaire] " .. f .. " : " .. tostring(err)) end
end

-- ── LA BASCULE ────────────────────────────────────────────────────────────
--
-- L'entree ArkInventory.OpenMenu ouvre desormais ce menu pour tous les joueurs.
-- La convar historique est conservee pour compatibilite, sans piloter cette entree.
CreateClientConVar("ark_inventaire_v2", "1", true, false,
    "Utiliser le nouvel ecran d'inventaire a la place de l'ancien")

-- Recharge uniquement la presentation. L'etat et les gestes en vol restent
-- dans leurs modules existants ; aucune reconnexion serveur n'est necessaire.
concommand.Add("ark_inventaire_recharger", function()
    if ARK_INV.Fermer then ARK_INV.Fermer() end
    include("ark_inventaire/sh_inv_catalogue.lua")
    include("ark_inventaire/cl_inv_polices.lua")
    include("ark_inventaire/cl_inv_actions.lua")
    include("ark_inventaire/cl_inv_menu.lua")
    include("ark_inventaire/cl_inv_apercu.lua")
    print("[ARK Inventaire] Rendu recharge. ark_inventaire_apercu pour le solo.")
end)

