-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/futon_barriere_de_vent.lua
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

local JUTSU_ID = "futon_barriere_de_vent"

if SERVER then include("ark_sv_blocs/autorun/futon_barriere_de_vent.lua")(JUTSU_ID) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/futon_barriere_de_vent.lua, plus envoyee aux joueurs

if CLIENT then
hook.Add("PlayerFootstep", "Ark_FutonBarriereVent_Footstep_CL", function(ply)
    if IsValid(ply) and ply:GetNWBool("Ark_FutonBarriereVent", false) then return true end
end)
end

