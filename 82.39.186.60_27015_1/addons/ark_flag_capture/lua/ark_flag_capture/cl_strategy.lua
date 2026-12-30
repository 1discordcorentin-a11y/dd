-- oink.industries
-- lua source: addons/ark_flag_capture/lua/ark_flag_capture/cl_strategy.lua
local M = ARK_STRATEGY
local state = {flags = {}, byID = {}, received = -100, faction = 0}
local frame, objective, selected
local tracked = {}
-- Ouverte à la cloche de guerre, la carte propose les opérations
-- (ARK_FLAGOPS.Table, cl_flag_operations.lua). Les drapeaux hors du pays
-- neutre n'ont pas de place sur l'atlas : ils s'ajoutent à la liste.
local horsCarte = {}
local function ops()
    local O = ARK_FLAGOPS
    return M.ModeCloche and O and O.TableFraiche and O.TableFraiche() and O.Table or nil
end
local function donnee(id) return state.byID[id] or horsCarte[id] end
local opsMemo = {}
--- Ce que la cloche permet sur le drapeau choisi, recalculé seulement quand
--- la sélection ou l'état reçu change (rien par image).
local function opsEtat()
    local t = ops()
    if not t then return nil end
    if opsMemo.t ~= t or opsMemo.id ~= selected then
        local O = ARK_FLAGOPS
        local fl = t.byId[selected]
        opsMemo.t, opsMemo.id, opsMemo.fl = t, selected, fl
        opsMemo.action, opsMemo.permis, opsMemo.ligne = O.ActionPour(fl, t.village, t.escOk, t.escMsg)
        opsMemo.libelle = opsMemo.action == O.ACTION.CONTESTER and "Contester l'opération" or "Lancer l'opération"
        opsMemo.date = (fl and (fl.capturedAt or 0) > 0) and os.date("Pris le %d/%m à %H:%M", fl.capturedAt) or ""
        if opsMemo.ligne == "" then opsMemo.ligne = "Aucune opération possible ici." end
    end
    return opsMemo
end
local C = {
    bg = Color(12, 18, 23, 215), glass = Color(17, 25, 30, 148), line = Color(232, 238, 246, 25),
    text = Color(232, 238, 246), muted = Color(168, 182, 194), gold = Color(232, 168, 72),
    conflict = Color(246, 145, 96), hover = Color(232, 238, 246, 14), active = Color(232, 168, 72, 24),
    [0] = Color(187, 196, 192), [1] = Color(231, 121, 105), [2] = Color(106, 193, 224), [3] = Color(230, 195, 113)
}
local labels = {[0] = "Neutre", [1] = "Konoha", [2] = "Kiri", [3] = "Suna"}
local fontNames = {Title = "Display", Head = "H1", Body = "Body", Small = "Small", Tiny = "Tiny", Num = "Num"}
local function S(v) return math.max(1, math.floor(v * math.Clamp(ScrH() / 1080, 0.65, 1.5))) end
-- Familles de la charte ARK_UI. Tailles adaptées à la carte : les métriques de
-- Poppins laissent beaucoup d'espace au-dessus des glyphes à petite taille.
local fontHeight
local function buildFonts()
    if fontHeight == ScrH() then return end
    fontHeight = ScrH()
    for name, def in pairs({Title = {"Chinese Rocks Rg", 46}, Head = {"Chinese Rocks Rg", 36},
        Body = {"Poppins", 34}, Small = {"Poppins", 30}, Tiny = {"Poppins", 25}, Num = {"Chakra Petch", 38}}) do
        local shared = ARK_UI and ARK_UI.Fonts and ARK_UI.Fonts[fontNames[name]]
        surface.CreateFont("ArkStrategy." .. name, {font = shared and shared[1] or def[1], size = S(def[2]), weight = 500, extended = true, antialias = true})
    end
end
buildFonts()
hook.Add("OnScreenSizeChanged", "ARK_Strategy_Fonts", buildFonts)
local function font(name) return "ArkStrategy." .. name end
local function text(s, name, x, y, col, align)
    draw.SimpleText(s, font(name), x, y, col or C.text, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
local function rect(x, y, w, h, col) surface.SetDrawColor(col); surface.DrawRect(x, y, w, h) end
local function box(r, x, y, w, h, col)
    if ARK_UI and ARK_UI.Draw then ARK_UI.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end
end
local function glass(w, h)
    local r = S(18)
    if ARK_UI and ARK_UI.Blur then ARK_UI.Blur(0, 0, w, h, nil, r, r, r, r) end
    box(r, 0, 0, w, h, C.glass)
    if ARK_UI and ARK_UI.Out then ARK_UI.Out(r, 0, 0, w, h, C.line, 1) end
end
-- Retire le dernier caractere UTF-8 (04/11/2026). L'utf8.offset(s, -1) de GMod part du DERNIER OCTET et
-- plante si le texte finit par une lettre accentuee (« initial position is a continuation byte »).
local function sansDernier(s)
    local n = #s
    while n > 1 do
        local b = string.byte(s, n)
        if b < 0x80 or b >= 0xC0 then break end
        n = n - 1
    end
    return string.sub(s, 1, n - 1)
end
local function short(s, width, name)
    s = utf8.force(s)
    surface.SetFont(font(name or "Body"))
    if surface.GetTextSize(s) <= width then return s end
    while #s > 0 and surface.GetTextSize(s .. "…") > width do
        s = sansDernier(s)
    end
    return s .. "…"
end
local function status(f)
    if f.phase == 1 then return "Préparation", C[f.attacker] end
    if f.contested then return "Contesté", C.conflict end
    if f.cooldown > CurTime() then return "En délai", C.muted end
    if f.protection > CurTime() then return "Protégé", C[f.owner] end
    if f.capturing > 0 then return "Capture · " .. labels[f.capturing], C[f.capturing] end
    return f.owner == 0 and "À conquérir" or "Sous contrôle", C[f.owner]
end
local function watch(open) net.Start("ark_strategy_watch"); net.WriteBool(open); net.SendToServer() end
local function hasTracking() return next(tracked) ~= nil end
local function subscription()
    local needed = IsValid(frame) or hasTracking()
    watch(needed)
    if needed then
        timer.Create("ARK_Strategy_KeepAlive", 10, 0, function()
            if IsValid(frame) or hasTracking() then watch(true)
            else timer.Remove("ARK_Strategy_KeepAlive"); watch(false) end
        end)
    else timer.Remove("ARK_Strategy_KeepAlive") end
end
local function fresh() return RealTime() - state.received < 5 end
local diamond = {{}, {}, {}, {}}
local function marker(x, y, color, radius)
    draw.NoTexture()
    for pass = 1, 2 do
        local r = radius + (pass == 1 and 3 or 0)
        diamond[1].x, diamond[1].y = x, y - r
        diamond[2].x, diamond[2].y = x + r, y
        diamond[3].x, diamond[3].y = x, y + r
        diamond[4].x, diamond[4].y = x - r, y
        surface.SetDrawColor(pass == 1 and C.bg or color); surface.DrawPoly(diamond)
    end
    rect(x - 3, y - 5, 1, 11, C.bg); rect(x - 2, y - 5, 7, 5, C.bg)
end

-- Deux images fixes, sans seconde caméra 3D. La forêt suit le même déplacement
-- que le pays ; seul le bord de l'atlas s'estompe, sans changer ses coordonnées.
local atlas, backdrop, atlasMesh, atlasBlend
local atlasMatrix = Matrix()
local function prepareLandscape()
    atlas = Material(M.Material, "smooth")
    backdrop = Material(M.BackgroundMaterial, "smooth noclamp")
    if atlasMesh or atlas:IsError() then return end
    atlasBlend = CreateMaterial("ark_strategy_atlas_forest_v1", "UnlitGeneric", {
        ["$basetexture"] = atlas:GetTexture("$basetexture"):GetName(),
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1,
        ["$ignorez"] = 1, ["$nocull"] = 1
    })
    atlasMesh = Mesh()
    local uv, alpha = {0, 0.024, 0.976, 1}, {0, 255, 255, 0}
    local function vertex(x, y)
        mesh.Position(Vector(uv[x], uv[y], 0)); mesh.TexCoord(0, uv[x], uv[y])
        mesh.Color(255, 255, 255, math.min(alpha[x], alpha[y])); mesh.AdvanceVertex()
    end
    mesh.Begin(atlasMesh, MATERIAL_QUADS, 9)
    for y = 1, 3 do for x = 1, 3 do
        vertex(x, y); vertex(x + 1, y); vertex(x + 1, y + 1); vertex(x, y + 1)
    end end
    mesh.End()
end
local function paintForest(view, w, h)
    if not backdrop or backdrop:IsError() then return end
    local size = view.scale * 0.7
    surface.SetMaterial(backdrop); surface.SetDrawColor(255, 255, 255)
    surface.DrawTexturedRectUV(0, 0, w, h, -view.x / size, -view.y / size,
        (w - view.x) / size, (h - view.y) / size)
end

net.Receive("ark_strategy_state", function()
    local nextState = {faction = net.ReadUInt(2), canSignal = net.ReadBool(), flags = {}, byID = {}, received = RealTime()}
    local count = net.ReadUInt(16)
    for _ = 1, count do
        local f = {id = net.ReadUInt(16), name = net.ReadString(), pos = net.ReadVector(),
            owner = net.ReadUInt(2), capturing = net.ReadUInt(2), progress = net.ReadUInt(7),
            contested = net.ReadBool(), protection = net.ReadFloat()}
        f.phase, f.phaseUntil, f.attacker = net.ReadUInt(2), net.ReadFloat(), net.ReadUInt(2)
        local remaining = net.ReadUInt(16)
        f.cooldown = remaining > 0 and CurTime() + remaining or 0
        nextState.flags[#nextState.flags + 1] = f
        nextState.byID[f.id] = f
    end
    if net.ReadBool() then
        nextState.signal = {id = net.ReadUInt(16), action = net.ReadUInt(2), author = net.ReadString(), expires = net.ReadFloat()}
    end
    for id in pairs(tracked) do
        local before, after = state.byID[id], nextState.byID[id]
        local change = M.TrackingChange(before, after)
        if not after then tracked[id] = nil
        elseif change then
            local message
            if change == "owner" then
                message = after.owner == 0 and "devient neutre" or ("passe sous le contrôle de " .. labels[after.owner])
            else
                message = after.phase == 1 and "entre en préparation d'opération"
                    or (after.phase == 2 and "entre en phase de capture" or "a terminé son opération")
            end
            if not _G.ARK_ECRAN_VIDE then   -- écran vide (F6)
                notification.AddLegacy(after.name .. " : " .. message .. ".", NOTIFY_GENERIC, 7)
            end
        end
    end
    state = nextState
    if selected and not state.byID[selected] and not horsCarte[selected] then selected = nil end
    if objective then objective = state.byID[objective.id] end
    if IsValid(frame) then frame:RefreshFlags() end
end)

local function button(parent, label, x, y, w, action, accent)
    local b = vgui.Create("DButton", parent)
    b:SetText(""); b:SetPos(x, y); b:SetSize(w, S(42)); b:SetCursor("hand")
    b.HoverAmount = 0
    b.Paint = function(self, pw, ph)
        self.HoverAmount = Lerp(math.min(FrameTime() * 12, 1), self.HoverAmount, self:IsHovered() and self:IsEnabled() and 1 or 0)
        if accent then box(S(10), 0, 0, pw, ph, C.active) end
        if self.HoverAmount > 0.01 then
            surface.SetAlphaMultiplier(self.HoverAmount); box(S(10), 0, 0, pw, ph, C.hover); surface.SetAlphaMultiplier(1)
        end
        local caption = isfunction(label) and label() or label
        text(caption, "Small", pw / 2, S(10), self:IsEnabled() and (accent and C.gold or C.text) or C.muted, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav"); action() end
    return b
end

-- ── Mode d'emploi des opérations ────────────────────────────────────────────
-- « Capturer un drapeau » en cinq étapes, chiffres tirés des réglages. Ouvert
-- par le bouton « ? », et tout seul la première fois que la carte s'ouvre au
-- village (témoin local, simple confort).
local function minutes(s)
    s = math.floor(tonumber(s) or 0)
    if s < 60 then return s .. " s" end
    local m, r = math.floor(s / 60), s % 60
    return r == 0 and (m .. " min") or (m .. " min " .. r .. " s")
end

local function wrap(s, name, width)
    surface.SetFont(font(name))
    local lines, cur = {}, ""
    for word in string.gmatch(s, "%S+") do
        local try = cur == "" and word or (cur .. " " .. word)
        if cur ~= "" and surface.GetTextSize(try) > width then
            lines[#lines + 1] = cur
            cur = word
        else
            cur = try
        end
    end
    if cur ~= "" then lines[#lines + 1] = cur end
    return lines
end

local function etapesAide()
    local F = ARK_FLAGOPS
    local R = F and F.R or function() return 0 end
    return {
        {"ESCOUADE", ("Formez une escouade de %d à %d ninjas du village, avec %d kakunin et %d chûnin au plus.")
            :format(R("flagop_min"), R("flagop_max"), R("flagop_max_kakunin"), R("flagop_max_chunin"))},
        {"LANCER", "Le chef ouvre cette carte au village, clique un drapeau, puis « Lancer l'opération ». Toute l'escouade est inscrite d'un coup et reçoit le repère du drapeau."},
        {"PRÉPARATION  ·  " .. minutes(R("flagop_prep")), "Rejoignez le drapeau. Le village adverse est prévenu et peut contester depuis sa propre carte. Vous pouvez aussi négocier : en cas d'accord, le chef renonce avec E sur le drapeau."},
        {"CAPTURE  ·  " .. minutes(R("flagop_duree")) .. " au plus", ("Seuls dans la zone, la jauge monte (%s de présence pour 100 %%). Défenseurs seuls : elle redescend. Les deux camps : elle se fige.")
            :format(minutes(R("flagop_capture")))},
        {"ISSUE", "À 100 %, le drapeau est à vous et un coffre de guerre apparaît : livrez-le au trésorier. Temps écoulé ou escouade entière hors combat : la défense garde le drapeau."},
    }
end

local function Aide(f)
    if not IsValid(f) then return end
    if IsValid(f.Aide) then f.Aide:Remove() return end
    local fw, fh = f:GetSize()
    local w = math.min(S(1000), fw - S(40))
    local pad = S(30)
    local tw = w - pad * 2 - S(46)
    local blocs, h = {}, pad + S(56) + S(10)
    for i, e in ipairs(etapesAide()) do
        local lignes = wrap(e[2], "Tiny", tw)
        blocs[i] = {num = tostring(i), titre = e[1], lignes = lignes, y = h}
        h = h + S(34) + #lignes * S(28) + S(12)
    end
    local libre = ARK_FLAG_CONFIG and ARK_FLAG_CONFIG.CaptureLibre
    local pied = wrap("Pendant une opération, personne d'autre ne peut intervenir."
        .. (libre and " Sans opération, un drapeau se prend aussi en restant dessus, mais sans cette protection." or ""), "Tiny", w - pad * 2)
    local piedY = h
    h = h + #pied * S(28) + S(14) + S(42) + pad
    local p = vgui.Create("DPanel", f)
    f.Aide = p
    p:SetSize(w, h); p:SetPos(math.floor((fw - w) / 2), math.floor((fh - h) / 2))
    p.Paint = function(_, pw, ph)
        glass(pw, ph)
        text("CAPTURER UN DRAPEAU", "Title", pad, pad)
        for _, b in ipairs(blocs) do
            box(S(15), pad, b.y + S(1), S(30), S(30), C.active)
            text(b.num, "Small", pad + S(15), b.y - S(1), C.gold, TEXT_ALIGN_CENTER)
            text(b.titre, "Small", pad + S(46), b.y - S(1), C.gold)
            for j, l in ipairs(b.lignes) do text(l, "Tiny", pad + S(46), b.y + S(34) + (j - 1) * S(28), C.text) end
        end
        for j, l in ipairs(pied) do text(l, "Tiny", pad, piedY + (j - 1) * S(28), C.muted) end
    end
    button(p, "COMPRIS", w - pad - S(180), h - pad - S(42), S(180), function() p:Remove() end, true)
end
M.Aide = Aide

function M.Open()
    if IsValid(frame) then frame:Remove(); return end
    if not M.Maps[game.GetMap()] then notification.AddLegacy("La carte des territoires n'existe pas sur cette map.", NOTIFY_HINT, 5); return end
    -- un verrou n'a de sens que si le menu verrouillé est encore ouvert
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end
    local fw, fh = math.floor(ScrW() * 0.84), math.floor(ScrH() * 0.82)
    local fx, fy = math.floor((ScrW() - fw) / 2), math.floor((ScrH() - fh) / 2)
    local f = vgui.Create("EditablePanel")
    frame = f; M.Frame = f
    selected = nil
    f:SetSize(fw, fh); f:SetPos(fx, fy); f:MakePopup(); f:SetKeyboardInputEnabled(false)
    f.Close = function(self) self:Remove() end
    if ARK_UI and ARK_UI.PrendreEchap then ARK_UI.PrendreEchap(f, f.Close) end
    f.OnRemove = function()
        if frame == f then frame = nil end
        M.ModeCloche = false
        timer.Remove("ARK_FlagOps_Rafraichir")
        subscription()
        if M.Frame == f then M.Frame = nil end
    end
    f.NoOpenFade, f.NoCloseFade = true, true
    if ARK_MENU and ARK_MENU.Set and not ARK_MENU:Set(f) then f:Remove(); return end
    f:SetAlpha(0); f:AlphaTo(255, 0.2, 0)
    f:SetPos(fx, fy + S(30)); f:MoveTo(fx, fy, 0.22, 0, 0.5)
    f.Think = function(self)
        if not gui.IsGameUIVisible() then self.EscapeArmed = true
        elseif self.EscapeArmed then gui.HideGameUI(); self:Remove() end
    end
    f.Paint = function() end
    f.PaintOver = function(_, w, h)
        surface.SetDrawColor(232, 238, 246, 80); surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    prepareLandscape()
    local map = vgui.Create("DPanel", f)
    map:SetSize(fw, fh); map:SetCursor("sizeall"); f.MapPanel = map
    local mw, mh = fw, fh
    local fit = math.min(mw, mh) - S(54)
    local view = {fit = fit, scale = fit, x = (mw - fit) / 2, y = (mh - fit) / 2, padding = 0.5}
    M.ClampView(view, mw, mh); map.View = view
    local function screen(pos)
        local u, v = M.ToUV(pos); return view.x + u * view.scale, view.y + v * view.scale
    end
    local ownerFilter
    local function hit(mx, my)
        local nearest, distance = nil, S(28) ^ 2
        for _, flag in ipairs(state.flags) do
            local x, y = screen(flag.pos); local d = (mx - x) ^ 2 + (my - y) ^ 2
            if M.MatchesOwner(flag, ownerFilter) and d < distance then nearest, distance = flag, d end
        end
        return nearest
    end
    local targetView
    map.Focus = function(_, pos)
        local u, v = M.ToUV(pos); local scale = view.fit * 1.65
        -- Garde le territoire dans l'espace dégagé entre les panneaux, sans
        -- repousser la carte hors écran pour centrer une île à l'extrême bord.
        local x = math.Clamp(mw / 2 - u * scale, mw - S(386) - scale, S(322))
        local y = math.Clamp(mh / 2 - v * scale, math.min(mh - scale, 0), 0)
        targetView = {fit = view.fit, scale = scale, x = x, y = y, padding = view.padding}
        M.ClampView(targetView, mw, mh)
    end
    local detail
    local function choose(id, focus)
        selected = id
        if IsValid(detail) then
            detail:SetVisible(id ~= nil)
            if id then detail:SetAlpha(0); detail:AlphaTo(255, 0.16, 0) end
        end
        if focus and state.byID[id] then map:Focus(state.byID[id].pos) end
    end
    map.Paint = function(self, w, h)
        local sx, sy = self:LocalToScreen(0, 0)
        render.SetScissorRect(sx, sy, sx + w, sy + h, true)
        rect(0, 0, w, h, C.bg)
        paintForest(view, w, h)
        if not atlas:IsError() then
            atlasMatrix:SetTranslation(Vector(sx + view.x, sy + view.y, 0))
            atlasMatrix:SetScale(Vector(view.scale, view.scale, 1))
            render.SetMaterial(atlasBlend)
            cam.PushModelMatrix(atlasMatrix); atlasMesh:Draw(); cam.PopModelMatrix()
        else text("Le fond de carte doit être téléchargé depuis le serveur.", "Body", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER) end
        -- Le terrain reste net : aucun quadrillage plein écran ni voile sur l'atlas.
        local lp = LocalPlayer()
        local here = IsValid(lp) and M.InCountry(lp:GetPos())
        if objective and here then
            local x, y = screen(lp:GetPos()); local tx, ty = screen(objective.pos)
            surface.SetDrawColor(C.gold); surface.DrawLine(x, y, tx, ty)
        end
        local hovered = self:IsHovered() and hit(self:CursorPos()) or nil
        for _, flag in ipairs(state.flags) do
            local x, y = screen(flag.pos)
            if M.MatchesOwner(flag, ownerFilter) and x > -40 and x < w + 40 and y > -40 and y < h + 40 then
                local active = flag.id == selected
                if active then surface.DrawCircle(x, y, S(28), C.gold) end
                if flag.contested or flag.capturing > 0 or flag.phase == 1 then
                    surface.DrawCircle(x, y, S(30) + math.sin(RealTime() * 3) * S(3), flag.phase == 1 and C.gold or C.conflict)
                end
                marker(x, y, C[flag.owner], active and S(17) or S(13))
                if tracked[flag.id] then surface.DrawCircle(x, y, S(23), C.gold) end
                local name = short(flag.name, S(210), "Small")
                surface.SetFont(font("Small")); local tw, th = surface.GetTextSize(name)
                local lx, ly = math.Clamp(x, tw / 2 + 8, w - tw / 2 - 8), math.min(y + S(27), h - th - 6)
                box(S(7), lx - tw / 2 - S(10), ly - S(3), tw + S(20), th + S(6), C.bg)
                text(name, "Small", lx, ly, (active or hovered == flag) and C.gold or C.text, TEXT_ALIGN_CENTER)
            end
        end
        local sig = state.signal
        if sig and sig.expires > CurTime() and state.byID[sig.id] then
            local x, y = screen(state.byID[sig.id].pos)
            surface.DrawCircle(x, y, S(38) + math.sin(RealTime() * 3) * S(3), C.gold)
            text(M.Actions[sig.action], "Small", x, y - S(57), C.gold, TEXT_ALIGN_CENTER)
        end
        if here then
            local x, y = screen(lp:GetPos())
            surface.DrawCircle(x, y, S(10), C.text); box(S(4), x - S(4), y - S(4), S(8), S(8), C.text)
        end
        render.SetScissorRect(0, 0, 0, 0, false)
    end
    map.OnMouseWheeled = function(self, delta)
        targetView = nil
        local x, y = self:CursorPos(); M.ZoomAt(view, 1.16 ^ delta, x, y); M.ClampView(view, mw, mh)
        return true
    end
    map.OnMousePressed = function(self, key)
        if key ~= MOUSE_LEFT then return end
        targetView = nil
        local x, y = self:CursorPos(); self.Drag = {x = x, y = y, vx = view.x, vy = view.y}; self:MouseCapture(true)
    end
    map.Think = function(self)
        if targetView then
            local t = math.min(FrameTime() * 12, 1)
            for _, k in ipairs({"x", "y", "scale"}) do view[k] = Lerp(t, view[k], targetView[k]) end
            if math.abs(view.scale - targetView.scale) < 0.1 and math.abs(view.x - targetView.x) + math.abs(view.y - targetView.y) < 0.1 then targetView = nil end
        end
        local d = self.Drag; if not d then return end
        local x, y = self:CursorPos()
        if math.abs(x - d.x) + math.abs(y - d.y) > 5 then d.moved = true end
        if d.moved then view.x, view.y = d.vx + x - d.x, d.vy + y - d.y; M.ClampView(view, mw, mh) end
        if not input.IsMouseDown(MOUSE_LEFT) then self:OnMouseReleased(MOUSE_LEFT) end
    end
    map.OnMouseReleased = function(self, key)
        if key ~= MOUSE_LEFT then return end
        if self.Drag and not self.Drag.moved then local target = hit(self:CursorPos()); choose(target and target.id or nil, false) end
        self.Drag = nil; self:MouseCapture(false)
    end

    local pad, railW, cardW = S(30), S(292), S(356)
    local brand = vgui.Create("DPanel", f)
    brand:SetPos(pad, pad); brand:SetSize(railW, S(120)); brand:SetMouseInputEnabled(false)
    brand.Paint = function(_, w, h)
        text("ARKAÏA  /  TERRITOIRES", "Tiny", 0, 0, C.muted)
        text("PAYS NEUTRE", "Title", 0, S(25))
        text(fresh() and "En direct" or "Synchronisation…", "Tiny", S(14), S(78), C.muted)
        box(S(3), 0, S(83), S(5), S(5), fresh() and C[2] or C.conflict)
        if ownerFilter ~= nil then text("Afficher : " .. labels[ownerFilter], "Tiny", 0, S(103), C.gold)
        elseif hasTracking() then text("Territoires suivis : " .. table.Count(tracked) .. " / 3", "Tiny", 0, S(103), C.gold)
        elseif f.Maitre then text("Pays neutre tenu par " .. labels[f.Maitre] .. " · douane possible", "Tiny", 0, S(103), C[f.Maitre]) end
    end
    local rail = vgui.Create("DPanel", f)
    rail:SetPos(pad, S(154)); rail:SetSize(railW, math.min(S(566), fh - S(282)))
    rail.Paint = function(_, w, h) glass(w, h) end
    local expanded, fullRailH = false, rail:GetTall()
    local list = vgui.Create("DScrollPanel", rail)
    list:SetPos(S(10), S(55)); list:SetSize(railW - S(20), fullRailH - S(68))
    list:SetVisible(false); rail:SetTall(S(55))
    local bar = list:GetVBar(); bar:SetWide(S(3)); bar.Paint = function() end
    bar.btnUp.Paint = function() end; bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h) box(S(2), 0, 0, w, h, C.line) end
    local visibleCount = 0
    f.ListToggle = button(rail, function()
        local count = ownerFilter ~= nil and (visibleCount .. "/" .. #state.flags) or #state.flags
        return "Territoires  ·  " .. count .. (expanded and "     −" or "     +")
    end, S(12), S(6), railW - S(24), function()
        expanded = not expanded; list:SetVisible(expanded)
        rail:SetTall(expanded and math.min(fullRailH, S(68 + math.max(1, visibleCount) * 60)) or S(55))
    end)
    f.Rows = {}
    f.RefreshFlags = function(self)
        local present = {}
        visibleCount = 0
        for _, flag in ipairs(state.flags) do
            local id = flag.id; present[id] = true
            if not IsValid(self.Rows[id]) then
                local row = vgui.Create("DButton", list)
                row:SetText(""); row:SetTall(S(57)); row:Dock(TOP); row:DockMargin(0, 0, S(5), S(3)); row:SetCursor("hand")
                row.HoverAmount = 0; self.Rows[id] = row
                row.Paint = function(b, w, h)
                    local data = donnee(id); if not data then return end
                    b.HoverAmount = Lerp(math.min(FrameTime() * 12, 1), b.HoverAmount, b:IsHovered() and 1 or 0)
                    if selected == id then box(S(10), 0, 0, w, h, C.active)
                    elseif b.HoverAmount > 0.01 then surface.SetAlphaMultiplier(b.HoverAmount); box(S(10), 0, 0, w, h, C.hover); surface.SetAlphaMultiplier(1) end
                    box(S(3), S(12), S(19), S(6), S(6), C[data.owner])
                    text(short(data.name, w - S(44), "Small"), "Small", S(30), S(5))
                    local s, col = status(data); text(s, "Tiny", S(30), S(30), col)
                    if data.capturing > 0 then rect(S(30), h - S(2), (w - S(44)) * data.progress / 100, S(2), col) end
                end
                row.DoClick = function() surface.PlaySound("ui/buttonclick.wav"); choose(id, true) end
            end
            local visible = M.MatchesOwner(flag, ownerFilter)
            local row = self.Rows[id]
            row:SetVisible(visible); row:SetTall(visible and S(57) or 0)
            row:DockMargin(0, 0, S(5), visible and S(3) or 0); row:SetZPos(id)
            if visible then visibleCount = visibleCount + 1 end
        end
        -- vus de la cloche, les drapeaux hors du pays neutre suivent en fin de liste
        horsCarte = {}
        local t = ops()
        for _, fl in ipairs(t and t.flags or {}) do
            if not state.byID[fl.id] then
                local STATUT = ARK_FLAGOPS.STATUT
                local d = {id = fl.id, name = fl.nom, owner = M.FactionIDs[fl.owner] or 0, capturing = 0, progress = 0,
                    contested = false, protection = 0, cooldown = 0, phase = fl.op and fl.op.phase or 0,
                    phaseUntil = fl.op and fl.fin or 0, attacker = fl.op and (M.FactionIDs[fl.op.att] or 0) or 0,
                    horsCarte = true, secteur = fl.secteur and (fl.secteur:gsub("^%l", string.upper)) or ""}
                if fl.statut == STATUT.PROTEGE then d.protection = fl.fin elseif fl.statut == STATUT.DELAI then d.cooldown = fl.fin end
                horsCarte[fl.id] = d
                present[fl.id] = true
                local id = fl.id
                if not IsValid(self.Rows[id]) then
                    local row = vgui.Create("DButton", list)
                    row:SetText(""); row:SetTall(S(57)); row:Dock(TOP); row:DockMargin(0, 0, S(5), S(3)); row:SetCursor("hand")
                    row.HoverAmount = 0; self.Rows[id] = row
                end
                local row = self.Rows[id]
                row.Paint = function(b, w, h)
                    local data = donnee(id); if not data then return end
                    b.HoverAmount = Lerp(math.min(FrameTime() * 12, 1), b.HoverAmount, b:IsHovered() and 1 or 0)
                    if selected == id then box(S(10), 0, 0, w, h, C.active)
                    elseif b.HoverAmount > 0.01 then surface.SetAlphaMultiplier(b.HoverAmount); box(S(10), 0, 0, w, h, C.hover); surface.SetAlphaMultiplier(1) end
                    box(S(3), S(12), S(19), S(6), S(6), C[data.owner])
                    text(short(data.name, w - S(44), "Small"), "Small", S(30), S(5))
                    local s, col = status(data)
                    -- donnee() lit d'abord l'etat de la carte : un drapeau qui y revient n'a pas de secteur
                    local secteur = data.secteur or ""
                    text(short("Hors carte" .. (secteur ~= "" and (" · " .. secteur) or "") .. "  ·  " .. s, w - S(44), "Tiny"), "Tiny", S(30), S(30), col)
                end
                row.DoClick = function() surface.PlaySound("ui/buttonclick.wav"); choose(id, false) end
                local visible = M.MatchesOwner(d, ownerFilter)
                row:SetVisible(visible); row:SetTall(visible and S(57) or 0)
                row:DockMargin(0, 0, S(5), visible and S(3) or 0); row:SetZPos(1000 + id)
                if visible then visibleCount = visibleCount + 1 end
            end
        end
        -- un village qui tient tout le pays neutre peut y instaurer une douane (R17.4)
        local maitre
        for _, flag in ipairs(state.flags) do
            if flag.owner == 0 or (maitre and flag.owner ~= maitre) then maitre = false break end
            maitre = flag.owner
        end
        self.Maitre = maitre or nil
        for id, row in pairs(self.Rows) do if not present[id] then row:Remove(); self.Rows[id] = nil end end
        local height = math.min(fullRailH, S(68 + math.max(1, visibleCount) * 60))
        rail:SetTall(expanded and height or S(55)); list:SetTall(height - S(68))
        list:GetCanvas():InvalidateLayout(true); list:InvalidateLayout(true)
        if IsValid(detail) then detail:SetVisible(selected ~= nil and donnee(selected) ~= nil) end
    end

    local counters = vgui.Create("DPanel", f)
    counters:SetSize(S(360), S(65)); counters:SetPos(fw - S(450), pad)
    counters.Paint = function(_, w, h)
        glass(w, h)
    end
    f.FilterButtons = {}
    for index, id in ipairs({1, 2, 3, 0}) do
        local filter = vgui.Create("DButton", counters)
        filter:SetText(""); filter:SetCursor("hand")
        filter:SetPos((index - 1) * S(90), 0); filter:SetSize(S(90), S(65))
        filter:SetTooltip("Afficher les territoires : " .. labels[id] .. ". Cliquer à nouveau pour tout voir.")
        filter.Paint = function(self, w, h)
            if ownerFilter == id then box(S(12), 2, 2, w - 4, h - 4, C.active)
            elseif self:IsHovered() then box(S(12), 2, 2, w - 4, h - 4, C.hover) end
            local count = 0
            for _, flag in ipairs(state.flags) do if flag.owner == id then count = count + 1 end end
            text(tostring(count), "Num", w / 2, S(4), C[id], TEXT_ALIGN_CENTER)
            text(labels[id], "Tiny", w / 2, S(40), C.muted, TEXT_ALIGN_CENTER)
        end
        filter.DoClick = function()
            if ownerFilter == id then ownerFilter = nil else ownerFilter = id end
            choose(nil, false); f:RefreshFlags(); surface.PlaySound("ui/buttonclick.wav")
        end
        f.FilterButtons[id] = filter
    end
    local close = button(f, "×", fw - pad - S(44), pad, S(44), function() f:Remove() end)
    close:SetTooltip("Fermer · Échap")

    detail = vgui.Create("DPanel", f)
    detail:SetSize(cardW, ARK_FLAGOPS and S(566) or S(440)); detail:SetPos(fw - pad - cardW, S(154)); detail:SetVisible(selected ~= nil)
    f.DetailPanel = detail
    detail.Paint = function(_, w, h)
        glass(w, h)
        local data = donnee(selected); if not data then return end
        local s, col = status(data)
        text(labels[data.owner] .. "  /  " .. s, "Tiny", S(22), S(21), col)
        text(short(data.name, w - S(66), "Head"), "Head", S(22), S(49))
        local hint = "Contrôle du territoire"
        if data.phase > 0 and data.phaseUntil > CurTime() then hint = (data.phase == 1 and "Préparation · " or "Fin de l'opération · ") .. string.ToMinutesSeconds(data.phaseUntil - CurTime())
        elseif data.cooldown > CurTime() then hint = "Délai · " .. string.ToMinutesSeconds(data.cooldown - CurTime())
        elseif data.protection > CurTime() then hint = "Protection · " .. string.ToMinutesSeconds(data.protection - CurTime()) end
        text(hint, "Tiny", S(22), S(96), C.muted)
        text(data.progress .. "%", "Small", w - S(22), S(93), col, TEXT_ALIGN_RIGHT)
        rect(S(22), S(124), w - S(44), S(3), C.line)
        rect(S(22), S(124), (w - S(44)) * data.progress / 100, S(3), col)
        text("COORDONNER LE VILLAGE", "Tiny", S(22), S(260), C.muted)
        local sig = state.signal
        if sig and sig.expires > CurTime() and state.byID[sig.id] then
            text(short(M.Actions[sig.action] .. " · " .. state.byID[sig.id].name, w - S(44), "Small"), "Small", S(22), S(341), C.gold)
            text(short(sig.author, w - S(100), "Tiny"), "Tiny", S(22), S(367), C.muted)
            text(string.ToMinutesSeconds(sig.expires - CurTime()), "Tiny", w - S(22), S(367), C.muted, TEXT_ALIGN_RIGHT)
        else text("Un signal partagé pendant 2 minutes.", "Tiny", S(22), S(348), C.muted) end
        if ARK_FLAGOPS then
            rect(S(22), S(420), w - S(44), 1, C.line)
            text("OPÉRATION", "Tiny", S(22), S(432), C.muted)
            local o = opsEtat()
            if o and o.date ~= "" then text(o.date, "Tiny", w - S(22), S(432), C.muted, TEXT_ALIGN_RIGHT) end
            if not o then
                text("Revenez à la carte du village.", "Small", S(22), S(462), C.text)
            else
                text(short(o.ligne, w - S(44), "Small"), "Small", S(22), S(462), o.permis and C.text or C.muted)
            end
        end
    end
    button(detail, "×", cardW - S(42), S(44), S(30), function() choose(nil, false) end)
    local follow = button(detail, function() return objective and objective.id == selected and "Retirer le repère" or "Placer mon repère" end,
        S(22), S(150), cardW - S(44), function()
            local target = state.byID[selected]
            if objective and target and objective.id == target.id then objective = nil else objective = target end
        end, true)
    follow.Think = function(self) self:SetEnabled(state.byID[selected] ~= nil) end
    f.ObjectiveButton = follow; f.SignalButtons = {}
    f.TrackButton = button(detail, function()
        return tracked[selected] and "Arrêter le suivi" or ("Suivre ce territoire · " .. table.Count(tracked) .. "/3")
    end, S(22), S(196), cardW - S(44), function()
        if not selected or not state.byID[selected] then return end
        if tracked[selected] then tracked[selected] = nil
        elseif table.Count(tracked) < 3 then tracked[selected] = true
        else notification.AddLegacy("Tu peux suivre trois territoires à la fois.", NOTIFY_HINT, 4); return end
        subscription()
    end)
    f.TrackButton:SetTooltip("Alertes de changement de propriétaire et d'opération, même après avoir refermé la carte. Pour cette session.")
    if ARK_FLAGOPS then
        f.OpButton = button(detail, function() local o = opsEtat() return o and o.libelle or "" end,
            S(22), S(502), cardW - S(44), function()
                local o = opsEtat()
                if o and o.action and o.permis then ARK_FLAGOPS.Confirmer(o.action, o.fl) end
            end, true)
        f.OpButton.Think = function(self)
            local o = opsEtat()
            self:SetVisible(o ~= nil and o.action ~= nil)
            self:SetEnabled(o ~= nil and o.permis == true)
        end
    end
    local actionW = (cardW - S(44)) / 3
    for action = 1, 3 do
        local b = button(detail, action == 1 and "Rallier" or M.Actions[action], S(22) + (action - 1) * actionW, S(290), actionW - S(4), function()
            if not selected or not fresh() or (M.SignalCooldown or 0) > RealTime() then return end
            M.SignalCooldown = RealTime() + 3
            net.Start("ark_strategy_signal"); net.WriteUInt(selected, 16); net.WriteUInt(action, 2); net.SendToServer()
        end)
        b.Think = function(self) self:SetEnabled(fresh() and state.canSignal and state.byID[selected] ~= nil and (M.SignalCooldown or 0) <= RealTime()) end
        f.SignalButtons[action] = b
    end

    local tools = vgui.Create("DPanel", f)
    tools:SetSize(S(340), S(52)); tools:SetPos(fw - pad - tools:GetWide(), fh - pad - tools:GetTall())
    tools.Paint = function(_, w, h) glass(w, h) end
    button(tools, "−", S(5), S(5), S(38), function() targetView = nil; M.ZoomAt(view, 1 / 1.2, mw / 2, mh / 2); M.ClampView(view, mw, mh) end)
    button(tools, "+", S(45), S(5), S(38), function() targetView = nil; M.ZoomAt(view, 1.2, mw / 2, mh / 2); M.ClampView(view, mw, mh) end)
    f.OverviewButton = button(tools, "Vue d'ensemble", S(92), S(5), S(188), function()
        targetView = {fit = view.fit, scale = view.fit, x = (mw - view.fit) / 2, y = (mh - view.fit) / 2, padding = view.padding}
    end)
    f.AideButton = button(tools, "?", S(290), S(5), S(42), function() Aide(f) end, true)
    local guide = vgui.Create("DPanel", f)
    guide:SetSize(S(780), S(48)); guide:SetPos((fw - guide:GetWide()) / 2, fh - S(57)); guide:SetMouseInputEnabled(false)
    guide.Paint = function(_, w, h)
        box(S(10), 0, 0, w, h, C.bg)
        text("Cliquez un drapeau, puis « Lancer l'opération »   ·   ?  pour le mode d'emploi   ·   Molette pour zoomer", "Tiny", w / 2, S(15), C.muted, TEXT_ALIGN_CENTER)
    end
    local compass = vgui.Create("DPanel", f)
    compass:SetPos(pad, fh - S(85)); compass:SetSize(S(180), S(55)); compass:SetMouseInputEnabled(false)
    compass.Paint = function()
        text("N ↑", "Body", 0, 0); text(math.floor(view.scale / view.fit * 100) .. "%", "Tiny", S(60), S(5), C.muted)
        local lp = LocalPlayer()
        if IsValid(lp) and not M.InCountry(lp:GetPos()) then text("Hors du pays neutre", "Tiny", 0, S(32), C.muted) end
    end
    f:RefreshFlags(); subscription()
end

--- La cloche de guerre ouvre la carte avec les opérations. Tant qu'elle reste
--- ouverte, l'état vu de la cloche se redemande toutes les 5 s (le serveur
--- l'ignore dès qu'on s'éloigne de la cloche, et le bloc se referme).
function M.OuvrirDepuisCloche()
    M.ModeCloche = true
    if not IsValid(frame) then M.Open() end
    if not IsValid(frame) then M.ModeCloche = false return end
    frame:RefreshFlags()
    -- la première fois, le mode d'emploi s'ouvre de lui-même
    if cookie and cookie.GetNumber("ark_flagops_aide", 0) ~= 1 then
        cookie.Set("ark_flagops_aide", "1")
        Aide(frame)
    end
    timer.Create("ARK_FlagOps_Rafraichir", 5, 0, function()
        if not (IsValid(frame) and M.ModeCloche and ARK_FLAGOPS) then timer.Remove("ARK_FlagOps_Rafraichir") return end
        ARK_FLAGOPS.EnvoyerAction(ARK_FLAGOPS.ACTION.RAFRAICHIR, 0)
    end)
end

-- La carte ne s'ouvre QUE par la carte des territoires posée au village
-- (M.OuvrirDepuisCloche) : ni touche, ni commande, ni chat.
hook.Add("ARK_EscapeCapture", "ARK_Strategy_Close", function()
    if IsValid(frame) then frame:Remove(); return true end
end)
hook.Add("OnScreenSizeChanged", "ARK_Strategy_Resize", function() if IsValid(frame) then frame:Remove() end end)
hook.Add("HUDPaint", "ARK_Strategy_Objective", function()
    if not objective or IsValid(frame) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    local inside = M.InCountry(lp:GetPos())
    local detail = inside and (math.Round(lp:GetPos():Distance(objective.pos) * 0.0254) .. " m") or "Pays neutre"
    local label = objective.name .. "  ·  " .. detail
    surface.SetFont(font("Body")); local width = surface.GetTextSize(label)
    local x, y = ScrW() / 2, ScrH() - 74
    box(S(10), x - width / 2 - 14, y, width + 28, 31, C.bg)
    text(label, "Body", x, y + 5, C.gold, TEXT_ALIGN_CENTER)
    if inside then
        local target = (objective.pos + Vector(0, 0, 100)):ToScreen()
        if target.visible and target.x > 24 and target.x < ScrW() - 24 and target.y > 24 and target.y < ScrH() - 100 then
            marker(target.x, target.y, C.gold, 9)
        end
    end
end)

