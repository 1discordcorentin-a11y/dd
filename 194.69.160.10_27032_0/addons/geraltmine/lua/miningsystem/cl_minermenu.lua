-- oink.industries
-- lua source: addons/geraltmine/lua/miningsystem/cl_minermenu.lua
-- Ouvre le magasin avec la presentation partagee des stations minieres.
net.Receive("OpenMinerMenu", function()
    MININGSYSTEM.OpenStation(false)
end)

-- Ferme l'inventaire contextuel sans toucher aux autres panneaux du menu.
local function CloseDropPanel()
    if IsValid(DropOrePanel) then DropOrePanel:Remove() end
end

-- Ouvre l'inventaire contextuel du joueur local autorisé.
local function DropOre()
    if IsValid(DropOrePanel) then return end
    local ply = LocalPlayer()
    if not MININGSYSTEM.CanUse(ply) or not IsValid(g_ContextMenu) or not g_ContextMenu:IsVisible() or not LDUI then return end

    local S, C = LDUI.S, LDUI.C
    local lang = MINING_Language[MININGSYSTEM.CurrentLanguage]
    local menu = g_ContextMenu
    local root = vgui.Create("EditablePanel", menu)
    DropOrePanel = root
    root:SetMouseInputEnabled(true)
    root:SetKeyboardInputEnabled(false)
    root:MoveToFront()
    root.Paint = function(self, w, h)
        LDUI.PaintBlur(self, 1)
        LDUI.PaintGlass(self, w, h)
    end

    local title = vgui.Create("DLabel", root)
    title:SetFont("LD.Subhead")
    title:SetTextColor(C.text)
    title:SetText(lang.MatsInventoryTitle)
    title:SetContentAlignment(5)

    local list = vgui.Create("DScrollPanel", root)
    LDUI.StyleScroll(list)
    local rows = {}
    local orderedRows = {}
    local nextRefresh = 0

    -- Crée une ligne d'inventaire pour ore (table) et sa clé réseau key (string).
    -- Retourne le panneau de la ressource.
    local function CreateRow(ore, key)
        local row = vgui.Create("DPanel", list:GetCanvas())
        row:SetTall(S(40))
        row.Paint = function(_, w, h)
            LDUI.PaintBevel(0, 0, w, h, S(6), C.card, C.border)
            surface.SetDrawColor(ore.Color)
            surface.DrawRect(0, S(6), S(3), h - S(12))
        end

        row.Name = ore.DisplayName or ore.Name
        row:SetTooltip(row.Name)
        row.Label = vgui.Create("DLabel", row)
        row.Label:SetFont("LD.Body")
        row.Label:SetTextColor(C.text)
        row.Label:SetContentAlignment(4)

        if MININGSYSTEM.CanBeDropped then
            row.DropButton = LDUI.Button(row, lang.Drop, "secondary", function()
                if not MININGSYSTEM.CanUse(ply) or ply:GetNWInt(key) <= 0 then return end
                net.Start("DropOre")
                net.WriteString(ore.Name)
                net.WriteString(ore.Type)
                net.SendToServer()
            end)
            row.DropButton._font = "LD.Small"
        end
        return row
    end

    -- Actualise les lignes quand les quantités réseau arrivent ou changent.
    -- Retourne true si le nombre de lignes ou leur contenu a changé.
    local function RefreshRows()
        local changed = false
        local visible = {}
        for _, ore in pairs(MININGSYSTEM.Ores) do
            local key = "CMS_" .. ore.Name
            local amount = ply:GetNWInt(key, 0)
            local row = rows[key]
            if amount > 0 then
                if not IsValid(row) then
                    row = CreateRow(ore, key)
                    rows[key] = row
                    changed = true
                end
                if row.Amount ~= amount then
                    row.Amount = amount
                    row.Label:SetText(row.Name .. " : " .. amount)
                    changed = true
                end
                visible[#visible + 1] = row
            elseif IsValid(row) then
                row:Remove()
                rows[key] = nil
                changed = true
            end
        end
        orderedRows = visible
        return changed
    end

    -- Dimensionne explicitement le panneau, la zone défilante et ses lignes.
    root.Think = function(self)
        if not MININGSYSTEM.CanUse(ply) or not menu:IsVisible() then self:Remove() return end

        local changed = false
        if RealTime() >= nextRefresh then
            nextRefresh = RealTime() + 0.15
            changed = RefreshRows()
        end

        local w, h = menu:GetSize()
        if w <= 0 or h <= 0 then w, h = ScrW(), ScrH() end
        local margin, pad = S(16), S(8)
        local left, right = margin, w - margin
        local widgets, tools = menu.DesktopWidgets, menu.Canvas
        if IsValid(widgets) and widgets:IsVisible() then
            local widgetX = widgets:GetPos()
            left = math.max(left, widgetX + widgets:GetWide() + margin)
        end
        if IsValid(tools) and tools:IsVisible() then
            local toolX = tools:GetPos()
            right = math.min(right, toolX - margin)
        end
        if right - left < S(260) then right = w - margin end
        if right - left < S(260) then left = margin end

        local rowH, gap, headerH = S(40), S(6), S(34)
        local rowsH = math.max(1, #orderedRows) * (rowH + gap)
        local width = math.floor(math.min(math.Clamp(w * 0.22, S(340), S(420)), right - left))
        local height = math.floor(math.min(headerH + pad * 2 + rowsH, h * 0.55))
        local y = math.floor((h - height) / 2)
        local oldX, oldY = self:GetPos()
        if not changed and self:GetWide() == width and self:GetTall() == height
            and oldX == left and oldY == y and self.ScaleHeight == ScrH() then return end

        self.ScaleHeight = ScrH()
        self:SetSize(width, height)
        self:SetPos(left, y)
        title:SetPos(pad, pad)
        title:SetSize(width - pad * 2, headerH)
        list:SetPos(pad, pad + headerH)
        list:SetSize(width - pad * 2, height - headerH - pad * 2)

        local barW = math.max(5, S(5))
        list:GetVBar():SetWide(barW)
        local rowW = list:GetWide() - (rowsH > list:GetTall() and barW + pad or 0)
        surface.SetFont("LD.Small")
        local buttonW = math.max(S(76), surface.GetTextSize(lang.Drop) + S(16))
        for index, row in ipairs(orderedRows) do
            row:SetPos(0, (index - 1) * (rowH + gap))
            row:SetSize(rowW, rowH)
            local textRight = rowW - pad
            if IsValid(row.DropButton) then
                row.DropButton:SetPos(rowW - buttonW - S(5), S(5))
                row.DropButton:SetSize(buttonW, rowH - S(10))
                textRight = rowW - buttonW - S(13)
            end
            row.Label:SetPos(S(12), 0)
            row.Label:SetSize(math.max(0, textRight - S(12)), rowH)
        end
        list:GetCanvas():InvalidateLayout(true)
        list:InvalidateLayout(true)
    end
    root:Think()
end

-- Prend aussi en charge l'ouverture historique de GeraltMine après le layout du menu.
hook.Add("OnContextMenuOpen", "OpenDropPanel", function()
    timer.Simple(0, DropOre)
end)
hook.Add("ContextMenuOpened", "OpenDropPanel", DropOre)
hook.Add("OnContextMenuClose", "CloseDropPanel", function()
    timer.Simple(0, function()
        if not IsValid(g_ContextMenu) or not g_ContextMenu:IsVisible() then CloseDropPanel() end
    end)
end)
hook.Add("ContextMenuClosed", "CloseDropPanel", function()
    if not IsValid(g_ContextMenu) or not g_ContextMenu:IsVisible() then CloseDropPanel() end
end)

