-- oink.industries
-- lua source: lua/voice_studio/cl_lang.lua
-- Voice Studio (client): what players see (!voice, the TAB button, the whisper / shout display, chat lines) in
-- their own language. The admin menu (!voiceconfig) and the console output stay English.
--
-- The language: !voiceconfig -> General -> "Language for players". With "Automatic", each player's own pick (the
-- small box at the top of !voice, or the console: voice_studio_language pl), or else the language of their game
-- (gmod_language). A phrase missing in a language shows in English.
-- English is here; the other languages are files in lua/voice_studio/lang/ (pl, de, es, fr, pt, ru, tr).
-- Adding a language: copy one of them to a new file named after its id (the first 2 letters of gmod_language),
-- change the id and name in its first line and translate the texts (keep every %s and %d, and %% where a text
-- with them has a percent sign). sh_config.lua loads every file in that folder.

-- (1.22.0) New files uploaded during a map: this file runs again, but sh_studio.lua (new in 1.22.0) never ran, so the
-- new cl_hud.lua and cl_players.lua don't run either. Then, like them, the old copy stays whole until the next map.
-- (On a normal start the loader runs sh_studio.lua before this file.)
if not (VoiceStudio and VoiceStudio.Studio and VoiceStudio.Studio.FromCustom) then return end

local VS = VoiceStudio

VS.Phrases = VS.Phrases or {}
VS.Phrases.en = {
    -- !voice
    voice_title = "VOICE  (!voice)",
    voice_sub = "Your own volume for each player. Saved on your PC.",
    close = "CLOSE",
    all_100 = "ALL TO 100 %",
    all_100_tip = "Every player back to 100 % (mutes stay as they are)",
    mute_all = "MUTE ALL",
    unmute_all = "UNMUTE ALL",
    mute_all_tip = "Silences every player, also those who join later, until you press it again or the map changes. Your own mutes stay as they are.",
    mute_all_on = "ALL PLAYERS MUTED  -  !voice to undo",
    search = "Search players...",
    page_players = "PLAYERS",
    page_settings = "SETTINGS",
    sec_voice = "MY VOICE",
    sec_screen = "ON MY SCREEN",
    sec_help = "GOOD TO KNOW",
    sec_radio = "RADIO",
    sec_admin = "FOR ADMINS", -- (1.30.0)
    menu_sounds_tip = "Sounds of this menu ON / OFF (this PC only)",
    xmas_tip = "Christmas look (snow, lights, hat) ON / OFF (this PC only)", -- (1.29.0)
    sec_hear = "WHAT I HEAR",
    flat_title = "Same in both ears",
    flat_hint = "No left and right. For one-ear headphones. Far voices are often louder.",
    quiet_tip = "Still too quiet at 100 %? The game allows no more for one player. Ask them to raise their microphone, or raise Receive Volume in Options -> Voice (for all voices).",
    quiet_flat = "Far voices are often louder with \"Same in both ears\" in SETTINGS.",
    voice_low = "Your game plays all voices at only %d %%. Raise Receive Volume in Options -> Voice.",
    voice_off = "Voice is turned off in your game, so you hear nobody. Turn on \"Enable voice in this game\" in Options -> Voice.",
    note = "100 % is the most the game allows. Proximity voice (the distance) works on top of your volume. The scoreboard's own volume control (TTT: right-click a player's speaker icon, Sandbox: mouse wheel on it) changes the same volume.\nCan't hear someone? Check that they aren't MUTED and not at 0 %, or press ALL TO 100 %. In the console, voice_studio_debug shows more.",
    tab_on = "Show the \"Player volumes\" button while TAB (the scoreboard) is held",
    tab_off = "The \"Player volumes\" button on the scoreboard is turned off on this server",
    key_title = "Whisper / normal / shout key",
    key_hint = "Click the key, then press the one you want. Right-click: the server's key.",
    key_off = "Voice modes are off in this gamemode.",
    mode_sign_on = "Keep a small sign on my screen while I whisper or shout", -- (1.29.0)
    mode_sign_hint = "A press of the key goes one step: whisper, normal, shout, and round again. Or hold it and roll the mouse wheel.",
    key_server = "%s  (server)",
    key_none = "none",
    mute = "MUTE",
    muted = "MUTED",
    muted_by_you = "muted by you",
    talking = "● talking",
    your_volume = "your volume: %d %%",
    no_match = "No player with that name.",
    no_players = "No other players on the server.",
    lang_auto = "Auto",
    lang_tip = "The language of this menu, the TAB button and the voice mode display. Auto: the language of your game.",
    text_smaller = "Smaller text (this PC only)",
    text_bigger = "Bigger text (this PC only)",
    bc_key_title = "Broadcast key (admins): talk to everyone",
    bc_key_hint = "Hold it and talk: everyone on the server hears you. Right-click: the server's key.",
    -- 1.30.0: GIVE THE FLOOR (sv_core.lua): its row, the title of the banner and the small sign while someone has it
    floor_row = "Give the floor: one player talks to everyone",
    floor_hint = "Everyone hears them, even when dead, until you pick Nobody. They use their voice key.",
    floor_nobody = "Nobody",
    floor_title = "AN ADMIN GAVE THE FLOOR",
    floor_you = "You have the floor: everyone hears you  -  !floor off",
    floor_sign = "%s has the floor  -  !floor off",
    icon_size_title = "Icons above heads: size (0 % = none)",
    icon_own = "Also above my own head (third person)",
    icon_windows = "Also through windows and fences", -- (1.23.4)
    icon_size_off = "Talking and typing icons are off in this gamemode.",
    -- 1.20.0: how the icons above heads look (StyleRow), and the "Voice problem?" switch (FixRow)
    icon_talk_title = "Talking icon above heads",
    icon_type_title = "Typing icon above heads",
    icon_style_hint = "How it looks on your screen. Everyone picks their own.",
    style_server = "Server's choice",
    style_bubble = "Bubble",
    style_speaker = "Speaker",
    style_mic = "Microphone",
    style_bars = "Sound bars",
    style_classic = "Classic GMod",
    style_dots = "Dots",
    style_white = "White bubble",
    -- 1.20.1: more styles
    style_megaphone = "Megaphone",
    style_wave = "Sound wave",
    style_avatar = "Avatar",
    style_pixel = "Pixel speaker",
    style_keyboard = "Keyboard",
    style_pencil = "Pencil",
    style_pill = "Dark pill",
    style_badge = "Round badge",
    -- 1.21.0: while the server lets players pick their icon for everyone
    icon_my_talk_title = "Your talking icon (everyone sees it)",
    icon_my_type_title = "Your typing icon (everyone sees it)",
    icon_my_hint = "This server lets players pick: everyone sees yours above your head.",
    fixpill_on = "Also show \"Voice problem?\" on that button",
    fixpill_off = "\"Voice problem?\" is hidden on this server. FIX VOICE is on the PLAYERS tab.",
    mic_title = "Microphone test (nobody hears you)",
    mic_hint = "Click, then hold your voice key and talk.",
    mic_start = "START TEST",
    mic_stop = "STOP",
    mic_tip = "For 20 seconds nobody else hears you, and your keys go to the game, so your voice key works here.",
    mic_press = "Now hold your voice key (%s) and talk.",
    mic_nokey = "You have no voice key: set one in the game's keyboard options.",
    mic_lines = "Sound lines others would see above you: %d of 3",
    -- 1.22.0: out of the icon's own number of lines (mic_lines stays for an older !voice after an upload during a map)
    mic_lines_of = "Sound lines others would see above you: %d of %d",
    mic_quiet = "Nothing is heard: check your microphone in the game's settings.",
    mic_low = "You are very quiet: raise your microphone in Options -> Voice.",
    openmic_title = "Open mic key",
    openmic_hint = "Press it once and your microphone stays on. Press it again to turn it off.",
    openmic_on = "MIC ON  -  %s to turn off",
    openmic_fail = "Open mic didn't start. Allow the microphone for this server, and check that voice is on in Options -> Voice.",
    radio_title = "Radio channel",
    radio_hint = "Your channel hears you anywhere while you hold the radio key.",
    radio_off = "OFF",
    radio_count = "Players on this channel: %d",
    radio_locked = "A locked channel: only some player groups can use it.",
    radio_key_title = "Radio key",
    radio_key_hint = "Hold it and talk. Click the key to change it. Right-click: the server's key.",
    radio_air = "ON AIR  -  channel %d",
    radio_in = "RADIO  -  channel %d",
    -- 1.31.0: a channel with a name (the admins' "Channel names")
    radio_air_name = "ON AIR  -  %s",
    radio_in_name = "RADIO  -  %s",
    radio_nr = "Channel %d",
    -- the button while TAB is held
    pill_main = "Player volumes & mute",
    pill_click = "Click here or type !voice",
    pill_type = "Type !voice in the chat",
    pill_short = "Player volumes",
    pill_short_click = "Click or type !voice",
    pill_short_type = "Type !voice",
    tip_ttt = "or right-click a player's speaker icon",
    tip_base = "or use the mouse wheel on a player's speaker icon",
    -- the voice mode display
    mode_whisper = "WHISPER",
    mode_normal = "NORMAL",
    mode_shout = "SHOUT",
    heard_up_to = "Heard up to about %d m   -   key: %s",
    mode_metres = "%d m", -- (1.29.0)
    mode_no_round = "No round: heard at any distance",
    mode_how = "Hold %s + mouse wheel: louder / quieter",
    -- the admin broadcast banner
    bc_title = "ADMIN BROADCAST",
    bc_talking = "%s is talking to everyone",
    bc_talking_many = "%s are talking to everyone",
    bc_you = "Everyone on the server hears you",
    -- chat
    no_permission = "You need the permission %s to open this menu.",
    spam_muted = "Your microphone was on without a pause for %s s, so nobody hears you for %s s.",
    muted_admin = "An admin muted your voice for %s minutes. Nobody hears you until then.",
    muted_still = "An admin muted your voice. Nobody hears you for %s more minutes.",
    mute_over = "Your voice mute is over. Players can hear you again.",
    -- 1.30.0: !floor (floor_got also answers the one who has it, floor_given also "who has it?")
    floor_got = "You have the floor: everyone on the server hears you when you talk with your normal voice key. !floor off gives it back.",
    floor_lost = "You don't have the floor any more.",
    floor_given = "%s has the floor: everyone hears them. !floor off ends it.",
    floor_over = "%s doesn't have the floor any more.",
    floor_none = "Nobody has the floor. Give it to a player: !floor <name>",
    floor_many = "More than one player has that in their name: %s",
    floor_muted = "%s is muted by an admin. Take the mute back first (!voiceconfig, VOICE LOG).",
    floor_stopped = "%s can't have the floor: another addon (%s) blocks their voice, for example with !gag. Take that back first.",
    floor_off = "Admin broadcast is off on this server, so nobody can get the floor.",
    floor_no = "You need the permission %s to give the floor.",
    -- 1.31.0: !voicemute, !unvoicemute and !fixvoice <name>, for admins
    mute_given = "%s is muted for %s min: nobody hears them. !unvoicemute <name> ends it sooner.",
    mute_taken = "%s isn't muted any more.",
    mute_none = "%s isn't muted by Voice Studio.",
    mute_how = "!voicemute <name> <minutes> mutes a player's voice. !unvoicemute <name> takes it back.",
    mute_no = "You need the permission %s to mute players.",
    -- a stuck voice
    fix_btn = "FIX VOICE",
    fix_ok = "Now say something", -- (1.29.4: said "REPAIRED" before anything was checked)
    fix_tip = "Voice stuck, or you can't hear someone?\nThis repairs voice in your game, with no restart.\nYou can also type !fixvoice.",
    fix_title = "Problems with voice or microphone?",
    fix_sub = "Nobody hears you, or you can't hear someone? Try this before restarting the game.",
    pill_fix = "Voice problem?",
    pill_fix_click = "Click to repair",
    pill_fix_type = "Type !fixvoice",
    fix_done = "Voice repaired. Press your voice key once. Still not working? Type !fixvoice.",
    fix_dead = "You are dead or a spectator, so living players can't hear you during a round.",
    fix_auto = "A stuck voice was repaired. Press your voice key once. Still not working? Type !fixvoice.",
    fix_away = "Your microphone was still on after you left the game's window, so it was turned off. Press your voice key to talk.", -- (1.31.1) after Alt + Tab
    check_title = "Voice repaired",
    check_name = "Voice check", -- (1.29.4: the box's title until the voice is known to work)
    check_talk = "Hold your voice key and say something.",
    check_mic = "Your microphone works",
    check_server = "The server gets your voice",
    check_ok = "Your voice works. Still can't hear someone? Ask them to press %s too.",
    check_nostart = "Your microphone doesn't start. Restart the game. Still nothing? Tell an admin.",
    check_nosound = "No sound comes from your microphone. Check it in Steam and Windows, then restart the game.",
    check_noserver = "Your microphone works, but the server gets nothing. Restart the game. Still nothing? Tell an admin.",
    fix_hint = "Can't hear %s? Type !fixvoice",
    fix_nomic = "Your microphone doesn't start. Type !fixvoice. If that doesn't help, restart the game.",
    fix_permission = "Garry's Mod may not use your microphone here. Restart the game, press your voice key and allow it.",
    fix_blocked = "Your voice is blocked by another addon (%s). Ask an admin.",
    fix_zcity = "Z-City's rules stop others from hearing you right now (for example while you are knocked out or out of breath).", -- (1.23.3)
    fix_all_done = "Everyone's voice was repaired.",
    fix_one_done = "%s's voice was repaired.", -- (1.31.0)
    -- 1.23.0: the admin tips (General -> "Admin tips", sv_core.lua ADMIN TIPS), only for admins; !voicetips on / off
    tips_gm_off = "Proximity voice is OFF in %s.",
    tips_turn_on = "Turn it on: !voiceconfig (or voice_studio in the console). Hide these tips: !voicetips off",
    tips_rival = "Right now %s decides voice here.",
    tips_now_on = "Admin tips are on.",
    tips_now_off = "Admin tips are off. !voicetips on brings them back.",
    tips_admins_only = "Only admins can change this."
}

local cvLang = CreateClientConVar("voice_studio_language", "", true, false, "Voice Studio: your language (en, pl ...). Empty = the language of your game.")
local cacheId, cacheAt = "en", -10

-- The language this player sees (checked once a second)
function VS.LangID()
    if RealTime() - cacheAt < 1 then return cacheId end
    cacheAt = RealTime()
    local want = GetGlobalString("VoiceStudio_Lang", "auto")
    if want == "" or want == "auto" then
        want = cvLang:GetString()
        if want == "" then
            local gl = GetConVar("gmod_language")
            want = gl and gl:GetString() or "en"
        end
    end
    want = string.lower(string.sub(tostring(want or ""), 1, 2))
    cacheId = VS.Phrases[want] and want or "en"
    return cacheId
end

-- The player's own pick ("" = the language of their game); it counts while the server's setting is "Automatic"
function VS.GetOwnLanguage()
    return cvLang:GetString()
end

function VS.SetOwnLanguage(id)
    cvLang:SetString(tostring(id or ""))
    cacheAt = -10
end

-- A phrase in the player's language; values fill its %s / %d
function VS.L(key, ...)
    local t = VS.Phrases[VS.LangID()]
    local s = (t and t[key]) or VS.Phrases.en[key] or key
    if select("#", ...) > 0 then
        local ok, out = pcall(string.format, s, ...)
        if ok then return out end
    end
    return s
end

-- Chat lines from the server: a phrase key and two values
net.Receive(VS.NET_CHAT, function()
    local key, a, b = net.ReadString(), net.ReadString(), net.ReadString()
    chat.AddText(Color(56, 189, 248), "[Voice Studio] ", Color(235, 240, 250), VS.L(key, a, b))
    if VS.VoiceCheckReason then VS.VoiceCheckReason(key, a, b) end
end)

