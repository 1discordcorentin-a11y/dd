-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_desinfection.lua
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
--  LA DÉSINFECTION D'UNE PLAIE, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_desinfection.lua, sur le membre blessé :
--  laver (le jet balaie, il ne s'arrête pas sur la plaie), retirer à la pince
--  ce que l'eau n'emporte pas, peindre l'antiseptique du centre vers
--  l'extérieur et le laisser sécher, panser. Ici vivent la plaie de chaque
--  blessure (sa forme, sa saleté) et les temps imposés : le serveur en tire
--  le plancher.
--

ARK_MED_DESINF = ARK_MED_DESINF or {}
local X = ARK_MED_DESINF

X.Tempo = {
    transition = 0.9,   -- s : bandeau d'un temps
    lavage     = 0.4,   -- s : un debris sous le jet avant de partir
    insiste    = 1.2,   -- s : jet immobile sur la plaie, il enfonce les saletes
    prise      = 0.4,   -- s : la pince tenue sur le gravier avant qu'elle morde
    tire       = 50,    -- px (a l'echelle 1080p) pour sortir un gravier
    vmax       = 1400,  -- px/s : au-dela, on arrache
    retour     = 45,    -- px : revenir de tant vers la plaie = ramener les germes
    couverture = 0.8,   -- part de la peau autour a peindre
    sechage    = 1.2,   -- s : l'antiseptique seche, on n'y touche pas
}

-- La plaie de chaque blessure : sa forme a l'ecran, sa salete (debris que
-- l'eau emporte, graviers incrustes qu'il faut sortir a la pince), son rayon.
X.PLAIES = {
    coupure              = { forme = "coupure",     debris = 2, graviers = 0, rayon = 45 },
    plaie_profonde       = { forme = "profonde",    debris = 3, graviers = 0, rayon = 65 },
    lacerations          = { forme = "lacerations", debris = 3, graviers = 1, rayon = 75 },
    plaie_beante         = { forme = "beante",      debris = 4, graviers = 1, rayon = 75 },
    ecorchures           = { forme = "abrasion",    debris = 4, graviers = 2, rayon = 90 },
    eclats_metal         = { forme = "trous",       debris = 2, graviers = 0, rayon = 80 },
    cicatrices_profondes = { forme = "cicatrices",  debris = 2, graviers = 0, rayon = 80 },
}
X.DEFAUT = "coupure"

function X.Plaie(cfg)
    local id = type(cfg) == "table" and cfg.injId or nil
    return X.PLAIES[id] or X.PLAIES[X.DEFAUT]
end

--- Le temps d'une desinfection parfaite : les bandeaux (le temps de la pince
--- n'existe que s'il y a des graviers), le lavage, chaque gravier, le sechage.
function X.DureeMini(cfg)
    local T, P = X.Tempo, X.Plaie(cfg)
    local temps = P.graviers > 0 and 4 or 3
    return temps * T.transition + T.lavage + P.graviers * T.prise + T.sechage
end

