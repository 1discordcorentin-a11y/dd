-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/sh_reseau.lua








KvnMairie = KvnMairie or {}
KvnMairie.Recevoir = KvnMairie.Recevoir or {}

KvnMairie.OP = {

	CANDIDATER = 1,
	RETIRER_CANDIDATURE = 2,
	VOTER = 3,
	ETAT_DEMANDE = 4,
	ORDI_FERMER = 10,
	ORDI_ACTION = 11,
	GUICHET_ENCAISSER = 20,
	GUICHET_FERMER = 21,

	ETAT = 100,
	ELECTION = 101,
	RESULTAT = 102,
	ORDI_OUVRIR = 110,
	ORDI_DONNEES = 111,
	ANNONCE = 120,
	GUICHET_OUVRIR = 130,
	ALERTE_GARDE = 140,
	RECU_IMPOT = 141,
}





function KvnMairie.Euros(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local signe = ""
	if s:sub(1, 1) == "-" then signe, s = "-", s:sub(2) end
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1\194\160%2") until k == 0
	return signe .. s .. "\194\160$"
end


function KvnMairie.Tronquer(s, max)
	local morceaux, n = {}, 0
	for c in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > max then break end
		morceaux[n] = c
	end
	return table.concat(morceaux)
end


function KvnMairie.Texte(v, max)
	if type(v) ~= "string" then return nil end
	v = string.gsub(string.sub(v, 1, max * 4), "[%z\1-\31\127]", " ")
	v = string.match(KvnMairie.Tronquer(v, max), "^%s*(.-)%s*$")
	if v == "" then return nil end
	return v
end


function KvnMairie.Entier(v, min, max)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	return math.Clamp(math.floor(v), min, max)
end


function KvnMairie.Duree(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s < 60 then return s .. " s" end
	local m, r = math.floor(s / 60), s % 60
	if m >= 60 then
		local h = math.floor(m / 60)
		m = m % 60
		return m > 0 and string.format("%d h %02d", h, m) or (h .. " h")
	end
	return r > 0 and (m .. " min " .. r .. " s") or (m .. " min")
end



local NOM = "kvn_mairie"
local ANTIFLOOD, JSON_MAX = 8, 65536
if SERVER then util.AddNetworkString(NOM) end

function KvnMairie.Envoyer(op, tbl, cible)
	local donnees = util.Compress(util.TableToJSON(tbl or {}) or "{}")
	if not donnees then return end
	if SERVER then
		if type(cible) == "table" and not cible.IsPlayer then
			local valides = {}
			for _, p in ipairs(cible) do
				if IsValid(p) then valides[#valides + 1] = p end
			end
			if #valides == 0 then return end
			cible = valides
		elseif cible ~= nil and not IsValid(cible) then
			return
		end
	end
	net.Start(NOM)
	net.WriteUInt(op, 8)
	net.WriteUInt(#donnees, 32)
	net.WriteData(donnees, #donnees)
	if CLIENT then
		net.SendToServer()
	elseif cible == nil then
		net.Broadcast()
	else
		net.Send(cible)
	end
end

net.Receive(NOM, function(len, ply)
	local max = JSON_MAX
	if SERVER then
		if not IsValid(ply) then return end
		local t = CurTime()
		local jetons = math.min(ANTIFLOOD, (ply.KvnMairieJetons or ANTIFLOOD) + (t - (ply.KvnMairieJetonsT or t)) * ANTIFLOOD)
		ply.KvnMairieJetonsT = t
		if jetons < 1 then ply.KvnMairieJetons = jetons return end
		ply.KvnMairieJetons = jetons - 1
		max = 4096
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if n <= 0 or n > max or n * 8 > len then return end


	if SERVER and not KvnMairie.Recevoir[op] then return end
	local json = util.Decompress(net.ReadData(n), max)
	if not json or #json > max then return end
	local tbl
	if SERVER then
		local lire = KAVEN and KAVEN.Net and KAVEN.Net.LireJson
		tbl = lire and lire(ply, json, max, NOM)
	else
		tbl = util.JSONToTable(json)
	end
	if type(tbl) ~= "table" then return end
	local f = KvnMairie.Recevoir[op]
	if not f then return end
	if SERVER then

		local ok, err = pcall(f, tbl, ply)
		if not ok then ErrorNoHalt("[Kaven Mairie] op " .. op .. " : " .. tostring(err) .. "\n") end
	else
		f(tbl, nil)
	end
end)

