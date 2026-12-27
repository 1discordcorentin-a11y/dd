-- oink.industries
-- lua source: @militaryrp/gamemode/modules/radio/cl_radio.lua
local MRP, Radio = ParadoxMRP, ParadoxMRP.Radio
local Action, Binds = Radio.Action, MRP.Binds
local state = {epoch = 0, scope = 1, members = {}, available = false}
Radio.Client = state



local micVar = CreateClientConVar("mrp_radio_micro", "0", true, false, "Micro radio activé (1) ou coupé (0)", 0, 1)
state.mic = micVar:GetBool()
state.mute = not state.mic


local volumeVar = CreateClientConVar("mrp_radio_volume", "100", true, false, "Volume de la radio, de 0 à 100")
local function readVolume()
local value = tonumber(volumeVar:GetString())

if not value or value ~= value then return 100 end
return math.floor(math.Clamp(value, 0, 100) + 0.5)
end
state.volume = readVolume()


local TAIL = 0.6
local tailID, tailUntil = 0, 0



function Radio.VoiceGain(id)
if not state.available or not state.power or state.deaf or state.scope == 0 then return end
if state.speaker == id or (tailID == id and RealTime() < tailUntil) then return state.volume / 100 end
end

local function refreshVoice(id)
local refresh = MRP.VoiceModes and MRP.VoiceModes.RefreshRadioVolume
if refresh and id and id ~= 0 then refresh(Player(id)) end
end

cvars.AddChangeCallback("mrp_radio_volume", function()
state.volume = readVolume()
refreshVoice(state.speaker)
end, "ParadoxMRP:RadioVolume")


function Radio.ChangeVolume(step)
local old = state.volume
local value = step > 0 and math.floor(old / 10) * 10 + 10 or math.ceil(old / 10) * 10 - 10
value = math.Clamp(value, 0, 100)
if value == old then return false end
state.volume, state.volumeUntil = value, RealTime() + 1.5
volumeVar:SetInt(value)
LocalPlayer():EmitSound("buttons/lightswitch2.wav", 0, 120, 0.25, CHAN_STATIC)
return true
end


local function beep(path)
if state.volume >= 100 then return surface.PlaySound(path) end
if state.volume > 0 then LocalPlayer():EmitSound(path, 0, 100, state.volume / 100, CHAN_STATIC) end
end

local held, chatOpen, nextBeat
local pressID, voiceActive, wantWas, wantLostAt = 0, false, false, nil
local micDownSince

local function send(action, value)
net.Start(Radio.Request)
net.WriteUInt(action, 4)
net.WriteUInt(state.epoch, 16)
net.WriteUInt(value or 0, 2)
net.SendToServer()
end


local function voiceKey()
local name = input.LookupBinding("voicerecord")
local code = name and input.GetKeyCode(name)
return code and code > 0 and code or nil
end

function Radio.VoiceKeyLabel()
local name = input.LookupBinding("voicerecord")
return name and string.upper(name) or "—"
end


local function typing()
if chatOpen or gui.IsConsoleVisible() or not system.HasFocus() then return true end
local focus = vgui.GetKeyboardFocus()
return IsValid(focus) and focus:GetClassName() == "TextEntry"
end

local debugVar = CreateClientConVar("mrp_radio_debug", "0", false, false,
"Affiche l'état de la radio dans la console", 0, 1)
local function trace(...)
if debugVar:GetBool() then MsgN("[Radio] ", string.format(...)) end
end


local function talking()
local code = voiceKey()
if not code then return voiceActive end
return input.IsButtonDown(code) and (voiceActive or not typing())
end


local pending, reachAt
local function reach(on)
if (MarnalReachingRadio==true)==on then return end
MarnalReachingRadio=on
if util.NetworkStringToID("MRP.Reach")==0 then return end
net.Start("MRP.Reach")
net.WriteBool(on)
net.SendToServer()
end
function Radio.HandBusy()
return pending or held or state.tx or state.waiting
end
local function release()
pending,reachAt=nil,nil
reach(false)
state.tx, state.waiting = false, false
if held then
held = nil
trace("émission terminée")
send(Action.Release)
end
end

function Radio.Control(action, value)
if not state.available then return end
release()
send(action, value)
end


function Radio.ActiveSpeaker()
if not state.available or not state.power or state.deaf or state.scope == 0 then return end
local ply = LocalPlayer()
if state.tx and held and IsValid(ply) then return ply end
local id = state.speaker
if not id or id == 0 then return end
local speaker = Player(id)
if not IsValid(speaker) or speaker == ply or not speaker:IsSpeaking() then return end
if not speaker:IsMuted() then return speaker end
end

local function usable()
return state.available and state.power and state.scope > 0
end



local function blocked()
local screen = Radio.Interacting == true
return chatOpen or not system.HasFocus() or gui.IsConsoleVisible()
or not screen and (not Binds.CanTriggerShortcut() or vgui.CursorVisible())
or not IsValid(LocalPlayer()) or not LocalPlayer():Alive()
end

local function press()
if held or not usable() then return end
held, nextBeat = true, RealTime() + 0.4
pressID = (pressID + 1) % 4
state.tx = false
trace("émission demandée (canal %d)", state.scope)
send(Action.Press, pressID)
end



local function flash(text, kind, duration, title, name)
state.notice, state.noticeKind, state.noticeUntil = text, kind, RealTime() + (duration or 2.5)
state.noticeTitle, state.noticeName = title, name
end
Radio.Flash = flash

function Radio.SetMic(on)
on = on == true
state.mic, state.mute = on, not on
if micVar:GetBool() ~= on then RunConsoleCommand("mrp_radio_micro", on and "1" or "0") end
if not on then release() end
surface.PlaySound(on and "buttons/lightswitch2.wav" or "buttons/combine_button7.wav")
flash(on and "MICRO RADIO ACTIVÉ" or "MICRO RADIO COUPÉ", on and "on" or "off", 2)
state.showKeysUntil = RealTime() + 2.5
end

cvars.AddChangeCallback("mrp_radio_micro", function(_, _, value)
state.mic = tobool(value)
state.mute = not state.mic
if not state.mic then release() end
end, "ParadoxMRP:Radio")

net.Receive(Radio.Update, function()
local epoch = net.ReadUInt(16)
local lastSpeaker = state.speaker
if epoch ~= state.epoch then
release()

tailID, lastSpeaker = 0, nil
state.members, state.message, state.showKeysUntil = {}, nil, nil
end
local wasGranted = state.tx
state.epoch = epoch
state.available, state.scope = net.ReadBool(), net.ReadUInt(2)
state.power = net.ReadBool()
net.ReadBool()
state.deaf, state.tx = net.ReadBool(), net.ReadBool()
state.mute = not state.mic
if state.tx then
local grant = net.ReadUInt(2)
state.tx = held ~= nil and grant == pressID
end
state.speaker = net.ReadUInt(32)
if state.speaker ~= lastSpeaker then
if lastSpeaker and lastSpeaker ~= 0 then tailID, tailUntil = lastSpeaker, RealTime() + TAIL end
refreshVoice(state.speaker)
end
local reason = net.ReadString()
if net.ReadBool() then
local members = {}
for i = 1, net.ReadUInt(9) do members[i] = net.ReadUInt(32) end
table.sort(members)
state.members = members
end
net.ReadBool()

if held and reason == Radio.Busy and usable() then
if not state.waiting then beep("marnal_radio/busy.wav") end
state.waiting, state.tx = true, false
state.message, state.untilTime = reason, RealTime() + 3
return
end
if state.tx then state.waiting = false end
if reason ~= "" then
state.message, state.untilTime = reason, RealTime() + 4
state.waiting = false
if (held or wasGranted) and not state.tx then beep("marnal_radio/busy.wav") end
end
if not usable() or (not state.tx and not state.waiting and (wasGranted or reason ~= "")) then release() end
if not state.available and Radio.Interacting then Radio.CloseRadioScreen() end
end)


local nextOpeningBeep = 0
net.Receive(Radio.Beep, function()
local start = net.ReadBool()
if not state.available or not state.power or state.deaf then return end
if start then
local now = RealTime()
if now < nextOpeningBeep then return end
nextOpeningBeep = now + 0.6
end
beep(start and "marnal_radio/start.wav" or "akulla/radio/soundend1.mp3")
end)


net.Receive(Radio.Notice, function()

local kind, who = net.ReadUInt(2), net.ReadString()
if not state.available or not state.power then return end
if kind == Radio.NoticeKind.Cut then

state.tx, state.waiting = false, false
state.cutUntil = RealTime() + 3
beep("marnal_radio/busy.wav")
flash("Coupé par " .. who, "cut", 3, "COUPÉ PAR PRIORITÉ", who)
release()
elseif kind == Radio.NoticeKind.Took then
flash("Priorité – vous avez le canal", "on", 3, "PRIORITÉ – CANAL PRIS", who)
else

flash("Priorité – " .. who, "priority", 3, "PRIORITÉ RADIO", who)
end
end)


local bindings = {
{id = "radioChannel", down = true},
{id = "radioSound", action = Action.Deafen, field = "deaf", down = true},
}
Radio.Shortcuts = bindings
local MIC = "radioPtt"

local function free(id, key)
if key <= 0 or Binds.FindConflict(id, key) then return false end
local bind = input.LookupKeyBinding and input.LookupKeyBinding(key)
return not bind or not bind:find("voicerecord", 1, true)
end

function Radio.KeyLabel(id)
local key = Binds.GetKey(id)
return free(id, key) and Binds.GetKeyName(key) or "—"
end

function Radio.MicStatus(speaking)
if not usable() or not state.mic then return "muted" end
if state.waiting then return "waiting" end
if state.tx and speaking then return "live" end
return "idle"
end

hook.Add("PlayerBindPress", "ParadoxMRP:Radio", function(_, bind, down, key)
if not down or bind:sub(1, 1) == "-" or blocked() then return end
if key == Binds.GetKey(MIC) and free(MIC, key) then return true end
if not state.available then return end
for _, binding in ipairs(bindings) do
if key == Binds.GetKey(binding.id) and free(binding.id, key) then return true end
end
end)

hook.Add("PlayerStartVoice", "ParadoxMRP:RadioTalk", function(ply)
if ply ~= LocalPlayer() then return end
voiceActive = true
trace("voix ouverte (micro radio %s)", state.mic and "activé" or "coupé")
end)
hook.Add("PlayerEndVoice", "ParadoxMRP:RadioTalk", function(ply)
if ply == LocalPlayer() then voiceActive = false end
end)

local micWasDown = true

local function shortcuts()
for _, binding in ipairs(bindings) do
local bkey = Binds.GetKey(binding.id)
local pressed = bkey > 0 and input.IsButtonDown(bkey)
if pressed and not binding.down and free(binding.id, bkey) and not blocked() then
state.showKeysUntil = RealTime() + 2
if binding.id == "radioChannel" then
local nextScope = Radio.NextScope(state.scope)
if nextScope == state.scope then
flash(Radio.OnlyOpenText(), "priority", 2.5, "CANAL VERROUILLÉ")
else
Radio.Control(Action.Channel, nextScope)
end
else
Radio.Control(binding.action, state[binding.field] and 0 or 1)
end
end
binding.down = pressed
end
end

hook.Add("Think", "ParadoxMRP:Radio", function()

local key = Binds.GetKey(MIC)
local micDown = key > 0 and free(MIC, key) and input.IsButtonDown(key) and not blocked() or false
if micDown and not micWasDown and state.available then
Radio.SetMic(not state.mic)
micDownSince = RealTime()
end

if micDown and micDownSince and RealTime() - micDownSince > 0.6 then
micDownSince = nil
flash("B = micro radio on/off · parlez avec " .. Radio.VoiceKeyLabel(), "priority", 3)
end
if not micDown then micDownSince = nil end
micWasDown = micDown

if not state.available then
for _, binding in ipairs(bindings) do binding.down = true end
wantWas = false
if held or pending then release() end
return
end
shortcuts()


local alive = IsValid(LocalPlayer()) and LocalPlayer():Alive()
local want = state.mic and usable() and alive and talking() or false
if want then wantLostAt = nil end
if not want and pending then release() end
if want and (not wantWas or pending) then
local map=MRP.CapturePoints
if map and map.StowForRadio and map.StowForRadio() then
pending=true
elseif pending and not Radio.InHand(LocalPlayer()) and MarnalWearsVest and MarnalWearsVest(LocalPlayer()) then
reach(true)
reachAt=reachAt or RealTime()
if MarnalRadioProgress and MarnalRadioProgress(LocalPlayer())>=.999 then
pending,reachAt=nil,nil
press()
elseif RealTime()-reachAt>2.5 then
release()
end
else
pending,reachAt=nil,nil
reach(false)
press()
end
elseif not want and held then

wantLostAt = wantLostAt or RealTime()
if RealTime() - wantLostAt >= 0.25 then release() end
end


wantWas = want

if held and MarnalReachingRadio and LocalPlayer():GetNW2Bool("ParadoxMRP:RadioTx") then reach(false) end
if not held or not usable() then
if held then release() end
return
end
local now = RealTime()
if now >= nextBeat then
nextBeat = now + 0.4
send(Action.Heartbeat)
end
end)

hook.Add("StartChat", "ParadoxMRP:Radio", function()
chatOpen = true
release()
end)
hook.Add("FinishChat", "ParadoxMRP:Radio", function() chatOpen = false end)
hook.Add("InitPostEntity", "ParadoxMRP:Radio", function() send(Action.Sync) end)
hook.Add("ParadoxMRP:BindsChanged", "ParadoxMRP:Radio", release)




local radioCase, oldGestures
do
local id = "ParadoxMRP:RadioTransmitPose"
local prefix = "ValveBiped.Bip01_"
local fadeTime, maxDistance = 0.16, 2500
local staleTime = 0.5
local sin, cos, sqrt, abs, acos, min, max, pi = math.sin, math.cos, math.sqrt, math.abs, math.acos, math.min, math.max, math.pi
local tan, atan2 = math.tan, math.atan2


local mounts = {
[1.3] = { 9.46, 8.35, 5.96, 0.91, -0.38, 0.16, 8.75, 9.58, 2.14, 0.9, -0.055, 0.375, 8.1, 10.02, 4.62, 0.83, -0.55, -0.01 },
[1.4] = { 9.32, 7.66, 6.21, 0.84, -0.55, -0.01, 9.31, 7.65, 3.23, 0.83, -0.48, 0.27, 8.11, 8.53, 4.77, 0.96, -0.27, 0.11 },
[1.65] = { 9.21, 8.98, 6.09, 0.82, -0.57, 0.09, 9.46, 10.22, 2.33, 0.9, -0.16, 0.41, 8.47, 10.4, 4.25, 0.85, -0.53, -0.06 },
[1.85] = { 9.49, 8.26, 5.94, 0.88, -0.45, 0.14, 10, 10.55, 3.23, 0.93, -0.3, 0.22, 8.05, 11.3, 2.74, 0.89, -0.28, 0.37 },
[2.05] = { 9.48, 9.87, 6.1, 0.86, -0.5, 0.11, 9.58, 11, 2.62, 0.9, -0.19, 0.41, 8.35, 10.75, 4.35, 0.87, -0.47, -0.07 },
}

local nativeCase = { 0.6502, 0.3049, 0.433, 0.5448, 7.0406, 9.722, 6.2438 }


local wired = {

{ model = "/forces_speciales_fr/", group = "gilet gpb", worn = { 0.5618, 0.2295, 0.3119, 0.7310, 4.2768, 5.9099, 3.3181 } },
{ model = "", group = "gilet gpb", worn = { 0.5566, 0.2641, 0.3377, 0.7116, 4.1972, 6.5579, 3.013 } },
{ model = "/gign/gign_body_", group = "vest", [1] = { 0.6555, 0.358, 0.4037, 0.5283, 1.3902, 10.5012, 2.5785 }, [2] = { 0.5436, 0.2992, 0.4476, 0.6439, 0.4043, 10.6984, 3.75 } },
{ model = "/gromsko/ru_strzyga_", group = "boitier et cable", [0] = { 0.6094, 0.1318, 0.4712, 0.6239, 2.6796, 7.0886, 6.8328 } },
{ model = "/gromsko/ru_strzyga_", group = "radio", [0] = false },
}
local fingerNames = { "0", "01", "02", "1", "11", "12", "2", "21", "22", "3", "31", "32", "4", "41", "42" }
local open = {
{ 0.7212, 0.0868, 0.253, -0.639, 0.8306, -0.3124, 1.3149 },
{ 0.0005, -0.0037, 0.1124, 0.9937, 1.7898, -0, 0 },
{ 0.0008, -0.0055, 0.1513, 0.9885, 1.207, 0, -0 },
{ 0.3004, -0.0006, -0.1972, 0.9332, 3.8684, 0.0536, 1.3088 },
{ 0.0084, -0.043, -0.3323, 0.9421, 1.7194, 0, -0 },
{ 0.0052, -0.0437, -0.2628, 0.9639, 1.0997, 0, 0 },
{ 0.0744, 0.0114, -0.2045, 0.976, 3.882, 0.1492, 0.4081 },
{ 0.0024, -0.0125, -0.3382, 0.941, 1.7196, -0, -0 },
{ 0.0015, -0.0125, -0.2687, 0.9631, 1.2092, -0, 0 },
{ -0.0524, -0.0274, -0.2044, 0.9771, 3.9303, 0.2489, -0.4547 },
{ -0.002, 0.0101, -0.3384, 0.941, 1.5391, 0, -0 },
{ -0.0013, 0.0098, -0.269, 0.9631, 1.1963, -0, 0 },
{ -0.311, -0.0022, -0.1311, 0.9413, 3.8527, 0.0588, -1.2156 },
{ -0.0066, 0.0325, -0.3348, 0.9417, 1.3126, 0, 0 },
{ -0.0042, 0.0338, -0.2652, 0.9636, 0.7294, 0, -0 },
}


local grips = {
prc = {
low = {
hand = { -0.0679, 0.045, -0.5296, 0.8444, 0.1274, 4.7004, -4.6032 },
approach = { 3.5, 3.5, -3 }, pivot = { 4.8276, -2.1004, 0.938 },
fingers = {
{ -0.6703, -0.019, -0.1975, 0.7151, 0.8306, -0.3124, 1.3149 },
{ 0.0005, -0.0037, 0.1206, 0.9927, 1.7898, -0, 0 },
{ 0.0008, -0.0056, 0.1594, 0.9872, 1.207, 0, -0 },
{ 0.3191, -0.0485, -0.2424, 0.9149, 3.8684, 0.0536, 1.3088 },
{ 0.0061, -0.0434, -0.2809, 0.9587, 1.7194, 0, -0 },
{ 0.0038, -0.0438, -0.2303, 0.9721, 1.0997, 0, 0 },
{ 0.0812, -0.0069, -0.3056, 0.9487, 3.882, 0.1492, 0.4081 },
{ 0.0015, -0.0126, -0.2734, 0.9618, 1.7196, -0, -0 },
{ 0.001, -0.0126, -0.2279, 0.9736, 1.2092, -0, 0 },
{ -0.0635, 0.0191, -0.2443, 0.9674, 3.9303, 0.2489, -0.4547 },
{ -0.0015, 0.0102, -0.2869, 0.9579, 1.5391, 0, -0 },
{ -0.001, 0.0099, -0.2364, 0.9716, 1.1963, -0, 0 },
{ -0.3243, 0.0471, -0.1734, 0.9287, 3.8527, 0.0588, -1.2156 },
{ -0.0048, 0.0328, -0.2834, 0.9584, 1.3126, 0, 0 },
{ -0.003, 0.0339, -0.2328, 0.9719, 0.7294, 0, -0 },
}
},
high = {
hand = { -0.0679, 0.045, -0.5296, 0.8444, 0.1274, 4.7004, -3.0032 },
approach = { 3.5, 3.5, -3 }, pivot = { 4.8276, -2.1004, 0.938 },
fingers = {
{ -0.6703, -0.019, -0.1975, 0.7151, 0.8306, -0.3124, 1.3149 },
{ 0.0005, -0.0037, 0.1206, 0.9927, 1.7898, -0, 0 },
{ 0.0008, -0.0056, 0.1594, 0.9872, 1.207, 0, -0 },
{ 0.3191, -0.0485, -0.2424, 0.9149, 3.8684, 0.0536, 1.3088 },
{ 0.0061, -0.0434, -0.2809, 0.9587, 1.7194, 0, -0 },
{ 0.0038, -0.0438, -0.2303, 0.9721, 1.0997, 0, 0 },
{ 0.0812, -0.0069, -0.3056, 0.9487, 3.882, 0.1492, 0.4081 },
{ 0.0015, -0.0126, -0.2734, 0.9618, 1.7196, -0, -0 },
{ 0.001, -0.0126, -0.2279, 0.9736, 1.2092, -0, 0 },
{ -0.0635, 0.0191, -0.2443, 0.9674, 3.9303, 0.2489, -0.4547 },
{ -0.0015, 0.0102, -0.2869, 0.9579, 1.5391, 0, -0 },
{ -0.001, 0.0099, -0.2364, 0.9716, 1.1963, -0, 0 },
{ -0.3243, 0.0471, -0.1734, 0.9287, 3.8527, 0.0588, -1.2156 },
{ -0.0048, 0.0328, -0.2834, 0.9584, 1.3126, 0, 0 },
{ -0.003, 0.0339, -0.2328, 0.9719, 0.7294, 0, -0 },
}
},
},
free = {
low = {
hand = { -0.0679, 0.045, -0.5296, 0.8444, 0.1274, 4.7004, -4.6032 },
approach = { 3.5, 3.5, -3 }, pivot = { 4.8276, -2.1004, 0.938 },
fingers = {
{ -0.6703, -0.019, -0.1975, 0.7151, 0.8306, -0.3124, 1.3149 },
{ 0.0005, -0.0037, 0.1206, 0.9927, 1.7898, -0, 0 },
{ 0.0008, -0.0056, 0.1594, 0.9872, 1.207, 0, -0 },
{ 0.3191, -0.0485, -0.2424, 0.9149, 3.8684, 0.0536, 1.3088 },
{ 0.0061, -0.0434, -0.2809, 0.9587, 1.7194, 0, -0 },
{ 0.0038, -0.0438, -0.2303, 0.9721, 1.0997, 0, 0 },
{ 0.0812, -0.0069, -0.3056, 0.9487, 3.882, 0.1492, 0.4081 },
{ 0.0015, -0.0126, -0.2734, 0.9618, 1.7196, -0, -0 },
{ 0.001, -0.0126, -0.2279, 0.9736, 1.2092, -0, 0 },
{ -0.0635, 0.0191, -0.2443, 0.9674, 3.9303, 0.2489, -0.4547 },
{ -0.0015, 0.0102, -0.2869, 0.9579, 1.5391, 0, -0 },
{ -0.001, 0.0099, -0.2364, 0.9716, 1.1963, -0, 0 },
{ -0.3243, 0.0471, -0.1734, 0.9287, 3.8527, 0.0588, -1.2156 },
{ -0.0048, 0.0328, -0.2834, 0.9584, 1.3126, 0, 0 },
{ -0.003, 0.0339, -0.2328, 0.9719, 0.7294, 0, -0 },
}
},
high = {
hand = { -0.0679, 0.045, -0.5296, 0.8444, 0.1274, 4.7004, -3.0032 },
approach = { 3.5, 3.5, -3 }, pivot = { 4.8276, -2.1004, 0.938 },
fingers = {
{ -0.6703, -0.019, -0.1975, 0.7151, 0.8306, -0.3124, 1.3149 },
{ 0.0005, -0.0037, 0.1206, 0.9927, 1.7898, -0, 0 },
{ 0.0008, -0.0056, 0.1594, 0.9872, 1.207, 0, -0 },
{ 0.3191, -0.0485, -0.2424, 0.9149, 3.8684, 0.0536, 1.3088 },
{ 0.0061, -0.0434, -0.2809, 0.9587, 1.7194, 0, -0 },
{ 0.0038, -0.0438, -0.2303, 0.9721, 1.0997, 0, 0 },
{ 0.0812, -0.0069, -0.3056, 0.9487, 3.882, 0.1492, 0.4081 },
{ 0.0015, -0.0126, -0.2734, 0.9618, 1.7196, -0, -0 },
{ 0.001, -0.0126, -0.2279, 0.9736, 1.2092, -0, 0 },
{ -0.0635, 0.0191, -0.2443, 0.9674, 3.9303, 0.2489, -0.4547 },
{ -0.0015, 0.0102, -0.2869, 0.9579, 1.5391, 0, -0 },
{ -0.001, 0.0099, -0.2364, 0.9716, 1.1963, -0, 0 },
{ -0.3243, 0.0471, -0.1734, 0.9287, 3.8527, 0.0588, -1.2156 },
{ -0.0048, 0.0328, -0.2834, 0.9584, 1.3126, 0, 0 },
{ -0.003, 0.0339, -0.2328, 0.9719, 0.7294, 0, -0 },
}
},
},
native = {
hand = { -0.0679, 0.045, -0.5296, 0.8444, 0.1274, 4.7004, -3.8032 },
approach = { 3.5, 3.5, -3 }, pivot = { 4.8276, -2.1004, 0.938 },
fingers = {
{ -0.6703, -0.019, -0.1975, 0.7151, 0.8306, -0.3124, 1.3149 },
{ 0.0005, -0.0037, 0.1206, 0.9927, 1.7898, -0, 0 },
{ 0.0008, -0.0056, 0.1594, 0.9872, 1.207, 0, -0 },
{ 0.3191, -0.0485, -0.2424, 0.9149, 3.8684, 0.0536, 1.3088 },
{ 0.0061, -0.0434, -0.2809, 0.9587, 1.7194, 0, -0 },
{ 0.0038, -0.0438, -0.2303, 0.9721, 1.0997, 0, 0 },
{ 0.0812, -0.0069, -0.3056, 0.9487, 3.882, 0.1492, 0.4081 },
{ 0.0015, -0.0126, -0.2734, 0.9618, 1.7196, -0, -0 },
{ 0.001, -0.0126, -0.2279, 0.9736, 1.2092, -0, 0 },
{ -0.0635, 0.0191, -0.2443, 0.9674, 3.9303, 0.2489, -0.4547 },
{ -0.0015, 0.0102, -0.2869, 0.9579, 1.5391, 0, -0 },
{ -0.001, 0.0099, -0.2364, 0.9716, 1.1963, -0, 0 },
{ -0.3243, 0.0471, -0.1734, 0.9287, 3.8527, 0.0588, -1.2156 },
{ -0.0048, 0.0328, -0.2834, 0.9584, 1.3126, 0, 0 },
{ -0.003, 0.0339, -0.2328, 0.9719, 0.7294, 0, -0 },
}
},
}
local leave = { front = 2, drop = 0, side = 9, out = 3, wide = 5, lift = 8, raise = { 2, 2 } }

local limits = { flex = 0.524, little = 0.314, thumb = 0.175, twist = 0.873, keep = 0.15 }
local elbowTurn, kneeKeep = { 0.785, 0.611, 1.658 }, 8


local hold = { bend = -0.6691, shrug = 1.4, sway = 0.9, span = 1.1 }

local sleeveSlide = 0.6
local elbowTuck = { { -3.96, 6.01, -2.14 }, { 0.39, -1.84, -6.13 }, { 1.66, 0, 0 } }

local helpers = {
fr = {
{ name = "L_Ulna", parent = "L_Forearm", control = "L_Hand", above = "L_Forearm",
{ 0.6366, 0.7071, 0, 0, 0.7071, 5.7408, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, -0.5, 0.5, 0.5, 5.7408, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, 0.5, -0.5, 0.5, 5.7408, 0, -0, 0, 0, 0, 1 },
{ 0.6366, -0, 0, -0.7071, 0.7071, 5.7408, 0, -0, -0.3827, 0, 0, 0.9239 },
{ 0.6366, 0, -0, 0.7071, 0.7071, 5.7408, 0, -0, -0.3827, 0, 0, 0.9239 },
{ 0.6366, 0, 0, 0, 1, 5.7408, 0, -0, -0.3827, 0, 0, 0.9239 },
{ 0.6366, 1, -0, 0, 0, 5.7408, 0, -0, 0.3827, 0, -0, 0.9239 },
},
{ name = "L_Wrist", parent = "L_Forearm", control = "L_Hand", above = "L_Forearm",
{ 0.6366, 0.7071, 0, 0, 0.7071, 11.4817, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, -0.5, 0.5, 0.5, 11.4817, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, 0.5, -0.5, 0.5, 11.4817, 0, -0, 0, 0, 0, 1 },
{ 0.6366, -0, 0, -0.7071, 0.7071, 11.4817, 0, -0, -0.7071, 0, 0, 0.7071 },
{ 0.6366, 0, -0, 0.7071, 0.7071, 11.4817, 0, -0, -0.7071, 0, 0, 0.7071 },
{ 0.6366, 0, 0, 0, 1, 11.4817, 0, -0, -0.7071, 0, 0, 0.7071 },
{ 0.6366, 1, -0, 0, 0, 11.4817, 0, -0, 0.7071, 0, -0, 0.7071 },
},
},
ru = {
{ name = "L_Trapezius", parent = "L_Clavicle", control = "L_UpperArm", above = "L_Clavicle",
{ 0.6366, 0, -0, 0, 1, 5.167, -0, 0, 0, 0, 0, 1 },
{ 0.6366, -0.7071, -0, -0, 0.7071, 5.167, -0, 0, 0, 0, 0, 1 },
{ 0.6366, 0.7071, 0, 0.7071, -0, 5.167, -0, 0, -0, -0.3007, -0, 0.9537 },
{ 1.2732, 0.7499, 0.2075, -0.5641, -0.2764, 5.167, -0, 0, 0, 0.2588, -0, 0.9659 },
},
{ name = "L_Elbow", parent = "L_UpperArm", control = "L_Forearm", above = "L_UpperArm",
{ 0.6366, 0, -0, 0, 1, 11.6926, 0, -0, 0, 0, 0, 1 },
{ 0.6366, -0, -0, -0.7071, 0.7071, 11.6926, 0, -0, -0, 0, -0.3827, 0.9239 },
},
{ name = "L_Ulna", parent = "L_Forearm", control = "L_Hand", above = "L_Forearm",
{ 0.6366, 0.7071, 0, -0, 0.7071, 5.7408, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, -0.5, 0.5, 0.5, 5.7408, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, 0.5, -0.5, 0.5, 5.7408, 0, -0, 0, 0, 0, 1 },
{ 0.6366, -0, 0, -0.7071, 0.7071, 5.7408, 0, -0, -0.3827, 0, 0, 0.9239 },
{ 0.6366, 0, -0, 0.7071, 0.7071, 5.7408, 0, -0, -0.3827, 0, 0, 0.9239 },
{ 0.6366, 0, 0, 0, 1, 5.7408, 0, -0, -0.3827, 0, 0, 0.9239 },
{ 0.6366, 1, -0, 0, 0, 5.7408, 0, -0, 0.3827, 0, -0, 0.9239 },
},
{ name = "L_Shoulder", parent = "L_UpperArm", control = "L_UpperArm", above = "L_Clavicle",
{ 0.6366, -0.7071, -0, -0, 0.7071, 1.5, 0, 0, 0, 0, 0, 1 },
{ 0.6366, 1, 0, -0, -0, 1.5, 0, 0, 0.7071, 0, -0, 0.7071 },
{ 0.6366, 0, -0, 0, 1, 1.5, 0, 0, -0.7071, 0, -0, 0.7071 },
{ 0.6366, 0.7071, 0, 0.7071, -0, 1.5, 0, 0, 0, 0, 0, 1 },
{ 0.6366, 0, -0, -0.3827, 0.9239, 1.5, 0, 0, -0.7071, 0, -0, 0.7071 },
{ 0.6366, -0.5, 0.5, -0.5, 0.5, 1.5, 0, 0, 0, 0, 0, 1 },
},
{ name = "L_Bicep", parent = "L_UpperArm", control = "L_UpperArm", above = "L_Clavicle",
{ 0.6366, -0.7071, -0, -0, 0.7071, 5.56, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 1, 0, -0, -0, 5.56, 0, -0, 0.2588, 0, 0, 0.9659 },
{ 0.6366, 0, -0, 0, 1, 5.56, 0, -0, -0.2588, -0, -0, 0.9659 },
{ 0.6366, 0.7071, 0, 0.7071, -0, 5.56, 0, -0, 0.1305, 0, 0, 0.9914 },
},
{ name = "L_Wrist", parent = "L_Forearm", control = "L_Hand", above = "L_Forearm",
{ 0.6366, 0.7071, 0, -0, 0.7071, 11.4817, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, -0.5, 0.5, 0.5, 11.4817, 0, -0, 0, 0, 0, 1 },
{ 0.6366, 0.5, 0.5, -0.5, 0.5, 11.4817, 0, -0, 0, 0, 0, 1 },
{ 0.6366, -0, 0, -0.7071, 0.7071, 11.4817, 0, -0, -0.7071, 0, 0, 0.7071 },
{ 0.6366, 0, -0, 0.7071, 0.7071, 11.4817, 0, -0, -0.7071, 0, 0, 0.7071 },
{ 0.6366, 0, 0, 0, 1, 11.4817, 0, -0, -0.7071, 0, 0, 0.7071 },
{ 0.6366, 1, -0, 0, 0, 11.4817, 0, -0, 0.7071, 0, -0, 0.7071 },
},
},
}


local function clamp(x, a, b) return max(a, min(b, x)) end
local function smooth(x) x = clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function rotate(q, x, y, z)
local a, b, c, w = q[1], q[2], q[3], q[4]
local tx, ty, tz = 2 * (b * z - c * y), 2 * (c * x - a * z), 2 * (a * y - b * x)
return x + w * tx + b * tz - c * ty, y + w * ty + c * tx - a * tz, z + w * tz + a * ty - b * tx
end
local function mul(a, b)
local ax, ay, az, aw, bx, by, bz, bw = a[1], a[2], a[3], a[4], b[1], b[2], b[3], b[4]
local x, y, z = rotate(a, b[5], b[6], b[7])
return { aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz, x + a[5], y + a[6], z + a[7] }
end
local function inverse(a)
local r = { -a[1], -a[2], -a[3], a[4], 0, 0, 0 }
local x, y, z = rotate(r, a[5], a[6], a[7])
r[5], r[6], r[7] = -x, -y, -z
return r
end
local function slerp(a, b, t)
local d, s = a[1] * b[1] + a[2] * b[2] + a[3] * b[3] + a[4] * b[4], 1
if d < 0 then d, s = -d, -1 end
local u, v = 1 - t, t
if d < 0.9995 then
local o = acos(d)
local k = sin(o)
u, v = sin(u * o) / k, sin(v * o) / k
end
v = v * s
local x, y, z, w = a[1] * u + b[1] * v, a[2] * u + b[2] * v, a[3] * u + b[3] * v, a[4] * u + b[4] * v
local n = 1 / sqrt(x * x + y * y + z * z + w * w)
return { x * n, y * n, z * n, w * n, a[5] + (b[5] - a[5]) * t, a[6] + (b[6] - a[6]) * t, a[7] + (b[7] - a[7]) * t }
end
local function unit(x, y, z)
local n = sqrt(x * x + y * y + z * z)
if n < 1e-6 then return 0, 0, 0, 0 end
return x / n, y / n, z / n, n
end

local function basis(xx, xy, xz, zx, zy, zz, px, py, pz)
local d = zx * xx + zy * xy + zz * xz
zx, zy, zz = unit(zx - xx * d, zy - xy * d, zz - xz * d)
local yx, yy, yz = zy * xz - zz * xy, zz * xx - zx * xz, zx * xy - zy * xx
local t, x, y, z, w = xx + yy + zz
if t > 0 then
local s = sqrt(t + 1) * 2
w, x, y, z = s / 4, (yz - zy) / s, (zx - xz) / s, (xy - yx) / s
elseif xx > yy and xx > zz then
local s = sqrt(1 + xx - yy - zz) * 2
w, x, y, z = (yz - zy) / s, s / 4, (yx + xy) / s, (zx + xz) / s
elseif yy > zz then
local s = sqrt(1 + yy - xx - zz) * 2
w, x, y, z = (zx - xz) / s, (yx + xy) / s, s / 4, (zy + yz) / s
else
local s = sqrt(1 + zz - xx - yy) * 2
w, x, y, z = (xy - yx) / s, (zx + xz) / s, (zy + yz) / s, s / 4
end
return { x, y, z, w, px, py, pz }
end
local function read(ply, bone)
local m = bone and ply:GetBoneMatrix(bone)
if not m then return end
local a, _, c, x, d, _, f, y, g, _, i, z = m:Unpack()
local ux, uy, uz = unit(a, d, g)
local vx, vy, vz = unit(c, f, i)
return basis(ux, uy, uz, vx, vy, vz, x, y, z)
end
local scratch = Matrix()
local function fill(m, q)
local x, y, z, w = q[1], q[2], q[3], q[4]
m:SetUnpacked(1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y), q[5],
2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x), q[6],
2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y), q[7], 0, 0, 0, 1)
return m
end


local rigs = {}
local function rigOf(ply)
local model = ply:GetModel() or ""
local rig = rigs[model]
if rig then return rig end
rig = { fingers = {}, helpers = {}, russian = model:lower():find("tenue_ru/", 1, true) ~= nil }
for key, name in pairs({ spine = "Spine2", chest = "Spine4", clavicle = "L_Clavicle", upper = "L_UpperArm",
fore = "L_Forearm", hand = "L_Hand", knee = "L_Calf" }) do
rig[key] = ply:LookupBone(prefix .. name)
end

for i, name in ipairs(fingerNames) do rig.fingers[i] = ply:LookupBone(prefix .. "L_Finger" .. name) end
for _, helper in ipairs(ply:LookupBone(prefix .. "L_Elbow") and helpers.ru or helpers.fr) do
local bone = ply:LookupBone(prefix .. helper.name)

if bone and ply:BoneHasFlag(bone, 0x400) then rig.helpers[#rig.helpers + 1] = { bone = bone, data = helper } end
end
for _, group in ipairs(ply:GetBodyGroups()) do
local name = string.lower(group.name or "")
if not rig.vest and (name == "gilet" or name == "vest" or (name == "body" and rig.russian)) then
rig.vest, rig.key, rig.labels = group.id, name, group.submodels or {}
elseif name:find("quipements gilet", 1, true) then
rig.pouches = group.id
elseif name == "radio" then
rig.native = group.id
end
end
rig.wired = {}
for _, rule in ipairs(wired) do
if model:lower():find(rule.model, 1, true) then
for _, group in ipairs(ply:GetBodyGroups()) do
if string.lower(group.name or "") == rule.group then rig.wired[#rig.wired + 1] = { id = group.id, rule = rule } end
end
end
end
rig.ready = rig.spine and rig.chest and rig.upper and rig.fore and rig.hand
if rig.ready then rigs[model] = rig end
rig.written = { rig.upper, rig.fore, rig.hand }
for i = 1, 15 do rig.written[#rig.written + 1] = rig.fingers[i] end
for _, helper in ipairs(rig.helpers) do rig.written[#rig.written + 1] = helper.bone end


rig.followers = {}
if not rig.ready then return rig end
local anchors = {}
for _, bone in ipairs(rig.written) do anchors[bone] = bone end
for bone = 0, ply:GetBoneCount() - 1 do
local anchor = anchors[ply:GetBoneParent(bone)]
if anchor and not anchors[bone] then
anchors[bone] = anchor
if ply:BoneHasFlag(bone, 0x400) then
anchors[bone] = bone
rig.followers[#rig.followers + 1] = { bone = bone, anchor = anchor }
rig.written[#rig.written + 1] = bone
end
end
end
return rig
end

local stats = { full = 0, partial = 0 }
concommand.Add("mrp_radio_geste", function()
print(string.format("[Radio] geste : %d calculs posés, %d calculs partiels laissés au jeu", stats.full, stats.partial))
end)


local function writable(ply, rig)
local list = rig.written
for i = #list, 1, -1 do
if not ply:GetBoneMatrix(list[i]) then
stats.partial = stats.partial + 1
return false
end
end
stats.full = stats.full + 1
return true
end
local function depthOf(ply, rig)
if not rig.vest then return end
local value, label = ply:GetBodygroup(rig.vest), string.lower(rig.labels[ply:GetBodygroup(rig.vest)] or "")
if label == "empty" or label == "blank" or label == "none" then return end
if rig.key == "body" then
if value == 0 then return end
return value >= 5 and 2.05 or value >= 2 and 1.65 or 1.3, 0
end
if value == 0 and (rig.key == "gilet" or label == "") then return end
local kit = rig.pouches and ply:GetBodygroup(rig.pouches) or 0
local dcs = value == 2 or label:find("dcs", 1, true)
return (dcs or kit == 2 or kit == 3 or kit == 4 or kit == 7) and 1.85 or 1.4, kit
end



local states = {}
local function steady(ply, x, y)
local gesture = states[ply]
if not gesture then return x, y end
local s, now = gesture.shoulder, CurTime()
if not s then
s = { x = x, y = y, ax = x, ay = y, at = now }
gesture.shoulder = s
elseif now > s.at then
local dt = min(now - s.at, 0.1)
local k, m = 1 - math.exp(-dt / 0.35), 1 - math.exp(-dt / 0.2)
s.at, s.ax, s.ay = now, s.ax + (x - s.ax) * k, s.ay + (y - s.ay) * k
local dx, dy = s.ax - s.x, s.ay - s.y
local away = dx * dx + dy * dy
if away > 0.36 then s.moving = true elseif away < 0.0025 then s.moving = nil end
if s.moving then s.x, s.y = s.x + dx * m, s.y + dy * m end
end
local k = smooth(gesture.p) * smooth(gesture.w)
return x + (s.x - x) * k, y + (s.y - y) * k
end


local function caseOf(ply, rig, spine, upper)
for _, part in ipairs(rig.wired) do
local value = ply:GetBodygroup(part.id)
local place = part.rule[value]
if place == nil and value > 0 then place = part.rule.worn end
if place ~= nil then
local chest = place and read(ply, rig.chest)
return chest and mul(chest, place) or nil, true
end
end
if rig.native and rig.key == "gilet" and ply:GetBodygroup(rig.native) == 1 and depthOf(ply, rig) then return mul(spine, nativeCase), true end
local depth, kit = depthOf(ply, rig)
if not depth then return end
local c = mounts[depth]
local shoulder = mul(inverse(spine), upper)
local sx, sy = steady(ply, shoulder[5], shoulder[6])
local f, cross = smooth((sy - 2.65) / 0.36), smooth((sy - 3.6) / 0.7)
local relaxed = 1 - smooth((sx - 8.3) / 1.2)
local r = {}
for i = 1, 6 do
local v = c[i] + (c[i + 6] - c[i]) * f
v = v + (c[i + 12] - v) * cross
r[i] = v
end
local ux, uy, uz = unit(r[4], r[5], r[6])
r[1], r[2], r[3] = r[1] + (9.54 - r[1]) * relaxed, r[2] + (c[2] - r[2]) * relaxed, r[3] + (5.96 - r[3]) * relaxed
ux, uy, uz = unit(ux + (0.87 - ux) * relaxed, uy + (-0.49 - uy) * relaxed, uz + (-0.04 - uz) * relaxed)
if kit == 2 or kit == 3 or kit == 9 then r[2] = r[2] + (kit == 9 and 1.2 or 0.65) * (1 - f) end
local d = 0.49 * ux + 0.86 * uy + 0.137 * uz
local nx, ny, nz = unit(0.49 - ux * d, 0.86 - uy * d, 0.137 - uz * d)
return mul(spine, basis(nx, ny, nz, ux, uy, uz, r[1], r[2], r[3])), false
end

local function same(a, b)
for i = 1, 7 do
if abs(a[i] - b[i]) > 0.002 and (i > 4 or abs(a[i] + b[i]) > 0.002) then return false end
end
return true
end

radioCase = function(ply)
local rig = rigOf(ply)
if not rig.ready then return end
local spine, upper = read(ply, rig.spine), read(ply, rig.upper)
if not spine or not upper then return nil, true end

local done = states[ply] and states[ply].done
if done and done.placed[rig.upper] and same(upper, done.placed[rig.upper]) then upper = done.base[rig.upper] end
return caseOf(ply, rig, spine, upper)
end


local function plan(gesture, target, now)
local p, v = gesture.p, gesture.v
local left = abs(target - p)
gesture.target, gesture.from, gesture.speed, gesture.accel, gesture.start = target, p, v, gesture.a, now

local full = target == 1 and clamp(0.36 + gesture.reach * 0.003, 0.36, 0.44) or clamp(0.33 + gesture.reach * 0.002, 0.33, 0.38)
gesture.span = full * clamp(sqrt(left), 0.4, 1)
end
local function advance(gesture, now)
local T = gesture.span
local t = clamp((now - gesture.start) / T, 0, 1)
if t >= 1 then
gesture.p, gesture.v, gesture.a = gesture.target, 0, 0
return
end
local p0, v0, a0 = gesture.from, gesture.speed * T, gesture.accel * T * T
local d = gesture.target - p0
local c3 = 10 * d - 6 * v0 - 1.5 * a0
local c4 = -15 * d + 8 * v0 + 1.5 * a0
local c5 = 6 * d - 3 * v0 - 0.5 * a0
gesture.p = clamp(p0 + t * (v0 + t * (a0 / 2 + t * (c3 + t * (c4 + t * c5)))), 0, 1)
gesture.v = (v0 + t * (a0 + t * (3 * c3 + t * (4 * c4 + t * 5 * c5)))) / T
gesture.a = (a0 + t * (6 * c3 + t * (12 * c4 + t * 20 * c5))) / (T * T)
end

local function elbowOf(sx, sy, sz, hx, hy, hz, px, py, pz, a, b)
local nx, ny, nz, l = unit(hx - sx, hy - sy, hz - sz)
l = clamp(l, abs(a - b) + 0.1, a + b - 0.02)
local along = (a * a - b * b + l * l) / (2 * l)
local out = sqrt(max(a * a - along * along, 0))
local d = px * nx + py * ny + pz * nz
px, py, pz = unit(px - nx * d, py - ny * d, pz - nz * d)
return sx + nx * along + px * out, sy + ny * along + py * out, sz + nz * along + pz * out, px, py, pz
end

local function armFrames(s, ex, ey, ez, hx, hy, hz, ref)
local ax, ay, az = unit(ex - s[5], ey - s[6], ez - s[7])
local bx, by, bz = unit(hx - ex, hy - ey, hz - ez)
local zx, zy, zz = by * az - bz * ay, bz * ax - bx * az, bx * ay - by * ax
local rx, ry, rz = rotate(ref, 0, 0, 1)
local k = 0.02 * (1 - smooth((zx * zx + zy * zy + zz * zz) * 40))
zx, zy, zz = zx + rx * k, zy + ry * k, zz + rz * k
return basis(ax, ay, az, zx, zy, zz, s[5], s[6], s[7]), basis(bx, by, bz, zx, zy, zz, ex, ey, ez)
end


local function wristOf(fore, hand)
local r = mul(inverse(fore), hand)
local ax, ay, az = rotate({ -r[1], -r[2], -r[3], r[4] }, 1, 0, 0)
local twist = 2 * atan2(r[1], r[4]) - pi / 2
if twist <= -pi then twist = twist + 2 * pi elseif twist > pi then twist = twist - 2 * pi end
return atan2(ay, ax), atan2(-az, ax), twist
end
local function wristPose(fore, flex, side, twist)
local ax, ay, az = unit(1, tan(flex), -tan(side))
local n = 1 / sqrt((1 + ax) * (1 + ax) + ay * ay + az * az)
local t = twist / 2 + pi / 4
return mul(fore, mul({ sin(t), 0, 0, cos(t), 0, 0, 0 }, { 0, az * n, -ay * n, (1 + ax) * n, 0, 0, 0 }))
end

local function mix(a, b, t)
if t <= 0 then return a elseif t >= 1 then return b end
local mixed = { hand = slerp(a.hand, b.hand, t), pivot = {}, approach = {}, fingers = {} }
for i = 1, 3 do
mixed.pivot[i] = a.pivot[i] + (b.pivot[i] - a.pivot[i]) * t
mixed.approach[i] = a.approach[i] + (b.approach[i] - a.approach[i]) * t
end
for i = 1, 15 do mixed.fingers[i] = slerp(a.fingers[i], b.fingers[i], t) end
return mixed
end
local function gripFor(gesture, far, height)
local last = gesture.grip
if not last or last.far ~= far or last.height ~= height then
last = { far = far, height = height, grip = mix(mix(grips.free.low, grips.prc.low, far), mix(grips.free.high, grips.prc.high, far), height) }
gesture.grip = last
end
return last.grip
end
local function outside(x, a, b) return x > b and x - b or x < a and a - x or 0 end

local function reachArm(s, px, py, pz, goal, turn, lenA, lenB)
local nx, ny, nz = unit(goal[5] - s[5], goal[6] - s[6], goal[7] - s[7])
local d = px * nx + py * ny + pz * nz
local ux, uy, uz = unit(px - nx * d, py - ny * d, pz - nz * d)
local vx, vy, vz = ny * uz - nz * uy, nz * ux - nx * uz, nx * uy - ny * ux
local c, k = cos(turn), sin(turn)
ux, uy, uz = ux * c + vx * k, uy * c + vy * k, uz * c + vz * k
local ex, ey, ez = elbowOf(s[5], s[6], s[7], goal[5], goal[6], goal[7], ux, uy, uz, lenA, lenB)
local _, fore = armFrames(s, ex, ey, ez, goal[5], goal[6], goal[7], s)
return fore, ux, uy, uz
end

local function settle(gesture, upper, chest, goal, grip, turn0, keep, lenA, lenB)
local px, py, pz = rotate(chest, -1, 0, 0)
local function cost(turn, h)
local flex, side, twist = wristOf(reachArm(upper, px, py, pz, h, turn, lenA, lenB), h)
local a, b, c = outside(flex, -limits.flex, limits.flex), outside(side, -limits.little, limits.thumb), outside(twist, -limits.twist, limits.twist)
return 40 * (a * a + 2 * b * b + 0.5 * c * c) + 0.3 * (flex * flex + 2 * side * side + 0.2 * twist * twist) + keep * (turn - turn0) ^ 2
end
local function around(turn, step, count)
local best, bestCost = turn, cost(turn, goal)
for i = 1, count do
for sign = -1, 1, 2 do
local value = cost(turn + sign * i * step, goal)
if value < bestCost then best, bestCost = turn + sign * i * step, value end
end
end
local a, b = cost(best - step, goal), cost(best + step, goal)
local bend = a + b - 2 * bestCost
return bend > 1e-9 and best + clamp((a - b) / (2 * bend), -1, 1) * step or best
end
local turn, now = gesture.turn, CurTime()
if not turn then
turn = around(turn0, 0.15, 7)
elseif now > gesture.turnAt then
turn = turn + (around(turn, 0.05, 1) - turn) * (1 - math.exp(gesture.turnAt - now) ^ (gesture.p >= 1 and 3 or 12))
end
gesture.turn, gesture.turnAt = turn, now
local fore, ux, uy, uz, flex, side, twist
local hand = goal
for _ = 1, 3 do
fore, ux, uy, uz = reachArm(upper, px, py, pz, hand, turn, lenA, lenB)
flex, side, twist = wristOf(fore, goal)
flex, side, twist = clamp(flex, -limits.flex, limits.flex), clamp(side, -limits.little, limits.thumb), clamp(twist, -limits.twist, limits.twist)
hand = wristPose(fore, flex, side, twist)
local gx, gy, gz = rotate(goal, grip.pivot[1], grip.pivot[2], grip.pivot[3])
local x, y, z = rotate(hand, grip.pivot[1], grip.pivot[2], grip.pivot[3])
hand[5], hand[6], hand[7] = goal[5] + gx - x, goal[6] + gy - y, goal[7] + gz - z
end
return hand, ux, uy, uz, flex, side, twist
end
local function helperPose(helper, control)
local total, first = 0, helper[1]
local weights = {}
for i, t in ipairs(helper) do
local d = abs(t[2] * control[1] + t[3] * control[2] + t[4] * control[3] + t[5] * control[4])
local w = max(0, 1 - 2 * acos(min(1, d)) * t[1])
weights[i], total = w, total + w
end
if total <= 0.001 then return { first[9], first[10], first[11], first[12], first[6], first[7], first[8] } end
local r = { 0, 0, 0, 0, 0, 0, 0 }
for i, t in ipairs(helper) do
local w = weights[i] / total
local s = (t[9] * r[1] + t[10] * r[2] + t[11] * r[3] + t[12] * r[4]) < 0 and -w or w
for j = 1, 4 do r[j] = r[j] + t[8 + j] * s end
for j = 5, 7 do r[j] = r[j] + t[1 + j] * w end
end
local n = 1 / sqrt(r[1] * r[1] + r[2] * r[2] + r[3] * r[3] + r[4] * r[4])
for j = 1, 4 do r[j] = r[j] * n end
return r
end


if MRP.ResetRadioGesture then MRP.ResetRadioGesture() end

local function replay(ply, rig, gesture, spine)
local done = gesture.done
if not done or done.now ~= CurTime() or done.p ~= gesture.p or done.w ~= gesture.w or not same(spine, done.spine) then return false end
for _, bone in ipairs({ rig.upper, rig.hand, rig.fingers[6] }) do
local q = read(ply, bone)
if not q or not done.base[bone] or not (same(q, done.base[bone]) or same(q, done.placed[bone])) then return false end
end
local list, matrices = done.list, gesture.matrices
for i = 1, #list do ply:SetBoneMatrix(list[i], matrices[list[i]]) end
return true
end

local function tubeSwap(ply)
local tube = MARNAL_TUBE
return tube and tube.Busy and tube.Busy(ply) or false
end
local function pose(ply)
local gesture = states[ply]
if not gesture or gesture.p <= 0 and gesture.v <= 0 then return end

if not ply:Alive() or ply:InVehicle() or Radio.InHand(ply) or CurTime() - gesture.last > staleTime or tubeSwap(ply) then return end
local rig = rigOf(ply)
if not rig.ready or not writable(ply, rig) then return end
local spine = read(ply, rig.spine)
if not spine or replay(ply, rig, gesture, spine) then return end

local before = gesture.done
local done = { base = {}, placed = {}, list = {}, spine = spine, now = CurTime(), p = gesture.p, w = gesture.w }
local function origin(bone)
local q = read(ply, bone)
if q and before and before.placed[bone] and same(q, before.placed[bone]) then q = before.base[bone] end
return q
end
local function write(bone, q, base)
local m = gesture.matrices[bone] or Matrix()
gesture.matrices[bone], done.placed[bone], done.base[bone] = m, q, base
done.list[#done.list + 1] = bone
ply:SetBoneMatrix(bone, fill(m, q))
end
local chest, upper, fore, hand = read(ply, rig.chest), origin(rig.upper), origin(rig.fore), origin(rig.hand)
if not (chest and upper and fore and hand) then return end
local clavicle = read(ply, rig.clavicle) or chest
local p, w, crouch = gesture.p, smooth(gesture.w), gesture.crouch
local case, native = caseOf(ply, rig, spine, upper)
if not case then return end

local fx, fy, fz = rotate(chest, 0, 1, 0)
gesture.ahead = clamp(((hand[5] - case[5]) * fx + (hand[6] - case[6]) * fy + (hand[7] - case[7]) * fz - 3) / 5, 0, 1)
if not gesture.far then
gesture.mean, gesture.side = gesture.ahead, gesture.ahead >= 0.5 and 1 or 0
gesture.far = gesture.side
end
local far = gesture.far
local lenA = sqrt((fore[5] - upper[5]) ^ 2 + (fore[6] - upper[6]) ^ 2 + (fore[7] - upper[7]) ^ 2)
local lenB = sqrt((hand[5] - fore[5]) ^ 2 + (hand[6] - fore[6]) ^ 2 + (hand[7] - fore[7]) ^ 2)

local turn0, keep = elbowTurn[1] + (elbowTurn[2] - elbowTurn[1]) * far, limits.keep
local knee = crouch > 0 and read(ply, rig.knee)
local near = 0
if knee then
near = crouch * smooth((18 - upper[7] + knee[7]) / 5)
turn0, keep = turn0 + (elbowTurn[3] - turn0) * near, keep + kneeKeep * near
end


local reach = sqrt(lenA * lenA + lenB * lenB + 2 * lenA * lenB * hold.bend)
local grip, goal, tx, ty, tz, flex, side, twist
local bx, by, bz = 0, 0, 0
local now = CurTime()


local at, sway = mul(inverse(spine), upper), gesture.sway
if not sway then
sway = { x = at[5], y = at[6], at = now }
gesture.sway = sway
elseif now > sway.at then
local k = 1 - math.exp(-min(now - sway.at, 0.1) / 0.8)
sway.x, sway.y, sway.at = sway.x + (at[5] - sway.x) * k, sway.y + (at[6] - sway.y) * k, now
end
local wx, wy, wz = rotate(spine, at[5] - sway.x, at[6] - sway.y, 0)
local function hang(height)
grip = native and grips.native or gripFor(gesture, smooth(far), height)
local raised = leave.raise[1] + (leave.raise[2] - leave.raise[1]) * height
local frame = mul(mul(case, { 0, 0, 0, 1, 0, 0, raised * near }), grip.hand)
local nx, ny, nz = unit(upper[5] - frame[5], upper[6] - frame[6], upper[7] - frame[7])
local most = hold.shrug + clamp(-(wx * nx + wy * ny + wz * nz), 0, hold.sway)
local shoulder, back, short = { upper[1], upper[2], upper[3], upper[4] }, 0
for _ = 1, 3 do
bx, by, bz = nx * back, ny * back, nz * back
shoulder[5], shoulder[6], shoulder[7] = upper[5] + bx, upper[6] + by, upper[7] + bz
goal, tx, ty, tz, flex, side, twist = settle(gesture, shoulder, chest, frame, grip, turn0, keep, lenA, lenB)
short = reach - sqrt((goal[5] - shoulder[5]) ^ 2 + (goal[6] - shoulder[6]) ^ 2 + (goal[7] - shoulder[7]) ^ 2)
local more = clamp(back + short * 1.4, 0, most)
if abs(more - back) < 0.01 then break end
back = more
end

return clamp(height - (short + (back - most) / 1.4) / hold.span, 0, 1)
end
if native then
hang(1)
elseif not gesture.height then
local height = 1
for _ = 1, 6 do
gesture.turn = nil
local better = hang(height)
if abs(better - height) < 0.01 then break end
height = better
end
gesture.height, gesture.aim, gesture.heightAt = height, height, now
else
local better, dt = hang(gesture.height), min(now - gesture.heightAt, 0.1)
if dt > 0 then

gesture.heightAt = now
gesture.aim = gesture.aim + (better - gesture.aim) * (1 - math.exp(-dt / 0.35))
local away = gesture.aim - gesture.height
if abs(away) > 0.15 then gesture.sliding = true elseif abs(away) < 0.02 then gesture.sliding = nil end
if gesture.sliding then gesture.height = gesture.height + away * (1 - math.exp(-dt / 0.2)) end
end
end

local wanted, held = mul(inverse(case), goal), gesture.held
if not held then
held = { pose = wanted, at = now }
gesture.held = held
elseif now > held.at then
held.pose, held.at = slerp(held.pose, wanted, 1 - math.exp(-min(now - held.at, 0.1) / 0.3)), now
end
goal = mul(case, held.pose)
local px, py, pz = rotate(chest, -1, 0, 0)
local line
line, tx, ty, tz = reachArm({ upper[1], upper[2], upper[3], upper[4], upper[5] + bx, upper[6] + by, upper[7] + bz }, px, py, pz, goal, gesture.turn, lenA, lenB)
flex, side, twist = wristOf(line, goal)
local squeeze = smooth((p - 0.93) / 0.07)


local ox, oy, oz = hand[5], hand[6], hand[7]
local dx, dy, dz = goal[5] - ox, goal[6] - oy, goal[7] - oz
local ux, uy, uz = rotate(chest, 1, 0, 0)
local lx, ly, lz = rotate(chest, 0, 0, 1)
local low = 1 - far
local a, b, c = leave.front * low, leave.lift * near - leave.drop * far, leave.side * far + leave.out * low
local x1, y1, z1 = ox + dx * 0.12 + fx * a + ux * b + lx * c, oy + dy * 0.12 + fy * a + uy * b + ly * c, oz + dz * 0.12 + fz * a + uz * b + lz * c
local ax, ay, az = rotate(case, grip.approach[1], grip.approach[2], grip.approach[3])
c = leave.wide * far
local x2, y2, z2 = goal[5] + ax + ux * b + lx * c, goal[6] + ay + uy * b + ly * c, goal[7] + az + uz * b + lz * c
local s = 1 - p
local k0, k1, k2, k3 = s * s * s, 3 * s * s * p, 3 * s * p * p, p * p * p
local hx = ox * k0 + x1 * k1 + x2 * k2 + goal[5] * k3
local hy = oy * k0 + y1 * k1 + y2 * k2 + goal[6] * k3
local hz = oz * k0 + z1 * k1 + z2 * k2 + goal[7] * k3


local _, _, _, sx, sy, sz = elbowOf(upper[5], upper[6], upper[7], ox, oy, oz, fore[5] - upper[5], fore[6] - upper[6], fore[7] - upper[7], lenA, lenB)
local e = smooth(p * 1.1)
local shoulder = { upper[1], upper[2], upper[3], upper[4], upper[5] + bx * e, upper[6] + by * e, upper[7] + bz * e }
local ex, ey, ez = elbowOf(shoulder[5], shoulder[6], shoulder[7], hx, hy, hz, sx + (tx - sx) * e, sy + (ty - sy) * e, sz + (tz - sz) * e, lenA, lenB)
local baseUpper, baseFore = armFrames(upper, fore[5], fore[6], fore[7], ox, oy, oz, upper)
local newUpper, newFore = armFrames(shoulder, ex, ey, ez, hx, hy, hz, upper)
local still = { 0, 0, 0, 1, 0, 0, 0 }
newUpper = mul(newUpper, slerp(mul(inverse(baseUpper), upper), still, e))
newFore = mul(newFore, slerp(mul(inverse(baseFore), fore), still, e))
newUpper[5], newUpper[6], newUpper[7] = shoulder[5], shoulder[6], shoulder[7]
newFore[5], newFore[6], newFore[7] = ex, ey, ez

local flex0, side0, twist0 = wristOf(fore, hand)
local k = p
local newHand = wristPose(newFore, flex0 + (flex - flex0) * k, side0 + (side - side0) * k, twist0 + (twist - twist0) * k)
newHand[5], newHand[6], newHand[7] = hx, hy, hz

local out = { { rig.upper, newUpper, upper, clavicle }, { rig.fore, newFore, fore, upper, 1 }, { rig.hand, newHand, hand, fore, 2 } }
local opening = smooth(p / 0.55)
for i = 1, 15 do
local base = origin(rig.fingers[i])
if base then
local digit, joint = math.floor((i - 1) / 3), (i - 1) % 3
local parent = joint == 0 and 3 or #out
local rest = mul(inverse(out[parent][3]), base)
local lag = 0.025 * abs(digit - 1)
local q = slerp(slerp(rest, open[i], opening), grip.fingers[i], smooth((p - 0.40 - lag) / (0.60 - lag)))
if digit == 1 or digit == 2 then
local h = ((squeeze - 1) * 5) * pi / 360
q = mul(q, { 0, 0, -sin(h), cos(h), 0, 0, 0 })
end
q[5], q[6], q[7] = rest[5], rest[6], rest[7]
out[#out + 1] = { rig.fingers[i], mul(out[parent][2], q), base, nil, parent }
end
end

if w < 1 then
for i = 1, #out do
local o = out[i]
local parent = o[5] and out[o[5]]
local rest = parent and parent[3] or o[4]
o[7] = slerp(mul(inverse(rest), o[3]), mul(inverse(parent and parent[2] or o[4]), o[2]), w)
end
for i = 1, #out do
local o = out[i]
o[2] = mul(o[5] and out[o[5]][2] or o[4], o[7])
end
end


local ax, ay, az = rotate(out[1][2], 1, 0, 0)
local fax, fay, faz = rotate(out[2][2], 1, 0, 0)
local bend = acos(clamp(ax * fax + ay * fay + az * faz, -1, 1))
local settled = e * w
local slide = sleeveSlide * smooth((bend - 1.4) / 0.7) * settled
local sleeve = {}
for i = 1, 7 do sleeve[i] = out[2][2][i] end
sleeve[5], sleeve[6], sleeve[7] = sleeve[5] + ax * slide, sleeve[6] + ay * slide, sleeve[7] + az * slide
local moved = {}
for i = 1, #out do
local placed = i == 2 and sleeve or out[i][2]
moved[out[i][1]] = { out[i][3], placed }
write(out[i][1], placed, out[i][3])
end


local frames = { L_Clavicle = clavicle, L_UpperArm = out[1][2], L_Forearm = out[2][2], L_Hand = out[3][2] }
for _, helper in ipairs(rig.helpers) do
local data = helper.data
local parent, control = frames[data.parent], frames[data.control]
local q = helperPose(data, mul(inverse(frames[data.above]), control))
if data.name == "L_Elbow" then

for i, c in ipairs(elbowTuck) do q[4 + i] = q[4 + i] + (c[1] + c[2] * cos(bend) + c[3] * sin(bend)) * settled end
elseif data.name == "L_Ulna" then
parent = sleeve
end
local placed = mul(parent, q)
moved[helper.bone] = { origin(helper.bone), placed }
write(helper.bone, placed, placed)
end
for _, follower in ipairs(rig.followers) do
local anchor, base = moved[follower.anchor], origin(follower.bone)
if base and anchor and anchor[1] then
local placed = mul(anchor[2], mul(inverse(anchor[1]), base))
moved[follower.bone] = { base, placed }
write(follower.bone, placed, base)
end
end
gesture.done = done
end

local function hidden(ply)
local me, pos, limit = LocalPlayer(), ply:GetPos(), maxDistance * maxDistance
return ply:IsDormant() or ply:InVehicle() or ply:GetNoDraw()
or (ply == me and not ply:ShouldDrawLocalPlayer())

or (EyePos():DistToSqr(pos) > limit and not (IsValid(me) and me:EyePos():DistToSqr(pos) <= limit))
end
local function occupied(ply)
if MRP.Detention and MRP.Detention.IsKnockedOut and MRP.Detention.IsKnockedOut(ply) then return true end
if ply.mrpDragGesture then return true end
local med = MarnalMedical
if med and ((med.IsDragging and med.IsDragging(ply)) or (med.IsBusy and med.IsBusy(ply))
or (med.IsPhysical and med.IsPhysical(ply))) then return true end
local w = ply:GetActiveWeapon()
if not IsValid(w) then return false end
if ply:KeyDown(IN_ATTACK) or ply:KeyDown(IN_ATTACK2) or ply:KeyDown(IN_RELOAD) then return true end

if w.GetIronSightsRaw and w:GetIronSightsRaw() then return true end
local enum = TFA and TFA.Enum
if w.GetStatus and enum and enum.ReadyStatus then
local status = w:GetStatus()
if status and (status == enum.STATUS_SHOOTING or not enum.ReadyStatus[status]) then return true end
end
return false
end

local function clear(ply)
local gesture = states[ply]
if not gesture then return end
states[ply] = nil
if gesture.callback and IsValid(ply) then ply:RemoveCallback("BuildBonePositions", gesture.callback) end
end
hook.Add("UpdateAnimation", id, function(ply)
local gesture = states[ply]
local speaking = ply:GetNW2Bool("ParadoxMRP:RadioTx")
if not gesture and not speaking then return end

local now = CurTime()
if oldGestures or not ply:Alive() or Radio.InHand(ply) or hidden(ply) or tubeSwap(ply) or (gesture and (gesture.model ~= ply:GetModel() or now - gesture.last > staleTime)) then return clear(ply) end
local busy = occupied(ply)
if not gesture then
if busy or not rigOf(ply).ready then return end
gesture = { model = ply:GetModel(), p = 0, v = 0, a = 0, w = 1, last = now, target = 0, reach = 18, crouch = ply:Crouching() and 1 or 0, matrices = {} }
local rig = rigOf(ply)
local spine, upper, hand = read(ply, rig.spine), read(ply, rig.upper), read(ply, rig.hand)
if spine and upper and hand then
local case = caseOf(ply, rig, spine, upper)

if not case then return end
gesture.reach = sqrt((case[5] - hand[5]) ^ 2 + (case[6] - hand[6]) ^ 2 + (case[7] - hand[7]) ^ 2)
end
gesture.callback = ply:AddCallback("BuildBonePositions", pose)
states[ply] = gesture
end
if now == gesture.last and gesture.start then return end
local step = clamp(now - gesture.last, 0, 0.1)
gesture.last = now
if gesture.far then
gesture.mean = gesture.mean + (gesture.ahead - gesture.mean) * (1 - math.exp(-step / 0.4))
if gesture.mean > 0.8 then gesture.side = 1 elseif gesture.mean < 0.2 then gesture.side = 0 end
gesture.far = gesture.far + clamp(gesture.side - gesture.far, -2 * step, 2 * step)
end
gesture.crouch = clamp(gesture.crouch + (ply:Crouching() and step or -step) * 4, 0, 1)

gesture.w = clamp(gesture.w + (busy and -step or step) / fadeTime, 0, 1)
if gesture.w <= 0 then return clear(ply) end
local target = speaking and 1 or 0
if gesture.target ~= target or not gesture.start then plan(gesture, target, now - step) end
advance(gesture, now)
if target == 0 and gesture.p <= 0 then clear(ply) end
end)

hook.Add("EntityRemoved", id, clear)
local function reset()
for ply in pairs(states) do clear(ply) end
end
MRP.ResetRadioGesture = reset
hook.Add("PreCleanupMap", id, reset)
hook.Add("OnReloaded", id, reset)
end



do
local id = "ParadoxMRP:RadioVisible"
local prefix = "ValveBiped.Bip01_"
local wornPath = "models/marnal/equipements/radio/v_prc163.mdl"
local gripPath = "models/marnal/equipements/radio/prc163_grip.mdl"
local props, poses = {}, {}


local oldWorn, oldGrip, oldPose = false, false, false
local function checkOld()
local all = hook.GetTable()
local drawing, moving = all.PostPlayerDraw or {}, all.UpdateAnimation or {}
oldWorn = drawing["MarnalGestures"] ~= nil
oldGestures = oldWorn
oldGrip = drawing["ParadoxMRP:RadioInHand"] ~= nil
oldPose = moving["ParadoxMRP:RadioPose"] ~= nil
end
timer.Create(id, 1, 0, checkOld)

local function bone(ply, name)
local index = ply:LookupBone(prefix .. name)
return index and ply:GetBoneMatrix(index)
end

local caseBasis = Matrix()
caseBasis:SetAngles(Vector(-.962, .271, -.031):GetNormalized():AngleEx(Vector(0, -.115, .993):GetNormalized()))
caseBasis:SetTranslation(Vector(16.70, -3.00, 0))
local caseInverse = caseBasis:GetInverse()

local function attach(center, normal, up)
normal = normal - up * normal:Dot(up)
if normal:LengthSqr() < .001 then return end
local frame = Matrix()
frame:SetAngles(normal:AngleEx(up))
frame:SetTranslation(center)
return frame * caseInverse
end


local function onVest(case)
local x, y, z, w = case[1], case[2], case[3], case[4]
local frame = Matrix()
frame:SetUnpacked(1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y), case[5],
2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x), case[6],
2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y), case[7], 0, 0, 0, 1)
frame = frame * caseInverse
frame:SetTranslation(LerpVector(.89, Vector(case[5], case[6], case[7]), frame:GetTranslation()))
return frame, .89
end

local function onBelt(ply)
local root = bone(ply, "Pelvis")
if not root then return end
local axes = root:GetAngles()
local left, front = axes:Forward(), axes:Up()
local up = LerpVector(.72, -axes:Right(), Vector(0, 0, 1)):GetNormalized()
return attach(root:GetTranslation() + left * 5.82 - front * 5.38 + up * 1.72, left - front * 1.18, up), 1
end




local lightPoint = Vector(0.62, -11.54, -31.84)
local function place(prop)
local now = prop.mrpGoal and prop:GetBoneMatrix(prop.mrpRoot)
if not now then return end
local rest = Matrix()
rest:SetAngles(now:GetAngles())
rest:SetTranslation(now:GetTranslation() - prop:GetPos())
local m = prop.mrpGoal * rest
m:Scale(prop.mrpScale)
prop:SetBoneMatrix(prop.mrpRoot, m)
end

local function draw(key, path, matrix, scale, ply)
local worn = key == "worn"
local slot = worn and ply or key
local prop = props[slot]
if not IsValid(prop) then
if not file.Exists(path, "GAME") then return end
prop = ClientsideModel(path, RENDERGROUP_OPAQUE)
if not IsValid(prop) then return end
prop:SetNoDraw(true)
if worn then
prop.mrpRoot = prop:LookupBone("root") or 0
prop:ResetSequence("idle01")
prop:SetPlaybackRate(0)
prop:AddCallback("BuildBonePositions", place)
end
props[slot] = prop
end
if worn then
local chest = bone(ply, "Spine2")
if not chest then return end
if math.abs(prop:GetModelScale() - scale) > .0001 then prop:SetModelScale(scale, 0) end
prop:SetCycle(.02)
prop.mrpSeen, prop.mrpGoal, prop.mrpScale = RealTime(), matrix, Vector(scale, scale, scale)
prop:SetPos(chest:GetTranslation() - lightPoint)
prop:SetAngles(angle_zero)
else
prop:SetPos(matrix:GetTranslation())
prop:SetAngles(matrix:GetAngles())
end
prop:InvalidateBoneCache()
prop:SetupBones()
prop:DrawModel()
end

local function removeProp(slot)
if IsValid(props[slot]) then props[slot]:Remove() end
props[slot] = nil
end
timer.Create(id .. "Props", 5, 0, function()
for slot, prop in pairs(props) do
if slot ~= "grip" and (not IsValid(slot) or not IsValid(prop) or RealTime() - prop.mrpSeen > 5) then removeProp(slot) end
end
end)

hook.Add("PostPlayerDraw", id, function(ply)
if not IsValid(ply) or not ply:Alive() or ply:IsDormant() or ply:GetNoDraw() then return end
if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
if MRP.Cloak and MRP.Cloak.IsHidden and MRP.Cloak.IsHidden(ply) then return end


if Radio.InHand(ply) then
local hand = bone(ply, "R_Hand")
if hand and not oldGrip then draw("grip", gripPath, hand) end
return
end

if oldWorn or ply:InVehicle() or not (ply:GetNW2Bool("MRP.Strap") or ply:HasWeapon(Radio.Class)) then return end
if MRP.Detention and MRP.Detention.IsKnockedOut and MRP.Detention.IsKnockedOut(ply) then return end
if MarnalMedical and MarnalMedical.IsPhysical and MarnalMedical.IsPhysical(ply) then return end
local case, native = radioCase(ply)

if native then return end
local matrix, scale
if case then matrix, scale = onVest(case) else matrix, scale = onBelt(ply) end
if matrix then draw("worn", wornPath, matrix, scale, ply) end
end)


local function clear(ply)
local pose = poses[ply]
if not pose then return end
poses[ply] = nil
if pose.playing and IsValid(ply) and not ply.mrpDragGesture then ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM) end
end

hook.Add("UpdateAnimation", id, function(ply)
if oldPose or not Radio.InHand(ply) or not ply:Alive() or ply:InVehicle() or ply.mrpDragGesture
or (MRP.Detention and MRP.Detention.IsKnockedOut and MRP.Detention.IsKnockedOut(ply)) then
clear(ply)
return
end
local pose, model = poses[ply], ply:GetModel()
if not pose or pose.model ~= model then
clear(ply)
pose = {model = model, sequence = ply:LookupSequence("marnal_radio_read_prc163")}
poses[ply] = pose
end
if not pose.sequence or pose.sequence < 0 then return end
ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, pose.sequence, 0, false)
ply:AnimSetGestureWeight(GESTURE_SLOT_CUSTOM, 1)
pose.playing = true
end)

local function reset()
for ply in pairs(poses) do clear(ply) end
for slot in pairs(props) do removeProp(slot) end
end
hook.Add("EntityRemoved", id, function(ent)
clear(ent)
removeProp(ent)
end)
hook.Add("PreCleanupMap", id, reset)
hook.Add("OnReloaded", id, reset)
end

