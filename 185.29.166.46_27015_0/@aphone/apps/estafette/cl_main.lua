-- oink.industries
-- lua source: @aphone/apps/estafette/cl_main.lua

local APP = {}

local iconEstafette = Material("paradox_mrp/aphone/icons/estafette.png", "smooth 1")
local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted

APP.name = "Estafette"
APP.icon = iconEstafette
APP.Order = 9

function APP:NotifyCount()
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetUnreadCount then
return ParadoxMRP.APhone.GetUnreadCount("mail")
end

return 0
end

local function filterMails(rows, tabKey)
local out = {}

for i = 1, #rows do
local m = rows[i]
local keep = (tabKey == "inbox" and not m.isSent)
or (tabKey == "unread" and m.recipientCharId > 0 and not m.isSent and not m.isRead)
or (tabKey == "sent" and m.isSent)

if keep then
out[#out + 1] = m
end
end

return out
end

function APP:Open(main, mainX, mainY, landscape)
local ui = aphone.GUI.MRP
local fonts = ui.Fonts()
local bridge = ParadoxMRP and ParadoxMRP.APhone
local root, compact = ui.SetupRoot(main, mainX, mainY)

local banner = ui.CreateStatusBanner(root)
local content = vgui.Create("DPanel", root)
content:Dock(FILL)
content:SetPaintBackground(false)

local tabKey = "inbox"
local mode = "list"
local selectedMail
local mails = bridge and bridge.GetCache("mail") or {}
local recipients = bridge and bridge.GetCache("recipients") or {}
local reqState = {loading = true}
local draft = {recipientId = 0, recipientLabel = "", subject = "", body = ""}

local renderView

local function refreshData()
if not bridge then
reqState.loading = false
renderView()
return
end

local isCurrent, finish = ui.BeginRequest(reqState, content, renderView, 1, function()
mails = bridge.GetCache("mail") or mails
recipients = bridge.GetCache("recipients") or recipients
end)

bridge.Request("mail", function(rows)
if not isCurrent() then return end

mails = rows or {}
finish()
end)

bridge.Request("recipients", function(rows)
if not isCurrent() then return end

recipients = rows or {}

if IsValid(content) and mode == "compose" then renderView() end
end)
end

local function openComposer(recipientId, recipientName, subject)
draft.recipientId = tonumber(recipientId) or 0
draft.recipientLabel = recipientName or ""
draft.subject = subject or ""
draft.body = ""
mode = "compose"
renderView()
end

local function drawComposer(container, showBack)
if showBack then
ui.CreateHeader(container, "Nouveau pli", "Estafette", {
compact = compact,
onBack = function()
mode = "list"
renderView()
end
})
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local recipientHeader = vgui.Create("DLabel", scroll)
recipientHeader:Dock(TOP)
recipientHeader:SetTall(math.floor(scale(18)))
recipientHeader:DockMargin(math.floor(scale(2)), 0, 0, math.floor(scale(4)))
recipientHeader:SetFont(fonts.small)
recipientHeader:SetTextColor(ui.Colors().muted)
recipientHeader:SetText("Destinataire (faction en ligne)")

local picker = vgui.Create("DButton", scroll)
picker:Dock(TOP)
picker:SetTall(math.floor(scale(38)))
picker:DockMargin(0, 0, 0, math.floor(scale(8)))
picker:SetText("")

local recipientIndex = 0

if draft.recipientId > 0 then
for i = 1, #recipients do
if recipients[i].charId == draft.recipientId then
recipientIndex = i
break
end
end
end

local pickerLabelFit = ""
local pickerWidth = 0

local function refreshPickerLabel(w)
if w and w > 0 then
pickerWidth = w
end

local raw = draft.recipientLabel ~= "" and draft.recipientLabel
or (#recipients > 0 and "Cliquer pour choisir un camarade" or "Aucun camarade en ligne (saisir ID)")

if pickerWidth > 0 then
pickerLabelFit = frosted.FitText(raw, fonts.small, pickerWidth - scale(28))
else
pickerLabelFit = raw
end
end

refreshPickerLabel()

function picker:PerformLayout(w)
refreshPickerLabel(w)
end

function picker:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 10, self:IsHovered() and c.cardHover or c.inputBg)
draw.SimpleText(pickerLabelFit, fonts.small,
scale(10), h / 2, draft.recipientId > 0 and c.accent or c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText("▾", fonts.small, w - scale(12), h / 2, c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local idField

function picker:DoClick()
if #recipients == 0 then
banner:Show("Aucun autre militaire en ligne dans votre faction.", "warning")
return
end

recipientIndex = (recipientIndex % #recipients) + 1
local pick = recipients[recipientIndex]
draft.recipientId = pick.charId
draft.recipientLabel = string.Trim(pick.rankShort .. " " .. pick.name .. " (" .. pick.regimentShort .. ")")
refreshPickerLabel()

if IsValid(idField) then
idField:SetValue(tostring(pick.charId))
end
end

idField = ui.CreateInputField(scroll, {
label = "Ou matricule numérique (ID personnage)",
placeholder = "Ex. 42",
value = draft.recipientId > 0 and tostring(draft.recipientId) or "",
numeric = true,
maxLength = 10,
onChange = function(val)
local num = tonumber(val) or 0
draft.recipientId = num

if num > 0 and recipientIndex == 0 then
draft.recipientLabel = "ID #" .. num
refreshPickerLabel()
end
end
})

local subjectField = ui.CreateInputField(scroll, {
label = "Objet",
placeholder = "Objet du courrier…",
value = draft.subject,
maxLength = 96,
onChange = function(val)
draft.subject = val
end
})

local bodyField = ui.CreateInputField(scroll, {
label = "Message",
placeholder = "Rédigez votre message militaire…",
value = draft.body,
multiline = true,
maxLength = 1024,
onChange = function(val)
draft.body = val
end
})

local sendBtn
sendBtn = ui.CreateActionButton(scroll, "Transmettre le courrier", "primary", function()
if not bridge then
banner:Show("Bridge Estafette indisponible.", "error")
return
end

local targetID = tonumber(idField:GetValue()) or draft.recipientId
local subject = string.Trim(subjectField:GetValue())
local bodyText = string.Trim(bodyField:GetValue())

if targetID <= 0 then
banner:Show("Sélectionnez un destinataire valide.", "warning")
return
end

if subject == "" or bodyText == "" then
banner:Show("Objet et message sont requis.", "warning")
return
end

sendBtn:SetEnabled(false)
bridge.SendMail(targetID, subject, bodyText, function(ok, msg)
if IsValid(sendBtn) then sendBtn:SetEnabled(true) end

if ok then
banner:Show("Courrier transmis avec succès.", "success")
mode = "list"
refreshData()
else
banner:Show(isstring(msg) and msg or "Échec de l'envoi du courrier.", "error")
end
end)
end)
sendBtn:Dock(TOP)
sendBtn:SetTall(math.floor(scale(42)))
sendBtn:DockMargin(0, math.floor(scale(4)), 0, math.floor(scale(10)))
end

local function drawReader(container, mail, showBack)
if showBack then
ui.CreateHeader(container, "Courrier", ui.FormatTimestamp(mail.createdAt), {
compact = compact,
onBack = function()
selectedMail = nil
mode = "list"
renderView()
end,
actionLabel = not mail.isSent and "Répondre" or nil,
onAction = not mail.isSent and function()
local prefix = string.StartWith(mail.subject, "Re:") and "" or "Re: "
openComposer(mail.senderCharId, mail.senderName, prefix .. mail.subject)
end or nil
})
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local meta = vgui.Create("DPanel", scroll)
meta:Dock(TOP)
meta:DockMargin(0, 0, 0, math.floor(scale(8)))
meta:SetTall(math.floor(scale(86)))

local recipientDisplay = mail.recipientName ~= "" and mail.recipientName
or ("#" .. tostring(mail.recipientCharId))
local partyLabel = mail.isSent and ("À : " .. recipientDisplay)
or ("De : " .. string.Trim((mail.senderRank or "") .. " " .. (mail.senderName or "Inconnu")))
local timeLabel = ui.FormatTimestamp(mail.createdAt)
local subjectFit = mail.subject
local partyFit = partyLabel

function meta:PerformLayout(w)
local avail = w - scale(28)
subjectFit = frosted.FitText(mail.subject, fonts.heading, avail)
partyFit = frosted.FitText(partyLabel, fonts.small, avail)
end

function meta:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 14, c.card)
draw.RoundedBox(2, scale(5), scale(12), scale(3), h - scale(24), c.accent)
draw.SimpleText(subjectFit, fonts.heading,
scale(16), scale(26), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(partyFit, fonts.small,
scale(16), scale(54), c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(timeLabel, fonts.small,
w - scale(12), scale(72), c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

ui.CreateWrappedCard(scroll, mail.body, {
minHeight = 80,
bottomMargin = 10,
emptyText = "(Message vide)"
})

if not showBack and not mail.isSent then
local replyBtn = ui.CreateActionButton(scroll, "Répondre", "primary", function()
local prefix = string.StartWith(mail.subject, "Re:") and "" or "Re: "
openComposer(mail.senderCharId, mail.senderName, prefix .. mail.subject)
end)
replyBtn:Dock(TOP)
replyBtn:SetTall(math.floor(scale(38)))
end
end

local function drawList(container, items)
local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

if reqState.loading and #items == 0 then
ui.CreateEmptyState(scroll, "Relevé du courrier…", "Synchronisation avec Estafette.")
return
end

if #items == 0 then
ui.CreateEmptyState(scroll, "Aucun courrier", "Appuyez sur Écrire pour transmettre un pli militaire.")
return
end

for i = 1, #items do
local mail = items[i]
local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 62 or 72)))
row:DockMargin(0, 0, 0, math.floor(scale(6)))
row:SetText("")

local unread = mail.recipientCharId > 0 and not mail.isSent and not mail.isRead
local recipientDisplay = mail.recipientName ~= "" and mail.recipientName
or ("#" .. tostring(mail.recipientCharId))
local party = mail.isSent and ("À : " .. recipientDisplay)
or string.Trim((mail.senderRank or "") .. " " .. (mail.senderName or "Inconnu"))
local timeLabel = ui.FormatTimestamp(mail.createdAt)
local partyFit = party
local subjectFit = mail.subject
local bodyFit = mail.body

function row:PerformLayout(w)
local lx = unread and scale(22) or scale(12)
partyFit = frosted.FitText(party, fonts.bold, w - lx - scale(68))
subjectFit = frosted.FitText(mail.subject, fonts.small, w - scale(24))
bodyFit = frosted.FitText(mail.body, fonts.small, w - scale(24))
end

function row:Paint(w, h)
local c = ui.Colors()
local isSelected = selectedMail and selectedMail.id == mail.id
local bg = isSelected and c.highlight or (self:IsHovered() and c.cardHover or c.card)
frosted.Glass(0, 0, w, h, 12, bg)

if unread then
local dot = scale(8)
draw.RoundedBox(dot / 2, scale(8), h * 0.28 - dot / 2, dot, dot, c.accent)
end

local lx = unread and scale(22) or scale(12)
draw.SimpleText(partyFit, fonts.bold,
lx, h * 0.26, unread and c.accent or c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(timeLabel, fonts.small,
w - scale(10), h * 0.26, c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(subjectFit, fonts.small,
scale(12), h * 0.56, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(bodyFit, fonts.small,
scale(12), h * 0.82, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function row:DoClick()
selectedMail = mail
mode = "read"

if unread and mail.recipientCharId > 0 and bridge then
mail.isRead = true
bridge.MarkMailRead(mail.id)
end

renderView()
end
end
end

renderView = function()
content:Clear()
local items = filterMails(mails, tabKey)

if not landscape and mode == "compose" then
drawComposer(content, true)
main:aphone_RemoveCursor()
return
end

if not landscape and mode == "read" and selectedMail then
drawReader(content, selectedMail, true)
main:aphone_RemoveCursor()
return
end

ui.CreateHeader(content, "Estafette", self:NotifyCount() .. " non lu(s)", {
compact = compact,
onRefresh = refreshData,
actionLabel = "Écrire",
onAction = function()
openComposer(0, "", "")
end
})

ui.CreateTabs(content, {
{key = "inbox", label = "Reçus"},
{key = "unread", label = "Non lus"},
{key = "sent", label = "Envoyés"}
}, tabKey, function(nextTab)
tabKey = nextTab
selectedMail = nil
mode = "list"
renderView()
end)

if landscape then
local leftCol = vgui.Create("DPanel", content)
leftCol:Dock(LEFT)
leftCol:SetWide(math.floor(mainX * 0.44))
leftCol:DockMargin(0, 0, math.floor(scale(14)), 0)
leftCol:SetPaintBackground(false)
drawList(leftCol, items)

local rightCol = vgui.Create("DPanel", content)
rightCol:Dock(FILL)
rightCol:SetPaintBackground(false)

if mode == "compose" then
drawComposer(rightCol, false)
elseif selectedMail then
drawReader(rightCol, selectedMail, false)
elseif items[1] then
drawReader(rightCol, items[1], false)
else
ui.CreateEmptyState(rightCol, "Messagerie Estafette", "Sélectionnez un pli ou cliquez sur Écrire.")
end
else
local listHost = vgui.Create("DPanel", content)
listHost:Dock(FILL)
listHost:SetPaintBackground(false)
drawList(listHost, items)
end

main:aphone_RemoveCursor()
end

refreshData()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY, true)
end

aphone.RegisterApp(APP)

