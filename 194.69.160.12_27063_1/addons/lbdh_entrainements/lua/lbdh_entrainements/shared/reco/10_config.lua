-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/reco/10_config.lua
-- shared/reco/10_config.lua : réglages du stand de tir et du repérage, déclaration du jeu, outils partagés
-- (cases de carte par index, pose d'une silhouette levée ou couchée, unités, pas de tir). Le serveur décide de tout ;
-- le client ne lit ces tables que pour afficher le déroulé.
-- Le stand est UNE entité (lbdh_entr_stand_us / lbdh_entr_stand_all) : posée, elle crée seule ses silhouettes dans
-- l'axe où regardait le staff (server/reco/15_couloir.lua) et tire les cibles cachées au hasard à chaque repérage.
-- Distances, temps et barèmes : RÈGLES D'EXERCICE (non sourcées). Sourcé (sources_reco.md) : homme debout ≈ 1,75 m,
-- distance = taille × 1000 / lecture en millièmes, jumelles d'époque sans télémètre, US en yards, Allemands en mètres.
local E = LBDH_ENTR
E.Reco = E.Reco or {}
local R = E.Reco

R.UPM = 52.49                 -- unités par mètre (lbdh_capture/sh_config.lua UnitesParMetre)
R.M_PAR_YD = 0.9144

R.Config = {
    RayonPoste = 157,         -- 3 m : pas de tir (cercle au sol, à droite du panneau)
    RayonObservation = 262,   -- 5 m : poste d'observation (repérage)
    RayonAbandon = 1312,      -- 25 m : au-delà, l'exercice s'arrête
    DecalagePas = 105,        -- u (2 m) : le centre du pas de tir est à droite du panneau, vu du tireur
    HauteurOeil = 64,         -- u : œil d'un tireur debout, pour juger ce qui se voit du pas de tir
    RendreMunitions = true,   -- les cartouches tirées au stand sont rendues à la fin (réserve seulement)
    Tick = 0.2,               -- s : un seul minuteur pour tout le jeu
    Grace = 1.4,              -- s : une balle encore en vol après la fin d'une exposition compte encore
    Prep = 5,                 -- s : avant la première cible
    PenaliteFaute = 4,        -- points de note retirés par faute de discipline
    MultEpreuve = 1.5,        -- épreuve complète : récompense majorée
    SeuilReussite = 60,       -- note pour « réussi »
    EcartObserve = 120,       -- u (≈ 2,3 m) : au-delà, le moniteur ne voit pas l'impact
    RecuMax = 1575,           -- u (30 m) : impact trop loin derrière / devant le panneau pour juger l'écart
    MontrerCachees = 10,      -- s : bouton du staff
    AvertirSansJumelles = 6,  -- s au poste sans jumelles admises à la lunette avant de le dire (une fois)
    DistanceSaisie = { 10, 1500 }, -- bornes de la distance du rapport (dans l'unité du joueur)
}

-- Couloir de tir, créé par le stand quand on le pose (ou qu'on le déplace, ou sur « Recalculer »). Le serveur
-- suit le sol depuis le pas de tir sur plusieurs rails en éventail et garde les points que le tireur voit.
R.Couloir = {
    DistMin = 1300,           -- u (25 m) : première silhouette
    DistMax = 23620,          -- u (450 m) : dernière silhouette possible
    Pas = 100,                -- u : pas de marche le long d'un rail
    Rails = { 0, -2.5, 2.5, -5, 5, -7.5, 7.5 },   -- ° autour de l'axe
    Marche = 72,              -- u : hauteur franchie d'un pas (talus, marche)
    Chute = 220,              -- u : dénivelé descendu d'un pas (fossé, talus)
    Aveugle = 6,              -- pas tentés au travers d'un obstacle (haie, mur bas) avant d'arrêter le rail
    PenteSol = 0.6,           -- normale z minimale du sol sous une cible
    Cibles = 8,               -- silhouettes au plus
    Ecart = 790,              -- u (15 m) : écart visé entre deux silhouettes
    EcartMin = 160,           -- u (3 m) : deux silhouettes ne se touchent pas
    HauteurCible = 60,        -- u : haut d'une silhouette, pour le contrôle de vue
}

-- Secteur du repérage : mêmes rails, plus larges ; les points vus du pas de tir sont gardés avec le stand et les
-- cibles cachées y sont tirées au hasard à chaque exercice.
R.Secteur = {
    DemiAngle = 35,           -- ° de part et d'autre de l'axe
    Rails = 15,
    Pas = 150,                -- u
    DistMin = 2100,           -- u (40 m)
    DistMax = 15750,          -- u (300 m)
    PetitMax = 7875,          -- u (150 m) : au-delà, un casque ou des jumelles ne se voient plus
    EcartAngle = 4,           -- ° au moins entre deux cibles cachées, vues du pas de tir
    HautHomme = 58,           -- u : haut d'une silhouette
    HautPetit = 9,            -- u : casque ou jumelles posés au sol
    Apercu = 10,              -- s : « Aperçu des cachées » du staff
}

-- Stand : par niveau. cibles = nombre d'expositions. Les silhouettes servies dépendent du niveau (R.Tranche) :
-- les plus proches à l'initiation, les plus lointaines à l'expert.
R.Stand = {
    { cibles = 5, expo = 12, coups = 3, pause = 3 },
    { cibles = 6, expo = 8, coups = 2, pause = 3 },
    { cibles = 6, expo = 6, coups = 1, pause = 2.5 },
}

-- Repérage : par niveau. cone = demi-angle minimal du cône de visée (°), fixation = s au centre des jumelles.
-- aide : 1 = azimut + ligne de visée sur la carte, 2 = azimut seul, 3 = rien que sa propre case.
R.Reperage = {
    { cibles = 3, duree = 240, fixation = 1.0, cone = 0.8, aide = 1 },
    { cibles = 4, duree = 240, fixation = 1.0, cone = 0.6, aide = 2 },
    { cibles = 5, duree = 300, fixation = 1.5, cone = 0.5, aide = 3 },
}

-- Barème du rapport (règle d'exercice) : par cible, 25 points au plus.
R.Bareme = {
    case = { 10, 6, 2 },        -- exacte, voisine (1 case), à 2 cases
    distance = { { 0.10, 10 }, { 0.20, 5 } }, -- écart relatif ≤ 10 % : 10, ≤ 20 % : 5
    nature = 5,
    parCible = 25,
}

-- Résultats d'un coup (réseau u8) et points. Silhouette : zones par la hauteur ; cible ronde : anneaux.
R.RES = { MANQUE = 0, TETE = 1, BUSTE = 2, BAS = 3, CENTRE = 4, MILIEU = 5, BORD = 6, NONOBS = 7 }
R.Points = { [1] = 10, [2] = 8, [3] = 5, [4] = 10, [5] = 8, [6] = 5 }
R.ZoneCle = { [1] = "tete", [2] = "buste", [3] = "bas", [4] = "centre", [5] = "milieu", [6] = "bord" }
R.PointsMax = 10

-- Modèles des silhouettes de stand (tous déjà publiés : LBDH PROPS PACK, Content PR LBDH).
-- forme 1 = silhouette (zones en hauteur), 2 = cible ronde (anneaux). visee = hauteur du point visé (fraction).
R.ModelesCible = {
    { mdl = "models/codww2/auto/hub_range_target_human_01.mdl", nom = "lbdh_entr.reco.modele.silhouette", forme = 1, visee = 0.62 },
    { mdl = "models/props/target/target.mdl", nom = "lbdh_entr.reco.modele.disque", forme = 2, visee = 0.5 },
    { mdl = "models/props/target/target6.mdl", nom = "lbdh_entr.reco.modele.disque6", forme = 2, visee = 0.5 },
}
-- Silhouette : fraction de hauteur au-dessus de laquelle c'est la tête, puis le buste.
R.ZonesSilhouette = { tete = 0.84, buste = 0.50 }
-- Cible ronde : rayon relatif du centre puis du milieu.
R.ZonesDisque = { centre = 0.25, milieu = 0.60 }

-- Natures du rapport (réseau u8).
R.Natures = {
    { id = "casque", nom = "lbdh_entr.reco.nature.casque", desc = "lbdh_entr.reco.nature.casque_desc", icone = "hard-hat" },
    { id = "homme", nom = "lbdh_entr.reco.nature.homme", desc = "lbdh_entr.reco.nature.homme_desc", icone = "person-simple" },
    { id = "jumelles", nom = "lbdh_entr.reco.nature.jumelles", desc = "lbdh_entr.reco.nature.jumelles_desc", icone = "binoculars" },
}

-- Modèles des cibles cachées (LBDH PROPS PACK, Military Stuff 1). nature = index dans R.Natures.
-- camp = le stand qui s'en sert : on cherche le matériel de l'ADVERSAIRE (casque allemand au stand américain).
-- petit = posé au sol, visible de près seulement (R.Secteur.PetitMax).
R.ModelesCachee = {
    { mdl = "models/items/w_eq_ger_helmet.mdl", nom = "lbdh_entr.reco.modele.casque_de", nature = 1, camp = "us", petit = true },
    { mdl = "models/items/506th_pir_helm.mdl", nom = "lbdh_entr.reco.modele.casque_us", nature = 1, camp = "german", petit = true },
    { mdl = "models/codww2/auto/hub_range_target_human_01.mdl", nom = "lbdh_entr.reco.modele.homme", nature = 2 },
    { mdl = "models/weapons/w_binoculars_ger.mdl", nom = "lbdh_entr.reco.modele.jumelles_de", nature = 3, camp = "us", petit = true },
    { mdl = "models/weapons/w_binoculars_usa.mdl", nom = "lbdh_entr.reco.modele.jumelles_us", nature = 3, camp = "german", petit = true },
}

-- Modèle du stand (panneau « stand » du LBDH PROPS PACK). Lacet : à régler si la face du panneau ne regarde pas
-- le tireur (0 = la face est l'axe +X du modèle).
R.ModelePoste = "models/codww2/auto/sign_range_01.mdl"
R.ModelePosteLacet = 0
-- Lacet des silhouettes (0 = leur face est l'axe +X du modèle).
R.ModeleCibleLacet = 0

R.CLASSE_STAND = "lbdh_entr_stand"
R.CLASSE_CIBLE = "lbdh_entr_reco_cible"
R.CLASSE_CACHEE = "lbdh_entr_reco_cachee"
R.CAMPS = { "us", "german" }                   -- réseau u8 : 1, 2

-- Jumelles admises au repérage : celles de lbdh_reco (télémètre masqué pendant l'exercice, wep.LBDH_Reco) et les
-- jumelles militaires sans télémètre ni désignation. Refusées : weapon_rpw_binoculars / _nvg (télémètre « Range »
-- affiché ; s'en servir à la lunette pendant le repérage annule la distance des rapports pas encore remis) et
-- weapon_rpw_binoculars_scout (écrit « Target: <classe> » sur l'entité visée, cl_init.lua l. 47-61 de Military Stuff).
R.JumellesSansTelemetre = {
    weapon_rpw_binoculars_vintage = true,
    weapon_rpw_binoculars_explorer = true,
}
R.JumellesTelemetre = {
    weapon_rpw_binoculars = true,
    weapon_rpw_binoculars_nvg = true,
}
R.JumellesDesignent = {
    weapon_rpw_binoculars_scout = true,
}

R.MODES = { "stand", "reperage", "epreuve" }   -- réseau u8 : 1, 2, 3
R.PHASE = { AUCUNE = 0, STAND = 1, REPERAGE = 2 }

E.DeclarerJeu({
    id = "reco",
    nom = "lbdh_entr.reco.nom",
    icone = "crosshair",
    specialites = { "us_recon", "all_recon" },
    recompenses = { XPSpecialite = 60, XPGeneral = 250, Points = 1, SeuilPoints = 80, SeuilRecompense = 50,
        ParHeure = 6, PointsParHeure = 3 },
    dureeMax = 900,
})

-- === Unités ===================================================================

-- === Le stand ================================================================

function R.EstStand(ent)
    return IsValid(ent) and ent.LBDH_ENTR_EstStand == true
end

-- "us" | "german" : le camp du stand vient de sa classe (lbdh_entr_stand_us / lbdh_entr_stand_all).
function R.Camp(stand)
    return (IsValid(stand) and stand.LBDH_ENTR_Camp) or "us"
end

-- true = ce stand compte en yards et en pouces (stand américain), false = mètres et centimètres.
function R.EnYards(stand)
    return R.Camp(stand) == "us"
end

-- Axe du couloir (horizontal) : le dos du panneau. Le panneau fait face au tireur.
function R.Cap(stand)
    return Angle(0, stand:GetAngles().y + 180 - R.ModelePosteLacet, 0):Forward()
end

-- Centre du pas de tir (au sol) et axe du couloir. Le serveur pose le centre au sol (NW2 « Pas ») ; avant cela, ou
-- chez un client qui ne l'a pas encore reçu, il est estimé d'après le panneau.
function R.PasDeTir(stand)
    local cap = R.Cap(stand)
    local pas = stand:GetNW2Vector("Pas", vector_origin)
    if pas:LengthSqr() < 1 then
        local base = stand:GetPos()
        pas = base + Vector(cap.y, -cap.x, 0) * R.Config.DecalagePas
        pas.z = base.z + stand:OBBMins().z
    end
    return pas, cap
end

-- Silhouettes servies à un niveau, parmi n triées par distance : indices i1..i2. Les plus proches au niveau 1,
-- celles du milieu au niveau 2, les plus lointaines au niveau 3 ; avec peu de silhouettes, toutes servent.
function R.Tranche(n, niveau)
    if n <= 0 then return 1, 0 end
    local k = math.min(n, math.ceil(n * 0.6))
    if niveau <= 1 then return 1, k end
    if niveau >= 3 then return n - k + 1, n end
    local marge = math.floor(n * 0.2)
    return 1 + marge, n - marge
end

-- Mètres -> unité affichée (entier).
function R.Afficher(m, yards)
    if yards then return math.floor(m / R.M_PAR_YD + 0.5) end
    return math.floor(m + 0.5)
end

-- Unité affichée -> mètres.
function R.EnMetres(v, yards)
    if yards then return v * R.M_PAR_YD end
    return v
end

-- Nombre à une décimale avec le séparateur de la langue de `cible` (client : la sienne).
function R.Dec(x, cible)
    local s = string.format("%.1f", tonumber(x) or 0)
    local sep = Limule.L("lbdh_entr.reco.virgule", nil, cible)
    if sep ~= "." then s = string.gsub(s, "%.", sep) end
    return s
end

-- === Cases de la carte, par index ============================================
-- Même grille que LBDH_ENTR.Case (base) : colonne 0 = « A », rangée 0 = « 1 ».

function R.LettreColonne(i)
    local out = ""
    i = i + 1
    while i > 0 do
        local rem = (i - 1) % 26
        out = string.char(65 + rem) .. out
        i = math.floor((i - 1) / 26)
    end
    return out
end

-- "h12 " -> "H12" ou nil si le format est faux.
function R.NormaliserCase(s)
    if not isstring(s) then return nil end
    s = string.upper(string.gsub(s, "%s+", ""))
    if #s < 2 or #s > 5 then return nil end
    local l, d = string.match(s, "^(%u+)(%d+)$")
    if not l or #l > 2 or #d > 3 then return nil end
    return l .. tonumber(d)
end

-- "H12" -> colonne (0..), rangée (0..) ; nil si le format est faux.
function R.IndexCase(s)
    s = R.NormaliserCase(s)
    if not s then return nil end
    local l, d = string.match(s, "^(%u+)(%d+)$")
    local c = 0
    for k = 1, #l do c = c * 26 + (string.byte(l, k) - 64) end
    return c - 1, tonumber(d) - 1
end

function R.LabelCase(c, r) return R.LettreColonne(c) .. (r + 1) end

-- Écart en cases (Tchebychev) entre deux libellés, ou nil.
function R.EcartCases(a, b)
    local ca, ra = R.IndexCase(a)
    local cb, rb = R.IndexCase(b)
    if not ca or not cb then return nil end
    return math.max(math.abs(ca - cb), math.abs(ra - rb))
end

-- Azimut (°, 0 = nord = +X, sens horaire ; est = -Y, comme la carte M) de a vers b.
function R.Azimut(a, b)
    local nord, est = b.x - a.x, -(b.y - a.y)
    local deg = math.deg(math.atan2(est, nord))
    if deg < 0 then deg = deg + 360 end
    return deg
end

-- === Pose d'une silhouette ===================================================
-- Une silhouette « couchée » pivote de 90° autour du bas de sa boîte, sur l'axe le plus mince (le panneau tombe à
-- plat, quel que soit le sens du modèle). frac = 1 levée, 0 couchée. Renvoie pos, ang du modèle.
function R.Pose(posBase, angBase, mins, maxs, frac)
    if frac >= 1 then return posBase, angBase end
    local mince = (maxs.x - mins.x) <= (maxs.y - mins.y)
    local a = 90 * (1 - frac)
    local rot = mince and Angle(a, 0, 0) or Angle(0, 0, -a)
    local pivotL = Vector((mins.x + maxs.x) / 2, (mins.y + maxs.y) / 2, mins.z)
    local pivotW = LocalToWorld(pivotL, Angle(0, 0, 0), posBase, angBase)
    local _, ang = LocalToWorld(Vector(0, 0, 0), rot, Vector(0, 0, 0), angBase)
    local pos = LocalToWorld(-pivotL, Angle(0, 0, 0), pivotW, ang)
    return pos, ang
end

-- Axes du panneau : normale (axe local le plus mince), axe latéral, en local. Renvoie nLocal, latLocal.
function R.AxesPanneau(mins, maxs)
    if (maxs.x - mins.x) <= (maxs.y - mins.y) then
        return Vector(1, 0, 0), Vector(0, 1, 0)
    end
    return Vector(0, 1, 0), Vector(1, 0, 0)
end

function R.ModeleCible(i) return R.ModelesCible[i] or R.ModelesCible[1] end
function R.ModeleCachee(i) return R.ModelesCachee[i] or R.ModelesCachee[1] end

