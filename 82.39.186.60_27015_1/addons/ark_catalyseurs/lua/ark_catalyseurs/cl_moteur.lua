-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_moteur.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- CATALYSEURS DE KATANA : moteur d'effets de lame (v2, 11/11/2026 ; en jeu le 14/11/2026).
-- C'est le moteur du studio de rendu des vidéos de la boutique, à l'identique : même code, mêmes
-- définitions, mêmes textures. Seuls changent en jeu : l'émetteur de particules du moteur, créé
-- seulement pour les définitions qui en ont (« particules »), la charge (C.Nouveau(...).charge,
-- multiplie les débits au loin) et le mode empreintes (pas de lueur de lame).
-- Un catalyseur = une aura permanente sur la lame + une traînée quand la lame bouge vite.
-- Le moteur ne connaît que deux points : la base de la lame (garde) et la pointe, mis à jour chaque image.
-- Il marche donc pour n'importe quel katana, peu importe son modèle ou sa hitbox.
--   local etat = ARK_CATALYSEURS.Nouveau("foudre_ecarlate")
--   ARK_CATALYSEURS.Maj(etat, base, pointe, tranchant, dt)   -- chaque image
--   ARK_CATALYSEURS.Dessiner(etat)                           -- dans un contexte 3D (cam.Start3D / PostPlayerDraw)
-- v2 : sprites maison (planches animées 8x8, sprites collés à la lame, orientations, couleur dans le temps,
-- rafales synchronisées, orbes) en plus des particules du jeu, des éclairs, des hélices et du ruban.
ARK_CATALYSEURS = ARK_CATALYSEURS or {}
local C = ARK_CATALYSEURS

local function M(chemin, repli)
  local m = Material(chemin)
  if (not m or m:IsError()) and repli then m = Material(repli) end
  return m
end
-- Matériaux additifs qui prennent la couleur des sommets (les beams du jeu de base restent blancs sinon).
local function texDe(nom, repli)
  local m = Material(nom); local t = m and not m:IsError() and m:GetTexture("$basetexture")
  return (t and not t:IsError()) and t:GetName() or repli
end
local function additif(nom, tex) return CreateMaterial(nom, "UnlitGeneric", {["$basetexture"] = tex, ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1"}) end
local TEX_GLOW = texDe("sprites/light_glow02_add", "sprites/light_glow02")
local MAT = {
  glow = M("sprites/light_glow02_add"),
  -- beam doux : on lit la colonne centrale de la texture de lueur (texcoord 0.5) → trait lumineux à bords fondus
  beam = additif("arkcat_beam2", TEX_GLOW),
  lueur = additif("arkcat_lueur2", TEX_GLOW),
}
C.MAT = MAT
local BLANC_ADD = CreateMaterial("arkcat_blanc_add2", "UnlitGeneric", {["$basetexture"] = "vgui/white", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1"})
local BLANC_SOMBRE = CreateMaterial("arkcat_blanc_sombre", "UnlitGeneric", {["$basetexture"] = "vgui/white", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1"})

local FUMEE = {}
for i = 1, 9 do FUMEE[i] = "particle/smokesprites_000" .. i end
local ETINCELLE = {"effects/spark"}
local LUEUR = {"sprites/light_glow02_add"}
-- L'article Workshop ne livre que les .vtf (pas de .vmt) : un CHEMIN donné au ParticleEmitter se
-- dessinait OPAQUE, en carrés noirs avec l'étoile au milieu (retour de Slayn en jeu, 16/11, Givre
-- éternel). On crée les matériaux comme les .vmt du studio (UnlitGeneric, couleur et alpha des
-- sommets, translucide ; additif pour les lueurs).
local function matEmetteur(nom, add)
  return CreateMaterial("arkcat_em_" .. nom, "UnlitGeneric", {["$basetexture"] = "slayn/arkaia/arkaia_catalyseurs/" .. nom,
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$additive"] = add and "1" or "0"})
end
local SAKURA = {matEmetteur("petale_2"), matEmetteur("petale_3"), matEmetteur("petale_6")}
local ETOILE = {matEmetteur("etoile", true)}
local ECLAT = {matEmetteur("eclat", true)}

local function rnd(a, b) return a + math.random() * (b - a) end
local function val(x) if istable(x) and not IsColor(x) then return rnd(x[1], x[2]) end return x end
local function choisir(t) return t[math.random(#t)] end
local function sphere(r) local v = VectorRand(); v:Normalize(); return v * (r * math.random() ^ 0.5) end
local HAUT = Vector(0, 0, 1)
local VIDE = {}   -- liste vide partagée, jamais remplie

-- textures maison (planches 8x8 et sprites simples)
local T = {
  flamme = "slayn/arkaia/arkaia_catalyseurs/flamme_anim", coeur = "slayn/arkaia/arkaia_catalyseurs/flamme_anim_coeur", corps = "slayn/arkaia/arkaia_catalyseurs/flamme_anim_corps", bord = "slayn/arkaia/arkaia_catalyseurs/flamme_anim_bord",
  fumee = "slayn/arkaia/arkaia_catalyseurs/fumee_anim", lueur = "slayn/arkaia/arkaia_catalyseurs/lueur_douce", etoile = "slayn/arkaia/arkaia_catalyseurs/etoile", goutte = "slayn/arkaia/arkaia_catalyseurs/goutte",
  anneau = "slayn/arkaia/arkaia_catalyseurs/anneau", rayon = "slayn/arkaia/arkaia_catalyseurs/rayon", braise = "slayn/arkaia/arkaia_catalyseurs/braise", horloge = "slayn/arkaia/arkaia_catalyseurs/horloge",
  plume = "slayn/arkaia/arkaia_catalyseurs/plume", feuille1 = "slayn/arkaia/arkaia_catalyseurs/feuille_1", feuille2 = "slayn/arkaia/arkaia_catalyseurs/feuille_2",
  roche1 = "slayn/arkaia/arkaia_catalyseurs/roche_1", roche2 = "slayn/arkaia/arkaia_catalyseurs/roche_2", roche3 = "slayn/arkaia/arkaia_catalyseurs/roche_3",
  cristal1 = "slayn/arkaia/arkaia_catalyseurs/cristal_1", cristal2 = "slayn/arkaia/arkaia_catalyseurs/cristal_2", eclat = "slayn/arkaia/arkaia_catalyseurs/eclat",
  -- v3 (12/11/2026)
  croissant = "slayn/arkaia/arkaia_catalyseurs/croissant", trait = "slayn/arkaia/arkaia_catalyseurs/trait", papillon = "slayn/arkaia/arkaia_catalyseurs/papillon_anim",
  tomoe = "slayn/arkaia/arkaia_catalyseurs/tomoe", tomoeHalo = "slayn/arkaia/arkaia_catalyseurs/tomoe_halo", sceau = "slayn/arkaia/arkaia_catalyseurs/sceau", kanji = "slayn/arkaia/arkaia_catalyseurs/kanji",
  flocon = "slayn/arkaia/arkaia_catalyseurs/flocon", erable = "slayn/arkaia/arkaia_catalyseurs/erable", carre = "slayn/arkaia/arkaia_catalyseurs/carre", cadre = "slayn/arkaia/arkaia_catalyseurs/cadre",
  bulle = "slayn/arkaia/arkaia_catalyseurs/bulle", paillette = "slayn/arkaia/arkaia_catalyseurs/paillette", epine = "slayn/arkaia/arkaia_catalyseurs/epine", enso = "slayn/arkaia/arkaia_catalyseurs/enso",
  empreinte = "slayn/arkaia/arkaia_catalyseurs/empreinte", empreinteContour = "slayn/arkaia/arkaia_catalyseurs/empreinte_contour", fleur = "slayn/arkaia/arkaia_catalyseurs/fleur", sharingan = "slayn/arkaia/arkaia_catalyseurs/sharingan", corbeau = "slayn/arkaia/arkaia_catalyseurs/corbeau_anim", spirale = "slayn/arkaia/arkaia_catalyseurs/spirale",
  tache = "slayn/arkaia/arkaia_catalyseurs/tache", petale = "slayn/arkaia/arkaia_catalyseurs/petale_2", petaleB = "slayn/arkaia/arkaia_catalyseurs/petale_3", petaleC = "slayn/arkaia/arkaia_catalyseurs/petale_6",
  -- v5 (16/11/2026)
  koi = "slayn/arkaia/arkaia_catalyseurs/koi_anim", grue = "slayn/arkaia/arkaia_catalyseurs/grue_anim", lanterne = "slayn/arkaia/arkaia_catalyseurs/lanterne", glycine = "slayn/arkaia/arkaia_catalyseurs/glycine",
  lotus = "slayn/arkaia/arkaia_catalyseurs/lotus", cercle = "slayn/arkaia/arkaia_catalyseurs/cercle_runique", meduse = "slayn/arkaia/arkaia_catalyseurs/meduse_anim", arcSolaire = "slayn/arkaia/arkaia_catalyseurs/arc_solaire",
  chaine = "slayn/arkaia/arkaia_catalyseurs/chaine", ecailles = "slayn/arkaia/arkaia_catalyseurs/ecailles", volute = "slayn/arkaia/arkaia_catalyseurs/volute2", comete = "slayn/arkaia/arkaia_catalyseurs/comete",
}
C.T = T
-- Point de la lame à la fraction f (0 = garde, 1 = pointe). Lame courbe (15/11/2026) :
-- e.courbe = flèche au milieu (posée par le rendu en jeu), parabole de la garde à la pointe.
local function surLame(e, f)
  local p = e.base + (e.pointe - e.base) * f
  if e.courbe then p = p + e.courbe * (4 * f * (1 - f)) end
  return p
end
C.SurLame = surLame
-- Lame plus large qu'un katana (couperet, grande lame) : un point au hasard sur sa largeur,
-- posé sur l'une ou l'autre FACE (la lame opaque cacherait ce qui naît dans son plan).
local function decalLarg(e)
  if not e.largeurLame then return vector_origin end
  local v = e.dirLarg * ((math.random() - 0.5) * e.largeurLame)
  if e.dirNorm then v = v + e.dirNorm * ((math.random() < 0.5 and -1 or 1) * (e.demiEpaisseur or 0.8)) end
  return v
end
local BEAM_SOMBRE = CreateMaterial("arkcat_beam_sombre", "UnlitGeneric", {["$basetexture"] = "slayn/arkaia/arkaia_catalyseurs/lueur_douce", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1"})

------------------------------------------------------------------------
-- Les catalyseurs
------------------------------------------------------------------------
-- Couche de sprites : tex (+ grille 8 et anim pour les planches), passes {tex, add, couleur, alpha, echelle},
-- emission : taux, tauxVitesse, de/a (le long de la lame), rayon (autour de l'axe), decaleHaut, dispersion,
-- mouvement : vel, velAlea, radial, tangent, axial, herite, gravite, frein, attire, lie (suit la lame),
--             orbite (rad/s, collé à la lame), vRayon, vF,
-- vie, taille/tailleFin (courbeTaille), alpha, entree/sortie (fondu), couleur/couleurFin,
-- orient : camera | droit (debout, penche) | vitesse (etire) | libre (culbute) | axe (anneau autour de la lame) | radial (ancre bas)
C.Liste = {
  foudre_ecarlate = {
    nom = "Foudre écarlate", c1 = Color(255, 34, 46), c2 = Color(255, 214, 214), fond = Color(26, 4, 8),
    lueur = {largeur = 7, alpha = 95, coeur = 1.6, pulse = 0.35},
    eclairs = {n = 5, freq = 30, amp = 1.05, branches = 2, decharge = {tous = {0.9, 1.7}, n = 6, portee = 24, duree = 0.16}},
    lumiere = {force = 2.4, scintille = 0.6},
    particules = {
      {mat = ETINCELLE, taux = 26, tauxVitesse = 0.05, vie = {0.18, 0.42}, taille = {0.6, 1.2}, tailleFin = 0, alpha = {255, 0}, couleur = {Color(255, 120, 120), Color(255, 240, 240)}, velAlea = 70, gravite = Vector(0, 0, -260), etire = 7, air = 30, de = 0.15, a = 1},
      {mat = LUEUR, taux = 14, vie = {0.25, 0.6}, taille = {2, 4}, tailleFin = 0, alpha = {200, 0}, couleur = {Color(255, 40, 50)}, velAlea = 6, gravite = Vector(0, 0, 25), de = 0.1, a = 1},
      {mat = FUMEE, taux = 4, tauxVitesse = 0.12, vie = {0.6, 1.2}, taille = {2, 4}, tailleFin = {10, 18}, alpha = {70, 0}, couleur = {Color(70, 8, 12)}, velAlea = 6, herite = 0.12, gravite = Vector(0, 0, 18), air = 80, de = 0.2, a = 1, sombre = true},
    },
    ruban = {couleur = Color(255, 40, 50), coeur = Color(255, 220, 220), duree = 0.13, seuil = 120},
  },
  chidori = {
    nom = "Chidori", c1 = Color(70, 150, 255), c2 = Color(228, 242, 255), fond = Color(2, 8, 30),
    lueur = {largeur = 8, alpha = 110, coeur = 1.8, pulse = 0.4},
    eclairs = {n = 8, freq = 36, amp = 1.25, branches = 5, decharge = {tous = {0.45, 0.9}, n = 5, portee = 20, duree = 0.12}},
    lumiere = {force = 2.6, scintille = 0.7},
    sprites = {
      {tex = T.lueur, taux = 30, vie = {0.08, 0.2}, taille = {3, 7}, alpha = {120, 200}, couleur = {Color(90, 160, 255)}, de = 0.1, a = 1, rayon = {0, 1}, lie = 1, entree = 0, sortie = 0.3},
      {tex = T.braise, orient = "vitesse", etire = 0.014, taux = 40, tauxVitesse = 0.06, vie = {0.12, 0.32}, taille = {0.25, 0.45}, alpha = 255, couleur = {Color(200, 230, 255), Color(120, 180, 255)}, velAlea = 90, gravite = Vector(0, 0, -200), frein = 2, de = 0.1, a = 1, entree = 0, sortie = 0.4},
      {tex = T.etoile, taux = 12, vie = {0.06, 0.16}, taille = {2, 4}, alpha = 255, couleur = {Color(220, 240, 255)}, de = 0.2, a = 1, rayon = {0.5, 2}, lie = 1, entree = 0, sortie = 0.5},
    },
    ruban = {couleur = Color(70, 150, 255), coeur = Color(235, 245, 255), duree = 0.13, seuil = 110},
  },
  brasier = {
    nom = "Brasier", c1 = Color(255, 118, 24), c2 = Color(255, 232, 160), fond = Color(30, 10, 2),
    lueur = {largeur = 8, alpha = 70, coeur = 1.4, pulse = 0.2},
    lumiere = {force = 2.1, scintille = 0.35},
    sprites = {
      -- fumée chaude au-dessus des flammes (dessinée en premier, derrière)
      {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 5, tauxVitesse = 0.02, vie = {1.1, 1.7}, taille = {6, 8}, tailleFin = {12, 16}, alpha = 70, couleur = {Color(46, 30, 22), Color(36, 24, 18)}, vel = Vector(0, 0, 18), velAlea = 3, frein = 0.7, decaleHaut = 0.9, de = 0.2, a = 1, rot = 20, entree = 0, sortie = 1},
      -- grandes flammes animées qui partent de la lame et restent en arrière pendant les coups
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 46, tauxVitesse = 0.1, vie = {0.5, 0.8}, taille = {4.4, 6.2}, tailleFin = {5.4, 7.6}, alpha = 235, couleur = {Color(255, 112, 26), Color(255, 92, 18), Color(255, 132, 36)}, vel = Vector(0, 0, 12), velAlea = 1.5, herite = 0.04, lie = 0.82, decaleHaut = 0.34, rayon = {0, 0.5}, de = 0.1, a = 1, entree = 0, sortie = 1,
        passes = {{tex = T.flamme}, {tex = T.coeur, couleur = Color(255, 220, 140), alpha = 0.95}}},
      -- petites flammes serrées sur le tranchant
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 60, tauxVitesse = 0.05, vie = {0.32, 0.5}, taille = {2.0, 2.8}, tailleFin = {2.4, 3.4}, alpha = 255, couleur = {Color(255, 140, 40), Color(255, 120, 30)}, vel = Vector(0, 0, 6), lie = 0.95, decaleHaut = 0.3, rayon = {0, 0.3}, de = 0.08, a = 1, entree = 0, sortie = 1,
        passes = {{tex = T.flamme}, {tex = T.coeur, couleur = Color(255, 236, 180)}}},
      -- braises
      {tex = T.braise, orient = "vitesse", etire = 0.01, taux = 22, tauxVitesse = 0.06, vie = {0.7, 1.5}, taille = {0.3, 0.55}, alpha = 255, couleur = {Color(255, 200, 100), Color(255, 170, 70)}, couleurFin = {Color(255, 60, 10)}, vel = Vector(0, 0, 26), velAlea = 14, gravite = Vector(0, 0, 14), frein = 1.0, herite = 0.12, de = 0.15, a = 1, entree = 0.05, sortie = 0.55},
    },
    ruban = {couleur = Color(255, 120, 25), coeur = Color(255, 240, 190), duree = 0.13, seuil = 110},
  },
  flamme_noire = {
    nom = "Flamme noire", c1 = Color(140, 40, 255), c2 = Color(235, 205, 255), fond = Color(22, 5, 38),
    lueur = {largeur = 7, alpha = 55, coeur = 1.0, pulse = 0.25},
    lumiere = {force = 1.5, scintille = 0.3},
    sprites = {
      -- fumée noire
      {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 6, tauxVitesse = 0.03, vie = {1.2, 1.8}, taille = {6, 8}, tailleFin = {13, 18}, alpha = 150, couleur = {Color(8, 2, 14), Color(14, 4, 22)}, vel = Vector(0, 0, 16), velAlea = 3, frein = 0.7, decaleHaut = 0.9, de = 0.2, a = 1, rot = 20, entree = 0, sortie = 1},
      -- lueur violette derrière les flammes
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 50, tauxVitesse = 0.08, vie = {0.55, 0.85}, taille = {7.5, 10}, tailleFin = {9, 12}, alpha = 170, couleur = {Color(120, 30, 230), Color(150, 40, 255)}, vel = Vector(0, 0, 8), lie = 0.85, decaleHaut = 0.3, rayon = {0, 0.5}, de = 0.08, a = 1, entree = 0, sortie = 1},
      -- grandes flammes noires (derrière)
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, trier = true, taux = 34, tauxVitesse = 0.06, vie = {0.55, 0.85}, taille = {5.2, 7}, tailleFin = {6.5, 8.6}, alpha = 255, couleur = {Color(170, 80, 255), Color(190, 100, 255)}, vel = Vector(0, 0, 9), velAlea = 1.5, herite = 0.04, lie = 0.85, decaleHaut = 0.27, rayon = {0, 0.6}, de = 0.1, a = 1, entree = 0, sortie = 1,
        passes = {{tex = T.bord, echelle = 1.07}, {tex = T.corps, add = false, couleur = Color(9, 2, 16)}, {tex = T.flamme, couleur = Color(70, 18, 130), alpha = 0.45}}},
      -- flammes noires serrées, enracinées dans la lame (devant)
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, trier = true, taux = 120, tauxVitesse = 0.12, vie = {0.4, 0.65}, taille = {2.6, 4}, tailleFin = {3.2, 4.8}, alpha = 255, couleur = {Color(180, 90, 255), Color(200, 120, 255)}, vel = Vector(0, 0, 6), velAlea = 1, herite = 0.04, lie = 0.9, decaleHaut = 0.24, rayon = {0, 0.35}, de = 0.06, a = 1, entree = 0, sortie = 1,
        passes = {{tex = T.bord, echelle = 1.07}, {tex = T.corps, add = false, couleur = Color(9, 2, 16)}, {tex = T.flamme, couleur = Color(70, 18, 130), alpha = 0.45}}},
      -- braises violettes
      {tex = T.braise, orient = "vitesse", etire = 0.01, taux = 14, tauxVitesse = 0.05, vie = {0.7, 1.4}, taille = {0.28, 0.5}, alpha = 255, couleur = {Color(210, 150, 255)}, couleurFin = {Color(110, 20, 220)}, vel = Vector(0, 0, 22), velAlea = 12, gravite = Vector(0, 0, 12), frein = 1.0, herite = 0.12, de = 0.15, a = 1, entree = 0.05, sortie = 0.55},
    },
    ruban = {couleur = Color(10, 0, 18), coeur = Color(170, 80, 255), duree = 0.14, seuil = 110, sombre = true},
  },
  yoton = {
    nom = "Lave en fusion", c1 = Color(255, 78, 18), c2 = Color(255, 214, 120), fond = Color(30, 6, 2),
    lueur = {largeur = 11, alpha = 160, coeur = 2.6, pulse = 0.15},
    lumiere = {force = 2.4, scintille = 0.2},
    sprites = {
      {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 5, tauxVitesse = 0.02, vie = {1.2, 1.8}, taille = {5, 7}, tailleFin = {11, 15}, alpha = 120, couleur = {Color(30, 22, 20), Color(22, 16, 14)}, vel = Vector(0, 0, 14), velAlea = 3, frein = 0.7, decaleHaut = 0.7, de = 0.2, a = 1, rot = 15, entree = 0, sortie = 1},
      -- chaleur qui pulse sur la lame
      {tex = T.lueur, taux = 70, vie = {0.3, 0.6}, taille = {3.5, 6}, tailleFin = {4.5, 7}, alpha = 180, couleur = {Color(255, 90, 20), Color(255, 60, 10), Color(255, 130, 40)}, de = 0.08, a = 1, rayon = {0, 0.4}, lie = 1, entree = 0.3, sortie = 0.5},
      -- petites flammes rouges
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 60, tauxVitesse = 0.06, vie = {0.35, 0.6}, taille = {2.8, 4.2}, tailleFin = {3.4, 5}, alpha = 240, couleur = {Color(255, 70, 15), Color(255, 50, 10)}, vel = Vector(0, 0, 8), lie = 0.9, decaleHaut = 0.32, rayon = {0, 0.4}, de = 0.1, a = 1, entree = 0, sortie = 1,
        passes = {{tex = T.flamme}, {tex = T.coeur, couleur = Color(255, 190, 90), alpha = 0.8}}},
      -- gouttes de lave qui tombent et refroidissent
      {tex = T.lueur, orient = "vitesse", etire = 0.012, taux = 18, tauxVitesse = 0.1, vie = {0.7, 1.1}, taille = {1.4, 2.2}, tailleFin = {0.9, 1.4}, alpha = 255, couleur = {Color(255, 230, 140), Color(255, 200, 90)}, couleurFin = {Color(150, 20, 0)}, gravite = Vector(0, 0, -260), velAlea = 4, herite = 0.25, frein = 0.3, rayon = {0.2, 0.6}, de = 0.2, a = 1, entree = 0, sortie = 0.7},
      {tex = T.goutte, orient = "vitesse", etire = 0.01, taux = 18, tauxVitesse = 0.1, vie = {0.7, 1.1}, taille = {0.7, 1.1}, alpha = 220, couleur = {Color(255, 240, 200)}, couleurFin = {Color(255, 80, 10)}, gravite = Vector(0, 0, -260), velAlea = 4, herite = 0.25, frein = 0.3, rayon = {0.2, 0.6}, de = 0.2, a = 1, entree = 0, sortie = 0.6},
      -- croûtes noires arrachées pendant les coups
      {tex = T.roche2, orient = "libre", culbute = 400, add = false, trier = true, taux = 2, tauxVitesse = 0.05, vie = {0.6, 1.1}, taille = {0.5, 0.9}, alpha = 255, couleur = {Color(40, 22, 16), Color(60, 30, 20)}, gravite = Vector(0, 0, -240), velAlea = 12, herite = 0.3, de = 0.2, a = 1, entree = 0, sortie = 0.8},
      -- étincelles
      {tex = T.braise, orient = "vitesse", etire = 0.01, taux = 14, tauxVitesse = 0.06, vie = {0.5, 1.1}, taille = {0.25, 0.45}, alpha = 255, couleur = {Color(255, 200, 110)}, couleurFin = {Color(255, 50, 10)}, vel = Vector(0, 0, 24), velAlea = 16, gravite = Vector(0, 0, 10), frein = 1.0, herite = 0.15, de = 0.15, a = 1, entree = 0.05, sortie = 0.55},
    },
    ruban = {couleur = Color(255, 70, 15), coeur = Color(255, 220, 140), duree = 0.15, seuil = 100},
  },
  suiton = {
    nom = "Marée", c1 = Color(40, 150, 255), c2 = Color(215, 245, 255), fond = Color(2, 12, 30),
    lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.18},
    helice = {n = 3, tours = 1.15, rayon = 3.6, vitesse = 6.5, largeur = 1.15},
    lumiere = {force = 1.7, scintille = 0.15},
    sprites = {
      -- bruine
      {tex = T.fumee, grille = 8, anim = true, taux = 4, tauxVitesse = 0.05, vie = {0.9, 1.4}, taille = {4, 6}, tailleFin = {9, 13}, alpha = 70, couleur = {Color(40, 90, 150), Color(50, 110, 170)}, vel = Vector(0, 0, 4), velAlea = 4, herite = 0.06, frein = 1.2, de = 0.2, a = 1, rot = 30, entree = 0, sortie = 1},
      -- gouttes qui tournent autour de la lame
      {tex = T.goutte, taux = 50, vie = {0.6, 1.1}, taille = {0.7, 1.3}, alpha = 230, couleur = {Color(170, 225, 255), Color(220, 245, 255)}, orbite = {5, 8}, rayon = {2.2, 3.8}, vF = {-0.08, 0.08}, de = 0.1, a = 1, entree = 0.15, sortie = 0.6},
      -- gerbes d'eau projetées pendant les coups
      {tex = T.goutte, orient = "vitesse", etire = 0.006, taux = 4, tauxVitesse = 0.35, vie = {0.5, 0.9}, taille = {0.6, 1.1}, alpha = 240, couleur = {Color(190, 235, 255)}, gravite = Vector(0, 0, -220), velAlea = 10, herite = 0.38, frein = 0.4, de = 0.3, a = 1, entree = 0, sortie = 0.6},
      {tex = T.etoile, taux = 8, vie = {0.15, 0.35}, taille = {1, 2}, alpha = 220, couleur = {Color(230, 250, 255)}, rayon = {0.5, 2.5}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.5},
    },
    ruban = {couleur = Color(40, 150, 255), coeur = Color(225, 248, 255), duree = 0.16, seuil = 90, force = 0.75},
  },
  doton = {
    nom = "Roche ancestrale", c1 = Color(235, 150, 60), c2 = Color(255, 226, 170), fond = Color(22, 14, 6),
    lueur = {largeur = 6, alpha = 70, coeur = 1.3, pulse = 0.12},
    lumiere = {force = 1.8, scintille = 0.1},
    sprites = {
      -- poussière qui retombe
      {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 4, tauxVitesse = 0.05, vie = {1.1, 1.7}, taille = {4, 6}, tailleFin = {10, 14}, alpha = 60, couleur = {Color(130, 104, 76), Color(110, 88, 66)}, vel = Vector(0, 0, -3), velAlea = 3, herite = 0.08, frein = 1.0, de = 0.2, a = 1, rot = 20, entree = 0, sortie = 1},
      -- rochers en orbite lente
      {tex = T.roche1, orient = "libre", culbute = 70, add = false, trier = true, taux = 3.6, vie = {2.2, 3.2}, taille = {3.4, 5.2}, alpha = 255, couleur = {Color(255, 236, 210), Color(240, 220, 190)}, orbite = {1.0, 1.8}, sens = 1, rayon = {4.5, 7}, vF = {-0.03, 0.03}, de = 0.1, a = 1, entree = 0.15, sortie = 0.8},
      {tex = T.roche3, orient = "libre", culbute = 90, add = false, trier = true, taux = 3.6, vie = {2.2, 3.2}, taille = {2.2, 3.4}, alpha = 255, couleur = {Color(250, 228, 200)}, orbite = {1.2, 2.0}, sens = 1, rayon = {4, 6.5}, vF = {-0.03, 0.03}, de = 0.1, a = 1, entree = 0.15, sortie = 0.8},
      -- éclats projetés pendant les coups
      {tex = T.roche2, orient = "libre", culbute = 500, add = false, trier = true, taux = 0, tauxVitesse = 0.08, vie = {0.6, 1.0}, taille = {0.7, 1.3}, alpha = 255, couleur = {Color(240, 215, 185)}, gravite = Vector(0, 0, -260), velAlea = 14, herite = 0.3, de = 0.3, a = 1, entree = 0, sortie = 0.8},
      -- sable doré
      {tex = T.lueur, taux = 30, vie = {0.8, 1.4}, taille = {0.25, 0.45}, alpha = 220, couleur = {Color(240, 200, 130), Color(255, 220, 160)}, gravite = Vector(0, 0, -40), velAlea = 3, herite = 0.1, frein = 0.5, de = 0.1, a = 1, rayon = {0, 1.5}, entree = 0.1, sortie = 0.6},
      -- fissures lumineuses (lueur ambrée sur la lame)
      {tex = T.lueur, taux = 30, vie = {0.4, 0.8}, taille = {2.5, 4.5}, alpha = 150, couleur = {Color(255, 140, 40)}, rayon = {0, 0.4}, lie = 1, de = 0.1, a = 1, entree = 0.3, sortie = 0.5},
    },
    ruban = {couleur = Color(220, 150, 70), coeur = Color(255, 230, 180), duree = 0.15, seuil = 100, force = 0.65},
  },
  ranton = {
    nom = "Tempête", c1 = Color(60, 230, 255), c2 = Color(230, 255, 255), fond = Color(4, 10, 22),
    lueur = {largeur = 6, alpha = 70, coeur = 1.4, pulse = 0.3},
    eclairs = {n = 3, freq = 20, amp = 2.4, branches = 3, couleur = Color(70, 230, 255), decharge = {tous = {0.5, 1.0}, n = 4, portee = 16, duree = 0.14}},
    lumiere = {force = 2.0, scintille = 0.8},
    sprites = {
      -- nuages d'orage qui tournent autour de la lame
      {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 11, vie = {1.2, 1.8}, taille = {4.5, 6.5}, tailleFin = {7, 9}, alpha = 215, couleur = {Color(78, 94, 124), Color(62, 76, 104), Color(94, 110, 140)}, orbite = {1.4, 2.4}, sens = -1, rayon = {2.5, 4}, vF = {-0.02, 0.02}, de = 0.08, a = 1, rot = 25, entree = 0, sortie = 1},
      -- éclairs internes : lueurs qui flashent dans les nuages
      {tex = T.lueur, taux = 34, vie = {0.06, 0.16}, taille = {7, 12}, alpha = 240, couleur = {Color(80, 220, 255), Color(170, 240, 255)}, orbite = {1.4, 2.4}, sens = -1, rayon = {1.5, 3.5}, de = 0.1, a = 1, entree = 0, sortie = 0.2},
      -- pluie fine
      {tex = T.braise, orient = "vitesse", etire = 0.012, taux = 30, vie = {0.3, 0.5}, taille = {0.12, 0.2}, alpha = 160, couleur = {Color(170, 220, 255)}, vel = Vector(0, 0, -160), velAlea = 6, rayon = {1, 4}, de = 0.1, a = 1, entree = 0.1, sortie = 0.7},
    },
    ruban = {couleur = Color(60, 230, 255), coeur = Color(235, 255, 255), duree = 0.14, seuil = 100},
  },
  shoton = {
    nom = "Cristal de jade rose", c1 = Color(255, 80, 200), c2 = Color(255, 225, 250), fond = Color(24, 4, 26),
    lueur = {largeur = 6, alpha = 80, coeur = 1.6, pulse = 0.2},
    lumiere = {force = 1.9, scintille = 0.2},
    sprites = {
      -- cristaux qui poussent hors de la lame puis se brisent
      {tex = T.cristal1, orient = "radial", ancre = true, trier = true, entrelace = true, taux = 6, vie = {1.4, 2.2}, taille = {0, 0}, tailleFin = {6.5, 9.5}, courbeTaille = 0.3, aspect = 0.6, alpha = 235, couleur = {Color(255, 140, 225), Color(240, 120, 255), Color(255, 170, 235)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.12, a = 1, entree = 0.05, sortie = 0.85,
        passes = {{tex = T.cristal1, add = false}, {tex = T.cristal1, alpha = 0.6, couleur = Color(255, 200, 245)}}},
      {tex = T.cristal2, orient = "radial", ancre = true, trier = true, entrelace = true, taux = 6, vie = {1.2, 2.0}, taille = {0, 0}, tailleFin = {4.2, 6.2}, courbeTaille = 0.3, aspect = 0.5, alpha = 235, couleur = {Color(255, 150, 230)}, orbite = 0, rayon = {0.1, 0.3}, de = 0.12, a = 1, entree = 0.05, sortie = 0.85,
        passes = {{tex = T.cristal2, add = false}, {tex = T.cristal2, alpha = 0.6, couleur = Color(255, 210, 250)}}},
      -- éclats qui volent pendant les coups
      {tex = T.cristal2, orient = "libre", culbute = 600, trier = true, taux = 0, tauxVitesse = 0.1, vie = {0.5, 0.9}, taille = {0.8, 1.5}, aspect = 0.5, alpha = 255, couleur = {Color(255, 180, 240)}, gravite = Vector(0, 0, -200), velAlea = 14, herite = 0.3, de = 0.2, a = 1, entree = 0, sortie = 0.7},
      -- reflets prismatiques
      {tex = T.etoile, taux = 16, vie = {0.2, 0.5}, taille = {1.2, 2.6}, alpha = 255, couleur = {Color(255, 170, 240), Color(200, 170, 255), Color(170, 230, 255), Color(255, 240, 250)}, rayon = {0.3, 2.5}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
      {tex = T.lueur, taux = 14, vie = {0.8, 1.4}, taille = {0.25, 0.45}, alpha = 200, couleur = {Color(255, 170, 235)}, vel = Vector(0, 0, 4), velAlea = 2, rayon = {0, 3}, de = 0.1, a = 1, entree = 0.2, sortie = 0.6},
    },
    ruban = {couleur = Color(255, 80, 200), coeur = Color(255, 235, 252), duree = 0.14, seuil = 100},
  },
  sakin = {
    nom = "Sable d'or", c1 = Color(255, 186, 60), c2 = Color(255, 242, 196), fond = Color(24, 15, 3),
    lueur = {largeur = 6, alpha = 70, coeur = 1.5, pulse = 0.15},
    helice = {n = 2, tours = 1.6, rayon = 3.0, vitesse = 5, largeur = 0.18},
    lumiere = {force = 1.8, scintille = 0.15},
    sprites = {
      -- courants de sable d'or qui s'enroulent autour de la lame
      {tex = T.lueur, taux = 380, vie = {0.8, 1.4}, taille = {0.24, 0.48}, alpha = 255, couleur = {Color(255, 200, 80), Color(255, 220, 120), Color(255, 175, 50), Color(255, 240, 180)}, orbite = {4, 6.5}, sens = 1, rayon = {1.8, 5.2}, vRayon = {-0.6, 0.6}, vF = {-0.12, 0.12}, de = 0.05, a = 1, entree = 0.15, sortie = 0.65},
      -- poudre d'or soulevée pendant les coups
      {tex = T.lueur, taux = 0, tauxVitesse = 0.5, vie = {0.6, 1.2}, taille = {0.2, 0.4}, alpha = 255, couleur = {Color(255, 210, 100), Color(255, 235, 170)}, velAlea = 8, herite = 0.25, frein = 1.6, gravite = Vector(0, 0, -20), de = 0.2, a = 1, entree = 0, sortie = 0.6},
      -- paillettes
      {tex = T.etoile, taux = 22, vie = {0.15, 0.4}, taille = {0.8, 1.8}, alpha = 255, couleur = {Color(255, 245, 210)}, orbite = {4, 6}, sens = 1, rayon = {1.5, 3.5}, de = 0.1, a = 1, entree = 0.3, sortie = 0.4},
    },
    ruban = {couleur = Color(255, 186, 60), coeur = Color(255, 246, 210), duree = 0.15, seuil = 100},
  },
  kuton = {
    nom = "Néant", c1 = Color(150, 70, 255), c2 = Color(250, 240, 255), fond = Color(8, 2, 16),
    lueur = {largeur = 5, alpha = 60, coeur = 1.6, pulse = 0.3},
    lumiere = {force = 1.4, scintille = 0.25},
    sprites = {
      -- halo violet autour du néant
      {tex = T.lueur, taux = 40, vie = {0.3, 0.6}, taille = {8, 12}, alpha = 110, couleur = {Color(130, 50, 255), Color(170, 80, 255)}, rayon = {0, 0.6}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
      -- cœur de néant : un voile noir qui avale la lumière autour de la lame
      {tex = T.lueur, add = false, taux = 80, vie = {0.25, 0.5}, taille = {5.5, 8}, alpha = 220, couleur = {Color(0, 0, 0)}, rayon = {0, 0.4}, lie = 1, de = 0.08, a = 1, entree = 0.3, sortie = 0.6},
      -- anneaux de distorsion qui partent de la lame
      {tex = T.anneau, orient = "axe", taux = 5, vie = {0.7, 1.0}, taille = {2, 3}, tailleFin = {16, 22}, courbeTaille = 0.6, alpha = 230, couleur = {Color(170, 100, 255), Color(220, 170, 255)}, lie = 1, de = 0.2, a = 0.95, entree = 0.05, sortie = 0.25},
      -- matière aspirée vers la lame en spirale
      {tex = T.braise, orient = "vitesse", etire = 0.03, taux = 160, vie = {0.5, 0.8}, taille = {0.3, 0.5}, alpha = 255, couleur = {Color(220, 190, 255), Color(255, 255, 255), Color(170, 110, 255)}, orbite = {5, 8}, sens = 1, rayon = {9, 14}, vRayon = {-20, -14}, de = 0.05, a = 1, entree = 0.25, sortie = 0.8},
      -- étincelles blanches
      {tex = T.etoile, taux = 14, vie = {0.08, 0.2}, taille = {1.4, 2.8}, alpha = 255, couleur = {Color(240, 220, 255)}, rayon = {0.2, 1.5}, lie = 1, de = 0.1, a = 1, entree = 0, sortie = 0.4},
    },
    ruban = {couleur = Color(6, 0, 14), coeur = Color(190, 130, 255), duree = 0.15, seuil = 100, sombre = true},
  },
  komyoton = {
    nom = "Lumière céleste", c1 = Color(255, 214, 120), c2 = Color(255, 252, 236), fond = Color(14, 12, 20),
    lueur = {largeur = 11, alpha = 130, coeur = 2.6, pulse = 0.15},
    lumiere = {force = 2.0, scintille = 0.1},
    sprites = {
      -- halo doux
      {tex = T.lueur, taux = 18, vie = {0.5, 0.9}, taille = {8, 12}, alpha = 80, couleur = {Color(255, 220, 140)}, rayon = {0, 0.5}, lie = 1, de = 0.15, a = 0.95, entree = 0.3, sortie = 0.5},
      -- rayons de lumière qui jaillissent de la lame
      {tex = T.rayon, orient = "radial", ancre = true, taux = 12, vie = {0.5, 0.9}, taille = {7, 10}, tailleFin = {14, 20}, courbeTaille = 0.5, aspect = 0.3, alpha = 150, couleur = {Color(255, 230, 160), Color(255, 248, 220)}, orbite = 0, rayon = {0, 0.2}, de = 0.08, a = 1, entree = 0.25, sortie = 0.45},
      -- plumes qui tombent en tournoyant
      {tex = T.plume, orient = "libre", culbute = 70, add = false, trier = true, taux = 6, tauxVitesse = 0.04, vie = {2.2, 3.4}, taille = {4, 5.5}, aspect = 0.62, alpha = 245, couleur = {Color(255, 252, 240), Color(255, 244, 222)}, gravite = Vector(0, 0, -5), velAlea = 3, herite = 0.08, frein = 1.4, rayon = {1, 4}, de = 0.1, a = 1, entree = 0.15, sortie = 0.7,
        passes = {{tex = T.plume, add = false}, {tex = T.plume, add = true, alpha = 0.35, couleur = Color(255, 220, 140)}}},
      {tex = T.etoile, taux = 14, vie = {0.2, 0.5}, taille = {1.2, 2.6}, alpha = 255, couleur = {Color(255, 245, 210)}, rayon = {0.3, 3}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
      {tex = T.lueur, taux = 18, vie = {0.8, 1.4}, taille = {0.25, 0.45}, alpha = 220, couleur = {Color(255, 236, 170)}, vel = Vector(0, 0, 8), velAlea = 2, rayon = {0, 3}, de = 0.1, a = 1, entree = 0.2, sortie = 0.6},
    },
    ruban = {couleur = Color(255, 214, 120), coeur = Color(255, 255, 245), duree = 0.15, seuil = 100},
  },
  mokuton = {
    nom = "Bois sacré", c1 = Color(110, 230, 90), c2 = Color(232, 255, 205), fond = Color(5, 17, 6),
    lueur = {largeur = 6, alpha = 60, coeur = 1.2, pulse = 0.15},
    helice = {n = 2, tours = 2.4, rayon = 1.7, vitesse = 1.3, largeur = 0.42},
    lumiere = {force = 1.5, scintille = 0.1},
    sprites = {
      -- feuilles qui montent en spirale autour de la lame
      {tex = T.feuille1, orient = "libre", culbute = 160, add = false, trier = true, taux = 8, tauxVitesse = 0.04, vie = {1.6, 2.6}, taille = {1.6, 2.4}, alpha = 255, couleur = {Color(255, 255, 255), Color(230, 255, 230)}, orbite = {2.2, 3.6}, rayon = {2.4, 4.2}, vRayon = {0.2, 0.8}, vF = {0.04, 0.1}, de = 0.05, a = 0.85, entree = 0.12, sortie = 0.75},
      {tex = T.feuille2, orient = "libre", culbute = 160, add = false, trier = true, taux = 6, tauxVitesse = 0.04, vie = {1.6, 2.6}, taille = {1.2, 1.9}, alpha = 255, couleur = {Color(255, 255, 255)}, orbite = {2.2, 3.6}, rayon = {2.4, 4.2}, vRayon = {0.2, 0.8}, vF = {0.04, 0.1}, de = 0.05, a = 0.85, entree = 0.12, sortie = 0.75},
      -- spores lumineuses
      {tex = T.lueur, taux = 26, vie = {1.0, 1.8}, taille = {0.25, 0.5}, alpha = 230, couleur = {Color(190, 255, 140), Color(240, 255, 170)}, vel = Vector(0, 0, 5), velAlea = 2.5, herite = 0.06, frein = 0.6, rayon = {0, 3.5}, de = 0.05, a = 1, entree = 0.2, sortie = 0.6},
      {tex = T.etoile, taux = 6, vie = {0.2, 0.5}, taille = {0.8, 1.6}, alpha = 220, couleur = {Color(220, 255, 190)}, rayon = {0.3, 2.5}, lie = 1, de = 0.1, a = 1, entree = 0.2, sortie = 0.4},
    },
    ruban = {couleur = Color(110, 230, 90), coeur = Color(236, 255, 214), duree = 0.15, seuil = 100, force = 0.7},
  },
  jikuton = {
    nom = "Temps suspendu", c1 = Color(255, 196, 90), c2 = Color(255, 248, 226), fond = Color(14, 11, 6),
    lueur = {largeur = 6, alpha = 70, coeur = 1.5, pulse = 0.12},
    lumiere = {force = 1.7, scintille = 0.05},
    echos = {n = 4, ecart = 0.045, couleur = Color(255, 190, 80), alpha = 0.22},
    sprites = {
      -- cadrans qui tournent autour de la lame
      {tex = T.horloge, orient = "axe", taux = 1.6, vie = {2.2, 2.8}, taille = {9, 11}, tailleFin = {10, 12.5}, alpha = 255, couleur = {Color(255, 200, 100), Color(255, 220, 140)}, rot = 40, lie = 1, de = 0.3, a = 0.95, entree = 0.2, sortie = 0.7},
      -- grains de temps presque immobiles
      {tex = T.lueur, taux = 26, vie = {1.4, 2.2}, taille = {0.22, 0.4}, alpha = 220, couleur = {Color(255, 220, 140), Color(255, 245, 210)}, velAlea = 2, herite = 0.05, frein = 3, rayon = {0, 4}, de = 0.05, a = 1, entree = 0.2, sortie = 0.6},
      {tex = T.etoile, taux = 8, vie = {0.2, 0.45}, taille = {1, 2}, alpha = 255, couleur = {Color(255, 240, 200)}, rayon = {0.3, 2}, lie = 1, de = 0.1, a = 1, entree = 0.1, sortie = 0.4},
    },
    ruban = {couleur = Color(255, 196, 90), coeur = Color(255, 250, 230), duree = 0.2, seuil = 100, force = 0.55},
  },
  shakuton = {
    nom = "Soleils ardents", c1 = Color(255, 136, 36), c2 = Color(255, 240, 196), fond = Color(28, 9, 2),
    lueur = {largeur = 7, alpha = 75, coeur = 1.6, pulse = 0.2},
    lumiere = {force = 2.2, scintille = 0.25},
    orbes = {n = 4, rayon = 5.6, vitesse = 2.3, taille = 3.4, de = 0.2, a = 0.95},
    sprites = {
      -- flammes qui lèchent les orbes
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", source = "orbes", taux = 70, vie = {0.3, 0.5}, taille = {2.2, 3.0}, tailleFin = {2.6, 3.6}, alpha = 220, couleur = {Color(255, 120, 30), Color(255, 150, 50)}, decaleHaut = 0.2, dispersion = 0.6, lie = 1, entree = 0, sortie = 1,
        passes = {{tex = T.flamme}, {tex = T.coeur, couleur = Color(255, 230, 170), alpha = 0.9}}},
      -- traînées de braises laissées par les orbes
      {tex = T.braise, orient = "vitesse", etire = 0.012, source = "orbes", taux = 50, vie = {0.4, 0.9}, taille = {0.25, 0.45}, alpha = 255, couleur = {Color(255, 210, 120)}, couleurFin = {Color(255, 60, 10)}, vel = Vector(0, 0, 12), velAlea = 8, frein = 1.5, dispersion = 1.2, entree = 0, sortie = 0.5},
      -- petites flammes sur la lame
      {tex = T.flamme, grille = 8, anim = true, orient = "droit", penche = 0.004, taux = 26, tauxVitesse = 0.04, vie = {0.3, 0.5}, taille = {1.6, 2.4}, tailleFin = {2, 2.8}, alpha = 200, couleur = {Color(255, 130, 35)}, vel = Vector(0, 0, 6), lie = 0.95, decaleHaut = 0.3, rayon = {0, 0.3}, de = 0.1, a = 1, entree = 0, sortie = 1,
        passes = {{tex = T.flamme}, {tex = T.coeur, couleur = Color(255, 230, 170)}}},
    },
    ruban = {couleur = Color(255, 136, 36), coeur = Color(255, 240, 200), duree = 0.14, seuil = 110},
  },
  bakuton = {
    nom = "Détonation", c1 = Color(255, 160, 50), c2 = Color(255, 246, 214), fond = Color(24, 11, 3),
    lueur = {largeur = 6, alpha = 70, coeur = 1.6, pulse = 0.3},
    lumiere = {force = 2.0, scintille = 0.5},
    rafales = {{tous = {0.45, 0.85}, de = 0.25, a = 1, couches = {[1] = 4, [2] = 3, [3] = 1, [4] = 44, [5] = 2, [8] = 12}, flash = 3}},
    sprites = {
      -- 1 fumée de l'explosion
      {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, taux = 0, vie = {1.0, 1.6}, taille = {5, 7}, tailleFin = {15, 21}, courbeTaille = 0.5, alpha = 170, couleur = {Color(50, 40, 34), Color(40, 32, 28)}, velAlea = 14, vel = Vector(0, 0, 10), frein = 2, dispersion = 1, rot = 40, entree = 0, sortie = 1},
      -- 2 boule de feu
      {tex = T.fumee, grille = 8, anim = true, taux = 0, vie = {0.35, 0.5}, taille = {6, 8}, tailleFin = {13, 17}, courbeTaille = 0.4, alpha = 255, couleur = {Color(255, 150, 50)}, velAlea = 6, rot = 90, entree = 0, sortie = 1,
        passes = {{tex = T.fumee, couleur = Color(255, 140, 40)}, {tex = T.fumee, echelle = 0.6, couleur = Color(255, 240, 200)}}},
      -- 3 onde de choc
      {tex = T.anneau, taux = 0, vie = {0.25, 0.32}, taille = {2, 2}, tailleFin = {26, 32}, courbeTaille = 0.45, alpha = 220, couleur = {Color(255, 220, 160)}, entree = 0, sortie = 0.1},
      -- 4 éclats incandescents
      {tex = T.braise, orient = "vitesse", etire = 0.014, taux = 0, vie = {0.4, 0.8}, taille = {0.35, 0.6}, alpha = 255, couleur = {Color(255, 240, 180)}, couleurFin = {Color(255, 80, 20)}, velAlea = 170, gravite = Vector(0, 0, -160), frein = 2.2, entree = 0, sortie = 0.5},
      -- 5 éclair de l'explosion
      {tex = T.lueur, taux = 0, vie = {0.1, 0.16}, taille = {18, 26}, alpha = 255, couleur = {Color(255, 230, 170)}, entree = 0, sortie = 0.1},
      -- 6 grésillement continu, comme une mèche
      {tex = T.braise, orient = "vitesse", etire = 0.01, taux = 80, tauxVitesse = 0.05, vie = {0.12, 0.3}, taille = {0.28, 0.45}, alpha = 255, couleur = {Color(255, 230, 160)}, couleurFin = {Color(255, 120, 40)}, velAlea = 40, gravite = Vector(0, 0, -80), frein = 2, de = 0.1, a = 1, entree = 0, sortie = 0.5},
      {tex = T.lueur, taux = 20, vie = {0.1, 0.25}, taille = {1.5, 3}, alpha = 150, couleur = {Color(255, 170, 70)}, rayon = {0, 0.5}, lie = 1, de = 0.1, a = 1, entree = 0, sortie = 0.3},
      -- 8 langues de feu qui jaillissent de l'explosion
      {tex = T.flamme, grille = 8, anim = true, orient = "vitesse", etire = 0.002, taux = 0, vie = {0.3, 0.45}, taille = {4.5, 6.5}, tailleFin = {6.5, 9}, alpha = 255, couleur = {Color(255, 130, 40)}, velAlea = 75, frein = 5, entree = 0, sortie = 1,
        passes = {{tex = T.flamme}, {tex = T.coeur, couleur = Color(255, 235, 180)}}},
    },
    ruban = {couleur = Color(255, 160, 50), coeur = Color(255, 246, 220), duree = 0.13, seuil = 110},
  },
  vent = {
    -- v3 : plus simple. Des croissants d'air qui s'enroulent autour de la lame, et une belle traînée de filets
    -- quand elle tranche. Ni fumée ni hélice.
    nom = "Souffle du vent", c1 = Color(150, 255, 226), c2 = Color(248, 255, 253), fond = Color(4, 18, 20),
    lueur = {largeur = 4, alpha = 36, coeur = 0.9, pulse = 0.1},
    lumiere = {force = 1.0, scintille = 0.05},
    filets = {n = 8, de = 0.2, a = 1.05, duree = 0.6, largeur = 0.75, ondule = 2.2, freq = 6, monte = 4, seuil = 35, force = 1.25, coupures = true,
      couches = {{5, 0.16, Color(110, 230, 205)}, {1.6, 0.55, Color(150, 255, 226)}, {0.45, 1, Color(248, 255, 253)}}},
    sprites = {
      -- croissants d'air qui tournent autour de la lame (dans le plan perpendiculaire), s'ouvrent et s'effacent
      {tex = T.croissant, orient = "axe", taux = 14, tauxVitesse = 0.015, vie = {0.5, 0.75}, taille = {3.5, 5}, tailleFin = {9, 13}, courbeTaille = 0.55, alpha = 255, couleur = {Color(160, 255, 232), Color(205, 255, 245), Color(235, 255, 252)}, tourne = {520, 760}, axial = {-3, 3}, lie = 1, de = 0.08, a = 1, entree = 0.12, sortie = 0.35},
      {tex = T.croissant, orient = "axe", taux = 8, vie = {0.35, 0.55}, taille = {2, 3}, tailleFin = {5, 7}, courbeTaille = 0.5, alpha = 255, couleur = {Color(225, 255, 250)}, tourne = {700, 950}, lie = 1, de = 0.5, a = 1, entree = 0.1, sortie = 0.35},
      -- l'air qui file le long du tranchant vers la pointe
      {tex = T.trait, orient = "vitesse", etire = 0.01, aspect = 0.4, taux = 30, vie = {0.25, 0.4}, taille = {1.4, 2.2}, alpha = 170, couleur = {Color(170, 255, 236), Color(235, 255, 252)}, axial = {45, 70}, lie = 1, rayon = {0.6, 2.2}, de = 0.05, a = 0.85, entree = 0.15, sortie = 0.45},
      -- petits filets qui tournent autour de la lame (le courant d'air au repos)
      {tex = T.trait, orient = "vitesse", etire = 0.016, aspect = 0.45, taux = 40, vie = {0.25, 0.45}, taille = {1.4, 2.2}, alpha = 200, couleur = {Color(180, 255, 238), Color(240, 255, 252)}, orbite = {9, 13}, sens = 1, rayon = {1.8, 3.6}, vF = {-0.1, 0.1}, de = 0.08, a = 1, entree = 0.2, sortie = 0.4},
      -- quelques éclats de lumière
      {tex = T.etoile, taux = 5, vie = {0.12, 0.3}, taille = {0.8, 1.6}, alpha = 200, couleur = {Color(225, 255, 250)}, rayon = {0.4, 2.5}, lie = 1, de = 0.2, a = 1, entree = 0.1, sortie = 0.4},
    },
    ruban = {couleur = Color(130, 240, 215), coeur = Color(255, 255, 255), duree = 0.16, seuil = 110, force = 0.42, bande = 0.55},
  },
  givre = {
    nom = "Givre éternel", c1 = Color(110, 200, 255), c2 = Color(232, 248, 255), fond = Color(3, 14, 28),
    lueur = {largeur = 6, alpha = 75, coeur = 1.4, pulse = 0.2},
    lumiere = {force = 1.8, scintille = 0.15},
    particules = {
      -- cristaux qui scintillent sur la lame
      {mat = ETOILE, taux = 26, vie = {0.3, 0.8}, taille = {1.4, 3.4}, tailleFin = 0, alpha = {255, 0}, couleur = {Color(210, 240, 255), Color(255, 255, 255)}, velAlea = 1.5, gravite = Vector(0, 0, -3), de = 0.1, a = 1, scintille = true, dispersion = 0.5},
      -- éclats de glace qui tombent en tournant
      {mat = ECLAT, taux = 14, tauxVitesse = 0.06, vie = {0.7, 1.3}, taille = {1.2, 2.4}, tailleFin = 0.6, alpha = {240, 0}, couleur = {Color(170, 225, 255), Color(220, 245, 255)}, velAlea = 10, herite = 0.12, gravite = Vector(0, 0, -70), rot = 7, de = 0.2, a = 1},
      -- neige fine
      {mat = LUEUR, taux = 22, vie = {0.8, 1.6}, taille = {0.4, 0.8}, tailleFin = 0, alpha = {220, 0}, couleur = {Color(225, 245, 255)}, velAlea = 3, gravite = Vector(0, 0, -14), de = 0.1, a = 1},
    },
    sprites = {
      -- souffle froid qui descend, surtout pendant les coups
      {tex = T.fumee, grille = 8, anim = true, taux = 4, tauxVitesse = 0.05, vie = {1.0, 1.6}, taille = {5, 7}, tailleFin = {12, 16}, alpha = 80, couleur = {Color(50, 95, 150), Color(60, 110, 165)}, vel = Vector(0, 0, -6), velAlea = 3, herite = 0.06, frein = 1.0, de = 0.15, a = 1, rot = 20, entree = 0, sortie = 1},
    },
    ruban = {couleur = Color(120, 200, 255), coeur = Color(240, 252, 255), duree = 0.14, seuil = 100},
  },
  sakura = {
    nom = "Pétales de sakura", c1 = Color(255, 120, 190), c2 = Color(255, 228, 242), fond = Color(26, 6, 18),
    lueur = {largeur = 6, alpha = 55, coeur = 1.0, pulse = 0.2},
    lumiere = {force = 1.4, scintille = 0.1},
    particules = {
      {mat = SAKURA, taux = 12, tauxVitesse = 0.07, vie = {1.8, 3.0}, taille = {0.9, 1.5}, tailleFin = {0.8, 1.3}, alpha = {255, 0}, couleur = {Color(255, 255, 255), Color(255, 235, 245), Color(255, 220, 235)}, velAlea = 5, herite = 0.12, gravite = Vector(0, 0, -8), air = 22, rot = 3, de = 0.15, a = 1},
      {mat = ETOILE, taux = 8, vie = {0.3, 0.7}, taille = {1, 2}, tailleFin = 0, alpha = {220, 0}, couleur = {Color(255, 170, 215)}, velAlea = 3, gravite = Vector(0, 0, 6), de = 0.15, a = 1, scintille = true},
      {mat = LUEUR, taux = 16, vie = {0.3, 0.7}, taille = {1.2, 2.2}, tailleFin = 0, alpha = {150, 0}, couleur = {Color(255, 120, 190)}, velAlea = 3, gravite = Vector(0, 0, 10), de = 0.1, a = 1},
    },
    ruban = {couleur = Color(255, 110, 185), coeur = Color(255, 236, 246), duree = 0.14, seuil = 100},
  },
}

------------------------------------------------------------------------
-- État d'une lame
------------------------------------------------------------------------
C.Auras = C.Auras or {}
C.Empreintes = C.Empreintes or {}
C.Shunshins = C.Shunshins or {}
function C.Nouveau(id, emetteurInvisible)
  -- « aura:<id> » = une aura (les auras et les catalyseurs de lame ont des noms en commun : kyubi, givre, sakura...)
  local def
  if string.sub(id, 1, 5) == "aura:" then def = C.Auras[string.sub(id, 6)]
  elseif string.sub(id, 1, 4) == "pas:" then def = C.Empreintes[string.sub(id, 5)]
  elseif string.sub(id, 1, 9) == "shunshin:" then def = C.Shunshins[string.sub(id, 10)]
  else def = C.Liste[id] end
  if not def then return end
  def = C.PourJeu(def)   -- en jeu : poussière dense regroupée en nuées (voir « NUÉES ET BUDGET »)
  local e = {id = id, def = def, hist = {}, acc = {}, t = 0, prochaineDecharge = 0, decharges = {}, arcs = {}, arcT = 0, intensite = 1,
    spr = {}, sacc = {}, raf = {}, orbes = {}, vb = Vector(0, 0, 0), vp = Vector(0, 0, 0), charge = 1}
  for i = 1, #(def.sprites or {}) do e.spr[i] = {} end
  -- En jeu, un émetteur par porteur seulement si la définition lâche des particules du jeu :
  -- un ParticleEmitter vit tant qu'on ne l'a pas fini (C.Fin), il ne faut pas en semer pour rien.
  if def.particules then
    e.em = ParticleEmitter(Vector(0, 0, 0), false)
    if emetteurInvisible then e.em:SetNoDraw(true) end
  end
  return e
end
function C.Fin(e) if e and e.em then e.em:Finish(); e.em = nil end end

-- La lame a disparu quelques images (hors champ, rengainée, changement d'arme) : on repart de zéro,
-- sinon la reprise se lit comme un coup de plusieurs mètres (vitesse énorme, traînée en travers de l'écran).
function C.Reprendre(e)
  if not e then return end
  e.base, e.pointe, e.basePrec, e.pointePrec = nil, nil, nil, nil
  for i = #e.hist, 1, -1 do e.hist[i] = nil end
end

-- Efface tout ce qui est en vol (sprites, arcs) : changement de catalyseur, joueur trop loin.
function C.Vider(e)
  if not e then return end
  for i = 1, #e.spr do e.spr[i] = {} end
  e.arcs, e.decharges = {}, {}
  C.Reprendre(e)
end

-- Lumière à appliquer au modèle de l'arme (couleur * intensité), lue par le studio ou le rendu en jeu.
function C.Lumiere(e)
  local d = e.def
  local f = d.lumiere.force * e.intensite * (1 + (math.random() - 0.5) * d.lumiere.scintille) + (e.flash or 0)
  return Vector(d.c1.r / 255, d.c1.g / 255, d.c1.b / 255) * f
end

local function emettre(e, p, base, pointe, vb, vp)
  local f = rnd(p.de or 0, p.a or 1)
  local k = e.taille or 1
  local pos = surLame(e, f) + decalLarg(e) + sphere((p.dispersion or 0.8) * k)
  local t0 = (istable(p.taille) and rnd(p.taille[1], p.taille[2]) or p.taille) * k
  if p.decaleHaut then pos = pos + Vector(0, 0, t0 * p.decaleHaut) end
  local vel = ((p.vel or Vector(0, 0, 0)) + VectorRand() * (p.velAlea or 0)) * k
  if p.orbite then
    local axe = (pointe - base):GetNormalized()
    local rad = VectorRand(); rad = rad - axe * rad:Dot(axe); rad:Normalize()
    pos = pos + rad * ((p.rayon or 2) * k)
    vel = vel + axe:Cross(rad) * p.orbite * (math.random() < 0.5 and 1 or -1) + axe * rnd(-8, 8)
  end
  if not e.em then return end
  local part = e.em:Add(choisir(p.mat), pos)
  if not part then return end
  if p.herite then vel = vel + (vb + (vp - vb) * f) * p.herite end
  part:SetVelocity(vel)
  part:SetDieTime(rnd(p.vie[1], p.vie[2]))
  local t1 = (istable(p.tailleFin) and rnd(p.tailleFin[1], p.tailleFin[2]) or (p.tailleFin or 0)) * k
  part:SetStartSize(t0); part:SetEndSize(t1)
  part:SetStartAlpha(p.alpha[1] * (p.scintille and rnd(0.3, 1) or 1)); part:SetEndAlpha(p.alpha[2])
  local c = choisir(p.couleur); part:SetColor(c.r, c.g, c.b)
  if p.droit then part:SetRoll(0) else part:SetRoll(rnd(0, 360)); if p.rot then part:SetRollDelta(rnd(-p.rot, p.rot)) end end
  if p.gravite then part:SetGravity(p.gravite * k) end
  if p.air then part:SetAirResistance(p.air) end
  if p.etire then part:SetStartLength(p.etire); part:SetEndLength(p.etire * 0.3) end
  part:SetLighting(false)
end

------------------------------------------------------------------------
-- Sprites maison
------------------------------------------------------------------------
local matsAdd, matsTrans = {}, {}   -- [texture] = matière additive, matière translucide
C.RT = C.RT or {}   -- textures cuites dans le client (nuées) : [nom] = ITexture
local function matSprite(tex, add)
  local cache = add and matsAdd or matsTrans
  local m = cache[tex]
  if m then return m end
  local p = {["$basetexture"] = tex, ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1"}
  if add then p["$additive"] = "1" else p["$translucent"] = "1" end
  m = CreateMaterial("arkcat_spr_" .. string.gsub(tex, "[^%w]", "_") .. (add and "_a" or "_t"), "UnlitGeneric", p)
  if C.RT[tex] then m:SetTexture("$basetexture", C.RT[tex]) end
  cache[tex] = m
  return m
end

------------------------------------------------------------------------
-- EN JEU : NUÉES ET BUDGET (16/11/2026)
------------------------------------------------------------------------
-- Retour en jeu : « je fais crash les gens », l'Essaim surtout. Le moteur du studio calcule CHAQUE grain
-- de poussière (chaque insecte) en Lua, à chaque image : l'Essaim en faisait naître 520 par seconde
-- (+ 0,4 par unité/s de la pointe pendant un coup, le tout x taille de la lame jusqu'à 2,6), soit plus de
-- 6 000 sprites pour UNE lame qui frappe. Correctif, en jeu seulement (le studio des vidéos est un autre addon) :
--  1. NUÉES. Une couche de poussière dense (petits points ou traits de lueur/braise) est regroupée : UN sprite
--     porte une nuée de 4 à 32 grains, dessinée une fois dans une texture du client (planche animée 4x4,
--     les grains tournent sur eux-mêmes), au lieu d'un sprite par grain. Même couleurs, même mouvement
--     (orbites, vitesse, durée de vie) ; ~30 fois moins de sprites. Rien à télécharger.
--  2. BUDGET. Chaque état a un plafond de sprites vivants (e.budget, posé par le rendu selon le porteur et la
--     distance) : l'émission ralentit à l'approche du plafond et s'arrête au-delà, quel que soit l'effet.
--  3. La vitesse de la pointe compte au plus pour VMAX_EMISSION dans les débits (un téléport ne déverse rien).
local BUDGET_DEFAUT = 600
local VMAX_EMISSION = 1200
local NUEE_CASE, NUEE_GRILLE = 128, 4
local NUEES = {}       -- [nom] = {G, r, trait, rt, pret}
local GROUPABLE = {[T.lueur] = true, [T.braise] = true}

-- Une planche de nuée par (nombre de grains, taille relative des grains, trait ou point).
function C.Nuee(G, ratio, trait)
  local rb = ratio < 0.055 and 1 or ratio < 0.08 and 2 or ratio < 0.12 and 3 or 4
  local nom = string.format("arkcat_nuee3_%d_%d_%d", G, rb, trait and 1 or 0)
  if not NUEES[nom] then
    -- BGRA8888 : format de cible de rendu AVEC alpha (RGBA8888 n'en est pas un sous DX9 : cible sans alpha,
    -- grains en carrés noirs au banc du 16/11) ; clamp S/T, sans mip ni lod, alpha 8 bits
    local rt = GetRenderTargetEx(nom, NUEE_CASE * NUEE_GRILLE, NUEE_CASE * NUEE_GRILLE, RT_SIZE_LITERAL,
      MATERIAL_RT_DEPTH_NONE, 0x230C, 0, IMAGE_FORMAT_BGRA8888)
    NUEES[nom] = {G = G, r = ({0.045, 0.067, 0.1, 0.15})[rb], trait = trait, rt = rt, pret = false, graine = G * 7 + rb * 3 + (trait and 1 or 0)}
    C.RT[nom] = rt
  end
  return nom
end
function C.NueePrete(nom) local nu = NUEES[nom]; return nu ~= nil and nu.pret end

-- Hasard à graine fixe (une nuée a toujours le même dessin ; le hasard du jeu n'est pas touché).
local function lcg(s) local x = s; return function() x = (x * 1103515245 + 12345) % 2147483648; return x / 2147483648 end end
local CERCLE, PTS = {}, {}
for i = 0, 9 do local a = i / 10 * math.pi * 2; CERCLE[i + 1] = {math.cos(a), math.sin(a)}; PTS[i + 1] = {x = 0, y = 0} end
-- (sommets réutilisés : une cuisson ne crée aucune table par grain)
local function rond(x, y, r, a)
  for i, c in ipairs(CERCLE) do local p = PTS[i]; p.x, p.y = x + c[1] * r, y + c[2] * r end
  surface.SetDrawColor(255, 255, 255, a)
  surface.DrawPoly(PTS)
end
local function cuire(nu)
  local hasard = lcg(nu.graine)
  local c, G = NUEE_CASE, nu.G
  -- la texture de lueur d'origine n'a qu'un petit cœur visible (~45 % du sprite) : grain à cette taille-là
  local rayonGrain = math.max(1.1, nu.r * c * 0.5 * 0.45)
  local marge = rayonGrain * (nu.trait and 1.4 or 1) + 1.5
  local grains = {}
  for k = 1, G do
    local a, r = hasard() * math.pi * 2, (c * 0.5 - marge - c * 0.07) * hasard() ^ 0.55
    grains[k] = {x = math.cos(a) * r, y = math.sin(a) * r, boucle = c * (0.03 + 0.05 * hasard()), phase = hasard() * math.pi * 2,
      sens = hasard() < 0.5 and -1 or 1, ang = hasard() * 360, echelle = 0.75 + 0.5 * hasard()}
  end
  render.PushRenderTarget(nu.rt)
  render.OverrideAlphaWriteEnable(true, true)
  -- Fond transparent (banc du 16/11, sinon CARRÉS NOIRS) : effacer la COULEUR seule (la cible n'a pas de
  -- tampon de profondeur : Clear(..., true, true) échoue sans rien dire et laisse le fond opaque), et pas
  -- de render.OverrideBlend (il écrit l'alpha à 1) ; le mélange par défaut de surface suffit.
  render.Clear(0, 0, 0, 0)
  cam.Start2D()
  draw.NoTexture()
  for f = 0, NUEE_GRILLE * NUEE_GRILLE - 1 do
    local ox, oy = (f % NUEE_GRILLE) * c + c * 0.5, math.floor(f / NUEE_GRILLE) * c + c * 0.5
    local t = f / (NUEE_GRILLE * NUEE_GRILLE) * math.pi * 2
    for _, g in ipairs(grains) do
      local a = g.phase + t * g.sens
      local x, y = ox + g.x + math.cos(a) * g.boucle, oy + g.y + math.sin(a) * g.boucle
      local r = rayonGrain * g.echelle
      -- grain à bord doux : trois épaisseurs de plus en plus opaques
      if nu.trait then
        local an = g.ang + math.deg(a) * 0.3
        surface.SetDrawColor(255, 255, 255, 50)
        surface.DrawTexturedRectRotated(x, y, r * 3.6, r * 1.7, an)
        surface.SetDrawColor(255, 255, 255, 130)
        surface.DrawTexturedRectRotated(x, y, r * 2.9, r * 1.15, an)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectRotated(x, y, r * 2.1, r * 0.7, an)
      else
        rond(x, y, r, 50)
        rond(x, y, r * 0.72, 130)
        rond(x, y, r * 0.45, 255)
      end
    end
  end
  cam.End2D()
  render.OverrideAlphaWriteEnable(false)
  render.PopRenderTarget()
  nu.pret = true
end
-- Cuisson hors du rendu de la scène, une planche par image ; recuites au retour du focus et quand
-- l'écran change (une texture de rendu peut perdre son contenu) : jamais de carrés à la place des grains.
-- TÉMOIN RETIRÉ (06/12/2026) : il relisait chaque seconde une cible de 4x4 avec render.CapturePixels, qui écrit
-- hors de sa mémoire quand la cible est plus petite que l'écran : crash du jeu des joueurs (shaderapidx9.dll,
-- accès en écriture pendant CapturePixels ; puis tier0.dll, tas corrompu). Trois crashs d'un joueur le 06/12.
-- Les planches sont recuites au retour du focus et au changement d'écran (plus bas), sans aucune relecture GPU.
local function recuire() for _, nu in pairs(NUEES) do nu.pret = false end end
C.RecuireNuees = recuire
hook.Add("PostRender", "ARK_Catalyseurs_Nuees", function()
  if not next(NUEES) then return end
  for _, nu in pairs(NUEES) do if not nu.pret then cuire(nu); return end end
end)
hook.Add("OnScreenSizeChanged", "ARK_Catalyseurs_Nuees", recuire)
local avaitFocus = true
timer.Create("ARK_Catalyseurs_Nuees", 1, 0, function()
  local f = system.HasFocus()
  if f and not avaitFocus then recuire() end
  avaitFocus = f
end)

local function moyenne(x) if istable(x) and not IsColor(x) then return (x[1] + x[2]) * 0.5 end return x or 0 end
local function copie(t) local n = {}; for k, v in pairs(t) do n[k] = v end; return n end

-- La définition telle que le jeu la joue : couches de poussière dense regroupées en nuées.
-- Débits D'ORIGINE d'une couche : cl_budget.lua (plafond de particules par effet) réduit taux/tauxVitesse
-- en place et garde les valeurs d'origine dans _taux0/_tv0. Une couche regroupée en nuées part des débits
-- d'origine (elle coûte déjà G fois moins) : sinon les deux réductions se cumulent et l'Essaim se vide.
local function debits(s)
  local tv = s._tv0
  if tv == nil then tv = s.tauxVitesse elseif tv == false then tv = nil end
  return s._taux0 or s.taux or 0, tv
end
-- Nombre de grains par nuée si la couche est regroupée en jeu, nil sinon (lu aussi par cl_budget.lua).
function C.NueeFacteur(s)
  if not istable(s) or not GROUPABLE[s.tex] then return nil end
  -- passes acceptées si elles ne font que reprendre une texture de poussière (grain + reflet du Sable de fer)
  for _, pass in ipairs(s.passes or {}) do
    if (pass.tex and not GROUPABLE[pass.tex]) or pass.pleine then return nil end
  end
  local taux, tv = debits(s)
  local vivants = (taux + (tv or 0) * 300) * moyenne(s.vie)
  local orient = s.orient
  if vivants >= 40 and moyenne(s.taille) <= 1.3 and not s.grille and not s.entrelace
    and not s.pas and not s.source and not s.ancre and not s.zone and (orient == nil or orient == "vitesse") then
    return vivants >= 300 and 16 or vivants >= 140 and 12 or vivants >= 70 and 8 or 4   -- 16 grains au plus
  end
end

local function pourJeu(def)
  if def._jeu then return def._jeu end
  local nd = copie(def)
  nd._jeu = nd
  if def.sprites then
    nd.sprites = {}
    for i, s in ipairs(def.sprites) do
      local t = moyenne(s.taille)
      local orient = s.orient
      local G = C.NueeFacteur(s)
      if G then
        local taux0, tv0 = debits(s)
        -- nuée sur une largeur proche de celle du nuage d'origine (rayon autour de la lame)
        local D = math.Clamp(2.5 + moyenne(s.rayon or 0) * 1.1 + t * 3, 4, 12)
        local n = copie(s)
        n.tex = C.Nuee(G, t / D, orient == "vitesse")
        n.nuee = n.tex
        n.grille, n.boucle, n.px, n.anim, n.cases = NUEE_GRILLE, 6, NUEE_CASE, nil, nil
        n.orient, n.etire, n.tremble = nil, nil, nil
        n.taux = taux0 / G
        n.tauxVitesse = tv0 and tv0 / G
        n.taille = {D * 0.85, D * 1.15}
        n.tailleFin = s.tailleFin and {D * 0.85 * moyenne(s.tailleFin) / math.max(t, 0.01), D * 1.15 * moyenne(s.tailleFin) / math.max(t, 0.01)}
        n.rot = math.max(s.rot or 0, 35)
        if s.passes then
          -- chaque passe dessine la même nuée (reflet sur les mêmes grains) ; un reflet plus petit que le grain
          -- (echelle 0,5) devient un reflet plus faible (alpha x echelle²), sinon tout le grain s'éclaire
          n.passes = {}
          for k, pass in ipairs(s.passes) do
            local q = copie(pass); q.tex = n.tex; q.echelle = nil
            if pass.echelle and pass.echelle < 1 then q.alpha = (pass.alpha or 1) * pass.echelle * pass.echelle end
            n.passes[k] = q
          end
        end
        nd.sprites[i] = n
      else
        nd.sprites[i] = s
      end
    end
  end
  def._jeu = nd
  return nd
end
C.PourJeu = pourJeu

-- repère de la lame : axe, deux perpendiculaires, longueur. Récrit en place dans e.rep (17/12/2026, FPS) : une table et
-- cinq objets neufs par lame, aura ou porteur de pas et par image. Mêmes axes que d:Angle():Right() et :Up() du moteur
-- (VectorAngles puis AngleVectors, roulis nul), vertical compris. Personne ne garde e.rep ni ses axes d'une image à l'autre.
local function repere(e, base, pointe)
  local R = e.rep
  if not R then R = {d = Vector(), u = Vector(), w = Vector(), L = 0}; e.rep = R end
  local bx, by, bz = base:Unpack()
  local x, y, z = pointe:Unpack()
  x, y, z = x - bx, y - by, z - bz
  local L = math.sqrt(x * x + y * y + z * z)
  local m = math.max(L, 1e-3)
  x, y, z = x / m, y / m, z / m
  local h = math.sqrt(x * x + y * y)
  local cl, sl, ct, st = 1, 0, 0, z > 0 and -1 or 1
  if h > 0 then
    local n = math.sqrt(h * h + z * z)
    cl, sl, ct, st = x / h, y / h, h / n, -z / n
  end
  R.d:SetUnpacked(x, y, z); R.u:SetUnpacked(sl, -cl, 0); R.w:SetUnpacked(st * cl, st * sl, ct)
  R.L = L
end

local function nouveauSprite(e, s, f, origine)
  local R = e.rep
  local p = {age = 0, vie = val(s.vie), f = f}
  local k = e.taille or 1
  p.k = k
  p.t0 = val(s.taille) * k; p.t1 = s.tailleFin and val(s.tailleFin) * k or p.t0
  p.a0 = val(s.alpha or 255)
  p.col = s.couleur and choisir(s.couleur) or Color(255, 255, 255)
  p.colFin = s.couleurFin and choisir(s.couleurFin)
  p.rot = (s.droit or s.orient == "droit") and 0 or rnd(0, 360)
  p.vrot = s.rot and rnd(-s.rot, s.rot) or 0
  local a = rnd(0, math.pi * 2)
  local radial = R.u * math.cos(a) + R.w * math.sin(a)
  local rad = s.rayon and val(s.rayon) * k or 0
  p.ang, p.rad = a, rad
  local fixe = sphere((s.dispersion or 0) * k)
  if not origine then fixe = fixe + decalLarg(e) end
  if s.decaleHaut then fixe = fixe + Vector(0, 0, math.max(p.t0, p.t1) * s.decaleHaut) end
  p.pos = (origine or surLame(e, f)) + radial * rad + fixe
  local v = (s.vel and Vector(s.vel.x, s.vel.y, s.vel.z) or Vector(0, 0, 0)) + VectorRand() * (s.velAlea or 0)
  if s.radial then v = v + radial * val(s.radial) end
  if s.tangent then v = v + R.d:Cross(radial) * val(s.tangent) end
  if s.axial then v = v + R.d * val(s.axial) end
  v = v * k
  if s.herite then v = v + (e.vb + (e.vp - e.vb) * f) * s.herite end
  p.vel = v
  if s.orbite and not origine then
    p.w = val(s.orbite) * (s.sens or (math.random() < 0.5 and 1 or -1))
    p.vr = s.vRayon and val(s.vRayon) * k or 0
    p.vf = s.vF and val(s.vF) or 0
    p.monde = Vector(0, 0, 0); p.fixe = fixe
  end
  if s.orient == "libre" then
    p.A = AngleRand()
    local c = s.culbute or 180
    p.VA = Angle(rnd(-c, c), rnd(-c, c), rnd(-c, c))
  end
  p.radial = radial
  p.vit = Vector(0, 0, 0)
  -- v3 : rotation imposée (sens fixe), image fixe tirée dans l'atlas, phase (boucles, clignotement)
  if s.tourne then p.vrot = val(s.tourne) * (s.sensAlea and (math.random() < 0.5 and 1 or -1) or 1) end
  if s.cases then p.fr = math.random(0, (s.grille or 1) ^ 2 - 1) end
  p.phase = rnd(0, 64)
  return p
end

-- AURAS (v4, 12/11/2026) : le corps est une liste de segments {a, b, r} (os ValveBiped), le sol un point sous les pieds.
-- Point au hasard sur le corps (segments pondérés par longueur x rayon), décalé vers l'extérieur de r * epaisseur.
local function pointCorps(e, epaisseur, filtre)
  local segs = e.segments
  local tot = 0
  for _, sg in ipairs(segs) do if not filtre or sg[filtre] then tot = tot + sg.poids end end
  local x = math.random() * tot
  for _, sg in ipairs(segs) do
    if not filtre or sg[filtre] then
      x = x - sg.poids
      if x <= 0 then
        local p = sg.a + (sg.b - sg.a) * math.random()
        local v = VectorRand(); v.z = v.z * 0.35; v:Normalize()
        return p + v * sg.r * (epaisseur or 1) * math.random() ^ 0.35
      end
    end
  end
  return e.base
end
C.PointCorps = pointCorps
local function origineZone(e, s)
  if not e.segments or not s.zone then return nil end
  if s.zone == "corps" then return pointCorps(e, val(s.epaisseur or 1)) end
  if s.zone == "tronc" then return pointCorps(e, val(s.epaisseur or 1), "tronc") end
  if s.zone == "mains" then local m = e.mains and e.mains[math.random(#e.mains)] or e.base; return m + sphere(val(s.epaisseur or 1)) end
  if s.zone == "tete" then return e.tete + sphere(val(s.epaisseur or 1)) end
  if s.zone == "pieds" then local m = e.pieds and e.pieds[math.random(#e.pieds)] or e.sol; return m + sphere(val(s.epaisseur or 1)) end
  if s.zone == "sol" then
    local a, r = rnd(0, math.pi * 2), val(s.disque or 8) * math.random() ^ 0.5
    return e.sol + Vector(math.cos(a) * r, math.sin(a) * r, 0.3)
  end
  if s.zone == "anneauSol" then
    local a, r = rnd(0, math.pi * 2), val(s.disque or 10)
    return e.sol + Vector(math.cos(a) * r, math.sin(a) * r, 0.3)
  end
end

-- Secours des chemins « en nombres » (simulation ici, dessin plus bas ; 09/12/2026) : ark_catalyseurs_sprites_nombres 0
-- rend les anciens chemins. Convar répliquée créée par sh_objets.lua (chargé avant ce fichier) ; relue tant qu'absente.
local cvNombres
local function enNombres()
  if not cvNombres then cvNombres = GetConVar("ark_catalyseurs_sprites_nombres") end
  return not cvNombres or cvNombres:GetBool()
end

local function majSprites(e, dt)
  local d = e.def
  local nombres = enNombres()
  -- orbes (soleils de chaleur) : positions mises à jour avant les sprites qui en partent
  if d.orbes then
    local o = d.orbes
    for k = 1, o.n do
      local f = o.de + (o.a - o.de) * (k - 0.5) / o.n
      local an = e.t * o.vitesse + k * math.pi * 2 / o.n
      local r = e.rep.u * math.cos(an) + e.rep.w * math.sin(an)
      e.orbes[k] = surLame(e, f) + r * o.rayon * (e.taille or 1) * (1 + 0.08 * math.sin(e.t * 3 + k))
    end
  end
  -- budget (en jeu) : sprites vivants de l'état, passes comprises ; l'émission ralentit à l'approche
  -- du plafond et s'arrête au-delà
  local budget = e.budget or BUDGET_DEFAUT
  local vivants = 0
  for li, s in ipairs(d.sprites or VIDE) do vivants = vivants + #e.spr[li] * (s.passes and #s.passes or 1) end
  e.vivants = vivants
  local libre = math.Clamp((budget - vivants) / (budget * 0.35), 0, 1)
  local vitesse = math.min(e.vitesse or 0, VMAX_EMISSION)
  -- repère de la lame, une fois par image (chemins orbite / attraction / lien en nombres)
  local bx, by, bz, Dx, Dy, Dz, cx, cy, cz, ox, oy, oz, Ox, Oy, Oz, qx, qy, qz = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  local ux, uy, uz, wx, wy, wz, dx, dy, dz, LL = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
  if nombres and e.base and e.rep then
    bx, by, bz = e.base:Unpack()
    local x, y, z = e.pointe:Unpack() Dx, Dy, Dz = x - bx, y - by, z - bz
    if e.courbe then cx, cy, cz = e.courbe:Unpack() end
    if e.basePrec then
      ox, oy, oz = e.basePrec:Unpack()
      x, y, z = e.pointePrec:Unpack() Ox, Oy, Oz = x - ox, y - oy, z - oz
      if e.courbePrec then qx, qy, qz = e.courbePrec:Unpack() end
    end
    ux, uy, uz = e.rep.u:Unpack() wx, wy, wz = e.rep.w:Unpack() dx, dy, dz = e.rep.d:Unpack() LL = e.rep.L
  end
  for li, s in ipairs(d.sprites or VIDE) do
    local liste = e.spr[li]
    -- émission continue
    local taux = ((s.taux or 0) + (s.tauxVitesse or 0) * vitesse) * e.intensite * e.charge * (e.densite or 1) * libre
    e.sacc[li] = math.min((e.sacc[li] or 0) + taux * dt, 80)
    if s.nuee and not NUEES[s.nuee].pret then e.sacc[li] = 0 end   -- planche pas encore cuite
    while e.sacc[li] >= 1 do
      e.sacc[li] = e.sacc[li] - 1
      if s.source == "orbes" and #e.orbes > 0 then
        local o = e.orbes[math.random(#e.orbes)]
        liste[#liste + 1] = nouveauSprite(e, s, 0.5, o)
      else
        local o = origineZone(e, s)
        liste[#liste + 1] = nouveauSprite(e, s, rnd(s.de or 0, s.a or 1), o)
      end
    end
    -- simulation ; les sprites morts sortent en un passage (compactage, l'ordre est gardé)
    local nVivants, nListe = 0, #liste
    -- EN NOMBRES (09/12/2026, FPS des cosmétiques) : un sprite sans orbite, sans attraction ni lien à la lame (les
    -- empreintes, braises, fumées, auras) se met à jour dans ses propres Vector, au lieu d'en allouer cinq par image
    -- (vel * frein, vel * dt, pos + ..., pos - avant, / dt). Mêmes formules ; frein calculé une fois par couche (même
    -- valeur). L'orbite, l'attraction et le lien ont leur propre branche, plus bas ; le chemin d'origine reste en secours.
    local g = s.gravite
    local frein = math.exp(-(s.frein or 0) * dt)
    local simple = nombres and not s.attire and not s.lie
    -- 18/12/2026 : la vitesse vue (p.vit) n'est lue qu'au dessin des couches penchées, « vitesse » et « ecran » ;
    -- les autres ne la calculent plus (un appel C de moins par sprite et par image, même image)
    local veutVit = s.penche or s.orient == "vitesse" or s.orient == "ecran"
    local gx, gy, gz = 0, 0, 0
    if nombres and g then gx, gy, gz = g:Unpack() end
    local idt = math.max(dt, 1e-4)
    for i = 1, nListe do
      local p = liste[i]
      p.age = p.age + dt
      if p.fige then
        -- empreinte posée (C.Pas, 17/12/2026) : ni vitesse ni rotation, seul son âge avance
        if p.age < p.vie then nVivants = nVivants + 1; liste[nVivants] = p end
      elseif p.age < p.vie and simple and not p.w then
        nVivants = nVivants + 1
        liste[nVivants] = p
        local pos, vel = p.pos, p.vel
        local ax, ay, az = pos:Unpack()
        local vx, vy, vz = vel:Unpack()
        if g then local m = dt * (p.k or 1); vx, vy, vz = vx + gx * m, vy + gy * m, vz + gz * m end
        vx, vy, vz = vx * frein, vy * frein, vz * frein
        vel:SetUnpacked(vx, vy, vz)
        local nx, ny, nz = ax + vx * dt, ay + vy * dt, az + vz * dt
        pos:SetUnpacked(nx, ny, nz)
        if veutVit then p.vit:SetUnpacked((nx - ax) / idt, (ny - ay) / idt, (nz - az) / idt) end
        p.rot = p.rot + p.vrot * dt
        local A = p.A
        if A then
          local a1, a2, a3 = A:Unpack()
          local b1, b2, b3 = p.VA:Unpack()
          A:SetUnpacked(a1 + b1 * dt, a2 + b2 * dt, a3 + b3 * dt)
        end
      -- 16/12/2026 : orbite, attraction et lien à la lame, en nombres aussi (62 lames sur 65, 11 auras sur 26). Même
      -- calcul que l'ancien chemin juste en dessous, sans ses Vector (preuve hors jeu : test_maj_lies.py, écart 0).
      elseif p.age < p.vie and nombres then
        nVivants = nVivants + 1
        liste[nVivants] = p
        local pos, vel = p.pos, p.vel
        local ax, ay, az = pos:Unpack()
        local vx, vy, vz = vel:Unpack()
        if g then local m = dt * (p.k or 1); vx, vy, vz = vx + gx * m, vy + gy * m, vz + gz * m end
        local nx, ny, nz
        if p.w then
          p.ang = p.ang + p.w * dt; p.rad = math.max(0, p.rad + p.vr * dt); p.f = p.f + p.vf * dt
          vx, vy, vz = vx * frein, vy * frein, vz * frein
          local mx, my, mz = p.monde:Unpack()
          mx, my, mz = mx + vx * dt, my + vy * dt, mz + vz * dt
          p.monde:SetUnpacked(mx, my, mz)
          local ca, sa, f, r = math.cos(p.ang), math.sin(p.ang), p.f, p.rad
          local k = 4 * f * (1 - f)
          local rx, ry, rz = ux * ca + wx * sa, uy * ca + wy * sa, uz * ca + wz * sa
          p.radial:SetUnpacked(rx, ry, rz)
          local fx, fy, fz = p.fixe:Unpack()
          nx, ny, nz = bx + Dx * f + cx * k + rx * r + mx + fx, by + Dy * f + cy * k + ry * r + my + fy, bz + Dz * f + cz * k + rz * r + mz + fz
        else
          if s.attire then
            local k = math.Clamp((ax - bx) * dx + (ay - by) * dy + (az - bz) * dz, 0, LL)
            local x, y, z = bx + dx * k - ax, by + dy * k - ay, bz + dz * k - az
            local l = math.sqrt(x * x + y * y + z * z)
            if l > 0.01 then local m = s.attire * dt / l; vx, vy, vz = vx + x * m, vy + y * m, vz + z * m end
          end
          vx, vy, vz = vx * frein, vy * frein, vz * frein
          nx, ny, nz = ax + vx * dt, ay + vy * dt, az + vz * dt
          if s.lie and e.basePrec then
            local f, lie = p.f, s.lie
            local k = 4 * f * (1 - f)
            nx = nx + (bx + Dx * f + cx * k - (ox + Ox * f + qx * k)) * lie
            ny = ny + (by + Dy * f + cy * k - (oy + Oy * f + qy * k)) * lie
            nz = nz + (bz + Dz * f + cz * k - (oz + Oz * f + qz * k)) * lie
          end
        end
        vel:SetUnpacked(vx, vy, vz)
        pos:SetUnpacked(nx, ny, nz)
        if veutVit then p.vit:SetUnpacked((nx - ax) / idt, (ny - ay) / idt, (nz - az) / idt) end
        p.rot = p.rot + p.vrot * dt
        local A = p.A
        if A then
          local a1, a2, a3 = A:Unpack()
          local b1, b2, b3 = p.VA:Unpack()
          A:SetUnpacked(a1 + b1 * dt, a2 + b2 * dt, a3 + b3 * dt)
        end
      elseif p.age < p.vie then
        nVivants = nVivants + 1
        liste[nVivants] = p
        local avant = p.pos
        if p.w then
          p.ang = p.ang + p.w * dt; p.rad = math.max(0, p.rad + p.vr * dt); p.f = p.f + p.vf * dt
          if g then p.vel = p.vel + g * (dt * (p.k or 1)) end
          p.vel = p.vel * frein
          p.monde = p.monde + p.vel * dt
          p.radial = e.rep.u * math.cos(p.ang) + e.rep.w * math.sin(p.ang)
          p.pos = surLame(e, p.f) + p.radial * p.rad + p.monde + p.fixe
        else
          if g then p.vel = p.vel + g * (dt * (p.k or 1)) end
          if s.attire then
            local q = e.base + e.rep.d * math.Clamp((p.pos - e.base):Dot(e.rep.d), 0, e.rep.L)
            local v = q - p.pos; local l = v:Length()
            if l > 0.01 then p.vel = p.vel + v * (s.attire * dt / l) end
          end
          p.vel = p.vel * frein
          p.pos = p.pos + p.vel * dt
          if s.lie and e.basePrec then
            local maintenant = surLame(e, p.f)
            local prec = e.basePrec + (e.pointePrec - e.basePrec) * p.f
            -- même point de la lame À L'IMAGE PRÉCÉDENTE, courbe comprise (02/12/2026) : sans elle, une lame courbe
            -- repoussait chaque image les sprites liés de toute sa flèche (flammes qui filaient loin du fer de Rita,
            -- ~12 u par image ; aussi, en moins visible, sur les katanas courbes)
            if e.courbePrec then prec = prec + e.courbePrec * (4 * p.f * (1 - p.f)) end
            p.pos = p.pos + (maintenant - prec) * s.lie
          end
        end
        p.vit = (p.pos - avant) / math.max(dt, 1e-4)
        p.rot = p.rot + p.vrot * dt
        if p.A then p.A = p.A + p.VA * dt end
      end
    end
    for i = nVivants + 1, nListe do liste[i] = nil end
  end
  -- rafales : plusieurs couches lâchées ensemble au même endroit (explosions) ; pas au-delà du budget
  for ri, r in ipairs(d.rafales or VIDE) do
    e.raf[ri] = (e.raf[ri] or rnd(r.tous[1], r.tous[2]) * 0.4) - dt
    if e.raf[ri] <= 0 and libre <= 0 then e.raf[ri] = rnd(r.tous[1], r.tous[2]) end
    if e.raf[ri] <= 0 then
      e.raf[ri] = rnd(r.tous[1], r.tous[2])
      local f = rnd(r.de or 0, r.a or 1)
      local o = surLame(e, f) + sphere(r.ecart or 0.6)
      for li, n in pairs(r.couches) do
        local s = d.sprites[li]
        for k = 1, n do local p = nouveauSprite(e, s, f, o); e.spr[li][#e.spr[li] + 1] = p end
      end
      if r.flash then e.flash = math.max(e.flash or 0, r.flash) end
    end
  end
end

local function fondu(k, entree, sortie)
  local a = entree > 0 and math.min(k / entree, 1) or 1
  if k > sortie then a = a * math.max(0, 1 - (k - sortie) / math.max(1 - sortie, 1e-3)) end
  return a
end

-- un quad (coins dans l'ordre haut-gauche, haut-droit, bas-droit, bas-gauche)
local function quad(c, rx, uy, w2, h2, u0, v0, u1, v1, r, g, b, a)
  local A, B = rx * w2, uy * h2
  mesh.Position(c - A + B); mesh.TexCoord(0, u0, v0); mesh.Color(r, g, b, a); mesh.AdvanceVertex()
  mesh.Position(c + A + B); mesh.TexCoord(0, u1, v0); mesh.Color(r, g, b, a); mesh.AdvanceVertex()
  mesh.Position(c + A - B); mesh.TexCoord(0, u1, v1); mesh.Color(r, g, b, a); mesh.AdvanceVertex()
  mesh.Position(c - A - B); mesh.TexCoord(0, u0, v1); mesh.Color(r, g, b, a); mesh.AdvanceVertex()
end

-- géométrie d'un sprite pour l'image courante : centre, axes, demi-tailles, coordonnées de texture, couleur
local function geomSprite(e, s, p, eye, R, U)
  local k = p.age / p.vie
  local ct = s.courbeTaille and k ^ s.courbeTaille or k
  local taille = p.t0 + (p.t1 - p.t0) * ct
  local alpha = p.a0 * fondu(k, s.entree or 0.1, s.sortie or 0.6)
  local cr, cg, cb = p.col.r, p.col.g, p.col.b
  if p.colFin then cr = cr + (p.colFin.r - cr) * k; cg = cg + (p.colFin.g - cg) * k; cb = cb + (p.colFin.b - cb) * k end
  local rx, uy
  local o = s.orient
  local h2 = taille * 0.5
  local w2 = h2 * (s.aspect or 1)
  if o == "droit" then
    uy = HAUT
    if s.penche then uy = HAUT - p.vit * s.penche; uy:Normalize() end
    local vue = p.pos - eye
    rx = vue:Cross(uy); rx:Normalize()
  elseif o == "vitesse" then
    local v = p.vit; local l = v:Length()
    if l < 0.5 then v = p.vel; l = v:Length() end
    if l < 0.01 then uy = HAUT else uy = v / l end
    rx = (p.pos - eye):Cross(uy); rx:Normalize()
    h2 = h2 + l * (s.etire or 0) * taille
  elseif o == "ecran" then
    -- face à la caméra, le haut de la texture suit la vitesse VUE À L'ÉCRAN : jamais vu par la tranche
    local v = p.vit; if v:Length() < 0.5 then v = p.vel end
    local vue = p.pos - eye; vue:Normalize()
    local proj = v - vue * v:Dot(vue)
    if proj:Length() < 0.01 then uy = U else uy = proj:GetNormalized() end
    rx = vue:Cross(uy); rx:Normalize()
  elseif o == "libre" then
    rx, uy = p.A:Right(), p.A:Up()
  elseif o == "axe" then
    local a = math.rad(p.rot)
    rx = e.rep.u * math.cos(a) + e.rep.w * math.sin(a)
    uy = e.rep.d:Cross(rx)
  elseif o == "sol" then
    -- à plat sur le sol (ondes, cercles, poussière)
    local a = math.rad(p.rot)
    rx = Vector(math.cos(a), math.sin(a), 0); uy = Vector(-math.sin(a), math.cos(a), 0)
  elseif o == "radial" then
    uy = p.radial
    rx = (p.pos - eye):Cross(uy); rx:Normalize()
  else
    local a = math.rad(p.rot)
    local cs, sn = math.cos(a), math.sin(a)
    rx = R * cs + U * sn; uy = U * cs - R * sn
  end
  local centre = p.pos
  if s.ancre then centre = p.pos + uy * h2 end
  if s.tremble then centre = centre + VectorRand() * s.tremble end
  -- aura de recharge vue de l'intérieur (première personne) : ce qui frôle l'œil s'efface, rien ne bouche l'écran
  if e.oeilFondu then
    local d = centre:Distance(eye)
    if d < e.oeilFondu then alpha = alpha * math.max(0, (d - e.oeilFondu * 0.4) / (e.oeilFondu * 0.6)) end
  end
  if s.saccade then local q = s.saccade; centre = Vector(math.Round(centre.x / q) * q, math.Round(centre.y / q) * q, math.Round(centre.z / q) * q) end
  if s.clignote then
    local mi = s.clignoteMin or 0.1
    local c = math.sin(p.age * s.clignote * 6.2832 + p.phase)
    local f = s.carre and (c > 0.2 and 1 or 0) or (0.5 + 0.5 * c) ^ 2
    alpha = alpha * (mi + (1 - mi) * f)
  end
  local G = s.grille or 1
  local fr = 0
  if s.anim then fr = math.min(G * G - 1, math.floor(k * G * G))
  elseif s.boucle then fr = math.floor(p.age * s.boucle + p.phase) % (G * G)
  elseif p.fr then fr = p.fr end
  local cx, cy = fr % G, math.floor(fr / G)
  local m = 0.5 / ((s.px or 256) * G)
  local u0, u1 = cx / G + m, (cx + 1) / G - m
  if p.miroir then u0, u1 = u1, u0 end
  return centre, rx, uy, w2, h2, u0, cy / G + m, u1, (cy + 1) / G - m, cr, cg, cb, alpha
end

-- ── LES SPRITES EN NOMBRES (09/12/2026, FPS des cosmétiques) ───────────────────────────────────────────────────────
-- Banc du 09/12 (32 porteurs sur gm_construct) : 32 ms par image dans les catalyseurs, dont 85 % dans geomSprite,
-- quad et la boucle ci-dessous (2 400 quads par passe, surtout des empreintes). Chaque quad allouait une dizaine de
-- Vector (c - A + B...), chaque couche une fermeture et une table de passe, chaque alpha passait par math.Clamp, et une
-- couche à plusieurs passes recalculait toute sa géométrie à chaque passe. Même calcul, en nombres : un seul Vector de
-- travail, la géométrie d'un sprite calculée une fois pour toutes ses passes (sauf « tremble », tiré à chaque passe
-- comme avant), le tri des fumées sur une distance relevée une fois par sprite. Même image, aux arrondis près.
-- Les normalisations reprennent celle du moteur (VectorNormalize : longueur + FLT_EPSILON).
-- Coupe-circuit répliqué : ark_catalyseurs_sprites_nombres 0 rend l'ancien chemin (dessinerSprites plus bas).
local sqrt, cos, sin, floor, min, max = math.sqrt, math.cos, math.sin, math.floor, math.min, math.max
local RAD, EPS = math.pi / 180, 1.1920929e-07
local VP = Vector()
-- couleur réutilisée, plafonnée à 255 comme Color() : le jeu la lit pendant l'appel (DrawBeam, AddBeam, DrawSprite)
local CB = Color(255, 255, 255, 255)
local function couleurB(r, g, b, a)
  CB.r, CB.g, CB.b, CB.a = min(tonumber(r), 255), min(tonumber(g), 255), min(tonumber(b), 255), min(tonumber(a), 255)
  return CB
end

-- 18/12/2026 (FPS, auras et lames) : mesh.Position(x, y, z) prend trois nombres, comme dans Natures V2 (Futon, Suiton)
-- depuis le 05/12. Plus de Vector tampon : un appel C de moins par sommet, même flottant. Essayé une fois dans un maillage
-- hors écran (comme le Bukijutsu) ; s'il refuse, on garde le Vector tampon.
local POS3
local function essaiPos3()
  if POS3 ~= nil then return end
  POS3 = false
  if not Mesh then return end
  local im = Mesh()
  local ok = true
  mesh.Begin(im, MATERIAL_TRIANGLES, 1)
  for _ = 1, 3 do
    if not pcall(mesh.Position, 0, 0, 0) then ok = false; mesh.Position(VP) end
    mesh.AdvanceVertex()
  end
  mesh.End()
  im:Destroy()
  POS3 = ok
end

local function quadN(cx, cy, cz, rx, ry, rz, ux, uy, uz, w2, h2, u0, v0, u1, v1, r, g, b, a)
  local ax, ay, az = rx * w2, ry * w2, rz * w2
  local bx, by, bz = ux * h2, uy * h2, uz * h2
  local P, T, Co, Av = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
  if POS3 then
    P(cx - ax + bx, cy - ay + by, cz - az + bz); T(0, u0, v0); Co(r, g, b, a); Av()
    P(cx + ax + bx, cy + ay + by, cz + az + bz); T(0, u1, v0); Co(r, g, b, a); Av()
    P(cx + ax - bx, cy + ay - by, cz + az - bz); T(0, u1, v1); Co(r, g, b, a); Av()
    P(cx - ax - bx, cy - ay - by, cz - az - bz); T(0, u0, v1); Co(r, g, b, a); Av()
    return
  end
  VP:SetUnpacked(cx - ax + bx, cy - ay + by, cz - az + bz); P(VP); T(0, u0, v0); Co(r, g, b, a); Av()
  VP:SetUnpacked(cx + ax + bx, cy + ay + by, cz + az + bz); P(VP); T(0, u1, v0); Co(r, g, b, a); Av()
  VP:SetUnpacked(cx + ax - bx, cy + ay - by, cz + az - bz); P(VP); T(0, u1, v1); Co(r, g, b, a); Av()
  VP:SetUnpacked(cx - ax - bx, cy - ay - by, cz - az - bz); P(VP); T(0, u0, v1); Co(r, g, b, a); Av()
end

-- geomSprite en nombres : centre, axe droit (r), axe haut (u), demi-tailles, coordonnées de texture, couleur.
local function geomSpriteN(e, s, p, ex, ey, ez, Rx, Ry, Rz, Ux, Uy, Uz)
  local k = p.age / p.vie
  local ct = s.courbeTaille and k ^ s.courbeTaille or k
  local taille = p.t0 + (p.t1 - p.t0) * ct
  local alpha = p.a0 * fondu(k, s.entree or 0.1, s.sortie or 0.6)
  local col = p.col
  local cr, cg, cb = col.r, col.g, col.b
  local cf = p.colFin
  if cf then cr = cr + (cf.r - cr) * k; cg = cg + (cf.g - cg) * k; cb = cb + (cf.b - cb) * k end
  local h2 = taille * 0.5
  local w2 = h2 * (s.aspect or 1)
  local px, py, pz = p.pos:Unpack()
  local rx, ry, rz, ux, uy, uz
  local o = s.orient
  if o == "droit" then
    ux, uy, uz = 0, 0, 1
    local pe = s.penche
    if pe then
      local vx, vy, vz = p.vit:Unpack()
      ux, uy, uz = 0 - vx * pe, 0 - vy * pe, 1 - vz * pe
      local n = 1 / (sqrt(ux * ux + uy * uy + uz * uz) + EPS)
      ux, uy, uz = ux * n, uy * n, uz * n
    end
    local wx, wy, wz = px - ex, py - ey, pz - ez
    rx, ry, rz = wy * uz - wz * uy, wz * ux - wx * uz, wx * uy - wy * ux
    local n = 1 / (sqrt(rx * rx + ry * ry + rz * rz) + EPS)
    rx, ry, rz = rx * n, ry * n, rz * n
  elseif o == "vitesse" then
    local vx, vy, vz = p.vit:Unpack()
    local l = sqrt(vx * vx + vy * vy + vz * vz)
    if l < 0.5 then vx, vy, vz = p.vel:Unpack(); l = sqrt(vx * vx + vy * vy + vz * vz) end
    if l < 0.01 then ux, uy, uz = 0, 0, 1 else ux, uy, uz = vx / l, vy / l, vz / l end
    local wx, wy, wz = px - ex, py - ey, pz - ez
    rx, ry, rz = wy * uz - wz * uy, wz * ux - wx * uz, wx * uy - wy * ux
    local n = 1 / (sqrt(rx * rx + ry * ry + rz * rz) + EPS)
    rx, ry, rz = rx * n, ry * n, rz * n
    h2 = h2 + l * (s.etire or 0) * taille
  elseif o == "ecran" then
    local vx, vy, vz = p.vit:Unpack()
    if sqrt(vx * vx + vy * vy + vz * vz) < 0.5 then vx, vy, vz = p.vel:Unpack() end
    local wx, wy, wz = px - ex, py - ey, pz - ez
    local n = 1 / (sqrt(wx * wx + wy * wy + wz * wz) + EPS)
    wx, wy, wz = wx * n, wy * n, wz * n
    local dp = vx * wx + vy * wy + vz * wz
    local qx, qy, qz = vx - wx * dp, vy - wy * dp, vz - wz * dp
    local lq = sqrt(qx * qx + qy * qy + qz * qz)
    if lq < 0.01 then ux, uy, uz = Ux, Uy, Uz
    else local m = 1 / (lq + EPS); ux, uy, uz = qx * m, qy * m, qz * m end
    rx, ry, rz = wy * uz - wz * uy, wz * ux - wx * uz, wx * uy - wy * ux
    n = 1 / (sqrt(rx * rx + ry * ry + rz * rz) + EPS)
    rx, ry, rz = rx * n, ry * n, rz * n
  elseif o == "libre" then
    local A = p.A
    rx, ry, rz = A:Right():Unpack()
    ux, uy, uz = A:Up():Unpack()
  elseif o == "axe" then
    local a = p.rot * RAD
    local cs, sn = cos(a), sin(a)
    local rep = e.rep
    local qx, qy, qz = rep.u:Unpack()
    local wx, wy, wz = rep.w:Unpack()
    rx, ry, rz = qx * cs + wx * sn, qy * cs + wy * sn, qz * cs + wz * sn
    local dx, dy, dz = rep.d:Unpack()
    ux, uy, uz = dy * rz - dz * ry, dz * rx - dx * rz, dx * ry - dy * rx
  elseif o == "sol" then
    local a = p.rot * RAD
    local cs, sn = cos(a), sin(a)
    rx, ry, rz = cs, sn, 0
    ux, uy, uz = -sn, cs, 0
  elseif o == "radial" then
    ux, uy, uz = p.radial:Unpack()
    local wx, wy, wz = px - ex, py - ey, pz - ez
    rx, ry, rz = wy * uz - wz * uy, wz * ux - wx * uz, wx * uy - wy * ux
    local n = 1 / (sqrt(rx * rx + ry * ry + rz * rz) + EPS)
    rx, ry, rz = rx * n, ry * n, rz * n
  else
    local a = p.rot * RAD
    local cs, sn = cos(a), sin(a)
    rx, ry, rz = Rx * cs + Ux * sn, Ry * cs + Uy * sn, Rz * cs + Uz * sn
    ux, uy, uz = Ux * cs - Rx * sn, Uy * cs - Ry * sn, Uz * cs - Rz * sn
  end
  local cx, cy, cz = px, py, pz
  if s.ancre then cx, cy, cz = px + ux * h2, py + uy * h2, pz + uz * h2 end
  if s.tremble then
    local tx, ty, tz = VectorRand():Unpack()
    local t = s.tremble
    cx, cy, cz = cx + tx * t, cy + ty * t, cz + tz * t
  end
  -- aura de recharge vue de l'intérieur (première personne) : ce qui frôle l'œil s'efface, rien ne bouche l'écran
  local of = e.oeilFondu
  if of then
    local dx, dy, dz = cx - ex, cy - ey, cz - ez
    local dd = sqrt(dx * dx + dy * dy + dz * dz)
    if dd < of then alpha = alpha * max(0, (dd - of * 0.4) / (of * 0.6)) end
  end
  local q = s.saccade
  if q then cx, cy, cz = floor(cx / q + 0.5) * q, floor(cy / q + 0.5) * q, floor(cz / q + 0.5) * q end
  if s.clignote then
    local mi = s.clignoteMin or 0.1
    local c = sin(p.age * s.clignote * 6.2832 + p.phase)
    local f = s.carre and (c > 0.2 and 1 or 0) or (0.5 + 0.5 * c) ^ 2
    alpha = alpha * (mi + (1 - mi) * f)
  end
  local G = s.grille or 1
  local fr = 0
  if s.anim then fr = min(G * G - 1, floor(k * G * G))
  elseif s.boucle then fr = floor(p.age * s.boucle + p.phase) % (G * G)
  elseif p.fr then fr = p.fr end
  local gx, gy = fr % G, floor(fr / G)
  local m = 0.5 / ((s.px or 256) * G)
  local u0, u1 = gx / G + m, (gx + 1) / G - m
  if p.miroir then u0, u1 = u1, u0 end
  return cx, cy, cz, rx, ry, rz, ux, uy, uz, w2, h2, u0, gy / G + m, u1, (gy + 1) / G - m, cr, cg, cb, alpha
end

-- couleur d'une passe (était une fermeture recréée par couche et par appel)
local function couleurN(pass, defAdd, cr, cg, cb, a)
  local add = pass.add; if add == nil then add = defAdd end
  local pc = pass.couleur
  if pc then cr, cg, cb = pc.r, pc.g, pc.b end
  a = min(max(a * (pass.alpha or 1), 0), 255)
  if add then local f = a / 255; return cr * f, cg * f, cb * f, 255 end
  return cr, cg, cb, a
end

local function plusLoin(a, b) return a._arkD2 > b._arkD2 end
local GEO = {}   -- géométrie d'une couche à plusieurs passes : 19 nombres par sprite, table réutilisée

-- Œil et axes de la caméra. Tous les états d'une même passe ont la même : le rendu les fait lire une fois (C.Passe(true))
-- au lieu de quatre objets neufs par état (17/12/2026, FPS) ; le reflet de l'eau est une autre passe, il relit les siens.
-- Un aperçu qui donne sa caméra (C.OeilPos / C.OeilAng) passe toujours avant.
local CAM, camLue = {}, false
local function camera()
  if camLue and not (C.OeilPos or C.OeilAng) then return CAM end
  local o, a = C.OeilPos or EyePos(), C.OeilAng or EyeAngles()
  CAM.oeil = o
  CAM.ex, CAM.ey, CAM.ez = o:Unpack()
  CAM.rx, CAM.ry, CAM.rz = a:Right():Unpack()
  CAM.ux, CAM.uy, CAM.uz = a:Up():Unpack()
  return CAM
end
function C.Passe(ouverte)
  camLue = false
  if ouverte then camera(); camLue = true end
end

local function dessinerSpritesN(e, d)
  if POS3 == nil then essaiPos3() end
  local cam = camera()
  local eyeV = cam.oeil
  local ex, ey, ez, Rx, Ry, Rz, Ux, Uy, Uz = cam.ex, cam.ey, cam.ez, cam.rx, cam.ry, cam.rz, cam.ux, cam.uy, cam.uz
  for li, s in ipairs(d.sprites) do
    local liste = e.spr[li]
    local n = #liste
    -- nuée dont la planche n'est pas (ou plus) cuite : rien plutôt que des carrés
    if n > 0 and s.nuee and not NUEES[s.nuee].pret then n = 0 end
    if n > 0 then
      if s.trier then
        for i = 1, n do local q = liste[i]; q._arkD2 = q.pos:DistToSqr(eyeV) end
        table.sort(liste, plusLoin)
      end
      local passes = s.passes
      if not passes then
        passes = s._arkPasseSeule
        if not passes then passes = {{}}; s._arkPasseSeule = passes end
        passes[1].tex = s.tex
      end
      local defAdd = s.add ~= false
      if s.entrelace then
        -- flamme par flamme : chaque sprite dessine toutes ses passes avant le suivant (corps noir + liseré)
        for i = 1, n do
          local cx, cy, cz, rx, ry, rz, ux, uy, uz, w2, h2, u0, v0, u1, v1, cr, cg, cb, a =
            geomSpriteN(e, s, liste[i], ex, ey, ez, Rx, Ry, Rz, Ux, Uy, Uz)
          for _, pass in ipairs(passes) do
            local add = pass.add; if add == nil then add = defAdd end
            render.SetMaterial(matSprite(pass.tex or s.tex, add))
            local sc = pass.echelle or 1
            local r2, g2, b2, a2 = couleurN(pass, defAdd, cr, cg, cb, a)
            -- passe « pleine » : texture entière (une lueur derrière un sprite d'atlas), pas la case de l'atlas
            local a0, b0, a1, b1 = u0, v0, u1, v1
            if pass.pleine then a0, b0, a1, b1 = 0, 0, 1, 1 end
            mesh.Begin(MATERIAL_QUADS, 1)
            quadN(cx, cy, cz, rx, ry, rz, ux, uy, uz, w2 * sc, h2 * sc, a0, b0, a1, b1, r2, g2, b2, a2)
            mesh.End()
          end
        end
      else
        local partage = passes[2] ~= nil and not s.tremble
        if partage then
          for i = 1, n do
            local o = (i - 1) * 19
            GEO[o + 1], GEO[o + 2], GEO[o + 3], GEO[o + 4], GEO[o + 5], GEO[o + 6], GEO[o + 7], GEO[o + 8], GEO[o + 9],
              GEO[o + 10], GEO[o + 11], GEO[o + 12], GEO[o + 13], GEO[o + 14], GEO[o + 15], GEO[o + 16], GEO[o + 17],
              GEO[o + 18], GEO[o + 19] = geomSpriteN(e, s, liste[i], ex, ey, ez, Rx, Ry, Rz, Ux, Uy, Uz)
          end
        end
        for _, pass in ipairs(passes) do
          local add = pass.add; if add == nil then add = defAdd end
          render.SetMaterial(matSprite(pass.tex or s.tex, add))
          local sc = pass.echelle or 1
          local pleine = pass.pleine
          -- par paquets de 2 000 quads au plus (un seul mesh.Begin de plusieurs milliers de quads peut planter le client)
          for debut = 1, n, 2000 do
            local fin = min(n, debut + 1999)
            mesh.Begin(MATERIAL_QUADS, fin - debut + 1)
            for i = debut, fin do
              local cx, cy, cz, rx, ry, rz, ux, uy, uz, w2, h2, u0, v0, u1, v1, cr, cg, cb, a
              if partage then
                local o = (i - 1) * 19
                cx, cy, cz, rx, ry, rz, ux, uy, uz = GEO[o + 1], GEO[o + 2], GEO[o + 3], GEO[o + 4], GEO[o + 5],
                  GEO[o + 6], GEO[o + 7], GEO[o + 8], GEO[o + 9]
                w2, h2, u0, v0, u1, v1, cr, cg, cb, a = GEO[o + 10], GEO[o + 11], GEO[o + 12], GEO[o + 13],
                  GEO[o + 14], GEO[o + 15], GEO[o + 16], GEO[o + 17], GEO[o + 18], GEO[o + 19]
              else
                cx, cy, cz, rx, ry, rz, ux, uy, uz, w2, h2, u0, v0, u1, v1, cr, cg, cb, a =
                  geomSpriteN(e, s, liste[i], ex, ey, ez, Rx, Ry, Rz, Ux, Uy, Uz)
              end
              local r2, g2, b2, a2 = couleurN(pass, defAdd, cr, cg, cb, a)
              if pleine then u0, v0, u1, v1 = 0, 0, 1, 1 end
              quadN(cx, cy, cz, rx, ry, rz, ux, uy, uz, w2 * sc, h2 * sc, u0, v0, u1, v1, r2, g2, b2, a2)
            end
            mesh.End()
          end
        end
      end
    end
  end
end

local function dessinerSprites(e)
  local d = e.def
  if not d.sprites then return end
  if enNombres() then return dessinerSpritesN(e, d) end
  -- un banc qui dessine dans sa propre cam.Start3D donne sa caméra (C.OeilPos / C.OeilAng) ; en jeu : nil
  local eye = C.OeilPos or EyePos(); local ea = C.OeilAng or EyeAngles(); local R, U = ea:Right(), ea:Up()
  for li, s in ipairs(d.sprites) do
    local liste = e.spr[li]
    local n = #liste
    -- nuée dont la planche n'est pas (ou plus) cuite : rien plutôt que des carrés
    if n > 0 and s.nuee and not NUEES[s.nuee].pret then n = 0 end
    if n > 0 then
      if s.trier then table.sort(liste, function(a, b) return a.pos:DistToSqr(eye) > b.pos:DistToSqr(eye) end) end
      local passes = s.passes or {{tex = s.tex}}
      local defAdd = s.add ~= false
      local function couleur(pass, cr, cg, cb, a)
        local add = pass.add; if add == nil then add = defAdd end
        if pass.couleur then cr, cg, cb = pass.couleur.r, pass.couleur.g, pass.couleur.b end
        a = math.Clamp(a * (pass.alpha or 1), 0, 255)
        if add then local f = a / 255; return cr * f, cg * f, cb * f, 255 end
        return cr, cg, cb, a
      end
      if s.entrelace then
        -- flamme par flamme : chaque sprite dessine toutes ses passes avant le suivant (corps noir + liseré)
        for _, p in ipairs(liste) do
          local c, rx, uy, w2, h2, u0, v0, u1, v1, cr, cg, cb, a = geomSprite(e, s, p, eye, R, U)
          for _, pass in ipairs(passes) do
            local add = pass.add; if add == nil then add = defAdd end
            render.SetMaterial(matSprite(pass.tex or s.tex, add))
            local sc = pass.echelle or 1
            local r2, g2, b2, a2 = couleur(pass, cr, cg, cb, a)
            -- passe « pleine » : texture entière (une lueur derrière un sprite d'atlas), pas la case de l'atlas
            local a0, b0, a1, b1 = u0, v0, u1, v1
            if pass.pleine then a0, b0, a1, b1 = 0, 0, 1, 1 end
            mesh.Begin(MATERIAL_QUADS, 1)
            quad(c, rx, uy, w2 * sc, h2 * sc, a0, b0, a1, b1, r2, g2, b2, a2)
            mesh.End()
          end
        end
      else
        for _, pass in ipairs(passes) do
          local add = pass.add; if add == nil then add = defAdd end
          render.SetMaterial(matSprite(pass.tex or s.tex, add))
          local sc = pass.echelle or 1
          -- par paquets de 2 000 quads au plus (un seul mesh.Begin de plusieurs milliers de quads peut planter le client)
          for debut = 1, n, 2000 do
            local fin = math.min(n, debut + 1999)
            mesh.Begin(MATERIAL_QUADS, fin - debut + 1)
            for i = debut, fin do
              local p = liste[i]
              local c, rx, uy, w2, h2, u0, v0, u1, v1, cr, cg, cb, a = geomSprite(e, s, p, eye, R, U)
              local r2, g2, b2, a2 = couleur(pass, cr, cg, cb, a)
              if pass.pleine then u0, v0, u1, v1 = 0, 0, 1, 1 end
              quad(c, rx, uy, w2 * sc, h2 * sc, u0, v0, u1, v1, r2, g2, b2, a2)
            end
            mesh.End()
          end
        end
      end
    end
  end
end

local function dessinerOrbes(e)
  local o = e.def.orbes
  if not o or #e.orbes == 0 then return end
  local c1, c2 = e.def.c1, e.def.c2
  -- un banc qui dessine dans sa propre cam.Start3D donne sa caméra (C.OeilPos / C.OeilAng) ; en jeu : nil
  local eye = C.OeilPos or EyePos(); local ea = C.OeilAng or EyeAngles(); local R, U = ea:Right(), ea:Up()
  if o.passes then
    -- orbes texturées (tomoe...) : face caméra, tournent sur elles-mêmes
    for _, pass in ipairs(o.passes) do
      local add = pass.add ~= false
      render.SetMaterial(matSprite(pass.tex, add))
      mesh.Begin(MATERIAL_QUADS, #e.orbes)
      for k, pos in ipairs(e.orbes) do
        local a = math.rad(-(e.t * (o.tourne or 200)) - k * 360 / #e.orbes)
        local rx, uy = R * math.cos(a) + U * math.sin(a), U * math.cos(a) - R * math.sin(a)
        local t = o.taille * (e.taille or 1) * (pass.echelle or 1) * (1 + 0.06 * math.sin(e.t * 6 + k)) * (0.85 + 0.15 * e.intensite)
        local c = pass.couleur or c1
        local f = (pass.alpha or 1) * e.intensite
        if add then quad(pos, rx, uy, t, t, 0, 0, 1, 1, math.min(255, c.r * f), math.min(255, c.g * f), math.min(255, c.b * f), 255)
        else quad(pos, rx, uy, t, t, 0, 0, 1, 1, c.r, c.g, c.b, math.min(255, 255 * (pass.alpha or 1))) end
      end
      mesh.End()
    end
    return
  end
  render.SetMaterial(matSprite(T.lueur, true))
  mesh.Begin(MATERIAL_QUADS, #e.orbes * 3)
  for k, pos in ipairs(e.orbes) do
    local pul = 1 + 0.12 * math.sin(e.t * 9 + k * 2)
    local t = o.taille * (e.taille or 1) * pul
    quad(pos, R, U, t * 2.2, t * 2.2, 0, 0, 1, 1, c1.r * 0.45, c1.g * 0.45, c1.b * 0.45, 255)
    quad(pos, R, U, t * 1.0, t * 1.0, 0, 0, 1, 1, c1.r, c1.g, c1.b, 255)
    quad(pos, R, U, t * 0.5, t * 0.5, 0, 0, 1, 1, c2.r, c2.g, c2.b, 255)
  end
  mesh.End()
  -- boule de feu animée (planche de fumée lue en boucle, en additif)
  render.SetMaterial(matSprite(T.fumee, true))
  mesh.Begin(MATERIAL_QUADS, #e.orbes)
  for k, pos in ipairs(e.orbes) do
    local fr = math.floor((e.t * 40 + k * 17) % 40) + 8
    local cx, cy = fr % 8, math.floor(fr / 8)
    local a = math.rad(e.t * 60 + k * 90)
    local rx, uy = R * math.cos(a) + U * math.sin(a), U * math.cos(a) - R * math.sin(a)
    local cb = o.couleurBoule or Color(255, 150, 60)
    quad(pos, rx, uy, o.taille * (e.taille or 1) * 1.3, o.taille * (e.taille or 1) * 1.3, cx / 8, cy / 8, (cx + 1) / 8, (cy + 1) / 8, cb.r, cb.g, cb.b, 255)
  end
  mesh.End()
end

-- Éclair : ligne brisée entre a et b, resserrée aux deux bouts.
local function eclair(a, b, seg, amp)
  local pts, dir = {a}, b - a
  local long = dir:Length(); if long < 0.01 then return {a, b} end
  dir:Normalize()
  local an = dir:Angle()
  local rx, ry, rz = an:Right():Unpack()
  local ux, uy, uz = an:Up():Unpack()
  local ax, ay, az = a:Unpack()
  local dx, dy, dz = dir:Unpack()
  -- (un vecteur par point au lieu de huit : 17/12/2026)
  for i = 1, seg - 1 do
    local f = i / seg
    local k, l = amp * math.sin(f * math.pi) ^ 0.7, long * f
    local p = (math.random() * 2 - 1) * k
    local q = (math.random() * 2 - 1) * k
    pts[i + 1] = Vector(ax + dx * l + rx * p + ux * q, ay + dy * l + ry * p + uy * q, az + dz * l + rz * p + uz * q)
  end
  pts[#pts + 1] = b
  return pts
end

function C.Maj(e, base, pointe, tranchant, dt)
  if not e then return end
  local d, now = e.def, (e.t or 0) + dt
  e.t = now
  -- vitesses de la base et de la pointe, dans les deux vecteurs de l'état (nés avec lui, lus seulement ici)
  local vb, vp, idt = e.vb, e.vp, math.max(dt, 1e-4)
  if e.base then
    local x, y, z = base:Unpack()
    local ox, oy, oz = e.base:Unpack()
    vb:SetUnpacked((x - ox) / idt, (y - oy) / idt, (z - oz) / idt)
  else vb:SetUnpacked(0, 0, 0) end
  if e.pointe then
    local x, y, z = pointe:Unpack()
    local ox, oy, oz = e.pointe:Unpack()
    vp:SetUnpacked((x - ox) / idt, (y - oy) / idt, (z - oz) / idt)
  else vp:SetUnpacked(0, 0, 0) end
  e.vitesse = vp:Length()
  e.basePrec, e.pointePrec = e.base, e.pointe
  -- la courbe de l'image précédente (e.courbe est déjà celle de cette image, posée par le rendu avant Maj)
  e.courbePrec, e.courbeMaj = e.courbeMaj, e.courbe
  e.base, e.pointe, e.tranchant = base, pointe, tranchant
  repere(e, base, pointe)
  if e.em then e.em:SetPos((base + pointe) * 0.5) end
  -- historique pour la traînée : un point par 1/60 s au plus (le dernier suit la lame à chaque image) ;
  -- un point par IMAGE faisait des traînées de centaines de points à haut FPS (en jeu, 16/11/2026).
  -- Sans ruban ni filets (auras, pas), personne ne le lit : il reste vide (17/12/2026).
  if d.ruban or d.filets then
    local h1 = e.hist[1]
    if h1 and now - h1.t0 < 1 / 60 then
      h1.b, h1.p, h1.t, h1.v, h1.c = base, pointe, now, e.vitesse, e.courbe
    else
      table.insert(e.hist, 1, {b = base, p = pointe, t = now, t0 = now, v = e.vitesse, c = e.courbe})
    end
    local garde = math.max(d.ruban and d.ruban.duree or 0.2, d.filets and d.filets.duree or 0) + 0.05
    for i = #e.hist, 1, -1 do if now - e.hist[i].t > garde then table.remove(e.hist, i) end end
  end
  -- particules du jeu
  for i, p in ipairs(d.particules or VIDE) do
    local taux = ((p.taux or 0) + (p.tauxVitesse or 0) * math.min(e.vitesse, VMAX_EMISSION)) * e.intensite * e.charge * (e.densite or 1)
    e.acc[i] = math.min((e.acc[i] or 0) + taux * dt, 40)
    while e.acc[i] >= 1 do e.acc[i] = e.acc[i] - 1; emettre(e, p, base, pointe, vb, vp) end
  end
  majSprites(e, dt)
  -- éclairs : on redessine la forme plusieurs fois par seconde, sinon ils ont l'air figés
  if d.eclairs then
    local z = d.eclairs
    e.arcT = e.arcT - dt
    if e.arcT <= 0 then
      e.arcT = 1 / z.freq
      e.arcs = {}
      if e.segments then
        -- aura : arcs entre deux points du corps, et petites branches qui sortent
        for i = 1, z.n do
          local a = pointCorps(e, 1.2); local b = pointCorps(e, 1.2)
          if a:Distance(b) > 30 then b = a + (b - a):GetNormalized() * 30 end
          e.arcs[#e.arcs + 1] = eclair(a, b, 10, z.amp)
        end
        for i = 1, z.branches do
          local a = pointCorps(e, 1.3)
          e.arcs[#e.arcs + 1] = eclair(a, a + sphere(9), 6, 1.2)
        end
      else
      for i = 1, z.n do
        local f0, f1 = rnd(0.12, 0.6), rnd(0.55, 1)
        local a, b = surLame(e, f0) + decalLarg(e), surLame(e, f1) + decalLarg(e)
        e.arcs[#e.arcs + 1] = eclair(a, b, 9, z.amp * (e.taille or 1) ^ 0.6)
      end
      for i = 1, z.branches do
        local a = surLame(e, rnd(0.15, 1)) + decalLarg(e)
        local kk = (e.taille or 1) ^ 0.6
        e.arcs[#e.arcs + 1] = eclair(a, a + (sphere(5) + (tranchant or Vector(0, 0, 0)) * rnd(1.5, 4)) * kk, 5, 0.9 * kk)
      end
      end
    end
    -- décharges : de grands arcs qui sautent de la lame
    if z.decharge and now >= e.prochaineDecharge then
      e.prochaineDecharge = now + rnd(z.decharge.tous[1], z.decharge.tous[2])
      for i = 1, z.decharge.n do
        local a = e.segments and pointCorps(e, 1) or (surLame(e, rnd(0.1, 1)))
        e.decharges[#e.decharges + 1] = {pts = eclair(a, a + (sphere(z.decharge.portee) + Vector(0, 0, rnd(-4, 10))) * (e.taille or 1) ^ 0.6, 12, 2.6 * (e.taille or 1) ^ 0.6), fin = now + z.decharge.duree * rnd(0.6, 1.4)}
      end
      e.flash = 3
    end
    for i = #e.decharges, 1, -1 do if now > e.decharges[i].fin then table.remove(e.decharges, i) end end
  end
  e.flash = math.max(0, (e.flash or 0) - dt * 18)
end

local function poly(pts, mat, larg, col)
  render.SetMaterial(mat)
  render.StartBeam(#pts)
  for i, p in ipairs(pts) do render.AddBeam(p, larg, 0.5, col) end
  render.EndBeam()
end

-- Catmull-Rom pour lisser la traînée entre deux images (les coups vont vite).
local function cr(p0, p1, p2, p3, t)
  local t2, t3 = t * t, t * t * t
  return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end

-- TRAÎNÉE EN NOMBRES (09/12/2026, FPS). Le même calcul que dessinerRuban juste en dessous, sur des nombres.
-- L'ancien chemin créait ~45 vecteurs par point lissé (Catmull-Rom) et ~12 par quad : 2 000 à 4 500 objets par
-- lame et par image dès que la pointe passe le seuil, ce qu'une simple course suffit à faire. Ici : points lissés
-- dans des tableaux plats réutilisés, opacités calculées une fois par point, sommets posés par VP. Mêmes sommets,
-- mêmes couleurs, même ordre, mêmes paquets (preuve hors jeu : test_traits_nombres.py). Coupe-circuit :
-- ark_catalyseurs_ruban_nombres 0 (sh_objets.lua) rend l'ancien chemin, intact.
local cvRuban
local function rubanNombres()
  if not cvRuban then cvRuban = GetConVar("ark_catalyseurs_ruban_nombres") end
  return not cvRuban or cvRuban:GetBool()
end
local RB, RB_C, RB_A = {}, {}, {}   -- 11 nombres par point (b, p, âge, vitesse, courbe) ; a-t-il une courbe ; opacité
local RANGEES_COEUR = {{0, 0.9}, {0.035, 0.35}, {0.09, 0}}

local function crN(a, b, c, d, t, t2, t3)
  return 0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3)
end

-- 17/12/2026, FPS : un bandeau s'ajoute au maillage ouvert (la couleur et le cœur ont souvent la même matière : un seul
-- envoi), un quad dont les deux bouts ont une opacité nulle n'est ni calculé ni envoyé, et chaque point n'est calculé
-- qu'une fois par rangée (il l'était par les quatre quads qui le touchent). Mêmes sommets visibles, mêmes couleurs, même
-- ordre (preuve hors jeu : test_traits_1812.py).
local RG1, RG2 = {}, {}   -- rangées du point précédent et du point courant : x, y, z, r, g, b, a par rangée
local function rangeesPoint(T, i, rg, nr, kr, kg, kb, add)
  local o, al, c = (i - 1) * 11, RB_A[i], RB_C[i]
  local px, py, pz = RB[o + 4], RB[o + 5], RB[o + 6]
  local dx, dy, dz = RB[o + 1] - px, RB[o + 2] - py, RB[o + 3] - pz
  for k = 1, nr do
    local f, m, q = rg[k][1], rg[k][2], k * 7 - 7
    local x, y, z = px + dx * f, py + dy * f, pz + dz * f
    if c then
      local g = 4 * f * (1 - f)
      x, y, z = x + RB[o + 9] * g, y + RB[o + 10] * g, z + RB[o + 11] * g
    end
    T[q + 1], T[q + 2], T[q + 3] = x, y, z
    if add then local v = al * m; T[q + 4], T[q + 5], T[q + 6] = kr * v, kg * v, kb * v
    else T[q + 4], T[q + 5], T[q + 6] = kr, kg, kb end
    T[q + 7] = 255 * al * m
  end
end

local function bandeauN(np, col, rg, add)
  local nr = #rg
  local P, Co, Av = mesh.Position, mesh.Color, mesh.AdvanceVertex
  local kr, kg, kb = col.r, col.g, col.b
  local A, B, pret = RG1, RG2, 0   -- pret : le point dont A porte les rangées
  for i = 1, np - 1 do
    if RB_A[i] > 0 or RB_A[i + 1] > 0 then
      if pret ~= i then rangeesPoint(A, i, rg, nr, kr, kg, kb, add) end
      rangeesPoint(B, i + 1, rg, nr, kr, kg, kb, add)
      for o = 0, (nr - 2) * 7, 7 do
        VP:SetUnpacked(A[o + 1], A[o + 2], A[o + 3]); P(VP); Co(A[o + 4], A[o + 5], A[o + 6], A[o + 7]); Av()
        VP:SetUnpacked(B[o + 1], B[o + 2], B[o + 3]); P(VP); Co(B[o + 4], B[o + 5], B[o + 6], B[o + 7]); Av()
        VP:SetUnpacked(B[o + 8], B[o + 9], B[o + 10]); P(VP); Co(B[o + 11], B[o + 12], B[o + 13], B[o + 14]); Av()
        VP:SetUnpacked(A[o + 8], A[o + 9], A[o + 10]); P(VP); Co(A[o + 11], A[o + 12], A[o + 13], A[o + 14]); Av()
      end
      A, B, pret = B, A, i + 1
    end
  end
end

local function dessinerRubanN(e)
  local r = e.def.ruban; local h = e.hist
  if not r or #h < 3 then return end
  local vmax = 0
  for i = 1, #h do if h[i].v > vmax then vmax = h[i].v end end
  if vmax <= r.seuil then return end
  local nh = #h
  local sub = e.leger and 2 or 4
  local et = e.t
  local np = (nh - 1) * sub
  local duree, seuil, force = r.duree, r.seuil, r.force or 0.6
  -- opacités d'abord : elles disent quels quads se voient, donc quels points calculer
  local n = 0
  for i = 1, nh - 1 do
    local a1, a2 = h[i], h[i + 1]
    local g1, g2, v1, v2 = et - a1.t, et - a2.t, a1.v, a2.v
    for s = 0, sub - 1 do
      local t = s / sub
      n = n + 1
      RB_A[n] = math.Clamp(1 - Lerp(t, g1, g2) / duree, 0, 1) ^ 2 * math.Clamp((Lerp(t, v1, v2) - seuil) / (seuil * 3), 0, 1) * force
    end
  end
  local nq = 0
  for i = 1, np - 1 do if RB_A[i] > 0 or RB_A[i + 1] > 0 then nq = nq + 1 end end
  if nq == 0 then return end
  for i = 1, nh - 1 do
    local o1 = (i - 1) * sub
    -- ce pas d'historique sert-il à un quad visible ? (un point touche le quad d'avant et celui d'après)
    local sert = false
    for k = max(1, o1), min(np, o1 + sub + 1) do if RB_A[k] > 0 then sert = true break end end
    if sert then
      local a0, a1, a2, a3 = h[max(1, i - 1)], h[i], h[i + 1], h[min(nh, i + 2)]
      local b0x, b0y, b0z = a0.b:Unpack()
      local b1x, b1y, b1z = a1.b:Unpack()
      local b2x, b2y, b2z = a2.b:Unpack()
      local b3x, b3y, b3z = a3.b:Unpack()
      local p0x, p0y, p0z = a0.p:Unpack()
      local p1x, p1y, p1z = a1.p:Unpack()
      local p2x, p2y, p2z = a2.p:Unpack()
      local p3x, p3y, p3z = a3.p:Unpack()
      local c = a1.c
      local cx, cy, cz = 0, 0, 0
      if c then cx, cy, cz = c:Unpack() end
      for s = 0, sub - 1 do
        local t = s / sub
        local t2, t3 = t * t, t * t * t
        local o = (o1 + s) * 11
        RB[o + 1] = crN(b0x, b1x, b2x, b3x, t, t2, t3)
        RB[o + 2] = crN(b0y, b1y, b2y, b3y, t, t2, t3)
        RB[o + 3] = crN(b0z, b1z, b2z, b3z, t, t2, t3)
        RB[o + 4] = crN(p0x, p1x, p2x, p3x, t, t2, t3)
        RB[o + 5] = crN(p0y, p1y, p2y, p3y, t, t2, t3)
        RB[o + 6] = crN(p0z, p1z, p2z, p3z, t, t2, t3)
        RB[o + 9], RB[o + 10], RB[o + 11] = cx, cy, cz
        RB_C[o1 + s + 1] = c ~= nil
      end
    end
  end
  local bande = r.bande or 0.55
  if r.couleurs then
    local n = #r.couleurs
    local rgs = r._arkRangeesN
    if not rgs or rgs.bande ~= bande or rgs.n ~= n then
      rgs = {bande = bande, n = n}
      for k = 1, n do
        local f0, f1 = bande * (k - 1) / n, bande * k / n
        rgs[k] = {{max(0, f0 - 0.02), 0}, {(f0 + f1) * 0.5, 0.75}, {f1 + 0.02, 0}}
      end
      r._arkRangeesN = rgs
    end
    -- une bande par couleur (2 rangs de quads chacune) puis le cœur (2 rangs) : même matière, un seul maillage
    render.SetMaterial(BLANC_ADD)
    mesh.Begin(MATERIAL_QUADS, nq * (2 * n + 2))
    for k, col in ipairs(r.couleurs) do bandeauN(np, col, rgs[k], true) end
  else
    local rg = r._arkRangeesN
    if not rg or rg.bande ~= bande then
      rg = {{0, 0.85}, {bande * 0.25, 0.5}, {bande * 0.6, 0.18}, {bande, 0}, bande = bande}
      r._arkRangeesN = rg
    end
    if r.sombre then   -- la couleur en translucide, puis le cœur en additif : deux maillages
      render.SetMaterial(BLANC_SOMBRE)
      mesh.Begin(MATERIAL_QUADS, nq * 3)
      bandeauN(np, r.couleur, rg, false)
      mesh.End()
      render.SetMaterial(BLANC_ADD)
      mesh.Begin(MATERIAL_QUADS, nq * 2)
    else
      render.SetMaterial(BLANC_ADD)
      mesh.Begin(MATERIAL_QUADS, nq * 5)
      bandeauN(np, r.couleur, rg, true)
    end
  end
  bandeauN(np, r.coeur, RANGEES_COEUR, true)
  mesh.End()
end

local function dessinerRuban(e)
  if rubanNombres() then return dessinerRubanN(e) end
  local r = e.def.ruban; local h = e.hist
  if not r or #h < 3 then return end
  -- lame trop lente sur toute la traînée : invisible (alpha nul), donc rien à calculer
  local vmax = 0
  for i = 1, #h do if h[i].v > vmax then vmax = h[i].v end end
  if vmax <= r.seuil then return end
  -- points lissés (mode léger, 08/12/2026 : lame au loin ou au-delà des plus proches, 2 points par pas d'historique au lieu de 4)
  local pts = {}
  local sub = e.leger and 2 or 4
  for i = 1, #h - 1 do
    local a0, a1, a2, a3 = h[math.max(1, i - 1)], h[i], h[i + 1], h[math.min(#h, i + 2)]
    for s = 0, sub - 1 do
      local t = s / sub
      pts[#pts + 1] = {b = cr(a0.b, a1.b, a2.b, a3.b, t), p = cr(a0.p, a1.p, a2.p, a3.p, t), age = Lerp(t, e.t - a1.t, e.t - a2.t), v = Lerp(t, a1.v, a2.v), c = a1.c}
    end
  end
  local duree = r.duree
  local function alphaDe(P) return math.Clamp(1 - P.age / duree, 0, 1) ^ 2 * math.Clamp((P.v - r.seuil) / (r.seuil * 3), 0, 1) * (r.force or 0.6) end
  -- rangées le long de la lame (0 = pointe) avec leur opacité relative
  local function bandeau(mat, col, rangees, add)
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, (#pts - 1) * (#rangees - 1))
    for i = 1, #pts - 1 do
      local A, B = pts[i], pts[i + 1]
      local aA, aB = alphaDe(A), alphaDe(B)
      for k = 1, #rangees - 1 do
        local f0, m0, f1, m1 = rangees[k][1], rangees[k][2], rangees[k + 1][1], rangees[k + 1][2]
        local A0, B0 = A.p + (A.b - A.p) * f0, B.p + (B.b - B.p) * f0
        local A1, B1 = A.p + (A.b - A.p) * f1, B.p + (B.b - B.p) * f1
        if A.c then A0 = A0 + A.c * (4 * f0 * (1 - f0)); A1 = A1 + A.c * (4 * f1 * (1 - f1)) end
        if B.c then B0 = B0 + B.c * (4 * f0 * (1 - f0)); B1 = B1 + B.c * (4 * f1 * (1 - f1)) end
        mesh.Position(A0); mesh.Color(col.r * (add and aA * m0 or 1), col.g * (add and aA * m0 or 1), col.b * (add and aA * m0 or 1), 255 * aA * m0); mesh.AdvanceVertex()
        mesh.Position(B0); mesh.Color(col.r * (add and aB * m0 or 1), col.g * (add and aB * m0 or 1), col.b * (add and aB * m0 or 1), 255 * aB * m0); mesh.AdvanceVertex()
        mesh.Position(B1); mesh.Color(col.r * (add and aB * m1 or 1), col.g * (add and aB * m1 or 1), col.b * (add and aB * m1 or 1), 255 * aB * m1); mesh.AdvanceVertex()
        mesh.Position(A1); mesh.Color(col.r * (add and aA * m1 or 1), col.g * (add and aA * m1 or 1), col.b * (add and aA * m1 or 1), 255 * aA * m1); mesh.AdvanceVertex()
      end
    end
    mesh.End()
  end
  local bande = r.bande or 0.55
  if r.couleurs then
    -- arc-en-ciel : une bande par couleur, de la pointe vers la garde
    local n = #r.couleurs
    for k, col in ipairs(r.couleurs) do
      local f0, f1 = bande * (k - 1) / n, bande * k / n
      bandeau(BLANC_ADD, col, {{math.max(0, f0 - 0.02), 0}, {(f0 + f1) * 0.5, 0.75}, {f1 + 0.02, 0}}, true)
    end
  else
    bandeau(r.sombre and BLANC_SOMBRE or BLANC_ADD, r.couleur, {{0, 0.85}, {bande * 0.25, 0.5}, {bande * 0.6, 0.18}, {bande, 0}}, not r.sombre)
  end
  bandeau(BLANC_ADD, r.coeur, {{0, 0.9}, {0.035, 0.35}, {0.09, 0}}, true)
end

-- Filets d'air (v3) : des lignes fines qui partent de plusieurs points de la lame et restent dans son sillage,
-- ondulent et s'effacent. Couleur prémultipliée (matériau additif).
local function dessinerFilets(e)
  local z = e.def.filets; local h = e.hist
  if not z or #h < 3 then return end
  local vmax = 0
  for i = 1, #h do if h[i].v > vmax then vmax = h[i].v end end
  if vmax <= z.seuil then return end   -- filets invisibles sous le seuil de vitesse
  local pts = {}
  local sub = e.leger and 2 or 4       -- mode léger : 2 points par pas d'historique au lieu de 4 (08/12/2026)
  for i = 1, #h - 1 do
    local a0, a1, a2, a3 = h[math.max(1, i - 1)], h[i], h[i + 1], h[math.min(#h, i + 2)]
    for s = 0, sub - 1 do
      local t = s / sub
      pts[#pts + 1] = {b = cr(a0.b, a1.b, a2.b, a3.b, t), p = cr(a0.p, a1.p, a2.p, a3.p, t), age = Lerp(t, e.t - a1.t, e.t - a2.t), v = Lerp(t, a1.v, a2.v), c = a1.c}
    end
  end
  local c1, c2 = z.couleur or e.def.c1, z.coeur or e.def.c2
  local couches = z.couches or {{3.4, 0.22, c1}, {1, 0.8, c1}, {0.32, 1, c2}}
  -- chaque filet a sa place, sa durée, son épaisseur et ses coupures (pseudo-hasard fixe par filet)
  local function h(k, s) local x = math.sin(k * 12.9898 + s * 78.233) * 43758.5453; return x - math.floor(x) end
  for k = 1, z.n do
    local f = z.de + (z.a - z.de) * math.Clamp((k - 1 + (h(k, 1) - 0.5) * 0.8) / math.max(z.n - 1, 1), 0, 1)
    local ph = k * 2.39
    local duree = z.duree * (0.55 + 0.6 * h(k, 2))
    local larg = z.largeur * (e.taille or 1) * (0.55 + 0.9 * h(k, 3))
    local ond = z.ondule * (e.taille or 1) * (0.5 + h(k, 4))
    local fc = 0.9 + 1.6 * h(k, 5)
    local liste = {}
    for _, P in ipairs(pts) do
      local a = P.age / duree
      if a < 1 then
        local d = P.p - P.b; d = d / math.max(d:Length(), 1e-3)
        local pos = P.b + (P.p - P.b) * f + (P.c and P.c * (4 * f * (1 - f)) or vector_origin) + d * math.sin(P.age * z.freq + ph) * ond * a + HAUT * (z.monte or 0) * P.age
        local vit = math.Clamp((P.v * f - z.seuil) / (z.seuil * 2.5), 0, 1)
        -- coupures : le filet s'interrompt par endroits (vent en rafales), selon l'instant où le point est né
        local naissance = e.t - P.age
        local trou = z.coupures and math.Clamp((math.sin(naissance * fc * 6.2832 + k * 1.7) + 0.35) * 2.2, 0, 1) or 1
        liste[#liste + 1] = {pos, a, vit * trou}
      end
    end
    if #liste >= 2 then
      for ic, couche in ipairs(couches) do
        if e.leger and ic ~= 2 then continue end   -- mode léger : la couche du milieu seule
        render.SetMaterial(MAT.beam)
        render.StartBeam(#liste)
        for i, q in ipairs(liste) do
          local l = 1 - q[2]
          local al = couche[2] * l ^ 1.5 * q[3] * (z.force or 1) * e.intensite * math.min(1, (i - 1) / 4 + 0.25)
          local c = couche[3]
          render.AddBeam(q[1], larg * couche[1] * (0.25 + 0.75 * l), 0.5, Color(math.min(255, c.r * al), math.min(255, c.g * al), math.min(255, c.b * al), 255))
        end
        render.EndBeam()
      end
    end
  end
end

-- FILETS EN NOMBRES (16/12/2026, FPS). Le même calcul que dessinerFilets juste au-dessus : la lame « vent » créait 13 400
-- vecteurs et 1 900 couleurs par image dès la marche, vingt fois une lame ordinaire. Mêmes points, mêmes couleurs, même
-- ordre (preuve hors jeu : test_filets.py, 22 millions de valeurs, écart 4e-14). Coupe-circuit : ark_catalyseurs_ruban_nombres 0.
local FL, FL_V, FL_K, FL_POS, FL_COL = {}, {}, {}, Vector(0, 0, 0), Color(0, 0, 0, 255)
local function dessinerFiletsN(e)
  local z, h = e.def.filets, e.hist
  local nh = #h
  if not z or nh < 3 then return end
  local vmax = 0
  for i = 1, nh do if h[i].v > vmax then vmax = h[i].v end end
  if vmax <= z.seuil then return end
  local sub, et, np = e.leger and 2 or 4, e.t, 0
  for i = 1, nh - 1 do
    local a0, a1, a2, a3 = h[max(1, i - 1)], h[i], h[i + 1], h[min(nh, i + 2)]
    local b0x, b0y, b0z = a0.b:Unpack() local b1x, b1y, b1z = a1.b:Unpack()
    local b2x, b2y, b2z = a2.b:Unpack() local b3x, b3y, b3z = a3.b:Unpack()
    local p0x, p0y, p0z = a0.p:Unpack() local p1x, p1y, p1z = a1.p:Unpack()
    local p2x, p2y, p2z = a2.p:Unpack() local p3x, p3y, p3z = a3.p:Unpack()
    local cx, cy, cz = 0, 0, 0
    if a1.c then cx, cy, cz = a1.c:Unpack() end
    for s = 0, sub - 1 do
      local t = s / sub
      local t2, t3, o = t * t, t * t * t, np * 11
      local bx, by, bz = crN(b0x, b1x, b2x, b3x, t, t2, t3), crN(b0y, b1y, b2y, b3y, t, t2, t3), crN(b0z, b1z, b2z, b3z, t, t2, t3)
      FL[o + 1], FL[o + 2], FL[o + 3] = bx, by, bz
      FL[o + 4], FL[o + 5], FL[o + 6] = crN(p0x, p1x, p2x, p3x, t, t2, t3) - bx, crN(p0y, p1y, p2y, p3y, t, t2, t3) - by, crN(p0z, p1z, p2z, p3z, t, t2, t3) - bz
      FL[o + 7], FL[o + 8] = Lerp(t, et - a1.t, et - a2.t), Lerp(t, a1.v, a2.v)
      FL[o + 9], FL[o + 10], FL[o + 11] = cx, cy, cz
      np = np + 1
    end
  end
  local c1, c2 = z.couleur or e.def.c1, z.coeur or e.def.c2
  local couches = z.couches or {{3.4, 0.22, c1}, {1, 0.8, c1}, {0.32, 1, c2}}
  local taille, monte, force = e.taille or 1, z.monte or 0, (z.force or 1)
  local function hz(k, s) local x = math.sin(k * 12.9898 + s * 78.233) * 43758.5453; return x - math.floor(x) end
  render.SetMaterial(MAT.beam)
  for k = 1, z.n do
    local f = z.de + (z.a - z.de) * math.Clamp((k - 1 + (hz(k, 1) - 0.5) * 0.8) / max(z.n - 1, 1), 0, 1)
    local ph, duree = k * 2.39, z.duree * (0.55 + 0.6 * hz(k, 2))
    local larg, ond = z.largeur * taille * (0.55 + 0.9 * hz(k, 3)), z.ondule * taille * (0.5 + hz(k, 4))
    local fc, kc, n = 0.9 + 1.6 * hz(k, 5), 4 * f * (1 - f), 0
    for i = 1, np do
      local o = (i - 1) * 11
      local age = FL[o + 7]
      local a = age / duree
      if a < 1 then
        local dx, dy, dz = FL[o + 4], FL[o + 5], FL[o + 6]
        local w = f + math.sin(age * z.freq + ph) * ond * a / max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-3)
        local vit = math.Clamp((FL[o + 8] * f - z.seuil) / (z.seuil * 2.5), 0, 1)
        local trou = z.coupures and math.Clamp((math.sin((et - age) * fc * 6.2832 + k * 1.7) + 0.35) * 2.2, 0, 1) or 1
        local q = n * 3
        FL_V[q + 1] = FL[o + 1] + dx * w + FL[o + 9] * kc
        FL_V[q + 2] = FL[o + 2] + dy * w + FL[o + 10] * kc
        FL_V[q + 3] = FL[o + 3] + dz * w + FL[o + 11] * kc + monte * age
        n = n + 1
        local l = 1 - a
        FL_K[n * 2 - 1], FL_K[n * 2] = 0.25 + 0.75 * l, l ^ 1.5 * (vit * trou) * force * e.intensite * min(1, (n - 1) / 4 + 0.25)
      end
    end
    if n >= 2 then
      for ic = e.leger and 2 or 1, e.leger and 2 or #couches do
        local co = couches[ic]
        local lg, fo, c = larg * co[1], co[2], co[3]
        render.StartBeam(n)
        for i = 1, n do
          local al, q = fo * FL_K[i * 2], (i - 1) * 3
          FL_POS:SetUnpacked(FL_V[q + 1], FL_V[q + 2], FL_V[q + 3])
          FL_COL.r, FL_COL.g, FL_COL.b = min(255, c.r * al), min(255, c.g * al), min(255, c.b * al)
          render.AddBeam(FL_POS, lg * FL_K[i * 2 - 1], 0.5, FL_COL)
        end
        render.EndBeam()
      end
    end
  end
end

-- Trait le long de la lame (droite, ou 7 points sur la courbe) ; matériau déjà posé, decal = décalage en nombres.
-- Les 7 points sont calculés une fois pour les quatre traits de la lueur, dans un tableau plat (17/12/2026, FPS) : une lame
-- courbe, donc tout katana, créait plus de cent objets par porteur et par image.
local LC, VP2 = {}, Vector()
local function pointsLame(e)
  if not e.courbe then return end
  local bx, by, bz = e.base:Unpack()
  local x, y, z = e.pointe:Unpack()
  local cx, cy, cz = e.courbe:Unpack()
  x, y, z = x - bx, y - by, z - bz
  for i = 0, 6 do
    local f, o = i / 6, i * 3
    local g = 4 * f * (1 - f)
    LC[o + 1], LC[o + 2], LC[o + 3] = bx + x * f + cx * g, by + y * f + cy * g, bz + z * f + cz * g
  end
end
local function beamLame(e, larg, col, dx, dy, dz)
  if not e.courbe then
    if not dx then render.DrawBeam(e.base, e.pointe, larg, 0.5, 0.5, col) return end
    local x, y, z = e.base:Unpack() VP:SetUnpacked(x + dx, y + dy, z + dz)
    x, y, z = e.pointe:Unpack() VP2:SetUnpacked(x + dx, y + dy, z + dz)
    render.DrawBeam(VP, VP2, larg, 0.5, 0.5, col)
    return
  end
  dx, dy, dz = dx or 0, dy or 0, dz or 0
  render.StartBeam(7)
  for o = 0, 18, 3 do
    VP:SetUnpacked(LC[o + 1] + dx, LC[o + 2] + dy, LC[o + 3] + dz)
    render.AddBeam(VP, larg, 0.5, col)
  end
  render.EndBeam()
end

------------------------------------------------------------------------
-- VRAIS MODÈLES 3D (07/12/2026, Noël ; Slayn : « de vraies boules de Noël… des vrais sucres d'orge »).
-- d.modeles = { {mdl = "models/….mdl", n = 3, taille = 8 (plus grande dimension, en unités), rayon = 20,
--   hauteur = 0.5 ou {bas, haut} (fraction de l'axe base -> pointe : pieds -> haut de la tête pour une aura,
--   garde -> pointe pour une lame ; répartie sur les n), vitesse = 1.2 (rad/s, négatif = l'autre sens), phase,
--   ondule (montée-descente), tourne (°/s sur lui-même), incline, roulis, lacet, balance (°, va-et-vient),
--   face = true (tourné vers la caméra), skin, sous = {[i] = matériau}, couleur = Color (modulation),
--   lueur = Color (halo additif derrière, alpha compris), lueurTaille, zone = "tete" (au-dessus de la pointe) + decale} }
-- d.modelesPas = {chance = 0.6, {mdl, taille, vie = 0.9, monte = 12, tourne = 200, incline, roulis, skin, sous, lueur}, …} : à chaque pied
--   posé (C.Pas), une copie jaillit de l'empreinte, monte en tournant, grossit puis s'efface.
-- Tailles, rayons et décalages suivent la taille de la lame (e.taille).
-- Un ClientsideModel par entrée, jamais dessiné par le moteur (NoDraw) : on le repose et on le dessine autant de
-- fois qu'il faut à chaque image. Il part 10 s après sa dernière image (timer) : rien ne reste quand plus personne
-- ne porte l'effet. Au plus MODELES_IMAGE dessins par image, tous porteurs confondus ; mode léger = moitié moins.
------------------------------------------------------------------------
C.MODELES = C.MODELES or {}   -- [entrée de def] = {ent, vu, echelle, centre, sAct} ; false = modèle absent
local MODELES_IMAGE = 60
local modelesImage, modelesFrame = 0, -1
local LUMIERE_MODELES = {{type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.4, 1.3, 1.15), dir = Vector(0, 0, -1)}}
local AUCUNE_LUMIERE = {}
local posModeles = {}

local function csModele(m)
  local c = C.MODELES[m]
  if c == false then return end
  if c and IsValid(c.ent) then c.vu = RealTime(); return c end
  -- contenu absent (article pas encore téléchargé) : on n'essaie plus. Pas util.IsValidModel : côté client il
  -- répond faux pour tout modèle pas encore préchargé (vu au banc le 07/12).
  if not file.Exists(m.mdl, "GAME") then C.MODELES[m] = false; return end
  local ent = ClientsideModel(m.mdl, RENDERGROUP_OPAQUE)
  if not IsValid(ent) then return end
  ent:SetNoDraw(true)
  ent:DrawShadow(false)
  for i, mat in pairs(m.sous or {}) do ent:SetSubMaterial(i, mat) end
  local mn, mx = ent:GetModelBounds()
  local dim = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, 0.01)
  c = {ent = ent, vu = RealTime(), echelle = (m.taille or dim) / dim, centre = (mn + mx) * 0.5}
  C.MODELES[m] = c
  return c
end

-- échelle d'une copie : centrée puis réduite (le modèle tourne sur lui-même autour de son milieu, pas de son
-- origine) ; la matrice n'est refaite que si l'échelle change
local function echelleModele(c, s)
  if c.sAct == s then return end
  c.sAct = s
  local mat = Matrix()
  mat:Scale(Vector(s, s, s))
  mat:Translate(-c.centre)
  c.ent:EnableMatrix("RenderMultiply", mat)
end

timer.Create("ARK_Catalyseurs_Modeles", 5, 0, function()
  local t = RealTime()
  for m, c in pairs(C.MODELES) do
    if c and t - c.vu > 10 then
      if IsValid(c.ent) then c.ent:Remove() end
      C.MODELES[m] = nil
    end
  end
end)

local function poser(np, c, m, pos, a, ang, s)
  local p = posModeles[np] or {}
  posModeles[np] = p
  p.c, p.m, p.pos, p.a, p.ang, p.s = c, m, pos, a, ang, s
end

-- MODÈLES EN NOMBRES (09/12/2026, FPS). Le même calcul que dessinerModeles juste en dessous, sur des nombres.
-- L'ancien chemin créait ~20 objets par copie (position, angle, halo) : ~110 par Lame de Noël (5 copies) et ~290 par
-- aura de Noël (14 copies), à chaque image. Ici : un vecteur et un angle par case, réutilisés ; halos posés par
-- quadN ; une matrice d'échelle par modèle, refaite sur place. Mêmes poses, mêmes halos, même éclairage, même ordre
-- (preuve hors jeu : test_modeles_nombres.py). Coupe-circuit : ark_catalyseurs_modeles_nombres 0 (sh_objets.lua).
local cvModeles
local function modelesNombres()
  if not cvModeles then cvModeles = GetConVar("ark_catalyseurs_modeles_nombres") end
  return not cvModeles or cvModeles:GetBool()
end
local posModelesN = {}
local VS, VC, VDIR = Vector(), Vector(), Vector()
local DIR_LUM = Vector(0, 0, -1)

-- échelle comme echelleModele, sans objet neuf. Une matrice PAR MODÈLE : EnableMatrix peut garder la matrice en
-- référence, jamais une matrice partagée entre deux modèles.
local function echelleModeleN(c, s)
  if c.sAct == s then return end
  c.sAct = s
  local mat = c.mtxN
  if mat then mat:Identity() else mat = Matrix(); c.mtxN = mat end
  VS:SetUnpacked(s, s, s)
  mat:Scale(VS)
  local ce = c.centre
  VC:SetUnpacked(-ce.x, -ce.y, -ce.z)
  mat:Translate(VC)
  c.ent:EnableMatrix("RenderMultiply", mat)
end

-- lacet de la direction (x, y), comme Vector:Angle().y : 0 à 360, 0 pour une direction verticale
local function lacetVers(x, y)
  if x == 0 and y == 0 then return 0 end
  local l = math.deg(math.atan2(y, x))
  if l < 0 then l = l + 360 end
  return l
end

local function poserN(np, c, m, x, y, z, a, ap, ay, ar, s)
  local p = posModelesN[np]
  if not p then p = {pos = Vector(), ang = Angle()}; posModelesN[np] = p end
  p.c, p.m, p.x, p.y, p.z, p.a, p.s = c, m, x, y, z, a, s
  p.pos:SetUnpacked(x, y, z)
  p.ang:SetUnpacked(ap, ay, ar)
end

local function dessinerModelesN(e)
  local d = e.def
  local mpas = e.mpas
  if not (d.modeles or (mpas and mpas[1])) or not e.base then return end
  local f = FrameNumber()
  if f ~= modelesFrame then modelesFrame, modelesImage = f, 0 end
  if modelesImage >= MODELES_IMAGE then return end
  local K = e.taille or 1
  local eye = C.OeilPos or EyePos()
  local ea = C.OeilAng or EyeAngles()
  local ex, ey, ez = eye:Unpack()
  local t = e.t
  local np = 0
  -- 1) positions de toutes les copies
  -- a) en orbite autour de l'axe (aura, lame)
  local al = math.min(1, e.intensite or 0)
  if d.modeles and al > 0.02 then
    local bx, by, bz = e.base:Unpack()
    local qx, qy, qz = e.pointe:Unpack()
    local ax, ay, az = qx - bx, qy - by, qz - bz
    local long = sqrt(ax * ax + ay * ay + az * az)
    if long >= 1 then
      local dx, dy, dz = ax / long, ay / long, az / long
      VDIR:SetUnpacked(dx, dy, dz)
      local angA = VDIR:Angle()
      local ux, uy, uz = angA:Right():Unpack()
      local wx, wy, wz = angA:Up():Unpack()
      for _, m in ipairs(d.modeles) do
        local c = csModele(m)
        if c then
          local n = m.n or 1
          if e.leger and n > 1 then n = math.ceil(n / 2) end
          for k = 1, n do
            if modelesImage + np >= MODELES_IMAGE then break end
            local px, py, pz, a
            if m.zone == "tete" then
              a = 0
              local o = (m.decale or 10) + (m.ondule or 0) * math.sin(t * 2 + k)
              px, py, pz = qx + dx * o * K, qy + dy * o * K, qz + dz * o * K
            else
              a = t * (m.vitesse or 1) + (k - 1) / n * math.pi * 2 + (m.phase or 0)
              local h = m.hauteur or 0.5
              if istable(h) then h = h[1] + (h[2] - h[1]) * (n > 1 and (k - 1) / (n - 1) or 0.5) end
              local ca, sa = math.cos(a), math.sin(a)
              local ro = m.rayon or 18
              local so = (m.ondule or 0) * math.sin(t * 1.7 + k * 2.1) * K
              px = bx + ax * h + (ux * ca + wx * sa) * ro * K + dx * so
              py = by + ay * h + (uy * ca + wy * sa) * ro * K + dy * so
              pz = bz + az * h + (uz * ca + wz * sa) * ro * K + dz * so
            end
            -- aura : rien ne bouche l'écran, une copie qui frôle l'œil s'efface (première personne)
            local aE = al
            if e.segments then
              local fx, fy, fz = px - ex, py - ey, pz - ez
              local dE = sqrt(fx * fx + fy * fy + fz * fz)
              if dE < 40 then aE = al * math.Clamp((dE - 12) / 28, 0, 1) end
            end
            if aE > 0.02 then
              local lacet
              if m.face then lacet = lacetVers(ex - px, ey - py) + (m.lacet or 0)
              else lacet = math.deg(a) + (m.lacet or 0) + t * (m.tourne or 0) + k * 77 end
              local bal = m.balance and m.balance * math.sin(t * 2.6 + k * 1.9) or 0
              np = np + 1
              poserN(np, c, m, px, py, pz, aE, (m.incline or 0) + bal, lacet, m.roulis or 0, K)
            end
          end
        end
      end
    end
  end
  -- b) celles qui jaillissent des empreintes (C.Pas)
  if mpas then
    for i = #mpas, 1, -1 do
      local q = mpas[i]
      local m = q.m
      local x = (t - q.t0) / (m.vie or 0.9)
      if x >= 1 or x < 0 then
        table.remove(mpas, i)
      elseif modelesImage + np < MODELES_IMAGE then
        local c = csModele(m)
        if c then
          -- monte vite puis ralentit ; grossit en jaillissant, rétrécit en s'effaçant
          local s = math.min(1, x / 0.18) * (x > 0.7 and 1 - (x - 0.7) / 0.3 * 0.6 or 1)
          local aE = x > 0.7 and 1 - (x - 0.7) / 0.3 or 1
          if s > 0.02 and aE > 0.02 then
            np = np + 1
            local qx, qy, qz = q.pos:Unpack()
            poserN(np, c, m, qx, qy, qz + ((m.monte or 12) * (1 - (1 - x) ^ 2) + (m.taille or 4) * 0.5 * s), aE,
              m.incline or 0, q.lacet + t * (m.tourne or 200), m.roulis or 0, s)
          end
        end
      end
    end
  end
  if np == 0 then return end
  -- 2) halos additifs derrière (dessinés avant : le modèle passe devant)
  local Rx, Ry, Rz = ea:Right():Unpack()
  local Ux, Uy, Uz = ea:Up():Unpack()
  render.SetMaterial(matSprite(T.lueur, true))
  mesh.Begin(MATERIAL_QUADS, np)
  for i = 1, np do
    local p = posModelesN[i]
    local lc = p.m.lueur
    local tl = lc and (p.m.lueurTaille or (p.m.taille or 8) * 1.3) * p.s or 0
    local k = lc and p.a * (lc.a / 255) or 0
    quadN(p.x, p.y, p.z, Rx, Ry, Rz, Ux, Uy, Uz, tl, tl, 0, 0, 1, 1,
      lc and lc.r * k or 0, lc and lc.g * k or 0, lc and lc.b * k or 0, 255)
  end
  mesh.End()
  -- 3) les modèles : éclairage propre (lisibles de jour comme de nuit) + une lumière venue de la caméra
  -- pour les reflets des boules brillantes (phong)
  local fx, fy, fz = ea:Forward():Unpack()
  DIR_LUM:SetUnpacked(fx * 0.7 - Ux * 0.7, fy * 0.7 - Uy * 0.7, fz * 0.7 - Uz * 0.7)
  DIR_LUM:Normalize()
  LUMIERE_MODELES[1].dir = DIR_LUM
  render.SuppressEngineLighting(true)
  render.ResetModelLighting(0.55, 0.52, 0.5)
  render.SetModelLighting(BOX_TOP, 1, 0.97, 0.92)
  render.SetLocalModelLights(LUMIERE_MODELES)
  for i = 1, np do
    local p = posModelesN[i]
    local m, c = p.m, p.c
    local ent = c.ent
    echelleModeleN(c, c.echelle * p.s)
    if m.skin then ent:SetSkin(m.skin) end
    local col = m.couleur
    if col then render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255) end
    render.SetBlend(p.a)
    ent:SetRenderOrigin(p.pos)
    ent:SetRenderAngles(p.ang)
    ent:InvalidateBoneCache()
    ent:SetupBones()
    ent:DrawModel()
    if col then render.SetColorModulation(1, 1, 1) end
  end
  modelesImage = modelesImage + np
  render.SetBlend(1)
  render.SetLocalModelLights(AUCUNE_LUMIERE)
  render.SuppressEngineLighting(false)
end

local function dessinerModeles(e)
  if modelesNombres() then return dessinerModelesN(e) end
  local d = e.def
  local mpas = e.mpas
  if not (d.modeles or (mpas and mpas[1])) or not e.base then return end
  local f = FrameNumber()
  if f ~= modelesFrame then modelesFrame, modelesImage = f, 0 end
  if modelesImage >= MODELES_IMAGE then return end
  local K = e.taille or 1
  local eye = C.OeilPos or EyePos()
  local ea = C.OeilAng or EyeAngles()
  local t = e.t
  local np = 0
  -- 1) positions de toutes les copies
  -- a) en orbite autour de l'axe (aura, lame)
  local al = math.min(1, e.intensite or 0)
  if d.modeles and al > 0.02 then
    local base, pointe = e.base, e.pointe
    local axe = pointe - base
    local long = axe:Length()
    if long >= 1 then
      local dirA = axe / long
      local angA = dirA:Angle()
      local u, w = angA:Right(), angA:Up()
      for _, m in ipairs(d.modeles) do
        local c = csModele(m)
        if c then
          local n = m.n or 1
          if e.leger and n > 1 then n = math.ceil(n / 2) end
          for k = 1, n do
            if modelesImage + np >= MODELES_IMAGE then break end
            local pos, a
            if m.zone == "tete" then
              a = 0
              pos = pointe + dirA * ((m.decale or 10) + (m.ondule or 0) * math.sin(t * 2 + k)) * K
            else
              a = t * (m.vitesse or 1) + (k - 1) / n * math.pi * 2 + (m.phase or 0)
              local h = m.hauteur or 0.5
              if istable(h) then h = h[1] + (h[2] - h[1]) * (n > 1 and (k - 1) / (n - 1) or 0.5) end
              pos = base + axe * h + (u * math.cos(a) + w * math.sin(a)) * (m.rayon or 18) * K
                + dirA * ((m.ondule or 0) * math.sin(t * 1.7 + k * 2.1) * K)
            end
            -- aura : rien ne bouche l'écran, une copie qui frôle l'œil s'efface (première personne)
            local aE = al
            if e.segments then
              local dE = pos:Distance(eye)
              if dE < 40 then aE = al * math.Clamp((dE - 12) / 28, 0, 1) end
            end
            if aE > 0.02 then
              local lacet
              if m.face then lacet = (eye - pos):Angle().y + (m.lacet or 0)
              else lacet = math.deg(a) + (m.lacet or 0) + t * (m.tourne or 0) + k * 77 end
              local bal = m.balance and m.balance * math.sin(t * 2.6 + k * 1.9) or 0
              np = np + 1
              poser(np, c, m, pos, aE, Angle((m.incline or 0) + bal, lacet, m.roulis or 0), K)
            end
          end
        end
      end
    end
  end
  -- b) celles qui jaillissent des empreintes (C.Pas)
  if mpas then
    for i = #mpas, 1, -1 do
      local q = mpas[i]
      local m = q.m
      local x = (t - q.t0) / (m.vie or 0.9)
      if x >= 1 or x < 0 then
        table.remove(mpas, i)
      elseif modelesImage + np < MODELES_IMAGE then
        local c = csModele(m)
        if c then
          -- monte vite puis ralentit ; grossit en jaillissant, rétrécit en s'effaçant
          local s = math.min(1, x / 0.18) * (x > 0.7 and 1 - (x - 0.7) / 0.3 * 0.6 or 1)
          local aE = x > 0.7 and 1 - (x - 0.7) / 0.3 or 1
          if s > 0.02 and aE > 0.02 then
            np = np + 1
            local pos = q.pos + Vector(0, 0, (m.monte or 12) * (1 - (1 - x) ^ 2) + (m.taille or 4) * 0.5 * s)
            poser(np, c, m, pos, aE, Angle(m.incline or 0, q.lacet + t * (m.tourne or 200), m.roulis or 0), s)
          end
        end
      end
    end
  end
  if np == 0 then return end
  -- 2) halos additifs derrière (dessinés avant : le modèle passe devant)
  local R, U = ea:Right(), ea:Up()
  render.SetMaterial(matSprite(T.lueur, true))
  mesh.Begin(MATERIAL_QUADS, np)
  for i = 1, np do
    local p = posModeles[i]
    local lc = p.m.lueur
    local tl = lc and (p.m.lueurTaille or (p.m.taille or 8) * 1.3) * p.s or 0
    local k = lc and p.a * (lc.a / 255) or 0
    quad(p.pos, R, U, tl, tl, 0, 0, 1, 1, lc and lc.r * k or 0, lc and lc.g * k or 0, lc and lc.b * k or 0, 255)
  end
  mesh.End()
  -- 3) les modèles : éclairage propre (lisibles de jour comme de nuit) + une lumière venue de la caméra
  -- pour les reflets des boules brillantes (phong)
  LUMIERE_MODELES[1].dir = (ea:Forward() * 0.7 - ea:Up() * 0.7):GetNormalized()
  render.SuppressEngineLighting(true)
  render.ResetModelLighting(0.55, 0.52, 0.5)
  render.SetModelLighting(BOX_TOP, 1, 0.97, 0.92)
  render.SetLocalModelLights(LUMIERE_MODELES)
  for i = 1, np do
    local p = posModeles[i]
    local m, c = p.m, p.c
    local ent = c.ent
    echelleModele(c, c.echelle * p.s)
    if m.skin then ent:SetSkin(m.skin) end
    local col = m.couleur
    if col then render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255) end
    render.SetBlend(p.a)
    ent:SetRenderOrigin(p.pos)
    ent:SetRenderAngles(p.ang)
    ent:InvalidateBoneCache()
    ent:SetupBones()
    ent:DrawModel()
    if col then render.SetColorModulation(1, 1, 1) end
  end
  modelesImage = modelesImage + np
  render.SetBlend(1)
  render.SetLocalModelLights(AUCUNE_LUMIERE)
  render.SuppressEngineLighting(false)
end
C.DessinerModeles = dessinerModeles

-- HÉLICES EN NOMBRES (09/12/2026, FPS). Le même calcul que le bloc « if d.helice » de C.Dessiner, sur des nombres.
-- L'ancien chemin créait ~9 vecteurs et 2 couleurs par point : ~900 objets par lame et par image pour une hélice
-- double pleine (Lame de Noël, 35 porteurs sur 45 le 09/12). Ici : points dans un tableau plat réutilisé, posés par
-- VP, couleur réutilisée (même plafond à 255 que Color()). Mêmes points, mêmes largeurs, même défilement de la
-- texture, mêmes couleurs, même ordre (preuve hors jeu : test_traits_nombres.py). Coupe-circuit :
-- ark_catalyseurs_helice_nombres 0 (sh_objets.lua) rend l'ancien chemin, intact.
local cvHelice
local function heliceNombres()
  if not cvHelice then cvHelice = GetConVar("ark_catalyseurs_helice_nombres") end
  return not cvHelice or cvHelice:GetBool()
end
local HX = {}   -- 3 nombres par point
-- Ce qui ne dépend que du nombre de points (14 ou 40), calculé une fois pour toutes (17/12/2026, FPS) : sin(f·pi), poids
-- de couleur d'un point (puissance 1,6), opacité de la bande texturée.
local PROFILS = {}
local function profilHelice(nb)
  local p = PROFILS[nb]
  if p then return p.sinus, p.poids, p.bande end
  p = {sinus = {}, poids = {}, bande = {}}
  for i = 0, nb do
    local s = sin(i / nb * math.pi)
    local c = s ^ 1.6
    p.sinus[i + 1], p.poids[i + 1], p.bande[i + 1] = s, c, min(1, c ^ 0.45 * 1.4)
  end
  PROFILS[nb] = p
  return p.sinus, p.poids, p.bande
end

local function dessinerHeliceN(e, hz, base, pointe, K, c1, c2)
  -- (les deux perpendiculaires à l'axe sont celles du repère, posé par C.Maj sur les mêmes base et pointe)
  local ux, uy, uz = e.rep.u:Unpack()
  local wx, wy, wz = e.rep.w:Unpack()
  local bx, by, bz = base:Unpack()
  local ax, ay, az = pointe:Unpack()
  ax, ay, az = ax - bx, ay - by, az - bz
  local courbe = e.courbe
  local cx, cy, cz = 0, 0, 0
  if courbe then cx, cy, cz = courbe:Unpack() end
  local pi = math.pi
  local et = e.t
  local inten = e.intensite
  local nb = e.leger and 14 or 40   -- mode léger (loin, ou garde-fou serré) : hélice moins fine
  local npt = nb + 1
  local SIN, POIDS, BANDE = profilHelice(nb)
  local r0 = max(hz.rayon * K, (e.largeurLame or 0) * 0.6)
  local CB = couleurB(255, 255, 255, 255)   -- la couleur réutilisée, remplie à la main dans les boucles
  for k = 0, hz.n - 1 do
    for i = 0, nb do
      local f = i / nb
      local a = f * hz.tours * pi * 2 - et * hz.vitesse + k * pi * 2 / hz.n
      local r = hz.fixe and r0 * (0.55 + 0.45 * SIN[i + 1])
        or r0 * (0.35 + 0.65 * SIN[i + 1]) * (0.75 + 0.35 * sin(et * (2.3 + k) + f * 5 + k * 2))
      local ca, sa = cos(a), sin(a)
      local px, py, pz = bx + ax * f, by + ay * f, bz + az * f
      if courbe then
        local g = 4 * f * (1 - f)
        px, py, pz = px + cx * g, py + cy * g, pz + cz * g
      end
      local o = i * 3
      HX[o + 1] = px + (ux * ca + wx * sa) * r
      HX[o + 2] = py + (uy * ca + wy * sa) * r
      HX[o + 3] = pz + (uz * ca + wz * sa) * r
    end
    local cs = hz.couleurs and hz.couleurs[k % #hz.couleurs + 1] or c1
    if hz.tex then
      local lt = hz.texLargeur * K
      render.SetMaterial(MAT.beam)
      render.StartBeam(npt)
      local halo = hz.halo or 60
      couleurB(cs.r, cs.g, cs.b, 255)
      for i = 1, npt do
        local o = (i - 1) * 3
        VP:SetUnpacked(HX[o + 1], HX[o + 2], HX[o + 3])
        CB.a = min(halo * POIDS[i] * inten, 255)
        render.AddBeam(VP, lt * 2.4, 0.5, CB)
      end
      render.EndBeam()
      local tc = hz.texCouleur or cs
      render.SetMaterial(matSprite(hz.tex, hz.texAdd == true))
      render.StartBeam(npt)
      local v = et * (hz.defile or 0)
      local pas = (hz.repete or 2) * K
      local texAdd, tr, tg, tb = hz.texAdd, tc.r, tc.g, tc.b
      couleurB(tr, tg, tb, 255)
      for i = 1, npt do
        local o = (i - 1) * 3
        local x, y, z = HX[o + 1], HX[o + 2], HX[o + 3]
        if i > 1 then
          local dx, dy, dz = x - HX[o - 2], y - HX[o - 1], z - HX[o]
          v = v + sqrt(dx * dx + dy * dy + dz * dz) / pas
        end
        local al = BANDE[i] * inten
        VP:SetUnpacked(x, y, z)
        if texAdd then CB.r, CB.g, CB.b = min(tr * al, 255), min(tg * al, 255), min(tb * al, 255)
        else CB.a = min(255 * al, 255) end
        render.AddBeam(VP, lt, v, CB)
      end
      render.EndBeam()
    else
      local lk = hz.largeur * K
      render.SetMaterial(MAT.beam)
      for ic = 1, 3 do
        if not (e.leger and ic ~= 2) then
          local larg, alpha, c
          if ic == 1 then larg, alpha, c = lk * 4, 40, cs
          elseif ic == 2 then larg, alpha, c = lk, 160, cs
          else larg, alpha, c = lk * 0.3, 230, (hz.coeur or c2) or cs end
          render.StartBeam(npt)
          couleurB(c.r, c.g, c.b, 255)
          for i = 1, npt do
            local o = (i - 1) * 3
            VP:SetUnpacked(HX[o + 1], HX[o + 2], HX[o + 3])
            CB.a = min(alpha * POIDS[i] * inten, 255)
            render.AddBeam(VP, larg, 0.5, CB)
          end
          render.EndBeam()
        end
      end
    end
  end
end

-- HALO DES AURAS EN NOMBRES (09/12/2026, FPS) : voir C.Dessiner. Coupe-circuit : ark_catalyseurs_halo_nombres 0.
local cvHalo
local function haloNombres()
  if not cvHalo then cvHalo = GetConVar("ark_catalyseurs_halo_nombres") end
  return not cvHalo or cvHalo:GetBool()
end

function C.Dessiner(e)
  if not e or not e.base then return end
  local K = e.taille or 1
  local KE = K ^ 0.6
  local d, base, pointe = e.def, e.base, e.pointe
  local pulse = 1 + math.sin(e.t * 7) * (d.lueur.pulse or 0) + (e.flash or 0) * 0.15
  local c1, c2 = d.c1, d.c2
  -- sprites d'abord (fumées derrière), puis la lueur de la lame par-dessus
  dessinerSprites(e)
  dessinerOrbes(e)
  dessinerModeles(e)
  if e.segments then
    -- aura : halo qui épouse la silhouette (un trait doux large par segment du corps)
    local a = math.min(255, d.lueur.alpha * pulse * e.intensite)
    -- pas de segment (les pas) ou intensité nulle (aura finie, ses derniers sprites en vol) : des traits noirs en
    -- additif n'ajoutent rien (17/12/2026)
    if a > 0 and e.segments[1] then
    render.SetMaterial(MAT.beam)
    if haloNombres() then
      -- les deux couleurs ne dépendent pas du segment : faites une fois par image au lieu de deux par segment
      -- (~28 objets -> 2 par aura). Mêmes traits, mêmes couleurs, même ordre (test_halo_nombres.py).
      local cLarge = Color(c1.r * a / 255 * 0.3, c1.g * a / 255 * 0.3, c1.b * a / 255 * 0.3, 255)
      local cSerre = Color(c1.r * a / 255 * 0.5, c1.g * a / 255 * 0.5, c1.b * a / 255 * 0.5, 255)
      local lg = d.lueur.largeur or 3
      for _, sg in ipairs(e.segments) do
        local l = sg.r * lg
        render.DrawBeam(sg.a, sg.b, l * 2.2 * pulse, 0.5, 0.5, cLarge)
        render.DrawBeam(sg.a, sg.b, l * pulse, 0.5, 0.5, cSerre)
      end
    else
    for _, sg in ipairs(e.segments) do
      local l = sg.r * (d.lueur.largeur or 3)
      render.DrawBeam(sg.a, sg.b, l * 2.2 * pulse, 0.5, 0.5, Color(c1.r * a / 255 * 0.3, c1.g * a / 255 * 0.3, c1.b * a / 255 * 0.3, 255))
      render.DrawBeam(sg.a, sg.b, l * pulse, 0.5, 0.5, Color(c1.r * a / 255 * 0.5, c1.g * a / 255 * 0.5, c1.b * a / 255 * 0.5, 255))
    end
    end
    end
  elseif not e.modePas then
  -- lueur le long de la lame : halo large, halo serré, fil de lumière sur le tranchant
  -- (couleurB : la même couleur réutilisée, plafonnée comme Color() ; le jeu la lit pendant l'appel)
  local ca = math.min(255, d.lueur.alpha * pulse * e.intensite)
  render.SetMaterial(MAT.beam)
  local LL = math.max(d.lueur.largeur * K, (e.largeurLame or 0) * 1.1)
  pointsLame(e)
  beamLame(e, LL * 1.1 * pulse, couleurB(c1.r, c1.g, c1.b, ca * 0.35))
  local col = couleurB(c1.r, c1.g, c1.b, ca)
  beamLame(e, LL * 0.4 * pulse, col)
  beamLame(e, LL * 0.16 * pulse, col)
  local fx, fy, fz = 0, 0, 0
  if e.tranchant then fx, fy, fz = e.tranchant:Unpack() end
  beamLame(e, d.lueur.coeur * 0.3 * K, couleurB(c2.r, c2.g, c2.b, 140 * e.intensite), fx * 0.35, fy * 0.35, fz * 0.35)
  render.SetMaterial(MAT.glow)
  render.DrawSprite(pointe, 3 * K * pulse, 3 * K * pulse, couleurB(c1.r, c1.g, c1.b, 90))
  end
  -- éclairs
  if d.eclairs then
    local ec = d.eclairs.couleur or c1
    if d.eclairs.sombre then
      -- éclairs noirs : gaine lumineuse, cœur noir
      local noir = Color(4, 0, 8, 255)
      for _, a in ipairs(e.arcs) do
        poly(a, MAT.beam, 4.2 * KE, Color(ec.r, ec.g, ec.b, 110))
        poly(a, MAT.beam, 1.9 * KE, Color(ec.r, ec.g, ec.b, 255))
        poly(a, BEAM_SOMBRE, 1.25 * KE, noir)
      end
      for _, a in ipairs(e.decharges) do
        poly(a.pts, MAT.beam, 7.5 * KE, Color(ec.r, ec.g, ec.b, 120))
        poly(a.pts, MAT.beam, 3 * KE, Color(ec.r, ec.g, ec.b, 255))
        poly(a.pts, BEAM_SOMBRE, 2.0 * KE, noir)
        render.SetMaterial(MAT.glow)
        render.DrawSprite(a.pts[#a.pts], 7 * KE, 7 * KE, Color(ec.r, ec.g, ec.b, 170))
      end
    else
    local kt = d.eclairs.traits or 1
    for _, a in ipairs(e.arcs) do
      if not e.leger then poly(a, MAT.beam, 3.2 * kt * KE, Color(ec.r, ec.g, ec.b, 70)) end
      poly(a, MAT.beam, 1.1 * kt * KE, Color(ec.r, ec.g, ec.b, 230))
      if not e.leger then poly(a, MAT.beam, 0.28 * kt * KE, Color(255, 255, 255, 255)) end
    end
    for _, a in ipairs(e.decharges) do
      poly(a.pts, MAT.beam, 6 * kt * KE, Color(ec.r, ec.g, ec.b, 80))
      poly(a.pts, MAT.beam, 1.8 * kt * KE, Color(ec.r, ec.g, ec.b, 245))
      poly(a.pts, MAT.beam, 0.45 * kt * KE, Color(255, 255, 255, 255))
      render.SetMaterial(MAT.glow)
      render.DrawSprite(a.pts[#a.pts], 7 * KE, 7 * KE, Color(ec.r, ec.g, ec.b, 170))
      render.DrawSprite(a.pts[1], 5 * KE, 5 * KE, Color(c2.r, c2.g, c2.b, 200))
    end
    end
  end
  if d.helice and heliceNombres() then
    dessinerHeliceN(e, d.helice, base, pointe, K, c1, c2)
  else
  if d.helice then
    local hz = d.helice
    local axe = pointe - base; local long = axe:Length(); local dirA = axe / math.max(long, 0.01)
    local u = dirA:Angle():Right(); local w = dirA:Angle():Up()
    for k = 0, hz.n - 1 do
      local pts, cols = {}, {}
      local nb = e.leger and 14 or 40   -- mode léger (loin, ou garde-fou serré) : hélice moins fine
      for i = 0, nb do
        local f = i / nb
        local a = f * hz.tours * math.pi * 2 - e.t * hz.vitesse + k * math.pi * 2 / hz.n
        local r0 = math.max(hz.rayon * K, (e.largeurLame or 0) * 0.6)
        -- hélice « fixe » (chaînes, dragon) : rayon régulier, sans tremblement
        local r = hz.fixe and r0 * (0.55 + 0.45 * math.sin(f * math.pi))
          or r0 * (0.35 + 0.65 * math.sin(f * math.pi)) * (0.75 + 0.35 * math.sin(e.t * (2.3 + k) + f * 5 + k * 2))
        pts[#pts + 1] = base + axe * f + (e.courbe and e.courbe * (4 * f * (1 - f)) or vector_origin) + (u * math.cos(a) + w * math.sin(a)) * r
        cols[#cols + 1] = math.sin(f * math.pi) ^ 1.6
      end
      local cs = hz.couleurs and hz.couleurs[k % #hz.couleurs + 1] or c1
      if hz.tex then
        -- hélice texturée (v5) : halo doux puis une bande de texture qui se répète le long de l'hélice et défile
        local lt = hz.texLargeur * K
        render.SetMaterial(MAT.beam)
        render.StartBeam(#pts)
        for i, pt in ipairs(pts) do render.AddBeam(pt, lt * 2.4, 0.5, Color(cs.r, cs.g, cs.b, (hz.halo or 60) * cols[i] * e.intensite)) end
        render.EndBeam()
        local tc = hz.texCouleur or cs
        render.SetMaterial(matSprite(hz.tex, hz.texAdd == true))
        render.StartBeam(#pts)
        local v = e.t * (hz.defile or 0)
        local pas = (hz.repete or 2) * K
        for i, pt in ipairs(pts) do
          if i > 1 then v = v + pt:Distance(pts[i - 1]) / pas end
          local al = math.min(1, cols[i] ^ 0.45 * 1.4) * e.intensite
          if hz.texAdd then render.AddBeam(pt, lt, v, Color(tc.r * al, tc.g * al, tc.b * al, 255))
          else render.AddBeam(pt, lt, v, Color(tc.r, tc.g, tc.b, 255 * al)) end
        end
        render.EndBeam()
      else
        for ic, couche in ipairs({{hz.largeur * K * 4, 40}, {hz.largeur * K, 160}, {hz.largeur * K * 0.3, 230, true}}) do
          if e.leger and ic ~= 2 then continue end
          render.SetMaterial(MAT.beam)
          render.StartBeam(#pts)
          for i, pt in ipairs(pts) do
            local c = couche[3] and (hz.coeur or c2) or cs
            render.AddBeam(pt, couche[1], 0.5, Color(c.r, c.g, c.b, couche[2] * cols[i] * e.intensite))
          end
          render.EndBeam()
        end
      end
    end
  end
  end
  dessinerRuban(e)
  if rubanNombres() then dessinerFiletsN(e) else dessinerFilets(e) end
  if e.em and e.dessinerEmetteur then e.em:Draw() end
end

-- catalyseurs v3 (cl_liste_lames.lua), quel que soit l'ordre de chargement
if ARK_CATALYSEURS_LAMES then ARK_CATALYSEURS_LAMES(C) end
-- catalyseurs v5 (cl_liste_v5.lua)
if ARK_CATALYSEURS_V5 then ARK_CATALYSEURS_V5(C) end

-- AURAS DE RECHARGE DE CHAKRA (16/11/2026) : mise à jour à partir des segments du corps (os du joueur,
-- voir cl_rendu.lua). segments = {{a = Vector, b = Vector, r = rayon, tronc = true?}, ...} ; sol = point au
-- sol sous le joueur ; tete = haut de la tête ; mains = {main gauche, main droite}. L'axe d'émission va des
-- pieds au haut de la tête (orbites, hélices et orbes tournent autour du corps).
local AXE_X_AURA = Vector(1, 0, 0)
function C.MajAura(e, segments, sol, tete, mains, dt)
  if not e then return end
  for _, sg in ipairs(segments) do sg.poids = sg.a:Distance(sg.b) * sg.r + 0.01 end
  e.segments, e.sol, e.tete, e.mains = segments, sol, tete, mains
  C.Maj(e, sol, tete, AXE_X_AURA, dt)
end
-- auras (cl_liste_auras.lua), quel que soit l'ordre de chargement
if ARK_CATALYSEURS_AURAS then ARK_CATALYSEURS_AURAS(C) end

-- EMPREINTES DE PAS (12/11/2026) : à chaque pied posé, les couches « pas = n » lâchent n sprites à cet endroit.
-- Les couches « alignePas » (orient "sol") prennent la direction de la marche ; pied gauche = texture en miroir.
-- NIVEAU LÉGER DES PAS (09/12/2026, FPS des cosmétiques ; banc à 32 porteurs : 25 ms par image au dessin des pas, 100 à 300
-- sprites par porteur pour un budget de 8 à 16). Ces sprites naissaient hors du budget de l'état, qui ne bride que
-- l'émission continue. Pour un porteur au niveau léger (ni soi, ni les 4 plus proches dans le champ, cl_rendu.lua), le
-- rendu pose e.rafale (charge x garde-fou) et e.vieK : les rafales d'un pas (flammes, gerbes, fleurs) suivent e.rafale,
-- tout ce qui naît d'un pas vit e.vieK fois moins longtemps. L'empreinte elle-même (« alignePas ») reste à chaque pas.
-- Soi et les 4 plus proches : nil, rien ne change. Secours : ark_catalyseurs_pas_leger 0.
function C.Pas(e, pos, lacet, gauche)
  if not e or not e.rep then return end
  local rafale, vieK = e.rafale, e.vieK
  for li, s in ipairs(e.def.sprites or {}) do
    if s.pas then
      local nb = val(s.pas)
      if rafale and not s.alignePas then nb = nb * rafale end
      local n = math.floor(nb + math.random())
      for k = 1, n do
        local h = pos.z + (s.hauteurPas or 0.3)
        local p = nouveauSprite(e, s, 0, pos + Vector(0, 0, s.hauteurPas or 0.3))
        if vieK then p.vie = p.vie * vieK end
        -- jamais sous le sol ; les sprites à plat restent exactement à leur hauteur
        if s.orient == "sol" then p.pos = Vector(p.pos.x, p.pos.y, h) elseif p.pos.z < h then p.pos = Vector(p.pos.x, p.pos.y, h) end
        -- orient "sol" : le haut de la texture (les orteils) suit uy = (-sin a, cos a) ; a = lacet - 90 => uy = direction de marche
        -- (avec lacet + 90 les empreintes étaient posées talon devant : retour de Slayn le 12/11)
        if s.alignePas then p.rot = lacet - 90 + (s.rotPas or 0); p.vrot = 0; p.miroir = gauche end
        -- rien ne la fait bouger (vitesse, gravité, rotation, orbite, attraction et lien nuls) : figée, voir majSprites
        local vx, vy, vz = p.vel:Unpack()
        if vx == 0 and vy == 0 and vz == 0 and p.vrot == 0 and not (p.w or p.A or s.gravite or s.attire or s.lie) then p.fige = true end
        e.spr[li][#e.spr[li] + 1] = p
      end
    end
  end
  -- Noël (07/12/2026) : un vrai modèle (boule, paquet…) jaillit de l'empreinte, une fois sur « chance »
  local mp = e.def.modelesPas
  if mp and mp[1] and math.random() < (mp.chance or 0.6) * (rafale or 1) then
    e.mpas = e.mpas or {}
    if #e.mpas < 8 then e.mpas[#e.mpas + 1] = {m = mp[math.random(#mp)], pos = Vector(pos), t0 = e.t, lacet = math.random(0, 359)} end
  end
end

-- empreintes de pas (cl_liste_pas.lua), quel que soit l'ordre de chargement
if ARK_CATALYSEURS_PAS then ARK_CATALYSEURS_PAS(C) end

