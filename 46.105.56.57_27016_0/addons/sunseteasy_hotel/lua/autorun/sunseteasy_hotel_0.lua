-- oink.industries
-- lua source: addons/sunseteasy_hotel/lua/autorun/sunseteasy_hotel.lua
--[[
    Hôtel Sunset : les trois étages au-dessus du casino (rp_rockford_v2b), couloirs, chambres et suites.
    Les modèles sont fabriqués par _outils/casino_hotel (hors addon). Modèles absents ou casino retiré = rien n'est posé.
    - On y monte et on en descend uniquement par l'ascenseur (E) : façade au fond du petit salon du casino, et une à chaque étage.
    - Une porte DarkRP par logement, achetable comme celles de la Résidence Sunset. Rien en base, aucun perma prop.
    - Posé et retiré tout seul avec le casino.
    Console serveur ou superadmin : hotel_poser, hotel_retirer
]]
AddCSLuaFile()

SunsetHotel = SunsetHotel or {}
local H = SunsetHotel

-- ---------------------------------------------------------------- réglages
H.Prix = { chambre = 5000, suite = 15000 } -- € (revente aux 2/3, comme toute porte DarkRP)
H.Noms = { chambre = "Chambre", suite = "Suite" } -- écrit sur la porte : « Chambre 204 »
H.Etages = { [0] = "Casino", "1er étage", "2e étage", "3e étage" } -- choix de l'ascenseur
H.Portee = 110 -- distance pour appeler l'ascenseur

-- ---------------------------------------------------------------- plan (doit suivre _outils/casino_hotel/plan.py)
H.Carte = "rp_rockford_v2b"
H.Dossier = "models/sunseteasy/hotel/"
H.Centre = Vector(-1702, 2459, 0) -- milieu du hall de chaque étage
H.Sols = { 970, 1100, 1230 }
H.DemiHall, H.DemiCouloir = 142, 48
H.Types = { "chambre", "chambre", "suite" } -- un type par étage
H.Teintes = { chambre = 3, suite = 1 } -- ambiances de couleur (peaux du modèle)

-- Forme d'un logement, dans le repère de son modèle : zones occupées (x0, y0, x1, y1), charnière, angle du battant fermé,
-- sens d'ouverture (1 ou -1, toujours vers l'intérieur), plaque du numéro, direction quand on entre
H.Formes = {
    chambre = { zones = { { 0, 0, 524, 201 }, { 160, -48, 524, 0 } }, charniere = { 104, 4 }, ferme = -90, ouvre = 1, plaque = { 91, -1.2 }, vers = 90 },
    suite = { zones = { { 0, -250, 524, 250 } }, charniere = { 4, 24 }, ferme = 180, ouvre = 1, plaque = { -4.2, -34.3 }, vers = 0 },
}
-- Où ils sont, dans l'ordre des numéros : aile (-1 = ouest), côté du couloir (1 = nord), angle, modèle normal (1) ou en miroir (-1)
H.Places = {
    chambre = { { -1, 1, 0, -1 }, { -1, -1, 180, 1 }, { 1, 1, 0, 1 }, { 1, -1, 180, -1 } },
    suite = { { -1, 0, 180, 1 }, { 1, 0, 0, 1 } },
}
H.Voilages = { [104] = true, [204] = true } -- leurs grandes fenêtres touchent le mur de briques du cinéma : voilages tirés
H.VueSud = { [102] = true, [202] = true, [301] = true } -- de leurs fenêtres, on voit l'aile sud du casino (hotel_vue)

-- Façades d'ascenseur : zone visée avec E, point d'arrivée et regard (0 = en bas, dans le casino)
H.Ascenseurs = {
    [0] = { mini = Vector(-1912, 1655, 544), maxi = Vector(-1808, 1702, 684), arrivee = Vector(-1860, 1730, 548), yaw = 90 },
}
for n, z in ipairs(H.Sols) do
    local x, y = H.Centre.x, H.Centre.y - 245
    H.Ascenseurs[n] = { mini = Vector(x - 52, y - 4, z - 2), maxi = Vector(x + 52, y + 9, z + 119), arrivee = Vector(x, y + 46, z + 1), yaw = 90 }
end

-- Les logements : H.Logements[numéro], et H.Liste[étage] dans l'ordre
H.Logements, H.Liste = {}, {}
for n, z in ipairs(H.Sols) do
    local t = H.Types[n]
    local f = H.Formes[t]
    H.Liste[n] = {}
    for k, place in ipairs(H.Places[t]) do
        local num, aile, m = n * 100 + k, place[1], place[4]
        local s = place[3] == 0 and 1 or -1
        local x, y = H.Centre.x + aile * H.DemiHall, H.Centre.y + place[2] * H.DemiCouloir
        local vers = math.rad((m == 1 and f.vers or 180 - f.vers) + place[3])
        local function monde(q, h) return Vector(x + s * m * q[1], y + s * q[2], z + h) end
        local l = {
            numero = num, type = t, etage = n, aile = aile, pos = Vector(x, y, z), ang = Angle(0, place[3], 0), sens = s, miroir = m,
            nom = H.Noms[t] .. " " .. num, modele = "hotel_" .. t .. (m == -1 and "_m" or ""), peau = (k + n) % H.Teintes[t],
            porte = monde(f.charniere, 54.8), yaw = math.NormalizeAngle(f.ferme * m + place[3]), ouvre = f.ouvre * m,
            plaque = monde(f.plaque, 62), entree = Vector(math.Round(math.cos(vers)), math.Round(math.sin(vers)), 0), texte = Angle(0, math.deg(vers) - 90, 90),
            voile = H.Voilages[num], vue = H.VueSud[num],
        }
        H.Logements[num] = l
        H.Liste[n][k] = l
    end
end

-- Étage où se trouve ce point (1 à 3), ou nil
function H.Etage(p)
    if not GetGlobalBool("SunsetHotel", false) then return end
    local c = H.Centre
    if p.x < c.x - 668 or p.x > c.x + 668 or p.y < c.y - 250 or p.y > c.y + 250 then return end
    for n, z in ipairs(H.Sols) do
        if p.z > z - 4 and p.z < z + 125 then return n end
    end
end
function H.Dedans(p) return H.Etage(p) ~= nil end

-- Logement où se trouve ce point (et son étage) ; nil dans un couloir ou un hall
function H.Logement(p)
    local n = H.Etage(p)
    if not n then return end
    for _, l in ipairs(H.Liste[n]) do
        local x, y = (p.x - l.pos.x) * l.sens * l.miroir, (p.y - l.pos.y) * l.sens
        for _, z in ipairs(H.Formes[l.type].zones) do
            if x >= z[1] and y >= z[2] and x < z[3] and y < z[4] then return l, n end
        end
    end
    return nil, n
end

-- Façade visée par ce joueur : 0 (casino), 1 à 3, ou nil. Même calcul des deux côtés.
function H.Vise(ply)
    if not GetGlobalBool("SunsetHotel", false) then return end
    local tr = ply:GetEyeTrace()
    if tr.HitPos:DistToSqr(ply:GetShootPos()) > H.Portee * H.Portee then return end
    for n = 0, #H.Sols do
        local a = H.Ascenseurs[n]
        if tr.HitPos:WithinAABox(a.mini, a.maxi) then return n end
    end
end

hook.Add("SunsetSaisons.Abrite", "SunsetHotel", function(p)
    if H.Dedans(p or EyePos()) then return true end
end)

if SERVER then
    AddCSLuaFile("sunseteasy_hotel/cl_hotel.lua")
    include("sunseteasy_hotel/sv_hotel.lua")
else
    include("sunseteasy_hotel/cl_hotel.lua")
end

