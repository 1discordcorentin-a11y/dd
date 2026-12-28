-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/shared/sh_main.lua
Aeris.Police.Notify = {Generic = 0, Error = 1, Hint = 3}

function Aeris.Police.GetGrade(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return 0 end
	if ply:GetCharacterType() ~= "trainer" then return 0 end

	return ply:GetNWInt("Aeris:PoliceGrade", 0)
end

function Aeris.Police.IsOfficer(ply)
	return Aeris.Police.GetGrade(ply) > 0
end

function Aeris.Police.IsOnDuty(ply)
	return Aeris.Police.IsOfficer(ply) and ply:GetNWBool("Aeris:PoliceDuty", false)
end

function Aeris.Police.Can(ply, sPermission)
	return Aeris.Police.GetGrade(ply) >= Aeris.Police.Config.Permissions[sPermission]
end

function Aeris.Police.GetGradeName(iGrade)
	return Aeris.Police.Config.Grades[iGrade] or "Civil"
end

function Aeris.Police.GetJailTime(ply)
	return math.max(0, math.ceil(ply:GetNWFloat("Aeris:PoliceJail", 0) - CurTime()))
end

