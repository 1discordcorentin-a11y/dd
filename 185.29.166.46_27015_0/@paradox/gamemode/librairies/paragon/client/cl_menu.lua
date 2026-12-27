-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/client/cl_menu.lua
local UI, Controls = Paradox.UI, Paragon.Controls

local function S(v)
local activeUI = Paradox and Paradox.UI or UI

if activeUI and isfunction(activeUI.Scale) then return activeUI.Scale(v) end

return math.floor(v + 0.5)
end
local makeColor = Color or function(r, g, b, a) return {r = r, g = g, b = b, a = a or 255} end
local G = Controls.Palette or {
window = makeColor(24, 26, 29, 240),
sidebar = makeColor(16, 17, 19, 255),
content = makeColor(26, 28, 31, 255),
panel = makeColor(33, 36, 40, 255),
input = makeColor(20, 22, 24, 245),
pillBg = makeColor(38, 41, 46, 255),
accent = makeColor(209, 210, 208, 255),
selectedBg = makeColor(46, 50, 56, 235),
selectedBorder = makeColor(122, 126, 132, 165),
hoverBg = makeColor(255, 255, 255, 12),
pressedBg = makeColor(0, 0, 0, 56),
border = makeColor(235, 240, 255, 22),
divider = makeColor(255, 255, 255, 16),
text = makeColor(241, 240, 234, 255),
muted = makeColor(166, 169, 174, 255),
dim = makeColor(118, 122, 128, 255),
transparent = makeColor(0, 0, 0, 0),
}

local window
local pages, order = {}, {}
local ESCAPE_HOOK = "Paragon:MenuEscapeGuard"
local ESCAPE_SUPPRESS_SEC = 0.20
local escWasDown = false
local wasGameUIOpen = false
local standaloneWasOpen = false
local escSuppressUntil = 0
local escHandledFrame = -1

local function hasOpenStandalonePage()
for i = 1, #order do
local page = pages[order[i]]

if page and isfunction(page.isOpen) and page.isOpen() == true then
return true
end
end

return false
end

local function nowSec()
if isfunction(SysTime) then return SysTime() end

if isfunction(CurTime) then return CurTime() end

return 0
end

local function currentFrame()
return isfunction(FrameNumber) and FrameNumber() or -1
end

local function detachMenuEscapeHook()
if hook and isfunction(hook.Remove) then hook.Remove("PreRender", ESCAPE_HOOK) end

escWasDown = false
wasGameUIOpen = false
standaloneWasOpen = false
escSuppressUntil = 0
escHandledFrame = -1
end

local function handleMenuEscape(frame)
local frameNum = currentFrame()
local now = nowSec()

if hasOpenStandalonePage() then
standaloneWasOpen = true
escWasDown = true
escHandledFrame = frameNum
escSuppressUntil = math.max(escSuppressUntil, now + ESCAPE_SUPPRESS_SEC)

return true
end

if (frameNum >= 0 and frameNum == escHandledFrame) or now < escSuppressUntil then
if gui and isfunction(gui.HideGameUI) then gui.HideGameUI() end

return true
end

escHandledFrame = frameNum
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = now + ESCAPE_SUPPRESS_SEC

if gui and isfunction(gui.HideGameUI) then gui.HideGameUI() end

if IsValid(frame) and frame.State and isfunction(frame.State.onEscape) and frame.State.onEscape() then
return true
end

if IsValid(frame) then frame:Close() end

return true
end

local function attachMenuEscapeHook(frame)
escWasDown = input and isfunction(input.IsKeyDown) and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and isfunction(gui.IsGameUIVisible) and gui.IsGameUIVisible() or false
standaloneWasOpen = hasOpenStandalonePage()
escSuppressUntil = 0
escHandledFrame = -1

if not (hook and isfunction(hook.Add)) then return end

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = nowSec()
local escDown = input and isfunction(input.IsKeyDown) and input.IsKeyDown(KEY_ESCAPE) or false
local gameUIOpen = gui and isfunction(gui.IsGameUIVisible) and gui.IsGameUIVisible() or false
local prevGameUIOpen = wasGameUIOpen
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not prevGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(frame) then
if escRising or now >= escSuppressUntil then
detachMenuEscapeHook()

return
end

if gameUIOpen and gui and isfunction(gui.HideGameUI) then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if hasOpenStandalonePage() then
standaloneWasOpen = true

if escDown or uiRising then
escWasDown = true
escHandledFrame = currentFrame()
escSuppressUntil = math.max(escSuppressUntil, now + ESCAPE_SUPPRESS_SEC)
end

return
end

if standaloneWasOpen then
standaloneWasOpen = false
escWasDown = true
escHandledFrame = currentFrame()
escSuppressUntil = math.max(escSuppressUntil, now + ESCAPE_SUPPRESS_SEC)

if gameUIOpen and gui and isfunction(gui.HideGameUI) then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if prevGameUIOpen then
if escRising or not gameUIOpen then
escHandledFrame = currentFrame()
end

return
end

if now < escSuppressUntil then
if gameUIOpen and gui and isfunction(gui.HideGameUI) then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleMenuEscape(frame)
end
end)
end

local SECTIONS = {
{id = "moderation", labelKey = "section_moderation"},
{id = "admin", labelKey = "section_admin"},
{id = "gamemode", labelKey = "section_gamemode"},
{id = "security", labelKey = "section_security"},
}

local DEFAULT_SECTIONS = {
players = "moderation",
commands = "moderation",
bans = "moderation",
warnings = "moderation",
ranks = "admin",
logs = "admin",
parallax = "security",
}

function Paragon.Notify(ok, message)
if not isstring(message) or message == "" then return end

local kind = ok and NOTIFY_GENERIC or NOTIFY_ERROR
local lp = isfunction(LocalPlayer) and LocalPlayer() or nil
if IsValid(lp) and isfunction(lp.ParadoxNotify) then
lp:ParadoxNotify(message, kind, 4)

return
end

if notification and isfunction(notification.AddLegacy) then
notification.AddLegacy(message, kind, 4)
end
end



function Paragon.RegisterPage(id, page)
if not pages[id] then order[#order + 1] = id end

pages[id] = page
end

Paragon.RegisterPage("players", {
labelKey = "page_players",
icon = "group",
section = "moderation",
order = 10,
anyGrant = true,
build = Paragon.Tools.players,
})
Paragon.RegisterPage("commands", {
labelKey = "page_commands",
subtitleKey = "sub_commands",
icon = "monitor",
section = "moderation",
order = 20,
anyGrant = true,
build = Paragon.Tools.commands,
})
Paragon.RegisterPage("bans", {
labelKey = "page_bans",
icon = "paragon_bans",
section = "moderation",
order = 30,
permission = "unban",
build = Paragon.Tools.bans,
})
Paragon.RegisterPage("ranks", {
labelKey = "page_ranks",
icon = "shield",
section = "admin",
order = 10,
configure = true,
build = Paragon.Tools.ranks,
})
Paragon.RegisterPage("logs", {
label = "Logs",
icon = "list",
section = "admin",
order = 20,
permission = "cami:paradox:logs",
isOpen = function()
return Paradox.Logs and isfunction(Paradox.Logs.IsOpen) and Paradox.Logs.IsOpen() == true
end,
onClick = function()
if Paradox.Logs and isfunction(Paradox.Logs.Open) then
Paradox.Logs.Open()
end
end,
})

local function createLabel(parent, text, fontRole, color)
local lbl = UI.Create and UI.Create("DLabel", parent) or vgui.Create("DLabel", parent)
local fontFn = (Controls and Controls.Font) or UI.GetFont

if fontFn and lbl.SetFont then lbl:SetFont(fontFn(fontRole or "body14")) end

if lbl.SetTextColor then lbl:SetTextColor(color or G.text) end

if lbl.SetText then lbl:SetText(text or "") end

if lbl.SetWrap then lbl:SetWrap(false) end

return lbl
end

local function pageLabel(page)
if page.labelKey and Paradox.L then return Paradox.L(page.labelKey) end

return page.label or ""
end

local function pageSubtitle(page)
if page.subtitleKey and Paradox.L then return Paradox.L(page.subtitleKey) end

return page.subtitle or ""
end

local function pageSection(id, page)
if isstring(page.section) and page.section ~= "" then return page.section end

return DEFAULT_SECTIONS[id] or "gamemode"
end

local function resolveBadge(page, state)
if isfunction(page.badge) then
local v = page.badge(state)

if isnumber(v) and v > 0 then return tostring(math.floor(v)) end

if isstring(v) and v ~= "" then return v end

return nil
end

if isnumber(page.badge) and page.badge > 0 then return tostring(math.floor(page.badge)) end

if isstring(page.badge) and page.badge ~= "" then return page.badge end

return nil
end

local function isStandalonePage(page)
if not page then return false end

return isfunction(page.onClick) and (page.standalone == true or not isfunction(page.build))
end

local function allowed(page, state)
if not page then return false end

if isfunction(page.visible) and not page.visible(state) then return false end

if page.configure then return state.configure == true end

if page.anyGrant then return state.configure == true or #state.commands > 0 end

if not page.permission then return true end

if isstring(page.permission) and string.sub(page.permission, 1, 5) == "cami:" then
local lp = isfunction(LocalPlayer) and LocalPlayer() or nil

return IsValid(lp) and CAMI and isfunction(CAMI.PlayerHasAccess)
and CAMI.PlayerHasAccess(lp, string.sub(page.permission, 6)) == true
end

return state.grants[page.permission] == true
end

local function sortedSectionPages(sectionId, state, query)
local out = {}
for index, id in ipairs(order) do
local page = pages[id]
if page and allowed(page, state) and pageSection(id, page) == sectionId then
local label = pageLabel(page)
if query == "" or string.lower(label):find(query, 1, true) or string.lower(id):find(query, 1, true) then
out[#out + 1] = {
id = id,
page = page,
label = label,
order = tonumber(page.order) or (1000 + index),
}
end
end
end
table.sort(out, function(a, b)
if a.order ~= b.order then return a.order < b.order end

return a.label < b.label
end)

return out
end

local function firstAllowedPage(state)
if allowed(pages.commands, state) and not isStandalonePage(pages.commands) then return "commands" end

for _, sec in ipairs(SECTIONS) do
local items = sortedSectionPages(sec.id, state, "")
for _, item in ipairs(items) do
if not isStandalonePage(item.page) then return item.id end
end
end
end

local function resetTopSlots(frame)
frame.State.pageRefresh = nil
frame.State.onEscape = nil
if IsValid(frame.TopSearchWrap) then
frame.TopSearchWrap:SetVisible(false)
frame.TopSearchCallback = nil
if IsValid(frame.TopSearchEntry) and frame.TopSearchEntry.SetValue then
frame.TopSearchSilent = true
frame.TopSearchEntry:SetValue("")
frame.TopSearchSilent = false
end
end

if IsValid(frame.TopActionButton) then
frame.TopActionButton:SetVisible(false)
frame.TopActionButton.DoClick = nil
end
end

local function updateTopbarHeader(frame, page)
if IsValid(frame.TopTitle) and frame.TopTitle.SetText then
frame.TopTitle:SetText(page and pageLabel(page) or "PARAGON")
end

if IsValid(frame.TopSubtitle) and frame.TopSubtitle.SetText then
frame.TopSubtitle:SetText(page and pageSubtitle(page) or "")
end
end

local function openPage(frame, id, redraw, forceRebuild)
local state, page = frame.State, pages[id]

if not page or not allowed(page, state) then return end

if isStandalonePage(page) then
page.onClick(frame, state)

return
end

if not isfunction(page.build) then return end

if frame.PageID == id and not redraw and not forceRebuild then return end

if frame.PageID == id and not forceRebuild and IsValid(frame.Page) and frame.Page.RefreshState then
updateTopbarHeader(frame, page)
frame.Page.RefreshState(state)

return
end

local animate = frame.PageID and frame.PageID ~= id and not UI.Options.reducedMotion
frame.Body:Clear()
resetTopSlots(frame)
frame.PageID = id
updateTopbarHeader(frame, page)
frame.Page = Controls.EmptyPane(frame.Body)
page.build(frame.Page, state)

if IsValid(frame.Topbar) and frame.Topbar.InvalidateLayout then
frame.Topbar:InvalidateLayout(true)
end

for key, tab in pairs(frame.Pages) do
if IsValid(tab) then tab.m_bSelected = key == id end
end

if animate then
frame.Page:SetAlpha(105)
UI.FadeTo(frame.Page, 255, 0.16)
end
end

local function makeNavItem(parent, id, page, state, frame)
local btn = vgui.Create("DButton", parent)
btn:Dock(TOP)
btn:SetTall(S(36))
btn:DockMargin(S(12), 0, S(12), S(2))
btn:SetText("")
btn.paradoxNavLabel = pageLabel(page)
btn.paradoxNavIcon = page.icon or "shield"
btn.paradoxNavBadge = resolveBadge(page, state)
btn.m_bSelected = not isStandalonePage(page) and frame.PageID == id
btn.DoClick = function() openPage(frame, id) end
btn.Paint = function(self, w, h)
local st = UI.State(self)

if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.hoverBg)
elseif st == "pressed" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.pressedBg)
end

local fg = self.m_bSelected and G.text or G.muted
local iconSize = S(17)
if UI.Icon and UI.Icons and UI.Icons[self.paradoxNavIcon] then
UI.Icon(self.paradoxNavIcon, S(11), math.floor((h - iconSize) / 2), iconSize, fg)
end

local font = UI.GetFont and UI.GetFont("body14") or "DermaDefault"
draw.SimpleText(self.paradoxNavLabel, font, S(36), math.floor(h / 2), fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local badge = self.paradoxNavBadge
if badge then
local bw, bh = S(22), S(20)
local bx, by = w - bw - S(8), math.floor((h - bh) / 2)
UI.Renderer.Rect(bx, by, bw, bh, S(6), G.pillBg or G.panel)
draw.SimpleText(
badge,
UI.GetFont and UI.GetFont("metaStrong12") or "DermaDefault",
bx + bw / 2,
by + bh / 2,
G.muted,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end
end

return btn
end

local function rebuildSidebar(frame)
if not IsValid(frame.NavScroll) then return end

local canvas = frame.NavScroll:GetCanvas()
canvas:Clear()
frame.Pages = {}

local query = IsValid(frame.FilterEntry) and string.lower(string.Trim(frame.FilterEntry:GetValue() or "")) or ""
local totalVisible = 0
local totalAllowed = 0

for _, sec in ipairs(SECTIONS) do
local allInSec = sortedSectionPages(sec.id, frame.State, "")
totalAllowed = totalAllowed + #allInSec
local items = query == "" and allInSec or sortedSectionPages(sec.id, frame.State, query)
if #items > 0 then
local hdr = createLabel(canvas, Paradox.L(sec.labelKey), "metaStrong12", G.dim or G.muted)
hdr:Dock(TOP)
hdr:SetTall(S(22))
hdr:DockMargin(S(16), totalVisible > 0 and S(14) or S(6), S(12), S(4))

for _, item in ipairs(items) do
frame.Pages[item.id] = makeNavItem(canvas, item.id, item.page, frame.State, frame)
totalVisible = totalVisible + 1
end
end
end

frame.TabCount = totalAllowed
if IsValid(frame.ModuleCountLabel) and frame.ModuleCountLabel.SetText then
frame.ModuleCountLabel:SetText(totalAllowed == 1
and Paradox.L("sidebar_modules_one")
or Paradox.L("sidebar_modules", totalAllowed))
end

if IsValid(frame.RankBadge) then
local lp = isfunction(LocalPlayer) and LocalPlayer() or nil
local grp = (IsValid(lp) and isfunction(lp.GetUserGroup)) and lp:GetUserGroup()
or (frame.State.configure and "Superadmin" or "Staff")
local label = string.upper(string.sub(grp, 1, 1)) .. string.sub(grp, 2)
frame.RankBadge.rankLabel = label
if surface and surface.SetFont and surface.GetTextSize and frame.RankBadge.SetWide then
surface.SetFont(UI.GetFont and UI.GetFont("metaStrong12") or "DermaDefault")
local tw = surface.GetTextSize(label)
frame.RankBadge:SetWide(math.Clamp(math.ceil(tw) + S(20), S(94), S(188)))
end
end
end

local function updateRail(frame, forceRebuild)
rebuildSidebar(frame)
if (frame.TabCount or 0) == 0 then
Paragon.Notify(false, Paradox.L("permission_denied"))
frame:Close()

return
end

if IsValid(frame.GripButton) then frame.GripButton:SetTooltip(Paradox.L("move_dashboard")) end

if IsValid(frame.CloseButton) then frame.CloseButton:SetTooltip(Paradox.L("close")) end

if IsValid(frame.RefreshButton) then frame.RefreshButton:SetTooltip(Paradox.L("refresh")) end

frame:InvalidateLayout(true)
local id = frame.PageID
local canReuse = id and allowed(pages[id], frame.State) and not isStandalonePage(pages[id])
local target = canReuse and id or firstAllowedPage(frame.State)
if target then openPage(frame, target, true, forceRebuild) end
end

local function layout(frame)
frame.Header:SetVisible(false)
frame.Header:Dock(NODOCK)
frame.Body:Dock(NODOCK)

if frame.DockPadding then frame:DockPadding(1, 1, 1, 1) end

frame.Surface.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(14), G.window)
UI.Renderer.Outline(0, 0, w, h, S(14), G.border)
end


local sidebar = vgui.Create("DPanel", frame)
sidebar:Dock(LEFT)
sidebar:SetWide(S(224))
if sidebar.SetZPos then sidebar:SetZPos(1) end

sidebar.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(12), G.sidebar)
surface.SetDrawColor(G.divider)
surface.DrawRect(w - 1, 0, 1, h)
end


local brand = vgui.Create("DPanel", sidebar)
brand:Dock(TOP)
brand:SetTall(S(84))
brand.Paint = function()
if UI.Icon and UI.Icons and UI.Icons.paragon_logo then
UI.Icon("paragon_logo", S(18), S(18), S(24), G.text)
end

local fontFn = (Controls and Controls.Font) or UI.GetFont
local font = fontFn and fontFn("title") or "DermaDefaultBold"
draw.SimpleText("PARAGON", font, S(50), S(30), G.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local rankBadge = vgui.Create("DPanel", brand)
rankBadge.rankLabel = "Superadmin"
if rankBadge.SetPos then rankBadge:SetPos(S(18), S(52)) end

if rankBadge.SetSize then rankBadge:SetSize(S(94), S(22)) end

rankBadge.Paint = function(self, w, h)
UI.Renderer.Rect(0, 0, w, h, S(6), G.pillBg or G.panel)
local font = UI.GetFont and UI.GetFont("metaStrong12") or "DermaDefault"
draw.SimpleText(self.rankLabel, font, w / 2, h / 2, G.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
frame.RankBadge = rankBadge


local filterBox = vgui.Create("DPanel", sidebar)
filterBox:Dock(TOP)
filterBox:SetTall(S(34))
filterBox:DockMargin(S(14), S(4), S(14), S(10))
filterBox.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)
if UI.Icon and UI.Icons and UI.Icons.search then
UI.Icon("search", S(10), math.floor((h - S(15)) / 2), S(15), G.muted)
end

if not IsValid(frame.FilterEntry) or (frame.FilterEntry:GetValue() or "") == "" then
draw.SimpleText(
"Ctrl+K",
UI.GetFont and UI.GetFont("meta12") or "DermaDefault",
w - S(10),
h / 2,
G.dim or G.muted,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
end
end

local filterEntry = vgui.Create("DTextEntry", filterBox)
filterEntry:Dock(FILL)
filterEntry:DockMargin(S(30), S(2), S(46), S(2))
if filterEntry.SetPaintBackground then filterEntry:SetPaintBackground(false) end

if filterEntry.SetDrawBorder then filterEntry:SetDrawBorder(false) end

if filterEntry.SetDrawLanguageID then filterEntry:SetDrawLanguageID(false) end

if filterEntry.SetUpdateOnType then filterEntry:SetUpdateOnType(true) end

if UI.GetFont and filterEntry.SetFont then filterEntry:SetFont(UI.GetFont("body14")) end

if filterEntry.SetTextColor then filterEntry:SetTextColor(G.text) end

if filterEntry.SetCursorColor then filterEntry:SetCursorColor(G.accent) end

if filterEntry.SetPlaceholderText then filterEntry:SetPlaceholderText(Paradox.L("sidebar_filter")) end

if filterEntry.SetPlaceholderColor then filterEntry:SetPlaceholderColor(G.muted) end

filterEntry.OnValueChange = function() rebuildSidebar(frame) end
frame.FilterEntry = filterEntry


local sideFooter = vgui.Create("DPanel", sidebar)
sideFooter:Dock(BOTTOM)
sideFooter:SetTall(S(38))
sideFooter.Paint = function(_, w)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, 0, w, 1)
end
local countLbl = createLabel(sideFooter, "", "meta12", G.dim or G.muted)
countLbl:Dock(FILL)
countLbl:DockMargin(S(16), 0, S(12), 0)
frame.ModuleCountLabel = countLbl


local navScroll = vgui.Create("DScrollPanel", sidebar)
navScroll:Dock(FILL)
navScroll.paradoxCanvasPadding = 0
navScroll.paradoxClipRadius = 0
navScroll.paradoxSurface = "none"
if Controls.StyleScrollBar then Controls.StyleScrollBar(navScroll) end

if navScroll:GetCanvas().DockPadding then
navScroll:GetCanvas():DockPadding(0, S(4), 0, S(8))
end

frame.NavScroll = navScroll


local workspace = vgui.Create("DPanel", frame)
workspace:Dock(FILL)
if workspace.SetZPos then workspace:SetZPos(1) end

workspace.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(12), G.content)
end


local topbar = vgui.Create("DPanel", workspace)
topbar:Dock(TOP)
topbar:SetTall(S(58))
topbar:DockPadding(S(24), S(10), S(18), S(10))
topbar.Paint = function(_, w, h)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, h - 1, w, 1)
end
frame.Topbar = topbar

local close = Controls.IconButton(topbar, Paradox.L("close"), "close", function() frame:Close() end)
close:Dock(RIGHT)
close:SetWide(S(34))
close:DockMargin(S(6), S(2), 0, S(2))

local grip = Controls.IconButton(topbar, Paradox.L("move_dashboard"), "grip")
grip:Dock(RIGHT)
grip:SetWide(S(34))
grip:DockMargin(S(6), S(2), 0, S(2))
UI.EnableWindowDragging(frame, grip)

local refreshBtn = Controls.IconButton(topbar, Paradox.L("refresh"), "refresh", function()
if frame.State and isfunction(frame.State.pageRefresh) then
frame.State.pageRefresh()

return
end

if frame.State and frame.State.refresh then frame.State.refresh() end
end)
refreshBtn:Dock(RIGHT)
refreshBtn:SetWide(S(34))
refreshBtn:DockMargin(S(6), S(2), 0, S(2))

local topActionBtn = Controls.AdminButton(topbar, "")
topActionBtn.paradoxVariant = "primary"
topActionBtn:Dock(RIGHT)
topActionBtn:SetWide(S(136))
topActionBtn:DockMargin(S(8), S(1), S(4), S(1))
topActionBtn:SetVisible(false)
frame.TopActionButton = topActionBtn

local topSearchWrap = vgui.Create("DPanel", topbar)
topSearchWrap:Dock(RIGHT)
topSearchWrap:SetWide(S(228))
topSearchWrap:DockMargin(S(8), S(1), S(4), S(1))
topSearchWrap:SetVisible(false)
topSearchWrap.Paint = function(_, w, h)
local focused = IsValid(frame.TopSearchEntry) and frame.TopSearchEntry.HasFocus
and frame.TopSearchEntry:HasFocus()
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), focused and G.accent or G.border)
if UI.Icon and UI.Icons and UI.Icons.search then
UI.Icon("search", S(10), math.floor((h - S(15)) / 2), S(15), focused and G.text or G.muted)
end
end

local topSearchEntry = vgui.Create("DTextEntry", topSearchWrap)
topSearchEntry:Dock(FILL)
topSearchEntry:DockMargin(S(30), S(2), S(10), S(2))
if topSearchEntry.SetPaintBackground then topSearchEntry:SetPaintBackground(false) end

if topSearchEntry.SetDrawBorder then topSearchEntry:SetDrawBorder(false) end

if topSearchEntry.SetDrawLanguageID then topSearchEntry:SetDrawLanguageID(false) end

if topSearchEntry.SetUpdateOnType then topSearchEntry:SetUpdateOnType(true) end

if UI.GetFont and topSearchEntry.SetFont then topSearchEntry:SetFont(UI.GetFont("body14")) end

if topSearchEntry.SetTextColor then topSearchEntry:SetTextColor(G.text) end

if topSearchEntry.SetCursorColor then topSearchEntry:SetCursorColor(G.accent) end

if topSearchEntry.SetPlaceholderColor then topSearchEntry:SetPlaceholderColor(G.muted) end

topSearchEntry.OnValueChange = function(self)
if frame.TopSearchSilent then return end

if isfunction(frame.TopSearchCallback) then
frame.TopSearchCallback(self:GetValue() or "")
end
end
frame.TopSearchWrap = topSearchWrap
frame.TopSearchEntry = topSearchEntry

local titleWrap = vgui.Create("DPanel", topbar)
titleWrap:Dock(FILL)
if titleWrap.SetPaintBackground then titleWrap:SetPaintBackground(false) end

local topTitle = createLabel(titleWrap, "PARAGON", "title", G.text)
topTitle:Dock(TOP)
topTitle:SetTall(S(24))

local topSub = createLabel(titleWrap, "", "meta12", G.muted)
topSub:Dock(TOP)
topSub:SetTall(S(16))

frame.GripButton, frame.CloseButton, frame.RefreshButton = grip, close, refreshBtn
frame.TopTitle, frame.TopSubtitle = topTitle, topSub
frame.SetHeaderSubtitle = function(_, text)
if IsValid(topSub) and topSub.SetText then topSub:SetText(text or "") end
end

if frame.Body.SetParent then frame.Body:SetParent(workspace) end

frame.Body:Dock(FILL)
frame.Body:DockMargin(S(24), S(18), S(24), S(18))

local baseLayout = frame.PerformLayout
frame.PerformLayout = function(self, w, h)
if baseLayout then baseLayout(self, w, h) end

if self.Surface.SetPos then self.Surface:SetPos(0, 0) end

if self.Surface.SetSize then self.Surface:SetSize(w, h) end
end
end

local function size(frame)
local sw, sh = ScrW(), ScrH()
local compact = sw <= 1400 or sh <= 800
local targetW = compact and 1144 or 1240
local targetH = compact and 630 or 740
frame:SetSize(math.min(S(targetW), sw - S(32)), math.min(S(targetH), sh - S(32)))
frame:ConstrainToScreen()
end

local function refresh()
net.Start("Paragon.Menu")
net.SendToServer()
end

local function run(id, target, minutes, reason, fields)
net.Start("Paragon.Run")
net.WriteString(id)
net.WriteString(target or "")
net.WriteUInt(minutes or 0, 32)
net.WriteString(reason or "")
local entries = {}
if istable(fields) then
for name, value in pairs(fields) do
entries[#entries + 1] = {name = name, value = tostring(value)}
end
end

net.WriteUInt(#entries, 4)
for _, entry in ipairs(entries) do
net.WriteString(entry.name)
net.WriteString(entry.value)
end
net.SendToServer()

return true
end

local function grant(rank, id, enabled)
net.Start("Paragon.Grant")
net.WriteString(rank)
net.WriteString(id)
net.WriteBool(enabled)
net.SendToServer()
end

local function setBanLimit(rank, minutes)
net.Start("Paragon.Limit")
net.WriteString(rank)
net.WriteUInt(minutes, 32)
net.SendToServer()
end

local function setRank(target, rank)
net.Start("Paragon.SetRank")
net.WriteString(target)
net.WriteString(rank)
net.SendToServer()
end

local function createRank(name, parent)
net.Start("Paragon.CreateRank")
net.WriteString(name)
net.WriteString(parent)
net.SendToServer()
end

local function editRank(name, parent)
net.Start("Paragon.EditRank")
net.WriteString(name)
net.WriteString(parent)
net.SendToServer()
end

local function deleteRank(name)
net.Start("Paragon.DeleteRank")
net.WriteString(name)
net.SendToServer()
end

function Paragon.OpenMenu()
if IsValid(window) then
window:MakePopup()

return window
end

local frame = UI.Window("", S(1240), S(740))
window = frame
frame.Pages, frame.TabCount = {}, 0
frame.State = {
commands = {},
grants = {},
permissions = {},
ranks = {},
banLimits = {},
banLimit = 0,
configure = false,
refresh = refresh,
run = run,
grant = grant,
setBanLimit = setBanLimit,
setRank = setRank,
createRank = createRank,
editRank = editRank,
deleteRank = deleteRank,
triggerEscape = function() return handleMenuEscape(frame) end,
route = function(id) openPage(frame, id, true) end,
setSubtitle = function(text)
if frame.SetHeaderSubtitle then frame:SetHeaderSubtitle(text) end
end,
setTopSearch = function(placeholder, onChange, initialValue)
if not IsValid(frame.TopSearchWrap) or not IsValid(frame.TopSearchEntry) then return nil end

frame.TopSearchWrap:SetVisible(true)
frame.TopSearchCallback = onChange
if frame.TopSearchEntry.SetPlaceholderText then
frame.TopSearchEntry:SetPlaceholderText(placeholder or "")
end

frame.TopSearchSilent = true
frame.TopSearchEntry:SetValue(initialValue or "")
frame.TopSearchSilent = false
if IsValid(frame.Topbar) and frame.Topbar.InvalidateLayout then
frame.Topbar:InvalidateLayout(true)
end

return frame.TopSearchEntry
end,
setTopAction = function(label, onClick)
if not IsValid(frame.TopActionButton) then return nil end

frame.TopActionButton:SetText(label or "")
frame.TopActionButton.DoClick = onClick
frame.TopActionButton:SetVisible(isstring(label) and label ~= "")
if IsValid(frame.Topbar) and frame.Topbar.InvalidateLayout then
frame.Topbar:InvalidateLayout(true)
end

return frame.TopActionButton
end,
}
layout(frame)
local retry = Controls.AdminButton(frame.Body, Paradox.L("refresh_commands"))
retry:Dock(TOP)
retry.DoClick = refresh
frame.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
if wasGameUIOpen then return end

handleMenuEscape(self)

return
end

if KEY_K and key == KEY_K and input and input.IsControlDown and input.IsControlDown()
and IsValid(self.FilterEntry) and self.FilterEntry.RequestFocus then
self.FilterEntry:RequestFocus()
end
end
hook.Add("OnScreenSizeChanged", frame, size)
hook.Add("Paradox.UIScaleChanged", frame, size)
local onRemove = frame.OnRemove
frame.OnRemove = function(self)
hook.Remove("OnScreenSizeChanged", self)
hook.Remove("Paradox.UIScaleChanged", self)

if window == self then window = nil end

if nowSec() >= escSuppressUntil then detachMenuEscapeHook() end

if onRemove then onRemove(self) end
end
attachMenuEscapeHook(frame)
size(frame)
frame:Center()
refresh()
if not UI.Options.reducedMotion then
frame:SetAlpha(0)
UI.FadeTo(frame, 255, 0.16)
end

return frame
end

concommand.Add("paragon", Paragon.OpenMenu)

local function readFields()
local fields = {}
for index = 1, net.ReadUInt(4) do
local field = {
name = net.ReadString(),
label = net.ReadString(),
kind = net.ReadString(),
optional = net.ReadBool(),
placeholder = net.ReadString(),
}
if field.kind == "text" then
field.maxLength = net.ReadUInt(8)
elseif field.kind == "number" then
if net.ReadBool() then field.min = net.ReadDouble() end

if net.ReadBool() then field.max = net.ReadDouble() end

field.integer = net.ReadBool()
else
local options = {}
for optionIndex = 1, net.ReadUInt(7) do
options[optionIndex] = net.ReadString()
end
field.options = options
end

fields[index] = field
end

return fields
end

net.Receive("Paragon.Menu", function()
if not IsValid(window) then return end

local state = window.State
state.commands, state.grants, state.permissions, state.ranks, state.banLimits = {}, {}, {}, {}, {}
local commandCount = net.ReadUInt(16)
for index = 1, commandCount do
local id = net.ReadString()
local label = net.ReadString()
local category = net.ReadString()
local target = net.ReadString()
local minutes = net.ReadBool()
local allowZeroMinutes = net.ReadBool()
local reason = net.ReadBool()
local description = net.ReadBool() and net.ReadString() or ""
local fields = readFields()
local command = {
id = id,
label = label,
description = description,
category = category,
target = target,
minutes = minutes,
allowZeroMinutes = allowZeroMinutes,
reason = reason,
fields = fields,
ranks = {},
}
state.commands[index] = command
state.permissions[index] = command
state.grants[command.id] = true
end

state.banLimit = net.ReadUInt(32)
state.configure = net.ReadBool()

if state.configure then
local editableRanks = {}
for index = 1, net.ReadUInt(8) do
local entry = {
name = net.ReadString(),
immunity = net.ReadUInt(8),
banLimit = net.ReadUInt(32),
inherit = net.ReadString(),
}
state.ranks[index] = entry
state.banLimits[entry.name] = entry.banLimit

if entry.name ~= "superadmin" then editableRanks[#editableRanks + 1] = entry.name end
end

for index = 1, commandCount do
local command = state.commands[index]
for _, rankName in ipairs(editableRanks) do
command.ranks[rankName] = net.ReadBool()
end
end

local addonCategory = Paradox.L("addon_permissions")
for _ = 1, net.ReadUInt(16) do
local name = net.ReadString()
local label = net.ReadBool() and net.ReadString() or ""
local description = net.ReadBool() and net.ReadString() or ""
local category = net.ReadBool() and net.ReadString() or ""
local rankGrants = {}
for _, rankName in ipairs(editableRanks) do
rankGrants[rankName] = net.ReadBool()
end

state.permissions[#state.permissions + 1] = {
id = "cami:" .. name,
name = name,
label = label ~= "" and label or name,
description = description,
category = category ~= "" and category or addonCategory,
ranks = rankGrants,
}
end
end

updateRail(window)
end)

local function applyExpressMenu(payload)
if not IsValid(window) or not istable(payload) then return end

local state = window.State
state.commands, state.grants, state.permissions, state.ranks, state.banLimits = {}, {}, {}, {}, {}
for index, command in ipairs(payload.commands or {}) do
command.description = isstring(command.description) and command.description or ""
command.fields = command.fields or {}
command.ranks = command.ranks or {}
state.commands[index] = command
state.permissions[index] = command
state.grants[command.id] = true
end

state.banLimit = tonumber(payload.banLimit) or 0
state.configure = payload.configure == true

if state.configure then
for index, entry in ipairs(payload.ranks or {}) do
state.ranks[index] = entry
state.banLimits[entry.name] = entry.banLimit or 0
end

local addonCategory = Paradox.L("addon_permissions")
for _, item in ipairs(payload.privileges or {}) do
local name = isstring(item.name) and item.name or ""
local label = isstring(item.label) and item.label or ""
local description = isstring(item.description) and item.description or ""
local category = isstring(item.category) and item.category or ""

state.permissions[#state.permissions + 1] = {
id = "cami:" .. name,
name = name,
label = label ~= "" and label or name,
description = description,
category = category ~= "" and category or addonCategory,
ranks = item.ranks or {},
}
end
end

updateRail(window)
end

local function bindExpressReceiver()
if express and express.Receive then
express.Receive("Paragon.Menu", applyExpressMenu)
end
end

bindExpressReceiver()
hook.Add("ExpressLoaded", "Paragon.Menu", bindExpressReceiver)

net.Receive("Paragon.Result", function()
local ok, message = net.ReadBool(), net.ReadString()
Paragon.Notify(ok, message)
end)

net.Receive("Paragon.Open", function()
Paragon.OpenMenu()
end)

