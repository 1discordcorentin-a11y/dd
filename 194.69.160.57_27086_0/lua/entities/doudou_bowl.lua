-- oink.industries
-- lua source: lua/entities/doudou_bowl.lua
-- Food Bowl (nickeno): doudou eats from it when she's hungry. E = refill (she comes running).
AddCSLuaFile()

DoudouPet = DoudouPet or {}
DoudouPet.Bowls = DoudouPet.Bowls or {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Food Bowl"
ENT.Author = "nickeno"
ENT.Category = "Doudou"
ENT.Spawnable = true
ENT.AdminOnly = false

local MODEL = "models/doudou_pet/bowl.mdl"
local FULL = 10

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Food")
end

if CLIENT then
    surface.CreateFont("DoudouBowlHint", { font = "Trebuchet24", size = 20, weight = 700, antialias = true })

    -- the kibble mound shrinks as she eats (client only, no network)
    function ENT:Draw(flags)
        local b = self.foodBone or self:LookupBone("food")
        self.foodBone = b
        if b then
            local f = math.Clamp(self:GetFood() / FULL, 0, 1)
            self.shown = Lerp(math.min(1, FrameTime() * 3), self.shown or f, f)
            local s = self.shown
            local want = s < 0.02 and Vector(0.01, 0.01, 0.01) or Vector(0.75 + 0.25 * s, 0.75 + 0.25 * s, math.max(0.05, s))
            if not self.lastScale or self.lastScale ~= want then
                self.lastScale = want
                self:ManipulateBoneScale(b, want)
            end
        end
        self:DrawModel(flags)
    end

    hook.Add("HUDPaint", "DoudouBowlHint", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        local tr = ply:GetEyeTrace()
        local e = tr.Entity
        if not IsValid(e) or e:GetClass() ~= "doudou_bowl" or tr.HitPos:DistToSqr(ply:EyePos()) > 120 * 120 then return end
        local txt = e:GetFood() <= 0 and "empty. e to refill" or ("food " .. e:GetFood() .. "/" .. FULL .. " - e to refill")
        draw.SimpleTextOutlined(txt, "DoudouBowlHint", ScrW() / 2, ScrH() / 2 + 40, Color(255, 225, 190, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200))
    end)
    return
end

function ENT:SpawnFunction(ply, tr, class)
    if not tr.Hit then return end
	if ply:GetCount(class) >= 3 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_bowl.") return end
    local e = ents.Create(class)
    e:SetPos(tr.HitPos + tr.HitNormal * 1)
    e:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
    e:Spawn()
    e:Activate()
	ply:AddCount(class, e)
    e.spawner = ply
    e:EmitSound("doudou_pet/pour.wav", 65, 100, 0.8)
    e:Refilled(ply)
    return e
end

function ENT:Initialize()
    self:SetModel(MODEL)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetMass(4)
        phys:Wake()
    end
    self:SetFood(FULL)
    DoudouPet.Bowls[self] = true
end

function ENT:OnRemove()
    DoudouPet.Bowls[self] = nil
end

-- (a save loaded in a new game starts at a low CurTime: the copied refill cooldown would block E for ages)
function ENT:PostEntityPaste(ply)
	if ply:GetCount("doudou_bowl") >= 3 then ULib.tsayError(ply, "You have reached the allowed limit of doudou_bowl.") self:Remove() return end
    self.nextRefill = nil
	ply:AddCount("doudou_bowl", self)
end

function ENT:TakeBite()
    local f = self:GetFood()
    if f <= 0 then return false end
    self:SetFood(f - 1)
    return true
end

-- tell the cats nearby that dinner is served
function ENT:Refilled(ply)
    for pet in pairs(DoudouPet.Pets or {}) do
        if IsValid(pet) and pet.BowlRefilled then pet:BowlRefilled(self, ply) end
    end
end

function ENT:Use(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if CurTime() < (self.nextRefill or 0) then return end
    self.nextRefill = CurTime() + 1.5
    self:SetFood(FULL)
    -- E runs inside the player's own command: sounds made here skip that player unless we lift the suppression
    local pp = GetPredictionPlayer and GetPredictionPlayer() or NULL
    if IsValid(pp) then SuppressHostEvents(NULL) end
    self:EmitSound("doudou_pet/pour.wav", 65, math.random(96, 104), 0.8)
    if IsValid(pp) then SuppressHostEvents(pp) end
    self:Refilled(ply)
end

