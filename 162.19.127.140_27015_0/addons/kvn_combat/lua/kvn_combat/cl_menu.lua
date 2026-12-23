-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/cl_menu.lua


























if SERVER then return end

KvnCombat = KvnCombat or {}
local K = KvnCombat

local NOM = "combat"
local RAFRAICHIR = 10
local PHOTO = 128
local PHOTOS_PAR_DEMANDE = 16
local OP_DEFAUT = { ORGA_DEMANDE = 10, ORGA_LANCER = 11, ORGA_ANNULER = 12 }
local ETAPES = { invitation = true, paris = true, preparation = true, combat = true, fin = true }
local DEF


local memo = K.F3Memo or {
	orga = nil, recu = 0,
	choix = { rouge = 0, bleu = 0 },
	onglet = "organiser",
	vu = { id = nil, t = {}, noms = nil },
}
K.F3Memo = memo
local session = { json = nil, direct = nil, looks = {}, photos = {} }



local function nombre(v)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	return v
end

local function entier(v)
	v = nombre(v)
	if not v then return nil end
	v = math.floor(v)
	if v <= 0 or v > 1000000 then return nil end
	return v
end

local function op(nom) return (istable(K.OP) and K.OP[nom]) or OP_DEFAUT[nom] end

local function envoyer(nom, t)
	if not isfunction(K.Envoyer) then return end
	local ok, err = pcall(K.Envoyer, op(nom), t or {})
	if not ok then ErrorNoHalt("[Kaven Combat] F3, envoi " .. nom .. " : " .. tostring(err) .. "\n") end
end


local function estOrga(ply)
	if not IsValid(ply) then return false end
	if isfunction(K.EstOrga) then
		local ok, oui = pcall(K.EstOrga, ply)
		if ok then return oui == true end
	end
	return TEAM_ORGANISATEUR ~= nil and ply:Team() == TEAM_ORGANISATEUR
end

local function ringIci()
	if not isfunction(K.Ring) then return false end
	local ok, r = pcall(K.Ring)
	return ok and r ~= nil
end


local function maintenantServeur()
	local o = memo.orga
	if istable(o) and nombre(o.maintenant) then return o.maintenant + math.max(0, RealTime() - memo.recu) end
	return os.time()
end




local function chargerMorceaux()
	local w = istable(KvnPolice.Web) and KvnPolice.Web[NOM]
	if istable(w) and tonumber(w.n) then
		local complet = true
		for i = 1, w.n do
			if not isstring(w[i]) then complet = false break end
		end
		if complet then return end
	end
	local fichiers = file.Find("kvn_combat/cl_web_" .. NOM .. "_*.lua", "LUA") or {}
	for _, f in ipairs(fichiers) do
		if string.match(f, "^cl_web_" .. NOM .. "_%d+%.lua$") then
			local ok, err = pcall(include, "kvn_combat/" .. f)
			if not ok then ErrorNoHalt("[Kaven Combat] page du F3, " .. f .. " : " .. tostring(err) .. "\n") end
		end
	end
end


local function pages()
	local KP = KvnPolice
	local P = istable(KP) and KP.Pages
	if not (istable(P) and isfunction(P.Ouvrir) and isfunction(P.Fermer) and isfunction(P.Ouverte) and isfunction(P.VersPage)
		and isfunction(P.Session) and istable(P.Defs) and isfunction(KP.PageHTML)) then
		return nil
	end
	if P.Defs[NOM] ~= DEF then P.Defs[NOM] = DEF end
	chargerMorceaux()
	return P
end


local function ouverte()
	local P = istable(KvnPolice) and KvnPolice.Pages
	if not (istable(P) and isfunction(P.Ouverte) and isfunction(P.Session)) then return nil end
	if not P.Ouverte(NOM) then return nil end
	return P.Session(), P
end




local function bodygroupsTexte(bg)
	if isstring(bg) then return (string.gsub(string.lower(string.sub(bg, 1, 32)), "[^0-9a-z]", "")) end
	if istable(bg) then
		local t = {}
		for i = 1, math.min(#bg, 32) do
			local v = math.Clamp(math.floor(nombre(bg[i]) or 0), 0, 35)
			t[i] = v < 10 and tostring(v) or string.char(87 + v)
		end
		return table.concat(t)
	end
	return ""
end


local function clePhoto(modele, skin, bg)
	if not isstring(modele) or modele == "" then return nil end
	modele = string.lower(modele)
	skin = math.Clamp(math.floor(nombre(skin) or 0), 0, 255)
	bg = bodygroupsTexte(bg)
	local cle = "p" .. util.CRC(modele .. "|" .. skin .. "|" .. bg)
	session.looks[cle] = { modele = modele, skin = skin, bg = bg }
	return cle
end

local function photographier(s, P, cles)
	if not isfunction(P.Portrait) or not istable(cles) then return end
	local n = 0
	for _, cle in ipairs(cles) do
		if n >= PHOTOS_PAR_DEMANDE then break end
		local look = isstring(cle) and session.looks[cle]
		if look and not session.photos[cle] then
			session.photos[cle] = true
			n = n + 1
			P.Portrait(s, cle, look.modele, look.skin, look.bg, PHOTO, PHOTO, "buste")
		end
	end
end



local function palmares(p)
	p = istable(p) and p or {}
	return { v = nombre(p.v) or 0, d = nombre(p.d) or 0, n = nombre(p.n) or 0, ko = nombre(p.ko) or 0 }
end

local function coinPage(x)
	if not istable(x) then return { nom = "?" } end
	return {
		nom = tostring(x.nom or "?"), photo = clePhoto(x.modele, x.skin, x.bodygroups), palmares = palmares(x.palmares),
		accepte = (x.accepte == true or x.accepte == false) and x.accepte or nil, pv = nombre(x.pv),
	}
end

local function combatPage(c)
	if not istable(c) or not ETAPES[c.etat] then return nil end
	local tot = istable(c.totaux) and c.totaux or {}
	local par = istable(c.parieurs) and c.parieurs or {}
	local co = istable(c.cotes) and c.cotes or {}
	local r = istable(c.resultat) and c.resultat or nil
	return {
		id = c.id, etat = c.etat, orga = isstring(c.orga) and c.orga or "",
		rouge = coinPage(c.rouge), bleu = coinPage(c.bleu),
		paris = nombre(c.paris), fermeture = nombre(c.fermeture), gong = nombre(c.gong), fin = nombre(c.fin), expire = nombre(c.expire),
		totaux = { rouge = nombre(tot.rouge) or 0, bleu = nombre(tot.bleu) or 0 },
		parieurs = { rouge = nombre(par.rouge) or 0, bleu = nombre(par.bleu) or 0 },
		cotes = { rouge = nombre(co.rouge), bleu = nombre(co.bleu) },
		figees = c.figees == true,
		resultat = r and {
			vainqueur = isstring(r.vainqueur) and r.vainqueur or "annule", methode = isstring(r.methode) and r.methode or "",
			duree = nombre(r.duree), rapport = nombre(r.rapport), raison = isstring(r.raison) and r.raison or nil,
			commission = nombre(r.commission),
		} or nil,
	}
end

local function couleur(c)
	c = istable(c) and c or {}
	return { r = nombre(c.r or c[1]) or 34, g = nombre(c.g or c[2]) or 201, b = nombre(c.b or c[3]) or 190 }
end

local function joueursPage(l)
	local t = {}
	local moi = LocalPlayer()
	local monId = IsValid(moi) and moi:UserID() or -1
	for _, j in ipairs(istable(l) and l or {}) do
		local u = istable(j) and entier(j.userid)
		if u and u ~= monId and #t < 256 then
			t[#t + 1] = {
				userid = u, nom = tostring(j.nom or "?"), metier = isstring(j.metier) and j.metier or "", couleur = couleur(j.couleur),
				palmares = palmares(j.palmares), dispo = j.dispo ~= false, raison = isstring(j.raison) and j.raison or nil,
				photo = clePhoto(j.modele, j.skin, j.bodygroups),
			}
		end
	end
	return t
end

local function nomDe(x)
	if istable(x) then x = x.nom end
	return x ~= nil and tostring(x) or "?"
end

local function bilanPage(b)
	b = istable(b) and b or {}
	local derniers = {}
	for _, x in ipairs(istable(b.derniers) and b.derniers or {}) do
		if istable(x) and #derniers < 20 then
			derniers[#derniers + 1] = {
				t = nombre(x.t), rouge = nomDe(x.rouge), bleu = nomDe(x.bleu),
				vainqueur = isstring(x.vainqueur) and x.vainqueur or "", methode = isstring(x.methode) and x.methode or "",
				cagnotte = nombre(x.cagnotte) or 0, commission = nombre(x.commission) or 0,
				duree = nombre(x.duree), parieurs = nombre(x.parieurs),
			}
		end
	end
	local soir = istable(b.soir) and { combats = nombre(b.soir.combats) or 0, commissions = nombre(b.soir.commissions) or 0 } or nil
	return { combats = nombre(b.combats) or 0, commissions = nombre(b.commissions) or 0, plusGrosse = nombre(b.plusGrosse) or 0,
		derniers = derniers, soir = soir }
end

local function config()
	local C = istable(K.Config) and K.Config or {}
	return {
		delaiReponse = nombre(C.DelaiReponse) or 45, dureeParis = nombre(C.DureeParis) or 60,
		dureePreparation = nombre(C.DureePreparation) or 5, dureeCombat = nombre(C.DureeCombat) or 180,
		intervalle = nombre(C.Intervalle) or 900, commission = nombre(C.Commission) or 0.2, partOrga = nombre(C.PartOrga) or 0.5,
		pv = nombre(C.PV) or 100,
	}
end

local function devise(o)
	if isstring(o.devise) and o.devise ~= "" then return o.devise end
	if isfunction(K.Devise) then
		local ok, d = pcall(K.Devise)
		if ok and isstring(d) and d ~= "" then return d end
	end
	return "$"
end


local function paquet(s)
	local o = s.demoOrga or memo.orga or {}
	local recu = s.demoOrga and s.ouvertA or memo.recu
	session.looks = {}
	local c = combatPage(o.combat)


	local dr = session.direct
	if c and c.etat == "combat" and dr and dr.id == c.id and dr.recu >= (nombre(recu) or 0) and not s.demoOrga then
		if dr.r then c.rouge.pv = dr.r end
		if dr.b then c.bleu.pv = dr.b end
		if dr.fin then c.fin = dr.fin end
	end
	local p = LocalPlayer()
	local choix = s.demoChoix or memo.choix
	local d = {
		charge = memo.orga ~= nil or s.demoOrga ~= nil,
		devise = devise(o),
		prochain = nombre(o.prochain),
		combat = c or false,
		joueurs = joueursPage(o.joueurs),
		bilan = bilanPage(o.bilan),
		config = config(),
		moi = IsValid(p) and p:Nick() or "",
		vu = (c and c.id ~= nil and memo.vu.id == c.id) and memo.vu.t or {},
		choix = { rouge = choix.rouge or 0, bleu = choix.bleu or 0 },
		onglet = memo.onglet,
	}
	local sig = util.TableToJSON(d) or ""

	local t0 = nombre(o.maintenant)
	d.maintenant = t0 and (t0 + math.Clamp(RealTime() - (nombre(recu) or RealTime()), 0, 86400)) or os.time()
	d.heure = CurTime()
	return d, sig
end

local function rafraichir(force)
	local s, P = ouverte()
	if not s then return end
	local d, sig = paquet(s)
	if not force and sig == session.json then return end
	session.json = sig
	P.VersPage(s, "donnees", d)
end




local function noterVu(c, maintenant)
	if not istable(c) or c.id == nil then return end
	local v = memo.vu
	if v.id ~= c.id then
		v = { id = c.id, t = {}, noms = nil }
		memo.vu = v
	end
	v.noms = { rouge = nomDe(c.rouge), bleu = nomDe(c.bleu) }
	local t = nombre(maintenant) or maintenantServeur()
	local function noter(cle) if v.t[cle] == nil then v.t[cle] = t end end
	if ETAPES[c.etat] then noter(c.etat) end
	for _, coin in ipairs({ "rouge", "bleu" }) do
		local x = c[coin]
		if istable(x) and x.accepte == true then noter(coin) elseif istable(x) and x.accepte == false then noter(coin .. "_refus") end
	end
end




hook.Add("KvnCombat_Orga", "KvnCombat_F3", function(t)
	if not istable(t) then return end
	memo.orga, memo.recu = t, RealTime()
	noterVu(t.combat, t.maintenant)
	rafraichir(false)
end)


hook.Add("KvnCombat_Etat", "KvnCombat_F3", function(t)
	if istable(t) and istable(t.combat) and estOrga(LocalPlayer()) then noterVu(t.combat, t.maintenant) end
end)



hook.Add("KvnCombat_Ring", "KvnCombat_F3", function(t)
	local v = memo.vu
	if v.id == nil or not istable(t) or not ETAPES[t.etat] or v.t[t.etat] ~= nil then return end
	if t.id ~= nil then
		if t.id ~= v.id then return end
	elseif not v.noms or nomDe(t.rouge) ~= v.noms.rouge or nomDe(t.bleu) ~= v.noms.bleu then
		return
	end
	if not estOrga(LocalPlayer()) then return end
	v.t[t.etat] = maintenantServeur()
end)


local function surDirect(t)
	if not istable(t) then return end
	local s, P = ouverte()
	if not s then return end
	local pv = istable(t.pv) and t.pv or {}
	local r, b, fin = nombre(pv.rouge), nombre(pv.bleu), nombre(t.fin)
	local m = session.direct
	if m and m.r == r and m.b == b and m.fin == fin and m.id == t.id then
		m.recu = RealTime()
		return
	end
	session.direct = { r = r, b = b, fin = fin, id = t.id, recu = RealTime() }
	P.VersPage(s, "direct", { id = t.id, pv = { rouge = r, bleu = b }, fin = fin, heure = CurTime() })
end

local function surRetour(t)
	if not istable(t) or (t.action ~= "lancer" and t.action ~= "annuler") then return end
	local s, P = ouverte()
	if not s then return end
	P.VersPage(s, "retour", { ok = t.ok == true, texte = isstring(t.texte) and t.texte or nil, action = t.action })
end



DEF = {
	titre = "Le Ring, organisateur",
	voile = { Color(7, 17, 22, 179) },
	toucheMenu = true,

	donnees = function(s)
		session.json, session.direct, session.photos = nil, nil, {}
		local d, sig = paquet(s)
		session.json = sig
		return d
	end,

	ouverte = function(s)
		hook.Add("KvnCombat_Direct", "KvnCombat_F3", surDirect)
		hook.Add("KvnCombat_Retour", "KvnCombat_F3", surRetour)
		if s.demo then return end
		envoyer("ORGA_DEMANDE", {})
		timer.Create("KvnCombat_F3", RAFRAICHIR, 0, function()
			if ouverte() then envoyer("ORGA_DEMANDE", {}) else timer.Remove("KvnCombat_F3") end
		end)
	end,

	maj = function(s)
		rafraichir(true)
	end,

	surveiller = function(s)
		if s.demo then return nil end
		if not estOrga(LocalPlayer()) then return "plus organisateur" end
		return nil
	end,

	fermee = function(s)
		hook.Remove("KvnCombat_Direct", "KvnCombat_F3")
		hook.Remove("KvnCombat_Retour", "KvnCombat_F3")
		timer.Remove("KvnCombat_F3")
		session.json, session.direct, session.looks, session.photos = nil, nil, {}, {}
		if not s.demo then envoyer("ORGA_DEMANDE", { ferme = true }) end
	end,

	action = function(s, nom, d)
		local P = KvnPolice.Pages
		if nom == "lancer" then
			local r, b = entier(d.rouge), entier(d.bleu)
			if not r or not b then return end
			if s.demo then
				P.VersPage(s, "retour", { ok = true, action = "lancer", texte = "Démonstration : rien n'est envoyé." })
				return
			end
			envoyer("ORGA_LANCER", { rouge = r, bleu = b })
		elseif nom == "annuler" then
			if s.demo then
				P.VersPage(s, "retour", { ok = true, action = "annuler", texte = "Démonstration : rien n'est envoyé." })
				return
			end
			envoyer("ORGA_ANNULER", {})
		elseif nom == "portraits" then
			photographier(s, P, d.cles)
		elseif nom == "choix" then
			if not s.demo then memo.choix = { rouge = entier(d.rouge) or 0, bleu = entier(d.bleu) or 0 } end
		elseif nom == "onglet" then
			if d.nom == "organiser" or d.nom == "bilan" then memo.onglet = d.nom end
		end
	end,
}






function K.OuvrirMenu()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not estOrga(ply) or not ringIci() then return false end
	local P = pages()
	if not P or P.Ouverte(NOM) then return false end
	P.Ouvrir(NOM, {}, {})
	return P.Ouverte(NOM) == true
end


hook.Add("PlayerBindPress", "KvnCombat_Menu", function(ply, bind, presse)
	if not presse or not isstring(bind) or not string.find(string.lower(bind), "gm_showteam", 1, true) then return end
	if ply ~= LocalPlayer() then return end
	local KP = KvnPolice
	if KP and isfunction(KP.ToucheMenuPourPorte) and KP.ToucheMenuPourPorte() then return end
	if K.OuvrirMenu() then return true end
end)



local function demo(quoi)
	local p = LocalPlayer()
	local moi = IsValid(p) and p:GetModel() or "models/player/group01/male_07.mdl"
	local maintenant, ct = os.time(), CurTime()
	local function j(u, nom, metier, coul, v, d, raison, modele)
		return { userid = u, nom = nom, metier = metier, couleur = coul, palmares = { v = v, d = d, n = 0, ko = 0 },
			dispo = raison == nil, raison = raison, modele = modele or moi, skin = 0, bodygroups = "" }
	end
	local o = {
		maintenant = maintenant, heure = ct,
		joueurs = {
			j(9001, "Tony Morel", "Vendeur d'armes", { r = 34, g = 201, b = 190 }, 7, 2, nil, "models/player/group01/male_07.mdl"),
			j(9002, "Sam Delmas", "Citoyen", { r = 34, g = 201, b = 190 }, 4, 1, nil, "models/player/group01/male_02.mdl"),
			j(9003, "Léa Fontaine", "Médecin", { r = 78, g = 168, b = 240 }, 5, 3, nil, "models/player/group01/female_02.mdl"),
			j(9004, "Hugo Marchetti", "Mineur", { r = 255, g = 209, b = 102 }, 2, 4),
			j(9005, "Malik Benali", "Mafieux", { r = 240, g = 106, b = 90 }, 6, 0),
			j(9006, "Nadia Roche", "Maire", { r = 183, g = 140, b = 242 }, 1, 1, "avis de recherche", "models/player/group01/female_04.mdl"),
			j(9007, "Yanis Ferrand", "Membre des Cripz", { r = 240, g = 106, b = 90 }, 0, 0, "en prison"),
		},
		bilan = {
			combats = 27, commissions = 1482500, plusGrosse = 912000, soir = { combats = 3, commissions = 61400 },
			derniers = {
				{ t = maintenant - 16 * 60, rouge = "Tony Morel", bleu = "Sam Delmas", vainqueur = "rouge", methode = "ko", duree = 72, cagnotte = 550000, parieurs = 27, commission = 21000 },
				{ t = maintenant - 47 * 60, rouge = "Léa Fontaine", bleu = "Hugo Marchetti", vainqueur = "rouge", methode = "points", duree = 180, cagnotte = 312000, parieurs = 19, commission = 25600 },
				{ t = maintenant - 80 * 60, rouge = "Malik Benali", bleu = "Nadia Roche", vainqueur = "rouge", methode = "abandon", duree = 41, cagnotte = 96000, parieurs = 8, commission = 14800 },
			},
		},
	}
	local choix = { rouge = 9001, bleu = 9002 }
	if quoi == "vide" then choix = { rouge = 0, bleu = 0 } end
	if quoi == "delai" then o.prochain = maintenant + 8 * 60 + 20 end
	if ETAPES[quoi] or quoi == "nul" then
		local etat = quoi == "nul" and "fin" or quoi
		local c = {
			id = 28, etat = etat, orga = IsValid(p) and p:Nick() or "",
			rouge = { nom = "Tony Morel", modele = "models/player/group01/male_07.mdl", skin = 0, bodygroups = "", palmares = { v = 7, d = 2, n = 0, ko = 3 }, accepte = true, pv = 72 },
			bleu = { nom = "Sam Delmas", modele = "models/player/group01/male_02.mdl", skin = 0, bodygroups = "", palmares = { v = 4, d = 1, n = 0, ko = 1 }, accepte = true, pv = 45 },
			totaux = { rouge = 340000, bleu = 210000 }, parieurs = { rouge = 17, bleu = 10 }, cotes = { rouge = 1.49, bleu = 2.29 },
			figees = etat ~= "paris",
		}
		if etat == "invitation" then
			c.rouge.accepte, c.bleu.accepte, c.expire = true, nil, ct + 38
			c.totaux, c.parieurs, c.cotes = { rouge = 0, bleu = 0 }, { rouge = 0, bleu = 0 }, {}
		elseif etat == "paris" then
			c.paris, c.fermeture = maintenant - 18, ct + 42
			c.totaux, c.parieurs, c.cotes = { rouge = 298000, bleu = 184000 }, { rouge = 14, bleu = 9 }, { rouge = 1.48, bleu = 2.31 }
		else
			c.paris, c.fermeture, c.gong = maintenant - 60 - 78, ct - 83, ct - 78
			c.fin = c.gong + 180
			if etat == "preparation" then
				c.fermeture, c.gong, c.fin = ct - 1, ct + 4, ct + 184
				c.rouge.pv, c.bleu.pv = 100, 100
			end
			if etat == "fin" then
				c.rouge.pv, c.bleu.pv = quoi == "nul" and 40 or 38, quoi == "nul" and 40 or 0
				c.resultat = quoi == "nul" and { vainqueur = "nul", methode = "nul", duree = 180 } or
					{ vainqueur = "rouge", methode = "ko", duree = 72, rapport = 1.49, commission = 21000 }
			end
		end
		o.combat = c
		o.prochain = maintenant + 13 * 60
	end
	return o, choix
end

concommand.Add("kvn_combat_demo_f3", function(_, _, args)
	local P = pages()
	if not P then
		MsgC(Color(240, 106, 90), "[Kaven Combat] kvn_police manque : pas de menu F3.\n")
		return
	end
	local quoi = isstring(args[1]) and args[1] or "choix"
	local o, choix = demo(quoi)
	if P.Ouverte(NOM) then P.Fermer("autre", true) end
	if quoi == "bilan" then memo.onglet = "bilan" elseif memo.onglet == "bilan" then memo.onglet = "organiser" end
	P.Ouvrir(NOM, {}, { demo = true, demoOrga = o, demoChoix = choix })
end)

