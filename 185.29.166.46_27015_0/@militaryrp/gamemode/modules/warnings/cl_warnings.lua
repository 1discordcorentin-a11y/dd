-- oink.industries
-- lua source: @militaryrp/gamemode/modules/warnings/cl_warnings.lua

local UI = Paradox.UI
local Warnings = ParadoxMRP.Warnings

local history = ParadoxMRP.UI.StaffHistory("Warnings", "paradoxmrp.warnings_manage", "warnings")

local columns = {
{"N°", 16, 76, 0, "meta", "muted"}, {"DATE", 108, 174, 0, "meta", "muted"},
{"AUTEUR", 298, 166}, {"MOTIF", 480, 340}, {"STATUT", 944, 108, 2, "section"},
}

net.Receive("ParadoxMRP:WarningsSelf", function(bits)
local data = ParadoxMRP.UI.ReadRecords(bits)
if not data or not istable(data.warnings) or #data.warnings > 40 then return end
local rows, count = {}, 0
for _, item in ipairs(data.warnings) do
if not istable(item) or not isnumber(item.id) or not isnumber(item.createdAt) or not isbool(item.active)
or not isstring(item.actorName) or not isstring(item.reason) then return end
if item.active then count = count + 1 end
rows[#rows + 1] = {
tostring(item.id), os.date("%d/%m/%y %H:%M", item.createdAt), item.actorName, item.reason,
item.active and "ACTIF" or "INACTIF", tint = {[5] = item.active and "gold" or "muted"},
}
end
ParadoxMRP.UI.ShowRecords("AVERTISSEMENTS", tostring(count) .. " / " .. #rows, "ACTIFS DANS LA LISTE",
"Aucun avertissement sur ce compte.", columns, rows)
end)

local function makeWarningCard(body, w, isPicked, Controls, G, S, onPick)
local card = vgui.Create("DButton", body)
card:SetText("")
card:Dock(TOP)
card:DockMargin(0, 0, 0, S(8))
card:DockPadding(S(14), S(10), S(14), S(10))
card.Paint = function(self, cw, ch)
local st = UI.State(self)
if isPicked then
UI.Renderer.Rect(0, 0, cw, ch, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, cw, ch, S(8), G.selectedBorder)
return
end
if st == "hover" then
UI.Renderer.Rect(0, 0, cw, ch, S(8), G.hoverBg)
UI.Renderer.Outline(0, 0, cw, ch, S(8), G.border)
return
end
UI.Renderer.Rect(0, 0, cw, ch, S(8), G.panelSubtle)
UI.Renderer.Outline(0, 0, cw, ch, S(8), G.divider)
end
card.DoClick = function()
if w.active then onPick(w.id) end
end

local top = vgui.Create("DPanel", card)
top:SetPaintBackground(false); top:SetMouseInputEnabled(false)
top:Dock(TOP); top:SetTall(S(24))

local badge = Controls.Badge(top, w.active and "Actif" or "Retiré", w.active and "warning" or "neutral")
badge:SetMouseInputEnabled(false)
badge:Dock(RIGHT)

local numLbl = Controls.Label(top, string.format("Avertissement n°%s", tostring(w.id or "?")), "label14")
numLbl:SetMouseInputEnabled(false); numLbl:SetWrap(false); numLbl:Dock(FILL)

local reasonLbl = Controls.Label(card, w.reason or "—", "body14")
reasonLbl:SetMouseInputEnabled(false)
reasonLbl:SetTextColor(G.text)
reasonLbl:SetWrap(true)
reasonLbl:SetAutoStretchVertical(true)
reasonLbl:Dock(TOP)
reasonLbl:DockMargin(0, S(6), 0, S(4))

local metaStr = string.format("%s · %s",
(w.actorName and w.actorName ~= "") and w.actorName or "Staff",
w.createdAt and os.date("%d/%m/%Y · %H:%M", w.createdAt) or "—")
local metaLbl = Controls.Label(card, metaStr, "meta12")
metaLbl:SetMouseInputEnabled(false); metaLbl:SetTextColor(G.muted)
metaLbl:SetWrap(false); metaLbl:SetTall(S(18)); metaLbl:Dock(TOP)

card.PerformLayout = function(self)
reasonLbl:SizeToContentsY()
self:SetTall(S(68) + reasonLbl:GetTall())
end
card:SetTall(S(88))
end

local function formatBanDuration(seconds)
if not isnumber(seconds) or seconds <= 0 then return "" end

local days = math.floor(seconds / 86400)
local hours = math.floor((seconds % 86400) / 3600)
local mins = math.floor((seconds % 3600) / 60)

if days >= 1 then
if hours > 0 then return string.format("%dj %dh", days, hours) end

return string.format("%dj", days)
end

if hours >= 1 then
if mins > 0 then return string.format("%dh %d min", hours, mins) end

return string.format("%dh", hours)
end

return string.format("%d min", math.max(1, mins))
end

local function makeBanCard(body, b, Controls, G, S)
local card = vgui.Create("DPanel", body)
card:Dock(TOP)
card:DockMargin(0, 0, 0, S(8))
card:DockPadding(S(14), S(10), S(14), S(10))
card.Paint = function(_, cw, ch)
UI.Renderer.Rect(0, 0, cw, ch, S(8), G.panelSubtle)
UI.Renderer.Outline(0, 0, cw, ch, S(8), G.divider)
end

local top = vgui.Create("DPanel", card)
top:SetPaintBackground(false)
top:Dock(TOP)
top:SetTall(S(24))

local badgeLabel = b.active and "Ban actif" or (b.lifted and "Levé" or "Expiré")
local badgeTone = b.active and "danger" or "neutral"
local badge = Controls.Badge(top, badgeLabel, badgeTone)
badge:Dock(RIGHT)

local durText = formatBanDuration(b.duration)
local title = b.permanent and "Ban permanent"
or (durText ~= "" and ("Ban temporaire (" .. durText .. ")") or "Ban temporaire")
local titleLbl = Controls.Label(top, title, "label14")
titleLbl:SetWrap(false)
titleLbl:Dock(FILL)

local reason = (isstring(b.reason) and b.reason ~= "") and b.reason or "Aucun motif précisé."
local reasonLbl = Controls.Label(card, reason, "body14")
reasonLbl:SetTextColor(G.text)
reasonLbl:SetWrap(true)
reasonLbl:SetAutoStretchVertical(true)
reasonLbl:Dock(TOP)
reasonLbl:DockMargin(0, S(6), 0, S(4))

local admin = (isstring(b.admin) and b.admin ~= "") and b.admin or "Console"
local createdStr = (isnumber(b.createdAt) and b.createdAt > 0)
and os.date("%d/%m/%Y · %H:%M", b.createdAt) or "—"
local metaStr = string.format("%s · %s", admin, createdStr)

if b.lifted then
local lifter = (isstring(b.liftedBy) and b.liftedBy ~= "") and b.liftedBy or "Staff"
local endedStr = (isnumber(b.endedAt) and b.endedAt > 0)
and os.date("%d/%m/%Y · %H:%M", b.endedAt) or "—"
metaStr = metaStr .. " · Levé par " .. lifter .. " le " .. endedStr
elseif not b.permanent and isnumber(b.unbanDate) and b.unbanDate > 0 then
local label = b.active and " · Expire le " or " · Expiré le "
metaStr = metaStr .. label .. os.date("%d/%m/%Y · %H:%M", b.unbanDate)
end

local metaLbl = Controls.Label(card, metaStr, "meta12")
metaLbl:SetTextColor(G.muted)
metaLbl:SetWrap(true)
metaLbl:SetAutoStretchVertical(true)
metaLbl:Dock(TOP)

card.PerformLayout = function(self)
reasonLbl:SizeToContentsY()
metaLbl:SizeToContentsY()
self:SetTall(S(54) + reasonLbl:GetTall() + metaLbl:GetTall())
end
card:SetTall(S(88))
end

local steam2Pattern = "^STEAM_[01]:([01]:%d+)$"

local function offlineAccount(input)
if Paragon.IsValidSteamID64(input) then return input end
if #input > 20 then return end
local account = input:match(steam2Pattern)
if not account or account:match(":0%d") or tonumber(account:sub(3)) > 2147483647 then return end



local canonical, sid = Paragon.NormalizeSteamID(input)
if canonical and canonical:match(steam2Pattern) == account and Paragon.IsValidSteamID64(sid) then return sid end
end

if Paragon and Paragon.RegisterPage then
local function buildWarningsPage(parent, state)
local Controls = Paragon.Controls
local S = UI.Scale
local G = Controls.Palette

if not history.visible() then return end
local view = history.open(parent, state)
if state and state.setSubtitle then
state.setSubtitle("Actifs et historique")
end

local pane = Controls.AdminColumns(parent, 296, 0.30)
local leftHdr = Controls.Heading(pane.List, "Joueurs", "title", 26)
leftHdr:DockMargin(S(4), 0, 0, S(10))

local filterTab = "active"
local selectedWarnID = nil
local removeConfirmUntil = 0
local searchText = ""


local offlineBox = vgui.Create("DPanel", pane.List)
offlineBox:SetPaintBackground(false)
offlineBox:Dock(BOTTOM)
offlineBox:SetTall(S(38))
offlineBox:DockMargin(0, S(8), 0, 0)

local offlineBtn = Controls.AdminButton(offlineBox, "Cibler")
offlineBtn:Dock(RIGHT)
offlineBtn:SetWide(S(74))
offlineBtn:DockMargin(S(6), 0, 0, 0)
local offlineEntry = Controls.Entry(offlineBox, "SteamID ou SteamID64")
offlineEntry:GetParent():Dock(FILL)
offlineEntry:GetParent():DockMargin(0, 0, 0, 0)

local rosterScroll = Controls.Scroll(pane.List)
rosterScroll.paradoxCanvasPadding = 0

local detailScroll = Controls.Scroll(pane.Details)
detailScroll.paradoxCanvasPadding = 0

local function actions(detail)
local actor = LocalPlayer()
local function granted(id)
return state.grants[id] and (actor:IsSuperAdmin() or CAMI.PlayerHasAccess(actor, "paragon:" .. id) == true)
end
return detail.canAdd and granted("warn"),
detail.canRemove and granted("unwarn") and ParadoxMRP.Access.HasPrivilege(actor, "paradoxmrp.warnings_admin")
end

local renderDetails, renderRoster

renderDetails = function()
if not IsValid(detailScroll) then return end
detailScroll:Clear()
removeConfirmUntil = 0
view.checkActions = nil
local body = detailScroll:GetCanvas()

if view.target == "" then
history.empty(body, "Sélectionnez un joueur",
"Choisissez un joueur ou saisissez son SteamID ou SteamID64.")
return
end

local _, bySID = view.players()
local info, detail = bySID[view.target], view.detail
if not info or not detail then
history.empty(body, "Chargement des avertissements…", view.target)
return
end
if detail.failed or not isnumber(detail.total) or not isnumber(detail.active) then
history.empty(body, "Historique indisponible", view.target)
return
end
local allForPlayer, activeForPlayer = detail.warnings, {}
for _, warning in ipairs(allForPlayer) do
if warning.active then activeForPlayer[#activeForPlayer + 1] = warning end
end


local activeSelected = nil
for _, w in ipairs(activeForPlayer) do
if w.id == selectedWarnID then activeSelected = w break end
end
if not activeSelected then
activeSelected = activeForPlayer[1]
selectedWarnID = activeSelected and activeSelected.id or nil
end


local hdr = vgui.Create("DPanel", body)
hdr:SetPaintBackground(false)
hdr:Dock(TOP)
hdr:SetTall(S(54))
hdr:DockMargin(0, 0, 0, S(14))

if IsValid(info.ply) then
local av = vgui.Create("AvatarImage", hdr)
av:Dock(LEFT)
av:SetWide(S(46))
av:DockMargin(0, S(4), S(12), S(4))
av:SetPlayer(info.ply, 64)
av:SetMouseInputEnabled(false)
else
local av = vgui.Create("DPanel", hdr)
av:Dock(LEFT)
av:SetWide(S(46))
av:DockMargin(0, S(4), S(12), S(4))
av.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.panelSubtle)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)
draw.SimpleText(string.upper(string.sub(info.name, 1, 2)), UI.GetFont("metaStrong12"),
w / 2, h / 2, G.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

local copyBtn = Controls.IconButton(hdr, "Copier SteamID64", "copy", function()
SetClipboardText(view.target)
if Paragon.Notify then Paragon.Notify(true, "SteamID64 copié.") end
end)
copyBtn:Dock(RIGHT)
copyBtn:SetWide(S(34))
copyBtn:DockMargin(S(8), S(10), 0, S(10))

local bansForPlayer = istable(detail.bans) and detail.bans or {}
local banTotal = isnumber(detail.banTotal) and detail.banTotal or #bansForPlayer
local capBox = vgui.Create("DPanel", hdr)
capBox:SetPaintBackground(false)
capBox:Dock(FILL)
Controls.Heading(capBox, info.name, "title", 26)
local subText = string.format("%d avertissement%s actif%s · %d ban%s · %s",
detail.active, detail.active > 1 and "s" or "", detail.active > 1 and "s" or "",
banTotal, banTotal > 1 and "s" or "", view.target)
local subLbl = Controls.Label(capBox, subText, "meta12")
subLbl:SetTextColor(G.muted); subLbl:SetWrap(false); subLbl:SetTall(S(18)); subLbl:Dock(TOP)


local seg = Controls.Segmented(body, {
{ value = "active",  label = string.format("Actifs (%d)", detail.active) },
{ value = "history", label = string.format("Historique (%d)", detail.total) },
{ value = "bans",    label = string.format("Bans (%d)", banTotal) },
}, filterTab, function(tab)
filterTab = tab
renderDetails()
end)
seg:Dock(TOP)
seg:DockMargin(0, 0, 0, S(14))


if filterTab == "bans" then
if banTotal > #bansForPlayer then
local hint = Controls.Label(body,
"Liste partielle : affichage des " .. #bansForPlayer
.. " derniers bans sur " .. banTotal .. ".",
"meta12")
hint:SetTextColor(G.muted)
hint:Dock(TOP)
hint:SetTall(S(24))
end

if #bansForPlayer == 0 then
local emptyCard = Controls.Surface(body, 8, G.panelSubtle)
emptyCard:Dock(TOP)
emptyCard:SetTall(S(50))
emptyCard:DockMargin(0, 0, 0, S(14))
emptyCard:DockPadding(S(14), S(12), S(14), S(12))
local eLbl = Controls.Label(emptyCard, "Aucun ban enregistré pour ce joueur.", "body14")
eLbl:SetTextColor(G.muted)
eLbl:Dock(FILL)
else
for _, b in ipairs(bansForPlayer) do
makeBanCard(body, b, Controls, G, S)
end
end

return
end

local shown = (filterTab == "active") and activeForPlayer or allForPlayer
if #shown < (filterTab == "active" and detail.active or detail.total) then
local hint = Controls.Label(body, "Liste partielle · priorité aux actifs", "meta12")
hint:SetTextColor(G.muted)
hint:Dock(TOP)
hint:SetTall(S(24))
end
if #shown == 0 then
local emptyCard = Controls.Surface(body, 8, G.panelSubtle)
emptyCard:Dock(TOP)
emptyCard:SetTall(S(50))
emptyCard:DockMargin(0, 0, 0, S(14))
emptyCard:DockPadding(S(14), S(12), S(14), S(12))
local eLbl = Controls.Label(emptyCard,
filterTab == "active" and "Aucun avertissement actif pour ce joueur." or "Aucun avertissement enregistré.",
"body14")
eLbl:SetTextColor(G.muted)
eLbl:Dock(FILL)
else
for _, w in ipairs(shown) do
makeWarningCard(body, w, w.active and w.id == selectedWarnID, Controls, G, S, function(id)
selectedWarnID = id
renderDetails()
end)
end
end

Controls.Divider(body):DockMargin(0, S(8), 0, S(14))

local mayAdd, mayRemove = actions(detail)
view.checkActions = function()
local add, remove = actions(detail)
if view.detail == detail and (mayAdd ~= add or mayRemove ~= remove) then renderDetails() end
end
if not mayAdd and not (mayRemove and activeSelected) then return end
local actionsBar = vgui.Create("DPanel", body)
actionsBar:SetPaintBackground(false)
actionsBar:Dock(TOP)
actionsBar:SetZPos(1000)
actionsBar:SetTall(S(40))
actionsBar:DockMargin(0, S(6), 0, S(8))

if mayAdd then

local addHdr = Controls.Label(body, "Ajouter un avertissement", "label14")
addHdr:SetWrap(false); addHdr:SetTall(S(22)); addHdr:Dock(TOP); addHdr:DockMargin(0, 0, 0, S(8))

local presetCombo = Controls.ComboBox(body)
presetCombo:Dock(TOP)
presetCombo:SetTall(S(36))
presetCombo:DockMargin(0, 0, 0, S(8))
presetCombo:SetValue("Motif rapide (optionnel)…")
for _, p in ipairs((Warnings and Warnings.Config and Warnings.Config.presets) or {}) do
presetCombo:AddChoice(p, p)
end

local reasonEntry = Controls.Entry(body, "Motif détaillé de l'avertissement…")
reasonEntry:GetParent():SetTall(S(64))
reasonEntry:SetMultiline(true)
presetCombo.OnSelect = function(_, _, value)
reasonEntry:SetValue(value or "")
end

local addBtn = Controls.AdminButton(actionsBar, "Ajouter un avertissement")
addBtn.paradoxVariant = "primary"
addBtn:Dock(RIGHT)
addBtn:SetWide(S(214))
addBtn.DoClick = function()
if not view.live() or view.detail ~= detail or not actions(detail) then return end
local reason = string.Trim(reasonEntry:GetValue() or "")
if view.target == "" or reason == "" then
return history.reject("Saisissez un motif d'avertissement.")
end
net.Start("ParadoxMRP:WarningsAction")
net.WriteString("add")
net.WriteString(view.target)
net.WriteString(reason)
net.SendToServer()
reasonEntry:SetValue("")
end
end

if activeSelected and mayRemove then
local remBtn = Controls.AdminButton(actionsBar, "Retirer l'avertissement actif")
remBtn.paradoxVariant = "danger"
remBtn:Dock(LEFT)
remBtn:SetWide(S(224))
remBtn.Think = function()
if removeConfirmUntil > 0 and RealTime() >= removeConfirmUntil then
removeConfirmUntil = 0
remBtn:SetText("Retirer l'avertissement actif")
end
end
remBtn.DoClick = function()
if not view.live() or view.detail ~= detail or not select(2, actions(detail)) then return end
if RealTime() < removeConfirmUntil then
removeConfirmUntil = 0
remBtn:SetText("Retirer l'avertissement actif")
net.Start("ParadoxMRP:WarningsAction")
net.WriteString("remove")
net.WriteUInt(tonumber(activeSelected.id) or 0, 32)
net.SendToServer()
return
end
removeConfirmUntil = RealTime() + 4
remBtn:SetText("Confirmer le retrait ?")
end
end
end

renderRoster = function()
if not IsValid(rosterScroll) then return end
local canvas = rosterScroll:GetCanvas()
canvas:Clear()

local roster = view.players()
local visible = {}
for _, item in ipairs(roster) do
if searchText == ""
or string.find(string.lower(item.name), searchText, 1, true)
or string.find(string.lower(item.sid), searchText, 1, true) then
visible[#visible + 1] = item
end
end

if view.target == "" and visible[1] then
view.select(visible[1].sid)
view.name = visible[1].name
end

if #visible == 0 then
Controls.EmptyList(rosterScroll, "Aucun joueur correspondant.")
return
end

for _, item in ipairs(visible) do
local btn = vgui.Create("DButton", canvas)
btn:Dock(TOP)
btn:SetTall(S(54))
btn:DockMargin(0, 0, 0, S(6))
btn:SetText("")
btn.m_bSelected = (view.target == item.sid)

if IsValid(item.ply) then
local av = vgui.Create("AvatarImage", btn)
av:SetSize(S(34), S(34))
av:SetPos(S(10), S(10))
av:SetPlayer(item.ply, 64)
av:SetMouseInputEnabled(false)
end

local active = btn.m_bSelected and view.detail and view.detail.active
local warnStyle = active and active > 0 and G.tones.warning or G.tones.neutral
local badgeText = active and (tostring(active) .. " actif" .. (active > 1 and "s" or "")) or item.rank

btn.Paint = function(self, w, h)
local st = UI.State(self)
if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.hoverBg)
end
if not IsValid(item.ply) then
UI.Renderer.Rect(S(10), S(10), S(34), S(34), S(6), G.panel)
draw.SimpleText(string.upper(string.sub(item.name, 1, 2)), UI.GetFont("metaStrong12"),
S(27), S(27), G.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
draw.SimpleText(item.name, UI.GetFont("body14"), S(54), S(18),
self.m_bSelected and G.text or G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(item.online and "En ligne" or "Hors-ligne", UI.GetFont("meta12"), S(54), S(36),
item.online and G.tones.success.fg or G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local pw, ph = S(78), S(22)
local px, py = w - pw - S(10), math.floor((h - ph) / 2)
UI.Renderer.Rect(px, py, pw, ph, S(6), warnStyle.bg)
draw.SimpleText(badgeText, UI.GetFont("metaStrong12"), px + pw / 2, py + ph / 2,
warnStyle.fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

btn.DoClick = function()
view.select(item.sid)
view.name = item.name
selectedWarnID = nil
renderRoster()
renderDetails()
end
end
end

offlineBtn.DoClick = function()
local sid = offlineAccount(string.Trim(offlineEntry:GetValue() or ""))
if not sid then return history.reject("Entrez un SteamID ou un SteamID64 valide.") end
view.select(sid)
view.name = sid
selectedWarnID = nil
offlineEntry:SetValue("")
renderRoster()
renderDetails()
end

if state and state.setTopSearch then
state.setTopSearch("Rechercher un joueur", function(val)
searchText = string.lower(string.Trim(val or ""))
renderRoster()
end, "")
end

view.render = function(rosterOnly)
renderRoster()
if not rosterOnly then renderDetails() end
end
view.refresh()
end

Paragon.RegisterPage("warnings", {
label = "Avertissements",
subtitle = "Actifs et historique",
icon = "warning",
section = "moderation",
order = 40,
visible = history.visible,
build = buildWarningsPage,
})
end

