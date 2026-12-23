-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_reseau.lua














KvnGnTab = KvnGnTab or {}
local C = KvnGnTab.Config
local R = KvnGnTab.Reseau

timer.Remove("KvnGnTab_Attente")
timer.Remove("KvnGnTab_Suivre")

KvnGnTab.Moi = KvnGnTab.Moi or { service = false }
KvnGnTab.Positions = KvnGnTab.Positions or {}

local attente = {}
local ecoutes = {}
local ecoutesBrut = {}
local dernierId = 0
local suivi = false



local function decoder(json)
	if type(json) ~= "string" then return nil end
	local ok, t = pcall(util.JSONToTable, json, false, true)
	if ok and type(t) == "table" then return t end
	return nil
end


local function appeler(fn, a, b)
	local ok, err = pcall(fn, a, b)
	if not ok then MsgN("[Kaven Tablette GN] rappel : " .. tostring(err)) end
end


local function normaliserInter(e)
	if type(e) ~= "table" or e.id == nil then return nil end
	local par = {}
	for cle, a in pairs(type(e.agents) == "table" and e.agents or {}) do
		if type(a) == "table" then par[tostring(a.sid or cle)] = a end
	end
	e.agents = par
	e.colonnes = type(e.colonnes) == "table" and e.colonnes or {}
	for _, c in ipairs(e.colonnes) do
		c.membres = type(c.membres) == "table" and c.membres or {}
	end
	return e
end

local function poserMoi(m)
	if type(m) ~= "table" then m = { service = false } end
	m.service = m.service == true
	KvnGnTab.Moi = m
	if not m.service then
		KvnGnTab.Inter = nil
		KvnGnTab.Positions = {}
		suivi = false
		timer.Remove("KvnGnTab_Suivre")
	end
end

local function diffuser(nom, v, json)
	for _, fn in pairs(ecoutes[nom] or {}) do appeler(fn, v) end
	local bruts = ecoutesBrut[nom]
	if bruts and next(bruts) ~= nil then
		json = json or (v ~= nil and util.TableToJSON(v)) or "null"
		for _, fn in pairs(bruts) do appeler(fn, json) end
	end
end



local function veillerAttente()
	if timer.Exists("KvnGnTab_Attente") then return end
	timer.Create("KvnGnTab_Attente", 1, 0, function()
		local t = RealTime()
		for id, a in pairs(attente) do
			if a.fin < t then
				attente[id] = nil
				if a.rappel then appeler(a.rappel, false, "Le serveur ne répond pas. Réessaie.") end
			end
		end
		if next(attente) == nil then timer.Remove("KvnGnTab_Attente") end
	end)
end

local function envoyer(nom, json, rappel, brut)
	local num = R.NumeroDemande[nom]
	if not num then
		if rappel then appeler(rappel, false, "Demande inconnue.") end
		return false
	end
	if type(json) ~= "string" or json == "" then json = "{}" end
	if #json > C.DemandeMax then
		if rappel then appeler(rappel, false, "Texte trop long.") end
		return false
	end
	dernierId = dernierId % 65535 + 1
	attente[dernierId] = { rappel = rappel, brut = brut, fin = RealTime() + C.Attente, nom = nom }
	veillerAttente()
	net.Start(R.DEM)
	net.WriteUInt(dernierId, R.BITS_ID)
	net.WriteUInt(num, R.BITS_DEMANDE)
	net.WriteUInt(#json, R.BITS_LONGUEUR)
	net.WriteData(json, #json)
	net.SendToServer()
	return true
end

function KvnGnTab.Demander(nom, args, rappel)
	return envoyer(nom, util.TableToJSON(type(args) == "table" and args or {}) or "{}", rappel, false)
end

function KvnGnTab.DemanderBrut(nom, json, rappel)
	return envoyer(nom, json, rappel, true)
end

net.Receive(R.REP, function()
	local id = net.ReadUInt(R.BITS_ID)
	local ok = net.ReadBool()
	local json, message
	if ok then
		local n = net.ReadUInt(32)
		json = n > 0 and n <= 262144 and util.Decompress(net.ReadData(n), 4194304) or nil
		if not json then ok, message = false, "Réponse illisible." end
	else
		message = net.ReadString()
	end
	local a = attente[id]
	if not a then return end
	attente[id] = nil

	local t
	if ok and (not a.brut or a.nom == "init") then
		t = decoder(json)
		if not t then ok, message = false, "Réponse illisible." end
	end

	if ok and a.nom == "init" then
		poserMoi(t.moi)
		if KvnGnTab.Moi.service then KvnGnTab.Inter = normaliserInter(t.inter) end
	end
	if not a.rappel then return end
	if not ok then return appeler(a.rappel, false, message) end
	appeler(a.rappel, true, a.brut and json or t)
end)



function KvnGnTab.Ecouter(nom, cle, fn)
	ecoutes[nom] = ecoutes[nom] or {}
	ecoutes[nom][cle] = fn
end

function KvnGnTab.EcouterBrut(nom, cle, fn)
	ecoutesBrut[nom] = ecoutesBrut[nom] or {}
	ecoutesBrut[nom][cle] = fn
end

net.Receive(R.POU, function()
	local nom = R.Poussees[net.ReadUInt(R.BITS_POUSSEE)]
	local n = net.ReadUInt(32)
	if not nom or n <= 0 or n > 262144 then return end
	local json = util.Decompress(net.ReadData(n), 4194304)
	local t = decoder(json)
	if not t then return end
	local v = t.v

	local brut = "null"
	if v ~= nil and string.sub(json, 1, 5) == '{"v":' then brut = string.sub(json, 6, -2) elseif v ~= nil then brut = nil end

	if nom == "moi" then
		poserMoi(v)
		v = KvnGnTab.Moi
	elseif nom == "inter" then
		v = normaliserInter(v)
		KvnGnTab.Inter = v
		if not v then
			KvnGnTab.Positions = {}
			brut = "null"
		end
	end
	diffuser(nom, v, brut)
end)



net.Receive(R.POS, function()
	local n = net.ReadUInt(R.BITS_AGENTS)
	local t, par = CurTime(), {}
	for _ = 1, n do
		local sid = net.ReadString()
		local x, y, z = net.ReadInt(16), net.ReadInt(16), net.ReadInt(16)
		local cap = net.ReadUInt(R.BITS_CAP)
		if sid ~= "" then par[sid] = { x = x, y = y, z = z, cap = cap, t = t } end
	end

	if not suivi or not KvnGnTab.Inter then return end
	KvnGnTab.Positions = par
	diffuser("positions", par)
end)



function KvnGnTab.Suivre(oui)
	timer.Remove("KvnGnTab_Suivre")
	suivi = oui == true
	if suivi then
		KvnGnTab.Demander("inter.suivre", { oui = true })
		timer.Create("KvnGnTab_Suivre", math.max(2, C.Inter.suiviDuree * 0.4), 0, function()
			if not KvnGnTab.Moi.service then timer.Remove("KvnGnTab_Suivre") return end
			KvnGnTab.Demander("inter.suivre", { oui = true })
		end)
	else
		KvnGnTab.Demander("inter.suivre", { oui = false })
		KvnGnTab.Positions = {}
	end
end

