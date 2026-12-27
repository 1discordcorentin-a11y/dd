-- oink.industries
-- lua source: @militaryrp/gamemode/modules/armory/cl_armory_admin.lua

if not Paragon or not Paragon.RegisterPage then return end

local UI = Paradox.UI

local adminCache = { revision = 1, weapons = {}, attachments = {} }
local activeRefresh

net.Receive("ParadoxMRP:ArmoryAdminSync", function()
local len = net.ReadUInt(16)
if len <= 0 or len > 60000 then return end
local raw = util.Decompress(net.ReadData(len))
local decoded = isstring(raw) and util.JSONToTable(raw) or nil
if not istable(decoded) then return end
adminCache = decoded
if activeRefresh then activeRefresh() end
end)

local SLOT_OPTIONS = {
weapon = {
{"primary", "Principale"}, {"secondary", "Secondaire"}, {"special", "Spéciale"},
{"utility", "Équipement"}, {"melee", "Mêlée · Équipement"},
},
attachment = {
{"optic", "Optique"}, {"barrel", "Canon"}, {"underbarrel", "Poignée"},
{"light", "Lampe"}, {"laser", "Laser"}, {"magazine", "Chargeur"}, {"other", "Autre"},
},
}

local function buildArmoryAdminPage(parent, state)
local Controls = Paragon.Controls
local S = UI.Scale
local G = Controls.Palette

local pane = Controls.AdminColumns(parent, 296, 0.30)
local activeTab = "weapon"
local selectedKind = "weapon"
local selectedID = ""
local filterText = ""

local function requestSync()
net.Start("ParadoxMRP:ArmoryAdminRequest")
net.SendToServer()
end
if state then state.pageRefresh = requestSync end


local seg = Controls.Segmented(pane.List, {
{ value = "weapon",     label = "Armes" },
{ value = "attachment", label = "Accessoires" },
}, activeTab, function(tab)
activeTab = tab
selectedKind = tab
selectedID = ""
if activeRefresh then activeRefresh() end
end)
seg:Dock(TOP)
seg:DockMargin(0, 0, 0, S(12))

local newBtn = Controls.AdminButton(pane.List, "+ Nouvelle règle")
newBtn:Dock(BOTTOM)
newBtn:SetTall(S(36))
newBtn:DockMargin(0, S(8), 0, 0)

local listScroll = Controls.Scroll(pane.List)
listScroll.paradoxCanvasPadding = 0

local detailScroll = Controls.Scroll(pane.Details)
detailScroll.paradoxCanvasPadding = 0

local renderEditor, renderList

renderEditor = function(useExample)
if not IsValid(detailScroll) then return end
detailScroll:Clear()
local body = detailScroll:GetCanvas()

if state and state.setSubtitle then
state.setSubtitle("Catalogue armes & accessoires · Révision #" .. tostring(adminCache.revision or 1))
end

local rule = nil
if useExample then
local weapon = selectedKind == "weapon"
rule = {
id = weapon and "tfa_exemple" or "option_exemple",
name = weapon and "Équipement de test" or "Option de test",
slot = weapon and "primary" or "other",
price = 1500,
minRank = 2,
paymentSource = "personal",
enabled = true,
}
else
rule = selectedKind == "weapon"
and (adminCache.weapons and adminCache.weapons[selectedID])
or (adminCache.attachments and adminCache.attachments[selectedID])
end


local titleText = useExample and "Exemple fictif"
or (rule and rule.name or (selectedKind == "weapon" and "Nouvelle arme" or "Nouvel accessoire"))
Controls.Heading(body, titleText, "title", 26)
local subText = rule and ("Identifiant : " .. (useExample and rule.id or selectedID))
or "Remplissez les champs ci-dessous pour ajouter une entrée au catalogue SQL de l'armurerie."
local sub = Controls.Label(body, subText, "meta12")
sub:SetTextColor(G.muted)
sub:SetWrap(false)
sub:SetTall(S(18))
sub:Dock(TOP)
sub:DockMargin(0, S(2), 0, S(12))


local guideCard = vgui.Create("DPanel", body)
guideCard:Dock(TOP)
guideCard:DockMargin(0, 0, 0, S(14))
guideCard:DockPadding(S(14), S(12), S(14), S(12))
guideCard.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.tones.info.bg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.tones.info.border)
end

local gTop = vgui.Create("DPanel", guideCard)
gTop:SetPaintBackground(false)
gTop:Dock(TOP)
gTop:SetTall(S(26))
gTop:DockMargin(0, 0, 0, S(6))

local loadExBtn = Controls.AdminButton(gTop, "Pré-remplir l'exemple")
loadExBtn:Dock(RIGHT)
loadExBtn:SetWide(S(152))
loadExBtn:SetTall(S(26))
loadExBtn.DoClick = function()
selectedID = ""
renderEditor(true)
end

local gTitle = Controls.Label(gTop, "Conditions d’accès", "metaStrong12")
gTitle:SetTextColor(G.tones.info.fg)
gTitle:SetWrap(false)
gTitle:Dock(FILL)

local gBody = Controls.Label(guideCard,
"Le grade minimum détermine le galon MRBS. L’échelon est celui du grade actuel.",
"meta12")
gBody:SetTextColor(G.text)
gBody:SetWrap(true)
gBody:SetAutoStretchVertical(true)
gBody:Dock(TOP)

guideCard.PerformLayout = function(self)
gBody:SizeToContentsY()
self:SetTall(S(56) + gBody:GetTall())
end
guideCard:SetTall(S(96))

Controls.Divider(body):DockMargin(0, 0, 0, S(14))


local function makeTwoCol(tall)
local r = vgui.Create("DPanel", body)
r:SetPaintBackground(false)
r:Dock(TOP)
r:SetTall(S(tall or 64))
r:DockMargin(0, 0, 0, S(10))
local l = vgui.Create("DPanel", r)
l:SetPaintBackground(false)
l:Dock(LEFT)
local rt = vgui.Create("DPanel", r)
rt:SetPaintBackground(false)
rt:Dock(FILL)
rt:DockMargin(S(14), 0, 0, 0)
r.PerformLayout = function(_, w) l:SetWide(math.floor((w - S(14)) / 2)) end
return l, rt
end

local function fieldCap(col, text)
local lbl = Controls.Label(col, text, "meta12")
lbl:SetTextColor(G.muted)
lbl:SetWrap(false)
lbl:SetTall(S(18))
lbl:Dock(TOP)
lbl:DockMargin(0, 0, 0, S(4))
return lbl
end

local function chooser(column, title, initial)
fieldCap(column, title)
local box = Controls.ComboBox(column)
box:Dock(TOP)
box.value = initial
box.OnSelect = function(_, _, _, value) box.value = value end
return box
end

local function numberField(column, title, value)
fieldCap(column, title)
local entry = Controls.Entry(column, tostring(value))
entry:SetNumeric(true)
entry:SetValue(tostring(value))
return entry
end

local function number(entry, low, high)
return math.Clamp(math.floor(tonumber(entry:GetValue()) or low), low, high)
end

local slots = SLOT_OPTIONS[selectedKind]
local slotCol, priceCol = makeTwoCol()
local slot = chooser(slotCol, "Emplacement", rule and rule.slot or slots[1][1])
for _, choice in ipairs(slots) do
slot:AddChoice(choice[2], choice[1], choice[1] == slot.value)
end
local priceEntry = numberField(priceCol, "Prix", rule and rule.price or 1000)

local idCol, nameCol = makeTwoCol()
fieldCap(idCol, selectedKind == "weapon" and "Classe SWEP" or "Identifiant TFA")
local idEntry = Controls.Entry(idCol, "Identifiant technique")
idEntry:SetValue(useExample and rule.id or selectedID)
idEntry:SetEnabled(selectedID == "" or useExample)
fieldCap(nameCol, "Nom affiché")
local nameEntry = Controls.Entry(nameCol, "Nom")
nameEntry:SetValue(rule and rule.name or "")

local description
if selectedKind == "weapon" then
fieldCap(body, "Description")
description = Controls.Entry(body, "Résumé affiché sur la fiche")
description:SetValue(rule and rule.description or "")
end

local rankCol, echelonCol = makeTwoCol()
local rank = numberField(rankCol, "Grade minimum · Galon MRBS", rule and rule.minRank or 1)
local echelon = numberField(echelonCol, "Échelon minimum", rule and rule.minEchelon or 0)
local levelCol, factionCol = makeTwoCol()
local level = numberField(levelCol, "Niveau minimum", rule and rule.minLevel or 1)
local allowed = rule and rule.allowedFactions
local factionID = allowed and table.Count(allowed) == 1 and next(allowed) or ""
local faction = chooser(factionCol, "Faction", factionID)
faction:AddChoice("Toutes", "", factionID == "")
for id, entry in SortedPairs(ParadoxMRP.Factions) do
faction:AddChoice(entry.country or id, id, id == factionID)
end

local trainingCol, jobCol = makeTwoCol()
local training = chooser(trainingCol, "Brevet", rule and rule.requiredTraining or "")
training:AddChoice("Aucun", "", training.value == "")
for id, certificate in SortedPairs(adminCache.certificates or {}) do
training:AddChoice(certificate.name, id, training.value == id)
end
local job = chooser(jobCol, "Spécialité", rule and rule.requiredJob or "")
job:AddChoice("Toutes", "", job.value == "")
for _, entry in SortedPairs(Paradox.Jobs) do
if entry.command then
local regiment = ParadoxMRP.JobRegiments[entry.regiment]
local unit = regiment and (regiment.short or regiment.name) or entry.faction
local label = (unit or "") .. " · " .. entry.name
job:AddChoice(label, entry.command, job.value == entry.command)
end
end

local shopOnly = rule and rule.shopOnly or false
Controls.Toggle(body, "Exclusivité boutique", shopOnly, function(v)
shopOnly = v
end, "Seuls les propriétaires peuvent retirer cet objet.")


local payCap = Controls.Label(body, "Source de paiement", "meta12")
payCap:SetTextColor(G.muted)
payCap:SetWrap(false)
payCap:SetTall(S(18))
payCap:Dock(TOP)
payCap:DockMargin(0, 0, 0, S(4))
local curPay = (rule and rule.paymentSource == "regiment") and "regiment" or "personal"
local chosenPay = curPay
local payCombo = Controls.ComboBox(body)
payCombo:Dock(TOP)
payCombo:DockMargin(0, 0, 0, S(12))
payCombo:SetValue(curPay == "regiment" and "Trésorerie régiment" or "Solde personnel")
payCombo:AddChoice("Solde personnel", "personal", curPay == "personal")
payCombo:AddChoice("Trésorerie régiment", "regiment", curPay == "regiment")
payCombo.OnSelect = function(_, _, _, val) chosenPay = val or "personal" end

Controls.Divider(body):DockMargin(0, S(2), 0, S(8))


local isEnabled = (not rule) or (rule.enabled ~= false)
local enabledToggle = Controls.Toggle(body, "Actif dans le catalogue armurerie", isEnabled, function(v)
isEnabled = v
end, "Les joueurs remplissant le grade/niveau requis pourront équiper cet objet.")

Controls.Divider(body):DockMargin(0, S(10), 0, S(14))


local footer = vgui.Create("DPanel", body)
footer:SetPaintBackground(false)
footer:Dock(TOP)
footer:SetTall(S(40))

local saveBtn = Controls.AdminButton(footer, "Enregistrer la règle")
saveBtn.paradoxVariant = "primary"
saveBtn:Dock(RIGHT)
saveBtn:SetWide(S(196))
saveBtn.DoClick = function()
local itemId = string.Trim(idEntry:GetValue() or "")
local itemName = string.Trim(nameEntry:GetValue() or "")
if itemId == "" or itemName == "" then
if Paragon.Notify then Paragon.Notify(false, "Renseignez l'identifiant technique et le nom affiché.") end
return
end
local summary = description and string.Trim(description:GetValue()) or ""
if #summary > 240 then
if Paragon.Notify then Paragon.Notify(false, "Description trop longue (240 octets maximum).") end
return
end
net.Start("ParadoxMRP:ArmoryAdminSave")
net.WriteUInt(adminCache.revision or 1, 32)
net.WriteString(selectedKind)
net.WriteString(itemId)
net.WriteString(itemName)
net.WriteString(slot.value)
net.WriteUInt(number(priceEntry, 0, 16777215), 24)
local rankID, levelID = number(rank, 1, 64), number(level, 1, 100)
net.WriteUInt(selectedKind == "weapon" and rankID or levelID, 7)
net.WriteBool(enabledToggle:GetValue())
net.WriteString(chosenPay)
net.WriteUInt(selectedKind == "weapon" and levelID or rankID, 7)
net.WriteUInt(number(echelon, 0, 20), 5)
net.WriteString(training.value)
net.WriteString(job.value)
net.WriteString(faction.value)
net.WriteBool(shopOnly)
net.WriteString(summary)
net.SendToServer()
selectedID = itemId
end
end

renderList = function()
if not IsValid(listScroll) then return end
local canvas = listScroll:GetCanvas()
canvas:Clear()

local source = (activeTab == "weapon") and (adminCache.weapons or {}) or (adminCache.attachments or {})
local armory = ParadoxMRP.Armory
local hideSkins = activeTab == "attachment" and armory and not armory.AreWeaponSkinsEnabled()
local count = 0
for id, rule in SortedPairs(source) do
local hay = string.lower((rule.name or "") .. " " .. id .. " " .. (rule.slot or ""))
if (not hideSkins or not armory.IsSkinAttachment(id))
and (filterText == "" or string.find(hay, filterText, 1, true)) then
count = count + 1
local isSel = (selectedKind == activeTab and selectedID == id)
local btn = vgui.Create("DButton", canvas)
btn:Dock(TOP)
btn:SetTall(S(48))
btn:DockMargin(0, 0, 0, S(4))
btn:SetText("")
btn.m_bSelected = isSel
btn.Paint = function(self, w, h)
local st = UI.State(self)
if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.hoverBg)
end
local icon = activeTab == "weapon" and "gun" or "sliders"
if UI.Icon and UI.Icons and UI.Icons[icon] then
UI.Icon(icon, S(12), math.floor((h - S(16)) / 2), S(16), self.m_bSelected and G.text or G.muted)
end
draw.SimpleText(rule.name or id, UI.GetFont("body14"), S(36), S(16),
self.m_bSelected and G.text or G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(id, UI.GetFont("meta12"), S(36), S(34),
G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local statusTone = rule.enabled ~= false and G.tones.success or G.tones.neutral
local pw, ph = S(64), S(20)
local px, py = w - pw - S(8), math.floor((h - ph) / 2)
UI.Renderer.Rect(px, py, pw, ph, S(5), statusTone.bg)
draw.SimpleText(rule.slot or "—", UI.GetFont("metaStrong12"), px + pw / 2, py + ph / 2,
statusTone.fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
btn.DoClick = function()
selectedKind, selectedID = activeTab, id
renderList()
renderEditor(false)
end
end
end

if count == 0 then
Controls.EmptyList(listScroll,
"Aucune règle enregistrée.\nCliquez « Pré-remplir l'exemple » à droite pour voir un exemple fictif complet.")
end
end

newBtn.DoClick = function()
selectedKind = activeTab
selectedID = ""
renderList()
renderEditor(false)
end

if state and state.setTopSearch then
state.setTopSearch("Rechercher une arme…", function(val)
filterText = string.lower(string.Trim(val or ""))
renderList()
end, "")
end

activeRefresh = function()
if not IsValid(parent) then activeRefresh = nil return end
renderList()
renderEditor(false)
end
local prevOnRemove = parent.OnRemove
parent.OnRemove = function(self)
activeRefresh = nil
if isfunction(prevOnRemove) then prevOnRemove(self) end
end

renderList()
renderEditor(false)
requestSync()
end

Paragon.RegisterPage("armory", {
label = "Armurerie",
subtitle = "Gestion du catalogue armes & accessoires",
icon = "paragon_armory",
section = "gamemode",
order = 10,
configure = true,
build = buildArmoryAdminPage,
})

