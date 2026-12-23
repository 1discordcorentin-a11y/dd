-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/59-journal-menu.lua

















local J  = KAVEN.Journal
local ch = KAVEN.Charte or {}

local BLANC   = ch.Craie or Color(244, 247, 243)
local FAIBLE  = ch.CraieFaible or Color(244, 247, 243, 158)
local TFAIBLE = ch.CraieTresFaible or Color(244, 247, 243, 102)
local FOND    = ch.EncreProfond or Color(10, 31, 38)
local PANNEAU = ch.Encre or Color(15, 42, 51)
local TURQ    = ch.Turquoise or Color(34, 201, 190)
local TURQC   = ch.TurquoiseClair or Color(127, 232, 220)
local OR      = ch.Etincelle or Color(255, 209, 102)
local ROUGE   = ch.Alerte or Color(240, 106, 90)



local VERT  = Color(88, 205, 130)
local ARME  = Color(191, 148, 232)
local HIGHL = OR

local fam = ch.Familles or {}
local TON = {
	morts = ROUGE, police = (fam.gouvernement and fam.gouvernement.couleur) or Color(91, 155, 232),
	metiers = TURQ, argent = OR, chat = Color(203, 225, 230),
	construction = (fam.vip and fam.vip.couleur) or Color(180, 139, 232),
	vie = TURQC, securite = Color(240, 150, 84), connexions = Color(150, 174, 180),
	systeme = Color(150, 160, 170),

	objets = Color(232, 176, 92), biens = Color(140, 200, 120),
}
local function tonDe(cle) return TON[cle] or TURQ end




local CATN = {}
for _, cat in ipairs(J.Categories or {}) do CATN[cat.cle] = { nom = cat.nom, icone = cat.icone or "icon16/page.png" } end


local FAMILLES = {}
for _, cat in ipairs(J.Categories or {}) do FAMILLES[#FAMILLES + 1] = { cle = cat.cle, admin = cat.admin, fondateurs = cat.fondateurs } end




local estSuper, estFonda = false, false
local function famillesVisibles()
	local out = {}
	for _, f in ipairs(FAMILLES) do
		if (estSuper or not f.admin) and (estFonda or not f.fondateurs) then out[#out + 1] = f.cle end
	end
	return out
end

local matCache = {}
local function mat(c) local m = matCache[c]; if not m then m = Material(c, "smooth"); matCache[c] = m end return m end

local TITRE = "Kaven.Titre"
local GRAS  = "Kaven.Fort"
local CORPS = "Kaven.Corps"
local PETIT = "Kaven.Petit"
local MINI  = "Kaven.Minuscule"



local frame, sidebar, liste
local onglet = "journal"
local noms = {}
local fiches = {}
local page, aSuite = 0, false
local lblPage, btnAncien, btnRecent
local rafraichirAuto = false
local filtres = {
	journal = { joueur = "", texte = "", depuis = 21600, cats = {} },
	combats = { joueur = "", depuis = 21600, issue = "" },
	morts   = { joueur = "", depuis = 0 },
	argent  = { joueur = "", motif = "", depuis = 21600 },
}
for _, f in ipairs(FAMILLES) do filtres.journal.cats[f.cle] = true end



local function seg(t, c, gras, police) return { t = t, c = c, gras = gras, f = police } end

local function dessinerSegments(segs, x, y, wmax)
	for _, s in ipairs(segs) do
		local f = s.f or (s.gras and GRAS or CORPS)
		surface.SetFont(f)
		local txt = s.t
		if wmax then
			local reste = wmax - x
			if reste <= 4 then break end
			if surface.GetTextSize(txt) > reste then
				while #txt > 1 and surface.GetTextSize(txt .. "...") > reste do txt = string.sub(txt, 1, #txt - 1) end
				txt = txt .. "..."
			end
		end
		draw.SimpleText(txt, f, x, y, s.c or BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + surface.GetTextSize(txt)
		if wmax and x >= wmax then break end
	end
	return x
end

local function texteBrut(segs)
	local t = {}
	for _, s in ipairs(segs) do t[#t + 1] = s.t end
	return table.concat(t)
end



local function ctxDe(s)
	if not isstring(s) or s == "" then return nil end
	local p = string.Explode("|", s)
	return { n = p[1] or "", j = p[2] or "", h = tonumber(p[3]) or 0, r = tonumber(p[4]) or 0, w = p[5] or "", g = p[6] or "" }
end


local ligneCourante



local function nom(sid)
	if not sid or sid == "" then return "?" end
	local r = ligneCourante
	if r and istable(r.data) then
		local c = (sid == r.sid and ctxDe(r.data._a)) or (sid == r.cible and ctxDe(r.data._c)) or nil
		if c and c.n ~= "" then return c.n end
	end
	local n = noms[sid]
	if n and n ~= "" then return n end
	return sid
end


local RANGS = { fondateur = "Fondateur", gerant = "Gérant Serveur", responsable = "Responsable", superadmin = "Superadmin", sadmin = "Super-admin",
	admin = "Admin", modoplus = "Modérateur+", moderateur = "Modérateur", modotest = "Modo test", devassist = "Dev Assistant", helper = "Helper", animateur = "Animateur",
	dev = "Développeur" }
local function nomRang(g)
	if not g or g == "" or g == "user" then return nil end
	return RANGS[g] or (string.upper(string.sub(g, 1, 1)) .. string.sub(g, 2))
end


local function nomArmeC(classe)
	if not classe or classe == "" then return nil end
	local N = KAVEN.Noms and KAVEN.Noms.Armes
	if N and N[classe] and N[classe][1] then return N[classe][1] end
	local sw = weapons.GetStored(classe)
	local pn = sw and sw.PrintName
	if isstring(pn) and pn ~= "" and string.sub(pn, 1, 1) ~= "#" then return pn end
	return classe
end


local couleursMetiers
local function couleurMetier(nomM)
	if not couleursMetiers then
		couleursMetiers = {}
		for _, t in pairs(team.GetAllTeams() or {}) do
			local c = t.Color
			if t.Name and IsColor(c) then
				couleursMetiers[t.Name] = Color(c.r + (255 - c.r) * 0.35, c.g + (255 - c.g) * 0.35, c.b + (255 - c.b) * 0.35)
			end
		end
	end
	return couleursMetiers[nomM] or Color(127, 232, 220)
end

local COUL_PV, COUL_ARM, COUL_RANG = Color(240, 120, 104), Color(110, 170, 240), Color(255, 190, 110)


local function segsContexte(s, tete, out)
	local c = ctxDe(s)
	if not c then return out end
	out = out or {}
	local P = "Kaven.Petit"
	if tete then out[#out + 1] = seg(tete, Color(244, 247, 243, 110), false, P) end
	out[#out + 1] = seg(c.n ~= "" and c.n or "?", Color(244, 247, 243), true, P)
	out[#out + 1] = seg(" → ", Color(244, 247, 243, 110), false, P)
	out[#out + 1] = seg(c.j ~= "" and c.j or "?", couleurMetier(c.j), true, P)
	out[#out + 1] = seg("  " .. c.h .. " PV", COUL_PV, false, P)
	out[#out + 1] = seg("  " .. c.r .. " ARM", COUL_ARM, false, P)
	local w = nomArmeC(c.w)
	if w then out[#out + 1] = seg("  " .. w, Color(191, 148, 232), false, P) end
	local g = nomRang(c.g)
	if g then out[#out + 1] = seg("  " .. g, COUL_RANG, true, P) end
	return out
end


local function ligneContexte(r)
	local d = istable(r.data) and r.data or nil
	if not d or not (d._a or d._c) then return nil end
	local out = segsContexte(d._a, nil, nil)
	out = segsContexte(d._c, out and #out > 0 and "     sur  " or "sur  ", out)
	return out and #out > 0 and out or nil
end


local function ilYa(ts)
	local d = math.max(0, os.time() - (tonumber(ts) or 0))
	if d < 60 then return "à l'instant" end
	if d < 3600 then return "il y a " .. math.floor(d / 60) .. " min" end
	if d < 86400 then return "il y a " .. math.floor(d / 3600) .. " h" end
	return "il y a " .. math.floor(d / 86400) .. " j"
end

local function argent(n)
	n = tonumber(n) or 0
	return string.Comma(math.abs(math.Round(n))) .. " $"
end

local function heure(ts) return KAVEN.Temps.Lisible(ts, "%H:%M:%S") end
local function dateHeure(ts) return KAVEN.Temps.Lisible(ts, "%d/%m/%Y a %H:%M:%S") end

local ZONES = { [1] = "la tête", [2] = "le torse", [3] = "le ventre", [4] = "le bras", [5] = "le bras", [6] = "la jambe", [7] = "la jambe" }

local function aZone(z) if string.sub(z, 1, 3) == "le " then return "au " .. string.sub(z, 4) end return "à " .. z end
local function zoneNom(z) return ZONES[tonumber(z) or 0] end

local function metres(u) local d = tonumber(u); if d and d >= 0 then return math.floor(d / 52.5) .. " m" end end
local function motifNom(m) return (J.Motif and J.Motif(m).nom) or tostring(m or "?") end
local function rbox(r, x, y, w, h, col) draw.RoundedBox(r, x, y, w, h, col) end



local F = {}

F.kill = function(r)
	local d = r.data or {}
	local z, m = zoneNom(d.z), metres(d.dist)
	if not d.t or d.t == "" then
		local causes = { chute = "est mort d'une chute", noyade = "est mort noye", feu = "est mort brule",
			explosion = "est mort dans une explosion", electricite = "est mort electrocute", ecrasement = "est mort ecrase" }
		return { seg(d.v or nom(r.cible), BLANC, true), seg("  " .. (causes[d.env] or "est mort"), FAIBLE) }
	end
	local s = { seg(d.t, BLANC, true) }
	if d.tj then s[#s + 1] = seg(" (" .. d.tj .. ")", TFAIBLE) end
	s[#s + 1] = seg(" a tue ", FAIBLE); s[#s + 1] = seg(d.v or nom(r.cible), BLANC, true)
	if d.vj then s[#s + 1] = seg(" (" .. d.vj .. (d.vr and ", recherche" or "") .. ")", TFAIBLE) end
	if d.arme and d.arme ~= "?" then s[#s + 1] = seg(" avec un ", FAIBLE); s[#s + 1] = seg(d.arme, ARME, true) end
	if z then s[#s + 1] = seg("  (touché " .. aZone(z) .. (m and (", à " .. m) or "") .. ")", FAIBLE)
	elseif m then s[#s + 1] = seg("  (a " .. m .. ")", FAIBLE) end

	if d.vw then s[#s + 1] = seg("  -- la victime tenait : ", FAIBLE); s[#s + 1] = seg(d.vw, d.va and ARME or FAIBLE, d.va and true or false)
	elseif d.vj then s[#s + 1] = seg("  -- la victime n'avait rien en main", FAIBLE) end
	return s
end

F.chat = function(r)
	local d = r.data or {}
	local s = { seg(nom(r.sid), TURQC, true) }
	if d.c == "equipe" then s[#s + 1] = seg(" (equipe)", TFAIBLE) end
	s[#s + 1] = seg(" : " .. tostring(d.m or ""), BLANC)
	return s
end

F.arrest = function(r)
	local d = r.data or {}
	local s = { seg(d.t or nom(r.sid), BLANC, true), seg(" a arrete ", FAIBLE), seg(d.v or nom(r.cible), BLANC, true) }
	if d.duree then s[#s + 1] = seg(" (pour " .. d.duree .. " secondes)", FAIBLE) end
	return s
end

F.job_change = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(" a change de metier de ", FAIBLE),
		seg(tostring(d.de or "?"), FAIBLE, true), seg(" pour ", FAIBLE), seg(tostring(d.vers or "?"), TURQC, true) }
end


local function sourceArgent(d)
	local o = d.o
	if not o and isstring(d.detail) then o = string.match(d.detail, "^via (.+)$") end
	if o == "DarkRP" then o = nil end
	local lisible = o and J.Origine and J.Origine(o) or o
	if lisible then return lisible end
	return d.motif and motifNom(d.motif) or nil
end
F.money_faucet = function(r)
	local d = r.data or {}
	local src = sourceArgent(d)
	return { seg(nom(r.sid), BLANC, true), seg(" a gagné ", FAIBLE), seg(argent(r.amount), VERT, true),
		seg(src and "  —  " or "", FAIBLE), seg(src or "", OR, true) }
end
F.money_sink = function(r)
	local d = r.data or {}
	local src = sourceArgent(d)
	return { seg(nom(r.sid), BLANC, true), seg(" a dépensé ", FAIBLE), seg(argent(r.amount), ROUGE, true),
		seg(src and "  —  " or "", FAIBLE), seg(src or "", OR, true) }
end
F.transfer = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(" a donne ", FAIBLE), seg(argent(r.amount), VERT, true),
		seg(" a ", FAIBLE), seg(d.a or nom(r.cible), BLANC, true) }
end
F.purchase = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(" a achete ", FAIBLE), seg(tostring(d.sku or d.article or "?"), HIGHL, true),
		seg(r.amount and (" pour " .. argent(r.amount)) or "", FAIBLE) }
end

F.prop_spawn = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(" a fait apparaitre un prop ", FAIBLE), seg(tostring(d.m or "?"), ARME) }
end
F.tool_used = function(r)
	local d = r.data or {}
	local s = { seg(nom(r.sid), BLANC, true), seg(" a utilise l'outil ", FAIBLE), seg(tostring(d.o or "?"), HIGHL, true),
		seg(" sur ", FAIBLE), seg(tostring(d.sur or "?"), FAIBLE, true) }
	if d.m then s[#s + 1] = seg(" (" .. d.m .. ")", ARME) end
	if d.p then s[#s + 1] = seg(" appartenant a ", FAIBLE); s[#s + 1] = seg(d.p, BLANC, true) end
	return s
end

F.net_reject = function(r)
	local d = r.data or {}
	local qui = (r.sid and r.sid ~= "") and nom(r.sid) or "Le serveur"
	return { seg(qui, BLANC, true), seg(" : message reseau refuse (", FAIBLE),
		seg(tostring(d.motif or d.message or d.code or "?"), ROUGE), seg(")", FAIBLE) }
end
F.cheat_flag = function(r)
	local d = r.data or {}

	local t = { seg(nom(r.sid), BLANC, true), seg(" : anti-triche, ", FAIBLE),
		seg(tostring(d.nom or d.type or "?"), ROUGE, true) }
	if d.detail then t[#t + 1] = seg(" — " .. tostring(d.detail), FAIBLE) end
	t[#t + 1] = seg(string.format("  (+%s, score %s)", tostring(d.poids or "?"), tostring(d.score or "?")), FAIBLE)
	return t
end
local SANCTIONS_AC = { renvoi = "renvoyé d'office", renvoi_staff = "renvoyé", ban = "BANNI d'office", ban_staff = "BANNI",
	avert = "averti à l'écran", blanchi = "dossier remis à zéro", props = "privé de construction" }
F.ac_sanction = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(" : " .. (SANCTIONS_AC[d.quoi] or tostring(d.quoi or "?")), ROUGE, true),
		seg(" par ", FAIBLE), seg(tostring(d.par or "?"), BLANC, true),
		seg(d.raison and (" — " .. tostring(d.raison)) or "", FAIBLE) }
end

local QUOI_STAFF = { staff_sanction = "sanction", staff_commande = "commande", staff_limite = "LIMITE ATTEINTE",
	staff_grade = "refusé (grade)", staff_raz = "limites remises à zéro" }
F.report = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(" : " .. (QUOI_STAFF[d.quoi] or tostring(d.quoi or "?")) .. " ", FAIBLE),
		seg(tostring(d.detail or ""), (d.quoi == "staff_limite" or d.quoi == "staff_grade") and ROUGE or BLANC, true) }
end
F.config_change = function(r)
	local d = r.data or {}
	return { seg("Reglage ", FAIBLE), seg(tostring(d.cle or "?"), TURQC, true), seg(" modifie : ", FAIBLE),
		seg(tostring(d.avant or "?"), FAIBLE), seg("  ->  ", FAIBLE), seg(tostring(d.apres or "?"), BLANC, true) }
end
F.flag_set = function(r)
	local d = r.data or {}
	return { seg("Drapeau ", FAIBLE), seg(tostring(d.drapeau or d.nom or "?"), TURQC, true), seg(" sur ", FAIBLE), seg(nom(r.sid), BLANC, true) }
end
F.racket = function(r)
	local d = r.data or {}
	local s = { seg(nom(r.sid), BLANC, true), seg(" a rackette ", FAIBLE), seg(d.v or nom(r.cible), BLANC, true) }
	if d.somme then s[#s + 1] = seg(" pour " .. argent(d.somme), OR) end
	if d.issue then s[#s + 1] = seg(" (" .. d.issue .. ")", FAIBLE) end
	return s
end

F.article_publie = function(r) local d = r.data or {} return { seg(nom(r.sid), BLANC, true), seg(" a publié l'article ", FAIBLE), seg("« " .. tostring(d.t or "?") .. " »", TURQC, true) } end
F.article_supprime = function(r) local d = r.data or {} return { seg(nom(r.sid), BLANC, true), seg(d.staff and " (staff) a supprimé l'article " or " a supprimé son article ", FAIBLE), seg("« " .. tostring(d.t or "?") .. " »", TURQC, true) } end
F.session_start = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(d.reprise and " est revenu en jeu (même session)" or " est arrivé en jeu", FAIBLE) }
end
F.session_end = function(r)
	local d = r.data or {}
	return { seg(nom(r.sid), BLANC, true), seg(d.motif == "inactif" and " est inactif (fin de la session de jeu)" or " a fini sa session de jeu", FAIBLE),
		seg(r.amount and ("  (après " .. r.amount .. " min)") or "", TFAIBLE) }
end
F.first_spawn = function(r) return { seg(nom(r.sid), OR, true), seg(" découvre le serveur pour la première fois", FAIBLE) } end





local function sN(t) return seg(tostring(t or "?"), BLANC, true) end
local function sT(t) return seg(t, FAIBLE) end
local function sA(t) return seg(tostring(t or "?"), ARME, true) end
local function sM(n) return seg(argent(n), VERT, true) end
local function sR(t) return seg(t, ROUGE, true) end
local function sP(t) return seg(t, TFAIBLE) end
local function guil(t) return "« " .. tostring(t or "") .. " »" end
local function plur(n, mot) n = tonumber(n) or 0; return n .. " " .. mot .. (n > 1 and "s" or "") end


F.combat = function(r)
	local d = r.data or {}
	local a, b = d.a or nom(r.sid), d.b or nom(r.cible)
	local s = { sN(a) }
	if d.ja then s[#s + 1] = sP(" (" .. d.ja .. ")") end
	s[#s + 1] = sT(" a attaqué ")
	s[#s + 1] = sN(b)
	if d.jb then s[#s + 1] = sP(" (" .. d.jb .. (d.rb and ", recherché" or "") .. ")") end
	s[#s + 1] = sT(" : ")
	s[#s + 1] = sR(plur(d.ca, "coup") .. ", " .. (d.da or 0) .. " dégâts")
	if d.wa and d.wa ~= "?" then s[#s + 1] = sT(" avec "); s[#s + 1] = sA(d.wa) end
	if d.ta then s[#s + 1] = sT(" (" .. d.ta .. " à la tête)") end
	if (tonumber(d.cb) or 0) > 0 then
		s[#s + 1] = sT(" ; riposte : ")
		s[#s + 1] = seg(plur(d.cb, "coup") .. ", " .. (d.db or 0) .. " dégâts", TURQC, true)
		if d.wb and d.wb ~= "?" then s[#s + 1] = sT(" avec "); s[#s + 1] = sA(d.wb) end
		if d.tb then s[#s + 1] = sT(" (" .. d.tb .. " à la tête)") end
	else
		s[#s + 1] = sT(" ; pas de riposte")
		if d.hb then
			s[#s + 1] = sT(" (" .. b .. " tenait : ")
			s[#s + 1] = seg(d.hb, d.hbArme and ARME or FAIBLE, d.hbArme and true or false)
			s[#s + 1] = sT(")")
		else
			s[#s + 1] = sT(" (" .. b .. " avait les mains vides)")
		end
	end
	local i = d.i
	if i == "mort_b" then s[#s + 1] = sR("  ->  " .. b .. " est mort")
	elseif i == "mort_a" then s[#s + 1] = sR("  ->  " .. a .. " est mort")
	elseif i == "morts" then s[#s + 1] = sR("  ->  les deux sont morts")
	elseif i == "deco_a" then s[#s + 1] = seg("  ->  " .. a .. " s'est déconnecté en plein combat", OR, true)
	elseif i == "deco_b" then s[#s + 1] = seg("  ->  " .. b .. " s'est déconnecté en plein combat", OR, true)
	else s[#s + 1] = seg("  ->  personne n'est mort", VERT, true) end
	local m = metres(d.m)
	s[#s + 1] = sP("  (" .. string.format("%.1f", tonumber(d.du) or 0) .. " s" .. (m and (", à " .. m) or "") .. ")")
	return s
end

F.taser = function(r)
	local d = r.data or {}
	if not d.t then return { sN(d.v or nom(r.cible)), sT(" a été tasé") } end
	local s = { sN(d.t), sT(" a tasé "), sN(d.v or nom(r.cible)) }
	if d.m then s[#s + 1] = sP("  (à " .. d.m .. " m)") end
	return s
end
F.assomme = function(r)
	local d = r.data or {}
	if not d.t then return { sN(d.v or nom(r.cible)), sT(" a été assommé") } end
	return { sN(d.t), sT(" a assommé "), sN(d.v or nom(r.cible)) }
end
F.depouille = function(r)
	local d = r.data or {}
	return { sN(d.t or nom(r.sid)), sT(" a confisqué les armes de "), sN(d.v or nom(r.cible)), sP("  (assommé)") }
end


F.event_mort = function(r)
	local d = r.data or {}
	local s = { sN(d.t or nom(r.sid)), sT(" a éliminé "), sN(d.v or nom(r.cible)), sT(" pendant l'event") }
	if d.f then s[#s + 1] = sP("  (" .. tostring(d.f) .. ")") end
	s[#s + 1] = sP("  réapparu avec ses affaires")
	return s
end

F.remboursement = function(r)
	local d = r.data or {}
	local s = { sN(d.s or nom(r.sid)), sT(" a remboursé "), sN(d.v or nom(r.cible)) }
	if d.mt then s[#s + 1] = sP("  (mort de " .. heure(d.mt) .. (d.k and (", tué par " .. d.k) or "") .. ")") end
	if d.a and d.a ~= "" then s[#s + 1] = sT(" : "); s[#s + 1] = sA(d.a) end
	if (tonumber(d.g) or 0) > 0 then s[#s + 1] = sT(", gilet " .. d.g) end
	if (tonumber(d.m) or 0) > 0 then s[#s + 1] = sT(", " .. d.m .. " munitions") end
	if (tonumber(r.amount) or 0) > 0 then s[#s + 1] = sT(", "); s[#s + 1] = sM(r.amount) end
	if d.p then s[#s + 1] = sP("  (déjà sur lui : " .. tostring(d.p) .. ")") end
	if d.x then s[#s + 1] = sR("  argent refusé : " .. tostring(d.x)) end
	return s
end

F.unarrest = function(r)
	local d = r.data or {}
	if not d.t then return { sN(d.v or nom(r.cible)), sT(" est sorti de prison") } end
	return { sN(d.t), sT(" a libéré "), sN(d.v or nom(r.cible)), sT(" de prison") }
end
F.wanted = function(r)
	local d = r.data or {}
	local s = { sN(d.t or "La ville"), sT(" a lancé un avis de recherche sur "), sN(d.v or nom(r.cible)) }
	if d.r and d.r ~= "" then s[#s + 1] = sT(" : "); s[#s + 1] = seg(d.r, BLANC) end
	return s
end
F.unwanted = function(r)
	local d = r.data or {}
	if not d.t then return { sT("L'avis de recherche de "), sN(d.v or nom(r.cible)), sT(" est levé") } end
	return { sN(d.t), sT(" a levé l'avis de recherche de "), sN(d.v or nom(r.cible)) }
end
F.warrant = function(r)
	local d = r.data or {}
	local s = { sN(d.t or "?"), sT(" a obtenu un mandat de perquisition contre "), sN(d.v or nom(r.cible)) }
	if d.r and d.r ~= "" then s[#s + 1] = sT(" : "); s[#s + 1] = seg(d.r, BLANC) end
	return s
end
F.unwarrant = function(r)
	local d = r.data or {}
	local s = { sT("Le mandat contre "), sN(d.v or nom(r.cible)), sT(" est levé") }
	if d.t then s[#s + 1] = sT(" par "); s[#s + 1] = sN(d.t) end
	return s
end
F.menotte = function(r)
	local d = r.data or {}
	if not d.t then return { sN(d.v or nom(r.cible)), sT(" a été menotté") } end
	return { sN(d.t), sT(" a menotté "), sN(d.v or nom(r.cible)) }
end
local DEMENOTTE = { arrete = "  (emmené en prison)", mort = "  (mort)", auto = "  (libéré tout seul au bout de 5 min)" }
F.demenotte = function(r)
	local d = r.data or {}
	if d.t and not d.c then return { sN(d.t), sT(" a démenotté "), sN(d.v or nom(r.cible)) } end
	return { sN(d.v or nom(r.cible)), sT(" n'est plus menotté"), sP(DEMENOTTE[d.c] or "") }
end
F.fouille = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a fouillé "), sN(d.v or nom(r.cible)), sT(" : ") }
	if d.a and d.a ~= "" then s[#s + 1] = sA(d.a) else s[#s + 1] = sT("rien trouvé") end
	return s
end
F.confiscation = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a confisqué à "), sN(d.v or nom(r.cible)), sT(" : "), sA((d.a and d.a ~= "") and d.a or "rien") }
end
F.prison = function(r)
	local d = r.data or {}
	local mn = math.max(1, math.Round((tonumber(d.s) or 0) / 60))
	local s = { sN(d.t or nom(r.sid)), sT(" a écroué "), sN(d.v or nom(r.cible)), sT(" pour "), sR(mn .. " min") }
	if d.i and d.i ~= "" then s[#s + 1] = sT(" : "); s[#s + 1] = seg(d.i, BLANC) end
	return s
end
F.service_police = function(r)
	local d = r.data or {}
	if d.fin then return { sN(nom(r.sid)), sT(" a fini son service"), sP(d.m and ("  (" .. d.m .. ")") or "") } end
	return { sN(nom(r.sid)), sT(" a pris son service"), sP("  (" .. tostring(d.m or "?") .. (d.b and d.b ~= "" and (", " .. d.b) or "") .. ")") }
end
F.demote = function(r)
	local d = r.data or {}
	local s = { sN(d.t or "Le vote"), sT(" a rétrogradé "), sN(d.v or nom(r.cible)) }
	if d.j then s[#s + 1] = sP(" (" .. d.j .. ")") end
	if d.r and d.r ~= "" then s[#s + 1] = sT(" : "); s[#s + 1] = seg(d.r, BLANC) end
	return s
end
F.couvre_feu = function(r)
	local d = r.data or {}
	return { sN(d.t or "Le maire"), sT(d.fin and " a levé le couvre-feu" or " a lancé le couvre-feu") }
end
F.nom_change = function(r)
	local d = r.data or {}
	return { sN(d.de or nom(r.sid)), sT(" a changé de nom RP : "), sN(d.vers) }
end

local GENRES_F4 = { entite = "", caisse = "une caisse de ", arme = "l'arme ", munitions = "des munitions ",
	nourriture = "à manger : ", vehicule = "le véhicule " }
F.achat_f4 = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a acheté " .. (GENRES_F4[d.g] or "")), sA(d.n), sT(" au F4 pour "), sM(r.amount) }
end
F.argent_lache = function(r) return { sN(nom(r.sid)), sT(" a posé "), sM(r.amount), sT(" au sol") } end
F.argent_ramasse = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a ramassé "), sM(r.amount) }
	if d.de then s[#s + 1] = sT(" (posés par "); s[#s + 1] = sN(d.de); s[#s + 1] = sT(")") end
	return s
end
F.argent_donne = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a donné "), sM(r.amount), sT(" à "), sN(d.a or nom(r.cible)) }
end
F.cheque = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a écrit un chèque de "), sM(r.amount), sT(" pour "), sN(d.a or nom(r.cible)) }
end
F.cheque_encaisse = function(r)
	local d = r.data or {}
	if d.ok then return { sN(nom(r.sid)), sT(" a encaissé un chèque de "), sM(r.amount) } end
	return { sN(nom(r.sid)), sT(" a ramassé le chèque de "), sM(r.amount), sT(" destiné à "), sN(d.a or nom(r.cible)), sP("  (refusé)") }
end
F.paiement_tpe = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a payé "), sM(r.amount), sT(" par carte à "), sN(d.a or nom(r.cible)) }
	if d.m then s[#s + 1] = sP(" (" .. d.m .. ")") end
	if d.l then s[#s + 1] = sT(" : "); s[#s + 1] = seg(d.l, BLANC) end
	return s
end
F.cheque_dechire = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a déchiré un chèque de "), sM(r.amount), sT(" (pour "), sN(d.a or nom(r.cible)), sT(")") }
end
F.tirage = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a gagné le tirage au sort : "), sA(d.lot) }
	if (tonumber(r.amount) or 0) > 0 then s[#s + 1] = sT(" ("); s[#s + 1] = sM(r.amount); s[#s + 1] = sT(")") end
	if d.participants then s[#s + 1] = sP("  (" .. d.participants .. " participants)") end
	return s
end
F.vehicule_achat = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a acheté la voiture "), sA(d.n), sT(" pour "), sM(r.amount) }
end
F.vehicule_vente = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a revendu la voiture "), sA(d.n) }
end

F.arme_lachee = function(r) local d = r.data or {} return { sN(nom(r.sid)), sT(" a lâché son arme "), sA(d.w), sT(" au sol") } end
F.arme_ramassee = function(r) local d = r.data or {} return { sN(nom(r.sid)), sT(" a ramassé l'arme "), sA(d.w) } end



local function sourceEquipement(d, defaut)
	local parts = {}
	local o = d.o
	local darkrp = o == "darkrp" or (isstring(o) and string.sub(o, 1, 7) == "darkrp:")
	local quand = d.ap and "à l'apparition" or d.mt and "à la prise du métier" or nil
	if darkrp then
		parts[#parts + 1] = "dotation du métier" .. (quand and (", " .. quand) or "")
		o = nil
	elseif quand then
		parts[#parts + 1] = quand
	end

	local lisible = d.s or (o and J.Origine and J.Origine(o)) or nil
	if lisible then parts[#parts + 1] = lisible end
	if d.de then parts[#parts + 1] = "appartenait à " .. d.de end
	if #parts == 0 and defaut then parts[1] = defaut end
	return table.concat(parts, " · ")
end
F.arme_equipee = function(r)
	local d = r.data or {}
	local plusieurs = (tonumber(d.n) or 1) > 1
	local src = sourceEquipement(d, "ramassée au sol")
	return { sN(nom(r.sid)), sT(plusieurs and " s'est équipé des armes " or " s'est équipé de l'arme "), sA(d.w),
		seg(src ~= "" and "  —  " or "", FAIBLE), seg(src, OR, true) }
end
F.kevlar = function(r)
	local d = r.data or {}
	local armure = "de " .. tostring(d.a or 0) .. " à " .. tostring(d.b or "?")
	local s = { sN(nom(r.sid)), sT(d.s and " a mis du kevlar : armure " or " a reçu du kevlar : armure "), sA(armure) }
	local src = sourceEquipement(d)
	if src ~= "" then s[#s + 1] = seg("  —  ", FAIBLE); s[#s + 1] = seg(src, OR, true) end
	return s
end
F.caisse_ouverte = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a ouvert une caisse de "), sA(d.n) }
	if d.o then s[#s + 1] = sT(" appartenant à "); s[#s + 1] = sN(d.o) end
	return s
end
F.sac_range = function(r) local d = r.data or {} return { sN(nom(r.sid)), sT(" a rangé "), sA(d.o), sT(" dans son sac") } end
F.sac_sorti = function(r) local d = r.data or {} return { sN(nom(r.sid)), sT(" a sorti "), sA(d.o), sT(" de son sac") } end
F.sac_donne = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a donné "), sA(d.o), sT(" à "), sN(d.a or nom(r.cible)), sP("  (sac)") }
end

F.avis = function(r) local d = r.data or {} return { sN(nom(r.sid)), sT(" a posé un panneau : "), seg(guil(d.t), BLANC) } end
F.agenda = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a écrit dans l'agenda " .. (d.a and (d.a .. " ") or "") .. ": "), seg(guil(d.t), BLANC) }
end

F.annonce_admin = function(r)
	local d = r.data or {}

	local H = KAVEN.AnnoncesAdmin
	local style = d.s and d.s ~= "annonce" and H and H.TonParCle and H.TonParCle[d.s]
	local s = { sN(d.a or nom(r.sid)), sT(d.c == "staff" and " a prévenu le staff : "
		or (" a fait une annonce" .. (style and (" " .. style.nom) or "") .. " à tout le serveur : ")),
		seg(guil(d.t), BLANC, true) }
	if d.m and d.m ~= "" then s[#s + 1] = seg("  " .. tostring(d.m), BLANC) end
	s[#s + 1] = sP("  (" .. tostring(d.d or "?") .. " s, " .. plur(d.n, "destinataire") .. ")")
	return s
end


local LISTE_METIER = {
	renvoi = " a renvoyé ", interdit = " a interdit ", leve = " a levé l'interdiction de ", chef = " a nommé chef ",
	plus_chef = " a retiré le titre de chef à ", grade = " a posé le grade de ",
}
F.liste_metier = function(r)
	local d = r.data or {}
	local m = tostring(d.m or "?")
	if d.a == "liste_blanche_on" then return { sN(d.t or nom(r.sid)), sT(" a mis sur liste blanche le métier "), sN(m) } end
	if d.a == "liste_blanche_off" then return { sN(d.t or nom(r.sid)), sT(" a ouvert à tous le métier "), sN(m) } end
	local s = { sN(d.t or nom(r.sid)), sT(LISTE_METIER[d.a] or (" (" .. tostring(d.a) .. ") ")), sN(d.v or nom(r.cible)) }
	if d.a == "grade" then
		s[#s + 1] = sT(" : ") s[#s + 1] = sN(d.g or "?") s[#s + 1] = sP("  (" .. m .. ")")
	else
		s[#s + 1] = sT(" du métier ")
		s[#s + 1] = sN(m)
	end
	if d.d then s[#s + 1] = sR("  " .. tostring(d.d)) end
	if d.r and d.r ~= "" then s[#s + 1] = sT(" : ") s[#s + 1] = seg(tostring(d.r), BLANC) end
	return s
end

local GENRES_Q = { entite = "l'entité ", pnj = "le PNJ ", arme = "l'arme ", ragdoll = "le ragdoll ", effet = "l'effet " }
F.ent_spawn = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a fait apparaître " .. (GENRES_Q[d.g] or "")), sA(d.c or d.m) }
	if d.c and d.m then s[#s + 1] = sP(" (" .. d.m .. ")") end
	return s
end
F.physgun = function(r)
	local d = r.data or {}
	if d.j then return { sN(nom(r.sid)), sT(" a pris "), sN(d.o), sT(" au physgun") } end
	local s = { sN(nom(r.sid)), sT(" a pris au physgun "), sA(d.o) }
	if d.p then s[#s + 1] = sT(" appartenant à "); s[#s + 1] = sN(d.p) end
	return s
end
F.annuler = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a annulé (Z) : "), sA(d.n) }
end

F.porte_achat = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a acheté "), sA(d.p), sT(" pour "), sM(r.amount) }
end
F.porte_vente = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a revendu "), sA(d.p) }
	if (tonumber(r.amount) or 0) > 0 then s[#s + 1] = sT(" (rendu "); s[#s + 1] = sM(r.amount); s[#s + 1] = sT(")") end
	return s
end
F.porte_verrou = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(d.f and " a verrouillé " or " a déverrouillé "), sA(d.p) }
	if d.o then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end
F.crochetage = function(r)
	local d = r.data or {}
	local verbe = (d.e == "ok" and " a crocheté ") or (d.e == "rate" and " a raté le crochetage de ") or " commence à crocheter "
	local s = { sN(nom(r.sid)), (d.e == "ok") and sR(verbe) or sT(verbe), sA(d.p) }
	if d.o then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end
F.belier = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), d.ok and sR(" a enfoncé au bélier ") or sT(" a donné un coup de bélier sans effet sur "), sA(d.p) }
	if d.o then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end
F.keypad_crack = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sR(" a cracké un keypad") }
	if d.o then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end
F.vehicule_sortie = function(r) local d = r.data or {} return { sN(nom(r.sid)), sT(" a sorti le véhicule "), sA(d.n) } end
F.vehicule_monte = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" est monté dans "), sA(d.n), sP(" (" .. (d.p or "?") .. ")") }
	if d.o and d.o ~= nom(r.sid) then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end
F.vehicule_descend = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" est descendu de "), sA(d.n), sP(" (" .. (d.p or "?") .. ")") }
	if d.o and d.o ~= nom(r.sid) then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end


local function deCible(c)
	c = tostring(c or "?")
	if string.sub(c, 1, 3) == "le " then return "du " .. string.sub(c, 4) end
	if string.sub(c, 1, 4) == "les " then return "des " .. string.sub(c, 5) end
	return "de " .. c
end
F.braquage = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)) }
	if d.j then s[#s + 1] = sP(" (" .. d.j .. ")") end
	s[#s + 1] = sR(" a lancé le braquage ")
	s[#s + 1] = sA(deCible(d.c))
	return s
end
F.braquage_fin = function(r)
	local d = r.data or {}
	if d.ok then
		return { sT("Braquage "), sA(deCible(d.c)), seg(" réussi", VERT, true), sT(" par "), sN(d.t or nom(r.sid)), sT(" : "), sM(r.amount) }
	end
	local s = { sT("Braquage "), sA(deCible(d.c)), sR(" raté") }
	if d.t then s[#s + 1] = sT(" ("); s[#s + 1] = sN(d.t); s[#s + 1] = sT(")") end
	return s
end
F.loi = function(r)
	local d = r.data or {}
	if d.q == "reset" then return { sN(d.t or "Le maire"), sT(" a remis les lois à zéro") } end
	return { sN(d.t or "Le maire"), sT(d.q == "retrait" and " a retiré la loi n°" or " a ajouté la loi n°"),
		sT(tostring(d.n or "?") .. " : "), seg(guil(d.l), BLANC) }
end

F.imprimante_retrait = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sT(" a retiré "), sM(r.amount), sT(" d'une imprimante") }
	if d.o and d.o ~= nom(r.sid) then s[#s + 1] = sR(" appartenant à "); s[#s + 1] = sN(d.o) end
	return s
end
F.imprimante_piratee = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sR(" a piraté une imprimante") }
	if d.o then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end
F.imprimante_detruite = function(r)
	local d = r.data or {}
	local s = { sN(nom(r.sid)), sR(" a détruit une imprimante") }
	if d.o then s[#s + 1] = sT(" de "); s[#s + 1] = sN(d.o) end
	return s
end


local function motifDeco(m, v)
	m = tostring(m or "")
	local b = string.lower(m)

	if v == 0 then
		if string.find(b, "ban", 1, true) or string.find(b, "kick", 1, true) then
			return "a quitté le serveur avec un message de sanction que le serveur n'a PAS donné (aucun kick ni ban) : " .. m, ROUGE
		end
		return "a quitté le serveur (raison non vérifiée par le serveur : " .. m .. ")", FAIBLE
	end
	if string.find(b, "disconnect by user", 1, true) then return "a quitté le serveur", FAIBLE end
	if string.find(b, "timed out", 1, true) or string.find(b, "timing out", 1, true) then return "a perdu la connexion (crash ou coupure)", OR end
	if string.find(b, "kicked", 1, true) then return "a été expulsé : " .. m, ROUGE end
	if string.find(b, "ban", 1, true) then return "a été banni : " .. m, ROUGE end
	return "s'est déconnecté : " .. m, FAIBLE
end
F.deconnexion = function(r)
	local d = r.data or {}
	local txt, col = motifDeco(d.m, tonumber(d.v))

	local c = ctxDe(d._a)
	local rp = d.p or (c and c.n ~= "" and c.n) or nil
	local s = { sN(rp or d.n or nom(r.sid)) }
	if rp and d.n and d.n ~= rp then s[#s + 1] = sP(" (Steam : " .. d.n .. ")") end
	s[#s + 1] = seg(" " .. txt, col, col ~= FAIBLE)
	return s
end



F.connect_attempt = function(r)
	local d = r.data or {}
	return { sN(d.pseudo or nom(r.sid)), sT(" se connecte au serveur (écran de chargement)") }
end
F.afk = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(tonumber(d.on) == 1 and " est passé AFK" or " n'est plus AFK") }
end
F.loterie = function(r)
	local d = r.data or {}
	if d.q == "lancee" then return { sN(nom(r.sid)), sT(" a lancé une loterie, mise : "), sM(r.amount) } end
	if d.q == "participe" then return { sN(nom(r.sid)), sT(" participe à la loterie") } end
	if d.q == "gagne" then return { sN(nom(r.sid)), sT(" a gagné la loterie : "), sM(r.amount), sP("  (" .. plur(d.n, "participant") .. ")") } end
	return { sT("La loterie est annulée"), sP("  (" .. plur(d.n, "participant") .. ")") }
end
F.licence = function(r)
	local d = r.data or {}
	return { sN(r.sid and nom(r.sid) or "Le serveur"), sT(" a donné un permis d'arme à "), sN(d.t or nom(r.cible)) }
end
F.coproprio = function(r)
	local d = r.data or {}
	if d.q == "retrait" then return { sN(nom(r.sid)), sT(" a retiré "), sN(d.t or nom(r.cible)), sT(" des co-propriétaires de "), sA(d.p) } end
	return { sN(nom(r.sid)), sT(" a ajouté "), sN(d.t or nom(r.cible)), sT(" comme co-propriétaire de "), sA(d.p) }
end
F.vote = function(r)
	local d = r.data or {}
	return { sT("Vote lancé : "), seg(guil(d.q), BLANC, true), d.t and sP("  (concerne " .. d.t .. ")") or sP("") }
end
F.job_refuse = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" n'a pas pu prendre le métier "), sA(d.m), sT(" : "), sR(tostring(d.r or "refusé")),
		d.n and sP("  (niveau " .. tostring(d.n) .. ")") or sP("") }
end
F.niveau_recompense = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a récupéré la récompense du niveau "), seg(tostring(d.palier or "?"), OR, true),
		sP("  (niveau actuel " .. tostring(d.niveau or "?") .. ")") }
end
F.caisse_cles = function(r)
	local d = r.data or {}
	local n = tonumber(r.amount) or 0
	return { sN(nom(r.sid)), sT(n < 0 and " perd " or " reçoit "), seg(plur(math.abs(n), "clé"), OR, true),
		sT(" de la caisse "), sA(d.caisse), d.motif and sP("  (" .. tostring(d.motif) .. ")") or sP("") }
end
F.caisse_skin = function(r)
	local d = r.data or {}
	if d.contrat then return { sN(nom(r.sid)), sT(" a échangé des skins contre "), sA(d.skin), sT(" (caisse "), sA(d.caisse), sT(")") } end
	return { sN(nom(r.sid)), sT(" a ouvert la caisse "), sA(d.caisse), sT(" et obtenu "), seg(tostring(d.skin or "?"), OR, true),
		d.palier and sP("  (palier " .. tostring(d.palier) .. ")") or sP("") }
end
F.caisse_marche = function(r)
	local d = r.data or {}
	if d.quoi == "annonce" then return { sN(nom(r.sid)), sT(" met en vente "), sA(d.skin or d.objet), sT(" pour "), sM(r.amount) } end
	if d.quoi == "retrait" then return { sN(nom(r.sid)), sT(" retire son annonce du marché") } end
	return { sN(nom(r.sid)), sT(" a acheté au marché un skin de "), sN(nom(r.cible)), sT(" pour "), sM(r.amount) }
end
F.piratage = function(r)
	local d = r.data or {}
	return { sN(nom(r.sid)), sT(" a tenté un piratage"), d.victime and sT(" sur ") or sP(""), d.victime and sN(d.victime) or sP(""),
		sT(" : "), seg(tostring(d.issue or "?"), OR, true) }
end

local function formatDefaut(r)
	local desc = (J.TypesJournal and J.TypesJournal[r.type]) or tostring(r.type or "?")
	local s = { seg(r.sid and nom(r.sid) or "Le serveur", BLANC, true), seg("  —  " .. desc, FAIBLE) }
	if r.cible and r.cible ~= "" then s[#s + 1] = seg("  →  ", FAIBLE); s[#s + 1] = seg(nom(r.cible), BLANC, true) end
	if r.amount then s[#s + 1] = seg("  " .. argent(r.amount), OR) end
	if istable(r.data) then
		for k, v in SortedPairs(r.data) do
			if k ~= "_a" and k ~= "_c" then s[#s + 1] = seg("  " .. tostring(k) .. " : " .. tostring(v), TFAIBLE) end
		end
	end
	return s
end



local function phrasePour(r)
	local avant = ligneCourante
	ligneCourante = r
	local f = F[r.type]
	local ok, s = pcall(function() return (f and f(r)) or formatDefaut(r) end)
	if not ok or not istable(s) then ok, s = pcall(formatDefaut, r) end
	ligneCourante = avant
	return (ok and istable(s)) and s or { seg(tostring(r.type or "?"), FAIBLE) }
end



local function viderListe()
	if not IsValid(liste) then return end
	local t = liste.GetCanvas and liste:GetCanvas()
	if IsValid(t) then t:Clear() else liste:Clear() end
end

local function envoyer(action, ecrire)
	net.Start(J.Net.menu); net.WriteUInt(action, 4); ecrire(); net.SendToServer()
end
local function chargerJournal()
	local f = filtres.journal
	local cles = {}
	for _, cle in ipairs(famillesVisibles()) do if f.cats[cle] then cles[#cles + 1] = cle end end
	envoyer(J.Actions.recherche, function()
		net.WriteString(string.sub(f.joueur, 1, 64)); net.WriteString(string.sub(f.texte, 1, 64))
		net.WriteUInt(math.max(0, f.depuis), 32); net.WriteUInt(math.Clamp(page, 0, 100000), 16)
		net.WriteUInt(#cles, 8); for _, c in ipairs(cles) do net.WriteString(c) end
	end)
end
local function chargerMorts()
	local f = filtres.morts
	envoyer(J.Actions.morts, function()
		net.WriteString(string.sub(f.joueur, 1, 64)); net.WriteUInt(math.max(0, f.depuis), 32); net.WriteUInt(math.Clamp(page, 0, 100000), 16)
	end)
end
local function chargerArgent()
	local f = filtres.argent
	envoyer(J.Actions.argent, function()
		net.WriteString(string.sub(f.joueur, 1, 64)); net.WriteString(string.sub(f.motif, 1, 32))
		net.WriteUInt(math.max(0, f.depuis), 32); net.WriteUInt(math.Clamp(page, 0, 100000), 16)
	end)
end
local function chargerCombats()
	local f = filtres.combats
	envoyer(J.Actions.combats, function()
		net.WriteString(string.sub(f.joueur, 1, 64)); net.WriteUInt(math.max(0, f.depuis), 32)
		net.WriteUInt(math.Clamp(page, 0, 100000), 16); net.WriteString(string.sub(f.issue or "", 1, 8))
	end)
end
local function charger()
	if onglet == "journal" then chargerJournal() elseif onglet == "combats" then chargerCombats()
	elseif onglet == "morts" then chargerMorts() else chargerArgent() end
end
local function chargerPage0() page = 0; charger() end
local function majPagination()
	if IsValid(lblPage) then lblPage:SetText("Page " .. (page + 1)) end
	if IsValid(btnRecent) then btnRecent:SetEnabled(page > 0) end
	if IsValid(btnAncien) then btnAncien:SetEnabled(aSuite) end
end

local construireFiltres
local basculerVers



local function barreVie(x, y, w, h, pv, pvMax, col)
	local frac = math.Clamp((tonumber(pv) or 0) / math.max(1, tonumber(pvMax) or 100), 0, 1)
	surface.SetDrawColor(255, 255, 255, 22); surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(col.r, col.g, col.b, 230); surface.DrawRect(x, y, w * frac, h)
end

local function vec3(a) return Vector((a and a[1]) or 0, (a and a[2]) or 0, (a and a[3]) or 0) end







local POSE_PRISE = {
	ar2 = "idle_ar2", smg = "idle_smg1", rpg = "idle_rpg", shotgun = "idle_shotgun", crossbow = "idle_crossbow",
	pistol = "idle_pistol", revolver = "idle_revolver", duel = "idle_dual", melee = "idle_melee",
	melee2 = "idle_melee2", knife = "idle_knife", fist = "idle_fist", grenade = "idle_grenade", slam = "idle_slam",
	physgun = "idle_physgun", camera = "idle_camera", magic = "idle_magic", passive = "idle_passive",
}
local function poseDe(ml, sp)
	local seq
	if sp and sp.wep then
		local ok, sw = pcall(weapons.Get, sp.wep)
		local prise = ok and sw and (sw.HoldType or sw.HoldTypeHip)
		local nomSeq = prise and POSE_PRISE[string.lower(tostring(prise))]
		if nomSeq then seq = ml:LookupSequence(nomSeq) end
	end
	for _, n in ipairs({ "idle_all_01", "idle_subtle", "walk_all" }) do
		if seq and seq >= 0 then break end
		seq = ml:LookupSequence(n)
	end
	return seq
end




local function construireScene(parent, sv, st, lib)
	if not (sv and sv.pos) then return end
	lib = lib or {}
	local barre = parent:Add("DPanel"); barre:Dock(TOP); barre:SetTall(26); barre.Paint = function() end
	local vue = st and "orbit" or "v"


	local pa, pb = vec3(sv.pos), st and vec3(st.pos) or vec3(sv.pos)
	local mire = (pa + pb) / 2 + Vector(0, 0, 45)
	local sep = pa:Distance(pb)
	local yaw = st and ((pa - pb):Angle().y + 90) or 0
	local pitch, dist = 18, math.max(190, sep * 1.1 + 150)

	local function bv(x, cle, texte, dispo, larg)
		if not dispo then return x end
		larg = larg or 170
		local btn = barre:Add("DButton"); btn:SetText(""); btn:SetPos(x, 0); btn:SetSize(larg, 24)
		btn.Paint = function(s2, w2, h2)
			local actif = vue == cle
			rbox(6, 0, 0, w2, h2, actif and (ch.Alpha and ch.Alpha(TURQ, 210) or TURQ) or Color(255, 255, 255, s2:IsHovered() and 26 or 12))
			draw.SimpleText(texte, PETIT, w2 / 2, h2 / 2, actif and FOND or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		btn.DoClick = function() vue = cle end
		return x + larg + 6
	end
	local xx = 0
	xx = bv(xx, "t", lib.t or "Vue du tueur", st ~= nil)
	xx = bv(xx, "v", lib.v or "Vue de la victime", true)
	xx = bv(xx, "orbit", "Caméra libre", true, 130)

	local scene = parent:Add("DPanel"); scene:Dock(TOP); scene:DockMargin(0, 4, 6, 8); scene:SetTall(380); scene:SetCursor("sizeall")

	local mv = ClientsideModel(sv.mdl or "models/player/kleiner.mdl")
	local mt = st and ClientsideModel(st.mdl or "models/player/kleiner.mdl") or nil


	local function creerArme(sp)
		if not sp then return nil end
		local wmdl = sp.wmdl
		if (not wmdl or wmdl == "") and sp.wep then
			local sw = weapons.GetStored(sp.wep)
			wmdl = sw and sw.WorldModel
		end
		if not wmdl or wmdl == "" then return nil end
		local a = ClientsideModel(wmdl)
		if IsValid(a) then a:SetNoDraw(true) end
		return a
	end
	local wmv = creerArme(sv)
	local wmt = st and creerArme(st) or nil


	local function dessinerArme(ml, a)
		if not IsValid(ml) or not IsValid(a) then return end
		local pos, ang
		local att = ml:LookupAttachment("anim_attachment_RH")
		if att and att > 0 then local d = ml:GetAttachment(att); if d then pos, ang = d.Pos, d.Ang end end
		if not pos then
			local bone = ml:LookupBone("ValveBiped.Bip01_R_Hand")
			local mtx = bone and ml:GetBoneMatrix(bone)
			if mtx then pos, ang = mtx:GetTranslation(), mtx:GetAngles() end
		end
		if pos then a:SetPos(pos); a:SetAngles(ang); a:SetupBones(); a:DrawModel() end
	end
	local function poser(ml, sp)
		if not IsValid(ml) then return end
		ml:SetNoDraw(true)
		ml:SetPos(vec3(sp.pos))
		ml:SetAngles(Angle(0, (sp.ang and sp.ang[2]) or 0, 0))
		local ok, seq = pcall(poseDe, ml, sp)
		if ok and seq and seq >= 0 then ml:ResetSequence(seq) end
	end
	poser(mv, sv); if mt then poser(mt, st) end

	local dessin = false
	local nomHook = "kvn_journal_scene_" .. tostring(scene)
	hook.Add("PostDrawOpaqueRenderables", nomHook, function(_, _, sky3d)
		if not dessin or sky3d then return end
		if IsValid(mv) and vue ~= "v" then mv:SetupBones(); mv:DrawModel(); dessinerArme(mv, wmv) end
		if IsValid(mt) and vue ~= "t" then mt:SetupBones(); mt:DrawModel(); dessinerArme(mt, wmt) end
		if st then render.DrawLine(vec3(st.eye), vec3(sv.pos) + Vector(0, 0, 45), Color(255, 90, 80), true) end
	end)

	scene.OnRemove = function()
		hook.Remove("PostDrawOpaqueRenderables", nomHook)
		if IsValid(mv) then mv:Remove() end
		if IsValid(mt) then mt:Remove() end
		if IsValid(wmv) then wmv:Remove() end
		if IsValid(wmt) then wmt:Remove() end
	end

	scene.OnMousePressed = function(selfp)
		selfp.drag = true; selfp.mx, selfp.my = gui.MouseX(), gui.MouseY(); vue = "orbit"; selfp:MouseCapture(true)
	end
	scene.OnMouseReleased = function(selfp) selfp.drag = false; selfp:MouseCapture(false) end
	scene.OnCursorMoved = function(selfp)
		if not selfp.drag then return end
		local x, y = gui.MouseX(), gui.MouseY()
		yaw = yaw - (x - (selfp.mx or x)) * 0.5
		pitch = math.Clamp(pitch + (y - (selfp.my or y)) * 0.5, -88, 88)
		selfp.mx, selfp.my = x, y
	end
	scene.OnMouseWheeled = function(selfp, d)
		dist = math.Clamp(dist * (1 - d * 0.12), 50, 6000); vue = "orbit"; return true
	end

	local function tenu(sp)
		if not sp then return nil end
		if not sp.wep then return sp.job and "mains vides" or "non enregistré (mort d'avant le 06/10)" end
		return (sp.wn or sp.wep) .. ((sp.arme == nil and sp.wn) and " (pas une arme)" or "")
	end
	local tenuV, tenuT = tenu(sv), tenu(st)
	scene.Paint = function(self, w, h)
		rbox(6, 0, 0, w, h, Color(0, 0, 0))
		local camPos, camAng, fov
		if vue == "v" then camPos = vec3(sv.eye); camAng = Angle((sv.ang and sv.ang[1]) or 0, (sv.ang and sv.ang[2]) or 0, 0); fov = 90
		elseif vue == "t" and st then camPos = vec3(st.eye); camAng = Angle((st.ang and st.ang[1]) or 0, (st.ang and st.ang[2]) or 0, 0); fov = 90
		else
			local ang = Angle(pitch, yaw, 0)
			local want = mire - ang:Forward() * dist
			local tr = util.TraceLine({ start = mire, endpos = want, mask = MASK_SOLID_BRUSHONLY })
			if tr.Hit then camPos = mire - ang:Forward() * math.max(40, dist * tr.Fraction - 8) else camPos = want end
			camAng = ang; fov = 80
		end
		local sx, sy = self:LocalToScreen(0, 0)


		local caches = {}
		for _, pl in ipairs(player.GetAll()) do
			if not pl:GetNoDraw() then pl:SetNoDraw(true); caches[#caches + 1] = pl end
		end
		dessin = true
		local ok = pcall(render.RenderView, {
			origin = camPos, angles = camAng, x = sx, y = sy, w = w, h = h, fov = fov,
			drawviewmodel = false, drawhud = false, dopostprocess = true,
		})
		dessin = false
		for _, pl in ipairs(caches) do if IsValid(pl) then pl:SetNoDraw(false) end end
		surface.SetDrawColor(255, 255, 255, 18); surface.DrawOutlinedRect(0, 0, w, h, 1)
		if not ok then draw.SimpleText("Reconstitution indisponible.", PETIT, w / 2, h / 2, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		local etq = vue == "t" and (lib.et or "Ce que voyait le tueur") or (vue == "v" and (lib.ev or "Ce que voyait la victime") or "Caméra libre -- glisser : tourner · molette : zoomer")
		draw.RoundedBox(4, 6, h - 24, 460, 18, Color(0, 0, 0, 160))
		draw.SimpleText(etq, PETIT, 12, h - 15, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local ligne = (lib.nv or sv.nom or "?") .. " tenait : " .. (tenuV or "?")
		if st then ligne = ligne .. "      " .. (lib.nt or st.nom or "?") .. " tenait : " .. (tenuT or "?") end
		surface.SetFont(PETIT)
		local lw = surface.GetTextSize(ligne)
		draw.RoundedBox(4, 6, 6, math.min(w - 12, lw + 16), 18, Color(0, 0, 0, 170))
		draw.SimpleText(ligne, PETIT, 14, 15, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function ouvrirRecap(m)
	if not m then
		Derma_Message("Rediffusion introuvable (mort trop ancienne, ou d'avant l'installation du journal).", "Rediffusion", "OK")
		return
	end
	local t = m.timeline or {}
	local recu, porte = t.recu or {}, t.porte or {}
	local pvMax = tonumber(t.pv_depart) or 100
	local dmgRecu, dmgRendu, armesRecu = 0, 0, {}
	for _, e in ipairs(recu) do dmgRecu = dmgRecu + (e.deg or 0); if e.arme then armesRecu[e.arme] = (armesRecu[e.arme] or 0) + (e.deg or 0) end end
	for _, e in ipairs(porte) do dmgRendu = dmgRendu + (e.deg or 0) end
	local duree = recu[1] and math.abs(recu[1].rel or 0) or 0

	local fen = vgui.Create("DFrame")
	fen:SetSize(math.min(900, ScrW() - 40), math.min(800, ScrH() - 40)); fen:Center(); fen:SetTitle(""); fen:MakePopup()
	fen.Paint = function(_, w, h)
		rbox(12, 0, 0, w, h, FOND)
		surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 255); surface.DrawRect(0, 0, w, 4)
		draw.SimpleText("REDIFFUSION DU COMBAT", MINI, 22, 14, FAIBLE)
		local titre = (m.tueur_nom and m.tueur_nom ~= "") and (m.tueur_nom .. "  a tue  " .. (m.victime_nom or "?")) or ((m.victime_nom or "?") .. "  est mort")
		draw.SimpleText(titre, TITRE, 22, 32, BLANC)
	end
	local fermer = vgui.Create("DButton", fen); fermer:SetText(""); fermer:SetSize(30, 24)
	fermer.DoClick = function() fen:Remove() end
	fermer.Paint = function(s, w, h) draw.SimpleText("X", PETIT, w / 2, h / 2, s:IsHovered() and ROUGE or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	fermer.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 34, 10) end

	local sc = vgui.Create("DScrollPanel", fen); sc:Dock(FILL); sc:DockMargin(16, 72, 12, 14)



	local sv, st = (t.scene and t.scene.v), (t.scene and t.scene.t)
	local okScene, errScene = pcall(construireScene, sc, sv, st, {
		nv = m.victime_nom, nt = m.tueur_nom,
		v = "Vue de la victime", t = "Vue du tueur", ev = "Ce que voyait la victime", et = "Ce que voyait le tueur" })
	if not okScene then ErrorNoHalt("[KAVEN] journal : scene : " .. tostring(errScene) .. "\n") end



	local tenaitV
	if sv then
		if sv.wep then tenaitV = (sv.wn or sv.wep) .. ((sv.wn and not sv.arme) and " (pas une arme)" or "")
		elseif sv.job then tenaitV = "rien (mains vides)" end
	end
	local res = sc:Add("DPanel"); res:Dock(TOP); res:DockMargin(0, 0, 6, 8); res:SetTall(tenaitV and 88 or 70)
	res.Paint = function(_, w, h)
		rbox(8, 0, 0, w, h, PANNEAU)
		draw.SimpleText("Duree du combat : " .. string.format("%.1f", duree) .. " s        PV au depart : " .. pvMax, PETIT, 14, 18, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Degats subis : " .. dmgRecu .. "        Degats infliges : " .. dmgRendu, PETIT, 14, 36, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if m.arme and m.arme ~= "?" then
			draw.SimpleText("Arme fatale : " .. m.arme .. (metres(m.distance) and ("        Distance : " .. metres(m.distance)) or ""), PETIT, 14, 54, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		if tenaitV then
			draw.SimpleText("La victime tenait : " .. tenaitV .. ((sv.job and sv.job ~= "") and ("        Metier : " .. sv.job) or ""), PETIT, 14, 72, (sv and sv.arme) and ARME or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	if table.Count(armesRecu) > 0 then
		local hh = sc:Add("DPanel"); hh:Dock(TOP); hh:SetTall(18); hh.Paint = function(_, w, h) draw.SimpleText("ARMES QUI L'ONT TOUCHE", MINI, 2, h / 2, ROUGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		for a, dmg in SortedPairsByValue(armesRecu, true) do
			local li = sc:Add("DPanel"); li:Dock(TOP); li:DockMargin(0, 0, 6, 2); li:SetTall(22)
			li.Paint = function(_, w, h) draw.SimpleText(a, PETIT, 10, h / 2, ARME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(dmg .. " degats", PETIT, w - 10, h / 2, ROUGE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
		end
	end

	local hd = sc:Add("DPanel"); hd:Dock(TOP); hd:DockMargin(0, 8, 0, 2); hd:SetTall(18)
	hd.Paint = function(_, w, h) draw.SimpleText("DEROULE, SECONDE PAR SECONDE", MINI, 2, h / 2, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end

	local lignes = {}
	for _, e in ipairs(recu) do local c = table.Copy(e); c.sens = "recu"; lignes[#lignes + 1] = c end
	for _, e in ipairs(porte) do local c = table.Copy(e); c.sens = "porte"; lignes[#lignes + 1] = c end
	table.sort(lignes, function(a, b) return (a.rel or 0) < (b.rel or 0) end)
	local dernierRecu = 0
	for i, e in ipairs(lignes) do if e.sens == "recu" then dernierRecu = i end end

	if #lignes == 0 then
		local v = sc:Add("DPanel"); v:Dock(TOP); v:SetTall(40)
		v.Paint = function(_, w, h) draw.SimpleText("Aucun coup enregistre avant la mort (mort instantanee ou hors combat).", PETIT, w / 2, h / 2, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	end
	for i, e in ipairs(lignes) do
		local recuL = e.sens == "recu"
		local fatal = (i == dernierRecu)
		local accent = recuL and ROUGE or TURQ
		local z = zoneNom(e.z)
		local phrase
		if recuL then
			phrase = (e.an or "L'environnement") .. " a touche la victime infligeant " .. (e.deg or 0) .. " degats"
			if e.arme and e.arme ~= "?" then phrase = phrase .. " avec un " .. e.arme end
			if z then phrase = phrase .. " (" .. aZone(z) .. ")" end
		else
			phrase = "La victime a riposte sur " .. (e.cn or "?") .. " infligeant " .. (e.deg or 0) .. " degats"
			if e.arme and e.arme ~= "?" then phrase = phrase .. " avec un " .. e.arme end
		end
		local row = sc:Add("DPanel"); row:Dock(TOP); row:DockMargin(0, 0, 6, 4); row:SetTall(fatal and 56 or 50)
		row.Paint = function(_, w, h)
			rbox(8, 0, 0, w, h, recuL and Color(46, 20, 22, 190) or Color(16, 46, 52, 190))
			surface.SetDrawColor(accent.r, accent.g, accent.b, 255); surface.DrawRect(0, 0, 3, h)
			if fatal then surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 255); surface.DrawOutlinedRect(0, 0, w, h, 2) end
			local gauche = "il y a " .. string.format("%.1f", math.abs(e.rel or 0)) .. " s"
			if fatal then gauche = gauche .. "   --   COUP FATAL" end
			draw.SimpleText(gauche, MINI, 12, 13, fatal and ROUGE or accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("-" .. (e.deg or 0) .. " PV,  il reste " .. (e.hp or 0) .. " PV", MINI, w - 12, 13, FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			surface.SetFont(CORPS)
			local ph, maxw = phrase, w - 24
			if surface.GetTextSize(ph) > maxw then
				while #ph > 1 and surface.GetTextSize(ph .. "...") > maxw do ph = string.sub(ph, 1, #ph - 1) end
				ph = ph .. "..."
			end
			draw.SimpleText(ph, CORPS, 12, fatal and 34 or 32, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			barreVie(12, h - 8, w - 24, 4, e.hp or 0, pvMax, accent)
		end
	end
end





local ISSUE_LIB = {
	aucune = { "Personne n'est mort", VERT }, mort_b = { "%B est mort", ROUGE }, mort_a = { "%A est mort", ROUGE },
	morts = { "Les deux sont morts", ROUGE }, deco_a = { "%A s'est déconnecté en plein combat", OR },
	deco_b = { "%B s'est déconnecté en plein combat", OR },
}
local function issueTexte(code, nA, nB)
	local l = ISSUE_LIB[code or "aucune"] or ISSUE_LIB.aucune
	return (string.gsub(string.gsub(l[1], "%%A", nA), "%%B", nB)), l[2]
end

local function ouvrirCombat(c)
	if not c then
		Derma_Message("Échange introuvable (trop ancien, ou d'avant le 06/10/2026).", "Rediffusion", "OK")
		return
	end
	local f = c.film or {}
	local A, B = f.a or {}, f.b or {}
	local nA, nB = c.a_nom or A.n or "?", c.b_nom or B.n or "?"
	local issue, colIssue = issueTexte(c.issue or f.issue, nA, nB)

	local fen = vgui.Create("DFrame")
	fen:SetSize(math.min(940, ScrW() - 40), math.min(820, ScrH() - 40)); fen:Center(); fen:SetTitle(""); fen:MakePopup()
	fen.Paint = function(_, w, h)
		rbox(12, 0, 0, w, h, FOND)
		surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 255); surface.DrawRect(0, 0, w, 4)
		draw.SimpleText("REDIFFUSION D'UN ÉCHANGE  ·  " .. dateHeure(c.ts or 0), MINI, 22, 14, FAIBLE)
		draw.SimpleText(nA .. "  a attaqué  " .. nB, TITRE, 22, 32, BLANC)
		draw.SimpleText(issue, GRAS, w - 50, 40, colIssue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	local fermer = vgui.Create("DButton", fen); fermer:SetText(""); fermer:SetSize(30, 24)
	fermer.DoClick = function() fen:Remove() end
	fermer.Paint = function(s, w, h) draw.SimpleText("X", PETIT, w / 2, h / 2, s:IsHovered() and ROUGE or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	fermer.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 34, 10) end

	local sc = vgui.Create("DScrollPanel", fen); sc:Dock(FILL); sc:DockMargin(16, 72, 12, 14)


	local moment = "fin"
	local barreM = sc:Add("DPanel"); barreM:Dock(TOP); barreM:SetTall(26); barreM:DockMargin(0, 0, 0, 4); barreM.Paint = function() end
	local conteneur = sc:Add("DPanel"); conteneur:Dock(TOP); conteneur:SetTall(422); conteneur.Paint = function() end
	local function remplir()
		conteneur:Clear()
		local s = (moment == "debut") and f.s0 or f.s1
		if not (s and (s.a or s.b)) then s = f.s0 or f.s1 end
		if not (s and (s.a or s.b)) then
			local v = conteneur:Add("DPanel"); v:Dock(TOP); v:SetTall(40)
			v.Paint = function(_, w, h) draw.SimpleText("Pas de reconstitution pour cet échange.", PETIT, w / 2, h / 2, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
			return
		end
		local ok, err = pcall(function()
			if s.b then
				construireScene(conteneur, s.b, s.a, { t = "Vue de " .. nA, v = "Vue de " .. nB,
					et = "Ce que voyait " .. nA, ev = "Ce que voyait " .. nB, nt = nA, nv = nB })
			else
				construireScene(conteneur, s.a, nil, { v = "Vue de " .. nA, ev = "Ce que voyait " .. nA, nv = nA })
			end
		end)
		if not ok then ErrorNoHalt("[KAVEN] journal : scene : " .. tostring(err) .. "\n") end
	end
	local function bm(x, cle, texte)
		local b = barreM:Add("DButton"); b:SetText(""); b:SetPos(x, 0); b:SetSize(180, 24)
		b.Paint = function(s2, w2, h2)
			local a = moment == cle
			rbox(6, 0, 0, w2, h2, a and (ch.Alpha and ch.Alpha(OR, 210) or OR) or Color(255, 255, 255, s2:IsHovered() and 26 or 12))
			draw.SimpleText(texte, PETIT, w2 / 2, h2 / 2, a and FOND or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function() if moment ~= cle then moment = cle; remplir() end end
		return x + 186
	end
	local xm = bm(0, "debut", "Au premier coup")
	bm(xm, "fin", (c.issue and string.sub(c.issue, 1, 4) == "mort") and "Au moment de la mort" or "À la fin de l'échange")
	remplir()


	local function lignesCote(cote, nomC)
		local t = {}
		t[#t + 1] = { nomC .. (cote.j and ("  (" .. cote.j .. ")") or ""), BLANC, GRAS }
		local tenait = cote.w and (cote.w .. (cote.arme and "" or " (pas une arme)")) or "les mains vides"
		t[#t + 1] = { "Au premier coup, tenait : " .. tenait, cote.arme and ARME or FAIBLE }
		if cote.rech then t[#t + 1] = { "Était recherché par la police", OR } end
		t[#t + 1] = { "A touché " .. (tonumber(cote.coups) or 0) .. " fois : " .. (cote.deg or 0) .. " dégâts"
			.. ((tonumber(cote.tete) or 0) > 0 and ("  (" .. cote.tete .. " à la tête)") or ""), ROUGE }
		local armes = {}
		for nomA, dg in SortedPairsByValue(cote.armes or {}, true) do armes[#armes + 1] = nomA .. " (" .. dg .. ")" end
		if #armes > 0 then t[#t + 1] = { "Avec : " .. table.concat(armes, ", "), ARME } end
		if cote.pv then t[#t + 1] = { "PV au début : " .. cote.pv, FAIBLE } end
		if cote.mort then t[#t + 1] = { "Est mort" .. (cote.tuePar and (" (tué par " .. cote.tuePar .. ")") or ""), ROUGE } end
		return t
	end
	local la, lb = lignesCote(A, nA), lignesCote(B, nB)
	local hauteur = math.max(#la, #lb) * 18 + 20
	local res = sc:Add("DPanel"); res:Dock(TOP); res:DockMargin(0, 0, 6, 8); res:SetTall(hauteur + 26)
	res.Paint = function(_, w, h)
		rbox(8, 0, 0, w, h, PANNEAU)
		local mi = w / 2
		surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 255); surface.DrawRect(0, 0, 3, h)
		surface.SetDrawColor(TURQ.r, TURQ.g, TURQ.b, 255); surface.DrawRect(mi, 8, 1, h - 34)
		for i, l in ipairs(la) do draw.SimpleText(l[1], l[3] or PETIT, 14, 6 + i * 18 - 9, l[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		for i, l in ipairs(lb) do draw.SimpleText(l[1], l[3] or PETIT, mi + 14, 6 + i * 18 - 9, l[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		local dmin, dmax = metres(f.dmin or c.distance), metres(f.dmax)
		local lieu = J.LieuPres and c.px and J.LieuPres(c.px, c.py or 0, c.pz or 0)
		local bas = "Durée : " .. string.format("%.1f", tonumber(f.duree) or 0) .. " s"
			.. (dmin and ("      Distance : " .. dmin .. ((dmax and dmax ~= dmin) and (" à " .. dmax) or "")) or "")
			.. (lieu and ("      " .. lieu) or "")
			.. "      " .. issue
		draw.SimpleText(bas, PETIT, 14, h - 14, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end


	local hd = sc:Add("DPanel"); hd:Dock(TOP); hd:DockMargin(0, 8, 0, 2); hd:SetTall(18)
	hd.Paint = function(_, w, h) draw.SimpleText("DÉROULÉ, COUP PAR COUP", MINI, 2, h / 2, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end

	local coups = f.coups or {}
	local pvMaxA, pvMaxB = math.max(100, tonumber(A.pv) or 100), math.max(100, tonumber(B.pv) or 100)
	for _, e in ipairs(coups) do
		local deA = (tonumber(e.s) or 1) == 1
		local tireur, cible = deA and nA or nB, deA and nB or nA
		local accent = deA and ROUGE or TURQ
		local z = zoneNom(e.z)
		local phrase = tireur .. " a touché " .. cible .. " : " .. (e.d or 0) .. " dégâts"
		if e.w and e.w ~= "?" then phrase = phrase .. " avec " .. e.w end
		if z then phrase = phrase .. " (" .. aZone(z) .. ")" end
		if metres(e.m) then phrase = phrase .. ", à " .. metres(e.m) end
		local row = sc:Add("DPanel"); row:Dock(TOP); row:DockMargin(0, 0, 6, 4); row:SetTall(50)
		row.Paint = function(_, w, h)
			rbox(8, 0, 0, w, h, deA and Color(46, 20, 22, 190) or Color(16, 46, 52, 190))
			surface.SetDrawColor(accent.r, accent.g, accent.b, 255); surface.DrawRect(0, 0, 3, h)
			draw.SimpleText("+" .. string.format("%.1f", tonumber(e.r) or 0) .. " s", MINI, 12, 13, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("-" .. (e.d or 0) .. " PV,  il reste " .. (e.h or 0) .. " PV à " .. cible, MINI, w - 12, 13, FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			surface.SetFont(CORPS)
			local ph, maxw = phrase, w - 24
			if surface.GetTextSize(ph) > maxw then
				while #ph > 1 and surface.GetTextSize(ph .. "...") > maxw do ph = string.sub(ph, 1, #ph - 1) end
				ph = ph .. "..."
			end
			draw.SimpleText(ph, CORPS, 12, 32, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			barreVie(12, h - 8, w - 24, 4, e.h or 0, deA and pvMaxB or pvMaxA, accent)
		end
	end
	local reste = (tonumber(f.n) or #coups) - #coups
	if reste > 0 then
		local v = sc:Add("DPanel"); v:Dock(TOP); v:SetTall(30)
		v.Paint = function(_, w, h) draw.SimpleText("... et " .. reste .. " coups de plus (comptés dans les totaux, non détaillés).", PETIT, w / 2, h / 2, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	end
end

local function demanderCombat(id, ref)
	net.Start(J.Net.menu); net.WriteUInt(J.Actions.combat, 4); net.WriteUInt(id or 0, 32); net.WriteString(ref or ""); net.SendToServer()
end

local function demanderRecapParId(id)
	net.Start(J.Net.menu); net.WriteUInt(J.Actions.recap, 4); net.WriteUInt(id or 0, 32); net.WriteString(""); net.WriteUInt(0, 32); net.SendToServer()
end
local function demanderRecapParMort(v64, ts)
	net.Start(J.Net.menu); net.WriteUInt(J.Actions.recap, 4); net.WriteUInt(0, 32); net.WriteString(v64 or ""); net.WriteUInt(ts or 0, 32); net.SendToServer()
end



local function ouvrirDetail(r)
	local fen = vgui.Create("DFrame")
	fen:SetSize(560, 520); fen:Center(); fen:SetTitle(""); fen:MakePopup()
	fen.Paint = function(_, w, h)
		rbox(12, 0, 0, w, h, FOND); surface.SetDrawColor(TURQ.r, TURQ.g, TURQ.b, 255); surface.DrawRect(0, 0, w, 4)
		draw.SimpleText("DETAIL DU LOG", MINI, 20, 14, FAIBLE)
	end
	local fermer = vgui.Create("DButton", fen); fermer:SetText(""); fermer:SetSize(30, 24); fermer.DoClick = function() fen:Remove() end
	fermer.Paint = function(s, w, h) draw.SimpleText("X", PETIT, w / 2, h / 2, s:IsHovered() and ROUGE or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	fermer.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 34, 8) end
	local sc = vgui.Create("DScrollPanel", fen); sc:Dock(FILL); sc:DockMargin(16, 40, 8, 12)

	local phr = sc:Add("DPanel"); phr:Dock(TOP); phr:DockMargin(0, 0, 8, 8); phr:SetTall(46)
	phr.Paint = function(_, w, h) rbox(8, 0, 0, w, h, PANNEAU); dessinerSegments(phrasePour(r), 12, h / 2, w - 12) end

	local entier = texteBrut(phrasePour(r))
	local plein = sc:Add("DLabel"); plein:Dock(TOP); plein:DockMargin(4, 0, 8, 8); plein:SetFont(PETIT)
	plein:SetTextColor(FAIBLE); plein:SetWrap(true); plein:SetAutoStretchVertical(true); plein:SetText(entier)

	local function champ(lib, val, col)
		if val == nil or val == "" then return end
		local p = sc:Add("DPanel"); p:Dock(TOP); p:DockMargin(0, 0, 8, 3); p:SetTall(22)
		p.Paint = function(_, w, h) draw.SimpleText(lib, MINI, 0, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(tostring(val), PETIT, 140, h / 2, col or BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	end
	local function bouton(lib, col, fn)
		local b = sc:Add("DButton"); b:Dock(TOP); b:DockMargin(0, 4, 8, 0); b:SetTall(28); b:SetText("")
		b.Paint = function(s, w, h) rbox(6, 0, 0, w, h, ch.Alpha and ch.Alpha(col, s:IsHovered() and 80 or 45) or col)
			draw.SimpleText(lib, PETIT, 10, h / 2, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		b.DoClick = fn
	end

	if r.type == "kill" then
		bouton("Voir la rediffusion de la mort", ROUGE, function() fen:Remove(); demanderRecapParMort(r.cible, r.ts) end)
	elseif r.type == "combat" and r.data and r.data.r then
		bouton("Voir la rediffusion de l'échange", ROUGE, function() fen:Remove(); demanderCombat(0, tostring(r.data.r)) end)
	end
	champ("Heure", dateHeure(r.ts))
	champ("Type", r.type)
	champ("Famille", CATN[r.cat] and CATN[r.cat].nom or r.cat, tonDe(r.cat))
	if r.amount then champ("Montant", argent(r.amount), OR) end
	if r.px and (r.px ~= 0 or r.py ~= 0 or r.pz ~= 0) then
		champ("Position", r.px .. " " .. r.py .. " " .. r.pz)
		champ("Lieu", J.LieuPres and J.LieuPres(r.px, r.py or 0, r.pz or 0))
	end


	local function photo(titre, s)
		local c = ctxDe(s)
		if not c then return end
		local hh = sc:Add("DPanel"); hh:Dock(TOP); hh:DockMargin(0, 8, 0, 2); hh:SetTall(18)
		hh.Paint = function(_, w, h) draw.SimpleText(titre, MINI, 0, h / 2, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		champ("Nom RP", c.n, BLANC); champ("Métier", c.j, couleurMetier(c.j))
		champ("Vie / armure", c.h .. " PV  /  " .. c.r .. " ARM", COUL_PV)
		champ("Arme en main", nomArmeC(c.w) and (nomArmeC(c.w) .. (nomArmeC(c.w) ~= c.w and ("  (" .. c.w .. ")") or "")) or "aucune", Color(191, 148, 232))
		champ("Grade", nomRang(c.g) or "joueur", COUL_RANG)
	end
	if istable(r.data) then
		photo("L'AUTEUR AU MOMENT DES FAITS", r.data._a)
		photo("LA CIBLE AU MOMENT DES FAITS", r.data._c)
	end

	if r.sid and r.sid ~= "" then
		local fi = fiches[r.sid] or {}
		champ("Joueur", nom(r.sid), TURQC); champ("Nom Steam", fi.st); champ("Grade actuel", nomRang(fi.g) or (fi.g and "joueur") or nil, COUL_RANG)
		champ("En ligne", fi.on and "oui" or nil, VERT)
		champ("SteamID", util.SteamIDFrom64(r.sid)); champ("SteamID64", r.sid)
		bouton("Ouvrir le profil Steam de " .. nom(r.sid), TURQ, function() gui.OpenURL("https://steamcommunity.com/profiles/" .. r.sid) end)
		bouton("Copier le SteamID (" .. util.SteamIDFrom64(r.sid) .. ")", TURQ, function() SetClipboardText(util.SteamIDFrom64(r.sid)); surface.PlaySound("buttons/button14.wav") end)
		bouton("Copier le SteamID de " .. nom(r.sid), TURQ, function() SetClipboardText(r.sid); surface.PlaySound("buttons/button14.wav") end)
		bouton("Voir tout ce qu'a fait " .. nom(r.sid), TURQ, function() fen:Remove(); basculerVers("journal", { joueur = r.sid }) end)
		bouton("Voir les morts de " .. nom(r.sid), ROUGE, function() fen:Remove(); basculerVers("morts", { joueur = r.sid }) end)
		bouton("Voir les combats de " .. nom(r.sid), ROUGE, function() fen:Remove(); basculerVers("combats", { joueur = r.sid }) end)
	end
	if r.cible and r.cible ~= "" then
		local fc = fiches[r.cible] or {}
		champ("Cible", nom(r.cible), TURQC); champ("Nom Steam cible", fc.st); champ("SteamID cible", util.SteamIDFrom64(r.cible))
		champ("SteamID64 cible", r.cible)
	end
	if r.px then bouton("Copier la position (setpos)", TURQ, function() SetClipboardText(string.format("setpos %d %d %d", r.px or 0, r.py or 0, r.pz or 0)); surface.PlaySound("buttons/button14.wav") end) end

	if r.data and next(r.data) then
		local hh = sc:Add("DPanel"); hh:Dock(TOP); hh:DockMargin(0, 8, 0, 2); hh:SetTall(18)
		hh.Paint = function(_, w, h) draw.SimpleText("DONNEES BRUTES", MINI, 0, h / 2, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		for k, v in SortedPairs(r.data) do if k ~= "_a" and k ~= "_c" then champ(tostring(k), tostring(v)) end end
	end
	bouton("Copier le log", Color(90, 104, 110), function() SetClipboardText(dateHeure(r.ts) .. "  " .. texteBrut(phrasePour(r))); surface.PlaySound("buttons/button14.wav") end)
end



local function menuContexte(r, estMort)
	local menu = DermaMenu()
	menu:AddOption("Copier le log", function()
		SetClipboardText(dateHeure(r.ts) .. "  " .. texteBrut(phrasePour(r)))
	end):SetIcon("icon16/page_copy.png")
	menu:AddOption("Voir le detail complet", function() ouvrirDetail(r) end):SetIcon("icon16/zoom.png")

	local d = r.data or {}
	local function pourJoueur(sid, etiquette)
		if not sid or sid == "" then return end
		local sub, opt = menu:AddSubMenu(etiquette .. " : " .. nom(sid))
		opt:SetIcon("icon16/user.png")
		local fi = fiches[sid] or {}
		if fi.st then sub:AddOption("Nom Steam : " .. fi.st, function() SetClipboardText(fi.st) end):SetIcon("icon16/vcard.png") end
		if nomRang(fi.g) then sub:AddOption("Grade : " .. nomRang(fi.g), function() end):SetIcon("icon16/award_star_gold_1.png") end
		sub:AddOption("Copier le SteamID (" .. util.SteamIDFrom64(sid) .. ")", function() SetClipboardText(util.SteamIDFrom64(sid)) end):SetIcon("icon16/page_copy.png")
		sub:AddOption("Copier le SteamID64", function() SetClipboardText(sid) end):SetIcon("icon16/page_copy.png")
		sub:AddOption("Ouvrir son profil Steam", function() gui.OpenURL("https://steamcommunity.com/profiles/" .. sid) end):SetIcon("icon16/world_go.png")
		sub:AddOption("Voir tout ce qu'il a fait", function() basculerVers("journal", { joueur = sid }) end):SetIcon("icon16/user_go.png")
		sub:AddOption("Voir ses morts", function() basculerVers("morts", { joueur = sid }) end):SetIcon("icon16/bomb.png")
		sub:AddOption("Voir ses combats (même sans mort)", function() basculerVers("combats", { joueur = sid }) end):SetIcon("icon16/gun.png")
	end
	pourJoueur(r.sid, "Auteur")
	pourJoueur(r.cible, "Cible")

	if r.type == "kill" then
		menu:AddOption("Voir la rediffusion du combat", function() demanderRecapParMort(r.cible, r.ts) end):SetIcon("icon16/film.png")
	end
	if r.type == "combat" and d.r then
		menu:AddOption("Voir la rediffusion de l'échange", function() demanderCombat(0, tostring(d.r)) end):SetIcon("icon16/film.png")
	end
	if estMort then
		menu:AddOption("Voir la rediffusion du combat", function() demanderRecapParId(r.id) end):SetIcon("icon16/film.png")
	end
	menu:Open()
end



local function nouvelleRow(i, hauteur)
	local row = liste:Add("DPanel"); row:Dock(TOP); row:DockMargin(0, 0, 8, 3); row:SetTall(hauteur or 34); row:SetCursor("hand")
	row.pair = (i % 2 == 0)
	return row
end

local function ligneJournal(r, i)
	local ton = tonDe(r.cat)
	local cat = CATN[r.cat]
	local ctx = ligneContexte(r)
	local row = nouvelleRow(i, ctx and 50 or 34)
	row.segs = phrasePour(r)
	row.ctx = ctx

	row:SetTooltip(texteBrut(row.segs) .. (ctx and ("\n" .. texteBrut(ctx)) or "") .. "\n" .. dateHeure(r.ts))
	row.Paint = function(self, w, h)
		local hov = self:IsHovered()
		rbox(6, 0, 0, w, h, hov and Color(20, 54, 62, 235) or (self.pair and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
		surface.SetDrawColor(ton.r, ton.g, ton.b, hov and 255 or 180); surface.DrawRect(0, 0, 3, h)
		local y1 = self.ctx and 16 or h / 2
		draw.SimpleText(heure(r.ts), MINI, 12, y1, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if self.ctx then draw.SimpleText(ilYa(r.ts), MINI, 12, 35, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		if cat then surface.SetDrawColor(255, 255, 255, 235); surface.SetMaterial(mat(cat.icone)); surface.DrawTexturedRect(74, y1 - 8, 16, 16) end
		dessinerSegments(self.segs, 98, y1, w - 12)
		if self.ctx then dessinerSegments(self.ctx, 98, 35, w - 12) end
	end
	row.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT then ouvrirDetail(r) elseif code == MOUSE_RIGHT then menuContexte(r, false) end
	end
end





local RB_TEXTE = { ok = "Rembourser", fait = "Remboursée", vide = "Rien à rendre", attente = "Envoyé..." }
local function boutonRembourser(row, r)
	local rb = r.rb
	local b = vgui.Create("DButton", row); b:SetText(""); b:SetSize(112, 22)
	row.PerformLayout = function(self, w, h) b:SetPos(w - 132 - 120, h / 2 - 11) end
	local function bulle()
		if rb.e == "fait" then
			b:SetTooltip("Déjà remboursée" .. (rb.par and (" par " .. rb.par) or "") .. (rb.quand and (" à " .. heure(rb.quand)) or ""))
		elseif rb.e == "vide" then
			b:SetTooltip("Ni arme à lui, ni gilet, ni argent perdu à cette mort.")
		else
			b:SetTooltip("Lui rendre ce qu'il avait à cette mort : " .. tostring(rb.q or "?"))
		end
		b:SetCursor(rb.e == "ok" and "hand" or "arrow")
	end
	bulle()
	b.Paint = function(s, w, h)
		local dispo = rb.e == "ok"
		local col = dispo and VERT or Color(150, 160, 170)
		rbox(6, 0, 0, w, h, ch.Alpha and ch.Alpha(col, dispo and (s:IsHovered() and 95 or 55) or 22) or col)
		draw.SimpleText(RB_TEXTE[rb.e] or "?", MINI, w / 2, h / 2, dispo and BLANC or TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		if rb.e ~= "ok" then return end
		local qui = r.victime_nom or nom(r.victime64)
		Derma_Query("Rendre à " .. qui .. " ce qu'il avait à sa mort de " .. heure(r.ts) .. " ?\n\n" .. tostring(rb.q or "?")
			.. "\n\nIl doit être vivant, libre et connecté. Une mort ne se rembourse qu'une fois.",
			"Rembourser une mort",
			"Rembourser", function()
				if rb.e ~= "ok" then return end
				rb.e = "attente"
				bulle()

				RunConsoleCommand("kaven_rembourser", tostring(r.victime64), "#" .. tostring(rb.id))
				surface.PlaySound("buttons/button14.wav")
				timer.Simple(1.5, function() if IsValid(frame) and onglet == "morts" then charger() end end)
			end,
			"Annuler")
	end
end

local function ligneMort(r, i)
	local row = nouvelleRow(i, 38)

	local reserve = r.rb and 124 or 0
	if r.rb then boutonRembourser(row, r) end
	row.Paint = function(self, w, h)
		local hov = self:IsHovered()
		rbox(6, 0, 0, w, h, hov and Color(46, 20, 22, 235) or (self.pair and Color(255, 80, 80, 10) or Color(0, 0, 0, 0)))
		surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, hov and 255 or 180); surface.DrawRect(0, 0, 3, h)
		draw.SimpleText(heure(r.ts), MINI, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(255, 255, 255, 235); surface.SetMaterial(mat("icon16/bomb.png")); surface.DrawTexturedRect(74, h / 2 - 8, 16, 16)
		local segs
		if r.tueur_nom and r.tueur_nom ~= "" then segs = { seg(r.tueur_nom, BLANC, true), seg(" a tue ", FAIBLE), seg(r.victime_nom or "?", BLANC, true) }
		else segs = { seg(r.victime_nom or "?", BLANC, true), seg(" est mort (accident)", FAIBLE) } end
		if r.arme and r.arme ~= "?" then segs[#segs + 1] = seg(" avec un ", FAIBLE); segs[#segs + 1] = seg(r.arme, ARME, true) end
		if metres(r.distance) then segs[#segs + 1] = seg("  (a " .. metres(r.distance) .. ")", FAIBLE) end
		dessinerSegments(segs, 98, h / 2, w - 150 - reserve)
		rbox(6, w - 132, h / 2 - 11, 120, 22, ch.Alpha and ch.Alpha(ROUGE, hov and 80 or 45) or ROUGE)
		draw.SimpleText("Voir la rediffusion", MINI, w - 72, h / 2, hov and BLANC or TURQC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	row.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT then demanderRecapParId(r.id) elseif code == MOUSE_RIGHT then menuContexte(r, true) end
	end
end


local function ligneCombat(r, i)
	local nA, nB = r.a_nom or nom(r.a64), r.b_nom or nom(r.b64)
	local issue, colIssue = issueTexte(r.issue, nA, nB)
	local segs = { seg(nA, BLANC, true), seg(" a attaqué ", FAIBLE), seg(nB, BLANC, true), seg(" : ", FAIBLE),
		seg(plur(r.coups_a, "coup") .. ", " .. (r.deg_a or 0) .. " dégâts", ROUGE, true) }
	if (r.coups_b or 0) > 0 then
		segs[#segs + 1] = seg(" ; riposte : ", FAIBLE)
		segs[#segs + 1] = seg(plur(r.coups_b, "coup") .. ", " .. (r.deg_b or 0) .. " dégâts", TURQC, true)
	else
		segs[#segs + 1] = seg(" ; pas de riposte", FAIBLE)
	end
	segs[#segs + 1] = seg("  ->  " .. issue, colIssue, true)
	if r.armes and r.armes ~= "" and r.armes ~= "?" then segs[#segs + 1] = seg("  (" .. r.armes .. ")", ARME) end
	if metres(r.distance) then segs[#segs + 1] = seg("  à " .. metres(r.distance), FAIBLE) end
	local mortel = r.issue and string.sub(r.issue, 1, 4) == "mort"
	local row = nouvelleRow(i, 38)
	row.Paint = function(self, w, h)
		local hov = self:IsHovered()
		local fondC = mortel and Color(46, 20, 22, 235) or Color(20, 54, 62, 235)
		rbox(6, 0, 0, w, h, hov and fondC or (self.pair and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
		surface.SetDrawColor(colIssue.r, colIssue.g, colIssue.b, hov and 255 or 180); surface.DrawRect(0, 0, 3, h)
		draw.SimpleText(heure(r.ts), MINI, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(255, 255, 255, 235); surface.SetMaterial(mat(mortel and "icon16/bomb.png" or "icon16/lightning.png")); surface.DrawTexturedRect(74, h / 2 - 8, 16, 16)
		dessinerSegments(segs, 98, h / 2, w - 150)
		rbox(6, w - 132, h / 2 - 11, 120, 22, ch.Alpha and ch.Alpha(ROUGE, hov and 80 or 45) or ROUGE)
		draw.SimpleText("Voir la rediffusion", MINI, w - 72, h / 2, hov and BLANC or TURQC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	row:SetTooltip(texteBrut(segs))
	row.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT then demanderCombat(r.id, "")
		elseif code == MOUSE_RIGHT then
			local menu = DermaMenu()
			menu:AddOption("Voir la rediffusion de l'échange", function() demanderCombat(r.id, "") end):SetIcon("icon16/film.png")
			menu:AddOption("Copier le log", function() SetClipboardText(dateHeure(r.ts) .. "  " .. texteBrut(segs)) end):SetIcon("icon16/page_copy.png")
			for _, pr in ipairs({ { r.a64, nA }, { r.b64, nB } }) do
				if pr[1] then
					local sub, opt = menu:AddSubMenu(pr[2]); opt:SetIcon("icon16/user.png")
					sub:AddOption("Copier le SteamID", function() SetClipboardText(pr[1]) end):SetIcon("icon16/page_copy.png")
					sub:AddOption("Voir tout ce qu'il a fait", function() basculerVers("journal", { joueur = pr[1] }) end):SetIcon("icon16/user_go.png")
					sub:AddOption("Voir ses combats", function() basculerVers("combats", { joueur = pr[1] }) end):SetIcon("icon16/gun.png")
					sub:AddOption("Voir ses morts", function() basculerVers("morts", { joueur = pr[1] }) end):SetIcon("icon16/bomb.png")
				end
			end
			menu:Open()
		end
	end
end

local function ligneArgent(r, i)
	local m = J.Motif and J.Motif(r.motif) or { nom = r.motif }
	local gain = (r.delta or 0) >= 0
	local col = gain and VERT or ROUGE
	local row = nouvelleRow(i, 40)
	row.Paint = function(self, w, h)
		local hov = self:IsHovered()
		rbox(6, 0, 0, w, h, hov and Color(20, 54, 62, 235) or (self.pair and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
		surface.SetDrawColor(col.r, col.g, col.b, hov and 255 or 180); surface.DrawRect(0, 0, 3, h)
		draw.SimpleText(heure(r.ts), MINI, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(255, 255, 255, 220); surface.SetMaterial(mat("icon16/money.png")); surface.DrawTexturedRect(74, h / 2 - 8, 16, 16)
		draw.SimpleText(nom(r.sid), GRAS, 98, h / 2 - 7, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(m.nom, MINI, 98, h / 2 + 9, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText((gain and "+ " or "- ") .. argent(r.delta), GRAS, w - 14, h / 2 - 7, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText("solde : " .. argent(r.solde), MINI, w - 14, h / 2 + 9, FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	row.OnMousePressed = function(_, code)
		if code == MOUSE_RIGHT and r.sid then
			local menu = DermaMenu()
			menu:AddOption("Copier le SteamID de " .. nom(r.sid), function() SetClipboardText(r.sid) end):SetIcon("icon16/page_copy.png")
			menu:AddOption("Voir tout ce qu'a fait " .. nom(r.sid), function() basculerVers("journal", { joueur = r.sid }) end):SetIcon("icon16/user_go.png")
			menu:Open()
		end
	end
end

local function messageVide(txt, sous)
	local v = liste:Add("DPanel"); v:Dock(TOP); v:SetTall(90)
	v.Paint = function(_, w, h)
		draw.SimpleText(txt, CORPS, w / 2, h / 2 - 10, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if sous then draw.SimpleText(sous, PETIT, w / 2, h / 2 + 12, TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	end
end



local function champTexte(placeholder, valeur, onset)
	local e = vgui.Create("DTextEntry", sidebar)
	e:Dock(TOP); e:DockMargin(12, 0, 12, 6); e:SetTall(30); e:SetUpdateOnType(false); e:SetText(valeur or "")
	e.Paint = function(self, w, h)
		rbox(6, 0, 0, w, h, Color(0, 0, 0, 100)); self:DrawTextEntryText(BLANC, TURQ, BLANC)
		if self:GetText() == "" and not self:HasFocus() then draw.SimpleText(placeholder, PETIT, 8, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	end
	e.OnEnter = function(self) onset(self:GetText()); chargerPage0() end
	e.OnLoseFocus = function(self) onset(self:GetText()); chargerPage0() end
end
local function titreFiltre(txt)
	local p = vgui.Create("DPanel", sidebar); p:Dock(TOP); p:DockMargin(12, 12, 12, 4); p:SetTall(16)
	p.Paint = function(_, w, h) draw.SimpleText(txt, MINI, 0, h / 2, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
end
local function boutonsPeriode(valeur, onset)
	local wrap = vgui.Create("DPanel", sidebar); wrap:Dock(TOP); wrap:DockMargin(12, 0, 12, 6); wrap:SetTall(30); wrap.Paint = function() end
	local defs = { { "1 h", 3600 }, { "6 h", 21600 }, { "24 h", 86400 }, { "Tout", 0 } }
	local btns = {}
	for i, dd in ipairs(defs) do
		local b = vgui.Create("DButton", wrap); b:SetText(""); b:SetSize(50, 28); b:SetPos((i - 1) * 56, 0); b.actif = (valeur == dd[2])
		b.Paint = function(s, w, h) rbox(6, 0, 0, w, h, s.actif and (ch.Alpha and ch.Alpha(TURQ, 210) or TURQ) or Color(255, 255, 255, s:IsHovered() and 26 or 12))
			draw.SimpleText(dd[1], PETIT, w / 2, h / 2, s.actif and FOND or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		b.DoClick = function() for _, x in ipairs(btns) do x.actif = false end b.actif = true; onset(dd[2]); chargerPage0() end
		btns[i] = b
	end
end
local function ligneCategorie(cle)
	local ton, cat = tonDe(cle), CATN[cle]
	local b = vgui.Create("DButton", sidebar); b:Dock(TOP); b:DockMargin(12, 0, 12, 2); b:SetTall(25); b:SetText("")
	b.Paint = function(self, w, h)
		local on = filtres.journal.cats[cle]
		rbox(6, 0, 0, w, h, self:IsHovered() and Color(255, 255, 255, 16) or Color(0, 0, 0, 0))
		rbox(3, 6, h / 2 - 6, 12, 12, on and ton or Color(80, 92, 98))
		surface.SetDrawColor(255, 255, 255, on and 235 or 90); surface.SetMaterial(mat(cat.icone)); surface.DrawTexturedRect(26, h / 2 - 8, 16, 16)
		draw.SimpleText(cat.nom, PETIT, 48, h / 2, on and BLANC or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end


	b.DoClick = function()
		for _, c in ipairs(famillesVisibles()) do filtres.journal.cats[c] = false end
		filtres.journal.cats[cle] = true
		chargerPage0()
	end
end

local function toutSelectionne()
	for _, c in ipairs(famillesVisibles()) do if not filtres.journal.cats[c] then return false end end
	return true
end


local function ligneTout()
	local b = vgui.Create("DButton", sidebar); b:Dock(TOP); b:DockMargin(12, 0, 12, 4); b:SetTall(28); b:SetText("")
	b.Paint = function(self, w, h)
		local on = toutSelectionne()
		rbox(6, 0, 0, w, h, on and (ch.Alpha and ch.Alpha(TURQ, 70) or Color(34, 201, 190, 70)) or (self:IsHovered() and Color(255, 255, 255, 16) or Color(0, 0, 0, 0)))
		surface.SetDrawColor(255, 255, 255, 235); surface.SetMaterial(mat("icon16/application_view_list.png")); surface.DrawTexturedRect(8, h / 2 - 8, 16, 16)
		draw.SimpleText("Tout", GRAS, 32, h / 2, on and BLANC or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		for _, c in ipairs(famillesVisibles()) do filtres.journal.cats[c] = true end
		chargerPage0()
	end
end

construireFiltres = function()
	if not IsValid(sidebar) then return end
	sidebar:Clear()
	if onglet == "journal" then
		titreFiltre("RECHERCHER")
		champTexte("Joueur (nom ou SteamID)", filtres.journal.joueur, function(v) filtres.journal.joueur = v end)
		champTexte("Texte (chat, modele...)", filtres.journal.texte, function(v) filtres.journal.texte = v end)
		titreFiltre("PERIODE"); boutonsPeriode(filtres.journal.depuis, function(v) filtres.journal.depuis = v end)
		titreFiltre(estSuper and "FAMILLES  (vue superadmin : tout)" or "FAMILLES")
		ligneTout()
		for _, cle in ipairs(famillesVisibles()) do ligneCategorie(cle) end
		local direct = vgui.Create("DButton", sidebar); direct:Dock(BOTTOM); direct:DockMargin(12, 6, 12, 12); direct:SetTall(30); direct:SetText("")
		direct.Paint = function(s, w, h) rbox(6, 0, 0, w, h, rafraichirAuto and (ch.Alpha and ch.Alpha(TURQ, 210) or TURQ) or Color(255, 255, 255, 16))
			draw.SimpleText((rafraichirAuto and "● " or "○ ") .. "Direct (auto 4 s)", PETIT, w / 2, h / 2, rafraichirAuto and FOND or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		direct.DoClick = function()
			rafraichirAuto = not rafraichirAuto
			if rafraichirAuto then page = 0
				timer.Create("kaven_journal_auto", 4, 0, function() if IsValid(frame) and rafraichirAuto and onglet == "journal" and page == 0 then charger() end end)
				charger()
			else timer.Remove("kaven_journal_auto") end
		end
	elseif onglet == "combats" then
		titreFiltre("RECHERCHER"); champTexte("Joueur (nom ou SteamID)", filtres.combats.joueur, function(v) filtres.combats.joueur = v end)
		titreFiltre("PERIODE"); boutonsPeriode(filtres.combats.depuis, function(v) filtres.combats.depuis = v end)
		titreFiltre("COMMENT CA A FINI")
		local defs = { { "Tout", "" }, { "Avec une mort", "mort" }, { "Sans mort", "sans" }, { "Déconnexion", "deco" } }
		for _, dd in ipairs(defs) do
			local b = vgui.Create("DButton", sidebar); b:Dock(TOP); b:DockMargin(12, 0, 12, 3); b:SetTall(26); b:SetText("")
			b.Paint = function(self, w, h)
				local on = (filtres.combats.issue or "") == dd[2]
				rbox(6, 0, 0, w, h, on and (ch.Alpha and ch.Alpha(TURQ, 70) or Color(34, 201, 190, 70)) or (self:IsHovered() and Color(255, 255, 255, 16) or Color(0, 0, 0, 0)))
				draw.SimpleText(dd[1], PETIT, 12, h / 2, on and BLANC or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function() filtres.combats.issue = dd[2]; chargerPage0() end
		end
		local info = vgui.Create("DPanel", sidebar); info:Dock(TOP); info:DockMargin(12, 16, 12, 0); info:SetTall(110)
		info.Paint = function(_, w, h) draw.DrawText("Chaque fois que deux joueurs se touchent\n(balles, poings, matraque, couteau...),\nmeme sans mort. Clique pour revoir\nl'echange : les deux cotes, leurs armes.", MINI, 0, 0, FAIBLE, TEXT_ALIGN_LEFT) end
	elseif onglet == "morts" then
		titreFiltre("RECHERCHER"); champTexte("Joueur (nom ou SteamID)", filtres.morts.joueur, function(v) filtres.morts.joueur = v end)
		titreFiltre("PERIODE"); boutonsPeriode(filtres.morts.depuis, function(v) filtres.morts.depuis = v end)
		local info = vgui.Create("DPanel", sidebar); info:Dock(TOP); info:DockMargin(12, 16, 12, 0); info:SetTall(90)
		info.Paint = function(_, w, h) draw.DrawText("Clique une mort pour voir la rediffusion du combat, coup par coup, des deux cotes.", MINI, 0, 0, FAIBLE, TEXT_ALIGN_LEFT) end
	else
		titreFiltre("RECHERCHER"); champTexte("Joueur (nom ou SteamID)", filtres.argent.joueur, function(v) filtres.argent.joueur = v end)
		titreFiltre("MOTIF")
		local combo = vgui.Create("DComboBox", sidebar); combo:Dock(TOP); combo:DockMargin(12, 0, 12, 6); combo:SetTall(28)
		combo:SetTextColor(BLANC); combo:SetText(filtres.argent.motif == "" and "Tous les motifs" or motifNom(filtres.argent.motif))
		combo.Paint = function(_, w, h) rbox(6, 0, 0, w, h, Color(0, 0, 0, 100)) end
		combo:AddChoice("Tous les motifs", "")
		for _, cle in ipairs(J.OrdreMotifs or {}) do combo:AddChoice(motifNom(cle), cle) end
		combo.OnSelect = function(_, _, _, data) filtres.argent.motif = data or ""; chargerPage0() end
		titreFiltre("PERIODE"); boutonsPeriode(filtres.argent.depuis, function(v) filtres.argent.depuis = v end)
	end
end



local function ongletBtn(parent, cle, texte, x, larg)
	local b = vgui.Create("DButton", parent); b:SetText(""); b:SetSize(larg, 34); b:SetPos(x, 0)
	b.Paint = function(s, w, h)
		local a = onglet == cle
		rbox(7, 0, 0, w, h, a and (ch.Alpha and ch.Alpha(TURQ, 220) or TURQ) or Color(255, 255, 255, s:IsHovered() and 22 or 10))
		draw.SimpleText(texte, PETIT, w / 2, h / 2, a and FOND or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function() if onglet ~= cle then onglet = cle; page = 0; construireFiltres(); viderListe(); charger() end end
end

basculerVers = function(cle, opts)
	onglet = cle; page = 0; opts = opts or {}
	if opts.joueur then filtres[cle].joueur = opts.joueur end
	construireFiltres(); viderListe(); charger()
end

local function ouvrir()
	if IsValid(frame) then frame:Remove() end

	estSuper = LocalPlayer():IsSuperAdmin()
	estFonda = J.EstFondateur ~= nil and J.EstFondateur(LocalPlayer())
	frame = vgui.Create("DFrame")
	frame:SetSize(math.min(1340, ScrW() - 40), math.min(840, ScrH() - 40)); frame:Center(); frame:SetTitle(""); frame:MakePopup()
	frame.Paint = function(_, w, h)
		rbox(12, 0, 0, w, h, FOND); surface.SetDrawColor(TURQ.r, TURQ.g, TURQ.b, 255); surface.DrawRect(0, 0, w, 4)
		draw.SimpleText("JOURNAL", TITRE, 20, 14, BLANC)
	end
	frame.OnRemove = function() timer.Remove("kaven_journal_auto") end

	local barre = vgui.Create("DPanel", frame); barre:SetPos(170, 14); barre:SetSize(720, 34); barre.Paint = function() end
	ongletBtn(barre, "journal", "Journal", 0, 140)
	ongletBtn(barre, "combats", "Combats (même sans mort)", 146, 220)
	ongletBtn(barre, "morts", "Morts & rediffusions", 372, 190)

	if LocalPlayer():IsAdmin() then ongletBtn(barre, "argent", "Argent", 568, 140) elseif onglet == "argent" then onglet = "journal" end

	sidebar = vgui.Create("DPanel", frame); sidebar:Dock(LEFT); sidebar:SetWide(258); sidebar:DockMargin(14, 58, 8, 14)
	sidebar.Paint = function(_, w, h) rbox(10, 0, 0, w, h, Color(0, 0, 0, 60)) end

	local centre = vgui.Create("DPanel", frame); centre:Dock(FILL); centre:DockMargin(0, 58, 14, 14); centre.Paint = function() end
	local bas = vgui.Create("DPanel", centre); bas:Dock(BOTTOM); bas:SetTall(36); bas:DockMargin(0, 8, 0, 0); bas.Paint = function() end
	local function pb(txt, x, fn)
		local b = vgui.Create("DButton", bas); b:SetText(""); b:SetPos(x, 4); b:SetSize(140, 30)
		b.Paint = function(s, w, h) rbox(6, 0, 0, w, h, Color(255, 255, 255, s:IsHovered() and 26 or 12)); draw.SimpleText(txt, PETIT, w / 2, h / 2, s:IsEnabled() and BLANC or TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		b.DoClick = fn; return b
	end
	btnRecent = pb("Plus recent", 0, function() if page > 0 then page = page - 1; charger() end end)
	btnAncien = pb("Plus ancien", 148, function() if aSuite then page = page + 1; charger() end end)
	lblPage = vgui.Create("DLabel", bas); lblPage:SetPos(300, 4); lblPage:SetSize(120, 30); lblPage:SetText("Page 1"); lblPage:SetFont(PETIT); lblPage:SetTextColor(FAIBLE); lblPage:SetContentAlignment(4)
	local rafr = vgui.Create("DButton", bas); rafr:SetText(""); rafr.Paint = function(s, w, h) rbox(6, 0, 0, w, h, Color(255, 255, 255, s:IsHovered() and 26 or 12)); draw.SimpleText("Rafraichir", PETIT, w / 2, h / 2, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	rafr.DoClick = function() charger() end
	rafr.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 130, 4); s:SetSize(130, 30) end

	liste = vgui.Create("DScrollPanel", centre); liste:Dock(FILL)
	local sb = liste:GetVBar()
	if IsValid(sb) then sb:SetWide(8); sb.Paint = function() end; sb.btnUp.Paint = function() end; sb.btnDown.Paint = function() end
		sb.btnGrip.Paint = function(_, w, h) draw.RoundedBox(4, 1, 0, w - 2, h, Color(255, 255, 255, 40)) end end

	construireFiltres(); charger()
end

concommand.Add("kaven_logs", ouvrir)
concommand.Add("kaven_journal", ouvrir)



function J.OuvrirSur(sid)
	onglet, page = "journal", 0
	filtres.journal.joueur = tostring(sid or "")
	ouvrir()
end



net.Receive(J.Net.data, function()
	net.ReadStream(nil, function(data)
		if not data then return end
		local t = util.JSONToTable(data); if not t then return end
		if t.action == "recap" then ouvrirRecap(t.found and t.mort or nil); return end
		if t.action == "combat" then ouvrirCombat(t.found and t.combat or nil); return end
		if (t.action == "recherche" and onglet ~= "journal") or (t.action == "morts" and onglet ~= "morts")
			or (t.action == "argent" and onglet ~= "argent") or (t.action == "combats" and onglet ~= "combats") then return end
		noms = {}; fiches = {}; for _, kp in ipairs(t.noms or {}) do noms[kp.s] = kp.n; fiches[kp.s] = { st = kp.st, g = kp.g, on = kp.on } end; aSuite = t.more and true or false; page = tonumber(t.page) or page
		viderListe()
		local rows = t.rows or {}
		if #rows == 0 then
			if t.action == "morts" then messageVide("Aucune mort sur cette periode.", "Les morts s'enregistrent depuis l'installation du journal.")
			elseif t.action == "combats" then messageVide("Aucun echange sur cette periode.", "Les echanges s'enregistrent depuis le 06/10/2026, meme sans mort.")
			elseif t.action == "argent" then messageVide("Aucun mouvement d'argent.", "Essaie un autre motif ou une periode plus large.")
			else messageVide("Rien a montrer avec ces filtres.", "Elargis la periode ou coche plus de familles.") end
		else
			for i, r in ipairs(rows) do
				if t.action == "recherche" then ligneJournal(r, i)
				elseif t.action == "morts" then ligneMort(r, i)
				elseif t.action == "combats" then ligneCombat(r, i)
				else ligneArgent(r, i) end
			end
		end
		majPagination()
	end)
end)

