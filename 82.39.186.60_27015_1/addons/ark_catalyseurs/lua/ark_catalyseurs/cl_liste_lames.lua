-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_liste_lames.lua
-- CATALYSEURS v3 (12/11/2026) : 29 catalyseurs de plus, ajoutés à ARK_CATALYSEURS.Liste.
-- Familles : natures, kekkei genkai, arts ninja, saisons, styles (le champ « famille » sert à la vitrine).
-- Même format que cl_ark_catalyseurs.lua (voir le commentaire au-dessus de C.Liste).
-- L'ordre de chargement des fichiers autorun ne compte pas : le moteur appelle aussi ARK_CATALYSEURS_LAMES s'il passe après.
function ARK_CATALYSEURS_LAMES(C)
local T = C.T
local L = C.Liste
local function c(r, g, b) return Color(r, g, b) end

------------------------------------------------------------------------
-- Natures
------------------------------------------------------------------------
L.flamme_bleue = {
  nom = "Flamme bleue", c1 = c(60, 140, 255), c2 = c(215, 238, 255), fond = c(3, 10, 30),
  lueur = {largeur = 8, alpha = 75, coeur = 1.5, pulse = 0.2},
  lumiere = {force = 2.1, scintille = 0.35},
  sprites = {
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 4, tauxVitesse = 0.02, vie = {1.1, 1.6}, taille = {6, 8}, tailleFin = {12, 16}, alpha = 50, couleur = {c(22, 30, 52), c(18, 24, 44)}, vel = Vector(0, 0, 18), velAlea = 3, frein = 0.7, decaleHaut = 0.9, de = 0.2, a = 1, rot = 20, entree = 0, sortie = 1},
    -- halo bleu qui soude les flammes à la lame
    {tex = T.lueur, taux = 50, vie = {0.3, 0.6}, taille = {4, 6.5}, tailleFin = {5, 7.5}, alpha = 150, couleur = {c(30, 90, 255), c(40, 120, 255)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5},
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 58, tauxVitesse = 0.12, vie = {0.5, 0.8}, taille = {5, 7}, tailleFin = {6.4, 8.6}, alpha = 255, couleur = {c(25, 80, 255), c(40, 100, 255), c(20, 70, 245)}, vel = Vector(0, 0, 12), velAlea = 1.5, herite = 0.04, lie = 0.85, decaleHaut = 0.3, rayon = {0, 0.5}, de = 0.08, a = 1, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.flamme, couleur = c(20, 60, 255), echelle = 1.12, alpha = 0.6}, {tex = T.coeur, couleur = c(110, 195, 255), alpha = 0.75}}},
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 90, tauxVitesse = 0.06, vie = {0.32, 0.5}, taille = {2.2, 3.2}, tailleFin = {2.6, 3.8}, alpha = 255, couleur = {c(60, 140, 255), c(50, 120, 255)}, vel = Vector(0, 0, 6), lie = 0.95, decaleHaut = 0.26, rayon = {0, 0.3}, de = 0.06, a = 1, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(170, 225, 255), alpha = 0.85}}},
    {tex = T.braise, orient = "vitesse", etire = 0.01, taux = 20, tauxVitesse = 0.06, vie = {0.7, 1.4}, taille = {0.3, 0.55}, alpha = 255, couleur = {c(200, 235, 255), c(150, 210, 255)}, couleurFin = {c(30, 80, 255)}, vel = Vector(0, 0, 26), velAlea = 14, gravite = Vector(0, 0, 14), frein = 1.0, herite = 0.12, de = 0.15, a = 1, entree = 0.05, sortie = 0.55},
  },
  ruban = {couleur = c(60, 140, 255), coeur = c(230, 245, 255), duree = 0.13, seuil = 110},
}

L.cendres = {
  nom = "Cendres ardentes", c1 = c(255, 100, 35), c2 = c(255, 214, 160), fond = c(22, 12, 8),
  lueur = {largeur = 7, alpha = 95, coeur = 1.8, pulse = 0.25},
  lumiere = {force = 1.8, scintille = 0.35},
  sprites = {
    -- fumée grise qui monte
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 9, tauxVitesse = 0.04, vie = {1.4, 2.0}, taille = {5, 7}, tailleFin = {13, 18}, alpha = 170, couleur = {c(86, 80, 76), c(70, 66, 63)}, vel = Vector(0, 0, 16), velAlea = 3, frein = 0.6, decaleHaut = 0.5, de = 0.1, a = 1, rot = 18, entree = 0, sortie = 1},
    -- braises qui couvent sur la lame
    {tex = T.lueur, taux = 80, vie = {0.3, 0.7}, taille = {3, 5}, tailleFin = {3.5, 5.5}, alpha = 190, couleur = {c(255, 70, 15), c(255, 40, 8), c(255, 110, 30)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5, clignote = 1.6, clignoteMin = 0.45},
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 60, tauxVitesse = 0.05, vie = {0.3, 0.5}, taille = {2.2, 3.2}, tailleFin = {2.6, 3.8}, alpha = 230, couleur = {c(255, 80, 20), c(255, 60, 10)}, vel = Vector(0, 0, 5), lie = 0.95, decaleHaut = 0.28, rayon = {0, 0.3}, de = 0.06, a = 1, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(255, 200, 120), alpha = 0.8}}},
    -- cendres qui s'envolent en tournoyant, bords encore rouges
    {tex = T.paillette, orient = "libre", culbute = 240, add = false, trier = true, taux = 34, tauxVitesse = 0.1, vie = {1.8, 2.8}, taille = {0.9, 1.7}, alpha = 250, couleur = {c(128, 122, 116), c(100, 96, 92), c(150, 144, 138)}, vel = Vector(0, 0, 14), velAlea = 5, gravite = Vector(0, 0, 4), frein = 0.9, herite = 0.12, rayon = {0, 2.5}, de = 0.05, a = 1, entree = 0.05, sortie = 0.7,
      passes = {{tex = T.paillette, add = false}, {tex = T.paillette, add = true, couleur = c(255, 80, 20), alpha = 0.45}}},
    {tex = T.paillette, orient = "libre", culbute = 300, taux = 14, tauxVitesse = 0.04, vie = {1.0, 1.8}, taille = {0.5, 0.9}, alpha = 255, couleur = {c(255, 110, 30), c(255, 150, 60)}, couleurFin = {c(120, 20, 0)}, vel = Vector(0, 0, 18), velAlea = 5, frein = 0.9, herite = 0.12, rayon = {0, 2}, de = 0.05, a = 1, entree = 0.05, sortie = 0.6},
    {tex = T.braise, orient = "vitesse", etire = 0.012, taux = 50, tauxVitesse = 0.1, vie = {0.8, 1.6}, taille = {0.35, 0.65}, alpha = 255, couleur = {c(255, 190, 90), c(255, 150, 60)}, couleurFin = {c(255, 40, 5)}, vel = Vector(0, 0, 32), velAlea = 12, gravite = Vector(0, 0, 10), frein = 0.9, herite = 0.12, de = 0.05, a = 1, entree = 0.05, sortie = 0.55},
  },
  ruban = {couleur = c(255, 90, 30), coeur = c(255, 220, 170), duree = 0.14, seuil = 110},
}

L.foudre_noire = {
  nom = "Foudre noire", c1 = c(150, 60, 255), c2 = c(236, 216, 255), fond = c(12, 4, 22),
  lueur = {largeur = 6, alpha = 70, coeur = 1.3, pulse = 0.35},
  eclairs = {n = 6, freq = 26, amp = 1.3, branches = 3, sombre = true, couleur = c(165, 75, 255), decharge = {tous = {0.5, 1.0}, n = 5, portee = 22, duree = 0.16}},
  lumiere = {force = 2.0, scintille = 0.7},
  sprites = {
    -- voile noir qui avale la lumière autour de la lame
    {tex = T.lueur, add = false, taux = 50, vie = {0.25, 0.5}, taille = {4.5, 7}, alpha = 150, couleur = {c(0, 0, 0)}, rayon = {0, 0.4}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 4, tauxVitesse = 0.1, vie = {0.8, 1.3}, taille = {3, 5}, tailleFin = {9, 13}, alpha = 120, couleur = {c(8, 3, 14)}, vel = Vector(0, 0, 8), velAlea = 4, herite = 0.08, frein = 1.0, de = 0.2, a = 1, rot = 30, entree = 0, sortie = 1},
    {tex = T.braise, orient = "vitesse", etire = 0.014, taux = 34, tauxVitesse = 0.06, vie = {0.15, 0.35}, taille = {0.25, 0.45}, alpha = 255, couleur = {c(210, 160, 255), c(150, 80, 255)}, velAlea = 85, gravite = Vector(0, 0, -200), frein = 2, de = 0.1, a = 1, entree = 0, sortie = 0.4},
  },
  ruban = {couleur = c(8, 0, 16), coeur = c(170, 80, 255), duree = 0.14, seuil = 110, sombre = true},
}

L.bulles = {
  nom = "Bulles d'écume", c1 = c(90, 190, 255), c2 = c(236, 250, 255), fond = c(3, 14, 32),
  lueur = {largeur = 7, alpha = 80, coeur = 1.4, pulse = 0.15},
  lumiere = {force = 1.6, scintille = 0.1},
  sprites = {
    -- eau qui enveloppe la lame
    {tex = T.lueur, taux = 40, vie = {0.4, 0.7}, taille = {4, 6}, alpha = 110, couleur = {c(40, 140, 255), c(60, 170, 255)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5},
    -- grosses bulles irisées qui montent doucement
    {tex = T.bulle, taux = 10, tauxVitesse = 0.05, vie = {1.8, 2.8}, taille = {2.2, 4.2}, alpha = 255, couleur = {c(255, 255, 255)}, vel = Vector(0, 0, 6), velAlea = 2.5, herite = 0.12, frein = 1.0, rayon = {0.5, 3.5}, de = 0.05, a = 1, entree = 0.15, sortie = 0.82,
      passes = {{tex = T.bulle}, {tex = T.lueur, echelle = 0.9, couleur = c(30, 90, 170), alpha = 0.35}}},
    -- petites bulles qui tournent autour de la lame
    {tex = T.bulle, taux = 40, vie = {0.9, 1.6}, taille = {0.7, 1.3}, alpha = 255, couleur = {c(220, 245, 255)}, orbite = {2.5, 4}, sens = 1, rayon = {1.5, 3.5}, vF = {-0.06, 0.06}, vel = Vector(0, 0, 4), de = 0.05, a = 1, entree = 0.2, sortie = 0.75},
    -- bulles projetées pendant les coups
    {tex = T.bulle, taux = 0, tauxVitesse = 0.25, vie = {0.8, 1.4}, taille = {0.7, 1.6}, alpha = 255, couleur = {c(230, 250, 255)}, velAlea = 6, herite = 0.25, frein = 2.2, vel = Vector(0, 0, 5), de = 0.2, a = 1, entree = 0.05, sortie = 0.8},
    {tex = T.etoile, taux = 14, vie = {0.15, 0.4}, taille = {1, 2}, alpha = 240, couleur = {c(230, 250, 255)}, rayon = {0.3, 2.5}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
  },
  ruban = {couleur = c(90, 190, 255), coeur = c(240, 252, 255), duree = 0.15, seuil = 100, force = 0.65},
}

------------------------------------------------------------------------
-- Kekkei Genkai
------------------------------------------------------------------------
L.futton = {
  nom = "Vapeur bouillante", c1 = c(255, 140, 80), c2 = c(255, 238, 222), fond = c(26, 12, 8),
  lueur = {largeur = 8, alpha = 100, coeur = 1.8, pulse = 0.18},
  lumiere = {force = 1.8, scintille = 0.15},
  sprites = {
    -- vapeur : voiles doux et lumineux qui jaillissent et montent vite
    -- jets de vapeur lisses (lueur étirée)
    {tex = T.lueur, orient = "vitesse", etire = 0.018, taux = 70, tauxVitesse = 0.2, vie = {0.6, 1.0}, taille = {1.6, 2.4}, tailleFin = {5, 7.5}, alpha = 120, couleur = {c(235, 230, 225), c(220, 215, 210)}, vel = Vector(0, 0, 42), velAlea = 5, herite = 0.06, frein = 0.9, rayon = {0, 0.6}, de = 0.05, a = 1, entree = 0.1, sortie = 0.6},
    {tex = T.fumee, grille = 8, anim = true, taux = 10, tauxVitesse = 0.06, vie = {1.0, 1.6}, taille = {3, 4.5}, tailleFin = {14, 20}, courbeTaille = 0.55, alpha = 140, couleur = {c(72, 66, 62), c(84, 78, 72), c(64, 58, 54)}, vel = Vector(0, 0, 30), velAlea = 4, herite = 0.06, frein = 0.8, rayon = {0, 0.6}, de = 0.06, a = 1, rot = 30, entree = 0.05, sortie = 0.9},
    -- jets de vapeur chaude près de la lame (dessous orangé)
    {tex = T.fumee, grille = 8, anim = true, taux = 20, tauxVitesse = 0.06, vie = {0.4, 0.7}, taille = {1.5, 2.5}, tailleFin = {5, 7}, alpha = 255, couleur = {c(120, 60, 30), c(140, 75, 40)}, vel = Vector(0, 0, 26), velAlea = 3, rayon = {0, 0.4}, lie = 0.6, de = 0.06, a = 1, rot = 40, entree = 0, sortie = 1},
    -- chaleur sur la lame
    {tex = T.lueur, taux = 60, vie = {0.3, 0.6}, taille = {3, 5}, tailleFin = {4, 6}, alpha = 160, couleur = {c(255, 110, 50), c(255, 140, 70)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5},
    -- bulles qui bouillonnent sur le tranchant
    {tex = T.bulle, taux = 40, vie = {0.25, 0.5}, taille = {0.5, 1.0}, alpha = 230, couleur = {c(255, 190, 140)}, rayon = {0.2, 0.7}, lie = 1, vel = Vector(0, 0, 3), de = 0.06, a = 1, entree = 0.3, sortie = 0.7},
    {tex = T.goutte, orient = "vitesse", etire = 0.008, taux = 6, tauxVitesse = 0.12, vie = {0.5, 0.8}, taille = {0.5, 0.9}, alpha = 230, couleur = {c(255, 225, 200)}, gravite = Vector(0, 0, -220), velAlea = 8, herite = 0.3, de = 0.2, a = 1, entree = 0, sortie = 0.6},
  },
  ruban = {couleur = c(255, 150, 90), coeur = c(255, 245, 235), duree = 0.15, seuil = 100, force = 0.6},
}

L.jiton = {
  nom = "Sable de fer", c1 = c(120, 120, 255), c2 = c(225, 230, 255), fond = c(12, 12, 24),
  lueur = {largeur = 6, alpha = 60, coeur = 1.2, pulse = 0.12},
  helice = {n = 3, tours = 1.3, rayon = 4.2, vitesse = 2.4, largeur = 0.16, couleurs = {c(110, 110, 255), c(150, 100, 255), c(90, 140, 255)}},
  lumiere = {force = 1.5, scintille = 0.1},
  sprites = {
    -- champ magnétique : halo bleu-violet derrière le sable
    {tex = T.lueur, taux = 30, vie = {0.5, 0.9}, taille = {9, 13}, alpha = 85, couleur = {c(80, 70, 255), c(110, 80, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
    -- courants de sable de fer (grains noirs à reflet métallique)
    {tex = T.lueur, add = false, taux = 800, vie = {0.8, 1.4}, taille = {0.5, 0.85}, alpha = 255, couleur = {c(26, 26, 32), c(34, 34, 42), c(18, 18, 22)}, orbite = {3.5, 6}, sens = -1, rayon = {1.6, 5.4}, vRayon = {-0.6, 0.6}, vF = {-0.12, 0.12}, de = 0.04, a = 1, entree = 0.15, sortie = 0.7,
      passes = {{tex = T.lueur, add = false}, {tex = T.lueur, add = true, echelle = 0.5, couleur = c(140, 150, 220), alpha = 0.7}}},
    {tex = T.etoile, taux = 40, vie = {0.12, 0.3}, taille = {0.7, 1.5}, alpha = 255, couleur = {c(220, 228, 255), c(255, 255, 255)}, orbite = {3.5, 6}, sens = -1, rayon = {1.6, 4.5}, de = 0.08, a = 1, entree = 0.2, sortie = 0.4},
    -- pointes de fer qui sortent de la lame
    {tex = T.epine, orient = "radial", ancre = true, add = false, trier = true, entrelace = true, taux = 5, vie = {1.0, 1.6}, taille = {0, 0}, tailleFin = {5.5, 8}, courbeTaille = 0.3, aspect = 0.42, alpha = 255, couleur = {c(60, 62, 76), c(48, 50, 62)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.15, a = 1, entree = 0.05, sortie = 0.8,
      passes = {{tex = T.epine, add = false}, {tex = T.epine, add = true, alpha = 0.3, couleur = c(150, 160, 255)}}},
    -- poussière de fer arrachée pendant les coups
    {tex = T.lueur, add = false, taux = 0, tauxVitesse = 0.8, vie = {0.5, 1.0}, taille = {0.35, 0.6}, alpha = 250, couleur = {c(24, 24, 30)}, velAlea = 10, herite = 0.25, frein = 1.8, gravite = Vector(0, 0, -30), de = 0.2, a = 1, entree = 0, sortie = 0.6,
      passes = {{tex = T.lueur, add = false}, {tex = T.lueur, add = true, echelle = 0.55, couleur = c(120, 130, 190), alpha = 0.35}}},
  },
  ruban = {couleur = c(20, 20, 30), coeur = c(170, 160, 255), duree = 0.15, seuil = 100, sombre = true},
}

L.jinton = {
  nom = "Désintégration", c1 = c(225, 238, 255), c2 = c(255, 255, 255), fond = c(12, 14, 22),
  lueur = {largeur = 9, alpha = 120, coeur = 2.4, pulse = 0.35},
  lumiere = {force = 2.0, scintille = 0.3},
  sprites = {
    -- cubes de lumière qui tournent et grandissent autour de la lame
    {tex = T.carre, orient = "libre", culbute = 110, taux = 4, vie = {0.9, 1.3}, taille = {2, 3}, tailleFin = {7, 10}, courbeTaille = 0.5, alpha = 40, couleur = {c(200, 225, 255)}, lie = 1, rayon = {0, 0.5}, de = 0.15, a = 1, entree = 0.1, sortie = 0.45},
    {tex = T.cadre, orient = "libre", culbute = 110, taux = 7, vie = {0.9, 1.3}, taille = {2, 3}, tailleFin = {8, 12}, courbeTaille = 0.5, alpha = 255, couleur = {c(235, 245, 255), c(200, 225, 255)}, lie = 1, rayon = {0, 0.5}, de = 0.15, a = 1, entree = 0.1, sortie = 0.45},
    {tex = T.cadre, orient = "libre", culbute = 160, taux = 9, vie = {0.5, 0.9}, taille = {0.8, 1.4}, tailleFin = {1.5, 2.4}, alpha = 230, couleur = {c(255, 255, 255)}, lie = 0.6, rayon = {1, 4}, velAlea = 3, de = 0.1, a = 1, entree = 0.1, sortie = 0.5},
    -- matière qui se désagrège en petits carrés
    {tex = T.carre, taux = 70, tauxVitesse = 0.1, vie = {0.4, 0.8}, taille = {0.25, 0.5}, tailleFin = {0, 0.05}, alpha = 255, couleur = {c(255, 255, 255), c(210, 230, 255)}, velAlea = 7, vel = Vector(0, 0, 6), frein = 1.5, herite = 0.1, rayon = {0, 1}, de = 0.06, a = 1, entree = 0, sortie = 0.5},
    -- rayons qui fusent de la lame
    {tex = T.trait, orient = "vitesse", etire = 0.01, aspect = 0.5, taux = 22, vie = {0.12, 0.25}, taille = {1.2, 2}, alpha = 220, couleur = {c(230, 242, 255)}, radial = {40, 70}, de = 0.1, a = 1, entree = 0, sortie = 0.4},
    {tex = T.anneau, orient = "axe", taux = 3, vie = {0.4, 0.55}, taille = {2, 2.5}, tailleFin = {12, 15}, courbeTaille = 0.5, alpha = 200, couleur = {c(220, 235, 255)}, lie = 1, de = 0.2, a = 0.95, entree = 0.05, sortie = 0.2},
  },
  ruban = {couleur = c(220, 235, 255), coeur = c(255, 255, 255), duree = 0.13, seuil = 110},
}

L.ossements = {
  nom = "Danse des os", c1 = c(255, 232, 200), c2 = c(255, 250, 240), fond = c(20, 16, 12),
  lueur = {largeur = 5, alpha = 50, coeur = 1.2, pulse = 0.12},
  lumiere = {force = 1.5, scintille = 0.1},
  sprites = {
    -- épines d'os qui poussent hors de la lame puis tombent en poussière
    {tex = T.epine, orient = "radial", ancre = true, add = false, trier = true, entrelace = true, taux = 9, vie = {1.4, 2.2}, taille = {0, 0}, tailleFin = {9, 13}, courbeTaille = 0.28, aspect = 0.8, alpha = 255, couleur = {c(255, 248, 232), c(244, 234, 214)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.12, a = 1, entree = 0.05, sortie = 0.85,
      passes = {{tex = T.epine, add = false}, {tex = T.epine, add = true, alpha = 0.12, couleur = c(255, 230, 200)}}},
    {tex = T.epine, orient = "radial", ancre = true, add = false, trier = true, entrelace = true, taux = 10, vie = {1.2, 1.8}, taille = {0, 0}, tailleFin = {4.5, 6.5}, courbeTaille = 0.3, aspect = 0.75, alpha = 255, couleur = {c(250, 240, 222)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.12, a = 1, entree = 0.05, sortie = 0.85},
    -- éclats d'os pendant les coups
    {tex = T.epine, orient = "libre", culbute = 520, add = false, trier = true, taux = 0, tauxVitesse = 0.1, vie = {0.6, 1.0}, taille = {1.4, 2.4}, aspect = 0.7, alpha = 255, couleur = {c(245, 236, 218)}, gravite = Vector(0, 0, -240), velAlea = 12, herite = 0.3, de = 0.3, a = 1, entree = 0, sortie = 0.8},
    -- poussière d'os
    {tex = T.lueur, taux = 26, vie = {0.8, 1.4}, taille = {0.25, 0.45}, alpha = 200, couleur = {c(255, 245, 225)}, gravite = Vector(0, 0, -16), velAlea = 2, frein = 0.6, rayon = {0, 2.5}, de = 0.1, a = 1, entree = 0.1, sortie = 0.6},
  },
  ruban = {couleur = c(255, 236, 205), coeur = c(255, 252, 245), duree = 0.14, seuil = 100, force = 0.6},
}

------------------------------------------------------------------------
-- Arts ninja (dōjutsu, bijū, taijutsu, fūinjutsu, hiden)
------------------------------------------------------------------------
L.sharingan = {
  nom = "Sharingan", c1 = c(255, 18, 32), c2 = c(255, 196, 196), fond = c(24, 2, 4),
  lueur = {largeur = 6, alpha = 50, coeur = 1.1, pulse = 0.25},
  lumiere = {force = 1.4, scintille = 0.2},
  orbes = {n = 3, rayon = 4.6, vitesse = 4.4, taille = 2.3, de = 0.62, a = 0.62, tourne = -280,
    passes = {{tex = T.tomoeHalo, couleur = c(255, 24, 36), echelle = 1.35}, {tex = T.tomoe, add = false, couleur = c(8, 0, 0)}}},
  sprites = {
    -- traînées rouges des tomoe
    {tex = T.lueur, source = "orbes", taux = 120, vie = {0.18, 0.32}, taille = {1.6, 2.2}, tailleFin = {0.2, 0.4}, alpha = 220, couleur = {c(255, 20, 30), c(255, 60, 60)}, entree = 0, sortie = 0.2},
    -- anneau rouge autour de la rotation
    {tex = T.anneau, orient = "axe", taux = 2.2, vie = {0.8, 1.1}, taille = {8.6, 9.2}, tailleFin = {10, 11}, alpha = 170, couleur = {c(255, 30, 40)}, lie = 1, de = 0.62, a = 0.62, entree = 0.2, sortie = 0.5},
    -- fumée noire et rouge sur la lame
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 6, tauxVitesse = 0.04, vie = {1.0, 1.5}, taille = {4, 6}, tailleFin = {10, 14}, alpha = 120, couleur = {c(14, 2, 4), c(26, 3, 6)}, vel = Vector(0, 0, 10), velAlea = 3, frein = 0.8, de = 0.1, a = 1, rot = 20, entree = 0, sortie = 1},
    {tex = T.lueur, taux = 40, vie = {0.3, 0.6}, taille = {4, 6}, alpha = 130, couleur = {c(255, 10, 25)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5},
    {tex = T.etoile, taux = 10, vie = {0.12, 0.3}, taille = {1, 2}, alpha = 255, couleur = {c(255, 120, 120)}, rayon = {0.3, 2}, lie = 1, de = 0.1, a = 1, entree = 0.1, sortie = 0.4},
  },
  ruban = {couleur = c(14, 0, 2), coeur = c(255, 30, 45), duree = 0.14, seuil = 110, sombre = true},
}

L.rinnegan = {
  nom = "Rinnegan", c1 = c(170, 125, 255), c2 = c(242, 234, 255), fond = c(12, 8, 26),
  lueur = {largeur = 6, alpha = 70, coeur = 1.6, pulse = 0.2},
  lumiere = {force = 1.8, scintille = 0.1},
  sprites = {
    -- ondes concentriques le long de la lame
    {tex = T.anneau, orient = "axe", taux = 7, vie = {1.0, 1.4}, taille = {1.5, 2.5}, tailleFin = {18, 24}, courbeTaille = 0.7, alpha = 210, couleur = {c(180, 140, 255), c(205, 175, 255), c(150, 110, 255)}, lie = 1, de = 0.12, a = 1, entree = 0.05, sortie = 0.25},
    -- particules repoussées (Shinra Tensei)
    {tex = T.braise, orient = "vitesse", etire = 0.012, taux = 44, tauxVitesse = 0.05, vie = {0.35, 0.6}, taille = {0.25, 0.45}, alpha = 255, couleur = {c(230, 215, 255), c(190, 160, 255)}, radial = {16, 28}, frein = 2.5, de = 0.08, a = 1, entree = 0, sortie = 0.5},
    -- rochers attirés en orbite lente (Chibaku Tensei)
    {tex = T.roche1, orient = "libre", culbute = 60, add = false, trier = true, taux = 2.4, vie = {2.4, 3.4}, taille = {1.2, 2.2}, alpha = 255, couleur = {c(170, 160, 190), c(150, 140, 170)}, orbite = {0.7, 1.2}, sens = 1, rayon = {8, 12}, vRayon = {-1.2, -0.6}, vF = {-0.02, 0.02}, de = 0.3, a = 0.9, entree = 0.15, sortie = 0.8},
    {tex = T.roche3, orient = "libre", culbute = 80, add = false, trier = true, taux = 2.4, vie = {2.4, 3.4}, taille = {0.8, 1.4}, alpha = 255, couleur = {c(165, 155, 185)}, orbite = {0.8, 1.3}, sens = 1, rayon = {7, 11}, vRayon = {-1.2, -0.6}, vF = {-0.02, 0.02}, de = 0.3, a = 0.9, entree = 0.15, sortie = 0.8},
    {tex = T.lueur, taux = 30, vie = {0.4, 0.8}, taille = {6, 9}, alpha = 70, couleur = {c(130, 90, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
  },
  ruban = {couleur = c(170, 125, 255), coeur = c(245, 238, 255), duree = 0.15, seuil = 100},
}

L.kyubi = {
  nom = "Chakra du Kyūbi", c1 = c(255, 88, 18), c2 = c(255, 222, 150), fond = c(30, 8, 2),
  lueur = {largeur = 9, alpha = 100, coeur = 1.8, pulse = 0.3},
  lumiere = {force = 2.2, scintille = 0.3},
  sprites = {
    -- manteau de chakra : grandes flammes translucides
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.005, taux = 40, tauxVitesse = 0.08, vie = {0.6, 0.9}, taille = {6, 8.5}, tailleFin = {7.5, 10}, alpha = 150, couleur = {c(255, 70, 12), c(255, 50, 8), c(255, 95, 20)}, vel = Vector(0, 0, 9), velAlea = 1.5, herite = 0.05, lie = 0.85, decaleHaut = 0.3, rayon = {0, 0.6}, de = 0.06, a = 1, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(255, 180, 90), alpha = 0.55}}},
    -- chakra qui bouillonne
    {tex = T.fumee, grille = 8, anim = true, taux = 24, tauxVitesse = 0.05, vie = {0.5, 0.8}, taille = {2, 3}, tailleFin = {4.5, 6.5}, alpha = 140, couleur = {c(255, 80, 15), c(255, 110, 30)}, rayon = {0.2, 1.4}, lie = 0.9, vel = Vector(0, 0, 4), de = 0.06, a = 1, rot = 60, entree = 0, sortie = 1},
    {tex = T.bulle, taux = 26, vie = {0.5, 0.9}, taille = {0.4, 1.0}, alpha = 220, couleur = {c(255, 150, 70)}, rayon = {0.5, 2}, lie = 0.8, vel = Vector(0, 0, 8), velAlea = 2, de = 0.06, a = 1, entree = 0.2, sortie = 0.7},
    {tex = T.lueur, taux = 30, vie = {0.4, 0.7}, taille = {8, 12}, alpha = 80, couleur = {c(255, 40, 10)}, rayon = {0, 0.5}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
  },
  ruban = {couleur = c(255, 80, 18), coeur = c(255, 228, 170), duree = 0.15, seuil = 100},
}

L.hachimon = {
  nom = "Huit Portes", c1 = c(60, 255, 170), c2 = c(222, 255, 240), fond = c(2, 20, 14),
  lueur = {largeur = 8, alpha = 90, coeur = 1.8, pulse = 0.4},
  lumiere = {force = 2.0, scintille = 0.4},
  sprites = {
    -- vapeur d'énergie qui jaillit vers le haut
    {tex = T.fumee, grille = 8, anim = true, taux = 34, tauxVitesse = 0.12, vie = {0.6, 0.95}, taille = {3, 4.5}, tailleFin = {10, 15}, courbeTaille = 0.6, alpha = 200, couleur = {c(60, 220, 140), c(70, 240, 170), c(50, 200, 120)}, vel = Vector(0, 0, 48), velAlea = 6, herite = 0.05, frein = 0.6, rayon = {0, 1}, de = 0.04, a = 1, rot = 40, entree = 0, sortie = 1},
    -- halo vert collé à la lame
    {tex = T.lueur, taux = 50, vie = {0.3, 0.6}, taille = {5, 8}, alpha = 140, couleur = {c(40, 230, 140), c(60, 255, 170)}, rayon = {0, 0.4}, lie = 1, de = 0.05, a = 1, entree = 0.3, sortie = 0.5},
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.006, taux = 90, tauxVitesse = 0.08, vie = {0.4, 0.6}, taille = {4, 6}, tailleFin = {5, 7.4}, alpha = 255, couleur = {c(50, 230, 140), c(70, 255, 170)}, vel = Vector(0, 0, 14), lie = 0.9, decaleHaut = 0.28, rayon = {0, 0.4}, de = 0.05, a = 1, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.flamme, couleur = c(30, 200, 110), echelle = 1.12, alpha = 0.6}, {tex = T.coeur, couleur = c(200, 255, 225), alpha = 0.8}}},
    -- ondes de pression
    {tex = T.anneau, orient = "axe", taux = 2.6, vie = {0.32, 0.45}, taille = {3, 4}, tailleFin = {14, 18}, courbeTaille = 0.45, alpha = 230, couleur = {c(140, 255, 210)}, lie = 1, de = 0.2, a = 1, entree = 0, sortie = 0.15},
    {tex = T.braise, orient = "vitesse", etire = 0.012, taux = 40, tauxVitesse = 0.06, vie = {0.4, 0.8}, taille = {0.3, 0.5}, alpha = 255, couleur = {c(200, 255, 230)}, couleurFin = {c(40, 220, 140)}, vel = Vector(0, 0, 55), velAlea = 12, frein = 1.0, de = 0.1, a = 1, entree = 0, sortie = 0.5},
  },
  ruban = {couleur = c(60, 255, 170), coeur = c(230, 255, 245), duree = 0.14, seuil = 110},
}

L.sceau = {
  nom = "Fūinjutsu", c1 = c(70, 170, 255), c2 = c(226, 245, 255), fond = c(3, 10, 26),
  lueur = {largeur = 6, alpha = 70, coeur = 1.6, pulse = 0.15},
  lumiere = {force = 1.8, scintille = 0.1},
  sprites = {
    -- cercles de scellement qui tournent autour de la lame
    {tex = T.sceau, orient = "axe", taux = 1.5, vie = {2.0, 2.6}, taille = {10, 11.5}, tailleFin = {11, 13}, alpha = 255, couleur = {c(90, 190, 255), c(120, 205, 255)}, tourne = {40, 70}, sensAlea = true, lie = 1, de = 0.3, a = 0.92, entree = 0.15, sortie = 0.7},
    -- kanji qui s'échappent de la lame
    {tex = T.kanji, grille = 4, cases = true, px = 256, taux = 6, tauxVitesse = 0.02, vie = {1.2, 1.9}, taille = {1.6, 2.4}, alpha = 235, couleur = {c(150, 215, 255), c(200, 235, 255)}, vel = Vector(0, 0, 6), velAlea = 2, frein = 0.8, herite = 0.06, rayon = {1, 4}, de = 0.08, a = 1, entree = 0.2, sortie = 0.6},
    -- traits d'encre lumineuse qui courent le long de la lame
    {tex = T.trait, orient = "vitesse", etire = 0.01, aspect = 0.45, taux = 18, vie = {0.25, 0.45}, taille = {1, 1.6}, alpha = 200, couleur = {c(120, 200, 255)}, axial = {25, 40}, lie = 1, rayon = {0.3, 1.2}, de = 0.05, a = 0.8, entree = 0.1, sortie = 0.5},
    {tex = T.etoile, taux = 10, vie = {0.15, 0.35}, taille = {0.8, 1.6}, alpha = 220, couleur = {c(220, 240, 255)}, rayon = {0.3, 2.5}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
  },
  ruban = {couleur = c(70, 170, 255), coeur = c(230, 246, 255), duree = 0.14, seuil = 100},
}

L.insectes = {
  nom = "Essaim", c1 = c(150, 210, 90), c2 = c(220, 255, 180), fond = c(70, 78, 60), bloom = 0.7,
  lueur = {largeur = 5, alpha = 30, coeur = 1.0, pulse = 0.1},
  lumiere = {force = 1.0, scintille = 0.05},
  sprites = {
    -- brume sombre
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 6, vie = {1.4, 2.0}, taille = {5, 7}, tailleFin = {10, 14}, alpha = 110, couleur = {c(22, 24, 18)}, vel = Vector(0, 0, 2), velAlea = 2, frein = 0.8, de = 0.1, a = 1, rot = 15, entree = 0, sortie = 1},
    -- l'essaim : des centaines d'insectes noirs qui tournent en désordre
    {tex = T.lueur, add = false, orient = "vitesse", etire = 0.02, taux = 520, tauxVitesse = 0.4, vie = {1.0, 1.8}, taille = {0.45, 0.75}, alpha = 255, couleur = {c(6, 6, 4), c(14, 14, 10)}, orbite = {3, 7}, rayon = {1.5, 6}, vRayon = {-1.5, 1.5}, vF = {-0.25, 0.25}, tremble = 0.18, de = 0.02, a = 1.05, entree = 0.2, sortie = 0.7},
    -- reflets verts des ailes
    {tex = T.etoile, taux = 40, vie = {0.1, 0.25}, taille = {0.4, 0.8}, alpha = 220, couleur = {c(190, 255, 140), c(140, 230, 110)}, orbite = {3, 7}, rayon = {2, 6}, de = 0.05, a = 1, entree = 0.1, sortie = 0.4},
    -- insectes projetés pendant les coups
    {tex = T.lueur, add = false, orient = "vitesse", etire = 0.02, taux = 0, tauxVitesse = 0.8, vie = {0.5, 1.0}, taille = {0.45, 0.7}, alpha = 255, couleur = {c(8, 8, 6)}, velAlea = 10, herite = 0.25, frein = 2.2, tremble = 0.15, de = 0.2, a = 1, entree = 0, sortie = 0.7},
  },
  ruban = {couleur = c(12, 14, 10), coeur = c(150, 210, 90), duree = 0.15, seuil = 100, sombre = true, force = 0.5},
}

------------------------------------------------------------------------
-- Saisons
------------------------------------------------------------------------
L.momiji = {
  nom = "Érables d'automne", c1 = c(255, 110, 40), c2 = c(255, 222, 165), fond = c(28, 10, 4),
  lueur = {largeur = 6, alpha = 55, coeur = 1.2, pulse = 0.15},
  lumiere = {force = 1.6, scintille = 0.1},
  sprites = {
    {tex = T.erable, orient = "libre", culbute = 120, add = false, trier = true, taux = 16, tauxVitesse = 0.08, vie = {2.0, 3.2}, taille = {2.6, 4}, alpha = 255, couleur = {c(235, 60, 25), c(250, 110, 30), c(255, 165, 45), c(205, 38, 28)}, orbite = {1.4, 2.6}, sens = 1, rayon = {2.5, 5}, vRayon = {0.3, 1.0}, vF = {-0.05, 0.05}, gravite = Vector(0, 0, -4), de = 0.05, a = 1, entree = 0.12, sortie = 0.75,
      passes = {{tex = T.erable, add = false}, {tex = T.erable, add = true, alpha = 0.18, couleur = c(255, 150, 60)}}},
    -- feuilles arrachées pendant les coups
    {tex = T.erable, orient = "libre", culbute = 260, add = false, trier = true, taux = 0, tauxVitesse = 0.07, vie = {1.4, 2.2}, taille = {2.2, 3.2}, alpha = 255, couleur = {c(240, 80, 25), c(255, 140, 40)}, velAlea = 6, herite = 0.2, frein = 1.6, gravite = Vector(0, 0, -10), de = 0.2, a = 1, entree = 0.05, sortie = 0.75},
    -- poussière dorée dans la lumière d'automne
    {tex = T.lueur, taux = 22, vie = {1.0, 1.8}, taille = {0.25, 0.45}, alpha = 220, couleur = {c(255, 200, 120), c(255, 170, 80)}, vel = Vector(0, 0, 4), velAlea = 2, rayon = {0, 4}, de = 0.05, a = 1, entree = 0.2, sortie = 0.6},
  },
  ruban = {couleur = c(255, 110, 40), coeur = c(255, 228, 180), duree = 0.15, seuil = 100, force = 0.6},
}

L.neige = {
  nom = "Flocons d'hiver", c1 = c(165, 212, 255), c2 = c(246, 250, 255), fond = c(6, 12, 26),
  lueur = {largeur = 6, alpha = 65, coeur = 1.4, pulse = 0.15},
  lumiere = {force = 1.6, scintille = 0.1},
  sprites = {
    {tex = T.fumee, grille = 8, anim = true, taux = 4, tauxVitesse = 0.03, vie = {1.2, 1.8}, taille = {5, 7}, tailleFin = {11, 15}, alpha = 55, couleur = {c(60, 90, 140), c(70, 100, 150)}, vel = Vector(0, 0, -4), velAlea = 3, herite = 0.05, frein = 1.0, de = 0.15, a = 1, rot = 15, entree = 0, sortie = 1},
    -- flocons qui tombent en tournoyant
    {tex = T.flocon, orient = "libre", culbute = 55, taux = 13, tauxVitesse = 0.04, vie = {2.0, 3.0}, taille = {2.2, 3.6}, alpha = 240, couleur = {c(235, 245, 255), c(200, 228, 255), c(255, 255, 255)}, gravite = Vector(0, 0, -5), velAlea = 2, herite = 0.1, frein = 1.0, rayon = {1, 5}, de = 0.05, a = 1, entree = 0.15, sortie = 0.7},
    {tex = T.flocon, taux = 8, vie = {1.6, 2.4}, taille = {0.6, 1.0}, alpha = 220, couleur = {c(240, 248, 255)}, rot = 40, gravite = Vector(0, 0, -6), velAlea = 2, rayon = {0.5, 6}, de = 0.05, a = 1, entree = 0.15, sortie = 0.7},
    {tex = T.lueur, taux = 30, vie = {1.0, 1.8}, taille = {0.25, 0.45}, alpha = 230, couleur = {c(240, 248, 255)}, gravite = Vector(0, 0, -12), velAlea = 2, rayon = {0, 6}, de = 0.05, a = 1, entree = 0.1, sortie = 0.6},
    {tex = T.etoile, taux = 10, vie = {0.2, 0.45}, taille = {0.8, 1.8}, alpha = 240, couleur = {c(230, 245, 255)}, rayon = {0.3, 2.5}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
  },
  ruban = {couleur = c(165, 212, 255), coeur = c(248, 252, 255), duree = 0.15, seuil = 100, force = 0.6},
}

L.lucioles = {
  nom = "Lucioles", c1 = c(190, 255, 80), c2 = c(250, 255, 200), fond = c(3, 12, 14),
  lueur = {largeur = 4, alpha = 22, coeur = 0.8, pulse = 0.2},
  lumiere = {force = 1.3, scintille = 0.3},
  sprites = {
    -- lucioles qui dérivent et clignotent
    {tex = T.lueur, taux = 18, tauxVitesse = 0.03, vie = {2.6, 4.0}, taille = {4, 6}, alpha = 255, couleur = {c(170, 255, 60), c(210, 255, 90), c(140, 255, 80)}, vel = Vector(0, 0, 2), velAlea = 4, frein = 0.6, herite = 0.05, rayon = {1, 9}, de = 0.02, a = 1.05, entree = 0.2, sortie = 0.75, clignote = 0.7, clignoteMin = 0.04,
      passes = {{tex = T.lueur, alpha = 0.7}, {tex = T.lueur, echelle = 0.28, couleur = c(255, 255, 225)}}},
    -- halo vert doux
    {tex = T.lueur, taux = 10, vie = {0.6, 1.0}, taille = {7, 10}, alpha = 30, couleur = {c(120, 220, 60)}, rayon = {0, 0.5}, lie = 1, de = 0.1, a = 1, entree = 0.3, sortie = 0.6},
    {tex = T.etoile, taux = 6, vie = {0.2, 0.45}, taille = {0.8, 1.4}, alpha = 220, couleur = {c(240, 255, 190)}, rayon = {0.3, 2}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
    {tex = T.lueur, taux = 18, vie = {1.0, 1.8}, taille = {0.2, 0.35}, alpha = 200, couleur = {c(220, 255, 150)}, vel = Vector(0, 0, 3), velAlea = 2, rayon = {0, 5}, de = 0.05, a = 1, entree = 0.2, sortie = 0.6},
  },
  ruban = {couleur = c(190, 255, 80), coeur = c(250, 255, 215), duree = 0.15, seuil = 100, force = 0.55},
}

------------------------------------------------------------------------
-- Styles (directions artistiques)
------------------------------------------------------------------------
L.encre = {
  nom = "Encre de Chine", c1 = c(0, 0, 0), c2 = c(214, 38, 28), fond = c(150, 140, 118), bloom = 0.25,
  lueur = {largeur = 1, alpha = 0, coeur = 1.0, pulse = 0},
  lumiere = {force = 0.4, scintille = 0},
  sprites = {
    -- encre qui se diffuse comme dans l'eau
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 9, tauxVitesse = 0.06, vie = {1.4, 2.0}, taille = {3, 4.5}, tailleFin = {10, 14}, alpha = 235, couleur = {c(0, 0, 0), c(6, 6, 8)}, vel = Vector(0, 0, 4), velAlea = 2.5, herite = 0.08, frein = 1.0, rayon = {0, 0.6}, de = 0.08, a = 1, rot = 15, entree = 0, sortie = 1},
    -- cercles zen tracés au pinceau autour de la lame
    {tex = T.enso, orient = "axe", add = false, taux = 1.4, vie = {1.8, 2.4}, taille = {12, 14}, tailleFin = {14, 16}, alpha = 255, couleur = {c(0, 0, 0)}, tourne = {28, 46}, sensAlea = true, lie = 1, de = 0.3, a = 0.9, entree = 0.15, sortie = 0.6},
    {tex = T.enso, add = false, taux = 0.7, vie = {2.0, 2.6}, taille = {16, 19}, tailleFin = {18, 22}, alpha = 255, couleur = {c(0, 0, 0)}, rot = 25, lie = 0.8, de = 0.35, a = 0.85, entree = 0.12, sortie = 0.55},
    -- gouttes d'encre qui tombent
    {tex = T.lueur, add = false, orient = "vitesse", etire = 0.014, taux = 6, tauxVitesse = 0.06, vie = {0.6, 1.0}, taille = {0.45, 0.75}, alpha = 250, couleur = {c(4, 4, 6)}, gravite = Vector(0, 0, -260), velAlea = 3, herite = 0.25, frein = 0.3, rayon = {0, 0.4}, de = 0.15, a = 1, entree = 0, sortie = 0.8},
    -- éclaboussures pendant les coups
    {tex = T.tache, add = false, trier = true, taux = 0, tauxVitesse = 0.035, vie = {0.6, 1.0}, taille = {1.2, 2.6}, alpha = 245, couleur = {c(4, 4, 6)}, gravite = Vector(0, 0, -160), velAlea = 6, herite = 0.3, rot = 60, de = 0.3, a = 1, entree = 0, sortie = 0.7},
    -- touches de vermillon (sceaux)
    {tex = T.kanji, grille = 4, cases = true, px = 256, add = false, taux = 2, vie = {1.4, 2.0}, taille = {2.6, 3.6}, alpha = 255, couleur = {c(205, 24, 16)}, vel = Vector(0, 0, 4), velAlea = 1.5, frein = 0.8, rayon = {1.5, 4}, de = 0.2, a = 1, entree = 0.2, sortie = 0.6},
    {tex = T.lueur, add = false, taux = 4, tauxVitesse = 0.02, vie = {0.6, 1.0}, taille = {0.35, 0.6}, alpha = 240, couleur = {c(190, 24, 18)}, gravite = Vector(0, 0, -200), velAlea = 4, herite = 0.25, de = 0.2, a = 1, entree = 0, sortie = 0.8},
  },
  ruban = {couleur = c(0, 0, 0), coeur = c(0, 0, 0), duree = 0.18, seuil = 100, sombre = true, force = 1.0},
}

L.neon = {
  nom = "Néon", c1 = c(255, 40, 200), c2 = c(255, 230, 250), fond = c(10, 4, 24),
  lueur = {largeur = 6, alpha = 90, coeur = 1.6, pulse = 0.25},
  helice = {n = 2, tours = 2.2, rayon = 2.4, vitesse = 6, largeur = 0.3, couleurs = {c(255, 40, 200), c(40, 230, 255)}, coeur = c(255, 255, 255)},
  lumiere = {force = 2.0, scintille = 0.2},
  sprites = {
    -- carrés de néon qui flottent et clignotent
    {tex = T.cadre, taux = 16, vie = {0.6, 1.1}, taille = {1.2, 2.6}, alpha = 255, couleur = {c(255, 40, 200), c(40, 230, 255), c(255, 120, 230)}, vel = Vector(0, 0, 3), velAlea = 1.5, rayon = {2, 6}, saccade = 0.5, clignote = 5, carre = true, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0, sortie = 0.8},
    -- traits de lumière qui filent le long de la lame
    {tex = T.trait, orient = "vitesse", etire = 0.008, aspect = 0.4, taux = 26, vie = {0.25, 0.45}, taille = {1.2, 2.2}, alpha = 230, couleur = {c(40, 230, 255), c(255, 60, 210)}, axial = {50, 80}, lie = 1, rayon = {0.4, 2.2}, de = 0.02, a = 0.7, entree = 0, sortie = 0.5},
    {tex = T.lueur, taux = 30, vie = {0.4, 0.7}, taille = {5, 8}, alpha = 70, couleur = {c(255, 40, 200), c(60, 200, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
  },
  ruban = {couleur = c(255, 40, 200), coeur = c(120, 240, 255), duree = 0.14, seuil = 100},
}

L.glitch = {
  nom = "Glitch", c1 = c(255, 40, 90), c2 = c(90, 255, 240), fond = c(6, 6, 12),
  lueur = {largeur = 5, alpha = 70, coeur = 1.4, pulse = 0.5},
  lumiere = {force = 1.8, scintille = 0.8},
  echos = {{n = 1, ecart = 0.034, couleur = c(255, 0, 60), alpha = 0.55}, {n = 1, ecart = 0.067, couleur = c(0, 190, 255), alpha = 0.5}},
  sprites = {
    -- pixels qui sautent et clignotent
    {tex = T.carre, taux = 100, tauxVitesse = 0.12, vie = {0.15, 0.45}, taille = {0.6, 1.8}, alpha = 255, couleur = {c(255, 30, 70), c(30, 255, 140), c(40, 120, 255), c(255, 255, 255)}, rayon = {0, 4}, lie = 1, saccade = 0.8, clignote = 9, carre = true, clignoteMin = 0, de = 0.02, a = 1.05, entree = 0, sortie = 0.9},
    -- bandes horizontales (lignes de balayage cassées)
    {tex = T.carre, aspect = 6, taux = 34, tauxVitesse = 0.06, vie = {0.08, 0.2}, taille = {0.35, 0.7}, alpha = 255, couleur = {c(255, 40, 90), c(90, 255, 240), c(255, 255, 255)}, rayon = {0, 5}, lie = 1, saccade = 0.6, de = 0.02, a = 1.05, entree = 0, sortie = 0.9},
    {tex = T.trait, orient = "vitesse", etire = 0.004, aspect = 0.25, taux = 10, vie = {0.06, 0.14}, taille = {3, 6}, alpha = 255, couleur = {c(255, 30, 80), c(40, 200, 255)}, axial = {200, 300}, lie = 1, rayon = {0.6, 1.4}, saccade = 0.6, de = 0.05, a = 0.6, entree = 0, sortie = 0.9},
    {tex = T.carre, add = false, taux = 18, vie = {0.1, 0.3}, taille = {0.6, 1.4}, alpha = 255, couleur = {c(0, 0, 0)}, rayon = {0, 2}, lie = 1, saccade = 0.8, de = 0.05, a = 1, entree = 0, sortie = 0.9},
  },
  ruban = {couleurs = {c(255, 0, 60), c(0, 255, 120), c(0, 110, 255)}, coeur = c(255, 255, 255), duree = 0.14, seuil = 100},
}

L.cosmos = {
  nom = "Galaxie", c1 = c(150, 90, 255), c2 = c(240, 226, 255), fond = c(6, 4, 18),
  lueur = {largeur = 6, alpha = 60, coeur = 1.4, pulse = 0.15},
  lumiere = {force = 1.6, scintille = 0.15},
  sprites = {
    -- nébuleuse
    {tex = T.fumee, grille = 8, anim = true, taux = 14, vie = {2.0, 3.0}, taille = {5, 7}, tailleFin = {11, 15}, alpha = 170, couleur = {c(90, 40, 170), c(170, 40, 150), c(40, 70, 180), c(120, 50, 200)}, orbite = {0.6, 1.1}, sens = 1, rayon = {1.5, 4.5}, vF = {-0.02, 0.02}, de = 0.05, a = 1, rot = 15, entree = 0, sortie = 1},
    -- poussière d'étoiles en spirale
    {tex = T.lueur, taux = 320, vie = {1.0, 1.8}, taille = {0.22, 0.42}, alpha = 255, couleur = {c(255, 255, 255), c(210, 190, 255), c(190, 220, 255), c(255, 200, 240)}, orbite = {2, 3.5}, sens = 1, rayon = {1.2, 6}, vRayon = {-0.4, 0.4}, vF = {-0.06, 0.06}, de = 0.05, a = 1, entree = 0.2, sortie = 0.7},
    -- étoiles qui scintillent
    {tex = T.etoile, taux = 26, vie = {1.2, 2.4}, taille = {0.7, 1.9}, alpha = 255, couleur = {c(255, 255, 255), c(200, 220, 255), c(255, 210, 245)}, velAlea = 0.6, rayon = {0, 7}, clignote = 1.3, clignoteMin = 0.15, de = 0.02, a = 1.05, entree = 0.2, sortie = 0.7},
    -- étoiles filantes
    {tex = T.trait, orient = "vitesse", etire = 0.01, aspect = 0.4, taux = 2.5, vie = {0.3, 0.5}, taille = {1.2, 2}, alpha = 255, couleur = {c(240, 230, 255)}, velAlea = 50, frein = 0.5, rayon = {2, 6}, de = 0.1, a = 1, entree = 0, sortie = 0.4},
  },
  ruban = {couleur = c(150, 90, 255), coeur = c(245, 235, 255), duree = 0.15, seuil = 100},
}

L.aurore = {
  nom = "Aurore boréale", c1 = c(60, 255, 170), c2 = c(220, 255, 240), fond = c(2, 10, 20),
  lueur = {largeur = 6, alpha = 60, coeur = 1.3, pulse = 0.15},
  lumiere = {force = 1.5, scintille = 0.1},
  sprites = {
    -- rideaux de lumière debout sur la lame
    {tex = T.rayon, orient = "droit", ancre = true, taux = 40, vie = {1.2, 2.0}, taille = {10, 17}, aspect = 0.42, alpha = 150, couleur = {c(40, 255, 160), c(60, 225, 255), c(80, 255, 200), c(160, 90, 255)}, couleurFin = {c(150, 70, 255), c(60, 160, 255)}, lie = 0.95, rayon = {0, 0.5}, de = 0.03, a = 1, entree = 0.3, sortie = 0.5},
    {tex = T.rayon, orient = "droit", ancre = true, taux = 20, vie = {1.0, 1.6}, taille = {6, 10}, aspect = 0.25, alpha = 170, couleur = {c(180, 255, 220)}, lie = 0.95, rayon = {0, 0.4}, de = 0.03, a = 1, entree = 0.3, sortie = 0.5},
    {tex = T.etoile, taux = 14, vie = {1.0, 2.0}, taille = {0.6, 1.4}, alpha = 240, couleur = {c(230, 255, 245), c(220, 220, 255)}, velAlea = 0.5, rayon = {2, 8}, clignote = 1.2, clignoteMin = 0.2, de = 0.02, a = 1, entree = 0.2, sortie = 0.7},
  },
  ruban = {couleurs = {c(60, 255, 170), c(60, 200, 255), c(160, 90, 255)}, coeur = c(235, 255, 248), duree = 0.15, seuil = 100},
}

L.papillons = {
  nom = "Papillons", c1 = c(170, 110, 255), c2 = c(242, 228, 255), fond = c(10, 6, 24),
  lueur = {largeur = 6, alpha = 60, coeur = 1.3, pulse = 0.15},
  lumiere = {force = 1.6, scintille = 0.1},
  sprites = {
    -- papillons lumineux qui volent autour de la lame
    {tex = T.papillon, grille = 4, boucle = 16, px = 256, orient = "vitesse", etire = 0, taux = 7, tauxVitesse = 0.02, vie = {2.4, 3.6}, taille = {5, 7}, alpha = 255, couleur = {c(180, 120, 255), c(130, 150, 255), c(220, 150, 255)},
      passes = {{tex = T.lueur, echelle = 0.9, couleur = c(110, 60, 255), alpha = 0.35}, {tex = T.papillon}}, orbite = {1.2, 2.2}, rayon = {3, 7}, vRayon = {-0.5, 0.5}, vF = {-0.07, 0.07}, de = 0.05, a = 1, entree = 0.15, sortie = 0.8},
    -- poussière scintillante laissée derrière eux
    {tex = T.etoile, taux = 30, vie = {0.4, 0.9}, taille = {0.5, 1.1}, alpha = 240, couleur = {c(220, 180, 255), c(180, 200, 255)}, orbite = {1.2, 2.2}, rayon = {3, 7}, vF = {-0.05, 0.05}, gravite = Vector(0, 0, -3), clignote = 3, clignoteMin = 0.2, de = 0.05, a = 1, entree = 0.1, sortie = 0.5},
    {tex = T.lueur, taux = 20, vie = {0.5, 0.9}, taille = {6, 9}, alpha = 60, couleur = {c(150, 90, 255)}, rayon = {0, 0.5}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
    -- papillons qui s'envolent pendant les coups
    {tex = T.papillon, grille = 4, boucle = 20, px = 256, orient = "vitesse", etire = 0, taux = 0, tauxVitesse = 0.03, vie = {1.2, 1.8}, taille = {3.5, 5}, alpha = 255, couleur = {c(200, 140, 255)}, velAlea = 8, vel = Vector(0, 0, 10), herite = 0.15, frein = 1.2, de = 0.2, a = 1, entree = 0.05, sortie = 0.7},
  },
  ruban = {couleur = c(170, 110, 255), coeur = c(245, 235, 255), duree = 0.15, seuil = 100, force = 0.6},
}

L.feux_follets = {
  nom = "Feux follets", c1 = c(80, 210, 255), c2 = c(225, 250, 255), fond = c(2, 10, 20),
  lueur = {largeur = 6, alpha = 60, coeur = 1.3, pulse = 0.2},
  lumiere = {force = 1.6, scintille = 0.2},
  orbes = {n = 4, rayon = 7, vitesse = 1.5, taille = 2.3, de = 0.2, a = 0.95, couleurBoule = c(70, 190, 255)},
  sprites = {
    -- flammes froides qui traînent derrière les âmes
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.003, source = "orbes", taux = 90, vie = {0.5, 0.8}, taille = {3, 4}, tailleFin = {3.6, 4.8}, alpha = 230, couleur = {c(60, 180, 255), c(90, 210, 255)}, vel = Vector(0, 0, 5), decaleHaut = 0.2, dispersion = 0.5, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(220, 245, 255), alpha = 0.85}}},
    {tex = T.lueur, source = "orbes", taux = 40, vie = {0.5, 0.9}, taille = {0.2, 0.4}, alpha = 220, couleur = {c(170, 230, 255)}, vel = Vector(0, 0, 6), velAlea = 2, dispersion = 1, entree = 0.1, sortie = 0.6},
    -- brume fantôme
    {tex = T.fumee, grille = 8, anim = true, taux = 5, vie = {1.4, 2.0}, taille = {5, 7}, tailleFin = {11, 15}, alpha = 45, couleur = {c(40, 90, 140)}, vel = Vector(0, 0, 3), velAlea = 2, frein = 0.8, de = 0.1, a = 1, rot = 15, entree = 0, sortie = 1},
    {tex = T.lueur, taux = 30, vie = {0.4, 0.8}, taille = {4, 6}, alpha = 90, couleur = {c(60, 170, 255)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.6},
  },
  ruban = {couleur = c(80, 210, 255), coeur = c(230, 250, 255), duree = 0.15, seuil = 100},
}

L.sang = {
  nom = "Lame de sang", c1 = c(220, 10, 28), c2 = c(255, 150, 150), fond = c(30, 24, 27),
  lueur = {largeur = 5, alpha = 35, coeur = 1.0, pulse = 0.2},
  lumiere = {force = 0.9, scintille = 0.15},
  sprites = {
    -- brume rouge
    {tex = T.fumee, grille = 8, anim = true, taux = 7, tauxVitesse = 0.03, vie = {1.2, 1.8}, taille = {4, 6}, tailleFin = {10, 14}, alpha = 190, couleur = {c(130, 4, 16), c(100, 2, 12)}, vel = Vector(0, 0, 4), velAlea = 3, frein = 0.9, de = 0.1, a = 1, rot = 15, entree = 0, sortie = 1},
    {tex = T.lueur, taux = 40, vie = {0.3, 0.6}, taille = {4, 6.5}, alpha = 120, couleur = {c(200, 0, 20), c(230, 20, 30)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5},
    -- le sang qui nappe la lame (perles brillantes collées au tranchant)
    {tex = T.lueur, add = false, taux = 110, vie = {0.6, 1.1}, taille = {1.2, 1.9}, alpha = 255, couleur = {c(170, 0, 14), c(140, 0, 10)}, rayon = {0, 0.25}, lie = 1, axial = {2, 6}, de = 0.15, a = 1, entree = 0.2, sortie = 0.7,
      passes = {{tex = T.lueur, add = false}, {tex = T.lueur, add = true, echelle = 0.4, couleur = c(255, 110, 110), alpha = 0.7}}},
    -- gouttes qui tombent
    {tex = T.lueur, add = false, orient = "vitesse", etire = 0.016, taux = 22, tauxVitesse = 0.14, vie = {0.6, 1.0}, taille = {1.4, 2.0}, alpha = 255, couleur = {c(180, 0, 16), c(150, 0, 12)}, gravite = Vector(0, 0, -280), velAlea = 3, herite = 0.28, frein = 0.3, rayon = {0, 0.4}, de = 0.1, a = 1, entree = 0, sortie = 0.85,
      passes = {{tex = T.lueur, add = false}, {tex = T.lueur, add = true, echelle = 0.45, couleur = c(255, 90, 90), alpha = 0.8}}},
    -- éclaboussures pendant les coups
    {tex = T.tache, add = false, trier = true, taux = 0, tauxVitesse = 0.06, vie = {0.5, 0.9}, taille = {2.2, 3.8}, alpha = 255, couleur = {c(170, 0, 14)}, gravite = Vector(0, 0, -180), velAlea = 6, herite = 0.35, rot = 60, de = 0.3, a = 1, entree = 0, sortie = 0.7,
      passes = {{tex = T.tache, add = false}, {tex = T.tache, add = true, couleur = c(120, 10, 20), alpha = 0.5}}},
    {tex = T.etoile, taux = 10, vie = {0.12, 0.3}, taille = {0.8, 1.6}, alpha = 230, couleur = {c(255, 140, 140)}, rayon = {0.2, 1.5}, lie = 1, de = 0.1, a = 1, entree = 0.1, sortie = 0.4},
  },
  ruban = {couleur = c(90, 0, 8), coeur = c(255, 40, 55), duree = 0.15, seuil = 100, sombre = true},
}

L.or_imperial = {
  nom = "Or impérial", c1 = c(255, 190, 70), c2 = c(255, 246, 212), fond = c(22, 14, 4),
  lueur = {largeur = 7, alpha = 80, coeur = 1.8, pulse = 0.15},
  helice = {n = 2, tours = 1.8, rayon = 2.6, vitesse = 2.5, largeur = 0.12},
  lumiere = {force = 1.9, scintille = 0.15},
  sprites = {
    -- feuilles d'or qui flottent et tournoient
    {tex = T.paillette, orient = "libre", culbute = 220, add = false, trier = true, taux = 16, tauxVitesse = 0.06, vie = {2.0, 3.0}, taille = {0.8, 1.6}, alpha = 255, couleur = {c(255, 200, 90), c(255, 215, 120), c(240, 178, 70)}, gravite = Vector(0, 0, -5), velAlea = 3, frein = 1.2, herite = 0.12, rayon = {1, 4}, de = 0.05, a = 1, entree = 0.1, sortie = 0.7,
      passes = {{tex = T.paillette, add = false}, {tex = T.paillette, add = true, alpha = 0.4, couleur = c(255, 220, 140)}}},
    {tex = T.etoile, taux = 22, vie = {0.2, 0.5}, taille = {0.8, 2}, alpha = 255, couleur = {c(255, 240, 200), c(255, 220, 150)}, rayon = {0.3, 3.5}, lie = 1, clignote = 4, clignoteMin = 0.3, de = 0.05, a = 1, entree = 0.1, sortie = 0.4},
    {tex = T.lueur, taux = 26, vie = {1.0, 1.6}, taille = {0.22, 0.4}, alpha = 230, couleur = {c(255, 220, 140)}, vel = Vector(0, 0, 4), velAlea = 2, rayon = {0, 3}, de = 0.05, a = 1, entree = 0.2, sortie = 0.6},
    {tex = T.lueur, taux = 20, vie = {0.5, 0.9}, taille = {7, 10}, alpha = 60, couleur = {c(255, 170, 50)}, rayon = {0, 0.5}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
  },
  ruban = {couleur = c(255, 190, 70), coeur = c(255, 248, 220), duree = 0.15, seuil = 100},
}

L.prisme = {
  nom = "Prisme", c1 = c(240, 240, 255), c2 = c(255, 255, 255), fond = c(8, 8, 18),
  lueur = {largeur = 6, alpha = 60, coeur = 1.6, pulse = 0.15},
  helice = {n = 6, tours = 1.1, rayon = 3.0, vitesse = 5, largeur = 0.32, couleurs = {c(255, 50, 60), c(255, 150, 40), c(255, 240, 60), c(60, 255, 110), c(50, 140, 255), c(170, 70, 255)}, coeur = c(255, 255, 255)},
  lumiere = {force = 1.8, scintille = 0.1},
  sprites = {
    -- éclats de prisme qui tournent
    {tex = T.cristal2, orient = "libre", culbute = 120, taux = 14, vie = {1.2, 2.0}, taille = {1.8, 3.2}, aspect = 0.5, alpha = 255, couleur = {c(255, 80, 90), c(255, 180, 60), c(250, 250, 90), c(90, 255, 140), c(90, 170, 255), c(190, 110, 255)}, orbite = {1.0, 1.8}, rayon = {3.5, 6}, vF = {-0.04, 0.04}, de = 0.05, a = 1, entree = 0.15, sortie = 0.7},
    -- rayons arc-en-ciel
    {tex = T.rayon, orient = "radial", ancre = true, taux = 14, vie = {0.5, 0.8}, taille = {6, 9}, tailleFin = {12, 17}, courbeTaille = 0.5, aspect = 0.26, alpha = 170, couleur = {c(255, 60, 70), c(255, 170, 50), c(240, 240, 70), c(70, 255, 130), c(70, 150, 255), c(180, 90, 255)}, orbite = 0, rayon = {0, 0.2}, de = 0.08, a = 1, entree = 0.25, sortie = 0.45},
    {tex = T.etoile, taux = 16, vie = {0.2, 0.5}, taille = {1, 2.2}, alpha = 255, couleur = {c(255, 255, 255)}, rayon = {0.3, 3}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
  },
  ruban = {couleurs = {c(255, 40, 50), c(255, 150, 30), c(255, 240, 50), c(50, 255, 100), c(40, 130, 255), c(160, 60, 255)}, coeur = c(255, 255, 255), duree = 0.15, seuil = 100},
}

L.roses = {
  nom = "Roses écarlates", c1 = c(255, 36, 70), c2 = c(255, 205, 215), fond = c(22, 2, 8),
  lueur = {largeur = 6, alpha = 60, coeur = 1.2, pulse = 0.15},
  lumiere = {force = 1.6, scintille = 0.1},
  sprites = {
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 4, vie = {1.4, 2.0}, taille = {5, 7}, tailleFin = {11, 15}, alpha = 80, couleur = {c(50, 2, 14), c(40, 0, 10)}, vel = Vector(0, 0, 3), velAlea = 2, frein = 0.8, de = 0.1, a = 1, rot = 15, entree = 0, sortie = 1},
    -- pétales de rose qui tournent autour de la lame
    {tex = T.petale, orient = "libre", culbute = 160, add = false, trier = true, taux = 10, tauxVitesse = 0.06, vie = {2.0, 3.0}, taille = {1.8, 2.8}, alpha = 255, couleur = {c(255, 40, 60), c(220, 20, 45), c(255, 70, 90)}, orbite = {1.3, 2.3}, sens = -1, rayon = {2.5, 5}, vRayon = {0.2, 0.8}, vF = {-0.05, 0.05}, gravite = Vector(0, 0, -4), de = 0.05, a = 1, entree = 0.12, sortie = 0.75},
    {tex = T.petaleB, orient = "libre", culbute = 180, add = false, trier = true, taux = 9, tauxVitesse = 0.06, vie = {2.0, 3.0}, taille = {1.6, 2.5}, alpha = 255, couleur = {c(240, 30, 55), c(200, 10, 40)}, orbite = {1.3, 2.3}, sens = -1, rayon = {2.5, 5}, vRayon = {0.2, 0.8}, vF = {-0.05, 0.05}, gravite = Vector(0, 0, -4), de = 0.05, a = 1, entree = 0.12, sortie = 0.75},
    -- épines noires qui sortent de la lame
    {tex = T.epine, orient = "radial", ancre = true, add = false, trier = true, entrelace = true, taux = 6, vie = {1.2, 1.8}, taille = {0, 0}, tailleFin = {3.5, 5}, courbeTaille = 0.3, aspect = 0.6, alpha = 255, couleur = {c(70, 16, 26), c(56, 10, 20)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.1, a = 1, entree = 0.05, sortie = 0.8},
    {tex = T.lueur, taux = 26, vie = {0.4, 0.8}, taille = {5, 8}, alpha = 80, couleur = {c(255, 20, 60)}, rayon = {0, 0.5}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
    {tex = T.etoile, taux = 8, vie = {0.2, 0.45}, taille = {0.8, 1.6}, alpha = 230, couleur = {c(255, 170, 190)}, rayon = {0.3, 2.5}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
  },
  ruban = {couleur = c(255, 36, 70), coeur = c(255, 215, 225), duree = 0.15, seuil = 100},
}

L.venin = {
  nom = "Venin", c1 = c(120, 255, 60), c2 = c(232, 255, 200), fond = c(8, 18, 4),
  lueur = {largeur = 7, alpha = 80, coeur = 1.5, pulse = 0.25},
  lumiere = {force = 1.7, scintille = 0.2},
  sprites = {
    -- vapeurs toxiques violettes
    {tex = T.fumee, grille = 8, anim = true, taux = 8, tauxVitesse = 0.03, vie = {1.2, 1.8}, taille = {4, 6}, tailleFin = {10, 14}, alpha = 170, couleur = {c(110, 40, 150), c(90, 30, 130)}, vel = Vector(0, 0, 6), velAlea = 3, frein = 0.8, de = 0.1, a = 1, rot = 15, entree = 0, sortie = 1},
    {tex = T.fumee, grille = 8, anim = true, taux = 6, vie = {1.0, 1.5}, taille = {3, 5}, tailleFin = {8, 11}, alpha = 70, couleur = {c(70, 160, 30), c(90, 190, 40)}, vel = Vector(0, 0, 8), velAlea = 3, frein = 0.8, rayon = {0, 1}, de = 0.1, a = 1, rot = 20, entree = 0, sortie = 1},
    -- bulles d'acide
    {tex = T.bulle, taux = 26, vie = {0.8, 1.5}, taille = {0.8, 2.0}, alpha = 255, couleur = {c(150, 255, 90), c(190, 255, 120)}, vel = Vector(0, 0, 6), velAlea = 1.5, rayon = {0.3, 2}, lie = 0.5, de = 0.06, a = 1, entree = 0.1, sortie = 0.8},
    -- gouttes de poison
    {tex = T.lueur, orient = "vitesse", etire = 0.014, taux = 16, tauxVitesse = 0.12, vie = {0.6, 1.0}, taille = {0.9, 1.4}, alpha = 255, couleur = {c(160, 255, 80)}, couleurFin = {c(60, 160, 20)}, gravite = Vector(0, 0, -260), velAlea = 3, herite = 0.28, frein = 0.3, rayon = {0, 0.4}, de = 0.1, a = 1, entree = 0, sortie = 0.8},
    {tex = T.lueur, taux = 40, vie = {0.3, 0.6}, taille = {3.5, 5.5}, alpha = 120, couleur = {c(100, 240, 40)}, rayon = {0, 0.4}, lie = 1, de = 0.06, a = 1, entree = 0.3, sortie = 0.5},
  },
  ruban = {couleur = c(120, 255, 60), coeur = c(235, 255, 210), duree = 0.15, seuil = 100},
}
end
if ARK_CATALYSEURS and ARK_CATALYSEURS.T then ARK_CATALYSEURS_LAMES(ARK_CATALYSEURS) end

