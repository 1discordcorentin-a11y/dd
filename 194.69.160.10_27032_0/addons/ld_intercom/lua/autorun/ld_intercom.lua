-- oink.industries
-- lua source: addons/ld_intercom/lua/autorun/ld_intercom.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ld_intercom/cl_intercom.lua")
    include("ld_intercom/sv_intercom.lua")
else
    include("ld_intercom/cl_intercom.lua")
end

