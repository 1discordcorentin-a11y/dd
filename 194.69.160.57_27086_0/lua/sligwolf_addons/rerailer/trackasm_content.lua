-- oink.industries
-- lua source: lua/sligwolf_addons/rerailer/trackasm_content.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

SLIGWOLF_ADDON:AddTrackAssamblerItem("models/sligwolf/rerailer/phx/oneway/rerailer_phx_1024.mdl")
	:SetName("Rerailer 1024")
	:SetCategory("One-Way")
	:AddAttachment("front")
:Close()

SLIGWOLF_ADDON:AddTrackAssamblerItem("models/sligwolf/rerailer/phx/oneway/rerailer_phx_2048.mdl")
	:SetName("Rerailer 2048")
	:SetCategory("One-Way")
	:AddAttachment("front")
:Close()

SLIGWOLF_ADDON:AddTrackAssamblerItem("models/sligwolf/rerailer/phx/oneway/rerailer_phx_4096.mdl")
	:SetName("Rerailer 4096")
	:SetCategory("One-Way")
	:AddAttachment("front")
:Close()

SLIGWOLF_ADDON:AddTrackAssamblerItem("models/sligwolf/rerailer/phx/twoway/rerailer_phx_2048.mdl")
	:SetName("Rerailer 2048")
	:SetCategory("Two-Way")
	:AddAttachment("front")
:Close()

SLIGWOLF_ADDON:AddTrackAssamblerItem("models/sligwolf/rerailer/phx/twoway/rerailer_phx_4096.mdl")
	:SetName("Rerailer 4096")
	:SetCategory("Two-Way")
	:AddAttachment("front")
:Close()

return true


