-- oink.industries
-- lua source: @militaryrp/gamemode/modules/voice_modes/cl_voice.lua

local Voice = ParadoxMRP.VoiceModes

local ZONE_VISIBLE_SEC = 2.4
local ZONE_FADE_SEC = 0.5
local ZONE_ANIM_SPEED = 10
local EDGE_THICKNESS = 8
local RING_DETAIL_ODD = 35
local FILL_MAX_ALPHA = 48
local EDGE_MAX_ALPHA = 185
local TOAST_DURATION = 2.2

local MODE_COLORS = {
[1] = Color(120, 195, 255),
[2] = Color(45, 107, 176),
[3] = Color(237, 143, 131),
}

local defaultMode = Paradox.Voice.DEFAULT_MODE
local defaultRange = (Voice.Modes[defaultMode] and Voice.Modes[defaultMode].range)
or Paradox.Voice.Ranges[defaultMode]
local defaultColor = MODE_COLORS[defaultMode] or MODE_COLORS[2]

local pending, ringCharacter
local ringMode = defaultMode
local currentRadius = defaultRange
local targetRadius = defaultRange
local curR, curG, curB = defaultColor.r, defaultColor.g, defaultColor.b
local ringExpiresAt = 0
local lastFrameAt = 0

local WORK_POS = Vector(0, 0, 0)
local WORK_FILL_COLOR = Color(curR, curG, curB, FILL_MAX_ALPHA)
local WORK_EDGE_COLOR = Color(curR, curG, curB, EDGE_MAX_ALPHA)

hook.Add("PlayerButtonDown", "ParadoxMRP:VoiceModeKey", function(actor, button)
local Binds = ParadoxMRP.Binds
local voiceKey = Binds and Binds.GetKey("voice") or KEY_H

if actor ~= LocalPlayer() or button ~= voiceKey or not IsFirstTimePredicted() then return end

if ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsActive() then return end

if Binds and not Binds.CanTriggerShortcut() then return end

if not Binds and (gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus())) then return end

if not IsValid(actor) or not actor:Alive() or not Paradox.Voice.CycleLocalMode() then return end

pending = {player = actor, id = actor:GetCharID(), previous = Voice.GetModeID(actor)}
end)

local rangeToast

local function clearRange()
if IsValid(rangeToast) then rangeToast:Remove() end

rangeToast = nil
end

local function announce(ply, id, prevId)
local mode = Voice.Modes[id]
local color = MODE_COLORS[id] or defaultColor
local now = CurTime()

if now >= ringExpiresAt then
local prevMode = Voice.Modes[prevId] or mode
local prevColor = MODE_COLORS[prevId] or color
currentRadius = prevMode.range
curR, curG, curB = prevColor.r, prevColor.g, prevColor.b
end

ringCharacter = ply:GetCharID()
ringMode = id
targetRadius = mode.range
lastFrameAt = now
ringExpiresAt = now + ZONE_VISIBLE_SEC

if ParadoxMRP.Toast then
clearRange()
rangeToast = ParadoxMRP.Toast(
"Portée vocale : " .. mode.label .. " (" .. tostring(mode.range) .. " u)",
"info",
TOAST_DURATION,
nil,
"voice"
)
end
end



hook.Add("Paradox_ReceiveVar", "ParadoxMRP:VoiceModeFeedback", function(name, value, ply, old)
if ply ~= LocalPlayer() then return end

if name == "Player:charID" then
if not old or old[1] ~= value[1] then
pending, ringExpiresAt = nil, 0
clearRange()
end

return
end

if name ~= "Player:voiceMode" then return end

local id = value[1]

if old and old[1] == id then return end

local request = pending

if request and request.previous == id then return end

if not request or not Voice.Modes[id] then
ringExpiresAt = 0

return
end



timer.Simple(0, function()
if pending ~= request then return end

pending = nil

if ply ~= LocalPlayer() or ply ~= request.player or not IsValid(ply) or not ply:Alive() then
ringExpiresAt = 0

return
end

if ply:GetCharID() ~= request.id or Voice.GetModeID(ply) ~= id then
ringExpiresAt = 0

return
end

announce(ply, id, request.previous)
end)
end)

hook.Add("PostDrawTranslucentRenderables", "ParadoxMRP:VoiceModeRing", function(bDepth, bSkybox)
if bDepth or bSkybox then return end

local now = CurTime()

if now >= ringExpiresAt then return end

if not render or not isfunction(render.StartWorldRings) then return end

local ply = LocalPlayer()

if not IsValid(ply) or not ply:Alive() or ply:GetCharID() ~= ringCharacter then
ringExpiresAt = 0

return
end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

local dt = math.Clamp(now - lastFrameAt, 0, 0.1)
lastFrameAt = now

local reducedMotion = Paradox.UI and Paradox.UI.Options and Paradox.UI.Options.reducedMotion == true
local factor = dt > 0 and (1 - math.exp(-ZONE_ANIM_SPEED * dt)) or 0
local src = MODE_COLORS[ringMode] or defaultColor

if reducedMotion or math.abs(targetRadius - currentRadius) < 0.5 then
currentRadius = targetRadius
elseif factor > 0 then
currentRadius = currentRadius + (targetRadius - currentRadius) * factor
end

if reducedMotion then
curR, curG, curB = src.r, src.g, src.b
elseif factor > 0 then
curR = curR + (src.r - curR) * factor
curG = curG + (src.g - curG) * factor
curB = curB + (src.b - curB) * factor
end

local remaining = ringExpiresAt - now
local fade = remaining < ZONE_FADE_SEC and math.Clamp(remaining / ZONE_FADE_SEC, 0, 1) or 1
local r, g, b = math.floor(curR + 0.5), math.floor(curG + 0.5), math.floor(curB + 0.5)

WORK_FILL_COLOR.r, WORK_FILL_COLOR.g, WORK_FILL_COLOR.b = r, g, b
WORK_FILL_COLOR.a = math.floor(FILL_MAX_ALPHA * fade)
WORK_EDGE_COLOR.r, WORK_EDGE_COLOR.g, WORK_EDGE_COLOR.b = r, g, b
WORK_EDGE_COLOR.a = math.floor(EDGE_MAX_ALPHA * fade)

local pos = ply:GetPos()
WORK_POS.x, WORK_POS.y, WORK_POS.z = pos.x, pos.y, pos.z + 2


render.StartWorldRings()
render.AddWorldRing(WORK_POS, currentRadius, currentRadius, RING_DETAIL_ODD)
render.FinishWorldRings(WORK_FILL_COLOR)


render.StartWorldRings()
render.AddWorldRing(WORK_POS, currentRadius, EDGE_THICKNESS, RING_DETAIL_ODD)
render.FinishWorldRings(WORK_EDGE_COLOR)
end)




Voice._remoteModes = Voice._remoteModes or {}
local remoteModes = Voice._remoteModes
local applied, viaRadio, lastSetAt = {}, {}, {}

local VEHICLE_VOLUME_TICK = 0.1
local MIN_VEHICLE_FACTOR = 0.12
local FULL_RATIO = 0.3
local OCCLUDED_RANGE = 0.7
local SMOOTH_STEP = 0.25



local RADIO_KEEP_3D_SQR = (Voice.RadioKeep3DRange or 300) ^ 2
local SCALE_EPSILON = 0.005


local SCALE_STEP = 0.1
local SCALE_MIN_INTERVAL = 0.5
local RESET_TAG_COLOR = Color(218, 179, 89)
local RESET_TEXT_COLOR = Color(235, 240, 246)
local JOIN_REARM_DELAY = 3
local shownDesyncHint = false
local occlusionTrace = {mask = MASK_SOLID_BRUSHONLY, output = {}}

local function readMode()
local id = net.ReadUInt(Voice.UserIDBits)
local mode = net.ReadUInt(Voice.ModeBits)
remoteModes[id] = Voice.Modes[mode] and mode or nil
end



local function setScale(speaker, value, floor, force)
if not IsValid(speaker) then return end

local low = floor or MIN_VEHICLE_FACTOR
local clamped = math.Clamp(math.Round(value / SCALE_STEP) * SCALE_STEP, low, 1)

if math.abs(speaker:GetVoiceVolumeScale() - clamped) <= SCALE_EPSILON then return end

local now = RealTime()

if not force and lastSetAt[speaker] and now - lastSetAt[speaker] < SCALE_MIN_INTERVAL then return end

lastSetAt[speaker] = now
speaker:SetVoiceVolumeScale(clamped)
end

local function resetAllScales()
local me = LocalPlayer()

for _, speaker in player.Iterator() do
if speaker ~= me then
applied[speaker], viaRadio[speaker] = nil, nil
setScale(speaker, 1, nil, true)
end
end
end

local function areLocalVoiceCvarsEnabled()
local cvEnable = GetConVar("voice_enable")
local cvMod = GetConVar("voice_modenable")

if cvEnable and not cvEnable:GetBool() then return false end

if cvMod and not cvMod:GetBool() then return false end

return true
end

local function rearmVModEnable(manual, attempt)
if not areLocalVoiceCvarsEnabled() then
if manual then
local warn = "Voix désactivée dans vos paramètres GMod (voice_enable 1 ; voice_modenable 1)."

if ParadoxMRP.Toast then
ParadoxMRP.Toast(warn, "warning", 5, nil, "voice_disabled")
end

chat.AddText(RESET_TAG_COLOR, "[Voix] ", RESET_TEXT_COLOR, warn)
end

return false
end

RunConsoleCommand("VModEnable", "1")
resetAllScales()

if not manual and (attempt or 0) >= 2 and not shownDesyncHint then
shownDesyncHint = true
local hint = "Synchronisation vocale instable : vérifiez votre périphérique audio"
.. " ou tapez VModEnable 1 / retry en console."

if ParadoxMRP.Toast then
ParadoxMRP.Toast(hint, "warning", 6, nil, "voice_resync_hint")
end
end

return true
end

net.Receive(Voice.NET_SYNC, function()
local action = net.ReadUInt(Voice.SyncActionBits)

if action == Voice.SyncAction.UPDATE then return readMode() end

if action == Voice.SyncAction.RESYNC_VMOD then
rearmVModEnable(false, net.ReadUInt(Voice.ResyncAttemptBits))

return
end

if action ~= Voice.SyncAction.SNAPSHOT then return end

table.Empty(remoteModes)

for _ = 1, net.ReadUInt(Voice.SyncCountBits) do
readMode()
end
end)


local function isDirectVoice(speaker, myVehicle)
if myVehicle and myVehicle == Voice.GetRootVehicle(speaker) then return true end

local call = aphone and aphone.Call and aphone.Call.Infos

return call and call.pending == false and call.target == speaker or false
end


local function proximityFactor(me, speaker, id)
local mode = Voice.Modes[remoteModes[id]]
local range = mode and mode.range or defaultRange
local distance = me:GetPos():Distance(speaker:GetPos())

if distance >= range then return 0 end

if distance <= range * OCCLUDED_RANGE * FULL_RATIO then return 1 end

occlusionTrace.start, occlusionTrace.endpos = me:EyePos(), speaker:EyePos()
util.TraceLine(occlusionTrace)

if occlusionTrace.output.Hit then range = range * OCCLUDED_RANGE end

local full = range * FULL_RATIO

if distance <= full then return 1 end

if distance >= range then return 0 end

return (range - distance) / (range - full)
end


local function radioGain(id)
local radio = ParadoxMRP.Radio

return radio and radio.VoiceGain and radio.VoiceGain(id)
end



local function radioState(me, speaker, id, seated)
local current = viaRadio[speaker]

if seated or current == true then return true end

if not current and me:GetPos():DistToSqr(speaker:GetPos()) > RADIO_KEEP_3D_SQR then return true end

return proximityFactor(me, speaker, id) > 0 and "proche" or true
end

local function updateSpeakerVolume(me, speaker, mySeat, myVehicle, force)
local id = speaker:UserID()
local direct = isDirectVoice(speaker, myVehicle)
local gain = not direct and radioGain(id) or nil

local wasRadio = viaRadio[speaker]
viaRadio[speaker] = gain and radioState(me, speaker, id, mySeat or speaker:InVehicle()) or nil



if gain and gain < 1 then
if viaRadio[speaker] == "proche" then
applied[speaker] = nil
setScale(speaker, 1, nil, force)

return
end

local target = math.max(gain, proximityFactor(me, speaker, id))
local value = wasRadio and math.Approach(applied[speaker] or target, target, SMOOTH_STEP) or target
applied[speaker] = value
setScale(speaker, value, 0, force)

return
end

if not mySeat and not speaker:InVehicle() then
applied[speaker] = nil
setScale(speaker, 1, nil, force)

return
end

local target = (direct or gain) and 1 or math.max(MIN_VEHICLE_FACTOR, proximityFactor(me, speaker, id))
local last = applied[speaker] or target
local value = math.Approach(last, target, SMOOTH_STEP)
applied[speaker] = value
setScale(speaker, value, nil, force)
end



resetAllScales()
hook.Add("InitPostEntity", "ParadoxMRP:VehicleVoiceResetOnJoin", function()
resetAllScales()
timer.Simple(JOIN_REARM_DELAY, function()
rearmVModEnable(false, 0)
end)
end)
hook.Add("ShutDown", "ParadoxMRP:VehicleVoiceRestore", resetAllScales)

gameevent.Listen("player_disconnect")
hook.Add("player_disconnect", Voice.NET_SYNC, function(data)
local id = data and data.userid

if not id then return end

remoteModes[id] = nil
local speaker = Player(id)

if IsValid(speaker) then
applied[speaker], viaRadio[speaker] = nil, nil
setScale(speaker, 1, nil, true)
end
end)

timer.Create("ParadoxMRP:VehicleVoiceVolume", VEHICLE_VOLUME_TICK, 0, function()
local me = LocalPlayer()

if not IsValid(me) then return end

for speaker in pairs(applied) do
if not IsValid(speaker) then applied[speaker], viaRadio[speaker] = nil, nil end
end

for speaker in pairs(viaRadio) do
if not IsValid(speaker) then viaRadio[speaker] = nil end
end

for speaker in pairs(lastSetAt) do
if not IsValid(speaker) then lastSetAt[speaker] = nil end
end

if ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsActive() then
resetAllScales()

return
end

local mySeat = me:InVehicle()
local myVehicle = mySeat and Voice.GetRootVehicle(me)

for _, speaker in player.Iterator() do
if speaker ~= me then
updateSpeakerVolume(me, speaker, mySeat, myVehicle)
end
end
end)


function Voice.RefreshRadioVolume(speaker)
local me = LocalPlayer()

if not IsValid(me) or not IsValid(speaker) or speaker == me then return end

if ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsActive() then return end

local mySeat = me:InVehicle()
updateSpeakerVolume(me, speaker, mySeat, mySeat and Voice.GetRootVehicle(me), true)
end

concommand.Add("mrp_voice_reset", function()
local me = LocalPlayer()
shownDesyncHint = false

for _, speaker in player.Iterator() do
if speaker ~= me then


applied[speaker], viaRadio[speaker] = nil, nil
speaker:SetVoiceVolumeScale(1)
end
end

rearmVModEnable(true, 0)

local msg = "Volumes vocaux réinitialisés."

if ParadoxMRP.Toast then
ParadoxMRP.Toast(msg, "info", 3, nil, "voice_reset")
end

chat.AddText(RESET_TAG_COLOR, "[Voix] ", RESET_TEXT_COLOR, msg)
end)

