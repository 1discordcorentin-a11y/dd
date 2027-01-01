-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_lock/cl_init.lua
include("shared.lua")

function ENT:Initialize ( )		
    //Override lockpick
	self.isFadingDoor = true
	self.SetLockSize = false
end

function ENT:Draw()	
	self:DrawModel()
	self:SetModelScale(0.55,0)
end
