-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/map_floors.lua

local tFloorMaterials = {}

function Aeris.HUD.GetMapFloor(fZ)
	for _, tFloor in ipairs(Aeris.HUD.Config.MapFloors) do
		if fZ >= tFloor.zMin and fZ < tFloor.zMax then
			return tFloor
		end
	end
end

function Aeris.HUD.IsOnMapFloor(vPos, tFloor)
	return Aeris.HUD.GetMapFloor(vPos.z) == tFloor
end

function Aeris.HUD.GetMapFloorMaterial(tFloor)
	local sPath = tFloor.material
	if not tFloorMaterials[sPath] then
		tFloorMaterials[sPath] = Material(sPath, "smooth")
		if tFloor.fallback and tFloorMaterials[sPath]:IsError() then
			tFloorMaterials[sPath] = Material(tFloor.fallback, "smooth")
		end
	end

	return tFloorMaterials[sPath]
end

hook.Add("InitPostEntity", "aeris/hud/preload-map-floors", function()
	for _, tFloor in ipairs(Aeris.HUD.Config.MapFloors) do Aeris.HUD.GetMapFloorMaterial(tFloor) end
end)

