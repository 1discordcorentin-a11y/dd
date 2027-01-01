-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/sh_darkrp.lua
--[[-------------------------------------------------------------------------
    lp_incendies : objets DarkRP (partagé)
    - Le Weapons DLC vend le bidon d'essence explosif à TOUS les joueurs : retiré. Le Pyromane n'a pas
      de bidon (décision du 27/10) : il apparaît avec une grenade incendiaire et un cocktail Molotov
      (jobs.lua) et en rachète au F4 (cargaisons ci-dessous, noms en français).
    - Les métiers / cargaisons de l'addon (Fire Fighter, Pyro, molotovs, extincteurs citoyens) se
      désactivent dans darkrp_config/settings.lua :
          GM.Config.DisabledCustomModules = { ["ch_fire_system"] = true }
      (avertissement en console serveur s'ils sont encore chargés).
---------------------------------------------------------------------------]]
local P = LPInc.Config.Pyromane

hook.Remove("loadCustomDarkRPItems", "CH_FIRE_WeaponsDLC.DarkRPAdds")

local function equipeDuPyromane()
    for i, job in pairs(RPExtraTeams or {}) do
        if job.command == P.Commande then return i end
    end
end

local function estPyromane(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.command == P.Commande
end

hook.Add("loadCustomDarkRPItems", "LPInc.Pyromane", function()
    -- « allowed » si le métier est déjà créé (masquage F4 de lp_hud) ; customCheck dans tous les cas,
    -- ce qui ne dépend pas de l'ordre de chargement de jobs.lua.
    local t = equipeDuPyromane()
    local permis = t and { t } or nil
    local refus = "Réservé au Pyromane."
    DarkRP.createCategory({ name = "Pyromane", categorises = "shipments", startExpanded = true,
        color = Color(220, 90, 30), canSee = estPyromane, sortOrder = 90 })
    -- 1.2.1 (06/12) : les objets vendus à l'unité (seperate = true) sont aussi rangés dans les catégories « weapons ».
    -- Sans catégorie « Pyromane » de ce type, DarkRP les mettait dans « Other », que le F4 de lp_hud masque (2.3.5) :
    -- Molotov et grenade incendiaire n'apparaissaient plus au F4.
    DarkRP.createCategory({ name = "Pyromane", categorises = "weapons", startExpanded = true,
        color = Color(220, 90, 30), canSee = estPyromane, sortOrder = 90 })

    DarkRP.createShipment("Cocktail Molotov", {
        model = "models/craphead_scripts/ocrp2/props_meow/weapons/w_molotov.mdl",
        entity = "fire_molotov", category = "Pyromane",
        price = P.Molotov.prixLot, amount = P.Molotov.lot, seperate = true, pricesep = P.Molotov.prix,
        noship = false, allowed = permis, customCheck = estPyromane, CustomCheckFailMsg = refus,
    })
    DarkRP.createShipment("Grenade incendiaire", {
        model = "models/weapons/w_eq_flashbang.mdl",
        entity = "fire_incendiary_grenade", category = "Pyromane",
        price = P.Incendiaire.prixLot, amount = P.Incendiaire.lot, seperate = true, pricesep = P.Incendiaire.prix,
        noship = false, allowed = permis, customCheck = estPyromane, CustomCheckFailMsg = refus,
    })
    if SERVER and not t then
        print("[lp_incendies] Métier « " .. P.Commande .. " » pas encore créé au chargement des objets : accès contrôlé par customCheck.")
    end
end)

if SERVER then
    hook.Add("Initialize", "LPInc.VerifModules", function()
        timer.Simple(10, function()
            for _, job in pairs(RPExtraTeams or {}) do
                if job.command == "firefighter" or job.command == "firefighterchief" or job.command == "pyro" then
                    print("[lp_incendies] ATTENTION : les métiers de DarkRP Fire System sont chargés (« " .. job.name ..
                        " »). Ajouter [\"ch_fire_system\"] = true à GM.Config.DisabledCustomModules (darkrp_config/settings.lua).")
                    return
                end
            end
        end)
    end)
end

