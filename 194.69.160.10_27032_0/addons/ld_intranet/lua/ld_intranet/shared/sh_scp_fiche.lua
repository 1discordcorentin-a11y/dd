-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_scp_fiche.lua
-- LD Intranet · fiches SCP wiki-first (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_SCP_FICHE = "ld_intranet_scp_fiche"

--[[
Resolve wiki URL for SCP code.
@param code string
@param override string|nil
@return string
]]
function LD_Intranet.ResolveScpWikiUrl(code, override)
	override = string.Trim(tostring(override or ""))
	if override ~= "" then return override end
	local num = string.lower(string.Trim(tostring(code or ""))):gsub("^scp[%s_%-]*", "")
	local digits, suffix = num:match("^(%d+)(.*)$")
	if digits and #digits < 3 then
		num = string.format("%03d", tonumber(digits) or 0) .. suffix
	end
	if LD_Identity and LD_Identity.ScpUrl then
		return LD_Identity.ScpUrl(num)
	end
	local pattern = (LD_Intranet.Config and LD_Intranet.Config.ScpWikiUrlPattern)
		or "https://fondationscp.wikidot.com/scp-%s"
	return string.format(pattern, num ~= "" and num or "000")
end

function LD_Intranet.CanManageScpFiche(ply)
	if not LD_Intranet.IsModuleEnabled("scp_fiche") then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.ScpFicheManageStems, cfg.ScpFicheManageAdmins)
end

--[[
Suppression / edition accreditation : SuperAdmin ou superviseur.
@param ply Player
@return boolean
]]
function LD_Intranet.CanEditScpFicheMeta(ply)
	if not LD_Intranet.IsModuleEnabled("scp_fiche") then return false end
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.ScpFicheEditStems, false)
end

--[[
Clearance joueur (soft-dep ld_docs).
@param ply Player
@return number
]]
function LD_Intranet.GetPlayerClearanceSafe(ply)
	if LD_Docs and LD_Docs.GetPlayerClearance then
		return tonumber(LD_Docs.GetPlayerClearance(ply)) or 0
	end
	return 0
end

