-- oink.industries
-- lua source: addons/ark_assassin_contracts/lua/ark_assassin_contracts/cl_contracts.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(40, 44, 52, 180), Color(90, 120, 160, 200), Color(22, 26, 34, 240), Color(255, 255, 255),
    Color(12, 14, 18) }

ARK_ASSASSIN = ARK_ASSASSIN or {}

_G.AssassinContractDrawQueue = _G.AssassinContractDrawQueue or {}

-- Palette de la charte ARK_UI (CLAUDE.md §26)
local COLORS = {
    bg = Color(19, 24, 33, 245),
    card = Color(26, 33, 45, 240),
    cardHover = Color(34, 43, 58, 250),
    primary = Color(226, 84, 84),
    text = Color(232, 238, 246),
    textMuted = Color(97, 110, 131),
    border = Color(44, 55, 74, 140),
    success = Color(68, 170, 106),
    successHover = Color(76, 189, 118),
    danger = Color(226, 84, 84),
}

local scale = ScrH() / 1080
local function RSX(v) return v * scale end
local function RSY(v) return v * scale end
local function RFS(v) return v * scale end

local function MakeFonts()
    surface.CreateFont("ArkAssassin_Title", { font = "Poppins SemiBold", size = RFS(30), weight = 600, antialias = true })
    surface.CreateFont("ArkAssassin_Sub", { font = "Poppins", size = RFS(18), weight = 500, antialias = true })
    surface.CreateFont("ArkAssassin_Body", { font = "Poppins", size = RFS(16), weight = 500, antialias = true })
    surface.CreateFont("ArkAssassin_Small", { font = "Poppins", size = RFS(14), weight = 500, antialias = true })
    surface.CreateFont("ArkAssassin_Btn", { font = "Poppins SemiBold", size = RFS(17), weight = 600, antialias = true })
    surface.CreateFont("ArkAssassin_ProxHud", { font = "Poppins SemiBold", size = RFS(16), weight = 600, antialias = true })
    surface.CreateFont("ArkAssassin_ProxBar", { font = "Poppins", size = RFS(13), weight = 500, antialias = true })
end
MakeFonts()

hook.Add("OnScreenSizeChanged", "ArkAssassin_Fonts", function()
    scale = ScrH() / 1080
    MakeFonts()
end)

pcall(function() include("ark_escouade/cl_escouade_shared_drawing.lua") end)

local function DrawBlur(panel, amount)
    local x, y = panel:LocalToScreen(0, 0)
    local scrW, scrH = ScrW(), ScrH()
    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(Material("pp/blurscreen"))
    for i = 1, 3 do
        Material("pp/blurscreen"):SetFloat("$blur", (i / 3) * (amount or 6))
        Material("pp/blurscreen"):Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
    end
end

local function ColorAlpha(c, a)
    return Color(c.r, c.g, c.b, a)
end

local function FormatGrade(g)
    if not g or g == "" then return "?" end
    return string.upper(string.sub(g, 1, 1)) .. string.sub(g, 2)
end

local function fmtRy(n)
    n = math.floor(tonumber(n) or 0)
    local neg = n < 0
    if neg then n = math.abs(n) end
    local s = tostring(n)
    local out = ""
    while #s > 3 do
        out = " " .. string.sub(s, -3) .. out
        s = string.sub(s, 1, -4)
    end
    out = s .. out
    if neg then out = "-" .. out end
    return out
end

local function plyFromSidLocal(sid)
    if not sid or sid == "" then return nil end
    if string.sub(sid, 1, 7) == "arkbot:" then
        local eid = tonumber(string.sub(sid, 8))
        if eid then
            local e = Entity(eid)
            if IsValid(e) and e:IsPlayer() then return e end
        end
        return nil
    end
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and p:SteamID64() == sid then return p end
    end
end

local AssassinFrame

local function CloseAssassinMenu()
    if IsValid(AssassinFrame) then
        AssassinFrame:AlphaTo(0, 0.15, 0, function(_, p) if IsValid(p) then p:Remove() end end)
        AssassinFrame = nil
    end
end

hook.Add("PostRenderVGUI", "Ark_Assassin_DrawPreviews", function()
    if not _G.AssassinContractDrawQueue or #_G.AssassinContractDrawQueue == 0 then return end
    if not DrawHeadPreview then
        table.Empty(_G.AssassinContractDrawQueue)
        return
    end
    local max = math.min(#_G.AssassinContractDrawQueue, 12)
    for i = 1, max do
        local info = _G.AssassinContractDrawQueue[i]
        if info and IsValid(info.ply) then
            DrawHeadPreview(info.x, info.y, info.size, info.ply)
        end
    end
    table.Empty(_G.AssassinContractDrawQueue)
end)

local function VillageLabel(v)
    if v == "Kiri" then return "Kiri" end
    return "Konoha"
end

local function OpenSenderUI(village, rows)
    CloseAssassinMenu()

    local frame = vgui.Create("DFrame")
    AssassinFrame = frame
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:SetDraggable(false)
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.12)

    if ARK_MENU then
        if not ARK_MENU:Set(frame) then
            frame:Remove()
            AssassinFrame = nil
            return
        end
    end

    frame.OnRemove = function()
        if ARK_MENU and ARK_MENU.Current == frame then ARK_MENU.Current = nil end
        if AssassinFrame == frame then AssassinFrame = nil end
    end

    frame.OnKeyCodePressed = function(_, key)
        if key == KEY_ESCAPE then
            if ARK_MENU then ARK_MENU:Close() else CloseAssassinMenu() end
        end
    end

    local selectedSid = nil
    local selectedPly = nil

    frame.Paint = function(self, w, h)
        DrawBlur(self, 8)
        surface.SetDrawColor(0, 0, 0, 210)
        surface.DrawRect(0, 0, w, h)
        draw.SimpleText("CONTRAT — " .. string.upper(VillageLabel(village)), "ArkAssassin_Title", w / 2, RSY(42), COLORS.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Sélectionnez une cible en ligne et proposez une prime (Ryō)", "ArkAssassin_Sub", w / 2, RSY(78), COLORS.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(COLORS.border)
        surface.DrawRect(w / 2 - RSX(220), RSY(98), RSX(440), 1)
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(RSX(36), RSY(36))
    closeBtn:SetPos(frame:GetWide() - RSX(52), RSY(28))
    closeBtn:SetText("")
    closeBtn.Paint = function(s, w, h)
        draw.SimpleText("×", "ArkAssassin_Title", w / 2, h / 2, s:IsHovered() and COLORS.primary or COLORS.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        if ARK_MENU then ARK_MENU:Close() else CloseAssassinMenu() end
    end

    local pad = RSX(48)
    local midW = math.min(RSX(920), frame:GetWide() - pad * 2)
    local container = vgui.Create("DPanel", frame)
    container:SetPos((frame:GetWide() - midW) / 2, RSY(115))
    container:SetSize(midW, frame:GetTall() - RSY(130))
    container.Paint = nil

    local scroll = vgui.Create("DScrollPanel", container)
    scroll:Dock(FILL)
    scroll:DockMargin(0, 0, 0, RSY(120))
    local sbar = scroll:GetVBar()
    sbar:SetWide(RSX(6))
    function sbar:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[1]) end
    function sbar.btnGrip:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[2]) end
    function sbar.btnUp:Paint() end
    function sbar.btnDown:Paint() end

    for _, r in ipairs(rows) do
        local sid = r.steamid64
        local plyRef = plyFromSidLocal(sid)

        local row = vgui.Create("DButton", scroll)
        row:SetTall(RSY(68))
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, RSY(10))
        row:SetText("")
        row.Paint = function(s, w, h)
            local on = (selectedSid == sid)
            local bg = on and Color(42, 52, 68, 255) or (s:IsHovered() and COLORS.cardHover or COLORS.card)
            draw.RoundedBox(10, 0, 0, w, h, bg)
            surface.SetDrawColor(on and COLORS.primary or COLORS.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText(r.name or "?", "ArkAssassin_Body", RSX(86), h / 2 - RSY(10), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Rang : " .. FormatGrade(r.grade), "ArkAssassin_Small", RSX(86), h / 2 + RSY(12), COLORS.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function()
            selectedSid = sid
            selectedPly = plyRef
        end

        local head = vgui.Create("DPanel", row)
        head:SetPos(RSX(14), RSY(10))
        head:SetSize(RSY(48), RSY(48))
        head.Paint = function(s, ww, hh)
            if not IsValid(plyRef) then return end
            local sx, sy = s:LocalToScreen(ww / 2, hh / 2)
            table.insert(_G.AssassinContractDrawQueue, { x = sx, y = sy, size = RSY(46), ply = plyRef })
        end
    end

    local bottom = vgui.Create("DPanel", container)
    bottom:Dock(BOTTOM)
    bottom:SetTall(RSY(108))
    bottom.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, _CP[3])
    end

    local ryolab = vgui.Create("DLabel", bottom)
    ryolab:SetText("Prime (Ryō) :")
    ryolab:SetFont("ArkAssassin_Body")
    ryolab:SetTextColor(COLORS.text)
    ryolab:SizeToContents()
    ryolab:Dock(LEFT)
    ryolab:DockMargin(RSX(16), RSY(36), RSX(12), 0)

    local minR = ARK_ASSASSIN.MIN_RYO or 100
    local ryEntry = vgui.Create("DTextEntry", bottom)
    ryEntry:SetWide(RSX(200))
    ryEntry:SetTall(RSY(36))
    ryEntry:Dock(LEFT)
    ryEntry:DockMargin(0, RSY(30), RSX(24), 0)
    ryEntry:SetNumeric(true)
    ryEntry:SetPlaceholderText(tostring(minR))
    ryEntry:SetFont("ArkAssassin_Body")
    ryEntry:SetDrawLanguageID(false)

    local sendBtn = vgui.Create("DButton", bottom)
    sendBtn:SetWide(RSX(220))
    sendBtn:SetTall(RSY(46))
    sendBtn:Dock(RIGHT)
    sendBtn:DockMargin(0, RSY(28), RSX(18), RSY(28))
    sendBtn:SetText("")
    sendBtn.Paint = function(s, w, h)
        local ok = selectedSid and selectedSid ~= ""
        local col = ok and (s:IsHovered() and COLORS.successHover or COLORS.success) or Color(60, 70, 60)
        draw.RoundedBox(8, 0, 0, w, h, col)
        draw.SimpleText("ENVOYER", "ArkAssassin_Btn", w / 2, h / 2, _CP[4], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    sendBtn.DoClick = function()
        if not selectedSid then
            ARK_SendNotification("Contrat", "Choisissez une cible.", "error", 4)
            return
        end
        local amt = tonumber(ryEntry:GetValue()) or 0
        if amt < minR then
            ARK_SendNotification("Contrat", "Montant minimum : " .. minR .. " Ryō.", "error", 4)
            return
        end
        net.Start("Ark_Assassin_SubmitContract")
        net.WriteString(village)
        net.WriteString(selectedSid)
        net.WriteUInt(math.floor(amt), 32)
        net.SendToServer()
        if ARK_MENU then ARK_MENU:Close() else CloseAssassinMenu() end
    end
end

net.Receive("Ark_Assassin_OpenSender", function()
    local village = net.ReadString()
    local n = net.ReadUInt(8)
    local rows = {}
    for i = 1, n do
        rows[i] = {
            steamid64 = net.ReadString(),
            name = net.ReadString(),
            grade = net.ReadString(),
            charId = net.ReadUInt(32),
        }
    end
    OpenSenderUI(village, rows)
end)

local function OpenReceiverUI(contracts, activeId)
    CloseAssassinMenu()

    local frame = vgui.Create("DFrame")
    AssassinFrame = frame
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:SetDraggable(false)
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.12)

    if ARK_MENU then
        if not ARK_MENU:Set(frame) then
            frame:Remove()
            AssassinFrame = nil
            return
        end
    end

    frame.OnRemove = function()
        if ARK_MENU and ARK_MENU.Current == frame then ARK_MENU.Current = nil end
        if AssassinFrame == frame then AssassinFrame = nil end
    end

    frame.OnKeyCodePressed = function(_, key)
        if key == KEY_ESCAPE then
            if ARK_MENU then ARK_MENU:Close() else CloseAssassinMenu() end
        end
    end

    frame.Paint = function(self, w, h)
        DrawBlur(self, 8)
        surface.SetDrawColor(0, 0, 0, 210)
        surface.DrawRect(0, 0, w, h)
        draw.SimpleText("PRIMES — NUKENIN", "ArkAssassin_Title", w / 2, RSY(42), COLORS.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local sub = activeId and activeId > 0 and "Vous avez déjà un contrat en cours — nouvelle acceptation bloquée." or "Choisissez une mission. Une seule à la fois."
        draw.SimpleText(sub, "ArkAssassin_Sub", w / 2, RSY(78), COLORS.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(COLORS.border)
        surface.DrawRect(w / 2 - RSX(280), RSY(98), RSX(560), 1)
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(RSX(36), RSY(36))
    closeBtn:SetPos(frame:GetWide() - RSX(52), RSY(28))
    closeBtn:SetText("")
    closeBtn.Paint = function(s, w, h)
        draw.SimpleText("×", "ArkAssassin_Title", w / 2, h / 2, s:IsHovered() and COLORS.primary or COLORS.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        if ARK_MENU then ARK_MENU:Close() else CloseAssassinMenu() end
    end

    local pad = RSX(40)
    local cw = math.min(RSX(980), frame:GetWide() - pad * 2)
    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos((frame:GetWide() - cw) / 2, RSY(115))
    scroll:SetSize(cw, frame:GetTall() - RSY(130))

    local sbar = scroll:GetVBar()
    sbar:SetWide(RSX(6))
    function sbar:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[1]) end
    function sbar.btnGrip:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[2]) end
    function sbar.btnUp:Paint() end
    function sbar.btnDown:Paint() end

    local locked = activeId and activeId > 0

    if #contracts == 0 then
        local empty = vgui.Create("DPanel", scroll)
        empty:SetTall(RSY(120))
        empty:Dock(TOP)
        empty.Paint = function(_, w, h)
            draw.SimpleText("Aucune prime disponible pour le moment.", "ArkAssassin_Sub", w / 2, h / 2, COLORS.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end

    for _, c in ipairs(contracts) do
        local card = vgui.Create("DPanel", scroll)
        card:SetTall(RSY(152))
        card:Dock(TOP)
        card:DockMargin(0, 0, 0, RSY(12))
        card.Paint = function(s, w, h)
            draw.RoundedBox(12, 0, 0, w, h, COLORS.card)
            surface.SetDrawColor(COLORS.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("Village : " .. VillageLabel(c.village), "ArkAssassin_Small", RSX(18), RSY(14), COLORS.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("Cible : " .. (c.targetName or "?") .. "  (" .. FormatGrade(c.targetGrade) .. ")", "ArkAssassin_Body", RSX(18), RSY(38), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("Demandeur : " .. (c.requesterName or "?") .. "  (" .. FormatGrade(c.requesterGrade) .. ")", "ArkAssassin_Body", RSX(18), RSY(66), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(fmtRy(c.ryo) .. " Ryō", "ArkAssassin_Title", RSX(18), RSY(96), COLORS.primary, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local acc = vgui.Create("DButton", card)
        acc:SetSize(RSX(160), RSY(44))
        acc:SetPos(card:GetWide() - RSX(176), RSY(88))
        acc:SetText("")
        acc.Paint = function(s, w, h)
            local ok = not locked
            local col = ok and (s:IsHovered() and Color(130, 170, 230) or COLORS.primary) or Color(70, 76, 86)
            draw.RoundedBox(8, 0, 0, w, h, col)
            draw.SimpleText("Accepter", "ArkAssassin_Btn", w / 2, h / 2, _CP[5], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        acc.DoClick = function()
            if locked then
                ARK_SendNotification("Contrat", "Terminez ou attendez la fin de votre contrat actuel.", "error", 5)
                return
            end
            net.Start("Ark_Assassin_AcceptContract")
            net.WriteUInt(c.id, 32)
            net.SendToServer()
            if ARK_MENU then ARK_MENU:Close() else CloseAssassinMenu() end
        end

        card.PerformLayout = function(s, w, h)
            acc:SetPos(w - RSX(176), RSY(88))
        end
    end
end

net.Receive("Ark_Assassin_OpenReceiver", function()
    local n = net.ReadUInt(8)
    local contracts = {}
    for i = 1, n do
        contracts[i] = {
            id = net.ReadUInt(32),
            village = net.ReadString(),
            requesterName = net.ReadString(),
            targetName = net.ReadString(),
            requesterGrade = net.ReadString(),
            targetGrade = net.ReadString(),
            ryo = net.ReadUInt(32),
        }
    end
    local activeId = net.ReadUInt(32)
    OpenReceiverUI(contracts, activeId)
end)

local prox = {
    hasContract = false,
    targetPresent = false,
    targetAlive = false,
    targetName = "",
    rawDist = 0,
    smoothDist = 0,
}

local function tierLabelFromDist(d)
    d = tonumber(d) or 0
    if d < (ARK_ASSASSIN.PROX_VERY_CLOSE or 900) then return "Très proche" end
    if d < (ARK_ASSASSIN.PROX_CLOSE or 2200) then return "Proche" end
    if d < (ARK_ASSASSIN.PROX_FAR or 5000) then return "Loin" end
    return "Très loin"
end

net.Receive("Ark_Assassin_ProximitySync", function()
    local prev = prox.hasContract
    prox.hasContract = net.ReadBool()
    if not prox.hasContract then
        prox.smoothDist = 0
        return
    end
    prox.targetPresent = net.ReadBool()
    prox.targetAlive = net.ReadBool()
    prox.targetName = net.ReadString()
    prox.rawDist = net.ReadFloat()
    if not prev then
        prox.smoothDist = prox.rawDist
    end
end)

timer.Remove("Ark_Assassin_ProxPoll")

hook.Add("HUDPaint", "Ark_Assassin_NukeninProximityHUD", function()
    if not prox.hasContract then return end      -- rare : teste avant les appels au moteur
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    if gui.IsGameUIVisible() then return end

    local title = "Contrat accepté — Cible : " .. (prox.targetName or "?")
    local sub = ""
    local fill = 0
    local colBar = Color(160, 170, 185)

    if not prox.targetPresent then
        sub = "Proximité : indisponible (cible hors ligne)"
        fill = 0
        colBar = Color(130, 135, 145)
    elseif not prox.targetAlive then
        sub = "Proximité : indisponible (cible neutralisée)"
        fill = 0
        colBar = Color(130, 135, 145)
    else
        prox.smoothDist = Lerp(FrameTime() * 10, prox.smoothDist, math.max(0, prox.rawDist))
        local barMax = ARK_ASSASSIN.PROX_BAR_MAX or 6500
        fill = 1 - math.Clamp(prox.smoothDist / barMax, 0, 1)
        sub = "Proximité : " .. tierLabelFromDist(prox.smoothDist)
        colBar = Color(
            math.floor(230 * (1 - fill) + 75 * fill),
            math.floor(95 * (1 - fill) + 205 * fill),
            math.floor(105 * (1 - fill) + 125 * fill),
            240
        )
    end

    local w, hBar = RSX(340), RSY(10)
    local x = ScrW() / 2 - w / 2
    local y = ScrH() - RSY(165)

    draw.RoundedBox(12, x - RSX(12), y - RSY(10), w + RSX(24), RSY(62), Color(18, 20, 26, 232))
    surface.SetDrawColor(55, 62, 78, 220)
    surface.DrawOutlinedRect(x - RSX(12), y - RSY(10), w + RSX(24), RSY(62), 1)

    draw.SimpleText(title, "ArkAssassin_ProxHud", x, y - RSY(4), Color(248, 250, 252, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(sub, "ArkAssassin_ProxBar", x, y + RSY(36), Color(175, 185, 200, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    draw.RoundedBox(4, x, y + RSY(8), w, hBar, Color(38, 42, 52, 230))
    if fill > 0.02 then
        draw.RoundedBox(4, x, y + RSY(8), math.max(RSX(8), w * fill), hBar, colBar)
    end
end)

print("[ARK_ASSASSIN] Client contrats chargé.")

