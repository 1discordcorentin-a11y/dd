-- oink.industries
-- lua source: @militaryrp/gamemode/modules/radio/sh_radio.lua

ParadoxMRP.Radio = {
Class = "aradio",
Busy = "Canal occupé · en attente de fin de message",
Scopes = {"Régiment", "Armée", "Faction"},
Action = {Press = 0, Release = 1, Heartbeat = 2, Mute = 3, Deafen = 4, Channel = 5, Power = 6, Sync = 7, Mode = 8},
Request = "ParadoxMRP:Radio",
Update = "ParadoxMRP:RadioState",
Beep = "ParadoxMRP:RadioBeep",
Notice = "ParadoxMRP:RadioNotice",

NoticeKind = {Cut = 0, Took = 1, Changed = 2},
}





ParadoxMRP.Radio.MaxTalk = 30




ParadoxMRP.Radio.Priority = {
minLevel = 20,
levels = {
france = {
10, 11,
20, 21, 22,
30, 31, 32,
40, 41, 42,
50, 51, 52,
60, 70, 80, 90,
100, 110, 120, 130,
},
russie = {
10, 11, 12, 13, 14,
21, 30, 31,
40, 41, 42,
51, 52, 53,
60, 70, 80, 90,
100, 110, 120, 130,
},
fr_gendarmerie = {
10,
20, 21,
30, 31,
40, 41, 42,
50, 51, 52,
60, 70, 80, 90,
100, 110, 120, 130,
},
},
}

function ParadoxMRP.Radio.InHand(ply)
local item = ply:GetActiveWeapon()
return IsValid(item) and item:GetClass() == ParadoxMRP.Radio.Class
end



ParadoxMRP.Radio.Locked = {
[1] = true,
[2] = true,
}
ParadoxMRP.Radio.LockedText = "Canal verrouillé"

function ParadoxMRP.Radio.IsOpen(scope)
return scope ~= nil and scope >= 1 and scope <= #ParadoxMRP.Radio.Scopes and not ParadoxMRP.Radio.Locked[scope]
end


function ParadoxMRP.Radio.OpenScope(scope)
local Radio = ParadoxMRP.Radio
if Radio.IsOpen(scope) then return scope end
for i = 1, #Radio.Scopes do
if Radio.IsOpen(i) then return i end
end
return scope
end


function ParadoxMRP.Radio.NextScope(scope)
local Radio = ParadoxMRP.Radio
local count = #Radio.Scopes
for step = 1, count do
local i = ((scope or 0) + step - 1) % count + 1
if Radio.IsOpen(i) then return i end
end
return scope
end

function ParadoxMRP.Radio.OnlyOpenText()
local Radio = ParadoxMRP.Radio
local scope = Radio.OpenScope(1)
return "Seul le canal " .. (Radio.Scopes[scope] or "Faction") .. " est ouvert pour le moment"
end

