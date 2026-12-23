-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/kaven_f4_current.lua


local base="kaven_f4_current/"
local files={"sh_profil.lua","40-f4-data.lua","40-f4-web-001.lua","40-f4-web-002.lua","40-f4-web-003.lua","40-f4-web-004.lua","40-f4-web-005.lua","40-f4-web-006.lua","40-f4-web-007.lua","40-f4-web-008.lua","40-f4-web-009.lua","41-f4.lua","42-profil-images.lua","42-profil.lua"}
if SERVER then
 AddCSLuaFile()
 for _,name in ipairs(files)do AddCSLuaFile(base..name)end
 include(base.."sh_profil.lua")
 include(base.."sv_profil.lua")
 return
end
local expected="html-20260923-profil"
local function install()
 if not DarkRP then return end
 KAVEN=KAVEN or {}
 KAVEN.F4ClientPath=base
 if KAVEN.F4 and KAVEN.F4.Version==expected then return end
 for _,name in ipairs(files)do
  if not file.Exists(base..name,"LUA")then ErrorNoHalt("[Kaven F4] Missing current file: "..name.."\n")return end
 end
 if KAVEN.F4 and KAVEN.F4.Destroy then KAVEN.F4.Destroy() end
 KAVEN.F4WebParts={}
 for _,name in ipairs(files)do include(base..name)end
end

hook.Add("PostGamemodeLoaded","KavenF4.CurrentBundle",install)
hook.Add("InitPostEntity","KavenF4.CurrentBundle",install)
timer.Simple(0,function()if IsValid(LocalPlayer())then install()end end)

