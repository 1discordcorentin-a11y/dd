-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_reseau.lua






KvnTueur = KvnTueur or {}
KvnTueur.Derniere = KvnTueur.Derniere or {}

local R = KvnTueur.Reseau
local attentes = {}
local prochain = 0

function KvnTueur.Demander(nom, args, rappel)
	local num = R.NumeroDemande[nom]
	if not num then
		if rappel then rappel(false, "Demande inconnue.") end
		return
	end
	local ok, json = pcall(util.TableToJSON, args or {})
	if not ok or not json then json = "{}" end
	if #json > R.LONGUEUR_MAX then
		if rappel then rappel(false, "Trop long.") end
		return
	end
	prochain = (prochain + 1) % 65536
	attentes[prochain] = { rappel = rappel, t = RealTime() }
	net.Start(R.DEM)
	net.WriteUInt(prochain, R.BITS_ID)
	net.WriteUInt(num, R.BITS_DEMANDE)
	net.WriteUInt(#json, R.BITS_LONGUEUR)
	if #json > 0 then net.WriteData(json, #json) end
	net.SendToServer()
end

local function lireJSON()
	local n = net.ReadUInt(32)

	if n <= 0 or n > R.CHARGE_MAX then return {} end
	local z = net.ReadData(n)
	local json = util.Decompress(z, 1000000)
	if not json then return {} end
	local ok, t = pcall(util.JSONToTable, json)
	return ok and istable(t) and t or {}
end

net.Receive(R.REP, function()
	local id = net.ReadUInt(R.BITS_ID)
	local ok = net.ReadBool()
	local donnees = ok and lireJSON() or net.ReadString()
	local a = attentes[id]
	attentes[id] = nil
	if a and a.rappel then
		local okR, err = pcall(a.rappel, ok, donnees)
		if not okR then ErrorNoHalt("[kvn_tueur] rappel : " .. tostring(err) .. "\n") end
	end
end)

net.Receive(R.POU, function()
	local nom = R.Poussees[net.ReadUInt(R.BITS_POUSSEE)]
	local donnees = lireJSON()
	if not nom then return end
	KvnTueur.Derniere[nom] = donnees
	hook.Run("KvnTueur_Poussee", nom, donnees)
end)


timer.Create("KvnTueur_Attentes", 5, 0, function()
	local t = RealTime()
	for id, a in pairs(attentes) do
		if t - a.t > 20 then
			attentes[id] = nil
			if a.rappel then pcall(a.rappel, false, "Le serveur ne répond pas.") end
		end
	end
end)

