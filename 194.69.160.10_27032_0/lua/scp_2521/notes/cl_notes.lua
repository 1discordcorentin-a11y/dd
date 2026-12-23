-- oink.industries
-- lua source: lua/scp_2521/notes/cl_notes.lua
-- Notes (client) : affichage d'une note sous forme de feuille de papier et échanges réseau avec le serveur.
-- Le texte (avec la signature de chaque auteur) est réparti en pages, feuilletées par des marque-pages sur les côtés ;
-- la zone d'écriture occupe le bas de la feuille. Le menu affiche et demande : le serveur valide chaque ajout.
SCP_2521 = SCP_2521 or {}
SCP_2521.Notes = SCP_2521.Notes or {}

local N = SCP_2521.Notes
local UI = SCP_2521.UI
local PANEL_NAME = "Scp2521NotesMenu"
local BOOKMARK_NAME = "Scp2521NotesBookmark"
local FONT_TITLE = "scp_2521_notes_title"
local FONT_BODY = "scp_2521_notes_body"
local CLOSE_DISTANCE_FACTOR = 1.5 -- le menu se ferme si le joueur s'éloigne au-delà de UseDistance × ce facteur
local MAX_ENTRIES = 4096 -- garde-fou de lecture : bien au-delà de ce que permet la place d'un livre
local ERROR_SOUND = "buttons/button10.wav"
local PAGE_SOUND = "physics/cardboard/cardboard_box_impact_soft2.wav"
local SHEET_RATIO = 1.414 -- hauteur / largeur d'une feuille A4

local PAPER = Material("scp_2521/notes/paper.png", "smooth mips")

local COLOR_INK = Color(40, 34, 28)
local COLOR_SIGNATURE = Color(110, 90, 70)
local COLOR_MUTED = Color(140, 125, 105)
local COLOR_ERROR = Color(170, 40, 30)
local COLOR_RULE = Color(40, 34, 28, 70)
local COLOR_RIBBON_CLOSE = Color(130, 35, 30)
local COLOR_RIBBON_PAGE = Color(55, 75, 105)
local COLOR_RIBBON_MARK = Color(240, 230, 210)

local ALIGN_LEFT = TEXT_ALIGN_LEFT
local ALIGN_RIGHT = TEXT_ALIGN_RIGHT

UI.RegisterFont(FONT_TITLE, 28, 700)
UI.RegisterFont(FONT_BODY, 20, 400)

--- Compte les caractères d'un texte (UTF-8), avec repli sur le nombre d'octets si le texte est invalide.
-- @param text string : texte à mesurer
-- @return number : nombre de caractères
local function CountChars(text)
    return utf8.len(text) or #text
end

--- Tronque un texte (UTF-8) à un nombre maximum de caractères, sans couper un caractère multi-octets.
-- @param text string : texte à tronquer
-- @param maxChars number : nombre de caractères maximum (0 ou moins : texte vide)
-- @return string : texte tronqué, ou le texte d'origine s'il tient déjà dans la limite
local function TruncateChars(text, maxChars)
    if maxChars <= 0 then return "" end
    if CountChars(text) <= maxChars then return text end

    local cut = utf8.len(text) and utf8.offset(text, maxChars + 1)
    return cut and text:sub(1, cut - 1) or text:sub(1, maxChars)
end

--- Découpe un mot trop large en morceaux qui tiennent sur une ligne (coupure entre deux caractères).
-- @param word string : mot à découper
-- @param maxWidth number : largeur maximale d'une ligne en pixels
-- @return table : morceaux du mot, dans l'ordre (le dernier peut être complété par la suite du texte)
local function SplitLongWord(word, maxWidth)
    local chars = {}
    if utf8.len(word) then
        for _, code in utf8.codes(word) do chars[#chars + 1] = utf8.char(code) end
    else
        for i = 1, #word do chars[i] = word:sub(i, i) end
    end

    local pieces, piece = {}, ""
    for _, char in ipairs(chars) do
        if piece ~= "" and surface.GetTextSize(piece .. char) > maxWidth then
            pieces[#pieces + 1] = piece
            piece = ""
        end
        piece = piece .. char
    end
    pieces[#pieces + 1] = piece

    return pieces
end

--- Coupe un paragraphe en lignes qui tiennent dans une largeur donnée (police déjà sélectionnée avec surface.SetFont).
-- @param paragraph string : texte sans retour à la ligne
-- @param maxWidth number : largeur maximale d'une ligne en pixels
-- @return table : lignes de texte, dans l'ordre
local function WrapParagraph(paragraph, maxWidth)
    local lines, current = {}, ""

    for _, word in ipairs(string.Explode(" ", paragraph)) do
        local candidate = current == "" and word or current .. " " .. word
        if surface.GetTextSize(candidate) <= maxWidth then
            current = candidate
        else
            if current ~= "" then lines[#lines + 1] = current end

            local pieces = SplitLongWord(word, maxWidth)
            for i = 1, #pieces - 1 do lines[#lines + 1] = pieces[i] end
            current = pieces[#pieces]
        end
    end
    lines[#lines + 1] = current

    return lines
end

--- Construit les lignes affichées d'une note : chaque ajout, puis la signature de son auteur alignée à droite,
-- les ajouts étant séparés par une ligne vide.
-- @param entries table : liste de { author = string, text = string }
-- @param maxWidth number : largeur maximale d'une ligne en pixels
-- @return table : liste de { text = string, color = Color, align = number }
local function BuildLines(entries, maxWidth)
    surface.SetFont(FONT_BODY)

    local lines = {}
    if #entries == 0 then
        for _, text in ipairs(WrapParagraph(language.GetPhrase("scp_2521.notes.menu.empty"), maxWidth)) do
            lines[#lines + 1] = { text = text, color = COLOR_MUTED, align = ALIGN_LEFT }
        end
    end

    local signature = language.GetPhrase("scp_2521.notes.menu.signature")
    for index, entry in ipairs(entries) do
        if index > 1 then lines[#lines + 1] = { text = "", color = COLOR_INK, align = ALIGN_LEFT } end

        for _, paragraph in ipairs(string.Explode("\n", entry.text)) do
            for _, text in ipairs(WrapParagraph(paragraph, maxWidth)) do
                lines[#lines + 1] = { text = text, color = COLOR_INK, align = ALIGN_LEFT }
            end
        end
        lines[#lines + 1] = { text = string.format(signature, entry.author), color = COLOR_SIGNATURE, align = ALIGN_RIGHT }
    end

    return lines
end

--- Répartit des lignes en pages ; une ligne vide n'ouvre jamais une page.
-- @param lines table : lignes construites par BuildLines
-- @param perPage number : nombre de lignes par page (au moins 1)
-- @return table : liste de pages, chacune étant une liste de lignes (au moins une page, éventuellement vide)
local function Paginate(lines, perPage)
    local pages = { {} }

    for _, line in ipairs(lines) do
        local page = pages[#pages]
        if #page >= perPage then
            page = {}
            pages[#pages + 1] = page
        end
        if #page > 0 or line.text ~= "" then page[#page + 1] = line end
    end

    return pages
end

-- Marque-page cliquable : ruban plein dont l'extrémité libre est entaillée en V, avec un symbole clair.
-- Side : "top" (pend du haut de la feuille), "left" ou "right" (dépasse du côté de la feuille).
local BOOKMARK = {}

--- Initialise le marque-page sans texte (il dessine lui-même son symbole).
-- @return nil
function BOOKMARK:Init()
    self:SetText("")
    self.Side = "top"
    self.Color = COLOR_RIBBON_PAGE
end

--- Choisit l'orientation, la couleur et le symbole du marque-page.
-- @param side string : "top", "left" ou "right"
-- @param color Color : couleur du ruban
-- @param symbol string : "close", "previous" ou "next"
-- @return nil
function BOOKMARK:Setup(side, color, symbol)
    self.Side = side
    self.Color = color
    self.Symbol = symbol
    self:InvalidateLayout()
end

--- Précalcule le ruban (polygone en éventail depuis l'entaille, sens horaire) et le symbole.
-- @param w number : largeur du marque-page
-- @param h number : hauteur du marque-page
-- @return nil
function BOOKMARK:PerformLayout(w, h)
    self.BaseClass.PerformLayout(self, w, h)

    if self.Side == "left" then
        local notch = w * 0.3
        self.Ribbon = { { x = notch, y = h / 2 }, { x = 0, y = 0 }, { x = w, y = 0 }, { x = w, y = h }, { x = 0, y = h } }
    elseif self.Side == "right" then
        local notch = w * 0.3
        self.Ribbon = { { x = w - notch, y = h / 2 }, { x = w, y = h }, { x = 0, y = h }, { x = 0, y = 0 }, { x = w, y = 0 } }
    else
        local notch = w * 0.45
        self.Ribbon = { { x = w / 2, y = h - notch }, { x = 0, y = h }, { x = 0, y = 0 }, { x = w, y = 0 }, { x = w, y = h } }
    end

    -- Symbole centré sur la partie pleine du ruban (à l'écart de l'entaille).
    local s = math.min(w, h) * 0.22
    local cx, cy = w / 2, h / 2
    if self.Side == "left" then cx = w * 0.6 end
    if self.Side == "right" then cx = w * 0.4 end
    if self.Side == "top" then cy = h - w * 1.1 end

    if self.Symbol == "previous" then
        self.Mark = { { x = cx - s, y = cy }, { x = cx + s * 0.6, y = cy - s }, { x = cx + s * 0.6, y = cy + s } }
    elseif self.Symbol == "next" then
        self.Mark = { { x = cx + s, y = cy }, { x = cx - s * 0.6, y = cy + s }, { x = cx - s * 0.6, y = cy - s } }
    else
        self.Mark = nil
        self.CrossCenter, self.CrossSize = { x = cx, y = cy }, s
    end
end

--- Dessine le ruban, plus clair au survol, et son symbole (flèche ou croix).
-- @param w number : largeur du marque-page
-- @param h number : hauteur du marque-page
-- @return nil
function BOOKMARK:Paint(w, h)
    if not self.Ribbon then return end

    local boost = self:IsHovered() and 25 or 0
    draw.NoTexture()
    surface.SetDrawColor(self.Color.r + boost, self.Color.g + boost, self.Color.b + boost, 255)
    surface.DrawPoly(self.Ribbon)

    surface.SetDrawColor(COLOR_RIBBON_MARK)
    if self.Mark then
        surface.DrawPoly(self.Mark)
    elseif self.CrossCenter then
        local c, s = self.CrossCenter, self.CrossSize
        local thickness = math.max(2, math.Round(s * 0.35))
        surface.DrawTexturedRectRotated(c.x, c.y, s * 2.4, thickness, 45)
        surface.DrawTexturedRectRotated(c.x, c.y, s * 2.4, thickness, -45)
    end
end

vgui.Register(BOOKMARK_NAME, BOOKMARK, "DButton")

local PANEL = {}

--- Crée la feuille, ses marque-pages, la zone de texte paginée et la zone d'écriture.
-- @return nil
function PANEL:Init()
    self.Used = 0
    self.Entries = {}
    self.Pages = { {} }
    self.PageIndex = 1

    self.PreviousTab = vgui.Create(BOOKMARK_NAME, self)
    self.PreviousTab:Setup("left", COLOR_RIBBON_PAGE, "previous")
    self.PreviousTab:SetTooltip("#scp_2521.notes.menu.previous_page")
    self.PreviousTab.DoClick = function() self:TurnPage(-1) end

    self.NextTab = vgui.Create(BOOKMARK_NAME, self)
    self.NextTab:Setup("right", COLOR_RIBBON_PAGE, "next")
    self.NextTab:SetTooltip("#scp_2521.notes.menu.next_page")
    self.NextTab.DoClick = function() self:TurnPage(1) end

    self.Sheet = vgui.Create("Panel", self)
    self.Sheet.Paint = function(_, w, h) self:PaintSheet(w, h) end
    self:CreateSheetContent()

    self.CloseTab = vgui.Create(BOOKMARK_NAME, self)
    self.CloseTab:Setup("top", COLOR_RIBBON_CLOSE, "close")
    self.CloseTab:SetTooltip("#scp_2521.notes.menu.close")
    self.CloseTab.DoClick = function() self:Remove() end

    self:ApplyScreenSize()
end

--- Crée le contenu de la feuille : titre, page de texte, numéro de page, zone d'écriture et pied de page.
-- @return nil
function PANEL:CreateSheetContent()
    local sheet = self.Sheet

    self.Title = vgui.Create("DLabel", sheet)
    self.Title:SetFont(FONT_TITLE)
    self.Title:SetTextColor(COLOR_INK)
    self.Title:SetContentAlignment(5)

    self.Page = vgui.Create("Panel", sheet)
    self.Page.Paint = function(_, w) self:PaintPage(w) end
    self.Page.OnMouseWheeled = function(_, delta) self:TurnPage(delta > 0 and -1 or 1) end

    self.PageLabel = vgui.Create("DLabel", sheet)
    self.PageLabel:SetFont(FONT_BODY)
    self.PageLabel:SetTextColor(COLOR_MUTED)
    self.PageLabel:SetContentAlignment(5)

    self.Entry = vgui.Create("DTextEntry", sheet)
    self.Entry:SetMultiline(true)
    self.Entry:SetFont(FONT_BODY)
    self.Entry:SetPaintBackground(false)
    self.Entry:SetTextColor(COLOR_INK)
    self.Entry:SetCursorColor(COLOR_INK)
    self.Entry:SetHighlightColor(COLOR_RULE)
    self.Entry:SetPlaceholderColor(COLOR_MUTED)
    self.Entry:SetUpdateOnType(true)
    self.Entry:SetPlaceholderText(language.GetPhrase("scp_2521.notes.menu.placeholder"))
    self.Entry.OnValueChange = function() self:UpdateCounter() end
    -- Appelé à chaque frappe ou collage : la saisie ne peut pas dépasser la place disponible.
    self.Entry.OnChange = function()
        self:ClampEntry()
        self:UpdateCounter()
    end

    self.WriteButton = vgui.Create("DButton", sheet)
    self.WriteButton:SetFont(FONT_TITLE)
    self.WriteButton:SetText("#scp_2521.notes.menu.write")
    self.WriteButton:SetContentAlignment(6)
    self.WriteButton.Paint = function(button, w, h)
        if not button:IsHovered() or not button:IsEnabled() then return end
        surface.SetDrawColor(COLOR_INK)
        surface.DrawRect(0, h - 2, w, 2)
    end
    self.WriteButton.DoClick = function() self:Submit() end
end

--- Dimensionne et centre le menu d'après la résolution actuelle.
-- @return nil
function PANEL:ApplyScreenSize()
    local sheetH = UI.H(82)
    local sheetW = math.Round(sheetH / SHEET_RATIO)
    self.SideOut, self.TopOut = UI.H(3), UI.H(3)

    self:SetSize(sheetW + self.SideOut * 2, sheetH + self.TopOut + UI.H(1))
    self:Center()
    self:InvalidateLayout(true)
end

--- Place la feuille et les marque-pages, puis le contenu de la feuille, en pourcentage de l'écran.
-- @param w number : largeur du menu
-- @param h number : hauteur du menu
-- @return nil
function PANEL:PerformLayout(w, h)
    local side, top = self.SideOut, self.TopOut
    local sheetW, sheetH = w - side * 2, h - top - UI.H(1)

    self.Sheet:SetPos(side, top)
    self.Sheet:SetSize(sheetW, sheetH)

    local tabH = UI.H(6)
    self.PreviousTab:SetPos(0, top + UI.H(4))
    self.PreviousTab:SetSize(side, tabH)
    self.NextTab:SetPos(side + sheetW, top + UI.H(4))
    self.NextTab:SetSize(side, tabH)

    self.CloseTab:SetPos(side + UI.H(3), 0)
    self.CloseTab:SetSize(UI.H(3.2), top + UI.H(6))

    self:LayoutSheet(sheetW, sheetH)

    -- Le découpage en pages ne dépend que de la taille de la zone de texte : inutile de le refaire à chaque mise en page.
    local pageW, pageH = self.Page:GetSize()
    if pageW ~= self.LaidOutW or pageH ~= self.LaidOutH then
        self.LaidOutW, self.LaidOutH = pageW, pageH
        self:RebuildPages()
    end
end

--- Place le contenu de la feuille : titre en haut, zone d'écriture et pied de page en bas, texte entre les deux.
-- @param w number : largeur de la feuille
-- @param h number : hauteur de la feuille
-- @return nil
function PANEL:LayoutSheet(w, h)
    local marginX = math.Round(w * 0.09)
    local innerW = w - marginX * 2

    self.Title:SetPos(marginX, math.Round(h * 0.06))
    self.Title:SetSize(innerW, UI.H(4))

    local footerH = UI.H(3.5)
    local footerY = h - math.Round(h * 0.05) - footerH
    self.WriteButton:SetPos(marginX + innerW * 0.7, footerY)
    self.WriteButton:SetSize(innerW * 0.3, footerH)

    local entryH = math.Round(h * 0.2)
    local entryY = footerY - UI.H(0.5) - entryH
    self.Entry:SetPos(marginX, entryY)
    self.Entry:SetSize(innerW, entryH)
    self.RuleY = entryY - UI.H(1)

    local pageLabelH = UI.H(2.5)
    self.PageLabel:SetPos(marginX, self.RuleY - UI.H(0.5) - pageLabelH)
    self.PageLabel:SetSize(innerW, pageLabelH)

    local pageY = self.Title:GetY() + self.Title:GetTall() + UI.H(1.5)
    self.Page:SetPos(marginX, pageY)
    self.Page:SetSize(innerW, math.max(self.PageLabel:GetY() - UI.H(0.5) - pageY, 1))
    self.RuleX, self.RuleW = marginX, innerW
end

--- Dessine l'ombre portée de la feuille.
-- @param w number : largeur du menu
-- @param h number : hauteur du menu
-- @return nil
function PANEL:Paint(w, h)
    local offset = UI.H(0.6)
    surface.DrawRect(self.SideOut + offset, self.TopOut + offset, w - self.SideOut * 2, h - self.TopOut - UI.H(1))
end

--- Dessine la texture de papier et le trait qui sépare le texte de la zone d'écriture.
-- @param w number : largeur de la feuille
-- @param h number : hauteur de la feuille
-- @return nil
function PANEL:PaintSheet(w, h)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(PAPER)
    surface.DrawTexturedRect(0, 0, w, h)

    if self.RuleY then
        surface.SetDrawColor(COLOR_RULE)
        surface.DrawRect(self.RuleX, self.RuleY, self.RuleW, 1)
    end
end

--- Dessine les lignes de la page courante.
-- @param w number : largeur de la zone de texte
-- @return nil
function PANEL:PaintPage(w)
    local page = self.Pages[self.PageIndex]
    if not page then return end

    for i, line in ipairs(page) do
        local x = line.align == ALIGN_RIGHT and w or 0
        draw.SimpleText(line.text, FONT_BODY, x, (i - 1) * self.LineHeight, line.color, line.align)
    end
end

--- Associe le menu à une note et affiche son contenu à la dernière page.
-- @param ent Entity : note
-- @param entries table : liste de { author = string, text = string }
-- @return nil
function PANEL:SetNote(ent, entries)
    local cfg = N.GetKindConfig(ent)

    self.Note = ent
    self.MaxTotal = cfg.MaxTotalLength
    self.Title:SetText(language.GetPhrase(cfg.TitleKey))
    self:SetEntries(entries)
end

--- Remplace le contenu affiché et se place sur la dernière page (là où le prochain ajout apparaîtra).
-- @param entries table : liste de { author = string, text = string }
-- @return nil
function PANEL:SetEntries(entries)
    self.Entries = entries
    self.Used = 0
    for _, entry in ipairs(entries) do
        self.Used = self.Used + CountChars(entry.text)
    end

    self.PageIndex = math.huge
    self:RebuildPages()
    self:ClampEntry()
    self:UpdateCounter()
end

--- Retourne le nombre de caractères qu'un ajout peut encore contenir (limite par ajout et place restante de la note).
-- @return number : nombre de caractères autorisés, 0 si la note est pleine
function PANEL:GetAvailableChars()
    return math.max(math.min(SCP_2521.Config.Notes.MaxAppendLength, (self.MaxTotal or 0) - (self.Used or 0)), 0)
end

--- Coupe la saisie si elle dépasse la place disponible, en conservant la position du curseur si possible.
-- Simple confort d'affichage : le serveur revérifie toujours la longueur de chaque ajout.
-- @return nil
function PANEL:ClampEntry()
    local text = self.Entry:GetValue()
    local limit = self:GetAvailableChars()
    local truncated = TruncateChars(text, limit)
    if truncated == text then return end

    local caret = self.Entry:GetCaretPos()
    self.Entry:SetText(truncated)
    self.Entry:SetCaretPos(math.min(caret, CountChars(truncated)))
end

--- Recalcule les pages d'après la taille actuelle de la zone de texte, en gardant la page courante si possible.
-- @return nil
function PANEL:RebuildPages()
    surface.SetFont(FONT_BODY)
    local _, lineHeight = surface.GetTextSize("Ag")
    self.LineHeight = lineHeight

    local perPage = math.max(math.floor(self.Page:GetTall() / lineHeight), 1)
    self.Pages = Paginate(BuildLines(self.Entries, self.Page:GetWide()), perPage)
    self:ShowPage(self.PageIndex)
end

--- Affiche une page (bornée au nombre de pages) et met à jour le numéro et les marque-pages.
-- @param index number : numéro de la page souhaitée
-- @return nil
function PANEL:ShowPage(index)
    self.PageIndex = math.Clamp(index, 1, #self.Pages)
    self.PageLabel:SetText(string.format(language.GetPhrase("scp_2521.notes.menu.page"), self.PageIndex, #self.Pages))
    self.PreviousTab:SetVisible(self.PageIndex > 1)
    self.NextTab:SetVisible(self.PageIndex < #self.Pages)
end

--- Tourne la page, si une page existe dans cette direction.
-- @param step number : -1 pour la page précédente, 1 pour la suivante
-- @return nil
function PANEL:TurnPage(step)
    local target = self.PageIndex + step
    if target < 1 or target > #self.Pages then return end

    surface.PlaySound(PAGE_SOUND)
    self:ShowPage(target)
end

--- Met à jour le compteur (caractères saisis / place disponible) et active le bouton si l'ajout est possible.
-- @return nil
function PANEL:UpdateCounter()
    local length = CountChars(string.Trim(self.Entry:GetValue()))
    local valid = length > 0 and length <= self:GetAvailableChars()

    self.WriteButton:SetEnabled(valid)
    self.WriteButton:SetTextColor(valid and COLOR_INK or COLOR_MUTED)
end

--- Envoie le texte saisi au serveur. La zone de saisie est vidée quand le serveur renvoie le contenu à jour.
-- @return nil
function PANEL:Submit()
    local text = string.Trim(self.Entry:GetValue())
    if text == "" then return end

    self.Pending = true
    N.RequestAppend(self.Note, text)
end

--- Applique un contenu rafraîchi par le serveur ; vide la saisie si un ajout était en attente.
-- @param entries table : liste de { author = string, text = string }
-- @return nil
function PANEL:Refresh(entries)
    if self.Pending then
        self.Pending = false
        self.Entry:SetValue("")
    end

    self:SetEntries(entries)
end

--- Ferme le menu si la note a disparu (enlevée par SCP-2521…), si le joueur s'éloigne ou appuie sur Échap.
-- @return nil
function PANEL:Think()
    if not IsValid(self.Note) then
        self:Remove()
        return
    end

    local maxDistance = SCP_2521.Config.Notes.UseDistance * CLOSE_DISTANCE_FACTOR
    if LocalPlayer():GetPos():DistToSqr(self.Note:GetPos()) > maxDistance * maxDistance then
        self:Remove()
        return
    end

    if input.IsKeyDown(KEY_ESCAPE) then
        gui.HideGameUI()
        self:Remove()
    end
end

--- Libère la référence du menu ouvert.
-- @return nil
function PANEL:OnRemove()
    if N.Menu == self then N.Menu = nil end
end

vgui.Register(PANEL_NAME, PANEL, "EditablePanel")

--- Ouvre le menu d'une note, ou le rafraîchit s'il est déjà ouvert sur cette note (une seule instance).
-- @param ent Entity : note
-- @param entries table : liste de { author = string, text = string }
-- @return nil
function SCP_2521.Notes.OpenMenu(ent, entries)
    if IsValid(N.Menu) and N.Menu.Note == ent then
        N.Menu:Refresh(entries)
        return
    end

    if IsValid(N.Menu) then N.Menu:Remove() end

    local menu = vgui.Create(PANEL_NAME)
    menu:SetNote(ent, entries)
    menu:MakePopup()
    N.Menu = menu
end

hook.Add("Scp2521.UI.Rescaled", "scp_2521_notes_menu_rescale", function()
    if IsValid(N.Menu) then N.Menu:ApplyScreenSize() end
end)

-- Réseau : envoi des ajouts, réception du contenu à afficher et des refus.

--- Demande au serveur d'ajouter un texte à une note (le serveur valide tout).
-- @param ent Entity : note
-- @param text string : texte à ajouter
-- @return nil
function SCP_2521.Notes.RequestAppend(ent, text)
    net.Start(N.NET_APPEND)
        net.WriteEntity(ent)
        net.WriteString(text)
    net.SendToServer()
end

net.Receive(N.NET_OPEN, function()
    local ent = net.ReadEntity()
    local count = math.min(net.ReadUInt(16), MAX_ENTRIES)

    local entries = {}
    for i = 1, count do
        entries[i] = { author = net.ReadString(), text = net.ReadString() }
    end

    if N.IsNote(ent) then N.OpenMenu(ent, entries) end
end)

net.Receive(N.NET_ERROR, function()
    local key = net.ReadString()

    notification.AddLegacy(language.GetPhrase(key), NOTIFY_ERROR, 4)
    surface.PlaySound(ERROR_SOUND)
end)

