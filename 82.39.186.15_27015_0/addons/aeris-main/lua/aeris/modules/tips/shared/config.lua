-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tips/shared/config.lua
local tTag = Aeris.TagReward.Config

Aeris.Tips.Config = {
	FirstDelay = 180,
	Interval = 600,
	Duration = 12,

	ManagerRanks = {
		["superadmin"] = true,
		["animateur"] = true,
	},

	MaxCustom = 30,
	MaxTitle = 60,
	MaxText = 110,
	CustomIcon = "aeris/chatbox/all.png",

	Actions = {
		ticket = {label = "Ticket", command = {"aeris_ticket"}},
		tag = {label = "Tag", command = {"aeris_tag"}},
		rewards = {label = "Récompenses", command = {"say", "!rewards"}},
	},

	List = {
		{
			title = "Du nouveau sur Aeris",
			text = "Découvre les dernières nouveautés en images, ou tape !nouveautes.",
			icon = "aeris/chatbox/all.png",
			tinted = true,
			action = {"aeris_devlog"},
			canShow = function()
				return Aeris.Devlog:CountNew() > 0
			end,
		},
		{
			title = "Un problème ? Appelle le staff",
			text = "Tape !ticket dans le chat et explique ce qui se passe.",
			icon = "aeris/admin/icon.png",
			tinted = true,
			action = {"aeris_ticket"},
			canShow = function(pPlayer)
				return not Aeris:IsStaff(pPlayer)
			end,
		},
		{
			title = "Gagne des diamants toutes les heures",
			text = string.format(
				"Mets %s dans ton pseudo Steam ou le tag %s sur Discord. Tape !tag pour voir comment.",
				tTag.SteamTag,
				tTag.DiscordTag
			),
			icon = "aeris/rewards/diamond.png",
			action = {"aeris_tag"},
			canShow = function()
				local tState = Aeris.TagReward.State

				return not (tState.steam and tState.discord)
			end,
		},
		{
			title = "Toutes les commandes au même endroit",
			text = "Ouvre le chat et tape / pour voir la liste des commandes.",
			icon = "aeris/chatbox/all.png",
			tinted = true,
		},
		{
			title = "Une touche pour l'attaque de base",
			text = "R la sélectionne, puis clic gauche pour frapper. Touche réglable dans le menu des touches.",
			icon = "aeris/weaponselector/fight.png",
			tinted = true,
			canShow = function(pPlayer)
				return Aeris.Fight.IsPokemonPlayer(pPlayer)
			end,
		},
		{
			title = "Pokémon sauvage ou joueur ?",
			text = "Un sauvage a une patte blanche sur un rond rouge au-dessus de la tête. Un joueur n'en a jamais.",
			icon = "aeris/weaponselector/fight.png",
			tinted = true,
			canShow = function(pPlayer)
				return Aeris.Fight.IsPokemonPlayer(pPlayer)
			end,
		},
		{
			title = "Ta récompense du jour t'attend",
			text = "Elle est dans la boutique, tu peux aussi taper !rewards.",
			icon = "aeris/rewards/pokeball.png",
			action = {"say", "!rewards"},
			canShow = function()
				return Aeris.Rewards:HasPending()
			end,
		},
		{
			title = "Tes 3 missions du jour t'attendent",
			text = "Commune, rare et épique : plus c'est long, plus ça rapporte. F9 ou !missions te mène au Ranger.",
			icon = "aeris/police/report.png",
			tinted = true,
			action = {"say", "!missions"},
			canShow = function()
				return Aeris.Missions:HasPending()
			end,
		},
	},
}

