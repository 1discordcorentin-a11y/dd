-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/sh_reseau.lua












KvnUrssaf = KvnUrssaf or {}
KvnUrssaf.Recevoir = KvnUrssaf.Recevoir or {}

KvnUrssaf.OP = {

	CONTROLER = 1,
	AVIS_CHOIX = 2,
	ENVELOPPE_DECISION = 3,
	SURLIGNER = 4,
	TAMPONNER = 5,
	CONTESTER = 6,
	SCELLER = 7,
	SUIVRE = 8,
	ETAT_DEMANDE = 9,

	CARRIERE = 100,
	DOSSIERS = 101,
	SUIVI = 102,
	CONTROLE = 110,
	ENVELOPPE = 111,
	RELEVE = 112,
	SURLIGNAGE = 113,
	VERDICT = 114,
	CONTESTATION = 115,
	FIN = 116,
	ANNONCE = 120,
	COMPTE = 130,
}





function KvnUrssaf.Euros(n)
	local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
	local signe = ""
	if string.sub(s, 1, 1) == "-" then signe, s = "-", string.sub(s, 2) end
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1\194\160%2") until k == 0
	return signe .. s .. "\194\160$"
end


function KvnUrssaf.Tronquer(s, max)
	local morceaux, n = {}, 0
	for c in string.gmatch(tostring(s or ""), "[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > max then break end
		morceaux[n] = c
	end
	return table.concat(morceaux)
end


function KvnUrssaf.Texte(v, max)
	if type(v) ~= "string" then return nil end
	v = string.gsub(string.sub(v, 1, max * 4), "[%z\1-\31\127]", " ")
	v = string.match(KvnUrssaf.Tronquer(v, max), "^%s*(.-)%s*$")
	if v == "" then return nil end
	return v
end


function KvnUrssaf.Entier(v, min, max)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	v = math.floor(v)
	if v < min then return min end
	if v > max then return max end
	return v
end


function KvnUrssaf.EntierStrict(v, min, max)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge or v ~= math.floor(v) then return nil end
	if v < min or v > max then return nil end
	return v
end


function KvnUrssaf.Duree(s)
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



local NOM = "kvn_urssaf"
local ANTIFLOOD, JSON_MAX = 8, 65536
if SERVER then util.AddNetworkString(NOM) end

function KvnUrssaf.Envoyer(op, tbl, cible)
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
		local jetons = math.min(ANTIFLOOD, (ply.KvnUrssafJetons or ANTIFLOOD) + (t - (ply.KvnUrssafJetonsT or t)) * ANTIFLOOD)
		ply.KvnUrssafJetonsT = t
		if jetons < 1 then ply.KvnUrssafJetons = jetons return end
		ply.KvnUrssafJetons = jetons - 1
		max = 2048
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if not op or not n or n <= 0 or n > max or n * 8 > len then return end


	if SERVER and not KvnUrssaf.Recevoir[op] then return end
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
	if SERVER then
		local f = KvnUrssaf.Recevoir[op]
		if not f then return end

		local ok, err = pcall(f, tbl, ply)
		if not ok then ErrorNoHalt("[Kaven URSSAF] op " .. op .. " : " .. tostring(err) .. "\n") end
	else
		KvnUrssaf.Reception(op, tbl)
	end
end)



if CLIENT then
	local OP = KvnUrssaf.OP
	KvnUrssaf.Etat = KvnUrssaf.Etat or {}


	local CHAMPS = {
		[OP.CARRIERE] = "carriere", [OP.DOSSIERS] = "dossiers", [OP.SUIVI] = "suivi", [OP.CONTROLE] = "controle",
		[OP.ENVELOPPE] = "enveloppe", [OP.RELEVE] = "releve", [OP.SURLIGNAGE] = "surlignage", [OP.VERDICT] = "verdict",
		[OP.CONTESTATION] = "contestation", [OP.FIN] = "fin", [OP.ANNONCE] = "annonce", [OP.COMPTE] = "compte",
	}

	local DU_CONTROLE = { "enveloppe", "releve", "surlignage", "verdict", "contestation", "fin" }

	function KvnUrssaf.Reception(op, t)
		local E = KvnUrssaf.Etat
		if op == OP.CONTROLE then
			if not E.controle or E.controle.id ~= t.id then
				for _, k in ipairs(DU_CONTROLE) do E[k] = nil end
			end
		elseif op == OP.FIN then

			E.controle, E.enveloppe, E.releve, E.surlignage = nil, nil, nil, nil
		elseif op == OP.DOSSIERS and E.suivi and t.suivi ~= E.suivi.id then
			E.suivi = nil
		end
		local champ = CHAMPS[op]
		if champ and op ~= OP.FIN then E[champ] = t end
		if op == OP.FIN then E.fin = t end
		local f = KvnUrssaf.Recevoir[op]
		if f then
			local ok, err = pcall(f, t, nil)
			if not ok then ErrorNoHalt("[Kaven URSSAF] réception " .. op .. " : " .. tostring(err) .. "\n") end
		end
		hook.Run("KvnUrssaf_Recu", op, t)
	end


	hook.Add("InitPostEntity", "KvnUrssaf_Demande", function()
		timer.Simple(1, function() KvnUrssaf.Envoyer(OP.ETAT_DEMANDE, {}) end)
	end)
end

