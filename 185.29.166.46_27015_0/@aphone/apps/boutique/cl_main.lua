-- oink.industries
-- lua source: @aphone/apps/boutique/cl_main.lua


if not aphone.Boutique then include("aphone/apps/boutique/sh_catalog.lua") end
local Boutique = aphone.Boutique
local APP = {}

local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted
local confirmDelay = 3

APP.name = "Militech"
APP.icon = "paradox_mrp/aphone/icons/militech.png"
APP.Order = 14

Boutique.OwnedCounts = Boutique.OwnedCounts or {}

net.Receive(Boutique.NetResponse, function()
local kind = net.ReadUInt(2)

if kind == Boutique.Response.STATE then
local counts = {}
for _ = 1, net.ReadUInt(8) do
local id = net.ReadUInt(8)
counts[id] = net.ReadUInt(8)
end

Boutique.OwnedCounts = counts
hook.Run("APhone_BoutiqueState")
elseif kind == Boutique.Response.RESULT then
local ok = net.ReadBool()
hook.Run("APhone_BoutiqueResult", ok, net.ReadString())
end
end)

local function request(action, itemID)
net.Start(Boutique.NetRequest)
net.WriteUInt(action, 2)
if itemID then net.WriteUInt(itemID, 8) end
net.SendToServer()
end

local function formatMoney(amount)
if ParadoxMRP and ParadoxMRP.FormatMoney then return ParadoxMRP.FormatMoney(amount, LocalPlayer()) end

return tostring(amount)
end

local function walletBalance()
local char = LocalPlayer().GetChar and LocalPlayer():GetChar()
return char and char:GetMoney() or 0
end


local function visibleItems()
local ply, items = LocalPlayer(), {}

for _, item in ipairs(Boutique.Items or {}) do
if Boutique.IsInstalled(item) and Boutique.CanBuy(ply, item) then items[#items + 1] = item end
end

table.sort(items, function(a, b)
if a.categoryOrder ~= b.categoryOrder then return a.categoryOrder < b.categoryOrder end
return a.id < b.id
end)

return items
end

local function categoryName(key)
for _, category in ipairs(Boutique.Categories) do
if category.key == key then return category.name end
end

return "Divers"
end

local function createCategoryLabel(parent, text, fonts, ui)
local label = vgui.Create("DPanel", parent)
label:Dock(TOP)
label:SetTall(math.floor(scale(24)))
label:DockMargin(math.floor(scale(2)), math.floor(scale(4)), 0, math.floor(scale(4)))

function label:Paint(_, h)
draw.SimpleText(text, fonts.bold, 0, h / 2, ui.Colors().accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local function createRow(parent, item, ctx)
local ui, fonts, compact = ctx.ui, ctx.fonts, ctx.compact
local owned = Boutique.OwnedCounts[item.id] or 0
local full = owned >= item.max
local priceText = formatMoney(item.price)
local stockText = owned .. " / " .. item.max
local nameFit, priceFit = item.name, priceText
local confirmUntil = 0

local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 58 or 66)))
row:DockMargin(0, 0, 0, math.floor(scale(6)))

local icon = vgui.Create("ModelImage", row)
icon:SetMouseInputEnabled(false)
icon:SetModel(item.model or "models/props_junk/cardboard_box004a.mdl")

local button = ui.CreateActionButton(row, "", full and "default" or "primary", function(self)
if CurTime() > confirmUntil then
confirmUntil = CurTime() + confirmDelay
return
end

confirmUntil = 0
self:SetEnabled(false)
ctx.onBuy(item)

timer.Simple(2, function()
if IsValid(self) then self:SetEnabled(true) end
end)
end)
button:SetEnabled(not full)


local labels = {buy = "Acheter", confirm = "Confirmer", full = "Limite"}
function button:Paint(w, h)
local c = ui.Colors()
local confirming = CurTime() <= confirmUntil
local bg = not self:IsEnabled() and c.surface or (confirming and c.success)
or (self:IsHovered() and c.accentHover or c.accent)
local fg = self:IsEnabled() and c.accentText or c.muted
local text = full and labels.full or (confirming and labels.confirm or labels.buy)

draw.RoundedBox(math.floor(scale(10)), 0, 0, w, h, bg)
draw.SimpleText(text, fonts.small, w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function row:PerformLayout(w, h)
local pad = math.floor(scale(8))
local iconSize = h - pad * 2
local buttonW = math.floor(scale(compact and 76 or 88))

icon:SetPos(pad, pad)
icon:SetSize(iconSize, iconSize)
button:SetSize(buttonW, math.floor(scale(30)))
button:SetPos(w - buttonW - pad, math.floor((h - button:GetTall()) / 2))

local textW = w - iconSize - buttonW - pad * 4
nameFit = frosted.FitText(item.name, fonts.bold, textW)
priceFit = frosted.FitText(priceText, fonts.small, textW)
self.textX = iconSize + pad * 2
end

function row:Paint(w, h)
local c = ui.Colors()
local x = self.textX or 0
frosted.Glass(0, 0, w, h, 12, c.card)
draw.SimpleText(nameFit, fonts.bold, x, h * 0.32, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(priceFit, fonts.small, x, h * 0.68, c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(stockText, fonts.small, w - scale(compact and 92 or 104), h * 0.68,
full and c.warning or c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end

function APP:Open(main, mainX, mainY)
local ui = aphone.GUI.MRP
local fonts = ui.Fonts()
local root, compact = ui.SetupRoot(main, mainX, mainY)
local banner = ui.CreateStatusBanner(root)
local content = vgui.Create("DPanel", root)
content:Dock(FILL)
content:SetPaintBackground(false)

local renderView
local hookID = "APhone_Boutique_" .. tostring(content)
local ctx = {ui = ui, fonts = fonts, compact = compact}

function ctx.onBuy(item)
request(Boutique.Action.BUY, item.id)
end

renderView = function()
if not IsValid(content) then return end

content:Clear()
ui.CreateHeader(content, "Militech", "Solde : " .. formatMoney(walletBalance()), {
compact = compact,
onRefresh = function() request(Boutique.Action.FETCH) end,
})

local scroll = vgui.Create("DScrollPanel", content)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()
ctx.scroll = scroll

local items = visibleItems()
if #items == 0 then
ui.CreateEmptyState(scroll, "Aucun article", "Rien n'est disponible pour votre affectation.")
main:aphone_RemoveCursor()
return
end

local lastCategory
for _, item in ipairs(items) do
if item.category ~= lastCategory then
lastCategory = item.category
createCategoryLabel(scroll, categoryName(item.category), fonts, ui)
end

createRow(scroll, item, ctx)
end

main:aphone_RemoveCursor()
end

hook.Add("APhone_BoutiqueState", hookID, function()
if not IsValid(content) then return hook.Remove("APhone_BoutiqueState", hookID) end

local offset = IsValid(ctx.scroll) and ctx.scroll:GetVBar():GetScroll() or 0
renderView()

if IsValid(ctx.scroll) then ctx.scroll:GetVBar():SetScroll(offset) end
end)

hook.Add("APhone_BoutiqueResult", hookID, function(ok, message)
if not IsValid(content) then return hook.Remove("APhone_BoutiqueResult", hookID) end

banner:Show(message, ok and "success" or "error")
end)

function content:OnRemove()
hook.Remove("APhone_BoutiqueState", hookID)
hook.Remove("APhone_BoutiqueResult", hookID)
end

renderView()
request(Boutique.Action.FETCH)
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY)
end

aphone.RegisterApp(APP)

