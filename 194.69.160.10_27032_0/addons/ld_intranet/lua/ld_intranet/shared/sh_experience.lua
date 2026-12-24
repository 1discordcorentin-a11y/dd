-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience.lua
-- LD Intranet · experiences recherche (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_EXP = "ld_intranet_exp"
LD_Intranet.NET_EXP_BOARD = "ld_intranet_exp_board"
LD_Intranet.ExperienceClassEMaxMinutes = 1440

-- color = {r,g,b} canonique serveur-wide (hub, boards, experiences, overlays)
LD_Intranet.ResearchDomains = {
	{ id = "bio", label = "Biologie", nw = "Sc_LVL_Bio", color = { r = 52, g = 168, b = 110 } },
	{ id = "chimie", label = "Chimie", nw = "Sc_LVL_Chimie", color = { r = 212, g = 140, b = 48 } },
	{ id = "num", label = "Numérique", nw = "Sc_LVL_Num", color = { r = 56, g = 148, b = 212 } },
	{ id = "phy", label = "Physique", nw = "Sc_LVL_Phy", color = { r = 148, g = 112, b = 212 } },
	{ id = "ing", label = "Ingénierie", nw = "Sc_LVL_Ing", color = { r = 200, g = 96, b = 72 } },
	{ id = "soc", label = "Social", nw = "Sc_LVL_Soc", color = { r = 200, g = 96, b = 148 } },
}

-- step = ordre pipeline (0 = hors parcours) ; hint = phrase courte UI
local approvalRequired = (LD_Intranet.Config or {}).ExperienceRequireProtocolApproval ~= false
LD_Intranet.ExperienceStatuses = {
	{ id = "draft", label = "Brouillon", step = 1, tone = "dim",
		hint = approvalRequired and "Rédigez le protocole, puis soumettez" or "Rédigez le protocole, puis publiez" },
	{ id = "review", label = approvalRequired and "Validation" or "À publier", step = approvalRequired and 2 or 1, tone = "warn",
		hint = approvalRequired and "En attente d'approbation hiérarchique" or "Le responsable peut publier directement" },
	{ id = "staffing", label = "Recrutement", step = approvalRequired and 3 or 2, tone = "teal",
		hint = "Affectez ou démarrez" },
	{ id = "live", label = "En cours", step = approvalRequired and 4 or 3, tone = "ok",
		hint = "Expérience en cours sur le terrain" },
	{ id = "paused", label = "En pause", step = 0, tone = "warn",
		hint = "Le responsable peut relancer le recrutement" },
	{ id = "awaiting_xp", label = "XP à valider", step = approvalRequired and 5 or 4, tone = "warn",
		hint = "Attente validation XP / fiche" },
	{ id = "needs_amend", label = "À corriger", step = 0, tone = "danger",
		hint = "Corrigez puis resoumettez" },
	{ id = "closed", label = "Terminée", step = 0, tone = "ok",
		hint = "Clôturée — XP distribuée" },
	{ id = "cancelled", label = "Annulée", step = 0, tone = "dim",
		hint = "Annulée — sans suite" },
}

--[[
True si command matche un stem (exact ou stem_*).
@param cmd string
@param stem string
@return boolean
]]
function LD_Intranet.JobStemMatch(cmd, stem)
	cmd = string.lower(string.Trim(tostring(cmd or "")))
	stem = string.lower(string.Trim(tostring(stem or "")))
	if cmd == "" or stem == "" then return false end
	if cmd == stem then return true end
	return string.sub(cmd, 1, #stem + 1) == (stem .. "_")
end

--[[
True si la commande job matche une liste de stems.
@param cmd string
@param stems table
@return boolean
]]
function LD_Intranet.JobMatchesStems(cmd, stems)
	if not istable(stems) then return false end
	for _, stem in ipairs(stems) do
		if LD_Intranet.JobStemMatch(cmd, stem) then return true end
	end
	return false
end

--[[
True si le joueur matche des stems (job.command).
@param ply Player
@param stems table
@return boolean
]]
function LD_Intranet.JobMatches(ply, stems)
	if not IsValid(ply) then return false end
	return LD_Intranet.JobMatchesStems(LD_Intranet.GetJobCommand(ply), stems)
end

--[[
@param domainId string
@return boolean
]]
function LD_Intranet.IsResearchDomain(domainId)
	domainId = string.lower(string.Trim(tostring(domainId or "")))
	for _, d in ipairs(LD_Intranet.ResearchDomains) do
		if d.id == domainId then return true end
	end
	return false
end

--[[
@param domainId string
@return table|nil
]]
function LD_Intranet.GetResearchDomain(domainId)
	domainId = string.lower(string.Trim(tostring(domainId or "")))
	for _, d in ipairs(LD_Intranet.ResearchDomains) do
		if d.id == domainId then return d end
	end
	return nil
end

--[[
Couleur canonique d'un domaine (meme partout sur le serveur).
@param domainId string
@return Color
]]
function LD_Intranet.GetResearchDomainColor(domainId)
	local d = LD_Intranet.GetResearchDomain(domainId)
	local c = d and d.color
	if istable(c) then
		return Color(
			math.Clamp(math.floor(tonumber(c.r) or 140), 0, 255),
			math.Clamp(math.floor(tonumber(c.g) or 148), 0, 255),
			math.Clamp(math.floor(tonumber(c.b) or 160), 0, 255)
		)
	end
	return Color(140, 148, 160)
end

--[[
@param domainId string
@return string NWInt key
]]
function LD_Intranet.DomainToNW(domainId)
	local d = LD_Intranet.GetResearchDomain(domainId)
	return d and d.nw or ""
end

--[[
@param statusId string
@return string label, string tone, string hint, number step
]]
function LD_Intranet.GetExperienceStatusInfo(statusId)
	statusId = string.lower(string.Trim(tostring(statusId or "")))
	for _, s in ipairs(LD_Intranet.ExperienceStatuses) do
		if s.id == statusId then
			return s.label or statusId, s.tone or "dim", s.hint or "", tonumber(s.step) or 0
		end
	end
	return statusId ~= "" and statusId or "—", "dim", "", 0
end

--[[
Risk / review tier depuis clearance.
@param clearance number
@return string riskTier, string reviewMode
]]
function LD_Intranet.ExperienceTierFromClearance(clearance)
	local cfg = LD_Intranet.Config or {}
	clearance = math.Clamp(math.floor(tonumber(clearance) or 0), 0, 5)
	local fastMax = math.floor(tonumber(cfg.ExperienceFastTrackMaxClearance) or 2)
	local stdMax = math.floor(tonumber(cfg.ExperienceStandardMaxClearance) or 3)
	if clearance <= fastMax then
		return "low", "auto"
	elseif clearance <= stdMax then
		return "std", "standard"
	end
	return "high", "strict"
end

--[[
Peut creer / editer lead une experience.
@param ply Player
@return boolean
]]
function LD_Intranet.CanCreateExperience(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local cfg = LD_Intranet.Config or {}
	if LD_Intranet.JobMatches(ply, cfg.ExperienceAssistStems) then return false end
	return LD_Intranet.JobMatches(ply, cfg.ExperienceCreateStems)
end

--[[
Peut participer comme scientifique (assistant inclus).
@param ply Player
@return boolean
]]
function LD_Intranet.CanJoinExperienceScience(ply)
	if not IsValid(ply) then return false end
	local cfg = LD_Intranet.Config or {}
	if LD_Intranet.JobMatches(ply, cfg.ExperienceCreateStems) then return true end
	if LD_Intranet.JobMatches(ply, cfg.ExperienceAssistStems) then return true end
	local _, cat = LD_Intranet.GetJobMeta(ply)
	return cat == (cfg.ExperienceScienceCategory or "Scientifique")
end

--[[
Classe D eligible file d'attente.
@param ply Player
@return boolean
]]
function LD_Intranet.IsExperienceClassD(ply)
	if not IsValid(ply) then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.JobMatches(ply, cfg.ExperienceClassDStems)
end

-- Rôle d'affectation correspondant au métier actuel du joueur.
-- @param ply Player
-- @return string|nil
function LD_Intranet.GetExperienceParticipantRole(ply)
	if LD_Intranet.IsExperienceClassD(ply) then return "class_d" end
	if LD_Intranet.IsSquadEligible(ply) then return "guard" end
	if LD_Intranet.CanJoinExperienceScience(ply) then return "scientist" end
end

--[[
Garde / secu pouvant appeler et valider le placement des Classes D sur une XP.
(Managers escouade, categorie Securite, ou SA.)
@param ply Player
@return boolean
]]
function LD_Intranet.CanStaffExperienceD(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	if LD_Intranet.CanManageSquads and LD_Intranet.CanManageSquads(ply) then return true end
	local cfg = LD_Intranet.Config or {}
	local _, cat = LD_Intranet.GetJobMeta(ply)
	return cat == (cfg.SquadJobCategory or "Sécurité")
end

--[[
Validateur protocole / fiche (stems + admin flag ; niveau domaine verifie cote serveur).
@param ply Player
@return boolean
]]
function LD_Intranet.CanValidateExperienceJob(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local cfg = LD_Intranet.Config or {}
	if cfg.ExperienceValidateAdmins and ply:IsAdmin() then return true end
	return LD_Intranet.JobMatches(ply, cfg.ExperienceValidateStems)
		or LD_Intranet.JobMatches(ply, cfg.ExperienceStrictStems)
end

-- Generateur + pools: sh_experience_protocols*.lua (banques scp_01..06 + generateur)


