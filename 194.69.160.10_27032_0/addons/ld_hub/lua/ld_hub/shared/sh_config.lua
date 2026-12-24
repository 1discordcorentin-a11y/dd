-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/shared/sh_config.lua
-- LD Hub · shared config
LD_Hub = LD_Hub or {}

LD_Hub.Config = {
	Title = "LOCKDOWN TERMINAL",
	Overline = "CLEARANCE // TERMINAL",
	SidebarW = 200,
	WFrac = 0.82,
	HFrac = 0.80,
	MinW = 900,
	MinH = 580,
	MaxW = 1800,
	MaxH = 1200,

	-- Beta métiers : ConVar serveur `scpc_bypass_unlocks` (scp_career)
	-- 1 = tous les métiers de l'arbre visibles / prenables sans déblocage.

	-- DarkRP category -> LDUI Frame dept stripe
	CategoryDept = {
		["Sécurité"] = "secu",
		["Scientifique"] = "recherche",
		["Administratif"] = "admin",
		["Opérations"] = "logistique",
		["Civil"] = "logistique", -- legacy
		["SCP"] = "admin",
		["Staff"] = "admin",
	},
}

function LD_Hub.GetJobCategory(ply)
	ply = ply or (CLIENT and LocalPlayer()) or nil
	if not IsValid(ply) then return nil end
	local jt = ply.getJobTable and ply:getJobTable()
	if jt and isstring(jt.category) and jt.category ~= "" then
		return jt.category
	end
	local teamId = ply:Team()
	local job = RPExtraTeams and RPExtraTeams[teamId]
	return job and job.category or nil
end

function LD_Hub.GetJobName(ply)
	ply = ply or (CLIENT and LocalPlayer()) or nil
	if not IsValid(ply) then return "—" end
	local jt = ply.getJobTable and ply:getJobTable()
	if jt and jt.name then return jt.name end
	return team.GetName(ply:Team()) or "—"
end

function LD_Hub.ResolveDept(ply)
	local cat = LD_Hub.GetJobCategory(ply)
	if cat == "Staff" then return nil end -- Staff: accent gris, pas dept rouge
	local map = LD_Hub.Config.CategoryDept
	return (cat and map[cat]) or "admin"
end

function LD_Hub.ResolveAccent(ply)
	local cat = LD_Hub.GetJobCategory(ply)
	if cat == "Staff" and CLIENT and LDUI and LDUI.C then
		return LDUI.C.staffAccent
	end
	return nil
end

function LD_Hub.IsStaff(ply)
	ply = ply or (CLIENT and LocalPlayer()) or nil
	if not IsValid(ply) then return false end
	if ply.IsSuperAdmin and ply:IsSuperAdmin() then return true end
	if ply.IsAdmin and ply:IsAdmin() then return true end
	local ug = string.lower(ply:GetUserGroup() or "")
	if ug == "superadmin" or ug == "admin" or ug == "moderator" or ug == "modo"
		or ug == "mentor" or ug == "staff" or ug == "o5" then
		return true
	end
	if CAMI and CAMI.PlayerHasAccess then
		local ok = CAMI.PlayerHasAccess(ply, "SAM", nil)
		if ok then return true end
	end
	return false
end

-- Bypass : voit tous les onglets hub (SAM LD_Hub_AllTabs ou superadmin)
function LD_Hub.CanSeeAllTabs(ply)
	ply = ply or (CLIENT and LocalPlayer()) or nil
	if not IsValid(ply) then return false end
	if ply.HasPermission and ply:HasPermission("LD_Hub_AllTabs") then return true end
	if CAMI and CAMI.PlayerHasAccess then
		local ok = CAMI.PlayerHasAccess(ply, "LD_Hub_AllTabs", nil, nil, { Fallback = "superadmin" })
		if ok then return true end
	end
	if ply.IsSuperAdmin and ply:IsSuperAdmin() then return true end
	local ug = string.lower(ply:GetUserGroup() or "")
	return ug == "superadmin"
end

