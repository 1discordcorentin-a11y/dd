-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/kibutsuji_00_fx_constants.lua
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

KIBUTSUJI_PFX_GROUND_FIRE = "arkaia_nnk_kibugroundfire_v2"

KIBUTSUJI_PFX_GROUND_FIRE_Z = 2

if SERVER then
    function ARK_Kibutsuji_StopParticleSystemEnt(ent)
        if not IsValid(ent) then return end
        ent:Fire("Stop")
        ent:Fire("Kill", "", 0.15)
    end
end

