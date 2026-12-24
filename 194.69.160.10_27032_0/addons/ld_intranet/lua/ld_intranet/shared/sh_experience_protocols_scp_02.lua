-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience_protocols_scp_02.lua
-- LD Intranet · banques SCP protocoles (partie 2/6)
-- Complète LD_Intranet.ExperienceProtocolPool.scp — chargé avant sh_experience_protocols.lua
LD_Intranet = LD_Intranet or {}
LD_Intranet.ExperienceProtocolPool = LD_Intranet.ExperienceProtocolPool or { domains = {}, scp = {} }

local function scenario(hyp, method, steps)
	return { hyp = hyp, method = method, steps = steps }
end

local function scpBank(label, scenarios)
	return { label = label, scenarios = scenarios or {} }
end

local SCP = LD_Intranet.ExperienceProtocolPool.scp

SCP["096"] = scpBank("SCP-096", {
	scenario(
		"096 reste docile tant qu'aucune image du visage n'est perçue ; toute rupture de cette règle déclenche l'agression.",
		"Tests uniquement sur dos / silhouette ; caméras orientées sol ; Classe-D avec œillères. Aucune photo du visage.",
		{
			"Contrôler : aucune image faciale dans la salle.",
			"Observer dos / silhouette pendant la fenêtre.",
			"Si sortie de docilité : arrêt et confinement.",
			"Journaliser distance et incidents évités.",
		}
	),
	scenario(
		"Un écran volontairement pixelisé sous seuil ne déclenche pas 096 (à confirmer), contrairement à une image nette interdite.",
		"Matériel pré-validé uniquement ; jamais d'image nette du visage ; run pixelisé vs run silhouette.",
		{
			"Valider le matériel pixelisé avec la sécurité.",
			"Run silhouette (contrôle docile).",
			"Run écran pixelisé sous seuil.",
			"Stop immédiat au moindre signe d'agitation.",
		}
	),
	scenario(
		"Le délai entre perception fortuite et course diminue si la cible est plus proche (données d'incident simulé sans exposition réelle du visage).",
		"Simulation table + revue de logs d'incidents passés ; pas de test vivant du visage.",
		{
			"Brief sécurité : aucun test vivant du visage.",
			"Revoir 3 incidents archivés (distance / délai).",
			"Tracer distance vs délai.",
			"Mettre à jour la fiche de zone.",
		}
	),
	scenario(
		"Deux opérateurs en relais d'attention sur le dos de 096 maintiennent la docilité plus longtemps qu'un seul.",
		"Relais chronométré regard-dos ; un vs deux opérateurs ; mesure du temps avant fatigue / erreur.",
		{
			"Run un opérateur ; chrono jusqu'à fatigue signalée.",
			"Run relais à deux.",
			"Comparer.",
			"Aucun cadrage facial.",
		}
	),
	scenario(
		"096 ignore les Classes-D placées hors de son champ tant que le visage n'est pas exposé.",
		"Classes-D en zone morte visuelle (dos 096) ; observation 8 min ; confirmer l'absence de réaction.",
		{
			"Positionner 096 dos aux Classes-D.",
			"Surveiller 8 min.",
			"Noter toute orientation inhabituelle.",
			"Extraire les Classes-D.",
		}
	),
	scenario(
		"Un bruit fort seul ne déclenche pas l'agression si le visage reste non perçu.",
		"Stimulus sonore standardisé ; observation de la posture docile ; caméras sol uniquement.",
		{
			"Baseline posture.",
			"Stimulus sonore.",
			"Vérifier le maintien de la docilité.",
			"Stop si agitation atypique.",
		}
	),
	scenario(
		"Une silhouette de profil est tolérée plus longtemps qu'une orientation trois-quarts risquée.",
		"A/B profil strict vs trois-quarts (sans visage) ; signes d'agitation.",
		{
			"Run profil.",
			"Évaluer go/no-go trois-quarts.",
			"Si go : run court.",
			"Stop au moindre signe.",
		}
	),
	scenario(
		"Le personnel en salle adjacente derrière vitre polarisante reste sûr si aucun reflet facial n'est possible.",
		"Checklist reflets ; inspection polarisation ; validation sécurité avant run scientifique.",
		{
			"Inspecter reflets.",
			"Corriger tout reflet facial possible.",
			"Valider go/no-go.",
			"Puis observation dos uniquement.",
		}
	),
	scenario(
		"096 se calme après un incident interrompu avec un délai mesurable (post-agitation sans visage vu).",
		"Agitation non faciale (bruit) ; chrono retour docile — sans jamais exposer le visage.",
		{
			"Stimulus non facial.",
			"Noter l'agitation.",
			"Chrono retour docile.",
			"Aucun cadrage facial.",
		}
	),
	scenario(
		"Les Classes-D avec œillères + guide tactile performant mieux le relais dos que sans guide.",
		"A/B avec / sans guide tactile ; erreurs de relais.",
		{
			"Run sans guide.",
			"Run avec guide.",
			"Comparer erreurs.",
			"Sécurité renforcée.",
		}
	),
	scenario(
		"Un dessin volontairement non facial (corps sans tête) ne déclenche pas 096.",
		"Matériel pré-validé corps sans tête ; observation docilité.",
		{
			"Valider le matériel avec sécu.",
			"Présenter hors visage.",
			"Confirmer docilité.",
			"Retirer le matériel.",
		}
	),
	scenario(
		"La distance de sécurité post-incident archivé informe le rayon d'exclusion actuel.",
		"Revue 3 incidents ; extraire distances ; mettre à jour marquage sol.",
		{
			"Lire archives.",
			"Extraire distances.",
			"Marquer le sol.",
			"Brief équipe.",
		}
	),
	scenario(
		"Un opérateur qui panique (cri) n'aggrave pas si le visage reste non exposé — à confirmer en conditions contrôlées.",
		"Stimulus cri sans orientation faciale ; posture 096.",
		{
			"Baseline docile.",
			"Cri distant dos à 096.",
			"Vérifier posture.",
			"Stop si agitation.",
		}
	),
	scenario(
		"Double vitre + filtre réduit le risque de reflet facial incident.",
		"Checklist reflets avant/après ajout filtre ; validation go/no-go.",
		{
			"Inspection sans filtre.",
			"Ajouter filtre autorisé.",
			"Réinspection.",
			"Valider go.",
		}
	),
	scenario(
		"Tout smartphone en salle est un risque facial accidentel — fouille obligatoire.",
		"Checklist fouille téléphones ; casiers.",
		{
			"Fouille pré-entrée.",
			"Casiers verrouillés.",
			"Scan salle.",
			"Lancer run dos/silhouette.",
		}
	),
	scenario(
		"096 suit du regard (nuque) une cible sonore sans se lever tant que docile.",
		"Stimulus sonore latéral ; orientation nuque / épaules.",
		{
			"Baseline orientation.",
			"Stimulus latéral.",
			"Noter orientation.",
			"Aucun visage.",
		}
	),
	scenario(
		"Un rideau opaque sur vitre élimine les risques de silhouette faciale réfléchie.",
		"Inspection reflets ; ajout rideau ; revalidation.",
		{
			"Inspection initiale.",
			"Pose rideau.",
			"Réinspection.",
			"Go/no-go.",
		}
	),
	scenario(
		"Le brief « ne jamais dire visage / photo » réduit les erreurs de jargon en salle.",
		"Quiz jargon pré-run ; taux d'erreurs lexicales.",
		{
			"Brief interdit lexical.",
			"Quiz.",
			"Corriger.",
			"Ouvrir la salle.",
		}
	),
	scenario(
		"Toute tablette / écran de briefing hors salle avant entrée (contamination image).",
		"Checklist no-screen ; casiers.",
		{
			"Casiers écrans.",
			"Fouille.",
			"Valider.",
			"Entrer.",
		}
	),
	scenario(
		"096 se balance / micro-mouvements dociles : baseline à documenter pour détecter l'agitation.",
		"Vidéo baseline 3 min ; catalogue micro-mouvements.",
		{
			"Filmer baseline.",
			"Cataloguer.",
			"Référence agitation.",
			"Aucun visage.",
		}
	),
	scenario(
		"Un projecteur orienté sol (pas mur) pour brief in-situ sans risque de silhouette faciale.",
		"Validation orientation projecteur ; test reflets.",
		{
			"Installer sol only.",
			"Inspecter reflets.",
			"Go/no-go.",
			"Brief.",
		}
	),
	scenario(
		"Compte à rebours de rupture doit être non verbal (signes) pour éviter panique vocale.",
		"A/B compte verbal vs signes ; erreurs relais.",
		{
			"Run verbal.",
			"Run signes.",
			"Comparer erreurs.",
			"Adopter signes.",
		}
	),
	scenario(
		"Badge caméra corps interdit en salle 096 (risque facial involontaire).",
		"Fouille caméras corps ; casiers.",
		{
			"Fouille.",
			"Casiers.",
			"Valider.",
			"Run dos only.",
		}
	),
	scenario(
		"096 respire / micro-soupirs en docilité : catalogue audio baseline.",
		"Audio baseline 3 min sans stimulus.",
		{
			"Silence salle.",
			"Enregistrer.",
			"Cataloguer.",
			"Référence agitation.",
		}
	),
	scenario(
		"Télémetre laser au sol pour distance D↔096 sans lever les yeux vers le haut du corps.",
		"Laser sol ; protocole visée basse.",
		{
			"Brief visée basse.",
			"Mesurer.",
			"Noter distance.",
			"Aucun cadrage haut.",
		}
	),
	scenario(
		"Abort si un opérateur dit le mot « face/visage » en salle (conditionnement lexical).",
		"Drill mot interdit ; abort et reset.",
		{
			"Brief mots interdits.",
			"Drill.",
			"Abort sur mot.",
			"Reset brief.",
		}
	),
})

SCP["106"] = scpBank("SCP-106", {
	scenario(
		"Un coupon d'acier placé à distance fixe corrodera plus vite en présence de 106 qu'un coupon témoin hors zone.",
		"Coupons à 1 m / 3 m ; observation + pesée ; aucun contact Classe-D.",
		{
			"Peser / photographier les coupons.",
			"Exposer ; surveiller 106.",
			"Récupérer (outil long) ; peser.",
			"Comparer vs témoin hors zone.",
		}
	),
	scenario(
		"106 préférera les zones humides / dégradées du montage pour se manifester.",
		"Deux zones aménagées (sèche vs humide) ; noter la zone d'apparition / activité.",
		{
			"Préparer zones sèche / humide.",
			"Fenêtre d'observation.",
			"Noter la zone d'activité.",
			"Sécuriser et assécher si besoin.",
		}
	),
	scenario(
		"Des leurres sonores / vibrations attirent 106 hors d'une zone sensible plus efficacement que le silence.",
		"A/B : silence vs leurre ; mesure du temps hors zone sensible.",
		{
			"Run silence ; temps hors zone.",
			"Run leurre ; temps hors zone.",
			"Comparer.",
			"Couper le leurre ; reconfiner.",
		}
	),
	scenario(
		"Le temps de réapparition après retrait apparent est mesurable et variable selon le cycle.",
		"Chrono disparition → réapparition sur trois cycles ; caméras multi-angles.",
		{
			"Cycle 1 ; chrono.",
			"Cycles 2 et 3.",
			"Comparer les délais.",
			"Ne pas entrer dans une zone non balayée IR/visuel.",
		}
	),
	scenario(
		"Une Classe-D touchée disparaît / est entraînée (pocket) — test uniquement en dernier recours sécurisé.",
		"Protocole sécurité lourd ; contact non recherché : documenter si incident ; sinon run sans Classe-D au contact.",
		{
			"Préférer run sans contact.",
			"Si incident : chrono et zone d'apparition.",
			"Procédure de récupération site.",
			"Debrief immédiat.",
		}
	),
	scenario(
		"La corrosion d'un coupon est plus forte à 1 m qu'à 3 m pour une même durée.",
		"Deux coupons simultanés 1 m / 3 m ; pesée comparative.",
		{
			"Pesées initiales.",
			"Exposition durée fixe.",
			"Pesées finales.",
			"Tracer corrosion vs distance.",
		}
	),
	scenario(
		"106 traverse préférentiellement les surfaces déjà corrodées du montage.",
		"Deux panneaux (neuf vs pré-corrodé) ; noter le chemin d'activité.",
		{
			"Installer les panneaux.",
			"Fenêtre d'observation.",
			"Noter le chemin.",
			"Remplacer les panneaux atteints.",
		}
	),
	scenario(
		"Une flaque d'eau attire 106 plus qu'une zone sèche adjacente.",
		"Zone humide contrôlée vs sèche ; temps passé / apparitions.",
		{
			"Créer la zone humide autorisée.",
			"Observer.",
			"Comparer attractivité.",
			"Assécher en fin.",
		}
	),
	scenario(
		"Le coupon à 1 m perd plus de masse que celui à 5 m sur la même durée.",
		"Trois distances 1 / 3 / 5 m ; pesées.",
		{
			"Pesées initiales.",
			"Exposition.",
			"Pesées finales.",
			"Tracer vs distance.",
		}
	),
	scenario(
		"Des vibrations de sol précèdent parfois une apparition proche (accéléromètre).",
		"Accéléromètre + caméras ; corréler précurseurs vibratoires et apparition.",
		{
			"Baseline vibratoire.",
			"Fenêtre d'attente.",
			"Corréler pics et apparitions.",
			"Alerte précoce si pattern stable.",
		}
	),
	scenario(
		"106 laisse des traces de corrosion en « pas » discontinus plutôt qu'un continuum.",
		"Panneaux témoins au sol ; cartographier empreintes de corrosion.",
		{
			"Disposer panneaux propres.",
			"Fenêtre d'activité.",
			"Cartographier.",
			"Photographier échelle.",
		}
	),
	scenario(
		"Une lampe UV (si autorisée) révèle des résidus non visibles en lumière blanche.",
		"Inspection blanc vs UV post-passage.",
		{
			"Passage / activité.",
			"Inspection lumière blanche.",
			"Inspection UV.",
			"Documenter résidus.",
		}
	),
	scenario(
		"Fermer les drains / grilles réduit les disparitions vers le sous-sol technique.",
		"A/B drains ouverts vs scellés temporaires ; disparitions / réapparitions.",
		{
			"Run drains ouverts (si safe).",
			"Sceller temporairement.",
			"Comparer patterns.",
			"Remettre configuration site.",
		}
	),
	scenario(
		"Un coupon peint résiste mieux qu'un coupon brut sur la même durée.",
		"Coupons brut vs peint ; perte de masse.",
		{
			"Pesées initiales.",
			"Exposition.",
			"Pesées finales.",
			"Comparer.",
		}
	),
	scenario(
		"106 réapparaît plus souvent près des points bas (rigoles) que des points hauts.",
		"Cartographie apparitions vs altitude relative salle.",
		{
			"Mapper altitudes.",
			"Logger apparitions.",
			"Corréler.",
			"Sécuriser points bas.",
		}
	),
	scenario(
		"Un leurre thermique (pack chaud) attire 106 hors d'une zone de passage.",
		"Pack chaud protégé ; temps hors zone de passage.",
		{
			"Baseline sans pack.",
			"Activer pack.",
			"Mesurer temps hors zone.",
			"Retirer pack.",
		}
	),
	scenario(
		"Les bottes corrosives du personnel doivent être inspectées post-run (checklist).",
		"Inspection EPI pieds ; photos si atteinte.",
		{
			"Inspection pré.",
			"Run.",
			"Inspection post.",
			"Remplacer EPI atteints.",
		}
	),
	scenario(
		"Une porte partielle ouverte change les courants et le pattern d'apparition.",
		"A/B porte fermée vs entrouverte ; cartes d'apparition.",
		{
			"Run fermée.",
			"Run entrouverte (safe).",
			"Comparer cartes.",
			"Standardiser état porte.",
		}
	),
	scenario(
		"106 évite la lumière solaire directe simulée (projecteur large) — zone refuge.",
		"Projecteur large ; cartographier refuge vs éclairé.",
		{
			"Activer projecteur.",
			"Observer positions.",
			"Mapper refuge.",
			"Maintenir issues.",
		}
	),
	scenario(
		"Un tapis de coupons en damier révèle un gradient de corrosion.",
		"Damier 1 m ; pesées / photos par case.",
		{
			"Disposer damier.",
			"Exposition.",
			"Mesurer cases.",
			"Tracer gradient.",
		}
	),
	scenario(
		"Radio perd des paquets quand 106 est proche de l'antenne de test.",
		"Antenne témoin ; PER vs distance 106 (IR/visuel).",
		{
			"Baseline PER.",
			"Corréler présence 106.",
			"Noter.",
			"Ne pas perdre contact sécu.",
		}
	),
	scenario(
		"Fin de run : sceller drains + inspection lampes UV + comptage personnel.",
		"Checklist triple ; signatures.",
		{
			"Sceller drains.",
			"UV inspection.",
			"Appel personnel.",
			"Clear.",
		}
	),
	scenario(
		"106 suit un rail d'eau mince (gouttière) comme chemin préférentiel.",
		"Gouttière contrôlée ; pathing corrosion/apparition.",
		{
			"Installer gouttière.",
			"Observer pathing.",
			"Comparer sans eau.",
			"Assécher.",
		}
	),
	scenario(
		"Chaux / poudre révèle empreintes de passage mieux que photo seule.",
		"Poudre SOP ; photo empreintes.",
		{
			"Disposer poudre zones.",
			"Post-activité.",
			"Photo.",
			"Nettoyer SOP.",
		}
	),
	scenario(
		"Porte coupe-feu fermée change les courants et réapparitions (cartographier).",
		"A/B porte ouverte/fermée ; cartes.",
		{
			"Run ouverte.",
			"Run fermée.",
			"Comparer cartes.",
			"Standardiser.",
		}
	),
	scenario(
		"Ops en binôme chacun un secteur IR/visuel (pas de trou de couverture).",
		"Secteurs assignés ; pertes de track.",
		{
			"Assigner secteurs.",
			"Run.",
			"Mesurer pertes.",
			"Ajuster sectors.",
		}
	),
})

SCP["131"] = scpBank("SCP-131", {
	scenario(
		"131 suivra préférentiellement la Classe-D la plus rapide sur un parcours, sans effet hostile.",
		"Parcours libre en salle sûre ; chrono de suivi et distance moyenne à chaque Classe-D.",
		{
			"Brief deux Classes-D (vitesses différentes).",
			"Lâcher 131 ; 5 à 8 minutes.",
			"Noter qui est suivi et combien de temps.",
			"Récupérer 131 ; échelle de stress.",
		}
	),
	scenario(
		"131 réduit le stress observé des Classes-D (échelle) après une session de suivi.",
		"Échelles avant / après ; session de jeu / suivi chronométrée.",
		{
			"Échelle pré.",
			"Session contact / suivi.",
			"Échelle post.",
			"Comparer.",
		}
	),
	scenario(
		"En l'absence de mouvement, 131 reste proche de la dernière Classe-D active.",
		"Une Classe-D s'arrête après course ; mesurer la distance de stationnement de 131.",
		{
			"Course puis arrêt net.",
			"Mesurer distance 131 ↔ Classe-D arrêtée.",
			"Attendre 2 min ; remarquer.",
			"Récupérer.",
		}
	),
	scenario(
		"Deux 131 (si disponibles) se répartissent ou se concentrent sur la même cible — documenter le pattern.",
		"Parcours avec deux unités ; cartographier les choix de cible.",
		{
			"Lâcher les deux unités.",
			"Observer 6 min.",
			"Noter répartition / concentration.",
			"Récupération ordonnée.",
		}
	),
	scenario(
		"131 ignore un objet inerte mobile (ballon) au profit d'une Classe-D.",
		"Ballon lancé vs Classe-D marchant ; noter la cible de suivi.",
		{
			"Lancer le ballon.",
			"Faire marcher la Classe-D.",
			"Noter la cible suivie.",
			"Récupérer 131.",
		}
	),
	scenario(
		"Aucun effet hostile n'est observé sur une session de 10 minutes en salle sûre.",
		"Checklist d'incidents (morsure, charge, stress extrême) ; session chronométrée.",
		{
			"Brief et checklist.",
			"Session 10 min.",
			"Cocher incidents (attendu : zéro).",
			"Clôturer.",
		}
	),
	scenario(
		"131 abandonne une Classe-D immobile pour suivre une nouvelle Classe-D qui court.",
		"Relais de mouvement entre deux Classes-D ; noter le switch de cible.",
		{
			"Classe-D A court puis s'arrête.",
			"Classe-D B se met à courir.",
			"Noter le switch.",
			"Récupérer 131.",
		}
	),
	scenario(
		"La distance moyenne de suivi diminue si la Classe-D ralentit progressivement.",
		"Protocole de ralentissement par paliers ; distance moyenne à chaque palier.",
		{
			"Vitesse haute ; distance.",
			"Ralentir ; distance.",
			"Marche lente ; distance.",
			"Récupérer.",
		}
	),
	scenario(
		"131 n'entre pas dans une zone marquée « interdite » si un obstacle bas est présent.",
		"Obstacle bas vs ouvert ; tester le franchissement.",
		{
			"Zone ouverte ; observer.",
			"Placer obstacle bas.",
			"Retester.",
			"Noter le comportement de contournement.",
		}
	),
	scenario(
		"Après séparation, 131 tente de retrouver la dernière Classe-D via la dernière position connue.",
		"Classe-D sort derrière panneau ; observer le pattern de recherche de 131.",
		{
			"Suivi initial.",
			"Dissimulation Classe-D.",
			"Observer la recherche.",
			"Réunir et récupérer.",
		}
	),
	scenario(
		"131 peut être guidé faiblement avec une lumière / laser bas (attraction visuelle).",
		"Laser bas autorisé ; tester déviation de trajectoire de suivi.",
		{
			"Suivi Classe-D baseline.",
			"Introduire laser bas.",
			"Noter déviation.",
			"Récupérer.",
		}
	),
	scenario(
		"Deux Classes-D à vitesse égale : 131 alterne ou choisit de façon stable — documenter.",
		"Vitesses égalisées ; cartographier choix sur 6 min.",
		{
			"Calibrer vitesses.",
			"Observer 6 min.",
			"Noter alternance / choix stable.",
			"Récupérer.",
		}
	),
	scenario(
		"131 réduit les conflits entre deux Classes-D stressées (médiation comportementale).",
		"Micro-conflit scripté ; avec / sans 999-like présence 131 ; score conflit.",
		{
			"Micro-conflit sans 131.",
			"Avec 131.",
			"Comparer scores.",
			"Désamorcer si besoin.",
		}
	),
	scenario(
		"Après récupération en box, 131 reste calme (pas de stress de capture mesurable).",
		"Échelle agitation pré/post capture douce.",
		{
			"Échelle pré.",
			"Capture douce.",
			"Échelle post.",
			"Noter.",
		}
	),
	scenario(
		"131 peut être rappelé faiblement par la voix de la Classe-D préférée.",
		"Appels vocaux A vs B ; latence de retour.",
		{
			"Séparer 131.",
			"Appel A ; latence.",
			"Appel B ; latence.",
			"Récupérer.",
		}
	),
	scenario(
		"Un obstacle transparent (plexiglas) ne bloque pas le suivi visuel mais change la trajectoire.",
		"Parcours avec plexiglas ; comparer trajectoire.",
		{
			"Parcours libre.",
			"Parcours + plexiglas.",
			"Comparer.",
			"Récupérer.",
		}
	),
	scenario(
		"131 s'endort / se pose plus souvent après 8 minutes d'activité intense.",
		"Coder phases actives vs repos sur session 12 min.",
		{
			"Session 12 min.",
			"Coder phases.",
			"Noter bascule repos.",
			"Adapter durée.",
		}
	),
	scenario(
		"Interdiction de nourriture en salle : 131 se focalise sinon sur les déchets.",
		"Checklist no-food ; drill.",
		{
			"Inspecter nourriture.",
			"Retirer.",
			"Valider.",
			"Lancer session.",
		}
	),
	scenario(
		"131 suit une balle lente un court instant puis revient à la Classe-D.",
		"Lancer balle ; chrono distraction puis retour.",
		{
			"Suivi D.",
			"Lancer balle.",
			"Chrono retour.",
			"Récupérer.",
		}
	),
	scenario(
		"Un tunnel opaque : 131 attend la sortie plutôt que de forcer (généralement).",
		"D entre dans tunnel ; observer stratégie 131.",
		{
			"D au tunnel.",
			"Observer 131.",
			"Noter attente / contournement.",
			"Réunir.",
		}
	),
	scenario(
		"Pesée avant/après session : 131 ne change pas de masse (contrôle).",
		"Pesée box ; contrôle métrologique.",
		{
			"Peser pré.",
			"Session.",
			"Peser post.",
			"Noter stabilité.",
		}
	),
	scenario(
		"Interdiction flash photo direct (sursaut) — lumière continue seulement.",
		"Brief anti-flash ; drill.",
		{
			"Brief.",
			"Contrôler appareils.",
			"Session lumière continue.",
			"Tracer.",
		}
	),
	scenario(
		"131 peut être « garé » sur un plot marqué par conditionnement léger.",
		"Renforcement positif autorisé ; latence parking.",
		{
			"Entraîner plot.",
			"Tester latence.",
			"Mesurer stabilité.",
			"Récupérer.",
		}
	),
	scenario(
		"Harnais souple de guidage : 131 accepte-t-il sans stress ?",
		"Échelles stress + acceptance harnais.",
		{
			"Présenter harnais.",
			"Échelles.",
			"Guidage court.",
			"Retirer.",
		}
	),
	scenario(
		"Deux plots alimentaires (si SOP) : choix spatial stable ?",
		"A/B plots ; préférences répétées.",
		{
			"Placer plots.",
			"Essais répétés.",
			"Noter choix.",
			"Clean.",
		}
	),
	scenario(
		"Interdiction vagabondage hors polygone : rappel doux vs capture.",
		"Comparer méthodes de rappel ; stress.",
		{
			"Sortie polygone.",
			"Rappel doux.",
			"Si fail capture soft.",
			"Mesurer stress.",
		}
	),
})

SCP["149"] = scpBank("SCP-149", {
	scenario(
		"Après stimulation, la densité d'essaim observable augmente avec la durée d'exposition.",
		"Comptage / photo à intervalles fixes ; Classe-D derrière grillage pour exposition courte.",
		{
			"Photo / comptage baseline.",
			"Stimulation + exposition chronométrée.",
			"Comptages à T+1 / T+3 / T+5.",
			"Fin ; confinement essaim ; journal phobie.",
		}
	),
	scenario(
		"Les Classes-D développent une phobie mesurée (échelle) corrélée à la densité d'essaim vue.",
		"Échelles de phobie avant / après ; corrélation avec comptages photo.",
		{
			"Échelle pré.",
			"Exposition visuelle contrôlée.",
			"Échelle post + comptage max.",
			"Comparer.",
		}
	),
	scenario(
		"Sans stimulation, la densité reste stable sur une fenêtre de contrôle.",
		"Observation 5 min sans stimulus ; confirmer stabilité ; puis stimulus de validation.",
		{
			"Comptage toutes les minutes sans stimulus.",
			"Noter la stabilité.",
			"Stimulus de validation.",
			"Mesurer la hausse.",
		}
	),
	scenario(
		"Un grillage opaque réduit la phobie déclarée vs grillage transparent à densité d'essaim égale.",
		"A/B opaque / transparent ; même stimulation ; échelles.",
		{
			"Run transparent ; échelle.",
			"Run opaque ; échelle.",
			"Comparer.",
			"Contrôler que la densité côté essaim est équivalente.",
		}
	),
	scenario(
		"L'essaim se concentre du côté de la salle où se trouve la Classe-D.",
		"Classe-D déplacée gauche/droite ; cartographie de densité par demi-salle.",
		{
			"Classe-D à gauche ; cartographier.",
			"Déplacer à droite ; cartographier.",
			"Comparer.",
			"Extraire.",
		}
	),
	scenario(
		"Après fin d'exposition, la densité redescend avec un délai mesurable.",
		"Stop stimulation ; comptages toutes les minutes jusqu'au retour proche baseline.",
		{
			"Atteindre un pic d'essaim.",
			"Couper le stimulus.",
			"Comptages de descente.",
			"Noter le temps de demi-retour.",
		}
	),
	scenario(
		"Une lumière UV (si autorisée) modifie la densité d'essaim observée vs lumière blanche.",
		"A/B blanc vs UV autorisé ; comptages à T fixe.",
		{
			"Run blanc.",
			"Run UV.",
			"Comparer.",
			"EPI yeux / peau.",
		}
	),
	scenario(
		"L'essaim se dissipe plus vite si la ventilation locale est augmentée après le pic.",
		"Pic d'essaim ; HVAC nominal vs boost ; courbe de descente.",
		{
			"Atteindre le pic.",
			"Boost ventilation.",
			"Comptages de descente.",
			"Comparer à une descente archive nominale.",
		}
	),
	scenario(
		"Une Classe-D immobile attire moins l'essaim qu'une Classe-D qui s'agite derrière le grillage.",
		"A/B immobile vs agitation ; densité côté grillage.",
		{
			"Run immobile.",
			"Run agitation.",
			"Comparer densités.",
			"Extraire.",
		}
	),
	scenario(
		"Le port d'une combinaison intégrale réduit les plaintes cutanées post-exposition.",
		"A/B EPI léger vs intégral ; plaintes à T+10.",
		{
			"Run EPI léger.",
			"Run intégral.",
			"Comparer plaintes.",
			"Décontamination.",
		}
	),
	scenario(
		"Un attractant olfactif (si autorisé) concentre l'essaim dans un quadrant mesurable.",
		"Quadrants ; attractant localisé ; densités relatives.",
		{
			"Mapper quadrants.",
			"Placer attractant.",
			"Comptages par quadrant.",
			"Retirer attractant.",
		}
	),
	scenario(
		"L'essaim évite une bande chauffante au sol (barrière thermique douce).",
		"Bande chauffante autorisée ; densité de part et d'autre.",
		{
			"Activer bande.",
			"Stimulation essaim.",
			"Comparer densités.",
			"Éteindre.",
		}
	),
	scenario(
		"Les photos macro montrent une taille / morphologie d'individus stable entre runs.",
		"Échantillonnage photo macro ; mesures relatives.",
		{
			"Macro run 1.",
			"Macro run 2.",
			"Comparer tailles relatives.",
			"Archiver.",
		}
	),
	scenario(
		"Fin de session : protocole d'aspiration / confinement chronométré (efficacité).",
		"Deux méthodes de confinement ; temps jusqu'à densité résiduelle < seuil.",
		{
			"Méthode A ; chrono.",
			"Méthode B ; chrono.",
			"Comparer efficacité.",
			"Valider zone claire.",
		}
	),
	scenario(
		"Un compteur laser / barrière compte les passages d'essaim à un seuil de porte.",
		"Barrière compteuse ; taux / min pendant stimulation.",
		{
			"Installer compteur.",
			"Baseline.",
			"Stimulation ; taux.",
			"Stop et confinement.",
		}
	),
	scenario(
		"L'essaim suit une Classe-D qui fait le tour de la salle derrière grillage.",
		"Parcours circulaire ; densité locale suivant D.",
		{
			"D démarre parcours.",
			"Cartographier densité.",
			"Corréler position D.",
			"Extraire.",
		}
	),
	scenario(
		"Post-run : délai d'attente avant nettoyage pour laisser retomber l'essaim.",
		"SOP délai ; densité vs temps post-stimulus.",
		{
			"Couper stimulus.",
			"Mesurer densité vs temps.",
			"Fixer délai SOP.",
			"Puis nettoyer.",
		}
	),
	scenario(
		"Double grillage réduit les contacts accidentels vs simple grillage.",
		"A/B simple vs double ; incidents de contact.",
		{
			"Run simple (si safe) / archive.",
			"Run double.",
			"Comparer incidents.",
			"Standardiser double.",
		}
	),
	scenario(
		"Un extracteur localisé crée un puits d'essaim mesurable (densité).",
		"Extracteur ON/OFF ; densités locales.",
		{
			"OFF ; densité.",
			"ON ; densité.",
			"Comparer.",
			"Confinement final.",
		}
	),
	scenario(
		"Les Classes-D ferment les yeux : phobie déclarée baisse mais densité essaim inchangée.",
		"A/B yeux ouverts vs fermés ; échelles vs comptages.",
		{
			"Run ouverts.",
			"Run fermés.",
			"Comparer phobie.",
			"Contrôler densités égales.",
		}
	),
	scenario(
		"Essaim résiduel dans les coins après « clear » visuel — inspection obligatoire.",
		"Checklist coins ; photo macro.",
		{
			"Clear visuel central.",
			"Inspecter coins.",
			"Traiter résidus.",
			"Clear final.",
		}
	),
	scenario(
		"Température basse ralentit l'activité d'essaim (si SOP thermique).",
		"A/B T° nominale vs basse autorisée ; activité.",
		{
			"Run nominale.",
			"Run basse.",
			"Comparer activité.",
			"Remettre T°.",
		}
	),
	scenario(
		"Essaim suit une LED chaude plus qu'une LED froide (phototaxie).",
		"A/B LED chaud/froid ; densités.",
		{
			"LED froid ; densité.",
			"LED chaud ; densité.",
			"Comparer.",
			"Éteindre.",
		}
	),
	scenario(
		"Compte d'essaim par IA/vision (si outil) vs comptage manuel : accord.",
		"Double comptage ; kappa/accord.",
		{
			"Stimulation.",
			"Comptage manuel.",
			"Vision outil.",
			"Comparer accord.",
		}
	),
	scenario(
		"D en combinaison blanche vs sombre : attraction différentielle.",
		"A/B couleurs combi ; densités près D.",
		{
			"Run sombre.",
			"Run blanche.",
			"Comparer.",
			"Extraire.",
		}
	),
	scenario(
		"Post-clear : pièges collants témoins 10 min pour résidu (SOP).",
		"Pièges ; comptage résidu.",
		{
			"Clear visuel.",
			"Pièges 10 min.",
			"Compter.",
			"Traiter résidu.",
		}
	),
})

SCP["173"] = scpBank("SCP-173", {
	scenario(
		"173 reste immobile tant qu'une ligne de vue est maintenue ; dès rupture, il se déplace d'une distance chronométrable.",
		"Relais de regard ; rupture contrôlée derrière vitre ; mesure de la distance parcourue.",
		{
			"Établir le relais ; confirmer l'immobilité.",
			"Rupture contrôlée brève.",
			"Rétablir le regard ; mesurer le déplacement.",
			"Comparer un observateur vs relais à deux.",
		}
	),
	scenario(
		"Deux observateurs en relais tiennent plus longtemps qu'un seul avant erreur de clignement / fatigue.",
		"Chrono jusqu'à première erreur de relais signalée ; un vs deux.",
		{
			"Run un observateur.",
			"Run relais à deux.",
			"Comparer temps avant erreur.",
			"Reset cage.",
		}
	),
	scenario(
		"La vitesse de déplacement entre deux observations croît si les ruptures de vue se rapprochent.",
		"Ruptures à intervalles 5 s vs 2 s ; distance parcourue par rupture.",
		{
			"Série intervalles 5 s.",
			"Série intervalles 2 s.",
			"Comparer distance / rupture.",
			"Stop si hors périmètre.",
		}
	),
	scenario(
		"173 ne se déplace pas si la ligne de vue est maintenue par caméra + opérateur (redondance).",
		"Caméra surveillance + regard humain ; tester la panne caméra simulée.",
		{
			"Maintenir regard + caméra 3 min.",
			"Couper la caméra (regard humain reste).",
			"Confirmer immobilité.",
			"Ne jamais couper les deux à la fois.",
		}
	),
	scenario(
		"Un clignement synchronisé de tous les observateurs produit un déplacement maximal sur la fenêtre.",
		"Signal de clignement groupé unique ; mesure du déplacement immédiat.",
		{
			"Aligner les observateurs.",
			"Signal de clignement groupé.",
			"Mesurer le déplacement.",
			"Rétablir le regard immédiatement.",
		}
	),
	scenario(
		"Derrière vitre, une rupture de vue reste plus sûre qu'en salle ouverte pour le même protocole de mesure.",
		"Run vitré vs run salle ouverte (effectifs sécurité renforcés) ; même durée de rupture.",
		{
			"Run vitré ; mesurer.",
			"Évaluer go/no-go salle ouverte.",
			"Si go : run ouverte ; mesurer.",
			"Comparer risque / donnée.",
		}
	),
	scenario(
		"173 se déplace vers la sortie la plus proche après une rupture de vue, pas forcément vers l'observateur.",
		"Rupture contrôlée ; noter la direction du déplacement vs positions observateurs / sortie.",
		{
			"Mapper sortie et observateurs.",
			"Rupture brève.",
			"Mesurer direction.",
			"Rétablir le regard.",
		}
	),
	scenario(
		"Un miroir ne doit pas être utilisé : risque de confusion de ligne de vue — test de validation négative en table seulement.",
		"Brief + checklist « aucun miroir » ; inspection salle avant run.",
		{
			"Inspecter la salle.",
			"Retirer tout miroir / surface critique.",
			"Valider go.",
			"Puis run regard classique.",
		}
	),
	scenario(
		"La distance parcourue par rupture est plus faible si la rupture dure < 0,5 s (obturation rapide).",
		"Obturateur chronométré deux durées ; distance parcourue.",
		{
			"Rupture courte.",
			"Rupture plus longue (toujours brève).",
			"Comparer distances.",
			"Sécurité prioritaire.",
		}
	),
	scenario(
		"Un observateur fatigué augmente le taux d'erreurs de relais après 8 minutes continues.",
		"Relais longue durée ; taux d'erreurs par tranche de 2 min.",
		{
			"Démarrer le relais.",
			"Noter erreurs par tranche.",
			"Remplacer à 8 min.",
			"Comparer frais vs fatigué.",
		}
	),
	scenario(
		"173 s'arrête net dès que le regard est rétabli, même en plein déplacement.",
		"Rupture puis rétablissement pendant mouvement ; latence d'arrêt.",
		{
			"Rupture pour initier mouvement.",
			"Rétablir regard.",
			"Mesurer latence d'arrêt.",
			"Sécuriser.",
		}
	),
	scenario(
		"Un observateur assis fatigue moins qu'un observateur debout sur relais long.",
		"A/B assis vs debout ; temps avant erreur.",
		{
			"Run debout.",
			"Run assis.",
			"Comparer.",
			"Rotation toujours prévue.",
		}
	),
	scenario(
		"Marquages au sol chaque 50 cm permettent de quantifier le déplacement post-rupture.",
		"Grille 50 cm ; compter cases franchies par rupture.",
		{
			"Installer grille.",
			"Rupture standard.",
			"Compter cases.",
			"Répéter pour moyenne.",
		}
	),
	scenario(
		"Caméra grand angle aide le superviseur sans remplacer le regard humain direct.",
		"Rôle superviseur caméra + relais humain ; incidents évités / détectés.",
		{
			"Brief rôles.",
			"Run avec superviseur caméra.",
			"Noter détections.",
			"Rappeler : caméra ≠ regard.",
		}
	),
	scenario(
		"173 se repositionne face à la sortie après plusieurs ruptures (apprentissage spatial apparent).",
		"Plusieurs ruptures ; noter orientation finale vs sortie.",
		{
			"Mapper sortie.",
			"Série de ruptures.",
			"Noter orientations.",
			"Hypothèse apprentissage.",
		}
	),
	scenario(
		"Un signal sonore de relais (bip) réduit les erreurs de transmission entre observateurs.",
		"A/B avec / sans bip de relais ; erreurs.",
		{
			"Run sans bip.",
			"Run avec bip.",
			"Comparer erreurs.",
			"Adopter si mieux.",
		}
	),
	scenario(
		"L'éclairage trop bas augmente les erreurs de relais (seuil minimal lux).",
		"Luxmètre ; erreurs vs lux.",
		{
			"Mesurer lux.",
			"Run à lux bas autorisé.",
			"Run lux nominal.",
			"Fixer seuil lux.",
		}
	),
	scenario(
		"Aucun objet au sol dans le couloir de déplacement prévisible de 173.",
		"Checklist sol clair ; inspection.",
		{
			"Inspecter sol.",
			"Retirer objets.",
			"Valider.",
			"Run rupture mesurée.",
		}
	),
	scenario(
		"173 accélère si les ruptures sont irrégulières vs périodiques (imprévisibilité).",
		"Ruptures périodiques vs aléatoires ; distance / rupture.",
		{
			"Série périodique.",
			"Série aléatoire.",
			"Comparer distances.",
			"Sécurité.",
		}
	),
	scenario(
		"Un panneau « yeux peints » ne maintient PAS 173 (contrôle négatif éducatif).",
		"Démonstration courte contrôlée derrière vitre que les faux yeux échouent.",
		{
			"Brief mythe faux yeux.",
			"Test vitré contrôlé.",
			"Constater échec maintien.",
			"Renforcer procédure vraie.",
		}
	),
	scenario(
		"Hydratation / gouttes oculaires pour observateurs sur runs longs (SOP confort).",
		"Checklist confort oculaire ; réduction erreurs.",
		{
			"Brief gouttes.",
			"Run long.",
			"Mesurer erreurs vs archive.",
			"Adopter SOP.",
		}
	),
	scenario(
		"Signal d'abort immédiat si 173 sort du polygone marqué.",
		"Polygone ; drill abort.",
		{
			"Marquer polygone.",
			"Brief abort.",
			"Drill.",
			"Afficher règle.",
		}
	),
	scenario(
		"173 se cale dans un angle mort caméra après ruptures répétées (apprentissage anti-surveillance).",
		"Cameras ; noter fin de position vs angles morts.",
		{
			"Série ruptures.",
			"Noter positions finales.",
			"Corriger couverture.",
			"Relais humain prioritaire.",
		}
	),
	scenario(
		"Clignotement forcé à 1 Hz vs 0.2 Hz : distance parcourue / rupture.",
		"Obturateur ; deux fréquences.",
		{
			"Série 0.2 Hz.",
			"Série 1 Hz.",
			"Comparer distances.",
			"Sécurité.",
		}
	),
	scenario(
		"Gel oculaire anti-sécheresse réduit erreurs après 10 min (confort).",
		"A/B avec/sans gel ; erreurs.",
		{
			"Run sans.",
			"Run avec gel.",
			"Comparer erreurs.",
			"SOP confort.",
		}
	),
	scenario(
		"Marqueur laser au sol indiquant « ligne de non-approche » post-déplacement.",
		"Recaler ligne après chaque mesure de déplacement.",
		{
			"Mesurer déplacement.",
			"Recaler laser ligne.",
			"Brief équipe.",
			"Continuer.",
		}
	),
})

SCP["181"] = scpBank("SCP-181", {
	scenario(
		"En présence de 181, une série de tirages aléatoires favorise 181 ; la Classe-D adverse voit sa « chance » chuter.",
		"Séries A/B : avec 181 vs sans ; même nombre de tirages.",
		{
			"Run témoin sans 181.",
			"Run avec 181.",
			"Comparer fréquences favorables.",
			"Noter incidents « malchance » hors tirage.",
		}
	),
	scenario(
		"Des incidents mineurs favorables à 181 se produisent hors script pendant la séance.",
		"Checklist d'incidents (objet trouvé, timing, panne évitée) ; session 15 min.",
		{
			"Brief checklist.",
			"Session libre supervisée 15 min.",
			"Cocher incidents favorables.",
			"Comparer à une session archive sans 181.",
		}
	),
	scenario(
		"L'effet sur les dés est plus marqué que sur un générateur électronique (si les deux sont testés).",
		"Batterie dés vs RNG électronique ; même nombre d'essais avec 181 présent.",
		{
			"Série dés.",
			"Série RNG.",
			"Comparer les biais.",
			"Archiver les tirages bruts.",
		}
	),
	scenario(
		"Sans 181 dans la salle, les mêmes tirages retrouvent une distribution proche de l'attendu.",
		"Contrôle post : retirer 181 ; répéter la batterie.",
		{
			"Retirer 181.",
			"Répéter la batterie témoin.",
			"Comparer à la série avec 181.",
			"Valider le retour « normal ».",
		}
	),
	scenario(
		"Plus 181 est proche de la table de tirage, plus le biais mesuré augmente.",
		"Tirages à 5 m / 3 m / 1 m ; même protocole.",
		{
			"Série à 5 m.",
			"Série à 3 m.",
			"Série à 1 m.",
			"Tracer biais vs distance.",
		}
	),
	scenario(
		"Une Classe-D adverse subit plus d'« échecs » chronométrés sur une tâche simple en présence de 181.",
		"Tâche à risque léger (parcours / puzzle timed) ; succès/échec avec / sans 181.",
		{
			"Run sans 181.",
			"Run avec 181.",
			"Comparer taux d'échec.",
			"Stop si blessure.",
		}
	),
	scenario(
		"L'effet de chance disparaît si 181 est dans une salle adjacente (pas en vue / pas à proximité).",
		"A/B même salle vs adjacente ; séries de dés.",
		{
			"Run même salle.",
			"Run adjacente.",
			"Comparer biais.",
			"Confirmer la distance.",
		}
	),
	scenario(
		"181 annonce parfois le résultat avant le tirage avec un taux de succès anormal.",
		"Protocole d'annonce préalable ; comparer succès vs hasard.",
		{
			"Demander une annonce.",
			"Tirer.",
			"Noter succès/échec.",
			"Calculer le taux.",
		}
	),
	scenario(
		"Une Classe-D « porte-bonheur » désignée par 181 réussit mieux une tâche simple.",
		"Désignation par 181 ; tâche timed ; comparer à une Classe-D non désignée.",
		{
			"Laisser 181 désigner.",
			"Tâche pour désignée vs autre.",
			"Comparer succès.",
			"Éviter tâches dangereuses.",
		}
	),
	scenario(
		"Les piles / pièces tombent préférentiellement sur une face en présence de 181.",
		"Série de 50 piles ; face A/B ; avec / sans 181.",
		{
			"Série sans 181.",
			"Série avec 181.",
			"Comparer distributions.",
			"Archiver.",
		}
	),
	scenario(
		"181 perd l'effet si on le place derrière une paroi pleine (ligne de vue / proximité requise).",
		"A/B vue dégagée vs paroi ; séries dés.",
		{
			"Run vue dégagée.",
			"Run paroi.",
			"Comparer biais.",
			"Documenter exigence proximité.",
		}
	),
	scenario(
		"Des piles aimantées (biaisées) + 181 : l'effet se compose-t-il ou sature-t-il ?",
		"Piles biaisées seules vs biaisées + 181 ; distributions.",
		{
			"Série piles biaisées seules.",
			"Série + 181.",
			"Comparer.",
			"Archiver.",
		}
	),
	scenario(
		"181 refuse parfois de participer à un jeu clairement truqué contre lui.",
		"Proposer jeu truqué visible ; observer refus / irritation / compliance.",
		{
			"Expliquer le truquage.",
			"Proposer.",
			"Noter réaction.",
			"Revenir à un jeu fair.",
		}
	),
	scenario(
		"La « malchance » touche aussi le matériel (câble qui se décroche) — checklist incidents.",
		"Checklist matériel 15 min avec 181 ; comparer session contrôle.",
		{
			"Checklist run 181.",
			"Checklist contrôle.",
			"Comparer taux.",
			"Sécuriser le montage.",
		}
	),
	scenario(
		"181 influence un tirage digital affiché sur écran autant qu'un tirage physique (à tester).",
		"RNG écran vs dés ; biais avec 181.",
		{
			"Série RNG écran.",
			"Série dés.",
			"Comparer biais.",
			"Archiver.",
		}
	),
	scenario(
		"Retirer 181 au milieu d'une série fait revenir la distribution vers la normale.",
		"Série longue ; retrait à mi-parcours ; stats avant/après retrait.",
		{
			"Démarrer série avec 181.",
			"Retirer à mi.",
			"Continuer série.",
			"Comparer segments.",
		}
	),
	scenario(
		"181 sourit / réagit quand un résultat lui est favorable (feedback comportemental).",
		"Grille réaction 181 vs résultat tirage.",
		{
			"Série tirages.",
			"Coder réactions.",
			"Corréler au succès.",
			"Noter.",
		}
	),
	scenario(
		"Les opérateurs ne doivent pas parier réellement (règle RP / éthique) — brief obligatoire.",
		"Brief anti-pari ; signature.",
		{
			"Lire règle.",
			"Quiz court.",
			"Signatures.",
			"Ouvrir la série scientifique.",
		}
	),
	scenario(
		"181 influence un choix binaire dit à voix haute (pile/face mental) autant qu'un objet.",
		"Choix mentaux vs pièces ; biais.",
		{
			"Série mentale.",
			"Série pièces.",
			"Comparer biais.",
			"Archiver.",
		}
	),
	scenario(
		"Effet dose-distance : au-delà de 8 m, biais non détectable sur N tirages.",
		"Séries à 2 / 5 / 8 m ; stats.",
		{
			"Série 2 m.",
			"5 m.",
			"8 m.",
			"Tracer dose-distance.",
		}
	),
	scenario(
		"181 évite les jeux où il ne peut pas observer le résultat (dos tourné).",
		"A/B résultat visible vs caché ; compliance / irritation.",
		{
			"Run visible.",
			"Run caché.",
			"Comparer.",
			"Revenir visible.",
		}
	),
	scenario(
		"Journal brut des tirages publié dans la fiche XP (transparence).",
		"Export CSV / table ; attache fiche.",
		{
			"Conduire série.",
			"Exporter brut.",
			"Attacher XP.",
			"Audit.",
		}
	),
	scenario(
		"181 influence un dé à 20 faces autant qu'un pièce (format).",
		"d20 vs pièce ; biais normalisé.",
		{
			"Série pièce.",
			"Série d20.",
			"Normaliser biais.",
			"Comparer.",
		}
	),
	scenario(
		"Ops doivent annoncer « run scientifique » pour éviter magie RP parasite.",
		"Brief cadre scientifique ; compliance langage.",
		{
			"Brief.",
			"Run.",
			"Audit langage magique.",
			"Corriger.",
		}
	),
	scenario(
		"181 hors champ mais audible (interphone) : effet résiduel ?",
		"A/B présence vs interphone seul ; séries.",
		{
			"Run présence.",
			"Run interphone hors champ.",
			"Comparer biais.",
			"Documenter.",
		}
	),
	scenario(
		"Série aveugle : ops ne voient pas résultats avant fin (anti-biais observateur).",
		"Résultats cachés ; reveal final.",
		{
			"Cacher display.",
			"Série.",
			"Reveal.",
			"Analyser.",
		}
	),
})

SCP["202"] = scpBank("SCP-202", {
	scenario(
		"La distance de confort de 202 varie selon la Classe-D qui s'approche ; une invasion d'espace déclenche une réponse agressive.",
		"Approches graduées marquées au sol ; chrono et distance d'arrêt / réaction.",
		{
			"Marquer les distances ; brief Classe-D.",
			"Approche par paliers jusqu'à réaction.",
			"Noter la distance de confort.",
			"Retrait dès geste agressif.",
		}
	),
	scenario(
		"Une approche frontale déclenche plus tôt qu'une approche latérale à distance égale.",
		"A/B frontale vs latérale ; même Classe-D si possible ; chrono / distance.",
		{
			"Run frontale.",
			"Pause.",
			"Run latérale.",
			"Comparer.",
		}
	),
	scenario(
		"Un stimulus social neutre (salutation) réduit la distance de confort vs silence.",
		"Approche avec / sans salutation scriptée ; mesurer le palier de réaction.",
		{
			"Run silence.",
			"Run salutation.",
			"Comparer paliers.",
			"Stop dès agression.",
		}
	),
	scenario(
		"202 tolère plus longtemps une Classe-D immobile qu'une Classe-D qui gesticule.",
		"A/B immobile vs gestuelle à distance fixe ; chrono jusqu'à réaction.",
		{
			"Run immobile.",
			"Run gestuelle.",
			"Comparer.",
			"Retrait.",
		}
	),
	scenario(
		"La distance de confort se réduit au fil des expositions non agressives (habituation partielle).",
		"Trois passes espacées ; noter le palier de réaction.",
		{
			"Passe 1.",
			"Pause hors salle.",
			"Passes 2 et 3 ; comparer.",
			"Ne pas forcer sous le palier sûr.",
		}
	),
	scenario(
		"Interview courte à distance sûre produit des réponses comportementales sans agression si la distance est respectée.",
		"Interview derrière marquage ; grille de réponses ; aucun franchissement.",
		{
			"Fixer la distance d'interview.",
			"Conduire l'interview.",
			"Noter les réponses.",
			"Clôturer sans approche.",
		}
	),
	scenario(
		"Une offrande d'objet neutre posée au sol augmente légèrement la distance de confort.",
		"A/B avec / sans offrande ; palier de réaction.",
		{
			"Run sans offrande.",
			"Run avec offrande au sol.",
			"Comparer paliers.",
			"Ne pas forcer le contact.",
		}
	),
	scenario(
		"202 vocalise davantage à l'approche d'une Classe-D familière (déjà vue) qu'une inconnue.",
		"Classe-D familière vs nouvelle ; compter vocalisations à distance fixe.",
		{
			"Run familière.",
			"Run nouvelle.",
			"Comparer.",
			"Retrait au premier signe agressif.",
		}
	),
	scenario(
		"Un contact oculaire prolongé réduit la distance de confort plus vite qu'une approche tête baissée.",
		"A/B regard vs tête baissée ; paliers.",
		{
			"Run tête baissée.",
			"Run contact oculaire.",
			"Comparer.",
			"Stop dès menace.",
		}
	),
	scenario(
		"Après une agression interrompue, 202 élargit sa zone pendant une période réfractaire.",
		"Mesurer palier sûr avant et 5 min après une agression stoppée.",
		{
			"Mesurer palier initial.",
			"Agression interrompue.",
			"Remesurer à 5 min.",
			"Attendre avant nouveau test.",
		}
	),
	scenario(
		"Offrir de la nourriture à distance n'autorise pas forcément une approche plus proche.",
		"Offrande alimentaire distant ; retester le palier de confort ensuite.",
		{
			"Mesurer palier initial.",
			"Déposer offrande distante.",
			"Retester palier.",
			"Ne pas forcer.",
		}
	),
	scenario(
		"202 marque un territoire (odeurs / frottements) après une intrusion repoussée.",
		"Post-agression interrompue ; inspection marques sur périmètre.",
		{
			"Intrusion contrôlée stoppée.",
			"Inspecter périmètre.",
			"Documenter marques.",
			"Nettoyage selon SOP.",
		}
	),
	scenario(
		"Une approche en groupe (2 D) déclenche plus tôt qu'une approche solo.",
		"A/B solo vs duo à même distance frontale.",
		{
			"Run solo.",
			"Run duo.",
			"Comparer paliers.",
			"Retrait synchronisé.",
		}
	),
	scenario(
		"Le retour au calme après menace est plus long si l'intrus reste visible derrière la ligne.",
		"A/B intrus visible vs hors vue post-menace ; chrono retour calme.",
		{
			"Provoquer menace.",
			"Condition visible ou hors vue.",
			"Chrono retour.",
			"Comparer.",
		}
	),
	scenario(
		"202 tolère mieux une approche avec les mains visibles qu'avec les mains cachées.",
		"A/B mains visibles vs cachées ; palier de réaction.",
		{
			"Run visibles.",
			"Run cachées.",
			"Comparer.",
			"Stop dès menace.",
		}
	),
	scenario(
		"Un bâton / perche d'approche déclenche plus tôt qu'une main nue à distance égale.",
		"Perche vs main ; paliers.",
		{
			"Run main.",
			"Run perche.",
			"Comparer.",
			"Retrait.",
		}
	),
	scenario(
		"202 dépose des marques olfactives aux limites du palier sûr (inspection).",
		"Post-session inspection limites ; swab / photo.",
		{
			"Mesurer paliers.",
			"Fin de run.",
			"Inspecter limites.",
			"Nettoyer SOP.",
		}
	),
	scenario(
		"Calendrier d'expositions : trop fréquentes élargissent la zone (irritabilité).",
		"Comparer palier après 24 h vs après 2 h de repos.",
		{
			"Mesurer après repos court.",
			"Mesurer après repos long.",
			"Comparer.",
			"Planifier espacement.",
		}
	),
	scenario(
		"202 accepte mieux une approche en rampant qu'une approche debout (profil bas).",
		"A/B rampant vs debout ; paliers.",
		{
			"Run debout.",
			"Run rampant.",
			"Comparer.",
			"Stop menace.",
		}
	),
	scenario(
		"Jet d'eau lointain comme signal aversif pour reculer 202 hors zone travaux.",
		"Conditionnement léger ; efficacité de retrait.",
		{
			"202 en zone.",
			"Signal eau distant.",
			"Mesurer retrait.",
			"Ne pas blesser.",
		}
	),
	scenario(
		"Deux jours sans exposition : le palier sûr se resserre (reset partiel).",
		"Mesurer avant pause longue vs après.",
		{
			"Mesure pré-pause.",
			"Pause SOP.",
			"Remesurer.",
			"Documenter reset.",
		}
	),
	scenario(
		"Caméra piéton sur casque D pour revoir les signes pré-agression.",
		"Review vidéo signes ; améliorer grille.",
		{
			"Équiper caméra.",
			"Run approche.",
			"Review.",
			"Mettre à jour grille.",
		}
	),
	scenario(
		"202 marque plus après une approche de nuit (éclairage bas) — inspection.",
		"A/B jour/nuit ; densité marques limites.",
		{
			"Run jour.",
			"Inspecter.",
			"Run nuit safe.",
			"Comparer marques.",
		}
	),
	scenario(
		"Parapluie / objet au-dessus de la tête déclenche plus tôt (menace overhead).",
		"A/B objet overhead vs sans ; paliers.",
		{
			"Run sans.",
			"Run overhead.",
			"Comparer.",
			"Stop menace.",
		}
	),
	scenario(
		"Enregistreur audio sur D capture vocalisations pré-agression.",
		"Audio ; catalogue vocalisations.",
		{
			"Équiper.",
			"Approche.",
			"Extraire audio.",
			"Mettre à jour grille.",
		}
	),
	scenario(
		"Ligne de farine au sol visualise franchissements de palier.",
		"Farine ; ruptures de ligne.",
		{
			"Tracer farine.",
			"Approche.",
			"Noter ruptures.",
			"Nettoyer.",
		}
	),
})


