-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/cl_popups.lua
--[[ LimuleLib v2 — UI : fenêtres & popups.
     Frames, popups de confirmation/saisie, menu de sélection, fenêtre HTML. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

-- Frame stylisée de base.
function LimuleLib.UI.CreateFrame(w, h, title, noPopup)
    local frame = vgui.Create("LimuleFrame")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetTitle(title)
    if not noPopup then frame:MakePopup() end
    return frame
end

-- Frame plein écran floutée, avec croix de fermeture.
function LimuleLib.UI.CreateFullscreenFrame(title, showCloseBtn)
    local frame = vgui.Create("EditablePanel")
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:MakePopup()
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.2)

    frame.Paint = function(self, w, h)
        LimuleLib.UI.DrawBlur(self, 6)
        surface.SetDrawColor(LimuleLib.UI.Colors.OverlayHeavy)
        surface.DrawRect(0, 0, w, h)
        if title then
            draw.SimpleText(LimuleLib.UI.Upper(title), "LimuleLib_Font_Title", LimuleLib.UI.ScaleW(50), LimuleLib.UI.ScaleH(40), LimuleLib.UI.Colors.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    if showCloseBtn ~= false then
        local btnClose = vgui.Create("DButton", frame)
        btnClose:SetSize(LimuleLib.UI.ScaleW(50), LimuleLib.UI.ScaleH(50))
        btnClose:SetPos(ScrW() - LimuleLib.UI.ScaleW(80), LimuleLib.UI.ScaleH(40))
        btnClose:SetText("")
        btnClose:SetZPos(100)
        btnClose.Paint = function(self, w, h)
            local col = self:IsHovered() and LimuleLib.UI.Colors.Danger or LimuleLib.UI.Colors.TextDim
            draw.SimpleText(utf8.char(0xf00d), "LimuleLib_Font_Icons", w / 2, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btnClose.DoClick = function() frame:Close() end
        frame.CloseButton = btnClose
    end

    function frame:Close()
        self:AlphaTo(0, 0.2, 0, function()
            if IsValid(self) then self:Remove() end
        end)
    end

    return frame
end

-- Base commune des popups (flou, focus, boutons). Interne.
local function CreatePopup(config)
    local bg = vgui.Create("EditablePanel")
    bg:SetSize(ScrW(), ScrH())
    bg:SetPos(0, 0)
    bg:MakePopup()
    bg:SetKeyboardInputEnabled(config.needsInput or false)

    bg.Paint = function(s, w, h)
        LimuleLib.UI.DrawBlur(s, 4)
        surface.SetDrawColor(LimuleLib.UI.Colors.Overlay)
        surface.DrawRect(0, 0, w, h)
    end

    local w = config.w or LimuleLib.UI.ScaleW(500)
    local h = config.h or LimuleLib.UI.ScaleH(280)

    local frame = LimuleLib.UI.CreateFrame(w, h, config.title or "Menu", config.needsInput)
    frame:SetParent(config.needsInput and bg or nil)
    frame:SetZPos(100)
    frame:Center()
    if not config.needsInput then
        frame:MoveToFront()
        frame:RequestFocus()
    else
        frame:MakePopup() -- focus clavier interne
    end

    local oldClose = frame.Close
    frame.Close = function(s)
        if IsValid(bg) then
            bg:AlphaTo(0, 0.2, 0, function()
                if IsValid(bg) then bg:Remove() end
            end)
        end
        if IsValid(s) and oldClose then oldClose(s) end
    end

    -- Clic en dehors = refus (son + refocus)
    local blocker = vgui.Create("DButton", bg)
    blocker:SetSize(ScrW(), ScrH())
    blocker:SetText("")
    blocker:SetZPos(-10)
    blocker.Paint = function() end
    blocker.DoClick = function()
        surface.PlaySound(LimuleLib.UI.Sounds.Error)
        if IsValid(frame) then
            frame:MoveToFront()
            if not config.needsInput then
                frame:RequestFocus()
            elseif IsValid(frame.EntryControl) then
                frame.EntryControl:RequestFocus()
            end
        end
    end

    local contentArea = vgui.Create("DPanel", frame)
    contentArea:Dock(FILL)
    contentArea.Paint = function() end

    local lbl = LimuleLib.UI.CreateLabel(contentArea, config.text or "", "LimuleLib_Font_Body")
    if config.type == "confirmation" then
        lbl:Dock(FILL)
        lbl:DockMargin(LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(30), LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(15))
        lbl:SetContentAlignment(7)
    else
        lbl:Dock(TOP)
        lbl:DockMargin(LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(20), LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(5))
        lbl:SetContentAlignment(5)
    end
    lbl:SetWrap(true)
    lbl:SetAutoStretchVertical(true)

    if config.type == "input" then
        local entry = LimuleLib.UI.CreateTextEntry(contentArea)
        entry:Dock(TOP)
        entry:DockMargin(LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(5), LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(20))
        entry:SetTall(LimuleLib.UI.ScaleH(40))
        entry:SetText(config.defaultVal or "")
        entry:RequestFocus()
        entry:SelectAll()
        frame.EntryControl = entry
        entry.OnEnter = function()
            if config.onConfirm then config.onConfirm(entry:GetText()) end
            frame:Close()
        end
    end

    local btnPanel = vgui.Create("DPanel", frame)
    btnPanel:Dock(BOTTOM)
    if config.type == "confirmation" then
        btnPanel:DockMargin(LimuleLib.UI.ScaleW(15), 0, LimuleLib.UI.ScaleW(15), LimuleLib.UI.ScaleH(15))
        btnPanel:SetTall(LimuleLib.UI.ScaleH(45))
    else
        btnPanel:DockMargin(LimuleLib.UI.ScaleW(10), LimuleLib.UI.ScaleH(10), LimuleLib.UI.ScaleW(10), LimuleLib.UI.ScaleH(10))
        btnPanel:SetTall(LimuleLib.UI.ScaleH(40))
    end
    btnPanel.Paint = function() end

    local cancelBtn = LimuleLib.UI.CreateButton(btnPanel, config.cancelText or "Annuler", function()
        frame:Close()
        if config.onCancel then config.onCancel() end
    end)
    cancelBtn:Dock(LEFT)
    cancelBtn:SetWide(w / 2 - LimuleLib.UI.ScaleW(15))
    cancelBtn.BackgroundColor = LimuleLib.UI.Colors.Button

    local confirmBtn = LimuleLib.UI.CreateButton(btnPanel, config.confirmText or "Confirmer", function()
        if config.type == "input" then
            if config.onConfirm then config.onConfirm(frame.EntryControl:GetText()) end
        elseif config.onConfirm then
            config.onConfirm()
        end
        frame:Close()
    end)
    confirmBtn:Dock(RIGHT)
    confirmBtn:SetWide(w / 2 - LimuleLib.UI.ScaleW(15))
    confirmBtn.BackgroundColor = (config.type == "input" or config.type == "confirmation")
        and LimuleLib.UI.Colors.Accent or LimuleLib.UI.Colors.Success

    return frame
end

-- Confirmation simple.
function LimuleLib.UI.CreateQuery(title, text, confirmText, confirmFunc, cancelText, cancelFunc)
    return CreatePopup({
        title = title, text = text,
        confirmText = confirmText, cancelText = cancelText,
        onConfirm = confirmFunc, onCancel = cancelFunc,
        type = "query",
        w = LimuleLib.UI.ScaleW(600), h = LimuleLib.UI.ScaleH(320),
    })
end

-- Demande de saisie textuelle.
function LimuleLib.UI.CreateStringRequest(title, text, defaultVal, confirmFunc, cancelFunc)
    return CreatePopup({
        title = title, text = text, defaultVal = defaultVal,
        confirmText = "Valider", cancelText = "Annuler",
        onConfirm = confirmFunc, onCancel = cancelFunc,
        type = "input", needsInput = true,
        w = LimuleLib.UI.ScaleW(600), h = LimuleLib.UI.ScaleH(280),
    })
end

-- Confirmation large (gros avertissements).
function LimuleLib.UI.CreateConfirmationMenu(title, text, confirmFunc, cancelFunc)
    return CreatePopup({
        title = title, text = text,
        confirmText = "Valider", cancelText = "Annuler",
        onConfirm = confirmFunc, onCancel = cancelFunc,
        type = "confirmation",
        w = LimuleLib.UI.ScaleW(600), h = LimuleLib.UI.ScaleH(320),
    })
end

-- Menu plein écran de sélection. options = { { name, id, desc, rightText }, ... }
function LimuleLib.UI.CreateSelectionMenu(title, options, onSelect, onCancel)
    local overlay = vgui.Create("DPanel")
    overlay:SetSize(ScrW(), ScrH())
    overlay:MakePopup()
    overlay:SetAlpha(0)
    overlay:AlphaTo(255, 0.2, 0)

    overlay.Paint = function(self, w, h)
        surface.SetDrawColor(LimuleLib.UI.Colors.OverlayBlackout)
        surface.DrawRect(0, 0, w, h)
    end

    local function Close()
        overlay:AlphaTo(0, 0.2, 0, function()
            if IsValid(overlay) then overlay:Remove() end
        end)
    end

    local closeBtn = vgui.Create("DButton", overlay)
    closeBtn:SetSize(ScrW(), ScrH())
    closeBtn:SetText("")
    closeBtn.Paint = function() end
    closeBtn.DoClick = function()
        Close()
        if onCancel then onCancel() end
    end
    closeBtn:MoveToBack()

    local box = vgui.Create("DPanel", overlay)
    box:SetSize(LimuleLib.UI.ScaleW(600), LimuleLib.UI.ScaleH(600))
    box:Center()
    box.Paint = function(self, w, h)
        surface.SetDrawColor(LimuleLib.UI.Colors.Dark)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(LimuleLib.UI.Colors.Accent)
        surface.DrawOutlinedRect(0, 0, w, h)
    end

    local header = vgui.Create("DLabel", box)
    header:Dock(TOP)
    header:SetText(LimuleLib.UI.Upper(title or "SÉLECTION"))
    header:SetFont("LimuleLib_Font_Title")
    header:SetTall(LimuleLib.UI.ScaleH(70))
    header:SetContentAlignment(5)
    header:SetTextColor(Color(255, 255, 255))

    local descPanel = vgui.Create("DPanel", box)
    descPanel:Dock(BOTTOM)
    descPanel:SetTall(LimuleLib.UI.ScaleH(100))
    local margin = LimuleLib.UI.ScaleW(10)
    descPanel:DockMargin(margin, margin, margin, margin)
    descPanel.Text = "Survolez un élément pour voir sa description."

    descPanel.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(30, 30, 35, 200))
        surface.SetDrawColor(LimuleLib.UI.Colors.BorderSubtle)
        surface.DrawOutlinedRect(0, 0, w, h)

        local innerPad = LimuleLib.UI.ScaleW(10)
        draw.SimpleText("INFO", "LimuleLib_Font_Body", innerPad, innerPad, LimuleLib.UI.Colors.Accent)

        local wrapped = string.Explode("\n", LimuleLib.UI.WordWrap(self.Text or "", "LimuleLib_Font_Body", w - (innerPad * 2)))
        local baseY = LimuleLib.UI.ScaleH(30)
        local lineH = LimuleLib.UI.ScaleH(18)
        for i, line in ipairs(wrapped) do
            if i > 4 then break end
            draw.SimpleText(line, "LimuleLib_Font_Body", innerPad, baseY + (i - 1) * lineH, LimuleLib.UI.Colors.TextMuted)
        end
    end

    local scroll = LimuleLib.UI.CreateScrollPanel(box)
    scroll:Dock(FILL)
    scroll:DockMargin(LimuleLib.UI.ScaleW(20), 0, LimuleLib.UI.ScaleW(20), LimuleLib.UI.ScaleH(10))

    for _, item in ipairs(options) do
        local btn = vgui.Create("DButton", scroll)
        btn:Dock(TOP)
        btn:DockMargin(0, 0, 0, LimuleLib.UI.ScaleH(5))
        btn:SetTall(LimuleLib.UI.ScaleH(50))
        btn:SetText("")
        btn.HoverVal = 0

        btn.OnCursorEntered = function()
            descPanel.Text = item.desc or ("Pas de description pour " .. item.name)
        end
        btn.OnCursorExited = function()
            descPanel.Text = "Survolez un élément pour voir sa description."
        end

        btn.Paint = function(self, w, h)
            local hoverVal = LimuleLib.UI.GetHoverAnimation(self)
            self.CurrentBgCol = self.CurrentBgCol or LimuleLib.UI.Colors.Button
            self.CurrentBgCol = LimuleLib.UI.LerpColor(self.CurrentBgCol, self:IsHovered() and LimuleLib.UI.Colors.ButtonHover or LimuleLib.UI.Colors.Button, 10)
            draw.RoundedBox(0, 0, 0, w, h, self.CurrentBgCol)

            if hoverVal > 0.01 then
                surface.SetDrawColor(LimuleLib.UI.Colors.Accent)
                local barH = h * hoverVal
                surface.DrawRect(0, (h - barH) / 2, LimuleLib.UI.ScaleW(4), barH)
            end

            local txtCol = self.HoverVal > 0 and LimuleLib.UI.Colors.Text or LimuleLib.UI.Colors.TextDim
            local pad = LimuleLib.UI.ScaleW(20)
            draw.SimpleText(LimuleLib.UI.Upper(item.name), "LimuleLib_Font_Subtitle", pad, h / 2, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if item.rightText then
                draw.SimpleText(item.rightText, "LimuleLib_Font_Body", w - pad, h / 2, LimuleLib.UI.Colors.Accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end

        btn.DoClick = function()
            if onSelect then onSelect(item.id, item) end
            Close()
        end
    end

    return overlay
end

-- Fenêtre HTML complète (DHTML stylisé + bouton "Ouvrir via Steam").
function LimuleLib.UI.CreateHTMLWindow(title, url, w, h)
    w = w or LimuleLib.UI.ScaleW(1200)
    h = h or LimuleLib.UI.ScaleH(800)

    local frame = LimuleLib.UI.CreateFrame(w, h, title)

    local html = vgui.Create("LimuleHTML", frame)
    html:Dock(FILL)
    local margin = LimuleLib.UI.ScaleW(15)
    html:DockMargin(margin, margin, margin, margin)
    if url then html:OpenURL(url) end

    local bottomPanel = vgui.Create("DPanel", frame)
    bottomPanel:Dock(BOTTOM)
    bottomPanel:SetTall(LimuleLib.UI.ScaleH(40))
    bottomPanel:DockMargin(margin, 0, margin, LimuleLib.UI.ScaleH(10))
    bottomPanel.Paint = function() end

    local warning = LimuleLib.UI.CreateLabel(bottomPanel, "Note : affichage cassé ? Vous n'êtes probablement pas sur la version 'x86-64 Chromium' du jeu.", "LimuleLib_Font_Tiny", Color(150, 150, 150))
    warning:Dock(LEFT)
    warning:SetContentAlignment(4)
    warning:SizeToContents()

    if url then
        local btnExternal = LimuleLib.UI.CreateButton(bottomPanel, "Ouvrir via Steam", function()
            gui.OpenURL(url)
        end)
        btnExternal:Dock(RIGHT)
        btnExternal:SetWide(LimuleLib.UI.ScaleW(150))
        btnExternal:SetBackgroundColor(LimuleLib.UI.Colors.Button)
    end

    return frame
end

