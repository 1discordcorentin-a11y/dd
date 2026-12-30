-- oink.industries
-- lua source: addons/ark_webshop/lua/autorun/client/cl_ark_vendor.lua
ARK_BIGNET.Receive('ARK_WebVendorEditor', function(data)
    local ent = Entity(data.entity or -1)
    local rows = data.rows or {}
    if not IsValid(ent) or not ARK_UI then return end
    local ui = ARK_UI
    local frame = ui.Frame({title = 'VENDEUR PNJ', sub = 'Choisissez le catalogue attribué à ce personnage', w = 580, h = 650})
    local scroll = ui.Scroll(frame.Body)
    scroll:Dock(FILL)
    local search = ui.Input(frame.Body, 'Rechercher un vendeur…', {host = frame})
    search:Dock(TOP)
    search:SetZPos(0) scroll:SetZPos(1)
    local buttons = {}
    for _, row in ipairs(rows) do
        local button = ui.Button(scroll, row.name, {onClick = function()
            if not IsValid(ent) then frame:Remove() return end
            net.Start('ARK_WebVendorSet') net.WriteEntity(ent) net.WriteString(row.id) net.SendToServer()
            frame:Remove()
        end})
        button:Dock(TOP)
        button:DockMargin(0, 0, 0, ui.S(6))
        buttons[#buttons + 1] = {button = button, name = string.lower(row.name)}
    end
    search.OnChange = function(input)
        local query = string.lower(input:GetValue())
        for _, entry in ipairs(buttons) do entry.button:SetVisible(string.find(entry.name, query, 1, true) ~= nil) end
        scroll:InvalidateLayout(true)
    end
end)

ARK_BIGNET.Receive('ARK_WebVendorCatalogue', function(data)
    if not ARK_UI then return end
    local ui = ARK_UI
    local frame = ui.Frame({title = data.name or 'VENDEUR', sub = 'Catalogue web synchronisé · aperçu administrateur · prix en jeu conservés', w = 850, h = 700})
    local preview = vgui.Create('DModelPanel', frame.Body)
    preview:Dock(RIGHT) preview:SetWide(ui.S(300))
    local scroll = ui.Scroll(frame.Body) scroll:Dock(FILL)
    local rows = data.rows or {}
    if #rows == 0 then ui.Empty(scroll, 'Aucun article attribué. Configurez ce vendeur depuis le site.') end
    for _, row in ipairs(rows) do
        local item = row
        local button = ui.Button(scroll, item.name .. ' · ' .. (item.price and tostring(item.price) .. ' ryos' or 'Prix à définir'), {onClick = function()
            if not isstring(item.model) or not file.Exists(item.model, 'GAME') then return end
            preview:SetModel(item.model)
            local model = preview:GetEntity()
            if not IsValid(model) then return end
            model:SetSkin(item.skin or 0)
            local low, high = model:GetRenderBounds()
            local center = (low + high) * 0.5
            local size = math.max(high.x-low.x, high.y-low.y, high.z-low.z, 1)
            preview:SetLookAt(center) preview:SetCamPos(center + Vector(size, size, size * 0.3))
            local sequence = model:LookupSequence('idle_all_01')
            if sequence and sequence >= 0 then model:ResetSequence(sequence) end
        end})
        button:Dock(TOP) button:DockMargin(0, 0, 0, ui.S(6))
    end
end)

