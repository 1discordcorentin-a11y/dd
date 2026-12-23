-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/64-annonces.lua
































KAVEN.Annonces = KAVEN.Annonces or {}
local A = KAVEN.Annonces
local CH = KAVEN.Charte
local N = KAVEN.Net

A.Reglages = {
	Haut = 26,
	LargeurMin = 470,
	LargeurMax = 780,
	DureeBase = 5.5,
	DureeParMot = 0.42,
	DureeMin = 9,
	DureeMax = 14,
	Attente = 150,
	AttenteFlash = 60,
	FileMax = 4,
	DureeMairie = 8.6,
}
local R = A.Reglages

local cvActif = CreateClientConVar("kvn_annonces", "1", true, false,
	"Annonces de la ville (coffres pleins, braquages, recrutements) : 1 oui, 0 non. « !annonces on » dans le chat.")



local ENCRE = CH.Encre
local CONTOUR = Color(6, 24, 30)
local OMBRE = Color(6, 24, 30, 140)
local PISTE = Color(27, 61, 72)
local CRAIE = CH.Craie
local OR = CH.Etincelle
local LAGON = CH.TurquoiseClair
local E = "\194\160"

local s = 1
local function S(v) return v * s end


local tampons, tour = {}, 0
for i = 1, 24 do tampons[i] = Color(0, 0, 0) end
local function teinte(c, a)
	tour = tour % #tampons + 1
	local t = tampons[tour]
	t.r, t.g, t.b, t.a = c.r, c.g, c.b, math.Clamp(math.floor(a or c.a or 255), 0, 255)
	return t
end





local POLICES = {
	{ "KvnAnnonce.Etiquette", "Kaven Texte Gras", 12, 1.251 },
	{ "KvnAnnonce.Titre", "Kaven Titre", 24, 1.145 },
	{ "KvnAnnonce.TitreEvt", "Kaven Titre", 27, 1.145 },
	{ "KvnAnnonce.Ligne", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnAnnonce.LigneFort", "Kaven Texte Fort", 15, 1.251 },
	{ "KvnAnnonce.Puce", "Kaven Texte Fort", 13, 1.251 },

	{ "KvnAnnonce.V.Source", "Kaven Texte Gras", 14, 1.251 },
	{ "KvnAnnonce.V.Lieu", "Kaven Texte Fort", 14, 1.251 },
	{ "KvnAnnonce.V.Titre", "Kaven Titre", 25, 1.145 },
	{ "KvnAnnonce.V.Ligne", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnAnnonce.V.LigneFort", "Kaven Texte Fort", 15, 1.251 },
	{ "KvnAnnonce.V.Touche", "Kaven Texte Gras", 12, 1.251 },
	{ "KvnAnnonce.V.Distance", "Kaven Texte Fort", 13, 1.251 },
}
local function polices()
	s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
	if A.Courante then A.Courante.mise = nil end
end
polices()
hook.Add("OnScreenSizeChanged", "kaven_annonces_polices", function() polices() end)



local MAT = {}
local function chargerIcones()
	if not KAVEN_ANNONCES_ICONES then return end
	file.CreateDir("kvn_annonces")
	for nom, b64 in pairs(KAVEN_ANNONCES_ICONES) do
		local chemin = "kvn_annonces/" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end

		MAT[nom] = Material("data/" .. chemin, string.sub(nom, 1, 2) == "v_" and "smooth" or "smooth mips")
	end
end
chargerIcones()
local GRADIENT = Material("gui/center_gradient")
local DEGRADE = Material("vgui/gradient-l")




local web = {}
local function imageWeb(nom)
	local m = web[nom]
	if m ~= nil then return m or nil end
	web[nom] = false

	local dossier = string.sub(nom, 1, 4) == "noel" and "n/c/" or "c/"
	local chemin = "kaven_caisses/" .. string.gsub(dossier, "/", "_") .. nom .. ".png"
	if dossier == "c/" then chemin = "kaven_caisses/c/" .. nom .. ".png" end
	local function charger()
		local mat = Material("../data/" .. chemin, "smooth mips")
		web[nom] = (mat and not mat:IsError()) and mat or false
	end
	if file.Exists(chemin, "DATA") then charger() return web[nom] or nil end
	local cv = GetConVar("kaven_caisses_images")
	local base = (cv and cv:GetString() ~= "" and cv:GetString()) or (KAVEN.Caisses and KAVEN.Caisses.Images) or "https://kavenrp.fr/caisses/"
	http.Fetch(base .. dossier .. nom .. ".png", function(corps, _, _, code)
		if code ~= 200 or #corps < 500 or string.sub(corps, 2, 4) ~= "PNG" then return end
		file.CreateDir("kaven_caisses/c")
		file.Write(chemin, corps)
		charger()
	end)
	return nil
end
A.ImageWeb = imageWeb



hook.Add("InitPostEntity", "kaven_annonces_caisse_images", function()
	timer.Simple(15, function()
		local Ca = KAVEN.Caisses
		local vu = {}
		for _, st in pairs(A.Styles or {}) do
			local c = st.caisse and Ca and Ca.ParId and Ca.ParId[st.caisse]
			local e = c and c.evenement
			if e and not vu[st.caisse] and os.time() > e.debut - 4 * 86400 and os.time() < e.fin + 3600 then
				vu[st.caisse] = true
				imageWeb(st.caisse)
				if st.theme ~= "noel" then imageWeb(st.caisse .. "_feu") end
			end
		end
	end)
end)




function A.Argent(n)
	local t = tostring(math.floor(math.abs(tonumber(n) or 0))):reverse():gsub("(%d%d%d)", "%1" .. E:reverse()):reverse()
	if string.sub(t, 1, #E) == E then t = string.sub(t, #E + 1) end
	return t .. E .. "$"
end


local JETON = "\2"


local function remplir(t, d, montantDefile)
	t = string.gsub(t, "{m}", montantDefile and JETON or A.Argent(d.montant))
	t = string.gsub(t, "{n}", tostring(d.nombre or 0))
	t = string.gsub(t, "{d}", tostring(d.duree or 0))

	t = string.gsub(t, " ([:;!%?])", E .. "%1")
	t = string.gsub(t, "(%d) (%a)", "%1" .. E .. "%2")
	return t
end


local function morceaux(texte)
	local sortie, i, n = {}, 1, #texte
	local tampon = {}
	local function vider()
		if #tampon > 0 then sortie[#sortie + 1] = { t = table.concat(tampon), c = CRAIE } tampon = {} end
	end
	while i <= n do
		local ch = string.sub(texte, i, i)
		local fin = (ch == "[" and string.find(texte, "]", i + 1, true)) or (ch == "*" and string.find(texte, "*", i + 1, true))
		if fin then
			vider()
			sortie[#sortie + 1] = { t = string.sub(texte, i + 1, fin - 1), c = ch == "[" and OR or LAGON, marque = ch == "[" and "or" or "nom" }
			i = fin + 1
		else
			tampon[#tampon + 1] = ch
			i = i + 1
		end
	end
	vider()
	return sortie
end


local function brut(texte)
	return (string.gsub(string.gsub(texte, "[%[%]%*]", ""), JETON, ""))
end



local REPLIS = { brinks = "police", mairie = "police", securite = "police" }


function A.Role()
	local p = LocalPlayer()


	if not IsValid(p) then return "autre" end
	local t = p:Team()
	local gangs = KAVEN.Addons and KAVEN.Addons.Gangs and KAVEN.Addons.Gangs() or {}
	for _, g in ipairs(gangs) do
		if g == t then return "gang" end
	end
	if t == TEAM_BRINKS then return "brinks" end
	if t == TEAM_MAYOR or t == TEAM_GARDE then return "mairie" end
	local cp = GAMEMODE and GAMEMODE.CivilProtection
	if cp and cp[t] then return "police" end
	if t == TEAM_SECURITE then return "securite" end
	if t == TEAM_JOURNALISTE then return "journaliste" end
	if t == TEAM_MEDIC then return "medecin" end
	if t == TEAM_CHASSEUR then return "chasseur" end
	return "autre"
end

local function pourMoi(pour, role)
	return pour[role] or (REPLIS[role] and pour[REPLIS[role]]) or pour.autre or ""
end









local C = { contour = 3, rayon = 20, medaille = 58, gauche = 14, ecart = 16, droite = 22,
	yEtiquette = 14, yTitre = 31, yLigne = 62, hLigne = 21, bas = 37, espace = 2.2, image = 92 }

local EV = { image = 152, texte = 164, droite = 26, yEtiquette = 17, yTitre = 34, yLigne = 72, bas = 40, largeurMin = 600 }

local function largeurEspacee(texte, police)
	surface.SetFont(police)
	local total, nb = 0, 0
	for c in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
		total = total + surface.GetTextSize(c)
		nb = nb + 1
	end
	return total + math.max(0, nb - 1) * S(C.espace)
end

local function texteEspace(texte, police, x, y, couleur)
	surface.SetFont(police)
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	for c in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(c)
		x = x + surface.GetTextSize(c) + S(C.espace)
	end
	return x
end




local function estTouche(m)
	return m.marque == "or" and not string.find(m.t, "[%s\194%$]") and #m.t <= 12
end


local POLICES_LIGNE = { ligne = "KvnAnnonce.Ligne", fort = "KvnAnnonce.LigneFort", touche = "KvnAnnonce.Puce", pad = 12, apres = 2 }
local POLICES_VERRE = { ligne = "KvnAnnonce.V.Ligne", fort = "KvnAnnonce.V.LigneFort", touche = "KvnAnnonce.V.Touche", pad = 14, apres = 3, avant = 1 }


local function rangerLigne(liste, largeurMax, P)
	P = P or POLICES_LIGNE
	local lignes, ligne, x = {}, {}, 0
	local function pousser(m, l)
		if x > 0 and x + l > largeurMax and #ligne > 0 then

			local der = ligne[#ligne]
			if der.t and not der.touche then der.t = string.gsub(der.t, "%s+$", "") end
			lignes[#lignes + 1] = ligne
			ligne, x = {}, 0
			if m.t and not m.touche then m.t = string.gsub(m.t, "^%s+", "") end
			surface.SetFont(m.police)
			l = m.touche and l or surface.GetTextSize(m.t)
		end
		m.x, m.l = x, l
		ligne[#ligne + 1] = m
		x = x + l
	end
	for _, m in ipairs(liste) do
		if estTouche(m) then
			surface.SetFont(P.touche)
			local l = surface.GetTextSize(m.t) + S(P.pad)

			pousser({ t = m.t, touche = true, police = P.touche, c = OR, avant = S(P.avant or 0) }, l + S(P.apres) + S(P.avant or 0))
		elseif m.marque then
			surface.SetFont(P.fort)
			pousser({ t = m.t, c = m.c, marque = m.marque, police = P.fort }, surface.GetTextSize(m.t))
		else

			for blanc, mot in string.gmatch(m.t, "(%s*)(%S+)") do
				surface.SetFont(P.ligne)
				local t = blanc .. mot
				pousser({ t = t, c = CRAIE, police = P.ligne }, surface.GetTextSize(t))
			end
			if string.find(m.t, "%s$") then
				surface.SetFont(P.ligne)
				pousser({ t = " ", c = CRAIE, police = P.ligne }, surface.GetTextSize(" "))
			end
		end
	end
	if #ligne > 0 then lignes[#lignes + 1] = ligne end
	local large = 0
	for _, l in ipairs(lignes) do
		local der = l[#l]
		large = math.max(large, der.x + der.l)
	end
	return lignes, large
end


local function mettreEnPage(a)


	if a.style.mise then return a.style.mise(a) end
	local m = {}

	local ev = a.style.caisse ~= nil
	m.policeTitre = ev and "KvnAnnonce.TitreEvt" or "KvnAnnonce.Titre"
	m.titre = {}
	local xTitre = 0
	surface.SetFont(m.policeTitre)
	for _, mo in ipairs(morceaux(a.titre)) do
		local t = string.gsub(mo.t, E, " ")
		local defile = string.find(t, JETON, 1, true) ~= nil
		local final = defile and string.gsub(t, JETON, (string.gsub(A.Argent(a.d.montant), E, " "))) or t
		local l = surface.GetTextSize(final)
		m.titre[#m.titre + 1] = { t = final, gabarit = defile and t or nil, c = mo.c, x = xTitre, l = l }
		xTitre = xTitre + l
	end
	m.lTitre = xTitre

	m.etiquette = a.style.etiquette
	m.lieu = a.lieu and ("  ·  " .. a.lieu) or ""
	m.lEtiquette = largeurEspacee(m.etiquette .. m.lieu, "KvnAnnonce.Etiquette") + (a.style.direct and S(14) or 0)

	local bords = ev and (EV.texte + EV.droite) or (C.gauche + C.medaille + C.ecart + C.droite)

	if a.style.image and not ev then bords = bords + C.image end
	local texteL = S(R.LargeurMax) - S(bords)
	m.lignes, m.lLigne = rangerLigne(morceaux(a.ligne), texteL)


	m.pastille = a.d.lieu and S(84) or 0

	local contenu = math.max(m.lTitre, m.lLigne, m.lEtiquette + m.pastille + S(16))
	m.l = math.Clamp(contenu + S(bords), S(ev and EV.largeurMin or R.LargeurMin), S(R.LargeurMax))
	m.h = S(ev and (EV.yLigne + EV.bas) or (C.yLigne + C.bas)) + (#m.lignes - 1) * S(C.hLigne)
	return m
end



local function sortieDos(t) t = math.Clamp(t, 0, 1) - 1 return 1 + 2.7 * t * t * t + 1.7 * t * t end
local function sortieCube(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end



local function dansBoite(x, y, l, h, r, dessin)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	draw.RoundedBox(r, x, y, l, h, color_white)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	dessin()
	render.SetStencilEnable(false)
end


local function cap(a)
	local d = a.d
	if not d.lieu then return nil end
	local p = LocalPlayer()
	local vers = Vector(d.x, d.y, d.z) - p:GetPos()
	local metres = vers:Length2D() * 0.01905
	local angle = math.NormalizeAngle(vers:Angle().y - p:EyeAngles().y)
	local texte
	if metres < 15 then texte = "Ici"
	elseif metres < 100 then texte = math.Round(metres / 5) * 5 .. E .. "m"
	elseif metres < 1000 then texte = math.Round(metres / 10) * 10 .. E .. "m"
	else texte = string.format("%.1f", metres / 1000):gsub("%.", ",") .. E .. "km" end
	return texte, angle, metres < 15
end



local function dessinerLignes(m, tx, ly, nom)
	for i, ligne in ipairs(m.lignes) do
		local yy = ly + (i - 1) * S(C.hLigne)
		for _, mo in ipairs(ligne) do
			if mo.touche then
				local kh = S(19)
				local kx, ky = tx + mo.x, yy + S(1)
				draw.RoundedBox(S(5), kx, ky, mo.l - S(2), kh, teinte(OR, 46))
				draw.RoundedBox(S(5), kx, ky + kh - S(2), mo.l - S(2), S(2), teinte(OR, 120))
				surface.SetFont(mo.police)
				local lt, ht = surface.GetTextSize(mo.t)
				surface.SetTextColor(OR.r, OR.g, OR.b, 255)
				surface.SetTextPos(math.Round(kx + (mo.l - S(2)) / 2 - lt / 2), math.Round(ky + kh / 2 - ht / 2))
				surface.DrawText(mo.t)
			else
				surface.SetFont(mo.police)
				local col = mo.c == CRAIE and teinte(CRAIE, 205) or (nom and mo.c == LAGON and nom) or mo.c
				surface.SetTextColor(col.r, col.g, col.b, col.a or 255)
				surface.SetTextPos(math.Round(tx + mo.x), math.Round(yy))
				surface.DrawText(mo.t)
			end
		end
	end
end

local function dessinerCarte(a, x, y, maintenant)
	local m = a.mise
	local st = a.style
	local c = st.couleur
	local w, h = m.l, m.h
	local age = a.vu
	local r = S(C.rayon)


	if st.direct then
		local pouls = 0.5 + 0.5 * math.sin(maintenant * 5)
		draw.RoundedBox(r + S(4), x - S(4), y - S(4), w + S(8), h + S(8), teinte(c, 40 + 70 * pouls))
	end


	for i = 1, 3 do
		local e = S(4) * i
		draw.RoundedBox(r + e, x - e, y - e + S(10), w + 2 * e, h + 2 * e, teinte(CONTOUR, 30 / i))
	end
	draw.RoundedBox(r, x, y + S(5), w, h, OMBRE)
	draw.RoundedBox(r, x, y, w, h, CONTOUR)
	local ix, iy, iw, ih, ir = x + S(C.contour), y + S(C.contour), w - S(2 * C.contour), h - S(2 * C.contour), r - S(C.contour)
	draw.RoundedBox(ir, ix, iy, iw, ih, ENCRE)



	dansBoite(ix, iy, iw, ih, ir, function()

		surface.SetMaterial(DEGRADE)
		surface.SetDrawColor(c.r, c.g, c.b, 16)
		surface.DrawTexturedRect(ix, iy, iw * 0.4, ih)
		if st.reflet and age > 0.35 and age < 1.35 then
			local p = (age - 0.35) / 1.0
			surface.SetMaterial(GRADIENT)
			surface.SetDrawColor(255, 255, 255, 30 * math.sin(p * math.pi))
			surface.DrawTexturedRectRotated(x - S(80) + (w + S(160)) * p, y + h / 2, S(90), h * 2, -20)
		end
	end)


	local md = S(C.medaille)
	local cx, cy = x + S(C.gauche) + md / 2, y + h / 2 - S(2)
	local pop = 0.4 + 0.6 * sortieDos((age - 0.08) / 0.34)
	local dm = md * pop
	if MAT.medaille then
		surface.SetMaterial(MAT.medaille)
		surface.SetDrawColor(c.r, c.g, c.b, 255)
		surface.DrawTexturedRect(cx - dm / 2, cy - dm / 2, dm, dm)
		surface.SetMaterial(MAT.reflet)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(cx - dm / 2, cy - dm / 2, dm, dm)
	else
		draw.RoundedBox(dm / 2, cx - dm / 2, cy - dm / 2, dm, dm, c)
	end


	local ico = (st.iconeMat and st.iconeMat()) or MAT["g_" .. a.icone]
	if ico then
		local gi = S(30) * pop
		surface.SetMaterial(ico)
		surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
		if st.direct then

			surface.DrawTexturedRectRotated(cx, cy, gi, gi, math.sin(maintenant * 18) * 6)
		else
			surface.DrawTexturedRect(cx - gi / 2, cy - gi / 2, gi, gi)
		end
	end

	local tx = x + S(C.gauche + C.medaille + C.ecart)


	local ex = tx
	if st.direct then
		local pouls = 0.5 + 0.5 * math.sin(maintenant * 6)
		local rp = S(4)
		draw.RoundedBox(rp, ex, y + S(C.yEtiquette) + S(4), rp * 2, rp * 2, teinte(c, 120 + 135 * pouls))
		ex = ex + S(14)
	end
	ex = texteEspace(m.etiquette, "KvnAnnonce.Etiquette", ex, y + S(C.yEtiquette), c)
	texteEspace(m.lieu, "KvnAnnonce.Etiquette", ex - S(C.espace), y + S(C.yEtiquette), teinte(CRAIE, 150))


	if a.d.lieu then
		local texte, angle, ici = cap(a)
		if texte then
			surface.SetFont("KvnAnnonce.Puce")
			local lt, ht = surface.GetTextSize(texte)
			local ph = S(22)
			local pw = lt + S(12 + 14 + 6 + 10)
			local px, py = x + w - S(C.droite) - pw + S(8), y + S(C.yEtiquette) - S(3)
			draw.RoundedBox(ph / 2, px, py, pw, ph, teinte(CRAIE, 22))
			if MAT.g_fleche then
				surface.SetMaterial(MAT.g_fleche)
				surface.SetDrawColor(c.r, c.g, c.b, 255)
				surface.DrawTexturedRectRotated(px + S(12) + S(7), py + ph / 2, S(14), S(14), ici and 0 or angle)
			end
			surface.SetTextColor(CRAIE.r, CRAIE.g, CRAIE.b, 220)
			surface.SetTextPos(px + S(12 + 14 + 6), py + ph / 2 - ht / 2)
			surface.DrawText(texte)
		end
	end


	surface.SetFont("KvnAnnonce.Titre")
	local ty = y + S(C.yTitre)
	for _, mo in ipairs(m.titre) do
		local t, px = mo.t, tx + mo.x
		if mo.gabarit and age < 1.0 then
			local v = math.floor((a.d.montant or 0) * sortieCube((age - 0.15) / 0.8) + 0.5)
			t = string.gsub(mo.gabarit, JETON, (string.gsub(A.Argent(v), E, " ")))

			px = px + mo.l - surface.GetTextSize(t)
		end
		surface.SetTextColor(mo.c.r, mo.c.g, mo.c.b, 255)
		surface.SetTextPos(math.Round(px), math.Round(ty))
		surface.DrawText(t)
	end


	dessinerLignes(m, tx, y + S(C.yLigne))


	local bh = math.max(2, math.Round(S(3)))
	local bx, bw, by = x + S(16), w - S(32), y + h - S(9) - bh
	draw.RoundedBox(0, bx, by, bw, bh, PISTE)
	local reste = math.Clamp(1 - a.vu / a.duree, 0, 1)
	draw.RoundedBox(0, bx, by, bw * reste, bh, c)




	local img, proportion
	if st.image then img, proportion = st.image(a) end
	if img then
		local k = sortieDos((age - 0.2) / 0.38)
		local cote = S(96) * (0.4 + 0.6 * k)
		local ix, iy = x + w - S(8) - S(48), y - S(16) + S(48)
		surface.SetMaterial(img)
		surface.SetDrawColor(255, 255, 255, 255 * math.Clamp((age - 0.2) / 0.1, 0, 1))

		surface.DrawTexturedRectRotated(ix, iy, cote * (proportion or 1), cote, -(1 - k) * 14)
	end
end









local NOIR_CHAUD = Color(23, 11, 10)
local BORD_CHAUD = Color(58, 14, 10)
local LISERE = Color(255, 84, 36)
local ETIQUETTE_FEU = Color(255, 178, 63)
local NOM_FEU = Color(255, 180, 138)
local PISTE_FEU = Color(70, 22, 14)
local ROUGE_FEU = Color(238, 43, 30)
local BRAISES = { Color(255, 210, 63), Color(255, 138, 31), Color(255, 241, 194), Color(255, 90, 42) }

local FEU = { { 0, 255, 240, 180 }, { 0.36, 255, 197, 61 }, { 0.62, 255, 122, 31 }, { 1, 238, 43, 30 } }

local GIVRE = { { 0, 255, 255, 255 }, { 0.36, 255, 240, 194 }, { 0.62, 255, 203, 87 }, { 1, 224, 145, 42 } }
local TH_FEU = { degrade = FEU, ombre = Color(74, 12, 5), lisere = LISERE, bord = BORD_CHAUD, fond = NOIR_CHAUD, etiquette = ETIQUETTE_FEU, nom = NOM_FEU, piste = PISTE_FEU, barre = ROUGE_FEU,
	lueur1 = Color(255, 96, 31, 64), lueur2 = Color(255, 70, 30, 22), filet = Color(255, 170, 100, 40), grains = BRAISES }
local TH_NOEL = { degrade = GIVRE, ombre = Color(74, 10, 18), lisere = Color(231, 182, 90), bord = Color(14, 82, 62), fond = Color(5, 44, 35), etiquette = Color(255, 226, 154), nom = Color(255, 203, 120), piste = Color(16, 74, 58), barre = Color(212, 33, 58),
	lueur1 = Color(255, 205, 110, 70), lueur2 = Color(40, 160, 110, 26), filet = Color(255, 226, 154, 60), grains = {} }
local TH = TH_FEU
local function couleurFeu(u)
	local FEU = TH.degrade
	for i = 2, #FEU do
		local b = FEU[i]
		if u <= b[1] then
			local a = FEU[i - 1]
			local k = (u - a[1]) / (b[1] - a[1])
			return a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k, a[4] + (b[4] - a[4]) * k
		end
	end
	local z = FEU[#FEU]
	return z[2], z[3], z[4]
end


local BANDES = 12
local function texteFeu(t, police, x, y)
	surface.SetFont(police)
	local l, h = surface.GetTextSize(t)
	x, y = math.Round(x), math.Round(y)
	surface.SetTextColor(TH.ombre.r, TH.ombre.g, TH.ombre.b, 255)
	surface.SetTextPos(x, y + math.max(1, math.Round(S(2))))
	surface.DrawText(t)

	local haut, bas = y + h * 0.16, y + h * 0.86
	for i = 0, BANDES - 1 do
		local y0 = (i == 0) and y or math.floor(haut + (bas - haut) * i / BANDES)
		local y1 = (i == BANDES - 1) and (y + h) or math.floor(haut + (bas - haut) * (i + 1) / BANDES)
		local r, g, b = couleurFeu((i + 0.5) / BANDES)
		render.SetScissorRect(x - 4, y0, x + l + 4, y1, true)
		surface.SetTextColor(math.floor(r), math.floor(g), math.floor(b), 255)
		surface.SetTextPos(x, y)
		surface.DrawText(t)
	end
	render.SetScissorRect(0, 0, 0, 0, false)
end

local function dessinerEvenement(a, x, y, maintenant)
	local m = a.mise
	local st = a.style
	local w, h = m.l, m.h
	local age = a.vu
	local r = S(C.rayon)
	local caisse = imageWeb(st.caisse)
	local N = st.theme == "noel"
	TH = N and TH_NOEL or TH_FEU
	local flammes = not N and imageWeb(st.caisse .. "_feu")


	for i = 1, 3 do
		local e = S(4) * i
		draw.RoundedBox(r + e, x - e, y - e + S(10), w + 2 * e, h + 2 * e, teinte(CONTOUR, 30 / i))
	end
	draw.RoundedBox(r, x, y + S(5), w, h, OMBRE)



	if flammes then
		local fw, fh = flammes:Width(), flammes:Height()
		local rapport = (fw > 0 and fh > 0) and fh / fw or 0.5
		local monte = sortieCube((age - 0.12) / 0.55)
		local tw = S(160)
		local th = tw * rapport
		local depart, fin = x + w * 0.24, x + w - S(18)
		local n = math.max(2, math.Round((fin - depart) / (tw * 0.62)))

		render.SetScissorRect(math.Round(x + r), 0, math.Round(x + w - r), math.Round(y + r), true)
		surface.SetMaterial(flammes)
		for i = 0, n - 1 do
			local cx = depart + (fin - depart) * (i + 0.5) / n
			local danse = 1 + 0.07 * math.sin(maintenant * (4.6 + (i % 3) * 0.9) + i * 2.1)
			local grand = (i % 2 == 0) and 1 or 0.82
			local hh = th * grand * danse
			local pied = y + S(50) + (1 - monte) * th
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(cx - tw / 2, pied - hh, tw, hh)
		end
		render.SetScissorRect(0, 0, 0, 0, false)
	end


	draw.RoundedBox(r + S(2), x - S(2), y - S(2), w + S(4), h + S(4), teinte(TH.lisere, 170))
	draw.RoundedBox(r, x, y, w, h, TH.bord)
	local ix, iy, iw, ih, ir = x + S(C.contour), y + S(C.contour), w - S(2 * C.contour), h - S(2 * C.contour), r - S(C.contour)
	draw.RoundedBox(ir, ix, iy, iw, ih, TH.fond)
	dansBoite(ix, iy, iw, ih, ir, function()

		surface.SetMaterial(DEGRADE)
		surface.SetDrawColor(TH.lueur1)
		surface.DrawTexturedRect(ix, iy, iw * 0.55, ih)
		surface.SetDrawColor(TH.lueur2)
		surface.DrawTexturedRectRotated(ix + iw - iw * 0.15, iy + ih / 2, iw * 0.3, ih, 180)

		surface.SetDrawColor(TH.filet)
		surface.DrawRect(ix, iy, iw, math.max(1, math.Round(S(1))))
		if age > 0.45 and age < 1.45 then
			local p = (age - 0.45) / 1.0
			surface.SetMaterial(GRADIENT)
			surface.SetDrawColor(255, 220, 180, 34 * math.sin(p * math.pi))
			surface.DrawTexturedRectRotated(x - S(80) + (w + S(160)) * p, y + h / 2, S(90), h * 2, -20)
		end
	end)


	draw.NoTexture()
	for i = 1, N and 0 or 16 do
		local u = (age * (0.28 + (i % 5) * 0.05) + i * 0.137) % 1
		local bx = x + S(EV.image) * 0.5 + (w - S(EV.image) * 0.5) * ((i * 0.618) % 1) + math.sin(age * 2 + i) * S(6)
		local by = y + h - u * (h + S(46))
		local al = math.sin(u * math.pi) * 230 * math.Clamp(age / 0.6, 0, 1)
		local col = TH.grains[i % #TH.grains + 1]
		local tb = (i % 3 == 0) and S(3) or S(2)
		surface.SetDrawColor(col.r, col.g, col.b, math.floor(al))
		surface.DrawRect(math.Round(bx), math.Round(by), math.max(1, math.Round(tb)), math.max(1, math.Round(tb)))
	end


	local zx = x + S(10) + S(EV.image) / 2
	local pop = 0.3 + 0.7 * sortieDos((age - 0.05) / 0.42)
	if caisse then
		local cw, chh = caisse:Width(), caisse:Height()
		local rapport = (cw > 0 and chh > 0) and chh / cw or 0.94
		local lw = S(EV.image) * pop
		local lh = lw * rapport
		local flot = math.sin(maintenant * 2.1) * S(2)
		surface.SetMaterial(caisse)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(math.Round(zx - lw / 2), math.Round(y + h + S(6) - lh + flot), math.Round(lw), math.Round(lh))
	elseif MAT.medaille then
		local dm = S(C.medaille) * pop
		local cy = y + h / 2 - S(2)
		surface.SetMaterial(MAT.medaille)
		surface.SetDrawColor(LISERE.r, LISERE.g, LISERE.b, 255)
		surface.DrawTexturedRect(zx - dm / 2, cy - dm / 2, dm, dm)
		surface.SetMaterial(MAT.reflet)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(zx - dm / 2, cy - dm / 2, dm, dm)
		local ico = MAT["g_" .. a.icone]
		if ico then
			local gi = S(30) * pop
			surface.SetMaterial(ico)
			surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
			surface.DrawTexturedRect(zx - gi / 2, cy - gi / 2, gi, gi)
		end
	end

	local tx = x + S(EV.texte)
	texteEspace(m.etiquette, "KvnAnnonce.Etiquette", tx, y + S(EV.yEtiquette), TH.etiquette)


	local ty = y + S(EV.yTitre)
	for _, mo in ipairs(m.titre) do
		if mo.c == OR then
			texteFeu(mo.t, m.policeTitre, tx + mo.x, ty)
		else
			surface.SetFont(m.policeTitre)
			surface.SetTextColor(CRAIE.r, CRAIE.g, CRAIE.b, 255)
			surface.SetTextPos(math.Round(tx + mo.x), math.Round(ty))
			surface.DrawText(mo.t)
		end
	end

	dessinerLignes(m, tx, y + S(EV.yLigne), TH.nom)


	local bh = math.max(2, math.Round(S(3)))
	local bx, bw, by = tx, w - S(EV.texte + EV.droite), y + h - S(11) - bh
	draw.RoundedBox(0, bx, by, bw, bh, TH.piste)
	local reste = math.Clamp(1 - a.vu / a.duree, 0, 1)
	draw.RoundedBox(0, bx, by, bw * reste, bh, TH.barre)
	surface.SetMaterial(DEGRADE)
	surface.SetDrawColor(255, 210, 63, 255)
	surface.DrawTexturedRect(bx, by, bw * reste, bh)
end












local V = { rayon = 18, tuile = 52, ecart = 15, droite = 20,
	ySource = 14, yTitre = 33, yLigne = 65, cLigne = 19, hLigne = 21, bas = 13,
	ombre = 34, largeurMin = 500, largeurMax = 780, distance = 70 }
V.h1 = V.yLigne + V.cLigne + V.bas
V.gauche = math.floor((V.h1 - V.tuile) / 2)
V.texte = V.gauche + V.tuile + V.ecart
V.hCompacte = V.yTitre + 29 + V.bas
V.tuileCompacte = 45
A.Verre = V


local NEUF_CARTE = { tex = 80, marge = 36, ecran = 18 }
local NEUF_OMBRE = { tex = 112, marge = 52, ecran = 52 }



local VT_TEXTE = Color(244, 247, 243)
local VT_DOUX = Color(180, 190, 189)
local VT_FAIBLE = Color(140, 155, 157)
local VT_OMBRE = Color(4, 16, 20, 150)
local VT_BLANC_HAUT, VT_BLANC_BAS = Color(255, 255, 255), Color(206, 228, 223)
local VT_OR_HAUT, VT_OR_BAS = Color(255, 236, 170), Color(247, 180, 58)
local VT_MENTHE = Color(127, 232, 220)
local TOUCHE_FACE = Color(238, 243, 241)
local TOUCHE_BORD = Color(139, 164, 163)
local TOUCHE_TEXTE = Color(15, 42, 51)
local BLANC = Color(255, 255, 255)


local LIEUX = { BANQUE = "Banque", COMMISSARIAT = "Commissariat", MAIRIE = "Mairie", BIJOUTERIE = "Bijouterie",
	["CONVOI BRINKS"] = "Convoi Brinks", POLICE = "Gendarmerie" }


local function rangee(x0, x1, x2, x3, y0, y1, u, v0, v1)
	local h = y1 - y0
	if h <= 0 then return end
	if x1 > x0 then surface.DrawTexturedRectUV(x0, y0, x1 - x0, h, 0, v0, u, v1) end
	if x2 > x1 then surface.DrawTexturedRectUV(x1, y0, x2 - x1, h, u, v0, 1 - u, v1) end
	if x3 > x2 then surface.DrawTexturedRectUV(x2, y0, x3 - x2, h, 1 - u, v0, 1, v1) end
end


local function neuf(mat, n, x, y, w, h)
	if not mat then return end
	local e = S(n.ecran)
	local u = n.marge / n.tex
	local x0, x1, x2, x3 = math.Round(x), math.Round(x + e), math.Round(x + w - e), math.Round(x + w)
	local y0, y1, y2, y3 = math.Round(y), math.Round(y + e), math.Round(y + h - e), math.Round(y + h)
	if x2 < x1 then x1 = math.Round(x + w / 2) x2 = x1 end
	if y2 < y1 then y1 = math.Round(y + h / 2) y2 = y1 end
	surface.SetMaterial(mat)
	rangee(x0, x1, x2, x3, y0, y1, u, 0, u)
	rangee(x0, x1, x2, x3, y1, y2, u, u, 1 - u)
	rangee(x0, x1, x2, x3, y2, y3, u, 1 - u, 1)
end


local BANDES_V = 7

local function texteDegrade(t, police, x, y, c1, c2, dx, dy)
	surface.SetFont(police)
	local l, h = surface.GetTextSize(t)
	x, y = math.Round(x), math.Round(y)
	dx, dy = dx or 0, dy or 0

	local haut, bas = y + h * 0.23, y + h * 0.85
	for i = 0, BANDES_V - 1 do
		local y0 = (i == 0) and y or math.floor(haut + (bas - haut) * i / BANDES_V)
		local y1 = (i == BANDES_V - 1) and (y + h + 2) or math.floor(haut + (bas - haut) * (i + 1) / BANDES_V)
		local k = (i + 0.5) / BANDES_V
		render.SetScissorRect(x - 4 + dx, y0 + dy, x + l + 4 + dx, y1 + dy, true)
		surface.SetTextColor(c1.r + (c2.r - c1.r) * k, c1.g + (c2.g - c1.g) * k, c1.b + (c2.b - c1.b) * k, 255)
		surface.SetTextPos(x, y)
		surface.DrawText(t)
	end
	render.SetScissorRect(0, 0, 0, 0, false)
end


local function mettreEnPageVerre(a)
	local m = {}

	local compact = (a.ligne or "") == ""
	m.tuile = compact and V.tuileCompacte or V.tuile
	m.h1 = compact and V.hCompacte or V.h1
	m.gauche = math.floor((m.h1 - m.tuile) / 2)
	m.texte = m.gauche + m.tuile + V.ecart
	local largeTexte = S(V.largeurMax) - S(m.texte + V.droite)

	local decouper = a.brut and function(t) return { { t = t, c = CRAIE } } end or morceaux


	local function poser(police)
		m.policeTitre = police
		m.titre = {}
		local xTitre = 0
		surface.SetFont(police)
		for _, mo in ipairs(decouper(a.titre)) do
			local t = string.gsub(mo.t, E, " ")
			local defile = not a.brut and string.find(t, JETON, 1, true) ~= nil
			local final = defile and string.gsub(t, JETON, (string.gsub(A.Argent(a.d.montant), E, " "))) or t
			local l = surface.GetTextSize(final)
			m.titre[#m.titre + 1] = { t = final, gabarit = defile and t or nil, c = mo.c, x = xTitre, l = l }
			xTitre = xTitre + l
		end
		m.lTitre = xTitre
	end
	poser("KvnAnnonce.V.Titre")
	if m.lTitre > largeTexte then poser("KvnAnnonce.Titre") end


	m.source = a.style.source or a.style.etiquette
	surface.SetFont("KvnAnnonce.V.Source")
	m.lSource = surface.GetTextSize(m.source) + (a.style.direct and S(15) or 0)
	m.lieu = a.lieu and ("  ·  " .. (LIEUX[a.lieu] or a.lieu)) or nil
	surface.SetFont("KvnAnnonce.V.Lieu")
	m.lLieu = m.lieu and surface.GetTextSize(m.lieu) or 0

	local liste = compact and {} or decouper(a.ligne)
	m.lignes, m.lLigne = rangerLigne(liste, largeTexte, POLICES_VERRE)

	local n = #m.lignes
	if n >= 2 then
		local total = 0
		for _, l in ipairs(m.lignes) do total = total + l[#l].x + l[#l].l end
		for f = 1.0, 1.4, 0.05 do
			local lignes, large = rangerLigne(liste, math.min(largeTexte, total / n * f), POLICES_VERRE)
			if #lignes == n then m.lignes, m.lLigne = lignes, large break end
		end
	end
	m.distance = a.d.lieu and S(V.distance) or 0

	local contenu = math.max(m.lTitre, m.lLigne, m.lSource + m.lLieu + m.distance + S(12))
	m.l = math.Round(math.Clamp(contenu + S(m.texte + V.droite), S(a.largeurMin or V.largeurMin), S(V.largeurMax)))
	m.h = math.Round(S(m.h1) + math.max(0, #m.lignes - 1) * S(V.hLigne))
	return m
end


local function dessinerLignesVerre(m, tx, ly)
	for i, ligne in ipairs(m.lignes) do
		local yy = ly + (i - 1) * S(V.hLigne)
		for _, mo in ipairs(ligne) do
			if mo.touche then
				local kh = S(20)
				local kx, ky = math.Round(tx + mo.x + (mo.avant or 0)), math.Round(yy + S(V.cLigne) / 2 - kh / 2)
				local kw = math.Round(mo.l - (mo.avant or 0) - S(POLICES_VERRE.apres))

				draw.RoundedBox(S(5), kx, ky, kw, kh, TOUCHE_BORD)
				draw.RoundedBox(S(5), kx, ky, kw, kh - S(2), TOUCHE_FACE)
				surface.SetFont(mo.police)
				local lt, ht = surface.GetTextSize(mo.t)
				surface.SetTextColor(TOUCHE_TEXTE.r, TOUCHE_TEXTE.g, TOUCHE_TEXTE.b, 255)
				surface.SetTextPos(math.Round(kx + kw / 2 - lt / 2), math.Round(ky + (kh - S(2)) / 2 - ht / 2))
				surface.DrawText(mo.t)
			else
				local col = (mo.c == CRAIE and VT_DOUX) or (mo.c == LAGON and VT_MENTHE) or mo.c
				surface.SetFont(mo.police)
				surface.SetTextColor(col.r, col.g, col.b, 255)
				surface.SetTextPos(math.Round(tx + mo.x), math.Round(yy))
				surface.DrawText(mo.t)
			end
		end
	end
end

local function sortieQuint(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t * t * t end
local OUVERTURE, FERMETURE = 0.55, 0.4


function A.OuvertureVerre(a)
	local ouvre = sortieQuint((a.vu - 0.08) / OUVERTURE)
	local ferme = math.Clamp((a.duree - a.vu - 0.12) / FERMETURE, 0, 1)
	ferme = 1 - (1 - ferme) * (1 - ferme) * (1 - ferme)
	return math.min(ouvre, ferme)
end

local function dessinerVerre(a, x, y, maintenant)
	local m, st = a.mise, a.style
	local c = st.couleur
	local w, h = m.l, m.h
	local age = a.vu

	local base = A.AlphaBase or 1


	local k = A.OuvertureVerre(a)
	local h1 = S(m.h1)
	local cw = math.Round(h1 + (w - h1) * k)
	local cx = math.Round(x + (w - cw) / 2)
	local r = S(V.rayon)


	surface.SetDrawColor(255, 255, 255, 190)
	neuf(MAT.v_ombre, NEUF_OMBRE, cx - S(V.ombre), y - S(V.ombre) + S(8), cw + 2 * S(V.ombre), h + 2 * S(V.ombre))

	surface.SetDrawColor(255, 255, 255, 255)
	neuf(MAT.v_carte, NEUF_CARTE, cx, y, cw, h)

	local tcx, tcy = cx + S(m.gauche) + S(m.tuile) / 2, y + h / 2
	local contenu = math.Clamp((k - 0.35) / 0.5, 0, 1)

	dansBoite(cx, y, cw, h, r, function()




		if MAT.v_filet then
			surface.SetMaterial(MAT.v_filet)
			surface.SetDrawColor(225, 255, 248, 70)
			surface.DrawTexturedRect(cx + r, y + math.max(1, math.Round(S(1))), cw - 2 * r, math.max(1, math.Round(S(1))))
		end


		if not a.fixe or a.progression then

			local fh = math.max(2, math.Round(S(a.progression and 3 or 2)))
			local reste = a.progression or math.Clamp(1 - a.vu / a.duree, 0, 1)
			local fx, fw = cx + r, cw - 2 * r
			if fw > 0 then
				surface.SetDrawColor(255, 255, 255, 10)
				surface.DrawRect(fx, y + h - fh - 1, fw, fh)
				surface.SetDrawColor(c.r, c.g, c.b, 235)
				surface.DrawRect(fx, y + h - fh - 1, math.Round(fw * reste), fh)
			end
		end


		surface.SetAlphaMultiplier(base * contenu)
		local tx = cx + S(m.texte) - math.Round((1 - contenu) * S(10))


		local sx, sy = tx, y + S(V.ySource)
		if st.direct then
			local pouls = 0.5 + 0.5 * math.sin(maintenant * 6)
			draw.RoundedBox(S(4), sx, sy + S(5), S(8), S(8), teinte(c, 130 + 125 * pouls))
			sx = sx + S(15)
		end
		local tc = st.teinte or c
		surface.SetFont("KvnAnnonce.V.Source")
		surface.SetTextColor(tc.r, tc.g, tc.b, 255)
		surface.SetTextPos(math.Round(sx), math.Round(sy))
		surface.DrawText(m.source)
		if m.lieu then
			surface.SetFont("KvnAnnonce.V.Lieu")
			surface.SetTextColor(VT_FAIBLE.r, VT_FAIBLE.g, VT_FAIBLE.b, 255)
			surface.DrawText(m.lieu)
		end


		if a.d.lieu then
			local texte, angle, ici = cap(a)
			if texte then
				surface.SetFont("KvnAnnonce.V.Distance")
				local lt, ht = surface.GetTextSize(texte)
				local dx = cx + w - S(V.droite) - lt
				local dy = sy + S(1)
				surface.SetTextColor(VT_DOUX.r, VT_DOUX.g, VT_DOUX.b, 255)
				surface.SetTextPos(math.Round(dx), math.Round(dy))
				surface.DrawText(texte)
				if MAT.g_fleche then
					surface.SetMaterial(MAT.g_fleche)
					surface.SetDrawColor(tc.r, tc.g, tc.b, 255)
					surface.DrawTexturedRectRotated(dx - S(11), dy + ht / 2, S(13), S(13), ici and 0 or angle)
				end
			end
		end


		local ty = y + S(V.yTitre)
		surface.SetFont(m.policeTitre)
		for _, mo in ipairs(m.titre) do
			local t, px = mo.t, tx + mo.x
			if mo.gabarit and age < 1.1 then
				local v = math.floor((a.d.montant or 0) * sortieCube((age - 0.25) / 0.8) + 0.5)
				t = string.gsub(mo.gabarit, JETON, (string.gsub(A.Argent(v), E, " ")))
				surface.SetFont(m.policeTitre)
				px = px + mo.l - surface.GetTextSize(t)
			end
			surface.SetFont(m.policeTitre)
			surface.SetTextColor(VT_OMBRE.r, VT_OMBRE.g, VT_OMBRE.b, VT_OMBRE.a)
			surface.SetTextPos(math.Round(px), math.Round(ty + S(2)))
			surface.DrawText(t)
			if mo.c == OR then
				texteDegrade(t, m.policeTitre, px, ty, VT_OR_HAUT, VT_OR_BAS)


				if st.reflet and age > 0.95 and age < 1.75 then
					local p = (age - 0.95) / 0.8
					surface.SetFont(m.policeTitre)
					local lt, ht = surface.GetTextSize(t)
					local bx = px - S(30) + (lt + S(60)) * p
					render.SetScissorRect(math.Round(bx), math.Round(ty), math.Round(bx + S(16)), math.Round(ty + ht), true)
					surface.SetTextColor(255, 252, 236, 235 * math.sin(p * math.pi))
					surface.SetTextPos(math.Round(px), math.Round(ty))
					surface.DrawText(t)
					render.SetScissorRect(0, 0, 0, 0, false)
				end
			else
				texteDegrade(t, m.policeTitre, px, ty, VT_BLANC_HAUT, VT_BLANC_BAS)
			end
		end

		dessinerLignesVerre(m, tx, y + S(V.yLigne))
		surface.SetAlphaMultiplier(base)

	end)


	local pop = 0.6 + 0.4 * sortieDos((age - 0.02) / 0.42)
	local ts = S(m.tuile) * pop
	if MAT.v_lueur then
		surface.SetMaterial(MAT.v_lueur)
		surface.SetDrawColor(c.r, c.g, c.b, 60)
		surface.DrawTexturedRect(tcx - ts * 0.85, tcy - ts * 0.62 + S(7), ts * 1.7, ts * 1.4)
	end
	if MAT.v_tuile then
		surface.SetMaterial(MAT.v_tuile)
		surface.SetDrawColor(c.r, c.g, c.b, 255)
		surface.DrawTexturedRect(tcx - ts / 2, tcy - ts / 2, ts, ts)
		surface.SetMaterial(MAT.v_lustre)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(tcx - ts / 2, tcy - ts / 2, ts, ts)
	end

	local ico = (st.iconeMat and st.iconeMat()) or (a.icone and MAT["g_" .. a.icone])
	local gc = st.glypheEncre and ENCRE or BLANC
	if a.dessinIcone then

		local gi = math.Round(ts * 0.56)
		pcall(a.dessinIcone, tcx, tcy, gi, gc)
	elseif ico then
		local gi = S(28) * pop * m.tuile / V.tuile
		surface.SetMaterial(ico)
		surface.SetDrawColor(gc.r, gc.g, gc.b, 255)
		if st.direct then
			surface.DrawTexturedRectRotated(tcx, tcy, gi, gi, math.sin(maintenant * 18) * 6)
		else
			surface.DrawTexturedRect(tcx - gi / 2, tcy - gi / 2, gi, gi)
		end
	end
end


local function dessiner(a, x, y, maintenant)


	if a.style.dessin then return a.style.dessin(a, x, y, maintenant) end
	if a.style.caisse then return dessinerEvenement(a, x, y, maintenant) end
	return dessinerVerre(a, x, y, maintenant)
end

local function mettreEnPageCarte(a)


	if a.style.mise then return a.style.mise(a) end
	if a.style.caisse then return mettreEnPage(a) end
	return mettreEnPageVerre(a)
end









function A.Phrase(t)
	t = tostring(t or "")
	local corps = string.lower(string.sub(t, 2))
	corps = string.gsub(corps, "\195([\128-\158])", function(c) return "\195" .. string.char(string.byte(c) + 32) end)
	return string.sub(t, 1, 1) .. corps
end


local teintesVerre = {}
function A.TeinteVerre(c)
	local t = teintesVerre[c]
	if not t then
		t = Color(math.Round(c.r + (255 - c.r) * 0.35), math.Round(c.g + (255 - c.g) * 0.35), math.Round(c.b + (255 - c.b) * 0.35))
		teintesVerre[c] = t
	end
	return t
end

local function claire(c) return (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) > 170 end






function A.CarteVerre(spec, vu, duree, yHaut, alpha)
	local a = spec.annonce
	local titre, ligne = tostring(spec.titre or ""), spec.ligne and tostring(spec.ligne) or ""
	if spec.brut then
		titre, ligne = string.gsub(titre, "%c", " "), string.gsub(ligne, "%c", " ")
	end
	if not a or a.titreSource ~= titre or a.ligneSource ~= ligne then
		local avant = a and a.mise
		a = {
			style = { couleur = spec.couleur, teinte = spec.teinte or A.TeinteVerre(spec.couleur), source = spec.source,
				direct = spec.direct, glypheEncre = (spec.glypheEncre == nil) and claire(spec.couleur) or spec.glypheEncre },
			titre = titre, ligne = ligne, titreSource = titre, ligneSource = ligne, lieu = spec.lieu, icone = spec.icone,
			dessinIcone = spec.dessinIcone, brut = spec.brut, fixe = spec.fixe, d = {}, largeurMin = spec.largeurMin,
		}
		a.mise = mettreEnPageVerre(a)

		if avant and avant.h == a.mise.h then a.mise.l = math.max(a.mise.l, avant.l) end
		spec.annonce = a
	end
	a.vu, a.duree = vu, duree or math.huge
	a.progression = spec.progression and math.Clamp(spec.progression, 0, 1) or nil
	local m = a.mise
	local x = math.Round(ScrW() / 2 - m.l / 2)
	local y = math.Round(yHaut - (1 - sortieCube(vu / 0.4)) * S(14))
	local fin = duree and math.Clamp((duree - vu) / 0.14, 0, 1) or 1
	A.AlphaBase = math.Clamp(vu / 0.12, 0, 1) * fin * (alpha or 1)
	surface.SetAlphaMultiplier(A.AlphaBase)
	local ok, err = pcall(dessinerVerre, a, x, y, RealTime())
	A.AlphaBase = 1
	surface.SetAlphaMultiplier(1)
	render.SetStencilEnable(false)
	render.SetScissorRect(0, 0, 0, 0, false)
	if not ok then ErrorNoHalt("[KAVEN] carte en verre : " .. tostring(err) .. "\n") end
	return x, y, m.l, m.h
end





local NEUF_PILULE = { tex = 76, marge = 34, ecran = 17 }




function A.VerreFond(x, y, w, h, pilule, fil, fc)
	x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
	local r = pilule and math.floor(h / 2) or S(V.rayon)
	surface.SetDrawColor(255, 255, 255, pilule and 140 or 190)
	neuf(MAT.v_ombre, NEUF_OMBRE, x - S(V.ombre), y - S(V.ombre) + S(pilule and 5 or 8), w + 2 * S(V.ombre), h + 2 * S(V.ombre))
	surface.SetDrawColor(255, 255, 255, 255)
	if pilule and MAT.v_pilule then neuf(MAT.v_pilule, NEUF_PILULE, x, y, w, h) else neuf(MAT.v_carte, NEUF_CARTE, x, y, w, h) end

	if MAT.v_filet then
		surface.SetMaterial(MAT.v_filet)
		surface.SetDrawColor(225, 255, 248, 70)
		surface.DrawTexturedRect(x + r, y + math.max(1, math.Round(S(1))), w - 2 * r, math.max(1, math.Round(S(1))))
	end
	if fil and w > 2 * r then
		local fh = math.max(2, math.Round(S(2)))
		surface.SetDrawColor(255, 255, 255, 10)
		surface.DrawRect(x + r, y + h - fh - 1, w - 2 * r, fh)
		surface.SetDrawColor(fc.r, fc.g, fc.b, 235)
		surface.DrawRect(x + r, y + h - fh - 1, math.Round((w - 2 * r) * math.Clamp(fil, 0, 1)), fh)
	end
end


function A.VerreTouche(x, y, texte, kh, police)
	police = police or "KvnAnnonce.V.Touche"
	kh = kh or S(20)
	surface.SetFont(police)
	local lt, ht = surface.GetTextSize(texte)
	local kw = math.max(kh + S(4), lt + S(14))
	x, y = math.Round(x), math.Round(y)
	draw.RoundedBox(S(5), x, y, kw, kh, TOUCHE_BORD)
	draw.RoundedBox(S(5), x, y, kw, kh - S(2), TOUCHE_FACE)
	surface.SetTextColor(TOUCHE_TEXTE.r, TOUCHE_TEXTE.g, TOUCHE_TEXTE.b, 255)
	surface.SetTextPos(math.Round(x + kw / 2 - lt / 2), math.Round(y + (kh - S(2)) / 2 - ht / 2))
	surface.DrawText(texte)
	return kw
end


function A.VerreTuile(cx, cy, taille, c, glyphe, encre)
	if MAT.v_lueur then
		surface.SetMaterial(MAT.v_lueur)
		surface.SetDrawColor(c.r, c.g, c.b, 60)
		surface.DrawTexturedRect(cx - taille * 0.85, cy - taille * 0.62 + S(6), taille * 1.7, taille * 1.4)
	end
	if MAT.v_tuile then
		surface.SetMaterial(MAT.v_tuile)
		surface.SetDrawColor(c.r, c.g, c.b, 255)
		surface.DrawTexturedRect(cx - taille / 2, cy - taille / 2, taille, taille)
		surface.SetMaterial(MAT.v_lustre)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(cx - taille / 2, cy - taille / 2, taille, taille)
	end
	local ico = glyphe and MAT["g_" .. glyphe]
	if ico then
		local gi = taille * 28 / 52
		local gc = encre and ENCRE or BLANC
		surface.SetMaterial(ico)
		surface.SetDrawColor(gc.r, gc.g, gc.b, 255)
		surface.DrawTexturedRect(cx - gi / 2, cy - gi / 2, gi, gi)
	end
end


function A.VerreGlyphe(glyphe, x, y, taille, c)
	local ico = MAT["g_" .. glyphe]
	if not ico then return end
	surface.SetMaterial(ico)
	surface.SetDrawColor(c.r, c.g, c.b, c.a or 255)
	surface.DrawTexturedRect(x, y, taille, taille)
end


A.VerreTexteDegrade = texteDegrade
A.VerreCouleurs = { texte = VT_TEXTE, doux = VT_DOUX, faible = VT_FAIBLE, ombre = VT_OMBRE, blancHaut = VT_BLANC_HAUT,
	blancBas = VT_BLANC_BAS, orHaut = VT_OR_HAUT, orBas = VT_OR_BAS, menthe = VT_MENTHE }


A.MettreEnPage = mettreEnPageCarte
A.Dessiner = dessiner
A.DessinerVerre = dessinerVerre
A.MettreEnPageVerre = mettreEnPageVerre





local function basDesBandeaux(ply)

	local V = KAVEN.Ville
	if V and V.Bas and V.BasT and RealTime() - V.BasT < 0.25 then
		return V.Bas > math.floor(ScrH() * 0.08) and V.Bas or nil
	end
	local y = math.floor(ScrH() * 0.08)
	local pris = false
	if ply:getDarkRPVar("wanted") then
		local motif = ply:getDarkRPVar("wantedReason")
		y = y + ((motif and motif ~= "") and 64 or 40) + 8
		pris = true
	end
	if GetGlobalBool("DarkRP_LockDown") then y = y + 72 pris = true end
	local V = KAVEN.Ville
	if V and V.Annonce and V.AnnonceFin and RealTime() < V.AnnonceFin then y = y + 72 pris = true end
	return pris and y or nil
end



A.File = A.File or {}
A.MairieJusqua = A.MairieJusqua or 0


local function voieLibre(p)
	if not cvActif:GetBool() then return false end
	local G = KAVEN.Guide
	if G and G.VoieLibre then
		if not G.VoieLibre() then return false end
	elseif not p:Alive() or gui.IsGameUIVisible() or vgui.CursorVisible() then
		return false
	end
	if p:getDarkRPVar("Arrested") then return false end
	if RealTime() < A.MairieJusqua then return false end


	local Tg = KAVEN.Tirages
	if Tg and Tg.Etat and Tg.Etat.show then return false end
	local El = KvnMairie and KvnMairie.Election
	if El and (El.phase == "vote" or El.resultat) then return false end
	local drawhud = GetConVar("cl_drawhud")
	if drawhud and not drawhud:GetBool() then return false end
	return true
end

local function compterMots(t)
	local n = 0
	for _ in string.gmatch(t, "%S+") do n = n + 1 end
	return n
end


function A.Construire(d)
	local def = A.Catalogue and A.Catalogue[d.id]
	if not def then return nil end
	local style = A.Styles[def.style] or A.Styles.tuyau
	local role = A.Role()
	local titre = isfunction(def.titre) and def.titre(d) or def.titre
	local ligne = pourMoi(def.pour or {}, role)

	if isfunction(ligne) then ligne = ligne(d) or "" end
	local a = {
		id = d.id, d = d, style = style, icone = def.icone, lieu = def.lieu,
		titre = remplir(titre, d, true),
		ligne = remplir(ligne, d),
		chat = remplir(titre, d) .. ". " .. remplir(ligne, d),
		recu = RealTime(), vu = 0,
		flash = style.direct or style.flash or def.style == "perdu" or def.style == "sauve",
	}
	a.duree = math.Clamp(R.DureeBase + compterMots(brut(a.titre .. " " .. a.ligne)) * R.DureeParMot, R.DureeMin, R.DureeMax)

	if style.duree then a.duree = isfunction(style.duree) and style.duree(a) or style.duree end
	return a
end

function A.Ajouter(d)
	local a = A.Construire(d)
	if not a then return end

	for i = #A.File, 1, -1 do
		if A.File[i].id == a.id then table.remove(A.File, i) end
	end

	if a.flash then
		local i = 1
		while A.File[i] and A.File[i].flash do i = i + 1 end
		table.insert(A.File, i, a)
	else
		A.File[#A.File + 1] = a
	end
	while #A.File > R.FileMax do table.remove(A.File) end
end




local function auSalon()
	local T, p = KAVEN.Terminal, LocalPlayer()
	return T and T.EstAFK and IsValid(p) and T.EstAFK(p) or false
end

N.Recevoir("kvn.annonce", function(d)
	if not cvActif:GetBool() then return end
	if auSalon() then return end
	d.lieu = d.lieu == true
	A.Ajouter(d)
end)

local function jouerSon(a)
	local son = a.style.son
	if son and not file.Exists("sound/" .. son, "GAME") then son = a.style.sonRepli end
	if not son then return end
	local p = LocalPlayer()
	if IsValid(p) then p:EmitSound(son, 0, 100, 0.5, CHAN_AUTO) end
end



local derniere = RealTime()
hook.Add("HUDPaint", "kaven_annonces", function()
	local maintenant = RealTime()
	local dt = math.Clamp(maintenant - derniere, 0, 0.1)
	derniere = maintenant
	local p = LocalPlayer()
	if not IsValid(p) then return end
	if auSalon() then
		if A.Courante or #A.File > 0 then A.Courante = nil A.File = {} end
		return
	end

	local libre = voieLibre(p)
	local a = A.Courante

	if not a then
		if #A.File == 0 or not libre then return end

		while #A.File > 0 do
			local suivante = table.remove(A.File, 1)
			if maintenant - suivante.recu < (suivante.flash and R.AttenteFlash or R.Attente) then
				a = suivante
				break
			end
		end
		if not a then return end
		A.Courante = a
		jouerSon(a)

	end


	if not libre then return end
	a.vu = a.vu + dt
	if a.vu >= a.duree then
		A.Courante = nil
		return
	end

	a.mise = a.mise or mettreEnPageCarte(a)
	local m = a.mise
	local verre = not a.style.caisse
	local entree = verre and sortieCube(a.vu / 0.4) or sortieDos(a.vu / 0.45)

	local sortie = math.Clamp((a.duree - a.vu) / (verre and 0.14 or 0.35), 0, 1)
	local haut = basDesBandeaux(p) or S(R.Haut)
	local x = math.Round(ScrW() / 2 - m.l / 2)



	local Z = KAVEN.Zones
	if Z and Z.Sous then
		haut = Z.Sous("annonce_ville", x, haut, m.l, m.h, Z.RANG.annonce, S(8))
		Z.Poser("annonce_ville", x, haut, m.l, m.h, Z.RANG.annonce)
	end

	a.haut = a.haut and (a.haut + (haut - a.haut) * (1 - math.exp(-dt * 12))) or haut
	haut = a.haut

	local y = verre and math.Round(haut - (1 - entree) * S(14))
		or math.Round(haut - (1 - entree) * (m.h + S(40)) - (1 - sortie) * S(18))

	A.AlphaBase = math.Clamp(a.vu / 0.12, 0, 1) * sortie
	surface.SetAlphaMultiplier(A.AlphaBase)
	local ok, err = pcall(dessiner, a, x, y, maintenant)
	A.AlphaBase = 1
	surface.SetAlphaMultiplier(1)
	render.SetStencilEnable(false)
	render.SetScissorRect(0, 0, 0, 0, false)
	if not ok then
		ErrorNoHalt("[KAVEN] annonces : " .. tostring(err) .. "\n")
		A.Courante = nil
	end
end)







local function brancherMairie()
	local Rm, OP = KvnMairie and KvnMairie.Recevoir, KvnMairie and KvnMairie.OP
	if not (Rm and OP and OP.ANNONCE) then return false end
	local f = Rm[OP.ANNONCE]
	if not isfunction(f) then return false end
	if f == A.EnveloppeMairie then return true end
	A.OrigineMairie = f
	A.EnveloppeMairie = function(...)
		local r = A.OrigineMairie(...)
		A.MairieJusqua = math.max(A.MairieJusqua, RealTime()) + R.DureeMairie
		return r
	end
	Rm[OP.ANNONCE] = A.EnveloppeMairie
	return true
end






local function brancherUrssaf()
	local N = KvnUrssaf and KvnUrssaf.Annonces
	if not (N and isfunction(N.Ajouter)) then return false end
	if N.Ajouter == A.EnveloppeUrssaf then return true end
	A.OrigineUrssaf = N.Ajouter
	A.EnveloppeUrssaf = function(genre, ...)
		local r = A.OrigineUrssaf(genre, ...)
		local duree = (genre == "service" and 7 or 8) + 0.6
		A.MairieJusqua = math.max(A.MairieJusqua, RealTime()) + duree
		return r
	end
	N.Ajouter = A.EnveloppeUrssaf
	return true
end

hook.Add("InitPostEntity", "kaven_annonces_mairie", function()
	local mairie, urssaf = brancherMairie(), brancherUrssaf()
	if mairie and urssaf then return end

	timer.Create("kaven_annonces_mairie", 2, 15, function()
		local m, u = brancherMairie(), brancherUrssaf()
		if m and u then timer.Remove("kaven_annonces_mairie") end
	end)
end)



local EXEMPLES = {
	banque = { montant = 400000, duree = 90, lieu = true, x = -6400, y = 5200, z = 0 },
	depots = { montant = 40000, nombre = 4, duree = 60, lieu = true, x = -6400, y = 5200, z = 0 },
	armurerie = { nombre = 3, duree = 60, lieu = true, x = -3000, y = 2000, z = 0 },
	mairie = { montant = 200000, duree = 90, lieu = true, x = -7000, y = 3500, z = 0 },
	bijouterie = (KAVEN.BijouMer and KAVEN.BijouMer.Carte()) and { montant = 96000, lieu = true, x = 11778, y = -7030, z = 72 } or { montant = 96000, lieu = true, x = -3991, y = 6150, z = 8 },
	brinks = { montant = 75000, duree = 15 },
	police = { nombre = 1 },
	maire = {},
	banque_direct = { duree = 90, lieu = true, x = -6400, y = 5200, z = 0 },
	banque_perdu = { montant = 400000, duree = 10 },
	banque_sauve = { montant = 400000, duree = 10 },
	armurerie_perdu = { nombre = 3, duree = 10 },
	armurerie_sauve = { duree = 10 },
}
local ORDRE = { "banque", "mairie", "armurerie", "bijouterie", "brinks", "depots", "police", "maire",
	"banque_direct", "banque_perdu", "banque_sauve", "armurerie_perdu", "armurerie_sauve" }

concommand.Add("kvn_annonces_demo", function(_, _, args)
	local quoi = args[1]
	local liste = quoi and { quoi } or ORDRE
	A.File, A.Courante = {}, nil
	for _, id in ipairs(liste) do
		local d = table.Copy(EXEMPLES[id] or {})
		d.id = id


		local V3 = KAVEN.V3
		local casier = (id == "armurerie" or id == "armurerie_perdu") and V3 and V3.Actif()
			and V3.Vec(V3.D("commissariat.objets.armurerie.pos"))
		if casier and d.lieu then d.x, d.y, d.z = casier.x, casier.y, casier.z end
		d.montant, d.nombre, d.duree = d.montant or 0, d.nombre or 0, d.duree or 0
		local a = A.Construire(d)
		if a then
			a.recu = RealTime() + 600
			A.File[#A.File + 1] = a
		end
	end
end)

