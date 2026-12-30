-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_rcp.lua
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
--  LA RÉANIMATION CARDIO-PULMONAIRE, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_rcp.lua : bilan, massage 15:2 avec
--  insufflations, défibrillateur, reprise jusqu'au retour du pouls. Ici vivent
--  les chiffres d'une RCP de bonne qualité (profondeur, rythme) et les temps
--  que le geste impose : le serveur en déduit le temps d'une réanimation
--  parfaite, sous lequel une réussite n'a pas pu être jouée.
--

ARK_MED_RCP = ARK_MED_RCP or {}
local R = ARK_MED_RCP

R.Tempo = {
    transition       = 0.7,   -- s : bandeau d'un temps
    respiration      = 1.5,   -- s : regarder, ecouter, sentir
    compressions     = 15,    -- par cycle (resserre pour le jeu), puis deux insufflations
    insufflations    = 2,
    profondeur_min   = 5,     -- cm
    profondeur_max   = 6.5,
    -- le vrai geste vise 100 a 120 par minute (les consignes l'affichent) ; le
    -- jeu tolere 90 a 130 : a 100-120, 19 reanimations sur 25 echouaient (25/10/2026)
    rythme_min       = 90,    -- compressions par minute
    rythme_max       = 130,
    intervalle_min   = 0.33,  -- s : au-dela de 180/min, la compression ne compte pas
    insuff_min       = 0.7,   -- s : la poitrine se souleve
    insuff_max       = 1.5,   -- s : au-dela, l'air passe dans l'estomac
    interruption_max = 10,    -- s sans masser
    analyse          = 2,     -- s : le defibrillateur analyse, on ne touche pas
    reanalyse        = 1.5,
    charge           = 1,     -- s : le defibrillateur se charge avant le choc
    rosc             = 1.2,   -- s : le pouls revient, on le constate
    qualite_reprise  = 0.6,   -- part de compressions justes pour que le coeur reparte
    chocs_max        = 3,
}

--- Le temps d'une reanimation parfaite : deux cycles (avant et apres le
--- choc), les analyses, la charge, le bilan. Rien de ce qui depend de
--- l'adresse. La premiere compression d'un cycle n'a pas d'intervalle.
function R.DureeMini()
    local T = R.Tempo
    local cycle = (T.compressions - 1) * T.intervalle_min + T.insufflations * T.insuff_min
    return 4 * T.transition + T.respiration + 2 * cycle + T.analyse + T.charge + T.reanalyse + T.rosc
end

