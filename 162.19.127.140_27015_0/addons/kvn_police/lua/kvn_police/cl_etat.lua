-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_etat.lua


















if SERVER then return end

KvnPolice = KvnPolice or {}
KvnPolice.Hud = KvnPolice.Hud or {}
local K = KvnPolice
local H = K.Hud

K.Recevoir = K.Recevoir or {}
K.Effectif = K.Effectif or {}
K.Alertes = K.Alertes or {}
K.Appels = K.Appels or {}
K.Radio = K.Radio or { parleurs = {} }
K.Radio.parleurs = K.Radio.parleurs or {}

local function C() return K.Config or {} end


local DEFAUT_OP = {
	F3 = 1, RADIO = 2, APPEL_PRENDRE = 3, ETAT_DEMANDE = 41,
	ETAT = 100, EFFECTIF = 101, PRISE_DE_SERVICE = 102, PROMOTION = 103, ALERTE = 110, ALERTE_FIN = 111,
	APPEL = 120, APPEL_SUIVI = 121, RADIO_PARLE = 130, INDICE = 140, AVERTISSEMENT = 141, CHAT = 142, PRISON = 150,
}
function H.OP(nom)
	return (K.OP and K.OP[nom]) or DEFAUT_OP[nom]
end


function H.Envoyer(nom, t)
	if H.Demo then
		MsgC(Color(140, 200, 255), "[Kaven Police] (démo) ", color_white, nom .. "\n")
		return
	end
	local op = H.OP(nom)
	if op and K.Envoyer then K.Envoyer(op, t or {}) end
end





local ecart = 0
function H.Horloge() return os.time() + ecart end
local function recaler(t)
	if istable(t) and isnumber(t.maintenant) then ecart = t.maintenant - os.time() end
end



local E = "\194\160"


function H.Temps(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	if sec < 60 then return sec .. " s" end
	local m = math.floor(sec / 60)
	if m < 60 then return m .. " min" end
	local h = math.floor(m / 60)
	m = m % 60
	if h >= 10 or m == 0 then return h .. " h" end
	return string.format("%d h %02d", h, m)
end


function H.Argent(n)
	if K.Argent then
		local ok, s = pcall(K.Argent, n)
		if ok and isstring(s) then return s end
	end
	n = math.floor(tonumber(n) or 0)
	local signe = n < 0 and "-" or ""
	local s = tostring(math.abs(n))
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1" .. E .. "%2") until k == 0
	return signe .. s .. E .. "$"
end


function H.Distance(u)
	if K.Distance then
		local ok, s = pcall(K.Distance, u)
		if ok and isstring(s) then return s end
	end
	local m = (tonumber(u) or 0) * 0.0254
	if m < 995 then
		m = math.max(10, math.floor(m / 10 + 0.5) * 10)
		return m .. E .. "m"
	end
	local km = math.floor(m / 100 + 0.5) / 10
	local s = string.format("%.1f", km):gsub("%.", ",")
	return s .. E .. "km"
end


local ACCENTS = {
	["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
	["æ"] = "Æ", ["ÿ"] = "Ÿ",
}
local majMemo = {}
function H.Majuscules(s)
	s = tostring(s or "")
	local r = majMemo[s]
	if r then return r end
	r = string.gsub(string.upper(s), "[\195\197][\128-\191]", function(c) return ACCENTS[c] or c end)
	majMemo[s] = r
	return r
end


local lettresMemo = {}
function H.Lettres(s)
	local l = lettresMemo[s]
	if not l then
		l = {}
		for c in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do l[#l + 1] = c end
		lettresMemo[s] = l
	end
	return l
end




function H.Vecteur(p)
	if p == nil then return nil end
	if isvector(p) then return p end
	if istable(p) then
		local x, y, z = p.x or p[1], p.y or p[2], p.z or p[3]
		if isnumber(x) and isnumber(y) then return Vector(x, y, tonumber(z) or 0) end
	end
	return nil
end


function H.Lieu(pos)
	pos = H.Vecteur(pos)
	if not pos then return nil end
	if K.Lieu then
		local ok, s = pcall(K.Lieu, pos)
		if ok and isstring(s) and s ~= "" then return s end
	end
	local lieux = (KvnTel and istable(KvnTel.Lieux) and #KvnTel.Lieux > 0 and KvnTel.Lieux)
		or (KvnTel and KvnTel.CarteActuelle and KvnTel.CarteActuelle().lieux) or {}
	local meilleur, d2 = nil, 1500 * 1500
	for _, l in ipairs(lieux) do
		if isnumber(l.x) and isnumber(l.y) then
			local dx, dy = l.x - pos.x, l.y - pos.y
			local d = dx * dx + dy * dy
			if d < d2 then meilleur, d2 = l.nom, d end
		end
	end
	return meilleur
end


function H.PositionLieu(id)
	local listes = {}
	if KvnTel and istable(KvnTel.Lieux) then listes[#listes + 1] = KvnTel.Lieux end
	if KvnTel and KvnTel.CarteActuelle then listes[#listes + 1] = KvnTel.CarteActuelle().lieux or {} end
	for _, lieux in ipairs(listes) do
		for _, l in ipairs(lieux) do
			if l.id == id and isnumber(l.x) and isnumber(l.y) then return Vector(l.x, l.y, tonumber(l.z) or 0) end
		end
	end
	return nil
end




function H.EnService()
	if H.Demo then return H.Demo.enService ~= false end
	local m = K.Moi
	return m ~= nil and m.service ~= nil
end

function H.Metier()
	if H.Demo then return H.Demo.metier or "policier" end
	local m = K.Moi
	return m and m.service and m.service.metier or nil
end


function H.Grade()
	if H.Demo and H.Demo.grade then return H.Demo.grade end
	local m = K.Moi
	local grades = C().Grades
	return math.Clamp(math.floor(tonumber(m and m.grade) or 1), 1, grades and #grades or 10)
end


function H.DefGrade(g)
	local grades = C().Grades
	local d = grades and grades[g]
	if d then return d end
	return { id = g, nom = "Gendarme", court = "GN", seuil = 0, kevlar = 100 }
end


function H.MonNom()
	local p = LocalPlayer()
	return IsValid(p) and p:Nick() or ""
end



local function evenement(nom, t)

	hook.Run(nom, t)
end

local function recepteur(nom, f)
	local op = H.OP(nom)
	if not op then return end
	K.Recevoir[op] = function(t, ply)
		local ok, err = pcall(f, t or {})
		if not ok then ErrorNoHalt("[Kaven Police] réception " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end


function H.ViderService()
	K.Alertes = {}
	K.Appels = {}
	K.Mission = nil
	K.Radio.parleurs = {}
	if H.ViderColonne then H.ViderColonne() end
end

recepteur("ETAT", function(t)
	recaler(t)
	local ancien = K.Moi
	t.recu = RealTime()
	K.Moi = t
	local etaitEnService = ancien ~= nil and ancien.service ~= nil
	if etaitEnService and t.service == nil then H.ViderService() end
	evenement("KvnPolice_Etat", t)
end)

recepteur("EFFECTIF", function(t)
	local liste = {}
	for _, a in ipairs(t) do if istable(a) then liste[#liste + 1] = a end end
	K.Effectif = liste
	evenement("KvnPolice_Effectif", liste)
end)

recepteur("PRISE_DE_SERVICE", function(t)
	recaler(t)
	t.recu = RealTime()
	if H.MomentPrise then H.MomentPrise(t) end
	evenement("KvnPolice_PriseDeService", t)
end)

recepteur("PROMOTION", function(t)
	t.recu = RealTime()
	if H.MomentPromotion then H.MomentPromotion(t) end
	evenement("KvnPolice_Promotion", t)
end)

recepteur("ALERTE", function(t)
	recaler(t)
	if t.id == nil then return end
	local a = K.Alertes[t.id]
	if a then
		for k, v in pairs(t) do a[k] = v end
	else
		t.recu = RealTime()
		K.Alertes[t.id] = t
		a = t
	end
	if H.CarteAlerte then H.CarteAlerte(a, a.recu == RealTime()) end
	evenement("KvnPolice_Alerte", a)
end)

recepteur("ALERTE_FIN", function(t)
	if t.id == nil then return end
	local a = K.Alertes[t.id]
	K.Alertes[t.id] = nil
	if H.CarteFin then H.CarteFin("a" .. tostring(t.id)) end
	evenement("KvnPolice_AlerteFin", a or t)
end)

local FINIS = { clos = true, expire = true, annule = true }

recepteur("APPEL", function(t)
	recaler(t)
	if t.id == nil then return end
	local a = K.Appels[t.id]
	local nouveau = a == nil
	if nouveau then
		a = { statut = "attente", recu = RealTime() }
		K.Appels[t.id] = a
	end
	for k, v in pairs(t) do a[k] = v end

	if a.statut == "pris" and (a.agent == H.MonNom() or a.agentE == (IsValid(LocalPlayer()) and LocalPlayer():EntIndex())) then
		K.Mission = t.id
	end
	if FINIS[a.statut] then
		K.Appels[t.id] = nil
		if K.Mission == t.id then K.Mission = nil end
	end
	if H.CarteAppel then H.CarteAppel(a, nouveau) end
	evenement("KvnPolice_Appel", a)
end)

recepteur("APPEL_SUIVI", function(t)
	if t.id == nil then return end
	local a = K.Appels[t.id]
	if not a then
		a = { id = t.id, statut = "pris", recu = RealTime() }
		K.Appels[t.id] = a
	end
	if t.pos then a.pos = t.pos end
	if t.statut then a.suivi = t.statut end
	a.statut = (t.statut == "clos") and "clos" or (a.statut == "attente" and "pris" or a.statut)
	a.agent = a.agent or H.MonNom()
	if not a.prisLocal then a.prisLocal = RealTime() end
	if t.statut == "clos" then
		K.Appels[t.id] = nil
		if K.Mission == t.id then K.Mission = nil end
	else
		K.Mission = t.id
	end
	if H.CarteMission then H.CarteMission(a, t) end
	evenement("KvnPolice_AppelSuivi", a)
end)

recepteur("RADIO_PARLE", function(t)
	local e = tonumber(t.e)
	if not e then return end
	local moi = IsValid(LocalPlayer()) and LocalPlayer():EntIndex() == e
	if t.actif then
		local deja = K.Radio.parleurs[e]
		K.Radio.parleurs[e] = { nom = t.nom or (deja and deja.nom) or "", depuis = deja and deja.depuis or RealTime(), moi = moi }
		if not deja and not moi and H.SonRadioAutre then H.SonRadioAutre(true) end
	else
		if K.Radio.parleurs[e] and not moi and H.SonRadioAutre then H.SonRadioAutre(false) end
		K.Radio.parleurs[e] = nil
	end
	evenement("KvnPolice_RadioParle", t)
end)

recepteur("INDICE", function(t)
	if isstring(t.texte) and t.texte ~= "" and H.Indice then H.Indice(t.texte, 3) end
	evenement("KvnPolice_Indice", t)
end)

recepteur("AVERTISSEMENT", function(t)
	t.recu = RealTime()
	if H.CarteAvertissement then H.CarteAvertissement(t) end
	evenement("KvnPolice_Avertissement", t)
end)

recepteur("PRISON", function(t)
	recaler(t)
	if next(t) == nil or (t.fin == nil and t.total == nil) then
		K.Prison = nil
	else
		t.recu = RealTime()
		K.Prison = t
	end
	evenement("KvnPolice_Prison", K.Prison or t)
end)


local BLEU, CRAIE, BLANC = Color(140, 200, 255), Color(244, 247, 243), Color(255, 255, 255)
recepteur("CHAT", function(t)
	local debut = t.genre == "fin" and "Fin de service du " or "Prise de service du "
	local qui = string.Trim((t.grade or "") .. " " .. (t.nom or ""))
	chat.AddText(BLEU, "Gendarmerie · ", CRAIE, debut, BLANC, qui, CRAIE, (t.suite or "") .. ".")
end)




local function demanderEtat()
	if IsValid(LocalPlayer()) and not H.Demo then H.Envoyer("ETAT_DEMANDE", {}) end
end
hook.Add("InitPostEntity", "KvnPolice_Etat", function()
	timer.Simple(3, demanderEtat)
end)
if IsValid(LocalPlayer()) then timer.Simple(0.5, demanderEtat) end

