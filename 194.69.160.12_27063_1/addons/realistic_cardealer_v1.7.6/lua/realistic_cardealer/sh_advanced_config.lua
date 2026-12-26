-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/realistic_cardealer/sh_advanced_config.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

RCD = RCD or {}

--[[ LBDH (11/11, lots 6 et 13 du plan de migration vers LimuleLib v3) : les tables des fenêtres d'origine sont
     retirées (RCD.BaseButton, SettingsSlider, ParametersConfig et ses quelque 3 000 lignes envoyées à chaque
     joueur, palette du sélecteur de couleur, boutons d'import d'autres concessionnaires). Restent les données que
     le parc et le serveur lisent : véhicules exclus, options de compatibilité, listes de véhicules du jeu,
     réglages par défaut (RCD.DefaultSettings, complétés par la table rcd_settings), types réseau, constantes. ]]

--[[ Vehicle blacklisted ]]
RCD.VehicleBlacklisted = {
    ["Seat_Airboat"] = true,
    ["Chair_Office2"] = true,
    ["Chair_Plastic"] = true,
    ["Seat_Jeep"] = true,
    ["Chair_Office1"] = true,
    ["Chair_Wood"] = true,
    ["prop_vehicle_prisoner_pod"] = true,
}

--[[ All compatibilities options ]]
RCD.CompatibilitiesOptions = { 
    ["saveHealth"] = {
        ["type"] = "number",
        ["get"] = function(ent, vehicleId)
            local health = 100
            if not IsValid(ent) then return health end

            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    health = ent:SV_GetHealth()
                elseif VC && isfunction(ent.VC_getHealth) then
                    health = ent:VC_getHealth(true)
                end
            else
                health = ent:GetCurHealth()
            end

            return health
        end,
        ["set"] = function(ent, value, vehicleId)
            local noLoadHealth =  RCD.GetSetting("noLoadHealth", "boolean")
            if noLoadHealth then return end

            local health = (tonumber(value) or 100)
            if not IsValid(ent) then return health end
            
            if not isnumber(health) or health <= 10 then health = 100 end
            
            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    ent:SV_SetHealth(health)
                elseif VC && isfunction(ent.VC_getHealthMax) then
                    local maxHealth = (ent:VC_getHealthMax() or 100)
                    ent:VC_setHealth(maxHealth*((health or 100)/100))
                end
            else
                ent:SetCurHealth(health)
            end
        end,
    },
    ["saveFuel"] = {
        ["type"] = "number",
        ["get"] = function(ent, vehicleId)
            local fuel = 100
            if not IsValid(ent) then return fuel end

            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    fuel = ent:SV_GetFuel()
                elseif VC && isfunction(ent.VC_getHealth) then
                    fuel = ent:VC_fuelGet()
                end
            else
                fuel = ent:GetFuel() 
            end

            return fuel
        end,
        ["set"] = function(ent, value, vehicleId)
            local noLoadFuel =  RCD.GetSetting("noLoadFuel", "boolean")
            if noLoadFuel then return end

            local fuel = (tonumber(value) or 100)
            if not IsValid(ent) then return fuel end
                        
            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    ent:SV_SetFuel(fuel)
                elseif VC && isfunction(ent.VC_fuelSet) then
                    ent:VC_fuelSet(fuel)
                end
            else
                ent:SetFuel(fuel)
            end
        end,
    },
    ["insuranceWaitingTime"] = {
        ["type"] = "number",
        ["get"] = function(ent, vehicleId)
            return (ent.RCDWaitingTime or 0)
        end,
        ["set"] = function(ent, value, vehicleId) end,
    },
}

-- [[ A list of all list.Get(...) for vehicles ]]
RCD.VehiclesListNames = {
    "Vehicles",
    "simfphys_vehicles",
    "VJBASE_SPAWNABLE_NPC",
}

-- [[ A list of all list.Get(...) for entities ]]
RCD.VehiclesListFunction = {
    ["VJBASE_SPAWNABLE_NPC"] = function(tbl, listName)
        local entities = scripted_ents.GetList()
        
        for k, v in pairs(tbl) do
            if SERVER then
                local entTbl = entities[k] or {}
                local tblT = entTbl.t or {}

                local model = tblT.Model or ""

                if istable(model) then
                    model = model[1] or ""
                end

                v.Model = model
                RCD.SetVariablesWithoutEntities(k, model, nil, false)
            else
                v.Model = RCD.GetVariablesWithoutEntities(k) or ""
            end
        end

        if SERVER then
            RCD.SyncVariablesWithoutEntities(nil, nil)
        end

        return tbl
    end,
}

--[[ This is the default configuration ]]
RCD.DefaultSettings = RCD.DefaultSettings or {
    ["lang"] = "en",
    ["testTime"] = 60,
    ["distToReturn"] = 50000,
    ["activateNotification"] = true,
    ["adminCommand"] = "/rcd",
    ["engineKey"] = KEY_M,
    ["nitroKey"] = KEY_LSHIFT,
    ["nitroSpeed"] = 1,
    ["minSpeedNitro"] = 30,
    ["engineActivate"] = true,
    ["lockVehicle"] = true,
    ["engineTime"] = 2,
    ["serverName"] = "KOBRALOST",
    ["precacheModels"] = false,
    ["beltActivate"] = true,
    ["beltKey"] = KEY_G,
    ["underglowKey"] = KEY_F,
    ["beltWarningSound"] = true,
    ["unitChoose"] = "kmh",
    ["cantExitModule"] = true,
    ["exitKMH"] = 20,
    ["smallAccidentActivate"] = true,
    ["smallAccidentMinDamage"] = 20,
    ["ejectActivate"] = true,
    ["ejectMinDamage"] = 40,
    ["speedometerActivate"] = true,
    ["garageNoShop"] = true,
    ["shopNoGarage"] = true,
    ["speedometerPosX"] = 0.89,
    ["speedometerPosY"] = 0.95,
    ["speedometerCount"] = 8,
    ["speedometerSpace"] = 2.5,
    ["activateSimfphysSpeedometer"] = false,
    ["speedometerSize"] = 140,
    ["currency"] = "$",
    ["enterVehicle"] = true,
    ["generalPourcentSell"] = 50,
    ["carDealerJob"] = "Citizen",
    ["nitroDuration"] = 2,
    ["nitroCooldowns"] = 30,
    ["maxInvoice"] = 1,
    ["maxPlayerVehicles"] = {},
    ["insurancePourcentPrice"] = 5,
    ["resellPourcentPrice"] = 5,
    ["maxResellPrice"] = 100000,
    ["maxInsurancePrice"] = 100000,
    ["insuranceModuleActivated"] = false,
    ["removeVehicleInsurance"] = false,
    ["timeWithoutInsurance"] = 60,
    ["timeWithInsurance"] = 60,
    ["distanceToSell"] = 30000,
    ["timeToStoleNewVehicle"] = 60,
    ["cantReturnVehicleDestroyed"] = false,
    ["removeVehicleEverytime"] = false,
    ["noLoadHealth"] = false,
    ["noLoadFuel"] = false,
    ["removeVehicleStolen"] = false,
    ["searchBarActivate"] = false,
}

--[[ All tables used on the admin menu ]]
RCD.AdvancedConfiguration = RCD.AdvancedConfiguration or {
    ["groupsList"] = {},
    ["vehiclesList"] = {},
    ["plateforms"] = {},
    ["vehicleSpawned"] = {},
    ["settings"] = {},
}

--[[ List all type of value for the NW functions ]]
RCD.TypeNet = RCD.TypeNet or {
    ["Player"] = "Entity",
    ["Vector"] = "Vector",
    ["Angle"] = "Angle",
    ["Entity"] = "Entity",
    ["number"] = "Float",
    ["string"] = "String",
    ["table"] = "Table",
    ["boolean"] = "Bool",
}

--[[ List all constants values ]]
RCD.Constants = {
    ["vectorNPC"] = Vector(0, 0, 25),
    ["vectorSimfphys"] = Vector(0, 0, 20),
    ["vectorOrigin"] = Vector(0, 0, 0),
    ["angleOrigin"] = Angle(0, 0, 0),
    ["vectorShowcase"] = Vector(0, -100, 15),
    ["vectorCompatibilities"] = Vector(0,0,25),
    ["angleParams"] = Angle(0, -30, 0),
    ["vectorInvoice"] = Vector(0, 7, 0.4),
    ["angleWheel"] = Angle(0, 180, 0),
    ["angle90"] = Angle(0, 90, 0),
    ["vectorJob"] = Vector(0, -100, 0),
    ["vectorUnderglow"] = Vector(0, 0, 50),
}

