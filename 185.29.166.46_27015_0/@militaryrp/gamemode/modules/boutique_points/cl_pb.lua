-- oink.industries
-- lua source: @militaryrp/gamemode/modules/boutique_points/cl_pb.lua

local UI = Paradox.UI

local history = ParadoxMRP.UI.StaffHistory("PBAdmin", "paradoxmrp.pb_manage", "ledger")

local function formatPB(amount)
local n = math.floor(tonumber(amount) or 0)
local s = tostring(math.abs(n))
local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
return (n < 0 and "−" or "") .. out .. " PB"
end

local columns = {
{"DATE", 16, 176, 0, "meta", "muted"}, {"CATÉGORIE", 208, 166},
{"MOTIF", 390, 240}, {"VARIATION", 780, 134, 2, "meta"}, {"SOLDE APRÈS", 944, 150, 2, "meta"},
}
local categories = {
character_slot = "Emplacement", staff_command = "Administration", adjustment = "Ajustement",
}

net.Receive("ParadoxMRP:PBSync", function(bits)
local data = ParadoxMRP.UI.ReadRecords(bits)
if not data or not istable(data.ledger) or not isnumber(data.balance) or #data.ledger > 40 then return end
local rows = {}
for _, item in ipairs(data.ledger) do
if not istable(item) or not isnumber(item.createdAt) or not isnumber(item.delta) or not isnumber(item.balanceAfter)
or not isstring(item.category) or not isstring(item.reason) then return end
rows[#rows + 1] = {
os.date("%d/%m/%y %H:%M", item.createdAt), categories[item.category] or item.category,
item.reason ~= "" and item.reason or "—", (item.delta > 0 and "+" or "") .. formatPB(item.delta),
formatPB(item.balanceAfter), tint = {[4] = item.delta > 0 and "success" or "text"},
}
end
ParadoxMRP.UI.ShowRecords("POINTS BOUTIQUE", formatPB(data.balance),
data.partial and "SOLDE · HISTORIQUE PARTIEL" or "SOLDE DISPONIBLE",
data.partial and "Aucun mouvement en mémoire. Historique complet indisponible." or "Aucun mouvement sur ce compte.",
columns, rows)
end)



local PB = ParadoxMRP.BoutiquePoints
function PB.OpenBoutique()
ParadoxMRP.UI.ShowRecords("BOUTIQUE", "FERMÉE TEMPORAIREMENT", "EN COURS DE DÉVELOPPEMENT",
PB.MessageFermee or "Boutique en cours de développement, fermée temporairement.", {}, {})
end

net.Receive("ParadoxMRP:PBBoutique", function()
PB.OpenBoutique()
end)

concommand.Add("paradoxmrp_boutique", function()
PB.OpenBoutique()
end)

concommand.Add("paradoxmrp_pb", function()
net.Start("ParadoxMRP:PBRequest")
net.SendToServer()
end)

if Paragon and Paragon.RegisterPage then
local function buildPBAdminPage(parent, state)
local Controls = Paragon.Controls
local S = UI.Scale
local G = Controls.Palette

if not history.visible() then return end
local view = history.open(parent, state)
local function updateSubtitle()
if state and state.setSubtitle then
state.setSubtitle(view.partial and "Historique partiel · mouvements récents en mémoire" or "Soldes et opérations")
end
end
updateSubtitle()

local pane = Controls.AdminColumns(parent, 296, 0.30)
local leftHdr = Controls.Heading(pane.List, "Joueurs", "title", 26)
leftHdr:DockMargin(S(4), 0, 0, S(10))

local opMode = "credit"
local searchText = ""


local exportBar = vgui.Create("DPanel", pane.List)
exportBar:SetPaintBackground(false)
exportBar:Dock(BOTTOM)
exportBar:SetTall(S(34))
exportBar:DockMargin(0, S(6), 0, 0)

local csvBtn = Controls.AdminButton(exportBar, "Export CSV")
csvBtn:Dock(LEFT)
csvBtn:SetTall(S(34))
csvBtn.DoClick = function()
if not view.live() then return end
net.Start("ParadoxMRP:PBAdminAction")
net.WriteString("export_csv")
net.SendToServer()
end

local jsonlBtn = Controls.AdminButton(exportBar, "Export JSONL")
jsonlBtn:Dock(FILL)
jsonlBtn:DockMargin(S(8), 0, 0, 0)
jsonlBtn:SetTall(S(34))
jsonlBtn.DoClick = function()
if not view.live() then return end
net.Start("ParadoxMRP:PBAdminAction")
net.WriteString("export_jsonl")
net.SendToServer()
end
exportBar.PerformLayout = function(_, w) csvBtn:SetWide(math.floor((w - S(8)) / 2)) end

local offlineBox = vgui.Create("DPanel", pane.List)
offlineBox:SetPaintBackground(false)
offlineBox:Dock(BOTTOM)
offlineBox:SetTall(S(36))
offlineBox:DockMargin(0, S(8), 0, 0)

local offlineBtn = Controls.AdminButton(offlineBox, "Ouvrir")
offlineBtn:Dock(RIGHT)
offlineBtn:SetWide(S(72))
offlineBtn:DockMargin(S(6), 0, 0, 0)
local offlineEntry = Controls.Entry(offlineBox, "SteamID64 hors-ligne")
offlineEntry:GetParent():Dock(FILL)
offlineEntry:GetParent():DockMargin(0, 0, 0, 0)

local rosterScroll = Controls.Scroll(pane.List)
rosterScroll.paradoxCanvasPadding = 0

local detailScroll = Controls.Scroll(pane.Details)
detailScroll.paradoxCanvasPadding = 0

local renderRoster, renderDetails

renderDetails = function()
if not IsValid(detailScroll) then return end
detailScroll:Clear()
local body = detailScroll:GetCanvas()

if view.target == "" then
history.empty(body, "Sélectionnez un joueur",
"Choisissez un joueur ou saisissez son SteamID64.")
return
end

local _, bySID = view.players()
local info, detail = bySID[view.target], view.detail
if not info or not detail then
history.empty(body, "Chargement du compte…", view.target)
return
end
if detail.failed or detail.missing or (not detail.partial and not isnumber(detail.balance)) then
history.empty(body, detail.missing and "Compte introuvable" or "Solde indisponible", view.target)
return
end


local hdr = vgui.Create("DPanel", body)
hdr:SetPaintBackground(false)
hdr:Dock(TOP)
hdr:SetTall(S(50))
hdr:DockMargin(0, 0, 0, S(16))

if IsValid(info.ply) then
local av = vgui.Create("AvatarImage", hdr)
av:Dock(LEFT)
av:SetWide(S(44))
av:DockMargin(0, S(3), S(12), S(3))
av:SetPlayer(info.ply, 64)
av:SetMouseInputEnabled(false)
else
local av = vgui.Create("DPanel", hdr)
av:Dock(LEFT)
av:SetWide(S(44))
av:DockMargin(0, S(3), S(12), S(3))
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
copyBtn:DockMargin(S(8), S(8), 0, S(8))

local capBox = vgui.Create("DPanel", hdr)
capBox:SetPaintBackground(false); capBox:Dock(FILL)
Controls.Heading(capBox, info.name, "title", 26)
local sidLbl = Controls.Label(capBox, view.target, "meta12")
sidLbl:SetTextColor(G.muted); sidLbl:SetWrap(false); sidLbl:SetTall(S(18)); sidLbl:Dock(TOP)


local balCap = Controls.Label(body, "Solde actuel", "meta12")
balCap:SetTextColor(G.muted); balCap:SetWrap(false); balCap:SetTall(S(18)); balCap:Dock(TOP)

local balVal = Controls.Label(body, detail.partial and "Indisponible" or formatPB(detail.balance), "heading")
balVal:SetTextColor(G.text); balVal:SetWrap(false); balVal:SetTall(S(42)); balVal:Dock(TOP)
balVal:DockMargin(0, S(2), 0, S(16))

if info.online and not detail.partial then

local segWrap = vgui.Create("DPanel", body)
segWrap:SetPaintBackground(false); segWrap:Dock(TOP); segWrap:SetTall(S(38)); segWrap:DockMargin(0, 0, 0, S(16))
local seg = Controls.Segmented(segWrap, {
{ value = "credit", label = "Créditer" },
{ value = "debit",  label = "Débiter" },
}, opMode, function(mode) opMode = mode end)
seg:Dock(LEFT)
seg:SetWide(S(276))


local formRow = vgui.Create("DPanel", body)
formRow:SetPaintBackground(false); formRow:Dock(TOP); formRow:SetTall(S(64)); formRow:DockMargin(0, 0, 0, S(10))

local amtCol = vgui.Create("DPanel", formRow); amtCol:SetPaintBackground(false); amtCol:Dock(LEFT)
local amtCap = Controls.Label(amtCol, "Montant (PB)", "meta12")
amtCap:SetTextColor(G.muted); amtCap:SetWrap(false); amtCap:SetTall(S(18)); amtCap:Dock(TOP); amtCap:DockMargin(0, 0, 0, S(4))
local amtEntry = Controls.Entry(amtCol, "ex: 150")
amtEntry:SetNumeric(true)

local reasonCol = vgui.Create("DPanel", formRow); reasonCol:SetPaintBackground(false); reasonCol:Dock(FILL); reasonCol:DockMargin(S(14), 0, 0, 0)
local rCap = Controls.Label(reasonCol, "Motif d'audit", "meta12")
rCap:SetTextColor(G.muted); rCap:SetWrap(false); rCap:SetTall(S(18)); rCap:Dock(TOP); rCap:DockMargin(0, 0, 0, S(4))
local reasonEntry = Controls.Entry(reasonCol, "ex: Correction d'achat, récompense événement")

formRow.PerformLayout = function(_, w) amtCol:SetWide(math.min(S(184), math.floor(w * 0.32))) end

local btnRow = vgui.Create("DPanel", body)
btnRow:SetPaintBackground(false); btnRow:Dock(TOP); btnRow:SetTall(S(38)); btnRow:DockMargin(0, 0, 0, S(18))

local confirmBtn = Controls.AdminButton(btnRow, "Confirmer l'opération")
confirmBtn.paradoxVariant = "primary"
confirmBtn:Dock(RIGHT)
confirmBtn:SetWide(S(196))
confirmBtn.DoClick = function()
if not view.live() or view.detail ~= detail or not IsValid(info.ply)
or info.ply:SteamID64() ~= view.target then return end
local text = string.Trim(amtEntry:GetValue() or "")
local rawAmt = text:match("^%d+$") and tonumber(text)
local reason = string.Trim(reasonEntry:GetValue() or "")
if view.target == "" or not rawAmt or rawAmt < 1 or rawAmt > 100000000 then
return history.reject("Indiquez un montant entier entre 1 et 100 000 000 PB.")
end
if #reason > 200 then
return history.reject("Le motif dépasse 200 octets.")
end
local delta = (opMode == "debit") and -rawAmt or rawAmt
net.Start("ParadoxMRP:PBAdminAction")
net.WriteString("adjust")
net.WriteString(view.target)
net.WriteInt(delta, 32)
net.WriteString(reason ~= "" and reason or (opMode == "debit" and "Débit staff" or "Crédit staff"))
net.SendToServer()
amtEntry:SetValue("")
reasonEntry:SetValue("")
end
end

Controls.Divider(body):DockMargin(0, 0, 0, S(16))


local title = detail.partial and "Historique partiel · mémoire" or detail.truncated and "60 derniers mouvements" or "Historique"
local histHdr = Controls.Heading(body, title, "title", 26)
histHdr:DockMargin(0, 0, 0, S(10))

local ops = detail.ledger
if #ops == 0 then
local empty = Controls.Label(body, detail.partial and "Aucun mouvement en mémoire." or "Aucune transaction enregistrée pour ce joueur.", "meta12")
empty:SetTextColor(G.muted); empty:Dock(TOP); empty:SetTall(S(28))
return
end

for idx, r in ipairs(ops) do
local delta = tonumber(r.delta) or 0
local pos = delta >= 0
local deltaStr = (pos and "+" or "−") .. formatPB(math.abs(delta))
local deltaCol = pos and G.tones.success.fg or G.tones.danger.fg
local whenStr = r.createdAt and os.date("%d/%m · %H:%M", r.createdAt) or "—"
local descStr = (r.reason and r.reason ~= "") and r.reason or (r.category or "Opération")

local rowPanel = vgui.Create("DPanel", body)
rowPanel:Dock(TOP)
rowPanel:SetTall(S(44))
rowPanel.Paint = function(_, w, h)
if idx < #ops then
surface.SetDrawColor(G.divider)
surface.DrawRect(0, h - 1, w, 1)
end
draw.SimpleText(whenStr, UI.GetFont("meta12"), 0, h / 2, G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(descStr, UI.GetFont("body14"), S(112), h / 2, G.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(deltaStr, UI.GetFont("label14"), w, h / 2, deltaCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end
end

renderRoster = function()
if not IsValid(rosterScroll) then return end
local canvas = rosterScroll:GetCanvas()
canvas:Clear()

local players = view.players()
local visible = {}
for _, item in ipairs(players) do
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

local balance = self.m_bSelected and view.detail and view.detail.balance
local badgeStr = isnumber(balance) and formatPB(balance) or item.rank
local pw, ph = S(82), S(22)
local px, py = w - pw - S(10), math.floor((h - ph) / 2)
UI.Renderer.Rect(px, py, pw, ph, S(6), G.pillBg or G.panel)
draw.SimpleText(badgeStr, UI.GetFont("metaStrong12"), px + pw / 2, py + ph / 2,
G.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

btn.DoClick = function()
view.select(item.sid)
view.name = item.name
renderRoster()
renderDetails()
end
end
end

offlineBtn.DoClick = function()
local sid = string.Trim(offlineEntry:GetValue() or "")
if not Paragon.IsValidSteamID64(sid) then
return history.reject("Entrez un SteamID64 valide (17 chiffres).")
end
view.select(sid)
view.name = sid
offlineEntry:SetValue("")
renderRoster()
renderDetails()
end

if state and state.setTopSearch then
state.setTopSearch("Nom ou SteamID64", function(val)
searchText = string.lower(string.Trim(val or ""))
renderRoster()
end, "")
end

view.render = function(rosterOnly)
updateSubtitle()
renderRoster()
if not rosterOnly then renderDetails() end
end
view.refresh()
end

Paragon.RegisterPage("boutique_points", {
label = "Points Boutique",
subtitle = "Soldes et opérations",
icon = "paragon_points",
section = "gamemode",
order = 20,
visible = history.visible,
build = buildPBAdminPage,
})
end

