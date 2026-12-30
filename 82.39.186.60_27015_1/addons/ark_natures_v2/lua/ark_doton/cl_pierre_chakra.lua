-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/cl_pierre_chakra.lua
-- ark_doton/cl_pierre_chakra.lua (27/11/2026) : DA « PIERRE + CHAKRA » du Doton (Toshi : « fait en sorte que le doton soie aussi beau que
-- les autre il me semble qu il es trop simple »). RENDU SEULEMENT : mouvements, minutages, nombre de rochers, degats et mudras de la
-- version validee ne changent pas (la regle « PCF seulement » est levee pour le rendu le 27/11). Rang D (Garde de pierre) d'abord.
--   * rochers DESSINES : coque d'encre noire (contour), aplats a 3 paliers (rampe pc_warp), texture de pierre dessinee (pc_roche),
--     fissures AMBRE lumineuses (passe additive pc_roche_lueur, halo cuit), 2 coques de halo ambre autour de la silhouette,
--     lueur derriere, ruban de chakra et poussiere dessinee dans le sillage, lumiere dynamique ambre ;
--   * poussiere = VOLUTES OCRE DESSINEES (cercles unis : trait d'encre, ombre, ton moyen, reflet, spirale) : jamais de nuage flou ;
--   * sol : fissures sombres + lueur ambre (etoile dessinee, fissures de la reference T_GroundCrack02), anneaux d'onde ;
--   * impact : eclair en etoile, lueur, onde, debris (petits rochers dessines, braises qui refroidissent), eclats, volutes rasantes.
-- Effets declenches par le serveur avec le canal PCF habituel (ctx:Fx) sous des noms « arkaia_doton_pc_* » interceptes par
-- cl_moteur.lua (E.FX_LUA). Interrupteur : ark_doton_pierre_chakra 0|1 (garde.lua, replique).
-- Textures : D:\ss_doton\outils\gen_tex_pierre_chakra.py -> materials/slayn/arkaia/arkaia_doton/pc/.
if SERVER then return end

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON
local PC = E.PC or {}
E.PC = PC
E.FX_LUA = E.FX_LUA or {}

local sin, cos, sqrt, floor, min, max, pi, exp, abs = math.sin, math.cos, math.sqrt, math.floor, math.min, math.max, math.pi, math.exp, math.abs
local Z = Vector(0, 0, 1)
local DOS = "slayn/arkaia/arkaia_doton/pc/"
local MATS = {}
local function M(n)
    local m = MATS[n]
    if not m then m = Material(DOS .. n) MATS[n] = m end
    return m
end
PC.Mat = M
local M_PLEIN = CreateMaterial("ArkDotonPcPlein1", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$additive"] = "1",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1", ["$nofog"] = "1" })

function PC.Actif()
    local cv = GetConVar("ark_doton_pierre_chakra")
    return not cv or cv:GetBool()
end

local function L(a, b, x)
    local t = (x - a) / (b - a)
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    return t * t * (3 - 2 * t)
end
local function H(k, s) local x = sin(k * 12.9898 + s * 78.233 + 3.1) * 43758.5453 return x - floor(x) end
PC.L, PC.H = L, H

-- palette (sRGB)
local INK = { 60, 38, 21 }
local OC_OMBRE = { 146, 108, 66 }
local OC = { 192, 154, 102 }
local OC_CLAIR = { 230, 204, 152 }
local CREME = { 255, 242, 196 }
local AMBRE = { 255, 156, 46 }
local AMBRE_F = { 255, 104, 18 }
PC.INK, PC.OC, PC.AMBRE = INK, OC, AMBRE

local function Sol(p, haut)
    local tr = util.TraceLine({ start = p + Vector(0, 0, haut or 60), endpos = p - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos, tr.HitNormal end
    return Vector(p), Vector(0, 0, 1)
end
PC.Sol = Sol

-- ===================================================================================== registre des effets
local FX = {}
PC._FX = FX
function PC.Ajouter(e)
    e.t0 = (e.t0 or CurTime()) + (e.retard or 0)
    FX[#FX + 1] = e
    return e
end
local function Vider()
    for i = #FX, 1, -1 do
        local e = FX[i]
        if e.Fin then pcall(e.Fin, e) end
        FX[i] = nil
    end
end
PC.Vider = Vider
hook.Add("PostCleanupMap", "ArkDotonPC", Vider)

-- ===================================================================================== lumiere dynamique ambre
local nLum = 0
function PC.Lumiere(pos, o)
    nLum = (nLum + 1) % 24
    return PC.Ajouter({ id = 0x4D70 + nLum, pos = Vector(pos), vie = o.vie or 0.6, retard = o.retard, r = o.r or 255, g = o.g or 146, b = o.b or 52,
        br = o.br or 3, taille = o.taille or 300, scint = o.scint or 0.15, suivre = o.suivre,
        Penser = function(e, a)
            local dl = DynamicLight(e.id)
            if not dl then return end
            local k = 1 - L(0.15 * e.vie, e.vie, a)
            if e.suivre then local p = e.suivre() if p then e.pos = p end end
            dl.pos = e.pos
            dl.r, dl.g, dl.b = e.r, e.g, e.b
            dl.brightness = e.br * k * (1 - e.scint + e.scint * sin(a * 47 + e.id))
            dl.size = e.taille * (0.6 + 0.4 * k)
            dl.decay = 0
            dl.dietime = CurTime() + 0.05
        end })
end

-- ===================================================================================== maillage : disques, bandes
local VP = Vector()
local function Sommet(x, y, z, r, g, b, a, u, v)
    VP:SetUnpacked(x, y, z)
    mesh.Position(VP)
    mesh.Color(r, g, b, a)
    if u then mesh.TexCoord(0, u, v) end
    mesh.AdvanceVertex()
end
local SEG = 18
local CS, SN = {}, {}
for i = 0, SEG do CS[i] = cos(i / SEG * 2 * pi) SN[i] = sin(i / SEG * 2 * pi) end

-- disque plein dans le plan (R, U) : SEG triangles
local function Disque(cx, cy, cz, Rx, Ry, Rz, Ux, Uy, Uz, r, c, a)
    local cr, cg, cb = c[1], c[2], c[3]
    for i = 0, SEG - 1 do
        local c0, s0, c1, s1 = CS[i] * r, SN[i] * r, CS[i + 1] * r, SN[i + 1] * r
        Sommet(cx, cy, cz, cr, cg, cb, a)
        Sommet(cx + Rx * c1 + Ux * s1, cy + Ry * c1 + Uy * s1, cz + Rz * c1 + Uz * s1, cr, cg, cb, a)
        Sommet(cx + Rx * c0 + Ux * s0, cy + Ry * c0 + Uy * s0, cz + Rz * c0 + Uz * s0, cr, cg, cb, a)
    end
end

-- ===================================================================================== VOLUTE OCRE DESSINEE
-- o : pos, v (Vector), R (taille, u), vie, frein (1/s), montee (u/s), tour (rad/s), nc (cercles), retard, spirale (bool), graine
local LUM2 = { -0.42, 0.56 }                -- lumiere de l'image : en haut a gauche
local function VoluteDessin(e, a, cam)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    local fr = e.frein
    local d = (fr > 0) and (1 - exp(-fr * a)) / fr or a
    local px = e.pos.x + e.v.x * d
    local py = e.pos.y + e.v.y * d
    local pz = e.pos.z + e.v.z * d + e.montee * a
    local S = e.R * (0.28 + 0.72 * (1 - (1 - min(u / 0.24, 1)) ^ 2.6)) * (1 + 0.22 * u)
    pz = max(pz, e.sol + 0.42 * S)
    local Rv, Uv = cam.R, cam.U
    local th = e.tour * a + e.th0
    local ct, st = cos(th), sin(th)
    local al = 255 * (1 - L(0.88, 1.0, u))
    if al < 2 then return end
    -- cercles en coordonnees image
    local C = e.C
    local n = #C
    local X, Y, K = e._X, e._Y, e._K
    local nh = 0
    for i = 1, n do
        local c = C[i]
        local x, y = c.x * ct - c.y * st, c.x * st + c.y * ct
        X[i], Y[i] = x * S, y * S + c.y0 * S
        K[i] = c.r * S * (1 - L(c.m, 1.0, u))
        if c.h then nh = nh + 1 end
    end
    local nspi = (e.spirale and u < 0.8) and 14 or 0
    mesh.Begin(MATERIAL_TRIANGLES, SEG * (3 * n + nh) + nspi * 2)
    local W = 0.075 * S
    for pass = 1, 4 do
        for i = 1, n do
            local k = K[i]
            if k > 0.3 then
                local ox, oy, rr, col = X[i], Y[i], k, nil
                if pass == 1 then rr, col = k + W * min(1, k / (0.25 * S)), INK
                elseif pass == 2 then col = OC_OMBRE
                elseif pass == 3 then
                    if C[i].h then ox, oy, rr, col = ox + LUM2[1] * 0.17 * k, oy + LUM2[2] * 0.17 * k, 0.80 * k, OC_CLAIR else rr = nil end
                else ox, oy, rr, col = ox + LUM2[1] * 0.05 * k, oy + LUM2[2] * 0.05 * k, 0.78 * k, OC end
                if rr then
                    Disque(px + Rv.x * ox + Uv.x * oy, py + Rv.y * ox + Uv.y * oy, pz + Rv.z * ox + Uv.z * oy, Rv.x, Rv.y, Rv.z, Uv.x, Uv.y, Uv.z, rr, col, al)
                end
            elseif pass ~= 3 or C[i].h then
                Disque(px, py, pz, 0, 0, 0, 0, 0, 0, 0, INK, 0)
            end
        end
        if pass == 4 and nspi > 0 then
            -- spirale d'encre (volute) dans le grand cercle : bande effilee
            local k = K[1]
            local cx, cy = X[1] + LUM2[1] * 0.1 * k, Y[1] + LUM2[2] * 0.1 * k
            local w0 = 0.085 * k
            for j = 0, nspi - 1 do
                local s0, s1 = j / nspi, (j + 1) / nspi
                local a0, a1 = th * 1.6 + s0 * 7.2, th * 1.6 + s1 * 7.2
                local r0, r1 = (0.08 + 0.50 * s0) * k, (0.08 + 0.50 * s1) * k
                local w_0, w_1 = w0 * sin(pi * s0) + 0.2, w0 * sin(pi * s1) + 0.2
                local x0, y0 = cx + cos(a0) * r0, cy + sin(a0) * r0
                local x1, y1 = cx + cos(a1) * r1, cy + sin(a1) * r1
                local n0x, n0y = cos(a0), sin(a0)
                local n1x, n1y = cos(a1), sin(a1)
                local p = {
                    { x0 - n0x * w_0, y0 - n0y * w_0 }, { x0 + n0x * w_0, y0 + n0y * w_0 },
                    { x1 + n1x * w_1, y1 + n1y * w_1 }, { x1 - n1x * w_1, y1 - n1y * w_1 } }
                local function V(q)
                    return px + Rv.x * q[1] + Uv.x * q[2], py + Rv.y * q[1] + Uv.y * q[2], pz + Rv.z * q[1] + Uv.z * q[2]
                end
                local ax, ay, az = V(p[1])
                local bx, by, bz = V(p[2])
                local cx2, cy2, cz2 = V(p[3])
                local dx, dy, dz = V(p[4])
                local aa = al * (1 - L(0.55, 0.8, u))
                Sommet(ax, ay, az, INK[1], INK[2], INK[3], aa) Sommet(bx, by, bz, INK[1], INK[2], INK[3], aa) Sommet(cx2, cy2, cz2, INK[1], INK[2], INK[3], aa)
                Sommet(ax, ay, az, INK[1], INK[2], INK[3], aa) Sommet(cx2, cy2, cz2, INK[1], INK[2], INK[3], aa) Sommet(dx, dy, dz, INK[1], INK[2], INK[3], aa)
            end
        end
    end
    mesh.End()
end

function PC.Volute(o)
    local g = o.graine or math.random(1, 999999)
    local n = o.nc or 5
    local C = {}
    for i = 1, n do
        local c = {}
        if i == 1 then
            c.x, c.y, c.y0, c.r = 0, 0, 0, 0.56
        else
            local tt = (n > 2) and (i - 2) / (n - 2) or 0.5
            local an = (0.94 - 0.88 * tt) * pi + (H(g, i) - 0.5) * 0.35
            local dd = 0.44 + 0.14 * H(g, i + 10)
            c.x, c.y, c.y0 = cos(an) * dd * 1.18, sin(an) * dd * 0.72 - 0.06, 0
            c.r = 0.27 + 0.13 * H(g, i + 20) + 0.10 * max(sin(an), 0)
        end
        c.m = 0.42 + 0.40 * H(g, i + 30)
        c.h = (i == 1) or c.y > -0.05
        C[i] = c
    end
    local s = o.sol
    if not s then local sp = Sol(o.pos) s = sp.z end
    return PC.Ajouter({ pos = Vector(o.pos), v = o.v and Vector(o.v) or Vector(0, 0, 0), R = o.R or 24, vie = o.vie or 1.2, frein = o.frein or 2.5,
        montee = o.montee or 12, tour = o.tour or ((H(g, 77) - 0.5) * 3.0), th0 = H(g, 88) * 6.28, C = C, _X = {}, _Y = {}, _K = {},
        spirale = o.spirale, sol = s, retard = o.retard, Dessin = VoluteDessin })
end

-- ===================================================================================== decalques au sol (fissures)
local function DecalSol(e, a)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    local s = e.taille * (e.croit and (0.55 + 0.45 * (1 - (1 - min(a / e.croit, 1)) ^ 3)) or 1)
    if e.encre then
        local ae = 255 * e.ae * (1 - L(0.7, 1.0, u)) * min(a / 0.04, 1)
        render.SetMaterial(M(e.encre))
        render.DrawQuadEasy(e.pos, e.n, s, s, Color(255, 255, 255, ae), e.rot)
    end
end
local function DecalLueur(e, a)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    local s = e.taille * (e.croit and (0.55 + 0.45 * (1 - (1 - min(a / e.croit, 1)) ^ 3)) or 1)
    local I = e.Intensite(a) * min(a / 0.05, 1)
    if I < 0.01 then return end
    render.SetMaterial(M(e.lueur))
    local k = min(I, 1)
    render.DrawQuadEasy(e.pos + e.n * 0.6, e.n, s * 1.02, s * 1.02, Color(255 * k, 235 * k, 210 * k, 255), e.rot)
    if I > 1 then render.DrawQuadEasy(e.pos + e.n * 0.7, e.n, s * 1.02, s * 1.02, Color(255 * (I - 1), 200 * (I - 1), 140 * (I - 1), 255), e.rot) end
end
-- o : pos (au sol), taille, vie, rot, type ("etoile" | "fissures"), I0 (lueur), tl (duree de la lueur), croit (s)
function PC.Fissure(o)
    local p, n = Sol(o.pos)
    p = p + n * 1.2
    local ty = o.type or "fissures"
    local tl = o.tl or 1.4
    local I0 = o.I0 or 1.3
    return PC.Ajouter({ pos = p, n = n, taille = o.taille or 200, vie = o.vie or 3, rot = o.rot or math.Rand(0, 360), retard = o.retard,
        encre = (ty == "etoile") and "pc_etoile_encre" or "pc_sol_encre", lueur = (ty == "etoile") and "pc_etoile_lueur" or "pc_sol_lueur",
        ae = o.ae or 0.95, croit = o.croit,
        Intensite = o.Intensite or function(a)
            return I0 * (1 - L(0.12 * tl, tl, a)) * (0.86 + 0.14 * sin(a * 41)) + 0.16 * (1 - L(tl, tl * 1.9, a))
        end,
        SolDessin = DecalSol, Add = DecalLueur })
end

-- ===================================================================================== anneau d'onde (au sol)
local function AnneauAdd(e, a)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    local k = 1 - (1 - u) ^ 2.4
    local r = e.r0 + (e.r1 - e.r0) * k
    local w = e.w0 + (e.w1 - e.w0) * u
    local al = (1 - L(0.45, 1.0, u)) * min(a / 0.03, 1) * e.a
    if al < 0.01 then return end
    local c = e.c
    local N = 40
    render.SetMaterial(M("pc_bande"))
    mesh.Begin(MATERIAL_QUADS, N)
    local o = e.pos
    for i = 0, N - 1 do
        local a0, a1 = i / N * 2 * pi, (i + 1) / N * 2 * pi
        local c0, s0, c1, s1 = cos(a0), sin(a0), cos(a1), sin(a1)
        local ri, ro = r - w, r + w
        local cr, cg, cb, ca = c[1] * al, c[2] * al, c[3] * al, 255
        Sommet(o.x + c0 * ri, o.y + s0 * ri, o.z, cr, cg, cb, ca, 0, 0)
        Sommet(o.x + c0 * ro, o.y + s0 * ro, o.z, cr, cg, cb, ca, 0, 1)
        Sommet(o.x + c1 * ro, o.y + s1 * ro, o.z, cr, cg, cb, ca, 1, 1)
        Sommet(o.x + c1 * ri, o.y + s1 * ri, o.z, cr, cg, cb, ca, 1, 0)
    end
    mesh.End()
end
function PC.Anneau(o)
    local p = Sol(o.pos)
    return PC.Ajouter({ pos = p + Vector(0, 0, o.dz or 3), r0 = o.r0 or 10, r1 = o.r1 or 200, w0 = o.w0 or 16, w1 = o.w1 or 4, vie = o.vie or 0.4,
        c = o.c or AMBRE, a = o.a or 1, retard = o.retard, Add = AnneauAdd })
end

-- ===================================================================================== lueur ronde (halo / bloom)
local function LueurAdd(e, a)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    local k = (1 - L(e.pic or 0.08, 1.0, u)) * min(a / 0.02, 1)
    if k < 0.01 then return end
    local s = e.taille * (0.7 + 0.3 * min(a / 0.08, 1))
    local c = e.c
    render.SetMaterial(M("pc_lueur"))
    local p = e.suivre and e.suivre() or e.pos
    render.DrawSprite(p, s, s, Color(c[1] * k * e.a, c[2] * k * e.a, c[3] * k * e.a, 255))
end
function PC.Lueur(o)
    return PC.Ajouter({ pos = Vector(o.pos), taille = o.taille or 200, vie = o.vie or 0.4, c = o.c or AMBRE, a = o.a or 1, pic = o.pic,
        retard = o.retard, suivre = o.suivre, Add = LueurAdd })
end

-- ===================================================================================== eclair en etoile (dessine, net)
local function EtoileAdd(e, a, cam)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    local s = e.taille * (0.45 + 0.75 * (1 - (1 - u) ^ 3))
    local al = (1 - L(0.45, 1.0, u))
    local n = e.n
    local Rv, Uv = cam.R, cam.U
    local p = e.pos
    render.SetMaterial(M_PLEIN)
    mesh.Begin(MATERIAL_TRIANGLES, n * 2 * 2)
    for couche = 1, 2 do
        local sc = couche == 1 and 1 or 0.58
        local c = couche == 1 and AMBRE or CREME
        local cr, cg, cb = c[1] * al, c[2] * al, c[3] * al
        for i = 0, n - 1 do
            local a0 = (i / n) * 2 * pi + e.rot
            local am = a0 + pi / n
            local a1 = a0 + 2 * pi / n
            local ri = 0.30 * s * sc
            local ro = s * sc * e.L[i + 1]
            local x0, y0 = cos(a0) * ri, sin(a0) * ri
            local xm, ym = cos(am) * ro, sin(am) * ro
            local x1, y1 = cos(a1) * ri, sin(a1) * ri
            local function W(x, y) return p.x + Rv.x * x + Uv.x * y, p.y + Rv.y * x + Uv.y * y, p.z + Rv.z * x + Uv.z * y end
            local ax, ay, az = W(x0, y0)
            local bx, by, bz = W(xm, ym)
            local cx, cy, cz = W(x1, y1)
            Sommet(p.x, p.y, p.z, cr, cg, cb, 255) Sommet(ax, ay, az, cr, cg, cb, 255) Sommet(bx, by, bz, cr, cg, cb, 255)
            Sommet(p.x, p.y, p.z, cr, cg, cb, 255) Sommet(bx, by, bz, cr, cg, cb, 255) Sommet(cx, cy, cz, cr, cg, cb, 255)
        end
    end
    mesh.End()
end
function PC.Etoile(o)
    local n = o.n or 10
    local Lg = {}
    for i = 1, n do Lg[i] = 0.62 + 0.55 * math.random() end
    return PC.Ajouter({ pos = Vector(o.pos), taille = o.taille or 80, vie = o.vie or 0.16, n = n, L = Lg, rot = math.Rand(0, 6.28), retard = o.retard, Add = EtoileAdd })
end

-- ===================================================================================== eclats (etincelles ambre allongees)
local function EclatsAdd(e, a)
    local u = a / e.vie
    if u < 0 or u > 1 then return end
    render.SetMaterial(M("pc_lueur"))
    for _, s in ipairs(e.S) do
        local v = a / s.vie
        if v >= 0 and v <= 1 then
            local d = (1 - exp(-e.frein * a)) / e.frein
            local x = e.pos.x + s.vx * d
            local y = e.pos.y + s.vy * d
            local z = e.pos.z + s.vz * d - 0.5 * e.g * a * a
            if z < e.sol + 1 then z = e.sol + 1 end
            local vz = s.vz * exp(-e.frein * a) - e.g * a
            local f = exp(-e.frein * a)
            local tx, ty, tz = s.vx * f, s.vy * f, vz
            local lg = 0.045 * s.l
            local k = 1 - L(0.35, 1.0, v)
            local c1 = v < 0.3 and CREME or AMBRE
            local tete = Vector(x, y, z)
            render.DrawBeam(tete, Vector(x - tx * lg, y - ty * lg, z - tz * lg), s.w, 0, 1, Color(c1[1] * k, c1[2] * k, c1[3] * k, 255))
        end
    end
end
-- o : pos, n, v (vitesse moyenne), haut (part verticale), vie, g
function PC.Eclats(o)
    local S = {}
    local vm = o.v or 520
    for i = 1, o.n or 20 do
        local an = math.Rand(0, 6.283)
        local el = math.Rand(o.elmin or 0.15, o.elmax or 1.15)
        local v = vm * math.Rand(0.55, 1.25)
        S[i] = { vx = cos(an) * cos(el) * v, vy = sin(an) * cos(el) * v, vz = sin(el) * v, vie = (o.vie or 0.55) * math.Rand(0.6, 1.2),
                 w = (o.w or 5) * math.Rand(0.7, 1.3), l = math.Rand(0.7, 1.3) }
    end
    local p = Sol(o.pos)
    return PC.Ajouter({ pos = Vector(o.pos), S = S, vie = (o.vie or 0.55) * 1.25, frein = o.frein or 2.2, g = o.g or 700, sol = p.z,
        retard = o.retard, Add = EclatsAdd })
end

-- ===================================================================================== PIERRES DESSINEES (rochers et debris)
local MAT_ROCHE = DOS .. "pc_roche"
local MAT_ENCRE = DOS .. "pc_encre"
local SANS = bit.bor(0x40000000, 0x20000000)            -- passes d'ombre (STUDIO_SHADOWDEPTHTEXTURE, STUDIO_SHADOWTEXTURE) : corps seul

local function Habits(c)
    for i, m in ipairs(c:GetMaterials() or {}) do
        if string.find(m, "contour", 1, true) then c:SetSubMaterial(i - 1, MAT_ENCRE) else c:SetSubMaterial(i - 1, MAT_ROCHE) end
    end
end

local function Csm(mdl)
    local c = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(c) then return nil end
    c:SetNoDraw(true)
    c:DrawShadow(false)
    c:SetRenderBounds(Vector(-400, -400, -400), Vector(400, 400, 400))
    c.Matrice = Matrix()
    return c
end

-- matrice : echelle 'ech' (Vector) gonflee de 'ep' unites monde autour du centre du modele
local function Gonfle(m, ech, ctr, ext, ep)
    local sx = ech.x * (1 + ep / max(ext.x * ech.x, 0.3))
    local sy = ech.y * (1 + ep / max(ext.y * ech.y, 0.3))
    local sz = ech.z * (1 + ep / max(ext.z * ech.z, 0.3))
    m:Identity()
    m:Translate(Vector(ctr.x * (ech.x - sx), ctr.y * (ech.y - sy), ctr.z * (ech.z - sz)))
    m:Scale(Vector(sx, sy, sz))
end

-- habille un ClientsideModel de rocher : coque d'encre, 2 coques de halo ; sous-materiaux dessines
function PC.Habiller(c, mdl, o)
    o = o or {}
    Habits(c)
    local mi, ma = c:GetModelBounds()
    local st = { ctr = (mi + ma) * 0.5, ext = (ma - mi) * 0.5, encre = Csm(mdl), yaw = o.yaw or 0,
                 ep_encre = o.ep_encre or 2.0, ep1 = o.ep1 or 3.6, ep2 = o.ep2 or 8.5, halo = 0, fiss = 0, coques = o.coques ~= false }
    if st.coques then st.c1 = Csm(mdl) st.c2 = Csm(mdl) end
    c.PC = st
    return st
end

function PC.Deshabiller(c)
    local st = c and c.PC
    if not st then return end
    for _, x in ipairs({ st.encre, st.c1, st.c2 }) do if IsValid(x) then x:Remove() end end
    c.PC = nil
end

-- place les coques sur le corps (meme position / angles ; echelle gonflee)
function PC.Placer(c, pos, ang, ech)
    local st = c.PC
    if not st then return end
    st.ech = ech
    local function P(x, ep)
        if not IsValid(x) then return end
        x:SetPos(pos)
        x:SetAngles(ang)
        Gonfle(x.Matrice, ech, st.ctr, st.ext, ep)
        x:EnableMatrix("RenderMultiply", x.Matrice)
    end
    P(st.encre, st.ep_encre)
    P(st.c1, st.ep1)
    P(st.c2, st.ep2)
end

local R_LUM = { ambiante = Vector(0.05, 0.03, 0.012), directe = Vector(0.68, 0.65, 0.60) }     -- banc 3 : pierres trop claires (rose-beige) -> pierre sombre, l'ambre ressort
PC.R_LUM = R_LUM
PC.DIR = Vector(0.25, -0.30, -0.92)          -- sens de propagation (avant, droite, haut du lanceur) : lumiere d'en haut, un peu de derriere-droite
local function Lumieres(yaw)
    local R = { dir = PC.DIR }
    local a = Angle(0, yaw or 0, 0)
    local d = a:Forward() * R.dir.x + a:Right() * R.dir.y + Vector(0, 0, R.dir.z)
    d:Normalize()
    render.ResetModelLighting(R_LUM.ambiante.x, R_LUM.ambiante.y, R_LUM.ambiante.z)
    render.SetLocalModelLights({ { type = MATERIAL_LIGHT_DIRECTIONAL, color = R_LUM.directe, dir = d } })
end

-- dessin complet d'une pierre : halo (2 coques additives), encre (coque inversee), corps a paliers, fissures ambre
local function DessinerPierre(c, flags)
    local st = c.PC
    render.SuppressEngineLighting(true)
    -- banc 1 (27/11) : la coque d'encre ecrivait la profondeur DEVANT le corps (rochers tout noirs) : coques et encre SANS ecriture de
    -- profondeur, dessinees avant le corps qui les recouvre ; il ne reste que le liseré autour de la silhouette
    render.OverrideDepthEnable(true, false)
    render.CullMode(MATERIAL_CULLMODE_CW)
    local h = st.halo or 0
    if h > 0.02 and IsValid(st.c1) then
        -- halo ambre en melange alpha (l'additif virait au rose-blanc sur le ciel)
        render.MaterialOverride(M("pc_coque_t"))
        render.SetColorModulation(1, 1.2, 1.3)
        render.SetBlend(min(0.22 * h, 0.25))
        st.c2:DrawModel()
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(min(1.35 * h, 0.95))
        st.c1:DrawModel()
        render.SetBlend(1)
    end
    if IsValid(st.encre) then
        render.MaterialOverride(M("pc_encre"))
        render.SetColorModulation(1, 1, 1)
        st.encre:DrawModel()
    end
    render.CullMode(MATERIAL_CULLMODE_CCW)
    render.OverrideDepthEnable(false, false)
    render.MaterialOverride()
    render.SetColorModulation(1, 1, 1)
    Lumieres(st.yaw)
    c:DrawModel(flags)
    local f = st.fiss or 0
    if f > 0.02 then
        render.MaterialOverride(M("pc_roche_lueur"))
        render.SetColorModulation(min(f, 1), min(f, 1), min(f, 1))
        c:DrawModel(flags)
        render.MaterialOverride()
        render.SetColorModulation(1, 1, 1)
    end
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end
PC.DessinerPierre = DessinerPierre

-- RenderOverride des rochers du D (ark_doton_roche.lua)
function PC.DessinerRoche(c, flags)
    if not c.PC or (flags and bit.band(flags, SANS) ~= 0) then c:DrawModel(flags) return end
    DessinerPierre(c, flags)
end

-- rochers suivis (lueur derriere, ruban, sillage) : table faible
local ROCHES = setmetatable({}, { __mode = "k" })
PC.ROCHES = ROCHES

-- etat lumineux d'un rocher a chaque image. phase 0 : levee (f = avancement 0..1) ; phase 1 : vol
function PC.EtatRoche(c, phase, f, pos, taille)
    local st = c.PC
    if not st then return end
    local t = CurTime()
    ROCHES[c] = true
    st.pos, st.taille = pos, taille
    if phase == 0 then
        st.fiss = 0.25 + 0.75 * f
        st.halo = 0.15 + 0.5 * f
        st.hist = nil
    else
        if not st.t_lance then
            st.t_lance = t
            st.hist = {}
            PC.Lueur({ pos = pos, taille = taille * 2.2, vie = 0.28, c = CREME, a = 0.55 })
        end
        local a = t - st.t_lance
        local flash = 0.35 * (1 - L(0, 0.28, a))
        st.fiss = 0.85 + 0.12 * sin(t * 39 + taille) + flash
        st.halo = 0.6 + 0.08 * sin(t * 27 + taille) + flash * 0.4
        local hs = st.hist
        if #hs == 0 or t - hs[#hs].t > 0.008 then
            hs[#hs + 1] = { t = t, p = Vector(pos) }
            while #hs > 2 and t - hs[1].t > 0.20 do table.remove(hs, 1) end
        end
        -- sillage : petites volutes ocre laissees derriere (toutes les ~0,05 s)
        if not st.t_vol or t - st.t_vol > 0.065 then
            st.t_vol = t
            local v = (#hs >= 2) and (hs[#hs].p - hs[#hs - 1].p) or Vector(0, 0, 0)
            local ar = v:GetNormalized()
            PC.Volute({ pos = pos - ar * taille * 0.35 + VectorRand() * taille * 0.12, v = VectorRand() * 30 + Vector(0, 0, 10), R = taille * math.Rand(0.10, 0.14),
                        vie = math.Rand(0.38, 0.55), frein = 3, montee = 8, nc = 4 })
        end
    end
    st.lum = st.lum or PC.Lumiere(pos, { vie = 9, br = 1.2, taille = 200, scint = 0.2, suivre = function()
        if IsValid(c) and c.PC and c.PC.pos then return c.PC.pos end
    end })
    st.lum.br = 1.2 + 1.8 * min(st.halo or 0, 1.2)
end

-- fin d'un rocher : coupe sa lumiere
function PC.FinRoche(c)
    local st = c and c.PC
    if st and st.lum then st.lum.vie = 0 end
    ROCHES[c] = nil
    PC.Deshabiller(c)
end

local function RubanEtLueur(cam)
    for c in pairs(ROCHES) do
        if not IsValid(c) or not c.PC then ROCHES[c] = nil
        else
            local st = c.PC
            local p, s = st.pos, st.taille or 60
            if p then
                -- lueur ambre derriere la pierre (la moitie avant de la pierre la cache : halo autour)
                render.SetMaterial(M("pc_lueur_t"))
                local k = min(st.halo or 0, 1.2)
                render.DrawSprite(p, s * 2.3, s * 2.3, Color(255, 138, 36, 150 * k))
                -- ruban de chakra (vol)
                local hs = st.hist
                if hs and #hs >= 3 then
                    local n = #hs
                    render.SetMaterial(M("pc_bande"))
                    for passe = 1, 2 do
                        local w0 = (passe == 1) and s * 0.42 or s * 0.16
                        local c1 = (passe == 1) and AMBRE or CREME
                        local ka = (passe == 1) and 0.6 or 0.9
                        mesh.Begin(MATERIAL_QUADS, n - 1)
                        for i = n, 2, -1 do
                            local a0, a1 = hs[i], hs[i - 1]
                            local u0, u1 = (n - i) / (n - 1), (n - i + 1) / (n - 1)
                            local d = a0.p - a1.p
                            local vu = cam.pos - a0.p
                            local sd = d:Cross(vu)
                            sd:Normalize()
                            local w_0, w_1 = w0 * (1 - u0) ^ 1.3, w0 * (1 - u1) ^ 1.3
                            local k0, k1 = ka * (1 - u0), ka * (1 - u1)
                            local p0a, p0b = a0.p + sd * w_0, a0.p - sd * w_0
                            local p1a, p1b = a1.p + sd * w_1, a1.p - sd * w_1
                            Sommet(p0a.x, p0a.y, p0a.z, c1[1] * k0, c1[2] * k0, c1[3] * k0, 255, u0, 0)
                            Sommet(p0b.x, p0b.y, p0b.z, c1[1] * k0, c1[2] * k0, c1[3] * k0, 255, u0, 1)
                            Sommet(p1b.x, p1b.y, p1b.z, c1[1] * k1, c1[2] * k1, c1[3] * k1, 255, u1, 1)
                            Sommet(p1a.x, p1a.y, p1a.z, c1[1] * k1, c1[2] * k1, c1[3] * k1, 255, u1, 0)
                        end
                        mesh.End()
                    end
                end
            end
        end
    end
end

-- ===================================================================================== DEBRIS : petits rochers dessines (balistique)
local MDLS = {}
local function ModeleRoche(k)
    local d = E.ROCHES and E.ROCHES[k]
    return d and d.mdl or ("models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_roche_" .. k .. ".mdl")
end

local function DebrisPenser(e, a)
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then
            local dt = FrameTime()
            if a >= 0 then
                d.vz = d.vz - e.g * dt
                d.x, d.y, d.z = d.x + d.vx * dt, d.y + d.vy * dt, d.z + d.vz * dt
                local bas = e.sol + d.r * 0.6
                if d.z < bas then
                    d.z = bas
                    if d.vz < -60 then d.vz = -d.vz * 0.32 d.vx, d.vy = d.vx * 0.55, d.vy * 0.55 d.w = d.w * 0.5
                    else d.vz, d.vx, d.vy, d.w = 0, d.vx * 0.85, d.vy * 0.85, d.w * 0.8 end
                end
                d.ang:RotateAroundAxis(d.ax, d.w * dt)
            end
            local u = a / d.vie
            local ech = d.e * (1 - L(0.82, 1.0, u))
            local pos = Vector(d.x, d.y, d.z)
            d.c:SetPos(pos)
            d.c:SetAngles(d.ang)
            d.c.Matrice:SetScale(Vector(ech, ech, ech))
            d.c:EnableMatrix("RenderMultiply", d.c.Matrice)
            PC.Placer(d.c, pos, d.ang, Vector(ech, ech, ech))
            d.c.PC.fiss = min(d.f0, 1) * (1 - L(0.05, 0.75, u)) + 0.1
            d.c.PC.halo = 0
            d.vu = ech > 0.005 and a >= 0 and u <= 1
        end
    end
end
local function DebrisOpaque(e, a)
    for _, d in ipairs(e.P) do
        if d.vu and IsValid(d.c) then DessinerPierre(d.c) end
    end
end
local function DebrisFin(e)
    for _, d in ipairs(e.P) do
        if IsValid(d.c) then PC.Deshabiller(d.c) d.c:Remove() end
    end
end
-- o : pos, n, v (vitesse), haut (vitesse verticale), emin, emax (echelle), vie, yaw, g, cone (0..1 : part horizontale)
function PC.Debris(o)
    local p = Sol(o.pos)
    local P = {}
    for i = 1, o.n or 10 do
        local k = math.random(1, 5)
        local c = Csm(ModeleRoche(k))
        if c then
            PC.Habiller(c, ModeleRoche(k), { yaw = o.yaw, coques = false, ep_encre = o.encre or 0.9 })
            local an = math.Rand(0, 6.283)
            local v = (o.v or 260) * math.Rand(0.45, 1.2)
            local e_ = math.Rand(o.emin or 0.12, o.emax or 0.30)
            local mi, ma = c:GetModelBounds()
            P[#P + 1] = { c = c, x = o.pos.x + cos(an) * (o.r0 or 6), y = o.pos.y + sin(an) * (o.r0 or 6), z = o.pos.z, vx = cos(an) * v, vy = sin(an) * v,
                vz = (o.haut or 380) * math.Rand(0.55, 1.25), ang = AngleRand(), ax = VectorRand():GetNormalized(), w = math.Rand(300, 900) * (math.random() < 0.5 and -1 or 1),
                e = e_, r = (ma - mi):Length() * 0.25 * e_, vie = (o.vie or 1.8) * math.Rand(0.75, 1.15), f0 = o.f0 or 1.3 }
        end
    end
    return PC.Ajouter({ P = P, vie = (o.vie or 1.8) * 1.2, g = o.g or 900, sol = p.z, retard = o.retard, Penser = DebrisPenser, Opaque = DebrisOpaque, Fin = DebrisFin })
end

-- ===================================================================================== hooks : vie, passe opaque, passe translucide
hook.Add("Think", "ArkDotonPC", function()
    local t = CurTime()
    local i = 1
    while i <= #FX do
        local e = FX[i]
        local a = t - e.t0
        if a > e.vie then
            if e.Fin then pcall(e.Fin, e) end
            table.remove(FX, i)
        else
            if e.Penser and a >= 0 then
                local ok, err = pcall(e.Penser, e, a)
                if not ok then ErrorNoHalt("[ArkDoton PC] " .. tostring(err) .. "\n") e.Penser = nil end
            end
            i = i + 1
        end
    end
end)

hook.Add("PostDrawOpaqueRenderables", "ArkDotonPC", function(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local t = CurTime()
    for _, e in ipairs(FX) do
        if e.Opaque then
            local a = t - e.t0
            if a >= 0 then
                local ok, err = pcall(e.Opaque, e, a)
                if not ok then
                    render.MaterialOverride() render.CullMode(MATERIAL_CULLMODE_CCW) render.SuppressEngineLighting(false) render.SetColorModulation(1, 1, 1) render.OverrideDepthEnable(false, false) render.SetBlend(1)
                    ErrorNoHalt("[ArkDoton PC] " .. tostring(err) .. "\n") e.Opaque = nil
                end
            end
        end
    end
end)

local CAM = { pos = Vector(), R = Vector(), U = Vector() }
local TRI = {}
local CV_VIDE
hook.Add("PostDrawTranslucentRenderables", "ArkDotonPC", function(prof, ciel, ciel3d)
    if prof or ciel or ciel3d then return end
    -- 09/12 (FPS, chez TOUS les clients, a chaque image et a chaque passe) : aucun effet en cours ni pierre suivie (le plus souvent :
    -- hors d'un lancer de la Garde) -> rien ne serait dessine ; avant : EyePos, EyeAngles, Right, Up (4 userdata), une fermeture de tri
    -- et un changement de matiere quand meme (meme sortie que le crochet des retouches, 07/12). ark_nv2_doton_vide 0 : comme avant.
    CV_VIDE = CV_VIDE or GetConVar("ark_nv2_doton_vide")
    if FX[1] == nil and next(ROCHES) == nil and not (CV_VIDE and not CV_VIDE:GetBool()) then return end
    local t = CurTime()
    local ea = EyeAngles()
    CAM.pos = EyePos()
    CAM.R = ea:Right()
    CAM.U = ea:Up()
    -- 1. sol (encre des fissures)
    for _, e in ipairs(FX) do
        if e.SolDessin then local a = t - e.t0 if a >= 0 then pcall(e.SolDessin, e, a) end end
    end
    -- 2. volutes, du plus loin au plus proche
    local n = 0
    for _, e in ipairs(FX) do
        if e.Dessin then
            local a = t - e.t0
            if a >= 0 then n = n + 1 TRI[n] = e e._d = (e.pos - CAM.pos):LengthSqr() end
        end
    end
    for k = n + 1, #TRI do TRI[k] = nil end
    table.sort(TRI, function(x, y) return x._d > y._d end)
    render.SetColorMaterial()
    for k = 1, n do
        local e = TRI[k]
        local ok, err = pcall(e.Dessin, e, t - e.t0, CAM)
        if not ok then ErrorNoHalt("[ArkDoton PC] " .. tostring(err) .. "\n") e.Dessin = nil end
    end
    -- 3. additifs : lueurs des fissures, anneaux, eclats, eclairs ; puis halos et rubans des rochers
    for _, e in ipairs(FX) do
        if e.Add then
            local a = t - e.t0
            if a >= 0 then
                local ok, err = pcall(e.Add, e, a, CAM)
                if not ok then ErrorNoHalt("[ArkDoton PC] " .. tostring(err) .. "\n") e.Add = nil end
            end
        end
    end
    pcall(RubanEtLueur, CAM)
end)

-- ===================================================================================== COMPOSITIONS (appelees par le serveur via ctx:Fx)
local function Yaw(ang) return ang and ang.y or 0 end

-- levee des 5 rochers (Garde de pierre, image 8) : fissures lumineuses sous le lanceur et a chaque sortie de rocher, cailloux, volutes
function PC.Levee(origine, yaw)
    local A = Angle(0, yaw, 0)
    PC.Fissure({ pos = origine, taille = 230, type = "etoile", vie = 2.4, tl = 1.1, I0 = 1.25, croit = 0.12 })
    PC.Lumiere(origine + Vector(0, 0, 30), { vie = 1.0, br = 2.4, taille = 340 })
    PC.Lueur({ pos = origine + Vector(0, 0, 8), taille = 260, vie = 0.5, a = 0.5 })
    for k = 1, 5 do
        local d = E.ROCHES and E.ROCHES[k]
        if d then
            local lp = d.levee.pose[1][1]
            local p = LocalToWorld(Vector(lp.x, lp.y, 0), angle_zero, origine, A)
            local s = Sol(p)
            PC.Fissure({ pos = s, taille = 135, type = "fissures", vie = 2.0, tl = 0.9, I0 = 1.35, croit = 0.1 })
            PC.Anneau({ pos = s, r0 = 6, r1 = 90, w0 = 9, w1 = 3, vie = 0.3, c = AMBRE, a = 0.9 })
            PC.Debris({ pos = s + Vector(0, 0, 4), n = 4, v = 120, haut = 330, emin = 0.07, emax = 0.14, vie = 1.2, yaw = yaw, encre = 0.6, f0 = 1.0 })
            local an = math.Rand(0, 6.28)
            local dir = Vector(cos(an), sin(an), 0)
            PC.Volute({ pos = s + dir * 30 + Vector(0, 0, 8), v = dir * 80 + Vector(0, 0, 14), R = math.Rand(13, 17), vie = math.Rand(0.7, 0.9),
                        frein = 3.2, montee = 8, nc = 4, retard = 0.04, spirale = (k % 2 == 0) })
        end
    end
end

-- poussiere de terre (remplace 1efc_ge_d03) : grappe de volutes ocre rasantes
function PC.Poussiere(pos, yaw)
    local s = Sol(pos)
    PC.Volute({ pos = s + Vector(0, 0, 12), v = Vector(0, 0, 16), R = 22, vie = 1.15, frein = 2.5, montee = 8, nc = 5, spirale = true })
    for j = 1, 3 do
        local an = j / 3 * 6.283 + math.Rand(-0.4, 0.4)
        local dir = Vector(cos(an), sin(an), 0)
        PC.Volute({ pos = s + dir * 30 + Vector(0, 0, 9), v = dir * math.Rand(60, 100) + Vector(0, 0, 10), R = math.Rand(13, 18), vie = math.Rand(0.8, 1.1),
                    frein = 2.8, montee = 6, nc = 4, spirale = (j == 2), retard = j * 0.03 })
    end
end

-- impact principal (au sol sous la cible) : eclair, onde, fissures, debris, eclats, volutes rasantes (jamais au centre : la cible reste visible)
function PC.Impact(pos, yaw, k)
    k = k or 1
    local s = Sol(pos)
    PC.Etoile({ pos = s + Vector(0, 0, 30 * k), taille = 95 * k, vie = 0.15, n = 11 })
    PC.Lueur({ pos = s + Vector(0, 0, 26 * k), taille = 330 * k, vie = 0.45, c = AMBRE, a = 0.85 })
    PC.Lueur({ pos = s + Vector(0, 0, 26 * k), taille = 150 * k, vie = 0.22, c = CREME, a = 0.8 })
    PC.Lumiere(s + Vector(0, 0, 44), { vie = 1.0, br = 7, taille = 520 * k, scint = 0.1 })
    PC.Fissure({ pos = s, taille = 270 * k, type = "etoile", vie = 3.2, tl = 1.7, I0 = 1.5, croit = 0.10 })
    PC.Fissure({ pos = s, taille = 360 * k, type = "fissures", vie = 3.0, tl = 1.3, I0 = 1.1, croit = 0.16, ae = 0.75 })
    PC.Anneau({ pos = s, r0 = 18 * k, r1 = 310 * k, w0 = 22 * k, w1 = 5, vie = 0.36, c = AMBRE, a = 1 })
    PC.Anneau({ pos = s, r0 = 10 * k, r1 = 200 * k, w0 = 10 * k, w1 = 3, vie = 0.5, c = CREME, a = 0.8, retard = 0.04 })
    PC.Debris({ pos = s + Vector(0, 0, 10), n = math.floor(14 * k + 0.5), v = 300 * k, haut = 430, emin = 0.10 * k, emax = 0.26 * k, vie = 1.9, yaw = yaw, r0 = 18 * k })
    PC.Eclats({ pos = s + Vector(0, 0, 18 * k), n = math.floor(26 * k + 0.5), v = 560 * k, vie = 0.55, w = 5 * k })
    for j = 1, 7 do
        local an = j / 7 * 6.283 + math.Rand(-0.25, 0.25)
        local dir = Vector(cos(an), sin(an), 0)
        PC.Volute({ pos = s + dir * (62 + 14 * math.random()) * k + Vector(0, 0, 9 * k), v = dir * math.Rand(200, 280) * k + Vector(0, 0, 14),
                    R = math.Rand(15, 21) * k, vie = math.Rand(0.9, 1.3), frein = 2.8, montee = 8, nc = 5, spirale = (j % 2 == 0), retard = 0.03 + j * 0.008 })
    end
end

-- impact secondaire (rocher suivant au meme endroit) : petit choc
function PC.Choc(pos, yaw)
    local s = Sol(pos)
    PC.Lueur({ pos = pos, taille = 170, vie = 0.25, c = AMBRE, a = 0.7 })
    PC.Etoile({ pos = pos, taille = 45, vie = 0.1, n = 8 })
    PC.Eclats({ pos = pos, n = 10, v = 420, vie = 0.45, w = 4 })
    PC.Debris({ pos = Vector(pos.x, pos.y, max(pos.z, s.z + 8)), n = 4, v = 220, haut = 260, emin = 0.08, emax = 0.18, vie = 1.5, yaw = yaw, f0 = 1.1 })
    PC.Fissure({ pos = s, taille = 150, type = "fissures", vie = 2.2, tl = 0.9, I0 = 1.0, rot = math.Rand(0, 360) })
    for j = 1, 2 do
        local an = math.Rand(0, 6.28)
        local dir = Vector(cos(an), sin(an), 0)
        PC.Volute({ pos = s + dir * 50 + Vector(0, 0, 12), v = dir * 120 + Vector(0, 0, 18), R = math.Rand(16, 22), vie = math.Rand(0.8, 1.1), frein = 2.8, montee = 10, nc = 4 })
    end
end

-- canal serveur -> client (cl_moteur.lua, Creer) : (pos, ang, cp1, duree, idx)
E.FX_LUA["arkaia_doton_pc_levee"] = function(pos, ang, cp1) PC.Levee(pos, Yaw(ang)) end
E.FX_LUA["arkaia_doton_pc_poussiere"] = function(pos, ang, cp1) PC.Poussiere(pos, Yaw(ang)) end
E.FX_LUA["arkaia_doton_pc_impact"] = function(pos, ang, cp1) PC.Impact(pos, Yaw(ang), cp1 or 1) end
E.FX_LUA["arkaia_doton_pc_choc"] = function(pos, ang, cp1) PC.Choc(pos, Yaw(ang)) end

