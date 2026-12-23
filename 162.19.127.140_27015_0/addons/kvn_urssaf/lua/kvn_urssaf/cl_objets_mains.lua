-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_objets_mains.lua




















local O = KvnUrssaf.Objets
local Ma = KvnUrssaf.Mains or {}
KvnUrssaf.Mains = Ma




Ma.Reglages = Ma.Reglages or {
    torse = Vector(0, -12, 5),
    poleG = Vector(-0.35, -1, -0.1),
    poleD = Vector(0.35, -1, -0.1),
}



local NOMS = {
    racine = "ValveBiped.Bip01_Spine4",
    g = { clav = "ValveBiped.Bip01_L_Clavicle", bras = "ValveBiped.Bip01_L_UpperArm", avb = "ValveBiped.Bip01_L_Forearm",
        main = "ValveBiped.Bip01_L_Hand", cubitus = "ValveBiped.Bip01_L_Ulna", poignet = "ValveBiped.Bip01_L_Wrist", doigt = "ValveBiped.Bip01_L_Finger",
        coude = "ValveBiped.Bip01_L_Elbow" },
    d = { clav = "ValveBiped.Bip01_R_Clavicle", bras = "ValveBiped.Bip01_R_UpperArm", avb = "ValveBiped.Bip01_R_Forearm",
        main = "ValveBiped.Bip01_R_Hand", cubitus = "ValveBiped.Bip01_R_Ulna", poignet = "ValveBiped.Bip01_R_Wrist", doigt = "ValveBiped.Bip01_R_Finger",
        coude = "ValveBiped.Bip01_R_Elbow" },
}



local T45, T90 = 0.3826834, 0.7071068
local C45, C90 = 0.9238795, 0.7071068
local function declencheurs(sg, cubitus)
    local s, c = cubitus and T45 or T90, cubitus and C45 or C90
    local i = 0.63662

    return {
        { i, { T90 * sg, 0, 0, C90 }, { 0, 0, 0, 1 } },
        { i, { 0.5 * sg, -0.5 * sg, 0.5, 0.5 }, { 0, 0, 0, 1 } },
        { i, { 0.5 * sg, 0.5 * sg, -0.5, 0.5 }, { 0, 0, 0, 1 } },
        { i, { 0, 0, -T90, C90 }, { -s * sg, 0, 0, c } },
        { i, { 0, 0, T90, C90 }, { -s * sg, 0, 0, c } },
        { i, { 0, 0, 0, 1 }, { -s * sg, 0, 0, c } },
        { i, { 1, 0, 0, 0 }, { s * sg, 0, 0, c } },
    }
end
local DECL = {
    g = { cubitus = declencheurs(1, true), poignet = declencheurs(1, false) },
    d = { cubitus = declencheurs(-1, true), poignet = declencheurs(-1, false) },
}






local DECL_COUDE = {
    { 0.63662, { 0, 0, 0, 1 }, { 0, 0, 0, 1 } },
    { 0.63662, { 0, 0, -T90, C90 }, { 0, 0, -T45, C45 } },
}



local function quatDeMatrice(m)
    local t = m:ToTable()
    local m00, m01, m02 = t[1][1], t[1][2], t[1][3]
    local m10, m11, m12 = t[2][1], t[2][2], t[2][3]
    local m20, m21, m22 = t[3][1], t[3][2], t[3][3]
    local tr = m00 + m11 + m22
    local x, y, z, w
    if tr > 0 then
        local s = math.sqrt(tr + 1) * 2
        w = 0.25 * s x = (m21 - m12) / s y = (m02 - m20) / s z = (m10 - m01) / s
    elseif m00 > m11 and m00 > m22 then
        local s = math.sqrt(1 + m00 - m11 - m22) * 2
        w = (m21 - m12) / s x = 0.25 * s y = (m01 + m10) / s z = (m02 + m20) / s
    elseif m11 > m22 then
        local s = math.sqrt(1 + m11 - m00 - m22) * 2
        w = (m02 - m20) / s x = (m01 + m10) / s y = 0.25 * s z = (m12 + m21) / s
    else
        local s = math.sqrt(1 + m22 - m00 - m11) * 2
        w = (m10 - m01) / s x = (m02 + m20) / s y = (m12 + m21) / s z = 0.25 * s
    end
    return x, y, z, w
end

local function matriceDeQuat(x, y, z, w, p)
    local m = Matrix()
    m:SetUnpacked(
        1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), p.x,
        2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), p.y,
        2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y), p.z,
        0, 0, 0, 1)
    return m
end


local function interpQuat(decl, local_main, pos)
    local sx, sy, sz, sw = quatDeMatrice(local_main)
    local poids, total = {}, 0
    for i, d in ipairs(decl) do
        local q = d[2]
        local dot = math.abs(q[1] * sx + q[2] * sy + q[3] * sz + q[4] * sw)
        dot = math.Clamp(dot, -1, 1)
        local p = math.max(0, 1 - 2 * math.acos(dot) * d[1])
        poids[i] = p
        total = total + p
    end
    if total <= 0.001 then
        local q = decl[1][3]
        return matriceDeQuat(q[1], q[2], q[3], q[4], pos)
    end
    local qx, qy, qz, qw = 0, 0, 0, 0
    for i, d in ipairs(decl) do
        if poids[i] > 0 then
            local s = poids[i] / total
            local q = d[3]

            local a = (q[1] - qx) ^ 2 + (q[2] - qy) ^ 2 + (q[3] - qz) ^ 2 + (q[4] - qw) ^ 2
            local b = (q[1] + qx) ^ 2 + (q[2] + qy) ^ 2 + (q[3] + qz) ^ 2 + (q[4] + qw) ^ 2
            if a > b then qx, qy, qz, qw = -qx, -qy, -qz, -qw end
            qx, qy, qz, qw = qx + s * q[1], qy + s * q[2], qz + s * q[3], qw + s * q[4]
        end
    end
    local l = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)
    if l < 1e-9 then return matriceDeQuat(0, 0, 0, 1, pos) end
    return matriceDeQuat(qx / l, qy / l, qz / l, qw / l, pos)
end









Ma.Poses = Ma.Poses or {}
local P = Ma.Poses


P.planche = P.planche or {
    index = { 12, 14, 16 }, majeur = { 12, 14, 16 }, annulaire = { 12, 14, 18 }, auriculaire = { 14, 16, 18 },
    ecart = { -3, 0, 2, 5 },
    pouce = { Angle(0, 0, 0), Angle(0, 8, 0), Angle(0, 12, 0) },
}

P.stylo = P.stylo or {
    index = { -22, -38, -22 }, majeur = { -34, -52, -30 }, annulaire = { -62, -78, -48 }, auriculaire = { -70, -80, -50 },
    ecart = { -2, 0, 3, 6 },
    pouce = { Angle(0, 18, -28), Angle(0, -22, 0), Angle(0, -18, 0) },
}

P.poing = P.poing or {
    index = { -58, -78, -48 }, majeur = { -62, -82, -50 }, annulaire = { -66, -84, -52 }, auriculaire = { -68, -82, -50 },
    ecart = { 0, 0, 2, 4 },
    pouce = { Angle(0, 30, -24), Angle(0, 16, 0), Angle(0, 20, 0) },
}

P.repos = P.repos or {
    index = { -14, -22, -12 }, majeur = { -18, -28, -14 }, annulaire = { -22, -32, -16 }, auriculaire = { -26, -34, -18 },
    ecart = { -3, 0, 3, 6 },
    pouce = { Angle(0, 12, -8), Angle(0, -10, 0), Angle(0, -8, 0) },
}

local DOIGTS = { { "1", "index" }, { "2", "majeur" }, { "3", "annulaire" }, { "4", "auriculaire" } }



local cm
local ref
local pose = {}

local function modeleMains()
    local ply = LocalPlayer()
    local h = IsValid(ply) and ply.GetHands and ply:GetHands()
    if IsValid(h) and h:GetModel() and h:GetModel() ~= "" then return h:GetModel(), h:GetSkin(), h end
    local info = player_manager and player_manager.TranslatePlayerHands and player_manager.TranslatePlayerHands(player_manager.TranslateToPlayerModelName and player_manager.TranslateToPlayerModelName(ply:GetModel()) or "")
    if info and info.model then return info.model, info.skin or 0, nil end
    return "models/weapons/c_arms_citizen.mdl", 0, nil
end


local function lireReference()
    cm:SetPos(Vector(0, 0, 0))
    cm:SetAngles(Angle(0, 0, 0))
    cm.kvnLecture = true
    cm:InvalidateBoneCache()
    cm:SetupBones()
    cm.kvnLecture = nil
    local n = cm:GetBoneCount()
    local R = { locales = {}, parents = {}, idx = {}, n = n, ecrit = {} }
    local mondes = {}
    for i = 0, n - 1 do mondes[i] = cm:GetBoneMatrix(i) end



    local utilise = BONE_USED_BY_ANYTHING or 524032
    for i = 0, n - 1 do R.ecrit[i] = cm:BoneHasFlag(i, utilise) end
    for i = 0, n - 1 do
        local p = cm:GetBoneParent(i)
        R.parents[i] = p
        local w = mondes[i] or Matrix()
        if p and p >= 0 and mondes[p] then R.locales[i] = mondes[p]:GetInverseTR() * w else R.locales[i] = w end
    end
    local function trouver(nom) return cm:LookupBone(nom) end
    R.idx.racine = trouver(NOMS.racine)
    for _, cote in ipairs({ "g", "d" }) do
        local N = NOMS[cote]
        local t = { clav = trouver(N.clav), bras = trouver(N.bras), avb = trouver(N.avb), main = trouver(N.main),
            cubitus = trouver(N.cubitus), poignet = trouver(N.poignet), coude = trouver(N.coude), doigts = {} }

        if t.coude and cm:GetBoneParent(t.coude) ~= t.bras then t.coude = nil end
        for k, d in ipairs(DOIGTS) do
            t.doigts[k] = { trouver(N.doigt .. d[1]), trouver(N.doigt .. d[1] .. "1"), trouver(N.doigt .. d[1] .. "2") }
        end
        t.pouce = { trouver(N.doigt .. "0"), trouver(N.doigt .. "01"), trouver(N.doigt .. "02") }
        if t.bras and t.avb and t.main then
            t.a = R.locales[t.avb]:GetTranslation():Length()
            t.b = R.locales[t.main]:GetTranslation():Length()
        end
        R.idx[cote] = t
    end
    return R
end

function Ma.Preparer()
    local mdl, skin, h = modeleMains()
    if not IsValid(cm) then
        cm = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
        if not IsValid(cm) then return false end
        cm:SetNoDraw(true)

        cm:SetRenderBounds(Vector(-64, -64, -64), Vector(64, 64, 64))
        cm.GetPlayerColor = function()
            local p = LocalPlayer()
            return IsValid(p) and p:GetPlayerColor() or Vector(0.24, 0.34, 0.42)
        end
        cm:AddCallback("BuildBonePositions", function(ent, n)
            if ent.kvnLecture or not ent.kvnPose or not ref then return end
            local ecrit = ref.ecrit
            for i = 0, n - 1 do
                local m = ent.kvnPose[i]
                if m and ecrit[i] then ent:SetBoneMatrix(i, m) end
            end
        end)
        ref = nil
    end

    if cm:GetModel() ~= mdl then cm:SetModel(mdl) ref = nil cm.kvnPose = nil end
    if not ref then
        ref = lireReference()
        if not (ref.idx.racine and ref.idx.g.a and ref.idx.d.a) then ref = nil return false end
    end
    cm:SetSkin(skin or 0)
    if IsValid(h) then
        for i = 0, (h.GetNumBodyGroups and h:GetNumBodyGroups() or 1) - 1 do cm:SetBodygroup(i, h:GetBodygroup(i)) end
    end
    return true
end




local vue = { pos = Vector(), ang = Angle() }
function Ma.Vue(pos, ang) vue.pos, vue.ang = pos, ang end

local function versMonde(v)
    local a = vue.ang
    return vue.pos + a:Right() * v.x + a:Up() * v.y + a:Forward() * v.z
end
local function dirMonde(v)
    local a = vue.ang
    return (a:Right() * v.x + a:Up() * v.y + a:Forward() * v.z):GetNormalized()
end


local function racineMonde()
    local a = vue.ang
    local L, Bk, U = -a:Right(), -a:Forward(), a:Up()
    local ent = O.Repere(L, Bk, U, Vector(0, 0, 0))

    local ig, id = ref.idx.g.bras, ref.idx.d.bras
    local function fk(i)
        local chaine = {}
        local k = i
        while k and k >= 0 do table.insert(chaine, 1, k) k = ref.parents[k] end
        local m = Matrix()
        for _, j in ipairs(chaine) do m = m * ref.locales[j] end
        return m
    end
    local mil = (fk(ig):GetTranslation() + fk(id):GetTranslation()) / 2
    local cible = versMonde(Ma.Reglages.torse)
    ent:SetTranslation(cible - (ent * mil - ent:GetTranslation()))
    return ent
end

local function repere(X, Y, o)
    X = X:GetNormalized()
    Y = (Y - X * Y:Dot(X)):GetNormalized()
    return O.Repere(X, Y, X:Cross(Y), o)
end

local function poserBras(cote, cibleMain, doigts, pole, extra)
    local I = ref.idx[cote]
    local L = ref.locales

    local mClav = pose[I.clav]
    local S = (mClav * L[I.bras]):GetTranslation()
    local W = cibleMain:GetTranslation()
    local a, b = I.a, I.b
    local d = W - S
    local dist = d:Length()

    local maxi, mini = (a + b) * 0.985, math.abs(a - b) + 0.5
    if dist > maxi then S = S + d:GetNormalized() * (dist - maxi) d = W - S dist = maxi end
    if dist < mini then S = S - d:GetNormalized() * (mini - dist) d = W - S dist = mini end
    local dn = d / dist

    local cosA = math.Clamp((a * a + dist * dist - b * b) / (2 * a * dist), -1, 1)
    local sinA = math.sqrt(1 - cosA * cosA)
    local p = pole - dn * pole:Dot(dn)
    if p:LengthSqr() < 1e-8 then p = vue.ang:Up() * -1 - dn * (vue.ang:Up() * -1):Dot(dn) end
    p = p:GetNormalized()
    local E = S + dn * (cosA * a) + p * (sinA * a)
    local Xu = (E - S):GetNormalized()
    local Xf = (W - E):GetNormalized()
    local perp = Xf - Xu * Xf:Dot(Xu)
    local Yu
    if perp:LengthSqr() < 1e-8 then Yu = -p else Yu = -perp:GetNormalized() end
    local mBras = O.Repere(Xu, Yu, Xu:Cross(Yu), S)
    local Zu = Xu:Cross(Yu)
    local Yf = Zu:Cross(Xf)
    local mAvb = O.Repere(Xf, Yf, Zu, E)
    pose[I.bras] = mBras
    pose[I.avb] = mAvb
    pose[I.main] = cibleMain

    local localMain = mAvb:GetInverseTR() * cibleMain
    if I.cubitus then pose[I.cubitus] = mAvb * interpQuat(DECL[cote].cubitus, localMain, L[I.cubitus]:GetTranslation()) end
    if I.poignet then pose[I.poignet] = mAvb * interpQuat(DECL[cote].poignet, localMain, L[I.poignet]:GetTranslation()) end

    if I.coude then pose[I.coude] = mBras * interpQuat(DECL_COUDE, mBras:GetInverseTR() * mAvb, L[I.coude]:GetTranslation()) end

    doigts = doigts or P.repos
    local rloc = {}
    for k, dd in ipairs(DOIGTS) do
        local os3 = I.doigts[k]
        local plis = doigts[dd[2]] or { 0, 0, 0 }
        local parent = cibleMain
        for j = 1, 3 do
            local i = os3[j]
            if i then
                local r = Matrix()
                if j == 1 and doigts.ecart then r:Rotate(Angle(doigts.ecart[k] or 0, 0, 0)) end
                local rp = Matrix()
                rp:SetAngles(Angle(0, plis[j] or 0, 0))
                r = r * rp
                rloc[i] = r
                local m = parent * L[i] * r
                pose[i] = m
                parent = m
            end
        end
    end
    local parent = cibleMain
    for j = 1, 3 do
        local i = I.pouce[j]
        if i then
            local r = Matrix()
            r:SetAngles((doigts.pouce and doigts.pouce[j]) or Angle(0, 0, 0))
            rloc[i] = r
            local m = parent * L[i] * r
            pose[i] = m
            parent = m
        end
    end


    local function viser(os3, cible, roulis)
        local i0, i1, i2 = os3[1], os3[2], os3[3]
        if not (i0 and i1 and i2 and cible) then return end
        local base = pose[i0]:GetTranslation()
        local bout = pose[i2] * Vector(L[i2]:GetTranslation():Length() * 0.75, 0, 0)
        local va = (bout - base):GetNormalized()
        local vb = (cible - base):GetNormalized()
        local axe = va:Cross(vb)
        local sinA = axe:Length()
        local R = Matrix()
        if sinA > 1e-6 then R = O.RotationAxe(axe / sinA, math.deg(math.atan2(sinA, va:Dot(vb)))) end
        if roulis and roulis ~= 0 then R = O.RotationAxe(vb, roulis) * R end
        local T1, T2 = Matrix(), Matrix()
        T1:SetTranslation(base)
        T2:SetTranslation(-base)
        pose[i0] = T1 * R * T2 * pose[i0]
        pose[i1] = pose[i0] * L[i1] * rloc[i1]
        pose[i2] = pose[i1] * L[i2] * rloc[i2]
    end
    if extra then
        viser(I.pouce, extra.pouceVers, extra.pouceRoulis)
        if extra.indexVers then viser(I.doigts[1], extra.indexVers, extra.indexRoulis) end
        if extra.majeurVers then viser(I.doigts[2], extra.majeurVers, extra.majeurRoulis) end
    end
end


local function cibleRepos(cote)
    local s = cote == "g" and -1 or 1
    local o = versMonde(Vector(9 * s, -16, 6))
    local X = dirMonde(Vector(-0.2 * s, 0.6, 1))
    local Y = dirMonde(Vector(s * 0.8, 0.3, -0.2))
    return repere(X, Y, o)
end





function Ma.PoserTout(cG, dG, cD, dD, xG, xD)
    if not ref then return end
    local ent = racineMonde()

    for i = 0, ref.n - 1 do
        local p = ref.parents[i]
        if p and p >= 0 and pose[p] then pose[i] = pose[p] * ref.locales[i] else pose[i] = ent * ref.locales[i] end
    end
    local R = Ma.Reglages
    poserBras("g", cG or cibleRepos("g"), cG and dG or P.repos, dirMonde(R.poleG), cG and xG)
    poserBras("d", cD or cibleRepos("d"), cD and dD or P.repos, dirMonde(R.poleD), cD and xD)
    cm.kvnPose = pose
    cm:SetPos(vue.pos)
    cm:InvalidateBoneCache()
    cm:SetupBones()
end


local zero = Vector(0, 0, 0)
function Ma.Dessiner(seul)
    if not IsValid(cm) or not cm.kvnPose then return end
    if not seul then cm:DrawModel() return end
    local autre = ref.idx[seul == "g" and "d" or "g"]
    local sauve = {}
    local ecrase = Matrix()
    ecrase:SetTranslation(pose[autre.clav]:GetTranslation())
    ecrase:Scale(zero)
    for i = 0, ref.n - 1 do
        local k = i
        local dans = false
        while k and k >= 0 do
            if k == autre.bras then dans = true break end
            k = ref.parents[k]
        end
        if dans then sauve[i] = pose[i] pose[i] = ecrase end
    end
    cm:InvalidateBoneCache()
    cm:SetupBones()
    cm:DrawModel()
    for i, m in pairs(sauve) do pose[i] = m end
    cm:InvalidateBoneCache()
    cm:SetupBones()
end


function Ma.Os(cote, nom)
    if not ref then return nil end
    local I = ref.idx[cote]
    local i = I and I[nom]
    return i and pose[i] or nil
end

function Ma.Liberer()
    if IsValid(cm) then cm:Remove() end
    cm, ref = nil, nil
end


function Ma.Modele() return cm end
function Ma.Reference() return ref end

