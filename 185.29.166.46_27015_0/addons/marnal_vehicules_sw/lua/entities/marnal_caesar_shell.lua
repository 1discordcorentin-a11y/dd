-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_caesar_shell.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "lvs_bomb"
ENT.PrintName = "Obus artillerie Marnal"
ENT.Spawnable = false
ENT.lvsProjectile = true
if CLIENT then
    function ENT:Think()
    end

    function ENT:Draw()
        self:DrawModel()
    end

    function ENT:OnRemove()
    end
    return
end

local MORTAR_CLASS = "lvs_wheeldrive_marnal_griffon_mepac" -- 120 mm: keeps the smaller burst.

function ENT:Initialize()
    self:SetModel("models/Items/AR2_Grenade.mdl")
    self:SetModelScale(1.8, 0)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self.SpawnTime = CurTime()
    self.Elapsed = 0
end

function ENT:Launch(solution, vehicle, attacker)
    self.Solution = solution
    self.Vehicle = vehicle
    self._attacker = attacker
    self.Mortar = IsValid(vehicle) and vehicle:GetClass() == MORTAR_CLASS
    self.Filter = MarnalCaesar.Filter(vehicle)
    self.Filter[#self.Filter + 1] = self
    local ignore = {}
    for _, entity in ipairs(self.Filter) do ignore[entity] = true end
    self.TraceFilter = function(entity)
        return not ignore[entity] and entity:GetClass() ~= "marnal_caesar_crater"
    end
    self:SetOwner(vehicle)
    self:SetPos(solution.origin)
    self:SetAngles(solution.velocity:Angle())
    self:SetActive(true)
end

local VEHICLE_TRACE_HULL = Vector(10, 10, 10)
local VEHICLE_TRACE_HULL_NEG = Vector(-10, -10, -10)
local WATER_PROBE_OFFSET = Vector(0, 0, 4)
local OCCLUSION_CENTER_OFFSET = Vector(0, 0, 16)
local DEFAULT_IMPACT_NORMAL = Vector(0, 0, 1)
local DEFAULT_IMPACT_DIR = Vector(0, 0, -1)
local DIRECT_BLAST_RADIUS = 45
local FALLOFF_EXPONENT = 1.5
local SELF_PROTECT_FLIGHT_TIME = 0.25

local shellHull = Vector(0, 0, 0)
local shellHullNeg = Vector(0, 0, 0)

local function resolveVehicleRoot(ent)
    if not IsValid(ent) or ent:IsPlayer() or ent:IsNPC() then return nil end

    if isfunction(ent.GetBase) then
        local base = ent:GetBase()

        if IsValid(base) then return base end
    end

    if isfunction(ent.lvsGetVehicle) then
        local veh = ent:lvsGetVehicle()

        if IsValid(veh) then return veh end
    end

    local parent = ent:GetParent()

    if IsValid(parent) and (parent.LVS or parent.LFS) then return parent end

    return ent
end

local function isVehicleTarget(ent)
    if not IsValid(ent) then return false end
    if ent.LVS or ent.LFS then return true end

    return ent:IsVehicle() and ent:GetClass() ~= "prop_vehicle_prisoner_pod"
end

-- Also cap the radius while the old shared config is still cached.
local function pressureRadius(cfg)
    local limit = (ParadoxMRP and ParadoxMRP.MapKey or game.GetMap)() == "rp_highland_marnalrp" and 15 * 52.5 or 15 / 0.0254
    return math.min(cfg.Radius, limit)
end

local function pushDirection(delta)
    return (delta:GetNormalized() + Vector(0, 0, 0.38)):GetNormalized()
end

local function calcBlastRatio(dist, radius, isDirect)
    if isDirect or dist <= DIRECT_BLAST_RADIUS then return 1 end
    if radius <= DIRECT_BLAST_RADIUS then return 0 end

    local frac = math.Clamp((dist - DIRECT_BLAST_RADIUS) / (radius - DIRECT_BLAST_RADIUS), 0, 1)

    return (1 - frac) ^ FALLOFF_EXPONENT
end

local function applyVehicleBlast(base, attacker, inflictor, damage, hitPos, forceVec)
    local dmginfo = DamageInfo()
    dmginfo:SetAttacker(attacker)
    dmginfo:SetInflictor(inflictor)
    dmginfo:SetDamage(damage)
    dmginfo:SetDamageType(DMG_BLAST)
    dmginfo:SetDamagePosition(hitPos)
    dmginfo:SetDamageForce(forceVec)

    base:TakeDamageInfo(dmginfo)
end

local function isBlastOccluded(origin, hitPos, center)
    local primary = util.TraceLine({
        start = origin,
        endpos = hitPos,
        mask = MASK_SOLID_BRUSHONLY,
    })

    if not primary.Hit then return false end

    local fallback = util.TraceLine({
        start = origin,
        endpos = center + OCCLUSION_CENTER_OFFSET,
        mask = MASK_SOLID_BRUSHONLY,
    })

    return fallback.Hit
end

local function damageVehicleTarget(
    shell, base, directBase, tr, blastPos, occlusionOrigin, impactDir, attacker, cfg, blastForce
)
    if base == shell.Vehicle and shell.Elapsed < SELF_PROTECT_FLIGHT_TIME then return end

    local isDirect = base == directBase
    local center = base:LocalToWorld(base:OBBCenter())
    local hitPos = tr.HitPos
    local dist = 0

    if not isDirect then
        local hitTrace = util.TraceHull({
            start = blastPos,
            endpos = center,
            mins = VEHICLE_TRACE_HULL_NEG,
            maxs = VEHICLE_TRACE_HULL,
            whitelist = true,
            ignoreworld = true,
            filter = {base},
        })

        hitPos = hitTrace.Hit and hitTrace.Entity == base and hitTrace.HitPos or center
        dist = hitPos:Distance(blastPos)

        if dist >= pressureRadius(cfg) then return end
        if isBlastOccluded(occlusionOrigin, hitPos, center) then return end
    end

    local ratio = calcBlastRatio(dist, pressureRadius(cfg), isDirect)
    local damage = math.min(cfg.VehicleDamage or 800, 800) * ratio
    local forceDir = impactDir

    if not isDirect then
        local radial = hitPos - blastPos

        if radial:LengthSqr() <= 0.001 then
            radial = center - blastPos
        end

        if radial:LengthSqr() > 0.001 then
            forceDir = radial:GetNormalized()
        end
    end

    -- Keep the penetration direction for LVS. Move the chassis outward separately.
    applyVehicleBlast(base, attacker, shell, damage, hitPos, forceDir * (blastForce * math.sqrt(ratio)))
    if not IsValid(base) then return end
    local phys = base:GetPhysicsObject()
    if IsValid(phys) and phys:IsMotionEnabled() then
        local impulse = math.min(phys:GetMass() * 115, 160000) * ratio
        phys:ApplyForceCenter(pushDirection(center - blastPos) * impulse)
    end
end

local function damageVehiclesInBlast(shell, tr, blastPos, normal, impactDir, attacker, cfg, blastForce)
    local occlusionOrigin = blastPos + normal * 8
    local directBase = resolveVehicleRoot(tr.Entity)
    local seen = {}

    if isVehicleTarget(directBase) then
        seen[directBase] = true
        damageVehicleTarget(
            shell, directBase, directBase, tr, blastPos, occlusionOrigin, impactDir, attacker, cfg, blastForce
        )
    end

    for _, ent in ipairs(ents.FindInSphere(blastPos, pressureRadius(cfg))) do
        local base = resolveVehicleRoot(ent)

        if base and not seen[base] and isVehicleTarget(base) then
            seen[base] = true
            damageVehicleTarget(
                shell, base, directBase, tr, blastPos, occlusionOrigin, impactDir, attacker, cfg, blastForce
            )
        end
    end
end

local function pushPlayer(ply, delta, lift)
    -- Let the medical system finish changing the hull or creating the arrest ragdoll.
    local oldPos = ply:GetPos()
    timer.Simple(0.08, function()
        if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or ply:HasGodMode() then return end
        if ply:GetPos():Distance(oldPos) > 180 then return end
        local body = ply:GetNW2Entity("MarnalMedical.Corpse")
        if IsValid(body) and body.MarnalMedicalOwner == ply then
            for i = 0, body:GetPhysicsObjectCount() - 1 do
                local phys = body:GetPhysicsObjectNum(i)
                if IsValid(phys) and phys:IsMotionEnabled() then phys:AddVelocity(delta) end
            end
        elseif ply:GetMoveType() == MOVETYPE_WALK and not ply:IsFrozen() then
            -- Grounded players lose any upward speed, then friction eats the push.
            if lift and delta.z >= 120 then ply:SetGroundEntity(NULL) end
            ply:SetVelocity(delta)
        end
    end)
end

local function applyPressure(target, shell, attacker, point, direction, strength, kind)
    local info = DamageInfo()
    info:SetAttacker(attacker)
    info:SetInflictor(shell)
    info:SetDamage(math.min(MarnalCaesar.Config.Damage, 75) * strength)
    info:SetDamageType(kind)
    info:SetDamagePosition(point)
    info:SetDamageForce(direction * (1200 * strength))
    target:TakeDamageInfo(info)
end

-- Thrown off the feet close in, shoved further out.
local function blastWave(delta, strength, cfg)
    local push = Vector(delta.x, delta.y, 0):GetNormalized() * (cfg.PushSpeed * strength ^ 1.5)
    if strength > .3 then push.z = 120 + (cfg.PushLift - 120) * strength end
    return push
end

local function playerPressure(shell, origin, normal, attacker, cfg)
    local radius = pressureRadius(cfg)
    -- The 155 mm blast wave is felt further than it wounds. Damage keeps its own radius.
    local reach = shell.Mortar and radius or radius * cfg.PushRadiusRatio
    local start = origin + normal * 8
    for _, ply in ipairs(player.GetAll()) do
        if ply:Alive() and not ply:InVehicle() and not ply:HasGodMode()
            and ply:GetMoveType() == MOVETYPE_WALK and not ply:IsFrozen()
            and not IsValid(ply:GetNW2Entity("MarnalMedical.Corpse")) then
            local center = ply:WorldSpaceCenter()
            local dist = ply:NearestPoint(origin):Distance(origin)
            if dist < reach then
                local trace = util.TraceLine({start = start, endpos = center,
                    mask = MASK_SHOT, filter = {shell, ply}})
                if not trace.Hit then
                    local direction = pushDirection(center - origin)
                    local strength = 1 - dist / radius
                    if shell.Mortar then
                        pushPlayer(ply, direction * (280 * strength))
                    else
                        pushPlayer(ply, blastWave(center - origin, 1 - dist / reach, cfg), true)
                    end
                    if strength > 0 then
                        applyPressure(ply, shell, attacker, center, direction, strength, DMG_BLAST)
                    end
                end
            end
        end
    end
end

local function abortFlight(shell, reason)
    if IsValid(shell.Vehicle) then shell.Vehicle:SetNW2Float("MarnalConsoleImpact", 0) end

    print("[CAESAR] Vol interrompu :", reason, "à", shell:GetPos())
    shell:Remove()
end

function ENT:Think()
    if self.IsDetonated then return end

    local s = self.Solution

    if not s then
        self:Remove()

        return
    end

    local M = MarnalCaesar
    local C = M.Config
    local elapsed = math.min(CurTime() - self.SpawnTime, C.MaxFlight)
    local count = math.max(1, math.ceil((elapsed - self.Elapsed) / C.TraceStep))
    local start = self:GetPos()
    local previous = self.Elapsed
    local hullRadius = C.HullRadius

    shellHull:SetUnpacked(hullRadius, hullRadius, hullRadius)
    shellHullNeg:SetUnpacked(-hullRadius, -hullRadius, -hullRadius)

    for i = 1, count do
        local t = previous + (elapsed - previous) * i / count
        local pos = M.Position(s.origin, s.velocity, s.gravity, t)
        local tr = util.TraceHull({
            start = start,
            endpos = pos,
            mins = shellHullNeg,
            maxs = shellHull,
            mask = MASK_SHOT_HULL,
            filter = self.TraceFilter,
        })

        if tr.HitSky then
            abortFlight(self, "ciel")

            return
        end

        if tr.StartSolid then
            if self.Elapsed == 0 and i == 1 then
                abortFlight(self, "départ dans un solide")

                return
            end

            self.Elapsed = t
            self:SetPos(start)
            self:Impact(tr, s.velocity + s.gravity * t)

            return
        end

        if tr.Hit then
            self.Elapsed = t
            self:SetPos(tr.HitPos)
            self:Impact(tr, s.velocity + s.gravity * t)

            return
        end

        start = pos
    end

    self.Elapsed = elapsed
    self:SetPos(start)
    self:SetAngles((s.velocity + s.gravity * elapsed):Angle())

    if elapsed >= C.MaxFlight then
        abortFlight(self, "durée maximale")

        return
    end

    self:NextThink(CurTime())

    return true
end

function ENT:Impact(tr, velocity)
    if self.IsDetonated then return end

    self.IsDetonated = true
    self:SetNoDraw(true)

    local C = MarnalCaesar.Config
    local attacker = IsValid(self._attacker) and self._attacker or game.GetWorld()
    local normal = tr.HitNormal and tr.HitNormal:LengthSqr() > 0.001 and tr.HitNormal or DEFAULT_IMPACT_NORMAL
    local impactDir = velocity and velocity:LengthSqr() > 0.001 and velocity:GetNormalized() or DEFAULT_IMPACT_DIR
    local blastPos = tr.HitPos + normal * 2
    local blastForce = math.min(C.BlastForce or 16000, 16000)

    -- One damage path per target. Never broadcast the vehicle damage to infantry.
    playerPressure(self, blastPos, normal, attacker, C)
    local radius = pressureRadius(C)
    for _, ent in ipairs(ents.FindInSphere(blastPos, radius)) do
        if IsValid(ent) and (ent:IsNPC() or ent:IsNextBot() or ent:GetClass() == "prop_physics"
            or ent:GetClass() == "func_breakable") and not isVehicleTarget(resolveVehicleRoot(ent)) then
            local point = ent:NearestPoint(blastPos)
            local dist = point:Distance(blastPos)
            if dist < radius and not isBlastOccluded(blastPos + normal * 8, point, ent:WorldSpaceCenter()) then
                applyPressure(ent, self, attacker, point, pushDirection(point - blastPos), 1 - dist / radius, DMG_SONIC)
            end
        end
    end
    damageVehiclesInBlast(self, tr, blastPos, normal, impactDir, attacker, C, blastForce)

    -- The swept hull stops above the contact plane. Project the visible impact
    -- back to the actual surface without changing the blast damage origin.
    local extent = C.HullRadius * (math.abs(normal.x) + math.abs(normal.y) + math.abs(normal.z))
    local contact = tr.HitPos - normal * extent
    local surface = MarnalCaesar.TraceTerrain(contact + normal * 12, contact - normal * 16)

    if surface.Hit and surface.HitWorld then contact = surface.HitPos end

    if self.Mortar then
        -- Native visual at the verified contact. Dust supplies delayed sound and water effects.
        if bit.band(util.PointContents(contact + WATER_PROBE_OFFSET), CONTENTS_WATER) == 0 then
            local blast = EffectData()
            blast:SetOrigin(contact + normal * 12)
            blast:SetNormal(normal)
            blast:SetFlags(4) -- TE_EXPLFLAG_NOSOUND
            util.Effect("Explosion", blast, true, true)
        end

        local effect = EffectData()
        effect:SetOrigin(contact)
        effect:SetNormal(normal)
        effect:SetRadius(radius)
        util.Effect("marnal_caesar_dust", effect, true, true)
        util.ScreenShake(tr.HitPos, 9, 30, 0.9, radius)
    else
        -- Sent to everyone: the detonation is seen and heard far outside the impact's PVS.
        local everyone = RecipientFilter()
        everyone:AddAllPlayers()
        local burst = EffectData()
        burst:SetOrigin(contact)
        burst:SetNormal(normal)
        util.Effect("marnal_caesar_burst", burst, true, everyone)
        util.ScreenShake(tr.HitPos, 15, 40, 1.4, radius * 3.5)
        util.ScreenShake(tr.HitPos, 4, 7, 2.2, radius * 10)
    end

    if IsValid(self.Vehicle) then self.Vehicle:SetNW2Float("MarnalConsoleImpact", 0) end

    hook.Run("MarnalCaesarImpact", self, tr, velocity, radius)
    SafeRemoveEntityDelayed(self, FrameTime())
end

