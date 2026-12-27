-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spawnmenu/cl_content.lua
local UI = Paradox.UI
local R, C = UI.Renderer, UI.Theme.colors
local tiles, containers = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local function paintNothing() end

local SCALE_BARLOW = 1.349
local TILE_FONT_16 = "ParadoxMRP.SpawnTile.16"
local TILE_FONT_14 = "ParadoxMRP.SpawnTile.14"
local TILE_FONT_13 = "ParadoxMRP.SpawnTile.13"
local ELLIPSIS = "…"
local tileFontRev = 0

local TILE_PALETTE_FR = {
bgIcon = Color(23, 29, 35, 255),
bgNoIcon = Color(32, 43, 53, 255),
bgNoIconHover = Color(41, 57, 71, 255),
borderNoIcon = Color(83, 102, 116, 255),
gradTop = Color(16, 20, 25, 0),
gradBot = Color(16, 20, 25, 250),
text = Color(242, 246, 249, 255),
cube = Color(175, 191, 204, 166),
accent = Color(85, 173, 255, 255),
pressedVeil = Color(85, 173, 255, 46),
hoverWash = Color(255, 255, 255, 16),
}

local TILE_PALETTE_RU = {
bgIcon = Color(24, 31, 21, 255),
bgNoIcon = Color(37, 47, 32, 255),
bgNoIconHover = Color(50, 62, 41, 255),
borderNoIcon = Color(89, 103, 78, 255),
gradTop = Color(17, 21, 16, 0),
gradBot = Color(17, 21, 16, 250),
text = Color(244, 247, 241, 255),
cube = Color(185, 196, 177, 166),
accent = Color(196, 223, 153, 255),
pressedVeil = Color(196, 223, 153, 46),
hoverWash = Color(255, 255, 255, 16),
}

local IGNORED_CONTROL_NAMES = {
ContentIcon = true,
DButton = true,
PostProcessIcon = true,
}

local INVALID_MATERIAL_NAMES = {
[""] = true,
["___error"] = true,
["error"] = true,
["vgui/null"] = true,
}

local SPLIT_DELIMITERS = {
[95] = true,
[45] = true,
[47] = true,
}

local function getTilePalette()
local palettes = ParadoxMRP and ParadoxMRP.Palettes
if palettes and isfunction(palettes.GetActiveID) and palettes.GetActiveID() == "green" then
return TILE_PALETTE_RU
end

return TILE_PALETTE_FR
end

local function rebuildTileFonts()
tileFontRev = tileFontRev + 1
if not (surface and surface.CreateFont) then return end

local isWin = not (system and system.IsWindows) or system.IsWindows()
local family = isWin and "Barlow Condensed SemiBold" or "BarlowCondensed-SemiBold.ttf"
local defs = {
{ TILE_FONT_16, 16 },
{ TILE_FONT_14, 14 },
{ TILE_FONT_13, 13 },
}

for i = 1, #defs do
local spec = defs[i]
surface.CreateFont(spec[1], {
font = family,
size = math.max(10, UI.Scale(spec[2] * SCALE_BARLOW)),
weight = 600,
extended = true,
antialias = true,
})
end
end

rebuildTileFonts()

local function resolveTileLabel(panel)
local nice = panel.m_NiceName
if isstring(nice) and nice ~= "" then return nice end

local lbl = panel.Label
if IsValid(lbl) and isfunction(lbl.GetText) then
local txt = lbl:GetText()
if isstring(txt) and txt ~= "" then return txt end
end

if isfunction(panel.GetName) then
local name = panel:GetName()
if isstring(name) and name ~= "" and not IGNORED_CONTROL_NAMES[name] then
return name
end
end

local spawnName = panel.m_SpawnName
if isstring(spawnName) and spawnName ~= "" then return spawnName end

if isfunction(panel.GetSpawnName) then
local fallback = panel:GetSpawnName()
if isstring(fallback) and fallback ~= "" then return fallback end
end

return ""
end

local function utf8StepForward(str, pos)
local b = string.byte(str, pos)
if not b then return pos end
if b < 128 then return pos + 1 end
if b < 224 then return pos + 2 end
if b < 240 then return pos + 3 end

return pos + 4
end

local function findPreferredSplit(str, bestEnd)
local minBreak = math.floor(bestEnd * 0.45)
for i = bestEnd, minBreak, -1 do
if SPLIT_DELIMITERS[string.byte(str, i)] then
return i
end
end

return bestEnd
end

local function fitUtf8Prefix(str, maxW, suffix)
local len = #str
if len == 0 then return suffix end

local bestEnd = 0
local pos = 1
while pos <= len do
local nextPos = utf8StepForward(str, pos)
local chunk = string.sub(str, 1, nextPos - 1)
local candidate = suffix ~= "" and (chunk .. suffix) or chunk
local tw = surface.GetTextSize(candidate)
if tw <= maxW then
bestEnd = nextPos - 1
pos = nextPos
else
break
end
end

if bestEnd == 0 then
if suffix ~= "" then return suffix end
local firstNext = utf8StepForward(str, 1)

return string.sub(str, 1, firstNext - 1)
end

if suffix == "" and bestEnd < len then
bestEnd = findPreferredSplit(str, bestEnd)
end

local trimmed = string.sub(str, 1, bestEnd)
if suffix ~= "" then
trimmed = string.gsub(trimmed, "%s+$", "")

return trimmed .. suffix
end

return trimmed
end

local function appendOversizedWord(word, maxW, maxLines, allowTruncate, outLines, count)
local rem = word
while #rem > 0 do
local tw = surface.GetTextSize(rem)
if tw <= maxW then
return rem, count, false
end

if count + 1 >= maxLines then
if allowTruncate then
count = count + 1
outLines[count] = fitUtf8Prefix(rem, maxW, ELLIPSIS)
end

return "", count, true
end

local piece = fitUtf8Prefix(rem, maxW, "")
count = count + 1
outLines[count] = piece
rem = string.sub(rem, #piece + 1)
end

return "", count, false
end

local function commitWord(word, maxW, maxLines, allowTruncate, outLines, count, cur)
if cur == "" then
return appendOversizedWord(word, maxW, maxLines, allowTruncate, outLines, count)
end

local candidate = cur .. " " .. word
if surface.GetTextSize(candidate) <= maxW then
return candidate, count, false
end

if count + 1 >= maxLines then
if allowTruncate then
count = count + 1
outLines[count] = fitUtf8Prefix(candidate, maxW, ELLIPSIS)
end

return "", count, true
end

count = count + 1
outLines[count] = cur

return appendOversizedWord(word, maxW, maxLines, allowTruncate, outLines, count)
end

local function wrapLinesForFont(text, font, maxW, maxLines, outLines, allowTruncate)
surface.SetFont(font)
local count = 0
local cur = ""
local overflow = false

for word in string.gmatch(text, "%S+") do
cur, count, overflow = commitWord(word, maxW, maxLines, allowTruncate, outLines, count, cur)
if overflow then break end
end

if not overflow and cur ~= "" then
count = count + 1
outLines[count] = cur
end

for i = count + 1, #outLines do
outLines[i] = nil
end

return count, overflow
end

local function computeLinePositions(cache, font, w, blockTop, lineStep, count)
surface.SetFont(font)
local lines = cache.lines
local lineX = cache.lineX
local lineY = cache.lineY
for i = 1, count do
local tw, th = surface.GetTextSize(lines[i])
lineX[i] = math.floor((w - tw) * 0.5 + 0.5)
lineY[i] = math.floor(blockTop + (i - 0.5) * lineStep - th * 0.5 + 0.5)
end

for i = count + 1, #lineX do
lineX[i] = nil
lineY[i] = nil
end
end

local function updateTileLabelLayout(cache, rawLabel, w, h, hasIcon)
cache.rawLabel = rawLabel
cache.w = w
cache.h = h
cache.hasIcon = hasIcon
cache.fontRev = tileFontRev

local large = w > UI.Scale(100)
local maxW = math.max(w - UI.Scale(12), 16)
cache.cubeSize = UI.Scale(large and 28 or 24)
cache.cubeY = math.floor(h * (large and 12 / 112 or 10 / 96))

local cleaned = string.gsub(string.gsub(rawLabel, "^%s+", ""), "%s+$", "")
cleaned = string.gsub(cleaned, "%s+", " ")
if cleaned == "" then
cache.lineCount = 0
cache.showCube = not hasIcon
cache.font = large and TILE_FONT_16 or TILE_FONT_14

return
end

local primaryPx = large and 16 or 14
local primaryFont = large and TILE_FONT_16 or TILE_FONT_14

if hasIcon then
local lineStep = math.max(UI.Scale(primaryPx * 1.08), 10)
local count = wrapLinesForFont(cleaned, primaryFont, maxW, 2, cache.lines, true)
local padBottom = math.max(UI.Scale(large and 6 or 5), 3)
local blockTop = h - padBottom - count * lineStep
cache.showCube = false
cache.font = primaryFont
cache.lineCount = count
computeLinePositions(cache, primaryFont, w, blockTop, lineStep, count)

return
end

local compactPx = large and 14 or 13
local compactFont = large and TILE_FONT_14 or TILE_FONT_13
local font = primaryFont
local designPx = primaryPx
local showCube = true

local count, overflow = wrapLinesForFont(cleaned, primaryFont, maxW, 3, cache.lines, false)
if overflow then
font = compactFont
designPx = compactPx
count, overflow = wrapLinesForFont(cleaned, compactFont, maxW, 3, cache.lines, false)
end

local lineStep = math.max(UI.Scale(designPx * 1.08), 10)
local zoneTop, zoneBot
if overflow then
showCube = false
local padY = UI.Scale(8)
zoneTop = padY
zoneBot = math.max(h - padY, zoneTop + 1)
local maxFullLines = math.max(1, math.floor((zoneBot - zoneTop) / lineStep))
count = wrapLinesForFont(cleaned, compactFont, maxW, maxFullLines, cache.lines, true)
else
zoneTop = math.floor(h * (large and 48 / 112 or 40 / 96))
zoneBot = math.floor(h * (large and 102 / 112 or 88 / 96))
end

local blockTop = zoneTop + (zoneBot - zoneTop - count * lineStep) * 0.5
cache.showCube = showCube
cache.font = font
cache.lineCount = count
computeLinePositions(cache, font, w, blockTop, lineStep, count)
end

local function extractMaterialDimensions(mat, img)
local iw = img and tonumber(img.ActualWidth) or 0
local ih = img and tonumber(img.ActualHeight) or 0

if (iw <= 0 or ih <= 0) and isfunction(mat.Width) and isfunction(mat.Height) then
iw = mat:Width() or 0
ih = mat:Height() or 0
end

if (iw <= 0 or ih <= 0) and isfunction(mat.GetTexture) then
local tex = mat:GetTexture("$basetexture")
if tex then
iw = isfunction(tex.Width) and tex:Width() or iw
ih = isfunction(tex.Height) and tex:Height() or ih
end
end

return iw, ih
end

local function validateTileMaterial(mat, img, requestedName)
if not mat then return false, 0, 0 end
if isfunction(mat.IsError) and mat:IsError() then return false, 0, 0 end

local matName = isfunction(mat.GetName) and mat:GetName() or ""
local lowerName = string.lower(matName)
if INVALID_MATERIAL_NAMES[lowerName] then return false, 0, 0 end

if lowerName == "entities/default.png" then
local reqLower = isstring(requestedName) and string.lower(requestedName) or ""
if reqLower ~= "entities/default.png" then return false, 0, 0 end
end

local iw, ih = extractMaterialDimensions(mat, img)
if iw <= 0 or ih <= 0 then return false, 0, 0 end

return true, iw, ih
end

local function getDImageSourceName(img)
if isstring(img.m_strMatName) and img.m_strMatName ~= "" then return img.m_strMatName end
if isstring(img.ImageName) and img.ImageName ~= "" then return img.ImageName end
if isfunction(img.GetImage) then
local path = img:GetImage()
if isstring(path) and path ~= "" then return path end
end

return nil
end

local function resolveValidTileMaterial(panel, cache)
local pending = panel.paradoxPendingMaterial ~= nil
local img = panel.Image
if pending or not IsValid(img) then
cache.matChecked = true
cache.matPending = pending
cache.matRef = nil
cache.matResolved = nil
cache.matValid = false
cache.iw = 0
cache.ih = 0

return nil, 0, 0
end

local imgName = getDImageSourceName(img)
local unloaded = isfunction(img.Unloaded) and img:Unloaded() == true
local loadKey = imgName or (unloaded and true or nil)
if isfunction(img.LoadMaterial) and loadKey ~= nil and loadKey ~= cache.loadedImgName then
cache.loadedImgName = loadKey
img:LoadMaterial()
end

local mat = isfunction(img.GetMaterial) and img:GetMaterial() or nil
local reqName = panel.m_MaterialName
local actualW = img.ActualWidth
local actualH = img.ActualHeight

if cache.matChecked and not cache.matPending and cache.matRef == mat
and cache.matReq == reqName and cache.matImgName == imgName
and cache.matActualW == actualW and cache.matActualH == actualH then
if cache.matValid then return cache.matResolved, cache.iw, cache.ih end

return nil, 0, 0
end

local resolvedMat = mat
if not resolvedMat and isfunction(img.GetImage) then
local imgPath = img:GetImage()
if isstring(imgPath) and imgPath ~= "" and isfunction(Material) then
resolvedMat = Material(imgPath)
end
end

local ok, iw, ih = validateTileMaterial(resolvedMat, img, reqName)
cache.matChecked = true
cache.matPending = false
cache.matRef = mat
cache.matResolved = ok and resolvedMat or nil
cache.matReq = reqName
cache.matImgName = imgName
cache.matActualW = actualW
cache.matActualH = actualH
cache.matValid = ok
cache.iw = iw
cache.ih = ih

if ok then return resolvedMat, iw, ih end

return nil, 0, 0
end

local function drawTileLines(cache, textColor)
local count = cache.lineCount
if count <= 0 then return end

surface.SetFont(cache.font)
surface.SetTextColor(textColor)
local lines = cache.lines
local lineX = cache.lineX
local lineY = cache.lineY
for i = 1, count do
surface.SetTextPos(lineX[i], lineY[i])
surface.DrawText(lines[i])
end
end

local function drawTileBadges(panel, w)
if panel.ScanForNPCWeapons then panel:ScanForNPCWeapons() end

local inset = UI.Scale(6)
local iconSize = UI.Scale(16)
if panel.GetAdminOnly and panel:GetAdminOnly() then
UI.Icon("shield", inset, inset, iconSize, C.gold)
end

if panel.GetIsNPCWeapon and panel:GetIsNPCWeapon() then
UI.Icon("gun", w - inset - iconSize, inset, iconSize, C.text)
end
end

local function paintContentTile(self, w, h)
local cache = self._mrpLabelCache
local mat, iw, ih = resolveValidTileMaterial(self, cache)
local hasIcon = mat ~= nil
local rawLabel = resolveTileLabel(self)

if cache.rawLabel ~= rawLabel or cache.w ~= w or cache.h ~= h
or cache.hasIcon ~= hasIcon or cache.fontRev ~= tileFontRev then
updateTileLabelLayout(cache, rawLabel, w, h, hasIcon)
end

local pal = getTilePalette()
local hovered = self:IsHovered() or (isfunction(self.IsChildHovered) and self:IsChildHovered())
local down = isfunction(self.IsDown) and self:IsDown()
local selected = (isfunction(self.IsSelected) and self:IsSelected())
or (isfunction(self.HasFocus) and self:HasFocus())
or (isfunction(self.Enabled) and self:Enabled())

if hasIcon then
R.Rect(0, 0, w, h, 0, pal.bgIcon)
local pad = UI.Scale(4)
local boxW = math.max(w - pad * 2, 1)
local boxH = math.max(h - math.max(UI.Scale(20), math.floor(h * 0.25)), 1)
local scale = math.min(boxW / iw, boxH / ih, 2)
local dw, dh = iw * scale, ih * scale
local dx = math.floor((w - dw) * 0.5)
local dy = math.floor(pad + (boxH - dh) * 0.5)
R.Texture(dx, dy, dw, dh, 0, color_white, mat)

local gradY = math.floor(h * 0.5)
R.Gradient(0, gradY, w, h - gradY, 0, pal.gradTop, pal.gradBot, true, self)
if down then
R.Rect(0, 0, w, h, 0, pal.pressedVeil)
elseif hovered then
R.Rect(0, 0, w, h, 0, pal.hoverWash)
end
else
R.Rect(0, 0, w, h, 0, hovered and pal.bgNoIconHover or pal.bgNoIcon)
if down then R.Rect(0, 0, w, h, 0, pal.pressedVeil) end

if cache.showCube then
UI.Icon("box", math.floor((w - cache.cubeSize) * 0.5), cache.cubeY, cache.cubeSize, pal.cube)
end
end

drawTileLines(cache, pal.text)
drawTileBadges(self, w)

if selected then
R.Outline(0, 0, w, h, 0, pal.accent, 1)
elseif hovered then
R.Outline(0, 0, w, h, 0, pal.accent, 1)
elseif not hasIcon then
R.Outline(0, 0, w, h, 0, pal.borderNoIcon, 1)
end

return true
end

local function hideContentChildren(panel)
if IsValid(panel.Image) then
panel.Image:SetVisible(false)
panel.Image:SetMouseInputEnabled(false)
end

if IsValid(panel.Label) then
panel.Label:SetVisible(false)
panel.Label:SetMouseInputEnabled(false)
end
end

local function wrapContentTileMethods(panel)
if panel._mrpTileWrapped then return end
panel._mrpTileWrapped = true

if isfunction(panel.SetName) then
local rawSetName = panel.SetName
panel.SetName = function(self, name)
rawSetName(self, name)
hideContentChildren(self)
if istable(self._mrpLabelCache) then
self._mrpLabelCache.rawLabel = nil
end
end
end

if isfunction(panel.SetSpawnName) then
local rawSetSpawnName = panel.SetSpawnName
panel.SetSpawnName = function(self, name)
rawSetSpawnName(self, name)
if istable(self._mrpLabelCache) then
self._mrpLabelCache.rawLabel = nil
end

if isfunction(self.SetTooltip) and (not isstring(self.m_NiceName) or self.m_NiceName == "")
and isstring(name) and name ~= "" then
self:SetTooltip(name)
end
end
end

if isfunction(panel.SetMaterial) then
local rawSetMaterial = panel.SetMaterial
panel.SetMaterial = function(self, name)
rawSetMaterial(self, name)
hideContentChildren(self)
if istable(self._mrpLabelCache) then
self._mrpLabelCache.matChecked = false
self._mrpLabelCache.loadedImgName = nil
end
end
end
end

local function sourceSize(panel)
local size, display = panel.paradoxSpawnOriginalSize, panel.paradoxSpawnTileSize
local w, h = panel:GetSize()
if display and (w ~= display[1] or h ~= display[2]) then return { w, h } end

return size or { w, h }
end

local function resizeTile(panel, deferLayout)
local original = sourceSize(panel)
panel.paradoxSpawnOriginalSize = original
local compact = IsValid(g_SpawnMenu) and g_SpawnMenu.paradoxCompact
local defaultSize = compact and 92 or 104
local default = panel.ClassName ~= "SpawnIcon" or (original[1] == 64 and original[2] == 64)
panel.paradoxSpawnTileSize = {
UI.Scale(default and defaultSize or original[1]),
UI.Scale(default and defaultSize or original[2]),
}
panel:SetSize(unpack(panel.paradoxSpawnTileSize))
panel:InvalidateLayout()
if deferLayout then return end

local parent = panel:GetParent()
if IsValid(parent) and parent.ClassName == "DTileLayout" then parent:Layout() end
end

local function tileOverlay(self, x, y, w, h)
local selected = self:IsSelected() or (self.Enabled and self:Enabled())
local hovered = self:IsHovered() or self:IsChildHovered()
local down = self:IsDown()

if not (selected or hovered or down) then return end

if down then
R.Rect(x, y, w, h, 0, C.pressed)
elseif selected then
R.Rect(x, y, w, h, 0, C.selected)
end

R.Outline(x, y, w, h, 0, (selected or hovered) and C.gold or C.border, 1)
end

local function tileLayout(self, w, h)
if self.ClassName == "SpawnIcon" then
local image = self.Icon or self.Image
if IsValid(image) then
local inset = UI.Scale(6)
image:SetPos(inset, inset)
image:SetSize(math.max(w - inset * 2, 1), math.max(h - inset * 2, 1))
end
else
hideContentChildren(self)
end

if IsValid(self.checkbox) then
self.checkbox:SetSize(UI.Scale(20), UI.Scale(20))
self.checkbox:SetPos(w - UI.Scale(28), UI.Scale(8))
end
end

local function styleTile(panel, deferLayout)
tiles[panel] = true
resizeTile(panel, deferLayout)
panel.PerformLayout = tileLayout
if panel.ClassName == "SpawnIcon" then
panel.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.canvas)
R.Outline(0, 0, w, h, 0, C.border, 1)
end
panel.PaintOver = function(self, w, h)
tileOverlay(self, 0, 0, w, h)
end
local serialize, copy = panel.ToTable, panel.Copy
panel.ToTable = function(self, data)
serialize(self, data)
local size = sourceSize(self)
local entry = istable(data) and data[#data] or nil
if not istable(entry) then return end
entry.wide = size[1] ~= 64 and size[1] or nil
entry.tall = size[2] ~= 64 and size[2] or nil
end
panel.Copy = function(self)
local result = copy(self)
result.paradoxSpawnOriginalSize = table.Copy(sourceSize(self))

return result
end
else
panel._mrpLabelCache = panel._mrpLabelCache or { lines = {}, lineX = {}, lineY = {}, lineCount = 0 }
panel._mrpLabelCache.rawLabel = nil
panel._mrpLabelCache.matChecked = false
panel.PaintOver = paintNothing
panel.Paint = paintContentTile
if IsValid(panel.Image) then panel.Image:SetKeepAspect(false) end
hideContentChildren(panel)
wrapContentTileMethods(panel)
local fullLabel = resolveTileLabel(panel)
if isfunction(panel.SetTooltip) and fullLabel ~= "" and not isstring(panel.m_strTooltipText) then
panel:SetTooltip(fullLabel)
end
end

panel:InvalidateLayout(true)
end

local function placeTile(child, x, y, row, width, gap)
local w, h = child:GetSize()
if child.OwnLine then
if x > 0 then y = y + row + gap end
child:SetPos(0, y)
child:SetWide(width)

return 0, y + h + gap, 0
end

if x > 0 and x + w > width then
x, y, row = 0, y + row + gap, 0
end

child:SetPos(x, y)

return x + w + gap, y, math.max(row, h)
end

local function layoutTiles(self)
local x, y, row = 0, 0, 0
local width = self:GetWide()
local gap = UI.Scale(IsValid(g_SpawnMenu) and g_SpawnMenu.paradoxCompact and 12 or 16)
for _, child in ipairs(self:GetChildren()) do
if child:IsVisible() then
x, y, row = placeTile(child, x, y, row, width, gap)
end
end
end

local function styleContainer(panel)
containers[panel] = true
panel:SetPaintBackground(false)
panel.IconList.LayoutTiles = layoutTiles
panel.IconList:SetMinHeight(1)
panel.PerformLayout = function(self, w, h)
vgui.GetControlTable("DScrollPanel").PerformLayout(self, w, h)
self.IconList:SetMinHeight(1)
end
UI.Style(panel.VBar)
panel.VBar:SetWide(UI.Scale(16))
panel.VBar:DockMargin(0, UI.Scale(12), 0, UI.Scale(16))
panel.IconList:Layout()
end

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP.SpawnContent", function()
rebuildTileFonts()
for panel in pairs(tiles) do if IsValid(panel) then resizeTile(panel, true) end end
for panel in pairs(containers) do
if IsValid(panel) then
panel.VBar:SetWide(UI.Scale(16))
panel.IconList:Layout()
panel:InvalidateLayout()
end
end
end)

hook.Add("OnScreenSizeChanged", "ParadoxMRP.SpawnContentFonts", rebuildTileFonts)

local function paintTreeLabel(self, w, h)
local selected = self.m_bSelected or self:IsSelected()
local hovered = self:IsHovered()

if selected then
R.Rect(0, 0, w, h, 0, C.selected)
R.Outline(0, 0, w, h, 0, C.gold, 1)
elseif hovered then
R.Rect(0, 0, w, h, 0, C.hover)
end

local fg = selected and C.white or (hovered and C.text or C.muted)
self:SetTextStyleColor(fg)
self:UpdateFGColor()
end

local function styleTreeNode(panel)
panel.paradoxSpawnTreeNode = true
panel.Label:SetZPos(0)
panel.Expander:SetZPos(1)
panel.Icon:SetZPos(1)
panel.Label:SetFont(UI.GetFont("body14"))
panel.Label.Paint = paintTreeLabel
local layout = panel.PerformLayout
panel.PerformLayout = function(self, ...)
layout(self, ...)
if self:IsRootNode() or self.animSlide:Active() then return end
local line, icon = self:GetLineHeight(), UI.Scale(16)
self.Expander:SetSize(icon, icon)
self.Expander:SetPos(UI.Scale(8), math.floor((line - icon) / 2))
self.Icon:SetSize(icon, icon)
self.Icon:SetPos(UI.Scale(32), math.floor((line - icon) / 2))
self.Label:SetFont(UI.GetFont("body14"))
self.Label:SetTextInset(UI.Scale(56), 0)
self.Label:SetTooltip(self:GetText())
if IsValid(self.ChildNodes) and self.ChildNodes:IsVisible() then
self.ChildNodes:StretchToParent(self:GetIndentSize(), line, 0, 0)
end
end
panel.Paint = paintNothing
panel.Icon.Paint = function(self, w, h)
local node = self:GetParent()
local selected = node.Label.m_bSelected or node.Label:IsSelected()
UI.Icon("folder", 0, 0, math.min(w, h), selected and C.gold or C.muted)
end
end

local function styleSpawnlistEditor(nav)
local editor = nav.Toolbox
if not IsValid(editor) then return end
local toggle, tree = editor.ToggleButton, nav.Tree
editor.Think, toggle.Think = paintNothing, paintNothing
editor:SetZPos(1)
toggle:SetZPos(2)
toggle:Dock(BOTTOM)
toggle:SetIcon(nil)
editor.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.input)
R.Outline(0, 0, w, h, 0, C.border, 1)
end
local function setOpened(self, opened)
self.m_bOpened = opened
self:SetVisible(opened)
toggle:SetText(opened and "Fermer l'éditeur" or "Éditer la spawnlist")
nav:InvalidateLayout()
end
local onSelected = tree.OnNodeSelected
editor.Open = function(self)
local node = tree:GetSelectedItem()
if self.m_bOpened or not IsValid(node) or not node.CustomSpawnlist then return end
if isfunction(onSelected) then onSelected(tree, node) end
setOpened(self, true)
end
editor.Close = function(self) setOpened(self, false) end
local function updateToggle(node)
local editable = IsValid(node) and node.CustomSpawnlist == true
toggle:SetEnabled(editable)
if not editable and editor.m_bOpened then editor:Close() end
end
tree.OnNodeSelected = function(self, node)
if isfunction(onSelected) then onSelected(self, node) end
updateToggle(node)
end
editor:Close()
updateToggle(tree:GetSelectedItem())
end

local function styleNpcOptions(nav)
local options = nav.Options
if not IsValid(options) or options.paradoxNpcOptions then return end
options.paradoxNpcOptions = true
local toggle = options.ToggleButton

options.Think = paintNothing
if options.Stop then options:Stop() end
options:SetZPos(1)
options:Dock(BOTTOM)
options:DockMargin(0, UI.Scale(8), 0, 0)
options:DockPadding(UI.Scale(12), UI.Scale(10), UI.Scale(12), UI.Scale(12))
options.PerformLayout = paintNothing
options.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.canvas)
R.Outline(0, 0, w, h, 0, C.border, 1)
end
for _, child in ipairs(options:GetChildren()) do
if child.ClassName == "DCheckBoxLabel" then
UI.Style(child)
if child.SetDark then child:SetDark(false) end
child:DockMargin(0, 0, 0, UI.Scale(2))
elseif child.ClassName == "DComboBox" then
UI.Style(child)
child:SetTall(UI.Scale(34))
child:DockMargin(0, UI.Scale(4), 0, 0)
elseif child.ClassName == "DLabel" then
UI.Style(child)
if child.SetDark then child:SetDark(false) end
child:SetFont(UI.GetFont("meta12"))
child:SetTextColor(C.muted)
child:SetTall(UI.Scale(18))
child:DockMargin(0, UI.Scale(6), 0, 0)
end
end
if IsValid(toggle) then
toggle.Think = paintNothing
toggle:SetZPos(2)
toggle:Dock(BOTTOM)
toggle:SetIcon(nil)
toggle:SetTall(UI.Scale(34))
toggle:DockMargin(0, UI.Scale(8), 0, 0)
end
local function setOpened(self, opened)
if self.Stop then self:Stop() end
self.m_bOpened = opened
self:SetVisible(opened)
self:SetTall(opened and UI.Scale(226) or 0)
if IsValid(toggle) then
toggle:SetText(opened and "Masquer les options" or "Options PNJ")
end
nav:InvalidateLayout(true)
end
options.Open = function(self) setOpened(self, true) end
options.Close = function(self) setOpened(self, false) end
options.Toggle = function(self) setOpened(self, not self.m_bOpened) end
setOpened(options, options.m_bOpened ~= false)
end

local leafControls = {
DButton = true, DImageButton = true, DTextEntry = true,
DCheckBox = true, DCheckBoxLabel = true, DComboBox = true, DLabel = true,
}
local function searchButtonPaint(self, w, h)
local entry = self:GetParent()
local focused = IsValid(entry) and isfunction(entry.HasFocus) and entry:HasFocus()
local size = UI.Scale(18)
UI.Icon("search", (w - size) / 2, (h - size) / 2, size, focused and C.gold or C.muted)
end

local pendingVisitParents = {}
local pendingVisitChildren = {}
local pendingVisitScheduled = false
local dirtyTileLayouts = {}
local visit

local function flushPendingVisits()
pendingVisitScheduled = false
local count = #pendingVisitChildren
if count == 0 then return end

local parents = pendingVisitParents
local children = pendingVisitChildren
pendingVisitParents = {}
pendingVisitChildren = {}

local layoutCount = 0
for i = 1, count do
local parent = parents[i]
local child = children[i]
if IsValid(parent) and IsValid(child) and child:HasParent(parent) then
visit(child, true)
local owner = child:GetParent()
if IsValid(owner) and owner.ClassName == "DTileLayout" and not dirtyTileLayouts[owner] then
dirtyTileLayouts[owner] = true
layoutCount = layoutCount + 1
dirtyTileLayouts[layoutCount] = owner
end
end
end
for i = 1, layoutCount do
local layoutPanel = dirtyTileLayouts[i]
dirtyTileLayouts[i] = nil
dirtyTileLayouts[layoutPanel] = nil
if IsValid(layoutPanel) then
layoutPanel:Layout()
end
end
end

local function scheduleVisit(parent, child)
local nextIndex = #pendingVisitChildren + 1
pendingVisitParents[nextIndex] = parent
pendingVisitChildren[nextIndex] = child
if not pendingVisitScheduled then
pendingVisitScheduled = true
timer.Simple(0, flushPendingVisits)
end
end

visit = function(panel, deferLayout)
if not IsValid(panel) or panel.paradoxSpawnContent then return end
panel.paradoxSpawnContent = true
panel:SetSkin(UI.GetSkinName())
local class = panel.ClassName
if class == "SpawnIcon" or class == "ContentIcon" or class == "PostProcessIcon" then
styleTile(panel, deferLayout)
elseif class == "ContentContainer" then
styleContainer(panel)
elseif class == "ContentHeader" then
panel:SetFont(UI.GetFont("title"))
panel:SetExpensiveShadow(0, color_black)
panel.SizeToContents = function(self)
self:SetSize(math.max(IsValid(self:GetParent()) and self:GetParent():GetWide() or 64, 1), UI.Scale(32))
end
elseif class == "DTree" then
if panel.paradoxSpawnTree then panel.paradoxCanvasPadding = 0 end
UI.Style(panel)
panel.paradoxClipRadius = 0
panel:SetPaintBackground(false)
if panel.paradoxSpawnTree then
panel:SetIndentSize(UI.Scale(16))
local layout = panel.PerformLayout
panel.PerformLayout = function(self, ...)
self:SetIndentSize(UI.Scale(16))
self:SetLineHeight(UI.Scale(38))
return layout(self, ...)
end
end
elseif class == "DTree_Node" then
local root = panel.GetRoot and panel:GetRoot() or nil
if IsValid(root) and root.paradoxSpawnTree then
styleTreeNode(panel)
end
elseif class == "DIconBrowser" then
panel.paradoxCanvasPadding, panel.paradoxClipRadius = 0, 0
panel:SetPaintBackground(false)
UI.Style(panel, "DScrollPanel")
return
elseif leafControls[class] then
UI.Style(panel)
end
local added = panel.OnChildAdded
panel.OnChildAdded = function(self, child)
if added then added(self, child) end
scheduleVisit(self, child)
end
for _, child in ipairs(panel:GetChildren()) do visit(child, deferLayout) end
end

function UI.StyleSpawnContent(panel)
if not IsValid(panel) or panel.paradoxSpawnLayout then return end
panel.paradoxSpawnLayout = true
if panel.ClassName == "DHTML" then UI.StyleSpawnBrowser(panel) end
local nav = panel.ContentNavBar
local props = IsValid(panel.OldSpawnlists)
if props and IsValid(nav) then
nav.Tree.paradoxSpawnTree = true
styleSpawnlistEditor(nav)
end
if IsValid(nav) and IsValid(nav.Options) then
styleNpcOptions(nav)
end
if IsValid(nav) and IsValid(nav.Search) then
for _, button in ipairs(nav.Search.Search:GetChildren()) do
if button.ClassName == "DImageButton" then
button.Paint = searchButtonPaint
button:SetImageVisible(false)
end
end
end
visit(panel)
if not IsValid(panel.ContentNavBar) then return end
local divider = panel.HorizontalDivider
divider:SetLeft(nil)
divider:SetRight(nil)
divider:SetVisible(false)
nav:SetParent(panel)
nav:Dock(NODOCK)
nav.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.surface)
R.Outline(0, 0, w, h, 0, C.border, 1)
end
nav:DockPadding(UI.Scale(8), UI.Scale(8), UI.Scale(8), UI.Scale(8))
local search = nav.Search
if IsValid(search) then
search:SetParent(panel)
search:Dock(NODOCK)
local entry = search.Search
entry:Dock(NODOCK)
local frame = UI.TextEntry(search, entry)
frame:Dock(FILL)
frame.Paint = function(self, w, h)
local focused = IsValid(self.Entry) and isfunction(self.Entry.HasFocus) and self.Entry:HasFocus()
local rad = UI.Scale(2)
R.Rect(0, 0, w, h, rad, C.input)
R.Outline(0, 0, w, h, rad, focused and C.gold or C.border, 1)
end
search.paradoxEntryFrame = frame
for _, button in ipairs(entry:GetChildren()) do
if button.ClassName == "DImageButton" then
button:SetImageVisible(false)
button:SetWide(UI.Scale(24))
end
end
end
local switch = panel.SwitchPanel
panel.SwitchPanel = function(self, contents)
switch(self, contents)
divider:SetRight(nil)
if IsValid(contents) then
contents:SetParent(self)
contents:Dock(NODOCK)
visit(contents)
end
self:InvalidateLayout(true)
end
panel.OnSizeChanged = function(self) self:InvalidateLayout() end
panel.Paint = function(self, w, h)
local left, gap = self.paradoxNavWidth or UI.Scale(props and 248 or 224), self.paradoxGap or UI.Scale(20)
local x = left + gap
R.Rect(x, 0, w - x, h, 0, C.surface)
R.Outline(x, 0, w - x, h, 0, C.border, 1)
end
panel.PerformLayout = function(self, w, h)
local compact = IsValid(g_SpawnMenu) and g_SpawnMenu.paradoxCompact
local left = UI.Scale(props and (compact and 184 or 248) or (compact and 176 or 224))
if props then left = math.min(left, math.max(math.floor(w * 0.34), 1)) end
local gap, inset = UI.Scale(compact and 16 or 20), UI.Scale(16)
self.paradoxNavWidth, self.paradoxGap = left, gap
nav:SetPos(0, 0)
nav:SetSize(left, h)
if props and IsValid(nav.Toolbox) then
local editor = nav.Toolbox
editor:SetTall(math.min(UI.Scale(240), math.floor(h * 0.55)))
editor.ToggleButton:SetTall(UI.Scale(36))
editor.ToggleButton:DockMargin(0, UI.Scale(8), 0, 0)
end
if IsValid(nav.Options) then
local options = nav.Options
if not options.paradoxNpcOptions then styleNpcOptions(nav) end
options:SetTall(options.m_bOpened and math.min(UI.Scale(226), math.floor(h * 0.55)) or 0)
if IsValid(options.ToggleButton) then
options.ToggleButton:SetTall(UI.Scale(34))
options.ToggleButton:DockMargin(0, UI.Scale(8), 0, 0)
end
end
local x, width, top = left + gap + inset, w - left - gap - inset * 2, inset
if IsValid(search) then
search:SetPos(x, inset)
search:SetSize(width, UI.Scale(44))
top = UI.Scale(76)
end
local contents = self.SelectedPanel
if IsValid(contents) then
contents:SetPos(x, top)
contents:SetSize(width, math.max(h - top - inset, 1))
end
end
if IsValid(panel.SelectedPanel) then panel:SwitchPanel(panel.SelectedPanel) end
panel:InvalidateLayout(true)
end

