-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_map.lua
local doors = {func_door = true, func_door_rotating = true, prop_door_rotating = true}
local editorPermission = "dm_editor"
local camiEditorPermission = "Dynamic 3D Minimap - Edit Map"

LD_Intranet.MapPointPaletteOrder = {"default", "safe", "euclid", "keter"}
LD_Intranet.MapPointPalette = {
	default = {label = "Par défaut"},
	safe = {label = "Safe", color = Color(91, 207, 129)},
	euclid = {label = "Euclid", color = Color(255, 154, 65)},
	keter = {label = "Keter", color = Color(244, 81, 91)},
}
for _, id in ipairs(LD_Intranet.DeptOrder) do
	local dept = LD_Intranet.Departments[id]
	local key = "dept_" .. id
	LD_Intranet.MapPointPaletteOrder[#LD_Intranet.MapPointPaletteOrder + 1] = key
	LD_Intranet.MapPointPalette[key] = {label = dept.title, color = dept.color}
end

-- Enregistre la permission dans les grades SAM, côté serveur et dans leur interface.
local function registerEditorPermission()
	if not sam or not sam.permissions or sam.permissions.get_index(editorPermission) then return end
	sam.permissions.add(editorPermission, "A.R.O.S.", "superadmin")
end

registerEditorPermission()
hook.Add("SAM.LoadedRanks", "LD_Intranet.MapEditorPermission", registerEditorPermission)
hook.Add("InitPostEntity", "LD_Intranet.MapEditorPermission", registerEditorPermission)

-- Autorise la gestion des lieux et des ascenseurs A.R.O.S.
-- @param ply Player  @return boolean
function LD_Intranet.CanManageMapLocations(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	-- SAM expose aussi les privilèges CAMI dans HasPermission pour les hooks synchrones.
	return ply.HasPermission ~= nil and (ply:HasPermission(editorPermission) == true
		or ply:HasPermission(camiEditorPermission) == true)
end

-- Vérifie le droit d’édition pour l’affichage du bouton et les requêtes serveur.
-- @param ply Player  @param callback function(boolean)
function LD_Intranet.CanEditMap(ply, callback)
	if not IsValid(ply) then return callback(false) end
	if LD_Intranet.CanManageMapLocations(ply) then return callback(true) end

	local cami = _G.CAMI
	local permissions = DynamicMinimap and DynamicMinimap.Permissions
	if not cami or not isfunction(cami.PlayerHasAccess) or not permissions
		or not permissions.RegisterCAMIPrivilege() then return callback(false) end

	local function done(allowed)
		if not callback then return end
		local respond = callback
		callback = nil
		respond(allowed == true and IsValid(ply))
	end

	local ok = pcall(cami.PlayerHasAccess, ply, permissions.EDITOR_PRIVILEGE, done)
	if not ok then done(false) end
	if callback then timer.Simple(10, function() done(false) end) end
end

-- Reconnaît un battant d’après sa porte parente, même si sa collision appartient à un prop ou un brush.
-- @param ent Entity  @param includeLinked boolean  @return boolean
local function isDoorAssembly(ent, includeLinked)
	for _ = 1, 16 do
		if not IsValid(ent) then return false end
		local class = ent:GetClass()
		if doors[class] or (CLIENT and ent:GetNWBool("ld_intranet_map_door"))
			or (includeLinked and ent:GetNWInt("scpkc_door_src", -1) >= 0) then return true end
		-- Source rattache les collisions physiques animées à leur propriétaire.
		local parent
		if class == "phys_bone_follower" then parent = ent:GetOwner() end
		if not IsValid(parent) then parent = ent:GetParent() end
		if not IsValid(parent) then parent = ent:GetMoveParent() end
		ent = parent
	end
	return false
end

-- Renvoie true pour les portes et les pièces qui se déplacent avec elles.
-- @param ent Entity  @return boolean
function LD_Intranet.IsMapDoor(ent)
	return isDoorAssembly(ent, true)
end

-- Filtre de trace pour un joueur : true conserve l'obstacle dans la trace.
function LD_Intranet.MapPassageFilter(ply)
	return function(ent) return ent ~= ply and not LD_Intranet.IsMapDoor(ent) end
end

local anchorProbeHeight = Vector(0, 0, 24)
local passageProbeHeight = Vector(0, 0, 28)
local lowProbeHeight = Vector(0, 0, 12)
local highProbeHeight = Vector(0, 0, 40)
local passageMins, passageMaxs = Vector(-6, -6, -4), Vector(6, 6, 4)
local narrowMins, narrowMaxs = Vector(-3, -3, -4), Vector(3, 3, 4)

-- Vérifie le passage et adapte la hauteur si la sonde touche un sol ou plafond en displacement.
-- @param ply Player  @param from Vector  @param to Vector  @param useHull boolean?
-- @param narrow boolean?  @return boolean, table? obstruction
function LD_Intranet.IsMapPassageClear(ply, from, to, useHull, narrow)
	local passageFilter = LD_Intranet.MapPassageFilter(ply)
	local trace = {
		filter = function(ent) return not ent:IsPlayer() and passageFilter(ent) end,
		mask = MASK_PLAYERSOLID,
	}
	local run = useHull and util.TraceHull or util.TraceLine
	if useHull then
		trace.mins, trace.maxs = narrow and narrowMins or passageMins, narrow and narrowMaxs or passageMaxs
	end
	local function probe(height)
		trace.start, trace.endpos = from + height, to + height
		return run(trace)
	end

	local hit = probe(useHull and passageProbeHeight or anchorProbeHeight)
	if not hit.Hit and not hit.StartSolid then return true end
	if not hit.HitWorld or (hit.HitTexture ~= "**displacement**" and (hit.DispFlags or 0) == 0) then return false, hit end

	-- Une paroi reste bloquante. Seuls le sol et le plafond changent la hauteur de la sonde.
	local normalZ = hit.HitNormal.z
	if math.abs(normalZ) <= 0.4 then return false, hit end
	local retry = probe(normalZ > 0 and highProbeHeight or lowProbeHeight)
	if retry.Hit or retry.StartSolid then return false, retry end
	return true
end

-- Formate une collision pour le diagnostic console du GPS.
-- @param hit table?  @return string
function LD_Intranet.DescribeMapTrace(hit)
	if not hit then return "libre" end
	local ent = hit.Entity
	local class = hit.HitWorld and "worldspawn" or "inconnue"
	local details = ""
	if IsValid(ent) and not hit.HitWorld then
		class = ent:GetClass() .. "#" .. ent:EntIndex()
		local parent, owner = ent:GetParent(), ent:GetOwner()
		details = string.format(" parent=%s owner=%s porte=%s",
			IsValid(parent) and parent:GetClass() or "-", IsValid(owner) and owner:GetClass() or "-",
			tostring(LD_Intranet.IsMapDoor(ent)))
		if SERVER and ent:CreatedByMap() then details = details .. " mapID=" .. ent:MapCreationID() end
	end
	return (string.format("%s%s mat=%s impact=%s normale=%s fraction=%.3f startSolid=%s",
		class, details, hit.HitTexture or "-", tostring(hit.HitPos), tostring(hit.HitNormal),
		hit.Fraction or 0, tostring(hit.StartSolid)):gsub("[^ -~]", "?"))
end

if SERVER then
	-- Désactive les vues autonomes du Workshop tout en laissant le rendu à la tablette.
	local function disableStandaloneMinimap()
		local enabled = GetConVar("dm_sv_enabled")
		if enabled and enabled:GetBool() then enabled:SetBool(false) end
	end
	disableStandaloneMinimap()
	hook.Add("InitPostEntity", "LD_Intranet.TabletOnlyMinimap", disableStandaloneMinimap)
	cvars.AddChangeCallback("dm_sv_enabled", function()
		timer.Simple(0, disableStandaloneMinimap)
	end, "LD_Intranet.TabletOnlyMinimap")

	-- Les requêtes d'ouverture et de sauvegarde passent par le même contrôle serveur.
	local function bindEditorPermission()
		local permissions = DynamicMinimap and DynamicMinimap.Permissions
		if not permissions then return end
		permissions.CanEditMap = function(ply, callback)
			if not isfunction(callback) then return end
			if not IsValid(ply) then return callback(true, "console") end
			LD_Intranet.CanEditMap(ply, callback)
		end
	end
	bindEditorPermission()
	hook.Add("InitPostEntity", "LD_Intranet.BindMapEditorPermission", bindEditorPermission)
	hook.Add("OnReloaded", "LD_Intranet.BindMapEditorPermission", bindEditorPermission)

	-- Réplique les battants Hammer même lorsque leur parent brush est absent côté client.
	-- @param ent Entity
	local function markDoor(ent)
		if not IsValid(ent) then return end
		local class = ent:GetClass()
		local marked = doors[class] == true or ((ent:CreatedByMap() or class == "phys_bone_follower")
			and isDoorAssembly(ent, false))
		if marked ~= ent:GetNWBool("ld_intranet_map_door") then ent:SetNWBool("ld_intranet_map_door", marked) end
	end
	hook.Add("OnEntityCreated", "LD_Intranet.MarkMapDoor", function(ent)
		timer.Simple(0, function() markDoor(ent) end)
	end)

	-- Les relations de parenté Hammer sont prêtes après le chargement ou le nettoyage de la carte.
	local function markMapDoors()
		for _, ent in ipairs(ents.GetAll()) do markDoor(ent) end
	end
	hook.Add("InitPostEntity", "LD_Intranet.MarkMapDoors", markMapDoors)
	hook.Add("PostCleanupMap", "LD_Intranet.MarkMapDoors", markMapDoors)
	timer.Simple(0, markMapDoors)
end

if CLIENT then
	-- Masque le HUD même avant la réplication du réglage serveur.
	hook.Add("DynamicMinimapShouldDrawHUD", "LD_Intranet.TabletOnlyMinimap", function()
		return false
	end)
end

