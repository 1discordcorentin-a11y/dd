-- oink.industries
-- lua source: addons/lbdh_guitare/lua/lbdh_guitare/sh_morceaux_trompette.lua
-- Airs de la trompette (lua/weapons/lbdh_trompette.lua) : meme roue que la guitare, catalogue a part
-- (champ instrument = "trompette" : la roue et le serveur ne proposent que les airs de l'instrument tenu).
--
-- Enregistrements libres : fanfares militaires americaines (oeuvres du gouvernement des Etats-Unis, domaine
-- public) et partition CC0 de
-- « Ich hatt' einen Kameraden » jouee avec les notes enregistrees de la trompette du kit. Pages sources :
-- Desktop/Claude code/trompette/CREDITS-TROMPETTE.txt. Fichiers livres par le pack, sous sound/lbdh/trompette/.
-- Ce tableau est produit par Desktop/Claude code/trompette/preparer.py (durees mesurees sur les fichiers ;
-- tempo = pistons enfonces par seconde, divise par 1,5).
--
-- Volontairement absents : le Horst-Wessel-Lied (interdit en Allemagne, contraire aux regles de Steam) et
-- toute version chantee du Deutschlandlied ; seul l'air de Haydn, instrumental.
-- Retires le 12/11 a sa demande (pas de la trompette, mais un orchestre) : Preussens Gloria, Alte Kameraden,
-- Defilier-Marsch. Ne garder que des airs ou l'on entend une trompette ou un clairon.

local G = LBDH_Guitare

local AIRS = {
	{ id = "us_banner", titre = "The Star-Spangled Banner", detail = "U.S. Army Herald Trumpets — domaine public",
	  fichier = "lbdh/trompette/us_banner.mp3", duree = 129.7, tempo = 1.60,
	  groupe = "États-Unis", instrument = "trompette" },
	{ id = "us_army", titre = "The Army Goes Rolling Along", detail = "USAF Band — domaine public",
	  fichier = "lbdh/trompette/us_army.mp3", duree = 36.8, tempo = 2.60,
	  groupe = "États-Unis", instrument = "trompette" },
	{ id = "reveille", titre = "Reveille", detail = "Le réveil · USAF Heritage of America Band — domaine public",
	  fichier = "lbdh/trompette/reveille.mp3", duree = 19.4, tempo = 3.00,
	  groupe = "Sonneries", instrument = "trompette" },
	{ id = "first", titre = "First Call", detail = "Premier appel · U.S. Army — domaine public",
	  fichier = "lbdh/trompette/first.mp3", duree = 6.4, tempo = 3.00,
	  groupe = "Sonneries", instrument = "trompette" },
	{ id = "colors", titre = "To the Colors", detail = "Aux couleurs · USAF Heritage of America Band — domaine public",
	  fichier = "lbdh/trompette/colors.mp3", duree = 33.8, tempo = 2.20,
	  groupe = "Sonneries", instrument = "trompette" },
	{ id = "attention", titre = "Attention", detail = "Garde-à-vous · U.S. Navy Band — domaine public",
	  fichier = "lbdh/trompette/attention.mp3", duree = 2.4, tempo = 2.60,
	  groupe = "Sonneries", instrument = "trompette" },
	{ id = "adjutant", titre = "Adjutant's Call", detail = "Rassemblement · U.S. Navy Band — domaine public",
	  fichier = "lbdh/trompette/adjutant.mp3", duree = 9.1, tempo = 3.00,
	  groupe = "Sonneries", instrument = "trompette" },
	{ id = "mess", titre = "Mess Call", detail = "La soupe · U.S. Army — domaine public",
	  fichier = "lbdh/trompette/mess.mp3", duree = 10.5, tempo = 3.00,
	  groupe = "Sonneries", instrument = "trompette" },
	{ id = "charge", titre = "Charge", detail = "À l'assaut · USAF Heritage of America Band — domaine public",
	  fichier = "lbdh/trompette/charge.mp3", duree = 6.3, tempo = 3.40,
	  groupe = "Sonneries", instrument = "trompette" },
	{ id = "retreat", titre = "Retreat", detail = "Fin du service · USAF Band of the West — domaine public",
	  fichier = "lbdh/trompette/retreat.mp3", duree = 24.4, tempo = 2.00,
	  groupe = "Le soir", instrument = "trompette" },
	{ id = "quarters", titre = "Call to Quarters", detail = "Au quartier · U.S. Army — domaine public",
	  fichier = "lbdh/trompette/quarters.mp3", duree = 22.4, tempo = 1.80,
	  groupe = "Le soir", instrument = "trompette" },
	{ id = "tattoo", titre = "Tattoo", detail = "Extinction des feux · USAF Heritage of America Band — domaine public",
	  fichier = "lbdh/trompette/tattoo.mp3", duree = 51.7, tempo = 2.20,
	  groupe = "Le soir", instrument = "trompette" },
	{ id = "taps", titre = "Taps", detail = "Sonnerie aux morts · USAF Heritage of America Band — domaine public",
	  fichier = "lbdh/trompette/taps.mp3", duree = 56.0, tempo = 1.00,
	  groupe = "Le soir", instrument = "trompette" },
	{ id = "echo_taps", titre = "Echo Taps", detail = "Taps à deux trompettes · USAF Heritage of America Band — domaine public",
	  fichier = "lbdh/trompette/echo_taps.mp3", duree = 59.3, tempo = 1.00,
	  groupe = "Le soir", instrument = "trompette" },
	{ id = "de_hymne", titre = "Das Lied der Deutschen", detail = "Haydn · U.S. Navy Band — domaine public",
	  fichier = "lbdh/trompette/de_hymne.mp3", duree = 72.6, tempo = 1.60,
	  groupe = "Allemagne", instrument = "trompette" },
	{ id = "de_kamerad", titre = "Ich hatt' einen Kameraden", detail = "Silcher · trompette seule — CC0",
	  fichier = "lbdh/trompette/de_kamerad.mp3", duree = 92.1, tempo = 1.40,
	  groupe = "Allemagne", instrument = "trompette" },
}

for _, m in ipairs(AIRS) do G.Ajouter(m) end

