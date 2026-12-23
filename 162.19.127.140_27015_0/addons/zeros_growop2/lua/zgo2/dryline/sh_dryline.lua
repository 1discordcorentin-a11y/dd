-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/dryline/sh_dryline.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Dryline = zgo2.Dryline or {}

/*

	Drylines are used to dry weed, they are 2 anker points connected by a rope / line

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

/*
	How many branches can fit on that rope
*/
function zgo2.Dryline.GetBranchLimit(Dryline)
	if Dryline.BranchLimit == nil then
		Dryline.BranchLimit = math.Clamp(math.Round(Dryline:GetPos():Distance(Dryline:GetEndPoint()) / 15),2,zgo2.config.Dryline.BranchLimit)
	end
	return Dryline.BranchLimit
end

/*
	How much does this rope cost
*/
function zgo2.Dryline.GetCost(startPos,endPos)
	return math.Round((startPos:Distance(endPos) / 10) * zgo2.config.Dryline.CostPerUnit)
end

/*
	Returns how long it takes for this weedbranch spot to dry
*/
function zgo2.Dryline.GetTime(Dryline,spot)
	if not Dryline.WeedBranches[spot] then return 0 end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

	local drytime = zgo2.config.Dryline.DryTime
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

	// TODO Modify drytime later when a fan is pointed at this spot

	return drytime
end

/*
	Returns if the weedbranch is done drying
*/
function zgo2.Dryline.IsDried(Dryline,spot)
	if not Dryline.WeedBranches[spot] then return false end
	return CurTime() > (Dryline.WeedBranches[spot].time + zgo2.Dryline.GetTime(Dryline,spot))
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

