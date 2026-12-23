-- oink.industries
-- lua source: addons/cash_logistics_system/lua/weapons/ubs_cash/shared.lua
AddCSLuaFile("shared.lua")

SWEP.Base                           = "weapon_base"
SWEP.PrintName                      = "Cash wad"
SWEP.ViewModel                      = "models/sterling/c_ubs_money.mdl"
SWEP.WorldModel                     = "models/sterling/w_ubs_money.mdl"

SWEP.Slot                           = 2
SWEP.Spawnable                      = false
SWEP.AdminSpawnable                 = false

SWEP.Primary.ClipSize               = -1
SWEP.Primary.DefaultClip            = -1
SWEP.Primary.Automatic              = true
SWEP.Primary.Ammo                   = "none"

SWEP.Secondary.ClipSize             = -1
SWEP.Secondary.DefaultClip          = -1
SWEP.Secondary.Automatic            = false
SWEP.Secondary.Ammo                 = "none"

function SWEP:Initialize()
    self:SetWeaponHoldType("pistol")

    if SERVER then
        self.Opened = false
    end
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_1)

    if SERVER then
        timer.Simple(1, function()
            if IsValid(self) then
                if IsValid(self.Owner) then
                    if self.Owner["UBS_PreRobberySWEP"] then
                        self.Owner:SelectWeapon(self.Owner["UBS_PreRobberySWEP"])

                        self.Owner["UBS_PreRobberySWEP"] = nil
                    end

                    self.Owner:StripWeapon(self:GetClass())
                end
            end
        end)
    end
end

if SERVER then
    function SWEP:SetStoredMoney(int)
        if (!int || !isnumber(int)) || self.StoredMoney then return end

        self.StoredMoney = int
    end
end

if CLIENT then
    SWEP.Category = "Ultimate Brinks System"
    SWEP.UseHands = true

    SWEP.Author = "Timmy"
    SWEP.BobScale = .5
    SWEP.SwayScale = 1
    SWEP.BounceWeaponIcon = false
    SWEP.DrawWeaponInfoBox = false
    SWEP.DrawAmmo = false
end
