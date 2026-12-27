-- oink.industries
-- lua source: @militaryrp/gamemode/modules/voice_modes/sh_voice.lua
ParadoxMRP.VoiceModes = ParadoxMRP.VoiceModes or {}

local Voice = ParadoxMRP.VoiceModes

Voice.Modes = ParadoxMRP.Settings.voiceModes
Voice.NET_SYNC = "ParadoxMRP:VoiceModeSync"
Voice.SyncAction = {SNAPSHOT = 1, UPDATE = 2, RESYNC_VMOD = 3}
Voice.SyncActionBits = 2
Voice.SyncCountBits = 8
Voice.UserIDBits = 32
Voice.ModeBits = 2
Voice.ResyncAttemptBits = 3


Voice.RadioKeep3DRange = 300

function Voice.GetModeID(ply)
local id = IsValid(ply) and ply:GetVoiceMode()

return Voice.Modes[id] and id or Paradox.Voice.DEFAULT_MODE
end

function Voice.GetMode(ply)
return Voice.Modes[Voice.GetModeID(ply)]
end

function Voice.GetModeLabel(ply)
return Voice.GetMode(ply).label
end


function Voice.GetRootVehicle(ply)
if not IsValid(ply) or not ply:InVehicle() then return end

if ply.lvsGetVehicle then
local lvs = ply:lvsGetVehicle()

if IsValid(lvs) then return lvs end
end

local seat = ply:GetVehicle()

if not IsValid(seat) then return end

local root, parent = seat, seat:GetParent()

for _ = 1, 4 do
if not IsValid(parent) then break end

root, parent = parent, parent:GetParent()
end

return root
end

