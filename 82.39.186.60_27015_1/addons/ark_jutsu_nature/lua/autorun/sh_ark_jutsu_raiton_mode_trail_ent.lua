-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/sh_ark_jutsu_raiton_mode_trail_ent.lua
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

hook.Add("InitPostEntity", "ARK_EnsureJutsuRaitonModeTrail", function()
    if scripted_ents.Get("jutsu_raiton_mode_trail") then return end
    if SERVER then
        include("entities/jutsu_raiton_mode_trail/shared.lua")
        include("entities/jutsu_raiton_mode_trail/init.lua")
    else
        include("entities/jutsu_raiton_mode_trail/shared.lua")
        include("entities/jutsu_raiton_mode_trail/cl_init.lua")
    end
end)

