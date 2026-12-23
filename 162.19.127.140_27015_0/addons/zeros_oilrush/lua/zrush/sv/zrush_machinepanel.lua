-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_machinepanel.lua
if !SERVER then return end
zrush = zrush || {}
zrush.f = zrush.f || {}
zrush.MachineActions = zrush.MachineActions || {}


util.AddNetworkString( "zrush_OpenMachineUI_net" )
util.AddNetworkString( "zrush_CloseMachineUI_net" )
util.AddNetworkString( "zrush_ForceCloseMachineUI_net" )

util.AddNetworkString( "zrush_PurchaseModule_net" )
util.AddNetworkString( "zrush_SellModule_net" )
util.AddNetworkString( "zrush_TransactionComplete_net" )

util.AddNetworkString( "zrush_PerformAction_net" )

util.AddNetworkString( "zrush_ChangeFuel_net" )

net.Receive("zrush_PurchaseModule_net",function(len,ply)

    local entIndex = net.ReadFloat()
    local moduleID = net.ReadInt(16)

    local PurchaseModuleData = zrush.f.zrush_FindModuleDataByID( moduleID )

    local ent = Entity(entIndex)

    // SECU: machine valide, module existant et compatible, proprietaire
    if(!IsValid(ent) || !ent.MachineID || !ent.ModuleSocket || !PurchaseModuleData)then return end
    if(!table.HasValue(PurchaseModuleData.AllowedMachines, ent.MachineID))then return end
    if(!zrush.config.EquipmentSharing && !zrush.f.IsOwner(ply,ent))then
        zrush.f.Notify( ply, zrush.language.General["YouDontOwnThis"], 1 )
        return
    end

    // Add checks for disdtance
    if(ent:GetPos():Distance(ply:GetPos()) > 300)then
        zrush.f.Notify( ply, zrush.language.VGUI["TooFarAway"], 1 )
        return
    end

    // Does the player have the correct Rank do buy this module?
    local AllowedRanks = PurchaseModuleData.AllowedRank
    local plyRank = ply:GetUserGroup()
    local UserHasAllowedRank = false
    if(table.Count(AllowedRanks) > 0)then
        for a, b in pairs(AllowedRanks) do
            if (b == plyRank) then
                UserHasAllowedRank = true
                break
            end
        end
    else
        UserHasAllowedRank = true
    end
    if(UserHasAllowedRank == false)then
        zrush.f.Notify( ply, zrush.language.VGUI["WrongUserGroup"], 1 )
        return
    end

    // Check if the player has enough money
    local moduleCost = PurchaseModuleData.Price
    if(!zrush.f.HasMoney(ply,moduleCost))then

        zrush.f.Notify( ply, zrush.language.VGUI["Youcannotafford"], 1 )
        return
    end

    // Check if module of same type is allready installed
    local mType = PurchaseModuleData.Type
    if(zrush.f.zrush_HasModuleTypeInstalled( ent, mType))then
        zrush.f.Notify( ply, mType..zrush.language.VGUI["allreadyinstalled"], 1 )
        return
    end

    // This checks if there is a freeSocket for the module
    local freeSocket = zrush.f.zrush_SearchFreeSocket( ent )
    if(freeSocket)then

        // Takes some money from the player
        zrush.f.TakeMoney(ply,moduleCost)

        zrush.f.zrush_AddModule( moduleID, ent, freeSocket )

        local str = zrush.language.VGUI["Youbougt"]
    	str = string.Replace( str, "$Name", PurchaseModuleData.Name)
    	str = string.Replace( str, "$Price", PurchaseModuleData.Price)
    	str = string.Replace( str, "$Currency", zrush.config.Currency)
    	zrush.f.Notify( ply, str, 0 )

	    zrush_CreateEffectTable(nil,"zrush_sfx_cash01",ent,ent:GetAngles(),ent:GetPos())

        timer.Simple(0.1,function()
            net.Start("zrush_TransactionComplete_net")
            net.WriteFloat(entIndex)
            net.WriteTable( zrush.f.zrush_ReturnInstalledModules( ent ) )
            net.Broadcast()
        end)
    else
        zrush.f.Notify( ply, zrush.language.General["NoFreeSocketAvailable"], 1 )
    end
end)

net.Receive("zrush_SellModule_net",function(len,ply)

    local entIndex = net.ReadFloat()
    local moduleID = net.ReadInt(16)

    local ent = Entity(entIndex)

    // SECU: n'importe qui pouvait revendre les modules de la machine d'un autre
    if(!IsValid(ent) || !ent.MachineID || !ent.ModuleSocket || !zrush.f.zrush_FindModuleDataByID( moduleID ))then return end
    if(!zrush.config.EquipmentSharing && !zrush.f.IsOwner(ply,ent))then
        zrush.f.Notify( ply, zrush.language.General["YouDontOwnThis"], 1 )
        return
    end

    // Add checks for disdtance
    if(ent:GetPos():Distance(ply:GetPos()) > 300)then
        zrush.f.Notify( ply, zrush.language.VGUI["TooFarAway"], 1 )
        return
    end

    // This checks if there is a module with this id installed
    local ModuleKeyPos = zrush.f.zrush_FindModuleOnEntityByID( ent, moduleID )
    if(ModuleKeyPos)then

        zrush.f.zrush_RemoveModule(ent ,ent.ModuleSocket[ModuleKeyPos])
        local mData = zrush.f.zrush_FindModuleDataByID( moduleID )
        local earning = mData.Price * zrush.config.SellValue

        // Give the player the Cash
        zrush.f.GiveMoney(ply,earning)

        local str = zrush.language.VGUI["YouSold"]
        str = string.Replace( str, "$Name", mData.Name)
        str = string.Replace( str, "$Price", tostring(earning))
        str = string.Replace( str, "$Currency", zrush.config.Currency)
        zrush.f.Notify( ply, str, 0 )

        timer.Simple(0.1,function()
            net.Start("zrush_TransactionComplete_net")
            net.WriteFloat(entIndex)
            net.WriteTable( zrush.f.zrush_ReturnInstalledModules( ent ) )
            net.Broadcast()
        end)
    end
end)


// This returns the index if there is a module with this id installed
function zrush.f.zrush_FindModuleOnEntityByID( ent, id )
    local tModule
    for k, v in pairs(ent.ModuleSocket) do
		if(IsValid(v.Module))then
            if(v.ModuleID == id)then
                zrush.f.debug("Entity has module with ID: "..id)
                tModule = k
                break
            end
        end
	end
    return tModule
end

// This searches for a free module spot on out entity
function zrush.f.zrush_SearchFreeSocket( ent )
    local freeSocket
    for k, v in pairs(ent.ModuleSocket) do
		if(!IsValid(v.Module))then
            zrush.f.debug("Found Empty Socket on position "..k.." with attachmentPoint "..tostring(v.attachpoint))
            freeSocket = k
            break
        end
	end
    return freeSocket
end

// This checks if we allready have a module of that type installed
function zrush.f.zrush_HasModuleTypeInstalled( ent, mtype )
    local IsInstalled = false
    for k, v in pairs(ent.ModuleSocket) do
		if(IsValid(v.Module) )then
            local moduleType = zrush.f.zrush_FindModuleDataByID( v.ModuleID ).Type
            if(moduleType == mtype)then
                IsInstalled = true
                break
            end
        end
	end
    return IsInstalled
end

// This returns us a table with all the installed ids
function zrush.f.zrush_ReturnInstalledModules( ent )
    local installedModules = {}
    for k, v in pairs(ent.ModuleSocket) do
		if(IsValid(v.Module))then
            table.insert(installedModules,v.ModuleID)
        end
	end
    return installedModules
end

// This creates a Module on a machine
function zrush.f.zrush_AddModule( moduleID, ent ,freeSocketID)

    local freeSocket = ent.ModuleSocket[freeSocketID]

    local moduledata = zrush.f.zrush_FindModuleDataByID( moduleID )
    local attach = ent:GetAttachment(freeSocket.attachpoint)

    local aModule = ents.Create("zrush_module")

    aModule:SetPos(attach.Pos + attach.Ang:Up() *3)
    local ang = attach.Ang
    ang:RotateAroundAxis(attach.Ang:Right(),180)
    ang:RotateAroundAxis(attach.Ang:Up(),-180)
    aModule:SetAngles(ang)

    aModule:Spawn()
    aModule:Activate()
    aModule:SetParent(ent,freeSocket.attachpoint)

    aModule:SetAbilityID(moduledata.id)

    freeSocket.ModuleID = moduleID
    freeSocket.Module = aModule

    local mType = moduledata.Type

    if(mType == "SpeedBoost")then
        ent:SetSpeedBoost(moduledata.BoostAmount)
    elseif(mType == "ProductionBoost")then
        ent:SetProductionBoost(moduledata.BoostAmount)
    elseif(mType == "AntiJamBoost")then
        ent:SetAntiJamBoost(moduledata.BoostAmount)
    elseif(mType == "CoolingBoost")then
        ent:SetCoolingBoost(moduledata.BoostAmount)
    elseif(mType == "ExtraPipes")then
        ent:SetExtraPipes(moduledata.BoostAmount)
    elseif(mType == "RefineBoost")then
        ent:SetRefineBoost(moduledata.BoostAmount)
    end

	zrush_CreateAnimTable(aModule,"plugin",1.3)
    timer.Simple(1,function()
        if(IsValid(ent))then
            zrush_CreateEffectTable(nil,"zrush_sfx_connect_module",ent,ent:GetAngles(),ent:GetPos())
        end
    end)

    ent:ModulesChanged()
end

// This removes a Module from a machine
function zrush.f.zrush_RemoveModule(ent ,moduleSocket)

    local moduledata = zrush.f.zrush_FindModuleDataByID( moduleSocket.ModuleID )
    local mType = moduledata.Type

    if(mType == "SpeedBoost")then
        ent:SetSpeedBoost(0)
    elseif(mType == "ProductionBoost")then
        ent:SetProductionBoost(0)
    elseif(mType == "AntiJamBoost")then
        ent:SetAntiJamBoost(0)
    elseif(mType == "CoolingBoost")then
        ent:SetCoolingBoost(0)
    elseif(mType == "ExtraPipes")then
        ent:SetExtraPipes(0)
    elseif(mType == "RefineBoost")then
        ent:SetRefineBoost(0)
    end

    moduleSocket.ModuleID = -1
    moduleSocket.Module:Remove()
    moduleSocket.Module = nil

    zrush_CreateEffectTable(nil,"zrush_sfx_deconnect_module",ent,ent:GetAngles(),ent:GetPos())
    ent:ModulesChanged()
end


net.Receive("zrush_PerformAction_net",function(len,ply)

    local entIndex = net.ReadFloat()
    local actionID = net.ReadInt(16)

    local ent = Entity(entIndex)

    // SECU: entite/action valides, et pas de double demontage (duplication de caisse)
    if(!IsValid(ent) || !ent.MachineID || !zrush.MachineActions[actionID] || ent.zrush_Deconstructing)then return end

    if(!zrush.config.EquipmentSharing)then
        if(!zrush.f.IsOwner(ply,ent))then
            zrush.f.Notify( ply, zrush.language.General["YouDontOwnThis"], 1 )
            return
        end
    end

    // Add checks for disdtance, is allowed etc
    if(ent:GetPos():Distance(ply:GetPos()) > 300)then
        zrush.f.Notify( ply, zrush.language.VGUI["TooFarAway"], 1 )
        return
    end

	zrush.MachineActions[actionID](ply, ent)
end)

zrush.MachineActions = {
    // DeConstruct the Machine
	[1] = function(ply,ent)
        zrush_CreateEffectTable(nil,"zrush_sfx_deconnect",ent,ent:GetAngles(),ent:GetPos())
        ent:DeConstruct()
	end,

    // UnJam the Machine
    [2] = function(ply,ent)
        zrush_CreateEffectTable(nil,"zrush_sfx_unjam",ent,ent:GetAngles(),ent:GetPos())
        ent:UnJamMachine()
	end,

    // CoolDown the Machine
    [3] = function(ply,ent)
        zrush_CreateEffectTable(nil,"zrush_sfx_cooldown",ent,ent:GetAngles(),ent:GetPos())
        ent:CoolDownMachine()
	end,

    // Start the Machine Working
    [4] = function(ply,ent)
        //zrush_CreateEffectTable(nil,"zrush_sfx_cooldown",ent,ent:GetAngles(),ent:GetPos())
        ent:ToggleMachineWork(ply)
	end,

    // Stop the Machine Working
    [5] = function(ply,ent)
        //zrush_CreateEffectTable(nil,"zrush_sfx_cooldown",ent,ent:GetAngles(),ent:GetPos())
        ent:ToggleMachineWork(ply)
	end,
}


net.Receive("zrush_ChangeFuel_net",function(len,ply)

    local entIndex = net.ReadFloat()
    local fuelID = net.ReadInt(16)

    local ent = Entity(entIndex)

    // SECU: raffinerie valide et type de carburant existant
    if(!IsValid(ent) || ent:GetClass() ~= "zrush_refinery" || !zrush.Fuel[fuelID])then return end

    if(!zrush.config.EquipmentSharing)then
        if(!zrush.f.IsOwner(ply,ent))then
            zrush.f.Notify( ply, zrush.language.General["YouDontOwnThis"], 1 )
            return
        end
    end

    // Add checks for disdtance, have money, is allowed etc
    if(ent:GetPos():Distance(ply:GetPos()) > 300)then
        zrush.f.Notify( ply, zrush.language.VGUI["TooFarAway"], 1 )
        return
    end

    ent:ChangedFuel(fuelID)
end)

