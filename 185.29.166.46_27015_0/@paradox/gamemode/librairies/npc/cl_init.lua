-- oink.industries
-- lua source: @paradox/gamemode/librairies/npc/cl_init.lua
local NPC, Action = Paradox.NPC, Paradox.NPC.Action
local ACTION_BITS, NODE_BITS, INDEX_BITS = 3, 12, 8
local SEND_COOLDOWN, CLOSE_COOLDOWN = 0.25, 0.1
local WORLD_DRAW_DIST_SQR, HEAD_VIS_Z, VIS_DOT_MARGIN = 500 * 500, 64, -32
local fallbackMenu, usingFallback, sessionChoices = nil, false, {}

NPC.ActiveSession = nil

local function playSoundCue(cue)
local path = istable(cue) and #cue > 0 and cue[math.random(#cue)] or cue

if isstring(path) and path ~= "" then surface.PlaySound(path) end
end

local function closeFallbackMenu()
if not IsValid(fallbackMenu) then return end

fallbackMenu.paradoxSilent = true
fallbackMenu:Remove()
fallbackMenu = nil
end

local function openFallbackMenu(state)
closeFallbackMenu()
local menu, silent = DermaMenu(), false
fallbackMenu = menu
menu:SetSkin("Paradox")
menu:AddOption(state.text ~= "" and (state.name .. ": " .. state.text) or state.name):SetEnabled(false)

for i = 1, #state.choices do
local choice = state.choices[i]
menu:AddOption(choice.label, function() silent = NPC.SelectChoice(choice.id) end)
end

menu.OnRemove = function(self)
if fallbackMenu == self then fallbackMenu = nil end

if not silent and not self.paradoxSilent then NPC.Close(false) end
end

menu:Open()
end

local function clearSession()
NPC.ActiveSession, usingFallback, sessionChoices = nil, false, {}
hook.Remove("Think", "Paradox:NPCSession")
hook.Remove("EntityRemoved", "Paradox:NPCSession")
closeFallbackMenu()
end

local function monitorSession()
local session, ply = NPC.ActiveSession, LocalPlayer()

if not IsValid(ply) or not ply:InChar() or not ply:Alive()
or ply:GetCharID() ~= session.charID or not IsValid(session.npc) or session.npc:IsDormant() then
return NPC.Close(false)
end

local eyePos = ply:EyePos()

if eyePos:DistToSqr(session.npc:NearestPoint(eyePos)) > session.maxDistSqr then NPC.Close(false) end
end

local function onEntRemoved(ent, full)
if not full and NPC.ActiveSession and NPC.ActiveSession.npc == ent then NPC.Close(true) end
end

function NPC.Close(fromServer)
local session = NPC.ActiveSession

if not session then return end

clearSession()
playSoundCue(session.def.dialogEnd)
hook.Run("Paradox:NPCCloseUI", session.npc)

if not fromServer and Paradox.Cooldown("Paradox:NPCClose", LocalPlayer(), CLOSE_COOLDOWN) then
net.Start("Paradox:NPCClose")
net.SendToServer()
end
end

function NPC.SelectChoice(choiceID)
local session = NPC.ActiveSession
local choiceDef = session and isnumber(choiceID) and sessionChoices[choiceID]

if not choiceDef or not Paradox.Cooldown("Paradox:NPC", LocalPlayer(), SEND_COOLDOWN) then return false end

net.Start("Paradox:NPC")
net.WriteUInt(Action.SelectChoice, ACTION_BITS)
net.WriteUInt(choiceID, INDEX_BITS)
net.SendToServer()

if choiceDef.onClient then choiceDef.onClient(session.npc, session) end

return true
end

net.Receive("Paradox:NPC", function()
local action = net.ReadUInt(ACTION_BITS)

if action == Action.Close then return NPC.Close(true) end

if action ~= Action.Open and action ~= Action.Update then return end

local npc, nodeID, count = net.ReadEntity(), net.ReadUInt(NODE_BITS), net.ReadUInt(INDEX_BITS)

if action == Action.Update and (not IsValid(npc) or not NPC.ActiveSession or NPC.ActiveSession.npc ~= npc) then
return
end

local def = NPC.GetDef(npc)
local node = def and def.nodes[nodeID]

if not node then return NPC.Close(true) end

local choices, byID, nodeChoices, ply = {}, {}, node.choices, LocalPlayer()

for _ = 1, count do
local id = net.ReadUInt(INDEX_BITS)
local choiceDef = nodeChoices and nodeChoices[id]

if choiceDef then
local label = isfunction(choiceDef.label) and choiceDef.label(ply, npc) or choiceDef.label
choices[#choices + 1] = {id = id, def = choiceDef, label = isstring(label) and label or ""}
byID[id] = choiceDef
end
end

local dynamicText = net.ReadBool() and net.ReadString() or nil
local maxDist = NPC.GetMaxDistance(npc, def)
local state = {
npc = npc, defID = def.id, def = def, nodeID = nodeID, node = node,
name = def.name, role = def.role or "", theme = def.theme or "",
text = dynamicText ~= nil and dynamicText or (isstring(node.text) and node.text or ""),
choices = choices, charID = IsValid(ply) and ply:GetCharID() or 0, maxDistSqr = maxDist * maxDist,
}
NPC.ActiveSession, sessionChoices = state, byID
hook.Add("Think", "Paradox:NPCSession", monitorSession)
hook.Add("EntityRemoved", "Paradox:NPCSession", onEntRemoved)

if action == Action.Open then
playSoundCue(def.dialogStart)
usingFallback = hook.Run("Paradox:NPCOpenUI", npc, state) ~= true

if usingFallback then openFallbackMenu(state) else closeFallbackMenu() end
elseif hook.Run("Paradox:NPCUpdateUI", npc, state) ~= true and usingFallback then
openFallbackMenu(state)
end
end)

hook.Add("PostDrawTranslucentRenderables", "Paradox:NPCWorld", function(depth, skybox)
if depth or skybox or not next(NPC.LiveEntities) then return end

local ply = LocalPlayer()

if not IsValid(ply) then return end

local eye, ang = ply:EyePos(), ply:EyeAngles()
local pitch, yaw = math.rad(ang.p), math.rad(ang.y)
local cosP = math.cos(pitch)
local fx, fy, fz = cosP * math.cos(yaw), cosP * math.sin(yaw), -math.sin(pitch)

for npc in pairs(NPC.LiveEntities) do
if not IsValid(npc) then
NPC.LiveEntities[npc] = nil
elseif not npc:IsDormant() then
local pos = npc:GetPos()
local dx, dy, dz = pos.x - eye.x, pos.y - eye.y, pos.z - eye.z

if dx * dx + dy * dy + dz * dz <= WORLD_DRAW_DIST_SQR
and dx * fx + dy * fy + (dz + HEAD_VIS_Z) * fz > VIS_DOT_MARGIN then
hook.Run("Paradox:NPCDrawWorld", npc, NPC.GetDef(npc))
end
end
end
end)

hook.Add("ShutDown", "Paradox:NPC", clearSession)

