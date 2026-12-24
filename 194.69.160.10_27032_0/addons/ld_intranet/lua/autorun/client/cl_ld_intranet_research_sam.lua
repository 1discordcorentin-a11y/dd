-- oink.industries
-- lua source: addons/ld_intranet/lua/autorun/client/cl_ld_intranet_research_sam.lua
-- Assure la présence des commandes Intranet dans l'onglet Commands de SAM.
-- @return boolean
local function register()
	local command = sam and sam.command
	if not command or not command.get_command then return false end
	if not command.get_command("ld_research_setlevel") or not command.get_command("ld_research_addlevel") then
		include("sam/modules/sh_ld_intranet_research_levels.lua")
	end
	return not not (command.get_command("ld_research_setlevel") and command.get_command("ld_research_addlevel"))
end

-- Réenregistre les commandes si nécessaire avant l'ouverture du menu SAM.
-- @return boolean
local function setup()
	local registered = register()
	local menu = sam and sam.menu
	if not menu or not menu.open_menu then return false end
	if not menu._ld_intranet_research_wrapped then
		menu._ld_intranet_research_wrapped = true
		local openMenu = menu.open_menu
		menu.open_menu = function(...)
			register()
			return openMenu(...)
		end
	end
	return registered
end

if not setup() then
	timer.Create("LD_Intranet.ResearchSAM.Client", 0.25, 120, function()
		if setup() then timer.Remove("LD_Intranet.ResearchSAM.Client") end
	end)
end

