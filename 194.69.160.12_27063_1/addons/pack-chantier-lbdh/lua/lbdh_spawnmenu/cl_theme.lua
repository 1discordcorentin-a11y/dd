-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_theme.lua
--[[ LBDH — Menu Q : accès à LimuleLib v3, notifications, menu contextuel, et skin Derma des panneaux
     d'options des outils.

     Refait le 10/11 avec LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib v3, pas
     simplement les convertir ») : ce fichier ne porte plus ni palette, ni polices, ni fonctions de dessin
     maison. Tout le menu lit ses couleurs dans UI.Colors au moment de dessiner, ses tailles par UI.S, ses
     polices par UI.Font (tailles sûres : 13, 14, 20), ses formes par UI.RoundRect et ses icônes par
     UI.DrawIcon (14, 16 ou 18).
     Avant : palette recopiée et éclaircie à la main, polices créées par surface.CreateFont, draw.RoundedBox
     en repli, notification.AddLegacy, DermaMenu.

     Sans la lib v3 le menu LBDH ne s'ouvre pas : c'est le menu Q de GMod qui s'ouvre (cl_menu.lua). ]]--

local SM = LBDH_SpawnMenu
SM.T = SM.T or {}
local T = SM.T

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUIGrid" }

function T.UI()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Surface1 and UI.RoundRect and UI.Font and UI.DrawIcon
        and UI.S and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Ellipsis and UI.Wrap and UI.Mix
        and UI.Alpha and UI.Anim and UI.LerpColor and UI.PC and UI.Sound) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés. Deux cas lui échappent,
     traduits ici : le texte d'attente d'un champ, que le moteur dessine lui-même, et le texte d'une
     notification, que la lib coupe en lignes avant de le dessiner. ]]
function T.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

-- Retour d'action au joueur : notification de la lib, sinon le chat.
function T.Notifier(msg, erreur)
    local L = Limule
    if L and L.Booted and not L.BootError and L.NOTIFY and istable(L.Notify) and isfunction(L.Notify.Show) then
        L.Notify.Show(T.Tr(msg), erreur and L.NOTIFY.ERROR or L.NOTIFY.INFO, 4)
        return
    end
    chat.AddText(Color(210, 160, 50), "[Menu Q] ", color_white, msg)
end

--[[ ------------------------------------------------------------------ menu contextuel
     Clic droit sur une vignette ou sur un outil. La lib n'a pas de menu contextuel : celui-ci reprend la forme
     de la liste de LimuleUISelect (boîte Surface2 bordée, lignes de 32 px qui s'éclairent au survol), posée
     sous la souris. Un clic ailleurs le referme. Il vit dans la fenêtre du menu : il se ferme avec elle.
     options = { { texte, icone, action }, "-", ... } ("-" = filet). ]]--

local contexte

function T.ContexteOuvert()
    return IsValid(contexte)
end

function T.FermerContexte()
    if IsValid(contexte) then contexte:Remove() end
    contexte = nil
end

function T.Contexte(racine, options)
    T.FermerContexte()
    local UI = T.UI()
    if not UI or not IsValid(racine) then return end
    local S = UI.S
    local police = UI.Font(13, 500)
    local ligneH, marge = S(32), S(6)
    local large, haut = S(170), marge * 2
    for _, o in ipairs(options) do
        if istable(o) then
            large = math.max(large, S(10) + S(16) + S(10) + UI.TextW(o[1], police) + S(18) + marge * 2)
            haut = haut + ligneH
        else
            haut = haut + S(9)
        end
    end

    local capteur = vgui.Create("Panel", racine)
    contexte = capteur
    capteur:SetPos(0, 0)
    capteur:SetSize(racine:GetSize())
    capteur:SetZPos(32000)
    capteur:SetMouseInputEnabled(true)
    capteur.OnMousePressed = function()
        UI.Sound("dropdown_close")
        T.FermerContexte()
    end

    local boite = vgui.Create("Panel", capteur)
    local mx, my = racine:CursorPos()
    boite:SetPos(math.Clamp(mx, S(4), math.max(S(4), racine:GetWide() - large - S(4))),
        math.Clamp(my, S(4), math.max(S(4), racine:GetTall() - haut - S(4))))
    boite:SetSize(large, haut)
    boite:DockPadding(marge, marge, marge, marge)
    boite.Paint = function(_, w, h)
        local C = UI.Colors
        UI.RoundRect(0, 0, w, h, S(8), C.Line2)
        UI.RoundRect(1, 1, w - 2, h - 2, S(8) - 1, C.Surface2)
    end

    for _, o in ipairs(options) do
        if istable(o) then
            local b = vgui.Create("DButton", boite)
            b:SetText("")
            b:Dock(TOP)
            b:SetTall(ligneH)
            b.Paint = function(s, w, h)
                local C = UI.Colors
                local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
                if hov > 0 then UI.RoundRect(0, 0, w, h, S(6), UI.Alpha(C.Surface3, 255 * hov)) end
                UI.DrawIcon(o[2] or "caret-right", S(10) + S(8), h / 2, 14, UI.LerpColor(UI.PC(s, "i"), hov, C.Text3, C.Accent))
                UI.TextMid(o[1], police, S(10) + S(16) + S(10), h / 2, UI.LerpColor(UI.PC(s, "t"), hov, C.Text2, C.Text))
                return true
            end
            b.DoClick = function()
                T.FermerContexte()
                if o[3] then o[3]() end
            end
        else
            local filet = vgui.Create("Panel", boite)
            filet:Dock(TOP)
            filet:SetTall(S(9))
            filet:SetMouseInputEnabled(false)
            filet.Paint = function(_, w, h)
                surface.SetDrawColor(UI.Colors.Line)
                surface.DrawRect(S(6), math.floor(h / 2), w - S(12), 1)
            end
        end
    end
    UI.Sound("dropdown_open")
    return capteur
end

--[[ ------------------------------------------------------------------ skin Derma
     Les panneaux d'options des outils (ControlPanel = DForm) et leurs contrôles restent ceux de GMod : ils sont
     peints par le skin du panneau racine. On en définit un sombre qui hérite du skin par défaut, pour qu'ils
     soient lisibles sur les cartes du menu : seules les couleurs et quelques fonctions de dessin changent, le
     reste (mises en page, contrôles) est celui du jeu. Ses dessins passent par la lib (UI.RoundRect,
     UI.DrawIcon, UI.Dot), couleurs lues dans UI.Colors au dessin.
     Les couleurs de texte, elles, sont lues par Derma une fois, à la création des contrôles : le skin est
     refait quand le thème ou l'échelle de la lib change (T.OublierSkin, appelé par cl_menu.lua). ]]--

local SKIN_NOM = "LBDH_SpawnMenu"
T.SkinNom = SKIN_NOM
local skinFait = false

function T.OublierSkin()
    skinFait = false
end

local function Carte(UI, x, y, w, h, fond, bord, r)
    UI.RoundRect(x, y, w, h, r, bord)
    UI.RoundRect(x + 1, y + 1, w - 2, h - 2, math.max(r - 1, 0), fond)
end

local function DefinirSkin(UI)
    local def = derma.GetNamedSkin("Default")
    if not (def and istable(def.Colours)) then return false end
    local C = UI.Colors
    local S = UI.S

    local SKIN = { Base = "Default" }
    SKIN.PrintName = "Menu Q LBDH"
    SKIN.Author = "LBDH"
    SKIN.DermaVersion = 1
    SKIN.Colours = table.Copy(def.Colours)

    SKIN.Colours.Label.Default = C.Text
    SKIN.Colours.Label.Bright = C.Text
    SKIN.Colours.Label.Dark = C.Text
    SKIN.Colours.Label.Highlight = C.Accent
    SKIN.Colours.Category.Header = C.Text
    SKIN.Colours.Category.Header_Closed = C.Text2
    SKIN.Colours.Category.Line.Text = C.Text
    SKIN.Colours.Category.Line.Text_Hover = C.Text
    SKIN.Colours.Category.Line.Text_Selected = C.OnAccent
    SKIN.Colours.Category.LineAlt.Text = C.Text
    SKIN.Colours.Category.LineAlt.Text_Hover = C.Text
    SKIN.Colours.Category.LineAlt.Text_Selected = C.OnAccent
    SKIN.Colours.Button.Normal = C.Text
    SKIN.Colours.Button.Hover = C.Text
    SKIN.Colours.Button.Down = C.Text
    SKIN.Colours.Button.Disabled = C.Text3
    SKIN.Colours.Tree.Normal = C.Text
    SKIN.Colours.Tree.Hover = C.Text
    SKIN.Colours.Tree.Selected = C.OnAccent
    SKIN.Colours.Properties.Label_Normal = C.Text
    SKIN.Colours.Properties.Label_Hover = C.Text
    SKIN.Colours.Properties.Label_Selected = C.Text
    SKIN.Colours.TooltipText = C.Text

    SKIN.text_bright = C.Text
    SKIN.text_normal = C.Text2
    SKIN.text_dark = C.Text
    SKIN.text_highlight = C.Accent
    SKIN.bg_color = C.Surface1
    SKIN.bg_color_dark = C.Bg
    SKIN.bg_color_bright = C.Surface3
    SKIN.bg_alt1 = C.Surface1
    SKIN.bg_alt2 = C.Surface2
    SKIN.listview_hover = C.Surface3
    SKIN.listview_selected = UI.Mix(C.Surface2, C.Accent, 0.35)
    SKIN.combobox_selected = SKIN.listview_selected
    SKIN.colCategoryText = C.Text
    SKIN.colCategoryTextInactive = C.Text2
    SKIN.fontCategoryHeader = UI.Font(13, 600)
    SKIN.colTextEntryBG = C.Surface2
    SKIN.colTextEntryBorder = C.Line
    SKIN.colTextEntryText = C.Text
    SKIN.colTextEntryTextHighlight = UI.Alpha(C.Accent, 110)
    SKIN.colTextEntryTextCursor = C.Accent
    SKIN.colTextEntryTextPlaceholder = C.Text3
    SKIN.colNumberWangBG = C.Surface2
    SKIN.colButtonText = C.Text
    SKIN.colButtonTextDisabled = C.Text3
    SKIN.colMenuBG = C.Surface2
    SKIN.colMenuBorder = C.Line
    SKIN.tooltip = C.Surface2

    function SKIN:PaintPanel() end
    function SKIN:PaintCategoryList() end
    function SKIN:PaintTree() end
    function SKIN:PaintNumSlider() end
    function SKIN:PaintButtonUp() end
    function SKIN:PaintButtonDown() end
    function SKIN:PaintButtonLeft() end
    function SKIN:PaintButtonRight() end
    function SKIN:PaintVScrollBar() end
    function SKIN:PaintHScrollBar() end
    function SKIN:PaintShadow() end
    function SKIN:PaintPropertySheet() end

    function SKIN:PaintScrollBarGrip(panel, w, h)
        local c = UI.Colors
        local bw = math.max(2, math.ceil(w * 0.5))
        UI.RoundRect(math.floor((w - bw) / 2), 0, bw, h, math.floor(bw / 2), (panel.Depressed or panel.Hovered) and c.Line2 or c.Surface3)
    end

    function SKIN:PaintButton(panel, w, h)
        local c = UI.Colors
        if panel.m_bBackground == false then return end
        local fond = c.Surface3
        if panel:GetDisabled() then fond = c.Surface1
        elseif panel.Depressed or panel.m_bSelected then fond = UI.Mix(c.Surface2, c.Accent, 0.45)
        elseif panel.Hovered then fond = c.Hover end
        Carte(UI, 0, 0, w, h, fond, panel.Hovered and c.Line2 or c.Line, S(6))
    end

    function SKIN:PaintComboBox(panel, w, h)
        SKIN.PaintButton(self, panel, w, h)
    end

    function SKIN:PaintTextEntry(panel, w, h)
        local c = UI.Colors
        if panel.m_bBackground ~= false then
            Carte(UI, 0, 0, w, h, c.Surface2, panel:HasFocus() and c.Accent or c.Line, S(6))
        end
        panel:DrawTextEntryText(c.Text, UI.Alpha(c.Accent, 110), c.Accent)
    end

    function SKIN:PaintNumberWang(panel, w, h)
        SKIN.PaintTextEntry(self, panel, w, h)
    end

    function SKIN:PaintCollapsibleCategory(panel, w, h)
        local c = UI.Colors
        Carte(UI, 0, 0, w, h, c.Surface1, c.Line, S(8))
    end

    function SKIN:PaintCategoryHeader(panel, w, h)
        local c = UI.Colors
        UI.RoundRect(0, 0, w, h, S(7), c.Surface3)
        local parent = panel:GetParent()
        local ouvert = IsValid(parent) and parent.GetExpanded and parent:GetExpanded()
        UI.DrawIcon(ouvert and "caret-down" or "caret-right", w - S(14), h / 2, 14, c.Text2)
    end

    function SKIN:PaintCheckBox(panel, w, h)
        local c = UI.Colors
        local coche = panel:GetChecked()
        Carte(UI, 0, 0, w, h, coche and c.Accent or c.Surface2, coche and c.Accent or c.Line2, S(4))
        if coche then UI.DrawIcon("check", w / 2, h / 2, 14, c.OnAccent, "bold") end
    end

    function SKIN:PaintSliderKnob(panel, w, h)
        local c = UI.Colors
        UI.Dot(w / 2, h / 2, math.min(w, h), (panel.Depressed or panel.Hovered) and c.AccentHover or c.Accent)
    end

    function SKIN:PaintListView(panel, w, h)
        local c = UI.Colors
        Carte(UI, 0, 0, w, h, c.Surface1, c.Line, S(6))
    end

    function SKIN:PaintListViewLine(panel, w, h)
        local c = UI.Colors
        local col
        if panel:IsSelected() then col = UI.Mix(c.Surface2, c.Accent, 0.35)
        elseif panel.Hovered then col = c.Surface3
        elseif panel.m_bAlt then col = c.Surface2 end
        if col then
            surface.SetDrawColor(col)
            surface.DrawRect(0, 0, w, h)
        end
    end

    function SKIN:PaintListViewHeaderLabel(panel, w, h)
        surface.SetDrawColor(UI.Colors.Surface3)
        surface.DrawRect(0, 0, w, h)
    end

    function SKIN:PaintMenu(panel, w, h)
        local c = UI.Colors
        Carte(UI, 0, 0, w, h, c.Surface2, c.Line2, S(8))
    end

    function SKIN:PaintMenuOption(panel, w, h)
        local c = UI.Colors
        if panel.m_bBackground and (panel.Hovered or panel.Highlight) then
            UI.RoundRect(S(4), 0, w - S(8), h, S(5), c.Surface3)
        end
        panel:SetTextStyleColor(c.Text)
    end

    function SKIN:PaintMenuSpacer(panel, w, h)
        surface.SetDrawColor(UI.Colors.Line)
        surface.DrawRect(S(8), math.floor(h / 2), w - S(16), 1)
    end

    function SKIN:PaintTooltip(panel, w, h)
        local c = UI.Colors
        Carte(UI, 0, 0, w, h, c.Surface2, c.Line2, S(6))
    end

    function SKIN:PaintTab(panel, w, h)
        local c = UI.Colors
        UI.RoundRect(0, 0, w, h, S(6), panel:IsActive() and c.Surface3 or c.Surface1)
    end

    function SKIN:PaintActiveTab(panel, w, h)
        SKIN.PaintTab(self, panel, w, h)
    end

    function SKIN:PaintWindowCloseButton() end
    function SKIN:PaintWindowMinimizeButton() end
    function SKIN:PaintWindowMaximizeButton() end

    derma.DefineSkin(SKIN_NOM, "Menu Q LBDH (sombre)", SKIN)
    return true
end

-- Nom du skin à poser sur la fenêtre, ou nil (lib absente, skin par défaut illisible : les panneaux d'outils
-- gardent alors le skin de GMod).
function T.Skin()
    if skinFait and derma.GetNamedSkin(SKIN_NOM) then return SKIN_NOM end
    local UI = T.UI()
    if not UI then return nil end
    local ok, fait = pcall(DefinirSkin, UI)
    if not ok then
        MsgN("[lbdh_spawnmenu] skin des panneaux d'outils : " .. tostring(fait))
        return nil
    end
    if not fait then return nil end
    skinFait = true
    return SKIN_NOM
end

