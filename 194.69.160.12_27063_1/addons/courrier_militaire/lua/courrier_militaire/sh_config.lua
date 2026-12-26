-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/sh_config.lua
--[[ CONFIGURATION — Courrier Militaire ]]--
-- Tout ce qui est modifiable se trouve ici. Redémarre la map (ou le serveur) après modification.

COURRIER.Config = COURRIER.Config or {}
local C = COURRIER.Config

------------------------------------------------------------------------
-- GÉNÉRAL
------------------------------------------------------------------------

-- Prix d'une enveloppe (argent DarkRP). Achetée à la boîte aux lettres.
C.CoutEnveloppe = 1000

-- Limites de texte.
C.LongueurMaxSujet      = 90
C.LongueurMaxExpediteur = 60
C.LongueurMaxCorps      = 2500

-- Anti-spam : délai minimum (secondes) entre deux envois pour un même joueur.
C.DelaiEnvoi = 8

-- DÉLAI DE DISTRIBUTION (réalisme vaguemestre) : temps (secondes) entre le moment
-- où la lettre est postée et le moment où elle arrive dans la boîte du destinataire.
C.DelaiDistribution = 180        -- lettres personnelles (3 minutes)
C.DelaiDistributionOfficiel = 30 -- convocations / ordres / commandement (estafette prioritaire)

-- Nombre max de lettres en attente à la boîte (les plus vieilles sont supprimées).
C.TailleMaxBoite = 60

-- Nombre max de lettres + pages de journal conservées dans le carnet.
C.TailleMaxCarnet = 50

-- Dossiers du carnet : nombre max par joueur et longueur max d'un nom.
C.MaxDossiers = 12
C.LongueurMaxDossier = 24

-- Accusé de lecture : notifier l'expéditeur quand sa lettre personnelle est lue.
C.AccuseLecture = true

-- Distance (u) max entre le joueur et une boîte aux lettres pour interagir.
C.PorteeBoite = 150

------------------------------------------------------------------------
-- MODÈLES 3D
------------------------------------------------------------------------

C.ModeleLettre   = "models/props_junk/garbage_newspaper001a.mdl" -- lettre physique
C.ModeleBoiteUS  = "models/props/cs_militia/mailbox01.mdl"        -- boîte aux lettres côté américain
C.ModeleBoiteALL = "models/codww2/auto/wlf_exterior_mailbox_01.mdl" -- boîte aux lettres côté allemand
C.ModeleBoite    = C.ModeleBoiteUS                                  -- compatibilité / défaut
C.ModeleCarnet   = "models/props/cs_havana/bookcase_small.mdl"     -- carnet de correspondance
C.ModeleEnvMain  = "models/props_lab/clipboard.mdl"               -- enveloppe tenue en main

-- Distance (u) à laquelle on peut lire une lettre physique posée au sol.
C.PorteeLecture = 100

-- Les lettres physiques disparaissent après X secondes (0 = jamais).
C.DureeLettrePhysique = 0

------------------------------------------------------------------------
-- RELAIS DISCORD (le courrier est publié dans le salon de sa faction)
--
-- ⚠ NE JAMAIS METTRE L'URL D'UN WEBHOOK ICI. Ce fichier est envoyé à tous les
-- joueurs (AddCSLuaFile) : ils pourraient en extraire l'URL et spammer ou vider
-- le salon. Les URL se collent dans garrysmod/data/courrier_militaire/, qui
-- reste côté serveur et hors du dépôt git. Les fichiers ci-dessous sont créés
-- automatiquement au premier démarrage, avec la marche à suivre dedans.
--
-- Après avoir collé une URL : `courrier_discord_recharger` en console (ou un
-- redémarrage) — pas besoin de toucher au code.
------------------------------------------------------------------------

C.Discord = {
	actif = true,

	-- Salons (URL lues dans garrysmod/data/courrier_militaire/ — jamais d'URL ici) :
	--   US / ALL   : un salon par faction (le courrier PERSONNEL y va, cloisonné).
	--   OFFICIEL   : salon commun optionnel « #courrier-officiel ». S'il est
	--                renseigné, tout le courrier OFFICIEL (convocations, ordres,
	--                commandement) y est publié À LA PLACE des salons de faction.
	--                Laisse le fichier vide pour garder l'officiel dans les salons
	--                de faction.
	Fichiers = {
		US       = "discord_webhook_us.txt",
		ALL      = "discord_webhook_all.txt",
		OFFICIEL = "discord_webhook_officiel.txt",
	},

	-- MENTION DU DESTINATAIRE : le message ping les destinataires sur Discord.
	Mentions = true,

	-- RECONNAISSANCE AUTOMATIQUE PAR LE NOM (recommandé) : le serveur demande à
	-- Discord la liste des membres et retrouve le destinataire par son nom RP
	-- (« Jean Dupont » en jeu ↔ « [506th] Jean Dupont | Sgt » sur Discord).
	-- Aucun bot à héberger, mais il faut créer une application Discord et coller
	-- son jeton dans data/courrier_militaire/ — voir le LISEZMOI.
	-- En cas d'homonymes, personne n'est mentionné (plutôt que la mauvaise personne).
	--
	-- Plusieurs serveurs Discord sont gérés : l'addon demande à Discord de quel
	-- serveur relève chaque webhook, et un salon ne mentionne que les membres de
	-- SON serveur (ailleurs, la mention ne notifierait personne). Le bot doit donc
	-- être invité sur chacun des serveurs concernés.
	MentionsParNom = true,
	FichierJeton   = "discord_bot_token.txt",  -- jeton du bot (SECRET, côté serveur)
	FichierServeur = "discord_serveur_id.txt", -- serveurs en plus (normalement inutile)
	DelaiAnnuaire  = 900,                      -- resynchro de la liste des membres (s)

	-- RATTRAPAGE MANUEL : pour les cas que le nom ne permet pas de retrouver
	-- (pseudo Discord sans rapport avec le nom RP, homonymes). Une ligne par
	-- joueur, « steamid64 = idDiscord ». Ce fichier a toujours le dernier mot.
	-- Commande `courrier_discord_verifier` : montre qui est reconnu et qui ne l'est pas.
	FichierIDs = "discord_ids.txt",

	-- Plafond de mentions par message : un ordre adressé à tout un job pourrait
	-- sinon pinger 40 personnes d'un coup (Discord refuse au-delà de 100).
	-- Au-delà du plafond, aucun ping n'est envoyé — la liste des noms reste.
	MaxMentions = 25,

	-- Types de courrier publiés. Mettre à false pour en garder un hors de Discord.
	-- NB : les lettres personnelles sont publiées avec la SIGNATURE choisie par
	-- l'expéditeur (un pseudonyme reste un pseudonyme), jamais son identité réelle.
	Types = {
		convocation  = true,
		ordre        = true,
		commandement = true,
		perso        = true,
		journal      = false, -- le journal de guerre reste privé
	},

	-- true = publie le texte de la lettre ; false = seulement l'entête.
	CorpsComplet = true,

	-- Nom affiché du bot dans le salon.
	NomBot = "Poste aux Armées",

	-- Délai (s) entre deux messages : les webhooks Discord sont limités
	-- (~30 messages/minute) et renvoient une erreur 429 au-delà.
	DelaiEntreMessages = 1.5,
}

------------------------------------------------------------------------
-- FACTIONS (par CATÉGORIE de job DarkRP — le nom du job n'est pas fiable)
--
-- On n'écrit qu'aux gens de sa propre faction : la catégorie du job est la
-- seule source fiable (les noms « ✪ Private », « ✪ Colonel »… ne disent pas
-- le camp). Cette table reprend celle de l'addon faction_playername
-- (sh_friendlynames_config.lua) : si tu ajoutes une catégorie de jobs à un
-- camp, pense à la déclarer dans les DEUX addons.
--
-- Toute catégorie absente d'ici est NEUTRE : pas de faction, donc pas de
-- courrier (ni envoi ni réception). Ex. Staff, Au spawn, Citizens.
------------------------------------------------------------------------

C.Factions = {
	US = {
		["506th PIR (101st Airborne)"] = true,
		["67th Armored Regiment (2nd Armored)"] = true,
		["41st Armored Infantry Regiment (2nd Armored)"] = true,
		["2nd Military Police Platoon"] = true,
		["USAAF – IX Tactical Air Command"] = true,
	},
	ALL = {
		["37. Panzergrenadier-Regiment"] = true,
		["17. Panzer-Abteilung"] = true,
		["8. Fallschirmjäger Regiment"] = true,
		["Feldgendarmerie-Kompanie 17"] = true,
		["Luftwaffe – Luftflotte 3"] = true,
	},
}

-- Noms affichés des factions (en-têtes de l'UI).
C.NomsFactions = {
	US  = "Forces américaines",
	ALL = "Wehrmacht",
}

------------------------------------------------------------------------
-- PERMISSIONS (par MOTIF contenu dans le nom du job — pas besoin du nom exact)
------------------------------------------------------------------------

-- Le courrier officiel dépend UNIQUEMENT du grade (job) : aucun passe-droit
-- staff / admin / superadmin. Un membre du staff doit prendre un job de
-- sous-officier, d'officier ou de police militaire pour en envoyer.

-- Jobs POLICE MILITAIRE (tous grades, les deux camps) : CONVOCATIONS + ORDRES.
-- Match par inclusion : "✠ Scharführer · Feldgendarmerie" contient "Feldgendarmerie" → autorisé.
C.JobsPolice = {
	"Feldgendarmerie",
	"Military Police",
}

-- TIERS autorisés, lus dans le champ `rankTier` du job (jobs.lua). C'est la
-- règle qui compte : elle survit à un renommage de grade. Les deux listes de
-- motifs qui suivent ne servent plus que de filet pour un job sans `rankTier`,
-- et pour les anciens grades encore cités dans des documents.
C.TiersConvocation  = { nco = true, officer = true }   -- convocation + ordre de mission
C.TiersCommandement = { officer = true }               -- en-tête État-Major

-- Jobs SOUS-OFFICIERS : peuvent envoyer CONVOCATIONS et ORDRES DE MISSION
-- (mais PAS le courrier du commandement, réservé aux officiers).
-- Les hommes du rang (Recruit, Enlisted Man, Anwärter, Mannschaft...) n'envoient
-- aucun courrier officiel : ils n'apparaissent volontairement pas ici.
C.JobsSousOfficiers = {
	-- Grades 2026 : ✪ Junior NCO / Senior NCO, ✠ Unteroffizier ohne/mit Portepee
	"NCO",
	"Unteroffiz",
	-- US ancien : Corporal, Sergeant, Staff/Technical/First/Master Sergeant
	"Corporal",
	"Sergeant",
	-- SS (Panzergrenadier, Panzer-Abteilung, Feldgendarmerie) : Rottenführer,
	-- puis Unter-/Ober-/Haupt-/Sturm-scharführer. Les deux graphies du serveur
	-- (avec et sans umlaut) sont couvertes.
	"Rottenführer", "Rottenfuhrer",
	"scharführer", "scharfuhrer",
	-- Wehrmacht : Unter-/Ober-/Stabs-feldwebel.
	"Feldwebel",
}

-- Jobs OFFICIERS : seuls à pouvoir envoyer le COURRIER DU COMMANDEMENT
-- (en-tête État-Major), en plus des convocations et ordres de mission.
-- Officiers À PARTIR DE LIEUTENANT (US et Allemands). Match insensible à la casse.
C.JobsCommandement = {
	-- Grades 2026 : ✪ Commissioned Officer / General officer, ✠ General.
	-- ⚠️ PAS de motif « Offizier » tout court : « ✠ Unteroffizier ohne Portepee »
	-- le contient, un sous-officier allemand signerait au nom de l'État-Major.
	-- Les officiers allemands passent par C.TiersCommandement (rankTier), qui ne
	-- se laisse pas piéger par une sous-chaîne.
	"Commissioned Officer",
	"General Officer",
	"General",
	-- US ancien : Second/First Lieutenant, Captain, Major, Lieutenant-Colonel, Colonel
	"Lieutenant",
	"Captain",
	"Major",
	"Colonel",
	-- Wehrmacht : Leutnant, OberLeutnant, Hauptmann, Oberst-Leutnant, Oberst
	"Leutnant",
	"Hauptmann",
	"Oberst",
	-- SS (tes jobs existent avec ET sans umlaut, les deux graphies sont couvertes) :
	-- Untersturmführer, Obersturmführer, Hauptsturmführer
	"sturmführer", "sturmfuhrer",
	-- Sturmbannführer, Obersturmbannführer
	"Sturmbannführer", "Sturmbannfuhrer",
	-- Standartenführer
	"Standartenführer", "Standartenfuhrer",
}

-- Envoyer automatiquement un « Ordre du jour » du commandement à chaque nouvelle recrue ?
C.CourrierBienvenue = true
C.CourrierBienvenueSujet = "Bienvenue au sein du régiment"
C.CourrierBienvenueCorps = [[Soldat,

Vous êtes désormais rattaché à notre unité. Présentez-vous à votre supérieur hiérarchique dès votre arrivée à la caserne.

Du courrier pourra vous être adressé : relevez-le régulièrement à la boîte aux lettres du camp.

Restez discipliné, obéissez aux ordres et honorez votre uniforme.

Pour la Patrie.]]

------------------------------------------------------------------------
-- STYLES D'ÉCRITURE (pour la rédaction des lettres)
------------------------------------------------------------------------

C.Styles = {
	{ id = "machine", label = "Machine à écrire", police = "Courier New",  taille = 19 },
	{ id = "plume",   label = "Plume",            police = "Segoe Script", taille = 21 },
	{ id = "imprime", label = "Imprimé",          police = "Georgia",      taille = 19 },
}

------------------------------------------------------------------------
-- LA FEUILLE DE PAPIER (lettre lue ou rédigée)
-- Les fenêtres, elles, prennent les couleurs de LimuleLib v3 (UI.Colors) :
-- l'ancienne palette olive (fondUI, accent, accentClair) est retirée.
------------------------------------------------------------------------

C.Theme = {
	papier      = Color(226, 214, 184),   -- papier kraft / parchemin
	encre       = Color(44, 38, 28),      -- encre brune / machine à écrire
	encrePale   = Color(92, 82, 64),
	liseré      = Color(120, 104, 74),
}

-- En-tête RP affiché en haut des lettres officielles.
C.EnTeteCommandement = "COMMANDEMENT MILITAIRE"

-- Nom affiché sur la boîte aux lettres physique et en titre de sa fenêtre.
C.NomBoite = "Poste aux Armées"

-- Si tu veux forcer une année RP dans les dates affichées (ex. 1943), mets-la ici. nil = date réelle.
C.AnneeRP = nil

------------------------------------------------------------------------
-- MODÈLES DE COURRIER PRÉ-RÉDIGÉS (police militaire / commandement)
-- Balises auto-remplies : {nom} {grade} {date} {expediteur} {grade_exp}
------------------------------------------------------------------------

C.Modeles = {
	convocation = {
		{
			nom = "Convocation standard",
			sujet = "Convocation — présentation immédiate",
			corps = [[{grade} {nom},

Par la présente, vous êtes convoqué(e) à vous présenter sans délai devant la police militaire.

Motif : à préciser sur place.
Tenue : réglementaire.

Tout manquement sera considéré comme une insubordination.

{grade_exp} {expediteur}
Le {date}]],
		},
		{
			nom = "Convocation disciplinaire",
			sujet = "Convocation — conseil de discipline",
			corps = [[{grade} {nom},

Vous êtes convoqué(e) devant le conseil de discipline pour répondre de votre conduite.

Présentez-vous immédiatement au poste de commandement. Votre absence aggraverait votre cas.

{grade_exp} {expediteur}
Le {date}]],
		},
	},
	ordre = {
		{
			nom = "Ordre de mission",
			sujet = "Ordre de mission — CONFIDENTIEL",
			corps = [[ORDRE DE MISSION — CONFIDENTIEL

Destinataire : {grade} {nom}

Objectif : ____________________
Secteur   : ____________________
Heure H   : ____________________

Instructions : exécuter la mission dans les meilleurs délais et faire rapport à l'issue. Détruire ce document après lecture.

{grade_exp} {expediteur}
Le {date}]],
		},
		{
			nom = "Ordre de patrouille",
			sujet = "Ordre — patrouille de secteur",
			corps = [[{grade} {nom},

Vous êtes chargé(e) d'effectuer une patrouille du secteur assigné. Signalez toute activité ennemie par radio.

Ne quittez pas votre zone sans autorisation. Restez sur vos gardes.

{grade_exp} {expediteur}
Le {date}]],
		},
	},
	commandement = {
		{
			nom = "Ordre du jour",
			sujet = "Ordre du jour du commandement",
			corps = [[ORDRE DU JOUR

Soldats,

L'état-major rappelle à l'ensemble des troupes les consignes en vigueur. Discipline, vigilance et cohésion sont exigées de chacun.

Vive le régiment.

Le commandement
Le {date}]],
		},
		{
			nom = "Communiqué",
			sujet = "Communiqué du commandement",
			corps = [[COMMUNIQUÉ

À l'attention de toutes les unités.

____________________________________

Le commandement
Le {date}]],
		},
	},
}

