-- oink.industries
-- lua source: lua/voice_studio/cl_voice.lua
-- Voice Studio (client): sets the voice volume of every other player = your own volume for them (!voice,
-- cl_players.lua) x the distance fade the server sends (sv_core.lua). (1.26.5) In 3D the fade is made up for the game's
-- own 3D fade, up to 100 %, and (1.27.0) behind a wall for the game's own wall part (see LOUDER 3D VOICES).
--
-- It uses the game's own voice volume per player (Player:SetVoiceVolumeScale, 0-100 %). The game keeps that
-- volume until it closes, also after leaving the server, so it is never read back as "the normal volume":
-- 1.0.0 did that, and one fade that was cut off (leaving mid-round, a map change, a crash) could leave a
-- player quiet or silent for one listener until the game was restarted. Now:
--  * Your volume for each player is saved by Voice Studio itself (data/voice_studio/client_volumes.txt). It is
--    set in !voice or with the scoreboard's own volume control (see SCOREBOARDS below).
--  * Every player Voice Studio looks after is checked and set again when the game has something else: in every
--    frame while they talk or their fade is on its way, else 4 times a second (since 1.18.2; a change in !voice
--    counts in the next frame). That is everyone while proximity voice is on, else only players you turned down
--    (and, since 1.19.5, players another proximity addon turned down: ANOTHER PROXIMITY ADDON below).
--  * A player that is back at 100 % is set to 100 % once and then left alone.
--  * Players left below 100 % are written to data/voice_studio/client_faded.txt, so even after a crash the
--    next session puts them back.
--  * The server only sends the fade of players who are talking and whom you hear (sv_core.lua, VOLUME
--    UPDATES); a player who stops talking keeps their last fade until they talk again.
--  * MUTE ALL in !voice sets every player's volume to 0 this way. The game's own mute is not used: it is kept for
--    the next visit, so a forgotten MUTE ALL would leave everyone muted. This one ends with the map.
-- Console: voice_studio_debug (what your game does with each voice), voice_studio_reset (everyone 100 %).

local VS = VoiceStudio

local FADE_SPEED = 4 -- volume change per second: from silent to full volume in a quarter second
local FADED_FILE = "voice_studio/client_faded.txt"
local VOLUMES_FILE = "voice_studio/client_volumes.txt"

local Owned = false -- the server says proximity voice is on in this gamemode
local Target = {} -- [entity index] = the volume (0-1) the server wants (sent only while that player talks)
local Snap = {} -- [entity index] = true: the first volume of a new talk, set at once instead of faded
local Cur = {} -- [player] = the fade (0-1) now
local TalkStart = {} -- [player] = RealTime() when their voice started reaching this game
local Managed = {} -- [player] = true while Voice Studio sets this player's volume
local Applied = {} -- [player] = { v = the value last set, at = when }: a value the game doesn't take is retried once a second
local LastHeard = {} -- [player] = RealTime() when their voice last reached this game (for voice_studio_debug)
local MutedAll = false -- MUTE ALL in !voice
local Hot = {} -- [player] = true: looked at in every frame (talking, or a fade on its way); everyone else 4 times a second
local NextAll = 0 -- RealTime() of the next look at everyone (0 = in the next frame)
local Louder = {} -- (1.26.5) [entity index] = the player whose voice the server marks as louder now (LOUDER 3D VOICES)
local Wall = {} -- (1.27.0) [entity index] = that player, while the server's wall test finds a wall between (WALLS)
local WallFactor = 0.4 -- (1.27.0) the gamemode's "Volume behind a wall", 0-1, as the server last sent it
local WallGain = {} -- (1.27.0) [player] = { g = the game's own wall part (VS.GameWallGain), at = when it was looked at }
local Held = {} -- (1.26.5) [player] = true: their voice went on while this game stood still: not louder until it ends
local LastFrame = RealTime() -- (1.26.5) when the Think hook below last ran
local ViewPos, ViewAt = nil, -100 -- (1.26.5) where this game hears from (its camera, as last drawn), and when
local Got = {} -- (1.26.5) the entity indexes of one volume message, in order (reused)

--------------------------------------------------------------------------------
-- ANOTHER PROXIMITY ADDON IN THE PLAYER'S GAME: Enhanced Proximity Voice Chat (Workshop 3293939372) sets every
-- player's voice volume itself, 4 times a second, through Player:SetVoiceVolumeScale (a timer and two hooks in each
-- player's game). Voice Studio keeps that function for scoreboards as "your own volume for this player" (SCOREBOARDS
-- below), so up to 1.19.4 that addon's distance numbers were saved as the player's own choices, on every server.
-- Now a call that comes from that addon's file is never the player's own volume:
--  * where Voice Studio's proximity voice is on, the call is dropped, that addon's timer is paused and its two hooks are
--    taken out (TakeOverRival), like its server half (sv_core.lua, TAKE_OVER);
--  * where it is off and that addon decides, its number is kept in Rival and used as the fade (Update), times the
--    player's own volume. So Voice Studio stays the only code that sets the game's volume, and MUTE ALL, the list of
--    players left quiet and the reset when leaving keep working.
-- The addon is found by its file name in the call stack (debug.getinfo), by its timer and by its hook names.
--------------------------------------------------------------------------------
local Rival = {} -- [player] = the volume (0-1) that addon's file last asked for (only kept while Owned is off)
local RivalCalls = 0 -- how many such calls came (voice_studio_debug)
local RIVAL_FILES = { "sergeantproximityvoicechat" } -- lower case, part of the file's path
local RIVAL_TIMER = "Update EPVC"
local RIVAL_HOOKS = { { "PlayerStartVoice", "EPVC ClientVoiceFilterStart" }, { "PlayerEndVoice", "EPVC ClientVoiceFilterEnd" } }
VS.RivalHooks = VS.RivalHooks or {} -- [hook name] = that addon's function while it is out (kept over a Lua refresh)
local GetInfo = debug and debug.getinfo

--------------------------------------------------------------------------------
-- (1.23.2) Z-CITY IN THE PLAYER'S GAME: Z-City (Workshop 3657285193) sets players' voice volumes itself through
-- Player:SetVoiceVolumeScale: for every animated player in almost every frame (its mouth animation, in
-- lua/homigrad/cl_utility.lua: its own saved volume for that player or 100 %, 0 with its "Mute all", 0 for the dead with
-- "Mute spectators", for a moment while they talk 50 % behind a wall or 25 % under water, never above its own number),
-- and from its scoreboard (in gamemodes/zcity/gamemode/cl_init.lua: its volume slider, Mute all, Mute spectators, at
-- join). Up to 1.23.1 each call
-- was saved as the player's own !voice volume: !voice snapped back at once, and Z-City's zeros followed the player to
-- every other Voice Studio server. Now such a call is Z-City's number for that player (ZCity), kept only while playing,
-- never saved, and used as one more factor: your own volume x Voice Studio's fade x Z-City's number, with Voice Studio's
-- proximity voice on or off (they are the player's own choices on Z-City's scoreboard; Z-City saves its slider itself).
-- The same number again costs nothing; a new one gets that player looked at in the next frame (Hot). Calls for bots and
-- for yourself go to the game as before. Kept in VoiceStudio over a Lua refresh of this file (players Z-City doesn't
-- animate would otherwise lose its 0 until its next call). Old own volumes that were Z-City's numbers: ZCityOld below.
--------------------------------------------------------------------------------
VS.ZCityVolumes = VS.ZCityVolumes or {}
local ZCity = VS.ZCityVolumes -- [player] = the volume (0-1) Z-City's files last asked for, when below 100 %
local ZCityCalls = 0 -- how many such calls came (voice_studio_debug)
local ZCityLast = {} -- [player] = the number Z-City's files sent in their last call for that player (1 = 100 %)
local ZCityChecked = {} -- [player] = the number last looked at as Z-City's slider for them, false: none yet (ZCityOld)
local ZCITY_FILES = { "zcity/gamemode/cl_init", "homigrad/cl_utility" } -- lower case, part of the file's path
local Sources = {} -- [a file's source, as debug.getinfo gives it] = "rival", "zcity" or false (looked up once)

-- (1.23.5) Is the running gamemode zcity, or one made from it (like sv_core.lua's ZC.IsZCity)? Kept in ZCityHere, looked
-- up again with Z-City's talk start (ApplyZCityStart below: at load, when proximity voice goes on or off, every 2
-- seconds; a gamemode made from zcity is only known once its table is there). Outside zcity Z-City's volume calls are no factor: its volume slider and Mute all only exist on
-- zcity's own scoreboard, and its short dip behind walls and under water came on top of Voice Studio's own (and could
-- stay when that player stopped being animated right after it).
local function IsZCity()
    if engine.ActiveGamemode() == "zcity" then return true end
    local g = GAMEMODE
    for _ = 1, 8 do
        if not istable(g) then return false end
        if g.FolderName == "zcity" then return true end
        g = g.BaseClass
    end
    return false
end
local ZCityHere = IsZCity()

-- Whose file makes the call into Voice Studio's SetVoiceVolumeScale (or GetVoiceVolumeScale): "rival" (Enhanced
-- Proximity Voice Chat, see above), "zcity" or nil. Seen from here level 1 is this function, 2 the wrapper and 3 whoever
-- called the wrapper (4 and 5: when yet another addon wrapped the function too, or the call came through pcall). Not
-- seen: a call the game-called function itself hands on with "return".
local function Caller()
    if not GetInfo then return nil end
    for level = 3, 5 do
        local info = GetInfo(level, "S")
        if not istable(info) then return nil end
        local src = info.source
        if isstring(src) then
            local who = Sources[src]
            if who == nil then
                local low = string.lower(src)
                who = false
                for _, name in ipairs(RIVAL_FILES) do
                    if string.find(low, name, 1, true) then who = "rival" end
                end
                for _, name in ipairs(ZCITY_FILES) do
                    if string.find(low, name, 1, true) then who = "zcity" end
                end
                Sources[src] = who
            end
            if who then return who end
        end
    end
    return nil
end

local PLAYER = FindMetaTable("Player")
local CanScale = isfunction(PLAYER.SetVoiceVolumeScale) and isfunction(PLAYER.GetVoiceVolumeScale)
if not CanScale then
    print("[Voice Studio] This game version can't change a player's voice volume: voices are cut at the range without the fade.")
end
-- The game's own functions. Scoreboards get Voice Studio's versions (see SCOREBOARDS below); kept in
-- VoiceStudio so a Lua refresh doesn't take the wrapped ones for the real ones.
local RealSet = VS.RealSetVolume or PLAYER.SetVoiceVolumeScale
local RealGet = VS.RealGetVolume or PLAYER.GetVoiceVolumeScale
VS.RealSetVolume, VS.RealGetVolume = RealSet, RealGet

--------------------------------------------------------------------------------
-- Saved on this PC: players left below 100 % (SteamID64 list) and your own volume per player
--------------------------------------------------------------------------------
local Faded, Personal = {}, {} -- [SteamID64] = true / volume 0-1
-- (1.23.2) Up to 1.23.1 each of Z-City's volume calls was saved as the player's own volume (see Z-CITY above), so an own
-- volume an older Voice Studio wrote can be Z-City's old number: its slider, or the 0 of its Mute all / Mute spectators,
-- which then followed the player to every server. Such own volumes are on a list (client_zcity_old.txt): at the first
-- start of 1.23.2 every own volume there is, and later every one that differs from what a 1.23.2 or newer copy last wrote
-- (client_volumes_last.txt: another server can still send an older Voice Studio, and the file is this PC's, for every
-- server). When Z-City's files name such a player (the first time here, and whenever a new number comes twice in a row):
-- an own 0 goes (Z-City's Mute all; a 0 chosen in !voice before can't be told apart), an own volume equal to Z-City's
-- slider number goes, a different one stays; while Z-City says 100 % or 0 it can't tell yet. A volume set in !voice now
-- takes the player off. (1.23.3) Only a number sent twice in a row is its slider: while a player talks behind a wall or
-- under water, Z-City sends 50 % (25 % under water), or its slider number when that is lower, at most once every half
-- second, each time right after its slider number and before the next one (its mouth animation sets the slider first);
-- 1.23.2 took that one call for the slider and deleted an own 50 % or 25 % that was the player's own choice.
local ZCITY_OLD_FILE, VOLUMES_LAST_FILE = "voice_studio/client_zcity_old.txt", "voice_studio/client_volumes_last.txt"
local ZCityOld = {} -- [SteamID64] = true
local OnDisk = {} -- [file name] = the text that file holds, as far as this game knows: a save with the same text is skipped
-- A Lua refresh while playing: the copy before this one saves what it knows first (its save may still be waiting), so the
-- two files read here are complete and nothing is written behind this copy's back.
if isfunction(VS.SaveVolumeFiles) then
    VS.SaveVolumeFiles()
    timer.Remove("VoiceStudio_SaveFiles")
end
do
    OnDisk[FADED_FILE] = file.Read(FADED_FILE, "DATA") or ""
    OnDisk[VOLUMES_FILE] = file.Read(VOLUMES_FILE, "DATA") or ""
    for sid in string.gmatch(OnDisk[FADED_FILE], "%d+") do Faded[sid] = true end
    for sid, v in string.gmatch(OnDisk[VOLUMES_FILE], "(%d+)%s+([%d%.]+)") do
        v = tonumber(v)
        if v and v < 0.995 then Personal[sid] = math.Clamp(v, 0, 1) end
    end
    -- (1.23.2, see above) the list, and the own volumes a 1.23.2 or newer copy wrote last (none: every one is listed)
    local old = file.Read(ZCITY_OLD_FILE, "DATA")
    if old then
        OnDisk[ZCITY_OLD_FILE] = old
        for sid in string.gmatch(old, "%d+") do ZCityOld[sid] = true end
    end
    local last, lastSeen = file.Read(VOLUMES_LAST_FILE, "DATA"), {}
    if last then
        OnDisk[VOLUMES_LAST_FILE] = last
        for sid, v in string.gmatch(last, "(%d+)%s+([%d%.]+)") do lastSeen[sid] = v end
    end
    for sid, v in pairs(Personal) do
        if lastSeen[sid] ~= string.format("%.2f", v) then ZCityOld[sid] = true end
    end
end

-- A file is only written when its text changed (since 1.19.5). Where another proximity addon decides, each talk that
-- ends takes the talker off the list of players left quiet and puts them back a moment later (its end hook asks for
-- 100 %, its timer for the distance again), so the list is the same as before. Sorted, because pairs has no fixed order.
local function WriteIfChanged(name, lines)
    table.sort(lines)
    local text = table.concat(lines, "\n")
    if OnDisk[name] == text then return end
    file.CreateDir("voice_studio")
    if file.Write(name, text) ~= false then OnDisk[name] = text end
end

local function SaveFiles()
    WriteIfChanged(FADED_FILE, table.GetKeys(Faded))
    local lines = {}
    for sid, v in pairs(Personal) do lines[#lines + 1] = sid .. " " .. string.format("%.2f", v) end
    WriteIfChanged(VOLUMES_FILE, lines)
    -- (1.23.2, see above) the list, and what the volumes file holds now as this copy wrote it
    WriteIfChanged(ZCITY_OLD_FILE, table.GetKeys(ZCityOld))
    WriteIfChanged(VOLUMES_LAST_FILE, { OnDisk[VOLUMES_FILE] or "" })
end
VS.SaveVolumeFiles = SaveFiles -- (for the next copy of this file, see above)
local function SaveSoon()
    if not timer.Exists("VoiceStudio_SaveFiles") then timer.Create("VoiceStudio_SaveFiles", 1, 1, SaveFiles) end
end
-- (1.23.2) the list and the copy of the volumes file as they are now (see above): saved a second later, each file only
-- when its text changed
SaveSoon()

local function SetVolume(ply, v)
    RealSet(ply, v)
    local sid = ply:SteamID64()
    local faded = v < 0.999
    if sid and sid ~= "" and (Faded[sid] == true) ~= faded then
        Faded[sid] = faded or nil
        SaveSoon()
    end
end

-- Your own volume for a player (0-1), used by the !voice menu
function VS.GetPersonalVolume(ply)
    local sid = IsValid(ply) and ply:SteamID64()
    return (sid and Personal[sid]) or 1
end

function VS.SetPersonalVolume(ply, v)
    local sid = IsValid(ply) and ply:SteamID64()
    if not sid or sid == "" then return end
    v = math.Clamp(tonumber(v) or 1, 0, 1)
    v = (v < 0.995) and v or nil
    -- (1.23.2) the same volume again doesn't make everyone looked at in the next frame (a scoreboard may ask in every
    -- frame); the save is still asked for, so a write the game refused is tried again
    if Personal[sid] ~= v then
        Personal[sid] = v
        NextAll = 0
        ZCityOld[sid] = nil -- (1.23.2) chosen now: no old Z-City number (see above)
    end
    SaveSoon()
end

function VS.ResetPersonalVolumes()
    Personal = {}
    ZCityOld = {} -- (1.23.2: no own volume left to look at)
    NextAll = 0
    SaveSoon()
end

function VS.HasPersonalVolumes()
    return next(Personal) ~= nil
end

function VS.GetMuteAll()
    return MutedAll
end

function VS.SetMuteAll(on)
    MutedAll = on == true
    NextAll = 0
end

--------------------------------------------------------------------------------
-- SCOREBOARDS: their own volume controls (TTT: right-click a player's speaker icon, Sandbox and other
-- base scoreboards: mouse wheel on it, and any other scoreboard that uses these two functions) set and show
-- "your own volume" for that player, the same one as in !voice. Without this, Voice Studio would set the
-- volume back the next frame. Bots keep the game's functions.
--------------------------------------------------------------------------------
if CanScale then
    PLAYER.SetVoiceVolumeScale = function(ply, v)
        local who = Caller()
        -- the other proximity addon (see above): never the player's own volume, and never set from here
        if who == "rival" then
            RivalCalls = RivalCalls + 1
            if not Owned and IsValid(ply) and ply ~= LocalPlayer() and not ply:IsBot() then
                v = math.Clamp(tonumber(v) or 1, 0, 1)
                Rival[ply] = (v < 0.995) and v or nil
            end
            return
        end
        -- (1.23.2) Z-City (see above): its number for that player, one more factor, never saved
        if who == "zcity" then
            ZCityCalls = ZCityCalls + 1
            if IsValid(ply) and ply ~= LocalPlayer() and not ply:IsBot() then
                local num = math.Clamp(tonumber(v) or 1, 0, 1)
                v = (ZCityHere and num < 0.995) and num or nil -- (1.23.5) only in zcity (see IsZCity above)
                if ZCity[ply] ~= v then
                    ZCity[ply] = v
                    Hot[ply] = true
                end
                -- an own volume an older Voice Studio wrote (see above): looked at the first time Z-City names this player
                -- here, and when a new number comes twice in a row (its slider; 1.23.3), until it can tell
                local first = ZCityChecked[ply] == nil
                local twice = ZCityLast[ply] == num and ZCityChecked[ply] ~= num
                ZCityLast[ply] = num
                if first or twice then
                    ZCityChecked[ply] = twice and num or false
                    local sid = ply:SteamID64()
                    if sid and ZCityOld[sid] then
                        local own, slider = Personal[sid], twice and num > 0.005 and num < 0.995
                        if not own or slider or own < 0.005 then
                            ZCityOld[sid] = nil
                            if own and (own < 0.005 or (slider and math.abs(own - num) < 0.005)) then
                                Personal[sid] = nil
                                NextAll = 0
                            end
                            SaveSoon()
                        end
                    end
                end
                return
            end
            return RealSet(ply, v)
        end
        if IsValid(ply) and not ply:IsBot() and ply:SteamID64() then
            VS.SetPersonalVolume(ply, v)
            return
        end
        return RealSet(ply, v)
    end
    PLAYER.GetVoiceVolumeScale = function(ply)
        if IsValid(ply) and not ply:IsBot() and ply:SteamID64() then
            -- (1.23.2) Z-City's files read back their own number (see above; only looked for once Z-City has called)
            if ZCityCalls > 0 and ply ~= LocalPlayer() and Caller() == "zcity" then return ZCity[ply] or 1 end
            return VS.GetPersonalVolume(ply)
        end
        return RealGet(ply)
    end
end

--------------------------------------------------------------------------------
-- TTT2 keeps its own volume and mute per player, and sets them each time a player starts talking, so they would
-- undo what !voice set. Here its scoreboard reads and writes Voice Studio's volume and the game's own mute, the
-- same ones as !voice. (ttt2_voice_scaling and ttt2_voice_duck_spectator don't count then.)
--------------------------------------------------------------------------------
local function ShareWithTTT2()
    if not (TTT2 and istable(VOICE)) then return end -- (set again at every load: after a Lua refresh these must be the new copy's functions)
    VOICE.VoiceStudioVolumes = true
    VOICE.GetPreferredPlayerVoiceVolume = VS.GetPersonalVolume
    VOICE.SetPreferredPlayerVoiceVolume = VS.SetPersonalVolume
    VOICE.GetPreferredPlayerVoiceMuted = function(ply) return ply:IsMuted() end
    VOICE.SetPreferredPlayerVoiceMuted = function(ply, muted) ply:SetMuted(muted) end
    VOICE.UpdatePlayerVoiceVolume = function(ply) return VS.GetPersonalVolume(ply), ply:IsMuted() end
end
hook.Add("PostGamemodeLoaded", "VoiceStudio_TTT2", ShareWithTTT2)
hook.Add("InitPostEntity", "VoiceStudio_TTT2", ShareWithTTT2)
ShareWithTTT2() -- the file was reloaded while playing

--------------------------------------------------------------------------------
-- From the server: on/off for this gamemode, then [entity index, volume 0-100] for the players that changed.
-- Volumes only come for players who are talking and whom you hear; the last one is kept until they talk again.
--------------------------------------------------------------------------------
-- While Voice Studio's proximity voice is on, the other addon's timer is paused and its two hooks are out (kept in
-- VS.RivalHooks); when it is off they come back. Called when Owned changes, when this file loads and every 2 seconds
-- (that addon's file can run again and make them anew). timer.Pause and timer.UnPause return nothing and do nothing
-- when there is nothing to do, so they are never asked for a result.
local function TakeOverRival()
    if not CanScale then return end -- without the game's volume functions nothing is wrapped, and that addon's calls fail by themselves
    local hooks = hook.GetTable()
    if Owned then
        if timer.Exists(RIVAL_TIMER) then
            timer.Pause(RIVAL_TIMER)
            VS.RivalPaused = true
        end
        for _, h in ipairs(RIVAL_HOOKS) do
            local fn = (hooks[h[1]] or {})[h[2]]
            if isfunction(fn) then
                VS.RivalHooks[h[2]] = fn
                hook.Remove(h[1], h[2])
            end
        end
    else
        if VS.RivalPaused then
            timer.UnPause(RIVAL_TIMER)
            VS.RivalPaused = nil
        end
        for _, h in ipairs(RIVAL_HOOKS) do
            local kept = VS.RivalHooks[h[2]]
            if kept then
                -- (a newer one is kept: its file ran again while this one was out)
                if not isfunction((hooks[h[1]] or {})[h[2]]) then hook.Add(h[1], h[2], kept) end
                VS.RivalHooks[h[2]] = nil
            end
        end
    end
end

--------------------------------------------------------------------------------
-- (1.23.5) Z-CITY'S TALK START IN THE PLAYER'S GAME: Z-City's PlayerStartVoice hook "RemoveVoicePanles"
-- (lua/homigrad/zchat/sh_chat.lua, loaded in every gamemode but ixhl2rp) answers true for every other living talker, and
-- for yourself while you are knocked out or brain-damaged. A true ends the game's call before the gamemode's own
-- PlayerStartVoice: in TTT no voice panels and no team colours for living talkers, and no traitor / global voice flag
-- (tvog, TTT2RoleGlobalVoice) from a knocked-out player, so a TTT2 innocent could be heard by nobody and a traitor's team
-- talk could reach everyone near. It can also come before Voice Studio's own start (VS.HeardStart here, VS.MeTalkingStart
-- in cl_hud.lua): then the microphone check said the microphone doesn't start.
--  * Where Voice Studio's proximity voice is on and the gamemode isn't zcity (nor made from it): the hook is out, as its
--    server half is (sv_core.lua, Z-CITY): TTT works like TTT.
--  * In zcity, and wherever Voice Studio is off: a wrapper in its place runs Voice Studio's start first, then gives
--    Z-City's own answer, so Z-City keeps hiding who talks there.
-- Only Z-City's own function counts (found by its file, like ZC.From); another addon's function in the slot (a lag check
-- timing every hook for a while), or a slot other Lua emptied, is left alone. Kept in VoiceStudio (ZCP), so a Lua refresh
-- never wraps the wrapper. Looked at again every 2 seconds: Z-City's file can run again and add its hook anew.
--------------------------------------------------------------------------------
VS.ZCP = VS.ZCP or {}
local ZCP = VS.ZCP
ZCP.Ours = ZCP.Ours or setmetatable({}, { __mode = "k" }) -- every wrapper of every copy of this file
local ZCP_EVENT, ZCP_NAME, ZCP_FILE = "PlayerStartVoice", "RemoveVoicePanles", "zchat/sh_chat" -- (its name as Z-City spells it)

local function ZCityFile(fn)
    if not (isfunction(fn) and GetInfo) then return false end
    local info = GetInfo(fn, "S")
    local src = istable(info) and info.source
    return isstring(src) and string.find(string.lower(src), ZCP_FILE, 1, true) ~= nil
end

ZCP.Wrap = function(ply, ...)
    if isfunction(VS.HeardStart) then pcall(VS.HeardStart, ply) end
    if isfunction(VS.MeTalkingStart) then pcall(VS.MeTalkingStart, ply) end
    local fn = ZCP.Fn
    if not fn then return end
    local ok, a, b = pcall(fn, ply, ...)
    if ok then return a, b end
    -- Z-City's own error: shown once, as the game shows a hook's error, and the gamemode's own start runs
    if not ZCP.Failed then
        ZCP.Failed = true
        ErrorNoHalt("[Voice Studio] Z-City's talk-start hook (" .. ZCP_NAME .. ") failed: " .. tostring(a) .. "\n")
    end
end
ZCP.Ours[ZCP.Wrap] = true

local function ApplyZCityStart()
    ZCityHere = IsZCity()
    local now = (hook.GetTable()[ZCP_EVENT] or {})[ZCP_NAME]
    if now ~= nil and not ZCP.Ours[now] and ZCityFile(now) then ZCP.Fn = now end -- (the newest, when its file ran again)
    if not ZCP.Fn then return end
    local want = ZCP.Wrap
    if Owned and not ZCityHere then want = nil end
    -- the slot is ours to change: Z-City's function, a wrapper, or empty after our own take-out
    local mine = (now == nil and ZCP.Out) or (now ~= nil and ZCP.Ours[now]) or now == ZCP.Fn
    if not mine then
        if now ~= nil then ZCP.Out = nil end -- another addon's function took the slot: an empty slot later is not ours to fill
        return
    end
    if now ~= want then
        if want then hook.Add(ZCP_EVENT, ZCP_NAME, want) else hook.Remove(ZCP_EVENT, ZCP_NAME) end
        ZCP.Out = (want == nil) or nil
    end
end

--------------------------------------------------------------------------------
-- (1.26.5) LOUDER 3D VOICES (sv_core.lua has the whole story). In 3D the game itself makes a voice quieter with
-- distance, on top of the fade. For a talker the server marks (Louder), this game sets the fade divided by what the
-- game's own 3D sound leaves of it at that distance (VS.Game3DVolume), up to 100 %. It is worked out here, because only
-- this game knows:
--  * where it hears from: its camera (GM:CalcView), which in third person, a car or as a spectator isn't at the eyes.
--    Taken while the HUD is drawn (EyePos() is only sure while drawing). When that is older than half a second (the
--    HUD isn't drawn, or another addon's HUDPaint hook returned a value, which stops the others): nothing more.
--  * where it plays the talker: one it isn't sent (dormant, for example behind a closed door, which the server's PVS
--    test doesn't see) stays where this game last had them, or at the map's zero point. Then nothing more.
-- And a voice that went on while this game stood still for more than half a second may go on after the talker's pause
-- as the same voice, which the server thinks a new talk: it isn't made louder until it ends here (Held).
-- (1.27.0) WALLS: for a marked talker with a wall between (Wall, the server's own wall test), the game also takes its own
-- wall part away (VS.GameWallGain, from this game's camera, looked at 10 times a second at most): that is made up for
-- too, but never louder than the same voice in the open (the fade without "Volume behind a wall"). (1.27.1) And never
-- louder than the game's 3D fade times the quieter wall part: only the quieter fade and the quieter wall part count, so
-- far away, where the game's fade is the quieter one, a wall or a closed door (which the game's part doesn't see) counts.
-- (1.27.0) OLD WAY: "Hear it the old way" (voice_studio_oldway, the LIVE CHECK tab): no making up at all, as before
-- 1.26.5, to hear the difference. The server knows too (no limit for a flat voice out of view, and the players this game
-- isn't sent play in 3D again: sv_core.lua). Not kept:
-- it ends with the map. A line at the top of the screen says while it is on.
--------------------------------------------------------------------------------
local OLD_COLOR, OLD_BACK = Color(245, 158, 11), Color(13, 16, 23, 230)
local OLD_TEXT = "VOICE STUDIO: OLD WAY (voices as before 1.26.5) - voice_studio_oldway"
hook.Add("HUDPaint", "VoiceStudio_Listener", function()
    ViewPos, ViewAt = EyePos(), RealTime()
    if VS.OldWay then
        surface.SetFont("VS_Lbl")
        local w, h = surface.GetTextSize(OLD_TEXT)
        local x, y = math.floor((ScrW() - w) / 2), math.floor(ScrH() * 0.05)
        draw.RoundedBox(6, x - 12, y - 6, w + 24, h + 12, OLD_BACK)
        draw.SimpleText(OLD_TEXT, "VS_Lbl", x, y, OLD_COLOR)
    end
end)

-- The game's own wall part for this talker, from where this game hears (looked at again after a tenth of a second)
local function GameWallOf(ply, pos, now)
    local c = WallGain[ply]
    if c and now - c.at < 0.1 then return c.g end
    local g = VS.GameWallGain(ViewPos, pos, ply:GetModelRadius())
    WallGain[ply] = { g = g, at = now }
    return g
end

-- The volume (0-1) for a marked talker whose fade is "fade" (the server's volume, with its wall and water parts)
local function LouderVolume(ply, fade, now)
    local G = VS.Game3DVolume
    if not G or fade <= 0 or Held[ply] or ply:IsDormant() then return fade end
    if not ViewPos or now - ViewAt > 0.5 then return fade end -- (where it hears from isn't known now)
    local pos = ply:GetPos()
    local share = G(ViewPos:Distance(pos))
    if not (share > 0) then return fade end
    local v = fade / share
    -- (1.27.0) WALLS above: at most as loud as in the open (the fade without the wall part)
    if Wall[ply:EntIndex()] == ply and VS.GameWallGain then
        local g = GameWallOf(ply, pos, now)
        if g < 1 then v = math.min(v / g, ((WallFactor > 0) and fade / WallFactor or fade) / share) end
        v = math.min(v, WallFactor / g) -- (1.27.1)
    end
    return math.min(1, v)
end

-- (1.27.0) OLD WAY above: on / off for this map
function VS.SetOldWay(on)
    on = on == true
    VS.OldWay = on or nil
    NextAll = 0
    for ply in pairs(Cur) do
        if IsValid(ply) then Hot[ply] = true end -- (the volumes change at once, in a quarter second)
    end
    net.Start(VS.NET_ADMIN)
    net.WriteString("oldway")
    net.WriteBool(on)
    net.SendToServer()
    print(on and "[Voice Studio] OLD WAY on: voices sound as before 1.26.5 (quieter in 3D, louder out of view) until the next map. voice_studio_oldway turns it off."
        or "[Voice Studio] OLD WAY off: voices sound as in this version again.")
end
concommand.Add("voice_studio_oldway", function(_, _, args)
    local a = string.lower(tostring(args[1] or ""))
    if a == "1" or a == "on" then
        VS.SetOldWay(true)
    elseif a == "0" or a == "off" then
        VS.SetOldWay(false)
    else
        VS.SetOldWay(not VS.OldWay)
    end
end, nil, "Voice Studio: hear voices as before 1.26.5 (on / off, until the next map), to compare")

net.Receive(VS.NET_VOLUME, function()
    local owned = net.ReadBool()
    if owned ~= Owned then
        Owned = owned
        NextAll = 0
        Rival = {} -- on: that addon is out now; off: it starts again and sends its numbers anew
        TakeOverRival()
        ApplyZCityStart() -- (1.23.5)
    end
    local now = RealTime()
    local count = net.ReadUInt(8)
    for k = 1, count do
        local idx = net.ReadUInt(8)
        Got[k] = idx
        Target[idx] = net.ReadUInt(7) / 100
        -- The first volume of a new talk is set at once (no fade), so the first words already have it.
        -- While someone keeps talking, the volume fades smoothly as they move.
        local ply = Entity(idx)
        if not (IsValid(ply) and ply:IsPlayer() and ply:IsSpeaking() and now - (TalkStart[ply] or 0) > 0.6) then
            Snap[idx] = true
        end
        if IsValid(ply) and ply:IsPlayer() and not ply:IsBot() then Hot[ply] = true end
    end
    -- (1.26.5) then, for each of them: may this game play it louder (LOUDER 3D VOICES above). An older server sends
    -- nothing there: not louder. The mark is kept with that player, so one who joins later on the same entity number
    -- doesn't get it.
    for k = 1, count do Louder[Got[k]] = net.ReadBool() and Entity(Got[k]) or nil end
    -- (1.27.0) then, for each of them: a wall between (WALLS above), and the gamemode's "Volume behind a wall". An older
    -- server sends nothing there, which reads as no wall (and 0).
    for k = 1, count do Wall[Got[k]] = net.ReadBool() and Entity(Got[k]) or nil end
    WallFactor = math.Clamp(tonumber(net.ReadUInt(7)) or 0, 0, 100) / 100
end)

-- One player's volume: the fade towards the server's value, times your own volume for them, set when the game has
-- something else. True while the fade is still on its way.
local function Update(ply, now, step)
    local sid = ply:SteamID64()
    local personal = (sid and Personal[sid]) or 1
    local fade, moving = 1, false
    if Owned then
        local idx = ply:EntIndex()
        local target = Target[idx] or 1
        if Held[ply] and not ply:IsSpeaking() then Held[ply] = nil end -- (1.26.5) that voice ended here
        -- (1.26.5, LOUDER 3D VOICES above; 1.27.0: not with OLD WAY)
        if Louder[idx] == ply and not VS.OldWay then target = LouderVolume(ply, target, now) end
        if Snap[idx] or not Cur[ply] then
            fade, Snap[idx] = target, nil
        else
            fade = math.Approach(Cur[ply], target, step)
        end
        Cur[ply] = fade
        moving = fade ~= target
    else
        Cur[ply] = nil
        fade = Rival[ply] or 1 -- where another proximity addon decides, its number is the fade (see the top of this file)
    end
    local zc = ZCity[ply] or 1 -- (1.23.2) Z-City's own number for this player (see Z-CITY above)
    local want = MutedAll and 0 or fade * personal * zc
    if Owned or personal < 1 or MutedAll or fade < 1 or zc < 1 then
        Managed[ply] = true
        -- compared with what the game has now, so a value that was left over is fixed too
        if math.abs(RealGet(ply) - want) > 0.01 then
            local a = Applied[ply]
            if not a then
                Applied[ply] = { v = want, at = now }
                SetVolume(ply, want)
            elseif math.abs(a.v - want) > 0.003 or now - a.at > 1 then
                a.v, a.at = want, now
                SetVolume(ply, want)
            end
        end
    elseif Managed[ply] or (sid and Faded[sid]) then
        -- back to normal (or left below 100 % by an earlier session): 100 % once, then left alone
        Managed[ply], Applied[ply] = nil, nil
        SetVolume(ply, 1)
    end
    return moving
end

-- In every frame only the players who talk or whose fade is on its way (Hot); everyone 4 times a second, which also
-- finds who started talking. (LAG CHECK on 2026-11-08: a look at every player in every frame costs the most of
-- Voice Studio in a player's game, together with the bubbles above heads.)
hook.Add("Think", "VoiceStudio_Fade", function()
    if not CanScale then return end
    local now = RealTime()
    -- (1.26.5) this game stood still for more than half a second: a voice playing now may have gone on through the
    -- talker's pause (LOUDER 3D VOICES above)
    if now - LastFrame > 0.5 then
        for _, p in ipairs(player.GetAll()) do
            if p:IsSpeaking() then Held[p] = true end
        end
    end
    LastFrame = now
    -- nothing to look after: no proximity voice, no own volumes, nobody left quiet
    if not Owned and not MutedAll and next(Managed) == nil and next(Personal) == nil and next(Faded) == nil and next(Rival) == nil
        and next(ZCity) == nil then return end
    local step = RealFrameTime() * FADE_SPEED
    for ply in pairs(Hot) do
        if not IsValid(ply) then
            Hot[ply] = nil
        elseif not Update(ply, now, step) and not ply:IsSpeaking() then
            Hot[ply] = nil
        end
    end
    if now < NextAll then return end
    NextAll = now + 0.25
    local me = LocalPlayer()
    if not IsValid(me) then return end
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= me and not ply:IsBot() and not Hot[ply] then
            -- a quarter second of fade at once: here only a value moves that changed without word from the server
            if Update(ply, now, FADE_SPEED * 0.25) or ply:IsSpeaking() then Hot[ply] = true end
        end
    end
end)

timer.Create("VoiceStudio_Forget", 2, 0, function()
    for ply in pairs(Managed) do
        if not IsValid(ply) then Managed[ply], Cur[ply], Applied[ply] = nil, nil, nil end
    end
    for ply in pairs(Cur) do
        if not IsValid(ply) then Cur[ply] = nil end
    end
    for ply in pairs(Hot) do
        if not IsValid(ply) then Hot[ply] = nil end
    end
    for ply in pairs(Rival) do
        if not IsValid(ply) then Rival[ply] = nil end
    end
    for ply in pairs(ZCity) do
        if not IsValid(ply) then ZCity[ply] = nil end
    end
    for ply in pairs(ZCityChecked) do
        if not IsValid(ply) then ZCityChecked[ply] = nil end
    end
    for ply in pairs(ZCityLast) do
        if not IsValid(ply) then ZCityLast[ply] = nil end
    end
    for ply in pairs(LastHeard) do
        if not IsValid(ply) then LastHeard[ply], TalkStart[ply] = nil, nil end
    end
    for ply in pairs(Held) do
        if not IsValid(ply) then Held[ply] = nil end
    end
    for ply in pairs(WallGain) do
        if not IsValid(ply) then WallGain[ply] = nil end
    end
    TakeOverRival() -- (the other proximity addon's file can run again: its timer and hooks are then new)
    ApplyZCityStart() -- (1.23.5) (so can Z-City's)
end)
TakeOverRival() -- this file was reloaded while playing
ApplyZCityStart()

-- Put everyone back to 100 % so nobody stays quiet on the next server; the file covers the rest
hook.Add("ShutDown", "VoiceStudio_Restore", function()
    if not CanScale then return end
    for ply in pairs(Managed) do
        if IsValid(ply) then SetVolume(ply, 1) end
    end
    SaveFiles()
end)

--------------------------------------------------------------------------------
-- CONSOLE: voice_studio_debug and voice_studio_reset (for every player)
--------------------------------------------------------------------------------
-- (1.23.5) A talk's start, as VS.HeardStart: Z-City's wrapped talk-start hook runs it too (see Z-CITY'S TALK START above),
-- looked up at each call
function VS.HeardStart(ply)
    if IsValid(ply) then
        LastHeard[ply], TalkStart[ply] = RealTime(), RealTime()
        -- looked at in every frame from now on (if another addon's hook answers first, the look 4 times a second finds them)
        if ply ~= LocalPlayer() and not ply:IsBot() then Hot[ply] = true end
    end
end
hook.Add("PlayerStartVoice", "VoiceStudio_Heard", function(ply) VS.HeardStart(ply) end)
hook.Add("PlayerEndVoice", "VoiceStudio_Heard", function(ply)
    if IsValid(ply) then LastHeard[ply] = RealTime() end
end)

local function ConVarText(name)
    local cv = GetConVar(name)
    return cv and cv:GetString() or "?"
end

-- Volumes are only shown for players heard in the last 10 seconds: a volume tells how far someone is,
-- and you know that anyway from hearing them
concommand.Add("voice_studio_debug", function()
    local me = LocalPlayer()
    print(string.format("[Voice Studio] proximity voice in this gamemode: %s | voice_enable %s | voice_scale %s | can change volumes: %s | MUTE ALL: %s",
        Owned and "ON" or "OFF", ConVarText("voice_enable"), ConVarText("voice_scale"), tostring(CanScale), MutedAll and "ON" or "off"))
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= me then
            local line = string.format("  %-24s muted by you: %-3s | your volume (!voice): %3d %%", string.sub(ply:Nick(), 1, 24),
                ply:IsMuted() and "YES" or "no", math.Round(VS.GetPersonalVolume(ply) * 100))
            -- (1.23.2) Z-City's own number for them (its Mute all, Mute spectators or slider)
            if ZCity[ply] then line = line .. string.format(" | Z-City: %d %%", math.Round(ZCity[ply] * 100)) end
            local heard = LastHeard[ply]
            if ply:IsSpeaking() then
                line = line .. " | talking now"
            elseif heard and RealTime() - heard < 10 then
                line = line .. string.format(" | heard %d s ago", math.floor(RealTime() - heard))
            else
                line = line .. " | not heard in the last 10 s"
            end
            if (heard and RealTime() - heard < 10) or ply:IsSpeaking() then
                line = line .. string.format(" | volume now %d %%", math.Round((CanScale and RealGet(ply) or 1) * 100))
                if Owned then
                    local idx = ply:EntIndex()
                    line = line .. string.format(" (distance fade %d %%", math.Round((Target[idx] or 1) * 100))
                    -- (1.26.5) LOUDER 3D VOICES above, (1.27.0) with WALLS and OLD WAY
                    if Louder[idx] == ply then
                        if VS.OldWay then
                            line = line .. ", louder in 3D: not now (OLD WAY is on: voice_studio_oldway)"
                        elseif Held[ply] then
                            line = line .. ", louder in 3D: not until this voice ends (your game stood still)"
                        elseif ply:IsDormant() then
                            line = line .. ", louder in 3D: not now (their position isn't sent to you)"
                        elseif not ViewPos or RealTime() - ViewAt > 0.5 then
                            line = line .. ", louder in 3D: not now (your HUD isn't drawn, so where you hear from isn't known)"
                        else
                            line = line .. string.format(", louder in 3D: %d %%", math.Round(LouderVolume(ply, Target[idx] or 1, RealTime()) * 100))
                            -- (1.27.0) WALLS above
                            if Wall[idx] == ply and VS.GameWallGain then
                                line = line .. string.format(", behind a wall: the game's own wall part %d %%",
                                    math.Round(GameWallOf(ply, ply:GetPos(), RealTime()) * 100))
                            end
                        end
                    end
                    line = line .. ")"
                end
            end
            -- (1.29.4) how high their icon sits, and whether that was read from their model (cl_hud.lua)
            if VS.Head and VS.Head.Text then line = line .. VS.Head.Text(ply) end
            print(line)
        end
    end
    -- the other proximity addon in this game (see the top of this file): the only way to see that part work in game
    local hooksOut = 0
    for _ in pairs(VS.RivalHooks) do hooksOut = hooksOut + 1 end
    if RivalCalls > 0 or hooksOut > 0 or VS.RivalPaused or timer.Exists(RIVAL_TIMER) then
        print(string.format("  Enhanced Proximity Voice Chat is in this game too: its timer %s | its hooks taken out: %d of %d | volume calls from its file: %d (none of them is saved as your own volume)",
            (not timer.Exists(RIVAL_TIMER)) and "is not there" or (VS.RivalPaused and "is paused by Voice Studio" or "runs"), hooksOut, #RIVAL_HOOKS, RivalCalls))
    end
    -- (1.23.2) Z-City (see Z-CITY at the top of this file)
    if ZCityCalls > 0 then
        print(string.format("  Z-City is in this game too: volume calls from its files: %d (in zcity its Mute all, Mute spectators and volume slider count as one more factor; none of them is saved as your own volume)", ZCityCalls))
    end
    -- (1.23.5) Z-City's talk start (see Z-CITY'S TALK START above)
    if ZCP.Fn then
        local now = (hook.GetTable()[ZCP_EVENT] or {})[ZCP_NAME]
        print("  Z-City's talk-start hook (" .. ZCP_NAME .. "): " .. ((now == nil and ZCP.Out) and "taken out here, so the gamemode's own talk start runs"
            or (now ~= nil and ZCP.Ours[now]) and "wrapped: Voice Studio's start runs first, then Z-City's answer"
            or (now == nil) and "gone (other Lua took it out)" or "another addon's function is in its place"))
    end
    print("  'not heard' while that player talks = the server doesn't send you their voice (range, gamemode rules,")
    print("  a gag, or a Steam block). 'muted by you: YES' = unmute them in !voice. voice_studio_reset = all to 100 %.")
end)

-- !fixvoice (cl_hud.lua): everything this game knows about the volumes starts again. Each player's own volume stays,
-- and the server sends the fades again.
function VS.RepairVolumes()
    if CanScale then
        for _, ply in ipairs(player.GetAll()) do
            if ply ~= LocalPlayer() and not ply:IsBot() then RealSet(ply, 1) end
        end
    end
    Target, Snap, Cur, Applied, Louder, Held = {}, {}, {}, {}, {}, {}
    Wall, WallGain = {}, {} -- (1.27.0)
    NextAll = 0
end

function VS.ResetAllVolumes()
    if CanScale then
        for _, ply in ipairs(player.GetAll()) do
            if ply ~= LocalPlayer() and not ply:IsBot() then RealSet(ply, 1) end
        end
    end
    Cur, Managed, Applied, Faded, Personal = {}, {}, {}, {}, {}
    ZCityOld = {} -- (1.23.2: no own volume left to look at)
    NextAll = 0
    SaveFiles()
end

concommand.Add("voice_studio_reset", function()
    VS.ResetAllVolumes()
    print("[Voice Studio] Every player's voice volume is 100 % again." .. (Owned and " (The proximity fade starts again from there.)" or ""))
end)

--------------------------------------------------------------------------------
-- (1.27.0) NOT SENT (sv_core.lua): which players this game isn't sent right now (dormant: far away, or behind a closed
-- door, which the server's own view test doesn't know about). Told when that changes, at most 4 times a second, after
-- "ready". (A changed game can only make voices flat for itself this way, never let it hear more.)
--------------------------------------------------------------------------------
local Readied = false -- "ready" was said
local UnsentTold = nil -- the list as last told ("3,7,12")
local NextUnsent = 0
local Unsent = {} -- (reused)
hook.Add("Think", "VoiceStudio_Unsent", function()
    if not Readied then return end
    local now = RealTime()
    if now < NextUnsent then return end
    NextUnsent = now + 0.25
    local me = LocalPlayer()
    if not IsValid(me) then return end
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        if p ~= me and p:IsDormant() then
            n = n + 1
            Unsent[n] = p:EntIndex()
        end
    end
    for i = #Unsent, n + 1, -1 do Unsent[i] = nil end
    table.sort(Unsent)
    local key = table.concat(Unsent, ",")
    if key == UnsentTold then return end
    UnsentTold = key
    net.Start(VS.NET_ADMIN)
    net.WriteString("unsent")
    net.WriteUInt(n, 8)
    for i = 1, n do net.WriteUInt(Unsent[i], 8) end
    net.SendToServer()
end)

-- The server only sends volumes to players whose game has loaded this file
local function SayReady()
    net.Start(VS.NET_ADMIN)
    net.WriteString("ready")
    net.SendToServer()
    -- (1.27.0) a game that says ready again (this file reloaded) tells the rest again too
    Readied, UnsentTold, NextUnsent = true, nil, 0
    if VS.OldWay then
        net.Start(VS.NET_ADMIN)
        net.WriteString("oldway")
        net.WriteBool(true)
        net.SendToServer()
    end
end
hook.Add("InitPostEntity", "VoiceStudio_Ready", SayReady)
if IsValid(LocalPlayer()) then SayReady() end -- the file was reloaded while playing

