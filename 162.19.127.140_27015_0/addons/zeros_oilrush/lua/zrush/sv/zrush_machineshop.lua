-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_machineshop.lua
if !SERVER then return end
zrush = zrush || {}
zrush.f = zrush.f || {}
zrush.f.MachineShop = zrush.f.MachineShop || {}

util.AddNetworkString( "zrush_MachineCrate_Open_net" )
util.AddNetworkString( "zrush_MachineCrate_Close_net" )
util.AddNetworkString( "zrush_MachineCrate_Buy_net" )
util.AddNetworkString( "zrush_MachineCrate_Sell_net" )
util.AddNetworkString( "zrush_MachineCrate_Update_net" )


net.Receive("zrush_MachineCrate_Buy_net",function(len,ply)

    local crateIndex = net.ReadFloat()
	local machineshopId = net.ReadInt(16)


    // Add checks for disdtance, is owner
    local ent = Entity(crateIndex)
    // SECU: caisse valide, vide, a soi et ouverte par soi
    if(!IsValid(ent) || ent:GetClass() ~= "zrush_machinecrate" || !zrush.MachineShop[machineshopId])then return end
    if(ent:GetMachineID() ~= "nil" || ent:GetOccupiedByUser() ~= ply:SteamID())then return end
    if(!zrush.config.EquipmentSharing && !zrush.f.IsOwner(ply,ent))then return end
    if(ent:GetPos():Distance(ply:GetPos()) > 300)then
        zrush.f.Notify( ply, zrush.language.VGUI["TooFarAway"], 1 )
        return
    end

	zrush.f.MachineShop.Buy(crateIndex,machineshopId,ply)
end)

function zrush.f.MachineShop.Buy(crateIndex,machineshopId,ply)

    // Check if the player has enough money
    local cost = zrush.MachineShop[machineshopId].price
    if(!zrush.f.HasMoney(ply,cost))then
        zrush.f.Notify( ply,zrush.language.VGUI["Youcannotafford"], 1 )
        return
    end

    local str = zrush.language.VGUI["Youbougt"]
    str = string.Replace( str, "$Name", zrush.MachineShop[machineshopId].name)
    str = string.Replace( str, "$Price", tostring(cost))
    str = string.Replace( str, "$Currency", zrush.config.Currency)
    zrush.f.Notify( ply, str, 0 )

    // Takes some money from the player
    zrush.f.TakeMoney(ply,cost)
    zrush_CreateEffectTable(nil,"zrush_sfx_cash01",ply,ply:GetAngles(),ply:GetPos())


    local ent = Entity(crateIndex)
	ent:SetMachineID(zrush.MachineShop[machineshopId].machineID)
end


util.AddNetworkString( "zrush_MachineCrate_Sell_net" )
// This gets called from then machine options box
net.Receive( "zrush_MachineCrate_Sell_net", function( len, ply )
	local entIndex = net.ReadFloat()
	local ent = Entity(entIndex)

    // SECU: caisse valide contenant une machine, ouverte par soi, a soi (sauf AllowSell)
    if(!IsValid(ent) || ent:GetClass() ~= "zrush_machinecrate" || ent:GetMachineID() == "nil" || !zrush.f.zrush_FindMachineDataByID(ent:GetMachineID()))then return end
    if(ent:GetOccupiedByUser() ~= ply:SteamID())then return end
    if(!zrush.config.EquipmentSharing && !zrush.f.IsOwner(ply,ent) && zrush.config.Machine["MachineCrate"].AllowSell == false)then return end

    if(ent:GetPos():Distance(ply:GetPos()) > 300)then
        zrush.f.Notify( ply, zrush.language.VGUI["TooFarAway"], 1 )
        return
    end

	zrush.f.MachineShop.Sell(entIndex,ent:GetMachineID(),ply)
end)

function zrush.f.MachineShop.Sell(crateIndex,MachineID,ply)

	local ent = Entity(crateIndex)

    // Here we sell all the modules
    if(ent.InstalledModules && table.Count(ent.InstalledModules) > 0)then
        for k, v in pairs(ent.InstalledModules) do
            local mData = zrush.f.zrush_FindModuleDataByID( v )
            local earning = mData.Price * zrush.config.SellValue

            local str = zrush.language.VGUI["YouSold"]
            str = string.Replace( str, "$Name", mData.Name)
            str = string.Replace( str, "$Price", tostring(earning))
            str = string.Replace( str, "$Currency", zrush.config.Currency)
            zrush.f.Notify( ply, str, 0 )

            // Give the player the Cash
             zrush.f.GiveMoney(ply,earning)
        end
    end

    local machineData = zrush.f.zrush_FindMachineDataByID( MachineID )

	// Add money function for the machine
    local earning = machineData.price * zrush.config.SellValue

    local str = zrush.language.VGUI["YouSold"]
    str = string.Replace( str, "$Name", machineData.name)
    str = string.Replace( str, "$Price", tostring(earning))
    str = string.Replace( str, "$Currency", zrush.config.Currency)
    zrush.f.Notify( ply, str, 0 )

    // Give the player the Cash
    zrush.f.GiveMoney(ply,earning)

	zrush_CreateEffectTable(nil,"zrush_sfx_cash01",ply,ply:GetAngles(),ply:GetPos())

    // Here we reset all the information
    ent:SetMachineID("nil")
    ent.InstalledModules = {}
    ent:AddModules(ent.InstalledModules)
end

