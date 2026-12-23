-- oink.industries
-- lua source: addons/kvn_accueil/lua/kvn_accueil/cl_accueil.lua


local E = KvnAccueil.Ecran


local function lancer()
	if KvnAccueil.Lance then return end
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	KvnAccueil.Lance = true
	E.Demarrer()
end



hook.Add("InitPostEntity", "kvn_accueil", function() lancer() end)
timer.Create("kvn_accueil_demarrage", 0.5, 0, function()
	if KvnAccueil.Lance then timer.Remove("kvn_accueil_demarrage") return end
	local lp = LocalPlayer()
	if IsValid(lp) then lancer() end
end)




hook.Remove("ShutDown", "kvn_accueil")

net.Receive("kvn_accueil", function()
	local op = net.ReadUInt(3)
	if op == 5 then

		if E.Actif() then return end
		KvnAccueil.Lance = true
		E.Demarrer()
	end
end)










local attente = {}
local finArrivee = -math.huge
local function enArrivee()
	local A, P = KvnAccueil.Ecran, KvnPerso and KvnPerso.Ecran
	if not KvnAccueil.Lance or (A and A.Actif and A.Actif()) or (P and P.Actif and P.Actif()) then
		finArrivee = RealTime()
		return true
	end
	return RealTime() - finArrivee < 3
end
KvnAccueil.EnArrivee = enArrivee

function KvnAccueil.ApresArrivee(nom, f)
	if not isfunction(f) then return end
	attente[#attente + 1] = { nom = tostring(nom), f = f, t = RealTime() }
	if timer.Exists("KvnAccueil_ApresArrivee") then return end

	local derniere = -math.huge
	timer.Create("KvnAccueil_ApresArrivee", 0.25, 0, function()
		local t = attente[1]
		if not t then timer.Remove("KvnAccueil_ApresArrivee") return end
		if enArrivee() and RealTime() - t.t < 90 then return end
		if RealTime() - derniere < 1 then return end
		derniere = RealTime()
		table.remove(attente, 1)
		local ok, err = pcall(t.f)
		if not ok then ErrorNoHalt("[kvn_accueil] après l'arrivée (" .. t.nom .. ") : " .. tostring(err) .. "\n") end
	end)
end

