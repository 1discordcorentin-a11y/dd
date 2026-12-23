-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_squad.lua
-- LD Intranet · escouades securite (shared) · .cursor/DESIGN_NET.md
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_SQUAD = "ld_intranet_squad"

--[[
Statuts connus (config ou defaut).
@return table { {id, label, tone}, ... }
]]
function LD_Intranet.GetSquadStatuses()
	local cfg = LD_Intranet.Config or {}
	local list = cfg.SquadStatuses
	if istable(list) and #list > 0 then return list end
	return {
		{ id = "ready", label = "Disponible", tone = "ok" },
		{ id = "patrol", label = "Patrouille", tone = "teal" },
		{ id = "response", label = "Intervention", tone = "warn" },
		{ id = "standby", label = "Stand-by", tone = "standby" },
		{ id = "offline", label = "Hors service", tone = "dim" },
	}
end

--[[
True si statusId est un statut valide.
@param statusId string
@return boolean
]]
function LD_Intranet.IsSquadStatus(statusId)
	statusId = string.lower(string.Trim(tostring(statusId or "")))
	for _, s in ipairs(LD_Intranet.GetSquadStatuses()) do
		if s.id == statusId then return true end
	end
	return false
end

--[[
Libelle + tone d'un statut.
@param statusId string
@return string label, string tone
]]
function LD_Intranet.GetSquadStatusInfo(statusId)
	statusId = string.lower(string.Trim(tostring(statusId or "")))
	for _, s in ipairs(LD_Intranet.GetSquadStatuses()) do
		if s.id == statusId then
			return s.label or statusId, s.tone or "dim"
		end
	end
	return statusId ~= "" and statusId or "—", "dim"
end

--[[
Commande DarkRP / categorie job (shared-safe).
@param ply Player
@return string command, string category
]]
function LD_Intranet.GetJobMeta(ply)
	if not IsValid(ply) then return "", "" end
	local t = ply:Team()
	local job = RPExtraTeams and RPExtraTeams[t]
	if not istable(job) then return "", "" end
	return tostring(job.command or ""), tostring(job.category or "")
end

--[[
Joueur eligible a etre assigne a une escouade (job Securite).
@param ply Player
@return boolean
]]
function LD_Intranet.IsSquadEligible(ply)
	if not IsValid(ply) then return false end
	local _, cat = LD_Intranet.GetJobMeta(ply)
	local want = (LD_Intranet.Config and LD_Intranet.Config.SquadJobCategory) or "Sécurité"
	return cat == want
end

--[[
Autorise creation / edition / affectation des escouades.
@param ply Player
@return boolean
]]
function LD_Intranet.CanManageSquads(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local cfg = LD_Intranet.Config or {}
	if cfg.SquadManageAdmins and ply:IsAdmin() then return true end
	local cmd = LD_Intranet.GetJobCommand(ply)
	local allow = cfg.SquadManageCommands
	return istable(allow) and allow[cmd] == true
end

