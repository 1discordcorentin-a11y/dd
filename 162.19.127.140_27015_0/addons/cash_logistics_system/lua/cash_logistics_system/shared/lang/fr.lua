-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/shared/lang/fr.lua
local lang = {}

lang["safebox"] = "Coffre-fort"
lang["brinksTruck"] = "Fourgon blindé"
lang["conveyorNPC"] = "Convoyeur"
lang["mission"] = "Mission"
lang["manager"] = "Chef d'entreprise"
lang["inProgress"] = "En cours"
lang["timeLeft"] = "Temps restant"
lang["locked"] = "Vérouillé"

lang["spawnBlocked"] = "Un autre véhicule bloque le passage, ré-essayez"
lang["vanSpawned"] = "Votre fourgon blindé vous attends"
lang["vanStored"] = "Vous avez rangé votre fourgon blindé"
lang["vanAlreadySpawned"] = "Vous avez déjà récupéré votre fourgon"
lang["getYourVan"] = "Récupérez votre fourgon avant de commencer une mission"
lang["missionAccepted"] = "Mission démarée"
lang["missionCanceled"] = "Mission annulée"
lang["missionFailed"] = "Mission échouée"
lang["missionSuccess"] = "Mission réussie!"
lang["waitingSomeone"] = "J'attends quelqu'un, casses-toi!"
lang["unavalableMissions"] = "Aucune mission disponible actuellement"
lang["missionAlreadyDone"] = "Cette mission est déjà prise en charge par un autre convoyeur"
lang["storedCaseInVan"] = "Vous avez rangé une malette dans votre fourgon"
lang["tookCaseInVan"] = "Vous avez récupéré une malette dans votre fourgon"
lang["robbedCase"] = "Vous avez volé une malette d'argent!"
lang["noCaseFound"] = "Il n'y a pas de malette proche de ce fourgon"
lang["noMoreMoney"] = "Je t'ai déjà donné tout mon argent, va le déposer à la banque!"
lang["retrievedBriefcase"] = "Vous avez récupéré une malette contenant"
lang["failCooldown"] = "Vous avez raté une mission récente. Attendez %s pour en commencer une nouvelle"
lang["successCooldown"] = "Votre dernière mission réussie est trop récente. Attendez %s pour en commencer une nouvelle"
lang["vanSpawnCooldown"] = "Attendez %s pour récupérer votre fourgon"
lang["stoleBriefcaseMoney"] = "Vous avez volé %s dans cette valise"
lang["tooCloseToOpen"] = "Éloigner de %s pour ouvrir"
lang["copRobberyNotif"] = "Braquage en cours à la banque!"
lang["notEnoughCops"] = "Il n'y a pas assez de policiers pour braquer ce coffre (Minimum: %s)"
lang["briefcaseReturned"] = "Vous avez réstitué une valise volée à la banque (Récompense: %s)"
lang["copReturnedCase"] = "Un policier a récupéré votre valise volée"
lang["wantedReason"] = "Braquage [%s]"

lang["npcGuiTitle"] = "MISSIONS"
lang["company"] = "ENTREPRISE"
lang["transfer"] = "TRANSFERT"
lang["delay"] = "ÉCHÉANCE"
lang["distance"] = "DISTANCE"
lang["armoredVan"] = "FOURGON BLINDÉ"
lang["acceptMission"] = "ACCEPTER LA MISSION"
lang["cancelMission"] = "ANNULER LA MISSION"
lang["retrieveVan"] = "RÉCUPÉRER MON FOURGON"
lang["storeVan"] = "RANGER MON FOURGON"
lang["secureBriefcase"] = "SECURISER LA VALISE"
lang["damageToOpen"] = "ENDOMMAGER POUR OUVRIR"
lang["takeMoney"] = "RAMASSER L'ARGENT"
lang["storeBriefcase"] = "SORTIR/RANGER VALISE"
lang["startRobbery"] = "BRAQUER"

UBS_GLOBAL.Lang = lang

-- KAVEN ---------------------------------------------------------------------
-- Ajoute par tools/lot3.py, apres le francais livre : fautes (« Vérouillé »,
-- « démarée », « malette », « réstitué », « vous attends »), vouvoiement,
-- ponctuation. Le nombre d'un %s vient tel quel du script.
local L = UBS_GLOBAL.Lang
L["safebox"] = "Coffre-fort"
L["brinksTruck"] = "Fourgon blindé"
L["conveyorNPC"] = "Missions Brinks"
L["mission"] = "Mission"
L["manager"] = "Commerçant"
L["inProgress"] = "En cours"
L["timeLeft"] = "Temps restant"
L["locked"] = "Verrouillé"
L["spawnBlocked"] = "Un autre véhicule bloque la place, réessaie"
L["vanSpawned"] = "Ton fourgon blindé t'attend"
L["vanStored"] = "Tu as rangé ton fourgon blindé"
L["vanAlreadySpawned"] = "Tu as déjà sorti ton fourgon"
L["getYourVan"] = "Sors ton fourgon avant de commencer une mission"
L["missionAccepted"] = "Mission démarrée"
L["missionCanceled"] = "Mission annulée"
L["missionFailed"] = "Mission échouée"
L["missionSuccess"] = "Mission réussie !"
L["waitingSomeone"] = "J'attends quelqu'un, casse-toi !"
L["unavalableMissions"] = "Aucune mission disponible pour le moment"
L["missionAlreadyDone"] = "Cette mission est déjà prise par un autre convoyeur"
L["storedCaseInVan"] = "Tu as rangé une mallette dans ton fourgon"
L["tookCaseInVan"] = "Tu as récupéré une mallette dans ton fourgon"
L["robbedCase"] = "Tu as volé une mallette d'argent !"
L["noCaseFound"] = "Aucune mallette près de ce fourgon"
L["noMoreMoney"] = "Je t'ai déjà donné tout mon argent, va le déposer à la banque !"
L["retrievedBriefcase"] = "Tu as récupéré une mallette contenant"
L["failCooldown"] = "Tu as raté une mission il y a peu. Attends %s avant d'en reprendre une"
L["successCooldown"] = "Ta dernière mission est trop récente. Attends %s avant d'en reprendre une"
L["vanSpawnCooldown"] = "Attends %s s pour ressortir ton fourgon"
L["stoleBriefcaseMoney"] = "Tu as pris %s dans cette mallette"
L["tooCloseToOpen"] = "Trop près de la banque pour l'ouvrir : encore %s"
L["copRobberyNotif"] = "Braquage en cours à la banque !"
L["notEnoughCops"] = "Pas assez de policiers en ville pour braquer ce coffre (minimum : %s)"
L["briefcaseReturned"] = "Tu as restitué une mallette volée à la banque (prime : %s)"
L["copReturnedCase"] = "Un policier a récupéré ta mallette volée"
L["wantedReason"] = "Braquage : %s"
L["npcGuiTitle"] = "MISSIONS"
L["company"] = "ENTREPRISE"
L["transfer"] = "TRANSFERT"
L["delay"] = "DÉLAI"
L["distance"] = "DISTANCE"
L["armoredVan"] = "FOURGON BLINDÉ"
L["acceptMission"] = "ACCEPTER LA MISSION"
L["cancelMission"] = "ANNULER LA MISSION"
L["retrieveVan"] = "SORTIR MON FOURGON"
L["storeVan"] = "RANGER MON FOURGON"
L["secureBriefcase"] = "SÉCURISER LA MALLETTE"
L["damageToOpen"] = "TIRER DESSUS POUR L'OUVRIR"
L["takeMoney"] = "RAMASSER L'ARGENT"
L["storeBriefcase"] = "SORTIR / RANGER LA MALLETTE"
L["startRobbery"] = "BRAQUER"

