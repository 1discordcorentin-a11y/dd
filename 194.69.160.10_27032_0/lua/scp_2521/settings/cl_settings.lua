-- oink.industries
-- lua source: lua/scp_2521/settings/cl_settings.lua
-- Réglages (client) : menu plein écran (da.md) qui édite les convars de l'addon, ouvert depuis le menu des props
-- (onglet Utilitaires), et échanges réseau avec le serveur. Le menu affiche et demande : le serveur valide
-- chaque valeur et vérifie les permissions.
SCP_2521 = SCP_2521 or {}
SCP_2521.Settings = SCP_2521.Settings or {}

local S = SCP_2521.Settings
local UI = SCP_2521.UI
local C = UI.Colors
local MENU_PANEL = "Scp2521SettingsMenu"
local ROW_PANEL = "Scp2521SettingsRow"
local CLICK_SOUND = "buttons/button15.wav"
local FADE_DURATION = 1
local ERROR_SOUND = "buttons/button10.wav"

--- Applique le style des boutons du thème : rectangle à liseré blanc, texte blanc centré.
-- @param button DButton : bouton à styliser
-- @param getColor function : (hovered: boolean) -> Color, couleur de fond selon l'état
-- @return nil
local function StyleButton(button, getColor)
    button:SetFont(UI.FONT_BUTTON)
    button:SetTextColor(C.WHITE)
    button.Paint = function(self, w, h)
        UI.DrawBorderedRect(0, 0, w, h, getColor(self:IsHovered()), C.WHITE, 1)
    end
end

--- Applique le style des champs de saisie du thème et envoie la valeur saisie à la validation (Entrée ou perte du focus).
-- @param entry DTextEntry : champ à styliser
-- @param onSubmit function : (text: string) -> nil, appelée avec le texte saisi
-- @return nil
local function StyleEntry(entry, onSubmit)
    entry:SetFont(UI.FONT_BUTTON)
    entry:SetUpdateOnType(false)
    entry.Paint = function(self, w, h)
        UI.DrawBorderedRect(0, 0, w, h, C.BLACK, C.WHITE, 1)
        self:DrawTextEntryText(C.WHITE, C.BLUE_HOVER, C.WHITE)
    end
    entry.OnEnter = function(self) onSubmit(self:GetValue()) end

    local baseOnLoseFocus = entry.OnLoseFocus
    entry.OnLoseFocus = function(self)
        baseOnLoseFocus(self)
        onSubmit(self:GetValue())
    end
end

-- Contrôle de chaque type de réglage : crée ses éléments dans row.Control et retourne une fonction
-- (value: { value = string, min = number|nil, max = number|nil }) -> nil qui affiche la valeur reçue du serveur.
local controls = {}

--- Bouton bascule Activé / Désactivé.
-- @param row Panel : ligne du réglage
-- @return function : affichage de la valeur
controls[S.TYPE_BOOL] = function(row)
    local enabled = false
    local button = vgui.Create("DButton", row.Control)
    button:Dock(FILL)
    StyleButton(button, function(hovered)
        if hovered then return C.BLUE_HOVER end
        return enabled and C.BLUE or C.BLACK
    end)
    button.DoClick = function()
        surface.PlaySound(CLICK_SOUND)
        row:Submit(enabled and "0" or "1")
    end

    return function(state)
        enabled = state.value == "1"
        button:SetText(enabled and "#scp_2521.settings.menu.enabled" or "#scp_2521.settings.menu.disabled")
    end
end

--- Champ numérique encadré de boutons − et +.
-- @param row Panel : ligne du réglage
-- @return function : affichage de la valeur
controls[S.TYPE_INT] = function(row)
    local current = { value = "0" }

    --- Crée un bouton qui décale la valeur d'un pas, dans les bornes de la convar.
    -- @param text string : libellé du bouton
    -- @param dock number : côté d'ancrage (LEFT ou RIGHT)
    -- @param step number : pas ajouté à la valeur
    -- @return DButton : bouton créé
    local function CreateStepButton(text, dock, step)
        local button = vgui.Create("DButton", row.Control)
        button:Dock(dock)
        button:SetText(text)
        StyleButton(button, function(hovered) return hovered and C.BLUE_HOVER or C.BLACK end)
        button.DoClick = function()
            surface.PlaySound(CLICK_SOUND)
            local value = math.Clamp((tonumber(current.value) or 0) + step, current.min or -math.huge, current.max or math.huge)
            row:Submit(tostring(value))
        end
        return button
    end

    local minus = CreateStepButton("-", LEFT, -1)
    local plus = CreateStepButton("+", RIGHT, 1)
    row.Control.PerformLayout = function()
        minus:SetWide(UI.H(4.5))
        plus:SetWide(UI.H(4.5))
    end

    local entry = vgui.Create("DTextEntry", row.Control)
    entry:Dock(FILL)
    entry:SetNumeric(true)
    StyleEntry(entry, function(text) row:Submit(text) end)

    return function(state)
        current = state
        entry:SetText(state.value)
    end
end

--- Champ de saisie du code de langue.
-- @param row Panel : ligne du réglage
-- @return function : affichage de la valeur
controls[S.TYPE_LANGUAGE] = function(row)
    local entry = vgui.Create("DTextEntry", row.Control)
    entry:Dock(FILL)
    entry:SetMaximumCharCount(S.MAX_VALUE_LENGTH)
    StyleEntry(entry, function(text) row:Submit(text) end)

    return function(state)
        entry:SetText(state.value)
    end
end

local ROW = {}

--- Crée le libellé, l'aide et l'emplacement du contrôle ; leurs dimensions sont calculées dans PerformLayout.
-- @return nil
function ROW:Init()
    self.Control = vgui.Create("Panel", self)
    self.Control:Dock(RIGHT)

    self.Name = vgui.Create("DLabel", self)
    self.Name:Dock(TOP)
    self.Name:SetFont(UI.FONT_BUTTON)
    self.Name:SetTextColor(C.WHITE)

    self.Help = vgui.Create("DLabel", self)
    self.Help:Dock(FILL)
    self.Help:SetFont(UI.FONT_SMALL)
    self.Help:SetTextColor(C.WHITE)
    self.Help:SetWrap(true)
    self.Help:SetContentAlignment(7)
end

--- Associe la ligne à un réglage et crée le contrôle adapté à son type.
-- @param index number : position du réglage dans SCP_2521.Settings.List
-- @param setting table : entrée de SCP_2521.Settings.List
-- @return nil
function ROW:SetSetting(index, setting)
    self.Index = index
    self.Value = nil
    self.Name:SetText("#scp_2521.settings.menu." .. setting.Key)
    self.Help:SetText("#scp_2521.settings.menu." .. setting.Key .. "_help")
    self.Display = controls[setting.Type](self)
end

--- Affiche la valeur actuelle envoyée par le serveur.
-- @param state table : { value = string, min = number|nil, max = number|nil }
-- @return nil
function ROW:SetValue(state)
    self.Value = state.value
    self.Display(state)
end

--- Demande au serveur d'appliquer une valeur, si elle diffère de la valeur actuelle.
-- @param value string : valeur saisie
-- @return nil
function ROW:Submit(value)
    value = string.Trim(value)
    if value == "" or value == self.Value then return end

    S.RequestSet(self.Index, value)
end

--- Calcule les marges et la largeur du contrôle en pourcentage de l'écran.
-- @param w number : largeur de la ligne
-- @param h number : hauteur de la ligne
-- @return nil
function ROW:PerformLayout(w, h)
    local pad = UI.H(1)
    self:DockPadding(pad, pad, pad, pad)

    self.Name:SetTall(UI.H(3))
    self.Control:SetWide(UI.W(12))
    self.Control:DockMargin(UI.W(1), UI.H(1.5), 0, UI.H(1.5))
    self.Control:InvalidateLayout()
end

--- Dessine le fond de la ligne (ligne de liste du thème).
-- @param w number : largeur de la ligne
-- @param h number : hauteur de la ligne
-- @return nil
function ROW:Paint(w, h)
    UI.DrawBorderedRect(0, 0, w, h, C.BLACK_BTN, C.WHITE, 1)
end

vgui.Register(ROW_PANEL, ROW, "Panel")

local MENU = {}

--- Crée le bouton Quitter, le titre et la liste des réglages ; leurs dimensions sont calculées dans PerformLayout.
-- @return nil
function MENU:Init()
    self.OpenTime = SysTime()
    self:SetZPos(500)
    self:SetAlpha(0)

    self.CloseButton = vgui.Create("DButton", self)
    self.CloseButton:SetText("◀ " .. language.GetPhrase("scp_2521.settings.menu.quit"))
    self.CloseButton:SetFont(UI.FONT_SMALL)
    self.CloseButton:SetTextColor(C.CLOSE_TEXT)
    self.CloseButton.Paint = function(button, w, h)
        draw.RoundedBox(4, 0, 0, w, h, button:IsHovered() and C.CLOSE_HOVER or C.CLOSE)
    end
    self.CloseButton.DoClick = function()
        surface.PlaySound(CLICK_SOUND)
        self:Remove()
    end

    self.Title = vgui.Create("DLabel", self)
    self.Title:SetFont(UI.FONT_TITLE)
    self.Title:SetTextColor(C.WHITE)
    self.Title:SetText("#scp_2521.settings.menu.title")
    self.Title:SetContentAlignment(5)

    self.Content = vgui.Create("Panel", self)
    self.Content.Paint = function(_, w, h) UI.DrawBorderedRect(0, 0, w, h, C.PANEL, C.WHITE, 1) end

    self.List = vgui.Create("DScrollPanel", self.Content)
    self.List:Dock(FILL)

    self.Rows = {}
    for index, setting in ipairs(S.List) do
        local row = self.List:Add(ROW_PANEL)
        row:Dock(TOP)
        row:SetSetting(index, setting)
        self.Rows[index] = row
    end

    self:ApplyScreenSize()
end

--- Occupe tout l'écran à la résolution actuelle et recalcule la mise en page.
-- @return nil
function MENU:ApplyScreenSize()
    self:SetSize(ScrW(), ScrH())
    self:InvalidateLayout(true)
    for _, row in ipairs(self.Rows) do row:InvalidateLayout(true) end
end

--- Calcule les positions et tailles en pourcentage de l'écran.
-- @param w number : largeur du menu
-- @param h number : hauteur du menu
-- @return nil
function MENU:PerformLayout(w, h)
    surface.SetFont(UI.FONT_SMALL)
    local textW = surface.GetTextSize(self.CloseButton:GetText())
    self.CloseButton:SetSize(math.max(UI.H(5.6), textW + UI.H(2)), UI.H(2.8))
    self.CloseButton:SetPos(UI.H(1.5), UI.H(1.5))

    self.Title:SetSize(w, UI.H(7))
    self.Title:SetPos(0, UI.H(5))

    local contentW, contentY = UI.W(60), UI.H(13)
    self.Content:SetSize(contentW, h - contentY - UI.H(4))
    self.Content:SetPos((w - contentW) / 2, contentY)
    local pad = UI.H(1)
    self.Content:DockPadding(pad, pad, pad, pad)

    for _, row in ipairs(self.Rows) do
        row:SetTall(UI.H(12))
        row:DockMargin(0, 0, 0, UI.H(1))
    end
end

--- Affiche les valeurs actuelles envoyées par le serveur.
-- @param values table : [index] = { value = string, min = number|nil, max = number|nil }
-- @return nil
function MENU:SetValues(values)
    for index, row in ipairs(self.Rows) do
        if values[index] then row:SetValue(values[index]) end
    end
end

--- Applique le fondu d'ouverture.
-- @return nil
function MENU:Think()
    self:SetAlpha(255 * UI.FadeAlpha(self.OpenTime, FADE_DURATION))
end

--- Dessine le fond plein écran.
-- @param w number : largeur du menu
-- @param h number : hauteur du menu
-- @return nil
function MENU:Paint(w, h)
    surface.SetDrawColor(C.BLUE)
    surface.DrawRect(0, 0, w, h)
end

--- Libère la référence du menu ouvert.
-- @return nil
function MENU:OnRemove()
    if S.Menu == self then S.Menu = nil end
end

vgui.Register(MENU_PANEL, MENU, "EditablePanel")

--- Ouvre le menu des réglages, ou le rafraîchit s'il est déjà ouvert (une seule instance).
-- @param values table : [index] = { value = string, min = number|nil, max = number|nil }
-- @return nil
function SCP_2521.Settings.OpenMenu(values)
    if not IsValid(S.Menu) then
        S.Menu = vgui.Create(MENU_PANEL)
        S.Menu:MakePopup()
    end

    S.Menu:SetValues(values)
end

-- Échap ferme le menu au lieu d'afficher le menu pause.
hook.Add("OnPauseMenuShow", "scp_2521_settings_close_on_escape", function()
    if not IsValid(S.Menu) then return end

    S.Menu:Remove()
    return false
end)

hook.Add("Scp2521.UI.Rescaled", "scp_2521_settings_menu_rescale", function()
    if IsValid(S.Menu) then S.Menu:ApplyScreenSize() end
end)

hook.Add("AddToolMenuCategories", "scp_2521_settings_tool_category", function()
    spawnmenu.AddToolCategory("Utilities", "scp_2521", "#scp_2521.settings.spawnmenu.category")
end)

hook.Add("PopulateToolMenu", "scp_2521_settings_tool_menu", function()
    spawnmenu.AddToolMenuOption("Utilities", "scp_2521", "scp_2521_settings", "#scp_2521.settings.spawnmenu.option", "", "", function(panel)
        panel:Help("#scp_2521.settings.spawnmenu.help")
        local button = panel:Button("#scp_2521.settings.spawnmenu.open")
        button.DoClick = function()
            surface.PlaySound(CLICK_SOUND)
            S.RequestOpen()
        end
    end)
end)

-- Réseau : demandes d'ouverture et de modification, réception des valeurs et des refus.

--- Demande au serveur d'ouvrir le menu des réglages (le serveur vérifie les permissions).
-- @return nil
function SCP_2521.Settings.RequestOpen()
    net.Start(S.NET_REQUEST)
    net.SendToServer()
end

--- Demande au serveur de modifier un réglage (le serveur valide la valeur et les permissions).
-- @param index number : position du réglage dans SCP_2521.Settings.List
-- @param value string : nouvelle valeur
-- @return nil
function SCP_2521.Settings.RequestSet(index, value)
    net.Start(S.NET_SET)
        net.WriteUInt(index, 8)
        net.WriteString(value)
    net.SendToServer()
end

net.Receive(S.NET_STATE, function()
    local open = net.ReadBool()

    local values = {} -- [index] = { value = string, min = number|nil, max = number|nil }
    for index, setting in ipairs(S.List) do
        values[index] = { value = net.ReadString() }

        if setting.Type == S.TYPE_INT then
            values[index].min = net.ReadInt(32)
            values[index].max = net.ReadInt(32)
        end
    end

    if open then
        S.OpenMenu(values)
    elseif IsValid(S.Menu) then
        S.Menu:SetValues(values)
    end
end)

net.Receive(S.NET_ERROR, function()
    local key = net.ReadString()

    notification.AddLegacy(language.GetPhrase(key), NOTIFY_ERROR, 4)
    surface.PlaySound(ERROR_SOUND)
end)

