-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fishing/client/main.lua
local VIEW_VALUES = 6

concommand.Add("aeris_canne_vue", function(_, _, tArgs)
	local tView = Aeris.Fishing.Config.ViewModel
	local tValues = {}
	for iArg = 1, VIEW_VALUES do
		tValues[iArg] = tonumber(tArgs[iArg])
	end

	if #tValues == VIEW_VALUES then
		tView.Forward, tView.Right, tView.Up = tValues[1], tValues[2], tValues[3]
		tView.Angle = Angle(tValues[4], tValues[5], tValues[6])
	else
		print("aeris_canne_vue <avant> <droite> <haut> <tangage> <lacet> <roulis>")
	end

	print(string.format("Forward = %g, Right = %g, Up = %g", tView.Forward, tView.Right, tView.Up))
	print(string.format("Angle = Angle(%g, %g, %g)", tView.Angle.p, tView.Angle.y, tView.Angle.r))
end)

