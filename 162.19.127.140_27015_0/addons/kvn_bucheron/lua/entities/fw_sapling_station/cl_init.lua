-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_sapling_station/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_leaf"
ENT.PanelHeight = 88
ENT.ViewHeight = 130

function ENT:PanelContent()
	local ecology = GetGlobalInt("FW.Ecology", FW.Config.Ecology.Start)

	return FW.L("ent_sapling_station"), {
		FW.L("panel_seeds_hint"),
		FW.L("panel_ecology", ecology),
	}, ecology / 100
end

