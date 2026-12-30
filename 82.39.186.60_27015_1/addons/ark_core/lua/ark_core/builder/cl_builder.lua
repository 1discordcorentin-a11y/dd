-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/builder/cl_builder.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Spawnmenu (menu des props) : ouvrable par tout le staff, quel que soit le mode
-- de la roue (physgun/toolgun/mains). Remplace l'ancien gate BuilderMode/!builder.
hook.Add("SpawnMenuOpen", "BuilderOnlySpawnMenu", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    if ARK_STAFF_MODEWHEEL and ARK_STAFF_MODEWHEEL.IsStaff then
        return ARK_STAFF_MODEWHEEL.IsStaff(ply)
    end
    if ARK_STAFF and ARK_STAFF.Ranks then
        return ARK_STAFF.Ranks[ply:GetUserGroup()] and true or false
    end
    return false
end)

