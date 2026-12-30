-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/warn/cl_warn.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(20, 20, 20) }

if not CLIENT then return end

ARK_WARN_CL = ARK_WARN_CL or {}

local THEME = (ARK and ARK.Theme and istable(ARK.Theme.Grey) and ARK.Theme.Grey) or {
    bg = Color(24, 25, 29, 250), bgSoft = Color(32, 34, 39, 245),
    panel = Color(42, 44, 50, 248), panelHover = Color(58, 61, 69, 248),
    stroke = Color(170, 175, 186, 220), strokeSoft = Color(112, 118, 130, 95),
    accent = Color(198, 203, 212, 255), accentHover = Color(226, 230, 238, 255),
    text = Color(245, 245, 245, 255), textMuted = Color(175, 180, 190, 255),
    danger = Color(190, 70, 70, 255),
}
local OK   = Color(95, 185, 125)
local WARN = Color(210, 175, 95)

local _scrH    = ScrH()
local _sCache  = {}
local function S(v)
    local c = _sCache[v]
    if c then return c end
    c = math.floor(v * (_scrH / 1080))
    _sCache[v] = c
    return c
end
local function T(c, a) return Color(c.r, c.g, c.b, a or c.a) end

local function Box(rad, x, y, w, h, col)
    if ARK_DrawRoundedBox and w > 0 and h > 0 then return ARK_DrawRoundedBox(rad, x, y, w, h, col) end
    draw.RoundedBox(rad, x, y, w, h, col)
end

local function Outline(rad, x, y, w, h, col, th)
    if ARK_DrawRoundedBoxOutlined and w > 0 and h > 0 then return ARK_DrawRoundedBoxOutlined(rad, x, y, w, h, col, th or 1) end
end

local function Panel(rad, x, y, w, h, fill, stroke)
    Box(rad, x, y, w, h, fill or THEME.panel)
    if stroke then Outline(rad, x, y, w, h, stroke, 1) end
end

local _fontCache = {}
local function Font(size, weight)
    weight = weight or "SemiBold"
    local key = size .. "|" .. weight
    local cached = _fontCache[key]
    if cached then return cached end

    local name
    if ark and ark.Font then
        name = ark:Font(size, weight)
    else
        name = "ArkWarn_" .. size .. weight
        surface.CreateFont(name, { font = "Poppins", size = S(size), weight = 600, antialias = true, extended = true })
    end
    _fontCache[key] = name
    return name
end

hook.Add("OnScreenSizeChanged", "ARK_Warn_RescaleCaches", function(_, _)
    _scrH      = ScrH()
    _sCache    = {}
    _fontCache = {}
end)

local function WarnColor(n)
    if n <= 0 then return OK end
    if n < 3 then return WARN end
    return THEME.danger
end

local function MakeButton(parent, text, onClick, kind)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b._hover = 0
    function b:Think()
        local target = self:IsHovered() and 1 or 0
        if math.abs(self._hover - target) < 0.01 then self._hover = target return end
        self._hover = Lerp(FrameTime() * 12, self._hover, target)
    end
    function b:Paint(w, h)
        local fill, stroke, txt = THEME.panel, THEME.strokeSoft, THEME.textMuted
        if kind == "accent" then
            fill, stroke, txt = T(THEME.accent, 55 + self._hover * 80), THEME.accent, THEME.accentHover
        elseif kind == "danger" then
            fill, stroke, txt = T(THEME.danger, 45 + self._hover * 70), THEME.danger, THEME.danger
        elseif kind == "ok" then
            fill, stroke, txt = T(OK, 50 + self._hover * 80), OK, OK
        elseif self._hover > 0.01 then
            fill, stroke, txt = T(THEME.panelHover, 220), T(THEME.stroke, 130), THEME.text
        end
        Panel(6, 0, 0, w, h, fill, stroke)
        draw.SimpleText(text, Font(15), w / 2, h / 2, txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        if onClick then onClick() end
    end
    return b
end

local function ThemedEntry(parent, placeholder, multiline)
    local box = vgui.Create("DPanel", parent)
    function box:Paint(w, h) Panel(6, 0, 0, w, h, THEME.bgSoft, THEME.strokeSoft) end

    local entry = vgui.Create("DTextEntry", box)
    entry:Dock(FILL)
    entry:DockMargin(S(10), multiline and S(8) or S(2), S(10), multiline and S(8) or S(2))
    entry:SetFont(Font(14))
    entry:SetDrawBackground(false)
    entry:SetTextColor(THEME.text)
    entry:SetCursorColor(THEME.text)
    entry:SetPaintBackground(false)
    if multiline then entry:SetMultiline(true) end
    entry.Paint = function(self, w, h)
        self:DrawTextEntryText(THEME.text, THEME.accent, THEME.text)
        if self:GetText() == "" then
            draw.SimpleText(placeholder or "", Font(12), 0, multiline and S(1) or h / 2, THEME.textMuted,
                TEXT_ALIGN_LEFT, multiline and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
        end
    end
    return box, entry
end

local function SectionHeader(parent, text, accentCol)
    accentCol = accentCol or THEME.accent
    local h = vgui.Create("DPanel", parent)
    h:Dock(TOP)
    h:SetTall(S(30))
    h:DockMargin(0, S(12), 0, S(8))
    function h:Paint(w, hh)
        Panel(6, 0, 0, w, hh, T(accentCol, 26), THEME.strokeSoft)
        Box(0, 0, S(4), S(4), hh, accentCol)
        draw.SimpleText(text, Font(15, "Bold"), S(14), hh / 2, THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return h
end

local function FormatDate(ts)
    if not ts or ts == 0 then return "?" end
    return os.date("%d/%m/%Y %H:%M", ts)
end

local function WarnPrompt(targetName, onConfirm)
    local pw, ph = S(460), S(230)
    local f = vgui.Create("DFrame")
    f:SetSize(pw, ph)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f:SetDraggable(true)
    function f:Paint(w, h)
        Panel(12, 0, 0, w, h, T(THEME.bg, 252), THEME.stroke)
        Panel(12, 1, 1, w - 2, h - 2, T(THEME.bgSoft, 240), THEME.strokeSoft)
        draw.SimpleText("NOUVEL AVERTISSEMENT", Font(18, "Bold"), S(20), S(20), THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Joueur : " .. (targetName or "?"), Font(12), S(20), S(42), THEME.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local box, entry = ThemedEntry(f, "Raison de l'avertissement...", true)
    box:SetPos(S(20), S(62))
    box:SetSize(pw - S(40), S(84))
    entry:RequestFocus()

    local bw, bh = S(130), S(36)
    local function submit()
        local r = string.Trim(entry:GetValue() or "")
        if r == "" then return end
        f:Remove()
        if onConfirm then onConfirm(r) end
    end

    local confirm = MakeButton(f, "Confirmer", submit, "accent")
    confirm:SetSize(bw, bh)
    confirm:SetPos(pw - S(20) - bw, ph - S(20) - bh)

    local cancel = MakeButton(f, "Annuler", function() f:Remove() end, "danger")
    cancel:SetSize(bw, bh)
    cancel:SetPos(pw - S(28) - bw * 2, ph - S(20) - bh)

    entry.OnEnter = submit
    return f
end

local FRAME, LIST, EDITOR
local CAN_ADD, CAN_DEL = false, false
local ONLINE   = {}
local SELECTED
local FILTER   = "all"
local BuildList, ShowCasier, ShowEmpty

BuildList = function()
    if not IsValid(LIST) then return end
    LIST:Clear()

    local shown = 0
    for _, info in ipairs(ONLINE) do
        local n = info.count or 0
        if FILTER == "warned" and n <= 0 then continue end
        if FILTER == "clean"  and n >  0 then continue end
        shown = shown + 1

        local b = vgui.Create("DButton", LIST)
        b:Dock(TOP); b:SetTall(S(46)); b:DockMargin(0, 0, 0, S(4)); b:SetText("")
        b._hover = 0
        function b:Think()
            local target = self:IsHovered() and 1 or 0
            if math.abs(self._hover - target) < 0.01 then self._hover = target return end
            self._hover = Lerp(FrameTime() * 12, self._hover, target)
        end
        function b:Paint(w, h)
            local selected = SELECTED and SELECTED.sid == info.sid
            local fill = selected and T(THEME.accent, 60) or T(THEME.panel, 200 + self._hover * 55)
            local stroke = selected and THEME.accent or THEME.strokeSoft
            Panel(6, 0, 0, w, h, fill, stroke)

            local cnt = info.count or 0
            local bc = WarnColor(cnt)
            Box(4, S(8), h / 2 - S(9), S(18), S(18), bc)
            draw.SimpleText(tostring(cnt), Font(12, "Bold"), S(8) + S(9), h / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText(info.name, Font(14, "SemiBold"), S(34), h / 2 - S(7),
                selected and THEME.accentHover or THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(info.sid, Font(11), S(34), h / 2 + S(9), THEME.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            net.Start("ark_warn_query"); net.WriteString(info.sid); net.SendToServer()
        end
    end

    if shown == 0 then
        local lbl = vgui.Create("DLabel", LIST)
        lbl:Dock(TOP); lbl:SetTall(S(40))
        lbl:SetFont(Font(14)); lbl:SetTextColor(THEME.textMuted)
        lbl:SetContentAlignment(5); lbl:SetText("Aucun joueur dans ce filtre")
    end
end

ShowEmpty = function()
    if not IsValid(EDITOR) then return end
    EDITOR:Clear()
    local lbl = vgui.Create("DLabel", EDITOR)
    lbl:Dock(TOP); lbl:SetTall(S(60))
    lbl:SetFont(Font(15)); lbl:SetTextColor(THEME.textMuted)
    lbl:SetContentAlignment(5)
    lbl:SetText("← Sélectionne un joueur ou recherche un SteamID")
end

local function WarnRow(parent, warn)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP); row:SetTall(S(52)); row:DockMargin(0, 0, 0, S(6))
    function row:Paint(w, h) Panel(6, 0, 0, w, h, T(THEME.panel, 230), THEME.strokeSoft) end

    local idChip = vgui.Create("DPanel", row)
    idChip:Dock(LEFT); idChip:SetWide(S(54)); idChip:DockMargin(S(8), S(9), S(8), S(9))
    function idChip:Paint(w, h)
        Panel(5, 0, 0, w, h, T(THEME.accent, 40), THEME.strokeSoft)
        draw.SimpleText("#" .. warn.id, Font(13, "Bold"), w / 2, h / 2, THEME.accentHover, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if CAN_DEL then
        local del = MakeButton(row, "Supprimer", function()
            net.Start("ark_warn_del"); net.WriteUInt(warn.id, 32); net.SendToServer()
        end, "danger")
        del:Dock(RIGHT); del:SetWide(S(104)); del:DockMargin(S(6), S(9), S(8), S(9))
    end

    local meta = "Par " .. warn.admin .. "   ·   " .. FormatDate(warn.date)

    local info = vgui.Create("DPanel", row)
    info:Dock(FILL); info:DockMargin(0, 0, S(6), 0); info:SetPaintBackground(false)
    function info:Paint(w, h)
        draw.SimpleText(warn.reason, Font(14, "SemiBold"), 0, h / 2 - S(8), THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(meta, Font(11), 0, h / 2 + S(9), THEME.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return row
end

ShowCasier = function(data)
    SELECTED = { sid = data.sid, sid64 = data.sid64, name = data.name }
    if not IsValid(EDITOR) then return end
    EDITOR:Clear()

    local invalid = (data.sid == "")
    local nWarns  = #data.warns

    local headName = data.name or "Inconnu"
    local headSub  = invalid and "SteamID invalide"
        or (data.sid .. (data.sid64 ~= "" and ("  ·  " .. data.sid64) or "") .. "  ·  " .. nWarns .. " warn(s)")

    local head = vgui.Create("DPanel", EDITOR)
    head:Dock(TOP); head:SetTall(S(54))
    function head:Paint(w, h)
        Panel(8, 0, 0, w, h, T(THEME.panel, 230), THEME.strokeSoft)
        draw.SimpleText(headName, Font(20, "Bold"), S(14), S(14), THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(headSub, Font(12), S(14), S(36), invalid and THEME.danger or THEME.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    if CAN_ADD and not invalid then
        local add = MakeButton(head, "+ Avertir", function()
            WarnPrompt(data.name, function(reason)
                net.Start("ark_warn_add")
                    net.WriteString(data.sid64 ~= "" and data.sid64 or data.sid)
                    net.WriteString(reason)
                net.SendToServer()
            end)
        end, "accent")
        add:SetSize(S(128), S(30))
        head.PerformLayout = function(self, w) add:SetPos(w - S(140), S(12)) end
    end

    if invalid then BuildList() return end

    SectionHeader(EDITOR, "Casier  ·  " .. nWarns .. " avertissement(s)", nWarns > 0 and THEME.danger or OK)

    if nWarns == 0 then
        local lbl = vgui.Create("DLabel", EDITOR)
        lbl:Dock(TOP); lbl:SetTall(S(34))
        lbl:SetFont(Font(14)); lbl:SetTextColor(OK)
        lbl:SetText("Aucun avertissement. Casier vierge.")
    else
        for _, warn in ipairs(data.warns) do WarnRow(EDITOR, warn) end
    end

    local changed = false
    for _, info in ipairs(ONLINE) do
        if info.sid == data.sid then
            if info.count ~= nWarns then info.count = nWarns; changed = true end
            break
        end
    end
    if changed and FILTER ~= "all" then BuildList() end
end

local FILTERS = {
    { id = "all",    label = "Tous" },
    { id = "warned", label = "Avec warns" },
    { id = "clean",  label = "Sans warns" },
}

local function Open()
    if IsValid(FRAME) then FRAME:Remove() end

    local w = math.min(S(1180), ScrW() * 0.92)
    local h = math.min(S(760), ScrH() * 0.9)

    local frame = vgui.Create("DFrame")
    FRAME = frame
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(true)
    frame:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(frame, function(p) p:Remove() end)
    end
    local permsList = {}
    if CAN_ADD then permsList[#permsList + 1] = "Ajout" end
    if CAN_DEL then permsList[#permsList + 1] = "Suppression" end
    local permsText = #permsList > 0 and ("Droits : Lecture, " .. table.concat(permsList, ", ")) or "Droits : Lecture seule"

    function frame:Paint(pw, ph)
        Panel(14, 0, 0, pw, ph, T(THEME.bg, 250), THEME.strokeSoft)
        Panel(14, 1, 1, pw - 2, ph - 2, T(THEME.bgSoft, 235), THEME.strokeSoft)
        draw.SimpleText("ARKAIA — AVERTISSEMENTS", Font(24, "Bold"), S(22), S(28), THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Casier des joueurs · gestion des warns · Staff", Font(13), S(22), S(48), THEME.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(permsText, Font(12), pw - S(212), S(48), THEME.textMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local headerH = S(64)

    local closeBtn = MakeButton(frame, "Fermer", function() frame:Remove() end)
    closeBtn:SetSize(S(90), S(34))
    closeBtn:SetPos(w - S(106), S(15))

    local tabsY = headerH + S(2)
    local tabsH = S(36)
    local tabW  = S(140)
    local tx    = S(16)
    for _, c in ipairs(FILTERS) do
        local cid = c.id
        local b = vgui.Create("DButton", frame)
        b:SetPos(tx, tabsY); b:SetSize(tabW, tabsH); b:SetText("")
        b._hover = 0
        function b:Think()
            local target = self:IsHovered() and 1 or 0
            if math.abs(self._hover - target) < 0.01 then self._hover = target return end
            self._hover = Lerp(FrameTime() * 12, self._hover, target)
        end
        function b:Paint(bw, bh)
            local sel = (FILTER == cid)
            local fill = sel and T(THEME.accent, 60) or T(THEME.panel, 200 + self._hover * 55)
            local stroke = sel and THEME.accent or THEME.strokeSoft
            Panel(6, 0, 0, bw, bh, fill, stroke)
            draw.SimpleText(c.label, Font(14, "SemiBold"), bw / 2, bh / 2,
                sel and THEME.accentHover or THEME.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            FILTER = cid
            BuildList()
        end
        tx = tx + tabW + S(6)
    end

    local pad   = S(16)
    local sideW = S(330)
    local bodyY = tabsY + tabsH + S(8)
    local bodyH = h - bodyY - pad

    local sideWrap = vgui.Create("DPanel", frame)
    sideWrap:SetPos(pad, bodyY); sideWrap:SetSize(sideW, bodyH)
    function sideWrap:Paint(pw, ph) Panel(10, 0, 0, pw, ph, T(THEME.panel, 230), THEME.strokeSoft) end

    local searchRow = vgui.Create("DPanel", sideWrap)
    searchRow:Dock(TOP); searchRow:SetTall(S(40)); searchRow:DockMargin(S(8), S(8), S(8), S(2))
    searchRow:SetPaintBackground(false)

    local entry  
    local function doSearch()
        local txt = string.Trim(entry and entry:GetValue() or "")
        if txt == "" then return end
        net.Start("ark_warn_query"); net.WriteString(txt); net.SendToServer()
    end

    local sbtn = MakeButton(searchRow, "Voir", doSearch, "accent")
    sbtn:Dock(RIGHT); sbtn:SetWide(S(72)); sbtn:DockMargin(S(6), 0, 0, 0)

    local box
    box, entry = ThemedEntry(searchRow, "SteamID / SteamID64...")
    box:Dock(FILL)
    entry.OnEnter = doSearch

    SectionHeader(sideWrap, "Joueurs connectés"):DockMargin(S(8), S(8), S(8), S(8))

    LIST = vgui.Create("DScrollPanel", sideWrap)
    LIST:Dock(FILL); LIST:DockMargin(S(8), 0, S(8), S(8))

    local edWrap = vgui.Create("DPanel", frame)
    edWrap:SetPos(pad + sideW + S(12), bodyY)
    edWrap:SetSize(w - sideW - pad * 2 - S(12), bodyH)
    function edWrap:Paint(pw, ph) Panel(10, 0, 0, pw, ph, T(THEME.panel, 230), THEME.strokeSoft) end

    EDITOR = vgui.Create("DScrollPanel", edWrap)
    EDITOR:Dock(FILL); EDITOR:DockMargin(S(14), S(12), S(14), S(12))

    BuildList()
    if SELECTED then
        net.Start("ark_warn_query"); net.WriteString(SELECTED.sid); net.SendToServer()
    else
        ShowEmpty()
    end
end

net.Receive("ark_warn_open", function()
    CAN_ADD = net.ReadBool()
    CAN_DEL = net.ReadBool()
    ONLINE = {}
    local n = net.ReadUInt(8)
    for i = 1, n do
        ONLINE[#ONLINE + 1] = {
            sid   = net.ReadString(),
            sid64 = net.ReadString(),
            name  = net.ReadString(),
            count = net.ReadUInt(16),
        }
    end
    SELECTED = nil
    Open()
end)

net.Receive("ark_warn_data", function()
    local data = {
        sid   = net.ReadString(),
        sid64 = net.ReadString(),
        name  = net.ReadString(),
        warns = {},
    }
    local n = net.ReadUInt(16)
    for i = 1, n do
        data.warns[#data.warns + 1] = {
            id     = net.ReadUInt(32),
            reason = net.ReadString(),
            admin  = net.ReadString(),
            date   = net.ReadUInt(32),
        }
    end
    if IsValid(FRAME) and ShowCasier then
        ShowCasier(data)
    end
end)

