-- oink.industries
-- lua source: @militaryrp/gamemode/modules/outposts/cl_inspection.lua
local AP = ParadoxMRP.Outposts
local CTF = ParadoxMRP.CapturePoints
if not AP.CanMountDecor() then return end

local M, UI = ParadoxMRP.UI, Paradox.UI
local R, C = UI.Renderer, UI.Theme.colors
local background = M.ThemeSwatch("input", 247)
local channel = "ParadoxMRP:OutpostInspection"
local current

local ownerLabels = {
neutral = "Neutre",
france = "France",
russie = "Russie",
}


local entrances = {
ville = "Entrée sud",
bastion = "Entrée unique à l’est",
bunker = "4 accès · Entrée principale est",
marais = "Entrée ouest",
}

local boneOffsetVec = Vector(0, 0, 0)
local aimDirVec = Vector(0, 0, 0)
local animState = {}
local lastFlagEnt = {}
local lastFlagStep = {}


local zoneIDs = {}
for _, id in ipairs(AP.Order) do
zoneIDs[id] = AP.ZoneID(id)
end

local function resolveOutpostFlag(id)
local zoneID = zoneIDs[id]
local zone = zoneID and CTF and CTF.Zones and CTF.Zones[zoneID] or nil
local idx = zone and zone.flagEntIndex or 0

if idx > 0 then
local ent = Entity(idx)

if IsValid(ent) and not ent:IsDormant() then
return ent, zone
end
end

return nil, zone
end




local function predictProgress(state, target, now, interval, dt)
if target ~= state.value then
local inst = (target - state.value) / math.max(now - state.time, interval * 0.5)
if state.rate == 0 or (inst > 0) ~= (state.rate > 0) then
state.rate = inst
else
state.rate = Lerp(0.5, state.rate, inst)
end
state.value, state.time = target, now
elseif now - state.time > interval * 2.5 then
state.rate = 0
end

local ahead = math.min(now - state.time, interval * 1.2)
local predicted = math.Clamp(state.value + state.rate * ahead, 0, 1)
state.shown = state.shown + (predicted - state.shown) * math.min(1, dt * 10)

return state.shown
end


hook.Add("Think", "ParadoxMRP:OutpostFlagAnim", function()
if MarnalAP then return end

local dt = math.min(FrameTime(), 0.1)
local now = RealTime()
local interval = CTF and CTF.Config and CTF.Config.tickInterval or 0.5

for _, id in ipairs(AP.Order) do
local flag, zone = resolveOutpostFlag(id)

if flag and zone then
local target = math.Clamp(zone.progress or 0, 0, 1)

if lastFlagEnt[id] ~= flag then
lastFlagEnt[id] = flag
lastFlagStep[id] = nil
animState[id] = {value = target, time = now, rate = 0, shown = target}
end

local state = animState[id]
local shown = predictProgress(state, target, now, interval, dt)


local sequence = flag:GetSequence()
if sequence and sequence >= 0 then
local duration = flag:SequenceDuration(sequence)
if duration and duration > 0 then flag:SetCycle((CurTime() / duration) % 1) end
end



local root = flag:LookupBone("flag_root")
local slide = flag:LookupBone("mat_coulisse")

if root and slide then
boneOffsetVec.y = (shown - 1) * AP.FlagTravel * 0.5
flag:ManipulateBonePosition(slide, boneOffsetVec, false)
flag:ManipulateBonePosition(root, boneOffsetVec, false)
lastFlagStep[id] = shown
end
end
end
end)

local function available(ply)
local medical, detention = ParadoxMRP.Medical, ParadoxMRP.Detention

return not MarnalAP and IsValid(ply) and ply:Alive() and ply:GetChar()
and medical.State(ply) == medical.NORMAL and not medical.IsBusy(ply)
and not detention.IsCuffed(ply) and not detention.IsKnockedOut(ply)
and not detention.IsJailed(ply) and not detention.IsBlindfolded(ply)
end

local function nearbyFlag(pos, id)
local flag, zone = resolveOutpostFlag(id)
local origin = (zone and isvector(zone.pos) and zone.pos)
or (flag and flag:GetPos())
or AP.GetFlagOrigin(id)

if not origin then return end

local distanceSqr = pos:DistToSqr(origin)

if distanceSqr > AP.Radius * AP.Radius then return end

if flag then
return flag, distanceSqr, zone, origin
end
end

net.Receive(channel, function()
local character = net.ReadUInt(32)
local id = AP.Order[net.ReadUInt(2) + 1]
local supplies = net.ReadUInt(8)
local oil = net.ReadUInt(8)
local ownerCode = net.ReadUInt(2)
local ownerKey = AP.OwnerByCode[ownerCode] or "neutral"
local total, ply = supplies + oil, LocalPlayer()

if not id or total > AP.Capacity or character == 0 or not available(ply) or character ~= ply:GetCharID() then
return
end

local flag = nearbyFlag(ply:GetPos(), id)
if not flag then return end

if IsValid(current) then current:Remove() end

local profile = ply:GetChar()
local root = M.CreateOverlay("ParadoxMRPOutpostInspection")
current = root
root.Think = function(self)
if not available(ply) or ply:GetChar() ~= profile or ply:GetCharID() ~= character
or nearbyFlag(ply:GetPos(), id) ~= flag then
self:Remove()
end
end

local scale = math.min(ScrW() / 1920, ScrH() / 1080)
local function u(n) return math.floor(n * scale + 0.5) end

local title = string.upper(AP.Definitions[id].name)
local subtitle = "FOB légère · Niveau 1 · " .. (ownerLabels[ownerKey] or "Neutre")
local stock = total .. " / " .. AP.Capacity
local supplyText, oilText = tostring(supplies), tostring(oil)
local sheet = vgui.Create("EditablePanel", root)
sheet:SetSize(u(624), u(368))
sheet:Center()
sheet.Paint = function(_, w, h)
R.Rect(0, 0, w, h, u(2), background)
M.DrawText(title, "headline", u(32), u(52), C.text, 0, 1)
M.DrawText(subtitle, "text18", u(32), u(96), C.muted, 0, 1)
M.DrawText("Stock du chantier", "action", u(32), u(154), C.text, 0, 1)
M.DrawText(stock, "data", u(592), u(154), C.gold, 2, 1)
M.ProgressBar(u(32), u(180), u(560), u(6), total / AP.Capacity, C.gold)
M.DrawText("Fournitures", "text18", u(32), u(218), C.muted, 0, 1)
M.DrawText(supplyText, "data", u(592), u(218), C.text, 2, 1)
M.DrawText("Pétrole", "text18", u(32), u(254), C.muted, 0, 1)
M.DrawText(oilText, "data", u(592), u(254), C.text, 2, 1)
R.Rect(u(32), u(288), u(560), 1, 0, C.divider)
M.DrawText("Bâtiments  1 / 1", "body", u(32), u(326), C.muted, 0, 1)
M.DrawText(entrances[id], "body", u(592), u(326), C.muted, 2, 1)
end

local close = M.LayoutButton(sheet)
UI.Place(close, u(544), u(32), u(48), u(48))
close:SetText("")
close.paradoxVariant, close.paradoxIcon = "icon", "close"
close.DoClick = function() M.CloseOverlay(root) end
end)

local offset = Vector(0, 0, 45)
local AIM_DOT_THRESHOLD = 0.65
local labelInspect = "Consulter l’avant-poste"
local labelStartCapture = "Engager la capture"

local function resolveActionLabel(ply, zone)
if not zone then return labelInspect end

local char = ply:GetChar()
local faction = char and char:GetFaction() or ""

if faction ~= "" and zone.useToStart and zone.ownerFaction ~= faction then
return labelStartCapture
end

return labelInspect
end

local function drawMarker(name, distanceSqr, aimed, actionLabel)

local distance = math.floor(math.sqrt(distanceSqr) / 100 + 0.5) .. " m"
local pad = UI.Scale(12)
local nameWidth = M.TextWidth(name, "body")
local markerWidth = pad * 3 + nameWidth + M.TextWidth(distance, "meta")
local width = markerWidth
local key, keyWidth

if aimed then
key = string.upper(input.LookupBinding("+use") or "E")
keyWidth = math.max(UI.Scale(28), M.TextWidth(key, "meta") + pad)
width = width + pad * 2 + keyWidth + M.TextWidth(actionLabel, "body")
end

local x = math.floor((ScrW() - width) / 2)

local y = math.floor(ScrH() * 0.57) + UI.Scale(58)
R.Rect(x, y - pad * 2, width, pad * 4, 0, background)
M.DrawText(name, "body", x + pad, y, C.text, 0, 1)
M.DrawText(distance, "meta", x + pad * 2 + nameWidth, y, C.muted, 0, 1)
if not aimed then return end

local keyX = x + markerWidth
R.Rect(keyX, y - pad, keyWidth, pad * 2, 0, C.line)
M.DrawText(key, "meta", keyX + keyWidth / 2, y, C.text, 1, 1)
M.DrawText(actionLabel, "body", keyX + keyWidth + pad, y, C.text, 0, 1)
end

hook.Add("HUDPaint", channel, function()
if IsValid(current) or vgui.CursorVisible() then return end

local ply = LocalPlayer()

if not IsValid(ply) then return end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

local pos = ply:GetPos()

for _, id in ipairs(AP.Order) do
local flag, distanceSqr, zone, origin = nearbyFlag(pos, id)

if flag then
if not available(ply) or not ParadoxMRP.Binds.CanTriggerShortcut() then return end

if ParadoxMRP.F4.IsOpen() or IsValid(ParadoxMRP.Characters._cl.overlay)
or IsValid(ParadoxMRP.Scoreboard._cl.rootOverlay) then
return
end

local site = AP.Definitions[id]

aimDirVec:Set(origin)
aimDirVec:Add(offset)
aimDirVec:Sub(ply:EyePos())
aimDirVec:Normalize()
local aimed = ply:GetAimVector():Dot(aimDirVec) >= AIM_DOT_THRESHOLD
drawMarker(zone and zone.name or site.name, distanceSqr, aimed, resolveActionLabel(ply, zone))

return
end
end
end)

