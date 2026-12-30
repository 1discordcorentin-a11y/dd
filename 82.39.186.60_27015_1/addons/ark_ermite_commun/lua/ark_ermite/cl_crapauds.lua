-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_ermite/cl_crapauds.lua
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

local E = ARK_ERMITE

local etats = {}
local modeles = {}
E._CrapaudsEtats, E._CrapaudsModeles = etats, modeles

local cvEtirement = CreateClientConVar("ark_ermite_langue_etirement", "1", false, false,
    "Langue de Shima : 1 = RenderMultiply (defaut), 0 = ManipulateBoneScale de l'os racine (ne se propage pas)", 0, 1)

local function PointCible(cible)
    local c = cible:WorldSpaceCenter()
    local b = cible:LookupBone("ValveBiped.Bip01_Spine2") or cible:LookupBone("ValveBiped.Bip01_Spine")
    local m = b and cible:GetBoneMatrix(b)
    if m then
        local _, _, _, x, _, _, _, y, _, _, _, z = m:Unpack()
        local dx, dy, dz = x - c.x, y - c.y, z - c.z
        if dx * dx + dy * dy + dz * dz < 3600 then return x, y, z end
    end
    return c.x, c.y, c.z
end

local CurTime, IsValid = CurTime, IsValid
local sqrt, atan2, deg, max, abs, asin = math.sqrt, math.atan2, math.deg, math.max, math.abs, math.asin
local POS, ANG, ANG_L = Vector(0, 0, 0), Angle(0, 0, 0), Angle(0, 0, 0)
local ECH_OS, MAT_L = Vector(1, 1, 1), Matrix()
local ECART_EPAULES_REF = 17.1

local LANGUE_EPAISSEUR = 1.4
local LANGUE_TEINTE = { 1, 0.72, 0.85 }
local K_HAUT = 0.42

local ECH_TETE = 1

local function Modeles(ent)
    local m = modeles[ent]
    if m then
        local ok = true
        for _, qui in ipairs(E.CRAPAUDS_ORDRE) do if not IsValid(m[qui]) then ok = false end end
        if ok then return m end
        for _, qui in ipairs(E.CRAPAUDS_ORDRE) do if IsValid(m[qui]) then m[qui]:Remove() end end
    end
    m = {}
    for _, qui in ipairs(E.CRAPAUDS_ORDRE) do
        local c = ClientsideModel(E.CRAPAUDS_MODELES[qui], RENDERGROUP_OPAQUE)
        if not IsValid(c) then return end
        c:SetNoDraw(true)
        c.ArkErmEchelle = 1
        c.ArkErmDerniere = Vector(0, 0, 0)
        c.ArkErmAng = Angle(0, 0, 0)
        c.ArkErmVu = 0
        m[qui] = c
    end
    m.idBouche = m.shima:LookupAttachment("bouche")
    m.langue:SetRenderBounds(Vector(-600, -600, -600), Vector(600, 600, 600))
    modeles[ent] = m
    return m
end

local seqCache = {}
local function IdSeq(c, nom)
    local mdl = c:GetModel()
    local t = seqCache[mdl]
    if not t then t = {} seqCache[mdl] = t end
    local id = t[nom]
    if id == nil then
        id = c:LookupSequence(nom) or -1
        if id >= 0 then t[nom] = id end
    end
    return id
end

local osCache = {}
local function OsEpaules(corps)
    local mdl = corps:GetModel()
    local o = osCache[mdl]
    if o == nil then
        local function B(n) return corps:LookupBone("ValveBiped.Bip01_" .. n) end
        local lc, lu, rc, ru = B("L_Clavicle"), B("L_UpperArm"), B("R_Clavicle"), B("R_UpperArm")
        local s4, nk = B("Spine4") or B("Spine2"), B("Neck1") or B("Head1")
        o = (lc and lu and rc and ru) and { lc, lu, rc, ru, s4 or false, nk or false } or false
        osCache[mdl] = o
    end
    return o
end

local function PosM(m)
    local _, _, _, x, _, _, _, y, _, _, _, z = m:Unpack()
    return x, y, z
end

local function Repere(sx, sy, sz, nx, ny, nz, lx, ly, lz, rx, ry, rz)
    local yx, yy, yz = lx - rx, ly - ry, lz - rz
    local d = sqrt(yx * yx + yy * yy + yz * yz)
    if d < 0.01 then return end
    yx, yy, yz = yx / d, yy / d, yz / d
    local ux, uy, uz = nx - sx, ny - sy, nz - sz
    local k = ux * yx + uy * yy + uz * yz
    ux, uy, uz = ux - k * yx, uy - k * yy, uz - k * yz
    local n = sqrt(ux * ux + uy * uy + uz * uz)
    if n < 0.01 then return end
    ux, uy, uz = ux / n, uy / n, uz / n
    return yy * uz - yz * uy, yz * ux - yx * uz, yx * uy - yy * ux, yx, yy, yz, ux, uy, uz, d
end

local calib = {}
local calibEssai = {}
local aCalibrer = {}
E._CrapaudsCalib = calib
local function Calibrer(mdl)
    local c = calib[mdl]
    if c ~= nil then return c end
    if (calibEssai[mdl] or 0) > CurTime() then return end
    calibEssai[mdl] = CurTime() + 2
    local e = ClientsideModel(mdl, RENDERGROUP_OTHER)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    e:SetPos(vector_origin)
    e:SetAngles(angle_zero)
    local nomSeq = "ragdoll"
    local seq = e:LookupSequence(nomSeq)
    if not seq or seq < 0 then nomSeq = "reference" seq = e:LookupSequence(nomSeq) end
    if not seq or seq < 0 then e:Remove() calib[mdl] = false return false end
    e:ResetSequence(seq)
    e:SetCycle(0)
    e:SetPlaybackRate(0)
    e:InvalidateBoneCache()
    e:SetupBones()
    local ids, res = OsEpaules(e), nil
    if not (ids and ids[5] and ids[6]) then e:Remove() calib[mdl] = false return false end
    do
        local m = {}
        for i = 1, 6 do m[i] = e:GetBoneMatrix(ids[i]) end
        if m[1] and m[2] and m[3] and m[4] and m[5] and m[6] then
            local lcx, lcy, lcz = PosM(m[1])
            local lux, luy, luz = PosM(m[2])
            local rcx, rcy, rcz = PosM(m[3])
            local rux, ruy, ruz = PosM(m[4])
            local sx, sy, sz = PosM(m[5])
            local nx, ny, nz = PosM(m[6])
            local xx, xy, xz, yx, yy, yz, ux, uy, uz, d = Repere(sx, sy, sz, nx, ny, nz, lcx, lcy, lcz, rcx, rcy, rcz)
            if xx then
                local function Attache(cx, cy, cz, px, py, pz)
                    local dx, dy, dz = px - cx, py - cy, pz - cz
                    local l = sqrt(dx * dx + dy * dy + dz * dz)
                    local ax, ay, az = cx + 0.667 * dx - sx, cy + 0.667 * dy - sy, cz + 0.667 * dz + K_HAUT * l - sz
                    return { ax * xx + ay * xy + az * xz, ax * yx + ay * yy + az * yz, ax * ux + ay * uy + az * uz }
                end
                res = {
                    seq = nomSeq, d = d,
                    ech = sqrt((lux - rux) ^ 2 + (luy - ruy) ^ 2 + (luz - ruz) ^ 2) / ECART_EPAULES_REF,
                    L = Attache(lcx, lcy, lcz, lux, luy, luz), R = Attache(rcx, rcy, rcz, rux, ruy, ruz),
                    f = { xx, yx, ux }, h = { xz, yz, uz },
                }
            end
        end
    end
    e:Remove()
    if res then calib[mdl] = res end
    return res
end

local function Animer(c, qui, q, t)
    local nom, ecoule, boucle, tenir = E.CRAPAUDS_REPOS[qui], t, true, false
    if q then
        local id = IdSeq(c, q.seq)
        local d = id >= 0 and c:SequenceDuration(id) or 0
        local e = (t - q.t0) * q.vitesse
        if q.boucle or e < d or qui == "langue" then
            nom, ecoule, boucle, tenir = q.seq, e, q.boucle, true
        else
            ecoule = (t - q.t0) - d / q.vitesse
        end
    end
    local id = IdSeq(c, nom)
    if id < 0 then id = 0 end
    local d = c:SequenceDuration(id)
    local cy
    if d <= 0 then cy = 0
    elseif boucle then cy = (ecoule / d) % 1
    else cy = ecoule / d if cy > 1 then cy = 1 elseif cy < 0 then cy = 0 end end
    if c:GetSequence() ~= id then c:ResetSequence(id) end
    c:SetPlaybackRate(0)
    c:SetCycle(cy)
    return tenir
end

local function Echelle(c, e)
    if abs(c.ArkErmEchelle - e) > 0.002 then
        c:SetModelScale(e, 0)
        c.ArkErmEchelle = e
    end
end

local function Fumee(nom, pos, echelle)
    if not nom or nom == "" then return end
    local p = CreateParticleSystemNoEntity(nom, pos, angle_zero)
    if p and p:IsValid() then p:SetControlPoint(1, Vector(echelle or 1, 0, 0)) end
end

local function Dessiner(c, ech, qui, q, t)
    c:SetPos(POS)
    c:SetAngles(ANG)
    Echelle(c, ech)
    Animer(c, qui, q, t)
    c:InvalidateBoneCache()
    c:DrawModel()
    c.ArkErmDerniere:Set(POS)
    c.ArkErmAng:Set(ANG)
    c.ArkErmVu = t
end

-- Ecart des crapauds vers le bout des epaules : poses aux 2/3 de la clavicule, ils se cabraient pendant les
-- cris (jet, chant, souffle) et entraient dans la tete et les cheveux du personnage.
local ECART_EPAULE = 1.4

local function PlacerBuste(c, loc, cal, k, ech, sx, sy, sz, xx, xy, xz, yx, yy, yz, ux, uy, uz, qui, q, t)
    local a, b, h = loc[1] * k, loc[2] * k * ECART_EPAULE, loc[3] * k
    POS:SetUnpacked(sx + a * xx + b * yx + h * ux, sy + a * xy + b * yy + h * uy, sz + a * xz + b * yz + h * uz)
    local f, v = cal.f, cal.h
    local fx, fy, fz = xx * f[1] + yx * f[2] + ux * f[3], xy * f[1] + yy * f[2] + uy * f[3], xz * f[1] + yz * f[2] + uz * f[3]
    local hx, hy, hz = xx * v[1] + yx * v[2] + ux * v[3], xy * v[1] + yy * v[2] + uy * v[3], xz * v[1] + yz * v[2] + uz * v[3]
    if fz > 1 then fz = 1 elseif fz < -1 then fz = -1 end

    ANG.p = deg(asin(-fz))
    ANG.y = deg(atan2(fy, fx))
    ANG.r = deg(atan2(-(fx * hy - fy * hx), hz))
    Dessiner(c, ech, qui, q, t)
end

local function PlacerLacet(c, m1, m2, ech, yaw, qui, q, t)
    local cx, cy, cz = PosM(m1)
    local ux, uy, uz = PosM(m2)
    local dx, dy, dz = ux - cx, uy - cy, uz - cz
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    POS:SetUnpacked(cx + 0.667 * ECART_EPAULE * dx, cy + 0.667 * ECART_EPAULE * dy, cz + 0.667 * ECART_EPAULE * dz + K_HAUT * l)
    ANG.p, ANG.y, ANG.r = 0, yaw, 0
    Dessiner(c, ech, qui, q, t)
end

local function PointFumee(c)
    local ib = c:LookupBone("Spine")
    local p = ib and c:GetBonePosition(ib)
    if p and p:DistToSqr(c.ArkErmDerniere) < 2500 then return p end
    return c.ArkErmDerniere
end

local function DessinerLangue(m, cs, l, ech, t)
    local c, shima = m.langue, m.shima
    if not m.idBouche or m.idBouche <= 0 then
        m.idBouche = shima:LookupAttachment("bouche")
        if not m.idBouche or m.idBouche <= 0 then return end
    end
    local att = shima:GetAttachment(m.idBouche)
    if not att then return end
    local o = att.Pos

    local dx, dy, dz
    if not l.rentree then
        local cible = l.ent
        local tx, ty, tz
        if IsValid(cible) and not cible:IsDormant() then
            tx, ty, tz = PointCible(cible)
        elseif l.pos then
            tx, ty, tz = l.pos.x, l.pos.y, l.pos.z
        end
        if tx then dx, dy, dz = tx - o.x, ty - o.y, tz - o.z end
    end
    if not dx then
        if not l.dist then return end
        dx, dy, dz = l.dx * l.dist, l.dy * l.dist, l.dz * l.dist
    end
    local dist = sqrt(dx * dx + dy * dy + dz * dz)
    if dist < 1 then return end
    l.dx, l.dy, l.dz, l.dist = dx / dist, dy / dist, dz / dist, dist

    local q = cs.seqs.langue
    local nom, e, boucle = "prise", 0, true
    local D = E.CRAPAUDS_DUREES.langue
    if q and q.t0 >= l.t0 then
        nom, e, boucle = q.seq, (t - q.t0) * q.vitesse, q.boucle
    elseif l.rentree then
        e = (t - l.t0) * E.LANGUE_VITESSE_RENTREE
        if e >= D.rentree then return end
        nom, boucle = "rentree", false
    else
        e = t - l.t0
        if e < D.sortie then nom, boucle = "sortie", false end
    end
    local id = IdSeq(c, nom)
    if id < 0 then return end
    local d = c:SequenceDuration(id)
    local cy = d > 0 and (boucle and (e / d) % 1 or math.min(e / d, 1)) or 0
    if c:GetSequence() ~= id then c:ResetSequence(id) end
    c:SetPlaybackRate(0)
    c:SetCycle(cy)

    ANG_L.p = -deg(atan2(dz, sqrt(dx * dx + dy * dy)))
    ANG_L.y = deg(atan2(dy, dx))
    ANG_L.r = 0
    c:SetPos(o)
    c:SetAngles(ANG_L)
    Echelle(c, ech)
    local sx = dist / (E.LANGUE_LONGUEUR * ech)
    if cvEtirement:GetInt() == 1 then
        if c.ArkErmOsEch then ECH_OS:SetUnpacked(1, 1, 1) c:ManipulateBoneScale(0, ECH_OS) c.ArkErmOsEch = nil end
        MAT_L:SetUnpacked(sx, 0, 0, 0, 0, LANGUE_EPAISSEUR, 0, 0, 0, 0, LANGUE_EPAISSEUR, 0, 0, 0, 0, 1)
        c:EnableMatrix("RenderMultiply", MAT_L)
        c.ArkErmMat = true
    else
        if c.ArkErmMat then c:DisableMatrix("RenderMultiply") c.ArkErmMat = nil end
        ECH_OS:SetUnpacked(sx, 1, 1)
        c:ManipulateBoneScale(0, ECH_OS)
        c.ArkErmOsEch = true
    end
    c:InvalidateBoneCache()
    render.SetColorModulation(LANGUE_TEINTE[1], LANGUE_TEINTE[2], LANGUE_TEINTE[3])
    c:DrawModel()
    render.SetColorModulation(1, 1, 1)
    c.ArkErmVu = t
end

function E.DessinerCrapauds(ent, corps)
    local cs = etats[ent]
    if not cs or not cs.visible then return end
    local m = modeles[ent]
    if not m then return end
    local ids = OsEpaules(corps)
    if not ids then return end
    local mLC, mLU = corps:GetBoneMatrix(ids[1]), corps:GetBoneMatrix(ids[2])
    local mRC, mRU = corps:GetBoneMatrix(ids[3]), corps:GetBoneMatrix(ids[4])
    if not (mLC and mLU and mRC and mRU) then return end
    local t = CurTime()

    local cal = ids[5] and ids[6] and calib[corps:GetModel()]
    if cal == nil then aCalibrer[corps:GetModel()] = true end
    local m4, mN = cal and corps:GetBoneMatrix(ids[5]), cal and corps:GetBoneMatrix(ids[6])
    local ech
    if m4 and mN then
        local sx, sy, sz = PosM(m4)
        local nx, ny, nz = PosM(mN)
        local lx, ly, lz = PosM(mLC)
        local rx, ry, rz = PosM(mRC)
        local xx, xy, xz, yx, yy, yz, ux, uy, uz, d = Repere(sx, sy, sz, nx, ny, nz, lx, ly, lz, rx, ry, rz)
        if xx then

            local k = d / cal.d
            if k < 0.2 or k > 5 then k = 1 end
            ech = cal.ech * k * ECH_TETE
            PlacerBuste(m.shima, cal.L, cal, k, ech, sx, sy, sz, xx, xy, xz, yx, yy, yz, ux, uy, uz, "shima", cs.seqs.shima, t)
            PlacerBuste(m.fukasaku, cal.R, cal, k, ech, sx, sy, sz, xx, xy, xz, yx, yy, yz, ux, uy, uz, "fukasaku", cs.seqs.fukasaku, t)
        end
    end
    if not ech then
        local lx, ly, lz = PosM(mLU)
        local rx, ry, rz = PosM(mRU)
        ech = sqrt((lx - rx) ^ 2 + (ly - ry) ^ 2 + (lz - rz) ^ 2) / ECART_EPAULES_REF
        if ech < 0.2 then ech = 1 end
        ech = ech * ECH_TETE
        local yaw = (corps == ent and ent.GetRenderAngles) and ent:GetRenderAngles().y or corps:GetAngles().y
        PlacerLacet(m.shima, mLC, mLU, ech, yaw, "shima", cs.seqs.shima, t)
        PlacerLacet(m.fukasaku, mRC, mRU, ech, yaw, "fukasaku", cs.seqs.fukasaku, t)
    end
    if cs.langue then DessinerLangue(m, cs, cs.langue, ech, t) end
    if not cs.fumeeFaite then
        cs.fumeeFaite = true
        if cs.fumee ~= "" and t - cs.t < 0.5 then
            Fumee(cs.fumee, PointFumee(m.shima), cs.echelle)
            Fumee(cs.fumee, PointFumee(m.fukasaku), cs.echelle)
        end
    end
end

hook.Add("PostPlayerDraw", "ArkErm_Crapauds", function(ply)
    if not etats[ply] then return end
    if E.CorpsVisible and E.CorpsVisible(ply) then return end
    E.DessinerCrapauds(ply, ply)
end)

function E.CrapaudsOublier(ent)
    etats[ent] = nil
end

hook.Add("EntityRemoved", "ArkErm_Crapauds", function(ent)
    etats[ent] = nil
    local m = modeles[ent]
    if not m then return end
    modeles[ent] = nil
    for _, qui in ipairs(E.CRAPAUDS_ORDRE) do if IsValid(m[qui]) then m[qui]:Remove() end end
end)

hook.Add("Think", "ArkErm_Crapauds", function()
    for ent in pairs(etats) do
        if not IsValid(ent) or (ent:IsPlayer() and not ent:Alive()) then etats[ent] = nil end
    end
    for mdl in pairs(aCalibrer) do
        if Calibrer(mdl) ~= nil then aCalibrer[mdl] = nil end
    end
end)

function E.RecevoirCrapauds(ent)
    if not net.ReadBool() then
        if ent then etats[ent] = nil end
        return
    end
    local visible, tEtat, fumee, echelle = net.ReadBool(), net.ReadFloat(), net.ReadString(), net.ReadFloat()
    local seqs = {}
    for _, qui in ipairs(E.CRAPAUDS_ORDRE) do
        local s = net.ReadString()
        if s ~= "" then seqs[qui] = { seq = s, t0 = net.ReadFloat(), boucle = net.ReadBool(), vitesse = net.ReadFloat() } end
    end
    local mode = net.ReadUInt(2)
    local l
    if mode > 0 then
        local e2, pos
        if mode == 1 then e2 = net.ReadEntity() else pos = net.ReadVector() end
        l = { ent = e2, pos = pos, t0 = net.ReadFloat(), rentree = net.ReadBool() }
    end
    if not ent then return end

    local ancien = etats[ent]
    if not visible then
        etats[ent] = nil
        local m = modeles[ent]
        if ancien and m and fumee ~= "" and CurTime() - tEtat < 0.5 then
            for _, qui in ipairs({ "shima", "fukasaku" }) do
                if CurTime() - m[qui].ArkErmVu < 0.5 then Fumee(fumee, PointFumee(m[qui]), echelle) end
            end
        end
        return
    end
    if not Modeles(ent) then return end
    if calib[ent:GetModel()] == nil then Calibrer(ent:GetModel()) end
    local cs = ancien
    if not cs or cs.t ~= tEtat then
        cs = { visible = true, t = tEtat, fumee = fumee, echelle = echelle }
        etats[ent] = cs
    end
    cs.seqs = seqs

    local la = cs.langue
    if l and la then l.dx, l.dy, l.dz, l.dist = la.dx, la.dy, la.dz, la.dist end
    cs.langue = l
end

