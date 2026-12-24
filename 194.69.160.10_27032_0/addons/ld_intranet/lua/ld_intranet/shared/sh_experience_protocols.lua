-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience_protocols.lua
-- LD Intranet · générateur de protocoles d'expérience
-- Un tirage = un scénario cohérent (hypothèse + méthode + étapes).
-- Banques SCP : sh_experience_protocols_scp_XX.lua (limite GMod 64 KiB / fichier).
-- Chargé après sh_experience.lua et après les fichiers scp_XX.
LD_Intranet = LD_Intranet or {}

local function pick(t)
	if not istable(t) or #t < 1 then return nil end
	return t[math.random(#t)]
end

--[[
Normalise une ref SCP (scp049, SCP-096, 079a, 076-2) -> clé "049"|"096"|...
@param ref string
@return string
]]
function LD_Intranet.NormalizeExperienceScpKey(ref)
	ref = string.lower(string.Trim(tostring(ref or "")))
	ref = string.gsub(ref, "^scp%-?", "")
	ref = string.gsub(ref, "[^%w]", "")
	if ref == "" then return "" end
	if string.sub(ref, 1, 4) == "079a" or ref == "079" then return "079" end
	if string.sub(ref, 1, 3) == "076" then return "076" end
	if string.sub(ref, 1, 4) == "1048" then return "1048" end
	local num = string.match(ref, "^(%d+)")
	return num or ref
end

--[[
Scénario atomique : hyp / méthode / étapes toujours tirés ensemble.
@param hyp string
@param method string
@param steps table
@return table
]]
local function scenario(hyp, method, steps)
	return {
		hyp = hyp,
		method = method,
		steps = steps,
	}
end

LD_Intranet.ExperienceProtocolPool = LD_Intranet.ExperienceProtocolPool or { domains = {}, scp = {} }

--------------------------------------------------------------------
-- Domaines (sujet libre / SCP inconnu)
--------------------------------------------------------------------
LD_Intranet.ExperienceProtocolPool.domains = {
	bio = {
		scenario(
			"Après une exposition contrôlée, le rythme cardiaque et la respiration du sujet (ou Classe-D) divergent de la baseline de façon reproductible.",
			"Pose de capteurs cardio / SpO₂ ; exposition unique chronométrée ; comparaison des courbes avant / pendant / après.",
			{
				"Enregistrer 2 minutes de baseline (repos, sans stimulus).",
				"Appliquer l'exposition prévue (durée et distance fixées).",
				"Suivre les constantes jusqu'au retour baseline ou seuil clinique.",
				"Noter écarts max et délai de récupération.",
			}
		),
		scenario(
			"Un prélèvement cutané ou salivaire conservé hors du sujet reste « actif » plus longtemps qu'un témoin non exposé.",
			"Deux lots : échantillon post-exposition vs témoin ; observation sous hotte à T+0 / T+5 / T+15.",
			{
				"Prélever l'échantillon juste après exposition ; préparer le témoin.",
				"Observer et photographier les deux lots aux trois horodatages.",
				"Comparer texture / couleur / activité résiduelle.",
				"Conditionner et étiqueter pour archivage.",
			}
		),
		scenario(
			"Une Classe-D développe une réaction cutanée ou un malaise mesurable après contact bref avec le sujet.",
			"Contact Classe-D chronométré ; observateurs derrière vitre ; examen clinique immédiat post-contact.",
			{
				"Brief Classe-D + contrôle cutané initial.",
				"Contact unique (durée max définie) sous escorte.",
				"Examen immédiat (peau, constantes, plaintes).",
				"Isolement court et journal des symptômes.",
			}
		),
		scenario(
			"La température corporelle du sujet sort de la plage attendue à un seuil d'exposition donné.",
			"Sonde / caméra thermique continue ; paliers d'exposition croissants ; seuil défini à l'avance.",
			{
				"Baseline thermique 3 minutes.",
				"Monter les paliers ; relever T° à chaque palier.",
				"Stop au seuil ou à stabilisation.",
				"Noter le palier critique et le temps de retour.",
			}
		),
		scenario(
			"Des spasmes ou tremblements apparaissent de façon périodique après le stimulus, absents en baseline.",
			"Vidéo + grille d'observation motrice toutes les 30 s ; stimulus unique puis fenêtre d'observation.",
			{
				"Filmer la baseline motrice.",
				"Appliquer le stimulus.",
				"Scorer tremblements / spasmes sur la grille.",
				"Comparer fréquence vs baseline.",
			}
		),
		scenario(
			"La perception sensorielle (vision ou ouïe) du sujet est temporairement altérée de façon déclarative et testable.",
			"Tests sensoriels simples avant / après (optotypes ou discrimination sonore) ; même opérateur.",
			{
				"Batterie sensorielle pré-test.",
				"Exposition chronométrée.",
				"Batterie post-test immédiate.",
				"Noter écarts et délai de récupération déclaré.",
			}
		),
		scenario(
			"Un échantillon sanguin prélevé post-exposition coagule hors norme par rapport au témoin pré-exposition.",
			"Deux tubes (pré / post) ; chrono de coagulation et aspect du caillot sous hotte.",
			{
				"Prélever le tube témoin pré-exposition.",
				"Exposer selon le protocole.",
				"Prélever le tube post ; démarrer les chronos.",
				"Comparer coagulation et aspect.",
			}
		),
		scenario(
			"La cicatrisation d'une micro-abrasion Classe-D est accélérée ou ralentie après proximité du sujet.",
			"Micro-abrasion protocolisée bilatérale ; une zone « exposée » (proximité) vs zone contrôle distanciée.",
			{
				"Créer les micro-abrasions (médical).",
				"Exposer une seule zone / bras selon montage.",
				"Photographier à T+0 / T+30 / T+60.",
				"Comparer les cicatrisations.",
			}
		),
		scenario(
			"Le taux respiratoire d'une Classe-D diverge dès que la distance au sujet passe sous un seuil marqué.",
			"Capteur spo2/RR ; approche par paliers ; noter le palier de divergence.",
			{
				"Baseline RR à distance sûre.",
				"Approcher palier par palier.",
				"Noter le palier de divergence.",
				"Reculer ; confirmer le retour.",
			}
		),
		scenario(
			"Une aversion olfactive mesurable apparaît chez la cohorte D après exposition brève.",
			"Choix forcé odeur A/B avant / après ; temps de refus.",
			{
				"Test olfactif pré.",
				"Exposition brève.",
				"Test olfactif post.",
				"Comparer refus et délais.",
			}
		),
		scenario(
			"Le temps de réaction pupillaire à la lumière change après exposition contrôlée.",
			"Lampe pupille / chrono vidéo avant / après ; même opérateur.",
			{
				"Mesure pupillaire pré.",
				"Exposition chronométrée.",
				"Mesure post immédiate.",
				"Noter latence et amplitude.",
			}
		),
		scenario(
			"Une Classe-D présente un prurit ou fourmillements localisés uniquement du côté exposé au sujet.",
			"Exposition unilatérale ; carte corporelle des sensations à T+0 / T+10.",
			{
				"Cartographier sensations pré (attendu : néant).",
				"Exposition unilatérale.",
				"Cartes T+0 et T+10.",
				"Comparer latéralisation.",
			}
		),
		scenario(
			"Le cortisol proxy (échelle + FC) monte pendant l'exposition puis redescend en post.",
			"FC loggée + échelle stress toutes les 2 min sur 12 min.",
			{
				"Baseline 2 min.",
				"Exposition 6 min ; scoring.",
				"Post 4 min.",
				"Tracer les courbes.",
			}
		),
		scenario(
			"Un frottis nasal post-exposition révèle une flore / aspect différent du pré-test (observation macro).",
			"Frottis pré / post ; photo sous loupe ; pas de culture longue si hors labo.",
			{
				"Frottis pré ; photo.",
				"Exposition.",
				"Frottis post ; photo.",
				"Comparer aspect macro.",
			}
		),
		scenario(
			"Le temps de recoloration cutanée (pression digitale) change après exposition.",
			"Test blanchiment cutané chrono avant / après sur zone standardisée.",
			{
				"Mesure pré sur zone marquée.",
				"Exposition.",
				"Mesure post.",
				"Comparer délais de recoloration.",
			}
		),
		scenario(
			"Une Classe-D présente un bâillement / larmoiement en rafale corrélé à la proximité.",
			"Compter bâillements / larmoiements par palier de distance.",
			{
				"Baseline loin.",
				"Paliers rapprochés ; compter.",
				"Reculer ; compter.",
				"Corréler à la distance.",
			}
		),
		scenario(
			"Le goût métallique déclaré apparaît plus souvent post-exposition qu'en contrôle.",
			"Questionnaire goût avant / après ; groupe exposé vs témoin.",
			{
				"Questionnaire pré.",
				"Exposition ou contrôle.",
				"Questionnaire post.",
				"Comparer fréquences.",
			}
		),
		scenario(
			"Une micro-sudation locally IR-visible apparaît sur le visage de la Classe-D exposée.",
			"IR visage avant / pendant ; exclure T° salle parasite.",
			{
				"IR baseline visage.",
				"Exposition ; IR.",
				"Noter zones de sudation.",
				"Contrôler T° salle.",
			}
		),
		scenario(
			"Le temps de latence au réflexe rotulien change après exposition contrôlée.",
			"Marteau réflexe + vidéo ralenti ; mesures bilatérales avant / après.",
			{
				"Mesures pré bilatérales.",
				"Exposition.",
				"Mesures post.",
				"Comparer latences.",
			}
		),
		scenario(
			"Une rougeur cutanée transitoire apparaît sur la zone la plus proche du sujet.",
			"Photo calibrée + échelle rougeur à T+0 / T+5 / T+15.",
			{
				"Photo pré.",
				"Exposition unilatérale.",
				"Photos post horodatées.",
				"Noter cinétique.",
			}
		),
		scenario(
			"Le taux de clignement augmente chez la Classe-D pendant la proximité.",
			"Comptage clignements / min à distance sûre vs proche.",
			{
				"Baseline loin.",
				"Approche palier sûr ; compter.",
				"Reculer ; compter.",
				"Corréler.",
			}
		),
		scenario(
			"Un prélèvement salivaire post montre une viscosité différente au test d'écoulement.",
			"Test d'écoulement chronométré pré / post sous EPI.",
			{
				"Échantillon pré ; chrono.",
				"Exposition.",
				"Échantillon post ; chrono.",
				"Comparer.",
			}
		),
		scenario(
			"Le temps de réaction à un stimulus lumineux périphérique change post-exposition.",
			"Stimulus LED périphérique + bouton réponse ; latences pré/post.",
			{
				"Mesures latence pré.",
				"Exposition.",
				"Mesures post.",
				"Comparer moyennes.",
			}
		),
		scenario(
			"Une sensation de « pression crânienne » déclarée corrèle avec la proximité.",
			"Échelle pression 0–10 par palier de distance.",
			{
				"Baseline loin.",
				"Paliers ; scorer.",
				"Reculer.",
				"Tracer vs distance.",
			}
		),
		scenario(
			"Le pouls distal (doigt) devient moins palpable subjectivement près du sujet.",
			"Palpation standardisée + SpO₂ ; notes opérateur médical.",
			{
				"Palpation pré.",
				"Exposition proximité.",
				"Palpation post.",
				"Comparer notes/SpO₂.",
			}
		),
		scenario(
			"Un test de marche 6 minutes montre une dyspnée accrue post-exposition.",
			"Borg dyspnée + distance parcourue avant/après.",
			{
				"Test pré.",
				"Exposition.",
				"Test post.",
				"Comparer Borg/distance.",
			}
		),
	},
	chimie = {
		scenario(
			"Un fluide témoin placé à proximité du sujet change de couleur ou de pH sans réactif ajouté.",
			"Béchers témoins (indicateur + pH-mètre) à distance fixe ; lecture avant / après fenêtre d'exposition.",
			{
				"Calibrer pH-mètre et photographier la couleur initiale.",
				"Placer les béchers ; démarrer le chrono d'exposition.",
				"Relever pH et couleur à la fin.",
				"Retirer et noter tout dépôt / précipité.",
			}
		),
		scenario(
			"Un coupon métallique corrodera plus vite dans la zone d'essai que le coupon témoin hors salle.",
			"Deux coupons identiques : salle (distance fixe) vs hors salle ; pesée et aspect avant / après.",
			{
				"Peser et photographier les deux coupons.",
				"Exposer le coupon salle pendant la durée prévue.",
				"Récupérer, rincer, peser.",
				"Comparer perte de masse et aspect.",
			}
		),
		scenario(
			"Des vapeurs détectables apparaissent au-delà du seuil multi-gaz uniquement pendant l'exposition.",
			"Détecteur multi-gaz fixe + relevé manuel ; fenêtre d'exposition puis retour air ambiant.",
			{
				"Relevé ambiant avant activation.",
				"Démarrer l'exposition ; surveiller les seuils.",
				"Couper dès alarme ou fin de fenêtre.",
				"Ventiler et confirmer le retour initial.",
			}
		),
		scenario(
			"La viscosité d'un fluide témoin varie de façon mesurable après proximité avec le sujet.",
			"Test d'écoulement chronométré sur aliquotes avant / après.",
			{
				"Mesurer l'écoulement baseline.",
				"Exposer l'échantillon (distance/durée fixes).",
				"Remesurer dans les mêmes conditions.",
				"Noter l'écart et toute séparation de phase.",
			}
		),
		scenario(
			"Une réaction exothermique faible est détectable à la caméra thermique sur un mélange inerte proche du sujet.",
			"Mélange témoin sur plaque ; IR avant / pendant / après ; pas de réactif actif ajouté.",
			{
				"IR baseline du mélange.",
				"Introduire le sujet / activer l'exposition.",
				"Suivre le delta thermique.",
				"Retirer ; confirmer le refroidissement.",
			}
		),
		scenario(
			"Un solvant résiduel montre un comportement inhabituel après exposition (odeur, film, dépôt).",
			"Échantillons ouverts à distance fixe ; photo + fiche olfactive opérateur EPI ; comparaison hors salle.",
			{
				"Préparer deux aliquotes (salle / hors salle).",
				"Exposer l'aliquote salle.",
				"Comparer aspect, odeur (EPI), dépôt.",
				"Conditionner pour analyse ultérieure.",
			}
		),
		scenario(
			"Un indicateur redox change de teinte à proximité du sujet sans oxydant ajouté.",
			"Bandelettes / solution indicatrice à distance fixe ; photo avant / après.",
			{
				"Photo et teinte initiale.",
				"Exposition durée fixe.",
				"Photo post.",
				"Noter tout gaz / dépôt associé.",
			}
		),
		scenario(
			"La conductivité d'une solution saline témoin varie pendant l'exposition.",
			"Conductimètre loggé ; aliquote salle vs aliquote hors salle.",
			{
				"Calibrer ; baseline des deux aliquotes.",
				"Exposer l'aliquote salle.",
				"Comparer les courbes.",
				"Conditionner les restes.",
			}
		),
		scenario(
			"Un polymère souple se rigidifie ou se ramollit hors température nominale près du sujet.",
			"Échantillon polymère ; test de flexibilité standardisé avant / après ; T° contrôlée.",
			{
				"Mesurer flexibilité + T° initiales.",
				"Exposer à T° stable.",
				"Retester la flexibilité.",
				"Exclure un biais thermique parasite.",
			}
		),
		scenario(
			"Un colorant alimentaire change de teinte dans un bécher ouvert uniquement en salle d'essai.",
			"Deux béchers identiques (salle / sas) ; même éclairage ; photo comparative.",
			{
				"Préparer les deux béchers.",
				"Exposer le bécher salle.",
				"Comparer les teintes.",
				"Noter odeur EPI si présente.",
			}
		),
		scenario(
			"Un papier pH exposé dans la salle dérive d'une teinte vs papier scellé témoin.",
			"Papiers pH salle ouverte vs sachet scellé ; lecture après fenêtre fixe.",
			{
				"Préparer les deux papiers.",
				"Fenêtre d'exposition.",
				"Lire les teintes.",
				"Noter la dérive salle.",
			}
		),
		scenario(
			"Une huile silicone témoin forme un film / voile en surface uniquement en salle.",
			"Coupelles huile salle vs sas ; photo rasante.",
			{
				"Verser les aliquotes.",
				"Exposer la coupelle salle.",
				"Photo comparative.",
				"Noter film / particules.",
			}
		),
		scenario(
			"Le temps de séchage d'une goutte d'eau distillée change près du sujet.",
			"Gouttes calibrées sur lame ; chrono disparition ; A/B proximité.",
			{
				"Goutte loin ; chrono.",
				"Goutte près ; chrono.",
				"Comparer.",
				"Contrôler T° / hygrométrie.",
			}
		),
		scenario(
			"Un détecteur VOC portable pico plus souvent pendant l'activité du sujet.",
			"Log VOC continu ; marqueurs début/fin d'exposition.",
			{
				"Baseline VOC.",
				"Exposition ; log.",
				"Fin ; retour.",
				"Corréler pics et activité.",
			}
		),
		scenario(
			"Un gel hydroalcoolique s'évapore plus vite sur lame en salle d'essai.",
			"Masse / chrono évaporation salle vs sas ; mêmes volumes.",
			{
				"Déposer volumes calibrés.",
				"Chronométrer évaporation.",
				"Comparer salle / sas.",
				"Logger T°/RH.",
			}
		),
		scenario(
			"Une électrode pH plongeante dérive en continu près du sujet puis se stabilise hors salle.",
			"Log pH toutes les 30 s ; entrée / sortie de salle.",
			{
				"Baseline hors salle.",
				"Entrer en salle ; logger.",
				"Sortir ; logger retour.",
				"Tracer la dérive.",
			}
		),
		scenario(
			"Un sachet de silice indicateur change de couleur plus vite en salle.",
			"Sachets jumeaux salle / sas ; photo à T fixe.",
			{
				"Photo initiale.",
				"Exposition T fixe.",
				"Photo comparative.",
				"Noter l'écart.",
			}
		),
		scenario(
			"La conductivité de l'air (ionimètre) pico pendant l'activité du sujet.",
			"Ionimètre loggé ; marqueurs d'exposition.",
			{
				"Baseline ions.",
				"Exposition ; log.",
				"Pics vs activité.",
				"Contrôle post.",
			}
		),
		scenario(
			"Une lame de cuivre se ternit plus vite en salle qu'en sas sur la même durée.",
			"Lames jumelles ; photo + réflexion ; T fixe.",
			{
				"Photo initiale jumelles.",
				"Exposer une lame salle.",
				"Comparer ternissement.",
				"Logger T°/RH.",
			}
		),
		scenario(
			"Un indicateur d'humidité (cobalt) dérive plus vite près du sujet.",
			"Cartes indicatrices salle vs sas ; lecture teinte à T fixe.",
			{
				"Lecture initiale.",
				"Fenêtre T fixe.",
				"Lecture comparative.",
				"Noter dérive.",
			}
		),
		scenario(
			"La tension superficielle d'une goutte (forme) change après proximité.",
			"Photos goutte calibrée avant / après ; index de forme.",
			{
				"Photo goutte pré.",
				"Exposition proximité.",
				"Photo post.",
				"Comparer forme.",
			}
		),
		scenario(
			"Un filtre charbon pré-pesé gagne plus de masse en salle (adsorption).",
			"Pesée filtres salle vs sas après aspiration égale.",
			{
				"Pesées initiales.",
				"Aspiration durée fixe.",
				"Pesées finales.",
				"Comparer gains.",
			}
		),
		scenario(
			"Un papier tournesol humide change plus vite en salle qu'en sas.",
			"Papiers humides jumeaux ; chrono teinte.",
			{
				"Humidifier jumeaux.",
				"Exposer salle vs sas.",
				"Chrono teinte.",
				"Comparer.",
			}
		),
		scenario(
			"Une solution d'amidon-iode se décolore plus vite près du sujet.",
			"Aliquotes ; chrono décoloration ; T° contrôlée.",
			{
				"Préparer aliquotes.",
				"Exposer une aliquote.",
				"Chrono décoloration.",
				"Contrôler T°.",
			}
		),
		scenario(
			"Un film de savon sur cadre éclate plus tôt en salle.",
			"Cadres savon ; durée de vie film A/B.",
			{
				"Créer films.",
				"Chrono éclatement salle/sas.",
				"Comparer.",
				"Logger RH.",
			}
		),
		scenario(
			"La vitesse de dissolution d'un comprimé effervescent change en salle.",
			"Comprimés jumeaux ; chrono dissolution eau.",
			{
				"Eau même T°.",
				"Dissolution sas.",
				"Dissolution salle.",
				"Comparer chronos.",
			}
		),
	},
	num = {
		scenario(
			"Un fichier témoin sur support isolé est altéré ou corrompu uniquement pendant la fenêtre d'exposition.",
			"Checksum avant / après ; poste air-gap vs poste lié selon le montage.",
			{
				"Archiver le checksum initial.",
				"Lancer la fenêtre d'exposition.",
				"Recalculer le checksum immédiatement après.",
				"Noter toute différence et l'état du poste.",
			}
		),
		scenario(
			"La latence radio entre deux postes dépasse le seuil uniquement lorsque le sujet est actif.",
			"Ping radio chronométré salle voisine ↔ salle d'essai ; séries avant / pendant / après.",
			{
				"Série de pings baseline.",
				"Activer / introduire le sujet ; répéter.",
				"Retirer le sujet ; série de contrôle.",
				"Comparer latences moyennes et pics.",
			}
		),
		scenario(
			"Un terminal local affiche des caractères ou menus hors firmware pendant l'exposition.",
			"Terminal témoin filmé en continu ; journal opérateur synchronisé au chrono.",
			{
				"Vérifier l'affichage nominal.",
				"Démarrer enregistrement + exposition.",
				"Horodater tout écart d'affichage.",
				"Redémarrer et confirmer le retour nominal.",
			}
		),
		scenario(
			"Des faux positifs caméra / motion apparaissent sans mouvement réel corrélés à l'exposition.",
			"Caméra motion + validation humaine de chaque alerte ; run avec / sans sujet.",
			{
				"Run témoin (salle calme) : compter fausses alertes.",
				"Run avec sujet actif.",
				"Comparer le taux d'alertes.",
				"Archiver extraits vidéo horodatés.",
			}
		),
		scenario(
			"La batterie d'un appareil témoin se vide anormalement vite pendant la séance.",
			"Deux appareils identiques à 100 % : un en salle, un hors salle ; relevé % toutes les 5 min.",
			{
				"Vérifier charge initiale des deux appareils.",
				"Lancer la séance ; relever toutes les 5 min.",
				"Comparer les courbes de décharge.",
				"Noter tout shutdown prématuré.",
			}
		),
		scenario(
			"Les logs réseau montrent des paquets anormaux corrélés à l'exposition (hors trafic prévu).",
			"Capture réseau filtrée sur le segment de test ; baseline puis fenêtre d'exposition.",
			{
				"Capture baseline 5 minutes.",
				"Exposition + capture parallèle.",
				"Diff des flux (ports, volumes, destinations).",
				"Isoler et archiver les anomalies.",
			}
		),
		scenario(
			"Un script de diagnostic renvoie des codes d'erreur non documentés uniquement pendant l'exposition.",
			"Script fixe sur poste témoin ; journal stdout avant / pendant / après.",
			{
				"Run baseline ; archiver la sortie.",
				"Exposition ; relancer le script.",
				"Diff des codes d'erreur.",
				"Run post-contrôle.",
			}
		),
		scenario(
			"La signature électromagnétique ambiante (sonde RF) présente un pic spectral corrélé à l'activité du sujet.",
			"Analyseur / sonde RF ; spectres ambient vs exposition.",
			{
				"Spectre ambient.",
				"Exposition ; spectre.",
				"Marquer les pics nouveaux.",
				"Contrôle post.",
			}
		),
		scenario(
			"Un checksum d'image de référence change après la séance alors que le fichier n'a pas été ouvert manuellement.",
			"Image témoin sur disque local ; checksum pré / post ; accès fichier journalisé.",
			{
				"Checksum + attributs initiaux.",
				"Séance d'exposition sans ouvrir le fichier.",
				"Recalculer checksum.",
				"Vérifier les logs d'accès.",
			}
		),
		scenario(
			"Des capteurs IoT perdent brièvement la synchro d'horloge pendant l'exposition.",
			"Plusieurs capteurs NTP ; dérive mesurée pendant la fenêtre.",
			{
				"Sync initiale.",
				"Exposition ; relever les dérives.",
				"Resync.",
				"Comparer aux dérives hors exposition.",
			}
		),
		scenario(
			"Un SSD / clé témoin chauffe anormalement (IR) pendant l'exposition sans charge disque.",
			"IR boîtier + smart temp si dispo ; idle forcé ; avec / sans sujet.",
			{
				"Idle baseline IR.",
				"Exposition idle.",
				"Comparer T°.",
				"Stop si seuil thermique.",
			}
		),
		scenario(
			"Des CRC Ethernet augmentent sur le segment de test pendant la fenêtre.",
			"Compteurs d'erreurs switch avant / pendant / après.",
			{
				"Relever compteurs pré.",
				"Exposition.",
				"Relever pendant / après.",
				"Diff des CRC.",
			}
		),
		scenario(
			"Une webcam USB se désénumère brièvement (re-plug logique) corrélée à l'exposition.",
			"Journal d'événements USB + vidéo ; horodatage des drops.",
			{
				"Baseline stabilité webcam.",
				"Exposition ; logger drops.",
				"Post-contrôle.",
				"Archiver les events.",
			}
		),
		scenario(
			"Le RNG logiciel du poste témoin échoue un test de fréquence simple pendant l'exposition.",
			"Batterie de tirages 0/1 ; chi² rapide avant / pendant.",
			{
				"Test RNG pré.",
				"Exposition ; retest.",
				"Comparer stats.",
				"Retest post.",
			}
		),
		scenario(
			"Un téléphone en mode avion perd quand même de la batterie plus vite en salle.",
			"Deux téléphones 100 % ; avion ; % / 10 min salle vs hors.",
			{
				"Charge initiale.",
				"Relevés synchronisés.",
				"Comparer pentes.",
				"Noter T° appareils.",
			}
		),
		scenario(
			"Des paquets ICMP « impossibles » apparaissent dans la capture pendant l'exposition.",
			"Capture filtrée ICMP ; baseline vs exposition.",
			{
				"Capture baseline.",
				"Exposition + capture.",
				"Filtrer ICMP anormaux.",
				"Archiver.",
			}
		),
		scenario(
			"Un afficheur 7-segments alimenté montre des segments fantômes pendant l'exposition.",
			"Vidéo afficheur idle ; compter artefacts.",
			{
				"Vidéo baseline.",
				"Exposition ; vidéo.",
				"Compter fantômes.",
				"Contrôle post.",
			}
		),
		scenario(
			"La synchro audio/vidéo d'un enregistreur dérive (lipsync) en salle.",
			"Clap de synchro ; mesurer dérive après 5 min salle vs hors.",
			{
				"Clap initial.",
				"5 min salle ; re-clap.",
				"Mesurer dérive.",
				"Contrôle hors salle.",
			}
		),
		scenario(
			"Un crystal oscillator / RTC dérive plus en salle pendant l'exposition.",
			"Mesure dérive RTC vs référence GPS/NTP hors salle.",
			{
				"Sync initiale.",
				"Exposition ; mesurer dérive.",
				"Comparer hors salle.",
				"Resync.",
			}
		),
		scenario(
			"Des sectors disque remappés apparaissent sur un SSD témoin idle en salle.",
			"SMART reallocated sectors pré / post ; idle forcé.",
			{
				"Relevé SMART pré.",
				"Idle exposition.",
				"SMART post.",
				"Comparer.",
			}
		),
		scenario(
			"Un baudrate série pourri d'erreurs pendant l'activité du sujet.",
			"Lien série bouclé ; compteur erreurs UART.",
			{
				"Baseline erreurs.",
				"Exposition ; compter.",
				"Post.",
				"Diff.",
			}
		),
		scenario(
			"La webcam capture des frames noires sporadiques corrélées à l'exposition.",
			"Analyse frames drop/black ; horodatage vs activité.",
			{
				"Baseline stabilité.",
				"Exposition ; logger blacks.",
				"Corréler.",
				"Archiver clips.",
			}
		),
		scenario(
			"Un hash Bitcoin-style (CPU) ralentit anormalement pendant l'exposition (hashrate).",
			"Script hash constant ; hashrate pré/pendant/après.",
			{
				"Hashrate baseline.",
				"Exposition ; hashrate.",
				"Après ; hashrate.",
				"Comparer.",
			}
		),
		scenario(
			"Des soft-locks clavier (touches répétées) apparaissent sur poste témoin.",
			"Keylogger légitime test ; compter stuck keys.",
			{
				"Baseline.",
				"Exposition ; compter.",
				"Post.",
				"Archiver timestamps.",
			}
		),
		scenario(
			"Le Wi-Fi RSSI du poste chute sans déplacement d'antenne pendant l'activité.",
			"Log RSSI ; marqueurs exposition.",
			{
				"Baseline RSSI.",
				"Exposition ; log.",
				"Corréler chutes.",
				"Contrôle post.",
			}
		),
		scenario(
			"Un conteneur Docker / VM locale freeze brièvement (si dispo) corrélé à l'exposition.",
			"Heartbeat VM ; gaps pendant run.",
			{
				"Heartbeat baseline.",
				"Exposition ; gaps.",
				"Post.",
				"Noter freezes.",
			}
		),
	},
	phy = {
		scenario(
			"La masse d'un objet témoin varie hors tolérance de la balance uniquement pendant l'exposition.",
			"Balance isolée + objet à distance fixe ; pesées répétées avant / pendant / après.",
			{
				"Tare et 3 pesées baseline.",
				"Exposition ; peser à intervalle fixe.",
				"3 pesées de contrôle post.",
				"Noter l'écart max hors tolérance.",
			}
		),
		scenario(
			"Un champ magnétique local mesurable apparaît sans source classique à proximité du sujet.",
			"Teslamètre / boussole sur grille 1 m / 3 m ; balayage avant et pendant.",
			{
				"Cartographier le bruit ambient.",
				"Introduire le sujet ; refaire la grille.",
				"Noter pics et direction.",
				"Retirer ; confirmer le retour ambient.",
			}
		),
		scenario(
			"La trajectoire d'un projectile lent (bille) est défléchie dans le couloir d'essai.",
			"Lanceur à vitesse constante + cible quadrillée ; 10 tirs témoin puis 10 pendant exposition.",
			{
				"Calibrer ; série témoin.",
				"Exposition ; série expérimentale.",
				"Mesurer l'écart moyen sur la cible.",
				"Série de contrôle post-exposition.",
			}
		),
		scenario(
			"Une vibration basse fréquence est captée par accéléromètre uniquement pendant l'activité du sujet.",
			"Accéléromètre fixé au sol / table ; spectre avant / pendant / après.",
			{
				"Enregistrer le bruit vibratoire ambient.",
				"Activer l'exposition ; enregistrer.",
				"Stop ; contrôle.",
				"Comparer pics de fréquence et amplitude.",
			}
		),
		scenario(
			"La température d'une plaque inactive monte sans chauffage pendant l'exposition.",
			"Plaque témoin + IR / sonde ; salle stabilisée ; pas de source thermique ajoutée.",
			{
				"Stabiliser la salle ; baseline plaque.",
				"Exposition ; suivre T° plaque.",
				"Fin ; courbe de retour.",
				"Exclure toute source parasite (éclairage, HVAC).",
			}
		),
		scenario(
			"Le temps de chute d'un poids diffère du calcul attendu dans la zone d'essai.",
			"Drop-test chronométré ; runs hors zone vs dans la zone.",
			{
				"Série hors zone (référence).",
				"Série dans la zone d'exposition.",
				"Comparer temps moyens.",
				"Vérifier la géométrie du montage (biais mécanique).",
			}
		),
		scenario(
			"Un pendule ou gyroscope dérive de sa fréquence nominale pendant l'exposition.",
			"Mesure de période / dérive angulaire avant / pendant / après.",
			{
				"Calibrer la fréquence nominale.",
				"Exposition ; mesurer la dérive.",
				"Stop ; retour nominal ?",
				"Noter l'amplitude max.",
			}
		),
		scenario(
			"Un objet léger montre une portance ou adhésion inhabituelle près du sujet.",
			"Objets de masses connues ; test soulèvement / adhésion à distance fixe ; vidéo.",
			{
				"Baseline sans sujet.",
				"Approcher à distance fixe.",
				"Tester portance / adhésion.",
				"Reculer ; confirmer la disparition.",
			}
		),
		scenario(
			"Une résonance acoustique apparaît à une fréquence non excitée par le matériel.",
			"Micro de contact + analyse fréquentielle ; exclure les sources HVAC connues.",
			{
				"Spectre ambient annoté.",
				"Exposition ; nouveau spectre.",
				"Isoler les pics non expliqués.",
				"Contrôle HVAC off/on si possible.",
			}
		),
		scenario(
			"L'éclairage ambient produit des ombres géométriquement incohérentes pendant l'activité du sujet.",
			"Grille au sol + photos calibrées ; comparaison géométrie d'ombres.",
			{
				"Photos baseline éclairage fixe.",
				"Exposition ; mêmes angles photo.",
				"Comparer les ombres.",
				"Vérifier qu'aucune lumière n'a bougé.",
			}
		),
		scenario(
			"Un fil à plomb dérive d'un angle mesurable près du sujet.",
			"Fil à plomb + rapporteur / photo ; distances 1 m / 3 m.",
			{
				"Baseline loin.",
				"Mesure à 3 m.",
				"Mesure à 1 m.",
				"Retour loin ; confirmer zéro.",
			}
		),
		scenario(
			"Deux horloges mécaniques se désynchronisent plus vite en salle qu'hors salle.",
			"Deux pendules sync ; dérive 10 min dedans vs dehors.",
			{
				"Sync initiale.",
				"Run 10 min salle.",
				"Mesurer dérive.",
				"Contrôle 10 min hors salle.",
			}
		),
		scenario(
			"Un diapason frappe près du sujet montre une décroissance sonore anormale.",
			"Sonimètre + diapason ; demi-vie sonore avec / sans exposition.",
			{
				"Mesure demi-vie témoin.",
				"Exposition ; remesurer.",
				"Comparer.",
				"Contrôler distance mic.",
			}
		),
		scenario(
			"La pression barométrique locale (capteur) fluctue hors bruit pendant l'activité.",
			"Baromètre loggé haute résolution ; marqueurs d'exposition.",
			{
				"Baseline pression.",
				"Exposition ; log.",
				"Identifier fluctuations hors bruit.",
				"Contrôle post.",
			}
		),
		scenario(
			"Un niveau à bulle indique une fausse pente près du sujet.",
			"Niveau sur table marquée ; photo bulle à 1 m / 3 m / loin.",
			{
				"Référence loin.",
				"Mesure 3 m.",
				"Mesure 1 m.",
				"Retour loin.",
			}
		),
		scenario(
			"Des copeaux de fer sur feuille A4 se réorganisent pendant l'exposition.",
			"Photo pattern copeaux avant / après ; distance fixe.",
			{
				"Disperser copeaux ; photo.",
				"Exposition.",
				"Photo post.",
				"Comparer patterns.",
			}
		),
		scenario(
			"Un thermomètre à alcool diverge d'une sonde numérique pendant l'activité.",
			"Deux instruments côte à côte ; écart max pendant run.",
			{
				"Accorder instruments hors salle.",
				"Run salle ; logger écart.",
				"Noter max.",
				"Recalibrer après.",
			}
		),
		scenario(
			"Une bille sur rail légèrement incliné accélère hors calcul pendant l'exposition.",
			"Rail calibré ; chrono descente avec / sans sujet.",
			{
				"Calibrer hors sujet.",
				"Descente pendant exposition.",
				"Comparer temps.",
				"Vérifier inclinaison.",
			}
		),
		scenario(
			"Un laser pointeur de faible puissance montre un scintillement / diffusion anormale.",
			"Spot sur cible ; vidéo ; avec / sans sujet.",
			{
				"Spot baseline.",
				"Exposition ; observer spot.",
				"Noter scintillement.",
				"Contrôle laser safety.",
			}
		),
		scenario(
			"Deux masses égales sur balance de précision divergent pendant l'exposition.",
			"Double plateau / mesures alternées ; écart vs temps.",
			{
				"Égaliser hors salle.",
				"Mesures pendant exposition.",
				"Tracer écart.",
				"Retour hors salle.",
			}
		),
		scenario(
			"Un gyroscope MEMS de téléphone dérive hors spec en salle.",
			"App + log gyro ; salle vs sas.",
			{
				"Log sas.",
				"Log salle exposition.",
				"Comparer dérives.",
				"Mode avion.",
			}
		),
		scenario(
			"La période d'un ressort / masse oscillante change près du sujet.",
			"Oscillateur mécanique ; mesure période 20 cycles.",
			{
				"Période loin.",
				"Période près.",
				"Comparer.",
				"Vérifier amortissement.",
			}
		),
		scenario(
			"Un sablier électronique / sablier physique diverge du chrono de référence en salle.",
			"Sablier vs chrono ; écart à fin de course.",
			{
				"Sync départ.",
				"Fin course salle.",
				"Mesurer écart.",
				"Contrôle sas.",
			}
		),
		scenario(
			"Des bulles dans un niveau d'eau scellé se déplacent contre la pente apparente.",
			"Tube scellé incliné ; vidéo bulles.",
			{
				"Baseline loin.",
				"Près du sujet ; vidéo.",
				"Noter sens bulles.",
				"Retour loin.",
			}
		),
		scenario(
			"Un haut-parleur joue un sinus stable dont l'amplitude perçue/mesurée module.",
			"Sinus 440 Hz ; sonimètre amplitude vs temps.",
			{
				"Sinus baseline.",
				"Exposition ; amplitude.",
				"Noter modules.",
				"Stop audio.",
			}
		),
		scenario(
			"La freinte d'un toupie / spinning top dure plus ou moins près du sujet.",
			"Toupie standard ; chrono spin-down A/B.",
			{
				"Spin loin ; chrono.",
				"Spin près ; chrono.",
				"Comparer.",
				"Même surface.",
			}
		),
	},
	ing = {
		scenario(
			"Un verrou ou joint témoin se dégrade plus vite sous contrainte nominale lorsqu'il est exposé au sujet.",
			"Cycles d'ouverture / fermeture chronométrés : mécanisme salle vs banc hors salle.",
			{
				"Contrôle initial (jeu, couple, étanchéité).",
				"N cycles pendant la fenêtre d'exposition.",
				"Recontrôler le mécanisme salle.",
				"Comparer à l'échantillon hors salle.",
			}
		),
		scenario(
			"Le débit de ventilation locale sort de consigne uniquement pendant l'activité du sujet.",
			"Anémomètre / sonde débit sur extraction ; enregistrement continu avant / pendant / après.",
			{
				"Relevé consigne et débit réel (baseline).",
				"Exposition ; surveiller les dérives.",
				"Couper ; attendre stabilisation.",
				"Noter amplitude et durée hors consigne.",
			}
		),
		scenario(
			"Un bras articulé ou chariot motorisé perd sa calibration après un nombre réduit de cycles près du sujet.",
			"Parcours programmé répété ; erreur de position en fin de chaque cycle.",
			{
				"Calibration + run à blanc hors salle.",
				"Cycles en salle près du sujet.",
				"Relever l'erreur à chaque fin de cycle.",
				"Recalibrer ; noter le delta vs hors salle.",
			}
		),
		scenario(
			"Un filtre HEPA / cartouche sature plus vite au contact du montage sujet qu'en run témoin.",
			"ΔP filtre chronométré ; run salle vs run salle vide (même durée).",
			{
				"Mesurer ΔP initial.",
				"Run exposition durée fixe.",
				"Mesurer ΔP final.",
				"Comparer à un run témoin équivalent.",
			}
		),
		scenario(
			"Un boîtier Faraday fuit le signal témoin uniquement pendant l'exposition.",
			"Émetteur faible puissance dans le boîtier ; récepteur extérieur ; runs avec / sans sujet.",
			{
				"Vérifier l'atténuation nominale (sans sujet).",
				"Répéter pendant exposition.",
				"Noter le niveau de fuite.",
				"Inspecter joints / portes du boîtier.",
			}
		),
		scenario(
			"Un outil hydraulique perd de la pression sans fuite visible pendant la séance.",
			"Manomètre loggé ; inspection visuelle des flexibles ; comparaison hors salle.",
			{
				"Pression nominale initiale.",
				"Cycle de charge en salle.",
				"Relever la perte et inspecter les fuites.",
				"Run contrôle hors salle.",
			}
		),
		scenario(
			"Une porte coupe-feu refusera de se verrouiller correctement après N cycles près du sujet.",
			"Cycles d'ouverture/verrouillage instrumentés ; couple et état final.",
			{
				"Contrôle initial du verrouillage.",
				"N cycles pendant exposition.",
				"Tester le verrouillage final.",
				"Comparer à un banc hors salle.",
			}
		),
		scenario(
			"Un support structurel présente une microfissure après stress mécanique nominal en salle d'essai.",
			"Jig de stress + inspection visuelle/dye ; run salle vs hors salle.",
			{
				"Inspection pré.",
				"Appliquer le stress nominal.",
				"Inspection post.",
				"Documenter toute microfissure.",
			}
		),
		scenario(
			"Un connecteur standard s'oxyde ou fond légèrement plus vite en présence du sujet.",
			"Connecteurs témoins sous faible courant ; inspection thermique et visuelle.",
			{
				"État initial photo/IR.",
				"Charge électrique nominale pendant exposition.",
				"Inspection post.",
				"Comparer hors salle.",
			}
		),
		scenario(
			"Un chariot motorisé dérive de sa trajectoire programmée uniquement en salle d'essai.",
			"Trajectoire au sol marquée ; erreur latérale max loggée.",
			{
				"Calibration hors salle.",
				"Run salle pendant exposition.",
				"Mesurer l'erreur latérale.",
				"Recalibrer et noter le delta.",
			}
		),
		scenario(
			"Un joint torique comprimé perd son rebond élastique plus vite après cycles en salle.",
			"Mesure d'épaisseur / rebond avant / après N cycles salle vs hors salle.",
			{
				"Mesures initiales.",
				"N cycles en salle.",
				"Remesurer.",
				"Comparer hors salle.",
			}
		),
		scenario(
			"Une ampoule témoin grille plus tôt sous tension nominale près du sujet.",
			"Deux ampoules identiques ; temps jusqu'à grillage ; A/B salle.",
			{
				"Run hors salle ; temps.",
				"Run salle ; temps.",
				"Comparer.",
				"Couper le circuit dès grillage.",
			}
		),
		scenario(
			"Un ventilateur USB change de régime (tr/min) sans commande pendant l'exposition.",
			"Tachymètre optique / audio ; courbe tr/min.",
			{
				"Régime baseline.",
				"Exposition ; logger tr/min.",
				"Noter écarts.",
				"Contrôle post.",
			}
		),
		scenario(
			"Un cadenas à combinaison « oublié » en salle devient plus dur à manœuvrer après exposition.",
			"Couple de rotation subjectif + compteur de tentatives avant / après.",
			{
				"Baseline manœuvre.",
				"Exposition durée fixe.",
				"Retester manœuvre.",
				"Comparer hors salle.",
			}
		),
		scenario(
			"Un ruban adhésif témoin perd son pouvoir collant plus vite après cycles en salle.",
			"Tests pelage standardisés pré/post ; A/B salle.",
			{
				"Pelage pré.",
				"Cycles / exposition.",
				"Pelage post.",
				"Comparer hors salle.",
			}
		),
		scenario(
			"Une pile bouton dans un boîtier fermé se décharge plus vite en salle.",
			"Tension pile loggée ; boîtier scellé salle vs sas.",
			{
				"Tension initiale.",
				"Fenêtre d'exposition.",
				"Tension finale.",
				"Comparer.",
			}
		),
		scenario(
			"Un interrupteur mécanique « faux-contact » plus souvent pendant l'exposition.",
			"Compteur d'ouvertures/fermetures + détection faux-contact.",
			{
				"Baseline faux-contacts.",
				"Exposition ; compter.",
				"Comparer.",
				"Inspecter l'interrupteur.",
			}
		),
		scenario(
			"Une courroie / élastique de test se détend (longueur à vide) après session salle.",
			"Mesure longueur à vide pré/post ; run salle vs hors.",
			{
				"Mesure pré.",
				"Session cycles.",
				"Mesure post.",
				"Comparer.",
			}
		),
		scenario(
			"Un roulement à billes témoin devient plus bruyant après cycles en salle.",
			"Audio contact + cycles ; spectre bruit pré/post.",
			{
				"Audio pré.",
				"N cycles salle.",
				"Audio post.",
				"Comparer hors salle.",
			}
		),
		scenario(
			"Une impression 3D témoin se déforme (warping) plus en salle pendant refroidissement.",
			"Pièces jumelles refroidies salle vs sas ; mesures géométriques.",
			{
				"Imprimer jumeaux.",
				"Refroidir A/B.",
				"Mesurer déformation.",
				"Comparer.",
			}
		),
		scenario(
			"Un fusible témoin grille plus tôt sous courant nominal en salle.",
			"Banc courant constant ; temps jusqu'à fusion A/B.",
			{
				"Run sas ; temps.",
				"Run salle ; temps.",
				"Comparer.",
				"Couper immédiatement.",
			}
		),
		scenario(
			"Un joint silicone extrudé durcit plus vite en salle (test durometry approximate).",
			"Échantillons frais ; dureté relative à T+30 / T+60.",
			{
				"Préparer jumeaux.",
				"Vieillir salle vs sas.",
				"Tester dureté.",
				"Comparer.",
			}
		),
		scenario(
			"Un zip / fermeture éclair témoin résiste moins après cycles en salle.",
			"Cycles ouverture ; force de rupture / coincement.",
			{
				"Baseline cycles.",
				"Cycles salle.",
				"Tester coincement.",
				"Comparer sas.",
			}
		),
		scenario(
			"Une colle cyano test sur coupons sèche plus vite en salle.",
			"Temps de prise tactile ; A/B.",
			{
				"Appliquer colle jumeaux.",
				"T° contrôlée.",
				"Chrono prise.",
				"Comparer.",
			}
		),
		scenario(
			"Un ventilateur PC change de courbe PWM spontanément en salle.",
			"Log PWM/RPM carte témoin idle.",
			{
				"Baseline RPM.",
				"Exposition ; log.",
				"Pics/anomalies.",
				"Post.",
			}
		),
		scenario(
			"Une règle métallique se dilate / mesure faux vs règle fibre en salle.",
			"Mesure étalon ; écart métal vs fibre.",
			{
				"Mesurer étalon hors.",
				"Remesurer salle.",
				"Écart instruments.",
				"Noter.",
			}
		),
	},
	soc = {
		scenario(
			"Après consigne orale unique, la cohorte Classe-D obéit plus vite (ou refuse) selon l'exposition au sujet.",
			"Chrono consigne → exécution ; groupe exposé vs groupe témoin (même consigne).",
			{
				"Séparer cohorte exposée / témoin ; brief identique.",
				"Exposer le groupe expérimental.",
				"Donner la consigne ; chronométrer.",
				"Comparer délais et taux de refus.",
			}
		),
		scenario(
			"Une consigne orale se déforme en rumeur en moins de 10 minutes dans le groupe exposé.",
			"Message source remis à une seule Classe-D ; recovery orale en chaîne ; score de fidélité.",
			{
				"Lire le message à la Classe-D n°1 uniquement.",
				"Laisser circuler 10 minutes.",
				"Recueillir la version finale.",
				"Scorer les écarts vs source.",
			}
		),
		scenario(
			"Deux Classes-D forment une alliance ou un conflit mesurable après exposition conjointe.",
			"Grille d'observation (proximité, parole, gestes) toutes les 60 s.",
			{
				"Baseline 3 minutes sans sujet.",
				"Exposition conjointe chronométrée.",
				"Observer 5 minutes post avec la grille.",
				"Classer : neutre / alliance / conflit.",
			}
		),
		scenario(
			"Une Classe-D imite un geste du sujet sans consigne, plus souvent qu'en condition témoin.",
			"Catalogue de gestes du sujet ; comptage d'imitations ; run avec / sans visibilité du sujet.",
			{
				"Définir 3 gestes cibles observables.",
				"Exposition visuelle ; compter les imitations.",
				"Run contrôle sans vue sur le sujet.",
				"Comparer les fréquences.",
			}
		),
		scenario(
			"Le groupe développe une aversion collective à une zone ou un objet après une exposition courte.",
			"Choix forcé zone A/B ou objet A/B avant / après ; temps passé et refus.",
			{
				"Mesurer préférences initiales.",
				"Exposition liée à une zone / objet.",
				"Retest de préférence.",
				"Noter refus et discours associés.",
			}
		),
		scenario(
			"Le stress verbal observé monte au-delà du seuil pendant l'exposition, puis se maintient ou redescend.",
			"Échelle observateur toutes les 2 min ; brief identique ; pas de consigne stressante ajoutée.",
			{
				"Baseline stress 4 minutes.",
				"Exposition ; scoring continu.",
				"Post-exposition 4 minutes.",
				"Tracer la courbe et le temps au-dessus du seuil.",
			}
		),
		scenario(
			"Une hiérarchie spontanée apparaît dans le groupe D après une exposition courte.",
			"Grille dominance (prise de parole, position spatiale) avant / après.",
			{
				"Baseline 5 min.",
				"Exposition courte.",
				"Observer 5 min post.",
				"Coder la hiérarchie émergente.",
			}
		),
		scenario(
			"Le temps de réaction à une alarme baisse ou monte nettement après exposition.",
			"Alarme test chronométrée avant / après ; même consigne de réaction.",
			{
				"Mesurer le temps de réaction pré.",
				"Exposition.",
				"Alarme post ; chrono.",
				"Comparer.",
			}
		),
		scenario(
			"Un mensonge détecté par observateur augmente après contact avec le sujet.",
			"Questionnaire à réponses contrôlées ; score de mensonge observateur avant / après.",
			{
				"Questionnaire pré.",
				"Exposition / contact protocolisé.",
				"Questionnaire post.",
				"Comparer les scores.",
			}
		),
		scenario(
			"Le groupe développe une aversion collective à une consigne orale associée à l'exposition.",
			"Associer une phrase neutre à l'exposition ; tester l'obéissance à cette phrase plus tard.",
			{
				"Mesurer l'obéissance à la phrase (pré).",
				"Exposition liée à la phrase.",
				"Retester l'obéissance.",
				"Noter refus et discours.",
			}
		),
		scenario(
			"Les Classes-D se tiennent plus proches les unes des autres après exposition (agrégation).",
			"Mesure distances inter-individus avant / après (photo zenith si possible).",
			{
				"Photo / mesures pré.",
				"Exposition.",
				"Mesures post.",
				"Quantifier l'agrégation.",
			}
		),
		scenario(
			"Une consigne chuchotée se propage plus vite post-exposition qu'une consigne criée (contre-intuitif à tester).",
			"Deux modes de consigne ; délai de propagation dans le groupe.",
			{
				"Mesurer propagation criée (pré).",
				"Exposition.",
				"Mesurer chuchotée (post) et/ou design croisé.",
				"Comparer délais.",
			}
		),
		scenario(
			"Le taux de questions posées à l'opérateur augmente après exposition (recherche de cadre).",
			"Compter questions / 5 min avant vs après.",
			{
				"Fenêtre pré ; compter.",
				"Exposition.",
				"Fenêtre post ; compter.",
				"Comparer.",
			}
		),
		scenario(
			"Une Classe-D « leader » émerge et monopolise la parole post-exposition.",
			"Parts de parole chronométrées par individu avant / après.",
			{
				"Baseline parts de parole.",
				"Exposition.",
				"Remesurer 5 min.",
				"Identifier le leader.",
			}
		),
		scenario(
			"Les Classes-D adoptent un vocabulaire commun (mots témoins) post-exposition.",
			"Liste de mots libres avant / après ; overlap lexical.",
			{
				"Recueil lexical pré.",
				"Exposition.",
				"Recueil post.",
				"Mesurer overlap.",
			}
		),
		scenario(
			"Le temps avant qu'une Classe-D parle en premier diminue après exposition (désinhibition).",
			"Chrono première prise de parole sur prompt neutre.",
			{
				"Prompt pré ; chrono.",
				"Exposition.",
				"Prompt post ; chrono.",
				"Comparer.",
			}
		),
		scenario(
			"Une tâche de confiance (tomber en arrière) réussit plus/moins post-exposition.",
			"Essais confiance chronométrés / réussis avant après (tapis).",
			{
				"Essais pré.",
				"Exposition.",
				"Essais post.",
				"Comparer réussite.",
			}
		),
		scenario(
			"Le groupe sanctionne plus vite un déviant de norme après exposition.",
			"Micro-norme instaurée ; mesurer latence de sanction sociale.",
			{
				"Instaurer norme.",
				"Exposition.",
				"Introduire déviant scripté.",
				"Chrono sanction.",
			}
		),
		scenario(
			"Le groupe invente une règle informelle post-exposition et la fait respecter.",
			"Observer émergence de règle ; coder sanctions.",
			{
				"Exposition.",
				"Observation libre 8 min.",
				"Coder règle émergente.",
				"Noter sanctions.",
			}
		),
		scenario(
			"Les Classes-D sous-estiment le temps écoulé pendant l'exposition (distorsion temporelle).",
			"Estimation durée vs chrono réel ; exposé vs témoin.",
			{
				"Annoncer tâche durée inconnue.",
				"Exposer / contrôle.",
				"Demander estimation.",
				"Comparer erreurs.",
			}
		),
		scenario(
			"Le taux de contact tactile entre D augmente post-exposition (réassurance).",
			"Comptage contacts tactiles / 5 min avant après.",
			{
				"Baseline contacts.",
				"Exposition.",
				"Post compter.",
				"Comparer.",
			}
		),
		scenario(
			"Une consigne écrite est mieux suivie qu'une consigne orale après exposition (canal).",
			"A/B écrite vs orale post-exposition ; compliance.",
			{
				"Exposition.",
				"Consigne orale groupe A.",
				"Écrite groupe B.",
				"Comparer compliance.",
			}
		),
		scenario(
			"Le groupe crée un chant / slogan spontané post-exposition (cohésion bizarre).",
			"Observer émergence slogan ; fréquence reprises.",
			{
				"Exposition.",
				"Observation 8 min.",
				"Noter slogan.",
				"Compter reprises.",
			}
		),
		scenario(
			"Les D évitent le contact oculaire avec l'opérateur plus souvent après.",
			"Comptage contacts oculaires / 3 min pré-post.",
			{
				"Baseline.",
				"Exposition.",
				"Post compter.",
				"Comparer.",
			}
		),
		scenario(
			"Une tâche de puzzle groupe va plus vite post-exposition (coordination) ou plus lent — mesurer.",
			"Puzzle groupe chronométré pré/post.",
			{
				"Puzzle pré.",
				"Exposition.",
				"Puzzle post.",
				"Comparer temps.",
			}
		),
		scenario(
			"Le leader informel change après exposition (vote sociométrique).",
			"Vote « qui décide » avant/après.",
			{
				"Vote pré.",
				"Exposition.",
				"Vote post.",
				"Comparer leader.",
			}
		),
	},
}

--------------------------------------------------------------------
-- Banques SCP (scénarios liés)
--------------------------------------------------------------------

--------------------------------------------------------------------
-- Générateur
--------------------------------------------------------------------
--[[
Choisit un scénario : banque SCP si connue, sinon domaine.
@param domain string
@param scp table|nil
@return table|nil
]]
local function pickScenario(domain, scp)
	if scp and istable(scp.scenarios) and #scp.scenarios > 0 then
		return pick(scp.scenarios)
	end
	local domains = LD_Intranet.ExperienceProtocolPool.domains or {}
	local dom = domains[domain] or domains.bio
	return pick(dom)
end

--[[
Génère un protocole éditable (un scénario cohérent).
@param domain string
@param subjectType string
@param subjectRef string
@param clearance number
@return string
]]
function LD_Intranet.GenerateExperienceProtocol(domain, subjectType, subjectRef, clearance)
	domain = string.lower(tostring(domain or "bio"))
	subjectType = tostring(subjectType or "free")
	subjectRef = string.Trim(tostring(subjectRef or ""))
	clearance = math.Clamp(math.floor(tonumber(clearance) or 0), 0, 5)

	local pool = LD_Intranet.ExperienceProtocolPool
	local scpKey = LD_Intranet.NormalizeExperienceScpKey(subjectRef)
	local scp = (scpKey ~= "" and pool.scp[scpKey]) or nil
	local sc = pickScenario(domain, scp) or pickScenario("bio", nil)

	local hyp = (sc and sc.hyp) or "Une réponse mesurable apparaît après exposition contrôlée."
	local method = (sc and sc.method) or "Observation chronométrée derrière vitre / caméra."
	local steps = (sc and istable(sc.steps) and sc.steps) or {
		"Baseline sans exposition.",
		"Phase de test chronométrée.",
		"Relevé des mesures.",
		"Sécurisation et journal.",
	}

	local domInfo = LD_Intranet.GetResearchDomain and LD_Intranet.GetResearchDomain(domain)
	local domLabel = (domInfo and domInfo.label) or domain

	local typeLabel = "Libre"
	local subjLine
	if subjectType == "scp_player" or subjectType == "scp_object" then
		typeLabel = subjectType == "scp_player" and "SCP joueur" or "SCP objet"
		if scp and scp.label then
			subjLine = scp.label
		elseif subjectRef ~= "" then
			subjLine = scpKey ~= "" and ("SCP-" .. string.upper(scpKey)) or subjectRef
		else
			subjLine = "SCP (à préciser)"
		end
	else
		subjLine = subjectRef ~= "" and subjectRef or "Sujet libre (à préciser)"
	end

	local lines = {
		subjLine .. " · " .. typeLabel .. " · " .. domLabel .. " · ACC." .. tostring(clearance),
		"",
		"1. Hypothèse",
		hyp,
		"",
		"2. Méthode",
		method,
		"",
		"3. Étapes",
	}
	for i, s in ipairs(steps) do
		lines[#lines + 1] = tostring(i) .. ") " .. tostring(s)
	end

	return table.concat(lines, "\n")
end

