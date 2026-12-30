-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/sh_cartes.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LES CARTES. Fichier PRODUIT depuis le catalogue (Battle_Ninja/cartes.txt, outils/produire_lua.py) : ne pas le
-- corriger à la main. r = rareté (1 à 5), f = famille, v = valeurs par défaut (réglables au panel),
-- n = cumul au plus, x = cartes incompatibles, t = carte à touche, lot 9 = pas encore faite.
-- Une carte sans effet écrit côté serveur (BN.Effets) n'est jamais proposée, quel que soit son lot.

ARK_BATTLE = ARK_BATTLE or {}
local BN = ARK_BATTLE

BN.Cartes = {
    { id = "pas_leger", nom = "Pas léger", r = 1, f = "force", txt = "Tu cours {a} % plus vite.", v = { a = 8 }, n = 3, lot = 1 },
    { id = "peau_tannee", nom = "Peau tannée", r = 1, f = "force", txt = "Tu subis {a} % de dégâts en moins.", v = { a = 6 }, n = 3, lot = 1 },
    { id = "poing_lourd", nom = "Poing lourd", r = 1, f = "force", txt = "Tes coups au corps à corps font +{a} %.", v = { a = 8 }, n = 3, lot = 1 },
    { id = "sceau_affute", nom = "Sceau affûté", r = 1, f = "force", txt = "Tes techniques font +{a} %.", v = { a = 8 }, n = 3, lot = 1 },
    { id = "mains_rapides", nom = "Mains rapides", r = 1, f = "force", txt = "Tes techniques reviennent {a} % plus vite.", v = { a = 7 }, n = 3, lot = 1 },
    { id = "souffle_profond", nom = "Souffle profond", r = 1, f = "force", txt = "Tu récupères {a} % de chakra par seconde.", v = { a = 1.5 }, n = 2, lot = 1 },
    { id = "sang_vif", nom = "Sang vif", r = 1, f = "force", txt = "Tu récupères {a} % de vie par seconde.", v = { a = 0.8 }, n = 2, x = { "fievre" }, lot = 1 },
    { id = "oeil_precis", nom = "Œil précis", r = 1, f = "force", txt = "Un coup sur {a} frappe moitié plus fort.", v = { a = 12 }, n = 2, lot = 2 },
    { id = "armure_ceramique", nom = "Plaques de céramique", r = 2, f = "force", txt = "Un bouclier absorbe {a} % de vie, refait après {b} s tranquille.", v = { a = 15, b = 10 }, n = 1, x = { "verre" }, lot = 1 },
    { id = "lame_vive", nom = "Lame vive", r = 2, f = "force", txt = "Tes coups d'arme font +{a} %.", v = { a = 15 }, n = 2, x = { "voie_sceau" }, lot = 2 },
    { id = "pied_sur", nom = "Pied sûr", r = 2, f = "force", txt = "Les ralentissements durent {a} % moins longtemps sur toi.", v = { a = 50 }, n = 1, lot = 5 },
    { id = "econome", nom = "Geste économe", r = 2, f = "force", txt = "Tes techniques coûtent {a} % de chakra en moins.", v = { a = 20 }, n = 2, lot = 5 },
    { id = "soif_combat", nom = "Soif de combat", r = 3, f = "force", txt = "{a} % de tes dégâts te soignent.", v = { a = 6 }, n = 2, lot = 2 },
    { id = "corps_elite", nom = "Corps d'élite", r = 3, f = "force", txt = "+{a} % partout : vitesse, dégâts, résistance, recharge.", v = { a = 6 }, n = 2, lot = 3 },
    { id = "curee", nom = "Second souffle", r = 1, f = "declencheur", txt = "Une élimination te rend {a} % de vie.", v = { a = 20 }, n = 2, lot = 1 },
    { id = "elan", nom = "Élan", r = 1, f = "declencheur", txt = "Une élimination te donne +{a} % de vitesse pendant {b} s.", v = { a = 25, b = 4 }, n = 1, lot = 1 },
    { id = "moisson", nom = "Moisson", r = 1, f = "declencheur", txt = "Une élimination te rend {a} % de chakra.", v = { a = 30 }, n = 2, lot = 1 },
    { id = "affut", nom = "Affût", r = 1, f = "declencheur", txt = "Après {b} s sans frapper, ton prochain coup fait +{a} %.", v = { a = 25, b = 6 }, n = 1, lot = 2 },
    { id = "encore", nom = "Encore !", r = 2, f = "declencheur", txt = "Une élimination recharge une de tes techniques.", v = {  }, n = 1, lot = 1 },
    { id = "troisieme_coup", nom = "Troisième coup", r = 2, f = "declencheur", txt = "Ton troisième coup de suite fait +{a} %.", v = { a = 30 }, n = 1, lot = 2 },
    { id = "dos_au_mur", nom = "Dos au mur", r = 2, f = "declencheur", txt = "Sous {b} % de vie, tu subis {a} % de moins.", v = { a = 20, b = 30 }, n = 1, x = { "verre" }, lot = 1 },
    { id = "sang_chaud", nom = "Sang chaud", r = 2, f = "declencheur", txt = "Sous {b} % de vie, tu fais +{a} % de dégâts.", v = { a = 20, b = 30 }, n = 1, lot = 1 },
    { id = "voile_papier", nom = "Voile de papier", r = 2, f = "declencheur", txt = "Toutes les {a} s, un coup ne te blesse pas.", v = { a = 20 }, n = 1, lot = 5 },
    { id = "premier_sang", nom = "Premier sang", r = 2, f = "declencheur", txt = "Ton premier coup sur un ennemi indemne fait +{a} %.", v = { a = 35 }, n = 1, lot = 2 },
    { id = "riposte", nom = "Riposte", r = 2, f = "declencheur", txt = "Après un gros coup reçu, ton prochain fait +{a} %.", v = { a = 25 }, n = 1, lot = 2 },
    { id = "epines", nom = "Épines", r = 2, f = "declencheur", txt = "Tu renvoies {a} % des coups reçus de près.", v = { a = 8 }, n = 2, lot = 2 },
    { id = "retour_fracassant", nom = "Retour fracassant", r = 2, f = "declencheur", txt = "À ton retour, +{a} % de dégâts pendant {b} s.", v = { a = 20, b = 8 }, n = 1, lot = 2 },
    { id = "coup_de_grace", nom = "Coup de grâce", r = 3, f = "declencheur", txt = "+{a} % contre un ennemi sous {b} % de vie.", v = { a = 30, b = 25 }, n = 1, lot = 2 },
    { id = "dixieme_coup", nom = "Foudre du dixième", r = 3, f = "declencheur", txt = "Ton dixième coup fait tomber la foudre : {a} % de vie.", v = { a = 8 }, n = 1, lot = 9 },
    { id = "serie_ardente", nom = "Série ardente", r = 3, f = "declencheur", txt = "+{a} % de dégâts par élimination sans mourir, {b} fois.", v = { a = 4, b = 5 }, n = 1, lot = 2 },
    { id = "chakra_infini", nom = "Chakra infini", r = 4, f = "declencheur", txt = "Deux éliminations rapprochées : techniques gratuites pendant {a} s.", v = { a = 6, b = 45 }, n = 1, lot = 4 },
    { id = "dernier_souffle", nom = "Dernier souffle", r = 4, f = "declencheur", txt = "Un coup fatal te laisse {a} % de vie, toutes les {b} s.", v = { a = 25, b = 120 }, n = 1, x = { "verre" }, lot = 4 },
    { id = "plume", nom = "Plume", r = 1, f = "mobilite", txt = "Les chutes ne te blessent plus.", v = {  }, n = 1, lot = 1 },
    { id = "ressorts", nom = "Ressorts", r = 1, f = "mobilite", txt = "L'attente entre deux doubles sauts baisse de {a} %.", v = { a = 50 }, n = 1, lot = 4 },
    { id = "galop", nom = "Galop", r = 1, f = "mobilite", txt = "Après {b} s de course, tu vas {a} % plus vite.", v = { a = 20, b = 3 }, n = 1, lot = 9 },
    { id = "troisieme_appui", nom = "Troisième appui", r = 2, f = "mobilite", txt = "Tu peux sauter une troisième fois en l'air.", v = { a = 1 }, n = 1, lot = 4 },
    { id = "glissade", nom = "Glissade", r = 2, f = "mobilite", txt = "Accroupi en pleine course, tu glisses loin.", v = { a = 600 }, n = 1, lot = 9 },
    { id = "impact", nom = "Impact", r = 2, f = "mobilite", txt = "Ton atterrissage repousse les ennemis proches.", v = { a = 250 }, n = 1, lot = 9 },
    { id = "pas_du_passe", nom = "Pas du passé", r = 3, f = "mobilite", txt = "Clic molette : reviens où tu étais il y a {a} s.", v = { a = 5, b = 25 }, n = 1, x = { "substitution", "balise", "leurre" }, t = true, lot = 4 },
    { id = "substitution", nom = "Substitution", r = 3, f = "mobilite", txt = "Clic molette : échange ta place avec l'ennemi visé.", v = { a = 900, b = 30 }, n = 1, x = { "pas_du_passe", "balise", "leurre" }, t = true, lot = 9 },
    { id = "balise", nom = "Kunai balise", r = 4, f = "mobilite", txt = "Clic molette : pose une balise, puis rejoins-la.", v = { a = 20, b = 35 }, n = 1, x = { "pas_du_passe", "substitution", "leurre" }, t = true, lot = 9 },
    { id = "loup_solitaire", nom = "Loup solitaire", r = 2, f = "pacte", txt = "Seul : +{a} % de dégâts. Près d'un allié : -{b} %.", v = { a = 20, b = 10 }, n = 1, x = { "meute", "chef_meute" }, lot = 3 },
    { id = "sang_pour_chakra", nom = "Sang pour chakra", r = 2, f = "pacte", txt = "Sans chakra, tes techniques coûtent de la vie.", v = { a = 50 }, n = 1, lot = 9 },
    { id = "grand_feu", nom = "Grand feu", r = 2, f = "pacte", txt = "+{a} % de dégâts, mais l'ennemi voit ta position.", v = { a = 18 }, n = 1, x = { "disparition", "pas_feutres", "fumee", "ombre_parfaite" }, lot = 9 },
    { id = "montagne", nom = "Montagne", r = 3, f = "pacte", txt = "Tu subis {a} % de moins, mais cours {b} % moins vite.", v = { a = 28, b = 15 }, n = 1, x = { "verre" }, lot = 3 },
    { id = "voie_poing", nom = "Voie du poing", r = 3, f = "pacte", txt = "Corps à corps +{a} %. Techniques {b} % moins fortes.", v = { a = 35, b = 50 }, n = 1, x = { "voie_sceau" }, lot = 3 },
    { id = "voie_sceau", nom = "Voie du sceau", r = 3, f = "pacte", txt = "Techniques +{a} %. Corps à corps {b} % moins fort.", v = { a = 35, b = 50 }, n = 1, x = { "voie_poing", "lame_vive" }, lot = 3 },
    { id = "flamme_courte", nom = "Flamme courte", r = 3, f = "pacte", txt = "+{a} % de dégâts, puis {b} % de moins chaque minute.", v = { a = 40, b = 10 }, n = 1, x = { "verre" }, lot = 3 },
    { id = "fievre", nom = "Fièvre", r = 4, f = "pacte", txt = "Recharge {a} % plus rapide. Tu perds {b} % de vie par seconde.", v = { a = 35, b = 0.7 }, n = 1, x = { "sang_vif", "nuit_de_sang" }, lot = 5 },
    { id = "verre", nom = "Cœur de verre", r = 5, f = "pacte", txt = "Tu fais +{a} % de dégâts. Tu en subis +{b} %.", v = { a = 100, b = 100 }, n = 1, x = { "armure_ceramique", "montagne", "dos_au_mur", "dernier_souffle", "flamme_courte", "forteresse" }, lot = 3 },
    { id = "serment", nom = "Serment", r = 5, f = "pacte", txt = "+{a} % d'XP, mais chaque mort te retire une carte.", v = { a = 100 }, n = 1, lot = 5 },
    { id = "main_tendue", nom = "Main tendue", r = 1, f = "equipe", txt = "Tes soins sur les alliés donnent +{a} % d'XP.", v = { a = 50 }, n = 2, lot = 3 },
    { id = "partage", nom = "Partage", r = 1, f = "equipe", txt = "Tes éliminations soignent {a} % de vie aux alliés proches.", v = { a = 10 }, n = 2, lot = 3 },
    { id = "butin_commun", nom = "Butin commun", r = 1, f = "equipe", txt = "Tes alliés proches gagnent {a} % de ton XP d'élimination.", v = { a = 20 }, n = 1, lot = 3 },
    { id = "aura_garde", nom = "Aura de garde", r = 2, f = "equipe", txt = "Les alliés proches subissent {a} % de dégâts en moins.", v = { a = 8 }, n = 1, lot = 3 },
    { id = "tambour", nom = "Tambour de guerre", r = 2, f = "equipe", txt = "Les alliés proches courent {a} % plus vite.", v = { a = 8 }, n = 1, lot = 3 },
    { id = "vengeance", nom = "Vengeance", r = 2, f = "equipe", txt = "Un allié tombe près de toi : +{a} % de dégâts, {b} s.", v = { a = 20, b = 8 }, n = 1, lot = 3 },
    { id = "dernier_cadeau", nom = "Dernier cadeau", r = 2, f = "equipe", txt = "Ta mort rend {a} % de vie aux alliés proches.", v = { a = 25 }, n = 1, lot = 3 },
    { id = "meute", nom = "Meute", r = 3, f = "equipe", txt = "+{a} % de dégâts par allié proche, {b} au plus.", v = { a = 5, b = 3 }, n = 1, x = { "loup_solitaire" }, lot = 3 },
    { id = "lien_de_vie", nom = "Lien de vie", r = 3, f = "equipe", txt = "L'allié le plus proche reçoit aussi {a} % de tes soins.", v = { a = 50 }, n = 1, lot = 9 },
    { id = "ange_gardien", nom = "Ange gardien", r = 4, f = "equipe", txt = "Coup fatal : stase dorée {a} s, puis tu revis à {b} %.", v = { a = 2.5, b = 40, c = 180 }, n = 1, lot = 9 },
    { id = "gardien_fraternel", nom = "Gardien fraternel", r = 4, f = "equipe", txt = "Un allié proche survit à un coup fatal, toutes les {a} s.", v = { a = 90, b = 20 }, n = 1, lot = 9 },
    { id = "pas_feutres", nom = "Pas feutrés", r = 1, f = "ruse", txt = "Ton nom disparaît pour les ennemis éloignés.", v = { a = 600 }, n = 1, x = { "grand_feu" }, lot = 9 },
    { id = "fumee", nom = "Boule de fumée", r = 2, f = "ruse", txt = "Sous {b} % de vie, un nuage te cache {a} s.", v = { a = 3, b = 30, c = 40 }, n = 1, x = { "grand_feu" }, lot = 4 },
    { id = "embuscade", nom = "Embuscade", r = 2, f = "ruse", txt = "Tes coups dans le dos font +{a} %.", v = { a = 25 }, n = 1, lot = 2 },
    { id = "parchemin_piege", nom = "Parchemin piégé", r = 2, f = "ruse", txt = "Là où tu tombes, un piège attend l'ennemi.", v = { a = 12, b = 15 }, n = 1, lot = 9 },
    { id = "faux_cadavre", nom = "Faux départ", r = 2, f = "ruse", txt = "À ta mort, un faux toi continue de courir.", v = { a = 3 }, n = 1, lot = 9 },
    { id = "disparition", nom = "Disparition", r = 3, f = "ruse", txt = "Après une élimination, tu es invisible pendant {a} s.", v = { a = 3, b = 30 }, n = 1, x = { "grand_feu" }, lot = 4 },
    { id = "leurre", nom = "Leurre", r = 3, f = "ruse", txt = "Clic molette : un double de toi court droit devant.", v = { a = 5, b = 30 }, n = 1, x = { "pas_du_passe", "substitution", "balise" }, t = true, lot = 9 },
    { id = "pickpocket", nom = "Pickpocket", r = 4, f = "ruse", txt = "Copie une carte commune à chaque nouvelle victime, {a} fois.", v = { a = 3 }, n = 1, lot = 9 },
    { id = "marque", nom = "Marque du chasseur", r = 1, f = "malediction", txt = "Ta cible subit {a} % de plus de ton camp, {b} s.", v = { a = 8, b = 4 }, n = 1, lot = 2 },
    { id = "boue", nom = "Boue collante", r = 1, f = "malediction", txt = "Tes coups ralentissent l'ennemi de {a} % pendant {b} s.", v = { a = 10, b = 2 }, n = 2, lot = 2 },
    { id = "oeil_corbeau", nom = "Œil du corbeau", r = 2, f = "malediction", txt = "L'ennemi touché est visible de ton camp pendant {a} s.", v = { a = 4 }, n = 1, lot = 5 },
    { id = "tete_a_prix", nom = "Tête à prix", r = 2, f = "malediction", txt = "Toutes les {b} s, un ennemi te rapporte +{a} % d'XP.", v = { a = 100, b = 60 }, n = 1, lot = 4 },
    { id = "entaille", nom = "Entaille", r = 2, f = "malediction", txt = "Tes coups d'arme font saigner : {a} % de vie.", v = { a = 3, b = 4 }, n = 1, lot = 5 },
    { id = "fatigue", nom = "Fatigue", r = 2, f = "malediction", txt = "Tes coups retirent aussi {a} % de chakra.", v = { a = 3 }, n = 1, lot = 5 },
    { id = "rancune", nom = "Rancune", r = 3, f = "malediction", txt = "Celui qui t'élimine perd {a} % de sa vie.", v = { a = 18 }, n = 1, lot = 2 },
    { id = "dette_de_sang", nom = "Dette de sang", r = 3, f = "malediction", txt = "+{a} % de dégâts contre ton dernier tueur.", v = { a = 25 }, n = 1, lot = 9 },
    { id = "langue_liee", nom = "Langue liée", r = 3, f = "malediction", txt = "Ton cinquième coup bloque ses techniques {a} s.", v = { a = 1, b = 20 }, n = 1, lot = 9 },
    { id = "carte_mystere", nom = "Carte mystère", r = 1, f = "hasard", txt = "Donne une autre carte au hasard, rare au minimum.", v = {  }, n = 2, lot = 4 },
    { id = "quitte_ou_double", nom = "Quitte ou double", r = 2, f = "hasard", txt = "{a} % de chances : {b} cartes rares, ou rien.", v = { a = 50, b = 2 }, n = 2, lot = 4 },
    { id = "relance", nom = "Relance", r = 2, f = "hasard", txt = "Tu peux changer les trois cartes proposées, {a} fois.", v = { a = 3 }, n = 1, lot = 4 },
    { id = "heritage", nom = "Héritage", r = 2, f = "hasard", txt = "Copie une carte du premier du classement.", v = {  }, n = 1, lot = 9 },
    { id = "roue_du_destin", nom = "Roue du destin", r = 3, f = "hasard", txt = "Un nouveau bonus au hasard toutes les {a} s.", v = { a = 30 }, n = 1, lot = 9 },
    { id = "grand_melange", nom = "Grand mélange", r = 5, f = "hasard", txt = "Échange toutes tes cartes, rareté pour rareté.", v = {  }, n = 1, lot = 9 },
    { id = "double_face", nom = "Double face", r = 5, f = "hasard", txt = "Une de tes cartes compte double, au hasard.", v = {  }, n = 1, lot = 9 },
    { id = "pluie_chakra", nom = "Pluie de chakra", r = 3, f = "evenement", txt = "Tout le monde récupère son chakra pendant {a} s.", v = { a = 20, b = 5 }, n = 1, lot = 4 },
    { id = "chasse_ouverte", nom = "Chasse ouverte", r = 3, f = "evenement", txt = "Le premier de chaque camp est visible pendant {a} s.", v = { a = 30 }, n = 1, lot = 9 },
    { id = "heure_doree", nom = "Heure dorée", r = 4, f = "evenement", txt = "Double XP pour tous pendant {a} s.", v = { a = 45 }, n = 1, lot = 4 },
    { id = "nuit_noire", nom = "Nuit noire", r = 4, f = "evenement", txt = "La nuit tombe sur tout le combat pendant {a} s.", v = { a = 30 }, n = 1, lot = 9 },
    { id = "lune_rouge", nom = "Lune rouge", r = 4, f = "evenement", txt = "Pendant {b} s, tous les coups font +{a} %.", v = { a = 20, b = 30 }, n = 1, lot = 9 },
    { id = "tempete", nom = "Tempête", r = 4, f = "evolution", txt = "Plus tu cours vite, plus tu frappes fort : +{a} %.", v = { a = 25 }, n = 1, lot = 5 },
    { id = "nuit_de_sang", nom = "Nuit de sang", r = 4, f = "evolution", txt = "Tes coups te soignent de {a} %, le double sous {b} %.", v = { a = 7, b = 40 }, n = 1, x = { "fievre" }, lot = 5 },
    { id = "forteresse", nom = "Forteresse", r = 4, f = "evolution", txt = "Immobile {b} s, tu subis {a} % de moins.", v = { a = 35, b = 2 }, n = 1, x = { "verre" }, lot = 5 },
    { id = "source_vive", nom = "Source vive", r = 4, f = "evolution", txt = "Au-dessus de {b} % de chakra, tes techniques font +{a} %.", v = { a = 22, b = 80 }, n = 1, lot = 5 },
    { id = "ombre_parfaite", nom = "Ombre parfaite", r = 4, f = "evolution", txt = "Invisible après chaque élimination ; le coup suivant fait +{a} %.", v = { a = 45, b = 4, c = 20 }, n = 1, x = { "grand_feu" }, lot = 5 },
    { id = "chef_meute", nom = "Chef de meute", r = 4, f = "evolution", txt = "Tes éliminations donnent +{a} % de dégâts aux alliés proches.", v = { a = 15, b = 6 }, n = 1, x = { "loup_solitaire" }, lot = 5 },
    { id = "second_depart", nom = "Second départ", r = 3, f = "retour", txt = "Tu gagnes {a} niveaux tout de suite.", v = { a = 2 }, n = 1, lot = 4 },
    { id = "colere_froide", nom = "Colère froide", r = 3, f = "retour", txt = "+{a} % contre un ennemi de plus haut niveau.", v = { a = 22 }, n = 1, lot = 4 },
    { id = "main_du_destin", nom = "Main du destin", r = 4, f = "retour", txt = "Ta prochaine offre : trois cartes épiques.", v = {  }, n = 1, lot = 9 },
    { id = "dernier_carre", nom = "Dernier carré", r = 4, f = "retour", txt = "Ton camp perd : +{a} % de dégâts et de résistance.", v = { a = 10 }, n = 1, lot = 5 },
}

-- une évolution remplace ses deux cartes
BN.Evolutions = {
    tempete = { "pas_leger", "troisieme_coup" },
    nuit_de_sang = { "sang_vif", "soif_combat" },
    forteresse = { "peau_tannee", "epines" },
    source_vive = { "souffle_profond", "encore" },
    ombre_parfaite = { "disparition", "embuscade" },
    chef_meute = { "meute", "vengeance" },
}

-- le numéro d'une carte (son rang) est ce qui passe sur le réseau
BN.Carte = {}
for i, c in ipairs(BN.Cartes) do
    c.num = i
    BN.Carte[c.id] = c
end

--- Une valeur de carte : celle du panel, sinon celle du catalogue.
function BN.V(id, k)
    local c = BN.Carte[id]
    if not c then return 0 end
    return tonumber(ARK_E and ARK_E("battle_c_" .. id .. "_" .. k)) or c.v[k] or 0
end

--- Sa chance de sortir : 1 = normale, 0 = carte retirée du jeu.
function BN.Chance(id)
    return tonumber(ARK_E and ARK_E("battle_c_" .. id .. "_chance")) or 1
end

--- La phrase lue par le joueur, avec les vraies valeurs du moment.
function BN.Phrase(id)
    local c = BN.Carte[id]
    if not c then return "" end
    return (string.gsub(c.txt, "{(%a)}", function(k)
        return (string.gsub(tostring(BN.V(id, k)), "%.", ","))
    end))
end

