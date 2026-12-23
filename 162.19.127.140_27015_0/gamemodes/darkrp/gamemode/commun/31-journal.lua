-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/31-journal.lua












KAVEN.Journal = KAVEN.Journal or {}

local J = KAVEN.Journal



J.Net = {
	menu = "kvn_journal_menu",
	data = "kvn_journal_data",
}

J.Actions = {
	recherche = 1,
	recap     = 2,
	morts     = 3,
	argent    = 4,

	combats   = 5,
	combat    = 6,
}

if SERVER then
	for _, n in pairs(J.Net) do util.AddNetworkString(n) end
end









J.Categories = {
	{ cle = "morts",        nom = "Morts & combats",        ton = "danger",       icone = "icon16/bomb.png",
	  types = { "kill", "combat", "taser", "assomme", "depouille" } },
	{ cle = "police",       nom = "Police & justice",       ton = "police",       icone = "icon16/shield.png",
	  types = { "arrest", "unarrest", "wanted", "unwanted", "warrant", "unwarrant", "menotte", "demenotte",
	            "fouille", "confiscation", "prison", "service_police", "demote", "couvre_feu", "licence" } },


	{ cle = "metiers",      nom = "Metiers & noms",         ton = "metier",       icone = "icon16/user_suit.png",
	  types = { "job_change", "job_refuse", "job_level_up", "nom_change", "vote", "niveau_recompense" } },
	{ cle = "argent",       nom = "Argent & achats",        ton = "argent",       icone = "icon16/money.png",
	  types = { "money_faucet", "money_sink", "transfer", "purchase", "credit_grant", "achat_f4",
	            "argent_lache", "argent_ramasse", "argent_donne", "cheque", "cheque_encaisse", "cheque_dechire", "paiement_tpe",
	            "tirage", "loterie", "vehicule_achat", "vehicule_vente", "imprimante_retrait",
	            "caisse_cles", "caisse_skin", "caisse_marche" } },

	{ cle = "objets",       nom = "Armes & objets",         ton = "objets",       icone = "icon16/package.png",
	  types = { "arme_equipee", "kevlar", "arme_lachee", "arme_ramassee", "caisse_ouverte", "sac_range", "sac_sorti",
	            "sac_donne" } },
	{ cle = "chat",         nom = "Chat & annonces",        ton = "chat",         icone = "icon16/comments.png",
	  types = { "chat", "avis", "agenda" } },
	{ cle = "construction", nom = "Construction & physgun", ton = "construction", icone = "icon16/bricks.png",
	  types = { "prop_spawn", "tool_used", "ent_spawn", "physgun", "annuler" } },
	{ cle = "biens",        nom = "Portes & vehicules",     ton = "biens",        icone = "icon16/key.png",
	  types = { "porte_achat", "porte_vente", "porte_verrou", "coproprio", "crochetage", "belier", "keypad_crack",
	            "vehicule_sortie", "vehicule_monte", "vehicule_descend" } },
	{ cle = "vie",          nom = "Conflits & vie",         ton = "vie",          icone = "icon16/group.png",
	  types = { "racket", "raid", "family_event", "territory_capture", "production_start", "production_collect",
	            "braquage", "braquage_fin", "loi", "imprimante_piratee", "imprimante_detruite", "piratage" } },




	{ cle = "securite",     nom = "Signalements",           ton = "securite",     icone = "icon16/error.png",
	  types = { "report" } },
	{ cle = "triche",       nom = "Anti-triche",            ton = "securite",     icone = "icon16/error.png", fondateurs = true,
	  types = { "cheat_flag", "ac_sanction" } },

	{ cle = "connexions",   nom = "Connexions",             ton = "calme",        icone = "icon16/status_online.png",
	  types = { "connect_attempt", "first_spawn", "session_start", "afk", "session_end", "deconnexion" } },


	{ cle = "systeme",      nom = "Systeme & reseau",     ton = "systeme",      icone = "icon16/cog.png", admin = true,
	  types = { "net_reject", "config_change", "flag_set", "load_step",
	            "source_declared", "account_linked", "welcome_claim", "streak_day", "ui_fallback" } },
}

J.FamillesAdmin = {}
J.FamillesFondateurs = {}
J.TypeVersCategorie = {}
for _, cat in ipairs(J.Categories) do
	if cat.admin then J.FamillesAdmin[cat.cle] = true end
	if cat.fondateurs then J.FamillesFondateurs[cat.cle] = true end
	for _, typ in ipairs(cat.types) do J.TypeVersCategorie[typ] = cat.cle end
end

function J.CategorieDe(typ)
	return J.TypeVersCategorie[typ] or "systeme"
end





J.TypesJournal = {
	combat           = "echange de coups entre deux joueurs, avec ou sans mort : degats, armes, issue",
	taser            = "coup de taser : tireur, cible",
	assomme          = "joueur assomme (kidnapping) : par qui",
	depouille        = "armes confisquees a un joueur assomme",
	unarrest         = "sortie de prison : par qui",
	wanted           = "avis de recherche pose : par qui, raison",
	unwanted         = "avis de recherche leve",
	warrant          = "mandat de perquisition : par qui, raison",
	unwarrant        = "mandat leve",
	menotte          = "menotte : par qui",
	demenotte        = "demenotte : par qui",
	fouille          = "fouille au detecteur : armes trouvees",
	confiscation     = "armes confisquees au detecteur",
	prison           = "ecroue au geolier : duree, infractions",
	service_police   = "prise ou fin de service de police",
	demote           = "retrogradation : par qui, raison",
	couvre_feu       = "couvre-feu lance ou leve",
	nom_change       = "nom RP change",
	achat_f4         = "achat au F4 : quoi, prix",
	argent_lache     = "argent pose au sol",
	argent_ramasse   = "argent ramasse",
	argent_donne     = "argent donne a un joueur (/give)",
	cheque           = "cheque ecrit",
	cheque_encaisse  = "cheque ramasse",
	cheque_dechire   = "cheque dechire",

	paiement_tpe     = "paiement par carte au terminal d'un commerce",
	tirage           = "tirage au sort : lot, gagnant, participants",
	vehicule_achat   = "voiture achetee au concessionnaire",
	vehicule_vente   = "voiture revendue au concessionnaire",
	arme_lachee      = "arme lachee au sol (/drop)",
	arme_ramassee    = "arme ramassee au sol",
	caisse_ouverte   = "caisse d'armes ouverte",
	sac_range        = "objet range dans le sac",
	sac_sorti        = "objet sorti du sac",
	sac_donne        = "objet du sac donne a un joueur",
	avis             = "panneau d'affichage pose : texte",
	agenda           = "agenda modifie : texte",
	ent_spawn        = "entite, vehicule, PNJ, ragdoll ou arme fait apparaitre (menu Q)",
	physgun          = "physgun sur le bien d'un autre ou sur un joueur",
	annuler          = "annulation (Z) : quoi",
	porte_achat      = "porte ou propriete achetee",
	porte_vente      = "porte ou propriete revendue",
	porte_verrou     = "porte verrouillee ou deverrouillee",
	crochetage       = "crochetage : debut, reussite, echec",
	belier           = "coup de belier",
	keypad_crack     = "keypad cracke",
	vehicule_sortie  = "vehicule sorti (garage, menu)",
	vehicule_monte   = "monte dans un vehicule",
	vehicule_descend = "descend d'un vehicule",
	braquage         = "braquage lance",
	braquage_fin     = "braquage fini : reussi ou non, butin",
	loi              = "loi ajoutee, retiree ou lois remises a zero",
	deconnexion      = "deconnexion : motif (crash, kick, ban, quitte)",
	imprimante_retrait  = "argent retire d'une imprimante OnePrint : combien, a qui elle est",
	imprimante_piratee  = "imprimante OnePrint piratee : par qui, a qui",
	imprimante_detruite = "imprimante OnePrint detruite : par qui, a qui",

	loterie          = "loterie du maire : lancee (mise), participation, tirage (gagnant, gain)",
	licence          = "permis d'arme donne : par qui, a qui",
	coproprio        = "co-proprietaire d'une porte ajoute ou retire : par qui, qui",
	vote             = "vote lance (metier, retrogradation) : question, cible",
	afk              = "passe AFK ou revenu",

	arme_equipee     = "arme recue : laquelle, d'ou (sac, armurerie, PNJ, dotation, staff, au sol...)",
	kevlar           = "kevlar enfile : armure avant et apres, d'ou (gilet, station, dotation...)",
}




J.TypesPurgeables = {
	"chat", "prop_spawn", "tool_used", "combat", "taser", "physgun", "ent_spawn", "annuler",
	"porte_verrou", "vehicule_sortie", "vehicule_monte", "vehicule_descend", "arme_lachee", "arme_ramassee",
	"caisse_ouverte", "sac_range", "sac_sorti", "deconnexion", "crochetage", "belier", "arme_equipee", "kevlar",
}



function J.EstFondateur(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end


	if SERVER then
		local F = KAVEN.Fondateurs
		return F ~= nil and F.Est(ply) == true
	end
	local P = KAVEN.Protections
	local g = ply:GetUserGroup()
	for _, f in ipairs(P and P.Fondateurs or { "fondateur" }) do
		if g == f then return true end
	end
	return false
end





function J.TypesPour(cles, superadmin, fondateur)
	local vus, sortie = {}, {}
	for _, cat in ipairs(J.Categories) do
		if (not cles or cles[cat.cle]) and (superadmin or not cat.admin) and (fondateur or not cat.fondateurs) then
			for _, typ in ipairs(cat.types) do
				if not vus[typ] then vus[typ] = true; sortie[#sortie + 1] = typ end
			end
		end
	end
	return sortie
end






J.Lieux = {
	{ "la mairie", -6468, 3980, 64 }, { "l'étage de la mairie", -6950, 3300, 720 },
	{ "le commissariat", -9824, 2560, 8 }, { "l'hôpital", -2300, 2250, 64 },
	{ "la caserne des services publics", -7370, 5550, 8 }, { "la banque", -5450, 5470, 32 },
	{ "le garage du dépanneur", -3650, 4050, 8 }, { "la mine", 5450, 11500, 0 },
	{ "la plage", 2800, 11550, -26 }, { "le port", 6200, -700, 8 }, { "le Pizza Hut", -3800, 8440, 8 },
	{ "la salle du staff (sous la carte)", -6920, 6624, -1216 },
}


do
	local V2 = KAVEN.V2
	if V2 and V2.Actif() then
		local function centre(nom, chemin)
			local v = V2.Vec(V2.D(chemin))
			if not v then return end
			for _, l in ipairs(J.Lieux) do
				if l[1] == nom then l[2], l[3], l[4] = v.x, v.y, v.z return end
			end
			J.Lieux[#J.Lieux + 1] = { nom, v.x, v.y, v.z }
		end
		centre("le commissariat", "commissariat.centre")
		centre("le GIGN", "commissariat.apparitions.gign.centre")
		centre("le casino", "casino.centre")
	end

	local V3 = KAVEN.V3
	if V3 and V3.Actif() then
		for _, l in ipairs({ { "la gare routière", "lieux.gare_routiere.reperes.hall" }, { "l'usine", "lieux.usine.reperes.cour" },
			{ "l'hôtel Castelmar", "lieux.palace.reperes.hall" }, { "le front de mer", "front_de_mer.reperes.promenade" },
			{ "la plage du Cabanon", "front_de_mer.reperes.plage" }, { "la jetée", "lieux.jetee.reperes.plateforme" },
			{ "les villas de la colline", "lieux.villas.reperes.placette" } }) do
			local v = V3.Vec(V3.D(l[2]))
			if v then J.Lieux[#J.Lieux + 1] = { l[1], v.x, v.y, v.z } end
		end

		if V3.D("lieux.mcdo") then
			for _, l in ipairs(J.Lieux) do
				if l[1] == "le Pizza Hut" then l[1] = "le McDonald's" end
			end
		end
	end
end

do
	local d = KAVEN.Terminal and KAVEN.Terminal.Cartes and KAVEN.Terminal.Cartes.rp_rockford_kaven
	if d then
		local function lieu(nom, p) J.Lieux[#J.Lieux + 1] = { nom, p.x, p.y, p.z } end
		local t = (d.terminal.boite.min + d.terminal.boite.max) / 2
		lieu("le Terminal", Vector(t.x, t.y, d.terminal.arrivee.sol))

		lieu("la pause AFK", d.salon.centre)
		if d.defi then lieu("le Défi", (d.defi.boite.min + d.defi.boite.max) / 2) end
		lieu("l'aile du staff", d.staff.hall.centre)
		for _, s in ipairs(d.staff.salles or {}) do lieu("la salle « " .. s.nom .. " »", s.centre) end
	end
end

local function lieuA(n) if string.sub(n, 1, 3) == "le " then return "au " .. string.sub(n, 4) end return "à " .. n end
local function lieuPres(n) if string.sub(n, 1, 3) == "le " then return "près du " .. string.sub(n, 4) end return "près de " .. n end
function J.LieuPres(x, y, z)
	if not (x and y and z) or not KAVEN.Cartes.EstRockford() then return nil end
	local best, bd = nil, math.huge
	for _, l in ipairs(J.Lieux) do
		local d = (l[2] - x) ^ 2 + (l[3] - y) ^ 2 + ((l[4] - z) * 2) ^ 2
		if d < bd then best, bd = l[1], d end
	end
	if bd < 900 ^ 2 then return lieuA(best) end
	if bd < 2500 ^ 2 then return lieuPres(best) end
	return nil
end




J.Motifs = {
	arrivee       = { nom = "Argent d'arrivee",         sens = "+" },
	salaire       = { nom = "Salaire",                  sens = "+" },
	production    = { nom = "Production",                sens = "+" },
	prime         = { nom = "Prime",                    sens = "+" },
	vente         = { nom = "Vente",                    sens = "+" },
	achat         = { nom = "Achat",                    sens = "-" },
	loyer         = { nom = "Loyer / taxe",             sens = "-" },
	amende        = { nom = "Amende",                   sens = "-" },
	mort          = { nom = "Perte a la mort",          sens = "-" },
	transfert     = { nom = "Transfert entre joueurs",  sens = "=" },
	vol           = { nom = "Vol",                      sens = "=" },
	boutique      = { nom = "Achat boutique",           sens = "+" },
	vip_bonus     = { nom = "Bonus VIP",                sens = "+" },
	tirage        = { nom = "Tirage au sort",           sens = "+" },
	correction    = { nom = "Correction Regie",         sens = "=" },


	staff         = { nom = "Salaire du staff",         sens = "+" },
	banque        = { nom = "Banque (fondateur)",       sens = "=" },

	tpe           = { nom = "Paiement par carte",       sens = "=" },
	inconnu_plus  = { nom = "DarkRP (non declare)",     sens = "+" },
	inconnu_moins = { nom = "DarkRP (non declare)",     sens = "-" },
}
J.OrdreMotifs = {
	"salaire", "staff", "production", "prime", "vente", "boutique", "vip_bonus", "tirage", "arrivee",
	"achat", "loyer", "amende", "mort",
	"transfert", "tpe", "vol", "correction", "banque", "inconnu_plus", "inconnu_moins",
}


J.Origines = {
	ch_bitminers = "Bitcoins (minage)", zeros_methlab2 = "Meth", zeros_oilrush = "Pétrole", zeros_weedfarm = "Weed",
	zeros_pizzamaker = "Pizzeria", zeros_yeastbeast = "Alcool (YeastBeast)", zeros_retrominingsystem = "Mine",
	zeros_trashman = "Éboueur", zeros_fruitslicer = "Fruits (FruitSlicer)", zeros_pyrozooka = "Pyrozooka",

	realistic_fastfood = "McDonald's (Fast Food)", zeros_growop2 = "Weed (GrowOP 2)", zclib = "Weed (GrowOP 2)",

	winemaking_system = "Vin (Winemaking)", tlib = "Vin (Winemaking)",
	oneprint = "Imprimante (OnePrint)", cash_logistics_system = "Convoi de fonds", advanced_jewelry_robbery = "Bijouterie",
	advanced_robbery = "Braquage", darkrp_essentials = "DarkRP Essentials",
	realistic_cardealer = "Concession", slownls_atm = "Distributeur",
	pcasino = "Casino", kvn_casino = "Casino KAVEN", kidnapping = "Kidnapping", leveling_system = "Niveaux",
	kvn_urssaf = "URSSAF", kvn_pompiers = "Pompiers", kvn_chasseur = "Chasseur de primes", kvn_hacker = "Piratage",
	kvn_faussaire = "Faussaire", kvn_mallette = "Mallette", kvn_police = "Police KAVEN", kvn_event = "Événement",
	kvn_recompenses = "Récompenses", kvn_telephone = "Téléphone", kvn_mairie = "Mairie", kaven_capital = "Kaven Capital",
	kvn_inventaire = "Inventaire", kvn_bateaux = "Bateaux", kvn_combat = "Combat", kvn_staff = "Staff",
	kaven_tickets = "Tickets", bricks_sweps = "Bricks SWEPs", sh_accessory_system = "Accessoires",

	sam = "Commande du staff (SAM)", kvn_pnj = "PNJ vendeur", kvn_scripts_serveur = "Scripts du serveur",
	kvn_glide_3389728250 = "Glide (relevé après un accident)", bodygroupr = "Vestiaire", kvn_perso = "Vestiaire",
	kvn_carte = "Carte d'identité", cuffs = "Menottes (Cuffs)",
	["darkrp:money"] = "DarkRP (argent : /give, /dropmoney, chèques)", ["darkrp:base"] = "DarkRP (achats)",
	["darkrp:doorsystem"] = "Portes", ["darkrp:hitmenu"] = "Contrats (tueur à gages)", ["darkrp:hungermod"] = "Nourriture",
	["darkrp:f4menu"] = "Menu F4", ["darkrp:jobs"] = "Métiers", ["darkrp:events"] = "Événements DarkRP",
	["darkrp:police"] = "Police DarkRP", ["darkrp:workarounds"] = "DarkRP", darkrp = "DarkRP",
}
function J.Origine(o)
	if not o or o == "" then return nil end
	if J.Origines[o] then return J.Origines[o] end
	local kv = string.match(o, "^kaven:%d*%a?%-?(.+)$")
	if kv then return "KAVEN (" .. string.gsub(kv, "%-", " ") .. ")" end
	return o
end

function J.Motif(cle)
	return J.Motifs[cle] or { nom = tostring(cle or "?"), sens = "=" }
end

