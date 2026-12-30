-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_liste_pas.lua
-- EMPREINTES DE PAS (12/11/2026) : ajoutées à ARK_CATALYSEURS.Empreintes, créées par ARK_CATALYSEURS.Nouveau("pas:<id>").
-- Chaque pied posé appelle ARK_CATALYSEURS.Pas(etat, position au sol, lacet du joueur, gauche?) : les couches avec
-- « pas = n » lâchent n sprites à cet endroit. « alignePas » : la texture suit la direction de la marche
-- (orient "sol" obligatoire), le pied gauche est en miroir. Les couches sans « pas » émettent en continu
-- (zone = "pieds" pour un effet sur les pieds pendant la marche).
function ARK_CATALYSEURS_PAS(C)
local T = C.T
local P = C.Empreintes
local function c(r, g, b) return Color(r, g, b) end

-- l'empreinte elle-même : pleine + contour, couleur qui refroidit
local function empreinte(col, fin, alpha, contour, finContour, duree)
  duree = duree or {5.2, 5.8}
  local l = {
    {tex = T.empreinte, orient = "sol", alignePas = true, pas = 1, taux = 0, vie = duree, taille = {16, 16}, alpha = alpha or 210, couleur = {col}, couleurFin = {fin}, entree = 0, sortie = 0.5},
  }
  if contour then
    l[2] = {tex = T.empreinteContour, orient = "sol", alignePas = true, pas = 1, taux = 0, vie = duree, taille = {16, 16}, alpha = 255, couleur = {contour}, couleurFin = {finContour or fin}, hauteurPas = 0.4, entree = 0, sortie = 0.5}
  end
  return l
end
local function avec(liste, ...)
  for _, s in ipairs({...}) do liste[#liste + 1] = s end
  return liste
end
local function def(nom, c1, c2, fond, sprites, x)
  local d = {nom = nom, c1 = c1, c2 = c2, fond = fond, lueur = {largeur = 1.4, alpha = 0, pulse = 0.1}, lumiere = {force = 1.2, scintille = 0.1}, sprites = sprites}
  for k, v in pairs(x or {}) do d[k] = v end
  return d
end

P.feu = def("Pas de feu", c(255, 110, 30), c(255, 220, 160), c(26, 10, 4), avec(empreinte(c(255, 150, 50), c(110, 18, 0), 230, c(255, 210, 120), c(120, 20, 0)),
  {tex = T.flamme, grille = 8, anim = true, orient = "droit", pas = 5, taux = 0, vie = {0.5, 0.85}, taille = {7, 11.2}, tailleFin = {8.4, 13.3}, alpha = 240, couleur = {c(255, 110, 25), c(255, 85, 15)}, vel = Vector(0, 0, 10), dispersion = 3.5, decaleHaut = 0.3, entree = 0, sortie = 1,
    passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(255, 220, 150), alpha = 0.9}}},
  {tex = T.flamme, grille = 8, anim = true, orient = "droit", pas = 3, taux = 0, vie = {1.2, 1.8}, taille = {3.1, 4.5}, tailleFin = {3.4, 5}, alpha = 220, couleur = {c(255, 100, 20)}, vel = Vector(0, 0, 3), dispersion = 3, decaleHaut = 0.3, entree = 0, sortie = 1,
    passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(255, 210, 130), alpha = 0.8}}},
  {tex = T.braise, orient = "vitesse", etire = 0.012, pas = 8, taux = 0, vie = {0.6, 1.2}, taille = {0.8, 1.4}, alpha = 255, couleur = {c(255, 200, 100)}, couleurFin = {c(255, 50, 10)}, vel = Vector(0, 0, 40), velAlea = 18, gravite = Vector(0, 0, 10), frein = 0.8, dispersion = 2, entree = 0, sortie = 0.5},
  {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, pas = 1, taux = 0, vie = {1.2, 1.8}, taille = {7, 9.8}, tailleFin = {16.8, 22.4}, alpha = 110, couleur = {c(40, 34, 30)}, vel = Vector(0, 0, 16), velAlea = 3, dispersion = 2, rot = 20, entree = 0, sortie = 1},
  {tex = T.flamme, grille = 8, anim = true, orient = "droit", zone = "pieds", epaisseur = 2, taux = 40, vie = {0.3, 0.5}, taille = {4.2, 6.3}, tailleFin = {4.9, 7}, alpha = 220, couleur = {c(255, 110, 25)}, vel = Vector(0, 0, 8), decaleHaut = 0.3, entree = 0, sortie = 1,
    passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(255, 220, 150), alpha = 0.8}}}
))

P.givre = def("Pas de givre", c(130, 210, 255), c(236, 248, 255), c(3, 14, 30), avec(empreinte(c(150, 215, 255), c(40, 90, 150), 220, c(220, 245, 255), c(60, 120, 190), {5.4, 6.0}),
  {tex = T.cristal1, orient = "droit", ancre = true, trier = true, pas = 4, taux = 0, vie = {4.8, 5.6}, taille = {0, 0}, tailleFin = {5.6, 9.8}, courbeTaille = 0.12, aspect = 0.45, alpha = 240, couleur = {c(170, 225, 255), c(210, 240, 255)}, dispersion = 4, entree = 0, sortie = 0.7,
    passes = {{tex = T.cristal1, add = false}, {tex = T.cristal1, alpha = 0.6, couleur = c(200, 235, 255)}}},
  {tex = T.fumee, grille = 8, anim = true, pas = 1, taux = 0, vie = {1.2, 1.8}, taille = {8.4, 11.2}, tailleFin = {19.6, 25.2}, alpha = 90, couleur = {c(70, 120, 180)}, vel = Vector(0, 0, 3), velAlea = 6, dispersion = 2, rot = 15, entree = 0, sortie = 1},
  {tex = T.etoile, pas = 5, taux = 0, vie = {0.3, 0.8}, taille = {2.8, 5.6}, alpha = 255, couleur = {c(230, 248, 255)}, dispersion = 5, vel = Vector(0, 0, 4), entree = 0.1, sortie = 0.4},
  {tex = T.flocon, orient = "sol", pas = 2, taux = 0, vie = {4.8, 5.4}, taille = {7, 11.2}, alpha = 220, couleur = {c(200, 235, 255)}, dispersion = 5, rot = 20, hauteurPas = 0.35, entree = 0, sortie = 0.6}
))

P.fleurs = def("Pas fleuris", c(255, 150, 200), c(255, 236, 246), c(18, 10, 18), avec(empreinte(c(120, 200, 110), c(40, 80, 30), 110, nil, nil, {5.2, 5.8}),
  {tex = T.fleur, orient = "sol", add = false, trier = true, pas = 4, taux = 0, vie = {5.0, 5.8}, taille = {0, 0}, tailleFin = {4.9, 7.7}, courbeTaille = 0.12, alpha = 255, couleur = {c(255, 200, 225), c(255, 255, 255), c(255, 225, 140), c(255, 170, 205)}, dispersion = 5, rot = 10, hauteurPas = 0.5, entree = 0, sortie = 0.75},
  {tex = T.feuille1, orient = "sol", add = false, trier = true, pas = 3, taux = 0, vie = {5.0, 5.8}, taille = {0, 0}, tailleFin = {3.5, 4.9}, courbeTaille = 0.12, alpha = 255, couleur = {c(255, 255, 255)}, dispersion = 5, rot = 10, hauteurPas = 0.45, entree = 0, sortie = 0.75},
  {tex = T.petale, orient = "libre", culbute = 200, add = false, trier = true, pas = 3, taux = 0, vie = {1.4, 2.2}, taille = {2.5, 3.6}, alpha = 255, couleur = {c(255, 255, 255)}, vel = Vector(0, 0, 18), velAlea = 6, gravite = Vector(0, 0, -6), frein = 1.2, dispersion = 2, entree = 0, sortie = 0.7},
  {tex = T.lueur, pas = 1, taux = 0, vie = {0.6, 0.9}, taille = {22.4, 28}, alpha = 60, couleur = {c(255, 160, 210)}, dispersion = 1, entree = 0, sortie = 0.4}
))

P.eau = def("Pas sur l'eau", c(70, 170, 255), c(220, 245, 255), c(2, 12, 30), avec(empreinte(c(140, 210, 255), c(20, 60, 120), 210, c(200, 235, 255), c(30, 80, 160), {4.0, 4.6}),
  {tex = T.anneau, orient = "sol", pas = 3, taux = 0, vie = {1.0, 1.6}, taille = {4.2, 5.6}, tailleFin = {33.6, 47.6}, courbeTaille = 0.6, alpha = 220, couleur = {c(170, 225, 255), c(210, 240, 255)}, dispersion = 1, hauteurPas = 0.4, entree = 0, sortie = 0.2},
  {tex = T.goutte, orient = "vitesse", etire = 0.008, pas = 9, taux = 0, vie = {0.5, 0.8}, taille = {1.4, 2.2}, alpha = 240, couleur = {c(200, 240, 255)}, vel = Vector(0, 0, 45), velAlea = 22, gravite = Vector(0, 0, -260), dispersion = 2, entree = 0, sortie = 0.7},
  {tex = T.lueur, orient = "sol", pas = 1, taux = 0, vie = {0.8, 1.2}, taille = {28, 36.4}, alpha = 70, couleur = {c(60, 150, 255)}, hauteurPas = 0.35, entree = 0, sortie = 0.4}
))

P.foudre = def("Pas de foudre", c(100, 180, 255), c(232, 244, 255), c(2, 8, 30), avec(empreinte(c(160, 210, 255), c(30, 70, 200), 200, c(220, 240, 255), c(50, 110, 255), {4.4, 5.0}),
  {tex = T.lueur, pas = 1, taux = 0, vie = {0.12, 0.2}, taille = {36.4, 44.8}, alpha = 220, couleur = {c(120, 190, 255)}, entree = 0, sortie = 0.2},
  {tex = T.braise, orient = "vitesse", etire = 0.014, pas = 14, taux = 0, vie = {0.2, 0.45}, taille = {1, 1.7}, alpha = 255, couleur = {c(220, 240, 255), c(140, 200, 255)}, vel = Vector(0, 0, 30), velAlea = 110, gravite = Vector(0, 0, -200), frein = 2, dispersion = 2, entree = 0, sortie = 0.4},
  {tex = T.etoile, pas = 3, taux = 0, vie = {0.1, 0.25}, taille = {7, 12.6}, alpha = 255, couleur = {c(230, 245, 255)}, dispersion = 4, entree = 0, sortie = 0.4},
  {tex = T.lueur, zone = "pieds", epaisseur = 2.5, taux = 50, vie = {0.05, 0.12}, taille = {4.2, 8.4}, alpha = 220, couleur = {c(130, 200, 255)}, entree = 0, sortie = 0.3}
))

P.lumiere = def("Pas de lumière", c(255, 210, 120), c(255, 250, 230), c(14, 12, 20), avec(empreinte(c(255, 225, 150), c(160, 90, 20), 220, c(255, 245, 210), c(180, 110, 30)),
  {tex = T.rayon, orient = "droit", ancre = true, pas = 1, taux = 0, vie = {0.8, 1.2}, taille = {33.6, 42}, aspect = 0.3, alpha = 110, couleur = {c(255, 225, 160)}, dispersion = 1, entree = 0.1, sortie = 0.4},
  {tex = T.lueur, pas = 8, taux = 0, vie = {1.2, 2.0}, taille = {1.4, 2.5}, alpha = 255, couleur = {c(255, 230, 160), c(255, 245, 210)}, vel = Vector(0, 0, 18), velAlea = 3, frein = 0.5, dispersion = 4, entree = 0.1, sortie = 0.6},
  {tex = T.etoile, pas = 2, taux = 0, vie = {0.3, 0.6}, taille = {5.6, 9.8}, alpha = 255, couleur = {c(255, 248, 225)}, dispersion = 4, entree = 0, sortie = 0.4}
))

P.ombre = def("Pas d'ombre", c(150, 60, 255), c(236, 216, 255), c(10, 4, 20), avec(empreinte(c(150, 60, 255), c(40, 10, 90), 200, c(210, 160, 255), c(70, 20, 150)),
  {tex = T.lueur, orient = "sol", add = false, pas = 1, taux = 0, vie = {4.4, 5.0}, taille = {22.4, 25.2}, alpha = 200, couleur = {c(0, 0, 0)}, hauteurPas = 0.2, entree = 0, sortie = 0.6},
  {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, pas = 3, taux = 0, vie = {1.2, 1.8}, taille = {5.6, 8.4}, tailleFin = {14, 19.6}, alpha = 220, couleur = {c(6, 2, 10), c(12, 4, 20)}, vel = Vector(0, 0, 14), velAlea = 3, frein = 0.6, dispersion = 3, rot = 25, entree = 0, sortie = 1},
  {tex = T.fumee, grille = 8, anim = true, pas = 1, taux = 0, vie = {1.0, 1.5}, taille = {8.4, 11.2}, tailleFin = {16.8, 22.4}, alpha = 140, couleur = {c(100, 30, 200)}, vel = Vector(0, 0, 10), velAlea = 3, dispersion = 2, rot = 25, entree = 0, sortie = 1},
  {tex = T.braise, orient = "vitesse", etire = 0.012, pas = 5, taux = 0, vie = {0.6, 1.1}, taille = {1.1, 1.8}, alpha = 255, couleur = {c(210, 160, 255)}, vel = Vector(0, 0, 30), velAlea = 8, frein = 0.8, dispersion = 3, entree = 0, sortie = 0.5}
))

P.sakura = def("Pas de sakura", c(255, 120, 190), c(255, 228, 242), c(26, 6, 18), avec(empreinte(c(255, 140, 200), c(120, 30, 80), 150, c(255, 210, 235), c(160, 50, 110)),
  {tex = T.petale, orient = "libre", culbute = 200, add = false, trier = true, pas = 7, taux = 0, vie = {1.6, 2.6}, taille = {3.1, 4.8}, alpha = 255, couleur = {c(255, 255, 255), c(255, 235, 245)}, vel = Vector(0, 0, 26), velAlea = 12, gravite = Vector(0, 0, -10), frein = 1.4, dispersion = 2, entree = 0, sortie = 0.75},
  {tex = T.petaleB, orient = "sol", add = false, trier = true, pas = 4, taux = 0, vie = {4.8, 5.4}, taille = {2.8, 4.2}, alpha = 255, couleur = {c(255, 240, 248)}, dispersion = 5, rot = 10, hauteurPas = 0.5, entree = 0, sortie = 0.7},
  {tex = T.lueur, pas = 1, taux = 0, vie = {0.5, 0.8}, taille = {22.4, 28}, alpha = 60, couleur = {c(255, 110, 180)}, entree = 0, sortie = 0.4}
))

P.cosmos = def("Pas cosmiques", c(150, 90, 255), c(240, 226, 255), c(6, 4, 18), avec(empreinte(c(120, 70, 255), c(40, 20, 120), 170, c(220, 200, 255), c(90, 60, 200)),
  {tex = T.fumee, grille = 8, anim = true, pas = 1, taux = 0, vie = {1.6, 2.4}, taille = {11.2, 15.4}, tailleFin = {22.4, 30.8}, alpha = 150, couleur = {c(90, 40, 170), c(170, 40, 150), c(40, 70, 180)}, vel = Vector(0, 0, 4), velAlea = 3, dispersion = 2, rot = 15, entree = 0, sortie = 1},
  {tex = T.etoile, pas = 7, taux = 0, vie = {1.4, 2.4}, taille = {3.5, 7.7}, alpha = 255, couleur = {c(255, 255, 255), c(210, 220, 255), c(255, 210, 245)}, vel = Vector(0, 0, 3), dispersion = 6, clignote = 1.6, clignoteMin = 0.2, entree = 0.1, sortie = 0.6},
  {tex = T.lueur, pas = 14, taux = 0, vie = {1.2, 2}, taille = {0.8, 1.5}, alpha = 255, couleur = {c(255, 255, 255), c(200, 180, 255)}, vel = Vector(0, 0, 8), velAlea = 6, frein = 0.6, dispersion = 4, entree = 0.1, sortie = 0.6}
))

P.lave = def("Pas de lave", c(255, 90, 20), c(255, 214, 120), c(30, 6, 2), avec(empreinte(c(255, 230, 140), c(90, 8, 0), 255, c(255, 160, 50), c(60, 6, 0), {5.6, 6.2}),
  {tex = T.lueur, orient = "sol", pas = 1, taux = 0, vie = {4.2, 4.8}, taille = {28, 33.6}, alpha = 140, couleur = {c(255, 80, 15)}, couleurFin = {c(80, 10, 0)}, hauteurPas = 0.35, entree = 0, sortie = 0.5},
  {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, pas = 2, taux = 0, vie = {1.4, 2.0}, taille = {5.6, 8.4}, tailleFin = {16.8, 22.4}, alpha = 140, couleur = {c(40, 30, 26)}, vel = Vector(0, 0, 16), velAlea = 3, dispersion = 2, rot = 20, entree = 0, sortie = 1},
  {tex = T.flamme, grille = 8, anim = true, orient = "droit", pas = 3, taux = 0, vie = {0.5, 0.8}, taille = {4.2, 7}, tailleFin = {5.6, 8.4}, alpha = 230, couleur = {c(255, 70, 15)}, vel = Vector(0, 0, 6), dispersion = 3, decaleHaut = 0.3, entree = 0, sortie = 1,
    passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(255, 200, 100), alpha = 0.8}}},
  {tex = T.braise, orient = "vitesse", etire = 0.01, pas = 6, taux = 0, vie = {0.8, 1.4}, taille = {1, 1.5}, alpha = 255, couleur = {c(255, 200, 110)}, couleurFin = {c(255, 50, 10)}, vel = Vector(0, 0, 30), velAlea = 12, gravite = Vector(0, 0, 10), frein = 0.9, dispersion = 2, entree = 0, sortie = 0.5}
))

P.kanji = def("Pas de sceaux", c(70, 170, 255), c(226, 245, 255), c(3, 10, 26), avec(empreinte(c(90, 180, 255), c(20, 60, 140), 130, nil, nil, {4.6, 5.2}),
  {tex = T.sceau, orient = "sol", pas = 1, taux = 0, vie = {4.4, 5.0}, taille = {0, 0}, tailleFin = {28, 30.8}, courbeTaille = 0.15, alpha = 255, couleur = {c(100, 195, 255)}, tourne = {30, 45}, sensAlea = true, hauteurPas = 0.45, entree = 0, sortie = 0.6},
  {tex = T.kanji, grille = 4, cases = true, px = 256, pas = 1, taux = 0, vie = {1.4, 2.0}, taille = {8.4, 11.2}, alpha = 250, couleur = {c(170, 225, 255)}, vel = Vector(0, 0, 14), velAlea = 2, frein = 0.6, dispersion = 2, entree = 0.1, sortie = 0.6},
  {tex = T.lueur, pas = 1, taux = 0, vie = {0.5, 0.8}, taille = {30.8, 36.4}, alpha = 70, couleur = {c(50, 140, 255)}, entree = 0, sortie = 0.4}
))

P.neon = def("Pas néon", c(255, 40, 200), c(255, 230, 250), c(10, 4, 24), avec(empreinte(c(255, 40, 200), c(80, 0, 120), 90, c(255, 80, 220), c(60, 30, 200), {4.8, 5.4}),
  {tex = T.empreinteContour, orient = "sol", alignePas = true, pas = 1, taux = 0, vie = {4.8, 5.4}, taille = {19, 19}, alpha = 220, couleur = {c(40, 230, 255)}, couleurFin = {c(20, 40, 160)}, hauteurPas = 0.5, entree = 0, sortie = 0.5},
  {tex = T.cadre, pas = 4, taux = 0, vie = {0.6, 1.1}, taille = {2.8, 4.9}, alpha = 255, couleur = {c(255, 40, 200), c(40, 230, 255)}, vel = Vector(0, 0, 12), velAlea = 3, dispersion = 4, saccade = 0.8, clignote = 5, carre = true, clignoteMin = 0.2, entree = 0, sortie = 0.8},
  {tex = T.lueur, orient = "sol", pas = 1, taux = 0, vie = {0.6, 0.9}, taille = {30.8, 36.4}, alpha = 80, couleur = {c(255, 40, 200)}, hauteurPas = 0.35, entree = 0, sortie = 0.4}
))

P.vent = def("Pas du vent", c(150, 255, 226), c(248, 255, 253), c(4, 18, 20), avec(empreinte(c(150, 255, 226), c(30, 90, 80), 120, c(220, 255, 248), c(40, 120, 100), {3.6, 4.2}),
  {tex = T.croissant, orient = "sol", pas = 2, taux = 0, vie = {0.5, 0.8}, taille = {8.4, 11.2}, tailleFin = {25.2, 33.6}, courbeTaille = 0.5, alpha = 255, couleur = {c(170, 255, 236), c(235, 255, 252)}, tourne = {400, 600}, sensAlea = true, hauteurPas = 0.6, dispersion = 1, entree = 0, sortie = 0.4},
  {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, pas = 2, taux = 0, vie = {0.8, 1.2}, taille = {5.6, 8.4}, tailleFin = {16.8, 22.4}, alpha = 80, couleur = {c(110, 120, 116)}, vel = Vector(0, 0, 8), velAlea = 14, frein = 1.5, dispersion = 2, rot = 60, entree = 0, sortie = 1},
  {tex = T.feuille2, orient = "libre", culbute = 300, add = false, trier = true, pas = 2, taux = 0, vie = {1.2, 1.8}, taille = {3.5, 4.9}, alpha = 255, couleur = {c(220, 255, 220)}, vel = Vector(0, 0, 30), velAlea = 16, gravite = Vector(0, 0, -20), frein = 1.2, dispersion = 2, entree = 0, sortie = 0.7}
))

------------------------------------------------------------------------
-- v2 (12/11/2026) : 12 empreintes de plus
------------------------------------------------------------------------
P.sable = def("Pas de sable", c(255, 190, 90), c(255, 240, 200), c(24, 15, 4), avec(empreinte(c(255, 200, 110), c(110, 70, 20), 170, nil, nil, {5.2, 5.8}),
  {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, pas = 3, taux = 0, vie = {0.9, 1.4}, taille = {6, 8}, tailleFin = {15, 20}, alpha = 140, couleur = {c(190, 150, 90), c(170, 130, 75)}, vel = Vector(0, 0, 10), velAlea = 16, frein = 2, dispersion = 3, rot = 40, entree = 0, sortie = 1},
  {tex = T.lueur, pas = 26, taux = 0, vie = {0.8, 1.4}, taille = {0.7, 1.2}, alpha = 255, couleur = {c(255, 210, 120), c(255, 230, 160)}, vel = Vector(0, 0, 30), velAlea = 26, gravite = Vector(0, 0, -90), frein = 1, dispersion = 2, entree = 0, sortie = 0.6},
  {tex = T.anneau, orient = "sol", pas = 1, taux = 0, vie = {0.6, 0.9}, taille = {4, 5}, tailleFin = {22, 28}, courbeTaille = 0.5, alpha = 160, couleur = {c(255, 210, 140)}, hauteurPas = 0.4, entree = 0, sortie = 0.2}
))

P.cendres = def("Pas de cendres", c(255, 100, 35), c(255, 214, 160), c(22, 12, 8), avec(empreinte(c(255, 120, 40), c(50, 40, 36), 220, c(255, 170, 80), c(40, 30, 26), {5.6, 6.2}),
  {tex = T.paillette, orient = "libre", culbute = 260, add = false, trier = true, pas = 8, taux = 0, vie = {1.6, 2.4}, taille = {1.2, 2.2}, alpha = 250, couleur = {c(128, 122, 116), c(100, 96, 92)}, vel = Vector(0, 0, 22), velAlea = 8, gravite = Vector(0, 0, 3), frein = 0.9, dispersion = 2, entree = 0, sortie = 0.7,
    passes = {{tex = T.paillette, add = false}, {tex = T.paillette, add = true, couleur = c(255, 80, 20), alpha = 0.45}}},
  {tex = T.braise, orient = "vitesse", etire = 0.012, pas = 8, taux = 0, vie = {0.8, 1.4}, taille = {0.8, 1.2}, alpha = 255, couleur = {c(255, 190, 90)}, couleurFin = {c(255, 40, 5)}, vel = Vector(0, 0, 36), velAlea = 14, gravite = Vector(0, 0, 10), frein = 0.9, dispersion = 2, entree = 0, sortie = 0.5},
  {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, pas = 1, taux = 0, vie = {1.4, 2.0}, taille = {6, 8}, tailleFin = {14, 18}, alpha = 140, couleur = {c(80, 75, 72)}, vel = Vector(0, 0, 14), velAlea = 3, dispersion = 2, rot = 20, entree = 0, sortie = 1}
))

P.cristal = def("Pas de cristal", c(255, 90, 210), c(255, 228, 250), c(24, 4, 26), avec(empreinte(c(255, 120, 220), c(90, 20, 90), 150, c(255, 200, 245), c(120, 40, 120)),
  {tex = T.cristal1, orient = "droit", ancre = true, trier = true, pas = 4, taux = 0, vie = {4.6, 5.4}, taille = {0, 0}, tailleFin = {6, 10}, courbeTaille = 0.1, aspect = 0.45, alpha = 240, couleur = {c(255, 140, 225), c(240, 120, 255), c(255, 170, 235)}, dispersion = 4, entree = 0, sortie = 0.8,
    passes = {{tex = T.cristal1, add = false}, {tex = T.cristal1, alpha = 0.6, couleur = c(255, 200, 245)}}},
  {tex = T.etoile, pas = 4, taux = 0, vie = {0.3, 0.7}, taille = {3, 6}, alpha = 255, couleur = {c(255, 170, 240), c(200, 170, 255), c(170, 230, 255)}, dispersion = 5, entree = 0, sortie = 0.4}
))

P.papillons = def("Pas de papillons", c(170, 110, 255), c(242, 228, 255), c(10, 6, 24), avec(empreinte(c(170, 120, 255), c(50, 20, 120), 170, c(220, 190, 255), c(80, 40, 160)),
  {tex = T.papillon, grille = 4, boucle = 18, px = 256, orient = "vitesse", etire = 0, pas = 2, taux = 0, vie = {2.0, 2.8}, taille = {6, 8}, alpha = 255, couleur = {c(180, 120, 255), c(130, 150, 255), c(220, 150, 255)}, vel = Vector(0, 0, 22), velAlea = 12, frein = 0.6, dispersion = 2, entree = 0.05, sortie = 0.75,
    passes = {{tex = T.lueur, echelle = 0.9, couleur = c(110, 60, 255), alpha = 0.35}, {tex = T.papillon}}},
  {tex = T.etoile, pas = 5, taux = 0, vie = {0.6, 1.2}, taille = {1.6, 3}, alpha = 240, couleur = {c(220, 180, 255)}, vel = Vector(0, 0, 10), velAlea = 6, dispersion = 3, clignote = 3, clignoteMin = 0.2, entree = 0.1, sortie = 0.5}
))

P.lucioles = def("Pas de lucioles", c(190, 255, 80), c(250, 255, 200), c(3, 12, 14), avec(empreinte(c(190, 255, 90), c(40, 80, 20), 150, nil, nil),
  {tex = T.lueur, pas = 4, taux = 0, vie = {2.4, 3.6}, taille = {5, 7}, alpha = 255, couleur = {c(170, 255, 60), c(210, 255, 90)}, vel = Vector(0, 0, 9), velAlea = 6, frein = 0.5, dispersion = 3, clignote = 0.8, clignoteMin = 0.05, entree = 0.1, sortie = 0.75,
    passes = {{tex = T.lueur, alpha = 0.7}, {tex = T.lueur, echelle = 0.28, couleur = c(255, 255, 225)}}},
  {tex = T.lueur, orient = "sol", pas = 1, taux = 0, vie = {0.8, 1.2}, taille = {22, 26}, alpha = 50, couleur = {c(140, 230, 60)}, hauteurPas = 0.35, entree = 0, sortie = 0.4}
))

P.neige = def("Pas de neige", c(200, 225, 255), c(250, 252, 255), c(8, 14, 28), avec(empreinte(c(225, 240, 255), c(90, 120, 170), 230, nil, nil, {5.6, 6.2}),
  {tex = T.fumee, grille = 8, anim = true, pas = 2, taux = 0, vie = {0.8, 1.2}, taille = {5, 7}, tailleFin = {13, 17}, alpha = 120, couleur = {c(120, 140, 170)}, vel = Vector(0, 0, 10), velAlea = 12, frein = 2, dispersion = 2, rot = 30, entree = 0, sortie = 1},
  {tex = T.lueur, pas = 18, taux = 0, vie = {0.8, 1.4}, taille = {0.8, 1.4}, alpha = 255, couleur = {c(240, 248, 255)}, vel = Vector(0, 0, 32), velAlea = 20, gravite = Vector(0, 0, -70), frein = 1, dispersion = 2, entree = 0, sortie = 0.6},
  {tex = T.flocon, orient = "libre", culbute = 60, pas = 2, taux = 0, vie = {1.4, 2.2}, taille = {4, 6}, alpha = 240, couleur = {c(235, 245, 255)}, vel = Vector(0, 0, 18), velAlea = 8, gravite = Vector(0, 0, -10), frein = 1, dispersion = 2, entree = 0.1, sortie = 0.7}
))

P.bulles = def("Pas de bulles", c(110, 200, 255), c(236, 250, 255), c(3, 14, 32), avec(empreinte(c(120, 200, 255), c(20, 60, 130), 140, c(200, 235, 255), c(30, 80, 160)),
  {tex = T.bulle, pas = 5, taux = 0, vie = {1.6, 2.6}, taille = {2.5, 5}, alpha = 255, couleur = {c(255, 255, 255)}, vel = Vector(0, 0, 14), velAlea = 5, frein = 0.6, dispersion = 3, entree = 0.1, sortie = 0.8},
  {tex = T.anneau, orient = "sol", pas = 1, taux = 0, vie = {0.7, 1.0}, taille = {4, 5}, tailleFin = {20, 26}, courbeTaille = 0.5, alpha = 180, couleur = {c(170, 225, 255)}, hauteurPas = 0.4, entree = 0, sortie = 0.2}
))

P.flammes_noires = def("Pas d'Amaterasu", c(150, 50, 255), c(236, 210, 255), c(18, 5, 32), avec(empreinte(c(160, 60, 255), c(40, 10, 90), 210, c(215, 165, 255), c(70, 20, 150), {5.6, 6.2}),
  {tex = T.flamme, grille = 8, anim = true, orient = "droit", trier = true, pas = 4, taux = 0, vie = {0.6, 0.95}, taille = {6, 9}, tailleFin = {7, 11}, alpha = 255, couleur = {c(175, 85, 255), c(195, 110, 255)}, vel = Vector(0, 0, 9), dispersion = 3.5, decaleHaut = 0.3, entree = 0, sortie = 1,
    passes = {{tex = T.bord, echelle = 1.07}, {tex = T.corps, add = false, couleur = c(8, 2, 14)}, {tex = T.flamme, couleur = c(70, 18, 130), alpha = 0.45}}},
  {tex = T.flamme, grille = 8, anim = true, orient = "droit", pas = 3, taux = 0, vie = {0.6, 0.9}, taille = {9, 12}, tailleFin = {11, 14}, alpha = 170, couleur = {c(120, 30, 230)}, vel = Vector(0, 0, 8), dispersion = 3, decaleHaut = 0.3, entree = 0, sortie = 1},
  {tex = T.flamme, grille = 8, anim = true, orient = "droit", trier = true, pas = 3, taux = 0, vie = {1.6, 2.4}, taille = {3, 4}, tailleFin = {3.4, 4.6}, alpha = 255, couleur = {c(180, 90, 255)}, vel = Vector(0, 0, 3), dispersion = 3, decaleHaut = 0.3, entree = 0, sortie = 1,
    passes = {{tex = T.bord, echelle = 1.07}, {tex = T.corps, add = false, couleur = c(8, 2, 14)}}}
))

P.erables = def("Pas d'automne", c(255, 110, 40), c(255, 222, 165), c(28, 10, 4), avec(empreinte(c(255, 140, 50), c(100, 30, 10), 120, nil, nil),
  {tex = T.erable, orient = "libre", culbute = 260, add = false, trier = true, pas = 4, taux = 0, vie = {1.6, 2.4}, taille = {4, 6}, alpha = 255, couleur = {c(235, 60, 25), c(250, 110, 30), c(255, 165, 45), c(205, 38, 28)}, vel = Vector(0, 0, 30), velAlea = 14, gravite = Vector(0, 0, -16), frein = 1.4, dispersion = 2, entree = 0, sortie = 0.75},
  {tex = T.erable, orient = "sol", add = false, trier = true, pas = 3, taux = 0, vie = {4.6, 5.4}, taille = {4, 6}, alpha = 255, couleur = {c(235, 60, 25), c(250, 110, 30), c(255, 165, 45)}, dispersion = 5, rot = 10, hauteurPas = 0.5, entree = 0, sortie = 0.7}
))

P.sharingan = def("Pas du Sharingan", c(255, 20, 32), c(255, 196, 196), c(24, 2, 4), avec(empreinte(c(255, 30, 40), c(70, 0, 6), 190, c(255, 120, 120), c(90, 0, 8)),
  {tex = T.sharingan, orient = "sol", pas = 1, taux = 0, vie = {4.4, 5.0}, taille = {0, 0}, tailleFin = {24, 26}, courbeTaille = 0.12, alpha = 255, couleur = {c(255, 30, 40)}, tourne = {-140, -100}, hauteurPas = 0.45, entree = 0, sortie = 0.6},
  {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, pas = 1, taux = 0, vie = {1.2, 1.8}, taille = {6, 8}, tailleFin = {13, 17}, alpha = 140, couleur = {c(20, 3, 6)}, vel = Vector(0, 0, 12), velAlea = 3, dispersion = 2, rot = 20, entree = 0, sortie = 1},
  {tex = T.lueur, pas = 1, taux = 0, vie = {0.5, 0.8}, taille = {22, 26}, alpha = 70, couleur = {c(255, 20, 30)}, entree = 0, sortie = 0.4}
))

P.rinnegan = def("Pas du Rinnegan", c(170, 125, 255), c(242, 234, 255), c(12, 8, 26), avec(empreinte(c(180, 140, 255), c(50, 30, 120), 190, c(225, 210, 255), c(80, 60, 170)),
  {tex = T.anneau, orient = "sol", pas = 4, taux = 0, vie = {1.4, 2.6}, taille = {3, 5}, tailleFin = {26, 40}, courbeTaille = 0.7, alpha = 220, couleur = {c(180, 140, 255), c(205, 175, 255)}, hauteurPas = 0.4, entree = 0.05, sortie = 0.25},
  {tex = T.braise, orient = "vitesse", etire = 0.012, pas = 8, taux = 0, vie = {0.4, 0.7}, taille = {0.8, 1.2}, alpha = 255, couleur = {c(230, 215, 255)}, vel = Vector(0, 0, 20), velAlea = 30, frein = 2.5, dispersion = 2, entree = 0, sortie = 0.5},
  {tex = T.roche3, orient = "libre", culbute = 80, add = false, trier = true, pas = 2, taux = 0, vie = {1.6, 2.4}, taille = {1.6, 2.6}, alpha = 255, couleur = {c(170, 160, 190)}, vel = Vector(0, 0, 14), velAlea = 4, frein = 0.8, dispersion = 4, entree = 0.1, sortie = 0.8}
))

P.or_pur = def("Pas d'or", c(255, 190, 70), c(255, 246, 212), c(22, 14, 4), avec(empreinte(c(255, 215, 120), c(140, 90, 20), 240, c(255, 245, 200), c(160, 110, 30)),
  {tex = T.paillette, orient = "libre", culbute = 220, add = false, trier = true, pas = 6, taux = 0, vie = {1.6, 2.6}, taille = {1.6, 2.6}, alpha = 255, couleur = {c(255, 200, 90), c(255, 215, 120), c(240, 178, 70)}, vel = Vector(0, 0, 26), velAlea = 10, gravite = Vector(0, 0, -12), frein = 1.2, dispersion = 2, entree = 0, sortie = 0.7,
    passes = {{tex = T.paillette, add = false}, {tex = T.paillette, add = true, alpha = 0.4, couleur = c(255, 220, 140)}}},
  {tex = T.etoile, pas = 4, taux = 0, vie = {0.3, 0.7}, taille = {3, 6}, alpha = 255, couleur = {c(255, 240, 200)}, dispersion = 4, clignote = 4, clignoteMin = 0.3, entree = 0, sortie = 0.4},
  {tex = T.lueur, orient = "sol", pas = 1, taux = 0, vie = {1.0, 1.4}, taille = {22, 26}, alpha = 70, couleur = {c(255, 170, 50)}, hauteurPas = 0.35, entree = 0, sortie = 0.4}
))

-- Noël (07/12/2026) : exclusif au calendrier de l'Avent, jamais vendu. Empreinte rouge à contour doré, étoiles
-- dorées qui jaillissent à chaque pas, flocons, lueur rouge au sol. v2 (même jour, comme l'aura) : une VRAIE boule
-- de Noël rouge ou dorée, ou un vrai sucre d'orge (modèles de l'article 10), jaillit de l'empreinte en tournant.
local MN = "models/slayn/arkaia/arkaia_noel_"
local OR_PAILLETE = "slayn/arkaia/arkaia_noel_decoupes/gold_star"
P.noel = def("Pas de Noël", c(225, 40, 50), c(255, 226, 150), c(26, 4, 6), avec(empreinte(c(225, 40, 50), c(110, 10, 16), 235, c(255, 210, 110), c(150, 90, 20)),
  {tex = T.lueur, orient = "sol", pas = 1, taux = 0, vie = {0.6, 1.0}, taille = {12, 16}, alpha = 110, couleur = {c(230, 50, 50)}, dispersion = 0.5, entree = 0, sortie = 0.6},
  {tex = T.etoile, pas = 6, taux = 0, vie = {0.5, 0.9}, taille = {2.5, 4.5}, alpha = 255, couleur = {c(255, 214, 110), c(255, 236, 170)}, vel = Vector(0, 0, 26), velAlea = 14, gravite = Vector(0, 0, -30), frein = 1.2, dispersion = 2, clignote = 2, clignoteMin = 0.3, entree = 0, sortie = 0.6},
  {tex = T.flocon, orient = "libre", culbute = 60, pas = 2, taux = 0, vie = {1.4, 2.2}, taille = {4, 6}, alpha = 240, couleur = {c(236, 246, 255)}, vel = Vector(0, 0, 18), velAlea = 8, gravite = Vector(0, 0, -10), frein = 1, dispersion = 2, entree = 0.1, sortie = 0.7}
), {
  modelesPas = {chance = 0.75,
    {mdl = MN .. "ornements/arkaia_noel_ornements.mdl", skin = 0, taille = 9.5, vie = 1.2, monte = 24, tourne = 220, lueur = Color(255, 50, 50, 120)},
    {mdl = MN .. "boule_5/arkaia_noel_boule_5.mdl", skin = 1, sous = {[0] = OR_PAILLETE, [1] = OR_PAILLETE}, taille = 9.5, vie = 1.2, monte = 24, tourne = -220, lueur = Color(255, 190, 70, 120)},
    {mdl = MN .. "sucre_orge/arkaia_noel_sucre_orge.mdl", taille = 14, vie = 1.2, monte = 20, tourne = 260, roulis = 90, lueur = Color(255, 80, 80, 80)},
  },
})

end
if ARK_CATALYSEURS and ARK_CATALYSEURS.T then ARK_CATALYSEURS_PAS(ARK_CATALYSEURS) end

