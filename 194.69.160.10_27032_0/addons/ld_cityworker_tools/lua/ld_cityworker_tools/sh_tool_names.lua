-- oink.industries
-- lua source: addons/ld_cityworker_tools/lua/ld_cityworker_tools/sh_tool_names.lua
local names = {}
for _, task in pairs(LDCityWorkerTools.Catalog) do
    if task.tool then names[task.weapon] = task.toolName end
end

-- Traduit les outils dans le menu de spawn, l’inventaire et le sélecteur d’armes.
local function translateTool(swep, class)
    local name = names[class]
    if not name then return end
    swep.PrintName = name
    swep.Category = "Outils de maintenance"
    swep.Instructions = "Maintenez le clic gauche pour utiliser l’outil."
end

hook.Add("PreRegisterSWEP", "LDCityWorkerTools.FrenchTools", translateTool)

-- Met également à jour les classes déjà chargées avant cet addon.
local function translateRegisteredTools()
    for class in pairs(names) do
        local swep = weapons.GetStored(class)
        if not swep then continue end
        translateTool(swep, class)

        local entry = list.GetForEdit("Weapon")[class]
        if entry then
            entry.PrintName = swep.PrintName
            entry.Category = swep.Category
        end

        for _, weapon in ipairs(ents.FindByClass(class)) do
            translateTool(weapon, class)
        end
    end
end

translateRegisteredTools()
hook.Add("InitPostEntity", "LDCityWorkerTools.FrenchTools", translateRegisteredTools)
hook.Add("OnReloaded", "LDCityWorkerTools.FrenchTools", translateRegisteredTools)

