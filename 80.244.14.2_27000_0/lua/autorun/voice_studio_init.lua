-- oink.industries
-- lua source: lua/autorun/voice_studio_init.lua
-- Voice Studio - loader
-- Proximity voice for any gamemode: a talk range with a smooth fade, one profile per gamemode and an
-- in-game admin menu (!voiceconfig).
-- Code: lua/voice_studio/   Settings: data/voice_studio/ (edited in game, nothing to configure here)
local DIR = "voice_studio/"

-- (1.22.0) Uploaded over a running older copy during a map, this file runs again, mostly before the new files are there
-- (sh_studio.lua, cl_gif.lua and cl_studio_*.lua are new in 1.22.0), and the game never runs a file it didn't load at the
-- map's start, nor sends it to players already in. So nothing loads then: the old copy stays in charge until the next
-- map, its version number too (read only while playing), instead of half of each. sv_core.lua checks the same.
if VoiceStudio and VoiceStudio.Version and not (VoiceStudio.Studio and VoiceStudio.Studio.FromCustom) then
    print("[Voice Studio] 1.31.2 was uploaded during a map: it starts at the next map (change the map now).")
    return
end
if not file.Exists(DIR .. "sh_studio.lua", "LUA") then
    -- (1.22.0) A player who joins after such an upload, before the next map, runs this new file with nothing of Voice
    -- Studio loaded, and the server never sent them sh_studio.lua. When a Voice Studio runs on the server (the net message
    -- cl_voice.lua says "ready" on has an id), that old copy still fades their voices: the server sent sh_config.lua and
    -- cl_voice.lua at the map's start, and both work with it (cl_voice.lua talks to the server the same way since 1.19.5:
    -- 1.23.2, 1.23.3 and 1.23.5 only changed what Z-City's code does in the player's own game, 1.26.5 added one value
    -- per player at the end of the volume message (louder in 3D), and 1.27.0 one more per player and one for the
    -- message (a wall, "Volume behind a wall"), which an older cl_voice.lua doesn't read and a newer one reads as "not
    -- louder" and "no wall" when an older server doesn't send them; 1.27.0 also adds two "player -> server" actions
    -- ("unsent", "oldway") that an older server ignores. cl_voice.lua uses VS.Game3DVolume and VS.GameWallGain only where
    -- they are there. sh_config.lua differs from 1.21.1's in texts, two more General settings (adminTips 1.23.0,
    -- iconsWindows 1.26.4, a gamemode setting since 1.27.2), the game's 3D curve (1.26.5; its switch loud3D only in 1.26.5) and wall test (1.27.0), the
    -- blocked-icons limit and the CAMI callback (1.23.0), All gamemodes' key list (1.28.0), the own quick ranges' checks and
    -- General's christmas (1.29.0), the channel names and ULX's commands (1.31.0; made at load, and the older server has no
    -- such commands: then ULX says so), and since 1.24.1 one more net message name for the radio).
    -- Without them that player had no fade at all until the next map.
    if CLIENT and util.NetworkStringToID("VoiceStudio_Admin") ~= 0 then
        include(DIR .. "sh_config.lua")
        include(DIR .. "cl_voice.lua")
        print("[Voice Studio] This server got a newer Voice Studio during the map: it starts at the next map. Until then only the voice fade runs in your game.")
        return
    end
    print("[Voice Studio] voice_studio/sh_studio.lua is missing here: upload every file of Voice Studio, then change the map.")
    return
end
AddCSLuaFile()

VoiceStudio = VoiceStudio or {}
VoiceStudio.Version = "1.31.2"

-- sh_config.lua also loads every language in voice_studio/lang/; sh_studio.lua: the Icon Studio's rules
local SHARED_FILES = { "sh_config.lua", "sh_studio.lua" }
local SERVER_FILES = { "sv_core.lua" }
-- cl_gif.lua cuts GIF pictures into frames (for the Icon Studio's pictures)
local CLIENT_FILES = { "cl_lang.lua", "cl_voice.lua", "cl_menu.lua", "cl_players.lua", "cl_hud.lua", "cl_gif.lua",
    "cl_studio_pics.lua", "cl_studio_draw.lua", "cl_studio_menu.lua" }

if SERVER then
    for _, f in ipairs(SHARED_FILES) do AddCSLuaFile(DIR .. f) end
    for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile(DIR .. f) end
end

for _, f in ipairs(SHARED_FILES) do include(DIR .. f) end
if SERVER then
    for _, f in ipairs(SERVER_FILES) do include(DIR .. f) end
else
    for _, f in ipairs(CLIENT_FILES) do include(DIR .. f) end
end

