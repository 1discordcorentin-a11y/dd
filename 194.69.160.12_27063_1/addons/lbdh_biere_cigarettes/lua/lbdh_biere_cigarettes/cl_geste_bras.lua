-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/lbdh_biere_cigarettes/cl_geste_bras.lua
--[[---------------------------------------------------------------------------
    LBDH · Bière et tabac — le bras qui monte à la bouche        [CLIENT]
    ---------------------------------------------------------------------------
    Signalé le 04/11 : « pas d'animation vue de l'extérieur ». C'était exact —
    tout était dans le modèle de VUE (SendWeaponAnim), que seul le porteur voit.
    Les autres voyaient une bouteille au bout d'un bras immobile, et une
    cigarette collée aux lèvres sans qu'aucune main ne la porte.

    GMod n'a aucun geste « boire » ni « fumer » : les gestes natifs
    (ACT_GMOD_GESTURE_*) tendent le bras devant soi, jamais vers la bouche. On
    refait donc le bras droit par cinématique inverse à deux segments, comme
    pour la guitare (lbdh_guitare/cl_pose.lua) et la réanimation : le reste du
    corps garde l'animation du jeu (marche, course, accroupi).

    La main part de là où l'animation la met et rejoint la bouche, puis
    redescend. Le modèle en main (bouteille) suit tout seul : il est accroché à
    l'os de la main. Tout est local au client qui regarde ; seul l'INSTANT du
    geste passe par le réseau (deux variables de l'arme).

    Réglages en jeu (pas besoin de recharger) : lbdh_bc_levres_avant,
    lbdh_bc_levres_haut, lbdh_bc_coude. Gestes : BC.Gestes.boire / .fumer.
-----------------------------------------------------------------------------]]

if SERVER then return end

LBDH_BC = LBDH_BC or {}
local BC = LBDH_BC

local Vector, Matrix = Vector, Matrix
local sin, cos, sqrt, abs, atan2 = math.sin, math.cos, math.sqrt, math.abs, math.atan2
local Clamp, mmax = math.Clamp, math.max
local CurTime, IsValid = CurTime, IsValid

-- 11/11 : nouveaux noms (les anciennes valeurs, comptées depuis l'os de la
-- tête, mettaient la bouche 3 unités trop haut et restaient enregistrées).
local cvAvant = CreateClientConVar("lbdh_bc_levres_avant", "0.5", true, false,
    "Bière et tabac : avance du point de contact devant la bouche (unités)")
local cvHaut = CreateClientConVar("lbdh_bc_levres_haut", "0", true, false,
    "Bière et tabac : hauteur du point de contact par rapport à la bouche (unités)")
local cvCoude = CreateClientConVar("lbdh_bc_coude", "0.55", true, false,
    "Bière et tabac : à quel point le coude part vers le bas plutôt que vers l'extérieur")

------------------------------------------------------------------------------
-- Matrices : rotations en repère monde appliquées à gauche (D * M), l'échelle
-- des os est donc conservée (joueur redimensionné).
------------------------------------------------------------------------------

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
    local c, s = cos(a), sin(a)
    local t = 1 - c
    local x, y, z = k.x, k.y, k.z
    local c1 = Vector(c + x * x * t, x * y * t + z * s, x * z * t - y * s)
    local c2 = Vector(x * y * t - z * s, c + y * y * t, y * z * t + x * s)
    local c3 = Vector(x * z * t + y * s, y * z * t - x * s, c + z * z * t)
    return Colonnes(c1, c2, c3, p - (c1 * p.x + c2 * p.y + c3 * p.z))
end

local function Appliquer(ent, os, D)
    for i = 1, #os do
        local b = os[i]
        local m = ent:GetBoneMatrix(b)
        if m then ent:SetBoneMatrix(b, D * m) end
    end
end

local function AngleAutour(u, v, k)
    u = u - k * u:Dot(k)
    v = v - k * v:Dot(k)
    return atan2(k:Dot(u:Cross(v)), u:Dot(v))
end

local function Normal(v)
    local l = v:Length()
    if l < 1e-6 then return nil end
    return v / l
end

-- Repère (x0, z0) tourné d'une fraction f vers (X, Z), à vitesse régulière
-- (rotation unique axe/angle, comme un slerp). Rend les nouveaux x et z.
local function TournerRepere(x0, z0, X, Z, f)
    local y0, Y = z0:Cross(x0), Z:Cross(X)
    -- M = cible · départᵀ : la rotation qui amène le départ sur la cible.
    local m11 = X.x * x0.x + Y.x * y0.x + Z.x * z0.x
    local m22 = X.y * x0.y + Y.y * y0.y + Z.y * z0.y
    local m33 = X.z * x0.z + Y.z * y0.z + Z.z * z0.z
    local m32 = X.z * x0.y + Y.z * y0.y + Z.z * z0.y
    local m23 = X.y * x0.z + Y.y * y0.z + Z.y * z0.z
    local m13 = X.x * x0.z + Y.x * y0.z + Z.x * z0.z
    local m31 = X.z * x0.x + Y.z * y0.x + Z.z * z0.x
    local m21 = X.y * x0.x + Y.y * y0.x + Z.y * z0.x
    local m12 = X.x * x0.y + Y.x * y0.y + Z.x * z0.y
    local ang = math.acos(Clamp((m11 + m22 + m33 - 1) * 0.5, -1, 1))
    if ang < 1e-4 then return X, Z end
    local axe = Vector(m32 - m23, m13 - m31, m21 - m12)
    if axe:Length() < 1e-5 then
        -- demi-tour exact : repli sur l'ancien mélange
        local Zf = Normal(z0 + (Z - z0) * f) or Z
        local Xf = Normal(x0 + (X - x0) * f) or X
        Xf = Normal(Xf - Zf * Xf:Dot(Zf)) or X
        return Xf, Zf
    end
    axe:Normalize()
    local a = ang * f
    local c, s = cos(a), sin(a)
    local function rot(v) return v * c + axe:Cross(v) * s + axe * (axe:Dot(v) * (1 - c)) end
    return rot(x0), rot(z0)
end

-- Rotation la plus courte qui amène la direction a sur b : axe, angle.
local function RotCourte(a, b)
    local c = a:Cross(b)
    local s = c:Length()
    if s < 1e-6 then return nil end
    return c / s, atan2(s, a:Dot(b))
end

------------------------------------------------------------------------------
-- Squelette ValveBiped : os et sous-arbres, une fois par modèle.
-- (Les enfants ne suivent pas seuls : toute rotation s'applique au sous-arbre.)
------------------------------------------------------------------------------

local VB = "ValveBiped.Bip01_"
local TORSION = {
    { "R_Forearm_twist1", 0.25 }, { "R_Forearm_twist2", 0.5 }, { "R_Forearm_twist3", 0.75 },
    { "R_Ulna", 0.5 }, { "R_Wrist", 1 },
}

-- 11/11 : le cache est vidé à chaque chargement du fichier. Il avait été
-- rempli au tout premier dessin du joueur, squelette encore incomplet : seuls
-- l'épaule, l'avant-bras et la main suivaient (ni doigts, ni poignet, ni
-- coude, ni biceps) et le bras se dessinait étiré comme une planche.
BC.Squelettes = {}

local function Squelette(ent)
    local mdl = ent:GetModel()
    if not mdl then return nil end

    local n = ent:GetBoneCount()
    if not n or n <= 0 then return nil end   -- modèle pas encore chargé : on réessaiera

    local sq = BC.Squelettes[mdl]
    if sq == false then return nil end
    if sq and sq.n == n then return sq end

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
        clavG = Os("L_Clavicle"), clavD = Os("R_Clavicle"), tete = Os("Head1"),
        bras = Os("R_UpperArm"), avbras = Os("R_Forearm"), main = Os("R_Hand"),
    }

    for _, cle in ipairs({ "colonne1", "colonne2", "colonne4", "clavG", "clavD", "tete", "bras", "avbras", "main" }) do
        if not sq[cle] then
            BC.Squelettes[mdl] = false   -- squelette inconnu : on n'y touche jamais
            return nil
        end
    end

    local a = ent:LookupAttachment("mouth")
    sq.attBouche = (a and a > 0) and a or nil

    sq.sousBras, sq.sousAvbras, sq.sousMain = SousArbre(sq.bras), SousArbre(sq.avbras), SousArbre(sq.main)
    sq.torsion = {}
    sq.n = n

    for _, t in ipairs(TORSION) do
        local i = Os(t[1])
        if i then sq.torsion[#sq.torsion + 1] = { i, t[2] } end
    end

    -- Doigts : sq.doigts[k][j] = { os, sous-arbre }, k = 0 (pouce) … 4,
    -- j = 1..3 phalanges. Phalanges absentes ignorées (modèles à 2 os).
    sq.doigts = {}
    for k = 0, 4 do
        local chaine = {}
        for j, suffixe in ipairs({ "", "1", "2" }) do
            local i = Os("R_Finger" .. k .. suffixe)
            if i then chaine[j] = { i, SousArbre(i) } end
        end
        sq.doigts[k] = chaine
    end

    local cou = Os("Neck1")
    sq.cou = cou
    sq.sousCou = cou and SousArbre(cou) or nil

    -- Main sans aucun os enfant (doigts) : hiérarchie pas encore complète,
    -- on s'en sert pour cette image mais on ne la garde pas.
    if #sq.sousMain > 1 then BC.Squelettes[mdl] = sq end
    return sq
end

BC.Squelette = Squelette

-- Repère du buste : devant, gauche, haut (robuste sur tous les playermodels).
local function Buste(ent, sq)
    local m1, m4 = ent:GetBoneMatrix(sq.colonne1), ent:GetBoneMatrix(sq.colonne4)
    local mg, md = ent:GetBoneMatrix(sq.clavG), ent:GetBoneMatrix(sq.clavD)
    if not (m1 and m4 and mg and md) then return nil end

    local U = Normal(m4:GetTranslation() - m1:GetTranslation())
    if not U then return nil end

    local L = mg:GetTranslation() - md:GetTranslation()
    L = Normal(L - U * L:Dot(U))
    if not L then return nil end

    return { F = L:Cross(U), L = L, U = U }
end

------------------------------------------------------------------------------
-- Le bras droit : cinématique inverse à deux segments, puis la main.
-- Mêmes garde-fous que la réanimation : cible toujours à portée, pas d'axe de
-- coude dégénéré, aucune autre entité touchée depuis le rappel.
------------------------------------------------------------------------------

local function Bras(ent, sq, cible, pole, xMain, yMain, f, allonge)
    local mU, mF, mH = ent:GetBoneMatrix(sq.bras), ent:GetBoneMatrix(sq.avbras), ent:GetBoneMatrix(sq.main)
    if not (mU and mF and mH) then return end

    local pU, pF, pH = mU:GetTranslation(), mF:GetTranslation(), mH:GetTranslation()
    local la, lb = pU:Distance(pF), pF:Distance(pH)
    if la < 0.5 or lb < 0.5 then return end

    local n = Normal(cible - pU)
    if not n then return end

    -- Jamais au-delà de 0,9 × la portée : un bras tendu fait partir le coude
    -- n'importe où et étire la manche (vu sur la réanimation le 19/09).
    -- 12/11 : bras pendant presque tendu au repos (au-delà de 0,9) : la limite
    -- part de l'allonge actuelle et rejoint 0,9 avec le geste, sinon la main
    -- était tirée d'un coup dès les premières images.
    local lim = (la + lb) * (allonge or 0.9)
    local dActuelle = pU:Distance(pH)
    if dActuelle > lim then lim = lim + (math.min(dActuelle, (la + lb) * 0.99) - lim) * (1 - (f or 1)) end
    local d = Clamp(pU:Distance(cible), abs(la - lb) + 0.1, lim)

    local m = Normal(pole - n * pole:Dot(n))
    if not m then return end

    local cosA = (la * la + d * d - lb * lb) / (2 * la * d)
    local sinA = sqrt(mmax(0, 1 - cosA * cosA))
    local pE = pU + n * (la * cosA) + m * (la * sinA)
    local pT = pU + n * d

    local u0 = Normal(pF - pU)
    local u1 = Normal(pE - pU)
    local f1 = Normal(pT - pE)
    if not (u0 and u1 and f1) then return end

    -- 12/11 : rotations les plus courtes (bras, puis avant-bras), comme dans
    -- l'atelier Blender. L'ancien alignement sur le plan du coude faisait
    -- pivoter l'os sur lui-même jusqu'à 174° d'une image à l'autre à l'entrée
    -- et à la sortie du geste : le bras « se retournait ».
    local axe, ang = RotCourte(u0, u1)
    if axe then Appliquer(ent, sq.sousBras, Rotation(axe, ang, pU)) end

    mH = ent:GetBoneMatrix(sq.main)
    local fc = mH and Normal(mH:GetTranslation() - pE)
    if fc then
        axe, ang = RotCourte(fc, f1)
        if axe then Appliquer(ent, sq.sousAvbras, Rotation(axe, ang, pE)) end
    end

    mH = ent:GetBoneMatrix(sq.main)
    if not mH then return end

    local xh, zh = Normal(mH:GetForward()), Normal(mH:GetUp())
    local X = Normal(xMain)
    local Y = X and Normal(yMain - X * yMain:Dot(X))
    if not (xh and zh and X and Y) then return end

    local avant = zh
    Appliquer(ent, sq.sousMain, Passage(xh, zh:Cross(xh), zh, X, Y, X:Cross(Y), pT, pT))

    -- Torsion reportée sur les os d'aide de l'avant-bras, sinon poignet tordu.
    local apres = ent:GetBoneMatrix(sq.main)
    apres = apres and apres:GetUp()

    if apres then
        local tw = AngleAutour(avant, apres, f1)
        for _, t in ipairs(sq.torsion) do
            local mb = ent:GetBoneMatrix(t[1])
            if mb then Appliquer(ent, { t[1] }, Rotation(f1, tw * t[2], mb:GetTranslation())) end
        end
    end
end

local function Lisse(x) return x * x * (3 - 2 * x) end

------------------------------------------------------------------------------
-- Poser la main près de la bouche. f = 0 (animation du jeu) … 1 (à la bouche).
------------------------------------------------------------------------------

-- Les gestes sont animés dans Blender (atelier biere-cigarettes/anim, même
-- méthode de pose qu'ici) et exportés en clés dans cl_anims.lua. Une clé
-- décrit, dans le repère du buste (F devant, L gauche, U haut) :
--   pos    : où va le point tenu (goulot, écart des doigts) par rapport aux lèvres,
--   axeZ   : où pointe l'axe « haut » de la main (la bouteille le suit, goulot en -Z),
--   axeX   : où pointent les doigts (redressé perpendiculaire à axeZ),
--   pole   : vers où part le coude, tete : bascule arrière (degrés),
--   doigts : flexion de chaque doigt, cig : cigarette dans les doigts.
-- Repères mesurés le 11/11 : goulot à x 4,7 · y -2,2 · z -8,2 de l'os de la
-- main (w_heineken.mdl) ; écart index/majeur à la 2e jointure x 5,3 · y -0,8.

local function LerpV(a, b, u) return a + (b - a) * u end

-- Clés de l'anim au temps t (0..1) : paramètres de pose, poids, cigarette.
function BC.ClesAu(anim, t)
    local cles = anim and anim.cles
    if not cles then return nil, 0, 0 end

    for i = 1, #cles - 1 do
        local a, b = cles[i], cles[i + 1]
        if t >= a.t and t <= b.t then
            local u = Lisse((t - a.t) / math.max(1e-4, b.t - a.t))
            -- Entrée et sortie : on glisse depuis / vers l'animation du jeu.
            if a.w == 0 then return b, u, (u > 0.5) and b.cig or a.cig end
            if b.w == 0 then return a, 1 - u, (u > 0.5) and b.cig or a.cig end

            local d = {}
            for k = 1, 5 do
                local da, db = a.doigts[k], b.doigts[k]
                d[k] = { da[1] + (db[1] - da[1]) * u, da[2] + (db[2] - da[2]) * u, da[3] + (db[3] - da[3]) * u }
            end
            return {
                pos = LerpV(a.pos, b.pos, u), axeZ = LerpV(a.axeZ, b.axeZ, u), axeX = LerpV(a.axeX, b.axeX, u),
                pole = LerpV(a.pole, b.pole, u), tete = a.tete + (b.tete - a.tete) * u, doigts = d,
            }, 1, (u > 0.5) and b.cig or a.cig
        end
    end
    return nil, 0, 0
end

-- État du geste d'une arme : clé interpolée, poids, cigarette en main.
function BC.EtatGeste(arme)
    if not IsValid(arme) or not arme.GetGesteA then return nil, 0, 0 end

    local debut, fin = arme:GetGesteA(), arme:GetGesteB()
    if (debut or 0) <= 0 or (fin or 0) <= debut then return nil, 0, 0 end

    local now = CurTime()
    if now <= debut or now >= fin then return nil, 0, 0 end

    local nom = BC.AnimsOrdre and BC.AnimsOrdre[arme.GetGesteN and arme:GetGesteN() or 0]
    local anim = nom and BC.Anims[nom]
    if not anim then return nil, 0, 0 end

    local cle, w, cig = BC.ClesAu(anim, (now - debut) / (fin - debut))
    if cle then cle.prise = anim.prise end
    return cle, w, cig or 0
end

-- Geste en cours d'une arme : nom et avancement (0..1), ou nil.
function BC.TempsGeste(arme)
    if not IsValid(arme) or not arme.GetGesteA or not arme.GetGesteN then return nil end
    local debut, fin = arme:GetGesteA(), arme:GetGesteB()
    local now = CurTime()
    if (debut or 0) <= 0 or fin <= debut or now <= debut or now >= fin then return nil end
    return BC.AnimsOrdre and BC.AnimsOrdre[arme:GetGesteN()], (now - debut) / (fin - debut)
end

local function DirBuste(B, v)
    return B.F * v.x + B.L * v.y + B.U * v.z
end

-- Interpolation de deux directions (normalisée), repli sur la cible.
local function Melange(a, b, f)
    return Normal(a + (b - a) * f) or b
end

function BC.PoserMainBouche(ply, f, geste, sansDoigts)
    if not IsValid(ply) or (f or 0) <= 0.02 then return end

    if type(geste) ~= "table" or not geste.pos then return end

    local sq = Squelette(ply)
    if not sq then return end

    local B = Buste(ply, sq)
    local mT, mH = ply:GetBoneMatrix(sq.tete), ply:GetBoneMatrix(sq.main)
    if not (B and mT and mH) then return end

    local ech = ply:GetModelScale() or 1

    -- La bouche : l'attache « mouth » du modèle quand il en a une (mesurée le
    -- 11/11 : 0,7 sous l'os de la tête et 4,3 devant), sinon l'os de la tête.
    -- Les deux réglages en jeu s'y ajoutent.
    -- Pas de GetAttachment ici : dans ce rappel il rend la pose de l'image
    -- PRÉCÉDENTE (tête déjà basculée → bascule comptée deux fois). On prend
    -- l'os de la tête de cette image et l'écart bouche/tête mesuré hors rappel.
    local bouche
    local loc = BC.BoucheLocale[ply:GetModel()]
    if loc then
        bouche = mT * loc
    else
        bouche = mT:GetTranslation() + B.F * (4.3 * ech) - B.U * (0.7 * ech)
    end
    bouche = bouche + B.F * (cvAvant:GetFloat() * ech) + B.U * (cvHaut:GetFloat() * ech)

    -- Tête basculée en arrière (gorgée) : le cou et tout ce qu'il porte
    -- tournent autour de l'axe des épaules ; la bouche suit.
    if geste.tete and sq.cou and sq.sousCou then
        local mC = ply:GetBoneMatrix(sq.cou)
        if mC then
            local D = Rotation(B.L, -math.rad(geste.tete) * f, mC:GetTranslation())
            Appliquer(ply, sq.sousCou, D)
            bouche = D * bouche
        end
    end

    -- Orientation voulue de la main.
    local Z = Normal(DirBuste(B, geste.axeZ))
    local X = Normal(DirBuste(B, geste.axeX))
    if not (Z and X) then return end
    X = Normal(X - Z * X:Dot(Z))
    if not X then return end
    local Y = Z:Cross(X)

    -- On part de l'animation du jeu (f = 0) et on glisse vers la pose (f = 1),
    -- position ET orientation, pour que la main ne pivote pas d'un coup.
    local x0, z0 = Normal(mH:GetForward()), Normal(mH:GetUp())
    if not (x0 and z0) then return end
    z0 = Normal(z0 - x0 * z0:Dot(x0)) or z0
    local Xf, Zf = TournerRepere(x0, z0, X, Z, f)
    if not Xf then return end
    local Yf = Zf:Cross(Xf)

    -- Le point tenu (goulot, écart des doigts) vient sur la bouche, ou devant
    -- elle de « devant » unités (la cigarette sort des lèvres vers l'avant).
    local p = geste.prise * ech
    local but = bouche + DirBuste(B, geste.pos) * ech - (X * p.x + Y * p.y + Z * p.z)
    local depart = mH:GetTranslation()
    local cible = depart + (but - depart) * f

    local pole = Normal(DirBuste(B, geste.pole))
    if not pole then return end
    -- Réglage en jeu : 0 = coude sorti sur le côté, 1 = coude bas.
    local k = Clamp(cvCoude:GetFloat(), 0, 1)
    pole = Normal(pole - B.L * (0.6 * (0.55 - k))) or pole

    -- Le coude part d'où il est (f = 0) et glisse vers celui du geste (f = 1).
    local mU0, mF0 = ply:GetBoneMatrix(sq.bras), ply:GetBoneMatrix(sq.avbras)
    local coude0 = mU0 and mF0 and Normal(mF0:GetTranslation() - mU0:GetTranslation())
    if coude0 then pole = Melange(coude0, pole, f) end

    Bras(ply, sq, cible, pole, Xf, Yf, f, geste.allonge)
    if not sansDoigts then BC.PoserDoigts(ply, sq, geste.doigts, f) end
end

-- Tourne la main (et les doigts) autour du poignet, d'un angle exprimé dans
-- le repère de la main ; le bras ne bouge pas.
function BC.PoserPoignet(ply, ang)
    local sq = Squelette(ply)
    local mH = sq and ply:GetBoneMatrix(sq.main)
    if not mH then return end
    local R = Matrix()
    R:SetAngles(ang)
    local D = mH * R * mH:GetInverseTR()
    Appliquer(ply, sq.sousMain, D)
end

-- Doigts : pour chaque doigt k (0 pouce … 4 auriculaire), trois angles de
-- flexion en degrés (phalanges 1, 2, 3). Les quatre doigts plient autour de
-- l'axe « haut » de la main (ligne des jointures) vers la paume ; le pouce
-- plie autour de l'axe des doigts. Appliqués de la base vers le bout, chaque
-- rotation entraînant la suite du doigt.
function BC.PoserDoigts(ply, sq, doigts, f)
    if not doigts or not sq.doigts then return end

    local mH = ply:GetBoneMatrix(sq.main)
    if not mH then return end
    local zh, xh = Normal(mH:GetUp()), Normal(mH:GetForward())
    if not (zh and xh) then return end

    for k = 0, 4 do
        local angles, chaine = doigts[k + 1], sq.doigts[k]
        if angles and chaine then
            local axe = (k == 0) and xh or -zh
            for j = 1, 3 do
                local os, a = chaine[j], angles[j]
                if os and a and a ~= 0 then
                    local m = ply:GetBoneMatrix(os[1])
                    if m then
                        Appliquer(ply, os[2], Rotation(axe, math.rad(a) * f, m:GetTranslation()))
                    end
                end
            end
        end
    end
end

------------------------------------------------------------------------------
-- Branchement : un seul rappel par joueur, posé au premier dessin de l'arme.
-- Il ne fait rien tant qu'aucun geste n'est en cours.
------------------------------------------------------------------------------

local function Rappel(ply)
    local arme = ply:GetActiveWeapon()
    if not IsValid(arme) or not arme.LBDH_BC_Geste then return end

    local cle, w = BC.EtatGeste(arme)
    local actif = cle and cle.pos and w > 0

    -- Pose de repos (bière : bouteille tenue droite, bras le long du corps).
    -- Le geste part de là et y revient ; ses doigts s'effacent devant ceux du geste.
    local nomRepos = arme.LBDH_BC_Repos
    if isfunction(nomRepos) then nomRepos = nomRepos(arme) end
    local repos = nomRepos and BC.Repos and BC.Repos[nomRepos]
    if repos and repos.brasNaturel then
        -- 13/11 : bras du jeu laissé tel quel (tendu le long du corps) ; seul
        -- le poignet tourne (angle dans le repère de la main).
        if repos.poignet then BC.PoserPoignet(ply, repos.poignet) end
    elseif repos then
        BC.PoserMainBouche(ply, 1, repos, true)
    end

    if actif then BC.PoserMainBouche(ply, w, cle) end

    if repos then
        local poids = actif and (1 - w) or 1
        local sq = poids > 0.02 and Squelette(ply)
        if sq then BC.PoserDoigts(ply, sq, repos.doigts, poids) end
    end

    -- Objet tenu au repos (cigarette, paquet), bras le long du corps : seuls
    -- les doigts bougent ; ils s'effacent pendant que l'anim prend la main.
    local preset = arme.LBDH_BC_DoigtsRepos and BC.DoigtsPresets and BC.DoigtsPresets[arme:LBDH_BC_DoigtsRepos() or ""]
    if preset then
        local poids = actif and (1 - w) or 1
        if poids > 0.02 then
            local sq = Squelette(ply)
            if sq then BC.PoserDoigts(ply, sq, preset, poids) end
        end
    end
end

BC.GesteRappel = Rappel

-- Écart bouche/tête dans le repère de l'os de la tête, par modèle. Mesuré
-- hors du rappel (au dessin de l'arme) : attache et os viennent alors de la
-- même pose, quelle qu'elle soit, donc l'écart est juste.
BC.BoucheLocale = {}

function BC.MesurerBouche(ply)
    local mdl = ply:GetModel()
    if not mdl or BC.BoucheLocale[mdl] ~= nil then return end

    local a = ply:LookupAttachment("mouth")
    local t = ply:LookupBone("ValveBiped.Bip01_Head1")
    if not (a and a > 0 and t) then
        BC.BoucheLocale[mdl] = false
        return
    end

    local att, mT = ply:GetAttachment(a), ply:GetBoneMatrix(t)
    if att and mT then BC.BoucheLocale[mdl] = mT:GetInverseTR() * att.Pos end
end

-- 13/11 : le rappel disparaît quand le joueur change de modèle (tenue,
-- métier) alors que le drapeau restait posé : plus aucune pose, plus aucun
-- geste ne s'appliquait (vu sur lui : 0 rappel sur le joueur). On vérifie
-- donc qu'il est toujours là, et on le repose sinon.
local function RappelPresent(ply)
    local id = ply.LBDH_BC_Rappel
    if not id or ply.LBDH_BC_RappelModele ~= ply:GetModel() then return false end
    local cbs = ply:GetCallbacks("BuildBonePositions")
    return cbs ~= nil and cbs[id] ~= nil
end

function BC.AccrocherGeste(ply)
    if not IsValid(ply) then return end
    BC.MesurerBouche(ply)
    if RappelPresent(ply) then return end

    if ply.LBDH_BC_Rappel then pcall(ply.RemoveCallback, ply, "BuildBonePositions", ply.LBDH_BC_Rappel) end
    ply.LBDH_BC_RappelModele = ply:GetModel()
    ply.LBDH_BC_Rappel = ply:AddCallback("BuildBonePositions", function(p)
        local ok, err = pcall(BC.GesteRappel, p)

        if not ok and not BC.GesteErreurVue then
            BC.GesteErreurVue = true
            ErrorNoHalt("[lbdh_biere_cigarettes] geste : " .. tostring(err) .. "\n")
        end
    end)
end

