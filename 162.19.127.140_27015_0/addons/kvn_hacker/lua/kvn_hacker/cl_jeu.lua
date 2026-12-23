-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/cl_jeu.lua









KvnHacker = KvnHacker or {}
local K = KvnHacker
local C = K.Config
local BF = K.BF
local OP, ISSUE = K.OP, K.ISSUE

K.UI = K.UI or {}
local U = K.UI

U.Jeu = nil
U.Scan = U.Scan or { delai = 0, recu = 0, appareils = {} }
U.Fin = nil
U.Signal = nil
U.Abandon = nil

local DUREE_FIN = 4.5

local function ti() return engine.TickInterval() end



local function pc() return K.PC end

function U.Zoom()
	local P = pc()
	return P and P.Zoom and P.Zoom() or 0
end
function U.PCOuvert()
	local P = pc()
	return P and P.Ouvert and P.Ouvert() == true
end




function U.Phase()
	if not U.PCOuvert() then return nil end
	if U.Jeu then return "piratage" end
	return "bureau"
end



function U.AvantFermer()
	if not U.Jeu then return true end
	local t = RealTime()
	if U.Abandon and t <= U.Abandon then
		U.Abandon = nil
		K.Envoyer(OP.ABANDON)
		return true
	end
	U.Abandon = t + 3
	if U.Son then U.Son("attention") end
	return false
end



local bureauDit = false
local function bureau(ouvert)
	if bureauDit == ouvert then return end
	bureauDit = ouvert
	K.Envoyer(OP.BUREAU, function() net.WriteBool(ouvert) end)
end

function U.Cibler(idx)
	if U.Jeu or not U.PCOuvert() then return end
	K.Envoyer(OP.CIBLER, function() net.WriteUInt(idx, 8) end)
	if U.Son then U.Son("clic") end
end




local function appliquer(j, tick, nouveau)
	local res, ecart = BF.Frapper(j.etat, tick)
	if not res then return end
	if nouveau then
		j.predits[tick] = res
		j.dernier = { res = res, t = RealTime(), k = res == "verrou" and j.etat.k - 1 or j.etat.k, ecart = ecart }
		if U.Retour then U.Retour(res, j) end
	end
	return res
end



function K.Frappe(ply, j, tick)
	if j.fini or not tick or tick <= 0 then return end
	if appliquer(j, tick, true) then j.attente[#j.attente + 1] = tick end
end



local recevoir = {}

recevoir[OP.SCAN] = function()
	local s = { delai = net.ReadUInt(12), recu = RealTime(), appareils = {} }
	for i = 1, net.ReadUInt(4) do
		s.appareils[i] = {
			idx = net.ReadUInt(8), nom = net.ReadString(), d = net.ReadUInt(11), cap = net.ReadUInt(8) * 360 / 256,
			raison = net.ReadUInt(K.BITS_RAISON), minutes = net.ReadUInt(6),
		}
	end
	U.Scan = s
end

recevoir[OP.SESSION] = function()
	local graine, depart = net.ReadUInt(32), net.ReadUInt(32)
	local idx, nom = net.ReadUInt(8), net.ReadString()
	local r = K.LireBF()
	U.Jeu = {
		etat = BF.Etat(graine, depart, r, ti()), r = r, cible = idx, nom = nom, depart = depart,
		recu = RealTime(), attente = {}, predits = {},
	}
	U.Fin, U.Signal, U.Abandon = nil, nil, nil
	bureauDit = false
	LocalPlayer().KvnHackEspace = nil
	if U.Son then U.Son("vpn") end
end

recevoir[OP.ETAT] = function()
	local res = net.ReadUInt(2) == 1 and "verrou" or "erreur"
	local tick, ecart = net.ReadUInt(32), net.ReadFloat()
	local k, debut, fin, erreurs = net.ReadUInt(4), net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(6)
	local j = U.Jeu
	if not j then return end

	local e = j.etat
	e.k, e.debut, e.fin, e.erreurs = k, debut, fin, erreurs
	if res == "verrou" then e.verrous[k - 1] = tick end
	if k > e.r.Colonnes then e.fini = "reussite" else e.fini = nil end



	local t1 = j.attente[1]
	local predit = t1 and j.predits[t1]
	if t1 then j.predits[t1] = nil end


	local reste = {}
	for i, t in ipairs(j.attente) do
		if i > 1 and t > tick then reste[#reste + 1] = t end
	end
	j.attente = reste
	for _, t in ipairs(reste) do appliquer(j, t, false) end

	if predit ~= res then
		j.dernier = { res = res, t = RealTime(), k = res == "verrou" and k - 1 or k, ecart = ecart, corrige = true }
		if U.Retour then U.Retour(res, j) end
	end
	j.predits[tick] = nil
end

recevoir[OP.SIGNAL] = function()
	local faible, grace = net.ReadBool(), net.ReadFloat()
	U.Signal = faible and { fin = RealTime() + grace } or nil
	if faible and U.Son then U.Son("signal") end
end

recevoir[OP.FIN] = function()
	local issue, gain = net.ReadUInt(4), net.ReadUInt(17)
	local j = U.Jeu
	U.Fin = { issue = issue, gain = gain, t = RealTime(), jeu = j }
	U.Jeu, U.Signal, U.Abandon = nil, nil, nil
	bureauDit = false
	if U.Son then
		if issue == ISSUE.REUSSITE then U.Son("reussite") elseif K.EstEchec(issue) then U.Son("echec") end
	end
end


U.Recevoir = recevoir

net.Receive(K.NET, function()
	local op = net.ReadUInt(K.BITS_OP)
	local f = recevoir[op]
	if f then f() end
end)




local curseur = false
local function poserCurseur(oui)
	if curseur == oui then return end
	curseur = oui
	gui.EnableScreenClicker(oui)
end

function U.EcranFin()
	return U.Fin ~= nil and RealTime() - U.Fin.t < DUREE_FIN
end

hook.Add("Think", "KvnHacker_Jeu", function()


	if U.Jeu and CurTime() > U.Jeu.etat.fin * engine.TickInterval() + 8 then
		U.Jeu, U.Signal, U.Abandon = nil, nil, nil
		bureauDit = false
	end
	local phase = U.Phase()
	if not phase then
		poserCurseur(false)
		bureau(false)
		if U.Fin and RealTime() - U.Fin.t >= DUREE_FIN then U.Fin = nil end
		return
	end
	local zoome = U.Zoom() >= 0.999
	poserCurseur(phase == "bureau" and zoome)
	bureau(phase == "bureau" and zoome and not U.EcranFin())
	if U.Abandon and RealTime() > U.Abandon then U.Abandon = nil end

	local j = U.Jeu
	if j and not j.etat.fini then
		local reste = j.etat.fin * engine.TickInterval() - CurTime()
		local s = math.ceil(reste)
		if reste > 0 and s <= 5 and s ~= j.alarme then
			j.alarme = s
			if U.Son then U.Son("alarme") end
		end
	end
end)



local ARMES = { invnext = true, invprev = true, lastinv = true }
hook.Add("PlayerBindPress", "KvnHacker_Armes", function(ply, bind, presse)
	if not U.Jeu or not presse then return end
	local b = string.lower(bind or "")
	if ARMES[b] or string.match(b, "^slot%d+$") then return true end
end)

