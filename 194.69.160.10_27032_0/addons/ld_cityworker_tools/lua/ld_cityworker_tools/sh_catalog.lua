-- oink.industries
-- lua source: addons/ld_cityworker_tools/lua/ld_cityworker_tools/sh_catalog.lua
LDCityWorkerTools = LDCityWorkerTools or {}
LDCityWorkerTools.EditorClass = "weapon_ld_cityworker_config"
LDCityWorkerTools.EquipEditorMessage = "LDCityWorkerTools.EquipEditor"

-- Autorise les admins, les superadmins et les rangs reconnus par SAM.
function LDCityWorkerTools.CanConfigure(ply)
    return IsValid(ply) and ply:IsPlayer() and (ply:IsAdmin() or ply:IsSuperAdmin())
end

local catalog = {
    capot = { label = "Refixer le capot", tool = "screwdriver", toolName = "Tournevis", duration = 4 },
    grille = { label = "Refixer la grille", tool = "power_screwdriver", toolName = "Visseuse électrique", duration = 5 },
    support = { label = "Percer la fixation du support", tool = "drill", toolName = "Perceuse", duration = 5 },
    bride = { label = "Resserrer la bride", tool = "impact_wrench", toolName = "Clé à chocs", duration = 5 },
    boulon = { label = "Retirer le boulon grippé", tool = "angle_grinder", toolName = "Meuleuse", duration = 5 },
    fissure = { label = "Colmater la conduite", tool = "welder", toolName = "Poste à souder", duration = 6 },
    telemetrie = { label = "Rétablir le contact du boîtier de test", tool = "soldering_iron", toolName = "Fer à souder", duration = 6 },
    charniere = { label = "Lubrifier la charnière", tool = "lubricant", toolName = "Lubrifiant", duration = 4 },
    joint = { label = "Recoller le joint", tool = "glue_gun", toolName = "Pistolet à colle", duration = 4 },
    flaque = { label = "Éponger la flaque", tool = "mop", toolName = "Serpillière", duration = 5, floor = true },
    traces = { label = "Effacer les traces d’exercice", tool = "mop", toolName = "Serpillière", duration = 5, floor = true },
    huile = { label = "Nettoyer la tache d’huile", tool = "mop", toolName = "Serpillière", duration = 6, floor = true },
    poussiere = { label = "Nettoyer la poussière", tool = "mop", toolName = "Serpillière", duration = 4, floor = true },
    decombres = { label = "Dégager les décombres", toolName = "Pelle", weapon = "cityworker_shovel", duration = 5, floor = true },
}

LDCityWorkerTools.Catalog = LDCityWorkerTools.Catalog or {}
table.Empty(LDCityWorkerTools.Catalog)

for kind, task in pairs(catalog) do
    if task.tool then task.weapon = "weapon_new_tool_" .. task.tool end
    task.concierge = task.tool == "mop"
    LDCityWorkerTools.Catalog[kind] = task
end

