-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_marnal_vehicle_faction_menu.lua
-- Page headings for Marnal vehicles. The LVS framework remains unchanged.
if SERVER then AddCSLuaFile() return end
local factions = {
	["Véhicules français"] = true,
	["Véhicules allemands"] = true,
	["Véhicules russes"] = true,
	["Véhicules nord-coréens"] = true,
	["Véhicules américains"] = true,
	["Véhicules autres"] = true,
}
for faction in pairs(factions) do
	list.Set("ContentCategoryIcons", "[LVS] - " .. faction, "icon16/car.png")
end

-- LVS calls this hook after creating its category tree, before its settings nodes.
hook.Add("LVS.PopulateVehicles", "Marnal.FactionPages", function(root, content)
	local grouped = {}
	for class, entry in pairs(list.Get("SpawnableEntities")) do
		local stored = scripted_ents.GetStored(class)
		local ent = stored and stored.t
		local faction = ent and ent.VehicleCategory
		if not factions[faction] then continue end
		local section = ent.VehicleSubCategory or entry.SubCategory or "Véhicules"
		grouped[faction] = grouped[faction] or {}
		grouped[faction][section] = grouped[faction][section] or {}
		table.insert(grouped[faction][section], {class = class, entry = entry})
	end
	for _, node in ipairs(root:GetChildNodes()) do
		local sections = grouped[node:GetText()]
		if not sections then continue end
		for _, child in ipairs(node:GetChildNodes()) do child:Remove() end
		node.DoPopulate = function(self)
			if IsValid(self.PropPanel) then return end
			local panel = vgui.Create("ContentContainer", content)
			self.PropPanel = panel
			panel:SetVisible(false)
			panel:SetTriggerSpawnlistChange(false)
			panel.SubCategories = {}
			for section, entries in SortedPairs(sections) do
				local items = {}
				local header = vgui.Create("ContentHeader")
				header:SetText(section)
				panel:Add(header)
				items[#items + 1] = header
				table.sort(entries, function(a, b)
					local an, bn = a.entry.PrintName or a.class, b.entry.PrintName or b.class
					if an == bn then return a.class < b.class end
					return an < bn
				end)
				for _, item in ipairs(entries) do
					local ent = item.entry
					local icon = spawnmenu.CreateContentIcon(ent.ScriptedEntityType or "entity", panel, {
						nicename = ent.PrintName or item.class,
						spawnname = item.class,
						material = ent.IconOverride or "entities/" .. item.class .. ".png",
						admin = ent.AdminOnly,
					})
					if IsValid(icon) then items[#items + 1] = icon end
				end
				panel.SubCategories[section] = items
			end
		end
	end
end)

