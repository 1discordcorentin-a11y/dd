-- oink.industries
-- lua source: addons/ld_sam_playerappearance/lua/autorun/client/cl_ld_sam_playerappearance.lua
-- Enregistre les commandes dans le menu Commands de SAM cote client.
local function register()
	if not (_G.sam and _G.sam.command and _G.sam.command.new) then return false end
	if _G.sam.command.get_command("setsize")
		and _G.sam.command.get_command("setcolor")
		and _G.sam.command.get_command("setmaterial") then
		return true
	end

	include("sam/modules/sh_ld_playerappearance.lua")
	return _G.sam.command.get_command("setsize") ~= false
end

local function boot()
	if register() then return end

	local attempts = 0
	timer.Create("LD.PlayerAppearance.SAM.Client", 0.25, 120, function()
		attempts = attempts + 1
		if register() or attempts >= 120 then
			timer.Remove("LD.PlayerAppearance.SAM.Client")
			if attempts >= 120 then
				ErrorNoHalt("[LD] SAM player appearance: client registration failed\n")
			end
		end
	end)
end

boot()
hook.Add("InitPostEntity", "LD.PlayerAppearance.SAM.Client", boot)
hook.Add("PostGamemodeLoaded", "LD.PlayerAppearance.SAM.Client", boot)

timer.Create("LD.PlayerAppearance.SAM.Menu", 0.5, 60, function()
	local S = _G.sam
	if not (S and S.menu and S.menu.open_menu) then return end
	if S.menu._ld_player_appearance_wrapped then
		timer.Remove("LD.PlayerAppearance.SAM.Menu")
		return
	end

	local old_open_menu = S.menu.open_menu
	S.menu.open_menu = function(...)
		register()
		return old_open_menu(...)
	end
	S.menu._ld_player_appearance_wrapped = true
	timer.Remove("LD.PlayerAppearance.SAM.Menu")
end)

