-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/context_act.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

if not Improved_Admin_System.Action then 
     return 
end

local ipr_Context2D = {}

local function ipr_ButPressed(posx, posy)
    local ipr_Input = input.IsMouseDown(ipr_Context2D.Key)
    if (ipr_Input) then
        draw.RoundedBox(6, posx, posy, ipr_Context2D.Box.w, ipr_Context2D.Box.h, Improved_Admin_System.ReturnColor("ButContextActionHover"))

        if (ipr_Context2D.Down) then
            return
        end
        ipr_Context2D.Down = true
        surface.PlaySound("buttons/button15.wav")

        return true
    end

    ipr_Context2D.Down = false
    draw.RoundedBox(6, posx, posy, ipr_Context2D.Box.w, ipr_Context2D.Box.h - 2, Improved_Admin_System.ReturnColor("ButContextAction"))
end

local function ipr_ButPos(name, ent, cursorx, cursory, posx, posy, butw, buth, priority)
    local ipr_Vgui = vgui.GetHoveredPanel()
    local ipr_CurTime = CurTime()
    local ipr_DermaMenu = (ipr_Vgui) and ipr_Vgui.IsOverrideDerma

    if (ipr_DermaMenu) and (ipr_Context2D.TargetEnt) then 
        ipr_Context2D.Hovered = {}
        ipr_Context2D.PrimaryButton = {}

        ipr_Context2D.Lock[ipr_Context2D.TargetEnt].CurtimeLock = ipr_CurTime + ipr_Context2D.DelayLock
        ipr_Context2D.Lock[ipr_Context2D.TargetEnt].HoveredLock = true

        ipr_Context2D.PressedBox[ipr_Context2D.TargetEnt] = ipr_CurTime + ipr_Context2D.DelayHovered
        ipr_Context2D.Hovered[ipr_Context2D.TargetEnt] = true

        ipr_Context2D.PrimaryButton[ipr_Context2D.TName] = {}
        ipr_Context2D.PrimaryButton[ipr_Context2D.TName].out = true
        return false 
    end

    if (cursorx >= posx) and (cursorx <= (posx + butw)) and (cursory >= posy) and (cursory <= (posy + buth)) then
        if (ipr_Vgui) and not ipr_Context2D.BlackListVgui[ipr_Vgui:GetName()] then
            return false
        end
        if (priority) then
            return true
        end
        if (ipr_DermaMenu) and not ipr_Context2D.TargetEnt then
            ipr_Context2D.TargetEnt = ent
            ipr_Context2D.TName = name

            ipr_Vgui.OnRemove = function()
                ipr_Context2D.TargetEnt = nil
                ipr_Context2D.TName = nil
            end
        end

        local ipr_DistSqr = LocalPlayer():GetPos():DistToSqr(ent:GetPos())
        if not ipr_Context2D.PrimaryButton[name] then
            ipr_Context2D.PrimaryButton[name] = {ent = ent, pos = ipr_DistSqr, colorbox = Improved_Admin_System.ReturnColor("ButContextAction"), colortitle = color_white, out = true}
        end
        ipr_Context2D.PressedBox[ent] = ipr_CurTime + ipr_Context2D.DelayHovered

        local ipr_Count = table.Count(ipr_Context2D.PrimaryButton) > 1
        if (ipr_Count) then
            for k, v in pairs(ipr_Context2D.PrimaryButton) do
                if (k == name) then
                    continue
                end
                if not v.pos then
                    continue
                end

                if (ipr_DistSqr < v.pos) then
                    ipr_Context2D.Hovered[v.ent] = false
                    
                    v.colorbox = ColorAlpha(Improved_Admin_System.ReturnColor("ButContextAction"), 100)
                    v.colortitle = ColorAlpha(color_white, 50)
                    v.out = false
                else
                    return false
                end
            end
        end

        ipr_Context2D.Hovered[ent] = true
        return true
    end

    if (ipr_Context2D.PrimaryButton[name]) then
        ipr_Context2D.PrimaryButton = {}
        ipr_Context2D.Hovered[ent] = false
    end
end

local function ipr_LockTarget(ent)
    local ipr_GetPos = ent:GetPos() + ent:OBBCenter() + Vector(0, 0, 5)
    ipr_GetPos = ipr_GetPos:ToScreen()

    if not ipr_Context2D.Lock[ent] then
        ipr_Context2D.Lock[ent] = {}
    end
    if (ipr_Context2D.Lock[ent].HoveredLock) then
        if not ipr_Context2D.Lock[ent].RefreshPos then
            ipr_Context2D.Lock[ent].GposX = ipr_GetPos.x
            ipr_Context2D.Lock[ent].GposY = ipr_GetPos.y

            ipr_Context2D.Lock[ent].RefreshPos = true
        end
    else
        ipr_Context2D.Lock[ent].GposX = ipr_GetPos.x
        ipr_Context2D.Lock[ent].GposY = ipr_GetPos.y

        ipr_Context2D.Lock[ent].RefreshPos = false
    end

    return ipr_Context2D.Lock[ent].GposX, ipr_Context2D.Lock[ent].GposY
end

local function ipr_ExecFunc(posx, posy, func, ent)
    local ipr_FakeVgui = vgui.Create("DPanel")
    ipr_FakeVgui:SetPos(posx, posy)
    ipr_FakeVgui:SetSize(ipr_Context2D.Box.w, ipr_Context2D.Box.h)
    ipr_FakeVgui.Paint = nil

    ipr_FakeVgui.PerformLayout = function(self)
        self:MoveToFront()
        
        if IsValid(ent) then
            func(ent)
        end
        self:Remove()
    end
end

local function ipr_ContextAction()
    local ipr_LocalPlayer = LocalPlayer()
    local ipr_CurTime = CurTime()
    local ipr_CursorX, ipr_CursorY = input.GetCursorPos()

    local ipr_PosManage = {}
    local ipr_GenerateInt = 0

    local ipr_Players = player.GetAll()
    for i = 1, #ipr_Players do
        local ipr_Player = ipr_Players[i]
        if not IsValid(ipr_Player) then
            continue
        end
        if (ipr_Player == ipr_LocalPlayer) or ipr_Player:InVehicle() then
            continue
        end

        local ipr_TargetPlayer = (ipr_Context2D.Lock[ipr_Player] and ipr_Context2D.Lock[ipr_Player].RefreshPos)
        local ipr_DistSqr = ipr_Player:GetPos():DistToSqr(ipr_LocalPlayer:GetPos())
        if not ipr_TargetPlayer and (ipr_DistSqr > ipr_Context2D.DistancePlayer) then
            continue
        end

        local ipr_PosX, ipr_PosY = ipr_LockTarget(ipr_Player)
        if not ipr_Context2D.Lock[ipr_Player].HoveredLock and (ipr_CurTime > (ipr_Context2D.PressedBox[ipr_Player] or 0)) then
            local ipr_BoxPlayer = ipr_ButPos("BoxPly", ipr_Player, ipr_CursorX, ipr_CursorY, ipr_PosX - 4, ipr_PosY - 10, 20, 30, true)

            if not ipr_BoxPlayer then
                surface.SetMaterial(ipr_Context2D.Icon.Shield)
                surface.SetDrawColor(color_white)
                local ipr_AnimatePly = 5 * math.sin(ipr_CurTime * 3)
                surface.DrawTexturedRect(ipr_PosX - 5, ipr_PosY + ipr_AnimatePly, 16, 16)

                if ipr_Context2D.PressedBox[ipr_Player] then
                    ipr_Context2D.PressedBox[ipr_Player] = nil
                end
                continue
            else
                if not ipr_Context2D.PressedBox[ipr_Player] then
                    ipr_Context2D.PressedBox[ipr_Player] = ipr_CurTime + ipr_Context2D.DelayHovered
                end
            end
        else
            local ipr_TimePlayer = math.abs(math.Round(ipr_CurTime - ipr_Context2D.PressedBox[ipr_Player]))
            if (ipr_TimePlayer < ipr_Context2D.DelayHovered) then
                draw.SimpleTextOutlined("(" ..ipr_TimePlayer.. ")", ipr_Context2D.Font, ipr_PosX, ipr_PosY + 15, Improved_Admin_System.ReturnColor("ButTextContextAction"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, (ipr_TimePlayer < 3) and Improved_Admin_System.ReturnColor("ButContextActionHover") or Improved_Admin_System.ReturnColor("ButContextAction"))
            end
        end

        local ipr_ListButPlayer = Improved_Admin_System.ContextAction.Player
        for b = 1, #ipr_ListButPlayer do
            local ipr_ButtonsPlayer = ipr_ListButPlayer[b]
            local ipr_CallBack = ipr_ButtonsPlayer.CallbackFunc(ipr_Player)

            if (ipr_CallBack) then
                if not ipr_PosManage[ipr_Player] then
                    ipr_PosManage[ipr_Player] = {}
                end
                if not ipr_PosManage[ipr_Player][ipr_ButtonsPlayer.Pos] then
                    ipr_PosManage[ipr_Player][ipr_ButtonsPlayer.Pos] = 0
                end

                local ipr_PlayerPosX = ipr_PosX + ipr_Context2D.Pos[ipr_ButtonsPlayer.Pos]
                local ipr_PlayerPosY = ipr_PosY + ipr_PosManage[ipr_Player][ipr_ButtonsPlayer.Pos]

                ipr_GenerateInt = ipr_GenerateInt + 1
                local ipr_NamePly = ipr_ButtonsPlayer.Name.. " " ..ipr_GenerateInt
                local ipr_VectorPlayerHover = ipr_ButPos(ipr_NamePly, ipr_Player, ipr_CursorX, ipr_CursorY, ipr_PlayerPosX, ipr_PlayerPosY, ipr_Context2D.Box.w, ipr_Context2D.Box.h)

                if (ipr_VectorPlayerHover) then
                    draw.RoundedBox(6, ipr_PlayerPosX, ipr_PlayerPosY, ipr_Context2D.Box.w, ipr_Context2D.Box.h, Improved_Admin_System.ReturnColor("ButContextActionHover"))

                    ipr_Context2D.Lock[ipr_Player].HoveredLock = true
                    ipr_Context2D.Lock[ipr_Player].CurtimeLock = ipr_CurTime + ipr_Context2D.DelayLock

                    local ipr_ButPress = ipr_ButPressed(ipr_PlayerPosX, ipr_PlayerPosY)
                    if (ipr_ButPress) then
                        ipr_ExecFunc(ipr_PlayerPosX, ipr_PlayerPosY, ipr_ButtonsPlayer.Func, ipr_Player)
                    end
                else
                    if (ipr_Context2D.Lock[ipr_Player].CurtimeLock) and (ipr_Context2D.Lock[ipr_Player].CurtimeLock < ipr_CurTime) then
                        ipr_Context2D.Lock[ipr_Player].HoveredLock = false
                    end

                    draw.RoundedBox(6, ipr_PlayerPosX, ipr_PlayerPosY, ipr_Context2D.Box.w, 23, ipr_Context2D.PrimaryButton[ipr_NamePly] and ipr_Context2D.PrimaryButton[ipr_NamePly].colorbox or Improved_Admin_System.ReturnColor("ButContextAction"))
                end

                local ipr_DrawLinePlayer = (ipr_Context2D.PrimaryButton[ipr_NamePly] and ipr_Context2D.PrimaryButton[ipr_NamePly].out)
                if (ipr_DrawLinePlayer) then
                    surface.SetDrawColor(Improved_Admin_System.ReturnColor("ButContextActionHover"))

                    local ipr_LineXPlayer = (ipr_ButtonsPlayer.Pos == "gauche") and -33 or ipr_Context2D.Pos[ipr_ButtonsPlayer.Pos]
                    surface.DrawLine(ipr_PosX + ipr_LineXPlayer, ipr_PlayerPosY + 12, ipr_PosX, ipr_PosY - 5)

                    surface.DrawCircle(ipr_PosX, ipr_PosY - 5, 2, color_white)
                    surface.DrawCircle(ipr_PosX + ipr_LineXPlayer, ipr_PlayerPosY + 12, 2, color_white)
                end

                draw.DrawText((ipr_ButtonsPlayer.CallbackName) and ipr_ButtonsPlayer.CallbackName(ipr_Player) or ipr_ButtonsPlayer.Name, ipr_Context2D.Font, ipr_PlayerPosX + 50, ipr_PlayerPosY + 2, ipr_Context2D.PrimaryButton[ipr_NamePly] and ipr_Context2D.PrimaryButton[ipr_NamePly].colortitle or color_white, TEXT_ALIGN_CENTER)
                ipr_PosManage[ipr_Player][ipr_ButtonsPlayer.Pos] = ipr_PosManage[ipr_Player][ipr_ButtonsPlayer.Pos] + 30
            end
        end

        local ipr_Nick = ipr_Player:Nick()
        draw.SimpleTextOutlined(ipr_Nick, ipr_Context2D.Font, ipr_PosX, ipr_PosY - 20, Improved_Admin_System.ReturnColor("ButTextContextAction"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ipr_Context2D.Hovered[ipr_Player] and Improved_Admin_System.ReturnColor("ButContextActionHover") or Improved_Admin_System.ReturnColor("ButContextAction"))

        if (ipr_TargetPlayer) then
            surface.SetMaterial(ipr_Context2D.Icon.Locked)
            surface.SetDrawColor(color_white)
            surface.DrawTexturedRect(ipr_PosX - 6, ipr_PosY - 50, 16, 16)
        end
    end

    local ipr_Vehicles = ents.FindByClass("prop_vehicle_*")
    for i = 1, #ipr_Vehicles do
        local ipr_Vehicle = ipr_Vehicles[i]
        if not IsValid(ipr_Vehicle) then
            continue
        end
        local ipr_Class = ipr_Vehicle:GetClass()
        if (ipr_Context2D.BlackListVehicle[ipr_Class]) then
            continue
        end

        local ipr_TargetVeh = (ipr_Context2D.Lock[ipr_Vehicle] and ipr_Context2D.Lock[ipr_Vehicle].RefreshPos)
        local ipr_DistSqr = ipr_Vehicle:GetPos():DistToSqr(ipr_LocalPlayer:GetPos())
        if not ipr_TargetVeh and (ipr_DistSqr > ipr_Context2D.DistanceVehicle) then
            continue
        end

        local ipr_PosX, ipr_PosY = ipr_LockTarget(ipr_Vehicle)
        if not ipr_Context2D.Lock[ipr_Vehicle].HoveredLock and (ipr_CurTime > (ipr_Context2D.PressedBox[ipr_Vehicle] or 0)) then
            local ipr_BoxVeh = ipr_ButPos("BoxVeh", ipr_Vehicle, ipr_CursorX, ipr_CursorY, ipr_PosX - 4, ipr_PosY - 10, 20, 30, true)
            
            if not ipr_BoxVeh then
                surface.SetMaterial(ipr_Context2D.Icon.Shield)
                surface.SetDrawColor(color_white)
                local ipr_AnimateVeh = 5 * math.sin(ipr_CurTime * 3)
                surface.DrawTexturedRect(ipr_PosX - 5, ipr_PosY + ipr_AnimateVeh, 16, 16)

                if ipr_Context2D.PressedBox[ipr_Vehicle] then
                    ipr_Context2D.PressedBox[ipr_Vehicle] = nil
                end
                continue
            else
                if not ipr_Context2D.PressedBox[ipr_Vehicle] then
                    ipr_Context2D.PressedBox[ipr_Vehicle] = ipr_CurTime + ipr_Context2D.DelayHovered
                end
            end
        else
            local ipr_TimeVeh = math.abs(math.Round(ipr_CurTime - ipr_Context2D.PressedBox[ipr_Vehicle]))
            if (ipr_TimeVeh < ipr_Context2D.DelayHovered) then
                draw.SimpleTextOutlined("(" ..ipr_TimeVeh.. ")", ipr_Context2D.Font, ipr_PosX, ipr_PosY + 15, Improved_Admin_System.ReturnColor("ButTextContextAction"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, (ipr_TimeVeh < 3) and Improved_Admin_System.ReturnColor("ButContextActionHover") or Improved_Admin_System.ReturnColor("ButContextAction"))
            end
        end

        local ipr_ListButVehicle = Improved_Admin_System.ContextAction.Vehicle
        for b = 1, #ipr_ListButVehicle do
            local ipr_ButtonsVeh = ipr_ListButVehicle[b]
            local ipr_CallBack = ipr_ButtonsVeh.CallbackFunc(ipr_Vehicle)

            if (ipr_CallBack) then
                if not ipr_PosManage[ipr_Vehicle] then
                    ipr_PosManage[ipr_Vehicle] = {}
                end
                if not ipr_PosManage[ipr_Vehicle][ipr_ButtonsVeh.Pos] then
                    ipr_PosManage[ipr_Vehicle][ipr_ButtonsVeh.Pos] = 0
                end

                local ipr_VehPosX = ipr_PosX + ipr_Context2D.Pos[ipr_ButtonsVeh.Pos]
                local ipr_VehPosY = ipr_PosY + ipr_PosManage[ipr_Vehicle][ipr_ButtonsVeh.Pos]

                ipr_GenerateInt = ipr_GenerateInt + 1
                local ipr_NameVeh = ipr_ButtonsVeh.Name.. " " ..ipr_GenerateInt
                local ipr_VectorVehHover = ipr_ButPos(ipr_NameVeh, ipr_Vehicle, ipr_CursorX, ipr_CursorY, ipr_VehPosX, ipr_VehPosY, ipr_Context2D.Box.w, ipr_Context2D.Box.h)

                if (ipr_VectorVehHover) then
                    draw.RoundedBox(6, ipr_VehPosX, ipr_VehPosY, ipr_Context2D.Box.w, ipr_Context2D.Box.h, Improved_Admin_System.ReturnColor("ButContextActionHover"))

                    ipr_Context2D.Lock[ipr_Vehicle].HoveredLock = true
                    ipr_Context2D.Lock[ipr_Vehicle].CurtimeLock = ipr_CurTime + ipr_Context2D.DelayLock

                    local ipr_ButPress = ipr_ButPressed(ipr_VehPosX, ipr_VehPosY)
                    if (ipr_ButPress) then
                        ipr_ExecFunc(ipr_VehPosX, ipr_VehPosY, ipr_ButtonsVeh.Func, ipr_Vehicle)
                    end
                else
                    if (ipr_Context2D.Lock[ipr_Vehicle].CurtimeLock) and (ipr_Context2D.Lock[ipr_Vehicle].CurtimeLock < ipr_CurTime) then
                        ipr_Context2D.Lock[ipr_Vehicle].HoveredLock = false
                    end

                    draw.RoundedBox(6, ipr_VehPosX, ipr_VehPosY, ipr_Context2D.Box.w, ipr_Context2D.Box.h - 2, ipr_Context2D.PrimaryButton[ipr_NameVeh] and ipr_Context2D.PrimaryButton[ipr_NameVeh].colorbox or Improved_Admin_System.ReturnColor("ButContextAction"))
                end

                local ipr_DrawLineVeh = (ipr_Context2D.PrimaryButton[ipr_NameVeh] and ipr_Context2D.PrimaryButton[ipr_NameVeh].out)
                if (ipr_DrawLineVeh) then
                    surface.SetDrawColor(ColorAlpha(Improved_Admin_System.ReturnColor("ButContextActionHover"), 200))

                    local ipr_LineXVeh = (ipr_ButtonsVeh.Pos == "gauche") and -33 or ipr_Context2D.Pos[ipr_ButtonsVeh.Pos]
                    surface.DrawLine(ipr_PosX + ipr_LineXVeh, ipr_VehPosY + 12, ipr_PosX, ipr_PosY - 5)

                    surface.DrawCircle(ipr_PosX, ipr_PosY - 5, 2, color_white)
                    surface.DrawCircle(ipr_PosX + ipr_LineXVeh, ipr_VehPosY + 12, 2, color_white)
                end

                draw.DrawText((ipr_ButtonsVeh.CallbackName) and ipr_ButtonsVeh.CallbackName(ipr_Vehicle) or ipr_ButtonsVeh.Name, ipr_Context2D.Font, ipr_VehPosX + 50, ipr_VehPosY + 2, ipr_Context2D.PrimaryButton[ipr_NameVeh] and ipr_Context2D.PrimaryButton[ipr_NameVeh].colortitle or color_white, TEXT_ALIGN_CENTER)
                ipr_PosManage[ipr_Vehicle][ipr_ButtonsVeh.Pos] = ipr_PosManage[ipr_Vehicle][ipr_ButtonsVeh.Pos] + 30
            end
        end
        draw.SimpleTextOutlined(ipr_Vehicle, ipr_Context2D.Font, ipr_PosX, ipr_PosY - 20, Improved_Admin_System.ReturnColor("ButTextContextAction"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ipr_Context2D.Hovered[ipr_Vehicle] and Improved_Admin_System.ReturnColor("ButContextActionHover") or Improved_Admin_System.ReturnColor("ButContextAction"))

        if (ipr_TargetVeh) then
            surface.SetMaterial(ipr_Context2D.Icon.Locked)
            surface.SetDrawColor(color_white)
            surface.DrawTexturedRect(ipr_PosX - 6, ipr_PosY - 50, 16, 16)
        end
    end
end

hook.Add("OnContextMenuOpen", "Improved_Admin_System:ContextActionOpen", function()
    local ipr_LocalPlayer = LocalPlayer()
    
    local ipr_LPlayerUser = ipr_LocalPlayer:GetUserGroup()
    local ipr_LpGrp = Improved_Admin_System.ActionGrp[ipr_LPlayerUser]
    if not ipr_LpGrp then
        return
    end

    if not Improved_Admin_System.ActionRestrict or ipr_LocalPlayer:AdminStatus() then
        if not ipr_Context2D.InitList then
            ipr_Context2D.Key = MOUSE_LEFT
            ipr_Context2D.DistancePlayer = 1000^2
            ipr_Context2D.DistanceVehicle = 1000^2
            ipr_Context2D.DelayHovered = 6
            ipr_Context2D.DelayLock = 1
            ipr_Context2D.Down = false
            ipr_Context2D.InitList = true
            ipr_Context2D.BlackListVgui = {
                ["ContextMenu"] = true,
                ["DMenuOption"] = true,
                ["GModBase"] = true,
            }
            ipr_Context2D.Pos = {
                ["gauche"] = -130, 
                ["droite"] = 30
            }
            ipr_Context2D.Box = {
                w = 95, 
                h = 25
            }
            ipr_Context2D.Font = "Admin_Sys_Font_T1"
            ipr_Context2D.BlackListVehicle = {
                ["prop_vehicle_prisoner_pod"] = true,
            }
            ipr_Context2D.Icon = {
                Locked = Material("icon16/lock_break.png", "noclamp smooth"),
                Shield = Material("icon16/shield.png", "noclamp smooth")
            }
        end

        ipr_Context2D.Lock = {}
        ipr_Context2D.PrimaryButton = {}
        ipr_Context2D.PressedBox = {}
        ipr_Context2D.Hovered = {}

        hook.Add("HUDPaint", "Improved_Admin_System:ContextAction2D", ipr_ContextAction)
    end
end)
 
hook.Add("OnContextMenuClose", "Improved_Admin_System:ContextAction2DClose", function()
    if (ipr_Context2D.PrimaryButton) then
        hook.Remove("HUDPaint", "Improved_Admin_System:ContextAction2D")

        ipr_Context2D.Lock = nil
        ipr_Context2D.PrimaryButton = nil
        ipr_Context2D.PressedBox = nil
        ipr_Context2D.Hovered = nil
    end
end)
