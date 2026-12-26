-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/shared/init.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Meta = FindMetaTable("Player")
local ipr_NetworkedVar = {}
ipr_NetworkedVar["Player"] = {}
ipr_NetworkedVar["Object"] = {}

function Improved_Admin_System:ReturnNw()
    return ipr_NetworkedVar
end

function Improved_Admin_System:ReturnTargetNw(ent, var, tbl)
    local ipr_Type = ent:IsPlayer() and "Player" or "Object"
    local ipr_Nw = ipr_NetworkedVar[ipr_Type] and ipr_NetworkedVar[ipr_Type][ent]
    if (tbl) then
        return ipr_Nw
    end

    return ipr_Nw and ipr_Nw[var]
end

function ipr_Meta:AdminStatus()
    return Improved_Admin_System:ReturnTargetNw(self, "State")
end

hook.Add("EntityRemoved", "Improved_Admin_System:NWRemovedEntSh", function(ent)
    if ipr_NetworkedVar["Object"][ent] then
        ipr_NetworkedVar["Object"][ent] = nil
    end
end)

if (CLIENT) then
    net.Receive("admin_sys:statecontroller", function()
        local ipr_Bit = (net.ReadBit() == 1)
        local ipr_Type = (net.ReadBit() == 1) and "Player" or "Object"
        local ipr_NwVars = ipr_NetworkedVar[ipr_Type]
        local ipr_LocalPlayer = LocalPlayer()
        local ipr_SearchVars = {
            ["false"] = true,
            ["true"] = true,
        }
        local ipr_Event = {
            ["State"] = true,
        }
        
        if (ipr_Bit) then
            local ipr_Int = net.ReadUInt(8)

            for i = 1, ipr_Int do
                local ipr_Ent = net.ReadEntity()
                if not IsValid(ipr_Ent) then
                    continue
                end
                if not ipr_NwVars[ipr_Ent] then
                    ipr_NwVars[ipr_Ent] = {}
                end

                local ipr_IntState = net.ReadUInt(8)
                for s = 1, ipr_IntState do
                    local ipr_Var = net.ReadString()
                    local ipr_AdminMode = ipr_Event[ipr_Var]
                    local ipr_VArgs = net.ReadString()
                    
                    if (ipr_SearchVars[ipr_VArgs]) then
                        ipr_VArgs = tobool(ipr_VArgs)
                    end
                    if (ipr_AdminMode) and (ipr_LocalPlayer == ipr_Ent) then
                        hook.Run("ipr_AdminStateEvent", ipr_VArgs)
                    end

                    ipr_NwVars[ipr_Ent][ipr_Var] = ipr_VArgs
                end
            end
        else
            local ipr_Target = net.ReadEntity()
            if not IsValid(ipr_Target) then
                return
            end
            
            local ipr_Clear = (net.ReadBit() == 1)
            if (ipr_Clear) then
                if (ipr_NwVars[ipr_Target]) then
                    ipr_NwVars[ipr_Target] = nil
                end
            else
                if not ipr_NwVars[ipr_Target] then
                    ipr_NwVars[ipr_Target] = {}
                end
                local ipr_Var = net.ReadString()
                local ipr_AdminMode = ipr_Event[ipr_Var]
                local ipr_VArgs = net.ReadString()

                if (ipr_SearchVars[ipr_VArgs]) then
                    ipr_VArgs = tobool(ipr_VArgs)
                end
                if (ipr_AdminMode) and (ipr_LocalPlayer == ipr_Target) then
                    hook.Run("ipr_AdminStateEvent", ipr_VArgs)
                end

                ipr_NwVars[ipr_Target][ipr_Var] = ipr_VArgs
            end
        end
    end)

    local ipr_Pressed, ipr_CurPress = false, 0
    hook.Add("PlayerButtonUp", "Improved_Admin_System:PressF3", function(ply, button)
        if not Improved_Admin_System.ForcedF3 then
            return
        end
    
        local ipr_Input = (button == Improved_Admin_System.KeyForcedF3)
        if (ipr_Input) then
            local ipr_CurTime = CurTime()
            
            if (ipr_CurTime > ipr_CurPress) then
                ipr_CurPress = ipr_CurTime + 0.2
                ipr_Pressed = not ipr_Pressed

                gui.EnableScreenClicker(ipr_Pressed)
            end
        end
    end)
    
    local ipr_ScreenWide = ScrW()
    local ipr_ScreenHeight = ScrH()
    
    hook.Add("OnScreenSizeChanged", "Improved_Admin_System:OnScreen", function()
        ipr_ScreenWide, ipr_ScreenHeight = ScrW(), ScrH()
    end)
    
    function Improved_Admin_System:ScreenWide()
        return ipr_ScreenWide
    end
    
    function Improved_Admin_System:ScreenHeight()
        return ipr_ScreenHeight
    end
else
    util.AddNetworkString("admin_sys:zonemanage")
    util.AddNetworkString("admin_sys:vguimanage")
    util.AddNetworkString("admin_sys:pagemanage")

    util.AddNetworkString("admin_sys:LockVehicle")

    util.AddNetworkString("admin_sys:refund")
    util.AddNetworkString("admin_sys:chatadmin")

    util.AddNetworkString("admin_sys:statslog")
    util.AddNetworkString("admin_sys:ratinglog")

    util.AddNetworkString("admin_sys:teleportreset")
    util.AddNetworkString("admin_sys:teleportzone")

    util.AddNetworkString("admin_sys:notification")
    util.AddNetworkString("admin_sys:actionhandler")
    util.AddNetworkString("admin_sys:statecontroller")

    util.AddNetworkString("admin_sys:ticketworkflow")
    util.AddNetworkString("admin_sys:ticketdata")
    util.AddNetworkString("admin_sys:ticketcleanup")
end

timer.Simple(1, function()
    local ipr_ManagePermGrp = Improved_Admin_System.OnlyJob
    local ipr_LevelCheck = {
        [true] = {
            Func = function(admin, ply)
                local ipr_TargeTeam = team.GetName(ply:Team())
                local ipr_AdminTeam = team.GetName(admin:Team())
    
                local ipr_ConfigPermissions = Improved_Admin_System.JobGrp
                local ipr_Permissions = (ipr_ConfigPermissions[ipr_TargeTeam] and ipr_ConfigPermissions[ipr_AdminGrp] and ipr_ConfigPermissions[ipr_AdminTeam].Level < ipr_ConfigPermissions[ipr_TargeTeam].Level)
                if not ipr_Permissions then
                    return true
                end
    
                Improved_Admin_System:Notification(admin, "L'action que vous tentez est impossible car votre groupe " ..string.upper(ipr_AdminTeam).. " est inférieur(level) au groupe "  ..string.upper(ipr_TargeTeam)..  " du joueur " ..ply:Nick())
            end
        },
        [false] = {
            Func = function(admin, ply)
                local ipr_TargetGrp = ply:GetUserGroup()
                local ipr_AdminGrp = admin:GetUserGroup()
        
                local ipr_ConfigPermissions = Improved_Admin_System.GeneralPermission
                local ipr_Permissions = (ipr_ConfigPermissions[ipr_TargetGrp] and ipr_ConfigPermissions[ipr_AdminGrp] and ipr_ConfigPermissions[ipr_AdminGrp].Level < ipr_ConfigPermissions[ipr_TargetGrp].Level)
                if not ipr_Permissions then
                    return true
                end
        
                Improved_Admin_System:Notification(admin, "L'action que vous tentez est impossible car votre groupe " ..string.upper(ipr_AdminGrp).. " est inférieur(level) au groupe "  ..string.upper(ipr_TargetGrp)..  " du joueur " ..ply:Nick())
            end
        },
    }
    
    function Improved_Admin_System:LevelCheck(admin, ply)
        return ipr_LevelCheck[ipr_ManagePermGrp].Func(admin, ply)
    end
    
    local ipr_ManageGroups = {
        [true] = {
            Func = function(ply)
                local ipr_Team = team.GetName(ply:Team())
                return Improved_Admin_System.JobGrp[ipr_Team]
            end
        },
        [false] = {
            Func = function(ply)
                local ipr_Grp = ply:GetUserGroup()
                return Improved_Admin_System.GeneralPermission[ipr_Grp]
            end
        },
    }

    function Improved_Admin_System:Sys_Check(ply)
        return ipr_ManageGroups[ipr_ManagePermGrp].Func(ply)
    end
end)
