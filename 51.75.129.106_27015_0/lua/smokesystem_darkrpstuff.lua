-- oink.industries
-- lua source: lua/smokesystem_darkrpstuff.lua
include("smokesystem_config.lua")
local thebigbadtable = {
["strains"] = {"Bubba Kush", "Luke Skywalker", "Maui Wowie", "OG Kush", "Pineapple Express"},
["weps"] = {"bubba", "luke", "maui", "og", "pineapple"}
}
hook.Add("loadCustomDarkRPItems", "addsmokesystements", function()
	if SmokeCFG.DrugsDarkRPCategory != "Other" then
		DarkRP.createCategory{
			name = SmokeCFG.DrugsDarkRPCategory,
			categorises = "shipments",
			startExpanded = true,
			color = SmokeCFG.CategoryColor,
			canSee = function(ply)
				if #SmokeCFG.WhoCanSeeCategory < 1 then
					return true
				else
					return table.HasValue(SmokeCFG.WhoCanSeeCategory, ply:Team())
				end
			end,
			sortOrder = SmokeCFG.CategorySortOrder
		}
	end
	for i = 1, 5 do
		DarkRP.createShipment(string.format(SmokeCFG.BluntShipmentFormat, thebigbadtable["strains"][i]), {
			model = "models/legendofrobbo/cigar/cigar.mdl",
			entity = "dmod_blunt"..thebigbadtable["weps"][i],
			price = SmokeCFG.PriceOfBluntShipment,
			amount = SmokeCFG.NumOfBluntsPerShip,
			separate = false,
			pricesep = 0,
			customCheck = function(ply)
				if #SmokeCFG.AllowedBluntJobs < 1 then return true end
				return table.HasValue(SmokeCFG.AllowedBluntJobs, ply:Team())
			end,
			category = SmokeCFG.DrugsDarkRPCategory
		})
	end
	for i = 1, 5 do
		DarkRP.createShipment(string.format(SmokeCFG.JointShipmentFormat, thebigbadtable["strains"][i]), {
			model = "models/legendofrobbo/joint/joint_mesh.mdl",
			entity = "dmod_joint"..thebigbadtable["weps"][i],
			price = SmokeCFG.PriceOfJointShipment,
			amount = SmokeCFG.NumOfJointsPerShip,
			separate = false,
			pricesep = 0,
			customCheck = function(ply)
				if #SmokeCFG.AllowedJointJobs < 1 then return true end
				return table.HasValue(SmokeCFG.AllowedJointJobs, ply:Team())
			end,
			category = SmokeCFG.DrugsDarkRPCategory
		})
	end
	DarkRP.createShipment(SmokeCFG.CigShipmentName, {
		model = "models/customhq/cig_w.mdl",
		entity = "dmod_cigarettes",
		price = SmokeCFG.PriceOfCigsShipment,
		amount = SmokeCFG.NumOfCigsPerShip,
		separate = false,
		pricesep = 0,
		customCheck = function(ply)
			if #SmokeCFG.AllowedCigJobs < 1 then return true end
			return table.HasValue(SmokeCFG.AllowedCigJobs, ply:Team())
		end,
		category = SmokeCFG.DrugsDarkRPCategory
	})
	DarkRP.createShipment(SmokeCFG.MethShipmentName, {
		model = "models/legendofrobbo/cigar/pipew.mdl",
		entity = "dmod_methpipe",
		price = SmokeCFG.PriceOfMethShipment,
		amount = SmokeCFG.NumOfMethPipesPerShip,
		separate = false,
		pricesep = 0,
		customCheck = function(ply)
			if #SmokeCFG.AllowedMethJobs < 1 then return true end
			return table.HasValue(SmokeCFG.AllowedMethJobs, ply:Team())
		end,
		category = SmokeCFG.DrugsDarkRPCategory
	})
end)
