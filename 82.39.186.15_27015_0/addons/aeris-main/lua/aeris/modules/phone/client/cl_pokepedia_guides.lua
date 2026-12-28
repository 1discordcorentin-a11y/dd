-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_pokepedia_guides.lua
local Phone = Aeris.Phone

Phone.Pokepedia = Phone.Pokepedia or {}

local Pokepedia = Phone.Pokepedia
local TAGS = {
	pokemon = {name = "Pokémon", color = Color(238, 72, 72)},
	adventure = {name = "Aventure", color = Color(122, 92, 255)},
	jobs = {name = "Récolte et argent", color = Color(232, 150, 30)},
	life = {name = "Vie sur la map", color = Color(47, 127, 224)},
}
local KEY_NAMES = {
	LEFTARROW = "flèche gauche",
	RIGHTARROW = "flèche droite",
	SPACE = "espace",
	MOUSE3 = "molette",
}
local SECONDS_PER_HOUR = 3600
local GUIDES = {}

local function Guide(sTag, sName, sIcon, fnBuild)
	GUIDES[#GUIDES + 1] = {tag = TAGS[sTag], name = sName, icon = sIcon, build = fnBuild}
end

local function Percent(flValue)
	return Pokepedia.Percent(flValue)
end

local function Delay(flSeconds)
	return Phone.Draw.Delay(flSeconds)
end

local function Money(iAmount)
	return DarkRP.formatMoney(iAmount)
end

local function Key(sConVar)
	local sKey = Aeris.Bind:GetBindValue(sConVar)
	if sKey == "" then return "touche à choisir dans le menu des touches" end

	return "touche " .. (KEY_NAMES[sKey] or sKey)
end

local function Range(iMin, iMax)
	return iMin == iMax and iMin or iMin .. " à " .. iMax
end

local function SortedBy(tTable, sKey, bDescending)
	local tList = table.ClearKeys(tTable)
	table.SortByMember(tList, sKey, not bDescending)

	return tList
end

local function Collect(tList, fnText)
	local tLines = {}
	for _, tValue in ipairs(tList) do
		tLines[#tLines + 1] = fnText(tValue)
	end

	return tLines
end

Guide("pokemon", "Capture", "aeris/pokedex_v2/pokeball.png", function(Add)
	local CFG = Aeris.PokemonCatch.Config
	Add("Comment faire", {
		"Les Pokémon à capturer sont de vrais joueurs. Ceux des camps sauvages ne se capturent pas.",
		"Prenez une Ball en main depuis l'inventaire, puis lancez-la sur un Pokémon sans dresseur.",
		"Il a " .. Delay(CFG.CaptureResponseTime) .. " pour accepter. S'il accepte, la chance décide.",
		"Moins il a de PV, plus c'est facile : jusqu'à +" .. Percent(CFG.CaptureLowHealthBonus) .. " de chances.",
	})

	local tBalls = {}
	for sClass in pairs(Pokepedia.GetSources()) do
		local tItem = Aeris.Items[sClass]
		if tItem and tItem.useType == "pokeball" then
			tBalls[#tBalls + 1] = {name = tItem.name, rate = tItem.useData.rate}
		end
	end
	Add("Chances de départ", Collect(SortedBy(tBalls, "rate"), function(tBall)
		return tBall.name .. " : " .. Percent(tBall.rate)
	end))

	Add("À savoir", {
		"Après un refus ou sans réponse, attendez " .. Delay(CFG.CaptureRefusalCooldown) .. " avant de retenter.",
		"S'il s'échappe de la Ball, attendez " .. Delay(CFG.CaptureEscapeCooldown) .. ".",
		"Impossible s'il est en combat, K.O. ou dans une Ball, ou si votre équipe est complète.",
	})
end)

Guide("pokemon", "Équipe et objets tenus", "aeris/items/Items a tenir/charcoal.png", function(Add)
	local tCatch = Aeris.PokemonCatch
	local tSlots = {}
	for iSlot = 1, tCatch:GetTeamMaxSlots() do
		tSlots[iSlot] = "Emplacement " .. iSlot .. " : " .. (tCatch:GetTeamSlotRestriction(iSlot) or "ouvert")
	end

	Add("Emplacements", tSlots)
	Add("Vos Pokémon", {
		"Lancer ou rappeler le Pokémon choisi : " .. Key("aeris_trainer_team_use") .. ".",
		"Changer de Pokémon : " .. Key("aeris_trainer_team_prev") .. " ou " .. Key("aeris_trainer_team_next") .. ".",
		"Les Pokémon d'un même dresseur ne peuvent pas se blesser entre eux.",
	})
	Add("Objets tenus", {
		"Depuis l'inventaire, confiez un objet à un Pokémon de l'équipe.",
		"Ses attaques du type de l'objet font +" .. Percent(tCatch.Config.HeldItemBoost - 1) .. " de dégâts.",
	})
end)

Guide("pokemon", "Niveaux et XP", "aeris/items/evolution/rare-candy.png", function(Add)
	local CFG = Aeris.Leveling.Config
	Add("Deux niveaux", {
		"Le niveau global est celui du personnage. Le niveau Pokémon est propre à chaque Pokémon joué.",
		"Le niveau maximum est " .. CFG.MaxLevel .. ".",
	})
	Add("Gagner de l'XP", {
		"En jeu : au moins " .. CFG.AutoXP.amount .. " XP toutes les " .. Delay(CFG.AutoXP.interval) .. ".",
		"Tous : missions du jour, boss, mode AFK.",
		"Joueurs Pokémon : camps sauvages et bonbons XP en plus.",
	})
	Add("Limite", {
		string.format(
			"Après %s XP Pokémon en %d h, les gains baissent de %s, bonbons compris.",
			string.Comma(CFG.Regulator.maxXP, " "), CFG.Regulator.period / SECONDS_PER_HOUR,
			Percent(1 - CFG.Regulator.multiplier)
		),
		"Un Super Bonbon donne alors " .. Percent(CFG.Regulator.multiplier) .. " de l'XP du niveau en cours.",
	})
end)

Guide("pokemon", "Évolution", "aeris/items/evolution/fire-stone.png", function(Add)
	Add("Comment faire", {
		"C'est le joueur Pokémon qui évolue, dans l'autel d'évolution (" .. Key("aeris_evolution_menu_key") .. ").",
		"Selon l'espèce, il faut un niveau Pokémon ou un objet. Le menu montre ce qui manque.",
		"L'objet doit être dans l'inventaire du joueur Pokémon. Il est utilisé pendant l'évolution.",
	})
	Add("À savoir", {
		"Impossible en combat.",
		"La fiche de chaque pierre ou objet d'évolution indique les Pokémon concernés.",
	})
end)

Guide("pokemon", "PC et espèces", "aeris/pokemons/porygon.png", function(Add)
	Add("Au PC", {
		"Dans un Centre Pokémon, un joueur Pokémon peut changer d'espèce au PC, hors combat.",
		"Il débloque une nouvelle espèce avec un point de compétence, si son niveau global suffit.",
		"Les points de compétence viennent des niveaux Pokémon gagnés.",
	})
end)

Guide("pokemon", "Statistiques", "aeris/phone/icons/star.png", function(Add)
	local CFG = Aeris.Stats.Config
	Add("Trois réglages", {
		"IV : tirés au hasard, de 0 à " .. CFG.Stats.pv.iv_max .. " pour chaque statistique.",
		string.format(
			"EV : des points reçus à chaque niveau Pokémon, à répartir. %d au total, %d au plus par statistique.",
			CFG.EVTotalMax, CFG.Stats.pv.ev_max
		),
		"Nature : +" .. Percent(CFG.NatureBonus) .. " sur une statistique, -" .. Percent(CFG.NatureMalus)
			.. " sur une autre. Quelques natures ne changent rien.",
	})
	Add("À savoir", {
		"Statistiques : PV, attaque, défense, vitesse et coups critiques.",
		"Le joueur Pokémon les voit dans le menu des stats (" .. Key("aeris_stats_menu_key") .. ").",
	})
end)

Guide("pokemon", "Combat", "aeris/weaponselector/fight.png", function(Add)
	local CFG, tCombat = Aeris.Fight.Config, Aeris.Stats.Config.Combat
	Add("Les bases", {
		"Seuls les Pokémon se battent. Un dresseur ne prend pas de dégâts.",
		"Un Pokémon équipe " .. CFG.MaxSlots .. " capacités au plus. Presque tous ont aussi une attaque de base ("
			.. Key("aeris_attack_basic") .. ").",
		"L'attaque de base gagne en force à chaque niveau. Au niveau " .. Aeris.Leveling.Config.MaxLevel
			.. ", ses dégâts sont multipliés par " .. CFG.BasicAttack.Damage.max / CFG.BasicAttack.Damage.min .. ".",
		"Les types comptent beaucoup : voyez l'appli Types.",
	})
	Add("Viser et esquiver", {
		"Clic droit : verrouiller l'ennemi visé. Vos capacités partent vers lui. Un autre clic droit le lâche.",
		"Esquive (" .. Key(CFG.Dodge.BindID) .. ") : un bond bref qui évite les coups, au bon moment seulement.",
		"Coup évité : l'esquive revient plus vite et l'adversaire devient fragile un instant.",
	})

	local tLevels = {}
	for _, tSkill in ipairs(Aeris.Skilltree.Config.Skills.neutral) do
		tLevels[#tLevels + 1] = tSkill.level_needed
	end
	Add("Capacités", {
		"Elles se débloquent aux niveaux Pokémon " .. table.concat(tLevels, ", ") .. ".",
		"Pour le second type d'un Pokémon, ces niveaux sont multipliés par "
			.. Aeris.Skilltree.Config.DualTypeLevelMultiplier .. ".",
	})
	Add("Coups critiques", {
		string.format(
			"%s de chances au départ, %s au mieux. Ils font +%s de dégâts.",
			Percent(tCombat.CritChanceBase), Percent(tCombat.CritChanceCap), Percent(tCombat.CritDamageMult - 1)
		),
	})
end)

Guide("pokemon", "K.O. et soins", "aeris/items/Utilisables/potion.png", function(Add)
	Add("Quand un Pokémon tombe K.O.", {
		"Son dresseur est en jeu : il rentre dans sa Ball et doit être soigné au Centre Pokémon.",
		"Sinon, il se réveille soigné au Centre Pokémon le plus proche.",
	})
	Add("Se soigner", {
		"L'infirmière soigne gratuitement les Pokémon rangés dans leur Ball, hors combat.",
		"Les potions rendent des PV, mais ne réveillent pas un Pokémon K.O.",
		"Un Pokémon peut utiliser ses propres potions hors combat, si son dresseur n'est pas en jeu.",
	})
end)

Guide("pokemon", "Vol", "aeris/pokemons/roucarnage.png", function(Add)
	local tFly = Aeris.Fight.Config.Fly
	Add("Voler", {
		"Volent : les Pokémon de type Vol et ceux qui flottent sans ce type (Rubombelle, Spectrum, Magnéti...).",
		"Décoller : " .. Key("aeris_fly_toggle_key") .. ", ou sauter une seconde fois en l'air.",
		"Toucher le sol ou plonger dans l'eau arrête le vol.",
	})
	Add("Endurance", {
		"Elle ne baisse qu'en combat : environ " .. Delay(tFly.MaxStamina / tFly.StaminaDrain) .. " de vol d'affilée.",
	})
end)

Guide("pokemon", "Montures", "aeris/montures/selle_sol.png", function(Add)
	local tMontures = Aeris.Montures.Config
	Add("Comment faire", {
		"Un dresseur peut monter sur certains Pokémon de son équipe. C'est le Pokémon qui dirige.",
		"Approchez-vous de lui, puis montez ou descendez : " .. Key("aeris_mount_toggle_key") .. ".",
		"Il faut la bonne selle dans votre inventaire.",
	})
	Add("Les selles", Collect(Aeris.Shop.Config.Saddles, function(tSaddle)
		local tInfo = tMontures.Saddles[tSaddle.kind]

		return tInfo.name .. " : " .. tInfo.description
	end))
	Add("À savoir", {"Impossible en combat ou pendant une épreuve."})
end)

Guide("pokemon", "Porter un Pokémon", "aeris/pokemons/pikachu.png", function(Add)
	local CFG = Aeris.Portage.Config
	local sTall = string.Replace(tostring(CFG.MaxTall), ".", ",")
	Add("Pour le dresseur", {
		"Interagissez avec un Pokémon de " .. sTall .. " m et " .. CFG.MaxWeight .. " kg au plus pour le porter.",
		"Clic gauche : le lancer. Clic droit : le poser. Le lancer ne blesse pas.",
		"Votre équipe et votre groupe se portent directement. Les autres Pokémon doivent d'abord accepter.",
	})
	Add("Pour le Pokémon", {
		"Appuyez plusieurs fois sur la touche de saut pour vous débattre et vous libérer.",
		"Une fois libéré, personne ne peut vous reprendre pendant " .. Delay(CFG.EscapeDelay) .. ".",
	})
	Add("À savoir", {"Impossible en combat, en duel, dans l'eau profonde ou pendant une épreuve."})
end)

local function CampLevels()
	local tRanges = {}

	for sPreset, tPreset in pairs(Aeris.Camps.Presets) do
		local sBiome = string.match(sPreset, "^%a+")
		local tRange = tRanges[sBiome] or {
			name = Aeris.Camps:GetBiomeName(sPreset),
			min = tPreset.minLevel,
			max = tPreset.maxLevel
		}
		tRange.min = math.min(tRange.min, tPreset.minLevel)
		tRange.max = math.max(tRange.max, tPreset.maxLevel)
		tRanges[sBiome] = tRange
	end

	return Collect(SortedBy(tRanges, "min"), function(tRange)
		return string.format("%s : niveaux %d à %d", tRange.name, tRange.min, tRange.max)
	end)
end

Guide("adventure", "Camps sauvages", "aeris/pokemons/rattata.png", function(Add)
	local CFG = Aeris.Camps.Config
	Add("Le combat", {
		"Des groupes de Pokémon sauvages vivent sur la map. Seuls les joueurs Pokémon peuvent les blesser.",
		"Restez près d'eux : attaqués de trop loin, ils se soignent.",
		"Battus, ils reviennent après " .. Delay(CFG.RespawnTime) .. ".",
		"Plus de " .. CFG.LevelGap.MaxLevelsAbove .. " niveaux au-dessus du camp : pas de combat, ni XP, ni butin.",
	})
	Add("Les gains", {
		"L'XP est partagée selon les dégâts de chacun.",
		"Un sauvage plus fort que vous donne un bonus, jusqu'à +" .. Percent(CFG.LevelGap.MaxXPBonus) .. ".",
		CFG.DropChance .. " % de chances de laisser un objet au sol, et parfois un trésor à revendre.",
	})
	Add("Où aller", CampLevels())
	Add("Difficultés", Collect(CFG.Difficulties, function(tDifficulty)
		return tDifficulty.name .. " : jusqu'au niveau " .. tDifficulty.maxLevel
	end))
end)

Guide("adventure", "Boss", "aeris/pokemons/ronflex.png", function(Add)
	local CFG = Aeris.Bosses.Config
	Add("Comment faire", {
		"Une annonce prévient quand un portail s'ouvre. Il reste ouvert " .. Delay(CFG.PortalLifetime) .. ".",
		"Réunissez assez de joueurs Pokémon devant : le départ se fait en " .. Delay(CFG.LaunchDelay) .. ".",
		"Un dresseur n'entre qu'avec son Pokémon.",
		"Vous avez " .. Delay(CFG.TimeLimit) .. " pour gagner. Les soins sont interdits face au boss.",
	})
	Add("Les boss", Collect(SortedBy(CFG.Bosses, "level"), function(tBoss)
		return string.format(
			"%s (%s) : niveau %d, %d Pokémon minimum", tBoss.name, tBoss.biome, tBoss.level, tBoss.minPlayers
		)
	end))
	Add("À savoir", {
		"Pokémon d'un type avantagé contre le boss : " .. CFG.MaxCounters .. " au maximum.",
		"Chaque Pokémon qui a blessé le boss gagne de l'XP. Son dresseur aussi, s'il est entré avec lui.",
	})
end)

Guide("adventure", "Donjons", "aeris/pokemons/mammochon.png", function(Add)
	if table.IsEmpty(Aeris.Bosses.Dungeons) then return end

	local tLines = {}
	for sBoss, tDungeon in SortedPairs(Aeris.Bosses.Dungeons) do
		tLines[#tLines + 1] = string.format(
			"%s : %d salles, puis %s", tDungeon.name, #tDungeon.rooms - 1, Aeris.Bosses.Config.Bosses[sBoss].name
		)
	end
	Add("Les donjons", tLines)
	Add("Comment faire", {
		"On y entre par le portail du boss, avec les mêmes règles.",
		"Battez tous les Pokémon d'une salle pour ouvrir le passage. Attention aux pièges.",
		"Impossible d'abandonner, d'attaquer un autre joueur, de jeter un objet ou d'utiliser un vélo.",
	})
end)

Guide("adventure", "Mini-events", "aeris/pokemons/magicarpe.png", function(Add)
	local CFG = Aeris.MiniEvents.Config
	local tKinds = CFG.Kinds
	Add("Le principe", {
		"Un event se lance tout seul toutes les " .. Delay(CFG.Interval.min) .. " à " .. Delay(CFG.Interval.max)
			.. ", s'il y a assez de joueurs.",
		"Il est annoncé au moins 2 min avant, avec un repère à l'écran et la mention PvP ou Sans PvP.",
	})
	Add("Les events", {
		tKinds.alpha.title .. " (sans PvP) : battez-le ensemble pour gagner de l'XP et de l'argent.",
		tKinds.meteores.title .. " (sans PvP) : " .. tKinds.meteores.MaxPickups
			.. " objets par joueur, et des roches riches à casser à la pioche.",
		tKinds.colis.title .. " (PvP) : un Pokémon reste à côté " .. Delay(tKinds.colis.OpenTime)
			.. " pour l'ouvrir. Un ennemi à côté bloque l'ouverture. L'argent est partagé avec le groupe.",
		tKinds.voleur.title .. " (PvP) : un Pokémon garde le Magicarpe doré " .. Delay(tKinds.voleur.HoldTime)
			.. ". Mettez le porteur K.O. pour le lui prendre.",
	})
	Add("À savoir", {
		"Le dresseur du Pokémon gagnant touche aussi une part.",
		"Mis K.O. près d'un event, on attend " .. Delay(CFG.Death.Delay) .. " avant de réapparaître.",
		"Les events rapportent " .. Money(CFG.DailyMoneyCap) .. " au plus par joueur et par jour.",
	})
end)

Guide("adventure", "Coffres", "aeris/shop_v2/illustrations/chest.png", function(Add)
	local CFG = Aeris.Chest.Config
	Add("Les trouver", {
		"De nouveaux coffres apparaissent sur la map toutes les " .. Delay(CFG.SpawnInterval) .. ".",
		"Un coffre ouvert revient " .. Delay(CFG.RespawnDelay) .. " plus tard, souvent à un autre endroit.",
		"Leur allure change selon le biome.",
		"Le premier arrivé l'ouvre, et le butin tombe au sol.",
	})
	Add("Raretés", Collect(CFG.Rarities, function(tRarity)
		return tRarity.name .. " : " .. Range(tRarity.slots.min, tRarity.slots.max) .. " objets"
	end))
	Add("À savoir", {"Plus un coffre est rare, plus il a de chances de contenir de l'argent et des objets rares."})
end)

Guide("adventure", "Duels", "aeris/hud/types/icons/fight.png", function(Add)
	local CFG = Aeris.Duel.Config
	Add("Comment faire", {
		"Rejoignez un terrain de combat avec un Pokémon, puis tapez !duel.",
		"L'adversaire a " .. Delay(CFG.AnswerTime) .. " pour répondre.",
		"Les deux Pokémon commencent avec tous leurs PV.",
	})
	Add("Gagner", {
		"Mettez l'adversaire K.O. en " .. Delay(CFG.TimeLimit) .. ".",
		"Si le temps est écoulé, celui qui garde la plus grande part de ses PV gagne.",
		"Sortir du terrain plus de " .. Delay(CFG.ExitTime) .. " fait perdre. !forfait arrête le duel.",
		"Après le duel, chacun retrouve les PV qu'il avait avant.",
	})
	Add("Terrains", Collect(Aeris.Duel:GetTerrains(), function(tTerrain)
		return tTerrain.name
	end))
end)

Guide("adventure", "Arènes", "aeris/hud/types/icons/neutral.png", function(Add)
	Add("Les épreuves", {
		"Chaque arène propose sa propre épreuve. La réussir vous mène au stade de combat.",
		"!abandonner permet de sortir.",
		"Téléphone, rollers et montures sont interdits pendant l'épreuve.",
	})
	Add("Les arènes", Collect(SortedBy(AerisArenes.GAMES, "label"), function(tArena)
		if not tArena.exclusive then return tArena.label end

		return tArena.label .. " : un seul challenger à la fois, " .. Delay(AerisArenes.TIME_LIMIT) .. " maximum"
	end))
end)

Guide("adventure", "Groupes", "aeris/phone/icons/contacts.png", function(Add)
	local CFG = Aeris.Party.Config
	Add("Comment faire", {
		"Interagissez avec un joueur proche pour l'inviter. Il a " .. Delay(CFG.AnswerTime) .. " pour répondre.",
		"Un groupe compte " .. CFG.MaxMembers .. " membres au plus. Seul le chef invite.",
		"Gérer le groupe : !groupe ou " .. Key("aeris_party_menu_key") .. ".",
	})
	Add("À quoi ça sert", {
		"Les PV des membres s'affichent à l'écran.",
		"Les membres ne peuvent plus se blesser, sauf dans un duel accepté.",
		"Les Pokémon d'un dresseur rejoignent le groupe avec lui.",
	})
end)

Guide("adventure", "Missions du jour", "aeris/police/report.png", function(Add)
	local CFG = Aeris.Missions.Config
	Add("Comment faire", {
		"Chaque jour, les Rangers vous proposent " .. CFG.Count .. " missions. Il y en a un près de chaque Centre Pokémon.",
		"Suivre ses missions et trouver un Ranger : !missions ou " .. Key("aeris_missions_menu_key") .. ".",
		"Elles changent à 6 h du matin et dépendent du personnage joué, dresseur ou Pokémon.",
		"Une fois la mission finie, parlez à n'importe quel Ranger pour recevoir le gain.",
	})
	Add("Raretés et gains", {
		"Une mission commune, une rare et une épique par jour : plus elle est longue, plus elle rapporte.",
		"Chaque mission donne de l'XP et un objet, affichés avant de l'accepter.",
		"Au niveau maximum, l'XP est remplacée par de l'argent.",
	})
end)

Guide("adventure", "Quêtes secondaires", "aeris/pokemons/magicarpe.png", function(Add)
	local CFG = Aeris.Quests.Config
	Add("Comment faire", {
		"Des habitants ont besoin d'un dresseur : cherchez les points d'exclamation sur la carte.",
		"Ils prêtent le matériel et donnent un temps limité. Il faut ensuite revenir les voir.",
		"Chaque quête peut être réussie une fois par jour. En cas d'échec, réessayez " .. Delay(CFG.FailDelay)
			.. " plus tard.",
	})
	Add("Les quêtes", Collect(CFG.Order, function(sId)
		local tQuest = CFG.List[sId]

		return tQuest.title .. " : " .. Percent(tQuest.xpLevels) .. " d'un niveau en XP et " .. Money(tQuest.money)
	end))
	Add("La récompense exclusive", {
		"La première réussite de chaque quête donne un objet introuvable en magasin, une seule fois par joueur.",
	})
end)

local function LevelLines(sId)
	local Activities = Aeris.Activities
	local iMax = Activities.Config.MaxLevel

	return {
		"Chaque personnage a son propre niveau, de 1 à " .. iMax .. ". Il monte en pratiquant.",
		"Il est différent du niveau des Pokémon et ne leur donne pas d'XP.",
		"Au niveau " .. iMax .. " : " .. Activities:FormatBonus(sId, iMax) .. ".",
	}
end

Guide("jobs", "Pêche", "aeris/items/fishingrod_common.png", function(Add)
	Add("Comment faire", {
		"Il faut une canne à pêche, vendue par le Vendeur. Lancez la ligne dans l'eau.",
		"Quand ça mord, gardez le trait bleu dans la zone blanche avec vos touches gauche et droite.",
		"Un appât augmente les chances de prise rare. La pluie aussi.",
	})
	Add("Chances sans appât", Collect(SortedBy(Aeris.Fishing.Config.Fishs, "probability", true), function(tRarity)
		return tRarity.name .. " : " .. Percent(tRarity.probability / 100)
	end))
	Add("Niveau de pêche", LevelLines("fishing"))
	Add("Revente", {"Le Pêcheur rachète toutes les prises."})
end)

Guide("jobs", "Minage", "materials/aeris/farm/pioche_en_fer.png", function(Add)
	local tRocks = Aeris.Farm.Rocks
	Add("Comment faire", {
		"Prenez une pioche en main et frappez un rocher. Il casse au bout de " .. tRocks.Settings.hits .. " coups.",
		"Chaque coup peut donner du minerai. Une meilleure pioche augmente les chances.",
		"Un nouveau rocher apparaît " .. tRocks.Settings.respawn_min .. " à " .. tRocks.Settings.respawn_max
			.. " s plus tard.",
	})
	Add("Chances par coup", Collect(SortedBy(Collect(table.ClearKeys(tRocks.Ores), function(tOre)
		return {item = tOre.item, chance = tOre.drop.chance, biome = tOre.biome}
	end), "chance", true), function(tOre)
		local sBiome = Aeris.Weather.Config.BiomeNames[tOre.biome]

		return Aeris.Items[tOre.item].name .. (sBiome and " (" .. sBiome .. ")" or "") .. " : " .. Percent(tOre.chance)
	end))
	Add("Niveau de minage", LevelLines("mining"))
end)

Guide("jobs", "Cuisine", "aeris/items/plats/salade_fruits.png", function(Add)
	local CFG = Aeris.Cooking.Config
	local tKitchens = {}
	for _, tItem in ipairs(Aeris.Houses.Furniture.Config.Items) do
		if tItem.kitchen then
			tKitchens[#tKitchens + 1] = tItem.name .. " : " .. Money(tItem.price) .. (tItem.free and "" or " (VIP)")
		end
	end
	Add("Comment faire", {
		"Achetez un meuble de cuisine dans le catalogue de votre maison et posez-le.",
		"Visez-le, appuyez sur " .. string.upper(input.LookupBinding(CFG.Bind) or "?") .. " et choisissez une recette.",
		"Restez à côté pendant " .. Delay(CFG.CookTime) .. ". Si la cuisson s'arrête, vous gardez vos ingrédients.",
		"Vos colocataires peuvent aussi y cuisiner.",
	})
	Add("Les meubles", tKitchens)
	Add("Les recettes", Collect(CFG.Recipes, function(tRecipe)
		return tRecipe.name .. " (" .. tRecipe.hunger .. " de faim) : " .. Pokepedia.FormatIngredients(tRecipe)
	end))
	Add("Niveau de cuisine", LevelLines("cooking"))
end)

Guide("jobs", "Buissons et baies", "aeris/items/Nourriture/oran.png", function(Add)
	local CFG = Aeris.Bushes.Config
	Add("Comment faire", {
		"Visez un buisson, appuyez sur utiliser et ne bougez pas pendant " .. Delay(CFG.SearchTime) .. ".",
		Percent(CFG.FindChance) .. " de chances d'y trouver une baie.",
		"Un buisson fouillé reste vide " .. Delay(CFG.EmptyTime) .. " pour tout le monde.",
	})
	Add("À savoir", {"Des baies apparaissent aussi par terre, un peu partout."})
end)

Guide("jobs", "Nourriture des biomes", "aeris/items/berry-juice.png", function(Add)
	local CFG = Aeris.BiomeFood.Config
	Add("Comment faire", {
		"Des fruits tombent parfois des arbres quand un joueur est dans le coin.",
		"Visez le fruit au sol et appuyez sur utiliser : le premier arrivé le ramasse.",
		"Mangez-le depuis votre inventaire pour calmer votre faim.",
	})

	local tLines = {}
	for sBiome, tDrops in SortedPairs(CFG.Drops) do
		for sKind, sClass in SortedPairs(tDrops) do
			tLines[#tLines + 1] = Aeris.Weather.Config.BiomeNames[sBiome] .. " : " .. Aeris.Items[sClass].name
				.. " sous " .. CFG.KindNames[sKind]
		end
	end
	Add("Où chercher", tLines)
	Add("À savoir", {
		"Un arbre qui vient de donner un fruit attend " .. Delay(CFG.TreeDelay) .. " avant le suivant.",
		"Un fruit au sol disparaît après " .. Aeris.Inventory.Config.DropLifetimeMinutes .. " min.",
		"Rien ne pousse au Volcan : ses arbres sont brûlés.",
	})
end)

Guide("jobs", "Marchands", "aeris/minimap/blips/shopnpc.png", function(Add)
	local CFG = Aeris.Marchand.Config
	Add("Acheter", {
		"Le Vendeur a toujours le même stock : Balls, potions, pioches, appâts.",
		"Orion vend des objets rares à " .. CFG.MaxSpawn .. " endroits de la map.",
		"Il change de place et de stock toutes les " .. Delay(CFG.RelocateInterval) .. ".",
	})
	Add("Vendre", {
		"Le Pêcheur rachète les prises de pêche.",
		"Le Marchand de minerais rachète les minerais.",
		"Le Vendeur rachète aussi les objets de la catégorie Vente.",
	})
end)

Guide("jobs", "Hôtel de vente", "aeris/coin.png", function(Add)
	local CFG = Aeris.HDV.Config
	Add("Vendre aux joueurs", {
		"Mettez vos objets en vente au prix que vous voulez.",
		CFG.UI.max_listings .. " offres en même temps au plus.",
		"Un objet invendu vous est rendu.",
	})
	Add("Durée et frais", Collect(CFG.Durations, function(tDuration)
		return tDuration.hours .. " h : " .. (tDuration.fee > 0 and Money(tDuration.fee) or "gratuit")
	end))
end)

Guide("jobs", "Récompense du jour", "aeris/rewards/diamond.png", function(Add)
	local tDays = Aeris.Rewards.Config.Days
	Add("Comment faire", {
		"Tapez !rewards chaque jour pour recevoir des diamants.",
		"La récompense grandit pendant " .. #tDays .. " jours, puis la série recommence.",
		"Un jour manqué fait repartir la série au début.",
	})
	Add("La série", {table.concat(tDays, ", ") .. " diamants"})
end)

local AFK_GAINS = {
	xp = function(iAmount) return iAmount .. " XP" end,
	money = Money,
	diamonds = function(iAmount) return iAmount .. (iAmount > 1 and " diamants" or " diamant") end,
}

Guide("jobs", "Mode AFK", "aeris/pokemons/wattouat.png", function(Add)
	local CFG = Aeris.Afk.Config
	Add("Comment faire", {
		"Tapez !afk, ou restez " .. Delay(CFG.IdleTime) .. " sans rien faire.",
		"Vous gagnez 1 point toutes les " .. Delay(CFG.JumpInterval) .. ", jusqu'à " .. CFG.DailyCap .. " par jour.",
		"Ce maximum repart à zéro à 6 h du matin.",
	})
	Add("Échanger ses points", Collect(CFG.Offers, function(tOffer)
		return tOffer.cost .. " points : " .. AFK_GAINS[tOffer.id](tOffer.amount)
	end))
end)

Guide("life", "Faim", "aeris/items/berry-juice.png", function(Add)
	local CFG = Aeris.Hunger.Config
	Add("Comment ça marche", {
		string.format(
			"Vous partez avec %d points de faim et en perdez %d toutes les %d s.",
			CFG.Max, CFG.DecayAmount, CFG.DecayInterval
		),
		"À zéro, vous ne pouvez plus courir et vous marchez " .. Percent(1 - CFG.StarvingSpeedMultiplier)
			.. " moins vite.",
		"Mangez une baie ou buvez quelque chose depuis l'inventaire.",
		"Au café, les boissons chaudes se prennent en main : clic gauche pour boire.",
		"Elle ne baisse pas en mode AFK.",
	})
end)

Guide("life", "Restaurant", "aeris/minimap/blips/restaurant.png", function(Add)
	local CFG = Aeris.Restaurant.Config
	Add("Comment ça marche", {
		"Il se trouve dans la ville de Hauteciel. Commandez auprès du maître d'hôtel, " .. CFG.MaxDishes
			.. " plats au plus.",
		"Asseyez-vous à une table : la serveuse apporte les plats un par un.",
		"Chaque plat se paie quand il arrive. Si vous partez avant, la suite est annulée sans frais.",
		"Clic gauche pour manger ou poser la fourchette.",
	})
	Add("La carte", Collect(CFG.Dishes, function(tDish)
		local sShared = tDish.portions > 1 and ", à partager à " .. tDish.portions or ""

		return tDish.name .. " : " .. Money(tDish.price) .. ", +" .. tDish.hunger .. " de faim par personne" .. sShared
	end))
	Add("À savoir", {
		"Finir sa part rassasie : la faim ne baisse plus pendant quelques minutes, selon le plat.",
		"Un plat à partager se mange à plusieurs autour de la table. Un Pokémon peut en prendre une part, debout.",
	})
end)

Guide("life", "Inventaire", "aeris/items/Items Cles/sac_a_dos.png", function(Add)
	local CFG = Aeris.Inventory.Config
	Add("Comment ça marche", {
		"L'ouvrir : " .. Key("aeris_inventory_menu_key") .. ". Il est commun à tous vos personnages.",
		CFG.BaseSlots .. " emplacements, et " .. Aeris.Items.sac_a_dos.bagSlots .. " de plus avec un sac à dos.",
		"Des objets identiques ne prennent qu'un emplacement.",
		"Nourriture et bonbons : choisissez ×" .. table.concat(CFG.UseQuantities, ", ×") .. " avant de cliquer sur Utiliser.",
		"Un objet jeté disparaît après " .. CFG.DropLifetimeMinutes .. " min.",
	})
end)

Guide("life", "Vélos et rollers", "aeris/pokemons/motisma.png", function(Add)
	Add("Acheter", Collect(Aeris.VeloSeller.Config.Items, function(tEntry)
		return Aeris.Items[tEntry.class].name .. " : " .. Money(tEntry.price)
	end))
	Add("Utiliser", {
		"Ils se sortent et se rangent depuis l'inventaire, avec un dresseur.",
		"Rollers aux pieds, touche pour rouler : " .. string.upper(input.GetKeyName(Aeris.Rollers.Config.ToggleKey)),
		"Le vélo Motismart flotte sur l'eau. Le vélo de ville coule.",
	})
end)

Guide("life", "Maisons", "aeris/minimap/blips/home.png", function(Add)
	local CFG, tFurniture = Aeris.Houses.Config, Aeris.Houses.Furniture.Config
	local tPrices = SortedBy(CFG.Houses, "pricePerDay")
	local iMin, iMax = tPrices[1].pricePerDay, tPrices[#tPrices].pricePerDay
	Add("Louer", {
		"Prix par jour : " .. (iMin == iMax and Money(iMin) or Money(iMin) .. " à " .. Money(iMax)) .. ".",
		CFG.MaxDaysPerPurchase .. " jours par achat, " .. CFG.MaxRemainingDays .. " jours d'avance au plus.",
		"Une seule maison par personnage, avec " .. CFG.MaxRoommates .. " colocataires au plus.",
		"Vendre rend " .. Percent(CFG.SellRefundRate) .. " du prix des jours complets restants.",
	})
	Add("Meubler", {
		"Jusqu'à " .. tFurniture.MaxPlaced .. " meubles posés par maison.",
		"Déplacer un meuble visé : " .. Key("aeris_furniture_move_key") .. ".",
		"Un meuble se revend " .. Percent(tFurniture.SellRate) .. " de son prix.",
	})
end)

Guide("life", "Météo et temps", "aeris/pokemons/morpheo.png", function(Add)
	local CFG = Aeris.Weather.Config
	Add("Comment ça marche", {
		"Une journée du jeu dure " .. Delay(CFG.DayLength) .. ".",
		"Le mauvais temps touche un biome à la fois, pendant " .. Delay(CFG.EventDuration) .. ".",
		"L'appli Météo montre les prochains biomes touchés.",
	})

	local tLines = {}
	for sWeather, tType in SortedPairsByMemberValue(CFG.Types, "name") do
		for _, sEffect in ipairs(CFG.Effects[sWeather]) do
			tLines[#tLines + 1] = tType.name .. " · " .. sEffect
		end
	end
	Add("Effets", tLines)
	Add("Après la pluie", CFG.AfterRainEffects)
end)

Guide("life", "Académie", "aeris/phone/icons/edit.png", function(Add)
	local tQuiz = Aeris.Academy.Config.Quiz
	Add("En classe", {
		"Les professeurs donnent des leçons au tableau.",
		"Devant le tableau, levez la main pour demander la craie.",
		"Le professeur peut noter votre présence et lancer un quiz.",
	})
	Add("Points d'un quiz", {
		tQuiz.GoodAnswer .. " points par bonne réponse, jusqu'à " .. tQuiz.SpeedBonus .. " de plus pour la vitesse.",
	})
end)

Guide("life", "PokéPolice", "aeris/police/badge.png", function(Add)
	local CFG = Aeris.Police.Config
	local tMinutes = CFG.Jail.Minutes
	Add("L'appeler", {
		"Appli Urgence du téléphone : votre position est envoyée aux agents.",
		"Une plainte se dépose à la borne du commissariat.",
	})
	Add("Les sanctions", {
		"Amende : de " .. Money(CFG.Fine.Min) .. " à " .. Money(CFG.Fine.Max) .. ". Vous avez "
			.. Delay(CFG.Fine.AnswerTime) .. " pour l'accepter.",
		"Une amende impayée se règle plus tard à la borne.",
		"Cellule : de " .. tMinutes[1] .. " à " .. tMinutes[#tMinutes] .. " min.",
	})
end)

Guide("life", "Téléphone Motisma", "aeris/phone/icons/phone.png", function(Add)
	local CFG = Phone.Config
	Add("Comment ça marche", {
		"Le sortir ou le ranger : " .. Key("aeris_phone_key") .. ". Il est réservé aux dresseurs.",
		"Votre numéro a " .. CFG.NumberDigits .. " chiffres. Échangez-le avec un dresseur proche dans Contacts.",
		CFG.Social.Name .. " est le réseau social : publications, amis, stories de " .. CFG.Social.StoryHours .. " h.",
	})
	Add("À savoir", {"Interdit pendant une épreuve d'arène ou les mains menottées."})
end)

function Pokepedia.GetGuides()
	local tGuides = {}
	for i, tGuide in ipairs(GUIDES) do
		local tEntry = {
			id = "guide" .. i,
			name = tGuide.name,
			icon = tGuide.icon,
			tint = tGuide.tag.color,
			color = tGuide.tag.color,
			tag = tGuide.tag.name,
			sections = {},
		}
		tGuide.build(function(sTitle, tLines)
			Pokepedia.AddSection(tEntry, sTitle, tLines)
		end)
		if #tEntry.sections > 0 then tGuides[#tGuides + 1] = tEntry end
	end

	return Pokepedia.Prepare(tGuides)
end

