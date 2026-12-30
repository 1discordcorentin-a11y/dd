-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_ark_mindmesh.lua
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

-- ARK_MINDMESH — cerveau procedural (geometrie pure, aucun asset).
--
-- POURQUOI DU PROCEDURAL ET PAS UN MODELE :
--   Il n'existe aucun modele de cerveau dans le depot, dans les dix items
--   workshop, ni dans les VPK du jeu. Importer un .mdl signifiait : modeliser,
--   compiler, republier 3 Go d'item workshop, et attendre que 40 joueurs
--   retelechargent avant que la technique soit jouable. Un maillage construit
--   en Lua arrive avec le code : rien a telecharger, rien a republier, et la
--   forme est parametrable (le panneau d'equilibrage peut faire respirer le
--   cerveau, l'ouvrir en deux, changer sa densite de circonvolutions).
--
-- CE QUE CE FICHIER PRODUIT :
--   Neuf IMesh, regroupes en huit REGIONS anatomiques cliquables, plus une
--   copie grossiere de 816 triangles qui sert UNIQUEMENT au ciblage a la
--   souris (test rayon/triangle, jamais le maillage de rendu).
--
-- COUT : ~8 200 triangles au total, construits UNE fois par session (~150 ms),
-- puis dessines en neuf appels. Rien n'est reconstruit par frame — le mouvement
-- vient de la camera et des matrices, jamais de la geometrie.
--
-- REPERE LOCAL (unites normalisees, ~1.0 = demi-largeur du cerveau) :
--   +Y = avant (front)      -Y = arriere (occiput)
--   +Z = haut (vertex)      -Z = bas (base du crane)
--   +X = droite             -X = gauche
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

-- Table GLOBALE et non locale : un lua_refresh en pleine technique doit
-- retrouver les maillages deja construits, pas en rebatir une seconde serie en
-- laissant fuir la premiere (un IMesh n'est libere que par :Destroy()).
ARK_MINDMESH = ARK_MINDMESH or {}
local M = ARK_MINDMESH

M.Version = 1

-- ───────────────────────────────────────────────────────────────
-- Regions
-- ───────────────────────────────────────────────────────────────
-- L'ordre EST le contrat reseau : le serveur ne transmet qu'un entier sur 4
-- bits. Ne jamais reordonner, seulement ajouter a la fin.
M.REGION_FRONTAL    = 1
M.REGION_HIPPOCAMPE = 2
M.REGION_BROCA      = 3
M.REGION_AMYGDALE   = 4
M.REGION_PARIETAL   = 5
M.REGION_OCCIPITAL  = 6
M.REGION_CERVELET   = 7
M.REGION_TRONC      = 8
M.REGION_COUNT      = 8

-- Metadonnees d'affichage. Le libelle anatomique et le libelle d'effet sont
-- separes : la victime voit l'anatomie, le lanceur voit ce qu'il peut en faire.
-- `presse` distingue les deux familles d'actes : LIRE prend une information et
-- reveille un peu la cible ; PRESSER ne prend rien mais fait ceder sa volonte.
-- L'interface s'en sert pour ne pas les afficher de la meme facon — on doit
-- voir d'un coup d'oeil ce qui renseigne et ce qui coute.
M.Regions = {
    [M.REGION_FRONTAL]    = { nom = "CORTEX FRONTAL",   acte = "LIRE L'IDENTITE",      couleur = { 150,  95, 210 }, presse = false },
    [M.REGION_HIPPOCAMPE] = { nom = "HIPPOCAMPE",       acte = "FOUILLER UN SOUVENIR", couleur = { 255, 175,  70 }, presse = false },
    [M.REGION_BROCA]      = { nom = "AIRE DE BROCA",    acte = "DELIER LA LANGUE",     couleur = {  90, 220, 235 }, presse = true  },
    [M.REGION_AMYGDALE]   = { nom = "AMYGDALE",         acte = "REVEILLER UNE PEUR",   couleur = { 255,  80,  70 }, presse = true  },
    [M.REGION_PARIETAL]   = { nom = "CORTEX PARIETAL",  acte = "LIRE LE CORPS",        couleur = { 210, 110, 190 }, presse = false },
    [M.REGION_OCCIPITAL]  = { nom = "CORTEX OCCIPITAL", acte = "CE QU'IL A SOUS LES YEUX", couleur = { 120, 140, 255 }, presse = false },
    [M.REGION_CERVELET]   = { nom = "CERVELET",         acte = "CE QU'IL SAIT FAIRE",  couleur = { 170, 200, 120 }, presse = false },
    [M.REGION_TRONC]      = { nom = "TRONC CEREBRAL",   acte = "SERRER LA VOLONTE",    couleur = { 255, 235, 140 }, presse = true  },
}

-- ───────────────────────────────────────────────────────────────
-- Bruit
-- ───────────────────────────────────────────────────────────────
-- Hachage sinusoidal plutot que bit.* : les operateurs binaires de Lua
-- travaillent sur 32 bits, et les constantes de hachage classiques debordent en
-- flottant des la premiere multiplication — le "bruit" devient alors periodique
-- et les circonvolutions dessinent une grille. Le sinus, lui, tient en double.
local floor, abs, sin, cos, sqrt, max, min = math.floor, math.abs, math.sin, math.cos, math.sqrt, math.max, math.min

local function hash3(x, y, z)
    local s = sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453
    return s - floor(s)
end

-- Bruit de valeur trilineaire, lisse en smoothstep sur les trois axes.
local function vnoise(x, y, z)
    local ix, iy, iz = floor(x), floor(y), floor(z)
    local fx, fy, fz = x - ix, y - iy, z - iz

    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    fz = fz * fz * (3 - 2 * fz)

    local c000 = hash3(ix,     iy,     iz)
    local c100 = hash3(ix + 1, iy,     iz)
    local c010 = hash3(ix,     iy + 1, iz)
    local c110 = hash3(ix + 1, iy + 1, iz)
    local c001 = hash3(ix,     iy,     iz + 1)
    local c101 = hash3(ix + 1, iy,     iz + 1)
    local c011 = hash3(ix,     iy + 1, iz + 1)
    local c111 = hash3(ix + 1, iy + 1, iz + 1)

    local x00 = c000 + (c100 - c000) * fx
    local x10 = c010 + (c110 - c010) * fx
    local x01 = c001 + (c101 - c001) * fx
    local x11 = c011 + (c111 - c011) * fx

    local y0 = x00 + (x10 - x00) * fy
    local y1 = x01 + (x11 - x01) * fy

    return y0 + (y1 - y0) * fz
end

-- Bruit "ridged" : c'est lui qui donne des SILLONS et non des bosses. Un fbm
-- classique produit une surface grumeleuse ; le repliement `1 - |n|` cree des
-- cretes nettes separees par des vallees etroites, exactement la lecture d'un
-- cortex.
local function ridged(x, y, z, oct, lac, gain)
    local amp, freq, sum, norm = 1, 1, 0, 0
    for _ = 1, oct do
        local n = vnoise(x * freq, y * freq, z * freq) * 2 - 1
        n = 1 - abs(n)
        n = n * n
        sum  = sum + n * amp
        norm = norm + amp
        amp  = amp * gain
        freq = freq * lac
    end
    return sum / norm
end

-- ───────────────────────────────────────────────────────────────
-- Icosphere
-- ───────────────────────────────────────────────────────────────
-- Base icosaedrique et non UV-sphere : une UV-sphere concentre ses sommets aux
-- poles, ce qui ferait des circonvolutions serrees au sommet du crane et
-- etirees sur les cotes. L'icosphere repartit uniformement.
local function BuildIcoSphere(subdiv)
    local t = (1 + sqrt(5)) / 2

    local verts = {
        Vector(-1,  t, 0), Vector( 1,  t, 0), Vector(-1, -t, 0), Vector( 1, -t, 0),
        Vector( 0, -1,  t), Vector( 0,  1,  t), Vector( 0, -1, -t), Vector( 0,  1, -t),
        Vector( t,  0, -1), Vector( t,  0,  1), Vector(-t,  0, -1), Vector(-t,  0,  1),
    }
    for i = 1, #verts do verts[i]:Normalize() end

    local faces = {
        {1,12,6},  {1,6,2},   {1,2,8},   {1,8,11},  {1,11,12},
        {2,6,10},  {6,12,5},  {12,11,3}, {11,8,7},  {8,2,9},
        {4,10,5},  {4,5,3},   {4,3,7},   {4,7,9},   {4,9,10},
        {5,10,6},  {3,5,12},  {7,3,11},  {9,7,8},   {10,9,2},
    }

    -- Cache d'aretes : sans lui chaque subdivision duplique les sommets
    -- partages, les normales lissees n'ont plus de voisins communs et la
    -- surface part en facettes.
    for _ = 1, subdiv do
        local mid, newFaces = {}, {}

        local function Middle(a, b)
            local key = (a < b) and (a * 100000 + b) or (b * 100000 + a)
            local m = mid[key]
            if m then return m end

            local va, vb = verts[a], verts[b]
            local v = Vector(va.x + vb.x, va.y + vb.y, va.z + vb.z)
            v:Normalize()
            verts[#verts + 1] = v
            mid[key] = #verts
            return #verts
        end

        for i = 1, #faces do
            local f = faces[i]
            local a, b, c = f[1], f[2], f[3]
            local ab, bc, ca = Middle(a, b), Middle(b, c), Middle(c, a)
            newFaces[#newFaces + 1] = { a,  ab, ca }
            newFaces[#newFaces + 1] = { b,  bc, ab }
            newFaces[#newFaces + 1] = { c,  ca, bc }
            newFaces[#newFaces + 1] = { ab, bc, ca }
        end

        faces = newFaces
    end

    return verts, faces
end

-- ───────────────────────────────────────────────────────────────
-- Deformation : sphere -> cerebrum
-- ───────────────────────────────────────────────────────────────
-- Chaque etape correspond a un trait anatomique reel. Sans elles on obtient une
-- balle rugueuse ; l'oeil reconnait un cerveau a sa silhouette (allonge, front
-- etroit, lobes temporaux debordants, base plate) bien avant de voir ses plis.
local function DeformCerebrum(p, foldScale, foldDepth)
    local x, y, z = p.x, p.y, p.z

    -- 1. Ellipsoide de base : plus long que large, plus large que haut.
    x = x * 0.80
    y = y * 1.12
    z = z * 0.80

    -- 2. Pole frontal : se resserre et plonge (lobes orbitaires).
    if y > 0 then
        local k = y * y
        x = x * (1 - 0.20 * k)
        z = z * (1 - 0.12 * k)
    else
        -- 3. Pole occipital : legerement pointu vers l'arriere.
        y = y * (1 + 0.07 * y * y)
    end

    -- 4. Lobes temporaux : renflement lateral bas et anterieur. C'est ce qui
    --    donne au cerveau sa forme "en gant de boxe" vu de face.
    local zt = (z + 0.34) / 0.46
    local yt = (y - 0.12) / 0.90
    local t  = max(0, 1 - zt * zt) * max(0, 1 - yt * yt)
    x = x * (1 + 0.26 * t)
    z = z - 0.07 * t

    -- 5. Base aplatie : le cerveau repose sur le plancher cranien, il n'est
    --    jamais spherique en dessous.
    if z < -0.26 then z = -0.26 + (z + 0.26) * 0.52 end

    -- Direction de deplacement des plis : la normale approchee de la surface.
    local nrm = Vector(x, y, z)
    local len = nrm:Length()
    if len > 0.0001 then nrm:Mul(1 / len) end

    -- 6. Circonvolutions.
    local sulcus = ridged(x * foldScale, y * foldScale, z * foldScale, 3, 2.05, 0.52)
    -- `sulcus` vaut ~1 sur une crete, ~0 au fond d'un sillon. On enfonce donc
    -- la surface la ou il est faible.
    local d = (1 - sulcus) * foldDepth

    -- 7. Scissure interhemispherique : le sillon median, profond, qui separe
    --    les deux hemispheres. Bande gaussienne etroite autour de x = 0,
    --    presente en haut et absente sous le corps calleux.
    local band  = math.exp(-(x * x) / 0.0055)
    local haut  = math.Clamp((z + 0.05) / 0.55, 0, 1)
    local fiss  = band * haut * 0.17

    local pull = d + fiss

    return Vector(x - nrm.x * pull, y - nrm.y * pull, z - nrm.z * pull), math.Clamp(d / max(foldDepth, 0.0001), 0, 1) + band * haut
end

-- Classification anatomique, faite sur la direction d'ORIGINE (avant plis) :
-- appliquee apres deformation, un sommet enfonce dans un sillon pourrait
-- basculer dans la region voisine et trouer le maillage.
local function ClassifyCerebrum(p)
    if p.y > 0.34 then return M.REGION_FRONTAL end
    if p.y < -0.42 then return M.REGION_OCCIPITAL end
    if p.z > 0.08  then return M.REGION_PARIETAL end
    return M.REGION_HIPPOCAMPE   -- lobe temporal : la surface qui coiffe l'hippocampe
end

-- ───────────────────────────────────────────────────────────────
-- Emission d'un IMesh
-- ───────────────────────────────────────────────────────────────
-- Lumiere BAKEE dans la couleur des sommets. Le materiau de rendu est
-- `render.SetColorMaterial()` (UnlitGeneric + $vertexcolor) : il n'y a aucune
-- lumiere dans un espace mental, donc aucune raison de payer un
-- VertexLitGeneric qui irait chercher des lightmaps inexistantes. Le cerveau ne
-- tourne pas — c'est la camera qui orbite — donc un eclairage fige reste
-- coherent sous tous les angles.
local KEY_LIGHT  = Vector( 0.42, -0.55,  0.72)
local FILL_LIGHT = Vector(-0.60,  0.35, -0.20)
KEY_LIGHT:Normalize()
FILL_LIGHT:Normalize()

local function ShadeVertex(nx, ny, nz, cavity, baseR, baseG, baseB)
    local key  = max(0, nx * KEY_LIGHT.x  + ny * KEY_LIGHT.y  + nz * KEY_LIGHT.z)
    local fill = max(0, nx * FILL_LIGHT.x + ny * FILL_LIGHT.y + nz * FILL_LIGHT.z)

    -- Occlusion de cavite : le fond d'un sillon voit moins de ciel. C'est ce
    -- terme, et pas la geometrie, qui fait "lire" les plis a distance.
    local ao = 1 - math.Clamp(cavity, 0, 1) * 0.78

    local l = (0.22 + 0.68 * key + 0.22 * fill) * ao

    return math.Clamp(baseR * l, 0, 255),
           math.Clamp(baseG * l, 0, 255),
           math.Clamp(baseB * l, 0, 255)
end

-- Construit un IMesh depuis une soupe de triangles indexes.
--   verts   : liste de { pos = Vector, nrm = Vector, cav = number }
--   tris    : liste de { i1, i2, i3 }
-- Les sommets sont emis a plat (pas d'index buffer) : mesh.Begin n'en propose
-- pas, et 3 sommets par triangle reste derisoire a cette echelle.
local function EmitMesh(verts, tris, col)
    if #tris == 0 then return nil end

    local imesh = Mesh()
    local r, g, b = col[1], col[2], col[3]

    mesh.Begin(imesh, MATERIAL_TRIANGLES, #tris)
    for i = 1, #tris do
        local tri = tris[i]
        for k = 1, 3 do
            local v = verts[tri[k]]
            local p, n = v.pos, v.nrm
            local cr, cg, cb = ShadeVertex(n.x, n.y, n.z, v.cav, r, g, b)

            mesh.Position(p)
            mesh.Normal(n)
            mesh.TexCoord(0, v.u or 0, v.v or 0)
            mesh.Color(cr, cg, cb, 255)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()

    return imesh
end

-- Normales lissees : moyenne des normales de face ponderee par l'aire (le
-- produit vectoriel non normalise porte deja l'aire, on l'accumule tel quel).
local function SmoothNormals(verts, tris)
    for i = 1, #verts do
        verts[i].nrm = Vector(0, 0, 0)
    end

    for i = 1, #tris do
        local tri = tris[i]
        local a, b, c = verts[tri[1]].pos, verts[tri[2]].pos, verts[tri[3]].pos
        local n = Vector(b.x - a.x, b.y - a.y, b.z - a.z):Cross(Vector(c.x - a.x, c.y - a.y, c.z - a.z))
        verts[tri[1]].nrm:Add(n)
        verts[tri[2]].nrm:Add(n)
        verts[tri[3]].nrm:Add(n)
    end

    for i = 1, #verts do
        local n = verts[i].nrm
        if n:LengthSqr() < 1e-12 then
            n:Set(verts[i].pos)
        end
        n:Normalize()
    end
end

-- Sphere englobante d'un lot de sommets : c'est TOUT ce dont le ciblage a la
-- souris a besoin. Un test rayon/triangle par frame sur 8 000 triangles serait
-- absurde pour designer huit zones grosses comme le poing.
local function BoundsOf(verts, idxSet)
    local cx, cy, cz, n = 0, 0, 0, 0
    for i in pairs(idxSet) do
        local p = verts[i].pos
        cx, cy, cz, n = cx + p.x, cy + p.y, cz + p.z, n + 1
    end
    if n == 0 then return Vector(0, 0, 0), 0.1 end

    local c = Vector(cx / n, cy / n, cz / n)
    local r2 = 0
    for i in pairs(idxSet) do
        local d = verts[i].pos:DistToSqr(c)
        if d > r2 then r2 = d end
    end
    return c, sqrt(r2)
end

-- ───────────────────────────────────────────────────────────────
-- Sous-structures profondes
-- ───────────────────────────────────────────────────────────────
-- Tube generalise le long d'un chemin parametre. Sert a l'hippocampe (arc
-- recourbe) et au tronc cerebral (cone tronque). Le repere de Frenet est
-- reconstruit par une "up" de reference stable plutot que par la normale
-- geometrique : sur un arc plan, la normale de Frenet bascule brutalement au
-- point d'inflexion et le tube se vrille.
local function BuildTube(pathFn, radiusFn, rings, seg, verts, tris, cavFn)
    local base = #verts
    local UP = Vector(0, 0, 1)

    for i = 0, rings do
        local t  = i / rings
        local c = pathFn(t)

        -- Difference AVANT sur tout le parcours, ARRIERE sur le dernier
        -- anneau. A t = 1, `pathFn(min(1, t + 0.01))` rendait exactement le
        -- meme point : la tangente tombait a zero, le repli (0,1,0) prenait la
        -- main et le dernier bandeau du tronc et des hippocampes se vrillait
        -- d'un demi-tour.
        local dir
        if t < 1 then
            local c2 = pathFn(min(1, t + 0.01))
            dir = Vector(c2.x - c.x, c2.y - c.y, c2.z - c.z)
        else
            local c0 = pathFn(t - 0.01)
            dir = Vector(c.x - c0.x, c.y - c0.y, c.z - c0.z)
        end
        if dir:LengthSqr() < 1e-9 then dir:Set(Vector(0, 1, 0)) end
        dir:Normalize()

        local right = dir:Cross(UP)
        if right:LengthSqr() < 1e-6 then right = dir:Cross(Vector(0, 1, 0)) end
        right:Normalize()
        local up = right:Cross(dir)
        up:Normalize()

        local rad = radiusFn(t)

        for s = 0, seg - 1 do
            local a  = (s / seg) * math.pi * 2
            local ca, sa = cos(a), sin(a)
            local p = Vector(
                c.x + (right.x * ca + up.x * sa) * rad,
                c.y + (right.y * ca + up.y * sa) * rad,
                c.z + (right.z * ca + up.z * sa) * rad
            )
            verts[#verts + 1] = { pos = p, cav = cavFn and cavFn(t, a) or 0, u = s / seg, v = t }
        end
    end

    for i = 0, rings - 1 do
        for s = 0, seg - 1 do
            local s2 = (s + 1) % seg
            local a = base + i * seg + s + 1
            local b = base + i * seg + s2 + 1
            local c = base + (i + 1) * seg + s2 + 1
            local d = base + (i + 1) * seg + s + 1
            tris[#tris + 1] = { a, b, c }
            tris[#tris + 1] = { a, c, d }
        end
    end
end

-- Ellipsoide bruite. Sert a l'amygdale (lisse) et au cervelet (strie).
local function BuildBlob(center, scale, subdiv, amp, freq, striate, verts, tris)
    local sv, sf = BuildIcoSphere(subdiv)
    local base = #verts

    for i = 1, #sv do
        local p = sv[i]
        local n = vnoise(p.x * freq + 11.3, p.y * freq + 4.7, p.z * freq + 19.1) - 0.5
        -- Striation : le cervelet est fait de lamelles horizontales fines,
        -- pas de bosses. Une modulation sinusoidale sur Z le rend
        -- immediatement identifiable a cote du cortex.
        local st = striate and (sin(p.z * striate) * 0.5) or 0
        local k  = 1 + n * amp + st * amp

        local q = Vector(
            center.x + p.x * scale.x * k,
            center.y + p.y * scale.y * k,
            center.z + p.z * scale.z * k
        )
        verts[#verts + 1] = { pos = q, cav = math.Clamp(0.5 - (n + st), 0, 1) }
    end

    for i = 1, #sf do
        local f = sf[i]
        tris[#tris + 1] = { base + f[1], base + f[2], base + f[3] }
    end
end

-- ───────────────────────────────────────────────────────────────
-- Construction complete
-- ───────────────────────────────────────────────────────────────
-- Densite des plis : exposee pour que le rendu puisse etre allege sans toucher
-- au code (une machine modeste peut tomber a subdiv 3).
M.Subdiv    = 4       -- 4 => 5120 triangles de cortex
M.FoldScale = 7.2
M.FoldDepth = 0.052

-- Cache des maillages. Stocke SUR LA TABLE GLOBALE et non dans un local de
-- chunk : un lua_refresh recree le chunk, l'ancien local devient inaccessible,
-- et ses IMesh ne peuvent plus etre detruits — ils fuient en memoire video et
-- les 150 ms de construction sont repayees a chaque re-inclusion. C'etait
-- exactement ce que l'entete de ce fichier promettait d'eviter.
M._built = M._built or nil

local COL_CORTEX     = { 196, 132, 176 }
local COL_TEMPORAL   = { 186, 120, 168 }
local COL_CERVELET   = { 158,  98, 150 }
local COL_TRONC      = { 214, 176, 176 }
local COL_HIPPOCAMPE = { 255, 186, 104 }
local COL_AMYGDALE   = { 255, 104,  92 }
local COL_BROCA      = { 120, 236, 246 }

-- Aire de Broca : gyrus frontal inferieur GAUCHE. La position doit etre POSEE
-- SUR le cortex, pas dedans.
--
-- La premiere version la placait a 0.82 du centre alors que la surface deformee
-- est a 0.916 dans cette direction : la pastille etait entierement enfouie, le
-- cortex la precedait toujours sur le rayon, et l'acte le plus utile en RP —
-- delier une langue — etait quasiment impossible a designer (3 positions de
-- reticule sur 6 724 testees). Le centre ci-dessous est le point de surface
-- decale d'un demi-rayon vers l'exterieur : la pastille affleure, on la voit et
-- on la touche. C'est aussi la verite anatomique.
local BROCA_CENTRE = Vector(-0.645, 0.718, -0.167)

local function BuildAll()
    local t0 = SysTime()

    local regions = {}
    local function NewRegion(id)
        regions[id] = regions[id] or { id = id, meshes = {}, center = Vector(), radius = 0.1 }
        return regions[id]
    end

    -- ── Cortex ────────────────────────────────────────────────
    local sphereVerts, sphereFaces = BuildIcoSphere(M.Subdiv)

    local cVerts, cRegionOfVert = {}, {}
    for i = 1, #sphereVerts do
        local p = sphereVerts[i]
        local pos, cav = DeformCerebrum(p, M.FoldScale, M.FoldDepth)
        cVerts[i] = { pos = pos, cav = cav }
        cRegionOfVert[i] = ClassifyCerebrum(p)
    end

    SmoothNormals(cVerts, sphereFaces)

    -- Un triangle appartient a la region majoritaire de ses sommets. La
    -- frontiere reste donc etanche : chaque triangle est emis une fois et une
    -- seule, aucun trou entre deux lobes.
    local perRegionTris, perRegionIdx = {}, {}
    for i = 1, #sphereFaces do
        local f = sphereFaces[i]
        local r1, r2, r3 = cRegionOfVert[f[1]], cRegionOfVert[f[2]], cRegionOfVert[f[3]]
        local r = r1
        if r2 == r3 and r2 ~= r1 then r = r2 end

        perRegionTris[r] = perRegionTris[r] or {}
        perRegionIdx[r]  = perRegionIdx[r]  or {}
        perRegionTris[r][#perRegionTris[r] + 1] = f
        perRegionIdx[r][f[1]] = true
        perRegionIdx[r][f[2]] = true
        perRegionIdx[r][f[3]] = true
    end

    local cortexCols = {
        [M.REGION_FRONTAL]    = COL_CORTEX,
        [M.REGION_PARIETAL]   = COL_CORTEX,
        [M.REGION_OCCIPITAL]  = COL_CORTEX,
        [M.REGION_HIPPOCAMPE] = COL_TEMPORAL,
    }

    for id, tris in pairs(perRegionTris) do
        local reg = NewRegion(id)
        local im  = EmitMesh(cVerts, tris, cortexCols[id] or COL_CORTEX)
        if im then reg.meshes[#reg.meshes + 1] = im end
        reg.center, reg.radius = BoundsOf(cVerts, perRegionIdx[id])
    end

    -- ── Cervelet ──────────────────────────────────────────────
    -- Deux hemispheres accoles sous l'occiput, lamelles horizontales.
    do
        local v, t = {}, {}
        BuildBlob(Vector( 0.20, -0.72, -0.42), Vector(0.30, 0.30, 0.20), 3, 0.16, 5.5, 26, v, t)
        BuildBlob(Vector(-0.20, -0.72, -0.42), Vector(0.30, 0.30, 0.20), 3, 0.16, 5.5, 26, v, t)
        SmoothNormals(v, t)

        local reg = NewRegion(M.REGION_CERVELET)
        local im  = EmitMesh(v, t, COL_CERVELET)
        if im then reg.meshes[#reg.meshes + 1] = im end

        local set = {}
        for i = 1, #v do set[i] = true end
        reg.center, reg.radius = BoundsOf(v, set)
    end

    -- ── Tronc cerebral ────────────────────────────────────────
    -- Descend du centre vers le bas-arriere, en s'affinant : mesencephale,
    -- protuberance, bulbe.
    do
        local v, t = {}, {}
        BuildTube(
            function(s)
                return Vector(0, -0.18 - s * 0.30, -0.26 - s * 0.72)
            end,
            function(s)
                -- Renflement de la protuberance au tiers du parcours.
                return 0.135 - s * 0.055 + math.exp(-((s - 0.30) ^ 2) / 0.02) * 0.035
            end,
            14, 18, v, t,
            function(_, a) return (sin(a * 3) * 0.5 + 0.5) * 0.25 end
        )
        SmoothNormals(v, t)

        local reg = NewRegion(M.REGION_TRONC)
        local im  = EmitMesh(v, t, COL_TRONC)
        if im then reg.meshes[#reg.meshes + 1] = im end

        local set = {}
        for i = 1, #v do set[i] = true end
        reg.center, reg.radius = BoundsOf(v, set)
    end

    -- ── Hippocampes ───────────────────────────────────────────
    -- Arc recourbe niche dans chaque lobe temporal : "l'hippocampe" doit son
    -- nom a sa forme d'hippocampe, c'est ce que l'arc reproduit.
    do
        local v, t = {}, {}
        for _, side in ipairs({ 1, -1 }) do
            BuildTube(
                function(s)
                    local a = -0.9 + s * 2.5
                    return Vector(
                        side * (0.40 + 0.06 * sin(s * 3.1)),
                        0.30 - s * 0.85,
                        -0.30 - 0.16 * sin(a)
                    )
                end,
                function(s) return 0.070 + 0.030 * sin(s * math.pi) end,
                16, 14, v, t,
                function(s) return (sin(s * 22) * 0.5 + 0.5) * 0.3 end
            )
        end
        SmoothNormals(v, t)

        -- L'hippocampe partage sa region avec le lobe temporal qui le coiffe :
        -- cliquer le lobe, c'est viser la memoire. Deux maillages, une region.
        local reg = NewRegion(M.REGION_HIPPOCAMPE)
        local im  = EmitMesh(v, t, COL_HIPPOCAMPE)
        if im then reg.deepMesh = im end
    end

    -- ── Amygdales ─────────────────────────────────────────────
    do
        local v, t = {}, {}
        BuildBlob(Vector( 0.42,  0.26, -0.34), Vector(0.105, 0.115, 0.095), 2, 0.14, 7.0, nil, v, t)
        BuildBlob(Vector(-0.42,  0.26, -0.34), Vector(0.105, 0.115, 0.095), 2, 0.14, 7.0, nil, v, t)
        SmoothNormals(v, t)

        local reg = NewRegion(M.REGION_AMYGDALE)
        local im  = EmitMesh(v, t, COL_AMYGDALE)
        if im then reg.meshes[#reg.meshes + 1] = im end

        local set = {}
        for i = 1, #v do set[i] = true end
        reg.center, reg.radius = BoundsOf(v, set)
        -- L'amygdale est minuscule : sans marge de ciblage elle serait
        -- injouable a la souris. On elargit la sphere de selection SANS
        -- toucher a la geometrie.
        reg.radius = reg.radius * 2.1
    end

    -- ── Aire de Broca ─────────────────────────────────────────
    -- Pastille sur le gyrus frontal inferieur GAUCHE (hemisphere dominant chez
    -- la grande majorite). Purement un marqueur : elle se pose SUR le cortex.
    do
        local v, t = {}, {}
        BuildBlob(BROCA_CENTRE, Vector(0.135, 0.115, 0.115), 2, 0.10, 9.0, nil, v, t)
        SmoothNormals(v, t)

        local reg = NewRegion(M.REGION_BROCA)
        local im  = EmitMesh(v, t, COL_BROCA)
        if im then reg.meshes[#reg.meshes + 1] = im end

        local set = {}
        for i = 1, #v do set[i] = true end
        reg.center, reg.radius = BoundsOf(v, set)
        reg.radius = reg.radius * 1.8
    end

    -- ── Reseau synaptique ─────────────────────────────────────
    -- Points de surface preleves sur le cortex, utilises par le rendu pour
    -- faire courir des impulsions. Echantillonnage regulier plutot
    -- qu'aleatoire : une impulsion doit pouvoir sauter de proche en proche.
    local nodes = {}
    do
        local step = math.max(1, floor(#cVerts / 220))
        for i = 1, #cVerts, step do
            local v = cVerts[i]
            -- On garde les cretes, pas les fonds de sillon : une lumiere au
            -- fond d'un pli ne se voit pas.
            if v.cav < 0.45 then
                nodes[#nodes + 1] = { pos = v.pos, nrm = v.nrm, region = cRegionOfVert[i] }
            end
        end
    end

    -- Aretes du reseau : chaque noeud relie a ses 2 plus proches voisins. O(n²)
    -- sur 220 noeuds = 48 000 comparaisons, une fois. Rien par frame.
    local edges = {}
    for i = 1, #nodes do
        local best1, best2, d1, d2 = nil, nil, math.huge, math.huge
        for j = 1, #nodes do
            if i ~= j then
                local d = nodes[i].pos:DistToSqr(nodes[j].pos)
                if d < d1 then best2, d2, best1, d1 = best1, d1, j, d
                elseif d < d2 then best2, d2 = j, d end
            end
        end
        if best1 then edges[#edges + 1] = { i, best1 } end
        if best2 then edges[#edges + 1] = { i, best2 } end
    end

    -- ── Geometrie de ciblage ──────────────────────────────────
    -- Une COPIE GROSSIERE du cerveau, a plat, en nombres purs.
    --
    -- La version precedente ciblait par sphere englobante, une par region. Ca
    -- ne marchait pas, et pas qu'un peu : les deux amygdales partageaient une
    -- seule sphere dont le centre tombait entre elles — dans le vide — avec le
    -- plus grand rayon de la scene ; et le classement par distance d'ENTREE
    -- faisait toujours gagner la grosse sphere du cortex, donc l'aire de Broca
    -- et le tronc cerebral etaient litteralement impossibles a designer.
    --
    -- Un vrai test rayon/triangle regle les deux d'un coup : c'est la SURFACE
    -- vue qui est touchee, exactement la ou le joueur la voit. 816 triangles
    -- au lieu de 8 200 (assez pour la precision du geste, pas pour le rendu),
    -- et le survol n'est reevalue qu'a 25 Hz cote appelant.
    local pick, pn = {}, 0

    local function PickTri(region, a, b, c)
        pick[pn + 1] = region
        pick[pn + 2], pick[pn + 3], pick[pn + 4]  = a.x, a.y, a.z
        pick[pn + 5], pick[pn + 6], pick[pn + 7]  = b.x, b.y, b.z
        pick[pn + 8], pick[pn + 9], pick[pn + 10] = c.x, c.y, c.z
        pn = pn + 10
    end

    local function PickFrom(verts, tris, region)
        for i = 1, #tris do
            local t = tris[i]
            PickTri(region, verts[t[1]].pos, verts[t[2]].pos, verts[t[3]].pos)
        end
    end

    do
        -- Cortex : meme deformation, meme classification, subdiv 2.
        local pv, pf = BuildIcoSphere(2)
        local dv = {}
        for i = 1, #pv do
            local q = DeformCerebrum(pv[i], M.FoldScale, M.FoldDepth)
            dv[i] = { pos = q }
        end
        for i = 1, #pf do
            local f = pf[i]
            local r1, r2, r3 = ClassifyCerebrum(pv[f[1]]), ClassifyCerebrum(pv[f[2]]), ClassifyCerebrum(pv[f[3]])
            local r = r1
            if r2 == r3 and r2 ~= r1 then r = r2 end
            PickTri(r, dv[f[1]].pos, dv[f[2]].pos, dv[f[3]].pos)
        end

        local v, t = {}, {}
        BuildBlob(Vector( 0.20, -0.72, -0.42), Vector(0.30, 0.30, 0.20), 1, 0.16, 5.5, 26, v, t)
        BuildBlob(Vector(-0.20, -0.72, -0.42), Vector(0.30, 0.30, 0.20), 1, 0.16, 5.5, 26, v, t)
        PickFrom(v, t, M.REGION_CERVELET)

        v, t = {}, {}
        BuildTube(
            function(sT) return Vector(0, -0.18 - sT * 0.30, -0.26 - sT * 0.72) end,
            function(sT) return 0.135 - sT * 0.055 + math.exp(-((sT - 0.30) ^ 2) / 0.02) * 0.035 end,
            6, 8, v, t)
        PickFrom(v, t, M.REGION_TRONC)

        -- Amygdales : DEUX volumes distincts, et c'est tout l'interet du test
        -- par triangle — chacune se vise a sa vraie place.
        v, t = {}, {}
        BuildBlob(Vector( 0.42, 0.26, -0.34), Vector(0.105, 0.115, 0.095), 1, 0.14, 7.0, nil, v, t)
        BuildBlob(Vector(-0.42, 0.26, -0.34), Vector(0.105, 0.115, 0.095), 1, 0.14, 7.0, nil, v, t)
        PickFrom(v, t, M.REGION_AMYGDALE)

        v, t = {}, {}
        BuildBlob(BROCA_CENTRE, Vector(0.135, 0.115, 0.115), 1, 0.10, 9.0, nil, v, t)
        PickFrom(v, t, M.REGION_BROCA)
    end

    pick.n = pn

    M._built = {
        regions   = regions,
        nodes     = nodes,
        edges     = edges,
        pick      = pick,
        buildTime = SysTime() - t0,
    }

    return M._built
end

-- Acces public. Construction paresseuse : le cout n'est paye que par un joueur
-- qui entre reellement dans un espace mental.
function M.Get()
    if M._built then return M._built end
    return BuildAll()
end

-- Pre-chauffage : appele des l'annonce de la technique, pour que les ~150 ms de
-- construction soient consommees PENDANT la cinematique d'approche et non au
-- moment ou la scene doit s'afficher.
function M.Prewarm()
    if M._built then return end
    M.Get()
end

function M.IsBuilt()
    return M._built ~= nil
end

-- Liberation explicite. Un IMesh n'est PAS ramasse par le GC de Lua : sans
-- Destroy, un rechargement a chaud repete finit par saturer la memoire video.
function M.Free()
    if not M._built then return end
    for _, reg in pairs(M._built.regions) do
        for _, im in ipairs(reg.meshes) do
            if im and im.Destroy then im:Destroy() end
        end
        if reg.deepMesh and reg.deepMesh.Destroy then reg.deepMesh:Destroy() end
    end
    M._built = nil
end

hook.Add("ShutDown", "ARK_MindMesh_Free", function() M.Free() end)

-- ───────────────────────────────────────────────────────────────
-- Ciblage
-- ───────────────────────────────────────────────────────────────
-- Rayon contre la geometrie de ciblage (Moller-Trumbore, tout en scalaires :
-- aucune allocation, la fonction tourne 816 fois par evaluation).
--
-- `origin` et `dir` sont dans le repere LOCAL du cerveau : c'est l'appelant qui
-- y ramene le rayon ecran, ce qui evite d'inverser une matrice ici.
--
-- L'amygdale est le SEUL volume entierement enfoui. On la laisse donc gagner
-- meme quand du cortex la precede : elle est dessinee en lueur a travers le
-- tissu, il faut pouvoir la designer la ou on la voit. Toutes les autres
-- regions ont une surface exposee et se departagent au plus proche, ce qui est
-- le comportement attendu de n'importe quel curseur.
local PERCE = { [4] = true }   -- M.REGION_AMYGDALE

local EPS = 1e-7

function M.Pick(origin, dir)
    local data = M._built
    if not data or not data.pick then return nil end

    local pick = data.pick
    local ox, oy, oz = origin.x, origin.y, origin.z
    local dx, dy, dz = dir.x, dir.y, dir.z

    local bestId,  bestT  = nil, math.huge
    local perceId, perceT = nil, math.huge

    for i = 1, pick.n, 10 do
        local ax, ay, az = pick[i + 1], pick[i + 2], pick[i + 3]

        local e1x, e1y, e1z = pick[i + 4] - ax, pick[i + 5] - ay, pick[i + 6] - az
        local e2x, e2y, e2z = pick[i + 7] - ax, pick[i + 8] - ay, pick[i + 9] - az

        local px = dy * e2z - dz * e2y
        local py = dz * e2x - dx * e2z
        local pz = dx * e2y - dy * e2x

        local det = e1x * px + e1y * py + e1z * pz
        -- Pas de rejet des faces arriere : on veut aussi toucher un volume
        -- dont on ne voit que l'interieur (camera passee dedans).
        if det < -EPS or det > EPS then
            local inv = 1 / det
            local tx, ty, tz = ox - ax, oy - ay, oz - az

            local u = (tx * px + ty * py + tz * pz) * inv
            if u >= 0 and u <= 1 then
                local qx = ty * e1z - tz * e1y
                local qy = tz * e1x - tx * e1z
                local qz = tx * e1y - ty * e1x

                local v = (dx * qx + dy * qy + dz * qz) * inv
                if v >= 0 and u + v <= 1 then
                    local t = (e2x * qx + e2y * qy + e2z * qz) * inv
                    if t > EPS then
                        local r = pick[i]
                        if PERCE[r] then
                            if t < perceT then perceT, perceId = t, r end
                        elseif t < bestT then
                            bestT, bestId = t, r
                        end
                    end
                end
            end
        end
    end

    if perceId then return perceId, perceT end
    return bestId, bestT
end

