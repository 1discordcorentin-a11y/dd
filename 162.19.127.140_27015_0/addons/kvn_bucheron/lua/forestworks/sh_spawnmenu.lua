-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_spawnmenu.lua







local FW = ForestWorks
local SpawnMenu = FW.SpawnMenu or {}
FW.SpawnMenu = SpawnMenu

local ICONS = "forestworks/icons/"
local QUALITY = 85

local function category(suffix)
	local base = FW.L("category")

	return suffix and (base .. " · " .. FW.L(suffix)) or base
end


function SpawnMenu.Build()
	local list = {}

	local function add(key, entry)
		entry.key = "fw_spawn_" .. key
		list[#list + 1] = entry
	end


	for _, station in ipairs({
		{ "workbench", "fw_workbench", "ent_workbench", "item_workbench" },
		{ "nursery", "fw_sapling_station", "ent_sapling_station", "item_sapling_station" },
		{ "buyer", "fw_wood_buyer", "ent_buyer", "item_wood_buyer" },
		{ "log_buyer", "fw_log_buyer", "ent_log_buyer", "item_log_buyer" },

	}) do
		add(station[1], { kind = "station", class = station[2], name = FW.L(station[3]), icon = station[4], category = category() })
	end


	for _, item in ipairs(FW.Config.Equipment.Items) do

		if not item.retired and item.id ~= "workbench" then
			add("equipment_" .. item.id, { kind = "equipment", item = item.id, class = item.class, name = FW.L("equip_" .. item.id) ~= "equip_" .. item.id and FW.L("equip_" .. item.id) or FW.L("ent_" .. item.id),
				icon = item.icon, category = category() })
		end
	end


	for _, species in ipairs(FW.Config.SpeciesMenuOrder or FW.Config.SpeciesOrder) do
		local name = FW.SpeciesName(species)

		add("tree_" .. species, { kind = "tree", class = "fw_tree", species = species, name = FW.L("spawn_tree", name), icon = "item_tree_" .. species, category = category("spawn_cat_trees") })
		add("log_" .. species, { kind = "log", class = "fw_log", species = species, name = FW.L("spawn_log", name), icon = "item_log_" .. species, category = category("spawn_cat_wood") })
		add("refined_" .. species, { kind = "bundle", class = "fw_plank_bundle", species = species, name = FW.L("spawn_refined", name), icon = "item_plank_refined_" .. species, category = category("spawn_cat_wood") })
	end


	for _, recipe in ipairs(FW.RecipeOrder or {}) do
		if recipe.place and not recipe.hidden then
			add("product_" .. recipe.id, { kind = "product", class = "fw_product", recipe = recipe.id, name = FW.L("recipe_" .. recipe.id), icon = recipe.icon, category = category("spawn_cat_furniture") })
		end
	end

	return list
end

function SpawnMenu.Register()
	SpawnMenu.Entries = {}

	for _, entry in ipairs(SpawnMenu.Build()) do
		SpawnMenu.Entries[entry.key] = entry

		list.Set("SpawnableEntities", entry.key, {
			PrintName = entry.name,
			ClassName = entry.class,
			Category = entry.category,
			IconOverride = ICONS .. entry.icon .. ".png",
			AdminOnly = true,
			Spawnable = true,
		})
	end
end


SpawnMenu.Register()

if CLIENT then return end




local function aim(ply, lift)
	local tr = ply:GetEyeTrace()
	local pos = tr.HitPos

	if tr.HitPos:DistToSqr(ply:GetShootPos()) > 900 * 900 then pos = ply:GetShootPos() + ply:GetAimVector() * 200 end

	return pos + (tr.HitNormal or Vector(0, 0, 1)) * (lift or 0), Angle(0, ply:EyeAngles().y + 180, 0)
end

SpawnMenu.Spawners = {
	station = function(ply, entry)
		local pos, ang = aim(ply, 1)

		return FW.World.Create(entry.class, pos, ang)
	end,
	equipment = function(ply, entry)
		local item = FW.Equipment.Find(entry.item)
		if not item then return end

		local free = table.Copy(item)
		free.price = 0

		return FW.Equipment.Spawn(ply, free, ply:GetEyeTrace())
	end,
	tree = function(ply, entry)
		local pos, ang = aim(ply, 0)

		return FW.World.CreateTree(pos, ang.y, entry.species)
	end,
	log = function(ply, entry)
		local def = FW.SpeciesData(entry.species)
		local pos, ang = aim(ply, 10)

		return FW.Transport.CreateLog(ply, { species = entry.species, quality = QUALITY, weight = def.Weight, factor = 1 }, pos, Angle(0, ang.y + 90, 0))
	end,
	bundle = function(ply, entry)
		local pos, ang = aim(ply, 2)

		return FW.Transport.DropBundle(FW.Data.SteamID(ply), FW.StackID("plank_refined." .. entry.species, QUALITY), FW.Config.Limits.BundleSize, pos, ang.y)
	end,
	product = function(ply, entry)
		local pos, ang = aim(ply, 1)
		local ent = FW.World.Create("fw_product", pos, ang, function(new) new.FWProduct = FW.StackID("product." .. entry.recipe, QUALITY) end)

		if IsValid(ent) then FW.World.SetOwner(ent, ply) end

		return ent
	end,
}

function SpawnMenu.Spawn(ply, key)
	local entry = SpawnMenu.Entries and SpawnMenu.Entries[key]
	if not entry or not IsValid(ply) then return end

	if not ply:IsSuperAdmin() then return FW.Fail(ply, "admin_only") end

	local spawner = SpawnMenu.Spawners[entry.kind]
	local ent = spawner and spawner(ply, entry)

	if not IsValid(ent) then return FW.Fail(ply, "place_blocked") end

	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

	undo.Create("ForestWorks")
		undo.AddEntity(ent)
		undo.SetPlayer(ply)
		undo.SetCustomUndoText(FW.L("spawn_undo", entry.name))
	undo.Finish(entry.name)

	if cleanup and cleanup.Add then cleanup.Add(ply, "sents", ent) end

	return ent
end


hook.Add("PlayerSpawnSENT", "ForestWorks.SpawnMenu", function(ply, key)
	if not isstring(key) then return end


	if FW.Classes[key] and not ply:IsSuperAdmin() then return false end
	if not string.StartsWith(key, "fw_spawn_") then return end

	SpawnMenu.Spawn(ply, key)

	return false
end)

