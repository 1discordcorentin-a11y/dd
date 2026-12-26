-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/realistic_cardealer/client/cl_dealer.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

--[[ LBDH (11/11, lots 6 et 13 du plan de migration vers LimuleLib v3) : l'ancien menu d'achat du RCD (RCD.MainMenu,
     BaseFrame, ReloadVehiclesList, ReloadButtons, personnalisation, assurance, essai, néons) est retiré du code ; le
     parc automobile (cl_parc.lua) l'a remplacé. Restent ici : les roues des modèles simfphys (RCD.GenerateWheels, lues
     par le parc), la liste des véhicules du serveur, la synchronisation des variables du RCD et le message
     RCD:Main:Client (ouverture du parc, véhicules sortis, préchargement des modèles).

    RCD.ClientTable["vehiclesBought"] = anciennes entrées d'achat du joueur (lues telles quelles)
    RCD.ClientTable["vehiclesTable"] = véhicules du parc ouvert
    RCD.ClientTable["npcUsed"] = le PNJ du parc ouvert
    RCD.ClientTable["vehicleSpawned"] = véhicules sortis par le joueur
    RCD.ClientTable["NWToSynchronize"] = variables reçues avant leur entité
]]

RCD.ClientTable = RCD.ClientTable or {}
RCD.ClientTable["vehiclesBought"] = RCD.ClientTable["vehiclesBought"] or {}

--[[ Create all wheels on all dmodel for some models ]]--
function RCD.GenerateWheels(ent, class)
    if not IsValid(ent) then return end

    local tbl = list.Get("simfphys_vehicles")
    if not tbl[class] then return end

    if ent["wheels"] then
        for k, wheel in ipairs(ent["wheels"]) do
            if not IsValid(wheel) then continue end

            wheel:Remove()
            ent["wheels"] = {}
        end
    end
    
    if tbl[class]["Members"] && tbl[class]["Members"].CustomWheels then
        local wheelsPos = {
            tbl[class]["Members"].CustomWheelPosFL,
            tbl[class]["Members"].CustomWheelPosFR,
            tbl[class]["Members"].CustomWheelPosRL,
            tbl[class]["Members"].CustomWheelPosRR
        }
        
        local wheelsAngle = tbl[class]["Members"].CustomWheelAngleOffset or RCD.Constants["angleOrigin"]
        local CustomWheelModel = tbl[class]["Members"].CustomWheelModel or "models/props_phx/wheels/magnetic_small.mdl"
        local SeatYaw = tbl[class]["Members"].SeatYaw or 0
        local massCenter = tbl[class]["Members"].CustomMassCenter or Vector(0, 0, 0)

        ent["wheels"] = {}
        for i=1, 4 do
            if not isvector(wheelsPos[i]) then continue end
            
            ent["wheels"][i] = ClientsideModel(CustomWheelModel, RENDERGROUP_OPAQUE)
            if not IsValid(ent["wheels"][i]) then continue end

            ent["wheels"][i]:SetNoDraw(true)
            ent["wheels"][i]:SetPos(ent:LocalToWorld(wheelsPos[i]*ent:GetModelScale()) + massCenter)
            ent["wheels"][i]:SetAngles(ent:LocalToWorldAngles(wheelsAngle) + (i%2 == 0 and RCD.Constants["angleWheel"] or RCD.Constants["angleOrigin"]) + Angle(0, SeatYaw, 0))

            -- if tbl[class].SpawnAngleOffset then
            --     ent["wheels"][i]:SetAngles(ent["wheels"][i]:GetAngles() + Angle(0, tbl[class].SpawnAngleOffset, 0))
            -- end

            ent["wheels"][i]:SetModelScale(ent:GetModelScale())
            ent["wheels"][i]:SetParent(ent)
        end
    else
        local wheelsPos = {
            ent:GetAttachment(ent:LookupAttachment("wheel_fl")),
            ent:GetAttachment(ent:LookupAttachment("wheel_fr")),
            ent:GetAttachment(ent:LookupAttachment("wheel_rl")),
            ent:GetAttachment(ent:LookupAttachment("wheel_rr")),
        }
        
        local CustomWheelModel = (tbl[class].CustomWheelModel_R and (index == 3 or index == 4 or index == 5 or index == 6)) and tbl[class].CustomWheelModel_R or tbl[class].CustomWheelModel

        for i=1, 4 do
            if not isvector(wheelsPos[i]) then continue end
            
            ent["wheels"][i] = ClientsideModel(CustomWheelModel, RENDERGROUP_OPAQUE)
            if not IsValid(ent["wheels"][i]) then continue end

            ent["wheels"][i]:SetNoDraw(true)
            ent["wheels"][i]:SetPos(ent:LocalToWorld(wheelsPos[i]["Pos"]))
            ent["wheels"][i]:SetAngles(ent:LocalToWorldAngles(wheelsPos[i]["Ang"]))
            ent["wheels"][i]:SetModelScale(ent:GetModelScale())
            ent["wheels"][i]:SetParent(ent)
        end
    end
end

hook.Add("HUDPaint", "RCD:HUDPaint:LoadVehicleList", function()
    RCD.VehiclesList = RCD.GetAllVehicles() or {}
    RCD.LocalPlayer = LocalPlayer()

    hook.Remove("HUDPaint", "RCD:HUDPaint:LoadVehicleList")
end)

local syncNWCooldown = 0
hook.Add("Think", "RCD:Client:Think", function()
    if not IsValid(RCD.LocalPlayer) then return end
    local curTime = CurTime()
    if syncNWCooldown < curTime then
        for entIndex, values in pairs(RCD.ClientTable["NWToSynchronize"] or {}) do

            local ent = Entity(entIndex)
            if not IsValid(ent) then continue end

            ent.RCDNWVariables = ent.RCDNWVariables or {}
            for k, v in pairs(values) do
                ent.RCDNWVariables[k] = v
            end
            
            RCD.ClientTable["NWToSynchronize"][entIndex] = nil       
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7f4ccde67a94aa1a4a3d7e5ece96f86f23e250252bfef9fed5a9a3056fc8aecc
        
        syncNWCooldown = curTime + 0.5
    end
end)

net.Receive("RCD:Main:Client", function()
    local uInt = net.ReadUInt(4)

    --[[ Sync NW variables ]]
    if uInt == 1 then
        RCD.ClientTable["NWToSynchronize"] = RCD.ClientTable["NWToSynchronize"] or {}
            
        local entAmountToSynchronize = net.ReadUInt(12)
        for i=1, entAmountToSynchronize do
            
            local entIndex = net.ReadUInt(32)
            local ent = Entity(entIndex)

            local needToSync = {}
            local varAmountToSynchronize = net.ReadUInt(4)
            
            for i=1, varAmountToSynchronize do
                local valueType = net.ReadString()
                
                if IsValid(ent) then
                    ent.RCDNWVariables = ent.RCDNWVariables or {}

                    local valueName, value = net.ReadString(), net["Read"..RCD.TypeNet[valueType]](((RCD.TypeNet[valueType] == "Int") and 32))
                    ent.RCDNWVariables[valueName] = value
                else
                    
                    needToSync[net.ReadString()] = net["Read"..RCD.TypeNet[valueType]](((RCD.TypeNet[valueType] == "Int") and 32))
                end
            end

            if not IsValid(ent) then
                RCD.ClientTable["NWToSynchronize"][entIndex] = RCD.ClientTable["NWToSynchronize"][entIndex] or {}
                
                for k,v in pairs(needToSync) do
                    RCD.ClientTable["NWToSynchronize"][entIndex][k] = v
                end
            end
        end
        
    --[[ Open the menu, set the first vehicle selected and the vehicle id ]]
    elseif uInt == 2 then
        local groupsList = {}
        
        local groupsListCount = net.ReadUInt(12)
        for i=1, groupsListCount do
            local groupsId = net.ReadUInt(32)

            groupsList[groupsId] = true
        end

        local npc = net.ReadEntity()

        RCD.ClientTable["vehiclesTable"] = {}
        RCD.ClientTable["npcUsed"] = npc

        local canOpen = false
        for k, v in pairs(RCD.AdvancedConfiguration["vehiclesList"]) do
            if not groupsList[v.groupId] then continue end

            v.price = tonumber(v.price) or 0

            local npcDisableGarage = RCD.GetSetting("garageNoShop", "boolean")
            local npcDisableShop = RCD.GetSetting("shopNoGarage", "boolean")
    
            if npcDisableGarage then
                local npc = RCD.ClientTable["npcUsed"]
    
                if IsValid(npc) then
                    local shopDisable = RCD.GetNWVariables("rcd_npc_disable_shop", npc)
                    if shopDisable && not RCD.ClientTable["vehiclesBought"][k] then
                        continue
                    end
                end
            end
            
            if npcDisableShop then
                local npc = RCD.ClientTable["npcUsed"]
    
                if IsValid(npc) then
                    local garageDisable = RCD.GetNWVariables("rcd_npc_disable_garage", npc)
                    if garageDisable && RCD.ClientTable["vehiclesBought"][k] then
                        continue
                    end
                end
            end

            RCD.ClientTable["vehiclesTable"][k] = v
            canOpen = true
        end

        if not canOpen then RCD.Notification(5, RCD.GetSentence("carDealerNotConfigured")) return end 

        for k,v in pairs(RCD.ClientTable["vehiclesTable"]) do
            RCD.ClientTable["vehicleSelected"] = v
            RCD.ClientTable["carrouselId"] = 1
            
            -- LBDH : le parc automobile (cl_parc.lua) remplace le menu d'origine, retiré le 11/11
            if RCD.ParcMenu then RCD.ParcMenu() end
            return
        end

    --[[ Remove vehicle to the table when the player sell it ]]
    elseif uInt == 4 then
        local vehicleId = net.ReadUInt(32)
        if not isnumber(vehicleId) then return end

        RCD.ClientTable["vehiclesBought"][vehicleId] = nil

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f505a4274a49d502859be00fa0497ab0cbe9af30b2e45344f026db5707ca7364

    --[[ Just close the menu ]]
    elseif uInt == 5 then
        local vehcIndex = net.ReadUInt(16)
        
        --[[ Fix a problem with SVMOD ]]
        timer.Simple(0.5, function()
            local vehc = Entity(vehcIndex)
            if not IsValid(vehc) then return end

            if not RCD.LocalPlayer:InVehicle() then return end
            
            hook.Run("SV_PlayerEnteredVehicle", nil, vehc)
        end)     


    --[[ Get the table of vehicles spawned ]]
    elseif uInt == 8 then
        local vehicleSpawned = {}

        local vehicleSpawnedCount = net.ReadUInt(8)
        for i=1, vehicleSpawnedCount do
            local vehicleId = net.ReadUInt(32)
            if not isnumber(vehicleId) then return end

            vehicleSpawned[vehicleId] = true
        end

        RCD.ClientTable["vehicleSpawned"] = vehicleSpawned

    --[[ Sync the table of vehicles bought ]]
    elseif uInt == 10 then
        local bytesAmount = net.ReadUInt(32)
        local unCompressTable = util.Decompress(net.ReadData(bytesAmount)) or ""
        local vehiclesTable = util.JSONToTable(unCompressTable)
        
        RCD.ClientTable["vehiclesBought"] = vehiclesTable
        
    elseif uInt == 12 then
        local modelsTable = {}
        local countModels = net.ReadUInt(32)

        for i=1, countModels do
            local model = net.ReadString()
            util.PrecacheModel(model)

            modelsTable[#modelsTable + 1] = model
        end

        if IsValid(RCD.PanelPrecache) then RCD.PanelPrecache:Remove() end
        RCD.PanelPrecache = vgui.Create("DModelPanel")
        RCD.PanelPrecache:SetSize(ScrH()*0.1, ScrH()*0.1)
        RCD.PanelPrecache:SetPos(ScrW()-ScrH()*0.1, ScrH()-ScrH()*0.1)
        RCD.PanelPrecache.LayoutEntity = function() end

        timer.Create("rcd_model_precache", 0.5, #modelsTable, function()
            if not IsValid(RCD.PanelPrecache) then
                timer.Remove("rcd_model_precache")
                return 
            end

            local model = modelsTable[timer.RepsLeft("rcd_model_precache")]
            if not isstring(model) then return end
            
            RCD.PanelPrecache:SetModel(modelsTable[timer.RepsLeft("rcd_model_precache")])

            if timer.RepsLeft("rcd_model_precache") <= 1 then
                if IsValid(RCD.PanelPrecache) then
                    RCD.PanelPrecache:Remove()
                end
            end
        end)
    elseif uInt == 15 then
        RCD.VehiclesList = RCD.VehiclesList or RCD.GetAllVehicles()

        local countVariables = net.ReadUInt(15)

        local needToReloadVehicle = false
        for i=1, countVariables do
            local key = net.ReadString()
            local valueType = net.ReadString()

            local value = net["Read"..RCD.TypeNet[valueType]](((RCD.TypeNet[valueType] == "Int") and 32))
            
            RCD.NWVariables = RCD.NWVariables or {}
            RCD.NWVariables["variablesWithoutEntities"] = RCD.NWVariables["variablesWithoutEntities"] or {}

            RCD.NWVariables["variablesWithoutEntities"][key] = value

            if RCD.VehiclesList[key] then
                needToReloadVehicle = true
            end
        end

        if needToReloadVehicle then
            RCD.VehiclesList = RCD.GetAllVehicles() or {}
        end
    end
end)


