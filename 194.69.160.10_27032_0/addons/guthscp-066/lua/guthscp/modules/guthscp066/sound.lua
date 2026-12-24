-- oink.industries
-- lua source: addons/guthscp-066/lua/guthscp/modules/guthscp066/sound.lua
local guthscp = _G.guthscp
local M = guthscp.modules.guthscp066
local R = guthscp.ld_sweps
local message = "LD.SCP066.Sound"
local workshopSounds = {
    ["066/beethoven.wav"] = true,
    ["066/notes1.wav"] = true,
    ["066/notes2.wav"] = true,
    ["066/notes3.wav"] = true,
    ["066/roll.wav"] = true,
}

if SERVER then
    resource.AddWorkshop("1397618885") -- SCP 066 SWEP : modele, textures et sons
    util.AddNetworkString(message)

    -- Diffuse le choix du serveur aux auditeurs proches (Module, Player, string -> nil).
    function M.play_sound(module, ply, key)
        if not R.option(module, "sounds_enabled") then return end
        local choices = R.option(module, key)
        if not istable(choices) or #choices == 0 then return end
        local path = choices[math.random(#choices)]
        if not isstring(path) or path == "" or #path > 200 or path:find(":", 1, true) or path:find("..", 1, true) then return end
        local origin = ply:WorldSpaceCenter()
        net.Start(message)
        net.WriteVector(origin)
        net.WriteString(path)
        net.WriteString(key)
        net.WriteUInt(math.floor(R.option(module, "sound_level")), 7)
        net.WriteUInt(math.floor(R.option(module, "sound_pitch")), 8)
        net.WriteFloat(R.option(module, "sound_volume"))
        net.SendPAS(origin)
    end
else
    local fallbackSounds = {
        call_sounds = "buttons/blip1.wav",
        sting_sounds = "ambient/energy/zap1.wav",
        wave_sounds = "ambient/alarms/klaxon1.wav",
    }

    -- Résout le son configuré dans le contenu du client (string, string -> string|nil).
    function M.resolve_sound(path, key)
        if file.Exists("sound/" .. path, "GAME") or sound.GetProperties(path) then return path end
        return fallbackSounds[key]
    end

    -- Joue le son ou son repli, avec spatialisation des WAV stereo du pack (aucun retour).
    net.Receive(message, function()
        local origin = net.ReadVector()
        local path = net.ReadString()
        local key = net.ReadString()
        local level = net.ReadUInt(7)
        local pitch = net.ReadUInt(8)
        local volume = net.ReadFloat()
        path = M.resolve_sound(path, key)
        if workshopSounds[path] then path = ")" .. path end
        if path then sound.Play(path, origin, level, pitch, volume) end
    end)
end

