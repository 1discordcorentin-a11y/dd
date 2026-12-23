-- oink.industries
-- lua source: addons/ld_mapscript/lua/ld_mapscript/cl_safety.lua
local state, frame, status, detail = {}, nil, nil, nil
local pending
local mouseHint
local interactiveMode = false

-- Envoie une decision pour l'identifiant d'incident affiche (string -> nil).
local function Send(action)
    if pending then return end
    local request = {action = action, id = state.id or 0, frame = frame}
    pending = request
    net.Start("LD.Reactor.Action")
    net.WriteUInt(request.id, 32)
    net.WriteString(action)
    net.SendToServer()
    timer.Simple(1.5, function()
        if pending == request then pending = nil end
    end)
end

-- Actualise le panneau sans le reconstruire sous le curseur.
local function Update()
    if not IsValid(status) then return end
    local LDUI = _G.LDUI
    local color = LDUI.C.ok
    local headline = "Fusion verrouillée"
    local summary = "Arrêt automatique si le cœur atteint le seuil de fusion."
    if state.melting then
        color = LDUI.C.err
        headline = "Fusion en cours"
        local seconds = state.meltdownRemaining or 0
        if seconds > 0 then
            summary = ("%d min %02d s avant la première explosion. Vous pouvez encore interrompre la fusion."):format(
                math.floor(seconds / 60), seconds % 60)
        else
            summary = "Interrompez la fusion avant le nettoyage de la carte."
        end
    elseif state.approved then
        color = LDUI.C.warn
        headline = "Fusion autorisée"
        summary = ("Autorisation de %s · %d s restantes."):format(state.approver, state.remaining)
    end
    local coreStatus = "Réacteur arrêté"
    local remaining = state.transitionRemaining or 0
    if remaining > 0 and state.transition == "shutdown" then
        coreStatus = "Extinction en cours"
    elseif state.starting or (remaining > 0 and state.transition == "startup") then
        coreStatus = "Démarrage en cours"
    elseif state.active or state.melting then
        coreStatus = "Cœur " .. (state.health or 0) .. "/5"
    end
    status:SetText(headline .. "  ·  " .. coreStatus)
    status:SetTextColor(color)
    if remaining > 0 and not state.melting then
        summary = ("Séquence de la carte : %d s avant la prochaine commande."):format(remaining)
    end
    detail:SetText((state.detail or "") .. "\n" .. summary)
end

-- Bascule le panneau entre l'affichage passif et les commandes (interactive boolean).
local function SetInteractive(interactive)
    local S = _G.LDUI.S
    interactiveMode = interactive
    if interactive then frame:MakePopup() end
    frame:SetMouseInputEnabled(interactive)
    frame:SetKeyboardInputEnabled(false)
    mouseHint:SetText(interactive and "F3 · Reprendre le jeu" or "F3 · Utiliser les commandes du réacteur")
    frame:SetPos(ScrW() - frame:GetWide() - S(24), S(24))
end

-- Affiche ou actualise le panneau dans le coin de l'écran (interactive boolean).
local function Open(interactive)
    local LDUI = _G.LDUI
    if IsValid(frame) then
        if interactive then SetInteractive(true) end
        Update()
        return
    end
    if not LDUI or not LDUI.Frame then return end
    local S = LDUI.S
    frame = LDUI.Frame({title = "Sécurité du réacteur", overline = "SUPERVISION STAFF",
        wFrac = 0.36, hFrac = 0.66, minW = 460, minH = 460, maxW = 640, accent = LDUI.C.staffAccent,
        noOpenAnim = true, menuIdle = false})
    local root = frame._content
    local scroll = vgui.Create("DScrollPanel", root)
    scroll:Dock(FILL)
    LDUI.StyleScroll(scroll)
    local column = scroll:GetCanvas()
    column:DockPadding(S(16), S(12), S(16), S(12))

    -- Ajoute un libellé multilignes à la colonne et retourne son panneau.
    local function AddLabel(text, font, color, gap)
        local label = vgui.Create("DLabel", column)
        label:Dock(TOP)
        label:DockMargin(0, 0, 0, S(gap))
        label:SetFont(font)
        label:SetTextColor(color)
        label:SetWrap(true)
        label:SetAutoStretchVertical(true)
        label:SetText(text)
        return label
    end

    status = AddLabel("", "LD.Headline", LDUI.C.text, 6)
    detail = AddLabel("", "LD.Body", LDUI.C.text, 12)
    mouseHint = AddLabel("", "LD.Body", LDUI.C.text, 12)

    for _, entry in ipairs({
        {"Annuler l’autorisation de fusion", "revoke", "ok", "Rétablit l’arrêt automatique de sécurité."},
        {"Autoriser la fusion", "approve", "gold", "Permet une fusion pendant 10 minutes. Elle se déclenche uniquement si le seuil est atteint."},
        {"Arrêter le réacteur", "abort", "primary", "Coupe les bras et l’alimentation. Interrompt une fusion en cours."},
        {"Redémarrer et rétablir le courant", "restart", "ok", "Relance le réacteur et réactive ses protections. Le courant revient après la séquence de démarrage."}
    }) do
        local action = entry[2]
        local button = LDUI.Button(column, entry[1], entry[3], function() Send(action) end)
        button:Dock(TOP)
        button:SetTall(S(44))
        button:DockMargin(0, 0, 0, S(5))
        AddLabel(entry[4], "LD.Body", LDUI.C.text, 16)
        local buttonThink = button.Think
        button.Think = function(self)
            local enabled = false
            if not pending and action == "restart" then
                enabled = state.canRestart
            elseif not pending and action == "abort" then
                enabled = state.canShutdown
            elseif not pending and (state.id or 0) > 0 then
                if action == "approve" then
                    enabled = not state.approved and not state.melting
                elseif action == "revoke" then
                    enabled = state.approved and not state.melting
                end
            end
            self:SetEnabled(enabled == true)
            self._variant = enabled and entry[3] or "secondary"
            if action == "abort" then
                self._label = state.melting and "Interrompre la fusion en cours" or entry[1]
            end
            buttonThink(self)
        end
    end
    SetInteractive(interactive)
    Update()
end

net.Receive("LD.Reactor.State", function()
    state = net.ReadTable()
    Update()
    if state.openPanel then
        if pending and pending.action == "status" then pending = nil end
        Open(true)
    elseif pending and pending.action == state.appliedAction and pending.id == state.id then
        local clickedFrame = pending.frame
        pending = nil
        if IsValid(clickedFrame) and clickedFrame == frame then SetInteractive(false) end
    elseif state.alert then
        Open(false)
    end
end)
concommand.Add("ld_reactor_panel", function() Send("status") end)

local f3Down = false
hook.Add("Think", "LD.Reactor.TogglePanelMouse", function()
    local down = input.IsKeyDown(KEY_F3)
    if down and not f3Down and IsValid(frame) and not frame._closing
        and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then
        SetInteractive(not interactiveMode)
        if interactiveMode then
            local x, y = frame:LocalToScreen(math.floor(frame:GetWide() / 2), math.floor(frame:GetTall() / 2))
            input.SetCursorPos(x, y)
        end
    end
    f3Down = down
end)

