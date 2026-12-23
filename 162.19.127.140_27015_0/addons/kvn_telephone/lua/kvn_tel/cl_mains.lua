-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_mains.lua


























KvnTel = KvnTel or {}
KvnTel.Mains = KvnTel.Mains or {}
local MN = KvnTel.Mains
local ARME = "kvn_telephone"

local sqrt, abs, max, min, cos, sin, rad = math.sqrt, math.abs, math.max, math.min, math.cos, math.sin, math.rad
local Clamp = math.Clamp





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




local MD = KvnTel.Modele
local TL, TH, TE = MD and MD.L or 3.07, MD and MD.H or 6.43, MD and MD.E or 0.34





MN.Reglages = MN.Reglages or {

    prise = { pos = Vector(TL / 2 + 2.09, -TH / 2 + 0.92, -0.55), doigts = Vector(-0.94, 0.34, 0), dos = Vector(0, 0, -1) },


    doigts = { { 0, -45, -55 }, { 0, -65, -45 }, { 0, -75, -40 }, { 0, -70, -40 } },
    pouce = { Angle(28, -18, 0), Angle(0, 8, 0), Angle(0, 6, 0) },

    doigtsMonde = nil, pouceMonde = nil,

    doigtsGauche = { { -10, -20, -10 }, { -12, -22, -10 }, { -14, -24, -10 }, { -16, -24, -10 } },

    epaule = Vector(2.2, -7.2, -10.6), pole = Vector(-0.2, -0.75, -1), gauche = Vector(-1, 9.5, -33),


    bas = { avant = 12, droite = 2.5, haut = -7.5, inclinaison = 53 },
    haut = { avant = 15.5, droite = 1.2, haut = -1.5, inclinaison = 76 },
    poleMonde = Vector(-0.3, 0.7, -1),
    distance = 800,
}
local RG = MN.Reglages

local prise, plis, plisMonde = nouvelle(), {}, {}
local function jeuDePlis(doigts, pouce)
    local t = {}
    for d = 1, 4 do
        for j = 1, 3 do
            t["Finger" .. d .. (j == 1 and "" or tostring(j - 1))] = rotation(Angle(0, doigts[d][j], 0))
        end
    end
    if pouce then
        for j, suffixe in ipairs({ "0", "01", "02" }) do
            t["Finger" .. suffixe] = rotation(pouce[j])
        end
    end
    return t
end
local function calculerPrise()
    local p, x, y = RG.prise.pos, RG.prise.doigts, RG.prise.dos
    repere(prise, x.x, x.y, x.z, y.x, y.y, y.z, p.x, p.y, p.z)
    plis[1] = jeuDePlis(RG.doigts, RG.pouce)
    plis[2] = jeuDePlis(RG.doigtsGauche, nil)
    plisMonde[1] = jeuDePlis(RG.doigtsMonde or RG.doigts, RG.pouceMonde or RG.pouce)
end
calculerPrise()

function MN.Regler(r)
    for k, v in pairs(r or {}) do
        if istable(v) and istable(RG[k]) and not isvector(v) and #v == 0 then
            for k2, v2 in pairs(v) do RG[k][k2] = v2 end
        else
            RG[k] = v
        end
    end
    calculerPrise()
end
function MN.Lire() return RG end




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









local function torsion(a, h)
    local xx = a[1] * h[1] + a[5] * h[5] + a[9] * h[9]
    local yy = a[2] * h[2] + a[6] * h[6] + a[10] * h[10]
    local zz = a[3] * h[3] + a[7] * h[7] + a[11] * h[11]
    local zy = a[3] * h[2] + a[7] * h[6] + a[11] * h[10]
    local yz = a[2] * h[3] + a[6] * h[7] + a[10] * h[11]
    return 2 * math.atan2(zy - yz, max(1 + xx + yy + zz, 0))
end


local function rouler(m, t)
    local c, s = cos(t), sin(t)
    for i = 0, 8, 4 do
        local y, z = m[i + 2], m[i + 3]
        m[i + 2], m[i + 3] = c * y + s * z, c * z - s * y
    end
end

local TOUR = 2 * math.pi
local function partager(haut, avant, main, repos)
    local d = torsion(avant, main) - repos
    d = d - TOUR * math.floor(d / TOUR + 0.5)
    rouler(avant, d * 2 / 3)
    rouler(haut, d / 3)
end
MN.Torsion, MN.Partager = torsion, partager

local COTES = { "R", "L" }
local function planBras(sq, cible, nCotes)
    local plan = { cotes = {} }
    for c = 1, nCotes do
        local p = "ValveBiped.Bip01_" .. COTES[c] .. "_"
        local haut, avant, main = cible:LookupBone(p .. "UpperArm"), cible:LookupBone(p .. "Forearm"), cible:LookupBone(p .. "Hand")
        local rh, ra, rm = sq.idx[p .. "UpperArm"], sq.idx[p .. "Forearm"], sq.idx[p .. "Hand"]
        if not (haut and avant and main and rh and ra and rm and sq.abs[rh] and sq.abs[ra] and sq.abs[rm]) then return nil end
        local function dist(i, j) local a, b = sq.abs[i], sq.abs[j] return sqrt((a[4] - b[4]) ^ 2 + (a[8] - b[8]) ^ 2 + (a[12] - b[12]) ^ 2) end
        local cote = { haut = haut, avant = avant, main = main, l1 = dist(rh, ra), l2 = dist(ra, rm),
            mHaut = nouvelle(), mAvant = nouvelle(), mMain = nouvelle(), enfants = {},
            repos = torsion(sq.abs[ra], sq.abs[rm]) }
        local matrice = { [rh] = cote.mHaut, [ra] = cote.mAvant, [rm] = cote.mMain }
        for i = 0, sq.n - 1 do
            local pr = sq.parent[i]
            if not matrice[i] and pr >= 0 and matrice[pr] and sq.loc[i] then
                local ci = cible:LookupBone(sq.nom[i])
                local suffixe = string.match(sq.nom[i], "_(Finger%d+)$")


                local absolu = suffixe ~= nil and string.match(suffixe, "^Finger[1-4]") ~= nil
                local e = { os = ci, pm = matrice[pr], loc = sq.loc[i], m = nouvelle(), doigt = suffixe, absolu = absolu, tmp = suffixe and nouvelle() or nil }
                matrice[i] = e.m
                cote.enfants[#cote.enfants + 1] = e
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

local function ecrire(ent, os, m)
    if not ent:BoneHasFlag(os, UTILISE) then return false end
    vers(scratch, m)
    ent:SetBoneMatrix(os, scratch)
    return true
end


local function poserCote(ent, cote, c, jeu)
    if not ecrire(ent, cote.haut, cote.mHaut) then return end
    ecrire(ent, cote.avant, cote.mAvant)
    ecrire(ent, cote.main, cote.mMain)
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
        if e.os then ecrire(ent, e.os, e.m) end
    end
end

local function enMain(ply)
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == ARME
end



local VM_MODELE = "models/weapons/c_arms.mdl"
MN.VM_MODELE = VM_MODELE
local P = MN.P or {}
MN.P = P
P.telLoc, P.vmW = P.telLoc or nouvelle(), P.vmW or nouvelle()
local tmpT, tmpA, tmpH, tmpF, tmpC = nouvelle(), nouvelle(), nouvelle(), nouvelle(), nouvelle()

local function preparerVue(vm)
    local ref = squelette(VM_MODELE, "reference")
    local idle = squelette(VM_MODELE, "fists_idle_01")
    if not ref or not idle then return end
    P.plan = planBras(ref, vm, 2)
    P.tronc = {}
    local i, o = idle.idx["ValveBiped.Bip01_Spine4"], vm:LookupBone("ValveBiped.Bip01_Spine4")
    if i and o and idle.abs[i] then P.tronc[1] = { os = o, abs = idle.abs[i], m = nouvelle() } end
    P.clav = {}
    for c, lettre in ipairs(COTES) do
        local nom = "ValveBiped.Bip01_" .. lettre .. "_Clavicle"
        local ii, oo = idle.idx[nom], vm:LookupBone(nom)
        if ii and oo and idle.abs[ii] then P.clav[c] = { os = oo, abs = idle.abs[ii], m = nouvelle() } end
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


local function poserVue(ent, W, telLoc)
    if not P.plan or not P.tronc or not P.clav then return end
    for _, o in ipairs(P.tronc) do
        mul(o.m, W, o.abs)
        ecrire(ent, o.os, o.m)
    end
    local ep, po, g = RG.epaule, RG.pole, RG.gauche
    for c, cote in ipairs(P.plan.cotes) do
        local s = c == 1 and 1 or -1
        local sx, sy, sz = ep.x, ep.y * s, ep.z
        local cl = P.clav[c]
        if cl then
            local a = cl.abs
            repere(tmpC, sx - a[4], sy - a[8], sz - a[12], a[2], a[6], a[10], a[4], a[8], a[12])
            mul(cl.m, W, tmpC)
            ecrire(ent, cl.os, cl.m)
        end
        if c == 1 then

            mul(tmpA, telLoc, prise)
        else

            repere(tmpA, 0.05, 0.05, -1, 0, -1, 0, g.x, g.y, g.z)
        end
        bras(tmpH, tmpF, sx, sy, sz, tmpA[4], tmpA[8], tmpA[12], po.x, po.y * s, po.z, cote.l1, cote.l2)
        partager(tmpH, tmpF, tmpA, cote.repos)
        mul(cote.mHaut, W, tmpH)
        mul(cote.mAvant, W, tmpF)
        mul(cote.mMain, W, tmpA)
        poserCote(ent, cote, c)
    end
end

local function rappelVue(ent)
    if not enMain(LocalPlayer()) or ent:GetModel() ~= VM_MODELE then retirerRappelVue() return end
    if not P.ecrire or P.frame ~= FrameNumber() or not P.plan then return end
    poserVue(ent, P.vmW, P.telLoc)
end
MN.RappelVue = rappelVue

function MN.PositionVue(w, pos, ang, mTel)


    local F, R, U = ang:Forward(), ang:Right(), ang:Up()
    local v = P.vmW
    v[1], v[2], v[3], v[4] = F.x, -R.x, U.x, pos.x
    v[5], v[6], v[7], v[8] = F.y, -R.y, U.y, pos.y
    v[9], v[10], v[11], v[12] = F.z, -R.z, U.z, pos.z
    mulInv(P.telLoc, P.vmW, depuis(tmpT, mTel))
    P.frame = FrameNumber()
end

local ANGLE_NUL, ECHELLE_UNE, DECALAGE_NUL = Angle(0, 0, 0), Vector(1, 1, 1), Vector(0, 0, 0)
function MN.PreVue(w, vm)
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
        P.cb = vm:AddCallback("BuildBonePositions", function(e) MN.RappelVue(e) end)
        P.cbImage = FrameNumber()
        P.retrait = false
    end
    if not P.plan then preparerVue(vm) end
end

function MN.Rangement()
    retirerRappelVue()
end




local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local lum = { t = -1, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 } }
local LUEUR = { 0.03, 0.06, 0.08 }
local function dessinerMains(ply, mTel)
    local h = ply:GetHands()
    if not IsValid(h) or not IsValid(h:GetParent()) then return end
    local rt = RealTime()
    if rt - lum.t > 0.1 then
        lum.t = rt
        local _, _, nx, _, _, _, ny, _, _, _, nz = mTel:Unpack()
        local o = EyePos()
        for i = 1, 6 do
            local l = render.ComputeLighting(o, DIRS[i])
            local d = DIRS[i]
            local k = max(0, -(d.x * nx + d.y * ny + d.z * nz))
            local c = lum[i]
            c[1], c[2], c[3] = max(l.x, 0.05) + LUEUR[1] * k, max(l.y, 0.05) + LUEUR[2] * k, max(l.z, 0.05) + LUEUR[3] * k
        end
    end
    render.SuppressEngineLighting(true)
    for i = 1, 6 do
        local c = lum[i]
        render.SetModelLighting(i - 1, c[1], c[2], c[3])
    end
    h:DrawModel()
    render.SuppressEngineLighting(false)
end




function MN.PostVue(w, vm, mTel)
    if P.frame ~= FrameNumber() or vm:GetModel() ~= VM_MODELE then return end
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
        dessinerMains(ply, mTel)
    end
end





local J = MN.J or setmetatable({}, { __mode = "k" })
MN.J = J
local DUREE_LEVER = 0.3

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
        hook.Add("PrePlayerDraw", "KvnTel_Mains_Pose", function(ply) passeJoueur(ply) end)
    else
        hook.Remove("PrePlayerDraw", "KvnTel_Mains_Pose")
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
    local t = d.t or 0
    local b, h = RG.bas, RG.haut
    local avant, droite, haut = Lerp(t, b.avant, h.avant), Lerp(t, b.droite, h.droite), Lerp(t, b.haut, h.haut)
    local phi = rad(Lerp(t, b.inclinaison, h.inclinaison))
    local cp, sp = cos(phi), sin(phi)

    local cx, cy, cz = px + fx * avant + fy * droite, py + fy * avant - fx * droite, pz + haut
    local m = d.mTel

    m[1], m[2], m[3], m[4] = fy, fx * cp, -fx * sp, cx
    m[5], m[6], m[7], m[8] = -fx, fy * cp, -fy * sp, cy
    m[9], m[10], m[11], m[12] = 0, sp, cp, cz
    d.fx, d.fy = fx, fy
    d.frame = FrameNumber()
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
        d.plan = sq and planBras(sq, ply, 1) or false
    end
    if not d.plan then return end
    if FrameNumber() - (d.cbImage or 0) < ATTENTE then return end
    if not d.ecrire then return end
    repereMonde(d, ply)
    local cote = d.plan.cotes[1]
    mul(cote.mMain, d.mTel, prise)
    local mh = ply:GetBoneMatrix(cote.haut)
    if not mh or not ply:GetBoneMatrix(cote.main) then return end
    local _, _, _, sx, _, _, _, sy, _, _, _, sz = mh:Unpack()
    local po = RG.poleMonde

    local qx, qy = d.fx * po.x + d.fy * po.y, d.fy * po.x - d.fx * po.y
    bras(cote.mHaut, cote.mAvant, sx, sy, sz, cote.mMain[4], cote.mMain[8], cote.mMain[12], qx, qy, po.z, cote.l1, cote.l2)
    partager(cote.mHaut, cote.mAvant, cote.mMain, cote.repos)
    poserCote(ply, cote, 1, plisMonde)
end

local mMonde = Matrix()

function MN.MatriceMonde(ply, leve)
    if not ply:Alive() or ply:InVehicle() then return nil end
    local d = J[ply]
    if EyePos():DistToSqr(ply:GetPos()) > RG.distance * RG.distance then
        if d then retirerRappelJoueur(ply) end
        return nil
    end
    if not d or d.retrait then
        d = { mTel = nouvelle(), cbImage = FrameNumber(), t = leve and 1 or 0 }
        J[ply] = d
        d.cb = ply:AddCallback("BuildBonePositions", rappelJoueur)
        surveillerDessins()
    end

    local cible = leve and 1 or 0
    if d.t ~= cible then
        d.t = math.Approach(d.t, cible, FrameTime() / DUREE_LEVER)
    end
    if FrameNumber() - d.cbImage < ATTENTE then return nil end
    if d.frame ~= FrameNumber() then repereMonde(d, ply) end
    return vers(mMonde, d.mTel)
end

