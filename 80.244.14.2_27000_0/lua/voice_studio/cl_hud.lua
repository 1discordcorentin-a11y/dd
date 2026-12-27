-- oink.industries
-- lua source: lua/voice_studio/cl_hud.lua
-- Voice Studio (client): the voice mode (whisper / normal / shout) - its key, the console command and the
-- small display - the talking icons above the heads of players you hear, the who is talking list, the admin
-- broadcast (its key and the banner everyone sees), open mic and the radio.
-- The server decides, and watches the radio key too. (1.31.1) Your own voice mode changes on your screen at once; the server's
-- answer can still correct it.
-- Sizes grow with the screen and the text size (VS.UI.S, cl_menu.lua).

-- (1.22.0) New files uploaded during a map: this file runs again, but sh_studio.lua (new in 1.22.0) never ran, and this
-- copy needs it. Then the old copy stays whole until the next map. (On a normal start the loader runs sh_studio.lua
-- before this file.)
if not (VoiceStudio and VoiceStudio.Studio and VoiceStudio.Studio.FromCustom) then return end

local VS = VoiceStudio
-- (1.24.1, the fifth review) An upload during a map can run this file again before the new sh_config.lua (cl_ comes
-- before sh_): without this name the radio's net.Receive stopped the file there, and its lower half stayed the old
-- copy's until the next map.
VS.NET_AIR = VS.NET_AIR or "VoiceStudio_Air"
VS.NET_LIVE = VS.NET_LIVE or "VoiceStudio_Live" -- (1.31.2: the same)
-- (1.29.0, its review) The same for how long the voice mode's display shows: without it HUDPaint failed in every frame
-- until sh_config.lua came, and with it the gamemode's own HUD. (1.31.1) And for how long a short press of its key may be.
VS.MODE_SHOWN = VS.MODE_SHOWN or 2.5
VS.MODE_TAP = VS.MODE_TAP or 0.5

local MODE_LABELS = { "mode_whisper", "mode_normal", "mode_shout" } -- phrases in cl_lang.lua
local MODE_COLORS = { Color(140, 170, 210), Color(56, 189, 248), Color(245, 158, 11) }

-- (1.31.1; the owner: "choosing between them seems to be laggy and less responsive") YOUR OWN SWITCH SHOWS AT ONCE. Before,
-- the screen changed only when the server's answer was back. Now this game switches by itself (PickMode below) and asks the
-- server for that mode, with a number. The server decides, and names the last number it got: an answer from before your
-- newest pick is passed over (after two quick steps the display jumped back for a moment), the one about it counts, also
-- when it is a no. No answer in 3 seconds: what the server said last.
-- num: the number of your newest pick; want: the mode it asks for; open: not answered yet; sent: RealTime() of the last
-- message; server: the mode the server said last; own: this game sees its own keys (VoiceStudio_ModeHold below). Kept in
-- VoiceStudio: this file can run again during a map (an upload), and the server's number goes on. (1.29.0, its review) Then
-- the mode the server still has counts, or the small sign would be missing while they whisper.
VS.ModePick = VS.ModePick or { num = 0, sent = -100 }
local Pick = VS.ModePick
Pick.open = false
Pick.server = Pick.server or (IsValid(LocalPlayer()) and math.Clamp(LocalPlayer():GetNWInt("VoiceStudio_Mode", VS.MODE_NORMAL), VS.MODE_WHISPER, VS.MODE_SHOUT)) or VS.MODE_NORMAL
local MyMode = Pick.server
local ModeChangedAt = -100 -- RealTime() of the last switch (or pick) this screen showed
local MeTalking = VS.MicOn == true -- (1.31.2: kept in VS.MicOn, this file can run again in the middle of a talk)
-- (1.31.1) This talk of yours and the game's window (AFTER ALT + TAB, below). front: RealTime() when the window was last in front in
-- it; key: when a voice key of yours was last down then; lost: it still was when you left the window, so the talk should be over;
-- keep: you left with the voice on and no voice key down, so it is meant to be on. seen: the window was in front since this file
-- runs (a game that never says so is left alone); on: seconds the voice has been on for no reason; told: the chat line was said.
local Away = { front = nil, key = nil, lost = false, seen = false, keep = false, on = 0, told = false }

local function ShowMode(m)
    MyMode, ModeChangedAt = m, RealTime()
end

net.Receive(VS.NET_MODE, function()
    local m, num = net.ReadUInt(2), tonumber(net.ReadUInt(32)) or 0 -- (an older server sends no number: 0)
    Pick.server = (m >= VS.MODE_WHISPER and m <= VS.MODE_SHOUT) and m or VS.MODE_NORMAL
    if num == Pick.num then Pick.open = false end
    if not Pick.open and Pick.server ~= MyMode then ShowMode(Pick.server) end
end)

-- Player:IsSpeaking() doesn't work for yourself, these do. (1.23.5) The start is VS.MeTalkingStart, looked up at each
-- call: Z-City's talk-start hook can end the game's call before this one, so its wrapper runs it too (cl_voice.lua,
-- Z-CITY'S TALK START). (1.31.2) VS.MicOff: RealTime() when your last talk ended whose start came here too. nil: none yet, as
-- with an addon whose own hook always keeps the start from this one; then nothing goes by it.
function VS.MeTalkingStart(ply)
    if ply ~= LocalPlayer() then return end
    MeTalking, VS.MicOn = true, true
    Away.front, Away.key, Away.lost = nil, nil, false -- (1.31.1: a new talk)
end
hook.Add("PlayerStartVoice", "VoiceStudio_MeTalking", function(ply) VS.MeTalkingStart(ply) end)
hook.Add("PlayerEndVoice", "VoiceStudio_MeTalking", function(ply)
    if ply ~= LocalPlayer() then return end
    if MeTalking then VS.MicOff = RealTime() end
    MeTalking, VS.MicOn = false, false
end)

function VS.MeTalking()
    return MeTalking
end

-- How loud your own voice is now (0-1), smoothed like the sound lines: for the microphone test in !voice. (1.24.1)
-- MyPeak: the loudest it was since STUCK VOICE last looked (once a second; speech has pauses).
local MyLoud, MyPeak = 0, 0
hook.Add("Think", "VoiceStudio_MyLoud", function()
    if not MeTalking and MyLoud == 0 then return end -- quiet: nothing to do, not even a look at the player
    local me = LocalPlayer()
    local want = (MeTalking and IsValid(me)) and math.Clamp(me:VoiceVolume() * 3, 0, 1) or 0
    if want == 0 and MyLoud == 0 then return end
    MyLoud = Lerp(math.min(1, RealFrameTime() * ((want > MyLoud) and 20 or 6)), MyLoud, want)
    if MyLoud < 0.002 then MyLoud = 0 end
    if MyLoud > MyPeak then MyPeak = MyLoud end
end)

function VS.MyLoud()
    return MyLoud
end

--------------------------------------------------------------------------------
-- (1.31.2) SAID AT ONCE (sv_core.lua, VS.SayNow): who talks to everyone, who is on air, each player's radio channel and voice
-- mode, who types, who has the floor, whether the range is off between two rounds and the who is talking list, as the server's
-- last message said it. The networked values say the same, but a change can come up to about 10 seconds late in them:
-- "everyone hears you" stayed on the screen after the key was up, typing dots after the chat was closed. So once a message
-- about something came, that counts; the networked value only before (it began before you joined, or the server still has an
-- older copy, an upload on its way).
-- VS.Live: [what][player] = the value; .floor, .free, .list: a value of the whole server. VS.Cast: your own broadcast key. num: the
-- number of your newest press; word: the server's answer about that press (true: everyone hears you, false: a no, nil: not
-- here yet); sent: RealTime() when the server was last told. Kept in VoiceStudio: this file can run again during a map (an
-- upload), and nothing of it is said twice.
--------------------------------------------------------------------------------
VS.Live = VS.Live or {}
for _, what in ipairs({ "cast", "air", "radio", "mode", "type" }) do VS.Live[what] = VS.Live[what] or setmetatable({}, { __mode = "k" }) end
VS.Cast = VS.Cast or { num = 0, sent = 0 }
local Live, Cast = VS.Live, VS.Cast

net.Receive(VS.NET_LIVE, function()
    local what, who, value = net.ReadString(), net.ReadUInt(8), net.ReadUInt(32)
    if what == "floor" or what == "free" or what == "list" then
        Live[what] = value
    elseif what == "press" then
        if math.floor(value / 2) == Cast.num then Cast.word = value % 2 == 1 end
    elseif Live[what] then
        local ply = Entity(who)
        if IsValid(ply) then Live[what][ply] = value end
    end
end)

-- Does this player talk to everyone ("cast"), do they type ("type")?
local function Says(what, ply)
    local v = Live[what][ply]
    if v == nil then return ply:GetNWBool((what == "cast") and "VoiceStudio_Broadcasting" or "VoiceStudio_Typing", false) == true end
    return v == 1
end

--------------------------------------------------------------------------------
-- THE KEYS: your own (set in !voice, saved on this PC; 0 = the server's from !voiceconfig -> General).
-- The server watches them, so it gets them when you join and when you change them. (1.31.1) The voice mode's and the broadcast's
-- only for a game that doesn't see its own keys (Pick.own): "key" says which it is.
--------------------------------------------------------------------------------
local function SendKey(action, key)
    net.Start(VS.NET_ADMIN)
    net.WriteString(action)
    net.WriteUInt(key, 8)
    if action == "key" then net.WriteBool(Pick.own == true) end
    net.SendToServer()
end

function VS.GetModeKey()
    return math.floor(cookie.GetNumber("voice_studio_mode_key", 0))
end

function VS.SetModeKey(key)
    key = math.Clamp(math.floor(tonumber(key) or 0), 0, 255)
    cookie.Set("voice_studio_mode_key", tostring(key))
    SendKey("key", key)
end

-- The key that works for you now
function VS.ActiveModeKey()
    local key = VS.GetModeKey()
    if key == 0 then key = GetGlobalInt("VoiceStudio_ModeKey", 0) end
    return key
end

-- Admins: hold it and everyone hears you (ADMIN BROADCAST below)
function VS.GetBroadcastKey()
    return math.floor(cookie.GetNumber("voice_studio_broadcast_key", 0))
end

function VS.SetBroadcastKey(key)
    key = math.Clamp(math.floor(tonumber(key) or 0), 0, 255)
    cookie.Set("voice_studio_broadcast_key", tostring(key))
    SendKey("bkey", key)
end

function VS.ActiveBroadcastKey()
    local key = VS.GetBroadcastKey()
    if key == 0 then key = GetGlobalInt("VoiceStudio_BroadcastKey", 0) end
    return key
end

-- Open mic (OPEN MIC below): only your own game needs this key
function VS.GetOpenMicKey()
    return math.floor(cookie.GetNumber("voice_studio_openmic_key", 0))
end

function VS.SetOpenMicKey(key)
    cookie.Set("voice_studio_openmic_key", tostring(math.Clamp(math.floor(tonumber(key) or 0), 0, 255)))
end

function VS.ActiveOpenMicKey()
    local key = VS.GetOpenMicKey()
    if key == 0 then key = GetGlobalInt("VoiceStudio_OpenMicKey", 0) end
    return key
end

-- Radio (RADIO below): your key, and your channel (0 = off)
function VS.GetRadioKey()
    return math.floor(cookie.GetNumber("voice_studio_radio_key", 0))
end

function VS.SetRadioKey(key)
    key = math.Clamp(math.floor(tonumber(key) or 0), 0, 255)
    cookie.Set("voice_studio_radio_key", tostring(key))
    SendKey("rkey", key)
end

function VS.ActiveRadioKey()
    local key = VS.GetRadioKey()
    if key == 0 then key = GetGlobalInt("VoiceStudio_RadioKey", 0) end
    return key
end

function VS.GetRadioChannel()
    return math.Clamp(math.floor(cookie.GetNumber("voice_studio_radio_channel", 0)), 0, VS.RADIO_CHANNELS)
end

function VS.SetRadioChannel(ch)
    ch = math.Clamp(math.floor(tonumber(ch) or 0), 0, VS.RADIO_CHANNELS)
    local was = VS.GetRadioChannel()
    cookie.Set("voice_studio_radio_channel", tostring(ch))
    SendKey("radio", ch)
    -- (1.24.1) another channel ends a radio talk that runs, here as on the server (RADIO below)
    if ch ~= was and isfunction(VS.EndRadioTalk) then VS.EndRadioTalk() end
end

-- "Locked radio channels": the last channels, only for players with the permission
function VS.RadioChannelLocked(ch)
    return ch > VS.RADIO_CHANNELS - GetGlobalInt("VoiceStudio_RadioLocked", 0)
end

function VS.RadioChannelOpen(ch)
    if not VS.RadioChannelLocked(ch) then return true end
    local me = LocalPlayer()
    return IsValid(me) and me:GetNWBool("VoiceStudio_RadioAccess", false)
end

-- (1.31.0) The channel's name ("Channel names" in !voiceconfig), nil when it only has its number
function VS.RadioName(ch)
    local name = GetGlobalString("VoiceStudio_RadioName" .. ch, "")
    return name ~= "" and name or nil
end

-- "Same in both ears" in !voice: the server plays every voice flat for you
function VS.GetFlat()
    return cookie.GetNumber("voice_studio_flat", 0) ~= 0
end

function VS.SetFlat(on)
    cookie.Set("voice_studio_flat", on and "1" or "0")
    net.Start(VS.NET_ADMIN)
    net.WriteString("flat")
    net.WriteBool(on)
    net.SendToServer()
end

function VS.KeyName(code)
    code = tonumber(code) or 0
    if code <= 0 then return VS.L("key_none") end
    local name = input.GetKeyName(code)
    return name and string.upper(name) or ("#" .. code)
end

local function SendKeys()
    VS.SetModeKey(VS.GetModeKey())
    VS.SetBroadcastKey(VS.GetBroadcastKey())
    VS.SetRadioKey(VS.GetRadioKey())
    VS.SetRadioChannel(VS.GetRadioChannel())
    VS.SetFlat(VS.GetFlat())
end
hook.Add("InitPostEntity", "VoiceStudio_SendModeKey", SendKeys)
if IsValid(LocalPlayer()) then SendKeys() end -- the file was reloaded while playing

-- (1.24.1, the reviews) Is this player in the game, as the server asks (sv_core.lua IsLiving): in TTT a terrorist (TTT makes a
-- spectator without killing him), elsewhere no spectator and no observer mode
local function Living(me)
    if not me:Alive() then return false end
    if isfunction(me.IsTerror) and engine.ActiveGamemode() == "terrortown" then return me:IsTerror() end
    return me:GetObserverMode() == OBS_MODE_NONE and me:Team() ~= TEAM_SPECTATOR
end

--------------------------------------------------------------------------------
-- WHISPER / NORMAL / SHOUT: a short press of the key goes one step on, and with the key held each step of the mouse wheel goes
-- one step (up: louder, down: quieter), both round and round: whisper, normal, shout, whisper. The game doesn't change
-- weapons then. The console command voice_studio_mode does it too.
-- (1.31.1; the owner: "I want to be able to loop ... when I am at whisper, don't lock me there and make me able to move to
-- normal with my scroll") Every step counts from the mode that is on. From 1.29.0 to 1.31.0 the wheel started at normal in
-- each hold and stopped at whisper and shout, and a press more than 2.5 seconds after the last one went back to normal: rules
-- nobody could see on the screen.
-- (1.29.1; the owner: "when I start to hold a button ... it is not changing while I hold the button but it is changing until I
-- will press it instead") Holding the key switches nothing by itself: a press counts when the key comes up, at most
-- VS.MODE_TAP seconds after it went down, and only if nothing was picked meanwhile. While it is held THE MODE DISPLAY below
-- shows what is on.
-- down: the key is held; at: CurTime() when it went down (nil: this press picks nothing more); seen: RealTime() when it was
-- last held.
--------------------------------------------------------------------------------
local Hold = { down = false, at = nil, seen = -100 }
do
    local function SendPick()
        timer.Remove("VoiceStudio_ModeSend")
        Pick.sent = RealTime()
        net.Start(VS.NET_ADMIN)
        net.WriteString("mode")
        net.WriteUInt(Pick.want, 2)
        net.WriteUInt(Pick.num, 32)
        net.WriteBool(Pick.own == true) -- (again: during an upload the server's new file may have missed it in "key")
        net.SendToServer()
    end

    -- A mode this player picked: on their screen at once, and the server is asked. (Not shown yet where the server would say no:
    -- dead, a spectator.) A wheel can turn faster than the server takes messages: the first pick goes out at once, then the
    -- newest one every 0.1 seconds.
    local function PickMode(m)
        local me = LocalPlayer()
        if not GetGlobalBool("VoiceStudio_Modes", false) or not IsValid(me) then return end
        Hold.at = nil -- (the key coming up after this switches nothing more)
        Pick.num, Pick.want, Pick.open = Pick.num + 1, m, true
        if Living(me) then ShowMode(m) end
        if RealTime() - Pick.sent >= 0.1 then
            SendPick()
        elseif not timer.Exists("VoiceStudio_ModeSend") then
            timer.Create("VoiceStudio_ModeSend", 0.1, 1, SendPick)
        end
        timer.Create("VoiceStudio_ModeAnswer", 3, 1, function()
            Pick.open = false
            if Pick.server ~= MyMode then ShowMode(Pick.server) end
        end)
    end

    local function StepMode(by) PickMode((MyMode - 1 + by) % 3 + 1) end

    -- Any key can do it too: bind h "voice_studio_mode next"
    local MODE_ARGS = { whisper = VS.MODE_WHISPER, normal = VS.MODE_NORMAL, shout = VS.MODE_SHOUT, next = 0 }
    concommand.Add("voice_studio_mode", function(_, _, args)
        local m = MODE_ARGS[string.lower(args[1] or "next")]
        if not m then
            print("[Voice Studio] voice_studio_mode whisper | normal | shout | next")
        elseif m == 0 then
            StepMode(1)
        else
            PickMode(m)
        end
    end, function(cmd)
        return { cmd .. " next", cmd .. " whisper", cmd .. " normal", cmd .. " shout" }
    end)

    hook.Add("PlayerButtonDown", "VoiceStudio_ModeHold", function(ply, button)
        if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
        -- This game sees its own keys (in singleplayer the game never runs this hook here): from now on it switches, and says
        -- when the broadcast key is down (ADMIN BROADCAST below). The server doesn't do it a second time.
        if not Pick.own then
            Pick.own = true
            SendKey("key", VS.GetModeKey())
        end
        local key = VS.ActiveModeKey()
        if key == 0 or button ~= key then return end
        if button == MOUSE_WHEEL_UP or button == MOUSE_WHEEL_DOWN then
            StepMode(1) -- (the wheel itself as the key can't be held)
        else
            Hold.down, Hold.at = true, CurTime()
        end
    end)

    hook.Add("PlayerButtonUp", "VoiceStudio_ModeHold", function(ply, button)
        if not IsFirstTimePredicted() or ply ~= LocalPlayer() or button ~= VS.ActiveModeKey() then return end
        local at = Hold.at
        Hold.at = nil
        if at and CurTime() - at <= VS.MODE_TAP then StepMode(1) end
    end)

    hook.Add("PlayerBindPress", "VoiceStudio_ModeWheel", function(ply, bind, pressed, code)
        local by = (code == MOUSE_WHEEL_UP and 1) or (code == MOUSE_WHEEL_DOWN and -1) or nil
        if not by or not pressed or not GetGlobalBool("VoiceStudio_Modes", false) then return end
        local key, me = VS.ActiveModeKey(), LocalPlayer()
        if key == 0 or not input.IsButtonDown(key) or not IsValid(me) or not Living(me) then return end
        StepMode(by)
        return true
    end)
end

--------------------------------------------------------------------------------
-- THE MODE DISPLAY: for VS.MODE_SHOWN (2.5) seconds after a switch, and (1.29.1) while the key is held: the three modes, how
-- far you are heard, the key. Only where voice modes are on.
-- (1.29.0; the owner: "right now I need kind of remember somehow what I picked") While you whisper or shout, a small sign
-- stays there after it: WHISPER or SHOUT in its colour and how far you are heard, brighter while you talk, its dot growing
-- with your voice. No sign: normal. Each player can turn it off in !voice (voice_studio_mode_sign 0): then the display
-- comes back while they talk whispering or shouting, as before 1.29.0.
--------------------------------------------------------------------------------
VS.CvarModeSign = VS.CvarModeSign or CreateClientConVar("voice_studio_mode_sign", "1", true, false,
    "Voice Studio: 1 = a small sign on the screen while you whisper or shout, 0 = not", 0, 1)

-- "Only during a round" and none runs now: the range is off, whatever you picked. Then no distance is said and no ring
-- drawn (sv_core.lua's SendVolumes tells it). Not "everyone hears you": a gamemode may let only the own team hear.
function VS.NoRound()
    if Live.free ~= nil then return Live.free == 1 end
    return GetGlobalBool("VoiceStudio_NoRound", false)
end

-- How far this player is heard in the mode now (metres)
local function ModeMetres()
    local scale = 1
    if MyMode == VS.MODE_WHISPER then scale = GetGlobalFloat("VoiceStudio_Whisper", 1) end
    if MyMode == VS.MODE_SHOUT then scale = GetGlobalFloat("VoiceStudio_Shout", 1) end
    return math.Round(GetGlobalFloat("VoiceStudio_Silent", 0) * scale)
end

local SIGN_BG, SIGN_TEXT = Color(16, 19, 26, 230), Color(214, 222, 236)
local SignLit = 0 -- 0 quiet - 1 talking, smoothed
-- part: how much of it shows, 0 - 1 (the sign comes in while the display above it goes)
local function ModeSign(part)
    local S, TextW = VS.UI.S, VS.UI.TextW
    SignLit = math.Approach(SignLit, MeTalking and 1 or 0, RealFrameTime() * 5)
    local col = MODE_COLORS[MyMode]
    local name, far = VS.L(MODE_LABELS[MyMode]), VS.NoRound() and VS.L("mode_no_round") or VS.L("mode_metres", ModeMetres())
    if VS.HaveFloor() then far = VS.L("bc_you") end -- (1.30.0) no distance counts then
    local nameW = TextW("VS_Lbl", name)
    local w, h = S(30) + nameW + S(12) + TextW("VS_Lbl", far) + S(16), VS.UI.H("VS_Lbl") + S(10)
    local x, y = math.floor((ScrW() - w) / 2), ScrH() - S(120) - h
    surface.SetAlphaMultiplier(part * (0.86 + 0.14 * SignLit))
    draw.RoundedBox(math.floor(h / 2), x, y, w, h, SIGN_BG)
    local d = S(9) + math.floor(S(7) * (MeTalking and MyLoud or 0))
    draw.RoundedBox(math.floor(d / 2), x + S(17) - math.floor(d / 2), y + math.floor((h - d) / 2), d, d, col)
    draw.SimpleText(name, "VS_Lbl", x + S(30), y + h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(far, "VS_Lbl", x + S(30) + nameW + S(12), y + h / 2, SIGN_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "VoiceStudio_ModeDisplay", function()
    if not GetGlobalBool("VoiceStudio_Modes", false) or not VS.UI then return end
    local now = RealTime()
    -- (1.29.1) still held? Asked here: a release is missed while a window has the keyboard. Not for the dead: the server
    -- switches only living players.
    if Hold.down then
        local me, held = LocalPlayer(), VS.ActiveModeKey()
        Hold.down = held ~= 0 and input.IsButtonDown(held) and IsValid(me) and Living(me)
        if Hold.down then Hold.seen = now end
    end
    -- how much of the display shows, 0 - 1: all of it until its last half second (after a hold it stays 0.3 s longer)
    local part = math.Clamp(math.max(ModeChangedAt + VS.MODE_SHOWN - now, Hold.seen + 0.8 - now) / 0.5, 0, 1)
    local sign = MyMode ~= VS.MODE_NORMAL and VS.CvarModeSign:GetBool()
    if sign and part < 1 then ModeSign(1 - part) end
    local keep = MeTalking and MyMode ~= VS.MODE_NORMAL and not sign
    if part <= 0 and not keep then return end
    local S, H = VS.UI.S, VS.UI.H

    local key = VS.ActiveModeKey()
    local info = VS.NoRound() and VS.L("mode_no_round") or VS.L("heard_up_to", ModeMetres(), VS.KeyName(key))
    if VS.HaveFloor() then info = VS.L("bc_you") end -- (1.30.0)
    local how = key ~= 0 and VS.L("mode_how", VS.KeyName(key)) or nil -- (1.29.0) the mouse wheel

    local segW, segH, gap, pad = S(100), S(30), S(4), S(8)
    local w = math.max(segW * 3 + gap * 2 + pad * 2, VS.UI.TextW("VS_Bdg", info) + S(24), how and (VS.UI.TextW("VS_Bdg", how) + S(24)) or 0)
    segW = math.floor((w - pad * 2 - gap * 2) / 3)
    local h = pad + segH + S(6) + H("VS_Bdg") + (how and (S(2) + H("VS_Bdg")) or 0) + S(8)
    local x, y = math.floor((ScrW() - w) / 2), ScrH() - h - S(120)
    surface.SetAlphaMultiplier(keep and 1 or part)
    draw.RoundedBox(S(8), x, y, w, h, Color(16, 19, 26, 230))
    for i = 1, 3 do
        local sx = x + pad + (i - 1) * (segW + gap)
        local on = i == MyMode
        draw.RoundedBox(S(6), sx, y + pad, segW, segH, on and MODE_COLORS[i] or Color(40, 47, 60))
        draw.SimpleText(VS.L(MODE_LABELS[i]), "VS_Bdg", sx + segW / 2, y + pad + segH / 2, on and Color(10, 14, 20) or Color(172, 184, 204), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText(info, "VS_Bdg", x + w / 2, y + pad + segH + S(6) + H("VS_Bdg") / 2, SIGN_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if how then
        draw.SimpleText(how, "VS_Bdg", x + w / 2, y + pad + segH + S(8) + H("VS_Bdg") * 1.5, Color(172, 184, 204), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    surface.SetAlphaMultiplier(1)
end)

--------------------------------------------------------------------------------
-- ICONS ABOVE HEADS: speech bubbles with a small tail pointing at the head. A speaker with sound lines above a
-- player you hear talking ("Talking icon above heads"), three moving dots above a player typing in the chat
-- ("Typing icon above heads"). Only when you can see them, up to 60 m: a trace from your view to just above their
-- head must not hit a wall of the map, so never through walls. (1.23.4) A glass window or a see-through fence or grate
-- doesn't hide them (SeeThrough and SeenPastGlass below), unless the player turned that off in !voice
-- (voice_studio_icon_windows) or the server ("Icons through windows and fences": VS.IconWindowsOn; 1.26.4 in General,
-- (1.27.2) on each gamemode's page).
-- Also above your own head in third person. Each player sets their size in !voice (voice_studio_iconsize, 0 - 200 %,
-- 0 = none) and whether they see their own (voice_studio_own_icon). With "Icons darker in dark places" (General)
-- they get darker where that player stands in the dark.
--------------------------------------------------------------------------------
local IconResult = {}
local IconTrace = { mask = MASK_SOLID_BRUSHONLY, output = IconResult }
-- (1.23.4) Glass and see-through fences: the map gives them CONTENTS_WINDOW or CONTENTS_GRATE instead of SOLID, and
-- IconTrace stops at them. Those contents belong to the whole brush, so SeeThrough looks at the side the line met: one
-- that isn't drawn, a fence or grate (its $surfaceprop is of the grate kind), a translucent side of a fence brush
-- (HL2's chain-link fence texture is $surfaceprop metal) or clear glass (translucent, $surfaceprop glass). Not a
-- see-through door, roof or curtain, nor the solid side of one-way glass or of a fence's frame. A trace that starts
-- inside something (StartSolid) has no side: no. Then SeenPastGlass decides. It runs only where IconTrace hid the icon,
-- so it can't hide one. (1.27.1) Also cut-out glass: a glass side whose material is alpha-tested (see-through holes in
-- a picture, like the Minecraft glass block on ttt_mc_skyislands, ttt_mc_jondome and ttt_mc_mineshaft) has no
-- SURF_TRANS, because the map's compiler gives that only to translucent materials.
local SEE = { contents = bit.bor(CONTENTS_WINDOW or 2, CONTENTS_GRATE or 8), fence = CONTENTS_GRATE or 8,
    nodraw = SURF_NODRAW or 128, trans = SURF_TRANS or 16, glass = MAT_GLASS or 89, grate = MAT_GRATE or 71,
    alphatest = 256 } -- (1.27.1) MATERIAL_VAR_ALPHATEST in a material's $flags (the 9th flag name in materialsystem.dll)
-- (1.27.1) Is this material alpha-tested? Looked up once per name (the map's own materials are loaded already).
local AlphaTested = {}
local function CutOut(name)
    if not isstring(name) or name == "" or string.sub(name, 1, 2) == "**" then return false end
    local v = AlphaTested[name]
    if v == nil then
        local ok, flags = pcall(function()
            local m = Material(name)
            if not m or m:IsError() then return 0 end
            return m:GetInt("$flags")
        end)
        v = ok and isnumber(flags) and bit.band(flags, SEE.alphatest) ~= 0 or false
        AlphaTested[name] = v
    end
    return v
end
local function SeeThrough(r)
    local c = r.Contents or 0
    if r.StartSolid or bit.band(c, SEE.contents) == 0 then return false end
    local side, mat = r.SurfaceFlags or 0, r.MatType
    if bit.band(side, SEE.nodraw) ~= 0 or mat == SEE.grate then return true end
    if mat == SEE.glass and bit.band(side, SEE.trans) == 0 then return CutOut(r.HitTexture) end -- (1.27.1)
    return bit.band(side, SEE.trans) ~= 0 and (mat == SEE.glass or bit.band(c, SEE.fence) ~= 0)
end
-- (1.23.4) Past that glass or fence the icon shows only when nothing else of the map hides it. PastGlass, with only the
-- map's solid parts, looks for a wall behind it. BackTrace looks from the head back to the eye: the first thing it meets
-- must be that same pane or fence, its far side at most LAYER units behind the near side IconTrace met (a Minecraft
-- glass block is 40 thick, more when seen at an angle). Anything else there is another layer of glass or fence, or a
-- door or frame the game draws see-through, which PastGlass can't see: without CONTENTS_WINDOW in the mask the game's
-- trace skips such brush entities whole. Then the icon stays hidden, as before 1.23.4. So does a head point inside
-- something (StartSolid). Two layers closer together than LAYER count as one.
-- (1.27.2) The owner: behind Minecraft glass the icons showed only from some places ("I had to fly around"). Seen at an
-- angle the line runs farther through a pane than the pane is thick: through a 40 thick glass block more than LAYER from
-- about 51 degrees on. So a far side more than LAYER along the line also counts when it faces the other way, parallel to
-- the side IconTrace met (that pane's other side, not a door or frame across it), at most LAYER deep behind the near side
-- straight through the pane, and at most LAYER * 4 along the line (not a long way through glass seen nearly edge on).
-- (the review of 1.27.2) That far side must be see-through too (SeeThrough: glass or a fence), not a shutter or another
-- solid thing the game draws see-through, close behind a pane and parallel to it.
local PastGlass = { mask = bit.bor(CONTENTS_SOLID or 1, CONTENTS_MOVEABLE or 16384), output = IconResult }
local BackResult = {}
local BackTrace = { mask = MASK_SOLID_BRUSHONLY, output = BackResult }
local LAYER = 64
local function SeenPastGlass(eye, point, first, dist)
    -- (1.27.2) the near side's direction, kept before PastGlass writes over IconResult
    local n = IconResult.HitNormal
    local nx, ny, nz
    if n then nx, ny, nz = n.x, n.y, n.z end
    PastGlass.start, PastGlass.endpos = eye, point
    util.TraceLine(PastGlass)
    if IconResult.Hit then return false end
    BackTrace.start, BackTrace.endpos = point, eye
    util.TraceLine(BackTrace)
    if BackResult.StartSolid then return false end
    local depth = (1 - (BackResult.Fraction or 1) - first) * dist
    if depth <= LAYER then return true end
    local far = BackResult.HitNormal
    if not (nx and far) or depth > LAYER * 4 or dist <= 0 then return false end
    if nx * far.x + ny * far.y + nz * far.z > -0.95 then return false end
    if not SeeThrough(BackResult) then return false end
    local across = math.abs((point.x - eye.x) * nx + (point.y - eye.y) * ny + (point.z - eye.z) * nz) / dist
    return depth * across <= LAYER
end
local ICON_MAX = 60 * VS.UNITS_PER_METRE
local ICON_BODY = 72 -- a standing player's height in game units
local ICON_BIG = 0.25 -- about here the bubble stops growing: a player this tall, as a part of the screen's height
local ICON_SMALL = 0.1 -- very far away it nears this part of its full size, so it can still be seen
local ABOVE_HEAD = Vector(0, 0, 18)

VS.CvarIconSize = VS.CvarIconSize or CreateClientConVar("voice_studio_iconsize", "200", true, false,
    "Voice Studio: size of the icons above heads, in % (0-200, 0 = none)", 0, 200)
-- The default was 100 up to 1.9.1. A saved 100 is that old default: it moves to the new one, once.
if cookie.GetNumber("voice_studio_iconsize_200", 0) == 0 then
    cookie.Set("voice_studio_iconsize_200", "1")
    if VS.CvarIconSize:GetInt() == 100 then VS.CvarIconSize:SetInt(200) end
end
VS.CvarOwnIcon = VS.CvarOwnIcon or CreateClientConVar("voice_studio_own_icon", "1", true, false,
    "Voice Studio: 1 = your own icon above your head in third person, 0 = not", 0, 1)
-- (1.23.4) the icons also through glass windows and see-through fences (SeeThrough above); 0 = as before 1.23.4
VS.CvarIconWindows = VS.CvarIconWindows or CreateClientConVar("voice_studio_icon_windows", "1", true, false,
    "Voice Studio: 1 = icons above heads also show through windows and see-through fences, 0 = not", 0, 1)
-- (1.26.4) Through windows only while the server allows it ("Icons through windows and fences": 1.26.4 in General,
-- (1.27.2) the running gamemode's own; on before the server's first word, as before 1.26.4) and this player didn't turn it
-- off in !voice. Other addons that draw Voice Studio's icons (Ghost World) can ask this too.
function VS.IconWindowsOn()
    return GetGlobalBool("VoiceStudio_IconsWindows", true) and VS.CvarIconWindows:GetBool()
end

-- The speaker inside the talking bubble is drawn with shapes, so it stays sharp at any size. Each shape: its
-- corners as parts of the bubble's height from the speaker's middle, a reused table for surface.DrawPoly, and
-- which sound line it is (0 = the speaker itself, 1 - 3 = the lines in front of it).
local SPEAKER = {}
local function AddShape(points, wave, list)
    -- surface.DrawPoly only draws corners that go clockwise on the screen (y goes down): turn others round
    local sum = 0
    for i = 1, #points do
        local a, b = points[i], points[i % #points + 1]
        sum = sum + a[1] * b[2] - b[1] * a[2]
    end
    if sum < 0 then
        local r = {}
        for i = #points, 1, -1 do r[#r + 1] = points[i] end
        points = r
    end
    local buf = {}
    for i = 1, #points do buf[i] = { x = 0, y = 0 } end
    list = list or SPEAKER
    list[#list + 1] = { unit = points, buf = buf, wave = wave or 0 }
end
AddShape({ { -0.36, -0.10 }, { -0.20, -0.10 }, { -0.20, 0.10 }, { -0.36, 0.10 } }) -- the box
AddShape({ { -0.20, -0.10 }, { -0.04, -0.25 }, { -0.04, 0.25 }, { -0.20, 0.10 } }) -- the cone
-- three sound lines in front of the cone, each made of small pieces of a ring
for wave, r in ipairs({ { 0.09, 0.145 }, { 0.20, 0.255 }, { 0.31, 0.365 } }) do
    local steps, from, to = 6, math.rad(-48), math.rad(48)
    for i = 0, steps - 1 do
        local a, b = from + (to - from) * i / steps, from + (to - from) * (i + 1) / steps
        AddShape({
            { -0.04 + math.cos(a) * r[1], math.sin(a) * r[1] },
            { -0.04 + math.cos(a) * r[2], math.sin(a) * r[2] },
            { -0.04 + math.cos(b) * r[2], math.sin(b) * r[2] },
            { -0.04 + math.cos(b) * r[1], math.sin(b) * r[1] }
        }, wave)
    end
end

-- How loud the voice must be (0-1) for each sound line: it fades in from there and is fully there 0.12 later.
-- No sound (an open microphone in a quiet room): no lines, only the speaker.
local LINE_FROM = { 0.06, 0.28, 0.52 }

-- How many sound lines a voice this loud shows (0 - 3), for the microphone test in !voice
function VS.SoundLines(loud)
    local n = 0
    for i, from in ipairs(LINE_FROM) do
        if loud >= from + 0.06 then n = i end
    end
    return n
end

-- Whisper / normal / shout (each player's mode, a networked int): the talking bubble's size and its edge,
-- quiet and loud. Whispering: smaller and pale; shouting: bigger and orange.
local MODE_SIZE = { 0.8, 1, 1.25 }
local MODE_EDGE = {
    { { 92, 108, 132 }, { 150, 170, 200 } },
    { { 36, 120, 160 }, { 56, 189, 248 } },
    { { 170, 100, 10 }, { 245, 158, 11 } }
}

-- THE BUBBLE: a rounded box with a small tail pointing down at the head. Its colors are made darker with
-- "light" (0.15 - 1, Icons darker in dark places) instead of see-through, so nothing shows through the box.
local BUBBLE_W, BUBBLE_H, TAIL_W, TAIL_H = 1.3, 0.85, 0.3, 0.22 -- parts of the icon's size
local DARK = Color(16, 19, 26)
local Edge, Fill = Color(0, 0, 0), Color(0, 0, 0) -- reused colors
local TailPoints = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function Tail(cx, top, w, tipY, col)
    TailPoints[1].x, TailPoints[1].y = cx - w / 2, top
    TailPoints[2].x, TailPoints[2].y = cx + w / 2, top
    TailPoints[3].x, TailPoints[3].y = cx, tipY
    surface.SetDrawColor(col.r, col.g, col.b, 255)
    draw.NoTexture()
    surface.DrawPoly(TailPoints)
end

-- How high a whole bubble is (box and tail) for an icon of this size
function VS.TalkIconHeight(size)
    return math.floor(size * BUBBLE_H) + math.floor(size * TAIL_H)
end

-- Draws the bubble with the tail's tip at cx, tipY and returns the middle of its box. r, g, b: the edge color.
local function Bubble(cx, tipY, size, r, g, b, light)
    local w, h = math.floor(size * BUBBLE_W), math.floor(size * BUBBLE_H)
    local tw, th = math.floor(size * TAIL_W), math.floor(size * TAIL_H)
    local e = math.max(2, math.floor(size / 14))
    local x, y = math.floor(cx - w / 2), math.floor(tipY - th - h)
    local radius = math.floor(h * 0.32)
    Edge.r, Edge.g, Edge.b, Edge.a = r * light, g * light, b * light, 255
    Fill.r, Fill.g, Fill.b, Fill.a = DARK.r, DARK.g, DARK.b, 255
    draw.RoundedBox(radius, x, y, w, h, Edge)
    Tail(cx, y + h - e, tw + e * 2.4, tipY, Edge)
    draw.RoundedBox(math.max(0, radius - e), x + e, y + e, w - e * 2, h - e * 2, Fill)
    -- the inner tail also covers the box's edge above it, so box and tail are one shape
    Tail(cx, y + h - e - 1, tw, tipY - e * 1.4, Fill)
    return y + h / 2
end

-- How big the icon is in pixels. Its full size: 44 on a 1080p screen at 100 % (88 at the default 200 %), times the text
-- size (A- / A+) and the player's own icon size from !voice (0 when they turned the icons off). bodyPx: how tall a
-- standing player looks at that spot, in pixels (nil = the full size, for the preview in !voice). The bubble follows
-- that and not the distance, so zooming and the field of view count too, and a far player isn't hidden by their own
-- bubble. There is no point where it stops changing: it eases into its full size near you and towards ICON_SMALL far
-- away. size: (1.30.1) this size in % instead of the player's own (an Icon Studio try where they want no icons)
function VS.TalkIconSize(bodyPx, size)
    local pct = math.Clamp(size or VS.CvarIconSize:GetInt(), 0, 200) / 100
    if pct <= 0 then return 0 end
    local full = VS.UI.S(44) * pct
    if not bodyPx then return math.max(8, math.floor(full)) end
    local seen = (1 + (ScrH() * ICON_BIG / math.max(bodyPx, 1)) ^ 4) ^ -0.25 -- 1 near you, smaller as the player looks smaller
    return math.max(8, math.floor(full * (ICON_SMALL + (1 - ICON_SMALL) * seen)))
end

-- The typing bubble, its tail's tip at cx, tipY: three dots that rise one after another, like a chat app. clock: (1.22.2,
-- the Icon Studio's preview) its own clock instead of RealTime(), 0 while paused: the dots at rest
function VS.DrawTypingIcon(cx, tipY, size, light, clock)
    light = light or 1
    local cy = Bubble(cx, tipY, size, 214, 222, 236, light)
    local d = math.max(3, math.floor(size * 0.14))
    local gap = size * 0.24
    local t = (clock or RealTime()) * 5
    for i = -1, 1 do
        local wave = math.max(0, math.sin(t - (i + 1) * 0.9))
        local up = math.floor(wave * size * 0.08)
        local v = (165 + 90 * wave) * light
        Fill.r, Fill.g, Fill.b, Fill.a = v, v, v, 255
        draw.RoundedBox(math.floor(d / 2), math.floor(cx + i * gap - d / 2), math.floor(cy - d / 2) - up, d, d, Fill)
    end
end

-- The talking bubble, its tail's tip at cx, tipY. loud (0-1): how loud the voice is now. The sound lines follow
-- it (none while the microphone is open but nothing is heard, then 1, 2 and 3 lines), and the edge glows.
-- mode: 1 whisper, 2 normal (default), 3 shout - the edge's color (the size is up to the caller, MODE_SIZE).
-- The speaker and its sound lines (SPEAKER) around x0, cy; s: their scale in pixels. The speaker in br, bgr, bb, the
-- lines in lr, lg, lb, each line only as far as the voice is loud (loud 0 - 1); maxA: how opaque at most.
local function SpeakerShapes(x0, cy, s, loud, br, bgr, bb, lr, lg, lb, maxA)
    draw.NoTexture()
    for _, shape in ipairs(SPEAKER) do
        local a = maxA
        if shape.wave > 0 then a = math.Clamp((loud - LINE_FROM[shape.wave]) / 0.12, 0, 1) * maxA end
        if a > 0 then
            if shape.wave > 0 then
                surface.SetDrawColor(lr, lg, lb, a)
            else
                surface.SetDrawColor(br, bgr, bb, a)
            end
            for i, p in ipairs(shape.unit) do
                shape.buf[i].x = x0 + p[1] * s
                shape.buf[i].y = cy + p[2] * s
            end
            surface.DrawPoly(shape.buf)
        end
    end
end

function VS.DrawTalkIcon(cx, tipY, size, loud, light, mode)
    light = light or 1
    local e = MODE_EDGE[mode or 2] or MODE_EDGE[2]
    local cy = Bubble(cx, tipY, size, Lerp(loud, e[1][1], e[2][1]), Lerp(loud, e[1][2], e[2][2]), Lerp(loud, e[1][3], e[2][3]), light)
    local white = 255 * light
    SpeakerShapes(cx + size * 0.02, cy, size * BUBBLE_H * 1.05, loud, white, white, white, white, white, white, 255)
end

--------------------------------------------------------------------------------
-- ICON STYLES (1.20.0): how the icons above heads look. The server picks one for everyone (!voiceconfig -> General:
-- "Talking icon above heads", "Typing icon above heads"), and each player can pick another one in !voice
-- (voice_studio_talk_icon / voice_studio_typing_icon; empty = the server's): for their own screen, or (1.21.0, General's
-- "Players pick their own icon, for everyone") the icon everyone sees above their head. The styles are listed in
-- sh_config.lua; the owner's custom icons (1.21.0, picture links) have the ids "c1", "c2", ... Every style has its
-- bottom at tipY, just above the head, and gets the same size, fade, whisper / shout size and "darker in dark places".
--------------------------------------------------------------------------------
-- the styles that show the bubble's three sound lines (the microphone test in !voice counts them)
VS.STYLE_HAS_LINES = { bubble = true, speaker = true, megaphone = true, pixel = true }
local TalkOK, TypingOK = {}, {}
for _, s in ipairs(VS.TALK_STYLES) do TalkOK[s] = true end
for _, s in ipairs(VS.TYPING_STYLES) do TypingOK[s] = true end

VS.CvarTalkStyle = VS.CvarTalkStyle or CreateClientConVar("voice_studio_talk_icon", "", true, false,
    "Voice Studio: your talking icon (on your screen, or for everyone where the server lets players pick): bubble, speaker, mic, bars, classic, megaphone, wave, avatar, pixel or a custom icon c1, c2, ... (empty = the server's)")
VS.CvarTypingStyle = VS.CvarTypingStyle or CreateClientConVar("voice_studio_typing_icon", "", true, false,
    "Voice Studio: your typing icon (on your screen, or for everyone where the server lets players pick): bubble, dots, white, keyboard, pencil, pill, badge or a custom icon c1, c2, ... (empty = the server's)")

-- THE OWNER'S ICONS (!voiceconfig -> ICON STUDIO, 1.22.0): the list from the server ([i] = { id, name, kind, made,
-- parts }, checked again here: sh_studio.lua), drawn by cl_studio_draw.lua; their pictures load in cl_studio_pics.lua.
VS.CustomIcons = VS.CustomIcons or {}
VS.CustomIconsVersion = VS.CustomIconsVersion or 0 -- goes up with each new list (the pickers make their tiles again)
local CustomById = {}
for _, e in ipairs(VS.CustomIcons) do CustomById[e.id] = e end

function VS.CustomIconExists(id, kind)
    local e = CustomById[id]
    return e ~= nil and (e.kind == "both" or e.kind == kind)
end
function VS.CustomIcon(id) return CustomById[id] end

-- (1.23.0) THE ICONS PLAYERS CAN'T PICK (!voiceconfig -> General -> "Icons players can pick"), from the server with the
-- icons: { talk = { [id] = true }, type = { [id] = true } } ("bubble" is in both kinds: two different icons). A blocked
-- pick counts as the server's icon (VS.OwnTalkStyle, VS.TalkStyleOf) and !voice offers no tile for it. Only players'
-- own picks: the server's two icons can be any icon.
VS.BlockedIcons = VS.BlockedIcons or { talk = {}, type = {} }
function VS.IconBlocked(id, kind)
    local set = VS.BlockedIcons[kind]
    return set ~= nil and set[id] == true
end

net.Receive(VS.NET_ICONS, function()
    local len = net.ReadUInt(32)
    local raw = (len > 0) and net.ReadData(len) or ""
    local t = util.JSONToTable(util.Decompress(raw) or "") or {}
    local list = {}
    for _, e in ipairs(istable(t.list) and t.list or {}) do
        if #list >= VS.MAX_CUSTOM_ICONS then break end
        local icon = istable(e) and VS.IsCustomIconId(e.id) and VS.Studio.CleanIcon(e, e.id)
        if icon then
            icon.made = icon.made or "0"
            list[#list + 1] = icon
        end
    end
    VS.CustomIcons = list
    CustomById = {}
    for _, e in ipairs(list) do CustomById[e.id] = e end
    -- (1.23.0) the icons players can't pick (ids of at most 16 letters, at most VS.MAX_BLOCKED of each kind)
    local block, sets = istable(t.block) and t.block or {}, { talk = {}, type = {} }
    for kind, set in pairs(sets) do
        local n = 0
        for _, id in ipairs(istable(block[kind]) and block[kind] or {}) do
            if n >= VS.MAX_BLOCKED then break end
            if isstring(id) and #id <= 16 then
                set[id] = true
                n = n + 1
            end
        end
    end
    VS.BlockedIcons = sets
    VS.CustomIconsVersion = VS.CustomIconsVersion + 1
    -- the game sends its own picks again (while players pick for everyone): one allowed again comes back for everyone
    VS.ResendMyIcons()
end)

-- The width and height a png or jpg says it has (read from its first bytes), or nil (cl_studio_pics.lua checks every
-- downloaded picture with it)
local function U16(s, i) return string.byte(s, i) * 256 + string.byte(s, i + 1) end
local function PictureSize(body)
    if string.sub(body, 1, 8) == "\137PNG\r\n\26\n" then
        if #body < 24 or string.sub(body, 13, 16) ~= "IHDR" then return nil end
        return U16(body, 17) * 65536 + U16(body, 19), U16(body, 21) * 65536 + U16(body, 23), "png"
    end
    if string.sub(body, 1, 2) ~= "\255\216" then return nil end
    -- a jpg: its parts one after another (0xFF, a type, a length) up to the one with the size (SOF0 - SOF15)
    local i = 3
    for _ = 1, 400 do
        if i + 8 > #body or string.byte(body, i) ~= 255 then return nil end
        local t = string.byte(body, i + 1)
        if t >= 192 and t <= 207 and t ~= 196 and t ~= 200 and t ~= 204 then
            return U16(body, i + 7), U16(body, i + 5), "jpg"
        end
        if t == 216 or (t >= 208 and t <= 215) or t == 1 then
            i = i + 2
        elseif t == 255 then
            i = i + 1
        else
            i = i + 2 + U16(body, i + 2)
        end
    end
    return nil
end
VS.PictureSize = PictureSize

-- No work at join: no picture loads in the first 15 seconds after joining (the Studio bubble shows meanwhile).
-- Kept in VoiceStudio, so new files uploaded during a map don't start the wait again.
hook.Add("InitPostEntity", "VoiceStudio_CustomIconsWait", function() VS.CustomIconsFrom = RealTime() + 15 end)
-- (1.21's own picture loader is gone: cl_studio_pics.lua loads every picture now. After new files arrive during a map,
-- its timer would still run the old code.)
timer.Remove("VoiceStudio_CustomIcons")
local function ValidTalk(s) return TalkOK[s] or VS.CustomIconExists(s, "talk") end
local function ValidTyping(s) return TypingOK[s] or VS.CustomIconExists(s, "type") end

function VS.ServerTalkStyle()
    local s = GetGlobalString("VoiceStudio_TalkIcon", "bubble")
    return ValidTalk(s) and s or "bubble"
end
function VS.ServerTypingStyle()
    local s = GetGlobalString("VoiceStudio_TypingIcon", "bubble")
    return ValidTyping(s) and s or "bubble"
end
-- A pick of a custom icon is kept with its stamp ("c3@123456": the number it got when it was made, which edits keep; a
-- 1.21 icon's stamp is its link's CRC, so 1.21 picks still count): the numbers belong to each server and the convar to
-- the PC, so a pick never turns into another icon on another server, or after an import there. (A number typed in the
-- console without it counts as it is.)
function VS.PickValue(id)
    local e = CustomById[id]
    if e then return id .. "@" .. (e.made or "0") end
    return id
end
local function OwnPick(value, valid)
    local id, made = string.match(value, "^(c%d+)@(%d+)$")
    if id then
        local e = CustomById[id]
        return (e and e.made == made and valid(id)) and id or ""
    end
    return valid(value) and value or ""
end
-- The player's own pick ("" = the server's), as a valid style id or "". (1.23.0) One the admins blocked for players is ""
-- too, also on this player's own screen; the convar keeps it, so the pick comes back when it is allowed again.
function VS.OwnTalkStyle()
    local s = OwnPick(VS.CvarTalkStyle:GetString(), ValidTalk)
    if VS.IconBlocked(s, "talk") then return "" end
    return s
end
function VS.OwnTypingStyle()
    local s = OwnPick(VS.CvarTypingStyle:GetString(), ValidTyping)
    if VS.IconBlocked(s, "type") then return "" end
    return s
end
-- What this player sees on their own screen while players don't pick for everyone: their own pick, else the server's
function VS.TalkStyle()
    local s = VS.OwnTalkStyle()
    if s ~= "" then return s end
    return VS.ServerTalkStyle()
end
function VS.TypingStyle()
    local s = VS.OwnTypingStyle()
    if s ~= "" then return s end
    return VS.ServerTypingStyle()
end
-- The style of one player's icon on this screen: while the server lets players pick for everyone, the one that player
-- picked (else the server's); otherwise this screen's own (VS.TalkStyle / VS.TypingStyle). (1.23.0) A pick the admins
-- blocked shows the server's (the server already takes none; this is for a pick from before the block reached it).
-- (1.29.1) Your own head shows your own pick at once. What the server tells everyone can come back late: the game repeats
-- such a text only every 10 seconds, so after a lost one your head kept the icon you had before (the owner, right after
-- picking Avatar: "it is showing me the last picked one but not avatar one").
function VS.TalkStyleOf(ply)
    if not GetGlobalBool("VoiceStudio_OwnIcons", false) or ply == LocalPlayer() then return VS.TalkStyle() end
    local s = IsValid(ply) and ply:GetNWString("VoiceStudio_MyTalk", "") or ""
    if VS.IconBlocked(s, "talk") then s = "" end
    if ValidTalk(s) then return s end
    return VS.ServerTalkStyle()
end
function VS.TypingStyleOf(ply)
    if not GetGlobalBool("VoiceStudio_OwnIcons", false) or ply == LocalPlayer() then return VS.TypingStyle() end
    local s = IsValid(ply) and ply:GetNWString("VoiceStudio_MyType", "") or ""
    if VS.IconBlocked(s, "type") then s = "" end
    if ValidTyping(s) then return s end
    return VS.ServerTypingStyle()
end

-- While players pick for everyone, this player's own two picks go to the server whenever they change (checked with the
-- look for icons, 10 times a second; nothing at joining but this one small message once the server says so)
local SentMine
-- (1.23.0) Sends them again at the next look, also when they stayed the same (the icons message calls it: an icon allowed
-- again is this player's pick again for everyone). On VS: that receiver is above this local.
function VS.ResendMyIcons() SentMine = nil end
function VS.SendMyIcons()
    if not GetGlobalBool("VoiceStudio_OwnIcons", false) then
        SentMine = nil
        return
    end
    local t, y = VS.OwnTalkStyle(), VS.OwnTypingStyle()
    local key = t .. "|" .. y
    if key == SentMine then return end
    SentMine = key
    net.Start(VS.NET_ADMIN)
    net.WriteString("myicons")
    net.WriteString(t)
    net.WriteString(y)
    net.SendToServer()
end

-- "Speaker only": the bubble's speaker without the box, with a dark copy behind it so it shows on a bright sky
-- too. Its sound lines are white, pale while whispering and orange while shouting.
local LINE_COLOR = { { 168, 184, 208 }, { 255, 255, 255 }, { 245, 158, 11 } }
local function TalkSpeaker(cx, tipY, size, loud, light, mode)
    local s = size * 0.95
    local cy = tipY - s * 0.37 - size * 0.04
    local x0 = cx + s * 0.02
    local o = math.max(1, math.floor(size / 20))
    SpeakerShapes(x0 + o, cy + o, s, loud, 8, 10, 14, 8, 10, 14, 190)
    local lc = LINE_COLOR[mode or 2] or LINE_COLOR[2]
    local white = 255 * light
    SpeakerShapes(x0, cy, s, loud, white, white, white, lc[1] * light, lc[2] * light, lc[3] * light, 255)
end

-- The bubble's edge color for a voice this loud in this mode (whisper / normal / shout), as r, g, b
local function ModeEdge(loud, mode)
    local e = MODE_EDGE[mode or 2] or MODE_EDGE[2]
    return Lerp(loud, e[1][1], e[2][1]), Lerp(loud, e[1][2], e[2][2]), Lerp(loud, e[1][3], e[2][3])
end

-- A round badge (Microphone, Sound bars, Round badge): dark inside, its edge in r, g, b. Returns its middle and
-- its size.
local function Badge(cx, tipY, size, r, g, b, light)
    -- at least 16 px: the bars and the microphone's foot keep a pixel size of their own, and far away they ran out of a
    -- smaller badge
    local d = math.max(16, math.floor(size * 0.9))
    local edge = math.max(2, math.floor(size / 14))
    local x, y = math.floor(cx - d / 2), math.floor(tipY - d)
    Edge.r, Edge.g, Edge.b, Edge.a = r * light, g * light, b * light, 255
    Fill.r, Fill.g, Fill.b, Fill.a = DARK.r, DARK.g, DARK.b, 255
    draw.RoundedBox(math.floor(d / 2), x, y, d, d, Edge)
    draw.RoundedBox(math.floor(d / 2) - edge, x + edge, y + edge, d - edge * 2, d - edge * 2, Fill)
    return x + d / 2, y + d / 2, d
end

-- One four-cornered shape for surface.DrawPoly, its corners turned clockwise on the screen when needed
local QUAD = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Quad(x1, y1, x2, y2, x3, y3, x4, y4)
    QUAD[1].x, QUAD[1].y, QUAD[2].x, QUAD[2].y = x1, y1, x2, y2
    QUAD[3].x, QUAD[3].y, QUAD[4].x, QUAD[4].y = x3, y3, x4, y4
    local sum = 0
    for i = 1, 4 do
        local a, b = QUAD[i], QUAD[i % 4 + 1]
        sum = sum + a.x * b.y - b.x * a.y
    end
    if sum < 0 then
        QUAD[2].x, QUAD[2].y, QUAD[4].x, QUAD[4].y = QUAD[4].x, QUAD[4].y, QUAD[2].x, QUAD[2].y
    end
    surface.DrawPoly(QUAD)
end

-- A thick line from x1, y1 to x2, y2 (t pixels), in the color set before
local function Segment(x1, y1, x2, y2, t)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.01 then return end
    local nx, ny = -dy / len * t / 2, dx / len * t / 2
    Quad(x1 + nx, y1 + ny, x2 + nx, y2 + ny, x2 - nx, y2 - ny, x1 - nx, y1 - ny)
end

-- Ring pieces (MIC_HOLDER): steps pieces from angle a1 to a2 (degrees, y down), radii r1 - r2 around 0, oy
local function RingPieces(list, steps, a1, a2, r1, r2, oy)
    local from, to = math.rad(a1), math.rad(a2)
    for i = 0, steps - 1 do
        local a, b = from + (to - from) * i / steps, from + (to - from) * (i + 1) / steps
        AddShape({
            { math.cos(a) * r1, oy + math.sin(a) * r1 },
            { math.cos(a) * r2, oy + math.sin(a) * r2 },
            { math.cos(b) * r2, oy + math.sin(b) * r2 },
            { math.cos(b) * r1, oy + math.sin(b) * r1 }
        }, 0, list)
    end
end

-- Draws shapes from a list, scaled by d around mx, my, in the color set before
local function DrawShapes(list, mx, my, d)
    for _, shape in ipairs(list) do
        for i, p in ipairs(shape.unit) do
            shape.buf[i].x = mx + p[1] * d
            shape.buf[i].y = my + p[2] * d
        end
        surface.DrawPoly(shape.buf)
    end
end

-- The microphone's holder: a U of small ring pieces, in parts of the badge's size from its middle
local MIC_HOLDER = {}
RingPieces(MIC_HOLDER, 8, 10, 170, 0.19, 0.245, -0.05)

-- "Microphone": a white microphone in the badge, whose edge glows with the voice
local function TalkMic(cx, tipY, size, loud, light, mode)
    local r, g, b = ModeEdge(loud, mode)
    local mx, my, d = Badge(cx, tipY, size, r, g, b, light)
    local white = 255 * light
    Fill.r, Fill.g, Fill.b, Fill.a = white, white, white, 255
    local cw, ch = math.max(3, math.floor(d * 0.22)), math.max(4, math.floor(d * 0.36))
    draw.RoundedBox(math.floor(cw / 2), math.floor(mx - cw / 2), math.floor(my - d * 0.30), cw, ch, Fill)
    draw.NoTexture()
    surface.SetDrawColor(white, white, white, 255)
    DrawShapes(MIC_HOLDER, mx, my, d)
    local sw = math.max(2, math.floor(d * 0.05))
    draw.RoundedBox(0, math.floor(mx - sw / 2), math.floor(my + d * 0.19), sw, math.max(1, math.floor(d * 0.1)), Fill)
    local fw = math.max(4, math.floor(d * 0.24))
    draw.RoundedBox(math.floor(sw / 2), math.floor(mx - fw / 2), math.floor(my + d * 0.28), fw, sw, Fill)
end

-- "Sound bars": four bars in the badge that jump with the voice (short ones while the microphone is open and quiet)
local function TalkBars(cx, tipY, size, loud, light, mode)
    local r, g, b = ModeEdge(loud, mode)
    local mx, my, d = Badge(cx, tipY, size, r, g, b, light)
    local white = 255 * light
    Fill.r, Fill.g, Fill.b, Fill.a = white, white, white, 255
    local bw = math.max(2, math.floor(d * 0.1))
    local gap = math.max(1, math.floor(d * 0.06))
    local total = 4 * bw + 3 * gap
    local t = RealTime()
    for i = 1, 4 do
        local wave = 0.55 + 0.45 * math.abs(math.sin(t * (5 + i * 1.7) + i * 1.3))
        local bh = math.max(bw, math.floor(d * (0.12 + 0.42 * loud * wave)))
        draw.RoundedBox(math.floor(bw / 2), math.floor(mx - total / 2 + (i - 1) * (bw + gap)), math.floor(my - bh / 2), bw, bh, Fill)
    end
end

-- "Classic GMod": the game's own speaker picture (voice/icntlk_pl, from Half-Life 2, in every Garry's Mod), without
-- sound lines. Should it ever be missing: "Speaker only".
-- Drawn with a copy of the game's material: that one has no $vertexalpha, so the fade (SetAlphaMultiplier) never reached
-- it and it popped in and out. The game's own is only asked whether the picture is there.
local ClassicSrc = Material("voice/icntlk_pl")
local ClassicIcon = CreateMaterial("VoiceStudio_ClassicTalk", "UnlitGeneric", {
    ["$basetexture"] = "voice/icntlk_pl", ["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1
})
VS.ClassicTalkMat = (not ClassicSrc:IsError()) and ClassicIcon or nil -- (the Icon Studio's "Classic GMod" shape)
local function TalkClassic(cx, tipY, size, loud, light, mode)
    if ClassicSrc:IsError() then return TalkSpeaker(cx, tipY, size, loud, light, mode) end
    local d = math.max(8, math.floor(size * 0.9))
    local v = 255 * light
    surface.SetDrawColor(v, v, v, 255)
    surface.SetMaterial(ClassicIcon)
    surface.DrawTexturedRect(math.floor(cx - d / 2), math.floor(tipY - d), d, d)
end

-- "Dots only": the typing bubble's three rising dots without the box, with a dark copy behind each
local function TypingDots(cx, tipY, size, light)
    local d = math.max(3, math.floor(size * 0.17))
    local gap = size * 0.28
    local cy = tipY - size * 0.25
    local o = math.max(1, math.floor(size / 20))
    local t = RealTime() * 5
    for i = -1, 1 do
        local wave = math.max(0, math.sin(t - (i + 1) * 0.9))
        local x, y = math.floor(cx + i * gap - d / 2), math.floor(cy - d / 2) - math.floor(wave * size * 0.08)
        Fill.r, Fill.g, Fill.b, Fill.a = 8, 10, 14, 190
        draw.RoundedBox(math.floor(d / 2), x + o, y + o, d, d, Fill)
        local v = (165 + 90 * wave) * light
        Fill.r, Fill.g, Fill.b, Fill.a = v, v, v, 255
        draw.RoundedBox(math.floor(d / 2), x, y, d, d, Fill)
    end
end

-- "White chat bubble": a white rounded bubble with dark rising dots, like a chat app
local function TypingWhite(cx, tipY, size, light)
    local w, h = math.floor(size * BUBBLE_W), math.floor(size * BUBBLE_H)
    local tw, th = math.floor(size * TAIL_W), math.floor(size * TAIL_H)
    local x, y = math.floor(cx - w / 2), math.floor(tipY - th - h)
    Edge.r, Edge.g, Edge.b, Edge.a = 241 * light, 243 * light, 246 * light, 255
    draw.RoundedBox(math.floor(h / 2), x, y, w, h, Edge)
    Tail(cx, y + h - 1, tw, tipY, Edge)
    local cy = y + h / 2
    local d = math.max(3, math.floor(size * 0.14))
    local gap = size * 0.26
    local t = RealTime() * 5
    for i = -1, 1 do
        local wave = math.max(0, math.sin(t - (i + 1) * 0.9))
        local c = 70 - 45 * wave
        Fill.r, Fill.g, Fill.b, Fill.a = c * light, (c + 8) * light, (c + 22) * light, 255
        draw.RoundedBox(math.floor(d / 2), math.floor(cx + i * gap - d / 2), math.floor(cy - d / 2) - math.floor(wave * size * 0.07), d, d, Fill)
    end
end

-- 1.20.1 ------------------------------------------------------------------------------------------------------------
-- (1.21.1: "Headset" and "Glow ring" were taken out again; a saved pick of them counts as the server's / the bubble)

-- "Megaphone": a white megaphone with sound lines in front of it (pale whispering, orange shouting); it turns orange
-- itself while shouting. A dark copy behind it, so it shows on a bright sky too. (1.21.1: longer, thicker lines.)
local MEGAPHONE = {}
AddShape({ { -0.36, -0.09 }, { -0.16, -0.09 }, { -0.16, 0.09 }, { -0.36, 0.09 } }, 0, MEGAPHONE) -- the back
AddShape({ { -0.16, -0.09 }, { 0.14, -0.27 }, { 0.14, 0.27 }, { -0.16, 0.09 } }, 0, MEGAPHONE) -- the horn
AddShape({ { 0.14, -0.29 }, { 0.18, -0.29 }, { 0.18, 0.29 }, { 0.14, 0.29 } }, 0, MEGAPHONE) -- its rim
AddShape({ { -0.30, 0.09 }, { -0.22, 0.09 }, { -0.22, 0.25 }, { -0.30, 0.25 } }, 0, MEGAPHONE) -- the handle
local MEGA_BODY = { { 200, 212, 230 }, { 255, 255, 255 }, { 255, 200, 130 } }
local function TalkMegaphone(cx, tipY, size, loud, light, mode)
    local s = size * 0.9
    -- (a little to the left, so the megaphone and its longer lines stay in the middle together)
    local x0, y0 = cx - s * 0.05, tipY - s * 0.29 - size * 0.04
    local o = math.max(1, math.floor(size / 20))
    draw.NoTexture()
    surface.SetDrawColor(8, 10, 14, 190)
    DrawShapes(MEGAPHONE, x0 + o, y0 + o, s)
    local bc = MEGA_BODY[mode or 2] or MEGA_BODY[2]
    surface.SetDrawColor(bc[1] * light, bc[2] * light, bc[3] * light, 255)
    DrawShapes(MEGAPHONE, x0, y0, s)
    local lc = LINE_COLOR[mode or 2] or LINE_COLOR[2]
    local t = math.max(2, s * 0.065)
    local bx, by = x0 + s * 0.23, y0
    -- every line's dark copy first, then the lines (a copy drawn later fell across the middle line)
    for pass = 1, 2 do
        local oo = (pass == 1) and o or 0
        for i, ang in ipairs({ 0, -32, 32 }) do
            local a = math.Clamp((loud - LINE_FROM[i]) / 0.12, 0, 1)
            if a > 0 then
                local rad = math.rad(ang)
                if pass == 1 then
                    surface.SetDrawColor(8, 10, 14, 190 * a)
                else
                    surface.SetDrawColor(lc[1] * light, lc[2] * light, lc[3] * light, 255 * a)
                end
                Segment(bx + oo + math.cos(rad) * s * 0.05, by + oo + math.sin(rad) * s * 0.05, bx + oo + math.cos(rad) * s * 0.23, by + oo + math.sin(rad) * s * 0.23, t)
            end
        end
    end
end

-- A thick line through the points LineX / LineY [0..n], whose pieces share their corners, so the bends have no notches
local LineX, LineY = {}, {}
local function ThickLine(n, th)
    local h = th / 2
    local plx, ply, prx, pry
    for i = 0, n do
        local a, b = math.max(0, i - 1), math.min(n, i + 1)
        local dx, dy = LineX[b] - LineX[a], LineY[b] - LineY[a]
        local len = math.sqrt(dx * dx + dy * dy)
        local nx, ny = 0, h
        if len > 0.001 then nx, ny = -dy / len * h, dx / len * h end
        local lx, ly, rx, ry = LineX[i] + nx, LineY[i] + ny, LineX[i] - nx, LineY[i] - ny
        if i > 0 then Quad(plx, ply, lx, ly, rx, ry, prx, pry) end
        plx, ply, prx, pry = lx, ly, rx, ry
    end
end

-- "Sound wave": the bubble with a white wave line in it, flat while quiet and higher with the voice
local WAVE_STEPS = 14
local function TalkWave(cx, tipY, size, loud, light, mode)
    local r, g, b = ModeEdge(loud, mode)
    local cy = Bubble(cx, tipY, size, r, g, b, light)
    local w = size * BUBBLE_W * 0.72
    local amp = size * BUBBLE_H * 0.26 * (0.12 + 0.88 * loud)
    local t = RealTime() * 7
    local th = math.max(2, size / 16)
    local white = 255 * light
    draw.NoTexture()
    surface.SetDrawColor(white, white, white, 255)
    local x0 = cx - w / 2
    for i = 0, WAVE_STEPS do
        local f = i / WAVE_STEPS
        LineX[i] = x0 + w * f
        LineY[i] = cy - amp * math.sin(f * math.pi) * math.sin(f * math.pi * 3 + t) -- both ends on the middle line
    end
    ThickLine(WAVE_STEPS, th)
end

-- "Avatar": the talking player's own Steam picture in a ring colored like the bubble's edge. One AvatarImage panel per
-- player, made the first time it is drawn (not at joining), painted by hand here and cut round by a circle in the
-- stencil. Without a player (or a panel): the Studio bubble.
VS.AvatarPanels = VS.AvatarPanels or {} -- [player] = AvatarImage (kept over a Lua refresh, gone with the player)
local CIRCLE = {}
do
    local pts = {}
    for i = 0, 31 do
        local a = math.rad(i * 360 / 32)
        pts[#pts + 1] = { math.cos(a) * 0.5, math.sin(a) * 0.5 }
    end
    AddShape(pts, 0, CIRCLE)
end
-- The panel never moves: it stays at 0, 0 and AV_PX big, and a matrix puts it on the circle when it is painted. (A panel
-- moved with SetPos paints where it was in the last frame, as the game only works out panel places between frames: the
-- face slid out of its ring while turning, and in a menu's tile it went to the screen's corner.)
local AV_PX = 128
local AvMatrix, AvMove, AvScale = Matrix(), Vector(0, 0, 0), Vector(1, 1, 1)
local function AvatarOf(ply)
    local p = VS.AvatarPanels[ply]
    if IsValid(p) then
        if not p.vsFixed then -- a panel from before a Lua refresh
            p.vsFixed = true
            p:SetPos(0, 0)
            p:SetSize(AV_PX, AV_PX)
            p:SetAlpha(255)
        end
        return p
    end
    p = vgui.Create("AvatarImage")
    if not IsValid(p) then return nil end
    p:SetPaintedManually(true)
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    p:SetPos(0, 0)
    p:SetSize(AV_PX, AV_PX)
    p:SetAlpha(255) -- the fade reaches it through surface.SetAlphaMultiplier, like the ring
    p:SetPlayer(ply, 184)
    p.vsFixed = true
    VS.AvatarPanels[ply] = p
    return p
end
VS.AvatarOf = AvatarOf -- (the Icon Studio's Steam picture part)
-- ox, oy: the screen position of the panel this is drawn in (a menu's tile), 0, 0 on the HUD. hat: (1.29.1) with the
-- Christmas look's hat
local function TalkAvatar(cx, tipY, size, loud, light, mode, ply, ox, oy, hat)
    local av = IsValid(ply) and AvatarOf(ply)
    if not av then
        VS.DrawTalkIcon(cx, tipY, size, loud, light, mode)
        if hat then pcall(VS.Xmas.Hat, "bubble", cx, tipY, size, light, mode) end
        return
    end
    local r, g, b = ModeEdge(loud, mode)
    local d = math.max(12, math.floor(size * 0.9))
    local e = math.max(2, math.floor(size / 12))
    local x, y = math.floor(cx - d / 2), math.floor(tipY - d)
    Edge.r, Edge.g, Edge.b, Edge.a = r * light, g * light, b * light, 255
    draw.RoundedBox(math.floor(d / 2), x, y, d, d, Edge)
    local id = d - e * 2
    local ix, iy = x + e, y + e
    -- the circle goes into the stencil only (no color), then the picture is drawn only there
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    DrawShapes(CIRCLE, ix + id / 2, iy + id / 2, id)
    render.OverrideColorWriteEnable(false, false)
    -- (1.29.1) The hat now, and it takes its place out of the circle: the picture leaves it free. Drawn after the picture, as
    -- on the other icons, it would hang on how the game leaves the drawing once it has painted that panel.
    if hat then
        render.SetStencilReferenceValue(0)
        pcall(VS.Xmas.Hat, "avatar", cx, tipY, size, light, mode)
        render.SetStencilReferenceValue(1)
    end
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    AvMove.x, AvMove.y = ix + (ox or 0), iy + (oy or 0)
    AvScale.x, AvScale.y = id / AV_PX, id / AV_PX
    AvMatrix:Identity()
    AvMatrix:SetTranslation(AvMove)
    AvMatrix:SetScale(AvScale)
    cam.PushModelMatrix(AvMatrix)
    pcall(av.PaintManual, av) -- (1.27.3) the matrix goes back even if the panel fails
    cam.PopModelMatrix()
    if light < 1 then -- darker in the dark: a black veil over the picture
        surface.SetDrawColor(0, 0, 0, 255 * (1 - light))
        surface.DrawRect(ix, iy, id, id)
    end
    render.SetStencilEnable(false)
end

-- "Pixel speaker": a speaker and three sound waves made of square pixels, like an old game. A dark copy behind it.
local PIXEL_SPEAKER = { { 0, 2 }, { 0, 3 }, { 0, 4 }, { 1, 2 }, { 1, 3 }, { 1, 4 }, { 2, 1 }, { 2, 2 }, { 2, 3 }, { 2, 4 },
    { 2, 5 }, { 3, 0 }, { 3, 1 }, { 3, 2 }, { 3, 3 }, { 3, 4 }, { 3, 5 }, { 3, 6 } }
local PIXEL_WAVES = {
    { { 5, 2 }, { 5, 3 }, { 5, 4 } },
    { { 6, 1 }, { 7, 2 }, { 7, 3 }, { 7, 4 }, { 6, 5 } },
    { { 8, 0 }, { 9, 1 }, { 9, 2 }, { 9, 3 }, { 9, 4 }, { 9, 5 }, { 8, 6 } }
}
-- each square from its own corner to the next one's, so they tile without overlaps (an overlap showed as a brighter
-- stripe while a wave faded)
local function Pixels(list, x0, y0, u, o)
    for _, p in ipairs(list) do
        local x1, y1 = math.floor(x0 + p[1] * u), math.floor(y0 + p[2] * u)
        surface.DrawRect(x1 + o, y1 + o, math.max(1, math.floor(x0 + (p[1] + 1) * u) - x1), math.max(1, math.floor(y0 + (p[2] + 1) * u) - y1))
    end
end
local function TalkPixel(cx, tipY, size, loud, light, mode)
    local u = size / 10.5
    local x0, y0 = cx - u * 5, tipY - u * 7 - size * 0.04
    local o = math.max(1, math.floor(u / 3))
    local lc = LINE_COLOR[mode or 2] or LINE_COLOR[2]
    surface.SetDrawColor(8, 10, 14, 190)
    Pixels(PIXEL_SPEAKER, x0, y0, u, o)
    local white = 255 * light
    surface.SetDrawColor(white, white, white, 255)
    Pixels(PIXEL_SPEAKER, x0, y0, u, 0)
    for i, wave in ipairs(PIXEL_WAVES) do
        local a = math.Clamp((loud - LINE_FROM[i]) / 0.12, 0, 1)
        if a > 0 then
            surface.SetDrawColor(8, 10, 14, 190 * a)
            Pixels(wave, x0, y0, u, o)
            surface.SetDrawColor(lc[1] * light, lc[2] * light, lc[3] * light, 255 * a)
            Pixels(wave, x0, y0, u, 0)
        end
    end
end

-- "Keyboard": a small keyboard whose keys light up one after another
local KEY_ORDER = { 3, 7, 1, 9, 5, 11, 2, 8, 4, 10, 6, 0 }
local function TypingKeyboard(cx, tipY, size, light)
    local w, h = math.max(20, math.floor(size * 1.2)), math.max(12, math.floor(size * 0.62))
    local x, y = math.floor(cx - w / 2), math.floor(tipY - h - size * 0.04)
    local e = math.max(2, math.floor(size / 16))
    local rad = math.max(2, math.floor(h * 0.18))
    Edge.r, Edge.g, Edge.b, Edge.a = 214 * light, 222 * light, 236 * light, 255
    draw.RoundedBox(rad, x, y, w, h, Edge)
    Fill.r, Fill.g, Fill.b, Fill.a = DARK.r, DARK.g, DARK.b, 255
    draw.RoundedBox(math.max(0, rad - e), x + e, y + e, w - e * 2, h - e * 2, Fill)
    local lit = KEY_ORDER[math.floor(RealTime() * 7) % #KEY_ORDER + 1]
    local pad, gap = e + math.max(1, math.floor(w * 0.05)), math.max(1, math.floor(w * 0.03))
    local kw = (w - pad * 2 - gap * 4) / 5
    local kh = (h - pad * 2 - gap * 2) / 3
    for k = 0, 11 do -- two rows of five keys, then the space bar (11)
        local kx, ky, kww
        if k < 10 then
            kx, ky, kww = x + pad + (k % 5) * (kw + gap), y + pad + math.floor(k / 5) * (kh + gap), kw
        elseif k == 11 then
            kx, ky, kww = x + pad + (kw + gap), y + pad + 2 * (kh + gap), kw * 3 + gap * 2
        end
        if kx then
            if k == lit then
                Fill.r, Fill.g, Fill.b = 56 * light, 189 * light, 248 * light
            else
                Fill.r, Fill.g, Fill.b = 165 * light, 173 * light, 184 * light
            end
            draw.RoundedBox(math.min(2, math.floor(kh / 3)), math.floor(kx), math.floor(ky), math.max(1, math.floor(kww)), math.max(1, math.floor(kh)), Fill)
        end
    end
end

-- "Pencil": a pencil that writes a wavy line from left to right, again and again. A dark copy behind it.
local TRI = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Tri(x1, y1, x2, y2, x3, y3)
    if (x2 - x1) * (y3 - y1) - (x3 - x1) * (y2 - y1) < 0 then x2, y2, x3, y3 = x3, y3, x2, y2 end
    TRI[1].x, TRI[1].y, TRI[2].x, TRI[2].y, TRI[3].x, TRI[3].y = x1, y1, x2, y2, x3, y3
    surface.DrawPoly(TRI)
end
-- The pencil with its point at tx, ty, s pixels long scale, moved by o (the dark copy) or in its colors
local function PencilAt(tx, ty, s, o, light, shadow)
    local dx, dy = 0.766, -0.643 -- from the point up and to the right
    local nx, ny = 0.643 * s * 0.075, 0.766 * s * 0.075 -- half its width, across it
    local x0, y0 = tx + o, ty + o
    local ax, ay = x0 + dx * s * 0.12, y0 + dy * s * 0.12
    local bx, by = x0 + dx * s * 0.42, y0 + dy * s * 0.42
    local ex, ey = x0 + dx * s * 0.5, y0 + dy * s * 0.5
    local function Color3(r, g, b)
        if shadow then surface.SetDrawColor(8, 10, 14, 190) else surface.SetDrawColor(r * light, g * light, b * light, 255) end
    end
    Color3(245, 158, 11) -- the sharpened wood
    Tri(x0, y0, ax + nx, ay + ny, ax - nx, ay - ny)
    Color3(241, 243, 246) -- the body
    Quad(ax + nx, ay + ny, bx + nx, by + ny, bx - nx, by - ny, ax - nx, ay - ny)
    Color3(244, 114, 182) -- the eraser
    Quad(bx + nx, by + ny, ex + nx, ey + ny, ex - nx, ey - ny, bx - nx, by - ny)
end
local function TypingPencil(cx, tipY, size, light)
    local s = size * 1.0
    local xl, xr, yb = cx - s * 0.47, cx + s * 0.13, tipY - s * 0.08
    local p = (RealTime() * 0.7) % 1
    local th = math.max(2, s / 18)
    local function PencilLineY(f) return yb - math.sin(f * math.pi * 4) * s * 0.035 end
    draw.NoTexture()
    surface.SetDrawColor(165 * light, 173 * light, 184 * light, 255)
    -- the written line: whole twelfths, then on to exactly where the point is
    local tx, ty = xl + (xr - xl) * p, PencilLineY(p)
    local steps = math.floor(p * 12)
    for i = 0, steps do
        LineX[i], LineY[i] = xl + (xr - xl) * (i / 12), PencilLineY(i / 12)
    end
    LineX[steps + 1], LineY[steps + 1] = tx, ty
    ThickLine(steps + 1, th)
    local o = math.max(1, math.floor(size / 20))
    PencilAt(tx, ty, s, o, light, true)
    PencilAt(tx, ty, s, 0, light, false)
end

-- "Dark pill": three rising dots in a dark rounded pill, like Discord
local function TypingPill(cx, tipY, size, light)
    local w, h = math.max(16, math.floor(size * 1.1)), math.max(8, math.floor(size * 0.5))
    local x, y = math.floor(cx - w / 2), math.floor(tipY - h - size * 0.04)
    Fill.r, Fill.g, Fill.b, Fill.a = 43 * light, 50 * light, 64 * light, 255
    draw.RoundedBox(math.floor(h / 2), x, y, w, h, Fill)
    local d = math.max(3, math.floor(size * 0.15))
    local gap = size * 0.27
    local cy = y + h / 2
    local t = RealTime() * 5
    for i = -1, 1 do
        local wave = math.max(0, math.sin(t - (i + 1) * 0.9))
        local v = (165 + 90 * wave) * light
        Fill.r, Fill.g, Fill.b = v, v, v
        draw.RoundedBox(math.floor(d / 2), math.floor(cx + i * gap - d / 2), math.floor(cy - d / 2) - math.floor(wave * size * 0.06), d, d, Fill)
    end
end

-- "Round badge": three rising dots in the round badge (like Microphone and Sound bars), its edge grey
local function TypingBadge(cx, tipY, size, light)
    local mx, my, d = Badge(cx, tipY, size, 214, 222, 236, light)
    local dd = math.max(3, math.floor(d * 0.14))
    local gap = d * 0.23
    local t = RealTime() * 5
    for i = -1, 1 do
        local wave = math.max(0, math.sin(t - (i + 1) * 0.9))
        local v = (165 + 90 * wave) * light
        Fill.r, Fill.g, Fill.b, Fill.a = v, v, v, 255
        draw.RoundedBox(math.floor(dd / 2), math.floor(mx + i * gap - dd / 2), math.floor(my - dd / 2) - math.floor(wave * d * 0.06), dd, dd, Fill)
    end
end

local TALK_DRAW = { speaker = TalkSpeaker, mic = TalkMic, bars = TalkBars, classic = TalkClassic,
    megaphone = TalkMegaphone, wave = TalkWave, avatar = TalkAvatar, pixel = TalkPixel }
local TYPING_DRAW = { dots = TypingDots, white = TypingWhite, keyboard = TypingKeyboard, pencil = TypingPencil,
    pill = TypingPill, badge = TypingBadge }

-- (1.22.0) An owner's icon, drawn by cl_studio_draw.lua inside pcall. That code is new to the real game, and hook.Call
-- has no pcall: one error in it would end HUDPaint in every frame, and with it the gamemode's own HUD (TTT's too, drawn
-- after the hooks). On an error the drawing is put back (SD.Reset: matrices, stencil, clipping), the error goes to the
-- console once (each different one, at most 10) and the Studio bubble shows for that icon. Without cl_studio_draw.lua:
-- the bubble too. typing: a typing icon (VS.DrawTypingIcon). (1.26.2) Drawn on the screen itself (ox left out: no
-- menu panel) it is above a head, here or in Ghost World: each voice's look goes where the owner placed it over the head
-- (the Icon Studio's "In game, above the head"); in a menu's tiles it stays centred. ppu: pixels per game unit at that
-- head (the heads here pass it; without it, Ghost World's ghosts, a look moves only across: SD.DrawIcon).
VS.StudioDrawErrors = VS.StudioDrawErrors or {} -- the errors already in the console: [text] = true, and in order
function VS.DrawStudioIcon(e, cx, tipY, size, loud, light, mode, ply, ox, oy, typing, ppu)
    local SD = VS.StudioDraw
    if SD and isfunction(SD.DrawIcon) then
        -- the caller's fade, kept over a failure (a part may change the alpha multiplier while it draws, a reset may set 1)
        local alpha = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier()
        local ok, err = pcall(SD.DrawIcon, e, cx, tipY, size, loud, light, mode, ply, ox, oy, typing, nil, nil, ox == nil, ppu)
        if ok then return end
        if isfunction(SD.Reset) then
            pcall(SD.Reset)
        else -- at least the stencil off: left on, it hides everything drawn after it
            render.SetStencilEnable(false)
            render.OverrideColorWriteEnable(false, false)
        end
        if isnumber(alpha) then surface.SetAlphaMultiplier(alpha) end
        local seen = VS.StudioDrawErrors
        err = tostring(err)
        if not seen[err] and #seen < 10 then
            seen[#seen + 1] = err
            seen[err] = true
            print("[Voice Studio] an icon of the Icon Studio failed to draw: " .. err)
        end
    end
    if typing then return VS.DrawTypingIcon(cx, tipY, size, light) end
    return VS.DrawTalkIcon(cx, tipY, size, loud, light, mode)
end

-- Draws a talking icon in one of the styles or the owner's icons ("bubble" and unknown ones: the Studio bubble,
-- VS.DrawTalkIcon). ply: the talking player, for "Avatar" and a Steam picture part; ox, oy: the screen position of the
-- panel it is drawn in (a menu), for those and for letters. The owner's icons: cl_studio_draw.lua (the Studio bubble
-- while an icon of pictures only waits for its pictures, or when it fails: VS.DrawStudioIcon). ppu: (1.26.2) above a
-- head, pixels per game unit there (VS.DrawStudioIcon). hat: (1.29.1) above a head, with the Christmas look's hat (THE
-- SANTA HAT below). In pcall, as an icon's own parts: an error there would end HUDPaint, and with it the gamemode's own HUD.
function VS.DrawTalkStyle(style, cx, tipY, size, loud, light, mode, ply, ox, oy, ppu, hat)
    loud, light = loud or 0, light or 1
    local f = TALK_DRAW[style]
    if f == TalkAvatar then return TalkAvatar(cx, tipY, size, loud, light, mode, ply, ox, oy, hat) end -- (puts it on itself)
    if f then
        f(cx, tipY, size, loud, light, mode, ply, ox, oy)
    else
        local e = CustomById[style] or (style == "studio_try" and VS.StudioTry and VS.StudioTry.icon)
        if e then
            VS.DrawStudioIcon(e, cx, tipY, size, loud, light, mode or 2, ply, ox, oy, false, ppu)
        else
            VS.DrawTalkIcon(cx, tipY, size, loud, light, mode)
        end
    end
    if hat then pcall(VS.Xmas.Hat, style, cx, tipY, size, light, mode, ppu or ox == nil) end
end

-- Draws a typing icon in one of the styles or the owner's icons ("bubble" and unknown ones: VS.DrawTypingIcon). ply,
-- ox, oy, ppu as above, for the owner's icons only (they may be left out: Ghost World draws typing icons too).
function VS.DrawTypingStyle(style, cx, tipY, size, light, ply, ox, oy, ppu)
    local f = TYPING_DRAW[style]
    if f then return f(cx, tipY, size, light or 1) end
    local e = CustomById[style] or (style == "studio_try" and VS.StudioTry and VS.StudioTry.icon)
    if e then return VS.DrawStudioIcon(e, cx, tipY, size, 0, light or 1, 2, ply, ox, oy, true, ppu) end
    return VS.DrawTypingIcon(cx, tipY, size, light)
end

-- How many sound lines others see above a talking player at this loudness, and of how many (the microphone test in
-- !voice); nil for a style without sound lines. (An owner's icon without cl_studio_draw.lua shows the bubble: its lines.)
function VS.StyleLines(style, loud)
    if VS.STYLE_HAS_LINES[style] then return VS.SoundLines(loud), 3 end
    local e = CustomById[style]
    if e then
        if not VS.StudioDraw then return VS.SoundLines(loud), 3 end
        -- (1.24.0) the lines part of your voice mode now (whisper / normal / shout; normal where modes are off)
        return VS.StudioDraw.LinesShown(e, loud, GetGlobalBool("VoiceStudio_Modes", false) and MyMode or VS.MODE_NORMAL)
    end
    return nil
end

-- How high and how wide a style is for an icon of this size (kind "talk" / "type"), for the previews
local HIGH = {
    talk = { speaker = 0.76, mic = 0.9, bars = 0.9, classic = 0.9, megaphone = 0.6, avatar = 0.9, pixel = 0.72 },
    type = { dots = 0.42, keyboard = 0.66, pencil = 0.5, pill = 0.54, badge = 0.9 }
}
local WIDE = {
    talk = { bubble = BUBBLE_W, speaker = 0.72, mic = 0.9, bars = 0.9, classic = 0.9, megaphone = 0.8,
        wave = BUBBLE_W, avatar = 0.9, pixel = 0.98 },
    type = { bubble = BUBBLE_W, dots = 0.75, white = BUBBLE_W, keyboard = 1.2, pencil = 1.0, pill = 1.1, badge = 0.9 }
}
-- the owner's icon: the box of its parts (the Studio bubble's size while it waits for its pictures, or without
-- cl_studio_draw.lua: the bubble shows then). (1.24.0) The previews show it at normal voice, sized by that voice's
-- parts as they are drawn (SD.Fit; a typing icon: every part).
local function CustomBox(e, size)
    local SD = VS.StudioDraw
    local mode = SD and isfunction(SD.DrawMode) and SD.DrawMode(e, 2, e.kind == "type") or nil
    if not SD or SD.Waiting(e, mode) then return math.floor(size * BUBBLE_W), VS.TalkIconHeight(size) end
    local w, h = SD.Size(e, size, mode)
    return math.max(1, math.floor(w + 0.5)), math.max(1, math.floor(h + 0.5))
end
function VS.IconStyleHeight(kind, style, size)
    local e = CustomById[style]
    if e then
        local _, h = CustomBox(e, size)
        return h
    end
    local f = HIGH[kind] and HIGH[kind][style]
    if f then return math.floor(size * f) end
    return VS.TalkIconHeight(size)
end
function VS.IconStyleWidth(kind, style, size)
    local e = CustomById[style]
    if e then return (CustomBox(e, size)) end
    return math.floor(size * ((WIDE[kind] and WIDE[kind][style]) or BUBBLE_W))
end

--------------------------------------------------------------------------------
-- (1.29.0) THE SANTA HAT of the Christmas look (cl_menu.lua: VS.Xmas.On, for how long and who turns it off): on the
-- talking icons above heads, a red cone that hangs over to the right, a white band and a white ball, tilted over the
-- icon's top left corner. Made of shapes like the speaker, so it is sharp at any size. Its unit: 1 / 33 of the band's
-- length; its origin: the point of the icon's top edge it is tilted around.
--------------------------------------------------------------------------------
VS.Xmas = VS.Xmas or {}
do
    local RED, WHITE = {}, {}
    local TILT = math.rad(-14)
    local cs, sn = math.cos(TILT), math.sin(TILT)
    -- the drawing's points are x 0 - 44, y -1 - 22, the point it is tilted around at 16, 20
    local function Add(points, list)
        local out = {}
        for i, p in ipairs(points) do
            local x, y = p[1] - 16, p[2] - 20
            out[i] = { x * cs - y * sn, x * sn + y * cs }
        end
        AddShape(out, 0, list)
    end
    -- a point of a curve from a to c, bent towards b
    local function Curve(a, b, c, t)
        local u = 1 - t
        return { u * u * a[1] + 2 * u * t * b[1] + t * t * c[1], u * u * a[2] + 2 * u * t * b[2] + t * t * c[2] }
    end
    local STEPS = 7
    -- the cone up to its top, then its tip that hangs over: in pieces, as surface.DrawPoly only draws shapes without a
    -- corner that goes in
    local cone = {}
    for i = 0, STEPS do cone[#cone + 1] = Curve({ 3, 18 }, { 9, -1 }, { 26, 1 }, i / STEPS) end
    cone[#cone + 1] = { 30, 18 }
    Add(cone, RED)
    for i = 0, STEPS - 1 do
        local t1, t2 = i / STEPS, (i + 1) / STEPS
        local piece = { Curve({ 26, 1 }, { 37, 3 }, { 39, 13 }, t1), Curve({ 26, 1 }, { 37, 3 }, { 39, 13 }, t2) }
        if i < STEPS - 1 then piece[#piece + 1] = Curve({ 30, 18 }, { 31, 9 }, { 39, 13 }, t2) end
        piece[#piece + 1] = Curve({ 30, 18 }, { 31, 9 }, { 39, 13 }, t1)
        Add(piece, RED)
    end
    -- the band: a bar with round ends; the ball
    local band, ball = {}, {}
    for i = 0, 8 do
        local a = math.pi / 2 + math.pi * i / 8
        band[#band + 1] = { 3.75 + math.cos(a) * 3.75, 17.75 + math.sin(a) * 3.75 }
    end
    for i = 0, 8 do
        local a = -math.pi / 2 + math.pi * i / 8
        band[#band + 1] = { 29.25 + math.cos(a) * 3.75, 17.75 + math.sin(a) * 3.75 }
    end
    Add(band, WHITE)
    for i = 0, 15 do ball[#ball + 1] = { 39 + math.cos(math.pi * i / 8) * 4.6, 14 + math.sin(math.pi * i / 8) * 4.6 } end
    Add(ball, WHITE)

    -- how much lower it sits on a style whose top left corner is round or empty, in parts of the icon's width
    local LOWER = { speaker = 0.12, mic = 0.11, bars = 0.11, classic = 0.12, megaphone = 0.1, avatar = 0.11, pixel = 0.05 }

    -- On a talking icon of this style with its tail's tip at cx, tipY (as VS.DrawTalkStyle got them). ppu: above a head,
    -- pixels per game unit there, or true when that isn't known (an owner's icon then moves only across, as SD.DrawIcon has
    -- it); left out (General's picture of it) an owner's icon stays centred, as in the menus' tiles.
    function VS.Xmas.Hat(style, cx, tipY, size, light, mode, ppu)
        light = light or 1
        local x, y, u
        local e = CustomById[style]
        local SD = VS.StudioDraw
        if e and SD and isfunction(SD.HatAt) then
            -- the owner's icon: (1.29.1) where the hat rests on the parts that show in this voice mode, moved with its look
            local m = SD.DrawMode(e, mode, false)
            if not SD.Waiting(e, m) then
                local hx, hy, hu = SD.HatAt(e, m)
                if not hx then return end -- (nothing shows in this voice mode)
                local W, ax, ay = 2 * size, 0, 0
                if ppu then ax, ay = SD.At(e, m) end
                x, y, u = cx + (hx + ax) * W, tipY + hy * W + ay * (tonumber(ppu) or 0), hu * W
            end
        end
        if not x then
            if e then style = "bubble" end -- (it stands in for an icon whose pictures are on their way)
            local w = VS.IconStyleWidth("talk", style, size)
            x, y = cx - w / 2 + 0.177 * w, tipY - VS.IconStyleHeight("talk", style, size) + (LOWER[style] or 0) * w
            u = math.min(0.66 * size, 0.62 * w) / 33
        end
        draw.NoTexture()
        surface.SetDrawColor(220 * light, 55 * light, 55 * light, 255)
        DrawShapes(RED, x, y, u)
        surface.SetDrawColor(255 * light, 255 * light, 255 * light, 255)
        DrawShapes(WHITE, x, y, u)
    end
end

-- A small table of tiles to pick a style, each one showing it moving (like above a head) with its name under it: the
-- styles, then the owner's custom icons of this kind (General -> CUSTOM ICONS). At most 3 rows show, more scroll inside
-- it (1.21.0). opts.kind "talk" / "type"; opts.get() -> the picked id ("" = the server's); opts.set(id); opts.raw(), if
-- given -> the value as it is kept (a convar: a custom icon with its picture, see VS.PickValue); opts.server: a first
-- tile "Server's choice" that shows the server's style; opts.names(id) -> a style's name (a custom icon has its own).
-- (1.23.0) opts.hideBlocked (!voice): no tile for an icon the admins blocked for players. opts.toggle (General's "Icons
-- players can pick"): every tile is an on / off for players, its icon kept as blockId (styleId is the pick tiles'):
-- opts.blocked(id) -> blocked (the icon dimmed, a red "Blocked" mark); a click calls opts.set(id); opts.get() gives
-- false there (no tile is picked).
-- The panel's height follows its width. The tiles are made again when the custom icons change. Only called while a
-- menu is open (VS.UI is there then).
local PREVIEW_BG = Color(13, 16, 22)
local PICKED_TEXT = Color(10, 14, 20)
local BLOCKED_SHADE, BLOCKED_TEXT = Color(13, 16, 22, 190), Color(255, 255, 255)
VS.PICKER_ROWS = 3
function VS.IconStylePicker(parent, opts)
    local UI = VS.UI
    local C, S, H = UI.C, UI.S, UI.H
    local p = vgui.Create("DPanel", parent)
    p.Paint = function() end
    p.tiles = {}
    -- the tiles are in here, and scroll when there are more than 3 rows (the mouse wheel goes on to the menu at its end)
    local scroll = vgui.Create("DScrollPanel", p)
    p.scroll = scroll
    local function Name(id)
        local e = VS.CustomIcon(id)
        if e then return e.name end
        return opts.names(id)
    end
    local function Tile(i, id)
        local b = vgui.Create("DButton", scroll)
        b:SetText("")
        if opts.toggle then b.blockId = id else b.styleId = id end
        b.picker = p
        b:SetTooltip(Name(id))
        b.Paint = function(s, w, h)
            local picked = opts.get() == id
            local blocked = opts.toggle and opts.blocked(id)
            draw.RoundedBox(S(8), 0, 0, w, h, picked and C.accent or (s:IsHovered() and C.btnHover or C.btn))
            local m = S(4)
            local ih = w - m * 2
            draw.RoundedBox(S(6), m, m, ih, ih, PREVIEW_BG)
            local style = id
            if id == "" then style = (opts.kind == "talk") and VS.ServerTalkStyle() or VS.ServerTypingStyle() end
            -- as big as fits: 60 % of the square, and not wider than it
            local wide = math.max(0.1, VS.IconStyleWidth(opts.kind, style, 100) / 100)
            local size = math.max(8, math.floor(math.min(ih * 0.6, (ih - S(10)) / wide)))
            local tip = math.floor(m + (ih + VS.IconStyleHeight(opts.kind, style, size)) / 2)
            if opts.kind == "talk" then
                VS.DrawTalkStyle(style, w / 2, tip, size, 0.5 + 0.5 * math.sin(RealTime() * 2.5 + i), 1, 2, LocalPlayer(), s:LocalToScreen(0, 0))
            else
                VS.DrawTypingStyle(style, w / 2, tip, size, 1, LocalPlayer(), s:LocalToScreen(0, 0))
            end
            -- (1.23.0) blocked for players: the icon dimmed, a red "Blocked" mark at the bottom of its square
            if blocked then
                draw.RoundedBox(S(6), m, m, ih, ih, BLOCKED_SHADE)
                local bh = H("VS_Bdg") + S(4)
                local bw = math.min(ih - S(4), UI.TextW("VS_Bdg", "Blocked") + S(12))
                local by = m + ih - bh - S(4)
                draw.RoundedBox(S(4), math.floor((w - bw) / 2), by, bw, bh, C.red)
                draw.SimpleText(UI.FitText("Blocked", "VS_Bdg", bw - S(4)), "VS_Bdg", w / 2, by + bh / 2, BLOCKED_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            -- the name, on two lines when it is long (other languages), shortened only past that
            if s.nameW ~= w then
                s.nameW = w
                s.nameLines = UI.Wrap(Name(id), "VS_Bdg", w - S(8))
            end
            local col = picked and PICKED_TEXT or (blocked and C.dim or C.text)
            for k = 1, math.min(2, #s.nameLines) do
                local line = s.nameLines[k]
                if k == 2 and #s.nameLines > 2 then line = UI.FitText(line .. " " .. table.concat(s.nameLines, " ", 3), "VS_Bdg", w - S(8)) end
                draw.SimpleText(UI.FitText(line, "VS_Bdg", w - S(8)), "VS_Bdg", w / 2, m + ih + S(3) + (k - 1) * H("VS_Bdg"), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        end
        b.DoClick = function()
            -- nothing to do only when what is kept is already this tile's value: Server's choice also clears a pick this
            -- game no longer knows (it would come back with its number), and a custom icon typed in the console as a
            -- plain number is kept with its picture after a click (opts.raw() = what is kept)
            if opts.get() == id and (not opts.raw or opts.raw() == VS.PickValue(id)) then return end
            UI.Click()
            opts.set(id)
        end
        return b
    end
    -- the tiles: Server's choice, the styles, then the custom icons that fit this kind
    local function Build()
        for _, b in ipairs(p.tiles) do
            if IsValid(b) then b:Remove() end
        end
        p.tiles = {}
        p.version = VS.CustomIconsVersion
        p.pickKey = false -- (the picked tile is brought into view again)
        local ids = {}
        if opts.server then ids[1] = "" end
        for _, s in ipairs((opts.kind == "talk") and VS.TALK_STYLES or VS.TYPING_STYLES) do ids[#ids + 1] = s end
        for _, e in ipairs(VS.CustomIcons) do
            if e.kind == "both" or e.kind == opts.kind then ids[#ids + 1] = e.id end
        end
        -- (1.23.0) !voice: no tile for an icon the admins blocked for players
        for k = #ids, 1, -1 do
            if opts.hideBlocked and VS.IconBlocked(ids[k], opts.kind) then table.remove(ids, k) end
        end
        for i, id in ipairs(ids) do p.tiles[i] = Tile(i, id) end
        p:InvalidateLayout()
        if IsValid(parent) then parent:InvalidateLayout() end -- (the row around it grows or shrinks with it)
    end
    Build()
    -- the owner added or removed a custom icon: the tiles again
    p.Think = function(s)
        if s.version ~= VS.CustomIconsVersion then Build() end
    end
    p.PerformLayout = function(s, w)
        local tw, gap = S(100), S(8)
        local th = tw + S(3) + H("VS_Bdg") * 2 + S(6)
        local function PerRow(room) return math.max(1, math.floor((room + gap) / (tw + gap))) end
        local perRow = PerRow(w)
        local rows = math.ceil(#s.tiles / perRow)
        if rows > VS.PICKER_ROWS then
            -- they scroll: room for the scrollbar on the right
            perRow = PerRow(w - S(18))
            rows = math.ceil(#s.tiles / perRow)
        end
        for i, b in ipairs(s.tiles) do
            local r, c = math.floor((i - 1) / perRow), (i - 1) % perRow
            b:SetSize(tw, th)
            b:SetPos(c * (tw + gap), r * (th + gap))
        end
        local shown = math.Clamp(rows, 1, VS.PICKER_ROWS)
        local want = shown * th + (shown - 1) * gap
        s.rows, s.shownRows = rows, shown
        scroll:SetSize(w, want)
        scroll:InvalidateLayout()
        -- the picked tile in view when the tiles are made or the width changes (never while the player scrolls): a
        -- pick in the 4th row or lower would look as if it was lost
        local key = w .. "/" .. #s.tiles
        if s.pickKey ~= key then
            s.pickKey = key
            local bar = scroll:GetVBar()
            if rows > VS.PICKER_ROWS and IsValid(bar) then
                local cur = opts.get()
                for k, b in ipairs(s.tiles) do
                    if b.styleId == cur then
                        scroll:InvalidateLayout(true) -- (the scrollbar knows how far it goes)
                        bar:SetScroll(math.max(0, math.floor((k - 1) / perRow) - (VS.PICKER_ROWS - 1)) * (th + gap))
                        break
                    end
                end
            end
        end
        if s:GetTall() ~= want then s:SetTall(want) end
    end
    return p
end

-- Can this player have an icon now (alive, in the game, and you see their model)? Yourself only in third person,
-- and only if you want to see your own (!voice). (1.26.2, the third review) Not the player you watch in first person
-- (TTT's spectator, Ghost World): the camera is in their head and their model isn't drawn; their icon showed at the
-- screen's top when they looked up, and a look placed down landed in the middle of the screen. try: (1.30.1) the Icon
-- Studio's "Try it in game": yourself also if you don't want to see your own
local function CanHaveIcon(ply, me, try)
    if ply == me then
        if not (me:ShouldDrawLocalPlayer() and (try or VS.CvarOwnIcon:GetBool())) then return false end
    elseif ply:IsDormant() or (me:GetObserverMode() == OBS_MODE_IN_EYE and me:GetObserverTarget() == ply) then
        return false
    end
    return ply:Alive() and ply:GetObserverMode() == OBS_MODE_NONE and ply:Team() ~= TEAM_SPECTATOR
end

-- (1.31.0) AN INVISIBLE PLAYER HAS NO ICON: one an admin cloaked (ULX's !cloak), a traitor with a cloaking device or the Dead
-- Ringer, Slender while he hides. They are heard as before, but an icon in the air would show everyone where they stand.
-- Looked at for the few who talk or type (LookForIcons), and by the Icon Studio's test (Try.Hides). Invisible is:
--   not drawn at all: SetNoDraw, or a gamemode or an addon stops the game from drawing them (NotDrawn, below). Not one who is
--   knocked down: their ragdoll lies there in plain sight (Zombie Survival, Extreme Football Throwdown);
--   a cloak's material, by a word in its name (ULX: models/effects/vol_light001, the TTT cloaks: sprites/heatwave);
--   almost see-through, under 40 of 255. Not in the normal render mode: there the game draws them solid whatever that number
--   says, and TTT Classic's cloak leaves it at 3 after it is off (a traitor would be known by the missing icon);
--   render mode "none", unless another body is on them, which you do see (Zombie Survival's zombies, the pill packs' monsters:
--   an entity parented to a player who isn't drawn).
local Unseen, NotDrawn, Watch
do
    local CLOAKS = { "vol_light", "heatwave", "invis", "cloak" }
    local Cloak = {} -- [material] = is it a cloak's?
    -- (their own ragdoll, kept where they are; the one the Dead Ringer leaves is no player's)
    local function KnockedDown(ply)
        local rag = ply:GetRagdollEntity()
        return IsValid(rag) and not rag:GetNoDraw() and rag:GetPos():DistToSqr(ply:GetPos()) < 100 * 100
    end
    function Unseen(ply)
        if ply:GetNoDraw() and not KnockedDown(ply) then return true end
        local mat = ply:GetMaterial() or ""
        if mat ~= "" then
            if Cloak[mat] == nil then
                Cloak[mat] = false
                local low = string.lower(mat)
                for _, word in ipairs(CLOAKS) do
                    if string.find(low, word, 1, true) then Cloak[mat] = true end
                end
            end
            if Cloak[mat] then return true end
        end
        local mode = ply:GetRenderMode()
        if mode == RENDERMODE_NORMAL then return false end
        if mode ~= RENDERMODE_NONE then return ply:GetColor().a < 40 end
        for _, e in ipairs(ply:GetChildren()) do
            -- (12 units: a body, not a hat)
            if IsValid(e) and not e:IsWeapon() and not e:GetNoDraw() and e:GetRenderMode() ~= RENDERMODE_NONE and (e:GetModelRadius() or 0) >= 12 then return false end
        end
        return true
    end

    -- WHOM THE GAME IS STOPPED FROM DRAWING: a yes in the hook PrePlayerDraw (Among Us while its lights are out, Homicide's
    -- smoke, a wraith in Zombie Survival), and PostPlayerDraw isn't called then, so both are watched. (1.30.1, the outside
    -- review) For the Icon Studio's test, hence the name. (1.31.0, the outside review) Also while somebody you could see an icon
    -- over talks or types, and 10 seconds longer, so that not every word starts it again; and only where something can stop the
    -- game. Only with ULib: its priorities put these two before everyone else's. Without them another addon's answer after the
    -- drawing would make a player in plain sight look hidden.
    local NAME = "VoiceStudio_StudioTry"
    local Stopped = {} -- [player] = true: the game began to draw them and was stopped
    -- Asked for each icon in every frame (the players are drawn before the screen, so it is right for this very frame): the icon
    -- comes and goes with the body, also where an addon skips far players behind cover (Draconic Base's culling)
    function NotDrawn(ply)
        return Stopped[ply] ~= nil and not KnockedDown(ply)
    end
    local watching = false
    local spoke = -100 -- when somebody last talked or typed
    local function CanStop()
        local own, base = (GAMEMODE or {}).PrePlayerDraw, gamemode.Get("base")
        if own and own ~= (base and base.PrePlayerDraw) then return true end -- (the base gamemode's does nothing)
        for name in pairs(hook.GetTable().PrePlayerDraw or {}) do
            if name ~= NAME then return true end
        end
        return false
    end
    -- (at every look) try: the Icon Studio's, or nil; busy: somebody talks or types now
    function Watch(try, busy)
        if busy then spoke = RealTime() end
        local on = HOOK_MONITOR_HIGH ~= nil and (try ~= nil or RealTime() - spoke < 10 and CanStop())
        if on == watching then return end
        watching, Stopped = on, {}
        if on then
            hook.Add("PrePlayerDraw", NAME, function(ply) Stopped[ply] = true end, HOOK_MONITOR_HIGH)
            hook.Add("PostPlayerDraw", NAME, function(ply) Stopped[ply] = nil end, HOOK_MONITOR_HIGH)
        else
            hook.Remove("PrePlayerDraw", NAME)
            hook.Remove("PostPlayerDraw", NAME)
        end
    end
end

-- Player:IsSpeaking() doesn't work for yourself: MeTalking does
local function IsTalking(ply, me)
    if ply == me then return MeTalking end
    return ply:IsSpeaking()
end

-- Where the icon goes: above the model's head bone, so it moves with the model (running, crouching, jumping,
-- leaning). Models without that bone, or before the game has placed the bones: above the eyes.
local ABOVE_BONE = Vector(0, 0, 15)

-- (1.29.4) HOW HIGH ABOVE THE HEAD BONE: read from the model. Up to 1.29.3 it was 15 units on every model, right for TTT's
-- (their head ends 9.5 over the bone). Half-Life 2's people end at 7, and cartoon heads, tall hats and big hair at 15 to
-- 55: there the icon sat inside the head (100 of the 393 player models looked at). Now the tail's tip is 5.5 units over
-- the top of the head. That top is the highest point of the model's mesh that hangs on the head bone or on a
-- bone under it (hair, ears, a hat); a part the player doesn't wear (a body group) doesn't count. It comes from the
-- model's own files: .mdl (the bones and the body groups) and .vvd (the points of the mesh). The model's hitboxes don't
-- help: they say 8.7 for nearly every model. Each model is read once a map, when a player with it first shows an icon, at
-- most half a millisecond a frame: nothing at join, nothing for players who stay quiet. Until it is read, and for a model
-- that can't be read, it is 15 as before. A model with nothing on its head bone (the game's own zombine): the top of all
-- of it. A model without the head bone: the same, over the feet.
-- (1.30.1; the owner: "there are still some models which are not moving with a head") THE ICON MOVES AND LEANS WITH THE HEAD.
-- Up to 1.30.0 it was straight over the head bone, so it stayed behind where a tall head leaned, and where the head is no
-- part of the head bone: the wooden log man (tungtungtungsahur) is one piece on the chest's bone, and leans when it runs.
-- Now the point the icon is over (at) is the middle of the head's upper half, kept in the bone's own place, so it goes where
-- that bone goes and turns with it. In 393 of the 398 player models looked at that is the head bone; in the others, with
-- nothing on it or without one, it is the bone that carries most of the model's top 12 units.
VS.Head = VS.Head or { read = {} } -- read: [model] = what was read (kept when this file runs again during a map)
for mdl, was in pairs(VS.Head.read) do
    if not was.at and not was.why then VS.Head.read[mdl] = nil end -- (read by a file from before 1.30.1: again)
end
do
    local HEAD_BONE = "ValveBiped.Bip01_Head1"
    local GAP, LOW, HIGH = 5.5, 3, 90 -- units: the tip over the head's top, and the lowest and highest top believed
    local HIGHEST = 250 -- the same over the feet, for a model without the head bone
    local STEP, BLOCK = 0.0005, 256 -- seconds a frame, and the points read at once
    local TOPMOST = 12 -- (1.30.1) units: the part of a model that counts as its top, to find the bone that carries it
    local Head = VS.Head
    local BoneOf = {} -- [model] = the head bone's number, or false
    local Queue, Asked, StopAt = {}, {}, 0 -- the models to read, one after the other
    local byte = string.byte

    -- a whole number and a number with a fraction, as the game's files hold them (4 bytes from byte o, 0 = the first)
    local function Int(s, o)
        local a, b, c, d = byte(s, o + 1, o + 4)
        if not d then error("the file is too short", 0) end
        local v = a + b * 256 + c * 65536 + d * 16777216
        return (d < 128) and v or v - 4294967296
    end
    local function Float(s, o)
        local a, b, c, d = byte(s, o + 1, o + 4)
        if not d then error("the file is too short", 0) end
        local e = d % 128 * 2 + math.floor(c / 128)
        if e == 0 or e == 255 then return 0 end -- (0, and what is no number)
        local v = (1 + (c % 128 * 65536 + b * 256 + a) / 8388608) * 2 ^ (e - 127)
        return (d < 128) and v or -v
    end
    -- n bytes of an open file from byte at; most: more than that can't be right (a broken file)
    local function Bytes(f, at, n, most)
        if n < 0 or n > most or at < 0 then error("numbers that can't be right", 0) end
        if n == 0 then return "" end
        f:Seek(at)
        local s = f:Read(n)
        if not s or #s < n then error("the file is too short", 0) end
        return s
    end
    local function Pause()
        if SysTime() >= StopAt then coroutine.yield() end
    end
    -- (1.30.1) the point at byte o counts in list[k] = { how many, the sum of their x, of their y }
    local function Count(list, k, s, o)
        local c = list[k]
        if not c then
            c = { 0, 0, 0 }
            list[k] = c
        end
        c[1], c[2], c[3] = c[1] + 1, c[2] + Float(s, o + 16), c[3] + Float(s, o + 20)
    end
    -- the highest of n points (48 bytes each) that hang on a bone in under (nil = all of them), or top if that is higher.
    -- slices: (1.30.1) where the points in each unit of height are (Count)
    local function Highest(s, n, under, top, slices)
        for o = 0, (n - 1) * 48, 48 do
            if not under or under[byte(s, o + 13)] then
                local z = Float(s, o + 24)
                if z > top then top = z end
                Count(slices, math.floor(z), s, o)
            end
        end
        return top
    end

    -- One model, in steps (a coroutine; files: closed by Step). Gives { z = the head bone's height in the model's own
    -- pose, fixed = the head's top over it in the parts every player has, parts = the body groups with a choice: { id =
    -- the group, [choice] = the top }, at = (1.30.1) what the icon moves with: { bone = its number, high = its height in
    -- that pose, x, y, z = the spot at the feet's height under the head's middle in the bone's own place, ux, uy, uz = one
    -- unit up from there, see = only where that isn't the head bone: how high the spot is that must be in sight } }.
    local function ReadModel(mdl, bone, files)
        local f = file.Open(mdl, "rb", "GAME")
        if not f then error("its .mdl isn't there", 0) end
        files[1] = f
        local h = Bytes(f, 0, 240, 240)
        if string.sub(h, 1, 4) ~= "IDST" then error("not a model file", 0) end
        local under, z0 = nil, 0
        local n, at = Int(h, 156), Int(h, 160)
        local b = Bytes(f, at, n * 216, 216 * 512) -- its bones
        -- the file holds the way from the pose to a bone (a turn and a move): its number k (0 - 11)
        local function Way(i, k) return Float(b, i * 216 + 96 + k * 4) end
        -- turned round: how high that bone is in the pose
        local function BoneHigh(i) return -(Way(i, 2) * Way(i, 3) + Way(i, 6) * Way(i, 7) + Way(i, 10) * Way(i, 11)) end
        if bone then
            local me = bone * 216
            -- (the file's bone has to be the one the game named)
            if string.lower(Bytes(f, at + me + Int(b, me), #HEAD_BONE, 64)) ~= string.lower(HEAD_BONE) then error("other bones than in the game", 0) end
            under = {}
            for i = 0, n - 1 do
                local p, steps = i, 0
                while p >= 0 and p ~= bone and steps < n do p, steps = Int(b, p * 216 + 4), steps + 1 end
                under[i] = p == bone
            end
            z0 = BoneHigh(bone)
        end
        -- the body groups' choices: which points are theirs
        n, at = Int(h, 232), Int(h, 236)
        local parts, groups = {}, Bytes(f, at, n * 16, 16 * 64)
        for i = 0, n - 1 do
            local many, list = Int(groups, i * 16 + 4), {}
            local m = Bytes(f, at + i * 16 + Int(groups, i * 16 + 12), many * 148, 148 * 512)
            for j = 0, many - 1 do list[j] = { from = Int(m, j * 148 + 84) / 48, n = Int(m, j * 148 + 80) } end
            parts[i + 1] = { id = i, many = many, list = list }
        end
        Pause()
        f = file.Open(string.sub(mdl, 1, -5) .. ".vvd", "rb", "GAME")
        if not f then error("its .vvd isn't there", 0) end
        files[2] = f
        h = Bytes(f, 0, 64, 64)
        if string.sub(h, 1, 4) ~= "IDSV" then error("not a mesh file", 0) end
        -- in some models the file has the points in pieces of another order (its fixups): { from, where in the file, n }
        local pieces, fixes, data = { { 0, 0, Int(h, 16) } }, Int(h, 48), Int(h, 56)
        if fixes > 0 then
            local t, from = Bytes(f, Int(h, 52), fixes * 12, 12 * 8192), 0
            pieces = {}
            for i = 0, fixes - 1 do
                local many = Int(t, i * 12 + 8)
                pieces[i + 1] = { from, Int(t, i * 12 + 4), many }
                from = from + many
            end
        end
        local out = { z = z0 }
        -- the points of one choice, some at a time: each(s, how many)
        local function Walk(c, each)
            for _, p in ipairs(pieces) do
                local a, last = math.max(c.from, p[1]), math.min(c.from + c.n, p[1] + p[3])
                while a < last do
                    local some = math.min(BLOCK, last - a)
                    each(Bytes(f, data + (p[2] + a - p[1]) * 48, some * 48, BLOCK * 48), some)
                    a = a + some
                    Pause()
                end
            end
        end
        local slices = {} -- (Highest's)
        -- the top of every part, of its points on a bone in which (nil: of all its points); gives if there was any
        local function Tops(which)
            for _, part in ipairs(parts) do
                local tops = { id = part.id }
                for j = 0, part.many - 1 do
                    local top = -math.huge
                    Walk(part.list[j], function(s, some) top = Highest(s, some, which, top, slices) end)
                    if top > -math.huge then
                        tops[j] = top - z0
                        if part.many == 1 then out.fixed = math.max(out.fixed or tops[j], tops[j]) else tops.any = true end
                    end
                end
                if tops.any then
                    out.parts = out.parts or {}
                    out.parts[#out.parts + 1] = tops
                end
            end
            return out.fixed or out.parts
        end
        local own = under and Tops(under)
        if not own and not Tops(nil) then error("there are no points in it", 0) end
        -- (1.30.1) what the icon moves with: how high the top is, and the middle of what is there
        local top = out.fixed
        for _, p in ipairs(not top and out.parts or {}) do
            for j, t in pairs(p) do
                if isnumber(j) and (not top or t > top) then top = t end
            end
        end
        local on, mid = bone, { 0, 0, 0 }
        if own then -- the upper half of the head
            for k, c in pairs(slices) do
                if k >= math.floor(z0 + top / 2) and k <= z0 + top then
                    for i = 1, 3 do mid[i] = mid[i] + c[i] end
                end
            end
        else -- nothing hangs on a head bone: the bone that carries most of the top
            local carry = {}
            for _, part in ipairs(parts) do
                for j = 0, part.many - 1 do
                    Walk(part.list[j], function(s, some)
                        for o = 0, (some - 1) * 48, 48 do
                            if Float(s, o + 24) > z0 + top - TOPMOST then Count(carry, byte(s, o + 13), s, o) end
                        end
                    end)
                end
            end
            for k, c in pairs(carry) do
                if c[1] > mid[1] then on, mid = k, c end
            end
        end
        if on and mid[1] > 0 and on * 216 < #b then
            local x, y = mid[2] / mid[1], mid[3] / mid[1]
            out.at = { bone = on, high = BoneHigh(on), see = not own and z0 + (bone and ABOVE_BONE.z or 64 + ABOVE_HEAD.z) or nil,
                x = Way(on, 0) * x + Way(on, 1) * y + Way(on, 3), y = Way(on, 4) * x + Way(on, 5) * y + Way(on, 7),
                z = Way(on, 8) * x + Way(on, 9) * y + Way(on, 11), ux = Way(on, 2), uy = Way(on, 6), uz = Way(on, 10) }
        end
        return out
    end

    -- a step of the model that is being read; one that can't be read keeps why (voice_studio_debug)
    hook.Add("Think", "VoiceStudio_HeadRead", function()
        local job = Queue[1]
        if not job then return end
        job.co = job.co or coroutine.create(ReadModel)
        StopAt = SysTime() + STEP
        local ok, out = coroutine.resume(job.co, job.mdl, job.bone, job.files)
        if coroutine.status(job.co) ~= "dead" then return end
        for _, f in ipairs(job.files) do f:Close() end
        Head.read[job.mdl] = ok and out or { why = tostring(out) }
        table.remove(Queue, 1)
    end)

    -- How far over ent's head bone the tail's tip goes, in game units, then the head bone's number (false = the model has
    -- none: then it is how far over the feet) and what was read of its model (nil: not yet). ent: a player, or any entity
    -- with a player's model (for other addons that draw one, as Ghost World: VoiceStudio.Head.Lift(ent)).
    function Head.Lift(ent)
        local mdl = ent:GetModel() or ""
        local bone = BoneOf[mdl]
        if bone == nil then
            bone = ent:LookupBone(HEAD_BONE) or false
            BoneOf[mdl] = bone
        end
        local was = Head.read[mdl]
        if not was then
            if not Asked[mdl] and mdl ~= "" then
                Asked[mdl] = true
                Queue[#Queue + 1] = { mdl = mdl, bone = bone, files = {} }
            end
            return bone and ABOVE_BONE.z or nil, bone, nil
        end
        local top = was.fixed
        if was.parts then
            for _, p in ipairs(was.parts) do
                local t = p[ent:GetBodygroup(p.id)]
                if t and (not top or t > top) then top = t end
            end
        end
        if not top then return bone and ABOVE_BONE.z or nil, bone, was end
        return math.Clamp(top, LOW, bone and HIGH or HIGHEST) * ent:GetModelScale() + GAP, bone, was
    end

    -- Is this bone's place its real one? (Right at the feet means the game hasn't placed the bones yet; a very small model's
    -- head is near them too, and the one bone of a thing is always there.) high: how high it is in the model's own pose, nil:
    -- not known
    function Head.Placed(ent, pos, high)
        local h = high and math.abs(high * ent:GetModelScale()) or 40
        if not pos or h < 2 then return pos ~= nil end
        local near = math.Clamp(h / 2, 1, 20)
        return pos:DistToSqr(ent:GetPos()) > near * near
    end

    -- (1.30.1) The tail's tip lift units (Head.Lift's) over the head bone, or the feet, in the model's own pose, there where the
    -- bone that carries the head took it; then the spot that must be in sight (IconPoint below). nil: no such bone yet
    local STILL, OVER_TOP = Angle(0, 0, 0), Vector(0, 0, GAP)
    function Head.Point(ent, was, lift)
        local at = was.at
        local pos, ang = ent:GetBonePosition(at.bone)
        if not ang or not Head.Placed(ent, pos, at.high) then return nil end
        local scale = ent:GetModelScale()
        local function On(z)
            return (LocalToWorld(Vector((at.x + at.ux * z) * scale, (at.y + at.uy * z) * scale, (at.z + at.uz * z) * scale), STILL, pos, ang))
        end
        local top = was.z + (lift - GAP) / math.max(0.01, scale)
        local tip, see = On(top) + OVER_TOP, pos + ABOVE_BONE
        if at.see then
            -- (the outside review) straight over the player's own middle: these bodies lean far out of it, and at a wall that
            -- spot would be inside the wall (no icon) or behind a thin door (an icon for those on the other side)
            local feet = ent:GetPos()
            see = On(math.min(at.see, top))
            see.x, see.y = feet.x, feet.y
        end
        return tip, see
    end

    -- for voice_studio_debug (cl_voice.lua)
    function Head.Text(ply)
        local lift, bone, was = Head.Lift(ply)
        local where = lift and string.format("%.1f units over its %s", lift, bone and "head bone" or "feet") or "over its eyes"
        local with = was and was.at and ", moves with " .. tostring(ply:GetBoneName(was.at.bone)) or ""
        return " | icon: " .. where .. ((not was) and " (its model isn't read yet)" or was.why and (" (its model can't be read: " .. was.why .. ")") or (" (read from its model" .. with .. ")"))
    end
end

-- Straight over the head bone (or the eyes): how it was on every model up to 1.30.0, and still is until a model is read, and
-- for one that can't be read. As IconPoint.
local function IconStraight(ply, a, bone, was)
    local player = ply:IsPlayer()
    local eyes = player and ply:EyePos() or ply:GetPos() + Vector(0, 0, 64) -- (the Icon Studio's copy of you has no eyes)
    if a.lift then
        if bone then
            local pos = ply:GetBonePosition(bone)
            if VS.Head.Placed(ply, pos, was and was.z) then return pos + Vector(0, 0, a.lift), pos + ABOVE_BONE end
        else
            -- from the eyes, so it goes down with a crouching player too. (The outside review) A cat or a dog has a person's eye
            -- heights: crouching took more off than it is tall, and the icon went into the ground. So never lower than over its
            -- top while it stands, or, where that is lower, where the icon was up to 1.29.3.
            local z = math.max(eyes.z + a.lift - (player and ply:GetViewOffset().z or 64), math.min(ply:GetPos().z + a.lift, eyes.z + ABOVE_HEAD.z))
            return Vector(eyes.x, eyes.y, z), eyes + ABOVE_HEAD
        end
    end
    local over = eyes + ABOVE_HEAD
    return over, over
end

-- a: this head's Anim entry; dt: the frame's time. The icon glides to a new height (its model was read after the icon
-- came, another hat). Gives where the tail's tip goes, and the spot that must be in sight for the icon to show. That one
-- stays where it was up to 1.29.3 (15 over the head bone) on every model: over a tall hat the tip is up to 95 units over
-- it, and would show players who stand behind a wall. ply: a player, or (1.30.1) the Icon Studio's copy of you.
local function IconPoint(ply, a, dt)
    local lift, bone, was = VS.Head.Lift(ply)
    local at = was and was.at
    if a.lift and lift and a.over == bone then
        a.lift = math.Approach(a.lift, lift, dt * math.max(15, math.abs(lift - a.lift) * 8))
        a.on = at and math.Approach(a.on or 0, 1, dt * 4) or 0
    else -- (a new icon, or another kind of model: at once)
        a.lift, a.over, a.on = lift, bone, at and 1 or 0
    end
    if lift and at and a.on > 0 then
        local tip, see = VS.Head.Point(ply, was, a.lift)
        if tip then
            if a.on < 1 then tip = LerpVector(a.on, IconStraight(ply, a, bone, was), tip) end -- (its model was just read)
            return tip, see
        end
    end
    return IconStraight(ply, a, bone, was)
end

-- "Icons darker in dark places": how much light falls on the player (0.15 - 1), looked up 4 times a second.
-- (1.27.3) tip given (a ghost's icon, VS.DrawHeadIcon): the light at its head, the head bone under the tip
local Light = {} -- [player] = { v = 0.15 - 1, at = RealTime() }
local UP = Vector(0, 0, 1)

local function LightOf(ply, tip)
    local now = RealTime()
    local c = Light[ply]
    if c and now - c.at < 0.25 then return c.v end
    local v = 1
    local ok, col = pcall(render.ComputeLighting, tip and (tip - ABOVE_BONE) or ply:WorldSpaceCenter(), UP)
    if ok and col then
        v = math.Clamp((math.max(col.x, col.y, col.z) - 0.02) / 0.35, 0.15, 1)
    end
    if c then
        c.v, c.at = v, now
    else
        Light[ply] = { v = v, at = now }
    end
    return v
end

-- [player] = { fade 0-1, loud 0-1, kind "talk" / "type" }: the icon grows in when someone starts talking or
-- typing and fades out when they stop, and its loudness changes smoothly. Talking wins over typing.
local Anim = {}
-- (1.27.3) the same for the ghosts another addon asks for (VS.DrawHeadIcon, Ghost World), apart from the living heads
-- LookForIcons finds; also frame (the frame it last moved on) and at (when it was last asked for)
local Heads = {}

-- Who may have a bubble now ([player] = "talk" or "type"), and in Shown the players the drawing looks at: those, and the
-- ones whose bubble still fades out, in the game's order of players. Looked up 10 times a second, not in every frame:
-- most players are quiet most of the time, and a bubble grows in anyway. (LAG CHECK on 2026-11-08: a look at every
-- player in every frame was 9.2 of Voice Studio's 11.9 ms a second in a player's game.)
local Wanted, Shown = {}, {}
local IconsDim, ModesOn = true, false

-- THE ICON STUDIO'S "TRY IT IN GAME" on this screen. (1.30.1; the owner, alive in Trash Compactor with three bots in sight:
-- "Why I can't see the test?! It should be possible everywhere.") Every head you see gets the icon being made, in every
-- gamemode, alive or dead, in a round too, whatever your own icon settings are. Up to 1.30.0 a try was refused or stopped
-- while you played a round, and went only on heads that showed an icon anyway in a gamemode whose rounds this can't see.
-- Where no head is near, a copy of you stands in front of you (TRY'S COPY below).
local Try = {}
do
    -- The one thing it leaves out: a player the game hides. One that isn't drawn (the player inside a Prop Hunt prop, someone
    -- with a cloak), or whose model is a thing (none of a body's bones: Prop Hunt, a disguise). An icon would hang over nothing
    -- you can see, and show where they hide. shows: they talk or type now, and that icon shows them anyway. (The outside
    -- review) Nor, while you play it yourself, anybody in Guess Who: its hiders walk among bots that look just like them.
    local BODY = { "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Pelvis" }
    local AMONG_BOTS = { guesswho = true }
    function Try.Hides(ply, shows)
        if AMONG_BOTS[engine.ActiveGamemode()] and LocalPlayer():Alive() then return true end
        if Unseen(ply) then return true end -- (1.31.0: the same for the icons players see)
        if shows then return false end
        for _, b in ipairs(BODY) do
            if ply:LookupBone(b) then return false end
        end
        return true
    end

    -- (1.30.2; the owner: "it looked like it just wasn't working, it was hard to figure out what it was all about") Who has no icon
    -- in plain sight, for the sign (cl_studio_menu.lua): "others" (Guess Who while you play it: nobody but you gets it), "props"
    -- (Prop Hunt) or nil. Only what the gamemode is like, never that somebody hidden is near.
    function VS.StudioTryLeaves()
        local gm = engine.ActiveGamemode()
        if AMONG_BOTS[gm] then return LocalPlayer():Alive() and "others" or nil end
        local start = VS.Presets[gm]
        return start and start.talkIcons == false and "props" or nil
    end

    -- (for a cl_studio_menu.lua from before 1.30.1, while an upload is on its way)
    function VS.StudioTryAllowed() return true end
    function VS.StudioTryEveryHead() return true end
end

local function LookForIcons()
    VS.SendMyIcons() -- (1.21.0) this player's own icons, when they changed and the server lets players pick
    for p in pairs(Wanted) do Wanted[p] = nil end
    local n = 0
    local talkOn, typeOn = GetGlobalBool("VoiceStudio_Icons", false), GetGlobalBool("VoiceStudio_Typing", false)
    IconsDim, ModesOn = GetGlobalBool("VoiceStudio_IconsDim", true), GetGlobalBool("VoiceStudio_Modes", false)
    local try = VS.StudioTry
    -- (1.22.0) a try that ran out: its icons on silent heads go at once (below), not fading out in the normal look
    local tryEnded = try ~= nil and RealTime() > try.untilT
    if tryEnded then
        try, VS.StudioTry = nil, nil
        for p in pairs(Heads) do Heads[p] = nil end -- (1.30.1: ghosts too)
    end
    -- (1.30.1) the copy of you goes with its try
    if VS.TryCopy and not (try and try.copy == VS.TryCopy) then
        if IsValid(VS.TryCopy) then VS.TryCopy:Remove() end
        VS.TryCopy = nil
    end
    local me = LocalPlayer()
    local sized = VS.CvarIconSize:GetInt() > 0 -- (0: this player wants no icons; only a try shows then)
    local busy = false -- (1.31.0) somebody you could see an icon over talks or types
    if (talkOn or typeOn or try or tryEnded) and VS.UI and (sized or try) and IsValid(me) then
        for _, ply in ipairs(player.GetAll()) do
            if CanHaveIcon(ply, me, try) then
                local talking = sized and talkOn and IsTalking(ply, me)
                local typing = sized and typeOn and Says("type", ply)
                busy = busy or talking or typing
                -- (1.31.0) an invisible player: no icon, and one that shows goes at once, without fading out. Your own too
                -- (you see what the others see), except while you try an icon.
                if (talking or typing or Anim[ply]) and not (try and ply == me) and Unseen(ply) then
                    talking, typing, Anim[ply] = false, false, nil
                end
                if try and (ply == me or not Try.Hides(ply, talking or typing)) then
                    Wanted[ply] = try.kind
                elseif talking then
                    Wanted[ply] = "talk"
                elseif typing then
                    Wanted[ply] = "type"
                elseif try or tryEnded then
                    -- a silent player the game hides, or the try just ran out: the icon goes at once, without fading out in
                    -- another look
                    Anim[ply] = nil
                end
                if Wanted[ply] or Anim[ply] then
                    n = n + 1
                    Shown[n] = ply
                end
            else
                Anim[ply] = nil -- dead, watching, out of sight: the bubble goes at once
            end
        end
        -- (at the try's second look: by then every head, and every ghost another addon draws, had its chance. TRY'S COPY)
        if try then try.looked = try.looked ~= nil end
    else
        for p in pairs(Anim) do Anim[p] = nil end
    end
    Watch(try, busy)
    for k = #Shown, n + 1, -1 do Shown[k] = nil end
    -- players who left; (1.27.3) ghosts no longer asked for (the addon that asked stopped, or the player left)
    for p in pairs(Anim) do
        if not IsValid(p) then Anim[p] = nil end
    end
    local now = RealTime()
    for p, h in pairs(Heads) do
        if not IsValid(p) or now - h.at > 5 then Heads[p] = nil end
    end
    for p in pairs(Light) do
        if not IsValid(p) then Light[p] = nil end
    end
    -- "Avatar": the picture panels of players who left
    for p, panel in pairs(VS.AvatarPanels) do
        if not IsValid(p) then
            if IsValid(panel) then panel:Remove() end
            VS.AvatarPanels[p] = nil
        end
    end
end
timer.Create("VoiceStudio_IconLook", 0.1, 0, LookForIcons)

do
    -- One head's icon, a frame on: it grows in or fades out, and its loudness follows the voice (talking: in its mode's
    -- size). a: its Anim (or Heads) entry; kind: "talk", "type", or nil while it fades out; try: the Icon Studio's "Try
    -- it in game", or nil. Gives true while it still shows.
    local function IconStep(a, kind, ply, try, dt)
        if kind then a.kind = kind end -- while it fades out it keeps its last look
        -- (1.31.1: over your own head your own mode, which changes at once)
        if kind == "talk" then a.mode = try and try.mode or (ModesOn and (ply == LocalPlayer() and MyMode or math.Clamp(Live.mode[ply] or ply:GetNWInt("VoiceStudio_Mode", 2), 1, 3)) or 2) end
        a.fade = math.Approach(a.fade, kind and 1 or 0, dt * (kind and 7 or 4))
        -- the sound lines come at once with a word and go a little slower, so they move with the voice
        local loud = (kind == "talk") and math.Clamp(ply:VoiceVolume() * 3, 0, 1) or 0
        if try and kind == "talk" then loud = math.max(0, math.sin(RealTime() * 6.3 + ply:EntIndex())) end -- (a made-up voice)
        a.loud = Lerp(math.min(1, dt * ((loud > a.loud) and 20 or 6)), a.loud, loud)
        return a.fade > 0
    end

    -- One head's icon drawn with its tail's tip at point (a living head: IconPoint; a ghost: where its addon says), lift
    -- pixels higher on the screen (a ghost's name under it), if it is nearer than ICON_MAX, in front of the view and not
    -- behind a wall (through glass and fences where those are on: glass). tip given (ghosts): the light at that head. see:
    -- the spot that must be in sight (living heads: IconPoint's second; ghosts: the point itself). Gives true when it drew,
    -- (1.30.1) then how far away it is (squared) and where on the screen.
    local function IconDraw(ply, a, point, lift, eye, glass, talkStyle, typingStyle, ownIcons, tip, see)
        local d2 = eye:DistToSqr(point)
        if not (d2 < ICON_MAX * ICON_MAX) then return false end -- (its review: written so, a point that is no number goes too)
        -- (1.23.4) in front of the view first: a head behind you costs no trace
        local sp = point:ToScreen()
        if not sp.visible then return false end
        see = see or point
        IconTrace.start = eye
        IconTrace.endpos = see
        util.TraceLine(IconTrace)
        local hidden = IconResult.Hit
        -- (1.23.4) glass or a fence came first: does anything else hide the icon?
        if hidden and glass and SeeThrough(IconResult) then
            hidden = not SeenPastGlass(eye, see, IconResult.Fraction or 0, math.sqrt(eye:DistToSqr(see)))
        end
        if hidden then return false end
        -- how tall a player looks right there: the spot one player's height higher, seen from this view
        local top = (point + EyeAngles():Up() * ICON_BODY):ToScreen()
        -- ((1.30.1) a try shows also where this player wants no icons: as big as others see them, the default size)
        local base = VS.TalkIconSize(math.abs(sp.y - top.y), talkStyle == "studio_try" and VS.CvarIconSize:GetInt() <= 0 and 200 or nil)
        if base <= 0 then return false end
        -- (1.26.2) pixels per game unit here: an owner's look placed up or down moves by the game's units. (The second
        -- review) Measured along the world's down, as the head hangs under the tip (the 15 units down to the head bone):
        -- seen from above or below, that gap looks shorter. Behind the view (a camera just under the tip): the scale
        -- across the view.
        local ppu = math.abs(sp.y - top.y) / ICON_BODY
        local low = (point - ABOVE_BONE):ToScreen()
        if low.visible then ppu = math.abs(low.y - sp.y) / ABOVE_BONE.z end
        -- smaller far away; it grows in, swells a little with the voice; the tail's tip just above the head; darker
        -- colors where the player stands in the dark; whispering: smaller, shouting: bigger
        local modeSize = (a.kind == "talk") and (MODE_SIZE[a.mode or 2] or 1) or 1
        local size = math.floor(base * modeSize * (0.6 + 0.4 * a.fade) * (1 + 0.1 * a.loud))
        local light = IconsDim and LightOf(ply, tip) or 1
        local talks, style = a.kind == "talk", nil
        if talks then style = ownIcons and VS.TalkStyleOf(ply) or talkStyle else style = ownIcons and VS.TypingStyleOf(ply) or typingStyle end
        local y = sp.y - lift
        -- (1.29.4, the outside review) Close to a player with a tall hat the head's top is over the top of the screen: the icon
        -- comes down until all of it is on the screen, at most to where it was up to 1.29.3 (that spot is "see")
        if y < size * 4 and see ~= point then
            local was = see:ToScreen()
            if was.visible then y = math.max(y, math.min(was.y, VS.IconStyleHeight(talks and "talk" or "type", style, size))) end
        end
        surface.SetAlphaMultiplier(a.fade)
        if talks then
            -- (1.29.0) with the Christmas look's hat; not on an icon the Icon Studio tries out
            local X = VS.Xmas
            local hat = style ~= "studio_try" and X.On and X.On()
            VS.DrawTalkStyle(style, sp.x, y, size, a.loud, light, a.mode, ply, nil, nil, ppu, hat)
        else
            VS.DrawTypingStyle(style, sp.x, y, size, light, ply, nil, nil, ppu)
        end
        surface.SetAlphaMultiplier(1)
        return true, d2, sp.x, y
    end

    -- (1.30.1) TRY'S COPY: where no head is near when a try begins (alone on the server, in first person), a copy of your own
    -- model stands a few steps in front of you with the icon until the try ends, only on your screen. Made once a try.
    local NEAR = 800 -- units: a head this near is easy to look at
    local SEEK = { 0, 25, -25, 60, -60, 100, -100, 180 } -- degrees: where it looks for room, straight ahead first
    -- d2, x, y: what IconDraw gives of an icon it drew
    local function InView(d2, x, y) return d2 < NEAR * NEAR and x > 0 and x < ScrW() and y > 0 and y < ScrH() end
    local function MakeCopy(eye)
        local me = LocalPlayer()
        local mdl = me:GetModel() or ""
        if mdl == "" or mdl == "models/player.mdl" or not file.Exists(mdl, "GAME") then mdl = "models/player/kleiner.mdl" end -- (the second: the engine's stand-in for someone who never spawned here, an old dummy)
        local spot, free
        for k, turn in ipairs(SEEK) do
            local tr = util.TraceHull({ start = eye, endpos = eye + Angle(0, EyeAngles().y + turn, 0):Forward() * 110,
                mins = Vector(-14, -14, -8), maxs = Vector(14, 14, 8), mask = MASK_SOLID_BRUSHONLY })
            local room = tr.StartSolid and 0 or tr.Fraction
            if not free or room > free then spot, free = tr.StartSolid and eye or tr.HitPos, room end
            -- ((the outside review) the first three are in your view: there 45 units are enough, better than beside you)
            if free > 0.65 or (k == 3 and free > 0.4) then break end
        end
        local floor = util.TraceLine({ start = spot, endpos = spot - Vector(0, 0, 110), mask = MASK_SOLID_BRUSHONLY })
        local ent = ClientsideModel(mdl, RENDERGROUP_BOTH)
        if not IsValid(ent) then return false end
        VS.TryCopy = ent -- (LookForIcons takes it away when its try is over, or at once if something fails here)
        ent:SetPos(floor.Hit and floor.HitPos or spot - Vector(0, 0, 64))
        ent:SetAngles(Angle(0, (eye - spot):Angle().y, 0)) -- (it looks at you)
        ent:SetSkin(me:GetSkin() or 0)
        for _, g in ipairs(me:GetBodyGroups() or {}) do ent:SetBodygroup(g.id, me:GetBodygroup(g.id)) end
        ent.GetPlayerColor = function() return IsValid(me) and me:GetPlayerColor() or Vector(0.24, 0.34, 0.41) end
        local idle = ent:LookupSequence("idle_all_01")
        if not idle or idle < 1 then idle = ent:SelectWeightedSequence(ACT_HL2MP_IDLE) end
        if idle and idle >= 0 then ent:ResetSequence(idle) end
        ent:SetupBones()
        return ent
    end
    -- near: a head near enough had the icon in this frame (try.ghost: a ghost had, HeadIcon below). try.away: the copy isn't on
    -- your screen now (the sign in cl_studio_menu.lua says so)
    function Try.Copy(try, near, eye, glass, dt)
        if try.copy == nil then
            if not try.looked then return end
            try.copy = false
            if not near and not try.ghost then
                local ok, ent = pcall(MakeCopy, eye)
                try.copy = ok and ent or false
            end
        end
        local ent, me = try.copy, LocalPlayer()
        if not ent or not IsValid(ent) then return end
        ent:FrameAdvance(dt) -- (it breathes)
        try.anim = try.anim or { fade = 0, loud = 0, kind = try.kind }
        IconStep(try.anim, try.kind, me, try, dt)
        local point, see = IconPoint(ent, try.anim, dt)
        local drew, d2, x, y = IconDraw(me, try.anim, point, 0, eye, glass, "studio_try", "studio_try", false, point, see)
        try.away = not (drew and InView(d2, x, y))
    end

    hook.Add("HUDPaint", "VoiceStudio_TalkIcons", function()
        if Shown[1] == nil and not VS.StudioTry then return end
        local eye = EyePos()
        local glass = VS.IconWindowsOn() -- (1.23.4) also through windows and see-through fences; (1.26.4) if the server allows it
        local dt = RealFrameTime()
        local talkStyle, typingStyle = VS.TalkStyle(), VS.TypingStyle() -- this player's pick, else the server's
        -- (1.21.0) while the server lets players pick for everyone: each talking player's own icon
        local ownIcons = GetGlobalBool("VoiceStudio_OwnIcons", false)
        -- (1.22.0) "Try it in game": the Icon Studio's icon on every head, as if talking
        local try, near, me = VS.StudioTry, false, LocalPlayer()
        if try then talkStyle, typingStyle, ownIcons = "studio_try", "studio_try", false end
        for _, ply in ipairs(Shown) do
            local kind = Wanted[ply]
            local a = Anim[ply]
            if kind and not a then
                a = { fade = 0, loud = 0, kind = kind }
                Anim[ply] = a
            end
            if a and IsValid(ply) then
                if not IconStep(a, kind, ply, try, dt) then
                    Anim[ply] = nil
                elseif (try and ply == me) or not NotDrawn(ply) then -- (1.31.0) (yourself: your own icon while you try one)
                    local point, see = IconPoint(ply, a, dt)
                    local drew, d2, x, y = IconDraw(ply, a, point, 0, eye, glass, talkStyle, typingStyle, ownIcons, nil, see)
                    if try and drew and InView(d2, x, y) then near = true end
                end
            end
        end
        if try then Try.Copy(try, near, eye, glass, dt) end
    end)

    -- (1.27.3, its review) What every ghost of a frame shares, looked up once a frame: the addon asks for each ghost in
    -- sight in every frame, most of them silent. The drawing part (eye, glass, styles) only once one draws.
    local F = { frame = -1 }
    local function FrameShared()
        local frame = FrameNumber()
        if F.frame == frame then return F end
        F.frame = frame
        local me = LocalPlayer()
        F.me = me
        F.try = VS.StudioTry -- (1.30.1)
        F.on = IsValid(me) and VS.UI ~= nil and (F.try ~= nil or VS.CvarIconSize:GetInt() > 0)
        F.icons = GetGlobalBool("VoiceStudio_Icons", false)
        F.typing = GetGlobalBool("VoiceStudio_Typing", false)
        -- the player watched from inside their head (in first person: no icon over them)
        F.watched = nil
        if F.on and me:GetObserverMode() == OBS_MODE_IN_EYE then F.watched = me:GetObserverTarget() end
        F.now, F.dt = RealTime(), RealFrameTime()
        F.eye = nil
        return F
    end

    -- (1.27.3) A ghost's icon for VS.DrawHeadIcon (below): the same rules as above a living head, for a dead player
    -- another addon draws as a ghost. (1.30.1) "Try it in game" too: every ghost you see has the icon being made then.
    local function HeadIcon(ply, pos, lift)
        if not (isentity(ply) and IsValid(ply) and ply:IsPlayer() and isvector(pos)) then return false end
        local f = FrameShared()
        if not f.on then return false end
        local me, try = f.me, f.try
        local kind
        if try then
            kind = try.kind
        elseif f.icons and IsTalking(ply, me) then
            kind = "talk"
        elseif f.typing and Says("type", ply) then
            kind = "type"
        end
        local a = Heads[ply]
        -- not asked in the last two frames (the addon stopped drawing that ghost): it starts again, growing in, so a
        -- ghost seen again later never shows its old icon for a moment (Ghost World's ask)
        if a and f.frame - a.frame > 2 then a = nil end
        if not (a or kind) then -- (most ghosts: silent, nothing fading out)
            Heads[ply] = nil
            return false
        end
        -- your own ghost only if you want to see your own icon (!voice); not the one you watch from inside its head
        local may
        if ply == me then
            may = try ~= nil or VS.CvarOwnIcon:GetBool()
        else
            may = f.watched ~= ply
        end
        if not may then
            Heads[ply] = nil -- (as a living head that can't have one: it goes at once)
            return false
        end
        if not a then
            a = { fade = 0, loud = 0, kind = kind, frame = -1 }
            Heads[ply] = a
        end
        a.at = f.now
        -- one step a frame, however often it is asked in that frame
        if a.frame ~= f.frame then
            a.frame = f.frame
            if not IconStep(a, kind, ply, try, f.dt) then
                Heads[ply] = nil
                return false
            end
        elseif a.fade <= 0 then
            return false
        end
        lift = isnumber(lift) and lift or 0
        if lift ~= lift then lift = 0 end -- (not a number)
        lift = math.Clamp(lift, 0, ScrH())
        if not f.eye then
            f.eye, f.glass = EyePos(), VS.IconWindowsOn()
            f.talkStyle, f.typingStyle = VS.TalkStyle(), VS.TypingStyle()
            f.ownIcons = GetGlobalBool("VoiceStudio_OwnIcons", false)
            if try then f.talkStyle, f.typingStyle, f.ownIcons = "studio_try", "studio_try", false end
        end
        local drew, d2, x, y = IconDraw(ply, a, pos, lift, f.eye, f.glass, f.talkStyle, f.typingStyle, f.ownIcons, pos)
        if try and drew and InView(d2, x, y) then try.ghost = true end
        return drew
    end

    -- (1.27.3) FOR OTHER ADDONS (Ghost World 1.1.61 asked for it): VoiceStudio.DrawHeadIcon(ply, pos, lift) draws ply's
    -- talking or typing icon with its tail's tip at pos (a Vector: a ghost's head bone + 15 units up) and lift pixels
    -- higher on the screen (a number, 0 or more: room for a name under it), by the same rules as above living heads: the
    -- server's switches, talking before typing, the fade in and out, each player's own icon where the server lets
    -- players pick, the size a player has there, whispering / shouting sizes, an owner's look placed up or down,
    -- darker in dark places, not past 60 m, not behind walls (through windows and fences where those are on), your
    -- own only if you want to see it. Call it in HUDPaint, once a frame for each one. Gives true when it drew. Wrong
    -- arguments: false, never an error; an error inside goes on to the caller (Ghost World then draws its own). Its
    -- name and these three arguments stay as they are; later ones may come after them.
    function VS.DrawHeadIcon(ply, pos, lift)
        local ok, drew = pcall(HeadIcon, ply, pos, lift)
        if ok then return drew == true end
        -- what a draw stopped half way may have left: the Icon Studio's matrices, filters, stencil (SD.Reset; its own
        -- draws put that back already), the fade
        local SD = VS.StudioDraw
        if SD and isfunction(SD.Reset) then pcall(SD.Reset) end
        surface.SetAlphaMultiplier(1)
        error(drew, 0)
    end
end

-- The typing bubble: tell the server when this player's chat opens and closes. Never for team chat (TTT
-- traitors writing to each other stay hidden). Returns nothing, so the chatbox opens as always.
-- (1.27.3, after the owner saw typing dots above a head that wasn't typing) Safer: with ULib's hook priorities these
-- run before other addons' chat hooks, so one that returns something can't keep them from running (without ULib the
-- priority is left out); a chat that closed without the game hearing it (FinishChat) ends the bubble anyway once no key
-- was typed for TYPING_QUIET seconds, and the next key typed in an open chat brings it back; team chat ends one left
-- open. What was sent is kept in the VS table, so a file run again during a map still knows it.
-- (Its review) The server's answer (this player's own VoiceStudio_Typing) counts too: a death or a spawn while typing
-- ends the bubble there, and the next key brings it back (a ghost typing in the chat it opened alive); the server still
-- showing it after this game ended it (a message lost, 1.27.2's file before 1.27.3 came during a map) gets its end again.
VS.Typing = VS.Typing or { sent = false, open = false, team = false, at = 0 }
do
    local TYPING_QUIET = 30
    local function ServerShows()
        local me = LocalPlayer()
        return IsValid(me) and Says("type", me)
    end
    local function SendTyping(on)
        local T = VS.Typing
        T.sent, T.sentAt = on, RealTime()
        net.Start(VS.NET_ADMIN)
        net.WriteString("typing")
        net.WriteBool(on)
        net.SendToServer()
    end
    local function OnStartChat(isTeam)
        local T = VS.Typing
        T.open, T.team, T.at = true, isTeam and true or false, RealTime() -- (any value but false / nil: team chat)
        if T.team or not GetGlobalBool("VoiceStudio_Typing", false) then
            if T.sent or ServerShows() then SendTyping(false) end
            return
        end
        SendTyping(true)
    end
    local function OnTextChanged(text)
        if text == "" then return end -- (a chat emptying its line, also as it closes: no key)
        local T = VS.Typing
        local now = RealTime()
        T.at = now
        if not T.open or T.team or not GetGlobalBool("VoiceStudio_Typing", false) then return end
        -- not sent (it went after TYPING_QUIET), or the server ended it: again, at most once a second
        if not T.sent or (now - (T.sentAt or 0) > 1 and not ServerShows()) then SendTyping(true) end
    end
    local function OnFinishChat()
        local T = VS.Typing
        T.open = false
        if T.sent or ServerShows() then SendTyping(false) end
    end
    local function AddTypingHooks()
        hook.Add("StartChat", "VoiceStudio_Typing", OnStartChat, HOOK_MONITOR_HIGH)
        hook.Add("FinishChat", "VoiceStudio_Typing", OnFinishChat, HOOK_MONITOR_HIGH)
        hook.Add("ChatTextChanged", "VoiceStudio_Typing", OnTextChanged, HOOK_MONITOR_HIGH)
    end
    AddTypingHooks()
    -- again once every addon has loaded: ULib may load after Voice Studio
    hook.Add("Initialize", "VoiceStudio_TypingHooks", AddTypingHooks)
    timer.Create("VoiceStudio_TypingQuiet", 1, 0, function()
        local T = VS.Typing
        local now = RealTime()
        if T.sent then
            if now - T.at > TYPING_QUIET then SendTyping(false) end
        elseif now - (T.sentAt or 0) > 5 and ServerShows() then
            SendTyping(false) -- (the server still shows it: its end again, at most every 5 s)
        end
    end)
end

--------------------------------------------------------------------------------
-- THE RANGE RING: after you switch whisper / normal / shout, a ring on the ground around you shows for 2.5
-- seconds how far your voice now reaches. The bright ring: silent from there on; the faint inner one: full
-- volume up to there. In the mode's color (whisper pale, normal blue, shout orange). Only you see it.
--------------------------------------------------------------------------------
local RING_TIME, RING_STEPS = 2.5, 72
local RingDir = {}
for i = 0, RING_STEPS do
    local a = i / RING_STEPS * math.pi * 2
    RingDir[i] = Vector(math.cos(a), math.sin(a), 0)
end
local RING_UP = Vector(0, 0, 3) -- a little above the ground, so the floor doesn't hide it

local function Ring(center, radius, width, col)
    render.StartBeam(RING_STEPS + 1)
    for i = 0, RING_STEPS do
        render.AddBeam(center + RingDir[i] * radius, width, i / RING_STEPS, col)
    end
    render.EndBeam()
end

-- (1.29.4) skybox: also true in the normal view while the sky is on the screen, on every map without a 3D sky
-- (ttt_minecraft_b5c), so the ring was missing outdoors there. sky3d alone is the 3D sky's own pass (nil in an old game).
hook.Add("PostDrawTranslucentRenderables", "VoiceStudio_RangeRing", function(depth, skybox, sky3d)
    if sky3d == nil then sky3d = skybox end
    if depth or sky3d then return end
    local since = RealTime() - ModeChangedAt
    if since > RING_TIME or VS.NoRound() or VS.HaveFloor() or not GetGlobalBool("VoiceStudio_Modes", false) then return end
    local me = LocalPlayer()
    local silent = GetGlobalFloat("VoiceStudio_Silent", 0)
    if not IsValid(me) or not me:Alive() or silent <= 0 then return end
    local scale = 1
    if MyMode == VS.MODE_WHISPER then scale = GetGlobalFloat("VoiceStudio_Whisper", 1) end
    if MyMode == VS.MODE_SHOUT then scale = GetGlobalFloat("VoiceStudio_Shout", 1) end
    -- it grows out to its size in 0.3 seconds and fades out at the end
    local grow = math.min(1, since / 0.3)
    local alpha = math.Clamp((RING_TIME - since) / 0.6, 0, 1)
    local c = (MODE_EDGE[MyMode] or MODE_EDGE[2])[2]
    local center = me:GetPos() + RING_UP
    local units = VS.UNITS_PER_METRE * scale * grow
    render.SetColorMaterial()
    Ring(center, silent * units, 4, Color(c[1], c[2], c[3], 230 * alpha))
    local full = GetGlobalFloat("VoiceStudio_Full", 0)
    if full > 0 then Ring(center, full * units, 2.5, Color(c[1], c[2], c[3], 110 * alpha)) end
end)

--------------------------------------------------------------------------------
-- THE WHO IS TALKING LIST: the game's own list of names (top left in TTT, bottom right in most gamemodes), hidden
-- with "Who is talking list" (the server says when, sv_core.lua: only while the range counts). With proximity
-- voice it names someone you can't see. Your own name stays, so you can see that your microphone works.
--------------------------------------------------------------------------------
local function HideVoiceList(me)
    local list, said = Live.list, nil -- (1.31.2: 3 = hidden, 2 = hidden while alive)
    if list == nil then said = GetGlobalString("VoiceStudio_VoiceList", "show") end
    if list == 3 or said == "hide" then return true end
    return (list == 2 or said == "alive") and me:Alive() and me:GetObserverMode() == OBS_MODE_NONE and me:Team() ~= TEAM_SPECTATOR
end

hook.Add("Think", "VoiceStudio_VoiceList", function()
    if not IsValid(g_VoicePanelList) or g_VoicePanelList:ChildCount() == 0 then return end
    local me = LocalPlayer()
    if not IsValid(me) then return end
    local hide = HideVoiceList(me)
    for _, pnl in ipairs(g_VoicePanelList:GetChildren()) do
        local show = not hide or pnl.ply == me
        if pnl:IsVisible() ~= show then pnl:SetVisible(show) end
        -- a hidden panel gets no Think: its fade out (base gamemode) must still end, or the name comes back later
        if not show and pnl.fadeAnim then pnl.fadeAnim:Run() end
    end
end)

-- TTT2 has no such list: a HUD element asks VOICE.IsSpeaking for every player. The same rule there.
local function HideListInTTT2()
    if not (TTT2 and istable(VOICE) and isfunction(VOICE.IsSpeaking)) or VOICE.VoiceStudioList then return end
    VOICE.VoiceStudioList = true
    local isSpeaking = VOICE.IsSpeaking
    VOICE.IsSpeaking = function(ply)
        local me = LocalPlayer()
        if ply and ply ~= me and IsValid(me) and HideVoiceList(me) then return false end
        return isSpeaking(ply)
    end
end
hook.Add("PostGamemodeLoaded", "VoiceStudio_TTT2List", HideListInTTT2)
hook.Add("InitPostEntity", "VoiceStudio_TTT2List", HideListInTTT2)
HideListInTTT2() -- the file was reloaded while playing

--------------------------------------------------------------------------------
-- ADMIN BROADCAST: an admin holds their broadcast key and everyone on the server hears them (the server checks
-- the permission, sv_core.lua). The key also starts their voice, so one key is enough.
-- Everyone sees a banner with the name of the admin who is talking to everyone.
--------------------------------------------------------------------------------
-- this admin holds the broadcast key, and it started their voice; since when. ((1.31.1) VS.BroadcastSince: kept when this file
-- runs again during a map, or nothing would end that talk.)
local Holding, HeldAt = VS.BroadcastSince ~= nil, VS.BroadcastSince or 0

local function MayBroadcast()
    local me = LocalPlayer()
    return GetGlobalBool("VoiceStudio_Broadcast", false) and IsValid(me) and me:GetNWBool("VoiceStudio_CanBroadcast", false)
end

-- The first time, the game asks the player for this in its main menu (once per session, or for good).
-- TTT2 keeps track of its voice itself (for its team voice key and voice battery), so it goes through TTT2 there.
local function Voice(on)
    local ttt2 = TTT2 and istable(VOICE) and istable(VOICE.ActivationModes) and VOICE.ActivationModes.ptt
    if ttt2 then
        local start = on and ttt2.OnPressed or ttt2.OnReleased
        if isfunction(start) then
            start()
            return
        end
    end
    if permissions and isfunction(permissions.EnableVoiceChat) then permissions.EnableVoiceChat(on) end
end

-- (1.31.1) Is a key of this player's normal voice down (team: of TTT2's team voice)? Any key bound to it: before, only the first one
-- counted, so whoever talks with a second one (a mouse button) seemed to hold none. The loop over all keys is the game's own way
-- (lua/vgui/dadjustablemodelpanel.lua).
local function OwnVoiceKeyDown(team)
    if TTT2 and istable(bind) and isfunction(bind.Find) then
        local name = team and "ttt2_voice_team" or "ttt2_voice"
        for _, k in ipairs(isfunction(bind.FindAll) and bind.FindAll(name) or { bind.Find(name) }) do
            k = tonumber(k) or 0
            if k > 0 and input.IsButtonDown(k) then return true end
        end
        return false
    end
    if team then return false end
    local name = input.LookupBinding("+voicerecord")
    local key = name and tonumber(input.GetKeyCode(name)) or 0
    if key > 0 and input.IsButtonDown(key) then return true end
    if isfunction(input.LookupKeyBinding) then
        for k = 1, BUTTON_CODE_LAST or 0 do
            if input.IsButtonDown(k) and string.find(string.lower(input.LookupKeyBinding(k) or ""), "+voicerecord", 1, true) then return true end
        end
    end
    return false
end

-- (1.31.2, the outside check) The broadcast or the radio key is down (since: RealTime() when it went down) and the voice ended. Whoever
-- talks with their normal voice key, presses this one too and lets go of the first has that: the game ends the voice with
-- that key, whatever else is down. They went on talking to nobody, and the banner said that everyone hears them. So the voice
-- starts again a moment later: at most 3 times in a row, not without the game's permission (asking for it opens its window),
-- nor with TTT's voice battery empty or the game's menu open. True: it has been off for a second.
function VS.VoiceBack(since)
    local off, now, tryAt = VS.MicOff or -1, RealTime(), Cast.tryAt or 0
    if MeTalking or off < since then return false end -- (it is on, or it didn't end while this key is down)
    if off - tryAt > 2 then Cast.tries = 0 end -- (it was on for a while since the last try)
    local canSpeak = not (istable(VOICE) and isfunction(VOICE.CanSpeak)) or VOICE.CanSpeak()
    if now >= math.max(off + 0.2, tryAt + 1) and (Cast.tries or 0) < 3 and canSpeak and not gui.IsGameUIVisible()
        and (not isfunction(permissions.IsGranted) or permissions.IsGranted("voicerecord")) then
        Cast.tries, Cast.tryAt = (Cast.tries or 0) + 1, now
        Voice(true)
    end
    return now - off > 1
end

-- (1.31.1) The key down or up, told to the server. Before, the server only watched the key itself, and missed what this game
-- misses (LookAtBroadcastKey below). As messages both come in their order: a late "up" can't end a newer press.
-- (1.31.2) again: no new press or release, the key is still down (or up). The number: which press the server's answer is about
-- (VS.Cast).
local function TellBroadcast(down, again)
    local now = RealTime()
    if not again then
        Holding = down
        VS.BroadcastSince = down and now or nil
        Cast.gone = false
        if down then HeldAt, Cast.num, Cast.word = now, Cast.num + 1, nil else Cast.up = now end
    end
    Cast.sent = now
    net.Start(VS.NET_ADMIN)
    net.WriteString("bcast")
    net.WriteBool(down)
    if down then net.WriteUInt(Cast.num, 31) end -- (31 bits: times 2 it still fits in the answer's 32)
    net.SendToServer()
end

-- (The outside check) Whoever still holds their normal voice key goes on talking, to the players near them; before, that talk was cut
-- off. Only that key: a talk that began for everybody near stays one (TTT, TTT2) until the voice starts again, so with a team
-- voice key held it must end, or its holder would think that only the team hears them. The same for the radio key below.
local function EndHolding()
    TellBroadcast(false)
    timer.Simple(0.05, function()
        if not Holding and not VS.MicStaysOn() and not OwnVoiceKeyDown() then Voice(false) end
    end)
end

hook.Add("PlayerButtonDown", "VoiceStudio_BroadcastKey", function(ply, button)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
    -- (Holding isn't checked here: the game's permission window can swallow a key's release)
    local key = VS.ActiveBroadcastKey()
    if key == 0 or button ~= key or not MayBroadcast() then return end
    TellBroadcast(true)
    -- a moment later, so the server knows about the broadcast before the voice starts (like TTT's team voice)
    timer.Simple(0.05, function()
        if Holding then Voice(true) end
    end)
end)

hook.Add("PlayerButtonUp", "VoiceStudio_BroadcastKey", function(ply, button)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() or not Holding then return end
    if button == VS.ActiveBroadcastKey() then EndHolding() end
end)

-- (1.31.1) The key can come up without the hook above: the game doesn't call it while a window has the keyboard (the chat, the
-- console, !voice, the game's own permission window). Then the microphone stayed on, and everyone on the server went on
-- hearing the admin until a voice key was pressed again. Now a look ten times a second, as the radio key has it
-- (VoiceStudio_RadioClicks below).
-- (1.31.2) A key that stays down is told again every 2 seconds, unless the server said no to it: a broadcast without a word for
-- 5 seconds ends only when this game doesn't say that any more, or after 30 seconds (sv_core.lua, SendVolumes). Cast.gone: your
-- microphone went off meanwhile and didn't come back (VS.VoiceBack), so nobody hears you.
-- And a key that came up: told again, once a second, while the server's last message still says that everyone hears you a
-- second later. Then the "up" got lost on its way (another addon that drops messages), and you would talk to everyone without
-- knowing it. Not with the floor: there is no key to let go of.
function VS.CastStuck(seconds)
    local me = LocalPlayer()
    return not Holding and Pick.own == true and Live.cast[me] == 1 and VS.FloorPlayer() ~= me and RealTime() - (Cast.up or 0) > seconds
end
local function LookAtBroadcastKey()
    if not Holding then
        if VS.CastStuck(1) and RealTime() - Cast.sent >= 1 then TellBroadcast(false, true) end
        return
    end
    local key = VS.ActiveBroadcastKey()
    if key == 0 or not input.IsButtonDown(key) then
        EndHolding()
    elseif Cast.word ~= false and RealTime() - Cast.sent >= 2 then
        TellBroadcast(true, true)
    end
    if Holding then Cast.gone = Cast.word ~= false and VS.VoiceBack(HeldAt) end
end

-- (1.30.0) GIVE THE FLOOR (sv_core.lua): one player everyone hears with their normal voice key, until an admin takes it back.
-- The server says who (a UserID, 0 = nobody). nil: nobody, or admin broadcast is off here.
function VS.FloorPlayer()
    local id = GetGlobalBool("VoiceStudio_Broadcast", false) and (Live.floor or GetGlobalInt("VoiceStudio_Floor", 0)) or 0
    local ply = id ~= 0 and Player(id) or nil
    return IsValid(ply) and ply or nil
end

-- You have it. (The outside review) Then the distance of a whisper or a shout isn't true: THE MODE DISPLAY and the ring on the
-- ground go by this.
function VS.HaveFloor()
    return VS.FloorPlayer() == LocalPlayer()
end

-- The banner at the top: who is talking to everyone right now (for the admin: that everyone hears them). Who that is,
-- is looked up 10 times a second, not in every frame (LAG CHECK on 2026-11-08: 0.68 ms a second with nobody talking).
local BannerOn, BannerMine, BannerWho = false, false, {}
-- (1.30.0) mine: you have the floor; only: nobody but the one with the floor is in the banner (its title says that then);
-- sign: the small sign at the bottom, for the one who has it and for the players who may take it back; talks: they talk now
local Floor = { mine = false, only = false, sign = nil, talks = false }
timer.Create("VoiceStudio_BannerLook", 0.1, 0, function()
    LookAtBroadcastKey()
    for k = #BannerWho, 1, -1 do BannerWho[k] = nil end
    BannerMine = false
    Floor.mine, Floor.only, Floor.sign, Floor.talks = false, false, nil, false
    local me = LocalPlayer()
    BannerOn = GetGlobalBool("VoiceStudio_Broadcast", false) and IsValid(me)
    if not BannerOn then return end
    local has = VS.FloorPlayer()
    if has then
        Floor.mine, Floor.only = has == me, true
        if has == me then
            Floor.sign = VS.L("floor_you")
        elseif MayBroadcast() then
            Floor.sign, Floor.talks = VS.L("floor_sign", has:Nick()), has:IsSpeaking()
        end
    end
    for _, ply in ipairs(player.GetAll()) do
        if Says("cast", ply) then
            if ply == me then
                BannerMine = true
            elseif ply:IsSpeaking() then
                BannerWho[#BannerWho + 1] = ply
                if ply ~= has then Floor.only = false end
            end
        end
    end
end)

-- (1.30.1; the owner: "how about a little bit refreshing the broadcast window?") THE BANNER'S LOOK: the Steam picture of who
-- talks in an amber ring that glows with the voice, a small megaphone on it, their name brighter than the rest of the line,
-- and bars that move with the voice. It slides in and fades out (before, it was just there and just gone, also in a pause
-- between two words), and it is lower on the screen: at its old place, at the very top, TTT2's round time and the box "You are
-- in spectator mode" lay on it, and only its edge showed. TTT2's own big messages are lower than this.
do
    local AMBER, DEEP, BACK = Color(245, 158, 11), Color(104, 72, 20), Color(16, 19, 26)
    local NAME, REST = Color(238, 242, 250), Color(172, 184, 204)
    local LINE = "VS_Big" -- (the line with the name; the title over it is in VS_Bdg)
    local BARS = { 0.5, 0.8, 1, 0.8, 0.5 } -- how high each bar goes
    -- part: how much of it shows, 0 - 1; till: a pause this short doesn't end it; loud: the voice, smoothed; who: whose
    -- pictures; title, before, names, after: its texts (before and after: the rest of the line around the names), their
    -- widths tw and lw; key, at: what they were made for and when
    local B = { part = 0, till = 0, loud = 0, who = {} }

    -- What it says: made again when it changes, else 10 times a second (a new name, another language or text size)
    local function Say(mine, floor, now)
        local key = (mine and 1 or 0) + (floor and 2 or 0)
        if key == B.key and now - B.at < 0.1 and now >= B.at then return end
        B.key, B.at = key, now
        for k = #B.who, 1, -1 do B.who[k] = nil end
        if mine then B.who[1] = LocalPlayer() else for k, p in ipairs(BannerWho) do B.who[k] = p end end
        local TextW, FitText = VS.UI.TextW, VS.UI.FitText
        B.title, B.before, B.names, B.after = VS.L(floor and "floor_title" or "bc_title"), VS.L("bc_you"), "", ""
        if not mine then
            local names = {}
            for k, p in ipairs(B.who) do names[k] = IsValid(p) and p:Nick() or "?" end
            -- (each language has the name where it wants)
            local before, after = string.match(VS.L(names[2] and "bc_talking_many" or "bc_talking", "\1"), "^(.-)\1(.*)$")
            B.before, B.after = before or "", after or ""
            B.names = FitText(table.concat(names, ", "), LINE, ScrW() * 0.45 - TextW(LINE, B.before) - TextW(LINE, B.after))
        end
        B.lw = TextW(LINE, B.before) + TextW(LINE, B.names) + TextW(LINE, B.after)
        B.tw = math.max(TextW("VS_Bdg", B.title), B.lw)
    end

    hook.Add("HUDPaint", "VoiceStudio_BroadcastBanner", function()
        if not BannerOn and B.part <= 0 then return end
        -- (1.29.4, the outside review) "Everyone on the server hears you" only while that is true: a muted admin's key starts no
        -- broadcast, and the server can end one while the key is still down.
        -- (1.31.2; the owner: "I let go of my button and it disappeared after some time") Your own key decides first: with it up
        -- the banner is over, whatever comes from the server later. While it is down the server's answer about this press counts.
        -- Until that is here (or with an older server, which gives none) the press itself for 2 seconds, not while you are muted
        -- (VS.OwnMute, from the server's chat lines: VS.VoiceCheckReason), then what the server says about you. Never while your
        -- microphone is off (Cast.gone).
        -- With the floor you have no such key: the server's word while your voice is on. A game that doesn't see its own keys
        -- (Pick.own: singleplayer) has nothing but the server's word. And 2 seconds after the key came up the banner is back if
        -- the server's messages still say that everyone hears you (VS.CastStuck), because then they do.
        local now, dt = RealTime(), RealFrameTime()
        local mine = false
        if BannerOn and Holding then
            mine = Cast.word
            if mine == nil then mine = BannerMine or (now - HeldAt < 2 and now >= (VS.OwnMute or 0)) end
            if Cast.gone then mine = false end
        elseif BannerOn and BannerMine then
            mine = (Floor.mine and (MeTalking or not VS.MicOff)) or not Pick.own or VS.CastStuck(2)
        end
        local on = BannerOn and (mine or BannerWho[1] ~= nil)
        if not (on or B.part > 0) or not VS.UI then return end
        if on then
            -- (1.30.0) the one with the floor is no admin who broadcasts: the title says why everyone hears them
            local floor = Floor.only
            if mine then floor = Floor.mine and not Holding end
            Say(mine, floor, now)
            -- (your own broadcast ends with the key, or when the server says so: no pause to wait for)
            B.till, B.mine = now + ((mine and not Floor.mine) and 0 or 0.3), mine
        end
        B.part = math.Approach(B.part, (on or now < B.till) and 1 or 0, dt * 5)
        if B.part <= 0 then return end
        local loud = 0
        if on and B.mine then
            loud = VS.MyLoud()
        elseif on then
            for _, p in ipairs(B.who) do loud = math.max(loud, IsValid(p) and math.Clamp(p:VoiceVolume() * 3, 0, 1) or 0) end
        end
        B.loud = Lerp(math.min(1, dt * ((loud > B.loud) and 20 or 6)), B.loud, loud)

        local S, H = VS.UI.S, VS.UI.H
        local pic, pad, bw = S(48), S(11), S(4) -- (at 150 % text it ends right over TTT2's own messages)
        local step = math.floor(pic * 0.62) -- (two admins at once: their pictures lie over each other a little)
        local pics = math.Clamp(#B.who, 1, 3)
        local tx = pad + pic + (pics - 1) * step + S(14)
        local barsW = #BARS * bw + (#BARS - 1) * bw
        local w, h = tx + B.tw + S(24) + barsW + S(20), pic + pad * 2
        local shown = 1 - (1 - B.part) * (1 - B.part)
        local x, y = math.floor((ScrW() - w) / 2), math.floor(ScrH() * 0.13 - S(18) * (1 - shown))
        surface.SetAlphaMultiplier(shown)
        draw.RoundedBox(S(12), x, y, w, h, DEEP)
        draw.RoundedBox(S(11), x + 1, y + 1, w - 2, h - 2, BACK)
        for k = pics, 1, -1 do -- (the first one lies on top; someone who just left the server has no picture any more)
            if IsValid(B.who[k]) then TalkAvatar(x + pad + (k - 1) * step + pic / 2, y + pad + pic, (pic + 0.5) / 0.9, B.loud, 1, 3, B.who[k]) end
        end
        -- the megaphone at the last picture's lower right
        local d = S(22)
        local mx, my = x + pad + (pics - 1) * step + pic - math.floor(d * 0.36), y + pad + pic - math.floor(d * 0.36)
        draw.RoundedBox(math.floor(d / 2) + 2, mx - math.floor(d / 2) - 2, my - math.floor(d / 2) - 2, d + 4, d + 4, BACK)
        draw.RoundedBox(math.floor(d / 2), mx - math.floor(d / 2), my - math.floor(d / 2), d, d, AMBER)
        draw.NoTexture()
        surface.SetDrawColor(BACK.r, BACK.g, BACK.b, 255)
        DrawShapes(MEGAPHONE, mx + d * 0.06, my - d * 0.01, d * 0.92)
        -- the two lines
        local ty = y + math.floor((h - H("VS_Bdg") - S(3) - H(LINE)) / 2)
        draw.SimpleText(B.title, "VS_Bdg", x + tx, ty, AMBER)
        ty = ty + H("VS_Bdg") + S(3)
        local lx = x + tx
        for k, t in ipairs({ B.before, B.names, B.after }) do
            if t ~= "" then
                draw.SimpleText(t, LINE, lx, ty, (k == 2 or B.mine) and NAME or REST)
                lx = lx + VS.UI.TextW(LINE, t)
            end
        end
        -- the bars: dots while nothing is heard
        local bx, high = x + w - S(20) - barsW, S(30)
        for i, most in ipairs(BARS) do
            local wave = 0.55 + 0.45 * math.abs(math.sin(now * (5 + i * 1.7) + i * 1.3))
            local bh = math.max(bw, math.floor(high * most * B.loud * wave))
            draw.RoundedBox(math.floor(bw / 2), bx + (i - 1) * bw * 2, y + math.floor((h - bh) / 2), bw, bh, AMBER)
        end
        surface.SetAlphaMultiplier(1)
    end)
end

--------------------------------------------------------------------------------
-- OPEN MIC: a key (or voice_studio_openmic in the console) keeps the microphone on until it is pressed again. The
-- game only sends sound while the player really talks. In other addons open mic stops by itself or reaches the
-- wrong people: the game's voice ends when the normal voice key is released, and TTT decides when the voice
-- starts who hears it (a traitor's normal or team voice, reset at every round). So here a look twice a second
-- starts it again when it stopped, and it restarts when the round, the player's life or team, or a traitor's
-- Shift changed. Open after a map change too: the time and server are kept in a file when the game leaves.
--------------------------------------------------------------------------------
local OPEN_FILE = "voice_studio/client_openmic.txt"
local OPEN_RESUME = 180 -- seconds: a map change takes less, and coming back later starts with the mic closed
local OpenMic = false
local OnAir = false -- this player holds the radio key (RADIO below)
local Restarting = false
local Tries, NextLook = 0, 0 -- tries in a row that didn't open it, and the next look
local LastState, LastShift = nil, false

-- Must the voice stay on when another key that started it is released?
function VS.MicStaysOn()
    return OpenMic or OnAir or Holding
end

local function SetOpenMic(on)
    if OpenMic == on then return end
    OpenMic, Tries, NextLook, LastState, LastShift = on, 0, 0, nil, false
    if not on and not Holding and not OnAir then Voice(false) end
end

local function RestartMic()
    if Restarting then return end
    Restarting = true
    Voice(false)
    timer.Simple(0.25, function()
        Restarting = false
        if OpenMic then Voice(true) end
    end)
end

-- What decides who hears this player's voice. When it changes, the voice must start again.
local function MicState(me)
    local traitor = isfunction(me.IsActiveTraitor) and me:IsActiveTraitor()
    return tostring(isfunction(GetRoundState) and GetRoundState() or 0) .. tostring(me:Alive()) .. tostring(me:Team()) .. tostring(traitor)
end

hook.Add("Think", "VoiceStudio_OpenMic", function()
    if not OpenMic then return end
    if not GetGlobalBool("VoiceStudio_OpenMic", false) then
        SetOpenMic(false)
        return
    end
    local me = LocalPlayer()
    if not IsValid(me) or Restarting then return end
    -- (TTT2 has a team voice key of its own, and it restarts the voice itself)
    if not TTT2 and isfunction(me.IsActiveTraitor) and me:IsActiveTraitor() then
        local shift = me:KeyDown(IN_SPEED)
        if shift ~= LastShift then
            LastShift = shift
            RestartMic()
            return
        end
    end
    local now = RealTime()
    if now < NextLook then return end
    NextLook = now + 0.5
    local state = MicState(me)
    if LastState and state ~= LastState then
        LastState = state
        RestartMic()
        return
    end
    LastState = state
    if MeTalking then
        Tries = 0
        return
    end
    -- Not on. The first time, the game's permission window is open in its main menu: wait for the player.
    -- TTT's voice battery can be empty too.
    if gui.IsGameUIVisible() or (VOICE and isfunction(VOICE.CanSpeak) and not VOICE.CanSpeak()) then return end
    Tries = Tries + 1
    if Tries > 2 then
        SetOpenMic(false)
        chat.AddText(Color(245, 158, 11), "[Voice Studio] ", Color(238, 242, 250), VS.L("openmic_fail"))
        return
    end
    NextLook = now + 2
    Voice(true)
end)

local function ToggleOpenMic()
    if not GetGlobalBool("VoiceStudio_OpenMic", false) then return end
    surface.PlaySound("buttons/lightswitch2.wav")
    SetOpenMic(not OpenMic)
end
concommand.Add("voice_studio_openmic", ToggleOpenMic)

hook.Add("PlayerButtonDown", "VoiceStudio_OpenMicKey", function(ply, button)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
    local key = VS.ActiveOpenMicKey()
    if key ~= 0 and button == key then ToggleOpenMic() end
end)

hook.Add("ShutDown", "VoiceStudio_OpenMic", function()
    file.CreateDir("voice_studio")
    file.Write(OPEN_FILE, OpenMic and (os.time() .. " " .. game.GetIPAddress()) or "")
end)

hook.Add("InitPostEntity", "VoiceStudio_OpenMic", function()
    local at, ip = string.match(file.Read(OPEN_FILE, "DATA") or "", "^(%d+) (.+)$")
    if not at or ip ~= game.GetIPAddress() or os.time() - tonumber(at) >= OPEN_RESUME then return end
    -- a moment later: the server's settings must have arrived
    timer.Simple(3, function()
        if GetGlobalBool("VoiceStudio_OpenMic", false) then SetOpenMic(true) end
    end)
end)

--------------------------------------------------------------------------------
-- RADIO: hold the radio key to talk on your channel, chosen in !voice (the server decides who hears it,
-- sv_core.lua). The key also starts the voice, so one key is enough. A click at the start and the end, for the
-- talker and for everyone on the channel. The two sounds are the game's own.
--------------------------------------------------------------------------------
local RADIO_ON, RADIO_OFF = "npc/metropolice/vo/on1.wav", "npc/metropolice/vo/off1.wav"
-- Heard: [player] = true while that player is on air on your channel and you got their voice since (1.24.1, below).
-- (1.24.1, the fourth review) Air.num, Air.on: the number of your last radio press the server told this game, and
-- whether it has that press on air (sv_core.lua VS.RadioTell). Air.wait: your presses its number doesn't show yet;
-- Air.till: when to stop waiting for them (a press the server didn't count). Air.offBy: until when to tell the server
-- "airoff" once its answer is about this press (the key was up before that answer came). (The fifth review) Kept in
-- VoiceStudio: this file can run again during a map (an upload), and the server's count goes on.
VS.Air = VS.Air or { num = 0, on = false, wait = 0, till = 0, offBy = 0 }
local Heard, Air = {}, VS.Air

net.Receive(VS.NET_AIR, function()
    local n, on = net.ReadUInt(32), net.ReadBool()
    if n > Air.num then
        Air.wait = math.max(0, Air.wait - (n - Air.num))
    elseif n < Air.num then
        Air.wait = 0 -- (the server counts from the start again)
    end
    Air.num, Air.on = n, on
end)

local function SendAirOff()
    net.Start(VS.NET_ADMIN)
    net.WriteString("airoff")
    net.WriteUInt(Air.num, 32)
    net.SendToServer()
end

local function MayRadio()
    local me = LocalPlayer()
    local ch = VS.GetRadioChannel()
    return GetGlobalBool("VoiceStudio_Radio", false) and ch > 0 and VS.RadioChannelOpen(ch) and IsValid(me) and Living(me)
end

hook.Add("PlayerButtonDown", "VoiceStudio_RadioKey", function(ply, button)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
    local key = VS.ActiveRadioKey()
    if key == 0 or button ~= key or not GetGlobalBool("VoiceStudio_Radio", false) then return end
    -- (the fourth review) every press the server counts (its radio on, your key), also one that starts no talk here
    Air.wait, Air.till = Air.wait + 1, RealTime() + 3
    if not MayRadio() then return end
    OnAir, Air.offBy = true, 0
    Air.since = RealTime() -- (1.31.2: VS.VoiceBack)
    surface.PlaySound(RADIO_ON)
    -- a moment later, so the server knows before the voice starts. (1.30.0, the outside review) With the floor everyone hears
    -- you, and the game asks who hears whom only about every 0.3 seconds: the first words for your channel went to everyone.
    timer.Simple(VS.HaveFloor() and 0.35 or 0.05, function()
        if OnAir then Voice(true) end
    end)
end)

-- Ends this player's radio talk, as letting go of the key does: the click, then the voice stops unless open mic, the
-- broadcast key or (1.31.1) their normal voice key keeps it on. (1.24.1) Also when they pick another channel
-- (VS.SetRadioChannel): the server ends the talk then, and the ON AIR sign showed the new channel.
function VS.EndRadioTalk()
    if not OnAir then return end
    OnAir = false
    surface.PlaySound(RADIO_OFF)
    timer.Simple(0.05, function()
        if not VS.MicStaysOn() and not OwnVoiceKeyDown() then Voice(false) end
    end)
end

hook.Add("PlayerButtonUp", "VoiceStudio_RadioKey", function(ply, button)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() or not OnAir then return end
    if button ~= VS.ActiveRadioKey() then return end
    VS.EndRadioTalk()
end)

-- Who is on air on your channel, ten times a second: the click at the start and the end of their talk, and the RADIO
-- sign. (1.24.1) Only once your game got their voice since they went on air (IsSpeaking): "on air" alone also showed a
-- voice that never arrives (an admin's gag or mute, TTT team voice, a hook that says no), and a gagged player could make
-- the whole channel click. Once heard they stay until they go off air, so a short pause doesn't make it blink. Not for
-- a player you can't hear anyway: your mute, MUTE ALL, or your volume for them at 0 (also when you choose it during
-- their talk: the sign goes, without a click).
timer.Create("VoiceStudio_RadioClicks", 0.1, 0, function()
    local me = LocalPlayer()
    -- (1.24.1, the review) your own talk ends when the radio key is up: its release is missed while a window has the
    -- keyboard (the chat, the console, !voice, the game's permission window), and the talk and the open microphone
    -- stayed on (the server is told too). It also ends when the server ended it (5 seconds without voice, a locked
    -- channel, a death, a repair) or refused it, so ON AIR never shows a talk nobody hears.
    -- (the fourth review) Only the server's answer about your latest press counts (Air.wait 0): a late answer about a
    -- press before (a quick press again, a short tap and a press) ended the new talk. A key up before that answer is told
    -- to the server once it comes, with the press's number (a message sent at once could run there before the press).
    if Air.wait > 0 and RealTime() > Air.till then Air.wait = 0 end
    if OnAir and IsValid(me) then
        local key = VS.ActiveRadioKey()
        local up = key == 0 or not input.IsButtonDown(key)
        local mine = Air.wait == 0
        if up or (mine and not Air.on) then
            local told = up and mine and Air.on
            VS.EndRadioTalk()
            if told then
                SendAirOff()
            elseif up and not mine then
                Air.offBy = RealTime() + 3
            end
        elseif Air.since then
            VS.VoiceBack(Air.since) -- (1.31.2: your normal voice key came up, and the voice with it)
        end
    elseif Air.offBy > 0 and IsValid(me) then
        if RealTime() > Air.offBy then
            Air.offBy = 0
        elseif Air.wait == 0 then
            Air.offBy = 0
            if Air.on and not input.IsButtonDown(VS.ActiveRadioKey()) then SendAirOff() end
        end
    end
    if not MayRadio() then
        if next(Heard) then Heard = {} end
        return
    end
    local ch = VS.GetRadioChannel()
    local deaf = isfunction(VS.GetMuteAll) and VS.GetMuteAll()
    for _, p in ipairs(player.GetAll()) do
        if p ~= me then
            local on = Live.air[p] -- (1.31.2: the channel they are on air on, 0 = they aren't)
            if on ~= nil then on = on == ch else on = p:GetNWBool("VoiceStudio_OnAir", false) and p:GetNWInt("VoiceStudio_Radio", 0) == ch end
            local cant = deaf or p:IsMuted() or (isfunction(VS.GetPersonalVolume) and VS.GetPersonalVolume(p) < 0.01)
            if not on then
                if Heard[p] then
                    Heard[p] = nil
                    surface.PlaySound(RADIO_OFF)
                end
            elseif Heard[p] then
                if cant then Heard[p] = nil end -- (muted during the talk: the sign goes, no click)
            elseif p:IsSpeaking() and not cant then
                Heard[p] = true
                surface.PlaySound(RADIO_ON)
            end
        end
    end
    for p in pairs(Heard) do
        if not IsValid(p) then Heard[p] = nil end
    end
    -- (1.30.0) their names for the RADIO sign, unless the who is talking list hides names here
    Air.names = nil
    if next(Heard) and IsValid(me) and not HideVoiceList(me) then
        local names = {}
        for p in pairs(Heard) do names[#names + 1] = p:Nick() end
        table.sort(names)
        Air.names = table.concat(names, ", ")
    end
end)

-- (1.30.0) WHO IS ON YOUR CHANNEL (!voice -> SETTINGS): the other players on channel ch, sorted by name; of a locked channel
-- only those who may use it (it may have been locked after they picked it). The dead stay on their channel and nothing marks
-- them, so this never tells who is dead.
function VS.RadioPeople(ch)
    local me, list = LocalPlayer(), {}
    local locked = VS.RadioChannelLocked(ch)
    for _, p in ipairs(player.GetAll()) do
        if p ~= me and (Live.radio[p] or p:GetNWInt("VoiceStudio_Radio", 0)) == ch and (not locked or p:GetNWBool("VoiceStudio_RadioAccess", false)) then
            list[#list + 1] = p
        end
    end
    table.sort(list, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
    return list
end

-- Do they talk on your channel right now (you: ON AIR)
function VS.RadioTalks(ply)
    if ply == LocalPlayer() then return OnAir end
    return Heard[ply] == true
end

--------------------------------------------------------------------------------
-- STUCK VOICE: Garry's Mod has a bug of its own (garrysmod-issues #5008): a voice can stay "on" in the game while no
-- sound comes through, often after alt-tab, lag or low FPS, until the game restarts. The game's stopsound clears it,
-- and then the voice key works again. !fixvoice, FIX VOICE in !voice and on the scoreboard, and voice_studio_fix do that,
-- so nobody has to restart. It only stops the voice: starting it from here could open the game's permission window (see
-- the microphone test, cl_players.lua), so the player presses their key once.
-- With "Repair stuck voices by itself" (General) this game also looks for it once a second:
--  * Its own voice is on and its microphone picks up the player's voice (1.24.1; before: on with no key down, which a
--    quiet open microphone is too), or another player's shows for a long time: it asks the server, which knows whether
--    sound arrives, and repairs when the server says so (sv_core.lua, STUCK VOICE).
--  * Its voice key is down but the voice doesn't start: a chat line. TTT2 starts every talk with
--    permissions.EnableVoiceChat, and a "no" in that window can last until the game closes.
--  * (1.31.1) AFTER ALT + TAB: its own voice is still on 2 seconds after the player left the game's window: the same bug, only that
--    the sound does come through, and the others hear somebody who doesn't know it. The microphone is turned off, with a chat
--    line, also when they are back by then. Not what is meant to stay on: open mic, TTT2's toggle modes, and a voice that was on
--    with no voice key down when they left (another addon's toggle).
--  * A player shows as talking without any sound: a small sign that names !fixvoice. It can also be their microphone.
--------------------------------------------------------------------------------
local OWN_STUCK, OTHER_STUCK, SILENT_HINT = 3, 8, 5 -- seconds
local OWN_LOUD = 0.05 -- (1.24.1) your own voice's level that counts as talking (the voice check's "Microphone" line too)
local CHECK_WAIT, CHECK_DONE, CHECK_FAILED = 20, 6, 12 -- seconds the voice check stays: untouched, after it worked, after a failure
local FixedAt, ToldAt, HintedAt = -1000, -100, -100
local OwnOn, KeyNoVoice = 0, 0 -- seconds the own voice is on and heard by its microphone, and the key is down with no voice
local Talkers = {} -- [player] = { asked = RealTime() of the last question, silent = seconds without any sound }
local HintName, HintUntil = "", 0
local Check -- the voice check that runs now (THE VOICE CHECK below)

local function Say(text)
    chat.AddText(Color(56, 189, 248), "[Voice Studio] ", Color(235, 240, 250), text)
end

-- mode: nil = the player asked for it, so the voice check follows; "auto" or "all" = it was done for them: a chat line
function VS.RepairVoice(mode)
    if mode == "auto" and RealTime() - FixedAt < 60 then return end -- it didn't help: not every sound stopped again and again
    FixedAt, OwnOn, KeyNoVoice, HintUntil = RealTime(), 0, 0, 0
    Talkers = {}
    RunConsoleCommand("stopsound")
    if TTT2 and istable(VOICE) then VOICE.isTeam = false end -- its key's release leaves a team voice on
    -- Only with the permission: without it no addon started this voice, and asking could open the game's window.
    -- The player's own key stops it then, and that is the key press this asks for anyway.
    if not isfunction(permissions.IsGranted) or permissions.IsGranted("voicerecord") then Voice(false) end
    VS.RepairVolumes()
    if mode then
        Say(VS.L((mode == "auto") and "fix_auto" or "fix_done"))
    else
        Check = { endAt = RealTime() + CHECK_WAIT, askAt = 0, noStart = 0, noSound = 0, noServer = 0 }
    end
    net.Start(VS.NET_ADMIN)
    net.WriteString("fixed")
    net.SendToServer()
end

concommand.Add("voice_studio_fix", function(_, _, args)
    if args[1] ~= "arrives" then
        VS.RepairVoice(args[1])
    elseif Check then
        Check.server = true -- the server's answer: this player's sound reaches it
    end
end)

-- Is a key down that should keep this player's voice on?
local function VoiceKeyDown(me)
    if isfunction(me.IsActiveTraitor) and me:IsActiveTraitor() and me:KeyDown(IN_SPEED) then return true end -- TTT's team voice
    return OwnVoiceKeyDown() or OwnVoiceKeyDown(true)
end

-- The microphone is meant to stay on with no key down: open mic, the broadcast and radio keys, TTT2's toggle modes
local function MicMeantToStayOn()
    if OpenMic or OnAir or Holding then return true end
    local mode = TTT2 and istable(VOICE) and istable(VOICE.cv) and VOICE.cv.activation_mode
    return mode and mode:GetString() ~= "ptt" or false
end

-- (1.31.1) The microphone off; false: the game refused. Without the permission only the player's own key can have started it,
-- and asking the game for it could open its window (as in VS.RepairVoice), so then that key's own command.
local function CloseMic()
    if TTT2 and istable(VOICE) then VOICE.isTeam = false end -- (its key's release leaves a team voice on)
    if isfunction(permissions.IsGranted) and not permissions.IsGranted("voicerecord") then
        return (pcall(RunConsoleCommand, "-voicerecord")) -- (a command the game blocks is an error)
    end
    Voice(false)
    return true
end

-- AFTER ALT + TAB, ten times a second while your voice is on: was a voice key down when you left the window? The keys are only asked
-- while it is in front: after that the game doesn't see them any more, so "down" can be the very release it missed. (The outside
-- check) Before, it counted for how long no key was down, so a voice still on after a short look at another window was taken for a
-- toggle, and a toggle switched on just before leaving for a stuck voice.
local function LookAtTalk()
    if not MeTalking or MicMeantToStayOn() then return end
    local me = LocalPlayer()
    if not IsValid(me) then return end
    if system.HasFocus() then
        Away.front, Away.keep = RealTime(), false
        if VoiceKeyDown(me) then Away.key, Away.lost = Away.front, false end
    elseif not Away.front then
        return -- (this talk started while you were away)
    elseif Away.key and Away.front - Away.key <= 0.3 then
        Away.lost = true
    elseif not Away.lost then
        Away.keep = true -- (also for the next talk, while you are away: a toggle that starts again at a new round)
    end
end
timer.Create("VoiceStudio_TalkKey", 0.1, 0, LookAtTalk)

-- Once a second: a voice on for no reason (its key came up while you were away, or it started then) for 2 of these looks is ended.
local function LookAway()
    if MicMeantToStayOn() then
        Away.on = 0
        return
    end
    LookAtTalk() -- (first: did you leave with the key down)
    local front = system.HasFocus()
    if front then
        Away.seen, Away.keep = true, false
        if not (MeTalking and Away.lost) then Away.told = false end
    end
    Away.on = (MeTalking and Away.seen and (Away.lost or not (front or Away.keep))) and Away.on + 1 or 0
    if Away.on < 2 then return end
    Away.on = 0
    if not CloseMic() or Away.told then return end
    Away.told = true
    Say(VS.L("fix_away"))
end

-- Would the voice start right now, if the game works? Not while typing, in a menu or with an empty TTT voice battery.
local function CanTalkNow(me)
    if not system.HasFocus() or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
    if vgui.GetKeyboardFocus() ~= nil or me:IsTyping() then return false end
    if istable(VOICE) and isfunction(VOICE.CanSpeak) and not VOICE.CanSpeak() then return false end
    return not (istable(VOICE) and isfunction(VOICE.CanEnable) and not VOICE.CanEnable())
end

local function AskServer(ply)
    net.Start(VS.NET_ADMIN)
    net.WriteString("stuck")
    net.WriteUInt(ply:EntIndex(), 8)
    net.SendToServer()
end

timer.Create("VoiceStudio_StuckVoice", 1, 0, function()
    local peak = MyPeak
    MyPeak = 0
    local me = LocalPlayer()
    if not IsValid(me) or not GetGlobalBool("VoiceStudio_AutoFix", false) then return end
    local now = RealTime()
    LookAway()
    if now - FixedAt < 15 then return end -- a repair needs a moment, and one is enough
    if MicMeantToStayOn() then
        OwnOn, KeyNoVoice = 0, 0
    else
        local key = VoiceKeyDown(me)
        -- (1.24.1) a second counts only when the microphone picked up your voice in it (as the voice check's "Microphone"
        -- line) and still nothing went to the server: an open microphone that stays quiet (another addon's toggle, a
        -- console +voicerecord) sends nothing either, and it was repaired, so turned off (the owner's test, 2026-11-24).
        -- A held voice key counts too now (the review): talking with the key down and nothing reaching the server is the
        -- clearest stuck voice; a talk that arrives is never repaired, as the server sees it (IsStuck).
        OwnOn = (MeTalking and peak >= OWN_LOUD) and OwnOn + 1 or 0
        if OwnOn >= OWN_STUCK then
            OwnOn = 0
            AskServer(me)
        end
        KeyNoVoice = (key and not MeTalking and CanTalkNow(me)) and KeyNoVoice + 1 or 0
        if KeyNoVoice >= 2 and now - ToldAt > 60 then
            KeyNoVoice, ToldAt = 0, now
            local refused = TTT2 and isfunction(permissions.IsGranted) and not permissions.IsGranted("voicerecord")
            Say(VS.L(refused and "fix_permission" or "fix_nomic"))
        end
    end
    for _, p in ipairs(player.GetAll()) do
        if p ~= me and p:IsSpeaking() then
            local t = Talkers[p]
            if not t then
                t = { asked = now, silent = 0 }
                Talkers[p] = t
            end
            if now - t.asked >= OTHER_STUCK then
                t.asked = now
                AskServer(p)
            end
            t.silent = (p:VoiceVolume() < 0.005) and t.silent + 1 or 0
            if t.silent >= SILENT_HINT and now - HintedAt > 60 then
                HintedAt, HintName, HintUntil = now, p:Nick(), now + 8
            end
        else
            Talkers[p] = nil
        end
    end
    for p in pairs(Talkers) do
        if not IsValid(p) then Talkers[p] = nil end
    end
end)

--------------------------------------------------------------------------------
-- THE VOICE CHECK: after a repair a player asked for, a small box says whether it worked. They hold their voice key and
-- talk, and it shows that their microphone gives sound and that the server gets it (the action "arrives" in sv_core.lua).
-- When something fails it shows the one next step for that failure, or the server's reason (VS.VoiceCheckReason).
-- It is drawn on the HUD, so it takes neither the mouse nor the keyboard: the voice key works and the game goes on. It
-- ends by itself. It only tests this player's own voice, so its last line also speaks to whoever can't hear someone.
--------------------------------------------------------------------------------
-- From the chat line a player gets (cl_lang.lua): what no repair changes. (1.29.4) And until when an admin muted this
-- player, for the broadcast's banner.
function VS.VoiceCheckReason(key, a, b)
    if key == "muted_admin" or key == "muted_still" then
        VS.OwnMute = RealTime() + (tonumber(a) or 0) * 60
    elseif key == "mute_over" then
        VS.OwnMute = nil
    end
    if Check and (key == "muted_still" or key == "fix_dead" or key == "fix_blocked" or key == "fix_zcity") then
        Check.reason, Check.endAt = VS.L(key, a, b), RealTime() + CHECK_FAILED
    end
end

hook.Add("Think", "VoiceStudio_VoiceCheck", function()
    local c = Check
    if not c then return end
    local me, now, dt = LocalPlayer(), RealTime(), RealFrameTime()
    if not IsValid(me) or now >= c.endAt then
        Check = nil
        return
    end
    if c.done then return end
    if c.mic and c.server then
        c.done, c.fail, c.endAt = true, nil, now + CHECK_DONE
        return
    end
    if MeTalking and MyLoud >= 0.05 then c.mic = true end
    if MeTalking and c.mic then
        c.noServer = c.noServer + dt
        if now >= c.askAt then
            c.askAt = now + 0.5
            net.Start(VS.NET_ADMIN)
            net.WriteString("arrives")
            net.SendToServer()
        end
    elseif MeTalking then
        c.noSound = c.noSound + dt
    elseif VoiceKeyDown(me) and CanTalkNow(me) then
        c.noStart = c.noStart + dt
    end
    local fail
    if c.noServer >= 4 then
        fail = "check_noserver"
    elseif c.noSound >= 3 then
        fail = "check_nosound"
    elseif c.noStart >= 2 then
        local refused = TTT2 and isfunction(permissions.IsGranted) and not permissions.IsGranted("voicerecord")
        fail = refused and "fix_permission" or "check_nostart"
    end
    if fail ~= c.fail then
        c.fail, c.endAt = fail, now + CHECK_FAILED
    elseif MeTalking and not fail then
        c.endAt = math.max(c.endAt, now + 5)
    end
end)

hook.Add("HUDPaint", "VoiceStudio_VoiceCheck", function()
    local c = Check
    if not c or not VS.UI then return end
    local UI, C, S, H = VS.UI, VS.UI.C, VS.UI.S, VS.UI.H
    local bad = c.reason ~= nil or c.fail ~= nil
    -- (1.29.4) "✔ Voice repaired" in green only once it is known: the microphone gives sound, the server gets it, and
    -- nothing else keeps the voice away. It was there from the start, also above "No sound comes from your microphone".
    local good = c.done and not bad
    local text = c.reason or (c.done and VS.L("check_ok", VS.L("fix_btn"))) or (c.fail and VS.L(c.fail)) or VS.L("check_talk")
    local w, pad = S(480), S(18)
    if text ~= c.text then c.text, c.lines = text, UI.Wrap(text, "VS_Txt", w - pad * 2) end
    local lineH, rowH = UI.LineH("VS_Txt"), H("VS_Txt") + S(6)
    local h = S(14) + H("VS_Big") + S(6) + #c.lines * lineH + S(12) + S(8) + S(12) + rowH * 2 + S(10)
    local x, y = math.floor((ScrW() - w) / 2), math.floor(ScrH() * 0.16)
    local e = S(2)
    surface.SetAlphaMultiplier(math.Clamp((c.endAt - RealTime()) / 0.4, 0, 1))
    draw.RoundedBox(S(10) + e, x - e, y - e, w + e * 2, h + e * 2, (good and C.green) or (bad and C.amber) or C.accent)
    draw.RoundedBox(S(10), x, y, w, h, Color(16, 19, 26, 245))
    local ty = y + S(14)
    draw.SimpleText(good and ("✔ " .. VS.L("check_title")) or VS.L("check_name"), "VS_Big", x + pad, ty, good and C.green or C.text)
    ty = ty + H("VS_Big") + S(6)
    for i, l in ipairs(c.lines) do
        draw.SimpleText(l, "VS_Txt", x + pad, ty + (i - 1) * lineH, bad and C.amber or C.text)
    end
    ty = ty + #c.lines * lineH + S(12)
    local barW, barH = w - pad * 2, S(8)
    draw.RoundedBox(math.floor(barH / 2), x + pad, ty, barW, barH, C.line)
    if MyLoud > 0.01 then
        draw.RoundedBox(math.floor(barH / 2), x + pad, ty, math.max(barH, barW * MyLoud), barH, C.green)
    end
    ty = ty + barH + S(12)
    local function Row(label, works, failed)
        local d = S(10)
        draw.RoundedBox(math.floor(d / 2), x + pad, ty + math.floor((H("VS_Txt") - d) / 2), d, d, (works and C.green) or (failed and C.red) or C.dim)
        draw.SimpleText(label, "VS_Txt", x + pad + d + S(10), ty, works and C.text or C.sub)
        ty = ty + rowH
    end
    Row(VS.L("check_mic"), c.mic, c.fail == "check_nosound" or c.fail == "check_nostart" or c.fail == "fix_permission")
    Row(VS.L("check_server"), c.server, c.fail == "check_noserver")
    surface.SetAlphaMultiplier(1)
end)

-- The small signs at the bottom of the screen: that MUTE ALL is on (easy to forget), who has the floor (1.30.0: the same,
-- for that player and for the admins), MIC ON while open mic is on, the radio while you are on air or someone on your
-- channel is, and the hint about a player without sound. The dot grows with your voice.
hook.Add("HUDPaint", "VoiceStudio_Signs", function()
    local hint = RealTime() < HintUntil
    if not VS.UI or not (OpenMic or OnAir or next(Heard) or VS.GetMuteAll() or hint or Floor.sign) then return end
    local S, H = VS.UI.S, VS.UI.H
    local loud = MeTalking and MyLoud or 0
    local signs = {}
    if hint then signs[#signs + 1] = { VS.L("fix_hint", HintName), Color(245, 158, 11), 0 } end
    if VS.GetMuteAll() then signs[#signs + 1] = { VS.L("mute_all_on"), Color(220, 55, 55), 0 } end
    if Floor.sign then signs[#signs + 1] = { Floor.sign, Color(245, 158, 11), Floor.mine and loud or (Floor.talks and 0.5 or 0) } end
    if OpenMic then signs[#signs + 1] = { VS.L("openmic_on", VS.KeyName(VS.ActiveOpenMicKey())), Color(16, 185, 129), loud } end
    if OnAir or next(Heard) then
        -- (1.31.0) the channel's name instead of its number, where it has one
        local ch = VS.GetRadioChannel()
        local name = VS.RadioName(ch)
        local text = VS.L((OnAir and "radio_air" or "radio_in") .. (name and "_name" or ""), name or ch)
        if not OnAir and Air.names then text = text .. ":  " .. Air.names end -- (1.30.0)
        signs[#signs + 1] = OnAir and { text, Color(245, 158, 11), loud } or { text, Color(56, 189, 248), 0.5 }
    end
    -- (1.30.0) as many in a row as the screen has room for (names make them longer); the rest under it, as the voice mode
    -- display is right above
    local h, gap, room = H("VS_Bdg") + S(10), S(8), ScrW() - S(40)
    local rows = { { w = -gap } }
    for _, sign in ipairs(signs) do
        sign.w = VS.UI.TextW("VS_Bdg", sign[1]) + S(38)
        if sign.w > room then sign[1], sign.w = VS.UI.FitText(sign[1], "VS_Bdg", room - S(38)), room end
        local r = rows[#rows]
        if r[1] and r.w + gap + sign.w > room then
            r = { w = -gap }
            rows[#rows + 1] = r
        end
        r[#r + 1] = sign
        r.w = r.w + gap + sign.w
    end
    local y = ScrH() - S(84) - h
    for _, r in ipairs(rows) do
        local x = math.floor((ScrW() - r.w) / 2)
        for _, sign in ipairs(r) do
            draw.RoundedBox(math.floor(h / 2), x, y, sign.w, h, Color(16, 19, 26, 230))
            local d = S(8) + math.floor(S(6) * sign[3])
            draw.RoundedBox(math.floor(d / 2), x + S(16) - math.floor(d / 2), y + math.floor((h - d) / 2), d, d, sign[2])
            draw.SimpleText(sign[1], "VS_Bdg", x + S(28), y + h / 2, Color(238, 242, 250), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + sign.w + gap
        end
        y = y + h + gap
    end
end)

