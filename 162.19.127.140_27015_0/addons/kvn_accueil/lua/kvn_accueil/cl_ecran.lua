-- oink.industries
-- lua source: addons/kvn_accueil/lua/kvn_accueil/cl_ecran.lua













local C = KvnAccueil.C
local O = KvnAccueil.Opti
local F = KvnAccueil.Fond
local E = {}
KvnAccueil.Ecran = E

local DUREE = C.Duree
local TRAVAIL_A, TRAVAIL_B = 0.8, DUREE - 1.6
local BUDGET = 0.005
local BUDGET_APRES = 0.0015



local ENCRE = Color(15, 42, 51)
local ENCRE_PROFOND = Color(10, 31, 38)
local CONTOUR = Color(6, 24, 30)
local CRAIE = Color(244, 247, 243)
local SARCELLE = Color(34, 201, 190)
local LAGON = Color(127, 232, 220)
local OR = Color(255, 209, 102)

local tmp = Color(0, 0, 0)
local function A(c, a) tmp.r, tmp.g, tmp.b, tmp.a = c.r, c.g, c.b, a return tmp end

local s = 1
local function S(v) return v * s end
local function R(v) return math.Round(v * s) end

local POLICES = {
	{ "KvnAccueil.Titre44", "Kaven Titre", 44, 1.145 },
	{ "KvnAccueil.Fort28", "Kaven Texte Fort", 28, 1.251 },
	{ "KvnAccueil.Moyen22", "Kaven Texte Moyen", 22, 1.251 },
	{ "KvnAccueil.Moyen20", "Kaven Texte Moyen", 20, 1.251 },
}
local function polices()
	s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
end
polices()
hook.Add("OnScreenSizeChanged", "KvnAccueil_Polices", function() polices() end)



local MAT_TITRE, MAT_VIGNETTE
local function images()
	if MAT_TITRE ~= nil then return end
	MAT_TITRE = false
	file.CreateDir("kvn_accueil")
	local T = KVN_ACCUEIL_TITRE
	if T and T.morceaux then
		local octets = util.Base64Decode(table.concat(T.morceaux))
		if octets then
			if file.Size("kvn_accueil/titre.png", "DATA") ~= #octets then file.Write("kvn_accueil/titre.png", octets) end
			MAT_TITRE = Material("data/kvn_accueil/titre.png", "smooth mips")
		end
	end
	if KVN_ACCUEIL_VIGNETTE then
		local octets = util.Base64Decode(KVN_ACCUEIL_VIGNETTE)
		if octets then
			if file.Size("kvn_accueil/vignette.png", "DATA") ~= #octets then file.Write("kvn_accueil/vignette.png", octets) end
			MAT_VIGNETTE = Material("data/kvn_accueil/vignette.png", "smooth")
		end
	end
end
local BAS = Material("gui/gradient_up")



local function texte(t, police, x, y, c, align)
	surface.SetFont(police)
	local l = surface.GetTextSize(t)
	if align == 1 then x = x - l / 2 elseif align == 2 then x = x - l end
	surface.SetTextColor(c.r, c.g, c.b, c.a or 255)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(t)
	return l
end

local function largeur(t, police)
	surface.SetFont(police)
	return (surface.GetTextSize(t))
end


local COURONNE = {}
for i = 0, 15 do local a = i / 16 * math.pi * 2 COURONNE[#COURONNE + 1] = { math.cos(a), math.sin(a) } end
local function texteContour(t, police, x, y, c, contour, e, align)
	surface.SetFont(police)
	local l = surface.GetTextSize(t)
	if align == 1 then x = x - l / 2 elseif align == 2 then x = x - l end
	surface.SetTextColor(contour.r, contour.g, contour.b, contour.a or 255)
	for _, d in ipairs(COURONNE) do
		surface.SetTextPos(math.Round(x + d[1] * e), math.Round(y + d[2] * e))
		surface.DrawText(t)
	end
	surface.SetTextColor(c.r, c.g, c.b, c.a or 255)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(t)
	return l
end

local cacheLettres = {}
local function lettres(t)
	local l = cacheLettres[t]
	if not l then
		l = {}
		for ch in string.gmatch(t, "[%z\1-\127\194-\244][\128-\191]*") do l[#l + 1] = ch end
		cacheLettres[t] = l
	end
	return l
end

local cacheCoupe = {}
local function couper(t, police, max)
	local cle = t .. "|" .. police .. "|" .. math.floor(max)
	local r = cacheCoupe[cle]
	if r then return r end
	surface.SetFont(police)
	r = "…"
	if surface.GetTextSize(t) <= max then
		r = t
	else
		local l = lettres(t)
		for n = #l - 1, 1, -1 do
			local c = table.concat(l, "", 1, n) .. "…"
			if surface.GetTextSize(c) <= max then r = c break end
		end
	end
	cacheCoupe[cle] = r
	return r
end

local function lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end



local actif = false
local debut = 0
local tZoom, dernierZoom = 0, 0

local angleGarde
local etapes = {}
local courante = 0
local etat = {}
local resteAPrecharger = {}
local pourcentFige = 0

local function t() return RealTime() - debut end
local function zoom() return F.Zoom(tZoom / DUREE) end



local function preparerEtapes()
	etapes = {}
	local off = O.Desactive()


	local sansMC = O.MulticoeurDuMode and O.MulticoeurDuMode() == false
	for _, e in ipairs(O.Etapes) do
		if not (off and e.reglage) and not (sansMC and e.multicoeur) and not e.mesure then etapes[#etapes + 1] = e end
	end

	local somme = 0
	for _, e in ipairs(etapes) do somme = somme + (e.duree or 1) end
	local k = (TRAVAIL_B - TRAVAIL_A) / math.max(somme, 0.001)
	local x = TRAVAIL_A
	for _, e in ipairs(etapes) do
		e.poids = (e.duree or 1) * k
		e.prevueFin = x + e.poids
		x = e.prevueFin
	end
end

E.Stats = {}
local function finirEtape()
	local e = etapes[courante]
	if etat.avant then etat.libere = math.max(0, (etat.avant - collectgarbage("count")) / 1024) end
	if e then E.Stats[#E.Stats + 1] = { id = e.id, fait = etat.fait, total = etat.file and #etat.file or 0, fin = t(), libere = etat.libere } end
	if e and e.liste and etat.file then
		for i = etat.fait + 1, #etat.file do resteAPrecharger[#resteAPrecharger + 1] = etat.file[i] end
	end
	etat.fini = true
end

local function commencerEtape(i, maintenant)
	courante = i
	etat = { debut = maintenant, fait = 0, fini = false }
	local e = etapes[i]
	if not e then return end
	if e.debut then
		local ok, err = pcall(e.debut, etat)
		if not ok then ErrorNoHalt("[kvn_accueil] étape " .. e.id .. " : " .. tostring(err) .. "\n") end
	end
	if e.liste then
		local ok, l = pcall(e.liste)
		etat.file = ok and l or {}
	end
end


local function etapesFinies()
	return courante >= #etapes and etat.fini == true
end

local function avancer()
	local maintenant = t()
	if courante == 0 then commencerEtape(1, maintenant) end
	local e = etapes[courante]
	if not e then return end

	local travailFini = not (e.liste and etat.file and etat.fait < #etat.file)


	local restantes = #etapes - courante
	local auPlusTard = TRAVAIL_B - restantes * 0.35
	if not etat.fini and ((maintenant >= e.prevueFin and travailFini) or maintenant >= auPlusTard) then
		finirEtape()
	end
	if etat.fini and courante < #etapes then commencerEtape(courante + 1, maintenant) end
end


local function pourcentage()
	if etapesFinies() then return 100 end
	local total, fait = 0, 0
	local maintenant = t()
	for i, e in ipairs(etapes) do
		total = total + e.poids
		if i < courante then
			fait = fait + e.poids
		elseif i == courante then
			local f
			if e.liste and etat.file and #etat.file > 0 then
				f = etat.fait / #etat.file
			else
				f = math.Clamp((maintenant - etat.debut) / math.max(0.1, e.prevueFin - etat.debut), 0, 1)
			end
			fait = fait + e.poids * f
		end
	end
	pourcentFige = math.max(pourcentFige, math.min(99, math.floor(fait / math.max(total, 0.001) * 100)))
	return pourcentFige
end

local function phraseEtape(e)
	if e.id == "memoire" then

		local libere = etat.avant and math.max(0, (etat.avant - collectgarbage("count")) / 1024)
		if libere and libere >= 0.1 then
			return string.format("%s Mo rendus au jeu", string.Replace(string.format("%.1f", libere), ".", ","))
		end
		return e.phrase
	end
	if e.liste and etat.file then
		local n = #etat.file
		return string.format("%d %s, %s", n, e.compte or "modèles", e.phrase)
	end
	if e.id == "memoire" and etat.libere then
		return string.format("%s Mo rendus au jeu", string.Replace(string.format("%.1f", etat.libere), ".", ","))
	end
	return e.phrase
end



local function travailler()
	local e = etapes[courante]
	if not (actif and e and e.liste and etat.file and not etat.fini) then return end
	local limite = SysTime() + BUDGET
	while etat.fait < #etat.file and SysTime() < limite do
		etat.fait = etat.fait + 1
		local t = etat.file[etat.fait]
		local ok, err = pcall(isfunction(t) and t or O.Prechauffer, t)
		if not ok then ErrorNoHalt("[kvn_accueil] préchargement : " .. tostring(err) .. "\n") end
	end
end


local function envoyerFin()
	net.Start("kvn_accueil")
	net.WriteUInt(2, 3)
	net.SendToServer()
end



local function dessiner()
	if gui.IsGameUIVisible() then return end
	local W, H = ScrW(), ScrH()
	local maintenant = t()

	local relaisPerso = maintenant > DUREE - 0.7 and KvnPerso and KvnPerso.CreationAttendue and KvnPerso.CreationAttendue()
	if relaisPerso then surface.SetAlphaMultiplier(1 - lisse((maintenant - (DUREE - 0.7)) / 0.7)) end


	surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 97)
	surface.DrawRect(0, 0, W, H)
	surface.SetDrawColor(SARCELLE.r, SARCELLE.g, SARCELLE.b, 20)
	surface.DrawRect(0, 0, W, H)
	if MAT_VIGNETTE then
		surface.SetMaterial(MAT_VIGNETTE)
		surface.SetDrawColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 190)
		surface.DrawTexturedRect(-W * 0.12, -H * 0.1, W * 1.24, H * 1.2)
	end
	surface.SetMaterial(BAS)
	surface.SetDrawColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 184)
	surface.DrawTexturedRect(0, H - S(520), W, S(520))


	local T = KVN_ACCUEIL_TITRE
	local hautTitre = S(548)
	if MAT_TITRE and T then
		local l, h = S(T.l / T.echelle), S(T.h / T.echelle)
		surface.SetMaterial(MAT_TITRE)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRectUV(math.Round((W - l) / 2), math.Round(hautTitre), math.Round(l), math.Round(h), 0, 0, T.l / 2048, T.h / 512)
	end


	local pct = pourcentage()
	local bloc = S(960)
	local x0 = math.Round((W - bloc) / 2)
	local yBarre = math.Round(S(792))
	local lPct = S(124)
	local lBarre = bloc - lPct - S(24)
	local hB = R(30)
	draw.RoundedBox(math.floor(hB / 2), x0, yBarre, lBarre, hB, CONTOUR)
	local e4 = R(4)
	draw.RoundedBox(math.floor(hB / 2) - e4, x0 + e4, yBarre + e4, lBarre - 2 * e4, hB - 2 * e4, A(ENCRE_PROFOND, 217))
	local interieur = lBarre - 2 * e4
	local hI = hB - 2 * e4
	E.affiche = Lerp(math.min(1, FrameTime() * 6), E.affiche or 0, pct / 100)
	local lf = math.max(hI, interieur * E.affiche)
	draw.RoundedBox(math.floor(hI / 2), x0 + e4, yBarre + e4, lf, hI, SARCELLE)
	draw.RoundedBox(R(3), x0 + e4 + S(4), yBarre + e4 + S(3), math.max(0, lf - S(8)), math.max(2, R(6)), A(LAGON, 140))
	texteContour(pct .. " %", "KvnAccueil.Titre44", x0 + bloc, yBarre + hB / 2 - S(28), OR, CONTOUR, S(3), 2)


	local yL = yBarre + hB + S(18)
	local e = etapes[courante]
	if etapesFinies() then
		texte("C'est réglé.", "KvnAccueil.Fort28", x0, yL, CRAIE)
		local aide = O.Desactive() and "Réglages coupés : !perf on pour les remettre." or "Tu préfères ton jeu d'avant ? !perf off dans le chat."
		texte(aide, "KvnAccueil.Moyen20", x0, yL + S(44), A(CRAIE, 153))
	elseif e then
		local compteur = string.format("%d / %d", courante, #etapes)
		local lc = largeur(compteur, "KvnAccueil.Moyen20")
		texte(compteur, "KvnAccueil.Moyen20", x0 + bloc, yL + S(7), A(CRAIE, 153), 2)
		local x = x0 + texte(e.nom, "KvnAccueil.Fort28", x0, yL, CRAIE) + S(14)
		local p = couper(phraseEtape(e), "KvnAccueil.Moyen22", x0 + bloc - lc - S(24) - x)
		texte(p, "KvnAccueil.Moyen22", x, yL + S(5), A(CRAIE, 184))
	end


	local noir = 0
	if maintenant < 0.8 then noir = 1 - lisse(maintenant / 0.8) end
	if maintenant > DUREE - 0.7 and not relaisPerso then noir = lisse((maintenant - (DUREE - 0.7)) / 0.7) end
	if noir > 0 then
		surface.SetDrawColor(ENCRE_PROFOND.r, ENCRE_PROFOND.g, ENCRE_PROFOND.b, 255 * noir)
		surface.DrawRect(0, 0, W, H)
	end
	if relaisPerso then surface.SetAlphaMultiplier(1) end
end



local function arreter()
	if not actif then return end
	actif = false
	hook.Remove("RenderScene", "kvn_accueil")
	hook.Remove("DrawOverlay", "kvn_accueil")
	hook.Remove("Think", "kvn_accueil")
	hook.Remove("CreateMove", "kvn_accueil")
	hook.Remove("PlayerBindPress", "kvn_accueil")
	hook.Remove("HUDShouldDraw", "kvn_accueil")
	hook.Remove("OnSpawnMenuOpen", "kvn_accueil")
	hook.Remove("OnContextMenuOpen", "kvn_accueil")
	hook.Remove("ScoreboardShow", "kvn_accueil")
	envoyerFin()

	if #resteAPrecharger > 0 then
		local i = 0
		hook.Add("PostRender", "kvn_accueil_reste", function()
			local limite = SysTime() + BUDGET_APRES
			while i < #resteAPrecharger and SysTime() < limite do
				i = i + 1
				local t = resteAPrecharger[i]
				pcall(isfunction(t) and t or O.Prechauffer, t)
			end
			if i >= #resteAPrecharger then
				hook.Remove("PostRender", "kvn_accueil_reste")
				resteAPrecharger = {}
				O.FinPrechauffe()
			end
		end)
	else
		O.FinPrechauffe()
	end

	if E.Premier and KvnPerso and KvnPerso.CreationAttendue and KvnPerso.CreationAttendue() and KvnPerso.PrendreRelais then
		KvnPerso.PrendreRelais(zoom())
		hook.Run("KvnAccueilFini")
		return
	end

	local sortie = RealTime()
	hook.Add("DrawOverlay", "kvn_accueil_sortie", function()
		local a = 1 - lisse((RealTime() - sortie) / 0.6)
		if a <= 0 then hook.Remove("DrawOverlay", "kvn_accueil_sortie") return end
		surface.SetDrawColor(ENCRE_PROFOND.r, ENCRE_PROFOND.g, ENCRE_PROFOND.b, 255 * a)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	end)
	hook.Run("KvnAccueilFini")
end

function E.Demarrer()
	if actif then return end


	images()
	actif = true
	debut = RealTime()
	tZoom, dernierZoom = 0, debut
	courante = 0
	etat = {}
	pourcentFige = 0
	E.affiche = 0
	E.Stats = {}
	E.Premier = not KvnAccueil.PremierFait
	KvnAccueil.PremierFait = true
	local lp = LocalPlayer()
	angleGarde = IsValid(lp) and lp:EyeAngles() or Angle()
	preparerEtapes()

	net.Start("kvn_accueil") net.WriteUInt(1, 3) net.SendToServer()


	hook.Add("RenderScene", "kvn_accueil", function()
		local maintenant = RealTime()
		tZoom = tZoom + math.min(maintenant - dernierZoom, 0.05)
		dernierZoom = maintenant
		render.Clear(ENCRE_PROFOND.r, ENCRE_PROFOND.g, ENCRE_PROFOND.b, 255, true, true)
		cam.Start2D()
		F.Dessiner(false, zoom())
		cam.End2D()
		travailler()
		return true
	end)
	hook.Add("DrawOverlay", "kvn_accueil", dessiner)
	hook.Add("Think", "kvn_accueil", function()
		local ok, err = pcall(avancer)
		if not ok then ErrorNoHalt("[kvn_accueil] " .. tostring(err) .. "\n") arreter() return end
		if t() >= DUREE then arreter() end
	end)


	hook.Add("CreateMove", "kvn_accueil", function(cmd)
		cmd:ClearMovement()
		cmd:ClearButtons()
		cmd:SetMouseX(0)
		cmd:SetMouseY(0)
		cmd:SetViewAngles(angleGarde)
	end)
	hook.Add("PlayerBindPress", "kvn_accueil", function(_, bind)
		if string.find(bind, "toggleconsole", 1, true) then return end
		return true
	end)
	hook.Add("HUDShouldDraw", "kvn_accueil", function() return false end)
	hook.Add("OnSpawnMenuOpen", "kvn_accueil", function() return false end)
	hook.Add("OnContextMenuOpen", "kvn_accueil", function() return false end)
	hook.Add("ScoreboardShow", "kvn_accueil", function() return false end)
end

E.Arreter = arreter

function E.Actif() return actif end

