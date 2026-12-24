-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_security_careers.lua
local I = LD_Intranet

I.NET_SECURITY_CAREERS = "LD_Intranet.SecurityCareers"
I.SecurityCareerGrades = {
	{ command = "mtf", label = "AIT" },
	{ command = "sgtmtf", label = "Sergent AIT" },
	{ command = "ltnmtf", label = "Lieutenant AIT" },
	{ command = "chefmtf", label = "CMD AIT" },
	{ command = "cs", label = "Directeur Sécurité" },
}

-- Renvoie la position hiérarchique du joueur (Player), ou nil hors filière.
function I.GetSecurityCareerGrade(ply)
	if not IsValid(ply) then return end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	if not job then return end
	for grade, entry in ipairs(I.SecurityCareerGrades) do
		if job.command == entry.command then return grade end
	end
end

-- Indique si le joueur (Player) occupe un poste avec des grades subordonnés.
function I.CanOpenSecurityCareers(ply)
	return I.IsModuleEnabled("security_careers") and (I.GetSecurityCareerGrade(ply) or 0) > 1
end

