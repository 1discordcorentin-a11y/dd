-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience_protocols_scp_06.lua
-- LD Intranet · banques SCP protocoles (partie 6/6)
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

SCP["701"] = scpBank("SCP-701", {
	scenario(
		"Une représentation partielle déclenche une montée d'agressivité synchronisée chez les spectateurs Classes-D avant l'acte déclencheur théorique.",
		"Lecture / écoute partielle derrière vitre (jamais complète) ; arrêt avant l'acte clé ; grille d'agressivité.",
		{
			"Placer les Classes-D derrière vitre ; baseline.",
			"Diffuser uniquement la portion autorisée.",
			"Scorer l'agressivité ; couper avant l'acte déclencheur.",
			"Évacuer et isoler ; noter tout résidu.",
		}
	),
	scenario(
		"Plus la portion diffusée est longue (sans atteindre l'acte), plus l'agressivité monte.",
		"Deux longueurs autorisées ; scores finaux.",
		{
			"Portion courte ; score.",
			"Portion plus longue autorisée ; score.",
			"Comparer.",
			"Jamais l'acte complet.",
		}
	),
	scenario(
		"Un groupe témoin sans diffusion ne montre pas la même synchronisation agressive.",
		"Exposé vs témoin ; même salle / durée.",
		{
			"Groupe témoin sans diffusion.",
			"Groupe exposé portionnelle.",
			"Comparer synchronisation.",
			"Séparer les groupes ensuite.",
		}
	),
	scenario(
		"L'effet résiduel post-coupure diminue en 15–30 minutes d'isolement.",
		"Scores à T+0 / T+15 / T+30 post-coupure.",
		{
			"Couper la diffusion.",
			"Scorer immédiat.",
			"Scorer 15 et 30 min.",
			"Tracer la décroissance.",
		}
	),
	scenario(
		"Une diffusion audio seule produit un effet plus faible qu'audio+texte/visuel partiel (si applicable).",
		"A/B audio vs multimédia partiel autorisé ; scores.",
		{
			"Run audio.",
			"Run multimédia partiel.",
			"Comparer.",
			"Contrôler l'absence d'acte déclencheur.",
		}
	),
	scenario(
		"Les opérateurs derrière double isolation ne doivent pas montrer la même escalade que les Classes-D exposées.",
		"Grille opérateurs vs Classes-D ; confirmer l'intégrité de l'isolation.",
		{
			"Vérifier isolation.",
			"Diffusion portionnelle.",
			"Scorer D et opérateurs.",
			"Si opérateurs affectés : stop et révision isolation.",
		}
	),
	scenario(
		"Couper net au premier signe de synchronisation chorégraphiée évite le pic d'agressivité.",
		"Critère de coupe précoce vs coupe tardive (toujours avant l'acte) ; scores max.",
		{
			"Définir signe de synchro.",
			"Run coupe précoce.",
			"Run coupe un peu plus tardive (safe).",
			"Comparer scores max.",
		}
	),
	scenario(
		"Les Classes-D exposées évitent ensuite les objets liés à la représentation (aversion).",
		"Choix forcé objet lié vs neutre post-séance.",
		{
			"Exposition portionnelle.",
			"Test de choix.",
			"Noter l'aversion.",
			"Isoler les objets liés.",
		}
	),
	scenario(
		"Un debrief factuel immédiat réduit le résidu plus qu'un silence post-coupe.",
		"A/B debrief vs silence ; scores à T+20.",
		{
			"Coupe.",
			"Condition debrief ou silence.",
			"Score T+20.",
			"Comparer.",
		}
	),
	scenario(
		"La synchronisation apparaît d'abord dans les postures avant les agressions verbales.",
		"Grille posture vs verbale ; ordre d'apparition.",
		{
			"Diffusion portionnelle.",
			"Coder postures.",
			"Coder verbales.",
			"Ordonner l'apparition.",
		}
	),
	scenario(
		"Les Classes-D synchronisent d'abord les respirations / balancements avant l'agressivité.",
		"Grille motrice fine pré-agressivité.",
		{
			"Diffusion portionnelle.",
			"Coder synchronies motrices.",
			"Puis agressivité.",
			"Couper dès synchro motrice si SOP.",
		}
	),
	scenario(
		"Masquer le texte / fermer les yeux sur consigne réduit l'effet pour certains individus.",
		"Consigne yeux fermés vs ouverts ; scores.",
		{
			"Sous-groupe yeux fermés.",
			"Sous-groupe ouverts.",
			"Comparer.",
			"Couper toujours avant acte.",
		}
	),
	scenario(
		"Une portion « prologue » seule produit peu d'effet vs portion proche de l'acte (toujours partielle).",
		"Deux portions autorisées éloignée vs proche ; scores.",
		{
			"Portion éloignée.",
			"Portion proche (safe).",
			"Comparer.",
			"Jamais acte.",
		}
	),
	scenario(
		"Nettoyage de salle post-run inclut retrait de toute copie / support (contamination cognitive).",
		"Checklist supports ; inspection sortie.",
		{
			"Lister supports.",
			"Retirer/copies destroy.",
			"Inspecter salle.",
			"Signer checklist.",
		}
	),
	scenario(
		"Les supports papier doivent être numérotés et retirés un par un (pas de pile libre).",
		"Procédure numérotation ; inspection post.",
		{
			"Numéroter.",
			"Diffuser portion.",
			"Retrait un par un.",
			"Compte final = zéro.",
		}
	),
	scenario(
		"Opérateurs changent toutes les T minutes même si « ça va » (quota cognitif).",
		"Rotation forcée ; scores fixation opérateurs.",
		{
			"Fixer T.",
			"Rotation.",
			"Mesurer fixation.",
			"Tenir quota.",
		}
	),
	scenario(
		"Signal de coupe unique (bouton rouge) connu de tous — drill.",
		"Drill coupe d'urgence ; temps de réaction.",
		{
			"Brief bouton.",
			"Drill.",
			"Mesurer réaction.",
			"Afficher emplacement.",
		}
	),
	scenario(
		"Post-run isolement individuel 10 min avant regroupement (casse synchro résiduelle).",
		"A/B isolement vs regroupement immédiat ; scores résidu.",
		{
			"Coupe.",
			"Isolement 10 min.",
			"Regroupement.",
			"Comparer à archive immédiat.",
		}
	),
	scenario(
		"Portion lue par une voix synthétique vs humaine : effet différent (canal).",
		"A/B TTS vs humain ; scores agressivité (toujours partiel).",
		{
			"Run humain portion.",
			"Run TTS portion.",
			"Comparer.",
			"Couper tôt.",
		}
	),
	scenario(
		"Classes-D avec tâches motrices (empiler cubes) pendant diffusion : charge vs effet.",
		"Avec / sans tâche ; scores.",
		{
			"Run sans tâche.",
			"Run avec tâche.",
			"Comparer.",
			"Couper.",
		}
	),
	scenario(
		"Support unique attaché à un câble antivol (pas de copie qui se balade).",
		"Antivol + compte supports = 1.",
		{
			"Attacher.",
			"Diffuser.",
			"Retirer.",
			"Compte = 1.",
		}
	),
	scenario(
		"Debrief avec questionnaire écrit individuel avant discussion de groupe.",
		"Écrit d'abord ; réduit contagion narrative.",
		{
			"Coupe.",
			"Questionnaire écrit solo.",
			"Puis groupe filtré.",
			"Archiver.",
		}
	),
	scenario(
		"Portion en langue étrangère (si D comprennent) : effet moindre/différent.",
		"A/B langue locale vs étrangère ; scores — portion partielle.",
		{
			"Vérifier compréhension.",
			"Run locale.",
			"Run étrangère.",
			"Comparer.",
		}
	),
	scenario(
		"D dos tournés à l'écran mais audio on : dissociation canaux.",
		"A/B face vs dos+audio ; scores.",
		{
			"Run face portion.",
			"Run dos+audio.",
			"Comparer.",
			"Couper.",
		}
	),
	scenario(
		"Chrono coupe automatique (deadman) si ops freeze.",
		"Timer deadman ; drill.",
		{
			"Armer timer.",
			"Drill freeze ops.",
			"Coupe auto.",
			"Reset.",
		}
	),
	scenario(
		"Post : D écrivent un souvenir « faux » imposé pour écraser résidu narratif (technique).",
		"Technique écriture interférence ; scores résidu.",
		{
			"Coupe.",
			"Écriture interférence.",
			"Scores résidu.",
			"Comparer archive sans.",
		}
	),
})

SCP["1730"] = scpBank("SCP-1730", {
	scenario(
		"Une zone / structure associée produit des lectures EMF / T° / hygrométrie aberrantes et des phénomènes spatio-temporels brefs.",
		"Mesures sur grille ; équipes courtes en rotation ; journal des phénomènes déclarés.",
		{
			"Établir la grille (EMF, T°, hygro).",
			"Rotation d'équipes courtes ; relever chaque point.",
			"Noter tout phénomène (heure, nature).",
			"Comparer à une zone témoin hors structure.",
		}
	),
	scenario(
		"Les anomalies de mesure sont plus fortes au centre de la structure qu'en périphérie.",
		"Grille concentrique ; cartes de chaleur des mesures.",
		{
			"Relevés périphérie.",
			"Relevés centre.",
			"Cartographier.",
			"Limiter le temps au centre.",
		}
	),
	scenario(
		"Les équipes courtes rapportent moins d'effets subjectifs que les équipes longues.",
		"A/B rotation 5 min vs 15 min ; scores subjectifs.",
		{
			"Rotations courtes ; scores.",
			"Rotations longues ; scores.",
			"Comparer.",
			"Adopter la durée la plus sûre.",
		}
	),
	scenario(
		"Un phénomène narratif / mnésique résiduel apparaît parfois après sortie (debrief obligatoire).",
		"Debrief structuré 0 / 30 / 120 min post-sortie.",
		{
			"Sortie d'équipe.",
			"Debrief immédiat.",
			"Debriefs différés.",
			"Signaler tout résidu persistant.",
		}
	),
	scenario(
		"Les instruments se désynchronisent (horloge) plus souvent dans la structure qu'hors structure.",
		"Horloges témoins synchronisées ; dérive mesurée dedans vs dehors.",
		{
			"Sync initiale.",
			"Exposition structure durée fixe.",
			"Mesurer la dérive.",
			"Comparer au contrôle extérieur.",
		}
	),
	scenario(
		"Aucun personnel seul : binômes obligatoires réduisent les disparitions / pertes de contact.",
		"Checklist contacts radio ; politique binôme vs (interdit) solo simulé en table seulement.",
		{
			"Brief binômes + radio.",
			"Parcours grille en binômes.",
			"Vérifier contacts.",
			"Jamais de solo réel ; documenter la règle.",
		}
	),
	scenario(
		"Les piles des appareils se vident plus vite dans la structure (relevés %).",
		"Appareils jumeaux dedans/dehors ; % toutes les 5 min.",
		{
			"Charge 100 % initiale.",
			"Relevés comparatifs.",
			"Comparer pentes.",
			"Sortir avant shutdown.",
		}
	),
	scenario(
		"Un fil d'Ariane physique (corde) + radio réduit les pertes de contact vs radio seule.",
		"Parcours grille avec / sans fil ; incidents de contact.",
		{
			"Run radio seule.",
			"Run radio + fil.",
			"Comparer incidents.",
			"Standardiser le fil.",
		}
	),
	scenario(
		"Les photos prises dans la structure montrent parfois des artefacts non reproduits dehors.",
		"Protocole photo identique dedans/dehors ; catalogue d'artefacts.",
		{
			"Série dehors.",
			"Série dedans.",
			"Comparer artefacts.",
			"Ne pas interpréter hors comité.",
		}
	),
	scenario(
		"Après 3 rotations, un opérateur montre plus de confusions mnésiques qu'après 1 (limite d'exposition).",
		"Tests mnésiques courts post 1 vs post 3 rotations.",
		{
			"Mesurer après 1 rotation.",
			"Mesurer après 3.",
			"Comparer.",
			"Cap de rotations / personne.",
		}
	),
	scenario(
		"Les boussoles dérivent / tournent près de certains points de la grille.",
		"Boussoles aux points EMF élevés ; noter anomalies.",
		{
			"Identifier pics EMF.",
			"Tester boussole.",
			"Documenter.",
			"Ne pas naviguer à la boussole seule.",
		}
	),
	scenario(
		"Un drone / robot (si dispo) survit moins bien qu'un binôme humain court — ou l'inverse à mesurer.",
		"Parcours identique robot vs binôme ; incidents.",
		{
			"Parcours binôme.",
			"Parcours robot si dispo.",
			"Comparer incidents.",
			"Choisir outil selon résultat.",
		}
	),
	scenario(
		"Marquer à la craie les points aberrants crée une carte progressive run après run.",
		"Carte cumulative ; densité de marques.",
		{
			"Run mesures.",
			"Marquer aberrations.",
			"Empiler sur carte.",
			"Mettre à jour zones rouges.",
		}
	),
	scenario(
		"Interdiction formelle des objets personnels (souvenirs) en structure — checklist fouille.",
		"Fouille pré-entrée ; conformité.",
		{
			"Fouille.",
			"Retirer perso.",
			"Entrer.",
			"Fouille sortie + debrief.",
		}
	),
	scenario(
		"Les horloges murales dérivent ; n'utiliser que chrono opérateur sync pré-entrée.",
		"Sync pré ; interdiction horloges murales comme référence.",
		{
			"Sync chronos.",
			"Entrer.",
			"Ne pas lire murales.",
			"Resync sortie.",
		}
	),
	scenario(
		"Binômes reliés par sangle courte réduisent séparation accidentelle.",
		"Avec / sans sangle ; incidents séparation.",
		{
			"Run sans (si autorisé) / archive.",
			"Run sangle.",
			"Comparer.",
			"SOP sangle.",
		}
	),
	scenario(
		"Point de rassemblement externe chronométré post-sortie (accountability).",
		"Appel nominatif ; temps jusqu'à compte plein.",
		{
			"Sortie.",
			"Rassemblement.",
			"Appel.",
			"Investiguer manquant immédiatement.",
		}
	),
	scenario(
		"Interdiction de « juste un selfie » — contamination narrative / distraction.",
		"Brief anti-selfie ; fouille téléphones.",
		{
			"Brief.",
			"Fouille.",
			"Casiers.",
			"Entrer sans téléphone.",
		}
	),
	scenario(
		"Peinture fluorescente sur sol pour retrouver le chemin si désorientation.",
		"Baliser ; test lisibilité post-rotation.",
		{
			"Baliser fluo.",
			"Rotation équipe.",
			"Tester rappel chemin.",
			"Entretenir balises.",
		}
	),
	scenario(
		"Interdiction total de split binôme même « pour gagner du temps ».",
		"Drill anti-split ; sanctions RP.",
		{
			"Brief.",
			"Simuler tentation split.",
			"Refus.",
			"Tracer.",
		}
	),
	scenario(
		"Mesures EMF en double instruments (deux marques) pour écarter biais hardware.",
		"Deux sondes ; corrélation.",
		{
			"Mesurer sonde A.",
			"Sonde B mêmes points.",
			"Corréler.",
			"Écarter outliers.",
		}
	),
	scenario(
		"Après sortie : interdiction immédiat de raconter aux non-exposés (quarantaine narrative courte).",
		"Quarantaine 30 min storytelling ; debrief filtré d'abord.",
		{
			"Sortie.",
			"Quarantaine narrative.",
			"Debrief filtré.",
			"Puis communication contrôlée.",
		}
	),
	scenario(
		"Fil d'Ariane phosphorescent + checkpoints radio chaque 60 s.",
		"Checkpoints ; misses radio.",
		{
			"Baliser filo.",
			"Check 60 s.",
			"Logger misses.",
			"Abort si miss double.",
		}
	),
	scenario(
		"Interdiction total de « explorer un peu plus loin » hors grille.",
		"Grille stricte ; sanctions RP dépassement.",
		{
			"Brief grille.",
			"Run.",
			"Audit GPS/marque.",
			"Débrief dépassements.",
		}
	),
	scenario(
		"Double porte d'entrée : sas de décontamination narrative (silence 60 s).",
		"Silence 60 s sas ; puis debrief.",
		{
			"Sortie structure.",
			"Silence sas 60 s.",
			"Debrief filtré.",
			"Libérer.",
		}
	),
	scenario(
		"Carte papier unique vs copies : une carte maître pour éviter divergences.",
		"Une carte maître ; updates centralisées.",
		{
			"Assigner maître.",
			"Updates sur maître.",
			"Brief copies photo.",
			"Interdire cartes pirates.",
		}
	),
})



