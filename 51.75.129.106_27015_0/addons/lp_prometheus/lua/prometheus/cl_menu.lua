-- oink.industries
-- lua source: addons/lp_prometheus/lua/prometheus/cl_menu.lua
local UI, L, C = Prometheus.Menu, Prometheus.Lang, Prometheus.Theme
local menu = UI.Base
local refresh = "PrometheusRefreshMessages"
local emblem
local scale
local cache, pending
local displayPackages

local function requestPackages()
    local now = RealTime()
    if cache and now - cache.time < 10 then
        displayPackages(cache)
        return
    end
    if pending and now - pending < 10 then return end
    pending = now
    net.Start("Cl_PrometheusRequest")
    net.WriteUInt(0, 2)
    net.SendToServer()
end

local function px(n)
    return math.floor(n * scale + 0.5)
end

local function setupFonts(hud)
    for name, spec in pairs({Title = {29, 800}, Label = {16, 700}, Body = {15, 600}, Small = {13, 700}}) do
        surface.CreateFont("LPShop" .. name, {
            font = hud and hud.Polices[spec[2]] or C.font,
            size = math.max(12, px(spec[1])), weight = spec[2], extended = true
        })
    end
end

local function label(text, font, x, y, color, align)
    draw.SimpleText(text, "LPShop" .. font, x, y, color, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function box(radius, x, y, w, h, color)
    draw.RoundedBox(px(radius), x, y, w, h, color)
end

local function button(parent, x, y, w, h, action)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetPos(x, y)
    b:SetSize(w, h)
    b.DoClick = action
    return b
end

local function shop()
    gui.OpenURL(Prometheus.WebsiteUrl)
end

local function requestLogs()
    if not IsValid(menu.Frame) or not menu.admin or menu.count >= 1023 then return end
    net.Start("Cl_PrometheusRequest")
    net.WriteUInt(1, 2)
    net.WriteUInt(menu.count + 1, 10)
    net.SendToServer()
end

function UI.SwitchTab(id)
    local admin = id == 1
    if not IsValid(menu.Frame) or (admin and not menu.allowed) or menu.admin == admin then return end
    menu.admin = admin
    menu.PackageScroll:SetVisible(not admin)
    menu.AdminScroll:SetVisible(admin)
    timer.Remove(refresh)
    if admin then
        requestLogs()
        timer.Create(refresh, 5, 0, requestLogs)
    end
end

local function makeScroll(frame, hidden)
    local scroll = vgui.Create("DScrollPanel", frame)
    scroll.rows, scroll.totals, scroll.filter = {}, {0, 0, 0}, 1
    scroll:SetPos(px(28), px(211))
    scroll:SetSize(frame:GetWide() - px(56), frame:GetTall() - px(230))
    scroll:SetVisible(not hidden)
    local bar = scroll:GetVBar()
    bar:SetWide(px(6))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnGrip.Paint = function(self, w, h)
        box(3, 0, 0, w, h, self:IsHovered() and C.gold or C.border)
    end
    return scroll
end

local function loadEmblem()
    local path = "lp_hud/embleme.png"
    local png = file.Open("materials/" .. path, "rb", "GAME")
    if not png then return end
    local header = png:Read(24)
    png:Close()
    if not header or #header < 24 or header:sub(13, 16) ~= "IHDR" then return end

    -- Les mipmaps peuvent arrondir les dimensions de texture. Garder le ratio du PNG.
    local function dimension(offset)
        local a, b, c, d = header:byte(offset, offset + 3)
        return ((a * 256 + b) * 256 + c) * 256 + d
    end
    local width, height = dimension(17), dimension(21)
    if width == 0 or height == 0 then return end
    local mat = Material(path, "smooth mips")
    if mat:IsError() then return end
    return {material = mat, ratio = width / height}
end

-- Tracés en coordonnées locales, sans dépendance à une police d'icônes.
local icons = {
    parcel = {{0,-10, 10,-5, 10,5, 0,11, -10,5, -10,-5, 0,-10},
        {-10,-5, 0,0, 10,-5}, {0,0, 0,11}, {-5,-8, 5,-3, 5,1}},
    close = {{-6,-6, 6,6}, {-6,6, 6,-6}},
    arrow = {{-5,5, 5,-5}, {-5,-5, 5,-5, 5,5}},
    back = {{6,0, -6,0}, {0,-6, -6,0, 0,6}},
    log = {{-6,-8, 6,-8, 6,8, -6,8, -6,-8}, {-3,-4, 3,-4}, {-3,0, 3,0}, {-3,4, 1,4}},
    crown = {{-10,-6, -5,-1, 0,-8, 5,-1, 10,-6, 7,5, -7,5, -10,-6}, {-7,8, 7,8}}
}

local function stroke(points, x, y)
    for i = 1, #points - 3, 2 do
        surface.DrawLine(x + px(points[i]), y + px(points[i+1]), x + px(points[i+2]), y + px(points[i+3]))
    end
end

local function icon(name, x, y, color)
    surface.SetDrawColor(color)
    for _, path in ipairs(icons[name]) do stroke(path, x, y) end
end

-- Silhouette de l'Arc de triomphe et des toits de Paris.
local roofs = {
    {-146,0,-146,-10,-134,-10,-132,-16,-113,-16,-110,-10,-110,0},
    {-110,-14,-103,-14,-98,-27,-73,-27,-68,-14,-68,0},
    {-94,-27,-94,-34,-90,-34,-90,-27}, {-103,-14,-68,-14},
    {-68,-11,-62,-11,-58,-19,-39,-19,-36,-11,-28,-11},
    {-28,0,-28,-49,28,-49,28,0}, {-30,-49,-30,-54,30,-54,30,-49,-30,-49},
    {-28,-44,28,-44}, {-28,-38,28,-38}, {-28,-21,-12,-21}, {12,-21,28,-21},
    {-12,0,-12,-20,-11,-25,-8,-29,-4,-31,0,-32,4,-31,8,-29,11,-25,12,-20,12,0},
    {-24,-4,-24,-17,-16,-17,-16,-4,-24,-4}, {16,-4,16,-17,24,-17,24,-4,16,-4},
    {28,-15,33,-15,39,-26,63,-26,69,-15,69,0}, {33,-15,69,-15},
    {54,-26,54,-32,58,-32,58,-26}, {69,-9,74,-9,79,-17,99,-17,102,-9,106,-9,106,0},
    {106,-6,125,-6,125,0}, {-155,0,135,0},
    {-56,-48,-56,-42}, {-59,-45,-53,-45}, {81,-40,81,-34}, {78,-37,84,-37}
}
local function skyline(w)
    if w < px(760) then return end
    local x, y = math.floor(w / 2) + px(12), px(97)
    surface.SetDrawColor(C.skyline)
    for _, path in ipairs(roofs) do stroke(path, x, y) end
    for _, offset in ipairs({-97,-88,-79,-54,-46,40,49,58,82,91}) do
        surface.DrawLine(x + px(offset), y - px(9), x + px(offset), y - px(5))
    end
end

local function current()
    return menu.admin and menu.AdminScroll or menu.PackageScroll
end

local function filter(index)
    local list = current()
    list.filter = index
    for _, row in ipairs(list.rows) do
        row:SetVisible(index == 1 or row.group == index)
    end
    list:GetVBar():SetScroll(0)
    list:InvalidateLayout(true)
end

local function drawHeader(self, w, h)
    if not self.embedded then Derma_DrawBackgroundBlur(self, self.openTime) end
    box(18, 0, 0, w, h, C.border)
    box(17, 1, 1, w - 2, h - 2, C.background)
    box(17, 1, 1, w - 2, px(97), C.header)
    box(0, 1, px(65), w - 2, px(33), C.header)
    skyline(w)
    box(0, 1, px(98), w - 2, 1, C.border)

    local left = px(28)
    if emblem and not self.embedded then
        local height = math.min(px(66), px(52) / emblem.ratio)
        local width = math.floor(height * emblem.ratio + 0.5)
        height = math.floor(height + 0.5)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(emblem.material)
        render.PushFilterMin(TEXFILTER.LINEAR)
        surface.DrawTexturedRect(left, px(49) - math.floor(height / 2), width, height)
        render.PopFilterMin()
        left = left + width + px(16)
    end
    label(self.embedded and "MON COMPTE" or string.upper(UI.Header), "Small", left, px(32), C.gold)
    label(menu.admin and L.Admin or L.Packages, "Title", left, px(61), C.text)
    local list = current()
    local status = menu.status
    if menu.admin then status = menu.count == 0 and L.NoLogs or nil end
    if not status and list.totals[list.filter] == 0 then status = L.NoResults end
    if status then
        local y = math.floor((h + px(160)) / 2)
        box(16, w/2 - px(27), y - px(53), px(54), px(54), C.panel)
        icon(menu.admin and "log" or "parcel", w/2, y - px(26), C.gold)
        label(status, "Label", w/2, y + px(26), menu.failed and not menu.admin and C.error or C.text, TEXT_ALIGN_CENTER)
        return
    end

    local y = px(190)
    label(menu.admin and L.Text or L.Package, "Small", px(48), y, C.muted)
    if menu.admin then
        label(L.Time, "Small", w - px(54), y, C.muted, TEXT_ALIGN_RIGHT)
    else
        label(L.ExpireDate, "Small", w - px(268), y, C.muted, TEXT_ALIGN_CENTER)
        label(L.State, "Small", w - px(106), y, C.muted, TEXT_ALIGN_CENTER)
    end
end

local function windowButtons(frame, w)
    local close = button(frame, w - px(68), px(29), px(40), px(40), UI.Close)
    close:SetTooltip("Fermer")
    close.Paint = function(self, bw, bh)
        box(11, 0, 0, bw, bh, self:IsHovered() and C.errorBG or C.border)
        icon("close", bw/2, bh/2, self:IsHovered() and C.error or C.text)
    end
    local link = button(frame, w - px(230), px(29), px(150), px(40), shop)
    link:SetTooltip("Ouvrir la boutique en ligne")
    link.Paint = function(self, bw, bh)
        box(11, 0, 0, bw, bh, self:IsHovered() and C.lightGold or C.gold)
        label(L.Donate, "Label", bw/2 - px(11), bh/2, C.background, TEXT_ALIGN_CENTER)
        icon("arrow", bw - px(27), bh/2, C.background)
    end
end

local function controls(frame, w)
    if frame.embedded then
        local reload = button(frame, w - px(151), px(29), px(123), px(40), function()
            if not cache or RealTime() - cache.time >= 10 then requestPackages() end
        end)
        reload.Paint = function(self, bw, bh)
            box(10, 0, 0, bw, bh, self:IsHovered() and C.hover or C.border)
            local now = RealTime()
            local busy = pending and now - pending < 10
            local delay = cache and math.ceil(10 - (now - cache.time)) or 0
            local title = busy and "Chargement…" or delay > 0 and ("À jour · " .. delay .. " s") or "Actualiser"
            label(title, "Body", bw/2, bh/2, (busy or delay > 0) and C.muted or C.text, TEXT_ALIGN_CENTER)
        end
    else
        windowButtons(frame, w)
    end
    for i = 1, 3 do
        local index = i
        local b = button(frame, px(28 + (i-1)*121), px(119), px(114), px(38), function() filter(index) end)
        b.Paint = function(self, bw, bh)
            local list = current()
            local selected = list.filter == index
            local names = menu.admin and L.LogFilters or L.Filters
            local color = selected and C.gold or self:IsHovered() and C.text or C.muted
            box(10, 0, 0, bw, bh, selected and C.goldBG or self:IsHovered() and C.hover or C.panel)
            label(names[index], "Body", px(12), bh/2, color)
            label(tostring(list.totals[index]), "Small", bw - px(12), bh/2, color, TEXT_ALIGN_RIGHT)
        end
    end

    local toggle = button(frame, w - px(164), px(119), px(136), px(38), function()
        UI.SwitchTab(menu.admin and 0 or 1)
    end)
    toggle.Paint = function(self, bw, bh)
        local color = self:IsHovered() and C.gold or C.text
        box(10, 0, 0, bw, bh, C.border)
        box(9, 1, 1, bw - 2, bh - 2, self:IsHovered() and C.hover or C.background)
        icon(menu.admin and "back" or "log", px(22), bh/2, color)
        label(menu.admin and L.Packages or L.Admin, "Body", bw/2 + px(11), bh/2, color, TEXT_ALIGN_CENTER)
    end
    menu.BtnAdmin = toggle
    toggle:SetVisible(false)
end

function UI.Close()
    if IsValid(menu.Frame) then menu.Frame:Remove() end
end

local function mount(frame)
    local hud = frame.embedded and LPHud and LPHud.Config
    C = Prometheus.Theme
    if hud then
        -- Le HUD stocke ses couleurs sous forme de triplets RVB.
        local theme = setmetatable({}, {__index = C})
        for key, name in pairs({background = "Marine", panel = "MarineCarte", header = "MarineCarte",
            border = "MarineBord", text = "Ivoire", gold = "Or", muted = "TexteMarine"}) do
            local rgb = hud.Couleurs[name]
            if rgb then theme[key] = Color(rgb[1], rgb[2], rgb[3]) end
        end
        C = theme
    end
    setupFonts(hud)
    menu.Frame = frame
    menu.count, menu.admin, menu.allowed = 0, false, false
    menu.status, menu.failed = L.Loading, false
    frame.openTime = SysTime()
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.14)
    frame.Paint = drawHeader
    frame.OnRemove = function(self)
        if menu.Frame ~= self then return end
        timer.Remove(refresh)
        menu.Frame = nil
    end
    controls(frame, frame:GetWide())
    menu.PackageScroll = makeScroll(frame, false)
    menu.AdminScroll = makeScroll(frame, true)

    requestPackages()
end

function UI.Open()
    if IsValid(menu.Frame) then return end
    scale = math.Clamp(math.min(ScrW() / 1600, ScrH() / 900), 0.85, 1.5)
    emblem = emblem or loadEmblem()
    local frame = vgui.Create("DFrame")
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:SetSize(math.min(ScrW() - 24, px(820)), math.min(ScrH() - 24, px(586)))
    frame:Center()
    frame:MakePopup()
    frame.OnKeyCodePressed = function(_, key)
        if key == KEY_ESCAPE then UI.Close() end
    end
    mount(frame)
end

-- Vue native du F4 : le HUD reste propriétaire du focus et de la fermeture.
function UI.MountF4(parent, x, y, w, h)
    UI.Close()
    timer.Remove(refresh)
    scale = math.min(w / 730, h / 590, math.Clamp(ScrH() / 960, 0.75, 1.6))
    local panel = vgui.Create("DPanel", parent)
    panel.embedded = true
    panel:SetPos(x, y)
    panel:SetSize(w, h)
    mount(panel)
end

-- Le titre complet reste accessible au survol, même avec des caractères accentués.
local function fit(text, width, font)
    surface.SetFont("LPShop" .. font)
    if surface.GetTextSize(text) <= width then return text end
    local first, last = 0, utf8.len(text)
    while first < last do
        local mid = math.ceil((first + last) / 2)
        if surface.GetTextSize(utf8.sub(text, 1, mid) .. "…") <= width then
            first = mid
        else
            last = mid - 1
        end
    end
    return utf8.sub(text, 1, first) .. "…"
end

local function row(scroll, text, reserve, group)
    local panel = vgui.Create("DPanel", scroll)
    panel.group = group
    table.insert(scroll.rows, panel)
    scroll.totals[1] = #scroll.rows
    scroll.totals[group] = scroll.totals[group] + 1
    panel:SetVisible(scroll.filter == 1 or scroll.filter == group)
    panel:SetZPos(#scroll.rows)
    panel:Dock(TOP)
    panel:DockMargin(0, 0, px(7), px(8))
    panel:SetTall(px(62))
    local full = utf8.force(text):gsub("[\r\n\t]+", " ")
    panel.caption = fit(full, scroll:GetWide() - px(reserve), "Label")
    if panel.caption ~= full then panel:SetTooltip(full) end
    return panel
end

function UI.AddPackage(title, expiry, active)
    local panel = row(menu.PackageScroll, title, 406, active and 2 or 3)
    local date = expiry == "1000-01-01" and L.ExpiresNever or expiry:gsub("^(%d%d%d%d)%-(%d%d)%-(%d%d).*", "%3/%2/%1")
    local state = active and L.StateActive or L.StateInactive
    local symbol = title:lower():find("vip", 1, true) and "crown" or "parcel"
    panel.Paint = function(self, w, h)
        local right = menu.PackageScroll:GetWide()
        local y = math.floor(h/2)
        box(12, 0, 0, w, h, self:IsHovered() and C.hover or C.panel)
        box(10, px(14), y - px(19), px(38), px(38), active and C.goldBG or C.inactiveBG)
        icon(symbol, px(33), y, active and C.gold or C.muted)
        label(panel.caption, "Label", px(67), y, active and C.text or C.muted)
        label(date, "Body", right - px(240), y, C.muted, TEXT_ALIGN_CENTER)
        local x = right - px(78)
        local color = active and C.active or C.muted
        box(14, x - px(48), y - px(14), px(96), px(28), active and C.activeBG or C.inactiveBG)
        box(4, x - px(32), y - px(3), px(6), px(6), color)
        label(state, "Small", x + px(6), y, color, TEXT_ALIGN_CENTER)
    end
end

function UI.AddMessage(text, time, kind)
    local panel = row(menu.AdminScroll, text, 280, kind == 0 and 3 or 2)
    local date = os.date("%d/%m  %H:%M:%S", time)
    menu.count = menu.count + 1
    panel:SetCursor("hand")
    panel:SetTooltip(text .. "\nCliquer pour copier")
    panel.OnMousePressed = function(self, key)
        if key ~= MOUSE_LEFT then return end
        SetClipboardText(text)
        self.copiedUntil = SysTime() + 1.5
    end
    panel.Paint = function(self, w, h)
        local y = math.floor(h/2)
        box(12, 0, 0, w, h, self:IsHovered() and C.hover or C.panel)
        box(8, px(14), y - px(14), px(72), px(28), kind == 0 and C.errorBG or C.goldBG)
        label(kind == 0 and "Erreur" or "Info", "Small", px(50), y, kind == 0 and C.error or C.gold, TEXT_ALIGN_CENTER)
        label(panel.caption, "Label", px(101), y, C.text)
        local copied = self.copiedUntil and self.copiedUntil > SysTime()
        label(copied and "Copié" or date, "Small", menu.AdminScroll:GetWide() - px(26), y, copied and C.active or C.muted, TEXT_ALIGN_RIGHT)
    end
end

displayPackages = function(result)
    if not IsValid(menu.Frame) then return end
    menu.allowed = result.allowed
    menu.BtnAdmin:SetVisible(menu.allowed)
    if not menu.allowed then UI.SwitchTab(0) end
    menu.PackageScroll:Clear()
    menu.PackageScroll.rows, menu.PackageScroll.totals, menu.PackageScroll.filter = {}, {0, 0, 0}, 1
    menu.failed = result.extra == 2
    if result.extra ~= 0 then
        menu.status = menu.failed and L.DBFailed or L.OnCooldown
        return
    end
    menu.status = #result.rows == 0 and L.Empty or nil
    for _, row in ipairs(result.rows) do
        UI.AddPackage(row.title, row.expiry, row.active)
    end
end

net.Receive("PrometheusPackages", function()
    pending = nil
    local result = {allowed = net.ReadUInt(1) == 1, extra = net.ReadUInt(2), rows = {}, time = RealTime()}
    if result.extra == 0 then
        local count = net.ReadUInt(10)
        for i = 1, count do
            local title = net.ReadString()
            local expiry = net.ReadString()
            result.rows[i] = {title = title, expiry = expiry, active = net.ReadUInt(1) == 1}
        end
    end
    cache = result.extra == 0 and result or nil
    displayPackages(result)
end)

net.Receive("PrometheusMessages", function()
    if not IsValid(menu.Frame) or not menu.allowed then return end
    local count = net.ReadUInt(10)
    for i = 1, count do
        local kind = net.ReadUInt(1)
        local time = net.ReadUInt(32)
        UI.AddMessage(net.ReadString(), time, kind)
    end
end)

hook.Add("OnScreenSizeChanged", "LPShopResize", UI.Close)
concommand.Add("Prometheus", UI.Open)
concommand.Add("PrometheusSite", shop)



