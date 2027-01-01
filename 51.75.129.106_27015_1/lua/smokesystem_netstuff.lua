-- oink.industries
-- lua source: lua/smokesystem_netstuff.lua
include("smokesystem_config.lua")
include("smokesystem_effects.lua")
if CLIENT then
	local rotations = {135, 270, 45}
	net.Receive("smokesystem_updatedrugs", function()
		if !IsValid(LocalPlayer()) then return end
		local bool = net.ReadBool()
		if bool then
			LocalPlayer().SmokeSystemEffects = nil
			LocalPlayer():SetDSP(1)
			return
		else
			LocalPlayer().SmokeSystemEffects = net.ReadTable()
		end
	end)
	net.Receive("smoketray", function()
		local ashtray = net.ReadEntity()
		local ply = net.ReadEntity()
		local activejoints = net.ReadTable()
		if !IsValid(ashtray) or !IsValid(ply) then return end
		ashtray:UpdateSmokes(activejoints, ply)
	end)
	net.Receive("smokesystem_updateswep", function()
		local wep = net.ReadEntity()
		local am = net.ReadFloat()
		local typ = net.ReadFloat()
		local lit = net.ReadBool()
		local stage = net.ReadFloat()
		if !IsValid(wep) then return end
		wep:SetTheShit(am, typ, lit, stage)
	end)
end
