-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_popups.lua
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

-- Popups ARK : remplace les derma GMod par defaut (moches) par des fenetres
-- au design du serveur -> fond BLUR + titre Chinese Rocks, boutons stylises.
-- On OVERRIDE les globales (Derma_StringRequest / Derma_Query / Derma_Message)
-- : meme signature => tous les appels existants du codebase sont restyles sans
-- rien toucher. Les MENUS contextuels (DermaMenu) sont restyles via le skin
-- derma (PaintMenu/Option/Spacer) -> couvre aussi les sous-menus.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_POPUP = ARK_POPUP or {}

-- ── Theme ───────────────────────────────────────────────────────
local COL_DIM    = Color(6, 8, 12, 200)      -- voile assombrissant
local COL_CARD   = Color(24, 26, 34, 255)    -- fond de la carte
local COL_EDGE   = Color(70, 80, 110, 255)   -- bordure
local COL_ACCENT = Color(235, 150, 55)       -- accent (orange naruto)
local COL_TXT    = Color(228, 231, 238)
local COL_MUTED  = Color(150, 156, 172)
local COL_ENTRY  = Color(16, 18, 24, 255)
local COL_BTN    = Color(46, 50, 64, 255)
local COL_BTN_H  = Color(60, 66, 84, 255)

-- ── Fonts (Chinese Rocks pour le titre, lisible pour le corps) ──
local function BuildFonts()
    local s = math.max(0.6, ScrH() / 1080)
    surface.CreateFont("ArkPopup_Title", { font = "Chinese Rocks Rg", size = math.floor(38 * s), weight = 500, antialias = true })
    surface.CreateFont("ArkPopup_Text",  { font = "Poppins",         size = math.floor(19 * s), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkPopup_Btn",   { font = "Poppins",         size = math.floor(18 * s), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkPopup_Entry", { font = "Poppins",         size = math.floor(20 * s), weight = 500, antialias = true, extended = true })
end
BuildFonts()
hook.Add("OnScreenSizeChanged", "ARK_Popup_Fonts", BuildFonts)

local function RS(n) return math.floor(n * math.max(0.6, ScrH() / 1080)) end

-- ── Bouton stylise ──────────────────────────────────────────────
local function MakeButton(parent, text, primary, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetTall(RS(38))
    b.Paint = function(self, w, h)
        local base = primary and COL_ACCENT or COL_BTN
        local col = base
        if self:IsHovered() then
            col = primary and Color(math.min(255, base.r + 20), math.min(255, base.g + 20), base.b + 10) or COL_BTN_H
        end
        draw.RoundedBox(RS(6), 0, 0, w, h, col)
        draw.SimpleText(text, "ArkPopup_Btn", w / 2, h / 2,
            primary and Color(25, 20, 12) or COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() surface.PlaySound("ui/buttonclickrelease.wav") if onClick then onClick() end end
    return b
end

-- ── Carte modale de base ────────────────────────────────────────
-- Retourne (frame, contentArea, addButtons(list)) ; blur + titre Chinese Rocks.
-- onCancel appele si on ferme via Echap / clic dehors sans action.
local function BuildModal(titleText, w, h, onClose)
    local sw, sh = ScrW(), ScrH()

    local frame = vgui.Create("DFrame")
    frame:SetSize(sw, sh)
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()
    frame:SetKeyboardInputEnabled(true)
    frame._start = SysTime()
    frame._closed = false

    local function doClose(fromAction)
        if frame._closed then return end
        frame._closed = true
        if not fromAction and onClose then onClose() end
        frame:Remove()
    end
    frame.ArkClose = doClose

    frame.Paint = function(self, fw, fh)
        Derma_DrawBackgroundBlur(self, self._start)
        surface.SetDrawColor(COL_DIM)
        surface.DrawRect(0, 0, fw, fh)
    end
    -- Echap ferme (annule).
    frame.OnKeyCodePressed = function(_, key)
        if key == KEY_ESCAPE then doClose(false) end
    end

    -- Clic hors de la carte = annuler.
    local card = vgui.Create("DPanel", frame)
    card:SetSize(w, h)
    card:Center()
    card.Paint = function(_, cw, ch)
        draw.RoundedBox(RS(10), 0, 0, cw, ch, COL_CARD)
        surface.SetDrawColor(COL_EDGE)
        surface.DrawOutlinedRect(0, 0, cw, ch, 1)
        -- barre titre
        draw.SimpleText(string.upper(titleText or "ARKAIA"), "ArkPopup_Title", RS(22), RS(26),
            COL_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(COL_ACCENT)
        surface.DrawRect(RS(22), RS(48), RS(60), RS(3))
    end

    frame.OnMousePressed = function(self, code)
        -- clic dans le vide (hors carte) -> annule
        local mx, my = self:CursorPos()
        local cx, cy = card:GetPos()
        if mx < cx or my < cy or mx > cx + card:GetWide() or my > cy + card:GetTall() then
            doClose(false)
        end
    end

    local content = vgui.Create("DPanel", card)
    content:SetPos(RS(22), RS(64))
    content:SetSize(w - RS(44), h - RS(64) - RS(58))
    content.Paint = function() end

    -- Zone boutons (bas de la carte).
    local btnRow = vgui.Create("DPanel", card)
    btnRow:SetPos(RS(22), h - RS(50))
    btnRow:SetSize(w - RS(44), RS(38))
    btnRow.Paint = function() end

    return frame, content, btnRow, doClose
end

-- Dispose des boutons dans btnRow, alignes a DROITE (le 1er = principal a droite).
local function LayoutButtons(btnRow, buttons)
    local x = btnRow:GetWide()
    local gap = RS(10)
    for _, b in ipairs(buttons) do
        b:SizeToContentsX(RS(28))
        local bw = math.max(RS(110), b:GetWide())
        b:SetWide(bw)
        x = x - bw
        b:SetPos(x, 0)
        x = x - gap
    end
end

-- ── Derma_StringRequest (question a reponse ecrite) ─────────────
function ARK_POPUP.StringRequest(title, text, default, onEnter, onCancel, okText, cancelText)
    local W, H = RS(460), RS(240)
    local frame, content, btnRow, close = BuildModal(title, W, H, function()
        if onCancel then onCancel("") end
    end)

    local lbl = vgui.Create("DLabel", content)
    lbl:Dock(TOP)
    lbl:DockMargin(0, 0, 0, RS(10))
    lbl:SetFont("ArkPopup_Text")
    lbl:SetTextColor(COL_MUTED)
    lbl:SetWrap(true)
    lbl:SetAutoStretchVertical(true)
    lbl:SetText(text or "")

    local entry = vgui.Create("DTextEntry", content)
    entry:Dock(TOP)
    entry:SetTall(RS(38))
    entry:SetFont("ArkPopup_Entry")
    entry:SetText(default or "")
    entry:SetPaintBackground(false)
    entry:SetTextColor(COL_TXT)
    entry:SetCursorColor(COL_TXT)
    entry.Paint = function(self, w, h)
        draw.RoundedBox(RS(6), 0, 0, w, h, COL_ENTRY)
        surface.SetDrawColor(self:HasFocus() and COL_ACCENT or COL_EDGE)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        self:DrawTextEntryText(COL_TXT, COL_ACCENT, COL_TXT)
    end

    local function confirm()
        local v = entry:GetValue()
        close(true)
        if onEnter then onEnter(v) end
    end

    entry.OnEnter = confirm
    timer.Simple(0, function() if IsValid(entry) then entry:RequestFocus() entry:SetCaretPos(#entry:GetValue()) end end)

    local ok = MakeButton(btnRow, okText or "OK", true, confirm)
    local no = MakeButton(btnRow, cancelText or "Annuler", false, function()
        close(true)
        if onCancel then onCancel(entry:GetValue()) end
    end)
    LayoutButtons(btnRow, { ok, no })

    return frame
end

-- ── Derma_Query (confirmation, nombre de boutons variable) ──────
function ARK_POPUP.Query(text, title, ...)
    local args = { ... }
    local W = RS(460)
    -- hauteur adaptee a la longueur du texte
    surface.SetFont("ArkPopup_Text")
    local _, th = surface.GetTextSize(text or "")
    local lines = math.max(1, math.ceil(#(text or "") / 46) + select(2, string.gsub(tostring(text or ""), "\n", "")))
    local H = RS(120) + lines * RS(22)

    local frame, content, btnRow, close = BuildModal(title, W, H)

    local lbl = vgui.Create("DLabel", content)
    lbl:Dock(FILL)
    lbl:SetFont("ArkPopup_Text")
    lbl:SetTextColor(COL_TXT)
    lbl:SetWrap(true)
    lbl:SetContentAlignment(7)
    lbl:SetText(text or "")

    -- args = { btn1text, btn1fn, btn2text, btn2fn, ... }
    local buttons = {}
    local i = 1
    while args[i] ~= nil do
        local btext = args[i]
        local bfunc = args[i + 1]
        local primary = (#buttons == 0)   -- le 1er bouton = action principale (accent)
        local b = MakeButton(btnRow, tostring(btext), primary, function()
            close(true)
            if isfunction(bfunc) then bfunc() end
        end)
        buttons[#buttons + 1] = b
        i = i + 2
    end
    if #buttons == 0 then
        buttons[1] = MakeButton(btnRow, "OK", true, function() close(true) end)
    end
    LayoutButtons(btnRow, buttons)

    return frame
end

-- ── Derma_Message (info simple) ─────────────────────────────────
function ARK_POPUP.Message(text, title, btnText)
    return ARK_POPUP.Query(text, title, btnText or "OK", function() end)
end

-- ── Override des globales (drop-in : meme signature) ────────────
Derma_StringRequest = ARK_POPUP.StringRequest
Derma_Query         = ARK_POPUP.Query
Derma_Message       = ARK_POPUP.Message

-- ── Skin des MENUS contextuels (DermaMenu + sous-menus + tiers) ─
-- On restyle le skin derma par defaut -> couvre TOUS les DMenu (projet ET
-- addons tiers) sans changer leur API AddOption/AddSubMenu.
local function SkinMenus()
    local skin = derma.GetDefaultSkin and derma.GetDefaultSkin() or (derma.SkinList and derma.SkinList["Default"])
    if not skin or skin._arkMenuSkinned then return end
    skin._arkMenuSkinned = true

    skin.fontMenu       = "ArkPopup_Btn"
    skin.Colours = skin.Colours or {}
    skin.Colours.Menu = skin.Colours.Menu or {}

    function skin:PaintMenu(panel, w, h)
        draw.RoundedBox(RS(6), 0, 0, w, h, COL_CARD)
        surface.SetDrawColor(COL_EDGE)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    function skin:PaintMenuOption(panel, w, h)
        if panel:IsHovered() then
            draw.RoundedBox(RS(4), RS(2), RS(1), w - RS(4), h - RS(2), COL_BTN_H)
        end
        if panel.GetChecked and panel:GetChecked() then
            surface.SetDrawColor(COL_ACCENT)
            surface.DrawRect(0, 0, RS(3), h)
        end
        if panel.SetTextColor then
            panel:SetTextColor(panel:IsHovered() and COL_TXT or Color(210, 214, 224))
        end
    end

    function skin:PaintMenuSpacer(panel, w, h)
        surface.SetDrawColor(COL_EDGE.r, COL_EDGE.g, COL_EDGE.b, 120)
        surface.DrawRect(RS(6), math.floor(h / 2), w - RS(12), 1)
    end
end
-- Le skin peut ne pas exister au tout premier chargement -> on retente.
SkinMenus()
timer.Simple(1, SkinMenus)
hook.Add("InitPostEntity", "ARK_Popup_SkinMenus", SkinMenus)

print("[ARK] Popups stylises charges (blur + Chinese Rocks).")

