-- oink.industries
-- lua source: addons/ld_ui_notifications/lua/autorun/ld_notifications_init.lua
-- LD UI Notifications · override NoticePanel GMod · dépend de ld_ui · .cursor/DESIGN.md
LD_Notifications = LD_Notifications or {}

local root = "ld_notifications"

local sharedFile = root .. "/shared/sh_config.lua"
local serverFile = root .. "/server/sv_config.lua"
local clientNotif = root .. "/client/cl_notifications.lua"
local clientAdmin = root .. "/client/cl_admin.lua"

if SERVER then
	AddCSLuaFile(sharedFile)
	AddCSLuaFile(clientNotif)
	AddCSLuaFile(clientAdmin)
end

include(sharedFile)

if SERVER then
	include(serverFile)
end

if CLIENT then
	-- Attend les composants LDUI ; le namespace seul peut exister avant le kit.
	-- Retourne boolean : true apres inclusion des fichiers client.
	local function boot()
		local UI = _G.LDUI
		if not UI or not isfunction(UI.S) or not istable(UI.C)
			or not istable(UI.Mat) or not isfunction(UI.Truncate)
			or not isfunction(UI.Frame) or not isfunction(UI.StyleScroll)
			or not isfunction(UI.IconGallery) or not isfunction(UI.CloseFrame)
			or not isfunction(UI.Toggle) or not isfunction(UI.NumberStepper)
			or not isfunction(UI.Button) or not isfunction(UI.Confirm)
			or not isfunction(UI.FooterBadge) then return false end
		include(clientNotif)
		include(clientAdmin)
		return true
	end

	if not boot() then
		hook.Add("InitPostEntity", "LD_Notifications_Boot", function()
			if boot() then
				hook.Remove("InitPostEntity", "LD_Notifications_Boot")
			else
				ErrorNoHalt("[ld_ui_notifications] LDUI manquant ou incomplet - activez l'addon ld_ui.\n")
			end
		end)
	end
end

