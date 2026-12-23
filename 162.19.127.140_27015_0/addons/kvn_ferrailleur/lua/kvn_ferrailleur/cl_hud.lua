-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_hud.lua














KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
F.Hud = F.Hud or {}
local HF = F.Hud

local function hex(s, a) return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255) end
local CRAIE, OR, LAGON, ALERTE, SAUMON, VERT = hex("F4F7F3"), hex("FFD166"), hex("7FE8DC"), hex("F06A5A"), hex("F8907F"), hex("9BE15D")
local CONTOUR, PISTE, AZUR = hex("07111B"), hex("05141B"), hex("3D8BFF")
local ORANGE, ORANGE_VIF = hex("FF9A5C"), hex("FF8A4C")
HF.Hex = hex
local CRAIE82 = Color(244, 247, 243, 209)
HF.C = { craie = CRAIE, ["or"] = OR, lagon = LAGON, alerte = ALERTE, saumon = SAUMON, vert = VERT, contour = CONTOUR, azur = AZUR }

local STYLE = { r = 16, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local MG = { 16, 10, 16, 30 }

local function outils()
	local H = KvnPolice and KvnPolice.Hud
	if H and H.Sprite and H.Poser and H.FondCarte and H.Texte and H.Police and H.Largeur then return H end
	return nil
end
HF.Outils = outils



local MAT = {}
local function icone(nom)
	if MAT[nom] ~= nil then return MAT[nom] or nil end
	MAT[nom] = false
	local b64 = F.IconesPNG and F.IconesPNG[nom]
	if not b64 then return nil end
	local chemin = "kvn_ferrailleur/icones/" .. nom .. ".png"
	local octets = util.Base64Decode(b64)
	if not octets then return nil end
	file.CreateDir("kvn_ferrailleur/icones")
	if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
	local m = Material("data/" .. chemin, "smooth mips")
	if m and not m:IsError() then MAT[nom] = m end
	return MAT[nom] or nil
end
HF.Icone = icone



local W, HC = 404, 82

local function majuscule(t) return string.upper(string.sub(t, 1, 1)) .. string.sub(t, 2) end


local function statut(c, maintenant)
	local phase = c.phase or 1
	if c.broyage then return "Ça broie : reste à côté", OR end
	if phase == 5 then return "Livre-la au broyeur", LAGON end
	if c.alarme and phase <= 3 then return "L'alarme hurle : grouille", ALERTE end
	if phase == 4 then
		if c.traceur == "attente" then
			return "Traceur dans " .. F.Duree((c.traceurT or maintenant) - maintenant), OR
		elseif c.traceur == "actif" then
			if c.arrachage then return "Tu arraches le traceur…", VERT end
			return "Traceur actif : on te voit", SAUMON
		elseif c.traceur == "arrache" then
			return "Traceur arraché : à la casse", VERT
		end
		return "File à la casse", LAGON
	end
	if phase == 3 then return "Monte, et fais les fils", LAGON end
	if phase == 2 then return "C'est elle : force la portière", LAGON end
	local S = F.Signal
	local moi = LocalPlayer()
	if S and S.centre and IsValid(moi) then
		local d = moi:GetPos() - S.centre
		d.z = 0
		if d:Length() <= S.r then return "Elle est dans le coin", LAGON end
	end

	local lieu = c.lieu or (S and S.lieu)
	if not lieu then return "Le premier signal arrive…", ORANGE end
	local court = string.match(lieu, "^près de la (.+)$") or string.match(lieu, "^près du (.+)$")
		or string.match(lieu, "^près de l'(.+)$") or string.match(lieu, "^près de (.+)$")
	return majuscule(lieu), ORANGE, court and majuscule(court)
end

local function barre(c, maintenant)
	if c.arrachage then
		return math.Clamp((maintenant - c.arrachage) / (c.arracher or 6), 0, 1), VERT
	end
	if c.traceur == "actif" and c.prochainTraceur then
		return math.Clamp(1 - (c.prochainTraceur - maintenant) / 10, 0, 1), ALERTE
	end
	if (c.phase or 1) == 1 and F.Signal and F.Signal.prochain then
		return math.Clamp(1 - (F.Signal.prochain - maintenant) / 30, 0, 1), ORANGE
	end
	return math.Clamp((c.fin - maintenant) / 720, 0, 1), LAGON
end



local function badgeClasse(H, x, cy, u, lettre, couleur, h)
	lettre = lettre or "?"
	local corps = h * 0.62
	local w = math.max(h * 1.22, H.Largeur(lettre, "titre", corps) + h * 0.55) * u
	local hh, s, b = h * u, h * u * 0.106, 2 * u
	local x0, y0 = x + s + b, cy - hh / 2
	local function para(dx, dy, ins, col)
		draw.NoTexture()
		surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
		surface.DrawPoly({
			{ x = x0 + dx + s + ins, y = y0 + dy + ins }, { x = x0 + dx + w + s - ins, y = y0 + dy + ins },
			{ x = x0 + dx + w - s - ins, y = y0 + dy + hh - ins }, { x = x0 + dx - s + ins, y = y0 + dy + hh - ins } })
	end
	para(0, 3 * u, -b, CONTOUR)
	para(0, 0, -b, CONTOUR)
	para(0, 0, 0, couleur)
	H.Texte(lettre, "titre", corps, x0 + w / 2, cy + corps * 0.36 * u, CONTOUR, 1, u)
	return w + 2 * s + 2 * b
end
HF.Badge = badgeClasse

local function dessinerCarte(ox, oy, u, d)
	local H = d.H
	H.FondCarte(ox, oy, W * u, HC * u, u, STYLE)

	if H.Boite then H.Boite(ox + 9 * u, oy + 15 * u, 5 * u, (HC - 30) * u, 2.5 * u, d.teinte) end
	local wb = badgeClasse(H, ox + 20 * u, oy + 23.5 * u, u, d.lettre, d.teinte, 22) / u
	local wPrime = H.Largeur(d.prime, "titre", 18)

	local place = W - 20 - wb - 10 - 16 - wPrime - 12
	local taille = H.Largeur(d.nom, "titre", 18) > place and 16 or 18
	local nom = H.Tronquer and H.Tronquer(d.nom, "titre", taille, place) or d.nom
	H.Texte(nom, "titre", taille, ox + (20 + wb + 10) * u, oy + 30 * u, CRAIE, 0, u)
	H.Texte(d.prime, "titre", 18, ox + (W - 16) * u, oy + 30 * u, OR, 2, u)
	if H.Cercle then H.Cercle(ox + 26.5 * u, oy + 51 * u, 4.5 * u, d.couleur) end
	local wTemps = H.Largeur(d.temps, "titre", 17)

	place = W - 52 - wTemps - 10
	local texte = d.statut
	if d.court and H.Largeur(texte, "fort", 16) > place then texte = d.court end
	texte = H.Tronquer and H.Tronquer(texte, "fort", 16, place) or texte
	H.Texte(texte, "fort", 16, ox + 37 * u, oy + 57 * u, d.couleur, 0, u)
	H.Texte(d.temps, "titre", 17, ox + (W - 16) * u, oy + 57 * u, CRAIE, 2, u)
end

local carteD = {}
local function carte(H, maintenant)
	local c = F.Contrat()
	if not c then return end
	local s, coul, court = statut(c, maintenant)
	local d = carteD
	d.H = H
	d.nom = c.nom or ""
	d.prime = F.Argent(c.estimation or c.prime or 0)
	d.statut, d.couleur, d.court = s, coul, court
	d.temps = F.Duree(c.fin - maintenant)
	d.lettre = c.lettre or "C"
	d.teinte = hex(isstring(c.teinte) and #c.teinte == 6 and c.teinte or "8FA9B0")
	local cle = d.nom .. "|" .. d.prime .. "|" .. s .. "|" .. d.temps .. "|" .. coul.r .. "|" .. d.lettre
	local k = H.k
	local sp = H.Sprite("ferrailleur_carte", cle, 0, W, HC, MG, dessinerCarte, d)
	local x, y = 40 * k, 128 * k
	H.Poser(sp, x, y, 1)

	local frac, bc = barre(c, maintenant)
	local bx, by, bw, bh = x + 22 * k, y + 68 * k, (W - 38) * k, math.max(2, 4 * k)
	draw.RoundedBox(bh / 2, bx, by, bw, bh, PISTE)
	if frac > 0 then draw.RoundedBox(bh / 2, bx, by, math.max(bh, bw * frac), bh, bc) end
end



local file, courant = {}, nil


local function decrire(t, victime)
	local typ = t.type
	local v = t.voiture or "voiture"
	if victime then
		if typ == "vol" and t.alarme then return "On force ta " .. v .. " !", "Elle est " .. (t.lieu or "en ville") .. ". La police arrive.", ALERTE, "alerte", "bip", 5 end
		if typ == "vol" then return "On te vole ta " .. v .. " !", "Suis le repère. La police est prévenue.", ALERTE, "alerte", "bip", 5 end
		if typ == "perdu" then return "Signal perdu", "Le traceur de ta voiture a été arraché.", SAUMON, "perdu", "echec", 4.5 end
		if typ == "casse" then return "Ta voiture a fini à la casse", "Tu la ressors dans " .. (t.minutes or 15) .. " min.", OR, "croix", "echec", 5 end
		if typ == "fin" then return "Vol raté", "Le voleur a lâché ta " .. v .. ".", VERT, "coche", "ouvert", 4.5 end
		return nil
	end
	if typ == "commande" then return "Contrat lancé", "Va chercher la " .. v .. ". Tu as " .. math.floor((t.duree or 720) / 60) .. " minutes.", ORANGE_VIF, "cle", "cible", 4 end
	if typ == "signal" then return "Premier signal", "La " .. v .. " est " .. (t.lieu or "en ville") .. ".", ORANGE_VIF, "radar", nil, 4.5 end
	if typ == "alarme" then return "L'alarme hurle", "La police arrive. Finis vite.", ALERTE, "alerte", "bip", 4 end
	if typ == "traceur" then return "Le traceur s'est allumé", "Arrête-toi, descends, maintiens [R] près de la voiture.", ALERTE, "repere", "bip", 5.5 end
	if typ == "arrache" then return "Traceur arraché", "Plus personne ne te suit. Direction la casse.", VERT, "perdu", "ouvert", 4 end
	if typ == "livree" then return "+" .. F.Argent(t.paie or 0), v .. " livrée.", OR, "dollar", "caisse", 5, true, 3 end
	if typ == "ratee" then return "Contrat perdu", t.raison or "", ALERTE, "croix", "echec", 5 end
	if typ == "rang" then
		local r = F.Config.Rangs[tonumber(t.nouveau) or 1] or {}
		local tr = F.Config.Tranches[r.tranche or 1]
		local ligne = not F.Config.ClassesOuvertes and tr and tr.sous and ("Les voitures jusqu'à " .. math.floor(tr.sous / 1000000) .. " M$ sont pour toi.")
			or "Toutes les voitures sont pour toi."
		return "Tu passes classe " .. (r.lettre or ""), ligne, hex(r.couleur or "FFD166"), nil, "rang", 5.5, nil, nil, r.lettre
	end
	return nil
end

function HF.Moment(t, victime)
	local titre, ligne, couleur, ico, son, duree, argent, tenir, lettre = decrire(t, victime)
	if not titre then return end
	if #file >= 4 then table.remove(file, 1) end
	file[#file + 1] = { titre = titre, ligne = ligne, couleur = couleur, icone = ico, son = son, duree = duree or 4.5,
		argent = argent, tenir = tenir or 1.6, lettre = lettre, age = 0 }
	HF.MajCrochet()
end

local function jouer(m)
	if not m.son then return end
	if m.son == "rang" then
		local H = outils()
		if H and H.Son then pcall(H.Son, "promotion") return end
		m.son = "caisse"
	end
	if F.Sons then F.Sons.Jouer(m.son) end
end


local function morceaux(ligne)
	local l, pos = {}, 1
	for avant, touche, apres in string.gmatch(ligne, "()%[([^%]]+)%]()") do
		if avant > pos then l[#l + 1] = { texte = string.sub(ligne, pos, avant - 1) } end
		l[#l + 1] = { touche = touche }
		pos = apres
	end
	if pos <= #ligne then l[#l + 1] = { texte = string.sub(ligne, pos) } end
	return l
end

local BLOC, SEP = 98, 3

local function largeurLigne(H, m)
	local w = 0
	for _, p in ipairs(m.morceaux) do
		w = w + (p.touche and (H.Largeur(p.touche, "titre", 15) + 18 + 8) or H.Largeur(p.texte, "fort", 18))
	end
	return w
end

local function mesurer(m, H)
	m.morceaux = morceaux(m.ligne or "")
	local tt = H.Largeur(m.titre, "titre", m.argent and 38 or 28)
	local tl = largeurLigne(H, m)
	m.w = math.Clamp(math.max(tt, tl) + BLOC + SEP + 20 + 30, 560, 960)
	m.h = 104
end

local function dessinerMoment(ox, oy, u, m)
	local H = m.H
	local st = { r = 22, contour = 3, ombre = 6, douceY = 20, douceFlou = 40, douceA = 0.4 }
	H.FondCarte(ox, oy, m.w * u, m.h * u, u, st)

	local ix, iy, ih, ir = ox + 3 * u, oy + 3 * u, (m.h - 6) * u, 19 * u
	if H.Boite and H.BoiteDegrade then
		H.Boite(ix, iy, BLOC * u + ir, ih, ir, m.couleur)
		H.BoiteDegrade(ix + BLOC * u, iy, ir + 2 * u, ih, 0, H.C and H.C.fondHaut or Color(27, 69, 83), H.C and H.C.fondBas or Color(21, 58, 70))
		H.Boite(ix + BLOC * u, iy, SEP * u, ih, 0, CONTOUR)
	end
	local cx, cy = ix + BLOC / 2 * u, oy + m.h / 2 * u
	if m.lettre then
		H.Texte(m.lettre, "titre", 46, cx, cy + 16.5 * u, CONTOUR, 1, u)
	else
		local mat = icone(m.icone)
		if mat then
			surface.SetMaterial(mat)
			surface.SetDrawColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255)
			surface.DrawTexturedRect(cx - 20 * u, cy - 20 * u, 40 * u, 40 * u)
		end
	end
	local tx = ix + (BLOC + SEP + 20) * u
	if m.argent then
		H.Texte(m.titre, "titre", 38, tx, oy + 52 * u, OR, 0, u)
	else
		H.Texte(m.titre, "titre", 28, tx, oy + 47 * u, CRAIE, 0, u)
	end

	local x, base = tx, oy + 78 * u
	for _, p in ipairs(m.morceaux or { { texte = m.ligne or "" } }) do
		if p.touche then
			local wl = H.Largeur(p.touche, "titre", 15)
			local kw, kh = (wl + 18) * u, 27 * u
			local ky = base - 20 * u
			if H.Boite then
				H.Boite(x + 2 * u, ky + 3 * u, kw, kh, 8 * u, Color(180, 140, 50))
				H.Boite(x + 2 * u, ky, kw, kh, 8 * u, OR)
			end
			H.Texte(p.touche, "titre", 15, x + 2 * u + kw / 2, ky + 19.5 * u, CONTOUR, 1, u)
			x = x + kw + 8 * u
		else
			x = x + H.Texte(p.texte, "fort", 18, x, base, CRAIE82, 0, u)
		end
	end
end

local function moments(H, dt)
	if not courant then
		courant = table.remove(file, 1)
		if not courant then return end
		courant.age = 0
		jouer(courant)
	end
	local m = courant
	m.age = m.age + dt

	if #file > 0 and m.age > m.tenir and m.duree > m.age then m.duree = m.age end
	if m.age > m.duree + 0.4 then
		courant = nil
		H.BasVisible = false
		return
	end
	m.H = H
	if not m.w then mesurer(m, H) end
	local entree = H.Sortie and H.Sortie(m.age / 0.35) or 1
	local alpha = math.min(math.Clamp(m.age / 0.25, 0, 1), math.Clamp((m.duree + 0.4 - m.age) / 0.4, 0, 1))
	local y0 = 800 + (1 - entree) * 18
	local k = H.k
	local sp = H.Sprite("ferrailleur_moment", m, 0, m.w, m.h, { 16, 10, 16, 44 }, dessinerMoment, m)
	H.Poser(sp, (960 - m.w / 2) * k, y0 * k, alpha)

	H.BasVisible = true
	H.BasHaut = 800
end

function HF.MomentsEnCours() return courant ~= nil or #file > 0 end



function HF.Indice(texte, duree)
	local H = outils()
	if H and H.Indice then
		H.Indice(texte, duree or 3)
	elseif texte and texte ~= "" then
		chat.AddText(LAGON, "Ferrailleur · ", CRAIE, (string.gsub(texte, "[%[%]]", "")))
	end
end



surface.CreateFont("KvnFer.Repli", { font = "Kaven Texte Fort", size = math.max(14, math.Round(ScrH() / 1080 * 20)), weight = 400, extended = true })
local function repli(maintenant)
	local c = F.Contrat()
	if c then
		local s, coul = statut(c, maintenant)
		local k = ScrH() / 1080
		draw.RoundedBox(12, 40 * k, 128 * k, W * k, 64 * k, Color(15, 42, 51, 235))
		draw.SimpleText((c.nom or "") .. " · " .. F.Argent(c.estimation or c.prime or 0), "KvnFer.Repli", 54 * k, 142 * k, CRAIE)
		draw.SimpleText(s .. " · " .. F.Duree(c.fin - maintenant), "KvnFer.Repli", 54 * k, 166 * k, coul)
	end
	while #file > 0 do
		local m = table.remove(file, 1)
		chat.AddText(LAGON, "Ferrailleur · ", CRAIE, m.titre .. (m.ligne ~= "" and (" " .. m.ligne) or ""))
	end
	courant = nil
end



local function aDessiner()
	if F.Contrat() then return true end
	if HF.MomentsEnCours() then return true end
	if F.Victime or next(F.Traces) then return true end
	return false
end

local function visible(H)
	if H.EstVisible ~= nil and H.Maintenant and RealTime() - H.Maintenant < 0.5 then return H.EstVisible end
	local ok, v = pcall(H.Visible)
	return ok and v == true
end

local actif, retrait, dernier = false, false, 0
local erreurs = {}
local function erreur(nom, err)
	if (erreurs[nom] or 0) > RealTime() then return end
	erreurs[nom] = RealTime() + 10
	ErrorNoHalt("[Kaven Ferrailleur] HUD (" .. nom .. ") : " .. tostring(err) .. "\n")
end

local function dessiner()
	local maintenant = CurTime()
	local reel = RealTime()
	local dt = math.Clamp(reel - dernier, 0, 0.1)
	dernier = reel
	local H = outils()
	if not H then
		repli(maintenant)
	elseif visible(H) then
		render.PushFilterMag(TEXFILTER.LINEAR)
		render.PushFilterMin(TEXFILTER.LINEAR)
		local ok, err = pcall(carte, H, maintenant)
		if not ok then erreur("carte", err) end
		if F.Monde and F.Monde.Dessiner then
			ok, err = pcall(F.Monde.Dessiner, H, maintenant)
			if not ok then erreur("monde", err) end
		end
		ok, err = pcall(moments, H, dt)
		if not ok then erreur("moments", err) end
		render.PopFilterMin()
		render.PopFilterMag()
	end
	if not aDessiner() and not retrait then
		retrait = true
		timer.Simple(0, function()
			retrait = false
			HF.MajCrochet()
		end)
	end
end


function HF.MajCrochet()
	local b = aDessiner()
	if b == actif then return end
	actif = b
	if b then
		dernier = RealTime()
		hook.Add("HUDPaint", "KvnFerrailleur_HUD", dessiner)
	else
		hook.Remove("HUDPaint", "KvnFerrailleur_HUD")
	end
end

function HF.Etat(t, ancien)
	HF.MajCrochet()
end


if F.Moi then timer.Simple(0, HF.MajCrochet) end

