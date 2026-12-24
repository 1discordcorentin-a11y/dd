-- oink.industries
-- lua source: addons/ld_homecoming/lua/ld_homecoming/client/cl_hub.lua
--[[ LD Homecoming · hub bridge (route registered in ld_hub cl_builtin) ]]
-- Kept so RequestOpen stays available; no duplicate Register here.
if not CLIENT then return end
LD_Homecoming = LD_Homecoming or {}

