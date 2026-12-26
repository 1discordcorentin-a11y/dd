-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/advanced_config/cl_config/cl_config.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

// [Context menu de droite]
Improved_Admin_System.ContextMenu_TblFunc = {
    {
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_dropmoney"), Icon = "icon16/money_delete.png", Complement = false,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_givemoney"), Icon = "icon16/money_add.png", Complement = true,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_ticket"), Icon = "icon16/shield.png", Func = function()
                LocalPlayer():ConCommand(Improved_Admin_System.CommandsName("Ticket_Cmd"))
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_dropweap"), Icon = "icon16/monitor.png", Func = function()
                LocalPlayer():ConCommand("say /drop")
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_stopsound"),  Icon = "icon16/music.png", Func = function()
                chat.AddText(Color(255, 0, 0), "[", "Admin System", "] : ", color_white, Improved_Admin_System:ReturnLang("contextmenu_textstopsound"))
                LocalPlayer():ConCommand("stopsound")
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_changeview"), Icon = "icon16/webcam.png", Func = function()
                LocalPlayer():ConCommand(Improved_Admin_System.ContextMenuThirdPerson)
            end
        },
        {
            Name = "Donner licence", Icon = "icon16/vcard.png", CallbackFunc = function() return (LocalPlayer().isMayor and LocalPlayer():isMayor()) end, Func = function()
                LocalPlayer():ConCommand("say /givelicense")
            end,
        },
        {
            Name = "Vendre mes portes", Icon = "icon16/door_open.png", Func = function()
                LocalPlayer():ConCommand("say /sellalldoors")
            end
        },

        Name = "Joueur Action", // button name
        Group = false,  // false : All players can access this category
    },

    { 
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_adminmod"), Icon = "icon16/eye.png", Func = function()
                local ipr_LocalPlayer = LocalPlayer()
                if ipr_LocalPlayer:AdminStatus() then
                    ipr_LocalPlayer:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("contextmenu_adminmodeon"))
                    return
                end

                net.Start("admin_sys:statecontroller")
                net.SendToServer()
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_rpmod"), Icon = "icon16/house.png", Func = function()
                local ipr_LocalPlayer = LocalPlayer()
                if not ipr_LocalPlayer:AdminStatus() then
                    ipr_LocalPlayer:PrintMessage( HUD_PRINTTALK, Improved_Admin_System:ReturnLang("contextmenu_adminmodeoff") )
                    return
                end

                net.Start("admin_sys:statecontroller")
                net.SendToServer()
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_log"), Icon = "icon16/page_white_code.png", Func = function()
                LocalPlayer():ConCommand("say " ..Improved_Admin_System.CommandLogs)
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_warn"), Icon = "icon16/bell.png", Func = function()
                LocalPlayer():ConCommand("say " ..Improved_Admin_System.CommandWarn)
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_refund"), Icon = "icon16/money.png", Func = function()
                LocalPlayer():ConCommand(Improved_Admin_System.CommandsName("Remb_Cmd"))
            end
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextmenu_cmdgeneral"), Icon = "icon16/chart_organisation.png", Func = function()
                LocalPlayer():ConCommand(Improved_Admin_System.CommandsName("Cmd_General"))
            end
        },
        {
            Name = "Me démenotter", Icon = "icon16/cut_red.png", Func = function()
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(10, 4)
                net.WriteUInt(0, 1)

                local ipr_Target = LocalPlayer()
                net.WriteEntity(ipr_Target)

                net.SendToServer()
            end
        },

        Name = "Admin Action",
        Group = Improved_Admin_System.GeneralPermission,  // Only admins (table)
    },

    Name_Menu = "Action rapide",
}

// [Ticket]
Improved_Admin_System.TicketButton = {
    {
        Name = Improved_Admin_System:ReturnLang("ticket_teleporto"), Func = function(ply)
            local ipr_DermaMenu = DermaMenu()

            local ipr_TeleportTo = ipr_DermaMenu:AddOption("Téléporter vers le joueur", function()
                if not IsValid(ply) then
                    return
                end

                net.Start("admin_sys:teleportreset")
                net.WriteUInt(3, 4)
                net.WriteEntity(ply)
                net.SendToServer()
            end)
            ipr_TeleportTo:SetIcon("icon16/group.png")

            local ipr_Sub, ipr_SubParent = ipr_DermaMenu:AddSubMenu("Téléporter vers le(s) véhicule(s) du joueur")
            ipr_SubParent:SetIcon("icon16/car.png")

            local ipr_VehicleClass = ents.FindByClass("prop_vehicle_jeep")
            local ipr_VehicleValid = false
            local ipr_Pos = LocalPlayer():GetPos()

            for i = 1, #ipr_VehicleClass do
                local ipr_Vehicle = ipr_VehicleClass[i]
                if not IsValid(ipr_Vehicle) then
                    continue
                end
                local ipr_CPPIGetOwner = ipr_Vehicle.CPPIGetOwner and ipr_Vehicle:CPPIGetOwner()
                if not ipr_CPPIGetOwner then
                    continue
                end
                local ipr_VehicleList = list.Get("Vehicles")[ipr_Vehicle:GetVehicleClass()]
                if (type(ipr_VehicleList) ~= "table") then
                    continue
                end
                if not ipr_VehicleValid then
                    ipr_VehicleValid = true
                end

                local ipr_VehiclePos = math.Round(ipr_Pos:Distance(ipr_Vehicle:GetPos()))
                local ipr_SearchVehicle = ipr_Sub:AddOption("Nom du véhicule : " ..ipr_VehicleList.Name.. "- Distance : " ..ipr_VehiclePos.. "m", function()
                    if not IsValid(ipr_Vehicle) then
                        return
                    end

                    net.Start("admin_sys:teleportreset")
                    net.WriteUInt(3, 4)
                    net.WriteEntity(ipr_Vehicle)
                    net.SendToServer()
                end)
                ipr_SearchVehicle:SetIcon("icon16/arrow_right.png")
            end
            if not ipr_VehicleValid then
                local ipr_NoneVehicle = ipr_Sub:AddOption("Aucun véhicule")
                ipr_NoneVehicle:SetIcon("icon16/delete.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end},

    {
        Name = Improved_Admin_System:ReturnLang("ticket_ret"), Func = function(ply)
            net.Start("admin_sys:teleportreset")
            net.WriteUInt(1, 4)
            net.WriteEntity(ply)
            net.SendToServer()
        end
    },
    {
        Name = Improved_Admin_System:ReturnLang("ticket_notif"), Func = function(ply)
            local ipr_DermaMenu = DermaMenu()

            for i = 1, #Improved_Admin_System.ManageNotification do
                local ipr_CNotification = Improved_Admin_System.ManageNotification[i].Name_Notification

                local ipr_Notification = ipr_DermaMenu:AddOption(ipr_CNotification, function()
                    if not IsValid(ply)  then
                        return
                    end

                    net.Start("admin_sys:notification")
                    net.WriteEntity(ply)
                    net.WriteUInt(i, 8)
                    net.SendToServer()
                end)
                ipr_Notification:SetIcon("icon16/shape_align_bottom.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end
    },
    {
        Name = Improved_Admin_System:ReturnLang("ticket_tpzone"), Func = function(ply)
            net.Start("admin_sys:teleportzone")
            net.WriteUInt(1, 1)
            net.WriteEntity(ply)
            net.SendToServer()
        end
    },
    {
        Name = Improved_Admin_System:ReturnLang("ticket_tpatrj"), Func = function(ply)
            local ipr_DermaMenu = DermaMenu()

            local ipr_Players = player.GetAll()
            table.RemoveByValue(ipr_Players, ply)
            table.RemoveByValue(ipr_Players, LocalPlayer())

            local ipr_Length = #ipr_Players
            if (ipr_Length <= 0) then
                LocalPlayer():PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_teleportnotif"))
            end

            local ipr_Sort = function(x, z)
                return x:Nick() > z:Nick()
            end
            table.sort(ipr_Players, ipr_Sort)

            local ipr_TeleportValid = false
            for i = 1, ipr_Length do
                local ipr_Player = ipr_Players[i]
                if not IsValid(ipr_Player) then
                    continue
                end

                local ipr_Nick = ipr_Player:Nick()
                local ipr_Teleport = ipr_DermaMenu:AddOption(ipr_Nick, function()
                    if not IsValid(ipr_Player) then
                        return
                    end

                    net.Start("admin_sys:teleportzone")
                    net.WriteUInt(0, 1)
                    net.WriteEntity(ipr_Player)
                    net.SendToServer()

                    ipr_DermaMenu:Remove()
                end)
                ipr_Teleport:SetIcon("icon16/bullet_add.png")
                ipr_TeleportValid = true
            end
            if not ipr_TeleportValid then
                local ipr_Teleport_ = ipr_DermaMenu:AddOption("Aucun joueur à téléporter !")
                ipr_Teleport_:SetIcon("icon16/delete.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end
    },
    {
        Name = Improved_Admin_System:ReturnLang("ticket_respawn"), Func = function(ply)
            local ipr_DermaMenu = DermaMenu()

            local ipr_Players = player.GetAll()
            table.RemoveByValue(ipr_Players, ply)
            table.RemoveByValue(ipr_Players, LocalPlayer())

            local ipr_Length = #ipr_Players
            if (ipr_Length <= 0) then
                LocalPlayer():PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_teleportnotif"))
            end

            local ipr_Sort = function(x, z)
                return x:Nick() > z:Nick()
            end
            table.sort(ipr_Players, ipr_Sort)

            local ipr_RespawnValid = false
            for i = 1, ipr_Length do
                local ipr_Player = ipr_Players[i]
                if not IsValid(ipr_Player) then
                    continue
                end
                if ipr_Player:Alive() then
                    continue
                end

                local ipr_Nick = ipr_Player:Nick()
                local ipr_Respawn = ipr_DermaMenu:AddOption(ipr_Nick, function()
                    if not IsValid(ipr_Player) then
                        return
                    end

                    net.Start("admin_sys:actionhandler")
                    net.WriteUInt(5, 4)
                    net.WriteUInt(0, 1)
                    net.WriteEntity(ipr_Player)
                    net.SendToServer()

                    ipr_DermaMenu:Remove()
                end)
                ipr_RespawnValid = true
                ipr_Respawn:SetIcon("icon16/user.png")
            end
            if not ipr_RespawnValid then
                local ipr_NoneRespawn = ipr_DermaMenu:AddOption("Aucun joueur mort !")
                ipr_NoneRespawn:SetIcon("icon16/delete.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end
    },
    {
        Name = Improved_Admin_System:ReturnLang("ticket_spec"), Func = function(ply)
            net.Start("FSpectateTarget")
            net.WriteEntity(ply)
            net.SendToServer()
        end
    },
    {
        Name = Improved_Admin_System:ReturnLang("ticket_copy"), Func = function(ply)
            local ipr_DermaMenu = DermaMenu()

            local ipr_CopySteam = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_copysteam"), function()
                if not IsValid(ply) then
                    return
                end

                local ipr_SteamID = ply:SteamID()
                SetClipboardText(ipr_SteamID)

                LocalPlayer():PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copysteam_t"))
            end)
            ipr_CopySteam:SetIcon("icon16/book_key.png")

            local ipr_CopyNick = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_copynom"), function()
                if not IsValid(ply) then
                    return
                end

                local ipr_Nick = ply:Nick()
                SetClipboardText(ipr_Nick)

                LocalPlayer():PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copynom_t"))
            end)
            ipr_CopyNick:SetIcon("icon16/book_key.png")

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end
    }
}

// [Context menu Action]
Improved_Admin_System.ContextAction = {
    Player = {
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_adminzone"),
            Pos = "gauche",

            Func = function(ply)
                local ipr_LocalPlayer = LocalPlayer()
                if not ipr_LocalPlayer:AdminStatus() then
                    return ipr_LocalPlayer:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("contextaction_adminmod") ..Improved_Admin_System.CommandsName("Mode_Cmd"))
                end

                net.Start("admin_sys:teleportzone")
                net.WriteUInt(1, 1)
                net.WriteEntity(ply)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return ply:Alive()
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_strip"),
            Pos = "gauche",

            Func = function(ply)
                local ipr_Length = #ply:GetWeapons()
                if (ipr_Length <= 0) then
                    return
                end

                net.Start("admin_sys:actionhandler")
                net.WriteUInt(3, 4)
                net.WriteUInt(0, 1)
                net.WriteEntity(ply)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return ply:Alive()
            end,
            CallbackName = function(ply)
                return (#ply:GetWeapons() <= 0) and "No weapons" or Improved_Admin_System:ReturnLang("contextaction_strip")
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_freeze"),
            Pos = "gauche",

            Func = function(ply)
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(1, 4)
                net.WriteUInt(0, 1)
                net.WriteEntity(ply)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return ply:Alive()
            end,
            CallbackName = function(ply)
                return (ply:GetCollisionGroup() == COLLISION_GROUP_PLAYER) and Improved_Admin_System:ReturnLang("contextaction_freeze") or Improved_Admin_System:ReturnLang("contextaction_unfreeze")
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_fullhealth"),
            Pos = "gauche",

            Func = function(ply)
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(2, 4)
                net.WriteUInt(0, 1)
                net.WriteEntity(ply)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return ply:Alive()
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_fullarmor"),
            Pos = "gauche",

            Func = function(ply)
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(4, 4)
                net.WriteUInt(0, 1)
                net.WriteEntity(ply)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return ply:Alive()
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_mute"),
            Pos = "gauche",

            Func = function(ply)
                local ipr_Mute = not ply:IsMuted()
                ply:SetMuted(ipr_Mute)
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return ply:IsMuted() and Improved_Admin_System:ReturnLang("contextaction_unmute") or Improved_Admin_System:ReturnLang("contextaction_mute")
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_retpos"),
            Pos = "gauche",

            Func = function(ply)
                net.Start("admin_sys:teleportreset")
                net.WriteUInt(1, 4)
                net.WriteEntity(ply)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return ply:Alive()
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_uncuff"),
            Pos = "droite",

            Func = function(ply)
                if (RHandcuffsConfig) then
                    LocalPlayer():ConCommand("rhc_cuffplayer " ..ply:Nick())
                end

                if (Realistic_Police) then
                    net.Start("admin_sys:actionhandler")
                    net.WriteUInt(10, 4)
                    net.WriteUInt(0, 1)
                    net.WriteEntity(ply)
                    net.SendToServer()
                end

                if (RKidnapConfig) then
                    if ply:GetNWBool("rks_restrained") then
                        net.Start("rks_unrestrain")
                        net.WriteEntity(ply)
                        net.SendToServer()
                    else
                        LocalPlayer():PrintMessage(HUD_PRINTTALK, "Le joueur n'a pas de serflex, ou est trop loin de votre position !")
                    end
                end
            end,
            CallbackFunc = function(ply)
                return ply:Alive() and (RHandcuffsConfig) and ply:GetNWBool("rhc_cuffed") or (RKidnapConfig and ply:GetNWBool("rks_unrestrain")) or (Realistic_Police)
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_copysteam"),
            Pos = "droite",

            Func = function(ply)
                local ipr_SteamID = ply:SteamID()
                SetClipboardText(ipr_SteamID)

                LocalPlayer():PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copysteam_t").. " " ..ipr_SteamID)
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = "General",
            Pos = "droite",

            Func = function(ply)
                LocalPlayer():ConCommand(Improved_Admin_System.CommandsName("Cmd_General"))
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = "Warn",
            Pos = "droite",

            Func = function(ply)
                LocalPlayer():ConCommand("say " ..Improved_Admin_System.CommandWarn)
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = "Logs",
            Pos = "droite",

            Func = function(ply)
                LocalPlayer():ConCommand("say " ..Improved_Admin_System.CommandLogs)
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_refund"),
            Pos = "droite",

            Func = function(ply)
                LocalPlayer():ConCommand(Improved_Admin_System.CommandsName("Remb_Cmd"))
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = "Respawn",
            Pos = "gauche",

            Func = function(ply)
                local ipr_LocalPlayer = LocalPlayer()
                if not ipr_LocalPlayer:AdminStatus() then
                    return ipr_LocalPlayer:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("contextaction_adminmod") ..Improved_Admin_System.CommandsName("Mode_Cmd"))
                end

                net.Start("admin_sys:actionhandler")
                net.WriteUInt(5, 4)
                net.WriteUInt(0, 1)
                net.WriteEntity(ply)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return not ply:Alive()
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = "Teleport",
            Pos = "droite",

            Func = function(ply)
            local ipr_DermaMenu = DermaMenu()

            ipr_DermaMenu:AddSpacer()
            
            local ipr_Sub, ipr_SubParent = ipr_DermaMenu:AddSubMenu("Téléporter vers le(s) véhicule(s)")
            ipr_SubParent:SetIcon("icon16/car.png")

            local ipr_VehicleClass = ents.FindByClass("prop_vehicle_jeep")
            local ipr_Pos = LocalPlayer():GetPos()

            local ipr_VehicleValid = false
            for i = 1, #ipr_VehicleClass do
                local ipr_Vehicle = ipr_VehicleClass[i]
                if not IsValid(ipr_Vehicle) then
                    continue
                end
                local ipr_CPPIGetOwner = ipr_Vehicle.CPPIGetOwner and ipr_Vehicle:CPPIGetOwner()
                if not ipr_CPPIGetOwner or (ipr_CPPIGetOwner ~= ply) then
                    continue
                end

                local ipr_VehicleList = list.Get("Vehicles")[ipr_Vehicle:GetVehicleClass()]
                if (type(ipr_VehicleList) ~= "table") then
                    continue
                end
                if not ipr_VehicleValid then
                    ipr_VehicleValid = true
                end
                
                local ipr_VehiclePos = math.Round(ipr_Pos:Distance(ipr_Vehicle:GetPos()))
                local ipr_SearchVehicle = ipr_Sub:AddOption(ipr_VehicleList.Name.. "- Distance : " ..ipr_VehiclePos.. "m", function()
                    if not IsValid(ipr_Vehicle) then
                        return
                    end

                    net.Start("admin_sys:teleportreset")
                    net.WriteUInt(3, 4)
                    net.WriteEntity(ipr_Vehicle)
                    net.SendToServer()
                end)
                ipr_SearchVehicle:SetIcon("icon16/arrow_right.png")
            end
            if not ipr_VehicleValid then
                local ipr_NoneVehicle = ipr_Sub:AddOption("Aucun véhicule")
                ipr_NoneVehicle:SetIcon("icon16/delete.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
    },

    Vehicle = {
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_delete"),
            Pos = "gauche",

            Func = function(veh)
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(9, 4)
                net.WriteUInt(1, 1)
                net.WriteEntity(veh)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = "Forced Lock Vehicle",
            Pos = "droite",

            Func = function(veh)
            local ipr_Derma = DermaMenu()
            local ipr_Nw = Improved_Admin_System:ReturnTargetNw(veh, "VehLocked") 
            local ipr_Str = (ipr_Nw) and "Deverrouillage" or "Verrouillage"

            local ipr_ForcedLocked = ipr_Derma:AddOption(ipr_Str.. " du véhicule", function()
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(11, 4)
                net.WriteUInt(1, 1)
                net.WriteEntity(veh)
                net.SendToServer()
            end)
            ipr_ForcedLocked:SetIcon(ipr_Nw and "icon16/car_add.png" or "icon16/car_delete.png")
            ipr_Derma:AddSpacer()

            if not ipr_Nw then
               local ipr_ForcedLockedEject = ipr_Derma:AddOption(ipr_Str.. " + Ejecter tout les joueurs" , function()
                   net.Start("admin_sys:actionhandler")
                   net.WriteUInt(12, 4)
                   net.WriteUInt(1, 1)
                   net.WriteEntity(veh)
                   net.SendToServer()
               end)
               ipr_ForcedLockedEject:SetIcon("icon16/car_delete.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
            ipr_Derma:Open()
            end,
            CallbackFunc = function(veh)
                return true
            end,
            CallbackName = function(veh)
                return Improved_Admin_System:ReturnTargetNw(veh, "VehLocked") and "Force UnLock" or "Force Lock"
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_fuelmax"),
            Pos = "droite",

            Func = function(veh)
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(7, 4)
                net.WriteUInt(1, 1)
                net.WriteEntity(veh)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return SVMOD or VC
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = Improved_Admin_System:ReturnLang("contextaction_repair"),
            Pos = "droite",

            Func = function(veh)
                net.Start("admin_sys:actionhandler")
                net.WriteUInt(6, 4)
                net.WriteUInt(1, 1)
                net.WriteEntity(veh)
                net.SendToServer()
            end,
            CallbackFunc = function(ply)
                return SVMOD or VC
            end,
            CallbackName = function(ply)
                return false
            end,
        },
        {
            Name = "Ejecter",
            Pos = "droite",

            Func = function(veh)
            local ipr_Derma = DermaMenu()

            local ipr_Driver = veh:GetDriver()
            local ipr_DriverValid = IsValid(ipr_Driver)
            local ipr_CountPlayers = ipr_DriverValid and 1 or 0

            if (ipr_DriverValid) then
                local ipr_EjectDriver = ipr_Derma:AddOption("Ejecter " ..ipr_Driver:Nick().. " (Conducteur)", function()
                    net.Start("admin_sys:actionhandler")
                    net.WriteUInt(8, 4)
                    net.WriteUInt(0, 1)
                    net.WriteEntity(ipr_Driver)
                    net.SendToServer()
                end)

                ipr_EjectDriver:SetIcon("icon16/user.png")
                ipr_Derma:AddSpacer()
            end

            local ipr_PlayerSit = veh:GetChildren()
            local ipr_Length = #ipr_PlayerSit
            for i = 1, ipr_Length do
                local ipr_Sit = ipr_PlayerSit[i]
                if (ipr_Sit:GetClass() ~= "prop_vehicle_prisoner_pod") then
                    continue 
                end
                local ipr_Passenger = ipr_Sit:GetPassenger(0)
                if not IsValid(ipr_Passenger) then
                    continue 
                end
                if not ipr_Passenger:IsPlayer() then
                    continue
                end

                local ipr_EjectPassenger = ipr_Derma:AddOption("Ejecter " ..ipr_Passenger:Nick().. " (Passager " ..i.. ")", function()
                    net.Start("admin_sys:actionhandler")
                    net.WriteUInt(8, 4)
                    net.WriteUInt(0, 1)
                    net.WriteEntity(ipr_Passenger)
                    net.SendToServer()
                end)

                ipr_EjectPassenger:SetIcon("icon16/user_orange.png")
            end

            ipr_CountPlayers = ipr_CountPlayers + ipr_Length
            if (ipr_CountPlayers <= 0) then
                local ipr_NoPassenger = ipr_Derma:AddOption("Aucun joueur dans le véhicule !")
                ipr_NoPassenger:SetIcon("icon16/car.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
            ipr_Derma:Open()
            end,
            CallbackFunc = function(ply)
                return true
            end,
            CallbackName = function(ply)
                return false
            end,
        },
    },
}

do
    local ipr_OverrideFunc = {
        [Improved_Admin_System.TicketButton] = function(ent)
            if IsValid(ent) then
                return true
            end

            LocalPlayer():PrintMessage(HUD_PRINTTALK, "le joueur à deconnecté")
        end,
        [Improved_Admin_System.ContextAction] = function(ent)
            if IsValid(ent) then
                return true
            end
        end,
    }

    for k, v in pairs(ipr_OverrideFunc) do
        for i = 1, #k do
            local ipr_Func = k[i].Func

            k[i].Func = function(ent)
                local ipr_Pass = v(ent)
                if not ipr_Pass then
                    return
                end

                ipr_Func(ent)
            end
        end
    end
end

local function ipr_ScreenSizeChanged()
    // HUD
    Improved_Admin_System.PosHud = {
        {"❘",
            w = {
                ["droite"] = Improved_Admin_System:ScreenWide() - 100,
                ["gauche"] = 125,
                ["milieu"] = Improved_Admin_System:ScreenWide() / 2,
            },
            h = {
                ["bas"] = Improved_Admin_System:ScreenHeight() - 50,
                ["milieu"] = Improved_Admin_System:ScreenHeight() / 2 - 35,
                ["haut"] = 10,
            },
        },
        {"Cloak",
            w = {
                ["droite"] = Improved_Admin_System:ScreenWide() - 170,
                ["gauche"] = 55,
                ["milieu"] = Improved_Admin_System:ScreenWide() / 2 - 75,
            },
            h = {
                ["bas"] = Improved_Admin_System:ScreenHeight() - 28,
                ["milieu"] = Improved_Admin_System:ScreenHeight() / 2 - 35,
                ["haut"] = 35,
            },
        },
        {"Godmod",
            w = {
                ["droite"] = Improved_Admin_System:ScreenWide() - 100,
                ["gauche"] = 120,
                ["milieu"] = Improved_Admin_System:ScreenWide() / 2,
            },
            h = {
                ["bas"] = Improved_Admin_System:ScreenHeight() - 28,
                ["milieu"] = Improved_Admin_System:ScreenHeight() / 2,
                ["haut"] = 35,
            },
        },
        {"Noclip",
            w = {
                ["droite"] = Improved_Admin_System:ScreenWide() - 35,
                ["gauche"] = 185,
                ["milieu"] = Improved_Admin_System:ScreenWide() / 2 + 70,
            },
            h = {
                ["bas"] = Improved_Admin_System:ScreenHeight() - 28,
                ["milieu"] = Improved_Admin_System:ScreenHeight() / 2,
                ["haut"] = 35,
            },
        },
        {"Mode streamer activé",
            w = {
                ["droite"] = 100,
                ["gauche"] = 115,
                ["milieu"] = Improved_Admin_System:ScreenWide() / 2 - 10,
            },
            h = {
                ["bas"] = Improved_Admin_System:ScreenHeight() - 15,
                ["milieu"] = Improved_Admin_System:ScreenHeight() / 2 + 15,
                ["haut"] = 55,
            },
        },
    }

    // Ticket
    Improved_Admin_System.PosTicket = {
        ["ticket"] = {
            w = {
                ["droite"] = Improved_Admin_System:ScreenWide() - 305,
                ["gauche"] = 10,
            },
            h = {
                ["haut"] = 115,
                ["milieu"] = Improved_Admin_System:ScreenHeight() / 2,
            },
        },
    }
end

hook.Add("OnScreenSizeChanged", "Improved_Admin_System:OnScreen", ipr_ScreenSizeChanged)
ipr_ScreenSizeChanged()

// [Commandes générales (vous pouvez générer une quantité illimitée de buttons)]
// Important : lire ci-dessous si vous souhaitez créer vos propres buttons.
// Improved_Admin_System:AddCmdBut(13, "Custom", "say !admin", "icon16/shield.png") --- Exemple d'un button.
// Typo à respecter : (1 --> Ordre de positionnement, "Custom" --> Nom du button, "say !admin" --> Commande à executer, "icon16/shield.png" --> Icon)
// Si votre commande n'est pas une commande console mais seulement disponible via le chat, ajouter say devant votre commande.
// WIP : Cette fonctionnalité sera disponible dans une prochaine mise à jour :).
timer.Simple(1, function()
    Improved_Admin_System:ClearCmdBut()

    Improved_Admin_System:AddCmdBut("Zone Admin", Improved_Admin_System.CommandsName("ZoneAdmin_Cmd"), "icon16/shield.png")
    Improved_Admin_System:AddCmdBut("Stats Admin", Improved_Admin_System.CommandsName("Stats_Cmd"), "icon16/chart_pie.png")
    Improved_Admin_System:AddCmdBut("Remboursement", Improved_Admin_System.CommandsName("Remb_Cmd"), "icon16/money.png")
    Improved_Admin_System:AddCmdBut("Chat Admin", "say " ..Improved_Admin_System.CommandsName("Chat_Cmd"), "icon16/comments.png")
    Improved_Admin_System:AddCmdBut("Admin Config", "say " ..Improved_Admin_System.CommandsName("ModeAdmin_Chx"), "icon16/cog.png")
    Improved_Admin_System:AddCmdBut("Admin Service", "say " ..Improved_Admin_System.CommandsName("Service_Cmd"), "icon16/user.png")
    Improved_Admin_System:AddCmdBut("Créer un ticket", Improved_Admin_System.CommandsName("Ticket_Cmd"), "icon16/email_edit.png")
    
    Improved_Admin_System:AddCmdBut("Map optimiser", (Improved_System_Map_Optimiser) and "say !ipr_opti_map" or "none", "icon16/chart_bar_link.png")
    Improved_Admin_System:AddCmdBut("Warn", "say " ..Improved_Admin_System.CommandWarn, "icon16/bell.png")
    Improved_Admin_System:AddCmdBut("Logs", "say " ..Improved_Admin_System.CommandLogs, "icon16/page_white_code.png")
    Improved_Admin_System:AddCmdBut((ulx) and "Ulx" or "Sam", "say !menu", "icon16/application_osx_terminal.png")
end) 
