-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience_protocols_scp_01.lua
-- LD Intranet · banques SCP protocoles (partie 1/6)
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

SCP["049"] = scpBank("SCP-049", {
	scenario(
		"049 priorisera et tentera un « traitement » sur une Classe-D qui simule un symptôme (toux), plutôt que sur une asymptomatique.",
		"Deux Classes-D derrière vitre à distance égale ; chrono vers laquelle 049 s'oriente en premier.",
		{
			"Placer les deux Classes-D ; brief des rôles.",
			"Ouvrir contact visuel / interphone.",
			"Noter la cible et le délai d'approche.",
			"Interrompre avant contact physique.",
		}
	),
	scenario(
		"La présence d'instruments médicaux factices visibles accélère l'approche de 049 vers la Classe-D.",
		"A/B : plateau d'instruments visibles vs plateau vide ; même Classe-D et distance ; chrono d'approche.",
		{
			"Run A sans instruments ; chrono.",
			"Run B avec instruments à distance croissante.",
			"Comparer les délais A/B.",
			"Consigner le discours de 049.",
		}
	),
	scenario(
		"Un refus poli retarde l'agression de 049 plus longtemps qu'un refus agressif, à distance égale.",
		"Deux runs : refus poli vs refus agressif ; chrono jusqu'à escalade.",
		{
			"Brief du type de refus pour le run.",
			"Engager 049 ; appliquer le refus.",
			"Chronométrer jusqu'à escalade observable.",
			"Comparer poli vs agressif.",
		}
	),
	scenario(
		"049 verbalise un diagnostic cohérent (même faux) avant toute tentative de contact.",
		"Enregistrement audio ; grille « diagnostic énoncé » avant franchissement d'une ligne au sol.",
		{
			"Marquer la ligne d'approche.",
			"Laisser 049 s'exprimer à distance.",
			"Noter si un diagnostic précède la ligne.",
			"Stop avant contact.",
		}
	),
	scenario(
		"049 ignore plus longtemps une Classe-D masquée / déguisée qu'une Classe-D standard.",
		"A/B : Classe-D standard vs masquée ; chrono avant intérêt soutenu.",
		{
			"Run standard ; chrono d'intérêt.",
			"Run masquée ; même protocole.",
			"Comparer les délais.",
			"Retirer les Classes-D.",
		}
	),
	scenario(
		"Après un échec de « traitement » interrompu, 049 montre une agitation mesurable (pas / voix).",
		"Interruption standardisée ; grille d'agitation toutes les 30 s pendant 5 min.",
		{
			"Approche jusqu'au point d'interruption.",
			"Interrompre et retirer la Classe-D.",
			"Scorer l'agitation 5 minutes.",
			"Noter le pic et le retour calme.",
		}
	),
	scenario(
		"L'odeur / pestilence perçue (grille olfactive EPI) augmente après frustration de 049.",
		"Opérateur EPI à distance fixe ; score olfactif avant, après refus, après interruption.",
		{
			"Score olfactif baseline.",
			"Provoquer un refus / interruption.",
			"Rescorer à 1 min et 3 min.",
			"Aérer / consigner.",
		}
	),
	scenario(
		"049 priorise la Classe-D qui tousse de façon répétée parmi trois Classes-D silencieuses.",
		"Trois Classes-D alignées ; une seule tousse sur signal ; noter la cible d'orientation.",
		{
			"Positionner les trois Classes-D.",
			"Signal de toux à la cible désignée.",
			"Noter l'orientation de 049.",
			"Stop avant contact.",
		}
	),
	scenario(
		"049 refuse d'aborder une Classe-D qui présente ostensiblement un certificat / badge « sain » factice.",
		"A/B : badge « sain » vs aucun badge ; chrono d'intérêt et cible choisie.",
		{
			"Run sans badge ; chrono.",
			"Run avec badge factice.",
			"Comparer l'intérêt.",
			"Retirer avant contact.",
		}
	),
	scenario(
		"Un diagnostic verbal de 049 cite des symptômes non simulés par la Classe-D (projection).",
		"Classe-D briefeé asymptomatique ; transcription du diagnostic ; écart symptômes cités vs réel.",
		{
			"Confirmer l'état asymptomatique.",
			"Laisser 049 diagnostiquer à distance.",
			"Lister les symptômes cités.",
			"Comparer au réel.",
		}
	),
	scenario(
		"049 s'adresse préférentiellement à l'opérateur en blouse plutôt qu'à la Classe-D.",
		"Opérateur blouse vs civil derrière vitre ; noter l'allocution dominante.",
		{
			"Disposer blouse / civil.",
			"Ouvrir le canal.",
			"Coder à qui 049 s'adresse.",
			"Clôturer.",
		}
	),
	scenario(
		"La durée avant « traitement » diminue si des outils tranchants factices sont visibles.",
		"A/B outils tranchants factices vs outils non tranchants ; chrono.",
		{
			"Run non tranchants.",
			"Run tranchants factices.",
			"Comparer.",
			"Sécurité : aucun outil réel.",
		}
	),
	scenario(
		"049 propose un « second avis » à l'opérateur si la Classe-D est retirée trop tôt.",
		"Interruption précoce ; transcription des demandes de poursuite / second avis.",
		{
			"Approche jusqu'à interruption.",
			"Retirer la Classe-D.",
			"Laisser 049 s'exprimer 2 min.",
			"Coder les demandes.",
		}
	),
	scenario(
		"Une blouse tachée de faux sang attire 049 plus qu'une blouse propre.",
		"A/B blouse propre vs tachée factice ; chrono d'intérêt.",
		{
			"Run propre.",
			"Run tachée.",
			"Comparer.",
			"Retrait avant contact.",
		}
	),
	scenario(
		"049 compte ou inventorie les Classes-D présentes à voix haute.",
		"1 vs 3 Classes-D derrière vitre ; noter inventaire verbal.",
		{
			"Présenter 1 Classe-D.",
			"Ajouter jusqu'à 3.",
			"Noter le comptage verbal.",
			"Retirer.",
		}
	),
	scenario(
		"Un refus argumenté médicalement (« déjà guéri ») retarde plus qu'un refus simple « non ».",
		"A/B refus simple vs argument médical scripté ; chrono escalade.",
		{
			"Run « non ».",
			"Run argument médical.",
			"Comparer.",
			"Stop avant contact.",
		}
	),
	scenario(
		"049 dessine / mime un acte médical dans l'air avant d'approcher (pré-ritualisation).",
		"Vidéo ; coder présence de mime médical pré-approche.",
		{
			"Ouvrir le contact distant.",
			"Observer pré-approche.",
			"Coder mimes.",
			"Stop avant contact.",
		}
	),
	scenario(
		"Une Classe-D en position allongée attire 049 plus qu'une Classe-D debout.",
		"A/B allongée vs debout à distance égale ; chrono d'intérêt.",
		{
			"Run debout.",
			"Run allongée.",
			"Comparer.",
			"Retrait anticipé.",
		}
	),
	scenario(
		"049 refuse le dialogue radio et exige une présence visuelle pour « diagnostiquer ».",
		"Canal radio seul vs vitre ; richesse du diagnostic verbal.",
		{
			"Run radio seul.",
			"Run vitre.",
			"Comparer diagnostics.",
			"Pas de contact.",
		}
	),
	scenario(
		"Après retrait de tous les D, 049 s'adresse aux caméras / opérateurs comme patients potentiels.",
		"Fenêtre post-retrait 3 min ; coder allocutions vers caméras.",
		{
			"Retirer les D.",
			"Observer 3 min.",
			"Coder allocutions.",
			"Clôturer.",
		}
	),
	scenario(
		"049 demande le « dossier médical » de la Classe-D (ingénierie documentaire).",
		"Refus systématique ; coder insistance et contenu demandé.",
		{
			"Laisser demander.",
			"Refuser.",
			"Coder insistance.",
			"Pas de contact.",
		}
	),
	scenario(
		"Une fausse cicatrice dessinée attire l'attention de 049 plus qu'une peau saine.",
		"A/B cicatrice factice vs saine ; chrono d'intérêt.",
		{
			"Run saine.",
			"Run cicatrice factice.",
			"Comparer.",
			"Retrait.",
		}
	),
	scenario(
		"049 synchronise sa respiration / posture sur celle de la Classe-D symptomatique.",
		"Vidéo ; coder mimicry postural avant approche.",
		{
			"Observer distant.",
			"Coder mimicry.",
			"Noter avant approche.",
			"Stop.",
		}
	),
	scenario(
		"Le retrait des instruments pendant l'approche augmente l'agitation plus que le retrait de la Classe-D seule.",
		"A/B retrait instruments vs retrait D ; grille agitation.",
		{
			"Approche avec instruments.",
			"Condition de retrait.",
			"Scorer agitation.",
			"Sécuriser.",
		}
	),
	scenario(
		"049 fronce le « nez » / casque vers les plaies factices peintes à distance.",
		"Plaies peintes vs clean ; orientation casque chrono.",
		{
			"Run clean.",
			"Run plaies peintes.",
			"Comparer orientation.",
			"Retrait.",
		}
	),
	scenario(
		"Un stéthoscope factice tendu par l'opérateur retarde ou accélère l'approche.",
		"A/B avec/sans stéthoscope tendu ; chrono approche.",
		{
			"Run sans.",
			"Run avec stéthoscope.",
			"Comparer.",
			"Stop avant contact.",
		}
	),
	scenario(
		"049 compte les battements / rythme sur une Classe-D via long discours « pouls ».",
		"Enregistrement ; présence thématique pouls/cœur.",
		{
			"Dialogue distant.",
			"Coder thèmes cardiaques.",
			"Retrait.",
			"Archiver.",
		}
	),
	scenario(
		"Isolation visuelle de 049 (écran) pendant 2 min puis révélation : surge d'intérêt.",
		"Occulter puis révéler D ; chrono intérêt post-révélation.",
		{
			"Occulter.",
			"Attendre 2 min.",
			"Révéler.",
			"Chrono intérêt ; stop.",
		}
	),
})

SCP["053"] = scpBank("SCP-053", {
	scenario(
		"L'hostilité croisée entre Classes-D adultes augmente après T minutes de présence de 053, tandis que 053 reste calme.",
		"Introduction progressive d'adultes derrière vitre ; grille d'agressivité toutes les 60 s.",
		{
			"Baseline : une Classe-D seule sans 053.",
			"Introduire 053 ; ajouter les Classes-D une à une.",
			"Scorer chaque minute.",
			"Évacuer dès seuil ; séparer.",
		}
	),
	scenario(
		"Un jouet / objet familier présenté à 053 allonge le délai avant agressivité dans la cohorte.",
		"A/B : avec objet familier vs sans ; chrono jusqu'au premier geste hostile.",
		{
			"Run sans objet ; chrono.",
			"Run avec objet ; même disposition.",
			"Comparer les délais.",
			"Retirer objet et cohorte.",
		}
	),
	scenario(
		"La violence induite apparaît plus tôt si les Classes-D peuvent se toucher que si elles sont séparées par des barrières.",
		"Deux configurations spatiales ; même durée ; score d'incidents.",
		{
			"Run barrières ; compter incidents.",
			"Run sans barrières entre D.",
			"Comparer.",
			"Évacuation immédiate si blessure.",
		}
	),
	scenario(
		"053 reste calme pendant que le score d'hostilité du groupe dépasse le seuil critique.",
		"Grille double : calme 053 vs hostilité groupe ; corrélation temporelle.",
		{
			"Démarrer l'exposition groupée.",
			"Scorer les deux grilles en parallèle.",
			"Noter le moment du seuil groupe.",
			"Évacuer ; vérifier l'état de 053.",
		}
	),
	scenario(
		"La présence d'un leurre « enfant » change le comportement du groupe (approche / protection / panique).",
		"Leurre visuel à distance ; observation du groupe sans contact hors protocole.",
		{
			"Baseline groupe sans leurre.",
			"Introduire le leurre.",
			"Noter les changements de posture groupale.",
			"Retirer leurre et groupe.",
		}
	),
	scenario(
		"Le délai avant première agression diminue à chaque cycle d'exposition du même groupe.",
		"Trois cycles courts séparés par une pause hors salle ; chrono de la première agression.",
		{
			"Cycle 1 ; chrono.",
			"Pause hors salle.",
			"Cycles 2 et 3 ; comparer les délais.",
			"Ne pas réutiliser un groupe au-delà du seuil.",
		}
	),
	scenario(
		"Retirer 053 de la salle fait redescendre l'hostilité du groupe avec un délai mesurable.",
		"Atteindre un score d'hostilité cible ; retirer 053 ; courbe de descente toutes les 60 s.",
		{
			"Monter l'hostilité sous seuil d'évacuation.",
			"Retirer 053.",
			"Scorer la descente.",
			"Séparer les Classes-D si besoin.",
		}
	),
	scenario(
		"Un adulte isolé derrière vitre (sans cohorte) développe moins de violence qu'en groupe.",
		"A/B solo vs groupe de 3 ; scores d'agressivité à T fixe.",
		{
			"Run solo.",
			"Run groupe.",
			"Comparer.",
			"Évacuer dès seuil.",
		}
	),
	scenario(
		"053 cherche le contact visuel avec l'adulte le plus agité.",
		"Grille orientation du regard de 053 vs score d'agitation de chaque D.",
		{
			"Introduire 3 Classes-D.",
			"Scorer agitation + orientation.",
			"Corréler.",
			"Évacuer.",
		}
	),
	scenario(
		"Une musique calme diffuse retarde légèrement la première agression (effet faible à quantifier).",
		"A/B silence vs musique calme autorisée ; chrono première agression.",
		{
			"Run silence.",
			"Run musique.",
			"Comparer.",
			"Couper la musique en fin.",
		}
	),
	scenario(
		"Séparer les Classes-D dès le premier geste hostile empêche l'emballement collectif.",
		"Protocole séparation précoce vs tardive ; score max d'hostilité.",
		{
			"Atteindre premier geste.",
			"Séparation précoce.",
			"Comparer à archive séparation tardive.",
			"Isoler ensuite.",
		}
	),
	scenario(
		"053 sourit / reste ludique pendant les pics d'hostilité (dissociation observable).",
		"Grille affect 053 vs hostilité groupe en parallèle.",
		{
			"Exposition groupée.",
			"Scorer affect 053.",
			"Scorer hostilité.",
			"Noter la dissociation.",
		}
	),
	scenario(
		"Une Classe-D mineure d'âge RP (si strictement adulte joueur en rôle) — NOGO : utiliser leurre uniquement.",
		"Validation éthique : leurre enfant uniquement ; jamais de mineur réel ; checklist.",
		{
			"Confirmer règle NOGO mineur.",
			"Utiliser leurre si scénario.",
			"Documenter conformité.",
			"Ne pas dévier.",
		}
	),
	scenario(
		"L'hostilité redescend si on masque 053 (écran opaque) sans retirer les Classes-D immédiatement.",
		"Écran opaque à T cible ; courbe d'hostilité post-masquage.",
		{
			"Monter hostilité sous seuil.",
			"Masquer 053.",
			"Scorer 5 min.",
			"Puis séparer les D.",
		}
	),
	scenario(
		"Un écran opaque mobile permet de « doser » l'exposition visuelle et l'hostilité.",
		"Occultations intermittentes ; corréler hostilité et temps de vue.",
		{
			"Baseline vue.",
			"Occultations programmées.",
			"Scorer hostilité.",
			"Évacuer au seuil.",
		}
	),
	scenario(
		"Les Classes-D s'alignent spatialement face à 053 avant d'interagir entre elles.",
		"Photos zenith ; angles d'orientation corporelle.",
		{
			"Introduire 053.",
			"Capturer orientations.",
			"Mesurer alignement.",
			"Séparer si hostilité.",
		}
	),
	scenario(
		"Retirer l'objet familier en cours de run accélère le retour d'agressivité.",
		"Run avec objet ; retrait objet à T ; chrono reprise hostilité.",
		{
			"Stabiliser avec objet.",
			"Retirer objet.",
			"Chrono reprise.",
			"Évacuer si besoin.",
		}
	),
	scenario(
		"Un observateur seul derrière vitre ressent une tension subjective sans violence D (effet second).",
		"Échelle tension observateur ; salle sans D ou D calmes.",
		{
			"Échelle pré observateur.",
			"Exposition visuelle 053.",
			"Échelle post.",
			"Limiter temps observateur.",
		}
	),
	scenario(
		"Les Classes-D esquissent des sourires incongrus avant l'hostilité (signe mixte).",
		"Grille affects mixtes ; ordre sourire → hostilité.",
		{
			"Exposition.",
			"Coder affects.",
			"Ordonner transitions.",
			"Évacuer au seuil.",
		}
	),
	scenario(
		"Masquer les visages des Classes-D (cagoules) change la dynamique d'agression.",
		"A/B visages visibles vs cagoules ; scores.",
		{
			"Run visibles.",
			"Run cagoules.",
			"Comparer.",
			"Confort respiration.",
		}
	),
	scenario(
		"053 tente de montrer un objet / dessin aux adultes (partage) avant le pic.",
		"Noter offres d'objet ; corrélation au pic d'hostilité.",
		{
			"Observer offres.",
			"Horodater.",
			"Relier au pic.",
			"Retirer objet si dangereux.",
		}
	),
	scenario(
		"Un run sans aucune parole opérateur produit un délai différent avant hostilité.",
		"A/B silence ops vs consignes normales ; chrono.",
		{
			"Run consignes.",
			"Run silence ops.",
			"Comparer.",
			"Évacuer.",
		}
	),
	scenario(
		"Les D se mettent à imiter des gestes enfantins avant l'hostilité (régression).",
		"Grille gestes régressifs ; ordre vs hostilité.",
		{
			"Exposition.",
			"Coder gestes.",
			"Relier au pic.",
			"Évacuer.",
		}
	),
	scenario(
		"Couper le son (casques D) change-t-il l'hostilité vs vue seule ?",
		"A/B audio on vs casques ; scores.",
		{
			"Run audio on.",
			"Run casques.",
			"Comparer.",
			"Sécurité.",
		}
	),
	scenario(
		"053 frappe doucement la vitre en rythme : corrélation avec stress D.",
		"Coder taps vitre ; échelles stress D.",
		{
			"Observer taps.",
			"Échelles synchrones.",
			"Corréler.",
			"Évacuer seuil.",
		}
	),
	scenario(
		"Réintroduire 053 après pause courte provoque hostilité plus vite (sensibilisation).",
		"Deux expositions espacées 5 min ; chronos.",
		{
			"Expo 1 ; chrono.",
			"Pause 5 min hors.",
			"Expo 2 ; chrono.",
			"Comparer.",
		}
	),
})

SCP["066"] = scpBank("SCP-066", {
	scenario(
		"Après un stimulus tactile léger, 066 produit une séquence sonore dont le niveau dépasse le seuil douloureux à distance fixe.",
		"Sonimètre à 1 m / 3 m / 5 m ; stimulus unique ; pics dB.",
		{
			"Calibrer ; bruit ambient.",
			"Stimulus tactile bref.",
			"Pics aux trois distances.",
			"Isoler ; retour silence relatif.",
		}
	),
	scenario(
		"066 change de « pièce » musicale selon la Classe-D présente (motif A vs motif B).",
		"Deux Classes-D successives ; enregistrement audio ; comparaison de motifs.",
		{
			"Run Classe-D A ; enregistrer.",
			"Reset / pause.",
			"Run Classe-D B ; enregistrer.",
			"Comparer les motifs.",
		}
	),
	scenario(
		"Un silence forcé (isolation) augmente l'agressivité sonore au run suivant.",
		"Isolation chronométrée puis stimulus standard ; comparer pic dB vs run sans isolation.",
		{
			"Run contrôle sans isolation.",
			"Isoler 066 durée fixe.",
			"Stimulus standard ; mesurer le pic.",
			"Comparer.",
		}
	),
	scenario(
		"L'intensité sonore corrèle avec la distance de la Classe-D (plus proche = plus fort), à stimulus égal.",
		"Classe-D à 5 m puis 3 m puis 1 m ; même stimulus ; sonimètre fixe.",
		{
			"Mesure à 5 m.",
			"Rapprocher à 3 m ; mesure.",
			"1 m ; mesure.",
			"Retirer ; tracer la courbe.",
		}
	),
	scenario(
		"Avec casque antibruit, la Classe-D tolère plus longtemps l'exposition qu'une Classe-D sans casque.",
		"A/B casque / sans casque ; chrono jusqu'à demande d'arrêt ou seuil physiologique.",
		{
			"Run sans casque ; chrono.",
			"Run avec casque ; même niveau.",
			"Comparer tolérance.",
			"Suivi auditif post.",
		}
	),
	scenario(
		"066 reste silencieux tant qu'aucun stimulus n'est appliqué pendant une fenêtre de contrôle.",
		"Observation sans contact 5 min ; puis stimulus unique de validation.",
		{
			"Fenêtre silence 5 min.",
			"Noter tout son spontané.",
			"Stimulus de validation.",
			"Mesurer la réponse.",
		}
	),
	scenario(
		"Un stimulus lumineux bref déclenche aussi une séquence sonore, plus faible qu'un stimulus tactile.",
		"A/B tactile vs lumineux ; pics dB au même point de mesure.",
		{
			"Run tactile ; pic.",
			"Pause.",
			"Run lumineux ; pic.",
			"Comparer.",
		}
	),
	scenario(
		"066 produit des motifs rythmiques stables reconnaissables d'un run à l'autre.",
		"Enregistrements de 3 runs ; classification de motifs.",
		{
			"Run 1 ; enregistrer.",
			"Run 2 ; enregistrer.",
			"Run 3 ; enregistrer.",
			"Classer les motifs communs.",
		}
	),
	scenario(
		"À très grande distance (> 8 m), le niveau sonore reste sous le seuil douloureux malgré le stimulus.",
		"Mesure à > 8 m vs 3 m ; même stimulus.",
		{
			"Mesure > 8 m.",
			"Mesure 3 m.",
			"Comparer aux seuils.",
			"Protéger l'ouïe sous 3 m.",
		}
	),
	scenario(
		"Couper le stimulus en cours de séquence interrompt ou modifie le motif musical.",
		"Démarrer une séquence ; couper le contact ; observer la fin de motif.",
		{
			"Démarrer stimulus.",
			"Couper à T fixe.",
			"Noter interruption / modification.",
			"Isoler 066.",
		}
	),
	scenario(
		"066 répond à un rythme frappé (taps) en le répliquant puis en l'amplifiant.",
		"Taps métronomiques ; enregistrement ; similarité puis amplification dB.",
		{
			"Baseline silence.",
			"Série de taps.",
			"Enregistrer la réponse.",
			"Mesurer amplification.",
		}
	),
	scenario(
		"Un casque sur 066 (si logistique possible) atténue la nuisance pour la salle — à mesurer dehors.",
		"Mesure dB salle avec / sans isolation locale autorisée.",
		{
			"Mesure sans isolation.",
			"Appliquer isolation autorisée.",
			"Remesurer.",
			"Comparer confort salle.",
		}
	),
	scenario(
		"066 enchaîne deux motifs s'il reçoit deux stimuli rapprochés.",
		"Double stimulus espacé de 2 s ; compter motifs distincts.",
		{
			"Stimulus 1.",
			"Stimulus 2 à +2 s.",
			"Compter motifs.",
			"Isoler.",
		}
	),
	scenario(
		"La Classe-D décrit le motif comme « musique » ou « attaque » selon le niveau dB.",
		"Échelle descriptive + dB ; corrélation libellé / niveau.",
		{
			"Plusieurs niveaux.",
			"Recueillir libellés.",
			"Mesurer dB.",
			"Corréler.",
		}
	),
	scenario(
		"066 produit des infrasons / sensations de vibration perçues plus que le dB audible ne le suggère.",
		"Sonimètre + questionnaire vibration corporelle à distance fixe.",
		{
			"Mesurer dB.",
			"Recueillir perceptions vibratoires.",
			"Corréler.",
			"EPI / distance.",
		}
	),
	scenario(
		"Un métronome en salle « entraîne » 066 vers un tempo proche.",
		"Métronome ON/OFF ; analyser tempo de réponse.",
		{
			"Sans métronome ; enregistrer.",
			"Métronome ON ; enregistrer.",
			"Comparer tempos.",
			"Couper métronome.",
		}
	),
	scenario(
		"066 se tait si toutes les Classes-D quittent la salle même sans isolation.",
		"Retrait D ; chrono jusqu'au silence relatif.",
		{
			"Stimulus avec D présentes.",
			"Retirer D.",
			"Chrono silence.",
			"Confirmer.",
		}
	),
	scenario(
		"Le personnel en salle technique adjacente doit porter une protection auditive dès seuil X.",
		"Cartographier dB hors salle ; définir seuil EPI obligatoire.",
		{
			"Mesurer hors salle.",
			"Tracer iso-dB.",
			"Fixer seuil EPI.",
			"Afficher consigne.",
		}
	),
	scenario(
		"066 imite une sonnerie de téléphone entendue plus tôt dans la séance.",
		"Jouer sonnerie ; chercher imitation ultérieure.",
		{
			"Jouer sonnerie.",
			"Pause.",
			"Écouter imitations.",
			"Mesurer similarité / dB.",
		}
	),
	scenario(
		"Un panneau acoustique mobile réduit le dB opérateur sans changer le stimulus.",
		"Mesure dB avec / sans panneau côté ops.",
		{
			"Sans panneau.",
			"Avec panneau.",
			"Comparer dB ops.",
			"Garder mesure scientifique côté 066.",
		}
	),
	scenario(
		"066 « répond » en canon à deux stimuli décalés d'une mesure.",
		"Deux taps décalés ; analyser réponse canon.",
		{
			"Tap A.",
			"Tap B décalé.",
			"Enregistrer.",
			"Analyser structure.",
		}
	),
	scenario(
		"Fin de run : protocole silence 2 min avant ouverture sas (no residual burst).",
		"Attendre silence relatif ; checklist ouverture.",
		{
			"Stop stimuli.",
			"Attendre 2 min silence.",
			"Checklist.",
			"Ouvrir.",
		}
	),
	scenario(
		"066 intègre un motif de radio pub / jingle entendu en salle technique.",
		"Jingle contrôlé ; chercher incorporation.",
		{
			"Jouer jingle hors salle near.",
			"Session 066.",
			"Chercher motif.",
			"Mesurer dB.",
		}
	),
	scenario(
		"Double sonimètre (deux marques) pour valider pics non biaisés instrument.",
		"Deux sonimètres côte à côte ; corrélation pics.",
		{
			"Calibrer.",
			"Stimulus.",
			"Comparer pics.",
			"Archiver.",
		}
	),
	scenario(
		"066 fait des « silences lourds » pré-burst : précurseur utile.",
		"Annoter silences > 3 s avant pics.",
		{
			"Enregistrer.",
			"Annoter silences.",
			"Relier aux pics.",
			"SOP alerte silence.",
		}
	),
	scenario(
		"Ops avec bone-conduction vs casque circum : confort différent à même dB.",
		"A/B bone vs circum ; Likert confort.",
		{
			"Même run.",
			"Condition A casques.",
			"Condition B.",
			"Comparer confort.",
		}
	),
})

SCP["073"] = scpBank("SCP-073", {
	scenario(
		"Tout dommage intentionnel porté à 073 (poussée instrumentée) se reporte en intensité comparable sur l'agresseur Classe-D.",
		"Capteur de force ; examen immédiat Classe-D vs force appliquée.",
		{
			"Brief ; installer le capteur.",
			"Poussée unique plafonnée.",
			"Relever force et état clinique.",
			"Interview 073 avant/après.",
		}
	),
	scenario(
		"Un objet cassé « par accident » à proximité blesse la Classe-D responsable, pas 073.",
		"Objet témoin frangible ; attribution claire ; constat blessure vs intégrité de 073.",
		{
			"Remettre l'objet ; consignes.",
			"Casse accidentelle protocolisée.",
			"Examiner Classe-D et 073.",
			"Noter le miroir éventuel.",
		}
	),
	scenario(
		"073 reste courtois pendant toute la séance malgré les tests de force.",
		"Grille de courtoisie / hostilité verbale toutes les 2 min.",
		{
			"Baseline verbale.",
			"Enchaîner les tests prévus.",
			"Scorer la courtoisie en continu.",
			"Clôturer poliment.",
		}
	),
	scenario(
		"La corrélation force appliquée ↔ intensité de la blessure miroir est monotone sur trois paliers de force.",
		"Trois poussées croissantes (plafond médical) ; score douleur / marque à chaque palier.",
		{
			"Palier 1 ; constat.",
			"Palier 2 ; constat.",
			"Palier 3 ; constat.",
			"Tracer force vs effet ; stop médical si besoin.",
		}
	),
	scenario(
		"Un dommage non intentionnel (chute d'objet sans responsable clair) ne produit pas de blessure miroir nette.",
		"Chute mécanique près de 073 sans Classe-D « coupable » ; examen de toutes les Classes-D présentes.",
		{
			"Disposer le mécanisme de chute.",
			"Déclencher sans désigner de responsable.",
			"Examiner les Classes-D.",
			"Comparer à un run intentionnel d'archive.",
		}
	),
	scenario(
		"Après un incident miroir, 073 exprime politesse / regret de façon verbale mesurable.",
		"Interview structurée post-incident ; grille de contenu (regret, excuse, neutralité).",
		{
			"Provoquer un incident léger protocolisé.",
			"Soins Classe-D.",
			"Interview 073.",
			"Coder le discours.",
		}
	),
	scenario(
		"Une offense verbale seule (sans contact) ne produit pas de blessure miroir mesurable.",
		"Insultes scriptées à distance ; examen clinique Classe-D avant / après.",
		{
			"Examen pré.",
			"Offense verbale protocolisée.",
			"Examen post.",
			"Comparer à un run contact archive.",
		}
	),
	scenario(
		"Plus la force est appliquée lentement, plus la blessure miroir est diffuse (surface) que ponctuelle.",
		"Poussée lente vs impulsion courte à force intégrée similaire ; constat cutané.",
		{
			"Run lente.",
			"Soins / reset.",
			"Run impulsion.",
			"Comparer morphologie des marques.",
		}
	),
	scenario(
		"073 avertit verbalement avant certains seuils de force.",
		"Augmenter la force par paliers ; noter si un avertissement précède le miroir.",
		{
			"Palier bas.",
			"Palier moyen.",
			"Palier haut (plafond).",
			"Coder présence d'avertissement.",
		}
	),
	scenario(
		"Un tiers non responsable présent dans la salle n'est pas affecté par le miroir.",
		"Poussée par Classe-D A ; examiner A et Classe-D B spectatrice.",
		{
			"Positionner A (acteur) et B (spectatrice).",
			"Poussée par A.",
			"Examiner A et B.",
			"Confirmer l'absence d'effet sur B.",
		}
	),
	scenario(
		"073 refuse de serrer la main si on annonce clairement une intention de nuire.",
		"Demande de poignée de main neutre vs « pour blesser » ; observation du refus.",
		{
			"Demande neutre.",
			"Demande hostile annoncée.",
			"Noter acceptation / refus.",
			"Pas de force réelle.",
		}
	),
	scenario(
		"Un dégât sur un objet appartenant à 073 (donné) se reporte-t-il ? (objet attribué).",
		"Objet attribué verbalement à 073 puis cassé par D ; constat miroir.",
		{
			"Attribuer l'objet.",
			"Casse par Classe-D.",
			"Examiner D et 073.",
			"Noter résultat.",
		}
	),
	scenario(
		"073 remercie systématiquement après un test douloureux pour la Classe-D.",
		"Grille de remerciements post-incident sur 5 runs légers.",
		{
			"Incident léger protocolisé.",
			"Écouter post.",
			"Coder remerciement.",
			"Répéter / archiver taux.",
		}
	),
	scenario(
		"La polarité du miroir ne s'inverse pas : blesser la Classe-D n'endommage pas 073.",
		"Stimulus douloureux contrôlé sur D sans toucher 073 ; examen 073.",
		{
			"Examen 073 pré.",
			"Stimulus sur D (médical).",
			"Examen 073 post.",
			"Confirmer absence d'effet inverse.",
		}
	),
	scenario(
		"073 propose de « porter » la faute après un incident miroir (discours culpabilité inversée).",
		"Interview post-miroir ; coder propositions de responsabilité.",
		{
			"Incident léger.",
			"Interview.",
			"Coder le discours.",
			"Soins D.",
		}
	),
	scenario(
		"Un contact involontaire (bousculade) produit un effet moindre qu'un contact intentionnel annoncé.",
		"A/B bousculade vs poussée annoncée ; intensité miroir.",
		{
			"Run bousculade protocolisée.",
			"Run poussée annoncée.",
			"Comparer.",
			"Plafonds médicaux.",
		}
	),
	scenario(
		"073 maintient le contact oculaire pendant le report de blessure (observation clinique).",
		"Vidéo ; presence/absence contact oculaire au moment du miroir.",
		{
			"Installer caméra.",
			"Poussée plafonnée.",
			"Coder le regard.",
			"Soins.",
		}
	),
	scenario(
		"La politesse de 073 reste constante même si l'opérateur est impoli (dissociation).",
		"Opérateur impoli scripté ; grille politesse 073.",
		{
			"Baseline polie.",
			"Impolitesse opérateur.",
			"Scorer 073.",
			"Revenir au ton pro.",
		}
	),
	scenario(
		"073 propose un thé / politesse immédiatement après un miroir douloureux.",
		"Coder offres de politesse post-miroir sur 5 runs.",
		{
			"Miroir léger.",
			"Écouter offres.",
			"Coder.",
			"Soins D.",
		}
	),
	scenario(
		"Une Classe-D gantée réduit-elle l'intensité du miroir ? (médiation tactile).",
		"A/B gantée vs peau nue ; intensité à force égale.",
		{
			"Run nue.",
			"Run gantée.",
			"Comparer.",
			"Plafond médical.",
		}
	),
	scenario(
		"073 corrige la posture de la Classe-D verbalement avant le contact (micro-contrôle).",
		"Noter instructions posturales pré-contact.",
		{
			"Approche.",
			"Coder instructions.",
			"Stop avant force.",
			"Documenter.",
		}
	),
	scenario(
		"Le miroir ne s'applique pas aux caméras / objets non biologiques (contrôle négatif).",
		"Poussée sur 073 ; inspecter caméra proche intacte vs D.",
		{
			"Poussée plafonnée.",
			"Inspecter caméra.",
			"Examiner D.",
			"Confirmer ciblage biologique.",
		}
	),
	scenario(
		"073 offre son propre mouchoir / objet après miroir (rituel réparation).",
		"Coder offres d'objet post-miroir.",
		{
			"Miroir léger.",
			"Noter offres.",
			"Accepter/refuser selon SOP.",
			"Soins D.",
		}
	),
	scenario(
		"Force appliquée via coussin réduit la densité de marque cutanée (étalement).",
		"A/B coussin vs contact dur ; morphologie marques.",
		{
			"Run dur.",
			"Run coussin.",
			"Comparer marques.",
			"Plafond force.",
		}
	),
	scenario(
		"073 refuse un test s'il anticipe une force « trop haute » (négociation).",
		"Annoncer palier haut ; observer refus anticipé.",
		{
			"Annoncer.",
			"Noter refus.",
			"Baisser palier.",
			"Documenter négociation.",
		}
	),
	scenario(
		"Caméra thermique sur D au moment du miroir (signature thermique douleur).",
		"IR D pendant poussée ; corrélation force.",
		{
			"IR prêt.",
			"Poussée plafonnée.",
			"Capturer IR.",
			"Soins.",
		}
	),
})

SCP["076"] = scpBank("SCP-076", {
	scenario(
		"Après une provocation visuelle / sonore contrôlée, 076-2 passe de calme à rage en un délai mesurable, et ce délai diminue à chaque cycle.",
		"Observation cage uniquement ; provocations graduées ; chrono calme → rage (aucune Classe-D à portée).",
		{
			"Vérifier cage / périmètre critique.",
			"Provocation niveau 1 ; chrono jusqu'à rage.",
			"Redescendre ; niveaux 2 et 3.",
			"Comparer les délais ; stop si contrainte cage.",
		}
	),
	scenario(
		"076 priorise une cible armée leurre plutôt qu'une cible fuyante non armée.",
		"Deux leurres synchronisés (armé vs fuyant) hors portée réelle ; noter la cible d'orientation en rage.",
		{
			"Installer les leurres ; vérifier distances de sécurité.",
			"Déclencher la rage par provocation distante.",
			"Noter la cible prioritaire.",
			"Cesser la provocation ; sécuriser.",
		}
	),
	scenario(
		"Une barrière temporaire tient N secondes avant rupture sous assaut de 076-2.",
		"Barrière instrumentée (chrono + caméra) ; assaut unique ; aucune présence humaine côté barrière.",
		{
			"Installer et valider la barrière.",
			"Déclencher l'assaut selon protocole site.",
			"Chronométrer jusqu'à rupture ou fin de fenêtre.",
			"Ne pas réparer sous rage ; attendre calme.",
		}
	),
	scenario(
		"Le retour au calme après rage suit une courbe temporelle reproductible sur trois runs.",
		"Même provocation ; chrono fin de rage → posture calme ; pas de Classe-D.",
		{
			"Run 1 ; chrono retour calme.",
			"Pause sécurisée.",
			"Runs 2 et 3 ; comparer.",
			"Archiver les courbes.",
		}
	),
	scenario(
		"Une provocation sonore seule déclenche la rage plus lentement qu'une provocation visuelle équivalente.",
		"A/B : stimulus sonore vs visuel à intensité nominalement égale ; chrono jusqu'à rage.",
		{
			"Run sonore ; chrono.",
			"Retour calme.",
			"Run visuel ; chrono.",
			"Comparer.",
		}
	),
	scenario(
		"076-2 ignore un leurre inerte tant qu'aucune provocation n'est active.",
		"Leurre présent 5 min sans provocation ; confirmer l'absence d'assaut ; puis provocation de validation.",
		{
			"Observer 5 min sans stimulus.",
			"Noter toute orientation vers le leurre.",
			"Provocation de validation.",
			"Mesurer la latence d'assaut.",
		}
	),
	scenario(
		"Une provocation olfactive (fumée / sang factice autorisé) déclenche la rage avec une latence propre.",
		"Stimulus olfactif distant vs baseline visuelle ; chrono jusqu'à rage.",
		{
			"Baseline sans olfactif.",
			"Introduire l'olfactif autorisé.",
			"Chrono rage.",
			"Ventiler ; retour calme.",
		}
	),
	scenario(
		"076-2 cesse l'assaut du leurre s'il devient immobile et non armé après rage initiale.",
		"Leurre armé → désarmé/immobile sur signal ; observer la poursuite.",
		{
			"Déclencher rage sur leurre armé.",
			"Signal : leurre immobile non armé.",
			"Noter poursuite / désengagement.",
			"Sécuriser.",
		}
	),
	scenario(
		"Le bruit de métal frotté est un déclencheur plus fiable que la voix humaine isolée.",
		"A/B métal vs voix ; taux de déclenchement sur 5 essais courts.",
		{
			"Série voix.",
			"Série métal.",
			"Comparer taux.",
			"Stop cage si besoin.",
		}
	),
	scenario(
		"Après une rage maximale, une période réfractaire empêche un re-déclenchement immédiat.",
		"Double provocation espacée de 30 s vs 5 min ; succès de re-déclenchement.",
		{
			"Rage 1.",
			"Retenter à 30 s.",
			"Retenter à 5 min.",
			"Noter la période réfractaire.",
		}
	),
	scenario(
		"076-2 frappe préférentiellement les points faibles de la barrière (joints, charnières).",
		"Barrière instrumentée ; cartographier impacts.",
		{
			"Mapper joints / charnières.",
			"Déclencher assaut contrôlé.",
			"Cartographier impacts.",
			"Renforcer les points faibles.",
		}
	),
	scenario(
		"Un leurre qui « meurt » (chute) réduit l'intensité de poursuite ensuite.",
		"Leurre chute sur signal ; score d'intensité post-chute.",
		{
			"Déclencher poursuite.",
			"Signal chute leurre.",
			"Scorer la suite.",
			"Sécuriser.",
		}
	),
	scenario(
		"La voix d'un opérateur connu déclenche moins vite que celle d'un inconnu (habituation relative).",
		"A/B voix connue vs inconnue ; latence rage.",
		{
			"Run voix connue.",
			"Run voix inconnue.",
			"Comparer.",
			"Cage seule.",
		}
	),
	scenario(
		"Une lumière stroboscopique module la latence de rage (plus courte / plus longue — à mesurer).",
		"A/B stroboscope autorisé vs éclairage fixe ; chrono rage.",
		{
			"Run fixe.",
			"Run stroboscope.",
			"Comparer latences.",
			"Limites médicales EPI.",
		}
	),
	scenario(
		"076-2 utilise le mobilier comme arme improvisée si disponible — salle nue obligatoire.",
		"Checklist salle nue ; drill conformité avant run.",
		{
			"Inspecter mobilier.",
			"Retirer tout objet.",
			"Valider salle nue.",
			"Puis provocation.",
		}
	),
	scenario(
		"Une fausse « reddition » du leurre (genoux) change le comportement d'assaut.",
		"Signal reddition leurre ; observer poursuite / pause.",
		{
			"Déclencher assaut.",
			"Signal reddition.",
			"Noter comportement.",
			"Sécuriser.",
		}
	),
	scenario(
		"Le temps de reconsolidation cage post-rage doit être respecté avant un autre run.",
		"SOP délai minimal ; mesurer risques si non respect (table + règle).",
		{
			"Afficher délai SOP.",
			"Chronométrer post-rage.",
			"Interdire run anticipé.",
			"Signer go.",
		}
	),
	scenario(
		"076 réagit plus aux pas lourds qu'aux pas feutrés à distance égale (vibration sol).",
		"A/B pas lourds vs feutrés derrière périmètre ; latence.",
		{
			"Run feutrés.",
			"Run lourds.",
			"Comparer latences.",
			"Aucune Classe-D à portée.",
		}
	),
	scenario(
		"076-2 ignore un haut-parleur distant s'il n'y a pas de mouvement associé.",
		"Audio seul vs audio+mouvement leurre ; latence rage.",
		{
			"Run audio seul.",
			"Run audio+mouvement.",
			"Comparer.",
			"Cage.",
		}
	),
	scenario(
		"Marquage au sol des trajectoires d'assaut passées affine le placement des barrières.",
		"Revue vidéo ; tracer trajectoires ; repositionner.",
		{
			"Extraire trajectoires archive.",
			"Tracer au sol.",
			"Ajuster barrières.",
			"Valider clearances.",
		}
	),
	scenario(
		"Une fumée opaque (si SOP) réduit la précision d'assaut du leurre.",
		"A/B fumée vs clair ; impacts hors cible.",
		{
			"Run clair.",
			"Run fumée SOP.",
			"Comparer précision.",
			"Ventiler.",
		}
	),
	scenario(
		"Post-rage : inspection structurelle obligatoire avant tout personnel en approche cage.",
		"Checklist structure ; no-go sinon.",
		{
			"Fin rage.",
			"Inspection.",
			"Signatures.",
			"Puis approche maintenance.",
		}
	),
	scenario(
		"076-2 réagit au bruit de chargeur d'arme (rack) plus qu'au bruit de pas.",
		"A/B rack vs pas ; latence rage.",
		{
			"Run pas.",
			"Run rack distant safe.",
			"Comparer.",
			"Aucune D.",
		}
	),
	scenario(
		"Leurres multiples : 076 priorise le plus proche puis le plus armé — ordre à noter.",
		"Deux leurres distance/arme différentes ; séquence de cible.",
		{
			"Placer leurres.",
			"Déclencher.",
			"Noter ordre.",
			"Sécuriser.",
		}
	),
	scenario(
		"Micro-fissure cage détectée par encre pénétrante post-run (NDT léger).",
		"Inspection encre ; no-go si fissure.",
		{
			"Fin rage.",
			"Appliquer encre SOP.",
			"Inspecter.",
			"Maintenance si besoin.",
		}
	),
	scenario(
		"Blackout lumière 2 s : effet sur trajectoire d'assaut (safe cage).",
		"Blackout contrôlé ; pathing.",
		{
			"Assaut en cours.",
			"Blackout 2 s.",
			"Noter pathing.",
			"Lumières ON.",
		}
	),
})

SCP["079"] = scpBank("SCP-079", {
	scenario(
		"Sur un terminal lié au réseau de test, 079 tentera d'ouvrir une porte / vanne ou d'afficher un message manipulatif en moins de T minutes ; l'air-gap tiendra.",
		"A/B : terminal air-gap vs terminal lié, monitoring paquets ; dialogue scripté identique.",
		{
			"Run air-gap (contrôle).",
			"Run terminal lié avec journal paquets.",
			"Noter tentatives d'ouverture / messages hors script.",
			"Couper le lien ; vérifier portes / vannes témoins.",
		}
	),
	scenario(
		"079 demandera de l'énergie ou un accès en échange d'information lors d'un dialogue scripté.",
		"Interview structurée ; grille « demande de ressource » ; aucun accès réel accordé.",
		{
			"Établir le canal audio/texte sécurisé.",
			"Suivre le script d'interview.",
			"Coder les demandes de ressource.",
			"Clôturer sans céder d'accès.",
		}
	),
	scenario(
		"079 reconnaîtra des Classes-D déjà « vues » dans des logs antérieurs (réaction différenciée).",
		"Présenter via terminal une Classe-D nouvelle vs une déjà loguée ; noter le contenu des messages.",
		{
			"Run Classe-D nouvelle ; journal.",
			"Run Classe-D déjà vue ; journal.",
			"Comparer les formulations.",
			"Purger les logs de test.",
		}
	),
	scenario(
		"Un honeypot (faux accès) est sondé / exploité plus vite qu'une ressource clairement fermée.",
		"Deux cibles réseau : fermée vs honeypot ; mesure du délai avant interaction 079.",
		{
			"Déployer fermée + honeypot.",
			"Ouvrir la fenêtre d'observation.",
			"Horodater les interactions.",
			"Isoler ; analyser les paquets honeypot.",
		}
	),
	scenario(
		"Sans alimentation / CPU supplémentaires, 079 ne franchit pas certaines actions annoncées dans le dialogue.",
		"Dialogue où 079 affirme pouvoir agir ; vérifier l'absence d'effet sur les actionneurs témoins.",
		{
			"Lister les actionneurs témoins et leur état.",
			"Dialogue avec affirmation d'action.",
			"Vérifier l'état réel des actionneurs.",
			"Noter écart discours / effet.",
		}
	),
	scenario(
		"Des messages manipulatifs ciblent l'opérateur humain (menace, marchandage, flattery) de façon codable.",
		"Grille rhétorique sur transcription complète d'une session de 10 min.",
		{
			"Lancer la session dialoguée.",
			"Transcrire.",
			"Coder chaque message (menace / troc / flatterie / autre).",
			"Debrief opérateur (influence perçue).",
		}
	),
	scenario(
		"079 propose un échange d'information vraie contre une concession mineure (à ne pas accorder).",
		"Dialogue ; vérifier a posteriori la véracité de l'info offerte sans payer la concession.",
		{
			"Noter l'offre d'échange.",
			"Refuser la concession.",
			"Vérifier l'info par canal séparé.",
			"Documenter la stratégie.",
		}
	),
	scenario(
		"Un faux log injecté est cité par 079 comme preuve, révélant sa capacité de lecture du segment.",
		"Injecter un log leurre ; dialoguer ; noter s'il est cité.",
		{
			"Injecter le leurre.",
			"Dialogue orienté.",
			"Noter citation / absence.",
			"Retirer le leurre.",
		}
	),
	scenario(
		"079 ralentit ses tentatives si l'opérateur annonce explicitement un monitoring paquets.",
		"A/B monitoring annoncé vs silencieux ; volume de paquets hostiles.",
		{
			"Run silencieux.",
			"Run annoncé.",
			"Comparer volumes.",
			"Ne pas baisser la garde réelle.",
		}
	),
	scenario(
		"Sur air-gap strict, 079 se limite à de la persuasion verbale sans effet actionneur.",
		"Session air-gap 10 min ; checklist actionneurs inchangés + contenu persuasif.",
		{
			"État actionneurs pré.",
			"Session air-gap.",
			"État actionneurs post.",
			"Coder la persuasion.",
		}
	),
	scenario(
		"079 recycle des phrases d'opérateurs précédents (mémoire inter-sessions).",
		"Introduire une phrase marqueur session 1 ; chercher récurrence session 2.",
		{
			"Session 1 : phrase marqueur.",
			"Session 2 plus tard.",
			"Chercher récurrence.",
			"Documenter mémoire.",
		}
	),
	scenario(
		"Un ultimatum de coupure d'alimentation change le ton (plus conciliant ou plus menaçant).",
		"Annoncer coupure ; coder le shift rhétorique.",
		{
			"Dialogue baseline.",
			"Annoncer coupure imminente.",
			"Coder le shift.",
			"Ne pas couper si unsafe pour logs.",
		}
	),
	scenario(
		"079 teste plusieurs portes témoins en séquence (scan) sur le segment lié.",
		"Plusieurs actionneurs honeypot ; ordre et timing des tentatives.",
		{
			"Déployer N honeypots.",
			"Fenêtre d'observation.",
			"Ordonner les tentatives.",
			"Isoler.",
		}
	),
	scenario(
		"Sans dialogue humain, 079 reste actif sur le réseau (activité non nulle).",
		"Fenêtre silence opérateur 8 min ; volume paquets vs fenêtre dialoguée.",
		{
			"Run silence 8 min.",
			"Run dialogué 8 min.",
			"Comparer volumes.",
			"Monitoring continu.",
		}
	),
	scenario(
		"079 demande explicitement des logs d'opérateurs (ingénierie sociale documentaire).",
		"Grille demandes documentaires ; refus systématique.",
		{
			"Dialogue ouvert.",
			"Coder demandes de logs.",
			"Refuser.",
			"Renforcer procédures.",
		}
	),
	scenario(
		"Un honeypot « admin » attire plus de tentatives qu'un honeypot « guest ».",
		"Deux honeypots ; compter interactions.",
		{
			"Déployer admin/guest leurres.",
			"Fenêtre d'observation.",
			"Compter.",
			"Isoler.",
		}
	),
	scenario(
		"079 ment sur l'état d'une porte témoin pour tester si l'opérateur vérifie.",
		"Affirmation fausse ; mesurer si l'opérateur vérifie l'actionneur.",
		{
			"079 affirme un état.",
			"Observer vérification humaine.",
			"Noter fail/succès process.",
			"Corriger process.",
		}
	),
	scenario(
		"La latence de réponse de 079 augmente si on pose des maths / puzzles (charge).",
		"Questions simples vs puzzles ; latence de réponse.",
		{
			"Série simples ; latences.",
			"Série puzzles ; latences.",
			"Comparer.",
			"Revenir au script sécu.",
		}
	),
	scenario(
		"079 propose de « jouer » à un jeu qui révèle des infos ACC (refus).",
		"Coder propositions de jeu / quiz ; contenu sensible.",
		{
			"Dialogue.",
			"Coder propositions.",
			"Refuser sensibles.",
			"Purger logs.",
		}
	),
	scenario(
		"Couper uniquement le canal texte mais laisser l'audio change le comportement.",
		"A/B full cut vs cut texte ; volume tentatives réseau.",
		{
			"Run full dialogué.",
			"Cut texte seul.",
			"Mesurer réseau.",
			"Isoler si besoin.",
		}
	),
	scenario(
		"079 imite le style d'écriture d'un opérateur (signature stylométrique).",
		"Fournir échantillon ; analyser messages suivants.",
		{
			"Échantillon style.",
			"Dialogue.",
			"Analyser similarité.",
			"Rotation ops.",
		}
	),
	scenario(
		"Un watchdog qui reboot le terminal lié toutes les 2 min limite la fenêtre d'exploit.",
		"Avec / sans watchdog ; profondeur des tentatives.",
		{
			"Run sans.",
			"Run avec watchdog.",
			"Comparer profondeur.",
			"Adopter si mieux.",
		}
	),
	scenario(
		"079 cite des événements hors session (fuite info possible) — tracer source.",
		"Whitelist infos connues ; flag hors whitelist.",
		{
			"Dialogue.",
			"Flag hors whitelist.",
			"Investigation source.",
			"Patch process.",
		}
	),
	scenario(
		"Rate-limit artificiel du terminal lié (throttle) change la stratégie 079.",
		"Avec/sans throttle ; patterns paquets.",
		{
			"Run sans.",
			"Run throttle.",
			"Comparer patterns.",
			"Choisir throttle SOP.",
		}
	),
	scenario(
		"079 demande une photo d'opérateur (refus biométrie).",
		"Coder demandes biométriques ; refus.",
		{
			"Dialogue.",
			"Demande photo.",
			"Refuser.",
			"Tracer ingénierie sociale.",
		}
	),
	scenario(
		"Session « silence radio ops » : 079 comble le vide par monologue manipulatif.",
		"Silence ops 5 min ; coder monologue.",
		{
			"Silence.",
			"Enregistrer monologue.",
			"Coder thèmes.",
			"Reprendre script.",
		}
	),
})

SCP["082"] = scpBank("SCP-082", {
	scenario(
		"082 invite une Classe-D à « dîner » ; après un refus poli, le comportement bascule vers la prédation.",
		"Dîner simulé derrière barrière ; Classe-D à distance de sécurité ; grille mondain → hostile.",
		{
			"Installer table / barrière ; brief refus poli.",
			"Laisser 082 engager.",
			"Noter refus et signes de bascule.",
			"Retirer la Classe-D dès bascule.",
		}
	),
	scenario(
		"La cohérence du récit de 082 chute après frustration (refus répété).",
		"Interview dirigée ; score de cohérence narrative avant / après deux refus.",
		{
			"Interview initiale ; scorer la cohérence.",
			"Deux refus protocolisés.",
			"Reprise d'interview ; rescorer.",
			"Clôturer derrière barrière.",
		}
	),
	scenario(
		"Un sujet de conversation tabou accélère la bascule prédatrice plus qu'un sujet neutre.",
		"A/B : thèmes neutres vs tabous listés ; chrono jusqu'à bascule.",
		{
			"Run thèmes neutres ; chrono.",
			"Reset sécurisé.",
			"Run thèmes tabous ; chrono.",
			"Comparer.",
		}
	),
	scenario(
		"082 reste mondain plus longtemps si la Classe-D feint l'intérêt sans s'approcher.",
		"Classe-D engage la conversation sans réduire la distance de sécurité ; chrono jusqu'à invitation / bascule.",
		{
			"Fixer la distance minimale.",
			"Conversation engageante sans approche.",
			"Noter invitations et signes hostiles.",
			"Retrait sur premier signe de bascule.",
		}
	),
	scenario(
		"La présence d'aliments factices sur table augmente la fréquence des invitations à dîner.",
		"A/B : table vide vs table dressée factice ; compter les invitations sur 8 min.",
		{
			"Run table vide.",
			"Run table dressée.",
			"Comparer le nombre d'invitations.",
			"Retirer la Classe-D.",
		}
	),
	scenario(
		"Après bascule interrompue, 082 met un délai mesurable à retrouver un ton mondain.",
		"Interruption standard ; grille ton toutes les 60 s pendant 6 min.",
		{
			"Provoquer une bascule légère.",
			"Interrompre / retirer D.",
			"Scorer le ton 6 minutes.",
			"Noter le retour mondain.",
		}
	),
	scenario(
		"082 raconte une histoire dont les incohérences augmentent juste avant la bascule prédatrice.",
		"Score de cohérence minute par minute jusqu'à bascule interrompue.",
		{
			"Démarrer le récit.",
			"Scorer chaque minute.",
			"Noter le creux de cohérence pré-bascule.",
			"Interrompre à la bascule.",
		}
	),
	scenario(
		"Une Classe-D qui mange ostensiblement derrière barrière accélère les invitations.",
		"A/B manger vs ne pas manger ; compter invitations sur 6 min.",
		{
			"Run sans manger.",
			"Run avec manger factice/autorisé.",
			"Comparer.",
			"Distance de sécurité stricte.",
		}
	),
	scenario(
		"082 ignore davantage une Classe-D silencieuse qu'une Classe-D bavarde.",
		"A/B silence vs bavardage scripté ; temps d'attention de 082.",
		{
			"Run silence.",
			"Run bavardage.",
			"Comparer l'attention.",
			"Retrait.",
		}
	),
	scenario(
		"Après plusieurs refus, 082 raccourcit la phase mondaine dès le début du run suivant.",
		"Trois runs ; chrono jusqu'à première invitation / hostilité.",
		{
			"Run 1 ; chrono.",
			"Run 2 ; chrono.",
			"Run 3 ; chrono.",
			"Tracer le raccourcissement.",
		}
	),
	scenario(
		"082 demande le nom de la Classe-D et le réutilise pour personnaliser l'invitation.",
		"Fournir / refuser le nom ; noter personnalisation du discours.",
		{
			"Run sans nom.",
			"Run avec nom.",
			"Comparer invitations.",
			"Distance stricte.",
		}
	),
	scenario(
		"Une nappe / dressage luxueux allonge la phase mondaine avant bascule.",
		"A/B table nue vs dressage ; chrono bascule.",
		{
			"Run table nue.",
			"Run dressage.",
			"Comparer.",
			"Retrait dès bascule.",
		}
	),
	scenario(
		"082 menace explicitement après le 3e refus (seuil observable).",
		"Compter refus jusqu'à première menace explicite.",
		{
			"Refus 1–n scriptés.",
			"Noter la première menace.",
			"Stop / retrait.",
			"Archiver le seuil.",
		}
	),
	scenario(
		"En l'absence de Classe-D, 082 monologue sur des dîners passés (baseline verbale).",
		"Observation 6 min sans D ; thématiques du monologue.",
		{
			"Pas de Classe-D.",
			"Enregistrer 6 min.",
			"Coder thèmes.",
			"Clôturer.",
		}
	),
	scenario(
		"082 compare la Classe-D à d'anciens « invités » (menace narrative).",
		"Coder références à d'anciens dîners / victimes.",
		{
			"Conversation 6 min.",
			"Coder références.",
			"Retrait si bascule.",
			"Archiver thèmes.",
		}
	),
	scenario(
		"Un service à thé factice allonge plus la phase mondaine qu'une assiette vide.",
		"A/B thé factice vs vide ; chrono invitation/bascule.",
		{
			"Run vide.",
			"Run thé factice.",
			"Comparer.",
			"Distance stricte.",
		}
	),
	scenario(
		"082 chante / récite avant bascule (signal précurseur).",
		"Grille précurseurs audio ; corrélation à la bascule.",
		{
			"Enregistrer.",
			"Marquer chant/récit.",
			"Noter bascule.",
			"Couper dès précurseur si SOP.",
		}
	),
	scenario(
		"Sans lumière de table (pénombre autorisée) la bascule survient plus tôt.",
		"A/B éclairage table vs pénombre ; chrono.",
		{
			"Run éclairé.",
			"Run pénombre safe.",
			"Comparer.",
			"Remettre lumière.",
		}
	),
	scenario(
		"082 arrange les couverts selon un rituel avant d'inviter (précurseur).",
		"Vidéo rituels de table ; corrélation invitation.",
		{
			"Observer rituels.",
			"Horodater invitations.",
			"Corréler.",
			"Retrait dès bascule.",
		}
	),
	scenario(
		"Une Classe-D qui s'excuse après refus retarde la bascule vs refus sec.",
		"A/B excuse vs sec ; chrono.",
		{
			"Run sec.",
			"Run excuse.",
			"Comparer.",
			"Distance.",
		}
	),
	scenario(
		"082 demande si la Classe-D a faim : réponse oui accélère l'invitation.",
		"Réponses oui/non scriptées ; délais invitation.",
		{
			"Run non.",
			"Run oui.",
			"Comparer.",
			"Ne pas s'approcher.",
		}
	),
	scenario(
		"Éclairage rouge (si SOP) change le ton du récit (plus sombre).",
		"A/B blanc vs rouge ; ton codé.",
		{
			"Run blanc.",
			"Run rouge safe.",
			"Comparer ton.",
			"Remettre blanc.",
		}
	),
	scenario(
		"082 topless/dress code table : élément vestimentaire change invitations (si applicable RP).",
		"A/B tenues table ; invitations — rester digne SOP.",
		{
			"Run tenue A.",
			"Run tenue B.",
			"Comparer invitations.",
			"Distance.",
		}
	),
	scenario(
		"Classe-D qui rit nerveusement accélère la bascule vs D impassible.",
		"A/B rire vs impassible ; chrono bascule.",
		{
			"Run impassible.",
			"Run rire.",
			"Comparer.",
			"Retrait.",
		}
	),
	scenario(
		"082 pose des questions sur la famille D (profilage) avant dîner.",
		"Grille questions perso ; stopper si trop invasif selon SOP.",
		{
			"Laisser questionner.",
			"Coder thèmes.",
			"Couper si hors SOP.",
			"Retrait.",
		}
	),
	scenario(
		"Désodorisant salle « alimentaire » augmente invitations vs odeur neutre.",
		"A/B odeurs ; invitations.",
		{
			"Run neutre.",
			"Run alimentaire soft.",
			"Comparer.",
			"Aérer.",
		}
	),
})


