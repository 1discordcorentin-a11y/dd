-- oink.industries
-- lua source: addons/lp_bus/lua/lp_bus/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_bus : réglages (partagé). Montants PROVISOIRES (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPBus.Config = {
    Metier = "Chauffeur de bus",        -- nom exact du métier (jobs.lua)
    Bus = { lp_gl_civil_irisbus_citelis_3_portes = true },   -- véhicules qui font la tournée
    Ligne = "Ligne 1",                  -- nom affiché de la ligne

    Rayon = 300,                        -- u : le bus doit s'arrêter à moins de cette distance de l'arrêt
    VitesseArret = 45,                  -- u/s (~3 km/h) : en dessous, le bus est « à l'arrêt »
    TempsArret = 4,                     -- s d'arrêt dans la zone pour marquer l'arrêt
    DelaiMin = 25,                      -- s minimum entre deux arrêts marqués (anti-abus si deux arrêts sont collés)

    PaieArret = 120,                    -- € par arrêt marqué
    PaiePassager = 30,                  -- € par passager (joueur) à bord au moment de l'arrêt…
    PassagersMax = 6,                   -- … au plus
    BonusTournee = 400,                 -- € à la fin d'un tour complet de la ligne

    AfficherDistance = 800,             -- u : panneau « Arrêt de bus » visible de tous à cette distance
    PanneauxPublics = false,            -- 1.0.2 : panneaux « Arrêt » cachés à tous ; seul le chauffeur voit son prochain arrêt
}

