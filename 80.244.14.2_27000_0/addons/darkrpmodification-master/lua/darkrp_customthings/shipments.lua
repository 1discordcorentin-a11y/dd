-- oink.industries
-- lua source: addons/darkrpmodification-master/lua/darkrp_customthings/shipments.lua
--[[---------------------------------------------------------------------------
DarkRP custom shipments and guns
---------------------------------------------------------------------------

This file contains your custom shipments and guns.
This file should also contain shipments and guns from DarkRP that you edited.

Note: If you want to edit a default DarkRP shipment, first disable it in darkrp_config/disabled_defaults.lua
    Once you've done that, copy and paste the shipment to this file and edit it.

The default shipments and guns can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua

For examples and explanation please visit this wiki page:
https://darkrp.miraheze.org/wiki/DarkRP:CustomShipmentFields


Add shipments and guns under the following line:
---------------------------------------------------------------------------]]
hook.Add("InitPostEntity", "ParisRP_ArmesM9K", function()
    local tarifs = {
        ["m9k pistols"] = 650,
        ["m9k smgs"] = 1500,
        ["m9k submachine guns"] = 1500,
        ["m9k assault rifles"] = 4500,
        ["m9k shotguns"] = 4000,
        ["m9k sniper rifles"] = 6000
    }

    for _, wep in pairs(weapons.GetList()) do
        local class = wep.ClassName
        local categorie = string.lower(wep.Category or "")
        local prix = tarifs[categorie]

        if class and string.StartWith(class, "m9k_")
        and wep.Spawnable and prix then

            DarkRP.createShipment(wep.PrintName or class, {
                model = wep.WorldModel,
                entity = class,
                price = prix * 10,
                amount = 10,
                separate = true,
                pricesep = prix,
                noship = true,
                allowed = {TEAM_VENDEURARMES, TEAM_ARMURIERPOLICE},
                customCheck = function(ply)
                    return ply:Team() == TEAM_VENDEURARMES
                        or ply:Team() == TEAM_ARMURIERPOLICE
                end,
                CustomCheckFailMsg = "Vous devez être armurier ou vendeur d'armes."
            })
        end
    end
end)
