-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_ark_jutsu_nature_raiton_precache.lua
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

if not CLIENT then return end

local RAITON = {
    "ark_sound/raiton/raiton_boule_elec_test.wav",
    "ark_sound/Raiton/raiton_ring_ongoing.wav",
    "slayn/arkaia/arkaia_x/thunder_strike.wav",
    "ark_sound/raiton/raiton_mode_foudre_test.wav",
    "ark_sound/raiton/raiton_mode_foudre_test_ongoing_v2.wav",
}

hook.Add("InitPostEntity", "ARK_JutsuNature_RaitonPrecache", function()
    if not (util and util.PrecacheSound) then return end
    for _, p in ipairs(RAITON) do
        util.PrecacheSound(p)
    end
end)

