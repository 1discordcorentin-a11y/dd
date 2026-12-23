-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/52-guide.lua


















































KAVEN.Guide = KAVEN.Guide or {}
local G = KAVEN.Guide
local CH = KAVEN.Charte

G.Reglages = {











	Rythmes = {
		{ sous = 5, toutes = 240 },
		{ sous = 10, toutes = 600 },
		{ sous = math.huge, toutes = 1200 },
	},
	NiveauDebutant = 5,
	NiveauVeteran = 10,
	Bienvenue = 4,
	EcartParcours = 45,
	PremiereAstuce = 60,
	ApresFiche = 45,
	Absent = 90,
	AccueilMax = 60,
	DureeMin = 10,
	DureeMax = 22,
	DureeBase = 5,
	DureeParMot = 0.45,

	ToucheDelai = 2,
	ToucheRepete = 60,
	ApresTouche = 6,
}
local R = G.Reglages


G.Categories = G.Categories or {}
G.Messages = G.Messages or {}
G.Parcours = G.Parcours or {}
G.Fiches = G.Fiches or {}
G.Aide = G.Aide or {}
G.ToucheMetier = G.ToucheMetier or {}

local cvActif = CreateClientConVar("kvn_astuces", "1", true, false,
	"Astuces du guide Kaven dans le chat (0 = coupees ; « !astuces on » dans le chat pour les remettre)")



local CRAIE = CH.Craie
local OR = CH.Etincelle
local NOM = CH.TurquoiseClair
local DISCRET = CH.CraieFaible


function G.Argent(n)
	n = math.floor(math.abs(tonumber(n) or 0))
	local t = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (t:gsub("^ ", "")) .. " $"
end




function G.Propre(nom)
	return (string.gsub(tostring(nom or ""), "[%[%]%*~{}\\:]", ""))
end

local function emojiExiste(nom)

	if KvnChat and KvnChat.EmojiExiste then return KvnChat.EmojiExiste(nom) end
	return scb ~= nil and istable(scb.emojis) and scb.emojis[nom] ~= nil
end






local INSECABLE = "\194\160"
local AVANT = { ":", ";", "!", "?", "»", "%", "$", "€" }
local function typo(t)
	for _, signe in ipairs(AVANT) do
		t = string.gsub(t, " " .. string.PatternSafe(signe), function() return INSECABLE .. signe end)
	end
	t = string.gsub(t, "« ", function() return "«" .. INSECABLE end)
	t = string.gsub(t, "(%d) (%d)", "%1" .. INSECABLE .. "%2")
	t = string.gsub(t, "(%d) (%a)", "%1" .. INSECABLE .. "%2")
	return t
end
G.Typo = typo







local FERMANTE = { ["["] = "]", ["*"] = "*", ["~"] = "~" }

local function decouper(texte, couleur, sortie)
	sortie = sortie or {}
	local tampon = {}
	local function vider()
		if #tampon > 0 then
			sortie[#sortie + 1] = { t = table.concat(tampon), c = couleur }
			tampon = {}
		end
	end
	local i, n = 1, #texte
	while i <= n do
		local ch = string.sub(texte, i, i)
		local fin = FERMANTE[ch] and string.find(texte, FERMANTE[ch], i + 1, true)
		local emoji = ch == ":" and string.match(texte, "^:([%w_]+):", i)
		if fin then
			vider()
			local contenu = string.sub(texte, i + 1, fin - 1)
			if ch == "[" then sortie[#sortie + 1] = { t = contenu, c = OR, bloc = true }
			elseif ch == "*" then sortie[#sortie + 1] = { t = contenu, c = NOM, bloc = true }
			else sortie[#sortie + 1] = { t = contenu, c = couleur, bloc = true, arc = true } end
			i = fin + 1
		elseif emoji then
			vider()
			sortie[#sortie + 1] = { emoji = emoji }
			i = i + #emoji + 2
		else
			tampon[#tampon + 1] = ch
			i = i + 1
		end
	end
	vider()
	return sortie
end
G.Decouper = decouper






local function largeurChat()
	local cb = scb and scb.chatbox
	local sp = IsValid(cb) and cb.scroll_panel
	local canevas = IsValid(sp) and sp:GetCanvas()
	local w = IsValid(canevas) and canevas:GetWide() or 0
	if w < 120 or not isstring(SCB_18) then return nil end
	return (w - 4) * 0.95
end

local function tailleEmoji()
	local S = scb and scb.SUI
	return (S and S.ScaleEven and S.ScaleEven(24)) or 24
end






local largeurs, sonde = {}, nil
local function largeur(s)
	local w = 0
	for ch in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do
		local l = largeurs[ch]
		if not l then l = surface.GetTextSize(ch) largeurs[ch] = l end
		w = w + l
	end
	return w
end



local function couper(morceaux, largeurMax)
	surface.SetFont(SCB_18)
	local w0 = surface.GetTextSize("MW")
	if w0 ~= sonde then largeurs, sonde = {}, w0 end
	local espace = largeur(" ")
	local emoji = tailleEmoji()
	local x, sortie, courant = 0, {}, nil

	local function aLaLigne()

		local der = sortie[#sortie]
		if der and der.t then der.t = string.gsub(der.t, "%s+$", "") end
		x, courant = 0, nil
	end

	for _, m in ipairs(morceaux) do
		if m.emoji then
			local nl = false
			if x > 0 and x + emoji > largeurMax then aLaLigne() nl = true end
			sortie[#sortie + 1] = { emoji = m.emoji, nl = nl }
			x, courant = x + emoji, nil
		elseif m.bloc then
			local w = largeur(m.t)
			local nl = false
			if x > 0 and x + w > largeurMax then aLaLigne() nl = true end
			sortie[#sortie + 1] = { t = m.t, c = m.c, arc = m.arc, nl = nl }
			x, courant = x + w, nil
		else
			for blanc, mot in string.gmatch(m.t, "(%s*)(%S+)") do
				local w = largeur(mot)
				local e = blanc ~= "" and espace or 0
				if x > 0 and x + e + w > largeurMax then
					aLaLigne()
					courant = { t = mot, c = m.c, nl = true }
					sortie[#sortie + 1] = courant
					x = w
				else
					if courant and courant.c == m.c then
						courant.t = courant.t .. blanc .. mot
					else
						courant = { t = blanc .. mot, c = m.c }
						sortie[#sortie + 1] = courant
					end
					x = x + e + w
				end
			end

			if string.find(m.t, "%s$") then
				if courant and courant.c == m.c then courant.t = courant.t .. " "
				else courant = { t = " ", c = m.c } sortie[#sortie + 1] = courant end
				x = x + espace
			end
		end
	end
	return sortie
end



local function texteBrut(morceaux)
	local t = {}
	for _, m in ipairs(morceaux) do
		if m.t then t[#t + 1] = m.t end
	end
	return (string.gsub(string.Trim(table.concat(t)), "%s+", " "))
end

local function compterMots(s)
	local n = 0
	for _ in string.gmatch(s, "%S+") do n = n + 1 end
	return n
end





local function ecrireSCB(morceaux, duree)
	local cb = scb and scb.chatbox
	local sp = IsValid(cb) and cb.scroll_panel
	if not (IsValid(sp) and isfunction(sp.ShouldScrollDown)) then return false end

	local bas = sp:ShouldScrollDown()
	local ligne = sp:Add("SCB.ChatLine")
	if not IsValid(ligne) or not isfunction(ligne.Parse) or not isfunction(ligne.HideAfterTime) then
		if IsValid(ligne) then ligne:Remove() end
		return false
	end


	local cv = GetConVar("scb_message_fade_out_time")
	ligne:HideAfterTime(math.max(duree, cv and cv:GetFloat() or 0))

	ligne.parsing = true
	for _, m in ipairs(morceaux) do
		if m.nl then ligne:Parse("\n", CRAIE) end
		if m.emoji then
			ligne:Parse(":" .. m.emoji .. ":", CRAIE)
		elseif m.t and m.t ~= "" then
			ligne:Parse(m.arc and ("{*" .. m.t .. "}") or m.t, m.c or CRAIE)
		end
	end
	ligne.parsing = nil
	ligne:SizeToChildren(false, true)
	if bas then sp:ScrollToBottom() end
	return true
end







function G.Ecrire(cat, texte, emoji, etiquette, couleur)
	local C = G.Categories[cat] or { nom = "Kaven", couleur = CH.Turquoise }
	emoji = emoji or C.emoji
	etiquette = etiquette or C.nom
	couleur = couleur or C.couleur

	local morceaux = {}
	if emojiExiste("kaven") then
		morceaux[#morceaux + 1] = { emoji = "kaven" }
		morceaux[#morceaux + 1] = { t = " ", c = CRAIE }
	end
	morceaux[#morceaux + 1] = { t = etiquette, c = couleur, bloc = true, arc = (couleur == C.couleur) and C.arc or nil }
	if emoji and emojiExiste(emoji) then
		morceaux[#morceaux + 1] = { t = " ", c = CRAIE }
		morceaux[#morceaux + 1] = { emoji = emoji }
		morceaux[#morceaux + 1] = { t = " ", c = CRAIE }
	else
		morceaux[#morceaux + 1] = { t = " · ", c = DISCRET }
	end
	local corps = decouper(typo(texte), CRAIE)

	for i = #corps, 1, -1 do
		if corps[i].emoji and not emojiExiste(corps[i].emoji) then table.remove(corps, i) end
	end
	for _, m in ipairs(corps) do morceaux[#morceaux + 1] = m end

	local brut = texteBrut(corps)
	local duree = math.Clamp(R.DureeBase + compterMots(brut) * R.DureeParMot, R.DureeMin, R.DureeMax)



	if KvnChat and KvnChat.Ligne then
		KvnChat.Ligne(morceaux, { duree = duree, console = etiquette .. " · " .. brut })
		return
	end

	local largeurMax = largeurChat()
	if largeurMax and ecrireSCB(couper(morceaux, largeurMax), duree) then

		if isfunction(chat.OldAddText) then chat.OldAddText(couleur, etiquette .. " · ", CRAIE, brut) end
		return
	end


	local args = {}
	for _, m in ipairs(morceaux) do
		if m.t then args[#args + 1] = m.c or CRAIE args[#args + 1] = m.t end
	end
	chat.AddText(unpack(args))
end



local function chatOuvert()
	if KvnChat and KvnChat.Ouvert then return KvnChat.Ouvert() end
	local cb = scb and scb.chatbox
	return IsValid(cb) and cb.hidden == false
end




local dernierGeste, derniereVue, dernierePos = RealTime(), nil, nil
local function releverPresence(p)
	local vue, pos = p:EyeAngles(), p:GetPos()
	if chatOuvert() or (derniereVue and (vue ~= derniereVue or pos:DistToSqr(dernierePos) > 4)) then
		dernierGeste = RealTime()
	end
	derniereVue, dernierePos = vue, pos
end

local function present()
	return RealTime() - dernierGeste < R.Absent
end




local function voieLibre()
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return false end
	if gui.IsGameUIVisible() then return false end
	if vgui.CursorVisible() and not chatOuvert() then return false end
	if KvnAccueil and KvnAccueil.Ecran and KvnAccueil.Ecran.Actif and KvnAccueil.Ecran.Actif() then return false end
	if KvnPerso then
		if KvnPerso.EcranActif and KvnPerso.EcranActif() then return false end

		if KvnPerso.CreationAttendue and KvnPerso.CreationAttendue() then return false end
	end
	if KvnRec then
		if KvnRec.Menu and KvnRec.Menu.Ouvert and KvnRec.Menu.Ouvert() then return false end
		if KvnRec.Serie and KvnRec.Serie.Carte ~= nil then return false end
	end
	return true
end
G.VoieLibre = voieLibre





local charge = nil
local function accueilPasse()
	charge = charge or RealTime()
	if not KvnAccueil then return true end
	return KvnAccueil.Lance == true or RealTime() - charge > R.AccueilMax
end



G.Premieres = G.Premieres or {}
hook.Add("SAM.AuthedPlayer", "KavenGuide", function(ply, steamid, premiere)
	if isstring(steamid) then G.Premieres[steamid] = premiere == true end
end)




local function dejaClient(p)
	if p:IsSuperAdmin() then return true end
	local V = KAVEN.VIP
	if V and V.NW and p:GetNWString(V.NW, "") ~= "" then return true end
	local g = p:GetUserGroup() or "user"
	if g == "vip" or g == "booster" then return true end
	local Ro = KAVEN.Roles
	local d = Ro and Ro.Grades and Ro.Grades[g]
	return d ~= nil and (d.genre == "vip" or d.genre == "staff")
end



local function recompenses()
	local E = KvnRec and KvnRec.Menu and KvnRec.Menu.E
	local Cf = KvnRec and KvnRec.C
	if not (E and Cf and Cf.Uniques) then return nil end
	local discord = E.botPret == true and not E.discordPris
	local pseudo = not E.pseudoPris
	return {
		discord = discord,
		pseudo = pseudo,
		montant = (discord and (Cf.Uniques.discord or 0) or 0) + (pseudo and (Cf.Uniques.pseudo or 0) or 0),
		serie = tonumber(E.serie) or 0,
	}
end



G.CommeNouveau = G.CommeNouveau or false




local function servicePolice()
	local H = KvnPolice and KvnPolice.Hud
	if not (H and isfunction(H.EnService) and isfunction(H.Metier)) then return nil end
	local ok, oui = pcall(H.EnService)
	if not ok or not oui then return nil end
	local ok2, m = pcall(H.Metier)
	if not (ok2 and isstring(m) and m ~= "") then return nil end


	local C = KvnPolice.Config
	local commande = C and istable(C.Metiers) and C.Metiers[m]
	return isstring(commande) and commande or m
end

local function equipeDeCommande(cmd)
	for i, job in pairs(RPExtraTeams or {}) do
		if job.command == cmd then return i, job end
	end
end





function G.Metier(p)
	local equipe = p:Team()
	local job = RPExtraTeams and RPExtraTeams[equipe]
	local service = servicePolice()
	if service and not (job and job.command == service) then
		local e, j = equipeDeCommande(service)
		if j then return service, e, j end
	end
	return (job and job.command) or "", equipe, job
end



function G.ToucheMenu()
	local t = input.LookupBinding("gm_showteam", true)
	return (isstring(t) and t ~= "") and string.upper(t) or "F2"
end


function G.Contexte()
	local p = LocalPlayer()
	local commande, equipe, job = G.Metier(p)
	local enService = servicePolice() ~= nil
	local niveau = G.CommeNouveau and 1 or (tonumber(p.getDarkRPVar and p:getDarkRPVar("level")) or 0)
	local defaut = (GAMEMODE and GAMEMODE.DefaultTeam) or TEAM_CITIZEN
	local rec = recompenses()
	local premiere = G.Premieres[p:SteamID()]
	return {
		nom = G.Propre(p:Nick()),
		niveau = niveau,
		debutant = niveau < R.NiveauDebutant,
		veteran = niveau >= R.NiveauVeteran,

		nouveau = G.CommeNouveau or premiere == true or (premiere == nil and niveau <= 1),
		equipe = equipe,
		job = job,
		metier = G.Propre((job and job.name) or team.GetName(equipe) or ""),
		commande = commande,
		categorie = (job and job.category) or "",

		citoyen = equipe == defaut and not enService,
		police = enService or (GAMEMODE and GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[equipe]) == true,
		argent = tonumber(p.getDarkRPVar and p:getDarkRPVar("money")) or 0,
		client = dejaClient(p),
		rec = rec,
	}
end



local etat = {
	pret = false,
	depuis = 0,
	prochain = math.huge,
	etape = nil,
	vuCat = {},
	vuMsg = {},
	derniereCat = nil,
	metier = nil,
	fiches = {},
	ficheAMontrer = nil,
	mort = false,
	morts = 0,
	mortAMontrer = nil,
}
G.Etat = etat

local function accepte(m, ctx)
	if not m.si then return true end
	local ok, oui = pcall(m.si, ctx)
	if not ok then ErrorNoHalt("[KAVEN] guide, condition de " .. tostring(m.id) .. " : " .. tostring(oui) .. "\n") end
	return ok and oui == true
end
G.Accepte = accepte

local function texteDe(m, ctx)
	local t = m.texte
	if isfunction(t) then
		local ok, res = pcall(t, ctx)
		if not ok then ErrorNoHalt("[KAVEN] guide, texte de " .. tostring(m.id) .. " : " .. tostring(res) .. "\n") return nil end
		t = res
	end
	if not isstring(t) or t == "" then return nil end
	local rec = ctx.rec or {}
	return (string.gsub(t, "{(%w+)}", function(cle)
		if cle == "nom" then return ctx.nom end
		if cle == "metier" then return ctx.metier end
		if cle == "f6" then return G.Argent(rec.montant) end
		if cle == "touche" then return G.ToucheMenu() end
	end))
end


function G.Montrer(m, ctx, etiquette, couleur)
	ctx = ctx or G.Contexte()
	local texte = texteDe(m, ctx)
	if not texte then return false end
	G.Ecrire(m.cat, texte, m.emoji, etiquette, couleur)
	local t = RealTime()
	if m.id then etat.vuMsg[m.id] = t end
	if m.cat then etat.vuCat[m.cat] = t etat.derniereCat = m.cat end
	return true
end




function G.Choisir(ctx)
	local t = RealTime()
	local score, liste = -math.huge, nil
	for cle, C in pairs(G.Categories) do
		if C.cadence and cle ~= etat.derniereCat then
			local l = {}
			for _, m in ipairs(G.Messages) do
				if m.cat == cle and accepte(m, ctx) then l[#l + 1] = m end
			end
			if #l > 0 then

				local vu = etat.vuCat[cle] or (etat.depuis - C.cadence * (C.priorite or 0.5))
				local s = (t - vu) / C.cadence + math.random() * 0.2
				if s > score then score, liste = s, l end
			end
		end
	end
	if not liste then return nil end
	local choix, plusVieux = nil, math.huge
	for _, m in ipairs(liste) do
		local vu = (etat.vuMsg[m.id] or 0) + math.random() * 0.5
		if vu < plusVieux then choix, plusVieux = m, vu end
	end
	return choix
end




local function rythme(ctx)
	local base = 180
	for _, palier in ipairs(R.Rythmes) do
		if ctx.niveau < palier.sous then base = palier.toutes break end
	end
	return base * (0.9 + math.random() * 0.2)
end
G.Rythme = rythme




local COOKIE = "kvn_guide_parcours"

local function etapeSuivante(ctx)
	while etat.etape and etat.etape <= #G.Parcours do
		local m = G.Parcours[etat.etape]
		if accepte(m, ctx) then return m end
		etat.etape = etat.etape + 1
	end
	etat.etape = nil
	return nil
end

local function priseEnMain()
	local p = LocalPlayer()
	etat.pret = true
	etat.depuis = RealTime()
	etat.metier = G.Metier(p)
	dernierGeste = RealTime()
	local ctx = G.Contexte()
	local fait = G.CommeNouveau and 0 or cookie.GetNumber(COOKIE, 0)


	if fait < #G.Parcours and not ctx.veteran then
		etat.etape = fait + 1
	else
		etat.etape = nil
		etat.retour = true
	end
	etat.prochain = RealTime() + R.Bienvenue
end



local function fiche(ctx)
	if etat.fiches[ctx.commande] then return nil end
	return G.Fiches[ctx.commande] or G.Fiches[ctx.categorie]
end

local function tic()
	if not cvActif:GetBool() then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end

	if not etat.pret then
		if accueilPasse() and voieLibre() then priseEnMain() end
		return
	end

	releverPresence(p)



	local cle = G.Metier(p)
	if cle ~= etat.metier then
		etat.metier = cle
		etat.ficheAMontrer = math.max(etat.ficheAMontrer or 0, RealTime() + 2)
	end



	if not p:Alive() then
		etat.mort = true
	elseif etat.mort then
		etat.mort = false
		etat.morts = etat.morts + 1
		if etat.morts == 1 then etat.mortAMontrer = RealTime() + 2 end
	end

	local t = RealTime()
	if not voieLibre() or not present() then return end

	if etat.mortAMontrer and t >= etat.mortAMontrer then
		etat.mortAMontrer = nil
		local ctx = G.Contexte()
		local m = G.PremiereMort
		if m and not ctx.veteran and accepte(m, ctx) and G.Montrer(m, ctx) then
			etat.prochain = math.max(etat.prochain, t + (etat.etape and R.EcartParcours or R.ApresFiche))
			return
		end
	end

	if etat.ficheAMontrer and t >= etat.ficheAMontrer then
		etat.ficheAMontrer = nil
		local ctx = G.Contexte()
		local f = fiche(ctx)
		if f and accepte(f, ctx) then
			local m = { id = "fiche." .. ctx.commande, cat = f.cat or "metiers", emoji = f.emoji, texte = f.texte }
			if G.Montrer(m, ctx, ctx.metier, team.GetColor(ctx.equipe)) then
				etat.fiches[ctx.commande] = true
				etat.prochain = math.max(etat.prochain, t + (etat.etape and R.EcartParcours or R.ApresFiche))
				return
			end
		end
	end

	if t < etat.prochain then return end
	local ctx = G.Contexte()


	if etat.etape then
		local m = etapeSuivante(ctx)
		if m then
			G.Montrer(m, ctx)
			cookie.Set(COOKIE, tostring(etat.etape))
			etat.etape = etat.etape + 1
			etat.prochain = t + (m.apres or R.EcartParcours)
			return
		end
		cookie.Set(COOKIE, tostring(#G.Parcours))
		etat.prochain = t + rythme(ctx)
		return
	end


	if etat.retour then
		etat.retour = nil
		if G.Retour and accepte(G.Retour, ctx) then G.Montrer(G.Retour, ctx) end
		etat.prochain = t + R.PremiereAstuce
		return
	end

	local m = G.Choisir(ctx)
	if m then G.Montrer(m, ctx) end
	etat.prochain = t + rythme(ctx)
end









local touche = { cle = nil, a = nil, vu = {} }
G.Touche = touche

local function toucheMetier()
	local p = LocalPlayer()
	if not IsValid(p) then return end


	releverPresence(p)
	local cle, equipe, job = G.Metier(p)
	if cle ~= touche.cle then
		touche.cle = cle
		touche.a = G.ToucheMetier[cle] and (RealTime() + R.ToucheDelai) or nil
	end
	if not touche.a or RealTime() < touche.a then return end
	if not accueilPasse() or not voieLibre() or not present() then return end
	touche.a = nil
	local t = RealTime()
	if touche.vu[cle] and t - touche.vu[cle] < R.ToucheRepete then return end
	local m = G.ToucheMetier[cle]
	local nom = G.Propre((job and job.name) or team.GetName(equipe) or "")
	local msg = { id = "touche." .. cle, cat = m.cat or "metiers", emoji = m.emoji, texte = m.texte }
	if G.Montrer(msg, G.Contexte(), nom, team.GetColor(equipe)) then
		touche.vu[cle] = t


		if KvnNotif and isfunction(KvnNotif.Ajouter) then
			local ok, err = pcall(KvnNotif.Ajouter, { genre = "info", label = "Ton menu", sous = nom,
				titre = "Appuie sur " .. G.ToucheMenu(), texte = "Tout ton métier est dans ce menu.", duree = 12 })
			if not ok then ErrorNoHalt("[KAVEN] guide, carte F2 : " .. tostring(err) .. "\n") end
		end

		if etat.ficheAMontrer then etat.ficheAMontrer = math.max(etat.ficheAMontrer, t + R.ApresTouche) end
		if etat.pret then etat.prochain = math.max(etat.prochain, t + R.ApresFiche) end
	end
end


local derniereErreur = {}
local function signaler(quoi, err)
	err = tostring(err)
	if derniereErreur[quoi] == err then return end
	derniereErreur[quoi] = err
	ErrorNoHalt("[KAVEN] guide" .. quoi .. " : " .. err .. "\n")
end

timer.Create("KavenGuide", 2, 0, function()
	local ok, err = pcall(toucheMetier)
	if not ok then signaler(", touche du metier", err) end
	ok, err = pcall(tic)
	if not ok then signaler("", err) end
end)





KAVEN.Net.Recevoir("kvn.guide.nouveau", function(d)
	local ply = d.joueur
	if not IsValid(ply) or ply == LocalPlayer() or not G.Nouveau then return end
	G.Ecrire(G.Nouveau.cat, (string.gsub(G.Nouveau.texte, "{nom}", G.Propre(ply:Nick()))), G.Nouveau.emoji)
end)



cvars.AddChangeCallback("kvn_astuces", function(_, _, nouvelle)
	if tobool(nouvelle) then
		G.Ecrire("aide", "Astuces remises. Tu les coupes quand tu veux avec [!astuces off].")
		etat.prochain = RealTime() + 60
	else
		G.Ecrire("aide", "Astuces coupées. [!astuces on] pour les remettre, [!aide] pour revoir les bases.")
	end
end, "KavenGuide")



concommand.Add("kvn_guide_aide", function()
	local ctx = G.Contexte()
	for _, m in ipairs(G.Aide) do
		if accepte(m, ctx) then G.Montrer(m, ctx) end
	end
end)








local function essai(m, etiquette, couleur)
	local ctx = G.Contexte()

	local Cf = KvnRec and KvnRec.C
	ctx.rec = ctx.rec or {}
	if (ctx.rec.montant or 0) == 0 and Cf and Cf.Uniques then ctx.rec.montant = (Cf.Uniques.discord or 0) + (Cf.Uniques.pseudo or 0) end
	return G.Montrer(m, ctx, etiquette, couleur)
end

concommand.Add("kvn_guide_voir", function(_, _, args)
	local id = args[1]
	for _, m in ipairs(G.Messages) do if m.id == id then essai(m) return end end
	for _, m in ipairs(G.Parcours) do if m.id == id then essai(m) return end end
	for _, m in ipairs({ G.Retour, G.PremiereMort }) do if m and m.id == id then essai(m) return end end
	local cle = isstring(id) and string.match(id, "^touche%.(.+)$")
	local t = cle and G.ToucheMetier[cle]
	if t then
		local e, job = equipeDeCommande(cle)
		essai({ id = id, cat = t.cat or "metiers", emoji = t.emoji, texte = t.texte }, job and job.name or cle, e and team.GetColor(e) or nil)
		return
	end
	print("[KAVEN] guide : pas de message « " .. tostring(id) .. " »")
end)

concommand.Add("kvn_guide_tout", function(_, _, args)
	local quoi = args[1]
	local liste = {}
	if quoi == "parcours" then
		for _, m in ipairs(G.Parcours) do liste[#liste + 1] = { m } end
	elseif quoi == "fiches" then
		for cle, f in SortedPairs(G.Fiches) do
			liste[#liste + 1] = { { id = "fiche." .. cle, cat = f.cat or "metiers", emoji = f.emoji, texte = f.texte }, f.etiquette or cle }
		end
	elseif quoi == "aide" then
		for _, m in ipairs(G.Aide) do liste[#liste + 1] = { m } end
	elseif quoi == "f2" then
		for cle, t in SortedPairs(G.ToucheMetier) do
			local e, job = equipeDeCommande(cle)
			liste[#liste + 1] = { { id = "touche." .. cle, cat = t.cat or "metiers", emoji = t.emoji, texte = t.texte },
				job and job.name or cle, e and team.GetColor(e) or nil }
		end
	else
		for _, m in ipairs(G.Messages) do
			if not quoi or m.cat == quoi then liste[#liste + 1] = { m } end
		end
	end
	for i, e in ipairs(liste) do
		timer.Simple((i - 1) * 1.5, function() essai(e[1], e[2], e[3]) end)
	end
	print("[KAVEN] guide : " .. #liste .. " message(s)")
end)

concommand.Add("kvn_guide_etat", function()
	local t = RealTime()
	print(string.format("[KAVEN] guide : actif=%s pret=%s etape=%s prochain dans %.0f s, present=%s voie=%s, cookie=%s",
		tostring(cvActif:GetBool()), tostring(etat.pret), tostring(etat.etape), etat.prochain - t,
		tostring(present()), tostring(voieLibre()), tostring(cookie.GetNumber(COOKIE, 0))))
	local ctx = G.Contexte()
	local rec = ctx.rec
	print(string.format("  joueur : niveau=%d%s debutant=%s nouveau=%s client=%s metier=%s (%s), une astuce toutes les ~%.0f s",
		ctx.niveau, G.CommeNouveau and " (vu comme un nouveau)" or "", tostring(ctx.debutant), tostring(ctx.nouveau),
		tostring(ctx.client), ctx.metier, ctx.commande, rythme(ctx)))
	print(rec and string.format("  F6 : discord=%s pseudo=%s (%s)", tostring(rec.discord),
		tostring(rec.pseudo), G.Argent(rec.montant))
		or "  F6 : rien recu de kvn_recompenses")
	print(string.format("  %d messages, %d etapes, %d fiches, %d lignes d'aide", #G.Messages, #G.Parcours, table.Count(G.Fiches), #G.Aide))
	print(string.format("  touche du metier : metier=%s touche=%s message %s", tostring(touche.cle), G.ToucheMenu(),
		touche.a and string.format("dans %.0f s", touche.a - t) or "aucun en attente"))
end)

concommand.Add("kvn_guide_raz", function()
	cookie.Delete(COOKIE)
	print("[KAVEN] guide : parcours oublie, il repartira a la prochaine arrivee.")
end)





concommand.Add("kvn_guide_nouveau", function(_, _, args)
	G.CommeNouveau = args[1] ~= "0"
	etat.fiches, etat.morts = {}, 0
	if G.CommeNouveau then
		if etat.pret then etat.etape, etat.retour = 1, nil end
		etat.prochain = RealTime() + 2
		print("[KAVEN] guide : cette session est vue comme celle d'un nouveau (niveau 1). kvn_guide_nouveau 0 pour revenir.")
	else
		etat.etape = nil
		etat.prochain = RealTime() + rythme(G.Contexte())
		print("[KAVEN] guide : retour a la normale.")
	end
end)

