-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/kaven_hud_current.lua

local paths={'kaven_hud_current/cl_money_r10_html.lua','kaven_hud_current/cl_hud_r10.lua','kaven_hud_current/cl_money_r10.lua'}
if SERVER then
 AddCSLuaFile()
 for _,path in ipairs(paths)do AddCSLuaFile(path)end
 return
end
local function install()
 if not KAVEN or not KAVEN.Interface then return end
 if not KAVEN.Hud or KAVEN.Hud.Version~='20260923-1' or (tonumber(KAVEN.Hud.Revision)or 0)<10 then include(paths[2])end
 if not KAVEN.Money or KAVEN.Money.Version~='20260923-10' then include(paths[1])include(paths[3])end
 hook.Remove('HUDPaint','kaven_hud')hook.Remove('HUDShouldDraw','kaven_hud')
end
hook.Add('PostGamemodeLoaded','KavenHUD.Current',install)
hook.Add('InitPostEntity','KavenHUD.Current',install)
timer.Simple(0,function()if IsValid(LocalPlayer())then install()end end)

