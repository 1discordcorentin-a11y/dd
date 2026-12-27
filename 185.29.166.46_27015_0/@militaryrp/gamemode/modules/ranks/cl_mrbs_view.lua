-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_mrbs_view.lua

local UI, T, CL = Paradox.UI, ParadoxMRP.UI, ParadoxMRP.Ranks._cl
local R, C = UI.Renderer, UI.Theme.colors
local V = {}
CL.View = V

local function u(n) return CL.scale(n) end
local function place(p, x, y, w, h)
p:SetPos(u(x), u(y))
p:SetSize(u(w), u(h))
return p
end

function V.Panel(parent, x, y, w, h, color)
local p = place(vgui.Create("EditablePanel", parent), x, y, w, h)
if color then p.Paint = function(_, pw, ph) R.Rect(0, 0, pw, ph, 0, color) end end
return p
end

function V.Label(parent, text, font, x, y, w, h, color, alignment)
local label = ParadoxMRP.F4._cl.label(parent, text, font, u(x), u(y), u(w), u(h), color, alignment)
label:SetMouseInputEnabled(false)
return label
end

function V.Button(parent, text, x, y, w, h, variant, fn)
local b = place(T.LayoutButton(parent), x, y, w, h)
b:SetText(text)
b.paradoxVariant = variant
if variant == "primary" or variant == "danger" then
b:SetContentAlignment(4)
b:SetTextInset(u(16), 0)
end
b.DoClick = fn
return b
end

function V.Search(parent, x, y, w, h, placeholder, fn)
local e = UI.SearchEntry(parent, placeholder, true)
local frame = e:GetParent()
frame:Dock(NODOCK)
place(frame, x, y, w, h)
T.StyleSearch(frame, u)
if fn then e.OnValueChange = function(_, v) fn(v) end end
return e
end

function V.Select(parent, x, y, w, h, options, selected, fn)
local p = UI.Create("DComboBox", parent)
T.StyleSelection(p, u)
place(p, x, y, w, h)
local names = {}
for _, item in ipairs(options) do
names[item.value] = item.label
p:AddChoice(item.label, item.value)
end
local function caption(value)
local title = names[value] or "—"
p:SetValue(T.FitText(title, T.Font("action"), u(w - h - 24)))
p:SetTooltip(title)
end
caption(selected)
p.OnSelect = function(_, _, _, value)
caption(value)
if fn then fn(value) end
end
return p
end

function V.Check(parent, x, y, size, checked, fn, enabled)
local box = UI.Create("DCheckBox", parent)
box.paradoxDirect = false
place(box, x, y, size, size)
box:SetChecked(checked == true)
box:SetEnabled(enabled ~= false)
box.OnChange = function(self, value)
if self:IsEnabled() and fn then fn(value) end
end
return box
end

local blue, green = Color(83, 102, 117, 48), Color(98, 116, 83, 48)
function V.Tab(parent, text, x, y, w, h, active, fn)
local b = place(T.LayoutButton(parent), x, y, w, h)
b:SetText(text)
local char = LocalPlayer():GetChar()
local tint = char and char:GetFaction() == "russie" and green or blue
b.Paint = function(self, pw, ph)
local hot = active or self:IsHovered() or self:HasFocus()
if hot then R.Gradient(0, 0, pw, ph, 0, C.transparent, tint, true) end
if active then R.Rect(0, ph - u(4), pw, u(4), 0, C.gold) end
T.DrawText(text, "action", pw / 2, ph / 2, hot and C.text or C.muted, 1, 1)
return true
end
b.DoClick = fn
return b
end

function V.Pager(parent, x, y, w, page, total, fn)
local p = V.Panel(parent, x, y, w, 52)
if total < 2 then return p end
V.Label(p, page .. "  /  " .. total, "meta", w / 2 - 46, 0, 92, 52, C.muted, 5)
for delta = -1, 1, 2 do
local dest = page + delta
local enabled = dest > 0 and dest <= total
local btn = place(T.LayoutButton(p), w / 2 + delta * 62 - 20, 6, 40, 40)
btn:SetText("")
btn:SetEnabled(enabled)
btn.Paint = function(self)
UI.Icon(delta < 0 and "chevron_left" or "chevron_right", u(8), u(8), u(24),
enabled and (self:IsHovered() and C.gold or C.text) or C.line)
return true
end
btn.DoClick = function() if enabled then fn(dest) end end
end
return p
end

function V.Crest(unit, x, y, h)
T.UnitCatalog.DrawCrest(T.UnitCatalog.units[unit], x, y, h / 208)
end

local scrim = Color(4, 8, 12, 190)
function V.Confirm(title, primary, secondary, confirm, icon)
local root = CL.overlay
if not IsValid(root) then return end
if IsValid(CL.dialog) then CL.dialog:Remove() end
local shade = V.Panel(root, 0, 0, 1920, 1080, scrim)
shade:SetSize(root:GetSize())
shade:SetZPos(500)
CL.dialog = shade
local p = V.Panel(shade, 0, 0, 620, 294, C.window)
p:Center()
local function close() if IsValid(shade) then shade:Remove() end end
V.Label(p, title, "heading", 30, 8, 510, 68)
local x = icon and 160 or 30
if icon then V.Panel(p, 30, 90, 112, 80).Paint = function(_, w, h) icon(0, 0, w, h) end end
V.Label(p, T.FitText(primary, T.Font("action"), u(588 - x)), "action", x, 90, 588 - x, 36)
V.Label(p, T.FitText(secondary, T.Font("text18"), u(588 - x)), "text18", x, 126, 588 - x, 38, C.muted)
V.Button(p, "", 546, 18, 46, 46, "icon", close).paradoxIcon = "close"
if confirm then V.Button(p, "ANNULER", 202, 210, 156, 54, "secondary", close) end
V.Button(p, confirm and "CONFIRMER" or "FERMER", 374, 210, 216, 54, "primary", function()
close()
if confirm then confirm() end
end)
return shade
end

local ribbons = {
legion_honneur = 0, medaille_militaire = 1, ordre_merite = 2, croix_toe = 3,
valeur_militaire = 4, gendarmerie = 5, blesses = 6, combattant_volontaire = 7,
aeronautique = 8, croix_combattant = 9, defense_nationale = 10, reservistes = 13,
sante = 16, courage_devouement = 17, police = 18, securite_interieure = 19, protection_territoire = 20,
}
local images = {}
local function artwork(path)
if images[path] == nil then
local mat = file.Exists("materials/" .. path, "GAME") and Material(path, "smooth mips")
images[path] = mat and not mat:IsError() and mat:Height() > 0 and mat:Width() > 0
and {material = mat, ratio = mat:Width() / mat:Height()} or false
end
return images[path] or nil
end

local certificateIcons = {}
for _, id in ipairs({
"fr_montagne_bam_bsm", "fr_montagne_basm", "fr_montagne_cehm",
"fr_montagne_qualification", "fr_montagne_perfectionnement", "fr_montagne_expertise",
"fr_montagne_instructeur_bstat", "fr_istc_moniteur_famas", "fr_istc_instructeur_famas",
"fr_para_bmp", "fr_para_chuteur", "fr_para_moniteur", "fr_precision_frf2",
"fr_professionnel_bmpe", "fr_professionnel_bmp1", "fr_professionnel_bmp2", "fr_caesar_instructeur",
}) do
certificateIcons[id] = "marnal_wh/brevets/" .. id .. ".png"
end
certificateIcons.fr_precision_teld = "marnal_wh/brevets/fr_precision_teld_bronze.png"

function T.CertificateImage(id)
local path = certificateIcons[id]
if path then return artwork(path) end
end


function T.CertificateModel(id)
local image = certificateIcons[id]
if not image then return end
local name = image:match("([^/]+)%.png$") .. ".mdl"
if file.Exists("models/marnal/decorations/brevets_fr/" .. name, "GAME")
or file.Exists("models/marnal_brevets_fr/" .. name, "GAME") then return name end
end

local ribbonPaths = {}

local function ribbon(index)
local path = ribbonPaths[index]

if not path then
path = string.format("marnal/decorations/decorations_fr/ribbon_%02d", index)
ribbonPaths[index] = path
end

if images[path] == nil then
local mat = file.Exists("materials/" .. path .. ".vtf", "GAME") and CreateMaterial(
"mrbs_ribbon_" .. index,
"UnlitGeneric",
{["$basetexture"] = path, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1}
)
images[path] = mat and not mat:IsError() and {material = mat, ratio = 4} or false
end

return images[path]
end

function V.Award(kind, id, x, y, w, h, variant)
local image
if kind == "medal" then
local index = ribbons[id]
if index then
if index == 10 or index == 13 then index = index + (variant == "or" and 2 or variant == "argent" and 1 or 0) end
image = ribbon(index)
end
else
image = T.CertificateImage(id)
end
if not image then
local size = math.min(w, h)
UI.Icon(kind == "medal" and "star" or "shield", x + (w - size) / 2, y + (h - size) / 2, size, C.muted)
return
end
local iw = math.min(w, image.ratio * h)
local ih = iw / image.ratio
surface.SetMaterial(image.material)
surface.SetDrawColor(color_white)
surface.DrawTexturedRect(x + (w - iw) / 2, y + (h - ih) / 2, iw, ih)
end

