-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/util/player/sh_player.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Player = zgo2.Player or {}

/*
	Checks if the player is a weed grower
*/
function zgo2.Player.IsWeedGrower(ply)
	local job = zclib.Player.GetJob(ply)
	local CorrectJob = true

	if (zgo2.config.Jobs.Pro and table.Count(zgo2.config.Jobs.Pro) > 0 and zgo2.config.Jobs.Pro[ job ] ~= true) and (zgo2.config.Jobs.Basic and table.Count(zgo2.config.Jobs.Basic) > 0 and zgo2.config.Jobs.Basic[ job ] ~= true) and (zgo2.config.Jobs.Amateur and table.Count(zgo2.config.Jobs.Amateur) > 0 and zgo2.config.Jobs.Amateur[ job ] ~= true) then
		CorrectJob = false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	return CorrectJob
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

/*
	Performs a rank and job check for the provided player and data
*/
function zgo2.Player.CanUse(ply,data)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

	// Does the player have the correct job to buy this item?
	if data.jobs and table.Count(data.jobs) > 0 and not data.jobs[zclib.Player.GetJob(ply)] then return false , true , false end

	// Does the player have the correct rank to buy this item?
	if data.ranks and table.Count(data.ranks) > 0 and not zclib.Player.RankCheck(ply, data.ranks) then return false , false ,true end
	return true
end

