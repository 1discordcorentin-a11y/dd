-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/komyoton/cl_komyo_moteur.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- KOMYOTON : MOTEUR DE RENDU (client).
--
-- La lumière du Komyoton est dessinée en Lua avec les textures de la DA des
-- particules arkaia_1_komyoton_* / arkaia_nnk_komyoton_* (copies UnlitGeneric
-- additives : les originaux sont des SpriteCard, invisibles hors .pcf).
--
-- Briques : particules (réserve fixe), faisceau, anneau, lueur, lumière dynamique.
-- Aucune allocation au dessin : vecteurs et couleur de travail, réserve fixe.
-- Le dessin et la mise à jour sortent tout de suite quand rien n'est vivant.

ARK_KOMYO = ARK_KOMYO or {}
local K = ARK_KOMYO

local sin, cos, sqrt, min, floor, Rand, random = math.sin, math.cos, math.sqrt, math.min, math.floor, math.Rand, math.random
local clamp, TAU, PI = math.Clamp, math.pi * 2, math.pi

-- texture, colonnes, lignes de la planche
local TEX = {
    eclat   = { "slayn/arkaia/arkaia_dragonbal/punch3", 4, 2 },
    etoile  = { "sparkle2_glow", 1, 1 },
    reflet  = { "slayn/arkaia/arkaia_effects_lensflare/disk_21", 1, 1 },
    anneau  = { "slayn/arkaia/arkaia_effects/circle", 1, 1 },
    lueur   = { "slayn/arkaia/arkaia_effects/softglow", 1, 1 },
    plasma  = { "slayn/arkaia/arkaia_beam/beam_plasma_06", 1, 1 },
    rayon   = { "slayn/arkaia/arkaia_effects_workshop_godlikefx/beam2", 1, 1 },
    trait   = { "slayn/arkaia/arkaia_effects_workshop_godlikefx/beam2", 1, 1 },
}
-- ordre de dessin des particules
local ORDRE = { "eclat", "trait", "lueur", "etoile", "reflet", "anneau" }

K.M, K.G = {}, {}
for nom, t in pairs(TEX) do
    K.M[nom] = CreateMaterial("ArkKomyo_" .. nom, "UnlitGeneric", {
        ["$basetexture"] = t[1], ["$additive"] = "1", ["$translucent"] = "1",
        ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1",
    })
    K.G[nom] = { t[2], t[3], t[2] * t[3] }
end

-- palette : or chaud, crème, or pâle
K.OR    = { 255, 196, 92 }
K.CREME = { 255, 244, 214 }
K.PALE  = { 255, 222, 150 }

local vEye = Vector()
local q1, q2, q3, q4 = Vector(), Vector(), Vector(), Vector()
local cBeam = Color(255, 255, 255, 255)
local oeilImage = -1

-- œil de la caméra, lu une fois par image
function K.Oeil()
    local f = FrameNumber()
    if f ~= oeilImage then oeilImage = f vEye:Set(EyePos()) end
    return vEye
end

-- ── particules ──────────────────────────────────────────────────────────────
local MAX = 700
local P = {}
for i = 1, MAX do P[i] = { pos = Vector(), vel = Vector(), n = Vector(), mort = true } end
local nVivantes, libre = 0, 1
local parMat = {}

-- mat : clé de K.M ; position, vitesse ; vie (s) ; taille de départ -> d'arrivée ; couleur {r,g,b} ;
-- alpha ; frein (1/s) ; gravité (u/s², positive = monte) ; plat (vecteur normal : quad couché)
function K.Emettre(mat, px, py, pz, vx, vy, vz, vie, s0, s1, col, a, frein, grav, plat)
    local p
    for k = 0, MAX - 1 do
        local i = (libre + k - 1) % MAX + 1
        if P[i].mort then p = P[i] libre = i % MAX + 1 break end
    end
    if not p then return end
    p.mort = false
    nVivantes = nVivantes + 1
    p.mat, p.vie, p.t0 = mat, vie, CurTime()
    p.pos.x, p.pos.y, p.pos.z = px, py, pz
    p.vel.x, p.vel.y, p.vel.z = vx, vy, vz
    p.s0, p.s1 = s0, s1
    p.r, p.g, p.b, p.a = col[1], col[2], col[3], a or 255
    p.frein, p.grav = frein or 0, grav or 0
    p.rot, p.vrot = Rand(0, TAU), Rand(-1.5, 1.5)
    p.img0 = random(0, K.G[mat][3] - 1)
    p.plat = plat ~= nil
    if plat then p.n:Set(plat) end
end

local dernier = 0
function K.Maj()
    local t = CurTime()
    local dt = clamp(t - dernier, 0, 0.1)
    dernier = t
    if nVivantes <= 0 then return end
    for i = 1, MAX do
        local p = P[i]
        if not p.mort then
            if t - p.t0 > p.vie then
                p.mort = true
                nVivantes = nVivantes - 1
            else
                local f = p.frein > 0 and math.exp(-p.frein * dt) or 1
                local v = p.vel
                v.x, v.y, v.z = v.x * f, v.y * f, v.z * f + p.grav * dt
                p.pos.x, p.pos.y, p.pos.z = p.pos.x + v.x * dt, p.pos.y + v.y * dt, p.pos.z + v.z * dt
            end
        end
    end
end
function K.Actif() return nVivantes > 0 end

-- trait de lumière : quad étiré le long de la vitesse, face à la caméra
local function Trait(px, py, pz, vx, vy, vz, larg, long, r, g, b, a)
    local vl = sqrt(vx * vx + vy * vy + vz * vz) + 1e-6
    local ax, ay, az = vx / vl, vy / vl, vz / vl
    local ex, ey, ez = vEye.x - px, vEye.y - py, vEye.z - pz
    local rx, ry, rz = ay * ez - az * ey, az * ex - ax * ez, ax * ey - ay * ex
    local rl = sqrt(rx * rx + ry * ry + rz * rz) + 1e-6
    rx, ry, rz = rx / rl * larg, ry / rl * larg, rz / rl * larg
    local lx, ly, lz = ax * long, ay * long, az * long
    q1.x, q1.y, q1.z = px - rx + lx, py - ry + ly, pz - rz + lz
    q2.x, q2.y, q2.z = px + rx + lx, py + ry + ly, pz + rz + lz
    q3.x, q3.y, q3.z = px + rx - lx, py + ry - ly, pz + rz - lz
    q4.x, q4.y, q4.z = px - rx - lx, py - ry - ly, pz - rz - lz
    mesh.Position(q1) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(q2) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(q3) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(q4) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
end
local function Quad(px, py, pz, taille, rot, plat, nx, ny, nz, u0, v0, u1, v1, r, g, b, a)
    local rx, ry, rz, ux, uy, uz
    if plat then
        local tx, ty, tz = 0, 0, 1
        if nz > 0.9 or nz < -0.9 then tx, ty, tz = 1, 0, 0 end
        rx, ry, rz = ny * tz - nz * ty, nz * tx - nx * tz, nx * ty - ny * tx
        local l = sqrt(rx * rx + ry * ry + rz * rz) + 1e-6
        rx, ry, rz = rx / l, ry / l, rz / l
        ux, uy, uz = ny * rz - nz * ry, nz * rx - nx * rz, nx * ry - ny * rx
    else
        local ex, ey, ez = vEye.x - px, vEye.y - py, vEye.z - pz
        local l = sqrt(ex * ex + ey * ey + ez * ez) + 1e-6
        ex, ey, ez = ex / l, ey / l, ez / l
        rx, ry, rz = ey, -ex, 0
        local lr = sqrt(rx * rx + ry * ry) + 1e-6
        rx, ry = rx / lr, ry / lr
        ux, uy, uz = ry * ez, -rx * ez, rx * ey - ry * ex
    end
    local cr, sr = cos(rot) * taille, sin(rot) * taille
    local ax, ay, az = rx * cr + ux * sr, ry * cr + uy * sr, rz * cr + uz * sr
    local bx, by, bz = ux * cr - rx * sr, uy * cr - ry * sr, uz * cr - rz * sr
    q1.x, q1.y, q1.z = px - ax + bx, py - ay + by, pz - az + bz
    q2.x, q2.y, q2.z = px + ax + bx, py + ay + by, pz + az + bz
    q3.x, q3.y, q3.z = px + ax - bx, py + ay - by, pz + az - bz
    q4.x, q4.y, q4.z = px - ax - bx, py - ay - by, pz - az - bz
    mesh.Position(q1) mesh.TexCoord(0, u0, v0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(q2) mesh.TexCoord(0, u1, v0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(q3) mesh.TexCoord(0, u1, v1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    mesh.Position(q4) mesh.TexCoord(0, u0, v1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
end

function K.Dessiner()
    if nVivantes <= 0 then return end
    local t = CurTime()
    K.Oeil()
    for nom in pairs(TEX) do parMat[nom] = 0 end
    for i = 1, MAX do
        local p = P[i]
        if not p.mort then parMat[p.mat] = parMat[p.mat] + 1 end
    end
    for _, nom in ipairs(ORDRE) do
        local n = parMat[nom]
        if n > 0 then
            local g = K.G[nom]
            local cols, rows, nimg = g[1], g[2], g[3]
            render.SetMaterial(K.M[nom])
            mesh.Begin(MATERIAL_QUADS, n)
            for i = 1, MAX do
                local p = P[i]
                if not p.mort and p.mat == nom then
                    local k = clamp((t - p.t0) / p.vie, 0, 1)
                    local taille = p.s0 + (p.s1 - p.s0) * (1 - (1 - k) ^ 2)
                    -- apparition rapide, extinction douce
                    local a = p.a * min(1, k * 8) * (1 - k) ^ 1.3
                    local cr, cg, cb = p.r * a / 255, p.g * a / 255, p.b * a / 255
                    if nom == "trait" then
                        Trait(p.pos.x, p.pos.y, p.pos.z, p.vel.x, p.vel.y, p.vel.z, taille * 0.12, taille, cr, cg, cb, a)
                    else
                        local img = nimg > 1 and floor(min(nimg - 1, k * nimg)) or 0
                        local cx, cy = img % cols, floor(img / cols)
                        local u0, v0 = cx / cols, cy / rows
                        Quad(p.pos.x, p.pos.y, p.pos.z, taille, p.rot + p.vrot * (t - p.t0), p.plat, p.n.x, p.n.y, p.n.z,
                            u0, v0, u0 + 1 / cols, v0 + 1 / rows, cr, cg, cb, a)
                    end
                end
            end
            mesh.End()
        end
    end
end

-- ── faisceau : ruban face caméra, texture qui défile ───────────────────────
local PTS = {}
for i = 1, 33 do PTS[i] = Vector() end
-- a, b : extrémités ; larg ; mat ("rayon" / "plasma") ; défilement ; ondulation ; segments (<= 32)
function K.Faisceau(a, b, larg, mat, r, g, bl, al, defil, ond, nseg, graine)
    nseg = nseg or 12
    local t = CurTime()
    local dx, dy, dz = b.x - a.x, b.y - a.y, b.z - a.z
    local L = sqrt(dx * dx + dy * dy + dz * dz)
    if L < 1 or al <= 0 then return end
    local ix, iy, iz = dx / L, dy / L, dz / L
    local p1x, p1y = iy, -ix
    local l1 = sqrt(p1x * p1x + p1y * p1y)
    if l1 < 1e-3 then p1x, p1y, l1 = 1, 0, 1 end
    p1x, p1y = p1x / l1, p1y / l1
    local p2x, p2y, p2z = -iz * p1y, iz * p1x, ix * p1y - iy * p1x
    graine = graine or 0
    ond = ond or 0
    render.SetMaterial(K.M[mat])
    render.StartBeam(nseg + 1)
    for i = 0, nseg do
        local k = i / nseg
        local env = sin(k * PI)
        local o1 = ond * env * sin(k * 9 + t * 7 + graine)
        local o2 = ond * env * cos(k * 7 - t * 5 + graine * 1.7)
        local q = PTS[i + 1]
        q.x = a.x + dx * k + p1x * o1 + p2x * o2
        q.y = a.y + dy * k + p1y * o1 + p2y * o2
        q.z = a.z + dz * k + p2z * o2
        cBeam.r, cBeam.g, cBeam.b, cBeam.a = r, g, bl, al
        render.AddBeam(q, larg, k * L / 128 - t * (defil or 1), cBeam)
    end
    render.EndBeam()
end

-- ── anneau / disque orienté ─────────────────────────────────────────────────
function K.Anneau(c, n, rayon, r, g, b, a, rot, mat)
    if a <= 0 then return end
    render.SetMaterial(K.M[mat or "anneau"])
    mesh.Begin(MATERIAL_QUADS, 1)
    Quad(c.x, c.y, c.z, rayon, rot or 0, true, n.x, n.y, n.z, 0, 0, 1, 1, r * a / 255, g * a / 255, b * a / 255, a)
    mesh.End()
end

-- ── lueur face caméra ───────────────────────────────────────────────────────
function K.Lueur(p, taille, r, g, b, a, mat, rot)
    if a <= 0 then return end
    K.Oeil()
    render.SetMaterial(K.M[mat or "lueur"])
    mesh.Begin(MATERIAL_QUADS, 1)
    Quad(p.x, p.y, p.z, taille, rot or 0, false, 0, 0, 1, 0, 0, 1, 1, r * a / 255, g * a / 255, b * a / 255, a)
    mesh.End()
end

-- ── lumière dynamique (client seulement) ────────────────────────────────────
function K.Lumiere(id, p, r, g, b, eclat, taille)
    local dl = DynamicLight(id)
    if not dl then return end
    dl.pos = p
    dl.r, dl.g, dl.b = r, g, b
    dl.brightness = eclat
    dl.size = taille
    dl.decay = taille * 6
    dl.dietime = CurTime() + 0.1
end

function K.Vider()
    for i = 1, MAX do P[i].mort = true end
    nVivantes = 0
end

