-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_experience_protocols_scp_03.lua
-- LD Intranet · banques SCP protocoles (partie 3/6)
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

SCP["247"] = scpBank("SCP-247", {
	scenario(
		"247 paraît inoffensif jusqu'à un seuil de proximité ; l'attaque se déclenche après T secondes sous D mètres.",
		"Distance marquée ; Classe-D approche par paliers derrière barreaux ; chrono jusqu'à bascule.",
		{
			"Confirmer barreaux / issues.",
			"Approche palier par palier ; chronométrer.",
			"À la bascule : retrait et fin de run.",
			"Noter couple (distance, temps).",
		}
	),
	scenario(
		"Un leurre olfactif retarde ou accélère l'attaque selon le type d'odeur.",
		"A/B deux leurres olfactifs ; même distance ; chrono jusqu'à bascule.",
		{
			"Run leurre A.",
			"Reset sécurisé.",
			"Run leurre B.",
			"Comparer les délais.",
		}
	),
	scenario(
		"Sans approche sous le seuil, 247 reste passif pendant une fenêtre de 8 minutes.",
		"Observation hors seuil ; checklist d'activité ; pas d'approche.",
		{
			"Positionner hors seuil.",
			"Observer 8 min.",
			"Cocher toute activité atypique.",
			"Clôturer.",
		}
	),
	scenario(
		"Une Classe-D qui fuit au premier signe retarde la blessure vs une Classe-D qui reste figée (protocole barreaux).",
		"Consigne fuite vs consigne gel ; chrono et issue (blessure évitée oui/non).",
		{
			"Brief consigne du run.",
			"Atteindre le seuil avec prudence.",
			"Appliquer fuite ou gel.",
			"Comparer issues ; soins si besoin.",
		}
	),
	scenario(
		"Le délai d'attaque diminue si la même Classe-D répète l'approche (sensibilisation).",
		"Deux approches espacées ; même Classe-D ; chrono.",
		{
			"Première approche ; chrono.",
			"Pause.",
			"Seconde approche ; chrono.",
			"Stop si trop court / dangereux.",
		}
	),
	scenario(
		"Derrière barreaux renforcés, la bascule est observable sans contact immédiat avec le personnel.",
		"Observation barreaux ; grille pré-attaque (posture, regard, tension).",
		{
			"Approche contrôlée Classe-D.",
			"Scorer les signes pré-attaque.",
			"Retrait avant contact aux barreaux si possible.",
			"Journaliser.",
		}
	),
	scenario(
		"Un leurre alimentaire distant retarde l'attaque sur la Classe-D proche.",
		"Loroire alimentaire vs aucun ; chrono jusqu'à bascule sur la Classe-D.",
		{
			"Run sans leurre.",
			"Run avec leurre distant.",
			"Comparer.",
			"Ne pas laisser atteindre la Classe-D.",
		}
	),
	scenario(
		"247 feint l'innocuité plus longtemps si la Classe-D parle d'une voix douce.",
		"A/B voix douce vs voix forte ; chrono bascule.",
		{
			"Run voix douce.",
			"Run voix forte.",
			"Comparer.",
			"Barreaux renforcés.",
		}
	),
	scenario(
		"La bascule est précédée de signes (immobilité, fixation) codables 10–20 s avant.",
		"Grille pré-attaque ; corrélation temporelle avec la bascule.",
		{
			"Approche prudente.",
			"Scorer les signes.",
			"Noter l'heure de bascule.",
			"Mesurer le préavis moyen.",
		}
	),
	scenario(
		"Sans Classe-D, 247 reste passif même en présence d'opérateurs derrière vitre.",
		"Observation 8 min opérateurs seuls ; checklist activité.",
		{
			"Pas de Classe-D.",
			"Observer 8 min.",
			"Cocher activité.",
			"Clôturer.",
		}
	),
	scenario(
		"247 feint le sommeil / l'innocuité plus longtemps le matin RP que le soir — si pattern, le documenter.",
		"Sessions matin vs soir ; chrono jusqu'à bascule à distance fixe.",
		{
			"Session matin.",
			"Session soir.",
			"Comparer.",
			"Noter conditions (faim, bruit).",
		}
	),
	scenario(
		"Un jouet / balle jeté détourne brièvement l'attention avant bascule.",
		"Jet de leurre ; chrono gain avant bascule vs sans leurre.",
		{
			"Run sans leurre.",
			"Run avec leurre.",
			"Comparer délais.",
			"Barreaux.",
		}
	),
	scenario(
		"La bascule est plus rapide si la Classe-D tourne le dos (vulnérabilité perçue).",
		"A/B face vs dos à distance de seuil.",
		{
			"Run face.",
			"Run dos.",
			"Comparer.",
			"Extraction immédiate.",
		}
	),
	scenario(
		"Post-attaque sur leurre, 247 reste en hypervigilance mesurable X minutes.",
		"Grille vigilance post-bascule sur leurre (pas sur humain si évitable).",
		{
			"Bascule sur leurre.",
			"Scorer vigilance 5–10 min.",
			"Noter demi-retour.",
			"Reset salle.",
		}
	),
	scenario(
		"247 ignore un mannequin plus longtemps qu'une Classe-D réelle à même distance.",
		"A/B mannequin vs D ; chrono bascule / intérêt.",
		{
			"Run mannequin.",
			"Run D.",
			"Comparer.",
			"Barreaux.",
		}
	),
	scenario(
		"Une pluie sonore (eau) dérange 247 et retarde l'approche (si SOP).",
		"A/B avec / sans pluie sonore ; chrono.",
		{
			"Run silence.",
			"Run pluie sonore.",
			"Comparer.",
			"Assécher salle.",
		}
	),
	scenario(
		"Le ratio temps feinte innocuité / temps prédateur se mesure au fil des runs.",
		"Coder phases sur 3 runs ; ratios.",
		{
			"Run 1 ; phases.",
			"Run 2–3 ; phases.",
			"Calculer ratios.",
			"Archiver.",
		}
	),
	scenario(
		"Interdiction de doigts à travers les barreaux (drill).",
		"Checklist distance doigts ; brief D.",
		{
			"Brief.",
			"Marquer ligne doigts.",
			"Surveiller.",
			"Sanctionner franchissement.",
		}
	),
	scenario(
		"247 feint une blessure / faiblesse pour attirer (leurre comportemental).",
		"Coder feintes ; latence si D s'approche par compassion.",
		{
			"Observer feintes.",
			"Si D approche : chrono bascule.",
			"Extraire.",
			"Brief anti-compassion.",
		}
	),
	scenario(
		"Nourriture derrière vitre détourne sans ouvrir le contact.",
		"Loroire alimentaire vitré ; chrono d'attention vs D.",
		{
			"Présenter leurre vitré.",
			"Mesurer attention.",
			"Comparer à présence D.",
			"Retirer.",
		}
	),
	scenario(
		"Bruit métallique de cadenas agite 247 plus que parole (startle).",
		"A/B cadenas vs parole ; agitation.",
		{
			"Run parole.",
			"Run cadenas.",
			"Comparer.",
			"Barreaux.",
		}
	),
	scenario(
		"Post-bascule : attendre période réfractaire avant nettoyage proche barreaux.",
		"SOP délai ; checklist.",
		{
			"Bascule.",
			"Chrono réfractaire.",
			"Puis nettoyer.",
			"Signer.",
		}
	),
	scenario(
		"247 ignore musique classique plus qu'un cri d'enfant factice (leurre audio) — éthique SOP.",
		"A/B musiques/leurres autorisés ; attention.",
		{
			"Valider leurres éthiques.",
			"Tester A/B.",
			"Comparer attention.",
			"Barreaux.",
		}
	),
	scenario(
		"Timer visible pour D (« recule à 10 ») améliore survie comportementale.",
		"Avec/sans timer ; succès retrait.",
		{
			"Run sans timer.",
			"Run timer.",
			"Comparer succès.",
			"Brief D.",
		}
	),
	scenario(
		"247 fixe une caméra comme un œil : biais d'attention matériel.",
		"Caméra on/off visible ; fixation.",
		{
			"Cam off.",
			"Cam on visible.",
			"Noter fixation.",
			"Masquer cams si besoin.",
		}
	),
	scenario(
		"Nettoyage sang factice post-run (si utilisé) avant autre équipe (contamination RP).",
		"Checklist clean ; photos before/after.",
		{
			"Fin run.",
			"Clean SOP.",
			"Photos.",
			"Clear.",
		}
	),
})

SCP["457"] = scpBank("SCP-457", {
	scenario(
		"Sans combustible accessible, 457 diminue d'intensité ; avec matériau inflammable à proximité, la température ambiante monte.",
		"Mesure IR continue ; A/B présence / absence de matériaux inflammables (dose contrôlée).",
		{
			"IR ambient ; run sans combustible.",
			"Introduire matériau prévu ; suivre T°.",
			"Retirer ; temps de baisse.",
			"Extinction / confinement selon consigne.",
		}
	),
	scenario(
		"457 cherche activement une source de combustion visible (orientation / déplacement).",
		"Source contrôlée derrière protection ; noter orientation et tentatives d'approche.",
		{
			"Baseline sans source.",
			"Présenter la source protégée.",
			"Noter orientation / approche.",
			"Retirer la source ; reconfiner.",
		}
	),
	scenario(
		"Le temps de reprise après extinction contrôlée est mesurable.",
		"Extinction protocolisée ; chrono jusqu'à reprise d'intensité IR définie.",
		{
			"Atteindre une intensité cible.",
			"Extinction contrôlée.",
			"Chrono de reprise.",
			"Stop si reprise hors enveloppe.",
		}
	),
	scenario(
		"Plus la masse de combustible est élevée (dans la limite autorisée), plus le pic IR est haut.",
		"Deux doses autorisées ; pics IR comparés.",
		{
			"Dose faible ; pic IR.",
			"Reset.",
			"Dose plus haute autorisée ; pic IR.",
			"Comparer ; ne jamais dépasser la dose max site.",
		}
	),
	scenario(
		"Sans oxygène local (couverture / sas), 457 s'affaiblit plus vite qu'à l'air libre.",
		"Mesure IR en configuration air libre vs réduction O₂ protocolisée.",
		{
			"Run air libre ; courbe IR.",
			"Run réduction O₂ ; courbe.",
			"Comparer.",
			"Rétablir l'atmosphère nominale.",
		}
	),
	scenario(
		"Les Classes-D à distance sûre rapportent une chaleur radiative croissante corrélée à l'IR.",
		"Échelle de chaleur perçue + IR ; Classe-D hors zone de brûlure.",
		{
			"Baseline perçue + IR.",
			"Monter l'intensité via protocole autorisé.",
			"Rescorer perception.",
			"Retrait si inconfort.",
		}
	),
	scenario(
		"457 ignore un leurre lumineux froid (LED) au profit d'une flamme réelle protégée.",
		"A/B LED vs flamme protégée ; orientation dominante.",
		{
			"Présenter LED.",
			"Présenter flamme protégée.",
			"Noter l'orientation.",
			"Éteindre / retirer.",
		}
	),
	scenario(
		"Une pluie d'eau brumisée réduit l'intensité IR plus vite qu'un simple éloignement.",
		"A/B éloignement vs brumisation autorisée ; courbe IR.",
		{
			"Atteindre intensité cible.",
			"Run éloignement.",
			"Run brumisation.",
			"Comparer baisses.",
		}
	),
	scenario(
		"457 tente de suivre le combustible lorsqu'on le déplace lentement derrière protection.",
		"Déplacement lent du combustible protégé ; tracer le suivi.",
		{
			"Présenter combustible.",
			"Déplacer lentement.",
			"Tracer le suivi.",
			"Retirer hors portée.",
		}
	),
	scenario(
		"Sans aucun combustible ni flamme, l'intensité IR dérive lentement à la baisse.",
		"Observation 10 min sans apport ; courbe IR.",
		{
			"Baseline IR.",
			"Aucune source 10 min.",
			"Tracer la baisse.",
			"Ne pas réalimenter.",
		}
	),
	scenario(
		"457 se fragmente / se réduit en plusieurs foyers si on disperse le combustible (risque).",
		"Dose unique vs dispersion contrôlée minimale ; compter foyers IR.",
		{
			"Run dose unique.",
			"Run dispersion minimale autorisée.",
			"Compter foyers.",
			"Recombiner / éteindre selon SOP.",
		}
	),
	scenario(
		"Un extincteur CO₂ produit un temps d'affaiblissement différent d'une couverture anti-feu.",
		"A/B CO₂ vs couverture ; courbe IR post.",
		{
			"Atteindre intensité cible.",
			"Méthode A.",
			"Méthode B sur run séparé.",
			"Comparer.",
		}
	),
	scenario(
		"457 ignore l'eau stagnante froide mais réagit à la vapeur / chaleur résiduelle.",
		"Présenter eau froide vs source chaude protégée ; orientation.",
		{
			"Test eau froide.",
			"Test source chaude.",
			"Noter orientation.",
			"Sécuriser.",
		}
	),
	scenario(
		"Le plafond / extraction aspirent des particules ; filtres noircissent plus vite post-run.",
		"Photo filtres avant / après ; ΔP.",
		{
			"Photo + ΔP pré.",
			"Run 457 contrôlé.",
			"Photo + ΔP post.",
			"Remplacer filtres si besoin.",
		}
	),
	scenario(
		"457 monte en intensité si on ouvre un apport d'air (O₂) de façon contrôlée.",
		"Vanne air ; courbe IR vs ouverture.",
		{
			"IR baseline.",
			"Ouvrir air dosé.",
			"Suivre IR.",
			"Refermer / éteindre.",
		}
	),
	scenario(
		"Un rideau ignifugé limite la propagation radiative vers les opérateurs.",
		"Mesure IR derrière / devant rideau.",
		{
			"Sans rideau ; IR opérateur.",
			"Avec rideau ; IR.",
			"Comparer.",
			"Standardiser rideau.",
		}
	),
	scenario(
		"457 « meurt » visuellement avant de reprendre : ne pas déclarer fin trop tôt.",
		"Critère IR de fin ; faux négatifs si coupe visuelle seule.",
		{
			"Affaiblir 457.",
			"Attendre critère IR.",
			"Confirmer reprise ou non.",
			"SOP fin de run.",
		}
	),
	scenario(
		"Stock combustible sous clé ; inventaire avant/après (double témoin).",
		"Inventaire double ; réconciliation.",
		{
			"Comptage pré à deux.",
			"Run dosé.",
			"Comptage post à deux.",
			"Écart = incident.",
		}
	),
	scenario(
		"457 se dirige vers les reflets / surfaces brillantes chauffées au soleil simulé.",
		"Surfaces mates vs brillantes chauffées ; orientation.",
		{
			"Présenter mates.",
			"Présenter brillantes chaudes.",
			"Noter orientation.",
			"Sécuriser.",
		}
	),
	scenario(
		"Mesure CO / particules pendant run (santé ops).",
		"Détecteurs ; seuils abort.",
		{
			"Calibrer détecteurs.",
			"Run.",
			"Abort si seuil.",
			"Ventiler.",
		}
	),
	scenario(
		"Double extincteur prêt + opérateur dédié (rôle) avant tout combustible.",
		"Checklist rôles incendie.",
		{
			"Assigner rôles.",
			"Vérifier extincteurs.",
			"Go combustible.",
			"Run.",
		}
	),
	scenario(
		"Ne jamais « tester juste un peu plus » hors dose écrite — stop dose.",
		"Audit dose ; no creep.",
		{
			"Lire dose.",
			"Administrer exact.",
			"Stop.",
			"Tracer.",
		}
	),
	scenario(
		"457 croît vers câbles électriques gainés (attraction énergie) — cheminement.",
		"Câbles leurres gainés ; orientation.",
		{
			"Disposer câbles safe.",
			"Observer orientation.",
			"Séparer vrais câbles.",
			"Sécuriser.",
		}
	),
	scenario(
		"Brume glycol (si SOP) visualise panaches thermiques.",
		"Brume + IR ; structures de panache.",
		{
			"Activer brume SOP.",
			"IR panache.",
			"Documenter.",
			"Ventiler.",
		}
	),
	scenario(
		"Ops dédié « water curtain » prêt sur vanne (rôle).",
		"Drill vanne ; temps d'activation.",
		{
			"Assigner rôle.",
			"Drill activation.",
			"Mesurer temps.",
			"Run réel ready.",
		}
	),
	scenario(
		"Jamais combustible en présence d'alarme incendie site active (interlock).",
		"Checklist interlock alarme.",
		{
			"Vérifier alarme status.",
			"No-go si active.",
			"Sinon run.",
			"Tracer.",
		}
	),
})

SCP["507"] = scpBank("SCP-507", {
	scenario(
		"507 disparaît / bascule de réalité après un délai moyen T ; un objet tenu disparaît avec lui ou reste — à déterminer.",
		"Surveillance continue ; inventaire objets avant / après ; debrief au retour.",
		{
			"Inventaire et photo des objets.",
			"Surveillance jusqu'à disparition ; noter l'heure.",
			"Au retour : inventaire + debrief.",
			"Comparer objets disparus / restés.",
		}
	),
	scenario(
		"Le récit de 507 au retour contient des détails falsifiables d'un « ailleurs ».",
		"Grille de détails (lieux, objets, durée subjective) ; comparaison entre sessions.",
		{
			"Debrief structuré au retour.",
			"Coder les détails.",
			"Comparer à la session précédente.",
			"Archiver l'audio.",
		}
	),
	scenario(
		"Un objet ancré au sol (non tenu) ne disparaît pas avec 507.",
		"Objet tenu vs objet ancré ; inventaire post-transition.",
		{
			"Disposer objet tenu + objet ancré.",
			"Attendre transition.",
			"Inventaire au retour / post.",
			"Comparer.",
		}
	),
	scenario(
		"Le délai moyen avant transition se raccourcit si 507 est stressé (stimulus contrôlé).",
		"A/B calme vs stimulus de stress léger ; chrono jusqu'à disparition.",
		{
			"Run calme ; chrono.",
			"Run stress léger ; chrono.",
			"Comparer.",
			"Soins / debrief.",
		}
	),
	scenario(
		"La durée d'absence est statistiquement variable mais journalisable sur plusieurs runs.",
		"Trois transitions ; chrono absence ; pas d'entrée dans la zone pendant absence.",
		{
			"Run 1 ; chrono absence.",
			"Runs 2 et 3.",
			"Calculer moyenne / min / max.",
			"Interdiction zone pendant absence.",
		}
	),
	scenario(
		"Au retour, 507 présente parfois un objet non inventorié (contamination anomale) — à confiner.",
		"Inspection corporelle / poches au retour ; confinement de tout objet nouveau.",
		{
			"Checklist d'inspection retour.",
			"Confiner tout objet non listé.",
			"Interview sur l'origine.",
			"Ne pas activer l'objet.",
		}
	),
	scenario(
		"507 anticipe parfois verbalement une transition (« bientôt ») avec un taux corrélé aux disparitions réelles.",
		"Coder les annonces ; corréler aux transitions dans les 10 min.",
		{
			"Enregistrer le discours.",
			"Noter les annonces.",
			"Horodater les transitions.",
			"Corréler.",
		}
	),
	scenario(
		"Un harnais / filin non ancré disparaît plus souvent qu'un filin ancré au sol.",
		"Filin tenu vs ancré ; inventaire post-transition.",
		{
			"Équiper les deux types.",
			"Attendre transition.",
			"Inventaire.",
			"Comparer.",
		}
	),
	scenario(
		"Au retour, l'orientation spatiale de 507 (face porte / mur) est non aléatoire.",
		"Marquer orientations de retour sur 6 transitions.",
		{
			"Transition 1–2 ; noter orientation.",
			"Continuer jusqu'à 6.",
			"Tester l'uniformité.",
			"Archiver.",
		}
	),
	scenario(
		"Une conversation intense retarde la transition moyenne vs silence.",
		"A/B interview vs silence ; chrono jusqu'à disparition.",
		{
			"Run silence.",
			"Run interview.",
			"Comparer.",
			"Sécurité zone pendant absence.",
		}
	),
	scenario(
		"507 ramène parfois une odeur / poussière non locale sur les vêtements (swab).",
		"Swabs vêtements pré / post retour ; comparaison macro / odeur EPI.",
		{
			"Swab pré.",
			"Attendre transition + retour.",
			"Swab post.",
			"Confiner vêtements si anomalie.",
		}
	),
	scenario(
		"Le compte rendu « durée subjective » diverge du chrono réel d'absence.",
		"Demander durée subjective ; comparer au chrono.",
		{
			"Chronométrer l'absence.",
			"Au retour : estimation subjective.",
			"Comparer.",
			"Archiver l'écart.",
		}
	),
	scenario(
		"Attacher un tracker GPS / balise (si autorisé) : la balise reste ou disparaît ?",
		"Balise non ancrée vs ancrée ; inventaire post.",
		{
			"Équiper balises.",
			"Transition.",
			"Inventaire.",
			"Comparer ancrée / non ancrée.",
		}
	),
	scenario(
		"Deux transitions rapprochées fatiguent 507 (échelle) plus qu'une seule.",
		"Échelle fatigue après 1 vs après 2 transitions.",
		{
			"Transition 1 ; échelle.",
			"Transition 2 si safe ; échelle.",
			"Comparer.",
			"Stop médical si besoin.",
		}
	),
	scenario(
		"507 laisse parfois une flaque / condensation au point de disparition.",
		"Inspection sol au point ; photo + swab.",
		{
			"Marquer position pré.",
			"Post-disparition inspecter.",
			"Documenter résidu.",
			"Nettoyer SOP.",
		}
	),
	scenario(
		"Un décompte à voix haute par 507 précède souvent la transition.",
		"Coder décomptes ; corréler aux disparitions.",
		{
			"Enregistrer.",
			"Marquer décomptes.",
			"Horodater transitions.",
			"Corréler.",
		}
	),
	scenario(
		"Interdiction d'objets ACC critiques non ancrés sur 507 pendant les tests.",
		"Checklist objets ancrés / interdits.",
		{
			"Inspecter objets.",
			"Ancrer ou retirer.",
			"Valider.",
			"Autoriser transition.",
		}
	),
	scenario(
		"Au retour, check médical standard (T°, lucidity) avant debrief long.",
		"Checklist médicale courte obligatoire.",
		{
			"Retour.",
			"Check médical.",
			"Clear ou soins.",
			"Puis debrief.",
		}
	),
	scenario(
		"507 dessine parfois le « ailleurs » : archiver dessins comme données.",
		"Fournir papier ; protocole archivage dessins.",
		{
			"Fournir kit dessin.",
			"Post-retour.",
			"Archiver.",
			"Analyser motifs.",
		}
	),
	scenario(
		"Transition pendant une phrase : la phrase reprend-elle au retour ?",
		"Encourager monologue ; noter reprise / reset discursif.",
		{
			"Monologue.",
			"Attendre transition.",
			"Au retour noter reprise.",
			"Coder.",
		}
	),
	scenario(
		"Balise RFID ancrée au banc vs portée : laquelle disparaît ?",
		"Deux balises ; inventaire post.",
		{
			"Installer.",
			"Transition.",
			"Inventaire.",
			"Comparer.",
		}
	),
	scenario(
		"Zone d'attente retour matelassée / safe pour éviter blessure à réapparition.",
		"Aménager zone ; checklist.",
		{
			"Préparer zone soft.",
			"Clear obstacles.",
			"Attendre retour.",
			"Check médical.",
		}
	),
	scenario(
		"507 cligne / tic facial pré-transition (précurseur moteur).",
		"Vidéo ; annoter tics pré-disparition.",
		{
			"Filmer.",
			"Annoter tics.",
			"Corréler transitions.",
			"Alerte précoce.",
		}
	),
	scenario(
		"Poids du fauteuil / sol : capteur de charge détecte disparition instantanée.",
		"Capteur charge ; timestamp disparition.",
		{
			"Calibrer charge.",
			"Attendre transition.",
			"Timestamp drop.",
			"Comparer visuel.",
		}
	),
	scenario(
		"Objets « souvenirs » D interdits sur 507 (perte ACC).",
		"Fouille objets D ; casiers.",
		{
			"Fouille.",
			"Casiers.",
			"Run.",
			"Inventaire retour.",
		}
	),
	scenario(
		"Au retour : 507 désorienté — protocole orientation (nom, lieu, année).",
		"Mini MMSE adapté ; clear.",
		{
			"Retour.",
			"Questions orientation.",
			"Clear/soins.",
			"Debrief.",
		}
	),
})

SCP["523"] = scpBank("SCP-523", {
	scenario(
		"Une Classe-D confond 523 avec un objet réel de la salle ; le temps de détection vrai vs mime diminue avec l'entraînement.",
		"Batterie d'objets témoins ; identification à l'aveugle chronométrée (plusieurs passes).",
		{
			"Disposer objets + 523 ; brief.",
			"Première passe ; chrono.",
			"Feedback minimal ; deuxième passe.",
			"Comparer temps passe 1 vs 2.",
		}
	),
	scenario(
		"Sans entraînement, le taux d'erreur d'identification dépasse 50 % sur une batterie de 6 objets.",
		"Six objets + 523 ; une seule passe ; taux d'erreur.",
		{
			"Disposer la batterie.",
			"Passe unique.",
			"Calculer le taux d'erreur.",
			"Révéler et sécuriser 523.",
		}
	),
	scenario(
		"Un indice tactile (gant) améliore la détection vs indice visuel seul.",
		"A/B visuel seul vs visuel + toucher protégé ; chrono et erreurs.",
		{
			"Run visuel.",
			"Run tactile protégé.",
			"Comparer.",
			"Hygiène / confinement post-toucher.",
		}
	),
	scenario(
		"523 mime préférentiellement l'objet le plus manipulado récemment par la Classe-D.",
		"Faire manipuler un objet puis laisser 523 ; noter la forme mime.",
		{
			"Manipulation d'un objet cible.",
			"Fenêtre de mime.",
			"Identifier la forme.",
			"Confiner.",
		}
	),
	scenario(
		"Le temps de détection augmente si l'éclairage est réduit (sans tomber sous le seuil de sécurité).",
		"Même batterie ; éclairage nominal vs réduit autorisé ; chrono.",
		{
			"Run éclairage nominal.",
			"Run éclairage réduit.",
			"Comparer.",
			"Remettre l'éclairage nominal.",
		}
	),
	scenario(
		"Deux Classes-D en collaboration détectent 523 plus vite qu'une seule.",
		"A/B solo vs duo ; même batterie ; chrono première identification correcte.",
		{
			"Run solo.",
			"Run duo.",
			"Comparer.",
			"Debrief stratégie.",
		}
	),
	scenario(
		"523 mime plus souvent les objets brillants que les mats dans une batterie mixte.",
		"Batterie brillant/mat ; compter les mimes par catégorie sur plusieurs runs.",
		{
			"Disposer la batterie.",
			"Laisser mimer.",
			"Identifier.",
			"Compter par catégorie.",
		}
	),
	scenario(
		"Un délai d'observation trop court (< 20 s) augmente les erreurs d'identification.",
		"A/B 10 s vs 40 s d'observation avant choix.",
		{
			"Run 10 s.",
			"Run 40 s.",
			"Comparer erreurs.",
			"Révéler 523.",
		}
	),
	scenario(
		"523 change de mime si l'objet cible est retiré de la salle.",
		"Laisser mimer l'objet A ; retirer A ; observer le nouveau mime.",
		{
			"Mime sur A.",
			"Retirer A.",
			"Observer le switch.",
			"Confiner.",
		}
	),
	scenario(
		"Une Classe-D entraînée transfère sa performance à une nouvelle batterie d'objets.",
		"Entraînement batterie 1 ; test transfert batterie 2.",
		{
			"Entraîner sur batterie 1.",
			"Tester batterie 2 sans feedback.",
			"Mesurer le transfert.",
			"Confiner 523.",
		}
	),
	scenario(
		"523 mime aussi des objets partiellement occultés (sous drap) — difficulté accrue.",
		"Objets sous drap vs visibles ; taux d'erreur.",
		{
			"Batterie visible.",
			"Batterie occultée partielle.",
			"Comparer erreurs.",
			"Confiner 523.",
		}
	),
	scenario(
		"Un scanner / balance (masse) aide à détecter le mime si la masse diffère de l'objet réel.",
		"Pesée comparative objets vs suspects.",
		{
			"Peser réels.",
			"Peser suspects.",
			"Identifier écarts.",
			"Confirmer visuellement ensuite.",
		}
	),
	scenario(
		"523 peut mimer un outil dangereux : interdiction d'outils tranchants réels dans la batterie.",
		"Checklist batterie soft-only ; drill conformité.",
		{
			"Inspecter batterie.",
			"Retirer tout dangereux réel.",
			"Valider soft-only.",
			"Lancer l'ID test.",
		}
	),
	scenario(
		"La détection tactile gantée échoue si 523 mime la texture attendue.",
		"Objets même texture ; taux d'erreur tactile.",
		{
			"Sélectionner textures similaires.",
			"Test tactile.",
			"Mesurer erreurs.",
			"Combiner avec autre indice.",
		}
	),
	scenario(
		"523 mime un écran éteint plus volontiers qu'un écran allumé (ou l'inverse — mesurer).",
		"Batterie écrans on/off ; fréquences de mime.",
		{
			"Disposer on/off.",
			"Laisser mimer.",
			"Compter.",
			"Confiner.",
		}
	),
	scenario(
		"Un chien / robot suiveur (si dispo) détecte 523 mieux qu'une Classe-D naïve.",
		"Comparer taux de détection assistant vs D.",
		{
			"Run D naïve.",
			"Run assistant si dispo.",
			"Comparer.",
			"Confiner.",
		}
	),
	scenario(
		"Limiter le temps de présence de 523 en salle réduit les mimes non contrôlés.",
		"Time-box présence ; incidents de mime hors protocole.",
		{
			"Run long archive.",
			"Run time-box.",
			"Comparer incidents.",
			"Adopter time-box.",
		}
	),
	scenario(
		"Label « suspect » sur tout objet non inventorié en fin de run.",
		"Inventaire sortie ; quarantaine suspects.",
		{
			"Inventaire.",
			"Quarantaine non listés.",
			"Tester identité.",
			"Clear ou confiner.",
		}
	),
	scenario(
		"523 mime un extincteur : danger si on ne vérifie pas masse / étiquette.",
		"Batterie soft + vrai extincteur ancré hors reach ; procédure vérif.",
		{
			"Interdire vrais outils free.",
			"Si doute : vérifier masse.",
			"Quarantaine.",
			"Confiner 523.",
		}
	),
	scenario(
		"Temps de détection vs nombre d'objets (charge cognitive).",
		"Batteries 3 / 6 / 9 objets ; chrono détection.",
		{
			"Batterie 3.",
			"6.",
			"9.",
			"Tracer charge.",
		}
	),
	scenario(
		"Lumière stroboscopique (safe) dégrade la détection visuelle.",
		"A/B fixe vs strobe ; erreurs.",
		{
			"Run fixe.",
			"Run strobe safe.",
			"Comparer.",
			"Remettre fixe.",
		}
	),
	scenario(
		"Fin : scan salle entier + pointage inventaire à voix haute.",
		"Deux ops ; inventaire croisé.",
		{
			"Scan.",
			"Pointage A.",
			"Pointage B.",
			"Clear.",
		}
	),
	scenario(
		"523 mime une caméra allumée LED rouge : piège surveillance.",
		"Batterie caméras ; détection LED/masse.",
		{
			"Disposer caméras.",
			"Identification D.",
			"Vérifier LED/masse.",
			"Confiner 523.",
		}
	),
	scenario(
		"D experte vs novice : courbe d'apprentissage sur 5 passes.",
		"Chronos de détection passes 1→5 pour deux profils.",
		{
			"Passe 1 novice/experte.",
			"Passes intermédiaires.",
			"Passe 5.",
			"Comparer courbes.",
		}
	),
	scenario(
		"Objet dans un seau opaque : détection tactile seule.",
		"Seau ; taux d'erreur tactile.",
		{
			"Placer objet/523.",
			"Test tactile ganté.",
			"Mesurer erreurs.",
			"Révéler.",
		}
	),
	scenario(
		"Fin de run : photo inventaire + scellé caisse quarantaine.",
		"Caisse scellée ; double signature.",
		{
			"Inventaire photo.",
			"Mettre en caisse.",
			"Sceller.",
			"Signatures.",
		}
	),
})

SCP["524"] = scpBank("SCP-524", {
	scenario(
		"524 ronge un matériau témoin à un débit mesurable et montre une préférence (bois / plastique / métal).",
		"Présentation de coupons ; pesée avant / après ; observation libre 10 minutes.",
		{
			"Peser les trois coupons.",
			"Présenter simultanément ; 10 minutes.",
			"Peser ; identifier le préféré.",
			"Sécuriser 524 et les restes.",
		}
	),
	scenario(
		"Le débit de rongement du matériau préféré est stable sur deux runs successifs.",
		"Deux runs sur le matériau préféré ; perte de masse / minute.",
		{
			"Run 1 ; débit.",
			"Pause.",
			"Run 2 ; débit.",
			"Comparer.",
		}
	),
	scenario(
		"En présence d'un seul matériau non préféré, 524 ronge quand même mais plus lentement.",
		"Run mono-matériau non préféré vs run préféré ; débits.",
		{
			"Run non préféré.",
			"Run préféré.",
			"Comparer les débits.",
			"Surveiller fuite via conduit.",
		}
	),
	scenario(
		"524 explore d'abord (sniff / contact) avant de ronger de façon soutenue.",
		"Vidéo ; chrono exploration → rongement soutenu.",
		{
			"Présenter le coupon.",
			"Noter le début d'exploration.",
			"Noter le début de rongement soutenu.",
			"Mesurer le délai.",
		}
	),
	scenario(
		"Un coupon trempé / odorisé attire 524 plus vite qu'un coupon neutre du même matériau.",
		"A/B neutre vs odorisé ; chrono jusqu'au premier contact buccal.",
		{
			"Run neutre.",
			"Run odorisé.",
			"Comparer.",
			"Contrôler que l'odoration est autorisée.",
		}
	),
	scenario(
		"Sans coupon accessible, 524 tente d'accéder aux conduits / angles de salle (fuite potentielle).",
		"Salle sans coupon ; cartographier les tentatives d'accès ; renfort des grilles.",
		{
			"Inspecter grilles avant.",
			"Observer 8 min sans coupon.",
			"Noter les points d'intérêt / tentative.",
			"Renforcer si besoin.",
		}
	),
	scenario(
		"524 ignore un coupon métallique épais au profit d'un bois tendre même plus loin.",
		"Disposition asymétrique distances ; noter le choix.",
		{
			"Placer métal proche et bois plus loin.",
			"Observer 8 min.",
			"Noter le choix.",
			"Sécuriser.",
		}
	),
	scenario(
		"Le débit de rongement augmente après une privation courte de matériau.",
		"Privation 10 min puis coupon ; comparer débit à un run non privé.",
		{
			"Run non privé ; débit.",
			"Privation 10 min.",
			"Run post-privation ; débit.",
			"Comparer.",
		}
	),
	scenario(
		"524 transporte parfois des fragments vers un coin (cache).",
		"Cartographier déplacements de fragments ; inspection coins.",
		{
			"Peser coupon.",
			"Observer 10 min.",
			"Inspecter coins / fragments.",
			"Nettoyer et noter.",
		}
	),
	scenario(
		"Un bruit métallique aigu interrompt brièvement le rongement.",
		"Stimulus sonore pendant rongement ; chrono reprise.",
		{
			"Laisser démarrer le rongement.",
			"Stimulus aigu.",
			"Noter interruption et reprise.",
			"Limiter le volume.",
		}
	),
	scenario(
		"524 grimpe / se faufile vers des coupons placés en hauteur si accessibles.",
		"Coupon bas vs hauteur ; latence d'accès.",
		{
			"Coupon bas ; latence.",
			"Coupon hauteur ; latence.",
			"Comparer.",
			"Sécuriser hauteurs.",
		}
	),
	scenario(
		"Un filet / cage de transport réduit les fuites pendant le transfert post-test.",
		"Drill transfert avec / sans filet ; incidents.",
		{
			"Transfert sans filet (si safe) ou table-top.",
			"Transfert avec filet.",
			"Comparer incidents.",
			"Standardiser filet.",
		}
	),
	scenario(
		"524 régurgite / abandonne un matériau non comestible après essai de rongement.",
		"Matériau piège autorisé ; chrono abandon.",
		{
			"Présenter matériau piège.",
			"Observer essai.",
			"Noter abandon.",
			"Nettoyer fragments.",
		}
	),
	scenario(
		"La présence d'un prédateur leurre (ombre / peluche) réduit le temps de rongement.",
		"A/B avec / sans leurre ; débit / temps de rongement.",
		{
			"Run sans leurre.",
			"Run avec leurre.",
			"Comparer.",
			"Éviter stress excessif.",
		}
	),
	scenario(
		"524 préfère les angles de coupons (arêtes) aux faces planes.",
		"Coupons arêtes vs faces exposées ; zones rongées.",
		{
			"Présenter orientations différentes.",
			"Observer.",
			"Photographier zones.",
			"Noter préférence arêtes.",
		}
	),
	scenario(
		"Un tapis collant de capture (si SOP) réduit les fuites pendant le run.",
		"Avec / sans tapis ; tentatives de fuite réussies.",
		{
			"Run sans.",
			"Run avec tapis SOP.",
			"Comparer.",
			"Libérer 524 proprement.",
		}
	),
	scenario(
		"524 réagit à la voix aiguë par un arrêt bref du rongement.",
		"Stimulus voix aiguë ; chrono reprise.",
		{
			"Rongement en cours.",
			"Stimulus.",
			"Chrono reprise.",
			"Limiter volume.",
		}
	),
	scenario(
		"Pesée en continu (plateau) donne un débit plus précis que pré/post seul.",
		"Plateau loggé ; courbe de masse.",
		{
			"Installer plateau.",
			"Run 10 min.",
			"Extraire débit.",
			"Comparer à pré/post.",
		}
	),
	scenario(
		"524 préfère le carton ondulé au carton lisse (texture).",
		"A/B textures carton ; temps / perte masse.",
		{
			"Présenter A/B.",
			"Observer.",
			"Peser.",
			"Noter préférence.",
		}
	),
	scenario(
		"Un couvercle perforé laisse ronger sans fuite aisée.",
		"Station rongement perforée ; incidents fuite.",
		{
			"Installer station.",
			"Run.",
			"Compter fuites.",
			"SOP station.",
		}
	),
	scenario(
		"524 fait des pauses régulières : débit moyen ≠ débit instantané.",
		"Courbe masse haute fréquence ; pauses.",
		{
			"Logger masse.",
			"Identifier pauses.",
			"Calculer débits.",
			"Rapporter les deux.",
		}
	),
	scenario(
		"Transport : boîte opaque + calage (stress / fuite).",
		"Drill transport ; incidents.",
		{
			"Caler.",
			"Transporter.",
			"Inspecter arrivée.",
			"Tracer.",
		}
	),
	scenario(
		"524 ignore le métal peint couleur bois (contrôle vision vs odorat).",
		"Métal peint vs bois réel ; choix.",
		{
			"Présenter les deux.",
			"Observer choix.",
			"Noter.",
			"Peser restes.",
		}
	),
	scenario(
		"Bruit blanc constant réduit le temps de rongement (distraction aversive soft).",
		"A/B silence vs bruit blanc ; temps rongement.",
		{
			"Run silence.",
			"Run bruit blanc.",
			"Comparer.",
			"Stop bruit.",
		}
	),
	scenario(
		"Station de rongement sur balance pour débit live affiché ops (pas D).",
		"Affichage live ops ; corrélation comportement.",
		{
			"Setup balance.",
			"Run live.",
			"Noter paliers débit.",
			"Archiver courbe.",
		}
	),
	scenario(
		"Fuite tentée vers cable tray : obturer plateaux câbles pré-run.",
		"Checklist obturation ; tentatives.",
		{
			"Obturer trays.",
			"Run.",
			"Noter tentatives.",
			"Renforcer.",
		}
	),
})

SCP["527"] = scpBank("SCP-527", {
	scenario(
		"527 coopère à des tâches cognitives simples ; le stress monte si on le compare à d'autres SCP humanoïdes.",
		"Puzzles / rappel ; interview empathique puis mention contrôlée de comparaison ; échelle de stress.",
		{
			"Tests cognitifs sans comparaison.",
			"Interview neutre.",
			"Introduire la comparaison ; noter la réaction.",
			"Clôturer sur une tâche coopérative.",
		}
	),
	scenario(
		"Le score cognitif reste stable si l'environnement est calme et sans comparaison.",
		"Deux batteries identiques espacées ; pas de mention d'autres SCP.",
		{
			"Batterie 1.",
			"Pause calme.",
			"Batterie 2.",
			"Comparer les scores.",
		}
	),
	scenario(
		"Un ton d'interview agressif dégrade la coopération plus qu'un ton neutre.",
		"A/B ton neutre vs agressif ; score de compliance sur tâches identiques.",
		{
			"Passe neutre.",
			"Passe agressive.",
			"Comparer compliance.",
			"Réparer le lien par tâche simple réussie.",
		}
	),
	scenario(
		"527 refuse plus souvent les tâches après une comparaison négative.",
		"Tâches avant / après phrase de comparaison standardisée ; taux de refus.",
		{
			"Tâches pré.",
			"Phrase de comparaison.",
			"Tâches post ; compter refus.",
			"Debrief empathique.",
		}
	),
	scenario(
		"Une récompense simple (objet autorisé) restaure partiellement la coopération après stress.",
		"Mesurer compliance post-stress puis après récompense.",
		{
			"Induire un stress léger protocolisé.",
			"Mesurer compliance.",
			"Offrir récompense autorisée.",
			"Remesurer.",
		}
	),
	scenario(
		"La durée d'attention sur un puzzle corrèle inversement avec le score de stress observé.",
		"Chrono d'attention + échelle stress toutes les 3 min pendant un puzzle long.",
		{
			"Démarrer le puzzle.",
			"Relever attention / stress à 3 et 6 min.",
			"Corréler.",
			"Stop si détresse.",
		}
	),
	scenario(
		"527 réussit mieux les puzzles visuels que verbaux (ou l'inverse — à mesurer).",
		"Batterie visuelle vs verbale ; scores normalisés.",
		{
			"Batterie visuelle.",
			"Batterie verbale.",
			"Comparer.",
			"Éviter toute comparaison à d'autres SCP.",
		}
	),
	scenario(
		"Une pause empathique de 2 minutes restaure partiellement la performance après stress.",
		"Stress léger ; performance ; pause empathique ; retest.",
		{
			"Induire stress léger.",
			"Tester.",
			"Pause empathique 2 min.",
			"Retester.",
		}
	),
	scenario(
		"527 évite le contact oculaire plus longtemps après une comparaison négative.",
		"Mesurer temps de contact oculaire avant / après phrase de comparaison.",
		{
			"Baseline contact oculaire.",
			"Phrase de comparaison.",
			"Remesurer.",
			"Réparer le lien.",
		}
	),
	scenario(
		"La présence d'une seconde personne silencieuse n'affecte pas les scores si aucune comparaison n'est faite.",
		"A/B opérateur seul vs + observateur silencieux ; scores.",
		{
			"Run seul.",
			"Run + observateur silencieux.",
			"Comparer scores.",
			"Interdiction de commentaires.",
		}
	),
	scenario(
		"527 raconte une histoire personnelle si l'entretien est suffisamment long et sûr.",
		"Interview 12 min ; coder émergence de récit personnel.",
		{
			"Cadre sûr.",
			"Interview longue.",
			"Coder récit.",
			"Ne pas forcer.",
		}
	),
	scenario(
		"Les performances chutent si un chronomètre visible met la pression.",
		"A/B chrono visible vs caché ; scores.",
		{
			"Run chrono caché.",
			"Run chrono visible.",
			"Comparer.",
			"Préférer caché si stress.",
		}
	),
	scenario(
		"527 demande parfois si « les autres » (SCP) sont proches — trigger de stress.",
		"Noter spontanéité de la question ; échelle stress associée.",
		{
			"Interview neutre.",
			"Noter mentions « autres ».",
			"Scorer stress.",
			"Réorienter.",
		}
	),
	scenario(
		"Une tâche de coopération avec une Classe-D bienveillante améliore l'humeur observée.",
		"Tâche coopérative D+527 ; échelle humeur avant/après.",
		{
			"Échelle pré.",
			"Tâche coopérative.",
			"Échelle post.",
			"Debrief.",
		}
	),
	scenario(
		"527 choisit préférentiellement les puzzles à feedback immédiat.",
		"Offrir 2 types ; temps passé / choix.",
		{
			"Présenter options.",
			"Observer 6 min.",
			"Noter choix.",
			"Adapter batterie.",
		}
	),
	scenario(
		"Un compliment sincère améliore plus la coopération qu'une récompense matérielle mineure.",
		"A/B compliment vs objet ; compliance suivante.",
		{
			"Condition A.",
			"Condition B.",
			"Mesurer compliance.",
			"Comparer.",
		}
	),
	scenario(
		"527 demande la fin de séance plus tôt si comparaison a eu lieu.",
		"Compter demandes de fin avec / sans comparaison.",
		{
			"Run sans.",
			"Run avec comparaison.",
			"Compter demandes.",
			"Respecter demandes raisonnables.",
		}
	),
	scenario(
		"Compte rendu post doit éviter le langage déshumanisant (charte).",
		"Checklist langage ; relecture fiche.",
		{
			"Rédiger fiche.",
			"Checklist charte.",
			"Corriger.",
			"Archiver.",
		}
	),
	scenario(
		"527 réussit mieux si on annonce « pas de note / pas de jugement ».",
		"A/B annonce anti-jugement vs neutre ; scores.",
		{
			"Run neutre.",
			"Run anti-jugement.",
			"Comparer.",
			"Adopter phrasing.",
		}
	),
	scenario(
		"Puzzle coopératif avec opérateur > puzzle solo pour l'humeur.",
		"Échelles humeur post solo vs coop.",
		{
			"Solo.",
			"Échelle.",
			"Coop.",
			"Échelle ; comparer.",
		}
	),
	scenario(
		"Éviter les blouses « comme les autres SCP » trop similaires (trigger).",
		"Dress code différencié ; incidents trigger.",
		{
			"Brief dress code.",
			"Run.",
			"Noter triggers.",
			"Ajuster tenues.",
		}
	),
	scenario(
		"Session max 25 min puis break positif obligatoire.",
		"Time-box + break ; compliance demande fin.",
		{
			"Time-box 25.",
			"Break positif.",
			"Noter demandes fin.",
			"SOP.",
		}
	),
	scenario(
		"527 choisit la difficulté puzzle si on lui laisse le choix (auto-calibration).",
		"Offrir facile/moyen/dur ; choix + réussite.",
		{
			"Présenter niveaux.",
			"Noter choix.",
			"Mesurer réussite.",
			"Adapter.",
		}
	),
	scenario(
		"Présence d'un miroir (si SOP) change l'anxiété — tester avec prudence.",
		"A/B avec/sans miroir ; échelles anxiété.",
		{
			"Validation SOP miroir.",
			"Run sans.",
			"Run avec si OK.",
			"Comparer.",
		}
	),
	scenario(
		"Token économie (jetons tâches) vs merci verbal : motivation.",
		"A/B jetons vs merci ; vitesse tâches.",
		{
			"Run merci.",
			"Run jetons autorisés.",
			"Comparer vitesse.",
			"Rester éthique.",
		}
	),
	scenario(
		"Clôture : 527 propose parfois un « titre » à la session (naming).",
		"Noter titres proposés ; archiver couleur émotionnelle.",
		{
			"Fin session.",
			"Écouter proposition titre.",
			"Archiver.",
			"Break positif.",
		}
	),
})

SCP["590"] = scpBank("SCP-590", {
	scenario(
		"Au contact bref, 590 transfère une blessure mineure contrôlée d'une Classe-D vers lui-même ; la Classe-D s'améliore cliniquement.",
		"Blessure mineure protocolisée ; contact chronométré ; examen avant / après.",
		{
			"Constats cliniques initiaux.",
			"Contact brief sous supervision médicale.",
			"Réexamen immédiat.",
			"Noter délai de transfert et état post.",
		}
	),
	scenario(
		"Le délai de transfert est plus court pour une blessure cutanée superficielle que pour une douleur référée sans lésion visible.",
		"Deux types de symptômes protocolisés ; chrono de transfert.",
		{
			"Run lésion cutanée.",
			"Run douleur sans lésion.",
			"Comparer les délais.",
			"Suivi médical.",
		}
	),
	scenario(
		"Sans contact, aucun transfert n'est observé sur la fenêtre de contrôle.",
		"Classe-D blessée mineure à distance ; observation ; pas de contact.",
		{
			"Constats initiaux.",
			"Fenêtre sans contact.",
			"Confirmer l'absence de transfert.",
			"Traiter la Classe-D classiquement.",
		}
	),
	scenario(
		"Après plusieurs transferts, 590 montre une douleur / fatigue croissante (échelle).",
		"Échelle douleur 590 avant et après chaque transfert (max N autorisé).",
		{
			"Échelle pré.",
			"Transfert 1 ; échelle.",
			"Transfert 2 si autorisé ; échelle.",
			"Stop au seuil.",
		}
	),
	scenario(
		"Un transfert incomplet laisse un résidu symptomatique chez la Classe-D.",
		"Contact très bref sous le temps nominal ; examen résidu.",
		{
			"Définir le temps nominal.",
			"Contact volontairement plus court.",
			"Examiner le résidu Classe-D.",
			"Compléter soins ; noter.",
		}
	),
	scenario(
		"Le transfert fonctionne aussi pour un symptôme induit non traumatique (nausée légère protocolisée).",
		"Induction nausée légère ; contact ; scores nausée Classe-D / 590.",
		{
			"Induction contrôlée.",
			"Scores pré.",
			"Contact ; scores post.",
			"Suivi jusqu'à résolution.",
		}
	),
	scenario(
		"Le transfert ne s'opère pas à travers une vitre ; le contact (ou proximité définie) est requis.",
		"Classe-D blessée derrière vitre vs contact brief ; constats.",
		{
			"Run vitre ; constater absence de transfert.",
			"Run contact brief.",
			"Comparer.",
			"Suivi médical.",
		}
	),
	scenario(
		"590 verbalise la douleur du transfert avec une intensité corrélée à la gravité du symptôme source.",
		"Deux gravités protocolisées ; échelle verbale douleur 590.",
		{
			"Transfert léger ; échelle.",
			"Transfert un peu plus marqué (plafond).",
			"Comparer.",
			"Stop au seuil.",
		}
	),
	scenario(
		"Une Classe-D endormie / sédatée (si protocole médical) transfère-t-elle aussi efficacement ?",
		"Uniquement si validation médicale ; sinon run table théorique + skip pratique.",
		{
			"Vérifier validation médicale.",
			"Si non : documenter no-go.",
			"Si oui : comparer éveillé vs sédaté.",
			"Monitoring complet.",
		}
	),
	scenario(
		"Le bien-être déclaré de la Classe-D post-transfert reste élevé à T+30 si le transfert est complet.",
		"Échelles confort à T+0 / T+30 post-transfert complet.",
		{
			"Transfert complet.",
			"Échelle T+0.",
			"Échelle T+30.",
			"Noter toute rechute.",
		}
	),
	scenario(
		"Le transfert d'une douleur référée (sans lésion) est moins « visible » mais détectable par échelle.",
		"Douleur référée protocolisée ; échelles D et 590.",
		{
			"Induction douleur référée.",
			"Échelles pré.",
			"Contact ; échelles post.",
			"Suivi.",
		}
	),
	scenario(
		"Plusieurs micro-transferts espacés fatiguent moins 590 qu'un seul transfert plus lourd (à confirmer).",
		"Design micro vs macro dans plafonds médicaux ; échelles fatigue 590.",
		{
			"Validation médicale des plafonds.",
			"Run micro espacés.",
			"Run macro.",
			"Comparer fatigue.",
		}
	),
	scenario(
		"590 refuse parfois le contact s'il est épuisé (comportement d'évitement).",
		"Après série, proposer contact ; noter évitement.",
		{
			"Série dans plafond.",
			"Proposer contact additionnel.",
			"Noter refus / évitement.",
			"Stop et repos.",
		}
	),
	scenario(
		"Documentation photo des lésions source avant/après est obligatoire pour le dossier XP.",
		"Checklist photo médicale ; conformité dossier.",
		{
			"Photo pré.",
			"Transfert.",
			"Photo post.",
			"Joindre au dossier XP.",
		}
	),
	scenario(
		"Le transfert fonctionne-t-il via un objet intermédiaire touché par les deux ? (médiation).",
		"Objet intermédiaire vs contact direct ; échelles (plafond médical).",
		{
			"Validation médicale.",
			"Run objet médiateur.",
			"Run contact.",
			"Comparer.",
		}
	),
	scenario(
		"590 montre un soulagement après transfert réussi (échelle + posture).",
		"Échelles pré-contact / post-succès.",
		{
			"Échelle pré.",
			"Transfert.",
			"Échelle post.",
			"Noter soulagement.",
		}
	),
	scenario(
		"Interdiction de blesser « pour la science » hors plafond écrit — audit procédure.",
		"Audit plafond ; stop si hors bound.",
		{
			"Lire plafond.",
			"Vérifier setup.",
			"Go/no-go.",
			"Documenter audit.",
		}
	),
	scenario(
		"Classe-D post-transfert : test de marche / lucidité avant sortie salle.",
		"Checklist fonctionnelle courte.",
		{
			"Transfert.",
			"Test marche/lucidité.",
			"Clear.",
			"Sortie.",
		}
	),
	scenario(
		"Transfert bilatéral (deux micro-lésions) : 590 absorbe-t-il les deux ?",
		"Deux micros protocolisées ; constats D/590 (plafond).",
		{
			"Validation médicale.",
			"Deux micros.",
			"Contact.",
			"Constats.",
		}
	),
	scenario(
		"Musique calme pendant transfert change les échelles douleur déclarées.",
		"A/B musique vs silence ; échelles.",
		{
			"Run silence.",
			"Run musique.",
			"Comparer.",
			"Soins.",
		}
	),
	scenario(
		"590 doit avoir un clear médical entre XP (marqueurs fatigue cumulée).",
		"Checklist clear ; no-go si fatigue haute.",
		{
			"Échelle fatigue.",
			"Clear/no-go.",
			"Si go : XP.",
			"Tracer.",
		}
	),
	scenario(
		"Interdiction audience non essentielle (dignité + stress).",
		"Limiter personnel ; audit présence.",
		{
			"Liste essentielle.",
			"Sortir les autres.",
			"Run.",
			"Audit.",
		}
	),
	scenario(
		"IR sur zone lésion D pendant transfert (cinétique thermique locale).",
		"IR zone ; timestamps contact.",
		{
			"IR pré.",
			"Contact.",
			"IR pendant/post.",
			"Soins.",
		}
	),
	scenario(
		"590 demande une pause : respecter vs insister (éthique).",
		"Coder demandes pause ; outcomes si respectées.",
		{
			"Surveiller demandes.",
			"Respecter pause.",
			"Reprendre si clear.",
			"Tracer.",
		}
	),
	scenario(
		"Transfert d'une brûlure froide (ice pack erythema) vs abrasion : délais.",
		"Deux modalités plafonnées ; chronos transfert.",
		{
			"Validation médicale.",
			"Run ice erythema.",
			"Run abrasion.",
			"Comparer délais.",
		}
	),
	scenario(
		"Audience médicale essentielle only ; badge couleur en salle.",
		"Badges ; audit non essentiels.",
		{
			"Distribuer badges.",
			"Sortir non badgés.",
			"Run.",
			"Audit.",
		}
	),
})

SCP["638"] = scpBank("SCP-638", {
	scenario(
		"638 montre une réponse agressive à un stimulus défini ; la zone de sécurité minimale peut être affinée par paliers.",
		"Approches mesurées sous protection ; observation à chaque palier de distance.",
		{
			"Définir le stimulus et le premier palier large.",
			"Réduire la distance palier par palier.",
			"Noter le premier palier agressif.",
			"Reculer au palier sûr.",
		}
	),
	scenario(
		"Un stimulus sonore déclenche plus tôt qu'un stimulus visuel à distance égale (ou l'inverse — à mesurer).",
		"A/B sonore vs visuel ; chrono / distance de réaction.",
		{
			"Run sonore.",
			"Run visuel.",
			"Comparer.",
			"Mettre à jour la zone.",
		}
	),
	scenario(
		"Sans stimulus, 638 reste sous le seuil d'agressivité pendant une fenêtre de contrôle.",
		"Observation hors stimulus 6 min ; grille d'activité.",
		{
			"Baseline 6 min.",
			"Cocher activité.",
			"Stimulus de validation.",
			"Mesurer la réaction.",
		}
	),
	scenario(
		"La zone de sécurité s'élargit après une provocation récente (sensibilisation courte).",
		"Mesurer le palier sûr avant et après une provocation contrôlée.",
		{
			"Mesurer palier initial.",
			"Provocation contrôlée.",
			"Remesurer le palier sûr.",
			"Attendre désensibilisation avant autre test.",
		}
	),
	scenario(
		"Deux opérateurs synchronisés provoquent une réponse plus intense qu'un seul à même distance.",
		"A/B un vs deux opérateurs ; score d'intensité de réponse.",
		{
			"Run un opérateur.",
			"Run deux opérateurs.",
			"Comparer l'intensité.",
			"Reculer au sûr.",
		}
	),
	scenario(
		"Un bouclier / barrière visuelle augmente la distance tolérée avant agressivité.",
		"Approche avec / sans barrière visuelle ; palier de réaction.",
		{
			"Run sans barrière.",
			"Run avec barrière.",
			"Comparer.",
			"Ne pas se découvrir brutalement.",
		}
	),
	scenario(
		"Un masque / silhouette humaine déclenche plus qu'un objet inerte à même distance.",
		"A/B silhouette vs objet ; score de réponse.",
		{
			"Run objet.",
			"Run silhouette.",
			"Comparer.",
			"Reculer au sûr.",
		}
	),
	scenario(
		"638 se calme plus vite dans l'obscurité réduite (éclairage bas autorisé) après provocation.",
		"Après provocation ; éclairage nominal vs bas ; chrono retour calme.",
		{
			"Provoquer.",
			"Condition éclairage.",
			"Chrono retour calme.",
			"Comparer conditions.",
		}
	),
	scenario(
		"Une barrière acoustique (panneau) augmente le palier sûr pour un stimulus sonore.",
		"Stimulus sonore avec / sans panneau ; palier de réaction.",
		{
			"Run sans panneau.",
			"Run avec panneau.",
			"Comparer.",
			"Ne pas se découvrir.",
		}
	),
	scenario(
		"Le même stimulus répété trop souvent perd de l'efficacité (habituation) sur 638.",
		"Cinq stimuli identiques ; score d'intensité à chaque fois.",
		{
			"Stimuli 1 à 5.",
			"Scorer chaque réponse.",
			"Noter l'habituation.",
			"Changer de stimulus si besoin.",
		}
	),
	scenario(
		"638 traque du regard un opérateur qui se déplace le long du périmètre sûr.",
		"Parcours périmètre ; coder tracking visuel.",
		{
			"Opérateur sur ligne sûre.",
			"Marcher le périmètre.",
			"Coder tracking.",
			"Ne pas franchir.",
		}
	),
	scenario(
		"Un jet d'eau distant (si autorisé) produit une réponse aversive mesurable.",
		"Jet distant ; score d'aversion / retrait.",
		{
			"Baseline.",
			"Jet distant.",
			"Scorer.",
			"Stop si escalade.",
		}
	),
	scenario(
		"La zone sûre n'est pas circulaire : cartographier un polygone de distances.",
		"Mesures sur 8 azimuts ; tracer polygone.",
		{
			"Mesurer 8 directions.",
			"Noter paliers.",
			"Tracer polygone.",
			"Marquer au sol.",
		}
	),
	scenario(
		"Après nourrissage RP (si applicable), la réactivité baisse temporairement.",
		"A/B avant/après nourrissage autorisé ; paliers.",
		{
			"Mesurer avant.",
			"Nourrissage si SOP.",
			"Remesurer.",
			"Documenter fenêtre.",
		}
	),
	scenario(
		"638 frappe le sol / grille avant de charger (précurseur).",
		"Audio/vidéo ; latence précurseur → charge.",
		{
			"Approche contrôlée.",
			"Noter précurseur.",
			"Mesurer latence.",
			"Retrait.",
		}
	),
	scenario(
		"Une combinaison anti-perforation change le comportement d'approche opérateur (confiance) — biais à noter.",
		"Auto-évaluation confiance EPI vs sans ; ne pas franchir pour autant.",
		{
			"Brief EPI.",
			"Échelle confiance.",
			"Rappeler la zone sûre.",
			"Mesurer paliers sans franchir.",
		}
	),
	scenario(
		"Cartographie nocturne (éclairage bas) vs diurne : zones différentes.",
		"Polygones jour / nuit ; comparaison.",
		{
			"Cartographier jour.",
			"Cartographier nuit safe.",
			"Comparer.",
			"Afficher double carte.",
		}
	),
	scenario(
		"Aucun run si 638 n'a pas eu sa fenêtre de repos SOP.",
		"Checklist repos ; no-go sinon.",
		{
			"Vérifier repos.",
			"No-go si absent.",
			"Reporter.",
			"Signer.",
		}
	),
	scenario(
		"638 contourne un panneau pour garder le contact visuel avec la cible.",
		"Panneau opaque partiel ; pathing.",
		{
			"Placer panneau.",
			"Approche cible sur ligne sûre.",
			"Observer contournement.",
			"Ne pas franchir.",
		}
	),
	scenario(
		"Cri aigu vs grave : lequel élargit plus la zone ?",
		"A/B aigus vs graves ; paliers.",
		{
			"Run grave.",
			"Run aigu.",
			"Comparer.",
			"EPI ouïe.",
		}
	),
	scenario(
		"Marquage fluorescent des paliers pour runs en éclairage bas.",
		"Peinture fluo ; lisibilité.",
		{
			"Marquer.",
			"Tester lisibilité bas.",
			"Ajuster.",
			"Cartographier.",
		}
	),
	scenario(
		"Abort si 638 atteint ligne orange (avant rouge).",
		"Double ligne ; drill abort orange.",
		{
			"Brief lignes.",
			"Drill.",
			"Abort sur orange.",
			"Débrief.",
		}
	),
	scenario(
		"638 fait des feintes de charge (bluff) avant vraie charge.",
		"Compter feintes vs charges réelles.",
		{
			"Approche ligne sûre.",
			"Compter feintes.",
			"Noter vraie charge.",
			"Retrait.",
		}
	),
	scenario(
		"Parapluie anti-crachat / projection si SOP le prévoit.",
		"A/B avec parapluie ops ; incidents projection.",
		{
			"Brief SOP.",
			"Run avec protection.",
			"Compter incidents.",
			"Débrief.",
		}
	),
	scenario(
		"Ligne sonore (wire alarm) sur périmètre orange.",
		"Wire ; alarmes franchissement.",
		{
			"Installer wire.",
			"Run.",
			"Logger alarmes.",
			"Abort orange.",
		}
	),
	scenario(
		"Nourrissage planifié post-mesures pour ne pas biaiser réactivité pendant.",
		"Jamais nourrir mid-mesure ; checklist ordre.",
		{
			"Mesures d'abord.",
			"Puis nourrissage SOP.",
			"Remesurer plus tard si besoin.",
			"Tracer ordre.",
		}
	),
})


