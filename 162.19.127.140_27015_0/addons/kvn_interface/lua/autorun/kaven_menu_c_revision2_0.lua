-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/kaven_menu_c_revision2.lua
local base='kaven_menu_c_v2/'
local parts=file.Find(base..'cl_web_*.lua','LUA')table.sort(parts)
if SERVER then
 AddCSLuaFile()
 for _,name in ipairs(parts)do AddCSLuaFile(base..name)end
 AddCSLuaFile(base..'cl_controller.lua')
 include(base..'sv_stats.lua')
else
 local function install()
  if KAVEN and KAVEN.MenuC and KAVEN.MenuC.Version=='20260923-2'then return end
  KAVEN=KAVEN or {}KAVEN.MenuCWeb={}
  for _,name in ipairs(parts)do include(base..name)end
  include(base..'cl_controller.lua')
 end
 hook.Add('PostGamemodeLoaded','KavenMenuC.Install',install)
 hook.Add('InitPostEntity','KavenMenuC.Install',install)
 timer.Simple(0,function()if IsValid(LocalPlayer())then install()end end)
end

