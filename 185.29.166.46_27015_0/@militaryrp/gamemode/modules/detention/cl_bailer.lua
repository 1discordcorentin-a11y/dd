-- oink.industries
-- lua source: @militaryrp/gamemode/modules/detention/cl_bailer.lua

local MRP, UI = ParadoxMRP, Paradox.UI
local D, M, C, R = MRP.Detention, MRP.UI, UI.Theme.colors, UI.Renderer
local channel = "ParadoxMRP:Bailer"

local function close()
if IsValid(D.BailerPanel) then D.BailerPanel:Remove() end
D.BailerPanel = nil
end
close()

local function character(ply, id)
if id > 0 and IsValid(ply) and ply:IsPlayer() and ply:GetCharID() == id then return ply:GetChar() end
end

local function current(ctx)
local ply, npc = ctx.ply, ctx.npc
if ply ~= LocalPlayer() or CurTime() >= ctx.expires then return false end
if character(ply, ctx.actorID) ~= ctx.actor or not ply:Alive() then return false end
local balance = ctx.actor:GetMoney()
if not isnumber(balance) or balance < 0 or balance % 1 ~= 0 then return false end
return IsValid(npc) and npc:GetClass() == "mrp_bailer"
and ply:GetPos():DistToSqr(npc:GetPos()) <= D.Config.bailRange ^ 2
end

local function duration(seconds)
local minutes, rest = math.floor(seconds / 60), seconds % 60
if minutes == 0 then return rest .. " s" end
return minutes .. " min" .. (rest > 0 and (" " .. rest .. " s") or "")
end

local function subject(row)
return row.profile and character(row.target, row.id) == row.profile
end

local function addRow(canvas, ctx, row, u, height, submit)
local line = vgui.Create("EditablePanel", canvas)
line:Dock(TOP)
line:SetTall(height)
local pay = M.LayoutButton(line)
UI.Place(pay, u(380), u(48), u(168), u(48))
pay:SetText("PAYER")
pay.paradoxVariant = "primary"
pay:SetEnabled(ctx.actor:GetMoney() >= row.price)
pay.DoClick = function() submit(row) end
row.line, row.pay = line, pay

local term = "Peine de " .. duration(row.seconds)
local price = MRP.FormatMoney(row.price, ctx.ply)
line.Paint = function()
if not current(ctx) or not subject(row) then return end
local name = MRP.Identity.GetDisplayName(row.target, ctx.ply, true)
local agent = MRP.Identity.Config.strangerName
if row.officer and character(row.agent, row.agentID) == row.officer then
agent = MRP.Identity.GetDisplayName(row.agent, ctx.ply, true)
end
R.Rect(u(28), 0, u(520), 1, 0, C.divider)
M.DrawText(M.FitText(name, M.Font("text18"), u(336)), "text18", u(28), u(28), C.text, 0, 1)
M.DrawText(term, "body", u(28), u(58), C.muted, 0, 1)
local label = M.FitText("Agent · " .. agent, M.Font("body"), u(336))
M.DrawText(label, "body", u(28), u(82), C.muted, 0, 1)
M.DrawText(price, "data", u(548), u(28), C.text, 2, 1)
end
end

local function open(ctx)
local scale = math.min(ScrW() / 1920, ScrH() / 1080)
local function u(n) return math.floor(n * scale + 0.5) end
local root = M.CreateOverlay("ParadoxMRPBailer", nil, true)
D.BailerPanel = root
root.OnRemove = function()
if D.BailerPanel == root then D.BailerPanel = nil end
end
local function valid()
if D.BailerPanel ~= root or not IsValid(root) then return false end
if current(ctx) then return true end
close()
return false
end
local function submit(row)
if not valid() or not IsValid(row.line) then return end
if not subject(row) then return close() end
if ctx.actor:GetMoney() < row.price then return end
close()
net.Start(channel)
net.WriteUInt(ctx.ticket, 32)
net.WriteUInt(row.index, 8)
net.SendToServer()
end

local sheet = vgui.Create("EditablePanel", root)
local visible = math.Clamp(#ctx.rows, 1, 5)
local height = u(152 + 106 * visible)
sheet:SetSize(u(576), height)
sheet:Center()
local dismiss = M.LayoutButton(sheet)
UI.Place(dismiss, u(500), u(24), u(48), u(48))
dismiss:SetText("")
dismiss.paradoxVariant, dismiss.paradoxIcon = "icon", "close"
dismiss.DoClick = function() if D.BailerPanel == root then close() end end
sheet.Paint = function(_, w, h)
if not current(ctx) then return end
R.Rect(0, 0, w, h, 0, C.surface)
M.DrawText("CAUTIONS", "heading", u(28), u(48), C.text, 0, 1)
M.DrawText("Portefeuille", "body", u(28), u(98), C.muted, 0, 1)
M.DrawText(MRP.FormatMoney(ctx.actor:GetMoney(), ctx.ply), "data", u(548), u(98), C.text, 2, 1)
if #ctx.rows == 0 then
R.Rect(u(28), u(124), u(520), 1, 0, C.divider)
M.DrawText("Aucune caution disponible", "body", w / 2, u(177), C.muted, 1, 1)
end
end

if #ctx.rows > 0 then
local scroll = UI.Scroll(sheet)
scroll:DockMargin(0, u(124), 0, height - u(124 + 106 * visible))
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)
for i, row in ipairs(ctx.rows) do
local tall = u(124 + 106 * i) - u(124 + 106 * (i - 1))
addRow(canvas, ctx, row, u, tall, submit)
end
end
local money = ctx.actor:GetMoney()
root.Think = function()
if not valid() then return end
local balance = ctx.actor:GetMoney()
for i = #ctx.rows, 1, -1 do
local row = ctx.rows[i]
if not subject(row) then
row.line:Remove()
table.remove(ctx.rows, i)
if #ctx.rows == 0 then return close() end
elseif balance ~= money then
row.pay:SetEnabled(balance >= row.price)
end
end
money = balance
end
end

net.Receive(channel, function()
close()
local ctx = {
ticket = net.ReadUInt(32), actorID = net.ReadUInt(32), npc = net.ReadEntity(),
ply = LocalPlayer(), expires = CurTime() + 60, rows = {},
}
local count = net.ReadUInt(8)
ctx.actor = character(ctx.ply, ctx.actorID)
if ctx.ticket == 0 or count > 128 or not ctx.actor or not current(ctx) then return end
for i = 1, count do
local row = {
index = i, target = net.ReadEntity(), id = net.ReadUInt(32),
seconds = net.ReadUInt(11), price = net.ReadUInt(18),
}
if net.ReadBool() then
row.agent, row.agentID = net.ReadEntity(), net.ReadUInt(32)
row.officer = character(row.agent, row.agentID)
end
if row.seconds < 30 or row.seconds > D.Config.maxJailSeconds or row.price == 0 then return end
row.profile = character(row.target, row.id)
if row.profile and row.target ~= ctx.ply then ctx.rows[#ctx.rows + 1] = row end
end
if count == 0 or #ctx.rows > 0 then open(ctx) end
end)

