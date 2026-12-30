-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/cl_ark_info_menu.lua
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

if SAM_LOADED then return end

ARK_SAM_INFO = ARK_SAM_INFO or {}

local RNDX        = include("rndx.lua")
local RNDX_Draw   = RNDX.Draw
local RNDX_Shadow = RNDX.DrawShadows
local RNDX_NO_TR  = RNDX.NO_TR
local RNDX_NO_BR  = RNDX.NO_BR

local baseWidth, baseHeight = 1920, 1080
local function GetScale() return ScrW() / baseWidth, ScrH() / baseHeight end
local scaleX, scaleY = GetScale()
local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end
local function RFS(v) return v * math.min(scaleX, scaleY) end

local PANEL_BG      = Color(15, 22, 30)
local PANEL_INNER   = Color(20, 29, 39)
local CARD_BG       = Color(26, 37, 49)
local CARD_HOVER    = Color(34, 48, 63)

local ACCENT        = Color(64, 142, 224)
local ACCENT_HOVER  = Color(92, 168, 245)

local TEXT_WHITE    = Color(232, 239, 248)
local TEXT_GRAY     = Color(150, 165, 182)
local TEXT_DIM      = Color(98, 112, 130)

local GOLD          = Color(255, 199, 88)
local DANGER        = Color(180, 58, 58)
local DANGER_HOVER  = Color(214, 76, 76)
local DANGER_DIM    = Color(74, 32, 38)

local SUCCESS       = Color(70, 170, 90)
local SUCCESS_DIM   = Color(34, 70, 46)

local BORDER        = Color(42, 56, 72)
local SCROLL_GRIP   = Color(64, 142, 224, 150)
local SHADOW        = Color(0, 0, 0, 230)
local ROW_ALT       = Color(24, 34, 45)

local function RefreshFonts()
    surface.CreateFont("ArkSamInfo_Title",   { font = "Poppins SemiBold", size = RFS(22), weight = 600, antialias = true })
    surface.CreateFont("ArkSamInfo_Name",    { font = "Poppins SemiBold", size = RFS(17), weight = 600, antialias = true })
    surface.CreateFont("ArkSamInfo_Heading", { font = "Poppins SemiBold", size = RFS(14), weight = 600, antialias = true })
    surface.CreateFont("ArkSamInfo_Text",    { font = "Poppins",          size = RFS(13), weight = 500, antialias = true })
    surface.CreateFont("ArkSamInfo_Small",   { font = "Poppins",          size = RFS(12), weight = 500, antialias = true })
    surface.CreateFont("ArkSamInfo_Badge",   { font = "Poppins SemiBold", size = RFS(11), weight = 600, antialias = true })
end
RefreshFonts()

hook.Add("OnScreenSizeChanged", "ARK_SamInfo_Rescale", function()
    scaleX, scaleY = GetScale()
    RefreshFonts()
end)

local function NewLerp()
    local c = Color(0, 0, 0, 255)
    return function(t, from, to)
        c.r = from.r + (to.r - from.r) * t
        c.g = from.g + (to.g - from.g) * t
        c.b = from.b + (to.b - from.b) * t
        c.a = (from.a or 255) + ((to.a or 255) - (from.a or 255)) * t
        return c
    end
end

local function StyleScroll(scroll)
    local bar = scroll:GetVBar()
    bar:SetWide(RSX(6))
    bar.Paint = function() end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(self, w, h)
        RNDX_Draw(w * 0.5, 0, 0, w, h, SCROLL_GRIP)
    end
end

local function Truncate(text, font, maxW)
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxW then return text end
    while #text > 1 do
        text = string.sub(text, 1, #text - 1)
        if surface.GetTextSize(text .. "…") <= maxW then return text .. "…" end
    end
    return "…"
end

local function AddRow(parent, labelTxt, valueTxt, vColor, alt)
    local row = parent:Add("DPanel")
    row:Dock(TOP)
    row:SetTall(RSY(27))
    row:DockMargin(0, 0, 0, RSY(2))
    row.Paint = function(_, w, h)
        if alt then RNDX_Draw(6, 0, 0, w, h, ROW_ALT) end
        draw.SimpleText(labelTxt, "ArkSamInfo_Small", RSX(12), h * 0.5, TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(tostring(valueTxt or "—"), "ArkSamInfo_Text", RSX(120), h * 0.5,
            vColor or TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return row
end

local function openInfoFrame(data)
    if not data then return end
    if IsValid(ARK_SAM_INFO._panel) then ARK_SAM_INFO._panel:Remove() end

    scaleX, scaleY = GetScale()

    local W, H     = RSX(840), RSY(560)
    local pad      = RSX(18)
    local gap      = RSX(14)
    local headerH  = RSY(46)
    local contentY = pad + headerH
    local contentH = H - contentY - pad
    local leftW    = RSX(258)
    local rightX   = pad + leftW + gap
    local rightW   = W - rightX - pad

    local frame = vgui.Create("DFrame")
    frame:SetTitle("")
    frame:SetSize(W, H)
    frame:Center()
    frame:MakePopup()
    frame:ShowCloseButton(false)
    frame:SetDraggable(true)
    frame:SetDeleteOnClose(true)
    ARK_SAM_INFO._panel = frame

    frame.Paint = function(self, w, h)
        RNDX_Shadow(18, 0, 0, w, h, SHADOW, 32, 45)
        RNDX_Draw(18, 0, 0, w, h, PANEL_BG)
        draw.SimpleText("Infos joueur", "ArkSamInfo_Title", pad, pad + headerH * 0.5 - RSY(4),
            TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(data.name or "?", "ArkSamInfo_Text", pad + RSX(140), pad + headerH * 0.5 - RSY(3),
            ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        RNDX_Draw(0, pad, contentY - RSY(6), w - pad * 2, RSY(1), BORDER)
    end

    local closeBtn = frame:Add("DButton")
    local closeSz = RSX(32)
    closeBtn:SetSize(closeSz, closeSz)
    closeBtn:SetPos(W - pad - closeSz, pad + (headerH - closeSz) * 0.5)
    closeBtn:SetText("")
    closeBtn:SetCursor("hand")
    closeBtn._anim = 0
    local closeLerp = NewLerp()
    closeBtn.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, closeLerp(self._anim, PANEL_INNER, DANGER))
        draw.SimpleText("✕", "ArkSamInfo_Name", w * 0.5, h * 0.5, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() frame:Close() end

    local left = frame:Add("DPanel")
    left:SetPos(pad, contentY)
    left:SetSize(leftW, contentH)
    left.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
    end

    local chars = data.chars or {}

    local extraLines = {}
    if data.isAnim   then extraLines[#extraLines + 1] = "Animateur" end
    if data.isGerant then extraLines[#extraLines + 1] = "Gérant Anim" end

    local summary = left:Add("DPanel")
    summary:Dock(TOP)
    summary:DockMargin(RSX(12), RSY(12), RSX(12), RSY(4))
    summary:SetTall(RSY(150) + #extraLines * RSY(20))
    summary.Paint = function(_, w, h)
        local y = RSY(2)
        draw.SimpleText(Truncate(data.name or "?", "ArkSamInfo_Name", w), "ArkSamInfo_Name", 0, y, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + RSY(24)
        draw.SimpleText(data.steamid or "?", "ArkSamInfo_Small", 0, y, TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + RSY(26)
        draw.SimpleText("Groupe", "ArkSamInfo_Small", 0, y, TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(data.group or "user", "ArkSamInfo_Text", RSX(80), y, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + RSY(22)
        draw.SimpleText("Gemmes", "ArkSamInfo_Small", 0, y, TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(tostring(data.gems or 0), "ArkSamInfo_Text", RSX(80), y, GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + RSY(22)
        draw.SimpleText("HP", "ArkSamInfo_Small", 0, y, TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(("%d / %d"):format(data.hp or 0, data.maxHp or 0), "ArkSamInfo_Text", RSX(80), y, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + RSY(24)
        for _, line in ipairs(extraLines) do
            draw.SimpleText(line, "ArkSamInfo_Text", 0, y, ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            y = y + RSY(20)
        end
    end

    local sep = left:Add("DPanel")
    sep:Dock(TOP)
    sep:DockMargin(RSX(12), RSY(2), RSX(12), RSY(8))
    sep:SetTall(1)
    sep.Paint = function(_, w, h) RNDX_Draw(0, 0, 0, w, h, BORDER) end

    local charsLabel = left:Add("DPanel")
    charsLabel:Dock(TOP)
    charsLabel:DockMargin(RSX(12), 0, RSX(12), RSY(6))
    charsLabel:SetTall(RSY(20))
    charsLabel.Paint = function(_, w, h)
        draw.SimpleText(("Personnages (%d)"):format(#chars), "ArkSamInfo_Heading", 0, h * 0.5, ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local charScroll = left:Add("DScrollPanel")
    charScroll:Dock(FILL)
    charScroll:DockMargin(RSX(8), 0, RSX(6), RSY(8))
    StyleScroll(charScroll)

    local right = frame:Add("DPanel")
    right:SetPos(rightX, contentY)
    right:SetSize(rightW, contentH)
    right.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
    end

    local curDetail = nil

    local function showChar(char)
        if IsValid(curDetail) then curDetail:Remove() end
        if not char then return end

        local isDead   = tonumber(char.ark_is_dead) == 1
        local charId   = tonumber(char.ark_char_id) or 0
        local isActive = charId == (tonumber(data.activeCharId) or 0)

        local nats = {}
        for _, k in ipairs({ "nature1", "nature2", "nature3" }) do
            if char[k] and char[k] ~= "" then nats[#nats + 1] = char[k] end
        end
        local natStr  = #nats > 0 and table.concat(nats, "  /  ") or "Aucune"
        local clan    = (char.ark_clan and char.ark_clan ~= "") and char.ark_clan or "Aucun"
        local classId = (char.class_id and char.class_id ~= "") and char.class_id or "Aucune"

        curDetail = right:Add("DPanel")
        curDetail:Dock(FILL)
        curDetail:DockMargin(RSX(14), RSY(12), RSX(14), RSY(12))
        curDetail.Paint = nil

        local hdr = curDetail:Add("DPanel")
        hdr:Dock(TOP)
        hdr:SetTall(RSY(44))
        hdr:DockMargin(0, 0, 0, RSY(12))
        hdr.Paint = function(_, w, h)
            RNDX_Draw(8, 0, 0, w, h, CARD_BG)
            RNDX_Draw(8, 0, 0, RSX(3), h, isDead and DANGER or ACCENT, RNDX_NO_TR + RNDX_NO_BR)
            draw.SimpleText("#" .. charId .. "  " .. (char.ark_firstname or "?"), "ArkSamInfo_Name",
                RSX(16), h * 0.5, isDead and DANGER_HOVER or TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local bx = w - RSX(10)
            local function badge(text, col)
                surface.SetFont("ArkSamInfo_Badge")
                local tw = surface.GetTextSize(text)
                local bw = tw + RSX(18)
                bx = bx - bw
                RNDX_Draw(6, bx, h * 0.5 - RSY(11), bw, RSY(22), col)
                draw.SimpleText(text, "ArkSamInfo_Badge", bx + bw * 0.5, h * 0.5, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                bx = bx - RSX(6)
            end
            badge(isDead and "MORT" or "Vivant", isDead and DANGER or SUCCESS)
            if isActive then badge("Actif", ACCENT) end
        end

        local level   = tonumber(char.ark_level) or 0
        local sp      = tonumber(char.ark_skill_points) or 0
        local spBonus = math.max(0, sp - level)

        local function eyeShort(mat)
            if not mat or mat == "" then return "Normal" end
            return mat:match("[^/]+$") or mat
        end

        AddRow(curDetail, "Village",  char.ark_faction or "—",       nil,    false)
        AddRow(curDetail, "Clan",     clan,                           nil,    true)
        AddRow(curDetail, "Grade",    char.ark_grade or "—",          nil,    false)
        AddRow(curDetail, "Classe",   classId,                        nil,    true)
        AddRow(curDetail, "Natures",  natStr,                         nil,    false)
        AddRow(curDetail, "Sexe",     char.ark_sex or "Homme",        nil,    true)
        AddRow(curDetail, "Niveau",   tostring(level),                ACCENT, false)
        AddRow(curDetail, "SP total", tostring(sp),                   ACCENT, true)
        AddRow(curDetail, "SP bonus", tostring(spBonus), spBonus > 0 and SUCCESS or TEXT_DIM, false)
        AddRow(curDetail, "Oeil G",   eyeShort(char.ark_eye_submat_left),  TEXT_GRAY, true)
        AddRow(curDetail, "Oeil D",   eyeShort(char.ark_eye_submat_right), TEXT_GRAY, false)
    end

    local activeId  = tonumber(data.activeCharId) or 0
    local selBtn    = nil
    local firstBtn  = nil
    local activeBtn = nil

    local function selectChar(char, btn)
        if IsValid(selBtn) then selBtn._sel = false end
        selBtn = btn
        btn._sel = true
        showChar(char)
    end

    for _, char in ipairs(chars) do
        local cid    = tonumber(char.ark_char_id) or 0
        local isDead = tonumber(char.ark_is_dead) == 1
        local isAct  = cid == activeId

        local btn = charScroll:Add("DButton")
        btn:Dock(TOP)
        btn:SetTall(RSY(34))
        btn:DockMargin(RSX(4), RSY(2), RSX(4), RSY(4))
        btn:SetText("")
        btn:SetCursor("hand")
        btn._char = char
        btn._sel = false
        btn._anim = 0
        local lc = NewLerp()
        btn.Paint = function(self, w, h)
            self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
            local base = self._sel and (isDead and DANGER_DIM or (isAct and SUCCESS_DIM or CARD_HOVER)) or CARD_BG
            RNDX_Draw(8, 0, 0, w, h, lc(self._anim, base, CARD_HOVER))
            if self._sel then
                RNDX_Draw(8, 0, 0, RSX(3), h, isDead and DANGER or (isAct and SUCCESS or ACCENT), RNDX_NO_TR + RNDX_NO_BR)
            end
            local txtCol = isDead and DANGER_HOVER or (isAct and SUCCESS or TEXT_WHITE)
            draw.SimpleText("#" .. cid .. "  " .. (char.ark_firstname or "?"), "ArkSamInfo_Text",
                RSX(14), h * 0.5, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if isAct then
                draw.SimpleText("★", "ArkSamInfo_Text", w - RSX(12), h * 0.5, GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        btn.DoClick = function(self) selectChar(char, self) end

        if not firstBtn then firstBtn = btn end
        if isAct then activeBtn = btn end
    end

    if #chars == 0 then
        local empty = right:Add("DLabel")
        empty:Dock(FILL)
        empty:SetContentAlignment(5)
        empty:SetFont("ArkSamInfo_Text")
        empty:SetTextColor(TEXT_DIM)
        empty:SetText("Aucun personnage.")
    else
        timer.Simple(0, function()
            local toSelect = activeBtn or firstBtn
            if IsValid(toSelect) and IsValid(frame) then selectChar(toSelect._char, toSelect) end
        end)
    end

    return frame
end

function ARK_SAM_INFO.Open(data)
    openInfoFrame(data)
end

