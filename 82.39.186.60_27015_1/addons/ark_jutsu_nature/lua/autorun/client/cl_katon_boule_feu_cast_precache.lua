-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_katon_boule_feu_cast_precache.lua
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

local CAST_SOUND = "ark_sound/katon/katon_bouledefeu_4.wav"

hook.Add("InitPostEntity", "ArkKatonBouleFeu_CastPrecache", function()
    if util and util.PrecacheSound then
        util.PrecacheSound(CAST_SOUND)
    end
end)

