-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/client/cl_furniture.lua
local HCFG = Aeris.Houses.Config
local FURN = Aeris.Houses.Furniture

local ROOM_MARGIN = 16
local LIGHT_DISTANCE = 1500
local LIGHT_LIFETIME = 0.5
local LIGHT_DECAY = 1000
local VECTOR_LIGHT_LIFT = Vector(0, 0, 8)

FURN.Tracked = FURN.Tracked or setmetatable({}, {__mode = "k"})
FURN.Storage = FURN.Storage or {}
FURN.StorageList = FURN.StorageList or {}
FURN.StoredTotal = FURN.StoredTotal or 0
FURN.PlacedCount = FURN.PlacedCount or 0

function FURN.GetOwnedHouse()
	local iOwner = Aeris.Houses.Role.OWNER
	for sId, tRent in pairs(Aeris.Houses.State or {}) do
		if tRent.role == iOwner then return sId end
	end
end

function FURN.GetEditableRoom()
	local sHouse = FURN.GetOwnedHouse()
	local tRoom = sHouse and FURN.Rooms[sHouse]
	if not tRoom or not FURN.IsInRoom(tRoom, LocalPlayer():GetPos(), ROOM_MARGIN) then return end

	return sHouse, tRoom
end

net.Receive("Aeris:Houses:Furniture:Rooms", function()
	for i = 1, net.ReadUInt(8) do
		local tHouse = HCFG.Houses[i]
		if not net.ReadBool() then continue end

		local vOrigin, flYaw = net.ReadVector(), net.ReadFloat()
		if tHouse then
			FURN.SetRoom(tHouse.id, vOrigin, flYaw)
		end
	end
end)

local function SortByName(tA, tB)
	return tA.item.name < tB.item.name
end

net.Receive("Aeris:Houses:Furniture:Storage", function()
	local iPlaced = net.ReadUInt(8)
	local tStorage, tList, iTotal = {}, {}, 0
	for _ = 1, net.ReadUInt(10) do
		local sItem, iCount = net.ReadString(), net.ReadUInt(10)
		local tItem = FURN.ById[sItem]
		if not tItem then continue end

		tStorage[sItem] = iCount
		iTotal = iTotal + iCount
		tList[#tList + 1] = {item = tItem, count = iCount}
	end

	table.sort(tList, SortByName)

	FURN.PlacedCount = iPlaced
	FURN.Storage = tStorage
	FURN.StorageList = tList
	FURN.StoredTotal = iTotal
end)

local function EmitLight(eFurniture, tLight, flDieTime)
	local tDynamic = DynamicLight(eFurniture:EntIndex())
	if not tDynamic then return end

	tDynamic.pos = eFurniture:LocalToWorld(eFurniture:OBBCenter() + VECTOR_LIGHT_LIFT)
	tDynamic.r = tLight.r
	tDynamic.g = tLight.g
	tDynamic.b = tLight.b
	tDynamic.brightness = tLight.brightness
	tDynamic.size = tLight.size
	tDynamic.decay = LIGHT_DECAY
	tDynamic.dietime = flDieTime
end

hook.Add("Think", "Aeris:Houses:FurnitureLights", function()
	local vEye = EyePos()
	local flDieTime = CurTime() + LIGHT_LIFETIME
	local flMaxSqr = LIGHT_DISTANCE * LIGHT_DISTANCE
	for eFurniture in pairs(FURN.Tracked) do
		if not IsValid(eFurniture) or eFurniture:IsDormant() or eFurniture:GetCarried() then continue end

		local tItem = FURN.ById[eFurniture:GetItemId()]
		if not tItem or not tItem.light or eFurniture:GetPos():DistToSqr(vEye) > flMaxSqr then continue end

		EmitLight(eFurniture, tItem.light, flDieTime)
	end
end)

