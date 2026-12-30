-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_aburame/cl_essaim.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CLAN ABURAME : rendu des essaims de kikaichu (client).
--
-- Un essaim = des GRAPPES : maillages statiques opaques de quelques centaines d'insectes, construits une fois,
-- rendus en instances (une matrice par grappe). Le CPU ne fait vivre que les grappes : elles suivent une FORME
-- (nuage, boule, colonne, flot, corps, dome, tapis) avec un ressort et un souffle de turbulence, tournent sur
-- elles-memes, respirent, et s'etirent dans le sens de leur vitesse (trainee). Chaque forme a sa taille de
-- grappe (serree sur un corps, large dans un nuage), atteinte en douceur. Aucun alpha sur les insectes, donc
-- aucun overdraw ; un voile de quelques sprites sombres donne le volume. Aucune allocation par image.
--
-- API : ARK_ESSAIM.Creer(def) -> essaim ; essaim:Forme(nom, params, transition) ; essaim:Dissiper(duree)
--   def = { pos, depart, grappes = 30, forme = "nuage", params = {...}, ancre = ent|pos, cible = ent|pos,
--           vitesse = 1, voile = 0.6, echelle = 1, naissance = 0.5, clair = false }
--   params communs : ancre, cible, echelle (taille des grappes), + ceux de la forme.

ARK_ESSAIM = ARK_ESSAIM or {}
local ES = ARK_ESSAIM

local sin, cos, sqrt, atan2, acos, asin, random, min, max, floor, pi, deg = math.sin, math.cos, math.sqrt, math.atan2,
    math.acos, math.asin, math.random, math.min, math.max, math.floor, math.pi, math.deg
local Clamp = math.Clamp
local rad = math.rad
local CurTime = CurTime

-- ── materiaux ─────────────────────────────────────────────────────────────
-- de vraies mouches (Slayn, 03/11 : « on ne voit que des petits points noirs » ; 04/11 : « des papillons, il faut
-- des mouches ») : la planche vient d'une photo de mouche, corps assombri, ailes en verre fume tramees ; 4 battements
-- (cases paires) et la meme mouche en miroir (impaires), mipmaps a couverture constante (elle ne fond pas au loin).
-- La couleur de sommet ne fait que nuancer : l'ombrage est dans la texture.
local MAT_INSECTE = CreateMaterial("arkaia_aburame_kikai_v4", "UnlitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_kikaichu/kikaichu_planche", ["$vertexcolor"] = 1, ["$alphatest"] = 1,
    ["$alphatestreference"] = 0.35, ["$nocull"] = 1, ["$model"] = 1,
})
local MAT_VOILE = Material("particle/particle_smokegrenade")
-- eclats : reflets d'ailes qui scintillent dans la masse (additif, jamais un SpriteCard)
local MAT_ECLAT = CreateMaterial("arkaia_aburame_eclat", "UnlitGeneric", {
    ["$basetexture"] = "sprites/light_glow02", ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
})
local eclatCol = Color(190, 140, 255, 0)

-- ── grappes : maillages statiques ────────────────────────────────────────
-- une grappe = une disposition d'insectes ; chaque disposition existe en BATTEMENTS variantes ou chaque insecte
-- avance d'une position d'ailes : alterner les variantes fait battre les ailes, sans rien construire par image
local INSECTES_PAR_GRAPPE = 140
-- grappe CLAIRE (essaim `clair`, la vue de la victime) : peu d'insectes, etales, tournes vers une meme face ; la
-- grappe est presentee face a l'objectif, chaque insecte s'y lit en entier (une grappe dense en gros plan = une tache)
local INSECTES_CLAIRS = 22
local CLAIRES = 100              -- decalage des grappes claires dans le cache
local DISPOSITIONS, BATTEMENTS = 3, 4
local VARIANTES = DISPOSITIONS
local grappes = {}

-- un insecte = un quad texture (une case de la planche)
local function Quad(tris, o, u, v, c, f)
    local u0, v0 = (f % 4) * 0.25, floor(f / 4) * 0.5
    local u1, v1 = u0 + 0.25, v0 + 0.5
    local a, b, cc, d = o - u - v, o + u - v, o + u + v, o - u + v
    tris[#tris + 1] = { pos = a, u = u0, v = v1, color = c } tris[#tris + 1] = { pos = b, u = u1, v = v1, color = c }
    tris[#tris + 1] = { pos = cc, u = u1, v = v0, color = c }
    tris[#tris + 1] = { pos = a, u = u0, v = v1, color = c } tris[#tris + 1] = { pos = cc, u = u1, v = v0, color = c }
    tris[#tris + 1] = { pos = d, u = u0, v = v0, color = c }
end

local function Construire(i)
    local clair = i > CLAIRES
    if clair then i = i - CLAIRES end
    local disposition, phase = (i - 1) % DISPOSITIONS, floor((i - 1) / DISPOSITIONS)
    -- meme graine pour toutes les phases d'une disposition : memes insectes, seules les ailes changent
    math.randomseed(disposition * 7919 + (clair and 71 or 13))
    local tris = {}
    for idx = 1, clair and INSECTES_CLAIRS or INSECTES_PAR_GRAPPE do
        -- densite forte au coeur : rayon ^ 0.75 sur une boule unite (rayon 1 = 40 u) ; claire : uniforme
        local u, v, w = random() * 2 - 1, random() * 2 * pi, clair and random() ^ 0.34 or random() ^ 0.75
        local s = sqrt(1 - u * u)
        local p = Vector(s * cos(v), s * sin(v), u) * (w * 40)
        -- chaque battement deplace un peu l'insecte (hache, sans tirage : la graine reste commune aux phases) :
        -- alterner les variantes le fait vibrer sur place comme un insecte qui vole
        local h = idx * 7.13 + phase * 3.71
        p.x, p.y, p.z = p.x + sin(h * 1.7) * 1.6, p.y + sin(h * 2.3 + 1) * 1.6, p.z + sin(h * 3.1 + 2) * 1.6
        local ax, ay
        if clair then
            -- dans le plan face a +X, tourne sur lui-meme, a peine incline : vu de face par l'objectif
            local th = random() * 2 * pi
            ax = Vector((random() - 0.5) * 0.6, cos(th), sin(th)):GetNormalized()
            ay = Vector((random() - 0.5) * 0.6, -sin(th), cos(th)):GetNormalized()
        else
            ax = VectorRand():GetNormalized()
            ay = ax:Cross(VectorRand()):GetNormalized()
        end
        local t = 150 + random() * 85
        local col = Color(t, t * 0.97, t * 1.02, 255)
        local r = random()
        if r < 0.10 then col = Color(t * 0.72, t, t * 0.84, 255)           -- reflet vert de carapace
        elseif r < 0.16 then col = Color(t * 0.9, t * 0.74, t, 255) end     -- reflet violet
        local demi = 3.2 + random() * 2.2
        local f0 = floor(random() * 8)
        Quad(tris, p, ax * demi, ay * demi, col, (f0 + phase * 2) % 8)
    end
    math.randomseed(os.time())
    local m = Mesh()
    m:BuildFromTriangles(tris)
    return m
end

local function Grappe(i)
    local g = grappes[i]
    if not g then g = Construire(i) grappes[i] = g end
    return g
end

-- ── formes : position cible (x, y, z) de la grappe k sur n ──────────────
-- es.cx/cy/cz = centre (ancre), es.bx/by/bz = cible, mis a jour une fois par image
local FORMES = {}
-- taille de grappe par defaut de chaque forme (1 = grappe de 40 u de rayon) et aplatissement vertical
local ECHELLE = { nuage = 1, boule = 0.55, colonne = 0.55, flot = 0.6, corps = 0.3, dome = 0.7, tapis = 0.6, ruisselle = 0.3,
    disque = 1.2, averse = 0.35, points = 0.36, vue = 0.1 }
-- formes cinematiques : la grappe est posee a sa place (aucun ressort), sa vitesse sert seulement a la trainee
local CINEMATIQUE = { averse = true, vue = true }
local APLATI = { tapis = 0.3 }

function FORMES.nuage(es, k, n, t, P)
    local al = es.alea[k]
    local r = (P.rayon or 90) * (0.55 + 0.45 * al[1])
    local a = al[2] * 2 * pi + t * (0.35 + al[3] * 0.5) * (P.sens or (al[4] > 0.5 and 1 or -1))
    local b = (al[5] - 0.5) * pi * 0.9 + sin(t * 0.7 + k) * 0.35
    return es.cx + cos(a) * cos(b) * r, es.cy + sin(a) * cos(b) * r, es.cz + sin(b) * r * (P.aplati or 0.7) + (P.haut or 60)
end

function FORMES.boule(es, k, n, t, P)
    local r = (P.rayon or 70) * (1 + 0.05 * sin(t * 3 + k * 1.7))
    local phi = acos(1 - 2 * (k - 0.5) / n)
    local th = pi * (1 + sqrt(5)) * k + t * (P.rotation or 0.8)
    return es.cx + cos(th) * sin(phi) * r, es.cy + sin(th) * sin(phi) * r, es.cz + cos(phi) * r * (P.etire or 1) + (P.haut or 0)
end

function FORMES.colonne(es, k, n, t, P)
    local H = P.hauteur or 260
    local h = H * ((k - 1) / max(n - 1, 1))
    local r = (P.rayon or 50) * (0.5 + 0.7 * (h / H))
    local a = k * 2.399 + t * (P.rotation or 4) * (1.2 - 0.4 * h / H)
    return es.cx + cos(a) * r, es.cy + sin(a) * r, es.cz + h
end

-- flot : ruban de l'ancre vers la cible (Bezier), defilement continu ; P.aller = une seule traversee
function FORMES.flot(es, k, n, t, P)
    local s
    if P.aller then s = Clamp(((k - 1) / n) * (P.etalement or 0.35) + (t - es.tForme) * (P.defile or 0.6), 0, 1)
    else s = ((k - 1) / n + t * (P.defile or 0.6)) % 1 end
    local cz = es.cz + (P.dz or 0)                     -- depart sureleve (sommet d'une tornade)
    local mx, my, mz = (es.cx + es.bx) * 0.5, (es.cy + es.by) * 0.5, (cz + es.bz) * 0.5 + (P.cambrure or 120)
    local u = 1 - s
    local A, B, C = u * u, 2 * u * s, s * s
    local al = es.alea[k]
    local o = (P.largeur or 26) * (al[1] - 0.5) * 2
    return es.cx * A + mx * B + es.bx * C + o * sin(t * 5 + k),
           es.cy * A + my * B + es.by * C + o * cos(t * 4 + k * 1.3),
           cz * A + mz * B + es.bz * C + o * 0.6 * sin(t * 6 + k)
end

function FORMES.dome(es, k, n, t, P)
    local r = P.rayon or 150
    local phi = acos(1 - (k - 0.5) / n)
    local th = pi * (1 + sqrt(5)) * k + t * (P.rotation or 0.5)
    return es.cx + cos(th) * sin(phi) * r, es.cy + sin(th) * sin(phi) * r, es.cz + cos(phi) * r * (P.aplati or 1)
end

function FORMES.tapis(es, k, n, t, P)
    local r = (P.rayon or 160) * sqrt((k - 0.5) / n)
    local a = k * 2.399 + t * (P.rotation or 0.3)
    return es.cx + cos(a) * r, es.cy + sin(a) * r, es.cz + 5 + 6 * sin(t * 2 + k)
end

-- corps : les grappes se posent sur les os d'un joueur (os lus une fois par image)
local OS = { "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Spine2",
    "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm",
    "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand",
    "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Thigh",
    "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Foot" }
local osCache = setmetatable({}, { __mode = "k" })
local function OsDe(ent)
    local mdl = ent:GetModel()
    local c = osCache[ent]
    if c and c.mdl == mdl then return c.ids end
    local ids = {}
    for _, nom in ipairs(OS) do local id = ent:LookupBone(nom) if id then ids[#ids + 1] = id end end
    osCache[ent] = { mdl = mdl, ids = ids }
    return ids
end
local function LireOs(es, e)
    -- P.os : une partie du squelette seulement (les bras d'une armure, des pieds a la tete pour une montee)
    local liste = es.P and es.P.os
    local ids
    if liste then
        if es.osEnt ~= e or es.osMdl ~= e:GetModel() or es.osListe ~= liste then
            es.osIds = {}
            for _, nom in ipairs(liste) do local id = e:LookupBone(nom) if id then es.osIds[#es.osIds + 1] = id end end
            es.osEnt, es.osMdl, es.osListe = e, e:GetModel(), liste
        end
        ids = es.osIds
    else
        ids = OsDe(e)
    end
    -- copie invisible (clone) : le moteur ne pose pas ses os tant qu'on ne la dessine pas
    if e.ArkAbuOs then e:InvalidateBoneCache() e:SetupBones() end
    -- positions des os en NOMBRES (es.ox/oy/oz) : chaque grappe les relit a chaque image, et lire la composante
    -- d'un Vector est un appel au moteur (22/11/2026 : 22 % du cout de l'essaim)
    local ox, oy, oz = es.ox, es.oy, es.oz
    if not ox then ox, oy, oz = {}, {}, {} es.ox, es.oy, es.oz = ox, oy, oz end
    for i, id in ipairs(ids) do
        local m = e:GetBoneMatrix(id)
        local p = m and m:GetTranslation() or e:WorldSpaceCenter()
        ox[i], oy[i], oz[i] = p:Unpack()
    end
    es.nos = #ids
end
function FORMES.corps(es, k, n, t, P)
    if (es.nos or 0) == 0 then return es.cx, es.cy, es.cz + 40 end
    -- P.montee (0..1) : seuls les premiers os de la liste sont couverts (insectes qui grimpent des pieds a la tete)
    local nos = es.nos
    if P.montee then nos = max(1, floor(es.nos * Clamp(P.montee, 0, 1) + 0.999)) end
    -- deux os voisins sur trois : les grappes couvrent aussi les segments (bras, jambes), pas seulement les articulations
    local i = (k - 1) % nos + 1
    local i2 = min(i + 1, nos)
    local ox, oy, oz = es.ox, es.oy, es.oz
    local px, py, pz = ox[i], oy[i], oz[i]
    local al = es.alea[k]
    -- P.ramper : les grappes glissent le long du membre (insectes qui rampent sur la peau)
    local f = P.ramper and (al[6] + t * P.ramper * (0.6 + al[5])) % 1 or al[6] * 0.6
    -- pousse hors du membre : les grappes centrees sur l'os restaient cachees dans le corps
    local j = P.epaisseur or 9
    local a = al[1] * 2 * pi
    local b = (al[2] - 0.5) * pi
    return px + (ox[i2] - px) * f + cos(a) * cos(b) * j, py + (oy[i2] - py) * f + sin(a) * cos(b) * j, pz + (oz[i2] - pz) * f + sin(b) * j
end

-- ruisselle : des insectes se detachent d'un corps, tombent en s'ecartant, puis remontent s'y poser (cycle par grappe)
function FORMES.ruisselle(es, k, n, t, P)
    if (es.nos or 0) == 0 then return es.cx, es.cy, es.cz end
    local al = es.alea[k]
    local i = floor(al[1] * es.nos) + 1
    local ph = (t * (P.cadence or 0.5) + al[2]) % 1
    local chute = P.chute or 200
    local a = al[3] * 2 * pi
    local ecart = ph * (P.ecart or chute * 0.3)
    return es.ox[i] + cos(a) * ecart, es.oy[i] + sin(a) * ecart, max(es.cz + 4, es.oz[i] - ph * ph * chute)
end

-- disque : galaxie d'insectes a plat (spirale de Fibonacci), rotation differentielle (le centre tourne plus vite),
-- houle lente ; P.rayon, P.rotation, P.houle, P.epaisseur
function FORMES.disque(es, k, n, t, P)
    local R = P.rayon or 600
    local u = sqrt((k - 0.5) / n)
    local r = R * u
    local a = k * 2.399963 + t * (P.rotation or 0.25) * (1.6 - u)
    local al = es.alea[k]
    local houle = (P.houle or 26) * sin(t * 0.9 + u * 6 + a)
    return es.cx + cos(a) * r, es.cy + sin(a) * r, es.cz + houle + (al[4] - 0.5) * (P.epaisseur or 40)
end

-- points : une grappe par point d'une liste fixe (P.points), qui respire sur place
function FORMES.points(es, k, n, t, P)
    local pts = P.points
    if not pts or #pts == 0 then return es.cx, es.cy, es.cz end
    local p = pts[(k - 1) % #pts + 1]
    return p.x, p.y, p.z + 2 * sin(t * 2 + k)
end

-- averse : chute verticale du haut (es.cz + P.haut) au sol (es.cz), en boucle ; cinematique
function FORMES.averse(es, k, n, t, P)
    local al = es.alea[k]
    local R = (P.rayon or 500) * sqrt(al[1])
    local a = al[2] * 2 * pi
    local ph = (t * (P.cadence or 0.6) + al[3]) % 1
    return es.cx + cos(a) * R, es.cy + sin(a) * R, es.cz + (P.haut or 900) * (1 - ph)
end

-- vue : les insectes grouillent devant les yeux de celui qui regarde (la camera du rendu, posee chaque image) ;
-- ils envahissent le champ depuis les bords (P.couverture 0..1), rampent en tournant, quelques-uns frolent l'objectif.
-- P.dmin / P.dmax : distance a l'oeil (jamais sous le plan proche) ; P.champ : demi-angle du champ couvert (deg)
function FORMES.vue(es, k, n, t, P)
    local al = es.alea[k]
    local champ = rad(P.champ or 62)
    local th0 = champ * (1.05 + 0.15 * al[5])                  -- hors champ, au bord
    local th1 = champ * sqrt(al[1]) * 0.95                     -- sa place dans le champ
    local cov = Clamp(P.couverture or 1, 0, 1)
    local th = th0 + (th1 - th0) * Clamp(cov * 1.4 - al[6] * 0.4, 0, 1)
    local ph = al[2] * 2 * pi + t * (0.25 + al[3] * 0.6) * (al[4] > 0.5 and 1 or -1)
    local d = (P.dmin or 10) + ((P.dmax or 40) - (P.dmin or 10)) * al[4] + 2 * sin(t * 3 + k)
    local st, ct = sin(th) * d, cos(th) * d
    local cp, sp = cos(ph), sin(ph)
    local F, R, U = es.vF, es.vR, es.vU
    return es.cx + F.x * ct + (R.x * cp + U.x * sp) * st,
           es.cy + F.y * ct + (R.y * cp + U.y * sp) * st,
           es.cz + F.z * ct + (R.z * cp + U.z * sp) * st
end

ES.FORMES = FORMES

-- ── sources : d'ou sortent les insectes ─────────────────────────────────
-- des troncs et des buissons (props statiques de la map), de l'herbe et du feuillage autour du lanceur ; a defaut,
-- du sol. Quelques traces, une seule fois au lancement.
local trS = {}
local trSo = { output = trS, mask = MASK_SOLID }
function ES.Sources(centre, n, rayon, filtre)
    local pts, sol = {}, {}
    rayon = rayon or 600
    trSo.filter = filtre
    for _ = 1, n * 3 do
        if #pts >= n then break end
        local a = random() * 2 * pi
        local r = rayon * (0.35 + 0.65 * random())
        local h = -30 + random() * 170
        trSo.start = centre + Vector(0, 0, 50)
        trSo.endpos = centre + Vector(cos(a) * r, sin(a) * r, h)
        util.TraceLine(trSo)
        if trS.Hit and not trS.HitSky then
            local veg = trS.HitTexture == "**studio**" or trS.MatType == MAT_FOLIAGE or trS.MatType == MAT_GRASS
            local p = trS.HitPos + trS.HitNormal * 6
            if veg then pts[#pts + 1] = p elseif #sol < n then sol[#sol + 1] = p end
        end
        -- l'herbe au pied : un trace vers le bas a un point au hasard
        trSo.start = centre + Vector(cos(a) * r * 0.8, sin(a) * r * 0.8, 120)
        trSo.endpos = trSo.start - Vector(0, 0, 400)
        util.TraceLine(trSo)
        if trS.Hit and (trS.MatType == MAT_GRASS or trS.MatType == MAT_FOLIAGE or trS.MatType == MAT_DIRT) then
            pts[#pts + 1] = trS.HitPos + trS.HitNormal * 4
        end
    end
    for i = 1, #sol do if #pts >= n then break end pts[#pts + 1] = sol[i] end
    return pts
end

-- ── essaims ──────────────────────────────────────────────────────────────
local actifs = {}
local Essaim = {}
Essaim.__index = Essaim

function Essaim:Forme(nom, P, transition)
    self.forme, self.P, self.tForme = nom, P or {}, CurTime() - self.t0
    self.souple = CurTime() + (transition or 0.6)
    self.echCible = (self.P.echelle or ECHELLE[nom] or 1)
end

function Essaim:Dissiper(duree)
    self.fin = CurTime() + (duree or 1)
    self.dureeFin = duree or 1
end

function ES.Creer(def)
    local n = def.grappes or 30
    local forme = def.forme or "nuage"
    local P = def.params or {}
    local es = setmetatable({
        t0 = CurTime(), pos = def.pos or vector_origin, ancre = def.ancre, cible = def.cible,
        forme = forme, P = P, tForme = 0, souple = 0,
        vitesse = def.vitesse or 1, voile = def.voile or 0.6, echelle = def.echelle or 1, eclats = def.eclats or 0,
        g = {}, alea = {}, n = n, naissance = def.naissance or 0.5,
        cx = 0, cy = 0, cz = 0, bx = 0, by = 0, bz = 0, clair = def.clair,
        nerveux = def.nerveux or 1,
    }, Essaim)
    es.ech = P.echelle or ECHELLE[forme] or 1
    es.echCible = es.ech
    local d = def.depart or es.pos
    local departs = def.departs
    if departs and #departs == 0 then departs = nil end
    for k = 1, n do
        -- plusieurs sources (buissons, arbres, herbe) : chaque grappe part de la sienne
        if departs then d = departs[(k - 1) % #departs + 1] end
        es.alea[k] = { random(), random(), random(), random(), random(), random() }
        -- tout en NOMBRES (position p, vitesse v, angles a, vitesse angulaire w) : la simulation les lit et les ecrit
        -- a chaque image, et chaque composante de Vector/Angle lue ou ecrite est un appel au moteur
        local g = { vx = 0, vy = 0, vz = 0 }
        g.px, g.py, g.pz = d.x + (random() - 0.5) * 10, d.y + (random() - 0.5) * 10, d.z + (random() - 0.5) * 10
        g.ap, g.ay, g.ar = random() * 360, random() * 360, random() * 360
        g.wp, g.wy, g.wr = (random() - 0.5) * 140, (random() - 0.5) * 140, (random() - 0.5) * 140
        g.var, g.ech, g.bat = (k % VARIANTES) + 1, 0.75 + random() * 0.5, random() * BATTEMENTS
        g.saut = CurTime() + random() * 0.4
        es.g[k] = g
    end
    actifs[#actifs + 1] = es
    return es
end

function ES.ToutDissiper() for _, es in ipairs(actifs) do es:Dissiper(0.3) end end

-- centre et cible de la forme courante, lus une fois par image
local function Points(es)
    local P = es.P
    if es.forme == "vue" then
        -- la camera du rendu en cours (ce hook tourne pendant le dessin) : base du regard sans allocation
        local o, a = EyePos(), EyeAngles()
        es.cx, es.cy, es.cz = o.x, o.y, o.z
        es.vF = es.vF or Vector() es.vR = es.vR or Vector() es.vU = es.vU or Vector()
        local p, y, r = rad(a.p), rad(a.y), rad(a.r)
        local cp, sp, cy, sy, cr, sr = cos(p), sin(p), cos(y), sin(y), cos(r), sin(r)
        es.vF.x, es.vF.y, es.vF.z = cp * cy, cp * sy, -sp
        es.vR.x, es.vR.y, es.vR.z = -sr * sp * cy + cr * sy, -sr * sp * sy - cr * cy, -sr * cp
        es.vU.x, es.vU.y, es.vU.z = cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp
        return
    end
    local a = P.ancre or es.ancre
    if isvector(a) then es.cx, es.cy, es.cz = a.x, a.y, a.z
    elseif IsValid(a) then local p = a:GetPos() es.cx, es.cy, es.cz = p.x, p.y, p.z
    else es.cx, es.cy, es.cz = es.pos.x, es.pos.y, es.pos.z end
    local c = P.cible or es.cible
    if isvector(c) then es.bx, es.by, es.bz = c.x, c.y, c.z
    elseif IsValid(c) then local p = c:WorldSpaceCenter() es.bx, es.by, es.bz = p.x, p.y, p.z
    else es.bx, es.by, es.bz = es.cx, es.cy, es.cz + 60 end
    if es.forme == "corps" or es.forme == "ruisselle" then
        local e = P.corps or es.ancre
        if IsValid(e) then LireOs(es, e) else es.nos = 0 end
    end
end

-- ── simulation + rendu ───────────────────────────────────────────────────
local mat = Matrix()
local echV = Vector(1, 1, 1)
local angS = Angle()
local posS = Vector()            -- position de travail (grappes, voile, eclats) : remplie d'un SetUnpacked
local voileCol = Color(14, 16, 12, 0)
local DIST_MAX = 4500 * 4500

local function Avancer(es, dt, t)
    local f = FORMES[es.forme] or FORMES.nuage
    local te = (t - es.t0) * es.vitesse
    local souple = t < es.souple
    local k1 = souple and 9 or 26
    local amort = souple and 3.2 or 7
    es.ech = es.ech + (es.echCible - es.ech) * min(1, dt * 2.5)
    Points(es)
    local cine = CINEMATIQUE[es.forme] and not souple
    for k = 1, es.n do
        local g = es.g[k]
        local x, y, z = f(es, k, es.n, te, es.P)
        local al = es.alea[k]
        x = x + sin(te * 2.1 + al[1] * 9) * 9 * es.ech
        y = y + cos(te * 1.7 + al[2] * 9) * 9 * es.ech
        z = z + sin(te * 2.6 + al[3] * 9) * 7 * es.ech
        if cine then
            -- posee a sa place ; un saut (retour en haut de l'averse) ne laisse aucune trainee
            local dx, dy, dz = x - g.px, y - g.py, z - g.pz
            if dt > 0 and dx * dx + dy * dy + dz * dz < 160 * 160 then
                g.vx, g.vy, g.vz = dx / dt, dy / dt, dz / dt
            else
                g.vx, g.vy, g.vz = 0, 0, 0
            end
            g.px, g.py, g.pz = x, y, z
        else
            local vx, vy, vz = g.vx, g.vy, g.vz
            -- vol d'insecte : par a-coups, un ecart brusque dans une direction au hasard, puis le ressort ramene
            if t >= g.saut and es.nerveux > 0 then
                g.saut = t + 0.12 + al[4] * 0.2 + random() * 0.25
                local f = (70 + random() * 110) * es.nerveux * es.ech
                local a1, a2 = random() * 2 * pi, random() * 2 - 1
                local c2 = sqrt(1 - a2 * a2)
                vx, vy, vz = vx + cos(a1) * c2 * f, vy + sin(a1) * c2 * f, vz + a2 * f * 0.6
            end
            local px, py, pz = g.px, g.py, g.pz
            vx = vx + ((x - px) * k1 - vx * amort) * dt
            vy = vy + ((y - py) * k1 - vy * amort) * dt
            vz = vz + ((z - pz) * k1 - vz * amort) * dt
            g.vx, g.vy, g.vz = vx, vy, vz
            g.px, g.py, g.pz = px + vx * dt, py + vy * dt, pz + vz * dt
        end
        g.ap, g.ay, g.ar = g.ap + g.wp * dt, g.ay + g.wy * dt, g.ar + g.wr * dt
    end
end

local function Vie(es, t)
    local naissance = Clamp((t - es.t0) / es.naissance, 0, 1)
    local fin = es.fin and Clamp((es.fin - t) / es.dureeFin, 0, 1) or 1
    return naissance * fin
end

local function Dessiner(es, t, ex, ey, ez)
    local vie = Vie(es, t)
    if vie <= 0 then return end
    render.SetMaterial(MAT_INSECTE)
    local aplati = APLATI[es.forme] or 1
    -- essaim clair : ses grappes regardent l'objectif (face +X vers la camera)
    local face, fp, fy = es.clair and es.vF
    if face then fp, fy = deg(asin(Clamp(face.z, -1, 1))), deg(atan2(-face.y, -face.x)) end
    local base = es.clair and CLAIRES or 0
    for k = 1, es.n do
        local g = es.g[k]
        local px, py, pz = g.px, g.py, g.pz
        local dx, dy, dz = px - ex, py - ey, pz - ez
        local d2 = dx * dx + dy * dy + dz * dz
        if d2 < DIST_MAX then
            local vx, vy, vz = g.vx, g.vy, g.vz
            local vh = vx * vx + vy * vy
            local vit = sqrt(vh + vz * vz)
            local s = es.echelle * es.ech * g.ech * (1 + 0.12 * sin(t * 4 + k)) * (0.35 + 0.65 * vie)
            -- pres de l'objectif, une grappe se resserre : son rayon reste sous le quart de sa distance (sinon la
            -- camera prise dans une nuee ne voit plus qu'une tache noire)
            s = min(s, sqrt(d2) * (es.clair and 0.01 or 0.006))
            mat:Identity()
            posS:SetUnpacked(px, py, pz)
            mat:SetTranslation(posS)
            if face then
                angS:SetUnpacked(fp, fy, g.ar)
                mat:SetAngles(angS)
                echV:SetUnpacked(s, s, s)
            elseif vit > 40 then
                -- trainee : la grappe s'aligne sur sa vitesse et s'etire
                angS:SetUnpacked(-deg(atan2(vz, sqrt(vh))), deg(atan2(vy, vx)), g.ar)
                mat:SetAngles(angS)
                local etire = min(1 + vit / 260, 3.2)
                local c = s / sqrt(etire)
                echV:SetUnpacked(s * etire, c, c * aplati)
            else
                angS:SetUnpacked(g.ap, g.ay, g.ar)
                mat:SetAngles(angS)
                echV:SetUnpacked(s, s, s * aplati)
            end
            mat:Scale(echV)
            cam.PushModelMatrix(mat, true)
            -- battement d'ailes : la variante de la meme disposition, decalee par grappe
            Grappe(base + g.var + DISPOSITIONS * (floor(t * 22 + g.bat) % BATTEMENTS)):Draw()
            cam.PopModelMatrix()
        end
    end
end

-- voile et eclats bornes eux aussi pres de l'objectif (taille <= distance x borne)
local function Borne(taille, x, y, z, ex, ey, ez, k)
    local dx, dy, dz = x - ex, y - ey, z - ez
    return min(taille, sqrt(dx * dx + dy * dy + dz * dz) * k)
end

local function DessinerEclats(es, t, ex, ey, ez)
    if es.eclats <= 0 then return end
    local vie = Vie(es, t)
    if vie <= 0 then return end
    render.SetMaterial(MAT_ECLAT)
    local taille = 26 * es.echelle * es.ech
    local pas = max(1, floor(1 / es.eclats))
    for k = 1, es.n, pas do
        local g, al = es.g[k], es.alea[k]
        -- chaque eclat s'allume brievement, a son rythme
        local f = sin(t * (5 + al[5] * 7) + al[6] * 40)
        if f > 0.55 then
            eclatCol.a = 255 * (f - 0.55) / 0.45 * vie
            local o = 18 * es.echelle * es.ech
            local x, y, z = g.px + (al[1] - 0.5) * o, g.py + (al[2] - 0.5) * o, g.pz + (al[3] - 0.5) * o
            local s = Borne(taille, x, y, z, ex, ey, ez, 0.15)
            posS:SetUnpacked(x, y, z)
            render.DrawSprite(posS, s, s, eclatCol)
        end
    end
end

local function DessinerVoile(es, t, ex, ey, ez)
    if es.voile <= 0 then return end
    local a = es.voile * Vie(es, t)
    if a <= 0 then return end
    render.SetMaterial(MAT_VOILE)
    voileCol.a = 120 * a
    local taille = 95 * es.echelle * es.ech
    local pas = max(1, floor(es.n / 16))
    for k = 1, es.n, pas do
        local g = es.g[k]
        local s = Borne(taille * g.ech, g.px, g.py, g.pz, ex, ey, ez, 0.6)
        posS:SetUnpacked(g.px, g.py, g.pz)
        render.DrawSprite(posS, s, s, voileCol)
    end
end

-- ── heros : quelques mouches tout pres de l'objectif ─────────────────────
-- Chacune est un sprite de la planche, face a la camera, tete dans le sens de son vol a l'ecran, ailes qui battent
-- (cases f, f+2, f+4, f+6). Vol par a-coups : un point au hasard dans le champ, rejoint vite, puis un autre.
-- Un seul maillage par groupe et par image, aucune allocation (vecteur de travail reutilise).
local groupes = {}
local sommet = Vector()

--- def = { n = 8, duree = 3, taille = 0.9, dmin = 12, dmax = 42, champ = 55 } : des mouches autour de la camera
--- @return table groupe (groupe.fin modifiable)
function ES.Heros(def)
    local n = def.n or 8
    local g = { t0 = CurTime(), fin = CurTime() + (def.duree or 3), taille = def.taille or 0.9, dmin = def.dmin or 12,
        dmax = def.dmax or 42, champ = rad(def.champ or 55), ins = {} }
    local o = EyePos()
    for k = 1, n do
        g.ins[k] = { p = o + VectorRand() * 60, v = Vector(), c = Vector(), suivant = 0, f0 = floor(random() * 8),
            bat = random() * BATTEMENTS, cap = random() * 2 * pi, teinte = 150 + random() * 70 }
    end
    groupes[#groupes + 1] = g
    return g
end

local function Coin(p, ax, ay, sx, sy, u, v, c)
    sommet.x = p.x + ax.x * sx + ay.x * sy
    sommet.y = p.y + ax.y * sx + ay.y * sy
    sommet.z = p.z + ax.z * sx + ay.z * sy
    mesh.Position(sommet)
    mesh.TexCoord(0, u, v)
    mesh.Color(c, c, c, 255)
    mesh.AdvanceVertex()
end

local ax, ay = Vector(), Vector()
local function Heros(t, dt)
    if #groupes == 0 then return end
    local o, ea = EyePos(), EyeAngles()
    local F, R, U = ea:Forward(), ea:Right(), ea:Up()
    render.SetMaterial(MAT_INSECTE)
    for i = #groupes, 1, -1 do
        local g = groupes[i]
        if t >= g.fin + 0.6 then table.remove(groupes, i) else
            -- a la fin, elles s'en vont : les points vises partent loin de l'objectif
            local depart = t > g.fin
            local s0 = g.taille * Clamp((t - g.t0) * 4, 0.2, 1)
            mesh.Begin(MATERIAL_QUADS, #g.ins)
            for _, b in ipairs(g.ins) do
                if t >= b.suivant then
                    b.suivant = t + 0.12 + random() * 0.4
                    local th = g.champ * sqrt(random())
                    local ph = random() * 2 * pi
                    local d = depart and 260 or (g.dmin + (g.dmax - g.dmin) * random())
                    local st = sin(th) * d
                    local cf, cr, cu = cos(th) * d, cos(ph) * st, sin(ph) * st
                    b.c.x = o.x + F.x * cf + R.x * cr + U.x * cu
                    b.c.y = o.y + F.y * cf + R.y * cr + U.y * cu
                    b.c.z = o.z + F.z * cf + R.z * cr + U.z * cu
                end
                -- ressort raide + amorti : elles filent d'un point a l'autre et freinent net
                local p, v, c = b.p, b.v, b.c
                v.x = v.x + ((c.x - p.x) * 60 - v.x * 10) * dt
                v.y = v.y + ((c.y - p.y) * 60 - v.y * 10) * dt
                v.z = v.z + ((c.z - p.z) * 60 - v.z * 10) * dt
                p.x, p.y, p.z = p.x + v.x * dt, p.y + v.y * dt, p.z + v.z * dt
                -- cap a l'ecran : la tete suit la vitesse projetee (lisse), sinon elle garde son cap
                local vr = v.x * R.x + v.y * R.y + v.z * R.z
                local vu = v.x * U.x + v.y * U.y + v.z * U.z
                if vr * vr + vu * vu > 25 then
                    local voulu = atan2(vu, vr)
                    local dc = (voulu - b.cap + pi) % (2 * pi) - pi
                    b.cap = b.cap + dc * min(1, dt * 12)
                end
                local cc, sc = cos(b.cap), sin(b.cap)
                -- ay = vers la tete (bas de la case), ax = cote
                ay.x, ay.y, ay.z = R.x * cc + U.x * sc, R.y * cc + U.y * sc, R.z * cc + U.z * sc
                ax.x, ax.y, ax.z = U.x * cc - R.x * sc, U.y * cc - R.y * sc, U.z * cc - R.z * sc
                local f = (b.f0 + 2 * floor(t * 22 + b.bat)) % 8
                local u0, v0 = (f % 4) * 0.25, floor(f / 4) * 0.5
                local u1, v1 = u0 + 0.25, v0 + 0.5
                Coin(p, ax, ay, -s0, -s0, u0, v0, b.teinte)
                Coin(p, ax, ay, s0, -s0, u1, v0, b.teinte)
                Coin(p, ax, ay, s0, s0, u1, v1, b.teinte)
                Coin(p, ax, ay, -s0, s0, u0, v1, b.teinte)
            end
            mesh.End()
        end
    end
end

local dernier = 0
hook.Add("PostDrawOpaqueRenderables", "ArkAburame_Essaims", function(depth, skybox, ciel3d)
    if #actifs == 0 and #groupes == 0 then return end   -- 19/12/2026 : le vide d'abord, avant l'appel moteur
    if ciel3d or (skybox and render.GetRenderTarget()) or depth then return end
    local t = CurTime()
    local dt = Clamp(t - dernier, 0, 0.05)
    dernier = t
    local eye = EyePos()
    local ex, ey, ez = eye.x, eye.y, eye.z
    for i = #actifs, 1, -1 do
        local es = actifs[i]
        if es.fin and t >= es.fin then
            table.remove(actifs, i)
        else
            Avancer(es, dt, t)
            Dessiner(es, t, ex, ey, ez)
        end
    end
    Heros(t, dt)
end)

hook.Add("PostDrawTranslucentRenderables", "ArkAburame_Voiles", function(depth, skybox)
    if skybox or depth then return end
    if #actifs == 0 then return end
    local t = CurTime()
    local eye = EyePos()
    local ex, ey, ez = eye.x, eye.y, eye.z
    for _, es in ipairs(actifs) do DessinerVoile(es, t, ex, ey, ez) DessinerEclats(es, t, ex, ey, ez) end
end)

