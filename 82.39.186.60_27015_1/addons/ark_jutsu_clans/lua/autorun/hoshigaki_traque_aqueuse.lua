-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/hoshigaki_traque_aqueuse.lua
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

AddCSLuaFile()

if SERVER then include("ark_sv_blocs/autorun/hoshigaki_traque_aqueuse.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/hoshigaki_traque_aqueuse.lua, plus envoyee aux joueurs

if CLIENT then
    hook.Add("PlayerFootstep", "ARK_HoshigakiTraque_Footstep", function(ply)
        if not ply:IsPlayer() then return end
        if not ply:Alive() then return end
        if not ply:GetNWBool("HoshigakiTraque_Active", false) then return end
        return true
    end)
end

