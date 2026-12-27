-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/quests/sh_quests_config.lua
-- Quest system: settings and the list of every quest (design: Obsidian note "07 - Système de quêtes").
-- Shared so the client knows the names; progress and rewards are decided by the server only.
--
-- A quest:   { id, name, desc, side, event, target, xp, match, distinct, reward }
--   side     : "prisoner" (prisoners and escaped), "guard" or "any"
--   event    : what counts (see the list below), target = how many
--   match    : the event data must have these values, e.g. { btype = "bars" }
--   distinct : count different values of this data key only (e.g. 3 different obstacle types)
--   reward   : item put in the stash (never in the hands): { res = { metal = 2 } } or { wep = "weapon_jb_lockpick" }
--
-- Events (sent by gamemode/quests/sv_quests_events.lua):
--   resource, mine, gold, buy, spend (amount = $), earn (amount = $), craft (data.id), lockpick,
--   break (data.btype: bars/fence/plate/gate), attachment, escape, escape_squad, free, hold,
--   taser, disarm, repair (data.btype), catch, headshot, guard_round, rock (broken), crate, dealer, bomb_duo,
--   heal (amount = HP given to others), seize (amount = weapons and tools dropped by a cuffed prisoner), craft (data.gun)
JailBreak.QuestConfig = {
    minPlayers = 6,        -- quests (except the tutorials) only progress with this many players online... (convar jb_quests_minplayers)
    minGuards = 1,         -- ...and this many guards
    guardXPBonus = 0.25,   -- guard quests give 25 % more XP: the guard role is the hardest to fill
    resetHour = 6,         -- dailies at 6:00 (server time), weeklies on Monday 6:00
    -- Quiet server: from smallPlayers, the quests that need no opponent go on (user 2026-12-25). The others wait for minPlayers.
    smallPlayers = 2,
    smallEvents = { resource = true, mine = true, rock = true, gold = true, buy = true, spend = true, earn = true, craft = true,
        lockpick = true, ["break"] = true, attachment = true, crate = true, dealer = true },
    dailyPerSide = 4,      -- 4 prisoner + 4 guard dailies
    dailySmall = 2,        -- of the 4 prisoner dailies, at least this many go on on a quiet server
    weeklyCount = 8,       -- 5 prisoner + 3 guard
    rerollsPerDay = 1,
    stashSize = 5,
    holdTime = 300,        -- "Tiens bon": seconds an escaped player stays alive outside
    squadEscapeWindow = 120, -- two squad mates escaping within this many seconds = "escape together"
    freeRadius = 800,      -- an escaped player this close to a prisoner who gets out "freed" him
    sameVictimWait = 180,  -- the same prisoner tased or cuffed again by the same guard counts once per 3 minutes, even after a new life
    firstWeek = "2026-12-28", -- Monday of the first full week: the opening evening (Sunday 27) already belongs to it
    contractXP = { easy = 50, medium = 100, hard = 200, mid = 150 },
}

-- XP for useful actions, on top of the quests (user 2026-12-25). Works from minPlayers players, even while the quests are paused.
-- Server: sv_quests_actions.lua. The names of the events are the ones listed above.
JailBreak.ActionXP = {
    minPlayers = 2,        -- humans connected: no farming alone
    window = 2700,         -- seconds: the limits below are per 45 minutes of the clock, not per round (short rounds in a row)
    roundMax = 600,        -- XP of the actions, per player and per window (time and end of round are not in it)
    needGuard = { escape = true, free = true }, -- worth nothing (XP and coins) while nobody guards the prison
    events = {
        escape = 100, catch = 75, free = 50, gold = 50, ["break"] = 30, lockpick = 25, repair = 25,
        disarm = 20, craft = 15, taser = 15, crate = 5, resource = 3, mine = 2,
    },
    -- Legitimate kills only (user 2026-12-25), rules in sv_quests_actions.lua. An escaped player killed by a guard is "catch" above.
    -- A guard gets the same for an armed prisoner as for cuffing him (disarm): killing is never the better choice.
    kill = {
        guard = 30,        -- a prisoner or an escaped player kills a guard
        armed = 20,        -- a guard kills a prisoner who has a firearm or a knife in his hands, or who has just hurt a guard
        armedFor = 5,      -- seconds: still "armed" after he put the weapon away or threw it
        hurtFor = 10,      -- seconds: still a threat after he hurt a guard, whatever he used
        sameWait = 180, sameMax = 3, -- same victim: one paid kill per 3 minutes, 3 per window (two friends killing each other)
        roundMax = 300,    -- XP of the kills per window, inside roundMax: the rest must come from playing the objectives
    },
    timeXP = 25, timeEvery = 300, -- each 5 minutes really played (not AFK, not on staff duty)
    roundXP = 100, roundShare = 0.5, -- round finished after playing at least this share of it
    roundFull = 1200,      -- seconds: a round pays its full bonus (XP and coins) from 20 minutes, less in proportion under it
}

-- XP needed to go from level n to n+1: the first levels come fast, the big ones take very long.
-- A change of this curve needs a new QuestCurve number and its conversion (Load in sv_quests.lua): nobody may lose a level.
JailBreak.QuestCurve = 2
function JailBreak:QuestLevelNeed(level)
    return 150 + 50 * level + 12 * level * level
end

-- XP saved with the first curve (500 + 250 per level) -> same level and same share of the bar on the present one
function JailBreak:QuestXPFromCurve1(xp)
    local level, base = 1, 0
    while xp >= 500 + 250 * level do
        xp = xp - (500 + 250 * level)
        base = base + self:QuestLevelNeed(level)
        level = level + 1
    end
    return base + math.floor(xp / (500 + 250 * level) * self:QuestLevelNeed(level))
end

-- Level, XP inside the level and XP needed for the next one, from the total XP
function JailBreak:QuestLevel(xp)
    local level = 1
    while xp >= self:QuestLevelNeed(level) do
        xp = xp - self:QuestLevelNeed(level)
        level = level + 1
    end
    return level, xp, self:QuestLevelNeed(level)
end

JailBreak.ResourceNames = {
    wood = "bois", plastic = "plastique", metal = "métal", hinge = "charnière", gunpowder = "poudre",
    glue = "colle", cloth = "tissu", wepkits = "kit d'arme", base = "base",
}

-- Guided tutorials, one per side. One step at a time; progress is kept when the player dies.
-- The prisoner one stops at the lockpick: he finds out the rest by himself (user rule 2026-12-25).
-- marker = what the 3D marker points at (nearest one): an entity class or "broken" (MARKERS in sv_quests.lua).
-- needs = product of the vending machine he must have first: the marker leads him to a machine, or to a rock to earn its price.
JailBreak.QuestTutorials = {
    prisoner = {
        name = "Premiers pas", title = "Fraîchement sorti",
        steps = {
            { event = "resource", target = 3, xp = 50,  marker = "collectable", name = "Ramasse 3 ressources", desc = "Elles traînent au sol : marche dessus. Ton inventaire s'ouvre avec I." },
            { event = "mine",     target = 1, xp = 50,  marker = "jb_rock",     name = "Mine une roche", desc = "Sors la pioche et frappe une roche : chaque coup rapporte de l'argent." },
            { event = "buy",      target = 1, xp = 50,  marker = "jb_vending",  name = "Achète au distributeur", desc = "E sur le distributeur. Ton argent est perdu à la mort : dépense-le." },
            { event = "craft",    target = 1, xp = 100, marker = "craft_table", match = { id = "lockpick" }, name = "Fabrique un crochet", desc = "E sur un établi. Pas assez de matériaux ? Ton colis de bienvenue t'attend dans la planque (F1)." },
        },
    },
    guard = {
        name = "Première garde", title = "Maton",
        steps = {
            { event = "taser",  target = 1, xp = 50,  name = "Tase un prisonnier", desc = "Taser en main, clic gauche : il est étourdi un court instant." },
            { event = "disarm", target = 1, xp = 100, name = "Passe-lui les menottes", desc = "Menottes en main, maintiens clic gauche sur lui. Instantané s'il est tasé." },
            { event = "repair", target = 1, xp = 100, marker = "broken", needs = "wrench", name = "Répare un obstacle", desc = "Clé de réparation au distributeur : la pioche y est gratuite, mine pour la payer. Puis maintiens clic gauche sur un obstacle cassé." },
            { event = "catch",  target = 1, xp = 200, bonus = true, name = "Bonus : rattrape un Évadé", desc = "Un Évadé tué redevient prisonnier." },
        },
    },
}

-- Colis de bienvenue: materials for the tutorial's lockpick and crowbar, put in the stash once
JailBreak.QuestWelcomePack = { label = "Colis de bienvenue", res = { glue = 1, plastic = 1, wood = 1, metal = 2, cloth = 1 } }

-- Round contracts: one easy, one medium, one hard at the start of the round, one more at half time.
JailBreak.QuestContracts = {
    prisoner = {
        easy   = { { event = "mine", target = 15, name = "Mine 15 coups" }, { event = "resource", target = 10, name = "Ramasse 10 ressources" }, { event = "buy", target = 1, name = "Achète au distributeur" },
            { event = "rock", target = 3, name = "Casse 3 roches" }, { event = "craft", target = 1, match = { id = "lockpick" }, name = "Fabrique un crochet" } },
        medium = { { event = "craft", target = 2, name = "Fabrique 2 objets" }, { event = "lockpick", target = 2, name = "Crochète 2 portes" }, { event = "earn", target = 300, name = "Gagne 300 $" },
            { event = "spend", target = 400, name = "Dépense 400 $ au distributeur" }, { event = "crate", target = 4, name = "Livre 4 caisses en Évadé" } },
        hard   = { { event = "escape", target = 1, name = "Évade-toi" }, { event = "break", target = 1, match = { btype = "gate" }, name = "Fais sauter la grande porte" }, { event = "break", target = 4, name = "Casse 4 obstacles" },
            { event = "lockpick", target = 5, name = "Crochète 5 portes" }, { event = "bomb_duo", target = 1, name = "Pose une bombe à deux" } },
        mid    = { { event = "break", target = 2, name = "Casse 2 obstacles" }, { event = "free", target = 1, name = "Fais sortir un prisonnier" }, { event = "attachment", target = 1, name = "Trouve un accessoire d'arme" },
            { event = "rock", target = 5, name = "Casse 5 roches" } },
    },
    guard = {
        easy   = { { event = "taser", target = 3, name = "Tase 3 prisonniers" }, { event = "repair", target = 1, name = "Répare 1 obstacle" },
            { event = "disarm", target = 2, name = "Menotte 2 prisonniers" } },
        medium = { { event = "disarm", target = 4, name = "Menotte 4 prisonniers" }, { event = "headshot", target = 5, name = "5 tirs à la tête, détenus armés" },
            { event = "repair", target = 2, name = "Répare 2 obstacles" } },
        hard   = { { event = "catch", target = 1, name = "Rattrape un Évadé" }, { event = "disarm", target = 8, name = "Menotte 8 prisonniers" },
            { event = "seize", target = 6, name = "Confisque 6 outils" } },
        mid    = { { event = "repair", target = 3, name = "Répare 3 obstacles" }, { event = "taser", target = 5, name = "Tase 5 prisonniers" },
            { event = "seize", target = 3, name = "Confisque 3 outils" } },
    },
}

-- Dailies: 4 drawn per side and per player, the same draw all day
JailBreak.QuestDailies = {
    { id = "d_miner",    side = "prisoner", event = "mine",       target = 60,  xp = 400, name = "Mineur",        desc = "60 coups de pioche", reward = { res = { metal = 2 } } },
    { id = "d_collect",  side = "prisoner", event = "resource",   target = 40,  xp = 350, name = "Collecteur",    desc = "40 ressources ramassées", reward = { res = { wood = 2 } } },
    { id = "d_craft",    side = "prisoner", event = "craft",      target = 6,   xp = 400, name = "Artisan",       desc = "6 objets fabriqués", reward = { res = { glue = 1, cloth = 1 } } },
    { id = "d_picker",   side = "prisoner", event = "lockpick",   target = 4,   xp = 450, name = "Serrurier",     desc = "4 portes crochetées", reward = { wep = "weapon_jb_lockpick" } },
    { id = "d_breaker",  side = "prisoner", event = "break",      target = 6,   xp = 450, name = "Casseur",       desc = "6 obstacles cassés", reward = { res = { metal = 2 } } },
    { id = "d_client",   side = "prisoner", event = "spend",      target = 800, xp = 300, name = "Client fidèle", desc = "800 $ dépensés au distributeur", reward = { res = { gunpowder = 1 } } },
    { id = "d_looter",   side = "prisoner", event = "attachment", target = 3,   xp = 350, name = "Pilleur",       desc = "3 accessoires d'arme ramassés" },
    { id = "d_together", side = "prisoner", event = "escape_squad", target = 1, xp = 500, name = "Ensemble",      desc = "S'évader avec un coéquipier d'escouade", reward = { wep = "weapon_jb_crowbar" } },
    { id = "d_hold",     side = "prisoner", event = "hold",       target = 1,   xp = 400, name = "Tiens bon",     desc = "Rester 5 min dehors en vie (Évadé)" },
    { id = "d_rocks",    side = "prisoner", event = "rock",       target = 8,   xp = 400, name = "Casse-cailloux", desc = "8 roches cassées", reward = { res = { metal = 1, gunpowder = 1 } } },
    { id = "d_crates",   side = "prisoner", event = "crate",      target = 10,  xp = 400, name = "Manutention",   desc = "10 caisses livrées à l'entrepôt (Évadé)", reward = { res = { plastic = 2 } } },
    { id = "d_supply",   side = "prisoner", event = "craft",      target = 3,   xp = 350, name = "Fournisseur",   desc = "3 crochets fabriqués", match = { id = "lockpick" }, reward = { res = { plastic = 1, glue = 1 } } },
    { id = "d_savings",  side = "prisoner", event = "earn",       target = 1500, xp = 350, name = "Petit pécule", desc = "1 500 $ gagnés" },
    { id = "d_bars",     side = "prisoner", event = "break",      target = 3,   xp = 400, name = "Limeur",        desc = "3 barreaux cassés", match = { btype = "bars" }, reward = { res = { metal = 2 } } },
    { id = "d_gun",      side = "prisoner", event = "craft",      target = 1,   xp = 450, name = "Armurerie maison", desc = "1 arme à feu fabriquée à l'établi", match = { gun = true } },
    { id = "d_dealer",   side = "prisoner", event = "dealer",     target = 2,   xp = 300, name = "Sous le manteau", desc = "2 achats au marchand d'armes (Évadé)" },
    { id = "d_guide",    side = "prisoner", event = "free",       target = 2,   xp = 500, name = "Guide",         desc = "2 prisonniers aidés à sortir (Évadé)" },
    { id = "d_heal",     side = "prisoner", event = "heal",       target = 150, xp = 450, name = "Infirmerie",    desc = "150 PV rendus à d'autres détenus (classe Médecin)" },

    { id = "d_taser",    side = "guard", event = "taser",    target = 15, xp = 500, name = "Électrique", desc = "15 prisonniers tasés" },
    { id = "d_disarm",   side = "guard", event = "disarm",   target = 10, xp = 450, name = "Fouille",    desc = "10 prisonniers menottés" },
    { id = "d_repair",   side = "guard", event = "repair",   target = 8,  xp = 400, name = "Réparateur", desc = "8 obstacles réparés" },
    { id = "d_aim",      side = "guard", event = "headshot", target = 25, xp = 400, name = "Précision",  desc = "25 tirs à la tête sur des détenus armés ou évadés" },
    { id = "d_hunter",   side = "guard", event = "catch",    target = 2,  xp = 500, name = "Chasseur",   desc = "2 Évadés rattrapés" },
    { id = "d_shift",    side = "guard", event = "guard_round", target = 1, xp = 350, name = "Prise de poste", desc = "Finir 1 round après en avoir joué la moitié en gardien" },
    { id = "d_seize",    side = "guard", event = "seize",    target = 10, xp = 450, name = "Saisie",     desc = "10 outils confisqués à des détenus menottés" },
    { id = "d_welder",   side = "guard", event = "repair",   target = 4,  xp = 400, name = "Soudeur",    desc = "4 barreaux réparés", match = { btype = "bars" } },
    { id = "d_firstaid", side = "guard", event = "heal",     target = 150, xp = 450, name = "Premiers secours", desc = "150 PV rendus à d'autres gardiens (classe Secouriste)" },
}

-- Weeklies: 8 drawn per player, the same draw all week (Monday 6:00)
JailBreak.QuestWeeklies = {
    { id = "w_escape",  side = "prisoner", event = "escape",       target = 8,   xp = 2000, name = "Cavale",       desc = "S'évader 8 fois", reward = { wep = "weapon_jb_crowbar" } },
    { id = "w_craft",   side = "prisoner", event = "craft",        target = 30,  xp = 1500, name = "Atelier",      desc = "30 objets fabriqués", reward = { res = { metal = 3, hinge = 1 } } },
    { id = "w_gold",    side = "prisoner", event = "gold",         target = 1,   xp = 800,  name = "Pépite",       desc = "Trouver un lingot d'or" },
    { id = "w_methods", side = "prisoner", event = "break",        target = 3,   xp = 1500, name = "Méthodes",     desc = "Casser 3 types d'obstacles différents", distinct = "btype", reward = { wep = "weapon_jb_cutter" } },
    { id = "w_squad",   side = "prisoner", event = "escape_squad", target = 3,   xp = 1000, name = "Bande",        desc = "3 évasions en escouade" },
    { id = "w_mine",    side = "prisoner", event = "mine",         target = 300, xp = 1200, name = "Carrière",     desc = "300 coups de pioche", reward = { res = { gunpowder = 2 } } },
    { id = "w_disarm",  side = "guard",    event = "disarm",       target = 60,  xp = 1800, name = "Fouille au corps", desc = "60 détenus menottés" },
    { id = "w_taser",   side = "guard",    event = "taser",        target = 60,  xp = 1500, name = "Haute tension", desc = "60 prisonniers tasés" },
    { id = "w_rounds",  side = "guard",    event = "guard_round",  target = 5,   xp = 1500, name = "Service",      desc = "Finir 5 rounds après en avoir joué la moitié en gardien" },
    { id = "w_rocks",   side = "prisoner", event = "rock",         target = 50,  xp = 1400, name = "Démolition",   desc = "50 roches cassées", reward = { res = { metal = 3 } } },
    { id = "w_doors",   side = "prisoner", event = "lockpick",     target = 25,  xp = 1500, name = "Passe-partout", desc = "25 portes crochetées", reward = { wep = "weapon_jb_lockpick" } },
    { id = "w_crates",  side = "prisoner", event = "crate",        target = 50,  xp = 1400, name = "Heures sup",   desc = "50 caisses livrées à l'entrepôt (Évadé)" },
    { id = "w_duo",     side = "prisoner", event = "bomb_duo",     target = 3,   xp = 1500, name = "Duo explosif", desc = "3 bombes posées à deux", reward = { res = { gunpowder = 2 } } },
    { id = "w_heal",    side = "prisoner", event = "heal",         target = 1000, xp = 1600, name = "Sur le pont", desc = "1 000 PV rendus à d'autres détenus (classe Médecin)" },
    { id = "w_repair",  side = "guard",    event = "repair",       target = 40,  xp = 1600, name = "Chantier",     desc = "40 obstacles réparés" },
    { id = "w_catch",   side = "guard",    event = "catch",        target = 8,   xp = 1800, name = "Traque",       desc = "8 Évadés rattrapés" },
    { id = "w_gheal",   side = "guard",    event = "heal",         target = 1000, xp = 1600, name = "Urgences",    desc = "1 000 PV rendus à d'autres gardiens (classe Secouriste)" },
}

-- Career: permanent achievements, each gives a title
JailBreak.QuestCareer = {
    { id = "c_first",   event = "escape",   target = 1,    xp = 200,  name = "Première évasion", desc = "Sortir une fois",         title = "Évadé" },
    { id = "c_escape",  event = "escape",   target = 100,  xp = 3000, name = "Récidiviste",      desc = "100 évasions",           title = "Récidiviste" },
    { id = "c_gold",    event = "gold",     target = 1,    xp = 300,  name = "Chercheur d'or",   desc = "Trouver un lingot d'or", title = "Chercheur d'or" },
    { id = "c_gate",    event = "break",    target = 1,    xp = 500,  name = "Artificier",       desc = "Faire sauter la grande porte", match = { btype = "gate" }, title = "Artificier" },
    { id = "c_craft",   event = "craft",    target = 200,  xp = 2000, name = "Artisan",          desc = "200 objets fabriqués",   title = "Artisan" },
    { id = "c_disarm",  event = "disarm",   target = 500,  xp = 3000, name = "Matricule",        desc = "500 détenus menottés",       title = "Matricule" },
    { id = "c_repair",  event = "repair",   target = 200,  xp = 2000, name = "Bricoleur",        desc = "200 obstacles réparés",  title = "Bricoleur" },
    { id = "c_aim",     event = "headshot", target = 1000, xp = 3000, name = "Œil de lynx",      desc = "1 000 tirs à la tête sur des détenus armés ou évadés",   title = "Œil de lynx" },
    -- Long goals (user 2026-12-25), counted from the day they were added
    { id = "c_escape10", event = "escape",  target = 10,   xp = 800,  name = "Habitué",          desc = "10 évasions",            title = "Habitué" },
    { id = "c_escape500", event = "escape", target = 500,  xp = 10000, name = "Insaisissable",   desc = "500 évasions",           title = "Insaisissable" },
    { id = "c_rocks",   event = "rock",     target = 1000, xp = 3000, name = "Travaux forcés",   desc = "1 000 roches cassées",   title = "Bagnard" },
    { id = "c_locks",   event = "lockpick", target = 300,  xp = 3000, name = "Sans clé",         desc = "300 portes crochetées",  title = "Sans clé" },
    { id = "c_break",   event = "break",    target = 500,  xp = 4000, name = "Bulldozer",        desc = "500 obstacles cassés",   title = "Bulldozer" },
    { id = "c_free",    event = "free",     target = 100,  xp = 3000, name = "Libérateur",       desc = "100 prisonniers aidés à sortir", title = "Libérateur" },
    { id = "c_crates",  event = "crate",    target = 500,  xp = 3000, name = "Docker",           desc = "500 caisses livrées",    title = "Docker" },
    { id = "c_heal",    event = "heal",     target = 20000, xp = 4000, name = "Ange gardien",    desc = "20 000 PV rendus aux autres", title = "Ange gardien" },
    { id = "c_catch",   event = "catch",    target = 100,  xp = 4000, name = "Chasseur de primes", desc = "100 Évadés rattrapés", title = "Chasseur de primes" },
    { id = "c_taser",   event = "taser",    target = 500,  xp = 3000, name = "Paratonnerre",     desc = "500 prisonniers tasés",  title = "Paratonnerre" },
    { id = "c_rounds",  event = "guard_round", target = 100, xp = 5000, name = "Doyen",          desc = "100 rounds finis en gardien", title = "Doyen" },
}

-- Lookup by id
JailBreak.QuestById = {}
for _, list in ipairs({ JailBreak.QuestDailies, JailBreak.QuestWeeklies, JailBreak.QuestCareer }) do
    for _, q in ipairs(list) do JailBreak.QuestById[q.id] = q end
end

-- Text of a reward, for the UIs
function JailBreak:QuestRewardLabel(reward)
    if not reward then return nil end
    if reward.label then return reward.label end
    if reward.wep then
        local swep = weapons.GetStored(reward.wep)
        return swep and swep.PrintName or reward.wep
    end
    local parts = {}
    for res, n in SortedPairs(reward.res or {}) do parts[#parts + 1] = n .. " " .. (self.ResourceNames[res] or res) end
    return table.concat(parts, ", ")
end

