-- oink.industries
-- lua source: addons/kvn_perso/lua/kvn_perso/cl_ecran.lua















local C = KvnPerso.Config
local R = KvnPerso.Regles
local OP = KvnPerso.OP
local Sc = KvnPerso.Scene
local K = KvnPerso.Carte
local M = KvnPerso.Mise

local E = {}
KvnPerso.Ecran = E

local actif = false
local st
local panneau, champs = nil, {}
local relais

local function c01(x) return x < 0 and 0 or (x > 1 and 1 or x) end

function E.Actif() return actif end
function E.Etat() return st end
function E.Champs() return champs end
function E.Panneau() return panneau end





E.T = {
	vol = 0.60,
	lignes = { 0.70, 0.83, 0.96, 1.09, 1.22 },
	teteFin = 1.35,
	signature = 1.36,
	reflet = 1.50,
	tampon = 2.10,
	choc = 2.28,
	titre = 2.50,
	bouton = 2.70,
	poche = 0.45,
	fonduDebut = 0.15, fondu = 0.30,
	attenteMax = 5,
}
local T = E.T




local existe = {}
local function son(chemin, volume, hauteur)
	if existe[chemin] == nil then existe[chemin] = file.Exists("sound/" .. chemin, "GAME") end
	if not existe[chemin] then return end
	local lp = LocalPlayer()
	if IsValid(lp) then
		lp:EmitSound(chemin, 0, hauteur or 100, volume or 1, CHAN_STATIC)
	else
		surface.PlaySound(chemin)
	end
end
E.Son = son



local function modeleCourant()
	local liste = C.Modeles[st.sexe]
	local m = liste[st.choix[st.sexe]] or liste[1]

	local fiche = st.mode == "guichet" and st.o.ancien
	return m.modele, fiche and fiche.skin or 0, m
end
E.ModeleCourant = function() return modeleCourant() end

local donneesCarte

local function majCarte()
	if st and st.phase ~= "revelation" and st.phase ~= "fin" then K.Maj(donneesCarte()) end
end

local function appliquerTenue(immediat)
	local modele, skin = modeleCourant()
	Sc.ChangerModele(modele, skin, immediat)

	Sc.Photo(modele, skin, function(mat, u0, v0, u1, v1) K.Photo(mat, u0, v0, u1, v1) end)
	majCarte()
end


function E.ChoisirModele(i)
	if not st or st.phase ~= "saisie" or st.mode == "guichet" then return end
	local liste = C.Modeles[st.sexe]
	if i < 1 or i > #liste or i == st.choix[st.sexe] then return end
	st.bandeAnim = { de = st.choix[st.sexe], vers = i, t = RealTime() }
	st.bandeGrandit = RealTime()
	st.choix[st.sexe] = i
	son("garrysmod/ui_hover.wav", 0.4)
	appliquerTenue()
end

function E.ChoisirSexe(sexe)
	if not st or st.phase ~= "saisie" or st.mode == "guichet" or st.sexe == sexe then return end

	if #(C.Modeles[sexe] or {}) == 0 then return end
	st.sexe = sexe

	st.choix[sexe] = math.random(#C.Modeles[sexe])
	st.bandeAnim, st.bandeGrandit = nil, RealTime()
	Sc.PreparerVignettes(sexe, st.choix[sexe])
	son("garrysmod/ui_hover.wav", 0.4)
	appliquerTenue()
end



local function cle() return R.Cle(st.prenom, st.nom) end


local function analyser()
	local message, rouges, vides, code = R.Analyser(st.prenom, st.nom)
	st.analyse = { message = message, rouges = rouges, vides = vides, code = code }
end


local function verdict() return st.verdicts[cle()] end
local function serveurOK()
	local v = verdict()
	return v ~= nil and v.ok == true
end


local function afficherVerification()
	local a = st.analyse
	local avant = st.affiche or { rouges = {} }
	local rouges = { prenom = a.rouges.prenom, nom = a.rouges.nom }
	local message = a.message
	local v = verdict()
	if not message and v and v.ok == false then
		message = v.texte
		rouges[v.champ == "prenom" and "prenom" or "nom"] = true
	end
	for _, champ in ipairs({ "prenom", "nom" }) do
		if rouges[champ] and not avant.rouges[champ] then st.tremble[champ] = RealTime() end
	end
	if message and message ~= avant.message then st.messageT = RealTime() end
	st.affiche = { message = message, rouges = rouges, t = RealTime() }

	local okPrenom = not a.vides.prenom and not a.rouges.prenom and not (message and rouges.prenom)
	local okNom = not a.vides.nom and not a.rouges.nom and not a.message and serveurOK()
	if okPrenom and not st.valide.prenom then st.valide.prenom = RealTime() elseif not okPrenom then st.valide.prenom = nil end
	if okNom and not st.valide.nom then st.valide.nom = RealTime() elseif not okNom then st.valide.nom = nil end
end

local function envoyerVerif()
	local a = st.analyse
	if a.message or a.vides.prenom or a.vides.nom then return end
	local c = cle()
	if st.verdicts[c] then return end
	st.verifNum = (st.verifNum + 1) % 65536
	st.verifCle, st.verifT = c, RealTime()
	local num, prenom, nom = st.verifNum, st.prenom, st.nom
	KvnPerso.Envoyer(OP.VERIFIER, function()
		net.WriteUInt(num, 16)
		net.WriteString(prenom)
		net.WriteString(nom)
	end)
end

function E.Verif(num, champ, texte)
	if not st or num ~= st.verifNum then return end
	st.verifT = nil
	st.verdicts[st.verifCle] = { ok = texte == "", texte = texte, champ = champ }

	if texte ~= "" and st.deFinal and st.deFinal == st.verifCle and (st.deRelances or 0) < 3 then
		st.deRelances = (st.deRelances or 0) + 1
		E.Hasard(true)
		return
	end
	if st.verifCle == cle() then afficherVerification() end
end


function E.AideBouton()
	if not st then return nil end
	if st.refus then return st.refus, true end
	if E.PeutValider() then return nil end
	local a = st.analyse
	local vp, vn = a.vides.prenom, a.vides.nom
	if vp and vn then return "Il manque ton prénom et ton nom." end
	if st.affiche and st.affiche.message then return "Corrige ce qui est en rouge." end
	if vp then return "Il manque ton prénom." end
	if vn then return "Il manque ton nom." end
	return nil
end


local function inchange()
	local a = st.o.ancien
	if not a then return false end
	local modele = modeleCourant()
	return a.prenom == st.prenom and a.nom == st.nom and a.modele == modele
end
E.Inchange = function() return st ~= nil and inchange() end

function E.PeutValider()
	if not st or st.phase ~= "saisie" then return false end
	local a = st.analyse
	if a.message or a.vides.prenom or a.vides.nom then return false end
	if not serveurOK() then return false end
	if st.mode == "guichet" and inchange() then return false end
	return true
end


function E.Rouge(champ)
	return st and st.affiche and st.affiche.rouges[champ] and not st.retape[champ]
end



local function champChange(t, champ)
	if t.enMiseEnForme then return end
	local brut = t:GetValue()
	local forme = R.MettreEnForme(R.Convertir(brut), champ == "nom")
	forme = string.gsub(forme, "^ +", "")
	forme = string.gsub(forme, "  +", " ")

	local trop = R.Longueur(forme) > C.LongueurMax
	if trop then forme = table.concat(R.Caracteres(forme), "", 1, C.LongueurMax) end
	if forme ~= brut then
		local caret = t:GetCaretPos()
		t.enMiseEnForme = true
		t:SetText(forme)
		t:SetCaretPos(math.min(caret, R.Longueur(forme)))
		t.enMiseEnForme = false
	end
	local valeur = string.match(forme, "^(.-)%s*$")
	if st[champ] == valeur and not trop then return end
	st[champ] = valeur
	st.frappe[champ] = RealTime()
	st.frappeCarte = RealTime()
	st.refus = nil
	st.retape[champ] = RealTime()
	st.valide[champ] = nil
	if champ == "nom" or champ == "prenom" then st.valide.nom = nil end
	st.deFinal = nil
	analyser()
	if trop then
		st.analyse.message = R.MESSAGES.long
		st.analyse.rouges[champ] = true
	end
	st.verifA = RealTime() + 0.25
	majCarte()
end


function E.Hasard(relance)
	if not st or st.phase ~= "saisie" then return end
	if st.de and not relance and RealTime() - st.de.debut < 0.4 then return end
	local suite = {}
	for i = 1, 7 do
		local p, n = R.Hasard(i == 7 and st.sexe or (math.random(2) == 1 and "M" or "F"))
		suite[i] = { p, n }
	end
	st.de = { debut = RealTime(), suite = suite, montre = 0 }
	if not relance then st.deRelances = 0 end
	son("garrysmod/ui_click.wav", 0.5)
end

local function poserTexte(champ, v)
	local t = champs[champ]
	if IsValid(t) then
		t.enMiseEnForme = true
		t:SetText(v)
		t:SetCaretPos(R.Longueur(v))
		t.enMiseEnForme = false
	end
	st[champ] = v
end

local function avancerDe()
	local d = st.de
	if not d then return end
	local n = math.min(7, math.floor((RealTime() - d.debut) / 0.05) + 1)
	if n <= d.montre then return end
	d.montre = n
	local c = d.suite[n]
	poserTexte("prenom", c[1])
	poserTexte("nom", c[2])
	st.frappeCarte = RealTime()
	majCarte()
	if n == 7 then
		st.de = nil
		st.refus = nil
		st.retape = {}
		analyser()
		st.deFinal = cle()
		st.verifA = RealTime() + 0.01
		son("garrysmod/ui_return.wav", 0.5)
	end
end




local function premierACorriger()
	local a = st.analyse
	if a.vides.prenom or a.rouges.prenom or (st.affiche and st.affiche.rouges.prenom) then return "prenom" end
	return "nom"
end

local donneesVierge, donneesFinales



function E.Valider()
	if not st then return end
	if st.phase == "revelation" then E.EntrerEnVille() return end
	if st.phase ~= "saisie" then return end
	if not E.PeutValider() then
		local c = champs[premierACorriger()]
		if IsValid(c) then c:RequestFocus() c:SetCaretPos(R.Longueur(c:GetValue())) end
		if st.mode == "guichet" and inchange() then st.refus = "Rien n'a changé : ta carte reste la même." end
		return
	end
	local modele, skin = modeleCourant()
	local maintenant = RealTime()
	st.phase, st.tPhase, st.tRev = "revelation", maintenant, maintenant
	st.refus, st.d, st.pretImpression, st.persoRetire, st.finPose, st.retourPose = nil, nil, nil, false, nil, nil
	st.sons, st.titreCuit, st.aCuireTitre, st.refletX, st.dT, st.poseCarte, st.encreCouleur = {}, nil, false, nil, nil, nil, nil
	st.valeurs = { prenom = st.prenom, nom = st.nom, sexe = st.sexe, modele = modele }
	if IsValid(panneau) then panneau:RequestFocus() end
	st.focus, st.focusNav = nil, nil
	if st.tire then st.tire = nil Sc.Lacher() end
	K.Figer("vierge", donneesVierge())
	K.Maj(donneesFinales(), true)
	son("garrysmod/ui_click.wav", 0.4)
	local prenom, nom = st.prenom, st.nom
	KvnPerso.Envoyer(OP.CREER, function()
		net.WriteString(prenom)
		net.WriteString(nom)
		net.WriteString(modele)
		net.WriteUInt(skin, 8)
	end)
end



function E.Refus(champ, texte)
	if not st or st.phase ~= "revelation" or st.d then return end
	local p = st.poseCarte
	st.retourPose = p and { p[1], p[2], p[3], p[4] } or nil
	st.phase = "retour"
	st.tPhase = RealTime()
	st.tRev = nil
	st.persoRetire = false
	local modele, skin = modeleCourant()
	Sc.ChangerModele(modele, skin, true)
	if champ == "prenom" or champ == "nom" then
		st.verdicts[cle()] = { ok = false, texte = texte, champ = champ }
		st.retape = {}
		afficherVerification()
	else
		st.refus = texte
	end

	K.Maj(donneesCarte(), true)
	son("buttons/button10.wav", 0.3)
end




function donneesCarte()
	return {
		gamme = "grandemaison", face = "recto", sexe = st.sexe, nom = st.nom, prenoms = st.prenom,
		naissance = "", lieu = "", numero = "", taille = "", sansExpir = true,
	}
end


function donneesVierge()
	return {
		gamme = "grandemaison", face = "recto", sexe = "", nom = "", prenoms = "", naissance = "", lieu = "",
		numero = "", taille = "", sansExpir = true, sansNat = true,
	}
end



function donneesFinales()
	local d, o, v = st.d, st.o, st.valeurs or {}
	local sexe = d and d.sexe or v.sexe or st.sexe
	local numero = d and d.numero or o.numero or ""
	local quand = d and ((d.modifie and d.modifie > 0) and d.modifie or d.cree) or (os.time() + (KvnPerso.EcartHorloge or 0))
	return {
		gamme = "grandemaison", face = "recto", imprime = true, sexe = sexe,
		nom = d and d.nom or v.nom or st.nom, prenoms = d and d.prenom or v.prenom or st.prenom,
		naissance = d and d.naissance or o.naissance or "", lieu = d and d.lieu or o.lieu or "",
		numero = numero, taille = d and d.taille or (o.taille and o.taille[sexe]) or "",
		delivree = os.date("%d %m %Y", quand), graine = tonumber(util.CRC(numero)) or 1,
	}
end


function E.Cree(d)
	if not st or st.phase ~= "revelation" or st.d then return end
	local avant = donneesFinales()
	st.d = d
	local apres = donneesFinales()
	for _, c in ipairs({ "nom", "prenoms", "sexe", "naissance", "lieu", "numero", "taille", "delivree" }) do
		if avant[c] ~= apres[c] then
			st.pretImpression = nil
			K.Maj(apres, true)
			break
		end
	end
	st.aCuireTitre = true
end



function E.TempsImpression()
	if not st or not st.tRev or not st.pretImpression then return nil end
	local decalage = math.max(0, (st.pretImpression - st.tRev) - T.lignes[1])
	return RealTime() - st.tRev - decalage
end


function E.EntrerEnVille()
	if not st or st.phase ~= "revelation" then return end
	local tp = E.TempsImpression()
	if not tp or tp < T.bouton then return end
	st.phase = "fin"
	st.tPhase = RealTime()
	st.encreCouleur = KvnPerso.Dessin.Couleurs.Encre0
end



local function bloquer() return false end
local CROCHETS = {
	HUDShouldDraw = function() return false end,
	OnSpawnMenuOpen = bloquer, OnContextMenuOpen = bloquer, ScoreboardShow = bloquer,
	PlayerBindPress = function(_, bind)
		if string.find(bind, "toggleconsole", 1, true) then return end
		return true
	end,
	CreateMove = function(cmd)
		cmd:ClearMovement()
		cmd:ClearButtons()
		cmd:SetMouseX(0)
		cmd:SetMouseY(0)
	end,

	OnPauseMenuShow = function()
		if st and st.mode == "guichet" and (st.phase == "saisie" or st.phase == "ouverture") then
			E.Annuler()
			return false
		end
	end,
}

local function suspendreGraphismes(oui, rappel)
	local G = KvnGraphismes
	if G and G.Suspendre then
		local ok = pcall(G.Suspendre, "perso", oui, rappel)
		if ok then return true end
	end
	if rappel then rappel() end
	return false
end


local function fondNet(r)
	local F = KvnAccueil and KvnAccueil.Fond
	cam.Start2D()
	if F then F.Dessiner(false, r.zoom) else surface.SetDrawColor(10, 31, 38, 255) surface.DrawRect(0, 0, ScrW(), ScrH()) end
	cam.End2D()
end



local function renderScene()
	if not st then return end
	if not Sc.DecorPret() then
		if not (st.relais or st.encre >= 0.999) then return end
		Sc.PreparerDecor()
		KvnPerso.Dessin.OublierTitres()
		st.decorT = RealTime()
		st.phase = "ouverture"

		Sc.EntreePerso(st.decorT + 0.25)
	end
	render.Clear(10, 31, 38, 255, true, true)

	if st.relais and RealTime() - st.decorT < 0.42 then fondNet(st.relais) end

	if not Sc.DecorCuit() then KvnPerso.Dessin.PreparerTitres() end
	if st.cuire and not Sc.DecorCuit() then
		local debut = SysTime()
		Sc.CuireDecor(KvnPerso.Dessin.Statique)
		KvnPerso.Noter("cuisson du décor", debut)
	end
	if st.aCuireTitre then
		st.aCuireTitre = false
		KvnPerso.Dessin.CuireTitre(st)
	end
	return true
end



local function travaillerAtlas()
	if st and Sc.DecorPret() then Sc.TravaillerAtlas() end
end

local function poserCrochets()
	for nom, f in pairs(CROCHETS) do hook.Add(nom, "KvnPerso", f) end
	hook.Add("RenderScene", "KvnPerso", renderScene)
	hook.Add("DrawOverlay", "KvnPerso_Atlas", travaillerAtlas)
	hook.Add("OnScreenSizeChanged", "KvnPerso", function() E.Redimensionner() end)
end

local function retirerCrochets()
	for nom in pairs(CROCHETS) do hook.Remove(nom, "KvnPerso") end
	hook.Remove("RenderScene", "KvnPerso")
	hook.Remove("DrawOverlay", "KvnPerso_Atlas")
	hook.Remove("OnScreenSizeChanged", "KvnPerso")
end



local function retirerRelais()
	timer.Remove("kvn_perso_relais")
	for nom in pairs(CROCHETS) do hook.Remove(nom, "KvnPerso_Relais") end
	hook.Remove("RenderScene", "KvnPerso_Relais")
end


function KvnPerso.CreationAttendue()
	return KvnPerso.DonneesRecues == true and KvnPerso.Get() == nil and not actif
end



function KvnPerso.PrendreRelais(zoom)
	retirerRelais()
	relais = { zoom = tonumber(zoom) or 1, t = RealTime() }
	for nom, f in pairs(CROCHETS) do hook.Add(nom, "KvnPerso_Relais", f) end
	hook.Add("RenderScene", "KvnPerso_Relais", function()
		local r = relais
		if not r then return end
		render.Clear(10, 31, 38, 255, true, true)
		fondNet(r)
		return true
	end)
	K.Ouvrir()

	timer.Create("kvn_perso_relais", 2.5, 1, function()
		if actif or not relais then return end
		relais = nil
		retirerRelais()
		if KvnAccueil and KvnAccueil.AttendreEntree then KvnAccueil.AttendreEntree() end
	end)
end





local function tenirEncre(delai, couleur)
	local depuis = RealTime()
	local leve
	local c = couleur or Color(10, 31, 38)
	hook.Add("DrawOverlay", "KvnPerso_Encre", function()
		local N = KvnAccueil and KvnAccueil.Entree
		if N and N.Actif and N.Actif() then hook.Remove("DrawOverlay", "KvnPerso_Encre") return end
		local a = 1
		if RealTime() - depuis > delai then
			leve = leve or RealTime()
			a = 1 - c01((RealTime() - leve) / 0.5)
		end
		if a <= 0 then hook.Remove("DrawOverlay", "KvnPerso_Encre") return end
		surface.SetDrawColor(c.r, c.g, c.b, 255 * a)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	end)
end

local function detruirePanneau()
	for _, t in pairs(champs) do if IsValid(t) then t:Remove() end end
	champs = {}
	if IsValid(panneau) then panneau:Remove() end
	panneau = nil
end



local function liberer(delaiEncre)
	actif = false
	retirerCrochets()
	retirerRelais()
	relais = nil
	detruirePanneau()
	Sc.Fermer()
	K.Fermer()
	suspendreGraphismes(false)
	if delaiEncre then tenirEncre(delaiEncre, st and st.encreCouleur) end
	st = nil
	collectgarbage("step", 512)
end

function E.Fermer(texte)
	if not actif then return end
	if texte and texte ~= "" then
		chat.AddText(Color(127, 232, 220), "Mairie ", Color(244, 247, 243), texte)
	end
	liberer(false)
end

function E.Annuler()
	if not st or st.mode ~= "guichet" or st.phase == "revelation" or st.phase == "fin" or st.phase == "retour" then return end
	KvnPerso.Envoyer(OP.ANNULER)
	son("garrysmod/ui_click.wav", 0.5)
	liberer(false)
end


local function terminer()
	if not st then return end
	local accueil = st.mode == "accueil"
	KvnPerso.Envoyer(OP.FINI)


	liberer((accueil and KvnAccueil and KvnAccueil.Entree) and 2.5 or 0.01)
end


function E.Panne(err)
	if not actif then return end
	ErrorNoHalt("[kvn_perso] écran : " .. tostring(err) .. "\n")
	local accueil = st and st.mode == "accueil"
	KvnPerso.Envoyer(OP.ERREUR, function() net.WriteString(string.sub(tostring(err), 1, 200)) end)
	liberer((accueil and KvnAccueil and KvnAccueil.Entree) and 2.5 or 0.01)
end



local function avancer()
	local maintenant = RealTime()
	local ph = st.phase
	if ph == "attente" then

		if not st.relais then st.encre = math.min(1, st.encre + FrameTime() / 0.25) end
		if not st.graphismesOk and maintenant - st.t0 > 0.5 then st.graphismesOk = true end
		return
	end
	local t = maintenant - (st.decorT or maintenant)

	if ph == "ouverture" or ph == "saisie" then
		if not st.relais then st.encre = 1 - Sc.SortieCubique(t / 0.4) end
	end
	if ph == "ouverture" then
		if t >= 0.6 then
			st.phase = "saisie"
			st.tPhase = maintenant
			if IsValid(champs.prenom) and st.mode ~= "guichet" then champs.prenom:RequestFocus() end
		end
	elseif ph == "saisie" then
		avancerDe()
		if st.verifA and maintenant >= st.verifA then
			st.verifA = nil
			st.retape = {}
			afficherVerification()
			envoyerVerif()
		end

		if st.verifT and maintenant - st.verifT > 5 then
			st.verifT = nil
			st.refus = R.MESSAGES.serveur
		end

		local possible = E.PeutValider()
		if possible and not st.boutonActif then
			st.boutonActif = maintenant
			son("garrysmod/ui_hover.wav", 0.4)
		elseif not possible and st.boutonActif then
			st.boutonActif = nil
		end

		if st.tire and not input.IsMouseDown(MOUSE_LEFT) then
			st.tire = nil
			Sc.Lacher()
			if IsValid(panneau) then panneau:MouseCapture(false) end
		end
	elseif ph == "retour" then
		if maintenant - st.tPhase >= 0.4 then
			st.phase, st.tPhase = "saisie", maintenant
			st.boutonActif = nil
			local c = champs[premierACorriger()]
			if IsValid(c) then c:RequestFocus() c:SetCaretPos(R.Longueur(c:GetValue())) end
		end
	elseif ph == "revelation" then
		local tr = maintenant - st.tRev


		if st.d and not st.pretImpression then
			st.dT = st.dT or maintenant
			if (K.AJour() and (K.Fige("vierge") or not K.Disponible())) or maintenant - st.dT > 1.5 then
				st.pretImpression = math.max(maintenant, st.tRev + T.lignes[1])
			end
		end
		if not st.d and tr > T.attenteMax then E.Refus("", R.MESSAGES.serveur) return end
		local tp = E.TempsImpression()
		if tp then
			local s = st.sons
			for i, tl in ipairs(T.lignes) do
				if not s[i] and tp >= tl then s[i] = true son("buttons/lightswitch2.wav", 0.25, 120 + 5 * (i - 1)) end
			end
			if not s.choc and tp >= T.choc then s.choc = true son("physics/wood/wood_box_impact_hard3.wav", 0.45, 125) end
			if not s.titre and tp >= T.titre then s.titre = true son("buttons/bell1.wav", 0.35) end
		end
	elseif ph == "fin" then
		local tf = maintenant - st.tPhase
		st.encre = c01((tf - T.fonduDebut) / T.fondu)
		if tf > T.fonduDebut + T.fondu * 0.5 and not st.graphismesRendus then
			st.graphismesRendus = true
			suspendreGraphismes(false)
		end
		if tf >= T.poche and st.encre >= 1 then
			son("physics/cardboard/cardboard_box_impact_soft2.wav", 0.3)
			terminer()
		end
	end
end



local function creerChamp(parent, champ)
	local estNom = champ == "nom"
	local t = vgui.Create("DTextEntry", parent)
	t:SetFont("KvnPerso.Champ")
	t:SetDrawLanguageID(false)
	t:SetUpdateOnType(true)
	t:SetPaintBackground(false)
	t:SetHistoryEnabled(false)
	t:SetMultiline(false)
	t:SetVisible(false)
	t.AllowInput = function(self, c)

		if not R.Autorise(c, estNom) then return true end
		if R.Longueur(self:GetValue()) >= C.LongueurMax then return true end
	end
	t.OnChange = function(self) if st then champChange(self, champ) end end
	t.OnGetFocus = function(self)
		if st then st.focus = champ st.focusNav = nil end
		hook.Run("OnTextEntryGetFocus", self)
	end
	t.OnLoseFocus = function(self)
		if st and st.focus == champ then st.focus = nil end
		self:UpdateConvarValue()
		hook.Run("OnTextEntryLoseFocus", self)
	end
	t.OnKeyCodeTyped = function(self, code)
		if not st then return end
		if code == KEY_TAB then
			local arriere = input.IsShiftDown()
			if estNom then
				if arriere then champs.prenom:RequestFocus() else panneau:RequestFocus() st.focusNav = "de" end
			else
				if arriere then panneau:RequestFocus() st.focusNav = "valider" else champs.nom:RequestFocus() end
			end
			return true
		elseif code == KEY_ENTER or code == KEY_PAD_ENTER then
			E.Valider()
			return true
		elseif code == KEY_ESCAPE and st.mode == "guichet" then
			E.Annuler()
			return true
		end
	end
	t.Paint = function(self, w, h) KvnPerso.Dessin.Champ(self, champ, w, h) end
	return t
end


local ORDRE = { "prenom", "nom", "de", "homme", "femme", "gauche", "vignettes", "droite", "valider" }
local ORDRE_GUICHET = { "prenom", "nom", "de", "valider" }
local ORDRE_SANS_SEXE = { "prenom", "nom", "de", "gauche", "vignettes", "droite", "valider" }
local function tabuler(arriere)
	local ordre = st.mode == "guichet" and ORDRE_GUICHET or (#C.Modeles.F == 0 and ORDRE_SANS_SEXE or ORDRE)
	local courant = st.focus or st.focusNav or "valider"
	local i = 1
	for k, v in ipairs(ordre) do if v == courant then i = k end end
	i = ((i - 1 + (arriere and -1 or 1)) % #ordre) + 1
	local cible = ordre[i]
	if cible == "prenom" or cible == "nom" then
		st.focusNav = nil
		champs[cible]:RequestFocus()
		champs[cible]:SetCaretPos(R.Longueur(champs[cible]:GetValue()))
	else
		panneau:RequestFocus()
		st.focus = nil
		st.focusNav = cible
	end
end

local function activer(id)
	if id == "de" then E.Hasard()
	elseif id == "homme" then E.ChoisirSexe("M")
	elseif id == "femme" then E.ChoisirSexe("F")
	elseif id == "gauche" then E.ChoisirModele(st.choix[st.sexe] - 1)
	elseif id == "droite" then E.ChoisirModele(st.choix[st.sexe] + 1)
	elseif id == "valider" then E.Valider() end
end

local function creerPanneau()
	local p = vgui.Create("EditablePanel")
	p:SetPos(0, 0)
	p:SetSize(ScrW(), ScrH())
	p:SetZPos(32000)
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)
	p:SetMouseInputEnabled(true)
	p.Paint = function(self, w, h)
		local mesure = st and st.decorT and (st.nPeint or 0) < 3
		local debut = mesure and SysTime()
		local ok, err = xpcall(KvnPerso.Dessin.Ecran, debug.traceback, st, w, h)
		if not ok then E.Panne(err) end
		if mesure and st then
			st.nPeint = (st.nPeint or 0) + 1
			KvnPerso.Noter("image " .. st.nPeint .. " de l'écran (dessin)", debut)
		end
	end
	p.PaintOver = function(self, w, h)
		if st then KvnPerso.Dessin.Encre(st, w, h) end
	end
	p.Think = function()
		if not st then return end
		local ok, err = xpcall(avancer, debug.traceback)
		if not ok then E.Panne(err) end
	end
	p.OnMousePressed = function(self, code) E.Souris(code, true) end
	p.OnMouseReleased = function(self, code) E.Souris(code, false) end
	p.OnCursorMoved = function(self, x, y) E.Curseur(x, y) end
	p.OnMouseWheeled = function(self, delta) E.Molette(delta) end
	p.OnKeyCodePressed = function(self, code)
		if not st then return end
		if st.phase == "revelation" then
			if code == KEY_ENTER or code == KEY_PAD_ENTER or code == KEY_SPACE then E.EntrerEnVille() end
			return
		end
		if st.phase ~= "saisie" then return end
		if code == KEY_TAB then tabuler(input.IsShiftDown())
		elseif code == KEY_ENTER or code == KEY_PAD_ENTER then
			if st.focusNav and st.focusNav ~= "valider" and st.focusNav ~= "vignettes" then activer(st.focusNav) else E.Valider() end
		elseif code == KEY_SPACE and st.focusNav then activer(st.focusNav)
		elseif code == KEY_LEFT then E.ChoisirModele(st.choix[st.sexe] - 1)
		elseif code == KEY_RIGHT then E.ChoisirModele(st.choix[st.sexe] + 1)
		elseif code == KEY_ESCAPE and st.mode == "guichet" then E.Annuler() end
	end
	panneau = p
	champs.prenom = creerChamp(p, "prenom")
	champs.nom = creerChamp(p, "nom")
	return p
end



local zones, nZones = {}, 0
function E.Zone(id, x, y, w, h, action, curseur)
	nZones = nZones + 1
	local z = zones[nZones]
	if not z then z = {} zones[nZones] = z end
	z.id, z.x, z.y, z.w, z.h, z.action, z.curseur = id, x, y, w, h, action, curseur
end
function E.ViderZones() nZones = 0 end

local function zoneSous(x, y)
	for i = nZones, 1, -1 do
		local z = zones[i]
		if x >= z.x and x <= z.x + z.w and y >= z.y and y <= z.y + z.h then return z end
	end
end

function E.Survol()
	if not IsValid(panneau) then return nil end
	local x, y = panneau:CursorPos()
	local z = zoneSous(x, y)
	return z and z.id or nil
end

local appuye
function E.Appuye() return appuye end


local function dansZonePerso(x, y)
	return x >= M.XD(900) and x <= M.XD(1460) and y >= M.Y(150) and y <= M.Y(1010)
end


local curseurActuel
function E.MajCurseur()
	if not IsValid(panneau) or not st then return end
	local x, y = panneau:CursorPos()
	local z = zoneSous(x, y)
	local c = z and z.curseur or ((st.phase == "saisie" and dansZonePerso(x, y)) and "sizewe" or "arrow")
	if st.tire then c = "sizewe" end
	if c ~= curseurActuel then
		curseurActuel = c
		panneau:SetCursor(c)
	end
end

function E.Souris(code, appui)
	if not st then return end
	local x, y = panneau:CursorPos()
	if appui then
		if code ~= MOUSE_LEFT then return end
		local z = zoneSous(x, y)
		if z then
			appuye = z.id
			panneau:MouseCapture(true)
			return
		end

		panneau:RequestFocus()
		st.focus, st.focusNav = nil, nil
		if st.phase == "saisie" and dansZonePerso(x, y) then
			st.tire = x
			Sc.Attraper()
			panneau:MouseCapture(true)
		end
	else
		panneau:MouseCapture(false)
		if appuye then

			local z = zoneSous(x, y)
			local id = appuye
			appuye = nil
			if z and z.id == id and z.action then z.action() end
		end
		if st.tire then
			st.tire = nil
			Sc.Lacher()
		end
	end
end

function E.Curseur(x)
	if not st or not st.tire then return end
	Sc.Tourner(x - st.tire)
	st.tire = x
end

function E.Molette(delta)
	if not st or st.phase ~= "saisie" then return end
	local x, y = panneau:CursorPos()
	local z = zoneSous(x, y)
	if z and (z.id == "vignettes" or string.sub(z.id, 1, 8) == "vignette") then
		E.ChoisirModele(st.choix[st.sexe] - delta)
	end
end



function E.Redimensionner()
	if not IsValid(panneau) then return end
	panneau:SetSize(ScrW(), ScrH())
	KvnPerso.Dessin.Polices()
	M.Calculer()
end


function E.Ouvrir(o)
	local debutOuverture = SysTime()
	if actif then liberer(false) end

	hook.Remove("DrawOverlay", "kvn_accueil_attente")
	hook.Remove("DrawOverlay", "KvnPerso_Encre")
	local rel = (o.mode == "accueil") and relais or nil
	retirerRelais()

	timer.Remove("kvn_perso_prechauffe")
	timer.Remove("kvn_perso_prechauffe_fin")
	KvnPerso.Dessin.Polices()
	KvnPerso.Dessin.Images()
	actif = true
	local maintenant = RealTime()


	local sexe = (#C.Modeles.F > 0 and math.random(2) == 2) and "F" or "M"
	st = {
		mode = o.mode, o = o, t0 = maintenant, tPhase = maintenant, phase = "attente", relais = rel,
		prenom = "", nom = "", sexe = sexe,
		choix = { M = math.random(#C.Modeles.M), F = #C.Modeles.F > 0 and math.random(#C.Modeles.F) or 1 },
		frappe = {}, retape = {}, valide = {}, tremble = {}, verdicts = {}, verifNum = 0,
		encre = (o.mode == "accueil" and not rel) and 1 or 0, opacite = 1,
		graphismesOk = false,
	}
	local a = o.ancien
	if a then
		local s2, _, i = R.Modele(a.modele)
		if s2 then st.sexe = s2 st.choix[s2] = i end
		st.prenom, st.nom = a.prenom, a.nom
	end
	Sc.Ouvrir()
	K.Ouvrir()
	creerPanneau()
	if a then
		champs.prenom:SetText(a.prenom)
		champs.nom:SetText(a.nom)
	end
	analyser()

	if a then st.verdicts[cle()] = { ok = true } afficherVerification() end
	appliquerTenue(true)
	Sc.PreparerVignettes(st.sexe, st.choix[st.sexe])
	poserCrochets()


	st.graphismesOk = true
	KvnPerso.Envoyer(OP.OUVERT)
	KvnPerso.Noter("ouverture (" .. o.mode .. ")", debutOuverture)
end

