-- oink.industries
-- lua source: addons/ld_lasers/lua/autorun/laserlib.lua
if SERVER then AddCSLuaFile() end

LaserLib = LaserLib or {}

-- Auteur du système d'origine : MadJawa.
local reflectorModel = "models/madjawa/laser_reflector.mdl"
local maxBounces = 4

-- Calcule la direction réfléchie à partir du rayon et de la normale.
function LaserLib.GetReflectedVector(incidentVector, surfaceNormal)
    return incidentVector - 2 * surfaceNormal:Dot(incidentVector) * surfaceNormal
end

-- Reconnaît également les anciens réflecteurs enregistrés comme props.
function LaserLib.IsReflector(ent)
    return IsValid(ent) and (ent:GetClass() == "gmod_laser_reflector" or ent:GetModel() == reflectorModel)
end

-- Trace le même faisceau côté serveur et client, avec au plus quatre réflexions.
-- Retourne le dernier impact, les points de rendu et la direction finale.
function LaserLib.TraceBeam(laser)
    local start = laser:GetPos()
    local direction = laser:GetBeamDirection():GetNormalized()
    local remaining = laser:GetBeamLength()
    local filter = laser
    local points = {start}
    local trace

    for bounce = 0, maxBounces do
        trace = util.QuickTrace(start, direction * remaining, filter)
        points[#points + 1] = trace.HitPos
        remaining = remaining * (1 - trace.Fraction)

        if not LaserLib.IsReflector(trace.Entity) or bounce == maxBounces or remaining <= 0.1 then
            break
        end

        direction = LaserLib.GetReflectedVector(direction, trace.HitNormal)
        start = trace.HitPos + direction * 0.1
        remaining = remaining - 0.1
        filter = {laser, trace.Entity}
    end

    return trace, points, direction
end

if not SERVER then return end

-- Désintègre le ragdoll nommé de la victime.
function LaserLib.SpawnDissolver(ent, position, attacker, dissolveType)
    local dissolver = ents.Create("env_entity_dissolver")
    if not IsValid(dissolver) then return end

    dissolver.Target = "laserdissolve" .. ent:EntIndex()
    dissolver:SetKeyValue("dissolvetype", tostring(dissolveType))
    dissolver:SetKeyValue("magnitude", "0")
    dissolver:SetPos(position)
    if IsValid(attacker) and attacker:IsPlayer() then
        dissolver:SetPhysicsAttacker(attacker)
    end
    dissolver:Spawn()
    return dissolver
end

-- Applique les dégâts du laser et détruit les props mobiles qui font obstacle.
function LaserLib.DoDamage(target, hitPos, normal, beamDir, damage, attacker, dissolveType, pushProps, killSound, laserEnt)
    if not IsValid(target) or target:IsWorld() then return end
    if target:GetClass() == "gmod_laser" or LaserLib.IsReflector(target) then return end

    if target:IsPlayer() or target:IsNPC() or target:IsNextBot() then
        if target:Health() <= 0 then return end
        local position = target:GetPos()
        local isPlayer = target:IsPlayer()
        local info = DamageInfo()
        info:SetDamage(damage)
        info:SetDamageType(isPlayer and DMG_GENERIC or DMG_DISSOLVE)
        info:SetAttacker(attacker)
        info:SetInflictor(laserEnt)
        info:SetDamagePosition(hitPos)
        target:TakeDamageInfo(info)

        if not IsValid(target) or target:Health() <= 0 then
            if killSound then sound.Play(killSound, position) end
            if isPlayer and IsValid(target) then
                local ragdoll = target:GetRagdollEntity()
                if IsValid(ragdoll) then
                    local dissolver = LaserLib.SpawnDissolver(ragdoll, position, attacker, dissolveType)
                    if IsValid(dissolver) then
                        ragdoll:SetName(dissolver.Target)
                        dissolver:Fire("Dissolve", dissolver.Target, 0)
                        dissolver:Fire("Kill", "", 0.1)
                    end
                end
            end
        end
        return
    end

    -- Les éléments de la carte et les installations PermaProps restent protégés.
    if target:CreatedByMap() or target.PermaProps or target:GetNWBool("PermaProps") then return end
    local class = target:GetClass()
    if pushProps and (class == "prop_physics" or class == "prop_physics_multiplayer" or class == "prop_physics_override") then
        if IsValid(target:GetPhysicsObject()) then target:Remove() end
    end
end

