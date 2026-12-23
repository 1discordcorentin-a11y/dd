-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sh/zrush_utility.lua
zrush = zrush || {}
zrush.f = zrush.f || {}
zrush.utility = zrush.utility || {}

if SERVER then

	concommand.Add( "zrush_debug", function( ply, cmd, args )
		local tr = ply:GetEyeTrace()
		local trEnt = tr.Entity

		if(IsValid(trEnt))then
			print(zrush.f.GetOwner(trEnt):Nick())
		end
	end)

	// Basic notify function
	function zrush.f.Notify( ply, msg, ntfType )
		if(ntfType == 1)then
			ply:EmitSound("zrush_sfx_error")
		end
		if zrush.config.selectedGamemode == "DarkRP"  then
			DarkRP.notify( ply, ntfType, 8, msg )
		else
			ply:ChatPrint(msg)
		end
	end

	// This checks if the player is a admin
	function zrush.f.IsAdmin(ply)
		local isAdmin = false

		if( table.HasValue(zrush.config.allowedRanks, ply:GetUserGroup()) )then
			isAdmin = true
		end

		return isAdmin
	end

	// This saves the owners SteamID
	function zrush.f.SetOwnerID(ent, ply)
		if(IsValid(ply))then
			ent:SetNWString( "ZRUSH_Owner", ply:SteamID() )
			ent:CPPISetOwner(ply)
		else
			ent:SetNWString( "ZRUSH_Owner", "world" )
		end
	end

	// This updates the Machine UI
	util.AddNetworkString( "zrush_UpdateMachineUI_net" )
	function zrush.f.UpdateMachineUI(ent,UpdateShop)
		timer.Simple(0.1,function()
			if(IsValid(ent))then
				net.Start("zrush_UpdateMachineUI_net")
				net.WriteFloat(ent:EntIndex())
				net.WriteTable( zrush.f.zrush_ReturnInstalledModules( ent ) )
				net.WriteBool(UpdateShop)
				net.Broadcast()
			end
		end)
	end

	// This Updates the Machine Sound
	util.AddNetworkString( "zrush_UpdateMachineSound_net" )
	function zrush.f.UpdateMachineSound(ent)
		timer.Simple(0.1,function()
			if(IsValid(ent))then
				net.Start("zrush_UpdateMachineSound_net")
				net.WriteFloat(ent:EntIndex())
				net.Broadcast()
			end
		end)
	end

	// This gets called when we change the state of a entity
	function zrush.f.SetMachineState(state,ent)
		if(state ~= ent:GetState())then
			zrush.f.debug("("..ent:EntIndex()..") Machine("..ent:GetClass()..") State: "..state)
			ent:SetState(state)
		end
	end

	// This creates a explosion for a entity
	function zrush.f.EntityExplosion(ent,EntityID,DoesDamage)
		if( string.sub(ent:GetClass(), 1,12 )   == "zrush_barrel")then
			net.Start("zrush_CloseFuelSplitUI_net")
			net.WriteFloat(ent:EntIndex())
			net.Broadcast()
		else
			net.Start("zrush_CloseMachineUI_net")
			net.WriteFloat(ent:EntIndex())
			net.Broadcast()

			zrush.f.SetMachineState("EXPLODING",ent)
		end

		if timer.Exists( "zrush_working_"..ent:EntIndex() ) == true then
			timer.Destroy("zrush_working_"..ent:EntIndex())
		end

		if timer.Exists( "zrush_explosiontimer_"..ent:EntIndex() ) == true then
			timer.Destroy("zrush_explosiontimer_"..ent:EntIndex())
		end

		local radius = zrush.config.Machine[EntityID].OverHeat_Radius || 100

		if(DoesDamage)then
			for k, v in pairs(ents.FindInSphere( ent:GetPos(), radius ) ) do
				if(IsValid(v) && v:IsPlayer() && v:Alive())then
					v:TakeDamage( zrush.config.Machine[EntityID].OverHeat_Damage || 10, ent, ent )
				end
			end
		end

		local vPoint = ent:GetPos()
	    local effectdata = EffectData()
		local scale = (1/200) * radius
	    effectdata:SetStart(vPoint)
	    effectdata:SetOrigin(vPoint)
	    effectdata:SetScale(scale)
	    util.Effect("Explosion", effectdata)

		timer.Simple(0.1,function()
			if(IsValid(ent))then
				ent:Remove()
			end
		end)
	end

	// These are the attachment points IDs the machine have
	zrush.utility.MachineSockets = zrush.utility.MachineSockets || {}
	zrush.utility.MachineSockets["Drill"] = {1,2,3}
	zrush.utility.MachineSockets["Burner"] = {1,2,3}
	zrush.utility.MachineSockets["Pump"] = {1,2,3}
	zrush.utility.MachineSockets["Refinery"] = {1,2,3,4}

	// A function for created module sockets
	function zrush.f.CreateSockets(ent)
		local count = math.Clamp(zrush.config.Machine[ent.MachineID].Module_Sockets,1,table.Count(zrush.utility.MachineSockets[ent.MachineID]))
		ent.ModuleSocket = ent.ModuleSocket || {}

		for i = 1, count do
			local aPoint = zrush.utility.MachineSockets[ent.MachineID][i]
			local attach = ent:GetAttachment(aPoint)

		    local socket = ents.Create("zrush_animbase")
			socket:SetModel("models/zerochain/props_oilrush/zor_module_socket.mdl")
		    socket:SetPos(attach.Pos)

		    local ang = attach.Ang
		   ang:RotateAroundAxis(attach.Ang:Right(),-90)
		    ang:RotateAroundAxis(attach.Ang:Up(),-180)
		    socket:SetAngles(ang)

		    socket:Spawn()
		    socket:Activate()
		    socket:SetParent(ent,aPoint)

			local atable = {
				ModuleID  = -1,
				Module = nil,
				attachpoint = aPoint,
			}
			table.insert(ent.ModuleSocket,atable)
		end
	end
end


if CLIENT then

	local wMod = ScrW() / 1920
	local hMod = ScrH() / 1080
	local zrush_fuelbuyer_notifictations = {}

	// This creates a custom fuel buyer notification
	function zrush.f.FuelBuyerNotify(npc, msg ,time)

		local npcName = npc:GetNPCName()
		local NotifyPanel
		-- Notification panel
		NotifyPanel = vgui.Create( "DNotify" )
		NotifyPanel:SetPos( wMod*355, hMod*240 )
		NotifyPanel:SetSize( 200*wMod, 330*hMod )
		NotifyPanel:SetLife( time )
		NotifyPanel:SizeToContentsY( 3 )
		table.insert(zrush_fuelbuyer_notifictations,NotifyPanel)

		-- Gray background panel
		local bg = vgui.Create( "DPanel", NotifyPanel )
		bg:Dock( FILL )
		bg:SetBackgroundColor( Color( 64, 64, 64 ) )

		-- Image ( parented to background panel )
		local img = vgui.Create( "DImage", bg )
		img:SetPos( 11*wMod, 11*hMod )
		img:SetSize( 177*wMod, 177*hMod )
		img:SetImage( zrush.config.FuelBuyer.NotifyImage )

		-- A label message ( parented to background panel )
		local lbl = vgui.Create( "DLabel", bg )
		lbl:SetPos( 11*wMod, 190*hMod )
		lbl:SetSize( 128*wMod, 50*hMod )
		lbl:SetText( npcName..": ")
		lbl:SetTextColor( Color( 125, 125, 255 ) )
		lbl:SetFont( "zrush_npc_font04" )
		lbl:SetWrap( true )
		lbl:SetContentAlignment(7)

		-- A label message ( parented to background panel )
		local lbl = vgui.Create( "DLabel", bg )
		lbl:SetPos( 11*wMod, 210*hMod )
		lbl:SetSize( 190*wMod, 300*hMod )
		lbl:SetText( msg )
		lbl:SetTextColor( Color( 255, 255, 255 ) )
		lbl:SetFont( "zrush_npc_font05" )
		lbl:SetWrap( true )
		lbl:SetContentAlignment(7)

		-- Add the background panel to the notification
		NotifyPanel:AddItem( bg )
	end

	// This destroys all active notifications
	function zrush.f.FuelBuyerNotify_RemoveAll()
		for k, v in pairs(zrush_fuelbuyer_notifictations) do
			if(IsValid(v))then
				v:Remove()
			end
		end
	end


	net.Receive( "zrush_UpdateMachineSound_net", function( len, ply )
		local entIndex = net.ReadFloat()
		if(entIndex)then
			local ent = Entity(entIndex)
			if(IsValid(ent))then
				ent:UpdateSoundInfo()
			end
		end
	end)
end

// This returns the fuel data by the specified id
function zrush.f.zrush_FindFuelDataByID( id )
    local tModule
    for k, v in pairs(zrush.Fuel) do
        if(v.id == id)then
            tModule = v
            break
        end
	end
    return tModule
end

// This returns the module with the specified ID
function zrush.f.zrush_FindModuleDataByID( id )
    local tModule
    for k, v in pairs(zrush.AbilityModules) do
        if(v.id == id)then
            tModule = v
            break
        end
	end
    return tModule
end

// This returns the module with the specified ID
function zrush.f.zrush_FindModuleDataByType( type )
    local tModule
    for k, v in pairs(zrush.AbilityModules) do
        if(v.Type == type)then
            tModule = v
            break
        end
	end
    return tModule
end

// This returns the machine with the specified MachineID
function zrush.f.zrush_FindMachineDataByID( MachineID )
    local tMachine
    for k, v in pairs(zrush.MachineShop) do
        if(v.machineID == MachineID)then
            tMachine = v
            break
        end
	end
    return tMachine
end

// This returns the entites owner SteamID
function zrush.f.GetOwnerID(ent)
	return ent:GetNWString( "ZRUSH_Owner", "nil" )
end

// This returns the owner
function zrush.f.GetOwner(ent)
	if(IsValid(ent))then
		local id = ent:GetNWString( "ZRUSH_Owner", "nil" )
		local ply = player.GetBySteamID( id )
		if(IsValid(ply))then
			return ply
		else
			return false
		end
	else
		return false
	end
end

// This returns true if the input is the owner
function zrush.f.IsOwner(ply,ent)
	if(IsValid(ent))then
		local id = ent:GetNWString( "ZRUSH_Owner", "nil" )
		local ply_id = ply:SteamID()
		if(IsValid(ply) && id == ply_id || id == "world")then
			return true
		else
			return false
		end
	else
		return false
	end
end

// Used for Color Lerp
function zrush.f.zrush_LerpColor(t, c1, c2)
	local c3 = Color(0,0,0)
	c3.r = Lerp(t, c1.r , c2.r)
	c3.g = Lerp(t, c1.g , c2.g)
	c3.b = Lerp(t, c1.b , c2.b)
	c3.a = Lerp(t, c1.a , c2.a)
	return c3
end

// This returns the total sell value of the machine
function zrush.f.ReturnMachineCrateValue(machinecrate,InstalledModules)
	local totalValue = 0
	if(InstalledModules && table.Count(InstalledModules) > 0)then
        for k, v in pairs(InstalledModules) do
            local mData = zrush.f.zrush_FindModuleDataByID( v )
            local earning = mData.Price * zrush.config.SellValue
			totalValue = totalValue + earning
        end
    end
	local machineData = zrush.f.zrush_FindMachineDataByID( machinecrate:GetMachineID() )

	totalValue = totalValue + machineData.price * zrush.config.SellValue
	return totalValue
end

// Used for Debug
function zrush.f.debug(mgs)
	if(zrush.config.Debug)then
		print("[    DEBUG    ] "..mgs)
	end
end

// This returns the Final Boost Value
function zrush.f.zrush_ReturnBoostValue(machineID,BoostType,machine)
	local boostValue = "nil"
	if(BoostType == "SpeedBoost")then
		boostValue = math.Clamp(zrush.config.Machine[machineID].Speed * (1 - machine:GetSpeedBoost()),0.1,99)
	elseif(BoostType == "ProductionBoost")then
		boostValue = zrush.config.Machine[machineID].Amount * (1 + machine:GetProductionBoost())
	elseif(BoostType == "AntiJamBoost")then

		boostValue = math.Clamp((zrush.config.Machine[machineID].JamChance + machine:GetHole():GetChaosEventBoost()) * (1 - machine:GetAntiJamBoost()),0,99999)

	elseif(BoostType == "CoolingBoost")then

		local chaoeseventBoost = 0
		if(machine:GetClass() == "zrush_burner")then chaoeseventBoost = machine:GetHole():GetChaosEventBoost()end
		boostValue = math.Clamp((zrush.config.Machine[machineID].OverHeat_Chance + chaoeseventBoost) *  (1 - machine:GetCoolingBoost()),0,99999)

	elseif(BoostType == "ExtraPipes")then
		boostValue = zrush.config.Machine[machineID].MaxHoldPipes + machine:GetExtraPipes()
	elseif(BoostType == "RefineBoost")then
		boostValue = math.Clamp(zrush.Fuel[machine:GetFuelTypeID()].refineoutput * (1 + machine:GetRefineBoost()),0.01,1)
	end

	boostValue = math.Round(boostValue,2)
	return boostValue
end

