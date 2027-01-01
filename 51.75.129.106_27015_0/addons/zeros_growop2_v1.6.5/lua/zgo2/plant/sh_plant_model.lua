-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/plant/sh_plant_model.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4

	Setsup all the diffrent plant shapes

*/
zgo2.Plant.Shapes = {}
local function AddPlantShape(data) return table.insert(zgo2.Plant.Shapes,data) end
AddPlantShape("models/zerochain/props_growop2/zgo2_plant01.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant02.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant03.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant04.mdl")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

	Small system to force update the plants model if requested by the SERVER
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

*/
if SERVER then
	util.AddNetworkString("zgo2.Plant.UpdateModel")

	function zgo2.Plant.UpdateModel(Plant)
		net.Start("zgo2.Plant.UpdateModel", true)
		net.WriteEntity(Plant)
		net.Broadcast()
	end
else
	net.Receive("zgo2.Plant.UpdateModel", function(len)
		zclib.Debug_Net("zgo2.Plant.UpdateModel", len)
		local Plant = net.ReadEntity()
		if not IsValid(Plant) then return end
		if not Plant:IsValid() then return end
		zgo2.Plant.UpdateModel(Plant)
	end)
end

