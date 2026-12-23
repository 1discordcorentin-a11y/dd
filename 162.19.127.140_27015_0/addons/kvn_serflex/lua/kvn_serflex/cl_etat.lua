-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_etat.lua


local S = KvnSerflex
local M, A = S.M, S.A

S.Lies = S.Lies or {}
S.MesuresLues = S.MesuresLues or {}
S.Mots = S.Mots or {}



function S.Demander(acte, otage)
	net.Start(S.Message)
		net.WriteUInt(acte, 4)
		if IsValid(otage) then net.WriteUInt(otage:UserID(), 16) end
	net.SendToServer()
end

function S.DemanderVol(otage, classe)
	if not IsValid(otage) then return end
	net.Start(S.Message)
		net.WriteUInt(A.VOLER, 4)
		net.WriteUInt(otage:UserID(), 16)
		net.WriteString(classe)
	net.SendToServer()
end

function S.DemanderEssai(reussi)
	net.Start(S.Message)
		net.WriteUInt(A.DEBATTRE, 4)
		net.WriteBool(reussi == true)
	net.SendToServer()
end

function S.JouerUI(son) surface.PlaySound(son) end




local function lire(d)
	local i = 2
	local function n()
		local a, b = string.byte(d, i, i + 1)
		i = i + 2
		local v = (a or 0) + (b or 0) * 256
		if v >= 32768 then v = v - 65536 end
		return v / 1000
	end
	local quoi = string.byte(d, 1) or 0
	local m = {}
	if bit.band(quoi, 1) ~= 0 then
		m.g = { v = Vector(n(), n(), n()), r = n() }
		m.d = { v = Vector(n(), n(), n()), r = n() }
	end
	if bit.band(quoi, 2) ~= 0 then
		m.baillon = {}
		for k = 1, 96 do m.baillon[k] = { r = Vector(n(), n(), n()), t = Vector(n(), n(), n()) } end
	end
	if bit.band(quoi, 4) ~= 0 then
		m.bandeau = {}
		for k = 1, 72 do m.bandeau[k] = Vector(n(), n(), n()) end
	end
	if bit.band(quoi, 8) ~= 0 then m.dos = n() end
	return m
end
S.LireMesures = lire



local R = {}

R[M.ETAT] = function()
	local id = net.ReadUInt(16)
	local avant = S.Lies[id]
	if not net.ReadBool() then
		S.Lies[id] = nil
		if avant and S.CorpsFini then S.CorpsFini(id) end
		if S.Change then S.Change(id, nil, avant) end
		return
	end
	local e = {}
	local par, tire = net.ReadUInt(16), net.ReadUInt(16)
	e.par = par > 0 and Player(par) or NULL
	e.tire = tire > 0 and Player(tire) or nil
	e.baillon, e.yeux = net.ReadBool(), net.ReadBool()
	e.depuis, e.fin = net.ReadFloat(), net.ReadFloat()
	if net.ReadBool() then e.ancre, e.normale = net.ReadVector(), net.ReadNormal() end

	local t = CurTime()
	e.tAncre = e.ancre and ((avant and avant.ancre and avant.tAncre) or t) or nil
	S.Lies[id] = e
	if S.CorpsActif then S.CorpsActif() end
	if S.Change then S.Change(id, e, avant) end
end

R[M.MESURE] = function()
	local modele, n = net.ReadString(), net.ReadUInt(16)
	S.MesuresLues[modele] = lire(net.ReadData(n))
end

R[M.MOT] = function()
	S.Mots = { texte = net.ReadString(), t = RealTime() }
	if S.InviteActive then S.InviteActive() end
end

R[M.FICHE] = function()
	local n = net.ReadUInt(16)
	local d = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or nil
	if istable(d) and S.OuvrirFenetre then S.OuvrirFenetre(d) end
end

R[M.VU] = function()
	local id, par = net.ReadUInt(4), net.ReadUInt(16)
	if id == 0 then return S.GesteRecu(0, par) end
	local o, t0, duree = net.ReadUInt(16), net.ReadFloat(), net.ReadFloat()
	local face = net.ReadBool()
	local mur, normale
	if net.ReadBool() then mur, normale = net.ReadVector(), net.ReadNormal() end
	S.GesteRecu(id, par, o, t0, duree, mur, normale, face)
end

R[M.GESTE] = function()
	local par, duree = net.ReadEntity(), net.ReadFloat()
	S.OnMeLigote = duree > 0 and { par = par, debut = CurTime(), duree = duree } or nil
end

net.Receive(S.Message, function()
	local f = R[net.ReadUInt(4)]
	if f then f() end
end)


gameevent.Listen("player_disconnect")
hook.Add("player_disconnect", "KvnSerflex", function(d)
	local id = d.userid
	local e = id and S.Lies[id]
	if not e then return end
	S.Lies[id] = nil
	if S.CorpsFini then S.CorpsFini(id, true) end
	if S.CorpsRange then S.CorpsRange(id) end
end)

