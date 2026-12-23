-- oink.industries
-- lua source: addons/kvn_notifications/lua/kvn_notifs/cl_notifs.lua









KvnNotif = KvnNotif or {}
local N = KvnNotif
local CFG = N.Config
local GENRES = CFG.Genres

local cvActif = CreateClientConVar("kvn_notifs", "1", true, false, "Notifications Kaven (1) ou celles d'origine (0)")
local cvSon = CreateClientConVar("kvn_notifs_son", "1", true, false, "Son des notifications Kaven")

local E = "\194\160"
local ENCRE = Color(15, 42, 51)
local CONTOUR = Color(6, 24, 30)
local OMBRE = Color(6, 24, 30, 140)
local PISTE = Color(27, 61, 72)
local CRAIE = Color(244, 247, 243)
local CRAIE60 = Color(244, 247, 243, 153)



local MAT = {}
local function chargerIcones()
	if not KVN_NOTIFS_ICONES then return end
	file.CreateDir("kvn_notifs")
	for nom, b64 in pairs(KVN_NOTIFS_ICONES) do
		local chemin = "kvn_notifs/" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		MAT[nom] = Material("data/" .. chemin, "smooth mips")
	end
end
chargerIcones()
local GRADIENT = Material("gui/center_gradient")





local s = 1
local POLICES = {
	{ "KvnNotif.Msg", "Kaven Texte Moyen", 18, 1.251 },
	{ "KvnNotif.Sous", "Kaven Texte Fort", 14, 1.251 },
	{ "KvnNotif.Label", "Kaven Titre", 13, 1.145 },
	{ "KvnNotif.Montant", "Kaven Titre", 30, 1.145 },
	{ "KvnNotif.Badge", "Kaven Titre", 17, 1.145 },
}
local function S(v) return v * s end
local function polices()
	s = ScrH() / 1080 * (CFG.Echelle or 1)
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
	for _, n in ipairs(N.Pile or {}) do n.mesure = nil end
end
polices()
hook.Add("OnScreenSizeChanged", "KvnNotif_Polices", function() polices() end)







local function nombre(v)
	if isnumber(v) then return v end
	local chiffres = tostring(v or ""):gsub("[^%d%.%-]", "")
	if not chiffres:find("^%-?%d+%.%d%d?$") then chiffres = chiffres:gsub("%.", "") end
	return tonumber(chiffres)
end


function N.Chiffres(n)
	local neg = n < 0
	local t = tostring(math.floor(math.abs(n)))
	t = t:reverse():gsub("(%d%d%d)", "%1" .. E:reverse()):reverse()
	if t:sub(1, #E) == E then t = t:sub(#E + 1) end
	return (neg and "-" or "") .. t
end
function N.Argent(n) return N.Chiffres(n) .. E .. (CFG.Devise or "$") end



local function franciser(t)
	t = t:gsub("%$%s?([%d,]+)(%.?)(%d*)", function(n, point, dec)
		local v = tonumber((n:gsub(",", "")))
		if not v then return nil end
		if point == "" then return N.Argent(v) end
		if #dec == 0 then return N.Argent(v) .. "." end
		if #dec <= 2 then return N.Argent(v + tonumber(dec) / 10 ^ #dec) end
		v = tonumber((n:gsub(",", "")) .. dec)
		return v and N.Argent(v) or nil
	end)
	return t
end



local function motifDe(phrase)
	local out, i = {}, 1
	while i <= #phrase do
		local c = phrase:sub(i, i)
		if c == "%" then
			local d = phrase:sub(i + 1, i + 1)
			if d == "s" then out[#out + 1] = "(.-)"
			elseif d == "d" then out[#out + 1] = "(%-?%d+)"
			elseif d == "%" then out[#out + 1] = "%%" end
			i = i + 2
		else
			out[#out + 1] = c:find("[%^%$%(%)%.%[%]%*%+%-%?]") and ("%" .. c) or c
			i = i + 1
		end
	end
	return "^" .. table.concat(out) .. "$"
end

local function moi() local p = LocalPlayer() return IsValid(p) and p:Nick() or "" end
local function metier() local p = LocalPlayer() return IsValid(p) and p.getDarkRPVar and p:getDarkRPVar("job") or nil end



local REGLES = {
	payday_message = function(m) return { genre = "argent", label = "Salaire", sous = metier(), montant = nombre(m), signe = "+" } end,
	has_given = function(nom, m) return { genre = "argent", label = "Argent reçu", sous = "de " .. nom, montant = nombre(m), signe = "+" } end,
	found_money = function(m) return { genre = "argent", label = "Ramassé", montant = nombre(m), signe = "+" } end,
	found_cash = function(a, n) return { genre = "argent", label = "Ramassé", montant = nombre(a .. n), signe = "+" } end,
	found_cheque = function(a, n, nom) return { genre = "argent", label = "Chèque", sous = "de " .. nom, montant = nombre(a .. n), signe = "+" } end,
	door_sold = function(m) return { genre = "argent", label = "Vente", sous = "propriété", montant = nombre(m), signe = "+" } end,
	sold_x_doors = function(n, m) return { genre = "argent", label = "Vente", sous = n .. " portes", montant = nombre(m), signe = "+" } end,
	npc_killpay = function(m) return { genre = "argent", label = "Prime", sous = "PNJ", montant = nombre(m), signe = "+" } end,
	lottery_won = function(nom, m) if nom == moi() then return { genre = "argent", label = "Loterie", sous = "gagnée", montant = nombre(m), signe = "+" } end end,
	lvl_printer_use = function(x, m) return { genre = "argent", label = "Imprimante", sous = "+" .. x .. " XP", montant = nombre(m), signe = "+" } end,
	you_gave = function(nom, m) return { genre = "depense", label = "Donné", sous = "à " .. nom, montant = nombre(m), signe = "-" } end,
	you_bought = function(quoi, m) return { genre = "depense", label = "Achat", sous = quoi, montant = nombre(m), signe = "-" } end,
	you_bought_x = function(quoi, a, n) return { genre = "depense", label = "Achat", sous = quoi, montant = nombre(a .. n), signe = "-" } end,
	door_bought = function(a, b) return { genre = "depense", label = "Achat", sous = "porte", montant = nombre(a .. b), signe = "-" } end,
	vehicle_bought = function(a, b) return { genre = "depense", label = "Achat", sous = "véhicule", montant = nombre(a .. b), signe = "-" } end,
	property_tax = function(m) return { genre = "depense", label = "Taxe foncière", montant = nombre(m), signe = "-" } end,
	deducted_money = function(m) return { genre = "depense", label = "Retiré", montant = nombre(m), signe = "-" } end,
	lvl_death = function(m) return { genre = "depense", label = "Mort", sous = "argent perdu", montant = nombre(m), signe = "-" } end,
	lvl_recieve_xp = function(x) return { genre = "xp", label = "Expérience", montant = nombre(x), signe = "+", unite = "XP" } end,
	lvl_play_on = function(x) return { genre = "xp", label = "Expérience", sous = "temps de jeu", montant = nombre(x), signe = "+", unite = "XP" } end,
	lvl_kill_npc = function(x) return { genre = "xp", label = "Expérience", sous = "PNJ", montant = nombre(x), signe = "+", unite = "XP" } end,
	lvl_kill_notify2 = function(x, nom) return { genre = "xp", label = "Expérience", sous = nom, montant = nombre(x), signe = "+", unite = "XP" } end,
	lvl_kill_notify = function(x, m, nom) return { genre = "xp", label = "Expérience", sous = nom .. " · +" .. franciser(m), montant = nombre(x), signe = "+", unite = "XP" } end,
	lvl_book_notify = function(x, livre) return { genre = "xp", label = "Expérience", sous = livre, montant = nombre(x), signe = "+", unite = "XP" } end,
	wanted_by_police = function(nom, motif) if nom == moi() then return { genre = "police", texte = "T'es recherché par la police.\nMotif" .. E .. ": " .. motif } end end,
	job_has_become = function(nom, job) if nom == moi() then return { genre = "succes", texte = "Tu es maintenant " .. job .. "." } end end,
	lvl_reach_level = function(nom, niv) if nom == moi() then return { genre = "xp", label = "Niveau supérieur", titre = "Niveau " .. niv, son = "garrysmod/save_load1.wav" } end end,
}
local GENRE_PAR_CLE = {
	payday_unemployed = "erreur", payday_missed = "erreur", money_printer_exploded = "erreur",
	salary_frozen = "attention", money_printer_overheating = "attention", starving = "attention",
	meteor_approaching = "attention", property_tax_cant_afford = "attention", taxday = "attention",
	salary_restored = "succes", job_has_become = "succes", x_made_you_a_y = "succes", job_switch = "succes",
	law_added = "succes", law_removed = "succes", vote_started = "succes", hit_accepted = "succes",
	door_group_set = "succes", created_first_jailpos = "succes", added_jailpos = "succes", rpname_changed = "succes",
	hit_requested = "succes", lottery_entered = "succes", returned_persons_weapons = "succes",
	locked = "cadenas", unlocked = "cadenas",
	have_to_wait = "attente", wait_with_that = "attente", shipment_antispam_wait = "attente", unable_afk_spam_prevention = "attente",
	youre_arrested = "police", youre_arrested_by = "police", youre_unarrested_by = "police", hes_arrested = "police",
	hes_unarrested = "police", wanted_by_police = "police", wanted = "police", wanted_expired = "police", wanted_revoked = "police",
	warrant_ordered = "police", warrant_approved = "police", warrant_denied = "police", warrant_expired = "police",
	warrant_request2 = "police", lockdown_started = "police", lockdown_ended = "police", jail_punishment = "police",
	dead_in_jail = "police", died_in_jail = "police",
}

local motifs
local function construireMotifs()
	motifs = {}
	if not DarkRP or not DarkRP.getPhrase then return end
	local cles = {}
	for k in pairs(REGLES) do cles[#cles + 1] = k end
	for k in pairs(GENRE_PAR_CLE) do cles[#cles + 1] = k end
	for _, cle in ipairs(cles) do
		local phrase = N.Phrases and N.Phrases[cle]
		if phrase then motifs[#motifs + 1] = { motifDe(phrase), cle } end
	end

	table.sort(motifs, function(a, b) return #a[1] > #b[1] end)
end
hook.Add("KvnNotif_PhrasesPretes", "KvnNotif_Motifs", function() motifs = nil end)

local function reconnaitre(texte)
	if not motifs then construireMotifs() end
	for _, m in ipairs(motifs) do
		local caps = { texte:match(m[1]) }
		if caps[1] ~= nil then
			local regle = REGLES[m[2]]
			if regle then
				local carte = regle(unpack(caps))
				if carte then return carte end
				if GENRE_PAR_CLE[m[2]] then return { genre = GENRE_PAR_CLE[m[2]] } end
			else
				return { genre = GENRE_PAR_CLE[m[2]] }
			end
		end
	end
end



N.Pile = N.Pile or {}
local pile = N.Pile
local dernierSon = 0

local function jouerSon(n)
	if not cvSon:GetBool() then return end
	local g = GENRES[n.genre]
	local chemin = n.son or g.son
	if not chemin or RealTime() - dernierSon < 0.08 then return end
	dernierSon = RealTime()
	local p = LocalPlayer()
	if IsValid(p) then p:EmitSound(chemin, 0, g.hauteur or 100, g.volume or 0.5, CHAN_AUTO) end
end

local function cle(n) return table.concat({ n.genre, n.texte or "", n.label or "", n.sous or "", tostring(n.montant or ""), n.titre or "" }, "\1") end


function N.Ajouter(spec)
	local g = GENRES[spec.genre] or GENRES.info
	spec.genre = GENRES[spec.genre] and spec.genre or "info"
	if spec.texte then spec.texte = franciser(tostring(spec.texte)) end
	if spec.sous then spec.sous = franciser(tostring(spec.sous)) end
	local maintenant = RealTime()
	local duree = math.Clamp(math.max(tonumber(spec.duree) or 0, g.duree), 2, 12)


	if isstring(spec.id) and spec.id ~= "" then
		for _, n in ipairs(pile) do
			if not n.part and n.id == spec.id and n.texte ~= spec.texte then n.part = maintenant end
		end
	end


	local k = cle(spec)
	for _, n in ipairs(pile) do
		if not n.part and n.cle == k then
			n.compte = (n.compte or 1) + 1
			n.pouls = maintenant
			n.debutBarre = maintenant
			n.fin = maintenant + duree
			n.duree = duree
			jouerSon(n)
			return n
		end
	end

	spec.cle = k
	spec.ne = maintenant
	spec.debutBarre = maintenant
	spec.duree = duree
	spec.fin = maintenant + duree
	table.insert(pile, 1, spec)


	local visibles = 0
	for _, n in ipairs(pile) do
		if not n.part then
			visibles = visibles + 1
			if visibles > CFG.MaxVisibles then n.part = maintenant end
		end
	end
	jouerSon(spec)
	return spec
end

function N.Legacy(texte, typ, duree)
	texte = string.Trim(tostring(texte or ""))
	if texte == "" then return end
	texte = N.Remplacements and N.Remplacements[texte] or texte
	if N.Silence and N.Silence[texte] then return end
	local carte = reconnaitre(texte) or {}
	carte.genre = carte.genre or CFG.ParType[tonumber(typ) or 0] or "info"
	if carte.montant == nil and not carte.titre and not carte.texte then carte.texte = texte end
	carte.duree = duree
	return N.Ajouter(carte)
end

function N.Progres(id, texte, fraction)
	for _, n in ipairs(pile) do
		if n.id == id and not n.part then
			local nouveau = franciser(tostring(texte or n.texte))
			if nouveau ~= n.texte then n.texte, n.mesure = nouveau, nil end
			n.fraction = fraction
			n.fin = math.huge
			return
		end
	end
	local n = N.Ajouter({ genre = "progres", texte = texte, id = id })
	n.fraction = fraction
	n.fin = math.huge
end

function N.Tuer(id)
	for _, n in ipairs(pile) do
		if n.id == id and not n.part then n.part = RealTime() end
	end
end




local function decouper(texte, largeurMax)
	surface.SetFont("KvnNotif.Msg")
	local lignes = {}
	for para in (texte .. "\n"):gmatch("(.-)\n") do
		local ligne = ""
		for mot in para:gmatch("%S+") do
			local essai = ligne == "" and mot or (ligne .. " " .. mot)
			if surface.GetTextSize(essai) > largeurMax and ligne ~= "" then
				lignes[#lignes + 1] = ligne
				ligne = mot
			else
				ligne = essai
			end
		end
		lignes[#lignes + 1] = ligne
		if #lignes >= 5 then break end
	end

	local sortie = {}
	for i, l in ipairs(lignes) do
		local morceaux, x = {}, 0
		for espace, mot in l:gmatch("(%s*)(%S+)") do
			local w = surface.GetTextSize(espace .. mot)
			local fort = mot:find("$", 1, true) or mot:find(CFG.Devise or "$", 1, true) or mot:find("XP", 1, true) or mot:find("^%d+" .. E .. "s")
			morceaux[#morceaux + 1] = { espace .. mot, x, fort }
			x = x + w
		end
		sortie[i] = morceaux
	end
	return sortie
end

local function mesurer(n)
	local largeur = S(CFG.Largeur)
	local texteL = largeur - S(3 + 12 + 44 + 12 + 16 + 3)
	local h = 0
	n.lignes = nil
	if n.label then h = h + S(17) end
	if n.montant or n.titre then h = h + S(35) end
	if n.texte then
		n.lignes = decouper(n.texte, texteL)
		h = h + #n.lignes * S(23)
	end
	n.blocH = h
	n.mesure = { l = largeur, h = math.max(S(44), h) + S(3 + 12 + 17 + 3) }
	return n.mesure
end



local function sortieDos(t) t = t - 1 return 1 + 2.7 * t * t * t + 1.7 * t * t end
local function sortieCube(t) t = 1 - t return 1 - t * t * t end

local couleurTemp = Color(255, 255, 255)
local function teinte(c, a) couleurTemp.r, couleurTemp.g, couleurTemp.b, couleurTemp.a = c.r, c.g, c.b, a or 255 return couleurTemp end

local function dessinerCarte(n, x, y, maintenant)
	local g = GENRES[n.genre]
	local c = g.couleur
	local m = n.mesure
	local w, h = m.l, m.h
	local age = maintenant - n.ne


	draw.RoundedBox(S(18), x, y + S(5), w, h, OMBRE)
	draw.RoundedBox(S(18), x, y, w, h, CONTOUR)
	draw.RoundedBox(S(15), x + S(3), y + S(3), w - S(6), h - S(6), ENCRE)


	if (n.genre == "argent" or (n.genre == "xp" and n.titre)) and age > 0.3 and age < 1.2 then
		local p = (age - 0.3) / 0.9
		render.SetScissorRect(x + S(3), y + S(3), x + w - S(3), y + h - S(3), true)
		surface.SetMaterial(GRADIENT)
		surface.SetDrawColor(255, 255, 255, 34 * math.sin(p * math.pi))
		surface.DrawTexturedRectRotated(x - S(60) + (w + S(120)) * p, y + h / 2, S(70), h * 1.8, -20)
		render.SetScissorRect(0, 0, 0, 0, false)
	end


	local md = S(44)
	local mx, my = x + S(3 + 12), y + h / 2 - md / 2
	local pop = math.Clamp((age - 0.05) / 0.32, 0, 1)
	local k = 0.4 + 0.6 * sortieDos(pop)
	local d = md * k
	local cx, cy = mx + md / 2, my + md / 2
	surface.SetMaterial(MAT.medaille)
	surface.SetDrawColor(c.r, c.g, c.b, 255)
	surface.DrawTexturedRect(cx - d / 2, cy - d / 2, d, d)
	surface.SetMaterial(MAT.reflet)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(cx - d / 2, cy - d / 2, d, d)
	local ico = MAT["g_" .. (n.icone or g.icone)]
	if ico then
		local gi = S(28) * k
		surface.SetMaterial(ico)
		surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
		if n.genre == "progres" then
			surface.DrawTexturedRectRotated(cx, cy, gi, gi, -(maintenant * 300) % 360)
		else
			surface.DrawTexturedRect(cx - gi / 2, cy - gi / 2, gi, gi)
		end
	end


	local tx = mx + md + S(12)
	local ty = y + h / 2 - n.blocH / 2
	if n.label then
		surface.SetFont("KvnNotif.Label")
		local lab = string.upper(n.label):gsub(E, " "):gsub("é", "É"):gsub("è", "È"):gsub("ê", "Ê"):gsub("ç", "Ç"):gsub("à", "À")
		surface.SetTextColor(c.r, c.g, c.b, 255)
		surface.SetTextPos(tx, ty)
		surface.DrawText(lab)
		if n.sous and n.sous ~= "" then
			local lw = surface.GetTextSize(lab)
			surface.SetFont("KvnNotif.Sous")
			surface.SetTextColor(CRAIE60.r, CRAIE60.g, CRAIE60.b, CRAIE60.a)
			surface.SetTextPos(tx + lw, ty - S(1))
			surface.DrawText(" · " .. n.sous)
		end
		ty = ty + S(17)
	end
	if n.montant or n.titre then
		local texte = n.titre
		if not texte then
			local compte = math.Clamp((age - 0.1) / 0.7, 0, 1)
			local v = math.floor(n.montant * sortieCube(compte) + 0.5)
			texte = (n.signe or "") .. N.Chiffres(v) .. E .. (n.unite or CFG.Devise or "$")
		end

		texte = texte:gsub(E, " ")
		surface.SetFont("KvnNotif.Montant")
		surface.SetTextColor(c.r, c.g, c.b, 255)
		surface.SetTextPos(tx, ty - S(1))
		surface.DrawText(texte)
		ty = ty + S(35)
	end
	if n.lignes then
		surface.SetFont("KvnNotif.Msg")
		for _, ligne in ipairs(n.lignes) do
			for _, morceau in ipairs(ligne) do
				local col = morceau[3] and c or CRAIE
				surface.SetTextColor(col.r, col.g, col.b, 255)
				surface.SetTextPos(tx + morceau[2], ty)
				surface.DrawText(morceau[1])
			end
			ty = ty + S(23)
		end
	end


	local bx, bw, bh, by = x + S(14), w - S(28), math.max(2, math.Round(S(3))), y + h - S(6) - math.max(2, math.Round(S(3)))
	draw.RoundedBox(0, bx, by, bw, bh, PISTE)
	local frac
	if n.fraction then frac = math.Clamp(n.fraction, 0, 1)
	elseif n.fin == math.huge then frac = nil
	else frac = math.Clamp((n.fin - maintenant) / math.max(0.01, n.fin - n.debutBarre), 0, 1) end
	if frac then
		draw.RoundedBox(0, bx, by, bw * frac, bh, c)
	else
		local p = (maintenant * 0.9) % 1
		local seg = bw * 0.3
		local sx = bx - seg + (bw + seg) * p
		local a, b = math.max(bx, sx), math.min(bx + bw, sx + seg)
		if b > a then draw.RoundedBox(0, a, by, b - a, bh, c) end
	end


	if n.compte and n.compte > 1 then
		surface.SetFont("KvnNotif.Badge")
		local t = "×" .. n.compte
		local tw, th = surface.GetTextSize(t)
		local q = math.Clamp((maintenant - (n.pouls or 0)) / 0.25, 0, 1)
		local sc = 1 + 0.35 * (1 - sortieCube(q))
		local bwid, bhei = (tw + S(22)) * sc, (th + S(4)) * sc
		local bxx, byy = x + w + S(10) - bwid, y - S(13) - (bhei - (th + S(4))) / 2
		draw.RoundedBox(bhei / 2, bxx - S(3), byy - S(3), bwid + S(6), bhei + S(6), CONTOUR)
		draw.RoundedBox(bhei / 2 - S(3), bxx, byy, bwid, bhei, c)
		surface.SetTextColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
		surface.SetTextPos(bxx + bwid / 2 - tw / 2, byy + bhei / 2 - th / 2)
		surface.DrawText(t)
	end
end

local derniere = RealTime()
function N.Dessiner()
	local maintenant = RealTime()
	local dt = math.Clamp(maintenant - derniere, 0, 0.1)
	derniere = maintenant
	if #pile == 0 then return end

	local ecran = ScrH() / 1080
	local droite = ScrW() - CFG.Marge * ecran
	local y = CFG.Haut * ecran
	local lissage = 1 - math.exp(-dt * 14)

	for i = #pile, 1, -1 do
		local n = pile[i]
		if not n.part and maintenant >= n.fin then n.part = maintenant end
		if n.part and maintenant - n.part >= 0.24 then table.remove(pile, i) end
	end





	local Z = KAVEN and KAVEN.Zones
	local sous = Z and Z.Sous
	local rang = Z and Z.RANG and Z.RANG.notifs or 20

	for _, n in ipairs(pile) do
		local m = n.mesure or mesurer(n)
		if sous then y = sous("kvn_notif", droite - m.l, y, m.l, m.h, rang, S(CFG.Ecart)) end
		n.y = n.y and (n.y + (y - n.y) * lissage) or y
		local age = maintenant - n.ne
		local e = math.Clamp(age / 0.32, 0, 1)
		local dx = (1 - sortieDos(e)) * S(60)
		local alpha = math.Clamp(age / 0.12, 0, 1)
		if (n.genre == "erreur") and age > 0.3 and age < 0.7 then
			local t = (age - 0.3) / 0.4
			dx = dx + math.sin(t * math.pi * 4) * S(5) * (1 - t)
		end
		if n.part then
			local p = math.Clamp((maintenant - n.part) / 0.24, 0, 1)
			dx = dx + p * p * S(50)
			alpha = alpha * (1 - p)
		end
		surface.SetAlphaMultiplier(alpha)
		dessinerCarte(n, droite - m.l + dx, n.y, maintenant)
		y = y + m.h + S(CFG.Ecart)
	end
	surface.SetAlphaMultiplier(1)
end







local masqueDepuis
function N.Masquer(oui)
	local maintenant = RealTime()
	if oui then
		masqueDepuis = masqueDepuis or maintenant
		return
	end
	if not masqueDepuis then return end
	masqueDepuis = nil
	for i = #pile, 1, -1 do
		local n = pile[i]
		if n.part or (n.fin and n.fin ~= math.huge and n.fin <= maintenant) then table.remove(pile, i) end
	end
	derniere = maintenant
end


hook.Add("PostRenderVGUI", "KvnNotif_Dessin", function()
	if not cvActif:GetBool() or #pile == 0 then return end
	local cache = hook.Run("HUDShouldDraw", "KvnNotif") == false
	if cache or masqueDepuis then N.Masquer(cache) end
	if cache then return end
	if gui.IsGameUIVisible() then return end
	local drawhud = GetConVar("cl_drawhud")
	if drawhud and not drawhud:GetBool() then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local arme = p:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then return end
	N.Dessiner()
end)



local ORIG = N.Originaux or {}
N.Originaux = ORIG

local function installer()
	if notification and notification.AddLegacy ~= N._AddLegacy then
		ORIG.AddLegacy = ORIG.AddLegacy or notification.AddLegacy
		ORIG.AddProgress = ORIG.AddProgress or notification.AddProgress
		ORIG.Kill = ORIG.Kill or notification.Kill
		N._AddLegacy = function(texte, typ, duree)
			if not cvActif:GetBool() then return ORIG.AddLegacy(texte, typ, duree) end
			N.Legacy(texte, typ, duree)
		end
		N._AddProgress = function(id, texte, frac)
			if not cvActif:GetBool() then return ORIG.AddProgress(id, texte, frac) end
			N.Progres(id, texte, frac)
		end
		N._Kill = function(id)
			if ORIG.Kill then ORIG.Kill(id) end
			N.Tuer(id)
		end
		notification.AddLegacy, notification.AddProgress, notification.Kill = N._AddLegacy, N._AddProgress, N._Kill
	end


	if GAMEMODE and GAMEMODE.AddNotify and not N._Notify then
		N._Notify = true
		usermessage.Hook("_Notify", function(msg)
			local texte, typ, duree = msg:ReadString(), msg:ReadShort(), msg:ReadLong()
			MsgC(Color(34, 201, 190), "[Kaven] ", Color(220, 220, 220), texte, "\n")
			if cvActif:GetBool() then N.Legacy(texte, typ, duree)
			else GAMEMODE:AddNotify(texte, typ, duree) surface.PlaySound(GAMEMODE.Config and GAMEMODE.Config.notificationSound or "buttons/lightswitch2.wav") end
		end)
	end

	if FPP and FPP.AddNotify and FPP.AddNotify ~= N._FPP then
		ORIG.FPP = ORIG.FPP or FPP.AddNotify
		N._FPP = function(texte, bon, duree)
			if not cvActif:GetBool() then return ORIG.FPP(texte, bon, duree) end
			N.Legacy(texte, bon and 0 or 1, duree)
		end
		FPP.AddNotify = N._FPP
	end


	if KAVEN and KAVEN.Interface and KAVEN.Interface.Notifier ~= N._Kaven then
		N._Kaven = function(texte, genre, montant)
			genre = ({ alerte = "attention", argent = "argent", xp = "xp", info = "info" })[genre] or genre or "info"
			return N.Ajouter({ genre = genre, texte = texte })
		end
		KAVEN.Interface.Notifier = N._Kaven
		KAVEN.Interface.DessinerNotifications = function() end
	end
end
N.Installer = installer
installer()
hook.Add("PostGamemodeLoaded", "KvnNotif_Installer", function() installer() end)
hook.Add("InitPostEntity", "KvnNotif_Installer", function() installer() timer.Simple(2, installer) end)
timer.Create("KvnNotif_Installer", 5, 6, installer)



net.Receive("kvn_notif", function()
	local spec = {
		genre = net.ReadString(), texte = net.ReadString(), label = net.ReadString(), sous = net.ReadString(),
		montant = net.ReadDouble(), duree = net.ReadFloat(), signe = net.ReadString(), unite = net.ReadString(),
		id = net.ReadString(),
	}
	for _, k in ipairs({ "texte", "label", "sous", "signe", "unite", "id" }) do if spec[k] == "" then spec[k] = nil end end

	if spec.genre == "retirer" then
		if spec.id then N.Tuer(spec.id) end
		return
	end
	if spec.montant ~= spec.montant or spec.montant == -1 then spec.montant = nil end
	N.Ajouter(spec)
end)



concommand.Add("kvn_notifs_demo", function()
	local ph = N.Phrases
	local seq = {
		function() N.Legacy(string.format(ph.payday_message, "$45"), 4, 4) end,
		function() N.Legacy(string.format(ph.door_cannot_afford), 1, 4) end,
		function() N.Legacy(string.format(ph.has_given, "Kevin_du_92", "$250"), 0, 4) end,
		function() N.Legacy(ph.locked, 0, 2) end,
		function() N.Legacy(ph.locked, 0, 2) end,
		function() N.Legacy(ph.locked, 0, 2) end,
		function() N.Legacy(string.format(ph.lvl_play_on, 120), 0, 4) end,
		function() N.Legacy(string.format(ph.have_to_wait, 12, "refaire ça"), 1, 4) end,
		function() N.Legacy(string.format(ph.you_bought, "Glock 17", "$1,500"), 0, 4) end,
		function() N.Legacy(string.format(ph.lvl_reach_level, moi(), 12), 3, 4) end,
		function() N.Legacy(string.format(ph.wanted_by_police, moi(), "braquage de la supérette", "Agent Lopez"), 0, 6) end,
		function() N.Legacy(ph.money_printer_overheating, 0, 4) end,
		function() N.Legacy(string.format(ph.job_has_become, moi(), "Gendarme"), 0, 4) end,
		function() notification.AddProgress("kvn_demo", ph.picking_lock) timer.Simple(4, function() notification.Kill("kvn_demo") end) end,
	}
	for i, f in ipairs(seq) do timer.Simple((i - 1) * 0.9, f) end
end)

function N.Etat()
	local t = {}
	for _, n in ipairs(pile) do t[#t + 1] = { genre = n.genre, texte = n.texte, label = n.label, montant = n.montant, compte = n.compte, h = n.mesure and n.mesure.h } end
	return t
end

