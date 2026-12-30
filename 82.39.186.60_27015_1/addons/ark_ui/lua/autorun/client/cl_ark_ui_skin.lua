-- oink.industries
-- lua source: addons/ark_ui/lua/autorun/client/cl_ark_ui_skin.lua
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

-- ============================================================================
--  ARK_UI — LA CHARTE APPLIQUÉE PARTOUT (skin Derma)
--
--  Réécrire 117 fichiers d'interface à la main serait long ET risqué. On
--  attaque à la source : le SKIN que GMod utilise pour dessiner tous les
--  panels standards. Un addon qui crée un DFrame, un DButton, un DTextEntry,
--  une DComboBox, une DListView… hérite de la charte sans être touché.
--
--  Ce qui n'est PAS couvert : les panels qui définissent leur propre `Paint`
--  (ils shuntent le skin par construction). Ceux-là se convertissent un par un
--  avec les composants de cl_ark_ui.lua.
--
--  Choix assumé : on restyle les FORMES et les COULEURS, pas les polices. Un
--  changement de police global décalerait des mises en page calées au pixel
--  dans des dizaines d'addons. La typographie ARK s'applique à la conversion.
-- ============================================================================

if not CLIENT then return end
if not ARK_UI then return end

local UI = ARK_UI
local S  = UI.S

-- couleurs scratch (le skin est un chemin de rendu : zéro allocation)
local sc1, sc2 = Color(0, 0, 0), Color(0, 0, 0)
local function C(sc, col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, a or col.a
    return sc
end
local function Mix(sc, a, b, t)
    t = math.Clamp(t, 0, 1)
    sc.r = a.r + (b.r - a.r) * t
    sc.g = a.g + (b.g - a.g) * t
    sc.b = a.b + (b.b - a.b) * t
    sc.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc
end

-- animation de survol STOCKÉE SUR LE PANEL : le skin n'a pas d'état à lui
local function Hover(panel, on)
    panel._arkHov = UI.Approach(panel._arkHov or 0, on and 1 or 0, FrameTime(), 14)
    return panel._arkHov
end

local function Skin()
    local skin = derma.GetDefaultSkin and derma.GetDefaultSkin()
        or (derma.SkinList and derma.SkinList["Default"])
    if not skin or skin._arkUISkinned then return end
    skin._arkUISkinned = true

    -- ── textes ──────────────────────────────────────────────────────────
    skin.Colours = skin.Colours or {}
    local col = skin.Colours
    col.Label = col.Label or {}
    col.Label.Default = UI.TEXT
    col.Label.Bright  = UI.WHITE
    col.Label.Dark    = UI.MUTED
    col.Label.Highlight = UI.WHITE

    col.Button = col.Button or {}
    for _, k in ipairs({ "Normal", "Hovered", "Down", "Disabled" }) do
        col.Button[k] = k == "Disabled" and UI.DIM or UI.TEXT
    end

    col.Tree = col.Tree or {}
    -- sélection = pastille d'accent : le texte passe en noir pour rester lisible
    col.Tree.Normal, col.Tree.Hover, col.Tree.Selected = UI.TEXT, UI.WHITE, UI.BLACK

    col.Category = col.Category or {}
    col.Category.Header = col.Category.Header or {}
    col.Category.Header.Normal = UI.TEXT

    col.Window = col.Window or {}
    col.Window.TitleActive   = UI.TEXT
    col.Window.TitleInactive = UI.MUTED

    -- ── fenêtres ────────────────────────────────────────────────────────
    function skin:PaintFrame(panel, w, h)
        UI.Shadow(S(UI.R.lg), 0, 0, w, h, C(sc1, UI.SHADOW, 220), S(30), S(40))
        UI.Draw(S(UI.R.lg), 0, 0, w, h, UI.SURFACE)
        UI.Out(S(UI.R.lg), 0, 0, w, h, UI.BORDER, 1)
        -- bandeau de titre discret + trait d'accent
        UI.Draw(S(UI.R.lg), 0, 0, w, S(34), C(sc2, UI.ACCENT, 16), UI.NO_BL + UI.NO_BR)
        UI.Draw(S(UI.R.pill), S(14), S(14), S(28), S(3), C(sc1, UI.ACCENT, 220))
    end

    function skin:PaintWindowCloseButton(panel, w, h)
        local t = Hover(panel, panel:IsHovered())
        UI.Draw(S(UI.R.sm), 0, 0, w, h, Mix(sc1, UI.SURFACE_2, UI.DANGER, t))
        draw.SimpleText("✕", "DermaDefault", w * 0.5, h * 0.5,
            Mix(sc2, UI.MUTED, UI.WHITE, t), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    skin.PaintWindowMinimizeButton = function() end
    skin.PaintWindowMaximizeButton = function() end

    -- ── surfaces ────────────────────────────────────────────────────────
    function skin:PaintPanel(panel, w, h)
        if panel.m_bBackground == false then return end
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
    end

    function skin:PaintCategoryList(panel, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
    end

    function skin:PaintCollapsibleCategory(panel, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
    end

    function skin:PaintCategoryHeader(panel, w, h)
        UI.Draw(S(UI.R.sm), 0, 0, w, h, C(sc1, UI.ACCENT, 30))
    end

    -- ── boutons ─────────────────────────────────────────────────────────
    function skin:PaintButton(panel, w, h)
        if panel.m_bBackground == false then return end
        local t = Hover(panel, panel:IsHovered() and panel:IsEnabled())
        local base = UI.SURFACE_2
        if not panel:IsEnabled() then
            base = C(sc2, UI.SURFACE_2, 120)
        elseif panel:IsDown() or panel.m_bSelected then
            base = UI.ACCENT
        end
        UI.Draw(S(UI.R.md), 0, 0, w, h, Mix(sc1, base, UI.SURFACE_3, t))
        if panel:IsEnabled() and t > 0.02 then
            UI.Out(S(UI.R.md), 0, 0, w, h, Mix(sc2, UI.BORDER, UI.ACCENT, t), 1)
        end
    end

    -- ── champs de saisie ────────────────────────────────────────────────
    function skin:PaintTextEntry(panel, w, h)
        local focus = panel:HasFocus()
        panel._arkFoc = UI.Approach(panel._arkFoc or 0, focus and 1 or 0, FrameTime(), 14)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.INPUT)
        UI.Out(S(UI.R.md), 0, 0, w, h, Mix(sc1, UI.BORDER, UI.ACCENT, panel._arkFoc), 1)
        panel:DrawTextEntryText(
            panel.m_colText or UI.TEXT,
            panel.m_colHighlight or C(sc2, UI.ACCENT, 120),
            panel.m_colCursor or UI.TEXT)
    end

    function skin:PaintComboBox(panel, w, h)
        local t = Hover(panel, panel:IsHovered())
        UI.Draw(S(UI.R.md), 0, 0, w, h, Mix(sc1, UI.INPUT, UI.SURFACE_2, t))
        UI.Out(S(UI.R.md), 0, 0, w, h, Mix(sc2, UI.BORDER, UI.ACCENT, t), 1)
    end

    function skin:PaintComboDownArrow(panel, w, h)
        draw.SimpleText("▾", "DermaDefault", w * 0.5, h * 0.5, UI.MUTED,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    function skin:PaintNumberUp(panel, w, h)
        draw.SimpleText("▴", "DermaDefault", w * 0.5, h * 0.5, UI.MUTED,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function skin:PaintNumberDown(panel, w, h)
        draw.SimpleText("▾", "DermaDefault", w * 0.5, h * 0.5, UI.MUTED,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- ── cases à cocher ──────────────────────────────────────────────────
    function skin:PaintCheckBox(panel, w, h)
        local on = panel:GetChecked()
        panel._arkChk = UI.Approach(panel._arkChk or 0, on and 1 or 0, FrameTime(), 16)
        UI.Draw(S(UI.R.sm), 0, 0, w, h, Mix(sc1, UI.INPUT, UI.ACCENT, panel._arkChk))
        UI.Out(S(UI.R.sm), 0, 0, w, h, Mix(sc2, UI.BORDER, UI.ACCENT, panel._arkChk), 1)
        if panel._arkChk > 0.4 then
            draw.SimpleText("✓", "DermaDefault", w * 0.5, h * 0.5,
                C(sc1, UI.BLACK, 255 * panel._arkChk), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ── défilement ──────────────────────────────────────────────────────
    function skin:PaintVScrollBar(panel, w, h)
        UI.Draw(S(UI.R.pill), w * 0.25, 0, w * 0.5, h, C(sc1, UI.BORDER, 60))
    end
    function skin:PaintScrollBarGrip(panel, w, h)
        local t = Hover(panel, panel:IsHovered() or panel.Depressed)
        UI.Draw(S(UI.R.pill), w * 0.15, 0, w * 0.7, h,
            Mix(sc1, C(sc2, UI.ACCENT, 130), UI.ACCENT, t))
    end
    skin.PaintButtonUp, skin.PaintButtonDown = function() end, function() end
    skin.PaintButtonLeft, skin.PaintButtonRight = function() end, function() end

    -- ── onglets ─────────────────────────────────────────────────────────
    function skin:PaintPropertySheet(panel, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
    end

    function skin:PaintTab(panel, w, h)
        local active = panel:GetPropertySheet():GetActiveTab() == panel
        local t = Hover(panel, panel:IsHovered())
        UI.Draw(S(UI.R.md), 0, S(2), w, h,
            active and UI.ACCENT or Mix(sc1, UI.SURFACE, UI.SURFACE_3, t),
            UI.NO_BL + UI.NO_BR)
        if panel.SetTextColor then
            panel:SetTextColor(active and UI.BLACK or UI.MUTED)
        end
    end

    -- ── listes ──────────────────────────────────────────────────────────
    function skin:PaintListView(panel, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.INPUT)
        UI.Out(S(UI.R.md), 0, 0, w, h, UI.BORDER, 1)
    end

    function skin:PaintListViewLine(panel, w, h)
        if panel:IsSelected() then
            UI.Draw(S(UI.R.sm), 0, 0, w, h, C(sc1, UI.ACCENT, 210))
        elseif panel.Hovered then
            UI.Draw(S(UI.R.sm), 0, 0, w, h, UI.SURFACE_3)
        elseif panel.m_bAlt then
            UI.Draw(0, 0, 0, w, h, C(sc1, UI.SURFACE_2, 110))
        end
    end

    -- ── arbres ──────────────────────────────────────────────────────────
    --  Le menu de spawn en dépend. Sans ça son arbre garde le fond blanc du
    --  skin d'origine pendant que les libellés, eux, sont passés en clair :
    --  liste illisible. On assombrit le fond pour finir la conversion.
    function skin:PaintTree(panel, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.INPUT)
        UI.Out(S(UI.R.md), 0, 0, w, h, UI.BORDER, 1)
    end

    function skin:PaintTreeNodeButton(panel, w, h)
        if panel:IsSelected() then
            UI.Draw(S(UI.R.sm), S(2), 0, w - S(4), h, C(sc1, UI.ACCENT, 215))
        else
            local t = Hover(panel, panel.Hovered)
            if t > 0.02 then
                UI.Draw(S(UI.R.sm), S(2), 0, w - S(4), h, C(sc1, UI.SURFACE_3, 190 * t))
            end
        end
    end

    function skin:PaintExpandButton(panel, w, h)
        draw.SimpleText(panel:GetExpanded() and "▾" or "▸", "DermaDefault",
            w * 0.5, h * 0.5, UI.MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    function skin:PaintListBox(panel, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.INPUT)
    end

    function skin:PaintSelection(panel, w, h)
        UI.Draw(S(UI.R.sm), 0, 0, w, h, C(sc1, UI.ACCENT, 90))
    end

    -- ── curseurs ────────────────────────────────────────────────────────
    function skin:PaintNumSlider(panel, w, h)
        UI.Draw(S(UI.R.pill), 0, h * 0.5 - S(2), w, S(4), C(sc1, UI.BORDER, 200))
    end
    function skin:PaintSliderKnob(panel, w, h)
        local t = Hover(panel, panel:IsHovered() or panel.Depressed)
        UI.RNDX.DrawCircle(w * 0.5, h * 0.5, w * 0.5, Mix(sc1, UI.MUTED, UI.ACCENT, t))
    end

    -- ── infobulles ──────────────────────────────────────────────────────
    function skin:PaintTooltip(panel, w, h)
        UI.Shadow(S(UI.R.sm), 0, 0, w, h, C(sc1, UI.SHADOW, 200), S(14), S(18))
        UI.Draw(S(UI.R.sm), 0, 0, w, h, UI.SURFACE_3)
        UI.Out(S(UI.R.sm), 0, 0, w, h, UI.BORDER, 1)
    end

    -- ── menus contextuels (ark_core les stylait déjà : on aligne) ────────
    function skin:PaintMenu(panel, w, h)
        UI.Shadow(S(UI.R.md), 0, 0, w, h, C(sc1, UI.SHADOW, 210), S(18), S(24))
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
        UI.Out(S(UI.R.md), 0, 0, w, h, UI.BORDER, 1)
    end

    function skin:PaintMenuOption(panel, w, h)
        local t = Hover(panel, panel:IsHovered())
        if t > 0.02 then
            -- fondu de 0 a 60 sur l'alpha seul (deux C() sur la meme couleur scratch rendaient 60 d'emblee)
            UI.Draw(S(UI.R.sm), S(3), S(1), w - S(6), h - S(2), C(sc1, UI.ACCENT, 60 * t))
        end
        if panel.GetChecked and panel:GetChecked() then
            UI.Draw(S(UI.R.pill), S(4), h * 0.5 - S(6), S(3), S(12), UI.ACCENT)
        end
        if panel.SetTextColor then
            panel:SetTextColor(Mix(sc2, UI.MUTED, UI.TEXT, t))
        end
    end

    function skin:PaintMenuSpacer(panel, w, h)
        UI.Draw(0, S(8), math.floor(h * 0.5), w - S(16), 1, C(sc1, UI.BORDER, 150))
    end

    -- rafraîchit les panels déjà ouverts au moment du rechargement à chaud
    for _, pnl in ipairs(vgui.GetWorldPanel():GetChildren()) do
        if IsValid(pnl) and pnl.InvalidateLayout then pnl:InvalidateLayout(true) end
    end
end

Skin()
timer.Simple(1, Skin)
hook.Add("InitPostEntity", "ARK_UI_Skin", Skin)

