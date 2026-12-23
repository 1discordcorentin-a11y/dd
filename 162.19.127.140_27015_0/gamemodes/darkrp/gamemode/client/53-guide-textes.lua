-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/53-guide-textes.lua




































local G = KAVEN.Guide
local CH = KAVEN.Charte







G.Categories = {
	bienvenue = { nom = "Bienvenue",   couleur = CH.TurquoiseClair, emoji = "wave" },

	debut     = { nom = "Premiers pas", couleur = CH.TurquoiseClair, emoji = "seedling", cadence = 6 * 60, priorite = 1 },





	aide      = { nom = "Aide",        couleur = CH.TurquoiseClair, emoji = "raising_hand", cadence = 20 * 60, priorite = 1 },
	cadeaux   = { nom = "Récompenses", couleur = CH.Etincelle, emoji = "gift", cadence = 15 * 60, priorite = 0.9 },
	metiers   = { nom = "Métiers",     couleur = CH.Turquoise, emoji = "briefcase", cadence = 12 * 60, priorite = 0.8 },


	argent    = { nom = "Argent",      couleur = Color(155, 225, 93), emoji = "moneybag" },
	braquages = { nom = "Braquages",   couleur = CH.Alerte, emoji = "rotating_light", cadence = 15 * 60, priorite = 0.5 },
	exclu     = { nom = "Exclu Kaven", couleur = Color(180, 139, 232), arc = true, emoji = "sparkles", cadence = 12 * 60, priorite = 0.6 },

	touches   = { nom = "Astuce",      couleur = CH.TurquoiseClair, emoji = "bulb", cadence = 12 * 60, priorite = 0.6 },
	ville     = { nom = "Ville",       couleur = Color(91, 155, 232), emoji = "cityscape", cadence = 20 * 60, priorite = 0.3 },
	police    = { nom = "Police",      couleur = Color(91, 155, 232), emoji = "police_car", cadence = 10 * 60, priorite = 0.9 },
	boutique  = { nom = "Boutique",    couleur = Color(180, 139, 232), emoji = "gem", cadence = 25 * 60, priorite = 0.2 },
	discord   = { nom = "Discord",     couleur = Color(88, 101, 242), emoji = "speech_balloon", cadence = 25 * 60, priorite = 0.3 },





	caisses   = { nom = "Caisses",     couleur = CH.Etincelle, emoji = "gift", cadence = 15 * 60, priorite = 0.6 },
}



local function rec(ctx) return ctx.rec ~= nil end




local SERIE_REPLI = { 100000, 75000, 50000, 50000, 50000, 50000, 50000 }
local function serieMontants()
	local C = KvnRec and KvnRec.C and KvnRec.C.Serie
	local m = C and istable(C.Montants) and #C.Montants >= 3 and C.Montants or SERIE_REPLI
	return m
end
local function argentSerie(n) return string.Comma(n):gsub(",", " ") .. " $" end

local function serieTexte()
	local m = serieMontants()
	return "[" .. argentSerie(m[1]) .. "] le 1er jour, [" .. argentSerie(m[2]) .. "] le 2e, puis [" .. argentSerie(m[3]) .. "] par jour"
end



local function primesF6(ctx, debut)
	local r = ctx.rec
	if r.discord and r.pseudo then
		return debut .. "[{f6}] t'attendent : lie ton Discord et mets *KAVEN RP* dans ton pseudo Steam. Tout est expliqué dedans."
	elseif r.pseudo then
		return debut .. "mets *KAVEN RP* dans ton pseudo Steam, clique *Vérifier*, et c'est [{f6}] pour toi. Une seule fois, à vie."
	elseif r.discord then
		return debut .. "lie ton Discord (tape /lier sur le Discord, colle le code) et c'est [{f6}] pour toi."
	end
	return debut .. "ta série de connexion. Chaque jour où tu viens te paie : " .. serieTexte() .. "."
end












G.Parcours = {
	{ id = "p.bienvenue", cat = "bienvenue", emoji = "wave", apres = 20,
		texte = function(ctx)
			if ctx.nouveau then
				return "Bienvenue à Kaven, {nom} ! Tu démarres avec [100 000 $] en poche. Suis ces messages dans le chat : ils te montrent l'essentiel, pas à pas."
			end
			return "Bienvenue à Kaven, {nom} ! Suis ces messages dans le chat : ils te montrent l'essentiel, pas à pas."
		end },
	{ id = "p.metier", cat = "metiers", emoji = "briefcase", apres = 40, si = function(ctx) return ctx.citoyen end,
		texte = "Appuie sur [F4], onglet *Métiers* : gendarme, médecin, mineur, gangster... Choisis, tu pourras changer quand tu veux." },
	{ id = "p.argent", cat = "argent", emoji = "moneybag", apres = 45,
		texte = "Pour gagner vite, prends un métier de farm : *Mineur*, *Foreur de pétrole*, *Mineur de bitcoin*... Un bon farmeur fait jusqu'à [300 000 $ de l'heure]." },
	{ id = "p.aide", cat = "aide", emoji = "raising_hand", apres = 45,
		texte = "Une question, un bug, un souci ? Fais un ticket : écris [@] puis ton message dans le chat, par exemple [@ je suis bloqué]. Le staff le reçoit direct." },
	{ id = "p.f6", cat = "cadeaux", emoji = "gift", apres = 50, si = rec,
		texte = function(ctx) return primesF6(ctx, "Appuie sur [F6] : ") end },
	{ id = "p.telephone", cat = "touches", emoji = "iphone", apres = 55,
		texte = "Ton téléphone : sors-le comme une arme (touche [2] ou molette), clic gauche pour le lever. GPS (*Plans*), SMS, police (*17*)... Toute la ville passe par lui." },
	{ id = "p.exclu", cat = "exclu", emoji = "sparkles", apres = 60,
		texte = "Rien que chez nous : armes CS:GO à personnaliser, boxe avec paris, contrôleurs *URSSAF*, tueurs à gages, chasseurs de primes... Tout est dans [F4]." },
	{ id = "p.braquages", cat = "braquages", emoji = "rotating_light", apres = 60,
		texte = "Côté illégal, les gangs et les familles braquent la banque, la bijouterie, l'armurerie du commissariat, le fourgon Brinks... Il faut 2 gendarmes en ville, 3 pour la banque." },
	{ id = "p.ville", cat = "ville", emoji = "house_with_garden", apres = 60,
		texte = "52 maisons à acheter (regarde une porte à vendre, [F2]) et 40 voitures à la *Concession auto*. L'appli *Plans* du téléphone t'y emmène." },
	{ id = "p.discord", cat = "discord", emoji = "speech_balloon", apres = 60,
		texte = "Rejoins le Discord : annonces, événements, recrutements et tickets. https://discord.gg/kavenrp" },
	{ id = "p.fin", cat = "bienvenue", emoji = "tada",
		texte = "C'est tout pour l'essentiel ! D'autres astuces passeront de temps en temps. [!aide] pour revoir les bases, [@] et ton message pour un ticket au staff. Bonne ville, {nom} !" },


	{ id = "p.caisses", cat = "caisses", emoji = "gift",
		texte = function()
			local C = KAVEN.Caisses
			return "Les caisses CS:GO ! Touche [F9] ou tape [!caisses] : une clé t'est offerte chaque jour après [" .. C.Jour.minutes
				.. " min] de jeu, et les skins gagnés se posent tout seuls sur tes armes."
		end },
}



G.Retour = { id = "retour", cat = "bienvenue", emoji = "wave",
	texte = "Content de te revoir, {nom} ! [F4] pour ton métier, [F6] pour tes récompenses, [@] et ton message pour un ticket au staff." }


G.Nouveau = { cat = "bienvenue", emoji = "wave",
	texte = "*{nom}* arrive à Kaven pour la première fois. Un coup de main, ça fait toujours plaisir !" }



G.PremiereMort = nil



G.Aide = {
	{ id = "aide.touches", cat = "touches", emoji = "keyboard",
		texte = "[F4] métiers et achats · [F6] récompenses · [TAB] joueurs · [2] téléphone · [C] maintenu : menu rapide." },
	{ id = "aide.staff", cat = "aide", emoji = "raising_hand",
		texte = "Le staff : écris [@] suivi de ton message pour faire un ticket, ou [C] maintenu puis *Appeler un admin*." },
	{ id = "aide.argent", cat = "argent", emoji = "moneybag",
		texte = "Gagner vite : un métier de farm dans [F4] (*Mineur*, *Foreur de pétrole*, *Mineur de bitcoin*...), ouverts dès la première minute." },
	{ id = "aide.parler", cat = "touches", emoji = "speech_balloon",
		texte = "Pour parler hors du jeu : [//] devant ton message. [/w] chuchote, [/y] crie, [/me] décrit une action." },
	{ id = "aide.discord", cat = "discord", emoji = "speech_balloon",
		texte = "Le Discord : https://discord.gg/kavenrp · [!astuces off] coupe les astuces, [!astuces on] les remet." },
}



local function niveauMoins(n) return function(ctx) return ctx.niveau < n end end
local function debutant(ctx) return ctx.debutant end
local function faimActive()
	local F = KAVEN.Faim
	return F ~= nil and isfunction(F.Active) and F.Active() == true
end



local function caisses() return KAVEN.Caisses and KAVEN.Caisses.EtatJoueur or nil end
local function clesAOuvrir()
	local e = caisses()
	local n = 0
	for _, v in pairs(e and istable(e.cles) and e.cles or {}) do n = n + (tonumber(v) or 0) end
	return n
end
local function jourEtat()
	local e = caisses()
	return e and istable(e.jour) and e.jour.etat or nil
end

local function dernierGrosLot()
	local e, C = caisses(), KAVEN.Caisses
	if not (e and istable(e.fil)) then return nil end
	local moi = IsValid(LocalPlayer()) and LocalPlayer():SteamID64() or ""
	for _, f in ipairs(e.fil) do
		if istable(f) and f.sid ~= moi and C.Skins[f.ref or ""] and tonumber(f.ts) then
			local min = math.floor((os.time() - tonumber(f.ts)) / 60)
			if min >= 0 and min < 180 then return { qui = KAVEN.Guide.Propre(f.qui or "?"), skin = C.NomComplet(f.ref), minutes = min, p = f.p } end
		end
	end
	return nil
end

local function serieEntamee()
	local e, C = caisses(), KAVEN.Caisses
	if not (e and istable(e.restants)) then return nil end
	local meilleure
	for skin, reste in pairs(e.restants) do
		local total, r = tonumber(C.Series[skin]), tonumber(reste)

		local caisse = C.Skins[skin] and C.ParId[C.Skins[skin].caisse or ""]

		local horsVente = caisse and ((caisse.evenement and C.MomentDe(caisse) ~= "pendant") or caisse.retiree)
		if total and r and r < total and r > 0 and C.Skins[skin] and not horsVente then
			local part = r / total

			if not meilleure or part < meilleure.part then meilleure = { skin = C.EstGant(skin) and C.NomComplet(skin) or C.Skins[skin].nom, reste = r, total = total, part = part } end
		end
	end
	return meilleure
end

G.Messages = {


	{ id = "caisses.ouvrir", cat = "caisses", emoji = "gift",
		texte = "Les caisses de skins : *KALASH*, *BÊTE NOIRE*, *SANG-FROID*... Bloodsport, Wild Lotus, Printstream pour tes armes. Touche [F9] ou tape [!caisses]." },
	{ id = "caisses.jour_dispo", cat = "caisses", emoji = "gift", si = function() return jourEtat() == "dispo" end,
		texte = function()
			local C = KAVEN.Caisses
			local e = caisses()
			local c = C.ParId[e.jour.caisse or ""]
			return "Ta clé du jour t'attend : une *" .. (c and c.nom or "COUP D'ESSAI") .. "* offerte. Touche [F9] pour la prendre."
		end },
	{ id = "caisses.jour", cat = "caisses", emoji = "calendar", si = function() return jourEtat() ~= "dispo" end,
		texte = function()
			local C = KAVEN.Caisses
			return "Chaque jour, une clé de caisse offerte après [" .. C.Jour.minutes .. " min] de jeu. " .. C.Jour.jours .. " jours d'affilée : une *"
				.. (C.ParId[C.Jour.bonus] and C.ParId[C.Jour.bonus].nom or "KALASH") .. "*. Tout est dans [F9]."
		end },
	{ id = "caisses.cles", cat = "caisses", emoji = "gift", si = function() return clesAOuvrir() > 0 end,
		texte = function()
			local n = clesAOuvrir()
			return "Tu as [" .. n .. " clé" .. (n > 1 and "s" or "") .. "] de caisse à ouvrir. Touche [F9] et lance la roue !"
		end },
	{ id = "caisses.dernier", cat = "caisses", emoji = "sparkles", si = function() return dernierGrosLot() ~= nil end,
		texte = function()
			local d = dernierGrosLot()
			local quand = d.minutes < 2 and "à l'instant" or ("il y a " .. d.minutes .. " min")
			return "*" .. d.qui .. "* a sorti [" .. d.skin .. "] d'une caisse " .. quand .. ". La tienne ? [F9] ou [!caisses]."
		end },
	{ id = "caisses.serie", cat = "caisses", emoji = "hourglass_flowing_sand", si = function() return serieEntamee() ~= nil end,
		texte = function()
			local s = serieEntamee()
			return "Il ne reste que [" .. s.reste .. " " .. s.skin .. "] sur " .. s.total .. " pour tout le serveur, chacun numéroté. Quand la série est partie, elle ne revient pas. [F9]"
		end },
	{ id = "caisses.equiper", cat = "caisses", emoji = "crossed_swords",
		texte = "Un skin gagné en caisse se pose tout seul sur ton arme, et tout le monde le voit. [F9], onglet *Arsenal*, pour choisir lequel." },
	{ id = "caisses.marche", cat = "caisses", emoji = "moneybag",
		texte = "Un skin en double ? Vends-le aux autres joueurs au *Marché* des caisses, en $ du jeu : [F9], onglet *Marché*." },
	{ id = "caisses.contrat", cat = "caisses", emoji = "recycle",
		texte = "10 skins de la même rareté contre 1 de la rareté au-dessus : c'est le *Contrat*, dans [F9], onglet *Arsenal*." },


	{ id = "caisses.dollars", cat = "caisses", emoji = "moneybag",
		texte = function()
			local C = KAVEN.Caisses
			local kc = C.ParId.kill_confirmed

			return "Pas besoin de carte bancaire : ouvre des caisses avec ton *argent du jeu*, dès [" .. C.Argent(kc and C.PrixDollars(kc) or 0) .. "] la clé. [F9], choisis ta caisse."
		end },


	{ id = "caisses.degats", cat = "caisses", emoji = "dart",
		texte = "Un skin d'arme des caisses tape plus fort : de [+2 %] de dégâts (Commun) à [+12 %] (Mythique), sur ton arme du modèle. [F9]" },

	{ id = "caisses.gants", cat = "caisses", emoji = "gloves",
		texte = "Des vrais gants de CS:GO dans la caisse *SECONDE PEAU* : de [-4 %] de recul (Rare) à [-12 %] (Mythique), sur toutes tes armes. [F9]" },
	{ id = "caisses.eclats", cat = "caisses", emoji = "star",
		texte = function()
			local C = KAVEN.Caisses
			return "Chaque clé ouverte remplit ta barre d'éclats : à [" .. C.EclatsCle .. "], une clé *" .. (C.ParId[C.EclatsCadeau] and C.ParId[C.EclatsCadeau].nom or "COUP D'ESSAI") .. "* offerte. [F9]"
		end },
	{ id = "caisses.premier", cat = "caisses", emoji = "gem", si = function() local e = caisses() return e ~= nil and e.premierAchat == true end,
		texte = function()
			return "Ton premier achat de clés est doublé : jusqu'à [" .. KAVEN.Caisses.PremierAchatMax .. " clés] offertes en plus, une fois par compte. [F9]"
		end },


	{ id = "debut.citoyen", cat = "debut", emoji = "briefcase", si = function(ctx) return ctx.debutant and ctx.citoyen end,
		texte = "Tu es encore *Citoyen* : le plus petit salaire de la ville. [F4], onglet *Métiers* : mineur, médecin, gangster... Lance-toi !" },
	{ id = "debut.mineur", cat = "debut", emoji = "pick", si = function(ctx) return ctx.debutant and ctx.commande ~= "mineur" end,
		texte = "Tu ne sais pas quoi faire ? Prends *Mineur* : une *Caisse à gravier* sous la roche, ta pioche, et tu vends tes lingots. Simple et rentable." },
	{ id = "debut.staff", cat = "debut", emoji = "raising_hand", si = debutant,
		texte = "Bloqué, perdu ? Écris [@] et ta question : ça fait un ticket, et le staff te répond, même pour une question toute simple." },
	{ id = "debut.niveau", cat = "debut", emoji = "chart_with_upwards_trend", si = debutant,
		texte = "Tu montes de niveau en jouant ([100 XP] par minute). Au niveau 8, la *Gendarmerie* s'ouvre et tu peux devenir *Maire*." },
	{ id = "debut.serie", cat = "debut", emoji = "calendar", si = function(ctx) return ctx.debutant and ctx.rec ~= nil end,
		texte = function() return "Reviens demain, même 5 minutes : ta série de connexion te paie [" .. argentSerie(serieMontants()[2])
			.. "] le 2e jour, puis [" .. argentSerie(serieMontants()[3]) .. "] chaque jour ([F6])." end },
	{ id = "debut.gps", cat = "debut", emoji = "world_map", si = debutant,
		texte = "Perdu dans la ville ? Sors ton téléphone (touche [2]), appli *Plans* : la mine, la banque, la concession... Le GPS t'y emmène." },
	{ id = "debut.chat", cat = "debut", emoji = "speech_balloon", si = debutant,
		texte = "Tu as raté un message ? Ouvre le chat et remonte : tout y est. Ou tape [!aide] pour revoir les bases." },
	{ id = "debut.argent", cat = "debut", emoji = "moneybag", si = debutant,
		texte = "Avec ton argent de départ, lance ton farm ou offre-toi une maison ([F2] sur une porte à vendre). Le reste, mets-le au distributeur." },






	{ id = "aide.arobase", cat = "aide", emoji = "ticket",
		texte = "Pour faire un ticket au staff, écris [@] suivi de ton message dans le chat. Exemple : [@ je suis bloqué dans un mur]." },
	{ id = "aide.ticket_suivi", cat = "aide", emoji = "incoming_envelope",
		texte = "Ton ticket ([@] et ton message) part à tous les staffs connectés. Un détail oublié ? Réécris [@] et la suite : ça s'ajoute au même ticket." },
	{ id = "aide.ticket_reponse", cat = "aide", emoji = "bell",
		texte = "Après un ticket avec [@], le chat te prévient dès qu'un membre du staff le prend en charge. Pas besoin de le répéter." },
	{ id = "aide.menuc", cat = "aide", emoji = "sos",
		texte = "Sans arme en main, maintiens [C] puis *Appeler un admin* : le staff reçoit ta demande, comme un ticket avec [@] dans le chat." },
	{ id = "aide.victime", cat = "aide",
		texte = "Tué sans raison, arnaqué, bloqué ? Fais un ticket : [@] et raconte ce qui s'est passé. Un membre du staff vient voir." },

	{ id = "aide.plainte", cat = "aide", emoji = "incoming_envelope",
		texte = "Un membre du staff abuse ? Ticket *Plainte* sur le Discord : seuls les fondateurs et le responsable staff le lisent." },
	{ id = "aide.bases", cat = "aide", emoji = "books",
		texte = "Tu as raté le début ? Tape [!aide] : les bases de Kaven en cinq lignes." },
	{ id = "aide.debutant", cat = "aide", si = niveauMoins(5),
		texte = "Tu débutes ? Pose tes questions, même les plus simples. Pour le staff, fais un ticket : [@] et ton message dans le chat." },
	{ id = "aide.bug", cat = "aide", emoji = "mag",
		texte = "Un bug ? Fais un ticket avec [@] et décris-le : le staff le fait corriger, et ça aide tout le monde." },


	{ id = "cadeaux.primes", cat = "cadeaux", si = function(ctx) return rec(ctx) and ctx.rec.montant > 0 end,
		texte = function(ctx) return primesF6(ctx, "Dans [F6], ") end },
	{ id = "cadeaux.serie", cat = "cadeaux", emoji = "calendar", si = rec,
		texte = function() return "Chaque jour où tu viens te paie : " .. serieTexte() .. ". Ta série est dans [F6]." end },
	{ id = "cadeaux.grace", cat = "cadeaux", emoji = "calendar", si = rec,
		texte = "Un jour manqué ne casse pas ta série, deux oui. Passe chaque jour, même 5 minutes : [F6] te montre où tu en es." },
	{ id = "cadeaux.pseudo", cat = "cadeaux", emoji = "label", si = function(ctx) return rec(ctx) and ctx.rec.pseudo end,
		texte = "Ton pseudo Steam se change dans ton profil : *Modifier le profil*, puis *Nom du profil*. Ajoute KAVEN RP, puis *Vérifier* dans [F6]." },


	{ id = "metiers.changer", cat = "metiers",
		texte = "Ton métier ne te plaît pas ? [F4], onglet *Métiers* : tu en changes quand tu veux." },
	{ id = "metiers.xp", cat = "metiers", emoji = "chart_with_upwards_trend",
		texte = "[100 XP] par minute de jeu : niveau 5 en une demi-heure, niveau 10 en 4 h 30. Les métiers armés se débloquent en route." },
	{ id = "metiers.police_bientot", cat = "metiers", emoji = "police_car",
		si = function(ctx) return ctx.niveau < 8 and not ctx.police end,
		texte = "La *Gendarmerie* s'ouvre au niveau 8, en trois heures de jeu environ, avec un test de 10 questions sur le règlement. Ton niveau monte tout seul quand tu joues." },
	{ id = "metiers.police_pret", cat = "metiers", emoji = "police_car",
		si = function(ctx) return ctx.niveau >= 8 and not ctx.police end,
		texte = "Tu as le niveau pour la *Gendarmerie* : [F4], clique sur *Gendarme* et passe le test. Chaque heure de service te fait monter en grade." },
	{ id = "metiers.afk", cat = "metiers", emoji = "hourglass",
		texte = "Rester immobile ne rapporte rien : après 3 minutes sans bouger, plus d'XP ni de salaire." },
	{ id = "metiers.salaire", cat = "metiers", emoji = "dollar",
		texte = "Ton salaire tombe toutes les 2 min 40 tant que tu joues. [F4] l'affiche à côté de chaque métier." },
	{ id = "metiers.gangs", cat = "metiers", emoji = "busts_in_silhouette",
		texte = "*Mafieux*, *Yakuza*, *Bloodz*, *Cripz* : les gangs sont ouverts à tous. Avec les familles, ce sont les seuls qui peuvent braquer." },
	{ id = "metiers.medecin", cat = "metiers", emoji = "ambulance",
		texte = "*Médecin* : tu relèves les blessés ([E] 5 secondes sur un corps). En service, les morts t'attendent au lieu de réapparaître." },
	{ id = "metiers.vendeur", cat = "metiers", emoji = "shopping_bags",
		texte = "*Vendeur d'armes* (niveau 4) : le seul à pouvoir commander des armes. Tu fixes tes prix, et les gangs te font les yeux doux." },
	{ id = "metiers.maire", cat = "metiers", emoji = "classical_building",
		texte = "*Maire* (niveau 8) : tu te présentes, la ville vote, et tu écris les lois. Démocratie ou dictature, à toi de voir." },
	{ id = "metiers.entrepreneur", cat = "metiers", emoji = "chart_with_upwards_trend",
		texte = "*Entrepreneur* : pas de salaire, mais une tablette pour racheter des business, du café à 50 000 $ au palace du bord de mer." },
	{ id = "metiers.brinks", cat = "metiers", emoji = "truck",
		texte = "*Brinks* (niveau 5) : tu transportes l'argent de la ville et tu touches [8 %] de chaque transfert. Ne t'arrête jamais en route." },
	{ id = "metiers.organisateur", cat = "metiers", emoji = "boxing_glove",
		texte = "*Organisateur de combats* : tu montes les matchs de boxe du Ring et tu touches [10 %] de l'argent des perdants." },


	{ id = "argent.heure", cat = "argent",
		texte = "Un bon farmeur fait jusqu'à [300 000 $ de l'heure] : de quoi s'offrir une villa dès ta première heure." },
	{ id = "argent.mineur", cat = "argent", emoji = "pick",
		texte = "*Mineur* : pose une *Caisse à gravier* sous la roche avant de piocher, sinon le minerai est perdu. Le lingot d'or se vend [1 250 $]." },
	{ id = "argent.petrole", cat = "argent", emoji = "oil_drum",
		texte = "*Foreur de pétrole* : ta tour au port, le brut dans les barils, raffiné en carburant. Jusqu'à [400 000 $ de l'heure] avec les modules." },
	{ id = "argent.bitcoin", cat = "argent", emoji = "computer",
		texte = "*Mineur de bitcoin* : une baie, des cartes, du courant. Tu vends tes bitcoins directement depuis la baie, sans acheteur." },
	{ id = "argent.eboueur", cat = "argent", emoji = "wastebasket",
		texte = "*Éboueur* : vide les bouches d'égout à l'aspirateur, puis revends au kilo à la machine du garage des services." },
	{ id = "argent.smoothie", cat = "argent", emoji = "tropical_drink",
		texte = "*Vendeur de smoothies* : pas d'acheteur PNJ, tes clients ce sont les joueurs. Bien placé, ton bar rapporte gros." },
	{ id = "argent.cuisinier", cat = "argent", emoji = "hamburger",
		texte = "*Cuisinier* : la cuisine du McDonald's est déjà équipée. Achète ton *Passe-plats* dans [F4] : les commandes y tombent, plus elles sont justes et rapides, plus elles paient." },
	{ id = "argent.alcool", cat = "argent", emoji = "beer",
		texte = "*Fabricant d'alcool* : l'acheteur de la grange, à la ferme, prend tes bocaux de [2 700 à 3 300 $]. C'est illégal : reste discret." },
	{ id = "argent.meth", cat = "argent", emoji = "warning",
		texte = "*Fabricant de meth* : le farm qui rapporte le plus. Tente, machines, masque à gaz... Une erreur, et tout saute." },
	{ id = "argent.distributeur", cat = "argent", emoji = "atm",
		texte = "L'argent sur toi peut se faire racketter. Mets-le au *distributeur* : là, personne ne peut te le prendre." },
	{ id = "argent.declarer", cat = "argent", emoji = "clipboard",
		texte = "Tu vends ce que tu farmes ? Déclare-le dans l'appli *URSSAF* du téléphone ([10 %]) avant qu'un contrôleur passe." },
	{ id = "argent.imprimante", cat = "argent", emoji = "money_with_wings",
		texte = "En Citoyen, en gang, en famille, en meth ou en alcool : l'*Imprimante d'argent* rapporte environ [160 000 $ de l'heure]. La police touche 10 000 $ par imprimante cassée." },
	{ id = "argent.caisses", cat = "argent", emoji = "package",
		texte = "Les livraisons de *Kaven Capital* se volent : si le livreur tombe, ses caisses restent au sol, et le receleur les rachète." },


	{ id = "braquages.qui", cat = "braquages", emoji = "busts_in_silhouette",
		texte = "Seuls les gangs et les familles braquent. Les gangs (*Mafieux*, *Yakuza*, *Bloodz*, *Cripz*) sont ouverts à tous dans [F4], onglet *Criminels*." },
	{ id = "braquages.banque", cat = "braquages", emoji = "bank",
		texte = "La *banque* : le coffre grossit de [12 500 $] par minute, jusqu'à [400 000 $]. 90 secondes de perçage, et 3 gendarmes en ville au moins." },
	{ id = "braquages.depots", cat = "braquages", emoji = "bank",
		texte = "Les *coffres de dépôt* de la banque : [40 000 $] chacun, en 60 secondes. Moins gros que le coffre, plus rapides." },
	{ id = "braquages.bijouterie", cat = "braquages", emoji = "gem",
		texte = "La *bijouterie* : casse les vitrines, remplis ton sac de braqueur, puis revends au receleur. Il négocie : ne sois pas trop gourmand." },
	{ id = "braquages.armurerie", cat = "braquages", emoji = "shield",
		texte = "L'*armurerie du commissariat* : [E] pendant 60 secondes, et tu repars avec 3 armes ou gilets. 2 gendarmes en ville au moins." },
	{ id = "braquages.brinks", cat = "braquages", emoji = "truck",
		texte = "Le *fourgon Brinks* transporte jusqu'à [120 000 $]. Un fusil en main, maintiens [Maj] 15 secondes sur sa porte arrière." },

	{ id = "braquages.mallette", cat = "braquages", emoji = "briefcase",
		texte = "La *mallette* : toutes les 30 min environ, une mallette de billets tombe, surtout hors du centre-ville. Ta famille la ramène au receleur du port : [500 000 $] partagés. Son porteur est vu de tous et n'a rien d'autre en main." },
	{ id = "braquages.mairie", cat = "braquages", emoji = "classical_building",
		texte = "Le *coffre de la mairie* se perce aussi, avec 3 gendarmes en ville. Le butin part dans un sac à rapporter à la banque." },
	{ id = "braquages.racket", cat = "braquages", emoji = "money_with_wings",

		texte = "Racket : un gangster, arme en main, vise quelqu'un et appuie sur [G]. De 1 000 à 25 000 $, pris sur lui. Il faut au moins un gendarme en ville." },
	{ id = "braquages.outils", cat = "braquages", emoji = "hammer",
		texte = "Crochet, keypad cracker, marteau, sac : c'est le *Vendeur d'armes* qui les vend. Le crochet, aussi le *Ferrailleur*." },

	{ id = "braquages.crochet", cat = "braquages", emoji = "key",
		texte = "Le crochet : clique sur la porte, puis clique quand l'aiguille passe dans la zone orange. Trois ratés et il glisse." },
	{ id = "braquages.recherche", cat = "braquages", emoji = "passport_control",
		texte = "Après un braquage, tu es *recherché* 5 à 10 minutes : les gendarmes et les *chasseurs de primes* te cherchent." },





	{ id = "exclu.armes", cat = "exclu", emoji = "crossed_swords",
		texte = "Chez le *Vendeur d'armes* : des armes CS:GO exclusives, avec accessoires à personnaliser et skins d'armes. Arme en main, [C] pour la modifier." },
	{ id = "exclu.accessoires", cat = "exclu", emoji = "crossed_swords",
		texte = "Arme en main, [C] ouvre sa personnalisation : lunette, silencieux, poignée, skins CS:GO... Ce que tu débloques reste sur ton arme." },
	{ id = "exclu.ring", cat = "exclu", emoji = "boxing_glove",
		texte = "Le *Ring* des égouts : deux joueurs s'affrontent aux poings, et toute la ville parie depuis le téléphone (appli *Le Ring*)." },
	{ id = "exclu.ring_paris", cat = "exclu", emoji = "boxing_glove",
		texte = "Boxe : parie de [100 $] à 25 millions dans l'appli *Le Ring*. Les gagnants se partagent l'argent des perdants." },
	{ id = "exclu.ring_orga", cat = "exclu", emoji = "boxing_glove",
		texte = "Personne n'organise de combat ? Prends *Organisateur de combats* dans [F4] : tu choisis les boxeurs et tu touches [10 %] des mises perdues." },
	{ id = "exclu.urssaf", cat = "exclu", emoji = "clipboard",
		texte = "L'*URSSAF* surveille les farms : déclare tes ventes dans l'appli *URSSAF* ([10 %]), ou prie pour qu'aucun contrôleur ne passe." },
	{ id = "exclu.urssaf_controle", cat = "exclu", emoji = "clipboard",
		texte = "Contrôle URSSAF : 15 secondes pour *Présenter* tes comptes, glisser une *Enveloppe* ou *Refuser*. Refuser, c'est 5 minutes de recherche." },
	{ id = "exclu.urssaf_conforme", cat = "exclu", emoji = "white_check_mark",
		texte = "Rien à cacher ? Sous 20 000 $ non déclarés, le contrôleur URSSAF tamponne *CONFORME*... et te paie [5 000 $] de sa poche." },
	{ id = "exclu.tueur", cat = "exclu", emoji = "dagger_knife",
		texte = "Quelqu'un te gêne ? Commande un contrat dans l'appli *Contrats* du téléphone : la cible, la mise, le délai. Un *tueur à gages* s'en charge." },
	{ id = "exclu.chasseur", cat = "exclu", emoji = "dart",
		texte = "Recherché ? Les *chasseurs de primes* le savent : ton nom, ta prime et le bâtiment où tu te caches, sur leur téléphone." },
	{ id = "exclu.mairie", cat = "exclu", emoji = "classical_building",
		texte = "Le *maire* choisit : démocratie ou dictature. En dictature, les taxes montent jusqu'à 50 % et l'URSSAF contrôle sans prévenir." },
	{ id = "exclu.capital", cat = "exclu", emoji = "chart_with_upwards_trend",
		texte = "*Kaven Capital* : 14 business à racheter, du café au palace du bord de mer. Ton empire rapporte pendant que tu joues." },
	{ id = "exclu.bac", cat = "exclu", emoji = "sleuth_or_spy",
		texte = "La *BAC* patrouille en civil, sous un faux nom. Pour toi, c'est un citoyen comme un autre... méfie-toi." },
	{ id = "exclu.grades", cat = "exclu", emoji = "cop",
		texte = "Gendarmerie : 11 grades, de *Gendarme adjoint volontaire* à *Général*. Ton temps de service te fait monter et t'ouvre de nouvelles armes : au total jusqu'à *Lieutenant*, puis le temps passé dans ton grade jusqu'à *Capitaine*. À partir de *Commandant*, le grade se remet en *cérémonie* une fois ton temps fait." },
	{ id = "exclu.carte", cat = "exclu", emoji = "card_index",
		texte = "Ta *carte d'identité* est dans tes armes : clic gauche pour la montrer à quelqu'un, clic droit pour la lire." },
	{ id = "exclu.sac", cat = "exclu", emoji = "handbag",
		texte = "Ton sac : prends l'objet *Inventaire*, clic gauche ramasse ce que tu vises, clic droit l'ouvre. Il te suit même après la mort." },


	{ id = "touches.f4", cat = "touches", emoji = "keyboard",
		texte = "[F4] : ton menu. Métiers, objets, armes, règlement : tout part de là." },
	{ id = "touches.tab", cat = "touches", emoji = "keyboard",
		texte = "[TAB] : la liste des joueurs connectés en ce moment." },
	{ id = "touches.telephone", cat = "touches", emoji = "iphone",
		texte = "[2] ou la molette : ton téléphone, clic gauche pour le lever. GPS, SMS, police, paris de boxe... La ville entière est dedans." },
	{ id = "touches.menuc", cat = "touches", emoji = "keyboard",
		texte = "Maintiens [C] : ton menu rapide (admin, 3e personne, sons, Discord). Avec une arme en main, [C] ouvre sa personnalisation." },
	{ id = "touches.f2", cat = "touches", emoji = "door",
		texte = "Une porte à vendre ? Regarde-la et appuie sur [F2] pour l'acheter." },
	{ id = "touches.mort", cat = "touches", emoji = "hospital",
		texte = "Mort ? [Espace] pour réapparaître après 10 secondes. Si un médecin est en service, attends-le : il peut te relever." },
	{ id = "touches.gps", cat = "touches", emoji = "world_map",
		texte = "Perdu ? Appli *Plans* du téléphone : banque, mine, hôpital, Fight club... Choisis un lieu, le GPS t'y emmène." },
	{ id = "touches.police17", cat = "touches", emoji = "rotating_light",
		texte = "Témoin d'un crime ? Appli *Police* du téléphone (le *17*) : ton appel arrive aux gendarmes en service." },
	{ id = "touches.perf", cat = "touches", emoji = "zap",
		texte = "Le serveur règle ton jeu à chaque arrivée pour plus de FPS. [!perf off] te rend tes anciens réglages, [!perf on] les remet." },
	{ id = "touches.advert", cat = "touches", emoji = "mega",
		texte = "Tu vends quelque chose, tu recrutes ? [/advert] suivi de ton texte : une annonce pour toute la ville." },
	{ id = "touches.parler", cat = "touches", emoji = "speech_balloon",
		texte = "[/w] pour chuchoter, [/y] pour crier, [/me] pour décrire une action. Et [//] pour parler hors du jeu." },
	{ id = "touches.aide", cat = "touches", emoji = "books",
		texte = "[!aide] dans le chat : les bases de Kaven en cinq lignes, quand tu veux." },


	{ id = "touches.voix", cat = "touches", emoji = "speaking_head_in_silhouette",
		texte = "[K] change ta voix : *chuchoter*, *parler* ou *crier*. Ou tape [!chuchoter], [!parler], [!crier]." },
	{ id = "touches.securite", cat = "touches", emoji = "lock",
		texte = "Arme en main, maintiens [Maj] et appuie sur [E] : elle passe en sécurité. Pareil pour la ressortir." },
	{ id = "touches.astuces", cat = "touches", si = function(ctx) return ctx.veteran end,
		texte = "Tu connais Kaven par cœur ? [!astuces off] coupe ces astuces, [!astuces on] les remet." },



	{ id = "touches.faim", cat = "touches", emoji = "hamburger", si = faimActive,
		texte = "La part de pizza sous ton kevlar, c'est ta faim : un cuisinier est en service. Un menu du McDonald's toutes les deux heures suffit, mangé tout de suite ou sorti de ton sac." },
	{ id = "touches.faim_vide", cat = "touches", emoji = "hamburger", si = faimActive,
		texte = "Ventre vide ? Ta vie descend doucement jusqu'à 10, jamais plus bas. Un burger, des frites et un soda te remplissent." },


	{ id = "police.menu", cat = "police", si = function(ctx) return ctx.police end,
		texte = "[{touche}] : ton menu. [B] maintenu : la radio, [J] la coupe. Les menottés se ramènent au geôlier du commissariat." },
	{ id = "police.primes", cat = "police", emoji = "moneybag", si = function(ctx) return ctx.police end,
		texte = "Chaque minute de peine rapporte [150 $] quand tu livres quelqu'un au geôlier, et [1 000 $] par appel au 17 où tu te rends." },
	{ id = "police.grades", cat = "police", emoji = "cop", si = function(ctx) return ctx.police end,

		texte = "Tes heures de service te font monter en grade : *Aspirant* (15 h) ouvre la *BAC* et le *PSIG*, *Lieutenant* (30 h) le *GIGN* sur candidature." },
	{ id = "police.braquage", cat = "police", emoji = "rotating_light", si = function(ctx) return ctx.police end,
		texte = "Un braquage déjoué rapporte [5 000 $] à partager entre les gendarmes présents." },
	{ id = "police.imprimante", cat = "police", emoji = "money_with_wings", si = function(ctx) return ctx.police end,
		texte = "Une *imprimante d'argent* détruite, c'est [10 000 $] pour toi." },
	{ id = "police.carte", cat = "police", emoji = "card_index", si = function(ctx) return ctx.police end,
		texte = "[/carte] sur un joueur menotté : tu lis sa carte d'identité." },


	{ id = "ville.maisons", cat = "ville", emoji = "house_with_garden",
		texte = "52 propriétés, de 5 000 à 50 000 $. Une maison s'achète en entier : regarde une porte à vendre et appuie sur [F2]." },
	{ id = "ville.deconnexion", cat = "ville", emoji = "house",
		texte = "Une propriété se libère quand tu te déconnectes : c'est un loyer de soirée, pas un placement." },
	{ id = "ville.colocataire", cat = "ville", emoji = "old_key",
		texte = "Invite un ami chez toi ([F2] sur ta porte) : il aura les clés lui aussi, gratuitement." },
	{ id = "ville.voitures", cat = "ville", emoji = "racing_car",
		texte = "La *Concession auto* : 40 voitures, de 20 000 $ à 8,5 millions. Essai gratuit d'une minute avant d'acheter." },
	{ id = "ville.revente", cat = "ville", emoji = "dollar",
		texte = "Revendre une maison te rend les deux tiers de son prix. Une voiture, la moitié." },

	{ id = "ville.look", cat = "ville", emoji = "billed_cap",
		texte = "Casquettes, lunettes, cagoules, masques, sacs à dos : tape [!look] et choisis ton style. 3 objets portés au plus." },
	{ id = "ville.nom", cat = "ville", emoji = "card_index",
		texte = "Changer de nom : guichet *État civil* de la mairie, gratuit et quand tu veux. La tenue aussi, au *Vestiaire*." },
	{ id = "ville.casino", cat = "ville", emoji = "slot_machine",
		texte = "Le *casino* : machines à sous, blackjack, roulette, roue de la fortune. Ce que tu y gagnes échappe à l'URSSAF." },
	{ id = "ville.lieux", cat = "ville", emoji = "world_map",
		texte = "Banque, bijouterie, mine, port, hôpital, Fight club... L'appli *Plans* du téléphone connaît toute la ville." },




	{ id = "boutique.carte", cat = "boutique", si = function(ctx) return not ctx.client end,
		texte = function()
			local K = KAVEN.Credits
			local function prix(id) local c = K and K.PrixCarte and K.PrixCarte(id) return c and c.toujours and K.Nombre(c.toujours) or "?" end
			return "Le VIP de Kaven, c'est une carte à toi pour toujours : *Gold* à [" .. prix("carte_gold") .. " Kristaux], *Platine* à [" .. prix("carte_platine")
				.. "], *Black* à [" .. prix("carte_black") .. "]. Chaque carte donne tout ce que donne celle d'en dessous. https://kavenrp.fr/boutique"
		end },
	{ id = "boutique.kristaux", cat = "boutique", emoji = "gem", si = function(ctx) return not ctx.client end,
		texte = "Les *Kristaux*, c'est la monnaie de la boutique : cartes, armes pour toujours, voitures, clés. Ta première recharge est doublée. [!kristaux]" },
	{ id = "boutique.afk", cat = "boutique", emoji = "gem",
		texte = function()
			local V = KAVEN.VIP
			return "Au *Salon AFK*, tu gagnes aussi [" .. ((V and V.Kristaux and V.Kristaux.AfkParHeure) or 15) .. " Kristaux] par heure, en plus de l'argent. [/afk]"
		end },
	{ id = "boutique.socle", cat = "boutique", si = function(ctx) return not ctx.client end,
		texte = "La *Carte Gold* : [500 000 $] chaque mois, +25 % sur ta paie et 80 props au lieu de 50." },
	{ id = "boutique.metiers", cat = "boutique", emoji = "crown", si = function(ctx) return not ctx.client end,

		texte = "Les métiers VIP du F4 (*Gérant du casino*, *Chasseur de primes*) s'ouvrent avec la Carte Gold. *Le Tueur à gages*, avec la Platine. *L'URSSAF* et le *Hacker*, avec la Black." },
	{ id = "boutique.engagement", cat = "boutique", si = function(ctx) return not ctx.client end,
		texte = "Ta carte, tu la paies une fois et elle reste à toi pour toujours : pas d'abonnement, rien à renouveler." },
	{ id = "boutique.famille", cat = "boutique", emoji = "busts_in_silhouette", si = function(ctx) return not ctx.client end,
		texte = "*Ta famille* se prend en permanent sur la boutique : crée ta propre famille et deviens son chef. La rejoindre, elle, reste gratuit." },

	{ id = "boutique.builder", cat = "boutique", emoji = "building_construction",
		si = function() local V = KAVEN.VIP return not (V and V.A and V.A(LocalPlayer(), "pack_builder")) end,
		texte = "Tu construis ? Le *Pack Builder* : [200 props] au lieu de 50, toute ta base collée d'un coup au Duplicateur, et le Stacker. Payé une fois, à toi pour toujours. https://kavenrp.fr/boutique" },
	{ id = "boutique.glock", cat = "boutique", si = function(ctx) return not ctx.client end,
		texte = "Avec n'importe quelle carte, un Glock-18 et un caillou t'attendent à chaque apparition (hors police)." },

	{ id = "boutique.munitions", cat = "boutique", emoji = "infinity",
		si = function() local V = KAVEN.VIP return not (V and V.A and V.A(LocalPlayer(), "munitions_infinies")) end,
		texte = "Marre de racheter des balles ? Les *munitions infinies* : ta réserve ne se vide plus jamais, sur toutes tes armes. Payé une fois, à toi pour toujours. https://kavenrp.fr/boutique" },
	{ id = "boutique.serveur", cat = "boutique", emoji = "heart", si = function(ctx) return not ctx.client end,
		texte = "La boutique fait vivre le serveur : hébergement, addons, nouveautés. Tout est détaillé avant de payer : https://kavenrp.fr/boutique" },
	{ id = "boutique.commande", cat = "boutique", si = function(ctx) return not ctx.client end,
		texte = "[!boutique] ouvre la boutique de Kaven dans ton navigateur Steam." },


	{ id = "discord.lien", cat = "discord",
		texte = "Le Discord de Kaven : annonces, événements, recrutement et tickets. https://discord.gg/kavenrp" },


	{ id = "discord.staff", cat = "discord", emoji = "raising_hand",
		texte = "Kaven recrute des modérateurs. Candidature sur le Discord : https://discord.gg/kavenrp" },


	{ id = "discord.createurs", cat = "discord", emoji = "video_camera",
		texte = "Fais des TikToks sur Kaven et gagne des *Kristaux* : plus ta vidéo fait de vues, plus tu gagnes. Appuie sur [F11] pour commencer." },
	{ id = "discord.menuc", cat = "discord", emoji = "keyboard",
		texte = "Maintiens [C] puis *Discord* : le lien du serveur s'ouvre direct." },
}











local CHEF = { emoji = "crown",
	texte = "Tu tiens ton gang et tu as la matraque ; crochet et keypad cracker au *Vendeur d'armes*. Racket (un gendarme en ville au moins) : arme en main, vise et appuie sur [G]." }
local GANG = { emoji = "busts_in_silhouette",
	texte = "Tu peux braquer : banque, bijouterie, armurerie, Brinks (2 gendarmes en ville au moins, 3 pour la banque). Tu démarres sans arme : passe voir le *Vendeur d'armes*." }


local POLICE = { emoji = "police_car",
	texte = "[B] maintenu : la radio, [J] la coupe (sa touche se change dans ton menu). Menotte, puis ramène au geôlier du commissariat : [150 $] par minute de peine." }








local RETIREES = {}
for _, id in ipairs({

	"argent.heure", "argent.mineur", "argent.petrole", "argent.bitcoin", "argent.eboueur", "argent.smoothie",
	"argent.cuisinier", "argent.alcool", "argent.meth", "argent.distributeur", "argent.declarer", "argent.imprimante",
	"argent.caisses",

	"touches.f4", "touches.tab", "metiers.changer", "metiers.salaire", "caisses.equiper", "debut.chat",

	"touches.f2", "touches.aide", "ville.lieux", "discord.menuc", "exclu.accessoires", "exclu.ring_paris",
	"metiers.organisateur", "caisses.ouvrir", "aide.ticket_suivi",
	"aide.ticket_reponse", "aide.menuc", "aide.bases", "aide.debutant", "exclu.grades",

	"exclu.sac", "exclu.carte", "exclu.bac", "exclu.chasseur", "exclu.mairie", "exclu.urssaf_conforme", "metiers.xp",
	"braquages.depots", "ville.colocataire", "ville.revente", "cadeaux.grace", "cadeaux.pseudo", "caisses.dernier",
	"caisses.serie", "caisses.eclats", "boutique.engagement", "boutique.glock", "boutique.serveur",




	"braquages.banque", "exclu.armes", "aide.victime", "metiers.brinks", "aide.sanction",
	"aide.plainte", "aide.bug", "metiers.medecin", "metiers.vendeur", "metiers.maire", "metiers.entrepreneur",
	"metiers.gangs", "braquages.armurerie", "braquages.brinks", "braquages.mairie", "braquages.bijouterie",
	"exclu.tueur", "exclu.capital", "exclu.ring_orga",

	"braquages.mallette",


	"braquages.crochet", "braquages.outils", "braquages.qui", "braquages.racket", "braquages.recherche",
}) do RETIREES[id] = true end
for i = #G.Messages, 1, -1 do
	if RETIREES[G.Messages[i].id] then table.remove(G.Messages, i) end
end

G.Fiches = {
	citoyen = { emoji = "busts_in_silhouette",
		texte = "Pas de patron : trouve un métier dans [F4], lance ton affaire, ou profite juste de la ville." },
	vendeurarmes = { emoji = "shopping_bags",
		texte = "Commande tes armes CS:GO dans [F4], onglet *Armement*, puis revends-les. Ta marge est limitée à 40 %, et la police te surveille." },
	casino = { emoji = "slot_machine",
		texte = "Tu tiens le casino de la ville : accueille les joueurs, anime les tables. Tout le monde finit par passer chez toi." },
	depanneur = { emoji = "wrench",
		texte = "Une panne, un accident ? C'est toi qu'on appelle : tu te déplaces, tu répares, tu factures." },
	journaliste = { emoji = "video_camera",
		texte = "Fusillade, élection, scandale : sois le premier sur place. Filme, interviewe, raconte la ville." },
	organisateur = { emoji = "boxing_glove",
		texte = "Toute la ville parie sur tes combats dans l'appli *Le Ring* du téléphone, et tu touches [10 %] des mises perdues." },
	banquier = { emoji = "bank",
		texte = "Tu as toutes les clés de la banque. Surveille les coffres : quand ça tourne mal, c'est toi que la police appelle." },

	parrain = CHEF, chefyakuza = CHEF, chefbloodz = CHEF, chefcripz = CHEF,
	mafieux = GANG, yakuza = GANG, bloodz = GANG, cripz = GANG,
	tueur = { emoji = "dagger_knife",
		texte = "Les contrats arrivent sur ta *tablette* : la cible, le prix. Accepte, repère-la aux *jumelles*, choisis ton moment. Pas de commande ? La maison a toujours un témoin à faire taire." },


	gendarme = POLICE,
	raid = { emoji = "rotating_light",
		texte = "Assaut, tireur d'élite, brécheur ou médecin : tu sors quand une patrouille ne suffit plus. [B] maintenu : la radio, [J] la coupe." },
	bac = { emoji = "sleuth_or_spy",
		texte = "En civil, sous un faux nom : pour la ville, tu es un citoyen. Pour la gendarmerie, tu es celui qui voit tout." },
	commissaire = { emoji = "cop",
		texte = "Ton ordinateur, au bureau de l'étage : promotions, sanctions, cérémonies, convocations, la liste du GIGN." },

	psig = { emoji = "shield",
		texte = "Tu patrouilles, et quand ça tire tu arrives le premier : tu tiens la zone. Si ça dépasse, [F2] : *Demander le GIGN*." },

	colonelgign = { emoji = "rotating_light",
		texte = "Tu commandes le GIGN : sa liste, ses promotions, ses instructeurs, au PC du commissariat. Ton nom de code passe avant ton nom." },
	chasseur = { emoji = "dart",
		texte = "Un avis de recherche tombe : l'appli *Primes* te dit qui, combien et où. Ramène-le menotté au geôlier : prime entière." },
	securite = { emoji = "shield",
		texte = "Fais-toi embaucher par un commerce ou un événement. Tu surveilles, tu dissuades, mais tu ne peux arrêter personne." },
	brinks = { emoji = "truck",
		texte = "Prends tes missions au PNJ *Missions Brinks* de la banque ; ton fourgon t'attend au garage. [8 %] de chaque transfert pour toi." },

	maire = { emoji = "classical_building",
		texte = "L'ordinateur de ton bureau ([E]) : lois, couvre-feu, annonces, loterie, régime. Tu es élu... et tu peux être renversé." },
	garde = { emoji = "shield",
		texte = "Ne lâche jamais le maire : sans maire, pas de garde. Ton équipement ne se jette pas." },

	mineur = { emoji = "pick",
		texte = "Pose une *Caisse à gravier* sous la roche avant de piocher : le minerai tombe dedans. Puis raffine, fonds et vends tes lingots." },
	foreur = { emoji = "oil_drum",
		texte = "Achète ton *Kit de construction* dans [F4], monte ta tour sur une zone de forage du port, puis pompe et raffine." },
	smoothie = { emoji = "tropical_drink",
		texte = "Achète ton *Bar à smoothies* dans [F4], puis coupe, mixe et vends aux passants. Bien placé, il rapporte gros." },

	cuisinier = { emoji = "hamburger",
		texte = "Ta cuisine est prête : achète ton *Passe-plats* dans [F4], prends tes ingrédients dans les *boîtes*, grille, monte, sers à temps. Tant que tu es en service, toute la ville a faim." },
	bitcoin = { emoji = "computer",
		texte = "Pose ta *Baie* et tes *Cartes* ([F4], onglet *Entités*), branche le courant (panneau solaire ou groupe). Tu vends depuis la baie." },
	entrepreneur = { emoji = "chart_with_upwards_trend",
		texte = "Ta tablette : clic gauche pour *Kaven Capital*, clic droit pour tes dossiers. Commence par un petit business, et grandis." },

	alcool = { emoji = "beer",
		texte = "Fermente, distille, remplis tes bocaux. L'acheteur de la grange, à la ferme, les prend de [2 700 à 3 300 $]." },
	meth = { emoji = "warning",
		texte = "Monte ta *Tente de labo*, puis achète machines et ingrédients dans ta *Caisse d'équipement*. Garde ton masque à gaz." },
	hacker = { emoji = "computer",
		texte = "Clic gauche : ton PC s'ouvre. Choisis un téléphone à moins de 20 m, puis [ESPACE] quand la lettre rouge passe dans le viseur. Raté, la police te suit à la trace." },

	medecin = { emoji = "ambulance",
		texte = "Tiens [E] 5 secondes sur un corps pour le relever. En service, les morts t'attendent une minute au lieu de réapparaître." },


	urssaf = { emoji = "clipboard",
		texte = "Ton *porte-bloc* : clic gauche sur un joueur pour le contrôler, clic droit sur une machine pour la sceller. Avant de sanctionner, joue la scène : présente-toi, explique, discute. Jamais à la chaîne." },

	bus = { emoji = "bus",
		texte = "Prends ton service au [F2], ton bus au dépôt de la gare routière, puis suis le tracé vert. À chaque arrêt, 3 secondes portes ouvertes : c'est payé." },
	eboueur = { emoji = "wastebasket",
		texte = "Ton aspirateur vide les bouches d'égout (60 kg chacune). Revends au kilo à la machine du garage des services." },


	["Criminels"] = GANG,
	["Police"] = POLICE,
}



for _, cle in ipairs({ "citoyen", "casino", "depanneur", "journaliste", "banquier", "securite" }) do G.Fiches[cle] = nil end













local POLICE_F2 = "Appuie sur [{touche}] pour ton menu : carrière, appels, avis de recherche. Un appel au 17 s'affiche ? [{touche}] pour le prendre. L'armurerie du commissariat ([E] sur le casier) : tes armes, tes munitions."
G.ToucheMetier = {
	gendarme = { emoji = "police_car", texte = POLICE_F2 },
	commissaire = { emoji = "cop", texte = POLICE_F2 },
	raid = { emoji = "rotating_light",
		texte = "Appuie sur [{touche}] pour ton menu : carrière, appels, avis de recherche. Ta spécialité s'y change au commissariat ou à un véhicule du GIGN (grenades du poste comprises), et tes grenades se rechargent à l'armurerie." },
	bac = { emoji = "sleuth_or_spy",
		texte = "Appuie sur [{touche}] pour ton menu : ta carrière, les avis de recherche. Au commissariat, ta couverture s'y change." },
	chasseur = { emoji = "dart",
		texte = "Appuie sur [{touche}] pour voir ta carrière de chasseur : ton grade, tes primes, le classement." },
	organisateur = { emoji = "boxing_glove",
		texte = "Appuie sur [{touche}] pour ton menu du Ring : choisis deux joueurs, ils acceptent sur leur téléphone, et tu lances le combat." },


	pompier = { emoji = "fire_engine",
		texte = "Appuie sur [{touche}] pour ton menu de pompier : ta carrière, les feux en cours et la caserne, tes réglages." },
	bus = { emoji = "bus",
		texte = "Appuie sur [{touche}] pour prendre ton service, puis monte au volant d'un bus au dépôt de la gare routière : ta ligne démarre, le tracé vert te mène d'arrêt en arrêt." },
}

