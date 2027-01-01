-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_herse.lua
--[[-------------------------------------------------------------------------
    lp_police : herse (« stop stick ») — partagé (décision du 23/10)
    LPPolice.Herse.Calculer(ply) : où la herse se déroulerait si l'agent la posait maintenant.
    Même calcul côté client (aperçu au sol, arme en main) et côté serveur (pose réelle : le serveur refait tout).
      → origine (sol, devant l'agent), angle (lacet de la vue), nombre de bâtons ; ou nil + raison.
    La herse part tout droit dans la direction du regard et s'arrête :
      - au premier obstacle plus haut que Config.Herse.Obstacle (trottoir, mur, véhicule, objet) ;
      - là où le sol manque ou change trop de hauteur (Config.Herse.Marche) ;
      - à Config.Herse.MaxBatons bâtons.
---------------------------------------------------------------------------]]
local H = LPPolice.Herse or {}
LPPolice.Herse = H
local function cfg() return LPPolice.Config.Herse end

local VZ = Vector(0, 0, 1)

-- ce qui arrête la herse : le monde, les véhicules, les objets ; pas les joueurs, ni les armes, ni une autre herse
local function filtre(e)
    if not IsValid(e) then return true end
    if e:IsPlayer() or e:IsNPC() or e:IsWeapon() then return false end
    local c = e:GetClass()
    if c == "lp_herse_pose" then return false end
    return true
end
H.Filtre = filtre

-- sol sous un point (z de référence ± tolérance) → position du sol ou nil
local function sol(p, zRef, haut, bas)
    local tr = util.TraceLine({ start = Vector(p.x, p.y, zRef + haut), endpos = Vector(p.x, p.y, zRef - bas),
        mask = MASK_PLAYERSOLID_BRUSHONLY })
    if not tr.Hit or tr.StartSolid then return nil end
    return tr.HitPos
end
H.Sol = sol

function H.Calculer(ply)
    local c = cfg()
    if not IsValid(ply) or not ply:Alive() then return nil, "Tu dois être en vie." end
    if ply:InVehicle() then return nil, "Pas depuis un véhicule." end
    if not ply:IsOnGround() then return nil, "Tu dois avoir les pieds au sol." end
    local ang = Angle(0, ply:EyeAngles().y, 0)
    local fwd = ang:Forward()
    local pieds = ply:GetPos()
    -- l'espace jusqu'au départ doit être libre (pas à travers un mur)
    local tr0 = util.TraceLine({ start = pieds + VZ * c.Obstacle, endpos = pieds + fwd * c.Devant + VZ * c.Obstacle, filter = filtre, mask = MASK_SOLID })
    if tr0.Hit then return nil, "Pas assez de place devant toi." end
    local origine = sol(pieds + fwd * c.Devant, pieds.z, 24, 40)
    if not origine then return nil, "Pas de sol devant toi." end
    -- longueur libre à hauteur de trottoir
    local maxLong = c.MaxBatons * c.Pas
    local tr = util.TraceHull({ start = origine + VZ * c.Obstacle, endpos = origine + VZ * c.Obstacle + fwd * maxLong,
        mins = Vector(-1, -1, -1), maxs = Vector(1, 1, 1), filter = filtre, mask = MASK_SOLID })
    if tr.StartSolid then return nil, "Pas assez de place devant toi." end
    local libre = tr.Fraction * maxLong
    -- bâtons qui tiennent dans l'espace libre, posés sur un sol continu
    local n, zPrec = 0, origine.z
    for i = 0, c.MaxBatons - 1 do
        local debut = i * c.Pas
        local fin = debut + c.LongueurBaton
        if fin > libre then break end
        local s1 = sol(origine + fwd * debut, zPrec, c.Marche, c.Marche)
        local s2 = sol(origine + fwd * fin, zPrec, c.Marche, c.Marche)
        if not s1 or not s2 or math.abs(s2.z - s1.z) > c.Marche then break end
        zPrec = s2.z
        n = i + 1
    end
    if n < 1 then return nil, "Pas assez de place pour dérouler la herse." end
    return origine, ang, n
end

-- distance (2D) d'un point à l'axe d'une herse posée (0 → longueur)
function H.DistanceAxe(ent, p)
    local lp = WorldToLocal(p, angle_zero, ent:GetPos(), ent:GetAngles())
    local long = ent:GetBatons() * cfg().Pas
    local x = math.Clamp(lp.x, 0, long)
    return math.sqrt((lp.x - x) ^ 2 + lp.y ^ 2), lp
end

-- longueur déjà déroulée (s'allonge pendant Deploiement secondes)
function H.Deroule(ent, t)
    local c = cfg()
    local k = math.Clamp(((t or CurTime()) - ent:GetDebut()) / c.Deploiement, 0, 1)
    return k, ent:GetBatons() * c.Pas * k
end

