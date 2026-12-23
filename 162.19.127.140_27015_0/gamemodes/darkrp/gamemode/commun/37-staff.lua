-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/37-staff.lua











KAVEN.Staff = KAVEN.Staff or {}
local ST = KAVEN.Staff







ST.Rangs = {
	helper = true, dev = true, animateur = true, modotest = true, moderateur = true,
	admin = true, sadmin = true, gerant = true, responsable = true, fondateur = true, superadmin = true,


	["chef-animateur"] = true,

	modoplus = true,

	devassist = true,
}




ST.HautsGrades = { gerant = true, responsable = true, fondateur = true, superadmin = true }



function ST.Rang(p)
	if not (IsValid(p) and p:IsPlayer()) then return "user" end
	local V = KAVEN.VIP
	local g = (V and V.GroupeReel and V.GroupeReel(p)) or p:GetUserGroup() or "user"
	return string.lower(g)
end

function ST.EstStaff(p)
	if not (IsValid(p) and p:IsPlayer()) then return false end
	local g = ST.Rang(p)
	if ST.Rangs[g] then return true end
	if g == "user" or g == "vip" or g == "booster" then return false end
	local R = sam and sam.ranks
	return R ~= nil and isfunction(R.inherits_from) and R.inherits_from(g, "helper") == true
end

function ST.EstHautGrade(p)
	return IsValid(p) and p:IsPlayer() and ST.HautsGrades[ST.Rang(p)] == true
end

