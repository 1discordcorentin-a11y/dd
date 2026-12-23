-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/sh_reseau.lua









KvnCombat = KvnCombat or {}
KvnCombat.Recevoir = KvnCombat.Recevoir or {}

KvnCombat.OP = {

	ETAT_DEMANDE = 1,
	APPLI = 2,
	PARIER = 3,
	REPONDRE = 4,
	REGARDE = 5,
	PREVENIR = 6,
	ORGA_DEMANDE = 10,
	ORGA_LANCER = 11,
	ORGA_ANNULER = 12,


	ETAT = 100,
	DIRECT = 101,
	RETOUR = 102,
	ORGA = 103,
	MOMENT = 104,
	GESTE = 105,
	RING = 106,
}



local NOM = "kvn_combat"
local ANTIFLOOD, JSON_MAX, JSON_MAX_CLIENT = 8, 65536, 4096
if SERVER then util.AddNetworkString(NOM) end

function KvnCombat.Envoyer(op, tbl, cible)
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
		local jetons = math.min(ANTIFLOOD, (ply.KvnCombatJetons or ANTIFLOOD) + (t - (ply.KvnCombatJetonsT or t)) * ANTIFLOOD)
		ply.KvnCombatJetonsT = t
		if jetons < 1 then ply.KvnCombatJetons = jetons return end
		ply.KvnCombatJetons = jetons - 1
		max = JSON_MAX_CLIENT

		if not (KvnCombat.Ring and KvnCombat.Ring()) then return end
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if n <= 0 or n > max or n * 8 > len then return end


	if SERVER and not KvnCombat.Recevoir[op] then return end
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
	local f = KvnCombat.Recevoir[op]
	if not f then return end

	local ok, err = pcall(f, tbl, SERVER and ply or nil)
	if not ok then ErrorNoHalt("[Kaven Combat] op " .. tostring(op) .. " : " .. tostring(err) .. "\n") end
end)

