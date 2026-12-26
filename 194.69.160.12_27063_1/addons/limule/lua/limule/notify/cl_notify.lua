-- oink.industries
-- lua source: addons/limule/lua/limule/notify/cl_notify.lua
--[[ Affichage des notifications (maquettes/limule_notif1.html, N4 + actions de N5) : pilules d'une ligne en haut
     à droite, au-dessus des menus. Souris dessus (curseur visible) : la pilule s'étend (E1 de limule_notif3.html :
     une seule forme, coins arrondis de la pilule, la première ligne ne bouge pas), texte complet, boutons d'action
     et croix ronde, et son temps s'arrête. Plus de 3 à la fois : les autres se replient en « +N »,
     que le survol de la pile déplie.
       Notify.Show(texte, type, durée, id, { actions = { { label = "Voir", run = function() end }, ... } })
     Durée : nil = selon le type (5 s, 5 s, 7 s, 8 s, « en cours » jusqu'à Clear), 0 = reste affichée.
     Pas de panneau : dessin dans DrawOverlay, souris lue à chaque image. ]]--

local Notify = Limule.Notify
Limule.UI = Limule.UI or {}  -- le dossier ui se charge après notify
local UI = Limule.UI

local SHOWN, MAX_OPEN = 3, 8           -- pilules visibles repliées / pile dépliée
local ENTER, LEAVE = 0.2, 0.25
local KIND_ICON = { "info", "check-circle", "warning", "x-circle", "circle-notch" }
local KIND_DUR = { 5, 5, 7, 8, 0 }
local KIND_SOUND = { "notif_info", "success", "warn", "error" }

local items = {}
local lastDown, stackOpen = false, 0

local function kindColor(kind)
    local C = UI.Colors
    if kind == 2 then return C.Ok end
    if kind == 3 then return C.Warn end
    if kind == 4 then return C.Bad end
    if kind == 5 then return C.AccentText end
    return C.Info
end

-- Mesures en pixels écran, refaites à l'arrivée et au changement d'échelle.
local function layout(it)
    local S = UI.S
    it.font = UI.Font(13, 500)
    it.lineH = UI.LineH(it.font)
    local padL, padR, icon, gap = S(12), S(16), S(16), S(8)
    local oneLine = string.gsub(it.text, "%s*\n%s*", " ")
    it.pillText = UI.Ellipsis(oneLine, it.font, S(420) - padL - icon - gap - padR)
    it.pillW = padL + icon + gap + UI.TextW(it.pillText, it.font) + padR
    it.pillH = S(36)

    it.cardW = math.Clamp(it.pillW, S(320), S(420))
    it.lines = UI.Wrap(it.text, it.font, it.cardW - padL - icon - gap - S(40))
    local actH = 0
    it.btnW = {}
    local labelFont = UI.Font(12, 700)
    for i, a in ipairs(it.actions) do
        it.btnW[i] = UI.TextW(a.label, labelFont) + S(24)
        actH = S(10) + S(28)
    end
    -- La première ligne reste centrée sur la pilule ; les suivantes dessous, puis les boutons, puis 12 px.
    it.cardH = math.Round((it.pillH - it.lineH) / 2) + math.max(#it.lines, 1) * it.lineH + actH + S(12)
end

local function newActions(list)
    local out = {}
    for _, a in ipairs(list or {}) do
        if istable(a) and isfunction(a.run) then
            out[#out + 1] = { label = Limule.Text(a.label) or "?", run = a.run, primary = #out == 0 }
        end
    end
    return out
end

-- Affiche (ou met à jour, si id est déjà là) une notification locale.
function Notify.Show(text, kind, duration, id, opts)
    text = Limule.String.Sanitize(tostring(text or ""), { max = 1024, newlines = true })
    kind = (kind and KIND_ICON[kind]) and kind or 1
    duration = tonumber(duration)
    if not duration or duration < 0 then duration = KIND_DUR[kind] end
    local now = RealTime()
    local actions = newActions(opts and opts.actions)

    if id then
        for _, it in ipairs(items) do
            if it.id == id and not it.leaving then
                local changed = it.kind ~= kind
                it.text, it.kind, it.dur, it.born, it.actions = text, kind, duration, now, actions
                layout(it)
                if changed and KIND_SOUND[kind] then UI.Sound(KIND_SOUND[kind]) end
                return
            end
        end
    end

    local it = { text = text, kind = kind, dur = duration, id = id, born = now, actions = actions, ex = 0 }
    layout(it)
    table.insert(items, 1, it)
    if UI.Sound and KIND_SOUND[kind] then UI.Sound(KIND_SOUND[kind]) end

    -- Trop de notifications, même repliées : les plus anciennes s'en vont, sauf celle sous la souris (jamais retirée).
    local visible = 0
    for _, other in ipairs(items) do
        if not other.leaving then
            visible = visible + 1
            if visible > MAX_OPEN and not other.hovered then other.leaving = now end
        end
    end
end

-- Pour les tests : la pile telle quelle.
function Notify._Items() return items end

-- Nombre de notifications à l'écran (celles qui partent comprises).
function Notify.Count()
    return #items
end

-- Retire la notification id ; sans id, toutes (Notify.ClearAll fait pareil, pour la lisibilité).
function Notify.Clear(id)
    local now = RealTime()
    for _, it in ipairs(items) do
        if (id == nil or it.id == id) and not it.leaving then
            -- Sous la souris : elle part quand la souris s'en va, pas avant.
            if it.hovered then it.clearAfterHover = true else it.leaving = now end
        end
    end
end

function Notify.ClearAll() return Notify.Clear(nil) end

local function easeOut(t)
    t = 1 - t
    return 1 - t * t * t
end

local function inside(mx, my, x, y, w, h)
    return mx and mx >= x and mx < x + w and my >= y and my < y + h
end

--[[ Une notification, repliée (ex = 0) ou ouverte (ex = 1) : une seule forme qui s'étend, coins de la pilule (rayon
     = moitié de sa hauteur). L'icône et la première ligne restent à leur place ; la ligne coupée s'efface pendant que
     le texte complet, les boutons et la croix apparaissent. Renvoie les zones cliquables { x, y, w, h, action | "close" }. ]]--
local function drawNotif(it, x, y, w, h, ex, mx, my)
    local S, C = UI.S, UI.Colors
    local zones = {}
    local r = it.pillH / 2
    -- Ombre douce, seulement ouverte.
    if ex > 0 then
        for i = 1, 4 do
            local g = S(i * 3)
            UI.RoundRect(x - g, y - g + S(5), w + g * 2, h + g * 2, r + g, UI.Alpha(color_black, (14 - i * 3) * ex))
        end
    end
    UI.RoundRect(x, y, w, h, r, C.Surface3)

    local col = kindColor(it.kind)
    local cy = y + r
    local iconA = 255
    if it.kind == 5 then iconA = iconA * (0.55 + 0.45 * math.abs(math.sin(RealTime() * 3))) end
    UI.DrawIcon(KIND_ICON[it.kind], x + S(12) + S(8), cy, 16, UI.Alpha(col, iconA), "fill")
    local tx = x + S(12) + S(16) + S(8)

    -- Repliée : la ligne coupée ; elle s'efface dans la première moitié de l'ouverture.
    local pa = math.Clamp(1 - ex * 2, 0, 1)
    if pa > 0 then UI.TextMid(it.pillText, it.font, tx, cy, UI.Alpha(C.Text, 255 * pa)) end
    if ex < 0.5 then return zones end
    local ca = 255 * (ex - 0.5) * 2

    -- Ouverte : le texte complet, la première ligne exactement où était celle de la pilule.
    for l, line in ipairs(it.lines) do
        UI.TextMid(line, it.font, tx, cy + (l - 1) * it.lineH, UI.Alpha(C.Text, ca))
    end

    -- Croix ronde, logée dans l'arrondi du haut.
    local cs = S(22)
    local cx, cyy = x + w - S(7) - cs, y + S(7)
    local hotX = inside(mx, my, cx, cyy, cs, cs)
    if hotX then UI.Dot(cx + cs / 2, cyy + cs / 2, cs, UI.Alpha(C.Line2, ca)) end
    UI.DrawIcon("x", cx + cs / 2, cyy + cs / 2, 13, UI.Alpha(hotX and C.Text or C.Text3, ca), "bold")
    zones[#zones + 1] = { cx, cyy, cs, cs, "close" }

    -- Boutons d'action, en pilules sous le texte.
    local bx = tx
    local by = cy + (math.max(#it.lines, 1) - 1) * it.lineH + it.lineH / 2 + S(10)
    local labelFont = UI.Font(12, 700)
    for i, act in ipairs(it.actions) do
        local bw, bh = it.btnW[i], S(28)
        local hot = inside(mx, my, bx, by, bw, bh)
        local fill = act.primary and UI.Mix(C.Surface3, col, hot and 0.35 or 0.25) or (hot and C.Line2 or C.Surface2)
        UI.Pill(bx, by, bw, bh, UI.Alpha(fill, ca))
        UI.TextMid(act.label, labelFont, bx + bw / 2, by + bh / 2, UI.Alpha(C.Text, ca), TEXT_ALIGN_CENTER)
        zones[#zones + 1] = { bx, by, bw, bh, act }
        bx = bx + bw + S(6)
    end
    return zones
end

hook.Add("DrawOverlay", "Limule.Notify", function()
    if #items == 0 then return end

    local S = UI.S
    -- RealFrameTime : suit l'horloge réelle, pas l'échelle de temps du jeu (host_timescale, pause solo).
    local now, dt = RealTime(), RealFrameTime()
    local right = ScrW() - S(16)
    local top = S(16)

    -- Souris : seulement quand le curseur est visible (menu, carte, menu contextuel...).
    local mx, my
    if vgui.CursorVisible() then mx, my = gui.MousePos() end
    local down = input.IsMouseDown(MOUSE_LEFT)
    local pressed = down and not lastDown
    lastDown = down

    -- Pile dépliée tant que la souris est dans sa zone.
    local open = stackOpen > 0 and #items > SHOWN

    --[[ Départs finis, temps écoulés. Une notification survolée n'est jamais retirée ; tant que la souris est sur la
         pile, aucune n'expire (sinon la pile se tasse et celle qu'on lisait glisse sous la souris). ]]--
    local paused = stackOpen > 0
    local i = 1
    while i <= #items do
        local it = items[i]
        if it.hovered or paused then it.born = it.born + dt end
        if it.clearAfterHover and not it.hovered and not paused then it.leaving, it.clearAfterHover = now, nil end
        if not it.leaving and not it.hovered and it.dur > 0 and now - it.born >= it.dur then it.leaving = now end
        if it.leaving and now - it.leaving >= LEAVE then table.remove(items, i) else i = i + 1 end
    end

    local target, shown, hidden = top, 0, 0
    local zones, stackBottom, stackLeft = {}, top, right
    for _, it in ipairs(items) do
        local visibleNow = open or shown < SHOWN or it.leaving
        it.shown = visibleNow and true or false
        if not visibleNow then
            hidden = hidden + 1
            it.hovered = false
        else
            if not it.leaving then shown = shown + 1 end
            -- Arrivée comptée depuis la première image où elle est visible (aussi en sortant du « +N »).
            if it.enterAt == nil then it.enterAt = now end
            local a = easeOut(math.min((now - it.enterAt) / ENTER, 1))
            if it.leaving then a = math.min(a, 1 - (now - it.leaving) / LEAVE) end

            local w = Lerp(it.ex, it.pillW, it.cardW)
            local h = Lerp(it.ex, it.pillH, it.cardH)
            it.y = it.y and Lerp(math.min(dt * 14, 1), it.y, target) or target
            local x = right - w + math.Round((1 - a) * S(24))
            local y = math.Round(it.y)

            it.hovered = not it.leaving and inside(mx, my, x, y, w, h)
            it.ex = math.Approach(it.ex, it.hovered and 1 or 0, dt * 8)

            surface.SetAlphaMultiplier(a)
            for _, z in ipairs(drawNotif(it, x, y, w, h, it.ex, mx, my)) do zones[#zones + 1] = { z, it } end
            surface.SetAlphaMultiplier(1)

            target = target + h + S(8)
            stackBottom = math.max(stackBottom, y + h)
            stackLeft = math.min(stackLeft, x)
        end
    end

    -- Pilule « +N » sous la pile repliée.
    if hidden > 0 then
        local font = UI.Font(12, 700)
        local label = "+" .. hidden
        local w, h = UI.TextW(label, font) + S(24), S(26)
        local x, y = right - w, target
        UI.Pill(x, y, w, h, UI.Colors.Surface3)
        UI.TextMid(label, font, x + w / 2, y + h / 2, UI.Colors.Text2, TEXT_ALIGN_CENTER)
        stackBottom = y + h
        stackLeft = math.min(stackLeft, x)
    end

    -- La pile reste dépliée un court instant après que la souris en sort (pas de clignotement entre deux pilules).
    if inside(mx, my, stackLeft - S(8), top - S(8), right - stackLeft + S(16), stackBottom - top + S(16)) then
        stackOpen = 0.35
    else
        stackOpen = math.max(stackOpen - dt, 0)
    end

    if pressed then
        for _, z in ipairs(zones) do
            local r, it = z[1], z[2]
            if inside(mx, my, r[1], r[2], r[3], r[4]) and not it.leaving then
                if r[5] == "close" then
                    UI.Sound("close")
                else
                    UI.Sound("click")
                    Limule.Try("notification action", r[5].run)
                end
                it.leaving = now
                break
            end
        end
    end
end)

hook.Add("Limule.UI.ScaleChanged", "Limule.Notify", function()
    for _, it in ipairs(items) do layout(it) end
end)

-- Option : notification.AddLegacy (notifications GMod) passe par Limule. Désactivé par défaut.
Limule.Prefs.Migrate("notify.legacy", "limule_notify_legacy", "bool")
local LEGACY_KIND = { [0] = 1, [1] = 4, [2] = 1, [3] = 1, [4] = 2 }
local originalAddLegacy

local function applyLegacy()
    if not notification then return end
    originalAddLegacy = originalAddLegacy or notification.AddLegacy
    if Limule.Prefs.Get("notify.legacy", false) == true then
        notification.AddLegacy = function(text, kind, length)
            Notify.Show(text, LEGACY_KIND[kind] or 1, length)
        end
    else
        notification.AddLegacy = originalAddLegacy
    end
end

Limule.Prefs.OnChange("notify.legacy", "Limule.Notify", applyLegacy)
Limule.OnGameReady(applyLegacy)

