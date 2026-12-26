-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_poses.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · gestes liturgiques (client)
    ---------------------------------------------------------------------------
    Repli des vraies séquences (sh_poses.lua) : en marche, ou quand le
    contenu manque. Pose des bras, du dos et de la nuque calculée à chaque
    calcul d'os du joueur (rappel BuildBonePositions), par-dessus l'animation
    du jeu : les jambes continuent de marcher, seuls les bras font le geste.
    Sert aussi à l'encensoir, dont le bras suit le balancement de l'arme.

    Cinématique inverse à deux segments reprise de lbdh_guitare/cl_pose.lua
    (conventions ValveBiped mesurées : os X vers l'enfant, coude plié autour
    de -Z, main Y = dos de la main). Les cibles des mains sont exprimées dans
    le repère du buste : f devant, l à gauche, u vers la tête, en unités, depuis
    l'os Spine2 (mesuré : épaule droite ≈ (0, -7.5, 9.5), bras 23 u).
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge

L.PosesClient = L.PosesClient or {}
local PC = L.PosesClient

local Vector, Matrix, LerpVector = Vector, Matrix, LerpVector
local math_sin, math_cos, math_sqrt, math_abs, math_atan2, math_exp = math.sin, math.cos, math.sqrt, math.abs, math.atan2, math.exp
local math_Clamp, math_max, math_rad = math.Clamp, math.max, math.rad
local CurTime, IsValid = CurTime, IsValid

--[[---------------------------------------------------------------------------
    MATRICES (rotations en repère monde appliquées à gauche des matrices d'os)
-----------------------------------------------------------------------------]]

local function Colonnes(x, y, z, t)
    return Matrix({
        { x.x, y.x, z.x, t.x },
        { x.y, y.y, z.y, t.y },
        { x.z, y.z, z.z, t.z },
        { 0, 0, 0, 1 },
    })
end

local function Passage(a1, a2, a3, b1, b2, b3, p0, p1)
    local c1 = b1 * a1.x + b2 * a2.x + b3 * a3.x
    local c2 = b1 * a1.y + b2 * a2.y + b3 * a3.y
    local c3 = b1 * a1.z + b2 * a2.z + b3 * a3.z
    return Colonnes(c1, c2, c3, p1 - (c1 * p0.x + c2 * p0.y + c3 * p0.z))
end

local function Rotation(k, a, p)
    local c, s = math_cos(a), math_sin(a)
    local t = 1 - c
    local x, y, z = k.x, k.y, k.z
    local c1 = Vector(c + x * x * t, x * y * t + z * s, x * z * t - y * s)
    local c2 = Vector(x * y * t - z * s, c + y * y * t, y * z * t + x * s)
    local c3 = Vector(x * z * t + y * s, y * z * t - x * s, c + z * z * t)
    return Colonnes(c1, c2, c3, p - (c1 * p.x + c2 * p.y + c3 * p.z))
end

local function Appliquer(ent, os, D)
    for i = 1, #os do
        local m = ent:GetBoneMatrix(os[i])
        if m then ent:SetBoneMatrix(os[i], D * m) end
    end
end

local function AngleAutour(u, v, k)
    u = u - k * u:Dot(k)
    v = v - k * v:Dot(k)
    return math_atan2(k:Dot(u:Cross(v)), u:Dot(v))
end

local function Normal(v)
    local l = v:Length()
    if l < 1e-6 then return nil end
    return v / l
end

--[[---------------------------------------------------------------------------
    SQUELETTE (une fois par modèle)
-----------------------------------------------------------------------------]]

-- Refait à chaque chargement du fichier : un squelette mis en cache par une
-- version précédente n'aurait pas les mêmes champs.
PC.Squelettes = {}
local VB = "ValveBiped.Bip01_"
local TORSION = { { "_Forearm_twist1", 0.25 }, { "_Forearm_twist2", 0.5 }, { "_Forearm_twist3", 0.75 }, { "_Ulna", 0.5 }, { "_Wrist", 1 } }

local function Squelette(ent)
    local mdl = ent:GetModel()
    if not mdl then return nil end
    local sq = PC.Squelettes[mdl]
    if sq ~= nil then return sq or nil end

    local n = ent:GetBoneCount()
    if not n or n <= 0 then return nil end

    local enfants = {}
    for i = 0, n - 1 do
        local p = ent:GetBoneParent(i)
        if p and p >= 0 then
            enfants[p] = enfants[p] or {}
            enfants[p][#enfants[p] + 1] = i
        end
    end
    local function SousArbre(racine)
        local out, pile = {}, { racine }
        while #pile > 0 do
            local b = table.remove(pile)
            out[#out + 1] = b
            for _, c in ipairs(enfants[b] or {}) do pile[#pile + 1] = c end
        end
        return out
    end
    local function Os(nom) return ent:LookupBone(VB .. nom) end

    sq = {
        colonne1 = Os("Spine1"), colonne2 = Os("Spine2"), colonne4 = Os("Spine4"),
        clavG = Os("L_Clavicle"), clavD = Os("R_Clavicle"), cou = Os("Neck1"),
    }
    if not (sq.colonne1 and sq.colonne2 and sq.colonne4 and sq.clavG and sq.clavD) then
        PC.Squelettes[mdl] = false
        return nil
    end
    sq.sousDos = SousArbre(sq.colonne1)
    sq.sousCou = sq.cou and SousArbre(sq.cou)

    for _, cote in ipairs({ "L", "R" }) do
        local b = { bras = Os(cote .. "_UpperArm"), avbras = Os(cote .. "_Forearm"), main = Os(cote .. "_Hand") }
        if not (b.bras and b.avbras and b.main) then PC.Squelettes[mdl] = false return nil end
        b.sousBras, b.sousAvbras, b.sousMain = SousArbre(b.bras), SousArbre(b.avbras), SousArbre(b.main)
        b.torsion = {}
        for _, t in ipairs(TORSION) do
            local i = Os(cote .. t[1])
            if i then b.torsion[#b.torsion + 1] = { i, t[2] } end
        end
        b.doigts = {}
        for f = 1, 4 do
            local segs = {}
            for _, suf in ipairs({ "", "1", "2" }) do
                local i = Os(cote .. "_Finger" .. f .. suf)
                if i then segs[#segs + 1] = { i, SousArbre(i) } end
            end
            b.doigts[f] = segs
        end
        sq[cote] = b
    end

    PC.Squelettes[mdl] = sq
    return sq
end

-- Repère du buste : O (Spine2), F devant, L à gauche, U vers la tête.
local function Buste(ent, sq)
    local m1, m2, m4 = ent:GetBoneMatrix(sq.colonne1), ent:GetBoneMatrix(sq.colonne2), ent:GetBoneMatrix(sq.colonne4)
    local mg, md = ent:GetBoneMatrix(sq.clavG), ent:GetBoneMatrix(sq.clavD)
    if not (m1 and m2 and m4 and mg and md) then return nil end
    local U = Normal(m4:GetTranslation() - m1:GetTranslation())
    if not U then return nil end
    local Lg = mg:GetTranslation() - md:GetTranslation()
    Lg = Normal(Lg - U * Lg:Dot(U))
    if not Lg then return nil end
    return { O = m2:GetTranslation(), F = Lg:Cross(U), L = Lg, U = U, pied = m1:GetTranslation() }
end

local function Dir(B, v) return B.F * v.x + B.L * v.y + B.U * v.z end
local function Point(B, v) return B.O + Dir(B, v) end

--[[---------------------------------------------------------------------------
    BRAS : IK deux segments + orientation de la main + os de torsion
-----------------------------------------------------------------------------]]

local function Bras(ent, b, cible, pole, xMain, yMain)
    local mU, mF, mH = ent:GetBoneMatrix(b.bras), ent:GetBoneMatrix(b.avbras), ent:GetBoneMatrix(b.main)
    if not (mU and mF and mH) then return end
    local pU, pF, pH = mU:GetTranslation(), mF:GetTranslation(), mH:GetTranslation()
    local la, lb = pU:Distance(pF), pF:Distance(pH)
    if la < 0.5 or lb < 0.5 then return end

    local n = Normal(cible - pU)
    if not n then return end
    local d = math_Clamp(pU:Distance(cible), math_abs(la - lb) + 0.1, (la + lb) * 0.995)

    local m = Normal(pole - n * pole:Dot(n))
    if not m then return end
    local cosA = (la * la + d * d - lb * lb) / (2 * la * d)
    local sinA = math_sqrt(math_max(0, 1 - cosA * cosA))
    local pE = pU + n * (la * cosA) + m * (la * sinA)
    local pT = pU + n * d

    local u0 = Normal(pF - pU)
    local z0 = mU:GetUp()
    if not u0 then return end
    z0 = Normal(z0 - u0 * z0:Dot(u0))
    local u1, f1 = Normal(pE - pU), Normal(pT - pE)
    if not (z0 and u1 and f1) then return end
    local z1 = Normal(f1:Cross(u1))
    if not z1 then return end
    Appliquer(ent, b.sousBras, Passage(u0, z0:Cross(u0), z0, u1, z1:Cross(u1), z1, pU, pU))

    mH = ent:GetBoneMatrix(b.main)
    local fc = Normal(mH:GetTranslation() - pE)
    if fc then Appliquer(ent, b.sousAvbras, Rotation(z1, AngleAutour(fc, f1, z1), pE)) end

    mH = ent:GetBoneMatrix(b.main)
    local xh, zh = Normal(mH:GetForward()), Normal(mH:GetUp())
    local X = Normal(xMain)
    local Y = X and Normal(yMain - X * yMain:Dot(X))
    if xh and zh and X and Y then
        local avant = zh
        Appliquer(ent, b.sousMain, Passage(xh, zh:Cross(xh), zh, X, Y, X:Cross(Y), pT, pT))
        local apres = ent:GetBoneMatrix(b.main):GetUp()
        local tw = AngleAutour(avant, apres, f1)
        for _, t in ipairs(b.torsion) do
            local mb = ent:GetBoneMatrix(t[1])
            if mb then Appliquer(ent, { t[1] }, Rotation(f1, tw * t[2], mb:GetTranslation())) end
        end
    end
end

-- État actuel d'un bras (animation du jeu), pour fondre le geste dedans.
local function EtatBras(ent, b)
    local mU, mF, mH = ent:GetBoneMatrix(b.bras), ent:GetBoneMatrix(b.avbras), ent:GetBoneMatrix(b.main)
    if not (mU and mF and mH) then return nil end
    local pU, pF, pH = mU:GetTranslation(), mF:GetTranslation(), mH:GetTranslation()
    local x, z = Normal(mH:GetForward()), Normal(mH:GetUp())
    if not (x and z) then return nil end
    return { p = pH, x = x, y = z:Cross(x), pole = pF - (pU + pH) * 0.5 }
end

--[[---------------------------------------------------------------------------
    TRAJECTOIRES
-----------------------------------------------------------------------------]]

local function Lisse(x) x = math_Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local V = Vector

-- `pts` = { { t, valeur }, ... } ; valeur = Vector ou nombre.
local function Chemin(pts, t)
    if t <= pts[1][1] then return pts[1][2] end
    for i = 2, #pts do
        local a, b = pts[i - 1], pts[i]
        if t <= b[1] then
            local k = Lisse((t - a[1]) / math_max(b[1] - a[1], 1e-3))
            if isnumber(a[2]) then return a[2] + (b[2] - a[2]) * k end
            return LerpVector(k, a[2], b[2])
        end
    end
    return pts[#pts][2]
end

local MAINS_JOINTES = {
    R = { p = V(11, -1.2, 3), x = V(0.6, 0, 0.8), y = V(0, -1, 0), pole = V(-0.4, -0.6, -1) },
    G = { p = V(11, 1.2, 3), x = V(0.6, 0, 0.8), y = V(0, 1, 0), pole = V(-0.4, 0.6, -1) },
}
local MAIN_SUR_POITRINE = { p = V(8, 3, 4), x = V(0, -1, 0.3), y = V(1, 0, 0), pole = V(-0.3, 0.8, -1) }

-- Chaque geste rend, pour l'instant t : mains R / G (repère du buste), dos et cou (degrés).
local GESTES = {}

GESTES.signe = function(t)
    return {
        R = {
            p = Chemin({ { 0, V(10, -4, -2) }, { 0.45, V(11, -1.5, 15) }, { 0.9, V(11, -1, 3) },
                { 1.35, V(8, 4.5, 7.5) }, { 1.8, V(8, -6, 7) }, { 2.2, V(11, -1, 3) } }, t),
            x = V(-0.2, 0.2, 1), y = V(1, 0, 0), pole = V(-0.3, -0.7, -1),
        },
        G = { p = V(9, 3, -2), x = V(0, -1, 0.2), y = V(1, 0, 0), pole = V(-0.3, 0.8, -1) },
        cou = 8,
    }
end

GESTES.benir = function(t)
    return {
        R = {
            p = Chemin({ { 0, V(12, -6, 4) }, { 0.5, V(16, -5, 9) }, { 0.9, V(18, -5, 14) }, { 1.35, V(18, -5, 3) },
                { 1.6, V(18, -5, 9) }, { 1.95, V(18, 0, 9) }, { 2.35, V(18, -10, 9) }, { 2.8, V(16, -5, 9) } }, t),
            x = V(0.15, 0.05, 1), y = V(0.2, -1, 0), pole = V(-0.3, -0.8, -1),
        },
        G = MAIN_SUR_POITRINE,
        cou = 5,
    }
end

GESTES.elevation = function(t)
    local function haut(l)
        return Chemin({ { 0, V(12, l, 2) }, { 1.2, V(12, l, 6) }, { 2.4, V(8, l, 29) }, { 4.4, V(8, l, 29) },
            { 5.4, V(12, l, 6) }, { 6, V(12, l, 4) } }, t)
    end
    return {
        R = { p = haut(-1.8), x = V(0.1, 0, 1), y = V(0, -1, 0), pole = V(-0.2, -1, -0.4) },
        G = { p = haut(1.8), x = V(0.1, 0, 1), y = V(0, 1, 0), pole = V(-0.2, 1, -0.4) },
        cou = Chemin({ { 0, 0 }, { 2.4, -12 }, { 4.4, -12 }, { 5.4, 0 } }, t),
    }
end

GESTES.orans = function(t)
    local function bras(l, l0)
        return Chemin({ { 0, V(10, l0, 0) }, { 0.7, V(11, l, 7) }, { 2.7, V(11, l, 7) }, { 3.4, V(10, l0, 2) } }, t)
    end
    return {
        R = { p = bras(-14, -6), x = V(0.3, -0.1, 1), y = V(-0.7, -0.7, 0), pole = V(-0.5, -0.7, -1) },
        G = { p = bras(14, 6), x = V(0.3, 0.1, 1), y = V(-0.7, 0.7, 0), pole = V(-0.5, 0.7, -1) },
    }
end

GESTES.prier = function()
    return { R = MAINS_JOINTES.R, G = MAINS_JOINTES.G, cou = 14 }
end

GESTES.incliner = function(t)
    return {
        R = MAINS_JOINTES.R, G = MAINS_JOINTES.G,
        dos = Chemin({ { 0, 0 }, { 0.8, 24 }, { 1.9, 24 }, { 2.8, 0 } }, t),
        cou = Chemin({ { 0, 0 }, { 0.8, 20 }, { 1.9, 20 }, { 2.8, 0 } }, t),
    }
end

GESTES.recueil = function()
    return { R = MAINS_JOINTES.R, G = MAINS_JOINTES.G, dos = 8, cou = 28 }
end

-- Auprès du mourant : penché, la main droite trace la croix sur son front.
GESTES.onction = function(t, _, ctx)
    local cible = ctx.cible
    local g = { G = { p = V(12, 6, -12), x = V(1, 0, -0.2), y = V(0, 0, 1), pole = V(-0.2, 1, -0.6) }, dos = 30, cou = 25 }
    if not IsValid(cible) then return g end

    local tete = cible:WorldSpaceCenter()
    local os = cible:LookupBone("ValveBiped.Bip01_Head1")
    if os then tete = cible:GetBonePosition(os) or tete end
    local B = ctx.B
    local d = tete - B.O
    local local_ = V(d:Dot(B.F), d:Dot(B.L), d:Dot(B.U))
    local croix = Chemin({ { 0, V(0, 0, 6) }, { 0.8, V(0, 0, 2.5) }, { 1.4, V(0, 0, -1.5) }, { 1.7, V(0, 0, 0.5) },
        { 2.1, V(0, 2.5, 0.5) }, { 2.5, V(0, -2.5, 0.5) }, { 2.9, V(0, 0, 0.5) } }, t)
    g.R = { p = local_ + croix, x = Normal(local_) or V(1, 0, 0), y = V(0, 0, 1), pole = V(-0.3, -1, -0.5) }
    return g
end

-- Point de l'entité visée, exprimé dans le repère du buste (nil sans cible).
local function VersCible(ctx, decalage)
    local cible = ctx.cible
    if not IsValid(cible) then return nil end
    local B = ctx.B
    local d = cible:WorldSpaceCenter() + (decalage or vector_origin) - B.O
    return V(d:Dot(B.F), d:Dot(B.L), d:Dot(B.U))
end

GESTES.allumer = function(t, _, ctx)
    local meche = VersCible(ctx, Vector(0, 0, 7)) or V(20, -4, -8)
    local p = Chemin({ { 0, V(12, -6, -2) }, { 0.7, meche + V(-3, 0, 2) }, { 1.5, meche }, { 2.2, meche + V(-4, 0, 1) } }, t)
    return {
        R = { p = p, x = Normal(meche) or V(1, 0, 0), y = V(0, -0.3, 1), pole = V(-0.3, -1, -0.6) },
        G = MAIN_SUR_POITRINE, dos = 12, cou = 18,
    }
end

GESTES.graver = function(t, _, ctx)
    local pierre = VersCible(ctx, Vector(0, 0, 10)) or V(20, -3, -10)
    local trait = V(0, math.sin(t * 9) * 1.2, math.cos(t * 4.5) * 0.8)
    return {
        R = { p = pierre + V(-2, 0, 0) + trait, x = V(0.7, 0, 0.7), y = V(0, -1, 0), pole = V(-0.3, -1, -0.5), poing = true },
        G = { p = pierre + V(-3, 5, 2), x = V(0.6, 0.2, 0.8), y = V(-1, 0, 0), pole = V(-0.3, 1, -0.5) },
        dos = 18, cou = 20,
    }
end

GESTES.ecrire = function(t, _, ctx)
    local livre = VersCible(ctx, Vector(0, 0, 2)) or V(18, 0, -14)
    local trait = V(math.sin(t * 5) * 0.8, math.sin(t * 13) * 1.4, 0)
    return {
        R = { p = livre + V(-1, -3, 2) + trait, x = V(0.8, 0.2, -0.5), y = V(0, 0, 1), pole = V(-0.3, -1, -0.6), poing = true },
        G = { p = livre + V(-1, 5, 1.5), x = V(0.9, -0.2, -0.3), y = V(0, 0, 1), pole = V(-0.3, 1, -0.6) },
        dos = 22, cou = 25,
    }
end

-- Encensoir en main : le bras suit le balancement (même calcul que l'arme).
local function Encenser(arme)
    local t = CurTime()
    local depuis = t - (arme.GetElan and arme:GetElan() or 0)
    local elan = (depuis >= 0 and depuis < 6) and (38 * math_exp(-depuis * 0.7)) or 0
    local a = math_sin(t * 2.6) * (6 + elan)
    return {
        R = { p = V(15 + a * 0.12, -6, 1 + math_abs(a) * 0.05), x = V(0.6, 0.3, -0.3), y = V(0, -0.4, 1),
            pole = V(-0.3, -1, -0.8), poing = true },
        G = MAIN_SUR_POITRINE,
    }
end

--[[---------------------------------------------------------------------------
    APPLICATION
-----------------------------------------------------------------------------]]

local function Enveloppe(t, d)
    return Lisse(t / 0.3) * Lisse((d - t) / 0.35)
end

-- Doigts tendus (index à auriculaire) : chaque phalange tourne autour de son
-- axe Z jusqu'à s'aligner sur la main. Le pouce garde l'animation.
local function Deplier(ent, bras, w)
    local mH = ent:GetBoneMatrix(bras.main)
    local X = mH and Normal(mH:GetForward())
    if not X then return end
    for f = 1, 4 do
        for _, seg in ipairs(bras.doigts[f] or {}) do
            local mb = ent:GetBoneMatrix(seg[1])
            if mb then
                local xs, zs = Normal(mb:GetForward()), Normal(mb:GetUp())
                if xs and zs then
                    Appliquer(ent, seg[2], Rotation(zs, AngleAutour(xs, X, zs) * w, mb:GetTranslation()))
                end
            end
        end
    end
end

local function PoserBras(ent, B, bras, cible, w)
    local e = EtatBras(ent, bras)
    if not e then return end
    local p = Point(B, cible.p)
    local x, y, pole = Dir(B, cible.x), Dir(B, cible.y), Dir(B, cible.pole)
    if w < 1 then
        p = LerpVector(w, e.p, p)
        x = LerpVector(w, e.x, x)
        y = LerpVector(w, e.y, y)
        pole = LerpVector(w, Normal(e.pole) or pole, pole)
    end
    Bras(ent, bras, p, pole, x, y)
    if cible.poing ~= true then Deplier(ent, bras, w) end
end

-- `fonction(B)` rend la pose dans le repère du buste B ; `w` = poids (0..1).
local function AppliquerPose(ent, fonction, w)
    local sq = Squelette(ent)
    if not sq then return end
    local B = Buste(ent, sq)
    if not B then return end
    local pose = fonction(B)

    -- Dos puis nuque, avant les bras (qui visent dans le buste penché).
    local penche = pose.dos and pose.dos ~= 0
    if penche then
        local m = ent:GetBoneMatrix(sq.colonne1)
        if m then Appliquer(ent, sq.sousDos, Rotation(B.L, math_rad(pose.dos * w), m:GetTranslation())) end
    end
    if pose.cou and pose.cou ~= 0 and sq.sousCou then
        local m = ent:GetBoneMatrix(sq.cou)
        if m then Appliquer(ent, sq.sousCou, Rotation(B.L, math_rad(pose.cou * w), m:GetTranslation())) end
    end
    if penche then
        B = Buste(ent, sq) or B
        pose = fonction(B) -- cibles recalculées dans le buste penché (onction)
    end

    if pose.R then PoserBras(ent, B, sq.R, pose.R, w) end
    if pose.G then PoserBras(ent, B, sq.L, pose.G, w) end
end

-- Geste `nom` à l'instant `t` d'une durée `d` sur n'importe quelle entité
-- ValveBiped (joueur, ou modèle de test). `poids` optionnel (0..1).
function PC.Geste(ent, nom, t, d, cible, poids)
    local fn = GESTES[nom]
    if not fn then return end
    local w = Enveloppe(t, d) * (poids or 1)
    if w <= 0.01 then return end
    AppliquerPose(ent, function(B) return fn(t, d, { cible = cible, B = B }) end, w)
end

-- Même durée que le fondu du moteur entre deux séquences ($sequence fadeout 0.2).
local FONDU_SEQUENCE = 0.2

function PC.Rappel(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    local nom, t, d = L.PoseActive(ply)
    if nom then
        -- La vraie séquence joue (sh_poses.lua) : la pose calculée s'efface
        -- pendant que le moteur fond l'animation vers elle.
        local poids = 1
        if ply.LBDH_PoseSeq then
            poids = 1 - Lisse((CurTime() - (ply.LBDH_PoseSeqDebut or 0)) / FONDU_SEQUENCE)
            if poids <= 0 then return end
        end
        PC.Geste(ply, nom, t, d, ply:GetNW2Entity("lbdh_pose_cible"), poids)
        return
    end

    local arme = ply:GetActiveWeapon()
    if IsValid(arme) and arme:GetClass() == "weapon_lbdh_encensoir" then
        local pose = Encenser(arme)
        AppliquerPose(ply, function() return pose end, 1)
    end
end

-- Le rappel pointe vers PC.Rappel : un rechargement du fichier change la
-- logique sans empiler de rappels.
local function Accrocher(ply)
    if ply.LBDH_PoseRappel then return end
    ply.LBDH_PoseRappel = ply:AddCallback("BuildBonePositions", function(p)
        local ok, err = pcall(PC.Rappel, p)
        if not ok and not PC.ErreurVue then
            PC.ErreurVue = true
            ErrorNoHalt("[LBDH Clergé] geste : " .. tostring(err) .. "\n")
        end
    end)
end

hook.Add("PrePlayerDraw", "LBDH_Clerge_Poses", function(ply)
    if ply.LBDH_PoseRappel then return end
    if L.PoseActive(ply) then Accrocher(ply) return end
    local arme = ply:GetActiveWeapon()
    if IsValid(arme) and arme:GetClass() == "weapon_lbdh_encensoir" then Accrocher(ply) end
end)

