-- oink.industries
-- lua source: lua/sligwolf_addons/rerailer/spawnmenu_content.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local headerOne = {header = "One-Way"}
local headerTwo = {header = "Two-Way"}

SLIGWOLF_ADDON:AddProp("models/sligwolf/rerailer/phx/oneway/rerailer_phx_1024.mdl", headerOne)
SLIGWOLF_ADDON:AddProp("models/sligwolf/rerailer/phx/oneway/rerailer_phx_2048.mdl", headerOne)
SLIGWOLF_ADDON:AddProp("models/sligwolf/rerailer/phx/oneway/rerailer_phx_4096.mdl", headerOne)
SLIGWOLF_ADDON:AddProp("models/sligwolf/rerailer/phx/twoway/rerailer_phx_2048.mdl", headerTwo)
SLIGWOLF_ADDON:AddProp("models/sligwolf/rerailer/phx/twoway/rerailer_phx_4096.mdl", headerTwo)

return true


