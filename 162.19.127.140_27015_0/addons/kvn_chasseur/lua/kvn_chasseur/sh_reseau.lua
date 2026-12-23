-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/sh_reseau.lua











KvnChasseur = KvnChasseur or {}
KvnChasseur.Recevoir = KvnChasseur.Recevoir or {}

KvnChasseur.OP = {

	MENU_DEMANDER = 1,
	ETAT_DEMANDE = 2,
	SUIVRE = 3,


	ETAT = 100,
	MENU = 101,
	PRISE = 102,
	PROMOTION = 103,
	PRIME = 110,
	INDICE = 111,
	SUIVI = 112,
	CHAT = 113,
}



local NOM = "kvn_chasseur"
local ANTIFLOOD, JSON_MAX, JSON_MAX_CLIENT = 8, 65536, 4096
if SERVER then util.AddNetworkString(NOM) end

function KvnChasseur.Envoyer(op, tbl, cible)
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
		local jetons = math.min(ANTIFLOOD, (ply.KvnChasJetons or ANTIFLOOD) + (t - (ply.KvnChasJetonsT or t)) * ANTIFLOOD)
		ply.KvnChasJetonsT = t
		if jetons < 1 then ply.KvnChasJetons = jetons return end
		ply.KvnChasJetons = jetons - 1
		max = JSON_MAX_CLIENT
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if n <= 0 or n > max or n * 8 > len then return end


	if SERVER and not KvnChasseur.Recevoir[op] then return end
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
	if CLIENT and op == KvnChasseur.OP.ETAT then KvnChasseur.DernierEtat = tbl end
	local f = KvnChasseur.Recevoir[op]
	if not f then return end
	if SERVER then

		local ok, err = pcall(f, tbl, ply)
		if not ok then ErrorNoHalt("[Kaven Chasseur] op " .. op .. " : " .. tostring(err) .. "\n") end
	else
		f(tbl, nil)
	end
end)


function KvnChasseur.Pos(v)
	if not v then return nil end
	return { x = math.floor(v.x + 0.5), y = math.floor(v.y + 0.5), z = math.floor(v.z + 0.5) }
end

