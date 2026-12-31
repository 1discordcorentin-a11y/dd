-- oink.industries
-- lua source: addons/lp_mesure/lua/autorun/lp_mesure_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_mesure 1.2.0 (29/12/2026)
    Outil de MESURE, à la demande : d'où viennent les FPS perdus chez les joueurs et le temps perdu par le serveur.
    Il ne règle rien et ne modifie aucun addon. Hors mesure, il ne fait RIEN : aucun hook, aucun minuteur.

    Console du serveur (ou superadmin en jeu) :
        lp_mesure                 mesure de 120 s : le serveur + le PC des membres du staff connectés
        lp_mesure 180 tous        durée au choix (30 à 300 s) ; « tous » = le staff + un échantillon de joueurs
        lp_mesure 120 aucun       le serveur seul
        lp_mesure 120 staff complet   en plus : messages réseau envoyés et lectures / écritures bloquantes. Pour cela
                                  quelques fonctions du jeu (net.Start, net.Send…, sql.Query, file.*) sont remplacées
                                  le temps de la mesure : À ESSAYER D'ABORD SUR LE SERVEUR DE DEV.
        lp_mesure_stop            arrêt immédiat, tout est remis en place
    Rapport : garrysmod/data/lp_mesure/rapport_<date>_<heure>.txt (un seul fichier à envoyer).

    VEILLE (1.1.0), pour trouver ce qui cause les à-coups : mesure longue du serveur seul.
        lp_veille                 30 minutes ; lp_veille 60 = une heure (1 à 1440 minutes)
        lp_veille 30 complet      en plus : les minuteurs créés pendant la veille et les lectures / écritures bloquantes.
                                  timer.Create, timer.Simple, sql.Query, file.* sont remplacées le temps de la veille :
                                  À ESSAYER D'ABORD SUR LE SERVEUR DE DEV.
        lp_veille_etat            où elle en est ; lp_veille_stop : arrêt immédiat, tout est remis en place
    Chaque à-coup (40 ms et plus entre deux ticks) est décrit : durée, fonction qui l'explique, ce qui se passait.
    Fichier : garrysmod/data/lp_mesure/veille_<date>_<heure>.txt, réécrit toutes les 5 minutes.
    1.2.0 : sur le serveur, toutes les fonctions du mode de jeu et les commandes de console sont chronométrées elles
    aussi. La veille note en plus les petits retards (28 à 40 ms), suit la mémoire Lua pour dater les passages du
    ramasse-miettes, et donne les événements rares vus pendant un à-coup qu'aucune fonction n'explique.

    Chez n'importe quel joueur (sa propre console) : lp_fps [secondes] → mesure de son PC seulement, résultat dans sa
    console et dans garrysmod/data/lp_mesure_fps.txt de SON jeu. Rien n'est envoyé au serveur.
    « staff » = les joueurs pour qui IsAdmin() est vrai ; les autres grades comptent comme des joueurs.

    Comment : pendant la mesure, les fonctions des addons appelées par le jeu (hooks, fonctions du mode de jeu,
    entités et armes en Lua, panneaux d'interface, messages réseau reçus, commandes de console) sont chronométrées là
    où elles sont rangées ;
    à la fin, tout est remis d'origine. Sans l'option « complet », aucune fonction du jeu lui-même n'est remplacée.
    Le code protégé ou chargé sans fichier (anti-triche LSAC, addons chiffrés) n'est jamais touché : il est listé
    comme « non chronométré ».
    La veille lit en plus la physique du moteur et, avec ULib, le temps passé dans Tick et Think hors des fonctions
    chronométrées (anti-triche, code protégé), sans toucher à leurs hooks.
    Limites : les minuteurs déjà créés (timer.Create) ne peuvent pas être chronométrés ; le rendu du moteur (carte, modèles,
    particules) apparaît comme « le reste ». La mesure elle-même coûte un peu (deux lectures d'horloge par appel).
---------------------------------------------------------------------------]]
LPMesure = LPMesure or {}

-- Fichiers rechargés sans redémarrage (lua_openscript autorun/lp_mesure_init.lua) alors qu'une mesure ou une veille
-- tourne avec l'ancien code : on l'arrête proprement d'abord, sinon ses enveloppes resteraient en place.
if SERVER and LPMesure.Version then
    local A = LPMesure
    if istable(A.Veille) and A.Veille.enCours and isfunction(A.Veille.Arreter) then pcall(A.Veille.Arreter, "fichiers rechargés") end
    if istable(A.Serveur) and A.Serveur.enCours and isfunction(A.Serveur.Finir) then pcall(A.Serveur.Finir, true) end
    if A.Actif and isfunction(A.Arreter) then pcall(A.Arreter) end
end

LPMesure.Version = "1.2.0"   -- 1.2.0 : mode de jeu entier et commandes chronométrés, petits retards, ramasse-miettes, événements rares ; 1.1.0 : veille longue durée (lp_veille), chaque à-coup décrit avec sa cause ; 1.0.2 : hooks « surveillés » reconnus hook par hook ; 1.0.1 : ne touche plus aux hooks d'un addon qui se surveille (ChrononLabs)

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lp_mesure/sh_profil.lua")
    AddCSLuaFile("lp_mesure/cl_mesure.lua")
    util.AddNetworkString("lpmesure.demande")
    util.AddNetworkString("lpmesure.resultat")
    include("lp_mesure/sh_profil.lua")
    include("lp_mesure/sv_rapport.lua")
    include("lp_mesure/sv_mesure.lua")
else
    include("lp_mesure/sh_profil.lua")
    include("lp_mesure/cl_mesure.lua")
end

