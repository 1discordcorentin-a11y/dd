-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_armory_ledger.lua
-- LD Intranet · armurerie ledger (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_ARMORY_LEDGER = "ld_intranet_armory_ledger"

function LD_Intranet.CanManageArmoryLedger(ply)
	if not LD_Intranet.IsModuleEnabled("armory_ledger") then return false end
	if not LD_Intranet.IsSquadEligible(ply) then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.ArmoryLedgerManageStems, cfg.ArmoryLedgerManageAdmins)
end

