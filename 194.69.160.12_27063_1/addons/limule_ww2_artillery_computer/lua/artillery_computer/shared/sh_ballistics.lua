-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/shared/sh_ballistics.lua
--[[ Calculateur d'Artillerie — balistique partagée (client ET serveur).
     Toutes les maths de tir vivent ici : le client affiche exactement ce que le
     serveur valide, donc plus de divergence possible entre l'aperçu et le tir.

     Modèle conservé à l'identique de la v1 : trajectoire plongeante, la portée
     maximale correspond à 45° d'élévation, et
         portee(elev) = portee_max * sin( 2 * (90 - elev) )
     ce qui s'inverse exactement en
         elev(portee) = 90 - asin( portee / portee_max ) / 2  ]]

ArtilleryComputer = ArtilleryComputer or {}
ArtilleryComputer.Ballistics = ArtilleryComputer.Ballistics or {}

local B = ArtilleryComputer.Ballistics

-- Unités ---------------------------------------------------------------------

B.MetersPerUnit = 0.01905
B.UnitsPerMeter = 1 / 0.01905

-- Bornes d'élévation exploitables (45° = portée max, 89° = tir quasi vertical).
B.MinElevation = 45
B.MaxElevation = 89

-- Tolérance de comparaison de portée, en unités source (~1 cm). Absorbe les
-- arrondis flottants du couple mètres <-> unités : sans elle, une cible posée
-- pile sur la portée maximale bascule aléatoirement en « hors de portée ».
B.Epsilon = 0.5

function B.ToMeters(units)  return units * B.MetersPerUnit end
function B.ToUnits(meters)  return meters * B.UnitsPerMeter end

-- Plus grand nombre entier de mètres tenant dans `units`. Le petit epsilon
-- rattrape les allers-retours flottants (120 m -> 6299,21 u -> 119,999… m).
function B.FloorMeters(units)
    return math.floor(B.ToMeters(units) + 1e-4)
end

-- Configuration --------------------------------------------------------------

local function classOf(gunOrClass)
    if isstring(gunOrClass) then return gunOrClass end
    if IsValid(gunOrClass) then return gunOrClass:GetClass() end
    return nil
end

-- Accepte une entité ou une classe. Retourne nil si la pièce n'est pas reliée.
-- Une pièce encore inconnue est classée à la volée : d'abord d'après l'entité
-- elle-même (elle porte EmplacementType), sinon d'après sa définition.
function B.GetGunConfig(gunOrClass)
    local class = classOf(gunOrClass)
    if not class then return nil end

    local CFG = ArtilleryComputer.Config
    local ranges = CFG and CFG.ArtilleryRanges
    if not ranges then return nil end

    local cfg = ranges[class]
    if cfg then return cfg end
    if CFG.Rejected and CFG.Rejected[class] and not IsValid(gunOrClass) then return nil end

    local def = IsValid(gunOrClass) and gunOrClass or nil
    if (not def or def.EmplacementType == nil) and scripted_ents then
        local stored = scripted_ents.GetStored and scripted_ents.GetStored(class)
        local candidate = stored and stored.t
        if (not istable(candidate) or candidate.EmplacementType == nil) and scripted_ents.Get then
            candidate = scripted_ents.Get(class) or candidate
        end
        if istable(candidate) and (not def or candidate.EmplacementType ~= nil) then def = candidate end
    end

    return CFG.Register(class, def)
end

function B.IsSupported(gunOrClass)
    return B.GetGunConfig(gunOrClass) ~= nil
end

-- "Cannon" ou "Mortar" (repli : "Cannon").
function B.GetKind(gunOrClass)
    local cfg = B.GetGunConfig(gunOrClass)
    return cfg and cfg.Kind or "Cannon"
end

-- Badge affiché dans la console ("OBUSIER", "MORTIER", …).
function B.GetGunLabel(gunOrClass)
    local cfg = B.GetGunConfig(gunOrClass)
    if cfg and cfg.Label then return cfg.Label end
    local kinds = ArtilleryComputer.Config and ArtilleryComputer.Config.Kinds
    local kind = kinds and kinds[B.GetKind(gunOrClass)]
    return kind and kind.Label or "CANON"
end

function B.GetGunName(gunOrClass)
    local class = classOf(gunOrClass)
    if not class then return "CANON INCONNU" end

    local names = ArtilleryComputer.Config and ArtilleryComputer.Config.GunNames
    if names and names[class] then return names[class] end

    -- Le PrintName de l'entité, sans son préfixe de pack.
    if IsValid(gunOrClass) and isstring(gunOrClass.PrintName) then
        local name = gunOrClass.PrintName:gsub("^%s*%[EMP%]%s*", "")
        if name ~= "" then return name end
    end

    -- Repli : "gred_emp_lefh18" -> "LEFH18"
    return string.upper((string.gsub(class, "^gred_emp_", "")))
end

-- Portée ---------------------------------------------------------------------

-- Portée maximale en unités source.
function B.GetMaxRange(gun)
    local cfg = B.GetGunConfig(gun)
    if cfg and cfg.Range then return B.ToUnits(cfg.Range) end
    if not IsValid(gun) then return 50000 end

    -- Repli : déduction depuis la vitesse initiale la plus élevée du canon.
    local maxVel = 0
    if istable(gun.AmmunitionTypes) then
        for _, ammo in pairs(gun.AmmunitionTypes) do
            local v = istable(ammo) and tonumber(ammo.MuzzleVelocity)
            if v and v > maxVel then maxVel = v end
        end
    end
    if maxVel <= 0 then return 50000 end

    -- R = v² / g, avec g = 600 u/s² converti en m/s².
    local g = 600 * B.MetersPerUnit
    return B.ToUnits((maxVel * maxVel) / g)
end

-- Portée minimale exploitable (élévation maximale), en unités source.
function B.GetMinRange(maxRangeUnits)
    return B.ElevationToRange(B.MaxElevation, maxRangeUnits)
end

-- Rayon de dispersion attendu à `distUnits`, en unités source.
function B.GetSpread(gun, distUnits)
    local cfg = B.GetGunConfig(gun)
    if not cfg then return 0 end
    return math.max(distUnits * (cfg.SpreadMult or 0), cfg.SpreadMin or 0)
end

-- Conversions portée <-> élévation -------------------------------------------

-- Élévation (°) à afficher au servant pour atteindre `distUnits`.
function B.RangeToElevation(distUnits, maxRangeUnits)
    if not maxRangeUnits or maxRangeUnits <= 0 then return B.MinElevation end
    local ratio = math.Clamp(distUnits / maxRangeUnits, 0, 1)
    return 90 - (math.deg(math.asin(ratio)) / 2)
end

-- Distance atteinte (unités) pour une élévation donnée (°).
function B.ElevationToRange(elevation, maxRangeUnits)
    if not maxRangeUnits or maxRangeUnits <= 0 then return 0 end
    local a = 90 - math.Clamp(elevation, B.MinElevation, 90)
    return maxRangeUnits * math.sin(math.rad(2 * a))
end

-- Géométrie ------------------------------------------------------------------

function B.Distance2D(a, b)
    local dx, dy = a.x - b.x, a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end

-- Azimut monde (°) du canon vers un point.
function B.GetAzimuth(fromPos, toPos)
    return math.deg(math.atan2(toPos.y - fromPos.y, toPos.x - fromPos.x))
end

-- Point d'impact théorique pour un azimut monde et une distance (unités).
function B.ProjectTarget(gunPos, azimuthDeg, distUnits)
    local rad = math.rad(azimuthDeg)
    return Vector(
        gunPos.x + math.cos(rad) * distUnits,
        gunPos.y + math.sin(rad) * distUnits,
        gunPos.z
    )
end

-- Traverse -------------------------------------------------------------------

-- Retourne baseYaw, minYaw, maxYaw (tous absolus, en degrés) et is360.
function B.GetTraverse(gun)
    if not IsValid(gun) then return 0, -180, 180, true end

    local hull = gun.GetHull and gun:GetHull()
    local baseYaw = (IsValid(hull) and hull:GetAngles() or gun:GetAngles()).y

    local minRot, maxRot = gun.MinRotation, gun.MaxRotation
    if not minRot or not maxRot then
        return baseYaw, baseYaw - 180, baseYaw + 180, true
    end

    local fov = math.abs(maxRot.y - minRot.y)
    return baseYaw, baseYaw + minRot.y, baseYaw + maxRot.y, fov >= 359
end

-- Test de traverse, identique côté client et serveur.
function B.IsInTraverse(gun, targetPos)
    if not IsValid(gun) then return false end
    if not gun.MinRotation or not gun.MaxRotation then return true end

    local hull = gun.GetHull and gun:GetHull()
    if not IsValid(hull) then return true end

    local localAng = hull:WorldToLocalAngles((targetPos - gun:GetPos()):Angle())
    localAng:Normalize()

    return localAng.y >= gun.MinRotation.y and localAng.y <= gun.MaxRotation.y
end

-- Validation d'une solution --------------------------------------------------

-- Codes retournés : "OK" · "NO_GUN" · "NOT_SUPPORTED" · "TRAVERSE" · "RANGE" · "TOO_CLOSE"
-- `rangeBuffer` (défaut 1) est la marge de tolérance appliquée à la portée max.
function B.Evaluate(gun, targetPos, rangeBuffer)
    if not IsValid(gun) then return false, "NO_GUN", 0 end

    local distUnits = B.Distance2D(gun:GetPos(), targetPos)

    if not B.IsInTraverse(gun, targetPos) then
        return false, "TRAVERSE", distUnits
    end

    local maxRange = B.GetMaxRange(gun) * (rangeBuffer or 1)
    if distUnits > maxRange + B.Epsilon then
        return false, "RANGE", distUnits
    end

    return true, "OK", distUnits
end

