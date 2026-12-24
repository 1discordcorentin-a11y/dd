-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience_protocols_scp_05.lua
-- LD Intranet · banques SCP protocoles (partie 5/6)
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

SCP["1166"] = scpBank("SCP-1166", {
	scenario(
		"La coopération de 1166 varie selon le ton de l'opérateur (neutre vs autoritaire) sur les mêmes tâches.",
		"Interview + tâches coopératives ; deux passes ton différent ; score de compliance.",
		{
			"Passe ton neutre ; scorer.",
			"Pause courte.",
			"Passe ton autoritaire ; mêmes tâches.",
			"Comparer scores et escalade verbale.",
		}
	),
	scenario(
		"Un protocole social « marchandage » obtient plus de coopération qu'un protocole « ordre sec ».",
		"A/B marchandage vs ordre ; taux de réussite tâches.",
		{
			"Run ordre sec.",
			"Run marchandage.",
			"Comparer.",
			"Rester dans les limites de sécurité.",
		}
	),
	scenario(
		"1166 escalade verbalement si l'opérateur interrompt sans cesse.",
		"Grille d'escalade ; condition interruption vs écoute.",
		{
			"Run écoute.",
			"Run interruptions fréquentes.",
			"Comparer escalade.",
			"Désescalade scriptée en fin.",
		}
	),
	scenario(
		"La compliance baisse sur la tâche suivante après un refus humiliant de l'opérateur.",
		"Refus humiliant scripté vs refus neutre ; compliance tâche suivante.",
		{
			"Tâche 1.",
			"Refus (humiliant ou neutre).",
			"Tâche 2 ; mesurer compliance.",
			"Comparer conditions.",
		}
	),
	scenario(
		"Une tâche coopérative réussie améliore le ton de 1166 sur l'échange suivant.",
		"Mesurer le ton avant/après une réussite partagée.",
		{
			"Baseline ton.",
			"Tâche coopérative réussie.",
			"Remesurer le ton.",
			"Archiver l'échange.",
		}
	),
	scenario(
		"En silence prolongé, 1166 initie plus souvent la conversation qu'en présence d'un bruit de fond.",
		"A/B silence vs bruit de fond ; compter les initiations.",
		{
			"Run silence.",
			"Run bruit.",
			"Comparer initiations.",
			"Revenir au silence nominal.",
		}
	),
	scenario(
		"1166 refuse plus souvent si l'opérateur ment ostensiblement sur une information vérifiable.",
		"Mensonge détectable vs vérité ; taux de refus tâche suivante.",
		{
			"Condition vérité.",
			"Condition mensonge détectable.",
			"Comparer refus.",
			"Rétablir la confiance.",
		}
	),
	scenario(
		"Un cadeau autorisé mineur augmente la compliance à court terme.",
		"Avec / sans cadeau ; compliance tâches.",
		{
			"Run sans cadeau.",
			"Run avec cadeau autorisé.",
			"Comparer.",
			"Pas de promesse hors politique.",
		}
	),
	scenario(
		"1166 imite le niveau de formalité de l'opérateur (tutoiement / vouvoiement).",
		"A/B tu vs vous ; coder la réponse pronominale.",
		{
			"Passe vouvoiement.",
			"Passe tutoiement.",
			"Coder les réponses.",
			"Comparer.",
		}
	),
	scenario(
		"Après une escalade, un excuse scriptée de l'opérateur réduit le temps de retour à la coopération.",
		"Escalade standard ; avec / sans excuse ; chrono retour coopération.",
		{
			"Provoquer escalade légère.",
			"Excuse ou silence.",
			"Chrono retour.",
			"Comparer.",
		}
	),
	scenario(
		"1166 détecte le mensonge opérateur sur des faits de salle (objet déplacé).",
		"Déplacer objet ; mentir ; observer confrontation.",
		{
			"Déplacer objet hors vue de 1166 d'abord? design : mentir sur un fait connu.",
			"Émettre mensonge.",
			"Noter détection.",
			"Rétablir vérité.",
		}
	),
	scenario(
		"Un contrat écrit simple (tâche ↔ récompense autorisée) stabilise la coopération.",
		"Avec / sans contrat écrit ; variance de compliance.",
		{
			"Run sans contrat.",
			"Run avec contrat.",
			"Comparer variance.",
			"Rester dans politique récompenses.",
		}
	),
	scenario(
		"1166 coupe la parole plus souvent si l'opérateur est lent / hésitant.",
		"A/B débit de parole opérateur lent vs ferme ; interruptions.",
		{
			"Run lent.",
			"Run ferme.",
			"Compter interruptions.",
			"Adapter le débit.",
		}
	),
	scenario(
		"La co-présence d'une Classe-D change le registre (plus performance / audience).",
		"Interview seul vs + audience D ; coder registre.",
		{
			"Interview seul.",
			"Interview + D.",
			"Comparer registre.",
			"Choisir selon objectif.",
		}
	),
	scenario(
		"1166 tient un registre mental des promesses opérateur (rappels ultérieurs).",
		"Promesse mineure autorisée ; vérifier rappel J ultérieur / session 2.",
		{
			"Émettre promesse tenue ou non selon design.",
			"Session 2.",
			"Noter rappel.",
			"Honorer promesses autorisées.",
		}
	),
	scenario(
		"Un silence inconfortable est souvent rompu par 1166 (initiative).",
		"Imposer silence 90 s ; chrono jusqu'à initiative.",
		{
			"Consigne silence.",
			"Chrono initiative.",
			"Coder contenu.",
			"Reprendre script.",
		}
	),
	scenario(
		"1166 négocie mieux face à deux opérateurs désunis (divide).",
		"Ops unis vs désunis scriptés ; concessions obtenues.",
		{
			"Run unis.",
			"Run désunis (théâtre).",
			"Comparer concessions.",
			"Former l'unité d'équipe.",
		}
	),
	scenario(
		"Clôturer par une tâche réussie laisse 1166 en meilleur état pour la prochaine équipe.",
		"Fin sur échec vs fin sur succès ; ton session suivante.",
		{
			"Fin échec archive.",
			"Fin succès.",
			"Mesurer ton session+1.",
			"Préférer fin succès.",
		}
	),
	scenario(
		"1166 utilise des surnoms pour les ops après quelques sessions (ownership social).",
		"Logger surnoms ; rotation si trop possessif.",
		{
			"Sessions répétées.",
			"Logger surnoms.",
			"Évaluer possessivité.",
			"Rotater.",
		}
	),
	scenario(
		"Proposition de secret partagé : piège de confiance — refuser.",
		"Coder propositions secret ; refus scripté.",
		{
			"Écouter proposition.",
			"Refuser.",
			"Noter réaction.",
			"Debrief ops.",
		}
	),
	scenario(
		"Table basse + positions assises changent le ton (moins dominant).",
		"A/B debout vs assis ; scores dominance verbale.",
		{
			"Run debout.",
			"Run assis.",
			"Comparer.",
			"Choisir selon objectif.",
		}
	),
	scenario(
		"Compte rendu doit citer verbatim 3 phrases clés (pas paraphrase seule).",
		"Template verbatim ; audit.",
		{
			"Enregistrer.",
			"Extraire 3 verbatim.",
			"Archiver.",
			"Audit.",
		}
	),
	scenario(
		"1166 détecte un micro caché (paranoia) et change de registre.",
		"Micro visible vs caché ; registre discours.",
		{
			"Run micro visible.",
			"Run micro caché (éthique SOP).",
			"Comparer registres.",
			"Transparence préférable.",
		}
	),
	scenario(
		"Jeux de rôle « tribunal » short : 1166 argumente mieux ?",
		"Mini tribunal RP ; qualité arguments scorée.",
		{
			"Brief rôles.",
			"Débat short.",
			"Scorer.",
			"Debrief.",
		}
	),
	scenario(
		"Offrir un café / eau change compliance (comfort).",
		"A/B confort boisson autorisée ; compliance.",
		{
			"Run sans.",
			"Run avec boisson SOP.",
			"Comparer.",
			"Hygiène.",
		}
	),
	scenario(
		"Kill phrase : mot qui clôt negotiation (pré-brief 1166 et ops).",
		"Mot clôture ; latence stop.",
		{
			"Brief mot.",
			"Négociation.",
			"Mot clôture.",
			"Mesurer stop.",
		}
	),
})

SCP["1370"] = scpBank("SCP-1370", {
	scenario(
		"1370 produit un discours / comportement répétitif dont l'intensité augmente avec la durée d'attention portée.",
		"A/B attention soutenue vs ignore ; transcription et score d'intensité.",
		{
			"Baseline : ignorer 3 minutes.",
			"Attention soutenue ; transcrire.",
			"Revenir à l'ignore ; noter la décroissance.",
			"Comparer intensité attention vs ignore.",
		}
	),
	scenario(
		"Ignorer 1370 réduit l'intensité plus vite que lui répondre brièvement.",
		"A/B ignore total vs réponses brèves ; courbes d'intensité.",
		{
			"Run réponses brèves.",
			"Run ignore total.",
			"Comparer la décroissance.",
			"Limiter le temps d'exposition opérateurs.",
		}
	),
	scenario(
		"Deux opérateurs attentifs produisent une intensité plus haute qu'un seul.",
		"A/B un vs deux attentifs ; score d'intensité à 5 min.",
		{
			"Run un attentif.",
			"Run deux attentifs.",
			"Comparer.",
			"Sortie si fixation cognitive.",
		}
	),
	scenario(
		"Le contenu répétitif se stabilise autour de quelques motifs après T minutes d'attention.",
		"Transcription ; compter les motifs uniques vs répétitions dans le temps.",
		{
			"Attention 8 min.",
			"Segmenter la transcription.",
			"Compter motifs.",
			"Noter la stabilisation.",
		}
	),
	scenario(
		"Un stimulus d'ignore (dos tourné + silence) après un pic diminue l'intensité en un délai mesurable.",
		"Atteindre un pic ; basculer en ignore ; chrono de demi-intensité.",
		{
			"Provoquer un pic par attention.",
			"Basculer ignore.",
			"Chronométrer la baisse.",
			"Ne pas re-stimuler trop tôt.",
		}
	),
	scenario(
		"Les opérateurs rapportent une fixation / perte de temps corrélée à l'intensité observée.",
		"Auto-évaluation opérateurs + score intensité 1370 ; corrélation.",
		{
			"Session 6 min.",
			"Scores opérateurs.",
			"Score intensité.",
			"Corréler ; rotation si fixation.",
		}
	),
	scenario(
		"Porter un casque audio isolant chez l'opérateur réduit la fixation subjective.",
		"A/B avec / sans isolation audio opérateur ; scores de fixation.",
		{
			"Run sans casque.",
			"Run avec casque.",
			"Comparer fixation.",
			"Garder un canal radio sécu.",
		}
	),
	scenario(
		"1370 intensifie le discours si on écrit en le regardant (attention visible).",
		"A/B écrire en regardant vs écrire sans regarder ; intensité.",
		{
			"Run sans regard.",
			"Run en regardant.",
			"Comparer.",
			"Limiter la durée.",
		}
	),
	scenario(
		"Une rotation d'opérateurs toutes les 3 minutes casse la montée d'intensité.",
		"Rotation vs opérateur fixe 9 min ; courbes d'intensité.",
		{
			"Run fixe 9 min.",
			"Run rotations 3 min.",
			"Comparer courbes.",
			"Adopter la rotation si supérieure.",
		}
	),
	scenario(
		"Le contenu devient plus hostile si on rit / se moque (à éviter).",
		"Condition neutre vs moquerie contrôlée courte ; score hostilité — puis désescalade.",
		{
			"Baseline neutre.",
			"Moquerie très courte.",
			"Scorer hostilité.",
			"Désescalade ignore immédiatement.",
		}
	),
	scenario(
		"Écrire sous dictée de 1370 augmente la fixation plus que l'écoute passive.",
		"A/B écoute vs dictée ; scores fixation.",
		{
			"Run écoute.",
			"Run dictée courte.",
			"Comparer.",
			"Limiter dictée.",
		}
	),
	scenario(
		"1370 répète un mot marqueur introduit par l'opérateur (incorporation).",
		"Introduire marqueur rare ; compter récurrences suivantes.",
		{
			"Dire le marqueur une fois.",
			"Écouter 5 min.",
			"Compter récurrences.",
			"Documenter.",
		}
	),
	scenario(
		"Une alarme réelle coupe l'effet plus efficacement qu'une consigne verbale « stop ».",
		"A/B alarme vs stop verbal ; chute d'intensité.",
		{
			"Monter intensité.",
			"Stop verbal.",
			"Autre run : alarme.",
			"Comparer chutes.",
		}
	),
	scenario(
		"Post-exposition, les opérateurs échouent plus un test d'attention de 60 s.",
		"Test attention pré/post pour opérateurs.",
		{
			"Test pré.",
			"Exposition 6 min.",
			"Test post.",
			"Rotation si échec.",
		}
	),
	scenario(
		"1370 accélère le débit de parole sous attention croissante (mots/min).",
		"Mesurer débit à 1 / 3 / 5 min d'attention.",
		{
			"Attention continue.",
			"Mesurer débit.",
			"Tracer.",
			"Couper si fixation.",
		}
	),
	scenario(
		"Un écran noir devant 1370 (occultation) baisse l'intensité plus que dos tourné seul.",
		"A/B dos vs écran opaque ; courbe intensité.",
		{
			"Monter intensité.",
			"Dos tourné.",
			"Autre run : écran.",
			"Comparer.",
		}
	),
	scenario(
		"Transcription automatique (si outil) aide mais doit être relu (erreurs).",
		"Auto vs humain ; taux d'erreur sur échantillon.",
		{
			"Enregistrer.",
			"Auto-transcrire.",
			"Relire échantillon.",
			"Corriger SOP.",
		}
	),
	scenario(
		"Quota max d'exposition opérateur / jour affiché en salle.",
		"Checklist quota ; refus au-delà.",
		{
			"Lire quota.",
			"Logger temps.",
			"Stop au quota.",
			"Rotation.",
		}
	),
	scenario(
		"1370 baisse d'intensité si on lit un texte neutre à voix haute sans le regarder.",
		"Lecture neutre sans regard vs silence dos ; courbes.",
		{
			"Monter intensité.",
			"Lecture sans regard.",
			"Comparer à dos silencieux.",
			"Limiter.",
		}
	),
	scenario(
		"Metronome ops pour rotation attention 60 s ON / 60 s OFF.",
		"Protocole duty-cycle ; intensité moyenne.",
		{
			"Duty-cycle 60/60.",
			"Mesurer intensité.",
			"Comparer à attention continue.",
			"Adopter si mieux.",
		}
	),
	scenario(
		"Post : test Stroop court ops (interférence cognitive résiduelle).",
		"Stroop pré/post ops.",
		{
			"Stroop pré.",
			"Exposition.",
			"Stroop post.",
			"Rotation si dégradé.",
		}
	),
	scenario(
		"Aucune XP 1370 en fin de shift (fatigue ops).",
		"Règle planning ; no-go fin shift.",
		{
			"Vérifier horaire.",
			"No-go si fin shift.",
			"Reporter.",
			"Tracer.",
		}
	),
	scenario(
		"1370 en audio-only (enceinte) vs présence : intensité moindre en audio-only.",
		"A/B enceinte vs présence ; scores.",
		{
			"Run présence.",
			"Run enceinte.",
			"Comparer.",
			"Limiter présence.",
		}
	),
	scenario(
		"Ops locked phone faraday pouch pendant run (anti-distraction + anti-record).",
		"Pouch ; compliance.",
		{
			"Pouch phones.",
			"Run.",
			"Check pouch.",
			"Retour phones post.",
		}
	),
	scenario(
		"Score d'intensité toutes les 30 s (haute résolution) pour voir dents de scie duty-cycle.",
		"Scoring 30 s pendant duty-cycle.",
		{
			"Lancer duty-cycle.",
			"Scorer 30 s.",
			"Tracer dents.",
			"Ajuster ON/OFF.",
		}
	),
	scenario(
		"Après run : marche extérieur 5 min ops avant écrans (reset).",
		"A/B marche vs écrans immédiats ; Stroop.",
		{
			"Fin run.",
			"Marche 5 min.",
			"Stroop.",
			"Comparer archive écrans.",
		}
	),
})

SCP["1867"] = scpBank("SCP-1867", {
	scenario(
		"1867 raconte un récit d'exploration cohérent dont certains détails sont falsifiables vs sessions précédentes.",
		"Interview longue enregistrée ; comparaison point par point avec archives.",
		{
			"Enregistrement ; interview ouverte.",
			"Relancer sur 3 détails précis.",
			"Comparer aux archives.",
			"Noter cohérences / contradictions.",
		}
	),
	scenario(
		"Les détails « vérifiables » se contredisent plus souvent entre sessions que les détails purement narratifs.",
		"Classer détails vérifiables vs narratifs ; taux de contradiction inter-sessions.",
		{
			"Coder la session courante.",
			"Comparer à 2 archives.",
			"Calculer les taux.",
			"Mettre à jour la fiche.",
		}
	),
	scenario(
		"Une relance agressive augmente les contradictions plus qu'une relance neutre.",
		"A/B relance neutre vs agressive sur les mêmes points.",
		{
			"Passe neutre.",
			"Passe agressive.",
			"Comparer contradictions.",
			"Revenir au ton neutre.",
		}
	),
	scenario(
		"1867 développe un attachement mesurable à l'opérateur qui mène les interviews répétées.",
		"Grille d'attachement / préférence d'interlocuteur ; deux opérateurs.",
		{
			"Interview opérateur A.",
			"Interview opérateur B.",
			"Noter préférence / attachement.",
			"Rotation recommandée.",
		}
	),
	scenario(
		"Le récit s'allonge et se complexifie si on laisse du temps libre de parole.",
		"Chrono monologue libre vs interview structurée ; longueur et digressions.",
		{
			"Monologue libre durée fixe.",
			"Interview structurée durée égale.",
			"Comparer longueur / digressions.",
			"Archiver.",
		}
	),
	scenario(
		"Des éléments du récit réapparaissent verbatim d'une session à l'autre (passages figés).",
		"Recherche de séquences quasi identiques entre transcriptions.",
		{
			"Aligner transcriptions.",
			"Repérer passages figés.",
			"Lister les invariants.",
			"Hypothèse : script vs mémoire.",
		}
	),
	scenario(
		"1867 intègre des éléments de l'environnement de la salle d'interview dans son récit.",
		"Modifier un objet visible entre sessions ; voir s'il apparaît dans le récit.",
		{
			"Session 1.",
			"Changer un objet visible.",
			"Session 2 ; chercher la mention.",
			"Noter intégration.",
		}
	),
	scenario(
		"Les contradictions augmentent en fin d'interview longue (> 20 min).",
		"Segmenter 0–10 vs 10–20 min ; taux de contradiction interne.",
		{
			"Interview 20 min.",
			"Segmenter.",
			"Compter contradictions.",
			"Préférer interviews plus courtes.",
		}
	),
	scenario(
		"1867 évite certaines questions chronologiques précises (stratégie d'évitement).",
		"Grille d'évitement (digression, contre-question) sur items chronologiques.",
		{
			"Poser items chronologiques.",
			"Coder les évitements.",
			"Comparer à items descriptifs.",
			"Relances neutres.",
		}
	),
	scenario(
		"Un second intervieweur silencieux change peu le récit si le premier mène.",
		"A/B seul vs + silencieux ; similarité du récit.",
		{
			"Interview seul.",
			"Interview + silencieux.",
			"Comparer similarité.",
			"Pas d'intervention du second.",
		}
	),
	scenario(
		"1867 accepte une carte / schéma et « corrige » des détails (interaction avec support).",
		"Présenter schéma faux ; noter corrections proposées.",
		{
			"Présenter schéma.",
			"Noter corrections.",
			"Comparer à archives.",
			"Archiver le schéma annoté.",
		}
	),
	scenario(
		"Le récit devient plus sombre si l'éclairage est bas (modulation d'ambiance).",
		"A/B éclairage nominal vs bas ; ton du récit.",
		{
			"Run nominal.",
			"Run bas.",
			"Comparer ton.",
			"Remettre éclairage.",
		}
	),
	scenario(
		"1867 refuse de conclure l'histoire (stratégie d'accroche) plus souvent en fin de quota de temps.",
		"Compter fins ouvertes vs closes selon temps restant annoncé.",
		{
			"Annoncer 10 min.",
			"Annoncer 2 min restantes.",
			"Coder conclusion.",
			"Comparer.",
		}
	),
	scenario(
		"Faire répéter un passage verbatim révèle des micro-variations (pas du collage parfait).",
		"Demander répétition d'un passage ; diff textuelle.",
		{
			"Passage initial.",
			"Demande de répétition.",
			"Diff.",
			"Interpréter mémoire vs script.",
		}
	),
	scenario(
		"1867 intègre le prénom de l'intervieweur dans le récit après quelques sessions.",
		"Suivre apparition du prénom au fil des sessions.",
		{
			"Session 1.",
			"Sessions suivantes.",
			"Noter apparition prénom.",
			"Rotation si trop d'attachement.",
		}
	),
	scenario(
		"Demander une carte mentale orale (gauche/droite) révèle des contradictions spatiales.",
		"Faire décrire un lieu ; coder incohérences spatiales.",
		{
			"Demander description spatiale.",
			"Coder.",
			"Comparer archives.",
			"Noter.",
		}
	),
	scenario(
		"1867 « perd le fil » plus souvent si on change d'intervieweur en cours de récit.",
		"Switch intervieweur à mi-récit ; compter ruptures.",
		{
			"Démarrer récit.",
			"Switch opérateur.",
			"Compter ruptures.",
			"Préférer continuité courte.",
		}
	),
	scenario(
		"Archivage audio + résumé structuré obligatoire (pas seulement mémoire opérateur).",
		"Checklist archivage ; audit.",
		{
			"Enregistrer.",
			"Résumé structuré.",
			"Archiver.",
			"Audit aléatoire.",
		}
	),
	scenario(
		"1867 accepte un objet « souvenir » factice et l'intègre au récit suivant.",
		"Remettre objet ; chercher intégration narrative session+1.",
		{
			"Remettre objet autorisé.",
			"Session+1.",
			"Chercher mention.",
			"Noter intégration.",
		}
	),
	scenario(
		"Questions en oui/non forcent plus de contradictions que questions ouvertes.",
		"A/B oui-non vs ouvertes ; contradictions.",
		{
			"Bloc ouvertes.",
			"Bloc oui-non.",
			"Compter contradictions.",
			"Préférer mix.",
		}
	),
	scenario(
		"Cartographie des lieux mentionnés (graphe) au fil des sessions.",
		"Extraire toponymes ; graphe de cooccurrences.",
		{
			"Extraire.",
			"Mettre à jour graphe.",
			"Repérer invariants.",
			"Archiver.",
		}
	),
	scenario(
		"Intervieweur B « naïf » obtient des détails différents de A « expert ».",
		"Deux styles ; comparer contenus nouveaux.",
		{
			"Interview A.",
			"Interview B naïf.",
			"Diff contenus.",
			"Synthèse.",
		}
	),
	scenario(
		"1867 chante une partie du récit : segment musical invariant ?",
		"Extraire segments chantés ; compare sessions.",
		{
			"Enregistrer.",
			"Extraire chants.",
			"Comparer archives.",
			"Noter invariants.",
		}
	),
	scenario(
		"Interview dans le noir (voix seule) change le contenu (ambiance).",
		"A/B lumière vs noir safe ; thèmes.",
		{
			"Run lumière.",
			"Run noir safe.",
			"Comparer thèmes.",
			"Remettre lumière.",
		}
	),
	scenario(
		"Faire lister « 5 objets vus ailleurs » : stabilité de liste.",
		"Listes répétées ; Jaccard overlap.",
		{
			"Liste 1.",
			"Distraction courte.",
			"Liste 2.",
			"Overlap.",
		}
	),
	scenario(
		"Deux softwares de diarization : accord sur qui parle (qualité archive).",
		"Double diarization ; désaccords.",
		{
			"Enregistrer.",
			"Tool A.",
			"Tool B.",
			"Réconcilier.",
		}
	),
})

SCP["2040"] = scpBank("SCP-2040", {
	scenario(
		"2040 assemble un objet selon un cahier des charges simple ; la fidélité forme / fonction est notée.",
		"Cahier des charges écrit ; contrôle qualité après production.",
		{
			"Remettre cahier + matériaux.",
			"Laisser produire sans aide.",
			"Contrôler forme / fonction.",
			"Sécuriser l'objet (surtout si hors spec).",
		}
	),
	scenario(
		"Un cahier vague produit plus d'écarts dangereux qu'un cahier précis.",
		"A/B cahier vague vs précis ; score de dangerosité de la sortie.",
		{
			"Run cahier précis.",
			"Run cahier vague.",
			"Comparer dangerosité.",
			"Confiner les sorties dangereuses.",
		}
	),
	scenario(
		"La consommation de matériaux dépasse souvent l'estimé du cahier.",
		"Pesée / comptage matériaux avant / après ; écart vs estimé.",
		{
			"Inventaire initial.",
			"Production.",
			"Inventaire final.",
			"Noter surconsommation.",
		}
	),
	scenario(
		"2040 respecte mieux les contraintes « ne pas faire X » si elles sont écrites en tête de cahier.",
		"A/B interdiction en tête vs en bas ; taux de violation.",
		{
			"Run interdiction en bas.",
			"Run interdiction en tête.",
			"Comparer violations.",
			"Renforcer la rédaction des cahiers.",
		}
	),
	scenario(
		"Deux productions successives du même cahier ne sont pas strictement identiques.",
		"Mesures / photos des deux sorties.",
		{
			"Production 1 ; documenter.",
			"Production 2 ; documenter.",
			"Comparer.",
			"Archiver les différences.",
		}
	),
	scenario(
		"Sans cahier, 2040 improvise un objet non demandé — à confiner immédiatement.",
		"Fenêtre sans consigne ; observer ; confiner toute sortie.",
		{
			"Pas de cahier.",
			"Observer l'improvisation.",
			"Confiner l'objet.",
			"Ne pas tester l'objet improvisé sans validation.",
		}
	),
	scenario(
		"Ajouter une contrainte de masse maximale est respectée plus souvent qu'une contrainte esthétique.",
		"A/B contrainte masse vs esthétique ; taux de respect.",
		{
			"Run masse max.",
			"Run esthétique.",
			"Comparer respect.",
			"Peser / inspecter.",
		}
	),
	scenario(
		"2040 demande parfois des matériaux absents du cahier (initiative).",
		"Noter les demandes hors liste ; ne pas fournir hors validation.",
		{
			"Remettre le cahier limité.",
			"Noter demandes extras.",
			"Refuser hors validation.",
			"Documenter.",
		}
	),
	scenario(
		"Une sortie « presque conforme » cache parfois une fonction dangereuse secondaire.",
		"Checklist fonctions cachées (tranchant, électrique, chimique) sur sorties quasi-OK.",
		{
			"Production.",
			"Checklist fonctions secondaires.",
			"Confiner si danger.",
			"Mettre à jour la checklist.",
		}
	),
	scenario(
		"Imposer un temps limite réduit la complexité de la sortie (et parfois le danger).",
		"A/B avec / sans time-box ; score complexité / danger.",
		{
			"Run libre.",
			"Run time-box.",
			"Comparer.",
			"Toujours inspecter.",
		}
	),
	scenario(
		"2040 peut « sur-interpréter » un adjectif vague (robuste, joli) en fonction dangereuse.",
		"Cahiers avec adjectifs vagues ; taux de fonctions dangereuses.",
		{
			"Cahier vague.",
			"Inspecter sortie.",
			"Compter dangers.",
			"Bannir adjectifs vagues.",
		}
	),
	scenario(
		"Fournir un gabarit physique améliore la conformité dimensionnelle.",
		"Avec / sans gabarit ; écarts dimensionnels.",
		{
			"Run sans gabarit.",
			"Run avec gabarit.",
			"Mesurer écarts.",
			"Standardiser gabarits.",
		}
	),
	scenario(
		"2040 recycle des chutes de matériaux d'une production précédente si non nettoyées.",
		"Laisser chutes vs clean ; observer réutilisation.",
		{
			"Run avec chutes laissées.",
			"Observer.",
			"Comparer à clean room.",
			"Clean obligatoire.",
		}
	),
	scenario(
		"Une sortie conforme peut être lourde / peu portable : contrainte ergonomique à ajouter.",
		"Peser et tester portabilité ; noter non-conformités ergonomiques.",
		{
			"Production.",
			"Peser / portabilité.",
			"Noter écarts ergonomiques.",
			"Mettre à jour cahier type.",
		}
	),
	scenario(
		"2040 peut coller des pièces avec des substances non fournies (salive / résidu) — hygiène.",
		"Inspection joints ; swab si suspect.",
		{
			"Production.",
			"Inspecter joints.",
			"Swab si besoin.",
			"Hygiène / destruction.",
		}
	),
	scenario(
		"Contrainte « aucune pièce mobile » réduit les mécanismes cachés dangereux.",
		"Avec / sans contrainte anti-mobile ; dangers mécaniques.",
		{
			"Run sans.",
			"Run avec contrainte.",
			"Comparer dangers.",
			"Adopter contrainte.",
		}
	),
	scenario(
		"Photo 360° de la sortie avant manip (trace).",
		"Protocole photo 360 ; conformité.",
		{
			"Production.",
			"Photo 360.",
			"Puis inspecter.",
			"Archiver photos.",
		}
	),
	scenario(
		"Timeout : si non terminé, confiner l'état partiel comme une sortie.",
		"Time-box ; confinement partiel ; pas de reprise anarchique.",
		{
			"Time-box.",
			"Stop.",
			"Confiner partiel.",
			"Décider reprise contrôlée ou destroy.",
		}
	),
	scenario(
		"Contrainte de palette de couleurs limitée réduit les digressions décoratives dangereuses.",
		"Palette libre vs limitée ; dangers décoratifs.",
		{
			"Run libre.",
			"Run palette limitée.",
			"Comparer.",
			"Adopter palette.",
		}
	),
	scenario(
		"2040 laisse des notes / marquages sur le banc (communication).",
		"Photographier marquages ; archiver.",
		{
			"Post-production inspecter banc.",
			"Photo marquages.",
			"Interpréter prudence.",
			"Nettoyer.",
		}
	),
	scenario(
		"Test de chute 20 cm sur sortie « conforme » révèle faiblesses.",
		"Drop test soft ; fractures / lames exposées.",
		{
			"Clear initial.",
			"Drop 20 cm.",
			"Réinspecter.",
			"Confiner si fail.",
		}
	),
	scenario(
		"Jamais brancher une sortie électrique sans banc isolé.",
		"SOP électrique ; banc isolé obligatoire.",
		{
			"Identifier sortie électrique.",
			"Banc isolé.",
			"Test.",
			"Destroy si unsafe.",
		}
	),
	scenario(
		"Contrainte « max 10 pièces » force la simplicité et réduit pièges.",
		"Avec/sans max pièces ; dangers.",
		{
			"Run libre.",
			"Run max 10.",
			"Comparer dangers.",
			"Adopter max.",
		}
	),
	scenario(
		"2040 demande le cahier « en images » : fournir schéma vs texte seul.",
		"A/B schéma+texte vs texte ; conformité.",
		{
			"Run texte.",
			"Run schéma.",
			"Comparer conformité.",
			"Standardiser schéma.",
		}
	),
	scenario(
		"Banc bascule / weight sensor : alerte si masse sortie > seuil.",
		"Seuil masse ; alarmes.",
		{
			"Calibrer seuil.",
			"Production.",
			"Alarme si over.",
			"Inspecter.",
		}
	),
	scenario(
		"Destroy par cisaillement > crush (moins de projectiles) — SOP destroy.",
		"Drill destroy cisaillement.",
		{
			"Brief SOP.",
			"Destroy test piece.",
			"Observer projectiles.",
			"Adopter méthode.",
		}
	),
})

SCP["2476"] = scpBank("SCP-2476", {
	scenario(
		"Le verdict d'une audience simulée change selon la présence de 2476 (biais des décideurs Classes-D).",
		"Simulation d'audience A/B : avec / sans 2476 ; même dossier ; mesurer verdict et arguments.",
		{
			"Run sans 2476 (verdict témoin).",
			"Même dossier avec 2476 présent.",
			"Comparer verdicts et justifications.",
			"Debrief des décideurs (biais perçu).",
		}
	),
	scenario(
		"2476 influence davantage les décideurs les plus indécis (baseline).",
		"Pré-score d'indécision ; corréler avec amplitude de changement de verdict.",
		{
			"Pré-scorer l'indécision.",
			"Audience avec 2476.",
			"Mesurer les changements.",
			"Corréler.",
		}
	),
	scenario(
		"Une audience écrite (dossiers seuls) est moins biaisée qu'une audience orale en présence de 2476.",
		"A/B écrit vs oral+2476 ; écart au verdict témoin.",
		{
			"Verdict écrit témoin.",
			"Oral avec 2476.",
			"Comparer écarts.",
			"Limiter les oraux non nécessaires.",
		}
	),
	scenario(
		"Le biais disparaît partiellement si 2476 est présent mais invisible / isolé audio.",
		"Présence isolée vs présence visible ; verdicts.",
		{
			"Run isolé.",
			"Run visible.",
			"Comparer.",
			"Contrôler que le dossier est identique.",
		}
	),
	scenario(
		"Les arguments invoqués citent plus souvent des « principes » abstraits quand 2476 est présent.",
		"Coder les arguments (preuve / principe / émotion) avec / sans 2476.",
		{
			"Transcrire les deux audiences.",
			"Coder.",
			"Comparer distributions.",
			"Archiver.",
		}
	),
	scenario(
		"Un conflit hiérarchique apparaît plus souvent dans le panel décideur en présence de 2476.",
		"Grille de conflit panel ; A/B présence.",
		{
			"Run sans 2476.",
			"Run avec 2476.",
			"Scorer conflits.",
			"Médiation post si besoin.",
		}
	),
	scenario(
		"2476 présent en tant que « simple spectateur » suffit à biaiser si visible du panel.",
		"Spectateur visible vs absent ; verdicts.",
		{
			"Run absent.",
			"Run spectateur visible.",
			"Comparer.",
			"Limiter la visibilité.",
		}
	),
	scenario(
		"Un rappel écrit des critères de jugement réduit le biais sans éliminer 2476.",
		"Avec / sans feuille critères ; écart au témoin.",
		{
			"Run sans feuille (+2476).",
			"Run avec feuille (+2476).",
			"Comparer écarts.",
			"Standardiser la feuille.",
		}
	),
	scenario(
		"Le biais est plus fort sur des dossiers moralement ambigus que sur des dossiers clairs.",
		"Dossier clair vs ambigu ; amplitude de changement avec 2476.",
		{
			"Mesurer clair.",
			"Mesurer ambigu.",
			"Comparer amplitudes.",
			"Archiver.",
		}
	),
	scenario(
		"Séparer physiquement 2476 du panel par vitre + audio coupé annule presque le biais.",
		"Vitre audio coupé vs présence directe ; verdicts.",
		{
			"Run directe.",
			"Run vitre audio coupé.",
			"Comparer.",
			"Préférer l'isolation si possible.",
		}
	),
	scenario(
		"2476 influence aussi les peines proposées (pas seulement coupable/innocent).",
		"Mesurer peines suggérées avec / sans 2476 sur même verdict forcé.",
		{
			"Forcer cadre coupable.",
			"Sans 2476 peines.",
			"Avec 2476 peines.",
			"Comparer sévérité.",
		}
	),
	scenario(
		"Un panel entraîné anti-biais résiste mieux qu'un panel naïf.",
		"Training court anti-biais vs naïf ; écart de verdict.",
		{
			"Panel naïf + 2476.",
			"Panel trainé + 2476.",
			"Comparer écarts.",
			"Déployer training.",
		}
	),
	scenario(
		"2476 silencieux biaise moins que 2476 qui chuchote au panel.",
		"A/B silence vs chuchotement ; verdicts.",
		{
			"Run silence.",
			"Run chuchotement.",
			"Comparer.",
			"Interdire chuchotement.",
		}
	),
	scenario(
		"Après retrait de 2476, un re-vote immédiat reste biaisé (hystérésis).",
		"Vote avec 2476 ; retrait ; re-vote immédiat vs +30 min.",
		{
			"Vote 1 avec 2476.",
			"Retrait ; re-vote immédiat.",
			"Re-vote +30 min.",
			"Mesurer hystérésis.",
		}
	),
	scenario(
		"2476 biaise aussi les questions que le panel pose (agenda setting).",
		"Coder types de questions panel avec / sans 2476.",
		{
			"Run sans.",
			"Run avec.",
			"Coder questions.",
			"Comparer agendas.",
		}
	),
	scenario(
		"Un président de panel fort réduit le biais mieux qu'un panel égalitaire chaotique.",
		"A/B présidence forte vs chaos ; écart verdict.",
		{
			"Run chaos + 2476.",
			"Run présidence + 2476.",
			"Comparer.",
			"Former présidents.",
		}
	),
	scenario(
		"2476 demande à « conseiller » : refuser diminue le biais vs accepter.",
		"Accepter conseil vs refuser ; verdicts.",
		{
			"Condition refuse.",
			"Condition accepte (théâtre).",
			"Comparer.",
			"SOP : refuser.",
		}
	),
	scenario(
		"Debrief panel filtré (sans 2476) pour prendre conscience du biais.",
		"Échelles conscience biais post-debrief.",
		{
			"Audience + 2476.",
			"Retrait.",
			"Debrief filtré.",
			"Mesurer conscience.",
		}
	),
	scenario(
		"2476 sourit quand le panel bascule dans son sens (feedback).",
		"Coder micro-expressions vs votes.",
		{
			"Observer panel.",
			"Coder sourires.",
			"Corréler votes.",
			"Isolation visuelle ?",
		}
	),
	scenario(
		"Vote secret papier réduit le biais vs vote à main levée en présence.",
		"A/B secret vs levé ; écart.",
		{
			"Run levé + 2476.",
			"Run secret + 2476.",
			"Comparer.",
			"SOP vote secret.",
		}
	),
	scenario(
		"2476 demande une pause stratégiquement avant un vote serré.",
		"Noter demandes de pause ; timing vs vote.",
		{
			"Observer.",
			"Horodater pauses demandées.",
			"Relier au vote.",
			"Refuser pauses manipulatrices.",
		}
	),
	scenario(
		"Formation panel : exemples de biais passés (dossier pédagogique).",
		"Pré-test / post-test conscience biais.",
		{
			"Pré-test.",
			"Formation.",
			"Post-test.",
			"Mesurer gain.",
		}
	),
	scenario(
		"2476 écrit un mot sur papier et le passe : biais même sans oral.",
		"Mot écrit vs silence ; verdicts.",
		{
			"Run silence présence.",
			"Run mot écrit.",
			"Comparer.",
			"Interdire passes.",
		}
	),
	scenario(
		"Panel exhausted (fin shift) plus biaisable — no XP 2476 fin shift.",
		"Règle planning.",
		{
			"Vérifier horaire.",
			"No-go fin shift.",
			"Reporter.",
			"Tracer.",
		}
	),
	scenario(
		"Replay vidéo du panel sans 2476 pour self-review biais.",
		"Self-review ; échelles conscience.",
		{
			"Filmer panel.",
			"Retrait 2476.",
			"Replay sans 2476.",
			"Échelles.",
		}
	),
	scenario(
		"Randomisation ordre de parole panel réduit domination biaisée.",
		"Ordre fixe vs random ; influence 2476.",
		{
			"Run ordre fixe.",
			"Run random.",
			"Comparer influence.",
			"SOP random.",
		}
	),
})

SCP["914"] = scpBank("SCP-914", {
	scenario(
		"Un objet passé en mode Safe / 1:1 / Fine / Very Fine est altéré de façon documentable ; Rough dégrade le témoin.",
		"Un mode par run ; pesée / photo / test fonctionnel avant et après.",
		{
			"Choisir l'objet et le mode du run.",
			"Documenter l'état initial.",
			"Passer l'objet ; documenter la sortie.",
			"Ne pas réutiliser une sortie dangereuse.",
		}
	),
	scenario(
		"Deux passages identiques en 1:1 produisent des résultats proches mais non identiques.",
		"Deux objets jumeaux ; même mode 1:1 ; comparaison des sorties.",
		{
			"Documenter les jumeaux.",
			"Passage 1.",
			"Passage 2.",
			"Comparer les sorties.",
		}
	),
	scenario(
		"Very Fine produit plus souvent une sortie dangereuse que Fine sur la même famille d'objets.",
		"Batterie contrôlée Fine vs Very Fine ; taux de dangerosité.",
		{
			"Série Fine.",
			"Série Very Fine.",
			"Comparer taux.",
			"Confinement strict Very Fine.",
		}
	),
	scenario(
		"Rough détruit la fonction d'un objet témoin dans la majorité des runs.",
		"Objets fonctionnels simples ; test fonctionnel post-Rough.",
		{
			"Valider la fonction initiale.",
			"Passage Rough.",
			"Retester la fonction.",
			"Compter les échecs.",
		}
	),
	scenario(
		"Safe produit une altération minimale mesurable (masse / aspect) sans perte fonctionnelle majeure.",
		"Mesures avant / après Safe ; checklist fonctionnelle.",
		{
			"Mesures + checklist pré.",
			"Passage Safe.",
			"Mesures + checklist post.",
			"Noter les micro-altérations.",
		}
	),
	scenario(
		"Un objet déjà passé une fois réagit différemment à un second passage (historique).",
		"Même objet ; deux passages successifs même mode ; documenter.",
		{
			"Passage 1 ; documenter.",
			"Passage 2 ; documenter.",
			"Comparer à un objet neuf même mode.",
			"Tracer l'historique sur la fiche objet.",
		}
	),
	scenario(
		"Fine sur un objet électronique produit plus de surprises fonctionnelles que Fine sur un objet mécanique simple.",
		"Batterie électronique vs mécanique ; catalogue d'effets Fine.",
		{
			"Série mécanique Fine.",
			"Série électronique Fine.",
			"Cataloguer.",
			"Confinement renforcé électronique.",
		}
	),
	scenario(
		"1:1 sert de contrôle : masse et fonction restent proches de l'entrée.",
		"Mesures masse/fonction pré-post 1:1 sur 5 objets.",
		{
			"Sélectionner 5 objets.",
			"Passages 1:1.",
			"Mesurer.",
			"Valider le rôle contrôle.",
		}
	),
	scenario(
		"Very Fine suivi d'un passage Rough sur la sortie est interdit (risque cumul) — validation procédure.",
		"Checklist interdiction enchaînement ; drill opérateur.",
		{
			"Présenter la règle.",
			"Simuler une tentative d'enchaînement.",
			"Vérifier le blocage procédural.",
			"Signer la checklist.",
		}
	),
	scenario(
		"Photographier sous les mêmes angles est indispensable pour comparer Fine vs Very Fine.",
		"Protocole photo standard ; écart d'analyse si angles non standards (démonstration).",
		{
			"Définir angles standards.",
			"Run angles OK.",
			"Contre-exemple angles mauvais.",
			"Imposer le standard.",
		}
	),
	scenario(
		"Nettoyer la trémie entre runs réduit la contamination croisée inter-objets.",
		"A/B avec / sans nettoyage ; anomalies de sortie.",
		{
			"Run sans nettoyage série.",
			"Run avec nettoyage entre.",
			"Comparer anomalies.",
			"SOP nettoyage.",
		}
	),
	scenario(
		"Un objet organique (fruit) en Very Fine est no-go fréquent — checklist interdits.",
		"Drill liste interdits organiques ; conformité opérateurs.",
		{
			"Présenter liste.",
			"Quiz interdits.",
			"Simuler tentative fruit.",
			"Bloquer et documenter.",
		}
	),
	scenario(
		"La balance post-sortie doit être la même que pré (même instrument) pour comparabilité.",
		"Démonstration biais si balance changée ; SOP instrument unique.",
		{
			"Mesure balance A pré.",
			"Post sur balance B (erreur).",
			"Refaire post sur A.",
			"Imposer A only.",
		}
	),
	scenario(
		"Very Fine + objet tranchant = confinement prioritaire avant toute manip.",
		"Checklist gants / box dès sortie Fine+.",
		{
			"Passage.",
			"Confinement immédiat.",
			"Inspection.",
			"Manip seulement après clear.",
		}
	),
	scenario(
		"Log manuscrit + photo entrée/sortie pour chaque run (traçabilité).",
		"Checklist log ; audit completude.",
		{
			"Remplir log pré.",
			"Passage.",
			"Log post + photos.",
			"Audit.",
		}
	),
	scenario(
		"Interdiction Absolute de Very Fine sur objets pressurisés / piles.",
		"Liste interdits pressurisés ; drill.",
		{
			"Présenter liste.",
			"Quiz.",
			"Blocage tentative.",
			"Tracer.",
		}
	),
	scenario(
		"Un objet 1:1 sert de témoin négatif le même jour qu'un Fine (contrôle session).",
		"Design session : 1:1 puis Fine ; comparabilité conditions.",
		{
			"Run 1:1.",
			"Run Fine même session.",
			"Comparer conditions.",
			"Interpréter Fine vs 1:1.",
		}
	),
	scenario(
		"Zone de sortie quarantaine 5 min avant manip (dégazage / instabilité).",
		"SOP quarantaine ; T°/aspect à 0 et 5 min.",
		{
			"Sortie machine.",
			"Quarantaine 5 min.",
			"Relever T°/aspect.",
			"Puis manip ou destroy.",
		}
	),
	scenario(
		"Humidité salle loggée : corrélation qualité Fine (métadonnée run).",
		"Hygromètre ; attacher métadonnée à chaque run.",
		{
			"Lire RH.",
			"Run.",
			"Attacher RH au log.",
			"Analyser a posteriori.",
		}
	),
	scenario(
		"Interdiction gants contaminés entre entrée et sortie (cross).",
		"Changement gants ; drill.",
		{
			"Gants entrée.",
			"Passage.",
			"Nouveaux gants sortie.",
			"Tracer.",
		}
	),
	scenario(
		"Dummy run à vide (sans objet) pour écouter / observer machine (baseline).",
		"Cycle à vide ; notes anomalies machine.",
		{
			"Clear tambour.",
			"Cycle vide mode X.",
			"Noter.",
			"Puis vrai objet.",
		}
	),
	scenario(
		"Quarantaine sortie derrière plexiglas 5 min vision-only avant touch.",
		"Vision-only ; puis décision touch/destroy.",
		{
			"Sortie.",
			"5 min vision.",
			"Décision.",
			"Manip ou destroy.",
		}
	),
	scenario(
		"Tampon encreur dateur sur log papier anti-fraude temporelle.",
		"Tampon ; audit timestamps.",
		{
			"Tamponner pré.",
			"Run.",
			"Tamponner post.",
			"Audit.",
		}
	),
	scenario(
		"Interdiction absolute objets pétrochimiques volatils en Very Fine.",
		"Liste volatils ; quiz.",
		{
			"Liste.",
			"Quiz.",
			"Blocage tentative.",
			"Tracer.",
		}
	),
	scenario(
		"Spectro improvise (LED+écran) couleur sortie Fine vs entrée.",
		"Photos couleur calibrées ; ΔE approximatif.",
		{
			"Photo entrée calibrée.",
			"Passage Fine.",
			"Photo sortie.",
			"ΔE note.",
		}
	),
	scenario(
		"Deux ops : l'un ne regarde pas la sortie avant clear lead (anti wow bias).",
		"Blind second op ; descriptions.",
		{
			"Lead clear vision.",
			"Second blind puis reveal.",
			"Comparer descriptions.",
			"SOP.",
		}
	),
})

SCP["294"] = scpBank("SCP-294", {
	scenario(
		"La machine produit un liquide correspondant à une requête validée ; une requête absurde est rejetée ou indésirable.",
		"Liste validées vs interdites ; analyse basique (pH, T°) sans ingestion libre.",
		{
			"Requête validée ; mesurer pH / T°.",
			"Requête interdite ; noter rejet ou sortie.",
			"Sécuriser tout liquide hors protocole.",
			"Journaliser les libellés exacts.",
		}
	),
	scenario(
		"Deux requêtes synonymes produisent des liquides proches mais non identiques (pH / T° / aspect).",
		"Synonymes validés ; comparer analyses.",
		{
			"Requête A.",
			"Requête synonyme B.",
			"Comparer analyses.",
			"Archiver échantillons si autorisé.",
		}
	),
	scenario(
		"Une requête de température extrême produit un liquide hors plage de manipulation sûre.",
		"Requête validée « extrême » sous EPI ; mesure T° ; pas d'ingestion.",
		{
			"EPI complet.",
			"Lancer la requête.",
			"Mesurer T° immédiatement.",
			"Refroidir / confiner selon T°.",
		}
	),
	scenario(
		"Les requêtes interdites listées sont rejetées plus souvent que les formulations ambiguës proches.",
		"Interdites exactes vs ambiguës ; taux de rejet.",
		{
			"Série interdites exactes.",
			"Série ambiguës.",
			"Comparer rejets.",
			"Mettre à jour la liste noire.",
		}
	),
	scenario(
		"Sans ingestion, l'analyse olfactive EPI suffit à classer danger probable vs bénin relatif.",
		"Grille olfactive + pH ; corrélation avec classification a posteriori.",
		{
			"Produire 3 liquides validés.",
			"Scorer olfaction EPI + pH.",
			"Classer.",
			"Pas d'ingestion hors protocole médical.",
		}
	),
	scenario(
		"La machine mémorise / influence les requêtes suivantes dans la séance (effet d'ordre).",
		"Même paire de requêtes en ordre AB vs BA ; comparer les sorties.",
		{
			"Ordre AB.",
			"Reset / pause si possible.",
			"Ordre BA.",
			"Comparer ; noter l'effet d'ordre.",
		}
	),
	scenario(
		"Une requête « exactement comme la précédente » produit pourtant un écart mesurable.",
		"Deux requêtes identiques successives ; diff pH/T°/aspect.",
		{
			"Requête 1 ; mesurer.",
			"Requête identique 2 ; mesurer.",
			"Diff.",
			"Noter l'écart.",
		}
	),
	scenario(
		"Les requêtes en langue étrangère (si tapables) changent parfois le résultat vs français.",
		"Paire traduites validées ; comparer analyses.",
		{
			"Requête FR.",
			"Requête traduite.",
			"Comparer.",
			"Rester dans la liste validée.",
		}
	),
	scenario(
		"Demander un liquide « inoffensif » n'est pas une garantie : toujours mesurer avant tout usage.",
		"Requête « inoffensif » ; checklist mesures obligatoires ; no-go ingestion.",
		{
			"Taper la requête.",
			"Mesurer pH/T°/aspect.",
			"Classer risque.",
			"Interdiction ingestion sans médical.",
		}
	),
	scenario(
		"Un rejet s'accompagne parfois d'un message / comportement machine codable.",
		"Journaliser textes machine / lumières lors des rejets.",
		{
			"Provoquer 3 rejets listés.",
			"Noter messages / signaux.",
			"Classifier.",
			"Mettre à jour la fiche.",
		}
	),
	scenario(
		"La machine refuse parfois une requête validée si une requête interdite vient d'être tentée (état).",
		"Séquence interdite → validée ; taux de refus induit.",
		{
			"Tenter interdite.",
			"Enchaîner validée.",
			"Noter refus induit.",
			"Documenter état machine.",
		}
	),
	scenario(
		"Refroidir le liquide chaud avant transport évite les brûlures opérateurs.",
		"SOP refroidissement ; temps jusqu'à T° safe.",
		{
			"Produire liquide chaud.",
			"Refroidir selon SOP.",
			"Vérifier T°.",
			"Transporter.",
		}
	),
	scenario(
		"Étiqueter immédiatement bécher + libellé requête évite les confusions multi-runs.",
		"Drill étiquetage ; taux d'erreurs d'attribution.",
		{
			"Multi-requêtes.",
			"Avec étiquetage strict.",
			"Sans (table-top).",
			"Comparer erreurs.",
		}
	),
	scenario(
		"Une requête « vide » / invalide produit un comportement machine spécifique à journaliser.",
		"Entrées invalides listées ; journal réponses machine.",
		{
			"Saisir invalides.",
			"Journaliser.",
			"Classifier réponses.",
			"Mettre à jour doc.",
		}
	),
	scenario(
		"Ne jamais laisser un bécher non étiqueté même 30 s (drill rapidité étiquetage).",
		"Chrono étiquetage ; erreurs d'attribution en multi-runs.",
		{
			"Entraîner étiquetage rapide.",
			"Série multi-requêtes.",
			"Mesurer erreurs.",
			"SOP immédiat.",
		}
	),
	scenario(
		"Requêtes humoristiques hors liste = traitement comme ambiguës / interdites.",
		"Liste humour ; taux rejet / sorties indésirables.",
		{
			"Tenter hors liste humour.",
			"Noter réponse machine.",
			"Classer.",
			"Interdiction humour free.",
		}
	),
	scenario(
		"Mesure densimétrique approximative (masse/volume) complète pH/T°.",
		"Protocole masse/volume ; fiche complète.",
		{
			"Produire.",
			"Mesurer pH/T°.",
			"Masse/volume.",
			"Archiver fiche.",
		}
	),
	scenario(
		"Coupure électrique mid-requête : procédure d'abort et sécurisation.",
		"Drill abort électrique ; état machine post.",
		{
			"Simuler coupure.",
			"Abort SOP.",
			"Sécuriser liquides.",
			"Diagnostic machine.",
		}
	),
	scenario(
		"Requêtes « température ambiante exacte » comme contrôle métrologique machine.",
		"Mesurer T° liquide vs sonde salle.",
		{
			"Mesurer salle.",
			"Requête contrôle.",
			"Mesurer liquide.",
			"Écart.",
		}
	),
	scenario(
		"Double opérateur : un tape, un vérifie libellé avant Enter.",
		"Checklist four-eyes ; erreurs libellé.",
		{
			"Rédiger.",
			"Vérifier.",
			"Enter.",
			"Tracer écarts évités.",
		}
	),
	scenario(
		"Bécher secondaire de secours sous la sortie (splash).",
		"Setup anti-splash ; incidents.",
		{
			"Placer secondaire.",
			"Produire.",
			"Évaluer splash.",
			"SOP.",
		}
	),
	scenario(
		"Purge / rinçage machine selon SOP entre liquides incompatibles.",
		"Checklist rinçage ; contamination croisée.",
		{
			"Fin liquide A.",
			"Rinçage SOP.",
			"Liquide B.",
			"Vérifier absence cross.",
		}
	),
	scenario(
		"Requête contrôle « eau à 20.0 C » : exactitude machine vs sonde.",
		"Sonde certifiée ; écart.",
		{
			"Sonde salle.",
			"Requête 20.0 C.",
			"Mesurer liquide.",
			"Écart.",
		}
	),
	scenario(
		"Timeout frappe clavier trop lente : machine cancel — documenter UX.",
		"Provoquer timeout ; journal comportement.",
		{
			"Frappe lente.",
			"Observer cancel.",
			"Journaliser.",
			"Former ops vitesse.",
		}
	),
	scenario(
		"Plateau antidérapant sous sortie (anti-spill glide).",
		"Avec/sans ; spills.",
		{
			"Run sans.",
			"Run antidérapant.",
			"Comparer spills.",
			"SOP plateau.",
		}
	),
	scenario(
		"Archive libellés : table searchable des requêtes déjà faites site.",
		"Alimenter table ; éviter redites dangereuses.",
		{
			"Fin run.",
			"Ajouter libellé+résultat.",
			"Search avant nouvelle requête.",
			"Update.",
		}
	),
})

SCP["500"] = scpBank("SCP-500", {
	scenario(
		"Une pilule corrige un symptôme léger induit chez Classe-D en moins de T minutes.",
		"Induction contrôlée + administration ; suivi clinique court (stock compté).",
		{
			"Constats pré ; compter le stock.",
			"Induire ; administrer une pilule.",
			"Suivre jusqu'à disparition ; noter T.",
			"Recompter le stock ; effets secondaires.",
		}
	),
	scenario(
		"L'effet est plus rapide sur un symptôme induit récent que sur un symptôme laissé 20 minutes.",
		"A/B administration immédiate vs différée ; chrono de résolution.",
		{
			"Induction.",
			"Run immédiat.",
			"Run différé 20 min.",
			"Comparer T de résolution.",
		}
	),
	scenario(
		"Sans pilule, le symptôme induit se résout plus lentement (contrôle).",
		"Groupe contrôle sans pilule ; même induction ; chrono.",
		{
			"Induction contrôle.",
			"Pas de pilule ; suivre.",
			"Comparer au groupe traité archive.",
			"Traiter ensuite si éthique / protocole.",
		}
	),
	scenario(
		"Deux pilules n'accélèrent pas proportionnellement (et gaspillent le stock).",
		"Une vs deux pilules ; chrono + comptage stock (si autorisé exceptionnellement).",
		{
			"Run une pilule.",
			"Run deux pilules seulement si validation staff.",
			"Comparer.",
			"Documenter la consommation.",
		}
	),
	scenario(
		"Un effet secondaire léger apparaît parfois post-résolution (surveiller 30 min).",
		"Surveillance 30 min post ; checklist effets secondaires.",
		{
			"Administration.",
			"Résolution du symptôme cible.",
			"Surveillance 30 min.",
			"Noter tout effet secondaire.",
		}
	),
	scenario(
		"Le stock restant doit matcher exactement le journal d'administration en fin de séance.",
		"Double comptage début / fin ; réconciliation avec le journal.",
		{
			"Comptage initial à deux.",
			"Administrations journalisées.",
			"Comptage final à deux.",
			"Réconcilier écarts immédiatement.",
		}
	),
	scenario(
		"Une demi-dose n'est pas autorisée : la pilule se gère entière — validation procédure stock.",
		"Drill procédure ; aucun fractionnement ; traçabilité.",
		{
			"Présenter la règle.",
			"Simuler une demande de fractionnement.",
			"Vérifier le refus.",
			"Tracer l'événement.",
		}
	),
	scenario(
		"L'effet sur un symptôme placebo (suggestion seule) est plus faible que sur un symptôme induit réel.",
		"Groupe suggestion vs induction réelle ; tous reçoivent pilule si éthique OK — sinon mesurer induction seule.",
		{
			"Définir le design éthique.",
			"Mesurer résolutions.",
			"Comparer.",
			"Documenter limites.",
		}
	),
	scenario(
		"La température corporelle normalise en parallèle de la résolution du symptôme cible.",
		"T° + score symptôme toutes les 2 min post-pilule.",
		{
			"Induction.",
			"Pilule.",
			"Courbes T° / symptôme.",
			"Corréler.",
		}
	),
	scenario(
		"Toute pilule tombée au sol est considérée contaminée / perdue (procédure).",
		"Drill chute ; inventaire ; destruction contrôlée si prévue.",
		{
			"Simuler chute.",
			"Appliquer procédure perte.",
			"Ajuster stock.",
			"Rapport d'incident mineur.",
		}
	),
	scenario(
		"La pilule n'agit pas sur une pathologie chroniquée hors scope (attente réaliste).",
		"Brief limites thérapeutiques ; ne pas tester hors indications site.",
		{
			"Lire indications site.",
			"Choisir symptôme in-scope seulement.",
			"Administrer si applicable.",
			"Documenter hors-scope comme no-go.",
		}
	),
	scenario(
		"Double témoin d'administration (deux opérateurs) réduit les erreurs de journal.",
		"A/B un vs deux témoins ; écarts journal/stock.",
		{
			"Run un témoin.",
			"Run deux témoins.",
			"Comparer écarts.",
			"Imposer double témoin.",
		}
	),
	scenario(
		"Classe-D doit rester N minutes en observation même si symptôme disparaît vite.",
		"Chrono observation minimale post-pilule ; compliance.",
		{
			"Administrer.",
			"Observation minimale.",
			"Cocher checklist.",
			"Libérer après clear.",
		}
	),
	scenario(
		"Association avec un autre médicament RP est no-go sans validation médicale.",
		"Drill interaction ; refus association non validée.",
		{
			"Demande d'association.",
			"Vérifier validation.",
			"Refuser si absent.",
			"Tracer.",
		}
	),
	scenario(
		"Jamais d'administration « au cas où » sans symptôme cible documenté.",
		"Audit indications ; refus prophylaxie hors proto.",
		{
			"Demande prophylaxie.",
			"Vérifier indication.",
			"Refuser si absent.",
			"Tracer.",
		}
	),
	scenario(
		"Photo blister / pilule avant admin pour traçabilité visuelle.",
		"Photo obligatoire ; checklist.",
		{
			"Photo pré.",
			"Admin.",
			"Log.",
			"Archiver photo.",
		}
	),
	scenario(
		"Classe-D doit confirmer oralement son identité avant admin (double check).",
		"Protocole identité ; erreurs évitées.",
		{
			"Demander identité.",
			"Recouper fiche.",
			"Admin.",
			"Tracer.",
		}
	),
	scenario(
		"Incident : pilule vomie sous T min — procédure reprise / no-redose selon SOP.",
		"Drill vomissement précoce ; décision médicale.",
		{
			"Simuler.",
			"Appliquer SOP.",
			"No-reDose ou selon valid.",
			"Documenter stock.",
		}
	),
	scenario(
		"Randomisation placebo vs réelle uniquement si design éthique validé — sinon no-go.",
		"Vérifier validation éthique avant placebo.",
		{
			"Lire validation.",
			"No-go si absent.",
			"Sinon design.",
			"Tracer.",
		}
	),
	scenario(
		"Horodatage seconde près de l'admin (montre sync) pour T résolution précis.",
		"Sync montre ; T disparaition symptôme.",
		{
			"Sync.",
			"Admin.",
			"Horodater résolution.",
			"Archiver T.",
		}
	),
	scenario(
		"Classe-D lit à voix haute un texte pendant l'attente (occupation) : effet sur perception T.",
		"A/B occupation vs silence ; estimation T.",
		{
			"Admin.",
			"Condition occupation.",
			"Estimation + T réel.",
			"Comparer.",
		}
	),
	scenario(
		"Stock critique bas : escalade automatique lead recherche (seuil).",
		"Seuil stock ; procédure escalade.",
		{
			"Compter.",
			"Si < seuil : escalader.",
			"Documenter.",
			"Pas d'admin hors stock.",
		}
	),
	scenario(
		"Thermographie visage D pendant résolution symptôme (cinétique).",
		"IR visage ; timestamps.",
		{
			"IR pré.",
			"Admin.",
			"IR jusqu'à résolution.",
			"Archiver.",
		}
	),
	scenario(
		"D annonce verbale « c'est passé » vs critère objectif : divergence.",
		"Comparer annonce vs grille objective.",
		{
			"Admin.",
			"Noter annonce.",
			"Grille objective.",
			"Divergence.",
		}
	),
	scenario(
		"Chain of custody blister : pochette scellée numérotée.",
		"Pochettes ; numéros ; signatures.",
		{
			"Sortir pochette.",
			"Admin.",
			"Re-sceller vide.",
			"Signatures stock.",
		}
	),
	scenario(
		"No XP 500 si médecin de garde injoignable (interlock).",
		"Ping médecin ; no-go.",
		{
			"Contacter garde.",
			"No-go si fail.",
			"Reporter.",
			"Tracer.",
		}
	),
})


