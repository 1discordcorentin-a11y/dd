-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/autorun/marnal_mrp_marnal_vehicle_liveries.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
if SERVER then AddCSLuaFile() end
MarnalLiveries = MarnalLiveries or {}
local LIVERY = MarnalLiveries
LIVERY.French = {
	{name = "Marnal / Tenues françaises / ancien trois tons CAM 86", texture = "marder_fr_cam86"},
	{name = "Marnal / Tenues françaises / CAMTAC Europe", texture = "marder_fr_camtac_europe"},
	{name = "Marnal / Tenues françaises / CAMTAC desert", texture = "marder_fr_camtac_desert"},
	{name = "Marnal / Tenues françaises / CAMTAC neige", texture = "marder_fr_camtac_neige"},
}
local NATIONS = {marnal_mrp_sw_marder1a5 = "de", marnal_mrp_sw_marder1a5_fr = "fr", marnal_mrp_sw_marder1a5_ru = "ru", marnal_mrp_sw_marder1a5_kp = "kp"}
local FIXED_SKINS = {de = 4, ru = 5, kp = 6}
-- Apply() runs up to 3 times per frame per Marder (OnFrame, PreDraw, PreDrawTranslucent).
local LIVERY_SLOTS = {0, 7}

function LIVERY.Nation(vehicle)
	return IsValid(vehicle) and NATIONS[vehicle:GetClass()]
end

function LIVERY.Texture(vehicle)
	local nation = LIVERY.Nation(vehicle)
	if not nation then return end
	local selection = nation == "fr" and math.Clamp(vehicle:GetSkin() + 1, 1, #LIVERY.French)
	return "marnal/vehicules/ws/liveries/" .. (selection and LIVERY.French[selection].texture or "marder_" .. nation)
end

function LIVERY.Owner(vehicle)
	local owner = vehicle.CPPIGetOwner and vehicle:CPPIGetOwner()
	if IsValid(owner) then return owner end
	if SERVER and vehicle.GetCreator then return vehicle:GetCreator() end
	return vehicle:GetNWEntity("MarnalLiveryOwner")
end

function LIVERY.CanChange(player, vehicle)
	if not IsValid(player) or not player:IsPlayer() then return false end
	if LIVERY.Nation(vehicle) ~= "fr" or not vehicle.GetHP or vehicle:GetHP() <= 0 then return false end
	if gamemode.Call("CanProperty", player, "marnal_french_camo", vehicle) == false then return false end
	local owner = LIVERY.Owner(vehicle)
	return player:IsAdmin() or owner == player or vehicle:GetDriver() == player
end

function LIVERY.SetFrench(player, vehicle, selection)
	if not SERVER or not LIVERY.CanChange(player, vehicle) or not LIVERY.French[selection] then return false end
	vehicle:SetSkin(selection - 1)
	vehicle:SetNWInt("MarnalFrenchCamo", selection)
	vehicle.MarnalNativeSkinsReady = true
	duplicator.StoreEntityModifier(vehicle, "MarnalFrenchCamo", {selection = selection})
	return true
end

for index in ipairs(LIVERY.French) do properties.Remove("marnal_french_camo_" .. index) end
properties.Add("marnal_french_camo", {
	MenuLabel = "Skins - France",
	Order = 601,
	MenuIcon = "icon16/paintcan.png",
	Filter = function(_, vehicle, player) return LIVERY.CanChange(player, vehicle) end,
	Action = function() end,
	MenuOpen = function(self, option, vehicle)
		local submenu = option:AddSubMenu()
		for index, definition in ipairs(LIVERY.French) do
			local selection = index
			local item = submenu:AddOption(definition.name)
			item:SetRadio(true) item:SetIsCheckable(true)
			item:SetChecked(vehicle:GetSkin() == selection - 1)
			item.OnChecked = function(_, checked)
				if not checked then return end
				self:MsgStart() net.WriteEntity(vehicle) net.WriteUInt(selection, 3) self:MsgEnd()
			end
		end
	end,
	Receive = function(_, _, player)
		local vehicle, selection = net.ReadEntity(), net.ReadUInt(3)
		if not properties.CanBeTargeted(vehicle, player) then return end
		LIVERY.SetFrench(player, vehicle, selection)
	end,
})

hook.Add("CanProperty", "MarnalLiveries.LockNation", function(_, property, vehicle)
	if LIVERY.Nation(vehicle) and (property == "skin" or property == "material") then return false end
end)
hook.Add("CanTool", "MarnalLiveries.LockNation", function(_, trace, mode)
	if LIVERY.Nation(trace.Entity) and (mode == "material" or mode == "submaterial" or mode == "submaterial2") then return false end
end)

if SERVER then
	function LIVERY.Sync(vehicle)
		local nation = LIVERY.Nation(vehicle)
		if not nation or not vehicle.GetHP or vehicle:GetHP() <= 0 or vehicle:GetModel() ~= vehicle.MDL then return end
		vehicle:SetNWEntity("MarnalLiveryOwner", LIVERY.Owner(vehicle) or NULL)
		if not vehicle.MarnalNativeSkinsReady then
			local legacy = vehicle:GetNWInt("MarnalFrenchCamo", 0)
			if nation == "fr" and legacy > 0 then vehicle:SetSkin(math.Clamp(legacy - 1, 0, 3)) end
			vehicle.MarnalNativeSkinsReady = true
		end
		local skin = FIXED_SKINS[nation] or math.Clamp(vehicle:GetSkin(), 0, 3)
		if vehicle:GetSkin() ~= skin then vehicle:SetSkin(skin) end
		if vehicle:GetMaterial() ~= "" then vehicle:SetMaterial("") end
		for _, slot in ipairs(LIVERY_SLOTS) do
			if vehicle:GetSubMaterial(slot) ~= "" then vehicle:SetSubMaterial(slot, "") end
		end
	end
	hook.Add("OnEntityCreated", "MarnalLiveries.NativeSkin", function(vehicle)
		timer.Simple(0, function() if IsValid(vehicle) then LIVERY.Sync(vehicle) end end)
	end)
	timer.Create("MarnalLiveries.NativeSkins", 0.25, 0, function()
		for _, vehicle in ipairs(ents.FindByClass("marnal_mrp_sw_marder1a5*")) do LIVERY.Sync(vehicle) end
	end)
	duplicator.RegisterEntityModifier("MarnalFrenchCamo", function(_, vehicle, data)
		if LIVERY.Nation(vehicle) ~= "fr" then return end
		local selection = math.Clamp(math.floor(tonumber(data.selection) or 1), 1, #LIVERY.French)
		vehicle:SetSkin(selection - 1)
		vehicle:SetNWInt("MarnalFrenchCamo", selection)
		vehicle.MarnalNativeSkinsReady = true
	end)
	return
end

function LIVERY.Apply(vehicle)
	if vehicle:GetHP() <= 0 or vehicle:GetModel() ~= vehicle.MDL then return end
	local material = LIVERY.Texture(vehicle)
	if not material then return end
	if vehicle:GetMaterial() ~= "" then vehicle:SetMaterial("") end
	for _, slot in ipairs(LIVERY_SLOTS) do
		if vehicle:GetSubMaterial(slot) ~= "" then vehicle:SetSubMaterial(slot, "") end
	end
	local skin = FIXED_SKINS[LIVERY.Nation(vehicle)] or math.Clamp(vehicle:GetSkin(), 0, 3)
	if vehicle:GetSkin() ~= skin then vehicle:SetSkin(skin) end
	vehicle.MarnalAppliedLivery = material
end

local emblems, meshes = {}, {}
-- Each texture has the same visible height (half its canvas), with native
-- proportions. These bounds give 14 units on the sides/nose and 12 on the door.
local PATCHES = {
	{name = "left", axis = "x", low = -74, high = -46, bottom = 41.25, top = 69.25, direction = 1},
	{name = "right", axis = "x", low = -74, high = -46, bottom = 41.25, top = 69.25, direction = -1},
	{name = "front", axis = "y", low = -14, high = 14, bottom = 23, top = 51, direction = 1},
	{name = "rear", axis = "y", low = -12, high = 12, bottom = 36.5, top = 60.5, direction = -1},
}
local function createEmblemMesh(vehicle)
	vehicle:SetupBones()
	local modelMeshes, bind = util.GetModelMeshes(vehicle:GetModel(), 0, 0, 0)
	local inverse = Matrix()
	inverse:SetTranslation(vehicle:GetPos()) inverse:SetAngles(vehicle:GetAngles()) inverse:Invert()
	local transforms, inverseBones = {}, {}
	for id, pose in pairs(bind or {}) do
		local bone = vehicle:GetBoneMatrix(id)
		if bone then
			transforms[id] = inverse * bone * pose.matrix
			inverseBones[id] = (inverse * bone):GetInverse()
		end
	end
	local function position(vertex)
		local result, total = Vector(), 0
		for _, influence in ipairs(vertex.weights or {}) do
			if not transforms[influence.bone] then continue end
			result = result + (transforms[influence.bone] * vertex.pos) * influence.weight
			total = total + influence.weight
		end
		return total > 0 and result or vertex.pos
	end
	local function vertexNormal(vertex)
		local result, total = Vector(), 0
		for _, influence in ipairs(vertex.weights or {}) do
			local transform = transforms[influence.bone]
			if not transform then continue end
			result = result + ((transform * (vertex.pos + vertex.normal)) - transform * vertex.pos) * influence.weight
			total = total + influence.weight
		end
		return (total > 0 and result or vertex.normal):GetNormalized()
	end
	local function clip(polygon, axis, boundary, direction)
		local output = {}
		local previous = polygon[#polygon]
		if not previous then return output end
		for _, current in ipairs(polygon) do
			local a, b = (previous[axis] - boundary) * direction, (current[axis] - boundary) * direction
			if (a >= 0) ~= (b >= 0) then output[#output + 1] = LerpVector(a / (a - b), previous, current) end
			if b >= 0 then output[#output + 1] = current end
			previous = current
		end
		return output
	end
	local groups = {}
	for _, part in ipairs(modelMeshes or {}) do
		if not string.find(part.material, "/m_body", 1, true) and not string.find(part.material, "/liveries/marder_", 1, true) then continue end
		for index = 1, #part.triangles, 3 do
			local a, b, c = position(part.triangles[index]), position(part.triangles[index + 1]), position(part.triangles[index + 2])
			local normal = vertexNormal(part.triangles[index])
			local center = (a + b + c) / 3
			local influence = (part.triangles[index].weights or {})[1]
			local boneID = influence and influence.bone
			local localize = boneID and inverseBones[boneID]
			if not localize then continue end
			for _, patch in ipairs(PATCHES) do
				local side = patch.axis == "x"
				local facing = side and normal.y * patch.direction > 0.98 and center.y * patch.direction > 57
					or not side and normal.x * patch.direction > 0.85 and center.x * patch.direction > (patch.direction > 0 and 118 or 95)
				if not facing then continue end
				local polygon = clip({a, b, c}, patch.axis, patch.low, 1)
				polygon = clip(polygon, patch.axis, patch.high, -1)
				polygon = clip(polygon, "z", patch.bottom, 1)
				polygon = clip(polygon, "z", patch.top, -1)
				if #polygon < 3 then continue end
				local key = patch.name .. ":" .. boneID
				groups[key] = groups[key] or {vertices = {}, bone = boneID, patch = patch.name, key = key}
				local triangles = groups[key].vertices
				local localNormal = ((localize * (center + normal)) - localize * center):GetNormalized()
				local function vertex(point)
					local coordinate = point[patch.axis]
					local reverse = side and patch.direction > 0 or not side and patch.direction < 0
					return {pos = localize * (point + normal * 0.09), normal = localNormal,
						u = reverse and (patch.high - coordinate) / (patch.high - patch.low) or (coordinate - patch.low) / (patch.high - patch.low),
						v = (patch.top - point.z) / (patch.top - patch.bottom), color = color_white}
				end
				for point = 2, #polygon - 1 do
					triangles[#triangles + 1] = vertex(polygon[1])
					triangles[#triangles + 1] = vertex(polygon[point])
					triangles[#triangles + 1] = vertex(polygon[point + 1])
				end
			end
		end
	end
	local result = {groups = {}, triangles = 0, parts = {}}
	for _, group in pairs(groups) do
		group.object = Mesh()
		group.object:BuildFromTriangles(group.vertices)
		group.origin, group.normal = Vector(), Vector()
		for _, vertex in ipairs(group.vertices) do group.origin = group.origin + vertex.pos group.normal = group.normal + vertex.normal end
		group.origin = group.origin / #group.vertices
		group.normal:Normalize()
		result.triangles = result.triangles + #group.vertices / 3
		result.parts[group.patch] = (result.parts[group.patch] or 0) + #group.vertices / 3
		group.vertices = nil
		result.groups[#result.groups + 1] = group
	end
	return result.triangles > 0 and result or nil
end

function LIVERY.DrawEmblems(vehicle)
	local nation = LIVERY.Nation(vehicle)
	if not nation or vehicle:GetHP() <= 0 or vehicle:GetModel() ~= vehicle.MDL then return end
	emblems[nation] = emblems[nation] or Material(MarnalPackChemins.Material("marnal/vehicules/emblems/00f4ccdf/" .. nation))
	local model = vehicle:GetModel()
	meshes[model] = meshes[model] or createEmblemMesh(vehicle)
	if not meshes[model] then return end
	vehicle.MarnalInsigniaTriangles = meshes[model].triangles
	vehicle.MarnalInsigniaParts = meshes[model].parts
	vehicle.MarnalMarkingLights = vehicle.MarnalMarkingLights or {}
	local material = emblems[nation]
	local originalColor = material:GetVector("$color") or Vector(1, 1, 1)
	for _, group in ipairs(meshes[model].groups) do
		local transform = vehicle:GetBoneMatrix(group.bone)
		if not transform then continue end
		local light = vehicle.MarnalMarkingLights[group.key]
		if not light or RealTime() >= light.nextUpdate then
			local origin = transform * group.origin
			local normal = ((transform * (group.origin + group.normal)) - origin):GetNormalized()
			local color = render.ComputeLighting(origin + normal * 2, normal)
			light = {color = Vector(math.Clamp(color.x, 0, 1), math.Clamp(color.y, 0, 1), math.Clamp(color.z, 0, 1)), nextUpdate = RealTime() + 0.2}
			vehicle.MarnalMarkingLights[group.key] = light
		end
		material:SetVector("$color", light.color)
		render.SetMaterial(MarnalPackChemins.Material(material))
		cam.PushModelMatrix(transform) group.object:Draw() cam.PopModelMatrix()
	end
	material:SetVector("$color", originalColor)
end

hook.Add("ShutDown", "MarnalLiveries.ReleaseMeshes", function()
	for _, entry in pairs(meshes) do for _, group in ipairs(entry.groups) do group.object:Destroy() end end
end)

