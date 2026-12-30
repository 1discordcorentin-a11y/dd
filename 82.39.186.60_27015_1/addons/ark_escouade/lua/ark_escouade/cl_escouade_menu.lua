-- oink.industries
-- lua source: addons/ark_escouade/lua/ark_escouade/cl_escouade_menu.lua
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

local SquadMenu

ARK_Escouades = ARK_Escouades or {}
-- lu par le guide des menus de l'accueil (ark_accueil) : le menu d'escouade est-il ouvert ?
-- (la touche K ouvre celui du HUD, ArkHUD.SquadMenu ; l'ancien ne sert que HUD coupe)
function ARK_Escouades.MenuOuvert()
    return (ArkHUD ~= nil and IsValid(ArkHUD.SquadMenu)) or IsValid(SquadMenu)
end

include("ark_escouade/cl_escouade_shared_drawing.lua")

local RNDX        = include("rndx.lua")
local RNDX_Draw   = RNDX.Draw
local RNDX_Shadow = RNDX.DrawShadows
local RNDX_NO_BL  = RNDX.NO_BL
local RNDX_NO_BR  = RNDX.NO_BR
local RNDX_NO_TL  = RNDX.NO_TL
local RNDX_NO_TR  = RNDX.NO_TR

local baseW, baseH = 1920, 1080
local scaleX, scaleY = ScrW() / baseW, ScrH() / baseH
local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end
local function RFS(v) return v * math.min(scaleX, scaleY) end

local BG_OVERLAY   = Color(0, 0, 0, 170)
local PANEL_BG     = Color(19, 24, 33)
local PANEL_INNER  = Color(22, 28, 38)
local CARD_BG      = Color(26, 33, 45)
local CARD_HOVER   = Color(34, 43, 58)
local HEAD_BG      = Color(13, 17, 24)

local ACCENT       = Color(86, 152, 230)
local ACCENT_HOVER = Color(120, 176, 240)
local ACCENT_DIM   = Color(86, 152, 230, 55)

local TEXT_WHITE   = Color(232, 238, 246)
local TEXT_GRAY    = Color(146, 160, 181)
local TEXT_DIM     = Color(97, 110, 131)

local GOLD         = Color(232, 168, 72)
local DANGER       = Color(214, 76, 76)
local DANGER_HOVER = Color(238, 96, 96)

local BORDER       = Color(42, 56, 72)

local function NewLerp()
    local c = Color(0, 0, 0, 255)
    return function(t, from, to)
        c.r = from.r + (to.r - from.r) * t
        c.g = from.g + (to.g - from.g) * t
        c.b = from.b + (to.b - from.b) * t
        c.a = (from.a or 255) + ((to.a or 255) - (from.a or 255)) * t
        return c
    end
end

local function RefreshFonts()
    surface.CreateFont("SquadTitle",      { font = "Poppins SemiBold", size = RFS(30), weight = 600, antialias = true })
    surface.CreateFont("SquadSubtitle",   { font = "Poppins",          size = RFS(15), weight = 500, antialias = true })
    surface.CreateFont("SquadSection",    { font = "Poppins SemiBold", size = RFS(15), weight = 600, antialias = true })
    surface.CreateFont("SquadName",       { font = "Poppins SemiBold", size = RFS(17), weight = 600, antialias = true })
    surface.CreateFont("SquadButton",     { font = "Poppins SemiBold", size = RFS(16), weight = 600, antialias = true })
    surface.CreateFont("SquadInviteText", { font = "Poppins",          size = RFS(16), weight = 500, antialias = true })
    surface.CreateFont("SquadBig",        { font = "Poppins SemiBold", size = RFS(20), weight = 600, antialias = true })
    surface.CreateFont("SquadIcon",       { font = "Marlett",          size = RFS(18), weight = 500, antialias = true })
end
RefreshFonts()

local lastSX, lastSY
hook.Add("OnScreenSizeChanged", "ARK_Escouade_Menu_Scale", function()
    scaleX, scaleY = ScrW() / baseW, ScrH() / baseH
    if scaleX == lastSX and scaleY == lastSY then return end
    lastSX, lastSY = scaleX, scaleY
    RefreshFonts()
end)

local function MakeButton(parent, text, baseCol, hoverCol, font)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn:SetCursor("hand")
    btn._anim = 0
    local lerp = NewLerp()

    btn.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, lerp(self._anim, baseCol, hoverCol))
        draw.SimpleText(text, font or "SquadButton", w / 2, h / 2, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return btn
end

net.Receive("ARK_Escouade_ReceiveInvite", function()
    local leader = net.ReadEntity()
    if not IsValid(leader) then return end
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then ArkHUD.ReceiveInvitation(leader) return end

    local fw, fh = RSX(420), RSY(190)
    local frame = vgui.Create("DFrame")
    frame:SetSize(fw, fh)
    frame:SetTitle("")
    frame:MakePopup()
    frame:Center()
    frame:SetDraggable(false)
    frame:ShowCloseButton(false)
    frame._anim = 0

    frame.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 10, self._anim, 1)
        RNDX_Shadow(14, 0, 0, w, h, Color(0, 0, 0, 230 * self._anim), 26, 40)
        RNDX_Draw(14, 0, 0, w, h, PANEL_BG)
        RNDX_Draw(14, 0, 0, w, RSY(50), ACCENT_DIM, RNDX_NO_BL + RNDX_NO_BR)
        surface.SetDrawColor(ACCENT)
        surface.DrawRect(0, RSY(50) - 2, w, 2)
        draw.SimpleText("Invitation d'escouade", "SquadSection", RSX(20), RSY(25), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local label = vgui.Create("DLabel", frame)
    label:SetPos(RSX(20), RSY(64))
    label:SetSize(fw - RSX(40), RSY(60))
    label:SetWrap(true)
    label:SetContentAlignment(7)
    label:SetText(KL_DisplayName(LocalPlayer(), leader) .. " vous invite à rejoindre son escouade.")
    label:SetTextColor(TEXT_GRAY)
    label:SetFont("SquadInviteText")

    local accept = MakeButton(frame, "Accepter", ACCENT, ACCENT_HOVER)
    accept:SetPos(RSX(20), fh - RSY(58))
    accept:SetSize((fw - RSX(50)) / 2, RSY(42))
    accept.DoClick = function()
        net.Start("ARK_Escouade_RespondToInvite") net.WriteEntity(leader) net.WriteBool(true) net.SendToServer()
        frame:Close()
    end

    local decline = MakeButton(frame, "Refuser", CARD_BG, CARD_HOVER)
    decline:SetPos(RSX(30) + (fw - RSX(50)) / 2, fh - RSY(58))
    decline:SetSize((fw - RSX(50)) / 2, RSY(42))
    decline.DoClick = function()
        net.Start("ARK_Escouade_RespondToInvite") net.WriteEntity(leader) net.WriteBool(false) net.SendToServer()
        frame:Close()
    end
end)

local nearbyCache = {}
local lastNearbyUpdate = 0

local function GetNearbyPlayers()
    if CurTime() - lastNearbyUpdate < 2 then return nearbyCache end
    lastNearbyUpdate = CurTime()
    table.Empty(nearbyCache)

    local localPly = LocalPlayer()
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= localPly and ARK_MenuPeutMontrer(ply)
            and ply:GetPos():DistToSqr(localPly:GetPos()) < (1000 * 1000) then
            table.insert(nearbyCache, ply)
        end
    end
    return nearbyCache
end

_G.SquadMenuDrawQueue = _G.SquadMenuDrawQueue or {}

local function BuildPlayerRow(parent, opts)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(RSX(4), 0, RSX(4), RSY(8))
    row:SetTall(RSY(56))
    row._anim = 0
    local lerp = NewLerp()

    local headSize = RSY(40)

    row.Paint = function(self, w, h)
        local hovered = self:IsHovered() or (self.actionBtn and self.actionBtn:IsHovered())
        self._anim = Lerp(FrameTime() * 12, self._anim, hovered and 1 or 0)
        RNDX_Draw(10, 0, 0, w, h, lerp(self._anim, CARD_BG, CARD_HOVER))

        RNDX_Draw(10, 0, 0, RSX(3), h, opts.isLeader and GOLD or ACCENT, RNDX_NO_TR + RNDX_NO_BR)

        local cx, cy = RSX(16) + headSize / 2, h / 2
        RNDX.DrawCircle(cx, cy, headSize + RSX(6), HEAD_BG)
        if opts.isLeader then
            RNDX.DrawCircleOutlined(cx, cy, headSize + RSX(6), GOLD, 2)
        end

        if IsValid(opts.ply) then
            local sx, sy = self:LocalToScreen(cx, cy)
            local visible = true
            if IsValid(opts.clip) then
                local _, clipTop = opts.clip:LocalToScreen(0, 0)
                local _, clipH = opts.clip:GetSize()
                visible = (sy + headSize / 2 > clipTop) and (sy - headSize / 2 < clipTop + clipH)
            end
            if visible then
                table.insert(_G.SquadMenuDrawQueue, { x = sx, y = sy, size = headSize, ply = opts.ply })
            end
        end

        local tx = RSX(16) + headSize + RSX(16)
        draw.SimpleText(opts.name, "SquadName", tx, h / 2 - (opts.isLeader and RSY(9) or 0),
            TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if opts.isLeader then
            draw.SimpleText("Chef d'escouade", "SquadSubtitle", tx, h / 2 + RSY(11),
                GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    if opts.action then
        local btn = MakeButton(row, opts.action.text, opts.action.color, opts.action.hover)
        btn:Dock(RIGHT)
        btn:DockMargin(0, RSY(10), RSX(12), RSY(10))
        btn:SetWide(RSX(110))
        btn.DoClick = opts.action.onClick
        row.actionBtn = btn
    end

    -- ── Volume de voix du coequipier ───────────────────────────────────────
    -- Reglage LOCAL : il ne change que ce que J'entends, rien ne part sur le
    -- reseau et le concerne ne le sait pas. Il ne porte que sur la voix
    -- d'escouade, puisqu'un coequipier est toujours entendu par ce canal.
    if opts.volume and IsValid(opts.ply) then
        local slider = vgui.Create("DPanel", row)
        slider:Dock(RIGHT)
        slider:DockMargin(0, RSY(10), RSX(12), RSY(10))
        slider:SetWide(RSX(140))
        slider:SetCursor("hand")

        local function ValueFromCursor(self)
            local mx = self:ScreenToLocal(gui.MouseX(), 0)
            local w  = self:GetWide()
            return math.Clamp(mx / math.max(1, w), 0, 1)
        end

        slider.Paint = function(self, w, h)
            local v = ARK_SQUAD_VOICE.Get(opts.ply)

            local trackH = RSY(6)
            local trackY = h / 2 + RSY(3)

            draw.SimpleText(
                v <= 0 and "Coupé" or ("Voix  " .. math.Round(v * 100) .. "%"),
                "SquadSubtitle", 0, trackY - RSY(12),
                v <= 0 and Color(210, 110, 110) or TEXT_GRAY,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

            RNDX_Draw(4, 0, trackY, w, trackH, CARD_BG)
            if v > 0 then
                RNDX_Draw(4, 0, trackY, w * v, trackH, ACCENT)
            end

            local hx = math.Clamp(w * v, RSX(4), w - RSX(4))
            RNDX.DrawCircle(hx, trackY + trackH / 2, RSX(11),
                self.Dragging and GOLD or TEXT_WHITE)
        end

        slider.OnMousePressed = function(self)
            self.Dragging = true
            self:MouseCapture(true)
            ARK_SQUAD_VOICE.Set(opts.ply, ValueFromCursor(self))
        end

        slider.OnMouseReleased = function(self)
            self.Dragging = false
            self:MouseCapture(false)
        end

        slider.Think = function(self)
            if not self.Dragging then return end
            -- Relachement hors du panneau : sans ce garde le curseur restait
            -- accroche a la souris apres avoir lache le bouton ailleurs.
            if not input.IsMouseDown(MOUSE_LEFT) then
                self.Dragging = false
                self:MouseCapture(false)
                return
            end
            ARK_SQUAD_VOICE.Set(opts.ply, ValueFromCursor(self))
        end

        -- Molette : reglage fin par pas de 10%, sans avoir a viser au pixel.
        slider.OnMouseWheeled = function(self, delta)
            ARK_SQUAD_VOICE.Set(opts.ply,
                ARK_SQUAD_VOICE.Get(opts.ply) + delta * 0.1)
            return true
        end

        row.volumeSlider = slider
    end

    return row
end

local function BuildSection(parent, title)
    local panel = vgui.Create("DPanel", parent)
    panel.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
        draw.SimpleText(title, "SquadSection", RSX(18), RSY(18), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(BORDER)
        surface.DrawRect(RSX(18), RSY(36), w - RSX(36), 1)
    end

    local scroll = vgui.Create("DScrollPanel", panel)
    scroll:Dock(FILL)
    scroll:DockMargin(RSX(10), RSY(48), RSX(10), RSY(10))
    scroll.Paint = nil

    local bar = scroll:GetVBar()
    bar:SetWide(RSX(5))
    bar:SetHideButtons(true)
    bar.Paint = nil
    bar.btnGrip.Paint = function(self, w, h)
        RNDX_Draw(4, 0, 0, w, h, self:IsHovered() and ACCENT or BORDER)
    end

    panel.scroll = scroll
    return panel
end

function OpenSquadMenu()
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then
        ArkHUD.SyncSquad()
        ArkHUD.OpenSquadMenu()
        return
    end
    if ARK_MENU and ARK_MENU:IsAnyOpen() and ARK_MENU.Current ~= SquadMenu then return end

    table.Empty(_G.SquadMenuDrawQueue)
    local squadInfo = _G.SquadMembers or {}
    local localPly = LocalPlayer()
    local mySquadStatus = { inSquad = false, isLeader = false, members = {} }

    -- Telepathie Yamanaka : le menu montre les esprits relies A LA PLACE de
    -- l'escouade. Les deux ne coexistent jamais (le serveur le refuse), donc
    -- il n'y a pas d'ambiguite sur ce qu'on regarde.
    --
    -- Ce qui change par rapport a une escouade : on ne recrute pas, on
    -- n'exclut pas, et surtout ON NE QUITTE PAS — le lien se subit. Reste le
    -- reglage du volume par personne, sauf celui du Yamanaka : c'est lui qui
    -- porte le lien, sa voix ne se coupe pas.
    local tele = _G.ARK_TELEPATHIE_STATE
    local inTelepathy = tele and tele.active and #tele.members > 0 or false

    if inTelepathy then
        mySquadStatus.inSquad   = false          -- pas de bouton quitter/dissoudre
        mySquadStatus.isLeader  = false          -- pas d'exclusion
        mySquadStatus.telepathy = true
        mySquadStatus.members   = {}
        for _, m in ipairs(tele.members) do
            if IsValid(m.ply) then
                mySquadStatus.members[#mySquadStatus.members + 1] = {
                    ply      = m.ply,
                    name     = m.name,
                    isLeader = (m.ply == tele.caster),
                }
            end
        end
    elseif squadInfo and #squadInfo > 0 then
        mySquadStatus.inSquad = true
        mySquadStatus.members = squadInfo
        for _, memberData in ipairs(squadInfo) do
            if memberData.ply == localPly and memberData.isLeader then
                mySquadStatus.isLeader = true
                break
            end
        end
    end

    table.sort(mySquadStatus.members, function(a, b)
        return (a.isLeader and not b.isLeader)
    end)

    if IsValid(SquadMenu) then SquadMenu:Close() end

    local fw, fh = RSX(820), RSY(720)

    SquadMenu = vgui.Create("DFrame")
    SquadMenu:SetSize(fw, fh)
    SquadMenu:Center()
    SquadMenu:SetTitle("")
    SquadMenu:MakePopup()
    SquadMenu:SetDraggable(false)
    SquadMenu:ShowCloseButton(false)
    SquadMenu._anim = 0

    SquadMenu.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 10, self._anim, 1)
        Derma_DrawBackgroundBlur(self, self.m_fCreateTime or SysTime())
        RNDX_Shadow(16, 0, 0, w, h, Color(0, 0, 0, 235 * self._anim), 32, 48)
        RNDX_Draw(16, 0, 0, w, h, PANEL_BG)

        RNDX_Draw(16, 0, 0, w, RSY(78), ACCENT_DIM, RNDX_NO_BL + RNDX_NO_BR)
        surface.SetDrawColor(ACCENT)
        surface.DrawRect(0, RSY(78) - 2, w, 2)

        -- Le titre dit ce qu'on regarde : sans ca, voir des inconnus sous
        -- « Gestion de l'escouade » alors qu'on n'en a pas serait incomprehensible.
        draw.SimpleText(mySquadStatus.telepathy and "Communication télépathique" or "Gestion de l'escouade",
            "SquadTitle", RSX(30), RSY(31), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local n = #mySquadStatus.members
        local sub
        if mySquadStatus.telepathy then
            sub = n .. " esprit" .. (n > 1 and "s reliés" or " relié")
                .. "  ·  le lien ne peut pas être rompu"
        elseif mySquadStatus.inSquad then
            sub = n .. " membre" .. (n > 1 and "s" or "")
        else
            sub = "Vous n'êtes dans aucune escouade"
        end
        draw.SimpleText(sub, "SquadSubtitle", RSX(31), RSY(55), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    if ARK_MENU then
        if not ARK_MENU:Set(SquadMenu) then
            if IsValid(SquadMenu) then SquadMenu:Remove() end
            SquadMenu = nil
            return
        end
    end

    SquadMenu.OnKeyCodePressed = function(self, key)
        if key == KEY_ESCAPE or key == KEY_K then
            if ARK_MENU then ARK_MENU:Close() else self:Close() end
        end
    end

    SquadMenu.OnClose = function()
        if ARK_MENU and ARK_MENU.Current == SquadMenu then ARK_MENU.Current = nil end
        SquadMenu = nil
    end

    local close = vgui.Create("DButton", SquadMenu)
    close:SetText("")
    close:SetCursor("hand")
    close:SetSize(RSY(34), RSY(34))
    close:SetPos(fw - RSY(34) - RSX(22), RSY(22))
    close._anim = 0
    local closeLerp = NewLerp()
    close.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, closeLerp(self._anim, CARD_BG, DANGER))

        local pad = RSY(11)
        surface.SetDrawColor(TEXT_WHITE)
        surface.DrawLine(pad, pad, w - pad, h - pad)
        surface.DrawLine(w - pad, pad, pad, h - pad)
    end
    close.DoClick = function()
        if ARK_MENU then ARK_MENU:Close() else SquadMenu:Close() end
    end

    local hasBottom = mySquadStatus.inSquad
    local pad = RSX(30)
    local top = RSY(98)
    local bottomH = hasBottom and RSY(58) or 0
    local gap = RSY(16)
    local bodyBottom = fh - pad - (hasBottom and (bottomH + gap) or 0)
    local bodyH = bodyBottom - top
    local sectionGap = RSY(16)
    -- En telepathie il n'y a personne a recruter : la liste des esprits relies
    -- prend toute la hauteur au lieu de laisser un demi-panneau vide.
    local membersH = mySquadStatus.telepathy and bodyH or ((bodyH - sectionGap) * 0.5)
    local nearbyH = bodyH - sectionGap - membersH

    local membersSection = BuildSection(SquadMenu, "Membres actuels")
    membersSection:SetPos(pad, top)
    membersSection:SetSize(fw - pad * 2, membersH)

    if #mySquadStatus.members == 0 then
        local empty = vgui.Create("DPanel", membersSection.scroll)
        empty:Dock(TOP)
        empty:SetTall(RSY(40))
        empty.Paint = function(self, w, h)
            draw.SimpleText("Aucun membre.", "SquadInviteText", w / 2, h / 2, TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    for _, memberData in ipairs(mySquadStatus.members) do
        local name = ARK_KnowList_ClientIsKnown(memberData.ply) and (memberData.name or "???") or "???"
        local opts = { ply = memberData.ply, name = name, isLeader = memberData.isLeader, clip = membersSection.scroll }

        -- Curseur de volume sur tous les coequipiers SAUF soi-meme : on ne
        -- s'entend pas parler, un reglage sur sa propre ligne n'aurait aucun
        -- effet et laisserait croire le contraire.
        opts.volume = IsValid(memberData.ply) and memberData.ply ~= localPly

        -- Le Yamanaka porte le lien : sa voix ne se baisse pas. Laisser le
        -- curseur permettrait de se couper de celui qui coordonne, ce qui vide
        -- la technique de son interet.
        if mySquadStatus.telepathy and memberData.isLeader then
            opts.volume = false
        end

        if mySquadStatus.isLeader and IsValid(memberData.ply) and memberData.ply ~= localPly then
            opts.action = {
                text = "Exclure", color = DANGER, hover = DANGER_HOVER,
                onClick = function()
                    net.Start("ARK_Escouade_Kick")
                    net.WriteEntity(memberData.ply)
                    net.SendToServer()
                    if ARK_MENU then ARK_MENU:Close() else SquadMenu:Close() end
                end,
            }
        end
        BuildPlayerRow(membersSection.scroll, opts)
    end

    -- Pas de recrutement en telepathie : le bloc entier est encadre plutot
    -- que saute, `goto` ne pouvant pas franchir des declarations de locales.
    if not mySquadStatus.telepathy then

        local nearbySection = BuildSection(SquadMenu, "Joueurs proches")
        nearbySection:SetPos(pad, top + membersH + sectionGap)
        nearbySection:SetSize(fw - pad * 2, nearbyH)

        local squadMemberPlys = {}
        for _, memberData in ipairs(mySquadStatus.members) do
            if IsValid(memberData.ply) then squadMemberPlys[memberData.ply] = true end
        end

        -- On ne recrute pas dans un lien telepathique : seul le Yamanaka relie, et
        -- il le fait depuis sa propre fenetre de selection.
        local canInvite = (not mySquadStatus.telepathy)
            and ((not mySquadStatus.inSquad) or mySquadStatus.isLeader)
        local nearbyCount = 0

        for _, ply in ipairs(GetNearbyPlayers()) do
            -- la liste est gardee 2 s : on redemande au moment d'afficher
            if ply ~= localPly and not squadMemberPlys[ply] and ARK_MenuPeutMontrer(ply) then
                nearbyCount = nearbyCount + 1
                local displayName = (KL_DisplayName and KL_DisplayName(LocalPlayer(), ply))
                    or ((ARK_KnowList_ClientIsKnown(ply) and ply:GetNWString("CharacterName", ply:Nick())) or "???")

                local opts = { ply = ply, name = displayName, isLeader = false, clip = nearbySection.scroll }
                if canInvite then
                    opts.action = {
                        text = "Inviter", color = ACCENT, hover = ACCENT_HOVER,
                        onClick = function()
                            if ARK_MenuPeutMontrer(ply) then
                                net.Start("ARK_Escouade_InvitePlayer")
                                net.WriteEntity(ply)
                                net.SendToServer()
                            else
                                ARK_SendNotification("Escouade", "Ce joueur est trop loin pour être invité.", "error", 5)
                            end
                            if ARK_MENU then ARK_MENU:Close() else SquadMenu:Close() end
                        end,
                    }
                end
                BuildPlayerRow(nearbySection.scroll, opts)
            end
        end

        if nearbyCount == 0 then
            local empty = vgui.Create("DPanel", nearbySection.scroll)
            empty:Dock(TOP)
            empty:SetTall(RSY(40))
            empty.Paint = function(self, w, h)
                draw.SimpleText("Aucun joueur à proximité.", "SquadInviteText", w / 2, h / 2, TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

    end
    if hasBottom then
        local label = mySquadStatus.isLeader and "Dissoudre l'escouade" or "Quitter l'escouade"
        local btn = MakeButton(SquadMenu, label, DANGER, DANGER_HOVER, "SquadBig")
        btn:SetPos(pad, fh - pad - bottomH)
        btn:SetSize(fw - pad * 2, bottomH)
        btn.DoClick = function()
            net.Start(mySquadStatus.isLeader and "ARK_Escouade_Dissolve" or "ARK_Escouade_Leave")
            net.SendToServer()
            if ARK_MENU then ARK_MENU:Close() else SquadMenu:Close() end
        end
    end
end

if not _G.SquadMembers then
    _G.SquadMembers = {}
end

-- Reclame l'etat de l'escouade au serveur.
--
-- Toute la diffusion etait a sens unique, et le serveur ne renvoie rien si la
-- composition n'a pas change : un client qui ratait une mise a jour restait sur
-- son ancien affichage indefiniment, sans aucun moyen de rattraper. C'est ce
-- qui laissait une escouade quittee affichee jusqu'a ce qu'on en rejoigne une
-- autre — la seule occasion ou le serveur reparlait au joueur.
local function DemanderEtatEscouade()
    net.Start("ARK_Escouade_Resync")
    net.SendToServer()
end

hook.Add("InitPostEntity", "ARK_Escouade_Resync", DemanderEtatEscouade)

-- Rechargement a chaud : le jeu tourne deja, InitPostEntity ne repassera pas.
if IsValid(LocalPlayer()) then
    timer.Simple(0.5, DemanderEtatEscouade)
end

-- Filet lent : couvre le paquet perdu en cours de partie, sans coup reseau
-- notable (un message vide toutes les 30 s).
timer.Create("ARK_Escouade_ResyncSafety", 30, 0, DemanderEtatEscouade)

net.Receive("ARK_Escouade_Update", function()
    local count = net.ReadUInt(4)
    _G.SquadMembers = {}

    for i = 1, count do
        local steamid = net.ReadString()
        local isLeader = net.ReadBool()
        local name = net.ReadString()
        local hp = net.ReadUInt(16)
        local maxHp = net.ReadUInt(16)
        local chakra = net.ReadUInt(16)
        local maxChakra = net.ReadUInt(16)

        local ply = player.GetBySteamID64(steamid)
        _G.SquadMembers[#_G.SquadMembers + 1] = {
            steamid   = steamid,
            ply       = IsValid(ply) and ply or nil,
            isLeader  = isLeader,
            name      = name,
            hp        = hp,
            maxHp     = maxHp,
            chakra    = chakra,
            maxChakra = maxChakra,
        }
    end

    for _, memberData in ipairs(_G.SquadMembers) do
        local ply = memberData.ply
        if IsValid(ply) and ply ~= LocalPlayer() then
            -- 19/12 : la fiche est rangee par EntIndex (cl_characters_ui.lua) ; avec l'entite en cle le test etait
            -- toujours vrai et chaque mise a jour d'escouade redemandait au serveur les visuels de tous les membres.
            if not _G.ArkPlayerModels or not _G.ArkPlayerModels[ply:EntIndex()] then
                net.Start("ARK_Escouade_RequestMemberVisuals")
                    net.WriteEntity(ply)
                net.SendToServer()
            end
        end
    end
end)

-- La bascule se fait ICI, et nulle part ailleurs : c'est le seul endroit qui
-- sait si la fenetre est encore a l'ecran. Le serveur ne fait que relayer
-- l'appui sur la touche.
net.Receive("ARK_Escouades_Open", function()
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then
        if IsValid(ArkHUD.SquadMenu) then ArkHUD.CloseSquadMenu() else OpenSquadMenu() end
        return
    end
    if IsValid(SquadMenu) then
        if ARK_MENU then ARK_MENU:Close() else SquadMenu:Close() end
    else
        OpenSquadMenu()
    end
end)

net.Receive("ARK_Escouades_Close", function()
    if ArkHUD then ArkHUD.CloseSquadMenu() end
    if ARK_MENU and IsValid(SquadMenu) then ARK_MENU:Close() elseif IsValid(SquadMenu) then SquadMenu:Close() end
end)

hook.Add("PostRenderVGUI", "ARK_Escouade_DrawMenuPreviews", function()
    if not _G.SquadMenuDrawQueue or #_G.SquadMenuDrawQueue == 0 then return end

    local max = math.min(#_G.SquadMenuDrawQueue, 16)
    for i = 1, max do
        local info = _G.SquadMenuDrawQueue[i]
        if info and IsValid(info.ply) then
            DrawHeadPreview(info.x, info.y, info.size, info.ply)
        end
    end

    table.Empty(_G.SquadMenuDrawQueue)
end)

