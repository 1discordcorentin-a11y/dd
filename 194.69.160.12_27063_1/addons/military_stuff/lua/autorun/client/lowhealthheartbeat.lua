-- oink.industries
-- lua source: addons/military_stuff/lua/autorun/client/lowhealthheartbeat.lua
local currentSound = nil
local nextSoundTime = 0

local function playSound(soundPath, volume)
    if currentSound then
        currentSound:Stop()
        currentSound = nil
    end

    currentSound = CreateSound(LocalPlayer(), soundPath)
    currentSound:SetSoundLevel(0)
    currentSound:PlayEx(volume, 100)

    -- Set the time when the sound should finish playing
    nextSoundTime = CurTime() + SoundDuration(soundPath)
end

local function fadeOutSound()
    if currentSound then
        currentSound:Stop()
        currentSound = nil
    end
end

hook.Add("Think", "CheckPlayerHealth", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if nextSoundTime < CurTime() then
        if ply:Health() < 40 and ply:Health() >= 25 then
            playSound("lowhealthheartbeat/heartbeat1loop.wav", 0.3)
        elseif ply:Health() < 25 and ply:Health() >= 10 then
            playSound("lowhealthheartbeat/heartbeat2loop.wav", 0.6)
        elseif ply:Health() < 10 then
            playSound("lowhealthheartbeat/heartbeat3loop.wav", 0.8)
        elseif ply:Health() >= 40 then
            fadeOutSound()
        end
    end

    -- Check if player is dead
    if not ply:Alive() then
        fadeOutSound()
    end
end)

