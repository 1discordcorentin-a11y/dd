-- oink.industries
-- lua source: addons/map_props_remover/lua/autorun/client/mpr_client.lua
if not CLIENT then return end

MPR = MPR or {}
MPR.Cache      = {}
MPR.Highlights = {}
MPR.SelectedID = nil
MPR.Menu       = nil

CreateClientConVar("mpr_lang",    "en",  true, false, "MPR+ language")
CreateClientConVar("mpr_keybind", "",    true, false, "MPR+ menu key (e.g. KEY_F3)")

language.Add("tool.map_props_remover.name", "Map Props Remover+")
language.Add("tool.map_props_remover.desc", "Permanently remove map props. Admin only.")
language.Add("tool.map_props_remover.0",    "Left Click: Remove  |  R: Open menu")

local function T(key)
    if MPR.T then return MPR.T(key) end
    return key
end

local function HideEnt(ent)
    if not IsValid(ent) then return end
    ent:SetNoDraw(true)
    local phys = ent:GetPhysicsObject()
    if IsValid(phys) then ent:SetSolid(SOLID_NONE) end
end

local function ShowEnt(ent)
    if not IsValid(ent) then return end
    ent:SetNoDraw(false)
    local phys = ent:GetPhysicsObject()
    if IsValid(phys) then ent:SetSolid(SOLID_VPHYSICS) end
end

local function ApplyHides()
    for idStr in pairs(MPR.Cache) do
        HideEnt(ents.GetMapCreatedEntity(tonumber(idStr)))
    end
end

local pendingClientEnts = {}
hook.Add("OnEntityCreated", "MPR_ClientIntercept", function(ent)
    if not next(MPR.Cache) then return end
    pendingClientEnts[#pendingClientEnts + 1] = ent
    if #pendingClientEnts > 1 then return end
    timer.Simple(0, function()
        for _, e in ipairs(pendingClientEnts) do
            if IsValid(e) then
                local id = e:MapCreationID()
                if id >= 0 and MPR.Cache[tostring(id)] then HideEnt(e) end
            end
        end
        pendingClientEnts = {}
    end)
end)

hook.Add("InitPostEntity", "MPR_ClientInit", function()
    ApplyHides()
end)

net.Receive("MPR_Notify", function()
    chat.AddText(Color(160, 100, 220), "[MPR+] ", color_white, net.ReadString())
end)

net.Receive("MPR_OpenMenuClient", function()
    if MPR and MPR.OpenMenu then MPR.OpenMenu() end
end)

net.Receive("MPR_List", function()
    local newCache = net.ReadTable()
    for idStr in pairs(MPR.Cache) do
        if not newCache[idStr] then
            MPR.Highlights[idStr] = nil
            ShowEnt(ents.GetMapCreatedEntity(tonumber(idStr)))
        end
    end
    MPR.Cache = newCache
    ApplyHides()
    if IsValid(MPR.Menu) then
        MPR.SelectedID = nil
        MPR_RefreshMenu()
    end
end)

concommand.Add("mpr_menu", function()
    net.Start("MPR_OpenMenu") net.SendToServer()
    if MPR.OpenMenu then MPR.OpenMenu() end
end)

concommand.Add("mpr_remove", function()
    net.Start("MPR_RemoveTrace") net.SendToServer()
end)

local _lastKey = false
hook.Add("Think", "MPR_Keybind", function()
    local cv = GetConVar("mpr_keybind")
    if not cv then return end
    local keyName = cv:GetString()
    if keyName == "" then return end
    local keyID = input.GetKeyCode(keyName)
    if keyID == 0 then return end
    local pressed = input.IsKeyDown(keyID)
    if pressed and not _lastKey then
        net.Start("MPR_OpenMenu") net.SendToServer()
        if MPR.OpenMenu then MPR.OpenMenu() end
    end
    _lastKey = pressed
end)

surface.CreateFont("MPR_Title", { font = "Segoe UI Semibold", size = 22, weight = 600 })
surface.CreateFont("MPR_Sub",   { font = "Segoe UI",          size = 14, weight = 400 })
surface.CreateFont("MPR_Body",  { font = "Segoe UI",          size = 14, weight = 400 })
surface.CreateFont("MPR_Bold",  { font = "Segoe UI Semibold", size = 14, weight = 600 })
surface.CreateFont("MPR_Small", { font = "Segoe UI",          size = 12, weight = 400 })
surface.CreateFont("MPR_Tag",   { font = "Segoe UI Semibold", size = 13, weight = 600 })
surface.CreateFont("MPR_3D",    { font = "Segoe UI Semibold", size = 18, weight = 600 })

local C = {
    bg          = Color(13, 11, 20), -- love claude for that
    bg2         = Color(20, 16, 30),
    bg3         = Color(30, 24, 44),
    border      = Color(50, 38, 75),
    accent      = Color(155, 95, 220),
    accent_hi   = Color(180, 130, 245),
    accent_dark = Color(65, 35, 110),
    accent_glow = Color(155, 95, 220, 30),
    text        = Color(230, 226, 240),
    subtext     = Color(120, 112, 150),
    dim         = Color(85, 75, 115),
    row_base    = Color(17, 14, 26),
    row_alt     = Color(22, 18, 33),
    row_hover   = Color(35, 26, 55),
    row_sel     = Color(42, 25, 68),
    btn_restore = Color(35, 120, 65),
    btn_locate  = Color(50, 42, 140),
    btn_clear   = Color(80, 48, 125),
    btn_close   = Color(110, 25, 45),
    highlight   = Color(180, 140, 255),
    white       = color_white,
    black       = Color(0, 0, 0),
}

local ROW_H = 38

local function FormatDate(ts)
    if not ts then return "—" end
    return os.date("%m/%d  %H:%M", ts)
end

local function Lerp4(t, from, to)
    return Color(
        Lerp(t, from.r, to.r),
        Lerp(t, from.g, to.g),
        Lerp(t, from.b, to.b),
        Lerp(t, from.a or 255, to.a or 255)
    )
end

local function DrawShadow(x, y, w, h, layers, alpha)
    for i = 1, layers do
        local f = i * 3
        surface.SetDrawColor(0, 0, 0, math.floor(alpha * (1 - i / layers)))
        surface.DrawOutlinedRect(x - f, y - f, w + f * 2, h + f * 2, 1)
    end
end

local function MakeBtn(parent, label, col, cb)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn._lerp = 0
    btn.Paint = function(s, w, h)
        s._lerp = Lerp(FrameTime() * 10, s._lerp, s:IsHovered() and 1 or 0)
        local bg = Lerp4(s._lerp, col, Color(math.min(col.r + 25, 255), math.min(col.g + 25, 255), math.min(col.b + 25, 255)))
        draw.RoundedBox(6, 0, 0, w, h, bg)
        draw.SimpleText(label, "MPR_Bold", w / 2, h / 2, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btn.DoClick = cb
    return btn
end

local function BuildList(scroll, statusLbl, filter)
    scroll:Clear()
    local sorted = {}
    local filt = filter and filter:lower() or ""
    for id, info in pairs(MPR.Cache) do
        if filt ~= "" then
            local hay = (id .. " " .. (info.model or "") .. " " .. (info.by or "")):lower()
            if not string.find(hay, filt, 1, true) then continue end
        end
        sorted[#sorted + 1] = { id = id, info = info }
    end
    table.sort(sorted, function(a, b) return tonumber(a.id) < tonumber(b.id) end)

    if #sorted == 0 then
        local lbl = vgui.Create("DLabel", scroll)
        lbl:Dock(TOP) lbl:SetTall(80)
        lbl:SetText(filt ~= "" and "—" or T("no_props"))
        lbl:SetFont("MPR_Body") lbl:SetTextColor(C.subtext) lbl:SetContentAlignment(5)
        return
    end

    for i, entry in ipairs(sorted) do
        local id, info = entry.id, entry.info
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP) row:SetTall(ROW_H)
        row:DockMargin(6, i == 1 and 6 or 0, 6, 2)
        row._lerp = 0

        row.Paint = function(s, w, h)
            local hovered = s:IsHovered()
            local selected = MPR.SelectedID == id
            s._lerp = Lerp(FrameTime() * 12, s._lerp, (selected and 1) or (hovered and 0.5) or 0)

            local bg = Lerp4(s._lerp, (i % 2 == 0) and C.row_alt or C.row_base, C.row_sel)
            draw.RoundedBox(6, 0, 0, w, h, bg)

            if selected then
                draw.RoundedBox(6, 0, 0, 3, h, C.accent)
            elseif MPR.Highlights[id] then
                draw.RoundedBox(6, 0, 0, 3, h, C.highlight)
            end

            draw.RoundedBox(4, 10, (h - 20) / 2, 48, 20, C.bg)
            draw.SimpleText(id, "MPR_Tag", 34, h / 2, C.accent_hi, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local model = string.match(info.model or "", "([^/]+)$") or "?"
            draw.SimpleText(model, "MPR_Body", 68, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(info.by or "?", "MPR_Small", w - 140, h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(FormatDate(info.at), "MPR_Small", w - 8, h / 2, C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        row.OnMousePressed = function(s, mc)
            if mc ~= MOUSE_LEFT then return end
            MPR.SelectedID = id
            if IsValid(statusLbl) then
                statusLbl:SetText(string.format("  #%s  ·  %s  ·  %s  ·  %s",
                    id, info.model or "?", info.by or "?", FormatDate(info.at)))
            end
        end
    end
end

function MPR_RefreshMenu()
    if not IsValid(MPR.Menu) then return end
    MPR.SelectedID = nil
    local filt = ""
    if IsValid(MPR.Menu._search) then filt = MPR.Menu._search:GetValue() end
    BuildList(MPR.Menu._scroll, MPR.Menu._statusLbl, filt)
    if IsValid(MPR.Menu._statusLbl) then
        MPR.Menu._statusLbl:SetText(next(MPR.Cache) and T("select_prop") or "")
    end
end

function MPR.OpenMenu()
    if IsValid(MPR.Menu) then MPR.Menu:Remove() end

    local W, H = 800, 580
    local HDR   = 62
    local SRCH  = 34
    local COLH  = 30
    local FOOT  = 58

    local frame = vgui.Create("DFrame")
    frame:SetSize(W, H) frame:Center()
    frame:SetTitle("") frame:SetDraggable(true)
    frame:ShowCloseButton(false) frame:MakePopup()

    frame.Paint = function(s, w, h)
        DrawShadow(0, 0, w, h, 8, 60)
        draw.RoundedBox(10, 0, 0, w, h, C.bg)
        draw.RoundedBoxEx(10, 0, 0, w, HDR, C.bg2, true, true, false, false)
        surface.SetDrawColor(C.border)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        for i = 0, 3 do
            surface.SetDrawColor(C.accent.r, C.accent.g, C.accent.b, 60 - i * 15)
            surface.DrawRect(0, HDR - 1 + i, w, 1)
        end

        draw.SimpleText("Map Props Remover+", "MPR_Title", 16, 14, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(T("subtitle"), "MPR_Small", 16, 38, C.subtext, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local count = table.Count(MPR.Cache)
        if count > 0 then
            local tag = tostring(count)
            surface.SetFont("MPR_Tag")
            local tw = surface.GetTextSize(tag)
            local bw = math.max(26, tw + 14)
            draw.RoundedBox(bw / 2, w / 2 - bw / 2, 20, bw, 22, C.accent_dark)
            draw.SimpleText(tag, "MPR_Tag", w / 2, 31, C.accent_hi, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(26, 26) closeBtn:SetPos(W - 38, (HDR - 26) / 2) closeBtn:SetText("")
    closeBtn._lerp = 0
    closeBtn.Paint = function(s, w, h)
        s._lerp = Lerp(FrameTime() * 10, s._lerp, s:IsHovered() and 1 or 0)
        local bg = Lerp4(s._lerp, C.bg3, Color(130, 30, 55))
        draw.RoundedBox(w / 2, 0, 0, w, h, bg)
        draw.SimpleText("✕", "MPR_Bold", w / 2, h / 2, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Remove() end

    local langs = {"en", "fr", "es", "de", "pt"}
    local lBtnW, lGap = 32, 3
    local lTotalW = #langs * lBtnW + (#langs - 1) * lGap
    local lStartX = W - 38 - 14 - lTotalW

    for i, code in ipairs(langs) do
        local lb = vgui.Create("DButton", frame)
        lb:SetSize(lBtnW, 22)
        lb:SetPos(lStartX + (i - 1) * (lBtnW + lGap), (HDR - 22) / 2)
        lb:SetText("")
        lb._lerp = 0
        local capturedCode = code
        lb.Paint = function(s, w, h)
            local cv = GetConVar("mpr_lang")
            local active = cv and cv:GetString() == capturedCode
            s._lerp = Lerp(FrameTime() * 10, s._lerp, (active and 1) or (s:IsHovered() and 0.4) or 0)
            local lbl = MPR.Languages and MPR.Languages[capturedCode] and MPR.Languages[capturedCode].label or capturedCode
            local bg = Lerp4(s._lerp, C.bg3, C.accent_dark)
            draw.RoundedBox(h / 2, 0, 0, w, h, bg)
            local tc = Lerp4(s._lerp, C.subtext, C.accent_hi)
            draw.SimpleText(lbl, "MPR_Small", w / 2, h / 2, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        lb.DoClick = function()
            RunConsoleCommand("mpr_lang", capturedCode)
            timer.Simple(0.05, function()
                if IsValid(frame) then frame:Remove() end
                MPR.OpenMenu()
            end)
        end
    end

    local searchPanel = vgui.Create("DPanel", frame)
    searchPanel:SetPos(0, HDR) searchPanel:SetSize(W, SRCH)
    searchPanel.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.bg2)
    end

    local searchBox = vgui.Create("DTextEntry", searchPanel)
    searchBox:SetPos(10, 5) searchBox:SetSize(W - 20, SRCH - 10)
    searchBox:SetPlaceholderText("Search by ID, model, player...")
    searchBox:SetFont("MPR_Body")
    searchBox:SetTextColor(C.text)
    searchBox:SetCursorColor(C.accent)
    searchBox.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, C.bg)
        surface.SetDrawColor(s:HasFocus() and C.accent_dark or C.border)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        s:DrawTextEntryText(C.text, C.accent, C.text)
        if s:GetValue() == "" and not s:HasFocus() then
            draw.SimpleText(s:GetPlaceholderText(), "MPR_Body", 8, h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    searchBox.OnChange = function(s)
        BuildList(frame._scroll, frame._statusLbl, s:GetValue())
    end

    local colHdr = vgui.Create("DPanel", frame)
    colHdr:SetPos(0, HDR + SRCH) colHdr:SetSize(W, COLH)
    colHdr.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.bg2)
        surface.SetDrawColor(C.border)
        surface.DrawLine(0, h - 1, w, h - 1)
        local cols = {
            { x = 34,    label = T("col_id"),    align = TEXT_ALIGN_CENTER },
            { x = 68,    label = T("col_model"), align = TEXT_ALIGN_LEFT },
            { x = w - 140, label = T("col_by"),  align = TEXT_ALIGN_LEFT },
            { x = w - 8, label = T("col_date"),  align = TEXT_ALIGN_RIGHT },
        }
        for _, col in ipairs(cols) do
            draw.SimpleText(col.label, "MPR_Bold", col.x, h / 2, C.accent, col.align, TEXT_ALIGN_CENTER)
        end
    end

    local listTop = HDR + SRCH + COLH
    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(0, listTop)
    scroll:SetSize(W, H - listTop - FOOT)
    local sbar = scroll:GetVBar()
    sbar:SetWide(4)
    sbar.Paint         = function(s, w, h) draw.RoundedBox(w / 2, 0, 0, w, h, C.bg3) end
    sbar.btnUp.Paint   = function() end
    sbar.btnDown.Paint = function() end
    sbar.btnGrip.Paint = function(s, w, h)
        draw.RoundedBox(w / 2, 0, 0, w, h, C.accent_dark)
    end

    local footer = vgui.Create("DPanel", frame)
    footer:SetPos(0, H - FOOT) footer:SetSize(W, FOOT)
    footer.Paint = function(s, w, h)
        draw.RoundedBoxEx(10, 0, 0, w, h, C.bg2, false, false, true, true)
        surface.SetDrawColor(C.border)
        surface.DrawLine(0, 0, w, 0)
    end

    local statusLbl = vgui.Create("DLabel", footer)
    statusLbl:SetPos(10, 4) statusLbl:SetSize(W - 20, 16)
    statusLbl:SetText(next(MPR.Cache) and T("select_prop") or "")
    statusLbl:SetTextColor(C.subtext) statusLbl:SetFont("MPR_Small")

    local btnY, btnH = 22, 28
    local gap = 8

    local bRestore = MakeBtn(footer, T("btn_restore"), C.btn_restore, function()
        if not MPR.SelectedID then return end
        net.Start("MPR_Restore") net.WriteString(MPR.SelectedID) net.SendToServer()
        MPR.SelectedID = nil
    end)
    bRestore:SetPos(10, btnY) bRestore:SetSize(140, btnH)

    local bHigh = MakeBtn(footer, T("btn_highlight"), C.btn_locate, function()
        if not MPR.SelectedID then return end
        local id, inf = MPR.SelectedID, MPR.Cache[MPR.SelectedID]
        if MPR.Highlights[id] then
            MPR.Highlights[id] = nil
        elseif inf and inf.pos then
            MPR.Highlights[id] = Vector(inf.pos.x, inf.pos.y, inf.pos.z)
        end
        BuildList(scroll, statusLbl, IsValid(searchBox) and searchBox:GetValue() or "")
    end)
    bHigh:SetPos(10 + 140 + gap, btnY) bHigh:SetSize(150, btnH)

    local bClear = MakeBtn(footer, T("btn_clear"), C.btn_clear, function()
        MPR.Highlights = {}
        BuildList(scroll, statusLbl, IsValid(searchBox) and searchBox:GetValue() or "")
    end)
    bClear:SetPos(10 + 140 + gap + 150 + gap, btnY) bClear:SetSize(160, btnH)

    local bClose = MakeBtn(footer, T("btn_close"), C.btn_close, function()
        frame:Remove()
    end)
    bClose:SetPos(W - 10 - 120, btnY) bClose:SetSize(120, btnH)

    frame._scroll    = scroll
    frame._statusLbl = statusLbl
    frame._search    = searchBox
    frame.OnRemove   = function() MPR.Menu = nil end
    MPR.Menu         = frame

    BuildList(scroll, statusLbl)
end

hook.Add("PostDrawOpaqueRenderables", "MPR_Highlights", function()
    if not next(MPR.Highlights) then return end
    for id, pos in pairs(MPR.Highlights) do
        if not pos then continue end
        local ang2D = Angle(0, (LocalPlayer():GetPos() - pos):Angle().y + 90, 90)

        cam.Start3D2D(pos + Vector(0, 0, 105), ang2D, 0.12)
            draw.RoundedBox(8, -130, -22, 260, 44, Color(13, 11, 20, 230))
            surface.SetDrawColor(C.highlight.r, C.highlight.g, C.highlight.b, 80)
            surface.DrawOutlinedRect(-130, -22, 260, 44, 1)
            draw.SimpleText("ID: " .. id, "MPR_3D", 0, 0, C.highlight, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()

        local inf = MPR.Cache[id]
        if inf then
            cam.Start3D2D(pos + Vector(0, 0, 68), ang2D, 0.08)
                draw.RoundedBox(6, -110, -14, 220, 28, Color(13, 11, 20, 180))
                draw.SimpleText(string.match(inf.model or "", "([^/]+)$") or "", "MPR_Body", 0, 0, C.subtext, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end

        render.SetColorMaterial()
        render.DrawWireframeBox(pos, Angle(0, 0, 0), Vector(-20, -20, 0), Vector(20, 20, 72), C.highlight, true)
    end
end)
