-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_machinecrate_builder_sv.lua
if(!SERVER)then return end

// This function disambles the machine into a crate
function zrush.f.MachineCrateBuilder.DeConstruct( machine )
    local tMachine = machine
    // SECU: un seul demontage par machine (sinon N caisses = duplication)
    if(tMachine.zrush_Deconstructing)then return end
    tMachine.zrush_Deconstructing = true
    local tPlayer = zrush.f.GetOwner(tMachine)
    local tOwnerID = zrush.f.GetOwnerID(tMachine)
    timer.Simple(0.1,function()
        if(IsValid(tMachine))then
            local ent = ents.Create("zrush_machinecrate")
            local pos = tMachine:GetPos()
            if(tMachine.MachineID ~= "Refinery")then
                local hole = tMachine:GetHole()
                if(IsValid(hole))then
                    pos = hole:GetPos()
                end
            end

            ent:SetAngles( tMachine:GetAngles() )
            ent:SetPos(pos + Vector(0,0,50))
            ent:Spawn()
            ent:Activate()
            // FIX: 'ply' etait la metatable Player globale (erreur Lua) -> proprietaire de la machine
            if(IsValid(tPlayer))then
                zrush.f.SetOwnerID(ent, tPlayer)
            else
                ent:SetNWString( "ZRUSH_Owner", tOwnerID )
            end

            local installedModules = zrush.f.zrush_ReturnInstalledModules( tMachine )

            // Here we add all the module info too the  crate
            ent:AddModules(installedModules)

    		ent:SetMachineID(tMachine.MachineID)

            tMachine:Remove()
        end
    end)
end


util.AddNetworkString( "zrush_MachineCrateOB_Place_net" )

// This gets called from then machine options box
net.Receive( "zrush_MachineCrateOB_Place_net", function( len, ply )
    local entIndex = net.ReadFloat()
    local ent = Entity(entIndex)

    // SECU: seul le proprietaire qui a ouvert la caisse peut la deployer
    if(!IsValid(ent) || ent:GetClass() ~= "zrush_machinecrate" || ent:GetMachineID() == "nil")then return end
    if(ent:GetOccupiedByUser() ~= ply:SteamID() || ent:GetPos():Distance(ply:GetPos()) > 300)then return end
    if(!zrush.config.EquipmentSharing && !zrush.f.IsOwner(ply,ent))then
        zrush.f.Notify( ply, zrush.language.General["YouDontOwnThis"], 1 )
        return
    end

	zrush.f.MachineCrateBuilder.SelectEntity(ent,ply)
end)


util.AddNetworkString( "zrush_MachineCrateBuilder_SelectEntity_net" )
util.AddNetworkString( "zrush_MachineCrateBuilder_DeselectEntity_net" )
util.AddNetworkString( "zrush_MachineCrateBuilder_BuildEntity_net" )

// The Selection action
function zrush.f.MachineCrateBuilder.SelectEntity( ent, ply )
    if(IsValid(ent))then
        DropEntityIfHeld(ent)

        ent:SetCrateOccupied(ply)

        zrush_CreateEffectTable(nil,"zrush_sfx_drill_loadpipe",ent,ent:GetAngles(),ent:GetPos())

        net.Start("zrush_MachineCrateBuilder_SelectEntity_net")
        net.WriteFloat(ent:EntIndex())
        net.Send(ply)
    end
end


// The Cancel action
net.Receive("zrush_MachineCrateBuilder_DeselectEntity_net",function(len,ply)
    local entIndex = net.ReadFloat()
    local ent = Entity(entIndex)
    if(!IsValid(ent) || ent:GetClass() ~= "zrush_machinecrate" || ent:GetOccupiedByUser() ~= ply:SteamID())then return end
    zrush.f.MachineCrateBuilder.DeselectEntity( ent, ply ,zrush.language.VGUI.MachineBuilder["ConnectionLost"])
end)
function zrush.f.MachineCrateBuilder.DeselectEntity( ent, ply ,msg)

    if(IsValid(ent))then
        ent:SetCrateFree()
        zrush.f.Notify( ply, msg, 2 )
    end
end

// The Building action
net.Receive("zrush_MachineCrateBuilder_BuildEntity_net",function(len,ply)
    local entIndex = net.ReadFloat()
    local ent = Entity(entIndex)
    // SECU: vol de caisse d'autrui + double construction dans la meme frame (duplication)
    if(!IsValid(ent) || ent:GetClass() ~= "zrush_machinecrate" || ent.zrush_Built)then return end
    if(ent:GetMachineID() == "nil" || !zrush.f.zrush_FindMachineDataByID(ent:GetMachineID()))then return end
    if(ent:GetOccupiedByUser() ~= ply:SteamID())then return end
    if(!zrush.config.EquipmentSharing && !zrush.f.IsOwner(ply,ent))then return end
    zrush.f.MachineCrateBuilder.BuildEntity( ent, ply )
end)

function zrush.f.MachineCrateBuilder.BuildEntity( buildkit, ply )

    local tr = ply:GetEyeTrace()
    local machineID = buildkit:GetMachineID()
    local validPos, validEnt =  zrush.f.MachineCrateBuilder.ValidPos( tr ,machineID,ply,buildkit)

    if(validPos)then

        if(machineID == "Drill" && ply:zrush_ReturnActiveDrillHoleCount() >= zrush.config.player.MaxActiveDrillHoles)then
            if(IsValid(validEnt))then
                if(validEnt:GetClass() == "zrush_oilspot")then
                    zrush.f.MachineCrateBuilder.DeselectEntity( buildkit, ply ,zrush.language.VGUI.MachineBuilder["ReachedMaxDrillhole"])
                    return
                end
            else
                zrush.f.MachineCrateBuilder.DeselectEntity( buildkit, ply ,zrush.language.VGUI.MachineBuilder["ReachedMaxDrillhole"])
                return
            end
        end

        local machineData = zrush.f.zrush_FindMachineDataByID( machineID )

        buildkit.zrush_Built = true
        local ent = ents.Create(machineData.class)

        if(machineID == "Drill" && zrush.config.Drill_Mode == 0)then
            if(IsValid(validEnt))then
                ang = ent:GetAngles()
                ent:SetAngles( ang )
                ent:SetPos(ent:GetPos())
            else
                ang = tr.HitNormal:Angle()
                ang:RotateAroundAxis(ang:Right(),-90)
                ang:RotateAroundAxis(ang:Up(),90)
                ent:SetAngles( ang )
                ent:SetPos( validPos )
            end
        elseif(machineID == "Refinery")then
            ang = Angle(0,(ply:EyeAngles().y+-90),0)
            ent:SetAngles( ang )
            ent:SetPos( validPos )
        else
            ang = ent:GetAngles()
            ent:SetAngles( ang )
            ent:SetPos(ent:GetPos())
        end

        ent:Spawn()
        ent:Activate()

        zrush_CreateEffectTable(nil,"zrush_sfx_build",buildkit,buildkit:GetAngles(),buildkit:GetPos())
        zrush_CreateEffectTable(nil,"zrush_sfx_drill_loadpipe",buildkit,buildkit:GetAngles(),buildkit:GetPos())

        zrush.f.SetOwnerID(ent, ply)

        //Add function that adds modules too the machine
        if(buildkit.InstalledModules)then
            for k, v in pairs(buildkit.InstalledModules) do
                local freeSocket = zrush.f.zrush_SearchFreeSocket( ent )
                if(freeSocket)then
                    zrush.f.zrush_AddModule( v, ent, freeSocket )
                end
            end
        end

        buildkit:Remove()

        if(machineID == "Drill")then

            timer.Simple(0.1,function()

                if(IsValid(ent))then

                    if(IsValid(validEnt) && validEnt:GetClass() == "zrush_oilspot")then

                        ent:DrillHole_SnapSetup(validEnt)
                    elseif(IsValid(validEnt) && validEnt:GetClass() == "zrush_drillhole")then

                        ent:SnapTower(ply,validEnt)
                    elseif(zrush.config.Drill_Mode == 0)then

                        ent:DrillHole_TraceSetup()
                    end
                end
            end)
        elseif(machineID == "Burner")then

            timer.Simple(0.1,function()

                if(IsValid(ent) && IsValid(validEnt))then

                    ent:attachBurner(validEnt)
                end
            end)
        elseif(machineID == "Pump")then

            timer.Simple(0.1,function()

                if(IsValid(ent) && IsValid(validEnt))then

                    ent:PlacePump(validEnt)
                end
            end)
        elseif(machineID == "Refinery")then

            timer.Simple(0.1,function()

                if(IsValid(ent))then

                    ent:Place()
                end
            end)
        end
    else

        buildkit:SetCrateFree()
    end
end

