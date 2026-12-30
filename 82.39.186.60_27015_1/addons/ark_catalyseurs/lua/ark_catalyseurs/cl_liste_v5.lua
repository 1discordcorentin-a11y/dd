-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_liste_v5.lua
-- CATALYSEURS v5 (16/11/2026) : 16 catalyseurs de plus, ajoutés à ARK_CATALYSEURS.Liste.
-- Familles : légendes, saisons, styles, arts ninja (le champ « famille » sert à la vitrine).
-- Copie du studio (Passation-Boutique-Arkaia/catalyseurs, cl_ark_catalyseurs_liste5.lua) ; le moteur du jeu
-- met les tailles à l'échelle de chaque lame. Textures : article Workshop des particules
-- (materials/slayn/arkaia/arkaia_catalyseurs). Le moteur appelle aussi ARK_CATALYSEURS_V5 s'il passe après.
function ARK_CATALYSEURS_V5(C)
local T = C.T
local L = C.Liste
local function c(r, g, b) return Color(r, g, b) end

------------------------------------------------------------------------
-- Légendes
------------------------------------------------------------------------
L.koi = {
  nom = "Koïs célestes", famille = "legende", c1 = c(255, 140, 60), c2 = c(255, 236, 214), fond = c(2, 10, 24),
  lueur = {largeur = 6, alpha = 55, coeur = 1.3, pulse = 0.12},
  lumiere = {force = 1.5, scintille = 0.08},
  sprites = {
    -- l'eau autour de la lame : halo bleu et anneaux de vague
    {tex = T.lueur, taux = 22, vie = {0.6, 1.0}, taille = {6, 9}, alpha = 70, couleur = {c(30, 110, 255), c(40, 150, 255)}, rayon = {0, 0.6}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    {tex = T.anneau, orient = "axe", taux = 2.6, vie = {1.4, 2.0}, taille = {2, 3}, tailleFin = {13, 17}, courbeTaille = 0.55, alpha = 150, couleur = {c(110, 200, 255), c(170, 225, 255)}, lie = 1, de = 0.15, a = 0.95, entree = 0.05, sortie = 0.3},
    -- les koïs qui nagent autour de la lame (tête vers l'avant, queue qui ondule)
    {tex = T.koi, grille = 4, boucle = 9, px = 256, orient = "ecran", add = false, trier = true, taux = 2.4, vie = {4.0, 5.5}, taille = {7, 9}, alpha = 255,
      couleur = {c(255, 255, 255), c(255, 255, 255), c(255, 222, 160)}, orbite = {0.8, 1.2}, rayon = {4.5, 7}, vRayon = {-0.3, 0.3}, vF = {-0.05, 0.05}, de = 0.08, a = 1, entree = 0.18, sortie = 0.82,
      passes = {{tex = T.lueur, pleine = true, add = true, couleur = c(255, 120, 50), alpha = 0.28, echelle = 1.25}, {tex = T.koi}}},
    -- bulles qui montent et reflets qui scintillent
    {tex = T.bulle, taux = 9, vie = {1.4, 2.4}, taille = {0.5, 1.2}, alpha = 220, couleur = {c(200, 235, 255)}, vel = Vector(0, 0, 9), velAlea = 2, frein = 0.4, rayon = {0.5, 6}, de = 0.05, a = 1, entree = 0.1, sortie = 0.6},
    {tex = T.etoile, taux = 14, vie = {0.3, 0.7}, taille = {0.6, 1.3}, alpha = 220, couleur = {c(220, 240, 255), c(255, 220, 170)}, rayon = {0.5, 6}, clignote = 4, clignoteMin = 0.1, lie = 0.6, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(255, 150, 80), coeur = c(255, 240, 225), duree = 0.15, seuil = 100, force = 0.6},
}

L.phenix = {
  nom = "Plumes de phénix", famille = "legende", c1 = c(255, 130, 30), c2 = c(255, 232, 150), fond = c(22, 6, 2),
  lueur = {largeur = 7, alpha = 80, coeur = 1.6, pulse = 0.3},
  lumiere = {force = 2.2, scintille = 0.35},
  sprites = {
    {tex = T.lueur, taux = 40, vie = {0.3, 0.6}, taille = {4, 6.5}, tailleFin = {5, 7.5}, alpha = 140, couleur = {c(255, 110, 20), c(255, 150, 40)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5},
    -- flammes dorées enracinées dans la lame
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 48, tauxVitesse = 0.1, vie = {0.45, 0.75}, taille = {3.5, 5}, tailleFin = {4.5, 6}, alpha = 255, couleur = {c(255, 150, 30), c(255, 120, 20), c(255, 175, 50)}, vel = Vector(0, 0, 12), velAlea = 1.5, herite = 0.04, lie = 0.85, decaleHaut = 0.25, rayon = {0, 0.4}, de = 0.08, a = 1, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(255, 236, 160), alpha = 0.85}}},
    -- plumes de feu qui s'envolent en tournoyant
    {tex = T.plume, orient = "libre", culbute = 110, taux = 5, tauxVitesse = 0.03, vie = {2.0, 3.0}, taille = {5.5, 7.5}, aspect = 0.62, alpha = 255, couleur = {c(255, 190, 70), c(255, 140, 40), c(255, 210, 110)}, couleurFin = {c(200, 30, 10)}, orbite = {0.7, 1.1}, rayon = {2.5, 6}, vRayon = {0.3, 0.9}, vF = {-0.05, 0.05}, gravite = Vector(0, 0, 5), de = 0.05, a = 1, entree = 0.1, sortie = 0.7,
      passes = {{tex = T.lueur, couleur = c(255, 90, 20), alpha = 0.55, echelle = 1.4}, {tex = T.plume}, {tex = T.plume, couleur = c(255, 236, 170), alpha = 0.45, echelle = 0.7}}},
    -- grandes plumes en éventail, comme deux ailes qui s'ouvrent (rafales)
    {tex = T.plume, orient = "radial", ancre = true, taux = 0, vie = {0.8, 1.1}, taille = {0, 0}, tailleFin = {9, 12}, courbeTaille = 0.35, aspect = 0.45, alpha = 230, couleur = {c(255, 170, 60), c(255, 120, 30)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.2, a = 0.9, entree = 0.05, sortie = 0.5},
    {tex = T.braise, orient = "vitesse", etire = 0.012, taux = 26, tauxVitesse = 0.06, vie = {0.8, 1.5}, taille = {0.35, 0.6}, alpha = 255, couleur = {c(255, 230, 140), c(255, 190, 90)}, couleurFin = {c(255, 70, 10)}, vel = Vector(0, 0, 30), velAlea = 14, gravite = Vector(0, 0, 12), frein = 0.9, herite = 0.12, de = 0.1, a = 1, entree = 0.05, sortie = 0.55},
  },
  rafales = {{tous = {2.2, 3.0}, de = 0.35, a = 0.75, ecart = 0.3, couches = {[4] = 7}, flash = 1.5}},
  ruban = {couleur = c(255, 140, 40), coeur = c(255, 235, 170), duree = 0.15, seuil = 100},
}

L.kitsune = {
  nom = "Feux de renard", famille = "legende", c1 = c(110, 120, 255), c2 = c(225, 232, 255), fond = c(4, 4, 20),
  lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.25},
  lumiere = {force = 1.9, scintille = 0.3},
  orbes = {n = 3, de = 0.25, a = 0.95, rayon = 5.5, vitesse = 1.8, taille = 2.8, couleurBoule = c(120, 140, 255)},
  sprites = {
    {tex = T.lueur, taux = 30, vie = {0.4, 0.8}, taille = {5, 7}, alpha = 90, couleur = {c(70, 80, 255), c(110, 70, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- les feux follets du renard : flammes bleu-violet qui jaillissent des boules et traînent derrière
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.006, source = "orbes", taux = 90, vie = {0.4, 0.65}, taille = {4.2, 5.6}, tailleFin = {2, 3}, alpha = 255, couleur = {c(90, 120, 255), c(140, 100, 255), c(80, 160, 255)}, vel = Vector(0, 0, 9), velAlea = 2.5, dispersion = 0.4, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.flamme, couleur = c(70, 60, 255), echelle = 1.15, alpha = 0.5}, {tex = T.coeur, couleur = c(200, 215, 255), alpha = 0.8}}},
    -- petites flammes froides sur la lame
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 56, tauxVitesse = 0.08, vie = {0.4, 0.6}, taille = {3.4, 4.8}, tailleFin = {4, 5.6}, alpha = 255, couleur = {c(90, 110, 255), c(120, 90, 255)}, vel = Vector(0, 0, 7), lie = 0.9, decaleHaut = 0.26, rayon = {0, 0.3}, de = 0.06, a = 1, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(190, 205, 255), alpha = 0.8}}},
    {tex = T.etoile, taux = 16, vie = {0.3, 0.7}, taille = {0.6, 1.3}, alpha = 230, couleur = {c(200, 210, 255)}, rayon = {0.5, 6}, clignote = 3, clignoteMin = 0.15, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(110, 120, 255), coeur = c(230, 235, 255), duree = 0.15, seuil = 100},
}

L.dragon = {
  nom = "Esprit du dragon", famille = "legende", c1 = c(60, 230, 150), c2 = c(220, 255, 236), fond = c(2, 14, 10),
  lueur = {largeur = 6, alpha = 60, coeur = 1.3, pulse = 0.15},
  lumiere = {force = 1.6, scintille = 0.1},
  -- le corps du dragon : une bande d'écailles qui s'enroule autour de la lame et défile
  helice = {n = 1, tours = 1.5, vitesse = 1.3, rayon = 4.6, fixe = true, tex = T.ecailles, texLargeur = 2.2, repete = 2.8, defile = 2.2, texCouleur = c(110, 255, 185), halo = 95, largeur = 1, couleurs = {c(60, 230, 150)}},
  -- la perle que le dragon poursuit
  orbes = {n = 1, de = 0.5, a = 0.5, rayon = 7, vitesse = 1.3, taille = 1.5, couleurBoule = c(210, 255, 230)},
  sprites = {
    {tex = T.lueur, taux = 22, vie = {0.5, 0.9}, taille = {5, 7}, alpha = 70, couleur = {c(40, 200, 120)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- nuages de jade qui tournent avec lui
    {tex = T.fumee, grille = 8, anim = true, taux = 8, vie = {1.6, 2.4}, taille = {4, 6}, tailleFin = {9, 12}, alpha = 120, couleur = {c(40, 160, 110), c(60, 190, 140)}, orbite = {0.8, 1.2}, sens = 1, rayon = {2, 5.5}, vF = {-0.03, 0.03}, de = 0.05, a = 1, rot = 15, entree = 0, sortie = 1},
    {tex = T.etoile, taux = 18, vie = {0.3, 0.8}, taille = {0.6, 1.4}, alpha = 230, couleur = {c(200, 255, 225), c(255, 240, 180)}, orbite = {1.3, 1.6}, sens = 1, rayon = {3.5, 6}, clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(60, 230, 150), coeur = c(225, 255, 240), duree = 0.15, seuil = 100},
}

L.grues = {
  nom = "Mille grues", famille = "legende", c1 = c(255, 170, 200), c2 = c(255, 242, 246), fond = c(14, 8, 16),
  lueur = {largeur = 6, alpha = 55, coeur = 1.2, pulse = 0.12},
  lumiere = {force = 1.4, scintille = 0.08},
  sprites = {
    {tex = T.lueur, taux = 18, vie = {0.5, 0.9}, taille = {5, 8}, alpha = 60, couleur = {c(255, 150, 190)}, rayon = {0, 0.5}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
    -- les grues en papier plié qui s'envolent en spirale
    {tex = T.grue, grille = 4, boucle = 8, px = 256, orient = "ecran", add = false, trier = true, taux = 3.2, tauxVitesse = 0.02, vie = {3.0, 4.2}, taille = {7, 9.5}, alpha = 255,
      couleur = {c(255, 255, 255), c(255, 214, 226), c(255, 232, 238), c(255, 196, 214)}, orbite = {0.8, 1.2}, rayon = {4, 8}, vRayon = {0.2, 0.8}, vF = {-0.05, 0.05}, vel = Vector(0, 0, 4), de = 0.05, a = 1, entree = 0.15, sortie = 0.8,
      passes = {{tex = T.lueur, pleine = true, add = true, couleur = c(255, 140, 180), alpha = 0.3, echelle = 1.2}, {tex = T.grue}}},
    -- petits carrés de papier et pétales qui tombent
    {tex = T.petale, orient = "libre", culbute = 180, add = false, trier = true, taux = 6, vie = {1.8, 2.6}, taille = {1.2, 1.9}, alpha = 255, couleur = {c(255, 205, 220), c(255, 240, 245)}, vel = Vector(0, 0, 4), velAlea = 4, gravite = Vector(0, 0, -5), frein = 1, rayon = {1, 6}, de = 0.05, a = 1, entree = 0.1, sortie = 0.7},
    {tex = T.etoile, taux = 10, vie = {0.3, 0.6}, taille = {0.5, 1.1}, alpha = 220, couleur = {c(255, 220, 235)}, rayon = {0.5, 5}, clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(255, 170, 200), coeur = c(255, 245, 248), duree = 0.15, seuil = 100, force = 0.55},
}

------------------------------------------------------------------------
-- Saisons
------------------------------------------------------------------------
L.lanternes = {
  nom = "Lanternes du festival", famille = "saison", c1 = c(255, 150, 60), c2 = c(255, 232, 186), fond = c(10, 6, 22),
  lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.18},
  lumiere = {force = 1.8, scintille = 0.15},
  sprites = {
    {tex = T.lueur, taux = 24, vie = {0.5, 0.9}, taille = {5, 8}, alpha = 80, couleur = {c(255, 130, 40)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- les lanternes de papier qui s'élèvent doucement
    {tex = T.lanterne, orient = "droit", add = false, trier = true, taux = 2.2, vie = {3.0, 4.0}, taille = {5, 6.4}, aspect = 0.82, alpha = 255, couleur = {c(255, 255, 255), c(255, 236, 214)}, vel = Vector(0, 0, 3.2), velAlea = 0.8, frein = 0.15, rayon = {1.5, 4.5}, de = 0.08, a = 1, entree = 0.12, sortie = 0.85,
      passes = {{tex = T.lueur, add = true, couleur = c(255, 130, 40), alpha = 0.7, echelle = 2.6}, {tex = T.lanterne}}},
    -- étincelles chaudes qui montent
    {tex = T.etoile, taux = 22, vie = {0.8, 1.5}, taille = {0.5, 1.1}, alpha = 240, couleur = {c(255, 200, 110), c(255, 170, 70)}, vel = Vector(0, 0, 10), velAlea = 3, frein = 0.5, rayon = {0.5, 5}, clignote = 4, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.1, sortie = 0.6},
  },
  ruban = {couleur = c(255, 150, 60), coeur = c(255, 238, 200), duree = 0.15, seuil = 100},
}

L.glycine = {
  nom = "Pluie de glycine", famille = "saison", c1 = c(180, 130, 255), c2 = c(242, 230, 255), fond = c(10, 8, 20),
  lueur = {largeur = 6, alpha = 60, coeur = 1.2, pulse = 0.12},
  lumiere = {force = 1.5, scintille = 0.08},
  sprites = {
    {tex = T.lueur, taux = 20, vie = {0.5, 0.9}, taille = {5, 8}, alpha = 70, couleur = {c(160, 100, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- grappes de glycine qui poussent et pendent sous la lame
    {tex = T.glycine, orient = "droit", add = false, trier = true, taux = 5, vie = {2.4, 3.2}, taille = {0, 0}, tailleFin = {10, 13}, courbeTaille = 0.25, aspect = 0.7, alpha = 255, couleur = {c(255, 255, 255), c(235, 225, 255)}, lie = 1, rayon = {0, 0.4}, de = 0.1, a = 0.95, entree = 0.05, sortie = 0.75},
    -- pétales qui tombent en tournoyant
    {tex = T.petale, orient = "libre", culbute = 190, add = false, trier = true, taux = 16, vie = {1.8, 2.8}, taille = {1.1, 1.8}, alpha = 255, couleur = {c(200, 160, 255), c(225, 200, 255), c(170, 130, 245)}, vel = Vector(0, 0, -2), velAlea = 3, gravite = Vector(0, 0, -6), frein = 1.2, rayon = {0.5, 5}, de = 0.05, a = 1, entree = 0.1, sortie = 0.7},
    {tex = T.petaleB, orient = "libre", culbute = 200, add = false, trier = true, taux = 10, vie = {1.8, 2.8}, taille = {1.0, 1.6}, alpha = 255, couleur = {c(240, 225, 255), c(190, 150, 255)}, vel = Vector(0, 0, -2), velAlea = 3, gravite = Vector(0, 0, -6), frein = 1.2, rayon = {0.5, 5}, de = 0.05, a = 1, entree = 0.1, sortie = 0.7},
  },
  ruban = {couleur = c(180, 130, 255), coeur = c(245, 235, 255), duree = 0.15, seuil = 100, force = 0.55},
}

L.lotus = {
  nom = "Lotus sacré", famille = "saison", c1 = c(255, 190, 110), c2 = c(255, 246, 222), fond = c(10, 6, 14),
  lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.15},
  lumiere = {force = 1.8, scintille = 0.1},
  sprites = {
    {tex = T.lueur, taux = 22, vie = {0.5, 0.9}, taille = {5, 8}, alpha = 80, couleur = {c(255, 170, 80)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- rayons de lumière dorée derrière
    {tex = T.rayon, orient = "radial", ancre = true, taux = 8, vie = {0.6, 1.0}, taille = {6, 9}, tailleFin = {11, 16}, courbeTaille = 0.5, aspect = 0.3, alpha = 120, couleur = {c(255, 220, 150), c(255, 240, 200)}, orbite = 0, rayon = {0, 0.2}, de = 0.08, a = 1, entree = 0.25, sortie = 0.45},
    -- les lotus qui éclosent sur la lame
    {tex = T.lotus, orient = "droit", ancre = true, add = false, trier = true, taux = 2.2, vie = {2.6, 3.6}, taille = {0, 0}, tailleFin = {9, 12}, courbeTaille = 0.25, alpha = 255, couleur = {c(255, 255, 255), c(255, 236, 240)}, lie = 1, rayon = {0, 0.3}, de = 0.15, a = 0.95, entree = 0.05, sortie = 0.75,
      passes = {{tex = T.lueur, add = true, couleur = c(255, 170, 90), alpha = 0.55, echelle = 1.5}, {tex = T.lotus}}},
    -- poussière d'or qui monte
    {tex = T.etoile, taux = 18, vie = {0.8, 1.4}, taille = {0.5, 1.2}, alpha = 240, couleur = {c(255, 220, 140), c(255, 245, 210)}, vel = Vector(0, 0, 7), velAlea = 2, frein = 0.5, rayon = {0.3, 5}, clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.15, sortie = 0.6},
  },
  ruban = {couleur = c(255, 190, 110), coeur = c(255, 248, 230), duree = 0.15, seuil = 100},
}

------------------------------------------------------------------------
-- Styles
------------------------------------------------------------------------
L.arcanes = {
  nom = "Cercles arcaniques", famille = "style", c1 = c(130, 100, 255), c2 = c(226, 218, 255), fond = c(6, 4, 18),
  lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.2},
  lumiere = {force = 1.8, scintille = 0.15},
  sprites = {
    {tex = T.lueur, taux = 26, vie = {0.5, 0.9}, taille = {5, 7}, alpha = 80, couleur = {c(110, 80, 255), c(80, 120, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- cercles magiques qui s'ouvrent autour de la lame et tournent
    {tex = T.cercle, orient = "axe", taux = 1.5, vie = {2.2, 3.0}, taille = {0, 0}, tailleFin = {12, 15}, courbeTaille = 0.18, alpha = 220, couleur = {c(150, 120, 255), c(100, 170, 255)}, tourne = {35, 60}, sensAlea = true, lie = 1, de = 0.15, a = 0.9, entree = 0.1, sortie = 0.65},
    -- glyphes qui flottent autour
    {tex = T.kanji, grille = 4, cases = true, px = 256, taux = 6, vie = {1.2, 2.0}, taille = {1.6, 2.4}, alpha = 230, couleur = {c(190, 170, 255), c(150, 200, 255)}, orbite = {0.9, 1.4}, rayon = {4, 7}, vF = {-0.04, 0.04}, de = 0.08, a = 1, entree = 0.2, sortie = 0.6},
    {tex = T.etoile, taux = 16, vie = {0.3, 0.7}, taille = {0.6, 1.3}, alpha = 230, couleur = {c(220, 210, 255)}, rayon = {0.5, 6}, clignote = 4, clignoteMin = 0.15, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(130, 100, 255), coeur = c(235, 230, 255), duree = 0.15, seuil = 100},
}

L.etoiles_filantes = {
  nom = "Pluie d'étoiles", famille = "style", c1 = c(120, 170, 255), c2 = c(242, 246, 255), fond = c(2, 4, 16),
  lueur = {largeur = 6, alpha = 60, coeur = 1.4, pulse = 0.15},
  lumiere = {force = 1.5, scintille = 0.15},
  sprites = {
    {tex = T.lueur, taux = 20, vie = {0.5, 0.9}, taille = {5, 7}, alpha = 70, couleur = {c(70, 120, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- étoiles filantes qui traversent la scène en diagonale
    {tex = T.comete, orient = "vitesse", etire = 0.02, aspect = 0.32, taux = 12, vie = {0.5, 0.8}, taille = {4.5, 6.5}, alpha = 255,
      passes = {{tex = T.comete, couleur = c(110, 160, 255), alpha = 0.55, echelle = 1.5}, {tex = T.comete}}, couleur = {c(255, 255, 255), c(200, 220, 255), c(255, 230, 180)}, vel = Vector(-34, 10, -26), velAlea = 5, rayon = {3, 12}, decaleHaut = 2.5, de = -0.1, a = 1.1, entree = 0, sortie = 0.45},
    -- poussière d'étoiles en spirale serrée et étoiles qui scintillent
    {tex = T.lueur, taux = 220, vie = {0.9, 1.6}, taille = {0.2, 0.38}, alpha = 255, couleur = {c(255, 255, 255), c(200, 220, 255), c(255, 225, 190)}, orbite = {2.2, 3.4}, sens = -1, rayon = {1.5, 5}, vRayon = {-0.3, 0.3}, vF = {-0.05, 0.05}, de = 0.05, a = 1, entree = 0.2, sortie = 0.7},
    {tex = T.etoile, taux = 22, vie = {1.0, 2.0}, taille = {0.8, 2.0}, alpha = 255, couleur = {c(255, 255, 255), c(210, 225, 255), c(255, 236, 200)}, velAlea = 0.6, rayon = {0, 8}, clignote = 1.4, clignoteMin = 0.15, de = 0.02, a = 1.05, entree = 0.2, sortie = 0.7},
  },
  ruban = {couleur = c(120, 170, 255), coeur = c(245, 248, 255), duree = 0.15, seuil = 100},
}

L.abysses = {
  nom = "Abysses", famille = "style", c1 = c(40, 220, 255), c2 = c(210, 255, 255), fond = c(0, 6, 18),
  lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.2},
  lumiere = {force = 1.7, scintille = 0.2},
  sprites = {
    {tex = T.lueur, taux = 26, vie = {0.5, 0.9}, taille = {5, 7}, alpha = 90, couleur = {c(20, 160, 255), c(40, 220, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- méduses lumineuses qui montent en pulsant
    {tex = T.meduse, grille = 4, boucle = 5, px = 256, orient = "droit", taux = 2.2, vie = {3.2, 4.2}, taille = {6, 8}, alpha = 255, couleur = {c(60, 200, 255), c(140, 110, 255), c(70, 255, 220)}, vel = Vector(0, 0, 1.6), velAlea = 0.5, frein = 0.1, orbite = {0.25, 0.45}, rayon = {2, 4.5}, de = 0.08, a = 1, entree = 0.15, sortie = 0.8,
      passes = {{tex = T.lueur, pleine = true, couleur = c(20, 110, 255), alpha = 0.3, echelle = 1.3}, {tex = T.meduse}}},
    -- plancton qui dérive et scintille
    {tex = T.lueur, taux = 120, vie = {1.2, 2.2}, taille = {0.22, 0.45}, alpha = 255, couleur = {c(120, 255, 255), c(80, 200, 255), c(180, 160, 255)}, orbite = {0.4, 0.8}, rayon = {1, 7}, vRayon = {-0.3, 0.3}, vF = {-0.03, 0.03}, clignote = 2, clignoteMin = 0.3, de = 0.05, a = 1, entree = 0.2, sortie = 0.7},
    {tex = T.bulle, taux = 6, vie = {1.4, 2.2}, taille = {0.4, 1.0}, alpha = 200, couleur = {c(170, 235, 255)}, vel = Vector(0, 0, 10), velAlea = 2, frein = 0.3, rayon = {0.5, 5}, de = 0.05, a = 1, entree = 0.1, sortie = 0.6},
  },
  ruban = {couleur = c(40, 220, 255), coeur = c(215, 255, 255), duree = 0.15, seuil = 100},
}

L.trou_noir = {
  nom = "Horizon noir", famille = "style", c1 = c(170, 90, 255), c2 = c(255, 222, 180), fond = c(2, 0, 6),
  lueur = {largeur = 5, alpha = 50, coeur = 1.2, pulse = 0.2},
  lumiere = {force = 1.5, scintille = 0.2},
  eclairs = {n = 2, branches = 2, freq = 9, amp = 1.0, sombre = true, couleur = c(170, 90, 255)},
  sprites = {
    -- le cœur de vide : une ombre qui avale la lumière le long de la lame
    {tex = T.lueur, add = false, taux = 40, vie = {0.4, 0.7}, taille = {4.6, 6.2}, alpha = 250, couleur = {c(0, 0, 0)}, rayon = {0, 0.3}, lie = 1, de = 0.08, a = 1, entree = 0.2, sortie = 0.5},
    -- disque d'accrétion : anneaux qui se resserrent sur la lame
    {tex = T.anneau, orient = "axe", taux = 3.2, vie = {1.2, 1.7}, taille = {15, 18}, tailleFin = {2, 3}, courbeTaille = 0.7, alpha = 230, couleur = {c(255, 170, 80), c(190, 100, 255), c(255, 120, 200)}, lie = 1, de = 0.12, a = 0.95, entree = 0.15, sortie = 0.8},
    -- matière aspirée en spirale
    {tex = T.lueur, taux = 260, vie = {0.8, 1.3}, taille = {0.22, 0.42}, alpha = 255, couleur = {c(255, 210, 150), c(255, 150, 80), c(200, 140, 255)}, orbite = {3.5, 5}, sens = 1, rayon = {4, 8}, vRayon = {-5, -3}, vF = {-0.03, 0.03}, de = 0.05, a = 1, entree = 0.2, sortie = 0.7},
    {tex = T.etoile, taux = 10, vie = {0.3, 0.6}, taille = {0.6, 1.2}, alpha = 220, couleur = {c(255, 225, 190)}, rayon = {2, 8}, clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(140, 70, 220), coeur = c(255, 225, 190), duree = 0.15, seuil = 100},
}

L.solaire = {
  nom = "Éruption solaire", famille = "style", c1 = c(255, 150, 40), c2 = c(255, 242, 205), fond = c(12, 4, 0),
  lueur = {largeur = 7, alpha = 90, coeur = 1.7, pulse = 0.3},
  lumiere = {force = 2.3, scintille = 0.3},
  sprites = {
    -- couronne et plasma qui bouillonne sur la lame
    {tex = T.lueur, taux = 40, vie = {0.4, 0.7}, taille = {5, 8}, alpha = 120, couleur = {c(255, 120, 20), c(255, 170, 50)}, rayon = {0, 0.5}, lie = 1, de = 0.05, a = 1, entree = 0.3, sortie = 0.6},
    {tex = T.fumee, grille = 8, anim = true, taux = 40, vie = {0.5, 0.9}, taille = {3.4, 4.6}, tailleFin = {6, 8}, alpha = 235, couleur = {c(255, 140, 30), c(255, 100, 20), c(255, 190, 70)}, rayon = {0, 0.4}, lie = 0.9, de = 0.06, a = 1, rot = 60, entree = 0, sortie = 1},
    -- protubérances : arches de plasma qui jaillissent de la lame
    {tex = T.arcSolaire, orient = "radial", ancre = true, taux = 6, vie = {0.9, 1.4}, taille = {0, 0}, tailleFin = {10, 14}, courbeTaille = 0.4, aspect = 0.75, alpha = 255, couleur = {c(255, 180, 70), c(255, 130, 40), c(255, 210, 120)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.1, a = 0.95, entree = 0.1, sortie = 0.5},
    {tex = T.braise, orient = "vitesse", etire = 0.012, taux = 30, tauxVitesse = 0.06, vie = {0.5, 1.0}, taille = {0.35, 0.6}, alpha = 255, couleur = {c(255, 240, 180), c(255, 200, 100)}, couleurFin = {c(255, 80, 10)}, vel = Vector(0, 0, 12), velAlea = 26, frein = 0.8, herite = 0.1, de = 0.1, a = 1, entree = 0.05, sortie = 0.55},
  },
  ruban = {couleur = c(255, 150, 40), coeur = c(255, 245, 210), duree = 0.15, seuil = 100},
}

L.jade = {
  nom = "Volutes de jade", famille = "style", c1 = c(80, 230, 170), c2 = c(232, 255, 242), fond = c(2, 12, 10),
  lueur = {largeur = 6, alpha = 60, coeur = 1.3, pulse = 0.12},
  lumiere = {force = 1.5, scintille = 0.08},
  sprites = {
    {tex = T.lueur, taux = 20, vie = {0.5, 0.9}, taille = {5, 7}, alpha = 70, couleur = {c(40, 200, 140)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- volutes de fumée de jade qui s'enroulent en montant
    {tex = T.volute, taux = 10, vie = {1.4, 2.0}, taille = {4, 5.5}, tailleFin = {9, 12}, alpha = 200, couleur = {c(60, 220, 150), c(120, 255, 200), c(40, 190, 130)}, vel = Vector(0, 0, 2.4), velAlea = 0.8, frein = 0.6, tourne = {25, 45}, sensAlea = true, rayon = {0.2, 1.5}, lie = 0.6, de = 0.08, a = 1, entree = 0.15, sortie = 0.7},
    -- paillettes d'or qui flottent
    {tex = T.paillette, taux = 14, vie = {1.0, 1.8}, taille = {0.6, 1.2}, alpha = 240, couleur = {c(255, 215, 120), c(255, 235, 170)}, vel = Vector(0, 0, 3), velAlea = 2, frein = 0.6, rayon = {0.5, 5}, clignote = 2.5, clignoteMin = 0.3, de = 0.05, a = 1, entree = 0.15, sortie = 0.6},
  },
  ruban = {couleur = c(80, 230, 170), coeur = c(235, 255, 245), duree = 0.15, seuil = 100, force = 0.55},
}

------------------------------------------------------------------------
-- Arts ninja
------------------------------------------------------------------------
L.chaines = {
  nom = "Chaînes de chakra", famille = "ninja", c1 = c(255, 200, 80), c2 = c(255, 246, 214), fond = c(12, 8, 2),
  lueur = {largeur = 6, alpha = 80, coeur = 1.5, pulse = 0.2},
  lumiere = {force = 1.9, scintille = 0.15},
  -- deux chaînes dorées qui s'enroulent et glissent le long de la lame
  helice = {n = 2, tours = 1.25, vitesse = 1.5, rayon = 4.6, fixe = true, tex = T.chaine, texLargeur = 1.9, repete = 2.4, defile = 2.0, texCouleur = c(255, 220, 130), halo = 85, largeur = 1, couleurs = {c(255, 190, 70)}},
  sprites = {
    {tex = T.lueur, taux = 28, vie = {0.5, 0.9}, taille = {5, 7}, alpha = 90, couleur = {c(255, 180, 50)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- sceaux qui s'allument le long de la lame
    {tex = T.kanji, grille = 4, cases = true, px = 256, taux = 5, vie = {0.9, 1.4}, taille = {1.6, 2.2}, alpha = 240, couleur = {c(255, 220, 140)}, rayon = {0.8, 1.6}, lie = 1, de = 0.1, a = 1, entree = 0.15, sortie = 0.5},
    {tex = T.etoile, taux = 14, vie = {0.3, 0.6}, taille = {0.6, 1.2}, alpha = 230, couleur = {c(255, 235, 180)}, rayon = {1, 5}, clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(255, 200, 80), coeur = c(255, 248, 225), duree = 0.15, seuil = 100},
}

L.ombres = {
  nom = "Ombres de Nara", famille = "ninja", c1 = c(150, 100, 255), c2 = c(225, 210, 255), fond = c(74, 66, 84),
  lueur = {largeur = 5, alpha = 50, coeur = 1.1, pulse = 0.15},
  lumiere = {force = 1.2, scintille = 0.1},
  sprites = {
    {tex = T.lueur, taux = 16, vie = {0.5, 0.9}, taille = {6, 8}, alpha = 60, couleur = {c(120, 70, 255)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- fumée d'ombre collée à la lame : cœur noir, liseré violet (flamme par flamme)
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, entrelace = true, taux = 40, vie = {0.9, 1.4}, taille = {5, 7}, tailleFin = {11, 14}, alpha = 240, couleur = {c(10, 6, 18), c(16, 10, 26)}, vel = Vector(0, 0, 3), velAlea = 1.2, frein = 0.8, rayon = {0, 0.6}, lie = 0.85, de = 0.06, a = 1, rot = 25, entree = 0, sortie = 1,
      passes = {{tex = T.fumee, add = true, couleur = c(140, 90, 255), alpha = 0.55, echelle = 1.18}, {tex = T.fumee, add = false}}},
    -- l'ombre qui rampe le long de la lame vers la pointe
    {tex = T.trait, orient = "vitesse", etire = 0.012, aspect = 0.55, add = false, trier = true, taux = 22, vie = {0.5, 0.8}, taille = {2.2, 3.2}, alpha = 240, couleur = {c(8, 4, 14)}, axial = {14, 24}, lie = 1, rayon = {0.3, 1.2}, de = 0.05, a = 0.9, entree = 0.15, sortie = 0.5,
      passes = {{tex = T.trait, add = true, couleur = c(150, 100, 255), alpha = 0.5, echelle = 1.3}, {tex = T.trait, add = false}}},
    {tex = T.etoile, taux = 8, vie = {0.3, 0.6}, taille = {0.6, 1.2}, alpha = 220, couleur = {c(200, 170, 255)}, rayon = {0.5, 4}, clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {sombre = true, couleur = c(16, 10, 26), coeur = c(170, 130, 255), duree = 0.16, seuil = 100},
}

------------------------------------------------------------------------
-- Noël (07/12/2026) : exclusif au calendrier de l'Avent, jamais vendu.
------------------------------------------------------------------------
L.noel = {
  nom = "Lame de Noël", famille = "noel", c1 = c(225, 40, 50), c2 = c(255, 240, 220), fond = c(26, 4, 6),
  lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.18},
  lumiere = {force = 1.6, scintille = 0.15},
  -- sucre d'orge : deux brins rouge et blanc qui s'enroulent et glissent le long de la lame
  helice = {n = 2, tours = 2.2, vitesse = 1.6, rayon = 3.6, fixe = true, tex = T.volute, texLargeur = 2.6, repete = 2.2, defile = 2.0, halo = 130, largeur = 1, couleurs = {c(225, 30, 42), c(255, 250, 246)}},
  sprites = {
    -- lueur rouge et or collée à la lame
    {tex = T.lueur, taux = 26, vie = {0.5, 0.9}, taille = {6, 9}, alpha = 125, couleur = {c(230, 40, 50), c(255, 190, 80)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- flocons qui se détachent de la lame et tombent
    {tex = T.flocon, orient = "libre", culbute = 60, taux = 9, tauxVitesse = 0.03, vie = {1.2, 1.8}, taille = {1.8, 2.6}, alpha = 245, couleur = {c(236, 246, 255)}, rayon = {0.5, 2}, gravite = Vector(0, 0, -10), velAlea = 3, de = 0.1, a = 1, entree = 0.1, sortie = 0.7},
    -- étincelles dorées
    {tex = T.etoile, taux = 18, vie = {0.3, 0.6}, taille = {1.2, 2.0}, alpha = 250, couleur = {c(255, 220, 130)}, rayon = {1, 4}, clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.2, sortie = 0.5},
  },
  ruban = {couleur = c(225, 40, 50), coeur = c(255, 250, 246), duree = 0.15, seuil = 100},
  -- v2 (07/12/2026, comme l'aura : de VRAIS modèles de l'article 10 au lieu de sprites) : boules rouges brillantes
  -- et boules dorées pailletées qui tournent autour de la lame, étoile dorée au bout de la pointe
  modeles = {
    {mdl = "models/slayn/arkaia/arkaia_noel_ornements/arkaia_noel_ornements.mdl", skin = 0, n = 2, taille = 4.2, rayon = 4.4, hauteur = {0.25, 0.7}, vitesse = 2.4, tourne = 90, lueur = Color(255, 50, 50, 110)},
    {mdl = "models/slayn/arkaia/arkaia_noel_boule_5/arkaia_noel_boule_5.mdl", skin = 1, sous = {[0] = "slayn/arkaia/arkaia_noel_decoupes/gold_star", [1] = "slayn/arkaia/arkaia_noel_decoupes/gold_star"}, n = 2, taille = 4, rayon = 4.4, hauteur = {0.45, 0.9}, vitesse = 2.4, phase = 1.57, tourne = -80, lueur = Color(255, 190, 70, 110)},
    {mdl = "models/slayn/arkaia/arkaia_noel_etoile_doree/arkaia_noel_etoile_doree.mdl", zone = "tete", decale = 4, taille = 8.5, face = true, balance = 8, lueur = Color(255, 200, 80, 190), lueurTaille = 9},
  },
}

end
if ARK_CATALYSEURS and ARK_CATALYSEURS.T then ARK_CATALYSEURS_V5(ARK_CATALYSEURS) end

