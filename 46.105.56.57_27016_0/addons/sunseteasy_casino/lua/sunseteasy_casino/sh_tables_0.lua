-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/sunseteasy_casino/sh_tables.lua
--[[
    Commun à la roulette et au poker : repère d'une table et place visée.
    V.Tapis(tables, places, lx, y0, y1) renvoie un objet (on vise la table si le point regardé est à moins de lx en x et entre y0 et y1) :
      :Monde(i, x, y, z)   repère de la table i (joueurs vers +y, banque vers -y, hauteur comptée depuis le sol) -> point de la map
      :Vers(i, x, y)       direction (degrés) d'un vecteur du repère de la table
      :Local(i, point)     point de la map -> x, y, z dans le repère de la table
      :Visee(joueur, prise) table regardée de près et place la plus proche de ce qu'on regarde ; prise(i, place) = occupée.
                            Renvoie table, place (place nil = complète), ou rien si on ne regarde aucune table
    places : { { x, y, ... } } sièges dans le repère de la table (sh_tables_liste.lua)
]]
AddCSLuaFile()
local V = SunsetCasinoBati

local M = {}
M.__index = M

function V.Tapis(tables, places, lx, y0, y1)
    local R = setmetatable({ places = places, lx = lx, y0 = y0, y1 = y1 }, M)
    for k, t in ipairs(tables) do
        local a = math.rad(t[4])
        R[k] = { x = t[1], y = t[2], z = t[3], rot = t[4], c = math.Round(math.cos(a)), s = math.Round(math.sin(a)) }
    end
    return R
end

function M:Monde(i, x, y, z)
    local t = self[i]
    return Vector(t.x + x * t.c - y * t.s, t.y + x * t.s + y * t.c, t.z + z)
end

function M:Vers(i, x, y) return (math.deg(math.atan2(y, x)) + self[i].rot) % 360 end

function M:Local(i, p)
    local t = self[i]
    local dx, dy = p.x - t.x, p.y - t.y
    return dx * t.c + dy * t.s, dy * t.c - dx * t.s, p.z - t.z
end

function M:Visee(ply, prise)
    local p, oeil = ply:GetEyeTrace().HitPos, ply:EyePos()
    if not p or oeil:DistToSqr(p) > 13000 then return end
    for i = 1, #self do
        local x, y, z = self:Local(i, p)
        if x > -self.lx and x < self.lx and y > self.y0 and y < self.y1 and z > -2 and z < 72 then
            -- un siège visé en plein : lui ; sinon le plus proche du joueur
            local jx, jy = self:Local(i, oeil)
            local mieux, place
            for k, q in ipairs(self.places) do
                if not prise(i, k) then
                    local d = math.sqrt((q[1] - jx) ^ 2 + (q[2] - jy) ^ 2)
                    if (q[1] - x) ^ 2 + (q[2] - y) ^ 2 < 180 then d = d - 1000 end
                    if not mieux or d < mieux then mieux, place = d, k end
                end
            end
            return i, place
        end
    end
end

