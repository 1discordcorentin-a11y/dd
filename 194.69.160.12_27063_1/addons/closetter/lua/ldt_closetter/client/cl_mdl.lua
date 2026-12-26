-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/cl_mdl.lua
--[[----------------------------------------------------------------------------
    LBDH : lecture directe des fichiers d'un modèle (.mdl, .vvd, .dx90.vtx) pour l'armoire (19/12).

    Son retour (19/12) : « tu peux pas régler les gels ? ». Le gel venait de util.GetModelMeshes. C'est un seul
    appel au moteur, qui bloque le jeu 75 à 480 ms (journal des gels des 16 et 18/12). Il rend TOUT le modèle
    pour un masque, avec une table Lua par sommet, et on ne peut pas le couper en morceaux.

    Ici, on lit nous-mêmes les fichiers du modèle, et seulement le sous-modèle demandé (le corps une fois, puis
    chaque pièce). La lecture s'arrête dès que la tranche de temps de l'image est épuisée (MDL.Pause : appelée
    toutes les 256 lectures de sommets, elle cède la main quand on tourne dans une coroutine, voir cl_pieces.lua).
    Elle reprend à l'image suivante, donc plus aucun gel, même sur une tenue jamais vue.

    Le résultat a la même forme que util.GetModelMeshes : liste de { material, verticies, triangles }, sommets
    { pos, normal, u, v, userdata (tangente), weights = { { bone, weight } } }, dans le même repère (celui du
    fichier .vvd). Si un fichier manque ou a un format inattendu, MDL.Modele rend nil : l'armoire repasse alors
    par util.GetModelMeshes, comme avant.

    Formats : studiohdr_t v44 à v49 (Source 2013), .vvd v4 (avec « fixups » du niveau de détail 0), .vtx v7 (listes
    de triangles ; les bandes de triangles, rares, font repasser par util.GetModelMeshes).
------------------------------------------------------------------------------]]
LDT_Closetter = LDT_Closetter or {}
local MDL = LDT_Closetter.Mdl or {}
LDT_Closetter.Mdl = MDL

local byte, sub, ldexp, floor, lower = string.byte, string.sub, math.ldexp, math.floor, string.lower

-- Lecture d'entiers et de flottants petit-boutistes dans une chaîne (p : position, à partir de 1)
local function U16(s, p) local a, b = byte(s, p, p + 1) return a + b * 256 end
local function I32(s, p)
    local a, b, c, d = byte(s, p, p + 3)
    local n = a + b * 256 + c * 65536 + d * 16777216
    if n >= 2147483648 then n = n - 4294967296 end
    return n
end
local function F32(s, p)
    local a, b, c, d = byte(s, p, p + 3)
    local e = (d % 128) * 2 + floor(c / 128)
    local m = (c % 128) * 65536 + b * 256 + a
    local v
    if e == 0 then
        if m == 0 then return 0 end
        v = ldexp(m, -149)
    elseif e == 255 then
        return 0
    else
        v = ldexp(m + 8388608, e - 150)
    end
    if d >= 128 then return -v end
    return v
end
local function CStr(s, p)
    local j = string.find(s, "\0", p, true)
    return sub(s, p, (j or (#s + 1)) - 1)
end

-- Cède la main si la tranche de l'image est épuisée (remplacée par cl_pieces.lua ; sans effet hors coroutine)
MDL.Pause = MDL.Pause or function() end
MDL.mesure = MDL.mesure or { sommets = 0, fichiers = 0 }

local modeles = {}   -- chemin minuscule -> objet modèle, ou false (illisible)

local function Ouvrir(m, ext)
    local f = m.fichiers[ext]
    if f then return f end
    f = file.Open(m.base .. ext, "rb", "GAME")
    if not f then error("fichier absent : " .. m.base .. ext) end
    m.fichiers[ext] = f
    MDL.mesure.fichiers = MDL.mesure.fichiers + 1
    return f
end
local function Lire(m, ext, pos, n)
    if n <= 0 then return "" end
    local f = Ouvrir(m, ext)
    f:Seek(pos)
    local s = f:Read(n)
    if not s or #s < n then error("lecture courte : " .. m.base .. ext .. " @" .. pos) end
    return s
end

-- Nom du matériau d'une texture du modèle, comme le moteur le résout : le premier dossier « cdmaterials » où il
-- existe, sinon « ___error » (c'est ce que rend util.GetModelMeshes). 19/12 : ent:GetMaterials() ne sert que
-- d'ensemble de noms déjà connus (évite de chercher le .vmt) ; il ne suit PAS l'ordre des textures : un second
-- matériau manquant n'y figure pas (« ___error » n'y est qu'une fois) et tout ce qui suit est décalé
-- (vu en jeu sur m40_s1_06 et les tenues de général SS).
local function NomMateriau(m, t)
    local deja = m.noms[t]
    if deja then return deja end
    local connus = m.materiaux or {}
    local tex = string.gsub(lower(m.textures[t] or ""), "\\", "/")
    local essais = {}
    for _, d in ipairs(m.dossiers) do
        local c = string.gsub(lower(d), "\\", "/") .. tex
        essais[#essais + 1] = string.gsub(string.gsub(c, "//+", "/"), "^/", "")
    end
    -- d'abord les noms connus (rien sur le disque), puis le disque : file.Exists coûte 2 à 3 ms par appel (recherche
    -- dans tous les packs montés, mesuré en jeu le 19/12), une pause après chacun
    local nom
    for _, c in ipairs(essais) do if connus[c] then nom = c break end end
    if not nom then
        for _, c in ipairs(essais) do
            local existe = file.Exists("materials/" .. c .. ".vmt", "GAME")
            MDL.Pause()
            if existe then nom = c break end
        end
    end
    nom = nom or "___error"
    m.noms[t] = nom
    return nom
end

local function Charger(chemin, materiaux)
    -- 19/12 : ouvrir un fichier de modèle coûte ~2 ms (packs montés), une pause après chaque ouverture
    local s = file.Read(chemin, "GAME")
    MDL.Pause()
    if not s or #s < 240 or sub(s, 1, 4) ~= "IDST" then return false end
    local version = I32(s, 5)
    if version < 44 or version > 49 then return false end
    local m = { chemin = chemin, base = sub(chemin, 1, -5), fichiers = {}, noms = {}, sous = {}, cles = {}, materiaux = materiaux }
    -- textures, dossiers de matériaux, famille de skin 0
    local nTex, oTex = I32(s, 205), I32(s, 209)
    local nDir, oDir = I32(s, 213), I32(s, 217)
    local nRef, oSkin = I32(s, 221), I32(s, 229)
    m.textures, m.dossiers, m.skin0 = {}, {}, {}
    for i = 0, nTex - 1 do
        local o = oTex + i * 64
        m.textures[i] = CStr(s, o + I32(s, o + 1) + 1)
    end
    for i = 0, nDir - 1 do m.dossiers[#m.dossiers + 1] = CStr(s, I32(s, oDir + i * 4 + 1) + 1) end
    for i = 0, nRef - 1 do m.skin0[i] = U16(s, oSkin + i * 2 + 1) end
    -- groupes (bodyparts) > sous-modèles > maillages
    local nBp, oBp = I32(s, 233), I32(s, 237)
    m.groupes = {}
    -- base d'un groupe = produit des nombres de valeurs des groupes d'avant. 19/12 : recalculée ici, pas lue dans le
    -- fichier, qui la garde sur 32 bits signés et la déborde au-delà de 2^31 (vu en jeu : tenues SS camouflées à 22
    -- groupes, la bretelle avait une base négative et sortait à la mauvaise valeur)
    local produit = 1
    for b = 0, nBp - 1 do
        local ob = oBp + b * 16
        local nM, oM = I32(s, ob + 5), ob + I32(s, ob + 13)
        local g = { nom = CStr(s, ob + I32(s, ob + 1) + 1), base = produit, n = nM, modeles = {} }
        produit = produit * math.max(nM, 1)
        for k = 0, nM - 1 do
            local om = oM + k * 148
            local sm = { nom = CStr(s, om + 1), nb = I32(s, om + 81), debut = floor(I32(s, om + 85) / 48), meshes = {} }
            local nMe, oMe = I32(s, om + 73), om + I32(s, om + 77)
            for q = 0, nMe - 1 do
                local oq = oMe + q * 116
                local ref = I32(s, oq + 1)
                sm.meshes[q + 1] = { tex = m.skin0[ref] or ref, nb = I32(s, oq + 9), decalage = I32(s, oq + 13) }
            end
            g.modeles[k] = sm
        end
        m.groupes[b] = g
    end
    m.nbGroupes = nBp
    -- .vvd : en-tête et « fixups » (le niveau de détail 0 est une suite de plages du fichier)
    local h = Lire(m, ".vvd", 0, 64)
    if sub(h, 1, 4) ~= "IDSV" then error("vvd inattendu") end
    local nFix, oFix = I32(h, 49), I32(h, 53)
    m.oSommets, m.oTangentes = I32(h, 57), I32(h, 61)
    if nFix > 0 then
        local fx = Lire(m, ".vvd", oFix, nFix * 12)
        local plages, cible = {}, 0
        for i = 0, nFix - 1 do
            local o = i * 12 + 1
            local n = I32(fx, o + 8)
            if I32(fx, o) >= 0 then
                plages[#plages + 1] = { cible, I32(fx, o + 4), n }
                cible = cible + n
            end
        end
        m.plages = plages
    end
    MDL.Pause()
    -- .vtx : en-tête (listes de triangles par groupe et sous-modèle)
    local v = Lire(m, ".dx90.vtx", 0, 36)
    if I32(v, 1) ~= 7 then error("vtx inattendu") end
    if I32(v, 29) ~= nBp then error("vtx : groupes différents") end
    m.vtxGroupes = I32(v, 33)
    return m
end

-- Le modèle (nil s'il ne se lit pas directement). `materiaux` : facultatif, ent:GetMaterials() du modèle (ou une
-- fonction qui le rend, appelée seulement au premier chargement) : noms déjà connus, pour moins chercher sur le disque.
function MDL.Modele(chemin, materiaux)
    chemin = lower(chemin)
    local m = modeles[chemin]
    if m ~= nil then return m or nil end
    if isfunction(materiaux) then materiaux = materiaux() end
    local connus = {}
    for _, n in ipairs(materiaux or {}) do connus[lower(n)] = true end
    materiaux = connus
    local ok, r = pcall(Charger, chemin, materiaux)
    if not ok then print("[closetter] lecture directe impossible (" .. chemin .. ") : " .. tostring(r)) r = false end
    modeles[chemin] = r or false
    return r or nil
end

-- Plages du fichier .vvd couvrant les sommets [a, a + n) du niveau de détail 0 : liste de { index brut, nombre }
local function PlagesBrutes(m, a, n)
    local p = m.plages
    if not p then return { { a, n } } end
    local out, fin = {}, a + n
    for _, e in ipairs(p) do
        local c0, c1 = e[1], e[1] + e[3]
        local d0, d1 = math.max(c0, a), math.min(c1, fin)
        if d0 < d1 then out[#out + 1] = { e[2] + (d0 - c0), d1 - d0 } end
    end
    return out
end

-- Les sommets [a, a + n) du niveau de détail 0, dans l'ordre. 19/12 (mesuré en jeu : 350 Mo alloués par tenue, le
-- ramasse-miettes gelait le jeu 10 à 80 ms à son tour) : un sommet = UNE table de nombres
--   { x, y, z, nx, ny, nz, u, v, os (1er poids), tx, ty, tz, tw (tangente, si le fichier en a) }
-- au lieu d'une table, deux Vector et quatre petites tables
local PAQUET = 256
local function Sommets(m, a, n)
    local out = {}
    for _, pl in ipairs(PlagesBrutes(m, a, n)) do
        local brut, reste = pl[1], pl[2]
        while reste > 0 do
            local k = math.min(PAQUET, reste)
            local s = Lire(m, ".vvd", m.oSommets + brut * 48, k * 48)
            local t = m.oTangentes > 0 and Lire(m, ".vvd", m.oTangentes + brut * 16, k * 16)
            for i = 0, k - 1 do
                local p = i * 48 + 1
                local os = byte(s, p + 15) > 0 and byte(s, p + 12) or nil
                if t then
                    local q = i * 16 + 1
                    out[#out + 1] = { F32(s, p + 16), F32(s, p + 20), F32(s, p + 24), F32(s, p + 28), F32(s, p + 32),
                        F32(s, p + 36), F32(s, p + 40), F32(s, p + 44), os, F32(t, q), F32(t, q + 4), F32(t, q + 8), F32(t, q + 12) }
                else
                    out[#out + 1] = { F32(s, p + 16), F32(s, p + 20), F32(s, p + 24), F32(s, p + 28), F32(s, p + 32),
                        F32(s, p + 36), F32(s, p + 40), F32(s, p + 44), os }
                end
            end
            MDL.mesure.sommets = MDL.mesure.sommets + k
            brut, reste = brut + k, reste - k
            MDL.Pause()
        end
    end
    return out
end

-- Triangles d'un sous-modèle : par maillage, liste d'index (dans le maillage, à partir de 1) par trois ; nil si
-- le .vtx n'est pas en listes de triangles
local function Triangles(m, b, k)
    local ob = m.vtxGroupes + b * 8
    local h = Lire(m, ".dx90.vtx", ob, 8)
    if k >= I32(h, 1) then error("vtx : sous-modèle absent") end
    local om = ob + I32(h, 5) + k * 8
    h = Lire(m, ".dx90.vtx", om, 8)
    local ol = om + I32(h, 5)                       -- niveau de détail 0
    h = Lire(m, ".dx90.vtx", ol, 8)
    local nMe, oMe = I32(h, 1), ol + I32(h, 5)
    local out = {}
    for q = 0, nMe - 1 do
        local oq = oMe + q * 9
        h = Lire(m, ".dx90.vtx", oq, 8)
        local nSg, oSg = I32(h, 1), oq + I32(h, 5)
        local idx = {}
        -- taille d'un en-tête de groupe de bandes : 25 octets (Source 2013), 33 avec les champs de subdivision
        -- (lu sur les groupes suivants : un en-tête lu à la mauvaise taille donne 0 sommet ou des nombres incohérents)
        local function Plausible(t)
            for g = 1, nSg - 1 do
                local x = Lire(m, ".dx90.vtx", oSg + g * t, 25)
                local nv, ni, ns = I32(x, 1), I32(x, 9), I32(x, 17)
                if nv <= 0 or nv > 65535 or ni <= 0 or ni % 3 ~= 0 or ns <= 0 or ns > ni then return false end
            end
            return true
        end
        local taille = 25
        if nSg > 1 and not Plausible(25) then taille = 33 end
        for g = 0, nSg - 1 do
            local og = oSg + g * taille
            local sg = Lire(m, ".dx90.vtx", og, 25)
            local nv, ovv, ni, oi, ns, os = I32(sg, 1), I32(sg, 5), I32(sg, 9), I32(sg, 13), I32(sg, 17), I32(sg, 21)
            if ns > 0 then
                local st = Lire(m, ".dx90.vtx", og + os, 19)
                if byte(st, 19) % 2 ~= 1 then return nil end   -- bande de triangles : pas gérée ici
            end
            local vs = Lire(m, ".dx90.vtx", og + ovv, nv * 9)
            local is = Lire(m, ".dx90.vtx", og + oi, ni * 2)
            for i = 0, ni - 1 do
                local vi = U16(is, i * 2 + 1)
                idx[#idx + 1] = U16(vs, vi * 9 + 5) + 1     -- origMeshVertID
                if i % 1024 == 1023 then MDL.Pause() end
            end
        end
        out[q + 1] = idx
    end
    return out
end

-- Un sous-modèle (groupe b, valeur k) : liste de { material, verticies, triangles? } comme util.GetModelMeshes,
-- mais avec des sommets « plats » (voir Sommets).
-- Gardé jusqu'à MDL.Vider ; `tri` : avec les triangles.
function MDL.SousModele(m, b, k, tri)
    local cle = b .. ":" .. k
    local r = m.sous[cle]
    if r and (r.tri or not tri) then return r.meshes end
    local g = m.groupes[b]
    local sm = g and g.modeles[k]
    if not sm then return {} end
    local meshes = r and r.meshes
    if not meshes then
        meshes = {}
        for q, me in ipairs(sm.meshes) do
            meshes[q] = { material = NomMateriau(m, me.tex), verticies = Sommets(m, sm.debut + me.decalage, me.nb) }
        end
    end
    if tri then
        local t = Triangles(m, b, k)
        if not t then error("vtx en bandes de triangles") end
        for q, me in ipairs(meshes) do
            local vs, l = me.verticies, {}
            for i, id in ipairs(t[q] or {}) do
                local vt = vs[id]
                if not vt then error("vtx : sommet hors du maillage") end
                l[i] = vt
            end
            me.triangles = l
        end
    end
    m.sous[cle] = { meshes = meshes, tri = tri or (r and r.tri) }
    return meshes
end

-- Résultat de util.GetModelMeshes (secours) mis au format des sommets plats ; un sommet partagé reste partagé
function MDL.Aplatir(meshes)
    for _, me in ipairs(meshes) do
        local faits = {}
        local function Plat(vt)
            local r = faits[vt]
            if r then return r end
            local q, n, w, t = vt.pos, vt.normal or Vector(0, 0, 1), vt.weights and vt.weights[1], vt.userdata
            r = { q.x, q.y, q.z, n.x, n.y, n.z, vt.u or 0, vt.v or 0, w and w.bone }
            if istable(t) then r[10], r[11], r[12], r[13] = t[1] or 0, t[2] or 0, t[3] or 0, t[4] or 1 end
            faits[vt] = r
            return r
        end
        local vs, ts = {}, {}
        for i, vt in ipairs(me.verticies or {}) do vs[i] = Plat(vt) end
        for i, vt in ipairs(me.triangles or {}) do ts[i] = Plat(vt) end
        me.verticies, me.triangles = vs, ts
    end
    return meshes
end

-- Valeur du groupe b dans un masque studiomdl
local function Valeur(m, masque, b)
    local g = m.groupes[b]
    return floor(masque / math.max(g.base, 1)) % math.max(g.n, 1)
end

-- Les maillages d'un masque studiomdl, comme util.GetModelMeshes(modele, 0, masque) ; `seul` : un seul groupe
function MDL.Meshes(m, masque, seul, tri)
    local out = {}
    for b = 0, m.nbGroupes - 1 do
        if seul == nil or seul == b then
            for _, me in ipairs(MDL.SousModele(m, b, Valeur(m, masque, b), tri)) do out[#out + 1] = me end
        end
    end
    return out
end

-- Positions d'un sous-modèle, sans créer de sommets : par matériau, l'ensemble des clés cle(x, y, z). Gardées
-- jusqu'à MDL.Vider (le corps sert à toutes les pièces de la tenue).
function MDL.Cles(m, b, k, cle)
    local id = b .. ":" .. k
    local r = m.cles[id]
    if r then return r end
    local g = m.groupes[b]
    local sm = g and g.modeles[k]
    r = {}
    for _, me in ipairs(sm and sm.meshes or {}) do
        local mat = NomMateriau(m, me.tex)
        local ens = r[mat] or {}
        r[mat] = ens
        for _, pl in ipairs(PlagesBrutes(m, sm.debut + me.decalage, me.nb)) do
            local brut, reste = pl[1], pl[2]
            while reste > 0 do
                local n = math.min(PAQUET * 2, reste)
                local s = Lire(m, ".vvd", m.oSommets + brut * 48, n * 48)
                for i = 0, n - 1 do
                    local p = i * 48 + 17
                    ens[cle(F32(s, p), F32(s, p + 4), F32(s, p + 8))] = true
                end
                MDL.mesure.sommets = MDL.mesure.sommets + n
                brut, reste = brut + n, reste - n
                MDL.Pause()
            end
        end
    end
    m.cles[id] = r
    return r
end

-- Les clés de tous les sous-modèles d'un masque : liste de { [matériau] = ensemble }
function MDL.ClesMasque(m, masque, cle)
    local out = {}
    for b = 0, m.nbGroupes - 1 do out[#out + 1] = MDL.Cles(m, b, Valeur(m, masque, b), cle) end
    return out
end

-- Ne plus lire ce modèle directement (erreur en cours de lecture) : util.GetModelMeshes prend le relais
function MDL.Oublier(chemin)
    chemin = lower(chemin)
    local m = modeles[chemin]
    if m then for _, f in pairs(m.fichiers) do f:Close() end end
    modeles[chemin] = false
end

-- Oublie les sommets lus et ferme les fichiers (fermeture de l'armoire)
function MDL.Vider()
    for _, m in pairs(modeles) do
        if m then
            for _, f in pairs(m.fichiers) do f:Close() end
            m.fichiers = {}
            m.sous, m.cles = {}, {}
        end
    end
end

