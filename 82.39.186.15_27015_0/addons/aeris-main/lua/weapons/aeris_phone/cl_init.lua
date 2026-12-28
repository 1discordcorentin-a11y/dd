-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_phone/cl_init.lua
include("shared.lua")

local Phone = Aeris.Phone

SWEP.PrintName = "Téléphone Motisma"
SWEP.Slot = 0
SWEP.SlotPos = 9
SWEP.DrawWeaponInfoBox = false
SWEP.BobScale = 0
SWEP.SwayScale = 0

function SWEP:PreDrawViewModel()
	Phone.View:Draw(self)

	return true
end

function SWEP:DrawWorldModel()
	local pOwner = self:GetOwner()
	if not IsValid(pOwner) or Phone.bRenderingSelfie and pOwner == LocalPlayer() then return end

	local vecPos, angPhone = Phone.Grip:GetPhonePose(pOwner)
	if not vecPos then return end

	if not IsValid(self.ePhone) then self.ePhone = Phone:CreateModel() end

	local bScreen = pOwner == LocalPlayer() and Phone.State ~= nil
	Phone:DrawPhone(self.ePhone, vecPos, angPhone, self:GetCase(), false, bScreen)
end

function SWEP:OnRemove()
	if IsValid(self.ePhone) then self.ePhone:Remove() end
end

