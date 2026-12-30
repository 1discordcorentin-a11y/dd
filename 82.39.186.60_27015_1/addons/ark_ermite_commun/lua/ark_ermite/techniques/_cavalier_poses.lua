-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_ermite/techniques/_cavalier_poses.lua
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

E.CAVALIER_MODELE = "models/slayn/arkaia/arkaia_ermite_01/anims/arkaia_ermite_cavalier.mdl"

E.CAVALIER_POSES = E.CAVALIER_POSES or {}
local CP = E.CAVALIER_POSES

CP.gamabunta = { os = { "head" }, decal = Vector(-99, 6, 47.5), z = 0, pente = 1, reactions = false,
    repos = "cav_gmb_repos", arrivee = "cav_gmb_arrivee", descente = "cav_gmb_descente" }
CP.katsuyu_geante = { os = { "bone06" }, decal = Vector(-104, -12, 10), z = 0, pente = 1, reactions = false,
    repos = "cav_kg_repos", arrivee = "cav_kg_arrivee", descente = "cav_kg_descente" }
CP.aoda_geant = { os = { "head01", "2snk00t0 head01" }, decal = Vector(0, 0, -1), z = 0, pente = 1, reactions = false,
    repos = "cav_ag_repos", arrivee = "cav_ag_arrivee", descente = "cav_ag_descente" }

E.INVOC_POSTFX_COUPS = E.INVOC_POSTFX_COUPS or {}
E.INVOC_POSTFX_COUPS.katsuyu_geante = E.INVOC_POSTFX_COUPS.katsuyu_geante or { m1_3 = 0.55 }
E.INVOC_POSTFX_COUPS.aoda_geant = E.INVOC_POSTFX_COUPS.aoda_geant or { m1_3 = 0.55 }

E.INVOC_POSTFX_PAS = E.INVOC_POSTFX_PAS or {
    gamabunta = { force = 1.3 }, katsuyu_geante = { force = 0.5, periode = 0.5 }, aoda_geant = { force = 0.5, periode = 0.5 } }
E.INVOC_POSTFX_COUP = E.INVOC_POSTFX_COUP or { gamabunta = 1.0, katsuyu_geante = 0.9, aoda_geant = 1.0 }
E.INVOC_POSTFX_COULEUR = E.INVOC_POSTFX_COULEUR or {}
E.INVOC_POSTFX_COULEUR.gamabunta = E.INVOC_POSTFX_COULEUR.gamabunta or { 240, 118, 78 }
E.INVOC_POSTFX_COULEUR.katsuyu_geante = E.INVOC_POSTFX_COULEUR.katsuyu_geante or { 190, 226, 242 }
E.INVOC_POSTFX_COULEUR.aoda_geant = E.INVOC_POSTFX_COULEUR.aoda_geant or { 96, 108, 236 }

if SERVER then
    -- le modele arrive par l'item Workshop du contenu (jamais de resource.AddFile)
    util.PrecacheModel(E.CAVALIER_MODELE)
    return
end

local CurTime, FrameTime, IsValid, pcall = CurTime, FrameTime, IsValid, pcall
local sqrt, acos, sin, clamp, min, max, abs, deg, atan = math.sqrt, math.acos, math.sin, math.Clamp, math.min, math.max, math.abs, math.deg, math.atan
local Z = Vector(0, 0, 1)
local FONDU = 0.18
local LISSE_ANG = 0.06
local DESCENTE = 0.8
local PRIO = { repos = 0, tenue = 1, bond = 2, secousse = 2, arrivee = 3, descente = 4 }

util.PrecacheModel(E.CAVALIER_MODELE)

local cvActif = CreateClientConVar("ark_cavalier_poses", "1", false, false, "Cavalier des invocations pilotables : pose tenue + reactions (1) / ancien placement (0)", 0, 1)

local calib = {}
local sondes = {}
local function Calibrer(D, P)
    local k = calib[D.code]
    if k ~= nil then return k end
    local tr = D.trajets and D.crane and D.loco and D.trajets[D.loco.idle]
    if not tr or not tr[1] then calib[D.code] = false return false end
    local s = sondes[D.code]
    if not IsValid(s) then
        s = ClientsideModel(D.modele, RENDERGROUP_OTHER)
        if not IsValid(s) then return nil end
        s:SetNoDraw(true)
        s:SetPos(vector_origin)
        s:SetAngles(angle_zero)
        sondes[D.code] = s
        s.ArkCavEssais = 0
    end
    s.ArkCavEssais = s.ArkCavEssais + 1
    if s.ArkCavEssais > 120 then s:Remove() calib[D.code] = false return false end
    local id = s:LookupSequence(D.loco.idle)
    local b
    for _, n in ipairs(P.os) do b = s:LookupBone(n) if b then break end end
    if not id or id < 0 or not b then return nil end
    s:ResetSequence(id)
    s:SetPlaybackRate(0)

    local n, pl, pf, pu = 0, Vector(), Vector(), Vector()

    for f = 1, 1 do
        s:SetCycle((f - 1) / #tr)
        s:InvalidateBoneCache()
        s:SetupBones()
        local M = s:GetBoneMatrix(b)
        if not M then return nil end
        local r = tr[f]
        local cr = Vector(r[D.crane], r[D.crane + 1], r[D.crane + 2]) + (P.decal or vector_origin)
        local inv = M:GetInverseTR()
        local l = inv * cr
        pl:Add(l)
        pf:Add(inv * (cr + Vector(1, 0, 0)) - l)
        pu:Add(inv * (cr + Z) - l)
        n = n + 1
    end
    s:Remove()
    sondes[D.code] = nil
    pl:Div(n)
    pf:Normalize()
    pu:Normalize()
    k = { pl = pl, pf = pf, pu = pu }
    calib[D.code] = k
    return k
end
E.CavalierCalib = function(code) return calib[code] end

function E.CavalierPrecalibrer(code)
    local D, P = E.INVOC_PILOTABLES and E.INVOC_PILOTABLES[code], CP[code]
    if not D or not P or calib[code] ~= nil then return true end
    return Calibrer(D, P) ~= nil
end

local function QuatPos(m)
    local m00, m01, m02, tx, m10, m11, m12, ty, m20, m21, m22, tz = m:Unpack()
    local tr = m00 + m11 + m22
    local w, x, y, z
    if tr > 0 then
        local s = sqrt(tr + 1) * 2
        w, x, y, z = 0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s
    elseif m00 > m11 and m00 > m22 then
        local s = sqrt(1 + m00 - m11 - m22) * 2
        w, x, y, z = (m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s
    elseif m11 > m22 then
        local s = sqrt(1 + m11 - m00 - m22) * 2
        w, x, y, z = (m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s
    else
        local s = sqrt(1 + m22 - m00 - m11) * 2
        w, x, y, z = (m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s
    end
    return w, x, y, z, tx, ty, tz
end
local function Ecrire(m, w1, x1, y1, z1, px, py, pz, w2, x2, y2, z2, qx, qy, qz, t)
    local d = w1 * w2 + x1 * x2 + y1 * y2 + z1 * z2
    if d < 0 then d, w2, x2, y2, z2 = -d, -w2, -x2, -y2, -z2 end
    local k0, k1
    if d > 0.9995 then
        k0, k1 = 1 - t, t
    else
        local th = acos(d)
        local sn = sin(th)
        k0, k1 = sin((1 - t) * th) / sn, sin(t * th) / sn
    end
    local w, x, y, z = k0 * w1 + k1 * w2, k0 * x1 + k1 * x2, k0 * y1 + k1 * y2, k0 * z1 + k1 * z2
    local n = sqrt(w * w + x * x + y * y + z * z)
    w, x, y, z = w / n, x / n, y / n, z / n
    m:SetUnpacked(
        1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y), px + (qx - px) * t,
        2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x), py + (qy - py) * t,
        2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y), pz + (qz - pz) * t,
        0, 0, 0, 1)
end
local function Adoucir(w) return w * w * (3 - 2 * w) end

local function PrendreGreffes(ply, R)
    local cav = R.cav
    if E.CorpsVisible and E.CorpsVisible(ply) then return end
    local function P(c)
        if IsValid(c) and not c:IsWeapon() and c:GetParent() ~= cav then
            c:SetParent(cav)
            R.greffes[c] = true
        end
    end
    P(ply.ARKHead)
    P(ply.ArkEveilTete)
    for _, c in ipairs(ply:GetChildren()) do
        if c:IsEffectActive(EF_BONEMERGE) then P(c) end
    end
end
local function RendreGreffes(ply, R)
    for c in pairs(R.greffes) do
        if IsValid(c) and c:GetParent() == R.cav then c:SetParent(IsValid(ply) and ply or nil) end
        R.greffes[c] = nil
    end
end

local function Carte(R)
    if R.carte then return R.carte end
    local cav, anim = R.cav, R.anim
    if not IsValid(cav) or not IsValid(anim) then return end
    anim:SetupBones()
    cav:SetupBones()
    local n = cav:GetBoneCount() or 0
    if n <= 0 then return end
    local map, k, ancien = {}, 0, {}
    for i = 0, n - 1 do
        local ia = anim:LookupBone(cav:GetBoneName(i) or "")
        map[i] = ia or -1
        if ia then k = k + 1 end
        ancien[i] = cav:GetBoneMatrix(i)
    end
    if k == 0 or not ancien[0] then return end
    for i = 1, n - 1 do if not ancien[i] then ancien[i] = ancien[cav:GetBoneParent(i)] or ancien[0] end end
    R.n, R.par, R.loc, R.nv, R.src = n, {}, {}, {}, {}
    for i = 0, n - 1 do
        local p = cav:GetBoneParent(i)
        R.par[i] = p
        local l = Matrix()
        if p >= 0 then l:Set(ancien[p]) l:InvertTR() l:Mul(ancien[i]) else l:Set(ancien[i]) end
        R.loc[i] = l
        R.nv[i] = Matrix()
        R.nv[i]:Set(ancien[i])
        for j = 1, 7 do R.src[i * 7 + j] = 0 end
    end
    R.inv, R.tmp, R.base, R.v, R.cur = Matrix(), Matrix(), Matrix(), Vector(), {}
    R.base:Set(cav:GetWorldTransformMatrix())
    R.carte = map
    return map
end

local function BoucleRapide(R, cav, anim, nb)
    local map, par, nv, loc, cur = R.carte, R.par, R.nv, R.loc, R.cur
    local gbm, sbm = anim.GetBoneMatrix, cav.SetBoneMatrix
    for i = 0, nb - 1 do
        local ia = map[i]
        local a = ia >= 0 and gbm(anim, ia)
        if not a then
            local pi = par[i]
            if pi >= 0 and cur[pi] then
                a = nv[i]
                a:Set(cur[pi])
                a:Mul(loc[i])
            end
        end
        if a then
            cur[i] = a
            sbm(cav, i, a)
        end
    end
end

local function BoucleFondu(R, cav, anim, nb, base, wf)
    local map, par, nv, loc, src, cur = R.carte, R.par, R.nv, R.loc, R.src, R.cur
    local bw, bx, by, bz = QuatPos(base)
    for i = 0, nb - 1 do
        local m = nv[i]
        local ia, pi = map[i], par[i]
        local a = ia >= 0 and anim:GetBoneMatrix(ia)
        if a then
            m:Set(a)
        elseif pi >= 0 and cur[pi] then
            m:Set(cur[pi])
            m:Mul(loc[i])
        end

        local o = i * 7
        local w1, x1, y1, z1 = src[o + 1], src[o + 2], src[o + 3], src[o + 4]
        R.v:SetUnpacked(src[o + 5], src[o + 6], src[o + 7])
        local pw = base * R.v
        local qw = bw * w1 - bx * x1 - by * y1 - bz * z1
        local qx = bw * x1 + bx * w1 + by * z1 - bz * y1
        local qy = bw * y1 - bx * z1 + by * w1 + bz * x1
        local qz = bw * z1 + bx * y1 - by * x1 + bz * w1
        local w2, x2, y2, z2, tx, ty, tz = QuatPos(m)
        Ecrire(m, qw, qx, qy, qz, pw.x, pw.y, pw.z, w2, x2, y2, z2, tx, ty, tz, wf)
        cur[i] = m
        cav:SetBoneMatrix(i, m)
    end
end

local function ConstruireOs(cav, nb)
    local R = cav.ArkCav
    if not R or not R.carte or cav:GetNoDraw() then return end
    local anim = R.anim
    if not IsValid(anim) then return end
    local P0 = E.CAV_PERF and SysTime()
    anim:SetupBones()
    local f = R.fondu
    local wf = f and Adoucir(clamp((CurTime() - f.t0) / f.d, 0, 1))
    local base = cav:GetWorldTransformMatrix()
    R.base:Set(base)
    if nb > R.n then nb = R.n end

    if f and wf < 1 then pcall(BoucleFondu, R, cav, anim, nb, base, wf) else pcall(BoucleRapide, R, cav, anim, nb) end
    if f and wf >= 1 then R.fondu = nil end
    if P0 and E.CAV_PERF then local d = SysTime() - P0 E.CAV_PERF.t = E.CAV_PERF.t + d E.CAV_PERF.os = (E.CAV_PERF.os or 0) + d end
end

local function Instantane(R)
    if not R.carte or not R.nv then return end
    R.inv:Set(R.base)
    R.inv:InvertTR()
    local src = R.src
    for i = 0, R.n - 1 do
        R.tmp:Set(R.inv)
        R.tmp:Mul(R.cur[i] or R.nv[i])
        local o = i * 7
        src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7] = QuatPos(R.tmp)
    end
    R.fondu = { t0 = CurTime(), d = FONDU }
end

local etats = {}
local descentes = {}
E._CavEtats = etats

function E.CavalierDescente(ply) local R = descentes[ply] return R and IsValid(R.cav) and R.cav or nil end

local function Jouer(R, nom, quoi)
    local anim = R.anim
    if not IsValid(anim) or not nom then return end
    local id = anim:LookupSequence(nom)
    if not id or id < 0 then return end
    if R.seqNom ~= nom or quoi ~= "repos" then
        if R.seqNom then Instantane(R) end
        anim:ResetSequence(id)
        anim:SetPlaybackRate(0)
        R.seqNom, R.quoi, R.t0 = nom, quoi, CurTime()
        R.duree = max(anim:SequenceDuration(id), 0.05)
    end
end
local function Reaction(R, quoi)
    local P = R.P
    if PRIO[quoi] < PRIO[R.quoi or "repos"] and R.quoi ~= "repos" then return end
    Jouer(R, P[quoi], quoi)
end

function E.CavalierCree(ply, m, cav)
    local P = CP[m.D.code]
    if not P or not IsValid(cav) or not cvActif:GetBool() then return end
    local R = etats[ply]
    if R and R.cav ~= cav then E.CavalierNettoyer(ply, R) R = nil end
    if R then return end
    R = { ply = ply, P = P, D = m.D, cav = cav, greffes = {}, th = { 0, 0 }, om = { 0, 0 }, ci = { 0, 0 } }
    if not file.Exists(E.CAVALIER_MODELE, "GAME") then return end
    R.anim = ClientsideModel(E.CAVALIER_MODELE, RENDERGROUP_OTHER)
    if not IsValid(R.anim) then return end
    R.anim:SetNoDraw(true)
    cav.ArkCav = R
    cav:AddCallback("BuildBonePositions", ConstruireOs)
    cav.GetPlayerColor = function() return IsValid(ply) and ply.GetPlayerColor and ply:GetPlayerColor() or Vector(1, 1, 1) end
    cav:SetRenderBounds(Vector(-80, -80, -20), Vector(80, 80, 120))

    cav.RenderOverride = function(self)
        if self.ArkCav then self:SetupBones() end
        self:DrawModel()
    end
    etats[ply] = R
    R.debut = CurTime()
end

function E.CavalierNettoyer(ply, R)
    R = R or etats[ply]
    if not R then return end
    RendreGreffes(ply, R)
    if IsValid(R.anim) then R.anim:Remove() end
    if IsValid(R.cav) then R.cav.ArkCav = nil end
    if etats[ply] == R then etats[ply] = nil end
end

local function Passe(avant, maintenant, x) return x and avant < x and maintenant >= x end

local Poser
function E.CavalierPoser(ply, m, cav, seq, cyc, boucle)
    local P0 = E.CAV_PERF and SysTime()
    local ok = Poser(ply, m, cav, seq, cyc, boucle)
    if P0 and E.CAV_PERF then E.CAV_PERF.t = E.CAV_PERF.t + SysTime() - P0 E.CAV_PERF.n = E.CAV_PERF.n + 1 end
    return ok
end
Poser = function(ply, m, cav, seq, cyc, boucle)
    local R = etats[ply]
    if not R or R.cav ~= cav or not IsValid(R.anim) then return false end
    local D, P, cs = m.D, R.P, m.cs
    local K = Calibrer(D, P)
    if not K then return false end
    if not R.os then
        for _, n in ipairs(P.os) do R.os = cs:LookupBone(n) if R.os then break end end
        if not R.os then return false end
    end
    local Pc = E.CAV_PERF and SysTime()
    cs:SetupBones()
    if Pc then E.CAV_PERF.cs = (E.CAV_PERF.cs or 0) + SysTime() - Pc end
    local M = cs:GetBoneMatrix(R.os)
    if not M then return false end
    local ech = m.ech or 1
    local contact = M * K.pl
    local av = M * (K.pl + K.pf) - contact
    local ht = M * (K.pl + K.pu) - contact
    av:Normalize()
    ht:Normalize()
    -- 17/12 : matrice invalide a cette image = pose passee (gardee, la valeur restait dans le lissage jusqu'a la fin de la monte)
    if not (contact:LengthSqr() < 1e12 and av:LengthSqr() < 4 and ht:LengthSqr() < 4) then return false end
    local ft = FrameTime()
    if ft <= 0 then ft = 1 / 60 end

    local B = P.balance
    if B and R.pp and contact:DistToSqr(R.pp) < (400 * ech) ^ 2 then
        local v = (contact - R.pp) / ft
        if R.vp then
            local a = (v - R.vp) / ft
            R.al = R.al and LerpVector(min(ft / 0.08, 1), R.al, a) or a
        end
        R.vp = v
    else
        R.vp, R.al = nil, nil
    end
    R.pp = contact
    local droite = av:Cross(Z)
    droite:Normalize()
    local avh = Vector(av.x, av.y, 0)
    if avh:LengthSqr() < 1e-4 then avh = R.avh or Vector(1, 0, 0) end
    avh:Normalize()
    R.avh = avh
    local cibles = R.ci
    cibles[1], cibles[2] = 0, 0
    if B and R.al then
        local g = 600 * ech
        cibles[1] = clamp(deg(atan(R.al:Dot(avh) / g)) * B[1], -B[2], B[2])
        cibles[2] = clamp(deg(atan(R.al:Dot(droite) / g)) * B[1], -B[2], B[2])
    end
    for i = 1, 2 do
        if B then
            local acc = B[3] * B[3] * (cibles[i] - R.th[i]) - 2 * B[4] * B[3] * R.om[i]
            R.om[i] = R.om[i] + acc * ft
            R.th[i] = clamp(R.th[i] + R.om[i] * ft, -B[2] * 1.3, B[2] * 1.3)
        else
            R.th[i], R.om[i] = 0, 0
        end
    end

    local up = LerpVector(P.pente, Z, ht)
    up:Normalize()
    local fwd = (P.pente >= 1) and (av - up * av:Dot(up)) or (avh - up * avh:Dot(up))
    if fwd:LengthSqr() < 1e-4 then fwd = avh - up * avh:Dot(up) end
    local ang = fwd:AngleEx(up)

    if R.angL then
        local k = math.min(ft / LISSE_ANG, 1)
        ang = LerpAngle(k, R.angL, ang)
    end
    R.angL = ang
    ang:RotateAroundAxis(ang:Right(), -R.th[1])
    ang:RotateAroundAxis(ang:Forward(), R.th[2])
    if P.z ~= 0 then contact = contact + ht * (P.z * ech) end
    cav:SetPos(contact)
    cav:SetAngles(ang)
    R.anim:SetPos(contact)
    R.anim:SetAngles(ang)

    if R.invalide then return false end
    if not R.carte then

        if CurTime() - R.debut > 2 then R.invalide = true return false end
        if not Carte(R) then return false end
        if R.anim:LookupSequence(P.repos) < 0 then R.invalide = true return false end
        Jouer(R, P.arrivee or P.repos, "arrivee")
    end
    do
        local t = CurTime()

        local def = D.actions and D.actions[seq]
        local ta = (not boucle) and cyc * ((D.seq[seq] and D.seq[seq].duree) or 1) or nil
        if seq ~= R.seqCreature then R.seqCreature, R.taP = seq, -1 end
        if def and ta and P.reactions ~= false then
            local tp = R.taP
            if Passe(tp, ta, def.impact) then Reaction(R, "secousse") end
            for _, w in ipairs(def.touches or {}) do if Passe(tp, ta, w[1] - 0.05) then Reaction(R, "tenue") end end
            if D.sauts and (seq == D.sauts.sur_place or seq == D.sauts.avant) and Passe(tp, ta, 0.001) then Reaction(R, "bond") end
            R.taP = ta
        end
        if R.quoi ~= "repos" and t - R.t0 >= R.duree then Jouer(R, P.repos, "repos") end
        local c = (t - R.t0) / R.duree
        R.anim:SetCycle(R.quoi == "repos" and (c % 1) or clamp(c, 0, 1))
    end
    R.anim:InvalidateBoneCache()
    cav:InvalidateBoneCache()
    if CurTime() >= (R.tGreffes or 0) then
        PrendreGreffes(ply, R)
        R.tGreffes = CurTime() + 0.2
    end
    R.contact, R.haut = contact, ht
    return true
end

function E.CavalierRetirer(ply, m)
    local R = etats[ply]
    if not R or R.cav ~= m.cav or not IsValid(R.cav) or not IsValid(ply) or not ply:Alive() or ply:IsDormant() or not R.carte then
        if R then E.CavalierNettoyer(ply, R) end
        return false
    end
    etats[ply] = nil
    R.desc = { t0 = CurTime(), de = R.cav:GetPos(), ang = R.cav:GetAngles() }
    Jouer(R, R.P.descente or R.P.repos, "descente")
    descentes[ply] = R
    R.nodraw = ply:GetNoDraw()
    ply:SetNoDraw(true)
    return true
end

hook.Add("Think", "ArkCav_Descente", function()
    if not next(descentes) then return end
    local t = CurTime()
    for ply, R in pairs(descentes) do
        local d = R.desc
        local k = (t - d.t0) / DESCENTE
        if k >= 1 or not IsValid(ply) or not IsValid(R.cav) or (E.CorpsVisible and E.CorpsVisible(ply)) or (IsValid(ply) and ply:GetNW2Bool(E.INVOC_NW.on, false)) then
            descentes[ply] = nil
            if IsValid(ply) then ply:SetNoDraw(R.nodraw or false) end
            E.CavalierNettoyer(ply, R)
            if IsValid(R.cav) then R.cav:Remove() end
        else

            local a = ply:GetPos()
            local p = LerpVector(k, d.de, a)
            local h = max(d.de.z - a.z, 0)
            p.z = p.z + (4 * k * (1 - k)) * min(60 + h * 0.1, 140)
            local ang = Angle(0, d.ang.y, 0)
            R.cav:SetPos(p)
            R.cav:SetAngles(ang)
            R.anim:SetPos(p)
            R.anim:SetAngles(ang)
            R.anim:SetCycle(clamp((t - R.t0) / R.duree, 0, 1))
            R.anim:InvalidateBoneCache()
            R.cav:InvalidateBoneCache()
        end
    end
end)

hook.Add("EntityRemoved", "ArkCav_Nettoyage", function(ent)
    local R = etats[ent]
    if R then E.CavalierNettoyer(ent, R) end
    local Rd = descentes[ent]
    if Rd then
        descentes[ent] = nil
        E.CavalierNettoyer(ent, Rd)
        if IsValid(Rd.cav) then Rd.cav:Remove() end
    end
end)

function E.CavalierMesure(ply)
    local R = etats[ply]
    if not R or not IsValid(R.cav) or not R.contact then return end
    local cav = R.cav
    cav:SetupBones()
    local out = { contact = R.contact, haut = R.haut, seq = R.seqNom, quoi = R.quoi, th = { R.th[1], R.th[2] } }
    for _, c in ipairs({ "L", "R" }) do
        local bt = cav:LookupBone("ValveBiped.Bip01_" .. c .. "_Toe0")
        local bf = cav:LookupBone("ValveBiped.Bip01_" .. c .. "_Foot")
        local pt = bt and cav:GetBonePosition(bt)
        local pf = bf and cav:GetBonePosition(bf)
        if pt and pf then
            local zt = (pt - R.contact):Dot(R.haut) - 1.8
            local zf = (pf - R.contact):Dot(R.haut) - 5.47
            out[c] = min(zt, zf)
        end
    end
    return out
end

