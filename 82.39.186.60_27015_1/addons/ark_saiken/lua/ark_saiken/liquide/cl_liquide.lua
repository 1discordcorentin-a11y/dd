-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/liquide/cl_liquide.lua
-- ark_saiken/liquide/cl_liquide.lua (26/11/2026) : dessin du rang B « Corps liquide » de Saiken (logique : autorun/sh_ark_saiken_liquide.lua).
-- FONTE : le vrai modele du lanceur (tete Arkaia comprise, os en EF_BONEMERGE) s'affaisse en flaque (os ecrases au sol dans
-- BuildBonePositions, tremblement de gelee) pendant que sa matiere devient celle de Saiken (peau Storm d'origine + coulures de la
-- bave validee, fx/sk_liq_enrobe / sk_liq_coulis) ; coulures 3D jusqu'au sol, petite couronne quand il s'effondre.
-- GLISSADE : dome de bave (peau Storm, opaque, reflets doux sk_bave) etire dans le sens de la course, trainee au sol, bulles.
-- JAILLISSEMENT : la flaque gonfle sous la cible, 6 queues (profil de la queue Storm, courbes, jamais droites) sortent du sol,
-- se referment sur elle avec des fils de bave, s'ouvrent en la projetant, oscillent puis rentrent dans le sol ; REFORME : le corps
-- remonte de la flaque avec un rebond de gelee, la bave glisse et s'en va.
local E = ARK_SAIKEN
local S = E.LIQUIDE
local K = E.K
local L, H = K.L, K.H
local cos, sin, min, max, sqrt, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs, math.exp
local Z = Vector(0, 0, 1)
local BAVE = { { 242, 242, 248 }, { 160, 162, 184 } }        -- clair (face) -> bord : couleur d'origine, sans teinte
local BAVE_T = { { 240, 240, 246 }, { 176, 178, 196 } }      -- bave translucide (couronnes, fils)
local LQ = {}
S.CL = LQ
function S.EtatClient(ply) return LQ[ply] end

-- profil de rayon de la queue Storm de Saiken (partiel/donnees_coque.lua, D.queue.profil, 117,56 u)
local PRQ = { { 0.000, 5.15 }, { 0.062, 4.23 }, { 0.125, 3.84 }, { 0.188, 4.08 }, { 0.250, 4.58 }, { 0.312, 5.12 }, { 0.375, 5.94 }, { 0.438, 6.58 },
    { 0.500, 7.58 }, { 0.562, 8.34 }, { 0.625, 9.29 }, { 0.688, 9.64 }, { 0.750, 8.95 }, { 0.812, 6.87 }, { 0.875, 5.63 }, { 0.938, 3.11 }, { 1.000, 0.00 } }
local function Profil(u)
    for i = 1, #PRQ - 1 do
        local a, b = PRQ[i], PRQ[i + 1]
        if u <= b[1] then return a[2] + (b[2] - a[2]) * math.Clamp((u - a[1]) / (b[1] - a[1]), 0, 1) end
    end
    return 0
end

-- ── corps : affaissement (sz hauteur, sxy etalement, dz, tremblement), matiere ─────────────────────────────
local function Ecrase(st, now)
    if st.e0 then
        local te = now - st.e0
        if te < S.T_REF0 then return 0.03, 1.55, -4, 0 end
        local p = (te - S.T_REF0) / S.T_REF
        if p >= 1 then return nil end
        local gr = 1 - exp(-6 * p) * cos(7.5 * p)            -- remonte avec un rebond de gelee
        return 0.03 + 0.97 * gr, 1 + 0.55 * max(1 - gr, 0) - 0.4 * max(gr - 1, 0), -4 * (1 - min(p * 3, 1)), 2.4 * (1 - p)
    end
    local t = now - st.f0
    if t < 0 then return nil end
    local k = L(0.10, S.T_FONTE - 0.04, t) ^ 1.25
    return 1 - 0.97 * k, 1 + 0.55 * k, -4 * k, 2.8 * sin(pi * min(k * 1.15, 1))
end
S.Ecrase = Ecrase
-- enrobage : opacite de la peau de Saiken, seuil des coulures (bas = plus de bave)
local function Enrobe(st, now)
    if st.e0 then
        local te = now - st.e0
        if te < S.T_REF0 then return 0.9, 0.12 end
        local p = (te - S.T_REF0) / S.T_REF
        if p >= 1.1 then return 0, 1 end
        return 0.9 * (1 - L(0.30, 1.05, p)), 0.12 + 0.8 * L(0.25, 1.05, p)
    end
    local t = now - st.f0
    return 0.9 * L(0.04, 0.50, t), 0.85 - 0.73 * L(0.0, 0.58, t)
end
local MW = Matrix()
local VA, VB, VC = Vector(), Vector(), Vector()
local function Os(ent, n)
    local st = LQ[ent]
    if not st then return end
    local now = CurTime()
    local sz, sxy, dz, wob = Ecrase(st, now)
    if not sz then return end
    local o = ent:GetPos()
    for i = 0, n - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then
            local hz = m:GetTranslation().z - o.z
            local wx, wy = 0, 0
            if wob > 0.01 then wx, wy = wob * sin(now * 15 + hz * 0.11), wob * cos(now * 13 + hz * 0.09 + 1.3) end
            MW:Identity()
            VA:SetUnpacked(o.x + wx, o.y + wy, o.z + dz)
            MW:Translate(VA)
            VB:SetUnpacked(sxy, sxy, sz)
            MW:Scale(VB)
            VC:SetUnpacked(-o.x, -o.y, -o.z)
            MW:Translate(VC)
            ent:SetBoneMatrix(i, MW * m)
        end
    end
end
-- 17/12 : fin de l'effet d'un joueur, et rappel d'os rendu (il restait sur lui jusqu'a son depart)
local function Finir(ply, st)
    if LQ[ply] ~= st then return end
    LQ[ply] = nil
    if IsValid(ply) and ply.ArkSkLiqCB then ply:RemoveCallback("BuildBonePositions", ply.ArkSkLiqCB) ply.ArkSkLiqCB = nil end
end
local M_ENR, M_COU
local dedans = false
hook.Add("PostPlayerDraw", "ArkSaiken_Liquide", function(ply)
    if dedans then return end
    local st = LQ[ply]
    if not st then return end
    local a, ref = Enrobe(st, CurTime())
    if a <= 0.02 and ref >= 0.95 then return end
    M_ENR = M_ENR or Material("slayn/arkaia/arkaia_saiken/fx/sk_liq_enrobe")
    M_COU = M_COU or Material("slayn/arkaia/arkaia_saiken/fx/sk_liq_coulis")
    dedans = true
    local tete = ply.ARKHead
    if not (IsValid(tete) and tete:GetParent() == ply) then tete = nil end
    local ok, err = pcall(function()
        if a > 0.02 then
            render.MaterialOverride(M_ENR)
            render.SetBlend(a)
            ply:DrawModel()
            if tete then tete:DrawModel() end
            render.SetBlend(1)
        end
        if ref < 0.95 then
            M_COU:SetFloat("$alphatestreference", ref)
            render.MaterialOverride(M_COU)
            ply:DrawModel()
            if tete then tete:DrawModel() end
        end
    end)
    render.SetBlend(1)
    render.MaterialOverride(nil)
    dedans = false
    if not ok then print("[ark_saiken] liquide enrobe " .. tostring(err)) end
end)

-- ── DOME de bave pose au sol (peau Storm opaque + reflets doux) ──────────────────────────────────────────
local DX, DY, DZ, DU, DV, DL, DF = {}, {}, {}, {}, {}, {}, {}
-- 06/12 (optimisation) : mesh.Position(x, y, z) en nombres, sans Vector tampon (meme flottant, un appel C de moins par sommet)
local function Sommet(x, y, z, u, v, r, g, b, a)
    mesh.Position(x, y, z)
    mesh.TexCoord(0, u, v)
    mesh.Color(r, g, b, a)
    mesh.AdvanceVertex()
end
-- c : centre au sol ; R rayon ; h hauteur ; vx, vy : vitesse (etirement vers l'avant) ; rf : alpha des reflets
local function Dome(c, R, h, cam, t, g, vx, vy, rf, nt, np)
    if R < 1 or h < 0.3 then return end
    -- 08/12 (optimisation) : dome entier hors de la pyramide de vue -> rien (fx/cl_sk.lua, VueMaj : actif seulement dans le hook
    -- ArkSaiken_FX, vue principale). Boule : rayon au sol <= 1,77 R (ondes + etirement), hauteur <= 1,17 h (+0,9 de decalage).
    if K.VueActive and K.VueActive() and K.VueBoule(c.x, c.y, c.z + 0.5 + 0.585 * h, 1.8 * R + 0.6 * h + 2) == 2 then return end
    nt, np = nt or 7, np or 30
    local sp = sqrt(vx * vx + vy * vy)
    local dx, dy = 1, 0
    if sp > 1 then dx, dy = vx / sp, vy / sp end
    local et = min(sp / 1400, 0.45)
    local id = 0
    for i = 0, nt do
        local th = (pi * 0.5) * i / nt
        local s1, c1 = sin(th), cos(th)
        for j = 0, np do
            id = id + 1
            local ph = 2 * pi * j / np
            local cx, cy = cos(ph), sin(ph)
            local k = cx * dx + cy * dy
            local ra = R * (1 + 0.10 * sin(3 * ph + g + t * 1.7) + 0.06 * sin(5 * ph - t * 2.3 + g * 1.7) + et * (1.4 * k * k - 0.35) + 0.3 * et * k)
            local hh = h * (1 + 0.12 * sin(4 * ph + t * 3.1 + g) + 0.05 * sin(9 * ph - t * 4))
            local x, y, z = c.x + cx * ra * s1, c.y + cy * ra * s1, c.z + 0.5 + hh * c1
            local nx, ny, nz = cx * s1 / ra, cy * s1 / ra, c1 / hh
            local l = sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
            nx, ny, nz = nx / l, ny / l, nz / l
            local vx2, vy2, vz2 = cam.x - x, cam.y - y, cam.z - z
            local lv = sqrt(vx2 * vx2 + vy2 * vy2 + vz2 * vz2) + 1e-6
            DX[id], DY[id], DZ[id] = x, y, z
            DU[id], DV[id] = (x - c.x) / 110 + g * 0.13, (y - c.y) / 110 - t * 0.06
            DL[id] = 0.72 + 0.30 * nz
            DF[id] = 1 - abs((nx * vx2 + ny * vy2 + nz * vz2) / lv)
        end
    end
    local function P(i, j, mode)
        local q = i * (np + 1) + j + 1
        local f, lu = DF[q], DL[q]
        if mode == 1 then
            local e = L(0.25, 0.95, f)
            local r = (BAVE[1][1] + (BAVE[2][1] - BAVE[1][1]) * e) * lu
            local gg = (BAVE[1][2] + (BAVE[2][2] - BAVE[1][2]) * e) * lu
            local b = (BAVE[1][3] + (BAVE[2][3] - BAVE[1][3]) * e) * lu
            Sommet(DX[q], DY[q], DZ[q], DU[q], DV[q], min(r, 255), min(gg, 255), min(b, 255), 255)
        else
            Sommet(DX[q], DY[q], DZ[q] + 0.4, DU[q] * 0.9 + t * 0.08, DV[q] * 0.5, 255, 255, 255, 255 * rf * (0.10 + 0.55 * f * f))
        end
    end
    render.SetMaterial(K.M("sk_liq_peau"))
    mesh.Begin(MATERIAL_QUADS, nt * np)
    for i = 0, nt - 1 do for j = 0, np - 1 do P(i, j, 1) P(i + 1, j, 1) P(i + 1, j + 1, 1) P(i, j + 1, 1) end end
    mesh.End()
    if rf > 0.02 then
        render.SetMaterial(K.M("sk_bave"))
        mesh.Begin(MATERIAL_QUADS, nt * np)
        for i = 0, nt - 1 do for j = 0, np - 1 do P(i, j, 2) P(i + 1, j, 2) P(i + 1, j + 1, 2) P(i, j + 1, 2) end end
        mesh.End()
    end
end
S.Dome = Dome
-- taches posees au sol (contour de la flaque, trainee) : liste { x, y, z, r, rot, alpha }
local function Taches(li)
    if #li == 0 then return end
    render.SetMaterial(K.M("sk_flaque_b"))
    mesh.Begin(MATERIAL_QUADS, #li)
    for _, q in ipairs(li) do
        local ca, sa = cos(q[5]) * q[4], sin(q[5]) * q[4]
        local c = { 214, 214, 226 }
        Sommet(q[1] - ca + sa, q[2] - sa - ca, q[3] + 0.8, 0, 0, c[1], c[2], c[3], q[6])
        Sommet(q[1] + ca + sa, q[2] + sa - ca, q[3] + 0.8, 1, 0, c[1], c[2], c[3], q[6])
        Sommet(q[1] + ca - sa, q[2] + sa + ca, q[3] + 0.8, 1, 1, c[1], c[2], c[3], q[6])
        Sommet(q[1] - ca - sa, q[2] - sa + ca, q[3] + 0.8, 0, 1, c[1], c[2], c[3], q[6])
    end
    mesh.End()
end
-- bulles qui crevent a la surface d'une flaque
local function Bulles(c, R, h, t, g, n, a)
    local li = {}
    for q = 1, n do
        local u = (t * (0.9 + 0.6 * H(g, q)) + H(g, q + 20)) % 1
        local cyc = floor(t * (0.9 + 0.6 * H(g, q)) + H(g, q + 20))
        local an, r = H(g, q + 40 + cyc * 7) * 6.283, R * 0.8 * sqrt(H(g, q + 60 + cyc * 3))
        local hz = h * sqrt(max(1 - (r / R) ^ 2, 0))
        li[#li + 1] = { c.x + cos(an) * r, c.y + sin(an) * r, c.z + hz + 1, (1.5 + 3.5 * H(g, q + 80)) * L(0, 0.7, u) * (1 - L(0.85, 1, u)), 0, 246, 246, 255, 220 * a }
    end
    K.Sprites(li, "sk_goutte")
end
-- coulures sur le corps qui fond / se reforme : du corps jusqu'au sol
local function Coulures(st, o, hb, rb, t, cam, a, sens)
    local g = st.g
    for i = 1, 9 do
        local ti = 0.04 + 0.30 * H(g, i + 10)
        -- fonte : la coulure descend du corps jusqu'au sol ; reforme : elle glisse vers le bas et quitte le corps
        local k, top = 1, hb * (0.45 + 0.5 * H(g, i))
        if sens > 0 then k = L(ti, ti + 0.28, t) else top = top * (1 - L(ti * 0.6, ti * 0.6 + 0.45, t)) end
        if k > 0.02 and top > 1.5 then
            local ph = i * 2.39996 + g
            local ztop = top
            local P = {}
            for j = 0, 6 do
                local u = j / 6
                local z = ztop - ztop * k * u
                local rr = rb * (0.85 + 0.25 * u) + 1.5
                local ph2 = ph + 0.15 * sin(u * 4 + i)
                P[#P + 1] = { o.x + cos(ph2) * rr, o.y + sin(ph2) * rr, o.z + z, (0.7 + 1.9 * u ^ 2.2) * (0.6 + 0.4 * H(g, i + 30)), 1 }
            end
            K.Tube(P, cam, { c = BAVE, a = a, ns = 6, mat = "sk_liq_peau", eu = 60, ou = -t * 0.8 + i })
        end
    end
end

-- ── dessin principal d'un lanceur (fonte, glissade, flaque pendant le jaillissement et la reforme) ───────────
local function Dessin(st, t, cam)
    local ply = st.ply
    if not IsValid(ply) then LQ[st.ply or 0] = nil return end
    local now = CurTime()
    local g = st.g
    if st.e0 then
        local te = now - st.e0
        if te > S.T_REF0 + S.T_REF + 0.4 then
            Finir(ply, st)
            return
        end
        -- flaque etalee entre le lanceur (C) et la cible (P), qui revient sous ses pieds pendant la reforme
        local C, P = st.C, st.P
        local mid = (C + P) * 0.5
        local d = (P - C):Length2D()
        local kr = L(S.T_REF0 - 0.08, S.T_REF0 + S.T_REF * 0.8, te)
        local c = LerpVector(kr, mid, ply:GetPos())
        c.z = K.SolZ(c.x, c.y, c.z + 10)
        local R = (d * 0.5 + 50 + 16 * sin(pi * L(0, 0.25, te))) * (1 - 0.8 * kr) * (1 - L(S.T_REF0 + S.T_REF * 0.55, S.T_REF0 + S.T_REF, te))
        local h = (10 + 10 * sin(pi * L(0, 0.3, te))) * (1 - 0.7 * kr)
        local dv = P - C
        Taches({ { c.x, c.y, c.z, R * 1.3 + 6, g, 110 * (1 - L(S.T_REF0, S.T_REF0 + S.T_REF + 0.3, te)) } })
        Dome(c, R, h, cam, now, g, dv.x * 0.5, dv.y * 0.5, 0.8)
        Bulles(c, R, h, now, g, 8, 1 - kr)
        -- reforme : la bave glisse le long du corps qui remonte
        local sz, sxy = Ecrase(st, now)
        if sz and te >= S.T_REF0 then
            local p = (te - S.T_REF0) / S.T_REF
            Coulures(st, ply:GetPos(), 70 * sz, 9 * sxy, p * 1.2, cam, 1 - L(0.75, 1.1, p), -1)
        end
        return
    end
    local tf = now - st.f0
    local o = ply:GetPos()
    local sol = K.SolZ(o.x, o.y, o.z + 10)
    local c = Vector(o.x, o.y, sol)
    if tf < S.T_FONTE then
        -- FONTE : la flaque nait sous les pieds et grossit, la bave coule le long du corps qui s'affaisse
        local sz, sxy = Ecrase(st, now)
        sz, sxy = sz or 1, sxy or 1
        local R = 8 + 36 * L(0.0, S.T_FONTE, tf) ^ 0.8
        local h = 2 + 11 * L(0.15, S.T_FONTE, tf)
        Taches({ { c.x, c.y, c.z, R * 1.3 + 4, g, 110 * L(0, 0.2, tf) } })
        Dome(c, R, h, cam, now, g, 0, 0, 0.8)
        Coulures(st, o, 70 * sz, 9 * sxy, tf, cam, 1, 1)
        Bulles(c, R, h, now, g, 6, L(0, 0.2, tf))
        st.vx, st.vy = 0, 0
        return
    end
    -- GLISSADE (puis attente du jaillissement si le message tarde)
    local tg = tf - S.T_FONTE
    local v = ply:GetVelocity()
    st.vx = (st.vx or 0) + (v.x - (st.vx or 0)) * 0.25
    st.vy = (st.vy or 0) + (v.y - (st.vy or 0)) * 0.25
    -- couronne quand le corps finit de s'effondrer
    if tg < 0.45 then
        local u = L(0, 0.45, tg)
        K.Couronne(c, c.z + 1, 24 + 22 * u, 34 + 34 * u, 16 * sin(pi * min(tg / 0.42, 1)), BAVE_T, 0.85 * (1 - L(0.22, 0.42, tg)), tg, g, 8)
    end
    -- trainee
    st.tr = st.tr or {}
    if now >= (st.trT or 0) and (v.x * v.x + v.y * v.y) > 900 then
        st.trT = now + 0.03
        table.insert(st.tr, { o.x, o.y, sol, now, H(g, #st.tr + 1) * 6.28 })
        if #st.tr > 48 then table.remove(st.tr, 1) end
    end
    local li = {}
    for i = #st.tr, 1, -1 do
        local q = st.tr[i]
        local age = now - q[4]
        if age < 1.1 then li[#li + 1] = { q[1], q[2], q[3], 30 * (1 - 0.6 * age / 1.1), q[5], 150 * (1 - age / 1.1) ^ 1.5 } end
    end
    li[#li + 1] = { c.x, c.y, c.z, 58, g + now * 0.4, 110 }
    Taches(li)
    for i = #st.tr, 1, -1 do                                -- petits restes de bave en relief juste derriere
        local q = st.tr[i]
        local age = now - q[4]
        if age < 0.30 and i % 2 == 0 then
            Dome(Vector(q[1], q[2], q[3]), 20 * (1 - age / 0.30), 5 * (1 - age / 0.30), cam, now, g + i, 0, 0, 0, 4, 14)
        end
    end
    local R = 44 + 2.5 * sin(now * 7 + g)
    local h = 9 + 1.6 * sin(now * 9.3 + g)
    Dome(c, R, h, cam, now, g, st.vx, st.vy, 0.85)
    Bulles(c, R, h, now, g, 9, 1)
    -- gouttes levees a l'avant de la flaque
    local sp = sqrt(st.vx * st.vx + st.vy * st.vy)
    if sp > 120 then
        local dx, dy = st.vx / sp, st.vy / sp
        local gl = {}
        for q = 1, 10 do
            local u = (now * 2.2 + H(g, q + 200)) % 1
            local lat = (H(g, q + 210) - 0.5) * 70
            gl[#gl + 1] = { c.x + dx * (R * 0.9 + 14 * u) - dy * lat, c.y + dy * (R * 0.9 + 14 * u) + dx * lat, c.z + 3 + 26 * u - 40 * u * u,
                (1.2 + 2.4 * H(g, q + 220)) * (1 - u), 0, 244, 244, 252, 230 * min(sp / 400, 1) * (1 - u) }
        end
        K.Sprites(gl, "sk_goutte")
    end
end

-- ── JAILLISSEMENT : 6 queues de bave sous la cible ─────────────────────────────────────────────────────
local QP = {}                                              -- points des queues (reutilises)
local function Queues(st, te, cam)
    local P, g = st.P, st.g
    local sol = K.SolZ(P.x, P.y, P.z + 10)
    local e = L(0.0, 0.14, te)
    local win, wout = L(0.02, 0.09, te), L(0.11, 0.30, te)
    local w = win - 2 * wout                               -- 0 -> 1 (se referment sur la cible) -> -1 (s'ouvrent : projection)
    local hz = 1 - 0.42 * max(w, 0)
    local sink = L(0.62, 1.05, te)
    local fr = 0.35 + 0.65 * e
    local N = 22
    for i = 1, 6 do
        local Lm = 215 * (0.88 + 0.22 * H(g, i))
        local Lq = Lm * (e + 0.10 * sin(pi * L(0.10, 0.36, te)))
        local KQ = Lm / 117.56 * 0.78
        local phi0 = g * 0.7 + i * 2 * pi / 6 + 0.25 * sin(i * 1.7)
        local r0 = 30 + 6 * sin(i * 2.3)
        local pts = QP[i] or {}
        QP[i] = pts
        for j = 0, N do
            local u = j / N
            local z = Lq * hz * u - 6
            local rho = r0 + 24 * sin(pi * min(u * 1.15, 1))
            if w > 0 then
                rho = rho - w * (r0 + 20) * u ^ 1.6
                z = z - w * 30 * u ^ 4
            else
                rho = rho + (-w) * (90 + 25 * H(g, i + 5)) * u ^ 1.7
            end
            rho = rho + 14 * sin(te * 6 + i) * u * u * wout
            rho = max(rho, 3)
            local phi = phi0 + (0.35 * sin(i * 1.3) + 0.3 * sin(te * 5 + i)) * u
            local lat = 8 * u ^ 1.4 * sin(u * 7.5 - te * 13 + i * 1.3)
            local cp, sp2 = cos(phi), sin(phi)
            local fl = u < 0.09 and 11 * (1 - u / 0.09) ^ 2 or 0
            local q = pts[j + 1] or {}
            pts[j + 1] = q
            q[1] = P.x + cp * rho - sp2 * lat
            q[2] = P.y + sp2 * rho + cp * lat
            q[3] = sol + z - Lq * 1.05 * sink
            q[4] = ((Profil(u) * KQ + 0.35) * (1 + 0.12 * sin(u * 10 - te * 9 + i)) + fl) * fr
            q[5] = 1
        end
        for j = #pts, N + 2, -1 do pts[j] = nil end
        K.Tube(pts, cam, { c = BAVE, a = 1, ns = 12, mat = "sk_liq_peau", eu = 70, ou = -te * 1.2 + i * 0.37 })
        -- reflets doux de bave mouillee
        local hl = {}
        for j, q in ipairs(pts) do hl[j] = { q[1], q[2], q[3], q[4] * 1.05 + 0.3, 1 } end
        K.Tube(hl, cam, { c = { { 255, 255, 255 }, { 220, 222, 236 } }, a = 0.30, ns = 12, mat = "sk_bave", eu = 110, ou = -te * 2.2 + i * 0.5 })
    end
    -- fils de bave entre les queues pendant qu'elles se referment, qui cassent a l'ouverture
    if te > 0.03 and te < 0.32 then
        local af = L(0.03, 0.08, te) * (1 - L(0.22, 0.32, te))
        for i = 1, 6 do
            local A, B = QP[i][floor(N * 0.55) + 1], QP[i % 6 + 1][floor(N * 0.48) + 1]
            local F = {}
            for k = 0, 8 do
                local u = k / 8
                local sag = (16 + 30 * wout) * sin(pi * u)
                F[#F + 1] = { A[1] + (B[1] - A[1]) * u, A[2] + (B[2] - A[2]) * u, A[3] + (B[3] - A[3]) * u - sag, 1.4 * (1 - 0.6 * wout) * (0.6 + 0.4 * sin(pi * u)) + 0.2, 1 }
            end
            K.Tube(F, cam, { c = BAVE_T, a = 0.9 * af, ns = 6, mat = "sk_bave", eu = 50, ou = -te })
        end
    end
    -- fils tendus jusqu'a la cible qui s'envole
    local cb = st.cible
    if IsValid(cb) and te > 0.10 and te < 0.46 then
        local cc = cb:WorldSpaceCenter()
        local af = (1 - L(0.34, 0.46, te))
        for _, i in ipairs({ 1, 3, 5 }) do
            local A = QP[i][floor(N * 0.9) + 1]
            local F = {}
            for k = 0, 8 do
                local u = k / 8
                F[#F + 1] = { A[1] + (cc.x - A[1]) * u, A[2] + (cc.y - A[2]) * u, A[3] + (cc.z - A[3]) * u - 10 * sin(pi * u), 1.7 * (1 - 0.7 * L(0.12, 0.40, te)) * (0.55 + 0.45 * abs(2 * u - 1)) + 0.2, 1 }
            end
            K.Tube(F, cam, { c = BAVE_T, a = 0.95 * af, ns = 6, mat = "sk_bave", eu = 50, ou = -te * 2 })
        end
    end
    -- gerbe : couronne de bave et gouttes, la bave qui pousse la cible par en dessous
    if te < 0.7 then
        local u = L(0, 0.55, te)
        K.Couronne(Vector(P.x, P.y, sol), sol + 1, 24 + 34 * u, 40 + 62 * u, 64 * sin(pi * min(te / 0.45, 1)) * (1 - 0.3 * u), BAVE_T, 0.9 * (1 - L(0.22, 0.45, te)), te, g, 9)
        local bh = 60 * sin(pi * L(0.0, 0.30, te))
        Dome(Vector(P.x, P.y, sol), 30 + 8 * u, bh, cam, CurTime(), g + 3, 0, 0, 0.6, 6, 22)
    end
    st.GO = st.GO or K.GouttesPrep(Vector(P.x, P.y, sol + 20), 44, g, { v = 560, el = 1.3, r = 4.2, sol = sol })
    K.Gouttes(st.GO, te, cam, { 240, 240, 248 }, 1 - L(0.9, 1.3, te), 820)
    -- gouttes qui tombent des queues
    local li = {}
    for k = 1, 24 do
        local tk = 0.16 + 0.55 * H(g, k + 300)
        local a = te - tk
        if a > 0 and a < 0.55 then
            local q = QP[(k % 6) + 1][floor(N * (0.3 + 0.6 * H(g, k + 310))) + 1]
            if q then li[#li + 1] = { q[1], q[2], max(q[3] - 300 * a * a, sol + 2), 1.6 + 2.4 * H(g, k + 320), 0, 238, 238, 248, 230 * (1 - L(0.4, 0.55, a)) } end
        end
    end
    K.Sprites(li, "sk_goutte")
end

-- ── evenements du serveur ──────────────────────────────────────────────────────────────────────────
local EV = {}
EV.fonte = function(ply, cible)
    if not IsValid(ply) then return end
    local st = { ply = ply, f0 = CurTime(), g = (ply:EntIndex() * 17 + floor(CurTime() * 10)) % 97, cible = IsValid(cible) and cible or nil }
    LQ[ply] = st
    if not ply.ArkSkLiqCB then ply.ArkSkLiqCB = ply:AddCallback("BuildBonePositions", Os) end
    K.Ajouter({ dur = S.T_FONTE + S.T_GLISSE + S.T_REF0 + S.T_REF + 3, dessin = function(t, cam)
        if LQ[st.ply] ~= st then return end
        Dessin(st, t, cam)
    end })
    -- 17/12 : coupe avant le jaillissement (mort, reapparition, perso change), le serveur n'envoie rien : le joueur restait
    -- aplati au sol chez les autres. Meme menage si son dessin ne tourne plus a la fin.
    timer.Simple(S.T_FONTE + S.T_GLISSE + 1.5, function() if not st.e0 then Finir(ply, st) end end)
    timer.Simple(S.T_FONTE + S.T_GLISSE + S.T_REF0 + S.T_REF + 3, function() Finir(ply, st) end)
end
EV.jaillir = function(ply, cible, P, dir)
    local st = LQ[ply]
    if not st then return end
    st.e0, st.P, st.dir = CurTime(), P, dir
    st.C = IsValid(ply) and ply:GetPos() or P
    if IsValid(cible) then st.cible = cible end
    K.Secouer(4.5, 0.35)
    K.Ajouter({ dur = 1.3, dessin = function(t, cam) Queues(st, t, cam) end })
end
EV.chute = function(b, _, p)
    local g = (p.x + p.y) % 61
    local sol = K.SolZ(p.x, p.y, p.z + 10)
    local GO = K.GouttesPrep(Vector(p.x, p.y, sol + 6), 18, g, { v = 300, el = 1.2, r = 3, sol = sol })
    K.Ajouter({ dur = 0.8, dessin = function(t, cam)
        local u = L(0, 0.4, t)
        K.Couronne(Vector(p.x, p.y, sol), sol + 1, 16 + 30 * u, 26 + 50 * u, 30 * sin(pi * min(t / 0.4, 1)), BAVE_T, 0.85 * (1 - L(0.25, 0.45, t)), t, g, 7)
        K.Gouttes(GO, t, cam, { 240, 240, 248 }, 1 - L(0.5, 0.8, t), 820)
    end })
end
net.Receive("ArkSaiken_Liquide", function()
    local nom, ply, cible, p, d = net.ReadString(), net.ReadEntity(), net.ReadEntity(), net.ReadVector(), net.ReadVector()
    if EV[nom] then
        K.TECH = "saiken:liquide"                   -- 08/12 : effets etiquetes pour la surveillance FPS (cl_sk.lua)
        local ok, err = pcall(EV[nom], ply, cible, p, d)
        K.TECH = nil
        if not ok then print("[ark_saiken] liquide " .. nom .. " " .. tostring(err)) end
    end
end)
ARK_FPSSURV_SONDES = ARK_FPSSURV_SONDES or {}
ARK_FPSSURV_SONDES.saiken_liquide = function(Marquer) if next(LQ) then Marquer("saiken:liquide") end end

