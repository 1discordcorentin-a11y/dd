-- oink.industries
-- lua source: addons/lp_bar/lua/lp_bar/sh_recettes.lua
--[[-------------------------------------------------------------------------
    lp_bar 1.3.0 : recettes de la PRÉPARATION animée (partagé)
    Chaque recette est une petite scène jouée sur le comptoir, à l'identique chez tous les joueurs : le serveur envoie
    seulement la boisson, l'heure de départ et la place du verre servi (NW2) ; chaque client rejoue la scène.
    Le serveur lit seulement la durée (LPBar.DureePrep) : la préparation dure exactement la scène.

    Repère : celui du comptoir (la caisse) : +X vers le client, +Y à gauche du barman, Z vers le haut, 0 = dessus du
    comptoir. Points d'ancrage dans Config.Station (tireuse, machine à café, plan de travail, seau, places de service).

    Scène :
      duree
      objets    = { { id, mdl, cles = { { t, pos, ang }, ... }, de, a, parent, ech } }   (pos/ang dans le repère du parent)
      liquides  = { { verre, profil, couches = { { mat, niveaux = { { t, n }, ... }, bascule = { t, mat } } }, mousse, surface } }
      jets      = { { de, a, src = id | nil, srcpos, bout, verre, couleur, largeur } }
      sons      = { { t, son, volume, hauteur } }
      gestes    = { { t, act } }          (geste du barman, vu par tous)
      effets    = { { de, a, type = "vapeur" | "pschitt", obj, pos } }
      levier    = { { t, angle } }        (levier de la tireuse)
---------------------------------------------------------------------------]]
local B = LPBar
local V, A = Vector, Angle

local M = "models/libertyparis/bar/"
B.MPrep = {   -- modèles de la préparation (pack Workshop « Liberty Paris - Bar » ≥ 1.3.0)
    pinte = M .. "pinte_vide.mdl", vin = M .. "vin_vide.mdl", pastis = M .. "pastis_vide.mdl", whisky = M .. "whisky_vide.mdl",
    cocktail = M .. "cocktail_vide.mdl", diabolo = M .. "diabolo_vide.mdl", tasse = M .. "tasse_vide.mdl", canette = M .. "canette.mdl",
    b_vin = M .. "bouteille_vin.mdl", b_pastis = M .. "bouteille_pastis.mdl", b_whisky = M .. "bouteille_whisky.mdl",
    b_sirop = M .. "bouteille_sirop.mdl", b_limonade = M .. "bouteille_limonade.mdl", b_orange = M .. "bouteille_orange.mdl",
    carafe = M .. "carafe.mdl", shaker = M .. "shaker.mdl", couvercle = M .. "shaker_couvercle.mdl", glacon = M .. "glacon.mdl", cerise = M .. "cerise.mdl", paille = M .. "paille.mdl",
    -- station (toujours visible à côté de la caisse)
    tireuse = M .. "tireuse.mdl", levier = M .. "tireuse_levier.mdl", machine = M .. "machine_cafe.mdl", seau = M .. "seau_glacons.mdl",
    -- remplissage
    surface = M .. "surface.mdl",
}
for k, nom in pairs({ "pinte", "vin", "pastis", "whisky", "cocktail", "diabolo", "tasse" }) do B.MPrep["vol_" .. nom] = M .. "vol_" .. nom .. ".mdl" end

local H = function(n) return (B.Hauteurs and B.Hauteurs[n]) or 10 end
local function K(t, p, a) return { t, p, a or A(0, 0, 0) } end

-- objet qui monte de sous le comptoir (côté barman) jusqu'à p
local function sous(p) return p + V(-9, 0, -16) end

-- bouteille inclinée de « incl » degrés (vers +X) dont le goulot (hauteur h) est en « bouche »
local function verse(bouche, h, incl, lacet)
    local a = A(incl, lacet or 0, 0)
    return bouche - a:Up() * h, a
end

-- point dans le repère d'une ancre { Pos, Ang }
local function dans(ancre, v)
    local p = Vector(v.x, v.y, v.z)
    p:Rotate(ancre.Ang)
    return ancre.Pos + p
end

-- glaçon qui saute du seau au verre (arc), puis reste dans le verre (parent)
local function glacon(sc, id, t0, depart, arrivee, dansVerre, verre, rot)
    local milieu = (depart + arrivee) / 2 + V(0, 0, 9)
    sc.objets[#sc.objets + 1] = { id = id .. "_vol", mdl = "glacon", de = t0, a = t0 + 0.55,
        cles = { K(t0, depart, A(0, rot, 0)), K(t0 + 0.3, milieu, A(60, rot + 90, 30)), K(t0 + 0.55, arrivee, A(10, rot + 160, 0)) }, lisse = false }
    sc.objets[#sc.objets + 1] = { id = id, mdl = "glacon", de = t0 + 0.55, parent = verre,
        cles = { K(t0 + 0.55, dansVerre + V(0, 0, 0.8), A(10, rot + 160, 0)), K(t0 + 0.9, dansVerre, A(4, rot + 170, 0)) } }
    sc.sons[#sc.sons + 1] = { t0 + 0.5, "lp_bar/glacon.wav", 0.7, 92 + (rot % 17) }
end

-- glisser le verre fini jusqu'à sa place de service
local function servir(cles, t, depuis, service, ang)
    cles[#cles + 1] = K(t, depuis, ang)
    cles[#cles + 1] = K(t + 0.5, LerpVector(0.5, depuis, service) + V(0, 0, 1.5), ang)
    cles[#cles + 1] = K(t + 1.0, service, ang)
end

local function ajouter(dst, src) for _, x in ipairs(src) do dst[#dst + 1] = x end end

local function nouvelle(duree) return { duree = duree, objets = {}, liquides = {}, jets = {}, sons = {}, gestes = {}, effets = {}, levier = {} } end

local GESTE_POSER, GESTE_DONNER = ACT_GMOD_GESTURE_ITEM_PLACE or 0, ACT_GMOD_GESTURE_ITEM_GIVE or 0

B.Recettes = {}

---------------------------------------------------------------- bière pression : tireuse, verre incliné qui se redresse, mousse
B.Recettes.biere = function(S)
    local sc = nouvelle(8.6)
    local tir = S.Tireuse
    local bec = dans(tir, B.Tireuse and B.Tireuse.Bec or V(3.8, 0, 14))
    local sousBec = V(bec.x, bec.y, 1.35)                -- sur la grille de l'égouttoir
    local penche = A(0, 0, 38)                           -- verre penché sur le côté, le bec contre la paroi
    local cles = { K(0, sous(sousBec), penche), K(0.7, sousBec + V(0, 3.9, 2.4), penche),
                   K(1.6, sousBec + V(0, 3.9, 2.4), penche), K(4.4, sousBec, A(0, 0, 0)), K(6.2, sousBec, A(0, 0, 0)) }
    servir(cles, 6.2, sousBec, S.Service, A(0, 0, 0))
    sc.objets[1] = { id = "verre", mdl = "pinte", cles = cles }
    sc.liquides[1] = { verre = "verre", profil = "pinte", couches = { { mat = "biere", niveaux = { { 1.3, 0 }, { 4.6, 0.86 }, { 6.0, 0.83 } } } },
        mousse = { mat = "mousse", niveaux = { { 1.3, 0 }, { 2.4, 0.05 }, { 4.6, 0.17 }, { 6.0, 0.14 } } } }
    sc.levier = { { 0.9, 0 }, { 1.25, -38 }, { 4.6, -38 }, { 4.95, 0 } }
    sc.jets[1] = { de = 1.3, a = 4.7, srcpos = bec, verre = "verre", couleur = Color(236, 168, 52, 230), largeur = 0.55 }
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.5, 120 }, { 0.95, "lp_bar/levier.wav", 0.7, 100 }, { 1.15, "lp_bar/tireuse.wav", 0.75, 100 },
                { 4.9, "lp_bar/levier.wav", 0.6, 95 }, { 7.2, "lp_bar/poser.wav", 0.7, 100 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 0.9, GESTE_DONNER }, { 6.3, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- verre de vin : bouteille débouchée, versée, le verre tourne
B.Recettes.vin = function(S)
    local sc = nouvelle(8.2)
    local P = S.Plan
    local cles = { K(0, sous(P), A(0, 0, 0)), K(0.7, P), K(4.6, P), K(5.0, P, A(0, 120, 0)), K(5.4, P, A(0, 0, 0)) }
    servir(cles, 5.9, P, S.Service, A(0, 0, 0))
    sc.objets[1] = { id = "verre", mdl = "vin", cles = cles }
    local bouche = P + V(-1.6, 0, 11.2)
    local bp, ba = verse(bouche, H("bouteille_vin"), 108)
    local cote = P + V(-6, 6, 0)
    sc.objets[2] = { id = "bouteille", mdl = "b_vin", de = 0.4, a = 5.6,
        cles = { K(0.4, sous(cote)), K(1.1, cote), K(1.6, cote), K(2.2, bp, ba), K(4.1, bp, ba), K(4.5, bp + V(0, 0, 2), A(70, 0, 0)), K(4.9, cote), K(5.6, sous(cote)) } }
    sc.liquides[1] = { verre = "verre", profil = "vin", couches = { { mat = "vin", niveaux = { { 2.3, 0 }, { 4.1, 0.37 } } } } }
    sc.jets[1] = { de = 2.25, a = 4.15, src = "bouteille", bout = V(0, 0, H("bouteille_vin")), verre = "verre", couleur = Color(118, 12, 30, 240), largeur = 0.45 }
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.5, 115 }, { 1.4, "lp_bar/bouchon.wav", 0.8, 100 }, { 2.2, "lp_bar/verser.wav", 0.7, 92 }, { 6.9, "lp_bar/poser.wav", 0.7, 105 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 1.2, GESTE_DONNER }, { 6.0, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- pastis : dose pure, eau de la carafe (il se trouble), deux glaçons
B.Recettes.pastis = function(S)
    local sc = nouvelle(10.4)
    local P = S.Plan
    local cles = { K(0, sous(P)), K(0.7, P), K(8.0, P) }
    servir(cles, 8.0, P, S.Service, A(0, 0, 0))
    sc.objets[1] = { id = "verre", mdl = "pastis", cles = cles }
    local cote = P + V(-6, 6, 0)
    local bp, ba = verse(P + V(-1.0, 0, 9.0), H("bouteille_pastis"), 112)
    sc.objets[2] = { id = "pastis", mdl = "b_pastis", de = 0.4, a = 3.8,
        cles = { K(0.4, sous(cote)), K(1.0, cote), K(1.5, bp, ba), K(2.6, bp, ba), K(3.0, cote), K(3.8, sous(cote)) } }
    local cote2 = P + V(-6, -6, 0)
    local cp, ca = verse(P + V(-1.4, 0, 9.4), H("carafe"), 100)
    sc.objets[3] = { id = "carafe", mdl = "carafe", de = 3.2, a = 7.4,
        cles = { K(3.2, sous(cote2)), K(3.8, cote2), K(4.2, cp, ca), K(6.4, cp, ca), K(6.8, cote2), K(7.4, sous(cote2)) } }
    sc.liquides[1] = { verre = "verre", profil = "pastis", couches = { { mat = "pastis_pur", bascule = { 4.9, "pastis" },
        niveaux = { { 1.55, 0 }, { 2.6, 0.17 }, { 4.25, 0.17 }, { 6.4, 0.72 } } } } }
    sc.jets[1] = { de = 1.5, a = 2.65, src = "pastis", bout = V(0, 0, H("bouteille_pastis")), verre = "verre", couleur = Color(214, 162, 40, 230), largeur = 0.3 }
    sc.jets[2] = { de = 4.2, a = 6.45, src = "carafe", bout = V(0, 0, H("carafe")), verre = "verre", couleur = Color(214, 232, 240, 150), largeur = 0.5 }
    glacon(sc, "g1", 6.7, S.Seau + V(0, 0, 7), P + V(0, 0, 9), V(0.3, 0.2, 5.4), "verre", 20)
    glacon(sc, "g2", 7.2, S.Seau + V(0, 0, 7), P + V(0, 0, 9), V(-0.4, -0.3, 4.6), "verre", 70)
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.5, 120 }, { 1.5, "lp_bar/verser_court.wav", 0.7, 105 }, { 4.2, "lp_bar/verser.wav", 0.6, 112 },
                { 9.0, "lp_bar/poser.wav", 0.7, 100 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 1.0, GESTE_DONNER }, { 3.8, GESTE_DONNER }, { 6.7, GESTE_POSER }, { 8.1, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- whisky : deux glaçons, puis le malt
B.Recettes.whisky = function(S)
    local sc = nouvelle(8.4)
    local P = S.Plan
    local cles = { K(0, sous(P)), K(0.6, P), K(6.0, P) }
    servir(cles, 6.0, P, S.Service, A(0, 0, 0))
    sc.objets[1] = { id = "verre", mdl = "whisky", cles = cles }
    glacon(sc, "g1", 0.9, S.Seau + V(0, 0, 7), P + V(0, 0, 6), V(0.4, 0.3, 1.5), "verre", 15)
    glacon(sc, "g2", 1.5, S.Seau + V(0, 0, 7), P + V(0, 0, 6), V(-0.5, -0.4, 1.3), "verre", 60)
    local cote = P + V(-6, 6, 0)
    local bp, ba = verse(P + V(-1.6, 0, 6.6), H("bouteille_whisky"), 114)
    sc.objets[#sc.objets + 1] = { id = "bouteille", mdl = "b_whisky", de = 1.9, a = 5.8,
        cles = { K(1.9, sous(cote)), K(2.5, cote), K(3.1, bp, ba), K(4.4, bp, ba), K(4.9, cote), K(5.8, sous(cote)) } }
    sc.liquides[1] = { verre = "verre", profil = "whisky", couches = { { mat = "whisky", niveaux = { { 3.15, 0 }, { 4.4, 0.46 } } } } }
    sc.jets[1] = { de = 3.1, a = 4.45, src = "bouteille", bout = V(0, 0, H("bouteille_whisky")), verre = "verre", couleur = Color(196, 108, 28, 240), largeur = 0.35 }
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.5, 125 }, { 2.7, "lp_bar/bouchon.wav", 0.6, 120 }, { 3.1, "lp_bar/verser_court.wav", 0.7, 90 },
                { 7.0, "lp_bar/poser.wav", 0.7, 110 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 0.9, GESTE_POSER }, { 2.5, GESTE_DONNER }, { 6.1, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- cocktail : glaçons et deux alcools dans le shaker, shaker secoué, versé, cerise
B.Recettes.cocktail = function(S)
    local sc = nouvelle(15.0)
    local P = S.Plan
    local Sh = P + V(-2, -7, 0)                            -- shaker à côté du plan
    local secoue = {}
    local t0 = 6.6
    for i = 0, 15 do                                       -- 2,6 s de secousses (6 allers-retours / s)
        local t = t0 + i * 0.16
        secoue[#secoue + 1] = K(t, Sh + V(-2, 0, 9 + ((i % 2 == 0) and 2.2 or -0.6)), A((i % 2 == 0) and 25 or -15, 0, 0))
    end
    local HAUT_SHAKER = H("shaker") + H("shaker_couvercle")   -- corps + couvercle
    local sp, sa = verse(P + V(-1.8, 0, 9.8), HAUT_SHAKER - 0.6, 118)
    local clesSh = { K(0, sous(Sh)), K(0.6, Sh), K(6.2, Sh), K(6.6, Sh + V(-2, 0, 9)) }
    for _, k in ipairs(secoue) do clesSh[#clesSh + 1] = k end
    clesSh[#clesSh + 1] = K(9.4, Sh + V(-2, 0, 9))
    clesSh[#clesSh + 1] = K(10.2, sp, sa)
    clesSh[#clesSh + 1] = K(12.0, sp, sa)
    clesSh[#clesSh + 1] = K(12.5, Sh)
    clesSh[#clesSh + 1] = K(13.3, sous(Sh))
    sc.objets[1] = { id = "shaker", mdl = "shaker", a = 13.3, cles = clesSh }
    -- couvercle posé avant de secouer
    sc.objets[#sc.objets + 1] = { id = "couvercle_vol", mdl = "couvercle", de = 5.7, a = 6.2,
        cles = { K(5.7, Sh + V(-4, 4, 15)), K(6.2, Sh + V(0, 0, H("shaker")), A(0, 0, 0)) } }
    sc.objets[#sc.objets + 1] = { id = "couvercle", mdl = "couvercle", de = 6.2, a = 13.3, parent = "shaker", cles = { K(6.2, V(0, 0, H("shaker"))) } }
    glacon(sc, "g1", 0.8, S.Seau + V(0, 0, 7), Sh + V(0, 0, 8.5), V(0, 0, 0.6), "shaker", 10)
    glacon(sc, "g2", 1.2, S.Seau + V(0, 0, 7), Sh + V(0, 0, 8.5), V(0.4, 0.3, 1.4), "shaker", 50)
    glacon(sc, "g3", 1.6, S.Seau + V(0, 0, 7), Sh + V(0, 0, 8.5), V(-0.4, -0.3, 2.2), "shaker", 80)
    for _, o in ipairs(sc.objets) do if o.parent == "shaker" and o.mdl == "glacon" then o.a = 6.2 end end   -- le couvercle se ferme : glaçons cachés
    -- liqueur d'orange puis whisky dans le shaker
    local c1 = Sh + V(-6, 6, 0)
    local b1p, b1a = verse(Sh + V(-1.8, 0, 9.4), H("bouteille_orange"), 115)
    sc.objets[#sc.objets + 1] = { id = "orange", mdl = "b_orange", de = 2.0, a = 4.4,
        cles = { K(2.0, sous(c1)), K(2.5, c1), K(2.9, b1p, b1a), K(3.7, b1p, b1a), K(4.0, c1), K(4.4, sous(c1)) } }
    local b2p, b2a = verse(Sh + V(-1.8, 0, 9.4), H("bouteille_whisky"), 115)
    sc.objets[#sc.objets + 1] = { id = "malt", mdl = "b_whisky", de = 3.9, a = 6.3,
        cles = { K(3.9, sous(c1)), K(4.4, c1), K(4.8, b2p, b2a), K(5.6, b2p, b2a), K(5.9, c1), K(6.3, sous(c1)) } }
    sc.jets[1] = { de = 2.9, a = 3.75, src = "orange", bout = V(0, 0, H("bouteille_orange")), cible = Sh + V(0, 0, 4.5), couleur = Color(244, 140, 30, 230), largeur = 0.3 }
    sc.jets[2] = { de = 4.8, a = 5.65, src = "malt", bout = V(0, 0, H("bouteille_whisky")), cible = Sh + V(0, 0, 4.5), couleur = Color(196, 108, 28, 230), largeur = 0.3 }
    -- verre à cocktail, versement depuis le shaker, cerise
    local cles = { K(0, sous(P)), K(9.0, sous(P)), K(9.6, P), K(13.4, P) }
    servir(cles, 13.4, P, S.Service, A(0, 0, 0))
    sc.objets[#sc.objets + 1] = { id = "verre", mdl = "cocktail", de = 9.0, cles = cles }
    sc.liquides[1] = { verre = "verre", profil = "cocktail", couches = { { mat = "cocktail", niveaux = { { 10.3, 0 }, { 12.0, 0.86 } } } } }
    sc.jets[3] = { de = 10.25, a = 12.05, src = "shaker", bout = V(0, 0, HAUT_SHAKER - 0.6), verre = "verre", couleur = Color(240, 104, 50, 240), largeur = 0.4 }
    sc.objets[#sc.objets + 1] = { id = "cerise_vol", mdl = "cerise", de = 12.4, a = 12.9,
        cles = { K(12.4, P + V(-3, 3, 16)), K(12.9, P + V(0.5, 0.2, 8.3), A(20, 40, 0)) } }
    sc.objets[#sc.objets + 1] = { id = "cerise", mdl = "cerise", de = 12.9, parent = "verre", cles = { K(12.9, V(0.5, 0.2, 7.2), A(20, 40, 0)) } }
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.5, 90 }, { 2.9, "lp_bar/verser_court.wav", 0.6, 110 }, { 4.8, "lp_bar/verser_court.wav", 0.6, 95 },
                { 6.15, "lp_bar/poser.wav", 0.5, 70 }, { 6.6, "lp_bar/shaker.wav", 0.85, 100 }, { 10.2, "lp_bar/verser.wav", 0.65, 100 }, { 12.8, "lp_bar/glacon.wav", 0.4, 70 },
                { 14.4, "lp_bar/poser.wav", 0.7, 105 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 2.4, GESTE_DONNER }, { 4.3, GESTE_DONNER }, { 6.6, GESTE_DONNER }, { 7.9, GESTE_DONNER },
                  { 9.0, GESTE_POSER }, { 10.1, GESTE_DONNER }, { 13.5, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- diabolo menthe : sirop, limonade, paille
B.Recettes.diabolo = function(S)
    local sc = nouvelle(9.6)
    local P = S.Plan
    local cles = { K(0, sous(P)), K(0.6, P), K(7.2, P) }
    servir(cles, 7.2, P, S.Service, A(0, 0, 0))
    sc.objets[1] = { id = "verre", mdl = "diabolo", cles = cles }
    local cote = P + V(-6, 6, 0)
    local bp, ba = verse(P + V(-1.4, 0, 9.4), H("bouteille_sirop"), 115)
    sc.objets[2] = { id = "sirop", mdl = "b_sirop", de = 0.4, a = 3.0,
        cles = { K(0.4, sous(cote)), K(0.9, cote), K(1.3, bp, ba), K(2.1, bp, ba), K(2.5, cote), K(3.0, sous(cote)) } }
    local cote2 = P + V(-6, -6, 0)
    local lp, la = verse(P + V(-1.4, 0, 9.6), H("bouteille_limonade"), 110)
    sc.objets[3] = { id = "limonade", mdl = "b_limonade", de = 2.4, a = 6.2,
        cles = { K(2.4, sous(cote2)), K(2.9, cote2), K(3.3, lp, la), K(5.4, lp, la), K(5.8, cote2), K(6.2, sous(cote2)) } }
    sc.liquides[1] = { verre = "verre", profil = "diabolo", couches = { { mat = "menthe", niveaux = { { 1.35, 0 }, { 2.1, 0.14 }, { 3.35, 0.14 }, { 5.4, 0.84 } } } } }
    sc.jets[1] = { de = 1.3, a = 2.15, src = "sirop", bout = V(0, 0, H("bouteille_sirop")), verre = "verre", couleur = Color(40, 170, 70, 240), largeur = 0.3 }
    sc.jets[2] = { de = 3.3, a = 5.45, src = "limonade", bout = V(0, 0, H("bouteille_limonade")), verre = "verre", couleur = Color(232, 236, 214, 170), largeur = 0.45 }
    sc.objets[4] = { id = "paille_vol", mdl = "paille", de = 6.0, a = 6.6, cles = { K(6.0, P + V(-3, 2, 14), A(30, 0, 0)), K(6.6, P + V(0.4, 0.2, 2.0), A(14, 30, 0)) } }
    sc.objets[5] = { id = "paille", mdl = "paille", de = 6.6, parent = "verre", cles = { K(6.6, V(0.4, 0.2, 1.0), A(14, 30, 0)) } }
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.5, 118 }, { 1.3, "lp_bar/verser_court.wav", 0.6, 120 }, { 3.3, "lp_bar/verser.wav", 0.6, 115 },
                { 8.3, "lp_bar/poser.wav", 0.7, 110 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 0.9, GESTE_DONNER }, { 2.9, GESTE_DONNER }, { 6.0, GESTE_POSER }, { 7.3, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- café : tasse sous le groupe, la machine coule, vapeur, crème
B.Recettes.cafe = function(S)
    local sc = nouvelle(8.8)
    local cf = S.Cafe
    local bec = dans(cf, S.CafeBec)
    local plateau = dans(cf, S.CafePlateau)
    local cles = { K(0, sous(plateau)), K(0.7, plateau), K(6.4, plateau) }
    servir(cles, 6.4, plateau, S.Service, A(0, 0, 0))
    sc.objets[1] = { id = "verre", mdl = "tasse", cles = cles }
    sc.liquides[1] = { verre = "verre", profil = "tasse", couches = { { mat = "cafe", niveaux = { { 1.7, 0 }, { 5.6, 0.78 } } } }, surface = "creme" }
    sc.jets[1] = { de = 1.6, a = 5.6, srcpos = bec, verre = "verre", couleur = Color(70, 36, 16, 250), largeur = 0.16 }
    sc.effets[1] = { de = 1.2, a = 6.2, type = "vapeur", pos = bec + V(0, 0, 0.5) }
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.45, 130 }, { 0.9, "lp_bar/cafe.wav", 0.75, 100 }, { 7.4, "lp_bar/poser.wav", 0.6, 125 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 0.8, GESTE_DONNER }, { 6.5, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- coca : canette posée, ouverte (pschitt), servie
B.Recettes.coca = function(S)
    local sc = nouvelle(4.6)
    local P = S.Plan
    local cles = { K(0, sous(P)), K(0.7, P), K(2.2, P), K(2.35, P + V(0, 0, 0.4), A(0, 25, 0)), K(2.5, P, A(0, 0, 0)), K(2.9, P) }
    servir(cles, 2.9, P, S.Service, A(0, 0, 0))
    sc.objets[1] = { id = "verre", mdl = "canette", cles = cles }
    sc.effets[1] = { de = 1.45, a = 1.75, type = "pschitt", obj = "verre", pos = V(0.6, 0, 6.0) }
    ajouter(sc.sons, { { 0.1, "lp_bar/poser.wav", 0.45, 95 }, { 1.4, "lp_bar/pschitt.wav", 0.8, 100 }, { 3.9, "lp_bar/poser.wav", 0.6, 90 } })
    sc.gestes = { { 0.1, GESTE_POSER }, { 1.3, GESTE_DONNER }, { 3.0, GESTE_POSER } }
    return sc
end

---------------------------------------------------------------- accès
-- ancres réelles (Config.Station) + place de service
function B.Ancres(service)
    local st = B.Config.Station
    return { Plan = st.Plan, Tireuse = st.Tireuse, Cafe = st.Cafe, CafeBec = st.CafeBec, CafePlateau = st.CafePlateau,
             Seau = st.Seau, Service = service or st.Service[1] }
end

function B.Scene(b, service)
    local f = b and B.Recettes[b.id]
    if not f then return nil end
    return f(B.Ancres(service))
end

-- durée de la préparation (serveur) = durée de la scène ; b.prep si la boisson n'a pas de scène
local durees = {}
function B.DureePrep(b)
    if not b then return 5 end
    if durees[b.id] == nil then
        local sc = B.Scene(b)
        durees[b.id] = sc and sc.duree or false
    end
    return durees[b.id] or b.prep or 5
end

