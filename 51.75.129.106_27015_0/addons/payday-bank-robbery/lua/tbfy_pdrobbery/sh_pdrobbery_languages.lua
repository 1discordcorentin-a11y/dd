-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/tbfy_pdrobbery/sh_pdrobbery_languages.lua

for k, v in pairs(file.Find("tbfy_pdrobbery/languages/*.lua","LUA")) do 
	include("tbfy_pdrobbery/languages/" .. v);
	if SERVER then
		AddCSLuaFile("tbfy_pdrobbery/languages/" .. v);
	end
end
