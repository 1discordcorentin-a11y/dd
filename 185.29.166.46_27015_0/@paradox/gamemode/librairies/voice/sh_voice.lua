-- oink.industries
-- lua source: @paradox/gamemode/librairies/voice/sh_voice.lua
Paradox.Voice = {
Ranges = {150, 500, 900},
DEFAULT_MODE = 2,
}

local Voice = Paradox.Voice

Paradox.RegisterPlayerVar("voiceMode", Paradox.Types.SHORT, {
nullable = false,
defaultValue = Voice.DEFAULT_MODE,
globalShare = false,
saveSQL = false,
})

if SERVER then return end

local lastSendAt = -0.25

function Voice.CycleLocalMode()
local ply = LocalPlayer()
if not ply:InChar() then return false end
local now = CurTime()
if now - lastSendAt < 0.25 then return false end

lastSendAt = now
net.Start("Paradox:SetVoiceMode")
net.WriteUInt(ply:GetVoiceMode() % #Voice.Ranges + 1, 2)
net.SendToServer()
return true
end

