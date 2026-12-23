-- oink.industries
-- lua source: addons/zeros_growop2/lua/weapons/zgo2_joint/cl_init.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

include("shared.lua")
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

function SWEP:Initialize()
	zgo2.Joint.Initialize(self)
end

function SWEP:DrawHUD()
	zgo2.Joint.DrawHUD(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

function SWEP:Think()
	zgo2.Joint.Think(self)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

function SWEP:Holster()
	zgo2.Joint.Holster(self)
end

function SWEP:OnRemove()
	zgo2.Joint.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

