-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_8_nuage.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN, rang E : Nuage de Sable (rendu). Meme or que le reste du kit (cl_sakin_0_or.lua).
--
--   Formation : le sol s'ensable, l'or en monte en vrille et se rassemble sous les pieds.
--   Vol       : des bouffees de toutes tailles, chacune enroulee sur elle-meme et cernee d'encre ; il roule, penche dans les virages,
--               etire une queue de bouffees de plus en plus petites et une trainee doree. Le sable coule de son bord en filets.
--   Descente  : elle se defait, son sable tombe.
--
-- Le serveur ne dit rien de plus que l'entite jutsu_sakin_cloud : le client suit le joueur qui la porte.

if not CLIENT then return end

local OR = SAKIN_OR
if not OR then return end
local Lisse, Sortie, Acc, GrainMat, Motte, Bouffee, Une = OR.Lisse, OR.Sortie, OR.Acc, OR.GrainMat, OR.Motte, OR.BouffeeDoree, OR.Une
local sin, cos, floor, min, max, abs, sqrt, rad = math.sin, math.cos, math.floor, math.min, math.max, math.abs, math.sqrt, math.rad
local Rand = math.Rand
local TAU = math.pi * 2

local A, B, HT, HB = 82, 68, 24, 32         -- demi-longueur, demi-largeur, dessus, dessous (u)
local FORME, DEFAIT = 0.7, 0.9              -- temps de formation et de fin (s)
local MAILLES_MAX = 4                       -- au-dela, les nuages les plus loin ne sont que poussiere
local BAS = -1e9

SAKIN_NUAGE = SAKIN_NUAGE or {}
local NUAGES = {}                           -- [entite] = nuage
local pT, vT = Vector(), Vector()

-- ── les formes fixes : le jeu n'a rien a recalculer, il ne fait que les tourner ─────────────────
-- Une bouffee : une boule qui s'enroule en coquille autour de l'axe (dx, dy, dz), son ourlet passant par-dessus le tour d'avant.
local TOURS = 6.4
local function Boule(O, cx, cy, cz, r, dx, dy, dz, s, ton)
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    dx, dy, dz = dx / l, dy / l, dz / l
    local e = sqrt(dx * dx + dy * dy) + 1e-6
    local ux, uy = -dy / e, dx / e                                      -- u couche, v dresse
    local vx, vy, vz = -dz * uy, dz * ux, dx * uy - dy * ux
    local phase = cx * 0.05 + cy * 0.03
    local function Pose(p, q, ray)
        local cp, sp = cos(p) * ray, sin(p) * ray
        local cq, sq = cos(q) * sp, sin(q) * sp
        return cx + dx * cp + ux * cq + vx * sq, cy + dy * cp + uy * cq + vy * sq, cz + (dz * cp + vz * sq) * 0.92
    end
    local function Rayon(p, q)
        local tour = ((s * q + p * TOURS + phase) / TAU) % 1
        local ourlet = tour < 0.72 and tour / 0.72 or (1 - tour) / 0.28          -- monte doucement, retombe vite
        return r * (1 + 0.15 * min(1, p / 0.5) * min(1, max(0, (2.2 - p) / 0.7)) * (Lisse(ourlet) - 0.5))
    end
    O.Drap(16, 24, function(a, w)
        local p, q = 0.02 + a * (math.pi - 0.04), -w * TAU
        return Pose(p, q, Rayon(p, q))
    end, 1, 0, ton)
    -- l'enroulement, trace a l'encre sur la crete de l'ourlet (au creux, les facettes de la boule le cachaient) ; il s'affine vers le coeur
    if r < 14 then return end
    O.Drap(26, 3, function(a, w)
        local p = 0.13 + 1.34 * a
        local q = s * (-0.24 * TAU - p * TOURS - phase)
        local g, m = r * 0.034 * (0.3 + min(1, 3 * a) * min(1, (1 - a) * 4)), w * TAU
        return Pose(p + sin(m) * g / r, q, Rayon(p, q) + 0.8 + cos(m) * g)
    end, 1, 0, 0.03)
end

local MORCEAUX
local GRAND = OR.Forme and OR.Forme("nuage", function()
    local O = SAKIN_PYRAMIDE and SAKIN_PYRAMIDE.Outils
    if not O then return end
    local m = {}
    -- la couronne, dans un repere rond (aplati au dessin) : jamais deux voisines de meme taille
    m.haut = O.Morceau(function()
        for i, v in ipairs({ { 0.0, 31, 0 }, { 0.55, 22, -7 }, { 1.05, 29, 4 }, { 1.62, 20, -5 }, { 2.15, 27, 3 }, { 2.75, 33, -2 }, { 3.35, 21, 6 }, { 3.85, 29, -3 }, { 4.42, 19, 3 }, { 4.95, 30, 1 }, { 5.6, 23, -6 } }) do
            local a, ec = v[1], 84 - v[2] * 0.95
            Boule(O, cos(a) * ec, sin(a) * ec, v[3], v[2], cos(a), sin(a), 0.35, i % 2 == 0 and 1 or -1, 0.76)
        end
    end, 0.34)
    -- le ventre, plus sombre, et le dessus plat qui porte
    m.bas = O.Morceau(function()
        for i, v in ipairs({ { 0.4, 21, 44 }, { 1.6, 26, 36 }, { 2.9, 19, 48 }, { 4.0, 24, 38 }, { 5.3, 20, 46 } }) do
            Boule(O, cos(v[1]) * v[3], sin(v[1]) * v[3], -17, v[2], cos(v[1]), sin(v[1]), -0.5, i % 2 == 0 and 1 or -1, 0.6)
        end
        O.Drap(10, 24, function(a, w)
            local p, q = 0.02 + a * (math.pi - 0.04), -w * TAU
            return sin(p) * cos(q) * 62, sin(p) * sin(q) * 62, cos(p) * (p < 1.57 and HT * 0.82 or HB * 0.7)
        end, 1, 0, 0.76)
    end, 0.24)
    -- la queue : elle s'amenuise et remonte un peu
    m.queue = O.Morceau(function()
        for i, v in ipairs({ { -76, 16, -4, 24 }, { -84, -18, -6, 21 }, { -100, 4, 0, 20 }, { -116, -9, -5, 15 }, { -127, 8, -1, 13 }, { -140, -2, 0, 11 }, { -151, 4, 3, 8 }, { -161, 0, 5, 6 }, { -169, 2, 8, 4 } }) do
            Boule(O, v[1], v[2], v[3], v[4], -0.5, v[2] >= 0 and 1 or -1, 0.3, i % 2 == 0 and 1 or -1, 0.74)
        end
    end, 0.34)
    MORCEAUX = m
end)
local function Morceaux()
    if not MORCEAUX and GRAND then OR.Finir(GRAND) end
    return MORCEAUX
end

local function Fermer(e, n)
    NUAGES[e] = nil
    OR.RendreNappe(n.nappe)
    if n.em then n.em:Finish() end
end

--- L'entite est la : son nuage se forme (sans effet s'il existe deja).
function SAKIN_NUAGE.Suivre(e)
    if NUAGES[e] then return end
    local ply = e:GetOwner()
    -- hors de vue : Maj le retirerait aussitot, et il serait refait (traces, emetteur) a l'image suivante
    if not IsValid(ply) or ply:IsDormant() then return end
    local p = ply:GetPos()
    -- forme il y a longtemps (on arrive, ou il revient dans notre vue) : il est deja la
    local debut = CurTime()
    if CurTime() - e:GetCreationTime() > 0.2 then debut = debut - FORME end
    NUAGES[e] = { ply = ply, t0 = debut, x = p.x, y = p.y, z = p.z, vx = 0, vy = 0, vz = 0, yaw = ply:EyeAngles().y, roulis = 0, tangage = 0,
        roule = Rand(0, 50), acc = {}, faits = {}, d2 = 0, f = 0,
        nappe = ply:OnGround() and OR.NappeDoree(p, 150, 20, 5) or nil, em = ParticleEmitter(p, false) }
    OR.Reveiller()
end

--- L'entite s'en va : il se defait la ou il est.
function SAKIN_NUAGE.Finir(e)
    local n = NUAGES[e]
    if n and not n.fin then n.fin = CurTime() end
end

local function Suivre(n, dt)
    local ply = n.ply
    if n.fin or not IsValid(ply) then
        n.vx, n.vy, n.vz = n.vx * max(0, 1 - 3 * dt), n.vy * max(0, 1 - 3 * dt), n.vz * max(0, 1 - 3 * dt) - 40 * dt
        n.x, n.y, n.z = n.x + n.vx * dt, n.y + n.vy * dt, n.z + n.vz * dt
        return
    end
    local p = ply:GetPos()
    if dt > 0 then
        local vx, vy, vz = (p.x - n.x) / dt, (p.y - n.y) / dt, (p.z - n.z) / dt
        if vx * vx + vy * vy + vz * vz > 2500 * 2500 then vx, vy, vz = 0, 0, 0 end          -- teleporte : pas de trainee
        local q = min(1, 8 * dt)
        n.vx, n.vy, n.vz = n.vx + (vx - n.vx) * q, n.vy + (vy - n.vy) * q, n.vz + (vz - n.vz) * q
    end
    n.x, n.y, n.z = p.x, p.y, p.z
    local vit = sqrt(n.vx * n.vx + n.vy * n.vy)
    -- il se tourne vers la ou il va ; arrete, vers la ou son porteur regarde
    local but = vit > 60 and math.deg(math.atan2(n.vy, n.vx)) or ply:EyeAngles().y
    local ecart = (but - n.yaw + 180) % 360 - 180
    n.yaw = n.yaw + ecart * min(1, 5 * dt)
    n.roulis = n.roulis + (max(-24, min(24, -ecart * 0.5)) * min(1, vit / 400) - n.roulis) * min(1, 4 * dt)
    n.tangage = n.tangage + (max(-16, min(16, -n.vz * 0.03)) - n.tangage) * min(1, 4 * dt)
end

local function Maj(e, n, now, dt, ex, ey, ez)
    if not n.fin and (not IsValid(e) or not IsValid(n.ply) or not n.ply:Alive()) then n.fin = now end
    if n.fin and now - n.fin > DEFAIT + 0.8 then return false end
    -- loin du regard, le serveur ne nous dit plus rien de lui : on le retire, il reviendra avec son porteur
    if not n.fin and n.ply:IsDormant() then return false end
    Suivre(n, dt)
    n.d2 = (n.x - ex) ^ 2 + (n.y - ey) ^ 2 + (n.z - ez) ^ 2
    -- qui se rend invisible ne doit pas etre trahi par son nuage
    n.vu = n.d2 < OR.DIST_MAX2 * 1.5 and not (IsValid(n.ply) and n.ply ~= LocalPlayer() and ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(n.ply))
    n.maille = false
    if not n.vu then return true end
    local t = now - n.t0
    n.casse = n.fin and Lisse((now - n.fin) / DEFAIT) or 0
    n.f = Sortie(t / FORME) * (n.fin and max(0, 1 - n.casse) ^ 0.4 or 1)
    n.cz = n.z - HT * 0.8 * n.f + 1.5 * sin(now * 1.9 + n.roule * 0.1)
    local vit = sqrt(n.vx * n.vx + n.vy * n.vy + n.vz * n.vz)
    n.roule = n.roule + dt * (0.9 + min(2.6, vit / 260))
    if n.nappe then
        if t > 2.6 then OR.RendreNappe(n.nappe) n.nappe = nil
        else OR.MajNappe(n.nappe, 150 * Sortie(t / 0.6), 1 - Lisse((t - 1.2) / 1.4)) end
    end

    pT:SetUnpacked(n.x, n.y, n.cz)
    if Une(n, "s0") and t < 0.3 then OR.Son("main_sort", pT) end
    if n.fin and Une(n, "s1") then OR.Son("main_tombe", pT) end

    local dens = n.d2 < 900 * 900 and 1 or (n.d2 < 1700 * 1700 and 0.5 or 0.25)
    local ca, sa = cos(rad(n.yaw)), sin(rad(n.yaw))
    OR.SolPoussiere(BAS)
    if t < FORME then
        -- l'or monte en vrille autour des pieds
        for _ = 1, Acc(n, "m", 190 * dens, dt) do
            local a, r = Rand(0, TAU), Rand(50, 105)
            pT:SetUnpacked(n.x + cos(a) * r, n.y + sin(a) * r, n.z - Rand(24, 46))
            vT:SetUnpacked(-sin(a) * 190 - cos(a) * 80, cos(a) * 190 - sin(a) * 80, Rand(110, 210))
            GrainMat(n.em, pT, vT, Rand(0.35, 0.6), Rand(1.8, 4.2), Rand(0.45, 1), -160)
        end
    end
    if n.fin then
        if n.casse < 1 then
            for _ = 1, Acc(n, "d", 60 * dens, dt) do
                local a, r = Rand(0, TAU), Rand(10, 80)
                Bouffee(n.x + cos(a) * r, n.y + sin(a) * r, n.cz + Rand(-14, 12), cos(a) * Rand(40, 130), sin(a) * Rand(40, 130), Rand(-50, 30), Rand(0.7, 1.3), Rand(18, 30), Rand(60, 100), Rand(0.95, 1.1), Rand(120, 175), 1.8, -10)
            end
            for _ = 1, Acc(n, "c", 220 * dens, dt) do
                local a, r = Rand(0, TAU), Rand(0, 84)
                pT:SetUnpacked(n.x + cos(a) * r, n.y + sin(a) * r, n.cz + Rand(-16, 10))
                vT:SetUnpacked(n.vx * 0.3 + Rand(-40, 40), n.vy * 0.3 + Rand(-40, 40), Rand(-70, 30))
                GrainMat(n.em, pT, vT, Rand(0.7, 1.3), Rand(1.8, 4.6), Rand(0.4, 0.95))
            end
        end
        return true
    end
    -- les volutes du bord, et la trainee : plus il va vite, plus elle est longue
    for _ = 1, Acc(n, "b", (16 + min(26, vit * 0.05)) * dens, dt) do
        local a = vit > 80 and math.pi + Rand(-1.25, 1.25) or Rand(0, TAU)
        local x, y = cos(a) * A * Rand(0.72, 1), sin(a) * B * Rand(0.72, 1)
        OR.BouffeeOr(n.x + ca * x - sa * y, n.y + sa * x + ca * y, n.cz + Rand(-15, 5), n.vx * 0.35 + Rand(-16, 16), n.vy * 0.35 + Rand(-16, 16), n.vz * 0.3 + Rand(-14, 6),
            Rand(0.6, 1.1) + min(0.5, vit * 0.0006), Rand(11, 17), Rand(28, 48), Rand(120, 175), 1.5, 4)
    end
    -- le sable qui tombe du bord, au bout des filets
    for _ = 1, Acc(n, "g", (80 + min(60, vit * 0.1)) * dens, dt) do
        local a, r = floor(Rand(0, 9)) / 9 * TAU + Rand(-0.09, 0.09), Rand(0.74, 0.98)
        local x, y = cos(a) * A * r, sin(a) * B * r
        pT:SetUnpacked(n.x + ca * x - sa * y, n.y + sa * x + ca * y, n.cz - Rand(18, 52))
        vT:SetUnpacked(n.vx * 0.55 + Rand(-8, 8), n.vy * 0.55 + Rand(-8, 8), min(0, n.vz) - Rand(10, 60))
        if math.random() < 0.07 then Motte(n.em, pT, vT, Rand(0.5, 0.9), Rand(3, 7), Rand(0.4, 0.85))
        else GrainMat(n.em, pT, vT, Rand(0.6, 1.1), Rand(1.5, 3.8), Rand(0.4, 1)) end
    end
    if n.em then pT:SetUnpacked(n.x, n.y, n.z) n.em:SetPos(pT) end
    return true
end

-- Les morceaux fixes, une matiere a la fois.
local MAT, ANG, ECH = Matrix(), Angle(), Vector()
local PASSES = { "rampe", "grain", "plaques2", "contour" }
local function Piece(n, m, tour, ex, dz)
    local e = n.f * (1 + 0.35 * n.casse)
    MAT:Identity()
    pT:SetUnpacked(n.x, n.y, n.cz) MAT:Translate(pT)
    ANG:SetUnpacked(n.tangage, n.yaw, n.roulis) MAT:Rotate(ANG)
    ECH:SetUnpacked(ex * e, e * (tour and B / A or 1), n.f * (1 - 0.8 * n.casse)) MAT:Scale(ECH)
    if dz ~= 0 then pT:SetUnpacked(0, 0, dz) MAT:Translate(pT) end
    if tour then ANG:SetUnpacked(0, tour, 0) MAT:Rotate(ANG) end
    cam.PushModelMatrix(MAT) m:Draw() cam.PopModelMatrix()
end
local function DessinerMorceaux(n, det)
    local m = Morceaux()
    if not m then return end
    local r, vit = n.roule, min(1, sqrt(n.vx * n.vx + n.vy * n.vy) / 500)
    for p = 1, 4 do
        local cle = PASSES[p]
        local mat = cle == "contour" and OR.matContour or p == 1 and OR.M.orFixe or OR.M[cle]
        if mat and (p == 1 or det == 1 or p == 4 and det == 2) then
            render.SetMaterial(mat)
            if p == 4 then render.CullMode(MATERIAL_CULLMODE_CW) end
            if p == 3 then cle = "grain" end
            Piece(n, m.haut[cle], r * 7, 1, 1.5 * sin(r * 0.9))
            Piece(n, m.bas[cle], -r * 5, 1, 0)
            Piece(n, m.queue[cle], nil, 0.72 + 0.5 * vit, 2 * sin(r * 0.7))
            if p == 4 then render.CullMode(MATERIAL_CULLMODE_CCW) end
        end
    end
end

-- Le sable qui file du bord : un rideau de filets, couches par la vitesse.
local FILETS, FIL, OR_FIL = 36, 5, Color(255, 255, 255)
local function Filets(n, now)
    local fr, fg, fb = OR.CouleurFilet()
    local ca, sa = cos(rad(n.yaw)), sin(rad(n.yaw))
    for i = 1, FILETS do
        -- par gerbes de quatre, fins comme du sable
        local a = math.ceil(i / 4) / FILETS * 4 * TAU + n.roule * 0.12 + 0.3 * sin(math.ceil(i / 4) * 5) + 0.05 * (i % 4)
        local x, y = cos(a) * A * 0.86, sin(a) * B * 0.86
        local bat = 0.55 + 0.45 * sin(now * 1.7 + i * 2.4)
        local l, w = (34 + 30 * abs(sin(i * 2.3))) * n.f * (0.6 + 0.4 * bat), 0.8 + 1.5 * abs(sin(i * 1.3))
        local bx, by = n.x + ca * x - sa * y, n.y + sa * x + ca * y
        local bz = n.cz - 12 - 5 * sin(i * 3) - math.tan(rad(n.tangage)) * x + math.tan(rad(n.roulis)) * y
        render.StartBeam(FIL)
        for k = 0, FIL - 1 do
            local s = k / (FIL - 1)
            pT:SetUnpacked(bx - n.vx * 0.07 * s * s, by - n.vy * 0.07 * s * s, bz - l * s)
            local f = 1 - 0.22 * (i % 3 == 0 and 1 or 0)
            OR_FIL:SetUnpacked(fr * (1 - 0.18 * s) * f, fg * (1 - 0.23 * s) * f, fb * (1 - 0.32 * s) * f, 235 * (1 - s) * (1 - n.casse) * (0.5 + 0.5 * bat))
            render.AddBeam(pT, w * (1 - 0.55 * s), 0.5, OR_FIL)
        end
        render.EndBeam()
    end
end

local ORDRE = {}
local function PlusPres(a, b) return a.d2 < b.d2 end

OR.Module("nuage", {
    maj = function(now, dt, ex, ey, ez)
        local c = 0
        for e, n in pairs(NUAGES) do
            if not Maj(e, n, now, dt, ex, ey, ez) then Fermer(e, n)
            elseif n.vu and n.f > 0.03 and n.casse < 0.97 then c = c + 1 ORDRE[c] = n end
        end
        for i = c + 1, #ORDRE do ORDRE[i] = nil end
        if c > MAILLES_MAX then table.sort(ORDRE, PlusPres) end
        for i = 1, min(c, MAILLES_MAX) do ORDRE[i].maille = true end
        return next(NUAGES) ~= nil
    end,
    opaque = function()
        for _, n in pairs(NUAGES) do
            if n.vu then
                if n.nappe then OR.DessinerNappe(n.nappe) end
                if n.maille then
                    -- fissures et grain restent lisibles plus loin que sur les grandes formes : c'est une petite masse
                    DessinerMorceaux(n, n.d2 < 1300 * 1300 and 1 or OR.Detail(n.d2))
                end
            end
        end
    end,
    translucide = function(now)
        local pret
        for _, n in pairs(NUAGES) do
            if n.maille and n.vu and n.d2 < 1300 * 1300 then
                if not pret then pret = true render.SetMaterial(OR.matTrait) end
                Filets(n, now)
            end
        end
    end,
})

