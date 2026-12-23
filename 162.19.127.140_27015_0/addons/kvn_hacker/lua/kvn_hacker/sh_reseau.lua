-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/sh_reseau.lua





KvnHacker = KvnHacker or {}
local K = KvnHacker

K.NET = "kvn_hacker"

K.OP = {

	BUREAU = 1,
	CIBLER = 2,
	ABANDON = 3,

	SCAN = 10,
	SESSION = 11,
	ETAT = 12,
	SIGNAL = 13,
	FIN = 14,

	TRACE = 20,
	TRACE_FIN = 21,

	VIBRATION = 30,
}
K.BITS_OP = 5


K.ISSUE = {
	REUSSITE = 1,
	VPN = 2, SIGNAL = 3, ABANDON = 4,
	MORT = 5, MENOTTES = 6, ARRESTATION = 7,
	CIBLE_PARTIE = 8,
	DECONNEXION = 9,
}
function K.EstEchec(issue) return issue == K.ISSUE.VPN or issue == K.ISSUE.SIGNAL or issue == K.ISSUE.ABANDON end


K.RAISON = {
	OK = 0, STAFF = 1, INACTIF = 2, ZONE_SURE = 3, A_TERRE = 4, MENOTTE = 5, CELLULE = 6, HORS_RESEAU = 7,
	PROTEGE = 8, CIBLE = 9,
}
K.BITS_RAISON = 4

if SERVER then util.AddNetworkString(K.NET) end


function K.Envoyer(op, ecrire, cible)
	net.Start(K.NET)
	net.WriteUInt(op, K.BITS_OP)
	if ecrire then ecrire() end
	if SERVER then
		if cible then net.Send(cible) else net.Broadcast() end
	else
		net.SendToServer()
	end
end



local CLES_BF = { "Boucle", "Viseur", "PremierMin", "PremierMax", "Pause", "VPN", "Penalite", "Annonce" }



function K.EcrireBF(r)
	net.WriteUInt(r.Colonnes, 4)
	for k = 1, r.Colonnes do net.WriteDouble(r.Vitesses[k]) end
	for _, cle in ipairs(CLES_BF) do net.WriteDouble(r[cle]) end
end

function K.LireBF()
	local r = { Colonnes = math.Clamp(net.ReadUInt(4), 1, 12), Vitesses = {} }
	for k = 1, r.Colonnes do r.Vitesses[k] = net.ReadDouble() end
	for _, cle in ipairs(CLES_BF) do r[cle] = net.ReadDouble() end
	r.Boucle = math.Clamp(math.floor(r.Boucle + 0.5), 4, 40)
	return r
end

