-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/realistic_police/shared/sh_functions.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/


--[[ Make sure sentence exist and also langage exist]]
function Realistic_Police.GetSentence(string)
    local result = "Lang Problem"
    local sentence = istable(Realistic_Police.Language[Realistic_Police.Lang]) and Realistic_Police.Language[Realistic_Police.Lang][string] or "Lang Problem"

    if istable(Realistic_Police.Language[Realistic_Police.Lang]) and isstring(sentence) then
        result = sentence
    elseif istable(Realistic_Police.Language["en"]) and isstring(Realistic_Police.Language["en"][sentence]) then
        result = Realistic_Police.Language["en"][sentence]
    end

    return result
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a86c3d368b12bbef9b48824761d383577c444b82e8b457534978b8a7d5605b48

-- [[ Get all vehicles list ]]
function Realistic_Police.GetAllVehicles()
    local vehicles = {}

    Realistic_Police.VehiclesListNames = Realistic_Police.VehiclesListNames or {}
    
    for k, v in ipairs(Realistic_Police.VehiclesListNames) do

        for class, v in pairs(list.Get(v)) do
            vehicles[class] = {
                ["Model"] = v["Model"],
                ["Class"] = class,
                ["Name"] = v.Name or class,
            }
        end
    end
    
    for k, v in pairs(list.Get("SWVehicles")) do
        if not isstring(v["EntModel"]) or not isstring(v["ClassName"]) or not isstring(v["PrintName"]) then continue end
        
        vehicles[v["ClassName"]] = {
            ["Model"] = v["EntModel"],
            ["Class"] = v["ClassName"],
            ["Name"] = v["PrintName"] or k,
            ["SWVehicle"] = true
        }
    end

    for k, v in ipairs(Realistic_Police.VehiclesAddedManually) do
        if not isstring(v["Model"]) or not isstring(v["Class"]) or not isstring(v["Name"]) then continue end
        
        vehicles[v["Class"]] = {
            ["Model"] = v["Model"],
            ["Class"] = v["Class"],
            ["Name"] = v["Name"] or v["Class"],
            [v.VehicleType] = true,
        }
    end

    local getList = scripted_ents.GetList()

    if Glide && istable(Glide) then
        for class, _ in pairs(getList) do

            if scripted_ents.IsBasedOn(class, "base_glide") then
                local vehicleTable = scripted_ents.Get(class)
                if not istable(vehicleTable) then continue end

                local model = vehicleTable["ChassisModel"]
                if not isstring(model) then continue end

                vehicles[class] = {
                    ["Model"] = model,
                    ["Class"] = class,
                    ["Name"] = class,
                    ["GlideVehicle"] = true
                }
            end
        end
    end

    return vehicles
end

function Realistic_Police.IsVehicle(ent)
    if not IsValid(ent) then return false end

    Realistic_Police.VehiclesCached = Realistic_Police.VehiclesCached or Realistic_Police.GetAllVehicles()

    local parent = ent:GetParent()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ff2e56c03ac0379f5ba20b0eee5c3c51932f105e418d3b3b22798ac714529f5b

    if IsValid(parent) then
        ent = parent
    end

    local class = ""
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4

    if ent.GetVehicleClass && isfunction(ent.GetVehicleClass) then
        class = ent:GetVehicleClass()
    else
        class = ent:GetClass()
    end

    return istable(Realistic_Police.VehiclesCached[class])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379546

function Realistic_Police.GetVehicleClass(ent)
    if ent.GetVehicleClass && isfunction(ent.GetVehicleClass) then
        return ent:GetVehicleClass()
    else
        return ent:GetClass()
    end
end

