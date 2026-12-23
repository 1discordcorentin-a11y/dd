-- oink.industries
-- lua source: addons/kvn_bucheron/lua/weapons/fw_carry/cl_init.lua
include("shared.lua")

local FW = ForestWorks





SWEP.ViewModelFOV = 62

function SWEP:Holster()
	return true
end

function SWEP:DrawWorldModel()
end

function SWEP:DrawWorldModelTranslucent()
end

function SWEP:PreDrawViewModel()
end

function SWEP:PostDrawViewModel()
	local owner = self:GetOwner()

	if not IsValid(owner) then return end


	if FW.Plant and owner:GetNWFloat("FW.PlantAt", 0) > 0 then return FW.Plant.DrawFirst(owner, self) end
	if FW.CartPullView and FW.IsPulling(owner) then return FW.CartPullView.DrawFirst(owner, self) end
	if FW.Carry then FW.Carry.DrawFirst(owner, self) end
end

function SWEP:CalcView(ply, pos, angles, fov)
	if FW.Plant and ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() and ply:GetNWFloat("FW.PlantAt", 0) > 0 then return FW.Plant.View(ply, pos, angles, fov) end
	if FW.Carry and ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return FW.Carry.View(ply, pos, angles, fov) end

	return pos, angles, fov
end

function SWEP:DrawHUD()
end

