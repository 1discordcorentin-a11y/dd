-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/mini_events/client/cl_main.lua
local MiniEvents = Aeris.MiniEvents

net.Receive("Aeris.MiniEvents:State", function()
	local sId = net.ReadString()
	local tKind = MiniEvents:GetKind(sId)
	if not tKind then
		MiniEvents.Current = nil

		return
	end

	local tEvent = {
		id = sId,
		kind = tKind,
		active = net.ReadBool(),
		startsAt = net.ReadFloat(),
		endsAt = net.ReadFloat(),
		pos = net.ReadVector(),
		biome = net.ReadString(),
		pokemon = net.ReadString(),
	}
	tEvent.place = MiniEvents:GetPlace(tEvent)
	MiniEvents.Current = tEvent
end)

hook.Add("InitPostEntity", "aeris/mini_events/request-state", function()
	net.Start("Aeris.MiniEvents:Sync")
	net.SendToServer()
end)

