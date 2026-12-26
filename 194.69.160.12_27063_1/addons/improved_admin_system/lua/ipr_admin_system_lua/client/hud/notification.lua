-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/hud/notification.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Notify = {}

local function ipr_Notification()
    local ipr_Length = #ipr_Notify.Notification
    if (ipr_Length > 0) then
        local ipr_CurTime = CurTime()

        for c, n in ipairs(ipr_Notify.Notification) do
            local ipr_RCur = (n.CurSec - ipr_CurTime < 0)

            if (ipr_RCur) then
                for i = c, ipr_Length - 1 do
                    ipr_Notify.Notification[i] = ipr_Notify.Notification[i + 1]
                end
                ipr_Notify.Notification[ipr_Length] = nil
                continue
            elseif (c > ipr_Notify.NotificationMax) then
                n.Cur = ipr_CurTime
                n.CurSec = ipr_CurTime + ipr_Notify.NotificationDelay
                continue
            end
            surface.SetFont(ipr_Notify.NotificationFont)

            local ipr_StrW, ipr_StrH = surface.GetTextSize(ipr_Notify.NotificationArrow ..n.Str)
            local ipr_ScrH = Improved_Admin_System:ScreenHeight() / 2 + 110 - 50 * c + 40 * math.Clamp(ipr_CurTime - n.Cur, 0, 1)
            local ipr_ScrW = Improved_Admin_System:ScreenWide() - 25 - ipr_StrW

            draw.RoundedBox(5, ipr_ScrW, ipr_ScrH , ipr_StrW + 20, 40, ipr_Notify.NotificationColor)

            local ipr_mIconsInt = ipr_Notify.Notification[c].Icon
            local ipr_mIcons = ipr_Notify.Icons[ipr_mIconsInt] or ipr_Notify.Icons[1]

            surface.SetMaterial(ipr_mIcons)
            surface.SetDrawColor(color_white)
            surface.DrawTexturedRect(ipr_ScrW + 7, ipr_ScrH + 43 / 2 - ipr_StrH / 2, 16, 16)

            draw.SimpleText(n.Str, ipr_Notify.NotificationFont, ipr_ScrW + 28, ipr_ScrH + 40 / 2 - ipr_StrH / 2, color_white, TEXT_ALIGN_LEFT)
        end
    end
end

function Improved_Admin_System:Notification(text, icon, delay)
    if not ipr_Notify.InitList then
        ipr_Notify.Notification = {}
        ipr_Notify.NotificationDelay = 5
        ipr_Notify.NotificationMax = 10
        ipr_Notify.NotificationArrow = "➔ "
        ipr_Notify.NotificationFont = "Admin_Sys_Font_T1"
        ipr_Notify.NotificationColor = Improved_Admin_System.ReturnColor("NotifPopup")
        ipr_Notify.Icons = {
            [0] = Material("icon16/lightbulb.png", "noclamp"),
            [1] = Material("icon16/cross.png", "noclamp"),
            [2] = Material("icon16/arrow_refresh.png", "noclamp"),
            [3] = Material("icon16/information.png", "noclamp"),
            [4] = Material("icon16/cut_red.png", "noclamp"),
            [5] = Material("icon16/tick.png", "noclamp"),
            [6] = Material("icon16/wrench.png", "noclamp"),
            [7] = Material("icon16/help.png", "noclamp"),
        }        

        ipr_Notify.InitList = true
        hook.Add("HUDPaint", "Improved_Admin_System:Notification", ipr_Notification)
    end
    
    local ipr_Length = #ipr_Notify.Notification + 1
    if not ipr_Notify.Notification[ipr_Length] then
        ipr_Notify.Notification[ipr_Length] = {}
    end

    local ipr_CurTime = CurTime()
    ipr_Notify.Notification[ipr_Length].Cur = ipr_CurTime
    ipr_Notify.Notification[ipr_Length].CurSec = ipr_CurTime + (delay or ipr_Notify.NotificationDelay)
    ipr_Notify.Notification[ipr_Length].Icon = icon or 3
    ipr_Notify.Notification[ipr_Length].Str = text

    local ipr_MaxSound = (ipr_Notify.NotificationMax > ipr_Length)
    if (ipr_MaxSound) then
        local ipr_LocalPlayer = LocalPlayer()
        ipr_LocalPlayer:EmitSound(Improved_Admin_System.NotificationSound, 100, 100, 0.25, CHAN_AUTO)
    end
end

hook.Add("InitPostEntity", "Improved_Admin_System:InitOverrideLegacy", function()
    local ipr_LegacyCache = notification.AddLegacy

    notification.AddLegacy = function(text, icon, delay)
        if not Improved_Admin_System.ReplaceNotify then
            ipr_LegacyCache(text, icon, delay)
            return
        end
    
        Improved_Admin_System:Notification(text, icon, delay)
    end
end)

local function ipr_RNotification()
    local ipr_String = net.ReadString()
    local ipr_Int = net.ReadUInt(3)

    Improved_Admin_System:Notification(ipr_String, ipr_Int)
end

net.Receive("admin_sys:notification", ipr_RNotification)
