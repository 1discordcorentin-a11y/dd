-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/55-fading-doors.lua
















KAVEN.FadingDoors = KAVEN.FadingDoors or {}
local FD = KAVEN.FadingDoors

FD.MessageCrochet = "Une fading door ne se crochète pas : il faut son code, son bouton, ou un mandat de police."


function FD.Est(ent)
	return IsValid(ent) and (ent.isFadingDoor == true or ent.fadeActivate ~= nil)
end



hook.Add("canLockpick", "kaven_fading_doors", function(ply, ent)
	if not FD.Est(ent) then return end
	if SERVER and IsValid(ply) and ply:IsPlayer() and (ply.KvnFDMessage or 0) < CurTime() then
		ply.KvnFDMessage = CurTime() + 3
		if DarkRP and DarkRP.notify then DarkRP.notify(ply, 1, 5, FD.MessageCrochet) end
	end
	return false
end)


if GAMEMODE and GAMEMODE.Config then GAMEMODE.Config.lockpickfading = false end

