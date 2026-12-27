-- oink.industries
-- lua source: addons/floridarp_tickets/lua/ulx/modules/sh/floridarp_tickets.lua
-- Module ULX autonome, compatible avec FloridaRP Warns.
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("floridarp_tickets/cl_tickets.lua")
end
FloridaRP_Tickets = FloridaRP_Tickets or {}
FloridaRP_Tickets.Config = {
    MaxOpen = 80, CreateCooldown = 60, MaxSubject = 80, MaxMessage = 400,
    PageSize = 24, MaxMessages = 50, ReplyCooldown = 1.2,
    PopupDuration = 12, PopupMaxVisible = 3
}
-- Grades staff autorises, independamment de leur heritage ULX.
FloridaRP_Tickets.StaffGroups = {
    modo=true, moderator=true, admin=true, superadmin=true,
    ["modo test"]=true, ["modo [test]"]=true, ["modo [ test]"]=true,
    ["modo [ test ]"]=true, ["modo_test"]=true, modotest=true
}
FloridaRP_Tickets.NetAction = "FloridaRP_Tickets_Action_v1"
FloridaRP_Tickets.NetState = "FloridaRP_Tickets_State_v1"
FloridaRP_Tickets.NetNotice = "FloridaRP_Tickets_Notice_v1"
FloridaRP_Tickets.NetNewTicket = "FloridaRP_Tickets_NewTicket_v12"
FloridaRP_Tickets.Action = {
    playerView=0, staffView=1, create=2, reply=3, claim=4, release=5, close=6
}
if SERVER then include("floridarp_tickets/sv_tickets.lua")
else include("floridarp_tickets/cl_tickets.lua") end

function ulx.floridarp_ticket(p, reason)
    if SERVER then FloridaRP_Tickets.OpenPlayer(p, reason) end
end
function ulx.floridarp_tickets(p)
    if SERVER then FloridaRP_Tickets.OpenStaff(p) end
end
local issue=ulx.command("Florida RP - Tickets","ulx ticket",ulx.floridarp_ticket,"!ticket",true)
issue:addParam{type=ULib.cmds.StringArg,hint="raison facultative",ULib.cmds.optional,ULib.cmds.takeRestOfLine}
issue:defaultAccess(ULib.ACCESS_ALL)
issue:help("Ouvre ton ticket prive ou cree une demande au staff.")
local staff=ulx.command("Florida RP - Tickets","ulx tickets",ulx.floridarp_tickets,"!tickets",true)
staff:defaultAccess(ULib.ACCESS_ADMIN)
staff:help("Ouvre la liste privee des tickets staff.")

-- ULX controle l'acces a !tickets avant d'appeler OpenStaff.
-- Donner explicitement cette seule permission aux groupes staff existants.
if SERVER then
    local function grantStaffAccess()
        if not ULib or not ULib.ucl or not ULib.ucl.groups or not ULib.ucl.groupAllow then return end
        for name in pairs(ULib.ucl.groups) do
            if FloridaRP_Tickets.StaffGroups[string.lower(name)] then
                ULib.ucl.groupAllow(name, "ulx tickets")
            end
        end
    end
    timer.Simple(2, grantStaffAccess)
end

