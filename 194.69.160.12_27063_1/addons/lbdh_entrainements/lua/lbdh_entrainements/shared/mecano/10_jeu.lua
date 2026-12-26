-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/mecano/10_jeu.lua
-- shared/mecano/10_jeu.lua : la mécanique dans les entraînements. Le jeu lui-même vit dans limule_mechanic_system
-- (Limule.Addon « lbdh_mecano », modifié en place) ; ici, seulement sa déclaration, pour que
-- LBDH_ENTR.Recompenser(ply, "mecano", 100, 1) donne la petite XP d'un mini-jeu réussi en vraie réparation :
-- 50 XP générale, plafond 12 par heure glissante, aucun seuil, ni XP de spécialité ni point de caisse,
-- sans session ni débriefing.
local E = LBDH_ENTR

Limule.Lang("lbdh_entr", "fr", { mecano = { nom = "Mécanique" } })
Limule.Lang("lbdh_entr", "en", { mecano = { nom = "Mechanics" } })

E.DeclarerJeu({
    id = "mecano",
    nom = "lbdh_entr.mecano.nom",
    icone = "wrench",
    specialites = {},
    recompenses = { XPSpecialite = 0, XPGeneral = 50, Points = 0, ParHeure = 12, SeuilRecompense = 0 },
})

