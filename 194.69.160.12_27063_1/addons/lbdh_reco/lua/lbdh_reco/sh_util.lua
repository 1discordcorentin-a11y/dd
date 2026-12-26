-- oink.industries
-- lua source: addons/lbdh_reco/lua/lbdh_reco/sh_util.lua
LBDH_Reco = LBDH_Reco or {}

local C = LBDH_Reco.Config

--[[---------------------------------------------------------------------------
    Camps
-----------------------------------------------------------------------------]]

-- Camp d'un joueur : "US", "ALL", ou nil (staff, jobs sans side).
function LBDH_Reco.GetSide(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end

    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job and job.side or nil
end

function LBDH_Reco.SameSide(a, b)
    local sa, sb = LBDH_Reco.GetSide(a), LBDH_Reco.GetSide(b)
    return sa ~= nil and sa == sb
end

function LBDH_Reco.IsEnemy(a, b)
    local sa, sb = LBDH_Reco.GetSide(a), LBDH_Reco.GetSide(b)
    return sa ~= nil and sb ~= nil and sa ~= sb
end

--[[---------------------------------------------------------------------------
    Éligibilité au marquage
-----------------------------------------------------------------------------]]

function LBDH_Reco.CanMark(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return false end

    if C.AllowedUserGroups[ply:GetUserGroup()] then return true end

    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    if not job then return false end

    if C.AllowedSpecialityGroups[job.specialityGroup or ""] then return true end
    if C.AllowedJobCommands[job.command or ""] then return true end

    return false
end

--[[---------------------------------------------------------------------------
    Cibles
-----------------------------------------------------------------------------]]

local vehiclePrefixes = { "gred_", "lvs_", "sim_fphys", "prop_vehicle" }

-- Vrai pour les bases de véhicules utilisées sur le serveur (simfphys,
-- Gredwitch, LVS) et pour tout véhicule moteur classique.
function LBDH_Reco.IsVehicleEnt(ent)
    if not IsValid(ent) or ent:IsPlayer() then return false end

    if ent:IsVehicle() then return true end
    if ent.LVS or ent.IsSimfphysCar or ent.IsSimfphysVehicle then return true end
    if ent.IsGBTank or ent.IsGBVehicle or ent.IsGredEnt then return true end
    if simfphys and simfphys.IsCar and simfphys.IsCar(ent) then return true end

    local class = ent:GetClass() or ""
    for _, prefix in ipairs(vehiclePrefixes) do
        if string.StartWith(class, prefix) then return true end
    end

    return false
end

-- Conducteur d'un véhicule, quelle que soit la base. nil si vide.
function LBDH_Reco.GetVehicleDriver(ent)
    if not IsValid(ent) then return nil end

    if isfunction(ent.GetDriver) then
        local drv = ent:GetDriver()
        if IsValid(drv) and drv:IsPlayer() then return drv end
    end

    -- Bases où le joueur occupe un siège enfant du véhicule.
    for _, child in ipairs(ent:GetChildren()) do
        if IsValid(child) and child:IsVehicle() then
            local drv = child:GetDriver()
            if IsValid(drv) and drv:IsPlayer() then return drv end
        end
    end

    return nil
end

-- PrintName d'entités de base, jamais le vrai nom du véhicule.
local placeholderNames = {
    -- simfphys laisse cette blague sur gmod_sent_vehicle_fphysics_base :
    -- TOUS ses véhicules en héritent tant qu'on ne passe pas par le registre.
    ["Comedy Effect"] = true,
}

local nameFields = { "PrintName", "PrintNameShort", "VehicleName" }

-- Nom lisible d'un véhicule, pour l'étiquette du repère.
function LBDH_Reco.VehicleName(ent)
    if not IsValid(ent) then return "Véhicule" end

    -- simfphys : l'entité ne retient que la clé de sa liste de spawn, le vrai
    -- nom vit dans le registre. GetSpawn_List est une NetworkVar, donc lisible
    -- côté client comme serveur.
    if isfunction(ent.GetSpawn_List) then
        local entry = (list.Get("simfphys_vehicles") or {})[ent:GetSpawn_List() or ""]
        if entry and isstring(entry.Name) and entry.Name ~= "" then return entry.Name end
    end

    for _, field in ipairs(nameFields) do
        local name = ent[field]
        if isstring(name) and name ~= "" and not placeholderNames[name] then return name end
    end

    local class = ent:GetClass() or ""
    for _, v in pairs(list.Get("Vehicles") or {}) do
        if v.Class == class and isstring(v.Name) then return v.Name end
    end

    return "Véhicule"
end

--[[---------------------------------------------------------------------------
    Acquisition de cible

    Partagé : le serveur s'en sert pour valider un marquage, le client pour
    savoir quelle entité entourer de rouge. Les deux doivent désigner
    exactement la même cible, sans quoi le liseré mentirait.
-----------------------------------------------------------------------------]]

function LBDH_Reco.Classify(ent)
    if not IsValid(ent) then return nil end
    -- LBDH entr : une cible cachée d'exercice n'est jamais une cible de marquage (pas de liseré qui la trahirait)
    if ent.LBDH_ENTR_Cachee then return nil end
    if ent:IsPlayer() then return ent:Alive() and "infantry" or nil end
    if LBDH_Reco.IsVehicleEnt(ent) then return "vehicle" end
    return nil
end

--[[
    Type de cible si `scout` a le droit de la marquer, nil sinon.

    Le filtre de camp vit ici, et pas seulement dans TryMark : sans ça,
    l'accrochage peut préférer un allié à un ennemi tout proche, et le liseré
    rouge surligne les siens avant d'annoncer un refus. On ne doit pas pouvoir
    repérer ses alliés, ni même croire qu'on est en train de le faire.
]]
function LBDH_Reco.TargetKind(scout, ent)
    local kind = LBDH_Reco.Classify(ent)
    if not kind then return nil end

    if kind == "infantry" then
        if not LBDH_Reco.IsEnemy(scout, ent) then return nil end
        return kind
    end

    -- Véhicule : on se fie au camp du conducteur. Un blindé vide reste
    -- marquable, aucun camp ne peut lui être attribué.
    local driver = LBDH_Reco.GetVehicleDriver(ent)
    if IsValid(driver) and LBDH_Reco.SameSide(scout, driver) then return nil end

    return kind
end

local function VisibleFrom(start, ent, filter)
    local tr = util.TraceLine({
        start  = start,
        endpos = ent:WorldSpaceCenter(),
        filter = { filter, ent },
        mask   = MASK_SHOT,
    })
    return tr.Fraction >= 1 or tr.Entity == ent
end

-- Renvoie l'entité ennemie visée : soit celle directement sous le réticule,
-- soit la cible valide la plus proche du point visé (accrochage à SnapRadius).
-- Les alliés n'en sont jamais une.
function LBDH_Reco.FindTarget(ply)
    if not IsValid(ply) then return nil end

    local start = ply:EyePos()

    local tr = util.TraceLine({
        start  = start,
        endpos = start + ply:GetAimVector() * C.MaxRange,
        filter = ply,
        mask   = MASK_SHOT,
    })

    if LBDH_Reco.TargetKind(ply, tr.Entity) then return tr.Entity end

    local best, bestDist
    for _, ent in ipairs(ents.FindInSphere(tr.HitPos, C.SnapRadius)) do
        if ent ~= ply and LBDH_Reco.TargetKind(ply, ent) and VisibleFrom(start, ent, ply) then
            local dist = ent:WorldSpaceCenter():DistToSqr(tr.HitPos)
            if not bestDist or dist < bestDist then best, bestDist = ent, dist end
        end
    end

    return best
end

