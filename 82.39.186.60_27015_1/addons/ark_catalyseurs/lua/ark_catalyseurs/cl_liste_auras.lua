-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_liste_auras.lua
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
-- AURAS DE RECHARGE DE CHAKRA (16/11/2026) : 25 auras ajoutées à ARK_CATALYSEURS.Auras.
-- Copie de cl_ark_catalyseurs_auras.lua du studio (Passation-Boutique-Arkaia/catalyseurs) : même rendu
-- que les vidéos de la boutique. Elles remplacent la lueur commune de la recharge (arkaia_1_chakra_add)
-- pendant que le joueur recharge (voir sv_catalyseurs.lua et cl_rendu.lua).
function ARK_CATALYSEURS_AURAS(C)
local T = C.T
local A = C.Auras
local function c(r, g, b, a) return Color(r, g, b, a) end

-- Base commune : la recharge de chakra.
-- o = {nom, famille, c1, c2, fond, souffle (couleur de la colonne), souffle2, alpha, densite, voile,
--      etincelles (couleur ou false), sol, solA, force, lueur, plus = {couches en plus}, helice, orbes, eclairs}
local function recharge(o)
  local k = o.densite or 1
  local col = o.souffle or o.c1
  local d = {nom = o.nom, famille = o.famille, c1 = o.c1, c2 = o.c2, fond = o.fond, bloom = o.bloom,
    lueur = {largeur = 1.2, alpha = o.lueur or 16, pulse = 0.15},
    lumiere = {force = o.force or 1.1, scintille = 0.1},
    helice = o.helice, orbes = o.orbes, eclairs = o.eclairs, modeles = o.modeles, sprites = {}}
  local S = d.sprites
  -- colonne de chakra : grandes lueurs douces qui naissent autour des jambes et montent jusqu'au haut de la tête
  -- en se fondant en une seule brume (pas des points séparés).
  -- 02/12/2026 (retour de Slayn : « certaines se voient très bien, l'aura de sable du Sakin est invisible ») : en
  -- jeu, 150 lueurs à 12 % d'opacité prenaient à elles seules ~100 des sprites permis par aura (cl_rendu) et les
  -- éléments propres de chaque aura (flammes, étoiles, sceau…) n'avaient plus de place. Même lumière en 2,7 fois
  -- moins de sprites (taux / 2,7, opacité x 2,7) ; la brume reste une brume.
  S[#S + 1] = {tex = T.lueur, taux = 55 * k, vie = {1.0, 1.4}, taille = {11, 15}, tailleFin = {24, 32}, alpha = math.min(120, (o.alpha or 30) * 2.7), couleur = {col, o.souffle2 or col}, rayon = {3, 11}, de = -0.05, a = 0.5, vel = Vector(0, 0, 22), velAlea = 4, gravite = Vector(0, 0, 34), frein = 0.15, entree = 0.3, sortie = 0.65}
  -- halo doux derrière le buste
  S[#S + 1] = {tex = T.lueur, zone = "tronc", epaisseur = 0.6, taux = 10, vie = {0.6, 1.0}, taille = {34, 44}, alpha = (o.halo or 26) * 1.3, couleur = {col}, vel = Vector(0, 0, 6), entree = 0.3, sortie = 0.5}
  -- voile qui épouse la silhouette (même règle que la colonne : moins de sprites, plus opaques)
  S[#S + 1] = {tex = T.lueur, zone = "corps", epaisseur = 1.8, taux = 30 * k, vie = {0.5, 0.8}, taille = {9, 13}, tailleFin = {11, 16}, alpha = math.min(120, (o.voile or 34) * 2.6), couleur = {col}, vel = Vector(0, 0, 14), entree = 0.3, sortie = 0.5}
  -- fines étincelles qui montent
  if o.etincelles ~= false then
    S[#S + 1] = {tex = T.braise, orient = "vitesse", etire = 0.01, zone = "corps", epaisseur = 2, taux = 16 * k, vie = {0.8, 1.3}, taille = {0.6, 1.0}, alpha = 210, couleur = {o.etincelles or o.c2}, vel = Vector(0, 0, 42), velAlea = 6, frein = 0.4, entree = 0.1, sortie = 0.5}
  end
  -- lueur au sol
  S[#S + 1] = {tex = T.lueur, orient = "sol", zone = "sol", disque = 2, taux = 6, vie = {0.6, 0.9}, taille = {44, 54}, alpha = o.solA or 42, couleur = {o.sol or col}, entree = 0.3, sortie = 0.5}
  for _, s in ipairs(o.plus or {}) do S[#S + 1] = s end
  return d
end

------------------------------------------------------------------------
-- Chakra
------------------------------------------------------------------------
A.chakra_bleu = recharge({nom = "Chakra bleu", famille = "chakra", c1 = c(80, 140, 255), c2 = c(210, 232, 255), fond = c(3, 10, 30),
  souffle = c(80, 130, 255), souffle2 = c(110, 160, 255), alpha = 44, voile = 46,
  plus = {
    -- flammèches de chakra bleues sur le buste (02/12/2026 : la base seule ne se voyait pas de jour)
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", zone = "tronc", epaisseur = 1.8, taux = 12, vie = {0.5, 0.75}, taille = {6, 8.5}, tailleFin = {7, 10}, alpha = 95, couleur = {c(60, 120, 255), c(90, 150, 255)}, vel = Vector(0, 0, 16), decaleHaut = 0.2, entree = 0, sortie = 1},
  }})

A.kyubi = recharge({nom = "Manteau du Kyūbi", famille = "chakra", c1 = c(255, 110, 30), c2 = c(255, 214, 150), fond = c(30, 8, 2),
  souffle = c(255, 100, 25), souffle2 = c(255, 130, 40), alpha = 40, sol = c(255, 80, 15),
  plus = {
    -- bulles de chakra qui montent
    {tex = T.bulle, zone = "corps", epaisseur = 2, taux = 9, vie = {0.8, 1.3}, taille = {1.6, 3}, alpha = 170, couleur = {c(255, 150, 70)}, vel = Vector(0, 0, 18), velAlea = 3, entree = 0.2, sortie = 0.7},
    -- quelques flammèches sur les épaules
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", zone = "tronc", epaisseur = 1.8, taux = 12, vie = {0.5, 0.75}, taille = {6, 8.5}, tailleFin = {7, 10}, alpha = 80, couleur = {c(255, 90, 20), c(255, 120, 30)}, vel = Vector(0, 0, 16), decaleHaut = 0.2, entree = 0, sortie = 1},
  }})

A.huit_portes = recharge({nom = "Huit Portes", famille = "chakra", c1 = c(60, 240, 160), c2 = c(220, 255, 240), fond = c(2, 20, 14),
  souffle = c(50, 220, 140), souffle2 = c(80, 250, 170), alpha = 38,
  plus = {
    -- vapeur d'énergie qui s'échappe du corps
    {tex = T.fumee, grille = 8, anim = true, zone = "corps", epaisseur = 1.6, taux = 12, vie = {0.8, 1.2}, taille = {5, 7}, tailleFin = {12, 16}, courbeTaille = 0.6, alpha = 60, couleur = {c(70, 230, 150)}, vel = Vector(0, 0, 34), velAlea = 4, frein = 0.5, rot = 30, entree = 0, sortie = 1},
    -- pression : un anneau qui part du sol de temps en temps
    {tex = T.anneau, orient = "sol", zone = "sol", disque = 1, taux = 0.6, vie = {0.9, 1.2}, taille = {10, 12}, tailleFin = {52, 60}, courbeTaille = 0.5, alpha = 90, couleur = {c(140, 255, 210)}, entree = 0.05, sortie = 0.3},
  }})

A.amaterasu = recharge({nom = "Flammes d'Amaterasu", famille = "chakra", c1 = c(150, 60, 255), c2 = c(232, 210, 255), fond = c(16, 5, 30),
  souffle = c(120, 40, 235), souffle2 = c(150, 60, 255), alpha = 40, etincelles = c(200, 150, 255),
  plus = {
    -- filets de fumée noire qui montent du corps
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, zone = "corps", epaisseur = 1.6, taux = 10, vie = {1.0, 1.5}, taille = {4, 6}, tailleFin = {9, 13}, alpha = 120, couleur = {c(8, 2, 14)}, vel = Vector(0, 0, 22), velAlea = 3, frein = 0.6, rot = 20, entree = 0, sortie = 1},
    -- petites flammes noires aux pieds
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", trier = true, zone = "anneauSol", disque = {6, 12}, taux = 16, vie = {0.5, 0.8}, taille = {7, 9}, tailleFin = {8, 11}, alpha = 255, couleur = {c(170, 85, 255)}, vel = Vector(0, 0, 8), decaleHaut = 0.3, entree = 0, sortie = 1,
      passes = {{tex = T.bord, echelle = 1.07}, {tex = T.corps, add = false, couleur = c(8, 2, 14)}}},
  }})

A.susanoo = recharge({nom = "Esprit Susanoo", famille = "chakra", c1 = c(150, 100, 255), c2 = c(232, 222, 255), fond = c(10, 6, 30),
  souffle = c(130, 80, 255), souffle2 = c(160, 110, 255), alpha = 38,
  plus = {
    -- côtes spectrales : anneaux pâles autour du buste
    {tex = T.anneau, orient = "axe", taux = 1.4, vie = {1.4, 1.8}, taille = {28, 32}, tailleFin = {30, 34}, alpha = 60, couleur = {c(170, 130, 255)}, lie = 1, de = 0.48, a = 0.78, entree = 0.35, sortie = 0.55},
    -- éclats violets qui tournent lentement
    {tex = T.cristal2, orient = "libre", culbute = 60, taux = 3, vie = {1.8, 2.6}, taille = {4, 6}, aspect = 0.5, alpha = 140, couleur = {c(180, 150, 255)}, orbite = {0.6, 0.9}, rayon = {16, 20}, vF = {0.01, 0.04}, de = 0.2, a = 0.8, entree = 0.2, sortie = 0.7},
  }})

A.ermite = recharge({nom = "Mode Ermite", famille = "chakra", c1 = c(255, 170, 60), c2 = c(255, 240, 190), fond = c(22, 12, 2),
  souffle = c(255, 160, 50), souffle2 = c(230, 200, 80), alpha = 36,
  plus = {
    -- énergie naturelle : points qui montent du sol
    {tex = T.lueur, zone = "anneauSol", disque = {4, 20}, taux = 40, vie = {1.2, 1.8}, taille = {0.9, 1.6}, alpha = 255, couleur = {c(255, 210, 110), c(200, 255, 140), c(255, 180, 70)}, vel = Vector(0, 0, 22), velAlea = 3, frein = 0.3, entree = 0.2, sortie = 0.6},
    -- quelques feuilles qui tournent
    {tex = T.feuille1, orient = "libre", culbute = 140, add = false, trier = true, taux = 2.2, vie = {2.4, 3.2}, taille = {4.5, 6}, alpha = 255, couleur = {c(255, 255, 255)}, orbite = {0.9, 1.4}, sens = 1, rayon = {15, 20}, vF = {0.04, 0.08}, de = 0.05, a = 0.5, entree = 0.15, sortie = 0.75},
  }})

------------------------------------------------------------------------
-- Éléments
------------------------------------------------------------------------
A.raiton = recharge({nom = "Armure de foudre", famille = "element", c1 = c(110, 175, 255), c2 = c(232, 244, 255), fond = c(2, 8, 30),
  souffle = c(90, 150, 255), souffle2 = c(140, 190, 255), alpha = 36,
  -- petits arcs qui crépitent sur le corps (peu, fins)
  eclairs = {n = 3, freq = 14, amp = 1.6, branches = 2, traits = 1.6, couleur = c(140, 200, 255)},
  plus = {
    {tex = T.lueur, zone = "corps", epaisseur = 1.3, taux = 18, vie = {0.06, 0.14}, taille = {6, 9}, alpha = 120, couleur = {c(170, 215, 255)}, entree = 0, sortie = 0.3},
  }})

A.givre = recharge({nom = "Souffle de glace", famille = "element", c1 = c(130, 205, 255), c2 = c(236, 248, 255), fond = c(3, 14, 30),
  souffle = c(110, 190, 255), souffle2 = c(170, 225, 255), alpha = 36, etincelles = c(230, 245, 255),
  plus = {
    -- brume froide qui coule autour des pieds
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, zone = "anneauSol", disque = {6, 14}, taux = 9, vie = {1.4, 2.0}, taille = {8, 11}, tailleFin = {17, 23}, alpha = 150, couleur = {c(120, 170, 230)}, velAlea = 4, vel = Vector(0, 0, 2), frein = 0.6, rot = 10, entree = 0, sortie = 1},
    -- flocons qui descendent
    {tex = T.flocon, orient = "libre", culbute = 50, zone = "corps", epaisseur = 3.5, taux = 14, vie = {1.8, 2.6}, taille = {3.5, 5.5}, alpha = 240, couleur = {c(170, 215, 255)}, gravite = Vector(0, 0, -6), velAlea = 2, entree = 0.15, sortie = 0.7},
    -- éclats de glace qui tournent autour du corps
    {tex = T.cristal2, orient = "libre", culbute = 60, add = false, trier = true, taux = 4, vie = {1.8, 2.6}, taille = {4, 6}, aspect = 0.5, alpha = 220, couleur = {c(150, 205, 255)}, orbite = {0.6, 1.0}, rayon = {13, 18}, vF = {0.01, 0.05}, de = 0.1, a = 0.85, entree = 0.2, sortie = 0.7},
  }})

A.tourbillon = recharge({nom = "Tourbillon de vent", famille = "element", c1 = c(150, 255, 226), c2 = c(248, 255, 253), fond = c(4, 18, 20),
  souffle = c(120, 240, 210), alpha = 30, etincelles = false,
  plus = {
    -- croissants d'air qui tournent autour du corps
    {tex = T.croissant, orient = "axe", taux = 3.5, vie = {0.7, 1.0}, taille = {22, 28}, tailleFin = {30, 36}, courbeTaille = 0.55, alpha = 110, couleur = {c(170, 255, 236), c(225, 255, 250)}, tourne = {300, 420}, lie = 1, de = 0.08, a = 0.95, entree = 0.2, sortie = 0.45},
    -- filets d'air en spirale
    {tex = T.trait, orient = "vitesse", etire = 0.016, aspect = 0.45, taux = 22, vie = {0.35, 0.55}, taille = {3.5, 5}, alpha = 160, couleur = {c(190, 255, 240)}, orbite = {6, 8}, sens = 1, rayon = {14, 20}, vF = {0.05, 0.12}, de = 0.02, a = 0.85, entree = 0.2, sortie = 0.45},
  }})

-- Sable d'or (Sakin). 02/12/2026, retour de Slayn : « l'aura de sable du Sakin est invisible ». Elle ne tenait
-- qu'à une poussière d'or très fine (0,6 à 1,1 u : moins d'un pixel à quelques mètres) et à la colonne dorée,
-- qui ne se voit pas sur du sable ou de la neige. Comme les auras qui se voient bien (chaînes, feux de renard,
-- pétales) : des éléments francs, construits comme les deux auras les plus visibles du banc :
--   - comme les Chaînes : deux COURANTS DE SABLE en hélice texturée (volute ocre, peu transparente, qui s'écoule)
--     qui s'enroulent autour du corps ;
--   - comme l'Ombre de Nara : volutes de sable à cœur ocre dense et liseré doré (passes entrelacées), qui
--     tournent autour du corps ;
--   - grains d'or plus gros (ils doivent se voir à quelques mètres), éclats, anneau de sable soulevé aux pieds.
A.sable_or = recharge({nom = "Sable d'or", famille = "element", c1 = c(255, 186, 60), c2 = c(255, 242, 196), fond = c(24, 15, 3),
  souffle = c(255, 170, 50), souffle2 = c(255, 200, 90), alpha = 34, densite = 0.7, etincelles = false,
  helice = {n = 2, tours = 1.4, vitesse = 1.1, rayon = 16, fixe = true, tex = T.volute, texLargeur = 5, repete = 6, defile = 1.6, texCouleur = c(196, 146, 66), halo = 60, largeur = 1, couleurs = {c(255, 180, 60)}},
  plus = {
    -- volutes de sable qui tournent autour du corps (cœur ocre dense, liseré doré)
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, entrelace = true, taux = 12, vie = {1.1, 1.6}, taille = {9, 12}, tailleFin = {15, 19}, alpha = 225, couleur = {c(164, 118, 52), c(180, 132, 60)}, orbite = {2.2, 3.0}, sens = 1, rayon = {12, 17}, vRayon = {-1.5, 1.5}, vF = {0.05, 0.14}, de = 0.0, a = 0.75, rot = 40, entree = 0.2, sortie = 0.6,
      passes = {{tex = T.fumee, add = true, couleur = c(255, 196, 90), alpha = 0.45, echelle = 1.15}, {tex = T.fumee, add = false}}},
    -- grains d'or qui tournent autour du corps
    {tex = T.lueur, taux = 30, vie = {1.0, 1.6}, taille = {1.8, 2.6}, alpha = 255, couleur = {c(255, 200, 80), c(255, 225, 130), c(255, 180, 60)}, orbite = {1.8, 2.8}, sens = 1, rayon = {11, 18}, vRayon = {-1, 1}, vF = {0.02, 0.1}, de = 0.02, a = 0.85, entree = 0.25, sortie = 0.65},
    {tex = T.etoile, taux = 14, vie = {0.25, 0.5}, taille = {3, 5}, alpha = 255, couleur = {c(255, 245, 210)}, orbite = {1.8, 2.6}, sens = 1, rayon = {11, 16}, de = 0.05, a = 0.85, entree = 0.3, sortie = 0.4},
    -- anneau de sable soulevé aux pieds
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, zone = "anneauSol", disque = {8, 15}, taux = 8, vie = {1.2, 1.8}, taille = {9, 12}, tailleFin = {16, 21}, alpha = 200, couleur = {c(170, 126, 58)}, velAlea = 3, vel = Vector(0, 0, 4), frein = 0.6, rot = 25, entree = 0.2, sortie = 0.6},
  }})

------------------------------------------------------------------------
-- Styles
------------------------------------------------------------------------
A.sakura = recharge({nom = "Tempête de sakura", famille = "style", c1 = c(255, 130, 195), c2 = c(255, 228, 242), fond = c(26, 6, 18),
  souffle = c(255, 110, 180), souffle2 = c(255, 150, 205), alpha = 32, etincelles = c(255, 210, 230),
  plus = {
    {tex = T.petale, orient = "libre", culbute = 150, add = false, trier = true, taux = 7, vie = {2.2, 3.0}, taille = {3.5, 5.5}, alpha = 255, couleur = {c(255, 255, 255), c(255, 232, 244)}, orbite = {0.9, 1.5}, sens = 1, rayon = {12, 19}, vRayon = {0.3, 1.2}, vF = {0.02, 0.06}, de = 0.05, a = 0.7, entree = 0.15, sortie = 0.75},
    {tex = T.petaleB, orient = "libre", culbute = 190, add = false, trier = true, taux = 5, vie = {2.2, 3.0}, taille = {3, 4.5}, alpha = 255, couleur = {c(255, 240, 248)}, orbite = {0.9, 1.5}, sens = 1, rayon = {12, 19}, vRayon = {0.3, 1.2}, vF = {0.02, 0.06}, de = 0.05, a = 0.7, entree = 0.15, sortie = 0.75},
  }})

A.tenebres = recharge({nom = "Ténèbres", famille = "style", c1 = c(150, 60, 255), c2 = c(236, 216, 255), fond = c(10, 4, 20),
  souffle = c(110, 35, 230), souffle2 = c(140, 60, 255), alpha = 40, etincelles = c(200, 150, 255),
  plus = {
    -- flaque d'ombre au sol
    {tex = T.lueur, orient = "sol", add = false, zone = "sol", disque = 1, taux = 4, vie = {0.9, 1.3}, taille = {40, 48}, alpha = 200, couleur = {c(0, 0, 0)}, entree = 0.3, sortie = 0.5},
    -- fumée noire qui monte du corps
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, zone = "corps", epaisseur = 1.8, taux = 20, vie = {0.9, 1.4}, taille = {6, 8}, tailleFin = {12, 16}, alpha = 225, couleur = {c(4, 1, 8), c(10, 3, 18)}, vel = Vector(0, 0, 20), velAlea = 3, frein = 0.6, rot = 20, entree = 0, sortie = 1},
  }})

A.celeste = recharge({nom = "Lumière céleste", famille = "style", c1 = c(255, 214, 130), c2 = c(255, 252, 236), fond = c(14, 12, 20),
  souffle = c(255, 200, 110), souffle2 = c(255, 230, 170), alpha = 34,
  plus = {
    -- pilier de lumière très pâle
    {tex = T.rayon, orient = "droit", ancre = true, zone = "sol", disque = 1, taux = 3, vie = {1.2, 1.6}, taille = {110, 130}, aspect = 0.2, alpha = 85, couleur = {c(255, 225, 160)}, entree = 0.35, sortie = 0.55},
    -- plumes qui descendent doucement
    {tex = T.plume, orient = "libre", culbute = 60, add = false, trier = true, zone = "corps", epaisseur = 4, taux = 6, vie = {2.4, 3.4}, taille = {8, 11}, aspect = 0.62, alpha = 240, couleur = {c(255, 252, 240)}, gravite = Vector(0, 0, -5), velAlea = 2, frein = 1, entree = 0.15, sortie = 0.7,
      passes = {{tex = T.plume, add = false}, {tex = T.plume, add = true, alpha = 0.35, couleur = c(255, 220, 140)}}},
  }})

A.galaxie = recharge({nom = "Galaxie", famille = "style", c1 = c(150, 90, 255), c2 = c(240, 226, 255), fond = c(6, 4, 18),
  souffle = c(120, 70, 240), souffle2 = c(200, 80, 220), alpha = 34, etincelles = false,
  plus = {
    -- poussière d'étoiles qui tourne
    {tex = T.lueur, taux = 60, vie = {1.2, 2.0}, taille = {1.4, 2.2}, alpha = 255, couleur = {c(255, 255, 255), c(210, 190, 255), c(190, 220, 255), c(255, 200, 240)}, orbite = {1.0, 1.8}, sens = 1, rayon = {10, 18}, vRayon = {-0.5, 0.5}, vF = {-0.02, 0.06}, de = 0.02, a = 0.95, entree = 0.25, sortie = 0.7},
    {tex = T.etoile, zone = "corps", epaisseur = 3.5, taux = 24, vie = {1.2, 2.2}, taille = {3, 6}, alpha = 255, couleur = {c(255, 255, 255), c(200, 220, 255)}, velAlea = 0.5, clignote = 1.3, clignoteMin = 0.15, entree = 0.2, sortie = 0.7},
  }})

A.sceau = recharge({nom = "Sceau du clan", famille = "style", c1 = c(70, 170, 255), c2 = c(226, 245, 255), fond = c(3, 10, 26),
  souffle = c(60, 140, 255), souffle2 = c(100, 180, 255), alpha = 34,
  plus = {
    -- sceau qui tourne au sol
    {tex = T.sceau, orient = "sol", zone = "sol", disque = 0.5, taux = 1.2, vie = {2.6, 3.0}, taille = {56, 58}, tailleFin = {60, 62}, alpha = 210, couleur = {c(90, 190, 255)}, tourne = {18, 26}, entree = 0.3, sortie = 0.7},
    -- kanji qui s'élèvent
    {tex = T.kanji, grille = 4, cases = true, px = 256, zone = "corps", epaisseur = 3, taux = 6, vie = {1.6, 2.2}, taille = {7, 9}, alpha = 240, couleur = {c(150, 215, 255)}, vel = Vector(0, 0, 12), velAlea = 2, frein = 0.6, entree = 0.2, sortie = 0.6},
  }})

------------------------------------------------------------------------
-- Nouvelles (16/11) : légendes et nature
------------------------------------------------------------------------
A.lucioles = recharge({nom = "Lucioles", famille = "nature", c1 = c(190, 255, 90), c2 = c(245, 255, 210), fond = c(4, 12, 6),
  souffle = c(120, 220, 90), alpha = 24, etincelles = false, sol = c(140, 230, 80),
  plus = {
    -- lucioles qui tournent et clignotent autour du corps
    {tex = T.lueur, taux = 30, vie = {2.4, 3.4}, taille = {2.6, 3.6}, alpha = 255, couleur = {c(210, 255, 110), c(255, 240, 120)}, orbite = {0.3, 0.7}, rayon = {10, 22}, vRayon = {-1.5, 1.5}, vF = {-0.03, 0.05}, de = 0.05, a = 1.05, clignote = 0.9, clignoteMin = 0.05, entree = 0.15, sortie = 0.8,
      passes = {{tex = T.lueur, echelle = 3.2, alpha = 0.28}, {tex = T.lueur}}},
  }})

A.koi = recharge({nom = "Esprit des koïs", famille = "nature", c1 = c(70, 160, 255), c2 = c(225, 242, 255), fond = c(2, 10, 24),
  souffle = c(50, 130, 255), souffle2 = c(80, 170, 255), alpha = 32, etincelles = false,
  plus = {
    -- deux ou trois koïs qui nagent autour du corps
    {tex = T.koi, grille = 4, boucle = 7, px = 256, orient = "ecran", add = false, trier = true, taux = 1.1, vie = {4.5, 5.5}, taille = {16, 20}, alpha = 255, couleur = {c(255, 255, 255), c(255, 228, 180)}, orbite = {0.9, 1.15}, rayon = {15, 18}, vF = {-0.02, 0.03}, de = 0.2, a = 0.8, entree = 0.15, sortie = 0.85,
      passes = {{tex = T.lueur, pleine = true, add = true, couleur = c(255, 120, 50), alpha = 0.22, echelle = 1.2}, {tex = T.koi}}},
    {tex = T.bulle, zone = "corps", epaisseur = 3, taux = 8, vie = {1.4, 2.2}, taille = {1.2, 2.6}, alpha = 200, couleur = {c(200, 235, 255)}, vel = Vector(0, 0, 16), velAlea = 3, frein = 0.3, entree = 0.1, sortie = 0.6},
  }})

A.lotus = recharge({nom = "Lotus de lumière", famille = "nature", c1 = c(255, 190, 120), c2 = c(255, 246, 226), fond = c(12, 6, 14),
  souffle = c(255, 180, 100), souffle2 = c(255, 160, 180), alpha = 32, sol = c(255, 170, 90),
  plus = {
    -- lotus qui éclosent autour des pieds
    {tex = T.lotus, orient = "droit", ancre = true, add = false, trier = true, zone = "anneauSol", disque = {10, 15}, taux = 3, vie = {2.6, 3.4}, taille = {0, 0}, tailleFin = {16, 20}, courbeTaille = 0.25, alpha = 255, couleur = {c(255, 205, 225), c(255, 185, 210)}, entree = 0.05, sortie = 0.75,
      passes = {{tex = T.lueur, add = true, couleur = c(255, 170, 90), alpha = 0.5, echelle = 1.5}, {tex = T.lotus}}},
    -- poussière d'or qui monte
    {tex = T.etoile, zone = "corps", epaisseur = 2.5, taux = 10, vie = {1.0, 1.6}, taille = {1.6, 3}, alpha = 240, couleur = {c(255, 225, 150)}, vel = Vector(0, 0, 16), velAlea = 2, frein = 0.4, clignote = 2, clignoteMin = 0.3, entree = 0.15, sortie = 0.6},
  }})

A.glycine = recharge({nom = "Pluie de glycine", famille = "nature", c1 = c(180, 130, 255), c2 = c(242, 232, 255), fond = c(10, 8, 20),
  souffle = c(160, 110, 255), souffle2 = c(200, 150, 255), alpha = 30, etincelles = false,
  plus = {
    -- pétales qui tombent d'au-dessus de la tête
    {tex = T.petale, orient = "libre", culbute = 190, add = false, trier = true, taux = 12, vie = {2.2, 3.0}, taille = {2.4, 3.6}, alpha = 255, couleur = {c(200, 160, 255), c(225, 200, 255), c(170, 130, 245)}, vel = Vector(0, 0, -6), velAlea = 3, gravite = Vector(0, 0, -6), frein = 1, rayon = {6, 18}, de = 0.95, a = 1.15, entree = 0.1, sortie = 0.75},
    {tex = T.petaleB, orient = "libre", culbute = 200, add = false, trier = true, taux = 7, vie = {2.2, 3.0}, taille = {2.2, 3.2}, alpha = 255, couleur = {c(240, 225, 255)}, vel = Vector(0, 0, -6), velAlea = 3, gravite = Vector(0, 0, -6), frein = 1, rayon = {6, 18}, de = 0.95, a = 1.15, entree = 0.1, sortie = 0.75},
  }})

A.abysses = recharge({nom = "Abysses", famille = "nature", c1 = c(40, 220, 255), c2 = c(210, 255, 255), fond = c(0, 6, 18),
  souffle = c(30, 170, 255), souffle2 = c(60, 230, 230), alpha = 32, etincelles = false,
  plus = {
    -- méduses qui montent lentement autour du corps
    {tex = T.meduse, grille = 4, boucle = 4, px = 256, orient = "droit", taux = 2.6, vie = {4.0, 5.0}, taille = {12, 15}, alpha = 255, couleur = {c(60, 200, 255), c(140, 110, 255), c(70, 255, 220)}, vel = Vector(0, 0, 7), velAlea = 1, frein = 0.1, orbite = {0.15, 0.3}, rayon = {14, 20}, de = 0, a = 0.5, entree = 0.15, sortie = 0.8,
      passes = {{tex = T.lueur, pleine = true, couleur = c(20, 110, 255), alpha = 0.3, echelle = 1.3}, {tex = T.meduse}}},
    -- plancton qui scintille
    {tex = T.lueur, taux = 40, vie = {1.4, 2.2}, taille = {0.5, 0.9}, alpha = 255, couleur = {c(120, 255, 255), c(180, 160, 255)}, orbite = {0.2, 0.5}, rayon = {8, 20}, vF = {0.0, 0.04}, de = 0, a = 1, clignote = 2, clignoteMin = 0.3, entree = 0.2, sortie = 0.7},
  }})

A.phenix = recharge({nom = "Plumes de phénix", famille = "legende", c1 = c(255, 140, 40), c2 = c(255, 232, 160), fond = c(22, 6, 2),
  souffle = c(255, 120, 30), souffle2 = c(255, 170, 60), alpha = 38, etincelles = c(255, 220, 140), sol = c(255, 100, 20),
  plus = {
    -- plumes de feu qui s'envolent en tournoyant
    {tex = T.plume, orient = "libre", culbute = 90, zone = "corps", epaisseur = 2.5, taux = 4, vie = {1.8, 2.6}, taille = {7, 10}, aspect = 0.62, alpha = 255, couleur = {c(255, 190, 70), c(255, 140, 40)}, couleurFin = {c(200, 30, 10)}, vel = Vector(0, 0, 22), velAlea = 6, frein = 0.6, entree = 0.1, sortie = 0.7,
      passes = {{tex = T.lueur, couleur = c(255, 90, 20), alpha = 0.45, echelle = 1.3}, {tex = T.plume}}},
  }})

A.kitsune = recharge({nom = "Feux de renard", famille = "legende", c1 = c(110, 120, 255), c2 = c(225, 232, 255), fond = c(4, 4, 20),
  souffle = c(90, 100, 255), souffle2 = c(130, 90, 255), alpha = 32, etincelles = false,
  -- trois feux follets qui tournent autour du corps
  orbes = {n = 3, de = 0.3, a = 0.85, rayon = 18, vitesse = 1.1, taille = 4.4, couleurBoule = c(120, 140, 255)},
  plus = {
    {tex = T.flamme, grille = 8, anim = true, orient = "droit", source = "orbes", taux = 60, vie = {0.45, 0.7}, taille = {9, 12}, tailleFin = {4, 6}, alpha = 230, couleur = {c(90, 120, 255), c(140, 100, 255)}, vel = Vector(0, 0, 10), velAlea = 2, dispersion = 0.8, entree = 0, sortie = 1,
      passes = {{tex = T.flamme}, {tex = T.coeur, couleur = c(200, 215, 255), alpha = 0.8}}},
  }})

A.arcanes = recharge({nom = "Cercles arcaniques", famille = "legende", c1 = c(130, 110, 255), c2 = c(228, 222, 255), fond = c(6, 4, 18),
  souffle = c(110, 90, 255), souffle2 = c(90, 140, 255), alpha = 32,
  plus = {
    -- cercle magique qui tourne au sol
    {tex = T.cercle, orient = "sol", zone = "sol", disque = 0.5, taux = 0.45, vie = {2.6, 3.0}, taille = {58, 60}, tailleFin = {62, 64}, alpha = 170, couleur = {c(150, 130, 255)}, tourne = {14, 20}, entree = 0.3, sortie = 0.7},
    -- glyphes qui montent
    {tex = T.kanji, grille = 4, cases = true, px = 256, zone = "corps", epaisseur = 3.2, taux = 3, vie = {1.6, 2.2}, taille = {5.5, 7.5}, alpha = 220, couleur = {c(190, 170, 255), c(150, 200, 255)}, vel = Vector(0, 0, 12), velAlea = 2, frein = 0.6, entree = 0.2, sortie = 0.6},
  }})

A.chaines = recharge({nom = "Chaînes de chakra", famille = "legende", c1 = c(255, 200, 90), c2 = c(255, 246, 214), fond = c(12, 8, 2),
  souffle = c(255, 180, 60), souffle2 = c(255, 210, 110), alpha = 30,
  -- deux chaînes dorées qui s'enroulent lentement autour du corps
  helice = {n = 2, tours = 1.3, vitesse = 0.7, rayon = 17, fixe = true, tex = T.chaine, texLargeur = 3.4, repete = 4.4, defile = 1.2, texCouleur = c(255, 215, 130), halo = 40, largeur = 1, couleurs = {c(255, 180, 60)}},
})

A.ombres = recharge({nom = "Ombre de Nara", famille = "legende", c1 = c(150, 100, 255), c2 = c(225, 210, 255), fond = c(70, 62, 80),
  souffle = c(110, 70, 230), alpha = 28, etincelles = false, solA = 20,
  plus = {
    -- l'ombre qui s'étend au sol sous le personnage
    {tex = T.lueur, orient = "sol", add = false, zone = "sol", disque = 1, taux = 4, vie = {1.2, 1.6}, taille = {54, 62}, alpha = 235, couleur = {c(6, 4, 10)}, entree = 0.3, sortie = 0.6},
    -- fumée d'ombre qui monte le long des jambes (cœur noir, liseré violet)
    {tex = T.fumee, grille = 8, anim = true, add = false, trier = true, entrelace = true, zone = "corps", epaisseur = 1.4, taux = 22, vie = {0.9, 1.3}, taille = {6, 8}, tailleFin = {11, 14}, alpha = 235, couleur = {c(10, 6, 18)}, vel = Vector(0, 0, 14), velAlea = 2, frein = 0.6, rot = 20, entree = 0, sortie = 1,
      passes = {{tex = T.fumee, add = true, couleur = c(140, 90, 255), alpha = 0.45, echelle = 1.18}, {tex = T.fumee, add = false}}},
  }})

------------------------------------------------------------------------
-- Noël (07/12/2026) : exclusive au calendrier de l'Avent (case 7), jamais vendue.
------------------------------------------------------------------------
-- v3 (07/12/2026, Slayn a refusé les sprites : « On devrait beaucoup plus pousser, la chose avec des vraies
-- boules de Noël ou des vrais sucres d'orge ») : de VRAIS modèles de l'article 10 tournent autour du corps
-- (moteur : « VRAIS MODÈLES 3D », cl_moteur.lua) : boules rouges brillantes, boules dorées pailletées, sucres
-- d'orge, clochettes, houx, et une étoile dorée au-dessus de la tête. Autour : la colonne rouge et or, les
-- flocons qui tombent et les étoiles dorées qui scintillent. 14 modèles par porteur.
local MN = "models/slayn/arkaia/arkaia_noel_"
local OR_PAILLETE = "slayn/arkaia/arkaia_noel_decoupes/gold_star"
A.noel = recharge({nom = "Aura de Noël", famille = "legende", c1 = c(225, 40, 50), c2 = c(255, 226, 150), fond = c(26, 4, 6),
  souffle = c(220, 36, 48), souffle2 = c(255, 176, 70), alpha = 46, voile = 46, halo = 52, solA = 70, densite = 0.55, etincelles = c(255, 222, 140), sol = c(230, 40, 50),
  modeles = {
    -- boules rouges brillantes (reflets phong)
    {mdl = MN .. "ornements/arkaia_noel_ornements.mdl", skin = 0, n = 3, taille = 9.5, rayon = 22, hauteur = {0.42, 0.78}, vitesse = 1.3, ondule = 1.5, tourne = 50, lueur = c(255, 50, 50, 150)},
    -- boules dorées pailletées
    {mdl = MN .. "boule_5/arkaia_noel_boule_5.mdl", skin = 1, sous = {[0] = OR_PAILLETE, [1] = OR_PAILLETE}, n = 3, taille = 9, rayon = 24, hauteur = {0.3, 0.66}, vitesse = -1.0, phase = 0.5, ondule = 2, tourne = -40, lueur = c(255, 190, 70, 150)},
    -- sucres d'orge debout, crosse en haut, tournés vers la caméra, qui se balancent
    {mdl = MN .. "sucre_orge/arkaia_noel_sucre_orge.mdl", n = 2, taille = 16, rayon = 26, hauteur = 0.56, vitesse = 0.8, phase = 1.2, face = true, roulis = 90, lacet = 90, balance = 14, lueur = c(255, 80, 80, 90)},
    -- clochettes dorées à hauteur d'épaules, assez loin pour ne pas passer devant le visage
    {mdl = MN .. "clochettes/arkaia_noel_clochettes.mdl", n = 2, taille = 12, rayon = 23, hauteur = 0.74, vitesse = -0.7, phase = 0.8, face = true, balance = 18, lueur = c(255, 210, 100, 130)},
    -- houx autour des jambes
    {mdl = MN .. "houx/arkaia_noel_houx.mdl", n = 3, taille = 10, rayon = 20, hauteur = 0.18, vitesse = 0.9, phase = 0.3, tourne = 60, lueur = c(255, 60, 60, 70)},
    -- la grande étoile dorée au-dessus de la tête, face à la caméra
    {mdl = MN .. "etoile_doree/arkaia_noel_etoile_doree.mdl", zone = "tete", decale = 14, taille = 17, face = true, ondule = 1.2, balance = 6, lueur = c(255, 200, 80, 200), lueurTaille = 16},
  },
  plus = {
    -- flocons qui tombent autour du corps
    {tex = T.flocon, orient = "libre", culbute = 50, zone = "corps", epaisseur = 3.5, taux = 8, vie = {1.8, 2.6}, taille = {3.5, 5}, alpha = 240, couleur = {c(236, 246, 255), c(255, 255, 255)}, gravite = Vector(0, 0, -6), velAlea = 2, entree = 0.15, sortie = 0.7},
    -- étoiles dorées qui scintillent en orbite
    {tex = T.etoile, taux = 18, vie = {0.5, 0.8}, taille = {3.5, 6}, alpha = 255, couleur = {c(255, 214, 110), c(255, 236, 170)}, orbite = {1.6, 2.4}, sens = 1, rayon = {12, 17}, vF = {0.02, 0.08}, de = 0.05, a = 0.9, clignote = 1.6, clignoteMin = 0.3, entree = 0.2, sortie = 0.6},
  }})

end
if ARK_CATALYSEURS and ARK_CATALYSEURS.T then ARK_CATALYSEURS_AURAS(ARK_CATALYSEURS) end

