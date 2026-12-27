-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/badges/sh_badges.lua
-- Badges (validated mockup 2026-12-21): icons shown in a centered "Badges" column of the TAB, the name and the
-- player's whole collection on hover, the full collection in the profile (right click > Voir les badges).
-- The badges themselves are edited in game: admin menu > Badges (saved in data/jailbreak/badges.json).
-- The list below is only the starting set, written to that file the first time.
-- Server: badges/sv_badges.lua. Client: badges/cl_badges.lua, scoreboard/, admin/.

JailBreak.BadgeConfig = {
    file = "jailbreak/badges.json",
    -- Badges a player can show at once in the TAB. A rank (SAM usergroup) listed here gets its own number,
    -- the others get "slots". These are only the starting values: admin menu > Badges > Limite par grade
    -- edits them (saved in data/jailbreak/badge_slots.json).
    slots = 1,
    slotsByRank = { vip = 3, moderator = 3, admin = 3, superadmin = 3 },
    slotsFile = "jailbreak/badge_slots.json",
    maxSlots = 3,            -- the TAB column holds 3 badges
    maxBadges = 64,          -- badges that can exist
    playtimeTick = 60,       -- seconds between two playtime counts (and rank badge refreshes)
}

-- Categories, in the order of the profile
JailBreak.BadgeGroups = {
    { id = "staff", name = "Staff" },
    { id = "com",   name = "Communauté" },
    { id = "sup",   name = "Soutien" },
    { id = "game",  name = "Gagnés en jeu" },
}

JailBreak.BadgeRarities = {
    { id = "common",    name = "Commun" },
    { id = "rare",      name = "Rare" },
    { id = "epic",      name = "Épique" },
    { id = "legendary", name = "Légendaire" },
}

-- outline = colored border, filled = solid chip, shine = animated shine (rarest ones)
JailBreak.BadgeStyles = {
    { id = "outline", name = "Contour" },
    { id = "filled",  name = "Plein" },
    { id = "shine",   name = "Brillant" },
}

-- How a badge is obtained:
--   manual = an admin gives it (menu admin > Badges)
--   rank   = automatic while the player has one of the SAM ranks listed (removed when he loses it)
--   stat   = automatic, kept for good, once a counted stat reaches the threshold
--   date   = automatic, kept for good, for everyone who plays until that day (YYYY-MM-DD, included)
JailBreak.BadgeModes = {
    { id = "manual", name = "Donné par un admin" },
    { id = "rank",   name = "Grade SAM" },
    { id = "stat",   name = "Statistique" },
    { id = "date",   name = "Avant une date" },
}

-- Stats counted for every player (saved for good). div: shown divided by it (playtime is counted in minutes).
JailBreak.BadgeStats = {
    { id = "playtime",      name = "Heures de jeu",                    unit = "h", div = 60 },
    { id = "escapes",       name = "Évasions" },
    { id = "clean_escapes", name = "Évasions sans prendre de dégâts" },
    { id = "guard_rounds",  name = "Rounds de garde sans évasion" },
    { id = "gold",          name = "Lingots d'or trouvés" },
    { id = "mining_hits",   name = "Coups de pioche" },
    { id = "disarms",       name = "Joueurs menottés" },
    { id = "class_masters", name = "Classes avec le titre de maître" }, -- classes/sv_classes.lua
    { id = "class_legends", name = "Classes au niveau 50" },
}

-- Icon library (24px, single stroke, currentColor, minimal on purpose). The admin picks one per badge.
JailBreak.BadgeIcons = {
    flag = '<path d="M5 21V4M5 4h11l-2 4 2 4H5"/>',
    bug = '<circle cx="12" cy="14" r="6"/><path d="M12 8v12M9 5l1.5 3M15 5l-1.5 3M6 14H3M21 14h-3M7 10L5 8M17 10l2-2"/>',
    flask = '<path d="M9 3h6M10 3v6L4.5 19a1.5 1.5 0 0 0 1.3 2h12.4a1.5 1.5 0 0 0 1.3-2L14 9V3M7 15h10"/>',
    gem = '<path d="M6 4h12l3 5-9 11L3 9z M3 9h18M12 20 8.5 9 10 4M12 20l3.5-11L14 4"/>',
    camera = '<rect x="3" y="6" width="13" height="12" rx="2"/><path d="m16 10 5-3v10l-5-3"/>',
    crown = '<path d="M3 8l4 4 5-7 5 7 4-4-2 11H5z"/>',
    heart = '<path d="M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"/>',
    ghost = '<path d="M5 21V10a7 7 0 0 1 14 0v11l-2.5-2-2.3 2-2.2-2-2.2 2-2.3-2z"/><path d="M9.5 10h.01M14.5 10h.01"/>',
    wall = '<path d="M3 5h18v14H3zM3 9.7h18M3 14.3h18M9 5v4.7M15 5v4.7M6 9.7v4.6M12 9.7v4.6M18 9.7v4.6M9 14.3V19M15 14.3V19"/>',
    ingot = '<path d="M3 17h18l-3-8H6z M6 9l1.5-3h9L18 9"/>',
    clock = '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    glove = '<path d="M7 11V7a3 3 0 0 1 3-3h4a4 4 0 0 1 4 4v5a5 5 0 0 1-5 5h-3l-3-3z M7 11h4a2 2 0 0 1 0 4H8M9 18v3h7v-3"/>',
    key = '<circle cx="8" cy="15" r="4"/><path d="M11 12l8-8M16 7l2 2M14 9l2 2"/>',
    shield = '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M9 12l2 2 4-4"/>',
    eye = '<path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
    star = '<path d="M12 3l2.8 5.8 6.2.9-4.5 4.4 1.1 6.3L12 17.5 6.4 20.4l1.1-6.3L3 9.7l6.2-.9z"/>',
    skull = '<path d="M12 3a8 8 0 0 0-5 14.2V20h10v-2.8A8 8 0 0 0 12 3z"/><circle cx="9" cy="11" r="1.6"/><circle cx="15" cy="11" r="1.6"/><path d="M10 20v-2M14 20v-2"/>',
    cuffs = '<circle cx="7" cy="15" r="4"/><circle cx="17" cy="15" r="4"/><path d="M7 11V7a2 2 0 0 1 4 0M17 11V7a2 2 0 0 0-4 0M11 7h2"/>',
    bolt = '<path d="M13 2L4 14h7l-1 8 9-12h-7z"/>',
    trophy = '<path d="M8 4h8v5a4 4 0 0 1-8 0z"/><path d="M8 6H4a3 3 0 0 0 4 4M16 6h4a3 3 0 0 1-4 4M12 13v4M8 21h8M9 17h6"/>',
    fire = '<path d="M12 21a6 6 0 0 0 6-6c0-4-3-6-4-10-1 2-2 3-3.5 4C8 11 6 12.5 6 15a6 6 0 0 0 6 6z"/><path d="M12 21a2.5 2.5 0 0 0 2.5-2.5c0-2-2.5-3.5-2.5-3.5s-2.5 1.5-2.5 3.5A2.5 2.5 0 0 0 12 21z"/>',
    pickaxe = '<path d="M14 6l4 4L6 22l-4-4z"/><path d="M3 9c4-4 10-6 18 0-4-2-8-2-11 1"/>',
    music = '<path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/>',
    rocket = '<path d="M12 2c4 3 6 7 5 12l-3 3h-4l-3-3C6 9 8 5 12 2z"/><circle cx="12" cy="9" r="2"/><path d="M7 14l-3 2 1 4 4-2M17 14l3 2-1 4-4-2"/>',
    target = '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1"/>',
    crosshair = '<circle cx="12" cy="12" r="7"/><path d="M12 2v6M12 16v6M2 12h6M16 12h6"/>',
    sword = '<path d="M20 4l-9 9M20 4h-4M20 4v4M11 13l-3 3M6 14l4 4M4 20l2-2"/>',
    knife = '<path d="M3 21l6-6M9 15L20 4c1 4-2 9-7 11z"/>',
    bullet = '<path d="M9 21V10a3 3 0 0 1 6 0v11zM9 16h6"/>',
    bomb = '<circle cx="11" cy="14" r="7"/><path d="M15 8l2-2M17 6l1-3M17 6l3 1"/>',
    fist = '<path d="M7 11V7a2 2 0 0 1 4 0v4M11 10V6a2 2 0 0 1 4 0v5M15 10V8a2 2 0 0 1 4 0v5c0 4-3 8-8 8-3 0-6-2-6-6v-2a2 2 0 0 1 4 0"/>',
    hammer = '<path d="M14 6l4 4-3 3-4-4zM11 9l-8 8 2 2 8-8M14 6l2-2 4 4-2 2"/>',
    wrench = '<path d="M15 4a5 5 0 0 0-5 6l-7 7 3 3 7-7a5 5 0 0 0 6-5l-3 2-3-3z"/>',
    shovel = '<path d="M12 2v11M8 13h8v3a4 4 0 0 1-8 0z"/>',
    lock = '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
    unlock = '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 7.5-2"/>',
    bars = '<path d="M4 3v18M9 3v18M15 3v18M20 3v18M2 8h20"/>',
    door = '<path d="M6 21V3h12v18M3 21h18M14 12h.01"/>',
    chain = '<rect x="3" y="9" width="9" height="6" rx="3"/><rect x="12" y="9" width="9" height="6" rx="3"/>',
    siren = '<path d="M6 18v-6a6 6 0 0 1 12 0v6M4 18h16v3H4zM12 3V1M4 6L3 5M20 6l1-1"/>',
    medal = '<circle cx="12" cy="15" r="5"/><path d="M8 3l4 7 4-7"/>',
    chevrons = '<path d="M6 10l6-4 6 4M6 15l6-4 6 4M6 20l6-4 6 4"/>',
    diamond = '<path d="M12 3l8 9-8 9-8-9z"/>',
    hexagon = '<path d="M12 3l8 4.5v9L12 21l-8-4.5v-9z"/>',
    sparkle = '<path d="M12 3c1 5 4 8 9 9-5 1-8 4-9 9-1-5-4-8-9-9 5-1 8-4 9-9z"/>',
    check = '<circle cx="12" cy="12" r="9"/><path d="M8 12l3 3 5-6"/>',
    plus = '<path d="M12 5v14M5 12h14"/>',
    one = '<path d="M10 7l3-2v14M9 19h7"/>',
    infinity = '<path d="M8 8a4 4 0 1 0 0 8c3 0 5-8 8-8a4 4 0 1 1 0 8c-3 0-5-8-8-8z"/>',
    hourglass = '<path d="M6 3h12M6 21h12M7 3v3l5 6 5-6V3M7 21v-3l5-6 5 6v3"/>',
    calendar = '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/>',
    coin = '<circle cx="12" cy="12" r="9"/><path d="M12 6v12M15 9h-4a1.5 1.5 0 0 0 0 3h2a1.5 1.5 0 0 1 0 3H9"/>',
    moneybag = '<path d="M9 3h6l-2 4h-2zM11 7h2c4 2 6 6 6 9a5 5 0 0 1-5 5h-4a5 5 0 0 1-5-5c0-3 2-7 6-9z"/>',
    gift = '<rect x="4" y="9" width="16" height="12"/><path d="M3 9h18M12 9v12M12 9c-3-5-6-2-4 0M12 9c3-5 6-2 4 0"/>',
    dice = '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M9 9h.01M15 15h.01M12 12h.01"/>',
    clover = '<circle cx="12" cy="8" r="3"/><circle cx="8" cy="12" r="3"/><circle cx="16" cy="12" r="3"/><circle cx="12" cy="16" r="3"/>',
    gamepad = '<rect x="2" y="7" width="20" height="11" rx="5"/><path d="M7 11v3M5.5 12.5h3M15 12h.01M18 13h.01"/>',
    headphones = '<path d="M4 15v-3a8 8 0 0 1 16 0v3"/><rect x="3" y="15" width="4" height="6" rx="1"/><rect x="17" y="15" width="4" height="6" rx="1"/>',
    mic = '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>',
    screen = '<rect x="3" y="5" width="18" height="12" rx="1"/><path d="M8 21h8M12 17v4"/>',
    code = '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5"/>',
    signal = '<path d="M4 20v-3M9 20v-7M14 20V10M19 20V5"/>',
    brush = '<path d="M20 3l-9 9M11 12c-3 0-5 2-5 4s-1 3-3 4c4 1 9 0 9-5z"/>',
    pen = '<path d="M4 20l1-5L16 4l4 4L9 19z"/>',
    book = '<path d="M4 4h7a2 2 0 0 1 2 2v14a2 2 0 0 0-2-2H4zM20 4h-7a2 2 0 0 0-2 2v14a2 2 0 0 1 2-2h7z"/>',
    medic = '<path d="M9 3h6v6h6v6h-6v6H9v-6H3V9h6z"/>',
    pill = '<rect x="3" y="8" width="18" height="8" rx="4"/><path d="M12 8v8"/>',
    coffee = '<path d="M4 8h12v7a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5zM16 10h2a2 2 0 0 1 0 4h-2M8 3v2M12 3v2"/>',
    smile = '<circle cx="12" cy="12" r="9"/><path d="M8 14a5 5 0 0 0 8 0M9 9h.01M15 9h.01"/>',
    alien = '<path d="M12 3c5 0 8 3 8 7 0 5-5 11-8 11s-8-6-8-11c0-4 3-7 8-7zM7 11l3 2M17 11l-3 2"/>',
    robot = '<rect x="5" y="8" width="14" height="11" rx="2"/><path d="M12 4v4M9 13h.01M15 13h.01M9 16h6"/>',
    cat = '<path d="M5 20V9l3-5 3 4h2l3-4 3 5v11zM9 13h.01M15 13h.01"/>',
    paw = '<circle cx="7" cy="10" r="1.8"/><circle cx="12" cy="7" r="1.8"/><circle cx="17" cy="10" r="1.8"/><path d="M8 17a4 4 0 0 1 8 0c0 2-2 3-4 3s-4-1-4-3z"/>',
    fish = '<path d="M3 12c3-5 9-6 13-3l5-3v12l-5-3c-4 3-10 2-13-3zM8 11h.01"/>',
    feather = '<path d="M20 4C10 4 5 10 5 19M20 4c0 8-5 13-13 13M9 13h6"/>',
    leaf = '<path d="M5 19C5 10 10 5 20 4c-1 10-6 15-15 15zM5 19l8-8"/>',
    tree = '<path d="M12 3l6 8h-3l4 6H5l4-6H6zM12 17v4"/>',
    mountain = '<path d="M2 20l7-12 4 6 3-4 6 10z"/>',
    sun = '<circle cx="12" cy="12" r="4"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>',
    moon = '<path d="M20 14A8 8 0 1 1 10 4a6 6 0 0 0 10 10z"/>',
    snowflake = '<path d="M12 2v20M3.3 7l17.4 10M3.3 17l17.4-10"/>',
    cloud = '<path d="M7 19a5 5 0 0 1 0-10 6 6 0 0 1 11 2 4 4 0 0 1 0 8z"/>',
    drop = '<path d="M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z"/>',
    wave = '<path d="M2 12c3-3 5-3 7 0s4 3 7 0 5-3 6 0M2 17c3-3 5-3 7 0s4 3 7 0 5-3 6 0"/>',
    anchor = '<circle cx="12" cy="5" r="2"/><path d="M12 7v14M8 11h8M4 14a8 8 0 0 0 16 0"/>',
    compass = '<circle cx="12" cy="12" r="9"/><path d="M15 9l-2 5-4 1 2-5z"/>',
    pin = '<path d="M12 21s7-6 7-12a7 7 0 0 0-14 0c0 6 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
    house = '<path d="M3 11l9-8 9 8M5 9v12h14V9"/>',
}

-- Starting set (written to data/jailbreak/badges.json the first time; edit them in the admin menu)
JailBreak.BadgeDefaults = {
    { id = "directeur", name = "Directeur", group = "staff", rarity = "legendary", style = "filled", color = "#F5C542", icon = "key",
      desc = "Le patron de la prison. Oui, il a toutes les clés.", how = "Fondateur du serveur", mode = "manual" },
    { id = "admin", name = "Admin", group = "staff", rarity = "epic", style = "filled", color = "#F5C542", icon = "shield",
      desc = "Peut te bannir plus vite que tu ne t'évades.", how = "Équipe du serveur", mode = "rank", ranks = "admin,superadmin" },
    { id = "modo", name = "Modo", group = "staff", rarity = "epic", style = "filled", color = "#E8EDF2", icon = "eye",
      desc = "Lit le chat. Tout le chat. Même celui-là.", how = "Équipe du serveur", mode = "rank", ranks = "moderator" },
    { id = "pionnier", name = "Pionnier", group = "com", rarity = "legendary", style = "shine", color = "#F5C542", icon = "flag",
      desc = "Était là quand les murs sentaient encore la peinture fraîche.", how = "Première semaine · plus jamais distribué",
      mode = "date", date = "2027-01-04" },
    { id = "bughunter", name = "Bug Hunter", group = "com", rarity = "rare", style = "outline", color = "#7CD652", icon = "bug",
      desc = "A trouvé un trou dans le mur. Littéralement, ou dans le code.", how = "Bug confirmé · donné par un admin", mode = "manual" },
    { id = "beta", name = "Bêta-testeur", group = "com", rarity = "epic", style = "outline", color = "#C7D2DC", icon = "flask",
      desc = "A fait crasher le serveur pour que tu n'aies pas à le faire.", how = "Test avant l'ouverture", mode = "manual" },
    { id = "booster", name = "Booster", group = "com", rarity = "rare", style = "outline", color = "#FF6FAE", icon = "gem",
      desc = "A boosté le Discord. Les gardiens le fouillent quand même.", how = "Boost Discord actif", mode = "manual" },
    { id = "createur", name = "Créateur", group = "com", rarity = "rare", style = "outline", color = "#B07CFF", icon = "camera",
      desc = "Filme ses évasions. Les gardiens font coucou à la caméra.", how = "Streamer ou vidéaste validé", mode = "manual" },
    { id = "vip", name = "VIP", group = "sup", rarity = "rare", style = "outline", color = "#36C5D6", icon = "crown",
      desc = "Cellule avec vue. Enfin, presque.", how = "Grade VIP actif", mode = "rank", ranks = "vip" },
    { id = "soutien", name = "Soutien 1re heure", group = "sup", rarity = "epic", style = "outline", color = "#E8C07A", icon = "heart",
      desc = "A payé sa caution avant tout le monde.", how = "Achat pendant le premier mois", mode = "manual" },
    { id = "fantome", name = "Fantôme", group = "game", rarity = "epic", style = "outline", color = "#E8EDF2", icon = "ghost",
      desc = "S'est évadé sans une égratignure. Personne ne l'a vu passer.", how = "S'évader sans prendre de dégâts",
      mode = "stat", stat = "clean_escapes", n = 1 },
    { id = "mur", name = "Mur de briques", group = "game", rarity = "epic", style = "outline", color = "#D9785A", icon = "wall",
      desc = "10 rounds de garde, zéro évasion. Les prisonniers le détestent.", how = "Gardien · 10 rounds sans évasion",
      mode = "stat", stat = "guard_rounds", n = 10 },
    { id = "mineur", name = "Mineur d'or", group = "game", rarity = "rare", style = "outline", color = "#F5C542", icon = "ingot",
      desc = "10 lingots trouvés. Ses poches font un bruit suspect.", how = "Trouver 10 lingots d'or",
      mode = "stat", stat = "gold", n = 10 },
    { id = "veteran", name = "Vétéran", group = "game", rarity = "rare", style = "outline", color = "#9FB3C8", icon = "clock",
      desc = "100 heures derrière les barreaux. Connaît chaque fissure.", how = "100 heures de jeu",
      mode = "stat", stat = "playtime", n = 100 },
    -- addLater: put once in the badges.json of a server that already has one, the other badges are not touched
    { id = "maitre", name = "Maître", group = "game", rarity = "legendary", style = "shine", color = "#F5C542", icon = "medal", addLater = true,
      desc = "A tout donné pour sa classe. Demande-lui un autographe.", how = "Niveau 20 d'une classe",
      mode = "stat", stat = "class_masters", n = 1 },
    { id = "legende", name = "Légende", group = "game", rarity = "legendary", style = "shine", color = "#F5C542", icon = "crown", addLater = true,
      desc = "Les murs de la prison connaissent son nom.", how = "Niveau 50 d'une classe",
      mode = "stat", stat = "class_legends", n = 1 },
    { id = "ring", name = "Champion du ring", group = "game", rarity = "legendary", style = "outline", color = "#FF7A59", icon = "glove",
      desc = "Le ring n'est pas encore ouvert. Échauffe-toi.", how = "Gagner un tournoi de boxe", mode = "manual", soon = true },
}

-- Lua refresh of this file alone: take back the limits saved from the admin menu (server, sv_badges.lua)
if SERVER and JailBreak.BadgeSlotsLoad then JailBreak.BadgeSlotsLoad() end

-- Badges a player may show at once
function JailBreak:BadgeSlots(ply)
    local cfg = self.BadgeConfig
    local n = cfg.slotsByRank[ply:GetUserGroup()] or cfg.slots or 1
    return math.Clamp(n, 0, cfg.maxSlots or 3)
end

-- "a,b,c" <-> { "a", "b", "c" }
function JailBreak:BadgeSplit(s)
    local out = {}
    for part in string.gmatch(tostring(s or ""), "[^,]+") do
        part = string.Trim(part)
        if part ~= "" then out[#out + 1] = part end
    end
    return out
end

