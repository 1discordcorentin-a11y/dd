-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/roundcontroller/cl_round_controller.lua
-- Client side of the round controller. The timer is drawn by the HTML HUD (hud/), from JailBreak.Round.
JailBreak.Round = JailBreak.Round or { active = false, endsAt = nil }

net.Receive("updateRoundStatus", function()
	local active = net.ReadBool()
	local remaining = net.ReadFloat() -- seconds left, so a player joining mid-round gets the right time
	JailBreak.Round.active = active
	JailBreak.Round.endsAt = active and (CurTime() + remaining) or nil
end)

