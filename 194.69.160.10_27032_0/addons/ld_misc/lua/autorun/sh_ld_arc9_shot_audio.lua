-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/sh_ld_arc9_shot_audio.lua
if SERVER then AddCSLuaFile() end

local maxSoundLevel = CreateConVar(
    "ld_arc9_shot_soundlevel", "77", {FCVAR_ARCHIVE, FCVAR_REPLICATED},
    "Maximum sound level for ARC9 shots. 0 restores ARC9 audio, including distant layers.",
    0, 149
)

local distantSounds = {
    shootdistant = true,
    shootdistantindoor = true,
}

local nearbySounds = {
    shootsound = true,
    shootlayer = true,
    shootsoundindoor = true,
    shootlayerindoor = true,
    shootlooptail = true,
    shootlooptailindoor = true,
    shootlooptailsilenced = true,
    shootlooptailindoorsilenced = true,
}

-- _weapon (Weapon) et soundData (table) sont fournis par ARC9 sur les deux realms.
-- Retourne une table à émettre ou nil pour laisser ARC9 utiliser ses données d'origine.
hook.Add("ARC9_HookP_TranslateSound", "LD.Misc.ARC9ShotAudio", function(_weapon, soundData)
    local limit = maxSoundLevel:GetInt()
    if limit == 0 then return end

    if distantSounds[soundData.name] then
        -- PlayTranslatedSound ignore une table sans champ sound.
        return {}
    end

    if not nearbySounds[soundData.name] then return end
    local level = soundData.level or 75
    if level > 0 and level <= limit and not soundData.networktoeveryone then return end

    -- ARC9 réutilise ses tables de son entre deux tirs.
    local adjustedSound = table.Copy(soundData)
    adjustedSound.level = level > 0 and math.min(level, limit) or limit
    adjustedSound.networktoeveryone = false
    return adjustedSound
end)

