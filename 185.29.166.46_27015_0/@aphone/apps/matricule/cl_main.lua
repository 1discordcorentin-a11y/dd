-- oink.industries
-- lua source: @aphone/apps/matricule/cl_main.lua

local APP = {}

local iconMatricule = Material("paradox_mrp/aphone/icons/matricule.png", "smooth 1")
local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted

APP.name = "Matricule"
APP.icon = iconMatricule
APP.Order = 10

local function buildInfoSection(parent, title, rows, ui, fonts, compact)
local rowH = math.floor(scale(compact and 26 or 30))
local headerH = math.floor(scale(compact and 26 or 30))
local card = vgui.Create("DPanel", parent)
card:Dock(TOP)
card:DockMargin(0, 0, 0, math.floor(scale(8)))
card:SetTall(headerH + #rows * rowH + math.floor(scale(10)))

local fittedValues = {}

for i = 1, #rows do
fittedValues[i] = tostring(rows[i].value or "—")
end

function card:PerformLayout(w)
local avail = w * 0.56

for i = 1, #rows do
fittedValues[i] = frosted.FitText(tostring(rows[i].value or "—"), fonts.small, avail)
end
end

function card:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 14, c.card)
draw.SimpleText(title, fonts.small, scale(14), headerH * 0.55, c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
surface.SetDrawColor(c.divider)
surface.DrawRect(scale(14), headerH, w - scale(28), 1)

for i = 1, #rows do
local row = rows[i]
local y = headerH + (i - 0.5) * rowH + scale(4)
draw.SimpleText(row.label, fonts.small, scale(14), y, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(fittedValues[i], fonts.small,
w - scale(14), y, row.highlight and c.accent or c.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end

return card
end

local function buildHeroCard(parent, snap, ui, fonts, compact)
local card = vgui.Create("DPanel", parent)
card:Dock(TOP)
card:DockMargin(0, 0, 0, math.floor(scale(10)))
card:SetTall(math.floor(scale(compact and 106 or 124)))

local avatarSide = math.floor(scale(compact and 50 or 60))
local avatar = vgui.Create("aphone_CircleAvatar", card)
avatar:SetSize(avatarSide, avatarSide)
avatar:SetPos(math.floor(scale(14)), math.floor(scale(compact and 18 or 22)))
avatar:SetPlayer(LocalPlayer(), 64)

local nameRaw = string.upper(snap.name)
local unitRaw = snap.rankShort .. "  /  " .. snap.regimentShort
local factionRaw = snap.factionName .. " · " .. snap.army
local matriculeLabel = "MATRICULE " .. snap.matricule
local nameFit = nameRaw
local unitFit = unitRaw
local factionFit = factionRaw

function card:PerformLayout(w)
local tx = avatarSide + scale(26)
local avail = w - tx - scale(14)
nameFit = frosted.FitText(nameRaw, fonts.heading, avail)
unitFit = frosted.FitText(unitRaw, fonts.bold, avail)
factionFit = frosted.FitText(factionRaw, fonts.small, avail)
end

function card:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 16, c.card)
draw.RoundedBoxEx(math.floor(scale(16)), 1, 1, w - 2, math.floor(scale(4)), c.accent, true, true, false, false)

local tx = avatarSide + scale(26)

draw.SimpleText(nameFit, fonts.heading,
tx, scale(compact and 26 or 32), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(unitFit, fonts.bold,
tx, scale(compact and 50 or 58), c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(factionFit, fonts.small,
tx, scale(compact and 72 or 82), c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

ui.DrawBadge(w - scale(14), h - scale(18), matriculeLabel, fonts.small,
c.accentSoft, c.accent, true)
end

return card
end

local function buildRankCard(parent, snap, ui, fonts, compact)
local card = vgui.Create("DPanel", parent)
card:Dock(TOP)
card:DockMargin(0, 0, 0, math.floor(scale(8)))
card:SetTall(math.floor(scale(compact and 84 or 94)))

local ratio = snap.echelonMax > 0 and math.Clamp(snap.echelonDone / snap.echelonMax, 0, 1) or 1
local echelonText = snap.echelonMax > 0
and ("Échelon " .. snap.echelonDone .. " / " .. snap.echelonMax)
or (snap.readyNomination and "Éligible nomination" or "Grade initial")

local rankFit = snap.rankName

function card:PerformLayout(w)
rankFit = frosted.FitText(snap.rankName, fonts.bold, w - scale(28))
end

function card:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 14, c.card)
draw.SimpleText("GRADE MRBS", fonts.small, scale(14), scale(18), c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(echelonText, fonts.small, w - scale(14), scale(18),
snap.readyNomination and c.success or c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(rankFit, fonts.bold,
scale(14), scale(44), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local barX = scale(14)
local barY = h - scale(22)
local barW = w - scale(28)
local barH = math.max(4, math.floor(scale(6)))
draw.RoundedBox(math.floor(barH / 2), barX, barY, barW, barH, c.surface)
draw.RoundedBox(math.floor(barH / 2), barX, barY, math.max(barH, barW * ratio), barH,
snap.readyNomination and c.success or c.accent)
end

return card
end

function APP:Open(main, mainX, mainY, landscape)
local ui = aphone.GUI.MRP
local fonts = ui.Fonts()
local bridge = ParadoxMRP and ParadoxMRP.APhone
local root, compact = ui.SetupRoot(main, mainX, mainY)

local body = vgui.Create("DPanel", root)
body:Dock(FILL)
body:SetPaintBackground(false)

local renderCard

ui.CreateHeader(root, "Matricule", "Dossier individuel", {
compact = compact,
onRefresh = function()
renderCard()
end
})

body:SetZPos(4)

renderCard = function()
body:Clear()

local zeroMoney = ParadoxMRP and ParadoxMRP.FormatMoney and ParadoxMRP.FormatMoney(0) or "0"
local snap = bridge and bridge.GetIdentitySnapshot and bridge.GetIdentitySnapshot() or {
name = LocalPlayer():Nick(),
matricule = "OP-0000",
factionName = "Non affecté",
army = "Réserve",
regimentShort = "—",
regimentName = "—",
rankShort = "REC",
rankName = "Recrue",
rankCategory = "Militaires du rang",
echelonDone = 0,
echelonMax = 0,
readyNomination = false,
moneyFormatted = zeroMoney,
salaryFormatted = zeroMoney,
level = 1,
age = 20,
phoneNumber = "Non attribué",
radioStatus = "Hors ligne",
radioScopeLabel = "Aucun",
radioMembersCount = 0
}

local financeRows = {
{label = "Portefeuille", value = snap.moneyFormatted, highlight = true},
{label = "Solde estimée", value = snap.salaryFormatted},
{label = "Niveau de service", value = "Niv. " .. tostring(snap.level)}
}

local unitRows = {
{label = "Régiment", value = snap.regimentName},
{label = "Catégorie", value = snap.rankCategory},
{label = "Âge", value = tostring(snap.age) .. " ans"}
}

local radioRows = {
{label = "Ligne APhone", value = snap.phoneNumber},
{label = "Radio tactique", value = snap.radioStatus, highlight = snap.radioPower == true},
{label = "Canal actif", value = snap.radioScopeLabel .. " (" .. tostring(snap.radioMembersCount) .. ")"}
}

if landscape then
local leftCol = vgui.Create("DScrollPanel", body)
leftCol:Dock(LEFT)
leftCol:SetWide(math.floor(mainX * 0.47))
leftCol:DockMargin(0, 0, math.floor(scale(14)), 0)
leftCol:aphone_PaintScroll()

buildHeroCard(leftCol, snap, ui, fonts, compact)
buildInfoSection(leftCol, "TRANSMISSIONS", radioRows, ui, fonts, compact)

local rightCol = vgui.Create("DScrollPanel", body)
rightCol:Dock(FILL)
rightCol:aphone_PaintScroll()

buildRankCard(rightCol, snap, ui, fonts, compact)
buildInfoSection(rightCol, "AFFECTATION", unitRows, ui, fonts, compact)
buildInfoSection(rightCol, "SOLDE & SERVICE", financeRows, ui, fonts, compact)
else
local scroll = vgui.Create("DScrollPanel", body)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

buildHeroCard(scroll, snap, ui, fonts, compact)
buildRankCard(scroll, snap, ui, fonts, compact)
buildInfoSection(scroll, "SOLDE & SERVICE", financeRows, ui, fonts, compact)
buildInfoSection(scroll, "TRANSMISSIONS", radioRows, ui, fonts, compact)
buildInfoSection(scroll, "AFFECTATION", unitRows, ui, fonts, compact)
end

main:aphone_RemoveCursor()
end

renderCard()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY, true)
end

aphone.RegisterApp(APP)

