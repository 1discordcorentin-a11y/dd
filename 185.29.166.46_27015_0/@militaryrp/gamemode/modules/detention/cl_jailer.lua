-- oink.industries
-- lua source: @militaryrp/gamemode/modules/detention/cl_jailer.lua

local MRP, UI = ParadoxMRP, Paradox.UI
local D, M, C, R = MRP.Detention, MRP.UI, UI.Theme.colors, UI.Renderer
local channel = "ParadoxMRP:Jailer"

local function close()
if IsValid(D.JailerPanel) then D.JailerPanel:Remove() end
D.JailerPanel = nil
end
close()

local function character(ply, id)
if id > 0 and IsValid(ply) and ply:IsPlayer() and ply:Alive() and ply:GetCharID() == id then
return ply:GetChar()
end
end

local function current(ctx)
local ply, target, npc = ctx.ply, ctx.target, ctx.npc
if ply ~= LocalPlayer() or CurTime() >= ctx.expires then return false end
if character(ply, ctx.actorID) ~= ctx.actor or character(target, ctx.targetID) ~= ctx.subject then return false end
if not IsValid(npc) or npc:GetClass() ~= "mrp_jailer" then return false end
local pos, range = ply:GetPos(), D.Config.interactRange ^ 2
return pos:DistToSqr(npc:GetPos()) <= range and pos:DistToSqr(target:GetPos()) <= range
end

local function open(ctx)
local scale = math.min(ScrW() / 1920, ScrH() / 1080)
local function u(n) return math.floor(n * scale + 0.5) end
local root = M.CreateOverlay("ParadoxMRPJailer", nil, true)
D.JailerPanel = root
local function valid()
if D.JailerPanel ~= root or not IsValid(root) then return false end
if current(ctx) then return true end
close()
return false
end
root.Think = function() valid() end
root.OnRemove = function()
if D.JailerPanel == root then D.JailerPanel = nil end
end

local sheet = vgui.Create("EditablePanel", root)
sheet:SetSize(u(576), u(416))
sheet:Center()
local function button(text, icon, variant, x, y, w, h)
local b = M.LayoutButton(sheet)
UI.Place(b, u(x), u(y), u(w), u(h))
b:SetText(text)
b.paradoxVariant, b.paradoxIcon = variant, icon
return b
end
local function dismiss() if D.JailerPanel == root then close() end end
button("", "close", "icon", 500, 24, 48, 48).DoClick = dismiss
button("ANNULER", nil, "secondary", 28, 336, 184, 52).DoClick = dismiss
local send = button("INCARCÉRER", nil, "primary", 224, 336, 324, 52)

local minus = button("", "minus", "icon", 340, 144, 48, 48)
local plus = button("", "plus", "icon", 500, 144, 48, 48)
minus:SetTooltip("Retirer une minute")
plus:SetTooltip("Ajouter une minute")
local duration, reason = UI.TextEntry(sheet), UI.TextEntry(sheet)
UI.Place(duration, u(396), u(144), u(96), u(48))
UI.Place(reason, u(28), u(260), u(520), u(48))
duration.paradoxCenterEntry = true
local minutes, detail = duration.Entry, reason.Entry
minutes:SetFont(M.Font("data"))
minutes:SetNumeric(true)
minutes:SetValue("1")
detail:SetFont(M.Font("text18"))
detail:SetPlaceholderText("Motif de la détention (facultatif)")
minutes:SetUpdateOnType(true)
detail:SetUpdateOnType(true)

local hint, lastMinutes
local function values()
local raw, message = minutes:GetValue(), detail:GetValue()
if raw ~= lastMinutes then
lastMinutes = raw
duration:InvalidateLayout(true)
end
local value = raw:match("^%d+$") and tonumber(raw)
local inRange = value ~= nil and value >= 1 and value <= ctx.limit
local clean = #message <= 160 and not message:find("%c")
and not message:find("\194[\128-\159]") and isnumber(utf8.len(message))
minutes.paradoxError, detail.paradoxError = not inRange, not clean
minus:SetEnabled(inRange and value > 1)
plus:SetEnabled(inRange and value < ctx.limit)
send:SetEnabled(inRange and clean)
hint = not clean and #message <= 160 and "Texte non valide" or #message .. " / 160 octets"
if inRange and clean then return value, message end
end

for _, event in ipairs({"OnGetFocus", "OnLoseFocus"}) do
local previous = minutes[event]
minutes[event] = function(self, ...)
if previous then previous(self, ...) end
if IsValid(duration) then duration:InvalidateLayout(true) end
end
end
minutes.OnValueChange, detail.OnValueChange = values, values
values()
local function step(delta)
local value = tonumber(minutes:GetValue())
if minutes.paradoxError or not value then return end
minutes:SetText(tostring(math.Clamp(value + delta, 1, ctx.limit)))
values()
end
minus.DoClick = function() step(-1) end
plus.DoClick = function() step(1) end
send.DoClick = function()
if not valid() then return end
local value, message = values()
if not value then return end
close()
net.Start(channel)
net.WriteUInt(ctx.ticket, 32)
net.WriteUInt(value, 6)
net.WriteString(message)
net.SendToServer()
end

local range = ctx.limit == 1 and "1 minute" or "1 à " .. ctx.limit .. " minutes"
sheet.Paint = function(_, w, h)
if not current(ctx) then return end
local name = MRP.Identity.GetDisplayName(ctx.target, ctx.ply, true)
R.Rect(0, 0, w, h, 0, C.surface)
M.DrawText("MISE EN DÉTENTION", "heading", u(28), u(48), C.text, 0, 1)
M.DrawText("Personne concernée", "body", u(28), u(94), C.muted, 0, 1)
M.DrawText(M.FitText(name, M.Font("body"), u(282)), "body", w - u(28), u(94), C.text, 2, 1)
R.Rect(u(28), u(120), w - u(56), 1, 0, C.divider)
M.DrawText("Durée", "body", u(28), u(154), C.text, 0, 1)
M.DrawText(range, "text18", u(28), u(182), minutes.paradoxError and C.danger or C.muted, 0, 1)
M.DrawText("Motif", "body", u(28), u(234), C.text, 0, 1)
M.DrawText(hint, "meta", w - u(28), u(234), detail.paradoxError and C.danger or C.muted, 2, 1)
end
end

net.Receive(channel, function()
local ctx = {
ticket = net.ReadUInt(32), actorID = net.ReadUInt(32), npc = net.ReadEntity(),
target = net.ReadEntity(), targetID = net.ReadUInt(32), limit = net.ReadUInt(6),
ply = LocalPlayer(), expires = CurTime() + 60,
}
close()
if ctx.ticket == 0 or ctx.limit < 1 or ctx.limit > 30 or ctx.ply == ctx.target then return end
ctx.actor = character(ctx.ply, ctx.actorID)
ctx.subject = character(ctx.target, ctx.targetID)
if ctx.actor and ctx.subject and current(ctx) then open(ctx) end
end)

