-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_research_board.lua
-- LD Intranet · classements XP recherche (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_RESEARCH_BOARD = "ld_intranet_research_board"

-- Les codes de métiers Chimie et Ingénierie diffèrent des identifiants XP.
local meritDomains = {
	bio = "bio", chm = "chimie", num = "num",
	phy = "phy", eng = "ing", soc = "soc",
}

-- Domaine dans lequel le métier courant peut attribuer de l'XP au mérite.
-- @param ply Player
-- @return string|nil "all", identifiant du domaine ou nil
function LD_Intranet.GetResearchMeritScope(ply)
	local cmd = LD_Intranet.GetJobCommand(ply)
	if cmd == "superviseur" then return "all" end
	local division, grade = string.match(cmd, "^sci_(%a+)_(0[789])$")
	return grade and meritDomains[division] or nil
end

-- Un autre membre du département scientifique connecté, assistant inclus.
-- @param ply Player auteur
-- @param target Player bénéficiaire
-- @return boolean
function LD_Intranet.CanReceiveResearchMerit(ply, target)
	if not IsValid(target) or not target:IsPlayer() or target:IsBot() or target == ply then return false end
	local _, category = LD_Intranet.GetJobMeta(target)
	return category == (LD_Intranet.Config.ExperienceScienceCategory or "Scientifique")
end

