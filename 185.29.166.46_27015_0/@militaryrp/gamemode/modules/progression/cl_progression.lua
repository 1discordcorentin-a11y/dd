-- oink.industries
-- lua source: @militaryrp/gamemode/modules/progression/cl_progression.lua

local Progression = ParadoxMRP.Progression
local sequence, pending = 0

local function active(request)
if pending ~= request or not IsValid(request.body) then return false end
local ply, f4 = LocalPlayer(), ParadoxMRP.F4
return IsValid(ply) and ply:GetChar() == request.character
and f4.IsOpen() and f4.GetActiveView() == "progression"
end

function Progression.RequestState(body, update)
sequence = sequence % 4294967295 + 1
local request = {id = sequence, body = body, character = LocalPlayer():GetChar(), update = update}
pending = request
local function send()
if not active(request) then return end
net.Start("ParadoxMRP:ProgressionRequest")
net.WriteUInt(request.id, 32)
net.SendToServer()
end
send()

timer.Simple(1.25, send)
timer.Simple(10, function()
if pending ~= request then return end
local visible = active(request)
pending = nil
if visible then update(nil, true) end
end)
end

net.Receive("ParadoxMRP:ProgressionState", function()
local request = pending
if not request or not active(request) then return end
if net.ReadUInt(32) ~= request.id or net.ReadUInt(32) ~= LocalPlayer():GetCharID() then return end
pending = nil
if not net.ReadBool() then return request.update(nil, true) end
local state = {
xp = net.ReadUInt(32),
level = net.ReadUInt(8),
serverNow = net.ReadUInt(32),
daily = {},
weekly = {},
journal = {},
}

for _ = 1, net.ReadUInt(4) do
local id = net.ReadString()
state.daily[id] = { progress = net.ReadUInt(16), completed = net.ReadBool() }
end
for _ = 1, net.ReadUInt(4) do
local id = net.ReadString()
state.weekly[id] = { progress = net.ReadUInt(16), completed = net.ReadBool() }
end
for _ = 1, net.ReadUInt(4) do
state.journal[#state.journal + 1] = {
amount = net.ReadUInt(20),
reason = net.ReadString(),
createdAt = net.ReadUInt(32),
}
end
request.update(state)
end)

local function openProgression()
ParadoxMRP.F4.Open("progression")
end
concommand.Add("paradoxmrp_level", openProgression)
concommand.Add("paradoxmrp_niveau", openProgression)

