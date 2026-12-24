-- oink.industries
-- lua source: addons/ld_amnesiques/lua/ld_amnesiques/cl_interface.lua
local A = LDAmnesiques
local LDUI = _G.LDUI
local frame
local prepareSequence = 0
local S, C = LDUI.S, LDUI.C
local colors = {preserve = Color(86, 139, 110), erased = Color(194, 91, 90),
    altered = Color(151, 126, 184), blocked = Color(206, 151, 65)}
local captions = {E = "Émotions atténuées", F = "Identité effacée", G = "Souvenirs mis en doute", I = "Accès temporairement bloqué"}
local segments = {
    A = {{0.90, 1}}, B = {{0.60, 1}}, C = {{0.17, 0.22}, {0.49, 0.54}, {0.78, 0.83}},
    D = {{0, 0.42}}, F = {{0, 1}},
}
local equipment = {
    injecteur = "Visez une personne à portée de main et maintenez le contact pendant le geste. Le clic droit demande une confirmation pour vous injecter la dose.",
    spray = "Orientez le diffuseur vers les personnes proches. Une pression expose les personnes visibles dans le cône de pulvérisation.",
    lanceur = "Visez directement la personne à atteindre. Une capsule agit à l’impact. Le chargeur se remplit depuis ce dossier.",
}

-- Touche effective de l’opérateur, y compris avec une configuration personnalisée.
local function menuKey()
    return string.upper(input.LookupBinding("+reload") or "R")
end

-- HUD de l’appareil actif.
function A.DrawDeviceHUD(wep)
    if not LDUI then return end
    local id = wep:GetProtocol()
    local protocol = A.Protocols[id]
    local text = protocol and ("Classe " .. id .. " · " .. protocol.name) or "Aucun protocole préparé"
    if A.Classes[wep:GetClass()] == "lanceur" then text = text .. "   ·   " .. wep:Clip1() .. "/6" end
    local y = ScrH() * 0.68
    draw.SimpleTextOutlined(text, "LD.Subhead", ScrW()/2, y, protocol and protocol.color or LDUI.C.text,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    draw.SimpleTextOutlined(menuKey() .. " — Protocoles et manuel", "LD.Body", ScrW()/2, y + LDUI.S(25),
        color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
end

-- Texte de dossier fluide, mesuré après mise en page par Derma.
local function paragraph(parent, text, font, color)
    local label = vgui.Create("DLabel", parent)
    label:Dock(TOP)
    label:DockMargin(0, 0, 0, LDUI.S(10))
    label:SetFont(font or "LD.Body")
    label:SetTextColor(color or LDUI.C.text)
    label:SetText(text)
    label:SetWrap(true)
    label:SetAutoStretchVertical(true)
    return label
end

local function action(parent, title, variant, fn)
    local button = LDUI.Button(parent, title, variant, fn)
    button:Dock(TOP)
    button:SetTall(LDUI.S(42))
    button:DockMargin(0, 0, 0, LDUI.S(5))
    return button
end

-- Repère du présent identique sur toutes les lignes du diagramme.
local function axis(w)
    local start = LDUI.S(38)
    return start, math.floor((w - start - LDUI.S(12)) * 2 / 3), w - LDUI.S(12)
end

-- Trace une ligne consultable du manuel, ou un aperçu dans une fiche.
local function timeline(parent, id, selectClass)
    local row = vgui.Create(selectClass and "DButton" or "DPanel", parent)
    row:Dock(TOP)
    row:SetTall(S(34))
    if selectClass then
        row:SetText("")
        row:SetTooltip(A.Protocols[id].name)
        row.DoClick = function() selectClass(id) end
    end
    row.Paint = function(self, w, h)
        local x, past, right = axis(w)
        local present, top, height = x + past, LDUI.S(5), h - LDUI.S(10)
        local fill = id == "I" and colors.blocked or (id == "E" or id == "G") and colors.altered or colors.preserve
        draw.SimpleText(id, "LD.Subhead", LDUI.S(8), h/2, LDUI.C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.RoundedBox(3, x, top, past, height, fill)
        for _, span in ipairs(segments[id] or {}) do
            surface.SetDrawColor(colors.erased)
            surface.DrawRect(x + past * span[1], top, past * (span[2] - span[1]), height)
        end
        draw.RoundedBox(3, present + 2, top, right - present - 2, height, LDUI.C.card)
        if id == "H" then
            local last = present + (right - present) * 0.78
            surface.SetDrawColor(colors.blocked)
            surface.DrawOutlinedRect(present + 2, top, last - present - 2, height, 1)
            for dx = 0, last - present + height, math.max(4, LDUI.S(9)) do
                local l, r = math.max(0, dx - height), math.min(last - present - 2, dx)
                if r > l then surface.DrawLine(present + 2 + l, top + dx - l, present + 2 + r, top + dx - r) end
            end
        end
        surface.SetDrawColor(C.borderHover)
        surface.DrawLine(present, 0, present, h)
        if captions[id] then
            draw.SimpleText(captions[id], "LD.Body", x + past / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if selectClass and self:IsHovered() then
            surface.SetDrawColor(LDUI.C.text)
            surface.DrawOutlinedRect(0, 0, w, h)
        end
    end
end

local function axisHeader(parent)
    local panel = vgui.Create("DPanel", parent)
    panel:Dock(TOP)
    panel:SetTall(LDUI.S(30))
    panel.Paint = function(_, w)
        local x, past, right = axis(w)
        for _, tick in ipairs({{"Naissance", x, TEXT_ALIGN_LEFT}, {"Présent", x + past, TEXT_ALIGN_CENTER}, {"Futur", right, TEXT_ALIGN_RIGHT}}) do
            draw.SimpleText(tick[1], "LD.Body", tick[2], 0, LDUI.C.muted, tick[3])
        end
    end
end

-- Crée un bloc d’article dimensionné par ses libellés et ses champs.
local function section(parent, title)
    local card = vgui.Create("DListLayout", parent)
    card:Dock(TOP)
    card:DockMargin(0, 0, 0, S(10))
    card:DockPadding(S(16), S(11), S(16), S(4))
    card:SetTall(S(54))
    card.Paint = function(_, w, h)
        LDUI.PaintBevel(0, 0, w, h, S(7), C.card, C.border)
    end
    paragraph(card, title, "LD.Subhead")
    return card
end

-- Construit le manuel, ou le feuillet de confirmation d’auto-injection.
local function open(wep, confirm, loaded, saved)
    local ply = LocalPlayer()
    if not IsValid(wep) or ply:GetActiveWeapon() ~= wep then return end
    local device = A.Classes[wep:GetClass()]
    if not device or (confirm and not A.Protocols[loaded]) then return end
    if IsValid(frame) then frame:Remove() end
    local fr = LDUI.Frame({
        title = confirm and "Confirmation d’auto-injection" or "Manuel des protocoles amnésiques",
        overline = "FONDATION SCP  /  DÉPARTEMENT SCIENTIFIQUE",
        bevel = true, footerH = 0, menuIdle = false,
        wFrac = confirm and 0.44 or 0.73, hFrac = confirm and 0.48 or 0.82,
        minW = confirm and 520 or 880, maxW = confirm and 700 or 1360,
        minH = confirm and 340 or 580, maxH = 920,
    })
    frame = fr
    fr.AmnesicWeapon = wep
    local previousThink = fr.Think
    fr.Think = function(self)
        if not IsValid(wep) or ply:GetActiveWeapon() ~= wep or not ply:Alive() then self:Remove() return end
        if previousThink then previousThink(self) end
    end

    local function send(name, id, context, sequence)
        net.Start("LDAmn." .. name)
        net.WriteEntity(wep)
        if id then net.WriteString(id) end
        if context then net.WriteString(context) end
        if sequence then net.WriteUInt(sequence, 16) end
        net.SendToServer()
    end

    local body = fr._content
    if confirm then
        local buttons = vgui.Create("DPanel", body)
        buttons:Dock(BOTTOM)
        buttons:SetTall(S(95))
        buttons.Paint = nil
        action(buttons, "Oui, m’injecter la classe " .. loaded, "primary", function()
            send("Confirm", loaded)
            fr:Remove()
        end)
        action(buttons, "Annuler", "secondary", function() fr:Remove() end)
        local scroll = vgui.Create("DScrollPanel", body)
        scroll:Dock(FILL)
        LDUI.StyleScroll(scroll)
        local protocol = A.Protocols[loaded]
        paragraph(scroll, "CIBLE DE L’INJECTION · VOUS-MÊME", "LD.Mono", protocol.color)
        paragraph(scroll, "Classe " .. loaded .. " · " .. protocol.name, "LD.Headline", protocol.color)
        paragraph(scroll, "Voulez-vous vraiment vous administrer cette dose ? L’effet ci-dessous s’appliquera à votre personnage.", "LD.Subhead")
        local card = section(scroll:GetCanvas(), "Effet sur vous")
        paragraph(card, A.Instruction(loaded))
        if protocol.field and saved ~= "" then
            paragraph(card, protocol.field, "LD.Subhead")
            paragraph(card, saved)
        end
        return
    end

    local sidebar = vgui.Create("DScrollPanel", body)
    sidebar:Dock(LEFT)
    sidebar:SetWide(S(278))
    sidebar:DockMargin(0, 0, S(18), 0)
    LDUI.StyleScroll(sidebar)

    local workspace = vgui.Create("DPanel", body)
    workspace:Dock(FILL)
    workspace.Paint = nil
    local toolbar = vgui.Create("DPanel", workspace)
    toolbar:Dock(TOP)
    toolbar:SetTall(S(38))
    toolbar:DockMargin(0, 0, 0, S(12))
    toolbar.Paint = nil
    local footer = vgui.Create("DPanel", workspace)
    footer:Dock(BOTTOM)
    footer:SetTall(S(84))
    footer:DockMargin(0, S(10), 0, 0)
    footer.Paint = nil
    local detail = vgui.Create("DScrollPanel", workspace)
    detail:Dock(FILL)
    LDUI.StyleScroll(detail)

    -- Le pied de page garde l’action et sa réponse visibles pendant la lecture.
    local footerInfo = vgui.Create("DLabel", footer)
    footerInfo:Dock(TOP)
    footerInfo:SetTall(S(34))
    footerInfo:SetFont("LD.Body")
    footerInfo:SetTextColor(C.text)
    footerInfo:SetWrap(true)
    local selected, submit
    local drafts = {}
    if A.Protocols[loaded] then drafts[loaded] = saved end
    local pending, feedback
    local function page(key)
        selected = key
        if IsValid(submit) then submit:Remove() end
        footer:SetVisible(false)
        detail:GetCanvas():Clear()
        detail:GetVBar():SetScroll(0)
        return detail:GetCanvas()
    end

    -- L’index garde les fiches verrouillées consultables et les affiche en gris.
    local function indexRow(key, title, accent, enabled, callback, reason)
        local button = action(sidebar, "", "secondary", callback)
        if reason then button:SetTooltip(reason) end
        button.PaintOver = function(_, w, h)
            local active = selected == key
            if active then
                surface.SetDrawColor(C.borderHover)
                surface.DrawOutlinedRect(0, 0, w, h, S(2))
            end
            surface.SetDrawColor(enabled and accent or C.muted)
            surface.DrawRect(S(2), S(2), S(active and 10 or 6), h - S(4))
            draw.SimpleText(title, "LD.Body", S(20), h / 2, enabled and C.text or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if A.Protocols[key] and loaded == key then
                draw.SimpleText("PRÊT", "LD.Caption", w - S(10), h / 2, accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    local function showClass(id)
        local pane, protocol = page(id), A.Protocols[id]
        local allowed, reason = A.Allowed(ply, device, id)
        paragraph(pane, "PROTOCOLE  /  CLASSE " .. id, "LD.Mono", protocol.color)
        paragraph(pane, protocol.name, "LD.Display")
        local methods = (A.RemoteProtocols[id] or ply:IsSuperAdmin()) and "Injecteur · Spray · Capsule de paintball" or "Injecteur"
        paragraph(pane, methods, "LD.Body", C.muted)
        if not allowed then
            paragraph(section(pane, "Consultation"), reason, "LD.Body", C.muted)
        end
        paragraph(section(pane, "Consigne affichée au sujet"), A.Instruction(id))
        local entry
        if allowed and protocol.field then
            local card = section(pane, "Contexte obligatoire")
            paragraph(card, protocol.field)
            paragraph(card, "Remplissez le champ ci-dessous pour activer « Préparer ». Ce contexte sera communiqué au sujet.", "LD.Body", C.muted)
            local field = LDUI.Input(card, protocol.example)
            field:Dock(TOP)
            field:SetTall(S(42))
            field:DockMargin(0, 0, 0, S(8))
            entry = field.Entry
            entry:SetUpdateOnType(true)
            entry:SetText(drafts[id] or "")
        end
        if protocol.ending then paragraph(section(pane, "Fin de l’effet"), protocol.ending) end
        local memory = section(pane, "Effet sur la mémoire")
        axisHeader(memory)
        timeline(memory, id)
        if not allowed then return end

        footer:SetVisible(true)
        -- Les contrôles suivent le brouillon local et l’accusé de réception du serveur.
        local function update()
            local context = entry and string.Trim(entry:GetValue()) or ""
            local ready = loaded == id and saved == context
            local status = ready and ("Classe " .. id .. " préparée.") or "Préparez cette classe pour équiper l’appareil."
            if feedback and feedback.id == id then status = feedback.text end
            if entry and context == "" then status = "Préparation bloquée · Remplissez le champ « " .. protocol.field .. " »." end
            if #context > A.MaxContext then status = "Consigne trop longue. Raccourcissez le texte." end
            if pending then status = "Validation par le serveur…" end
            footerInfo:SetText(status)
            submit._label = ready and "Classe " .. id .. " préparée" or "Préparer la classe " .. id
            submit:SetEnabled(not pending and not ready and (not entry or #context > 0) and #context <= A.MaxContext)
        end
        submit = action(footer, "Préparer la classe " .. id, "primary", function()
            if pending then return end
            local context = entry and string.Trim(entry:GetValue()) or ""
            prepareSequence = (prepareSequence + 1) % 65536
            pending = {id = id, context = context, sequence = prepareSequence}
            local request = pending
            feedback = nil
            update()
            send("Prepare", id, context, request.sequence)
            timer.Simple(1.5, function()
                if not IsValid(fr) or pending ~= request then return end
                pending = nil
                feedback = {id = id, text = "Aucune confirmation reçue. Réessayez."}
                if selected == id then update() end
            end)
        end)
        if entry then
            entry.OnValueChange = function(self)
                drafts[id] = self:GetValue()
                feedback = nil
                update()
            end
        end
        fr.RefreshProtocolFooter = update
        update()
    end

    fr.OnProtocolPrepared = function(id, accepted, message, sequence)
        if not pending or pending.sequence ~= sequence or pending.id ~= id then return end
        if accepted then loaded, saved = id, pending.context end
        pending = nil
        feedback = {id = id, text = message}
        if IsValid(submit) then fr.RefreshProtocolFooter() end
    end

    local function guide()
        local pane = page("guide")
        paragraph(pane, "NOTICE OPÉRATEUR", "LD.Mono", C.muted)
        paragraph(pane, "Procédure d’administration", "LD.Display")
        local card = section(pane, "Préparer la dose")
        paragraph(card, "Comparez les effets dans l’atlas, puis ouvrez la fiche de la classe retenue. Si la fiche demande un souvenir ou une période, renseignez ce champ avant de préparer la dose.")
        paragraph(section(pane, "Administrer avec l’appareil équipé"), equipment[device])
        paragraph(section(pane, "Informer le sujet"), "Après l’administration, indiquez au sujet quels troubles il peut ressentir. Pour les classes H et I, consignez l’heure d’administration et réévaluez le sujet à la fin de la période d’effet.")
    end

    local function atlas()
        local pane = page("atlas")
        paragraph(pane, "ANNEXE COMPARATIVE", "LD.Mono", C.muted)
        paragraph(pane, "Atlas de la mémoire", "LD.Display")
        local chart = section(pane, "Choisissez une ligne pour ouvrir sa fiche")
        axisHeader(chart)
        for _, id in ipairs(A.Order) do timeline(chart, id, showClass) end
        local legend = vgui.Create("DPanel", chart)
        legend:Dock(TOP)
        legend:SetTall(S(34))
        local keys = {{"Préservé", colors.preserve}, {"Effacé", colors.erased},
            {"Altéré", colors.altered}, {"Bloqué", colors.blocked}}
        legend.Paint = function(_, w, h)
            for index, key in ipairs(keys) do
                local x = (index - 1) * w / #keys
                surface.SetDrawColor(key[2])
                surface.DrawRect(x, h / 2 - S(4), S(8), S(8))
                draw.SimpleText(key[1], "LD.Body", x + S(14), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        paragraph(chart, "Les hachures marquent la période sans formation de souvenirs. Les proportions sont indicatives.", "LD.Body", C.muted)
    end

    local reload
    if device == "lanceur" and A.Allowed(ply, device, "A") then
        reload = LDUI.Button(toolbar, "Recharger le lanceur", "secondary", function()
            send("Charge")
            fr:Remove()
        end)
        reload:Dock(RIGHT)
        reload:SetWide(S(185))
        local buttonThink = reload.Think
        reload.Think = function(self)
            self:SetEnabled(wep:Clip1() < wep.Primary.ClipSize)
            buttonThink(self)
        end
    end
    local deviceLabel = vgui.Create("DPanel", toolbar)
    deviceLabel:Dock(FILL)
    deviceLabel.Paint = function(_, _, h)
        local status = A.Protocols[loaded] and ("Classe " .. loaded .. " prête") or "Aucune dose préparée"
        local equipmentStatus = device == "lanceur" and ("Capsules " .. wep:Clip1() .. "/" .. wep.Primary.ClipSize) or wep.PrintName
        draw.SimpleText(equipmentStatus .. "   /   " .. status, "LD.Body", 0, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    paragraph(sidebar, "SOMMAIRE", "LD.Mono", C.muted)
    indexRow("guide", "Procédure d’administration", C.text, true, guide)
    indexRow("atlas", "Atlas de la mémoire", C.text, true, atlas)
    paragraph(sidebar, "FICHES DE PROTOCOLE", "LD.Mono", C.muted)
    for _, id in ipairs(A.Order) do
        local protocol = A.Protocols[id]
        local allowed, reason = A.Allowed(ply, device, id)
        local title = id .. "   " .. protocol.name
        indexRow(id, title, protocol.color, allowed, function() showClass(id) end, not allowed and reason)
    end
    if A.Protocols[loaded] then showClass(loaded) else guide() end
end

net.Receive("LDAmn.Menu", function()
    local wep, confirm = net.ReadEntity(), net.ReadBool()
    local id, context = net.ReadString(), net.ReadString()
    open(wep, confirm, id, context)
end)

net.Receive("LDAmn.Prepared", function()
    local wep, id = net.ReadEntity(), net.ReadString()
    local accepted, message = net.ReadBool(), net.ReadString()
    local sequence = net.ReadUInt(16)
    if IsValid(frame) and frame.AmnesicWeapon == wep and frame.OnProtocolPrepared then
        frame.OnProtocolPrepared(id, accepted, message, sequence)
    end
end)

