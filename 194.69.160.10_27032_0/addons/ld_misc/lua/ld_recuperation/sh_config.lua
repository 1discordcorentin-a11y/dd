-- oink.industries
-- lua source: addons/ld_misc/lua/ld_recuperation/sh_config.lua
LD_Misc = LD_Misc or {}
LD_Misc.Recuperation = LD_Misc.Recuperation or {}
local R = LD_Misc.Recuperation

R.Range = 100
R.Cooldown = 1
R.StealCooldown = 30 -- Secondes d'attente apres un vol reussi, tous materiaux confondus.
R.Materials = {
    LD_Clay = {DisplayName = "Argile détournée", Model = "models/ckevlar_clay/clay.mdl", Color = Color(160, 110, 75), Price = 8},
    LD_Cloth = {DisplayName = "Tissu industriel", Model = "models/ckevlar_cloth/cloth.mdl", Color = Color(190, 170, 130), Price = 10},
    LD_Ceramic = {DisplayName = "Céramique détournée", Model = "models/ckevlar_ceramic/ceramic.mdl", Color = Color(210, 205, 185), Price = 15},
    LD_Kevlar = {DisplayName = "Fibres de kevlar", Model = "models/ckevlar_kevlar/kevlar.mdl", Color = Color(185, 165, 60), Price = 20},
    LD_DirtyLinen = {DisplayName = "Chutes de linge sale", Model = "models/props_junk/garbage_newspaper001a.mdl", Color = Color(130, 110, 85), Price = 4},
    LD_CleanLinen = {DisplayName = "Linge propre détourné", Model = "models/props_junk/garbage_newspaper001a.mdl", Color = Color(225, 220, 210), Price = 8},
}

R.Sources = {
    ckevlar_clay = "LD_Clay",
    ckevlar_cloth = "LD_Cloth",
    ckevlar_ceramic = "LD_Ceramic",
    ckevlar_kevlar = "LD_Kevlar",
}

--- Indique si ply (Player) est l'une des trois variantes Classe-D ; retourne boolean.
function R.IsClassD(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = ply:Team()
    return (TEAM_CLASSED ~= nil and job == TEAM_CLASSED)
        or (TEAM_CLASSEDC ~= nil and job == TEAM_CLASSEDC)
        or (TEAM_CLASSED2108 ~= nil and job == TEAM_CLASSED2108)
end

--- Resout ent (Entity) en identifiant de materiau (string|nil).
function R.GetMaterial(ent)
    if not IsValid(ent) then return nil end
    local class = ent:GetClass()
    if class == "cloth" then
        return ent:GetClean() and "LD_CleanLinen" or "LD_DirtyLinen"
    end
    return R.Sources[class]
end

--- Enregistre les materiaux et recettes apres le chargement de geraltmine ; retourne nil.
function R.RegisterMining()
    local mining = rawget(_G, "MININGSYSTEM")
    if not mining or not mining.Ores or not mining.Recipes then return end
    for key, material in pairs(R.Materials) do
        mining.Ores[key] = {
            Name = key, DisplayName = material.DisplayName,
            Price = material.Price, TradeLot = 1,
            Color = material.Color, Icon = icons and icons.box,
            Type = "Salvage", DropChance = -1,
            ResourceModel = material.Model, MaterialModel = material.Model,
        }
    end

    local foundCategory = false
    for _, category in ipairs(mining.Categories) do
        if category.Name == "Récupération clandestine" then foundCategory = true end
    end
    if not foundCategory then
        table.insert(mining.Categories, {Name = "Récupération clandestine"})
    end

    local recipes = {
        ckevlar_vest = {Name = "Gilet de récupération", Model = "models/ckevlar_vest/vest.mdl", CraftPrice = 10,
            Resources = {{2, "LD_Kevlar"}, {2, "LD_Ceramic"}, {1, "LD_Cloth"}}},
        ckevlar_cloth = {Name = "Tissu recyclé", Model = "models/ckevlar_cloth/cloth.mdl", CraftPrice = 0,
            Resources = {{3, "LD_DirtyLinen"}}},
        item_healthvial = {Name = "Pansement de fortune", Model = "models/healthvial.mdl", CraftPrice = 2,
            Resources = {{2, "LD_CleanLinen"}, {1, "LD_Cloth"}}},
    }
    for key, recipe in pairs(recipes) do
        recipe.ItemID = key
        recipe.Color = color_white
        recipe.IsWeapon = false
        recipe.Category = "Récupération clandestine"
        mining.Recipes[key] = recipe
    end

    -- L'isolant de la batterie utilise aussi les matieres de l'atelier ceramique.
    local battery = mining.Recipes.item_battery
    if battery and istable(battery.Resources) then
        for _, key in ipairs({"LD_Clay", "LD_Ceramic"}) do
            local found = false
            for _, resource in ipairs(battery.Resources) do
                if resource[2] == key then found = true end
            end
            if not found then table.insert(battery.Resources, {1, key}) end
        end
    end

    -- Le contrebandier partage l'acces au craft des autres Classe-D.
    if mining.CanUse ~= R.MiningCanUse then
        local previous = mining.CanUse
        R.MiningCanUse = function(ply)
            return R.IsClassD(ply) or (previous and previous(ply)) or false
        end
        mining.CanUse = R.MiningCanUse
    end
end

hook.Add("Initialize", "LD_Recuperation_Register", R.RegisterMining)
-- Prend aussi en charge le rafraichissement Lua sans redemarrer le serveur.
timer.Simple(0, R.RegisterMining)

