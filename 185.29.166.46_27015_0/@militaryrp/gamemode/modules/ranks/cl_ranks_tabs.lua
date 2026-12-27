-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_ranks_tabs.lua
local UI, T, MRP = Paradox.UI, ParadoxMRP.UI, ParadoxMRP
local R, C, Ranks = UI.Renderer, UI.Theme.colors, MRP.Ranks
local CL = Ranks._cl
local V = CL.View
local pane, clear = T.ThemeSwatch("canvas", 218), T.ThemeSwatch("canvas", 0)
local solid = T.ThemeSwatch("raised", 255, -1, 0, 0)
local track = T.ThemeSwatch("line", 255, -3, -2, -3)
local CAREER_DIVIDERS_Y = {172, 449, 660}


function CL.EchelonFraction(state, duration, index)
if state.promotionGoal or index < 1 or index > state.maxEchelon then return 0 end
if index <= state.stepsDone then return 1 end
if index ~= state.stepsDone + 1 or duration <= 0 or state.readyNomination then return 0 end
return math.Clamp(state.stepSeconds / duration, 0, 1)
end

local function progressRows(state, duration)
local rows = {}
if state.promotionGoal then return rows end
for i = 1, state.maxEchelon do
local fraction = CL.EchelonFraction(state, duration, i)
local current = not state.readyNomination and i == state.stepsDone + 1 and duration > 0
local percent = fraction > 0 and fraction < 0.01 and "< 1 %" or math.floor(fraction * 100) .. " %"
rows[i] = {
label = string.format("%02d", i), fraction = fraction, percent = percent,
current = current,
}
end
return rows
end

local function describePerk(entry)
local def = Ranks.Perks[entry.id]
local d = entry.data or {}
if entry.id == "max_hp" then return "Vie maximale : " .. tostring(d[1] or 100) .. " PV" end
if entry.id == "max_armor" then return "Armure maximale : " .. tostring(d[1] or 0) end
if entry.id == "extra_armor" then return "Armure bonus au spawn : +" .. tostring(d[1] or 0) end
if entry.id == "give_weapon" then return "Arme de fonction : " .. tostring(d[1] or "—") end
if entry.id == "give_ammo" then return "Munitions : +" .. tostring(d[2] or 0) .. " (" .. tostring(d[1] or "") .. ")" end
if entry.id == "salary_bonus" then
local mode = d[2] or "add"
if mode == "set" then return "Solde fixe : " .. ParadoxMRP.FormatMoney(d[1] or 0) end
if mode == "multiply" then return "Multiplicateur de solde : ×" .. tostring(d[1] or 1) end
return "Bonus de solde : +" .. ParadoxMRP.FormatMoney(d[1] or 0)
end
if entry.id == "speed_bonus" then
return string.format("Mobilité : marche %+d / course %+d", tonumber(d[1]) or 0, tonumber(d[2]) or 0)
end
if entry.id == "set_bodygroup" then
return "Insigne / tenue : " .. tostring(d[1] or "Bodygroup") .. " = " .. tostring(d[2] or 0)
end
return def and def.label or entry.id
end

local function gradeHeader(header, id, rank, after, unit, u)
local S = MRP.F4._cl
local function fit(name, width)
for _, role in ipairs({"display", "headline", "heading", "action"}) do
if T.TextWidth(name, role) <= u(width) then return name, role end
end
return T.FitText(name, T.Font("action"), u(width)), "action"
end
local current, role = fit(S.upper(rank.name), 464)
local nextName = T.FitText(S.upper(after and after.name or "Grade maximal"), T.Font("heading"), u(304))
header.Paint = function(self, w)
Ranks.DrawInsignia(id, rank, unit, 0, u(27), u(94))
T.DrawText("GRADE ACTUEL", "section", u(118), u(40), self:IsHovered() and C.gold or C.muted, 0, 1)
T.DrawText(current, role, u(118), u(92), C.text, 0, 1)
if after then Ranks.DrawInsignia(id, after, unit, w - u(72), u(38), u(72)) end
T.DrawText("PROCHAIN GRADE", "section", w - u(92), u(50), C.muted, 2, 1)
T.DrawText(nextName, "heading", w - u(92), u(92), C.text, 2, 1)
return true
end
end


local function progress(parent, left, top, width, ply, rank, nextRank, u, serviceProgress)
local card = V.Panel(parent, left, top, width, 242)
local duration = Ranks.GetStepDuration(rank)
local quota = math.max(1, tonumber(Ranks.Config.dailyQuotaSeconds) or 14400)
local rows, status, amount, today, time, single
local function refresh()
local state = Ranks.GetPlayerProgressState(ply)
state.promotionProgress = state.promotionProgress or serviceProgress
local i = state.stepsDone + 1
local updated = progressRows(state, duration)
if rows and rows[i] and updated[i] and updated[i].fraction > rows[i].fraction then
updated[i].from = rows[i].fraction
updated[i].started = RealTime()
end
rows, amount, single = updated, "", nil
local steps = state.maxEchelon
if state.promotionGoal then
status = Ranks.FormatServiceProgress(state)
single = CL.computeStepFraction(rank, state)
if not state.promotionProgress and ply ~= LocalPlayer() then
status = "Temps de service non communiqué"
end
elseif state.readyNomination then
status = nextRank and "Éligible à la nomination" or "Échelons validés"
if steps > 0 then amount = steps .. " / " .. steps end
elseif steps == 0 and state.promotionMode == "nomination" then
status = nextRank and "Nomination par le commandement" or "Grade maximal"
elseif duration <= 0 then
status = "Durée à définir"
elseif steps == 0 then
status = "Grade initial · hors quota"
single = CL.computeStepFraction(rank, state)
amount = Ranks.FormatDuration(state.initialSeconds) .. "  /  " .. Ranks.FormatDuration(duration)
else
status = "Échelon " .. i .. "  /  " .. steps
amount = Ranks.FormatDuration(state.stepSeconds) .. "  /  " .. Ranks.FormatDuration(duration)
end
if not Ranks.Config.autoPromoteEnabled and not state.readyNomination and state.promotionMode ~= "nomination" then
status = "Progression suspendue"
end
status = MRP.F4._cl.upper(status)
today = state.dailySeconds >= quota and "Quota atteint" or "Temps comptabilisé aujourd’hui"
time = Ranks.FormatDuration(state.dailySeconds) .. "  /  " .. Ranks.FormatDuration(quota)
end
refresh()
card.Paint = function(_, w)
T.DrawText(status, "heading", 0, u(44), C.text, 0, 1)
T.DrawText(amount, "data", w, u(44), C.text, 2, 1)
local cols = #rows > 10 and math.ceil(#rows / 2) or #rows
for i, row in ipairs(rows) do
local column = (i - 1) % cols
local shift = #rows <= 10 and 0 or i > cols and 24 or -25
local x = math.floor(column * (w + u(12)) / cols)
local bw = math.floor((column + 1) * (w + u(12)) / cols) - u(12) - x
local fraction = row.fraction
if row.from then
local elapsed = math.Clamp((RealTime() - row.started) / 0.35, 0, 1)
fraction = row.from + (fraction - row.from) * elapsed
if elapsed == 1 then row.from = nil end
end
local done = row.fraction >= 1
T.DrawText(row.label, "data", x + bw / 2 - u(done and 14 or row.current and 23 or 0), u(100 + shift),
done and C.text or row.current and C.gold or C.muted, 1, 1)
if done then UI.Icon("check", x + bw / 2 + u(8), u(89 + shift), u(22), C.text)
elseif row.current then T.DrawText(row.percent, "meta", x + bw / 2 + u(21), u(100 + shift), C.gold, 1, 1) end
R.Rect(x, u(124 + shift), bw, u(13), 0, track)
if fraction > 0 then R.Rect(x, u(124 + shift), math.max(1, math.floor(bw * fraction + 0.5)), u(13), 0, C.gold) end
end
if single then T.ProgressBar(0, u(108), w, u(13), single, C.gold) end
R.Rect(0, u(174), w, u(56), 0, solid)
UI.Icon("clock", u(18), u(190), u(24), C.text)
T.DrawText(today, "body", u(56), u(202), C.muted, 0, 1)
T.DrawText(time, "data", w - u(18), u(202), C.text, 2, 1)
end

return refresh
end

local function awards(parent, title, list, y, isMedal, u)
local count = #list
local cols = isMedal and 2 or 3
local row = V.Panel(parent, 40, y, 974, isMedal and 110 or 160)
V.Label(row, title, "heading", 0, 0, 160, 48)
V.Label(row, string.format("%02d", count), "meta", 135, 0, 60, 48, C.muted)
if count == 0 then
V.Label(row, isMedal and "Aucune médaille" or "Aucun brevet", "text18", 0, 54, 700, 42, C.muted)
return
end
local function show(page)
local tiles = V.Panel(row, 0, 0, 974, isMedal and 110 or 160)
local pages = math.ceil(count / cols)
if pages > 1 then
V.Pager(tiles, 746, 0, 228, page, pages, function(to)
tiles:Remove()
show(to)
end)
end
for i = 1, cols do
local entry = list[(page - 1) * cols + i]
if not entry then break end
local x = isMedal and 500 or 332
local box = V.Panel(tiles, (i - 1) * x, 54, x - 24, isMedal and 46 or 96)
local start = isMedal and 136 or 104
local text = entry.title:gsub("^Brevet militaire de ", ""):gsub("^Brevet d’", ""):gsub("^Médaille de la ", "")
text = text:gsub("^%l", string.upper)
box:SetTooltip(entry.title)
local label = V.Label(box, text, "body", start, 0, x - start - 26, isMedal and 46 or 96)
label:SetWrap(true)
box.Paint = function(_, w, h)
if isMedal then
V.Award("medal", entry.id, 0, u(8), u(116), u(30), entry.variant)
else
R.Rect(0, 0, w, h, 0, solid)
R.Rect(u(7), u(5), u(88), u(86), 0, pane)
V.Award("certificate", entry.id, u(9), u(6), u(84), u(84))
end
end
end
end
show(1)
end

local function hierarchy(parent, group, id, rank, unit, u, canCommand)
local data = V.Panel(parent, 722, 0, 1054, 820, pane)
V.Label(data, "HIÉRARCHIE", "heading", 40, 24, 680, 54)
V.Button(data, "RETOUR", 832, 24, 182, 52, "secondary", function() data:Remove() end)
local list = MRP.F4._cl.scroll(data, u(40), u(100), u(974), u(682)):GetCanvas()
local y = 0
local function line(s)
V.Label(list, s, "text18", 0, y, 940, 40, C.muted)
y = y + 42
end
if canCommand or rank.canDemote then
line((canCommand and "Promotion" or "") .. (canCommand and rank.canDemote and "  /  " or "")
.. (rank.canDemote and "Rétrogradation" or ""))
end
for _, entry in ipairs(rank.perks or {}) do line(describePerk(entry)) end
if rank.models and #rank.models > 1 then
V.Label(list, "TENUE DE GRADE", "action", 0, y, 300, 48)
for i = 1, math.min(6, #rank.models) do
V.Button(list, "#" .. i, 220 + i * 78, y, 68, 46, "secondary", function()
RunConsoleCommand("paradoxmrp_rank_model", tostring(i))
net.Start("ParadoxMRP:RankSelectModel")
net.WriteUInt(i, 8)
net.SendToServer()
end)
end
y = y + 62
end
for i, other in ipairs(group.ranks) do
local mode, goal = Ranks.GetPromotionRule(group.ranks[i - 1], other)
local amount = goal and (goal .. (mode == "xp" and " XP" or " min"))
or (other.maxEchelon > 0 and other.maxEchelon .. " × " or "") .. Ranks.FormatDuration(Ranks.GetStepDuration(other))
local row = V.Panel(list, 0, y, 940, 66, i == rank.id and C.selected or solid)
V.Panel(row, 12, 8, 50, 50).Paint = function(_, w) Ranks.DrawInsignia(id, i, unit, 0, 0, w) end
V.Label(row, other.name, "action", 86, 0, 370, 66)
V.Label(row, Ranks.AccessModeLabels[other.accessMode] or "", "body", 464, 0, 298, 66, C.muted)
V.Label(row, amount, "meta", 760, 0, 158, 66, C.muted, 6)
y = y + 70
end
end

function CL.buildCareerTab(parent, u, _, canCommand)
local ply = LocalPlayer()
local char = ply:GetChar()
local rank, id, group = Ranks.GetPlayerRank(ply)
if not rank then
V.Label(parent, "Aucun grade actif", "heading", 0, 0, 1776, 824, C.muted, 5)
return
end
local S = MRP.F4._cl
local unit = char:GetRegimentID()
if not T.UnitCatalog.units[unit] and Paradox.Jobs[char:GetJob()] then unit = T.UnitCatalog.UnitKey(Paradox.Jobs[char:GetJob()]) end
local reg = MRP.JobRegiments[unit]
local preview = T.ModelPreview(parent, ply:GetModel(), 0, 0, u(652), u(820), {bust = true, skin = ply:GetSkin(), interactive = true})
S.dressPreview(preview, ply)
local identity = V.Panel(parent, 0, 586, 654, 234)
identity.Paint = function(_, w, h)
R.Gradient(0, 0, w, h, 0, clear, pane, true)
V.Crest(unit, u(14), u(96), u(102))
end
V.Label(identity, T.FitText(S.upper(char:GetName()), T.Font("display"), u(512)), "display", 132, 90, 518, 82)
V.Label(identity, reg and reg.name or group.name, "text18", 132, 162, 512, 38, C.muted)
local card = V.Panel(parent, 722, 0, 1054, 820)
card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, pane)

for _, y in ipairs(CAREER_DIVIDERS_Y) do
R.Rect(u(40), u(y), u(974), 1, 0, C.divider)
end
end

local after = group.ranks[rank.id + 1]
local header = V.Button(card, "", 40, 18, 974, 140, "ghost", function()
hierarchy(parent, group, id, rank, unit, u, canCommand)
end)
header:SetTooltip("Hiérarchie, avantages et tenues")
gradeHeader(header, id, rank, after, unit, u)
CL.refreshProgress = progress(card, 40, 182, 974, ply, rank, after, u)
awards(card, "BREVETS", char:GetCareerCertificates(), 471, false, u)
awards(card, "MÉDAILLES", char:GetCareerMedals(), 682, true, u)
end


function CL.BuildMemberCareer(parent, u, ply, serviceProgress)
local rank, id, group = Ranks.GetPlayerRank(ply)
local char = ply:GetChar()
if not rank or not char then
V.Label(parent, "Aucun grade actif", "heading", 0, 0, 1264, 636, C.muted, 5)
return
end
local unit = char:GetRegimentID()
local job = Paradox.Jobs[char:GetJob()]
if not T.UnitCatalog.units[unit] and job then unit = T.UnitCatalog.UnitKey(job) end
local after = group.ranks[rank.id + 1]
local header = V.Panel(parent, 40, 40, 1184, 140)
header:SetMouseInputEnabled(false)
gradeHeader(header, id, rank, after, unit, u)
V.Panel(parent, 40, 212, 1184, 1, C.divider)
CL.refreshMemberProgress = progress(parent, 40, 252, 1184, ply, rank, after, u, serviceProgress)
end

