-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_shoton_tempete/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- SHŌTON : TEMPÊTE DE CRISTAL, rendu. Au sol : un voile sombre et une lumiere violette, quatre bras de lumiere en
-- spirale qui tournent vers le centre, une couronne d'eclats de cristal qui sortent de terre au bord et un bouquet de
-- cristal qui tourne au coeur. Des eclats suivent la spirale jusqu'au coeur (l'aspiration se voit). Il pleut des
-- eclats sur toute la zone ; ceux qu'envoie le serveur tombent sur les corps touches. A la fin, eclair, onde au sol,
-- et tous les cristaux volent vers l'exterieur.
-- Les cristaux sont dessines ici (prismes a facettes claires et sombres, comme les icones Shoton) : aucun modele a
-- charger, un seul maillage par image pour tous.
include("shared.lua")

local SON_VENT = "slayn/arkaia/arkaia_futon/cyclone_eye.wav"   -- boucle (point smpl)
local FX_VENT = "arkaia_wind_vortex_shoton_2"

local MAT_LUEUR = CreateMaterial("ArkShotonTempete_Lueur", "UnlitGeneric", {
    ["$basetexture"] = "sprites/light_glow02", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1",
})
local MAT_CRISTAL = CreateMaterial("ArkShotonTempete_Cristal", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$nocull"] = "1",
})
local MAT_VOILE = CreateMaterial("ArkShotonTempete_Voile", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1",
})

local sin, cos, min, max, Clamp, floor, sqrt, rad, abs = math.sin, math.cos, math.min, math.max, math.Clamp,
    math.floor, math.sqrt, math.rad, math.abs
local PI = math.pi
local CurTime, FrameNumber, IsValid = CurTime, FrameNumber, IsValid

local VIOLET, ROSE, BLANC = Color(170, 70, 255), Color(255, 150, 255), Color(255, 235, 255)
local cTmp = Color(255, 255, 255)
local HAUT = Vector(0, 0, 1)

local NB_COURONNE, NB_SPIRALE, NB_COEUR = 11, 12, 5
local GRAVITE = 900

-- ── LES ECLATS DE CRISTAL ───────────────────────────────────────────────────
-- Un eclat = un prisme a six pans, pointe longue devant, queue courte derriere, anneau irregulier (rayon, avance).
local ANNEAU = { { 1.0, 0.0 }, { 0.78, 0.05 }, { 1.08, -0.03 }, { 0.86, 0.04 }, { 1.0, -0.05 }, { 0.74, 0.02 } }
local POINTE, QUEUE = 0.68, 0.32
-- lumiere fixe du monde, plutot du haut : facettes claires dessus, sombres dessous
local LX, LY, LZ = 0.34, 0.22, 0.91
local SR, SG, SB = 86, 8, 78            -- facette dans l'ombre
local CR, CG, CB = 255, 182, 240        -- facette dans la lumiere

local eclats, nEclats = {}, 0
-- p : centre de l'anneau ; d : axe (normalise ici) ; roulis en radians ; L : longueur ; w : demi-largeur
local function Eclat(px, py, pz, dx, dy, dz, roulis, L, w)
    if L < 0.5 then return end
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    if l < 1e-4 then return end
    nEclats = nEclats + 1
    local e = eclats[nEclats]
    if not e then e = {} eclats[nEclats] = e end
    e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9] = px, py, pz, dx / l, dy / l, dz / l, roulis, L, w
end

local ring = {}
for i = 1, 6 do ring[i] = Vector() end
local vT, vQ = Vector(), Vector()
local function Facette(a, b, c, sombre)
    -- normale de la face (b - a) x (c - a), eclairage fixe, un pan sur deux un peu plus sombre (aspect taille)
    local ux, uy, uz = b.x - a.x, b.y - a.y, b.z - a.z
    local vx, vy, vz = c.x - a.x, c.y - a.y, c.z - a.z
    local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
    local nl = sqrt(nx * nx + ny * ny + nz * nz)
    local k = 0.35
    if nl > 1e-6 then k = 0.3 + 0.7 * abs(nx * LX + ny * LY + nz * LZ) / nl end
    if sombre then k = k * 0.78 end
    local r, g, bl = SR + (CR - SR) * k, SG + (CG - SG) * k, SB + (CB - SB) * k
    r, g, bl = Clamp(floor(r), 0, 255), Clamp(floor(g), 0, 255), Clamp(floor(bl), 0, 255)
    mesh.Position(a) mesh.Color(r, g, bl, 255) mesh.AdvanceVertex()
    mesh.Position(b) mesh.Color(r, g, bl, 255) mesh.AdvanceVertex()
    mesh.Position(c) mesh.Color(r, g, bl, 255) mesh.AdvanceVertex()
end

local function DessinerEclats()
    if nEclats == 0 then return end
    render.SetMaterial(MAT_CRISTAL)
    mesh.Begin(MATERIAL_TRIANGLES, nEclats * 12)
    for n = 1, nEclats do
        local e = eclats[n]
        local px, py, pz, dx, dy, dz, ro, L, w = e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9]
        -- une base perpendiculaire a l'axe, tournee du roulis
        local ux, uy, uz = 0, 0, 1
        if abs(dz) > 0.9 then ux, uy, uz = 1, 0, 0 end
        local ax, ay, az = uy * dz - uz * dy, uz * dx - ux * dz, ux * dy - uy * dx
        local al = sqrt(ax * ax + ay * ay + az * az)
        ax, ay, az = ax / al, ay / al, az / al
        local bx, by, bz = dy * az - dz * ay, dz * ax - dx * az, dx * ay - dy * ax
        local cr, sr = cos(ro), sin(ro)
        ax, ay, az, bx, by, bz = ax * cr + bx * sr, ay * cr + by * sr, az * cr + bz * sr,
            bx * cr - ax * sr, by * cr - ay * sr, bz * cr - az * sr
        for i = 1, 6 do
            local th = (i - 1) * PI / 3
            local rr, av = ANNEAU[i][1] * w, ANNEAU[i][2] * L
            local ct, st = cos(th) * rr, sin(th) * rr
            local v = ring[i]
            v.x = px + dx * av + ax * ct + bx * st
            v.y = py + dy * av + ay * ct + by * st
            v.z = pz + dz * av + az * ct + bz * st
        end
        vT.x, vT.y, vT.z = px + dx * L * POINTE, py + dy * L * POINTE, pz + dz * L * POINTE
        vQ.x, vQ.y, vQ.z = px - dx * L * QUEUE, py - dy * L * QUEUE, pz - dz * L * QUEUE
        for i = 1, 6 do
            local a, b = ring[i], ring[i % 6 + 1]
            Facette(a, b, vT, i % 2 == 0)
            Facette(b, a, vQ, i % 2 == 1)
        end
    end
    mesh.End()
    nEclats = 0
end

-- ── VORTEX ──────────────────────────────────────────────────────────────────

function ENT:Initialize()
    self.Couronne, self.Spirale, self.Coeur = {}, {}, {}
    self.Gouttes = {}         -- eclats en chute ou plantes
    self.Debris = {}          -- explosion
    self.Flashs = {}
    self.ProchaineAiguille, self.ProchainVent, self.Calcule = 0, 0, -1
    ARK_SHOTON_TEMPETES[self] = true
    for i = 1, NB_COURONNE do
        local L = math.Rand(62, 112)
        self.Couronne[i] = { a = (i - 1) / NB_COURONNE * PI * 2 + math.Rand(-0.15, 0.15), L = L, w = L * math.Rand(0.17, 0.23),
            pente = rad(math.Rand(16, 30)), roulis = math.Rand(0, PI * 2), retard = math.Rand(0, 0.35) }
    end
    for i = 1, NB_SPIRALE do
        local L = math.Rand(18, 34)
        self.Spirale[i] = { p = (i - 1) / NB_SPIRALE, a0 = math.Rand(0, PI * 2), L = L, w = L * 0.24, tour = math.Rand(-6, 6) }
    end
    for i = 1, NB_COEUR do
        self.Coeur[i] = { a = (i - 1) / (NB_COEUR - 1) * PI * 2, pente = (i == 1) and 0 or rad(32),
            L = (i == 1) and 78 or 52, w = (i == 1) and 17 or 12 }
    end
end

-- un eclat qui tombe : libre (pluie sur la zone, plante ensuite) ou vise (sur un corps touche, il eclate)
local function Lacher(self, x, y, z, vise, now)
    if #self.Gouttes >= 28 then return end
    local h = vise and math.Rand(150, 190) or math.Rand(280, 380)
    local L = vise and math.Rand(34, 46) or math.Rand(24, 40)
    self.Gouttes[#self.Gouttes + 1] = { x = x, y = y, z = z, h = h, t0 = now, chute = h / 1400, vise = vise,
        dx = math.Rand(-0.18, 0.18), dy = math.Rand(-0.18, 0.18), L = L, w = L * 0.2, roulis = math.Rand(0, PI * 2), eclat = false }
end

net.Receive("ArkShotonTempete_Impacts", function()
    local v = net.ReadEntity()
    local n = net.ReadUInt(5)
    local now = CurTime()
    for _ = 1, n do
        local p = net.ReadVector()
        if IsValid(v) and v.Gouttes then Lacher(v, p.x, p.y, p.z, true, now) end
    end
end)

-- l'explosion : tous les cristaux en place deviennent des debris qui volent vers l'exterieur
function ENT:Eclater(now)
    self.Eclate = now
    local c = self:GetPos()
    local function Debris(x, y, z, L, w, force)
        local dx, dy = x - c.x, y - c.y
        local d = sqrt(dx * dx + dy * dy)
        if d < 1 then local a = math.Rand(0, PI * 2) dx, dy, d = cos(a), sin(a), 1 end
        dx, dy = dx / d, dy / d
        local f = force * math.Rand(0.8, 1.2)
        self.Debris[#self.Debris + 1] = { x = x, y = y, z = z, vx = dx * f, vy = dy * f, vz = math.Rand(260, 520),
            L = L, w = w, tour = math.Rand(-12, 12), roulis = math.Rand(0, PI * 2) }
    end
    for _, o in ipairs(self.Couronne) do
        if o.x then Debris(o.x, o.y, o.z + 20, o.L, o.w, 520) end
    end
    for _, o in ipairs(self.Coeur) do Debris(c.x + math.Rand(-8, 8), c.y + math.Rand(-8, 8), c.z + 40, o.L * 0.8, o.w, 380) end
    for _, o in ipairs(self.Spirale) do
        if o.x then Debris(o.x, o.y, o.z, o.L, o.w, 600) end
    end
    -- une gerbe d'eclats neufs jaillit du coeur
    for _ = 1, 16 do
        local L = math.Rand(20, 40)
        Debris(c.x + math.Rand(-30, 30), c.y + math.Rand(-30, 30), c.z + 30, L, L * 0.22, 700)
    end
    self.Gouttes = {}
end

function ENT:Simuler(now, dt)
    local c = self:GetPos()
    local debut, fin, R = self:GetDebut(), self:GetFin(), self:GetRayon()
    if R <= 0 or debut <= 0 then return end
    local actif = now < fin

    if actif then
        -- le vent qui tourne : un souffle de particules (45 au plus) toutes les 0,7 s
        if now >= self.ProchainVent then
            self.ProchainVent = now + 0.7
            ParticleEffect(FX_VENT, c + HAUT * 4, angle_zero)
        end
        -- la pluie libre : environ 7 eclats par seconde, repartis sur le disque
        if now >= self.ProchaineAiguille then
            self.ProchaineAiguille = now + math.Rand(0.09, 0.2)
            local a, r = math.Rand(0, PI * 2), sqrt(math.Rand(0, 1)) * R * 0.95
            Lacher(self, c.x + cos(a) * r, c.y + sin(a) * r, c.z, false, now)
        end
    elseif not self.Eclate then
        self:Eclater(now)
    end

    -- les eclats qui tombent : le point (x, y, z) est celui de la pointe a l'arrivee
    for i = #self.Gouttes, 1, -1 do
        local g = self.Gouttes[i]
        local k = (now - g.t0) / g.chute
        if k < 1 then
            local h = g.h * (1 - k)
            g.cx, g.cy, g.cz = g.x - g.dx * h, g.y - g.dy * h, g.z + h
        elseif not g.eclat then
            g.eclat = now
            g.cx, g.cy, g.cz = g.x, g.y, g.z
            self.Flashs[#self.Flashs + 1] = { x = g.x, y = g.y, z = g.z + 4, t0 = now, taille = g.vise and 70 or 34 }
        end
        -- vise : il eclate tout de suite ; libre : plante 0,5 s puis rentre en terre
        if g.eclat and now - g.eclat > (g.vise and 0.05 or 0.75) then table.remove(self.Gouttes, i) end
    end
    for _, d in ipairs(self.Debris) do
        d.vz = d.vz - GRAVITE * dt
        d.x, d.y, d.z = d.x + d.vx * dt, d.y + d.vy * dt, max(c.z - 10, d.z + d.vz * dt)
        d.roulis = d.roulis + d.tour * dt
    end
    for _, o in ipairs(self.Spirale) do
        if actif then
            o.p = o.p + dt * 0.32
            if o.p >= 1 then o.p, o.a0 = o.p - 1, math.Rand(0, PI * 2) end
        end
    end
    self.T = now - debut
end

-- trop loin pour etre vu en detail : rien (mesure une fois par image)
local function Loin(self)
    local img = FrameNumber()
    if self.LoinImg ~= img then
        self.LoinImg = img
        self.LoinVal = EyePos():DistToSqr(self:GetPos()) > 3500 * 3500
    end
    return self.LoinVal
end

-- ── RENDU OPAQUE : LES CRISTAUX ─────────────────────────────────────────────

function ENT:Draw()
    if Loin(self) then return end
    local now = CurTime()
    if self.Calcule ~= FrameNumber() then
        self.Calcule = FrameNumber()
        self:Simuler(now, min(FrameTime(), 0.1))
    end
    local c, R = self:GetPos(), self:GetRayon()
    local t = self.T or 0
    local ouvert = Clamp(t / 0.6, 0, 1)

    if not self.Eclate then
        -- la couronne : les eclats sortent de terre au bord, penches vers l'exterieur
        for _, o in ipairs(self.Couronne) do
            local k = Clamp((t - o.retard) / 0.45, 0, 1)
            local sortie = 1 - (1 - k) ^ 3
            local r = R - 4
            local ca, sa, cp, sp = cos(o.a), sin(o.a), cos(o.pente), sin(o.pente)
            o.x, o.y = c.x + ca * r, c.y + sa * r
            o.z = c.z + o.L * 0.12 - o.L * 0.85 * (1 - sortie)
            Eclat(o.x, o.y, o.z, ca * sp, sa * sp, cp, o.roulis, o.L, o.w)
        end
        -- le coeur : un bouquet qui tourne
        local tour = now * 0.8
        for i, o in ipairs(self.Coeur) do
            local a = o.a + tour
            local sp, cp = sin(o.pente), cos(o.pente)
            local L = o.L * ouvert
            Eclat(c.x + cos(a) * sp * L * 0.25, c.y + sin(a) * sp * L * 0.25, c.z + L * 0.2 + 5 * sin(now * 2 + i),
                cos(a) * sp, sin(a) * sp, cp, tour * 2 + i, L, o.w * ouvert)
        end
        -- les eclats aspires : sur la spirale, du bord au coeur, la pointe dans le sens du mouvement
        local base = now * 2.2
        for _, o in ipairs(self.Spirale) do
            local r = R * (1 - o.p) ^ 0.8 + 12
            local a = o.a0 + base + 3.4 * o.p
            o.x, o.y, o.z = c.x + cos(a) * r, c.y + sin(a) * r, c.z + 8 + o.p * 26 + sin(now * 5 + o.a0) * 4
            local ech = ouvert * (o.p < 0.92 and 1 or (1 - o.p) / 0.08)
            Eclat(o.x, o.y, o.z, -sin(a) * 0.8 - cos(a) * 0.5, cos(a) * 0.8 - sin(a) * 0.5, 0.25,
                now * o.tour, o.L * ech, o.w * ech)
        end
        -- la pluie : pointe en bas, dans le sens de la chute
        for _, g in ipairs(self.Gouttes) do
            if g.cx then
                local ech = 1
                if g.eclat then ech = g.vise and 0 or Clamp(1 - (now - g.eclat - 0.5) / 0.25, 0, 1) end
                if ech > 0.01 then
                    local L = g.L * ech
                    local enfonce = g.eclat and 10 or 0
                    -- la pointe en (cx, cy, cz) : le centre de l'anneau est en arriere de la pointe
                    local l = sqrt(g.dx * g.dx + g.dy * g.dy + 1)
                    local dx, dy, dz = g.dx / l, g.dy / l, -1 / l
                    Eclat(g.cx - dx * L * POINTE, g.cy - dy * L * POINTE, g.cz - enfonce - dz * L * POINTE,
                        dx, dy, dz, g.roulis, L, g.w * ech)
                end
            end
        end
    else
        local k = Clamp((now - self.Eclate) / 1.3, 0, 1)
        if k < 1 then
            local ech = 1 - k * k
            for _, d in ipairs(self.Debris) do
                Eclat(d.x, d.y, d.z, d.vx, d.vy, d.vz * 0.6, d.roulis, d.L * ech, d.w * ech)
            end
        end
    end
    DessinerEclats()
end

-- ── RENDU TRANSLUCIDE : LA LUMIERE ──────────────────────────────────────────

local p2, dlPos = Vector(), Vector()
local function Lueur(x, y, z, taille, col, alpha)
    p2.x, p2.y, p2.z = x, y, z
    cTmp.r, cTmp.g, cTmp.b, cTmp.a = col.r, col.g, col.b, Clamp(alpha, 0, 255)
    render.SetMaterial(MAT_LUEUR)
    render.DrawSprite(p2, taille, taille, cTmp)
end

local function Disque(c, taille, col, alpha, rot)
    cTmp.r, cTmp.g, cTmp.b, cTmp.a = col.r, col.g, col.b, Clamp(alpha, 0, 255)
    render.SetMaterial(MAT_LUEUR)
    p2.x, p2.y, p2.z = c.x, c.y, c.z + 2
    render.DrawQuadEasy(p2, HAUT, taille, taille, cTmp, rot or 0)
end

-- un voile sombre au sol sous la spirale : la lumiere violette se lit aussi en plein jour
local vA, vB = Vector(), Vector()
local function Voile(c, R, alpha)
    local a0 = Clamp(floor(alpha), 0, 255)
    vA.x, vA.y, vA.z = c.x, c.y, c.z + 1.5
    render.SetMaterial(MAT_VOILE)
    mesh.Begin(MATERIAL_TRIANGLES, 32)
    for i = 0, 31 do
        local a1, a2 = i / 32 * PI * 2, (i + 1) / 32 * PI * 2
        mesh.Position(vA) mesh.Color(40, 6, 70, a0) mesh.AdvanceVertex()
        vB.x, vB.y, vB.z = c.x + cos(a1) * R, c.y + sin(a1) * R, c.z + 1.5
        mesh.Position(vB) mesh.Color(40, 6, 70, 0) mesh.AdvanceVertex()
        vB.x, vB.y = c.x + cos(a2) * R, c.y + sin(a2) * R
        mesh.Position(vB) mesh.Color(40, 6, 70, 0) mesh.AdvanceVertex()
    end
    mesh.End()
end

-- les bras de la spirale : lumiere violette du bord vers le coeur, qui tourne
local function Spirale(c, R, base, alpha)
    render.SetMaterial(MAT_LUEUR)
    for bras = 0, 3 do
        render.StartBeam(16)
        for i = 0, 15 do
            local k = i / 15
            local r = R * (1 - k) ^ 1.2 + 10
            local a = base + bras * PI * 0.5 + 2.6 * k
            p2.x, p2.y, p2.z = c.x + cos(a) * r, c.y + sin(a) * r, c.z + 3 + k * 4
            cTmp.r, cTmp.g, cTmp.b = 170 + 85 * k, 70 + 120 * k, 255
            cTmp.a = Clamp(255 * alpha * (0.35 + 0.65 * k), 0, 255)
            render.AddBeam(p2, 12 + 26 * k, 0.5, cTmp)
        end
        render.EndBeam()
    end
end

function ENT:DrawTranslucent()
    if Loin(self) then return end
    local now = CurTime()
    local c, R = self:GetPos(), self:GetRayon()
    local fin = self:GetFin()
    local ouvert = Clamp((self.T or 0) / 0.6, 0, 1)
    local reste = Clamp((fin - now) / 0.4, 0, 1)

    if now < fin then
        local pouls = 0.8 + 0.2 * sin(now * 4)
        Voile(c, R * 1.08, 170 * ouvert * reste)
        Disque(c, R * 2.3, VIOLET, 140 * ouvert * pouls, now * 20)
        Disque(c, R * 1.1, ROSE, 110 * ouvert, -now * 35)
        Spirale(c, R, now * 2.2, ouvert * reste)
        Lueur(c.x, c.y, c.z + 40, 170 + 30 * sin(now * 6), ROSE, 200 * ouvert)
        Lueur(c.x, c.y, c.z + 40, 64, BLANC, 230 * ouvert)
        -- un reflet a la pointe de chaque eclat de la couronne et sur chaque eclat aspire
        for i, o in ipairs(self.Couronne) do
            if o.x then
                local sp = sin(o.pente)
                Lueur(o.x + cos(o.a) * sp * o.L * POINTE, o.y + sin(o.a) * sp * o.L * POINTE, o.z + cos(o.pente) * o.L * POINTE,
                    30 + 10 * sin(now * 5 + i), ROSE, 200 * ouvert)
            end
        end
        for _, o in ipairs(self.Spirale) do
            if o.x then Lueur(o.x, o.y, o.z, 26, VIOLET, 160 * ouvert) end
        end
        -- la trainee de lumiere des eclats qui tombent
        render.SetMaterial(MAT_LUEUR)
        for _, g in ipairs(self.Gouttes) do
            if g.cx and not g.eclat then
                render.StartBeam(2)
                p2.x, p2.y, p2.z = g.cx, g.cy, g.cz
                cTmp.r, cTmp.g, cTmp.b, cTmp.a = 255, 160, 245, 220
                render.AddBeam(p2, 9, 0.5, cTmp)
                p2.x, p2.y, p2.z = g.cx + g.dx * 90, g.cy + g.dy * 90, g.cz + 90
                cTmp.a = 0
                render.AddBeam(p2, 3, 0.5, cTmp)
                render.EndBeam()
            end
        end
        -- la lumiere du vortex sur le decor
        local dl = DynamicLight(self:EntIndex())
        if dl then
            dlPos.x, dlPos.y, dlPos.z = c.x, c.y, c.z + 40
            dl.pos = dlPos
            dl.r, dl.g, dl.b = 170, 70, 255
            dl.brightness = 2 * ouvert
            dl.size = R * 1.8
            dl.decay = 1000
            dl.dietime = now + 0.1
        end
    end
    -- les impacts : un eclair a chaque eclat qui touche
    for i = #self.Flashs, 1, -1 do
        local f = self.Flashs[i]
        local k = (now - f.t0) / 0.25
        if k >= 1 then table.remove(self.Flashs, i)
        else
            Lueur(f.x, f.y, f.z, f.taille * (0.6 + k), ROSE, 255 * (1 - k))
            Lueur(f.x, f.y, f.z, f.taille * 0.4, BLANC, 255 * (1 - k))
        end
    end
    -- l'explosion : eclair au coeur et onde au sol
    if self.Eclate then
        local k = Clamp((now - self.Eclate) / 0.6, 0, 1)
        if k < 1 then
            Lueur(c.x, c.y, c.z + 40, R * 2.4 * (0.4 + k), ROSE, 255 * (1 - k))
            Lueur(c.x, c.y, c.z + 40, R * (0.3 + k * 0.5), BLANC, 255 * (1 - k))
            render.SetMaterial(MAT_LUEUR)
            render.StartBeam(33)
            local r = R * (0.3 + 1.4 * (1 - (1 - k) ^ 2))
            for i = 0, 32 do
                local a = i / 32 * PI * 2
                p2.x, p2.y, p2.z = c.x + cos(a) * r, c.y + sin(a) * r, c.z + 6
                cTmp.r, cTmp.g, cTmp.b, cTmp.a = 220, 120, 255, 255 * (1 - k)
                render.AddBeam(p2, 44 * (1 - k) + 8, 0.5, cTmp)
            end
            render.EndBeam()
            local dl = DynamicLight(self:EntIndex())
            if dl then
                dlPos.x, dlPos.y, dlPos.z = c.x, c.y, c.z + 50
                dl.pos = dlPos
                dl.r, dl.g, dl.b = 220, 120, 255
                dl.brightness = 6 * (1 - k)
                dl.size = R * 3
                dl.decay = 2000
                dl.dietime = now + 0.1
            end
        end
    end
end

-- ── SON ET LIMITES DE RENDU ─────────────────────────────────────────────────

function ENT:Think()
    local now = CurTime()
    -- les limites de rendu suivent le rayon (Draw n'est appele que si elles sont dans le champ)
    -- a l'explosion, les debris volent loin : les limites s'elargissent pour ne pas les couper en vol
    local R = self:GetRayon()
    local marge = self.Eclate and 1000 or 400
    if R > 0 and (self.RayonVu ~= R or self.MargeVue ~= marge) then
        self.RayonVu, self.MargeVue = R, marge
        self:SetRenderBounds(Vector(-R - marge, -R - marge, -60), Vector(R + marge, R + marge, 420 + marge * 0.4))
    end
    local actif = now >= self:GetDebut() and now < self:GetFin() and R > 0
    if actif and not self.Vent then
        self.Vent = CreateSound(self, SON_VENT)
        if self.Vent then
            self.Vent:SetSoundLevel(75)
            self.Vent:PlayEx(0.75, 82)
        end
    elseif self.Vent and not self.VentCoupe and self:GetDebut() > 0 and now >= self:GetFin() then
        self.VentCoupe = true
        self.Vent:FadeOut(0.4)
    end
    self:SetNextClientThink(now + 0.2)
    return true
end

function ENT:OnRemove()
    ARK_SHOTON_TEMPETES[self] = nil
    if self.Vent then self.Vent:Stop() self.Vent = nil end
end

