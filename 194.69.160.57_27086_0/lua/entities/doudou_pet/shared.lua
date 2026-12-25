-- oink.industries
-- lua source: lua/entities/doudou_pet/shared.lua
-- Doudou Pet: a chubby smug cat that follows you around. She's a girl (she/her).
ENT.Base = "base_nextbot"
ENT.Type = "nextbot"

ENT.PrintName = "Doudou Pet"
ENT.Author = "nickeno"
ENT.Category = "Doudou"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
-- (duplicator/saves stay allowed so old saves still load: an ownerless cat adopts the host, see init.lua Think)

ENT.Model = "models/doudou_pet/doudou.mdl"

-- settings/enums normally come from lua/autorun (runs before entities), this is just a safety net
if not DoudouPet or not DoudouPet.ACT then include("doudou_pet/sh_config.lua") end
DoudouPet.Pets = DoudouPet.Pets or {}

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Mood")        -- 0..100 (happy)
    self:NetworkVar("Float", 1, "Hunger")      -- 0..100 (100 = full)
    self:NetworkVar("Float", 2, "EmoteAt")     -- when the current emote bubble started
    self:NetworkVar("Int", 0, "Mode")          -- DoudouPet.MODE_*
    self:NetworkVar("Int", 1, "Act")           -- DoudouPet.ACT.*
    self:NetworkVar("Int", 2, "Emote")         -- DoudouPet.EMOTE.*
    self:NetworkVar("String", 0, "PetName")
    self:NetworkVar("Bool", 0, "Guarding")     -- guard mode on
	self:NetworkVar("Bool", 0, "CanPickUp")    -- can everyone pick up my cat
    self:NetworkVar("Bool", 1, "Riding")       -- sitting on her owner's head
    self:NetworkVar("Entity", 0, "LookEnt")    -- what she's staring at (laser weapon, toy, enemy). NULL = her owner
    -- 2026-10-02 (Workshop requests)
    self:NetworkVar("Int", 3, "Coat")          -- DoudouPet.Coats index (her owner's doudou_pet_coat)
    self:NetworkVar("Int", 4, "Wear")          -- DoudouPet.Hats index (her owner's doudou_pet_wear)
    self:NetworkVar("Entity", 1, "Carrier")    -- the player carrying her in their arms (NULL = on her own paws)
    self:NetworkVar("Float", 3, "ScritchAt")   -- last scritch while held (clients: head push + squint)
    -- riding along in her owner's vehicle: the car, her spot + facing + size in the car's own space, pose
    self:NetworkVar("Entity", 2, "Car")
    self:NetworkVar("Vector", 0, "CarPos")
    self:NetworkVar("Float", 4, "CarYaw")
    self:NetworkVar("Float", 5, "CarScale")
    self:NetworkVar("Int", 5, "CarPose")       -- 0 = sitting, 1 = loaf (on a lap)
    self:NetworkVar("Bool", 2, "LapPet")       -- her owner is stroking her on their lap right now
    self:NetworkVar("Int", 6, "HP")            -- her health (the HUD meter, her limp when low)
    -- picking her up / putting her down (2026-10-03): when she leaves the floor, when the put-down started + how
    -- long it takes (0 = none), and her spot on the floor (where she was picked up / where she's put down)
    self:NetworkVar("Float", 6, "LiftT")
    self:NetworkVar("Float", 7, "PutT")
    self:NetworkVar("Float", 8, "PutLen")
    self:NetworkVar("Float", 9, "GroundYaw")
    self:NetworkVar("Vector", 1, "GroundPos")
    self:NetworkVar("Float", 10, "LiftLen")    -- (farther away = a longer hop into your hands)
    -- getting in / out like a real cat (2026-10-04, cl_car.lua draws it): when she starts getting ready on the floor
    -- (0 = she came along the old quick way), where + facing which way, how much higher than its ends the jump has
    -- to go (a car's side); when she starts jumping out (0 = none), where she lands + facing, the same height
    self:NetworkVar("Float", 11, "CarJumpT")
    self:NetworkVar("Vector", 2, "CarJumpFrom")
    self:NetworkVar("Float", 12, "CarJumpYaw")
    self:NetworkVar("Float", 13, "CarJumpTop")
    self:NetworkVar("Float", 14, "CarOutT")
    self:NetworkVar("Vector", 3, "CarOutTo")
    self:NetworkVar("Float", 15, "CarOutYaw")
    self:NetworkVar("Float", 16, "CarOutTop")
    -- (where her feet land inside the car, car space: 0 0 0 = on her spot, else she walks there; her facing as she
    -- lands + how far she turns round then (signed); jumping out: where she walks to first (0 0 0 = none) + her turn
    -- getting up. The server checked the room for all of it against the car's drawn model, sv_car.lua)
    self:NetworkVar("Vector", 4, "CarJumpIn")
    self:NetworkVar("Float", 17, "CarJumpLandYaw")
    self:NetworkVar("Float", 18, "CarJumpTurn")
    self:NetworkVar("Vector", 5, "CarOutVia")
    self:NetworkVar("Float", 19, "CarOutTurn")
    -- her coat + hat as ids (2026-10-06): the same on every pc, also for other addons' coats + hats (sh_api.lua,
    -- sh_config.lua DP.CoatOf / DP.ApplyLook). Coat / Wear above stay the built-in numbers (old saves + dupes)
    self:NetworkVar("String", 1, "CoatId")
    self:NetworkVar("String", 2, "WearId")
end

-- who owns this cat (set by the server, read by everyone)
function ENT:GetOwnerPlayer()
    local ply = self:GetNW2Entity("DoudouOwner")
    if IsValid(ply) and ply:IsPlayer() then return ply end
    return nil
end

