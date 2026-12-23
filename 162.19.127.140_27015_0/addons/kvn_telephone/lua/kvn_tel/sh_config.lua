-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/sh_config.lua







KvnTel = KvnTel or {}
KvnTel.Recevoir = KvnTel.Recevoir or {}

local C = {
	Arme = "kvn_telephone",

	MessageMax = 280,
	NomContactMax = 32,
	ContactsMax = 200,
	MessagesParConversation = 100,
	MessagesDansEtat = 30,
	JoursMessages = 7,

	DistanceDonner = 150,
	DelaiProposition = 60,
	DelaiBanque = 5,

	AntiFlood = 8,
	JsonMax = 16384,
	JsonJoueur = 4096,




	JsonMaxClient = 262144,
	EtatJsonMax = 200000,
	EtatCompresseMax = 60000,


	AppelSonnerie = 30,
	AppelCadence = 2,
	AppelMemeNumero = 10,
	AppelsJournal = 40,
	AppelsGardes = 200,
	JoursAppels = 30,
}
KvnTel.Config = C


KvnTel.Applis = { messages = true, contacts = true, pressing = true, plans = true, systeme = true, urssaf = true, police = true, primes = true }

KvnTel.Applis.combat = true

KvnTel.Applis.telephone = true

KvnTel.OP = {

	DEMANDE_ETAT = 1,
	MSG_ENVOYER = 2,
	CONTACT_AJOUTER = 3,
	CONTACT_SUPPR = 4,
	DONNER_NUMERO = 5,
	PARTAGER_POSITION = 6,
	CONV_LUE = 7,
	REPONSE_NUMERO = 8,
	DEMANDE_BANQUE = 9,
	ACTION = 10,

	APPEL_LANCER = 11,
	APPEL_REPONDRE = 12,
	APPEL_RACCROCHER = 13,
	APPEL_JOURNAL = 14,

	ETAT = 101,
	MSG = 102,
	NOTIF = 103,
	PROPOSITION_NUMERO = 104,
	CONTACTS = 105,
	BANQUE = 106,
	PAGE = 107,
	APPEL = 108,
	APPELS = 109,
}




function KvnTel.Tronquer(s, max)
	local morceaux, n = {}, 0
	for c in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
		n = n + 1
		if n > max then break end
		morceaux[n] = c
	end
	return table.concat(morceaux)
end



function KvnTel.Texte(v, max, lignes)
	if type(v) ~= "string" then return nil end
	v = string.sub(v, 1, max * 4)
	if lignes then
		v = string.gsub(v, "\r", "")
		v = string.gsub(v, "[%z\1-\9\11-\31\127]", " ")
		v = string.gsub(v, "\n\n\n+", "\n\n")
	else
		v = string.gsub(v, "[%z\1-\31\127]", " ")
	end
	v = KvnTel.Tronquer(v, max)
	v = string.match(v, "^%s*(.-)%s*$")
	if v == "" then return nil end
	return v
end


function KvnTel.NormaliserNumero(v)
	if type(v) ~= "string" and type(v) ~= "number" then return nil end
	v = string.gsub(tostring(v), "[%s%.%-]", "")
	if string.match(v, "^0[67]%d%d%d%d%d%d%d%d$") then return v end
	return nil
end


function KvnTel.FormaterNumero(n)
	if type(n) ~= "string" or #n ~= 10 then return tostring(n or "") end
	return n:sub(1, 2) .. " " .. n:sub(3, 4) .. " " .. n:sub(5, 6) .. " " .. n:sub(7, 8) .. " " .. n:sub(9, 10)
end



local NOM = "kvn_tel"
if SERVER then util.AddNetworkString(NOM) end

function KvnTel.Envoyer(op, tbl, cible)
	local json = util.TableToJSON(tbl or {}) or "{}"
	local donnees = util.Compress(json)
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
	if SERVER then
		if not IsValid(ply) then return end

		local t = CurTime()
		local jetons = math.min(C.AntiFlood, (ply.KvnTelJetons or C.AntiFlood) + (t - (ply.KvnTelJetonsT or t)) * C.AntiFlood)
		ply.KvnTelJetonsT = t
		if jetons < 1 then ply.KvnTelJetons = jetons return end
		ply.KvnTelJetons = jetons - 1
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)

	local max = SERVER and C.JsonMax or (C.JsonMaxClient or C.JsonMax)
	if n <= 0 or n > max or n * 8 > len then return end
	local f = KvnTel.Recevoir[op]


	if SERVER then
		if not f then return end
		max = C.JsonJoueur
	end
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
	if f then f(tbl, SERVER and ply or nil) end
end)

