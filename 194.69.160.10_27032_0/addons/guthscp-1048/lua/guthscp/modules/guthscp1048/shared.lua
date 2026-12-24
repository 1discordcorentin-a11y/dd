-- oink.industries
-- lua source: addons/guthscp-1048/lua/guthscp/modules/guthscp1048/shared.lua
local guthscp = _G.guthscp
local M = guthscp.modules.guthscp1048
guthscp.ld_sweps = guthscp.ld_sweps or {modules = {}, version = 2}
local R = guthscp.ld_sweps
R.modules[M.spec.weapon] = M

if not R.shared_ready then
    R.shared_ready = true

    -- Lit une option native du module avec ses bornes serveur (Module, string -> any).
    function R.option(module, key)
        local meta = module.options[key]
        if not meta then return nil end
        local value = (guthscp.configs[module.id] or {})[key]
        if value == nil then value = meta.default end
        if meta.type == "Number" then return math.Clamp(tonumber(value) or meta.default, meta.min, meta.max) end
        if meta.type == "Bool" then return value == true end
        return value
    end

    -- Identifie un SCP via le metier ou la configuration GuthSCP (Entity -> boolean).
    function R.is_scp(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        local job = RPExtraTeams and RPExtraTeams[ply:Team()]
        if job and job.category == "SCP" then return true end
        return guthscp.is_scp(ply)
    end

    -- Verifie activation, vie et metier ; les porteurs infectes sont marques uniquement par le serveur (Weapon -> Module|nil).
    function R.module(weapon)
        if not IsValid(weapon) then return end
        local module = R.modules[weapon:GetClass()]
        local ply = weapon:GetOwner()
        if not module or not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
        if not R.option(module, "enabled") then return end
        local carrier = SERVER and weapon.LDParasiteCarrier or CLIENT and weapon:GetNW2Bool("LD.SCP.Carrier", false)
        local teamID = _G[module.spec.team]
        local unassigned = module.spec.allow_without_team and teamID == nil
        if R.option(module, "restrict_jobs") and RPExtraTeams and not unassigned and ply:Team() ~= teamID and not carrier and not weapon.LDAnomalyCarrier then return end
        return module
    end

    -- Teste une cible hostile sans ignorer les protections du gamemode (Module, Player, Entity -> boolean).
    function R.hostile(module, ply, target)
        if not IsValid(target) or target == ply or not guthscp.world.is_living_entity(target) or target:Health() <= 0 then return false end
        if target:IsPlayer() and (not target:Alive() or target:HasGodMode()) then return false end
        if R.option(module, "ignore_scps") and R.is_scp(target) then return false end
        if target:IsPlayer() and (R.option(module, "ignore_teams") or {})[guthscp.get_team_keyname(target:Team())] then return false end
        if target:IsPlayer() and (R.option(module, "immune_models") or {})[string.lower(target:GetModel() or "")] then return false end
        return true
    end

    -- Reduit la vitesse d'une operation ou interdit les mouvements d'un etat temporaire (Player, MoveData, UserCmd -> nil).
    hook.Add("SetupMove", "LD.SCP.Move", function(ply, move, cmd)
        if ply:GetNW2Float("LD.SCP.Stone", 0) > CurTime() then
            move:SetMaxClientSpeed(0) move:SetVelocity(vector_origin) cmd:ClearMovement()
            move:SetOrigin(ply:GetNW2Vector("LD.SCP.StoneAnchor", ply:GetPos()))
            return
        end
        if ply:GetNW2Float("LD.SCP.Down", 0) > CurTime() then
            move:SetMaxClientSpeed(0) move:SetVelocity(vector_origin) cmd:ClearMovement()
            move:SetOrigin(ply:GetNW2Vector("LD.SCP.DownAnchor", ply:GetPos()))
            return
        end
        local weapon = ply:GetActiveWeapon()
        local module = R.module(weapon)
        if not module then return end
        local now = CurTime()
        if ply:GetNW2Float("LD.SCP.Down", 0) > now or weapon:GetNW2Bool("LD.SCP.Vanished", false) then
            move:SetMaxClientSpeed(0)
            move:SetVelocity(vector_origin)
            move:SetOrigin(weapon:GetNW2Vector("LD.SCP.Anchor", ply:GetPos()))
            cmd:ClearMovement()
            return
        end
        if weapon:GetNW2Float("LD.SCP.CastEnd", 0) > now then
            move:SetMaxClientSpeed(move:GetMaxClientSpeed() * R.option(module, "channel_move_scale"))
        end
        if module.spec.id == "149" and R.option(module, "flight_enabled") and not ply:InVehicle() and ply:GetMoveType() == MOVETYPE_WALK then
            local forward = ply:EyeAngles():Forward()
            local right = ply:EyeAngles():Right()
            local velocity = forward * move:GetForwardSpeed() + right * move:GetSideSpeed()
            local vertical = (cmd:KeyDown(IN_JUMP) and 1 or 0) - (cmd:KeyDown(IN_DUCK) and 1 or 0)
            local speed = R.option(module, "flight_speed")
            if velocity:LengthSqr() > speed * speed then velocity = velocity:GetNormalized() * speed end
            velocity.z = velocity.z + vertical * R.option(module, "flight_speed")
            move:SetVelocity(velocity)
        end
    end)
    hook.Add("StartCommand", "LD.SCP.DownCommand", function(ply, cmd)
        if ply:GetNW2Float("LD.SCP.Down", 0) > CurTime() or ply:GetNW2Float("LD.SCP.Stone", 0) > CurTime() then cmd:ClearMovement() cmd:ClearButtons() end
    end)
    -- Sequences du modele de SCP-682 ; ne remplace pas l'activite des autres armes (Player -> number|nil, number|nil).
    hook.Add("CalcMainActivity", "LD.SCP.Animation", function(ply)
        local weapon = ply:GetActiveWeapon()
        local module = R.module(weapon)
        if not module or module.spec.id ~= "682" or weapon:GetNW2Float("LD.SCP.SequenceUntil", 0) <= CurTime() then return end
        local sequence = weapon:GetNW2Int("LD.SCP.Sequence", -1)
        if sequence < 0 or sequence >= ply:GetSequenceCount() then return end
        local start = weapon:GetNW2Float("LD.SCP.SequenceStart", 0)
        if ply.LDSCPLastAnimation ~= start then ply.LDSCPLastAnimation = start ply:SetCycle(0) end
        return -1, sequence
    end)
    hook.Add("PlayerStepSoundTime", "LD.SCP.ReptileStep", function(ply)
        local module = R.module(ply:GetActiveWeapon())
        if module and module.spec.id == "682" then return R.option(module, "step_interval") end
    end)
    hook.Add("PlayerFootstep", "LD.SCP.ReptileStep", function(ply)
        local module = R.module(ply:GetActiveWeapon())
        if not module or module.spec.id ~= "682" then return end
        if SERVER then R.sound(module, ply, "step_sounds") R.fx(module, "ThumperDust", ply:GetPos(), 0.4) end
        return true
    end)
end

-- API de detection homogene pour les autres modules (Player -> boolean).
function M.is_scp(ply)
    if CLIENT and ply == nil then ply = LocalPlayer() end
    return IsValid(ply) and IsValid(ply:GetWeapon(M.spec.weapon)) and R.module(ply:GetWeapon(M.spec.weapon)) ~= nil
end

-- Le rechargement de ce fichier peut preceder celui des definitions GuthSCP.
M.spec.actions = {["primary"] = "replicate"}
M.spec.controls = {{["slot"] = "primary", ["key"] = "CG", ["label"] = "Transformer"}}
M.spec.replicas = {
    A = {
        id = "1048",
        name = "SCP-1048-A",
        team = "TEAM_SCP1048",
        weapon = "guthscp_1048_a",
        model = "models/1048/tdyear/tdybrownearpm.mdl",
        actions = {["secondary"] = "replica_wave"},
        controls = {{["slot"] = "secondary", ["key"] = "CD", ["label"] = "Cri"}},
    },
    C = {
        id = "1048",
        name = "SCP-1048-C",
        team = "TEAM_SCP1048",
        weapon = "guthscp_1048_c",
        model = "models/1048_c_pm.mdl",
        actions = {["primary"] = "replica_melee"},
        controls = {{["slot"] = "primary", ["key"] = "CG", ["label"] = "Griffure"}},
    },
}

-- Chaque replique reutilise la configuration du module avec ses propres actions et son HUD.
for _, spec in pairs(M.spec.replicas) do
    R.modules[spec.weapon] = setmetatable({name = spec.name, spec = spec}, {__index = M})
end

-- GuthSCP a besoin du meme filtre des deux cotes avant la synchronisation.
M.filter = M.filter or guthscp.players_filter:new(M.id)

local replicaView = Vector(0, 0, 20)
local replicaMins = Vector(-16, -16, 0)
local replicaMaxs = Vector(16, 16, 22)

-- Capture les deux volumes et les trois hauteurs de vue avant la transformation (Player -> table).
function M.capture_replica_geometry(ply)
    local mins, maxs = ply:GetHull()
    local duckMins, duckMaxs = ply:GetHullDuck()
    return {
        mins = mins,
        maxs = maxs,
        duckMins = duckMins,
        duckMaxs = duckMaxs,
        view = ply:GetViewOffset(),
        duckView = ply:GetViewOffsetDucked(),
        currentView = ply:GetCurrentViewOffset(),
    }
end

-- Applique la geometrie de replique ou restaure celle du joueur (Player, table? -> nil).
function M.set_replica_geometry(ply, saved)
    if saved then
        ply:SetHull(saved.mins, saved.maxs)
        ply:SetHullDuck(saved.duckMins, saved.duckMaxs)
        ply:SetViewOffset(saved.view)
        ply:SetViewOffsetDucked(saved.duckView)
        ply:SetCurrentViewOffset(saved.currentView)
        return
    end
    ply:SetHull(replicaMins, replicaMaxs)
    ply:SetHullDuck(replicaMins, replicaMaxs)
    ply:SetViewOffset(replicaView)
    ply:SetViewOffsetDucked(replicaView)
    ply:SetCurrentViewOffset(replicaView)
end

if CLIENT then
    -- Source ne replique pas les volumes ; le client les applique pour sa prediction.
    hook.Add("Think", "LD.SCP.1048.ReplicaGeometry", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local saved = ply.LD1048ReplicaGeometry
        if ply:Alive() and ply:GetNW2Bool("LD.SCP.1048.ReplicaGeometry", false) then
            if saved then return end
            ply.LD1048ReplicaGeometry = M.capture_replica_geometry(ply)
            M.set_replica_geometry(ply)
        elseif saved then
            ply.LD1048ReplicaGeometry = nil
            M.set_replica_geometry(ply, saved)
        end
    end)
end

