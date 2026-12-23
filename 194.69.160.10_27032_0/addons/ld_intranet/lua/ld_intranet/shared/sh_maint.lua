-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_maint.lua
-- LD Intranet · tickets maintenance (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_MAINT = "ld_intranet_maint"
LD_Intranet.NET_MAINT_BOARD = "ld_intranet_maint_board"

LD_Intranet.MaintStatuses = {
	{ id = "open", label = "Ouvert", tone = "warn" },
	{ id = "assigned", label = "Assigne", tone = "teal" },
	{ id = "done", label = "Termine", tone = "ok" },
	{ id = "cancelled", label = "Annule", tone = "dim" },
}

function LD_Intranet.CanCreateMaint(ply)
	if not LD_Intranet.IsModuleEnabled("maint") then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.MaintCreateStems, cfg.MaintManageAdmins)
end

function LD_Intranet.CanAssignMaint(ply)
	if not LD_Intranet.IsModuleEnabled("maint") then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.MaintAssignStems, cfg.MaintManageAdmins)
end

function LD_Intranet.GetMaintStatusInfo(id)
	id = string.lower(tostring(id or ""))
	for _, s in ipairs(LD_Intranet.MaintStatuses) do
		if s.id == id then return s.label, s.tone end
	end
	return id, "dim"
end

