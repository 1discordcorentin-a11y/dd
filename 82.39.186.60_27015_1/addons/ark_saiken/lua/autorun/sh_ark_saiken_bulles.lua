-- oink.industries
-- lua source: addons/ark_saiken/lua/autorun/sh_ark_saiken_bulles.lua
-- sh_ark_saiken_bulles.lua (25/11/2026) : Saiken rang D « Bulles explosives » : 6 grosses bulles soufflees, elles ondulent, suivent les cibles et eclatent en acide. Banc local.
ARK_SAIKEN = ARK_SAIKEN or {}
ARK_SAIKEN.BULLES = ARK_SAIKEN.BULLES or {}
local S = ARK_SAIKEN.BULLES
local DOS = "slayn/arkaia/arkaia_saiken/saiken/"
if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("ArkSaiken_Bulles")
    local function Son(e, f, niv, pit, vol)
        e:EmitSound(DOS .. f, niv or 80, pit or 100, vol or 1, CHAN_AUTO)
        hook.Run("ArkErm_Son", e, DOS .. f, "jouer", 0)
    end
    local function Evt(nom, e, p, d, v)
        net.Start("ArkSaiken_Bulles")
        net.WriteString(nom)
        net.WriteEntity(e)
        net.WriteVector(p)
        net.WriteVector(d or Vector())
        net.WriteFloat(v or 0)
        net.Broadcast()
    end
    -- Arkaia : cibles du serveur (ARK_SAIKEN.CibleValide, sv_arkaia.lua) ; sans raccord, la regle du kit
    function S.Valide(ply, b)
        local V = ARK_SAIKEN.CibleValide
        if V then return V(ply, b) end
        return b ~= ply and (b:IsPlayer() or b:IsNPC()) and (not b:IsPlayer() or b:Alive())
    end
    function S.Cibles(ply)
        local L, f, o = {}, ply:GetAimVector(), ply:EyePos()
        for _, b in ipairs(ents.FindInSphere(o, 1500)) do
            if S.Valide(ply, b) then
                local d = b:WorldSpaceCenter() - o
                local l = d:Length()
                d:Normalize()
                if d:Dot(f) > 0.55 then L[#L + 1] = { b, l - d:Dot(f) * 600 } end
            end
        end
        table.sort(L, function(a, b) return a[2] < b[2] end)
        return L
    end
    -- cfg (Arkaia) : valeurs du niveau (panel) : degats_bulle ; sans cfg : celles du kit
    function S.Lancer(ply, cfg)
        if not IsValid(ply) or not ply:Alive() then return end
        local deg = istable(cfg) and tonumber(cfg.degats_bulle) or 22
        Evt("souffle", ply, ply:EyePos(), ply:GetAimVector(), 0.95)
        Son(ply, "s_souffle.wav", 78, 128, 0.7)
        local L = S.Cibles(ply)
        for i = 1, 6 do
            timer.Simple(0.18 + 0.13 * i, function()
                if not IsValid(ply) or not ply:Alive() then return end
                local y = Angle(0, ply:EyeAngles().y, 0)
                local f, r = y:Forward(), y:Right()
                local e = ents.Create("ark_saiken_bulle")
                local k = (i - 3.5) / 2.5
                e:SetPos(ply:EyePos() + f * 26 - Vector(0, 0, 4))
                e:SetT0(CurTime())
                e:SetRayon(21 + 6 * ((i * 7) % 3) / 2)
                e:SetGraine(i * 11 + math.random(0, 5))
                e:SetLanceur(ply)
                e.Degats = deg
                e.Dir = f
                e.Vel = f * (430 + 70 * (i % 3)) + r * (k * 330) + Vector(0, 0, 40 + 70 * ((i * 5) % 3))
                local c = #L > 0 and L[(i - 1) % math.min(#L, 3) + 1]
                e.Cible = c and c[1]
                e:Spawn()
                Son(e, "s_eau.wav", 70, 150 + i * 6, 0.35)
            end)
        end
    end
    function S.Eclater(e, p)
        if e.Fini then return end
        e.Fini = true
        local ply = e:GetLanceur()
        Evt("eclat", e, p, Vector(), e:GetRayon())
        sound.Play(DOS .. "s_hit.wav", p, 82, 118, 0.9)
        hook.Run("ArkErm_Son", e, DOS .. "s_hit.wav", "jouer", 0)          -- 26/11 : s_hit releve par les films
        hook.Run("ArkErm_Son", e, DOS .. "s_eau_choc.wav", "jouer", 0)
        sound.Play(DOS .. "s_eau_choc.wav", p, 82, 130, 0.8)
        for _, b in ipairs(ents.FindInSphere(p, 92)) do
            if S.Valide(ply, b) then
                if ARK_SAIKEN.Degats then                                   -- Arkaia : CombatDamage, identifiant de la technique
                    ARK_SAIKEN.Degats(ply, b, e.Degats or 22, "bulles")
                else
                    local d = DamageInfo()
                    d:SetAttacker(IsValid(ply) and ply or e)
                    d:SetInflictor(e)
                    d:SetDamage(e.Degats or 22)
                    d:SetDamageType(DMG_ACID)
                    b:TakeDamageInfo(d)
                end
                if not IsValid(b) then continue end
                local v = b:WorldSpaceCenter() - p
                v:Normalize()
                b:SetVelocity(v * 120 + Vector(0, 0, 60))
            end
        end
        e:Remove()
    end
    concommand.Add("ark_saiken_bulles", function(ply, _, args)
        if not ARK_SAIKEN.COMMANDES_BANC then return end                    -- Arkaia : essai du banc seulement
        if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
        S.Lancer(IsValid(ply) and ply or player.GetHumans()[1])
    end)
    return
end

-- ================================================================== CLIENT
local K = ARK_SAIKEN.K
local L, H = K.L, K.H
local cos, sin, min, max, sqrt, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs, math.exp
local Z = Vector(0, 0, 1)
-- 06/12 (optimisation) : points de Liquide et de Reflets calcules une fois par appel (tableaux reutilises), sommets en nombres
local BUL_X, BUL_Y, BUL_Z, BUL_A = {}, {}, {}, {}
local BUL_DI, BUL_DK = { 0, 1, 1, 0 }, { 0, 0, 1, 1 }           -- coins d'un quad : (i, k) (i+1, k) (i+1, k+1) (i, k+1)
-- 18/12 (relais : « pas de changement de l'image pour tous ; version a moins de sommets SEULEMENT dans les modes FPS bas et ULTRA »,
-- regle de Slayn « viser les PC faibles, modes selon le PC ») : en mode PERFORMANCE (boost) ou ULTRA de l'ecran « Mode FPS », la
-- bulle perd sa sphere de refraction (et la copie de l'ecran qu'elle demande a chaque image), et ses spheres et son liquide ont
-- environ trois fois moins de mailles. Mode QUALITE : rendu identique. Le mode est relu quand il change et au chargement.
local LEGER = false
local function LireModeBulles()
    local F = ARK_FPS
    local m = F and isfunction(F.Choix) and F.Choix() or nil
    LEGER = (m == "boost" or m == "ultra")
end
hook.Add("ARK_FPS_Change", "ArkSaiken_BullesMode", LireModeBulles)
hook.Add("InitPostEntity", "ArkSaiken_BullesMode", LireModeBulles)
LireModeBulles()
-- liquide acide qui ballotte dans la bulle : calotte + surface penchee par l'acceleration
local function Liquide(c, R, niv, nx, ny, t, a, g)
    local N = Vector(nx, ny, 1)
    N:Normalize()
    local U = Vector(1, 0, 0) - N * N.x
    U:Normalize()
    local W = N:Cross(U)
    local h0 = -R + 2 * R * niv
    local n, m = 7, 22
    if LEGER then n, m = 4, 12 end
    render.SetMaterial(K.M("sk_blanc"))
    local function Pt(th, ph)
        local st, ct = sin(th), cos(th)
        local d = U * (st * cos(ph)) + W * (st * sin(ph)) + N * ct
        return c.x + d.x * R, c.y + d.y * R, c.z + d.z * R
    end
    local thm = math.acos(math.Clamp(h0 / R, -1, 1))
    local function Co(v, al) mesh.TexCoord(0, 0.5, 0.5) mesh.Color(150 + 70 * v, 206 + 40 * v, 70 + 60 * v, al) mesh.AdvanceVertex() end
    local m1 = m + 1
    for i = 0, n do
        local th = thm + (pi - thm) * i / n
        for k = 0, m do
            local id = i * m1 + k + 1
            BUL_X[id], BUL_Y[id], BUL_Z[id] = Pt(th, k / m * 2 * pi)
        end
    end
    mesh.Begin(MATERIAL_QUADS, n * m)
    for i = 0, n - 1 do
        for k = 0, m - 1 do
            for q = 1, 4 do
                local ii = i + BUL_DI[q]
                local id = ii * m1 + k + BUL_DK[q] + 1
                mesh.Position(BUL_X[id], BUL_Y[id], BUL_Z[id])
                Co(1 - ii / n, 150 * a)
            end
        end
    end
    mesh.End()
    -- surface
    local rs = sqrt(max(R * R - h0 * h0, 0))
    for j = 0, 1 do
        for k = 0, m do
            local an = k / m * 2 * pi
            local w = j * rs
            local ond = R * 0.05 * sin(an * 3 + t * 6 + g) * j
            local d = U * (cos(an) * w) + W * (sin(an) * w) + N * (h0 + ond)
            local id = j * m1 + k + 1
            BUL_X[id], BUL_Y[id], BUL_Z[id] = c.x + d.x, c.y + d.y, c.z + d.z
        end
    end
    mesh.Begin(MATERIAL_QUADS, m)
    for k = 0, m - 1 do
        for q = 1, 4 do
            local id = BUL_DI[q] * m1 + k + BUL_DK[q] + 1
            mesh.Position(BUL_X[id], BUL_Y[id], BUL_Z[id])
            Co(1.1, 190 * a)
        end
    end
    mesh.End()
end
local function Reflets(c, R, cam, a, t)
    local v = cam - c
    v:Normalize()
    local R1 = Vector(v.y, -v.x, 0)
    R1:Normalize()
    local U1 = R1:Cross(v)
    U1:Normalize()
    render.SetMaterial(K.M("sk_blanc"))
    local function Pq(id, ax, ay, al)                 -- calcule le point id (emis plus tard par Em)
        local d = R1 * ax + U1 * ay + v * sqrt(max(1 - ax * ax - ay * ay, 0.02))
        BUL_X[id], BUL_Y[id], BUL_Z[id], BUL_A[id] = c.x + d.x * R, c.y + d.y * R, c.z + d.z * R, al
    end
    local function Em(id)
        mesh.Position(BUL_X[id], BUL_Y[id], BUL_Z[id])
        mesh.TexCoord(0, 0.5, 0.5)
        mesh.Color(255, 255, 255, BUL_A[id])
        mesh.AdvanceVertex()
    end
    -- 26/11 (Toshi : « pk ya des carree blanc sur la bulle ») : plus de reflet « fenetre » en 4 carres ; reflet DOUX et rond
    -- (ovale qui s'efface vers son bord) + l'arc fin d'origine
    local cx0, cy0, rx, ry = -0.46, 0.46, 0.17, 0.13
    for kk = 0, 5 do                                  -- ovale : points (kk, mm), id = kk * 17 + mm + 1 (1..102)
        local r = kk / 5
        for mm = 0, 16 do
            local an = mm / 16 * 2 * pi
            Pq(kk * 17 + mm + 1, cx0 + cos(an) * rx * r, cy0 + sin(an) * ry * r, 230 * a * (1 - r * r) ^ 1.6)
        end
    end
    for b = 0, 12 do                                  -- arc : points (b, e), id = 103 + b * 2 + e (103..128)
        local an = -0.95 + 0.6 * b / 12
        for e = 0, 1 do
            local ro = 0.82 + 0.07 * e
            Pq(103 + b * 2 + e, cos(an) * ro, sin(an) * ro, 210 * a * sin(pi * b / 12))
        end
    end
    mesh.Begin(MATERIAL_QUADS, 5 * 16 + 12)
    for k = 0, 4 do
        for m = 0, 15 do
            local i0 = k * 17 + m + 1
            Em(i0) Em(i0 + 17) Em(i0 + 18) Em(i0 + 1)
        end
    end
    for i = 0, 11 do
        local i0 = 103 + i * 2
        Em(i0) Em(i0 + 2) Em(i0 + 3) Em(i0 + 1)
    end
    mesh.End()
end
function S.Dessiner(e, t, cam, pos, vel)
    if t < 0 then return end
    local c = pos or e.Li or e:GetPos()
    local v = vel or e.Vi or Vector()
    local g = e:GetGraine()
    local R = e:GetRayon() * (0.12 + 0.88 * (1 - exp(-4.2 * t) * cos(8 * t)))
    local sp = v:Length()
    local et = min(sp / 2600, 0.16)                             -- s'allonge dans le sens du mouvement
    local d = sp > 1 and v / sp or Z
    local trem = 0.030
    local function fn(x, y, z)
        local k = x * d.x + y * d.y + z * d.z
        return 1 + et * (1.5 * k * k - 0.5) + trem * (sin(x * 4 + t * 6 + g) * cos(y * 3.4 - t * 5) + 0.7 * sin(z * 5 - t * 8 + g))
    end
    local a = L(0, 0.12, t)
    if not LEGER and render.UpdateRefractTexture then
        local m = K.M("sk_onde")
        if S.ImgR ~= FrameNumber() then S.ImgR = FrameNumber() render.UpdateRefractTexture() end          -- une seule fois par image
        m:SetFloat("$refractamount", 0.02 * a)
        K.Sphere(c, R * 0.99, cam, { mat = "sk_onde", a0 = 1, a1 = 0, eu = 2, ev = 1, fn = fn, nt = 12, np = 18 })
    end
    local acc = Vector(v.x, v.y, 0) * -0.0011
    Liquide(c, R * 0.93, 0.30 + 0.02 * sin(t * 3 + g), acc.x + 0.10 * sin(t * 5 + g), acc.y + 0.10 * cos(t * 4.4 + g), t, a, g)
    -- petites bulles dans le liquide
    local li = {}
    for k = 1, 7 do
        local u = (t * (0.6 + 0.4 * H(g, k)) + H(g, k + 9)) % 1
        local an = H(g, k + 20) * 6.283
        local ra = R * 0.5 * H(g, k + 30)
        li[#li + 1] = { c.x + cos(an) * ra, c.y + sin(an) * ra, c.z - R * 0.82 + R * 0.5 * u, R * (0.04 + 0.05 * H(g, k + 40)), 0, 240, 252, 190, 220 * a * sin(pi * u) }
    end
    K.Sprites(li, "sk_goutte")
    K.Sphere(c, R, cam, { mat = "sk_film", a0 = 0.06, a1 = 0.95, p = 1.5, eu = 2, ev = 1, ou = t * 0.09 + g, ov = t * 0.2, fn = fn, a = 0.8 * a, nt = LEGER and 10 or 18, np = LEGER and 16 or 28 })
    K.Sphere(c, R * 1.004, cam, { mat = "sk_blanc", a0 = 0.0, a1 = 0.95, p = 5.5, col = { 252, 251, 255 }, fn = fn, a = a, nt = LEGER and 10 or 18, np = LEGER and 16 or 28 })
    Reflets(c, R * 1.012, cam, a, t)
    -- trainee de toutes petites bulles
    if sp > 60 then
        local tr = {}
        for k = 1, 9 do
            local u = (t * 1.6 + H(g, k + 50)) % 1
            local b = c - d * (R * 0.8 + 60 * u) + Vector((H(g, k + 60) - 0.5) * R, (H(g, k + 70) - 0.5) * R, (H(g, k + 80) - 0.5) * R + 10 * u)
            tr[#tr + 1] = { b.x, b.y, b.z, R * (0.05 + 0.10 * H(g, k + 90)) * (1 - u), 0, 246, 246, 255, 210 * a * (1 - u) }
        end
        K.Sprites(tr, "sk_goutte")
    end
end
local EV = {}
S.EV = EV
-- souffle : filet de bulles qui sort de la bouche
EV.souffle = function(ply, p0, dir, dur)
    -- 12/12 (Toshi : « au lieu de cracher, il fait je jette les cles, une anim de base GMod ») : plus de geste GMod ; le crachat
    -- est l'anim de lancer jouee apres les signes (ark_mudras/sh_lancers.lua, suiton D/C).
    K.Ajouter({ dur = dur + 1.2, dessin = function(t, cam)
        local o = IsValid(ply) and (ply:EyePos() + ply:GetAimVector() * 12 - Z * 4) or p0
        local li = {}
        for k = 0, 46 do
            local tk = 0.10 + k * (dur - 0.1) / 46
            local a = t - tk
            if a > 0 and a < 1.0 then
                local s = 60 + 190 * H(k, 1)
                local an = H(k, 2) * 6.283
                local x = o + dir * (s * (1 - exp(-2.4 * a)) * 0.8) + Vector(cos(an) * 26 * a, sin(an) * 26 * a, 26 * a * H(k, 3) + sin(a * 7 + k) * 3)
                li[#li + 1] = { x.x, x.y, x.z, (1.0 + 2.6 * H(k, 4) ^ 2) * L(0, 0.1, a), 0, 246, 247, 255, 230 * (1 - L(0.7, 1, a)) }
            end
        end
        K.Sprites(li, "sk_goutte")
    end })
end
-- eclat : le film se dechire, gerbe d'acide, onde, flaque si le sol est proche
EV.eclat = function(e, p, dir, R)
    local g = (p.x * 0.9 + p.y) % 89
    local sol = K.SolZ(p.x, p.y, p.z)
    local GO = K.GouttesPrep(p, 44, g, { v = 430, el = 1.35, r = 5.2, sol = sol, R = R * 0.6 })
    local GF = K.GouttesPrep(p, 26, g + 3, { v = 260, el = 1.5, r = 3.2, R = R })
    K.Secouer(2.4, 0.22)
    K.Ajouter({ dur = 1.5, dessin = function(t, cam)
        K.Lueur(p, R * 3.6, { 205, 240, 120 }, 0.75 * (1 - L(0, 0.16, t)))
        -- film qui se dechire : calotte qui s'ouvre
        if t < 0.16 then
            local k = L(0, 0.16, t)
            K.Sphere(p, R * (1.02 + 0.55 * k), cam, { mat = "sk_film", a0 = 0.2, a1 = 1, p = 1.2, eu = 3, ev = 2, a = 0.8 * (1 - k), nt = 14, np = 22, fn = function(x, y, z) return 1 + 0.25 * k * sin(x * 9 + g) * sin(y * 8) end })
        end
        -- langues d'acide
        for q = 1, 9 do
            local an, ph = q * 2.39996 + g, (H(g, q) - 0.35) * 1.5
            local d = Vector(cos(an) * cos(ph), sin(an) * cos(ph), sin(ph))
            local o = R * (0.4 + 2.7 * L(0, 0.22, t) ^ 0.55)
            local P = {}
            for i = 0, 8 do
                local u = i / 8
                local x = p + d * (o * (0.15 + 0.85 * u))
                P[#P + 1] = { x.x, x.y, max(x.z - 240 * t * t * u, sol + 1), R * 0.26 * max(sin(pi * u ^ 1.5), 0.02) ^ 0.8 * (1 - L(0.16, 0.42, t)) + 0.1, 1 }
            end
            K.Tube(P, cam, { c = K.ACIDE, a = 1 - L(0.22, 0.44, t), ns = 8, ou = -t, eu = 40 })
        end
        K.Gouttes(GO, t, cam, { 226, 246, 150 }, 1 - L(0.9, 1.5, t), 820)
        K.Gouttes(GF, t, cam, { 250, 250, 255 }, 1 - L(0.3, 0.7, t), 160)
        local u = L(0, 0.35, t)
        if u < 1 then
            local pts = {}
            local rr = R * (0.8 + 3.4 * u)
            local v = (cam - p):GetNormalized()
            local r1 = Vector(v.y, -v.x, 0):GetNormalized()
            local u1 = r1:Cross(v)
            for k = 0, 28 do
                local a = k / 28 * 6.2832
                local x = p + r1 * (cos(a) * rr) + u1 * (sin(a) * rr)
                pts[#pts + 1] = { x.x, x.y, x.z, 1.5 * (1 - u) + 0.05, 1 }
            end
            K.Tube(pts, cam, { c = { { 255, 255, 255 }, { 226, 240, 190 } }, a = 0.9 * (1 - u), ns = 6, ou = -t * 2, eu = 60 })
        end
    end })
    if p.z - sol < 95 then
        local av, sec = K.CUR, K.Secouer
        K.CUR = { k = 0.30, o = Vector(p.x, p.y, sol) }
        K.Secouer = function() end
        pcall(K.EVT.flaque, nil, Vector(p.x, p.y, sol), Z, 210)
        K.CUR, K.Secouer = av, sec
    end
end
net.Receive("ArkSaiken_Bulles", function()
    local nom, e, p, d, v = net.ReadString(), net.ReadEntity(), net.ReadVector(), net.ReadVector(), net.ReadFloat()
    if EV[nom] then K.AvecTech("saiken:bulles", EV[nom], e, p, d, v) end         -- 08/12 : surveillance FPS (cl_sk.lua)
end)

