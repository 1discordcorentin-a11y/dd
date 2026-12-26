-- oink.industries
-- lua source: addons/lbdh_chat_factions/lua/autorun/lbdh_chat_factions_init.lua
-- lbdh_chat_factions
-- Canaux de chat par faction : /all (Allemands), /us (Americains) et /staff.

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lbdh_chat_factions/sh_config.lua")
    AddCSLuaFile("lbdh_chat_factions/cl_receivers.lua")
end

include("lbdh_chat_factions/sh_config.lua")

if SERVER then
    include("lbdh_chat_factions/sv_commands.lua")
else
    include("lbdh_chat_factions/cl_receivers.lua")
end

