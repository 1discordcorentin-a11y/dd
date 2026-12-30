-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_geo.lua
-- ───────────────────────────────────────────────────────────────
-- Géométrie des touches (cm d'Unreal) : capsule d'un perso, boîte orientée
-- d'une hitbox (demi-tailles = tSize d'origine), sphère ; recouvrements et
-- balayage le long d'un segment (Trace.BoxMulti / SphereMulti, canal Pawn).
-- ───────────────────────────────────────────────────────────────

local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local K = ARK_NTC.Classes
local V = UE.Vector
local CT = ARK_NTC.Enums.CollisionType
local G = {}
ARK_NTC.Geo = G

-- capsule d'un perso : centre, rayon, demi-hauteur ; nil si pas touchable
function G.Capsule(e)
    if not e or not e.IsValid or not e:IsValid() then return nil end
    local col = rawget(e, "__collision")
    if col == CT.NoCollision or col == CT.StaticOnly then return nil end
    if rawget(e, "__ent") then
        if e:IsDeath() then return nil end
        local s = e:GetScale().X
        return e:GetLocation(), C.CAPSULE.rayon * s, C.CAPSULE.demi * s
    end
    -- perso de jutsu (projectile) : capsule réglée
    local h = rawget(e, "__hauteur") or C.PROJECTILE.hauteur
    return e:GetLocation(), C.PROJECTILE.rayon, math.max(h, C.PROJECTILE.rayon)
end

-- distance² d'un point à une boîte orientée (centre c, axes, demi-tailles)
local function Dist2Boite(p, c, axes, h)
    local d, s = p - c, 0
    for i = 1, 3 do
        local x = math.abs(d:Dot(axes[i])) - h[i]
        if x > 0 then s = s + x * x end
    end
    return s
end
G.Dist2Boite = Dist2Boite

-- point de la boîte le plus proche de p
function G.PointBoite(p, c, axes, h)
    local d = p - c
    local r = c
    for i = 1, 3 do
        local x = math.max(-h[i], math.min(h[i], d:Dot(axes[i])))
        r = r + axes[i] * x
    end
    return r
end

-- boîte orientée / capsule verticale : recherche ternaire sur le segment de la capsule.
-- 17/12/2026 : tout en nombres, aucune table par tour. Chaque mur de la cage de foudre teste à chaque tick tous les
-- persos du serveur : avec des Vector, 93 persos = 5 ms et 6,8 Mo de tables jetées par tick (mesuré en jeu), 1 ms et
-- 0,35 Mo ainsi. Les opérations sont celles de Dist2Boite, dans le même ordre : la réponse est la même.
-- Rejet d'abord : séparés de plus de r sur un axe de la boîte, ils ne peuvent pas se toucher (MARGE = arrondi, en cm).
local abs, max = math.abs, math.max
local MARGE = 0.01
local aP, aY, aR                         -- axes de la dernière rotation vue (les 6 murs d'une cage ont la même)
local fx, fy, fz, gx, gy, gz, ux, uy, uz

function G.BoiteCapsule(c, rot, ext, cc, r, demi)
    if rot.Pitch ~= aP or rot.Yaw ~= aY or rot.Roll ~= aR then
        local f, d, u = UE.Axes(rot)
        fx, fy, fz, gx, gy, gz, ux, uy, uz = f.X, f.Y, f.Z, d.X, d.Y, d.Z, u.X, u.Y, u.Z
        aP, aY, aR = rot.Pitch, rot.Yaw, rot.Roll
    end
    local hx, hy, hz = ext.X, ext.Y, ext.Z
    local m = max(demi - r, 0)
    local dx, dy, dz = cc.X - c.X, cc.Y - c.Y, cc.Z - c.Z
    local lim = r + MARGE
    if abs(dx * fx + dy * fy + dz * fz) - hx - m * abs(fz) > lim then return false end
    if abs(dx * gx + dy * gy + dz * gz) - hy - m * abs(gz) > lim then return false end
    if abs(dx * ux + dy * uy + dz * uz) - hz - m * abs(uz) > lim then return false end

    local cz, bas = c.Z, cc.Z - m
    local ecart = (cc.Z + m) - bas
    local function Dist2(t)
        local pz = (bas + ecart * t) - cz
        local s = 0
        local x = abs(dx * fx + dy * fy + pz * fz) - hx
        if x > 0 then s = s + x * x end
        x = abs(dx * gx + dy * gy + pz * gz) - hy
        if x > 0 then s = s + x * x end
        x = abs(dx * ux + dy * uy + pz * uz) - hz
        if x > 0 then s = s + x * x end
        return s
    end
    local a, b = 0, 1
    for _ = 1, 24 do
        local m1, m2 = a + (b - a) / 3, b - (b - a) / 3
        if Dist2(m1) < Dist2(m2) then b = m2 else a = m1 end
    end
    return Dist2((a + b) / 2) <= r * r
end

-- sphère / capsule verticale
function G.SphereCapsule(c, R, cc, r, demi)
    local dz = math.max(demi - r, 0)
    local z = math.max(cc.Z - dz, math.min(cc.Z + dz, c.Z))
    local p = V(cc.X, cc.Y, z)
    return (p - c):SizeSquared() <= (R + r) * (R + r)
end

function G.Axes(rot)
    local f, r, u = UE.Axes(rot)
    return {f, r, u}
end

-- recouvrement d'une forme (boîte : ext ; sphère : rayon) avec un perso
function G.Recouvre(centre, rot, ext, rayon, perso)
    local cc, r, demi = G.Capsule(perso)
    if not cc then return false end
    if rayon then return G.SphereCapsule(centre, rayon, cc, r, demi) end
    return G.BoiteCapsule(centre, rot, ext, cc, r, demi)
end

-- touche au format du moteur (champs de FHitResult utilisés par le code d'origine)
function G.Touche(centre, perso, distance)
    local pc = perso:GetLocation()
    local n = (centre - pc):GetSafeNormal()
    if n:IsNearlyZero() then n = V(0, 0, 1) end
    return {Success = true, Entity = perso, Location = centre, ImpactPoint = centre, Normal = n,
        ImpactNormal = n, Distance = distance or 0, ActorName = perso:GetClassName(), ComponentName = "CollisionCylinder", BoneName = ""}
end

-- balayage le long de [debut, fin] contre les persos : touches triées par distance
function ARK_NTC.Balayer(debut, fin, ext, rot, rayon, ignores)
    local res = {}
    local dir = fin - debut
    local long = dir:Size()
    local pas = math.max(10, (rayon or math.min(ext.X, ext.Y, ext.Z)) * 0.5)
    local n = math.max(1, math.ceil(long / pas))
    local vus = {}
    for _, p in ipairs(K.CharacterSimple.GetAll()) do
        if not ignores[p] then
            for i = 0, n do
                local c = debut + dir * (i / n)
                if G.Recouvre(c, rot, ext, rayon, p) then
                    if not vus[p] then
                        vus[p] = true
                        res[#res + 1] = G.Touche(c, p, long * i / n)
                    end
                    break
                end
            end
        end
    end
    table.sort(res, function(a, b) return a.Distance < b.Distance end)
    return res
end

