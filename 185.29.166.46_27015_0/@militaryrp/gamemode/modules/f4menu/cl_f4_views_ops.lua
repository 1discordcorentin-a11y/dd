-- oink.industries
-- lua source: @militaryrp/gamemode/modules/f4menu/cl_f4_views_ops.lua
local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local C, R = UI.Theme.colors, UI.Renderer
local S = ParadoxMRP.F4._cl
local icons = {service = "clock", captures = "flag", kills = "crosshair"}
local rowStart = MRPUI.ThemeColor("surface", 227, -2, 0, 1)
local rowMiddle = MRPUI.ThemeColor("surface", 179, -2, 0, 1)
local rowEnd = MRPUI.ThemeColor("surface", 66, -2, 0, 1)

local function duration(seconds)
local minutes = math.floor(seconds / 60)
if minutes < 60 then return minutes .. " min" end
local suffix = minutes % 60
return math.floor(minutes / 60) .. " h" .. (suffix > 0 and string.format(" %02d", suffix) or "")
end

local function progressText(id, value, target)
if id == "service" then
if target < 3600 then return math.floor(value / 60) .. " / " .. duration(target) end
return duration(value) .. " / " .. duration(target)
end

return value .. " / " .. target
end

local function missions(canvas, u, label, defs, progress, width, top)
local completed = 0
local header = vgui.Create("DPanel", canvas)
header:Dock(TOP)
header:SetTall(u(72))
header:DockMargin(0, top, 0, u(4))
local font = MRPUI.Font("action")
for i, def in ipairs(defs) do
local task = progress and progress[def.id]
local done = task and task.completed
local amount = task and task.progress or 0
local ratio = math.Clamp(amount / math.max(def.target, 1), 0, 1)
local text = MRPUI.FitText(def.label, font, width * 0.58)
local status = done and "TERMINÉE" or progressText(def.id, amount, def.target)
local reward = "+" .. S.formatNumber(def.reward) .. " XP"
local icon = done and "check" or icons[def.id] or "flag"
local accent = done and C.success or C.gold
if done then completed = completed + 1 end

local row = vgui.Create("DPanel", canvas)
row:Dock(TOP)
row:SetTall(u(93 * i) - u(93 * (i - 1)))
row.Paint = function(self, w, h)
local mid = math.floor(w * 0.6)
R.Gradient(0, 0, mid, h, 0, rowStart, rowMiddle, false, self)
R.Gradient(mid, 0, w - mid, h, 0, rowMiddle, rowEnd, false, self)
if i < #defs then R.Rect(0, h - 1, w, 1, 0, C.line) end
UI.Icon(icon, u(24), h / 2 - u(12), u(24), C.text)
MRPUI.DrawText(text, "action", u(72), u(36), C.text, 0, 1)
local length = w - u(410)
R.Rect(u(72), u(64), length, u(6), 0, C.line)
R.Rect(u(72), u(64), length * ratio, u(6), 0, accent)
draw.SimpleText(status, MRPUI.Font(done and "section" or "data"), w - u(314), h / 2, done and C.success or C.muted, 0, 1)
draw.SimpleText(reward, MRPUI.Font("data"), w - u(152), h / 2, C.goldHover, 0, 1)
end
end
local summary = completed .. " / " .. #defs .. " TERMINÉES"
local paintSummary, summaryWidth = MRPUI.MetaCaption(summary)
header.Paint = function(_, w, h)
MRPUI.DrawText(label, "heading", u(24), h / 2, C.text, 0, 1)
paintSummary(w - u(42) - summaryWidth, h / 2, C.muted)
end
end

function S.buildProgressionView(body, u)
local prog = ParadoxMRP.Progression
local char = LocalPlayer():GetChar()
local w, h = body:GetSize()
local left, split = u(572), u(732)
local text = "text18"

local function update(state, failed)
if not IsValid(body) or LocalPlayer():GetChar() ~= char then return end
body:Clear()
local xp = state and state.xp or char:GetXp()
local level, current, span, frac = prog.ProgressInLevel(xp)
local maxed = level >= prog.Config.maxLevel
local nextLevel = maxed and "NIVEAU MAXIMAL" or "NIVEAU " .. (level + 1)
local amount = maxed and S.formatNumber(xp) .. " XP" or S.formatNumber(current) .. " / " .. S.formatNumber(span) .. " XP"
local percent = string.format("%.1f %%", frac * 100):gsub("%.", ",")
S.label(body, "PROGRESSION", "display", 0, u(58), left, u(86))
S.label(body, "NIVEAU", "headline", 0, u(214), u(140), u(96))
S.label(body, tostring(level), "number", u(144), u(202), u(180), u(120), C.goldHover)
S.label(body, nextLevel, "action", left - u(222), u(214), u(198), u(96), C.muted, 6)
S.label(body, amount, "data", u(36), u(329), left - u(160), u(42))
S.label(body, percent, "data", 0, u(329), left - u(4), u(42), C.goldHover, 6)
body.Paint = function(_, _, bh)
UI.Icon("star", 0, u(338), u(24), C.text)
if not maxed then UI.Icon("chevron_right", left - u(144), u(250), u(24), C.text) end
if state then
UI.Icon("clock", 0, bh - u(245), u(24), C.text)
R.Rect(0, bh - u(201), left, 1, 0, C.line)
end
end
local track = vgui.Create("DPanel", body)
track:SetPos(0, u(378))
track:SetSize(left, u(12))
track.Paint = function(_, bw, bh)
R.Rect(0, 0, bw, bh, 0, C.line)
R.Rect(0, 0, bw * frac, bh, 0, C.gold)
end
if not maxed then
local remaining = "Encore " .. S.formatNumber(span - current) .. " XP avant le niveau " .. (level + 1) .. "."
S.label(body, remaining, text, 0, u(397), left, u(44), C.muted)
end
if not state then
local message = failed and "Missions indisponibles. Rouvrez cet onglet pour réessayer." or "Chargement des missions…"
S.label(body, message, text, split, u(60), w - split, u(46), C.muted)
return
end

local tasks = S.scroll(body, split, u(58), w - split, h - u(116)):GetCanvas()
missions(tasks, u, "MISSIONS QUOTIDIENNES", prog.Config.missions.daily, state.daily, w - split, 0)
missions(tasks, u, "MISSIONS HEBDOMADAIRES", prog.Config.missions.weekly, state.weekly, w - split, u(47))
S.label(body, "DERNIERS GAINS", "heading", u(40), h - u(262), left - u(40), u(58))
local journal = S.scroll(body, 0, h - u(200), left, u(138))
if #state.journal == 0 then UI.EmptyNotice(journal, "Aucun gain récent.") end
for _, entry in ipairs(state.journal) do
local reward = "+" .. S.formatNumber(entry.amount) .. " XP"
local name = MRPUI.FitText(entry.reason, MRPUI.Font(text), left - u(196))
local row = vgui.Create("DPanel", journal:GetCanvas())
row:Dock(TOP)
row:SetTall(u(69))
row.Paint = function(_, rw, rh)
R.Rect(0, rh - 1, rw, 1, 0, C.line)
UI.Icon("clock", 0, rh / 2 - u(12), u(24), C.text)
draw.SimpleText(name, MRPUI.Font(text), u(40), rh / 2, C.text, 0, 1)
draw.SimpleText(reward, MRPUI.Font("data"), rw - u(116), rh / 2, C.goldHover, 0, 1)
end
end
end

update(nil)
prog.RequestState(body, update)
end

