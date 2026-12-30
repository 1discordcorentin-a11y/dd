-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/sh_patins.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LES PATINS À GLACE, sur la vraie glace du lac de l'Oasis. On les prend au présentoir, gratuitement ; ils ne glissent
-- que sur cette glace. Sans patins, ou ailleurs, on marche comme d'habitude.
--
-- Le moteur garde la main sur les collisions, les marches, les sauts et les autres joueurs. Ici on ne fait que lui donner
-- une vitesse qui glisse, calculée pareil par le joueur et par le serveur : rien ne tremble, même à 100 ms.

local L = ARK_LUGE
local max, min, sqrt, abs, floor, exp = math.max, math.min, math.sqrt, math.abs, math.floor, math.exp

--- Éteints tant que cette variable vaut 0. La couper reprend tous les patins. Gardée au redémarrage (sh_config.lua).
L.Interrupteur("ark_luge_patins", "patins.txt", "1 = patins à glace au présentoir du lac, 0 = éteints")
function L.PatinsOuverts()
    local G = L.Glace
    return L.Allume("ark_luge_patins") and G ~= nil and (G.carte == nil or string.find(string.lower(game.GetMap()), G.carte, 1, true) ~= nil)
end

L.PATIN = {
    modele = "models/slayn/arkaia/arkaia_festival_patin/arkaia_festival_patin.mdl",                 -- un pied ; semelle à l'origine
    presentoir = "models/slayn/arkaia/arkaia_festival_patins_presentoir/arkaia_festival_patins_presentoir.mdl",
    pose = "arkaia_kb_mha3_co041_dashloop_004",     -- une course très penchée : au ralenti, c'est la foulée d'un patineur
    vmax = 430,
    recul = 150,            -- en marche arrière
    pousse = 330,           -- u/s², de moins en moins près de la vitesse maximale
    frottement = 30,        -- sans rien toucher, on glisse une dizaine de secondes
    frein = 430,            -- reculer en pleine glisse
    carre = 3.4,            -- part de l'écart avec la direction voulue que la lame rattrape chaque seconde
    rendu = 0.85,           -- et ce que le virage rend en vitesse
    buste_pousse = -4, buste_glisse = -16, buste_frein = -20,       -- degrés, négatif = redressé
}

-- [numéro d'entité] = ceux qui ont des patins aux pieds. Un numéro et non un joueur : l'écran peut l'apprendre avant de le voir.
L.Patins = L.Patins or {}

-- ── Où est la glace ─────────────────────────────────────────────────────────

--- Vrai pendant qu'une course se joue : le couloir de la piste ne se patine pas.
local function PisteOccupee()
    local c = L.Course or L.Etat
    return c ~= nil and (c.phase == L.PHASE.DEPART or c.phase == L.PHASE.COURSE)
end

local CASE = 128
local function Cle(x, y) return floor(x / CASE) * 4096 + floor(y / CASE) end

--- Le couloir de la piste en cases : calculé une fois, lu en une lecture.
local function Cases(G)
    local t = {}
    for i = 1, #G.couloir - 1 do
        local a, b = G.couloir[i], G.couloir[i + 1]
        local dx, dy = b[1] - a[1], b[2] - a[2]
        local n = max(1, floor(sqrt(dx * dx + dy * dy) / CASE) + 1)
        local r = max(a[3], b[3]) / 2 + 30
        for k = 0, n do
            local x, y = a[1] + dx * k / n, a[2] + dy * k / n
            for u = -r, r, CASE do for v = -r, r, CASE do
                if u * u + v * v <= r * r then t[Cle(x + u, y + v)] = true end
            end end
        end
    end
    return t
end

--- Cet endroit est-il la glace où l'on patine ? Selon la map, les pieds s'arrêtent sur la glace ou sur la dalle
--- invisible qui la couvre, 11 u plus haut.
function L.SurGlace(x, y, z)
    local G = L.Glace
    if not G or z < G.z - 7 or z > G.z + 14 then return false end
    if x < G.min[1] or x > G.max[1] or y < G.min[2] or y > G.max[2] then return false end
    if PisteOccupee() then
        G.cases = G.cases or Cases(G)
        if G.cases[Cle(x, y)] then return false end
    end
    return true
end

-- ── Glisser ─────────────────────────────────────────────────────────────────

--- Une commande de patinage. `av`, `co` : avancer et aller à droite, de -1 à 1. Rend la nouvelle vitesse.
function L.PasPatin(vx, vy, yaw, av, co, dt)
    local P = L.PATIN
    local v = sqrt(vx * vx + vy * vy)
    local r = math.rad(yaw)
    local cx, cy = math.cos(r), math.sin(r)
    if av < 0 and co == 0 and vx * cx + vy * cy > 25 then
        local k = max(0, v - P.frein * dt) / v
        return vx * k, vy * k
    end
    if av == 0 and co == 0 then
        local k = v > 0 and max(0, v - P.frottement * dt) / v or 0
        return vx * k, vy * k
    end
    local dx, dy = cx * av + cy * co, cy * av - cx * co
    local n = sqrt(dx * dx + dy * dy)
    dx, dy = dx / n, dy / n
    local vmax = av < 0 and P.recul or P.vmax
    local vl = vx * dx + vy * dy
    local tx, ty = vx - dx * vl, vy - dy * vl
    local g = exp(-P.carre * dt)
    if vl > 0 then vl = sqrt(vl * vl + (tx * tx + ty * ty) * (1 - g * g) * P.rendu) end        -- la lame tourne l'élan au lieu de le perdre
    if vl < vmax then vl = min(vmax, vl + P.pousse * (1 - 0.75 * max(0, vl) / vmax) * dt)
    else vl = max(vmax, vl - P.frottement * 3 * dt) end
    return dx * vl + tx * g, dy * vl + ty * g
end

local function Signe(v) return v > 1 and 1 or v < -1 and -1 or 0 end

local vVit = Vector()
local function Glisser(ply, mv)
    local c = L.Patins[ply:EntIndex()]
    if not c then return end
    c.glisse = false
    if L.Coureurs[ply] or not ply:OnGround() or ply:GetMoveType() ~= MOVETYPE_WALK then return end
    local o = mv:GetOrigin()
    if not L.SurGlace(o.x, o.y, o.z) then return end
    local v, dt = mv:GetVelocity(), FrameTime()
    -- les vitesses demandées, et non les touches : un effet qui immobilise le joueur les a déjà mises à zéro
    local nx, ny = L.PasPatin(v.x, v.y, mv:GetMoveAngles().y, Signe(mv:GetForwardSpeed()), Signe(mv:GetSideSpeed()), dt)
    -- Le moteur va reprendre une part de la vitesse en frottement, et pas la même partout : la glace du lac est posée sur un
    -- bloc d'eau marchable. On la lui donne d'avance, telle qu'il l'a prise au pas d'avant.
    local k = c.k or 1 - min(0.6, 8 * dt)
    local ix, iy = nx / k, ny / k
    vVit:SetUnpacked(ix, iy, v.z)
    mv:SetVelocity(vVit)
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    c.glisse, c.nx, c.ny, c.ix, c.iy = true, nx, ny, ix, iy
end

--- Le moteur a bougé le joueur. Sans choc, la vitesse gardée est celle qu'on voulait ; après un choc, celle du moteur,
-- jamais plus que la nôtre.
local function Garder(ply, mv)
    local c = L.Patins[ply:EntIndex()]
    if not c or not c.glisse then return end
    c.glisse = false
    local v = mv:GetVelocity()
    local i2 = c.ix * c.ix + c.iy * c.iy
    local part = i2 > 1 and (v.x * c.ix + v.y * c.iy) / i2 or 0             -- ce qu'il en reste, dans la même direction
    local biais = i2 > 1 and abs(v.x * c.iy - v.y * c.ix) / i2 or 0
    local droit = part > 0.5 and biais < 0.02
    if droit then c.k = min(1, part) end
    if droit or i2 < 60 * 60 then
        vVit:SetUnpacked(c.nx, c.ny, v.z)
        mv:SetVelocity(vVit)
    else
        local voulu = sqrt(c.nx * c.nx + c.ny * c.ny)
        local l = sqrt(v.x * v.x + v.y * v.y)
        if l > voulu then
            vVit:SetUnpacked(v.x * voulu / l, v.y * voulu / l, v.z)
            mv:SetVelocity(vVit)
        end
    end
end

--- Pose ou retire les écouteurs, selon qu'il y a des patineurs.
function L.VeillerPatins()
    local il = next(L.Patins) ~= nil
    if il == L.patinsPoses then return end
    L.patinsPoses = il
    if il then
        hook.Add("Move", "ARK_Luge_Patins", Glisser)
        hook.Add("FinishMove", "ARK_Luge_Patins", Garder)
        hook.Add("Ark_DeplacementRefuse", "ARK_Luge_Patins", function(p) if L.Patins[p:EntIndex()] then return true end end)
    else
        hook.Remove("Move", "ARK_Luge_Patins")
        hook.Remove("FinishMove", "ARK_Luge_Patins")
        hook.Remove("Ark_DeplacementRefuse", "ARK_Luge_Patins")
    end
    if L.AllumerPatins then L.AllumerPatins(il) end
end

