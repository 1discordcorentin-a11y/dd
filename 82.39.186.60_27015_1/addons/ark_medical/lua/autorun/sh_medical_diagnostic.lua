-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_diagnostic.lua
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
--  LE DIAGNOSTIC AU CHAKRA, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_diagnostic.lua : la paume de chakra
--  révèle le réseau du patient ; un EMPOISONNEMENT se remonte jusqu'à sa
--  source (dans la zone de la blessure) et s'en prélève une goutte, un RÉSEAU
--  ABÎMÉ montre ses ruptures, qu'on ponte en dosant le flux. Ici vivent les
--  temps imposés : le serveur en tire le plancher, selon la blessure.
--

ARK_MED_DIAG = ARK_MED_DIAG or {}
local X = ARK_MED_DIAG

X.Tempo = {
    transition   = 0.7,   -- s : bandeau d'un temps
    paume        = 110,   -- px (a l'echelle 1080p) : le rayon que la paume eclaire
    trace        = 4,     -- s : la palpation reste visible, puis s'efface
    levee        = 140,   -- px : la goutte de poison tiree hors de la peau
    levee_vmax   = 800,   -- px/s : au-dela, la goutte eclate
    levee_cote   = 40,    -- px d'ecart tolere sur la verticale
    flux         = 1.6,   -- s : le flux de chakra, de rien a la surcharge
    flux_juste   = { 0.50, 0.82 },
    ruptures_min = 2,
    ruptures_max = 3,
    bilan        = 1.2,   -- s : le bilan s'affiche
}

--- Le geste cherche-t-il un poison (sinon : des ruptures du reseau) ?
function X.EstPoison(cfg)
    return type(cfg) == "table" and cfg.injId == "empoisonnement"
end

--- Le temps d'un diagnostic parfait : deux bandeaux, le bilan, et la goutte
--- tiree a la vitesse permise, ou le flux de chaque rupture (au moins deux)
--- monte jusqu'a la zone juste.
function X.DureeMini(cfg)
    local T = X.Tempo
    local d = 2 * T.transition + T.bilan
    if X.EstPoison(cfg) then
        return d + T.levee / T.levee_vmax
    end
    return d + T.ruptures_min * T.flux_juste[1] * T.flux
end

