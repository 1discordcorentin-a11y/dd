-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/sh_ark_coupe.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- DEUX COUPES DE CHEVEUX (26/12/2026) : la seconde se choisit chez le chirurgien, et on passe de
-- l'une a l'autre en plein RP, d'un geste de la main dans les cheveux cache par un petit nuage.
-- Le serveur : sv_ark_coupe.lua. Le nuage et la pose : cl_ark_coupe.lua.

ARK_COUPE = ARK_COUPE or {}
local C = ARK_COUPE

C.ANIM  = "arkaia_atelier_coupe_cheveux"
C.REPLI = "arkaia_kb_mha3_em001_emotionact001_011"   -- « Se peigner », tant que le geste n'est pas dans le contenu

C.CONTACT = 0.60   -- la main est dans les cheveux
C.VOILE   = 0.12   -- avance du nuage sur la coiffure : ses bouffees ont fini de grossir en 0,08 s
C.CADENCE = 10     -- secondes entre deux changements

--- Une seconde coupe utilisable : l'index global d'une coiffure et sa teinte (pastille du catalogue ou couleur libre).
function C.Valide(index, teinte)
    index = tonumber(index)
    if not index or index ~= math.floor(index) or index < 0 or index >= ARK_HAIR_BG_TOTAL then return false end
    return isstring(teinte) and (ARK_EstCouleurLibre(teinte) or ARK_CHAR_WHITELIST.HAIR_SUBMATS[teinte] ~= nil
        or (ARK_CHEVEUX2 ~= nil and ARK_CHEVEUX2.Valide(teinte)))
end

