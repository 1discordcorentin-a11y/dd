-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/cl_fuinjutsu.lua
-- ark_fuinjutsu/cl_fuinjutsu.lua (29/11/2026) : rendu du scellement.
--   1. CHAÎNES DE CHAKRA (Kongō Fūsa) : vrais maillons 3D (forme Storm rkyubod2), pointe de lance, halo doré ; jaillissent du sol
--      autour du bijū (+ 2 du dos du lanceur), filent en arc, s'enroulent autour du cou / du corps / des membres, se plantent, se tendent.
--   2. Le bijū est plaqué (écrasement, onde de choc), se débat ; sa gueule s'ouvre.
--   3. ÂME DE CHAKRA = le modèle du bijū lui-même en chakra translucide qui coule (passes : profondeur, voile, texture du bijū en
--      lumière, flux qui défile, halo) : sort de la gueule tête la première, file en arc, tourbillonne, rétrécit, entre dans le ventre.
--   4. SCEAU HAKKE FŪIN sur le ventre de l'hôte : se dessine trait par trait (masque d'ordre par $alphatest + stencil), brille,
--      puis encre noire qui s'efface lentement. 5. Le bijū s'efface en chakra, les chaînes se dissolvent maillon par maillon.
-- Tout est calculé sur le modèle (hitbox des os, noms d'os, boîte) : aucun réglage propre à un bijū.
local F = ARK_FUINJUTSU
local T = F.T
local Z = Vector(0, 0, 1)
local sin, cos, exp, min, max, abs, sqrt, pi, floor = math.sin, math.cos, math.exp, math.min, math.max, math.abs, math.sqrt, math.pi, math.floor
local Clamp = math.Clamp
-- 08/12 (optimisation du scellement : moins de Vector créés par image, donc moins de pics du ramasse-miettes) : vecteurs de travail
-- réutilisés et méthodes de Vector prises une fois (pas de nouvelle variable locale au niveau du fichier : limite des 200).
-- Les calculs en place (Set / Mul / Add / Sub) font les MÊMES opérations flottantes dans le MÊME ordre : mêmes valeurs au bit près.
F._opt = F._opt or {}
F._opt.VM = FindMetaTable("Vector")
F._opt.q1, F._opt.q2, F._opt.q3 = F._opt.q1 or Vector(), F._opt.q2 or Vector(), F._opt.q3 or Vector()
local function L(a, b, t) return Clamp((t - a) / (b - a), 0, 1) end
local function Lisse(k) return k * k * (3 - 2 * k) end
local function Sort(k) return 1 - (1 - k) ^ 3 end
local function Hash(i) local x = sin(i * 127.1 + 311.7) * 43758.5453 return x - floor(x) end
local function Col(c, k) return Color(min(255, c.r * k), min(255, c.g * k), min(255, c.b * k), 255) end
-- 06/12/2026 (console de Slayn, en jeu) : GetRenderAngles() rend nil tant que l'entité n'a pas encore posé ses angles de rendu (bijū
-- pas encore dessiné) ; F.Analyser plantait alors à CHAQUE image (« bad argument #4 to 'WorldToLocal' (Angle expected, got nil) »,
-- cl_fuinjutsu.lua:548) et le scellement restait sans chaînes. Repli : ses angles tout court.
local function AngRendu(e) return e:GetRenderAngles() or e:GetAngles() end
F.AngRendu = AngRendu
-- rotation d'un vecteur autour d'un axe unitaire (Rodrigues) : Vector n'a pas de RotateAroundAxis
local function Rot(v, k, deg)
    local a = math.rad(deg)
    local c, s = cos(a), sin(a)
    return v * c + k:Cross(v) * s + k * (k:Dot(v) * (1 - c))
end

F.ACT = F.ACT or {}

-- ------------------------------------------------------------------ matériaux
local MAT = {
    maillon = Material("ark_fuinjutsu/maillon"),
    lueur = Material("ark_fuinjutsu/lueur"),
    faisceau = Material("ark_fuinjutsu/faisceau"),
    anneau = Material("ark_fuinjutsu/anneau"),
    sceau_lueur = Material("ark_fuinjutsu/sceau_lueur"),
    sceau_encre = Material("ark_fuinjutsu/sceau_encre"),
    sceau_ordre = Material("ark_fuinjutsu/sceau_ordre"),
}
MAT.flux_add = CreateMaterial("arkfj_flux_add", "UnlitGeneric", {
    ["$basetexture"] = "ark_fuinjutsu/flux", ["$additive"] = "1", ["$model"] = "1", ["$nocull"] = "1", ["$nofog"] = "1",
    Proxies = { TextureScroll = { texturescrollvar = "$basetexturetransform", texturescrollrate = "0.30", texturescrollangle = "90" } },
})
MAT.flux_faisceau = CreateMaterial("arkfj_flux_faisceau", "UnlitGeneric", {
    ["$basetexture"] = "ark_fuinjutsu/flux", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1",
})
MAT.prepasse = CreateMaterial("arkfj_prepasse", "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/blanc", ["$model"] = "1" })
MAT.voile = CreateMaterial("arkfj_voile", "UnlitGeneric", {
    ["$basetexture"] = "ark_fuinjutsu/blanc", ["$model"] = "1", ["$translucent"] = "1", ["$nofog"] = "1" })
MAT.halo_corps = CreateMaterial("arkfj_halo_corps", "UnlitGeneric", {
    ["$basetexture"] = "ark_fuinjutsu/blanc", ["$model"] = "1", ["$additive"] = "1", ["$nocull"] = "1", ["$nofog"] = "1" })
MAT.brume = { Material("ark_fuinjutsu/brume_1"), Material("ark_fuinjutsu/brume_2"), Material("ark_fuinjutsu/brume_3"), Material("ark_fuinjutsu/brume_4") }
MAT.sceau_flou = Material("ark_fuinjutsu/sceau_flou")
MAT.fissure = Material("ark_fuinjutsu/fissure")
-- sceau au sol : « hakke » = le sceau du ventre (Hakke Fūin) en grand et doré (Toshi, 29/11) ; « ancien » = cercles + trigrammes (coupé)
F.SCEAU_SOL = "hakke"
if F.SCEAU_SOL == "hakke" then
    MAT.sol = Material("ark_fuinjutsu/sceau_sol_hk")
    MAT.sol_flou = Material("ark_fuinjutsu/sceau_sol_hk_flou")
    MAT.sol_ordre = Material("ark_fuinjutsu/sceau_sol_hk_ordre")
    MAT.sol_ombre = Material("ark_fuinjutsu/sceau_sol_hk_ombre")
else
    MAT.sol = Material("ark_fuinjutsu/sceau_sol")
    MAT.sol_flou = Material("ark_fuinjutsu/sceau_sol_flou")
    MAT.sol_ordre = Material("ark_fuinjutsu/sceau_sol_ordre")
end
-- rayon d'où sortent les chaînes (fraction du rayon du sceau) : hakke = entre la spirale et la couronne de signes
local ANNEAU_SORTIE = F.SCEAU_SOL == "hakke" and 0.55 or 0.47
local POS_LANCEUR = F.SCEAU_SOL == "hakke" and 0.78 or 0.95     -- le lanceur se tient dans la couronne (hakke) ou au bord
local P_FUMEE, P_ECLAT, P_ETINCELLE = "particle/particle_smokegrenade", "effects/fleck_cement1", "ark_fuinjutsu/lueur"
-- 08/12 (optimisation) : matériaux des particules et halo doux de l'âme chargés avec le fichier (avant : à leur 1re particule, en pleine
-- sortie des chaînes, et à la 1re image de l'âme) ; mêmes matériaux
F._opt.matPart = F._opt.matPart or { Material(P_FUMEE), Material(P_ECLAT), Material(P_ETINCELLE) }
MAT.ame_halo_doux = MAT.ame_halo_doux or Material("ark_fuinjutsu/ame_halo_doux")

-- ------------------------------------------------------------------ maillon et pointe (IMesh, unité = largeur du maillon)
-- maillon Storm : octogone extérieur 1 x 1,333 (chanfreins 0,125 / 0,133), épaisseur 0,267 (arêtes extérieures à +-0,133),
-- trou 0,5 x 0,8 dont l'arête intérieure est à z = 0 (section en losange). X = long de la chaîne, Y = largeur, Z = épaisseur.
local function Tri(L_, a, b, c, n, col)
    local cr = (b - a):Cross(c - a)
    if cr:Dot(n) > 0 then b, c = c, b end              -- face avant = sens horaire vu de l'extérieur (sinon culée)
    L_[#L_ + 1] = { a, col } L_[#L_ + 1] = { b, col } L_[#L_ + 1] = { c, col }
end
local function GeoMaillon(k, ep)
    k, ep = k or 1, ep or 1
    local hx, hy, cx, cy, ez = 0.6667 * k, 0.5 * k, 0.5333 * k, 0.375 * k, 0.1333 * k * ep
    local ix, iy = 0.4 / k, 0.25 / k
    local O = { Vector(-hx, -cy, 0), Vector(-cx, -hy, 0), Vector(cx, -hy, 0), Vector(hx, -cy, 0),
                Vector(hx, cy, 0), Vector(cx, hy, 0), Vector(-cx, hy, 0), Vector(-hx, cy, 0) }
    local I = { Vector(-ix, -iy, 0), Vector(ix, -iy, 0), Vector(ix, iy, 0), Vector(-ix, iy, 0) }
    -- quels points intérieurs bordent chaque côté extérieur (O[i] -> O[i+1])
    local cote = { { 1, 1 }, { 1, 2 }, { 2, 2 }, { 2, 3 }, { 3, 3 }, { 3, 4 }, { 4, 4 }, { 4, 1 } }
    local L_ = {}
    local C = F.CHAINE
    for sz = -1, 1, 2 do
        local n = Vector(0, 0, sz)
        local col = sz > 0 and C.haut or C.bas
        for i = 1, 8 do
            local a = O[i] + Vector(0, 0, ez * sz)
            local b = O[i % 8 + 1] + Vector(0, 0, ez * sz)
            local c1, c2 = I[cote[i][1]], I[cote[i][2]]
            Tri(L_, a, b, c2, n, col)
            if c1 ~= c2 then Tri(L_, a, c2, c1, n, col) end
        end
    end
    for i = 1, 8 do                                       -- bord extérieur
        local a, b = O[i], O[i % 8 + 1]
        local n = ((a + b) * 0.5):GetNormalized()
        local a1, a2 = a + Vector(0, 0, ez), a - Vector(0, 0, ez)
        local b1, b2 = b + Vector(0, 0, ez), b - Vector(0, 0, ez)
        Tri(L_, a1, b1, b2, n, C.bord)
        Tri(L_, a1, b2, a2, n, C.bord)
    end
    return L_
end
local function GeoPointe(k)
    k = k or 1
    local B, Tp = Vector(-0.2 * k, 0, 0), Vector(1.9 * k, 0, 0)
    local E = { Vector(0.45 * k, 0.62 * k, 0), Vector(0.45 * k, 0, 0.17 * k), Vector(0.45 * k, -0.62 * k, 0), Vector(0.45 * k, 0, -0.17 * k) }
    local C = F.CHAINE
    local L_ = {}
    for i = 1, 4 do
        local a, b = E[i], E[i % 4 + 1]
        local mid = (a + b) * 0.5
        Tri(L_, Tp, a, b, (mid - Vector(0.8 * k, 0, 0)):GetNormalized(), i % 2 == 0 and C.haut or C.bord)
        Tri(L_, B, b, a, (mid - Vector(0.2 * k, 0, 0)):GetNormalized(), C.bas)
    end
    return L_
end
local function FaireMesh(L_, col)
    local im = Mesh(MAT.maillon)
    mesh.Begin(im, MATERIAL_TRIANGLES, #L_ / 3)
    for _, v in ipairs(L_) do
        local c = col or v[2]
        mesh.Position(v[1])
        mesh.TexCoord(0, 0.5, 0.5)
        mesh.Color(c.r, c.g, c.b, 255)
        mesh.AdvanceVertex()
    end
    mesh.End()
    return im
end
local IM
local function Meshes()
    if IM then return IM end
    IM = {
        maillon = FaireMesh(GeoMaillon(1, 1)),
        maillon_trait = FaireMesh(GeoMaillon(1.13, 1.5), F.CHAINE.trait),
        pointe = FaireMesh(GeoPointe(1)),
        pointe_trait = FaireMesh(GeoPointe(1.15), F.CHAINE.trait),
    }
    return IM
end

-- ------------------------------------------------------------------ analyse du modèle (aucune donnée propre à un bijū)
local MOTIFS = {
    tete = { "head" }, cou = { "neck" },
    machoire_bas = { "kuti_down", "jaw", "ago", "chin", "mandible", "lower_lip", "mouth" },
    machoire_haut = { "kuti_up", "upper_lip", "uwaago" },
    corps = { "spine", "chest", "torso", "body", "pelvis", "hips", "root", "00t0" },
    bras = { "upperarm", "forearm", "arm", "hand", "clavicle", "front" },
    jambes = { "thigh", "calf", "leg", "foot", "hind" },
    queue = { "tail" },
}
local function Correspond(nom, liste)
    for _, m in ipairs(liste) do if string.find(nom, m, 1, true) then return true end end
    return false
end
local function Sol(p)
    local tr = util.TraceLine({ start = p + Z * 400, endpos = p - Z * 4000, mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or Vector(p.x, p.y, p.z)
end
local function NomsOs(ent)
    local N = {}
    for i = 0, (ent:GetBoneCount() or 0) - 1 do N[i] = string.lower(ent:GetBoneName(i) or "") end
    return N
end
local function OsMotif(N, motifs)
    for i = 0, #N do if N[i] and Correspond(N[i], motifs) then return i end end
end
-- ÂME V2 : vraie bouche à l'instant (avant de la boîte de la mâchoire, suivie sur l'os), et sa direction
function F.Bouche(ent, G)
    local b = G and G.bouche
    if not b then return end
    local h = b.h
    local M = ent:GetBoneMatrix(h.os)
    if not M then return end
    local x, y, z = M:GetForward(), -M:GetRight(), M:GetUp()
    x:Normalize() y:Normalize() z:Normalize()
    local fwW = x * b.la.x + y * b.la.y + z * b.la.z
    fwW:Normalize()
    local upW = x * b.lz.x + y * b.lz.y + z * b.lz.z
    upW:Normalize()
    local c = M * ((h.mn + h.mx) * 0.5 * h.k)
    local e = (h.mx - h.mn) * 0.5 * h.k
    local function Ext(u) return math.abs(u:Dot(x)) * e.x + math.abs(u:Dot(y)) * e.y + math.abs(u:Dot(z)) * e.z end
    local p = c + fwW * (Ext(fwW) * 0.92)
    if b.tete then p = p - upW * (Ext(upW) * 0.30) end
    return p, fwW
end
-- point de la gueule (machoires, sinon avant de la tête) : utilisé aussi pour le sens du modèle de l'entité d'essai
function F.PointGueule(ent)
    local N = NomsOs(ent)
    local pts = {}
    for _, cle in ipairs({ "machoire_bas", "machoire_haut" }) do
        local i = OsMotif(N, MOTIFS[cle])
        if i then local p = ent:GetBonePosition(i) if p then pts[#pts + 1] = p end end
    end
    if #pts > 0 then
        local s = Vector()
        for _, p in ipairs(pts) do s = s + p end
        return s / #pts
    end
    local i = OsMotif(N, MOTIFS.tete)
    return i and ent:GetBonePosition(i) or nil
end

-- avant du bijū (horizontal, en monde) : paire d'os gauche / droite (yeux d'abord, puis bras, cuisses) -> gauche x haut ;
-- contrôle par les queues (derrière) ou la gueule (devant la racine). Aucun nom propre à un bijū.
local PAIRES = { { "eye_l", "eye_r" }, { "l eye", "r eye" }, { "lefteye", "righteye" }, { "l upperarm", "r upperarm" },
                 { "l thigh", "r thigh" }, { "l clavicle", "r clavicle" }, { "_l_", "_r_" } }
function F.AvantModele(ent)
    local N = NomsOs(ent)
    local fw
    for _, pr in ipairs(PAIRES) do
        for i = 0, #N do
            local n = N[i]
            if n and string.find(n, pr[1], 1, true) then
                local cible = string.Replace(n, pr[1], pr[2])
                for j = 0, #N do
                    if N[j] == cible then
                        local pl, pr_ = ent:GetBonePosition(i), ent:GetBonePosition(j)
                        if pl and pr_ and pl:Distance(pr_) > 0.5 then
                            local g = pl - pr_
                            g.z = 0
                            fw = g:Cross(Z)
                            fw.z = 0
                            if fw:Length() > 0.01 then fw:Normalize() else fw = nil end
                        end
                        break
                    end
                end
                if fw then break end
            end
        end
        if fw then break end
    end
    local o = ent:GetPos()
    -- contrôle : les queues sont derrière, sinon la gueule devant
    local iq = OsMotif(N, { "tail" })
    local pq = iq and ent:GetBonePosition(iq)
    local g = F.PointGueule(ent)
    if fw then
        if pq and (pq - o):Dot(fw) > 0 then fw = -fw
        elseif not pq and g and (g - o):Dot(fw) < 0 then fw = -fw end
        return fw
    end
    fw = (g and (g - o)) or (pq and (o - pq)) or AngRendu(ent):Forward()
    fw.z = 0
    if fw:Length() < 0.01 then fw = AngRendu(ent):Forward() fw.z = 0 end
    fw:Normalize()
    return fw
end

-- hitbox d'un os, en monde : centre, axe long, rayon, longueur
local function HitboxMonde(ent, h)
    local M = ent:GetBoneMatrix(h.os)
    if not M then return end
    local c = (h.mn + h.mx) * 0.5 * h.k
    local cw = M * c
    local ax = M * (c + h.axe * h.k) - cw
    local s = ax:Length()
    if s < 1e-4 then return end
    ax = ax / s
    return cw, ax, h.r * s, h.long * s
end

-- section elliptique d'une partie : centre, axe long, 2 axes courts (unitaires) et leurs demi-axes, longueur (monde)
local UNIT = { Vector(1, 0, 0), Vector(0, 1, 0), Vector(0, 0, 1) }
local function HitboxEllipse(ent, h)
    local M = ent:GetBoneMatrix(h.os)
    if not M or not h.ex then return end
    local c = (h.mn + h.mx) * 0.5 * h.k
    local cw = M * c
    local function Axe(i)
        local v = M * (c + UNIT[i] * h.k) - cw
        local l = v:Length()
        if l < 1e-4 then return Vector(0, 0, 1), 0 end
        return v / l, l
    end
    local al, sl = Axe(h.il)
    local u1, s1 = Axe(h.o1)
    local u2, s2 = Axe(h.o2)
    return cw, al, u1, h.ex[h.o1] * s1, u2, h.ex[h.o2] * s2, h.ex[h.il] * 2 * sl
end
F.HitboxEllipse = HitboxEllipse

function F.Analyser(ent)
    ent:SetupBones()
    local G = { ent = ent, gs = ent:GetModelScale() or 1 }
    local mn, mx = ent:GetModelBounds()
    mn, mx = mn or Vector(-50, -50, 0), mx or Vector(50, 50, 100)
    G.H = max((mx.z - mn.z) * G.gs, 60)
    G.yaw0 = ent:GetNetworkAngles().y                                -- 30/11 : lacet de l'analyse (le PNJ libéré se tourne)
    G.sol = Sol(ent:GetPos()).z
    local N = NomsOs(ent)
    G.N = N
    -- hitbox par os (set 0)
    G.hb = {}
    local nh = ent:GetHitBoxCount(0) or 0
    for h = 0, nh - 1 do
        local os = ent:GetHitBoxBone(h, 0)
        local a, b = ent:GetHitBoxBounds(h, 0)
        if os and a and b then
            local e = b - a
            local axe, long, r
            if e.x >= e.y and e.x >= e.z then axe, long, r = Vector(1, 0, 0), e.x, (e.y + e.z) * 0.25
            elseif e.y >= e.z then axe, long, r = Vector(0, 1, 0), e.y, (e.x + e.z) * 0.25
            else axe, long, r = Vector(0, 0, 1), e.z, (e.x + e.y) * 0.25 end
            -- matrice d'os sans échelle -> boîte multipliée par l'échelle du modèle
            local M = ent:GetBoneMatrix(os)
            local k = 1
            if M then
                local sc = M:GetScale()
                if sc and abs(sc.x - 1) < 0.05 and abs(G.gs - 1) > 0.05 then k = G.gs end
            end
            local ex = { e.x * 0.5, e.y * 0.5, e.z * 0.5 }
            local il = (e.x >= e.y and e.x >= e.z) and 1 or ((e.y >= e.z) and 2 or 3)
            local o1, o2 = ({ { 2, 3 }, { 1, 3 }, { 1, 2 } })[il][1], ({ { 2, 3 }, { 1, 3 }, { 1, 2 } })[il][2]
            G.hb[#G.hb + 1] = { os = os, nom = N[os] or "", mn = a, mx = b, axe = axe, long = long, r = r, k = k, vol = e.x * e.y * e.z,
                                ex = ex, il = il, o1 = o1, o2 = o2 }
        end
    end
    -- avant du bijū (horizontal) : gueule par rapport à la racine
    local g = F.PointGueule(ent)
    local o = ent:GetPos()
    local fw = F.AvantModele(ent)
    G.avant = fw
    G.droite = fw:Cross(Z)
    -- machoires : axe d'ouverture (latéral du bijū) dans le repère de l'os, sens qui baisse le bout de la gueule
    G.mach = {}
    for cle, k in pairs({ machoire_bas = 1, machoire_haut = -0.3 }) do
        local i = OsMotif(N, MOTIFS[cle])
        local M = i and ent:GetBoneMatrix(i)
        if M then
            local x, y, z = M:GetForward(), -M:GetRight(), M:GetUp()
            x:Normalize() y:Normalize() z:Normalize()
            local la = Vector(G.droite:Dot(x), G.droite:Dot(y), G.droite:Dot(z))
            la:Normalize()
            local v = Rot(Vector(fw.x, fw.y, fw.z), G.droite, 30)
            local sg = v.z < fw.z and 1 or -1
            G.mach[#G.mach + 1] = { os = i, axe = la, sens = sg * k }
        end
    end
    -- cou et tête plaqués vers le sol à la tension (même méthode que la gueule)
    G.tetebas = {}
    for _, q in ipairs({ { MOTIFS.cou, 18 }, { MOTIFS.tete, 10 } }) do
        local i = OsMotif(N, q[1])
        local M = i and ent:GetBoneMatrix(i)
        if M then
            local x, y, z = M:GetForward(), -M:GetRight(), M:GetUp()
            x:Normalize() y:Normalize() z:Normalize()
            local la = Vector(G.droite:Dot(x), G.droite:Dot(y), G.droite:Dot(z))
            la:Normalize()
            local v = Rot(Vector(fw.x, fw.y, fw.z), G.droite, 30)
            local lv = Vector(Z:Dot(x), Z:Dot(y), Z:Dot(z))
            lv:Normalize()
            G.tetebas[#G.tetebas + 1] = { os = i, axe = la, sens = v.z < fw.z and 1 or -1, deg = q[2], vert = lv, part = 0.5 }
        end
    end
    -- pose ALLONGÉE (tension) : axe monde -> repère local de l'os
    local function AxeLocal(i, axeMonde)
        local M = ent:GetBoneMatrix(i)
        if not M then return end
        local x, y, z = M:GetForward(), -M:GetRight(), M:GetUp()
        x:Normalize() y:Normalize() z:Normalize()
        local la = Vector(axeMonde:Dot(x), axeMonde:Dot(y), axeMonde:Dot(z))
        la:Normalize()
        return la, x, y, z
    end
    G.allonge = {}
    -- membres : segment le plus haut de chaque membre (bras / cuisse), écarté vers l'extérieur autour de l'axe avant
    for i = 0, #N do
        local n = N[i]
        if n and (string.find(n, "upperarm", 1, true) or string.find(n, "thigh", 1, true)) then
            local pb = ent:GetBonePosition(i)
            local la = pb and AxeLocal(i, fw)
            if la then
                local sd = (pb - o):Dot(G.droite) > 0 and -1 or 1
                G.allonge[#G.allonge + 1] = { os = i, axe = la, deg = 22 * sd }
            end
        end
    end
    -- queues : la base de chaque queue rabattue vers l'arrière et le sol (autour de l'axe latéral)
    local bq = {}
    for i = 0, #N do
        local n = N[i]
        if n and string.find(n, "tail", 1, true) then
            local cle = string.gsub(n, "%d$", "")
            local seg = tonumber(string.match(n, "(%d)$") or "9") or 9
            if not bq[cle] or seg < bq[cle].seg then bq[cle] = { i = i, seg = seg } end
        end
    end
    for _, x in pairs(bq) do
        local la = AxeLocal(x.i, G.droite)
        if la then G.allonge[#G.allonge + 1] = { os = x.i, axe = la, deg = 35, queue = true } end
    end
    -- racine (bassin) : abaissée vers le sol de 45 % de sa hauteur
    local ir = OsMotif(N, { "pelvis", "hips", "00t0", "root" })
    if ir then
        local pr_ = ent:GetBonePosition(ir)
        local la = AxeLocal(ir, Vector(0, 0, -1))
        if pr_ and la then
            G.racine = { os = ir, bas = la, d = max(0, pr_.z - G.sol - G.H * 0.15) * 0.6 / max(G.gs, 0.01) }
        end
    end
    -- V6 : arêtes avant / arrière de la base (pivots de la bascule) et sens de rotation qui fait plonger l'avant
    G.sgB = Rot(Vector(fw.x, fw.y, 0), G.droite, 30).z < 0 and 1 or -1
    G.xf, G.xb = G.H * 0.12, G.H * 0.12
    for _, h in ipairs(G.hb) do
        local c, _, r = HitboxMonde(ent, h)
        if c and c.z < G.sol + G.H * 0.30 then
            local x = (c - o):Dot(fw)
            G.xf = max(G.xf, x + (r or 0) * 0.7)
            G.xb = max(G.xb, -x + (r or 0) * 0.7)
        end
    end
    G.xf, G.xb = min(G.xf, G.H * 0.45), min(G.xb, G.H * 0.45)
    -- bijū DEBOUT (racine -> cou presque vertical, ex. Saiken) : arraché vers l'avant, il s'écrase à plat ventre
    G.chute = nil
    do
        local icou = OsMotif(N, MOTIFS.cou)
        local q0, q1 = ir and ent:GetBonePosition(ir), icou and ent:GetBonePosition(icou)
        if q0 and q1 then
            local d = q1 - q0
            local el = math.deg(math.atan2(d.z, d:Dot(fw)))
            if el > 40 then G.chute = { A = Clamp(el + 10, 0, 85), el = el } end
        end
        -- hauteur du ventre une fois basculé : le corps descendra de cette valeur (couché AU SOL, pas posé sur l'arête de pivot)
        if G.chute then
            local piv = o + fw * G.xf
            local zmin
            for _, h in ipairs(G.hb) do
                local n = string.lower(h.nom or "")
                local exclu = false
                for _, m in ipairs({ "tail", "arm", "hand", "thigh", "calf", "foot", "finger", "toe" }) do
                    if string.find(n, m, 1, true) then exclu = true break end
                end
                local c, ax, r, lg = HitboxMonde(ent, h)
                if c and not exclu then
                    for _, q in ipairs({ c, c + ax * (lg * 0.45), c - ax * (lg * 0.45) }) do
                        local p = piv + Rot(q - piv, G.droite, G.chute.A * G.sgB)
                        local z = p.z - (r or 0) * 0.85 - G.sol
                        if not zmin or z < zmin then zmin = z end
                    end
                end
            end
            G.chute.bas = Clamp(zmin or 0, 0, G.H * 0.5)
        end
    end
    print(string.format("[fuinjutsu] pose : chute %s, pivots avant %.0f arriere %.0f, sens %d", G.chute and string.format("%.0f deg, descend %.0f", G.chute.A, G.chute.bas or 0) or "non",
        G.xf, G.xb, G.sgB))
    -- V7 : queues rabattues À PLAT au sol vers l'arrière une fois couché (tous les bijū). Ici : chaînes d'os « tail » ; la mise
    -- à plat est recalculée à chaque image sur la pose COURANTE (l'anim de lutte replie les queues autrement que l'attente).
    G.queues = {}
    do
        local enfants = {}
        for i = 0, #N do
            local pa = ent:GetBoneParent(i)
            if pa and pa >= 0 then enfants[pa] = enfants[pa] or {} table.insert(enfants[pa], i) end
        end
        local function EstQueue(i) return N[i] and string.find(N[i], "tail", 1, true) ~= nil end
        for i = 0, #N do
            local pa = ent:GetBoneParent(i)
            if EstQueue(i) and not (pa and pa >= 0 and EstQueue(pa)) then
                local ch, k = { i }, i
                while true do
                    local nx
                    for _, e in ipairs(enfants[k] or {}) do if EstQueue(e) then nx = e break end end
                    if not nx then break end
                    ch[#ch + 1] = nx
                    k = nx
                end
                if #ch >= 2 then
                    local dl = -Z - fw
                    dl:Normalize()
                    G.queues[#G.queues + 1] = { os = ch, ph = #G.queues * 1.7, loin = AxeLocal(ch[1], dl) }
                end
            end
        end
        if #G.queues > 0 then                    -- les queues gérées ici ne passent plus par « allonge »
            local reste = {}
            for _, m in ipairs(G.allonge) do if not m.queue then reste[#reste + 1] = m end end
            G.allonge = reste
        end
        print(string.format("[fuinjutsu] queues a plat : %d chaines", #G.queues))
    end
    -- ÂME : ANTENNES = os extrémités (sans enfant) sous la tête qui s'en éloignent le plus (yeux pédonculés, oreilles, cornes)
    G.antennes = {}
    do
        local ih = OsMotif(N, MOTIFS.tete)
        local ph = ih and ent:GetBonePosition(ih)
        if ph then
            local enf, desc = {}, {}
            for i = 0, #N do
                local pa = ent:GetBoneParent(i)
                if pa and pa >= 0 then enf[pa] = (enf[pa] or 0) + 1 end
            end
            local function SousTete(i)
                local k = ent:GetBoneParent(i)
                while k and k >= 0 do
                    if k == ih then return true end
                    k = ent:GetBoneParent(k)
                end
            end
            local cands = {}
            for i = 0, #N do
                local n = N[i] or ""
                if not enf[i] and SousTete(i) and not (string.find(n, "lip", 1, true) or string.find(n, "teeth", 1, true) or string.find(n, "tongue", 1, true)
                    or string.find(n, "jaw", 1, true) or string.find(n, "mayu", 1, true) or string.find(n, "cheek", 1, true) or string.find(n, "nose", 1, true)) then
                    local pb = ent:GetBonePosition(i)
                    if pb then
                        local d = pb - ph
                        local sc = d:Length() + max(0, d:Dot(Z)) * 0.5
                        if d:Length() > G.H * 0.035 then cands[#cands + 1] = { os = i, sc = sc } end
                    end
                end
            end
            table.sort(cands, function(x, y) return x.sc > y.sc end)
            for k = 1, math.min(4, #cands) do
                if cands[k].sc >= cands[1].sc * 0.6 then
                    local b = cands[k].os
                    local base = ent:GetBoneParent(b)
                    local pb, pp = ent:GetBonePosition(b), base and base >= 0 and ent:GetBonePosition(base)
                    if pp and pb and (pb - pp):Length() < (pb - ph):Length() * 0.3 then          -- parent trop près : on remonte d'un cran
                        local b2 = ent:GetBoneParent(base)
                        if b2 and b2 >= 0 then base = b2 end
                    end
                    local dv = (pb or ph) - ph
                    G.antennes[#G.antennes + 1] = { bout = b, base = base or ih, v = Vector(dv:Dot(fw), dv:Dot(G.droite), dv:Dot(Z)) / G.H }
                end
            end
        end
        local noms = {}
        for _, x in ipairs(G.antennes) do noms[#noms + 1] = N[x.bout] or "?" end
        print("[fuinjutsu] antennes de l'ame : " .. table.concat(noms, ", "))
    end
    -- âme V2 (b4) : cou et tête dans le repère local du modèle (échelle 1) : placement de la tête-copie sans relire ses os
    do
        local ic_, it_ = OsMotif(N, MOTIFS.cou), OsMotif(N, MOTIFS.tete)
        local pc_, pt_ = ic_ and ent:GetBonePosition(ic_), it_ and ent:GetBonePosition(it_)
        if pc_ and pt_ then
            G.cou_loc = WorldToLocal(pc_, angle_zero, o, AngRendu(ent)) / G.gs
            G.tete_loc = WorldToLocal(pt_, angle_zero, o, AngRendu(ent)) / G.gs
            for _, h in ipairs(G.hb) do
                if h.os == it_ then
                    local e = (h.mx - h.mn) * 0.5
                    G.rTete = max(G.rTete or 0, e.x, e.y, e.z)
                end
            end
            G.rTete = G.rTete or (G.tete_loc - G.cou_loc):Length() * 1.4
        end
    end
    -- ÂME V2 : VRAIE BOUCHE = avant de la boîte de la mâchoire (sinon avant-bas de la tête), axe « avant » gardé dans le repère de l'os
    G.bouche = nil
    do
        local ih = OsMotif(N, MOTIFS.tete)
        local hTete
        for _, h in ipairs(G.hb) do if h.os == ih and (not hTete or h.vol > hTete.vol) then hTete = h end end
        local zt = ih and ent:GetBonePosition(ih)
        local ct = hTete and HitboxMonde(ent, hTete)
        local zref = (ct and ct.z) or (zt and zt.z) or o.z
        local best, bv
        for _, h in ipairs(G.hb) do
            -- âme V2 (b3) : une boîte de mâchoire n'est la bouche que si elle est SOUS le centre de la tête (les « kuti » de Saiken sont
            -- en haut du crâne : refusées -> avant de la tête, sous mi-hauteur = sa grille)
            if Correspond(h.nom or "", MOTIFS.machoire_bas) then
                local c = HitboxMonde(ent, h)
                if c and c.z < zref and (not bv or h.vol > bv) then best, bv = h, h.vol end
            end
        end
        if not best then best = hTete end
        if best then
            local M = ent:GetBoneMatrix(best.os)
            if M then
                local x, y, z = M:GetForward(), -M:GetRight(), M:GetUp()
                x:Normalize() y:Normalize() z:Normalize()
                local la = Vector(fw:Dot(x), fw:Dot(y), fw:Dot(z))
                local lz = Vector(Z:Dot(x), Z:Dot(y), Z:Dot(z))
                G.bouche = { h = best, la = la, lz = lz, tete = best.os == ih }
                print("[fuinjutsu] bouche de l'ame : " .. (best.nom or "?") .. (G.bouche.tete and " (avant de la tete)" or " (machoire)"))
            end
        end
    end
    -- hitbox du CORPS (sans queues ni membres) : contact avec le sol mesuré à chaque image
    G.hbCorps = {}
    local base = {}                                            -- os racine et ses parents : la base, pas le ventre
    if ir then
        local k = ir
        while k and k >= 0 do base[k] = true k = ent:GetBoneParent(k) end
    end
    -- os d'effet (maillage translucide caché dans la base, visible une fois basculé) : masqués pendant la technique
    G.osEff = {}
    for i = 0, #N do
        local n = N[i] or ""
        if n == "eff" or string.find(n, "_eff", 1, true) or string.match(n, "^eff%d*$") then G.osEff[#G.osEff + 1] = i end
    end
    for _, h in ipairs(G.hb) do
        local n, ex = h.nom or "", base[h.os] == true
        for _, m in ipairs({ "tail", "arm", "hand", "thigh", "calf", "foot", "finger", "toe" }) do
            if string.find(n, m, 1, true) then ex = true break end
        end
        if not ex then G.hbCorps[#G.hbCorps + 1] = h end
    end
    -- tête dans le repère local du modèle (à l'échelle 1) : sert à placer l'âme
    local it = OsMotif(N, MOTIFS.tete)
    local pt = (it and ent:GetBonePosition(it)) or (g or (o + Z * G.H * 0.7))
    local pg = g or pt
    G.tete_local = WorldToLocal(pg, angle_zero, o, AngRendu(ent)) / G.gs
    local lf = WorldToLocal(o + fw, angle_zero, o, AngRendu(ent))
    G.lacet_local = math.deg(math.atan2(lf.y, lf.x))           -- avant du modèle dans son repère
    -- ancres des chaînes
    local function Meilleur(motifs, exclus)
        local b, bv
        for i, h in ipairs(G.hb) do
            if not (exclus and exclus[i]) and Correspond(h.nom, motifs) and (not bv or h.vol > bv) then b, bv = i, h.vol end
        end
        return b
    end
    local pris = {}
    local A = {}
    local function Ajoute(i, quoi) if i and not pris[i] then pris[i] = true A[#A + 1] = { hb = i, quoi = quoi } end end
    Ajoute(Meilleur(MOTIFS.cou), "cou")
    local itete = Meilleur(MOTIFS.tete, pris)
    -- torse : les 2 plus gros volumes hors membres / queues
    local gros, gv
    for i, h in ipairs(G.hb) do
        if not pris[i] and not Correspond(h.nom, MOTIFS.queue) and not Correspond(h.nom, MOTIFS.bras) and not Correspond(h.nom, MOTIFS.jambes)
            and not Correspond(h.nom, MOTIFS.tete) and (not gv or h.vol > gv) then gros, gv = i, h.vol end
    end
    Ajoute(gros, "corps")
    Ajoute(Meilleur(MOTIFS.corps, pris), "corps2")
    if not A[1] or A[1].quoi ~= "cou" then Ajoute(itete, "tete") end
    -- chaque membre : V4 (réf. Kurama) le segment BAS (poignet / cheville : avant-bras, main, mollet, pied) de chaque côté ; à défaut
    -- le plus gros segment
    local BAS = { "forearm", "lowerarm", "hand", "calf", "foot", "shin", "lowerleg" }
    for _, grp in ipairs({ MOTIFS.bras, MOTIFS.jambes }) do
        local cotes = {}
        local aBas = false
        for _, h in ipairs(G.hb) do if Correspond(h.nom, grp) and Correspond(h.nom, BAS) then aBas = true break end end
        for i, h in ipairs(G.hb) do
            if not pris[i] and Correspond(h.nom, grp) and (not aBas or Correspond(h.nom, BAS)) then
                local c = HitboxMonde(ent, h)
                if c then
                    local sd = (c - o):Dot(G.droite) > 0 and 1 or -1
                    if not cotes[sd] or h.vol > G.hb[cotes[sd]].vol then cotes[sd] = i end
                end
            end
        end
        Ajoute(cotes[1], "membre")
        Ajoute(cotes[-1], "membre")
    end
    -- queues : la base de chaque queue (nom sans le dernier chiffre = la queue), les 3 plus grosses
    local bases = {}
    for i, h in ipairs(G.hb) do
        if not pris[i] and Correspond(h.nom, MOTIFS.queue) then
            local cle = string.gsub(h.nom, "%d$", "")
            local seg = tonumber(string.match(h.nom, "(%d)$") or "9") or 9
            if not bases[cle] or seg < bases[cle].seg then bases[cle] = { i = i, seg = seg } end
        end
    end
    local lq = {}
    for _, x in pairs(bases) do lq[#lq + 1] = x.i end
    table.sort(lq, function(x, y) return G.hb[x].vol > G.hb[y].vol end)
    for k = 1, math.min(2, #lq) do Ajoute(lq[k], "queue") end          -- V5c : 2 queues au plus (6-9 chaînes, chacune lisible)
    G.ancres = A
    G.ok_hb = #A >= 3
    -- empreinte au sol (rayon horizontal des hitbox autour de l'origine)
    G.Rf = G.H * 0.35
    for _, h in ipairs(G.hb) do
        local c, ax, r = HitboxMonde(ent, h)
        if c then
            local d = Vector(c.x - o.x, c.y - o.y, 0):Length() + (r or 0)
            if d > G.Rf then G.Rf = d end
        end
    end
    local tri = {}
    for i, h in ipairs(G.hb) do tri[#tri + 1] = i end
    table.sort(tri, function(x, y) return G.hb[x].vol > G.hb[y].vol end)
    G.hb_ame = {}
    for i = 1, math.min(50, #tri) do G.hb_ame[i] = tri[i] end
    local h1 = G.hb[A[1] and A[1].hb or 1]
    if h1 then
        local M = ent:GetBoneMatrix(h1.os)
        local c, ax, r, lg = HitboxMonde(ent, h1)
        print(string.format("[fuinjutsu] hitbox %s : mn %s mx %s k %.2f echelle matrice %s -> rayon %.1f long %.1f", h1.nom, tostring(h1.mn),
            tostring(h1.mx), h1.k, tostring(M and M:GetScale()), r or -1, lg or -1))
        G.diag = string.format("hb %s mn %s mx %s k %.2f sc %s r %.1f L %.1f", h1.nom, tostring(h1.mn), tostring(h1.mx), h1.k,
            tostring(M and M:GetScale()), r or -1, lg or -1)
    end
    local noms = {}
    for _, x in ipairs(A) do noms[#noms + 1] = x.quoi .. "=" .. (G.hb[x.hb] and G.hb[x.hb].nom or "?") end
    print(string.format("[fuinjutsu] analyse %s : H %.0f, echelle %.2f, %d hitbox, ancres %s, machoires %d, lacet %.0f, tete_local %s",
        ent:GetModel(), G.H, G.gs, #G.hb, table.concat(noms, ", "), #G.mach, G.lacet_local, tostring(G.tete_local)))
    -- largeur du maillon : proportionnelle à la taille du bijū
    G.w = Clamp(G.H / 28, 8, 40)
    return G
end

-- ancre en monde (centre, axe, rayon) ; repli sur la boîte si pas de hitbox
local function Ancre(G, an)
    local h = an.hb and G.hb[an.hb]
    if h then
        local c, a, r = HitboxMonde(G.ent, h)
        if c then return c, a, max(r, G.w * 0.8) end
    end
    local ent = G.ent
    local o = ent:GetPos()
    local z = ({ cou = 0.72, corps = 0.45, corps2 = 0.35, membre = 0.2, queue = 0.3 })[an.quoi] or 0.4
    local av = ({ cou = 0.25, corps = 0, corps2 = -0.2, membre = 0.15, queue = -0.45 })[an.quoi] or 0
    return o + Z * G.H * z + G.avant * G.H * av, G.droite, G.H * 0.18
end

-- section de l'ancre (repli : cercle)
local function Section(G, an)
    local h = an.hb and G.hb[an.hb]
    if h then
        local c, al, u1, a1, u2, a2, lg = HitboxEllipse(G.ent, h)
        if c then return c, al, u1, max(a1, G.w * 0.6), u2, max(a2, G.w * 0.6), max(lg, G.w * 3) end
    end
    local C, ax, r = Ancre(G, an)
    local u1 = ax:Cross(Z)
    if u1:Length() < 0.1 then u1 = G.droite end
    u1:Normalize()
    local u2 = ax:Cross(u1)
    return C, ax, u1, r, u2, r, r * 2
end

-- V5c-2 : rayon RÉEL du maillage autour de chaque partie enchaînée (facteur sur les demi-axes de la boîte de collision)
local function Centile(t, q)
    if #t == 0 then return end
    table.sort(t)
    return t[math.max(1, math.min(#t, math.floor(#t * q + 0.5)))]
end
-- 06/12 (optimisation) : util.GetModelMeshes d'un bijū = gros pic (tables de dizaines de milliers de sommets + ramasse-miettes)
-- a CHAQUE scellement. Le resultat ne depend que du modele (maillage, poses de reference, boites des hitbox du set 0) et des
-- parties demandees : garde par modele + parties, rendu en copie. Un resultat vide (modele pas encore charge) n'est pas garde.
local RAYONS = {}
local RayonsCalcul
function F.RayonsMaillage(ent, G, hbs)
    local cle = tostring(ent:GetModel()) .. "|" .. table.concat(hbs, ",")
    local res = RAYONS[cle]
    if not res then
        res = RayonsCalcul(ent, G, hbs)
        if next(res) then RAYONS[cle] = res end
    end
    local copie = {}
    for k, v in pairs(res) do copie[k] = v end
    return copie
end
function RayonsCalcul(ent, G, hbs)
    local ok, meshes, poses = pcall(util.GetModelMeshes, ent:GetModel(), 0)
    if not ok or not meshes or not poses then return {} end
    local voulu = {}
    for _, i in ipairs(hbs) do local h = G.hb[i] if h then voulu[h.os] = voulu[h.os] or {} table.insert(voulu[h.os], i) end end
    -- sommets pesés (>= 0,5) sur les os voulus (positions du modèle, pose de référence)
    local parOs = {}
    for _, m in ipairs(meshes) do
        for _, v in ipairs(m.verticies or m.triangles or {}) do
            for _, wgt in ipairs(v.weights or {}) do
                if voulu[wgt.bone] and wgt.weight >= 0.5 then
                    local L_ = parOs[wgt.bone] or {}
                    parOs[wgt.bone] = L_
                    if #L_ < 6000 then L_[#L_ + 1] = v.pos end
                    break
                end
            end
        end
    end
    local res = {}
    for os, liste in pairs(parOs) do
        -- repère de l'os : matrice de pose (ou son inverse) ; on garde celle qui ramène les sommets près de la boîte
        local bp = poses[os] or poses[os + 1]
        local cands = {}
        if bp and bp.matrix then
            cands[1] = bp.matrix
            local inv = bp.matrix:GetInverse()
            if inv then cands[2] = inv end
        end
        for _, i in ipairs(voulu[os]) do
            local h = G.hb[i]
            local cL = (h.mn + h.mx) * 0.5
            local best, bestE
            for _, M in ipairs(cands) do
                local rho, err, n = {}, 0, 0
                for _, p in ipairs(liste) do
                    local v = M * p
                    local ax = (v[h.il] - cL[h.il]) / math.max(h.ex[h.il], 0.01)
                    local x = (v[h.o1] - cL[h.o1]) / math.max(h.ex[h.o1], 0.01)
                    local y = (v[h.o2] - cL[h.o2]) / math.max(h.ex[h.o2], 0.01)
                    err = err + math.min(math.abs(ax), 3) + math.min(math.sqrt(x * x + y * y), 3)
                    n = n + 1
                    if math.abs(ax) < 0.6 then rho[#rho + 1] = math.sqrt(x * x + y * y) end
                end
                err = err / math.max(n, 1)
                if #rho >= 12 and (not bestE or err < bestE) then best, bestE = rho, err end
            end
            local kR = best and Centile(best, 0.92)
            if kR and kR > 0.55 and kR < 1.8 then res[i] = kR end
        end
    end
    return res
end

-- ------------------------------------------------------------------ lancement côté client
local function Preparer(a)
    local G = F.Analyser(a.biju)
    a.G = G
    a.couleur = F.CouleurModele(a.biju:GetModel())
    a.em = ParticleEmitter(a.biju:GetPos(), false)
    a.ch = {}
    local w = G.w
    -- chaînes du sol : une par ancre, côtés alternés
    if not G.ok_hb then
        G.ancres = { { quoi = "cou" }, { quoi = "corps" }, { quoi = "corps2" }, { quoi = "membre" }, { quoi = "queue" } }
    end
    -- épaisseur et tours selon la taille de la partie ; spire étalée sur ~65 % de sa longueur
    local function Mesure(ch)
        local C, ax, u1, a1, u2, a2, lg = Section(G, ch.an)
        local rp = min(a1, a2)
        local q = ch.an.quoi
        ch.w = Clamp(rp * 0.22, G.w * 0.75, G.w * 1.10)                -- V5c : plus épais (chaque maillon lisible de loin)
        if q == "corps" or q == "corps2" or q == "x" then                -- X sur le torse : un demi-tour en diagonale
            ch.tours = 0.5
            ch.span = lg * 0.75
        elseif q == "queue" then                                         -- queue : tours ESPACÉS à la base de la queue (réf. 5)
            ch.tours = 2.5
            ch.span = max(lg * 0.6, ch.tours * ch.w * 2.6)
        else                                                             -- V5c : cou, poignets, chevilles : spires aux tours SÉPARÉS
            ch.tours = (q == "cou") and 3.5 or 3.5
            ch.span = min(lg * 0.8, ch.tours * ch.w * 1.7)
        end
        return C, ax, u1, a1, u2, a2
    end
    local anCorps
    for _, an in ipairs(G.ancres) do if an.quoi == "corps" then anCorps = an end end
    for i, an0 in ipairs(G.ancres) do
        local an = an0
        if an0.quoi == "corps2" and anCorps then an = { hb = anCorps.hb, quoi = "x" } end      -- V4 : 2e branche du X
        local ch = { type = "sol", an = an, td = T.chaines + (#a.ch) * T.ecart, vol = T.vol * (0.9 + 0.2 * Hash(i)),
                     sens = (Hash(i + 7) > 0.5) and 1 or -1, ph = Hash(i + 3) * 6.28 }
        local C, ax, u1, a1, u2, a2 = Mesure(ch)
        local p = ax:Cross(Z)
        p.z = 0
        if p:Length() < 0.3 then p = Vector(G.droite.x, G.droite.y, 0) end
        p:Normalize()
        local sg = (i % 2 == 0) and 1 or -1
        local D = max(a1, a2) + Clamp(G.H * 0.42, 90, 1100)
        ch.p = p * sg
        ch.S = Sol(C + ch.p * D)
        ch.E = Sol(C - ch.p * D)
        a.ch[#a.ch + 1] = ch
    end
    -- V5c-2 : rayon réel du maillage de chaque partie enchaînée
    local hbs = {}
    for _, ch in ipairs(a.ch) do if ch.an and ch.an.hb then hbs[#hbs + 1] = ch.an.hb end end
    local okR, KR = pcall(F.RayonsMaillage, a.biju, G, hbs)
    KR = okR and KR or {}
    local diag = {}
    for _, ch in ipairs(a.ch) do
        ch.kR = ch.an and ch.an.hb and KR[ch.an.hb]
        diag[#diag + 1] = (ch.an and ch.an.quoi or "?") .. "=" .. (ch.kR and string.format("%.2f", ch.kR) or "-")
    end
    print("[fuinjutsu] rayons du maillage : " .. table.concat(diag, " "))
    -- 2 chaînes du dos du lanceur (cou et corps) : V4 retirées (moins de chaînes, chacune lisible)
    if false and IsValid(a.ply) and a.ply ~= a.biju then
        for k, quoi in ipairs({ "corps", "corps2" }) do
            local an
            for _, x in ipairs(G.ancres) do if x.quoi == quoi then an = x break end end
            if an then
                local ch = { type = "dos", an = an, td = T.chaines + 0.05 + k * 0.12, vol = T.vol * 1.15,
                             sens = k == 1 and 1 or -1, ph = k * 2.1, cote = k == 1 and 1 or -1 }
                local C, ax, u1, a1, u2, a2 = Mesure(ch)
                local d = C - a.ply:GetPos()
                d.z = 0
                d:Normalize()
                local D = max(a1, a2) + Clamp(G.H * 0.42, 90, 1100)
                ch.p = -d
                ch.E = Sol(C + d * D)
                a.ch[#a.ch + 1] = ch
            end
        end
    end
    -- V6 (Toshi : « le sceau doit être en dessous du bijū ») : sceau CENTRÉ SOUS LE BIJŪ COUCHÉ (spirale sous son ventre), la
    -- couronne déborde tout autour du corps ; orienté vers le lanceur (le tracé part de ses mains) ; les chaînes sortent de la couronne
    local Cb0 = Sol(a.biju:GetPos())
    local ob = a.biju:GetPos()
    local Ach = G.chute and G.chute.A or 0
    local piv = ob + G.avant * G.xf
    local pts = {}
    for _, h in ipairs(G.hb) do
        local c, ax, r, lg = HitboxMonde(a.biju, h)
        if c and not string.find(string.lower(h.nom or ""), "tail", 1, true) then       -- V7 : sans les queues
            for _, q in ipairs({ c, c + ax * (lg * 0.45), c - ax * (lg * 0.45) }) do
                if Ach > 0 then q = piv + Rot(q - piv, G.droite, Ach * G.sgB) end
                pts[#pts + 1] = { q, (r or 0) * 0.7 }
            end
        end
    end
    local f0, f1, d0, d1 = -G.H * 0.2, G.H * 0.2, -G.H * 0.2, G.H * 0.2
    for _, q in ipairs(pts) do
        local d = q[1] - ob
        local px, py = d:Dot(G.avant), d:Dot(G.droite)
        f0, f1 = min(f0, px - q[2]), max(f1, px + q[2])
        d0, d1 = min(d0, py - q[2]), max(d1, py + q[2])
    end
    local Cc = ob + G.avant * ((f0 + f1) * 0.5) + G.droite * ((d0 + d1) * 0.5)
    local rc = G.H * 0.4
    for _, q in ipairs(pts) do
        local d = q[1] - Cc
        d.z = 0
        rc = max(rc, d:Length() + q[2] * 0.8)
    end
    local Cs = Sol(Cc)
    a.Cc, a.rc = Cs, rc
    local vl = IsValid(a.ply) and (a.ply:GetPos() - Cs) or (-G.avant * G.H)
    vl.z = 0
    local Dcb = vl:Length()
    local ev = Dcb > 1 and vl / Dcb or -G.avant
    local R = rc / 0.58                      -- couronne (0,58 R -> R) hors du corps couché, spirale (0,51 R) sous son ventre
    local x = (Cs - Cb0):Length()
    print(string.format("[fuinjutsu] sceau V6 : centre a %.0f u du bijū, corps couché rayon %.0f, R %.0f, lanceur a %.0f (%.2f R)", x, rc, R,
        Dcb, Dcb / R))
    local eu = ev:Cross(Z)
    local sc = { C = Cs, R = R, ev = ev, eu = eu, grille = {} }
    local NG = 28
    -- 08/12 (optimisation) : 841 traces : une seule table de trace et de résultat, départ / arrivée / point calculés en place
    -- (TraceLine lit start / endpos aussitôt) : mêmes opérations dans le même ordre, mêmes points
    local VM = F._opt.VM
    local vSet, vMul, vAdd, vSub = VM.Set, VM.Mul, VM.Add, VM.Sub
    local pp, q, z300, z1200, z16 = Vector(), Vector(), Z * 300, Z * 1200, Z * 1.6
    local st, en = Vector(), Vector()
    local res = {}
    local trq = { start = st, endpos = en, mask = MASK_SOLID_BRUSHONLY, output = res }
    for iy = 0, NG do
        sc.grille[iy] = {}
        for ix = 0, NG do
            local x, y = (ix / NG - 0.5) * 2 * R, (iy / NG - 0.5) * 2 * R
            vSet(pp, Cs) vSet(q, eu) vMul(q, x) vAdd(pp, q) vSet(q, ev) vMul(q, y) vAdd(pp, q)        -- Cs + eu * x + ev * y
            vSet(st, pp) vAdd(st, z300)                                                              -- pp + Z * 300
            vSet(en, pp) vSub(en, z1200)                                                             -- pp - Z * 1200
            util.TraceLine(trq)
            local p = Vector(res.Hit and res.HitPos or pp) vAdd(p, z16)                              -- (HitPos ou pp) + Z * 1.6
            sc.grille[iy][ix] = { p, ix / NG, iy / NG }
        end
    end
    a.sol = sc
    sc.x = x
    local Rs = R * 0.80               -- V6 : les chaînes sortent de la couronne, tout autour
    local function SurAnneau(pt, dec)
        local d = pt - Cs
        d.z = 0
        if d:Length() < 1 then d = Vector(ev.x, ev.y, 0) end
        d:Normalize()
        if dec then d = Rot(d, Z, dec) end
        return Sol(Cs + d * Rs)
    end
    for _, ch in ipairs(a.ch) do
        if ch.type == "dos" then
            ch.type = "sol"
            ch.S = SurAnneau(Cb0 + ev * 100, (ch.cote or 1) * 35)
            ch.E = SurAnneau(Cb0 - ev * 100, -(ch.cote or 1) * 30)
            ch.p = (ch.S - Cb0):GetNormalized()
        else
            -- V5c (réf. Kurama) : la chaîne DESCEND du côté de la partie liée vers la couronne (position couchée prévue), jamais
            -- au-dessus du corps ; bande du torse : de part et d'autre, en diagonale (X)
            local Cl, ax0 = Ancre(G, ch.an)
            local _, axS = Section(G, ch.an)
            if Ach > 0 then Cl = piv + Rot(Cl - piv, G.droite, Ach * G.sgB) axS = Rot(axS, G.droite, Ach * G.sgB) end
            local o = Cl - Cs
            o.z = 0
            local q = ch.an.quoi
            local dS, dE
            local lat = Vector(ch.p.x, ch.p.y, 0)
            if lat:Length() < 0.1 then lat = Vector(eu.x, eu.y, 0) end
            lat:Normalize()
            if q == "corps" or q == "x" or o:Length() < rc * 0.25 then
                local tw = (q == "x") and -30 or 30
                dS, dE = Rot(lat, Z, tw), Rot(-lat, Z, tw)
            elseif q == "cou" then
                o:Normalize()
                dS, dE = Rot(o, Z, 34), Rot(o, Z, -34)
            else                                                         -- V5c-3 : membre / queue : UNE chaîne, droit vers l'extérieur
                o:Normalize()
                ch.unBout = true
                dS = Rot(o, Z, (Hash(#a.ch + ch.ph) - 0.5) * 24)
                dE = dS
            end
            local axh = Vector(axS.x, axS.y, 0)
            if not ch.unBout and (dS - dE):Dot(axh) > 0 then dS, dE = dE, dS end   -- entrée de la spire côté -axe (début de la spire)
            local hC = max(0, Cl.z - Cs.z)
            local dh = (Cl - Cs)
            dh.z = 0
            local rad = Clamp(dh:Length() + hC * 2.2, Rs * 0.9, R * 1.15)       -- V5c-3 : plus loin = lignes plus basses
            ch.S = Sol(Cs + dS * rad)
            ch.E = (not ch.unBout) and Sol(Cs + dE * rad) or nil
            ch.p = dS
        end
    end
    if a.gedo and F.GEDO and F.GEDO.PreparerChaines then F.GEDO.PreparerChaines(a) end     -- 01/12 : chaînes de la bouche
    a.P, a.cum = {}, {}
    a.trace = {}
end

-- maillage plat du sceau collé au sol (grille tracée une fois), coordonnées de texture : bas = côté lanceur
-- 08/12 (optimisation) : plus de table par quad (784 par appel, 4 ou 5 appels par image) ; mêmes sommets dans le même ordre
local function GrilleSol(sc, col)
    local g = sc.grille
    local NG = #g
    local cr, cg, cb, ca = col.r, col.g, col.b, col.a or 255
    local mPos, mTex, mCol, mAdv = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
    mesh.Begin(MATERIAL_QUADS, NG * NG)
    for iy = 0, NG - 1 do
        local r0, r1 = g[iy], g[iy + 1]
        for ix = 0, NG - 1 do
            local q = r0[ix]
            mPos(q[1]) mTex(0, q[2], q[3]) mCol(cr, cg, cb, ca) mAdv()      -- v = 1 côté lanceur : le tracé part de lui
            q = r0[ix + 1]
            mPos(q[1]) mTex(0, q[2], q[3]) mCol(cr, cg, cb, ca) mAdv()
            q = r1[ix + 1]
            mPos(q[1]) mTex(0, q[2], q[3]) mCol(cr, cg, cb, ca) mAdv()
            q = r1[ix]
            mPos(q[1]) mTex(0, q[2], q[3]) mCol(cr, cg, cb, ca) mAdv()
        end
    end
    mesh.End()
end
local function DessinerSceauSol(a, t)
    if a.gedo then return end                                               -- 01/12 : statue Gedō Mazō : pas de sceau au sol
    local sc = a.sol
    if not sc or t < T.sol then return end
    local pr = Lisse(L(T.sol, T.sol + 1.25, t))
    local fl = t >= (T.impact or T.tension) and exp(-(t - (T.impact or T.tension)) * 2.2) or 0
    local fin = 1 - Lisse(L(T.fin - 1.8, T.fin - 0.2, t))          -- relecture : s'éteint en 1,6 s (avant 1 s)
    local k = (0.85 + 0.25 * sin(t * 5)) * fin + 0.25 * fl
    if a.lib then                                                      -- 30/11 LIBÉRATION : fissuré, il scintille, flambe et s'éteint
        local tl = t - a.lib.t
        if tl >= F.TL.eclate + 0.10 then return end
        if tl >= F.TL.eclate then k = 2.2
        elseif tl >= F.TL.fissure then k = k * (0.62 + 0.38 * abs(sin(tl * 23))) * (1 - 0.35 * L(F.TL.fissure, F.TL.eclate, tl)) end
    end
    if k <= 0.01 then return end
    local partiel = pr < 0.999
    if partiel then
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(1)
        render.SetStencilTestMask(1)
        render.SetStencilReferenceValue(1)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        MAT.sol_ordre:SetFloat("$alphatestreference", Clamp(1 - 0.97 * pr - 0.004, 0.003, 0.999))
        render.OverrideColorWriteEnable(true, false)
        render.OverrideDepthEnable(true, false)
        render.SetMaterial(MAT.sol_ordre)
        GrilleSol(sc, color_white)
        render.OverrideDepthEnable(false, false)
        render.OverrideColorWriteEnable(false, false)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
    end
    local H = F.CHAINE.halo
    if MAT.sol_ombre then
        render.SetMaterial(MAT.sol_ombre)
        local al = 200 * min(1, fin + fl)
        if al == 200 then
            -- 08/12 (optimisation) : l'ombre est de couleur FIXE (20, 12, 4, 200) jusqu'à 1,8 s de la fin : maillage gardé (IMesh, construit
            -- une fois, mêmes sommets ; chaque quad = ses 2 triangles, comme le moteur dessine un quad) au lieu de 12 544 appels mesh.* par image
            local im = sc.imOmbre
            if not im then
                im = Mesh(MAT.sol_ombre)
                local g = sc.grille
                local NG = #g
                local mPos, mTex, mCol, mAdv = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
                mesh.Begin(im, MATERIAL_TRIANGLES, NG * NG * 2)
                for iy = 0, NG - 1 do
                    local r0, r1 = g[iy], g[iy + 1]
                    for ix = 0, NG - 1 do
                        local a_, b_, c_, d_ = r0[ix], r0[ix + 1], r1[ix + 1], r1[ix]
                        mPos(a_[1]) mTex(0, a_[2], a_[3]) mCol(20, 12, 4, 200) mAdv()
                        mPos(b_[1]) mTex(0, b_[2], b_[3]) mCol(20, 12, 4, 200) mAdv()
                        mPos(c_[1]) mTex(0, c_[2], c_[3]) mCol(20, 12, 4, 200) mAdv()
                        mPos(a_[1]) mTex(0, a_[2], a_[3]) mCol(20, 12, 4, 200) mAdv()
                        mPos(c_[1]) mTex(0, c_[2], c_[3]) mCol(20, 12, 4, 200) mAdv()
                        mPos(d_[1]) mTex(0, d_[2], d_[3]) mCol(20, 12, 4, 200) mAdv()
                    end
                end
                mesh.End()
                sc.imOmbre = im
            end
            im:Draw()
        else
            GrilleSol(sc, Color(20, 12, 4, al))
        end
    end
    -- V6 : or (plus de crème qui tourne au blanc) ; à l'impact le halo doré flambe, le trait ne blanchit pas
    render.SetMaterial(MAT.sol_flou)
    GrilleSol(sc, Col(H, min(1, 0.40 * k + 0.75 * fl)))
    render.SetMaterial(MAT.sol)
    GrilleSol(sc, Col(Color(255, 186, 84), min(1, 0.95 * k)))
    GrilleSol(sc, Col(Color(255, 214, 130), min(1, 0.14 * k)))
    if partiel then render.SetStencilEnable(false) end
end

function F.Commencer(ply, biju, hote, t0)
    local a = F.ACT[biju]
    if a then F.Nettoyer(biju) end
    a = { ply = ply, biju = biju, hote = hote, t0 = t0 }
    a.gedo = F.GEDO and F.GEDO.De and F.GEDO.De(biju) or nil            -- 01/12 : scellement Akatsuki (statue Gedō Mazō)
    a.Tg = a.gedo and F.GEDO.Minutage and F.GEDO.Minutage() or nil     -- 01/12 V3 : minutage de la statue (elle le mange)
    if F.PRE and F.PRE[biju] then a.cine = F.PRE[biju].cine end         -- cinématique commune : suite de celle des mudras
    F.ACT[biju] = a
    if biju:GetClass() ~= "ark_fuinjutsu_biju" then
        a.ro = biju.RenderOverride or false
        biju.RenderOverride = function(s, fl) F.DessinerBiju(s, fl, nil) end
    end
end

-- 30/11 CLASH JOUABLE : état du duel envoyé par le serveur (salve, appuis de chaque côté, gagnants des salves, issue)
net.Receive("ArkFuinjutsuClash", function()
    local biju = net.ReadEntity()
    local sv, nL, nB = net.ReadUInt(3), net.ReadUInt(10), net.ReadUInt(10)
    local res, issue, ouvert = net.ReadString(), net.ReadString(), net.ReadBool()
    local a = IsValid(biju) and F.ACT[biju]
    if not a then return end
    local cl = a.cl or {}
    a.cl = cl
    if sv ~= cl.svS then cl.svS, cl.tSalve = sv, CurTime() - a.t0 end
    cl.nL, cl.nB, cl.ouvert = nL, nB, ouvert
    cl.issue = issue ~= "" and issue or nil
    local R = {}
    for i = 1, #res do R[i] = string.sub(res, i, i) end
    cl.res = R
end)
-- 30/11 LIBÉRATION : le bijū a gagné le clash ; la séquence (F.TL) part de l'instant tl du scellement
net.Receive("ArkFuinjutsuLibere", function()
    local biju = net.ReadEntity()
    local tl = net.ReadFloat()
    local a = IsValid(biju) and F.ACT[biju]
    if not a then return end
    a.lib = { t = tl, av0 = (a.cl and a.cl.av) or (F.Clash(tl, a)) }
    print(string.format("[fuinjutsu] liberation a t %.2f (ame a %.2f)", tl, a.lib.av0 or -1))
end)
-- lissage du duel (une fois par image) : rapport lanceur / bijū, avant de l'âme, tension, résistance
function F.MajClash(a, t, dt)
    local cl = a.cl
    if not cl then return end
    local nL, nB = cl.nL or 0, cl.nB or 0
    local p = (nL + 3) / (nL + nB + 6)
    cl.p = cl.p and (cl.p + (p - cl.p) * (1 - exp(-dt * 6))) or p
    local av, tens, res, sv, vit = F.ClashCible(t, cl)
    cl.av = cl.av and (cl.av + (av - cl.av) * (1 - exp(-dt * vit))) or av
    cl.tens = (cl.tens or 0) + (tens - (cl.tens or 0)) * (1 - exp(-dt * 8))
    cl.resi = (cl.resi or 0) + (res - (cl.resi or 0)) * (1 - exp(-dt * 8))
    cl.sv = sv
end
net.Receive("ArkFuinjutsu", function()
    local ply, biju, hote, t0 = net.ReadEntity(), net.ReadEntity(), net.ReadEntity(), net.ReadFloat()
    if IsValid(biju) then F.Commencer(ply, biju, hote, t0) end
end)

function F.Nettoyer(biju)
    if F.PRE then F.PRE[biju] = nil end
    local a = F.ACT[biju]
    if not a then return end
    F.ACT[biju] = nil
    if IsValid(biju) then
        if a.G then for _, m in ipairs(a.G.mach) do biju:ManipulateBoneAngles(m.os, angle_zero) end end
        if a.G then for _, m in ipairs(a.G.tetebas or {}) do biju:ManipulateBoneAngles(m.os, angle_zero) end end
        if a.G then for _, m in ipairs(a.G.allonge or {}) do biju:ManipulateBoneAngles(m.os, angle_zero) end end
        if a.G then for _, q in ipairs(a.G.queues or {}) do for _, b in ipairs(q.os) do biju:ManipulateBoneAngles(b, angle_zero) end end end
        if a.G then for _, i in ipairs(a.G.osEff or {}) do biju:ManipulateBoneScale(i, Vector(1, 1, 1)) end end
        if a.miettes then for _, m in ipairs(a.miettes) do biju:ManipulateBoneScale(m.os, Vector(1, 1, 1)) end end
        if a.baveCachee then biju:SetSubMaterial() end
        if IsValid(a.ame2) then a.ame2:Remove() end
        if IsValid(a.tete) then a.tete:Remove() end
        biju:SetRenderOrigin(nil)
        if a.G and a.G.racine then biju:ManipulateBonePosition(a.G.racine.os, vector_origin) end
        if a.ro ~= nil then biju.RenderOverride = a.ro or nil end
        biju:DisableMatrix("RenderMultiply")
    end
    if IsValid(a.ame) then a.ame:Remove() end
    if a.sol and a.sol.imOmbre then a.sol.imOmbre:Destroy() a.sol.imOmbre = nil end      -- 08/12 : maillage gardé de l'ombre du sceau
    for _, ch in ipairs(a.ch or {}) do
        for _, cs in pairs(ch.mdl or {}) do if IsValid(cs) then cs:Remove() end end
        if IsValid(ch.pointe) then ch.pointe:Remove() end
    end
    if a.em then a.em:Finish() end
end

function F.Etat(biju) return F.ACT[biju] end

-- ------------------------------------------------------------------ chemin d'une chaîne (points en monde, longueurs cumulées)
local function Bezier2(p0, c, p1, u) local v = 1 - u return p0 * (v * v) + c * (2 * v * u) + p1 * (u * u) end

-- mou (1 = arcs bombés en vol, 0 = tendue) et vibration après la tension
local function Mou(t)
    if t < T.tension then return 1 - 0.45 * Lisse(L(T.resiste or T.tension, (T.resiste or T.tension) + 0.3, t)) end
    local k = (t - T.tension) / 0.16
    if k < 1 then return 0.55 - 0.77 * Lisse(k) end
    return -0.22 * exp(-(t - T.tension - 0.16) * 6) * cos((t - T.tension - 0.16) * 14)   -- rebond puis tendue
end

local function Chemin(a, ch, t)
    if ch.type == "gedo" and F.GEDO and F.GEDO.CheminCollier then        -- 02/12 V5 : statue : collier au cou + brin tendu
        local n_, Lt_, S_ = F.GEDO.CheminCollier(a, ch, t, a.P, a.cum)
        if n_ then return n_, Lt_, S_ end
    end
    local G, P, cum = a.G, a.P, a.cum
    local w = ch.w or G.w
    local C, ax, u1, a1, u2, a2 = Section(G, ch.an)
    -- 08/12 (optimisation) : la passe opaque (maillons) et la passe translucide (halos) demandent le même chemin dans la même image.
    -- Il ne dépend que de t, de la section (os à cet instant) et de la chaîne : mêmes entrées au bit près = même chemin, rendu tel quel.
    -- (Les os bougent entre les deux passes si le bijū est redescendu : alors la clé diffère et le chemin est recalculé.)
    local O = F._opt
    local garde = ch.type ~= "dos" and ch.type ~= "gedo"
    local fr, cx, cy, cz, ex, ey, ez, ux, uy, uz, vx, vy, vz
    if garde then
        fr = FrameNumber()
        cx, cy, cz = C:Unpack()
        ex, ey, ez = ax:Unpack()
        ux, uy, uz = u1:Unpack()
        vx, vy, vz = u2:Unpack()
        local K = ch._chK
        if K and K.f == fr and K.t == t and K[1] == cx and K[2] == cy and K[3] == cz and K[4] == ex and K[5] == ey and K[6] == ez
            and K[7] == ux and K[8] == uy and K[9] == uz and K[10] == vx and K[11] == vy and K[12] == vz and K[13] == a1 and K[14] == a2
            and rawequal(K.S, ch.S) and rawequal(K.E, ch.E) then
            local KP, KC, n = K.P, K.C, K.n
            for i = 1, n do P[i], cum[i] = KP[i], KC[i] end
            for i = n + 1, #P do P[i] = nil end
            for i = n + 1, #cum do cum[i] = nil end
            ch.iSp0, ch.iSp1, ch.LvC = K.iSp0, K.iSp1, K.LvC
            O.nCheminGarde = (O.nCheminGarde or 0) + 1
            return n, KC[n], K.Sr
        end
    end
    local r = max(a1, a2)
    local S
    if ch.type == "dos" then
        local ply = a.ply
        local ib = IsValid(ply) and ply:LookupBone("ValveBiped.Bip01_Spine2")
        local pb = ib and ply:GetBonePosition(ib) or (IsValid(ply) and ply:GetPos() + Z * 50 or C)
        local fy = IsValid(ply) and Angle(0, AngRendu(ply).y, 0) or angle_zero
        S = pb - fy:Forward() * 7 + fy:Right() * (3 * (ch.cote or 1)) + Z * 2
    elseif ch.type == "gedo" and F.GEDO and F.GEDO.SourceChaine then
        S = F.GEDO.SourceChaine(a, ch) or ch.S                              -- 01/12 : de la bouche de la statue
    else
        S = ch.S
    end
    local E = ch.E
    local tk = Lisse(L(T.tension, T.tension + 0.16, t))
    -- spire ELLIPTIQUE posée sur la peau : demi-axes de la section (la boîte englobe la forme : x 0,9) + demi-épaisseur du maillon
    local kR = ch.kR or 0.94                                          -- V5c-2 : rayon RÉEL du maillage (util.GetModelMeshes)
    local ra = a1 * (kR - 0.03 * tk) + w * 0.55                       -- V5c-3 : le maillon DEBOUT touche la peau (plus de « peigne »)
    local rb2 = a2 * (kR - 0.03 * tk) + w * 0.55
    local tours = ch.tours or 1.5
    local span = ch.span or (w * 2.6 * tours)
    if ch.an and ch.an.quoi ~= "corps" and ch.an.quoi ~= "x" then     -- V5c : spires LÂCHES à l'arrivée qui se SERRENT jusqu'à la tension
        local ser = Lisse(L(ch.td + ch.vol * 0.55, T.tension + 0.12, t))
        ra, rb2 = ra * (1.32 - 0.32 * ser), rb2 * (1.32 - 0.32 * ser)
    end
    local v1 = S - C
    local th0 = math.atan2(v1:Dot(u2) / rb2, v1:Dot(u1) / ra)
    local thE = th0                                                   -- V5c-3 : chaîne à un bout : nombre entier de tours
    if E then
        local v2 = E - C
        thE = math.atan2(v2:Dot(u2) / rb2, v2:Dot(u1) / ra)
    end
    local function Tot(s) return 2 * pi * floor(tours) + ((thE - th0) * s) % (2 * pi) end      -- V5c : sortie face à l'ancre E
    local sens = ch.sens
    if tours < 1 then                                                 -- V5c : bande : passe PAR-DESSUS le corps (milieu en haut)
        local function Hz(s) local m = th0 + s * Tot(s) * 0.5 return (u1 * (ra * cos(m)) + u2 * (rb2 * sin(m))).z end
        local z1, z2 = Hz(1), Hz(-1)
        local mrg = 0.3 * min(ra, rb2)
        if not ch.sensB then ch.sensB = z1 >= z2 and 1 or -1 end
        if ch.sensB == 1 and z2 > z1 + mrg then ch.sensB = -1 elseif ch.sensB == -1 and z1 > z2 + mrg then ch.sensB = 1 end
        sens = ch.sensB
    end
    local tot = Tot(sens)
    -- 08/12 : points construits EN PLACE (un seul Vector par point au lieu de 6 à 15) : mêmes opérations, même ordre
    local VM = O.VM
    local vSet, vMul, vAdd, vSub, vLen = VM.Set, VM.Mul, VM.Add, VM.Sub, VM.Length
    local q, q2 = O.q1, O.q2
    -- C + u1 * (ra * cos(ang)) + u2 * (rb2 * sin(ang)) + ax * (span * (f - 0.5))
    local function Sp(th, f)
        local ang = th0 + th * sens
        local p = Vector(C)
        vSet(q, u1) vMul(q, ra * cos(ang)) vAdd(p, q)
        vSet(q, u2) vMul(q, rb2 * sin(ang)) vAdd(p, q)
        vSet(q, ax) vMul(q, span * (f - 0.5)) vAdd(p, q)
        return p
    end
    local H0 = Sp(0, 0)
    local Hn = Sp(tot, 1)
    local rw = r
    local mou = Mou(t)
    -- ondulation qui court le long de la chaîne pendant qu'elle file (s'éteint à la tension)
    -- (08/12 : l'ondulation « ond » valait 0 en permanence : son terme, toujours nul, n'est plus ajouté)
    local vib = 0
    if t > T.tension then vib = w * 1.3 * exp(-(t - T.tension) * 4.0) * sin((t - T.tension) * 2 * pi * 11 + ch.ph) end
    if T.resiste and t > T.resiste and t < T.tension then          -- il tire : les chaînes tremblent
        vib = vib + w * 0.6 * sin(t * 2 * pi * 13 + ch.ph) * (0.55 + 0.45 * sin(t * 3.1 + ch.ph))
    end
    if t > T.plaque and t < T.biju_fin then
        local agc = F.Agitation(t, a)
        vib = vib + w * 0.18 * (0.25 + 3.0 * agc) * sin(t * 2 * pi * 7.3 + ch.ph) * (0.6 + 0.4 * sin(t * 1.7 + ch.ph))
        if F.Clash then                                               -- CLASH : chaînes tendues à bloc qui vibrent (fréquence haute)
            local _, _, tens, res = F.Clash(t, a)
            vib = vib + w * (0.55 * tens + 0.9 * res) * sin(t * 2 * pi * 14 + ch.ph * 2)
            if a.lib then vib = vib + w * 0.9 * sin(t * 2 * pi * 19 + ch.ph * 3) * (t < a.lib.t + F.TL.eclate and 1 or 0) end
        end
    end
    local n = 0
    -- arc 1 : de S (sous le sol ou dos du lanceur) à l'entrée de la spire
    if ch.type == "sol" then                                          -- S - Z * w * 3
        local p = Vector(S) vSet(q, Z) vMul(q, w) vMul(q, 3) vSub(p, q)
        n = n + 1 P[n] = p
    end
    local d1 = (H0 - S):Length()
    local side1 = (H0 - S):Cross(Z)
    if side1:Length() > 0.01 then side1:Normalize() end
    local c1 = (S + H0) * 0.5 + Z * (d1 * 0.32 * mou) + ch.p * (d1 * 0.10 * mou)
    if ch.type == "dos" then c1 = c1 + Z * d1 * 0.18 * mou + side1 * (d1 * 0.16 * (ch.cote or 1) * mou) end
    local n1 = ch.type == "dos" and 40 or 24
    local K1 = Z * cos(ch.ph) + side1 * sin(ch.ph)
    for i = 0, n1 - 1 do                                              -- Bezier2(S, c1, H0, u) + K1 * (vib * sin(pi * u))
        local u = i / n1
        local v = 1 - u
        local p = Vector(S) vMul(p, v * v)
        vSet(q, c1) vMul(q, 2 * v * u) vAdd(p, q)
        vSet(q, H0) vMul(q, u * u) vAdd(p, q)
        if vib ~= 0 then vSet(q, K1) vMul(q, vib * sin(pi * u)) vAdd(p, q) end
        n = n + 1 P[n] = p
    end
    -- spire autour de la partie du corps
    local n2 = floor(24 * tot / (2 * pi)) + 4
    ch.iSp0 = n + 1                                                   -- 30/11 : indices de la spire (chaîne qui casse : reste sur le corps)
    for i = 0, n2 do
        n = n + 1 P[n] = Sp(tot * i / n2, i / n2)
    end
    ch.iSp1 = n
    if not E then
        -- arc 2 : V5c-3 : rien pour une chaîne à un bout
        for i = n + 1, #P do P[i] = nil end
        cum[1] = 0
        for i = 2, n do vSet(q, P[i]) vSub(q, P[i - 1]) cum[i] = cum[i - 1] + vLen(q) end
        for i = n + 1, #cum do cum[i] = nil end
        local u0 = L(ch.td, ch.td + ch.vol, t)
        ch.LvC = cum[n] * (1 - (1 - u0) ^ 3.4)
    else
        -- arc 2 : de la sortie de la spire au sol (pointe plantée)
        local d2 = (E - Hn):Length()
        local side2 = (E - Hn):Cross(Z)
        if side2:Length() > 0.01 then side2:Normalize() end
        local c2 = (Hn + E) * 0.5 + Z * (d2 * 0.30 * mou) - ch.p * (d2 * 0.10 * mou)
        local K2 = Z * cos(ch.ph + 1) + side2 * sin(ch.ph + 1)
        for i = 1, 24 do                                              -- Bezier2(Hn, c2, E, u) + K2 * (vib * sin(pi * u))
            local u = i / 24
            local v = 1 - u
            local p = Vector(Hn) vMul(p, v * v)
            vSet(q, c2) vMul(q, 2 * v * u) vAdd(p, q)
            vSet(q, E) vMul(q, u * u) vAdd(p, q)
            if vib ~= 0 then vSet(q, K2) vMul(q, vib * sin(pi * u)) vAdd(p, q) end
            n = n + 1 P[n] = p
        end
        do                                                            -- E - Z * w * 4
            local p = Vector(E) vSet(q, Z) vMul(q, w) vMul(q, 4) vSub(p, q)
            n = n + 1 P[n] = p
        end
        for i = n + 1, #P do P[i] = nil end
        cum[1] = 0
        for i = 2, n do vSet(q, P[i]) vSub(q, P[i - 1]) cum[i] = cum[i - 1] + vLen(q) end
        for i = n + 1, #cum do cum[i] = nil end
        -- les maillons SUIVENT la pointe avec retard : onde qui part de la pointe et s'amortit vers l'arrière (fouet), tant qu'elle file
        local u = L(ch.td, ch.td + ch.vol, t)
        local Lt = cum[n]
        local Lv = Lt * (1 - (1 - u) ^ 3.4)
        local A = w * 2.6 * (1 - Lisse(L(0.75, 1.0, u)))
        if A > 0.05 and u > 0 then
            local lam = w * 26
            local Ld = w * 40
            local wt = t * 2 * pi * 3.2
            for i = 1, n do
                local d = Lv - cum[i]
                if d > 0 then
                    local env = (1 - exp(-d / (w * 4))) * exp(-d / Ld)
                    if env > 0.01 then
                        vSet(q, P[math.min(i + 1, n)]) vSub(q, P[math.max(i - 1, 1)])
                        local sd = q:Cross(Z)
                        if sd:LengthSqr() < 1e-4 then sd = Vector(1, 0, 0) end
                        sd:Normalize()
                        local o = sin(2 * pi * d / lam - wt + ch.ph) * A * env
                        local p = P[i]                                -- (point neuf de cet appel : modifié en place)
                        vSet(q2, sd) vMul(q2, o * 0.85) vAdd(p, q2)
                        vSet(q2, Z) vMul(q2, o * 0.5) vAdd(p, q2)
                    end
                end
            end
            for i = 2, n do vSet(q, P[i]) vSub(q, P[i - 1]) cum[i] = cum[i - 1] + vLen(q) end
            Lv = cum[n] * (1 - (1 - u) ^ 3.4)
        end
        ch.LvC = Lv
    end
    if garde then
        local K = ch._chK
        if not K then K = { P = {}, C = {} } ch._chK = K end
        K.f, K.t = fr, t
        K[1], K[2], K[3], K[4], K[5], K[6], K[7], K[8], K[9], K[10], K[11], K[12], K[13], K[14] = cx, cy, cz, ex, ey, ez, ux, uy, uz, vx, vy, vz, a1, a2
        K.S, K.E = ch.S, ch.E
        local KP, KC = K.P, K.C
        for i = 1, n do KP[i], KC[i] = P[i], cum[i] end
        for i = n + 1, #KP do KP[i], KC[i] = nil, nil end
        K.n, K.iSp0, K.iSp1, K.LvC, K.Sr = n, ch.iSp0, ch.iSp1, ch.LvC, S
        O.nCheminCalc = (O.nCheminCalc or 0) + 1
    end
    return n, cum[n], S
end

-- liste des maillons visibles d'une chaîne (position, angle, échelle) ; la pointe est en tête
local MAT_M = Matrix()
local function Maillons(a, ch, t, out)
    local G = a.G
    local w = ch.w or G.w
    -- V4c : rétraction : le trajet est FIGÉ au début du retrait (la statue s'effrite dessous), la chaîne glisse vers sa source
    local TT = a.Tg or T                                              -- 01/12 V3 : statue : rentrées pendant l'aspiration
    local retr = TT.retrait and t >= TT.retrait
    local n, Lt, S, P, cum
    if retr and ch.fix then
        n, Lt, S, P, cum = ch.fix.n, ch.fix.Lt, ch.fix.S, ch.fix.P, ch.fix.cum
    else
        n, Lt, S = Chemin(a, ch, t)
        P, cum = a.P, a.cum
        if retr then
            local P2, c2 = {}, {}
            for q = 1, n do P2[q] = Vector(P[q]) c2[q] = cum[q] end
            ch.fix = { n = n, Lt = Lt, S = S, P = P2, cum = c2, Lv = ch.LvC or ch.Lv or Lt }
            n, Lt, S, P, cum = ch.fix.n, ch.fix.Lt, ch.fix.S, ch.fix.P, ch.fix.cum
        end
    end
    ch.S_vu = S
    local u = L(ch.td, ch.td + ch.vol, t)
    local Lv = ch.LvC or Lt * Sort(u)
    if retr then Lv = ch.fix.Lv end
    ch.Lv, ch.Lt = Lv, Lt
    local pas = 0.8 * w
    local R = 0
    if retr then R = Lv * L(TT.retrait, TT.retrait_fin - 0.15, t) ^ 1.35 end    -- treuil : lent puis plus vite
    ch.LvR = Lv - R
    local i0 = R > 0 and math.ceil((R - pas * 0.5) / pas) or 0
    local k, i, s = 1, max(0, i0), pas * 0.5 + max(0, i0) * pas - R          -- maillon i : glissé de R vers la source
    local Lfin = Lv - R
    local nn
    local diss = TT.retrait and 0 or L(TT.chaines_fin, TT.chaines_fin + 1.25, t)
    local nb = floor(Lv / pas)
    local m = 0
    -- 08/12 (optimisation) : position et tangente calculées en place (même opérations, même ordre : mêmes valeurs) ; la position
    -- reste un Vector neuf (gardée dans la liste et dans ch.pMid), la tangente et le vecteur de travail sont réutilisés
    local O = F._opt
    local VM = O.VM
    local vSet, vMul, vAdd, vSub, vNorm, vDot = VM.Set, VM.Mul, VM.Add, VM.Sub, VM.Normalize, VM.Dot
    local tg, q = O.q3, O.q2
    while s <= Lfin and k < n do
        while k < n - 1 and cum[k + 1] < s do k = k + 1 end
        local seg = cum[k + 1] - cum[k]
        local f = seg > 0 and (s - cum[k]) / seg or 0
        local Pk, Pk1 = P[k], P[k + 1]
        local pos = Vector(Pk1) vSub(pos, Pk) vMul(pos, f) vAdd(pos, Pk)      -- P[k] + (P[k + 1] - P[k]) * f
        vSet(tg, Pk1) vSub(tg, Pk) vNorm(tg)                                  -- (P[k + 1] - P[k]):GetNormalized()
        if not nn then
            nn = tg:Cross(Z)
            if nn:LengthSqr() < 0.01 then nn = tg:Cross(Vector(1, 0, 0)) end
            nn:Normalize()
        end
        vSet(q, tg) vMul(q, vDot(nn, tg)) vSub(nn, q)                         -- nn = nn - tg * nn:Dot(tg)
        vNorm(nn)
        local up = (i % 2 == 0) and nn or tg:Cross(nn)
        local sc = w
        if diss > 0 then
            local th = (1 - i / max(nb, 1)) * 0.7 + Hash(i + ch.ph * 10) * 0.3
            local q = Clamp((diss - th * 0.85) / 0.12, 0, 1)
            sc = w * (1 - Lisse(q))
            if q > 0 and q < 1 and not ch.fait then ch.fait = {} end
            if q >= 1 and ch.fait and not ch.fait[i] and i % 3 == 0 then
                ch.fait[i] = true
                a.etincelles[#a.etincelles + 1] = pos
            end
        end
        if sc > 0.3 then
            m = m + 1
            local L_ = out[m] or {}
            out[m] = L_
            L_[1], L_[2], L_[3] = pos, tg:AngleEx(up), sc
        end
        i = i + 1
        s = s + pas
    end
    if m > 0 then                                         -- point de regard (gros plan du film)
        local q = out[math.max(1, floor(m * (ch.type == "dos" and 0.30 or 0.45)))]
        ch.pMid, ch.angMid = q[1], q[2]
    end
    -- pointe de lance en tête tant que la chaîne file (et pendant qu'elle se rétracte : elle rentre en dernier)
    ch.tete, ch.dir = nil, nil
    if u > 0 and u < 1 and not retr then                          -- V5 : plus de grosse pointe dorée pendant la rétraction
        local Lp = retr and Lfin or Lv
        local kk = 1
        while kk < n - 1 and cum[kk + 1] < Lp do kk = kk + 1 end
        local seg = cum[kk + 1] - cum[kk]
        local f = seg > 0 and (Lp - cum[kk]) / seg or 0
        local tg = P[kk + 1] - P[kk]
        tg:Normalize()
        ch.tete, ch.dir = P[kk] + (P[kk + 1] - P[kk]) * f, tg
        ch.up = nn or Z
    end
    return m
end

-- ------------------------------------------------------------------ bijū : plaqué, se débat, gueule, effacement en chakra
local function Ecrase(t)
    local ti = T.impact or T.tension
    if t < ti then return 0 end
    local k = (t - ti) / 0.10
    if k < 1 then return Lisse(k) end
    return 0.55 + 0.45 * exp(-(t - ti - 0.10) * 5)
end
-- V7 : une fois écrasé : agitation forte (~1,8 s), puis il se calme (respiration lourde), petits sursauts espacés et de plus en
-- plus faibles, puis immobile et soumis. Renvoie agitation (0..1) et respiration (0..1).
-- 30/11 CLASH JOUABLE : pendant chaque salve il résiste d'autant plus que le duel tourne pour lui (F.Clash : resiste) ; quand il gagne
-- une salve il se CABRE (F.Clash : cabré). Libération : il force à fond jusqu'à l'onde, puis plus rien (il est debout).
function F.Agitation(t, ac)
    local ti = T.impact or T.tension
    if t < ti then return 0, 0 end
    if ac and ac.lib then
        local tl = t - ac.lib.t
        if tl < F.TL.eclate then return 0.75, 0 end
        return 0.6 * (1 - Lisse(L(F.TL.eclate, F.TL.debout, tl))), 0
    end
    if T.petrif and t >= T.petrif then return 0, 0 end                -- V3 : pierre : plus aucun sursaut ni souffle
    local s = t - ti
    local a = s < 1.8 and 1 or exp(-(s - 1.8) * 1.8)
    if F.Clash then                                                    -- il tire contre les chaînes pendant chaque salve
        local _, _, tens, res, _, _, cab = F.Clash(t, ac)
        a = max(a, 0.22 * tens + 0.62 * res, 0.9 * cab)
    end
    if t >= (T.soumis or 1e9) then a = 0 end
    local so = Lisse(L(1.6, 2.4, s)) * (1 - 0.6 * Lisse(L(5.0, 6.5, s)))
    return a, so
end
-- V6 : pose de FORCE. th = bascule de tout le corps (deg, > 0 : l'avant plonge, < 0 : il se cabre), ea = couché (0..1),
-- rug = il rugit / tire (0..1). Il résiste, puis les chaînes l'arrachent : il accélère jusqu'au sol (u^3), rebondit, se débat.
local function Tire(s) return 0.75 + 0.35 * max(0, sin(s * 9.0)) ^ 2 + 0.12 * sin(s * 23) end
-- 30/11 LIBÉRATION : il rugit, l'avant se soulève d'un à-coup, il tire par à-coups pendant que les chaînes cassent une à une (il se
-- relève un peu plus à chaque chaîne), puis à l'onde il se REDRESSE d'un coup, se cabre et retombe debout ; 2e rugissement.
local function PoseLib(G, t, a)
    local TL = F.TL
    local tl = t - a.lib.t
    local A = G.chute and G.chute.A or 0
    local cab = G.chute and 9 or 6
    local nb = max(1, a.lib.nb or 9)
    local function Force(x)
        local fr = Clamp((x - TL.casse) / max(0.05, (nb - 1) * TL.ecart + 0.05), 0, 1)
        local j = Lisse(L(0, 0.30, x))
        local tir = 0.6 + 0.4 * sin(x * 9.5)
        return A - (G.chute and 16 or 10) * j - (G.chute and A * 0.30 or 4) * fr - 3 * tir * j, 1 - 0.25 * fr
    end
    if tl < TL.eclate then
        local th, ea = Force(tl)
        local rug = max(1 - Lisse(L(0.65, 1.15, tl)), 0.55)
        return th, ea, rug
    elseif tl < TL.debout then
        local th1, ea1 = Force(TL.eclate)
        local u = L(TL.eclate, TL.debout, tl)
        local th
        if u < 0.62 then th = th1 + (-cab * 1.5 - th1) * Sort(u / 0.62) else th = -cab * 1.5 * (1 - Lisse((u - 0.62) / 0.38)) end
        return th, ea1 * (1 - Lisse(L(0, 0.7, u))), 0.45 * (1 - u)
    end
    local k = 1 - Lisse(L(TL.debout, TL.fin - 0.5, tl))
    local rug = Lisse(L(TL.cri - 0.15, TL.cri + 0.08, tl)) * (1 - Lisse(L(TL.cri + 1.8, TL.cri + 2.4, tl)))     -- le CRI
    local leve = Lisse(L(TL.cri - 0.40, TL.cri + 0.05, tl)) * (1 - Lisse(L(TL.cri + 1.9, TL.cri + 2.5, tl)))
    local th = -2.5 * abs(sin((tl - TL.debout) * 4.2)) * k * exp(-(tl - TL.debout) * 1.5) - 6 * leve
    return th, 0, rug
end
F.PoseLib = PoseLib
local function PoseForce(G, t, a)
    if a and a.lib then return PoseLib(G, t, a) end
    local tr, ti = T.resiste or T.tension, T.impact or T.tension
    if t < tr or t >= T.biju_fin then return 0, 0, 0 end               -- V3 : la statue garde la pose couchée jusqu'à la poussière
    local A = G.chute and G.chute.A or 0
    local cab = G.chute and 9 or 6
    if t < T.tension then
        local r = Lisse(L(tr, tr + 0.30, t))
        return -cab * r * Tire(t - tr), 0, r * (1 - Lisse(L(T.tension - 0.25, T.tension, t)))
    end
    if t < ti then
        local u = L(T.tension, ti, t)
        local th0 = -cab * Tire(T.tension - tr)
        return th0 + (A - th0) * u * u * u, u * u, 0
    end
    local s2 = t - ti
    local reb = -max(A, 6) * 0.06 * sin(s2 * 20) * exp(-s2 * 8)
    local ag, so = F.Agitation(t, a)
    local lutte = -(G.chute and 3.5 or 2.2) * ag * max(0, sin(s2 * 7.5 - 0.8)) ^ 2
    local souffle = -(G.chute and 1.1 or 0.8) * so * (0.5 + 0.5 * sin(s2 * 2 * pi / 2.4))
    local cb = 0
    if F.Clash and a then local _, _, _, _, _, _, c = F.Clash(t, a) cb = c or 0 end      -- salve gagnée : il se cabre et rugit
    return A + reb + lutte + souffle - (G.chute and 15 or 9) * cb, 1, cb
end
F.PoseForce = PoseForce
local function Rugit(t)
    local tr, ti = T.resiste or T.tension, T.impact or T.tension
    local r = Lisse(L(tr + 0.02, tr + 0.25, t)) * (1 - Lisse(L(T.tension - 0.25, T.tension, t)))
    local r2 = Lisse(L(ti + 0.62, ti + 0.80, t)) * (1 - Lisse(L(ti + 1.30, ti + 1.70, t)))
    return max(r * (0.8 + 0.2 * sin(t * 13)), r2 * 0.55)
end
-- tout le corps tourné autour d'une arête au sol (avant si th > 0, arrière s'il se cabre), sans pencher de côté
local function Bascule(ent, G, th)
    -- base = pose RÉSEAU (GetPos / GetAngles client renvoient la pose de rendu déjà modifiée : la bascule se cumulait)
    local base = ent:GetNetworkAngles() + Angle(0, ent.yawfix or 0, 0)
    local o = ent:GetNetworkOrigin()
    if abs(th) < 0.01 then return base, o end
    local dy = G.yaw0 and math.NormalizeAngle(ent:GetNetworkAngles().y - G.yaw0) or 0      -- 30/11 : il s'est tourné (libération)
    local av, dr = G.avant, G.droite
    if abs(dy) > 0.01 then av, dr = Rot(G.avant, Z, dy), Rot(G.droite, Z, dy) end
    local piv = o + av * (th > 0 and G.xf or -G.xb)
    local deg = th * G.sgB
    local f, u = Rot(base:Forward(), dr, deg), Rot(base:Up(), dr, deg)
    return f:AngleEx(u), piv + Rot(o - piv, dr, deg)
end
local function Machoire(t)
    return Lisse(L(T.gueule, T.gueule + 0.35, t)) * (1 - Lisse(L(T.entree + 0.95, T.entree + 1.35, t)))
end
local function AlphaBiju(t) return 1 - Lisse(L(T.efface_biju, T.biju_fin, t)) end
local function VoileChakra(t) return Lisse(L(T.efface_biju - 0.35, T.efface_biju + 0.6, t)) * AlphaBiju(t) end

-- V7 : point le plus bas du corps (coins des boîtes des hitbox du corps, resserrés à 85 %), pose courante
local function BasCorps(ent, G)
    local zmin
    for _, h in ipairs(G.hbCorps or {}) do
        local M = ent:GetBoneMatrix(h.os)
        if M then
            -- point le plus bas de l'ellipsoïde inscrite dans la boîte (demi-axes resserrés à 90 %)
            local c = M * ((h.mn + h.mx) * 0.5 * h.k)
            local e = (h.mx - h.mn) * 0.5 * h.k * 0.9
            local o0 = M * Vector(0, 0, 0)
            local ux, uy, uz = M * Vector(1, 0, 0) - o0, M * Vector(0, 1, 0) - o0, M * Vector(0, 0, 1) - o0
            local dz = sqrt((e.x * ux.z) ^ 2 + (e.y * uy.z) ^ 2 + (e.z * uz.z) ^ 2)
            local zb = c.z - dz
            if not zmin or zb < zmin then zmin = zb end
        end
    end
    return zmin
end
-- V7 : queues À PLAT sur la pose courante (os déjà calculés SANS manipulation des queues) : chaque segment amené sur une pente qui
-- pose le bout au sol, rabattu vers l'arrière ; la base claque au sol quand il s'agite
local function QueuesAPlat(ent, G, ea, t, agm)
    local fwd = G.avant
    for _, q in ipairs(G.queues or {}) do
        local ch = q.os
        local P, Mx = {}, {}
        for n2, b in ipairs(ch) do
            local M = ent:GetBoneMatrix(b)
            if not M then P = nil break end
            P[n2], Mx[n2] = M:GetTranslation(), M
        end
        if P then
            local Lq = 0
            for n2 = 1, #ch - 1 do Lq = Lq + (P[n2 + 1] - P[n2]):Length() end
            local hq = P[1].z - G.sol
            local pente = -math.deg(math.asin(Clamp(hq / max(Lq, 1), 0, 0.85))) - 3
            local rots = {}
            for n2 = 1, #ch - 1 do
                local v = P[n2 + 1] - P[n2]
                for _, r in ipairs(rots) do v = Rot(v, r[1], r[2]) end
                v:Normalize()
                local hz = Vector(v.x, v.y, 0)
                if hz:Length() < 0.05 then hz = -fwd * 1 end
                hz:Normalize()
                hz = hz - fwd * 0.8
                hz.z = 0
                if hz:Length() < 0.05 then hz = -fwd * 1 end
                hz:Normalize()
                local tg = hz * cos(math.rad(pente)) + Z * sin(math.rad(pente))
                local ax = v:Cross(tg)
                local sn = ax:Length()
                if sn > 1e-3 then
                    ax:Normalize()
                    local ang = math.deg(math.atan2(sn, v:Dot(tg))) * ea
                    if n2 == 1 then ang = ang + agm * 16 * sin(t * 8 + q.ph) end
                    local axl = Vector(ax.x, ax.y, ax.z)
                    for r = #rots, 1, -1 do axl = Rot(axl, rots[r][1], -rots[r][2]) end
                    local M = Mx[n2]
                    local x, y, z = M:GetForward(), -M:GetRight(), M:GetUp()
                    x:Normalize() y:Normalize() z:Normalize()
                    local la = Vector(axl:Dot(x), axl:Dot(y), axl:Dot(z))
                    la:Normalize()
                    ent:ManipulateBoneAngles(ch[n2], Rot(Vector(1, 0, 0), la, ang):AngleEx(Rot(Vector(0, 0, 1), la, ang)))
                    rots[#rots + 1] = { ax, ang }
                end
            end
        end
    end
end

function F.DessinerBiju(ent, flags, trans)
    local a = F.ACT[ent]
    if not a or not a.G then
        if trans ~= true then ent:DrawModel(flags) end
        return
    end
    local G = a.G
    local t = CurTime() - a.t0
    -- gueule ouverte
    local j = max(Machoire(t), Rugit(t))
    local th, ea, rug = PoseForce(G, t, a)
    if a.gedo and F.GEDO and F.GEDO.PoseDebout then th, ea, rug = F.GEDO.PoseDebout(G, t, a, th, ea, rug) end   -- 02/12 V4 : debout
    local tlib = a.lib and (t - a.lib.t)
    if tlib then j = max(rug, 1 - Lisse(L(F.TL.ravale + 0.3, F.TL.ravale + 0.8, tlib))) else j = max(j, rug) end
    for _, m in ipairs(G.mach) do
        local ang = 0
        if j > 0 then ang = ((tlib and tlib > F.TL.cri - 0.3) and 46 or 30) * j * m.sens end
        if ang ~= 0 then
            local f, u = Rot(Vector(1, 0, 0), m.axe, ang), Rot(Vector(0, 0, 1), m.axe, ang)
            ent:ManipulateBoneAngles(m.os, f:AngleEx(u))
        else
            ent:ManipulateBoneAngles(m.os, angle_zero)
        end
    end
    -- V6 : couché de FORCE face à l'hôte. Il résiste (se cabre, tire, rugit), les chaînes l'arrachent : il s'écrase à plat ventre
    -- (tout le corps basculé autour de l'arête avant de sa base, sans pencher de côté), puis se débat au sol sans se relever.
    -- Le corps ne pivote jamais ; seuls cou et tête se tournent vers l'hôte (25° au plus) et se relèvent pour le regarder.
    -- V7 : bave (filaments entre queues et corps) et maillage d'effet masqués dès qu'il résiste : étirés par la bascule et les queues
    -- rabattues, ils faisaient une bulle blanche au-dessus du dos
    if not a.baveCachee and t >= (T.resiste or T.tension) then
        a.baveCachee = true
        for i, m in ipairs(ent:GetMaterials() or {}) do
            local n = string.lower(m)
            if string.find(n, "bave", 1, true) or string.find(n, "_eff", 1, true) or string.find(n, "slime", 1, true) then
                ent:SetSubMaterial(i - 1, "ark_fuinjutsu/vide")
            end
        end
    end
    if a.lacetHote == nil and IsValid(a.hote) then
        local d = a.hote:GetPos() - ent:GetPos()
        d.z = 0
        if d:Length() > 1 then
            local av = G.avant
            a.lacetHote = math.NormalizeAngle(math.deg(math.atan2(d.y, d.x)) - math.deg(math.atan2(av.y, av.x)))
        else
            a.lacetHote = 0
        end
    end
    a.lacetCourant = 0
    local lacetTete = Clamp(a.lacetHote or 0, -25, 25) * ea + rug * 9 * sin(t * 6.5)
    if a.lib then lacetTete = lacetTete * 0.25 end                     -- le cri : face au ciel, la tête ne balaie plus
    local apres = max(0, t - (T.impact or T.tension))
    local agm = F.Agitation(t, a)
    for _, m in ipairs(G.allonge or {}) do
        local ang = m.deg * ea + (m.queue and 0 or agm * 12 * sin(t * 7 + m.os))
        if m.queue then
            if G.chute then ang = ang - G.sgB * th * 1.0 end                 -- les queues restent au sol pendant la chute
            if ea > 0.5 then ang = ang + 7 * sin(t * 5.3 + m.os) * exp(-apres * 0.6) end   -- elles fouettent au sol
        end
        if ang ~= 0 then
            ent:ManipulateBoneAngles(m.os, Rot(Vector(1, 0, 0), m.axe, ang):AngleEx(Rot(Vector(0, 0, 1), m.axe, ang)))
        else
            ent:ManipulateBoneAngles(m.os, angle_zero)
        end
    end
    if G.racine then ent:ManipulateBonePosition(G.racine.os, G.racine.bas * (G.chute and 0 or G.racine.d * ea)) end
    -- écrasé à l'impact (la base reste au sol) et secoué
    local e = Ecrase(t) * (t < T.biju_fin and 1 or 0) * (a.gedo and 0 or 1)   -- (V4 statue : jamais écrasé)
    if tlib then e = e * (1 - Lisse(L(F.TL.eclate, F.TL.debout, tlib))) end      -- libération : il se redresse
    local mm = Matrix()
    if G.chute then
        mm:Scale(Vector(1 - 0.08 * e, 1 + 0.05 * e, 1 + 0.03 * e))
    else
        mm:Scale(Vector(1 + 0.05 * e, 1 + 0.05 * e, 1 - 0.12 * e))
    end
    -- tête : plaquée à l'impact, relevée pour regarder devant malgré la bascule, levée quand il rugit
    local cnt = G.chute and max(0, th - 35) or 0           -- V7 : juste assez relevée pour regarder vers l'hôte, sans se dresser
    local ag = F.Agitation(t, a)
    lacetTete = lacetTete + ag * 14 * sin(t * 9)
    for _, m in ipairs(G.tetebas or {}) do
        local part = m.deg / 28
        local ang = (m.deg * e * (G.chute and 0.3 or 1) - cnt * part - 16 * rug * part + ag * 8 * sin(t * 6.3) * part) * m.sens
        if tlib then                                                  -- 30/11 : le CRI : il lève la tête vers le ciel (la caméra)
            local lv = Lisse(L(F.TL.cri - 0.40, F.TL.cri + 0.05, tlib)) * (1 - Lisse(L(F.TL.cri + 1.9, F.TL.cri + 2.5, tlib)))
            ang = ang - 58 * lv * part * m.sens
        end
        local lt = (m.vert and lacetTete or 0) * (m.part or 0.5)
        if ang ~= 0 or lt ~= 0 then
            local f, u = Rot(Vector(1, 0, 0), m.axe, ang), Rot(Vector(0, 0, 1), m.axe, ang)
            if m.vert and lt ~= 0 then f, u = Rot(f, m.vert, lt), Rot(u, m.vert, lt) end
            ent:ManipulateBoneAngles(m.os, f:AngleEx(u))
        else
            ent:ManipulateBoneAngles(m.os, angle_zero)
        end
    end
    ent:EnableMatrix("RenderMultiply", mm)
    local sec = Vector()
    if t > (T.resiste or T.tension) and t < T.biju_fin then
        local amp = G.H * (0.0035 * rug + (t > (T.impact or T.tension) and (0.008 * exp(-apres * 2.5) + 0.0022) or 0))
        if tlib then amp = G.H * (tlib < F.TL.eclate and 0.0045 or 0.006 * exp(-(tlib - F.TL.eclate) * 2.5)) end
        sec = Vector(sin(t * 61), sin(t * 47 + 1), 0) * amp
    end
    local angB, orgB = Bascule(ent, G, th)
    if a.gedo and F.GEDO and F.GEDO.Glisse then orgB = F.GEDO.Glisse(ent, a, t, orgB) end      -- 02/12 V4 : il glisse / recule
    for _, i in ipairs(G.osEff or {}) do ent:ManipulateBoneScale(i, abs(th) > 1 and vector_origin or Vector(1, 1, 1)) end
    if not (G.chute and th > 0) or (tlib and tlib > F.TL.eclate + 0.5) then a.desc = 0 end
    a.desc = a.desc or 0
    ent:SetRenderAngles(angB)
    ent:SetRenderOrigin(orgB - Z * a.desc + sec)
    local descOk = not (tlib and tlib > F.TL.eclate + 0.5)
    if (G.chute and th > 0 and descOk) or (ea > 0 and #(G.queues or {}) > 0) then
        for _, q in ipairs(G.queues or {}) do for _, b in ipairs(q.os) do ent:ManipulateBoneAngles(b, angle_zero) end end
        ent:InvalidateBoneCache()
        ent:SetupBones()
        if G.chute and th > 0 and descOk then   -- V7 : le ventre touche le sol (mesuré sur la pose courante)
            local zb = BasCorps(ent, G)
            if zb then
                a.desc = Clamp(a.desc + Clamp(zb - G.sol, -G.H * 0.05, G.H * 0.5), 0, G.H * 0.6)
                ent:SetRenderOrigin(orgB - Z * a.desc + sec)
            end
        end
        if ea > 0 then QueuesAPlat(ent, G, ea, t, agm) end
    elseif tlib then                                                    -- libération : debout, queues rendues à l'anim
        for _, q in ipairs(G.queues or {}) do for _, b in ipairs(q.os) do ent:ManipulateBoneAngles(b, angle_zero) end end
    end
    ent:InvalidateBoneCache()
    render.SetLightingOrigin((a.Cc or ent:GetNetworkOrigin()) + Z * G.H * 0.45)  -- V5c-4 : point d'éclairage AU-DESSUS du sceau (bijū noir)
    if tlib then render.SetLightingOrigin(ent:GetNetworkOrigin() + Z * G.H * 0.5) end   -- c3 : libération : éclairage au centre du corps
    if a.gedo and F.GEDO and F.GEDO.DessinerMange and F.GEDO.DessinerMange(ent, flags, trans, a, G, t) then   -- 01/12 V3 : MANGÉ
        ent:DisableMatrix("RenderMultiply")
        return
    end
    if T.petrif and t >= T.petrif and not a.lib and not a.gedo then   -- V3 : STATUE puis poussière
        if trans ~= true then F.DessinerStatue(ent, flags, a, G, t) end
        ent:DisableMatrix("RenderMultiply")
        return
    end
    local al = AlphaBiju(t)
    local ton = (t >= 0 and t < T.biju_fin) and 0.84 or 1         -- un peu moins blanc pendant la technique (gros plans)
    if tlib then ton = 0.84 + 0.16 * Lisse(L(F.TL.fin - 1.2, F.TL.fin - 0.2, tlib)) end
    render.SetColorModulation(ton, ton, ton * 1.03)
    local chuteL = t > T.tension - 0.05 and t < (T.impact or T.tension) + 0.6     -- V5c-4 : pendant la chute, éclairage fixe (il virait au noir)
    if chuteL then render.SuppressEngineLighting(true) render.ResetModelLighting(0.86, 0.86, 0.89) end
    if tlib then                                                       -- 30/11 : libération : éclairage FIXE (il virait au gris-noir)
        chuteL = true
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.82, 0.82, 0.85)
        render.SetModelLighting(BOX_TOP, 1.0, 1.0, 1.03)
        render.SetModelLighting(BOX_BOTTOM, 0.58, 0.58, 0.61)
    end
    if trans ~= true and al >= 0.999 then ent:DrawModel(flags) end
    if chuteL then render.SuppressEngineLighting(false) end
    render.SetColorModulation(1, 1, 1)
    if trans ~= false then
        if al < 0.999 and al > 0.003 then
            render.OverrideColorWriteEnable(true, false)
            render.MaterialOverride(MAT.prepasse)
            ent:DrawModel(flags)
            render.MaterialOverride(nil)
            render.OverrideColorWriteEnable(false, false)
            -- 30/11 : le modèle toon en fondu virait au négatif noir : il s'efface en CHAKRA (silhouette bleue translucide, sans éclairage)
            local c0 = a.couleur
            render.SuppressEngineLighting(true)
            render.MaterialOverride(MAT.voile)
            render.SetColorModulation(0.55 + 0.45 * c0.r / 255 * al, 0.62 + 0.38 * c0.g / 255 * al, 0.70 + 0.30 * c0.b / 255)
            render.SetBlend(al * 0.85)
            ent:DrawModel(flags)
            render.SetBlend(1)
            render.SetColorModulation(1, 1, 1)
            render.MaterialOverride(nil)
            render.SuppressEngineLighting(false)
        end
        local v = VoileChakra(t)
        if v > 0.003 then
            local c = a.couleur
            render.MaterialOverride(MAT.flux_add)
            render.SetColorModulation(c.r / 255 * 0.22 * v, c.g / 255 * 0.22 * v, c.b / 255 * 0.22 * v)
            ent:DrawModel(flags)
            render.SetColorModulation(1, 1, 1)
            render.MaterialOverride(nil)
            -- brume de chakra qui monte du corps (posée sur ses hitbox)
            local vue = EyePos()
            for j, i in ipairs(G.hb_ame or {}) do
                local h = G.hb[i]
                local cw, ax, r = HitboxMonde(ent, h)
                if cw then
                    local ph = Hash(j * 5) * 6.28
                    local mt = (t - T.efface_biju) * (20 + 30 * Hash(j))
                    local p = cw + Z * mt + Vector(sin(t + ph), cos(t * 1.2 + ph), 0) * r * 0.5
                    local n = vue - p
                    n:Normalize()
                    local tl = r * (4 + 2 * Hash(j + 3))
                    render.SetMaterial(MAT.brume[1 + j % 4])
                    render.DrawQuadEasy(p, n, tl, tl, Col(c, 0.20 * v), (t * 25 + j * 31) % 360)
                end
            end
        end
    end
    -- V7 : l'origine de rendu (bascule, descente) est GARDÉE : chaînes et lueurs recalculent les os après ce rendu
    ent:DisableMatrix("RenderMultiply")
end

-- ------------------------------------------------------------------ V3 : STATUE (30/11)
-- étendue du corps le long de son axe avant (centres des hitbox, une fois) ; pierre là où avant·p > dp (de la gueule vers les queues) ;
-- effondrement : on ne garde que avant·p > dc (des queues vers la tête). 2 plans de coupe au plus à la fois.
MAT.pierre = Material("ark_fuinjutsu/pierre6")                  -- V6 : pierre PROPRE (3 aplats + fissures nettes)
MAT.pierre_fissure = Material("ark_fuinjutsu/pierre6_fiss")
-- V6 : érosion : une matière par tranche (seuil de dissolution FIXE : changer un paramètre entre deux rendus file d'attente ne marche pas)
local NS_ERO = 8
MAT.ero, MAT.ero_bord = {}, {}
for i = 1, NS_ERO do
    local r = Clamp(1 - (i - 0.5) / NS_ERO, 0.03, 0.97)
    MAT.ero[i] = CreateMaterial("arkfj6b_ero_" .. i, "VertexLitGeneric", { ["$basetexture"] = "ark_fuinjutsu/pierre6", ["$halflambert"] = "1",
        ["$model"] = "1", ["$alphatest"] = "1", ["$nocull"] = "1", ["$alphatestreference"] = tostring(math.min(0.99, r + 0.035)) })
    if i <= 3 then                                                    -- V6b : liseré or seulement au bord du front
        MAT.ero_bord[i] = CreateMaterial("arkfj6b_erob_" .. i, "UnlitGeneric", { ["$basetexture"] = "ark_fuinjutsu/pierre6_bord",
            ["$model"] = "1", ["$alphatest"] = "1", ["$nocull"] = "1", ["$alphatestreference"] = tostring(r), ["$nofog"] = "1" })
    end
end
local ECAILLES = { "ark_fuinjutsu/ecaille6_1", "ark_fuinjutsu/ecaille6_2", "ark_fuinjutsu/ecaille6_3", "ark_fuinjutsu/ecaille6_4" }
function F.StatueAxe(ent, a, G)
    if a.ext then return a.avS, a.ext[1], a.ext[2] end
    local av = Vector((a.avantCourant or G.avant).x, (a.avantCourant or G.avant).y, 0)
    if av:Length() < 0.1 then av = Vector(G.avant.x, G.avant.y, 0) end
    av:Normalize()
    local mn, mx = 1e9, -1e9
    local ds = {}
    for _, h in ipairs(G.hb) do
        local c = HitboxMonde(ent, h)
        if c then local d = c:Dot(av) ds[#ds + 1] = d mn = min(mn, d) mx = max(mx, d) end
    end
    if #ds >= 8 then                                                  -- V6b : début au 4e centile (bouts isolés), fin au max réel
        table.sort(ds)
        mn = ds[math.max(1, math.floor(#ds * 0.04 + 0.5))]
    end
    if mn > mx then local d = ent:GetPos():Dot(av) mn, mx = d - G.H, d + G.H end
    local pad = G.H * 0.12
    a.avS, a.ext = av, { mn - pad, mx + pad }
    return av, a.ext[1], a.ext[2]
end
function F.StatueFronts(a, t)
    local e0, e1 = a.ext[1], a.ext[2]
    local ps = Lisse(L(T.petrif, T.petrif_fin, t))
    local cr = L(T.effondre, T.effondre_fin, t)
    return e1 - (e1 - e0) * ps, e0 + (e1 - e0) * cr, ps, cr
end
-- V4 : chaque os rétrécit à son tour (ordre = projection sur l'axe avant, bouts des queues d'abord, tête en dernier, cadence qui
-- accélère : t = début + durée x u^0,6) ; la statue diminue petit à petit, sans plan de coupe
function F.StatueMiettes(ent, a, G)
    if a.miettes then return a.miettes end
    local av, e0, e1 = F.StatueAxe(ent, a, G)
    local hbOs = {}
    for _, h in ipairs(G.hb) do hbOs[h.os] = h end
    local L_ = {}
    -- V4b : les QUEUES d'abord (bouts en premier : profondeur dans la chaîne d'os « tail »), puis le corps et la tête selon l'axe
    local N = G.N or {}
    local function EstQueue(i) return string.find(N[i] or "", "tail", 1, true) ~= nil end
    local prof, profMax = {}, {}
    for i = 0, (ent:GetBoneCount() or 0) - 1 do
        if EstQueue(i) then
            local d, j = 0, ent:GetBoneParent(i)
            while j and j >= 0 and EstQueue(j) do d = d + 1 j = ent:GetBoneParent(j) end
            prof[i] = d
            local racine = j or -1
            profMax[racine] = max(profMax[racine] or 0, d)
            prof[i] = { d = d, r = racine }
        end
    end
    for i = 0, (ent:GetBoneCount() or 0) - 1 do
        if ent:BoneHasFlag(i, BONE_USED_BY_VERTEX_LOD0) then
            local M = ent:GetBoneMatrix(i)
            if M then
                local p = M:GetTranslation()
                local h = hbOs[i]
                if h then local c = HitboxMonde(ent, h) if c then p = c end end
                local u = Clamp((p:Dot(av) - e0) / (e1 - e0), 0, 1)
                if prof[i] then                                       -- queue : bout (profond) d'abord, sur les 35 premiers %
                    local m = max(profMax[prof[i].r] or 1, 1)
                    u = 0.35 * (1 - prof[i].d / m)
                else
                    u = 0.30 + 0.70 * u
                end
                local tb = T.effondre + (T.effondre_fin - T.effondre - 0.45) * Clamp(u + 0.05 * (Hash(i * 2.1) - 0.5), 0, 1) ^ 0.6
                local ref, dmin = h, 1e18                                 -- V5b : hitbox de référence (la plus proche)
                if not ref then
                    for _, h2 in ipairs(G.hb) do
                        local c2 = HitboxMonde(ent, h2)
                        if c2 and c2:DistToSqr(p) < dmin then dmin, ref = c2:DistToSqr(p), h2 end
                    end
                end
                L_[#L_ + 1] = { os = i, tb = tb, p = p, r = h and h.r and HitboxMonde(ent, h) and select(3, HitboxMonde(ent, h)) or G.H * 0.035,
                                hb = h ~= nil, s = 1, ref = ref }
            end
        end
    end
    a.miettes = L_
    return L_
end
-- V6 : front d'érosion (des queues vers la tête) : f = début de la tranche rongée ; au-delà de f + B : pierre pleine
function F.StatueErosion(a, t)
    local e0, e1 = a.ext[1], a.ext[2]
    local B = (e1 - e0) * 0.22                                        -- V6b : tranche plus large (front irrégulier)
    if t < T.effondre then return nil, B end
    local cr = L(T.effondre, T.effondre_fin, t)
    return e0 - B + (e1 - e0 + 2 * B) * cr, B, cr
end
function F.DessinerStatue(ent, flags, a, G, t)
    if t >= T.biju_fin then return end
    local av = F.StatueAxe(ent, a, G)
    local dp, _, ps = F.StatueFronts(a, t)
    local f, B = F.StatueErosion(a, t)
    local band = G.H * 0.07
    local old = render.EnableClipping(true)
    if ps < 0.999 then                                               -- ce qui n'est pas encore pierre
        render.PushCustomClipPlane(-av, -dp)
        render.SetColorModulation(0.84, 0.84, 0.87)
        ent:DrawModel(flags)
        render.SetColorModulation(1, 1, 1)
        render.PopCustomClipPlane()
        -- FRONT de pétrification : liseré de pierre un peu plus sombre qui avance
        render.PushCustomClipPlane(av, dp)
        render.PushCustomClipPlane(-av, -(dp + band))
        render.MaterialOverride(MAT.pierre)
        render.SetColorModulation(0.72, 0.70, 0.68)
        ent:DrawModel(flags)
        render.SetColorModulation(1, 1, 1)
        render.MaterialOverride(nil)
        render.PopCustomClipPlane()
        render.PopCustomClipPlane()
    end
    local garde = ps < 0.999 and (dp + band) or -1e9
    if f then garde = max(garde, f + B) end
    render.PushCustomClipPlane(av, garde)                            -- la pierre pleine
    render.MaterialOverride(MAT.pierre)
    ent:DrawModel(flags)
    -- fissures dorées : s'allument pendant la pause, restent faibles pendant l'érosion
    local kf = Lisse(L(T.fissure, T.effondre + 0.2, t)) * (1 - 0.6 * Lisse(L(T.effondre + 0.5, T.effondre_fin, t))) * (0.85 + 0.15 * sin(t * 9))
    if kf > 0.01 then
        render.MaterialOverride(MAT.pierre_fissure)
        render.SetColorModulation(1.0 * kf, 0.70 * kf, 0.26 * kf)
        ent:DrawModel(flags)
        ent:DrawModel(flags)
        render.SetColorModulation(1, 1, 1)
    end
    render.MaterialOverride(nil)
    render.PopCustomClipPlane()
    if f then                                                        -- la tranche rongée : dissolution au bruit + liseré or
        for i = 1, NS_ERO do
            local lo, hi = f + B * (i - 1) / NS_ERO, f + B * i / NS_ERO
            render.PushCustomClipPlane(av, lo)
            render.PushCustomClipPlane(-av, -hi)
            if MAT.ero_bord[i] then
                render.MaterialOverride(MAT.ero_bord[i])
                ent:DrawModel(flags)
            end
            render.MaterialOverride(MAT.ero[i])
            ent:DrawModel(flags)
            render.MaterialOverride(nil)
            render.PopCustomClipPlane()
            render.PopCustomClipPlane()
        end
    end
    render.EnableClipping(old)
end
-- V6 : écailles de pierre qui se détachent du front et s'envolent au vent ; poussière plate à bords nets ; braises dorées
function F.StatueParticules(biju, a, G, t)
    if not (T.petrif and a.em and a.ext) then return end
    local av = a.avS
    local H = G.H
    local vent = a.vent
    if not vent then
        local d = (IsValid(a.hote) and (a.hote:GetPos() - biju:GetPos()) or G.avant):Cross(Z)
        d.z = 0
        d:Normalize()
        a.vent = d * 0.85 + Z * 0.30
        vent = a.vent
    end
    local dt = Clamp(t - (a.tPart or t), 0, 0.1)
    a.tPart = t
    local f, B, cr = F.StatueErosion(a, t)
    if not f or cr >= 1 or dt <= 0 then return end
    -- hitbox au contact du front (ellipses courantes : le corps couché, la vraie pose)
    local pres = {}
    for _, h in ipairs(G.hb) do
        local c, al, u1, a1, u2, a2, lg = HitboxEllipse(biju, h)
        if c then
            local d = c:Dot(av)
            local ext = (lg or 0) * 0.5 + max(a1, a2)
            if d + ext > f and d - ext < f + B * 0.9 then pres[#pres + 1] = { c, al, u1, a1, u2, a2, lg } end
        end
    end
    if #pres == 0 then return end
    a.accE = (a.accE or 0) + dt * 260
    a.accP = (a.accP or 0) + dt * 45
    local function Point()
        for _ = 1, 4 do
            local e = pres[1 + floor(math.Rand(0, #pres - 0.001))]
            local th = math.Rand(0, 6.283)
            local p = e[1] + e[3] * (e[4] * cos(th) * 0.95) + e[5] * (e[6] * sin(th) * 0.95) + e[2] * ((e[7] or 0) * math.Rand(-0.45, 0.45))
            local d = p:Dot(av)
            if d > f - B * 0.1 and d < f + B * 0.8 then return p, e[1] end
        end
    end
    while a.accE >= 1 do
        a.accE = a.accE - 1
        local p, c = Point()
        if p then
            local q = a.em:Add(ECAILLES[1 + floor(math.Rand(0, 3.999))], p)
            if q then
                local n = p - c
                n:Normalize()
                q:SetVelocity(n * H * math.Rand(0.03, 0.08) + vent * H * math.Rand(0.10, 0.24) + Z * H * math.Rand(0.03, 0.10))
                q:SetGravity(Z * H * 0.02 + vent * H * 0.04)
                q:SetAirResistance(22)
                q:SetDieTime(math.Rand(1.5, 2.6))
                q:SetStartAlpha(255) q:SetEndAlpha(0)
                local s = H * math.Rand(0.012, 0.030)
                q:SetStartSize(s) q:SetEndSize(s * 0.25)
                q:SetRoll(math.Rand(0, 6.28)) q:SetRollDelta(math.Rand(-5, 5))
                if math.random() < 0.08 then
                    q:SetColor(255, 214, 130)                         -- braise dorée (bord rongé)
                else
                    local g = math.Rand(178, 214)
                    q:SetColor(g, g * 0.975, g * 0.925)
                end
            end
        end
    end
    while a.accP >= 1 do
        a.accP = a.accP - 1
        local p = Point()
        if p then
            local q = a.em:Add("ark_fuinjutsu/poudre6", p)
            if q then
                q:SetVelocity(vent * H * math.Rand(0.12, 0.28) + Z * H * math.Rand(0.04, 0.10) + VectorRand() * H * 0.02)
                q:SetGravity(Z * H * 0.015)
                q:SetAirResistance(30)
                q:SetDieTime(math.Rand(1.1, 1.9))
                q:SetStartAlpha(235) q:SetEndAlpha(0)
                local s = H * math.Rand(0.012, 0.024)
                q:SetStartSize(s) q:SetEndSize(s * 0.5)
                q:SetRoll(math.Rand(0, 6.28)) q:SetRollDelta(math.Rand(-1.5, 1.5))
                local g = math.Rand(176, 200)
                q:SetColor(g, g * 0.98, g * 0.94)
            end
        end
    end
end

-- ------------------------------------------------------------------ ventre de l'hôte (centre, normale, droite, haut)
function F.Ventre(p)
    if not IsValid(p) then return end
    -- V5 : l'hôte animé (proxy des mudras) : os du corps VISIBLE (relevés dans sa passe d'os, cl_anim_lanceur.lua) -> le sceau suit
    -- la cambrure, la flexion, le redressement
    local Mm = ARK_MUDRAS_NV2
    local corps = Mm and Mm.CorpsVisible and Mm.CorpsVisible(p)
    local V = IsValid(corps) and corps.ArkFJ_Ventre and (CurTime() - (corps.ArkFJ_VentreT or 0)) < 0.3 and corps.ArkFJ_Ventre
    if V and V.s0 and V.s1 and V.pe and V.lt and V.rt then
        local up = V.s1 - V.pe
        up:Normalize()
        local rt = V.rt - V.lt
        rt = rt - up * rt:Dot(up)
        rt:Normalize()
        local fw = up:Cross(rt)
        local c = V.s0 + (V.s1 - V.s0) * 0.52                        -- V5b : un peu remonté (le bas dépassait de la tenue)
        local prof = p.ArkFJ_Prof or 6.5
        return c + fw * (prof + 0.6), fw, rt, up, corps
    end
    local function B(n) local i = p:LookupBone(n) return i and p:GetBonePosition(i) end
    local s0, s1, pe = B("ValveBiped.Bip01_Spine"), B("ValveBiped.Bip01_Spine1"), B("ValveBiped.Bip01_Pelvis")
    local ya = Angle(0, (p.GetRenderAngles and p:GetRenderAngles() or p:GetAngles()).y, 0)
    local fh = ya:Forward()
    if not s0 then return p:GetPos() + Z * 40 + fh * 7, fh, ya:Right(), Z end
    local up = (s1 and pe) and (s1 - pe) or Z
    up:Normalize()
    local fw = fh - up * fh:Dot(up)
    fw:Normalize()
    local c = s0 + (s1 and (s1 - s0) * 0.40 or Vector())          -- relecture : remonté (~5 cm)
    -- profondeur du ventre : boîtes des os du buste
    local prof = 6.5
    local nh = p:GetHitBoxCount(0) or 0
    local bones = { [p:LookupBone("ValveBiped.Bip01_Spine") or -1] = true, [p:LookupBone("ValveBiped.Bip01_Spine1") or -1] = true }
    local best
    for h = 0, nh - 1 do
        local b = p:GetHitBoxBone(h, 0)
        if b and bones[b] then
            local M = p:GetBoneMatrix(b)
            local mn, mx = p:GetHitBoxBounds(h, 0)
            if M and mn then
                for _, v in ipairs({ Vector(mn.x, mn.y, mn.z), Vector(mx.x, mn.y, mn.z), Vector(mn.x, mx.y, mn.z), Vector(mx.x, mx.y, mn.z),
                                     Vector(mn.x, mn.y, mx.z), Vector(mx.x, mn.y, mx.z), Vector(mn.x, mx.y, mx.z), Vector(mx.x, mx.y, mx.z) }) do
                    local d = (M * v - c):Dot(fw)
                    if not best or d > best then best = d end
                end
            end
        end
    end
    if best and best > 2 and best < 16 then prof = best end
    p.ArkFJ_Prof = prof
    local rt = fw:Cross(up)
    return c + fw * (prof + 0.4), fw, rt, up
end

-- ------------------------------------------------------------------ ÂME (étape 2, 29/11) : amas de chakra BLEU = un seul champ
-- continu (union max) rongé par un vrai shader (ark_ame_ps30). Taches douces sur les hitbox du CORPS d'une copie réduite du bijū (la masse
-- cache la forme) + silhouette de la copie, moins dense : seules les parties qui dépassent (antennes, yeux pédonculés, oreilles, cornes,
-- queues raccourcies) se lisent. Tous les bijū, aucun code propre à l'un d'eux.
local ECH_AME2 = 0.30               -- hauteur de l'amas / hauteur du bijū
MAT.ame_tache = Material("ark_fuinjutsu/ame_tache")
MAT.ame_masque = Material("ark_fuinjutsu/ame_masque")
local M_AME
local function MatAme()
    if M_AME ~= nil then return M_AME end
    local mt = Material("ark_fuinjutsu/ame_voile")
    if not mt or mt:IsError() then M_AME = false print("[fuinjutsu] shader de l'âme absent") return false end
    mt:SetTexture("$texture1", render.GetScreenEffectTexture(1))
    M_AME = mt
    return mt
end
local VQ = Vector()
-- passe du voile : copie de l'image, champ dessiné en union max dans l'image, copie du champ, quad plein écran du shader (même
-- méthode que le voile de chakra du Saiken : pas de cible à profondeur partagée, compatible anticrénelage)
function F.VoileAme(fn, o)
    local mt = MatAme()
    if not mt then return end
    local sw, sh = ScrW(), ScrH()
    local cam, ea = EyePos(), EyeAngles()
    local av, up = ea:Forward(), ea:Up()
    local a0 = o.a
    local pf = (a0 - cam):Dot(av)
    if pf < 40 then a0 = a0 + av * (40 - pf) end
    local s0, s1, s2 = a0:ToScreen(), (a0 + up * 40):ToScreen(), (a0 + o.d * 40):ToScreen()
    local ppu = sqrt((s1.x - s0.x) ^ 2 + (s1.y - s0.y) ^ 2) / 40
    if ppu <= 1e-4 then return end
    local dx, dy = (s2.x - s0.x) / (40 * ppu), (s2.y - s0.y) / (40 * ppu)
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.35 then dy = dy - (0.35 - l) l = sqrt(dx * dx + dy * dy) end
    dx, dy = dx / l, dy / l
    render.UpdateScreenEffectTexture(0)
    render.Clear(0, 0, 0, 255, false, false)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX)
    local ok, err = pcall(fn)
    render.OverrideBlend(false)
    if not ok and not F.ErrAme then F.ErrAme = true print("[fuinjutsu] ame " .. tostring(err)) end
    render.UpdateScreenEffectTexture(1)
    mt:SetFloat("$c0_x", s0.x / sw) mt:SetFloat("$c0_y", s0.y / sh) mt:SetFloat("$c0_z", sh / (ppu * o.u)) mt:SetFloat("$c0_w", sw / sh)
    mt:SetFloat("$c1_x", dx) mt:SetFloat("$c1_y", dy) mt:SetFloat("$c1_z", (CurTime() % 1000) * (o.vit or 1)) mt:SetFloat("$c1_w", o.lon * ppu / sh)
    mt:SetFloat("$c2_x", o.ero or 0.8) mt:SetFloat("$c2_y", o.op or 1) mt:SetFloat("$c2_z", (o.dis or 2) * ppu / sh) mt:SetFloat("$c2_w", o.halo or 0.3)
    mt:SetFloat("$c3_x", o.hc.r / 255) mt:SetFloat("$c3_y", o.hc.g / 255) mt:SetFloat("$c3_z", o.hc.b / 255) mt:SetFloat("$c3_w", o.g or 0)
    render.SetMaterial(mt)
    local ex, ey, u0, v0, u1, v1 = 1 + 8 / sw, 1 + 8 / sh, -3.5 / sw, -3.5 / sh, 1 + 4.5 / sw, 1 + 4.5 / sh
    mesh.Begin(MATERIAL_QUADS, 1)
    VQ:SetUnpacked(-ex, -ey, 0) mesh.Position(VQ) mesh.TexCoord(0, u0, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
    VQ:SetUnpacked(ex, -ey, 0) mesh.Position(VQ) mesh.TexCoord(0, u1, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
    VQ:SetUnpacked(ex, ey, 0) mesh.Position(VQ) mesh.TexCoord(0, u1, v0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
    VQ:SetUnpacked(-ex, ey, 0) mesh.Position(VQ) mesh.TexCoord(0, u0, v0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
    mesh.End()
end
-- copie réduite du bijū (jamais dessinée telle quelle : sert de masque et de repère aux taches), queues raccourcies
local function AmeModele2(a)
    if IsValid(a.ame2) then return a.ame2 end
    local m = ClientsideModel(a.biju:GetModel(), RENDERGROUP_TRANSLUCENT)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    local s = m:LookupSequence("idle")
    m:ResetSequence((s and s >= 0) and s or 0)
    for _, q in ipairs(a.G.queues or {}) do
        for n2, b in ipairs(q.os) do m:ManipulateBoneScale(b, n2 == 1 and Vector(0.55, 0.55, 0.55) or Vector(1, 1, 1)) end
    end
    a.ame2 = m
    return m
end
-- pose : sortie de la gueule -> l'amas se forme et flotte -> arc vers l'hôte -> il se resserre et entre dans le ventre (esquisse)
local function PoseAme2(a, t)
    local G = a.G
    if t < T.ame or t > T.entree + 0.05 then return end
    local g0 = a.gueule or (a.biju:GetPos() + Z * G.H * 0.5)
    local ho = IsValid(a.hote) and a.hote:GetPos() or (g0 + G.avant * G.H)
    local dh = ho - g0
    dh.z = 0
    local Dh = dh:Length()
    if Dh < 1 then dh, Dh = Vector(G.avant.x, G.avant.y, 0), 1 else dh = dh / Dh end
    local Hs = max(G.H * ECH_AME2, 150)
    a.Hs = Hs
    local P0 = g0 + dh * min(Dh * 0.36, G.H * 0.42) + Z * (Hs * 0.80)
    a.P0ame = P0
    if t < T.ame_vol then
        local u = Sort(L(T.ame, T.ame_sort + 0.9, t))
        local pos = g0 + (P0 - g0) * u + Z * (Hs * 0.06 * sin(t * 1.7)) * u
        local ech = 0.10 + 0.90 * Lisse(L(T.ame + 0.1, T.ame_sort + 1.0, t))
        return pos, dh, ech * (1 + 0.045 * sin(t * 2.3)), Hs
    end
    local ve, vn = a.ventre, a.ventre_n
    if not ve then return end
    local v = L(T.ame_vol, T.entree, t)
    local vv = v < 0.5 and 2 * v * v or 1 - (-2 * v + 2) ^ 2 / 2
    local P3 = ve + vn * 6
    local P1 = P0 + dh * (Dh * 0.18) + Z * (Hs * 0.9)
    local P2 = P3 + vn * (Hs * 1.6) + Z * (Hs * 0.6)
    local w1 = 1 - vv
    local pos = P0 * (w1 ^ 3) + P1 * (3 * w1 * w1 * vv) + P2 * (3 * w1 * vv * vv) + P3 * (vv ^ 3)
    local tg = (P1 - P0) * (3 * w1 * w1) + (P2 - P1) * (6 * w1 * vv) + (P3 - P2) * (3 * vv * vv)
    tg.z = 0
    if tg:Length() < 1 then tg = dh * 1 end
    tg:Normalize()
    local ech = (1 - 0.25 * vv) * (1 - 0.97 * Lisse(L(0.80, 1.0, v)))
    return pos, tg, ech, Hs
end
function F.DessinerAme2(a, t)
    local G = a.G
    local pos, dir, ech, Hs = PoseAme2(a, t)
    if not pos then return end
    local m = AmeModele2(a)
    if not IsValid(m) then return end
    a.ameCentre = pos
    local hs = Hs * ech                                   -- hauteur courante de l'amas
    local fade = Lisse(L(T.ame, T.ame + 0.25, t)) * (1 - Lisse(L(T.entree - 0.05, T.entree + 0.05, t)))
    -- copie réduite, debout, tournée vers où elle va, centrée sur l'amas ; elle se balance un peu
    local ms = G.gs * (hs / G.H)
    m:SetModelScale(max(ms, 0.001), 0)
    m:SetAngles(Angle(6 * sin(t * 1.3), dir:Angle().y - (G.lacet_local or 0) + 8 * sin(t * 0.9), 5 * sin(t * 1.1)))
    m:SetPos(pos - Z * (hs * 0.5))
    m:SetCycle((t * 0.35) % 1)
    m:InvalidateBoneCache()
    m:SetupBones()
    local g0 = a.gueule
    F.VoileAme(function()
        render.SuppressEngineLighting(true)
        -- 1) ANTENNES (a4) : tiges fines, non rongées, plus lumineuses, qui dépassent de la masse (allongées pour se lire), bout rond
        render.SetMaterial(MAT.ame_tache)
        for ia, an in ipairs(G.antennes or {}) do
            local p0, p1 = m:GetBonePosition(an.base), m:GetBonePosition(an.bout)
            if p0 and p1 then
                local dv = p1 - p0
                local tip = p0 + dv * 1.9 + Z * (hs * 0.06) + Vector(sin(t * 2.2 + ia), cos(t * 1.9 + ia * 2), 0) * (hs * 0.025)
                for i = 0, 14 do
                    local u = i / 14
                    local q = p0 + (tip - p0) * u + Vector(0, 0, hs * 0.04 * sin(pi * u))
                    local tl = hs * (0.075 - 0.025 * u)
                    render.DrawSprite(q, tl, tl, Color(225 * fade, 255 * fade, 150 * fade, 255))
                end
                render.DrawSprite(tip, hs * 0.13, hs * 0.13, Color(240 * fade, 255 * fade, 215 * fade, 255))
            end
        end
        -- 2) masse : taches douces sur les hitbox du corps (elle cache la forme), cœur lumineux, filets qui tournent autour
        render.SetMaterial(MAT.ame_tache)
        for j, h in ipairs(G.hbCorps or {}) do
            -- boîte de la hitbox sur la copie (échelle de la copie, pas celle du bijū)
            local M = m:GetBoneMatrix(h.os)
            local cw, r, lg
            if M then
                local sc = M:GetScale()
                local s1 = (sc and abs(sc.x - 1) < 0.05) and ms or 1
                local s2 = (sc and abs(sc.x - 1) < 0.05) and ms or (sc and sc.x or 1)
                cw = M * ((h.mn + h.mx) * (0.5 * s1))
                local e = (h.mx - h.mn) * s2
                r, lg = (e.x + e.y + e.z) / 6, max(e.x, e.y, e.z)
            end
            if cw then
                local tl = (r * 2 + lg * 0.55) * (1.05 + 0.10 * sin(t * 2.1 + j))     -- a2 : la masse n'avale plus les antennes
                render.DrawSprite(cw + Vector(sin(t * 1.4 + j), cos(t * 1.2 + j * 1.7), sin(t * 1.0 + j * 0.6)) * (hs * 0.03), tl, tl,
                    Color(235 * fade, 0, 70 * fade, 255))
            end
        end
        render.DrawSprite(pos, hs * 0.85, hs * 0.85, Color(245 * fade, 0, 150 * fade, 255))
        for i = 1, 8 do
            local an = i / 8 * 2 * pi + t * (0.6 + 0.15 * (i % 3))
            local p = pos + Vector(cos(an), sin(an), 0) * (hs * 0.42) + Z * (hs * (0.22 * sin(t * 1.5 + i * 1.3)))
            render.DrawSprite(p, hs * 0.30, hs * 0.30, Color(175 * fade, 0, 25 * fade, 255))
        end
        -- 3) filet de chakra qui sort de la gueule et nourrit l'amas (puis s'éteint)
        local kf = Lisse(L(T.ame, T.ame + 0.25, t)) * (1 - Lisse(L(T.ame_sort + 1.0, T.ame_vol + 0.3, t)))
        if g0 and kf > 0.01 then
            for i = 0, 18 do
                local u = i / 18
                local q = g0 + (pos - g0) * u + Vector(sin(t * 7 + u * 9), cos(t * 6 + u * 7), sin(t * 5 + u * 6)) * (hs * 0.06 * sin(pi * u))
                local tl = (G.H * 0.08 + (hs * 0.55 - G.H * 0.08) * u) * (0.85 + 0.15 * sin(t * 9 - u * 12))
                render.DrawSprite(q, tl, tl, Color(215 * kf, 0, 110 * kf * (1 - u), 255))
            end
        end
        render.SuppressEngineLighting(false)
    end, { a = pos, d = Z, u = hs * 0.45, lon = hs * 0.24, ero = 0.75, dis = 3, halo = 0.45, hc = Color(70, 150, 255), g = 3.7, op = fade, vit = 1 })
end

-- 08/12 : locales reprises par cl_fuinjutsu_2.lua (suite de ce fichier, chargée juste après)
F._cl2 = {
    Ancre = Ancre,
    Chemin = Chemin,
    Clamp = Clamp,
    Col = Col,
    Correspond = Correspond,
    DessinerSceauSol = DessinerSceauSol,
    F = F,
    FaireMesh = FaireMesh,
    Hash = Hash,
    HitboxMonde = HitboxMonde,
    L = L,
    Lisse = Lisse,
    MAT = MAT,
    MAT_M = MAT_M,
    MOTIFS = MOTIFS,
    Maillons = Maillons,
    OsMotif = OsMotif,
    P_ECLAT = P_ECLAT,
    P_ETINCELLE = P_ETINCELLE,
    P_FUMEE = P_FUMEE,
    Preparer = Preparer,
    Rot = Rot,
    Sol = Sol,
    Sort = Sort,
    T = T,
    Tri = Tri,
    Z = Z,
    abs = abs,
    cos = cos,
    exp = exp,
    floor = floor,
    max = max,
    min = min,
    pi = pi,
    sin = sin,
    sqrt = sqrt,
}

