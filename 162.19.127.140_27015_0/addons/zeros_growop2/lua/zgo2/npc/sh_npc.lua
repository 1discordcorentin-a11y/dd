-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/npc/sh_npc.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.NPC = zgo2.NPC or {}
zgo2.NPC.List = zgo2.NPC.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

/*
	Check if the player is allowed to buy this bong
*/
function zgo2.NPC.CanBuyBong(ply,id)
	local BongData = zgo2.Bong.GetData(id)
	if not BongData then return end

	local CanBuy = true

	// Does the player have the correct job to buy this item?
	if BongData.jobs and table.Count(BongData.jobs) > 0 and not BongData.jobs[zclib.Player.GetJob(ply)] then
		CanBuy = false
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

	// Does the player have the correct rank to buy this item?
	if BongData.ranks and table.Count(BongData.ranks) > 0 and not zclib.Player.RankCheck(ply, BongData.ranks) then
		CanBuy = false
	end

	return CanBuy
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

/*
	Checks if the players is customer
*/
function zgo2.NPC.IsCustomer(ply)
	local job = zclib.Player.GetJob(ply)
	local CorrectJob = true

	if zgo2.config.NPC.jobs and table.Count(zgo2.config.NPC.jobs) > 0 and zgo2.config.NPC.jobs[ job ] ~= true then
		CorrectJob = false
	end

	return CorrectJob
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

