-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/render/sh_item_render.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Cadrage des modeles d'objets dans les cases d'inventaire.
--
-- Les cases affichent un modele 3D dans un DModelPanel. Chaque type de case
-- avait son propre cadrage ecrit en dur, qui changeait encore selon le type
-- d'objet — d'ou des modeles decentres, trop gros ou trop petits, et pas de la
-- meme facon d'une case a l'autre.
--
-- Trois choses ici :
--   * UN SEUL cadrage de reference pour toutes les cases (celui de
--     l'inventaire principal), donc un objet a le meme rendu partout ;
--   * un reglage PAR OBJET pose par-dessus, en ECART et non en valeur absolue ;
--   * un cadrage AUTOMATIQUE pour l'objet qui n'a aucun reglage et que la
--     reference rate (modele geant, minuscule ou hors du champ), ou que le
--     reglage de SA CATEGORIE rend illisible.
--
-- Le reglage est enregistre cote serveur et diffuse a tout le monde : ce que le
-- proprietaire regle une fois, tout le monde le voit, dans toutes les cases.
-- ───────────────────────────────────────────────────────────────

ARK_ITEMRENDER = ARK_ITEMRENDER or {}

-- [itemID] = { px, py, pz, dp, dy, dr, zoom, scale }
ARK_ITEMRENDER.Offsets = ARK_ITEMRENDER.Offsets or {}

-- [categorie] = meme structure. Une correction posee ici vaut pour TOUS les
-- objets de la categorie, et une correction par objet reste prioritaire.
--
-- Stocke a la categorie et non recopie sur chaque objet : « vetement » compte a
-- lui seul plus de trois cents entrees, qu'il faudrait ecrire, relire et
-- rediffuser a l'identique. Une seule ligne dit la meme chose, et corriger la
-- categorie plus tard ne laisse pas derriere elle des centaines de copies
-- figees sur l'ancienne valeur.
ARK_ITEMRENDER.Categories = ARK_ITEMRENDER.Categories or {}

-- Categorie d'un objet : son type d'equipement. Les objets qui n'en ont pas
-- (materiaux, consommables) n'appartiennent a aucune categorie reglable — les
-- regrouper reviendrait a traiter d'un bloc des objets sans rien de commun.
local _catMemo = {}

function ARK_ITEMRENDER.CategoryOf(itemID)
    if not itemID or itemID == "" then return nil end

    local c = _catMemo[itemID]
    if c ~= nil then return c ~= false and c or nil end

    local cfg = ArkItemConfig and ArkItemConfig[itemID]

    -- Fiche pas encore connue : on ne memorise RIEN. Les documents medicaux
    -- n'existent pas dans le catalogue de depart, ils arrivent par le reseau a
    -- la demande. Graver « aucune categorie » avant l'arrivee de leur fiche les
    -- priverait de cadrage pour toute la session, sans moyen de s'en relever :
    -- ce memo n'est jamais invalide.
    if not cfg then return nil end

    local eq = cfg.equipable

    -- Une ordonnance ou une facture n'est pas equipable, mais toutes partagent
    -- exactement le meme gabarit : la meme feuille de papier. Sans categorie il
    -- faudrait cadrer chaque numero un par un — et comme chaque consultation en
    -- cree un nouveau, le suivant repartirait au cadrage par defaut. Reglee a
    -- la categorie, la correction vaut aussi pour les documents pas encore emis.
    if (not eq or eq == "") and cfg.document then eq = "document" end
    -- Une canne a peche (ark_peche) se porte dans la case de l'arme : meme
    -- cadrage que les armes (diagonale), sans en prendre le type d'equipement.
    if (not eq or eq == "") and cfg.isCanne then eq = "arme" end

    _catMemo[itemID] = (eq and eq ~= "") and eq or false
    return (eq and eq ~= "") and eq or nil
end

-- Incremente a chaque changement. Les cases ouvertes s'en servent pour ne
-- recalculer leur champ de vision que lorsqu'il a reellement bouge.
ARK_ITEMRENDER.Version = ARK_ITEMRENDER.Version or 0

-- Revision PAR OBJET et PAR CATEGORIE.
--
-- La Version ci-dessus est un interrupteur general : la changer fait recuire
-- TOUTES les vignettes du nouvel inventaire. L'editeur la touchait a chaque
-- mouvement de souris, et toute la grille repassait en « … » pendant qu'on
-- reglait un seul objet, recuite une case par image dans l'ordre de la grille.
-- Avec ces compteurs, seul l'objet regle (ou les objets de la categorie
-- reglee) se refait. Ils ne font que monter : leur somme change donc des que
-- l'un des deux bouge, sans jamais retomber sur une valeur deja vue.
ARK_ITEMRENDER.RevObjet = ARK_ITEMRENDER.RevObjet or {}
ARK_ITEMRENDER.RevCat   = ARK_ITEMRENDER.RevCat or {}

function ARK_ITEMRENDER.ToucherObjet(itemID)
    if not itemID or itemID == "" then return end
    local r = ARK_ITEMRENDER.RevObjet
    r[itemID] = (r[itemID] or 0) + 1
end

function ARK_ITEMRENDER.ToucherCategorie(cat)
    if not cat or cat == "" then return end
    local r = ARK_ITEMRENDER.RevCat
    r[cat] = (r[cat] or 0) + 1
end

-- Lu a chaque image par chaque case : deux lectures de table, sans allocation.
function ARK_ITEMRENDER.RevDe(itemID)
    if not itemID then return 0 end
    local cat = ARK_ITEMRENDER.CategoryOf(itemID)
    return (ARK_ITEMRENDER.RevObjet[itemID] or 0) + (cat and ARK_ITEMRENDER.RevCat[cat] or 0)
end

-- Reglage en cours d'edition, non enregistre : [itemID] = record.
-- Prioritaire sur l'enregistre, ce qui rend l'apercu immediat dans TOUTES les
-- cases ouvertes pendant qu'on tourne les molettes.
ARK_ITEMRENDER.Live = ARK_ITEMRENDER.Live or {}

-- zoom  : champ de vision de la camera (on recule / on rapproche l'oeil)
-- scale : TAILLE du modele lui-meme. Les deux ne font pas la meme chose — le
--         zoom deforme la perspective et decale ce qu'on voit autour, l'echelle
--         grossit l'objet sans rien changer au cadrage. Un objet minuscule ou
--         geant se corrige avec scale ; le zoom ne sert qu'a remplir la case.
ARK_ITEMRENDER.DEFAULT = { px = 0, py = 0, pz = 0, dp = 0, dy = 0, dr = 0, zoom = 1, scale = 1 }

-- Bornes volontairement genereuses mais finies : un objet doit pouvoir sortir
-- du cadre pendant le reglage, jamais partir a l'infini ni disparaitre.
ARK_ITEMRENDER.LIMITS = {
    px   = { -80, 80 },
    py   = { -80, 80 },
    pz   = { -80, 80 },
    dp   = { -180, 180 },
    dy   = { -180, 180 },
    dr   = { -180, 180 },
    zoom  = { 0.2, 6 },
    scale = { 0.05, 20 },
}

function ARK_ITEMRENDER.Sanitize(rec)
    local out = {}
    for k, def in pairs(ARK_ITEMRENDER.DEFAULT) do
        local v = tonumber(rec and rec[k])
        if not v or v ~= v then v = def end   -- v ~= v : rejette NaN
        local lim = ARK_ITEMRENDER.LIMITS[k]
        if lim then v = math.Clamp(v, lim[1], lim[2]) end
        out[k] = v
    end
    return out
end

-- Le reglage n'est-il qu'un ensemble de valeurs par defaut ? Sert a ne pas
-- enregistrer de lignes inutiles.
function ARK_ITEMRENDER.IsDefault(rec)
    if not rec then return true end
    for k, def in pairs(ARK_ITEMRENDER.DEFAULT) do
        if math.abs((tonumber(rec[k]) or def) - def) > 0.0001 then return false end
    end
    return true
end

-- Deux reglages identiques, a l'arrondi pres des flottants passes par le reseau.
function ARK_ITEMRENDER.Egal(a, b)
    if a == b then return true end
    if not a or not b then return false end
    for k, def in pairs(ARK_ITEMRENDER.DEFAULT) do
        if math.abs((tonumber(a[k]) or def) - (tonumber(b[k]) or def)) > 0.001 then return false end
    end
    return true
end

-- Reglage effectif d'un objet. Ne rend JAMAIS nil : les appelants dessinent.
-- Ordre : reglage en cours d'edition > propre a l'objet > sa categorie > defaut.
function ARK_ITEMRENDER.Get(itemID)
    if not itemID or itemID == "" then return ARK_ITEMRENDER.DEFAULT end

    local live = ARK_ITEMRENDER.Live[itemID]
    if live then return live end

    local own = ARK_ITEMRENDER.Offsets[itemID]
    if own then return own end

    local cat = ARK_ITEMRENDER.CategoryOf(itemID)
    if cat then
        local c = ARK_ITEMRENDER.Categories[cat]
        if c then return c end
    end

    return ARK_ITEMRENDER.DEFAULT
end

function ARK_ITEMRENDER.SetCategory(cat, rec)
    if not cat or cat == "" then return end
    if rec == nil or ARK_ITEMRENDER.IsDefault(rec) then
        ARK_ITEMRENDER.Categories[cat] = nil
    else
        ARK_ITEMRENDER.Categories[cat] = ARK_ITEMRENDER.Sanitize(rec)
    end
    ARK_ITEMRENDER.Version = ARK_ITEMRENDER.Version + 1
    ARK_ITEMRENDER.ToucherCategorie(cat)
end

function ARK_ITEMRENDER.Set(itemID, rec)
    if not itemID or itemID == "" then return end
    if rec == nil or ARK_ITEMRENDER.IsDefault(rec) then
        ARK_ITEMRENDER.Offsets[itemID] = nil
    else
        ARK_ITEMRENDER.Offsets[itemID] = ARK_ITEMRENDER.Sanitize(rec)
    end
    ARK_ITEMRENDER.Version = ARK_ITEMRENDER.Version + 1
    ARK_ITEMRENDER.ToucherObjet(itemID)
end

if not CLIENT then return end

-- ── Cadrage de reference ───────────────────────────────────────────────────
--
-- UN SEUL cadrage, pour toutes les cases et tous les types d'objet : celui de
-- l'inventaire principal.
--
-- Avant, chaque type de case avait le sien et changeait encore selon que
-- l'objet etait une arme, un masque ou autre chose. Un meme objet n'avait donc
-- pas le meme rendu d'une case a l'autre, et un reglage juste dans le sac
-- pouvait etre faux dans le coffre. Avec une reference unique, ce qu'on regle
-- une fois est vrai partout.
--
-- La rotation continue des cases de coffre disparait avec le reste : c'etait
-- une difference de plus entre les cases.
--
-- `context` et `data` sont conserves pour ne pas toucher aux appelants, et
-- parce qu'ils redeviendraient utiles si un cadrage particulier revenait un
-- jour. Ils ne sont volontairement pas lus.
function ARK_ITEMRENDER.ContextDef(context, data)
    -- Ces deux globales viennent de l'interface, chargee APRES ce fichier :
    -- on les lit a l'appel, jamais au chargement.
    return {
        fov    = 60,
        camPos = Vector(45, 12, 35),
        lookAt = Vector(0, 0, 35),
        pos    = INVENTORY_WEAPON_POS   or Vector(0, 0, 30),
        ang    = INVENTORY_WEAPON_ANGLE or Angle(0, 90, 0),
    }
end

-- ── Cadrage automatique ────────────────────────────────────────────────────
--
-- LE CADRAGE DE REFERENCE EST FIXE, LES MODELES NE LE SONT PAS. La camera y
-- regarde un cadre d'une cinquantaine d'unites de haut, a 46 unites de l'oeil.
-- L'araignee (pres de 500 unites d'envergure) y met la camera DANS son corps,
-- entre les pattes : la case restait vide, sans « ? » ni damier, et rien ne
-- disait pourquoi. Un ecureuil, lui, n'y fait qu'un point.
--
-- On mesure donc la boite du modele (les bornes de sa sequence, a sa taille
-- d'origine) et, SEULEMENT quand le cadrage de reference la rate, on calcule
-- une taille et une position qui la font tenir au centre du cadre.
--
-- JAMAIS PAR-DESSUS LE REGLAGE D'UN OBJET. Un objet regle garde exactement son
-- rendu : recadrer d'office effacerait le travail fait sur le serveur.
--
-- PAR-DESSUS SA CATEGORIE, SEULEMENT QUAND ELLE LE REND ILLISIBLE. Un reglage
-- de categorie vaut pour tous ses objets, et les animaux vont de l'araignee
-- (taille automatique 0,06) a l'ecureuil (4,1) : un facteur 70, qu'aucune
-- valeur unique ne cadre. Une taille juste pour un chien met la camera dans
-- l'araignee. Le critere ci-dessous juge donc aussi la categorie, avec sa
-- pose, sa taille et son zoom, mais seulement sur ce qui casse la case :
-- camera dans le modele, objet reduit a un point ou hors du cadre en entier.
-- Un gros plan, meme serre, reste a la categorie. Si elle montre l'objet, elle
-- s'applique telle quelle ; sinon le cadrage automatique la remplace, pour ce
-- modele seul, en GARDANT son orientation et son zoom. Seules la taille et la
-- position s'adaptent : l'objet recadre regarde dans le meme sens que les
-- autres.
--
-- ET SEULEMENT QUAND L'OBJET EST ILLISIBLE : camera dans le modele, centre
-- hors du cadre, objet plus de deux fois plus grand que le cadre, ou reduit a
-- un point. Un objet un peu trop grand ou un peu decentre reste tel quel :
-- c'est l'affaire du reglage a la main, pas d'un recadrage d'office qui
-- changerait des centaines d'icones que les joueurs connaissent.
--
-- On vise 75 % du cadre et pas davantage : le champ est pris comme HORIZONTAL
-- (convention de cl_yamanaka_sonde), et si le moteur le ramenait au 4/3 sur
-- une cible carree, le cadre reel serait d'un quart plus etroit — l'objet y
-- tiendrait encore.
local AUTO_REMPLISSAGE = 0.75
local AUTO_GEANT       = 2.0
local AUTO_MINUSCULE   = 0.15
-- Aucun coin plus pres de l'oeil que ca : le plan proche des vignettes est a 5.
local AUTO_PRES        = 8

-- Repere de la camera de reference : distance au point vise, tangente du
-- demi-champ, puis les axes avant, droite et haut, normes. Sert au calcul
-- ci-dessous et aux gestes de l'editeur (deplacer = suivre la souris).
function ARK_ITEMRENDER.RepereCamera(base)
    base = base or ARK_ITEMRENDER.ContextDef("bag")
    local c, l = base.camPos, base.lookAt
    local fx, fy, fz = l.x - c.x, l.y - c.y, l.z - c.z
    local d = math.sqrt(fx * fx + fy * fy + fz * fz)
    if d < 0.001 then return nil end
    fx, fy, fz = fx / d, fy / d, fz / d

    -- droite = avant x haut du monde ; haut = droite x avant.
    local rx, ry = fy, -fx
    local rl = math.sqrt(rx * rx + ry * ry)
    if rl < 0.001 then rx, ry, rl = 0, -1, 1 end
    rx, ry = rx / rl, ry / rl

    return {
        d = d, tan = math.tan(math.rad((base.fov or 60) * 0.5)),
        ox = c.x, oy = c.y, oz = c.z,
        fx = fx, fy = fy, fz = fz,
        rx = rx, ry = ry, rz = 0,
        ux = ry * fz, uy = -rx * fz, uz = rx * fy - ry * fx,
    }
end

-- La boite mn..mx (echelle 1), posee a l'echelle s et tournee de ang, son
-- origine en (ox, oy, oz), vue par la camera cam sous la tangente tan : la
-- case est-elle illisible ? Camera dans le modele (un coin derriere l'oeil ou
-- colle a lui), objet reduit a un point, trop grand ou hors du cadre.
--
-- TROP GRAND ET HORS DU CADRE NE SE JUGENT PAS PAREIL SELON QUI CADRE. La
-- reference veut le centre de la boite dans le cadre, et la boite pas plus
-- de deux fois plus grande que lui. Une categorie a ete reglee a la main : un
-- gros plan voulu (le buste d'une tenue) y deborde largement et laisse le
-- centre hors champ, et il reste lisible. Elle ne rate donc un objet que si
-- la camera est dedans, s'il n'est plus qu'un point, ou s'il sort du cadre EN
-- ENTIER : des cas ou la case est vide ou cassee, jamais un choix.
local function Illisible(mn, mx, cam, tan, ang, ox, oy, oz, s, categorie)
    -- Axes du modele dans le monde : +X devant, +Y a gauche, +Z en haut.
    local F, Rt, U = ang:Forward(), ang:Right(), ang:Up()
    local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
    local sx, sy
    -- Les huit coins, puis le centre (i = 8) : profondeur, puis ecarts de -1
    -- a 1 sur chaque axe de l'image.
    for i = 0, 8 do
        local x, y, z
        if i < 8 then
            x = i % 2 == 0 and mn.x or mx.x
            y = math.floor(i / 2) % 2 == 0 and mn.y or mx.y
            z = i < 4 and mn.z or mx.z
        else
            x, y, z = (mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, (mn.z + mx.z) * 0.5
        end
        x, y, z = x * s, y * s, z * s
        local wx = x * F.x - y * Rt.x + z * U.x + ox - cam.ox
        local wy = x * F.y - y * Rt.y + z * U.y + oy - cam.oy
        local wz = x * F.z - y * Rt.z + z * U.z + oz - cam.oz
        local p = wx * cam.fx + wy * cam.fy + wz * cam.fz
        if p < AUTO_PRES then return true end
        sx = (wx * cam.rx + wy * cam.ry + wz * cam.rz) / (p * tan)
        sy = (wx * cam.ux + wy * cam.uy + wz * cam.uz) / (p * tan)
        if i < 8 then
            minX, maxX = math.min(minX, sx), math.max(maxX, sx)
            minY, maxY = math.min(minY, sy), math.max(maxY, sy)
        end
    end
    local etendue = math.max(maxX - minX, maxY - minY) * 0.5
    if etendue < AUTO_MINUSCULE then return true end
    if categorie then
        return maxX < -1 or minX > 1 or maxY < -1 or minY > 1
    end
    -- sx, sy : le centre, projete en dernier.
    return etendue > AUTO_GEANT or math.abs(sx) > 1 or math.abs(sy) > 1
end

-- mn, mx : la boite du modele a l'echelle 1. c : un reglage de categorie, ou
-- nil pour la reference. Rend le reglage qui fait tenir la boite au centre du
-- cadre, et si le cadrage juge (celui de c, sinon la reference) la rate
-- (true) ou la montre deja bien (false).
--
-- Avec c, le cadrage rendu garde l'orientation et le zoom de la categorie :
-- seules la taille et la position s'adaptent au modele.
local function CalculerAuto(mn, mx, base, c, remplissage)
    local cam = ARK_ITEMRENDER.RepereCamera(base)
    if not cam then return nil end

    local ang, tan = base.ang, cam.tan
    if c then
        ang = Angle(base.ang.p + (c.dp or 0), base.ang.y + (c.dy or 0), base.ang.r + (c.dr or 0))
        tan = math.tan(math.rad(math.Clamp((base.fov or 60) / (c.zoom or 1), 1, 170) * 0.5))
    end

    -- Axes du modele dans le monde : +X devant, +Y a gauche, +Z en haut.
    local F, Rt, U = ang:Forward(), ang:Right(), ang:Up()
    local function Monde(x, y, z)
        return x * F.x - y * Rt.x + z * U.x,
               x * F.y - y * Rt.y + z * U.y,
               x * F.z - y * Rt.z + z * U.z
    end

    local bx, by, bz = base.pos.x, base.pos.y, base.pos.z
    local ccx, ccy, ccz = (mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, (mn.z + mx.z) * 0.5

    -- 1. Le cadrage juge montre-t-il l'objet ? La categorie avec sa pose et
    --    sa taille, sinon la reference a l'echelle 1.
    local rate
    if c then
        rate = Illisible(mn, mx, cam, tan, ang, bx + (c.px or 0), by + (c.py or 0),
            bz + (c.pz or 0), c.scale or 1, true)
    else
        rate = Illisible(mn, mx, cam, tan, ang, bx, by, bz, 1)
    end

    -- 2. La taille qui fait tenir la boite, son centre pose sur le point vise.
    --    Un coin v (relatif au centre) se voit a la profondeur d + s*(v.avant)
    --    et a l'ecart s*|v.droite| : il tient si cet ecart reste sous
    --    k * profondeur. D'ou une borne sur s par coin et par axe.
    local hx, hy, hz = (mx.x - mn.x) * 0.5, (mx.y - mn.y) * 0.5, (mx.z - mn.z) * 0.5
    local k = tan * (remplissage or AUTO_REMPLISSAGE)
    local lim = ARK_ITEMRENDER.LIMITS.scale
    local s = lim[2]
    for i = 0, 7 do
        local vx, vy, vz = Monde(i % 2 == 0 and -hx or hx,
            math.floor(i / 2) % 2 == 0 and -hy or hy,
            i < 4 and -hz or hz)
        local vf = vx * cam.fx + vy * cam.fy + vz * cam.fz
        local vr = math.abs(vx * cam.rx + vy * cam.ry + vz * cam.rz)
        local vu = math.abs(vx * cam.ux + vy * cam.uy + vz * cam.uz)
        local den = vr - k * vf
        if den > 0 then s = math.min(s, k * cam.d / den) end
        den = vu - k * vf
        if den > 0 then s = math.min(s, k * cam.d / den) end
        if vf < 0 then s = math.min(s, (cam.d - AUTO_PRES) / -vf) end
    end

    -- 3. Le centre de la boite, mis a l'echelle, ramene sur le point vise.
    --
    --    Le decalage qui l'y ramene doit tenir dans les bornes du reglage :
    --    rogne, il laisserait l'objet hors du cadre. Un objet modele loin de son
    --    origine (un brassard a hauteur de bras, a 53 unites du sol) n'est donc
    --    grossi que tant que ce decalage tient : plus petit, mais au centre.
    local wcx, wcy, wcz = Monde(ccx, ccy, ccz)
    local l = base.lookAt
    local function Plafonner(a, w, borne)
        -- decalage = a - s * w, a garder dans [borne[1], borne[2]]
        if w > 1e-6 then s = math.min(s, (a - borne[1]) / w)
        elseif w < -1e-6 then s = math.min(s, (a - borne[2]) / w) end
    end
    Plafonner(l.x - bx, wcx, ARK_ITEMRENDER.LIMITS.px)
    Plafonner(l.y - by, wcy, ARK_ITEMRENDER.LIMITS.py)
    Plafonner(l.z - bz, wcz, ARK_ITEMRENDER.LIMITS.pz)
    s = math.Clamp(s, lim[1], lim[2])

    -- L'orientation et le zoom de la categorie restent les siens (sans
    -- categorie : nil, donc ceux de la reference).
    local rec = ARK_ITEMRENDER.Sanitize({
        px = l.x - s * wcx - bx,
        py = l.y - s * wcy - by,
        pz = l.z - s * wcz - bz,
        scale = s,
        dp = c and c.dp, dy = c and c.dy, dr = c and c.dr, zoom = c and c.zoom,
    })
    return rec, rate
end

-- ── Cadrage des armes (10/11/2026) ─────────────────────────────────────────
--
-- UNE ARME EST LONGUE ET FINE. Posee dans le cadrage de reference, elle n'occupait qu'un trait
-- de la case, parfois un point vue par la pointe, ou disparaissait de profil ; chaque arme se
-- reglait donc a la main, une par une, et une vingtaine restaient mal placees. Elle est
-- desormais TOUJOURS cadree ici, la meme facon pour toutes :
--   * sa plus grande longueur sur la DIAGONALE de la case, pointe en haut a droite (la pointe
--     est le bout le plus loin de l'origine : les modeles d'arme ont leur origine a la poignee) ;
--   * sa face la plus LARGE vers la camera (on voit la lame, pas sa tranche) ;
--   * la taille qui la fait tenir a 85 % du cadre, centree.
-- Calcule une fois par modele, a partir de sa boite mesuree. Un reglage d'objet ou de la
-- categorie « arme » pose a la main passe toujours avant.
local ARME_REMPLISSAGE = 0.85
-- Version du cadrage automatique : elle entre dans le nom des images cuites sur le disque des
-- joueurs (cl_inv_menu.lua, CleDisque). A monter a chaque changement de calcul, sinon les
-- anciennes images restent affichees.
ARK_ITEMRENDER.CADRAGE_AUTO_VERSION = 2
local C45 = 0.70710678

local function CadrageArme(mn, mx, base)
    local cam = ARK_ITEMRENDER.RepereCamera(base)
    if not cam then return nil end
    local taille = { mx.x - mn.x, mx.y - mn.y, mx.z - mn.z }
    local ordre = { 1, 2, 3 }
    table.sort(ordre, function(a, b) return taille[a] > taille[b] end)
    local L, W, T = ordre[1], ordre[2], ordre[3]
    local function Comp(v, i) return (i == 1 and v.x) or (i == 2 and v.y) or v.z end

    local droite = Vector(cam.rx, cam.ry, cam.rz)
    local haut   = Vector(cam.ux, cam.uy, cam.uz)
    local avant  = Vector(cam.fx, cam.fy, cam.fz)
    local pointe = (math.abs(Comp(mx, L)) >= math.abs(Comp(mn, L))) and 1 or -1

    -- ou va chaque axe du modele dans le monde
    local image = {}
    image[L] = (droite * C45 + haut * C45) * pointe      -- longueur : diagonale, pointe en haut a droite
    image[W] = haut * C45 - droite * C45                  -- largeur : l'autre diagonale
    image[T] = -avant                                     -- epaisseur : vers la camera
    -- une rotation, pas un miroir : X x Y doit donner Z, sinon on regarde l'autre face
    if image[1]:Cross(image[2]):Dot(image[3]) < 0 then image[T] = -image[T] end

    local a = image[1]:AngleEx(image[3])                  -- avant = +X du modele, haut = +Z
    local b = base.ang
    -- ecarts ramenes dans [-180, 180] : le reglage les borne la, et -210 rogne a -180 tournait l'arme
    local function N(x) return (x + 180) % 360 - 180 end
    local c = { dp = N(a.p - b.p), dy = N(a.y - b.y), dr = N(a.r - b.r), zoom = 1, px = 0, py = 0, pz = 0, scale = 1 }
    local rec = CalculerAuto(mn, mx, base, c, ARME_REMPLISSAGE)
    return rec
end

-- [modele] = { rec = cadrage ajuste, remplace = la reference le rate,
--             mn, mx = sa boite mesuree, catRec = dernier reglage de
--             categorie juge, catAuto = le cadrage qui le remplace, ou false
--             s'il montre bien l'objet }.
-- Par MODELE : les variantes de skin d'un meme .mdl ont la meme boite.
local cacheAuto = {}

-- La boite du modele dans la pose de sa sequence courante, a l'echelle 1.
--
-- PAS GetRenderBounds d'abord : le moteur y reunit les bornes de la sequence
-- et la boite de collision (« hull ») du modele, et une partie du contenu
-- porte une hull sans rapport avec son maillage. Le poulet et une dizaine
-- d'accessoires declarent une hull de 330 unites de long pour un objet de 25 :
-- mesures la-dessus, ces objets bien cadres passaient pour des geants et
-- finissaient reduits a un point, et l'ecureuil (hull de 44 unites) ne passait
-- jamais pour minuscule. Les bornes de la sequence sont calculees sur le
-- maillage anime ; GetRenderBounds ne sert plus que de repli.
local function Bornes(ent)
    local seq = ent.GetSequenceInfo and ent:GetSequence()
    local info = seq and seq >= 0 and ent:GetSequenceInfo(seq)
    local mn, mx = istable(info) and info.bbmin, istable(info) and info.bbmax
    if isvector(mn) and isvector(mx)
        and math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z) > 0 then
        return mn, mx
    end
    -- Repli. Ces bornes-la se lisent a la taille d'origine : le moteur les
    -- multiplie par l'echelle courante, qu'un reglage precedent a pu changer.
    if ent:GetModelScale() ~= 1 then
        ent:SetModelScale(1, 0)
        ent._arkRenderScale = 1
    end
    return ent:GetRenderBounds()
end

-- Rend l'entree du modele, ou nil tant que ses bornes ne sont pas connues.
-- Sans entite, ne fait que lire ce qui a deja ete mesure.
function ARK_ITEMRENDER.CadrageAuto(mdl, ent)
    if not mdl or mdl == "" then return nil end
    local e = cacheAuto[mdl]
    if e then return e end
    if not IsValid(ent) then return nil end

    local mn, mx = Bornes(ent)
    if not mn or not mx then return nil end
    -- Boite plate : modele pas encore charge. Rien n'est retenu.
    if math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z) <= 0 then return nil end

    local rec, remplace = CalculerAuto(mn, mx, ARK_ITEMRENDER.ContextDef("bag"))
    if not rec then return nil end
    -- La boite est gardee : elle sert a juger un reglage de categorie (voir
    -- CadrageCategorie) sans remesurer le modele.
    e = { rec = rec, remplace = remplace, mn = mn, mx = mx }
    cacheAuto[mdl] = e
    return e
end

-- Le reglage de categorie c montre-t-il ce modele ? Rend nil si oui, sinon le
-- cadrage automatique qui le remplace (orientation et zoom de c gardes).
-- e : l'entree du modele, boite mesuree.
--
-- Retenu sur l'entree du modele, et rejuge seulement quand la table de la
-- categorie change : chaque diffusion du serveur en bat une neuve (Sanitize),
-- donc un reglage modifie est rejuge, et rien ne l'est a chaque image.
local function CadrageCategorie(e, c)
    if e.catRec ~= c then
        local rec, rate = CalculerAuto(e.mn, e.mx, ARK_ITEMRENDER.ContextDef("bag"), c)
        e.catRec, e.catAuto = c, (rec and rate) and rec or false
    end
    return e.catAuto or nil
end

-- Ce que montre un objet SANS reglage propre, et d'ou ca vient :
--   * sa categorie ("categorie"), sauf si elle rend CE modele illisible : le
--     cadrage automatique la remplace alors ("auto_categorie") ;
--   * sans categorie, le cadrage automatique s'il remplace la reference
--     ("auto"), sinon la reference ("defaut").
-- Tant que le modele n'est pas mesure, la categorie s'applique : on ne sait
-- pas encore si elle le rate. C'est la cible de « Reinitialiser » dans
-- l'editeur.
function ARK_ITEMRENDER.Base(itemID, mdl, ent)
    local cat = ARK_ITEMRENDER.CategoryOf(itemID)
    local c = cat and ARK_ITEMRENDER.Categories[cat]
    local a = ARK_ITEMRENDER.CadrageAuto(mdl, ent)
    -- une arme sans reglage de categorie : le cadrage des armes (diagonale, 85 %)
    if cat == "arme" and not c and a then
        if a.arme == nil then a.arme = CadrageArme(a.mn, a.mx, ARK_ITEMRENDER.ContextDef("bag")) or false end
        if a.arme then return a.arme, "auto_arme" end
    end
    -- Objet marque cadrageAuto (poissons et plats d'ark_peche, 15/11/2026) et sans reglage de categorie : toujours
    -- le cadrage automatique, qui le fait tenir a 75 % de la case. Les petits modeles n'en occupaient qu'un point.
    if not c and a then
        local cfg = ArkItemConfig and ArkItemConfig[itemID]
        if cfg and cfg.cadrageAuto then return a.rec, "auto" end
    end
    if c then
        local r = a and CadrageCategorie(a, c)
        if r then return r, "auto_categorie" end
        return c, "categorie"
    end
    if a and a.remplace then return a.rec, "auto" end
    return ARK_ITEMRENDER.DEFAULT, "defaut"
end

-- Reglage reellement applique, et d'ou il vient : "live" (edition en cours),
-- "objet", "categorie", "auto_categorie", "auto" ou "defaut".
function ARK_ITEMRENDER.Effectif(itemID, mdl, ent)
    if not itemID or itemID == "" then return ARK_ITEMRENDER.DEFAULT, "defaut" end
    local live = ARK_ITEMRENDER.Live[itemID]
    if live then return live, "live" end
    local own = ARK_ITEMRENDER.Offsets[itemID]
    if own then return own, "objet" end
    return ARK_ITEMRENDER.Base(itemID, mdl, ent)
end

-- Pose un modele exactement comme dans une vignette, et rend la camera qui le
-- regarde (position, angle, champ). La cuisson des vignettes du nouvel
-- inventaire passe ici, donc l'apercu de l'editeur aussi : ce qu'on regle est
-- ce que tout le monde voit.
local vPose, aPose = Vector(), Angle()

function ARK_ITEMRENDER.PoserPourIcone(ent, itemID, cfg)
    local base = ARK_ITEMRENDER.ContextDef("bag", cfg)
    -- Le modele est mesure a CHAQUE cuisson, meme quand un reglage le couvre :
    -- le calcul n'est fait qu'une fois par modele, et sans lui « Ajuster auto »
    -- restait grise pour tout objet dont la categorie est deja reglee.
    ARK_ITEMRENDER.CadrageAuto(cfg and cfg.model, ent)
    local o = ARK_ITEMRENDER.Effectif(itemID, cfg and cfg.model, ent)

    if cfg and cfg.skin and ent:GetSkin() ~= cfg.skin then ent:SetSkin(cfg.skin) end

    local s = o.scale or 1
    if ent._arkRenderScale ~= s then
        ent:SetModelScale(s, 0)
        ent._arkRenderScale = s
    end

    vPose:SetUnpacked(base.pos.x + o.px, base.pos.y + o.py, base.pos.z + o.pz)
    ent:SetPos(vPose)
    aPose:SetUnpacked(base.ang.p + o.dp, base.ang.y + o.dy, base.ang.r + o.dr)
    ent:SetAngles(aPose)
    ent:SetupBones()

    local fov = math.Clamp(base.fov / (o.zoom or 1), 1, 170)
    return base.camPos, (base.lookAt - base.camPos):Angle(), fov
end

-- ── Application a une case ─────────────────────────────────────────────────
--
-- def : le cadrage propre a la case, tel qu'il etait ecrit en dur avant.
--   fov     champ de vision de reference
--   camPos  position de la camera
--   lookAt  point vise
--   pos     position du modele (Vector)
--   ang     angles du modele (Angle)
--   spin    true = rotation lente continue (cases de coffre)
--
-- On enveloppe, on ne remplace pas : sans reglage enregistre, le rendu est
-- exactement celui d'avant (sauf pour un modele que la reference rate, qui
-- prend le cadrage automatique, comme dans le nouvel inventaire).
local vCase, aCase = Vector(), Angle()

function ARK_ITEMRENDER.Apply(panel, itemID, def)
    if not IsValid(panel) then return end

    local basePos  = def.pos or Vector(0, 0, 30)
    local baseAng  = def.ang or Angle(0, 0, 0)
    local baseFov  = def.fov or 60
    local spin     = def.spin

    panel:SetCamPos(def.camPos or Vector(50, 20, 30))
    panel:SetLookAt(def.lookAt or Vector(0, 0, 30))
    panel:SetFOV(baseFov)

    -- Tout est fait dans LayoutEntity, y compris le champ de vision.
    --
    -- DModelPanel:Paint appelle LayoutEntity AVANT d'ouvrir sa camera : un
    -- SetFOV pose ici est donc pris en compte des la meme image. Le Think
    -- separe qui servait a ca a ete retire — il tournait a chaque image sur
    -- CHAQUE case, y compris les cases masquees, pour surveiller une valeur qui
    -- ne bouge qu'au moment ou quelqu'un regle un objet.
    --
    -- Le reglage est relu a chaque image et jamais capture : c'est ce qui fait
    -- bouger en direct toutes les cases deja affichees pendant qu'on l'ajuste.
    local DEFAULT = ARK_ITEMRENDER.DEFAULT

    panel.LayoutEntity = function(_, ent)
        if not IsValid(ent) then return end
        local o = ARK_ITEMRENDER.Get(itemID)

        -- Aucun reglage : le cadrage automatique, quand la reference rate ce
        -- modele (voir plus haut). Retenu sur l'entite, pour ne pas relire le
        -- nom du modele a chaque image ; tant que ses bornes ne sont pas
        -- connues rien n'est retenu, et on retente a l'image suivante.
        if o == DEFAULT then
            local a = ent._arkAuto
            if a == nil then
                a = ARK_ITEMRENDER.CadrageAuto(ent:GetModel(), ent)
                if a then ent._arkAuto = a end
            end
            if a and a.remplace then o = a.rec end
        elseif o ~= ent._arkCatRec then
            -- Le reglage de la categorie, s'il rend CE modele illisible : le
            -- cadrage automatique le remplace, comme dans le nouvel inventaire
            -- (voir Base). Un reglage d'objet ou en cours d'edition n'est
            -- jamais la table de la categorie : il n'est jamais remplace.
            -- Retenu sur l'entite pour cette table ; on ne repasse ici que si
            -- elle change (diffusion) ou tant que le modele n'est pas mesure.
            -- L'entree est relue dans le cache, jamais reprise de l'entite :
            -- apres un rechargement du fichier, celle d'avant n'a pas de boite.
            local cat = ARK_ITEMRENDER.CategoryOf(itemID)
            if cat and o == ARK_ITEMRENDER.Categories[cat] then
                local a = ARK_ITEMRENDER.CadrageAuto(ent:GetModel(), ent)
                if a then
                    ent._arkCatRec = o
                    ent._arkCatAuto = CadrageCategorie(a, o) or false
                end
            end
        end
        if o == ent._arkCatRec and ent._arkCatAuto then o = ent._arkCatAuto end

        -- Champ de vision pose SANS condition : le sortir du chemin rapide
        -- laisserait une case reinitialisee coincee sur l'ancien zoom, plus
        -- rien ne venant le remettre. Pour un reglage par defaut zoom vaut 1,
        -- donc la valeur retombe exactement sur celle de la case.
        panel:SetFOV(math.Clamp(baseFov / (o.zoom or 1), 1, 170))

        -- Chemin rapide, de loin le plus frequent : aucun objet n'a de reglage
        -- au depart, et une grille d'inventaire affiche des dizaines de cases.
        -- On evite alors toute arithmetique et toute allocation par image.
        -- L'echelle est posee AVANT le retour anticipe : une case qui vient
        -- d'etre remise a zero doit retrouver sa taille normale, sinon elle
        -- resterait bloquee sur l'ancienne valeur (rien d'autre ne la remet).
        -- SetModelScale n'est appele que si la valeur change : l'appel refait
        -- sinon les bornes du modele a chaque image.
        local wantScale = o.scale or 1
        if (ent._arkRenderScale or 1) ~= wantScale then
            ent:SetModelScale(wantScale, 0)
            ent._arkRenderScale = wantScale
        end

        -- LE SKIN DE LA VARIANTE, et il doit etre pose AVANT le retour anticipe
        -- ci-dessous : la plupart des objets n'ont aucun reglage de cadrage, donc
        -- tout ce qui vient apres ne les concerne jamais.
        --
        -- `SetModel` remet le skin a zero et rien ne le reposait : les variantes
        -- d'un meme modele (les deux logos de clan, les trois chiens, les deux
        -- chats) s'affichaient toutes en skin 0 dans l'inventaire, quelle que
        -- soit celle qu'on possede reellement. Pose ici plutot que dans chaque
        -- case : sac, equipement, principal et coffre passent tous par cette
        -- fonction.
        --
        -- Compare avant d'ecrire, comme l'echelle : une grille entiere qui
        -- appellerait SetSkin a chaque image ne gagnerait rien.
        local cfgSkin = ArkItemConfig and ArkItemConfig[itemID]
        cfgSkin = (cfgSkin and cfgSkin.skin) or 0
        if ent:GetSkin() ~= cfgSkin then ent:SetSkin(cfgSkin) end

        if o == DEFAULT then
            ent:SetPos(basePos)
            if spin then
                aCase:SetUnpacked(baseAng.p, RealTime() * 20, baseAng.r)
                ent:SetAngles(aCase)
            else
                ent:SetAngles(baseAng)
            end
            return
        end

        -- Brouillons reutilises : SetPos et SetAngles COPIENT leur argument.
        -- Tous les objets recadres (automatiquement ou par un reglage) passent
        -- ici, sur chaque case et a chaque image : un Vector et un Angle neufs
        -- par case, c'etait autant de tables jetees au ramasse-miettes.
        vCase:SetUnpacked(basePos.x + o.px, basePos.y + o.py, basePos.z + o.pz)
        ent:SetPos(vCase)
        aCase:SetUnpacked(baseAng.p + o.dp, (spin and RealTime() * 20 or baseAng.y) + o.dy,
            baseAng.r + o.dr)
        ent:SetAngles(aCase)
    end
end

-- Le joueur peut-il regler le cadrage ? Reserve aux superadmins.
--
-- Le serveur revalide de toute facon a l'enregistrement : ceci ne sert qu'a ne
-- pas afficher une entree de menu inutilisable. Le rang est replique au client,
-- donc le test y est fiable — mais il n'est pas la protection.
function ARK_ITEMRENDER.CanEdit()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    return ply:IsSuperAdmin()
end

