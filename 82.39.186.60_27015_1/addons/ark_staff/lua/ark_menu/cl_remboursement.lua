-- oink.industries
-- lua source: addons/ark_staff/lua/ark_menu/cl_remboursement.lua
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
local _CP = { Color(20, 14, 8) }

if not CLIENT then return end

local RNDX        = include("rndx.lua")
local RNDX_Draw   = RNDX.Draw
local RNDX_Mat    = RNDX.DrawMaterial
local RNDX_Shadow = RNDX.DrawShadows
local RNDX_Line   = RNDX.DrawOutlined
local RNDX_NO_TL  = RNDX.NO_TL
local RNDX_NO_TR  = RNDX.NO_TR
local RNDX_NO_BL  = RNDX.NO_BL
local RNDX_NO_BR  = RNDX.NO_BR

local MAT_GRAD = Material("vgui/gradient-d")

local baseWidth, baseHeight = 1920, 1080
local function RSX(v) return v * (ScrW() / baseWidth) end
local function RSY(v) return v * (ScrH() / baseHeight) end
local function RFS(v) return v * math.min(ScrW() / baseWidth, ScrH() / baseHeight) end

local BG_DARK     = Color(8, 9, 14)
local PANEL_BG    = Color(16, 18, 27)
local PANEL_INNER = Color(20, 22, 33)
local CARD_BG     = Color(26, 29, 42)
local CARD_HOVER  = Color(34, 38, 56)

local ACCENT      = Color(255, 120, 40)
local ACCENT_DIM  = Color(255, 120, 40, 60)
local ACCENT_SOFT = Color(255, 120, 40, 22)

local TEXT_WHITE    = Color(240, 240, 245)
local TEXT_GRAY     = Color(160, 168, 185)
local TEXT_DIM      = Color(100, 108, 125)
local TEXT_DISABLED = Color(60, 65, 80)

local SUCCESS = Color(80, 210, 120)
local DANGER  = Color(255, 70, 80)
local WARNING = Color(255, 200, 60)

local RARITY_COLORS = {
    commun     = Color(180, 180, 180),
    rare       = Color(70, 160, 255),
    epique     = Color(180, 80, 255),
    legendaire = Color(255, 200, 60),
}

surface.CreateFont("ArkRembours_Title",    { font = "Chinese Rocks Rg", size = RFS(34), weight = 500, antialias = true })
surface.CreateFont("ArkRembours_Subtitle", { font = "Chinese Rocks Rg", size = RFS(22), weight = 400, antialias = true })
surface.CreateFont("ArkRembours_Body",     { font = "Poppins", size = RFS(18), weight = 500, antialias = true })
surface.CreateFont("ArkRembours_Small",    { font = "Poppins", size = RFS(14), weight = 400, antialias = true })
surface.CreateFont("ArkRembours_Btn",      { font = "Poppins", size = RFS(16), weight = 600, antialias = true })

local _paintColor = Color(0, 0, 0, 255)
local function LerpColor(t, from, to)
    _paintColor.r = from.r + (to.r - from.r) * t
    _paintColor.g = from.g + (to.g - from.g) * t
    _paintColor.b = from.b + (to.b - from.b) * t
    _paintColor.a = 255
    return _paintColor
end

local SLOT_LABELS = {
    gants   = "Gants",
    collier = "Collier",
    bague   = "Bague",
    haut    = "Haut",
    bas     = "Bas",
    bottes  = "Bottes",
}

local function FormatTimestamp(ts)
    if not ts or ts == 0 then return "Inconnue" end
    return os.date("%d/%m/%Y %H:%M", ts)
end

local function CreateButton(parent, label, color, hoverColor)
    local btn = vgui.Create("DButton", parent)
    btn:SetText(label)
    btn:SetFont("ArkRembours_Btn")
    btn:SetTextColor(TEXT_WHITE)
    btn._lerpBg = 0
    btn._color      = color      or ACCENT
    btn._hoverColor = hoverColor or Color(math.min(255, color.r + 30), math.min(255, color.g + 30), math.min(255, color.b + 30))
    btn.Paint = function(self, w, h)
        local isEnabled = self:IsEnabled()
        local target = isEnabled and (self:IsHovered() and 1 or 0) or -1
        self._lerpBg = Lerp(FrameTime() * 12, self._lerpBg, target)
        local bgColor
        if self._lerpBg < -0.5 then
            bgColor = PANEL_BG
        else
            bgColor = LerpColor(math.max(0, self._lerpBg), self._color, self._hoverColor)
        end
        RNDX_Draw(8, 0, 0, w, h, bgColor)
        if isEnabled and self._lerpBg > 0.01 then
            RNDX_Mat(8, 0, 0, w, h, ColorAlpha(color, 70 * self._lerpBg), MAT_GRAD)
        end
        self:SetTextColor(isEnabled and TEXT_WHITE or TEXT_DISABLED)
    end
    return btn
end

function ARK_OpenRemboursementPanel(data)
    if IsValid(_ARK_RemboursPanel) then _ARK_RemboursPanel:Remove() end

    local PAD = math.floor(RSX(18))
    local CW, CH = RSX(520), RSY(520)
    local W, H = CW + PAD * 2, CH + PAD * 2

    local frame = vgui.Create("DFrame")
    frame:SetSize(W, H)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:ShowCloseButton(false)
    frame:DockPadding(PAD, PAD, PAD, PAD)
    frame:MakePopup()
    frame:SetAlpha(0)
    _ARK_RemboursPanel = frame

    frame._anim = 0
    frame.Think = function(self)
        if self._anim < 1 then
            self._anim = math.min(1, self._anim + FrameTime() * 7)
            self:SetAlpha(255 * self._anim)
        end
    end

    frame.Paint = function(self, w, h)
        local x, y, iw, ih = PAD, PAD, w - PAD * 2, h - PAD * 2
        RNDX_Shadow(14, x, y, iw, ih, Color(0, 0, 0, 230 * self._anim), PAD - 2, PAD + 28)
        RNDX_Draw(14, x, y, iw, ih, BG_DARK)
        RNDX_Draw(14, x + 1, y + 1, iw - 2, ih - 2, PANEL_BG)
        RNDX_Line(14, x, y, iw, ih, ACCENT_DIM, 1)
        RNDX_Mat(14, x, y, iw, RSY(90), ACCENT_SOFT, MAT_GRAD, RNDX_NO_BL + RNDX_NO_BR)
    end

    local header = vgui.Create("DPanel", frame)
    header:Dock(TOP)
    header:SetTall(RSY(58))
    header:DockMargin(0, 0, 0, 0)
    header.Paint = function(self, w, h)
        RNDX_Draw(10, 0, 0, w, h, PANEL_INNER)
        RNDX_Mat(10, 0, 0, w, h, ACCENT_SOFT, MAT_GRAD)
        surface.SetDrawColor(ACCENT)
        surface.DrawRect(RSX(12), h - 2, w - RSX(24), 2)
        draw.SimpleText("Remboursement", "ArkRembours_Title", RSX(16), h / 2 - RSY(5), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(data.targetName or "?", "ArkRembours_Subtitle", RSX(16), h / 2 + RSY(12), ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local closeBtn = vgui.Create("DButton", header)
    closeBtn:SetText("✕")
    closeBtn:SetFont("ArkRembours_Btn")
    closeBtn:SetTextColor(TEXT_GRAY)
    closeBtn:SetSize(RSX(30), RSY(30))
    closeBtn.Paint = function(self, w, h)
        if self:IsHovered() then
            RNDX_Draw(6, 0, 0, w, h, DANGER)
            self:SetTextColor(TEXT_WHITE)
        else
            self:SetTextColor(TEXT_DIM)
        end
    end
    closeBtn.DoClick = function() frame:Remove() end
    header.PerformLayout = function(self, w, h)
        closeBtn:SetPos(w - RSX(10) - closeBtn:GetWide(), h / 2 - closeBtn:GetTall() / 2)
    end

    local infoPanel = vgui.Create("DPanel", frame)
    infoPanel:Dock(TOP)
    infoPanel:SetTall(RSY(36))
    infoPanel:DockMargin(0, RSY(8), 0, 0)
    infoPanel.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, CARD_BG)
        draw.SimpleText("SteamID: " .. (data.targetSteamID or "?"), "ArkRembours_Small", RSX(12), h / 2, TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Mort le: " .. FormatTimestamp(data.timestamp), "ArkRembours_Small", w - RSX(12), h / 2, TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local items = data.items or {}
    local itemCount = table.Count(items)
    local hasItems = itemCount > 0

    local secTitle = vgui.Create("DPanel", frame)
    secTitle:Dock(TOP)
    secTitle:SetTall(RSY(28))
    secTitle:DockMargin(0, RSY(10), 0, 0)
    secTitle.Paint = function(self, w, h)
        RNDX_Draw(8, 0, 0, w, h, ACCENT_DIM, RNDX_NO_BL + RNDX_NO_BR)
        surface.SetDrawColor(ACCENT)
        surface.DrawRect(0, h - 2, w, 2)
        draw.SimpleText("Équipements perdus", "ArkRembours_Subtitle", RSX(10), h / 2, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if hasItems then
            local txt = itemCount .. (itemCount > 1 and " objets" or " objet")
            surface.SetFont("ArkRembours_Small")
            local tw = math.max(RSX(40), select(1, surface.GetTextSize(txt)) + RSX(16))
            RNDX_Draw(6, w - tw - RSX(8), h / 2 - RSY(9), tw, RSY(18), ACCENT)
            draw.SimpleText(txt, "ArkRembours_Small", w - tw / 2 - RSX(8), h / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:Dock(FILL)
    scroll:DockMargin(0, RSY(8), 0, RSY(8))

    local scrollBar = scroll:GetVBar()
    scrollBar:SetWide(RSX(4))
    scrollBar.Paint = function(self, w, h) RNDX_Draw(2, 0, 0, w, h, PANEL_INNER) end
    scrollBar.btnUp.Paint   = function() end
    scrollBar.btnDown.Paint = function() end
    scrollBar.btnGrip.Paint = function(self, w, h) RNDX_Draw(2, 0, 0, w, h, ACCENT) end

    if not data.hasLog then
        local noLog = vgui.Create("DPanel", scroll)
        noLog:Dock(TOP)
        noLog:SetTall(RSY(60))
        noLog:DockMargin(0, RSY(4), RSX(6), 0)
        noLog.Paint = function(self, w, h)
            RNDX_Draw(8, 0, 0, w, h, CARD_BG)
            RNDX_Line(8, 0, 0, w, h, ColorAlpha(WARNING, 60), 1)
            draw.SimpleText("Aucune mort en combat enregistrée.", "ArkRembours_Body", w / 2, h / 2, WARNING, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    elseif not hasItems then
        local noItems = vgui.Create("DPanel", scroll)
        noItems:Dock(TOP)
        noItems:SetTall(RSY(60))
        noItems:DockMargin(0, RSY(4), RSX(6), 0)
        noItems.Paint = function(self, w, h)
            RNDX_Draw(8, 0, 0, w, h, CARD_BG)
            draw.SimpleText("Aucun équipement n'a été détruit lors de cette mort.", "ArkRembours_Body", w / 2, h / 2, TEXT_GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    else
        for slot, item in pairs(items) do
            local slotLabel = SLOT_LABELS[slot] or slot
            local rarityColor = RARITY_COLORS[item.rarity] or TEXT_GRAY

            local row = vgui.Create("DPanel", scroll)
            row:Dock(TOP)
            row:SetTall(RSY(40))
            row:DockMargin(0, RSY(4), RSX(6), 0)
            row._hov = 0
            row.Paint = function(self, w, h)
                self._hov = Lerp(FrameTime() * 10, self._hov, self:IsHovered() and 1 or 0)
                local bg = self._hov > 0.01 and LerpColor(self._hov, CARD_BG, CARD_HOVER) or CARD_BG
                RNDX_Draw(8, 0, 0, w, h, bg)
                if self._hov > 0.01 then
                    RNDX_Mat(8, 0, 0, w, h, ColorAlpha(rarityColor, 26 * self._hov), MAT_GRAD)
                end
                RNDX_Draw(4, RSX(6), h / 2 - RSY(11), RSX(4), RSY(22), rarityColor)
                draw.SimpleText(slotLabel, "ArkRembours_Small", RSX(20), h / 2, TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(item.name or item.id, "ArkRembours_Body", RSX(86), h / 2, rarityColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(item.rarity or "", "ArkRembours_Small", w - RSX(12), h / 2, TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    local statusLabel = vgui.Create("DPanel", frame)
    statusLabel:Dock(BOTTOM)
    statusLabel:SetTall(RSY(24))
    statusLabel:DockMargin(0, 0, 0, RSY(4))
    statusLabel._text  = ""
    statusLabel._color = TEXT_DIM
    statusLabel.Paint = function(self, w, h)
        if self._text == "" then return end
        draw.SimpleText(self._text, "ArkRembours_Small", w / 2, h / 2, self._color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local btnRow = vgui.Create("DPanel", frame)
    btnRow:Dock(BOTTOM)
    btnRow:SetTall(RSY(44))
    btnRow:DockMargin(0, 0, 0, RSY(4))
    btnRow.Paint = function() end

    local btnClose = CreateButton(btnRow, "Fermer", Color(50, 55, 75), Color(70, 75, 100))
    btnClose:Dock(RIGHT)
    btnClose:SetWide(RSX(110))
    btnClose:DockMargin(RSX(8), RSY(4), 0, RSY(4))
    btnClose.DoClick = function() frame:Remove() end

    local btnRembours = CreateButton(btnRow, "Rembourser", SUCCESS, Color(100, 230, 140))
    btnRembours:Dock(FILL)
    btnRembours:DockMargin(0, RSY(4), 0, RSY(4))
    btnRembours:SetEnabled(data.hasLog and hasItems)

    btnRembours.DoClick = function()
        btnRembours:SetEnabled(false)
        btnClose:SetEnabled(false)

        statusLabel._text  = "Envoi en cours..."
        statusLabel._color = TEXT_GRAY

        net.Start("ARK_STAFF_Remboursement_Execute")
            net.WriteInt(data.charId, 32)
        net.SendToServer()
    end

    net.Receive("ARK_STAFF_Remboursement_Response", function()
        local ok  = net.ReadBool()
        local msg = net.ReadString()

        if IsValid(frame) then
            statusLabel._text  = msg
            statusLabel._color = ok and SUCCESS or DANGER
            btnClose:SetEnabled(true)
            if ok then
                btnRembours:SetEnabled(false)
            else
                btnRembours:SetEnabled(data.hasLog and hasItems)
            end
        end
    end)
end

