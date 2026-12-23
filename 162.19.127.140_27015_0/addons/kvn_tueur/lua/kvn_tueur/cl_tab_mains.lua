-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_tab_mains.lua

































KvnTueur = KvnTueur or {}
KvnTueur.Tab = KvnTueur.Tab or {}
local TB = KvnTueur.Tab
local ARME = "kvn_tueur_tablette"

local sqrt, abs, max, min, floor, cos, sin, rad = math.sqrt, math.abs, math.max, math.min, math.floor, math.cos, math.sin, math.rad
local Clamp = math.Clamp

local function MD() return TB.Modele end





local MM = 1 / 25.4
local REPLI = { L = 281.6 * MM, BORD = 9.0 * MM, E = 5.6 * MM, RC = 18 * MM }
REPLI.AL = REPLI.L - 2 * REPLI.BORD
REPLI.AR = REPLI.RC - REPLI.BORD
local L = REPLI.L
local function cotes()
    local md = TB.Modele
    return md and md.AR and md or REPLI
end





local function mul(o, a, b)
    local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12]
    local b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12 = b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]
    o[1] = a1 * b1 + a2 * b5 + a3 * b9
    o[2] = a1 * b2 + a2 * b6 + a3 * b10
    o[3] = a1 * b3 + a2 * b7 + a3 * b11
    o[4] = a1 * b4 + a2 * b8 + a3 * b12 + a4
    o[5] = a5 * b1 + a6 * b5 + a7 * b9
    o[6] = a5 * b2 + a6 * b6 + a7 * b10
    o[7] = a5 * b3 + a6 * b7 + a7 * b11
    o[8] = a5 * b4 + a6 * b8 + a7 * b12 + a8
    o[9] = a9 * b1 + a10 * b5 + a11 * b9
    o[10] = a9 * b2 + a10 * b6 + a11 * b10
    o[11] = a9 * b3 + a10 * b7 + a11 * b11
    o[12] = a9 * b4 + a10 * b8 + a11 * b12 + a12
    return o
end


local function mulInv(o, a, b)
    local r1, r2, r3, r4, r5, r6, r7, r8, r9 = a[1], a[5], a[9], a[2], a[6], a[10], a[3], a[7], a[11]
    local tx, ty, tz = -(a[1] * a[4] + a[5] * a[8] + a[9] * a[12]), -(a[2] * a[4] + a[6] * a[8] + a[10] * a[12]), -(a[3] * a[4] + a[7] * a[8] + a[11] * a[12])
    local b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12 = b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]
    o[1] = r1 * b1 + r2 * b5 + r3 * b9
    o[2] = r1 * b2 + r2 * b6 + r3 * b10
    o[3] = r1 * b3 + r2 * b7 + r3 * b11
    o[4] = r1 * b4 + r2 * b8 + r3 * b12 + tx
    o[5] = r4 * b1 + r5 * b5 + r6 * b9
    o[6] = r4 * b2 + r5 * b6 + r6 * b10
    o[7] = r4 * b3 + r5 * b7 + r6 * b11
    o[8] = r4 * b4 + r5 * b8 + r6 * b12 + ty
    o[9] = r7 * b1 + r8 * b5 + r9 * b9
    o[10] = r7 * b2 + r8 * b6 + r9 * b10
    o[11] = r7 * b3 + r8 * b7 + r9 * b11
    o[12] = r7 * b4 + r8 * b8 + r9 * b12 + tz
    return o
end

local function depuis(o, vm)
    local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = vm:Unpack()
    o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8], o[9], o[10], o[11], o[12] = a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12
    return o
end

local function vers(vm, a)
    vm:SetUnpacked(a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12], 0, 0, 0, 1)
    return vm
end

local function nouvelle() return { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0 } end


local function rotation(a)
    local m = Matrix()
    m:Rotate(a)
    return depuis(nouvelle(), m)
end


local function repere(o, xx, xy, xz, yx, yy, yz, px, py, pz)
    local l = sqrt(xx * xx + xy * xy + xz * xz)
    xx, xy, xz = xx / l, xy / l, xz / l
    local k = yx * xx + yy * xy + yz * xz
    yx, yy, yz = yx - k * xx, yy - k * xy, yz - k * xz
    l = sqrt(yx * yx + yy * yy + yz * yz)
    if l < 1e-6 then yx, yy, yz = -xy, xx, 0 l = sqrt(yx * yx + yy * yy) + 1e-9 end
    yx, yy, yz = yx / l, yy / l, yz / l
    local zx, zy, zz = xy * yz - xz * yy, xz * yx - xx * yz, xx * yy - xy * yx
    o[1], o[2], o[3], o[4] = xx, yx, zx, px
    o[5], o[6], o[7], o[8] = xy, yy, zy, py
    o[9], o[10], o[11], o[12] = xz, yz, zz, pz
    return o
end


local squelettes = {}
local function squelette(modele, sequence)
    local cle = modele .. "|" .. (sequence or "")
    if squelettes[cle] ~= nil then return squelettes[cle] or nil end
    squelettes[cle] = false
    local e = ClientsideModel(modele, RENDERGROUP_OTHER)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    e:SetPos(Vector(0, 0, 0))
    e:SetAngles(Angle(0, 0, 0))
    if sequence then
        local s = e:LookupSequence(sequence)
        if s and s >= 0 then e:ResetSequence(s) e:SetCycle(0) end
    end
    e:InvalidateBoneCache()
    e:SetupBones()
    local t = { n = e:GetBoneCount(), nom = {}, parent = {}, abs = {}, loc = {}, idx = {} }
    for i = 0, t.n - 1 do
        local nom = e:GetBoneName(i)
        t.nom[i], t.idx[nom], t.parent[i] = nom, i, e:GetBoneParent(i)
        local m = e:GetBoneMatrix(i)
        if m then t.abs[i] = depuis(nouvelle(), m) end
    end
    for i = 0, t.n - 1 do
        local p = t.parent[i]
        if t.abs[i] then
            t.loc[i] = (p >= 0 and t.abs[p]) and mulInv(nouvelle(), t.abs[p], t.abs[i]) or depuis(nouvelle(), vers(Matrix(), t.abs[i]))
        end
    end
    e:Remove()
    squelettes[cle] = t
    return t
end




TB.Reglages = TB.Reglages or {



    prise = { pos = Vector(L / 2 + 1.9, -1.3, -1.6), doigts = Vector(-0.9, 0.44, 0), dos = Vector(0.1, 0, -1) },


    doigts = { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } },
    pouce = { Angle(0, 0, 0), Angle(0, 0, 0), Angle(0, 0, 0) },

    epaule = Vector(2.2, -7.2, -10.6), pole = Vector(-0.25, -0.55, -1),

    bas = { o = Vector(0, -2.8, 15.6), a = Angle(0, 0, -38) },
    sortie = { o = Vector(0, -9, -3), a = Angle(0, 0, -20) },

    monde = { avant = 13.5, haut = -9.5, inclinaison = 52, pole = Vector(-0.35, 0.55, -1) },





    priseMonde = { pos = Vector(L / 2 + 0.74, -1.46, 3.63), doigts = Vector(0.02, 0.05, -1), dos = Vector(1, 0, 0) },
    doigtsMonde = { { -60, -35, -26 }, { -60, -35, -26 }, { -60, -35, -26 }, { -60, -37, -28 } },
    pouceMonde = { Angle(9, -19, -15), Angle(0, 3, 0), Angle(0, 14, 0) },
    fov = 62,
}
local RG = TB.Reglages

local prises, prisesM = {}, {}
local plis, plisM = {}, {}
local function calculerUne(pr, pl, prise, doigts, pouce)
    local p, x, y = prise.pos, prise.doigts, prise.dos
    pr[1] = repere(nouvelle(), x.x, x.y, x.z, y.x, y.y, y.z, p.x, p.y, p.z)
    pr[2] = repere(nouvelle(), -x.x, x.y, x.z, -y.x, y.y, y.z, -p.x, p.y, p.z)
    for cote = 1, 2 do
        local s = cote == 1 and 1 or -1
        local t = {}
        for d = 1, 4 do
            for j = 1, 3 do
                t["Finger" .. d .. (j == 1 and "" or tostring(j - 1))] = rotation(Angle(0, doigts[d][j], 0))
            end
        end
        for j, suffixe in ipairs({ "0", "01", "02" }) do
            local a = pouce[j]
            t["Finger" .. suffixe] = rotation(Angle(a.p * s, a.y, a.r * s))
        end
        pl[cote] = t
    end
end
local function calculerPrise()
    calculerUne(prises, plis, RG.prise, RG.doigts, RG.pouce)
    calculerUne(prisesM, plisM, RG.priseMonde, RG.doigtsMonde, RG.pouceMonde)
end
calculerPrise()
function TB.Regler(r)
    for k, v in pairs(r or {}) do RG[k] = v end
    calculerPrise()
end




local function bras(haut, avant, sx, sy, sz, wx, wy, wz, px, py, pz, l1, l2)
    local dx, dy, dz = wx - sx, wy - sy, wz - sz
    local d = sqrt(dx * dx + dy * dy + dz * dz)
    if d < 1e-4 then d, dx, dy, dz = 1e-4, 1, 0, 0 end
    dx, dy, dz = dx / d, dy / d, dz / d
    local dd = Clamp(d, abs(l1 - l2) + 0.05, (l1 + l2) * 0.999)
    local k = px * dx + py * dy + pz * dz
    local qx, qy, qz = px - k * dx, py - k * dy, pz - k * dz
    local ql = sqrt(qx * qx + qy * qy + qz * qz)
    if ql < 1e-5 then qx, qy, qz, ql = -dy, dx, 0, sqrt(dx * dx + dy * dy) + 1e-9 end
    qx, qy, qz = qx / ql, qy / ql, qz / ql
    local a = (l1 * l1 - l2 * l2 + dd * dd) / (2 * dd)
    local h = sqrt(max(l1 * l1 - a * a, 0))
    local ex, ey, ez = sx + dx * a + qx * h, sy + dy * a + qy * h, sz + dz * a + qz * h

    local ux, uy, uz = ex - sx, ey - sy, ez - sz
    local ul = sqrt(ux * ux + uy * uy + uz * uz)
    ux, uy, uz = ux / ul, uy / ul, uz / ul
    local fx, fy, fz = wx - ex, wy - ey, wz - ez
    local fl = sqrt(fx * fx + fy * fy + fz * fz)
    if fl < 1e-6 then fx, fy, fz, fl = dx, dy, dz, 1 end
    fx, fy, fz = fx / fl, fy / fl, fz / fl
    local zx, zy, zz = fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux
    local zl = sqrt(zx * zx + zy * zy + zz * zz)
    if zl < 1e-4 then

        zx, zy, zz = qy * dz - qz * dy, qz * dx - qx * dz, qx * dy - qy * dx
        zl = sqrt(zx * zx + zy * zy + zz * zz) + 1e-9
    end
    zx, zy, zz = zx / zl, zy / zl, zz / zl

    local yx, yy, yz = zy * uz - zz * uy, zz * ux - zx * uz, zx * uy - zy * ux
    haut[1], haut[2], haut[3], haut[4] = ux, yx, zx, sx
    haut[5], haut[6], haut[7], haut[8] = uy, yy, zy, sy
    haut[9], haut[10], haut[11], haut[12] = uz, yz, zz, sz
    yx, yy, yz = zy * fz - zz * fy, zz * fx - zx * fz, zx * fy - zy * fx
    avant[1], avant[2], avant[3], avant[4] = fx, yx, zx, ex
    avant[5], avant[6], avant[7], avant[8] = fy, yy, zy, ey
    avant[9], avant[10], avant[11], avant[12] = fz, yz, zz, ez
end



local COTES = { "R", "L" }
local function planBras(sq, cible)
    local plan = { cotes = {} }
    for c, lettre in ipairs(COTES) do
        local p = "ValveBiped.Bip01_" .. lettre .. "_"
        local haut, avant, main, clav = cible:LookupBone(p .. "UpperArm"), cible:LookupBone(p .. "Forearm"), cible:LookupBone(p .. "Hand"), cible:LookupBone(p .. "Clavicle")
        local rh, ra, rm = sq.idx[p .. "UpperArm"], sq.idx[p .. "Forearm"], sq.idx[p .. "Hand"]
        if not (haut and avant and main and rh and ra and rm and sq.abs[rh] and sq.abs[ra] and sq.abs[rm]) then return nil end
        local function dist(i, j) local a, b = sq.abs[i], sq.abs[j] return sqrt((a[4] - b[4]) ^ 2 + (a[8] - b[8]) ^ 2 + (a[12] - b[12]) ^ 2) end
        local cote = { haut = haut, avant = avant, main = main, clav = clav, l1 = dist(rh, ra), l2 = dist(ra, rm),
            mHaut = nouvelle(), mAvant = nouvelle(), mMain = nouvelle(), enfants = {}, rep = {} }


        local matrice = { [rh] = cote.mHaut, [ra] = cote.mAvant, [rm] = cote.mMain }
        for i = 0, sq.n - 1 do
            local pr = sq.parent[i]
            if not matrice[i] and pr >= 0 and matrice[pr] and sq.loc[i] then
                local ci = cible:LookupBone(sq.nom[i])
                local suffixe = string.match(sq.nom[i], "_(Finger%d+)$")


                local absolu = suffixe ~= nil and string.match(suffixe, "^Finger[1-4]") ~= nil
                local groupe = suffixe and "doigt" or (string.find(sq.nom[i], "Anim_Attachment", 1, true) and "attache" or "aide")
                local e = { os = ci, pm = matrice[pr], loc = sq.loc[i], m = nouvelle(), doigt = suffixe, absolu = absolu, groupe = groupe, tmp = suffixe and nouvelle() or nil }
                matrice[i] = e.m
                cote.enfants[#cote.enfants + 1] = e
                if ci and not cote.rep[groupe] then cote.rep[groupe] = ci end
            end
        end
        plan.cotes[c] = cote
    end
    return plan
end

local scratch = Matrix()
local IDENTITE = nouvelle()
local ATTENTE = 15
local UTILISE = BONE_USED_BY_ANYTHING or 524032

local function ecrire(ent, os, m, verifier)
    if verifier and not ent:BoneHasFlag(os, UTILISE) then return false end
    vers(scratch, m)
    ent:SetBoneMatrix(os, scratch)
    return true
end



local function poserCote(ent, cote, c, verifier, ok, jeu)
    if not ecrire(ent, cote.haut, cote.mHaut, verifier) then return end
    ecrire(ent, cote.avant, cote.mAvant, verifier)
    ecrire(ent, cote.main, cote.mMain, verifier)
    local pl = (jeu or plis)[c]
    for _, e in ipairs(cote.enfants) do
        local pli = e.doigt and pl[e.doigt]
        if e.absolu then
            local r, t, l = pli or IDENTITE, e.tmp, e.loc
            t[1], t[2], t[3], t[4] = r[1], r[2], r[3], l[4]
            t[5], t[6], t[7], t[8] = r[5], r[6], r[7], l[8]
            t[9], t[10], t[11], t[12] = r[9], r[10], r[11], l[12]
            mul(e.m, e.pm, t)
        elseif pli then
            mul(e.tmp, e.loc, pli)
            mul(e.m, e.pm, e.tmp)
        else
            mul(e.m, e.pm, e.loc)
        end
        if e.os and (not ok or ok[e.groupe]) then ecrire(ent, e.os, e.m, verifier) end
    end
end





local VM_MODELE = "models/weapons/c_arms.mdl"
local DUREE_SORTIE = 0.35




local DUREE_OUVRIR, DUREE_FERMER = 0.40, 0.30
TB.PAUSE_FERMER = 0.07
local BEZ_OUVRIR = { 0.30, 0.0, 0.10, 1.0 }
local BEZ_FERMER = { 0.40, 0.0, 0.20, 1.0 }
local P = TB.P or {}
TB.P = P
P.tabLoc, P.vmW = P.tabLoc or nouvelle(), P.vmW or nouvelle()
P.vit = P.vit or 0
local O = TB.O or { etat = "ferme", t = 0 }
TB.O = O
local mVM, mTabLocal, mTab = Matrix(), Matrix(), Matrix()
local aTmp = Angle()
local tmpA, tmpH, tmpF, tmpC = nouvelle(), nouvelle(), nouvelle(), nouvelle()

local function lisse(x) return x * x * (3 - 2 * x) end



local function bezier(c, x)
    if x <= 0 then return 0 elseif x >= 1 then return 1 end
    local x1, y1, x2, y2 = c[1], c[2], c[3], c[4]
    local t = x
    for _ = 1, 8 do
        local u = 1 - t
        local bx = 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t - x
        local d = 3 * u * u * x1 + 6 * u * t * (x2 - x1) + 3 * t * t * (1 - x2)
        if abs(bx) < 1e-5 then break end
        if abs(d) < 1e-6 then break end
        t = Clamp(t - bx / d, 0, 1)
    end
    local u = 1 - t
    return 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t
end

local function bezierInverse(c, y)
    local a, b = 0, 1
    for _ = 1, 20 do
        local m = (a + b) / 2
        if bezier(c, m) < y then a = m else b = m end
    end
    return (a + b) / 2
end




local function vueDepuisAxes(vm, pos, ang)
    local p, y, r = rad(ang.p), rad(ang.y), rad(ang.r)
    local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(r), cos(r)
    vm:SetUnpacked(cp * cy, sr * sp * cy - cr * sy, cr * sp * cy + sr * sy, pos.x,
                   cp * sy, sr * sp * sy + cr * cy, cr * sp * sy - sr * cy, pos.y,
                   -sp,     sr * cp,                cr * cp,                pos.z,
                   0, 0, 0, 1)
end

local function preparerVue(vm)
    local ref = squelette(VM_MODELE, "reference")
    local idle = squelette(VM_MODELE, "fists_idle_01")
    if not ref or not idle then return end
    P.plan = planBras(ref, vm)
    P.tronc = {}
    for _, nom in ipairs({ "ValveBiped.Bip01_Spine4" }) do
        local i, o = idle.idx[nom], vm:LookupBone(nom)
        if i and o and idle.abs[i] then P.tronc[#P.tronc + 1] = { os = o, abs = idle.abs[i], m = nouvelle() } end
    end
    P.clav = {}
    for c, lettre in ipairs(COTES) do
        local nom = "ValveBiped.Bip01_" .. lettre .. "_Clavicle"
        local i, o = idle.idx[nom], vm:LookupBone(nom)
        if i and o and idle.abs[i] then P.clav[c] = { os = o, abs = idle.abs[i], m = nouvelle() } end
    end
end

local function retirerRappelVue()
    if not P.cb or P.retrait then return end
    P.retrait = true
    local vm, cb = P.vm, P.cb
    timer.Simple(0, function()
        if IsValid(vm) then vm:RemoveCallback("BuildBonePositions", cb) end
        if P.cb == cb then P.cb, P.vm = nil, nil end
        P.retrait = false
    end)
end


local function poserVue(ent, W, tabLoc)
    if not P.plan or not P.tronc or not P.clav then return end
    for _, o in ipairs(P.tronc) do
        mul(o.m, W, o.abs)
        ecrire(ent, o.os, o.m, true)
    end
    local ep, po = RG.epaule, RG.pole
    for c, cote in ipairs(P.plan.cotes) do
        local s = c == 1 and 1 or -1
        local sx, sy, sz = ep.x, ep.y * s, ep.z

        local cl = P.clav[c]
        if cl then
            local a = cl.abs
            repere(tmpC, sx - a[4], sy - a[8], sz - a[12], a[2], a[6], a[10], a[4], a[8], a[12])
            mul(cl.m, W, tmpC)
            ecrire(ent, cl.os, cl.m, true)
        end

        mul(tmpA, tabLoc, prises[c])
        bras(tmpH, tmpF, sx, sy, sz, tmpA[4], tmpA[8], tmpA[12], po.x, po.y * s, po.z, cote.l1, cote.l2)
        mul(cote.mHaut, W, tmpH)
        mul(cote.mAvant, W, tmpF)
        mul(cote.mMain, W, tmpA)
        poserCote(ent, cote, c, true)
    end
end

local function enMain(ply)
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == ARME
end

local function rappelVue(ent)
    if not enMain(LocalPlayer()) or ent:GetModel() ~= VM_MODELE then retirerRappelVue() return end
    if not P.ecrire or P.frame ~= FrameNumber() or not P.plan then return end
    poserVue(ent, P.vmW, P.tabLoc)
end
TB.RappelVue = rappelVue

function TB.Deploiement(w, force)
    if P.arme == w and not force then return end
    P.arme = w
    P.sortieA = RealTime()
    TB.SurveillerVue()
end

function TB.Rangement(w)
    if w and P.arme ~= w then return end
    if O.etat ~= "ferme" then TB.Fermer(true) end
    retirerRappelVue()
    P.arme = nil
end


local function poseLocale(ox, oy, oz, ap, ay, ar)

    mTabLocal:SetUnpacked(0, 0, -1, oz, -1, 0, 0, -ox, 0, 1, 0, oy, 0, 0, 0, 1)
    aTmp.p, aTmp.y, aTmp.r = ap, ay, ar
    mTabLocal:Rotate(aTmp)
end


local function poseEnMain()
    local rt = RealTime()
    local b, so = RG.bas, RG.sortie
    local ox, oy, oz = b.o.x, b.o.y, b.o.z
    local ap, ay, ar = b.a.p, b.a.y, b.a.r

    local s = 1 - lisse(Clamp((rt - (P.sortieA or 0)) / DUREE_SORTIE, 0, 1))
    if s > 0 then
        ox, oy, oz = ox + so.o.x * s, oy + so.o.y * s, oz + so.o.z * s
        ap, ay, ar = ap + so.a.p * s, ay + so.a.y * s, ar + so.a.r * s
    end

    local ply = LocalPlayer()
    if rt - (P.vitA or 0) > 0.1 and IsValid(ply) then
        P.vitA = rt
        P.vitCible = min(ply:GetVelocity():Length2D() / 220, 1) * (ply:IsOnGround() and 1 or 0.4)
    end
    P.vit = P.vit + ((P.vitCible or 0) - P.vit) * min(FrameTime() * 7, 1)
    local v = P.vit
    local ct = CurTime()
    ox = ox + cos(ct * 5.6) * 0.30 * v
    oy = oy - abs(sin(ct * 5.6)) * 0.36 * v + sin(rt * 1.7) * 0.045
    ar = ar + sin(ct * 5.6) * 0.9 * v
    ay = ay + cos(ct * 5.6) * 0.6 * v
    return ox, oy, oz, ap, ay, ar
end

function TB.PositionVue(w, pos, ang)


    if P.arme ~= w or (FrameNumber() - (P.frame or -100) > 30 and O.etat == "ferme") then TB.Deploiement(w, true) end
    local ox, oy, oz, ap, ay, ar = poseEnMain()
    P.ox, P.oy, P.oz, P.ap, P.ay, P.ar = ox, oy, oz, ap, ay, ar


    vueDepuisAxes(mVM, pos, ang)
    poseLocale(ox, oy, oz, ap, ay, ar)
    mTab:Set(mVM)
    mTab:Mul(mTabLocal)
    depuis(P.tabLoc, mTabLocal)
    depuis(P.vmW, mVM)
    P.frame = FrameNumber()
    return pos, ang
end

local ANGLE_NUL, ECHELLE_UNE, DECALAGE_NUL = Angle(0, 0, 0), Vector(1, 1, 1), Vector(0, 0, 0)
function TB.PreVue(w, vm)
    if P.arme ~= w then TB.Deploiement(w) end
    if vm:GetModel() ~= VM_MODELE then return end


    if vm:HasBoneManipulations() then
        for i = 0, vm:GetBoneCount() - 1 do
            vm:ManipulateBoneAngles(i, ANGLE_NUL)
            vm:ManipulateBoneScale(i, ECHELLE_UNE)
            vm:ManipulateBonePosition(i, DECALAGE_NUL)
        end
    end
    if P.vm ~= vm or not P.cb then
        if IsValid(P.vm) and P.cb then P.vm:RemoveCallback("BuildBonePositions", P.cb) end
        P.vm = vm
        P.cb = vm:AddCallback("BuildBonePositions", function(e) TB.RappelVue(e) end)
        P.cbImage = FrameNumber()
        P.retrait = false
    end
    if not P.plan then preparerVue(vm) end
end



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local lumMains = { t = -1, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 } }


local LUEUR = { 0.025, 0.027, 0.033 }






local GAIN_PEAU = { 1.87, 1.66, 1.41 }
local lumOuverte = { {}, {}, {}, {}, {}, {} }
local function relever(nx, ny, nz)
    local o = EyePos()
    for i = 1, 6 do
        local l = render.ComputeLighting(o, DIRS[i])
        local d = DIRS[i]
        local k = max(0, -(d.x * nx + d.y * ny + d.z * nz))
        local c = lumMains[i]
        c[1], c[2], c[3] = max(l.x, 0.035) + LUEUR[1] * k, max(l.y, 0.035) + LUEUR[2] * k, max(l.z, 0.035) + LUEUR[3] * k
    end
end
local function etalonne()
    local G = KvnGraphismes
    if G and isfunction(G.Actif) then
        local ok, v = pcall(G.Actif)
        return ok and v == true
    end
    return false
end
TB.Etalonne = etalonne

local function figerLumiere()
    if RealTime() - lumMains.t > 2 then
        local _, _, nx, _, _, _, ny, _, _, _, nz = mTab:Unpack()
        relever(nx, ny, nz)
        lumMains.t = RealTime()
    end
    local g = etalonne() and GAIN_PEAU or nil
    for i = 1, 6 do
        local c, o = lumMains[i], lumOuverte[i]
        o[1], o[2], o[3] = c[1] * (g and g[1] or 1), c[2] * (g and g[2] or 1), c[3] * (g and g[3] or 1)
    end
    lumOuverte.pret = true
end

local function dessinerMains(ply, studio)
    local h = ply:GetHands()
    if not IsValid(h) or not IsValid(h:GetParent()) then return end
    local rt = RealTime()
    if studio then
        if not lumOuverte.pret then figerLumiere() end
    elseif rt - lumMains.t > 0.1 then
        lumMains.t = rt

        local _, _, nx, _, _, _, ny, _, _, _, nz = mTab:Unpack()
        relever(nx, ny, nz)
    end
    render.SuppressEngineLighting(true)
    P.lumiereCoupee = true
    local src = studio and lumOuverte or lumMains
    for i = 1, 6 do
        local c = src[i]
        render.SetModelLighting(i - 1, c[1], c[2], c[3])
    end

    if studio then h:InvalidateBoneCache() end
    h:DrawModel()
    render.SuppressEngineLighting(false)
    P.lumiereCoupee = false
end




local function poserEtDessinerMains(vm, studio)
    local ply = LocalPlayer()
    local h = ply:GetHands()
    local mdl = IsValid(h) and h:GetModel() or ""
    local f = FrameNumber()
    if h ~= P.mains or mdl ~= P.mainsModele then P.mains, P.mainsModele, P.mainsImage = h, mdl, f end
    if P.cb and P.plan and f - (P.mainsImage or 0) >= ATTENTE and f - (P.cbImage or 0) >= ATTENTE then
        P.ecrire = true
        vm:InvalidateBoneCache()
        vm:SetupBones()
        P.ecrire = false
        dessinerMains(ply, studio)
    end
end

local vOeil = Vector()
local vCentre, vDroite = Vector(), Vector()

local optsVue = { ecran = "verrou", cle = "vue", plancher = 0.15, reflet = 0.10, pos = vOeil, oeil = vOeil }
function TB.PostVue(w, vm)
    local f = FrameNumber()
    if P.frame ~= f then return end

    if O.etat ~= "ferme" then return end
    local md = MD()
    if not md or not md.Dessiner then return end
    vOeil:SetUnpacked(P.vmW[4], P.vmW[8], P.vmW[12])
    P.nlVue = md.Dessiner(mTab, optsVue) or P.nlVue




    if f - (P.ecranImage or -9) >= 3 then
        local t = P.tabLoc
        vCentre:SetUnpacked(mTab:GetField(1, 4), mTab:GetField(2, 4), mTab:GetField(3, 4))
        vDroite:SetUnpacked(vCentre.x + mTab:GetField(1, 1), vCentre.y + mTab:GetField(2, 1), vCentre.z + mTab:GetField(3, 1))
        local c, d = vCentre:ToScreen(), vDroite:ToScreen()
        P.ecranX, P.ecranY, P.ecranU, P.ecranAv, P.ecranImage = c.x, c.y, abs(d.x - c.x), t[4], f
        P.ecranOx, P.ecranOy = P.ox, P.oy
    end
    poserEtDessinerMains(vm, false)
end




function TB.AideHUD(w) end





local VARIABLE_3E = "simple_thirdperson_enabled"
function TB.SurveillerVue()
    if timer.Exists("KvnTueurTab_Vue") then return end
    timer.Create("KvnTueurTab_Vue", 0.1, 0, function()
        local cv = GetConVar(VARIABLE_3E)
        local tenue = enMain(LocalPlayer())
        if cv and tenue and cv:GetBool() then
            TB.rendre3e = true
            RunConsoleCommand(VARIABLE_3E, "0")
        elseif not tenue then
            if TB.rendre3e then
                TB.rendre3e = false
                RunConsoleCommand(VARIABLE_3E, "1")
            end
            timer.Remove("KvnTueurTab_Vue")
        end
    end)
end
hook.Add("ShutDown", "KvnTueurTab_Vue", function()
    if TB.rendre3e then RunConsoleCommand(VARIABLE_3E, "1") end
end)




local J = TB.J or setmetatable({}, { __mode = "k" })
TB.J = J





local function passeJoueur(ply)
    local d = J[ply]
    if not d or d.retrait or d.ecrire or not d.cb then return end
    d.ecrire = true
    ply:InvalidateBoneCache()
    ply:SetupBones()
    d.ecrire = false
end

local function surveillerDessins()
    if next(J) ~= nil then
        hook.Add("PrePlayerDraw", "KvnTueurTab_Pose", function(ply) passeJoueur(ply) end)
    else
        hook.Remove("PrePlayerDraw", "KvnTueurTab_Pose")
    end
end

local function retirerRappelJoueur(ply)
    local d = J[ply]
    if not d or d.retrait then return end
    d.retrait = true
    timer.Simple(0, function()
        if IsValid(ply) and d.cb then ply:RemoveCallback("BuildBonePositions", d.cb) end
        if J[ply] == d then J[ply] = nil end
        surveillerDessins()
    end)
end


local function repereMonde(d, ply)
    if not d.spine then d.spine = ply:LookupBone("ValveBiped.Bip01_Spine4") or ply:LookupBone("ValveBiped.Bip01_Spine2") or -1 end
    local px, py, pz
    local ms = d.spine >= 0 and ply:GetBoneMatrix(d.spine)
    if ms then
        local _, _, _, x, _, _, _, y, _, _, _, z = ms:Unpack()
        px, py, pz = x, y, z
    else
        local p = ply:GetPos()
        px, py, pz = p.x, p.y, p.z + (ply:Crouching() and 30 or 52)
    end
    local lacet = rad(ply:EyeAngles().y)
    local fx, fy = cos(lacet), sin(lacet)
    local M = RG.monde
    local phi = rad(M.inclinaison)
    local cp, sp = cos(phi), sin(phi)
    local cx, cy, cz = px + fx * M.avant, py + fy * M.avant, pz + M.haut
    local t = d.mTab

    t[1], t[2], t[3], t[4] = fy, fx * cp, -fx * sp, cx
    t[5], t[6], t[7], t[8] = -fx, fy * cp, -fy * sp, cy
    t[9], t[10], t[11], t[12] = 0, sp, cp, cz
    d.fx, d.fy = fx, fy
    d.frame = FrameNumber()
    return true
end

local function rappelJoueur(ply)
    local d = J[ply]
    if not d or d.retrait then return end
    if not enMain(ply) or not ply:Alive() or ply:InVehicle() then retirerRappelJoueur(ply) return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    local mdl = ply:GetModel()
    if d.modele ~= mdl then
        d.modele, d.spine = mdl, nil
        local sq = squelette(mdl, "reference")
        d.plan = sq and planBras(sq, ply) or false
    end
    if not d.plan then return end
    if FrameNumber() - (d.cbImage or 0) < ATTENTE then return end

    if not d.ecrire then return end
    repereMonde(d, ply)
    local po = RG.monde.pole
    for c, cote in ipairs(d.plan.cotes) do
        local s = c == 1 and 1 or -1
        mul(cote.mMain, d.mTab, prisesM[c])
        local mh = ply:GetBoneMatrix(cote.haut)
        if not mh or not ply:GetBoneMatrix(cote.main) then return end
        local _, _, _, sx, _, _, _, sy, _, _, _, sz = mh:Unpack()

        local px, py = d.fx * po.x + d.fy * po.y * s, d.fy * po.x - d.fx * po.y * s
        bras(cote.mHaut, cote.mAvant, sx, sy, sz, cote.mMain[4], cote.mMain[8], cote.mMain[12], px, py, po.z, cote.l1, cote.l2)
        poserCote(ply, cote, c, true, nil, plisM)
    end
end

local mMonde = Matrix()

local optsMonde = { ecran = "verrou", plancher = 0.1, reflet = 0.14, satin = 0.26 }
local oeilMonde, oeilImage = Vector(), -1
local function oeil()
    local f = FrameNumber()
    if f ~= oeilImage then oeilImage = f oeilMonde:Set(EyePos()) end
    return oeilMonde
end
function TB.DessinerMonde(w)
    local md = MD()
    if not md or not md.Dessiner then return end
    local ply = w:GetOwner()
    if not IsValid(ply) or not ply:IsPlayer() then

        mMonde:SetTranslation(w:GetPos() + w:GetUp() * (md.E / 2))
        mMonde:SetAngles(w:GetAngles())
        optsMonde.cle, optsMonde.pos, optsMonde.oeil = w, nil, oeil()
        md.Dessiner(mMonde, optsMonde)
        return
    end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    if not ply:Alive() or ply:InVehicle() then return end
    local d = J[ply]
    if not d or d.retrait then
        d = { mTab = nouvelle(), cbImage = FrameNumber() }
        J[ply] = d
        d.cb = ply:AddCallback("BuildBonePositions", rappelJoueur)
        surveillerDessins()
    end
    if d.frame ~= FrameNumber() then repereMonde(d, ply) end
    vers(mMonde, d.mTab)
    optsMonde.cle, optsMonde.pos, optsMonde.oeil = ply, nil, oeil()
    md.Dessiner(mMonde, optsMonde)
end










TB.PAGE_L, TB.PAGE_H = 1920, 1080
TB.ECRAN = { x = 300, y = 100, l = 1320, h = 880 }
function TB.Page1080()
    local W, Hh = ScrW(), ScrH()
    if O.pW ~= W or O.pH ~= Hh then
        local z = min(W / TB.PAGE_L, Hh / TB.PAGE_H)
        O.pW, O.pH, O.pz = W, Hh, z
        O.px, O.py = floor((W - TB.PAGE_L * z) / 2 + 0.5), floor((Hh - TB.PAGE_H * z) / 2 + 0.5)
    end
    return O.px, O.py, O.pz
end

function TB.Rect()
    local W, Hh = ScrW(), ScrH()
    if O.rW ~= W or O.rH ~= Hh then
        local px, py, z = TB.Page1080()
        local e = TB.ECRAN
        O.rW, O.rH = W, Hh
        O.rx, O.ry = px + floor(e.x * z + 0.5), py + floor(e.y * z + 0.5)
        O.rw, O.rh = floor(e.l * z + 0.5), floor(e.h * z + 0.5)
        O.pxU = nil
    end
    return O.rx, O.ry, O.rw, O.rh
end


function TB.RayonCoins()
    local _, _, w = TB.Rect()
    local c = cotes()
    return floor(c.AR * w / c.AL + 0.5)
end

function TB.Ouverte() return O.etat == "ouvert" end
function TB.Etat() return O.etat end
function TB.Progression() return O.t or 0 end

local function flou(w, h, t)
    if not O.matFlou then O.matFlou = Material("pp/blurscreen") end
    surface.SetMaterial(O.matFlou)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 3 do
        O.matFlou:SetFloat("$blur", t * 4.5 * i / 3)
        O.matFlou:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, w, h)
    end
    surface.SetDrawColor(4, 4, 6, 176 * t)
    surface.DrawRect(0, 0, w, h)
end
local function estOuverte() return O.etat == "ouvert" end


local cOmbre = Color(0, 0, 0, 0)
local function ombre(x, y, w, h, r, force)
    for i = 1, 7 do
        local e = i * i * 0.9
        cOmbre.a = force * (26 - i * 3)
        draw.RoundedBox(r + e, x - e, y - e + i * 2.2, w + e * 2, h + e * 2, cOmbre)
    end
end


local cCorps, cVitre, cImage = Color(40, 41, 44), Color(4, 5, 6), Color(1, 1, 2)
local function corps2D(rx, ry, rw, rh, a)
    local c = cotes()
    local k = rw / c.AL
    local b = c.BORD * k
    local r = c.RC * k
    cCorps.a, cVitre.a, cImage.a = 255 * a, 255 * a, 255 * a
    draw.RoundedBox(r, rx - b - 2, ry - b - 2, rw + b * 2 + 4, rh + b * 2 + 4, cCorps)
    draw.RoundedBox(r - 2, rx - b, ry - b, rw + b * 2, rh + b * 2, cVitre)
    surface.SetDrawColor(cImage)
    surface.DrawRect(rx, ry, rw, rh)
end

local FOV_ESSAI = 70
local optsO = { ecran = "verrou", cle = "ouverte", lumiere = 0.96, reflet = 0, oeil = Vector(), pos = Vector(), plat = true }
local mVueO, mTabO = Matrix(), Matrix()
local W12, T12 = nouvelle(), nouvelle()
local en3D = false



local function mesurer(oeilP, ang, fov, W, Hh)
    local av, dr = ang:Forward(), ang:Right()
    cam.Start3D(oeilP, ang, fov, 0, 0, W, Hh, 0.6, 400)
    local c = (oeilP + av * 100):ToScreen()
    local d = (oeilP + av * 100 + dr * 10):ToScreen()
    cam.End3D()
    local px = abs(d.x - c.x) * 10
    if px ~= px or px < 40 or px > 40000 then
        return (W / 2) / math.tan(rad(fov / 2)), W / 2, Hh / 2
    end
    return px, c.x, c.y
end

local function calibrer(oeilP, ang, W, Hh)


    local pxEssai = mesurer(oeilP, ang, FOV_ESSAI, W, Hh)
    local pxVM
    if P.ecranU and P.ecranAv and P.ecranU > 4 and P.ecranAv > 2 then pxVM = P.ecranU * P.ecranAv end
    local attendu = (Hh / 2) / (0.75 * math.tan(rad(RG.fov / 2)))
    if not pxVM or pxVM < attendu * 0.5 or pxVM > attendu * 2 then pxVM = attendu end
    local fov = math.deg(2 * math.atan(math.tan(rad(FOV_ESSAI / 2)) * pxEssai / pxVM))
    fov = Clamp(fov, 30, 110)
    O.fov = fov
    O.pxU, O.cx, O.cy = mesurer(oeilP, ang, fov, W, Hh)
    O.pxVM = pxVM
end

local function reparer()
    if en3D then cam.End3D() en3D = false end
    if P.lumiereCoupee then render.SuppressEngineLighting(false) P.lumiereCoupee = false end
    P.ecrire = false
end

local function passe3D(rx, ry, rw, rh, t, hote)
    local W, Hh = ScrW(), ScrH()
    local ply = LocalPlayer()
    local oeilP, ang = ply:EyePos(), ply:EyeAngles()
    local d = O.depart
    if not O.pxU then
        calibrer(oeilP, ang, W, Hh)

        if not d.ramene then
            d.ramene = true
            d.oz = d.oz * O.pxU / O.pxVM
            if P.ecranImage and FrameNumber() - P.ecranImage <= 3 and P.ecranU and P.ecranU > 4 then



                local gx = (P.ecranX - O.cx) / P.ecranU - (P.ecranOx or d.ox)
                local gy = -(P.ecranY - O.cy) / P.ecranU - (P.ecranOy or d.oy)
                if abs(gx) < 3 and abs(gy) < 3 then d.ox, d.oy = d.ox + gx, d.oy + gy end
            end
        end
    end
    local md = MD()



    if O.etat == "referme" and d.ramene then
        local ox, oy, oz, ap, ay, ar
        if P.frame == FrameNumber() and P.ox then
            ox, oy, oz, ap, ay, ar = P.ox, P.oy, P.oz, P.ap, P.ay, P.ar
        else
            ox, oy, oz, ap, ay, ar = poseEnMain()
        end
        d.ox, d.oy, d.oz, d.ap, d.ay, d.ar = ox, oy, oz * O.pxU / O.pxVM, ap, ay, ar
    end


    local dO = O.pxU * md.AL / rw + md.E / 2 + 0.002
    local kO = rw / md.AL
    local oxO = ((rx + rw / 2) - O.cx) / kO
    local oyO = -((ry + rh / 2) - O.cy) / kO
    if abs(oxO) > 6 or abs(oyO) > 6 then oxO, oyO = 0, 0 end

    local e = Clamp(O.e or t, 0, 1)
    local ox = d.ox + (oxO - d.ox) * e
    local oy = d.oy + (oyO - d.oy) * e
    local oz = d.oz + (dO - d.oz) * e
    local ap, ay, ar = d.ap * (1 - e), d.ay * (1 - e), d.ar * (1 - e)

    vueDepuisAxes(mVueO, oeilP, ang)
    poseLocale(ox, oy, oz, ap, ay, ar)
    mTabO:Set(mVueO)
    mTabO:Mul(mTabLocal)
    mTab:Set(mTabO)

    render.ClearDepth()
    cam.Start3D(oeilP, ang, O.fov, 0, 0, W, Hh, 0.6, 400)
    en3D = true


    optsO.ecran = "verrou"
    optsO.ecranForce = 1
    optsO.texte = hote and (1 - Clamp(e * 1.9, 0, 1)) or 1

    optsO.reflet = 0.10 * (1 - e)
    optsO.lumiere = O.nl or 0.96
    optsO.oeil:Set(oeilP)
    optsO.pos:Set(oeilP)
    md.Dessiner(mTabO, optsO)

    local vm = ply:GetViewModel()
    if TB.MainsOuverte ~= false and IsValid(vm) and vm:GetModel() == VM_MODELE and P.cb and P.plan then
        depuis(W12, mVueO)
        depuis(T12, mTabLocal)
        local sW, sT, sF = P.vmW, P.tabLoc, P.frame
        P.vmW, P.tabLoc, P.frame = W12, T12, FrameNumber()
        poserEtDessinerMains(vm, true)
        P.vmW, P.tabLoc, P.frame = sW, sT, sF
    end
    cam.End3D()
    en3D = false
end


local function coins(rx, ry, rw, rh)
    local md = MD()
    local m = md and md.Materiel and md.Materiel("coin")
    if not m then return end
    local r = TB.RayonCoins()
    surface.SetMaterial(m)
    surface.SetDrawColor(255, 255, 255, 255)


    local a, b = 0.5 / 128, 1 - 0.5 / 128
    surface.DrawTexturedRectUV(rx, ry, r, r, a, a, b, b)
    surface.DrawTexturedRectUV(rx + rw - r, ry, r, r, b, a, a, b)
    surface.DrawTexturedRectUV(rx, ry + rh - r, r, r, a, b, b, a)
    surface.DrawTexturedRectUV(rx + rw - r, ry + rh - r, r, r, b, b, a, a)
end




local function avancer()
    local rt = RealTime()
    if O.etat == "ouvre" then
        local p = Clamp((rt - O.debut) / DUREE_OUVRIR, 0, 1)
        O.t, O.e = p, bezier(BEZ_OUVRIR, p)
        if p >= 1 then O.etat, O.e = "ouvert", 1 end
    elseif O.etat == "referme" then
        local p = Clamp((rt - O.debut) / DUREE_FERMER, 0, 1)
        O.t, O.e = 1 - p, 1 - bezier(BEZ_FERMER, p)
        if p >= 1 then O.t, O.e = 0, 0 return true end
    elseif O.etat == "ouvert" then
        O.t, O.e = 1, 1
    end
    return false
end

local function dessiner(hote)
    if O.etat == "ferme" or not O.depart then return end
    local fini = avancer()
    local w, h = ScrW(), ScrH()
    local rx, ry, rw, rh = TB.Rect()
    local t = O.t



    local e = Clamp(O.e or t, 0, 1)

    local KM = KAVEN and KAVEN.Menus
    if KM and KM.Fond then
        KM.Fond(w, h, e, flou, estOuverte)
    elseif e > 0 then
        flou(w, h, e)
    end
    local c = cotes()
    local k = rw / c.AL
    local b = c.BORD * k


    local fo = lisse(Clamp((e - 0.90) / 0.10, 0, 1))
    if fo > 0 then ombre(rx - b, ry - b, rw + b * 2, rh + b * 2, c.RC * k, fo) end
    local md = MD()
    if md and md.Dessiner and not O.sans3D then
        local ok, err = pcall(passe3D, rx, ry, rw, rh, t, hote)
        if not ok then
            reparer()
            O.erreurs = (O.erreurs or 0) + 1
            if O.erreurs == 1 then ErrorNoHalt("[Kaven Tueur] tablette ouverte : " .. tostring(err) .. "\n") end
            if O.erreurs >= 3 then O.sans3D = true end
            corps2D(rx, ry, rw, rh, e)
        end
    else
        corps2D(rx, ry, rw, rh, e)
    end
    if fini then TB.FinFermeture() end
end


function TB.DessinerOuverte()
    O.hoteImage = FrameNumber()
    dessiner(true)
end



local function panneau()
    if IsValid(O.panneau) then return end
    local p = vgui.Create("Panel")
    p:SetPos(0, 0)
    p:SetSize(ScrW(), ScrH())
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    p:SetDrawOnTop(true)
    p.Paint = function()
        if O.etat == "ferme" then return end
        if O.hoteImage ~= FrameNumber() then dessiner(false) end
        if O.etat == "ferme" then return end
        if O.t >= 1 then coins(TB.Rect()) end
    end
    O.panneau = p
end

local function crochetsOuverte(poser)
    if not poser then
        hook.Remove("OnPauseMenuShow", "KvnTueurTab")
        hook.Remove("Think", "KvnTueurTab_Ouverte")
        hook.Remove("player_hurt", "KvnTueurTab")
        return
    end




    hook.Add("OnPauseMenuShow", "KvnTueurTab", function()
        if O.etat == "ferme" then return end
        local page = TB.Page
        if page and isfunction(page.Ouverte) and page.Ouverte() == true then return end
        if O.etat ~= "referme" and hook.Run("KvnTueurTab_Echap") ~= true then TB.Fermer() end
        return false
    end)

    hook.Add("Think", "KvnTueurTab_Ouverte", function()
        if O.etat == "ferme" then return end
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() or not enMain(ply) then TB.Fermer(true) end
    end)

    gameevent.Listen("player_hurt")
    hook.Add("player_hurt", "KvnTueurTab", function(d)
        local ply = LocalPlayer()
        if O.etat ~= "ferme" and O.etat ~= "referme" and IsValid(ply) and d.userid == ply:UserID() then
            TB.Fermer()
            notification.AddLegacy("Tu te fais attaquer : la tablette est rangée.", NOTIFY_ERROR, 4)
        end
    end)
end

function TB.Ouvrir()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not enMain(ply) then return false end
    if O.etat == "ouvert" or O.etat == "ouvre" then return true end
    local KM = KAVEN and KAVEN.Menus
    if KM and KM.FermerAutres then KM.FermerAutres("tablette_tueur") end
    TB.Rect()

    local ox, oy, oz, ap, ay, ar = P.ox, P.oy, P.oz, P.ap, P.ay, P.ar
    if not ox or FrameNumber() - (P.frame or -100) > 3 then ox, oy, oz, ap, ay, ar = poseEnMain() end
    if O.etat == "referme" and O.depart then

        O.debut = RealTime() - bezierInverse(BEZ_OUVRIR, O.e or 0) * DUREE_OUVRIR
    else
        O.depart = { ox = ox, oy = oy, oz = oz, ap = ap, ay = ay, ar = ar }
        O.debut = RealTime()
        O.t, O.e = 0, 0
        O.pxU = nil
    end
    O.etat = "ouvre"
    O.erreurs = 0
    O.nl = P.nlVue
    lumOuverte.pret = false
    panneau()
    crochetsOuverte(true)
    surface.PlaySound("garrysmod/ui_return.wav")
    hook.Run("KvnTueurTab_Ouverture")
    return true
end

function TB.FinFermeture()
    O.etat, O.t, O.e = "ferme", 0, 0
    if IsValid(O.panneau) then O.panneau:Remove() end
    O.panneau = nil
    crochetsOuverte(false)

    P.sortieA = 0
    P.frame = FrameNumber()
end


function TB.Fermer(toutDeSuite)
    if O.etat == "ferme" then return end
    local deja = O.etat == "referme"
    if toutDeSuite then
        TB.FinFermeture()
    elseif not deja then
        local depuisOuverte = O.etat == "ouvert"
        O.etat = "referme"
        if depuisOuverte then

            local page = TB.Page
            local avecPage = page and isfunction(page.Ouverte) and page.Ouverte() == true
            O.debut = RealTime() + (avecPage and TB.PAUSE_FERMER or 0)
        else

            O.debut = RealTime() - bezierInverse(BEZ_FERMER, 1 - (O.e or 1)) * DUREE_FERMER
        end
        surface.PlaySound("garrysmod/ui_hover.wav")
    end
    if not deja then hook.Run("KvnTueurTab_Fermeture") end
end

function TB.Basculer()
    if O.etat == "ferme" or O.etat == "referme" then return TB.Ouvrir() end
    TB.Fermer()
    return false
end


local function inscrireMenu()
    local KM = KAVEN and KAVEN.Menus
    if KM and KM.Enregistrer then
        KM.Enregistrer("tablette_tueur", function() return O.etat == "ouvert" or O.etat == "ouvre" end, function() TB.Fermer() end)
    end
end
inscrireMenu()
hook.Add("InitPostEntity", "KvnTueurTab_Menu", function() inscrireMenu() end)

hook.Add("OnScreenSizeChanged", "KvnTueurTab", function()
    O.rW, O.pW, O.pxU = nil, nil, nil
    P.ecranImage = nil
    if IsValid(O.panneau) then O.panneau:SetSize(ScrW(), ScrH()) end
end)




local prepSq = 0
function TB.Preparation()
    if TB.prete or timer.Exists("KvnTueurTab_Preparer") then return end
    timer.Create("KvnTueurTab_Preparer", 0.3, 0, function()
        local md = MD()
        if not md or not md.Preparer then return end
        if not md.Preparer() then return end
        prepSq = prepSq + 1
        if prepSq == 1 then
            pcall(squelette, VM_MODELE, "reference")
        elseif prepSq == 2 then
            pcall(squelette, VM_MODELE, "fists_idle_01")
        else
            TB.prete = true
            timer.Remove("KvnTueurTab_Preparer")
        end
    end)
end


if TB.Nettoyer then TB.Nettoyer() end
function TB.Nettoyer()
    if IsValid(P.vm) and P.cb then P.vm:RemoveCallback("BuildBonePositions", P.cb) end
    P.cb, P.vm, P.plan = nil, nil, nil
    for ply, d in pairs(J) do
        if IsValid(ply) and d.cb then ply:RemoveCallback("BuildBonePositions", d.cb) end
        J[ply] = nil
    end
    hook.Remove("PrePlayerDraw", "KvnTueurTab_Pose")
    if IsValid(O.panneau) then O.panneau:Remove() end
    O.panneau = nil
    O.etat, O.t = "ferme", 0
    crochetsOuverte(false)
    timer.Remove("KvnTueurTab_Preparer")
    timer.Remove("KvnTueurTab_Vue")
end

