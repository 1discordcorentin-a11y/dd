-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/38-faim.lua






































KAVEN.Faim = KAVEN.Faim or {}
local F = KAVEN.Faim

F.Max = 100

F.Duree = 7200
F.Pas = 12
F.VieMin = 10
F.VieParPas = 1
F.Alerte = 25




F.Autre = 20



F.NW = "kvn_faim"
F.NW_ACTIVE = "kvn_faim_on"


function F.Valeur(ply)
	return IsValid(ply) and ply:GetNW2Int(F.NW, F.Max) or F.Max
end


function F.Active()
	return GetGlobal2Bool(F.NW_ACTIVE, false)
end

local function estStaff(ply)
	return TEAM_STAFF ~= nil and ply:Team() == TEAM_STAFF
end

local function estAFK(ply)
	return TEAM_AFK ~= nil and ply:Team() == TEAM_AFK
end


function F.Figee(ply)
	if not IsValid(ply) or ply:IsBot() or not ply:Alive() then return true end
	if estStaff(ply) or estAFK(ply) then return true end
	if ply.isArrested and ply:isArrested() then return true end
	if (KvnPolice and KvnPolice.EstMenotte and KvnPolice.EstMenotte(ply)) or ply:GetNWBool("BES_TASERED", false) then return true end
	if KvnCombat and isfunction(KvnCombat.DansUnCombat) and KvnCombat.DansUnCombat(ply) then return true end
	return false
end




function F.Visible(ply)
	if not F.Active() or not IsValid(ply) or ply:IsBot() then return false end
	if estAFK(ply) then return false end
	return true
end

