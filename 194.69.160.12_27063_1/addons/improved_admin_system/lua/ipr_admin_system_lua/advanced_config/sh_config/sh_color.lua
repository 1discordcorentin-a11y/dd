-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/advanced_config/sh_config/sh_color.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Color = {}
function Improved_Admin_System.ReturnColor(name)
   return ipr_Color[name]
end

// Notification - Ticket
ipr_Color["NotifTick"] = Color(49, 71, 94, 250)
ipr_Color["NotifTickText"] = Color(236, 240, 241)

// Notification - Popup
ipr_Color["NotifPopup"] = Color(52, 73, 94)

// Ticket
ipr_Color["TicketBorder"] = Color(52, 73, 94, 250)
ipr_Color["TicketText"] = Color(236, 240, 241)
ipr_Color["TicketBut"] = Color(52, 73, 94)
ipr_Color["TicketButText"] = Color(236, 240, 241)
ipr_Color["Ticket_ColPrdrTick"] = Color(52, 73, 94)
ipr_Color["Ticket_ColTickReso"] = Color(52, 73, 94)
ipr_Color["TicketScrollBar"] = Color(52, 73, 94)
ipr_Color["TicketScrollUp"] = Color(236, 240, 241)
ipr_Color["TicketScrollDown"] = Color(236, 240, 241)
ipr_Color["TicketScrollRichText"] = Color(52, 73, 94) 

// Context menu - Action
ipr_Color["ButContextActionHover"] = Color(192, 57, 43)
ipr_Color["ButTextContextAction"] = Color(236, 240, 241) 
ipr_Color["ButContextAction"] = Color(52, 73, 94) 

// Context menu - Left
ipr_Color["ColorContextLeft"] = Color(52, 73, 94) 

// Context menu - Right
ipr_Color["ContextTitleRight"] = Color(236, 240, 241)
ipr_Color["ContextRight"] = Color(52, 73, 94) 
ipr_Color["ContextBackButtonRight"] = Color(0, 0, 0, 100)

ipr_Color["ContextActionAdminHoverRight"] = Color(39, 174, 96)
ipr_Color["ContextActionAdminButtonRight"] = Color(52, 73, 94) 
ipr_Color["ColorTextAdminRight"] = Color(236, 240, 241)

ipr_Color["ContextActionPlayerHoverRight"] = Color(39, 174, 96) 
ipr_Color["ContextActionPlayerButtonRight"] = Color(52, 73, 94) 
ipr_Color["ContextTextPlayerRight"] = Color(236, 240, 241)

ipr_Color["ContextButton"] = Color(52, 73, 94) 
ipr_Color["ContextTextButton"] = Color(236, 240, 241)

// Commande general
ipr_Color["CmdGeneralColor"] = Color(52, 73, 94)
ipr_Color["CmdGeneralColorTitle"] = Color(236, 240, 241)
ipr_Color["CmdGeneralColorButText"] = Color(236, 240, 241)

// Creation ticket
ipr_Color["CreatetickColorCtr"] = {r = 52, g = 73, b = 94}
ipr_Color["CreatetickColorInfos"] = Color(52 ,73 , 94)
ipr_Color["CreatetickColor"] = Color(44, 62, 80)
ipr_Color["CreatetickColorTitle"] = Color(236, 240, 241)
ipr_Color["CreatetickColorBackground"] = Color(0, 0, 0, 100)
ipr_Color["CreatetickColorText"] = Color(236, 240, 241)

ipr_Color["CreatetickScrollBar"] = Color(44, 62, 80)
ipr_Color["CreatetickScrollBar_Up"] = Color(236, 240, 241)
ipr_Color["CreatetickScrollBar_Down"] = Color(236, 240, 241)

// Creation ticket - Complement
ipr_Color["CreatetickColorComp"] = Color(44, 62, 80)
ipr_Color["CreatetickColorCompTitle"] = Color(236, 240, 241)
ipr_Color["CreatetickColorCompTextChar"] = Color(192, 57, 43)
ipr_Color["CreatetickColorCompValid"] = Color(52, 73, 94)
ipr_Color["CreatetickColorCompText"] = Color(236, 240, 241)

// Statistique
ipr_Color["StatsBlur"] = Color(0, 0, 0, 170)
ipr_Color["StatsBox"] = Color(52, 73, 94)
ipr_Color["StatsBackground"] = Color(52, 73, 94, 218)
ipr_Color["StatsBackground_2"] = Color(11, 175, 99, 150)
ipr_Color["StatsBackground_3"] = Color(255, 0, 0, 150)
ipr_Color["StatsHover"] = Color(52 ,73 , 94)
ipr_Color["StatsHover_"] = Color(236, 240, 241)
ipr_Color["DlistText"] = Color(255, 215, 0)
ipr_Color["DTextEntry_1"] = Color(255, 215, 0)
ipr_Color["DTextEntry_2"] = Color(255, 255, 255, 100)
ipr_Color["DTextStats"] = Color(5, 5, 5)

// Chat Admin
ipr_Color["ChatBackground"] = Color(0, 0, 0, 150)
ipr_Color["ChatUnderline"] = Color(255, 255, 0, 77)
ipr_Color["ChatTextWeaps"] = Color(95, 95, 95)
