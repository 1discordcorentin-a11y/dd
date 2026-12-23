-- oink.industries
-- lua source: addons/scp_career/lua/scp_career/cl_core.lua
local NET = SCPC.NET

-- Données du joueur local
SCPC.Me = SCPC.Me or { time = 0, level = 1, free = 0, pts = {}, dtime = {}, unl = {}, sync = 0, activeDept = nil }

function SCPC.MyTime()
	return SCPC.Me.time + math.max(0, CurTime() - SCPC.Me.sync)
end

-- Temps interpolé du département (avance si c'est le département actif)
function SCPC.MyDeptTime(deptId)
	if not deptId then return 0 end
	local me = SCPC.Me
	me.dtime = me.dtime or {}
	local base = me.dtime[deptId] or 0
	if me.activeDept == deptId then
		return base + math.max(0, CurTime() - me.sync)
	end
	return base
end

function SCPC.Send(op)
	net.Start(NET)
	net.WriteUInt(op, 2)
end

local readers = {
	[0] = function() -- arbre
		local size = net.ReadUInt(16)
		local tree = util.JSONToTable(util.Decompress(net.ReadData(size)) or "")
		if not tree then return end
		SCPC.SetTree(tree)
		hook.Run("SCPC_TreeUpdated")
	end,
	[1] = function() -- données joueur
		local me = SCPC.Me
		me.time, me.level, me.free = net.ReadUInt(32), net.ReadUInt(8), net.ReadUInt(16)
		me.sync = CurTime()
		me.pts = {}
		for _ = 1, net.ReadUInt(8) do me.pts[net.ReadString()] = net.ReadUInt(16) end
		me.dtime = {}
		for _ = 1, net.ReadUInt(8) do me.dtime[net.ReadString()] = net.ReadUInt(32) end
		me.unl = {}
		for _ = 1, net.ReadUInt(16) do me.unl[net.ReadUInt(16)] = true end
		-- Département actif déduit du job (pour l'interpolation du temps)
		me.activeDept = nil
		local job = RPExtraTeams and RPExtraTeams[LocalPlayer():Team()]
		local nodes = job and SCPC.NodesForJob(job)
		if nodes then me.activeDept = nodes[1].dept end
		hook.Run("SCPC_DataUpdated")
	end,
	[2] = function() -- temps (global + département actif)
		local me = SCPC.Me
		me.dtime = me.dtime or {}
		me.time = net.ReadUInt(32)
		me.level = net.ReadUInt(8)
		me.sync = CurTime()
		if net.ReadBool() then
			local dept = net.ReadString()
			if dept ~= "" then
				me.dtime[dept] = net.ReadUInt(32)
				me.activeDept = dept
			else
				net.ReadUInt(32) -- consommer le payload
				me.activeDept = nil
			end
		else
			me.activeDept = nil
		end
	end,
	[3] = function() SCPC.OpenMenu(net.ReadBool()) end,
	[4] = function()
		local typ, msg = net.ReadUInt(2), net.ReadString()
		notification.AddLegacy(msg, typ, 4)
		surface.PlaySound(typ == NOTIFY_ERROR and "buttons/button10.wav" or "buttons/button14.wav")
	end,
}

net.Receive(NET, function()
	local fn = readers[net.ReadUInt(3)]
	if fn then fn() end
end)

hook.Add("InitPostEntity", "SCPC", function()
	SCPC.Send(0)
	net.SendToServer()
end)

concommand.Add("scpc_menu", function() SCPC.ToggleMenu() end)

