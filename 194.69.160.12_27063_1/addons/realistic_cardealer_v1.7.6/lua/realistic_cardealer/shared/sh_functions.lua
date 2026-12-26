-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/realistic_cardealer/shared/sh_functions.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

--[[ LBDH (11/11, lot 8 du plan de migration vers LimuleLib v3) : le droit de gérer le parc (gestion, outil « Setup
     NPC », réglages, /rcd) est la permission « lbdh_parc.gestion » de la lib (CAMI, donc SAM ; superadmin par défaut,
     déclarée dans lua/lbdh_parc/shared/10_declarations.lua). Sans la lib : la table RCD.AdminRank (sh_config.lua),
     comme avant. Côté client, la réponse ne vaut que pour LocalPlayer() et ne protège rien. ]]
function RCD.EstGestionnaire(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local Perm = Limule and Limule.Perm
    if Perm and Perm.List and Perm.List["lbdh_parc.gestion"] and Perm.Has then
        return Perm.Has(ply, "lbdh_parc.gestion") == true
    end
    return RCD.AdminRank[ply:GetUserGroup()] == true
end

--[[ Make sure sentence exist and also langage exist]]
function RCD.GetSentence(key)
    local result = "Lang Problem"
    local lang = RCD.GetSetting("lang", "string")

    if istable(RCD.Language) && RCD.Language[lang] && RCD.Language[lang][key] then
        result = RCD.Language[lang][key]
    elseif istable(RCD.Language) && RCD.Language["en"] && RCD.Language["en"][key] then
        result = RCD.Language["en"][key]
    end

    return result
end

--[[ Get the vehicle spawn function ]]
function RCD.GetVehicleAddon(class)
    for k,v in pairs(list.Get("simfphys_vehicles") or {}) do
        if k != class then continue end

        return "simfphys"
    end

    return "default"
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f505a4274a49d502859be00fa0497ab0cbe9af30b2e45344f026db5707ca7364

--[[ Get all vehicle groups ]]
function RCD.GetAllVehicleGroups()
    return (RCD.AdvancedConfiguration["groupsList"] or {})
end

function RCD.GetVariablesWithoutEntities(key)
    RCD.NWVariables = RCD.NWVariables or {}
    RCD.NWVariables["variablesWithoutEntities"] = RCD.NWVariables["variablesWithoutEntities"] or {}

    return RCD.NWVariables["variablesWithoutEntities"][key] or ""
end

-- [[ Get all vehicles list ]]
function RCD.GetAllVehicles()
    local vehicles = {}

    for k, v in ipairs(RCD.VehiclesListNames) do
        local tableToStore = {}
        
        if isfunction(RCD.VehiclesListFunction[v]) then
            tableToStore = RCD.VehiclesListFunction[v](list.Get(v)) or {}
        else
            tableToStore = list.Get(v)
        end

        table.Merge(vehicles, tableToStore)
    end
    
    for k, v in pairs(list.Get("SWVehicles")) do
        if not isstring(v["EntModel"]) or not isstring(v["ClassName"]) or not isstring(v["PrintName"]) then continue end
        
        vehicles[v["ClassName"]] = {
            ["Model"] = v["EntModel"],
            ["Class"] = v["ClassName"],
            ["Name"] = v["PrintName"],
        }
    end

    for k, v in pairs(scripted_ents.GetList()) do
        local tableTest = v["t"]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199064426360

        local model
        if isstring(tableTest["MDL"]) then
            model = tableTest["MDL"]
        elseif isstring(tableTest["Model"]) then
            model = tableTest["Model"]
        end
        if not isstring(model) then continue end
        
        local class
        if isstring(tableTest["ClassName"]) then
            class = tableTest["ClassName"]
        elseif isstring(tableTest["Class"]) then
            class = tableTest["Class"]
        end

        if not isstring(class) then continue end
        
        vehicles[class] = {
            ["Model"] = model,
            ["Class"] = class,
            ["Name"] = class,
        }
    end

    return vehicles
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f95448f8bee99fcc23909488f9de56707db81a4ba34f2264b961e3f332bf19ca

--[[ Get all vehicles ]]
function RCD.GetVehicles()
    return RCD.AdvancedConfiguration["vehiclesList"] or {}
end

function RCD.GetVehicleParams(vehicleId, key)
    local vehicleTable = RCD.GetVehicles()[vehicleId]
    if not istable(vehicleTable) then return end

    local options = vehicleTable["options"] or {}

    return (options[key] or false)
end

--[[ Get networked variables ]]
function RCD.GetNWVariables(key, ent)
    return (IsValid(ent) and (ent.RCDNWVariables or {}) or (RCD.NWVariables or {}))[key]
end

--[[ Get the vehicle speed with the unit conversion ]]
function RCD.GetSpeedVehicle(ent, unitName)
    if not IsValid(ent) then return end

    local vehc = RCD.GetVehicle(ent)
    
    local speed = 0
    if IsValid(vehc) then
        speed = vehc:GetVelocity():Length()
    else
        speed = ent:GetVelocity():Length()
    end
    
    local mult = RCD.UnitConvertion[unitName]
    if not isnumber(mult) then mult = 0.09144 end

	local unit = math.Round(speed * mult)

    return unit
end

--[[ Made a function compatible with all vehicles addons]]
function RCD.GetVehicle(ent)
    if not IsValid(ent) then return end
    
    --[[ Check if the player drive the vehicle or is on a passenger seat ]]
    local vehc = ent:GetParent()
    ent = (IsValid(vehc) and vehc or ent)

    if RCD.VehicleBlacklisted[ent:GetClass()] or not RCD.IsVehicle(ent) then return end

    return ent
end

--[[ Format a number ]]
function RCD.FormatNumber(time)
    if not isnumber(time) then return end
    local dateString = "%Ss"

    if time/60 >= 1 then
        dateString = "%Mm %Ss"

        if time/3600 >= 1 then
            dateString = "%Hh %Mm %Ss"

            if time/86400 >= 1 then
                dateString = "%dd %Hh %Mm %Ss"
            end
        end
    end
    return dateString
end

local PLAYER = FindMetaTable("Player")

function PLAYER:RCDIsVehicleSpawned(vehicleId)  
    if SERVER then
        self.RCD = self.RCD or {}

        self.RCD["vehicleSpawned"] = self.RCD["vehicleSpawned"] or {}
        return self.RCD["vehicleSpawned"][vehicleId]
    else
        RCD.ClientTable["vehicleSpawned"] = RCD.ClientTable["vehicleSpawned"] or {}
        return RCD.ClientTable["vehicleSpawned"][vehicleId]
    end
end

function PLAYER:RCDGetAllVehiclesSpawned()  
    if SERVER then
        self.RCD = self.RCD or {}

        self.RCD["vehicleSpawned"] = self.RCD["vehicleSpawned"] or {}
        return self.RCD["vehicleSpawned"]
    else
        RCD.ClientTable["vehicleSpawned"] = RCD.ClientTable["vehicleSpawned"] or {}
        return RCD.ClientTable["vehicleSpawned"]
    end
end

--[[ Get vehicle with his unique id ]]
function RCD.GetVehicleInfo(vehicleId)
    vehicleId = tonumber(vehicleId)
    local vehicleTable = (SERVER and RCD.AdvancedConfiguration["vehiclesList"] or RCD.ClientTable["vehiclesTable"]) or {}

    return vehicleTable[vehicleId] or {}
end

--[[ Get vehicle group with his unique id ]]
function RCD.GetVehicleGroupInfo(groupId)
    RCD.AdvancedConfiguration["groupsList"] = RCD.AdvancedConfiguration["groupsList"] or {}
    RCD.AdvancedConfiguration["groupsList"][groupId] = RCD.AdvancedConfiguration["groupsList"][groupId] or {}
    
    return RCD.AdvancedConfiguration["groupsList"][groupId]
end

--[[ Check if the player can buy the vehicle ]]
function PLAYER:RCDCanAccessVehicle(vehicleId)
    local vehicleTable = RCD.GetVehicleInfo(vehicleId)
    if not istable(vehicleTable) then return end
    
    local groupId = vehicleTable["groupId"]
    if not isnumber(groupId) then return false end

    if SERVER && not self:RCDCheckNPCInfo(groupId) then return end

    local groupTable = RCD.GetVehicleGroupInfo(groupId)
    local rankAccess = groupTable["rankAccess"] or {}
    local jobAccess = groupTable["jobAccess"] or {}

    if not rankAccess["*"] then
        local rank = self:GetUserGroup()

        if not rankAccess[rank] then if SERVER then self:RCDNotification(5, RCD.GetSentence("invalidUsergroup")) end return false end
    end
    
    -- LBDH (11/11) : véhicule réservé à des escouades (lbdh_parc/shared/40_escouades.lua) : l'escouade remplace le poste
    local escouades = RCD.LBDH_EscouadesDe and RCD.LBDH_EscouadesDe(vehicleTable)
    if escouades then
        local ok, raison = RCD.LBDH_AccesEscouade(self, vehicleTable, escouades)
        if not ok then if SERVER then self:RCDNotification(5, raison) end return false end
    elseif not jobAccess["*"] then
        local job = team.GetName(self:Team())

        if not jobAccess[job] then if SERVER then self:RCDNotification(5, RCD.GetSentence("invalidJob")) end return false end
    end

    local canAccess = hook.Run("RCD:CanAccessVehicle", self, vehicleTable, vehicleId)
    if canAccess == false then return end

    return true, vehicleTable
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 604b044c7f69daab27a82bc45be0a3d494288bfb313b3bae852ea58f220fa7bb

function RCD.GetSetting(key, settingType)
    if settingType == "number" then
        return tonumber(RCD.DefaultSettings[key]) or 0
    elseif settingType == "string" then
        return tostring(RCD.DefaultSettings[key]) or ""
    elseif settingType == "boolean" then
        return tobool(RCD.DefaultSettings[key]) or false
    elseif settingType == "table" then
        return RCD.DefaultSettings[key] or {}
    end

    return RCD.DefaultSettings[key]
end

--[[ Get name of the group vehicle ]]
function RCD.VehicleGroupGetName(id)
    RCD.AdvancedConfiguration["groupsList"] = RCD.AdvancedConfiguration["groupsList"] or {}
    if not istable(RCD.AdvancedConfiguration["groupsList"][id]) then return end

    return RCD.AdvancedConfiguration["groupsList"][id]["name"]
end

--[[ LBDH (11/11) : prix d'achat, de revente et de personnalisation retirés avec ces fonctions (décision n° 14) ]]

function RCD.IsVehicle(ent)
    if not IsValid(ent) then return false end
    if not isnumber(RCD.GetNWVariables("RCDVehicleId", ent)) && not ent:IsVehicle() then return false end

    return true
end

hook.Add("RCD:CanAccessVehicle", "RCD:Compatibility:CanAccessVehicle", function(ply, vehcTable, vehicleId)
    if RCD.CustomCheck && isfunction(RCD.CustomCheck[vehicleId]) then
        local customCheck = RCD.CustomCheck[vehicleId](ply, vehcTable, vehicleId)

        if isfunction(RCD.CustomCheck["*"]) then
            customCheck = RCD.CustomCheck["*"](ply, vehcTable, vehicleId)
        end
        
        return customCheck
    end
end)

-- LBDH (11/11) : le crochet VC_canChangeState lisait l'état du moteur à démarrer, retiré du code

