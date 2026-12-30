-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/komyoton/cl_komyo_plumes.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON : PLUMES DE LUMIÈRE (client) — ailes, phénix, plumes libres, fleur.
--
-- Une plume = un quad texturé (arkaia_komyoton_plume*), dessiné en DEUX passes :
-- un corps translucide (texture blanche, alpha = masque net, couleur crème) qui
-- reste lisible en plein jour, puis la lumière ADDITIVE (texture avec halo).
-- Additif seul = invisible sur le sable ou un ciel clair.
--
-- Aile = squelette à 3 segments (bras, avant-bras, main) dans un plan ; six
-- rangs de plumes posés le long des os ; une onde de lumière les parcourt.
-- Phénix = anneaux de plumes (corps), aigrette, queue en éventail, deux ailes
-- horizontales et trois rubans de traîne qui suivent la trajectoire.
--
-- Aucune allocation au dessin : scalaires, vecteurs de travail, réserves fixes.

ARK_KOMYO_PLUMES = ARK_KOMYO_PLUMES or {}
local A, K = ARK_KOMYO_PLUMES, ARK_KOMYO
local sin, cos, rad, sqrt, exp, min, abs = math.sin, math.cos, math.rad, math.sqrt, math.exp, math.min, math.abs
local TAU = math.pi * 2

local function MatA(nom, tex)
    return CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$additive"] = "1", ["$translucent"] = "1",
        ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
end
local function MatC(nom, tex)
    return CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$translucent"] = "1",
        ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
end
local DOS = "slayn/arkaia/arkaia_komyoton/arkaia_komyoton_"
-- [type] = { lumière additive, corps translucide } ; 1 = rémige longue, 2 = couverture courte
local MATS = {
    { MatA("ArkKomyoPlumeL", DOS .. "plume"), MatC("ArkKomyoPlumeLC", DOS .. "plume_corps") },
    { MatA("ArkKomyoPlumeC", DOS .. "plume_courte"), MatC("ArkKomyoPlumeCC", DOS .. "plume_courte_corps") },
}
local M_HALO = MatA("ArkKomyoPlumeH", "slayn/arkaia/arkaia_effects/softglow")

A.BASE = { 255, 246, 222 }
A.POINTE = { 255, 176, 64 }

local v1, v2, v3, v4 = Vector(), Vector(), Vector(), Vector()
local function Sommet(v, u, t, r, g, b, a)
    mesh.Position(v) mesh.TexCoord(0, u, t) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
end
-- couleurs d'une plume : corps (translucide) = crème plein, seul l'alpha baisse ;
-- lumière (additive) = couleur et alpha baissent ensemble
local function Couleurs(chaud, f, corps)
    local B, T = A.BASE, A.POINTE
    local tr = 0.35 + 0.65 * chaud
    if corps then tr = tr * 0.35 end
    local fc = corps and 1 or f
    return B[1] * fc, B[2] * fc, B[3] * fc,
        (B[1] + (T[1] - B[1]) * tr) * fc, (B[2] + (T[2] - B[2]) * tr) * fc, (B[3] + (T[3] - B[3]) * tr) * fc,
        min(255, 255 * f)
end
-- émet un quad : base (bx,by,bz), axe (dx,dy,dz), largeur (wx,wy,wz) unitaire, longueur L, demi-largeur hw
local function QuadPlume(bx, by, bz, dx, dy, dz, wx, wy, wz, L, hw, br, bg, bb, pr, pg, pb, al)
    v1.x, v1.y, v1.z = bx - wx * hw, by - wy * hw, bz - wz * hw
    v2.x, v2.y, v2.z = bx + wx * hw, by + wy * hw, bz + wz * hw
    v3.x, v3.y, v3.z = v2.x + dx * L, v2.y + dy * L, v2.z + dz * L
    v4.x, v4.y, v4.z = v1.x + dx * L, v1.y + dy * L, v1.z + dz * L
    Sommet(v1, 0, 1, br, bg, bb, al)
    Sommet(v2, 1, 1, br, bg, bb, al)
    Sommet(v3, 1, 0, pr, pg, pb, al)
    Sommet(v4, 0, 0, pr, pg, pb, al)
end

-- ═══ AILE ════════════════════════════════════════════════════════════════════
-- plumes construites : { bx, by, ang, L, W, type, rang, chaud }
local plumes = {}
local nPlumes, nLongues, nCourtes = 0, 0, 0
local OS_ = { 0, 0, 0, 0, 0, 0, 0, 0 }
local function Ajouter(bx, by, ang, L, W, typ, rang, chaud)
    nPlumes = nPlumes + 1
    local p = plumes[nPlumes]
    if not p then p = {} plumes[nPlumes] = p end
    p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8] = bx, by, ang, L, W, typ, rang, chaud
    if typ == 1 then nLongues = nLongues + 1 else nCourtes = nCourtes + 1 end
end
local function Dir(a) a = rad(a) return cos(a), sin(a) end
local function Lp(k, a, b) return a + (b - a) * k end

-- E : longueur d'une aile ; ouv : 0 repliée -> 1 déployée ; bat : battement -1..1
local function Construire(E, ouv, bat)
    nPlumes, nLongues, nCourtes = 0, 0, 0
    local l1, l2, l3 = E * 0.26, E * 0.3, E * 0.26
    local t1 = Lp(ouv, -70, 30) + 26 * bat
    local t2 = Lp(ouv, 165, 16) - 10 * bat
    local t3 = Lp(ouv, -150, 20) - 14 * bat
    local a1, a2, a3 = t1, t1 + t2, t1 + t2 + t3
    local x1, y1 = Dir(a1) x1, y1 = x1 * l1, y1 * l1
    local dx, dy = Dir(a2)
    local x2, y2 = x1 + dx * l2, y1 + dy * l2
    dx, dy = Dir(a3)
    local x3, y3 = x2 + dx * l3, y2 + dy * l3
    local o = 0.4 + 0.6 * ouv
    for i = 1, 12 do       -- rémiges : en éventail sur la main
        local k = (i - 1) / 11
        local q = 0.05 + 0.93 * k
        local L = E * Lp(k, 0.44, 0.62) * o
        Ajouter(Lp(q, x2, x3), Lp(q, y2, y3), a3 - Lp(k, 80, 4) * (0.35 + 0.65 * ouv), L, L * 0.5, 1, 0, 0.3 + 0.7 * k)
    end
    for i = 1, 16 do       -- secondaires : avant-bras
        local k = (i - 1) / 15
        local L = E * (0.37 + 0.025 * sin(i * 1.7)) * o
        Ajouter(Lp(k, x1, x2), Lp(k, y1, y2), a2 - Lp(k, 100, 86), L, L * 0.5, 1, 0.5, 0.25)
    end
    for i = 1, 6 do        -- tertiaires : bras
        local k = (i - 1) / 5
        local q = 0.2 + 0.8 * k
        local L = E * Lp(k, 0.22, 0.33) * o
        Ajouter(Lp(q, 0, x1), Lp(q, 0, y1), a1 - 108, L, L * 0.5, 1, 0.8, 0.15)
    end
    local oc = 0.5 + 0.5 * ouv
    for i = 1, 20 do       -- grandes couvertures
        local k = (i - 1) / 19
        local bx, by, ab
        if k < 0.6 then local q = k / 0.6 bx, by, ab = Lp(q, x1, x2), Lp(q, y1, y2), a2
        else local q = (k - 0.6) / 0.4 bx, by, ab = Lp(q, x2, x3), Lp(q, y2, y3), a3 end
        local L = E * 0.19 * oc
        Ajouter(bx, by, ab - 96, L, L * 0.75, 2, 1.2, 0.1)
    end
    for i = 1, 18 do       -- petites couvertures
        local k = (i - 1) / 17
        local bx, by, ab
        if k < 0.45 then local q = k / 0.45 bx, by, ab = Lp(q, 0, x1), Lp(q, 0, y1), a1
        else local q = (k - 0.45) / 0.55 bx, by, ab = Lp(q, x1, x2), Lp(q, y1, y2), a2 end
        local L = E * 0.11 * oc
        Ajouter(bx, by, ab - 92, L, L * 0.75, 2, 1.8, 0)
    end
    for i = 1, 16 do       -- liseré du bord d'attaque
        local k = (i - 1) / 15
        local bx, by, ab
        if k < 0.3 then local q = k / 0.3 bx, by, ab = Lp(q, 0, x1), Lp(q, 0, y1), a1
        elseif k < 0.7 then local q = (k - 0.3) / 0.4 bx, by, ab = Lp(q, x1, x2), Lp(q, y1, y2), a2
        else local q = (k - 0.7) / 0.3 bx, by, ab = Lp(q, x2, x3), Lp(q, y2, y3), a3 end
        local L = E * 0.07 * oc
        Ajouter(bx, by, ab - 60, L, L * 0.75, 2, 2.4, 0)
    end
    OS_[1], OS_[2], OS_[3], OS_[4], OS_[5], OS_[6], OS_[7], OS_[8] = 0, 0, x1, y1, x2, y2, x3, y3
end

-- repère du plan de l'aile : e1 dehors, e2 haut (U), n normale
local e1x, e1y, e1z, e2x, e2y, e2z, nx, ny, nz = 0, 0, 0, 0, 0, 0, 0, 0, 0
local function Repere(st)
    local F, R, U = st.F, st.R, st.U
    local cote = st.cote
    local cr, sr = cos(rad(st.recul or 22)), sin(rad(st.recul or 22))
    e1x, e1y, e1z = R.x * cote * cr - F.x * sr, R.y * cote * cr - F.y * sr, R.z * cote * cr - F.z * sr
    local ci, si = cos(rad(st.incl or 18)), sin(rad(st.incl or 18))
    local ux, uy, uz = 0, 0, 1
    if U then ux, uy, uz = U.x, U.y, U.z end
    e2x, e2y, e2z = ux * ci - F.x * si, uy * ci - F.y * si, uz * ci - F.z * si
    local r = st.rot
    if r and r ~= 0 then
        local c, s = cos(rad(r)), sin(rad(r))
        local ax, ay, az = e1x, e1y, e1z
        e1x, e1y, e1z = ax * c + e2x * s, ay * c + e2y * s, az * c + e2z * s
        e2x, e2y, e2z = -ax * s + e2x * c, -ay * s + e2y * c, -az * s + e2z * c
    end
    nx, ny, nz = e1y * e2z - e1z * e2y, e1z * e2x - e1x * e2z, e1x * e2y - e1y * e2x
    local l = sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
    nx, ny, nz = nx / l, ny / l, nz / l
end

-- passe : 1 lumière, 2 corps, 3 halo (rémiges seulement)
local function Passe(st, typ, passe)
    local o, E, cote, I, vague = st.o, st.E, st.cote, min(1, st.intens), st.vague or -1
    for i = 1, nPlumes do
        local p = plumes[i]
        if p[6] == typ then
            local bx, by, L, W, rang = p[1], p[2], p[4], p[5], p[7]
            local dx, dy = Dir(p[3])
            local off = rang * cote
            local px = o.x + e1x * bx + e2x * by + nx * off
            local py = o.y + e1y * bx + e2y * by + ny * off
            local pz = o.z + e1z * bx + e2z * by + nz * off
            local d = sqrt(bx * bx + by * by) / E + 0.35 * (1 - rang / 2.4)
            local w = vague >= 0 and exp(-((d - vague) / 0.12) ^ 2) or 0
            local f
            if passe == 3 then f = I * (0.34 + 0.5 * w)
            elseif passe == 2 then f = I * 0.92
            else f = I * (0.7 + 0.9 * w) end
            f = min(f, 1)
            local br, bg, bb, pr, pg, pb, al = Couleurs(p[8], f, passe == 2)
            QuadPlume(px, py, pz,
                e1x * dx + e2x * dy, e1y * dx + e2y * dy, e1z * dx + e2z * dy,
                -e1x * dy + e2x * dx, -e1y * dy + e2y * dx, -e1z * dy + e2z * dx,
                passe == 3 and L * 1.08 or L, W * (passe == 3 and 0.9 or 0.5), br, bg, bb, pr, pg, pb, al)
        end
    end
end

-- st : { o, F, R, U?, cote (+1/-1), E, ouv, bat, intens, recul, incl, rot?, vague? } (table réutilisée par l'appelant)
function A.Aile(st)
    if st.ouv <= 0.01 or st.intens <= 0.01 then return end
    Construire(st.E, st.ouv, st.bat or 0)
    Repere(st)
    render.SetMaterial(M_HALO) mesh.Begin(MATERIAL_QUADS, nLongues) Passe(st, 1, 3) mesh.End()
    render.SetMaterial(MATS[1][2]) mesh.Begin(MATERIAL_QUADS, nLongues) Passe(st, 1, 2) mesh.End()
    render.SetMaterial(MATS[2][2]) mesh.Begin(MATERIAL_QUADS, nCourtes) Passe(st, 2, 2) mesh.End()
    render.SetMaterial(MATS[1][1]) mesh.Begin(MATERIAL_QUADS, nLongues) Passe(st, 1, 1) mesh.End()
    render.SetMaterial(MATS[2][1]) mesh.Begin(MATERIAL_QUADS, nCourtes) Passe(st, 2, 1) mesh.End()
end
-- point de l'aile : 1 épaule, 2 coude, 3 poignet, 4 bout de la main ; écrit dans out
function A.Point(st, k, out)
    Construire(st.E, st.ouv, st.bat or 0)
    Repere(st)
    local x, y = OS_[k * 2 - 1], OS_[k * 2]
    out.x, out.y, out.z = st.o.x + e1x * x + e2x * y, st.o.y + e1y * x + e2y * y, st.o.z + e1z * x + e2z * y
    return out
end
-- milieu d'une plume au hasard parmi les longues ; écrit dans out
function A.PlumeAuHasard(st, out)
    Construire(st.E, st.ouv, st.bat or 0)
    Repere(st)
    local p = plumes[math.random(1, 34)]
    local dx, dy = Dir(p[3])
    local x, y = p[1] + dx * p[4] * 0.6, p[2] + dy * p[4] * 0.6
    out.x, out.y, out.z = st.o.x + e1x * x + e2x * y, st.o.y + e1y * x + e2y * y, st.o.z + e1z * x + e2z * y
    return out, p[4]
end
-- pointe de la rémige i (1..12) ; écrit dans out
function A.PointeRemige(st, i, out)
    Construire(st.E, st.ouv, st.bat or 0)
    Repere(st)
    local p = plumes[i]
    local dx, dy = Dir(p[3])
    local x, y = p[1] + dx * p[4], p[2] + dy * p[4]
    out.x, out.y, out.z = st.o.x + e1x * x + e2x * y, st.o.y + e1y * x + e2y * y, st.o.z + e1z * x + e2z * y
    return out
end

-- ═══ PLUMES ISOLÉES (corps du phénix, fléchettes, fleur) ═══════════════════
-- lot : { bx,by,bz, dx,dy,dz, wx,wy,wz, L, W, chaud, f } par type
local lot = { {}, {} }
local nlot = { 0, 0 }
function A.Debut() nlot[1], nlot[2] = 0, 0 end
-- base, axe unitaire, largeur unitaire, longueur, largeur totale, chaleur 0..1, intensité 0..1
function A.Plume(typ, bx, by, bz, dx, dy, dz, wx, wy, wz, L, W, chaud, f)
    if f <= 0.01 then return end
    local n = nlot[typ] + 1
    nlot[typ] = n
    local q = lot[typ][n]
    if not q then q = {} lot[typ][n] = q end
    q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8], q[9], q[10], q[11], q[12], q[13] =
        bx, by, bz, dx, dy, dz, wx, wy, wz, L, W, chaud, min(1, f)
end
local function Vider(typ, corps)
    local n = nlot[typ]
    if n == 0 then return end
    render.SetMaterial(MATS[typ][corps and 2 or 1])
    mesh.Begin(MATERIAL_QUADS, n)
    local L = lot[typ]
    for i = 1, n do
        local q = L[i]
        local br, bg, bb, pr, pg, pb, al = Couleurs(q[12], q[13] * (corps and 0.92 or 0.75), corps)
        QuadPlume(q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8], q[9], q[10], q[11] * 0.5, br, bg, bb, pr, pg, pb, al)
    end
    mesh.End()
end
function A.Fin()
    Vider(1, true) Vider(2, true)
    Vider(1, false) Vider(2, false)
end

-- ═══ PLUMES LIBRES (tombent en tournoyant) ═════════════════════════════════
local MAXL = 160
local libres = {}
for i = 1, MAXL do libres[i] = { mort = true } end
local nLibres = 0
function A.Lacher(px, py, pz, vx, vy, vz, long, vie)
    for i = 1, MAXL do
        local f = libres[i]
        if f.mort then
            f.mort = false
            nLibres = nLibres + 1
            f.x, f.y, f.z, f.vx, f.vy, f.vz = px, py, pz, vx, vy, vz
            f.L, f.vie, f.t0 = long or 30, vie or 2.5, CurTime()
            f.a, f.b = math.Rand(0, TAU), math.Rand(-1, 1)
            f.va, f.vb, f.ph = math.Rand(-4, 4), math.Rand(-3, 3), math.Rand(0, TAU)
            return
        end
    end
end
function A.MajLibres(dt)
    if nLibres <= 0 then return end
    local t = CurTime()
    local fr = exp(-1.6 * dt)
    for i = 1, MAXL do
        local f = libres[i]
        if not f.mort then
            if t - f.t0 > f.vie then f.mort = true nLibres = nLibres - 1 else
                f.vx, f.vy = f.vx * fr, f.vy * fr
                f.vz = math.max(-60, f.vz * fr - 70 * dt)
                local sw = sin((t - f.t0) * 3 + f.ph) * 40
                f.x, f.y, f.z = f.x + (f.vx + sw) * dt, f.y + f.vy * dt, f.z + f.vz * dt
                f.a, f.b = f.a + f.va * dt, f.b + f.vb * dt
            end
        end
    end
end
function A.DessinerLibres()
    if nLibres <= 0 then return end
    local t = CurTime()
    A.Debut()
    for i = 1, MAXL do
        local f = libres[i]
        if not f.mort then
            local k = (t - f.t0) / f.vie
            local cb = cos(f.b)
            local dx, dy, dz = cos(f.a) * cb, sin(f.a) * cb, sin(f.b)
            A.Plume(1, f.x - dx * f.L * 0.5, f.y - dy * f.L * 0.5, f.z - dz * f.L * 0.5, dx, dy, dz, -sin(f.a), cos(f.a), 0,
                f.L, f.L * 0.42, 0.6, min(1, k * 6) * (1 - k) ^ 1.2)
        end
    end
    A.Fin()
end
function A.Actif() return nLibres > 0 end
function A.ViderLibres()
    for i = 1, MAXL do libres[i].mort = true end
    nLibres = 0
end

-- ═══ FLEUR DE PLUMES (rosace couchée au sol qui s'ouvre, a : 0..1) ═════════
function A.Fleur(cx, cy, cz, a, rayon, n, rotation)
    local I = min(1, a * 6) * (1 - a) ^ 1.3
    if I <= 0.01 then return end
    local ouv = 1 - (1 - min(1, a * 1.6)) ^ 3
    A.Debut()
    for rang = 0, 2 do
        local m = n - rang * 6
        local L = rayon * (1 - rang * 0.28) * ouv
        for i = 0, m - 1 do
            local ang = (i + rang * 0.5) / m * TAU + (rotation or 0) + rang * 0.2
            local ca, sa = cos(ang), sin(ang)
            local dz = 0.06 + rang * 0.05
            local l = sqrt(1 + dz * dz)
            local off = rayon * 0.08 * rang * ouv
            A.Plume(1, cx + ca * off, cy + sa * off, cz + 1 + rang, ca / l, sa / l, dz / l, -sa, ca, 0,
                L, L * 0.42, 0.5 + 0.25 * rang, I * (1 - rang * 0.15))
        end
    end
    A.Fin()
end

-- ═══ PHÉNIX ══════════════════════════════════════════════════════════════════
local HIST = 40
function A.NouveauPhenix(taille)
    local o = { p = Vector(), F = Vector(1, 0, 0), U = Vector(0, 0, 1), R = Vector(0, -1, 0), s = taille or 1,
        ouv = 0, intens = 0, ph = 0, flap = 0, t = 0, freq = 1.4, vague = -1, hist = {}, nh = 0, tete = 0,
        ep = Vector(), st = {} }
    for i = 1, HIST do o.hist[i] = { x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, t = -99 } end
    for c = 1, 2 do o.st[c] = { o = Vector(), F = o.U, R = o.R, U = o.F, cote = c == 1 and 1 or -1, E = 200 * o.s,
        ouv = 0, bat = 0, intens = 0, recul = 0, incl = 0, rot = -64 } end
    return o
end

-- pose : position, direction de vol (unitaire), roulis (rad)
function A.PoserPhenix(o, px, py, pz, fx, fy, fz, roulis, dt)
    o.p.x, o.p.y, o.p.z = px, py, pz
    local l = sqrt(fx * fx + fy * fy + fz * fz) + 1e-6
    fx, fy, fz = fx / l, fy / l, fz / l
    o.F.x, o.F.y, o.F.z = fx, fy, fz
    -- R = F x haut, U = R x F
    local rx, ry = fy, -fx
    local lr = sqrt(rx * rx + ry * ry)
    if lr < 1e-3 then rx, ry, lr = 0, -1, 1 end
    rx, ry = rx / lr, ry / lr
    local ux, uy, uz = -fz * ry, fz * rx, fx * ry - fy * rx
    local c, s = cos(roulis or 0), sin(roulis or 0)
    o.R.x, o.R.y, o.R.z = rx * c + ux * s, ry * c + uy * s, uz * s
    o.U.x, o.U.y, o.U.z = ux * c - rx * s, uy * c - ry * s, uz * c
    o.t = o.t + dt
    o.ph = o.ph + dt * o.freq * TAU
    o.flap = sin(o.ph)
    -- historique de la queue (anneau)
    o.tete = o.tete % HIST + 1
    o.nh = min(HIST, o.nh + 1)
    local h = o.hist[o.tete]
    local s62 = 62 * o.s
    h.x, h.y, h.z = px - fx * s62, py - fy * s62, pz - fz * s62
    h.rx, h.ry, h.rz = o.R.x, o.R.y, o.R.z
    h.t = o.t
end

local pa, pb, pc = Vector(), Vector(), Vector()
function A.BoutAile(o, cote, out)
    local st = o.st[cote]
    return A.Point(st, 4, out)
end

function A.DessinerPhenix(o)
    if o.intens <= 0.01 then return end
    local s, F, U, R, p, I = o.s, o.F, o.U, o.R, o.p, min(1, o.intens)
    local t = o.t
    local C, Or = K.CREME, K.OR
    local ond = 3 * s * sin(t * 5)
    -- tête, cou, queue
    local tx, ty, tz = p.x + F.x * 64 * s + U.x * (12 * s + ond), p.y + F.y * 64 * s + U.y * (12 * s + ond), p.z + F.z * 64 * s + U.z * (12 * s + ond)
    local cx, cy, cz = p.x + F.x * 38 * s + U.x * 5 * s, p.y + F.y * 38 * s + U.y * 5 * s, p.z + F.z * 38 * s + U.z * 5 * s
    local qx, qy, qz = p.x - F.x * 62 * s - U.x * ond, p.y - F.y * 62 * s - U.y * ond, p.z - F.z * 62 * s - U.z * ond
    -- ailes : horizontales, battement autour de l'axe du corps
    local ex, ey, ez = p.x + F.x * 14 * s + U.x * 6 * s, p.y + F.y * 14 * s + U.y * 6 * s, p.z + F.z * 14 * s + U.z * 6 * s
    for c = 1, 2 do
        local st = o.st[c]
        local cs = st.cote * 9 * s
        st.o.x, st.o.y, st.o.z = ex + R.x * cs, ey + R.y * cs, ez + R.z * cs
        st.E, st.ouv, st.bat, st.intens = 200 * s, o.ouv, 0.25 * o.flap, I
        st.recul, st.vague = -o.flap * 38 - 6, o.vague
        A.Aile(st)
    end
    A.Debut()
    -- corps : anneaux de plumes courtes couchées vers l'arrière
    for anneau = 0, 4 do
        local k = anneau / 4
        local bx0, by0, bz0 = cx + (qx - cx) * k, cy + (qy - cy) * k, cz + (qz - cz) * k
        local ray = (8 + 10 * sin(math.pi * (0.25 + 0.75 * k))) * s
        for j = 0, 6 do
            local a = j / 7 * TAU + anneau * 0.45
            local ca, sa = cos(a), sin(a)
            local rx, ry, rz = R.x * ca + U.x * sa, R.y * ca + U.y * sa, R.z * ca + U.z * sa
            local dx, dy, dz = -F.x * 0.9 + rx * 0.32, -F.y * 0.9 + ry * 0.32, -F.z * 0.9 + rz * 0.32
            local l = sqrt(dx * dx + dy * dy + dz * dz)
            dx, dy, dz = dx / l, dy / l, dz / l
            local wx, wy, wz = ry * dz - rz * dy, rz * dx - rx * dz, rx * dy - ry * dx
            l = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
            A.Plume(2, bx0 + rx * ray, by0 + ry * ray, bz0 + rz * ray, dx, dy, dz, wx / l, wy / l, wz / l,
                (30 - 8 * k) * s, (20 - 4 * k) * s, 0.2 + 0.4 * k, I)
        end
    end
    -- aigrette et queue : longues plumes (largeur = axe x haut)
    for j = -2, 2 do
        local aj = abs(j)
        local dx, dy, dz = -F.x * 0.75 + U.x * (0.62 - aj * 0.08) + R.x * j * 0.16, -F.y * 0.75 + U.y * (0.62 - aj * 0.08) + R.y * j * 0.16,
            -F.z * 0.75 + U.z * (0.62 - aj * 0.08) + R.z * j * 0.16
        local l = sqrt(dx * dx + dy * dy + dz * dz)
        dx, dy, dz = dx / l, dy / l, dz / l
        local wx, wy, wz = dy * U.z - dz * U.y, dz * U.x - dx * U.z, dx * U.y - dy * U.x
        l = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
        A.Plume(1, tx - F.x * 4 * s, ty - F.y * 4 * s, tz - F.z * 4 * s, dx, dy, dz, wx / l, wy / l, wz / l, (48 - aj * 7) * s, 11 * s, 0.8, I)
    end
    for j = -3, 3 do
        local a = j * 0.2
        local ca, sa = cos(a), sin(a)
        local up = 0.06 * sin(t * 4 + j) - 0.1
        local dx, dy, dz = -F.x * ca + R.x * sa + U.x * up, -F.y * ca + R.y * sa + U.y * up, -F.z * ca + R.z * sa + U.z * up
        local l = sqrt(dx * dx + dy * dy + dz * dz)
        dx, dy, dz = dx / l, dy / l, dz / l
        local wx, wy, wz = dy * U.z - dz * U.y, dz * U.x - dx * U.z, dx * U.y - dy * U.x
        l = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
        A.Plume(1, qx, qy, qz, dx, dy, dz, wx / l, wy / l, wz / l, (118 - abs(j) * 12) * s, 30 * s, 1, I)
    end
    A.Fin()
    -- lueurs du corps, tête, bec
    for k = 0, 4 do
        pa.x, pa.y, pa.z = cx + (qx - cx) * k / 4, cy + (qy - cy) * k / 4, cz + (qz - cz) * k / 4
        K.Lueur(pa, (70 - 8 * k) * s, Or[1], Or[2], Or[3], 150 * I)
    end
    K.Lueur(p, 40 * s, 255, 255, 255, 200 * I)
    pa.x, pa.y, pa.z = tx, ty, tz
    K.Lueur(pa, 26 * s, 255, 250, 235, 255 * I)
    K.Lueur(pa, 60 * s, 255, 255, 255, 120 * I, "etoile", t * 0.8)
    pb.x, pb.y, pb.z = tx + F.x * 22 * s - U.x * 3 * s, ty + F.y * 22 * s - U.y * 3 * s, tz + F.z * 22 * s - U.z * 3 * s
    K.Faisceau(pa, pb, 7 * s, "rayon", 255, 255, 255, 255 * I, 0, 0, 2, 1)
    -- rubans de traîne (historique de la queue)
    local H = o.hist
    if o.nh > 2 then
        for r = -1, 1 do
            local col = r == 0 and C or Or
            for n = 2, o.nh do
                local h1 = H[(o.tete - n + 1 - 1) % HIST + 1]
                local h0 = H[(o.tete - n + 2 - 1) % HIST + 1]
                local age = o.t - h1.t
                local al = math.Clamp(1 - age / 0.9, 0, 1) * I
                if al > 0.01 then
                    local e0 = r * 14 * s * (1 + (o.t - h0.t) * 2)
                    local e1 = r * 14 * s * (1 + age * 2)
                    pb.x, pb.y, pb.z = h0.x + h0.rx * e0, h0.y + h0.ry * e0, h0.z + h0.rz * e0
                    pc.x, pc.y, pc.z = h1.x + h1.rx * e1, h1.y + h1.ry * e1, h1.z + h1.rz * e1
                    K.Faisceau(pb, pc, (r == 0 and 26 or 14) * s * al, "plasma", col[1], col[2], col[3], 200 * al, 0, 0, 1, n)
                    if r == 0 then K.Faisceau(pb, pc, 8 * s * al, "rayon", 255, 255, 255, 255 * al, 0, 0, 1, n + 50) end
                end
            end
        end
    end
end

