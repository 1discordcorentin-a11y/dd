-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_2_cercueil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : CERCUEIL D'OR (client). Le teaser d'octobre, rejoue en jeu.
--
-- Le serveur (sakin_trap.lua) annonce, le client dessine : il ne decide de rien. Les temps
-- sont dans SAKIN.CERCUEIL, partages. La matiere vient de cl_sakin_0_or.lua, l'eveil de la
-- jarre de cl_sakin_1_jarre.lua.

if SERVER then return end

local OR = SAKIN_OR
local M = OR.M
local Lisse, Sortie, Entree = OR.Lisse, OR.Sortie, OR.Entree
local Sol, Acc, Dir, Une = OR.Sol, OR.Acc, OR.Dir, OR.Une
local Grille, Rendre, Sens, Normales, Points = OR.Grille, OR.Rendre, OR.Sens, OR.Normales, OR.Points
local Grain, GrainMat, Motte, Paillette, Bouffee = OR.Grain, OR.GrainMat, OR.Motte, OR.Paillette, OR.Bouffee
local matAdd, matLueur = OR.matAdd, OR.matLueur
local DIST_MAX2, DIST_DET2 = OR.DIST_MAX2, OR.DIST_DET2

local CurTime, IsValid, EyePos, LocalPlayer = CurTime, IsValid, EyePos, LocalPlayer
local sin, cos, min, max, sqrt, abs, floor, exp =
    math.sin, math.cos, math.min, math.max, math.sqrt, math.abs, math.floor, math.exp
local Rand, clamp, random = math.Rand, math.Clamp, math.random
local PI = math.pi
local TAU = PI * 2
local mesh_Begin, mesh_End, mesh_Position, mesh_Color, mesh_AdvanceVertex =
    mesh.Begin, mesh.End, mesh.Position, mesh.Color, mesh.AdvanceVertex
local QUADS = MATERIAL_QUADS

-- Les noms du rendu, cales sur la chronologie partagee.
local C0 = SAKIN.CERCUEIL
local PYR = SAKIN.PYRAMIDE
local T = { rampe0 = C0.rampe0, rampe1 = C0.prise, prise = C0.prise, spirale1 = C0.spirale, leve0 = C0.leve0, leve1 = C0.leve1,
    gonfle0 = C0.gonfle0, sphere0 = C0.sphere0, sphere1 = C0.sphere1, serre = C0.serre, hauteur = C0.hauteur }
T.anneau0 = T.leve0 - 0.15          -- les rubans tournent autour de la cible ligotee, avant que la sphere se ferme
local RS, HC, HT = 52, 38, 78       -- rayon de la sphere, centre au-dessus des pieds, hauteur de la spirale
local VIE_ECLAT = 1.8               -- vie max de la poussiere d'un eclatement (s) : lisibilite en combat

local V0 = Vector(0, 0, 0)
local pT, vT, vP2, vV2 = Vector(), Vector(), Vector(), Vector()
local CERC = {}                     -- [id] = cercueil en cours

-- ════════════════════════════════════════════════════════════════════════
--  LA JARRE : celle que le lanceur porte, sinon une jarre d'or qui se forme
--  dans son dos le temps de la technique
-- ════════════════════════════════════════════════════════════════════════
local MDL_JARRE = "models/slayn/arkaia/arkaia_hyoutan2/arkaia_hyoutan2.mdl"
local POS_JARRE, ANG_JARRE = Vector(0, -10, 0), Angle(-110, 180, 0)   -- comme l'objet « ark_jarre_sakin »
local JARRES = {}                   -- [lanceur] = { mdl, n, k, cible } : jarres formees ici

local function PoserJarre(ply)
    local j = JARRES[ply]
    if not j or not IsValid(j.mdl) or j.k <= 0.02 then return end
    local os = ply:LookupBone("ValveBiped.Bip01_Spine2")
    local m = os and ply:GetBoneMatrix(os)
    if not m then return end
    local pos, ang = LocalToWorld(POS_JARRE, ANG_JARRE, m:GetTranslation(), m:GetAngles())
    j.mdl:SetPos(pos)
    j.mdl:SetAngles(ang)
    j.mdl:SetModelScale(j.k, 0)
    j.mdl:SetupBones()
    j.mdl:DrawModel()
end

local function OterJarre(ply)
    local j = JARRES[ply]
    if not j then return end
    JARRES[ply] = nil
    if IsValid(j.mdl) then
        if SAKIN_JARRE then SAKIN_JARRE.Lacher(j.mdl) end
        j.mdl:Remove()
    end
    if not next(JARRES) then hook.Remove("PostPlayerDraw", "Ark_SakinJarre") end
end

local function PrendreJarre(c)
    local ply = c.lanc
    if not IsValid(ply) or not ply:IsPlayer() or not SAKIN_JARRE then return end
    local portee = Ark_Hats_CL and Ark_Hats_CL.backpacks and Ark_Hats_CL.backpacks[ply]
    if IsValid(portee) and portee:GetModel() == MDL_JARRE then
        c.jarre = portee
    else
        local j = JARRES[ply]
        if not j or not IsValid(j.mdl) then
            local mdl = ClientsideModel(MDL_JARRE, RENDERGROUP_OPAQUE)
            if not IsValid(mdl) then return end
            mdl:SetNoDraw(true)
            mdl:SetPos(ply:GetPos())
            j = { mdl = mdl, k = 0 }
            JARRES[ply] = j
            hook.Add("PostPlayerDraw", "Ark_SakinJarre", PoserJarre)
        end
        j.cible, c.jarre, c.formee = 1, j.mdl, true
    end
    SAKIN_JARRE.Suivre(c.jarre, ply)
end

local function LacherJarre(c)
    if not c.jarre then return end
    -- Un autre lancer du meme joueur s'en sert encore : on la lui laisse.
    for _, autre in pairs(CERC) do
        if autre ~= c and autre.jarre == c.jarre then c.jarre = nil return end
    end
    if c.formee then
        local j = JARRES[c.lanc]
        if j then j.cible = 0 end
        SAKIN_JARRE.Intensite(c.jarre, 0)
    else
        SAKIN_JARRE.Lacher(c.jarre)
    end
    c.jarre = nil
end

-- L'eveil des mudras (cl_sakin_4_eveil.lua) prend et rend la meme jarre.
OR.PrendreJarre, OR.LacherJarre = PrendreJarre, LacherJarre

-- Courbe du teaser : elle s'eveille, jaillit pendant le lancer, veille pendant la prise,
-- repond a l'ecrasement, puis se calme.
local function IntensiteJarre(c, tr, now)
    if not IsValid(c.jarre) then return end
    if tr > 0.05 and Une(c, "jarre") then SAKIN_JARRE.Emettre(c.jarre, 1.3) end
    local k
    if c.eclat then k = 0.7 * (1 - Lisse((now - c.eclat - 0.2) / 1.6))
    elseif c.rate then k = 0.6 * (1 - Lisse((now - c.rate) / 1.0))
    elseif c.serre0 and now > c.serre0 then k = 0.7
    elseif tr < 1.0 then k = 0.45 + 0.55 * Lisse(tr / 0.4)
    else k = 1 - 0.5 * Lisse((tr - 1.0) / 1.2) end
    SAKIN_JARRE.Intensite(c.jarre, k)
end

local function MajJarres(dt)
    for ply, j in pairs(JARRES) do
        if not IsValid(ply) or not IsValid(j.mdl) or not ply:Alive() then
            OterJarre(ply)
        else
            j.k = clamp(j.k + (j.cible > j.k and dt / 0.35 or -dt / 0.6), 0, 1)
            if j.cible == 0 and j.k <= 0 then OterJarre(ply) end
        end
    end
    return next(JARRES) ~= nil
end

-- ════════════════════════════════════════════════════════════════════════
--  LES ENNEMIS D'A COTE : un filet part du centre, leur prend les jambes, et
--  l'or monte en cretes a leurs pieds
-- ════════════════════════════════════════════════════════════════════════
local BR_N, BR_NR = 26, 5            -- filet : points, cotes
local MO_NI, MO_NJ, MO_R = 15, 37, 112   -- monticule : anneaux, angles, rayon
local MO_SA = 8                      -- releve du sol : 8 angles, rayons 0 / moitie / bord

local function NouveauCote(c, ent, pos, fin, i)
    local b = { ent = ent, a = Vector(pos), fin = fin, m = 0, mPose = -1, ph = i * 1.7, visB = false,
        g = Grille(BR_N, BR_NR + 1), mont = Grille(MO_NI, MO_NJ), sol = {}, langues = {} }
    b.a.z = Sol(pos.x, pos.y, pos.z)
    b.pail = Points(MO_NI * MO_NJ, 40, 6 + i)
    for k = 1, 14 do
        b.langues[k] = { a = (k - 1) / 14 * TAU + Rand(-0.17, 0.17), w = Rand(0.2, 0.4), m = Rand(0.55, 1) }
    end
    for ia = 0, MO_SA - 1 do
        local a = ia / MO_SA * TAU
        for ir = 1, 2 do
            local r = MO_R * ir / 2
            b.sol[ia * 2 + ir] = Sol(b.a.x + cos(a) * r, b.a.y + sin(a) * r, b.a.z)
        end
    end
    return b
end

local function SolCote(b, th, r)
    local fa = (th % TAU) / TAU * MO_SA
    local i0 = floor(fa) % MO_SA
    local i1, w = (i0 + 1) % MO_SA, fa - floor(fa)
    local z1 = b.sol[i0 * 2 + 1] + (b.sol[i1 * 2 + 1] - b.sol[i0 * 2 + 1]) * w
    local demi = MO_R / 2
    if r <= demi then return b.a.z + (z1 - b.a.z) * r / demi end
    local z2 = b.sol[i0 * 2 + 2] + (b.sol[i1 * 2 + 2] - b.sol[i0 * 2 + 2]) * w
    return z1 + (z2 - z1) * (r - demi) / demi
end

local function Langue(b, th)
    local v = 0.26
    for k = 1, 14 do
        local L = b.langues[k]
        local d = abs(((th - L.a + PI) % TAU) - PI)
        if d < L.w then v = max(v, L.m * (1 - d / L.w) ^ 1.5) end
    end
    return v
end

-- Le mur de cretes du teaser (FN.MajMonticule), arrete aux jambes : `m` monte a 0,3.
local function Monticule(b, m)
    local g = b.mont
    local P, U, V = g.P, g.U, g.V
    local ax, ay = b.a.x, b.a.y
    local Hw, dedans = 168 * m ^ 0.85, 0.22 + 0.78 * m ^ 2.2
    local rn = 55 + 75 * m
    for j = 0, MO_NJ - 1 do
        local th = TAU * j / (MO_NJ - 1)
        local ct, st, lg = cos(th), sin(th), Langue(b, th)
        for i = 0, MO_NI - 1 do
            local r = MO_R * i / (MO_NI - 1)
            local prof
            if r <= 46 then prof = dedans + (1 - dedans) * exp(-((r - 46) / 24) ^ 2)
            else prof = exp(-((r - 46) / 36) ^ 2) end
            local cretes = exp(-((r - 46) / 30) ^ 2)
            local h = Hw * prof * (1 - cretes + cretes * (0.3 + 0.7 * lg))
            local rr = r * (1 - 0.5 * m * min(1, h / 168))
            if r < rn then h = max(h, 5 * min(1, m * 3) * (1 - (r / rn) ^ 3)) end
            local k = i * MO_NJ + j + 1
            P[k]:SetUnpacked(ax + ct * rr, ay + st * rr, SolCote(b, th, rr) + (h > 1.5 and h - 3 or -10))
            U[k] = ct * rr / 130 + th * 0.6
            V[k] = st * rr / 130 - h / 95
        end
    end
    Normales(g, true, ax, ay, b.a.z - 70)
end

-- Chemin du filet : au ras du sol depuis la cible du centre, puis autour des jambes.
local BX, BY, BZ = {}, {}, {}
local function Branche(c, b, tete, t, epais)
    local dx, dy = c.T.x - b.a.x, c.T.y - b.a.y
    local dl = sqrt(dx * dx + dy * dy) + 1e-3
    local a0 = math.atan2(dy, dx)
    local px, py = -dy / dl, dx / dl
    local fx, fy = b.a.x + dx / dl * 11, b.a.y + dy / dl * 11
    for n = 1, BR_N do
        local s = (n - 1) / (BR_N - 1) * tete
        if s <= 0.72 then
            local u = s / 0.72
            local w = sin(u * PI * 3 + t * 5 + b.ph) * 10 * sin(u * PI)
            BX[n], BY[n] = c.T.x + (fx - c.T.x) * u + px * w, c.T.y + (fy - c.T.y) * u + py * w
            BZ[n] = c.T.z + (b.a.z - c.T.z) * u + 3 + 5 * sin(u * PI)
        else
            local u = (s - 0.72) / 0.28
            local an, r = a0 + u * TAU * 2.3, 11 - 3 * u
            BX[n], BY[n], BZ[n] = b.a.x + cos(an) * r, b.a.y + sin(an) * r, b.a.z + 3 + 46 * u
        end
    end
    local g = b.g
    local P, N, U, V = g.P, g.N, g.U, g.V
    local long = 0
    for n = 1, BR_N do
        local na, nb = max(1, n - 1), min(BR_N, n + 1)
        local tx, ty, tz = BX[nb] - BX[na], BY[nb] - BY[na], BZ[nb] - BZ[na]
        local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        if n > 1 then long = long + sqrt((BX[n] - BX[n - 1]) ^ 2 + (BY[n] - BY[n - 1]) ^ 2 + (BZ[n] - BZ[n - 1]) ^ 2) end
        -- repere du tube : la tangente et la verticale (jamais paralleles ici)
        local bx, by = ty, -tx
        local bl = sqrt(bx * bx + by * by) + 1e-6
        bx, by = bx / bl, by / bl
        local nx, ny, nz = by * tz, -bx * tz, bx * ty - by * tx
        local r = epais * min(1, sqrt((BR_N - n) / 4)) * (1 + 0.2 * sin(n * 1.3 + t * 5 + b.ph))
        for jj = 0, BR_NR do
            local ph = jj / BR_NR * TAU
            local cp, sp = cos(ph), sin(ph)
            local k = (n - 1) * (BR_NR + 1) + jj + 1
            local qx, qy, qz = bx * cp + nx * sp, by * cp + ny * sp, nz * sp
            P[k]:SetUnpacked(BX[n] + qx * r, BY[n] + qy * r, BZ[n] + qz * r)
            N[k]:SetUnpacked(qx, qy, qz)
            U[k], V[k] = jj / BR_NR, long / 26
        end
    end
    OR.SensTube(g)
end

local function MajCotes(c, now, tr, dt, dens)
    for i = 1, #c.cotes do
        local b = c.cotes[i]
        local fin = min(b.fin, c.eclat or c.fin)
        local chute = 1 - Lisse((now - fin) / 0.55)
        local tete = Lisse((tr - T.prise) / 0.6)
        b.visB = tete > 0.03 and chute > 0.03
        -- une fois posee, la branche ondule une image sur deux
        if b.visB and (tete < 1 or chute < 1 or c.tour or c.second) then Branche(c, b, tete, now, 2.6 * chute) end
        b.m = 0.3 * Lisse((tr - T.prise - 0.45) / 0.55) * chute
        -- pose : il ne bouge plus, sa forme reste
        if b.m > 0.02 and abs(b.m - b.mPose) > 0.002 then
            b.mPose = b.m
            OR.Defiger(b.mont)
            Monticule(b, b.m)
            b.mont.solZ = b.a.z
        elseif b.m > 0.299 and not b.mont.fige and not b.essaye then
            b.essaye = true
            OR.Figer(b.mont, 1.8, 0.45)
        end
        local ax, ay, az = b.a.x, b.a.y, b.a.z
        if b.m > 0.02 and chute >= 1 then
            local monte = b.m < 0.29
            for _ = 1, Acc(c, b, (monte and 130 or 26) * dens, dt) do
                local a = Rand(0, TAU)
                pT:SetUnpacked(ax + cos(a) * Rand(34, 58), ay + sin(a) * Rand(34, 58), az + Rand(4, 40))
                vT:SetUnpacked(cos(a) * 40, sin(a) * 40, Rand(20, 130))
                GrainMat(c.em, pT, vT, Rand(0.4, 0.9), Rand(1.5, 3.2), Rand(0.3, 0.9))
            end
        end
        if tr > T.prise + 0.6 and Une(c, "prise" .. i) then
            OR.Son("cercueil_lien", b.a)
            for _ = 1, 10 do
                local a = Rand(0, TAU)
                Bouffee(ax + cos(a) * 30, ay + sin(a) * 30, az + 8, cos(a) * 90, sin(a) * 90, Rand(10, 50),
                    Rand(0.8, 1.3), Rand(14, 22), Rand(44, 70), Rand(0.8, 1), Rand(130, 180), 2.2, 5)
            end
        end
        if chute < 1 and Une(c, "chute" .. i) then
            for _ = 1, 16 do
                local a = Rand(0, TAU)
                Bouffee(ax + cos(a) * 40, ay + sin(a) * 40, az + Rand(6, 30), cos(a) * Rand(40, 120), sin(a) * Rand(40, 120), Rand(0, 40),
                    Rand(0.9, 1.5), Rand(16, 26), Rand(50, 90), Rand(0.75, 1), Rand(130, 185), 2.2, 2)
            end
        end
    end
end

-- ════════════════════════════════════════════════════════════════════════
--  CERCUEIL D'OR
--  0,25 la main d'or part, les filets a sa suite · contact (= 1,2) la prise, spirale des pieds a la tete · 2,0 levee ·
--  3,0 la sphere est fermee · ECRASEMENT : compression 0,6 s, eclat
-- ════════════════════════════════════════════════════════════════════════
local NFIL, NG, NSP, MF, NR = 5, 24, 44, 26, 6
local SPH_NI, SPH_NJ = 17, 27
local MAIN_ECH = 0.55                 -- la main d'or : 1,5 m de doigts ouverts
local AN_NI, AN_NJ = 22, 5
local ON_NI, ON_NJ = 10, 61
local ON_NA, ON_NR = 21, 6           -- releve du sol sous l'onde (angles, rayons)
local EC = 3                         -- cote de la grille d'un eclat

-- silhouette de la cible : (hauteur, rayon de la spirale), a plat
local SIL = { 0, 9, 10, 9.5, 22, 10.5, 34, 13, 46, 14.5, 56, 16.5, 62, 10, 66, 9.5, 72, 10.5, 78, 4 }
local function Silhouette(h)
    if h <= 0 then return 9 end
    for i = 3, #SIL, 2 do
        local h1 = SIL[i]
        if h <= h1 then
            local h0, r0, r1 = SIL[i - 2], SIL[i - 1], SIL[i + 1]
            local k = (h - h0) / (h1 - h0)
            k = k * k * (3 - 2 * k)
            return r0 + (r1 - r0) * k
        end
    end
    return 4
end

-- rotation de (x,y,z) autour de l'axe unitaire (ax,ay,az), cos c, sin s
local function Rot(ax, ay, az, c, s, x, y, z)
    local d = (ax * x + ay * y + az * z) * (1 - c)
    return x * c + (ay * z - az * y) * s + ax * d,
        y * c + (az * x - ax * z) * s + ay * d,
        z * c + (ax * y - ay * x) * s + az * d
end

-- Donnees fixes de la sphere (directions, bosses, UV), calculees une fois.
local SPH
local function DonneesSphere()
    if SPH then return SPH end
    SPH = { dx = {}, dy = {}, dz = {}, bosse = {}, creux = {}, SU = {}, SV = {}, U = {}, V = {} }
    for i = 0, SPH_NI - 1 do
        local th = PI * i / (SPH_NI - 1)
        for j = 0, SPH_NJ - 1 do
            local ph = TAU * j / (SPH_NJ - 1)
            local k = i * SPH_NJ + j + 1
            local x, y, z = sin(th) * cos(ph), sin(th) * sin(ph), cos(th)
            SPH.dx[k], SPH.dy[k], SPH.dz[k] = x, y, z
            SPH.SU[k], SPH.SV[k] = j / (SPH_NJ - 1), i / (SPH_NI - 1)
            SPH.U[k], SPH.V[k] = j / (SPH_NJ - 1) * 4, i / (SPH_NI - 1) * 2
            SPH.bosse[k] = 0.018 * sin(x * 7 + y * 3) * sin(y * 6 - z * 5) + 0.012 * sin(z * 11 + x * 9)
            SPH.creux[k] = 0.5 + 0.5 * sin(x * 5.3 + 1) * sin(y * 4.1 + z * 3.7 + 2)
        end
    end
    SPH.pail = Points(SPH_NI * SPH_NJ, 90, 7)
    return SPH
end

local function Levee(c, tc)
    if tc <= T.leve0 then return 0 end
    if tc >= T.leve1 then return c.lev + 3 * sin((tc - T.leve1) * 2.4) end
    local u = (tc - T.leve0) / (T.leve1 - T.leve0)
    return c.lev * (Lisse(u) + 0.06 * sin(PI * u))
end

-- Trace au sol des filets : le chemin que la main d'or a suivi, ses derniers SUITE u. Refaite quand elle avance.
local SUITE = 900
local BX0, BY0, BZ0, BA0 = {}, {}, {}, {}
local function Allonger(c)
    local tr = c.trace
    local q = tr[#tr]
    local d = sqrt((c.T.x - q.x) ^ 2 + (c.T.y - q.y) ^ 2)
    if d < 18 then return end
    tr[#tr + 1] = { x = c.T.x, y = c.T.y, z = c.T.z, l = q.l + d }
    if #tr > 160 then table.remove(tr, 1) end
end
local function PoserChemins(c)
    local F, R, tr = c.F, c.R, c.trace
    local nt = #tr
    local fin = tr[nt]
    local L = fin.l + sqrt((c.T.x - fin.x) ^ 2 + (c.T.y - fin.y) ^ 2)
    local L0 = max(tr[1].l, L - SUITE)
    local L1 = max(L0 + 1, L - 24)
    -- la ligne du milieu
    local j = 1
    for k = 1, NG do
        local a = L0 + (L1 - L0) * (k - 1) / (NG - 1)
        while j < nt and tr[j + 1].l < a do j = j + 1 end
        local p, q = tr[j], tr[j + 1]
        local qx, qy, qz, ql = c.T.x, c.T.y, c.T.z, L
        if q then qx, qy, qz, ql = q.x, q.y, q.z, q.l end
        local w = ql - p.l > 0.5 and clamp((a - p.l) / (ql - p.l), 0, 1) or 0
        BX0[k], BY0[k], BZ0[k], BA0[k] = p.x + (qx - p.x) * w, p.y + (qy - p.y) * w, p.z + (qz - p.z) * w, a
    end
    F:SetUnpacked(c.T.x - BX0[NG - 2], c.T.y - BY0[NG - 2], 0)
    if F:LengthSqr() < 1 then F:Set(c.dir) end
    F:Normalize()
    R:SetUnpacked(F.y, -F.x, 0)
    for i = 1, NFIL do
        local f = c.fils[i]
        local kp, zp
        for k = 1, NG do
            local a = BA0[k]
            local k1, k2 = max(1, k - 1), min(NG, k + 1)
            local tx, ty = BX0[k2] - BX0[k1], BY0[k2] - BY0[k1]
            local tl = sqrt(tx * tx + ty * ty)
            if tl < 0.01 then tx, ty = F.x, F.y else tx, ty = tx / tl, ty / tl end
            -- ils partent de ses pieds, s'ecartent, et se rejoignent a la main ; leurs ondes restent en place dans le monde
            local e0, e1 = Lisse(a / 160), Lisse((L - a) / 190)
            local lat = f.off * (1 - e0) + f.fin * (1 - e1) + (f.amp * 0.75 + f.ondA * 1.6 * sin(a * f.ondF * 0.011 + f.ondP)) * e0 * e1
            f.SX[k], f.SY[k] = BX0[k] + ty * lat, BY0[k] - tx * lat
            -- Le sol sous le chemin : une trace tous les 4 points, le reste interpole.
            if k % 4 == 1 or k == NG then
                local z = Sol(f.SX[k], f.SY[k], BZ0[k])
                if kp then
                    for kk = kp + 1, k - 1 do f.SZ[kk] = zp + (z - zp) * (kk - kp) / (k - kp) end
                end
                f.SZ[k] = z
                kp, zp = k, z
            end
        end
    end
    c.poseX, c.poseY, c.poseZ, c.poseT = c.T.x, c.T.y, c.T.z, c.now + 0.06
end

local function Lancer(id, lanc, Ap, dir, t0)
    local c = { id = id, ne = t0, debut = t0, A = Vector(Ap), T = Vector(Ap), Tc = Vector(Ap), lanc = lanc,
        dir = Vector(dir), VT = Vector(), pointA = t0 + 0.4, trace = { { x = Ap.x, y = Ap.y, z = Ap.z, l = 0 } }, kMain = 0, serreMain = 0, mainPos = Vector(Ap), mainDir = Vector(dir),
        F = Vector(), R = Vector(), V = Vector(Ap), C = Vector(Ap),
        lev = T.hauteur, faits = {}, acc = {}, eclats = {}, rayons = {}, cotes = {},
        tc = 0, now = CurTime(), d2 = 0, proche = true, fonte = 1, solT = Ap.z }
    c.em = ParticleEmitter(c.T, false)

    c.fils = {}
    for i = 1, NFIL do
        local cote = (i - (NFIL + 1) / 2) / ((NFIL - 1) / 2)          -- -1..1 : l'eventail
        local f = { g = Grille(MF, NR + 1), tete = 0, queue = 0, LG = 0, n = 0, vis = false, avant = 0,
            epais = (i % 2 == 0) and 9.5 or 7.5,          -- peu de langues, larges et plates
            off = cote * 20,
            amp = Rand(50, 85) * (0.4 + 0.6 * abs(cote)) * (cote >= 0 and 1 or -1) + Rand(-12, 12),
            ondF = Rand(1.2, 2.4), ondP = Rand(0, TAU), ondA = Rand(6, 14),
            fin = Rand(-13, 13),
            retard = Rand(0, 0.12) + abs(cote) * 0.08,
            sens = (i % 2 == 0) and -1 or 1,
            tours = Rand(1.6, 2.2), ph = Rand(0, TAU),
            SX = {}, SY = {}, SZ = {}, PX = {}, PY = {}, PZ = {}, PL = {}, PS = {},
            pail = Points(MF * (NR + 1), 7, 100 + i * 37) }
        f.th0 = math.atan2(f.fin, -24)
        c.fils[i] = f
    end
    PoserChemins(c)

    c.ax, c.ay, c.az = 0.28, -0.18, 1
    local al = sqrt(c.ax * c.ax + c.ay * c.ay + 1)
    c.ax, c.ay, c.az = c.ax / al, c.ay / al, c.az / al
    c.rax, c.ray, c.raz, c.rca, c.rsa = c.ax, c.ay, c.az, 1, 0

    -- les anneaux en orbite (grilles prises a leur apparition)
    c.anneaux = {}
    for i = 1, 3 do
        local n = Vector(Rand(-0.5, 0.5), Rand(-0.5, 0.5), 1)
        if i == 2 then n = Vector(0.85, 0.2, 0.5) elseif i == 3 then n = Vector(-0.3, 0.9, 0.35) end
        n:Normalize()
        local e1 = n:Cross(Vector(0.31, 0.67, 0.12))
        e1:Normalize()
        c.anneaux[i] = { n = n, e1 = e1, e2 = n:Cross(e1), w = (i == 1) and 6.5 or -7.5, ph = Rand(0, TAU),
            larg = (i == 3) and 11 or 15, r0 = 1.55 + i * 0.1, vis = false }
    end
    CERC[id] = c
    PrendreJarre(c)
    OR.Reveiller()
    return c
end

-- Epaisseur de la couche de sable a cet endroit : langues et racines se posent dessus.
local function Couche(c, x, y)
    local n = c.nappe
    if not n or n.a <= 0.01 then return 0 end
    local dx, dy = x - n.x, y - n.y
    local f = sqrt(dx * dx + dy * dy) / (n.r * 0.86 + 1)
    return f < 1 and 10 * (1 - f * f * f) * n.a or 0
end

-- ── les filets : chemin (sol puis spirale), echantillonnage, tube ─────────
local function Chemin(c, f, tc)
    local g = Lisse((tc - T.gonfle0) / (T.sphere1 - T.gonfle0))
    local spin = f.sens * (max(0, tc - T.spirale1) * 2.2 + g * 2.5)
    local PX, PY, PZ, PL, PS = f.PX, f.PY, f.PZ, f.PL, f.PS
    local n = 0
    for k = 1, NG do
        n = n + 1
        PX[n], PY[n], PZ[n], PS[n] = f.SX[k], f.SY[k], f.SZ[k], 1
    end
    local V, F, R = c.V, c.F, c.R
    for k = 0, NSP - 1 do
        local u = k / (NSP - 1)
        local h = u * HT
        local rb = Silhouette(h) + 1.5
        local hb = HC + (2 * u - 1) * RS * 0.95
        local rball = sqrt(max(0, (RS * 0.96) ^ 2 - (hb - HC) ^ 2))
        h = h + (hb - h) * g
        local r = rb + (rball - rb) * g
        local a = f.th0 + f.sens * u * f.tours * TAU + spin
        local ca, sa = cos(a), sin(a)
        n = n + 1
        PX[n] = V.x + (F.x * ca + R.x * sa) * r
        PY[n] = V.y + (F.y * ca + R.y * sa) * r
        PZ[n] = V.z + h
        PS[n] = 0
    end
    PL[1] = 0
    for k = 2, n do
        local dx, dy, dz = PX[k] - PX[k - 1], PY[k] - PY[k - 1], PZ[k] - PZ[k - 1]
        PL[k] = PL[k - 1] + sqrt(dx * dx + dy * dy + dz * dz)
    end
    f.n = n
    return PL[NG], PL[n]
end

local SX, SY, SZ, SS, SA = {}, {}, {}, {}, {}
local function Tube(c, f, tc)
    local LG, LT = Chemin(c, f, tc)
    local d = f.retard
    local ks = (tc - T.rampe1 - d) / (T.spirale1 - T.rampe1 - 0.1)
    local tete
    if tc <= T.rampe0 then tete = 0
    elseif ks <= 0 then tete = LG                               -- le chemin s'arrete a la main, qui l'allonge
    else tete = LG + (LT - LG) * Sortie(ks) end
    local queue = min(LG * Entree((tc - T.leve0 + 0.3) / 0.75), tete)
    f.tete, f.queue, f.LG = tete, queue, LG
    if tete - queue < 3 or c.fonte < 0.02 then f.vis = false return end
    f.vis = true
    local PX, PY, PZ, PL, PS, n = f.PX, f.PY, f.PZ, f.PL, f.PS, f.n
    local j = 1
    for m = 1, MF do
        local a = queue + (tete - queue) * (m - 1) / (MF - 1)
        while j < n - 1 and PL[j + 1] < a do j = j + 1 end
        local seg = PL[j + 1] - PL[j]
        local w = seg > 1e-6 and clamp((a - PL[j]) / seg, 0, 1) or 0
        SX[m] = PX[j] + (PX[j + 1] - PX[j]) * w
        SY[m] = PY[j] + (PY[j + 1] - PY[j]) * w
        SZ[m] = PZ[j] + (PZ[j + 1] - PZ[j]) * w
        SS[m] = PS[j] + (PS[j + 1] - PS[j]) * w
        SA[m] = a
    end
    f.hx, f.hy, f.hz, f.hs = SX[MF], SY[MF], SZ[MF], SS[MF]
    local g = f.g
    local P, N, U, V = g.P, g.N, g.U, g.V
    local epais = Lisse((tc - T.gonfle0 + 0.2) / 0.6)
    local fond = 1 - Lisse((tc - T.sphere1 + 0.05) / 0.22)      -- s'enfonce dans la sphere
    local Vx, Vy = c.V.x, c.V.y
    for m = 1, MF do
        local ma, mb = max(1, m - 1), min(MF, m + 1)
        local tx, ty, tz = SX[mb] - SX[ma], SY[mb] - SY[ma], SZ[mb] - SZ[ma]
        local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        local sol = SS[m]
        -- reference : la verticale au sol, la direction radiale sur la cible
        local rx, ry, rz = 0, 0, 1
        if sol < 0.5 then
            rx, ry, rz = SX[m] - Vx, SY[m] - Vy, 0
            local rl = sqrt(rx * rx + ry * ry)
            if rl < 1e-3 then rx, ry, rz = 0, 0, 1 else rx, ry = rx / rl, ry / rl end
        end
        local bx, by, bz = ty * rz - tz * ry, tz * rx - tx * rz, tx * ry - ty * rx
        local bl = sqrt(bx * bx + by * by + bz * bz)
        if bl < 1e-4 then bx, by, bz, bl = c.R.x, c.R.y, 0, 1 end
        bx, by, bz = bx / bl, by / bl, bz / bl
        local nx, ny, nz = by * tz - bz * ty, bz * tx - bx * tz, bx * ty - by * tx
        local a = SA[m]
        local pointe = min(1, sqrt(max(0, tete - a) / 18)) * min(1, sqrt(max(0, a - queue) / 9 + 0.15))
        local motte = 1 + 0.22 * sin(a * 0.23 + f.ph + tc * 5) * sin(a * 0.071 + f.ph * 2)
        local r = f.epais * (1 + (1 - sol) * (0.1 + 0.55 * epais)) * pointe * motte * (sol > 0.5 and 1 or fond) * c.fonte
        local w, h = r * (0.85 + 1.15 * sol), r * (0.42 + 0.14 * sol)      -- langue plate au sol, bande sur la cible
        local cx, cy, cz = SX[m], SY[m], SZ[m] + (h * 0.75 + (sol > 0.05 and Couche(c, SX[m], SY[m]) or 0)) * sol
        for jj = 0, NR do
            local ph = jj / NR * TAU
            local cp, sp = cos(ph), sin(ph)
            local k = (m - 1) * (NR + 1) + jj + 1
            P[k]:SetUnpacked(cx + bx * cp * w + nx * sp * h, cy + by * cp * w + ny * sp * h, cz + bz * cp * w + nz * sp * h)
            local qx, qy, qz = bx * cp * h + nx * sp * w, by * cp * h + ny * sp * w, bz * cp * h + nz * sp * w
            local ql = sqrt(qx * qx + qy * qy + qz * qz) + 1e-6
            N[k]:SetUnpacked(qx / ql, qy / ql, qz / ql)
            U[k] = jj / NR * 1.3
            V[k] = a / 26
        end
    end
    OR.SensTube(g)
end

-- ── la sphere ───────────────────────────────────────────────────────────────
local function Sphere(c, tc, now)
    local sp = c.sp
    local R, serre = RS, 0
    if tc < T.sphere1 then
        local k = clamp((tc - T.sphere0) / (T.sphere1 - T.sphere0), 0, 1)
        R = RS * (0.84 + 0.16 * Sortie(k)) + RS * 0.05 * sin(PI * k)
    elseif c.serre0 and now >= c.serre0 then
        serre = clamp((now - c.serre0) / T.serre, 0, 1)
        R = RS * (1 - 0.24 * Entree(serre)) + 1.4 * sin(tc * 73) * serre
    else
        R = RS * (1 + 0.012 * sin(tc * 5))
    end
    c.R_sphere, c.serre = R, serre
    local ang = 0.55 * max(0, tc - T.sphere0) + 2.2 * Entree(serre)
    local ca, sa = cos(ang), sin(ang)
    local ax, ay, az = c.ax, c.ay, c.az
    local Cx, Cy, Cz = c.C.x, c.C.y, c.C.z
    local P, N = sp.P, sp.N
    local dX, dY, dZ, bosse, creux = SPH.dx, SPH.dy, SPH.dz, SPH.bosse, SPH.creux
    for k = 1, SPH_NI * SPH_NJ do
        local x, y, z = Rot(ax, ay, az, ca, sa, dX[k], dY[k], dZ[k])
        local r = R * (1 + bosse[k] - 0.12 * serre * creux[k])
        P[k]:SetUnpacked(Cx + x * r, Cy + y * r, Cz + z * r)
        N[k]:SetUnpacked(x, y, z)
    end
    c.rax, c.ray, c.raz, c.rca, c.rsa = ax, ay, az, ca, sa
end

-- ── les anneaux en orbite (rubans plats qui se resserrent puis rentrent) ──
local function Anneau(c, an, tc)
    local k = clamp((tc - T.anneau0) / 1.25, 0, 1)
    local fin = 1 - Lisse((tc - T.sphere1 - 0.3) / 0.5)
    if k <= 0 or fin <= 0 then an.vis = false return end
    an.vis = true
    -- a la fin le ruban s'enfonce dans la sphere, il ne s'amincit pas
    local rad = RS * (an.r0 - (an.r0 - 1.08) * Sortie(k)) * (0.5 + 0.5 * fin)
    OR.Ruban(an.g, AN_NI, AN_NJ, c.C.x, c.C.y, c.C.z, an.n, an.e1, an.e2, rad,
        TAU * (0.35 + 0.45 * Sortie(k * 1.6)), an.ph + an.w * tc, an.larg, 3.2, tc)
end

-- ── le pied d'or : un tronc torsade porte la cible, ses racines s'etalent au sol ──
local RA_N, RA_NI, RA_NJ = 9, 10, 6
local TR_NI, TR_NJ = 10, 13
local function PiedOr(c)
    local p = { tronc = Grille(TR_NI, TR_NJ), rac = {}, k = -1 }
    for i = 1, RA_N do
        local a, L = (i + Rand(-0.3, 0.3)) / RA_N * TAU, Rand(75, 150)
        local r = { g = Grille(RA_NI, RA_NJ), a = a, L = L, w = Rand(11, 17), ph = Rand(0, TAU), z = {} }
        for m = 1, 3 do r.z[m] = Sol(c.T.x + cos(a) * L * m / 3, c.T.y + sin(a) * L * m / 3, c.solT) end
        p.rac[i] = r
    end
    return p
end

local function RendrePied(c)
    local p = c.pied
    if not p then return end
    c.pied = nil
    Rendre(p.tronc)
    for i = 1, RA_N do Rendre(p.rac[i].g) end
end

local function MajPied(c, tc)
    local p = c.pied
    local pousse = Sortie((tc - T.leve0 + 0.2) / 0.9) * c.fonte
    local Tx, Ty, solT = c.T.x, c.T.y, c.solT
    -- le tronc : du sol aux pieds de la cible ; il coule quand la sphere est fermee
    local fin = 1 - Lisse((tc - T.sphere1 + 0.05) / 0.45)
    p.vis = pousse > 0.03
    p.visT = p.vis and fin > 0.03
    if p.visT then
        local g = p.tronc
        local haut = max(6, c.V.z - solT + 10)
        for i = 0, TR_NI - 1 do
            local u = i / (TR_NI - 1)
            local r0 = (9 + 17 * (1 - u) ^ 3) * pousse * fin
            for j = 0, TR_NJ - 1 do
                local ph = j / (TR_NJ - 1) * TAU
                local r = r0 * (1 + 0.24 * sin(ph * 4 + u * 5 + tc * 1.8))
                local kk = i * TR_NJ + j + 1
                g.P[kk]:SetUnpacked(Tx + cos(ph) * r, Ty + sin(ph) * r, solT - 2 + haut * u)
                g.U[kk], g.V[kk] = j / (TR_NJ - 1) * 1.6, u * haut / 40 - tc
            end
        end
        Normales(g, true, Tx, Ty, solT + haut * 0.5)
    end
    -- les racines : refaites seulement tant qu'elles poussent
    if not p.vis then return end
    if abs(pousse - p.k) < 0.004 then
        if pousse > 0.99 and not p.fige then
            p.fige = true
            for q = 1, RA_N do OR.Figer(p.rac[q].g, 1.0, 1.4) end
        end
        return
    end
    p.k, p.fige = pousse, false
    for q = 1, RA_N do
        local ra = p.rac[q]
        local g = ra.g
        OR.Defiger(g)
        local ca, sa = cos(ra.a), sin(ra.a)
        for i = 0, RA_NI - 1 do
            local s = i / (RA_NI - 1)
            local d = 8 + (ra.L * pousse - 8) * s
            local lat = sin(s * 5 + ra.ph) * 11 * s
            local f = clamp(d / ra.L, 0, 1) * 3
            local m = min(2, floor(f))
            local z0, z1 = m == 0 and solT or ra.z[m], ra.z[m + 1]
            local w = (ra.w * (1 - s) ^ 0.6 + 0.8) * min(1, pousse * 1.5)
            local cx, cy = Tx + ca * d - sa * lat, Ty + sa * d + ca * lat
            local cz = z0 + (z1 - z0) * (f - m) + w * 0.45 + Couche(c, cx, cy) + 16 * (1 - s) ^ 5 * pousse
            for j = 0, RA_NJ - 1 do
                local ph = j / (RA_NJ - 1) * TAU
                local cp, sp = cos(ph), sin(ph)
                local kk = i * RA_NJ + j + 1
                g.P[kk]:SetUnpacked(cx - sa * cp * w, cy + ca * cp * w, cz + sp * w * 0.75)
                g.N[kk]:SetUnpacked(-sa * cp, ca * cp, sp)
                g.U[kk], g.V[kk] = j / (RA_NJ - 1), d / 26
            end
        end
        Sens(g)
    end
end

-- ── l'onde d'or au sol (anneau opaque qui deferle) ─────────────────────────
local function OndeZ(o, a, rr)
    local tab = o.tab
    local fa = (a % TAU) / TAU * (ON_NA - 1)
    local ia = min(ON_NA - 2, floor(fa))
    local fr = clamp((rr - 40) / 130, 0, ON_NR - 1.001)
    local ir = floor(fr)
    local ir2 = min(ir + 1, ON_NR - 1)
    local wa, wr = fa - ia, fr - ir
    local z0 = tab[ia * ON_NR + ir + 1] + (tab[ia * ON_NR + ir2 + 1] - tab[ia * ON_NR + ir + 1]) * wr
    local z1 = tab[(ia + 1) * ON_NR + ir + 1] + (tab[(ia + 1) * ON_NR + ir2 + 1] - tab[(ia + 1) * ON_NR + ir + 1]) * wr
    return z0 + (z1 - z0) * wa
end

local function OndeSol(c, now)
    local o = c.onde
    local age = now - o.ne
    local k = age / 1.5
    if k >= 1 then Rendre(o.g) c.onde = nil return end
    local r = 40 + 640 * Sortie(k)
    local w = 64 + r * 0.2
    -- une vraie vague : haute, elle garde son epaisseur puis s'ecroule a la fin
    local h = 74 * (1 - k) ^ 0.75 * min(1, age * 7)
    o.r, o.h = r, h
    local g = o.g
    local P, U, V = g.P, g.U, g.V
    for j = 0, ON_NJ - 1 do
        local a = j / (ON_NJ - 1) * TAU
        local ca, sa = cos(a), sin(a)
        -- des cretes : bosses pointues et inegales, qui glissent le long de la vague
        local c1, c2 = abs(sin(a * 4.5 + 0.6 * sin(a * 2) + age * 1.2)), abs(sin(a * 8 - age * 1.7 + 1.3))
        local bos = 0.5 + 0.55 * (1 - c1) ^ 1.6 + 0.3 * (1 - c2) ^ 2
        for i = 0, ON_NI - 1 do
            local s = i / (ON_NI - 1)
            local prof = s < 0.66 and Lisse(s / 0.66) ^ 1.25 or ((1 - s) / 0.34) ^ 0.55
            -- la crete penche vers l'avant, le front est raide
            local rr = r + (s - 0.66) * w + prof * prof * h * bos * 0.42
            local kk = i * ON_NJ + j + 1
            P[kk]:SetUnpacked(o.x + ca * rr, o.y + sa * rr, OndeZ(o, a, rr) - 3 + h * bos * prof)
            U[kk] = a * 7
            V[kk] = s * 1.5 - age
        end
    end
    Normales(g, false)
end

-- ── eclatement ──────────────────────────────────────────────────────────────
-- `doux` : la prise se defait (duel gagne, temps ecoule, depart) : peu d'eclats,
-- pas d'eclair ni d'onde. Sinon : l'ECRASEMENT, le temps fort.
local NRAY, VIE_RAY = 13, 0.5         -- rayons de l'eclatement : nombre, duree (s)
local function Eclater(c, now, doux)
    local Cx, Cy, Cz = c.C.x, c.C.y, c.C.z
    local Rb = c.R_sphere or RS * 0.76
    local em = c.em
    if c.sp then
        local ax, ay, az, ca, sa = c.rax, c.ray, c.raz, c.rca, c.rsa
        local NB, NSEC = doux and 3 or 5, doux and 6 or 9
        for bi = 0, NB - 1 do
            for sj = 0, NSEC - 1 do
                local t0, t1 = PI * bi / NB, PI * (bi + 1) / NB
                local decal = (bi % 2) * 0.5
                local p0, p1 = TAU * (sj + decal) / NSEC, TAU * (sj + decal + 1) / NSEC
                local g = Grille(EC, EC)
                local e = { g = g, ox = {}, oy = {}, oz = {}, n0x = {}, n0y = {}, n0z = {}, SU = {}, SV = {}, ne = now }
                local ccx, ccy, ccz = 0, 0, 0
                for i = 0, EC - 1 do
                    for j = 0, EC - 1 do
                        local th = t0 + (t1 - t0) * (0.06 + 0.88 * i / (EC - 1))
                        local ph = p0 + (p1 - p0) * (0.06 + 0.88 * j / (EC - 1))
                        local x, y, z = Rot(ax, ay, az, ca, sa, sin(th) * cos(ph), sin(th) * sin(ph), cos(th))
                        local k = i * EC + j + 1
                        e.n0x[k], e.n0y[k], e.n0z[k] = x, y, z
                        e.ox[k], e.oy[k], e.oz[k] = x * Rb, y * Rb, z * Rb
                        ccx, ccy, ccz = ccx + x * Rb, ccy + y * Rb, ccz + z * Rb
                        e.SU[k], e.SV[k] = ph / TAU, th / PI
                        g.U[k], g.V[k] = ph * 0.6, th * 0.6
                    end
                end
                ccx, ccy, ccz = ccx / (EC * EC), ccy / (EC * EC), ccz / (EC * EC)
                for k = 1, EC * EC do e.ox[k], e.oy[k], e.oz[k] = e.ox[k] - ccx, e.oy[k] - ccy, e.oz[k] - ccz end
                local cl = sqrt(ccx * ccx + ccy * ccy + ccz * ccz) + 1e-6
                local vit = doux and Rand(150, 320) or Rand(330, 760)
                local axx, axy, axz = Dir()
                e.x, e.y, e.z = Cx + ccx, Cy + ccy, Cz + ccz
                e.vx, e.vy = ccx / cl * vit, ccy / cl * vit
                e.vz = ccz / cl * vit * 0.8 + (doux and Rand(40, 120) or Rand(120, 330))
                e.ax, e.ay, e.az = axx, axy, axz
                e.w = Rand(4, 12) * (random() < 0.5 and -1 or 1)
                e.vie = Rand(1.1, 1.9)
                e.sol = c.solT
                c.eclats[#c.eclats + 1] = e
            end
        end
    end
    -- la poussiere : beaucoup, en relief, qui roule (vie bornee : lisibilite PvP)
    local kd = c.d2 < DIST_DET2 and 1 or 0.5
    local nR, nA = floor((doux and 60 or 170) * kd), floor((doux and 28 or 56) * kd)
    for n = 1, nR do
        -- le coeur de l'eclatement est lumineux, le bord plus sombre
        local vif = n <= nR * 0.3
        local dx, dy, dz = Rand(-1, 1), Rand(-1, 1), Rand(-1, 1) * 0.7 + 0.15
        local dl = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
        dx, dy, dz = dx / dl, dy / dl, dz / dl
        local r = Rb * Rand(0.2, 1.0)
        local v = (doux and Rand(120, 360) or Rand(220, 760)) * (vif and 0.75 or 1)
        Bouffee(Cx + dx * r, Cy + dy * r, Cz + dz * r, dx * v, dy * v, dz * v * 0.8,
            Rand(0.9, VIE_ECLAT), Rand(28, 60), Rand(120, 250), vif and 1.2 or Rand(0.75, 1.1), Rand(190, 245), Rand(2.0, 2.8), Rand(-25, 20))
    end
    -- au sol : la poussiere soufflee qui roule en anneau
    for _ = 1, nA do
        local a = Rand(0, TAU)
        local ca2, sa2 = cos(a), sin(a)
        local r, v = Rand(20, 90), doux and Rand(200, 420) or Rand(360, 720)
        Bouffee(Cx + ca2 * r, Cy + sa2 * r, c.solT + Rand(8, 30), ca2 * v, sa2 * v, Rand(10, 70),
            Rand(1.0, VIE_ECLAT), Rand(36, 60), Rand(150, 260), Rand(0.7, 0.95), Rand(170, 230), Rand(1.6, 2.2), Rand(4, 14))
    end
    local nG, nM, nP = floor((doux and 140 or 480) * kd), floor((doux and 34 or 110) * kd), floor((doux and 24 or 90) * kd)
    for _ = 1, nG do
        local ux, uy, uz = Dir()
        local r = Rb * Rand(0.5, 1)
        vP2:SetUnpacked(Cx + ux * r, Cy + uy * r, Cz + uz * r)
        local v = Rand(260, 900)
        vV2:SetUnpacked(ux * v, uy * v, uz * v + Rand(0, 260))
        GrainMat(em, vP2, vV2, Rand(0.9, 2.0), Rand(2.5, 6), Rand(0.6, 1))
    end
    for _ = 1, nM do
        local ux, uy, uz = Dir()
        vP2:SetUnpacked(Cx + ux * Rb * 0.8, Cy + uy * Rb * 0.8, Cz + uz * Rb * 0.8)
        local v = Rand(200, 620)
        vV2:SetUnpacked(ux * v, uy * v, uz * v + Rand(60, 300))
        Motte(em, vP2, vV2, Rand(0.9, 1.7), Rand(10, 26), Rand(0.3, 0.75))
    end
    for _ = 1, nP do
        local ux, uy, uz = Dir()
        local r = Rb * Rand(0.6, 1.6)
        vP2:SetUnpacked(Cx + ux * r, Cy + uy * r, Cz + uz * r)
        local v = Rand(80, 260)
        vV2:SetUnpacked(ux * v, uy * v, uz * v)
        Paillette(em, vP2, vV2, Rand(0.3, 0.8), Rand(14, 30))
    end
    if doux then
        OR.Son("cercueil_defait", c.C)
        return
    end
    -- le temps fort : rayons, eclair, onde au sol, lumiere
    for i = 1, NRAY do
        local r = c.rayons[i] or {}
        r.a, r.l, r.w = (i + Rand(-0.35, 0.35)) / NRAY * TAU, Rand(520, 1150), Rand(10, 26)
        c.rayons[i] = r
    end
    c.flash = now
    c.Cflash = Vector(c.C)
    local o = { ne = now, x = Cx, y = Cy, g = Grille(ON_NI, ON_NJ), tab = {}, r = 40, h = 0 }
    for ia = 0, ON_NA - 2 do
        local a = ia / (ON_NA - 1) * TAU
        for ir = 0, ON_NR - 1 do
            local rr = 40 + ir * 130
            o.tab[ia * ON_NR + ir + 1] = Sol(Cx + cos(a) * rr, Cy + sin(a) * rr, c.solT)
        end
    end
    for ir = 0, ON_NR - 1 do o.tab[(ON_NA - 1) * ON_NR + ir + 1] = o.tab[ir + 1] end
    o.pail = Points(ON_NI * ON_NJ, 50, 77)
    if c.onde then Rendre(c.onde.g) end
    c.onde = o
    local dl = DynamicLight(36100 + c.id % 50)
    if dl then
        dl.pos = c.Cflash dl.r, dl.g, dl.b = 255, 205, 110
        dl.brightness = 4 dl.size = 900 dl.decay = 2400 dl.dietime = now + 0.5
    end
    OR.Son("cercueil_eclat", c.C)
end

--- La prise se defait sans ecrasement : la sphere s'effondre doucement.
local function Defaire(c, now)
    if c.eclat then return end
    c.doux = true
    c.eclat = now
end

local function FermerCercueil(c)
    LacherJarre(c)
    RendrePied(c)
    OR.RendreNappe(c.nappe)
    c.nappe = nil
    for i = 1, #c.cotes do
        Rendre(c.cotes[i].g)
        Rendre(c.cotes[i].mont)
    end
    c.cotes = {}
    if c.boucle then c.boucle:Stop() c.boucle = nil end
    if c.faits.voile and not c.faits.eclat then OR.EcranFin("sakin_pris") end
    if c.em then c.em:Finish() c.em = nil end
    for i = 1, #c.fils do Rendre(c.fils[i].g) c.fils[i].g = nil end
    if c.sp then Rendre(c.sp) c.sp = nil end
    for i = 1, #c.anneaux do
        local an = c.anneaux[i]
        if an.g then Rendre(an.g) an.g = nil end
    end
    for i = 1, #c.eclats do Rendre(c.eclats[i].g) end
    c.eclats = {}
    if c.onde then Rendre(c.onde.g) c.onde = nil end
end

local ETAPES = {}                     -- les etapes de MajCercueil : une fonction Lua ne retient que 60 noms du dehors

-- la main d'or au bout des filets : doigts ouverts dans la course, elle se referme sur sa prise puis rentre dans le sable
function ETAPES.MajMain(c, now, dt, tr, tc, dens)
    if tc <= T.rampe0 then return end
    local em = c.em
    local court = not c.saisi and not c.rate
    local but = court and 1 or c.saisi and tr < T.prise + 0.45 and 1 or 0
    c.kMain = c.kMain + (but - c.kMain) * min(1, dt * (but > 0 and 9 or 6))
    c.serreMain = c.serreMain + ((court and 0.08 or 1) - c.serreMain) * min(1, dt * 11)
    local e = MAIN_ECH * c.kMain
    local avance = court and -20 or 0
    c.mainPos:SetUnpacked(c.T.x + c.F.x * avance, c.T.y + c.F.y * avance, c.solT + (court and 58 + 7 * sin(now * 17) or 22) - 120 * (1 - c.kMain))
    vT:SetUnpacked(c.F.x * (court and 1 or 0.12), c.F.y * (court and 1 or 0.12), court and 0.5 or 1)
    vT:Normalize()
    c.mainDir:SetUnpacked(c.mainDir.x + (vT.x - c.mainDir.x) * min(1, dt * 12), c.mainDir.y + (vT.y - c.mainDir.y) * min(1, dt * 12), c.mainDir.z + (vT.z - c.mainDir.z) * min(1, dt * 12))
    c.echMain = e
    if court then
        -- elle laboure le sable : une gerbe de chaque cote, des mottes devant
        for _ = 1, Acc(c, "gerbe", 60 * dens, dt) do
            local cote = random() < 0.5 and -1 or 1
            local w = Rand(18, 46) * cote
            Bouffee(c.T.x + c.R.x * w, c.T.y + c.R.y * w, c.solT + Rand(6, 26), c.R.x * cote * Rand(90, 240) + c.F.x * 60, c.R.y * cote * Rand(90, 240) + c.F.y * 60, Rand(40, 150),
                Rand(0.7, 1.3), Rand(22, 34), Rand(90, 170), Rand(0.95, 1.1), Rand(130, 190), 1.9, 8)
        end
        for _ = 1, Acc(c, "mottes", 46 * dens, dt) do
            pT:SetUnpacked(c.T.x + c.R.x * Rand(-40, 40), c.T.y + c.R.y * Rand(-40, 40), c.solT + 8)
            vT:SetUnpacked(c.F.x * Rand(120, 420) + Rand(-120, 120), c.F.y * Rand(120, 420) + Rand(-120, 120), Rand(120, 360))
            Motte(em, pT, vT, Rand(0.6, 1.1), Rand(5, 13), Rand(0.35, 0.8))
        end
    end
end

-- les filets : leurs grains, leurs mottes
function ETAPES.MajFils(c, dt, tc, dens)
    local em = c.em
    for i = 1, NFIL do
        local f = c.fils[i]
        Tube(c, f, tc)
        local bouge = f.vis and (f.tete - f.avant) > 0.4
        f.avant = f.tete
        if bouge then
            local auSol = f.hs > 0.5
            for _ = 1, Acc(c, i, 70 * (auSol and 1 or 0.45) * dens, dt) do
                pT:SetUnpacked(f.hx + Rand(-3, 3), f.hy + Rand(-3, 3), f.hz + Rand(0, 3))
                vT:SetUnpacked(Rand(-70, 70), Rand(-70, 70), Rand(60, 200))
                GrainMat(em, pT, vT, Rand(0.5, 1.1), Rand(1.4, 3.2), Rand(0.3, 0.9))
            end
            if tc < T.leve0 then
                for _ = 1, Acc(c, i + 100, (auSol and 25 or 8) * dens, dt) do
                    Bouffee(f.hx + Rand(-6, 6), f.hy + Rand(-6, 6), f.hz + Rand(2, 6), Rand(-35, 35), Rand(-35, 35), Rand(8, 36),
                        Rand(0.9, 1.5), Rand(16, 28), Rand(70, 125), Rand(0.8, 1.05), Rand(130, 185), 2.0, 9)
                end
                -- des mottes qui roulent devant la tete
                for _ = 1, Acc(c, i + 200, (auSol and 9 or 0) * dens, dt) do
                    pT:SetUnpacked(f.hx + Rand(-4, 4), f.hy + Rand(-4, 4), f.hz + Rand(1, 4))
                    vT:SetUnpacked(Rand(-60, 60), Rand(-60, 60), Rand(40, 140))
                    Motte(em, pT, vT, Rand(0.5, 0.9), Rand(4, 8), Rand(0.3, 0.7))
                end
                for _ = 1, Acc(c, i + 300, 7 * dens, dt) do
                    pT:SetUnpacked(f.hx + Rand(-8, 8), f.hy + Rand(-8, 8), f.hz + Rand(2, 14))
                    Paillette(em, pT, V0, Rand(0.15, 0.35), Rand(7, 13))
                end
            end
        end
    end
end

-- la main n'a rien pris : les filets retombent en poussiere
function ETAPES.Retomber(c)
    local em = c.em
    if c.boucle then c.boucle:FadeOut(0.4) end
    OR.Son("cercueil_defait", c.T, 108)
    for i = 1, NFIL do
        local f = c.fils[i]
        for k = 3, NG, 3 do
            Bouffee(f.SX[k], f.SY[k], f.SZ[k] + 4, Rand(-40, 40), Rand(-40, 40), Rand(10, 45),
                Rand(0.8, 1.4), Rand(9, 15), Rand(30, 52), Rand(0.8, 1.0), Rand(120, 175), 2.0, 4)
            pT:SetUnpacked(f.SX[k], f.SY[k], f.SZ[k] + 4)
            vT:SetUnpacked(Rand(-80, 80), Rand(-80, 80), Rand(60, 190))
            GrainMat(em, pT, vT, Rand(0.5, 1.0), Rand(1.6, 3.4), Rand(0.3, 0.9))
        end
    end
end

function ETAPES.Sonner(c, now, tc, eclate)
    if tc > 0 and Une(c, "s0") then OR.Son("cercueil_depart", c.A) end
    if not c.saisi and not c.rate and tc > T.rampe0 and now > (c.pasSon or 0) then
        c.pasSon = now + 0.24
        OR.Son("phalange_pas", c.T, Rand(70, 84))
    end
    if c.saisi and Une(c, "s1") then
        util.ScreenShake(c.T, 5, 10, 0.5, 700)
        if IsValid(c.vict) and not eclate and not c.boucle then
            c.boucle = CreateSound(c.vict, OR.BOUCLE_CERCUEIL)
            if c.boucle then c.boucle:SetSoundLevel(74) c.boucle:PlayEx(0.05, 100) c.boucle:ChangeVolume(0.9, 0.5) end
        end
    end
    if c.saisi and tc > T.rampe1 and Une(c, "s2") then
        OR.Son("cercueil_prise", c.T)
    end
    if tc > T.leve0 and Une(c, "s3") then OR.Son("cercueil_leve", c.T) end
    if tc > T.sphere0 and not eclate and Une(c, "s4") then
        OR.Son("cercueil_ferme", c.C)
        if c.boucle then c.boucle:ChangeVolume(0.4, 0.4) end
    end
    if c.serre0 and now > c.serre0 and Une(c, "s5") then
        OR.Son("cercueil_serre", c.C)
    end
end

-- ── mise a jour (Think) ─────────────────────────────────────────────────────
local function MajCercueil(c, now, dt, ex, ey, ez)
    if c.finT and now >= c.finT then return false end
    local tr = now - c.ne                       -- temps reel depuis le lancer
    local tc = tr
    if not c.saisi then
        -- Rien n'est pris tant que le serveur ne l'a pas dit.
        tc = min(tc, T.prise)
        if not c.rate and now > c.pointA + 1.2 then c.rate = now end   -- la suite ne s'est jamais annoncee
    elseif not c.eclat and now > c.fin + 1.5 then
        Defaire(c, now)                         -- une fin perdue ne laisse pas une sphere collee
    end
    if c.rate then
        c.fonte = 1 - Lisse((now - c.rate) / 0.7)
        if now - c.rate > 1.5 then return false end
    end
    IntensiteJarre(c, tr, now)
    OR.SolPoussiere(c.T.z)

    -- La main court : entre deux points du serveur, elle garde son elan.
    if not c.saisi and not c.rate and now - c.pointA < 0.25 then
        c.Tc:SetUnpacked(c.Tc.x + c.VT.x * dt, c.Tc.y + c.VT.y * dt, c.Tc.z + c.VT.z * dt)
    end
    local kT = min(1, dt * 18)
    c.T:SetUnpacked(c.T.x + (c.Tc.x - c.T.x) * kT, c.T.y + (c.Tc.y - c.T.y) * kT, c.T.z + (c.Tc.z - c.T.z) * kT)
    local tb = c.tomb
    if tb and not c.eclat then                  -- Tombeau du Roi : la pierre monte, l'or avec elle
        c.T.z = max(tb.sol, tb.haut - (1 - PYR.Montee(PYR.Temps(now - tb.t0, PYR.tombeau))) * tb.enfoui)
        c.Tc.z = c.T.z
    end
    c.solT = c.T.z
    if tr < T.spirale1 or not c.saisi then Allonger(c) end

    local lev = Levee(c, tc)
    local Tx, Ty, Tz = c.T.x, c.T.y, c.T.z
    c.V:SetUnpacked(Tx, Ty, Tz + lev)
    c.C:SetUnpacked(Tx, Ty, Tz + lev + HC)
    local dx, dy, dz = c.C.x - ex, c.C.y - ey, c.C.z - ez
    -- Un lancer lointain se voit aussi du cote du lanceur.
    local ax, ay, az = c.A.x - ex, c.A.y - ey, c.A.z - ez
    c.d2 = min(dx * dx + dy * dy + dz * dz, ax * ax + ay * ay + az * az)
    c.proche = c.d2 < DIST_MAX2
    c.tc, c.now, c.ex, c.ey = tc, now, ex, ey
    if c.proche and (tr < T.spirale1 or not c.saisi) and now >= c.poseT
        and abs(Tx - c.poseX) + abs(Ty - c.poseY) + abs(Tz - c.poseZ) > 3 then PoserChemins(c) end
    local proche = c.proche
    local dens = (c.d2 < DIST_DET2 and 1 or 0.45) * (c.second and 0.6 or 1)
    local em = c.em
    local eclate = c.eclat and now >= c.eclat

    if proche then ETAPES.Sonner(c, now, tc, eclate) end
    if c.saisi and not c.eclat and c.vict == LocalPlayer() and Une(c, "voile") then OR.Ecran("sakin_pris", 1, c.fin - now + 0.5) end
    if c.eclat and now >= c.eclat and Une(c, "eclat") then
        if c.boucle then c.boucle:FadeOut(0.2) end
        if c.faits.voile then OR.EcranFin("sakin_pris") end
        if proche then Eclater(c, now, c.doux) end
        c.finT = now + 3.0
    end
    if not proche then return true end

    -- geometrie de la sphere et des anneaux (dessinee ensuite)
    c.sphVis = not eclate and tc >= T.sphere0
    if c.sphVis then
        if not c.sp then
            DonneesSphere()
            local g = Grille(SPH_NI, SPH_NJ)
            for k = 1, SPH_NI * SPH_NJ do g.U[k], g.V[k] = SPH.U[k], SPH.V[k] end
            c.sp = g
        end
        Sphere(c, tc, now)
        local lueur = 0
        if c.serre0 and now > c.serre0 then
            lueur = Lisse((now - c.serre0) / T.serre) ^ 1.3 * (0.85 + 0.15 * sin(tc * 40))
        end
        -- au sommet du Tombeau, les fissures rougeoient : on le voit de loin
        if c.tomb and c.tomb.enfoui > 0 then lueur = max(lueur, 0.42 + 0.12 * sin(now * 3.2)) end
        c.lueur = lueur
    end
    if not eclate and tc > T.anneau0 and tc < T.sphere1 + 0.9 then
        for i = 1, #c.anneaux do
            local an = c.anneaux[i]
            if not an.g then an.g = Grille(AN_NI, AN_NJ) end
            Anneau(c, an, tc)
        end
    end

    -- le pied d'or qui porte la cible
    if c.saisi and not eclate and tc > T.leve0 - 0.2 then
        if not c.pied then c.pied = PiedOr(c) end
        MajPied(c, tc)
    end

    MajCotes(c, now, tr, dt, dens)

    -- le sol se couvre d'or sous la prise, et plus loin encore a l'eclatement
    if c.verrou and not c.nappe and not c.rate then c.nappe, c.nappeT = OR.NappeDoree(c.Tc, 640), now end
    if c.nappe then
        local r = 430 * Sortie((now - c.nappeT) / 1.6)
        local a = 1
        if c.rate then a = 1 - Lisse((now - c.rate) / 1.2)
        elseif eclate then
            local age = now - c.eclat
            if not c.doux then r = r + 210 * Sortie(age / 0.7) end
            a = 1 - Lisse((age - 0.9) / 2.0)
        end
        OR.MajNappe(c.nappe, r, a)
    end

    ETAPES.MajMain(c, now, dt, tr, tc, dens)

    if not eclate and tc < T.sphere1 + 0.3 then ETAPES.MajFils(c, dt, tc, dens) end

    if c.rate and Une(c, "rate") then ETAPES.Retomber(c) end

    if not eclate and not c.rate then
        -- des grains et de petites mottes roulent le long des filets au sol
        if tc > T.rampe0 and tc < T.leve1 then
            for _ = 1, Acc(c, "long", 150 * dens, dt) do
                local f = c.fils[random(NFIL)]
                if f.vis and f.n > 0 and f.queue < f.LG then
                    local a = Rand(f.queue, min(f.tete, f.LG))
                    local k = 1
                    while k < NG - 1 and f.PL[k + 1] < a do k = k + 1 end
                    pT:SetUnpacked(f.PX[k] + Rand(-5, 5), f.PY[k] + Rand(-5, 5), f.PZ[k] + Rand(2, 6))
                    vT:SetUnpacked(Rand(-40, 40), Rand(-40, 40), Rand(30, 110))
                    if random() < 0.12 then Motte(em, pT, vT, Rand(0.5, 0.9), Rand(3, 6), Rand(0.3, 0.7))
                    else GrainMat(em, pT, vT, Rand(0.4, 0.8), Rand(1.4, 2.8), Rand(0.3, 0.9)) end
                end
            end
        end
        -- la spirale : les grains tombent des brins
        if tc > T.rampe1 and tc < T.sphere1 then
            for _ = 1, Acc(c, "chute", 260 * dens, dt) do
                local f = c.fils[random(NFIL)]
                if f.vis and f.n > NG then
                    local k = random(NG + 1, f.n)
                    if f.PL[k] < f.tete then
                        pT:SetUnpacked(f.PX[k] + Rand(-2, 2), f.PY[k] + Rand(-2, 2), f.PZ[k] - 2)
                        vT:SetUnpacked(Rand(-25, 25), Rand(-25, 25), Rand(-40, 10))
                        GrainMat(em, pT, vT, Rand(0.6, 1.3), Rand(1.4, 3.0), Rand(0.25, 0.85))
                    end
                end
            end
            for _ = 1, Acc(c, "pailS", 26 * dens, dt) do
                local f = c.fils[random(NFIL)]
                if f.vis and f.n > NG then
                    local k = random(NG + 1, f.n)
                    if f.PL[k] < f.tete then
                        pT:SetUnpacked(f.PX[k], f.PY[k], f.PZ[k])
                        Paillette(em, pT, V0, Rand(0.15, 0.3), Rand(8, 15))
                    end
                end
            end
        end
        -- la levee : la poussiere tourne au sol sous la cible, des grains montent
        if tc > T.leve0 + 0.1 then
            local fk = (tc < T.sphere1 and 1 or 0.35) * dens
            -- l'air se degage pendant la spirale : la cible ligotee et les anneaux doivent se lire
            for _ = 1, Acc(c, "tourb", (tc < T.sphere0 and 10 or 20) * fk, dt) do
                local a, r = Rand(0, TAU), Rand(30, 110)
                local ca, sa = cos(a), sin(a)
                Bouffee(Tx + ca * r, Ty + sa * r, c.solT + Rand(4, 18), -sa * 130 + ca * 40, ca * 130 + sa * 40, Rand(10, 50),
                    Rand(1.2, 2.0), Rand(22, 40), Rand(70, 130), Rand(0.75, 0.95), Rand(140, 200), 1.6, 10)
            end
            for _ = 1, Acc(c, "monte", 180 * fk, dt) do
                local a, r = Rand(0, TAU), Rand(10, 70)
                pT:SetUnpacked(Tx + cos(a) * r, Ty + sin(a) * r, c.solT + Rand(2, 10))
                vT:SetUnpacked(-sin(a) * 60, cos(a) * 60, Rand(150, 320))
                Grain(em, pT, vT, Rand(0.5, 0.9), Rand(1.2, 2.4), Rand(0.4, 1), G_MONTE)
            end
        end
        -- la fermeture : un cocon de poussiere monte autour de la cible et l'enveloppe
        if tc > T.sphere0 + 0.15 and tc < T.sphere1 + 0.1 then
            for _ = 1, Acc(c, "cocon", 60 * dens, dt) do
                local a, r = Rand(0, TAU), RS * Rand(0.7, 1.25)
                local ca, sa = cos(a), sin(a)
                Bouffee(Tx + ca * r, Ty + sa * r, c.V.z + Rand(-20, HT), -sa * 70, ca * 70, Rand(25, 95),
                    Rand(0.5, 0.8), Rand(24, 36), Rand(60, 96), Rand(0.85, 1.25), Rand(150, 215), 1.8, 6)
            end
        end
        -- la sphere formee : elle se compacte, puis des filets de sable tombent dessous
        if tc > T.sphere0 + 0.08 and Une(c, "compacte") then
            for _ = 1, 22 do
                local ux, uy, uz = Dir()
                local px, py, pz = c.C.x + ux * RS * 1.02, c.C.y + uy * RS * 1.02, c.C.z + uz * RS * 1.02
                Bouffee(px, py, pz, ux * Rand(60, 150), uy * Rand(60, 150), uz * Rand(40, 110),
                    Rand(0.8, 1.3), Rand(18, 28), Rand(45, 72), Rand(0.85, 1.05), Rand(150, 200), 2.6, 4)
            end
            for _ = 1, 30 do
                local ux, uy, uz = Dir()
                pT:SetUnpacked(c.C.x + ux * RS * 1.05, c.C.y + uy * RS * 1.05, c.C.z + uz * RS * 1.05)
                vT:SetUnpacked(ux * 40, uy * 40, uz * 40)
                Paillette(em, pT, vT, Rand(0.25, 0.6), Rand(14, 24))
            end
        end
        if tc > T.sphere1 - 0.1 then
            -- six points de ruissellement sous la sphere, qui tournent avec elle
            local i = random(6)
            local a = i / 6 * TAU + 0.4 * tc
            local rr = RS * (0.25 + 0.35 * ((i * 0.37) % 1))
            local rx, ry = c.C.x + cos(a) * rr, c.C.y + sin(a) * rr
            local rz = c.C.z - sqrt(max(0, RS * RS - rr * rr)) * 0.96
            for _ = 1, Acc(c, "ruiss", 340 * dens, dt) do
                pT:SetUnpacked(rx + Rand(-1.5, 1.5), ry + Rand(-1.5, 1.5), rz - Rand(0, 6))
                vT:SetUnpacked(Rand(-6, 6), Rand(-6, 6), Rand(-120, -40))
                GrainMat(em, pT, vT, Rand(0.6, 0.9), Rand(1.6, 3.4), Rand(0.3, 0.85))
            end
            for _ = 1, Acc(c, "ruissM", 14 * dens, dt) do
                pT:SetUnpacked(rx, ry, rz - Rand(0, 4))
                vT:SetUnpacked(Rand(-5, 5), Rand(-5, 5), Rand(-90, -30))
                Motte(em, pT, vT, Rand(0.6, 0.9), Rand(3, 6), Rand(0.35, 0.7))
            end
            -- la ou il touche le sol : une poussiere basse
            for _ = 1, Acc(c, "ruissB", 7 * dens, dt) do
                Bouffee(rx + Rand(-8, 8), ry + Rand(-8, 8), c.solT + Rand(3, 10), Rand(-50, 50), Rand(-50, 50), Rand(5, 25),
                    Rand(1.0, 1.6), Rand(12, 18), Rand(36, 60), Rand(0.8, 0.95), Rand(120, 170), 2.0, 4)
            end
            for _ = 1, Acc(c, "pailSph", 14 * dens, dt) do
                local ux, uy, uz = Dir()
                local r = (c.R_sphere or RS) * 1.03
                pT:SetUnpacked(c.C.x + ux * r, c.C.y + uy * r, c.C.z + uz * r)
                Paillette(em, pT, V0, Rand(0.15, 0.3), Rand(10, 18))
            end
        end
        -- la compression : l'or est aspire, des grains s'echappent des fissures
        if c.serre0 and now > c.serre0 then
            local k = (now - c.serre0) / T.serre
            for _ = 1, Acc(c, "aspire", 320 * dens, dt) do
                local ux, uy, uz = Dir()
                local r = RS * Rand(1.8, 3.2)
                pT:SetUnpacked(c.C.x + ux * r, c.C.y + uy * r, c.C.z + uz * r)
                vT:SetUnpacked(-ux * r * 3.2, -uy * r * 3.2, -uz * r * 3.2)
                Grain(em, pT, vT, 0.28, Rand(1.2, 2.4), Rand(0.6, 1), V0)
            end
            for _ = 1, Acc(c, "fuite", 220 * k * dens, dt) do
                local ux, uy, uz = Dir()
                local r = c.R_sphere or RS
                pT:SetUnpacked(c.C.x + ux * r, c.C.y + uy * r, c.C.z + uz * r)
                vT:SetUnpacked(ux * 90, uy * 90, uz * 90 - 40)
                GrainMat(em, pT, vT, Rand(0.4, 0.9), Rand(2, 4), Rand(0.6, 1))
            end
            local dl = DynamicLight(36150 + c.id % 50)
            if dl then
                dl.pos = c.C dl.r, dl.g, dl.b = 255, 170, 70
                dl.brightness = 1 + 3 * k dl.size = 260 + 200 * k dl.decay = 1000 dl.dietime = now + 0.1
            end
        end
    end

    -- les eclats : ils volent, tombent, se defont en poussiere
    local ecl = c.eclats
    for i = #ecl, 1, -1 do
        local e = ecl[i]
        local age = now - e.ne
        local s = 1 - Lisse((age - e.vie * 0.45) / (e.vie * 0.55))
        if s <= 0.03 then
            Rendre(e.g)
            table.remove(ecl, i)
        else
            e.vz = e.vz - 820 * dt
            local fr = max(0, 1 - 0.5 * dt)
            e.vx, e.vy = e.vx * fr, e.vy * fr
            e.x, e.y, e.z = e.x + e.vx * dt, e.y + e.vy * dt, e.z + e.vz * dt
            if e.z < e.sol + 4 then
                e.z = e.sol + 4
                if not e.pose then
                    e.pose = true
                    Bouffee(e.x, e.y, e.z + 6, e.vx * 0.2, e.vy * 0.2, 30, Rand(1.0, 1.6), Rand(24, 40), Rand(80, 140), 0.85, 210, 2.4, 6)
                end
                e.vx, e.vy, e.vz, e.w = e.vx * 0.25, e.vy * 0.25, 0, e.w * 0.3
            end
            if age > e.vie * 0.35 then
                for _ = 1, Acc(c, e, 24 * dens, dt) do
                    pT:SetUnpacked(e.x + Rand(-6, 6), e.y + Rand(-6, 6), e.z + Rand(-4, 4))
                    vT:SetUnpacked(e.vx * 0.3 + Rand(-30, 30), e.vy * 0.3 + Rand(-30, 30), Rand(-20, 40))
                    GrainMat(em, pT, vT, Rand(0.5, 1.0), Rand(1.6, 3.2), Rand(0.3, 0.9))
                end
            end
            local ang = e.w * age
            local ca, sa = cos(ang), sin(ang)
            local P, N = e.g.P, e.g.N
            for k = 1, EC * EC do
                local x, y, z = Rot(e.ax, e.ay, e.az, ca, sa, e.ox[k], e.oy[k], e.oz[k])
                P[k]:SetUnpacked(e.x + x * s, e.y + y * s, e.z + z * s)
                local nx, ny, nz = Rot(e.ax, e.ay, e.az, ca, sa, e.n0x[k], e.n0y[k], e.n0z[k])
                N[k]:SetUnpacked(nx, ny, nz)
            end
            Sens(e.g)
        end
    end

    -- l'onde au sol : la poussiere qui roule sur la crete
    if c.onde then
        OndeSol(c, now)
        local o = c.onde
        if o and o.h > 3 then
            for _ = 1, Acc(c, "ondeG", 700 * (o.h / 74) * dens, dt) do
                local a = Rand(0, TAU)
                local ca, sa = cos(a), sin(a)
                pT:SetUnpacked(o.x + ca * o.r, o.y + sa * o.r, OndeZ(o, a, o.r) + o.h * Rand(0.5, 1))
                vT:SetUnpacked(ca * Rand(120, 380), sa * Rand(120, 380), Rand(120, 360))
                GrainMat(em, pT, vT, Rand(0.5, 1.0), Rand(2.5, 5.5), Rand(0.3, 0.8))
            end
            for _ = 1, Acc(c, "ondeB", 34 * (o.h / 74) * dens, dt) do
                local a = Rand(0, TAU)
                local ca, sa = cos(a), sin(a)
                Bouffee(o.x + ca * o.r, o.y + sa * o.r, OndeZ(o, a, o.r) + Rand(8, 26), ca * Rand(100, 260), sa * Rand(100, 260), Rand(15, 60),
                    Rand(1.0, VIE_ECLAT), Rand(34, 56), Rand(110, 190), Rand(0.72, 0.9), Rand(150, 210), 1.8, 10)
            end
        end
    end
    -- la poussiere qui retombe ensuite : courte et legere (lisibilite)
    if eclate and not c.doux and now - c.eclat > 0.4 and now - c.eclat < 2.4 then
        for _ = 1, Acc(c, "voile", 12 * dens, dt) do
            local a, r = Rand(0, TAU), Rand(40, 300)
            Bouffee(Tx + cos(a) * r, Ty + sin(a) * r, c.solT + Rand(10, 140), Rand(-30, 30), Rand(-30, 30), Rand(-25, 10),
                Rand(1.2, VIE_ECLAT), Rand(60, 90), Rand(150, 240), Rand(0.7, 0.9), Rand(60, 100), 1.2, -4)
        end
    end
    return true
end

-- ── dessin du Cercueil ──────────────────────────────────────────────────────
-- Reglages du teaser d'octobre. OR.Dessiner n'ajoute le grain et le lisere que de pres.
local OPT_FIL  = { matiere = M.orVif, contour = 0.9, lisere = 0.55, contraste = 1.8, echelleFlux = 1.6, defil = 0, t = 0 }
local OPT_PIED = { matiere = M.orVif, contour = 1.0, lisere = 0.6, contraste = 1.7, echelleFlux = 1.4, defil = 0, t = 0 }
local OPT_ANN  = { matiere = M.orVif, contour = 0.8, lisere = 0.6, contraste = 1.8, defil = 0, t = 0 }
local OPT_SPH  = { matiere = M.orVif, contour = 1.8, lisere = 0.85, contraste = 1.7, t = 0 }
local OPT_ECL  = { matiere = M.orVif, contour = 0, lisere = 0, contraste = 1.7, flux = false }   -- 45 eclats : les plaques suffisent
local OPT_ONDE = { matiere = M.orVif, contour = 1.2, lisere = 0.7, contraste = 1.6, t = 0 }
local OPT_BR   = { matiere = M.orVif, contour = 0.5, lisere = 0.55, contraste = 2.0, echelleFlux = 1.6, defil = 0, t = 0 }
local OPT_MONT = { matiere = M.orVif, contour = 1.8, lisere = 0.7, contraste = 1.3, occlusion = 60, flux = false, echelleFlux = 0.45, t = 0 }

local LOT = {}                              -- pieces du meme or, envoyees ensemble
local function DessinerCotes(c, det)
    local n = 0
    for i = 1, #c.cotes do
        if c.cotes[i].visB then n = n + 1 LOT[n] = c.cotes[i].g end
    end
    if n > 0 then
        OPT_BR.t, OPT_BR.defil = c.now, -c.now * 1.4
        OR.Lot(LOT, n, OPT_BR, det)
    end
    n = 0
    for i = 1, #c.cotes do
        if c.cotes[i].m > 0.02 then n = n + 1 LOT[n] = c.cotes[i].mont end
    end
    if n > 0 then
        OR.Lot(LOT, n, OPT_MONT, det, M.plaques2)
        if det == 1 then
            for i = 1, #c.cotes do
                local b = c.cotes[i]
                if b.m > 0.02 and b.pail then OR.Paillettes(b.mont, b.pail, c.now, 1) end
            end
        end
    end
end

-- Les rideaux de sable qui coulent sous la sphere : six rubans face a l'oeil, le sable y defile.
local COUL_N = 4
local function DessinerCoulees(c)
    local tc = c.tc
    local k = Lisse((tc - T.sphere1 + 0.1) / 0.45)
    if k <= 0.02 or not M.sable then return end
    local R = c.R_sphere or RS
    local cx, cy, cz, solT, now = c.C.x, c.C.y, c.C.z, c.solT, c.now
    local dx, dy = cx - c.ex, cy - c.ey
    local dl = sqrt(dx * dx + dy * dy) + 1e-3
    local px, py = -dy / dl, dx / dl
    render.SetMaterial(M.sableOr)
    mesh_Begin(QUADS, 6 * COUL_N)
    for i = 1, 6 do
        local a = i / 6 * TAU + 0.4 * tc
        local rr = R * (0.25 + 0.35 * ((i * 0.37) % 1))
        local x, y = cx + cos(a) * rr, cy + sin(a) * rr
        local z0 = cz - sqrt(max(0, R * R - rr * rr)) * 0.94
        local z1 = z0 + (solT - z0) * k
        local l0 = 3.2 + 2.6 * ((i * 0.61) % 1)
        local vd = -now * 1.5 + i * 0.37
        for n = 0, COUL_N - 1 do
            local s0, s1 = n / COUL_N, (n + 1) / COUL_N
            local za, zb = z0 + (z1 - z0) * s0, z0 + (z1 - z0) * s1
            local la = l0 * (1 + 0.5 * s0 + 0.18 * sin(now * 7 + i * 2 + s0 * 9))
            local lb = l0 * (1 + 0.5 * s1 + 0.18 * sin(now * 7 + i * 2 + s1 * 9))
            local aa, ab = 240 * (1 - 0.55 * s0), 240 * (1 - 0.55 * s1)
            local va, vb = vd + (z0 - za) / 70, vd + (z0 - zb) / 70
            pT:SetUnpacked(x - px * la, y - py * la, za) mesh_Position(pT) mesh.TexCoord(0, i * 0.17, va) mesh_Color(255, 196, 92, aa) mesh_AdvanceVertex()
            pT:SetUnpacked(x + px * la, y + py * la, za) mesh_Position(pT) mesh.TexCoord(0, i * 0.17 + 0.09, va) mesh_Color(214, 146, 52, aa) mesh_AdvanceVertex()
            pT:SetUnpacked(x + px * lb, y + py * lb, zb) mesh_Position(pT) mesh.TexCoord(0, i * 0.17 + 0.09, vb) mesh_Color(214, 146, 52, ab) mesh_AdvanceVertex()
            pT:SetUnpacked(x - px * lb, y - py * lb, zb) mesh_Position(pT) mesh.TexCoord(0, i * 0.17, vb) mesh_Color(255, 196, 92, ab) mesh_AdvanceVertex()
        end
    end
    mesh_End()
end

local function DessinerCercueil(c, det)
    local now, tc = c.now, c.tc
    local eclate = c.eclat and now >= c.eclat
    OR.DessinerNappe(c.nappe, det)
    local pied = c.pied
    if pied and pied.vis and not eclate then
        OPT_PIED.t, OPT_PIED.defil = now, 0
        for i = 1, RA_N do LOT[i] = pied.rac[i].g end
        if pied.visT then LOT[RA_N + 1] = pied.tronc end
        OR.Lot(LOT, pied.visT and RA_N + 1 or RA_N, OPT_PIED, det)
    end
    if c.kMain > 0.03 and SAKIN_MAIN and SAKIN_MAIN.Dessiner then SAKIN_MAIN.Dessiner(c.mainPos, c.mainDir, c.echMain, c.serreMain, det, now) end
    if not eclate then
        if tc < T.sphere1 + 0.3 then
            OPT_FIL.t, OPT_FIL.defil = now, -now * 1.2
            OPT_FIL.contour = tc < T.sphere0 and 0.9 or 0
            local n = 0
            for i = 1, NFIL do
                if c.fils[i].vis then n = n + 1 LOT[n] = c.fils[i].g end
            end
            if n > 0 then OR.Lot(LOT, n, OPT_FIL, det) end
            if det == 1 then
                for i = 1, NFIL do
                    local f = c.fils[i]
                    if f.vis and f.pail then OR.Paillettes(f.g, f.pail, now, 1) end
                end
            end
        end
        if tc > T.anneau0 and tc < T.sphere1 + 0.9 then
            OPT_ANN.t = now
            local n = 0
            for i = 1, #c.anneaux do
                local an = c.anneaux[i]
                if an.vis and an.g then n = n + 1 LOT[n] = an.g end
            end
            if n > 0 then OR.Lot(LOT, n, OPT_ANN, det) end
        end
        if c.sphVis and c.sp then
            local dS = det
            OPT_SPH.t, OPT_SPH.paillettes = now, SPH.pail
            OR.Dessiner(c.sp, OPT_SPH, dS)
            if dS <= 2 then OR.Plaques(c.sp, M.plaques, SPH.SU, SPH.SV, 1, 0) end
            local l = c.lueur or 0
            if l > 0.01 then
                if M.fissures then
                    local L = l * 1.6
                    OR.Plaques(c.sp, M.fissures, SPH.SU, SPH.SV, 1, 0, min(255, 255 * L), min(255, (165 + 60 * l) * L), min(255, (60 + 60 * l) * L))
                else
                    OR.Lueur(c.sp, l * 0.6, 255, 170, 70)
                end
            end
        end
    end
    DessinerCotes(c, det)
    if not eclate then DessinerCoulees(c) end
    for i = 1, #c.eclats do
        local e = c.eclats[i]
        -- les deux faces : un eclat retourne montre son or, pas un dos noir
        render.CullMode(MATERIAL_CULLMODE_CW)
        OR.Dessiner(e.g, OPT_ECL, 2)
        render.CullMode(MATERIAL_CULLMODE_CCW)
        OR.Dessiner(e.g, OPT_ECL, det)
        if det == 1 then OR.Plaques(e.g, M.plaques, e.SU, e.SV, 1, 0) end
    end
    local o = c.onde
    if o and o.h > 0.8 then
        OPT_ONDE.t, OPT_ONDE.paillettes = now, o.pail
        OR.Dessiner(o.g, OPT_ONDE, det)
    end
end

local matRayon = matAdd
local COL_R = Color(255, 205, 120, 255)
local vR = Vector()
local function DessinerRayons(c, now, rgt, up)
    local age = now - c.flash
    if age >= VIE_RAY then return end
    local C = c.Cflash
    local k = age / VIE_RAY
    render.SetMaterial(matRayon)
    mesh_Begin(QUADS, NRAY)
    for i = 1, NRAY do
        local r = c.rayons[i]
        local ca, sa = cos(r.a), sin(r.a)
        local dx, dy, dz = rgt.x * ca + up.x * sa, rgt.y * ca + up.y * sa, rgt.z * ca + up.z * sa
        local px, py, pz = -rgt.x * sa + up.x * ca, -rgt.y * sa + up.y * ca, -rgt.z * sa + up.z * ca
        -- des faisceaux qui s'elargissent en s'eloignant (la pointe est cachee par la poussiere)
        local L = r.l * Sortie(k * 2.6)
        local w0, w = 3, r.w * (1 - 0.6 * k)
        local a = 255 * (1 - k) ^ 1.2
        local ex2, ey2, ez2 = C.x + dx * L, C.y + dy * L, C.z + dz * L
        vR:SetUnpacked(C.x + px * w0, C.y + py * w0, C.z + pz * w0) mesh_Position(vR) mesh_Color(255, 226, 150, a) mesh_AdvanceVertex()
        vR:SetUnpacked(ex2 + px * w, ey2 + py * w, ez2 + pz * w) mesh_Position(vR) mesh_Color(255, 240, 200, 0) mesh_AdvanceVertex()
        vR:SetUnpacked(ex2 - px * w, ey2 - py * w, ez2 - pz * w) mesh_Position(vR) mesh_Color(255, 240, 200, 0) mesh_AdvanceVertex()
        vR:SetUnpacked(C.x - px * w0, C.y - py * w0, C.z - pz * w0) mesh_Position(vR) mesh_Color(255, 226, 150, a) mesh_AdvanceVertex()
    end
    mesh_End()
end

-- Le coeur de l'eclatement : trois halos poses PAR-DESSUS la poussiere, qui l'eclairent de l'interieur.
local VIE_COEUR = 0.75
local function DessinerCoeur(c, now, oeil)
    local age = now - c.flash
    if age >= VIE_COEUR then return end
    local k = age / VIE_COEUR
    local C = c.Cflash
    -- un peu vers l'oeil : le sol ne coupe pas le halo
    local dx, dy, dz = oeil.x - C.x, oeil.y - C.y, oeil.z - C.z
    local d = sqrt(dx * dx + dy * dy + dz * dz) + 1e-3
    local av = min(70, d * 0.4) / d
    vR:SetUnpacked(C.x + dx * av, C.y + dy * av, C.z + dz * av)
    -- a bout portant le halo s'efface : la victime et ses voisins gardent la vue
    local f = clamp((d - 60) / 240, 0.15, 1) * (1 - k) ^ 1.4 * min(1, 0.35 + age * 8)
    render.SetMaterial(matLueur)
    local s = 520 + 420 * Sortie(k * 2)
    COL_R.r, COL_R.g, COL_R.b, COL_R.a = 255, 160, 80, 120 * f
    render.DrawSprite(vR, s * 1.5, s * 1.5, COL_R)
    COL_R.r, COL_R.g, COL_R.b, COL_R.a = 255, 205, 130, 150 * f
    render.DrawSprite(vR, s, s, COL_R)
    COL_R.r, COL_R.g, COL_R.b, COL_R.a = 255, 238, 200, 150 * f * (1 - k)
    render.DrawSprite(vR, s * 0.5, s * 0.5, COL_R)
end

-- ── eclat simple : l'or se referme d'un coup sec (cible insaisissable) ────
local function EclatSimple(pos)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    local x, y, z = pos.x, pos.y, pos.z + 30
    for _ = 1, 90 do
        local ux, uy, uz = Dir()
        vP2:SetUnpacked(x + ux * 20, y + uy * 20, z + uz * 20)
        local v = Rand(180, 520)
        vV2:SetUnpacked(ux * v, uy * v, abs(uz) * v + 80)
        GrainMat(em, vP2, vV2, Rand(0.6, 1.3), Rand(2, 5), Rand(0.3, 0.95))
    end
    for _ = 1, 16 do
        local ux, uy, uz = Dir()
        vV2:SetUnpacked(ux * 260, uy * 260, abs(uz) * 200 + 60)
        Motte(em, pos, vV2, Rand(0.7, 1.2), Rand(8, 16), Rand(0.3, 0.7))
    end
    for _ = 1, 18 do
        local a = Rand(0, TAU)
        local v = Rand(200, 420)
        Bouffee(x + cos(a) * 20, y + sin(a) * 20, pos.z + 10, cos(a) * v, sin(a) * v, Rand(10, 60),
            Rand(0.8, 1.4), Rand(22, 36), Rand(80, 140), Rand(0.8, 1.0), 200, 2.2, 6)
    end
    em:Finish()
    OR.Son("cercueil_refus", pos)
    OR.Reveiller()
end


-- ════════════════════════════════════════════════════════════════════════
--  LES CROCHETS (cl_sakin_0_or.lua les pose et les retire)
-- ════════════════════════════════════════════════════════════════════════
local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }

OR.Module("cercueil", {
    maj = function(now, dt, ex, ey, ez)
        -- plusieurs a la fois : le plus proche garde tout, les autres se calculent une image sur deux
        local pres, dmin = nil, math.huge
        for _, c in pairs(CERC) do
            if c.d2 < dmin then pres, dmin = c, c.d2 end
        end
        for id, c in pairs(CERC) do
            c.second = c ~= pres
            c.dtDu = (c.dtDu or 0) + dt
            c.tour = not c.tour
            if not c.second or c.tour then
                local du = c.dtDu
                c.dtDu = 0
                if not MajCercueil(c, now, du, ex, ey, ez) then
                    CERC[id] = nil
                    FermerCercueil(c)
                end
            end
        end
        return MajJarres(dt) or next(CERC) ~= nil
    end,
    opaque = function()
        local oeil, av = EyePos(), EyeAngles():Forward()
        for _, c in pairs(CERC) do
            -- derriere le joueur : rien a dessiner (l'onde va jusqu'a 680 u)
            if c.proche and (c.C.x - oeil.x) * av.x + (c.C.y - oeil.y) * av.y + (c.C.z - oeil.z) * av.z > -760 then
                local det = OR.Detail(c.d2)
                DessinerCercueil(c, c.second and max(2, det) or det)
            end
        end
    end,
    translucide = function(now, rgt, up)
        for _, c in pairs(CERC) do
            if c.flash and c.proche then DessinerRayons(c, now, rgt, up) end
        end
    end,
    lumiere = function(now, oeil)
        for _, c in pairs(CERC) do
            if c.flash and c.proche then DessinerCoeur(c, now, oeil) end
        end
    end,
    -- La chaleur doree du teaser tant que la prise dure, puis un eclair bref (0,22 s) a
    -- l'eclatement. Seulement de pres.
    ecran = function(now)
        if OR.Allege() then return end
        local chaud, eclair = 0, 0
        for _, c in pairs(CERC) do
            if c.d2 < 600 * 600 and c.verrou then
                local k = 0.5 * Lisse((now - c.ne - 0.85) / 1.0) * (1 - Lisse((c.d2 / (600 * 600) - 0.5) * 2))
                if c.eclat then k = k * (1 - Lisse((now - c.eclat - 0.8) / 1.5)) end
                chaud = max(chaud, k * c.fonte)
                if c.flash then eclair = max(eclair, 1 - (now - c.flash) / 0.22) end
            end
        end
        if chaud <= 0.01 and eclair <= 0 then return end
        CM["$pp_colour_addr"] = 0.012 * chaud + 0.04 * eclair
        CM["$pp_colour_addg"] = 0.007 * chaud + 0.028 * eclair
        CM["$pp_colour_addb"] = 0.01 * eclair
        CM["$pp_colour_brightness"] = 0.03 * eclair
        CM["$pp_colour_contrast"] = 1 + 0.04 * chaud + 0.05 * eclair
        CM["$pp_colour_colour"] = 1
        DrawColorModify(CM)
        -- le halo du teaser : seulement pendant la prise, et de pres
        local halo = 0.7 * chaud * (1 - max(0, eclair))       -- pas de halo sur l'eclair : l'ecran deviendrait blanc
        if halo > 0.03 then DrawBloom(0.8, halo, 8, 8, 1, 1, 1, 0.9, 0.6) end
    end,
})

-- ════════════════════════════════════════════════════════════════════════
--  EVENEMENTS DU SERVEUR (sakin_trap.lua)
-- ════════════════════════════════════════════════════════════════════════
local function Loin(p) return p:DistToSqr(EyePos()) > DIST_MAX2 end

--- Vrai si un cercueil eclate en ce moment ici : c'est alors la Dette du Roi (cl_sakin_9_combo.lua).
function SAKIN_CERCUEIL_ECLATE(pos)
    for _, c in pairs(CERC) do
        if c.eclat and not c.doux and abs(CurTime() - c.eclat) < 0.5 and c.C:DistToSqr(pos) < 400 * 400 then return true end
    end
    return false
end

net.Receive("Ark_Sakin_Cercueil", function()
    local ev, id = net.ReadUInt(4), net.ReadUInt(12)
    local c = CERC[id]
    if ev == 1 then                                         -- lancer
        local lanc = net.ReadEntity()
        local Ap, dir, t0 = net.ReadVector(), net.ReadVector(), net.ReadFloat()
        if Ap:DistToSqr(EyePos()) > (sqrt(DIST_MAX2) + 2600) ^ 2 then return end        -- sa main peut venir jusqu'ici
        if c then CERC[id] = nil FermerCercueil(c) end
        Lancer(id, lanc, Ap, dir, t0)
    elseif ev == 2 then                                     -- ou en est la main
        local p, now = net.ReadVector(), CurTime()
        if not c or c.saisi or c.rate then return end
        local ecart = now - c.pointA
        if c.point and ecart > 0.02 and ecart < 0.4 then
            c.VT:SetUnpacked((p.x - c.point.x) / ecart, (p.y - c.point.y) / ecart, (p.z - c.point.z) / ecart)
        end
        c.point, c.pointA = p, now
        c.Tc:Set(p)
    elseif ev == 3 then                                     -- rate
        if c and not c.saisi then c.rate = c.rate or CurTime() end
    elseif ev == 4 then                                     -- prise
        local vict, pos, lev, fin = net.ReadEntity(), net.ReadVector(), net.ReadUInt(8), net.ReadFloat()
        local t0 = net.ReadFloat()
        local n = net.ReadUInt(3)
        for i = 1, n do
            local e, p, f = net.ReadEntity(), net.ReadVector(), net.ReadFloat()
            if c and not c.cotes[i] then c.cotes[i] = NouveauCote(c, e, p, f, i) end
        end
        if not c then return end
        c.verrou, c.saisi, c.rate, c.fonte = true, true, nil, 1
        c.vict, c.lev, c.fin, c.ne = vict, lev, fin, t0         -- la suite se compte depuis le contact
        c.Tc:Set(pos)
    elseif ev == 5 then                                     -- ecrasement
        local tS = net.ReadFloat()
        if c and not c.eclat then c.serre0, c.eclat = tS, tS + T.serre end
    elseif ev == 9 then                                     -- Tombeau du Roi
        local t0, haut, enfoui = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        if c and not c.eclat then
            c.tomb = { t0 = t0, haut = haut, enfoui = enfoui, sol = enfoui > 0 and c.T.z or haut }
            for i = 1, #c.cotes do c.cotes[i].fin = min(c.cotes[i].fin, CurTime()) end
        end
    elseif ev == 6 then                                     -- la prise se defait
        if c then Defaire(c, CurTime()) end
    elseif ev == 7 then                                     -- l'or claque sur ce qu'il ne peut pas tenir
        local p = net.ReadVector()
        if not Loin(p) then EclatSimple(p) end
    elseif ev == 8 then                                     -- l'or couvre ceux que l'eclat a touches
        for _ = 1, net.ReadUInt(4) do
            local e = net.ReadEntity()
            if IsValid(e) and e:IsPlayer() and not Loin(e:GetPos()) then OR.Dorer(e) end
        end
    end
end)

