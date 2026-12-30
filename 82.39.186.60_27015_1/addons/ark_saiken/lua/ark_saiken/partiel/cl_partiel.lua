-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/partiel/cl_partiel.lua
-- ark_saiken/partiel/cl_partiel.lua (25/11/2026) : MODE PARTIEL de Saiken « manteau de bave » (choisi par Toshi : « le mode bave, j'aime trop »).
-- 6 queues 3D souples (ressorts), film de bave brillant sur le corps, coulures, gouttes, bulles, flaques derriere, M1 aux queues.
if SERVER then return end
local E = ARK_SAIKEN
local K = E.K
local P = E.PARTIEL
local L, H = K.L, K.H
local cos, sin, min, max, sqrt, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs, math.exp
local Z = Vector(0, 0, 1)
local MDL = "models/slayn/arkaia/arkaia_saiken/partiel/arkaia_saiken_queue.mdl"
local NB, LB = 9, 6.6
local BLANC = { { 250, 250, 255 }, { 198, 198, 220 } }
local ET = {}                                        -- ply -> etat
P.ETATS = ET
local BONE = {}
local function Os(ply, nom)
    local c = BONE[nom]
    local e = ARK_SAIKEN.CorpsVisible and ARK_SAIKEN.CorpsVisible(ply)
    if not IsValid(e) then e = ply end
    local b = e.LookupBone and e:LookupBone(nom)
    local m = b and e.GetBoneMatrix and e:GetBoneMatrix(b)
    if m then return m:GetTranslation(), m end
end
local DEFAUT = { ["ValveBiped.Bip01_Pelvis"] = { -1, 0, 38 }, ["ValveBiped.Bip01_Spine2"] = { -1, 0, 50 }, ["ValveBiped.Bip01_Head1"] = { 2, 0, 66 }, ["ValveBiped.Bip01_R_Hand"] = { 6, 11, 33 }, ["ValveBiped.Bip01_L_Hand"] = { 6, -11, 33 }, ["ValveBiped.Bip01_R_Forearm"] = { 0, 12, 44 }, ["ValveBiped.Bip01_L_Forearm"] = { 0, -12, 44 },
    ["ValveBiped.Bip01_R_Calf"] = { 1, 5, 20 }, ["ValveBiped.Bip01_L_Calf"] = { 1, -5, 20 } }
local function PosOs(ply, nom)
    local p = Os(ply, nom)
    if p then return p end
    local d = DEFAUT[nom] or { 0, 0, 40 }
    local y = Angle(0, ply:EyeAngles().y, 0)
    local f = y:Forward()
    return ply:GetPos() + f * d[1] + Vector(f.y, -f.x, 0) * d[2] + Z * d[3]
end

-- ================================================================== QUEUES
-- cote (-1 gauche, 1 droite), rang (1 basse, 2 milieu, 3 haute) ; azimut depuis l'arriere, elevation depart -> pointe (degres), longueur
local Q = {}
for _, s in ipairs({ -1, 1 }) do
    Q[#Q + 1] = { s = s, az = 72, e0 = -12, e1 = 34, l = 1.00, ph = 0.0 }
    Q[#Q + 1] = { s = s, az = 48, e0 = 10, e1 = 62, l = 1.06, ph = 2.1 }
    Q[#Q + 1] = { s = s, az = 20, e0 = 26, e1 = 92, l = 1.12, ph = 4.0 }
end
for i, q in ipairs(Q) do q.i = i q.ph = q.ph + (q.s > 0 and 1.3 or 0) end
local rad = math.rad
-- cible de repos : points 0..NB dans le monde
-- 08/12 (optimisation) : points recycles (avant : 10 tables neuves par queue et par image) et champs des Vector lus une fois
-- (en jeu, chaque lecture de f.x est un appel C) ; memes formules, memes doubles. CIB / CIB2 ne sont jamais gardes ailleurs (copies).
local function Pt3(out, k, x, y, z)
    local o = out[k]
    if o then o[1], o[2], o[3] = x, y, z else out[k] = { x, y, z } end
end
local function Repos(q, B, f, r, t, mar, out, kl)
    local x, y, z = B.x, B.y, B.z
    local fx, fy, rx, ry = f.x, f.y, r.x, r.y
    Pt3(out, 0, x, y, z)
    for k = 1, NB do
        local u = (k - 0.5) / NB
        local e = rad(q.e0 + (q.e1 - q.e0) * u ^ 0.85 + (7 + 17 * u) * sin(t * 2.5 + q.ph - u * 3.6) + 7 * u * sin(t * 4.3 + q.ph * 2.1 - u * 6) - 26 * mar * u)
        local a = rad(q.az * (1 - 0.35 * mar) + (7 + 19 * u) * sin(t * 2.0 + q.ph * 1.7 - u * 3.2)) * q.s
        local ce = cos(e)
        local dx, dy = -cos(a) * ce, sin(a) * ce                 -- repere (avant, droite)
        local l = LB * q.l * kl
        x, y, z = x + (fx * dx + rx * dy) * l, y + (fy * dx + ry * dy) * l, z + sin(e) * l
        Pt3(out, k, x, y, z)
    end
end
local function Bez(B, C, T, out)
    local bx, by, bz, cx, cy, cz, tx, ty, tz = B.x, B.y, B.z, C.x, C.y, C.z, T.x, T.y, T.z
    for k = 0, NB do
        local u = k / NB
        local a, b, c = (1 - u) * (1 - u), 2 * u * (1 - u), u * u
        Pt3(out, k, bx * a + cx * b + tx * c, by * a + cy * b + ty * c, bz * a + cz * b + tz * c)
    end
end
-- M1 : pointe et point de controle, dans le repere du joueur (avant, droite, haut), w = poids du coup, u = temps du coup
-- chaque coup : duree, queues concernees
local COUPS = {
    { dur = 0.62, frappe = 0.17 }, { dur = 0.62, frappe = 0.17 }, { dur = 0.72, frappe = 0.24 }, { dur = 1.05, frappe = 0.36 },
}
P.COUPS_CL = COUPS
local function Coup(n, q, u)
    -- rend w, T{f,r,h}, C{f,r,h}
    if n == 1 or n == 2 then
        local cote = n == 1 and 1 or -1
        if q.s ~= cote then return 0 end
        local m = floor((q.i - 1) % 3)                              -- 0 basse, 1 milieu, 2 haute
        local k = L(0.02 + 0.03 * m, 0.22 + 0.03 * m, u)
        local an = rad(168 - 250 * k)                                -- de l'arriere vers l'avant puis de l'autre cote
        local ray = 128 + 14 * m + 26 * sin(pi * k)
        local h = 66 - 22 * m * 0.5 + 26 * (1 - k) - 18 * k + m * 10
        local w = L(0, 0.05, u) * (1 - L(0.30 + 0.03 * m, 0.60, u))
        local an2 = an + rad(34)
        return w, { cos(an) * ray, sin(an) * ray * cote, h }, { cos(an2) * ray * 0.62, sin(an2) * ray * 0.62 * cote, h + 22 }
    elseif n == 3 then
        local m = floor((q.i - 1) % 3)
        if m == 0 then return 0 end
        local lev, fr = L(0, 0.13, u), L(0.14, 0.24, u)
        local w = L(0, 0.06, u) * (1 - L(0.42, 0.70, u))
        local x = -26 + 60 * lev * (1 - fr) * 0.2 + (176 - 22 * (m - 1)) * fr
        local h = 150 + 50 * lev - 198 * fr
        return w, { x, q.s * (14 + 26 * (m - 1)), max(h, 3) }, { x * 0.42, q.s * 26, 128 + 34 * lev - 26 * fr }
    else
        local arm, fr = L(0, 0.24, u), L(0.28, 0.37, u)
        local w = L(0, 0.10, u) * (1 - L(0.72, 1.05, u))
        local a = (q.i - 1) / 6 * 2 * pi + u * 5 * (1 - fr)
        local ra = 46 * (1 - fr) + 24 * fr + 34 * L(0.5, 0.9, u)
        local x = -40 - 46 * arm * (1 - fr) + (286) * fr - 70 * L(0.55, 1.0, u)
        return w, { x, cos(a) * ra, 62 + sin(a) * ra }, { x * 0.45, cos(a) * (ra * 0.5 + 34 * (1 - fr)), 64 + sin(a) * (ra * 0.5 + 34 * (1 - fr)) }
    end
end
local function NouvelEtat(ply)
    local s = { ply = ply, t0 = CurTime(), ch = {}, hist = {}, fl = {}, der = CurTime() }
    for i, q in ipairs(Q) do s.ch[i] = { p = {}, v = {}, M = {} } end
    return s
end
local CIB, CIB2 = {}, {}
local function Simuler(s, dt)
    local ply, t = s.ply, CurTime()
    local y = Angle(0, ply:EyeAngles().y, 0)
    local f = y:Forward()
    local r = Vector(f.y, -f.x, 0)
    local pel = PosOs(ply, "ValveBiped.Bip01_Pelvis")
    local vel = ply:GetVelocity()
    local mar = min(sqrt(vel.x * vel.x + vel.y * vel.y) / 420, 1)
    s.mar = (s.mar or 0) + (mar - (s.mar or 0)) * min(dt * 6, 1)
    local age = t - s.tcape
    local gr = age < 0 and 0 or (1 - exp(-5.5 * age) * cos(9 * age))                -- deploiement elastique
    local fin = s.tfin and L(0, 1.15, t - s.tfin) or 0
    s.gr, s.fin = gr, fin
    local coup, uc = s.coup, s.coup and t - s.coupT or 0
    if coup and uc > COUPS[coup].dur then coup = nil s.coup = nil end
    for i, q in ipairs(Q) do
        local c = s.ch[i]
        local m = floor((i - 1) % 3)
        local B = pel + r * (q.s * (3.0 + 1.6 * (2 - m))) - f * 6 + Z * (-3 + 2.6 * m)
        Repos(q, B, f, r, t, s.mar, CIB, max(gr, 0.05))
        local w = 0
        if coup then
            local T, C
            w, T, C = Coup(coup, q, uc)
            if w > 0 then
                local base = ply:GetPos()
                local Tw = base + f * T[1] + r * T[2] + Z * T[3]
                local Cw = base + f * C[1] + r * C[2] + Z * C[3]
                Bez(B, Cw, Tw, CIB2)
                for k = 1, NB do
                    local a, b = CIB[k], CIB2[k]
                    a[1], a[2], a[3] = a[1] + (b[1] - a[1]) * w, a[2] + (b[2] - a[2]) * w, a[3] + (b[3] - a[3]) * w
                end
            end
        end
        if fin > 0 then                                              -- elle fond et tombe
            for k = 1, NB do
                local a = CIB[k]
                a[3] = a[3] + (max(ply:GetPos().z + 2, B.z - 40) - a[3]) * fin * (0.4 + 0.6 * k / NB)
            end
        end
        c.B = B
        c.w = w
        local nsub = 2
        local h = dt / nsub
        for _ = 1, nsub do
            for k = 0, NB do
                local a = CIB[k]
                local p = c.p[k]
                if not p then
                    c.p[k], c.v[k] = { a[1], a[2], a[3] }, { 0, 0, 0 }
                elseif k == 0 then
                    p[1], p[2], p[3] = a[1], a[2], a[3]
                else
                    local u = k / NB
                    local kr = (250 - 150 * u) * (1 + 13 * w)
                    local am = 2 * sqrt(kr) * (0.42 + 0.30 * w)
                    local v = c.v[k]
                    for d = 1, 3 do
                        v[d] = v[d] + (kr * (a[d] - p[d]) - am * v[d]) * h
                        p[d] = p[d] + v[d] * h
                    end
                    -- segments : jamais plus courts que 0,55 ni plus longs que 2,3 fois
                    local o = c.p[k - 1]
                    local dx, dy, dz = p[1] - o[1], p[2] - o[2], p[3] - o[3]
                    local l = sqrt(dx * dx + dy * dy + dz * dz) + 1e-4
                    local lo, hi = LB * 0.55 * max(gr, 0.05), LB * (1.5 + 3.4 * w)
                    if l < lo or l > hi then
                        local g = (l < lo and lo or hi) / l
                        p[1], p[2], p[3] = o[1] + dx * g, o[2] + dy * g, o[3] + dz * g
                    end
                end
            end
        end
    end
    -- traces des pointes pendant les coups
    if coup then
        local e = { t = t }
        for i = 1, 6 do
            local p = s.ch[i].p[NB]
            e[i] = { p[1], p[2], p[3], s.ch[i].w }
        end
        s.hist[#s.hist + 1] = e
        if #s.hist > 60 then table.remove(s.hist, 1) end
    elseif #s.hist > 0 and t - s.hist[#s.hist].t > 0.4 then s.hist = {} end
end

-- MODELES
local function Modele(s, i)
    local c = s.ch[i]
    if IsValid(c.cs) then return c.cs end
    local cs = ClientsideModel(MDL, RENDERGROUP_OPAQUE)
    if not IsValid(cs) then return end
    cs:SetNoDraw(true)
    cs:SetRenderBounds(Vector(-400, -400, -400), Vector(400, 400, 400))
    cs.ArkC = c
    cs:AddCallback("BuildBonePositions", function(ent)
        local ch = ent.ArkC
        if not ch.mats then return end
        for b = 0, NB - 1 do
            local m = ch.mats[b]
            if m then
                local id = ent:LookupBone("q" .. b) or b
                ent:SetBoneMatrix(id, m)
            end
        end
    end)
    c.cs = cs
    return cs
end
local function Matrices(s, i)
    local c = s.ch[i]
    local gr, fin = min(max(s.gr, 0), 1.25), s.fin
    c.mats = c.mats or {}
    local N
    for k = 0, NB - 1 do
        local a, b = c.p[k], c.p[k + 1]
        -- tangente lissee
        local o = c.p[k - 1] or a
        local d = Vector(b[1] - a[1], b[2] - a[2], b[3] - a[3])
        local l = d:Length()
        d:Normalize()
        local d2 = Vector(b[1] - o[1], b[2] - o[2], b[3] - o[3])
        d2:Normalize()
        local t = (d + d2)
        t:Normalize()
        if not N then
            N = Z - t * t.z
            if N:LengthSqr() < 0.01 then N = Vector(1, 0, 0) - t * t.x end
        else
            N = N - t * N:Dot(t)
        end
        N:Normalize()
        local m = c.mats[k] or Matrix()
        c.mats[k] = m
        m:Identity()
        m:SetTranslation(Vector(a[1], a[2], a[3]))
        m:SetAngles(t:AngleEx(N))
        local st = l / LB
        local ep = gr * (1 - 0.92 * fin) / sqrt(max(st, 0.4)) * (1 + 0.035 * sin(CurTime() * 3.1 + i + k * 0.9))          -- la bave gonfle / s'amincit
        m:Scale(Vector(st, ep, ep))
    end
end
-- FILM DE BAVE : copie du joueur, os grossis, matiere translucide brillante
local GROS = { Head = 1.09, Neck = 1.10, Spine = 1.11, Pelvis = 1.12, Thigh = 1.16, Calf = 1.18, UpperArm = 1.20, Forearm = 1.22, Clavicle = 1.12, Hand = 1.10, Foot = 1.14, Toe = 1.10 }
local function Gel(s)
    local ply = s.ply
    if IsValid(s.gel) and s.gel:GetModel() == ply:GetModel() then return s.gel end
    if IsValid(s.gel) then s.gel:Remove() end
    local cs = ClientsideModel(ply:GetModel(), RENDERGROUP_TRANSLUCENT)
    if not IsValid(cs) then return end
    cs:SetNoDraw(true)
    cs:SetMaterial("slayn/arkaia/arkaia_saiken/partiel/sk_gel")
    cs.ArkS = s
    cs:AddCallback("BuildBonePositions", function(ent, n)
        local st = ent.ArkS
        local pl = st and st.ply
        if not IsValid(pl) then return end
        local pc = ARK_SAIKEN.CorpsVisible and ARK_SAIKEN.CorpsVisible(pl)
        if IsValid(pc) then pl = pc end
        for b = 0, (n or ent:GetBoneCount()) - 1 do
            local m = pl:GetBoneMatrix(b)
            if m then
                local nom = ent:GetBoneName(b) or ""
                local g = 1.10
                for kn, v in pairs(GROS) do if string.find(nom, kn, 1, true) then g = v break end end
                local k = 1 + (g - 1) * st.kgel * (1 + 0.18 * sin(CurTime() * 2.6 + b))
                m:Scale(Vector(1 + (k - 1) * 0.25, k, k))
                ent:SetBoneMatrix(b, m)
            end
        end
    end)
    s.gel = cs
    return cs
end
local function Oter(s)
    for _, c in ipairs(s.ch) do if IsValid(c.cs) then c.cs:Remove() end end
    if IsValid(s.gel) then s.gel:Remove() end
end

-- ================================================================== RENDU
-- 1. opaque : queues ; 2. translucide : film, coulures, bulles, traces (K.Ambiance chaine)
local dernier = 0
hook.Add("PreRender", "ArkSaiken_Partiel", function()
    local t = CurTime()
    for ply, s in pairs(ET) do
        if not IsValid(ply) or not ply:Alive() or (s.tfin and t - s.tfin > 1.3) then
            Oter(s)
            ET[ply] = nil
        end
    end
end)
hook.Add("PostDrawOpaqueRenderables", "ArkSaiken_PartielQueues", function(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local t = CurTime()
    for ply, s in pairs(ET) do
        if IsValid(ply) and t >= s.tcape - 0.02 then
            if s.img ~= FrameNumber() then
                s.img = FrameNumber()
                local dt = math.Clamp(t - s.der, 0.001, 0.05)
                s.der = t
                local ok, err = pcall(Simuler, s, dt)
                if not ok and not s.err then s.err = true print("[ark_saiken] partiel " .. tostring(err)) end
            end
        end
    end
end)
-- 08/12 (optimisation) : points et options de la coulure dans des tables reutilisees (K.Tube les lit sans les garder), memes valeurs
local CPTS = {}
for i = 1, 8 do CPTS[i] = { 0, 0, 0, 0, 1 } end
local COUL_O = { c = BLANC, a = 0.9, ns = 7, ou = 0, eu = 24 }
local function Coulure(p, l, ep, t, g, cam)                           -- fil de bave qui pend, goutte au bout
    local bal = 0.10 * sin(t * 2.1 + g)
    for i = 0, 7 do
        local u = i / 7
        local e = CPTS[i + 1]
        e[1], e[2], e[3], e[4] = p.x + bal * l * u * u, p.y + 0.08 * l * u * u * cos(t * 1.7 + g), p.z - l * u, ep * ((1 - u) ^ 1.6 + 0.18 + 0.95 * exp(-((u - 0.93) / 0.07) ^ 2))
    end
    COUL_O.ou = -t * 0.4 + g
    K.Tube(CPTS, cam, COUL_O)
end

-- ================================================================== MANTEAU V1 (v7, 26/11 : tete serree + antennes de limace ; 25/11 : « Le manteau es pas beau et il fluctue pas comme du chakra stp check comment il es sur le jeux ») : comme dans Storm
-- le corps reste visible et TEINTE, bord fin lumineux, stries qui coulent, langues de chakra qui montent de la silhouette, meches, petits bouts qui flottent ; 6 queues striees qui ondulent
local DC = include("ark_saiken/partiel/donnees_coque.lua")
local NV = #DC.v
local VX, VY, VZ, WX, WY, WZ, TU, TV = {}, {}, {}, {}, {}, {}, {}, {}
local FX, FY, FZ, FA = {}, {}, {}, {}                                    -- coque de langues
-- 06/12 (optimisation) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local BM = {}
for b = 1, #DC.os do BM[b] = {} end
-- position de repos de chaque sommet : sert de repere au bruit (colle au corps)
local RX, RY, RZ, OR, TC2, HW = {}, {}, {}, {}, {}, {}
local HTETE = 0
for i = 1, NV do
    local d = DC.v[i]
    local x, y, z, wt = 0, 0, 0, 0
    for k = 1, #d, 8 do
        local R, w = DC.rep[d[k]], d[k + 1]
        local a, b, c = d[k + 2], d[k + 3], d[k + 4]
        x = x + w * (R[1] * a + R[2] * b + R[3] * c + R[4])
        y = y + w * (R[5] * a + R[6] * b + R[7] * c + R[8])
        z = z + w * (R[9] * a + R[10] * b + R[11] * c + R[12])
        if string.find(DC.os[d[k]], "Head") then wt = wt + w end
    end
    RX[i], RY[i], RZ[i] = x, y, z
    OR[i] = wt
end
do
    local z = 0
    for i = 1, NV do if OR[i] < 0.5 and RZ[i] > z then z = RZ[i] end end
    HTETE = z + 8                                                        -- au-dessus : les oreilles
    for i = 1, NV do HW[i] = math.Clamp((OR[i] - 0.3) / 0.6, 0, 1) OR[i] = 0 end                                      -- 26/11 : plus d'oreilles (antennes)
    for i = 1, NV do
        TU[i] = (RY[i] + 0.75 * RX[i]) * 0.030
        TC2[i] = RZ[i] * 0.0165
    end
end
local PRQ = DC.queue.profil
local function Profil(u)
    for i = 2, #PRQ - 1 do
        if u <= PRQ[i + 1][1] then
            local a, b = PRQ[i], PRQ[i + 1]
            local k = math.Clamp((u - a[1]) / (b[1] - a[1]), 0, 1)
            return (a[2] + (b[2] - a[2]) * k)
        end
    end
    return 0
end
local IHEAD = 7
for b, nom in ipairs(DC.os) do if nom == "ValveBiped.Bip01_Head1" then IHEAD = b end end
local KQ = 0.50                                                        -- queue Storm 118 u -> petites queues
-- bruit de flamme : monte le long du corps (0..1)
local function Flamme(x, y, z, t)
    local a = sin(z * 0.125 - t * 3.6 + x * 0.21)
    local b = sin(z * 0.205 - t * 6.1 + y * 0.27 + 1.8 * a)
    local c = sin(x * 0.34 - y * 0.29 + z * 0.095 - t * 4.4 + 1.2 * b)
    return 0.5 + 0.28 * b + 0.22 * c
end
-- VOILE : champ (rouge = corps + queues, vert = air qui tremble, bleu = bord de la coque) puis shader ark_chakra
local M_CH
local function InitCh()
    if M_CH ~= nil then return M_CH end
    local mt = Material("slayn/arkaia/arkaia_saiken/fx/sk_flamme")
    if not mt or mt:IsError() then M_CH = false print("[ark_saiken] shader absent") return false end
    mt:SetTexture("$texture1", render.GetScreenEffectTexture(1))
    M_CH = mt
    return mt
end
function P.Voile(fn, o, cam)
    if ARK_MOCK_FLAMME then ARK_MOCK_FLAMME(fn, o) return end
    local mt = InitCh()
    if not mt then return end
    local sw, sh = ScrW(), ScrH()
    local a = o.a
    local ea = EyeAngles()
    local av, up = ea:Forward(), ea:Up()
    local pf = (a - cam):Dot(av)
    if pf < 40 then a = a + av * (40 - pf) end
    local s0, s1, s2 = a:ToScreen(), (a + up * 40):ToScreen(), (a + o.d * 40):ToScreen()
    local ppu = sqrt((s1.x - s0.x) ^ 2 + (s1.y - s0.y) ^ 2) / 40
    local dx, dy = (s2.x - s0.x) / (40 * ppu), (s2.y - s0.y) / (40 * ppu)
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.35 then dy = dy - (0.35 - l) l = sqrt(dx * dx + dy * dy) end
    dx, dy = dx / l, dy / l
    render.UpdateScreenEffectTexture(0)                      -- fond
    render.Clear(0, 0, 0, 255, false, false)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX)
    local ok, err = pcall(fn)
    render.OverrideBlend(false)
    if not ok and not P.ErrVoile then P.ErrVoile = true print("[ark_saiken] voile " .. tostring(err)) end
    render.UpdateScreenEffectTexture(1)                      -- champ
    mt:SetFloat("$c0_x", s0.x / sw) mt:SetFloat("$c0_y", s0.y / sh) mt:SetFloat("$c0_z", sh / (ppu * o.u)) mt:SetFloat("$c0_w", sw / sh)
    mt:SetFloat("$c1_x", dx) mt:SetFloat("$c1_y", dy) mt:SetFloat("$c1_z", (CurTime() % 1000) * (o.vit or 1)) mt:SetFloat("$c1_w", o.lon * ppu / sh)
    mt:SetFloat("$c2_x", o.ero or 0.8) mt:SetFloat("$c2_y", 0) mt:SetFloat("$c2_z", (o.dis or 2) * ppu / sh) mt:SetFloat("$c2_w", o.halo or 0.2)
    mt:SetFloat("$c3_x", o.hc[1] / 255) mt:SetFloat("$c3_y", o.hc[2] / 255) mt:SetFloat("$c3_z", o.hc[3] / 255) mt:SetFloat("$c3_w", o.g or 0)
    render.SetMaterial(mt)
    -- 4 pixels de debord : sinon les echantillons MSAA du bord restent noirs
    local ex, ey, u0, v0, u1, v1 = 1 + 8 / sw, 1 + 8 / sh, -3.5 / sw, -3.5 / sh, 1 + 4.5 / sw, 1 + 4.5 / sh
    mesh.Begin(MATERIAL_QUADS, 1)
    PO(-ex, -ey, 0) TC(0, u0, v1) CO(255, 255, 255, 255) AV()
    PO(ex, -ey, 0) TC(0, u1, v1) CO(255, 255, 255, 255) AV()
    PO(ex, ey, 0) TC(0, u1, v0) CO(255, 255, 255, 255) AV()
    PO(-ex, ey, 0) TC(0, u0, v0) CO(255, 255, 255, 255) AV()
    mesh.End()
end
-- 08/12 (optimisation, 2e passe du manteau). Le cout etait aux 3/4 dans les appels C de dessin (4 par sommet, ~41 000 sommets par
-- manteau et par image) ; ce qui change, sans toucher a l'image :
-- * QUEUES et ANTENNES en BANDES de triangles (MATERIAL_TRIANGLE_STRIP, comme le Futon) : par anneau B0 A0 B1 A1 ... B12 A12, soit
--   les MEMES triangles que MATERIAL_QUADS (qui coupe chaque quad (A_k, B_k, B_k+1, A_k+1) en (0,1,2) (0,2,3) : diagonale A_k - B_k+1),
--   dans le MEME ordre ; deux sommets doubles relient deux bandes (triangles vides, aucun pixel). sk_blanc et sk_chst sont $nocull :
--   le sens des triangles ne compte pas. 4 926 sommets par passe au lieu de 8 448 (3 passes) ;
-- * CORPS en bandes aussi (2 passes), dans l'ordre de la liste D.t : 6 260 sommets par passe au lieu de 7 842 (voir BSI) ;
-- * manteau entierement HORS DE L'ECRAN (boite de tous ses sommets et des traces derriere la camera, ou projetee hors de l'ecran a plus
--   de 32 px) : ni profondeur, ni voile. Le champ du voile ne contient que ce qui est a l'ecran : il serait noir. La lueur reste ;
-- * aucune allocation par image : bulles, normales, antennes, fresnel, traces et options du voile dans des tableaux du fichier,
--   fonctions de dessin au niveau du fichier (avant : 5 fermetures et ~250 tables par image et par manteau) ; dans Dessin, coulures,
--   options des bulles et sprites dans des tables reutilisees ;
-- * ce qui ne depend que de l'anneau (u, profil, pente, cos / sin et texture des 13 sommets) calcule une fois : memes expressions.
-- Preuve hors jeu (lupa, 3 regimes) : memes triangles, memes doubles, meme ordre, images de pres identiques.
local NRQ, NSQ = 22, 12
local NS1 = NSQ + 1
local RAN, RCA, RSA, RAN3, RTU = {}, {}, {}, {}, {}                     -- par sommet d'un anneau
for m = 0, NSQ do
    local an = m / NSQ * 2 * pi
    RAN[m], RCA[m], RSA[m], RAN3[m], RTU[m] = an, cos(an), sin(an), an * 3, an / 6.2832
end
local QU, QK, QFR, QPR, QINC, QTV, QTVA = {}, {}, {}, {}, {}, {}, {}      -- par anneau
for j = 0, NRQ do
    local u = j / NRQ
    local k = min(floor(u * NB), NB - 1)
    local pr, pr2 = Profil(u), Profil(min(u + 0.03, 1))
    QU[j], QK[j], QFR[j], QPR[j] = u, k, u * NB - k, pr
    QINC[j] = math.Clamp((pr - pr2) * KQ / (0.03 * NB * LB), -2, 2)
    QTV[j], QTVA[j] = -u * 0.62, -u * 0.30
end
for i = 1, NV do TV[i] = TC2[i] end                                      -- avant : recopie a chaque image (jamais lue pour le corps)
-- tubes : 6 queues puis les antennes, (NRQ + 1) x (NSQ + 1) sommets chacun, apres les NV sommets du corps
local NTUBE = 6 + (DC.antennes and #DC.antennes or 0)
local GQ = {}
for i = 1, NTUBE do GQ[i] = NV + (i - 1) * (NRQ + 1) * NS1 end
-- ordre des sommets des bandes (meme pour les 3 passes)
local SI, NSI = {}, 0
do
    local der = 0
    for i = 1, NTUBE do
        for j = 0, NRQ - 1 do
            local a = GQ[i] + j * NS1 + 1                                   -- A0 : anneau j
            local b = a + NS1                                               -- B0 : anneau j + 1
            if der > 0 then SI[NSI + 1], SI[NSI + 2] = der, b NSI = NSI + 2 end
            for k = 0, NSQ do SI[NSI + 1], SI[NSI + 2] = b + k, a + k NSI = NSI + 2 end
            der = a + NSQ
        end
    end
end
-- corps : la liste de triangles D.t est deja rangee en suites de triangles voisins. Chaque suite devient une bande (le triangle
-- suivant contient les 2 derniers sommets de la bande), dans l'ORDRE de D.t ; 1er triangle d'une suite tourne pour la plus longue
-- suite ; deux sommets doubles entre deux suites. 6 260 sommets par passe au lieu de 7 842, memes triangles, meme ordre.
local BSI, NBSI = {}, 0
do
    local T, nt = DC.t, #DC.t / 3
    local i, der = 0, 0
    while i < nt do
        local t1, t2, t3 = T[3 * i + 1], T[3 * i + 2], T[3 * i + 3]
        local best, fin = nil, -1
        for rot = 0, 2 do
            local a, b, c = t1, t2, t3
            if rot == 1 then a, b, c = t2, t3, t1 elseif rot == 2 then a, b, c = t3, t1, t2 end
            local x, y, j = b, c, i + 1
            while j < nt do
                local u1, u2, u3 = T[3 * j + 1], T[3 * j + 2], T[3 * j + 3]
                if u1 == u2 or u2 == u3 or u1 == u3 then break end
                local z
                if (u1 == x and u2 == y) or (u1 == y and u2 == x) then z = u3
                elseif (u2 == x and u3 == y) or (u2 == y and u3 == x) then z = u1
                elseif (u1 == x and u3 == y) or (u1 == y and u3 == x) then z = u2
                else break end
                x, y, j = y, z, j + 1
            end
            if j > fin then best, fin = { a, b, c }, j end
        end
        if der > 0 then BSI[NBSI + 1], BSI[NBSI + 2] = der, best[1] NBSI = NBSI + 2 end
        BSI[NBSI + 1], BSI[NBSI + 2], BSI[NBSI + 3] = best[1], best[2], best[3]
        NBSI = NBSI + 3
        local x, y = best[2], best[3]
        for j = i + 1, fin - 1 do
            local u1, u2, u3 = T[3 * j + 1], T[3 * j + 2], T[3 * j + 3]
            local z = (u1 ~= x and u1 ~= y) and u1 or (u2 ~= x and u2 ~= y) and u2 or u3
            NBSI = NBSI + 1
            BSI[NBSI] = z
            x, y = y, z
        end
        der = BSI[NBSI]
        i = fin
    end
end
local BU1, BU2, BU3 = {}, {}, {}                                         -- bulles : sommet, amplitude, rayon
local BL = {}                                                            -- fresnel par sommet
local PTX, PTY, PTZ = {}, {}, {}                                         -- axe d'une antenne
local HX, HY, HZ, HR, HA, H6, H7, H8 = {}, {}, {}, {}, {}, {}, {}, {}    -- points d'une trace
-- etat de l'image en cours, lu par les fonctions de dessin (P.Manteau n'est jamais reentrant)
local D_RV, D_DQ, D_CS, D_S, D_T, D_CX, D_CY, D_CZ = 0, 0, 0, nil, 0, 0, 0, 0
local VO = { u = 42, ero = 0.94, vit = 1.15, dis = 1.6, halo = 0.30, hc = { 168, 152, 255 }, chakra = true, bruit = "sk_bruit", degr = "sk_degr" }
local C_LUEUR = { 150, 138, 240 }
local HUGE = math.huge

-- 1. os (26/11 : ceux du corps proxy quand une anim de Kyubi joue, sinon ceux du joueur)
local function OsManteau(ply, f, r)
    local src = ARK_SAIKEN.CorpsVisible and ARK_SAIKEN.CorpsVisible(ply)
    if not IsValid(src) then src = ply end
    for b, nom in ipairs(DC.os) do
        local M = BM[b]
        local id = src.LookupBone and src:LookupBone(nom)
        local m = id and src.GetBoneMatrix and src:GetBoneMatrix(id)
        if m and m.Unpack then
            M[1], M[2], M[3], M[4], M[5], M[6], M[7], M[8], M[9], M[10], M[11], M[12] = m:Unpack()
        else
            local R = DC.rep[b]
            local p = ply:GetPos()
            for c = 0, 3 do
                local k1, k2 = R[1 + c], R[5 + c]
                M[1 + c], M[5 + c], M[9 + c] = f.x * k1 - r.x * k2, f.y * k1 - r.y * k2, R[9 + c]
            end
            M[4], M[8], M[12] = M[4] + p.x, M[8] + p.y, M[12] + p.z
        end
    end
end
-- corps : peau (os ponderes), flamme, gonflement, puis bulles qui gonflent a la surface et eclatent
local function Corps(t, puls, gonf, f, r, tvx, tvy, tvz)
    for k = 1, 5 do
        local per = 0.55 + 0.5 * H(k, 61)
        local cy = floor(t / per + H(k, 62))
        local u = (t / per + H(k, 62)) % 1
        BU1[k], BU2[k], BU3[k] = 1 + floor(H(k * 31 + cy % 97, 63) * NV), 2.2 * sin(pi * u ^ 0.7) * (u < 0.86 and 1 or (1 - u) / 0.14), 8 + 10 * H(k, 64)
    end
    local DV = DC.v
    for i = 1, NV do
        local d = DV[i]
        local x, yy, z, nx, ny, nz = 0, 0, 0, 0, 0, 0
        for k = 1, #d, 8 do
            local M, w = BM[d[k]], d[k + 1]
            local a, b, c, e, g, h = d[k + 2], d[k + 3], d[k + 4], d[k + 5], d[k + 6], d[k + 7]
            x = x + w * (M[1] * a + M[2] * b + M[3] * c + M[4])
            yy = yy + w * (M[5] * a + M[6] * b + M[7] * c + M[8])
            z = z + w * (M[9] * a + M[10] * b + M[11] * c + M[12])
            nx = nx + w * (M[1] * e + M[2] * g + M[3] * h)
            ny = ny + w * (M[5] * e + M[6] * g + M[7] * h)
            nz = nz + w * (M[9] * e + M[10] * g + M[11] * h)
        end
        local l = 1 / (sqrt(nx * nx + ny * ny + nz * nz) + 1e-6)
        nx, ny, nz = nx * l, ny * l, nz * l
        local fl = Flamme(RX[i], RY[i], RZ[i], t)
        local o = OR[i]
        if o > 0 then                                                    -- oreilles : longues meches qui ondulent
            local w1, w2 = sin(t * 5.2 - o * 2.6 + RY[i]), sin(t * 4.1 - o * 2.2 + 1.3)
            local q = o * o * 2.4
            x, yy, z = x + r.x * w1 * q + f.x * (w2 * q * 0.8 - o * 1.5) + tvx * o * 0.7, yy + r.y * w1 * q + f.y * (w2 * q * 0.8 - o * 1.5) + tvy * o * 0.7, z + o * 7.5 + o * 1.2 * sin(t * 3.3) + tvz * o * 0.4
        end
        WX[i], WY[i], WZ[i] = nx, ny, nz
        local e = (-0.55 + 1.35 * (fl - 0.45) * puls) * gonf - 3.2 * (1 - gonf)
        if HW[i] > 0 then e = e + (max(e, 0.12 + 0.25 * (fl - 0.45)) - e) * HW[i] end   -- tete : ne rentre jamais dans la tete du joueur
        VX[i], VY[i], VZ[i] = x + nx * e, yy + ny * e, z + nz * e
    end
    for k = 1, 5 do
        local q1, q2, q3 = BU1[k], BU2[k], BU3[k]
        local q33 = q3 * 3
        local cx0, cy0, cz0 = VX[q1], VY[q1], VZ[q1]
        for i = 1, NV do
            local dx, dy, dz = VX[i] - cx0, VY[i] - cy0, VZ[i] - cz0
            local d2 = dx * dx + dy * dy + dz * dz
            if d2 < q33 then
                local e = q2 * exp(-d2 / q3) * gonf
                VX[i], VY[i], VZ[i] = VX[i] + WX[i] * e, VY[i] + WY[i] * e, VZ[i] + WZ[i] * e
            end
        end
    end
end
-- 2. queues : volume strie, bosses de chakra qui filent vers la pointe, section qui bat
local function Queues(s, t, puls)
    local n = NV
    local G = max(min(s.gr, 1.15), 0.02)
    local F = 1 - 0.9 * s.fin
    local PU = 0.94 + 0.06 * puls
    for i = 1, 6 do
        local c = s.ch[i]
        local cp = c.p
        local n1, n2, n3, nok = 0, 0, 0, false
        local tot = 0
        for k = 0, NB - 1 do
            local a, b = cp[k], cp[k + 1]
            tot = tot + sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2 + (b[3] - a[3]) ^ 2)
        end
        local et = max(1 / sqrt(max(tot / (NB * LB), 0.5)), 0.78)
        -- fouettement rapide (le chakra n'est jamais fixe) : onde qui file vers la pointe
        local on = (c.w or 0) < 0.3 and 1 or 0.35
        local i031, sg = i * 0.31, (i % 2 == 0 and 1 or -1)
        c.som = c.som or {}
        for j = 0, NRQ do
            local u, k, fr = QU[j], QK[j], QFR[j]
            -- courbe lisse (Catmull-Rom)
            local p0, p1, p2, p3 = cp[max(k - 1, 0)], cp[k], cp[k + 1], cp[min(k + 2, NB)]
            local a, b, e, g = p0[1], p1[1], p2[1], p3[1]
            local x, tx = 0.5 * (2 * b + (e - a) * fr + (2 * a - 5 * b + 4 * e - g) * fr * fr + (3 * b - a - 3 * e + g) * fr * fr * fr), (e - a) + 2 * (2 * a - 5 * b + 4 * e - g) * fr + 3 * (3 * b - a - 3 * e + g) * fr * fr
            a, b, e, g = p0[2], p1[2], p2[2], p3[2]
            local yy, ty = 0.5 * (2 * b + (e - a) * fr + (2 * a - 5 * b + 4 * e - g) * fr * fr + (3 * b - a - 3 * e + g) * fr * fr * fr), (e - a) + 2 * (2 * a - 5 * b + 4 * e - g) * fr + 3 * (3 * b - a - 3 * e + g) * fr * fr
            a, b, e, g = p0[3], p1[3], p2[3], p3[3]
            local z, tz = 0.5 * (2 * b + (e - a) * fr + (2 * a - 5 * b + 4 * e - g) * fr * fr + (3 * b - a - 3 * e + g) * fr * fr * fr), (e - a) + 2 * (2 * a - 5 * b + 4 * e - g) * fr + 3 * (3 * b - a - 3 * e + g) * fr * fr
            local q = 1 / (sqrt(tx * tx + ty * ty + tz * tz) + 1e-5)
            tx, ty, tz = tx * q, ty * q, tz * q
            if not nok then
                if abs(tz) < 0.9 then n1, n2, n3 = ty, -tx, 0 else n1, n2, n3 = 1, 0, 0 end
                nok = true
            end
            local dd = n1 * tx + n2 * ty + n3 * tz
            local ux, uy, uz = n1 - tx * dd, n2 - ty * dd, n3 - tz * dd
            q = 1 / (sqrt(ux * ux + uy * uy + uz * uz) + 1e-5)
            ux, uy, uz = ux * q, uy * q, uz * q
            n1, n2, n3 = ux, uy, uz
            local wx, wy, wz = ty * uz - tz * uy, tz * ux - tx * uz, tx * uy - ty * ux
            local la1, la2 = on * 4.2 * u ^ 1.5 * sin(u * 8.5 - t * 7.4 + i * 1.9), on * 3.4 * u ^ 1.4 * sin(u * 7.1 - t * 6.3 + i * 2.7 + 1.1)
            x, yy, z = x + ux * la1 + wx * la2, yy + uy * la1 + wy * la2, z + uz * la1 + wz * la2
            local pr = QPR[j]
            local bos = 1 + 0.17 * sin(u * 10.5 - t * 8.2 + i * 1.7) * min(u * 4, 1)
            local rr = (pr * KQ * bos + (u < 0.98 and 0.35 or 0)) * et * G * F * PU
            local inc = QINC[j]
            local an0 = u * 2.2 + t * 0.9 * sg
            local s1 = c.som[j] or {}
            c.som[j] = s1
            s1[1], s1[2], s1[3], s1[4], s1[5], s1[6], s1[7] = x, yy, z, rr, tx, ty, tz
            local h13, tv, pointe = u * 13 - t * 5, QTV[j], u > 0.985
            for m = 0, NSQ do
                local ca, sa = RCA[m], RSA[m]
                local nx, ny, nz = ux * ca + wx * sa, uy * ca + wy * sa, uz * ca + wz * sa
                local w = rr * (1 + 0.15 * cos(2 * (RAN[m] - an0)) + 0.06 * sin(h13 + RAN3[m] + i))
                n = n + 1
                VX[n], VY[n], VZ[n] = x + nx * w, yy + ny * w, z + nz * w
                nx, ny, nz = nx + tx * inc, ny + ty * inc, nz + tz * inc
                if pointe then nx, ny, nz = tx, ty, tz end
                local l = 1 / sqrt(nx * nx + ny * ny + nz * nz)
                WX[n], WY[n], WZ[n] = nx * l, ny * l, nz * l
                TU[n], TV[n] = RTU[m] + i031, tv
            end
        end
    end
    return n
end
-- ANTENNES de limace (26/11, « faut que ce soit des antennes et pas des oreilles ») : 2 tiges qui ondulent, petit bout arrondi
local function Antennes(s, n, t, puls, f, r, tvx, tvy, tvz)
    if not DC.antennes then return n end
    local fx, fy, rx, ry = f.x, f.y, r.x, r.y
    local HB = BM[IHEAD]
    local LA = 13 * max(min(s.gr, 1), 0.05) * (1 - 0.9 * s.fin)
    for ia, A in ipairs(DC.antennes) do
        local bx = HB[1] * A[1] + HB[2] * A[2] + HB[3] * A[3] + HB[4]
        local by = HB[5] * A[1] + HB[6] * A[2] + HB[7] * A[3] + HB[8]
        local bz = HB[9] * A[1] + HB[10] * A[2] + HB[11] * A[3] + HB[12]
        local dx, dy, dz = HB[1] * A[4] + HB[2] * A[5] + HB[3] * A[6], HB[5] * A[4] + HB[6] * A[5] + HB[7] * A[6], HB[9] * A[4] + HB[10] * A[5] + HB[11] * A[6]
        local q = 1 / (sqrt(dx * dx + dy * dy + dz * dz) + 1e-5)
        dx, dy, dz = dx * q, dy * q, dz * q
        for j = 0, NRQ do
            local u = QU[j]
            local l = LA * u
            local k2 = u * u * LA / 13
            local w1 = 2.0 * k2 * sin(t * 2.6 + ia * 2.3 - u * 2.8)        -- ondule sur le cote
            local w2 = 1.5 * k2 * sin(t * 1.9 + ia * 1.1 - u * 2.2)        -- et d'avant en arriere
            PTX[j] = bx + dx * l + fx * (2.4 * k2 + w2) + rx * w1 + tvx * u * u * 0.5
            PTY[j] = by + dy * l + fy * (2.4 * k2 + w2) + ry * w1 + tvy * u * u * 0.5
            PTZ[j] = bz + dz * l - 1.0 * k2 + 0.5 * k2 * sin(t * 3.1 + ia) + tvz * u * u * 0.4
        end
        local n1, n2, n3, nok = 0, 0, 0, false
        local ia05 = ia * 0.5
        for j = 0, NRQ do
            local u = QU[j]
            local ja, jb = max(j - 1, 0), min(j + 1, NRQ)
            local tx, ty, tz = PTX[jb] - PTX[ja], PTY[jb] - PTY[ja], PTZ[jb] - PTZ[ja]
            q = 1 / (sqrt(tx * tx + ty * ty + tz * tz) + 1e-5)
            tx, ty, tz = tx * q, ty * q, tz * q
            if not nok then
                if abs(tz) < 0.9 then n1, n2, n3 = ty, -tx, 0 else n1, n2, n3 = 1, 0, 0 end
                nok = true
            end
            local dd = n1 * tx + n2 * ty + n3 * tz
            local ux, uy, uz = n1 - tx * dd, n2 - ty * dd, n3 - tz * dd
            q = 1 / (sqrt(ux * ux + uy * uy + uz * uz) + 1e-5)
            ux, uy, uz = ux * q, uy * q, uz * q
            n1, n2, n3 = ux, uy, uz
            local wx, wy, wz = ty * uz - tz * uy, tz * ux - tx * uz, tx * uy - ty * ux
            -- tige fine qui s'affine, petit bout arrondi (oeil de limace)
            local rr = (1.30 - 0.50 * u + 0.30 * exp(-((u - 0.88) / 0.07) ^ 2)) * (u > 0.93 and sqrt(max(1 - ((u - 0.93) / 0.07) ^ 2, 0)) or 1)
            rr = rr * (0.94 + 0.06 * puls) * min(LA / 4, 1)
            local px, py, pz, tv, pointe = PTX[j], PTY[j], PTZ[j], QTVA[j], u > 0.985
            for m = 0, NSQ do
                local ca, sa = RCA[m], RSA[m]
                local nx, ny, nz = ux * ca + wx * sa, uy * ca + wy * sa, uz * ca + wz * sa
                n = n + 1
                VX[n], VY[n], VZ[n] = px + nx * rr, py + ny * rr, pz + nz * rr
                if pointe then nx, ny, nz = tx, ty, tz end
                WX[n], WY[n], WZ[n] = nx, ny, nz
                TU[n], TV[n] = RTU[m] + ia05, tv
            end
        end
    end
    return n
end
-- tout le manteau hors de l'ecran ? Boite de ses n sommets (+ rubans des traces, 11 u au plus autour des pointes) : 8 coins derriere
-- la camera, ou tous devant et leur projection (EyeAngles / ToScreen, comme le voile) a plus de 32 px du bord. Sinon : on dessine.
local function HorsEcran(n, s, cam)
    local x0, y0, z0, x1, y1, z1 = HUGE, HUGE, HUGE, -HUGE, -HUGE, -HUGE
    for j = 1, n do
        local x, y, z = VX[j], VY[j], VZ[j]
        if x < x0 then x0 = x end
        if x > x1 then x1 = x end
        if y < y0 then y0 = y end
        if y > y1 then y1 = y end
        if z < z0 then z0 = z end
        if z > z1 then z1 = z end
    end
    local h = s.hist
    local nh = #h
    if nh > 3 then
        for j = max(1, nh - 18), nh do
            local e = h[j]
            for i = 1, 6 do
                local p = e[i]
                local x, y, z = p[1], p[2], p[3]
                if x - 12 < x0 then x0 = x - 12 end
                if x + 12 > x1 then x1 = x + 12 end
                if y - 12 < y0 then y0 = y - 12 end
                if y + 12 > y1 then y1 = y + 12 end
                if z - 12 < z0 then z0 = z - 12 end
                if z + 12 > z1 then z1 = z + 12 end
            end
        end
    end
    if not (x0 <= x1 and y0 <= y1 and z0 <= z1 and x1 - x0 < 1e5 and y1 - y0 < 1e5 and z1 - z0 < 1e5) then return false end
    local av = EyeAngles():Forward()
    local fx, fy, fz = av.x, av.y, av.z
    local cx, cy, cz = cam.x, cam.y, cam.z
    local derriere, devant = 0, 0
    local sx0, sy0, sx1, sy1 = HUGE, HUGE, -HUGE, -HUGE
    for c = 0, 7 do
        local x, y, z = (c % 2 == 0) and x0 or x1, (c % 4 < 2) and y0 or y1, (c < 4) and z0 or z1
        local d = (x - cx) * fx + (y - cy) * fy + (z - cz) * fz
        if d < 0 then
            derriere = derriere + 1
        elseif d > 1 then
            devant = devant + 1
            local e = Vector(x, y, z):ToScreen()
            local ex, ey = e.x, e.y
            if ex < sx0 then sx0 = ex end
            if ex > sx1 then sx1 = ex end
            if ey < sy0 then sy0 = ey end
            if ey > sy1 then sy1 = ey end
        end
    end
    if derriere == 8 then return true end
    if devant < 8 then return false end
    return sx1 < -32 or sy1 < -32 or sx0 > ScrW() + 32 or sy0 > ScrH() + 32
end
-- 3. dessin : profondeur seule, champ, shader. Corps : bandes (ordre BSI) ; tubes : bandes (ordre SI)
local function Prof()
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, NBSI - 2)
    for v = 1, NBSI do
        local j = BSI[v]
        PO(VX[j], VY[j], VZ[j]) TC(0, 0.5, 0.5) CO(255, 255, 255, 255) AV()
    end
    mesh.End()
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, NSI - 2)
    for v = 1, NSI do
        local o = SI[v]
        PO(VX[o], VY[o], VZ[o]) TC(0, 0.5, 0.5) CO(255, 255, 255, 255) AV()
    end
    mesh.End()
end
local function Som(j)
    PO(VX[j], VY[j], VZ[j])
    TC(0, 0.5, 0.5)
    CO(D_RV, 60, BL[j], 255)
    AV()
end
local function Couleur()
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, NBSI - 2)
    for v = 1, NBSI do Som(BSI[v]) end
    mesh.End()
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, NSI - 2)
    for v = 1, NSI do Som(SI[v]) end
    mesh.End()
end
-- stries qui filent le long des queues
local function Stries()
    local dq, cs = D_DQ, D_CS
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, NSI - 2)
    for v = 1, NSI do
        local o = SI[v]
        PO(VX[o], VY[o], VZ[o]) TC(0, TU[o], TV[o] + dq) CO(0, 0, cs, 255) AV()
    end
    mesh.End()
end
-- TRACES des pointes pendant les coups : rubans de chakra dans le meme voile
local function Traces()
    local s, t, cx, cy, cz = D_S, D_T, D_CX, D_CY, D_CZ
    local nh = #s.hist
    if nh <= 3 then return end
    render.SetMaterial(K.M("sk_chrb"))
    for i = 1, 6 do
        local np = 0
        local j0 = max(1, nh - 18)
        for j = j0, nh do
            local e = s.hist[j]
            local p = e[i]
            if p[4] > 0.15 then
                local u = (j - j0) / max(nh - j0, 1)
                np = np + 1
                HX[np], HY[np], HZ[np] = p[1], p[2], p[3]
                HR[np], HA[np] = 11 * u ^ 0.7 * (1 - 0.6 * L(0.04, 0.26, t - e.t)), u * (1 - L(0.05, 0.26, t - e.t))
            end
        end
        if np >= 4 then
            local ex, ey, ez
            for k = 1, np do
                local a, b = max(k - 1, 1), min(k + 1, np)
                local tx, ty, tz = HX[b] - HX[a], HY[b] - HY[a], HZ[b] - HZ[a]
                local vx, vy, vz = cx - HX[k], cy - HY[k], cz - HZ[k]
                local qx, qy, qz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
                local l = sqrt(qx * qx + qy * qy + qz * qz)
                if l < 1e-4 then qx, qy, qz = ex or 0, ey or 0, ez or 1 else qx, qy, qz = qx / l, qy / l, qz / l end
                if ex and qx * ex + qy * ey + qz * ez < 0 then qx, qy, qz = -qx, -qy, -qz end
                ex, ey, ez = qx, qy, qz
                local w = HR[k]
                H6[k], H7[k], H8[k] = qx * w, qy * w, qz * w
            end
            mesh.Begin(MATERIAL_QUADS, np - 1)
            for k = 1, np - 1 do
                local b = k + 1
                local ca, cb = HA[k], HA[b]
                PO(HX[k] - H6[k], HY[k] - H7[k], HZ[k] - H8[k]) TC(0, 0, 0.5) CO(235 * ca, 0, 120 * ca, 255) AV()
                PO(HX[k] + H6[k], HY[k] + H7[k], HZ[k] + H8[k]) TC(0, 1, 0.5) CO(235 * ca, 0, 120 * ca, 255) AV()
                PO(HX[b] + H6[b], HY[b] + H7[b], HZ[b] + H8[b]) TC(0, 1, 0.5) CO(235 * cb, 0, 120 * cb, 255) AV()
                PO(HX[b] - H6[b], HY[b] - H7[b], HZ[b] - H8[b]) TC(0, 0, 0.5) CO(235 * cb, 0, 120 * cb, 255) AV()
            end
            mesh.End()
        end
    end
end
local function DessinVoile()
    render.SetMaterial(K.M("sk_blanc"))
    Couleur()
    render.SetMaterial(K.M("sk_chst"))
    Stries()
    Traces()
end
function P.Manteau(s, cam, vie)
    if vie <= 0.02 then return end
    local ply, t = s.ply, CurTime()
    local y = Angle(0, ply:EyeAngles().y, 0)
    local f = y:Forward()
    local r = Vector(f.y, -f.x, 0)
    local age = t - s.tcape
    local gonf = (1 - exp(-6 * max(age, 0)) * cos(13 * max(age, 0))) * (1 - 0.8 * s.fin)
    -- souffle du chakra : pulsation lente + poussee pendant les coups
    local puls = 1 + 0.16 * sin(t * 2.3) + (s.coup and 0.55 * exp(-4 * (t - s.coupT)) or 0) + 1.1 * exp(-2.2 * max(age, 0))
    local vel = ply:GetVelocity()
    s.vx, s.vy, s.vz = (s.vx or 0) + (vel.x - (s.vx or 0)) * 0.18, (s.vy or 0) + (vel.y - (s.vy or 0)) * 0.18, (s.vz or 0) + (vel.z - (s.vz or 0)) * 0.18
    local tvx, tvy, tvz = math.Clamp(-s.vx * 0.020, -9, 9), math.Clamp(-s.vy * 0.020, -9, 9), math.Clamp(-s.vz * 0.016, -6, 6)
    OsManteau(ply, f, r)
    Corps(t, puls, gonf, f, r, tvx, tvy, tvz)
    local n = Antennes(s, Queues(s, t, puls), t, puls, f, r, tvx, tvy, tvz)
    -- rejet en vue principale seulement (comme cl_sk.lua : pas dans un reflet ou une camera) ; ARK_SAIKEN_REJET = false le coupe
    if not (ARK_SAIKEN_REJET ~= false and render.GetRenderTarget() == nil and HorsEcran(n, s, cam)) then
        local cx, cy, cz = cam.x, cam.y, cam.z
        for j = 1, NV do
            local vx, vy, vz = cx - VX[j], cy - VY[j], cz - VZ[j]
            local q = 1 / sqrt(vx * vx + vy * vy + vz * vz)
            local fr = 1 - min(abs(WX[j] * vx + WY[j] * vy + WZ[j] * vz) * q, 1)
            BL[j] = 255 * min(fr * fr * 0.95 * vie + 0.02, 1)
        end
        for j = NV + 1, n do
            local vx, vy, vz = cx - VX[j], cy - VY[j], cz - VZ[j]
            local q = 1 / sqrt(vx * vx + vy * vy + vz * vz)
            local fr = 1 - min(abs(WX[j] * vx + WY[j] * vy + WZ[j] * vz) * q, 1)
            BL[j] = 255 * min(fr * fr * 0.85 * vie + 0.02, 1)
        end
        D_RV, D_DQ, D_CS, D_S, D_T, D_CX, D_CY, D_CZ = 255 * min(vie, 1), t * 0.95, 150 * vie, s, t, cx, cy, cz
        render.SetMaterial(K.M("sk_blanc"))
        if render.OverrideColorWriteEnable then
            render.OverrideColorWriteEnable(true, false)
            render.OverrideDepthEnable(true, true)
            Prof()
            render.OverrideColorWriteEnable(false, false)
            render.OverrideDepthEnable(false, false)
        end
        local dir = Z + Vector(tvx, tvy, tvz * 0.5) * 0.13
        dir:Normalize()
        VO.a, VO.d, VO.lon, VO.g = ply:GetPos() + Z * 40, dir, 14.5 * (0.75 + 0.25 * puls), (ply:EntIndex() % 17) * 0.13
        P.Voile(DessinVoile, VO, cam)
        D_S = nil
    end
    K.Lueur(ply:GetPos() + Z * 42, 66, C_LUEUR, 0.08 * vie * puls)
end

local ANC = { { "ValveBiped.Bip01_R_Hand", 0 }, { "ValveBiped.Bip01_L_Hand", 1 }, { "ValveBiped.Bip01_R_Forearm", 2 }, { "ValveBiped.Bip01_L_Forearm", 3 }, { "ValveBiped.Bip01_Head1", 4, 0, 0, -4 }, { "ValveBiped.Bip01_Spine2", 5, 4, 5, -6 }, { "ValveBiped.Bip01_Spine2", 6, 3, -6, -8 } }
-- 08/12 (optimisation) : options des bulles et liste des sprites reutilisees (K.Sphere et K.Sprites les lisent sans les garder ;
-- avant : 3 tables par bulle et une par sprite, a chaque image et pour chaque manteau), memes valeurs
local OPF = { mat = "sk_film", a0 = 0.08, a1 = 0.95, p = 1.5, eu = 2, ev = 1, ou = 0, ov = 0, nt = 9, np = 14, a = 0 }
local OPB = { mat = "sk_blanc", a0 = 0, a1 = 0.9, p = 5, col = { 250, 250, 255 }, nt = 9, np = 14, a = 0 }
local LI, LIE, NLI = {}, {}, 0
local function Sprite(n, x, y, z, d, rot, r, g, b, a)                 -- LI[n] = { x, y, z, demi-taille, rotation, r, g, b, a }
    local e = LIE[n]
    if not e then e = {} LIE[n] = e end
    e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9] = x, y, z, d, rot, r, g, b, a
    LI[n] = e
end
local function Dessin(s, cam)
    local ply, t = s.ply, CurTime()
    local age = t - s.tcape
    local vie = L(0, 0.25, age) * (1 - s.fin)
    s.kgel = max(0.02, L(0, 0.35, age) * (1 + 0.5 * exp(-5 * max(age, 0)) * sin(12 * age)) * (1 - 0.9 * s.fin))
    if s.img == nil then return end
    P.Manteau(s, cam, vie)
    -- coulures du corps et des queues
    local y = Angle(0, ply:EyeAngles().y, 0)
    local f = y:Forward()
    local r = Vector(f.y, -f.x, 0)
    for _, a in ipairs(ANC) do
        local g = a[2] * 1.7
        local cyc = (t * 0.34 + a[2] * 0.37) % 1
        local p = PosOs(ply, a[1]) + f * (a[3] or 1) + r * (a[4] or 0) + Z * (a[5] or -2)
        local l = (5 + 15 * L(0, 0.8, cyc)) * vie
        if cyc < 0.86 and l > 2 and a[2] < 2 then Coulure(p, l * 0.7, 0.8 * vie, t, g, cam) end
        -- la goutte tombe
        s.go = s.go or {}
        if cyc >= 0.86 and not s.go[a[2]] then
            s.go[a[2]] = true
            local G0 = K.GouttesPrep(p - Z * 18, 1, t % 50, { v = 4, el = 0.2, r = 2.3, sol = K.SolZ(p.x, p.y, ply:GetPos().z) })
            if vie > 0.5 then K.Ajouter({ dur = 1.2, dessin = function(tt, cm) K.Gouttes(G0, tt, cm, { 246, 245, 255 }, 1, 620) end }) end
        elseif cyc < 0.5 then s.go[a[2]] = nil end
    end
    -- bulles de savon qui montent autour
    local nli = 0
    for k = 1, 9 do
        local per = 2.2 + 1.3 * H(k, 11)
        local cy = floor(t / per + H(k, 12))
        local u = (t / per + H(k, 12)) % 1
        local g = k * 13 + cy % 97
        local an, ra = H(g, 13) * 6.283 + 0.8 * u, 22 + 42 * H(g, 14)
        local R = (1.6 + 4.6 * H(g, 15) ^ 2) * L(0, 0.15, u) * vie
        local o = s.bul and s.bul[k]
        if not o or o.cy ~= cy then
            s.bul = s.bul or {}
            o = { cy = cy, p = ply:GetPos() }
            s.bul[k] = o
        end
        local p = Vector(o.p.x + cos(an) * ra + 4 * sin(t * 2 + k), o.p.y + sin(an) * ra + 4 * cos(t * 1.6 + k), o.p.z + 14 + 92 * u)
        if R > 0.3 and u < 0.93 then
            OPF.ou, OPF.ov, OPF.a = t * 0.1 + k, t * 0.2, 0.85 * vie
            K.Sphere(p, R, cam, OPF)
            OPB.a = vie
            K.Sphere(p, R * 1.01, cam, OPB)
            nli = nli + 1
            Sprite(nli, p.x, p.y, p.z + R * 0.45, R * 0.2, 0, 255, 255, 255, 220 * vie)
        elseif u >= 0.93 and R > 0.3 then
            for q = 1, 6 do
                local a2 = q * 1.047
                local d = R * (1 + 9 * (u - 0.93) * 4)
                nli = nli + 1
                Sprite(nli, p.x + cos(a2) * d, p.y + sin(a2) * d, p.z + d * sin(q * 2.1) * 0.7, R * 0.22, 0, 248, 247, 255, 255 * (1 - (u - 0.93) / 0.07) * vie)
            end
        end
    end
    for i = nli + 1, NLI do LI[i] = nil end
    NLI = nli
    K.Sprites(LI, "sk_goutte")
end
-- FLAQUES : sous les pieds + trainee
local function Flaques(s, cam)
    local ply, t = s.ply, CurTime()
    local pos = ply:GetPos()
    if t >= s.tcape and not s.tfin and ply:IsOnGround() then
        local d = s.fp and (pos - s.fp):Length2D() or 1e9
        if d > 30 or (d > 4 and t - (s.ft or 0) > 1.4) then
            s.fp, s.ft = Vector(pos), t
            local k = #s.fl + floor(t * 7)
            local c = pos + Vector((H(k, 3) - 0.5) * 18, (H(k, 4) - 0.5) * 18, 0)
            s.fl[#s.fl + 1] = { t = t, G = K.DisquePrep(c, 26 + 14 * H(k, 5), 4), rot = H(k, 6) * 6.28 }
            if #s.fl > 60 then table.remove(s.fl, 1) end
        end
    end
    for i = #s.fl, 1, -1 do
        local q = s.fl[i]
        local a = t - q.t
        if a > 6.5 then table.remove(s.fl, i)
        else K.Disque(q.G, 0.25 + 0.75 * L(0, 0.35, a) ^ 0.6, q.rot, { 255, 255, 255 }, 0.92 * L(0, 0.1, a) * (1 - L(5.2, 6.5, a)), "sk_flaque_b", 1.2 + 0.02 * (i % 10)) end
    end
end
local prec = K.Ambiance
function K.Ambiance(cam)
    if prec then prec(cam) end
    for ply, s in pairs(ET) do
        if IsValid(ply) then
            Flaques(s, cam)
            if CurTime() >= s.tcape then Dessin(s, cam) end
        end
    end
end

-- ================================================================== EVENEMENTS
local function AEchelle(o, k, vit, fn)
    local av, sec = K.CUR, K.Secouer
    K.CUR = { k = k, o = o, vit = vit }
    K.Secouer = function(a, d) sec(a * 0.35, d) end
    local ok, err = pcall(fn)
    K.CUR, K.Secouer = av, sec
    if not ok then print("[ark_saiken] partiel evt " .. tostring(err)) end
end
local EVP = {}
EVP.debut = function(ply)
    if ET[ply] then Oter(ET[ply]) end
    local s = NouvelEtat(ply)
    s.tcape = CurTime() + P.T_CAPE
    s.kgel = 0
    ET[ply] = s
    local o = ply:GetPos()
    AEchelle(o, 0.155, 2.15 / P.T_CAPE, function() K.EVT.bulle(nil, o, Angle(0, ply:EyeAngles().y, 0):Forward(), 620) end)
end
EVP.coup = function(ply, n)
    local s = ET[ply]
    if not s then return end
    s.coup, s.coupT = n, CurTime()
    s.hist = {}
    local f = Angle(0, ply:EyeAngles().y, 0):Forward()
    -- 12/12 (Toshi : « il fait des coups de main, je veux qu'il reste en idle sur les M1, comme Matatabi ») : plus de geste GMod de
    -- coup ; le corps garde sa posture (garde / course), seules les queues frappent.
    local fr = COUPS[n].frappe
    timer.Simple(fr, function()
        if not IsValid(ply) or not ET[ply] then return end
        local p = ply:GetPos()
        f = Angle(0, ply:EyeAngles().y, 0):Forward()
        local r = Vector(f.y, -f.x, 0)
        if n <= 2 then
            local c = p + f * 70 + Z * 44
            local GO = K.GouttesPrep(c, 26, n * 7 + p.x % 9, { v = 330, el = 0.8, r = 4.2, sol = K.SolZ(c.x, c.y, p.z), an = math.atan2(f.y, f.x) + (n == 1 and -0.6 or 0.6), ouv = 2.2, R = 40 })
            K.Ajouter({ dur = 1.0, dessin = function(t, cam) K.Gouttes(GO, t, cam, { 246, 246, 255 }, 1 - L(0.6, 1, t), 700) end })
            K.Secouer(1.6, 0.2)
        elseif n == 3 then
            local c = p + f * 150
            c.z = K.SolZ(c.x, c.y, p.z)
            local GF = K.DisquePrep(c, 92, 6)
            local GO = K.GouttesPrep(c + Z * 4, 46, p.x % 13, { v = 420, el = 1.15, r = 5, sol = c.z, R = 24 })
            K.Secouer(4.5, 0.4)
            K.Ajouter({ dur = 2.6, dessin = function(t, cam)
                K.Disque(GF, 0.35 + 0.65 * L(0, 0.12, t) ^ 0.6, 0.7, { 255, 255, 255 }, 0.95 * (1 - L(1.7, 2.6, t)), "sk_fissure", 2)
                if t < 0.9 then
                    local u = L(0, 0.55, t)
                    K.Couronne(c, c.z + 1, 18 + 70 * u, 34 + 100 * u, 62 * sin(pi * min(u * 1.1, 1)), BLANC, 0.95 * (1 - L(0.4, 0.8, t)), t, 2.3, 11)
                end
                K.Gouttes(GO, t, cam, { 246, 246, 255 }, 1 - L(0.8, 1.3, t), 760)
            end })
        else
            local o = p + Z * 62 + f * 60
            K.Secouer(6, 0.5)
            local NU = {}
            K.Ajouter({ dur = 1.1, dessin = function(t, cam)
                -- 3 anneaux de bave qui s'ouvrent devant la pointe + eclat
                local C0 = p + f * 235 + Z * 62
                for q = 1, 3 do
                    local u = L(0.03 * (q - 1), 0.36 + 0.08 * q, t)
                    if u > 0 and u < 1 then
                        local R = (14 + 62 * u) * (1.15 - 0.22 * q)
                        local pts = {}
                        for k = 0, 30 do
                            local a = k / 30 * 6.2832
                            local w = 1 + 0.10 * sin(a * 5 + q * 2 + t * 6)
                            local d = r * (cos(a) * R * w) + Z * (sin(a) * R * w) - f * (34 * (q - 1) * (1 - u) + 16 * q)
                            pts[#pts + 1] = { C0.x + d.x, C0.y + d.y, max(C0.z + d.z, p.z + 2), 5.2 * (1 - u) ^ 0.8 * (0.7 + 0.5 * sin(a * 3 + q)) + 0.1, 1 }
                        end
                        K.Tube(pts, cam, { c = BLANC, a = 1 - L(0.6, 1, u), ns = 8, ou = -t * 2, eu = 70 })
                    end
                end
            end })
            local GO = K.GouttesPrep(p + f * 225 + Z * 60, 80, p.y % 17, { v = 620, el = 1.2, r = 5.5, sol = K.SolZ(p.x + f.x * 225, p.y + f.y * 225, p.z) })
            K.Ajouter({ dur = 1.5, dessin = function(t, cam) K.Gouttes(GO, t, cam, { 246, 246, 255 }, 1 - L(0.9, 1.5, t), 760) end })
        end
    end)
end
EVP.touche = function(ply, n, pos, dir)
    AEchelle(pos, 0.085, 1, function() K.EVT.coup(nil, pos, dir, n == 4 and 1.4 or 1.0) end)
end
EVP.fin = function(ply)
    local s = ET[ply]
    if not s or s.tfin then return end
    s.tfin = CurTime()
    local p = ply:GetPos()
    local G0 = K.DisquePrep(p, 88, 8)
    local GO = K.GouttesPrep(p + Z * 46, 60, p.x % 19, { v = 170, el = 1.0, r = 5, sol = p.z, R = 24 })
    K.Ajouter({ dur = 4.2, dessin = function(t, cam)
        K.Disque(G0, 0.2 + 0.8 * L(0.1, 1.3, t) ^ 0.7, 1.1, { 255, 255, 255 }, 0.95 * L(0, 0.2, t) * (1 - L(3.0, 4.2, t)), "sk_flaque_b", 1.6)
        K.Gouttes(GO, t, cam, { 246, 246, 255 }, 1 - L(1.0, 1.6, t), 640)
    end })
end
net.Receive("ArkSaiken_Partiel", function()
    local nom, ply, n, pos, dir = net.ReadString(), net.ReadEntity(), net.ReadUInt(4), net.ReadVector(), net.ReadVector()
    if EVP[nom] and IsValid(ply) then K.AvecTech("saiken:manteau", EVP[nom], ply, n, pos, dir) end   -- 08/12 : surveillance FPS
end)
ARK_FPSSURV_SONDES = ARK_FPSSURV_SONDES or {}
ARK_FPSSURV_SONDES.saiken_manteau = function(Marquer) if next(ET) then Marquer("saiken:manteau") end end

