-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/marketplace/sh_mule.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Mule = zgo2.Mule or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

function zgo2.Mule.GetData(MuleID)
	return zgo2.config.Mules[MuleID]
end

function zgo2.Mule.GetCost(MuleID)
	return zgo2.config.Mules[MuleID].cost
end

function zgo2.Mule.CanUse(MuleID,ply)
	local MuleData = zgo2.Mule.GetData(MuleID)
	if not MuleData then return false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	// Does the player have the correct job to use this mule?
	if MuleData.jobs and table.Count(MuleData.jobs) > 0 and not MuleData.jobs[zclib.Player.GetJob(ply)] then
		zclib.PanelNotify.Create(ply,zgo2.language[ "WrongJob" ], 1)
		zclib.Notify(ply, zclib.table.JobToString(MuleData.jobs), 1)
		return false
	end

	// Does the player have the correct rank to use this mule?
	if MuleData.ranks and table.Count(MuleData.ranks) > 0 and not zclib.Player.RankCheck(ply, MuleData.ranks) then
		zclib.PanelNotify.Create(ply,zgo2.language[ "WrongRank" ], 1)
		zclib.Notify(ply, zclib.table.ToString(MuleData.ranks), 1)
		return false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

