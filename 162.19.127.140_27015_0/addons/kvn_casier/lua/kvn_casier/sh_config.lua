-- oink.industries
-- lua source: addons/kvn_casier/lua/kvn_casier/sh_config.lua








KvnCasier = KvnCasier or {}
local KC = KvnCasier

KC.Version = "1.0.0"




KC.Gravites = {
	[1] = { nom = "Faible", points = 1 },
	[2] = { nom = "Moyen",  points = 2 },
	[3] = { nom = "Fort",   points = 3 },
}






local JOUR = 1440
KC.Paliers = {
	{ points = 6,  minutes = 1 * JOUR },
	{ points = 9,  minutes = 3 * JOUR },
	{ points = 12, minutes = 7 * JOUR },
	{ points = 15, minutes = 21 * JOUR },
	{ points = 18, minutes = 90 * JOUR },
}
KC.PalierPas = 3


KC.MoisActif = 2

KC.MoisRecidiveBan = 2


KC.PointParFauteEnPlus = 1
KC.FautesMax = 4




KC.RaisonsWarn = {

	{ id = "pseudo_rp",      nom = "Pseudo non RP",                    gravite = 1, serveur = "rp", aide = "Nom et prénom RP obligatoires, sans chiffre ni pseudo." },
	{ id = "abus_me",        nom = "Abus de /me ou /advert",           gravite = 1, serveur = "rp", aide = "Spam, HRP ou action impossible dans un /me ou un /advert." },
	{ id = "hrp_micro",      nom = "HRP au micro en scène",            gravite = 1, serveur = "rp", aide = "Parler hors RP au micro pendant une scène." },
	{ id = "nopain",         nom = "NoPain",                           gravite = 1, serveur = "rp", aide = "Ne pas jouer la douleur après une blessure." },
	{ id = "sommations",     nom = "Sommations flash",                 gravite = 1, serveur = "rp", aide = "Sommations trop rapides pour qu'on puisse réagir." },
	{ id = "bhop",           nom = "Bhop, jumpshot ou head glitch",    gravite = 1, serveur = "rp", aide = "Sauts en boucle, tir en sautant, tête qui dépasse d'un mur." },
	{ id = "conduite",       nom = "Conduite abusive",                 gravite = 1, serveur = "rp", aide = "Conduite dangereuse ou irréaliste sans raison RP." },
	{ id = "camper",         nom = "Camper après un cambriolage",      gravite = 1, serveur = "rp", aide = "Rester sur place après un cambriolage." },
	{ id = "imprimantes",    nom = "Imprimantes en AFK",               gravite = 1, serveur = "rp", aide = "Imprimantes qui tournent pendant plus de 10 min d'AFK." },



	{ id = "base",           nom = "Base non conforme",                gravite = 2, serveur = "rp", aide = "Seulement si la modification demandée en jeu n'a pas été faite." },

	{ id = "winrp",          nom = "WinRP",                            gravite = 2, serveur = "rp", aide = "Jouer pour gagner et pas pour le RP : refuser de perdre une scène, tout faire pour s'en sortir." },


	{ id = "nofear_leger",   nom = "No fear léger",                    gravite = 2, serveur = "rp", aide = "Ne pas jouer la peur face à un danger, sans que ça change la scène." },

	{ id = "propsblock",     nom = "Props block",                      gravite = 2, serveur = "rp", aide = "Bloquer une porte, un passage ou un joueur avec des props." },
	{ id = "nlr",            nom = "NLR",                              gravite = 2, serveur = "rp", aide = "Retour sur les lieux de sa mort." },
	{ id = "powergaming",    nom = "Powergaming",                      gravite = 2, serveur = "rp", aide = "Imposer une action à l'autre sans lui laisser le choix." },
	{ id = "traver",         nom = "Traver",                           gravite = 2, serveur = "rp", aide = "Passer à travers un mur, une porte ou un prop." },
	{ id = "freepunch",      nom = "Freepunch",                        gravite = 2, serveur = "rp", aide = "Frapper sans raison RP." },
	{ id = "free_arrest",    nom = "Free arrest",                      gravite = 2, serveur = "rp", aide = "Arrêter sans raison valable." },
	{ id = "free_warrant",   nom = "Free warrant",                     gravite = 2, serveur = "rp", aide = "Mandat ou avis de recherche sans raison valable." },
	{ id = "braquage",       nom = "Braquage ou otage non conforme",   gravite = 2, serveur = "rp", aide = "Braquage ou prise d'otage qui ne suit pas le règlement." },
	{ id = "arme_metier",    nom = "Arme interdite pour son métier",   gravite = 2, serveur = "rp", aide = "Porter une arme que son métier n'a pas le droit d'avoir." },
	{ id = "abus_metier",    nom = "Abus de métier",                   gravite = 2, serveur = "rp", aide = "Utiliser son métier hors de son rôle." },
	{ id = "soin_scene",     nom = "Soin ou kevlar en scène",          gravite = 2, serveur = "rp", aide = "Se soigner ou reprendre du kevlar pendant une scène." },
	{ id = "refus_scene",    nom = "Refus de jouer une scène",         gravite = 2, serveur = "rp", aide = "Refuser ou casser une scène en cours." },
	{ id = "insulte_hrp",    nom = "Insulte HRP simple",               gravite = 2, serveur = "rp", aide = "Insulte hors RP sans gravité particulière." },
	{ id = "metagaming",     nom = "Metagaming",                       gravite = 2, serveur = "rp", aide = "Utiliser en RP une information obtenue hors RP." },
	{ id = "stream_sniping", nom = "Stream sniping",                   gravite = 2, serveur = "rp", aide = "Se servir du live d'un joueur." },

	{ id = "alliance_metier", nom = "Alliance de métiers",             gravite = 2, serveur = "rp", aide = "S'allier avec un métier ennemi ou interdit pour une action." },



	{ id = "freekill",       nom = "Freekill ou tir sans sommations",  gravite = 3, serveur = "rp", aide = "Tuer ou tirer sans raison RP ni sommations." },
	{ id = "revenge_kill",   nom = "Revenge kill",                     gravite = 3, serveur = "rp", aide = "Se venger après sa mort." },
	{ id = "free_shoot",     nom = "Free shoot",                       gravite = 3, serveur = "rp", aide = "Tirer sans raison RP, même sans tuer." },
	{ id = "spawnkill",      nom = "Spawnkill",                        gravite = 3, serveur = "rp", aide = "Tuer à la sortie de l'apparition." },
	{ id = "tuer_afk",       nom = "Tuer ou voler un AFK",             gravite = 3, serveur = "rp", aide = "S'en prendre à un joueur absent." },
	{ id = "prop_abus",      nom = "Prop kill, push, surf ou climb",   gravite = 3, serveur = "rp", aide = "Se servir des props pour tuer, pousser, glisser ou grimper." },
	{ id = "deco_scene",     nom = "Déco pour fuir une scène",         gravite = 3, serveur = "rp", aide = "Se déconnecter pour échapper à une scène." },
	{ id = "deco_interadmin", nom = "Déco en inter-admin",             gravite = 3, serveur = "tous", aide = "Se déconnecter pendant une inter-admin." },
	{ id = "mentir_staff",   nom = "Mentir au staff",                  gravite = 3, serveur = "tous", aide = "Mentir pendant une inter-admin ou un ticket." },




	{ id = "perturbation_event", nom = "Perturbation d'event",         gravite = 3, serveur = "tous", aide = "Gêner ou casser un event du staff." },

	{ id = "toxicite_propos", nom = "Toxicité / propos déplacé",       gravite = 3, serveur = "rp", aide = "Provocations, rabaisser les autres, propos déplacés ou choquants." },

	{ id = "arnaque",        nom = "Arnaque",                          gravite = 3, serveur = "rp", aide = "Escroquer un joueur (vente, échange ou promesse non tenue) pour lui prendre son argent ou ses objets." },

	{ id = "freetaze",       nom = "Freetaze",                         gravite = 3, serveur = "rp", aide = "Taser un joueur sans raison RP." },

	{ id = "nofear_lourd",   nom = "No fear lourd",                    gravite = 3, serveur = "rp", aide = "Ignorer un danger évident (plusieurs armes, en infériorité) et changer l'issue de la scène." },

	{ id = "n_pseudo",       nom = "Pseudo inapproprié",               gravite = 1, serveur = "norp", aide = "Pseudo insultant, choquant ou qui se fait passer pour un autre." },
	{ id = "n_spam",         nom = "Spam du chat ou du micro",         gravite = 1, serveur = "norp", aide = "Messages répétés ou bruit continu au micro." },

	{ id = "n_insulte",      nom = "Insulte simple",                   gravite = 2, serveur = "norp", aide = "Insulte sans gravité particulière." },
	{ id = "n_spawnkill",    nom = "Spawnkill ou spawncamp",           gravite = 2, serveur = "norp", aide = "Tuer à l'apparition ou l'attendre devant." },
	{ id = "n_antijeu",      nom = "Anti-jeu",                         gravite = 2, serveur = "norp", aide = "AFK ou refus de jouer en partie classée." },
	{ id = "n_deco_duel",    nom = "Déco en duel classé",              gravite = 2, serveur = "norp", aide = "Quitter un duel classé en cours." },
	{ id = "n_ecouter",      nom = "Ne pas écouter le staff",          gravite = 2, serveur = "norp", aide = "Ignorer une consigne du staff." },

	{ id = "n_alliance",     nom = "Alliance en BR solo",              gravite = 3, serveur = "norp", aide = "S'allier avec un autre joueur en Battle Royale solo." },
	{ id = "n_arrangement",  nom = "Arrangement de classé",            gravite = 3, serveur = "norp", aide = "Boost, laisser gagner, partie arrangée." },
	{ id = "n_bug_carte",    nom = "Abus de bug de carte",             gravite = 3, serveur = "norp", aide = "Sous la carte, dans un mur, endroit hors d'atteinte." },
	{ id = "n_raid",         nom = "Raid hors règles",                 gravite = 3, serveur = "norp", aide = "Raid qui ne suit pas les règles de la Zone libre." },

	{ id = "autre",          nom = "Autre",                            gravite = 2, serveur = "tous", aide = "Un cas que la liste n'a pas prévu : le détail dit lequel.", autre = true },

	{ id = "autre_faible",   nom = "Autre",                            gravite = 1, serveur = "tous", aide = "Un cas que la liste n'a pas prévu : le détail dit lequel.", autre = true },
	{ id = "autre_fort",     nom = "Autre",                            gravite = 3, serveur = "tous", aide = "Un cas que la liste n'a pas prévu : le détail dit lequel.", autre = true },
}





local PERM = 0
KC.RaisonsBan = {
	{ id = "soundboard",   nom = "Soundboard ou troll léger",          echelle = { 1 * JOUR, 5 * JOUR, 15 * JOUR, 30 * JOUR, PERM }, aide = "Sons, musique ou troll qui gêne les autres." },
	{ id = "spam_chat",    nom = "Spam du chat",                       echelle = { 1 * JOUR, 5 * JOUR, 15 * JOUR, 30 * JOUR, PERM }, aide = "Messages répétés qui noient le chat." },
	{ id = "abus_micro",   nom = "Abus du micro",                      echelle = { 1 * JOUR, 5 * JOUR, 15 * JOUR, 30 * JOUR, PERM }, aide = "Cris, bruit continu, micro saturé exprès." },


	{ id = "toxicite",     nom = "Toxicité",                           echelle = { 1 * JOUR, 5 * JOUR, 15 * JOUR, 30 * JOUR, PERM }, aide = "Provocations, rabaisser les autres, ambiance pourrie exprès." },

	{ id = "insulte_grave", nom = "Insulte parentale ou grave",        echelle = { 3 * JOUR, 7 * JOUR, PERM }, aide = "Insulte sur la famille, ou insulte grave." },
	{ id = "pub",          nom = "Pub pour un autre serveur",          echelle = { 3 * JOUR, 7 * JOUR, PERM }, aide = "Nom, lien ou invitation d'un autre serveur." },
	{ id = "faux_staff",   nom = "Se faire passer pour un staff",      echelle = { 3 * JOUR, 7 * JOUR, PERM }, aide = "Se dire staff, ou imiter un membre du staff." },
	{ id = "irrespect_ia", nom = "Manque de respect en inter-admin",   echelle = { 7 * JOUR, 30 * JOUR, PERM }, aide = "Insultes ou mépris envers le staff pendant une inter-admin." },

	{ id = "triche",       nom = "Triche",                             echelle = { PERM }, aide = "Logiciel de triche, script, macro." },
	{ id = "troll",        nom = "Troll",                              echelle = { PERM }, aide = "Venir seulement pour gâcher le jeu des autres." },
	{ id = "duplication",  nom = "Duplication",                        echelle = { PERM }, aide = "Copier de l'argent ou des objets." },
	{ id = "bug_exploite", nom = "Bug exploité sans le signaler",      echelle = { PERM }, aide = "Se servir d'un bug au lieu de le signaler." },
	{ id = "discrimination", nom = "Discrimination",                   echelle = { PERM }, aide = "Racisme, homophobie, sexisme." },
	{ id = "harcelement",  nom = "Harcèlement",                        echelle = { PERM }, aide = "S'acharner sur un joueur, en jeu ou ailleurs." },
	{ id = "menaces_irl",  nom = "Menaces IRL",                        echelle = { PERM }, aide = "Menacer quelqu'un dans la vie réelle." },
	{ id = "doxxing",      nom = "Doxxing",                            echelle = { PERM }, aide = "Diffuser des informations privées sur quelqu'un." },
	{ id = "ddos",         nom = "DDoS",                               echelle = { PERM }, aide = "Attaque ou menace d'attaque du serveur ou d'un joueur." },
	{ id = "double_compte", nom = "Double compte ou ban contourné",    echelle = { PERM }, aide = "Second compte, ou revenir pendant un ban." },
	{ id = "vente_irl",    nom = "Vente contre argent réel",           echelle = { PERM }, aide = "Vendre de l'argent, des objets ou un compte." },
	{ id = "crash",        nom = "Crash ou lag volontaire",            echelle = { PERM }, aide = "Faire planter ou ralentir le serveur, même sans y arriver." },
}





KC.GradeSanction = "modotest"
KC.GradeLecture = "helper"



KC.GradesWarnEnPlus = { animateur = true }
KC.GradesSansBannir = { modotest = true }


KC.StaffSansWarn = true

KC.GradeAnnulation = "admin"
KC.DelaiAuteur = 15 * 60

KC.PlafondMinimum = { modotest = 7 * JOUR }


KC.DetailMin = 10
KC.DetailMax = 600
KC.PreuveMax = 300
KC.MotifMin = 5
KC.MotifMax = 200



KC.Commandes = {
	["!warn"] = "warn", ["/warn"] = "warn",
	["!bannir"] = "ban", ["/bannir"] = "ban",
	["!casier"] = "casier", ["/casier"] = "casier",
}





function KC.Serveur()
	return (KAVEN and KAVEN.NoRP) and "norp" or "rp"
end

KC.WarnParId, KC.BanParId = {}, {}
for _, r in ipairs(KC.RaisonsWarn) do KC.WarnParId[r.id] = r end KC.WarnParId.fearrp = { id = "fearrp", nom = "FearRP", gravite = 2, serveur = "rp", retiree = true }
for _, r in ipairs(KC.RaisonsBan) do KC.BanParId[r.id] = r end


function KC.RaisonWarn(id, serveur)
	local r = KC.WarnParId[id]
	if not r or r.retiree then return nil end
	serveur = serveur or KC.Serveur()
	if r.serveur ~= "tous" and r.serveur ~= serveur then return nil end
	return r
end


function KC.ListeWarn(serveur)
	serveur = serveur or KC.Serveur()
	local t = {}
	for _, r in ipairs(KC.RaisonsWarn) do
		if r.serveur == "tous" or r.serveur == serveur then t[#t + 1] = r end
	end
	return t
end

