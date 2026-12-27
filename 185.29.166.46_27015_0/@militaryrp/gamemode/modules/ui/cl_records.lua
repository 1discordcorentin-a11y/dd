-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_records.lua

local UI, M = Paradox.UI, ParadoxMRP.UI
local C, R = UI.Theme.colors, UI.Renderer
local surfaceColor, stripe = M.ThemeSwatch("input", 247), M.ThemeSwatch("surface", 255, 0, 0, 1)
local current

function M.ReadRecords(bits)
if bits < 24 or bits > 480016 then return end
local len = net.ReadUInt(16)
if 16 + len * 8 ~= bits then return end
local data = net.ReadData(len)
if not isstring(data) or #data ~= len then return end
local raw = util.Decompress(data, 1024 * 1024)
local result = isstring(raw) and util.JSONToTable(raw)
if istable(result) then return result end
end

function M.ShowRecords(title, summary, caption, empty, columns, rows)
if IsValid(current) then current:Remove() end
local scale = math.min(ScrW() / 1920, ScrH() / 1080)
local function S(n) return math.floor(n * scale + 0.5) end
local root = M.CreateOverlay("ParadoxMRPHistory")
current = root
local sheet = vgui.Create("EditablePanel", root)
sheet:SetSize(S(1040), S(646))
sheet:Center()
sheet.Paint = function(_, w, h)
R.Rect(0, 0, w, h, S(2), surfaceColor)
M.DrawText(title, "headline", S(32), S(64), C.text, 0, 1)
M.DrawText(caption, "meta", S(932), S(46), C.muted, 2, 1)
M.DrawText(summary, "heading", S(932), S(79), C.gold, 2, 1)
R.Rect(S(32), S(124), S(976), S(40), 0, C.selected)
for _, col in ipairs(columns) do
M.DrawText(col[1], "meta", S(32 + col[2]), S(144), C.text, col[4] or 0, 1)
end
end
local close = M.LayoutButton(sheet)
UI.Place(close, S(960), S(40), S(48), S(48))
close:SetText("")
close.paradoxVariant, close.paradoxIcon = "icon", "close"
close.DoClick = function() M.CloseOverlay(root) end

local scroll = UI.Scroll(sheet)
scroll:DockMargin(S(32), S(164), S(32), S(32))
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)
if #rows == 0 then return UI.EmptyNotice(scroll, empty) end
for index, values in ipairs(rows) do
local row = vgui.Create("EditablePanel", canvas)
row:Dock(TOP)
row:SetTall(S(56))
local display, clipped = {}, false
for i, col in ipairs(columns) do
local value = values[i]:gsub("%c", " ")
display[i] = M.FitText(value, M.Font(col[5] or "body"), S(col[3]))
if display[i] ~= value then clipped = true end
end
if clipped then row:SetTooltip(table.concat(values, "   ·   ")) end
local alternate = index % 2 == 0
row.Paint = function(self, w, h)
local hover = self:IsHovered()
if hover or alternate then R.Rect(0, 0, w, h, 0, hover and C.selected or stripe) end
for i, col in ipairs(columns) do
M.DrawText(display[i], col[5] or "body", S(col[2]), h / 2, C[values.tint and values.tint[i] or col[6] or "text"], col[4] or 0, 1)
end
end
end
end

