-- oink.industries
-- lua source: addons/avantages/lua/avantages/shared/10_config.lua
-- Config éditable en jeu (superadmin) : limule_menu > Avantages > Configuration.
-- Le token du bot et la clé Steam sont secrets : rangés à part sur le serveur, jamais envoyés aux joueurs.
local A = Limule.GetAddon("avantages")

Avantages = Avantages or {}
local AV = Avantages

-- Les sortes d'avantages. link : il faut avoir lié son Discord ; once : fait ou pas (pas de nombre à atteindre) ;
-- scale : l'objectif de la config est en jours (tag) ou en heures (temps de jeu), compté en secondes ou en minutes.
AV.TYPES = {
    { id = "discord", icon = "discord-logo", link = true, once = true },
    { id = "tag", icon = "tag", scale = 86400 },
    { id = "boost", icon = "rocket-launch", link = true, once = true },
    { id = "invites", icon = "user-plus", link = true },
    { id = "referral", icon = "handshake" },
    { id = "sponsored", icon = "hand-heart", once = true },
    { id = "playtime", icon = "clock", scale = 60 },
    { id = "streak", icon = "calendar-check" },
    { id = "steam_group", icon = "steam-logo", once = true },
    { id = "code", icon = "key", once = true },
}
AV.TYPE = {}
local typeIds, typeLabels = {}, {}
for _, t in ipairs(AV.TYPES) do
    AV.TYPE[t.id] = t
    typeIds[#typeIds + 1] = t.id
    typeLabels[t.id] = "avantages.type." .. t.id
end

local function cat(name) return "avantages.cfg.cat_" .. name end

local function validURL(v)
    if not isstring(v) or v == "" or string.match(v, "^https?://%S+$") then return end
    return A.Error("bad_url")
end

-- Ce qu'une caisse peut donner, et la rareté affichée (couleur de la case, du plus commun au plus rare).
AV.LOOT_TYPES = { "points", "xp", "money", "weapon", "group", "command" }
AV.RARITIES = { "common", "rare", "epic", "legendary" }
local lootLabels, rarityLabels = {}, {}
for _, t in ipairs(AV.LOOT_TYPES) do lootLabels[t] = "avantages.loot." .. t end
for _, r in ipairs(AV.RARITIES) do rarityLabels[r] = "avantages.rarity." .. r end

-- Ce que la config propose tant qu'elle n'a pas été enregistrée en jeu : à adapter dans le menu.
-- 18/12 (sa demande) : plus de paliers d'heures de jeu, parrainage à 1, 3, 5 et 10 filleuls avec des gains qui montent,
-- et des caisses de skins de lbdh_caisses offertes aux grands paliers. Ce sont des caisses à ouvrir sans points,
-- données par la console : lbdh_caisses_donner_caisse <steamid64> <campagne|tresor> <nombre>.
-- label : le nom de la récompense sur la carte (sans lui, une commande s'affiche « Bonus »).
local CAISSE = "lbdh_caisses_donner_caisse {steamid64} "
local FANTASSIN, FANTASSIN2 = "Caisse du fantassin", "2 Caisses du fantassin"
local TRESOR, TRESOR2 = "Trésor de guerre", "2 Trésors de guerre"
local DEFAULT_QUESTS = {
    { type = "discord", goal = 1, points = 100, xp = 50 },
    { type = "tag", goal = 7, points = 400, xp = 200, command = CAISSE .. "extras 1", label = "Valise du permissionnaire" },
    { type = "tag", goal = 30, points = 1500, xp = 750, command = CAISSE .. "tresor 1", label = TRESOR },
    { type = "invites", goal = 5, points = 200, xp = 100 },
    { type = "invites", goal = 10, points = 500, xp = 250, command = CAISSE .. "campagne 1", label = FANTASSIN },
    { type = "boost", goal = 1, points = 500, xp = 250, command = CAISSE .. "extras 1", label = "Valise du permissionnaire" },
    { type = "referral", goal = 1, points = 150, xp = 75 },
    { type = "referral", goal = 3, points = 800, xp = 400, command = CAISSE .. "campagne 1", label = FANTASSIN },
    { type = "referral", goal = 5, points = 1200, xp = 600, command = CAISSE .. "campagne 2", label = FANTASSIN2 },
    { type = "referral", goal = 10, points = 2500, xp = 1200, command = CAISSE .. "tresor 1", label = TRESOR },
    { type = "sponsored", goal = 1, points = 50, xp = 25 },
    { type = "playtime", goal = 5, points = 100, xp = 50 },
    { type = "playtime", goal = 10, points = 150, xp = 100 },
    { type = "playtime", goal = 25, points = 300, xp = 150 },
    { type = "playtime", goal = 50, points = 500, xp = 250, command = CAISSE .. "campagne 1", label = FANTASSIN },
    { type = "playtime", goal = 100, points = 800, xp = 400 },
    { type = "playtime", goal = 200, points = 1200, xp = 600, command = CAISSE .. "tresor 1", label = TRESOR },
    { type = "playtime", goal = 500, points = 3000, xp = 1500, command = CAISSE .. "tresor 2", label = TRESOR2 },
    { type = "streak", goal = 7, points = 500, xp = 250, command = CAISSE .. "extras 1", label = "Valise du permissionnaire" },
    { type = "streak", goal = 14, points = 1000, xp = 500, command = CAISSE .. "campagne 1", label = FANTASSIN },
    { type = "streak", goal = 30, points = 2500, xp = 1200, command = CAISSE .. "tresor 1", label = TRESOR },
    { type = "streak", goal = 60, points = 5000, xp = 2500, command = CAISSE .. "tresor 2", label = TRESOR2 },
}

local DEFAULT_LEVELS = {
    { level = 2, points = 50 },
    { level = 3, points = 75 },
    { level = 5, points = 150, money = 1000 },
    { level = 10, points = 300, money = 5000 },
    { level = 15, points = 400 },
    { level = 20, points = 600, money = 10000 },
    { level = 30, points = 1000 },
    { level = 50, points = 2000, money = 50000 },
}

local DEFAULT_CRATES = {
    { name = "Caisse de ravitaillement", price = 100 },
    { name = "Caisse d'officier", price = 400 },
}

local SUPPLY, OFFICER = DEFAULT_CRATES[1].name, DEFAULT_CRATES[2].name
local DEFAULT_LOOT = {
    { crate = SUPPLY, type = "money", value = "500", weight = 40, rarity = "common" },
    { crate = SUPPLY, type = "xp", value = "50", weight = 30, rarity = "common" },
    { crate = SUPPLY, type = "money", value = "1500", weight = 15, rarity = "rare" },
    { crate = SUPPLY, type = "xp", value = "150", weight = 10, rarity = "rare" },
    { crate = SUPPLY, type = "points", value = "250", weight = 4, rarity = "epic" },
    { crate = SUPPLY, type = "money", value = "5000", weight = 1, rarity = "legendary" },
    { crate = OFFICER, type = "money", value = "2500", weight = 40, rarity = "common" },
    { crate = OFFICER, type = "xp", value = "250", weight = 30, rarity = "common" },
    { crate = OFFICER, type = "money", value = "8000", weight = 15, rarity = "rare" },
    { crate = OFFICER, type = "points", value = "800", weight = 8, rarity = "epic" },
    { crate = OFFICER, type = "xp", value = "1000", weight = 5, rarity = "epic" },
    { crate = OFFICER, type = "money", value = "25000", weight = 2, rarity = "legendary" },
}

-- Chaque lot doit viser une caisse qui existe (par son nom exact).
local function validLoot(loot, values)
    local names = {}
    for _, c in ipairs(istable(values) and values.Crates or {}) do
        if istable(c) and isstring(c.name) then names[string.Trim(c.name)] = true end
    end
    for _, l in ipairs(istable(loot) and loot or {}) do
        local name = istable(l) and string.Trim(tostring(l.crate or "")) or ""
        if not names[name] then return A.Error("unknown_crate", { name = name }) end
    end
end

A.Config({
    name = "avantages.cfg.title",
    fields = {
        -- Général
        { key = "ShowOnJoin", type = "bool", default = true,
          name = "avantages.cfg.show_on_join", desc = "avantages.cfg.show_on_join_desc", category = cat("general") },
        { key = "Currency", type = "choice", default = "money", choices = { "money", "ps1", "ps2", "ps2premium" },
          labels = { money = "avantages.cfg.cur_money", ps1 = "Pointshop", ps2 = "Pointshop 2", ps2premium = "Pointshop 2 premium" },
          name = "avantages.cfg.currency", desc = "avantages.cfg.currency_desc", category = cat("general") },
        { key = "Groups", type = "strlist", default = { "user" }, maxItems = 20, itemMax = 32,
          name = "avantages.cfg.groups", desc = "avantages.cfg.groups_desc", category = cat("general") },
        { key = "FallbackGroup", type = "string", default = "user", max = 32,
          name = "avantages.cfg.fallback", desc = "avantages.cfg.fallback_desc", category = cat("general") },

        -- La liste des avantages
        { key = "Quests", type = "list", default = DEFAULT_QUESTS, window = true, maxItems = 40,
          name = "avantages.cfg.quests", desc = "avantages.cfg.quests_desc", category = cat("quests"),
          entry = {
              { key = "type", type = "choice", default = "discord", choices = typeIds, labels = typeLabels,
                name = "avantages.cfg.q_type" },
              { key = "goal", type = "int", default = 1, min = 1, max = 100000, name = "avantages.cfg.q_goal" },
              { key = "title", type = "string", max = 96, name = "avantages.cfg.q_title" },
              { key = "points", type = "int", default = 0, min = 0, max = 1000000, name = "avantages.cfg.q_points" },
              { key = "xp", type = "int", default = 0, min = 0, max = 1000000, name = "avantages.cfg.q_xp" },
              { key = "group", type = "string", max = 32, name = "avantages.cfg.q_group" },
              { key = "weapons", type = "string", max = 200, name = "avantages.cfg.q_weapons" },
              { key = "command", type = "string", max = 200, name = "avantages.cfg.q_command" },
              { key = "label", type = "string", max = 48, name = "avantages.cfg.l_label" },
              { key = "keep", type = "bool", default = false, name = "avantages.cfg.q_keep" },
              { key = "code", type = "string", max = 32, name = "avantages.cfg.q_code" },
          } },

        -- Points et niveaux
        { key = "PointsPerHour", type = "int", default = 10, min = 0, max = 10000, step = 5,
          name = "avantages.cfg.pph", desc = "avantages.cfg.pph_desc", category = cat("progress") },
        { key = "XpPerHour", type = "int", default = 20, min = 0, max = 100000, step = 5,
          name = "avantages.cfg.xph", desc = "avantages.cfg.xph_desc", category = cat("progress") },
        { key = "LevelBase", type = "int", default = 100, min = 1, max = 1000000, step = 10,
          name = "avantages.cfg.level_base", desc = "avantages.cfg.level_base_desc", category = cat("progress") },
        { key = "LevelStep", type = "int", default = 50, min = 0, max = 1000000, step = 10,
          name = "avantages.cfg.level_step", desc = "avantages.cfg.level_step_desc", category = cat("progress") },
        { key = "MaxLevel", type = "int", default = 50, min = 2, max = 500,
          name = "avantages.cfg.max_level", desc = "avantages.cfg.max_level_desc", category = cat("progress") },
        { key = "Levels", type = "list", default = DEFAULT_LEVELS, window = true, maxItems = 60,
          name = "avantages.cfg.levels", desc = "avantages.cfg.levels_desc", category = cat("progress"),
          entry = {
              { key = "level", type = "int", default = 2, min = 2, max = 500, name = "avantages.cfg.l_level" },
              { key = "points", type = "int", default = 0, min = 0, max = 1000000, name = "avantages.cfg.q_points" },
              { key = "money", type = "int", default = 0, min = 0, max = 100000000, name = "avantages.cfg.l_money" },
              { key = "group", type = "string", max = 32, name = "avantages.cfg.q_group" },
              { key = "weapons", type = "string", max = 120, name = "avantages.cfg.l_weapons" },
              { key = "command", type = "string", max = 200, name = "avantages.cfg.q_command" },
              { key = "label", type = "string", max = 48, name = "avantages.cfg.l_label" },
          } },

        -- Caisses
        { key = "Crates", type = "list", default = DEFAULT_CRATES, maxItems = 8,
          name = "avantages.cfg.crates", desc = "avantages.cfg.crates_desc", category = cat("crates"),
          entry = {
              { key = "name", type = "string", max = 40, name = "avantages.cfg.c_name" },
              { key = "price", type = "int", default = 100, min = 1, max = 1000000, name = "avantages.cfg.c_price" },
          } },
        { key = "Loot", type = "list", default = DEFAULT_LOOT, window = true, maxItems = 160, validate = validLoot,
          name = "avantages.cfg.loot", desc = "avantages.cfg.loot_desc", category = cat("crates"),
          entry = {
              { key = "crate", type = "string", max = 40, name = "avantages.cfg.c_crate" },
              { key = "type", type = "choice", default = "points", choices = AV.LOOT_TYPES, labels = lootLabels,
                name = "avantages.cfg.c_type" },
              { key = "value", type = "string", max = 120, name = "avantages.cfg.c_value" },
              { key = "weight", type = "int", default = 10, min = 1, max = 100000, name = "avantages.cfg.c_weight" },
              { key = "rarity", type = "choice", default = "common", choices = AV.RARITIES, labels = rarityLabels,
                name = "avantages.cfg.c_rarity" },
              { key = "label", type = "string", max = 48, name = "avantages.cfg.l_label" },
          } },

        -- Discord
        -- 18/12 : le Discord LBDH par défaut (« La Bataille Des Haies - WW2 1944 »)
        { key = "GuildId", type = "string", default = "1248400124112011345", max = 24, pattern = "^%d*$", placeholder = "123456789012345678",
          name = "avantages.cfg.guild", desc = "avantages.cfg.guild_desc", category = cat("discord") },
        { key = "BotToken", type = "string", secret = true, max = 120,
          name = "avantages.cfg.token", desc = "avantages.cfg.token_desc", category = cat("discord") },
        { key = "Invite", type = "string", default = "", max = 120, validate = validURL, placeholder = "https://discord.gg/...",
          name = "avantages.cfg.invite", desc = "avantages.cfg.invite_desc", category = cat("discord") },
        { key = "Refresh", type = "int", default = 10, min = 2, max = 120, step = 1,
          name = "avantages.cfg.refresh", desc = "avantages.cfg.refresh_desc", category = cat("discord") },

        -- Tag
        { key = "Tag", type = "string", default = "LBDH", max = 16,
          name = "avantages.cfg.tag", desc = "avantages.cfg.tag_desc", category = cat("tag") },
        -- 18/12 (sa demande : « sur Steam ça sert à rien, il faut que le tag soit sur Discord »)
        { key = "TagWhere", type = "choice", default = "discord", choices = { "any", "discord", "steam" },
          labels = { any = "avantages.cfg.where_any", discord = "avantages.cfg.where_discord", steam = "avantages.cfg.where_steam" },
          name = "avantages.cfg.where", desc = "avantages.cfg.where_desc", category = cat("tag") },
        { key = "SteamKey", type = "string", secret = true, max = 64,
          name = "avantages.cfg.steam_key", desc = "avantages.cfg.steam_key_desc", category = cat("tag") },

        -- Parrainage
        { key = "RefMinutes", type = "int", default = 120, min = 0, max = 6000, step = 30,
          name = "avantages.cfg.ref_minutes", desc = "avantages.cfg.ref_minutes_desc", category = cat("referral") },
        { key = "RefDiscord", type = "bool", default = true,
          name = "avantages.cfg.ref_discord", desc = "avantages.cfg.ref_discord_desc", category = cat("referral") },
        { key = "SponsorDays", type = "int", default = 7, min = 1, max = 90,
          name = "avantages.cfg.sponsor_days", desc = "avantages.cfg.sponsor_days_desc", category = cat("referral") },

        -- Groupe Steam
        { key = "SteamGroup", type = "string", default = "", max = 128,
          placeholder = "https://steamcommunity.com/groups/...",
          name = "avantages.cfg.steam_group", desc = "avantages.cfg.steam_group_desc", category = cat("steam") },
    },
})

A.Perm.Register("admin", { min = "admin", desc = "avantages.perm.admin" })

