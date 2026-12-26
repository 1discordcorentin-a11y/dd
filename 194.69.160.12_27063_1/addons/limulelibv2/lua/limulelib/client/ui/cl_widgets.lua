-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/cl_widgets.lua
--[[ LimuleLib v2 — UI : widgets (constructeurs de panels stylisés). ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

local _col_menu_hover = ColorAlpha(LimuleLib.UI.Colors.ButtonHover, 255)

local function blendc(a, b, t)
    return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b))
end

-- Raccourcis vers les panels enregistrés ------------------------------------

function LimuleLib.UI.CreateButton(parent, text, func)
    local btn = vgui.Create("LimuleButton", parent)
    btn:SetText(text)
    if func then btn.DoClick = func end
    return btn
end

function LimuleLib.UI.CreateTextEntry(parent)
    return vgui.Create("LimuleTextEntry", parent)
end

function LimuleLib.UI.CreateScrollPanel(parent)
    return vgui.Create("LimuleScrollPanel", parent)
end

function LimuleLib.UI.CreateSlider(parent, min, max, label)
    local slider = vgui.Create("LimuleSlider", parent)
    slider:SetMinMax(min, max)
    if label then slider:SetLabel(label) end
    return slider
end

-- Interrupteur on/off animé (slide + pop au clic). get() -> bool, set(bool).
function LimuleLib.UI.CreateToggle(parent, get, set)
    local t = vgui.Create("DButton", parent)
    t:SetText("")
    t:SetSize(LimuleLib.UI.ScaleW(54), LimuleLib.UI.ScaleH(28))
    t.Anim = get() and 1 or 0
    t.Pop = 1
    t.Paint = function(s, w, h)
        s.Anim = LimuleLib.UI.Lerp(s.Anim, get() and 1 or 0, 12)
        s.Pop = LimuleLib.UI.Lerp(s.Pop, 1, 14)
        local off, on = LimuleLib.UI.Colors.Button, LimuleLib.UI.Colors.Accent
        draw.RoundedBox(h / 2, 0, 0, w, h,
            Color(Lerp(s.Anim, off.r, on.r), Lerp(s.Anim, off.g, on.g), Lerp(s.Anim, off.b, on.b)))
        local r = ((h - LimuleLib.UI.ScaleH(8)) / 2) * s.Pop
        local cx = Lerp(s.Anim, LimuleLib.UI.ScaleH(4) + r, w - LimuleLib.UI.ScaleH(4) - r)
        LimuleLib.UI.DrawCircle(cx, h / 2, r, color_white)
    end
    t.DoClick = function(s)
        surface.PlaySound(LimuleLib.UI.Sounds.Click)
        s.Pop = 1.25
        set(not get())
    end
    return t
end

function LimuleLib.UI.CreateLabel(parent, text, font, color)
    local lbl = vgui.Create("DLabel", parent)
    lbl:SetText(text)
    lbl:SetFont(font or "LimuleLib_Font_Body")
    lbl:SetTextColor(color or LimuleLib.UI.Colors.Text)
    lbl:SizeToContents()
    return lbl
end

-- Petit rond d'aide "?" : affiche un tooltip au survol. `text` = explication (corps
-- du tooltip), `title` = en-tête optionnel (défaut "Aide"), `size` = diamètre optionnel.
function LimuleLib.UI.CreateHelp(parent, text, title, size, glyph, tint, font, noBg)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.HelpText = text                 -- modifiables à la volée (tooltip dynamique)
    b.HelpTitle = title or "Aide"
    b.HelpGlyph = glyph or "?"
    b.HelpTint = tint                 -- couleur du cercle au repos (défaut Button → Accent au survol)
    b.HelpFont = font or "LimuleLib_Font_Subtitle_Small" -- ex. une police d'icônes (FA)
    b.HelpNoBg = noBg                 -- true = pas de cercle, juste le glyphe coloré (teinte)
    size = size or LimuleLib.UI.ScaleH(22)
    b:SetSize(size, size)
    b.Hover = 0
    b.Paint = function(s, w, h)
        s.Hover = LimuleLib.UI.Lerp(s.Hover, s:IsHovered() and 1 or 0, 12)
        local gcol
        if s.HelpNoBg then
            -- pas de cercle : glyphe coloré (teinte), éclairci au survol.
            gcol = blendc(s.HelpTint or LimuleLib.UI.Colors.TextDim, color_white, s.Hover * 0.6)
        else
            local r = math.min(w, h) / 2
            local rest = s.HelpTint or LimuleLib.UI.Colors.Button
            local hot = s.HelpTint or LimuleLib.UI.Colors.Accent
            LimuleLib.UI.DrawCircle(w / 2, h / 2, r, blendc(rest, hot, s.Hover))
            gcol = blendc(LimuleLib.UI.Colors.TextDim, color_white, s.Hover)
        end
        draw.SimpleText(s.HelpGlyph, s.HelpFont, w / 2, h / 2, gcol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if s:IsHovered() then LimuleLib.UI.DrawTooltip(s.HelpTitle or "Aide", s.HelpText or "") end
    end
    b.DoClick = function() end
    return b
end

function LimuleLib.UI.CreateModelPanel(parent, model, fov)
    local prevPaint = parent.Paint
    parent.Paint = function(self, w, h)
        if prevPaint then prevPaint(self, w, h) end
        local margin = LimuleLib.UI.ScaleW(20)
        surface.SetDrawColor(LimuleLib.UI.Colors.Accent)
        surface.DrawOutlinedRect(margin, margin, w - (margin * 2), h - (margin * 2), LimuleLib.UI.ScaleW(2))
    end

    local mdl = vgui.Create("DModelPanel", parent)
    mdl:Dock(FILL)
    local m = LimuleLib.UI.ScaleW(24)
    mdl:DockMargin(m, m, m, m)
    mdl:SetModel(model or "models/error.mdl")
    mdl:SetFOV(fov or 30)
    return mdl
end

-- Boutons spéciaux ----------------------------------------------------------

-- Bouton à maintenir enfoncé `duration` secondes avant de déclencher func.
function LimuleLib.UI.CreateHoldButton(parent, text, func, duration, font)
    duration = duration or 1.0
    font = font or "LimuleLib_Font_Title"

    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn.Text = text or ""
    function btn:SetText(txt) self.Text = txt end

    btn.Progress = 0
    btn.PressedEffect = false

    btn.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(LimuleLib.UI.Colors.Dark, 200))

        self.CurrentBorderCol = self.CurrentBorderCol or LimuleLib.UI.Colors.Border
        self.CurrentBorderCol = LimuleLib.UI.LerpColor(self.CurrentBorderCol, self:IsHovered() and LimuleLib.UI.Colors.Accent or LimuleLib.UI.Colors.Border, 10)
        surface.SetDrawColor(self.CurrentBorderCol)
        surface.DrawOutlinedRect(0, 0, w, h)

        local fillW = w * self.Progress
        if self.Progress > 0 then
            surface.SetDrawColor(LimuleLib.UI.Colors.Accent)
            surface.DrawRect(0, 0, fillW, h)
        end

        draw.SimpleText(LimuleLib.UI.Upper(self.Text), font, w / 2, h / 2, Color(255, 255, 255), 1, 1)

        -- Texte en noir sur la partie déjà remplie
        if self.Progress > 0 then
            local sx, sy = self:LocalToScreen(0, 0)
            render.SetScissorRect(sx, sy, sx + fillW, sy + h, true)
            draw.SimpleText(LimuleLib.UI.Upper(self.Text), font, w / 2, h / 2, Color(0, 0, 0), 1, 1)
            render.SetScissorRect(0, 0, 0, 0, false)
        end
    end

    btn.Think = function(self)
        if self:IsDown() then
            self.Progress = math.Approach(self.Progress, 1, FrameTime() / duration)
            if self.Progress >= 1 and not self.PressedEffect then
                self.PressedEffect = true
                surface.PlaySound(LimuleLib.UI.Sounds.Click)
                if func then func(self) end
            end
        else
            self.Progress = math.Approach(self.Progress, 0, FrameTime() * 2)
            self.PressedEffect = false
        end
    end

    btn.DoClick = function() end
    return btn
end

-- Bouton "tactique" : titre, sous-titre et icône (Material) optionnelle.
function LimuleLib.UI.CreateTacticalButton(parent, title, subtitle, icon, onClick)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn.HoverVal = 0

    btn.Paint = function(self, w, h)
        local hoverVal = LimuleLib.UI.GetHoverAnimation(self)

        draw.RoundedBox(0, 0, 0, w, h, LimuleLib.UI.Colors.Background)

        self.CurrentBorderCol = self.CurrentBorderCol or LimuleLib.UI.Colors.Border
        self.CurrentBorderCol = LimuleLib.UI.LerpColor(self.CurrentBorderCol, self:IsHovered() and LimuleLib.UI.Colors.Accent or LimuleLib.UI.Colors.Border, 10)
        surface.SetDrawColor(self.CurrentBorderCol)
        surface.DrawOutlinedRect(0, 0, w, h)

        if hoverVal > 0.01 then
            surface.SetDrawColor(LimuleLib.UI.Colors.Accent)
            local barH = h * hoverVal
            surface.DrawRect(0, (h - barH) / 2, LimuleLib.UI.ScaleW(6), barH)
        end

        draw.SimpleText(LimuleLib.UI.Upper(title), "LimuleLib_Font_Subtitle", LimuleLib.UI.ScaleW(15), LimuleLib.UI.ScaleH(15), LimuleLib.UI.Colors.TextDim)

        if subtitle then
            local txtCol = hoverVal > 0 and color_white or LimuleLib.UI.Colors.TextMuted
            draw.SimpleText(LimuleLib.UI.Upper(subtitle), "LimuleLib_Font_Title", w / 2, h / 2 + LimuleLib.UI.ScaleH(10), txtCol, 1, 1)
        end

        if icon and TypeID(icon) == TYPE_MATERIAL then
            surface.SetDrawColor(255, 255, 255, 50 + (self.HoverVal * 100))
            surface.SetMaterial(icon)
            surface.DrawTexturedRect(w - LimuleLib.UI.ScaleW(60), h / 2 - LimuleLib.UI.ScaleH(20), LimuleLib.UI.ScaleW(40), LimuleLib.UI.ScaleH(40))
        end
    end

    if onClick then btn.DoClick = onClick end
    return btn
end

-- DermaMenu re-stylisé (flou, options animées, sous-menus) -------------------

function LimuleLib.UI.CreateMenu()
    local menu = DermaMenu()

    -- DMenu est un DScrollPanel : on masque sa scrollbar par défaut (blanche),
    -- sinon elle clignote quand la hauteur passe sous le contenu pendant l'anim.
    local vbar = menu.GetVBar and menu:GetVBar()
    if IsValid(vbar) then
        vbar:SetHideButtons(true)
        vbar.Paint = function() end
        if IsValid(vbar.btnUp) then vbar.btnUp.Paint = function() end end
        if IsValid(vbar.btnDown) then vbar.btnDown.Paint = function() end end
        if IsValid(vbar.btnGrip) then vbar.btnGrip.Paint = function() end end
    end

    menu.Paint = function(s, w, h)
        LimuleLib.UI.DrawBlur(s, 6)
        draw.RoundedBox(LimuleLib.UI.ScaleH(4), 0, 0, w, h, LimuleLib.UI.Colors.Background)
        surface.SetDrawColor(LimuleLib.UI.Colors.Border)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    local function StyleOption(option)
        option:SetFont("LimuleLib_Font_Subtitle")
        option:SetTextColor(LimuleLib.UI.Colors.TextDim)
        option:SetHeight(LimuleLib.UI.ScaleH(38))
        option:SetTextInset(LimuleLib.UI.ScaleW(14), 0)
        option.HoverProgress = 0

        option.Paint = function(s, w, h)
            s.HoverProgress = Lerp(FrameTime() * 14, s.HoverProgress, s:IsHovered() and 1 or 0)
            local hp = s.HoverProgress
            if hp > 0.01 then
                local m = LimuleLib.UI.ScaleH(3)
                draw.RoundedBox(LimuleLib.UI.ScaleH(4), m, m, w - m * 2, h - m * 2,
                    blendc(LimuleLib.UI.Colors.Background, LimuleLib.UI.Colors.Button, hp * 0.7))
                local a = LimuleLib.UI.Colors.Accent
                surface.SetDrawColor(a.r, a.g, a.b, 255 * hp)
                local barH = h * 0.5 * hp
                surface.DrawRect(LimuleLib.UI.ScaleH(3), (h - barH) / 2, LimuleLib.UI.ScaleW(3), barH)
            end
            s.CurrentTextCol = s.CurrentTextCol or LimuleLib.UI.Colors.TextDim
            s.CurrentTextCol = LimuleLib.UI.LerpColor(s.CurrentTextCol, s:IsHovered() and LimuleLib.UI.Colors.Text or LimuleLib.UI.Colors.TextDim, 14)
            s:SetTextColor(s.CurrentTextCol)
        end

        local oldEntered = option.OnCursorEntered
        option.OnCursorEntered = function(s)
            local parentMenu = s:GetParent()
            if IsValid(parentMenu) and parentMenu.OpenSubMenu then
                if s.SubMenu then
                    timer.Create("Limule_OpenMenu_" .. tostring(s), 0.25, 1, function()
                        if IsValid(s) and s:IsHovered() then parentMenu:OpenSubMenu(s.SubMenu, s) end
                    end)
                    return
                else
                    parentMenu:OpenSubMenu(nil, s)
                end
            end
            if oldEntered then oldEntered(s) end
        end

        local oldExited = option.OnCursorExited
        option.OnCursorExited = function(s)
            timer.Remove("Limule_OpenMenu_" .. tostring(s))
            if oldExited then oldExited(s) end
        end
    end

    -- Ouverture animée : déroulé de hauteur (0 -> pleine), miroir de la fermeture.
    local originalOpen = menu.Open
    menu.Open = function(s, ...)
        originalOpen(s, ...)
        local w, h = s:GetSize()
        s.PerformLayout = function() end -- fige la taille pour animer le déroulé
        s:SetTall(0)
        s:SizeTo(w, h, 0.13, 0, 0.4)
    end

    -- Fermeture animée : le menu se replie sur lui-même (hauteur -> 0), ancré en
    -- haut, donc il se rétracte dans le contrôle qui l'a déroulé. On fige le layout
    -- du DMenu (sinon il réimpose sa hauteur de contenu et casse l'anim).
    local originalRemove = menu.Remove
    menu.Remove = function(s)
        if s._closing then return end
        s._closing = true
        s:SetMouseInputEnabled(false)
        s.PerformLayout = function() end
        local w = s:GetWide()
        s:SizeTo(w, 0, 0.12, 0, 0.5, function()
            if IsValid(s) then originalRemove(s) end
        end)
    end

    local originalAddOption = menu.AddOption
    menu.AddOption = function(s, text, func)
        local btn = originalAddOption(s, text, func)
        StyleOption(btn)
        return btn
    end

    local originalAddSubMenu = menu.AddSubMenu
    menu.AddSubMenu = function(s, text, func)
        local submenu, btn = originalAddSubMenu(s, text, func)
        StyleOption(btn)
        submenu.Paint = menu.Paint

        local subAddOption = submenu.AddOption
        submenu.AddOption = function(ss, t, f)
            local b = subAddOption(ss, t, f)
            StyleOption(b)
            return b
        end
        return submenu, btn
    end

    return menu
end

function LimuleLib.UI.CreateComboBox(parent)
    local combo = vgui.Create("DComboBox", parent)
    combo:SetFont("LimuleLib_Font_Body")
    combo:SetTextColor(Color(0, 0, 0, 0))

    for _, child in pairs(combo:GetChildren()) do
        child:SetVisible(false)
    end

    combo.Paint = function(s, w, h)
        local bg = LimuleLib.UI.Colors.Button
        if s:IsHovered() or (s.IsMenuOpen and s:IsMenuOpen()) then bg = LimuleLib.UI.Colors.ButtonHover end
        draw.RoundedBox(4, 0, 0, w, h, bg)
        draw.SimpleText(s:GetText(), "LimuleLib_Font_Body", 10, h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("▼", "LimuleLib_Font_Tiny", w - LimuleLib.UI.ScaleW(20), h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    combo.OpenMenu = function(s, pControlOpener)
        if pControlOpener and pControlOpener == s.TextEntry then return end
        if #s.Choices == 0 then return end
        if IsValid(s.Menu) then s.Menu:Remove() s.Menu = nil end

        s.Menu = LimuleLib.UI.CreateMenu()
        for k, v in pairs(s.Choices) do
            s.Menu:AddOption(v, function() s:ChooseOption(v, k) end)
        end

        local x, y = s:LocalToScreen(0, s:GetTall())
        s.Menu:SetMinimumWidth(s:GetWide())
        s.Menu:Open(x, y, false, s)
    end

    return combo
end

--[[ Liste deroulante avec recherche, habillee comme CreateMenu.

     Passe plutot par CreateChoiceBox : il choisit tout seul entre celle-ci et le
     combo simple selon la longueur de la liste.

     Le deroulant est un vrai panneau et pas un DermaMenu : un champ de saisie
     dans un DermaMenu se fait fermer au premier clic. ]]--
function LimuleLib.UI.CreateSearchComboBox(parent, placeholder)
    local combo = vgui.Create("DButton", parent)
    combo:SetText("")

    --[[ Convention maison { value, label } : on stocke l'identifiant, on affiche
         le nom lisible. AddChoice(label, value) reprend la signature de
         DComboBox:AddChoice(text, data), donc OnSelect(index, label, value) reste
         compatible avec les appels existants qui lisent le 3e argument. ]]
    combo.Labels = {}
    combo.Values = {}
    combo.Value = nil

    function combo:AddChoice(label, value)
        local i = #self.Labels + 1
        self.Labels[i] = tostring(label)
        self.Values[i] = value == nil and tostring(label) or value
    end

    function combo:Clear() self.Labels = {} self.Values = {} end
    function combo:GetValue() return self.Value end
    function combo:SetValue(v) self.Value = v end

    -- Libelle correspondant a la valeur stockee (meme role qu'optLabel ailleurs).
    function combo:GetLabel()
        for i, value in ipairs(self.Values) do
            if value == self.Value then return self.Labels[i] end
        end
        return self.Value and tostring(self.Value) or nil
    end

    -- Meme habillage que CreateComboBox : le declencheur ne doit pas se distinguer
    -- d'une liste deroulante ordinaire.
    combo.Paint = function(s, w, h)
        local bg = LimuleLib.UI.Colors.Button
        if s:IsHovered() or IsValid(s.Drop) then bg = LimuleLib.UI.Colors.ButtonHover end
        draw.RoundedBox(LimuleLib.UI.ScaleH(4), 0, 0, w, h, bg)

        local txt = s:GetLabel()
        local col = LimuleLib.UI.Colors.Text
        if not txt or txt == "" then txt, col = placeholder or "Choisir…", LimuleLib.UI.Colors.TextDim end

        LimuleLib.UI.DrawTruncated(s, txt, "LimuleLib_Font_Body", 10, h / 2,
            w - LimuleLib.UI.ScaleW(34), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("▼", "LimuleLib_Font_Tiny", w - LimuleLib.UI.ScaleW(20), h / 2,
            LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    combo.DoClick = function(s)
        if IsValid(s.Drop) then s.Drop:Remove() s.Drop = nil return end
        if #s.Labels == 0 then return end

        -- Memes mesures que StyleOption : hauteur 38, options jointives.
        local w = math.max(s:GetWide(), LimuleLib.UI.ScaleW(280))
        local rowH = LimuleLib.UI.ScaleH(38)
        local rowGap = 0
        local listH = math.min(#s.Labels * rowH, LimuleLib.UI.ScaleH(304))
        -- Plus haut que les options : c'est le champ ou on arrive, il doit se
        -- distinguer de la liste et pas passer pour une ligne de plus.
        local searchH = LimuleLib.UI.ScaleH(38)
        local pad = LimuleLib.UI.ScaleH(6)

        -- DFrame + MakePopup : le champ de recherche a besoin du clavier, et le
        -- panneau doit survivre aux clics ailleurs dans la fenetre parente.
        local drop = vgui.Create("DFrame")
        s.Drop = drop
        drop:SetTitle("")
        drop:ShowCloseButton(false)
        drop:SetDraggable(false)
        drop:SetSize(w, searchH + listH)

        local x, y = s:LocalToScreen(0, s:GetTall() + LimuleLib.UI.ScaleH(2))
        -- Bascule au-dessus si on deborde en bas de l'ecran.
        if y + drop:GetTall() > ScrH() then y = y - drop:GetTall() - s:GetTall() - LimuleLib.UI.ScaleH(4) end
        drop:SetPos(math.Clamp(x, 0, ScrW() - w), math.max(y, 0))
        drop:MakePopup()

        -- Ouverture deroulee, comme CreateMenu : la liste se depliera depuis le
        -- controle au lieu d'apparaitre d'un bloc.
        local fullH = drop:GetTall()
        drop:SetTall(0)
        drop:SizeTo(w, fullH, 0.13, 0, 0.4)

        -- Habillage identique a CreateMenu, la liste deroulante de la lib.
        drop.Paint = function(s2, pw, ph)
            LimuleLib.UI.DrawBlur(s2, 6)
            draw.RoundedBox(LimuleLib.UI.ScaleH(4), 0, 0, pw, ph, LimuleLib.UI.Colors.Background)
            surface.SetDrawColor(LimuleLib.UI.Colors.Border)
            surface.DrawOutlinedRect(0, 0, pw, ph, 1)
        end

        --[[ Fermeture au clic a cote.

             MakePopup garde le panneau vivant tant qu'on ne le retire pas
             explicitement : sans ca on cliquait ailleurs et le deroulant restait
             la, par-dessus le reste.

             On agit sur le FRONT du clic et pas tant qu'il est enfonce, sinon un
             clic maintenu rejoue le test a chaque frame.

             Le declencheur est exclu de la zone exterieure : son DoClick fait
             deja la bascule, donc fermer ici au moment ou on appuie le ferait
             rouvrir au relachement. ]]--
        drop.Think = function(s2)
            if not (input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT)) then
                s2.ClickHeld = false
                return
            end

            if s2.ClickHeld then return end
            s2.ClickHeld = true

            local mx, my = gui.MousePos()
            local function inside(px, py, pw, ph)
                return mx >= px and mx <= px + pw and my >= py and my <= py + ph
            end

            local dx, dy = s2:GetPos()
            if inside(dx, dy, s2:GetWide(), s2:GetTall()) then return end

            if IsValid(s) then
                local cx, cy = s:LocalToScreen(0, 0)
                if inside(cx, cy, s:GetWide(), s:GetTall()) then return end
            end

            s2:Remove()
        end

        local search = LimuleLib.UI.CreateTextEntry(drop)
        search:Dock(TOP)
        search:DockMargin(pad, pad, pad, 0)
        search:SetTall(searchH)
        search:SetPlaceholderText("Rechercher…")
        search:RequestFocus()

        local scroll = LimuleLib.UI.CreateScrollPanel(drop)
        scroll:Dock(FILL)
        scroll:DockMargin(pad, pad, pad, pad)

        local function rebuild(filter)
            scroll:Clear()
            filter = string.lower(filter or "")

            for i, label in ipairs(s.Labels) do
                local value = s.Values[i]

                -- Recherche sur le libelle ET l'identifiant : on
                -- tape aussi bien "MG 42" que "doi_mg42".
                local hay = string.lower(label .. " " .. tostring(value))

                if filter == "" or string.find(hay, filter, 1, true) then
                    local btn = vgui.Create("DButton", scroll)
                    btn:Dock(TOP)
                    btn:DockMargin(0, 0, 0, rowGap)
                    btn:SetTall(rowH)
                    btn:SetText("")

                    --[[ Rendu copie sur StyleOption de CreateMenu : memes mesures,
                         meme progression de survol, meme pastille encartee de 3 et
                         meme barre d'accent a gauche. Une option de liste deroulante
                         doit se comporter pareil partout dans la lib.
                         Seul ajout : l'identifiant technique en gris a droite, pour
                         qu'on lise le nom sans perdre la classe. ]]
                    btn.HoverProgress = 0

                    btn.Paint = function(b, bw, bh)
                        b.HoverProgress = Lerp(FrameTime() * 14, b.HoverProgress, b:IsHovered() and 1 or 0)
                        local hp = b.HoverProgress

                        if hp > 0.01 then
                            local m = LimuleLib.UI.ScaleH(3)
                            draw.RoundedBox(LimuleLib.UI.ScaleH(4), m, m, bw - m * 2, bh - m * 2,
                                blendc(LimuleLib.UI.Colors.Background, LimuleLib.UI.Colors.Button, hp * 0.7))

                            local a = LimuleLib.UI.Colors.Accent
                            surface.SetDrawColor(a.r, a.g, a.b, 255 * hp)
                            local barH = bh * 0.5 * hp
                            surface.DrawRect(LimuleLib.UI.ScaleH(3), (bh - barH) / 2, LimuleLib.UI.ScaleW(3), barH)
                        end

                        -- L'entree deja retenue reste en Accent, sinon TextDim qui
                        -- s'eclaircit au survol comme dans StyleOption.
                        local selected = (value == s.Value)
                        b.CurrentTextCol = b.CurrentTextCol or LimuleLib.UI.Colors.TextDim
                        b.CurrentTextCol = LimuleLib.UI.LerpColor(b.CurrentTextCol,
                            b:IsHovered() and LimuleLib.UI.Colors.Text or LimuleLib.UI.Colors.TextDim, 14)

                        local right = tostring(value)
                        surface.SetFont("LimuleLib_Font_Subtitle_16")
                        local rw = (right ~= label) and (surface.GetTextSize(right) + LimuleLib.UI.ScaleW(14)) or 0

                        LimuleLib.UI.DrawTruncated(b, label, "LimuleLib_Font_Subtitle",
                            LimuleLib.UI.ScaleW(14), bh / 2,
                            bw - LimuleLib.UI.ScaleW(28) - rw,
                            selected and LimuleLib.UI.Colors.Accent or b.CurrentTextCol,
                            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, b:IsHovered())

                        if rw > 0 then
                            draw.SimpleText(right, "LimuleLib_Font_Subtitle_16",
                                bw - LimuleLib.UI.ScaleW(14), bh / 2,
                                LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                        end
                    end

                    btn.DoClick = function()
                        s.Value = value
                        drop:Remove()
                        s.Drop = nil
                        if s.OnSelect then s:OnSelect(i, label, value) end
                    end
                end
            end
        end

        rebuild("")
        -- OnValueChange et pas OnChange : LimuleTextEntry pose SetUpdateOnType(true)
        -- (cf. son Init), donc celui-ci est appele a chaque frappe et recoit
        -- directement la valeur.
        search.OnValueChange = function(_, value) rebuild(value) end
        -- Entree valide la premiere ligne restante : on tape, on valide.
        search.OnEnter = function(e)
            local first = scroll:GetCanvas():GetChildren()[1]
            if IsValid(first) and first.DoClick then first:DoClick() end
        end

        drop.OnRemove = function() if s.Drop == drop then s.Drop = nil end end
    end

    combo.OnRemove = function(s) if IsValid(s.Drop) then s.Drop:Remove() end end

    return combo
end

--[[ Sélecteur d'un champ "choice", quel que soit l'écran qui le rend.

     Un seul point de décision, sinon chaque écran choisit différemment et les
     réglages ne se ressemblent plus d'un onglet à l'autre.

     `spec` est le champ tel qu'il est déclaré :
        spec.choices  liste simple { "a", "b" }
        spec.options  fonction renvoyant { {value=, label=}, ... } (calculée à
                      l'ouverture : listes d'armes, de jobs, de maps...)
        spec.search   force le mode recherche (sinon : automatique au-delà de 10)
        spec.name     sert de texte par défaut quand rien n'est sélectionné

     Au-delà d'une dizaine d'entrées, dérouler et parcourir coûte plus cher que
     taper trois lettres ; en dessous, un champ de recherche est du bruit. ]]
function LimuleLib.UI.CreateChoiceBox(parent, spec, current, onPick)
    spec = spec or {}

    -- Normalise les deux formes vers { value, label }.
    local options = {}
    if spec.options then
        for _, o in ipairs(spec.options() or {}) do
            options[#options + 1] = { value = o.value, label = tostring(o.label or o.value) }
        end
    else
        for _, ch in ipairs(spec.choices or {}) do
            options[#options + 1] = { value = ch, label = tostring(ch) }
        end
    end

    local searchable = spec.search
    if searchable == nil then searchable = #options > 10 end

    if searchable then
        local combo = LimuleLib.UI.CreateSearchComboBox(parent, spec.name)
        for _, o in ipairs(options) do combo:AddChoice(o.label, o.value) end
        combo:SetValue(current)
        combo.OnSelect = function(_, _, _, value) if onPick then onPick(value) end end
        return combo
    end

    local combo = LimuleLib.UI.CreateComboBox(parent)
    for _, o in ipairs(options) do combo:AddChoice(o.label, o.value) end
    combo:SetValue(tostring(current))
    -- DComboBox : (index, texte affiche, donnee). La donnee porte la valeur reelle,
    -- mais elle est nil quand les options sont une simple liste de chaines.
    combo.OnSelect = function(_, _, label, data)
        if onPick then onPick(data == nil and label or data) end
    end
    return combo
end

-- Conteneur de catégorie dépliable/repliable (animé). Retourne header, content, container.
function LimuleLib.UI.CreateCategoryContainer(parent, title, defaultOpen, onToggle)
    if defaultOpen == nil then defaultOpen = true end

    local container = vgui.Create("DPanel", parent)
    container:Dock(TOP)
    container:DockMargin(0, 0, 0, LimuleLib.UI.ScaleH(5))
    container:SetPaintBackground(false)

    local header = vgui.Create("DButton", container)
    header:Dock(TOP)
    header:SetHeight(LimuleLib.UI.ScaleH(40))
    header:DockMargin(LimuleLib.UI.ScaleW(10), 0, LimuleLib.UI.ScaleW(10), 0)
    header:SetText("")
    header.Open = defaultOpen

    header.Paint = function(s, w, h)
        s.CurrentBgCol = s.CurrentBgCol or LimuleLib.UI.Colors.Button
        s.CurrentBgCol = LimuleLib.UI.LerpColor(s.CurrentBgCol, s:IsHovered() and LimuleLib.UI.Colors.ButtonHover or LimuleLib.UI.Colors.Button, 10)
        draw.RoundedBox(4, 0, 0, w, h, s.CurrentBgCol)

        draw.SimpleText(LimuleLib.UI.Upper(title), "LimuleLib_Font_Subtitle", LimuleLib.UI.ScaleW(15), h / 2, LimuleLib.UI.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(s.Open and "-" or "+", "LimuleLib_Font_Subtitle", w - LimuleLib.UI.ScaleW(15), h / 2 - 1, LimuleLib.UI.Colors.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        local progress = container.AnimProgress or (s.Open and 1 or 0)
        if progress > 0 then
            local a = LimuleLib.UI.Colors.Accent
            surface.SetDrawColor(a.r, a.g, a.b, progress * 255)
            surface.DrawRect(0, h - 2, w, 2)
        end
    end

    local content = vgui.Create("DIconLayout", container)
    content:Dock(TOP)
    content:DockMargin(LimuleLib.UI.ScaleW(10), LimuleLib.UI.ScaleH(5), LimuleLib.UI.ScaleW(10), 0)
    content:SetSpaceX(LimuleLib.UI.ScaleW(10))
    content:SetSpaceY(LimuleLib.UI.ScaleW(10))

    header.DoClick = function(s)
        s.Open = not s.Open
        if onToggle then onToggle(s.Open) end
    end

    container.AnimProgress = defaultOpen and 1 or 0
    container.TargetProgress = defaultOpen and 1 or 0

    container.Think = function(s)
        s.TargetProgress = header.Open and 1 or 0
        if s.AnimProgress ~= s.TargetProgress then
            s.AnimProgress = LimuleLib.UI.Lerp(s.AnimProgress, s.TargetProgress, 10)
            if math.abs(s.AnimProgress - s.TargetProgress) < 0.01 then
                s.AnimProgress = s.TargetProgress
            end
            s:InvalidateLayout(true)
            if IsValid(parent) then parent:InvalidateLayout(true) end
        end
    end

    container.PerformLayout = function(s)
        content:Layout()
        content:SizeToChildren(false, true)
        local contentH = content:GetTall() + LimuleLib.UI.ScaleH(5)
        s:SetTall(header:GetTall() + (contentH * s.AnimProgress))
        content:SetVisible(s.AnimProgress > 0)
    end

    content:SetVisible(defaultOpen)
    return header, content, container
end

