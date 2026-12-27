-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/escape/sh_alarm.lua
-- Prison alarm: rings for everyone at the FIRST escape of the round only (user 2026-12-22).
-- The server only shares the time it ends (Global2 float "jb_alarm_until", 0 = silent), so a player who joins
-- in the middle hears the rest of it, and the end of the round cuts it.
JailBreak.Alarm = {
    duration = 30, -- seconds
    loudFor = 6, -- seconds at full volume, then quieter so that voices stay easy to hear
    quiet = 0.45, -- share of the volume after that
    fadeOut = 2, -- seconds, at the end
    file = "jailbreak/alarm.wav", -- our own sound, loops by itself (cue point in the file)
}

if SERVER then
    resource.AddFile("sound/" .. JailBreak.Alarm.file)

    local function Ring(seconds) SetGlobal2Float("jb_alarm_until", seconds > 0 and CurTime() + seconds or 0) end

    -- JailBreak.AlarmRung is not a local: a Lua refresh in the middle of a round must not allow a second alarm
    JailBreak.AddHook("JailBreak:PlayerEscaped", function(self)
        if self.AlarmRung then return end
        self.AlarmRung = true
        Ring(self.Alarm.duration)
    end, "Alarm_FirstEscape")

    JailBreak.AddHook("JailBreak:RoundStart", function(self)
        self.AlarmRung = nil
        Ring(0)
    end, "Alarm_Reset")

    JailBreak.AddHook("JailBreak:RoundEnd", function() Ring(0) end, "Alarm_Stop")

    -- Superadmin: rings now, again to stop. Does not use up the alarm of the round.
    concommand.Add("jb_alarm_test", function(ply)
        if not JailBreak:CanTest(ply) then return end
        local ringing = GetGlobal2Float("jb_alarm_until", 0) > CurTime()
        Ring(ringing and 0 or JailBreak.Alarm.duration)
        JailBreak:AdminLog(ply, (ringing and "a coupé" or "a lancé") .. " l'alarme (jb_alarm_test)")
    end)
    return
end

local cvVolume = CreateClientConVar("jb_alarm_volume", "0.5", true, false, "Volume de l'alarme d'évasion (0 à 1)", 0, 1)

-- Volume of the alarm with this many seconds left, 0 = silent
local function Volume(left)
    local cfg = JailBreak.Alarm
    if left <= 0 or (JailBreak.Intro and JailBreak.Intro.Active) then return 0 end -- silent in the join menu
    local level = cfg.duration - left < cfg.loudFor and 1 or cfg.quiet
    return cvVolume:GetFloat() * level * math.min(1, left / cfg.fadeOut)
end

-- JailBreak.AlarmSound is not a local: after a Lua refresh the sound already playing can still be stopped
timer.Create("JailBreak:Alarm", 0.25, 0, function()
    local volume = Volume(GetGlobal2Float("jb_alarm_until", 0) - CurTime())
    local snd = JailBreak.AlarmSound
    if volume <= 0 then
        if snd then snd:Stop() end
        JailBreak.AlarmSound = nil
        return
    end
    if snd then
        snd:ChangeVolume(volume, 0.25)
        return
    end
    if not IsValid(LocalPlayer()) then return end
    snd = CreateSound(LocalPlayer(), JailBreak.Alarm.file)
    snd:SetSoundLevel(0) -- everywhere at the same volume
    snd:PlayEx(volume, 100)
    JailBreak.AlarmSound = snd
end)

