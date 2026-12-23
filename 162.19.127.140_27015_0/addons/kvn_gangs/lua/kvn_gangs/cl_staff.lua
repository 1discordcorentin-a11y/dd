-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_staff.lua




















if SERVER then return end

local G = KvnGangs
local D = G.Dessin
local C = G.Config
local OP = G.OP

G.Staff = G.Staff or {}
local S = G.Staff


local OP_PORTE_DEMANDE, OP_PORTE_REPONSE = OP.STAFF_PORTE_DEMANDE, OP.STAFF_PORTE



local LF, HF = 1120, 720
local CY = 104
local LP, HP = 452, 708
local MW = 560
local PORTEE_POSE = 200
local PORTEE_PORTE = 200
local PORTEE_MODIF = 1450
local NOM_MAX, RAISON_MIN, RAISON_MAX = 40, 3, 120
local PAS_RAYON = 25
local METRES = 0.01905
local NBSP = G.NBSP
local TIRET = "\226\128\147"
local VIDE = {}

local TH = D.THEME_STAFF
local VOILE = Color(3, 8, 10)
local SOMBRE = Color(8, 12, 20)
local OR = Color(255, 209, 102)
local AMBRE = Color(255, 186, 88)
local VERT, ROUGE_CLAIR = D.VERT, D.ROUGE_CLAIR
local COUL_OK = Color(34, 201, 190)
local COUL_KO = Color(232, 76, 72)
local COUL_BOITE = Color(34, 201, 190, 36)
local COUL_ARETE = Color(34, 201, 190, 220)
local MINS_DEFAUT, MAXS_DEFAUT = Vector(-40, -40, 0), Vector(40, 40, 80)

local ICONES_SCN = { remorque = "camion", coffre = "cadenas", largage = "parachute", planque = "etagere" }


local SOL_SCN = { remorque = 16, coffre = 12, planque = 16 }
local IDS_SCN = { remorque = "scn_remorque", coffre = "scn_coffre", largage = "scn_largage", planque = "scn_planque" }
local NOMS_ONGLETS = { lieux = "Lieux", encours = "En cours" }
local ORDRE_ONGLETS = { "lieux", "encours" }
local PHASES = { proposition = "Proposé aux chefs : ils répondent", route = "En route : personne n'a encore ouvert",
	fini = "Fini", annule = "Annulé" }

local PIED_LIEUX = "Un lieu dont la propriété est achetée n'est pas tiré au sort. Un essai ne verse rien."
local PIED_LECTURE = "Poser et modifier les lieux : Responsable et au-dessus."
local PIED_ENCOURS = "Arrêter une guerre ou annuler un casse demande une raison : tout part au journal."


if IsValid(S.panel) then S.panel:Remove() end
S.panel, S.mode, S.form, S.modale, S.fermeture = nil, nil, nil, nil, nil
S.onglet = S.onglet or nil
S.droits = S.droits or { poser = false, voir = false }
S.lignes = S.lignes or {}
S.guerres = S.guerres or {}
S.vise = { ok = false, valide = false, pos = Vector(0, 0, 0), raison = nil }
S.fantome = S.fantome or {}
if IsValid(S.fantome.ent) then S.fantome.ent:Remove() end
S.fantome = { ent = nil, modele = nil }

local Z = D.NouvellesZones()
local anneau = G.Hud and G.Hud.NouvelAnneau and G.Hud.NouvelAnneau() or nil




local X0, Y0, KK = 0, 0, 1
local function px(u) return u * KK end
local function ex(u) return X0 + u * KK end
local function ey(u) return Y0 + u * KK end


local function T(texte, fam, css, x, base, c, align, a)
	return D.Texte(texte, fam, css, ex(x), ey(base), c or TH.texte, align, a) / KK
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / KK end
local function Cap(texte, css, x, base, c, em, align, a)
	return D.Capitales(texte, css, ex(x), ey(base), c, em, align, a) / KK
end

local function milieu(y, h, css, fam) return y + h / 2 + css * (fam == "titre" and 0.3975 or 0.369) end
local function Tronq(texte, fam, css, w) return D.Tronquer(texte, fam, css, px(math.max(0, w))) end

local function Verre(x, y, w, h, r, aF, aFi) D.Verre(ex(x), ey(y), px(w), px(h), r, aF, aFi) end
local function Panneau(x, y, w, h) D.Verre(ex(x), ey(y), px(w), px(h), 20, 12, 36) end
local function Boite(x, y, w, h, r, c, a) D.Boite(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Filet(x, y, w, h, r, c, a) D.Filet(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Rect(x, y, w, h, c, a) D.Rect(ex(x), ey(y), px(w), px(h), c, a) end
local function Icone(nom, x, y, d, c, a) D.Icone(nom, ex(x), ey(y), px(d), c, a) end
local function Jauge(x, y, w, h, frac, c, a, aP, fine) D.Jauge(ex(x), ey(y), px(w), px(h), frac, c, a, aP, fine) end
local function Zone(id, x, y, w, h, action, arg) Z:Ajouter(id, ex(x), ey(y), px(w), px(h), action, arg) end
local function Bouton(id, x, y, w, h, texte, style, actif, action, arg, css)
	return D.Bouton(Z, id, ex(x), ey(y), px(w), px(h), texte, TH, style, actif, action, arg, css)
end
local function Label(texte, x, base) return Cap(texte, 12, x, base, TH.accent, 0.12, 0, D.T2) end


local function Tuile(x, y, d, icone, c, a)
	Boite(x, y, d, d, 12, c or TH.accent, 38)
	Filet(x, y, d, d, 12, c or TH.accent, 105)
	Icone(icone, x + d * 0.25, y + d * 0.25, d * 0.5, TH.texte, a or 245)
end

local function croix(cx, cy, d, c, a)
	draw.NoTexture()
	D.Couleur(c, a)
	surface.DrawTexturedRectRotated(ex(cx), ey(cy), px(d), math.max(1, px(2)), 45)
	surface.DrawTexturedRectRotated(ex(cx), ey(cy), px(d), math.max(1, px(2)), -45)
end


local function survolLibre(id, x, y, w, h)
	local mx, my = gui.MousePos()
	local dedans = S.modale == nil and mx >= ex(x) and mx <= ex(x + w) and my >= ey(y) and my <= ey(y + h)
	local v = D.Vers(Z.survols[id] or 0, dedans and 1 or 0, 18, Z.dt)
	if v < 0.002 then v = 0 end
	Z.survols[id] = v
	return v
end


local defilCible, defilVu, aires, nAires = {}, {}, {}, 0
local function debutListe(id, x, y, w, h, contenu)
	local max = math.max(0, contenu - h)
	nAires = nAires + 1
	local a = aires[nAires]
	if not a then a = {} aires[nAires] = a end
	a.id, a.x, a.y, a.w, a.h, a.max = id, ex(x), ey(y), px(w), px(h), max
	local cible = math.Clamp(defilCible[id] or 0, 0, max)
	defilCible[id] = cible
	local v = D.Vers(defilVu[id] or 0, cible, 16, Z.dt)
	if math.abs(v - cible) < 0.3 then v = cible end
	defilVu[id] = v
	render.SetScissorRect(math.floor(ex(x)), math.floor(ey(y)), math.ceil(ex(x + w + 12)), math.ceil(ey(y + h)), true)
	return v, max
end

local function finListe(x, y, w, h, v, max)
	render.SetScissorRect(0, 0, 0, 0, false)

	if max > 0 then
		local hb = math.max(28, h * h / (h + max))
		Boite(x + w + 6, y + (h - hb) * (v / max), 3, hb, 1.5, TH.texte, 40)
	end
end



local function nombre(v) return tostring(math.max(0, math.floor(tonumber(v) or 0))) end


local TMP = { r = 0, g = 0, b = 0 }
local function couleurDe(t)
	if not (istable(t) and tonumber(t[1]) and tonumber(t[2]) and tonumber(t[3])) then return nil end
	TMP.r, TMP.g, TMP.b = tonumber(t[1]), tonumber(t[2]), tonumber(t[3])
	if G.Hud and G.Hud.Teinte then return G.Hud.Teinte(TMP) end
	return Color(TMP.r, TMP.g, TMP.b)
end

local function preparerLieux(liste)
	local lignes = {}
	for _, l in ipairs(istable(liste) and liste or VIDE) do
		if istable(l) and l.id ~= nil then
			local sc = C.Scenarios[l.scenario] or {}
			local id = tostring(l.id)
			local p = istable(l.pos) and l.pos or nil
			local ligne = {
				id = l.id, nom = G.Propre(l.nom, 60), scenario = l.scenario, scnNom = sc.nom or tostring(l.scenario or "?"),
				icone = ICONES_SCN[l.scenario] or "casse",
				pos = p and Vector(tonumber(p[1] or p.x) or 0, tonumber(p[2] or p.y) or 0, tonumber(p[3] or p.z) or 0) or nil,
				yaw = istable(l.ang) and (tonumber(l.ang[2] or l.ang.y) or 0) or 0,
				rayon = math.floor(tonumber(l.rayon) or C.Casse.RayonDefaut),
				prop = math.max(0, math.floor(tonumber(l.prop) or 0)),
				propNom = (isstring(l.propNom) and l.propNom ~= "") and G.Propre(l.propNom, 60) or nil,
				libre = l.libre ~= false,
				cleLigne = "l_" .. id, cleAller = "la_" .. id, cleEssai = "le_" .. id, cleModif = "lm_" .. id, cleRetrait = "lr_" .. id,
			}
			if ligne.libre then
				ligne.etat = "Libre"
			else
				local raison = isstring(l.raison) and l.raison or "indisponible"
				ligne.etat = raison == "propriété achetée" and "Achetée" or "Indisponible"
				ligne.raisonTxt = "Pas tiré au sort : " .. raison
			end
			ligne.fixe = ligne.scnNom .. " · zone " .. ligne.rayon .. NBSP .. "u · " .. (ligne.propNom or "sans propriété")
			ligne.sous = ligne.fixe
			lignes[#lignes + 1] = ligne
		end
	end
	return lignes
end

local function preparerGuerres(liste)
	local t = {}
	for _, g in ipairs(istable(liste) and liste or VIDE) do
		if istable(g) and tonumber(g.cle) then
			local cle = math.floor(tonumber(g.cle))
			t[#t + 1] = {
				cle = cle, a = G.Propre(g.a, 48), b = G.Propre(g.b, 48), sa = nombre(g.sa), sb = nombre(g.sb),
				fin = tonumber(g.fin) or CurTime(), debut = tonumber(g.debut), raison = G.Propre(g.raison, 220),
				parTxt = (isstring(g.par) and g.par ~= "") and ("Déclarée par " .. G.Propre(g.par, 40)) or "Déclarée",
				ca = couleurDe(g.ca) or TH.texte, cb = couleurDe(g.cb) or TH.texte, cleArret = "ga_" .. cle,
			}
		end
	end
	return t
end

local function preparerCasse(c)
	S.prochain, S.prochainLignes = nil, nil
	if not istable(c) or not isstring(c.lieu) then
		if istable(c) and tonumber(c.prochain) then S.prochain = CurTime() + tonumber(c.prochain) end
		return nil
	end
	local sc = C.Scenarios[c.scenario] or {}
	local t = {
		lieu = G.Propre(c.lieu, 48), scenario = c.scenario, icone = ICONES_SCN[c.scenario] or "casse", phase = c.phase,
		fin = tonumber(c.fin), tenant = isstring(c.tenant) and G.Propre(c.tenant, 48) or nil,
		prog = tonumber(c.prog) or 0, tenir = math.max(1, tonumber(c.tenir) or C.Casse.Tenir), vitesse = tonumber(c.vitesse) or 0,
		maj = tonumber(c.maj) or CurTime(), conteste = c.conteste == true, bloque = c.bloque == true, essai = c.essai == true,
		ct = couleurDe(c.ct),
	}
	local ph = PHASES[t.phase] or tostring(t.phase or "?")
	if t.phase == "tenue" then
		ph = t.tenant and ("Tenu par " .. t.tenant) or "Personne ne tient la zone"
		if t.conteste then ph = ph .. " · zone contestée" elseif t.bloque then ph = ph .. " · la barre attend" end
	end
	t.phaseTxt = ph
	t.sousTxt = (sc.nom or tostring(c.scenario or "?")) .. (t.essai and " · essai du staff" or "")
	local noms = {}
	for _, n in ipairs(istable(c.familles) and c.familles or VIDE) do
		if isstring(n) then noms[#noms + 1] = G.Propre(n, 40) end
	end
	t.familles = #noms > 0 and table.concat(noms, ", ") or "aucune"
	return t
end


local function placeTexte(f, ici)
	if not f.pos then
		f.placeTxt, f.loin = "Pas encore posé", false
		return
	end
	local d = ici and ici:Distance(f.pos) or 0
	local m = math.floor(d * METRES + 0.5)
	f.loin = f.id ~= nil and not f.deplace and d > PORTEE_MODIF
	if f.loin then
		f.placeTxt = "À " .. m .. NBSP .. "m : trop loin"
	else
		f.placeTxt = "À " .. m .. NBSP .. "m · orienté " .. math.floor(((f.yaw or 0) % 360) + 0.5) .. "°"
	end
end


local function rafraichir()
	local p = LocalPlayer()
	local ici = IsValid(p) and p:GetPos() or nil
	for _, l in ipairs(S.lignes) do
		if ici and l.pos then
			local m = math.floor(ici:Distance(l.pos) * METRES + 0.5)
			if m ~= l.m then
				l.m = m
				l.sous = l.fixe .. " · à " .. m .. NBSP .. "m"
			end
		end
	end
	local t = CurTime()
	for _, g in ipairs(S.guerres) do
		g.bas = g.parTxt .. " · reste " .. G.Minuteur(math.max(0, g.fin - t))
	end
	local c = S.casse
	if c then
		c.finTxt = c.fin and ("Fin au plus tard dans " .. G.Minuteur(math.max(0, c.fin - t))) or ""
		local prog = math.min(c.tenir, c.prog + math.max(0, t - c.maj) * c.vitesse)
		c.progTxt = G.Minuteur(prog) .. " sur " .. G.Minuteur(c.tenir)
	elseif S.prochain then
		local reste = S.prochain - t
		local txt = reste > 1 and ("Prochain lancement possible dans " .. G.Duree(reste) .. ".") or
			"Un casse peut partir dès que trois familles ont trois joueurs en ville."
		if txt ~= S.prochainTxt then S.prochainTxt, S.prochainLignes = txt, nil end
	end
	if S.form then placeTexte(S.form, ici) end
end

local function preparer(t)
	S.droits = { poser = istable(t.droits) and t.droits.poser == true, voir = istable(t.droits) and t.droits.voir == true }
	S.carte = isstring(t.carte) and t.carte or game.GetMap()
	S.lignes = preparerLieux(t.lieux)
	S.guerres = preparerGuerres(t.guerres)
	S.casse = preparerCasse(t.casse)
	local n = #S.lignes
	S.nLieuxTxt = tostring(n)
	S.lieuxSous = (n == 0 and "aucun" or (n == 1 and "1 lieu" or (n .. " lieux"))) .. " sur " .. S.carte
	S.nGuerresTxt = tostring(#S.guerres)
	local enCours = #S.guerres + (S.casse and 1 or 0)
	S.nEnCoursTxt = tostring(enCours)
	S.enCoursActif = enCours > 0
	S.sousTitre = "Outil du staff · " .. S.carte
	S.prochainTxt = nil
	rafraichir()
end





local champs, champsVus = {}, {}
local COUL_CHAMP, COUL_SEL, COUL_CURSEUR = Color(240, 244, 250), Color(34, 201, 190, 150), Color(240, 244, 250)

local function creerChamp(cle, maxCar, quandChange, quandEntree)
	local c = champs[cle]
	if IsValid(c) or not IsValid(S.panel) then return c end
	c = vgui.Create("DTextEntry", S.panel)
	c:SetDrawLanguageID(false)
	c:SetUpdateOnType(true)
	c:SetHistoryEnabled(false)
	c:SetPaintBackground(false)
	c.Paint = function(self)
		COUL_CHAMP.a = 255 * (S.fondu or 1)
		COUL_CURSEUR.a = COUL_CHAMP.a
		self:DrawTextEntryText(COUL_CHAMP, COUL_SEL, COUL_CURSEUR)
	end
	c.OnValueChange = function(self, v)
		if G.Longueur(v) > maxCar then
			v = G.Propre(v, maxCar)
			self:SetText(v)
			self:SetCaretPos(G.Longueur(v))
		end
		if quandChange then quandChange(v) end
	end
	if quandEntree then c.OnEnter = function() quandEntree() end end
	c:SetVisible(false)
	champs[cle] = c
	return c
end

local function champ(cle, x, y, w, h)
	local c = champs[cle]
	if not IsValid(c) then return nil end
	champsVus[cle] = true
	local fx, fy = math.floor(ex(x + 14)), math.floor(ey(y))
	local fw, fh = math.floor(px(w - 28)), math.floor(px(h))
	local ax, ay = c:GetPos()
	if ax ~= fx or ay ~= fy then c:SetPos(fx, fy) end
	local aw, ah = c:GetSize()
	if aw ~= fw or ah ~= fh then c:SetSize(fw, fh) end
	local police = D.Police("moyen", 15)
	if c.kvnPolice ~= police then c:SetFont(police) c.kvnPolice = police end
	if not c:IsVisible() then c:SetVisible(true) end

	local focus = c:HasFocus()
	Boite(x, y, w, h, 12, TH.verre, focus and 20 or 12)
	Filet(x, y, w, h, 12, focus and TH.accent or TH.filet, focus and 120 or 30)
	return c
end

local function cacherChampsNonVus()
	for cle, c in pairs(champs) do
		if IsValid(c) and not champsVus[cle] and c:IsVisible() then
			if c:HasFocus() then c:KillFocus() end
			c:SetVisible(false)
		end
		champsVus[cle] = nil
	end
end

local function indication(c, texte, x, y, h)
	if IsValid(c) and c:GetText() == "" then
		T(texte, "moyen", 15, x + 14 + 3 / KK, milieu(y, h, 15, "moyen"), TH.texte, 0, D.T3)
	end
end




local function fermerModale()
	if S.modale and IsValid(champs.raison) and champs.raison:HasFocus() then champs.raison:KillFocus() end
	S.modale = nil
end

local function validerModale()
	local m = S.modale
	if not m then return end
	if m.raison and not m.pret then D.Son("erreur") return end
	local action, arg = m.action, m.arg
	local raison = m.raison and G.Propre(m.saisie, RAISON_MAX) or nil
	fermerModale()
	action(arg, raison)
end

local function ouvrirModale(def)
	def.saisie, def.pret = "", not def.raison

	def.focus = def.raison == true
	S.modale, S.modaleA = def, RealTime()
	if def.raison and IsValid(champs.raison) then champs.raison:SetText("") end
	D.Son("ouvrir")
end

local function dessinerModale(maint)
	local m = S.modale
	local a = D.Sortie((maint - (S.modaleA or 0)) / 0.18)
	local fonduAvant = D.Fondu

	Boite(0, 0, LF, HF, 28, TH.fond, 160 * a)
	D.Fondu = fonduAvant * a
	if m.k ~= KK then
		m.k = KK
		m.lignes = D.Couper(m.texte or "", "moyen", 14.5, px(MW - 56))
	end
	local nl = #m.lignes
	local mh = 74 + nl * 21 + (m.raison and 76 or 0) + 82
	local mx, my = (LF - MW) / 2, (HF - mh) / 2 + (1 - a) * 10
	D.Ombre(ex(mx), ey(my), px(MW), px(mh), 22, 170, 12, true)
	Boite(mx, my, MW, mh, 22, TH.fond, 252)
	D.Masque(ex(mx), ey(my), px(MW), px(mh), 22)
	D.Degrade(ex(mx), ey(my), px(MW), px(mh * 0.6), TH.fondHaut, 255, true)
	D.Lueur(ex(mx + MW * 0.15), ey(my), px(MW), px(mh), m.style == "danger" and D.ROUGE or TH.lueur, 22)
	D.FinMasque()
	Filet(mx, my, MW, mh, 22, TH.filet, 56)
	T(Tronq(m.titre, "gras", 20, MW - 56), "gras", 20, mx + 28, my + 46, TH.texte, 0, 255)
	for i, l in ipairs(m.lignes) do T(l, "moyen", 14.5, mx + 28, my + 76 + (i - 1) * 21, TH.texte, 0, D.T2) end
	local yb = my + 74 + nl * 21
	if m.raison then
		Label("Raison", mx + 28, yb + 22)
		local c = champ("raison", mx + 28, yb + 32, MW - 56, 42)
		if m.focus and IsValid(c) then
			m.focus = nil
			c:RequestFocus()
		end
		indication(c, "Pourquoi ? Elle part au journal du staff.", mx + 28, yb + 32, 42)
		yb = yb + 76
	end
	local bw = 200
	Bouton("m_retour", mx + MW - 28 - bw - 12 - 120, yb + 16, 120, 44, "Retour", "verre", true, fermerModale, nil, 14.5)
	Bouton("m_ok", mx + MW - 28 - bw, yb + 16, bw, 44, m.bouton, m.style or "plein", m.pret == true, validerModale, nil, 14.5)
	D.Fondu = fonduAvant
end



local function envoyer(op, t) G.Envoyer(op, t or VIDE) end

local function allerA(l)
	envoyer(OP.STAFF_LIEU_ALLER, { id = l.id })

	S.Fermer()
end

local function essayer(l) envoyer(OP.STAFF_LIEU_ESSAYER, { id = l.id }) end
local function retirer(l) envoyer(OP.STAFF_LIEU_RETIRER, { id = l.id }) end
local function arreterGuerre(g, raison) envoyer(OP.STAFF_GUERRE_FIN, { id = g.cle, raison = raison }) end
local function annulerCasse(_, raison) envoyer(OP.STAFF_CASSE_FIN, { raison = raison }) end

local function demanderEssai(l)
	ouvrirModale({ titre = "Lancer un casse d'essai ?", bouton = "Lancer l'essai", style = "plein", action = essayer, arg = l,
		texte = "Il part tout de suite à « " .. l.nom .. " », sans attendre les conditions. Les familles en ville y " ..
			"participent (GPS, barre) ; le staff hors famille joue l'essai. Rien n'est versé." })
end

local function demanderRetrait(l)
	ouvrirModale({ titre = "Retirer « " .. l.nom .. " » ?", bouton = "Retirer le lieu", style = "danger", action = retirer,
		arg = l, texte = "Le lieu ne sera plus tiré au sort. Les autres lieux ne changent pas." })
end

local function demanderArretGuerre(g)
	ouvrirModale({ titre = "Arrêter cette guerre ?", bouton = "Arrêter la guerre", style = "danger", raison = true,
		action = arreterGuerre, arg = g,
		texte = g.a .. " contre " .. g.b .. " (" .. g.sa .. " " .. TIRET .. " " .. g.sb .. "). Les deux familles sont " ..
			"prévenues et ne pourront pas redéclarer de guerre avant une heure." })
end

local function demanderAnnulation(c)
	if c.phase == "fini" or c.phase == "annule" then
		ouvrirModale({ titre = "Retirer le décor ?", bouton = "Retirer le décor", style = "danger", raison = true,
			action = annulerCasse, arg = c,
			texte = "Le casse de « " .. c.lieu .. " » est terminé : son décor s'en va tout de suite. Le butin posé reste." })
		return
	end
	ouvrirModale({ titre = "Annuler le casse ?", bouton = "Annuler le casse", style = "danger", raison = true,
		action = annulerCasse, arg = c,
		texte = "Le casse de « " .. c.lieu .. " » s'arrête pour tout le monde, sans butin. Le décor s'en va." })
end



local largeursOng = {}
local function entete(maint)

	Tuile(30, 22, 48, "casse")
	local wT = Cap("Casses et guerres", 20, 96, 46, TH.texte, 0.07, 0, 255)
	local wS = T(S.sousTitre or "Outil du staff", "fort", 14, 96, 69, TH.texte, 0, D.T2)
	local gauche = 96 + math.max(wT, wS) + 28


	local xC = LF - 24 - 40
	local wPour = L("pour fermer", "fort", 13)
	local wK = D.LargeurTouche("Échap", 12, 24) / KK
	local xK = xC - 18 - wPour - 8 - wK
	D.Touche("Échap", ex(xK), ey(32), 12, 24, 255)
	T("pour fermer", "fort", 13, xK + wK + 8, 48.5, TH.texte, 0, D.T3)
	local s = Z:Survol("fermer")
	Boite(xC, 24, 40, 40, 20, TH.verre, 12 + 18 * s)
	Filet(xC, 24, 40, 40, 20, TH.filet, 34 + 34 * s)
	croix(xC + 20, 44, 13, TH.texte, D.T2 + (235 - D.T2) * s)
	Zone("fermer", xC, 24, 40, 40, S.Fermer)
	local droite = xK - 28


	local total = 8
	for i, cle in ipairs(ORDRE_ONGLETS) do
		local n = cle == "lieux" and S.nLieuxTxt or S.nEnCoursTxt
		local w = L(NOMS_ONGLETS[cle], "gras", 15.5) + 36
		if n then w = w + 8 + math.max(22, L(n, "titre", 11.5) + 12) end
		largeursOng[i] = w
		total = total + w + (i > 1 and 2 or 0)
	end
	local x = math.floor((LF - total) / 2)
	x = math.max(gauche, math.min(x, droite - total))
	Boite(x, 24, total, 40, 20, TH.verre, 7)
	Filet(x, 24, total, 40, 20, TH.filet, 20)
	local cx = x + 4
	for i, cle in ipairs(ORDRE_ONGLETS) do
		local w = largeursOng[i]
		local actif = S.onglet == cle
		local so = Z:Survol(cle)
		if actif then
			D.Ombre(ex(cx), ey(28), px(w), px(32), 16, 70, 2)
			Boite(cx, 28, w, 32, 16, TH.verre, 30)
			Filet(cx, 28, w, 32, 16, TH.filet, 66)
		elseif so > 0.01 then
			Boite(cx, 28, w, 32, 16, TH.verre, 13 * so)
		end
		local a = actif and 255 or (D.T2 + (235 - D.T2) * so)
		local wt = T(NOMS_ONGLETS[cle], "gras", 15.5, cx + 18, milieu(28, 32, 15.5, "gras"), TH.texte, 0, a)
		local n = cle == "lieux" and S.nLieuxTxt or S.nEnCoursTxt
		if n then
			local bw = math.max(22, L(n, "titre", 11.5) + 12)
			local bx = cx + 18 + wt + 8

			if cle == "encours" and S.enCoursActif then
				Boite(bx, 34, bw, 20, 10, OR, 52 + 26 * math.sin(maint * 3))
			else
				Boite(bx, 34, bw, 20, 10, TH.accent, actif and 60 or 40)
			end
			T(n, "titre", 11.5, bx + bw / 2, milieu(34, 20, 11.5, "titre"), TH.texte, 1, 255)
		end
		Zone(cle, cx, 28, w, 32, S.Onglet, cle)
		cx = cx + w + 2
	end
	Rect(28, 88, LF - 56, 1, TH.filet, 14)
end



local function ligneLieu(l, x, y, w, h, ly, lh)
	local entier = y >= ly - 1 and y + h <= ly + lh + 1
	local y0, y1 = math.max(y, ly), math.min(y + h, ly + lh)
	local sv = survolLibre(l.cleLigne, x, y0, w, math.max(0, y1 - y0))
	Verre(x, y, w, h, 16, 10 + 5 * sv, 24 + 14 * sv)
	Tuile(x + 16, y + (h - 40) / 2, 40, l.icone)

	local droite = x + w - 16
	if S.droits.poser then
		local by = y + (h - 34) / 2
		local actif = entier and S.modale == nil
		droite = droite - 96
		Bouton(l.cleRetrait, droite, by, 96, 34, "Retirer", "danger", true, actif and demanderRetrait or nil, l, 13.5)
		droite = droite - 8 - 104
		Bouton(l.cleModif, droite, by, 104, 34, "Modifier", "verre", true, actif and S.EditerLieu or nil, l, 13.5)
		droite = droite - 8 - 98
		Bouton(l.cleEssai, droite, by, 98, 34, "Essayer", "verre", true, actif and demanderEssai or nil, l, 13.5)
		droite = droite - 8 - 84
		Bouton(l.cleAller, droite, by, 84, 34, "Aller", "verre", true, actif and allerA or nil, l, 13.5)
	end

	local ce = l.libre and VERT or ROUGE_CLAIR
	local we = L(l.etat, "fort", 12.5) + 24
	local xe = droite - 16 - we
	local ye = y + (h - 26) / 2
	Boite(xe, ye, we, 26, 13, ce, 26)
	Filet(xe, ye, we, 26, 13, ce, 90)
	T(l.etat, "fort", 12.5, xe + we / 2, milieu(ye, 26, 12.5, "fort"), ce, 1, 255)

	local wt = xe - 16 - (x + 72)
	T(Tronq(l.nom, "gras", 17, wt), "gras", 17, x + 72, y + h / 2 - 4, TH.texte, 0, 255)
	local sous = (sv > 0.5 and l.raisonTxt) or l.sous
	T(Tronq(sous, "moyen", 13, wt), "moyen", 13, x + 72, y + h / 2 + 17, TH.texte, 0, D.T3)
end

local function lieux()
	local x, y, w = 28, CY + 6, LF - 56
	Label("Lieux des casses", x + 4, y + 26)
	local wl = D.LargeurCapitales("Lieux des casses", 12, 0.12) / KK
	T(S.lieuxSous or "", "moyen", 13, x + 4 + wl + 12, y + 26, TH.texte, 0, D.T3)
	if S.droits.poser then
		Bouton("poser", x + w - 236, y - 4, 236, 42, "Poser un lieu ici", "plein", true, S.modale == nil and S.NouveauLieu or nil, nil, 15)
	end
	local ly = y + 52
	local lh = HF - 62 - ly
	local rh = 82
	local n = #S.lignes
	local v, max = debutListe("lieux", x, ly, w - 14, lh, math.max(0, n * rh - 10))
	for i, l in ipairs(S.lignes) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly and ry < ly + lh then ligneLieu(l, x, ry, w - 14, rh - 10, ly, lh) end
	end
	finListe(x, ly, w - 14, lh, v, max)
	if n == 0 then
		Icone("repere", LF / 2 - 18, ly + 92, 36, TH.texte, 0.3)
		T("Aucun lieu de casse sur cette carte.", "gras", 18, LF / 2, ly + 164, TH.texte, 1, 255)
		T(S.droits.poser and "Place-toi à l'endroit voulu, puis « Poser un lieu ici »." or "Un Responsable les pose avec cet outil.",
			"moyen", 14.5, LF / 2, ly + 192, TH.texte, 1, D.T2)
	end
end




local function couperTexte(texte, w, css)
	local lignes = D.Couper(texte, "moyen", css, px(w))
	local l1, l2 = lignes[1], lignes[2]
	if lignes[3] then l2 = D.Tronquer(lignes[2] .. " " .. lignes[3], "moyen", css, px(w)) end
	return l1, l2
end

local function carteGuerre(g, x, y, w, h, ly, lh)
	local entier = y >= ly - 1 and y + h <= ly + lh + 1
	Verre(x, y, w, h, 16, 10, 26)

	local mid = x + w / 2
	local wsa, wsb = L(g.sa, "titre", 22), L(g.sb, "titre", 22)
	T(g.sa, "titre", 22, mid - 14, y + 38, TH.texte, 2, 255)
	T(TIRET, "titre", 16, mid, y + 36, TH.texte, 1, D.T3)
	T(g.sb, "titre", 22, mid + 14, y + 38, TH.texte, 0, 255)
	T(Tronq(g.a, "gras", 16.5, mid - 14 - wsa - 16 - (x + 18)), "gras", 16.5, x + 18, y + 37, g.ca, 0, 255)
	T(Tronq(g.b, "gras", 16.5, (x + w - 18) - (mid + 14 + wsb + 16)), "gras", 16.5, x + w - 18, y + 37, g.cb, 2, 255)

	local duree = math.max(1, g.fin - (g.debut or (g.fin - C.Guerre.Duree)))
	Jauge(x + 18, y + 50, w - 36, 4, math.Clamp(1 - (g.fin - CurTime()) / duree, 0, 1), TH.accent, 170, 16, true)

	if g.k ~= KK then
		g.k = KK
		local r = g.raison ~= "" and ("«" .. NBSP .. g.raison .. NBSP .. "»") or "Sans raison écrite."
		g.l1, g.l2 = couperTexte(r, w - 36, 13.5)
	end
	if g.l1 then T(g.l1, "moyen", 13.5, x + 18, y + 76, TH.texte, 0, D.T2) end
	if g.l2 then T(g.l2, "moyen", 13.5, x + 18, y + 94, TH.texte, 0, D.T2) end

	local by = y + h - 14 - 34
	T(Tronq(g.bas or g.parTxt, "fort", 12.5, w - 36 - 118 - 12), "fort", 12.5, x + 18, milieu(by, 34, 12.5, "fort"), TH.texte, 0, D.T3)
	Bouton(g.cleArret, x + w - 18 - 118, by, 118, 34, "Arrêter", "danger", true,
		(entier and S.modale == nil) and demanderArretGuerre or nil, g, 13.5)
end

local function carteCasse(c, x, y, w, h)
	Verre(x, y, w, h, 16, 10, 26)
	Tuile(x + 18, y + 18, 44, c.icone)
	T(Tronq(c.lieu, "gras", 18, w - 18 - 74), "gras", 18, x + 74, y + 38, TH.texte, 0, 255)
	T(Tronq(c.sousTxt, "moyen", 13, w - 18 - 74), "moyen", 13, x + 74, y + 58, TH.texte, 0, D.T3)

	local cp, ap = TH.texte, D.T1
	if c.phase == "tenue" then
		cp, ap = (c.conteste or c.bloque) and AMBRE or (c.ct or TH.texte), 255
	elseif c.phase == "fini" then
		cp, ap = VERT, 255
	end
	T(Tronq(c.phaseTxt, "fort", 14.5, w - 36), "fort", 14.5, x + 18, y + 98, cp, 0, ap)
	if c.phase == "tenue" or c.phase == "fini" then
		local prog = math.min(c.tenir, c.prog + math.max(0, CurTime() - c.maj) * c.vitesse)
		Jauge(x + 18, y + 112, w - 36, 8, prog / c.tenir, (c.conteste or c.bloque) and AMBRE or (c.ct or TH.accent), 255, 22)
		T(c.progTxt or "", "fort", 12.5, x + w - 18, y + 140, TH.texte, 2, D.T2)
	end

	Label("Familles", x + 18, y + 172)
	if c.k ~= KK then
		c.k = KK
		c.f1, c.f2 = couperTexte(c.familles, w - 36, 13.5)
	end
	if c.f1 then T(c.f1, "moyen", 13.5, x + 18, y + 194, TH.texte, 0, D.T2) end
	if c.f2 then T(c.f2, "moyen", 13.5, x + 18, y + 212, TH.texte, 0, D.T2) end
	T(c.finTxt or "", "fort", 12.5, x + 18, y + 244, TH.texte, 0, D.T3)
	local fini = c.phase == "fini" or c.phase == "annule"
	Bouton("annuler_casse", x + 18, y + h - 18 - 42, w - 36, 42, fini and "Retirer le décor" or "Annuler le casse", "danger",
		true, S.modale == nil and demanderAnnulation or nil, c, 14.5)
end

local function enCours()
	local gx, gy, gw = 28, CY + 6, 640
	local gh = HF - 62 - gy

	Panneau(gx, gy, gw, gh)
	Label("Guerres en cours", gx + 24, gy + 34)
	T(S.nGuerresTxt or "0", "titre", 13, gx + gw - 24, gy + 34, TH.texte, 2, D.T2)
	local ly, lh, rh = gy + 52, gh - 52 - 16, 156
	local v, max = debutListe("guerres", gx + 16, ly, gw - 32 - 10, lh, math.max(0, #S.guerres * rh - 10))
	for i, g in ipairs(S.guerres) do
		local ry = ly + (i - 1) * rh - v
		if ry + rh > ly and ry < ly + lh then carteGuerre(g, gx + 16, ry, gw - 32 - 10, rh - 10, ly, lh) end
	end
	finListe(gx + 16, ly, gw - 32 - 10, lh, v, max)
	if #S.guerres == 0 then
		Icone("guerre", gx + gw / 2 - 18, gy + 180, 36, TH.texte, 0.3)
		T("Aucune guerre en cours.", "gras", 17, gx + gw / 2, gy + 248, TH.texte, 1, 255)
		T("Elles se déclarent dans la tablette des familles.", "moyen", 14, gx + gw / 2, gy + 274, TH.texte, 1, D.T3)
	end

	local cx = gx + gw + 16
	local cw = LF - 28 - cx
	Panneau(cx, gy, cw, gh)
	Label("Casse en cours", cx + 24, gy + 34)
	if S.casse then
		carteCasse(S.casse, cx + 16, gy + 52, cw - 32, 340)
	else
		Icone("horloge", cx + cw / 2 - 18, gy + 180, 36, TH.texte, 0.3)
		T("Aucun casse en cours.", "gras", 17, cx + cw / 2, gy + 248, TH.texte, 1, 255)
		if S.prochainTxt then
			if S.prochainK ~= KK or not S.prochainLignes then
				S.prochainK = KK
				S.prochainLignes = D.Couper(S.prochainTxt, "moyen", 14, px(cw - 64))
			end
			for i, l in ipairs(S.prochainLignes) do
				if i > 3 then break end
				T(l, "moyen", 14, cx + cw / 2, gy + 274 + (i - 1) * 20, TH.texte, 1, D.T3)
			end
		end
	end
end



local function pied()
	local r = S.retour
	if r and RealTime() - r.t < 6 then
		local c = r.ok and VERT or ROUGE_CLAIR
		local w = L(r.texte, "fort", 14)
		local x0 = (LF - w - 22) / 2
		Icone(r.ok and "coche" or "alerte", x0, HF - 40, 16, c, 255)
		T(r.texte, "fort", 14, x0 + 22, HF - 27, c, 0, 255)
		return
	end
	local txt = S.onglet == "encours" and PIED_ENCOURS or (S.droits.poser and PIED_LIEUX or PIED_LECTURE)
	T(txt, "moyen", 13.5, LF / 2, HF - 27, TH.texte, 1, D.T3)
end



local majFantome

local function poserRayon(v)
	local f = S.form
	if not f then return end
	local mn, mx = C.Casse.RayonMin, C.Casse.RayonMax
	v = math.Clamp(mn + math.floor((v - mn) / PAS_RAYON + 0.5) * PAS_RAYON, mn, mx)
	if v == f.rayon and f.rayonTxt then return end
	f.rayon = v
	f.rayonTxt = v .. NBSP .. "u · " .. math.floor(v * METRES + 0.5) .. NBSP .. "m"
end

local function commencerGlisse() S.glisse = true end

local function choisirScenario(cle)
	local f = S.form
	if not f or not C.Scenarios[cle] then return end
	f.scenario = cle
	f.indication = "Laissé vide : «" .. NBSP .. (C.Scenarios[cle].lieu or "Lieu") .. NBSP .. "»"
	if majFantome then majFantome(cle) end
end

local function aucunePropriete()
	local f = S.form
	if not f then return end
	f.prop, f.propNom, f.propTxt = 0, nil, nil
end

local function allerFormulaire()
	local f = S.form
	if f and f.id then envoyer(OP.STAFF_LIEU_ALLER, { id = f.id }) end
end

local function curseur(x, y, w)
	local f = S.form
	local mn, mx = C.Casse.RayonMin, C.Casse.RayonMax
	if S.glisse then
		if input.IsMouseDown(MOUSE_LEFT) then
			poserRayon(mn + math.Clamp((gui.MouseX() - ex(x)) / px(w), 0, 1) * (mx - mn))
		else
			S.glisse = false
		end
	end
	local frac = math.Clamp((f.rayon - mn) / (mx - mn), 0, 1)
	Jauge(x, y + 9, w, 6, frac, TH.accent, 255, 26, true)
	local s = math.max(Z:Survol("p_curseur"), S.glisse and 1 or 0)
	local kx = x + w * frac
	D.Lueur(ex(kx), ey(y + 12), px(46), px(46), TH.lueur, 46 * s)
	D.Ombre(ex(kx - 11), ey(y + 1), px(22), px(22), 11, 90, 2)
	Boite(kx - 11, y + 1, 22, 22, 11, TH.texte, 255)
	Zone("p_curseur", x - 12, y - 4, w + 24, 32, commencerGlisse)
	S.curseurX, S.curseurY, S.curseurW = x, y, w
end

local function formulaire(maint)
	local f = S.form
	if not f then return end

	Tuile(24, 22, 44, "repere")
	Cap(f.id and "Modifier le lieu" or "Nouveau lieu", 17, 82, 43, TH.texte, 0.06, 0, 255)
	T(Tronq(f.sousTitre or "", "fort", 13, LP - 82 - 72), "fort", 13, 82, 63, TH.texte, 0, D.T2)
	local s = Z:Survol("p_fermer")
	Boite(LP - 24 - 36, 26, 36, 36, 18, TH.verre, 12 + 18 * s)
	Filet(LP - 24 - 36, 26, 36, 36, 18, TH.filet, 34 + 34 * s)
	croix(LP - 24 - 18, 44, 12, TH.texte, D.T2 + (235 - D.T2) * s)
	Zone("p_fermer", LP - 24 - 36, 26, 36, 36, S.AnnulerPanneau)
	Rect(24, 84, LP - 48, 1, TH.filet, 14)


	Label("Nom du lieu", 24, 112)
	local c = champ("nom", 24, 122, LP - 48, 42)
	indication(c, f.indication or "", 24, 122, 42)


	Label("Scénario", 24, 194)
	local tw = (LP - 48 - 10) / 2
	for i, cle in ipairs(C.OrdreScenarios) do
		local sc = C.Scenarios[cle]
		if sc then
			local tx, ty = 24 + ((i - 1) % 2) * (tw + 10), 206 + math.floor((i - 1) / 2) * 68
			local choisi = f.scenario == cle
			local id = IDS_SCN[cle] or cle
			local sv = Z:Survol(id)
			if choisi then
				Boite(tx, ty, tw, 60, 14, TH.accent, 40)
				Filet(tx, ty, tw, 60, 14, TH.accent, 150)
			else
				Boite(tx, ty, tw, 60, 14, TH.verre, 10 + 8 * sv)
				Filet(tx, ty, tw, 60, 14, TH.filet, 26 + 20 * sv)
			end
			Icone(ICONES_SCN[cle] or "casse", tx + 14, ty + 19, 22, TH.texte, choisi and 255 or D.T2)
			T(Tronq(sc.nom, "gras", 14.5, tw - 58), "gras", 14.5, tx + 46, ty + 27, TH.texte, 0, choisi and 255 or D.T1)
			T(Tronq(sc.lieu or "", "moyen", 12.5, tw - 58), "moyen", 12.5, tx + 46, ty + 46, TH.texte, 0, D.T3)
			Zone(id, tx, ty, tw, 60, choisirScenario, cle)
		end
	end


	Label("Zone à tenir", 24, 366)
	T(f.rayonTxt or "", "titre", 14, LP - 24, 366, TH.texte, 2, 255)
	curseur(24, 378, LP - 48)
	T(Tronq("L'anneau au sol montre la zone.", "moyen", 12.5, LP - 48), "moyen", 12.5, 24, 424, TH.texte, 0, D.T3)


	Label("Place", 24, 458)
	T(Tronq(f.placeTxt or "", "fort", 13.5, LP - 48 - 150 - 12), "fort", 13.5, 24, milieu(470, 34, 13.5, "fort"),
		f.loin and ROUGE_CLAIR or TH.texte, 0, f.loin and 255 or D.T1)
	if f.loin then
		Bouton("p_aller", LP - 24 - 150, 470, 150, 34, "Y aller", "verre", true, allerFormulaire, nil, 13.5)
	else
		Bouton("p_deplacer", LP - 24 - 150, 470, 150, 34, f.pos and "Déplacer ici" or "Poser ici", "verre", true, S.Placer, nil, 13.5)
	end


	Label("Propriété liée", 24, 536)
	local bw = 162
	if f.prop > 0 then
		local wNom = LP - 48 - bw - 8 - 86 - 12
		T(Tronq(f.propTxt or "", "gras", 15, wNom), "gras", 15, 24, milieu(548, 34, 15, "gras"), TH.texte, 0, 255)
		Bouton("p_aucune", LP - 24 - bw - 8 - 86, 548, 86, 34, "Aucune", "discret", true, aucunePropriete, nil, 13.5)
	else
		T("Aucune propriété", "moyen", 14, 24, milieu(548, 34, 14, "moyen"), TH.texte, 0, D.T3)
	end
	Bouton("p_porte", LP - 24 - bw, 548, bw, 34, "Viser une porte", "verre", true, S.ViserPorte, nil, 13.5)
	T(Tronq("Achetée, elle écarte le lieu du tirage.", "moyen", 12.5, LP - 48), "moyen", 12.5, 24, 604, TH.texte, 0, D.T3)


	local r = S.retour
	if r and RealTime() - r.t < 6 then
		local cr = r.ok and VERT or ROUGE_CLAIR
		Icone(r.ok and "coche" or "alerte", 24, 619, 15, cr, 255)
		T(Tronq(r.texte, "fort", 13.5, LP - 48 - 22), "fort", 13.5, 46, 632, cr, 0, 255)
	end
	local attente = S.envoyeA ~= nil and RealTime() - S.envoyeA < 2
	local pret = f.pos ~= nil and not f.loin and not attente
	Bouton("p_annuler", 24, HP - 24 - 44, 140, 44, "Annuler", "verre", true, S.AnnulerPanneau, nil, 15)
	Bouton("p_ok", 24 + 140 + 12, HP - 24 - 44, LP - 48 - 152, 44, attente and "Envoi…" or (f.id and "Enregistrer" or "Poser le lieu"),
		"plein", pret, S.Enregistrer, nil, 15)
end



local TRACE_SORTIE = {}
local TRACE = { start = Vector(0, 0, 0), endpos = Vector(0, 0, 0), mask = MASK_SOLID_BRUSHONLY, output = TRACE_SORTIE }
local TRAIT_SORTIE = {}
local TRAIT = { start = Vector(0, 0, 0), endpos = Vector(0, 0, 0), mask = MASK_SOLID_BRUSHONLY, output = TRAIT_SORTIE }
local RAISON_VIDE = "Vise le sol, devant toi"
local RAISON_SOL = "Vise le sol : pas un mur ni un plafond"
local RAISON_LOIN = "Trop loin : 200 u au plus, approche-toi"
local RAISON_PLACE = "Pas la place pour ce décor : écarte-le ou tourne-le"


local function empreinte(cle)
	local info = G.ScenariosInfo and G.ScenariosInfo[cle]
	local e = info and info.empreinte
	if not istable(e) then return nil end
	local mins, maxs = e.mins or e[1], e.maxs or e[2]
	if isvector(mins) and isvector(maxs) then return mins, maxs end
	return nil
end


local function trait(ax, ay, az, bx, by, bz)
	TRAIT.start:SetUnpacked(ax, ay, az)
	TRAIT.endpos:SetUnpacked(bx, by, bz)
	util.TraceLine(TRAIT)
	return TRAIT_SORTIE.Hit == true or TRAIT_SORTIE.StartSolid == true
end




local placeCache = { x = 0, y = 0, z = 0, yaw = 0, cle = nil, t = 0, libre = true }
local function placeLibre(pos, yaw, cle)
	local sol = SOL_SCN[cle]
	local mins, maxs = empreinte(cle)
	if not sol or not mins then return true end
	local c = placeCache
	local maint = RealTime()
	if c.cle == cle and c.yaw == yaw and maint - c.t < 0.1 and math.abs(c.x - pos.x) + math.abs(c.y - pos.y) + math.abs(c.z - pos.z) < 3 then
		return c.libre
	end
	c.x, c.y, c.z, c.yaw, c.cle, c.t = pos.x, pos.y, pos.z, yaw, cle, maint
	c.libre = false
	local cs, sn = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
	local px0, py0 = pos.x, pos.y
	local ax, ay = px0 + mins.x * cs - mins.y * sn, py0 + mins.x * sn + mins.y * cs
	local bx, by = px0 + maxs.x * cs - mins.y * sn, py0 + maxs.x * sn + mins.y * cs
	local cx, cy = px0 + maxs.x * cs - maxs.y * sn, py0 + maxs.x * sn + maxs.y * cs
	local dx, dy = px0 + mins.x * cs - maxs.y * sn, py0 + mins.x * sn + maxs.y * cs
	local z0, z1 = pos.z + mins.z + 8, pos.z + maxs.z - 2
	for n = 0, 2 do
		local z = n == 0 and z0 or (n == 1 and (z0 + z1) / 2 or z1)
		if trait(ax, ay, z, bx, by, z) or trait(bx, by, z, cx, cy, z) or trait(cx, cy, z, dx, dy, z)
			or trait(dx, dy, z, ax, ay, z) or trait(ax, ay, z, cx, cy, z) or trait(bx, by, z, dx, dy, z) then
			return false
		end
	end
	for i = 0, 2 do
		for j = 0, 2 do
			local lx, ly = Lerp(i / 2, mins.x + 2, maxs.x - 2), Lerp(j / 2, mins.y + 2, maxs.y - 2)
			local wx, wy = px0 + lx * cs - ly * sn, py0 + lx * sn + ly * cs
			if trait(wx, wy, z1, wx, wy, z0) then return false end
		end
	end
	local zh, zb = pos.z + mins.z + 20, pos.z + mins.z - sol
	for n = 1, 5 do
		local lx = n == 5 and (mins.x + maxs.x) / 2 or ((n == 1 or n == 4) and mins.x + 4 or maxs.x - 4)
		local ly = n == 5 and (mins.y + maxs.y) / 2 or ((n == 1 or n == 2) and mins.y + 4 or maxs.y - 4)
		local wx, wy = px0 + lx * cs - ly * sn, py0 + lx * sn + ly * cs
		if not trait(wx, wy, zh, wx, wy, zb) then return false end
	end
	c.libre = true
	return true
end

local function viser()
	local V = S.vise
	local p = LocalPlayer()
	if not IsValid(p) then V.ok, V.valide = false, false return end
	local oeil, dir = EyePos(), EyeVector()
	TRACE.start:SetUnpacked(oeil.x, oeil.y, oeil.z)
	TRACE.endpos:SetUnpacked(oeil.x + dir.x * 420, oeil.y + dir.y * 420, oeil.z + dir.z * 420)
	TRACE.filter = p
	util.TraceLine(TRACE)
	local tr = TRACE_SORTIE
	if not tr.Hit or tr.HitSky then V.ok, V.valide, V.raison = false, false, RAISON_VIDE return end
	V.ok = true
	local hp = tr.HitPos
	V.pos:SetUnpacked(hp.x, hp.y, hp.z)
	if tr.HitNormal.z < 0.7 then V.valide, V.raison = false, RAISON_SOL return end
	if V.pos:DistToSqr(p:GetPos()) > (PORTEE_POSE - 10) ^ 2 then V.valide, V.raison = false, RAISON_LOIN return end
	if S.form and not placeLibre(V.pos, S.yaw or 0, S.form.scenario) then V.valide, V.raison = false, RAISON_PLACE return end
	V.valide, V.raison = true, nil
end

majFantome = function(cle)
	local F = S.fantome
	local info = G.ScenariosInfo and G.ScenariosInfo[cle]
	local fa = info and info.fantome
	if istable(fa) and istable(fa[1]) then fa = fa[1] end
	local modele = istable(fa) and (fa.modele or fa[1]) or nil
	if not isstring(modele) then modele = nil end
	if F.modele == modele and (modele == nil or IsValid(F.ent)) then return end
	if IsValid(F.ent) then F.ent:Remove() end
	F.ent, F.modele = nil, modele
	if modele and util.IsValidModel(modele) then
		local e = ClientsideModel(modele, RENDERGROUP_TRANSLUCENT)
		if IsValid(e) then
			e:SetNoDraw(true)

			local s = tonumber(fa.echelle)
			if s and s > 0 and s ~= 1 then e:SetModelScale(s, 0) end
			F.ent = e
		end
	end
end

local function retirerFantome()
	local F = S.fantome
	if IsValid(F.ent) then F.ent:Remove() end
	F.ent, F.modele = nil, nil
end

local PG, AG, PF = Vector(0, 0, 0), Angle(0, 0, 0), Vector(0, 0, 0)



local function dessinerFantome(pos, yaw, valide, cle)
	local c = valide and COUL_OK or COUL_KO
	local info = G.ScenariosInfo and G.ScenariosInfo[cle]
	local fa = info and info.fantome
	if istable(fa) and istable(fa[1]) then fa = fa[1] end
	local F = S.fantome
	if IsValid(F.ent) and istable(fa) then
		local dec, ang = fa.decalage, fa.angle
		local cs, sn = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
		local dx, dy, dz = isvector(dec) and dec.x or 0, isvector(dec) and dec.y or 0, isvector(dec) and dec.z or 0
		PG:SetUnpacked(pos.x + dx * cs - dy * sn, pos.y + dx * sn + dy * cs, pos.z + dz)
		AG:SetUnpacked(isangle(ang) and ang.p or 0, (isangle(ang) and ang.y or 0) + yaw, isangle(ang) and ang.r or 0)
		local e = F.ent
		e:SetRenderOrigin(PG)
		e:SetRenderAngles(AG)
		e:SetupBones()
		render.SuppressEngineLighting(true)
		render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
		render.SetBlend(0.42)
		e:DrawModel()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		render.SuppressEngineLighting(false)
	else
		local mins, maxs = empreinte(cle)
		mins, maxs = mins or MINS_DEFAUT, maxs or MAXS_DEFAUT
		PG:SetUnpacked(pos.x, pos.y, pos.z)
		AG:SetUnpacked(0, yaw, 0)
		COUL_BOITE.r, COUL_BOITE.g, COUL_BOITE.b = c.r, c.g, c.b
		COUL_ARETE.r, COUL_ARETE.g, COUL_ARETE.b = c.r, c.g, c.b
		render.SetColorMaterial()
		render.DrawBox(PG, AG, mins, maxs, COUL_BOITE)
		render.DrawWireframeBox(PG, AG, mins, maxs, COUL_ARETE, true)
	end

	PG:SetUnpacked(pos.x, pos.y, pos.z + 4)
	PF:SetUnpacked(pos.x + math.cos(math.rad(yaw)) * 70, pos.y + math.sin(math.rad(yaw)) * 70, pos.z + 4)
	COUL_ARETE.r, COUL_ARETE.g, COUL_ARETE.b = c.r, c.g, c.b
	render.SetColorMaterial()
	render.DrawLine(PG, PF, COUL_ARETE, true)
end

local erreurMondeA = -100
local function dessinerMonde(profondeur, ciel)
	if profondeur or ciel then return end
	local f = S.form
	if not f then return end
	local pos, yaw, valide
	if S.mode == "placement" then
		viser()
		if not S.vise.ok then return end
		pos, yaw, valide = S.vise.pos, S.yaw or 0, S.vise.valide
	elseif f.pos then
		pos, yaw, valide = f.pos, f.yaw or 0, true
	else
		return
	end
	local ok, err = pcall(dessinerFantome, pos, yaw, valide, f.scenario)
	if not ok then
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		render.SuppressEngineLighting(false)
		if RealTime() - erreurMondeA > 10 then
			erreurMondeA = RealTime()
			ErrorNoHalt("[Kaven Gangs] aperçu du lieu : " .. tostring(err) .. "\n")
		end
	end
	if anneau then
		anneau:Maj(f.rayon or C.Casse.RayonDefaut, valide and COUL_OK or COUL_KO, 170, 70)
		anneau:Dessiner(pos)
	end
end



local AIDE_PLACEMENT = { { "Clic gauche", "poser" }, { "Molette", "tourner" }, { "Maj", "pas de 1°" }, { "Clic droit", "annuler" } }
local AIDE_PORTE = { { "E", "lier la porte visée" }, { "Clic droit", "revenir" } }

local function majTitreGeste()
	local f = S.form
	local sc = f and C.Scenarios[f.scenario] or {}
	S.titreGeste = (sc.nom or "Le lieu") .. " · orienté " .. math.floor(((S.yaw or 0) % 360) + 0.5) .. "°"
end

local function tourner(sens)
	S.yaw = math.NormalizeAngle((S.yaw or 0) + sens * (input.IsShiftDown() and 1 or 15))
	majTitreGeste()
	D.Son("survol")
end


local function porteVisee()
	local p = LocalPlayer()
	if not IsValid(p) then return nil end
	local tr = p:GetEyeTrace()
	local e = tr.Entity
	if not IsValid(e) or tr.HitPos:DistToSqr(p:EyePos()) > PORTEE_PORTE * PORTEE_PORTE then return nil end
	if e.isDoor and e:isDoor() then return e end
	local cl = e:GetClass()
	if cl == "prop_door_rotating" or cl == "func_door" or cl == "func_door_rotating" then return e end
	return nil
end

local function aide()
	local maint = RealTime()
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then

		if not S.arretPrevu then
			S.arretPrevu = true
			timer.Simple(0, function() S.arretPrevu = nil S.Fermer() end)
		end
		return
	end
	if gui.IsGameUIVisible() then return end
	local k = D.k
	local avantT, avantF = D.T, D.Fondu
	D.PoserTheme(TH)
	KK = k
	local liste = S.mode == "porte" and AIDE_PORTE or AIDE_PLACEMENT
	local total = 0
	for i, a in ipairs(liste) do
		total = total + D.LargeurTouche(a[1], 12, 24) / k + 8 + L(a[2], "fort", 13.5) + (i > 1 and 24 or 0)
	end
	local W, Hh = math.max(total + 56, 470), 84
	local w, h = math.floor(W * k + 0.5), math.floor(Hh * k + 0.5)
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(ScrH() - (130 + Hh) * k + 0.5)
	local Zs = KAVEN and KAVEN.Zones

	if Zs and isfunction(Zs.Sous) then y = math.min(Zs.Sous("kvn_gangs_staff", x, y, w, h, C.Hud.RangZone + 1, math.floor(8 * k)), ScrH() - h) end
	if Zs and isfunction(Zs.Poser) then Zs.Poser("kvn_gangs_staff", x, y, w, h, C.Hud.RangZone + 1) end
	X0, Y0 = x, y
	D.Fondu = D.Sortie((maint - (S.gesteA or 0)) / 0.25)
	D.Ombre(ex(0), ey(0), px(W), px(Hh), 20, 120, 6)
	Boite(0, 0, W, Hh, 20, SOMBRE, 216)
	Filet(0, 0, W, Hh, 20, TH.filet, 46)


	local titre, c = nil, TH.texte
	if S.mode == "placement" then
		local V = S.vise
		if V.ok and V.valide then
			titre = S.titreGeste or ""
		else
			titre, c = V.raison or RAISON_VIDE, ROUGE_CLAIR
		end
	else
		if S.porteErreur and maint - (S.porteErreurA or 0) < 3 then
			titre, c = S.porteErreur, ROUGE_CLAIR
		elseif S.porteAttente and maint - S.porteAttente < 3 then
			titre = "Recherche de la propriété…"
		elseif porteVisee() then
			titre, c = "Porte visée : E pour la lier au lieu", COUL_OK
		else
			titre = "Vise une porte de la propriété, de près"
		end
	end
	T(titre, "gras", 15.5, W / 2, 33, c, 1, 255)


	local xt = (W - total) / 2
	for i, a in ipairs(liste) do
		if i > 1 then xt = xt + 24 end
		local wk = D.Touche(a[1], ex(xt), ey(47), 12, 24, false, 255) / k
		xt = xt + wk + 8
		xt = xt + T(a[2], "fort", 13.5, xt, 64, TH.texte, 0, D.T2)
	end
	D.Fondu = avantF
	D.PoserTheme(avantT)
end

local function differer(f) timer.Simple(0, f) end



local function touches(ply, bind, presse)
	if not presse or not isstring(bind) then return end
	if S.mode ~= "placement" and S.mode ~= "porte" then return end
	if string.find(bind, "+attack2", 1, true) then
		differer(S.AnnulerGeste)
		return true
	end
	if string.find(bind, "+attack", 1, true) then
		if S.mode == "placement" then differer(S.ValiderPlacement) end
		return true
	end
	if S.mode == "placement" then
		if string.find(bind, "invprev", 1, true) then tourner(1) return true end
		if string.find(bind, "invnext", 1, true) then tourner(-1) return true end
	elseif string.find(bind, "+use", 1, true) then
		differer(S.DemanderPorte)
		return true
	end
end



local gestesPoses, mondePose = false, false

local function poserGestes(oui)
	if oui == gestesPoses then return end
	gestesPoses = oui
	if oui then
		hook.Add("PlayerBindPress", "KvnGangs_Staff", function(ply, bind, presse) return touches(ply, bind, presse) end)
		hook.Add("HUDPaint", "KvnGangs_Staff", function() aide() end)
	else
		hook.Remove("PlayerBindPress", "KvnGangs_Staff")
		hook.Remove("HUDPaint", "KvnGangs_Staff")
	end
end

local function poserMonde(oui)
	if oui == mondePose then return end
	mondePose = oui
	if oui then
		hook.Add("PostDrawTranslucentRenderables", "KvnGangs_Staff", function(p, c) dessinerMonde(p, c) end)
	else
		hook.Remove("PostDrawTranslucentRenderables", "KvnGangs_Staff")
		if anneau then anneau:Vider() end
	end
end


hook.Remove("PlayerBindPress", "KvnGangs_Staff")
hook.Remove("HUDPaint", "KvnGangs_Staff")
hook.Remove("PostDrawTranslucentRenderables", "KvnGangs_Staff")



local function essai(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		render.SetScissorRect(0, 0, 0, 0, false)
		D.FinMasque()
		if not S.erreurDite then
			S.erreurDite = true
			ErrorNoHalt("[Kaven Gangs] outil du staff : " .. tostring(err) .. "\n")
		end
	end
end

local function peindreFenetre(w, h, maint, t, glisse)
	X0 = math.floor((w - LF * KK) / 2)
	Y0 = math.floor((h - HF * KK) / 2 + glisse * KK)
	D.Fondu = 1
	D.FlouMonde(w, h, t)
	surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, 0.36 * 255 * t)
	surface.DrawRect(0, 0, w, h)
	D.Fondu = t
	D.Image("vignette", -w * 0.1, -h * 0.1, w * 1.2, h * 1.2, VOILE, 0.55)
	D.Fenetre(ex(0), ey(0), px(LF), px(HF), TH, 28)
	essai(entete, maint)

	local ft = D.Sortie((maint - (S.tOnglet or 0)) / 0.16)
	D.Fondu = t * ft
	S.fondu = t * ft
	local y0 = Y0
	Y0 = Y0 + math.floor((1 - ft) * 8 * KK)
	if S.onglet == "encours" then essai(enCours) else essai(lieux) end
	Y0 = y0
	D.Fondu = t
	S.fondu = t
	essai(pied)

	if S.modale then
		Z.n = 0
		essai(dessinerModale, maint)
	end
end

local function peindrePanneau(w, h, maint, t, glisse)
	X0 = math.floor(w - (LP + 28) * KK + glisse * KK)
	Y0 = math.floor((h - HP * KK) / 2)
	D.Fondu = t
	S.fondu = t

	D.Degrade(w - (LP + 160) * KK, 0, (LP + 160) * KK, h, VOILE, 150, false, true)
	D.Fenetre(ex(0), ey(0), px(LP), px(HP), TH, 28)
	essai(formulaire, maint)
end

local function peindre(self, w, h)
	local maint = RealTime()
	if w ~= ScrW() or h ~= ScrH() then self:SetSize(ScrW(), ScrH()) end
	local t, glisse
	if S.fermeture then
		local f = math.Clamp((maint - S.fermeture) / 0.2, 0, 1)
		if f >= 1 then S.Detruire() return end
		t, glisse = 1 - f * f, 8 * f
	else
		t = D.Sortie((maint - (S.t0 or maint)) / 0.28)
		glisse = 14 * (1 - t)

		if maint >= (S.demandeA or 0) then
			S.demandeA = maint + 2.5
			envoyer(OP.STAFF_OUVRIR)
		end
		if maint >= (S.secondeA or 0) then
			S.secondeA = maint + 1
			rafraichir()
		end
		local p = LocalPlayer()
		if not IsValid(p) or not p:Alive() then S.Fermer() end
	end
	local avantT, avantF = D.T, D.Fondu
	KK = D.k
	D.PoserTheme(TH)
	Z:Debut()
	nAires = 0
	if S.mode == "panneau" then
		peindrePanneau(w, h, maint, t, glisse)
	else
		peindreFenetre(w, h, maint, t, glisse)
	end
	cacherChampsNonVus()
	D.Fondu = avantF
	D.PoserTheme(avantT)
	if not S.fermeture then Z:Fin(self) end
end

local function molette(delta)
	local mx, my = gui.MousePos()
	if S.mode == "panneau" and S.form and S.curseurX then
		if mx >= ex(S.curseurX - 12) and mx <= ex(S.curseurX + S.curseurW + 12) and my >= ey(S.curseurY - 8) and my <= ey(S.curseurY + 32) then
			poserRayon(S.form.rayon + delta * PAS_RAYON)
			return true
		end
	end
	if S.modale then return end
	for i = 1, nAires do
		local a = aires[i]
		if mx >= a.x and mx <= a.x + a.w and my >= a.y and my <= a.y + a.h then
			defilCible[a.id] = math.Clamp((defilCible[a.id] or 0) - delta * 46, 0, a.max)
			return true
		end
	end
end


local function echap()
	local maint = RealTime()
	if S.echapA and maint - S.echapA < 0.15 then return end
	S.echapA = maint
	if S.modale then fermerModale() return end
	if S.mode == "panneau" then S.AnnulerPanneau() return end
	S.Fermer()
end

local function detruirePanneau()
	if IsValid(S.panel) then S.panel:Remove() end
	S.panel = nil
	for cle, c in pairs(champs) do
		if IsValid(c) then c:Remove() end
		champs[cle] = nil
	end
	D.Fondu = 1
end

local function creerPanneau()
	detruirePanneau()

	local Menus = KAVEN and KAVEN.Menus
	if Menus then
		if isfunction(Menus.Enregistrer) then Menus.Enregistrer("kvn_gangs_staff", S.Ouvert, S.Fermer) end
		if isfunction(Menus.FermerAutres) then Menus.FermerAutres("kvn_gangs_staff") end
	end
	for id in pairs(defilCible) do defilCible[id], defilVu[id] = nil, nil end
	local p = vgui.Create("EditablePanel")
	p:SetPos(0, 0)
	p:SetSize(ScrW(), ScrH())
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)
	p.Paint = peindre
	p.OnMousePressed = function(self, code)
		if S.fermeture or code ~= MOUSE_LEFT then return end
		local f = vgui.GetKeyboardFocus()
		if IsValid(f) and f ~= self then f:KillFocus() self:RequestFocus() end
		Z:Clic()
	end
	p.OnMouseWheeled = function(_, delta) return molette(delta) end
	p.OnKeyCodePressed = function(_, code)
		if not S.fermeture and code == KEY_ESCAPE then echap() end
	end
	S.panel = p
	S.erreurDite = nil
	S.demandeA = RealTime() + 2.5
	creerChamp("nom", NOM_MAX, function(v) if S.form then S.form.nom = v end end)
	creerChamp("raison", RAISON_MAX, function(v)
		local m = S.modale
		if m then
			m.saisie = v
			m.pret = G.Longueur(G.Propre(v, RAISON_MAX)) >= RAISON_MIN
		end
	end, function() validerModale() end)
end





function S.AllerA(mode)
	S.mode = mode
	S.glisse = false
	if mode == "fenetre" or mode == "panneau" then
		poserGestes(false)
		if not IsValid(S.panel) or S.fermeture then
			S.fermeture = nil
			creerPanneau()
		end
		S.t0 = RealTime()
		if mode == "panneau" and S.form and IsValid(champs.nom) then champs.nom:SetText(S.form.nom or "") end
	else
		detruirePanneau()
		S.gesteA = RealTime()
		poserGestes(true)
	end
	local avecForm = S.form ~= nil and mode ~= "fenetre"
	poserMonde(avecForm)
	if avecForm then majFantome(S.form.scenario) else retirerFantome() end
	rafraichir()
end

function S.Ouvert() return IsValid(S.panel) and not S.fermeture end

function S.Onglet(cle)
	if S.onglet == cle then return end
	S.onglet, S.tOnglet = cle, RealTime()
end

function S.Ouvrir(onglet)
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return end
	if onglet == "lieux" or onglet == "encours" then S.onglet = onglet end
	if not S.onglet then S.onglet = S.droits.poser and "lieux" or "encours" end
	if S.mode == "fenetre" and S.Ouvert() then
		S.tOnglet = RealTime()
		return
	end
	S.form, S.modale, S.retour = nil, nil, nil
	S.tOnglet = 0
	S.AllerA("fenetre")
	D.Son("ouvrir")
end

function S.Fermer()
	S.modale, S.glisse = nil, false
	if S.mode == "placement" or S.mode == "porte" or not IsValid(S.panel) then
		S.Detruire()
		return
	end
	if S.fermeture then return end
	S.fermeture = RealTime()
	for _, c in pairs(champs) do
		if IsValid(c) and c:HasFocus() then c:KillFocus() end
	end
	S.panel:SetMouseInputEnabled(false)
	S.panel:SetKeyboardInputEnabled(false)
	poserMonde(false)
	retirerFantome()
	D.Son("fermer")
end

function S.Detruire()
	detruirePanneau()
	poserGestes(false)
	poserMonde(false)
	retirerFantome()
	S.mode, S.form, S.modale, S.fermeture, S.glisse = nil, nil, nil, nil, false
end

local function initForm(f)
	f.rayonTxt = nil
	poserRayon(f.rayon or C.Casse.RayonDefaut)
	choisirScenario(C.Scenarios[f.scenario] and f.scenario or (C.OrdreScenarios[1] or "remorque"))
	f.propTxt = f.prop > 0 and (f.propNom or ("Propriété " .. f.prop)) or nil
	f.sousTitre = f.id and (f.nom ~= "" and f.nom or ("Lieu " .. tostring(f.id))) or ("Sur " .. (S.carte or game.GetMap()))
end


function S.NouveauLieu()
	if not S.droits.poser then return end
	S.retour = nil
	S.form = { scenario = C.OrdreScenarios[1] or "remorque", rayon = C.Casse.RayonDefaut, prop = 0, nom = "" }
	initForm(S.form)
	S.Placer()
end


function S.EditerLieu(l)
	if not S.droits.poser or not istable(l) then return end
	S.retour = nil
	S.form = { id = l.id, nom = l.nom or "", scenario = l.scenario, rayon = l.rayon, prop = l.prop or 0, propNom = l.propNom,
		pos = l.pos and Vector(l.pos.x, l.pos.y, l.pos.z) or nil, yaw = l.yaw or 0, deplace = false }
	initForm(S.form)
	S.AllerA("panneau")
end


function S.Placer()
	local f = S.form
	if not f then return end
	if f.pos and f.yaw then
		S.yaw = f.yaw
	else
		local p = LocalPlayer()

		S.yaw = math.NormalizeAngle(math.Round(((IsValid(p) and p:EyeAngles().y or 0) + 180) / 15) * 15)
	end
	majTitreGeste()
	S.AllerA("placement")
end

function S.ValiderPlacement()
	if S.mode ~= "placement" or not S.form then return end
	local V = S.vise
	if not (V.ok and V.valide) then D.Son("erreur") return end
	local f = S.form
	f.pos = Vector(V.pos.x, V.pos.y, V.pos.z)
	f.yaw = S.yaw or 0
	f.deplace = true
	D.Son("ok")
	S.AllerA("panneau")
end

function S.ViserPorte()
	if not S.form then return end
	S.porteErreur, S.porteAttente = nil, nil
	S.AllerA("porte")
end

function S.DemanderPorte()
	if S.mode ~= "porte" then return end
	if S.porteAttente and RealTime() - S.porteAttente < 2 then return end
	local e = porteVisee()
	if not e then
		S.porteErreur, S.porteErreurA = "Ce n'est pas une porte (ou elle est trop loin)", RealTime()
		D.Son("erreur")
		return
	end
	S.porteErreur, S.porteAttente = nil, RealTime()
	envoyer(OP_PORTE_DEMANDE, { e = e:EntIndex() })
end

function S.AnnulerGeste()
	if S.mode == "placement" then
		if S.form and S.form.pos then S.AllerA("panneau") else S.form = nil S.AllerA("fenetre") end
	elseif S.mode == "porte" then
		S.AllerA("panneau")
	end
end

function S.AnnulerPanneau()
	S.form, S.retour, S.envoyeA = nil, nil, nil
	S.AllerA("fenetre")
end

function S.Enregistrer()
	local f = S.form
	if not f or not f.pos or f.loin then return end
	local d = { nom = G.Propre(f.nom, NOM_MAX), scenario = f.scenario, rayon = f.rayon, prop = f.prop or 0 }
	if f.id ~= nil then d.id = f.id end

	if f.deplace or f.id == nil then
		d.pos = { f.pos.x, f.pos.y, f.pos.z }
		d.ang = { 0, f.yaw or 0, 0 }
	end
	S.retour = nil
	S.envoyeA = RealTime()
	envoyer(OP.STAFF_LIEU_POSER, d)
end





hook.Add("OnPauseMenuShow", "KvnGangs_Staff", function()
	if S.mode == "placement" or S.mode == "porte" then
		differer(S.AnnulerGeste)
		return false
	end
	if S.Ouvert() then
		echap()
		return false
	end
	if S.echapA and RealTime() - S.echapA < 0.15 then return false end
end)




G.Recevoir[OP.STAFF] = function(t)
	preparer(t)
	local r = istable(t.retour) and t.retour or nil
	if r then
		S.retour = { ok = r.ok == true, texte = G.Propre(r.texte, 160), t = RealTime() }
		S.envoyeA = nil
		D.Son(S.retour.ok and "ok" or "erreur")
		if S.retour.ok and r.action == "poser" and S.mode == "panneau" then
			S.form = nil
			S.AllerA("fenetre")
		end
	end
	if not S.droits.voir and S.mode then
		S.Fermer()
		return
	end
	if t.ouvrir then S.Ouvrir(t.onglet) end
end


G.Recevoir[OP_PORTE_REPONSE] = function(t)
	S.porteAttente = nil
	if S.mode ~= "porte" or not S.form then return end
	local rang = tonumber(t.rang)
	if rang and rang > 0 then
		local f = S.form
		f.prop = math.floor(rang)
		f.propNom = G.Propre(t.nom, 60)
		f.propTxt = f.propNom ~= "" and f.propNom or ("Propriété " .. f.prop)
		D.Son("ok")
		S.AllerA("panneau")
	else
		S.porteErreur = isstring(t.texte) and G.Propre(t.texte, 90) or "Cette porte n'appartient à aucune propriété"
		S.porteErreurA = RealTime()
		D.Son("erreur")
	end
end


concommand.Add("kvn_casses", function(_, _, args)
	local a = args and args[1] and string.lower(args[1]) or ""
	local onglet = (a == "guerres" or a == "encours" or a == "en_cours") and "encours" or nil
	envoyer(OP.STAFF_OUVRIR, { ouvrir = true, onglet = onglet })
end)



local POLICES = { { "titre", 20 }, { "fort", 14 }, { "gras", 15.5 }, { "titre", 11.5 }, { "fort", 13 }, { "titre", 12 },
	{ "moyen", 13 }, { "gras", 17 }, { "fort", 12.5 }, { "titre", 15 }, { "titre", 13.5 }, { "gras", 18 },
	{ "moyen", 14.5 }, { "titre", 22 }, { "titre", 16 }, { "moyen", 13.5 }, { "fort", 14.5 }, { "gras", 20 },
	{ "moyen", 15 }, { "titre", 17 }, { "gras", 14.5 }, { "moyen", 12.5 }, { "titre", 14 }, { "gras", 15 },
	{ "moyen", 14 }, { "fort", 13.5 }, { "titre", 14.5 } }
hook.Add("InitPostEntity", "KvnGangs_StaffPolices", function()
	timer.Simple(20, function()
		local p = LocalPlayer()
		if not (IsValid(p) and C.PeutSuperviser(p)) then return end
		local i = 0
		timer.Create("KvnGangs_StaffPolices", 0.05, #POLICES, function()
			i = i + 1
			local f = POLICES[i]
			if f then D.Police(f[1], f[2]) end
		end)
	end)
end)

