-- oink.industries
-- lua source: addons/ark_neige_jeux/lua/autorun/sh_neige_jeux.lua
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

--
--  ARK_NEIGE — LES JEUX DE NEIGE (BOULES ET BONHOMMES)
--
--  AUCUNE ARME À CHOISIR. Le joueur regarde la neige à ses pieds et MAINTIENT E :
--  une petite jauge, puis une boule de neige dans la main (trois au plus). Clic
--  gauche : il la lance. Accroupi + E maintenu : il roule la base d'un bonhomme,
--  puis E sur le bonhomme pour poser le corps, la tête, et les accessoires un à
--  un (yeux, nez, boutons, bras, chapeau, écharpe).
--
--  LE SERVEUR DÉCIDE DE TOUT. Le client ne dit que « j'appuie » / « je lâche » /
--  « je lance » : ce qu'il vise, s'il y a de la neige, la durée, les limites,
--  tout est recalculé ici à chaque message. Aucune donnée du client n'est lue.
--
--  AUCUN DÉGÂT, AUCUN EFFET SUR LE COMBAT (Slayn 29/11/2026). Les 5 dégâts du 26/11 servaient à mettre
--  l'autre en mode combat pour lui couper la course chakra. Une boule qui touche fait un nuage de neige, un son
--  et un léger givre à l'écran, rien d'autre : pas de dégâts, pas de TakeDamage, pas de poussée.
--
--  LA NEIGE AU SOL. Ramasser n'est possible que DEHORS, sur un sol (pas un mur,
--  pas l'eau), et seulement s'il neige (météo `neige*` / `tempete_neige`) OU si
--  le sol est enneigé : matière « neige » partout, ou sol naturel de la map
--  d'hiver (sa recette de neige est dans le pakfile de la BSP, voir CarteHiver).
--
--  LES BONSHOMMES NE GÊNENT PERSONNE. Ni solides ni physiques (SOLID_NONE) : on
--  passe au travers. Un par joueur, deux par coin de rue, vingt en tout,
--  10 minutes de vie, rien ne survit à un redémarrage. Le staff les retire tous
--  d'une commande (`neige_nettoyer`, menu F11), et en retire un par accroupi + E.

ARK_NEIGE = ARK_NEIGE or {}
local N = ARK_NEIGE

N.CLASSE = "ark_bonhomme_neige"

-- Partagée et répliquée : le client doit la connaître aussi pour la lire.
N.cvActif = CreateConVar("ark_neige_jeux", "1", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "1 = boules de neige et bonshommes permis, 0 = coupés (le staff peut couper pendant un événement)", 0, 1)

N.CFG = {
    portee      = 115,     -- œil -> neige visée / bonhomme, en unités
    plonge      = 22,      -- le regard doit descendre d'au moins 22° pour viser le sol
    bouger      = 48,      -- pendant une jauge, on peut glisser de 48 u au plus

    -- boules
    boule       = 1.1,     -- jauge d'une boule (s)
    boules_max  = 3,
    fonte       = 150,     -- s sans rien ramasser ni lancer : les boules gardées fondent
    lancer_cd   = 0.55,
    vitesse     = 1250,    -- u/s au départ
    vol_max     = 2.6,     -- s de vol au plus
    rayon       = 3,       -- rayon de la boule lancée
    vols_max    = 80,      -- boules en vol sur tout le serveur

    -- bonhommes
    base        = 3.0,     -- jauges (s)
    etape       = 2.4,
    deco        = 1.0,
    demolir     = 1.6,
    par_joueur  = 1,       -- Slayn 26/11 : spam de bonshommes qui faisait lagger -> un seul par joueur
    par_zone    = 2,
    zone        = 450,     -- rayon d'un « coin de rue »
    ecart       = 60,      -- deux bonshommes jamais plus près
    total       = 20,
    vie         = 10 * 60, -- s : Slayn 26/11, 10 min au plus puis supprime (fonte comprise)
    fondre      = 20,      -- s de fonte visible avant la disparition
    dessin      = 2000,    -- distance de dessin
}

--- Les trois boules : rayon, et hauteur de leur centre au-dessus du sol. La base
--- est un peu enfoncée (elle tasse la neige), chaque boule mord sur la suivante.
N.BOULES = {
    { r = 20,   z = 16 },
    { r = 14.5, z = 43.5 },
    { r = 10,   z = 63.5 },
}

--- Les accessoires, dans l'ordre où E les pose. `bit` = rang dans le masque.
N.DECOS = {
    { id = "yeux",    nom = "les yeux" },
    { id = "nez",     nom = "le nez" },
    { id = "boutons", nom = "les boutons" },
    { id = "bras",    nom = "les bras" },
    { id = "chapeau", nom = "le chapeau" },
    { id = "echarpe", nom = "l'écharpe" },
}
N.DECO_TOUT = bit.lshift(1, #N.DECOS) - 1

N.ETAPES = { "la base", "le corps", "la tête" }

-- ── LE TEMPS QU'IL FAIT ─────────────────────────────────────────────────────

local GLOBALE = "ark_meteo"

--- Il neige en ce moment (n'importe quelle intensité).
function N.NeigeTombe()
    local k = GetGlobal2String(GLOBALE, "")
    return k:sub(1, 5) == "neige" or k == "tempete_neige"
end

-- ── LA MAP D'HIVER ──────────────────────────────────────────────────────────
--
--  La neige de rp_arkaia_actuelle est posée par le PAKFILE de la BSP : les mêmes
--  chemins de textures que la map classique, remplacés dans la BSP. Le nom d'une
--  matière ne dit donc pas « neige » ; c'est la présence de ces textures dans le
--  pakfile qui dit que la map est en hiver. Repassée en classique, le pakfile ne
--  les a plus, et l'herbe redevient de l'herbe.
local TEMOINS_HIVER = {
    "materials/slayn/arkaia/naruto_ground.vtf",
    "materials/arkaia/slayn/713/grass_07.vtf",
}
local hiver
function N.CarteHiver()
    if hiver == nil then
        hiver = false
        for _, f in ipairs(TEMOINS_HIVER) do
            if file.Exists(f, "BSP") then hiver = true break end
        end
    end
    return hiver
end

--- Les sols naturels que la recette d'hiver a couverts de neige (herbe, terre,
--- sable, chemins, pavés, roche plate). Lu sur le NOM de la matière touchée,
--- patchs de mélange compris (`maps/<map>/…_wvt_patch`).
local SOLS_HIVER = { "grass", "ground", "sand", "dirt", "cobble", "mud", "gravel",
                     "rock", "cliff", "chemin", "terre", "herbe", "naruto_ground" }
local MOTS_NEIGE = { "snow", "neige", "arkaia_noel" }

local cacheNeige, cacheHiver = {}, {}
local function Contient(nom, mots)
    for i = 1, #mots do
        if nom:find(mots[i], 1, true) then return true end
    end
    return false
end

--- Le sol touché par cette trace est de la neige (matière ou nom de texture).
function N.MatiereNeige(tr)
    if tr.MatType == MAT_SNOW then return true end
    local tex = tr.HitTexture or ""
    local v = cacheNeige[tex]
    if v == nil then
        v = Contient(tex:lower(), MOTS_NEIGE)
        cacheNeige[tex] = v
    end
    return v
end

local function SolHiver(tr)
    if not N.CarteHiver() then return false end
    local tex = tr.HitTexture or ""
    local v = cacheHiver[tex]
    if v == nil then
        local bas = tex:lower()
        v = bas ~= "**studio**" and bas:sub(1, 6) ~= "tools/" and Contient(bas, SOLS_HIVER)
        cacheHiver[tex] = v
    end
    if v then return true end
    local mt = tr.MatType
    return mt == MAT_GRASS or mt == MAT_DIRT or mt == MAT_SAND
end

-- ── DEHORS ? ────────────────────────────────────────────────────────────────
--
--  Même règle que la neige qui tombe (cl_meteo.lua) : on remonte vers le ciel ;
--  un toit de BRUSH arrête, un MODÈLE n'est un toit que s'il est large (câbles,
--  guirlandes et branches sont traversés : trois traces sur quatre à ±120 u
--  doivent retrouver une surface).
local trH = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
local trL = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
local DECAL = { 120, 0, -120, 0, 0, 120, 0, -120 }
local HAUT = 14000

local function Large(x, y, hz)
    local r = trL.output
    local n = 0
    for i = 1, 7, 2 do
        trL.start:SetUnpacked(x + DECAL[i], y + DECAL[i + 1], hz - 64)
        trL.endpos:SetUnpacked(x + DECAL[i], y + DECAL[i + 1], hz + 64)
        util.TraceLine(trL)
        if r.Hit then n = n + 1 end
    end
    return n >= 3
end

--- Le point voit le ciel (rien au-dessus, ou seulement des objets fins).
function N.Dehors(pos)
    local r = trH.output
    local x, y, z = pos.x, pos.y, pos.z
    for _ = 1, 5 do
        trH.start:SetUnpacked(x, y, z)
        trH.endpos:SetUnpacked(x, y, z + HAUT)
        util.TraceLine(trH)
        if r.StartSolid then return false end
        if r.HitSky or not r.Hit then return true end
        if r.HitTexture ~= "**studio**" or Large(x, y, r.HitPos.z) then return false end
        z = r.HitPos.z + 4
    end
    return false
end

-- ── LA NEIGE QUE LE JOUEUR VISE ─────────────────────────────────────────────

local trV = { start = Vector(), endpos = Vector(), mask = bit.bor(MASK_SOLID, MASK_WATER), output = {} }
local hautPt = Vector()

--- Rend la position de la neige visée, ou nil + le motif du refus.
--- Le refus n'est dit que si le joueur regarde bien le sol (sinon : nil, nil).
function N.NeigeVisee(ply)
    local ang = ply:EyeAngles()
    if ang.p < N.CFG.plonge then return nil, nil end
    local eye = ply:EyePos()
    trV.start:Set(eye)
    trV.endpos:Set(ply:GetAimVector())
    trV.endpos:Mul(N.CFG.portee)
    trV.endpos:Add(eye)
    trV.filter = ply
    util.TraceLine(trV)
    local tr = trV.output
    if not tr.Hit or tr.StartSolid then return nil, nil end
    if not tr.HitWorld then return nil, nil end              -- une porte, un objet : pas à nous
    if tr.HitNormal.z < 0.7 then return nil, nil end         -- un mur
    if tr.HitNoDraw or tr.HitSky then return nil, nil end
    if bit.band(tr.Contents or 0, MASK_WATER) ~= 0 or tr.MatType == MAT_SLOSH then
        return nil, "Pas de neige dans l'eau."
    end
    local neige = N.MatiereNeige(tr)
    if not neige and not N.NeigeTombe() and not SolHiver(tr) then
        return nil, "Il n'y a pas de neige ici."
    end
    hautPt:Set(tr.HitNormal)
    hautPt:Mul(6)
    hautPt:Add(tr.HitPos)
    if not N.Dehors(hautPt) then return nil, "Pas de neige à l'abri : il faut être dehors." end
    return tr.HitPos * 1, nil
end

-- ── LES BONSHOMMES ──────────────────────────────────────────────────────────
--
--  Un registre tenu par l'entité (Initialize / OnRemove), des deux côtés : les
--  bonshommes ne sont pas solides, `ents.FindInSphere` ne les verrait pas.
N.Registre = N.Registre or {}

--- Centre et rayon de la boule `i` d'un bonhomme (monde).
function N.Boule(ent, i)
    local b = N.BOULES[i]
    return ent:LocalToWorld(Vector(0, 0, b.z)), b.r
end

local function RayonSphere(o, d, c, r)
    -- distance le long du rayon d jusqu'à la sphère (c, r), ou nil
    local ox, oy, oz = o.x - c.x, o.y - c.y, o.z - c.z
    local b = ox * d.x + oy * d.y + oz * d.z
    local cc = ox * ox + oy * oy + oz * oz - r * r
    local disc = b * b - cc
    if disc < 0 then return nil end
    local t = -b - math.sqrt(disc)
    if t < 0 then t = -b + math.sqrt(disc) end
    if t < 0 then return nil end
    return t
end
N.RayonSphere = RayonSphere

--- Le bonhomme que le joueur regarde (à portée), ou nil.
function N.BonhommeVise(ply)
    local o, d = ply:EyePos(), ply:GetAimVector()
    local best, bestT
    local portee = N.CFG.portee + 10
    for ent in pairs(N.Registre) do
        if IsValid(ent) and ent:GetPos():DistToSqr(o) < 40000 then
            local n = math.max(1, ent:GetEtape())
            for i = 1, n do
                local c, r = N.Boule(ent, i)
                local t = RayonSphere(o, d, c, r + 3)
                if t and t <= portee and (not bestT or t < bestT) then best, bestT = ent, t end
            end
        end
    end
    return best
end

--- Le prochain accessoire à poser sur ce bonhomme (index dans N.DECOS), ou nil.
function N.ProchaineDeco(ent)
    local m = ent:GetDeco()
    for i = 1, #N.DECOS do
        if bit.band(m, bit.lshift(1, i - 1)) == 0 then return i end
    end
    return nil
end

--- Ce que E maintenu ferait sur ce bonhomme : action, libellé.
function N.ActionBonhomme(ply, ent)
    local accroupi = ply:Crouching()
    if accroupi and (ent:GetProprio() == ply or (N.EstStaff and N.EstStaff(ply))) then
        return "demolir", "Démolir le bonhomme"
    end
    local e = ent:GetEtape()
    if e < 3 then return "etape", "Poser " .. N.ETAPES[e + 1] end
    local i = N.ProchaineDeco(ent)
    if i then return "deco", "Ajouter " .. N.DECOS[i].nom end
    return nil, nil
end

-- ── CHARGEMENT ──────────────────────────────────────────────────────────────

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_neige_jeux/cl_neige_jeux.lua")
    include("ark_neige_jeux/sv_neige_jeux.lua")
else
    include("ark_neige_jeux/cl_neige_jeux.lua")
end

