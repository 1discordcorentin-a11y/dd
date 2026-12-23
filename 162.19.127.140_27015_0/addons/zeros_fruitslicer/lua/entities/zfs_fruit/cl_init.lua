-- oink.industries
-- lua source: addons/zeros_fruitslicer/lua/entities/zfs_fruit/cl_init.lua
include("shared.lua")

net.Receive("zfs_fruit_FX", function(len, ply)
	local effectInfo = net.ReadTable()

	if (effectInfo and IsValid(effectInfo.parent)) then
		if (effectInfo.sound) then
			effectInfo.parent:EmitSound(effectInfo.sound)
		end

		if (effectInfo.effect) then
			ParticleEffect(effectInfo.effect, effectInfo.pos, effectInfo.ang, effectInfo.parent)
		end
	end
end)

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:Draw()
end

