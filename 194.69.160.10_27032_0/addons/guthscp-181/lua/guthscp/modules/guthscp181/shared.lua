-- oink.industries
-- lua source: addons/guthscp-181/lua/guthscp/modules/guthscp181/shared.lua
local guthscp = _G.guthscp
local M = guthscp.modules.guthscp181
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

-- Vérifie que le conteneur peut rouler au sol (Player -> boolean).
function M.can_roll(ply)
    local now = CurTime()
    return ply:GetMoveType() == MOVETYPE_WALK and ply:OnGround() and not ply:InVehicle()
        and not ply:IsFrozen() and not (ply.isArrested and ply:isArrested())
        and ply:GetNW2Float("LD.SCP.Stone", 0) <= now and ply:GetNW2Float("LD.SCP.Down", 0) <= now
end

-- Libère l'orientation figée du conteneur (Player -> nil).
function M.clear_free_look(ply)
    if ply.LDSCP181LookYaw == nil then return end
    ply.LDSCP181LookYaw = nil
    if SERVER then ply:SetNW2Bool("LD.SCP181.FreeLook", false) end
end

local directionalButtons = bit.bor(IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT, IN_JUMP, IN_ATTACK, IN_RELOAD)

-- Fige uniquement le corps pendant le maintien du CD à l'arrêt, sans modifier la visée (Player, CUserCmd -> nil).
hook.Add("StartCommand", "LD.SCP181.FreeLook", function(ply, cmd)
    local weapon = ply:GetActiveWeapon()
    if not cmd:KeyDown(IN_ATTACK2) or not IsValid(weapon) or weapon:GetClass() ~= M.spec.weapon
        or R.module(weapon) ~= M or not M.can_roll(ply) or ply:GetVelocity():LengthSqr() > 100
        or bit.band(cmd:GetButtons(), directionalButtons) ~= 0
        or weapon:GetNW2Float("LD.SCP.CastEnd", 0) > CurTime()
        or weapon:GetNW2Float("LD.SCP.SequenceUntil", 0) > CurTime() then
        M.clear_free_look(ply)
        return
    end
    if ply.LDSCP181LookYaw ~= nil then return end
    ply.LDSCP181LookYaw = CLIENT and ply:GetRenderAngles().y or ply:EyeAngles().y
    if SERVER then
        ply:SetNW2Float("LD.SCP181.LookYaw", ply.LDSCP181LookYaw)
        ply:SetNW2Bool("LD.SCP181.FreeLook", true)
    end
end)

hook.Remove("SetupMove", "LD.SCP181.Escape")
if CLIENT then hook.Remove("PrePlayerDraw", "LD.SCP181.HideOwner") end

-- Coupe les pas prédits et ceux du serveur indépendamment du SWEP tenu (Player -> boolean?).
hook.Add("PlayerFootstep", "LD.SCP181.NoFootsteps", function(ply)
    if ply:Team() == _G[M.spec.team] then return true end
end)

local animatedBin = "models/lockdown/scp181_fr/scp181_fr.mdl"
M.binModel = animatedBin
local soundRoot = "lockdown/scp181_fr/"
if SERVER then
    resource.AddFile(animatedBin)
    for _, name in ipairs({"roll", "gobble1", "gobble2", "gobble3", "gobble4", "burp"}) do
        resource.AddFile("sound/" .. soundRoot .. name .. ".wav")
    end
    for _, material in ipairs({"olive", "trim", "steel", "rubber", "pit", "ivory", "tongue", "groove", "edge"}) do
        local path = "materials/models/lockdown/scp181_fr/" .. material
        resource.AddFile(path .. ".vmt")
        resource.AddFile(path .. ".vtf")
        if material ~= "pit" then
            resource.AddFile(path .. "_normal.vtf")
            resource.AddFile(path .. "_exponent.vtf")
        end
    end
end

-- Temps commun de la prise, en secondes. Après une charge, le couvercle est déjà ouvert.
M.absorbDuration = 3.12
M.burpAt = 2.2
M.absorbSkip = 0.1

-- Le couvercle se soulève au premier accent, rebondit puis retombe (number -> number).
function M.burp_cycle(t)
    if t < 0 or t >= 0.82 then return 0 end
    if t < 0.16 then return t / 0.16 end
    if t < 0.43 then return 1 - 0.65 * (t - 0.16) / 0.27 end
    if t < 0.59 then return 0.35 + 0.25 * (t - 0.43) / 0.16 end
    return 0.6 * (0.82 - t) / 0.23
end

-- Joue un WAV mono à la position du porteur, selon les réglages Guth (Entity, string, number, number -> CSoundPatch?).
local function play_sample(ent, name, pitch, volume)
    local patch = CreateSound(ent, soundRoot .. name .. ".wav")
    if not patch then return end
    patch:SetSoundLevel(R.option(M, "sound_level"))
    patch:PlayEx(R.option(M, "sound_volume") * volume, pitch)
    return patch
end

-- Arrête aussi les sons en cours au rangement, à la mort ou à la fin du test (table -> nil).
function M.stop_bin_audio(state)
    if state.rollPatch then state.rollPatch:Stop() end
    if state.mealPatch then state.mealPatch:Stop() end
    state.rollPatch, state.nextRoll, state.rollPitch, state.mealPatch, state.mealCue = nil, nil, nil, nil, nil
end

-- Horloge commune au serveur et au test local, sans minuterie après interruption.
-- (table, Entity, boolean, boolean, number?, number -> nil)
function M.bin_audio(state, ent, rolling, fast, t, speed)
    if not R.option(M, "sounds_enabled") or R.option(M, "sound_volume") <= 0 then
        M.stop_bin_audio(state)
        return
    end
    local pitch = math.Clamp(math.floor(R.option(M, "sound_pitch") * speed + 0.5), 30, 200)
    if rolling then
        local rpm = math.min(220, fast and math.floor(pitch * 1.18) or pitch)
        if not state.nextRoll or CurTime() >= state.nextRoll or state.rollPitch ~= rpm then
            if state.rollPatch then state.rollPatch:Stop() end
            state.rollPatch = play_sample(ent, "roll", rpm, fast and 0.95 or 0.63)
            state.rollPitch = rpm
            state.nextRoll = CurTime() + 200 / rpm
        end
    elseif state.nextRoll then
        if state.rollPatch then state.rollPatch:Stop() end
        state.rollPatch, state.nextRoll, state.rollPitch = nil, nil, nil
    end
    local cue
    if t and t >= 0.34 and t < M.burpAt then cue = "gobble" end
    if t and t >= M.burpAt and t < M.absorbDuration then cue = "burp" end
    if cue == state.mealCue then return end
    if state.mealPatch then state.mealPatch:Stop() end
    state.mealCue, state.mealPatch = cue, nil
    if cue then
        local sample = cue == "gobble" and ("gobble" .. math.random(4)) or "burp"
        state.mealPatch = play_sample(ent, sample, pitch, 1)
    end
end

-- Recale la langue sur la levée, la bascule et la disparition des pieds (number -> number).
function M.absorb_cycle(t)
    if t <= 0.1 then return math.max(t, 0) / 0.6 end
    if t < 0.34 then return 1/6 + (0.46 - 1/6) * (t - 0.1) / 0.24 end
    if t < 0.55 then return 0.46 + 0.07 * (t - 0.34) / 0.21 end
    if t < 1.15 then return 0.53 + 0.24 * (t - 0.55) / 0.6 end
    if t < 1.8 then return 0.77 end
    return math.min(1, 0.77 + 0.23 * (t - 1.8) / 0.2)
end

-- Choisit la séquence et sa position normalisée à partir du temps serveur (Player -> string, number?).
local function bin_sequence(ply)
    local now = CurTime()
    local phase = ply:GetNW2String("LD.SCP181.Phase", "")
    local duration = ply:GetNW2Float("LD.SCP181.Duration", 0)
    local elapsed = now - ply:GetNW2Float("LD.SCP181.Start", 0)
    if phase ~= "" and duration > 0 and elapsed < duration + 0.12 then
        if phase == "absorb" or phase == "absorb_charge" then
            local t = elapsed + (phase == "absorb_charge" and M.absorbSkip or 0)
            if t >= M.burpAt then return "windup", M.burp_cycle(t - M.burpAt) end
            return "swallow", M.absorb_cycle(t)
        end
        local cycle = math.Clamp(elapsed / duration, 0, 1)
        -- La charge finit ouverte. La sixième image de swallow correspond à cette pose.
        if phase == "capture" then return "swallow", (1 + cycle * 5) / 6 end
        if phase == "cancel" then return "recover", 0.64 + cycle * 0.36 end
        return phase, cycle
    end
    if ply:GetNW2Bool("LD.SCP181.Ambush", false) then return "ambush", 0 end
    if ply:GetNW2Float("LD.SCP181.EscapeUntil", 0) > now then return "escape" end
    local v = ply:GetVelocity()
    if ply:OnGround() and v.x * v.x + v.y * v.y > 16 then return "move" end
    return "idle"
end

-- Laisse le moteur changer de séquence uniquement quand l'état change (Player -> number?, number?).
hook.Add("CalcMainActivity", "LD.SCP181.Activity", function(ply)
    if ply:Team() ~= _G[M.spec.team] or ply:GetModel() ~= animatedBin then return end
    local name = bin_sequence(ply)
    local sequence = ply:LookupSequence(name)
    if sequence >= 0 then return -1, sequence end
end)

-- Les boucles avancent librement, les actions suivent l'horloge réseau (Player -> boolean?).
hook.Add("UpdateAnimation", "LD.SCP181.Cycle", function(ply)
    if ply:Team() ~= _G[M.spec.team] or ply:GetModel() ~= animatedBin then return end
    local _, cycle = bin_sequence(ply)
    ply:SetPlaybackRate(cycle and 0 or 1)
    if cycle then ply:SetCycle(cycle) end
    return true
end)

