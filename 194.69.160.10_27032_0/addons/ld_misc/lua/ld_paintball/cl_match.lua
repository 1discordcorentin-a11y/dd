-- oink.industries
-- lua source: addons/ld_misc/lua/ld_paintball/cl_match.lua
local PB = LD_Paintball
LDUI = LDUI or {}
PB.ClientMatch = PB.ClientMatch or {rows = {}, sorted = {}, totals = {0, 0, 0, 0, 0, 0}}
local frame, board, canReset
local sendingUntil = 0

-- Tronque proprement un nom UTF-8 (string, string, number) ; retourne string.
function PB.FitName(text, font, width)
    surface.SetFont(font)
    if surface.GetTextSize(text) <= width then return text end
    local length = utf8.len(text) or #text
    while length > 0 do
        local short = utf8.sub(text, 1, length) .. "…"
        if surface.GetTextSize(short) <= width then return short end
        length = length - 1
    end
    return "…"
end

-- Requete bornee pour la TV actuellement ouverte (number, number|nil) ; nil.
local function action(op, index)
    if not IsValid(board) or sendingUntil > CurTime() then return end
    sendingUntil = CurTime() + 1
    net.Start("LD_PaintballAction")
    net.WriteEntity(board)
    net.WriteUInt(op, 3)
    net.WriteUInt(index or 0, 3)
    net.SendToServer()
end

-- Reconstruit uniquement la liste defilante, conserve sa position ; retour nil.
local function refresh()
    if not IsValid(frame) then return end
    local state, S, C = PB.ClientMatch, LDUI.S, LDUI.C
    local mine = state.rows[LocalPlayer():SteamID64()]
    for i, button in ipairs(frame.teams) do
        button:SetEnabled(not mine or (mine.team == i and not mine.active))
        button._label = PB.Colors[i][2] .. " · " .. state.totals[i]
    end
    frame.leave:SetEnabled(mine ~= nil and mine.active)
    frame.status:SetText(mine and ("Équipe " .. PB.Colors[mine.team][2] .. (mine.active and " · En jeu" or " · Retiré")) or "Choisissez votre équipe")
    local scroll = frame.scores
    local offset = scroll:GetVBar():GetScroll()
    scroll:Clear()
    for rank, row in ipairs(state.sorted) do
        local panel = vgui.Create("DPanel", scroll)
        panel:Dock(TOP)
        panel:SetTall(S(40))
        panel:DockMargin(0, 0, 0, S(4))
        panel.Paint = function(_, w, h)
            LDUI.PaintBevel(0, 0, w, h, S(5), C.card)
            surface.SetDrawColor(PB.Colors[row.team][3])
            surface.DrawRect(0, 0, S(3), h)
            draw.SimpleText(rank .. ". " .. PB.FitName(row.name, "LD.Body", w * 0.45 - S(20)), "LD.Body", S(12), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(PB.Colors[row.team][2] .. (row.active and "" or " · Retiré"), "LD.Small", w * 0.46, h / 2, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(row.hits, "LD.Mono", w * 0.81, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(row.received, "LD.Mono", w * 0.95, h / 2, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    scroll:InvalidateLayout(true)
    scroll:GetVBar():SetScroll(offset)
end

-- Lit l'instantane serveur borne et ordonne le classement ; retour nil.
net.Receive("LD_PaintballState", function()
    local state = {revision = net.ReadUInt(32), totals = {}, rows = {}, sorted = {}}
    for i = 1, 6 do state.totals[i] = net.ReadUInt(32) end
    local count = net.ReadUInt(9)
    for _ = 1, count do
        local id, name = net.ReadString(), net.ReadString()
        local row = {id = id, name = name, team = net.ReadUInt(3), hits = net.ReadUInt(32), received = net.ReadUInt(32), active = net.ReadBool()}
        if PB.Colors[row.team] then state.rows[id] = row state.sorted[#state.sorted + 1] = row end
    end
    table.sort(state.sorted, function(a, b)
        if a.hits ~= b.hits then return a.hits > b.hits end
        if a.received ~= b.received then return a.received < b.received end
        return a.id < b.id
    end)
    PB.ClientMatch = state
    sendingUntil = 0
    refresh()
end)

-- Ouvre le shell LDUI d'inscription et de classement depuis E sur la TV.
net.Receive("LD_PaintballOpen", function()
    local target, permission = net.ReadEntity(), net.ReadBool()
    if not IsValid(target) or not LDUI or not LDUI.Frame then return end
    if IsValid(frame) then frame:Remove() end
    board, canReset = target, permission
    local S, C = LDUI.S, LDUI.C
    frame = LDUI.Frame({title = "Paintball", overline = "ÉQUIPES ET CLASSEMENT", wFrac = 0.65, hFrac = 0.76, minW = 760, minH = 620, accent = C.staffAccent})
    local root = frame._content
    root:DockPadding(S(16), S(12), S(16), S(12))
    local status = vgui.Create("DLabel", root)
    status:Dock(TOP)
    status:SetTall(S(28))
    status:SetFont("LD.Headline")
    status:SetTextColor(C.text)
    frame.status = status
    local hint = vgui.Create("DLabel", root)
    hint:Dock(TOP)
    hint:SetTall(S(42))
    hint:SetFont("LD.Small")
    hint:SetTextColor(C.muted)
    hint:SetText("1 touche adverse = 1 point · Neutralisation : " .. PB.GetProtectionDuration() .. " s (protégé, tirs bloqués).\nL'équipe choisie reste fixe jusqu'à la remise à zéro.")
    local teams = vgui.Create("DPanel", root)
    teams:Dock(TOP)
    teams:SetTall(S(88))
    teams.Paint = function() end
    frame.teams = {}
    for i = 1, 6 do
        local index = i
        frame.teams[i] = LDUI.Button(teams, PB.Colors[i][2], "secondary", function() action(1, index) end)
    end
    teams.PerformLayout = function(_, w)
        local gap, h = S(6), S(36)
        local width = (w - gap * 2) / 3
        for i, button in ipairs(frame.teams) do
            button:SetPos(((i - 1) % 3) * (width + gap), math.floor((i - 1) / 3) * (h + gap))
            button:SetSize(width, h)
        end
    end
    local actions = vgui.Create("DPanel", root)
    actions:Dock(BOTTOM)
    actions:SetTall(S(38))
    actions:DockMargin(0, S(8), 0, 0)
    actions.Paint = function() end
    frame.leave = LDUI.Button(actions, "QUITTER L'ÉQUIPE", "secondary", function() action(2) end)
    frame.leave:Dock(LEFT)
    frame.leave:SetWide(S(190))
    if canReset then
        local reset = LDUI.Button(actions, "REMISE À ZÉRO", "staff", function() action(3) end)
        reset:Dock(RIGHT)
        reset:SetWide(S(180))
    end
    local header = vgui.Create("DPanel", root)
    header:Dock(TOP)
    header:SetTall(S(30))
    header.Paint = function(_, w)
        draw.SimpleText("JOUEUR", "LD.Overline", S(12), S(8), C.muted)
        draw.SimpleText("ÉQUIPE", "LD.Overline", w * 0.46, S(8), C.muted)
        draw.SimpleText("POINTS", "LD.Overline", w * 0.81, S(8), C.muted, TEXT_ALIGN_CENTER)
        draw.SimpleText("REÇUES", "LD.Overline", w * 0.95, S(8), C.muted, TEXT_ALIGN_CENTER)
    end
    frame.scores = vgui.Create("DScrollPanel", root)
    frame.scores:Dock(FILL)
    LDUI.StyleScroll(frame.scores)
    refresh()
end)

-- Confirmation explicite avec jeton serveur ; aucune action au simple clic reset.
net.Receive("LD_PaintballConfirm", function()
    local target, token = net.ReadEntity(), net.ReadUInt(31)
    if not IsValid(frame) or target ~= board or IsValid(frame.confirmation) then return end
    frame.confirmation = LDUI.Confirm(frame, "Réinitialiser la partie ?", "Effacer les scores et les équipes ?\nLes lanceurs des participants seront retirés.\nToutes les TV sont concernées. Délai : 15 s.", function()
        if not IsValid(target) then return end
        net.Start("LD_PaintballReset")
        net.WriteEntity(target)
        net.WriteUInt(token, 31)
        net.SendToServer()
    end)
end)

-- Ferme le menu quand son utilisateur quitte la TV ou meurt ; retour nil.
timer.Create("LD_PaintballMenuDistance", 0.5, 0, function()
    if not IsValid(frame) then return end
    local ply = LocalPlayer()
    if not IsValid(board) or not IsValid(ply) or not ply:Alive()
        or ply:EyePos():DistToSqr(board:PaintballNearestPoint(ply:EyePos())) > 240 * 240 then
        frame:Close()
    end
end)

-- Compte a rebours personnel, avec barre du delai restant ; retour nil.
hook.Add("HUDPaint", "LD_PaintballNeutralizedHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not PB.IsNeutralized(ply) or not LDUI.PaintBevel then return end
    local S, C = LDUI.S, LDUI.C
    local remaining = ply:GetNW2Float("LD_PaintballProtectedUntil", 0) - CurTime()
    local duration = math.max(0.01, ply:GetNW2Float("LD_PaintballProtectionDuration", 5))
    local w, h = S(360), S(86)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.72
    LDUI.PaintBevel(x, y, w, h, S(8), C.inset, C.border)
    draw.SimpleText("NEUTRALISÉ · " .. math.ceil(remaining) .. " s", "LD.Headline", x + w / 2, y + S(14), C.gold, TEXT_ALIGN_CENTER)
    draw.SimpleText("Protégé des touches · Tirs bloqués", "LD.Body", x + w / 2, y + S(45), C.text, TEXT_ALIGN_CENTER)
    surface.SetDrawColor(C.goldSoft)
    surface.DrawRect(x + S(16), y + h - S(12), w - S(32), S(3))
    surface.SetDrawColor(C.gold)
    surface.DrawRect(x + S(16), y + h - S(12), (w - S(32)) * math.Clamp(remaining / duration, 0, 1), S(3))
end)

-- Retour visuel bref d'une touche, sans repeindre le playermodel.
hook.Add("HUDPaint", "LD_PaintballHitFeedback", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or (PB.LastHitUntil or 0) <= CurTime() or not LDUI.PaintBevel then return end
    local S, C = LDUI.S, LDUI.C
    local w, h = S(160), S(34)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.6
    LDUI.PaintBevel(x, y, w, h, S(5), C.inset, C.border)
    surface.SetDrawColor(PB.LastHitColor or C.gold)
    surface.DrawRect(x, y + S(4), S(3), h - S(8))
    draw.SimpleText("TOUCHÉ", "LD.Subhead", x + w / 2, y + h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- Badge au-dessus du joueur neutralise, visible sans effet a travers les murs.
hook.Add("PostPlayerDraw", "LD_PaintballNeutralizedBadge", function(ply)
    if PB.DrawingPaintOverlay or not ply:Alive() or ply:GetNoDraw() or not PB.IsNeutralized(ply) or not LDUI.PaintBevel then return end
    if EyePos():DistToSqr(ply:GetPos()) > 700 * 700 then return end
    local remaining = ply:GetNW2Float("LD_PaintballProtectedUntil", 0) - CurTime()
    local pos = ply:LocalToWorld(Vector(0, 0, ply:OBBMaxs().z + 12))
    local C = LDUI.C
    cam.Start3D2D(pos, Angle(0, EyeAngles().y - 90, 90), 0.1)
    LDUI.PaintBevel(-140, -22, 280, 44, 6, C.inset, C.goldFocus)
    draw.SimpleText("HORS JEU · " .. math.ceil(remaining) .. " s", "LD.Headline", 0, 0, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end)

local bandMins, bandMaxs = Vector(-1, -4, -2), Vector(1, 4, 2)
local armProfiles = {}

-- Mesure le bras selon les hitboxes du modele (Player) ; retourne table.
local function armProfile(ply)
    local model = ply:GetModel() or ""
    if armProfiles[model] then return armProfiles[model] end
    local profile = {bone = ply:LookupBone("ValveBiped.Bip01_L_UpperArm"), offset = 5, radius = 4.1}
    if profile.bone then
        local set = ply:GetHitboxSet() or 0
        for i = 0, (ply:GetHitBoxCount(set) or 0) - 1 do
            if ply:GetHitBoxBone(i, set) == profile.bone then
                local mins, maxs = ply:GetHitBoxBounds(i, set)
                if mins and maxs then
                    profile.offset = (mins.x + maxs.x) / 2
                    profile.radius = math.Clamp(math.max(math.abs(mins.y), math.abs(maxs.y), math.abs(mins.z), math.abs(maxs.z)) + 0.7, 2.5, 14)
                    break
                end
            end
        end
    end
    armProfiles[model] = profile
    return profile
end

-- Brassard dessine autour de l'humerus ; badge de repli si squelette exotique.
hook.Add("PostPlayerDraw", "LD_PaintballTeamBand", function(ply)
    if PB.DrawingPaintOverlay or not ply:Alive() or ply:GetNoDraw() then return end
    local entry = PB.Colors[ply:GetNW2Int("LD_PaintballTeam", 0)]
    if not entry then return end
    local profile = armProfile(ply)
    local matrix = profile.bone and ply:GetBoneMatrix(profile.bone)
    if matrix then
        local pos, ang = matrix:GetTranslation(), matrix:GetAngles()
        local scale = math.Clamp(ply:GetModelScale(), 0.25, 4)
        local center = pos + ang:Forward() * profile.offset * scale
        -- Surface cylindrique continue : aucune beam orientee vers la camera,
        -- aucun materiau externe susceptible de manquer chez les clients.
        render.SetColorMaterial()
        local halfWidth = ang:Forward() * 1.2 * scale
        local radius = profile.radius * 0.76629 * scale
        for i = 0, 31 do
            local a, b = i / 32 * math.pi * 2, (i + 1) / 32 * math.pi * 2
            local from = center + (ang:Right() * math.cos(a) + ang:Up() * math.sin(a)) * radius
            local to = center + (ang:Right() * math.cos(b) + ang:Up() * math.sin(b)) * radius
            -- Ordre inverse des sommets pour rendre la face externe du brassard.
            render.DrawQuad(from - halfWidth, to - halfWidth, to + halfWidth, from + halfWidth, entry[3])
            -- Meme surface avec l'ordre oppose pour rendre aussi la face interne.
            render.DrawQuad(from - halfWidth, from + halfWidth, to + halfWidth, to - halfWidth, entry[3])
        end
    else
        local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
        local pos = ply:LocalToWorld(Vector(maxs.x + 1, 0, mins.z + (maxs.z - mins.z) * 0.7))
        render.SetColorMaterial()
        render.DrawBox(pos, ply:GetAngles(), bandMins, bandMaxs, entry[3])
        local back = ply:LocalToWorld(Vector(mins.x - 1, 0, mins.z + (maxs.z - mins.z) * 0.7))
        render.DrawBox(back, ply:GetAngles(), bandMins, bandMaxs, entry[3])
    end
end)

