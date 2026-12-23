-- oink.industries
-- lua source: addons/kvn_hacker/lua/weapons/kvn_hacker_pc/shared.lua












AddCSLuaFile()

SWEP.PrintName = "PC portable"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : ouvrir l'écran · Clic droit : le refermer"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_bugbait.mdl"


SWEP.ViewModelFOV = 66
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"


SWEP.HoldType = "duel"
SWEP.SwayScale = 0
SWEP.BobScale = 0
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Zoom")
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    self:SetZoom(false)


    self:SendWeaponAnim(ACT_VM_IDLE)
    local PC = KvnHacker and KvnHacker.PC
    if CLIENT and PC and PC.Sortie and IsFirstTimePredicted() then PC.Sortie(self) end
    return true
end


function SWEP:Holster()
    self:SetZoom(false)
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.3)
    if self:GetZoom() then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or ply:InVehicle() then return end
    self:SetZoom(true)
    self:SetNextSecondaryFire(CurTime() + 0.3)
    local PC = KvnHacker and KvnHacker.PC
    if CLIENT and PC and PC.SurZoom and IsFirstTimePredicted() then PC.SurZoom(true) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if not self:GetZoom() then return end
    self:SetZoom(false)
    self:SetNextPrimaryFire(CurTime() + 0.3)
    local PC = KvnHacker and KvnHacker.PC
    if CLIENT and PC and PC.SurZoom and IsFirstTimePredicted() then PC.SurZoom(false) end
end

function SWEP:Reload() end

if SERVER then

    function SWEP:Think()
        local ply = self:GetOwner()
        if self:GetZoom() and (not IsValid(ply) or not ply:Alive() or ply:InVehicle()) then self:SetZoom(false) end
    end
    return
end



function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end

function SWEP:PreDrawViewModel(vm)
    local PC = KvnHacker and KvnHacker.PC
    if PC and PC.PreVue then return PC.PreVue(self, vm) end
end

function SWEP:PostDrawViewModel(vm)
    local PC = KvnHacker and KvnHacker.PC
    if PC and PC.PostVue then PC.PostVue(self, vm) end
end

function SWEP:GetViewModelPosition(pos, ang)
    local PC = KvnHacker and KvnHacker.PC
    if PC and PC.PositionVue then return PC.PositionVue(self, pos, ang) end
    return pos, ang
end

function SWEP:DrawHUD()
    local PC = KvnHacker and KvnHacker.PC
    if PC and PC.AideHUD then PC.AideHUD(self) end
end

