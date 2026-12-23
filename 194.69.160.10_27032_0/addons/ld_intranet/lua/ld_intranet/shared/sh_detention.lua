-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_detention.lua
-- LD Intranet · casiers / detention (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_DETENTION = "ld_intranet_detention"
LD_Intranet.NET_DETENTION_BOARD = "ld_intranet_detention_board"

function LD_Intranet.CanManageDetention(ply)
	if not LD_Intranet.IsModuleEnabled("detention") then return false end
	if not LD_Intranet.IsSquadEligible(ply) then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.DetentionManageStems, cfg.DetentionManageAdmins)
end

