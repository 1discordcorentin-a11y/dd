-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/autorun/sh_loadpdrobbery.lua

print("////////////////////////////////////////////")
print("//    Loading PAYDAY Bankrobbery Files    //")
print("//  www.gmodstore.com/scripts/view/2580   //")
print("//         Created by ToBadForYou         //")
print("////////////////////////////////////////////")

if SERVER then
	include("tbfy_pdrobbery/sh_pdrobbery_config.lua")
	AddCSLuaFile("tbfy_pdrobbery/sh_pdrobbery_config.lua")
	include("tbfy_pdrobbery/sh_pdrobbery_languages.lua")
	AddCSLuaFile("tbfy_pdrobbery/sh_pdrobbery_languages.lua")	
	
	include("tbfy_pdrobbery/sv_pdrobbery.lua")
	include("tbfy_pdrobbery/sh_pdrobbery.lua")
	
	AddCSLuaFile("tbfy_pdrobbery/sh_pdrobbery.lua")
	AddCSLuaFile("tbfy_pdrobbery/cl_pdrobbery.lua")
elseif CLIENT then
	include("tbfy_pdrobbery/sh_pdrobbery_config.lua")
	include("tbfy_pdrobbery/sh_pdrobbery_languages.lua")
	include("tbfy_pdrobbery/sh_pdrobbery.lua")
    include("tbfy_pdrobbery/cl_pdrobbery.lua")	
end
