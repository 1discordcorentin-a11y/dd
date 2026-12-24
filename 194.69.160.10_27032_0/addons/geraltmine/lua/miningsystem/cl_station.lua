-- oink.industries
-- lua source: addons/geraltmine/lua/miningsystem/cl_station.lua
-- Magasin et etabli : chrome LDUI, presentation industrielle de l'armurerie.
if not CLIENT then return end

local active
local gradient = Material("vgui/gradient-u")

--- Ouvre une station miniere. craft (boolean) choisit les recettes ou le magasin.
function MININGSYSTEM.OpenStation(craft)
	if not MININGSYSTEM.CanUse(LocalPlayer()) then return end
    if not LDUI then return end
    if IsValid(active) then active:Remove() end
    local S, C = LDUI.S, LDUI.C
    local lang = MINING_Language[MININGSYSTEM.CurrentLanguage]
    local ply = LocalPlayer()
    local root = vgui.Create("EditablePanel")
    active = root
    root:SetSize(ScrW(), ScrH())
    root:MakePopup()
    local W, H = root:GetSize()
    local headerH, catH, stripH = S(80), S(56), S(150)
    local gap, pad = S(16), S(24)
    local stageY = headerH + catH + stripH + gap
    local infoW = math.max(S(340), W * 0.25)
    local selected, selectedCategory, sending = nil, nil, false
    local categories, items = {}, {}
    if craft then
        categories[1] = {id = "all", name = lang.All}
        for _, category in ipairs(MININGSYSTEM.Categories) do
            categories[#categories + 1] = {id = category.Name, name = category.Name == "Weapons" and "Armes" or (category.Name == "Other" and "Divers" or category.Name)}
        end
        for _, item in pairs(MININGSYSTEM.Recipes) do items[#items + 1] = item end
    else
        categories = {{id = "tools", name = "Outils"}, {id = "all", name = "Tous les matériaux"}, {id = "Ore", name = "Minerais"}, {id = "Gem", name = "Gemmes"}, {id = "Wood", name = "Bois"}}
        items = {
            {Name = "Pioche", Type = "tools", ToolClass = "cms_pickaxe", Price = 0, MaterialModel = "models/weapons/melee/w_fireaxe.mdl"},
            {Name = "Foreuse", Type = "tools", ToolClass = "cms_drill", Price = 50, MaterialModel = "models/geralts/preda/w_bur.mdl", PreviewDistanceScale = 0.25},
        }
        for _, item in pairs(MININGSYSTEM.Ores) do items[#items + 1] = item end
    end
    table.sort(items, function(a, b)
        local pa, pb = tonumber(a.CraftPrice or a.Price) or 0, tonumber(b.CraftPrice or b.Price) or 0
        if pa == pb then return a.Name < b.Name end
        return pa < pb
    end)

    root.Paint = function(_, w, h)
        LDUI.PaintBlur(root, 1)
        surface.SetDrawColor(C.surface) surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(C.inset) surface.DrawRect(0, 0, w, headerH)
        surface.SetDrawColor(C.red) surface.DrawRect(0, 0, w, S(2))
        surface.SetDrawColor(C.card) surface.DrawRect(0, headerH, w, catH)
        surface.SetDrawColor(C.inset) surface.DrawRect(0, headerH + catH, w, stripH)
        draw.SimpleText("EXTRACTION // " .. (craft and "FABRICATION" or "APPROVISIONNEMENT"), "LD.Overline", pad, S(15), C.dim)
        draw.SimpleText(craft and lang.WorkbenchTitle or lang.MinerTitle, "LD.Headline", pad, S(34), C.text)
        draw.SimpleText(lang.MoneySubtitle .. DarkRP.formatMoney(ply:getDarkRPVar("money") or 0), "LD.Body", w - S(88), S(30), C.text, TEXT_ALIGN_RIGHT)
        local levelText = string.format("%d", ply:GetNWInt("CMS_MiningLevel"))
        if not craft then
            levelText = "Niveau " .. levelText .. "  /  Expérience " .. ply:GetNWInt("CMS_LevelProgress")
        end
        draw.SimpleText(levelText, "LD.Small", w - S(88), S(53), C.muted, TEXT_ALIGN_RIGHT)
        draw.SimpleText(craft and "RECETTES  /  Sélectionnez un objet" or (selectedCategory == "tools" and "OUTILS  /  Récupérer ou rendre votre équipement" or "MATÉRIAUX  /  Acheter ou vendre une ressource"), "LD.Overline", pad, headerH + catH + S(10), C.dim)
        surface.SetDrawColor(C.border) surface.DrawRect(0, headerH + catH + stripH, w, 1)
    end
    local close = LDUI.Button(root, "×", "ghost", function() root:Remove() end)
    close:SetPos(W - S(64), S(18)) close:SetSize(S(40), S(40))

    local stage = vgui.Create("DPanel", root)
    stage:SetPos(pad, stageY)
    stage:SetSize(W - pad * 2 - infoW - gap, H - stageY - pad)
    stage.Paint = function(_, w, h)
        LDUI.PaintBevel(0, 0, w, h, S(14), C.void, C.border)
        surface.SetMaterial(gradient) surface.SetDrawColor(C.card)
        surface.DrawTexturedRect(S(2), S(2), w - S(4), h - S(4))
        surface.SetDrawColor(C.border) surface.DrawRect(S(32), h * 0.78, w - S(64), 1)
        draw.SimpleText("APERÇU // " .. (selected and (selected.DisplayName or selected.Name) or "AUCUNE SÉLECTION"), "LD.Overline", S(20), S(18), C.dim)
        draw.SimpleText("STATION MINIÈRE", "LD.Overline", S(20), h - S(30), C.dim)
    end
    local model = vgui.Create("DModelPanel", stage)
    model:Dock(FILL) model:DockMargin(S(24), S(48), S(24), S(48))
    model:SetFOV(38)
    model:SetMouseInputEnabled(false)
    --- Cadre l'entite (Entity) apres le Dock, selon les limites et le ratio du panneau.
    model.LayoutEntity = function(self, ent)
        local w, h = self:GetSize()
        if w <= 0 or h <= 0 then return end
        if self._framedEntity == ent and self._framedW == w and self._framedH == h then return end
        ent:SetPos(vector_origin)
        ent:SetAngles(angle_zero)
        ent:SetupBones()
        local mins, maxs = ent:GetRenderBounds()
        local center = (mins + maxs) * 0.5
        local radius = math.max((maxs - mins):Length() * 0.5, 4)
        -- La sphere doit tenir dans l'angle le plus etroit, avec une marge de 15 %.
        local halfFOV = math.atan(math.tan(math.rad(self:GetFOV() * 0.5)) * math.min(1, h / w, w / h))
        local distance = radius * 1.15 / math.sin(halfFOV) * (self._previewDistanceScale or 1)
        local direction = Vector(1, 0.65, 0.35):GetNormalized()
        self:SetLookAt(center)
        self:SetCamPos(center + direction * distance)
        self.FarZ = math.max(4096, distance + radius * 2)
        self._framedEntity, self._framedW, self._framedH = ent, w, h
    end

    local fiche = vgui.Create("DPanel", root)
    fiche:SetPos(W - pad - infoW, stageY)
    fiche:SetSize(infoW, H - stageY - pad)
    fiche:DockPadding(S(20), S(20), S(20), S(20))
    fiche.Paint = function(_, w, h) LDUI.PaintBevel(0, 0, w, h, S(10), C.card, C.border) end
    local details = vgui.Create("DScrollPanel", fiche)
    details:Dock(FILL) details:SetZPos(1)
    LDUI.StyleScroll(details)
    local actions = vgui.Create("DPanel", fiche)
    actions:Dock(BOTTOM) actions:SetZPos(0) actions:SetTall(craft and S(58) or S(180))
    actions.Paint = function() end

    --- Ajoute une ligne reactive a la fiche ; text (string|function), font (string).
    local function line(text, font, color)
        local label = vgui.Create("DLabel", details)
        label:Dock(TOP) label:DockMargin(0, 0, S(8), S(10))
        label:SetFont(font or "LD.Body") label:SetTextColor(color or C.text)
        label:SetWrap(true) label:SetAutoStretchVertical(true)
        label:SetText(isfunction(text) and text() or text)
        if isfunction(text) then label.Think = function(self) self:SetText(text()) end end
        return label
    end

    --- Envoie une action existante avec une garde partagee (callback function).
    local function send(callback)
        if sending or not IsValid(root) or not MININGSYSTEM.CanUse(ply) then return end
        sending = true
        callback()
        timer.Simple(1.5, function() sending = false end)
    end

    --- Cree un bouton de fiche (label string, variant string, callback function).
    local function action(label, variant, callback)
        local button = LDUI.Button(actions, label, variant, callback)
        button:Dock(TOP) button:SetTall(S(40)) button:DockMargin(0, S(8), 0, 0)
        local think = button.Think
        button.Think = function(self)
            self:SetEnabled(selected ~= nil and not sending)
            think(self)
        end
        return button
    end

    local quantityLabel, quantity, buyButton, sellButton, toolButton
    if craft then
        action(lang.CraftButton, "primary", function()
            local item = selected
            if not item then return end
            LDUI.Confirm(root, lang.YouSure, item.Name .. " — " .. DarkRP.formatMoney(item.CraftPrice), function()
                send(function()
                    net.Start("CraftItem") net.WriteString(item.ItemID) net.SendToServer()
                end)
            end)
        end)
    else
        toolButton = action("Récupérer", "primary", function()
            if not selected or not selected.ToolClass then return end
            local item = selected
            send(function()
                net.Start("CMS_RequestTool")
                net.WriteBool(item.ToolClass == "cms_drill")
                net.WriteBool(ply:HasWeapon(item.ToolClass))
                net.SendToServer()
            end)
        end)
        local think = toolButton.Think
        toolButton.Think = function(self)
            think(self)
            if not selected or not selected.ToolClass then self:SetEnabled(false) return end
            local owned = ply:HasWeapon(selected.ToolClass)
            self._label = owned and ("Rendre : " .. selected.Name) or (selected.Price == 0 and "Récupérer gratuitement" or "Acheter · 50 jetons")
            self:SetEnabled(not sending and ply:Alive() and (owned or (ply:getDarkRPVar("money") or 0) >= selected.Price))
        end
        quantityLabel = vgui.Create("DLabel", actions)
        quantityLabel:Dock(TOP)
        quantityLabel:SetTall(S(22))
        quantityLabel:SetFont("LD.Body")
        quantityLabel:SetTextColor(C.muted)
        quantityLabel:SetText("Nombre de lots")
        quantity = LDUI.Input(actions, "1")
        quantity:Dock(TOP) quantity:SetTall(S(36)) quantity:DockMargin(0, S(8), 0, 0)
        quantity.Entry:SetNumeric(true) quantity.Entry:SetText("1")
        --- Calcule le nombre d'unités pour le nombre de lots saisi.
        --- @param item table
        --- @param buy boolean
        --- @return number|nil units, number lot
        local function tradeAmount(item, buy)
            local lot = buy and (item.TradeLot or 1) or (item.SellLot or MININGSYSTEM.SellLot)
            local lotCount = tonumber(quantity.Entry:GetValue())
            if not lotCount or lotCount ~= lotCount or lotCount < 1 or lotCount * lot > 1000 or lotCount ~= math.floor(lotCount) then
                return nil, lot
            end
            return lotCount * lot, lot
        end

        --- Achat/vente : buy (boolean), format réseau conservé.
        local function trade(buy)
            local item = selected
            if not item or item.ToolClass then return end
            local units, lot = tradeAmount(item, buy)
            if not units then
                LDUI.Toast("Saisissez un nombre entier de lots (1 000 unités maximum).", "warn")
                return
            end
            if not buy then
                local stock = ply:GetNWInt("CMS_" .. item.Name, 0)
                if stock < units then
                    LDUI.Toast(string.format("Vous avez %d unités sur les %d nécessaires. Lots vendables : %d.", stock, units, math.floor(stock / lot)), "warn")
                    return
                end
            end
            send(function()
                net.Start("OreBuyingSelling")
                net.WriteBool(buy)
                net.WriteString("CMS_" .. item.Name)
                net.WriteString(tostring(units))
                net.WriteString("") -- Champ historique ignoré par le serveur.
                net.SendToServer()
            end)
        end
        buyButton = action(lang.BuyButton, "primary", function() trade(true) end)
        sellButton = action(lang.SellButton, "secondary", function() trade(false) end)
        quantity.Think = function()
            if not selected or selected.ToolClass then return end
            local buyUnits = tradeAmount(selected, true)
            local sellUnits = tradeAmount(selected, false)
            buyButton._label = buyUnits and (lang.BuyButton .. " " .. buyUnits .. " unités") or lang.BuyButton
            sellButton._label = sellUnits and (lang.SellButton .. " " .. sellUnits .. " unités") or lang.SellButton
        end
        local suit = LDUI.Button(root, "Équipement radioprotecteur · " .. DarkRP.formatMoney(MININGSYSTEM.RadioactiveSuitPrice), "secondary", function()
            LDUI.Confirm(root, "Acheter l'équipement radioprotecteur ?", DarkRP.formatMoney(MININGSYSTEM.RadioactiveSuitPrice), function()
                send(function() net.Start("SetPlayerSuit") net.SendToServer() end)
            end)
        end)
        suit:SetPos(W - pad - S(400), headerH + S(10)) suit:SetSize(S(400), catH - S(20))
    end

    --- Rafraichit la fiche et cadre le modele d'un objet (item table|nil).
    local function selectItem(item)
        selected = item
        details:Clear()
        if not craft then
            local isTool = item ~= nil and item.ToolClass ~= nil
            toolButton:SetVisible(isTool)
            quantityLabel:SetVisible(not isTool and item ~= nil)
            quantity:SetVisible(not isTool and item ~= nil)
            buyButton:SetVisible(not isTool and item ~= nil)
            sellButton:SetVisible(not isTool and item ~= nil and MININGSYSTEM.PlayerOreSalesEnabled ~= false)
            actions:SetTall(isTool and S(58) or S(180))
            actions:InvalidateLayout(true)
            fiche:InvalidateLayout(true)
            quantity.Entry:SetText("1")
        end
        model:SetVisible(item ~= nil)
        if not item then line("Aucun objet dans cette catégorie.", "LD.Body", C.muted) return end
        line(item.DisplayName or item.Name, "LD.Headline")
        line(craft and "FABRICATION" or (item.ToolClass and "ÉQUIPEMENT MINIER" or "RESSOURCE"), "LD.Overline", C.dim)
        if item.ToolClass then
            line(item.Price == 0 and "Dotation gratuite" or "Prix : 50 jetons", "LD.Subhead")
            line(function() return ply:HasWeapon(item.ToolClass) and "Cet outil est dans votre équipement. Vous pouvez le rendre au magasin." or "Récupérez cet outil pour travailler dans la mine." end)
            if item.Price > 0 then line("La restitution de la foreuse ne donne pas lieu à un remboursement.", "LD.Small", C.muted) end
        elseif craft then
            line(lang.CraftPrice .. DarkRP.formatMoney(item.CraftPrice), "LD.Subhead")
            line(lang.RequiredLevel .. string.format("%d", tonumber(item.Level) or 0))
            line(lang.RequiredResources, "LD.Subhead", C.muted)
            for _, resource in pairs(item.Resources or {}) do
                local required, name = resource[1], resource[2]
                local ore = MININGSYSTEM.Ores[name]
                line(function() return (ore and ore.DisplayName or name) .. " : " .. ply:GetNWInt("CMS_" .. name) .. " / " .. required end)
            end
        else
            line(function() return lang.InInventory .. ply:GetNWInt("CMS_" .. item.Name) end, "LD.Subhead")
            line(lang.BuyPrice .. DarkRP.formatMoney(item.Price * MININGSYSTEM.BuyPriceMultiplier) .. " / " .. (item.TradeLot or 1) .. " unités")
            if MININGSYSTEM.PlayerOreSalesEnabled ~= false then
                local sellLot = item.SellLot or MININGSYSTEM.SellLot
                line(lang.SellPrice .. DarkRP.formatMoney(MININGSYSTEM.SellLotPrice) .. " / " .. sellLot .. " unités")
                line(function()
                    local stock = ply:GetNWInt("CMS_" .. item.Name, 0)
                    local lots = math.floor(stock / sellLot)
                    return string.format("Lots vendables : %d (%d unités)", lots, lots * sellLot)
                end, "LD.Small", C.muted)
            end
        end
        model:SetModel(craft and item.Model or item.MaterialModel)
        model._previewDistanceScale = item.PreviewDistanceScale or 1
        if IsValid(model.Entity) then
            model:SetColor((craft or item.ToolClass) and C.text or item.Color)
            model._framedEntity = nil
        end
    end

    local strip = vgui.Create("DHorizontalScroller", root)
    strip:SetPos(pad, headerH + catH + S(30)) strip:SetSize(W - pad * 2, stripH - S(40))
    strip:SetOverlap(-S(10))
    --- Reconstruit la bande d'objets pour une categorie (id string).
    local function selectCategory(id)
        selectedCategory = id
        strip:Clear()
        strip:SetScroll(0)
        local first
        for _, item in ipairs(items) do
            if (id == "all" and not item.ToolClass) or (craft and item.Category or item.Type) == id then
                first = first or item
                local card = vgui.Create("DButton", strip)
                card:SetText("") card:SetSize(S(210), stripH - S(44))
                card.Paint = function(self, w, h)
                    LDUI.PaintBevel(0, 0, w, h, S(8), self:IsHovered() and C.inset or C.card, selected == item and C.red or C.border)
                    draw.SimpleText(craft and "RECETTE" or (item.ToolClass and "OUTIL" or "MATÉRIAU"), "LD.Overline", S(12), S(12), C.dim)
                    draw.SimpleText(item.DisplayName or item.Name, "LD.Subhead", S(12), S(34), C.text)
                    draw.SimpleText(item.ToolClass and (item.Price == 0 and "Dotation gratuite" or "50 jetons") or (DarkRP.formatMoney(item.CraftPrice or item.Price * MININGSYSTEM.BuyPriceMultiplier) .. (item.TradeLot and " / " .. item.TradeLot .. " unités" or "")), "LD.Body", S(12), h - S(27), C.muted)
                end
                card.DoClick = function() surface.PlaySound(MININGSYSTEM.ClickSound) selectItem(item) end
                strip:AddPanel(card)
            end
        end
        selectItem(first)
    end
    local tabs = vgui.Create("DHorizontalScroller", root)
    tabs:SetPos(pad, headerH + S(10)) tabs:SetSize(W - pad * 2 - (craft and 0 or S(420)), catH - S(20))
    tabs:SetOverlap(-S(10))
    for _, category in ipairs(categories) do
        local tab = LDUI.Button(tabs, category.name, "ghost", function() selectCategory(category.id) end)
        surface.SetFont("LD.Subhead")
        local textW = surface.GetTextSize(category.name)
        tab:SetSize(math.max(S(110), textW + S(32)), catH - S(20))
        tab.Paint = function(self, w, h)
            LDUI.PaintBevel(0, 0, w, h, S(8), selectedCategory == category.id and C.red or (self:IsHovered() and C.inset or C.surface), C.border)
            draw.SimpleText(category.name, "LD.Subhead", w * 0.5, h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        tabs:AddPanel(tab)
    end
    selectCategory(craft and "all" or "tools")
    root.OnKeyCodePressed = function(_, key) if key == KEY_ESCAPE then root:Remove() end end
    root.Think = function()
        if not MININGSYSTEM.CanUse(ply) then root:Remove() return end
        if ScrW() ~= W or ScrH() ~= H then root:Remove() MININGSYSTEM.OpenStation(craft) end
    end
end

