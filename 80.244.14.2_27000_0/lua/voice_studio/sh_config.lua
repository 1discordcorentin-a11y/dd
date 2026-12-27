-- oink.industries
-- lua source: lua/voice_studio/sh_config.lua
-- Voice Studio (shared): the settings list, starting values per gamemode, the permission and the fade curve.
-- The admin menu builds its rows from these lists, and the server checks every change against them.

VoiceStudio = VoiceStudio or {}
local VS = VoiceStudio

VS.UNITS_PER_METRE = 52.49 -- game units in one metre

VS.NET_VOLUME = "VoiceStudio_Volume" -- server -> player: how loud each other player is for them
VS.NET_ADMIN = "VoiceStudio_Admin"   -- player -> server: "ready", and the menu's requests and changes
VS.NET_DATA = "VoiceStudio_Data"     -- server -> admin: settings and the live check for the menu
VS.NET_MODE = "VoiceStudio_Mode"     -- server -> player: their voice mode (1 whisper, 2 normal, 3 shout)
VS.NET_CHAT = "VoiceStudio_Chat"     -- server -> player: a chat line in their language (cl_lang.lua)
VS.NET_ICONS = "VoiceStudio_Icons"   -- server -> every player: the owner's own icons (the ICON STUDIO tab)
VS.NET_AIR = "VoiceStudio_Air"       -- server -> player: their last radio press's number and if it is on air (1.24.1)
VS.NET_LIVE = "VoiceStudio_Live"     -- server -> every player: who talks to everyone, types, ... right now (1.31.2, SAID AT ONCE in sv_core.lua)

-- How the icons above heads look (cl_hud.lua draws them), in the pickers' order. The owner's own icons (the ICON STUDIO
-- tab, sh_studio.lua) have the ids "c1", "c2", ..., each for talking, typing or both; at most MAX_CUSTOM_ICONS.
VS.TALK_STYLES = { "bubble", "speaker", "mic", "bars", "classic", "megaphone", "wave", "avatar", "pixel" } -- (1.21.1: Headset and Glow ring out)
VS.TYPING_STYLES = { "bubble", "dots", "white", "keyboard", "pencil", "pill", "badge" }
VS.MAX_CUSTOM_ICONS = 24
VS.ICON_KINDS = { talk = true, type = true, both = true }
-- (1.23.0) General -> "Icons players can pick": the admins block icons for players' own picks, at most this many of each
-- kind (talking, typing). The server keeps the lists (sv_core.lua, "blocked") and sends them with the icons.
VS.MAX_BLOCKED = 64

function VS.IsCustomIconId(id)
    return isstring(id) and string.match(id, "^c%d+$") ~= nil and #id <= 6
end

-- Garry's Mod never downloads from a local address (its own rule in every player's game), so such a link can't work
local function LocalAddress(low)
    local a, b = string.match(low, "^https?://(%d+)%.(%d+)%.%d+%.%d+[:/]")
    a, b = tonumber(a), tonumber(b)
    if not a then return false end
    return a == 0 or a == 10 or a == 127 or (a == 169 and b == 254) or (a == 172 and b >= 16 and b <= 31) or (a == 192 and b == 168)
end

-- A custom icon's name and link as they may be kept: a name of 1 - 32 letters, an http(s) link to a picture (a site
-- name or a public address, then a path), at most 300 letters, no spaces. Returns them cleaned, or nil and why not.
function VS.CleanIconFields(name, url, kind)
    name, url = tostring(name or ""), tostring(url or "")
    -- the lengths first: string.Trim on a huge text full of spaces takes minutes (an import could stop the server)
    if #name > 256 then return nil, "a name of at most 32 letters" end
    if #url > 600 then return nil, "a link of at most 300 letters, without spaces" end
    name, url = string.Trim(name), string.Trim(url)
    if name == "" then return nil, "a name" end
    -- (GMod's utf8.len gives false, not nil, for text that isn't UTF-8: a settings.json saved in another encoding)
    local letters = utf8.len(name)
    if not letters or letters > 32 then return nil, "a name of at most 32 letters" end
    local low = string.lower(url)
    if not string.match(low, "^https?://") then return nil, "a link that starts with http:// or https://" end
    -- a site name or an address with a dot (and a port if needed), then the picture's path
    if not string.match(low, "^https?://[%w%-]+%.[%w%-%.]*:?%d*/") then return nil, "a picture link like https://site.com/picture.png" end
    if LocalAddress(low) then return nil, "a public link (Garry's Mod never downloads from local addresses like 192.168.x.x)" end
    if #url > 300 or string.find(url, "[%s%c\"]") then return nil, "a link of at most 300 letters, without spaces" end
    if not VS.ICON_KINDS[kind] then return nil, "talking, typing or both" end
    return name, url, kind
end

VS.MODE_WHISPER, VS.MODE_NORMAL, VS.MODE_SHOUT = 1, 2, 3
VS.ModeNames = { "whisper", "normal", "shout" }
-- How long the display after a switch shows (1.29.0), and how long the key may be down for a press that switches (1.29.1):
-- seconds, cl_hud.lua
VS.MODE_SHOWN, VS.MODE_TAP = 2.5, 0.5

-- Gamemodes that are only a base for others get no profile (the same list as MapVote Studio)
VS.IgnoredGamemodes = { base = true, derived = true, base_phx = true, fretta = true, fretta13 = true }

-- The languages players can see: English (cl_lang.lua), and one file each in lua/voice_studio/lang/ that adds
-- itself with VS.AddLanguage (the end of this file). id = the first 2 letters of gmod_language.
VS.Languages = { { "en", "English" } }

local function LanguageChoices()
    local out = { { "auto", "Automatic" } }
    for _, l in ipairs(VS.Languages) do out[#out + 1] = { l[1], l[2] } end
    return out
end

VS.MAX_MAPS = 200 -- "Ranges per map": at most this many maps in one profile
VS.MIC_TEST_TIME = 20 -- the microphone test in !voice ends by itself after this many seconds
VS.RADIO_CHANNELS = 8 -- "Radio channels": how many there are

--------------------------------------------------------------------------------
-- SETTINGS
-- kind: "bool", "metres" (min, max, steps of 0.5 m), "percent" (min, max, steps of 5), "seconds" (min, max,
-- steps of 5), "key" (a key code, 0 = none), "choice" (choices = { { value, text } }) or (1.31.0) "names" (the radio
-- channels' names in one text, RADIO CHANNEL NAMES below)
-- gamemode = "x": the row is only in that gamemode's profile; notGamemode = "x": in every other profile
--------------------------------------------------------------------------------
VS.GeneralSettings = {
    { key = "enabled", kind = "bool", default = true, label = "Voice Studio on",
      desc = "Off: every gamemode uses its normal voice chat. The profiles are kept." },
    { key = "fixSilent3D", kind = "bool", default = true, label = "Never let 3D voice go silent",
      desc = "When a gamemode uses its own 3D voice (for example TTT with ttt_locational_voice 1, or sv_alltalk 2), a player the listener's game can't see (behind walls, far away) is silent. With this on, that player is heard flat instead. Works in every gamemode, also for dead players and spectators." },
    { key = "autoFix", kind = "bool", default = true, label = "Repair stuck voices by itself",
      desc = "Garry's Mod has a bug of its own: a voice can stay \"on\" in a player's game while no sound comes through, until the game restarts. With this on, a player's game asks the server when a voice looks stuck, repairs it by itself when the server confirms it, and tells the player. A microphone that is still on 2 seconds after the player left the game's window (Alt + Tab) is turned off too; open mic stays on. Off: only !fixvoice and FIX VOICE (in !voice and on the scoreboard) repair it. A repair stops the sounds playing in that game at that moment, once." },
    { key = "tabButton", kind = "choice", default = "bottom", label = "\"Player volumes\" button on the scoreboard",
      choices = { { "bottom", "Under the scoreboard" }, { "top", "Above the scoreboard" }, { "off", "Off" } },
      desc = "While a player holds TAB, a big bright button right next to the scoreboard tells them they can change each player's volume or mute them (!voice). With no room there it goes to the scoreboard's other side or beside it. A scoreboard Voice Studio can't find (one drawn on the HUD): the bottom or top of the screen. They can click it when the scoreboard shows the mouse (TTT, Sandbox); otherwise it says to type !voice. Its amber part is FIX VOICE: it repairs a stuck voice with one click (\"Voice problem?\" below can turn that part off). Each player can hide the button, or only its amber part, in !voice." },
    { key = "fixButton", kind = "bool", default = true, label = "\"Voice problem?\" on the scoreboard button",
      desc = "The amber part of the \"Player volumes\" button above: one click repairs a stuck voice. Off: only the blue part shows. FIX VOICE stays in !voice (PLAYERS tab) and !fixvoice still works. Each player can also hide it in !voice." },
    { key = "iconsDim", kind = "bool", default = true, label = "Icons darker in dark places",
      desc = "The talking and typing icons above heads get darker where that player stands in the dark, so a bright icon doesn't give away someone hiding there. Off: always full brightness. (A flashlight doesn't count as light here.)" },
    -- ((1.27.2) "Icons through windows and fences" is on each gamemode's page now, under ON SCREEN AND IN THE CHAT)
    { key = "talkIcon", kind = "choice", picker = "talk", default = "bubble", label = "Talking icon above heads",
      choices = { { "bubble", "Studio bubble" }, { "speaker", "Speaker only" }, { "mic", "Microphone" }, { "bars", "Sound bars" }, { "classic", "Classic GMod" },
          { "megaphone", "Megaphone" }, { "wave", "Sound wave" }, { "avatar", "Avatar (Steam picture)" }, { "pixel", "Pixel speaker" } },
      desc = "How the icon above a talking player looks, for every player who keeps \"Server's choice\" in !voice; each player can pick another one there, for their own screen, or for everyone with the switch below. The drawn styles move with the voice and show whisper / shout; Classic GMod (the game's own speaker picture, from Half-Life 2) is a still picture. Avatar shows the talking player's Steam picture in a ring. Your own icons: the ICON STUDIO tab." },
    { key = "typingIcon", kind = "choice", picker = "type", default = "bubble", label = "Typing icon above heads",
      choices = { { "bubble", "Studio bubble" }, { "dots", "Dots only" }, { "white", "White chat bubble" }, { "keyboard", "Keyboard" }, { "pencil", "Pencil" },
          { "pill", "Dark pill" }, { "badge", "Round badge" } },
      desc = "How the icon above a player typing in the chat looks, for every player who keeps \"Server's choice\" in !voice; each player can pick another one there, for their own screen, or for everyone with the switch below. Your own icons: the ICON STUDIO tab." },
    { key = "ownIcons", kind = "bool", default = false, label = "Players pick their own icon, for everyone",
      desc = "On: each player picks in !voice the talking and typing icon that everyone sees above their head (any style above, or one of the Icon Studio's icons). Players who keep \"Server's choice\" show the two above. Off: everyone sees the two above, and each player can only change how icons look on their own screen." },
    { key = "modeKey", kind = "key", default = KEY_G or 17, label = "Voice mode key (for everyone)",
      desc = "A short press goes one step: whisper -> normal -> shout -> whisper, round and round, in gamemodes where \"Whisper / normal / shout\" is on. Holding the key changes nothing by itself: roll the mouse wheel meanwhile, one step each (up = louder, down = quieter, round and round too). Each player can choose another key in !voice, or bind any key to the console command voice_studio_mode." },
    { key = "openMic", kind = "bool", default = true, label = "Open mic",
      desc = "Players press a key once and their microphone stays on until they press it again, so they don't have to hold the voice key. The game only sends sound while they really talk. A small MIC ON sign shows while it is on. It starts again by itself after a round, a death or a map change, and in TTT a traitor holding Shift still talks to the team. Works in every gamemode, also where proximity voice is off." },
    { key = "openMicKey", kind = "key", default = KEY_O or 25, label = "Open mic key (for everyone)",
      desc = "Each player can choose another key in !voice, or bind any key to the console command voice_studio_openmic." },
    { key = "radioKey", kind = "key", default = KEY_J or 20, label = "Radio key (for everyone)",
      desc = "Hold it to talk on the radio, in gamemodes where \"Radio channels\" is on. Each player can choose another key in !voice." },
    { key = "spamLimit", kind = "seconds", default = 0, min = 0, max = 300, label = "Mic spam limit (seconds, 0 = off)",
      desc = "A player whose microphone is on without a pause (2 seconds) for longer than this is muted for a while (the next setting): music, noise or an open microphone. Admins who broadcast and the player who has the floor (\"Admin broadcast\" below) don't count. The VOICE LOG tab shows who was muted." },
    { key = "spamMute", kind = "seconds", default = 30, min = 5, max = 300, label = "Muted for (seconds)",
      desc = "How long nobody hears a player after the mic spam limit. They get a chat message, in their language." },
    { key = "broadcast", kind = "bool", default = true, label = "Admin broadcast",
      desc = "Players with the permission voice_studio_broadcast (admins by default) hold the broadcast key and everyone on the server hears them at full volume: far away, dead or alive, in every gamemode, also where the gamemode would block their voice. Everyone sees a banner with their name while they talk. A gag (ULX) and each player's own mute still work. They can also give the floor to one player, who is then heard the same way with the normal voice key: in !voice -> SETTINGS, or !floor <name> and !floor off in the chat." },
    { key = "broadcastKey", kind = "key", default = KEY_N or 24, label = "Broadcast key (for admins)",
      desc = "Hold it to talk to everyone: it starts the voice by itself. It ends when the key comes up, or after 30 seconds without a word. Each admin can choose another key in !voice." },
    { key = "language", kind = "choice", default = "auto", label = "Language for players", choices = LanguageChoices(),
      desc = "What players see: !voice, the TAB button, the whisper / shout display and chat lines. Automatic: each player's own pick (a small box in !voice), else the language of their game. This admin menu stays English." },
    -- (1.23.0) sv_core.lua, ADMIN TIPS
    { key = "adminTips", kind = "bool", default = true, label = "Admin tips",
      desc = "An admin who joins a gamemode where proximity voice is OFF, and nobody has turned it on or off there yet, gets a few chat lines on how to turn it on. In the chat: !voicetips off / !voicetips on." },
    -- (1.29.0) VS.IsChristmas below, sv_core.lua (VS.Refresh), cl_menu.lua (THE CHRISTMAS LOOK), cl_hud.lua (the hat)
    { key = "christmas", kind = "bool", default = true, label = "Christmas look",
      desc = "Snow and lights in the menus, a Santa hat on the talking icon. It comes on 1 December and goes away by itself after 6 January (this server's date). Each player can also turn it off with the snowflake button at the top of !voice and of this menu." }
}

VS.ProfileSettings = {
    { key = "enabled", kind = "bool", default = false, label = "Proximity voice",
      desc = "On: living players only hear living players near them (dead players and spectators: see their settings below). Off: this gamemode's normal voice chat." },
    -- (1.27.0) "Fade starts at": was "Full volume up to", which a 3D voice never is there (the game's own fade)
    { key = "fullRange", kind = "metres", default = 8, min = 1, max = 100, label = "Fade starts at (m)",
      desc = "Nearer than this Voice Studio doesn't make a voice quieter; from here it fades out to \"Silent at\". In 3D the game itself also makes voices quieter with distance (80 % at 8 m, 45 % at 12 m, 34 % at 15 m), and only the quieter of the two counts, never both. The sound preview above shows what players hear." },
    { key = "silentRange", kind = "metres", default = 20, min = 2, max = 150, label = "Silent at (m)",
      desc = "From this distance on you can't hear the player at all: the server blocks the voice. Between the two distances the voice gets quieter smoothly." },
    -- (1.27.0) "Louder 3D voices" (1.26.5) is always on now, so its switch is gone (LOUDER 3D VOICES in sv_core.lua)
    { key = "sound", kind = "choice", default = "3d", label = "3D or flat sound", -- (1.26.4: was "Sound", under the title HOW VOICES SOUND)
      choices = { { "3d", "3D (left / right)" }, { "flat", "Flat (same in both ears)" } },
      desc = "3D: you hear from which side a voice comes, and the game itself makes voices quieter with distance: only the quieter of that and Voice Studio's fade counts. A voice that starts while the talker is out of the listener's view area (PVS, not just off screen) or isn't sent to them (behind a closed door) plays flat, as loud as in 3D, so nobody goes silent. Flat: the same in both ears, with no fade of the game's own, so voices are as loud as the fade says (louder far away than in 3D)." },
    { key = "roundOnly", kind = "bool", default = true, label = "Only during a round",
      desc = "On: before and after a round everyone hears everyone. This needs the gamemode's round info (TTT, and Fretta gamemodes like Prop Hunt). Without it, proximity voice is always on." },
    { key = "traitorTeamGlobal", kind = "bool", default = true, gamemode = "terrortown", label = "Traitor team voice reaches the whole map",
      desc = "A traitor talking to the team (holding Shift) is heard by all traitors, near or far. In TTT2 this is every team's voice (key T). Off: the range counts for it too." },
    { key = "deadTalk", kind = "choice", default = "dead", notGamemode = "terrortown", label = "Dead players and spectators talk to",
      choices = { { "dead", "Only dead players" }, { "game", "Everyone (gamemode rules)" } },
      desc = "Only dead players: living players don't hear dead players and spectators, so nobody can tell the living where others hide. Everyone: the gamemode decides. With sv_alltalk 1-3 that means the whole map, while living players only hear each other near them. With \"Only during a round\" on, the gamemode decides before and after a round." },
    { key = "deadHear", kind = "choice", default = "game", label = "Dead players and spectators hear the living",
      choices = { { "game", "Everywhere (gamemode rules)" }, { "range", "Only near their camera" } },
      desc = "Everywhere: the gamemode decides (in TTT, dead players hear every living player). Only near their camera: the same range and fade as for living players, from where the dead player's camera is: the player or body they watch, or where they fly." },
    { key = "modes", kind = "bool", default = true, label = "Whisper / normal / shout",
      desc = "Players press the voice mode key (G, see General) to whisper or shout: their voice reaches less far or farther (the two settings below). While they whisper or shout, a small sign on their screen says so. It goes back to normal when they respawn." },
    { key = "whisperRange", kind = "percent", default = 35, min = 10, max = 100, label = "Whisper reaches (% of normal)",
      desc = "Both distances times this: a whisper fades out sooner." },
    { key = "shoutRange", kind = "percent", default = 200, min = 100, max = 400, label = "Shout reaches (% of normal)",
      desc = "Both distances times this: a shout reaches farther." },
    { key = "walls", kind = "bool", default = true, label = "Quieter behind walls",
      desc = "A player behind the map's walls or floors is heard quieter than in the open at the same distance. Glass windows, see-through fences and closed doors count as walls too (a door only while it is in the way: past a half-open door they sound as in the open). Props and players don't count. In 3D the game itself also makes a voice behind the map's walls quieter (down to about 39 %; it doesn't see doors): where Voice Studio finds a wall, only the quieter of the two counts. Off: in 3D only the game's own part is left." },
    { key = "wallVolume", kind = "percent", default = 40, min = 0, max = 100, label = "Volume behind a wall (%)",
      desc = "How loud a voice behind a wall or a closed door is, compared with the open. 0 % = walls and closed doors block voices. In 3D the game's own part (down to about 39 %, walls only) counts instead where it is quieter." },
    { key = "waterVolume", kind = "percent", default = 35, min = 0, max = 100, label = "Volume under water (%)",
      desc = "When the talker's or the listener's head is under water, the voice is this loud compared with the air (also on top of a wall). 100 % = no change, 0 % = nobody hears under water. In 3D the game's own fade counts instead where it is quieter." },
    -- (1.28.0) perGamemode: only on each gamemode's own page, never in All gamemodes (it depends on the gamemode's teams)
    { key = "teamVoice", kind = "bool", default = false, notGamemode = "terrortown", perGamemode = true, label = "Teammates hear each other everywhere",
      desc = "Players in the same team (the scoreboard's teams) hear each other at full volume anywhere; the other team only near them. For gamemodes with teams (Prop Hunt, Deathrun, Cops and Runners, ...). Where everyone is in one team, this turns proximity voice off." },
    { key = "radio", kind = "bool", default = false, label = "Radio channels",
      desc = "Players choose one of 8 channels in !voice and hold the radio key (see General): everyone on that channel hears them at full volume anywhere on the map, with a click at the start and the end. Players near them still hear them as normal. No weapon or item is needed. Only living players, and the gamemode's rules still count." },
    { key = "radioLocked", kind = "choice", default = "0", label = "Locked radio channels",
      choices = { { "0", "None" }, { "1", "Channel 8" }, { "2", "Channels 7 and 8" }, { "3", "Channels 6 to 8" }, { "4", "Channels 5 to 8" } },
      desc = "Only players with the permission voice_studio_radio_locked (admins by default, give it to other groups in your admin mod) can talk and listen on these channels. For example a channel for staff, or for higher ranks on a roleplay server." },
    -- (choices: a menu of 1.30.2 still running while the new files are uploaded takes a kind it doesn't know for a list)
    { key = "radioNames", kind = "names", default = "", choices = {}, label = "Channel names",
      desc = "What players see instead of the channel's number, for example Police or Medics: on its button in !voice, and on their screen while someone talks on it. Up to 20 letters. Empty: the number." },
    { key = "npcHear", kind = "bool", default = false, label = "NPCs hear voices",
      desc = "While a player really talks, the game's own NPCs near them hear it as a noise at that spot and react to it. It reaches as far as the voice: a whisper is safer, a shout reaches farther. Workshop nextbots only react if they were made to listen for sounds." },
    { key = "talkIcons", kind = "bool", default = true, label = "Talking icon above heads",
      desc = "A speaker icon above a player you hear talking, when you can see them (through windows too, with \"Icons through windows and fences\" below; never through walls). Shows who is talking near you. An invisible player has none (an admin's cloak, a traitor's cloaking device), so it doesn't give away where they are. Off by default in Prop Hunt and Guess Who, where it would show who is a player. Garry's Mod's own small voice icon is turned off while this is on, so nobody sees two icons, and always in those two gamemodes." },
    { key = "typingIcons", kind = "bool", default = true, label = "Typing icon above heads",
      desc = "A chat bubble with moving dots above a player who is typing in the chat, when you can see them (through windows too, with \"Icons through windows and fences\" below). Never for team chat, so TTT traitors writing to each other stay hidden. An invisible player has none. Off by default in Prop Hunt and Guess Who too." },
    -- (1.27.2) the owner: per gamemode, here with the icons, on by default (1.26.4 - 1.27.1: one switch in General, a value
    -- saved there isn't read any more); next to each player's own switch in !voice (1.23.4)
    { key = "iconsWindows", kind = "bool", default = true, label = "Icons through windows and fences",
      desc = "The talking and typing icons above heads also show through glass windows and see-through fences (cut-out glass like Minecraft's too), where you can see the player behind them. Not through walls, see-through doors or the solid side of one-way glass. Off: in this gamemode an icon only shows with nothing of the map in between. On: each player can still turn it off for their own screen in !voice." },
    { key = "voiceList", kind = "choice", default = "show", label = "Who is talking list",
      choices = { { "show", "Show" }, { "alive", "Hide while alive" }, { "hide", "Hide for everyone" } },
      desc = "The game's list of the names of players talking (top left in TTT, bottom right in most gamemodes). With proximity voice it names someone you can't see, so a player behind a wall gives away who they are. Hide while alive: dead players and spectators still see it. Your own name always stays, so you can see that your microphone works. With \"Only during a round\" on, the list is back before and after a round. Voice HUD addons and gamemodes with their own list are not changed, except TTT2's." },
    { key = "textRange", kind = "metres", default = 0, min = 0, max = 150, label = "Text chat reaches (m, 0 = everyone)",
      desc = "Living players only read the chat of living players this near. 0 = off: the gamemode decides. Team chat (TTT traitors) and the chat of dead players don't change. With \"Only during a round\" on, everyone reads everything before and after a round." }
}

-- Starting values for gamemodes Voice Studio knows. (1.28.0) They are that gamemode's own values from the start; in
-- everything else it is the same as All gamemodes. (Up to 1.27.3: every other gamemode started OFF.)
-- talkIcons = false: an icon above a head would show who is a player there. The game's own small speaker shows it too, so
-- that one stays off there as well (sv_core.lua, VS.ApplyEngineVoiceIcons).
VS.Presets = {
    terrortown = { enabled = true, fullRange = 8, silentRange = 19 },
    prop_hunt = { talkIcons = false, typingIcons = false }, -- they would show which prop is a player
    prop_hunt_x2z = { talkIcons = false, typingIcons = false },
    -- (1.30.2, the owner) its hiders walk among bots that look just like them. A server that had it before takes these two
    -- over once (sv_core.lua, UseSaved).
    guesswho = { talkIcons = false, typingIcons = false },
    -- (1.28.0) Z-City keeps its own voice until an admin switches proximity voice on there: Voice Studio's Z-City mode was
    -- never tried on a real Z-City server. A gamemode made from zcity gets the same (sv_core.lua, VS.Base.FreshZCity).
    zcity = { enabled = false }
}

-- (1.28.0) ALL GAMEMODES: the base every gamemode follows, (1.29.0) a tab of its own in the menu. Its scope is "all" (like
-- "general", never a gamemode's name: sv_core.lua leaves a gamemode of either name out). It has every profile setting
-- except a gamemode's own ones: one gamemode's (gamemode = "x", TTT's traitor team voice) and perGamemode ones (team
-- voice, which depends on the gamemode's teams). The ranges per map stay each gamemode's too.
VS.BASE = "all"

-- The rows of "general", of All gamemodes ("all") or of a gamemode's profile
function VS.SettingsFor(scope)
    if scope == "general" then return VS.GeneralSettings end
    local out = {}
    for _, def in ipairs(VS.ProfileSettings) do
        if scope == VS.BASE then
            if not def.gamemode and not def.perGamemode then out[#out + 1] = def end
        elseif (not def.gamemode or def.gamemode == scope) and def.notGamemode ~= scope then
            out[#out + 1] = def
        end
    end
    return out
end

-- (1.28.0) Is this a setting of All gamemodes, which a gamemode follows unless it has its own value?
function VS.IsBaseKey(key)
    for _, def in ipairs(VS.ProfileSettings) do
        if def.key == key then return not def.gamemode and not def.perGamemode end
    end
    return false
end

-- A checked value for one setting, or nil when the value is not allowed
function VS.CleanValue(def, v)
    if def.kind == "bool" then
        if isbool(v) then return v end
        return nil
    elseif def.kind == "metres" then
        v = tonumber(v)
        if not v or v ~= v then return nil end -- v ~= v: not a number (NaN)
        return math.Clamp(math.Round(v * 2) / 2, def.min, def.max)
    elseif def.kind == "percent" or def.kind == "seconds" then
        v = tonumber(v)
        if not v or v ~= v then return nil end
        return math.Clamp(math.Round(v / 5) * 5, def.min, def.max)
    elseif def.kind == "key" then
        v = tonumber(v)
        if not v or v ~= v then return nil end
        return math.Clamp(math.floor(v), 0, 255)
    elseif def.kind == "choice" then
        for _, c in ipairs(def.choices) do
            if c[1] == v then return v end
        end
        -- an icon style can also be one of the owner's custom icons ("c1", "c2", ...) while it exists
        if def.picker and isstring(v) and VS.CustomIconExists and VS.CustomIconExists(v, def.picker) then return v end
        return nil
    elseif def.kind == "names" then
        return isstring(v) and VS.JoinNames(VS.SplitNames(v)) or nil
    end
    return nil
end

-- One profile setting by its key (nil when there is none)
function VS.ProfileDef(key)
    for _, def in ipairs(VS.ProfileSettings) do
        if def.key == key then return def end
    end
    return nil
end

--------------------------------------------------------------------------------
-- RANGES PER MAP: a profile's "maps" = { { map = "ttt_x", full = 5, silent = 12 }, ... } (metres, sorted by
-- name). On a map in the list, that gamemode uses these two distances instead of the profile's.
--------------------------------------------------------------------------------
-- A map name as the game writes it (lower case; letters, digits, _ - .), or nil
function VS.CleanMapName(name)
    name = tostring(name or "")
    if #name > 128 then return nil end -- (before string.Trim: see CleanIconFields)
    name = string.lower(string.Trim(name))
    if #name == 0 or #name > 64 or not string.match(name, "^[%w_%-%.]+$") then return nil end
    return name
end

-- One map's entry, checked like the profile's two distances; nil when it isn't valid.
-- changed: "full" or "silent", the one an admin just changed (it stays when the two clash).
function VS.CleanMapRange(entry, changed)
    if not istable(entry) then return nil end
    local name = VS.CleanMapName(entry.map)
    local full = VS.CleanValue(VS.ProfileDef("fullRange"), entry.full)
    local silent = VS.CleanValue(VS.ProfileDef("silentRange"), entry.silent)
    if not (name and full and silent) then return nil end
    if silent < full + 1 then
        if changed == "silent" then
            full = math.max(1, silent - 1)
        else
            silent = full + 1
        end
    end
    return { map = name, full = full, silent = silent }
end

function VS.CleanMaps(list)
    local out, seen = {}, {}
    if istable(list) then
        for _, e in ipairs(list) do
            local c = VS.CleanMapRange(e)
            if c and not seen[c.map] and #out < VS.MAX_MAPS then
                seen[c.map] = true
                out[#out + 1] = c
            end
        end
    end
    table.sort(out, function(a, b) return a.map < b.map end)
    return out
end

--------------------------------------------------------------------------------
-- (1.29.0) YOUR OWN QUICK RANGES: the admins' own buttons under "Quick ranges", next to Voice Studio's four. The list
-- (VS.Settings.ranges on the server) = { { name = "Small house", full = 6, silent = 15 }, ... } (metres), in the order they
-- were saved, the same for every gamemode's page and All gamemodes. A name is there once: saved again, it gets the new
-- distances (upper and lower case are the same).
--------------------------------------------------------------------------------
VS.MAX_RANGES = 8
VS.RANGE_LETTERS = 20 -- a name's length at most

-- A name for such a button: one line, no spaces around it, cut to its length; nil when nothing is left
function VS.CleanRangeName(name)
    if not (isstring(name) or isnumber(name)) then return nil end
    name = tostring(name)
    if #name > 400 then return nil end -- (before string.Trim: see CleanIconFields)
    name = string.Trim((string.gsub(name, "%c", " ")))
    local letters = utf8.len(name)
    if not letters then return nil end -- (not UTF-8: a settings.json saved in another encoding)
    if letters > VS.RANGE_LETTERS then name = string.Trim(utf8.sub(name, 1, VS.RANGE_LETTERS)) end
    if name == "" then return nil end
    return name
end

--------------------------------------------------------------------------------
-- (1.31.0) RADIO CHANNEL NAMES ("Channel names", radioNames): one text with the channels' names in their order and a "|"
-- after each, without the empty ones at the end: "Police|Medics||Staff" names the channels 1, 2 and 4; "" = none has one.
-- A name is cleaned like a quick range's (one line, up to 20 letters) and has no "|" in it.
--------------------------------------------------------------------------------
-- The text as a list: a name, or "", for every channel
function VS.SplitNames(text)
    local out = {}
    text = isstring(text) and #text <= 4000 and text or ""
    for name in string.gmatch(text .. "|", "([^|]*)|") do
        if #out >= VS.RADIO_CHANNELS then break end
        out[#out + 1] = VS.CleanRangeName(name) or ""
    end
    for ch = #out + 1, VS.RADIO_CHANNELS do out[ch] = "" end
    return out
end

-- The list as the text
function VS.JoinNames(list)
    local out, last = {}, 0
    for ch = 1, VS.RADIO_CHANNELS do
        out[ch] = VS.CleanRangeName((string.gsub(tostring(list[ch] or ""), "|", "/"))) or ""
        if out[ch] ~= "" then last = ch end
    end
    return table.concat(out, "|", 1, last)
end

-- One own quick range, checked like a gamemode's two distances; nil when it isn't valid
function VS.CleanRange(entry)
    if not istable(entry) then return nil end
    local name = VS.CleanRangeName(entry.name)
    local full = VS.CleanValue(VS.ProfileDef("fullRange"), entry.full)
    local silent = VS.CleanValue(VS.ProfileDef("silentRange"), entry.silent)
    if not (name and full and silent) then return nil end
    return { name = name, full = full, silent = math.max(silent, full + 1) }
end

-- Puts one in the list (checked already): over the one with that name, or at the end. false when the list is full.
function VS.PutRange(list, e)
    for i, o in ipairs(list) do
        if string.lower(o.name) == string.lower(e.name) then
            list[i] = e
            return true
        end
    end
    if #list >= VS.MAX_RANGES then return false end
    list[#list + 1] = e
    return true
end

function VS.CleanRanges(list)
    local out = {}
    if istable(list) then
        for _, e in ipairs(list) do
            local c = VS.CleanRange(e)
            if c then VS.PutRange(out, c) end
        end
    end
    return out
end

-- (1.29.0) THE CHRISTMAS LOOK runs from 1 December to 6 January
function VS.IsChristmas(month, day)
    return month == 12 or (month == 1 and day <= 6)
end

-- Saved values that are still allowed, else the preset, else the default
local function Fill(defs, saved, preset)
    local out = {}
    for _, def in ipairs(defs) do
        local v
        if istable(saved) then v = VS.CleanValue(def, saved[def.key]) end
        if v == nil and preset then v = preset[def.key] end
        if v == nil then v = def.default end
        out[def.key] = v
    end
    return out
end

function VS.CleanGeneral(saved)
    return Fill(VS.GeneralSettings, saved)
end

-- The two distances at least 1 m apart. changedKey: the setting an admin just changed; when they clash, that one stays.
local function KeepApart(p, changedKey)
    if p.silentRange < p.fullRange + 1 then
        if changedKey == "silentRange" then
            p.fullRange = math.max(1, p.silentRange - 1)
        else
            p.silentRange = p.fullRange + 1
        end
    end
    return p
end

-- changedKey: the setting an admin just changed. When the two distances clash, that one stays as set.
-- The ranges per map are kept.
function VS.CleanProfile(gm, saved, changedKey)
    local p = KeepApart(Fill(VS.SettingsFor(gm), saved, VS.Presets[gm]), changedKey)
    p.maps = VS.CleanMaps(istable(saved) and saved.maps or nil)
    return p
end

function VS.DefaultProfile(gm)
    return VS.CleanProfile(gm, nil)
end

-- (1.28.0) All gamemodes' values: saved values that are still allowed, else the default (a preset is a gamemode's own
-- value, never the base's). No ranges per map: they are each gamemode's.
function VS.CleanBase(saved, changedKey)
    return KeepApart(Fill(VS.SettingsFor(VS.BASE), saved), changedKey)
end

-- How loud (0-1) a player is at this distance: full volume up to "full", then a smooth curve down to
-- nothing at "silent". Both in the same unit as dist.
function VS.Fade(dist, full, silent)
    if dist <= full then return 1 end
    if dist >= silent then return 0 end
    local t = (dist - full) / (silent - full)
    return 1 - t * t * (3 - 2 * t)
end

-- (1.26.5) How loud the game itself plays a sound at this distance (game units), 0-1, as its engine.dll works it out
-- (SND_GetGainFromMult, read from the game's files): db is the sound's level. A 3D voice is an 80 dB sound at the talker,
-- so the game makes it quieter with distance on top of the fade (0.81 at 8 m, 0.45 at 12 m); a flat voice is a 60 dB
-- sound 12 units in front of the listener, the same 0.994 at any distance (VS.FLAT_GAIN). The game's snd_ settings in it
-- only change with sv_cheats 1.
function VS.EngineGain(units, db)
    local rel = units * 10 ^ ((60 - (db or 80)) / 20) / 36 * 10 ^ (units / 6000)
    local g = (rel > 0.1) and (1 / rel) or 10
    if g > 0.5 then g = 1 - 0.5 * (0.5 / g) ^ 2.5 end
    if g < 0.01 then
        g = 0.01 * (2 - rel * 0.01)
        if g <= 0 then g = 0.001 end
    end
    return g
end
VS.FLAT_GAIN = VS.EngineGain(12, 60)
VS.EYE_HEIGHT = 64 -- where a standing player's eyes are, above their feet (game units): where the game listens

-- (1.26.5) How loud a 3D voice is at this distance (game units, from where the listener's game hears, its camera, to the
-- talker's feet), compared with a flat one, 0-1: what the game's own 3D sound leaves of it, for a talker in front (one at
-- the side is louder in the near ear). The player's game sets the fade divided by this (since 1.27.0 always), up to
-- 100 % (LOUDER 3D VOICES in sv_core.lua and cl_voice.lua).
function VS.Game3DVolume(units)
    return math.min(1, VS.EngineGain(units) / VS.FLAT_GAIN)
end

-- (1.27.0) How much of a 3D voice the game itself leaves when the map is in the way, 0-1, as its engine.dll works it out
-- (SND_GetGainObscured, read from the game's files): a line from where the game hears (its camera, from) to the talker's
-- feet (to), against the map's walls only (not props, players or doors). When the map cuts it, four more lines to points
-- beside the talker, on two slanted lines facing the listener, half the radius and the whole radius out (the talker's
-- model radius, else 78 for an 80 dB sound): each one cut after the first takes 2.7 dB, so 1, 0.73, 0.54 or 0.39. A line
-- counts as cut before the last 1 % of it. This is Voice Studio's copy of that test: the game's own line passes through
-- the map's props (static props), and a trace here can't, so a prop in the way is looked past from the other end; a line
-- with props at both ends counts as not cut (then nothing is made up for, as before 1.27.0). WALLS in sv_core.lua and
-- cl_voice.lua.
VS.OBSCURED_STEP = 10 ^ (-2.7 / 20)
local GWOut = {}
local GWTrace = { mask = bit.bor(CONTENTS_SOLID or 1, CONTENTS_WINDOW or 2, CONTENTS_MOVEABLE or 16384), output = GWOut,
    filter = function() return false end }
local STUDIO = "**studio**" -- what a trace says it hit on a prop of the map

-- Does the map cut the line from a to b before 99 % of it? And did the first look start inside the map?
local function MapCuts(a, b)
    GWTrace.start, GWTrace.endpos = a, b
    util.TraceLine(GWTrace)
    if not GWOut.Hit then return false, false end
    local solid = GWOut.StartSolid == true
    if GWOut.HitTexture ~= STUDIO then return GWOut.Fraction < 0.99, solid end
    if solid then return false, true end
    -- a prop of the map: look from the other end, a unit above it (b is on the floor)
    local back = b + Vector(0, 0, 1)
    GWTrace.start, GWTrace.endpos = back, a
    util.TraceLine(GWTrace)
    if not GWOut.Hit or GWOut.StartSolid or GWOut.HitTexture == STUDIO then return false, false end
    return GWOut.Fraction > 0.01, false
end

function VS.GameWallGain(from, to, radius)
    local cut, solid = MapCuts(from, to)
    if not (cut or solid) then return 1 end
    local r = (isnumber(radius) and radius > 0) and radius or 78
    local fwd = from - to
    if fwd:LengthSqr() < 1 then return 1 end
    fwd:Normalize()
    local right, up
    if math.abs(fwd.x) < 1e-6 and math.abs(fwd.y) < 1e-6 then
        right, up = Vector(0, -1, 0), Vector(-fwd.z, 0, 0)
    else
        right = fwd:Cross(Vector(0, 0, 1))
        right:Normalize()
        up = right:Cross(fwd)
        up:Normalize()
    end
    local vecl = up + right
    if to.z > from.z + 120 then up.z = -up.z end -- (a talker above: the slanted lines go down and up)
    local vecr = up - right
    vecl:Normalize()
    vecr:Normalize()
    local count = 0
    for i = 1, 4 do
        local p = to + ((i % 2 == 1) and vecl or vecr) * ((i <= 2) and r / 2 or r)
        local c, s = MapCuts(from, p)
        if c and not s then count = count + 1 end
    end
    return VS.OBSCURED_STEP ^ math.max(0, count - 1)
end

--------------------------------------------------------------------------------
-- PERMISSIONS (CAMI privileges)
-- "voice_studio_settings": open !voiceconfig, change the settings, use the live check.
-- "voice_studio_broadcast": admin broadcast (hold the broadcast key and everyone hears you), and (1.30.0) giving one player
-- the floor (!floor).
-- "voice_studio_radio_locked": talk and listen on the locked radio channels.
-- Admin mods that support CAMI (ULX, SAM, sAdmin, ServerGuard, ...) list them with their own permissions, so
-- you give them to groups there (ULX: XGUI -> Groups). Admins and superadmins have them by default.
-- Without a CAMI admin mod: admins, superadmins and the usergroup "owner".
--------------------------------------------------------------------------------
VS.Privilege = "voice_studio_settings"
VS.BroadcastPrivilege = "voice_studio_broadcast"
VS.RadioPrivilege = "voice_studio_radio_locked"

local function RegisterPrivilege()
    if VS._camiRegistered or not (CAMI and CAMI.RegisterPrivilege) then return end
    VS._camiRegistered = true
    CAMI.RegisterPrivilege({
        Name = VS.Privilege,
        MinAccess = "admin",
        Description = "Voice Studio: open !voiceconfig, change the proximity voice settings and use the live check"
    })
    CAMI.RegisterPrivilege({
        Name = VS.BroadcastPrivilege,
        MinAccess = "admin",
        Description = "Voice Studio: admin broadcast - hold the broadcast key and everyone on the server hears you, or give one player the floor (!floor)"
    })
    CAMI.RegisterPrivilege({
        Name = VS.RadioPrivilege,
        MinAccess = "admin",
        Description = "Voice Studio: talk and listen on the locked radio channels"
    })
end
RegisterPrivilege()
-- An admin mod may load CAMI after this file
hook.Add("Initialize", "VoiceStudio_RegisterCAMIPrivilege", RegisterPrivilege)

local function HasPrivilege(ply, privilege)
    if not IsValid(ply) then return false end
    if CAMI and CAMI.PlayerHasAccess then
        -- (1.23.0) With a callback. ULib's own CAMI (20150902.1: on a server with ULX and no newer CAMI) hands it
        -- straight to ULX, which calls it (cami_ulib.lua: callback(not not result)): without one that errored, so every
        -- XGUI grant and revoke of these permissions was ignored and the fallback below decided. CAMI 20190102 and newer
        -- take one too (and then return nothing); ULX and SAM answer at once. An admin mod that answers later leaves it
        -- nil: the fallback, as before.
        local answer
        local ok = pcall(CAMI.PlayerHasAccess, ply, privilege, function(has) answer = has end)
        if ok and answer ~= nil then return answer == true end
    end
    if ply:IsAdmin() then return true end
    local ug = string.lower(ply:GetUserGroup() or "user")
    return ug == "owner" or ug == "superadmin" or ug == "admin"
end

function VS.CanEdit(ply)
    return HasPrivilege(ply, VS.Privilege)
end

function VS.CanBroadcast(ply)
    return HasPrivilege(ply, VS.BroadcastPrivilege)
end

function VS.CanRadioLocked(ply)
    return HasPrivilege(ply, VS.RadioPrivilege)
end

--------------------------------------------------------------------------------
-- (1.31.0) ULX COMMANDS (the owner's pick): in ULX's own menu under "Voice Studio", in the chat and in a console.
--   ulx voicemute <players> <minutes>   !voicemute     nobody hears them for that long (TIMED MUTE in sv_core.lua)
--   ulx unvoicemute <players>           !unvoicemute   takes it back
--   ulx fixvoice <players>              repairs a stuck voice in their games (!fixvoice is Voice Studio's own word)
-- Each has its own permission in ULX (its name), admins by default, so a group can get one without Voice Studio's menu, and
-- ULX's rules count: who may target whom, a group's limits. ULX answers in the chat, and hides the typed line.
-- ULX wants them made on both sides. What they do is in sv_core.lua (VS.Ulx.Mute, VS.Ulx.Fix, found when a command runs, so
-- a newer copy of that file counts at once). Without ULX the same words work in the chat (MUTING BY A COMMAND there).
-- ULX is there before this file ("ulib_init" comes first); Initialize is for a server where it isn't.
--------------------------------------------------------------------------------
VS.MUTE_MAX, VS.MUTE_USUAL = 1440, 15 -- minutes: a day at most, and how long when nobody says it

VS.Ulx = VS.Ulx or {}

local function UlxRun(name)
    return function(ply, targets, minutes)
        if VS.Ulx[name] then return VS.Ulx[name](ply, targets, minutes) end
        ULib.tsayError(ply, "Voice Studio is being updated right now: this works after the next map change.", true)
    end
end

local function UlxCommands()
    local cmds = ULib.cmds
    local mute = ulx.command("Voice Studio", "ulx voicemute", UlxRun("Mute"), { "!voicemute", "/voicemute" }, true)
    mute:addParam({ type = cmds.PlayersArg })
    -- (no cmds.allowTimeString: ULX's menu calls such a number "Ban Length")
    mute:addParam({ type = cmds.NumArg, min = 1, max = VS.MUTE_MAX, default = VS.MUTE_USUAL, hint = "minutes", cmds.optional, cmds.round })
    mute:defaultAccess(ULib.ACCESS_ADMIN)
    mute:help("Nobody hears their voice for this many minutes, also when they leave and come back or the map changes.")
    mute:setOpposite("ulx unvoicemute", { nil, nil, 0 }, { "!unvoicemute", "/unvoicemute" }, true)
    local fix = ulx.command("Voice Studio", "ulx fixvoice", UlxRun("Fix"))
    fix:addParam({ type = cmds.PlayersArg })
    fix:defaultAccess(ULib.ACCESS_ADMIN)
    fix:help("Repairs a stuck voice in their games, without a restart. If somebody can't be heard, pick everyone: the fault can be in the others' games.")
end

-- Once. An error in here (a ULX that works another way) must not stop this file: then only these commands are missing.
function VS.Ulx.Register()
    if VS.Ulx.done or not (istable(ulx) and isfunction(ulx.command) and istable(ULib) and istable(ULib.cmds)) then return end
    VS.Ulx.done = true
    local ok, err = pcall(UlxCommands)
    if not ok then ErrorNoHalt("[Voice Studio] ULX didn't take Voice Studio's commands: " .. tostring(err) .. "\n") end
end
VS.Ulx.Register()
hook.Add("Initialize", "VoiceStudio_ULX", VS.Ulx.Register)

--------------------------------------------------------------------------------
-- LANGUAGES FOR PLAYERS: English is in cl_lang.lua; every other language is a file in lua/voice_studio/lang/
-- named after its id (de.lua, ru.lua ...), loaded here on both sides (the server needs the list for General ->
-- "Language for players"). A file calls VoiceStudio.AddLanguage(id, name, phrases). A phrase missing in a
-- language shows in English.
--------------------------------------------------------------------------------
VS.Phrases = VS.Phrases or {}

function VS.AddLanguage(id, name, phrases)
    VS.Phrases[id] = phrases
    for _, l in ipairs(VS.Languages) do
        if l[1] == id then return end
    end
    VS.Languages[#VS.Languages + 1] = { id, name }
    for _, def in ipairs(VS.GeneralSettings) do
        if def.key == "language" then def.choices[#def.choices + 1] = { id, name } end
    end
end

for _, f in ipairs((file.Find("voice_studio/lang/*.lua", "LUA"))) do
    if SERVER then AddCSLuaFile("voice_studio/lang/" .. f) end
    include("voice_studio/lang/" .. f)
end

--------------------------------------------------------------------------------
-- HELP: voice_studio_help or voice_studio help, like ulx help. The same list in a player's console (cl_menu.lua)
-- and in the server console or rcon (sv_core.lua; there voice_studio alone shows it too, as the menu is only in game).
--------------------------------------------------------------------------------
function VS.HelpLines()
    return {
        "[Voice Studio] " .. tostring(VS.Version or "") .. " - every command (voice_studio_help or voice_studio help)",
        "  Chat (with ! or /):",
        "    !voice                      your own volume for each player, mute, microphone test, your settings",
        "    !fixvoice                   repair a stuck voice without a restart (also !voicefix)",
        "    !voiceconfig                the admin menu (also !voicestudio)",
        "    !fixvoice all|<name>        repair everyone's voice, or only in that player's game (admins)",
        "    !voicemute <name> <minutes>   nobody hears that player for so long (admins); !unvoicemute <name> takes it back",
        "    !floor <name>|off           one player is heard by everyone, until !floor off (admins); alone: who has the floor",
        "    !voicetips on|off           the admin tips in the chat on or off (admins)",
        "  Console, every player:",
        "    voice_studio_players        open !voice",
        "    voice_studio_fix            repair a stuck voice",
        "    voice_studio_openmic        open mic on / off",
        "    voice_studio_mode <next|whisper|normal|shout>   whisper / normal / shout, where that is on",
        "    voice_studio_debug          what your game does with each voice",
        "    voice_studio_reset          every player's voice back to 100 %",
        "    on this PC: voice_studio_language <en|pl|...>, voice_studio_iconsize <0-200>, voice_studio_own_icon <0|1>,",
        "      voice_studio_icon_windows <0|1>, voice_studio_textsize <80-150>, voice_studio_menusounds <0|1>,",
        "      voice_studio_mode_sign <0|1> (the whisper / shout sign), voice_studio_christmas <0|1> (the Christmas look),",
        "      voice_studio_talk_icon <style|c1...>, voice_studio_typing_icon <style|c1...> (empty = the server's)",
        "  Console, admins (and the server console or rcon):",
        "    voice_studio                the admin menu (in game)",
        "    voice_studio_check          who hears whom right now, and why not",
        "    voice_studio_floor <name>|off   the same as !floor",
        "    voice_studio_mute <name> <minutes>|off   the same as !voicemute and !unvoicemute",
        "    with ULX: ulx voicemute, ulx unvoicemute, ulx fixvoice (in its menu under Voice Studio), each with a permission of its own",
        "    voice_studio_on <gamemode|all|general>    proximity voice on (general = Voice Studio itself)",
        "    voice_studio_off <gamemode|all|general>   proximity voice off",
        "    voice_studio_range <gamemode|all> <full m> <silent m>   the two distances, e.g. voice_studio_range terrortown 8 19",
        "    voice_studio_set <gamemode|general|all> <setting> <value>   any setting; alone: every setting; all: what is on where",
        "    voice_studio_follow <gamemode|all> [setting]   the same as All gamemodes again (without a setting: in everything)",
        "    (all = All gamemodes, and every gamemode gets the same in that setting; a gamemode = only there, its own value)"
    }
end

