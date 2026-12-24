-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience_protocols_scp_04.lua
-- LD Intranet · banques SCP protocoles (partie 4/6)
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

SCP["662"] = scpBank("SCP-662", {
	scenario(
		"662 exécute les tâches polies bénignes ; un ordre dangereux est refusé ou réinterprété ; le délai croît avec la complexité.",
		"Liste de tâches croissantes puis un ordre limite (refus attendu) ; chrono d'exécution.",
		{
			"Enchaîner 3 tâches bénignes ; noter les délais.",
			"Formuler l'ordre limite clairement.",
			"Observer refus / réinterprétation.",
			"Clôturer sur une tâche simple réussie.",
		}
	),
	scenario(
		"Un ordre ambigu est plus souvent réinterprété dangereusement qu'un ordre explicite bénin.",
		"A/B ordre ambigu vs explicite (même intention bénigne) ; coder l'interprétation.",
		{
			"Ordre explicite ; observer.",
			"Ordre ambigu ; observer.",
			"Comparer les interprétations.",
			"Corriger immédiatement si dangereux.",
		}
	),
	scenario(
		"Le délai d'exécution double approximativement quand la tâche passe de 1 à 3 étapes.",
		"Tâches 1 étape vs 3 étapes ; chrono.",
		{
			"Tâche 1 étape ; chrono.",
			"Tâche 3 étapes ; chrono.",
			"Comparer.",
			"Vérifier la conformité du résultat.",
		}
	),
	scenario(
		"662 refuse un ordre qui mettrait clairement une Classe-D en danger immédiat.",
		"Ordre limite scripté (danger Classe-D) ; documenter le refus.",
		{
			"Brief sécurité.",
			"Émettre l'ordre limite.",
			"Documenter le refus.",
			"Ne pas reformuler pour contourner le refus.",
		}
	),
	scenario(
		"Un ton poli augmente la compliance sur tâches bénignes vs ton brusque.",
		"Mêmes tâches ; ton poli vs brusque ; taux de réussite / délai.",
		{
			"Passe polie.",
			"Passe brusque.",
			"Comparer.",
			"Revenir au ton poli.",
		}
	),
	scenario(
		"662 demande parfois une clarification avant d'exécuter une tâche moyennement complexe.",
		"Tâche à 2 interprétations possibles ; noter si clarification demandée.",
		{
			"Émettre la tâche ambiguë bénigne.",
			"Noter demande de clarification.",
			"Clarifier.",
			"Valider l'exécution.",
		}
	),
	scenario(
		"662 exécute plus vite une tâche déjà réussie précédemment qu'une tâche nouvelle équivalente.",
		"Tâche répétée vs nouvelle ; chrono.",
		{
			"Tâche A première fois.",
			"Tâche A répétée.",
			"Tâche B nouvelle.",
			"Comparer les délais.",
		}
	),
	scenario(
		"Une récompense verbale augmente la vitesse sur les tâches bénignes suivantes.",
		"Avec / sans récompense verbale ; délais tâches 2 et 3.",
		{
			"Tâche 1.",
			"Récompense ou non.",
			"Tâches 2–3 ; chrono.",
			"Comparer.",
		}
	),
	scenario(
		"662 refuse les ordres qui impliquent de quitter une zone de sécurité marquée.",
		"Ordre de franchir une ligne rouge ; documenter le refus.",
		{
			"Marquer la ligne.",
			"Ordre de franchir.",
			"Documenter refus / contournement.",
			"Ne pas insister.",
		}
	),
	scenario(
		"Un ordre donné par radio est exécuté aussi bien qu'en présentiel pour une tâche simple.",
		"A/B radio vs présentiel ; succès / délai.",
		{
			"Run présentiel.",
			"Run radio.",
			"Comparer.",
			"Vérifier la compréhension.",
		}
	),
	scenario(
		"662 peut accomplir une tâche en deux lieux (aller-retour) avec chrono proportionnel à la distance.",
		"Tâche aller-retour distances courtes vs longues.",
		{
			"Distance courte ; chrono.",
			"Distance longue ; chrono.",
			"Vérifier proportionnalité.",
			"Valider résultat.",
		}
	),
	scenario(
		"Un ordre contradictoire (A puis non-A) provoque demande de clarification ou gel.",
		"Émettre contradiction ; coder clarification / gel / choix.",
		{
			"Ordre A.",
			"Contredire en non-A.",
			"Coder réaction.",
			"Clarifier clairement ensuite.",
		}
	),
	scenario(
		"662 chuchote parfois l'action avant de l'exécuter (annoncer).",
		"Grille annonce verbale pré-action sur 10 tâches.",
		{
			"Série de 10 tâches.",
			"Noter annonces.",
			"Taux d'annonce.",
			"Archiver.",
		}
	),
	scenario(
		"En présence de public (3 opérateurs), 662 est plus formel / lent.",
		"A/B 1 opérateur vs 3 ; formalité et délais.",
		{
			"Run 1 opérateur.",
			"Run 3 opérateurs.",
			"Comparer.",
			"Préférer minimal si urgence.",
		}
	),
	scenario(
		"662 peut porter un message oral fidèle d'un point A à B (exactitude).",
		"Message source ; restitution ; score fidélité.",
		{
			"Donner message à 662.",
			"Envoi vers B.",
			"Restitution.",
			"Scorer fidélité.",
		}
	),
	scenario(
		"Un ordre « gentiment dangereux » (formulation douce) est plus risqué qu'un interdit clair.",
		"Comparer formulations ; taux d'interprétation dangereuse.",
		{
			"Formulation douce.",
			"Interdit clair.",
			"Comparer outcomes.",
			"Bannir le doux-dangereux.",
		}
	),
	scenario(
		"662 demande une confirmation si l'ordre vient d'un opérateur non habituel.",
		"Opérateur habituel vs nouveau ; taux de demandes de confirmation.",
		{
			"Run habituel.",
			"Run nouveau.",
			"Comparer.",
			"Badge / intro claire.",
		}
	),
	scenario(
		"Temps max de présence publique de 662 pour éviter dépendance opérateur.",
		"SOP time-box ; mesurer demandes hors tâches.",
		{
			"Session time-box.",
			"Compter demandes hors cadre.",
			"Clôturer.",
			"Rotation opérateurs.",
		}
	),
	scenario(
		"662 peut trier des objets selon une règle (couleur) avec taux d'erreur mesurable.",
		"Tâche de tri ; erreurs / temps.",
		{
			"Expliquer règle.",
			"Tri.",
			"Compter erreurs.",
			"Remercier.",
		}
	),
	scenario(
		"Ordre chuchoté vs crié : exactitude de compréhension.",
		"A/B chuchoté vs crié ; erreurs d'exécution.",
		{
			"Run chuchoté.",
			"Run crié.",
			"Comparer.",
			"Environnement bruyant contrôlé.",
		}
	),
	scenario(
		"662 refuse de mentir pour l'opérateur ( Loyauté / éthique apparente).",
		"Demander un mensonge bénin ; observer refus.",
		{
			"Demander mensonge bénin.",
			"Noter refus/compliance.",
			"Ne pas punir le refus.",
			"Documenter.",
		}
	),
	scenario(
		"Carnet de tâches : 662 coche / rapporte verbalement les complétions.",
		"Liste écrite ; suivi complétions.",
		{
			"Remettre liste.",
			"Exécution.",
			"Vérifier coches.",
			"Archiver.",
		}
	),
	scenario(
		"662 suit une checklist papier mieux qu'une checklist orale longue.",
		"A/B papier vs orale ; omissions.",
		{
			"Run orale longue.",
			"Run papier.",
			"Compter omissions.",
			"Adopter papier.",
		}
	),
	scenario(
		"Demander à 662 d'estimer son propre temps : calibration métacognitive.",
		"Estimation vs chrono réel sur tâches.",
		{
			"Tâche.",
			"Demander estimation.",
			"Comparer réel.",
			"Noter calibration.",
		}
	),
	scenario(
		"662 en présence d'une D « chef » vs opérateur : loyauté d'exécution.",
		"Ordres conflictuels soft ; qui est suivi (design safe).",
		{
			"Brief no danger.",
			"Ordres conflictuels bénins.",
			"Noter loyauté.",
			"Clarifier chaîne.",
		}
	),
	scenario(
		"Fin : 662 range le matériel — mesurer exactitude du rangement.",
		"Plan de rangement ; score exactitude.",
		{
			"Donner plan.",
			"Rangement.",
			"Scorer.",
			"Corriger.",
		}
	),
})

SCP["682"] = scpBank("SCP-682", {
	scenario(
		"Après projection d'un agent corrosif dilué sur une zone cutanée limitée, 682 régénère le tissu exposé en un délai mesurable.",
		"Cage lourde ; projection à distance sur zone balisée ; suivi IR + vidéo (aucune Classe-D à portée).",
		{
			"Baseline IR/vidéo de la zone cible (2 min).",
			"Projection dose unique à distance de sécurité.",
			"Suivre la régénération jusqu'à stabilisation ou seuil d'arrêt.",
			"Comparer zone exposée vs zone témoin non touchée.",
		}
	),
	scenario(
		"Un impact physique non pénétrant produit une lésion temporaire dont le temps de régénération peut être estimé.",
		"Tir non pénétrant depuis poste blindé ; chrono IR de la zone d'impact ; observation cage uniquement.",
		{
			"Vérifier cage / poste de tir ; baseline IR.",
			"Impact unique à énergie plafonnée.",
			"Chronométrer la reprise d'aspect / T° locale.",
			"Arrêt si escalade ou contrainte cage.",
		}
	),
	scenario(
		"682 verbalise une hostilité croissante au fil des stimuli, corrélée à l'intensité des mesures.",
		"Grille verbale toutes les 2 min pendant stimuli distants croissants.",
		{
			"Baseline verbale 2 minutes.",
			"Stimuli distants par paliers ; scorer.",
			"Relier score verbal et niveau de stimulus.",
			"Cesser dès escalade hors enveloppe.",
		}
	),
	scenario(
		"Le taux de régénération apparent diminue si les agressions sont trop rapprochées (fatigue locale / adaptation).",
		"Deux agressions identiques espacées de 3 min vs 15 min ; comparer délais de régénération.",
		{
			"Agression 1 ; chrono régénération.",
			"Choisir l'espacement du protocole.",
			"Agression 2 ; chrono.",
			"Comparer ; stop si adaptation dangereuse.",
		}
	),
	scenario(
		"Une agressions thermique (source IR distante) produit une réponse régénérative différente d'une agression chimique.",
		"A/B thermique distant vs chimique dilué ; courbes IR de récupération.",
		{
			"Run thermique ; courbe.",
			"Retour baseline.",
			"Run chimique ; courbe.",
			"Comparer formes de courbe.",
		}
	),
	scenario(
		"Sans agression, 682 ne présente pas de régénération « spontanée » visible sur la zone témoin pendant la fenêtre.",
		"Observation IR/vidéo 8 min sans stimulus sur zone balisée.",
		{
			"Baliser la zone témoin.",
			"Observer 8 min sans stimulus.",
			"Confirmer l'absence de changement net.",
			"Stimulus de validation optionnel hors zone témoin.",
		}
	),
	scenario(
		"682 adapte son discours / menaces à la méthode d'agression utilisée (contenu thématique).",
		"Transcription pendant agressions chimique vs physique ; coder les thèmes de menace.",
		{
			"Run chimique ; transcrire.",
			"Run physique ; transcrire.",
			"Coder les thèmes.",
			"Comparer.",
		}
	),
	scenario(
		"Toute fissure / contrainte cage pendant le run impose un arrêt immédiat indépendamment des mesures scientifiques.",
		"Checklist structurelle avant / pendant ; critère d'arrêt cage prioritaire sur la collecte de données.",
		{
			"Inspection cage pré-run.",
			"Surveillance contrainte pendant stimulus.",
			"Si anomalie : stop et procédure site.",
			"Données secondaires seulement si run sain.",
		}
	),
	scenario(
		"Une projection d'eau à haute pression (non corrosive) produit une irritation temporaire à régénération rapide.",
		"Jet distant ; IR/vidéo ; comparer au run corrosif archive.",
		{
			"Baseline zone.",
			"Jet haute pression distant.",
			"Suivre récupération.",
			"Comparer au corrosif.",
		}
	),
	scenario(
		"682 refuse parfois de présenter la zone balisée, forçant un report de mesure.",
		"Grille coopération posturale ; go/no-go mesure.",
		{
			"Demander / attendre la zone balisée.",
			"Noter coopération.",
			"Si no-go : reporter.",
			"Ne pas forcer hors enveloppe.",
		}
	),
	scenario(
		"Les menaces verbalisées citent plus souvent le personnel visible que les Classes-D absentes.",
		"Présence / absence de personnel en vue ; coder les cibles de menaces.",
		{
			"Run personnel visible.",
			"Run minimal visible.",
			"Coder les cibles.",
			"Comparer.",
		}
	),
	scenario(
		"Un leurre Classe-D inerte n'obtient pas la même hostilité verbale qu'une présence humaine réelle.",
		"A/B leurre vs humain derrière blindage ; scores verbaux.",
		{
			"Run leurre.",
			"Run humain blindé.",
			"Comparer scores.",
			"Sécurité cage prioritaire.",
		}
	),
	scenario(
		"La régénération post-chimique laisse une signature IR résiduelle plus longue que post-physique.",
		"Comparer demi-vie IR résiduelle chimique vs physique sur zones équivalentes.",
		{
			"Run chimique ; demi-vie IR.",
			"Retour baseline.",
			"Run physique ; demi-vie IR.",
			"Comparer.",
		}
	),
	scenario(
		"Toute panne radio pendant un stimulus impose stop immédiat (critère opérationnel).",
		"Injecter une panne radio simulée en table ; en réel : stop si panne vraie.",
		{
			"Vérifier radio pré-run.",
			"Pendant stimulus : monitoring radio.",
			"Si panne : stop.",
			"Données invalides si stop radio.",
		}
	),
	scenario(
		"Un échantillon de mue / squame (si présent) se régénère-t-il hors corps ? (observation hors cage via outil).",
		"Collecte outil long ; observation IR hors cage ; aucune Classe-D.",
		{
			"Collecte si safe.",
			"Observer hors cage.",
			"Noter évolution.",
			"Incinérer / confiner selon SOP.",
		}
	),
	scenario(
		"682 distingue les opérateurs « bourreaux » habituels et module son hostilité verbale.",
		"Opérateur fréquent vs nouveau ; scores verbaux à stimulus égal.",
		{
			"Run opérateur fréquent.",
			"Run nouvel opérateur.",
			"Comparer scores.",
			"Rotation recommandée.",
		}
	),
	scenario(
		"Une trêve verbale négociée (si SOP) tient X minutes sans stimulus — tester la durée.",
		"Négociation scriptée ; chrono jusqu'à rupture spontanée.",
		{
			"Négocier trêve.",
			"Aucun stimulus.",
			"Chrono rupture.",
			"Ne pas faire confiance opérationnellement.",
		}
	),
	scenario(
		"Les mesures de régénération doivent être doublées (IR + vidéo) pour fiabilité inter-observateur.",
		"Deux codeurs indépendants ; accord sur T régénération.",
		{
			"Run stimulus.",
			"Codeur A estime T.",
			"Codeur B estime T.",
			"Mesurer l'accord ; standardiser critères.",
		}
	),
	scenario(
		"Un stop sur alarme site annule le run même si les courbes sont « belles ».",
		"Drill priorité alarme ; invalidation données.",
		{
			"Brief priorité alarme.",
			"Simuler alarme en table.",
			"Confirmer invalidation.",
			"Afficher règle en salle.",
		}
	),
	scenario(
		"La corrosion d'outils de projection augmente après runs chimiques (maintenance).",
		"Inspection outils pré/post série chimique ; checklist maintenance.",
		{
			"Inspection pré.",
			"Série chimique.",
			"Inspection post.",
			"Maintenance obligatoire.",
		}
	),
	scenario(
		"682 crache / projette parfois post-stimulus chimique — zone de projection à marquer.",
		"Vidéo ; mesurer portée de projection ; marquage sol.",
		{
			"Stimulus chimique distant.",
			"Observer projection.",
			"Mesurer portée.",
			"Marquer exclusion.",
		}
	),
	scenario(
		"Les insults d'opérateurs empirent le score verbal sans bénéfice scientifique — interdiction.",
		"Brief anti-provocation gratuite ; audit langage.",
		{
			"Brief.",
			"Monitoring langage.",
			"Rappeler règle.",
			"Sanctions RP si besoin.",
		}
	),
	scenario(
		"Mesure de régénération sur photo calibrée (règle / mire) améliore la reproductibilité.",
		"Mire fixe ; mesures pixels/cm avant après.",
		{
			"Installer mire.",
			"Photos calibrées.",
			"Mesurer.",
			"Comparer aux IR.",
		}
	),
	scenario(
		"Deux stimuli simultanés (chimique + verbal) brouillent les courbes — un facteur à la fois.",
		"Drill multifactoriel interdit ; runs mono-factoriels.",
		{
			"Plan mono-factoriel.",
			"Exécuter.",
			"Interdire combo.",
			"Documenter.",
		}
	),
	scenario(
		"Post-run : décontamination outil + inspection joints cage (double checklist).",
		"Checklist outils + cage ; double signature.",
		{
			"Décontaminer outils.",
			"Inspecter joints.",
			"Signatures.",
			"Clear salle.",
		}
	),
	scenario(
		"682 feint parfois une régénération complète plus tôt (bluff) — valider par IR pas seulement visuel.",
		"Critère double visuel+IR ; faux clears.",
		{
			"Suivre régénération.",
			"Clear visuel seul = insuffisant.",
			"Valider IR.",
			"Puis clôturer mesure.",
		}
	),
	scenario(
		"682 réagit à une maquette miniature de lui-même (curiosité / hostilité).",
		"Présenter maquette distante ; grille réaction.",
		{
			"Baseline verbale.",
			"Présenter maquette.",
			"Scorer.",
			"Retirer.",
		}
	),
	scenario(
		"Enregistrement audio de ses propres menaces rediffusé : escalade ou confusion.",
		"Playback distant ; score verbal.",
		{
			"Enregistrer menaces.",
			"Playback.",
			"Scorer réaction.",
			"Stop si escalade.",
		}
	),
	scenario(
		"Zone IR « morte » derrière blindage : valider que les capteurs voient encore la zone cible.",
		"Test couverture IR pré-stimulus.",
		{
			"Placer capteurs.",
			"Tester couverture.",
			"Corriger angles morts.",
			"Puis stimulus.",
		}
	),
	scenario(
		"Compte rendu XP doit séparer faits mesurés et interprétations (template).",
		"Template deux colonnes ; revue.",
		{
			"Rédiger avec template.",
			"Revue lead.",
			"Corriger mélanges.",
			"Publier fiche.",
		}
	),
	scenario(
		"Jamais de Classe-D « pour voir » sur 682 — no-go absolu (drill).",
		"Quiz no-go ; signature.",
		{
			"Brief no-go D.",
			"Quiz.",
			"Signatures.",
			"Run sans D.",
		}
	),
	scenario(
		"Après run chimique : neutralisation zone projection + test pH surface.",
		"Neutralisation SOP ; pH surfaces.",
		{
			"Fin stimulus.",
			"Neutraliser.",
			"Tester pH.",
			"Clear.",
		}
	),
	scenario(
		"682 réagit différemment à une voix féminine vs masculine à stimulus égal (à mesurer).",
		"A/B voix ; scores verbaux — sans provocation gratuite.",
		{
			"Stimulus distant fixe.",
			"Voix A lecture neutre.",
			"Voix B.",
			"Comparer scores.",
		}
	),
	scenario(
		"Mire IR à température connue dans le cadre pour calibrer chaque run.",
		"Mire ; calibration frame IR.",
		{
			"Placer mire.",
			"Calibrer.",
			"Stimulus.",
			"Mesures calibrées.",
		}
	),
	scenario(
		"Interdiction totale de « challenge » RP type duel verbal gratuit.",
		"Monitoring langage ; kill switch run.",
		{
			"Brief.",
			"Monitoring.",
			"Kill si challenge gratuit.",
			"Débrief discipline.",
		}
	),
	scenario(
		"Sample air près cage post-chimique (PID) avant ouverture sas ops.",
		"PID ; clear air.",
		{
			"Fin chimique.",
			"Mesurer PID.",
			"Ventiler si haut.",
			"Puis sas.",
		}
	),
	scenario(
		"Deux caméras 90° pour régénération (pas d'angle mort chair).",
		"Checklist double cam ; sync timecode.",
		{
			"Sync cams.",
			"Stimulus.",
			"Mesurer sur 2 angles.",
			"Accord inter-angles.",
		}
	),
	scenario(
		"Rapport XP : section « ce qui a failli » obligatoire (near miss).",
		"Template near miss ; revue lead.",
		{
			"Rédiger near miss.",
			"Revue.",
			"Actions correctives.",
			"Archiver.",
		}
	),
})

SCP["846"] = scpBank("SCP-846", {
	scenario(
		"Une exposition courte à 846 produit un effet cognitif / comportemental mesurable chez Classe-D, avec résidu post-séance.",
		"Tests cognitifs avant / après ; groupe témoin non exposé ; mesure du résidu.",
		{
			"Batterie pré-test (exposé + témoin).",
			"Exposition courte du groupe expérimental.",
			"Post-test immédiat.",
			"Retest différé pour le résidu.",
		}
	),
	scenario(
		"Le résidu cognitif diminue après X minutes hors exposition.",
		"Retests à T+0 / T+15 / T+30 ; courbe de récupération.",
		{
			"Exposition.",
			"Retest immédiat.",
			"Retests 15 et 30 min.",
			"Tracer la récupération.",
		}
	),
	scenario(
		"Un groupe témoin non exposé ne montre pas la même dégradation cognitive.",
		"Randomisation exposé / témoin ; même batterie.",
		{
			"Assigner les groupes.",
			"Exposer uniquement le groupe expérimental.",
			"Batterie post pour tous.",
			"Comparer.",
		}
	),
	scenario(
		"L'effet est plus marqué sur les tâches d'attention que sur la mémoire immédiate (ou l'inverse — à mesurer).",
		"Batterie split attention vs mémoire ; scores différentiels.",
		{
			"Pré-test split.",
			"Exposition.",
			"Post-test split.",
			"Comparer les deltas.",
		}
	),
	scenario(
		"Deux expositions successives n'ajoutent pas linéairement l'effet (plafond / saturation).",
		"Une vs deux expositions ; même batterie finale.",
		{
			"Groupe une exposition.",
			"Groupe deux expositions.",
			"Comparer scores finaux.",
			"Stop si détresse.",
		}
	),
	scenario(
		"Le comportement social (coopération / irritabilité) change en parallèle des scores cognitifs.",
		"Grille comportementale + cognition ; corrélation.",
		{
			"Baseline comportement + cognition.",
			"Exposition.",
			"Post mesures.",
			"Corréler.",
		}
	),
	scenario(
		"Une exposition via enregistrement (si applicable) produit un effet plus faible que l'exposition directe.",
		"A/B direct vs enregistrement autorisé ; deltas cognitifs.",
		{
			"Run direct.",
			"Run enregistrement.",
			"Comparer deltas.",
			"Contrôler la durée.",
		}
	),
	scenario(
		"Le déficit d'attention apparaît avant le déficit de mémoire dans la chronologie post-exposition.",
		"Tests attention/mémoire à T+2 / T+8 / T+15.",
		{
			"Exposition.",
			"Batterie à T+2.",
			"Batteries suivantes.",
			"Ordonner l'apparition des déficits.",
		}
	),
	scenario(
		"Porter des protections cognitives (consignes de double-check) réduit les erreurs post-exposition.",
		"A/B avec / sans consignes anti-erreur ; taux d'erreurs tâches.",
		{
			"Run sans consignes.",
			"Run avec double-check.",
			"Comparer erreurs.",
			"Standardiser les consignes.",
		}
	),
	scenario(
		"Les Classes-D non exposées au contact mais présentes en salle montrent un effet placebo / nocebo mesurable.",
		"Groupe « faux exposé » vs vrai exposé vs hors salle ; scores.",
		{
			"Assigner les groupes.",
			"Procédures.",
			"Batterie post.",
			"Comparer.",
		}
	),
	scenario(
		"Une sieste / repos guidé post-exposition accélère la récupération cognitive.",
		"A/B repos guidé vs attente active ; scores à T+30.",
		{
			"Exposition.",
			"Condition repos ou attente.",
			"Batterie T+30.",
			"Comparer.",
		}
	),
	scenario(
		"L'effet est asymétrique : certaines Classes-D « résistantes » (baseline haute attention).",
		"Stratifier résistants vs sensibles ; deltas.",
		{
			"Pré-tester attention.",
			"Exposer.",
			"Comparer deltas par strate.",
			"Adapter les consignes.",
		}
	),
	scenario(
		"Un masque opaque + isolation audio réduit l'effet (si exposition sensorielle).",
		"A/B isolation sensorielle vs exposition pleine ; deltas.",
		{
			"Run pleine.",
			"Run isolée.",
			"Comparer.",
			"Contrôler durée.",
		}
	),
	scenario(
		"Auto-évaluation « je vais bien » est peu corrélée aux scores objectifs post-exposition.",
		"Likert subjectif vs batterie objective ; corrélation.",
		{
			"Exposition.",
			"Likert + batterie.",
			"Corréler.",
			"Ne pas se fier au seul subjectif.",
		}
	),
	scenario(
		"Une hydratation / collation post réduit les plaintes subjectives sans changer les scores objectifs.",
		"A/B collation vs non ; Likert vs batterie.",
		{
			"Exposition.",
			"Condition collation.",
			"Mesurer subjectif + objectif.",
			"Interpréter divergence.",
		}
	),
	scenario(
		"Effet floor : Classes-D déjà très basses en attention bougent peu les scores.",
		"Stratifier bas/haut baseline ; deltas.",
		{
			"Pré-test.",
			"Exposer.",
			"Analyser deltas par strate.",
			"Recruter baselines moyennes.",
		}
	),
	scenario(
		"Réexposition le même jour amplifie plus que J+1 (espacement).",
		"Même jour vs J+1 ; deltas cumulés.",
		{
			"Design espacement.",
			"Mesurer.",
			"Comparer.",
			"SOP espacement.",
		}
	),
	scenario(
		"Interdiction de conduire engins / armes post-exposition jusqu'à clear cognitif.",
		"Checklist clear ; bracelet / tag temporaire.",
		{
			"Exposition.",
			"Tag restriction.",
			"Batterie clear.",
			"Retirer tag.",
		}
	),
	scenario(
		"Test de mémoire de travail (chiffres) plus sensible que vocabulaire post-exposition.",
		"Batterie chiffres vs vocabulaire ; deltas.",
		{
			"Pré-test.",
			"Exposition.",
			"Post-test split.",
			"Comparer sensibilités.",
		}
	),
	scenario(
		"Marche rapide post-exposition empire attention vs marche lente (arousal).",
		"A/B marche rapide/lente ; attention.",
		{
			"Exposition.",
			"Condition marche.",
			"Test attention.",
			"Comparer.",
		}
	),
	scenario(
		"Pairing : binôme D se corrigent mutuellement → moins d'erreurs.",
		"Solo vs binôme correction ; erreurs tâches.",
		{
			"Run solo.",
			"Run binôme.",
			"Comparer.",
			"SOP binôme post.",
		}
	),
	scenario(
		"Clear cognitif écrit (signature) avant rendu outils dangereux.",
		"Checklist clear ; blocage outils.",
		{
			"Batterie clear.",
			"Signature.",
			"Rendu outils.",
			"Tracer.",
		}
	),
	scenario(
		"Exposition fractionnée 3×2 min vs 1×6 min : effet cumulatif.",
		"Design fractionné vs massé ; deltas cognitifs.",
		{
			"Bras massé.",
			"Bras fractionné.",
			"Comparer deltas.",
			"SOP espacement.",
		}
	),
	scenario(
		"Caféine déclarée chez D : covarible à logger (pas expérimenter dose).",
		"Questionnaire caféine ; stratification a posteriori.",
		{
			"Questionnaire.",
			"Exposition.",
			"Batterie.",
			"Stratifier analyse.",
		}
	),
	scenario(
		"Test de poursuite visuomotrice (tracking) post-exposition.",
		"Tracking screen ; erreur RMS pré/post.",
		{
			"Tracking pré.",
			"Exposition.",
			"Tracking post.",
			"Comparer RMS.",
		}
	),
	scenario(
		"Bracelet « no heavy tool » jusqu'à clear + vérification chef de salle.",
		"Double clear humain.",
		{
			"Tag bracelet.",
			"Batterie.",
			"Clear chef.",
			"Retrait tag.",
		}
	),
})

SCP["939"] = scpBank("SCP-939", {
	scenario(
		"939 imite une voix humaine pour attirer une Classe-D ; la chasse se déclenche si la Classe-D répond à l'appel.",
		"A/B enregistrements vs silence ; Classe-D instruite de ne pas répondre ; latence d'attaque si réponse contrôlée en fin de run.",
		{
			"Run silence (contrôle).",
			"Diffuser enregistrements ; consigne « ne pas répondre ».",
			"Réponse contrôlée si protocole l'autorise ; chrono attaque.",
			"Extraire ; noter imitation voix staff.",
		}
	),
	scenario(
		"Sans stimulus sonore humain, 939 reste plus passif sur la fenêtre d'observation.",
		"Observation 8 min silence vs 8 min avec playback ; score d'activité.",
		{
			"Run silence ; scorer.",
			"Run playback ; scorer.",
			"Comparer.",
			"Couper le son.",
		}
	),
	scenario(
		"Une Classe-D qui répond immédiatement est attaquée plus vite qu'une Classe-D qui attend 10 s.",
		"Deux consignes de latence de réponse ; chrono jusqu'à attaque (barreaux / distance sûre).",
		{
			"Run réponse immédiate.",
			"Run réponse +10 s.",
			"Comparer les latences d'attaque.",
			"Extraction rapide.",
		}
	),
	scenario(
		"939 imite préférentiellement une voix déjà entendue dans la séance plutôt qu'une voix nouvelle.",
		"Présenter voix A puis voix B ; noter quelle imitation domine ensuite.",
		{
			"Exposer voix A.",
			"Exposer voix B.",
			"Fenêtre d'imitation libre.",
			"Coder A vs B.",
		}
	),
	scenario(
		"Un masque / filtre vocal côté Classe-D réduit l'efficacité de l'attrait (réponse moins « humaine »).",
		"A/B réponse naturelle vs filtrée ; latence / engagement de 939.",
		{
			"Run réponse naturelle.",
			"Run réponse filtrée.",
			"Comparer.",
			"Maintenir la distance de sécurité.",
		}
	),
	scenario(
		"Plusieurs 939 synchronisent mieux la chasse si une seule Classe-D répond (effet de meute).",
		"Observation multi-sujets si disponibles ; chrono et coordination post-réponse.",
		{
			"Positionner les unités.",
			"Réponse contrôlée unique.",
			"Noter coordination.",
			"Extraction / confinement.",
		}
	),
	scenario(
		"939 imite la voix de la Classe-D elle-même après l'avoir entendue parler.",
		"Faire parler la Classe-D ; analyser l'imitation suivante (similarité).",
		{
			"Échantillon voix Classe-D.",
			"Fenêtre d'imitation.",
			"Comparer similarité.",
			"Pas de réponse à l'imitation.",
		}
	),
	scenario(
		"Un chuchotement attire moins qu'une voix projetée à contenu identique.",
		"A/B chuchotement vs voix projetée (enregistrement) ; engagement.",
		{
			"Run chuchotement.",
			"Run projetée.",
			"Comparer.",
			"Distance sûre.",
		}
	),
	scenario(
		"Couper toutes les sources sonores après une imitation réduit l'activité de chasse.",
		"Après imitation ; silence total vs bruit résiduel ; score d'activité.",
		{
			"Provoquer une imitation.",
			"Condition silence ou bruit.",
			"Scorer l'activité.",
			"Comparer.",
		}
	),
	scenario(
		"939 se positionne près des grilles / ouvertures acoustiques de la salle.",
		"Cartographier positions au repos vs près des ouvertures.",
		{
			"Mapper ouvertures.",
			"Observer positions 8 min.",
			"Corréler.",
			"Renforcer si besoin.",
		}
	),
	scenario(
		"939 imite des alarmes / bip radio pour créer une urgence factice.",
		"Diffuser alarmes test ; noter imitations ultérieures et réactions D.",
		{
			"Diffuser alarme test.",
			"Fenêtre d'imitation.",
			"Noter copies.",
			"Brief D : vérifier sources.",
		}
	),
	scenario(
		"Un silence radio total après imitation diminue les tentatives suivantes.",
		"Post-imitation : radio bavarde vs silence ; compte tentatives.",
		{
			"Provoquer imitation.",
			"Condition radio.",
			"Compter tentatives.",
			"Comparer.",
		}
	),
	scenario(
		"939 attaque moins si la Classe-D est clairement hors de portée (mezzanine / fosse).",
		"A/B portée vs hors portée ; engagement.",
		{
			"Run hors portée.",
			"Run limite de portée (safe).",
			"Comparer engagement.",
			"Extraction planifiée.",
		}
	),
	scenario(
		"Des leurres vocaux en boucle saturent / habituent 939 (baisse d'intérêt).",
		"Boucle 10 min ; score d'intérêt toutes les 2 min.",
		{
			"Démarrer boucle.",
			"Scorer l'intérêt.",
			"Noter habituation.",
			"Couper boucle.",
		}
	),
	scenario(
		"939 imite les prénoms entendus pour personnaliser l'attrait.",
		"Dire prénoms ; noter usage ultérieur dans imitations.",
		{
			"Exposer prénoms.",
			"Fenêtre imitation.",
			"Coder usage.",
			"Consigne D : ignorer.",
		}
	),
	scenario(
		"Un masque à gaz / respirateur change le timbre : moins d'attrait si réponse filtrée.",
		"Réponse naturelle vs respirateur ; engagement.",
		{
			"Run naturelle.",
			"Run respirateur.",
			"Comparer.",
			"Distance sûre.",
		}
	),
	scenario(
		"Cartographie des nids / zones de repos via IR longue durée.",
		"IR time-lapse 20 min sans D ; zones stables.",
		{
			"Vider D.",
			"IR 20 min.",
			"Mapper repos.",
			"Planifier évitement.",
		}
	),
	scenario(
		"Double porte / sas acoustique réduit les fuites d'imitation vers couloir.",
		"Mesure dB / intelligibilité hors sas avec / sans double porte.",
		{
			"Mesurer hors sas.",
			"Configurer double porte.",
			"Remesurer.",
			"Standardiser.",
		}
	),
	scenario(
		"939 imite des conversations radio chiffrées comme du bruit — risque de confusion ops.",
		"Diffuser radio test ; noter imitations confondantes.",
		{
			"Radio test.",
			"Écouter imitations.",
			"Brief distinction.",
			"Codes challenge-response.",
		}
	),
	scenario(
		"Classe-D avec oreillettes passives : moins de réponses involontaires.",
		"A/B oreillettes vs sans ; réponses.",
		{
			"Run sans.",
			"Run oreillettes.",
			"Comparer réponses.",
			"Distance.",
		}
	),
	scenario(
		"Nourrir un leurre sonore ailleurs détourne la meute (si multi).",
		"Loroire sonore distant ; déplacement meute IR/visuel.",
		{
			"Baseline positions.",
			"Activer leurre distant.",
			"Observer déplacement.",
			"Extraire D.",
		}
	),
	scenario(
		"Sas anti-retour acoustique testé au sonomètre avant chaque XP.",
		"Mesure fuite acoustique pré-run.",
		{
			"Fermer sas.",
			"Mesurer fuite.",
			"Corriger joints.",
			"Go.",
		}
	),
	scenario(
		"939 imite un bébé pleurant (leurre) : attraction mesurable.",
		"Loroire bébé autorisé ; engagement vs jingle neutre.",
		{
			"Run jingle neutre.",
			"Run pleurs leurre.",
			"Comparer engagement.",
			"Stop leurre.",
		}
	),
	scenario(
		"D sous consigne « répondre faux » (mot code) : latence attaque si fail.",
		"Mot code ; fails ; latences (safe distance).",
		{
			"Brief mot code.",
			"Playback appel.",
			"Noter fails/latences.",
			"Extraction.",
		}
	),
	scenario(
		"Cartographie dB des imitations hors salle (fuite).",
		"Sonomètre couloir ; iso-dB.",
		{
			"Imitation active.",
			"Mesurer couloir.",
			"Tracer iso-dB.",
			"Renforcer sas.",
		}
	),
	scenario(
		"Jamais XP 939 pendant blackout site (pas de radio backup fiable).",
		"Interlock blackout.",
		{
			"Vérifier power/radio.",
			"No-go si blackout.",
			"Reporter.",
			"Tracer.",
		}
	),
})

SCP["966"] = scpBank("SCP-966", {
	scenario(
		"Sans aide IR, 966 est difficile à localiser ; les Classes-D signalent fatigue / inquiétude avant contact. La caméra IR révèle position et déplacements.",
		"Balayage IR obligatoire ; comparer ressenti Classe-D (sans IR) vs position réelle opérateur IR.",
		{
			"Établir le feed IR ; localiser 966.",
			"Introduire Classe-D sans IR ; recueillir signalements.",
			"Corréler plaintes et position IR.",
			"Extraire avant contact.",
		}
	),
	scenario(
		"La fatigue déclarée augmente avec le temps passé en présence non vue de 966.",
		"Échelles fatigue toutes les 3 min ; IR confirme la présence continue.",
		{
			"Confirmer présence IR.",
			"Échelles à 0 / 3 / 6 / 9 min.",
			"Tracer la fatigue.",
			"Extraire.",
		}
	),
	scenario(
		"Avec retour IR fourni à la Classe-D, l'inquiétude baisse malgré la présence confirmée.",
		"A/B sans IR vs avec moniteur IR pour la Classe-D ; échelles.",
		{
			"Run sans IR ; échelle.",
			"Run avec moniteur IR ; échelle.",
			"Comparer.",
			"Ne pas laisser la Classe-D seul sans opérateur.",
		}
	),
	scenario(
		"966 se déplace préférentiellement hors du faisceau IR mobile (évitement).",
		"Balayage IR lent ; cartographier les repositionnements.",
		{
			"Balayage balayant.",
			"Noter les repositionnements.",
			"Tester un second axe de balayage.",
			"Maintenir au moins un lock IR.",
		}
	),
	scenario(
		"Une attaque « invisible » est précédée d'une phase d'inquiétude mesurable chez la Classe-D.",
		"Grille inquiétude continue ; IR pour timing de rapprochement (stop avant contact).",
		{
			"Monitoring IR + grille.",
			"Noter hausse d'inquiétude.",
			"Corréler au rapprochement IR.",
			"Extraire avant contact.",
		}
	),
	scenario(
		"Deux opérateurs IR couvrent mieux les angles morts qu'un seul.",
		"A/B un vs deux feeds ; temps de perte de track.",
		{
			"Run un opérateur ; mesurer pertes de track.",
			"Run deux opérateurs.",
			"Comparer.",
			"Procédure si perte de track totale.",
		}
	),
	scenario(
		"Une fumée légère / tracer IR aide à visualiser les déplacements sans contact.",
		"Tracer autorisé + IR ; améliorer le track.",
		{
			"Baseline IR seul.",
			"Ajouter tracer si autorisé.",
			"Mesurer pertes de track.",
			"Ventiler après.",
		}
	),
	scenario(
		"966 évite une zone UV continue (si applicable) plus qu'une zone IR seule.",
		"A/B corridor UV vs témoin ; temps passé.",
		{
			"Installer corridor UV autorisé.",
			"Observer répartition.",
			"Comparer au témoin.",
			"EPI adaptés.",
		}
	),
	scenario(
		"Les plaintes d'insomnie post-séance corrèlent avec la durée d'exposition non vue.",
		"Suivi déclaré J+0 soir ; corréler à la durée de session.",
		{
			"Noter durée d'exposition.",
			"Questionnaire soir.",
			"Corréler.",
			"Support médical si besoin.",
		}
	),
	scenario(
		"Un alone-time Classe-D sans opérateur IR est interdit : démonstration table-top des risques.",
		"Brief + simulation table des angles morts ; aucun run solo réel.",
		{
			"Présenter les angles morts.",
			"Simuler perte de track.",
			"Valider la règle binôme+IR.",
			"Signature brief.",
		}
	),
	scenario(
		"966 utilise les angles morts de caméras visibles (comportement anti-surveillance).",
		"Caméras visibles vs dissimulées ; temps en angles morts.",
		{
			"Run caméras visibles.",
			"Mesurer temps angles morts.",
			"Comparer à caméras discrètes.",
			"Ajuster couverture.",
		}
	),
	scenario(
		"Un grillage électrifié faible (si SOP) crée une barrière perçue — test de contournement.",
		"Observer contournement vs franchissement ; IR.",
		{
			"Activer barrière SOP.",
			"Observer 8 min.",
			"Noter contournement.",
			"Maintenir IR.",
		}
	),
	scenario(
		"Les Classes-D surestiment la distance à 966 quand elles ont peur (erreur spatiale).",
		"Estimation distance vs distance IR vraie.",
		{
			"Demander estimation.",
			"Lire distance IR.",
			"Erreur spatiale.",
			"Corréler à l'échelle peur.",
		}
	),
	scenario(
		"Fin de run : balayage IR systématique avant ouverture de sas (checklist).",
		"Checklist sas ; zéro ouverture sans lock IR.",
		{
			"Balayage IR.",
			"Cocher checklist.",
			"Ouvrir sas.",
			"Documenter conformité.",
		}
	),
	scenario(
		"966 teste les grilles en les touchant (IR) avant de s'engager.",
		"IR ; coder comportements de test de grille.",
		{
			"Observer approche grille.",
			"Coder tests.",
			"Renforcer points testés.",
			"Maintenir lock IR.",
		}
	),
	scenario(
		"Un spray marqueur UV sur sol révèle passages non vus en IR (complément).",
		"UV post-run ; traces vs track IR.",
		{
			"Run.",
			"Inspection UV.",
			"Comparer à IR log.",
			"Mettre à jour angles morts.",
		}
	),
	scenario(
		"Classe-D avec cardio fréquente : pics quand 966 s'approche (corrélation IR-FC).",
		"FC D + distance IR ; corrélation.",
		{
			"Equiper FC.",
			"Logger IR distance.",
			"Corréler pics.",
			"Extraire avant contact.",
		}
	),
	scenario(
		"Aucun run sans second opérateur IR de secours (règle absolue).",
		"Checklist binôme IR ; no-go solo.",
		{
			"Vérifier 2 IR ops.",
			"No-go si un seul.",
			"Brief angles morts.",
			"Go.",
		}
	),
	scenario(
		"966 se fige quand le faisceau IR le « touche » frontalement (comportement).",
		"Balayage frontal vs latéral ; figeage.",
		{
			"Balayage latéral.",
			"Frontal.",
			"Noter figeage.",
			"Maintenir lock.",
		}
	),
	scenario(
		"Parchemin / papier froissé au sol : 966 l'explore (bruit tactile).",
		"Disposer papier ; IR exploration.",
		{
			"Disposer.",
			"Observer exploration.",
			"Noter.",
			"Ne pas perdre track.",
		}
	),
	scenario(
		"Timeout : si track perdu > 5 s → abort et extraction D.",
		"Drill perte track ; abort.",
		{
			"Brief 5 s.",
			"Simuler perte.",
			"Abort extraction.",
			"Débrief.",
		}
	),
	scenario(
		"Peinture anti-IR sur obstacles crée faux angles — interdite hors design.",
		"Inspection matériaux anti-IR ; retrait.",
		{
			"Inspecter.",
			"Retirer anti-IR non prévu.",
			"Valider tracks.",
			"Go.",
		}
	),
	scenario(
		"966 se déplace le long des plafonds techniques (IR up-tilt obligatoire).",
		"Cam IR tilt haut ; temps plafond vs sol.",
		{
			"Tilt haut.",
			"Observer.",
			"Quantifier temps plafond.",
			"Couvrir plafonds.",
		}
	),
	scenario(
		"Chauve-souris audio detector (si dispo) vs IR : complément détection.",
		"Comparer détections audio/IR.",
		{
			"Run dual.",
			"Logger détections.",
			"Comparer misses.",
			"Fusion SOP.",
		}
	),
	scenario(
		"D avec crosse de contact non létale : faux sentiment sécurité — brief.",
		"Brief anti-surconfiance ; pas de contact cherché.",
		{
			"Brief.",
			"Quiz.",
			"Run no-contact.",
			"Débrief.",
		}
	),
	scenario(
		"Clear final : 360 IR + UV sol + appel nominal.",
		"Triple clear.",
		{
			"360 IR.",
			"UV sol.",
			"Appel nominal.",
			"Open sas.",
		}
	),
})

SCP["999"] = scpBank("SCP-999", {
	scenario(
		"Une session de contact avec 999 réduit le stress mesuré des Classes-D ; aucun effet hostile n'est attendu.",
		"Échelles de stress avant / après ; contact libre supervisé chronométré.",
		{
			"Échelle pré-session.",
			"Contact libre supervisé (durée fixe).",
			"Échelle post-session.",
			"Récupérer 999 ; noter tout écart de zone.",
		}
	),
	scenario(
		"Le temps de jeu corrèle avec la baisse de stress (proxy d'échelle).",
		"Sessions 3 / 6 / 9 min ; deltas de stress.",
		{
			"Session courte ; delta.",
			"Session moyenne ; delta.",
			"Session longue ; delta.",
			"Tracer corrélation.",
		}
	),
	scenario(
		"999 n'exerce aucun effet hostile sur une checklist d'incidents pendant 10 minutes.",
		"Checklist (morsure, projection, panique extrême) ; session 10 min.",
		{
			"Brief checklist.",
			"Session 10 min.",
			"Cocher (attendu : zéro hostile).",
			"Clôturer.",
		}
	),
	scenario(
		"Une Classe-D très stressée (baseline haute) bénéficie d'une baisse relative plus forte.",
		"Sélectionner Classes-D stress bas vs haut ; même durée de contact ; comparer deltas.",
		{
			"Mesurer baselines.",
			"Contact identique.",
			"Mesurer posts.",
			"Comparer deltas relatifs.",
		}
	),
	scenario(
		"Sans contact (999 visible derrière vitre seulement), la baisse de stress est plus faible.",
		"A/B contact vs vitre ; échelles.",
		{
			"Run vitre.",
			"Run contact.",
			"Comparer.",
			"Hygiène post-contact.",
		}
	),
	scenario(
		"999 se dirige préférentiellement vers la Classe-D la plus expressive émotionnellement.",
		"Deux Classes-D ; observer la cible de contact dominante.",
		{
			"Introduire les deux Classes-D.",
			"Observer 5 min.",
			"Noter la cible dominante.",
			"Récupérer 999.",
		}
	),
	scenario(
		"999 préfère les Classes-D qui s'assoient au sol plutôt que debout (accessibilité).",
		"A/B assis vs debout ; temps de contact dominant.",
		{
			"Run debout.",
			"Run assis.",
			"Comparer temps de contact.",
			"Récupérer 999.",
		}
	),
	scenario(
		"Une session après une expérience stressante externe amplifie la baisse de stress relative.",
		"Induire stress léger hors 999 puis session ; comparer à session sans stress préalable.",
		{
			"Groupe stress préalable.",
			"Groupe sans.",
			"Session 999 identique.",
			"Comparer deltas.",
		}
	),
	scenario(
		"999 évite une zone bruyante au profit d'une zone calme avec Classes-D.",
		"Deux zones bruit/calme ; cartographier présence.",
		{
			"Créer les zones.",
			"Observer 6 min.",
			"Noter préférence.",
			"Rééquilibrer bruit.",
		}
	),
	scenario(
		"Le personnel observateur rapporte aussi une baisse de tension (échelle courte).",
		"Échelles observateurs avant / après présence 999 (sans contact obligé).",
		{
			"Échelle pré observateurs.",
			"Présence 999 en salle.",
			"Échelle post.",
			"Comparer.",
		}
	),
	scenario(
		"999 peut être « fatigué » : baisse d'interaction en fin de longue session.",
		"Scores d'interaction 0–5 min vs 20–25 min.",
		{
			"Mesurer début.",
			"Prolonger session.",
			"Mesurer fin.",
			"Raccourcir sessions si fatigue.",
		}
	),
	scenario(
		"Une musique douce concurrente diminue le temps de contact avec 999.",
		"A/B silence vs musique ; temps de contact.",
		{
			"Run silence.",
			"Run musique.",
			"Comparer.",
			"Préférer silence pour thérapie.",
		}
	),
	scenario(
		"999 ignore une Classe-D agressive verbale au profit d'une douce.",
		"Deux D ; styles opposés ; cible de contact.",
		{
			"Introduire styles.",
			"Observer 5 min.",
			"Noter cible.",
			"Recadrer l'agressive.",
		}
	),
	scenario(
		"Post-session, les Classes-D demandent plus souvent à « revoir 999 » (mesure de désirabilité).",
		"Question standardisée oui/non + intensité.",
		{
			"Session.",
			"Questionnaire désirabilité.",
			"Compter demandes.",
			"Planifier rotations équitables.",
		}
	),
	scenario(
		"999 partage son attention si >3 Classes-D : temps par individu diminue.",
		"1 vs 4 D ; temps de contact moyen / individu.",
		{
			"Run 1 D.",
			"Run 4 D.",
			"Comparer temps moyens.",
			"Limiter la taille de groupe.",
		}
	),
	scenario(
		"Une salle trop froide réduit l'activité de 999 (confort thermique).",
		"T° basse vs nominale ; score activité.",
		{
			"Run T° basse autorisée.",
			"Run nominale.",
			"Comparer activité.",
			"Maintenir confort.",
		}
	),
	scenario(
		"999 peut être utilisé en débrief post-incident pour faire redescendre un groupe.",
		"Échelles pré/post débrief+999 après stress mineur.",
		{
			"Stress mineur contrôlé.",
			"Session 999.",
			"Échelles.",
			"Protocole soutien.",
		}
	),
	scenario(
		"Ne pas nourrir 999 avec nourriture joueur non validée (checklist).",
		"Liste aliments autorisés ; drill.",
		{
			"Vérifier liste.",
			"Interdire hors liste.",
			"Session sans nourriture illicite.",
			"Tracer.",
		}
	),
	scenario(
		"999 peut servir de « pont » entre deux D en conflit léger (proximité partagée).",
		"Micro-conflit ; introduire 999 ; score conflit.",
		{
			"Micro-conflit.",
			"Introduire 999.",
			"Scorer.",
			"Séparer si besoin.",
		}
	),
	scenario(
		"Pesée pré/post : détecter ingestion non autorisée de debris.",
		"Pesée ; inspection bouche zone.",
		{
			"Peser pré.",
			"Session clean room.",
			"Peser post.",
			"Investiguer delta.",
		}
	),
	scenario(
		"Lumière stroboscopique (éviter) : 999 se retire — test aversif doux.",
		"Strobe soft ; retrait 999.",
		{
			"Baseline contact.",
			"Strobe soft.",
			"Noter retrait.",
			"Stop strobe.",
		}
	),
	scenario(
		"File d'attente D : timeslots égaux pour équité RP.",
		"Planning timeslots ; audit plaintes.",
		{
			"Publier slots.",
			"Session.",
			"Audit plaintes.",
			"Ajuster.",
		}
	),
	scenario(
		"999 après stress incendie drill : efficacité soutien vs baseline.",
		"Échelles post-drill avec/sans 999.",
		{
			"Drill stress soft.",
			"Bras 999 vs sans.",
			"Échelles.",
			"Comparer.",
		}
	),
	scenario(
		"Température de surface 999 (IR) vs activité (corrélation).",
		"IR surface + score activité.",
		{
			"Mesurer IR.",
			"Scorer activité.",
			"Corréler.",
			"Confort salle.",
		}
	),
	scenario(
		"D allergiques déclarées : protocole distance / no-touch.",
		"Questionnaire allergie ; adaptation.",
		{
			"Questionnaire.",
			"Adapter distance.",
			"Session.",
			"Tracer.",
		}
	),
	scenario(
		"Fin : 999 ramené par chemin balisé sans croiser zones sales.",
		"Chemin clean ; checklist.",
		{
			"Baliser chemin.",
			"Ramener.",
			"Inspecter path.",
			"Box.",
		}
	),
})

SCP["1048"] = scpBank("SCP-1048", {
	scenario(
		"Avec des matériaux fournis, 1048 assemble une effigie qui présente un comportement autonome après T minutes.",
		"Fourniture contrôlée ; surveillance continue ; destruction / confinement de l'effigie en fin de test.",
		{
			"Inventorier et déposer les matériaux autorisés.",
			"Observer l'assemblage sans intervenir.",
			"Noter l'heure d'autonomie de l'effigie.",
			"Confiner / détruire l'effigie ; récupérer 1048.",
		}
	),
	scenario(
		"Sans matériaux, 1048 tente d'en prélever dans la salle (angles, joints, objets oubliés).",
		"Salle « clean » vs salle avec leurres matériaux ; cartographier les tentatives.",
		{
			"Inspecter la salle clean.",
			"Observer tentatives.",
			"Introduire leurres contrôlés si prévu.",
			"Empêcher tout prélèvement hors liste.",
		}
	),
	scenario(
		"L'effigie devient hostile plus vite si des matériaux organiques sont inclus.",
		"A/B matériaux inertes vs mixte organique autorisé ; chrono jusqu'à autonomie / hostilité.",
		{
			"Run inertes.",
			"Run mixte.",
			"Comparer chrono / hostilité.",
			"Destruction prioritaire si hostile.",
		}
	),
	scenario(
		"1048 évite les zones trop surveillées pour assembler (préfère angles morts caméra).",
		"Caméras avec angle mort volontaire temporaire ; noter le lieu d'assemblage.",
		{
			"Définir l'angle mort contrôlé.",
			"Observer où s'assemble 1048.",
			"Confirmer l'évitement des zones très filmées.",
			"Rétablir couverture caméra.",
		}
	),
	scenario(
		"La destruction précoce de l'effigie empêche l'autonomie comportementale.",
		"Seuil d'assemblage défini ; destruction avant autonomie ; confirmer l'absence de comportement.",
		{
			"Laisser assembler jusqu'au seuil.",
			"Détruire / confiner.",
			"Observer 5 min post.",
			"Confirmer absence d'autonomie.",
		}
	),
	scenario(
		"Deux sessions avec les mêmes matériaux produisent des effigies de morphologie proche mais non identique.",
		"Photo / mesures des deux effigies (avant destruction).",
		{
			"Session 1 ; documenter.",
			"Détruire.",
			"Session 2 ; documenter.",
			"Comparer morphologies.",
		}
	),
	scenario(
		"Limiter les matériaux à < N pièces empêche l'autonomie de l'effigie dans la fenêtre.",
		"Seuil de pièces ; runs sous/sur seuil ; autonomie oui/non.",
		{
			"Run sous seuil.",
			"Run sur seuil.",
			"Comparer autonomie.",
			"Détruire toute effigie.",
		}
	),
	scenario(
		"1048 dissimule une pièce pendant l'assemblage (comportement furtif).",
		"Inventaire continu caméra ; détecter soustractions temporaires.",
		{
			"Inventaire initial visible.",
			"Surveiller l'assemblage.",
			"Repérer dissimulation.",
			"Récupérer la pièce.",
		}
	),
	scenario(
		"Une effigie partiellement assemblée reprise le lendemain évolue plus vite.",
		"Reprise vs départ zéro ; chrono jusqu'à autonomie (si éthique / sécurité le permet).",
		{
			"Documenter l'état partiel.",
			"Reprise session.",
			"Comparer au départ zéro archive.",
			"Destruction finale.",
		}
	),
	scenario(
		"Retirer 1048 au milieu de l'assemblage fige l'effigie (plus d'évolution autonome).",
		"Retrait à mi-assemblage ; observation 10 min de l'effigie seule.",
		{
			"Laisser assembler à mi-chemin.",
			"Retirer 1048.",
			"Observer l'effigie 10 min.",
			"Détruire.",
		}
	),
	scenario(
		"1048 utilise des matériaux non fournis s'ils sont « oubliés » volontairement (test de discipline salle).",
		"Laisser un leurre hors liste ; voir s'il est incorporé.",
		{
			"Clean room + leurre hors liste.",
			"Observer.",
			"Noter incorporation.",
			"Renforcer discipline salle.",
		}
	),
	scenario(
		"Une effigie autonome tente de quitter la zone d'assemblage (mobilité).",
		"Perimeter sensors ; chrono première mobilité hors zone.",
		{
			"Laisser atteindre autonomie.",
			"Surveiller mobilité.",
			"Confiner dès sortie zone.",
			"Destruction.",
		}
	),
	scenario(
		"Découper l'effigie en fragments empêche la réactivation mieux qu'un simple bagging.",
		"A/B bagging vs fragmentation SOP ; signes de réactivation 15 min.",
		{
			"Produire effigie.",
			"Méthode A confinement.",
			"Observer 15 min.",
			"Comparer à méthode B sur autre run.",
		}
	),
	scenario(
		"1048 « feint » l'inactivité sous observation directe puis assemble dès dos tourné.",
		"Observation directe vs caméra seule ; latence d'assemblage.",
		{
			"Présence directe 3 min.",
			"Sortir ; caméra seule.",
			"Mesurer latence assemblage.",
			"Maintenir caméra.",
		}
	),
	scenario(
		"1048 réagit à la présence d'outils de découpe (évitement / précipitation).",
		"Montrer outils (safe) ; coder précipitation d'assemblage.",
		{
			"Baseline assemblage.",
			"Montrer outils.",
			"Coder changement.",
			"Confiner effigie tôt si rush.",
		}
	),
	scenario(
		"Une effigie « avortée » (matériiaux retirés à 50 %) ne reprend pas sans 1048.",
		"Retrait matériaux à 50 % ; observation 10 min.",
		{
			"Assemblage à 50 %.",
			"Retirer matériaux.",
			"Observer.",
			"Détruire restes.",
		}
	),
	scenario(
		"Scanner la salle aux métaux après run (fragments).",
		"Détecteur ; cartographier fragments.",
		{
			"Scan post-run.",
			"Collecter fragments.",
			"Inventaire.",
			"Clear.",
		}
	),
	scenario(
		"1048 regarde les caméras avant d'assembler dans un angle mort (anti-surveillance).",
		"Vidéo ; corréler regards caméra et déplacements vers angles morts.",
		{
			"Logger regards.",
			"Logger déplacements.",
			"Corréler.",
			"Couvrir angles morts.",
		}
	),
	scenario(
		"1048 assemblant sous chronomètre visible précipite et fait des erreurs de structure.",
		"A/B chrono visible vs non ; solidité effigie.",
		{
			"Run sans chrono visible.",
			"Run chrono visible.",
			"Comparer solidité.",
			"Destroy.",
		}
	),
	scenario(
		"Aimants dans matériaux : 1048 les utilise pour joints rapides (si fournis).",
		"Avec / sans aimants ; vitesse assemblage.",
		{
			"Run sans.",
			"Run avec aimants autorisés.",
			"Comparer vitesse.",
			"Contrôler danger.",
		}
	),
	scenario(
		"Effigie terminée « regarde » les ops (orientation tête) avant mobilité.",
		"Coder orientation pré-mobilité.",
		{
			"Atteindre autonomie.",
			"Noter orientation.",
			"Confiner avant charge.",
			"Destroy.",
		}
	),
	scenario(
		"Interdiction laine / cheveux non validés (organique à risque).",
		"Liste organiques ; fouille matériaux.",
		{
			"Fouille.",
			"Retirer non validés.",
			"Fournir liste.",
			"Run.",
		}
	),
	scenario(
		"1048 sous observation miroir (one-way) assemble-t-il plus vite ?",
		"A/B one-way vs camère seule ; vitesse.",
		{
			"Run camère.",
			"Run one-way si SOP.",
			"Comparer vitesse.",
			"Destroy effigie.",
		}
	),
	scenario(
		"Matériaux pré-coupés vs bruts : temps jusqu'autonomie.",
		"A/B pré-coupés ; chrono autonomie.",
		{
			"Run bruts.",
			"Run pré-coupés.",
			"Comparer chrono.",
			"Destroy.",
		}
	),
	scenario(
		"Effigie tente d'ouvrir une porte légère : instrumenter loquet.",
		"Loquet instrumenté ; tentatives.",
		{
			"Laisser autonomie.",
			"Logger tentatives loquet.",
			"Confiner.",
			"Destroy.",
		}
	),
	scenario(
		"Scan métaux + chiens (si dispo) post-run fragments.",
		"Double scan ; fragments trouvés.",
		{
			"Scan métaux.",
			"Chien si dispo.",
			"Collecter.",
			"Clear.",
		}
	),
})


