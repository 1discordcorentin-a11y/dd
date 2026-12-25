-- oink.industries
-- lua source: lua/weapons/dangumeleebase/cl_populateweapons.lua
AddCSLuaFile()

local categories = {
    "Axes",
    "Blades",
    "Bludgeons",
    "Spears",
    "Staves",
    "Generic"
}

local captions = {
    ["Axes"] = "Axes inflict both Bleeding and Exposure at reduced effectiveness. Higher severity increases both effects.",
    ["Blades"] = "Blades inflict Bleeding, dealing damage over time. Higher severity increases the bleed damage.",
    ["Bludgeons"] = "Bludgeons inflict Cripple, slowing players, and have increased armor damage. Higher severity increases both effects.",
    ["Spears"] = "Spears inflict Exposure, amplifying damage taken by the next attack. Higher severity increases the modifier",
    ["Staves"] = "Staves gain stacks of attack and charge speed for every hit, losing them on stuns/misses. Inflicts Cripple at high stacks.",
    ["Generic"] = "No class specific effects"
}

local type_lang = {
    [1] = "Blades",
    [2] = "Axes",
    [3] = "Bludgeons",
    [4] = "Spears",
    [7] = "Staves",
    [8] = "Generic"
}

hook.Add("PopulateWeapons", "ma2_weaponTab", function(pnlContent, tree, node)
    timer.Simple(0, function()
		local weapons_list = list.Get("Weapon")
		local ma2_weps = {
            ["Axes"] = {},
            ["Blades"] = {},
            ["Bludgeons"] = {},
            ["Spears"] = {},
            ["Staves"] = {},
            ["Generic"] = {}
        }

        local stats = {}
        for _, wep in pairs(weapons_list) do
            if weapons.IsBasedOn( wep.ClassName, "dangumeleebase") then
                local wep_stats = weapons.Get(wep.ClassName)
                if not wep_stats.Spawnable then
                    continue
                end
                stats[wep.ClassName] = wep_stats
                local wep_type = type_lang[wep_stats.Type] or "Generic"
                table.insert(ma2_weps[wep_type], wep)
            end
        end

        -- sort weapons by tier
        for _, wep_category in pairs(ma2_weps) do
            table.sort(wep_category, function(a, b)
                local wep_a = stats[a.ClassName]
                local wep_b = stats[b.ClassName]

                if wep_a.Tier ~= wep_b.Tier then
                    return wep_a.Tier < wep_b.Tier
                end
                return wep_a.PrintName < wep_b.PrintName
            end)
        end
        
        for _, category in pairs(tree:Root():GetChildNodes()) do
            if category:GetText() == "Melee Arts 2" then
                --order by type
                category.DoPopulate = function(self)
                    if (self.PropPanel) then return end
                    self.PropPanel = vgui.Create("ContentContainer", pnlContent)
                    self.PropPanel:SetVisible(false)
                    self.PropPanel:SetTriggerSpawnlistChange(false)

                    for category_name, weps in pairs(ma2_weps) do
                        if #weps <= 0 or category_name == "Generic" then
                            continue
                        end

                        local header = vgui.Create("ContentHeader", container)
						header:SetText(category_name)
                        header:SetAutoStretchVertical( true )
                        self.PropPanel:Add(header)

                        local label = vgui.Create("ContentHeader", container)
						label:SetText(captions[category_name] or "No description available")
                        label:SetFont("GModToolHelp")
                        label:SetAutoStretchVertical( true )
                        self.PropPanel:Add(label)

                        for _, ent in pairs(weps) do
							local icon = spawnmenu.CreateContentIcon(ent.ScriptedEntityType or "weapon", self.PropPanel, {
                                nicename = ent.PrintName,
                                spawnname = ent.ClassName,
                                material = "entities/" .. ent.ClassName .. ".png",
                                admin = ent.AdminOnly
                            })
						end
                    end

                    -- add other category
                    local other_header = vgui.Create("ContentHeader", container)
                    other_header:SetText("Generic")
                    other_header:SetAutoStretchVertical( true )
                    self.PropPanel:Add(other_header)

                    local other_label = vgui.Create("ContentHeader", container)
                    other_label:SetText(captions["Generic"] or "No description available")
                    other_label:SetFont("GModToolHelp")
                    other_label:SetAutoStretchVertical( true )
                    self.PropPanel:Add(other_label)

                    for _, ent in pairs(ma2_weps.Generic) do
                        local icon = spawnmenu.CreateContentIcon(ent.ScriptedEntityType or "weapon", self.PropPanel, {
                            nicename = ent.PrintName,
                            spawnname = ent.ClassName,
                            material = "entities/" .. ent.ClassName .. ".png",
                            admin = ent.AdminOnly
                        })
                    end
                end
            end
        end
    end)
end)
