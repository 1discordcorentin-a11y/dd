-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_chirurgie.lua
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

--
--  LA CHIRURGIE D'UN MEMBRE, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_chirurgie.lua, sur le membre blessé :
--  l'incision au scalpel, puis selon la blessure l'hémostase d'une branche
--  qui saigne (clamper du bon côté de la brèche, ligaturer) ou la réduction
--  d'un os broyé (glisser les fragments à leur place, poser la plaque, tenir
--  le clic sur chaque trou le temps de la vis), et la fermeture aux agrafes.
--  Ici vivent les temps imposés : le serveur en tire le plancher.
--

ARK_MED_CHIR = ARK_MED_CHIR or {}
local X = ARK_MED_CHIR

X.Tempo = {
    transition  = 0.7,   -- s : bandeau d'un temps
    incision    = 460,   -- px (a l'echelle 1080p) : la longueur de l'incision
    scalpel_max = 900,   -- px/s : au-dela, l'incision est irreguliere
    devie       = 20,    -- px : ecart toleré a la ligne d'incision
    remplit     = 0.10,  -- part du champ que le sang remplit par seconde
    aspire      = 0.45,  -- part que l'aspiration retire par seconde
    noye        = 0.85,  -- au-dessus : le champ est noye
    tours       = 1,     -- tour de fil pour la ligature
    forage      = 1.0,   -- s : clic tenu sur un trou, la vis est posee
    vis         = 4,
    agrafes     = 4,
}

-- Les blessures dont l'os est broye : on le reconstruit. Les autres : une
-- branche qui saigne.
X.OS = { jambe_broyee = true, bras_ecrase = true }

function X.EstOs(cfg)
    return type(cfg) == "table" and X.OS[cfg.injId] or false
end

--- Le temps d'une chirurgie parfaite : les bandeaux, l'incision a la vitesse
--- permise, et pour un os le temps de chaque vis.
function X.DureeMini(cfg)
    local T = X.Tempo
    local d = T.incision / T.scalpel_max
    if X.EstOs(cfg) then
        return 5 * T.transition + d + T.vis * T.forage
    end
    return 4 * T.transition + d
end

