-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/coins/sh_coins.lua
-- Coins: a permanent currency earned by playing. It buys gifts for the whole server and kill messages / sounds,
-- never an advantage in a fight. It is separate from the round money (reset each round) and from the quest XP.
-- EVERY price, gain and duration of the feature is in this file.
JailBreak.Coins = JailBreak.Coins or {}
local C = JailBreak.Coins

-- Gains -------------------------------------------------------------------------------------
-- Goal: about 100 coins for one hour of normal play (one 45 minute round won = about 80).
C.Gain = {
    perMinute = 1,        -- per minute really played in a round (not AFK, not on staff duty)
    afkAfter = 120,       -- seconds without moving or looking around = AFK, the minute is not paid
    roundEnd = 15,        -- round finished after playing at least minShare of it (this and win: less when the round was short, ActionXP.roundFull)
    win = 10,             -- on top, when his side wins
    minShare = 0.5,
    action = 2,           -- useful action (list in sv_coins_gain.lua)
    actionMax = 10,       -- at most per 45 minutes (ActionXP.window)
    firstOfDay = 20,      -- first round finished of the day
    minPlayers = 2,       -- humans connected; under it nothing is earned (no farming alone)
    dayResetHour = 6,     -- same as the quests
}

-- Gifts for everybody -----------------------------------------------------------------------
-- channel: gifts of different channels can run together, two gifts of the same channel never do (the next one waits).
-- time = seconds, gap = pause before the next gift of this channel, prep = announce before it starts
-- stack: bought again by the same player, its time is added to the one he already has. queueMax: gifts waiting (default C.QueueMax)
-- needRound: only sold and started while a round runs. minPlayers: humans needed to buy it.
C.Events = {
    { id = "round", channel = "party", name = "Tournée générale", price = 150, time = 90, prep = 10, gap = 300, needRound = true, minPlayers = 2,
      meta = "90 secondes, pour tout le monde",
      desc = "Chacun reçoit un plateau. On mange pour avoir un effet surprise, ou on lance tout sur les autres. Ça tache, mais ça ne blesse pas." },
    { id = "radio", channel = "music", name = "Radio de la prison", price = 100, time = 150, prep = 0, gap = 120, minPlayers = 2,
      meta = "Un morceau, dans toute la prison",
      desc = "La radio passe ton morceau avec ta dédicace. Clique sur un titre pour écouter un extrait." },
    { id = "xp", channel = "xp", name = "Double XP", price = 500, time = 3600, prep = 0, gap = 0, minPlayers = 1, runPlayers = 4,
      stack = true, queueMax = 50,
      meta = "1 heure, pour tout le monde",
      desc = "Toute l'XP est doublée, quêtes et actions. Achète-le plusieurs fois et les heures s'ajoutent. En pause sous 4 joueurs. Le temps restant est gardé si le serveur redémarre." },
}
C.QueueMax = 3 -- gifts waiting, per channel. A player can only have one waiting per channel (except stack).

-- Songs of the radio: Half-Life 2 music shipped with Garry's Mod, nothing to download
C.Songs = {
    { id = "s1", name = "CP Violation",           file = "music/hl2_song20_submix0.mp3" },
    { id = "s2", name = "Apprehension and Evasion", file = "music/hl2_song29.mp3" },
    { id = "s3", name = "Brane Scan",             file = "music/hl2_song31.mp3" },
    { id = "s4", name = "Triage at Dawn",         file = "music/hl2_song23_suitsong3.mp3" },
}

-- Kill messages and sounds --------------------------------------------------------------------
C.MessagePrice, C.SoundPrice = 200, 300
-- {k} = killer, {v} = victim. No text written by players.
C.Messages = {
    { id = "m_years",   name = "Dix ans de plus",  text = "{k} a prolongé la peine de {v}" },
    { id = "m_hole",    name = "Au trou",          text = "{v} retourne au trou, signé {k}" },
    { id = "m_parole",  name = "Conditionnelle",   text = "{k} a refusé la conditionnelle de {v}" },
    { id = "m_visit",   name = "Pas de visite",    text = "{k} a rayé {v} de la liste des visites" },
    { id = "m_dessert", name = "Privé de dessert", text = "{v} n'aura pas de dessert, merci {k}" },
    { id = "m_file",    name = "Dossier clos",     text = "{k} a fermé le dossier {v}" },
    { id = "m_soap",    name = "La savonnette",    text = "{v} a glissé sur la savonnette de {k}" },
    { id = "m_busted",  name = "Busted",           text = "{v} s'est fait BUSTED par {k}" },
}
C.Sounds = {
    { id = "k_door",    name = "Porte de cellule", file = "jailbreak/kill_door.wav" },
    { id = "k_whistle", name = "Coup de sifflet",  file = "jailbreak/kill_whistle.wav" },
    { id = "k_gavel",   name = "Marteau de juge",  file = "jailbreak/kill_gavel.wav" },
    { id = "k_keys",    name = "Trousseau",        file = "jailbreak/kill_keys.wav" },
    { id = "k_stamp",   name = "Tampon refusé",    file = "jailbreak/kill_stamp.wav" },
    { id = "k_bell",    name = "Cloche de ring",   file = "jailbreak/kill_ringbell.wav" },
    { id = "k_siren",   name = "Sirène",           file = "jailbreak/kill_siren.wav" },
    { id = "k_cash",    name = "Caisse",           file = "jailbreak/kill_cash.wav" },
}
C.KillSoundGap = 2 -- seconds between two kill sounds for the same listener

-- Tray of the "Tournée générale" -----------------------------------------------------------
C.Food = {
    throwDelay = 0.7,     -- seconds between two throws
    maxProps = 60,        -- flying or lying at the same time on the server
    propLife = 6,         -- seconds a thrown piece stays
    models = {
        "models/props_junk/PopCan01a.mdl", "models/props_junk/garbage_takeoutcarton001a.mdl",
        "models/props_junk/garbage_metalcan001a.mdl", "models/props_junk/garbage_milkcarton002a.mdl",
        "models/props_junk/watermelon01_chunk02a.mdl",
    },
    effects = { "chili", "soda", "chef", "beans" }, -- drawn at random when eating, look only
    effectTime = 12,
}

-- The machine -----------------------------------------------------------------------------------
C.Machine = {
    model = "models/props_interiors/VendingMachineSoda01a.mdl",
    tint = Color(255, 205, 105),
    gold = Color(255, 201, 74),
    name = "CANTINE VIP",
    useDistance = 130,
    fxDistance = 1400,    -- halo, rays and sparks are not drawn farther than this
    humDistance = 420,    -- the hum is silent farther than this
}

-- Official opening (Unix time): the first escape after it is written down for good (Founder rank promised on Discord)
C.OpeningAt = 1798399800 -- 2026-12-27 20:30, Paris

-- Everything sold, by id ---------------------------------------------------------------------
C.Items, C.ById, C.EventById, C.SongById = {}, {}, {}, {}
local function add(it) C.Items[#C.Items + 1] = it C.ById[it.id] = it return it end
for i, e in ipairs(C.Events) do
    e.kind, e.tab, e.shelf, e.icon, e.code = "event", "all", "À offrir", e.id, "A" .. i
    C.EventById[e.id] = e
    add(e)
end
for i, m in ipairs(C.Messages) do
    add({ id = m.id, kind = "msg", tab = "kills", shelf = "Messages de kill", icon = "msg", code = (i > 4 and "C" or "B") .. ((i - 1) % 4 + 1), name = m.name,
        price = C.MessagePrice, say = m.text, meta = "Message de kill", desc = "Remplace la ligne normale quand tu élimines un adversaire. Tout le monde la voit." })
end
for i, s in ipairs(C.Sounds) do
    add({ id = s.id, kind = "snd", tab = "kills", shelf = "Sons de kill", icon = "snd", code = (i > 4 and "E" or "D") .. ((i - 1) % 4 + 1), name = s.name,
        price = C.SoundPrice, file = s.file, listen = true, meta = "Son de kill", desc = "Seuls toi et ta victime l'entendez. Il ne donne pas ta position." })
end
for _, s in ipairs(C.Songs) do C.SongById[s.id] = s end

function JailBreak:CoinsText(n) return string.Comma(n, " ") .. (n == 1 and " coin" or " coins") end

