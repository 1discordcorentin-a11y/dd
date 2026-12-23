-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/35-staff-defib.lua














local function enService(ply)
	return IsValid(ply) and TEAM_STAFF ~= nil and ply:Team() == TEAM_STAFF
end

local function poser()
	local M = KvnMort
	if not (istable(M) and isfunction(M.EstMedecin) and isfunction(M.NombreMedecins)) then return false end

	if M.EstMedecin == M.KavenEstMedecin then return true end

	local estMedecin = M.EstMedecin
	M.EstMedecin = function(ply, ...)
		if enService(ply) then return true end
		return estMedecin(ply, ...)
	end
	M.KavenEstMedecin = M.EstMedecin


	M.NombreMedecins = function(sauf)
		local n = 0
		for _, p in player.Iterator() do
			if p ~= sauf and estMedecin(p) then n = n + 1 end
		end
		return n
	end

	if SERVER and isfunction(M.Choc) then
		local choc = M.Choc
		M.Choc = function(med, v, ...)
			local C = M.Config
			if not (enService(med) and istable(C)) then return choc(med, v, ...) end
			local prime = C.Prime
			C.Prime = 0
			local ok, r = pcall(choc, med, v, ...)
			C.Prime = prime
			if not ok then ErrorNoHalt("[KAVEN] defibrillateur du staff : " .. tostring(r) .. "\n") return false end
			return r
		end
	end
	return true
end

if not poser() then
	hook.Add("InitPostEntity", "kaven_staff_defib", function() poser() end)
end

