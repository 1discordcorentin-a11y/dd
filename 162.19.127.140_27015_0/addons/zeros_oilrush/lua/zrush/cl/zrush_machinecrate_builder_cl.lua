-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/cl/zrush_machinecrate_builder_cl.lua
if(!CLIENT)then return end

// This tells the client what entity got selected
net.Receive("zrush_MachineCrateBuilder_SelectEntity_net",function(len,ply)
    local entIndex = net.ReadFloat()
    LocalPlayer().zrush_MachineCrateBuilder_SelectedEntityIndex = entIndex
end)

local Action_build = Material("materials/zerochain/zrush/ui/zrush_dissamble_icon.png", "smooth")
local Action_cancel = Material("materials/zerochain/zrush/ui/zrush_cancel_icon.png", "smooth")

// This handels the build ui
hook.Add("PostDrawHUD", "ZRUSH.PostDrawHUD.CL.MachineCrateBuilder", function()
    local entIndex = LocalPlayer().zrush_MachineCrateBuilder_SelectedEntityIndex
    if(entIndex)then
        local ent = Entity(entIndex)
        if(IsValid(ent))then
            local AcceptKey = language.GetPhrase( input.GetKeyName( zrush.config.MachineBuilder.AcceptKey ) )
            local CancelKey = language.GetPhrase( input.GetKeyName( zrush.config.MachineBuilder.CancelKey ) )

            draw.WordBox( 4,  ScrW()/2.5, ScrH()/1.5, tostring(AcceptKey)..zrush.language.VGUI.MachineBuilder["BuildEntity"], "zrush_swep_font01", Color(55, 55, 55, 185 ), Color(255, 255, 255, 255 ) )
            surface.SetDrawColor( Color(125,255,125) )
    		surface.SetMaterial( Action_build )
    		surface.DrawTexturedRect( ScrW()/2.85, ScrH()/1.535, 90, 90 )

            draw.WordBox( 4,  ScrW()/2.5, ScrH()/1.375, tostring(CancelKey)..zrush.language.VGUI.MachineBuilder["Cancel"], "zrush_swep_font01", Color(55, 55, 55, 185 ), Color(255, 255, 255, 255 ) )
            surface.SetDrawColor( Color(255,125,125) )
    		surface.SetMaterial( Action_cancel )
    		surface.DrawTexturedRect( ScrW()/2.825, ScrH()/1.395, 80, 80 )

        end
    end
end)

local sModel
local function BuildAction_net(entIndex)

    net.Start("zrush_MachineCrate_Close_net")
    net.WriteFloat(entIndex)
    net.SendToServer()

    net.Start("zrush_MachineCrateBuilder_BuildEntity_net")
    net.WriteFloat(entIndex)
    net.SendToServer()

    LocalPlayer().zrush_MachineCrateBuilder_SelectedEntityIndex = nil

    if IsValid(sModel) then sModel:Remove() end

    zrush.f.debug("Building Action")
end

local function CancelAction_net(entIndex)
    net.Start("zrush_MachineCrate_Close_net")
    net.WriteFloat(entIndex)
    net.SendToServer()

    net.Start("zrush_MachineCrateBuilder_DeselectEntity_net")
    net.WriteFloat(entIndex)
    net.SendToServer()

    if IsValid(sModel) then sModel:Remove() end

    LocalPlayer().zrush_MachineCrateBuilder_SelectedEntityIndex = nil
    LocalPlayer():EmitSound("zrush_sfx_deconnect")
    zrush.f.debug("Building Canceled")
end

// Handels the model hologram logic
hook.Add("Think", "ZRUSH.Think.CL.MachineCrateBuilder", function()

    local entIndex = LocalPlayer().zrush_MachineCrateBuilder_SelectedEntityIndex

    if(entIndex)then

        local ent = Entity(entIndex)
        if(IsValid(ent))then

            // Do we want do abbord the action?
            if( input.IsButtonDown(  zrush.config.MachineBuilder.AcceptKey ) )then
                BuildAction_net(entIndex)
            end

            // Do we want do cancel the action?
            if( input.IsButtonDown( zrush.config.MachineBuilder.CancelKey ) || !LocalPlayer():Alive())then
                CancelAction_net(entIndex)
            end

            local sEntMachineID = ent:GetMachineID()

            local tr = LocalPlayer():GetEyeTrace()
            local trEnt, trHit = tr.Entity, tr.HitPos

            local validPos, validEnt = zrush.f.MachineCrateBuilder.ValidPos( tr , sEntMachineID,LocalPlayer(),ent)

            if (trHit:Distance(LocalPlayer():GetPos()) < 300 && trHit:Distance(ent:GetPos()) < 300) then

                if !IsValid(sModel) then
                    local machineData = zrush.f.zrush_FindMachineDataByID( sEntMachineID )

                    sModel = ClientsideModel( machineData.Model ,RENDERMODE_TRANSALPHA )
                    sModel:SetPos( trHit )
                    sModel:SetAngles( Angle(0,(LocalPlayer():EyeAngles().y+-90),0) )
                    sModel:Spawn()

                    if(sEntMachineID == "Pump")then
                        sModel:SetBodygroup(0,1)
                        sModel:SetBodygroup(1,1)
                        sModel:SetBodygroup(3,1)
                        sModel:SetBodygroup(5,1)
                        sModel:SetBodygroup(2,1)
                        sModel:SetBodygroup(4,1)
                    end

                    sModel:SetColor( (validPos && Color( 0, 255, 0, 230 ) || Color( 255, 0, 0, 230 )) )
                    sModel:SetRenderMode( RENDERMODE_TRANSALPHA )

                    sModel:SetNoDraw(false) -- Bypass the nodraw function when an entity is spawned
                else
                    sModel:SetColor( (validPos && Color( 0, 255, 0, 230 ) || Color( 255, 0, 0, 230 )) )
                    if(validPos)then
                        local ang = trEnt:GetAngles()

                        if(sEntMachineID == "Drill" && zrush.config.Drill_Mode == 0)then
                            if(IsValid(validEnt))then
                                ang = trEnt:GetAngles()
                                sModel:SetAngles( ang )
                                sModel:SetPos(validEnt:GetPos())
                            else
                                ang = tr.HitNormal:Angle()
                                ang:RotateAroundAxis(ang:Right(),-90)
                                ang:RotateAroundAxis(ang:Up(),90)
                                sModel:SetAngles( ang )
                                sModel:SetPos( validPos )
                            end
                        elseif(sEntMachineID == "Refinery")then
                            ang = Angle(0,(LocalPlayer():EyeAngles().y+-90),0)
                            sModel:SetAngles( ang )
                            sModel:SetPos( validPos )
                        else
                            ang = trEnt:GetAngles()
                            sModel:SetAngles( ang )
                            sModel:SetPos(validEnt:GetPos())
                        end

                    else
                        if ( trHit ) then

                            if (sEntMachineID == "Drill" && zrush.config.Drill_Mode == 0) then
                                local ang = tr.HitNormal:Angle()
                                ang:RotateAroundAxis(ang:Right(),-90)
                                sModel:SetAngles( ang )
                            else
                                sModel:SetAngles( Angle(0,(LocalPlayer():EyeAngles().y+-90),0) )
                            end
                            sModel:SetPos(trHit)
                        end
                    end
                end
            else
                CancelAction_net(entIndex)
            end
        end
    end
end)


hook.Add( "HUDPaint", "ZRUSH.Think.CL.ConnectionRender", function()

    local entIndex = LocalPlayer().zrush_MachineCrateBuilder_SelectedEntityIndex
    if(entIndex)then

        local ent = Entity(entIndex)
        if(IsValid(ent))then

            local tr = LocalPlayer():GetEyeTrace()
            local trEnt, trHit = tr.Entity, tr.HitPos
            local sEntMachineID = ent:GetMachineID()

            local validPos, validEnt = zrush.f.MachineCrateBuilder.ValidPos( tr , sEntMachineID,LocalPlayer(),Entity(LocalPlayer().zrush_MachineCrateBuilder_SelectedEntityIndex))

            local color = Color(255,255,255)
            local endPoint = trHit

            if(validPos)then
                color = Color(0,255,0)

                if(sEntMachineID == "Refinery" || (sEntMachineID == "Drill" && zrush.config.Drill_Mode == 0))then
                    endPoint = validPos
                else
                    endPoint = validEnt:GetPos()
                end

            else
                color = Color(255,0,0)
                endPoint = trHit
            end

            cam.Start3D()
                render.DrawLine( ent:GetPos(), endPoint, color, false )
            cam.End3D()
        end
    end
end )

