-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/sh_fps_multicoeur.lua
-- Multicoeur en mode QUALITE et chez ceux qui n'ont rien choisi dans /fps (lu par cl_fps_multicoeur.lua).
-- 0 a 100 : part des joueurs, tiree de leur SteamID. Monter le chiffre ajoute des joueurs sans en retirer.
-- Regle de Slayn : aucun reglage graphique n'est force ; l'allumer pour tous est sa decision.
-- Se change a chaud dans la console du serveur. Rien ne bascule en pleine partie : le jeu du joueur lit la valeur
-- dans la minute et l'applique a sa connexion suivante, a l'allumage comme a la coupure.
CreateConVar("ark_multicoeur_normal", "0", FCVAR_REPLICATED,
    "Multicoeur en mode QUALITE et sans choix : pourcentage de joueurs (0 = eteint)", 0, 100)

-- Arret du multicoeur chez tous, PERFORMANCE et ULTRA compris (le reglage du dessus ne regle que la QUALITE). 1 = chacun
-- selon son mode, comme avant. 0 = le jeu du joueur le lit dans la minute et l'eteint a sa connexion suivante ; remis a 1,
-- il revient de la meme facon. Un multicoeur allume par le joueur lui-meme (autoexec) n'est jamais touche.
CreateConVar("ark_multicoeur_ok", "1", FCVAR_REPLICATED,
    "Multicoeur du jeu, tous modes (0 = coupe chez tous a leur prochaine connexion)", 0, 1)

-- Question « Éteindre le multicœur ? » apres deux parties mal finies en 12 heures. 0 = le jeu compte, sans rien demander : a
-- n'allumer qu'une fois prouve qu'une sortie normale n'est jamais comptee (menu, quitter, fenetre fermee, retry, redemarrage).
CreateConVar("ark_multicoeur_question", "0", FCVAR_REPLICATED,
    "Proposer d'eteindre le multicoeur apres deux parties mal finies (0 = compter seulement)", 0, 1)

-- Vue rapprochee du mode ULTRA (cl_ultra_vue.lua). 0 = coupee chez tous, a chaud, si elle gene.
CreateConVar("ark_ultra_vue_ok", "1", FCVAR_REPLICATED,
    "Vue rapprochee du mode ULTRA de /fps (0 = coupee chez tous)", 0, 1)

