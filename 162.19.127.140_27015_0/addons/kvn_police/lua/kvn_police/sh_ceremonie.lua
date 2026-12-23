-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_ceremonie.lua







































KvnPolice = KvnPolice or {}
KvnPolice.OP = KvnPolice.OP or {}
KvnPolice.Recevoir = KvnPolice.Recevoir or {}
local K = KvnPolice
local OP = K.OP

OP.CEREMONIE_REMETTRE = 60
OP.CEREMONIE_DEMANDER = 61
OP.CEREMONIE_ETAT = 210
OP.CEREMONIE_ANNONCE = 211
OP.CEREMONIE_RETOUR = 212
OP.CEREMONIE_PRESENCE = 213





local CC = {
	delais = { 300, 600, 900, 1800 },
	duree = 15 * 60,
	rayon = 600,
	presence = 3 * 60,
	gain = 15 * 60,
	intervalle = 2 * 3600,
	reprogrammer = 120,
}
K.CeremonieConfig = CC

function K.PhaseCeremonie(c, maintenant)
	if type(c) ~= "table" then return nil end
	maintenant = tonumber(maintenant) or os.time()
	local debut, fin = tonumber(c.debut) or 0, tonumber(c.fin) or 0
	if maintenant >= fin then return "finie" end
	if maintenant >= debut then return "ouverte" end
	return "attente"
end



function K.LieuxCeremonie()
	local C = K.Config or {}
	local l, vus = {}, {}
	for _, id in ipairs(C.OrdreLieux or {}) do
		local x = C.Lieux and C.Lieux[id]
		if istable(x) and x.nom and not vus[id] then
			vus[id] = true
			l[#l + 1] = { id = id, nom = x.nom, sous = x.sous or "", pos = x.pos }
		end
	end
	for id, x in pairs(C.Lieux or {}) do
		if istable(x) and x.nom and not vus[id] then l[#l + 1] = { id = id, nom = x.nom, sous = x.sous or "", pos = x.pos } end
	end
	return l
end


function K.HeureParlee(t)
	t = tonumber(t) or os.time()
	return tostring(tonumber(os.date("%H", t))) .. "\194\160h\194\160" .. os.date("%M", t)
end

if SERVER then return end



local OR, CRAIE, BLANC = Color(217, 180, 90), Color(226, 231, 240), Color(255, 255, 255)

local function vecteur(p)
	if isvector(p) then return p end
	if istable(p) then
		local x, y, z = tonumber(p.x or p[1]), tonumber(p.y or p[2]), tonumber(p.z or p[3])
		if x and y then return Vector(x, y, z or 0) end
	end
	return nil
end

local function evenement(nom, t)
	hook.Run(nom, t)
end

local function recepteur(op, nom, f)
	K.Recevoir[op] = function(t)
		local ok, err = pcall(f, istable(t) and t or {})
		if not ok then ErrorNoHalt("[Kaven Gendarmerie] cérémonie, réception " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end

recepteur(OP.CEREMONIE_ETAT, "état", function(t)
	local c = istable(t.c) and t.c or nil
	if c then
		c.pos = vecteur(c.pos)
		c.recu = RealTime()
		c.maintenant = tonumber(t.maintenant) or os.time()
		if not c.pos then c = nil end
	end
	K.Ceremonie = c
	if istable(t.presents) then
		local l = {}
		for _, p in ipairs(t.presents) do if istable(p) and isstring(p.sid) then l[#l + 1] = p end end
		K.CeremoniePresents = l
	elseif not c then
		K.CeremoniePresents = nil
	end
	if istable(t.absents) then
		local l = {}
		for _, p in ipairs(t.absents) do if istable(p) and isstring(p.sid) then l[#l + 1] = p end end
		K.CeremonieAbsents = l
	elseif not c then
		K.CeremonieAbsents = nil
	end
	evenement("KvnPolice_Ceremonie", c)
end)


recepteur(OP.CEREMONIE_ANNONCE, "annonce", function(t)
	local cible = istable(t.cible) and t.cible or {}
	local nom = isstring(cible.nom) and cible.nom or "Un gendarme"
	if t.genre == "promotion" then
		chat.AddText(OR, "Cérémonie · ", BLANC, nom, CRAIE, " passe ", BLANC, tostring(cible.gradeNom or "au grade suivant"), CRAIE, ".")
	elseif t.genre == "medaille" then
		local m = istable(t.medaille) and t.medaille.nom or nil
		chat.AddText(OR, "Cérémonie · ", BLANC, nom, CRAIE, " reçoit ", BLANC, m and tostring(m) or "une médaille", CRAIE, ".")
	end
	t.recu = RealTime()
	evenement("KvnPolice_CeremonieAnnonce", t)
end)

recepteur(OP.CEREMONIE_RETOUR, "retour", function(t)
	evenement("KvnPolice_CeremonieRetour", t)
end)

recepteur(OP.CEREMONIE_PRESENCE, "présence", function(t)
	if isstring(t.message) and t.message ~= "" then chat.AddText(OR, "Cérémonie · ", CRAIE, t.message) end
	evenement("KvnPolice_CeremoniePresence", t)
end)


local derniere = 0
function K.DemanderCeremonie()
	if RealTime() - derniere < 1 then return end
	derniere = RealTime()
	if K.Envoyer then K.Envoyer(OP.CEREMONIE_DEMANDER, {}) end
end

