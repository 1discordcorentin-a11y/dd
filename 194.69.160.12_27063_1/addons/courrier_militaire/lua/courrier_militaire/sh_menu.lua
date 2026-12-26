-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/sh_menu.lua
--[[ PARTAGÉ — Intégration au menu LimuleLib (limule_menu)

     Enregistre une config serveur "courrier" éditable EN JEU par les superadmins
     (menu `limule_menu`), appliquée à chaud et synchronisée aux clients.

     Le menu ne fait qu'ÉCRIRE dans COURRIER.Config (mutation de C) : tout le reste
     du code continue de lire C.* comme avant. La config statique de sh_config.lua
     reste le défaut ; le menu la surcharge.

     ⚠ AUCUN SECRET ICI. ServerConfig est diffusé à TOUS les clients : les URL de
     webhook Discord ne doivent jamais y figurer — elles restent dans les fichiers
     data/courrier_militaire/ (côté serveur). On n'expose ici que des réglages
     non sensibles (prix, délais, activation du relais, types publiés…).

     Sans LimuleLib (mode autonome), ce fichier ne fait rien : le courrier tourne
     sur sa config statique. ]]--

local C = COURRIER.Config

------------------------------------------------------------------------
-- APPLICATION : recopie les valeurs du menu dans COURRIER.Config
------------------------------------------------------------------------

local function appliquer(cfg)
	if not istable(cfg) then return end

	-- Général (les champs int/bool arrivent déjà validés/clampés par LimuleLib).
	C.CoutEnveloppe             = cfg.CoutEnveloppe             or C.CoutEnveloppe
	C.DelaiDistribution         = cfg.DelaiDistribution         or C.DelaiDistribution
	C.DelaiDistributionOfficiel = cfg.DelaiDistributionOfficiel or C.DelaiDistributionOfficiel
	C.TailleMaxBoite            = cfg.TailleMaxBoite            or C.TailleMaxBoite
	C.TailleMaxCarnet           = cfg.TailleMaxCarnet           or C.TailleMaxCarnet
	C.MaxDossiers               = cfg.MaxDossiers               or C.MaxDossiers
	if cfg.AccuseLecture     ~= nil then C.AccuseLecture     = cfg.AccuseLecture end
	if cfg.CourrierBienvenue ~= nil then C.CourrierBienvenue = cfg.CourrierBienvenue end

	-- Relais Discord (les URL, elles, restent dans data/ — jamais ici).
	local D = C.Discord
	if istable(D) then
		if cfg.DiscordActif        ~= nil then D.actif        = cfg.DiscordActif end
		if cfg.DiscordCorpsComplet ~= nil then D.CorpsComplet = cfg.DiscordCorpsComplet end
		D.DelaiEntreMessages = cfg.DiscordDelai or D.DelaiEntreMessages
		if isstring(cfg.DiscordNomBot) and string.Trim(cfg.DiscordNomBot) ~= "" then
			D.NomBot = cfg.DiscordNomBot
		end
		D.Types = istable(D.Types) and D.Types or {}
		if cfg.DiscordConvocation  ~= nil then D.Types.convocation  = cfg.DiscordConvocation end
		if cfg.DiscordOrdre        ~= nil then D.Types.ordre        = cfg.DiscordOrdre end
		if cfg.DiscordCommandement ~= nil then D.Types.commandement = cfg.DiscordCommandement end
		if cfg.DiscordPerso        ~= nil then D.Types.perso        = cfg.DiscordPerso end
		if cfg.DiscordMentions     ~= nil then D.Mentions       = cfg.DiscordMentions end
		if cfg.DiscordMentionsNom  ~= nil then D.MentionsParNom = cfg.DiscordMentionsNom end
		D.MaxMentions = cfg.DiscordMaxMentions or D.MaxMentions
	end
end

------------------------------------------------------------------------
-- ENREGISTREMENT (LimuleLib peut charger avant ou après nous)
------------------------------------------------------------------------

local D = istable(C.Discord) and C.Discord or {}

local function Register()
	if LimuleLib and LimuleLib.RegisterPermission then
		LimuleLib.RegisterPermission("courrier.config",
			"Courrier militaire : édition de la configuration en jeu.", "superadmin")
	end

	if not (LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return end
	if COURRIER._ConfigRegistered then return end
	COURRIER._ConfigRegistered = true

	LimuleLib.ServerConfig.Register({
		id   = "courrier",
		name = "Courrier militaire",
		desc = "Réglages du courrier. Les URL de webhook Discord se règlent dans les fichiers data/courrier_militaire/ (jamais ici : elles seraient visibles des joueurs).",
		perm = "courrier.config",
		onApply = function(cfg) appliquer(cfg) end,

		fields = {
			-- ---------- Général ----------
			{ key = "CoutEnveloppe", name = "Prix d'une enveloppe (€)", type = "int",
			  default = C.CoutEnveloppe, min = 0, max = 1000000, header = "Général",
			  help = "Prix payé à la boîte aux lettres pour une enveloppe." },
			{ key = "DelaiDistribution", name = "Délai lettre personnelle (s)", type = "int",
			  default = C.DelaiDistribution, min = 0, max = 3600,
			  help = "Temps d'acheminement d'une lettre personnelle par le vaguemestre." },
			{ key = "DelaiDistributionOfficiel", name = "Délai courrier officiel (s)", type = "int",
			  default = C.DelaiDistributionOfficiel, min = 0, max = 3600,
			  help = "Acheminement des convocations / ordres / commandement (estafette)." },
			{ key = "TailleMaxBoite", name = "Lettres max en boîte", type = "int",
			  default = C.TailleMaxBoite, min = 1, max = 500 },
			{ key = "TailleMaxCarnet", name = "Pages max aux archives", type = "int",
			  default = C.TailleMaxCarnet, min = 1, max = 500 },
			{ key = "MaxDossiers", name = "Dossiers max par joueur", type = "int",
			  default = C.MaxDossiers, min = 1, max = 100 },
			{ key = "AccuseLecture", name = "Accusé de lecture", type = "bool",
			  default = C.AccuseLecture,
			  help = "Prévenir l'expéditeur quand sa lettre personnelle est lue." },
			{ key = "CourrierBienvenue", name = "Courrier de bienvenue", type = "bool",
			  default = C.CourrierBienvenue,
			  help = "Lettre automatique du commandement à chaque nouvelle recrue." },

			-- ---------- Relais Discord ----------
			{ key = "DiscordActif", name = "Relais Discord actif", type = "bool",
			  default = D.actif and true or false, header = "Relais Discord",
			  help = "Publie le courrier dans les salons Discord. Les URL se collent dans data/courrier_militaire/ (pas ici)." },
			{ key = "DiscordCorpsComplet", name = "Publier le texte complet", type = "bool",
			  default = D.CorpsComplet and true or false,
			  help = "Décoché : seulement l'entête (expéditeur + objet), sans le corps de la lettre." },
			{ key = "DiscordConvocation", name = "Publier les convocations", type = "bool",
			  default = not D.Types or D.Types.convocation ~= false },
			{ key = "DiscordOrdre", name = "Publier les ordres de mission", type = "bool",
			  default = not D.Types or D.Types.ordre ~= false },
			{ key = "DiscordCommandement", name = "Publier le courrier du commandement", type = "bool",
			  default = not D.Types or D.Types.commandement ~= false },
			{ key = "DiscordPerso", name = "Publier les lettres personnelles", type = "bool",
			  default = not D.Types or D.Types.perso ~= false,
			  help = "Attention : expose la correspondance privée des joueurs dans le salon." },
			{ key = "DiscordMentions", name = "Mentionner les destinataires", type = "bool",
			  default = D.Mentions ~= false,
			  help = "Ping le destinataire dans le salon Discord." },
			{ key = "DiscordMentionsNom", name = "Reconnaître par le nom", type = "bool",
			  default = D.MentionsParNom ~= false,
			  help = "Retrouve automatiquement le compte Discord du destinataire par son nom RP (nécessite le jeton de bot dans data/courrier_militaire/). Décoché : seules les correspondances écrites à la main dans discord_ids.txt sont utilisées." },
			{ key = "DiscordMaxMentions", name = "Mentions max par message", type = "int",
			  default = D.MaxMentions or 25, min = 1, max = 100,
			  help = "Au-delà (ordre adressé à tout un job), le message part sans ping." },
			{ key = "DiscordNomBot", name = "Nom du bot Discord", type = "string",
			  default = D.NomBot or "Poste aux Armées" },
			{ key = "DiscordDelai", name = "Délai entre messages (s)", type = "float",
			  default = D.DelaiEntreMessages or 1.5, min = 0.5, max = 10,
			  help = "Lissage anti rate-limit Discord (~30 messages/minute max)." },
		},
	})

	-- Si la config était déjà chargée au moment du Register, on l'applique tout de suite.
	if LimuleLib.ServerConfig.Get("courrier") then
		appliquer(LimuleLib.ServerConfig.Get("courrier"))
	end
end

Register()
hook.Add("LimuleLib.Ready", "Courrier.RegisterConfig", Register)

