-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!config/sh_objets_affichage.lua
-- ============================================================
--  OBJETS DE CRAFT : NOM, COULEUR ET SURBRILLANCE
--  Après un changement : redémarrer le serveur.
-- ============================================================
JailBreak = JailBreak or {}
JailBreak.Config = JailBreak.Config or {}
JailBreak.Config.ObjetsAffichage = {

    surbrillance = true,         -- false = aucun contour ni lueur
    distance_contour = 1100,     -- le contour et la lueur se voient jusqu'à cette distance (50 = environ 1 mètre)
    distance_nom = 200,          -- le nom s'affiche en dessous de cette distance (0 = jamais)
    force_lueur = 60,            -- de 0 (pas de lueur) à 255 (très forte)

    -- Nom affiché et couleur (rouge, vert, bleu : de 0 à 255)
    objets = {
        bois       = { nom = "Bois", couleur = Color(255, 160, 60) },
        plastique  = { nom = "Plastique", couleur = Color(86, 178, 255) },
        metal      = { nom = "Métal", couleur = Color(70, 235, 225) },
        charniere  = { nom = "Charnière", couleur = Color(255, 225, 60) },
        poudre     = { nom = "Poudre", couleur = Color(255, 104, 84) },
        colle      = { nom = "Colle", couleur = Color(140, 235, 130) },
        tissu      = { nom = "Tissu", couleur = Color(214, 150, 255) },
        kit_arme   = { nom = "Kit d'arme", couleur = Color(255, 90, 200) },
    },
}

