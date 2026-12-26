-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/artillerie/10_config.lua
-- shared/artillerie/10_config.lua : réglages du tir d'artillerie, natures de cible, déclaration du jeu, messages
-- réseau, et fabrication des annonces de l'observateur (partagée : le serveur s'en sert pour le bilan, le client
-- pour le carnet ; les deux voient donc exactement la même phrase).
-- Refonte du 22/11 (« c'est trop compliqué ») : la batterie est UNE entité (lbdh_entr_arti_us / lbdh_entr_arti_all)
-- qui apporte sa pièce et choisit ses cibles toute seule ; l'exercice tient en une phrase : touche la cible en le
-- moins de coups possible. Plus de table + pièces + cibles à poser, plus de choix de pièce ni d'observateur, plus de
-- tir d'efficacité à demander.
-- LBDH_ENTR.Arti = AR survit au rechargement à chaud ; la config est réécrite à chaque chargement.
local E = LBDH_ENTR
local A = E.A

E.Arti = E.Arti or {}
local AR = E.Arti

AR.Config = {
    RayonPoste = 160,          -- u : distance joueur-table pour ouvrir et lancer (lancer : x1,5 de marge)
    RayonBatterie = 2600,      -- u (~50 m) : repli, pièces cherchées autour d'une batterie qui n'a pas la sienne
    PorteeMaxFrac = 0.9,       -- cible à 90 % de la portée au plus (Gredwitch refuse au-delà de 100 %, sans marge)
    PorteeMinFrac = 1.25,      -- cible au-delà de 1,25 x la portée minimale (élévation 89°)
    ToleranceZ = 96,           -- u : la cible peut être au plus 96 u (1,8 m) plus haut que la pièce (piège Z)
    Niveaux = {
        -- bande : distance de la cible, en parts de la portée de la pièce ; duree : temps imparti (s) ;
        -- par : coups sans pénalité ; mult : multiplicateur de récompense ; chiffres : écarts chiffrés ou non.
        [1] = { bande = { 0.30, 0.55 }, duree = 480, par = 4, mult = 0.8, chiffres = true },
        [2] = { bande = { 0.45, 0.75 }, duree = 600, par = 5, mult = 1.0, chiffres = true },
        [3] = { bande = { 0.65, 0.90 }, duree = 720, par = 6, mult = 1.25, chiffres = false },
    },
    MaxCoups = 12,             -- au-delà, l'observateur met fin à l'exercice
    RayonBut = 10,             -- m : obus tombé à moins de 10 m de la cible = au but
    RayonVise = 6,             -- m : pièce pointée à moins de 6 m de la cible = au but aussi (la dispersion de la
                               -- pièce, ±9 m, ne doit pas voler un réglage juste)
    Tolerance = { [1] = 5, [2] = 5, [3] = 6 },   -- m : écart en deçà duquel l'axe n'est pas annoncé
    PerduDistance = 150,       -- m : au-delà, l'observateur ne voit pas le coup
    HauteurObservation = 200,  -- u : œil de l'observateur au-dessus de la cible (test de vue sur le point de chute)
    Salve = 0.6,               -- s : obus d'une même pièce créés à moins de 0,6 s = une salve (pièces à plusieurs tubes)
    FiletObus = 30,            -- s : un obus pas encore tombé après ce délai est perdu
    MasquerCible = true,       -- la cible n'est pas transmise à l'élève pendant son exercice (tir indirect)
    -- Note (règle d'exercice) : au but = 100, moins 10 par coup au-delà de `par`, jamais sous 60. Cible manquée
    -- (temps écoulé, trop de coups) : de 0 à 49 selon le meilleur coup (49 à 10 m, 0 à 60 m), sans récompense.
    Note = { plein = 100, parCoup = 10, plancher = 60, echecMax = 49, echecLoin = 60 },
    SeuilReussite = 60,
    EcartViseMax = 16,         -- m : écart max (sur X ou sur Y) entre un point de chute et le point calibré qui l'a
                               -- tiré (dispersion Gredwitch ±9 m au plus) + marge
    -- Pièce d'instruction que la batterie apporte, par camp : la première classe connue du serveur et de la console.
    Pieces = {
        us = { "gred_emp_panpito_m1_81", "gred_emp_panpito_m2_60" },
        german = { "gred_emp_panpito_grw34_81" },
    },
    DecalagePiece = { avant = 30, droite = 170 },   -- u : la pièce est posée à droite de la table, vue du staff
    -- Points de chute possibles, relevés quand on pose la batterie : un éventail devant la pièce.
    Zone = {
        DemiAngle = 18,        -- ° de part et d'autre de l'axe de la pièce (traverse d'un mortier : ±23°)
        PasAngle = 4,          -- °
        Pas = 12,              -- distances essayées par rayon, de la plus courte à la plus longue
        Haut = 1200,           -- u : le sol est cherché de la hauteur de la pièce + Haut...
        Bas = 1500,            -- ... à la hauteur de la pièce - Bas
        PenteSol = 0.6,        -- normale z minimale du sol sous une cible
        Apercu = 10,           -- s : « Montrer les cibles » du staff
        EcartDerniere = 1575,  -- u (30 m) : la nouvelle cible d'un joueur n'est pas au même endroit que la dernière
    },
}

-- Natures de cible : modèles déjà sur le serveur (LBDH PROPS PACK, liste props_pack_models.txt), repli HL2.
-- en / de : la nature telle que l'observateur la nomme dans son message (pas traduite).
AR.Natures = {
    { id = "depot", modele = "models/codww2/auto/ger_wlf_cargo_stack_tarp_01.mdl",
      en = "tarpaulin dump", de = "abgedecktes Lager" },
    { id = "charrette", modele = "models/codww2/auto/for_german_if_8_infantry_cart_01.mdl",
      en = "ammunition cart", de = "Munitionskarren" },
    { id = "remorque", modele = "models/codww2/auto/hub_us_m100_trailer_06.mdl",
      en = "trailer", de = "Anhänger" },
    { id = "meule", modele = "models/belgium/prop_foy_haystack_01a.mdl",
      en = "haystack, suspected position", de = "Heuhaufen, vermutete Stellung" },
}
AR.NatureDe = {}
for i, n in ipairs(AR.Natures) do n.ordre = i AR.NatureDe[n.id] = n end
AR.ModeleRepli = "models/props_junk/wood_crate002a.mdl"
AR.ModelePoste = "models/ger/furniture/par_war_map_table_01/par_war_map_table_01.mdl"
AR.ModelePosteRepli = "models/props_c17/furnituretable002a.mdl"
AR.ModelePosteLacet = 0        -- à régler si la table tourne le dos (0 = sa face est l'axe +X du modèle)
AR.CLASSE_CIBLE = "lbdh_entr_arti_cible"
AR.CAMPS = { "us", "german" }  -- réseau u8 : 1, 2

function AR.CleNature(id)
    return "lbdh_entr.artillerie.nature." .. (AR.NatureDe[id] and id or "depot")
end

-- === La batterie ================================================================

function AR.EstBatterie(ent)
    return IsValid(ent) and ent.LBDH_ENTR_EstBatterie == true
end

-- "us" | "german" : le camp de la batterie vient de sa classe (lbdh_entr_arti_us / lbdh_entr_arti_all).
function AR.Camp(poste)
    return (IsValid(poste) and poste.LBDH_ENTR_Camp) or "us"
end

-- Axe de tir (horizontal) : là où regardait le staff en posant la batterie (le dos de la table).
function AR.Cap(poste)
    return Angle(0, poste:GetAngles().y + 180 - AR.ModelePosteLacet, 0):Forward()
end

-- === Jeu ======================================================================

E.DeclarerJeu({
    id = "artillerie",
    nom = "lbdh_entr.artillerie.nom",
    icone = "crosshair",
    specialites = { "us_artillery", "all_artillerie" },
    recompenses = { XPSpecialite = 60, XPGeneral = 300, Points = 1, SeuilPoints = 80, SeuilRecompense = 50,
                    ParHeure = 6, PointsParHeure = 3 },
    dureeMax = 1200,
})

-- === Réseau (mêmes schémas des deux côtés) =======================================

-- S -> C : ouvre la fenêtre de la batterie. etat : 0 pièce libre, 1 tu es dessus, 2 occupée (pièce servie ou
-- exercice en cours : occupant), 3 pas de pièce. niveaux : cibles possibles par niveau, distances en mètres.
-- propre : la pièce est celle de la batterie (sinon, la pièce la plus proche sert de repli).
A.Net.Message("artillerie.poste", {
    dir = "toClient",
    schema = {
        poste = "ent",
        camp = "u8",
        staff = "bool",
        piece = "str(64)", famille = "str(16)", portee = "u16",
        etat = "u8", occupant = "str(96)?", propre = "bool",
        niveaux = { "list", { ok = "bool", a = "u16", b = "u16" }, 3 },
        points = "u16",
    },
})

-- C -> S : commencer l'exercice (niveau 1..3). Le serveur revérifie tout et choisit la pièce et la cible.
A.Net.Message("artillerie.lancer", {
    dir = "toServer", rate = 1, maxBytes = 24, alive = true,
    schema = { poste = "ent", niveau = "u8" },
})

-- S -> C : l'exercice commence. x0..y1 : bornes de la case (calculées par le serveur), pour la tracer dans la
-- console ; jamais le point exact.
A.Net.Message("artillerie.mission", {
    dir = "toClient",
    schema = {
        niveau = "u8", camp = "str(8)", nature = "str(16)", case = "str(8)",
        x0 = "f32", y0 = "f32", x1 = "f32", y1 = "f32",
        piece = "str(64)", duree = "u16", par = "u8", max = "u8",
    },
})

-- S -> C : un coup (une salve) observé. pm / lm : écarts en mètres, seulement quand le niveau les donne.
-- sp : -1 court, 1 long, 0 rien ; sl : -1 gauche, 1 droite, 0 rien.
A.Net.Message("artillerie.coup", {
    dir = "toClient",
    schema = { n = "u8", perdu = "bool", but = "bool", sp = "i8", sl = "i8", pm = "u16?", lm = "u16?" },
})

-- S -> C : état courant (coups tirés, élève sur la pièce ou non).
A.Net.Message("artillerie.etat", { dir = "toClient", schema = { regl = "u8", surPiece = "bool" } })

-- S -> C : fin de l'exercice : le client oublie la mission.
A.Net.Message("artillerie.clore", { dir = "toClient", schema = {} })

-- C -> S (staff, perm lbdh_entr.placer) : 1 = remonter la batterie (pièce et cibles), 2 = montrer des cibles,
-- 3 = retirer la batterie.
A.Net.Message("artillerie.reglage", {
    dir = "toServer", perm = "placer", rate = 1, maxBytes = 16, alive = true,
    schema = { poste = "ent", action = "u8" },
})

-- === Annonces de l'observateur ===================================================
-- d = { perdu, but, sp, sl, pm, lm } (pm / lm en mètres, nil sans chiffres). camp = "us" | "german".
-- Le carnet affiche d'abord l'EXPLICATION dans la langue du joueur (« 40 m trop long, 20 m à gauche »), puis, en
-- petit, l'annonce d'époque de l'observateur du camp de la batterie :
-- US (FM 6-135, 1944) : sensings en yards, côté d'abord puis portée (« 50 left, 200 short ») ; « Lost, repeat
-- range » sourcé. « Target » pour un coup au but : règle d'exercice. Allemand : mètres, portée d'abord
-- (« 100 weit, 50 links ») ; kurz / weit attestés, « Treffer » et « Nicht beobachtet » : règle d'exercice.

AR.YardsParMetre = 1.0936133

local function dizaine(x)
    return math.max(10, math.floor(x / 10 + 0.5) * 10)
end
AR.Dizaine = dizaine

-- Valeur annoncée (yards pour les US, mètres sinon), ou nil.
function AR.Annonce(camp, m)
    if not m then return nil end
    if camp == "german" then return dizaine(m) end
    return dizaine(m * AR.YardsParMetre)
end

function AR.Citation(camp, d)
    if camp == "german" then
        if d.perdu then return "Nicht beobachtet" end
        if d.but or (d.sp == 0 and d.sl == 0) then return "Treffer" end
        local p = {}
        if d.sp ~= 0 then
            local n = AR.Annonce(camp, d.pm)
            p[#p + 1] = (n and (n .. " ") or "") .. (d.sp > 0 and "weit" or "kurz")
        end
        if d.sl ~= 0 then
            local n = AR.Annonce(camp, d.lm)
            p[#p + 1] = (n and (n .. " ") or "") .. (d.sl > 0 and "rechts" or "links")
        end
        return table.concat(p, ", ")
    end
    if d.perdu then return "Lost, repeat range" end
    if d.but or (d.sp == 0 and d.sl == 0) then return "Target" end
    local p = {}
    if d.sl ~= 0 then
        local n = AR.Annonce(camp, d.lm)
        p[#p + 1] = (n and (n .. " ") or "") .. (d.sl > 0 and "right" or "left")
    end
    if d.sp ~= 0 then
        local n = AR.Annonce(camp, d.pm)
        p[#p + 1] = (n and (n .. " ") or "") .. (d.sp > 0 and "over" or "short")
    end
    return table.concat(p, ", ")
end

-- Explication de l'annonce dans la langue du joueur (cible = ply côté serveur, nil côté client), toujours en
-- mètres, portée d'abord puis côté : « 40 m trop long, 20 m à gauche ». Sans chiffres : « trop long, à gauche ».
function AR.Explication(camp, d, cible)
    local function L(k, v) return Limule.L("lbdh_entr.artillerie.tr." .. k, v, cible) end
    if d.perdu then return L("perdu") end
    if d.but or (d.sp == 0 and d.sl == 0) then return L("but") end
    local function metres(m) return L("m", { n = dizaine(m) }) end
    local p = {}
    if d.sp ~= 0 then
        local k = d.sp > 0 and "long" or "court"
        p[#p + 1] = d.pm and L(k, { n = metres(d.pm) }) or L(k .. "_s")
    end
    if d.sl ~= 0 then
        local k = d.sl > 0 and "droite" or "gauche"
        p[#p + 1] = d.lm and L(k, { n = metres(d.lm) }) or L(k .. "_s")
    end
    return table.concat(p, ", ")
end

-- Message d'ouverture de l'observateur (« Will adjust » sourcé FM 6-135 ; « eingabeln » attesté).
function AR.MessageObservateur(camp, natureId, case)
    local n = AR.NatureDe[natureId] or AR.Natures[1]
    if camp == "german" then
        return string.format("Ziel: %s, Feld %s. Eingabeln.", n.de, case)
    end
    return string.format("Target: %s, square %s. Will adjust.", n.en, case)
end

-- Famille affichée d'une pièce (libellé de la console « OBUSIER », « MORTIER »...) -> clé.
function AR.CleFamille(label)
    label = tostring(label or "")
    if label == "MORTIER" then return "lbdh_entr.artillerie.famille.mortier" end
    if label == "OBUSIER" then return "lbdh_entr.artillerie.famille.obusier" end
    return "lbdh_entr.artillerie.famille.canon"
end

