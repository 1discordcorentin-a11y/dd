-- oink.industries
-- lua source: addons/ld_intranet/lua/autorun/ld_intranet_init.lua
-- LD Intranet · A.R.O.S. · depend addons/ld_netui · .cursor/DESIGN_NET.md
LD_Intranet = LD_Intranet or {}

local root = "ld_intranet"

local sharedFiles = {
	"shared/sh_config.lua",
	"shared/sh_modules.lua",
	"shared/sh_map.lua",
	"shared/sh_alert.lua",
	"shared/sh_hub.lua",
	"shared/sh_squad.lua",
	"shared/sh_security_careers.lua",
	"shared/sh_budget.lua",
	"shared/sh_experience.lua",
	-- Protocoles XP découpés (<64 KiB GMod) : banques SCP puis générateur
	"shared/sh_experience_protocols_scp_01.lua",
	"shared/sh_experience_protocols_scp_02.lua",
	"shared/sh_experience_protocols_scp_03.lua",
	"shared/sh_experience_protocols_scp_04.lua",
	"shared/sh_experience_protocols_scp_05.lua",
	"shared/sh_experience_protocols_scp_06.lua",
	"shared/sh_experience_protocols.lua",
	"shared/sh_posture.lua",
	"shared/sh_maint.lua",
	"shared/sh_dprogram.lua",
	"shared/sh_armory_ledger.lua",
	"shared/sh_detention.lua",
	"shared/sh_hr.lua",
	"shared/sh_scp_fiche.lua",
	"shared/sh_research_board.lua",
	"shared/sh_stock.lua",
	"shared/sh_wellness.lua",
}

local clientFiles = {
	"client/cl_alert.lua",
	"client/cl_board_tv.lua",
	"client/cl_hub.lua",
	"client/cl_squad.lua",
	"client/cl_security_careers.lua",
	"client/cl_map_plan.lua",
	"client/cl_map.lua",
	"client/cl_budget.lua",
	"client/cl_experience.lua",
	"client/cl_posture.lua",
	"client/cl_maint.lua",
	"client/cl_dprogram.lua",
	"client/cl_armory_ledger.lua",
	"client/cl_detention.lua",
	"client/cl_hr.lua",
	"client/cl_scp_fiche.lua",
	"client/cl_research_board.lua",
	"client/cl_stock.lua",
	"client/cl_wellness.lua",
	"client/cl_menu.lua",
}

local serverFiles = {
	"server/sv_db.lua",
	"server/sv_board_ent.lua",
	"server/sv_alert.lua",
	"server/sv_agenda.lua",
	"server/sv_news.lua",
	"server/sv_squad.lua",
	"server/sv_security_careers.lua",
	"server/sv_map.lua",
	"server/sv_squad_radio.lua",
	"server/sv_budget.lua",
	"server/sv_experience_levels.lua",
	"server/sv_experience.lua",
	"server/sv_posture.lua",
	"server/sv_maint.lua",
	"server/sv_dprogram.lua",
	"server/sv_armory_ledger.lua",
	"server/sv_detention.lua",
	"server/sv_hr.lua",
	"server/sv_scp_fiche.lua",
	"server/sv_research_board.lua",
	"server/sv_stock.lua",
	"server/sv_wellness.lua",
	"server/sv_hub.lua",
}

if SERVER then
	for _, f in ipairs(sharedFiles) do
		AddCSLuaFile(root .. "/" .. f)
	end
	for _, f in ipairs(clientFiles) do
		AddCSLuaFile(root .. "/" .. f)
	end
end

for _, f in ipairs(sharedFiles) do
	include(root .. "/" .. f)
end

if SERVER then
	for _, f in ipairs(serverFiles) do
		include(root .. "/" .. f)
	end
end

if CLIENT then
	--[[
	Charge client apres ld_netui (ordre alpha: ld_intranet < ld_netui).
	Re-include OK (lua_refresh). Ne pas ErrorNoHalt au 1er boot autorun.
	]]
	local function loadClient()
		if not LDNet then return false end
		for _, f in ipairs(clientFiles) do
			include(root .. "/" .. f)
		end
		return true
	end

	if loadClient() then return end

	hook.Add("InitPostEntity", "LD_Intranet.Boot", function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_Intranet.Boot")
			return
		end
		if not LD_Intranet._warnedMissing then
			LD_Intranet._warnedMissing = true
			ErrorNoHalt("[ld_intranet] LDNet missing - enable addon ld_netui.\n")
		end
	end)
	timer.Simple(0, function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_Intranet.Boot")
		end
	end)
end

