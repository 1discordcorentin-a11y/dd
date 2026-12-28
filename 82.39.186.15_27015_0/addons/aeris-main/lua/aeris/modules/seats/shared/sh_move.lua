-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/seats/shared/sh_move.lua
local CFG = Aeris.Seats.Config

hook.Add("StartCommand", "aeris/seats/keep-upright", function(ply, cmd)
	if Aeris.Seats.IsSeated(ply) then cmd:RemoveKey(IN_DUCK) end
end)

hook.Add("PlayerSwitchWeapon", "aeris/seats/keep-hands-free", function(ply, _, weapon)
	if not Aeris.Seats.IsSeated(ply) or not IsValid(weapon) or CFG.Weapons[weapon:GetClass()] then return end

	return true
end)

hook.Add("CalcMainActivity", "aeris/seats/pose", function(ply)
	local pose = Aeris.Seats.GetPose(ply)
	if not pose then return end

	local sequence = ply:LookupSequence(pose.sequence)
	if sequence < 0 then return end

	return ACT_INVALID, sequence
end)

hook.Add("UpdateAnimation", "aeris/seats/pose-rate", function(ply)
	if not Aeris.Seats.IsSeated(ply) then return end

	ply:SetPlaybackRate(1)

	return true
end)

