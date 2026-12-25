-- oink.industries
-- lua source: lua/entities/doudou_box.lua
-- Cardboard Box (nickeno): if she fits, she sits. doudou hops in and loafs (and naps) in it.
AddCSLuaFile()

DoudouPet = DoudouPet or {}
DoudouPet.Boxes = DoudouPet.Boxes or {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cardboard Box"
ENT.Author = "nickeno"
ENT.Category = "Doudou"
ENT.Spawnable = true
ENT.AdminOnly = false

local MODEL = "models/doudou_pet/box.mdl"

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Occupant")
end

if CLIENT then
    function ENT:Draw(flags)
        self:DrawModel(flags)
    end
    return
end

function ENT:SpawnFunction(ply, tr, class)
    if not tr.Hit then return end
	if ply:GetCount(class) >= 3 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_box.") return end
    local e = ents.Create(class)
    e:SetPos(tr.HitPos + tr.HitNormal * 1)
    e:SetAngles(Angle(0, ply:EyeAngles().y + 90, 0))
    e:Spawn()
    e:Activate()
	ply:AddCount(class, e)
    return e
end

function ENT:Initialize()
    self:SetModel(MODEL)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetMass(8)
        phys:Wake()
    end
    self.spawnedAt = CurTime()
    DoudouPet.Boxes[self] = true
end

function ENT:OnRemove()
    DoudouPet.Boxes[self] = nil
    local cat = self:GetOccupant()
    if IsValid(cat) and cat.inBox == self and cat.LeaveBox then cat:LeaveBox(true) end
end

function ENT:PostEntityPaste(ply)
	if ply:GetCount("doudou_box") >= 3 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_box.") self:Remove() return end
	ply:AddCount("doudou_box", self)
end

