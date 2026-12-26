-- oink.industries
-- lua source: addons/lbdh_langue/lua/lbdh_langue/en/04_accueil.lua
--[[ LBDH Langue — dictionnaire anglais : accueil des nouveaux, guide du soldat,
     conseils, F4 guidé (lbdh_accueil). \194\160 = espace insécable, comme dans le code. ]]

local NB = "\194\160"

LBDH_Langue.Ajouter({
    -- Fenêtre d'arrivée
    ["Bienvenue, soldat."] = "Welcome, soldier.",
    ["Ce guide se rouvre à tout moment"] = "This guide can be reopened at any time",
    [": tape !guide dans le chat."] = ": type !guide in the chat.",
    ["L'ESSENTIEL DU RÈGLEMENT"] = "THE ESSENTIAL RULES",
    ["Passer"] = "Skip",
    ["Ici, on joue la guerre en RP sérieux : ton personnage vit, obéit et a peur comme un vrai soldat."]
        = "Here the war is played as serious RP: your character lives, obeys and is afraid like a real soldier.",
    ["Deux camps"] = "Two sides",
    ["Les Alliés (américains) contre l'Axe (allemands)."] = "The Allies (Americans) against the Axis (Germans).",
    ["Ton poste"] = "Your post",
    ["Appuie sur {F4}, choisis ton camp, puis prends le poste de Recrue."] = "Press {F4}, pick a side, then take the Recruit post.",
    ["Ta formation"] = "Your training",
    ["Un gradé de ton camp viendra te former : c'est là que tout commence."] = "An NCO of your side will come and train you: that is where it all begins.",

    -- L'essentiel du règlement
    ["Ne tue pas, ne tire pas, ne frappe pas sans raison valable. Jamais sur ton propre camp."]
        = "Do not kill, shoot or hit without a valid reason. Never your own side.",
    ["Blessé, joue tes blessures : sous 30 PV arme de poing seulement, sous 15 PV ni course ni saut, sous 10 PV tu rampes."]
        = "Wounded, play your wounds: under 30 HP sidearm only, under 15 HP no running or jumping, under 10 HP you crawl.",
    ["Arme pointée sur toi, menace, capture : ton personnage a peur et réagit en conséquence."]
        = "A weapon pointed at you, a threat, a capture: your character is afraid and reacts accordingly.",
    ["Après ta mort, attends la fin du compteur NLR avant de retourner au front, et oublie ce que tu savais."]
        = "After your death, wait for the NLR timer to end before going back to the front, and forget what you knew.",
    ["N'utilise aucune info hors jeu (nom au-dessus de la tête, Discord, stream) pour avoir un avantage."]
        = "Do not use any out-of-game information (name above the head, Discord, stream) to gain an advantage.",
    ["Un prénom et un nom de ton camp : allemand pour l'Axe, américain pour les Alliés. Pas de surnom, pas de jeu de mots."]
        = "A first and last name of your side: German for the Axis, American for the Allies. No nickname, no pun.",
    ["Ne sors jamais seul de ta base : 3 minimum, dont un caporal ou un sous-officier."]
        = "Never leave your base alone: 3 minimum, including a corporal or an NCO.",
    ["En trêve, pas d'attaque : tu restes dans ton secteur. Si tu croises l'ennemi, tu tires pour te replier."]
        = "During a truce, no attacks: you stay in your sector. If you run into the enemy, you shoot to fall back.",
    ["Pas d'insultes ni de propos discriminatoires, pas de vocal hors RP. Un bug se signale, il ne s'exploite pas."]
        = "No insults or discriminatory remarks, no out-of-RP voice chat. A bug is reported, not exploited.",
    ["Le physgun sert à construire : ne te promène pas avec et ne vise personne avec son laser."]
        = "The physgun is for building: do not walk around with it and do not aim its laser at anyone.",
    ["3 avertissements : ban 24 h · 6 : 1 semaine · 9 : 1 mois · au-delà : 6 mois. Tu as une semaine pour contester, par ticket (!ticket)."]
        = "3 warnings: 24 h ban · 6: 1 week · 9: 1 month · beyond: 6 months. You have one week to appeal, by ticket (!ticket).",

    -- Les six étapes
    ["LE FRONT"] = "THE FRONT",
    ["Choisis ta langue"] = "Choose your language",
    ["Français ou English · !francais / !english"] = "Français or English · !francais / !english",
    ["Arrivé en Normandie"] = "Arrived in Normandy",
    ["Rejoins un camp"] = "Join a side",
    ["Appuie sur {F4} · Alliés ou Axe · poste Recrue"] = "Press {F4} · Allies or Axis · Recruit post",
    ["Choisis ton nom"] = "Choose your name",
    ["Prénom et nom de ton camp (allemand ou américain) · /name"] = "First and last name of your side (German or American) · /name",
    ["Prends tes armes"] = "Take your weapons",
    ["Armurerie de ta base · {E} sur le casier"] = "Armoury of your base · {E} on the locker",
    ["Lis l'essentiel du règlement"] = "Read the essential rules",
    ["!guide · 2 minutes"] = "!guide · 2 minutes",
    ["Fais-toi former"] = "Get trained",
    ["Reste à la base : un gradé est prévenu et vient te chercher"] = "Stay at the base: an NCO has been notified and will come for you",
    ["Tu es prêt. Bon courage, soldat."] = "You are ready. Good luck, soldier.",
    ["ÉTAPE %d / %d"] = "STEP %d / %d",
    [" · aide complète"] = " · full help",
    ["en formation"] = "in training",
    ["Recrue en attente : %s attend sa formation à la base depuis %s"] = "Recruit waiting: %s has been waiting for training at the base for %s",

    -- Conseils au bon moment
    ["Ce conseil ne s'affiche qu'une fois."] = "This tip is shown only once.",
    ["une minute"] = "one minute",
    ["selon le nombre de joueurs en ligne."] = "depending on the number of players online.",
    ["selon le nombre de joueurs de ton camp."] = "depending on the number of players on your side.",
    ["PREMIÈRE MORT · NLR"] = "FIRST DEATH · NLR",
    ["Ne retourne pas au front avant la fin du compteur."] = "Do not go back to the front before the timer ends.",
    ["Le compteur NLR est en haut à droite" .. NB .. ": "] = "The NLR timer is at the top right" .. NB .. ": ",
    [NB .. "ce" .. NB .. "soir,"] = NB .. "tonight,",
    [NB .. "en" .. NB .. "ce" .. NB .. "moment,"] = NB .. "right now,",
    ["Ton personnage oublie ce qu'il a vu avant sa mort."] = "Your character forgets what he saw before dying.",
    ["TU ES À TERRE"] = "YOU ARE DOWN",
    ["Un médecin peut te relever."] = "A medic can get you back up.",
    ["Il maintient E pendant une minute."] = "He holds E for one minute.",
    ["Il maintient E pendant %s."] = "He holds E for %s.",
    ["Sans soin, tu succombes au bout d'une minute."] = "Without care, you die after one minute.",
    ["Sans soin, tu succombes au bout de %s."] = "Without care, you die after %s.",
    ["VOTE DE L'ACTIF"] = "ACTIVE VOTE",
    ["Lance-t-on le combat" .. NB .. "?"] = "Do we start the fight?",
    [" puis clique OUI ou NON,"] = " then click YES or NO,",
    ["ou tape !oui" .. NB .. "/" .. NB .. "!non."] = "or type !oui" .. NB .. "/" .. NB .. "!non.",
    ["HOSTILITÉ"] = "HOSTILITY",
    ["Les points se prennent maintenant."] = "Points can be captured now.",
    ["Restez à plusieurs dans la zone."] = "Stay in groups in the zone.",
    ["Ne sors jamais seul de la base" .. NB .. ": 3" .. NB .. "minimum."] = "Never leave the base alone: 3" .. NB .. "minimum.",
    ["TRÊVE · DRAPEAU FIGÉ"] = "TRUCE · FLAGS FROZEN",
    ["Pas d'attaque pendant la trêve."] = "No attacks during the truce.",
    ["Reste dans ton secteur."] = "Stay in your sector.",
    ["Si tu croises l'ennemi, tu tires pour te replier."] = "If you run into the enemy, you shoot to fall back.",

    -- F4 guidé
    ["Camp complet pour l'instant" .. NB .. ": reviens en arrière et rejoins les Alliés."] = "This side is full for now: go back and join the Allies.",
    ["Camp complet pour l'instant" .. NB .. ": reviens en arrière et rejoins l'Axe."] = "This side is full for now: go back and join the Axis.",
    ["%d en ligne"] = "%d online",
    ["Choisis ton camp"] = "Choose your side",
    ["Choisis ton régiment"] = "Choose your regiment",
    ["Pour débuter" .. NB .. ": le %s, l'infanterie."] = "To start: the %s, the infantry.",
    ["après ta formation"] = "after your training",
    ["Clique sur Alliés ou sur Axe. Tu pourras en changer plus tard."] = "Click Allies or Axis. You can change later.",
    ["Clique sur Alliés. Tu pourras en changer plus tard."] = "Click Allies. You can change later.",
    ["Clique sur Axe. Tu pourras en changer plus tard."] = "Click Axis. You can change later.",
    ["Complet pour l'instant" .. NB .. ": les Alliés ont %d joueurs de plus"] = "Full for now: the Allies have %d more players",
    ["Complet pour l'instant" .. NB .. ": les Alliés ont %d joueur de plus"] = "Full for now: the Allies have %d more player",
    ["Complet pour l'instant" .. NB .. ": l'Axe a %d joueurs de plus"] = "Full for now: the Axis has %d more players",
    ["Complet pour l'instant" .. NB .. ": l'Axe a %d joueur de plus"] = "Full for now: the Axis has %d more player",
    ["Rejoins plutôt les Alliés"] = "Join the Allies instead",
    ["Rejoins plutôt l'Axe"] = "Join the Axis instead",
    ["CONSEILLÉ POUR DÉBUTER"] = "RECOMMENDED TO START",
    ["Pour débuter, reviens en arrière (‹" .. NB .. "RETOUR) et prends le %s."] = "To start, go back (‹" .. NB .. "BACK) and take the %s.",
    ["Prends le poste de recrue"] = "Take the recruit post",
    ["%s est déjà choisi" .. NB .. ": clique sur «" .. NB .. "DEVENIR" .. NB .. "%s" .. NB .. "»."] = "%s is already selected: click “" .. NB .. "BECOME" .. NB .. "%s" .. NB .. "”.",
    ["Les autres postes s'obtiennent en jeu."] = "The other posts are earned in game.",
    ["Clique sur «" .. NB .. "%s" .. NB .. "» dans la liste."] = "Click “" .. NB .. "%s" .. NB .. "” in the list.",

    -- Guide du soldat
    ["GUIDE DU SOLDAT"] = "SOLDIER'S GUIDE",
    ["règlement"] = "rules",
    ["Ouvrir le menu des postes"] = "Open the posts menu",
    ["Lire l'essentiel"] = "Read the essentials",
    ["PREMIERS PAS"] = "FIRST STEPS",
    ["Sept étapes, de l'arrivée au front. Elles se cochent au fur et à mesure que tu avances."]
        = "Seven steps, from arrival to the front. They get ticked as you progress.",
    ["Tout est fait : tu n'as plus besoin de la liste. Voici le chemin d'une recrue, pour aider ceux qui arrivent."]
        = "All done: you no longer need the list. Here is a recruit's path, to help those who arrive.",
    ["À FAIRE"] = "TO DO",
    ["EN COURS"] = "IN PROGRESS",
    ["Afficher la liste à l'écran"] = "Show the list on screen",
    ["Masquer la liste à l'écran"] = "Hide the list on screen",
    ["Revoir l'accueil"] = "See the welcome again",
    ["L'ESSENTIEL EN %d RÈGLES"] = "THE ESSENTIALS IN %d RULES",
    ["L'ESSENTIEL EN %d RÈGLE"] = "THE ESSENTIALS IN %d RULE",
    ["Le règlement complet fait foi. Voici ce qu'il faut savoir dès la première minute."]
        = "The full rules prevail. Here is what you need to know from the first minute.",
    ["Lire le règlement complet"] = "Read the full rules",
    ["J'ai lu l'essentiel"] = "I have read the essentials",
    ["(%s ce soir)"] = "(%s tonight)",
    ["(jusqu'à %s)"] = "(up to %s)",
    ["LE CYCLE DU FRONT"] = "THE FRONT CYCLE",
    ["TRÊVE"] = "TRUCE",
    ["Pas d'attaque. Chacun reste dans son secteur."] = "No attacks. Everyone stays in their sector.",
    ["Dès" .. NB .. "%d" .. NB .. "soldats par camp. {F3} puis clic, ou **!oui** / **!non**."] = "From" .. NB .. "%d" .. NB .. "soldiers per side. {F3} then click, or **!oui** / **!non**.",
    ["Dès" .. NB .. "%d" .. NB .. "soldat par camp. {F3} puis clic, ou **!oui** / **!non**."] = "From" .. NB .. "%d" .. NB .. "soldier per side. {F3} then click, or **!oui** / **!non**.",
    ["PRÉPARATION"] = "PREPARATION",
    ["On s'équipe et on se regroupe."] = "Gear up and regroup.",
    ["Les points se prennent. Combat ouvert."] = "Points can be taken. Open combat.",
    ["Puis nouveau vote."] = "Then a new vote.",
    ["**Un secteur pris en entier pendant l'hostilité** : %d" .. NB .. "min de trêve, puis l'hostilité reprend toute seule."]
        = "**A sector fully taken during hostility**: %d" .. NB .. "min of truce, then hostility resumes by itself.",
    ["À terre, un médecin te relève en maintenant E. Mort, tu" .. NB .. "réapparais à ta base en maintenant {ESPACE}. Ensuite, NLR : pas de retour au front avant la fin du compteur %s."]
        = "Down, a medic gets you back up by holding E. Dead, you" .. NB .. "respawn at your base by holding {ESPACE}. Then NLR: no return to the front before the timer ends %s.",
    ["À terre, un médecin te relève en maintenant E. Mort, tu" .. NB .. "réapparais à ta base en maintenant {ESPACE}. Ensuite, NLR : pas de retour au front avant la fin du compteur."]
        = "Down, a medic gets you back up by holding E. Dead, you" .. NB .. "respawn at your base by holding {ESPACE}. Then NLR: no return to the front before the timer ends.",
    ["Mort, tu" .. NB .. "réapparais à ta base en maintenant {ESPACE}. Ensuite, NLR : pas de retour au front avant la fin du compteur %s."]
        = "Dead, you" .. NB .. "respawn at your base by holding {ESPACE}. Then NLR: no return to the front before the timer ends %s.",
    ["Mort, tu" .. NB .. "réapparais à ta base en maintenant {ESPACE}. Ensuite, NLR : pas de retour au front avant la fin du compteur."]
        = "Dead, you" .. NB .. "respawn at your base by holding {ESPACE}. Then NLR: no return to the front before the timer ends.",
    ["PRENDRE UN SECTEUR"] = "TAKING A SECTOR",
    ["La carte est découpée en secteurs de 3 points. Ton camp n'attaque un secteur que s'il tient tout le secteur d'avant. Restez à plusieurs dans la zone : un seul défenseur suffit à la bloquer (CONTESTÉ)."]
        = "The map is split into sectors of 3 points. Your side only attacks a sector if it holds the whole previous one. Stay in groups in the zone: a single defender is enough to block it (CONTESTED).",
    ["{M} ouvre la carte du front."] = "{M} opens the front map.",
    ["BLESSÉ, À TERRE, MORT"] = "WOUNDED, DOWN, DEAD",
    ["EN GROUPE"] = "IN A GROUP",
    ["{F2} ouvre les escouades : un sous-officier en crée une et" .. NB .. "t'invite quand tu es près de lui. Ne sors jamais seul de" .. NB .. "la" .. NB .. "base" .. NB .. ":" .. NB .. "3" .. NB .. "minimum."]
        = "{F2} opens the squads: an NCO creates one and" .. NB .. "invites you when you are near him. Never leave the" .. NB .. "base" .. NB .. "alone:" .. NB .. "3" .. NB .. "minimum.",
    ["Les durées viennent des réglages du serveur : elles sont toujours à jour."] = "Durations come from the server settings: they are always up to date.",

    -- Touches
    ["CLIC GAUCHE"] = "LEFT CLICK", ["CLIC DROIT"] = "RIGHT CLICK", ["CLIC MOLETTE"] = "MIDDLE CLICK",
    ["SOURIS 4"] = "MOUSE 4", ["SOURIS 5"] = "MOUSE 5", ["ENTRÉE"] = "ENTER", ["ESPACE"] = "SPACE",
    ["CTRL DROIT"] = "RIGHT CTRL", ["CTRL GAUCHE"] = "LEFT CTRL", ["MAJ DROITE"] = "RIGHT SHIFT", ["MAJ GAUCHE"] = "LEFT SHIFT",
    ["MAJ"] = "SHIFT", ["VERR. MAJ"] = "CAPS LOCK", ["SUPPR"] = "DEL", ["RETOUR ARRIÈRE"] = "BACKSPACE", ["TAB"] = "TAB",
    ["Menu des postes"] = "Posts menu",
    ["Escouades"] = "Squads",
    ["Curseur (voter, construire)"] = "Cursor (vote, build)",
    ["Carte du front"] = "Front map",
    ["Joueurs et points"] = "Players and points",
    ["Portée de la voix"] = "Voice range",
    ["Parler (maintenir)"] = "Talk (hold)",
    ["Chat local"] = "Local chat",
    ["Deux fois : se coucher"] = "Twice: go prone",
    ["Se coucher"] = "Go prone",
    ["Vue à la 3e personne (coupée avec une arme)"] = "Third-person view (off with a weapon)",
    ["Utiliser, parler aux PNJ"] = "Use, talk to NPCs",
    ["Avec « Mains » : gestes"] = "With “Hands”: gestures",
    ["Débloquer une arme enrayée"] = "Clear a jammed weapon",
    ["Réapparaître (maintenir)"] = "Respawn (hold)",
    ["Ce guide"] = "This guide",
    ["Écrire au staff : un joueur, un bug, un blocage"] = "Write to the staff: a player, a bug, being stuck",
    ["Changer ton nom RP"] = "Change your RP name",
    ["Décrire une action de ton personnage"] = "Describe an action of your character",
    ["Radio écrite de ton camp : /us pour les Alliés, /all pour l'Axe"] = "Written radio of your side: /us for the Allies, /all for the Axis",
    ["Ton NLR du moment"] = "Your current NLR",
    ["État du front : phase et effectifs"] = "Front status: phase and headcount",
    ["Voter pendant un vote d'actif"] = "Vote during an active vote",
    ["Tes spécialités et leurs niveaux"] = "Your specialties and their levels",
    ["Menu des caisses"] = "Crates menu",
    ["COMMANDES DU CHAT"] = "CHAT COMMANDS",
    ["TOUCHES ET COMMANDES"] = "KEYS AND COMMANDS",
    ["Ce sont tes touches à toi : si tu en as changé une dans les options, c'est elle qui s'affiche ici."]
        = "These are your own keys: if you changed one in the options, that one is shown here.",

    -- Aide
    ["**Carrés roses ou ERROR** : installe toute la collection Workshop, puis relance le jeu."]
        = "**Pink squares or ERROR**: install the whole Workshop collection, then restart the game.",
    ["**Timed out à la première connexion** : reconnecte-toi sans fermer le jeu, ça passe au 2e essai."]
        = "**Timed out on first connection**: reconnect without closing the game, it works on the 2nd try.",
    ["**Le chat HRP (//) est coupé** ; « @ » ne va pas au staff : passe par **!ticket**."]
        = "**OOC chat (//) is disabled**; “@” does not reach the staff: use **!ticket**.",
    ["BESOIN D'AIDE"] = "NEED HELP",
    ["Un problème avec un joueur, bloqué dans le décor, un bug ? Tape **!ticket** (ou **///**) : le staff reçoit ton ticket."]
        = "A problem with a player, stuck in the scenery, a bug? Type **!ticket** (or **///**): the staff receives your ticket.",
    ["PROBLÈMES FRÉQUENTS"] = "COMMON PROBLEMS",
})

