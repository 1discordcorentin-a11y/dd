-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_contention.lua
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
--  L'ATTELLE ET LE PLÂTRE, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Les gestes se jouent dans cl_medical_contention.lua, sur le membre blessé
--  (avant-bras ou jambe) : réduction d'une fracture, attelle qui prend les
--  deux articulations, bandage du bout vers le haut en chevauchant, plâtre
--  (jersey, bandes trempées, modelage avant la prise), puis le contrôle de la
--  recoloration au bout des doigts. Ici vivent les temps imposés : le serveur
--  en tire le plancher de chaque geste.
--

ARK_MED_CONT = ARK_MED_CONT or {}
local X = ARK_MED_CONT

X.Tempo = {
    transition    = 0.7,   -- s : bandeau d'un temps
    traction      = 60,    -- px (a l'echelle 1080p) de traction avant de pouvoir realigner
    alignement    = 5,     -- degres : le foyer est reduit
    bande         = 240,   -- px : largeur d'une bande (une huitaine de tours)
    avance_min    = 90,    -- px : chevauchement de moitie, ou un peu plus
    avance_max    = 170,   -- px : au-dela, un trou
    serre_max     = 4,     -- tours trop chevauches avant que ca serre
    blanchiment   = 0.6,   -- s : on appuie sur l'ongle
    recoloration  = 0.8,   -- s : il se recolore (normal)
    recolo_serre  = 2.6,   -- s : trop serre
    trempage_min  = 1.2,   -- s : la bande trempee (le coeur doit etre mouille)
    trempage_max  = 5,     -- s : au-dela, elle commence a prendre
    tours_rouleau = 12,    -- tours par bande platree : une seule suffit
    prise         = 20,    -- s : le platre prend, le modelage doit etre fini
}

-- Les blessures qu'on reduit avant de les immobiliser.
X.FRACTURES = { fracture_bras = true, fracture_jambe = true, jambe_broyee = true, bras_ecrase = true }

--- Le temps d'un geste parfait. L'attelle : ses bandeaux et le controle de
--- la recoloration ; le platre : en plus, une bande trempee juste assez.
function X.DureeMini(id, cfg)
    local T = X.Tempo
    local fracture = type(cfg) == "table" and X.FRACTURES[cfg.injId] or false
    local controle = T.blanchiment + T.recoloration
    if id == "platre_geste" then
        return 4 * T.transition + T.trempage_min + controle
    end
    return (fracture and 4 or 3) * T.transition + controle
end

