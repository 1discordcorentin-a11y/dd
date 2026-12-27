-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mi17_window_target.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Spawnable = false
ENT.DoNotDuplicate = true

local hitMasks = {
    [MASK_SHOT] = true, [MASK_SHOT_HULL] = true, [MASK_SHOT_PORTAL] = true
}
local plateCenterZ = 42.94
local plateMins, plateMaxs = Vector(-10.46, -1.35, -8.44), Vector(10.46, 1.35, 8.44)

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "StationSeat")
    self:NetworkVar("Int", 0, "Side")
end

function ENT:Initialize()
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_OBB)
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)
    self:SetCollisionBounds(Vector(-24, -41, -29), Vector(24, 41, 43))
    self:EnableCustomCollisions()
end

function ENT:Draw() end

function ENT:GetSeatedTarget()
    local seat = self:GetStationSeat()
    if not IsValid(seat) then return end
    local driver = seat:GetDriver()
    if not IsValid(driver) or not driver:IsPlayer() or not driver:Alive() then return end
    if driver:GetVehicle() ~= seat then return end
    return driver
end

function ENT:GetPlateOrigin()
    local vehicle = self:GetParent()
    if not IsValid(vehicle) then return end
    return vehicle:LocalToWorld(Vector(91.5, self:GetSide() * 40.5, plateCenterZ)), vehicle:GetAngles()
end

local function boneTransform(player, bone, playerOrigin)
    local matrix = player:GetBoneMatrix(bone)
    if matrix then
        local origin = matrix:GetTranslation()
        if origin:DistToSqr(playerOrigin) < 6400 and origin:DistToSqr(playerOrigin) > .01 then
            return origin, matrix:GetAngles()
        end
    end
    local origin, angles = player:GetBonePosition(bone)
    if origin and angles and origin:DistToSqr(playerOrigin) < 6400 and origin:DistToSqr(playerOrigin) > .01 then
        return origin, angles
    end
end

local function forHitboxes(player, visit)
    local group = player:GetHitboxSet() or 0
    local origin = player:GetPos()
    for index = 0, (player:GetHitBoxCount(group) or 0) - 1 do
        local bone = player:GetHitBoxBone(index, group)
        if bone and bone >= 0 then
            local pos, ang = boneTransform(player, bone, origin)
            local mins, maxs = player:GetHitBoxBounds(index, group)
            if pos and mins and maxs then
                visit(pos, ang, mins, maxs, player:GetHitBoxHitGroup(index, group))
            end
        end
    end
end

function ENT:TestCollision(start, delta, isbox, extents, mask)
    if not hitMasks[mask] and bit.band(mask, CONTENTS_HITBOX) == 0 then return end
    if isbox and math.max(extents.x, extents.y, extents.z) > 4 then return end
    local pos, angles = self:GetPlateOrigin()
    if not pos then return end
    local best = 1
    local hit
    local expansion = vector_origin
    if isbox then
        local radius = math.min(math.max(extents.x, extents.y, extents.z), 2)
        expansion = Vector(radius, radius, radius)
    end
    local function intersect(origin, orientation, mins, maxs)
        local point, normal, fraction = util.IntersectRayWithOBB(
            start, delta, origin, orientation, mins - expansion, maxs + expansion)
        if point and fraction and fraction >= 0 and fraction < best then
            best = fraction
            hit = {HitPos = point, Normal = normal, Fraction = fraction}
        end
    end
    intersect(pos, angles, plateMins, plateMaxs)
    local victim = self:GetSeatedTarget()
    if IsValid(victim) then forHitboxes(victim, intersect) end
    return hit
end

if not SERVER then return end

function ENT:OnTakeDamage(damage)
    if not damage:IsBulletDamage() and not damage:IsDamageType(DMG_AIRBOAT)
        and not damage:IsDamageType(DMG_BUCKSHOT) then return end
    local vehicle = self:GetParent()
    local plate, angles = self:GetPlateOrigin()
    if not plate then return end
    local point = damage:GetDamagePosition()
    local hitLocal = WorldToLocal(point, angle_zero, plate, angles)
    local pad = Vector(2.05, 2.05, 2.05)
    if hitLocal:WithinAABox(plateMins - pad, plateMaxs + pad) then
        vehicle:TakeDamageInfo(damage)
        return
    end
    local victim = self:GetSeatedTarget()
    if not IsValid(victim) then return end
    local zone = HITGROUP_GENERIC
    local distance = math.huge
    forHitboxes(victim, function(origin, orientation, mins, maxs, hitgroup)
        local p = WorldToLocal(point, angle_zero, origin, orientation)
        if not p:WithinAABox(mins - pad, maxs + pad) then return end
        local candidate = p:DistToSqr((mins + maxs) * .5)
        if candidate >= distance then return end
        distance, zone = candidate, hitgroup or HITGROUP_GENERIC
    end)
    if distance == math.huge then return end
    local direction = damage:GetDamageForce():GetNormalized()
    if direction:IsZero() then direction = -vehicle:GetRight() * self:GetSide() end
    victim:DispatchTraceAttack(damage, {
        Entity = victim, Hit = true, HitPos = point, HitNormal = -direction,
        Normal = direction, StartPos = point - direction, HitGroup = zone
    }, direction)
end

