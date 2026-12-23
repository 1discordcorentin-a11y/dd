-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/64-annonces-textes.lua




















KAVEN.Annonces = KAVEN.Annonces or {}
local A = KAVEN.Annonces
local CH = KAVEN.Charte

local BLEU = Color(91, 155, 232)







local OR_TEINTE = Color(255, 214, 128)
local CORAIL_TEINTE = Color(255, 150, 136)
local BLEU_TEINTE = Color(150, 196, 255)
A.Styles = {
	tuyau   = { etiquette = "INFO FUITÉE", source = "Info fuitée", couleur = CH.Etincelle, teinte = OR_TEINTE, glypheEncre = true,
		reflet = true, emoji = "shushing_face",
		son = "npc/combine_soldier/vo/on1.wav", sonRepli = "buttons/blip1.wav", chat = "Info fuitée" },
	arme    = { etiquette = "INFO FUITÉE", source = "Info fuitée", couleur = CH.Alerte, teinte = CORAIL_TEINTE, emoji = "shushing_face",
		son = "npc/combine_soldier/vo/on1.wav", sonRepli = "buttons/blip1.wav", chat = "Info fuitée" },
	recrute = { etiquette = "LA VILLE RECRUTE", source = "La ville recrute", couleur = BLEU, teinte = BLEU_TEINTE, emoji = "mega",
		son = "garrysmod/ui_return.wav", chat = "La ville recrute" },
	direct  = { etiquette = "FLASH INFO", source = "En direct", couleur = CH.Alerte, teinte = CORAIL_TEINTE, direct = true,
		emoji = "rotating_light", son = "ambient/alarms/warningbell1.wav", chat = "Flash info" },
	perdu   = { etiquette = "FLASH INFO", source = "Flash info", couleur = CH.Alerte, teinte = CORAIL_TEINTE, emoji = "newspaper",
		son = "buttons/blip1.wav", chat = "Flash info" },
	sauve   = { etiquette = "FLASH INFO", source = "Flash info", couleur = BLEU, teinte = BLEU_TEINTE, emoji = "newspaper",
		son = "buttons/blip1.wav", chat = "Flash info" },



	evenement      = { etiquette = "ÉDITION BLACK FRIDAY", couleur = Color(255, 59, 59), reflet = true, emoji = "fire", caisse = "black_friday",
		son = "plats/elevbell1.wav", sonRepli = "buttons/bell1.wav", chat = "Black Friday" },
	evenementFlash = { etiquette = "ÉDITION BLACK FRIDAY", couleur = Color(255, 59, 59), reflet = true, flash = true, emoji = "fire", caisse = "black_friday",
		son = "plats/elevbell1.wav", sonRepli = "buttons/bell1.wav", chat = "Black Friday" },

	noel      = { etiquette = "ÉDITION NOËL", couleur = Color(255, 209, 102), reflet = true, emoji = "christmas_tree", caisse = "noel", theme = "noel",
		son = "plats/elevbell1.wav", sonRepli = "buttons/bell1.wav", chat = "Noël" },
	noelFlash = { etiquette = "ÉDITION NOËL", couleur = Color(255, 209, 102), reflet = true, flash = true, emoji = "christmas_tree", caisse = "noel", theme = "noel",
		son = "plats/elevbell1.wav", sonRepli = "buttons/bell1.wav", chat = "Noël" },
}





local REJOINDRE = "Les gangs et les familles braquent : [F4], onglet *Criminels*."




local function promoBF()
	local P, C = KAVEN.Credits and KAVEN.Credits.Promo, KAVEN.Caisses
	local t = C and C.Maintenant and C.Maintenant() or os.time()
	return P and (P.r or 0) > 0 and t >= P.debut and t < P.fin and P.r or nil
end

A.Catalogue = {


	banque = {
		style = "tuyau", icone = "coffre", lieu = "BANQUE",
		titre = "[{m}] dans le coffre de la banque",
		pour = {
			gang = "[E] sur le coffre : {d} s de perçage. Reste en vie, il est à toi.",
			police = "Les gangs sont au courant : garde un œil sur la banque.",
			autre = REJOINDRE,
		},
	},
	depots = {
		style = "tuyau", icone = "cadenas", lieu = "BANQUE",
		titre = "[{m}] par coffre de dépôt à la banque",
		pour = {
			gang = "[E] sur un coffre : {d} s, et ça se fait seul.",
			police = "Les gangs sont au courant : garde un œil sur la banque.",
			autre = REJOINDRE,
		},
	},
	armurerie = {
		style = "arme", icone = "armurerie", lieu = "COMMISSARIAT",
		titre = "[{n} armes] à prendre à l'armurerie de la police",
		pour = {
			gang = "[E] sur l'armoire, {d} s sans mourir : armes ou gilets au hasard.",
			police = "Ton armurerie est visée : reste près du commissariat.",
			autre = REJOINDRE,
		},
	},
	mairie = {
		style = "tuyau", icone = "mairie", lieu = "MAIRIE",
		titre = "[{m}] dans le coffre de la mairie",
		pour = {
			gang = "Maintiens [E] sur le coffre, puis {d} s de perçage. Le butin part dans un sac.",
			mairie = "Ton coffre est dans le viseur : renforce la garde.",
			police = "La mairie est une cible : passe la voir.",
			autre = REJOINDRE,
		},
	},
	bijouterie = {
		style = "tuyau", icone = "diamant", lieu = "BIJOUTERIE",
		titre = "[{m}] de bijoux dans les vitrines",
		pour = {
			gang = "Marteau et sac chez le *Vendeur d'armes*. Casse, remplis, revends au receleur.",
			police = "Les vitrines attirent du monde : passe à la bijouterie.",
			autre = REJOINDRE,
		},
	},
	brinks = {
		style = "tuyau", icone = "fourgon", lieu = "CONVOI BRINKS",
		titre = "Un fourgon Brinks roule avec [{m}]",
		pour = {
			gang = "Un fusil en main, maintiens [Maj] {d} s sur sa porte arrière.",
			brinks = "Un convoi a fuité : roule vite, ne t'arrête jamais.",
			police = "Le convoi roule seul : escorte-le.",
			autre = REJOINDRE,
		},
	},



	police = {
		style = "recrute", icone = "megaphone", lieu = "POLICE",
		titre = function(d) return d.nombre == 0 and "Aucun gendarme en ville" or "Un seul gendarme en ville" end,
		pour = {
			gang = "Sans 2 gendarmes en ville, les coffres restent fermés.",
			police = "Tu es seul en service : à deux, les braquages reprennent.",
			autre = "Deviens gendarme : [F4], clique sur *Gendarme*. Sans 2 gendarmes, aucun braquage.",
		},
	},
	maire = {
		style = "recrute", icone = "mairie", lieu = "MAIRIE",
		titre = "La ville n'a pas de maire",
		pour = {
			gang = "Sans maire, ni lois ni couvre-feu : la ville est à vous.",
			autre = "Présente-toi : [F4], *Maire*, ou [/candidat]. La ville vote.",
		},
	},



	banque_direct = {
		style = "direct", icone = "sirene", lieu = "BANQUE",
		titre = "Braquage en cours à la banque",
		pour = {
			police = "Fonce : le coffre cède dans {d} s.",
			journaliste = "Une scène en direct : fonce à la banque.",
			medecin = "Ça va tirer : reste près de la banque.",
			gang = "Des braqueurs sont sur le coup : à toi de voir.",
			autre = "Évite le quartier : ça va tirer.",
		},
	},
	banque_perdu = {
		style = "perdu", icone = "billets", lieu = "BANQUE",
		titre = "La banque vient d'être braquée : [{m}] envolés",
		pour = {
			police = "Le braqueur est recherché : retrouve-le.",
			chasseur = "Le braqueur est recherché : à toi de le retrouver.",
			autre = "Le coffre se remplit déjà : il rouvre dans {d} min.",
		},
	},
	banque_sauve = {
		style = "sauve", icone = "bouclier_ok", lieu = "BANQUE",
		titre = "Braquage de la banque déjoué",
		pour = {
			police = "Bien joué : le coffre est intact.",
			gang = "Le coffre est intact : retente dans {d} min.",
			autre = "[{m}] toujours au coffre.",
		},
	},
	armurerie_perdu = {
		style = "perdu", icone = "armurerie", lieu = "COMMISSARIAT",
		titre = "L'armurerie de la police a été pillée",
		pour = {
			police = "[{n} armes] dans la nature : retrouve le braqueur.",
			autre = "Elle se remplit déjà : elle rouvre dans {d} min.",
		},
	},
	armurerie_sauve = {
		style = "sauve", icone = "bouclier_ok", lieu = "COMMISSARIAT",
		titre = "Braquage de l'armurerie déjoué",
		pour = {
			police = "Bien joué : l'armurerie est intacte.",
			autre = "Elle rouvre dans {d} min.",
		},
	},






	bf_teaser = {
		style = "evenement", icone = "coffre",
		titre = function() return "La caisse [WILDFIRE] ouvre " .. KAVEN.Caisses.QuandRelatif(KAVEN.Caisses.ParId.black_friday.evenement.debut) end,
		pour = { autre = "L'AWP *Wildfire*, plus rare qu'un Mythique : [10 exemplaires] pour toute la ville. Rien que pour le Black Friday." },
	},
	bf_bientot = {
		style = "evenement", icone = "coffre",
		titre = function(d) return (d.duree or 0) >= 55 and "La caisse [WILDFIRE] ouvre dans [1 heure]" or "La caisse [WILDFIRE] ouvre dans [{d} min]" end,
		pour = { autre = "L'AWP *Wildfire*, plus rare qu'un Mythique : [10 exemplaires] pour toute la ville. [F9] à 16h." },
	},
	bf_ouvert = {
		style = "evenementFlash", icone = "coffre",
		titre = "La caisse [WILDFIRE] est ouverte !",
		pour = { autre = function()
			local C = KAVEN.Caisses
			local r = promoBF()
			if r then return "L'AWP *Wildfire* : [10 exemplaires] pour toute la ville. Et toute la boutique est à [−" .. r .. " %] : [F7]." end
			return "L'AWP *Wildfire* : [10 exemplaires] pour toute la ville, jusqu'à " .. C.QuandTexte(C.ParId.black_friday.evenement.fin) .. ". [F9]"
		end },
	},
	bf_rappel = {
		style = "evenement", icone = "coffre",
		titre = function() return "La caisse [WILDFIRE] ferme " .. KAVEN.Caisses.QuandRelatif(KAVEN.Caisses.ParId.black_friday.evenement.fin) end,
		pour = { autre = function(d)
			local r = promoBF()
			if (d.nombre or 0) <= 0 then return r and ("Les 10 *Wildfire* sont sortis. La boutique est à [−" .. r .. " %] jusqu'à samedi 23 h 59 : [F7].") or "Les 10 *Wildfire* sont sortis. Les autres skins de la caisse restent à gagner : [F9]." end
			if r then return "Encore [{n} Wildfire] sur 10 à sortir : [F9]. La boutique est à [−" .. r .. " %] jusqu'à samedi : [F7]." end
			return "Encore [{n} Wildfire] sur 10 à sortir dans la ville. [F9] pour voir la caisse."
		end },
	},
	bf_heure = {
		style = "evenement", icone = "coffre",
		titre = "Plus qu'[1 heure] pour la caisse WILDFIRE",
		pour = { autre = function(d)

			local r = promoBF()
			if r then
				if (d.nombre or 0) <= 0 then return "À minuit, la caisse ferme et la boutique perd son [−" .. r .. " %]. [F9] · [F7]" end
				return "À minuit, la caisse ferme et la boutique perd son [−" .. r .. " %]. Encore [{n} Wildfire] sur 10 : [F9]."
			end
			if (d.nombre or 0) <= 0 then return "Elle ferme à minuit, et ne revient pas. [F9]" end
			return "Elle ferme à minuit, et ne revient pas. Encore [{n} Wildfire] sur 10 à sortir : [F9]."
		end },
	},
	bf_quart = {
		style = "evenement", icone = "coffre",
		titre = "La caisse [WILDFIRE] ferme dans [15 min]",
		pour = { autre = function()
			local r = promoBF()
			return r and ("Après minuit, plus aucune clé WILDFIRE, et la boutique revient à son prix. [F9] · [F7]") or "Après minuit, plus aucune clé WILDFIRE ne se vend. [F9]"
		end },
	},
	bf_fin = {
		style = "evenementFlash", icone = "coffre",
		titre = "La caisse WILDFIRE est fermée",
		pour = { autre = function(d)


			local reste = math.max(0, math.min(10, d.nombre or 0))
			local sortis = 10 - reste
			if reste <= 0 then return "Les 10 *Wildfire* sont sortis. Tes clés WILDFIRE s'ouvrent toujours : [F9]." end
			if sortis <= 0 then return "Aucun *Wildfire* n'est encore sorti. Tes clés WILDFIRE s'ouvrent toujours : [F9]." end
			return "[" .. sortis .. " Wildfire] sorti" .. (sortis > 1 and "s" or "") .. " sur 10. Tes clés WILDFIRE s'ouvrent toujours, les ["
				.. reste .. "] autres sont encore dans la caisse : [F9]."
		end },
	},




	nl_ouvert = {
		style = "noelFlash", icone = "coffre",
		titre = "La caisse [RÉVEILLON] est là !",
		pour = { autre = "L'AWP *Nuit de Noël* et l'AK *Pain d'épices*, faits pour KAVEN : [10 exemplaires] chacun. Jusqu'au 25. [F9]" },
	},
	nl_rappel = {
		style = "noel", icone = "coffre",
		titre = function(d)
			local j = math.floor((d.duree or 0) / 1440)
			if j >= 2 then return "La caisse [RÉVEILLON] : encore [" .. j .. " jours]" end
			return "La caisse [RÉVEILLON] disparaît " .. KAVEN.Caisses.QuandRelatif(KAVEN.Caisses.ParId.noel.evenement.fin)
		end,
		pour = { autre = function(d)
			if (d.nombre or 0) <= 0 then return "Les 20 *Secrets* sont sortis. Fire Serpent et Asiimov restent à gagner : [F9]." end
			return "L'AWP *Nuit de Noël* et l'AK *Pain d'épices* : encore [{n} à sortir] sur 20 dans toute la ville. [F9]"
		end },
	},
	nl_heure = {
		style = "noel", icone = "coffre",
		titre = "Plus qu'[1 heure] pour la caisse RÉVEILLON",
		pour = { autre = function(d)
			if (d.nombre or 0) <= 0 then return "Elle ferme à minuit, et ne revient pas. [F9]" end
			return "Elle ferme à minuit, et ne revient pas. Encore [{n} Secrets] sur 20 à sortir : [F9]."
		end },
	},
	nl_quart = {
		style = "noel", icone = "coffre",
		titre = "La caisse [RÉVEILLON] ferme dans [15 min]",
		pour = { autre = "Après minuit, plus aucune clé RÉVEILLON ne se vend. [F9]" },
	},
	nl_fin = {
		style = "noelFlash", icone = "coffre",
		titre = "La caisse RÉVEILLON est fermée",
		pour = { autre = function(d)
			local sortis = 20 - math.max(0, math.min(20, d.nombre or 0))
			return (sortis > 0 and ("[" .. sortis .. " Secret" .. (sortis > 1 and "s" or "") .. "] sorti" .. (sortis > 1 and "s" or "") .. " sur 20. ") or "Aucun *Secret* n'est sorti. ") .. "Tes clés RÉVEILLON s'ouvrent toujours : [F9]. Joyeux Noël !"
		end },
	},
}

