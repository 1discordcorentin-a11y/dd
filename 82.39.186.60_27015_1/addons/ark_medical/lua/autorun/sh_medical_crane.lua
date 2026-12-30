-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_crane.lua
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
--  LES GESTES DE LA TÊTE, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_crane.lua, selon la blessure : la
--  trépanation d'un traumatisme crânien (incision du cuir chevelu, perforation
--  au vilebrequin jusqu'à la table interne et pas au-delà, aspiration de
--  l'hématome, agrafes), ou le retrait d'un corps étranger de l'œil
--  (blépharostat, fluorescéine, aiguille sous la lampe à fente, pommade et
--  pansement). Ici vivent les temps imposés : le serveur en tire le plancher.
--

ARK_MED_CRANE = ARK_MED_CRANE or {}
local X = ARK_MED_CRANE

X.Tempo = {
    transition  = 0.7,   -- s : bandeau d'un temps
    incision    = 180,   -- px (a l'echelle 1080p) : l'incision du cuir chevelu
    scalpel_max = 900,   -- px/s
    devie       = 20,    -- px
    tours       = 3,     -- tours de vilebrequin jusqu'a la table interne
    tours_max   = 3,     -- tours par seconde : au-dela, l'os chauffe
    table_int   = 0.9,   -- profondeur : la table interne franchie
    dure_mere   = 1.04,  -- au-dela : on touche la dure-mere
    caillot     = 0.4,   -- s : un caillot sous l'aspiration
    aiguille    = 0.8,   -- s : l'aiguille tenue sous le corps etranger
    rouille     = 0.6,   -- s : l'anneau de rouille
    main_max    = 40,    -- px/s : au-dela, la main n'est pas assez sure
}

-- Les blessures que ce geste sait traiter ; les autres gardent le geste de
-- precision de la zone.
X.BLESSURES = { trauma_cranien = "trepan", lesion_oculaire = "oeil" }

function X.Variante(cfg)
    local id = type(cfg) == "table" and cfg.injId or nil
    return X.BLESSURES[id] or "trepan"
end

--- Le temps d'un geste parfait : les bandeaux, l'incision et les tours a la
--- vitesse permise, un caillot ; ou l'aiguille et l'anneau de rouille.
function X.DureeMini(cfg)
    local T = X.Tempo
    if X.Variante(cfg) == "oeil" then
        return 4 * T.transition + T.aiguille + T.rouille
    end
    return 4 * T.transition + T.incision / T.scalpel_max + T.table_int * T.tours / T.tours_max + T.caillot
end

