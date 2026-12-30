-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_kenjutsu_anim.lua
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

if SERVER then AddCSLuaFile() end

hook.Add("UpdateAnimation", "ARK_Kenjutsu_UpdateAnimation", function(ply, velocity, maxseqgroundspeed)
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Selected(ply) then return end

    local len = velocity:Length()
    local rate = 1.0

    if len > 0.2 then
        rate = (len / maxseqgroundspeed)
    end

    ply:SetPlaybackRate(math.Clamp(rate, 0.1, 1.5))

end)

