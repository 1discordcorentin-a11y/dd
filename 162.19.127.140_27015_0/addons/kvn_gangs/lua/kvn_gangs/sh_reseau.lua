-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/sh_reseau.lua













KvnGangs = KvnGangs or {}
local G = KvnGangs
G.Recevoir = G.Recevoir or {}

G.OP = {

	OUVRIR = 1,
	FERMER = 2,
	DECLARER = 3,
	REPONDRE_GUERRE = 4,
	ANNULER_DEMANDE = 5,
	PAIX = 6,
	REPONDRE_PAIX = 7,
	REPONDRE_CASSE = 8,
	ETAT_DEMANDE = 9,

	STAFF_OUVRIR = 20,
	STAFF_LIEU_POSER = 21,
	STAFF_LIEU_RETIRER = 22,
	STAFF_LIEU_ALLER = 23,
	STAFF_LIEU_ESSAYER = 24,
	STAFF_GUERRE_FIN = 25,
	STAFF_CASSE_FIN = 26,
	STAFF_PORTE_DEMANDE = 27,


	GUERRE = 100,
	CASSE = 101,
	CHAT = 102,
	PAGES = 110,
	PAGE_MAJ = 111,
	STAFF = 120,
	STAFF_PORTE = 121,


	MALLETTE = 130,
	MALLETTE_PORTEUR = 131,
}

local NOM = "kvn_gangs"
local JSON_MAX, JSON_MAX_CLIENT = 60000, 2048
local JSON_JOUEUR = 4096
if SERVER then util.AddNetworkString(NOM) end

function G.Envoyer(op, tbl, cible)
	if SERVER then
		if type(cible) == "table" and not cible.IsPlayer then
			local valides = {}
			for _, p in ipairs(cible) do
				if IsValid(p) and p:IsPlayer() and not p:IsBot() then valides[#valides + 1] = p end
			end
			if #valides == 0 then return end
			cible = valides
		elseif cible ~= nil then
			if not IsValid(cible) or cible:IsBot() then return end
		end
	end
	local donnees = util.Compress(util.TableToJSON(tbl or {}) or "{}")
	if not donnees then return end
	if #donnees > (SERVER and JSON_MAX or JSON_MAX_CLIENT) then
		ErrorNoHalt("[Kaven Gangs] message " .. op .. " trop gros (" .. #donnees .. " octets), pas envoyé\n")
		return
	end
	net.Start(NOM)
	net.WriteUInt(op, 8)
	net.WriteUInt(#donnees, 16)
	net.WriteData(donnees, #donnees)
	if CLIENT then
		net.SendToServer()
	elseif cible == nil then
		net.Broadcast()
	else
		net.Send(cible)
	end
end

local seaux = {}
if SERVER then
	hook.Add("PlayerDisconnected", "KvnGangs_Seau", function(ply) seaux[ply] = nil end)
end

net.Receive(NOM, function(longueur, ply)
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(16)
	if SERVER then
		if not IsValid(ply) then return end

		local s = seaux[ply]
		local t = SysTime()
		if not s then s = { jetons = 16, t = t } seaux[ply] = s end
		s.jetons = math.min(16, s.jetons + (t - s.t) * 8)
		s.t = t
		if s.jetons < 1 then return end
		s.jetons = s.jetons - 1
		if n <= 0 or n > JSON_MAX_CLIENT then return end

		if not G.Recevoir[op] then return end
	elseif n <= 0 or n > JSON_MAX then
		return
	end
	local brut = net.ReadData(n)
	local json = brut and util.Decompress(brut, SERVER and JSON_JOUEUR or 400000)
	local tbl
	if SERVER then


		local lire = KAVEN and KAVEN.Net and KAVEN.Net.LireJson
		tbl = json and lire and lire(ply, json, JSON_JOUEUR, NOM)
	else
		tbl = json and util.JSONToTable(json)
	end
	if not istable(tbl) then return end
	local f = G.Recevoir[op]
	if not f then return end
	local ok, err = pcall(f, tbl, SERVER and ply or nil)
	if not ok then ErrorNoHalt("[Kaven Gangs] réception " .. op .. " : " .. tostring(err) .. "\n") end
end)

