-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_extraction.lua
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
--  L'EXTRACTION D'ÉCLATS, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_extraction.lua : le membre blessé (bras
--  ou jambe, selon la blessure), ses plaies d'entrée, la scopie qui montre les
--  éclats sous la peau, la pince qui doit mordre puis tirer dans l'axe du
--  trajet (l'éclat sorti part seul au haricot), puis un pansement
--  compressif. Ici vivent les temps imposés : le serveur en tire le plancher
--  d'une extraction parfaite.
--

ARK_MED_EXTRAC = ARK_MED_EXTRAC or {}
local X = ARK_MED_EXTRAC

X.Tempo = {
    transition   = 0.7,   -- s : bandeau d'un temps
    prise        = 0.4,   -- s : la pince tenue sur l'eclat avant qu'elle morde
    vol          = 0.4,   -- s : l'eclat sorti rejoint le haricot
    compression  = 1.5,   -- s : le pansement compressif, tenu
    scopie       = 12,    -- s : le temps de scopie de l'examen (le tube chauffe)
    vmax         = 1600,  -- px/s (a l'echelle 1080p) : au-dela, l'eclat accroche
    cote_max     = 34,    -- px : ecart toleré hors de l'axe du trajet
    traction     = 5,     -- px de traction par millimetre de profondeur
    eclats_min   = 1,
    eclats_max   = 6,
}

--- Combien d'eclats ce geste extrait (reglage de l'acte, borne).
function X.Nombre(cfg)
    local n = math.floor(tonumber(type(cfg) == "table" and cfg.shards) or 3)
    return math.Clamp(n, X.Tempo.eclats_min, X.Tempo.eclats_max)
end

--- Le temps d'une extraction parfaite : deux bandeaux, la prise de la pince
--- sur chaque eclat, le dernier qui rejoint le haricot, le pansement.
function X.DureeMini(cfg)
    local T = X.Tempo
    return 2 * T.transition + X.Nombre(cfg) * T.prise + T.vol + T.compression
end

