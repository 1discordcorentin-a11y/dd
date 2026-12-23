-- oink.industries
-- lua source: addons/kaven_tickets/lua/autorun/kaven_tickets.lua
KavenTickets = KavenTickets or {}
if SERVER then
    AddCSLuaFile("kaven_tickets/shared.lua")
    AddCSLuaFile("kaven_tickets/client.lua")

    AddCSLuaFile("kaven_tickets/cl_notes.lua")
    AddCSLuaFile("kaven_tickets/cl_staff.lua")
end
include("kaven_tickets/shared.lua")
include(SERVER and "kaven_tickets/server.lua" or "kaven_tickets/client.lua")
if CLIENT then
    include("kaven_tickets/cl_notes.lua")
    include("kaven_tickets/cl_staff.lua")
end

