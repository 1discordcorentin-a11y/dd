-- oink.industries
-- lua source: lua/entities/doudou_yarn.lua
-- Yarn Ball (nickeno): doudou bats it around and fetches it when her owner throws it.
-- E = pick it up (then left click throws), gravity gun punt works too. Cat Laser right click throws one.
AddCSLuaFile()

DoudouPet = DoudouPet or {}
DoudouPet.Toys = DoudouPet.Toys or {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Yarn Ball"
ENT.Author = "nickeno"
ENT.Category = "Doudou"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.IsDoudouToy = true

local MODEL = "models/doudou_pet/yarn.mdl"
local RADIUS = 4.7

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Carrier")   -- the cat holding it in her mouth
    self:NetworkVar("Entity", 1, "ToyOwner")
end

if CLIENT then
    function ENT:Draw(flags)
        self:DrawModel(flags)
    end
    return
end

function ENT:SpawnFunction(ply, tr, class)
    if not tr.Hit then return end
    local e = ents.Create(class)
    e:SetPos(tr.HitPos + tr.HitNormal * (RADIUS + 1))
    e:SetAngles(AngleRand())
    e:SetToyOwner(ply)
    e:Spawn()
    e:Activate()
    timer.Simple(0, function() if IsValid(ply) and DoudouPet.EnforceToyLimit then DoudouPet.EnforceToyLimit(ply) end end)
    return e
end

function ENT:Initialize()
    self:SetModel(MODEL)
    self:PhysicsInitSphere(RADIUS, "carpet")
    self:SetCollisionBounds(Vector(-RADIUS, -RADIUS, -RADIUS), Vector(RADIUS, RADIUS, RADIUS))
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetMass(2)
        phys:SetDamping(0.3, 1.2)
        phys:SetMaterial("carpet")
        phys:Wake()
    end
    self.spawnedAt = CurTime()
    DoudouPet.Toys[self] = true
end

function ENT:OnRemove()
    DoudouPet.Toys[self] = nil
    local cat = self:GetCarrier()
    if IsValid(cat) and cat.carrying == self then cat.carrying = nil end
end

function ENT:Use(ply)
    if not IsValid(ply) or not ply:IsPlayer() or IsValid(self:GetCarrier()) then return end
    if hook.Run("AllowPlayerPickup", ply, self) == false then return end -- prop protection gets a say
    ply:PickupObject(self)
end

-- pasted from a dupe: whoever pasted it owns it (so the per player yarn limit still counts it)
function ENT:PostEntityPaste(ply)
    self:SetCarrier(NULL)
    self.carried = false
    if IsValid(ply) and ply:IsPlayer() and not IsValid(self:GetToyOwner()) then
        self:SetToyOwner(ply)
        timer.Simple(0, function() if IsValid(ply) and DoudouPet.EnforceToyLimit then DoudouPet.EnforceToyLimit(ply) end end)
    end
end

function ENT:MarkThrown(ply)
    self.thrownBy = ply
    self.thrownAt = CurTime()
end

-- the cat picks it up with her mouth
function ENT:GrabBy(cat)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:EnableMotion(false) end
    self:SetCarrier(cat)
    self:SetNotSolid(true)
    self:SetMoveType(MOVETYPE_NONE)
    local att = cat:LookupAttachment("mouth")
    if att and att > 0 then
        self:SetParent(cat, att)
        self:SetLocalPos(Vector(3.6, 0, -1.2))
    else
        self:SetParent(cat)
        self:SetLocalPos(Vector(17, 0, 10))
    end
    self:SetLocalAngles(Angle(0, 0, 0))
    self.thrownBy = nil
    self.carried = true
end

-- ...and drops it (at her owner's feet, hopefully)
function ENT:DropFrom(cat)
    self.carried = false
    local pos = self:GetPos()
    self:SetParent(nil)
    self:SetCarrier(NULL)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetNotSolid(false)
    -- don't drop it inside a wall
    local base = IsValid(cat) and cat:GetPos() + Vector(0, 0, 10) or pos
    local tr = util.TraceHull({ start = base, endpos = pos, mins = Vector(-RADIUS, -RADIUS, -RADIUS), maxs = Vector(RADIUS, RADIUS, RADIUS), mask = MASK_SOLID, filter = { self, cat } })
    self:SetPos(tr.HitPos)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetPos(tr.HitPos)
        phys:EnableMotion(true)
        phys:Wake()
        local fwd = IsValid(cat) and cat:GetForward() or Vector(0, 0, 0)
        phys:SetVelocity(fwd * 60 + Vector(0, 0, 20))
    end
    self.thrownBy = nil
end

function ENT:PhysicsCollide(data, phys)
    if data.Speed > 90 and CurTime() > (self.nextBump or 0) then
        self.nextBump = CurTime() + 0.15
        self:EmitSound("physics/cardboard/cardboard_box_impact_soft" .. math.random(1, 7) .. ".wav", 55, math.random(120, 140), math.Clamp(data.Speed / 500, 0.15, 0.6))
    end
end

function ENT:Think()
    -- carrier gone (removed / knocked out): fall down again
    if self.carried and not IsValid(self:GetCarrier()) then
        self:DropFrom(nil)
    end
    self:NextThink(CurTime() + 0.5)
    return true
end

function ENT:GravGunPunt(ply)
	timer.Simple(0, function() if IsValid(self) then self:MarkThrown(ply) end end)
	return true
end

function ENT:PhysgunPickup(ply)
    if self.GetCarrier and IsValid(self:GetCarrier()) then
        return false
    end
	return true
end

