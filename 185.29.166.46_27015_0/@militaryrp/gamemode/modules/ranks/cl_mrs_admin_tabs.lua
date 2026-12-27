-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_mrs_admin_tabs.lua

local UI, T, Ranks = Paradox.UI, ParadoxMRP.UI, ParadoxMRP.Ranks
local C, CL, E = UI.Theme.colors, Ranks._cl, Ranks._editorUI
local V = CL.View
local pending

local function warn(text)
chat.AddText(C.danger, "[MRBS] " .. text)
end

net.Receive("ParadoxMRP:RanksOfflineQuery", function()
local len = net.ReadUInt(16)
if not pending or len <= 0 or len > 60000 then return end
local reply = pending
pending = nil
local json = util.Decompress(net.ReadData(len))
local decoded = isstring(json) and util.JSONToTable(json)
if IsValid(reply.pane) and Ranks.IsAdmin(LocalPlayer()) then
reply.show(istable(decoded) and decoded or {})
end
end)

local function membership(entry)
local job = Paradox.Jobs[entry.job]
local _, id = Ranks.GetGroupForJob(entry.job)
id = id or entry.faction
local unit = job and T.UnitCatalog.UnitKey(job)
local info = ParadoxMRP.JobRegiments[unit] or ParadoxMRP.JobCorps[unit]
local data = entry.ranks[id]
return unit, info, id, data and Ranks.Get(id, data.rankID)
end

local function assignment(pane, entry, u, cancel)
pane:Clear()
if not entry then
V.Label(pane, "Sélectionnez un personnage", "text18", 30, 320, 1056, 60, C.muted, 5)
return
end
local unit, info, groupID, rank = membership(entry)
local badge = V.Panel(pane, 30, 38, 1086, 84)
badge.Paint = function(_, w, h)
V.Crest(unit, 0, 0, h)
if rank then Ranks.DrawInsignia(groupID, rank, unit, w - u(66), u(9), u(66)) end
end
local name = T.FitText(ParadoxMRP.F4._cl.upper(entry.name), T.Font("headline"), u(760))
V.Label(pane, name, "headline", 132, 38, 770, 54)
local unitName = info and info.name or entry.faction
V.Label(pane, (rank and rank.name or "—") .. "  /  " .. unitName, "text18", 132, 91, 920, 30, C.muted)
V.Label(pane, "#" .. entry.id, "meta", 882, 42, 144, 78, C.muted, 6)
E.Line(pane, 30, 156, 1086)
V.Label(pane, "AFFECTATION", "heading", 30, 178, 650, 66)
E.Line(pane, 30, 248, 1086)
V.Label(pane, "Groupe", "text18", 33, 248, 300, 84)
E.Line(pane, 30, 332, 1086)
V.Label(pane, "Nouveau grade", "text18", 33, 332, 300, 84)

local selected, newID, picker
local function matchingRank()
local data = entry.ranks[selected]
return data and data.rankID
end
local apply = V.Button(pane, "APPLIQUER LE GRADE", 826, 650, 290, 52, "primary", function()
local target = Ranks.Groups[selected] and Ranks.Groups[selected].ranks[newID]
if not target or matchingRank() == newID then return end
V.Confirm("APPLIQUER LE GRADE ?", entry.name, Ranks.Groups[selected].name .. " / " .. target.name, function()
if not IsValid(pane) or not Ranks.IsAdmin(LocalPlayer()) then return end
net.Start("ParadoxMRP:RanksOfflineSet")
net.WriteUInt(entry.id, 32)
net.WriteString(selected)
net.WriteUInt(newID, 8)
net.SendToServer()

cancel(true)
end)
end)
local function setGroup(id)
selected, newID = id, nil
apply:SetEnabled(false)
if IsValid(picker) then picker:Remove() end
picker = V.Select(pane, 694, 348, 422, 52, E.RankChoices(Ranks.Groups[id]), matchingRank(), function(index)
newID = index
apply:SetEnabled(index ~= matchingRank())
end)
end
local groups = E.GroupChoices()
local initial = Ranks.Groups[groupID] and groupID or groups[1].value
V.Select(pane, 694, 264, 422, 52, groups, initial, setGroup)
setGroup(initial)
E.Line(pane, 30, 628, 1086)
V.Button(pane, "ANNULER", 648, 650, 162, 52, "secondary", function() cancel(false) end)
end

local function offline(parent, u)
local left = E.Box(parent, 0, 598)
local pane = E.Box(parent, 630, 1146)
V.Label(left, "PERSONNAGES HORS LIGNE", "heading", 30, 22, 538, 60)
local list = V.Panel(left, 30, 164, 538, 560)
local rows, index, page = {}, nil, 1
local message = "Cherchez un nom ou un identifiant Steam"
local function render()
list:Clear()
local offset = (page - 1) * 6
if #rows == 0 then V.Label(list, message, "text18", 0, 0, 538, 86, C.muted, 5) end
for i = 1, math.min(6, #rows - offset) do
local current = i + offset
local entry = rows[current]
local unit, info, _, grade = membership(entry)
local title = T.FitText(entry.name, T.Font("action"), u(395))
local detail = (grade and grade.short or "—") .. "   /   " .. (info and (info.short or info.name) or entry.faction)
local row = E.Row(list, 0, (i - 1) * 82, 538, 82, u, index == current, function()
index = current
render()
end)
row:SetTooltip("#" .. entry.id .. " · " .. entry.steamid)
row.PaintOver = function(_, _, h)
V.Crest(unit, u(16), h / 2 - u(23), u(46))
T.DrawText(title, "action", u(84), u(30), C.text, 0, 1)
T.DrawText(detail, "meta", u(84), u(57), C.muted, 0, 1)
end
end
V.Pager(list, 0, 494, 538, page, math.max(1, math.ceil(#rows / 6)), function(nextPage)
page, index = nextPage, nil
render()
end)
assignment(pane, rows[index], u, function(clear)
index = nil
if clear then
rows, page = {}, 1
message = "Appuyez sur Entrée pour actualiser"
end
render()
end)
end
local search = V.Search(left, 30, 94, 538, 52, "Nom ou identifiant Steam")
local nextRequest, scheduled, expires = 0
local function request()
local query = string.Trim(search:GetValue())
if #query < 2 or #query > 63 then
message = "Saisissez un nom ou un identifiant valide"
render()
return
end
pending = {pane = left, show = function(results)
expires = nil
if string.Trim(search:GetValue()) ~= query then return end
message, rows, page = "Aucun résultat", results, 1
index = rows[1] and 1 or nil
render()
end}
nextRequest, expires = RealTime() + 1.05, RealTime() + 8
message = "Recherche en cours…"
render()
net.Start("ParadoxMRP:RanksOfflineQuery")
net.WriteString(query)
net.SendToServer()
end
local function schedule(delay)
rows, index, page = {}, nil, 1
message = "Appuyez sur Entrée pour rechercher"
render()
scheduled = math.max(nextRequest, RealTime() + delay)
end

left.Think = function()
if expires and RealTime() >= expires then
expires = nil
if pending and pending.pane == left then pending = nil end
message = "Recherche indisponible. Réessayez avec Entrée."
render()
end
if not scheduled or expires or RealTime() < scheduled then return end
scheduled = nil
request()
end
search.OnValueChange = function() schedule(0.5) end
search.OnEnter = function() schedule(0) end
left.OnRemove = function()
if pending and pending.pane == left then pending = nil end
end
render()
end

local function settings(parent, cfg, cancel, u)
local layout = E.Box(parent, 0, 570)
local progression = E.Box(parent, 602, 570)
local commands = E.Box(parent, 1204, 572)
local function section(pane, title, y)
V.Label(pane, title, "heading", 30, y + 22, 510, 62)
E.Line(pane, 30, y + 98, 510)
return E.Form(pane, 30, y + 98, 510, cfg, u)
end
local display = section(layout, "AFFICHAGE", 0)
display.check("Grade au-dessus du joueur", "show3D2D")
display.check("Badge sur le HUD", "showHUD")
display.check("Préfixe du nom RP", "formatPlayerName")
local formats = {}
for i, fmt in ipairs(Ranks.NameFormats) do
formats[i] = {label = fmt:gsub("{0}", "CPL"):gsub("{1}", "Durand"), value = i}
end
display.select("Format du nom", 222, formats, cfg.nameFormat, function(value) cfg.nameFormat = value end)
display.field("Distance maximale", 130, "maxDistance", 80, 1200, "u")
display.field("Taille de l’icône", 130, "iconSize", 16, 64, "px")
local promo = section(progression, "PROGRESSION", 0)
promo.check("Progression automatique", "autoPromoteEnabled")
promo.field("Quota quotidien", 130, "dailyQuotaSeconds", 60, 86400, "duration")
promo.field("Durée du grade initial", 130, "defaultInitialSeconds", 0, 86400, "duration")
promo.check("Limiter à un grade par promotion", "officerNextRankOnly")
promo.check("Exiger tous les échelons", "nominationRequiresMaxEchelon")
section(progression, "SOLDE", 458).field("Intervalle de versement", 130, "paydayInterval", 0, 86400, "duration")
local bindings = section(commands, "COMMANDES", 0)
bindings.field("Ouvrir le menu", 210, "commandOpen")
bindings.field("Promouvoir", 210, "commandPromote")
bindings.field("Rétrograder", 210, "commandDemote")
E.Actions(commands, 572, cancel, function()
if not E.Send("ParadoxMRP:RanksSaveConfig", cfg) then warn("Configuration trop volumineuse.") end
end)
end

local function save(draft)
if not Ranks.IsValidGroupID(draft.id) then return warn("Identifiant de groupe invalide.") end
if draft.id ~= draft.oldID and Ranks.Groups[draft.id] then return warn("Ce groupe existe déjà.") end
if not Ranks.ValidatePromotionRules(draft) then return warn("Vérifiez les seuils de service et les règles de promotion.") end
if not E.Send("ParadoxMRP:RanksSaveGroup", draft) then warn("Groupe trop volumineux.") end
end

local function loadGroup(state, id, rank, unit)
local source = Ranks.Groups[id]
if not source then
id = E.GroupChoices()[1].value
source = Ranks.Groups[id]
end
local faction = ParadoxMRP.Factions[source.faction]
state.draft = table.Copy(source)
state.draft.oldID = id
state.index = math.Clamp(rank or 1, 1, #source.ranks)
state.query, state.page, state.advanced = "", math.ceil(state.index / 9), false
state.unit = unit or (id == "fr_gendarmerie" and id) or (faction and faction.initialRegiment)
end

local tabs = {"GRADES", "GROUPES", "HORS LIGNE", "RÉGLAGES"}
function CL.BuildAdmin(parent, u)
local root = CL.overlay
local state = root.mrbsAdmin
if not state then
local ply = LocalPlayer()
local rank, id = Ranks.GetPlayerRank(ply)
local char = ply:GetChar()
state = {tab = 1}
loadGroup(state, id or "france", rank and rank.id, char and char:GetRegimentID())
root.mrbsAdmin = state
elseif state.definitions ~= Ranks.Groups then
local draft = state.draft
loadGroup(state, Ranks.Groups[draft.id] and draft.id or draft.oldID, state.index, state.unit)
state.cfg = nil
end
state.definitions = Ranks.Groups
local function refresh()
if not IsValid(parent) then return end
parent:Clear()
E.Line(parent, 0, 69, 1776)
for i, title in ipairs(tabs) do
V.Tab(parent, title, (i - 1) * 192, 0, 184, 70, state.tab == i, function()
state.tab = i
refresh()
end)
end
if state.tab == 3 then return offline(parent, u) end
if state.tab == 4 then
state.cfg = state.cfg or table.Copy(Ranks.Config)
return settings(parent, state.cfg, function()
state.cfg = nil
refresh()
end, u)
end
local draft = state.draft
local choices = E.GroupChoices()
if draft.oldID == "" then choices[#choices + 1] = {label = draft.name, value = ""} end
V.Select(parent, 1446, 5, 330, 52, choices, draft.oldID, function(value)
if value == draft.oldID then return end
loadGroup(state, value)
refresh()
end)
local grades = state.tab == 1
local builder = grades and E.Grades or E.Groups
local detail = builder(parent, state, u, refresh)
E.Actions(detail, grades and 1240 or 1124, function()
loadGroup(state, draft.oldID, state.index)
refresh()
end, function() save(draft) end)
end
refresh()
end

