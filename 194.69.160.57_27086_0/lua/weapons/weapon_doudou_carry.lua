-- oink.industries
-- lua source: lua/weapons/weapon_doudou_carry.lua
-- Doudou Pet: "holding doudou". Not in the spawn menu: you get it when you pick her up (hold E on her, C menu,
-- !doudou carry) and it goes away when she's back on her paws.
-- LMB = scritch her, RMB or R = put her down gently in front of you. Switching weapons, dying, a vehicle or noclip
-- put her down too. Her model + your arms around her are drawn in lua/doudou_pet/cl_carry.lua.
AddCSLuaFile()

DoudouPet = DoudouPet or {}

SWEP.PrintName = "Doudou"
SWEP.Author = "nickeno"
SWEP.Category = "Doudou"
SWEP.Purpose = "you're holding her"
SWEP.Instructions = "left click: scritch her\nright click or R: put her down"
SWEP.Spawnable = false
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 90 -- (set to your own fov every frame, see Think)
SWEP.Slot = 5
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.HoldType = "normal"
SWEP.Weight = 100
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = false
SWEP.BounceWeaponIcon = false
SWEP.DrawWeaponInfoBox = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
    self:NetworkVar("Entity", 0, "Pet")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

local function IdleSeq(self)
    local ow = self:GetOwner()
    if not IsValid(ow) or not ow:IsPlayer() then return end
    local vm = ow:GetViewModel(0)
    if not IsValid(vm) then return end
    local seq = vm:LookupSequence("fists_idle_01")
    if seq and seq >= 0 then vm:SendViewModelMatchingSequence(seq) end
end

function SWEP:Deploy()
    IdleSeq(self)
    self.DPDeployT = CurTime()
    return true
end

-- her, if she really is in this player's arms
function SWEP:HeldPet()
    local pet = self:GetPet()
    local ow = self:GetOwner()
    if IsValid(pet) and IsValid(ow) and pet.GetCarrier and pet:GetCarrier() == ow then return pet end
    return nil
end

-- server: put her down (how = "put" / "holster" / "drop"), unless that's already happening
local function LetGo(self, how)
    if CLIENT or self.DPTaking then return end
    local pet = self:GetPet()
    local ow = self:GetOwner()
    if IsValid(pet) and pet.Release and pet.carriedBy and (not IsValid(ow) or pet.carriedBy == ow) then
        pet:Release(how)
    end
end

-- LMB: scritch (she purrs, squints, hearts)
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.75)
    local pet = self:HeldPet()
    if not pet then return end
    if DoudouPet.CarryBusy and DoudouPet.CarryBusy(pet) then return end -- (going up / down: no scritch)
    if CLIENT and IsFirstTimePredicted() then self.DPLocalScritch = CurTime() end
    if SERVER and pet.Scritch then pet:Scritch(self:GetOwner()) end
end

-- RMB: put her down
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    LetGo(self, "put")
end

function SWEP:Reload() end -- (never called with ClipSize -1, R is read in Think)

function SWEP:Think()
    local ow = self:GetOwner()
    if not IsValid(ow) or not ow:IsPlayer() then return end
    if ow:KeyPressed(IN_RELOAD) then LetGo(self, "put") end
    if SERVER then
        -- she's gone (removed, put down some other way): empty hands, this goes away
        if not self:HeldPet() and CurTime() - (self.DPDeployT or 0) > 0.3 and not self.DPTaking then
            self.DPGoneSince = self.DPGoneSince or CurTime()
            if CurTime() - self.DPGoneSince > 0.4 and DoudouPet.TakeCarryWeapon then DoudouPet.TakeCarryWeapon(ow, true) end
        else
            self.DPGoneSince = nil
        end
    end
    -- (her copy is drawn in the view model pass: with the view model's fov = yours she's drawn exactly where the
    -- real cat stands, so the swaps at the start of the lift + the end of the put-down don't jump)
    if CLIENT then
        local fov = ow:GetFOV()
        if fov and fov > 1 then self.ViewModelFOV = fov end
    end
    if CLIENT and (self.DPNextIdleFix or 0) < CurTime() then
        self.DPNextIdleFix = CurTime() + 1
        local vm = ow:GetViewModel(0)
        if IsValid(vm) and vm:GetSequenceName(vm:GetSequence()) ~= "fists_idle_01" then IdleSeq(self) end
    end
end

-- switching to another weapon puts her down first (in front of you)
function SWEP:Holster(wep)
    LetGo(self, "holster")
    return true
end

function SWEP:OnDrop()
    LetGo(self, "drop")
    if SERVER then self:Remove() end
end

function SWEP:OwnerChanged()
    -- (DropWeapon skips Holster, only this runs)
    if SERVER and not IsValid(self:GetOwner()) then LetGo(self, "drop") end
end

function SWEP:OnRemove()
    LetGo(self, "drop")
end

if SERVER then return end

-- ============================================================
-- client
-- ============================================================
function SWEP:DrawWorldModel() end -- (her model is drawn in the carrier's arms by cl_carry.lua)
function SWEP:DrawWorldModelTranslucent() end

-- (your arms a little forward + down while holding her: in reach of her, the shoulders + the arms' cut ends stay
-- well below the screen. cl_carry.lua's T.vmPos is measured from here)
function SWEP:GetViewModelPosition(pos, ang)
    return pos + ang:Forward() * 5 - ang:Up() * 3, ang
end

function SWEP:PreDrawViewModel(vm, wep, ply)
    if DoudouPet.CarryVMReady then DoudouPet.CarryVMReady(vm) end
end

-- (empty hands for a moment: she's back on her paws, the weapon goes away next tick. Without her the arms would
-- snap to the plain fists pose for those frames: don't draw them)
hook.Add("PreDrawPlayerHands", "DoudouPetCarryEmpty", function(hands, vm, ply, wep)
    if IsValid(wep) and wep:GetClass() == "weapon_doudou_carry" and wep.HeldPet and not wep:HeldPet() then return true end
end)

function SWEP:PostDrawViewModel(vm, wep, ply)
    if DoudouPet.DrawHeldFirstPerson then DoudouPet.DrawHeldFirstPerson(vm, self) end
end

function SWEP:DrawHUD()
    self.DPDeployT = self.DPDeployT or CurTime()
    local a = 255 * math.Clamp(7 - (CurTime() - self.DPDeployT), 0, 1)
    if a <= 0 then return end
    draw.SimpleTextOutlined("left click = scritch", "DermaDefaultBold",
        ScrW() / 2, ScrH() - 158, Color(255, 225, 235, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, a * 0.8))
    draw.SimpleTextOutlined("right click or R = put her down", "DermaDefaultBold",
        ScrW() / 2, ScrH() - 140, Color(255, 225, 235, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, a * 0.8))
end

function SWEP:DrawWeaponSelection(x, y, w, h, a)
    local pet = self:GetPet()
    local mat = DoudouPet.CoatFace and DoudouPet.CoatFace(DoudouPet.CoatOf(pet)) or nil
    if not mat then return end
    local s = math.min(w, h) * 0.8
    surface.SetDrawColor(255, 255, 255, a)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x + (w - s) * 0.5, y + (h - s) * 0.5, s, s)
end

