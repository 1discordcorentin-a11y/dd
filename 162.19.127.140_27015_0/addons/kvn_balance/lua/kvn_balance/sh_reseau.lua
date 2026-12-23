-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/sh_reseau.lua








KvnBalance = KvnBalance or {}
KvnBalance.Recevoir = KvnBalance.Recevoir or {}

KvnBalance.OP = {

	ACTION = 1,
	REJOINDRE = 2,
	ETAT_DEMANDE = 3,


	PAGE = 100,
	PAGE_FERMER = 101,
	MISSION = 102,
	INVITE = 103,
	FIN = 104,
	INDICE = 105,
	SON = 106,

	REPLIQUE = 107,
	CONTRAT = 108,
	TRANSFO = 109,
	ALERTE = 110,
	SMS = 111,
}



local NOM = "kvn_balance"
local ANTIFLOOD, JSON_MAX, JSON_MAX_CLIENT = 8, 131072, 1024
if SERVER then util.AddNetworkString(NOM) end

function KvnBalance.Envoyer(op, tbl, cible)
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
		local jetons = math.min(ANTIFLOOD, (ply.KvnBalJetons or ANTIFLOOD) + (t - (ply.KvnBalJetonsT or t)) * ANTIFLOOD)
		ply.KvnBalJetonsT = t
		if jetons < 1 then ply.KvnBalJetons = jetons return end
		ply.KvnBalJetons = jetons - 1
		max = JSON_MAX_CLIENT
	end
	local op = net.ReadUInt(8)
	local n = net.ReadUInt(32)
	if n <= 0 or n > max or n * 8 > len then return end
	local json = util.Decompress(net.ReadData(n), max)
	if not json or #json > max then return end
	local tbl = util.JSONToTable(json)
	if type(tbl) ~= "table" then return end
	local f = KvnBalance.Recevoir[op]
	if not f then return end
	local ok, err = pcall(f, tbl, SERVER and ply or nil)
	if not ok then ErrorNoHalt("[Kaven Balance] op " .. op .. " : " .. tostring(err) .. "\n") end
end)



function KvnBalance.Pos(v)
	if not v then return nil end
	return { x = math.floor(v.x + 0.5), y = math.floor(v.y + 0.5), z = math.floor(v.z + 0.5) }
end


function KvnBalance.Argent(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (n < 0 and "-" or "") .. string.TrimLeft(r) .. " $"
end


function KvnBalance.Duree(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

