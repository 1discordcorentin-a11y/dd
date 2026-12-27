-- oink.industries
-- lua source: addons/floridarp_vehicle_fuel/lua/weapons/weapon_floridarp_fuel/shared.lua
-- FloridaRP Vehicle Fuel v1.2 - outil sans dégats.
if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_base"
SWEP.PrintName = "Pistolet de ravitaillement"
SWEP.Author = "Florida RP"
SWEP.Category = "Florida RP"
SWEP.Instructions = "Visez une voiture a l'arret et cliquez gauche."
SWEP.Spawnable = false
SWEP.AdminOnly = false
SWEP.AdminSpawnable = false
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/v_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 5
SWEP.SlotPos = 3
SWEP.Weight = 0
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Primary = {ClipSize=-1, DefaultClip=-1, Automatic=false, Ammo="none"}
SWEP.Secondary = {ClipSize=-1, DefaultClip=-1, Automatic=false, Ammo="none"}
function SWEP:Initialize() self:SetHoldType("pistol") end
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime()+0.8)
    if SERVER then
        local api=FloridaRPVehicleFuel
        if api and api.OpenMenu then api.OpenMenu(self:GetOwner()) end
    end
end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:ShouldDropOnDie() return false end

