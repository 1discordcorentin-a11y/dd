-- oink.industries
-- lua source: addons/ld_mapscript/lua/ld_mapscript/cl_warhead.lua
local state, panels, frame = {rows = {}}, {}, nil
local sending = false

-- Envoie une decision liee a une demande serveur precise (string, string, number).
local function Send(action, key, id)
    if sending then return end
    sending = true
    net.Start("LD.Warhead.Action")
    net.WriteString(action)
    net.WriteString(key or "")
    net.WriteUInt(id or 0, 32)
    net.SendToServer()
    timer.Simple(1.5, function() sending = false end)
end

-- Met a jour les textes et identifiants sans recreer les boutons sous le curseur.
local function Update()
    for key, widgets in pairs(panels) do
        if IsValid(widgets.label) then
            local row = state.rows[key] or {}
            widgets.id = row.id or 0
            local text = "Aucune demande en attente."
            if row.launched then
                text = "Activation approuvée et transmise à la carte."
            elseif widgets.id > 0 then
                text = row.requester .. " — " .. row.steamid .. "\nExpire dans " .. row.remaining .. " s."
            end
            widgets.label:SetText((row.name or key) .. "\n" .. text)
        end
    end
end

-- Ouvre la supervision staff LDUI ; approbation = lancement immediat de la sequence.
local function Open()
    local ui = _G.LDUI
    if IsValid(frame) then Update() return end
    if not ui or not ui.Frame then return end
    frame = ui.Frame({title = "Autorisation des Warheads", overline = "SUPERVISION STAFF",
        wFrac = 0.52, hFrac = 0.68, minW = 480, minH = 480, accent = ui.C.staffAccent})
    panels = {}
    local root = frame._content
    root:DockPadding(ui.S(16), ui.S(12), ui.S(16), ui.S(12))
    local hint = vgui.Create("DLabel", root)
    hint:Dock(TOP)
    hint:SetTall(ui.S(68))
    hint:SetFont("LD.Body")
    hint:SetTextColor(ui.C.text)
    hint:SetWrap(true)
    hint:SetText("Approuver lance la séquence demandée si le joueur est encore présent au bouton avec sa carte valide. Sans accord, aucun lancement.")
    local scroll = vgui.Create("DScrollPanel", root)
    scroll:Dock(FILL)
    if ui.StyleScroll then ui.StyleScroll(scroll) end
    for _, key in ipairs({"alpha", "omega"}) do
        local sequence = key
        local group = vgui.Create("DPanel", scroll)
        group:Dock(TOP)
        group:SetTall(math.max(150, ui.S(170)))
        group:DockMargin(0, 0, 0, ui.S(12))
        group.Paint = function() end
        local label = vgui.Create("DLabel", group)
        label:Dock(TOP)
        label:SetTall(math.max(62, ui.S(76)))
        label:SetFont("LD.Body")
        label:SetTextColor(ui.C.text)
        label:SetWrap(true)
        local widgets = {label = label, id = 0}
        panels[sequence] = widgets
        for _, entry in ipairs({
            {"Approuver et lancer " .. string.upper(sequence), "approve"},
            {"Refuser cette activation", "deny"}
        }) do
            local action = entry[2]
            local button = ui.Button(group, entry[1], "secondary", function()
                Send(action, sequence, widgets.id)
            end)
            button:Dock(TOP)
            button:SetTall(math.max(30, ui.S(36)))
            button:DockMargin(0, 0, 0, ui.S(4))
            button.Think = function(self) self:SetEnabled(not sending and widgets.id > 0) end
        end
    end
    Update()
end

net.Receive("LD.Warhead.State", function()
    state = net.ReadTable()
    sending = false
    Update()
    if state.alert then
        notification.AddLegacy("Warhead : décision staff requise.", NOTIFY_HINT, 8)
        surface.PlaySound("buttons/blip1.wav")
        chat.AddText("Warhead : une demande est disponible. Panneau : ld_warhead_panel")
        Open()
    end
end)
concommand.Add("ld_warhead_panel", function() Send("status") end)

