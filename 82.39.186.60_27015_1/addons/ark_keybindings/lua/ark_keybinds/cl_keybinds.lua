-- oink.industries
-- lua source: addons/ark_keybindings/lua/ark_keybinds/cl_keybinds.lua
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

    if not CLIENT then return end

    ARK_MENU = ARK_MENU or {}
    ARK_MENU.Locked = ARK_MENU.Locked or false

    function ARK_MENU:ConsumeEscape()
        if RealTime() < (self.EscapeConsumedUntil or 0) then return true end
        if hook.Run("ARK_EscapeCapture") == true then
            self.EscapeConsumedUntil=RealTime()+0.25
            return true
        end
        if ARK_PAPIER and IsValid(ARK_PAPIER.Active) then
            ARK_PAPIER.Active:Remove(); self.EscapeConsumedUntil=RealTime()+0.25; return true
        end
        if IsValid(self.Current) then
            self.EscapeConsumedUntil=RealTime()+0.25
            if not self.Locked then self:Close() end
            return true
        end
        return false
    end
    hook.Add("PlayerBindPress", "ARK_MENU_CaptureEscapeLogic", function(_,bind,pressed)
        if pressed and bind=="cancelselect" and ARK_MENU:ConsumeEscape() then return true end
    end)
    hook.Add("OnPauseMenuShow", "ARK_MENU_PreventPause", function()
        if ARK_MENU:ConsumeEscape() then return false end
    end)

    function ARK_MENU:IsAnyOpen()
        return IsValid(self.Current)
    end

    function ARK_MENU:Set(menuFrame, isLocked)

        if self.Locked and IsValid(self.Current) and self.Current ~= menuFrame then
            return false
        end

        local oldMenu = self.Current

        if IsValid(oldMenu) and oldMenu ~= menuFrame then
            if oldMenu.Close then
                oldMenu:Close()
            else
                oldMenu:Remove()
            end
        end

        self.Current = menuFrame
        if IsValid(menuFrame) then
            menuFrame.ArkMenuAction = menuFrame.ArkMenuAction or self.PendingAction
            menuFrame.IsClosing = nil
        end
        self.PendingAction = nil
        self.Locked = isLocked or false

        if IsValid(menuFrame) then

            if menuFrame.NoOpenFade then
                menuFrame:SetAlpha(255)
            else
                menuFrame:SetAlpha(0)
                menuFrame:AlphaTo(255, 0.3, 0)
            end

            if not menuFrame.ArkCloseWrapped then
            menuFrame.ArkCloseWrapped=true
            local originalClose = menuFrame.Close
            menuFrame.Close = function(self)
                if self.IsClosing then return end
                if originalClose then
                    originalClose(self)
                    if ARK_MENU.Current==self and (not IsValid(self) or not self:IsVisible()) then
                        ARK_MENU.Current=nil; ARK_MENU.Locked=false
                    end
                    if not IsValid(ARK_MENU.Current) then gui.EnableScreenClicker(false) end
                    return
                end

                self.IsClosing = true
                self:SetMouseInputEnabled(false)
                self:SetKeyboardInputEnabled(false)

                self:Stop()

                if self.NoCloseFade then
                    self:Remove()
                    if not IsValid(ARK_MENU.Current) or ARK_MENU.Current==self then gui.EnableScreenClicker(false) end
                    return
                end

                self:AlphaTo(0, 0.2, 0, function()
                    if IsValid(self) then
                        self:Remove()

                        if not IsValid(ARK_MENU.Current) then gui.EnableScreenClicker(false) end
                    end
                end)
            end

            local oldOnRemove = menuFrame.OnRemove
            menuFrame.OnRemove = function(pnl)
                if ARK_MENU.Current == pnl then
                    ARK_MENU.Current = nil
                    ARK_MENU.Locked = false

                    gui.EnableScreenClicker(false)
                end
                if oldOnRemove then oldOnRemove(pnl) end
                if not IsValid(ARK_MENU.Current) then gui.EnableScreenClicker(false) end
            end
            end
            -- MakePopup fournit deja le curseur du panneau. Le screen clicker
            -- global reste actif apres certains ecrans de connexion : ne pas le posseder.
            gui.EnableScreenClicker(false)
        end

        return true
    end

    function ARK_MENU:Close()
        if IsValid(self.Current) then

            self.Current:Close()
        end

    end

    local scale = ScrH() / 1080
    local function RSX(v) return v * scale end
    local function RSY(v) return v * scale end

    hook.Add("OnScreenSizeChanged", "ARK_MENU_AutoCleanup", function()
        scale = ScrH() / 1080
        if not IsValid(ARK_MENU.Current) then
            ARK_MENU.Current = nil
        end
    end)

    local KeybindMenu

    local function IsKeybindMenuOpen()
        return IsValid(KeybindMenu) or (ArkHUD and IsValid(ArkHUD.BindMenu))
    end
    -- lu par le guide des menus de l'accueil (ark_accueil) : le menu des touches est-il ouvert ?
    ARK_MENU.TouchesOuvert = IsKeybindMenuOpen

    local RNDX        = include("rndx.lua")
    local RNDX_Draw   = RNDX.Draw
    local RNDX_Shadow = RNDX.DrawShadows
    local RNDX_NO_BL  = RNDX.NO_BL
    local RNDX_NO_BR  = RNDX.NO_BR
    local RNDX_NO_TR  = RNDX.NO_TR

    local PANEL_BG     = Color(15, 22, 30)
    local CARD_BG      = Color(26, 37, 49)
    local CARD_HOVER   = Color(34, 48, 63)
    local HEAD_BG      = Color(12, 18, 25)
    local ACCENT       = Color(64, 142, 224)
    local ACCENT_HOVER = Color(92, 168, 245)
    local ACCENT_DIM   = Color(64, 142, 224, 55)
    local TEXT_WHITE   = Color(232, 239, 248)
    local TEXT_GRAY    = Color(150, 165, 182)
    local GOLD         = Color(255, 199, 88)
    local DANGER       = Color(214, 76, 76)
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
        surface.CreateFont("Ark.Keybind.Title", { font = "Poppins SemiBold", size = RSY(26), weight = 600, antialias = true })
        surface.CreateFont("Ark.Keybind.Sub",   { font = "Poppins",          size = RSY(14), weight = 500, antialias = true })
        surface.CreateFont("Ark.Keybind.Label", { font = "Poppins SemiBold", size = RSY(16), weight = 500, antialias = true })
        surface.CreateFont("Ark.Keybind.Key",   { font = "Poppins SemiBold", size = RSY(14), weight = 600, antialias = true })
        surface.CreateFont("Ark.Keybind.Save",  { font = "Poppins SemiBold", size = RSY(18), weight = 600, antialias = true })
    end
    RefreshFonts()

    hook.Add("OnScreenSizeChanged", "ARK_Keybind_RefreshFonts", function()
        scale = ScrH() / 1080
        RefreshFonts()
    end)

    function OpenKeybindingsMenu()
        if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then
            ArkHUD.OpenBindMenu()
            return
        end
        if ARK_MENU:IsAnyOpen() then return end
        if IsValid(KeybindMenu) then return end

        local tempBinds = table.Copy(Ark_PlayerKeybinds)

        local function getTempKey(actionId)
            if tempBinds[actionId] then
                return tempBinds[actionId]
            end
            for _, bindInfo in ipairs(ARK_KEYBINDINGS.Binds) do
                if bindInfo.id == actionId then
                    return bindInfo.default
                end
            end
            return nil
        end

        -- ===== Doublons de touches (meme regle que le menu du HUD) =====
        -- Deux actions ne partagent une touche que si elles ont la meme touche
        -- PAR DEFAUT (E et G sont partagees a dessein, par contexte). Sinon la
        -- touche est refusee et les deux lignes passent en rouge.
        local isSuperAdmin = LocalPlayer():IsSuperAdmin()
        local function shown(bindInfo)
            -- une touche masquee (visible) ne bloque rien, comme dans le menu du HUD
            if bindInfo.visible and not bindInfo.visible() then return false end
            return not (bindInfo.superadmin and not isSuperAdmin)
        end
        local function compatible(a, b)
            local da = string.lower(a.default or "")
            return da ~= "" and da == string.lower(b.default or "")
        end
        -- L'action (autre que `self`) qui tient deja `keyName`, ou nil.
        local function findHolder(self, keyName)
            keyName = string.lower(keyName or "")
            if keyName == "" then return nil end
            for _, other in ipairs(ARK_KEYBINDINGS.Binds) do
                if other ~= self and shown(other) and not compatible(self, other)
                   and string.lower(getTempKey(other.id) or "") == keyName then
                    return other
                end
            end
            return nil
        end
        local keyButtons = {}
        local function recomputeConflicts()
            for _, bindInfo in ipairs(ARK_KEYBINDINGS.Binds) do
                local btn = keyButtons[bindInfo.id]
                if btn then btn.conflict = findHolder(bindInfo, getTempKey(bindInfo.id)) ~= nil end
            end
        end

        local fw, fh = RSX(470), RSY(660)

        KeybindMenu = vgui.Create("DFrame")
        KeybindMenu:SetSize(fw, fh)
        KeybindMenu:Center()
        KeybindMenu:SetTitle("")
        KeybindMenu:ShowCloseButton(false)
        KeybindMenu:SetDraggable(false)
        KeybindMenu:MakePopup()
        KeybindMenu._anim = 0

        if not ARK_MENU:Set(KeybindMenu) then
            if IsValid(KeybindMenu) then KeybindMenu:Close() end
            KeybindMenu = nil
            return
        end

        local headH = RSY(72)

        KeybindMenu.Paint = function(self, w, h)
            self._anim = Lerp(FrameTime() * 10, self._anim, 1)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime or SysTime())
            RNDX_Shadow(16, 0, 0, w, h, Color(0, 0, 0, 235 * self._anim), 32, 48)
            RNDX_Draw(16, 0, 0, w, h, PANEL_BG)

            RNDX_Draw(16, 0, 0, w, headH, ACCENT_DIM, RNDX_NO_BL + RNDX_NO_BR)
            surface.SetDrawColor(ACCENT)
            surface.DrawRect(0, headH - 2, w, 2)

            draw.SimpleText("Menu des Binds", "Ark.Keybind.Title", RSX(24), headH / 2 - RSY(11), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Cliquez sur une touche pour la modifier", "Ark.Keybind.Sub", RSX(25), headH / 2 + RSY(12), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local close = vgui.Create("DButton", KeybindMenu)
        close:SetText("")
        close:SetCursor("hand")
        close:SetSize(RSY(32), RSY(32))
        close:SetPos(fw - RSY(32) - RSX(18), (headH - RSY(32)) / 2)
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
            if ARK_MENU then ARK_MENU:Close() else KeybindMenu:Close() end
        end

        local saveH = RSY(54)
        local pad = RSX(18)

        local scrollPanel = vgui.Create("DScrollPanel", KeybindMenu)
        scrollPanel:SetPos(pad, headH + RSY(12))
        scrollPanel:SetSize(fw - pad * 2, fh - headH - saveH - RSY(40))

        local sbar = scrollPanel:GetVBar()
        sbar:SetWide(RSX(5))
        sbar:SetHideButtons(true)
        sbar.Paint = nil
        sbar.btnGrip.Paint = function(self, w, h)
            RNDX_Draw(4, 0, 0, w, h, self:IsHovered() and ACCENT or BORDER)
        end

        for _, bindInfo in ipairs(ARK_KEYBINDINGS.Binds) do

            if bindInfo.superadmin and not LocalPlayer():IsSuperAdmin() then continue end
            -- une touche reservee (un clan...) ne se montre qu'a qui peut s'en servir
            if bindInfo.visible and not bindInfo.visible() then continue end

            local currentKey = getTempKey(bindInfo.id)

            local row = vgui.Create("DPanel", scrollPanel)
            row:Dock(TOP)
            row:DockMargin(0, 0, RSX(6), RSY(8))
            row:SetTall(RSY(52))
            row._anim = 0
            local rowLerp = NewLerp()

            row.Paint = function(self, w, h)
                local hovered = self:IsHovered() or (self.keyBtn and self.keyBtn:IsHovered()) or (self.resetBtn and self.resetBtn:IsHovered())
                self._anim = Lerp(FrameTime() * 12, self._anim, hovered and 1 or 0)
                RNDX_Draw(10, 0, 0, w, h, rowLerp(self._anim, CARD_BG, CARD_HOVER))
                RNDX_Draw(10, 0, 0, RSX(3), h, ACCENT, RNDX_NO_TR + RNDX_NO_BR)
                local kb = self.keyBtn
                local red = kb and (kb.conflict or (kb.flashUntil or 0) > CurTime())
                draw.SimpleText(bindInfo.name, "Ark.Keybind.Label", RSX(18), h / 2, red and DANGER or TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            local resetButton = vgui.Create("DButton", row)
            resetButton:Dock(RIGHT)
            resetButton:DockMargin(RSX(8), RSY(12), RSX(2), RSY(12))
            resetButton:SetWide(RSY(28))
            resetButton:SetText("")
            resetButton:SetCursor("hand")
            resetButton:SetTooltip("Réinitialiser à la touche par défaut (" .. string.upper(bindInfo.default or "?") .. ")")
            resetButton._anim = 0
            local resetLerp = NewLerp()
            resetButton.Paint = function(self, w, h)
                self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
                RNDX_Draw(6, 0, 0, w, h, resetLerp(self._anim, HEAD_BG, ACCENT))
                draw.SimpleText("R", "Ark.Keybind.Key", w / 2, h / 2, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            row.resetBtn = resetButton

            local keyButton = vgui.Create("DButton", row)
            keyButton:Dock(RIGHT)
            keyButton:DockMargin(0, RSY(12), 0, RSY(12))
            keyButton:SetWide(RSX(104))
            keyButton:SetText("")
            keyButton:SetCursor("hand")
            keyButton.CustomLabel = string.upper(currentKey or "Aucune")
            keyButton.waiting = false
            keyButton._anim = 0
            local keyLerp = NewLerp()
            keyButtons[bindInfo.id] = keyButton

            keyButton.Paint = function(self, w, h)
                self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
                local red = self.conflict or (self.flashUntil or 0) > CurTime()
                RNDX_Draw(6, 0, 0, w, h, keyLerp(self._anim, HEAD_BG, ACCENT_DIM))
                RNDX.DrawOutlined(6, 0, 0, w, h, red and DANGER or (self.waiting and GOLD or BORDER), red and 2 or 1)
                draw.SimpleText(self.CustomLabel, "Ark.Keybind.Key", w / 2, h / 2, red and DANGER or (self.waiting and GOLD or TEXT_WHITE), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            row.keyBtn = keyButton

            local waitingForKey = false
            keyButton.DoClick = function(self)
                if waitingForKey then return end
                waitingForKey = true
                self.waiting = true
                self.CustomLabel = "Appuyez..."

                local oldPressed = {}
                for i = 1, 160 do
                    if input.IsButtonDown(i) then
                        oldPressed[i] = true
                    end
                end

                self.Think = function(btn)
                    for i = 1, 160 do
                        -- Le clic gauche sert a l'interface, jamais de raccourci.
                        if i ~= MOUSE_LEFT and input.IsButtonDown(i) and not oldPressed[i] then
                            local keyName = input.GetKeyName(i)
                            if keyName then
                                local holder = findHolder(bindInfo, keyName)
                                if holder then
                                    -- Refus : la touche reste a son detenteur, les deux
                                    -- lignes passent en rouge le temps de le voir.
                                    local flashUntil = CurTime() + 1.2
                                    btn.flashUntil = flashUntil
                                    local hb = keyButtons[holder.id]
                                    if hb then hb.flashUntil = flashUntil end
                                    btn.CustomLabel = string.upper(getTempKey(bindInfo.id) or "Aucune")
                                    btn:SetTooltip("Touche déjà utilisée par : " .. holder.name)
                                    surface.PlaySound("buttons/button10.wav")
                                else
                                    tempBinds[bindInfo.id] = keyName
                                    btn.CustomLabel = string.upper(keyName)
                                    btn:SetTooltip(nil)
                                    recomputeConflicts()
                                end
                                btn.waiting = false
                                waitingForKey = false
                                btn.Think = nil
                                break
                            end
                        end
                    end
                end
            end

            resetButton.DoClick = function()
                tempBinds[bindInfo.id] = bindInfo.default
                keyButton.CustomLabel = string.upper(bindInfo.default or "Aucune")
                keyButton.waiting = false
                waitingForKey = false
                recomputeConflicts()
            end

        end
        recomputeConflicts()

        local saveButton = vgui.Create("DButton", KeybindMenu)
        saveButton:SetPos(pad, fh - saveH - RSY(16))
        saveButton:SetSize(fw - pad * 2, saveH)
        saveButton:SetText("")
        saveButton:SetCursor("hand")
        saveButton._anim = 0
        local saveLerp = NewLerp()
        saveButton.Paint = function(self, w, h)
            self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
            RNDX_Draw(10, 0, 0, w, h, saveLerp(self._anim, ACCENT, ACCENT_HOVER))
            draw.SimpleText("ENREGISTRER ET FERMER", "Ark.Keybind.Save", w / 2, h / 2, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        saveButton.DoClick = function()
            for id, key in pairs(tempBinds) do
                if Ark_PlayerKeybinds[id] ~= key then
                    Ark_SaveKeyForAction(id, key)
                end
            end
            Ark_PlayerKeybinds = tempBinds
            ARK_KEYBINDINGS.RebuildKeyCache()
            KeybindMenu:Close()
            if ARK_MENU.Current == KeybindMenu then
                ARK_MENU.Current = nil
            end
        end
    end

    concommand.Add("ark_open_keybindings", function()
        OpenKeybindingsMenu()
    end)

    concommand.Add("ark_force_open_keybindings", function()
        if ARK_MENU:IsAnyOpen() then
            ARK_MENU:Close()
        end
        if IsValid(KeybindMenu) then
            KeybindMenu:Close()
            KeybindMenu = nil
        end
        timer.Simple(0.3, function()
            OpenKeybindingsMenu()
        end)
    end)

    ARK_KEYBINDINGS = ARK_KEYBINDINGS or {}
    ARK_KEYBINDINGS.Binds = {
        {
            id = "character_menu",
            name = "Ouvrir le menu personnage",
            default = "f2",
            bypass_focus = true,
            func = function()
                if IsValid(_G.ARK_CharacterSelectMenu) then
                    _G.ARK_CharacterSelectMenu:Remove()
                    _G.ARK_IsManualCharacterOpen = false
                    _G.ARK_CharacterMenu_ManualAttempt = false
                    return
                end

                local lp = LocalPlayer()
                if IsValid(lp) and (lp:GetNWBool("Ark_KO", false) or not lp:Alive()) then
                    return
                end

                _G.ARK_CharacterMenu_ManualAttempt = true
                _G.ARK_IsManualCharacterOpen = true
                net.Start("Ark_RequestCharacterMenu")
                net.SendToServer()
            end
        },
        {
            id = "combat_menu",
            name = "Ouvrir/Fermer le menu de combat",
            default = "f3",
            bypass_focus = true,
            -- Ouverture directe, sans aller-retour serveur (ark_combat, cl_combat_menu.lua, 06/12/2026).
            func = function()
                if ARK_COMBAT and ARK_COMBAT.ToggleMenu then ARK_COMBAT.ToggleMenu() return end
                net.Start("Ark_ToggleCombatMenu")
                net.SendToServer()
            end
        },
        {
            id = "camera_switch",
            name = "Changer le style de caméra",
            default = "f1",
            cmd = "ark_switch_camera"
        },
        {
            id = "cinema_mode",
            name = "Activer/Désactiver le mode cinéma",
            default = "f6",
            cmd = "ark_toggle_cinema"
        },
        {
            id = "inventory_toggle",
            name = "Ouvrir/Fermer l'inventaire",
            -- L'INVENTAIRE PASSE SUR I, ET F4 VA AUX ARBRES. Chaque ecran a
            -- desormais sa touche : le sac sur la lettre qu'on lui donne
            -- partout ailleurs, et le menu Personnage sur la touche que les
            -- joueurs connaissaient deja pour ces onglets-la.
            default = "i",
            bypass_focus = true,
            func = function()
                -- Le nouvel ecran ne pose PAS ArkInventory.frame : ce test seul
                -- etait toujours faux, et la touche ne savait plus que ouvrir.
                -- On lui demande son propre etat quand il est monte.
                local ouvert = (ARK_INV and ARK_INV.Ouvert and ARK_INV.Ouvert())
                    or IsValid(ArkInventory and ArkInventory.frame)

                if ouvert then
                    if ArkInventory and ArkInventory.CloseMenu then
                        ArkInventory.CloseMenu()
                    end
                else
                    if ArkInventory and ArkInventory.OpenMenu then
                        ArkInventory.OpenMenu()
                    end
                end
            end
        },
        {
            id = "hdv_toggle",
            name = "Ouvrir/Fermer l'hôtel des ventes",
            default = "f8",
            bypass_focus = true,
            func = function() if ArkHDV and ArkHDV.Toggle then ArkHDV.Toggle() end end
        },
        {
            id = "ost_menu",
            name = "Ouvrir/Fermer le menu OST",
            default = "f7",
            bypass_focus = true,
            net = "Ark_ToggleOSTMenu"
        },
        {
            id = "voice_mode_switch",
            name = "Changer le mode vocal",
            default = "f9",
            func = function()
                if ARK_VOICE_PredictSwitch then
                    ARK_VOICE_PredictSwitch()
                else
                    net.Start("ARK_VOICE_ChangeMode")
                    net.SendToServer()
                end
            end
        },
        {
            id = "squad_menu",
            name = "Ouvrir/Fermer le menu d'escouade",
            default = "k",
            bypass_focus = true,
            net = "Ark_ToggleSquadMenu"
        },
        {
            -- LE PING D'ESCOUADE SE REGLE ICI (Slayn, 02/12/2026). Le ping lit lui-meme sa touche
            -- (ark_escouade/cl_escouade_ping.lua : un appui = un marqueur, rien pendant qu'on ecrit, et la molette
            -- garde son clic court pour Meiyun & Meiyin). Ni net, ni func, ni cmd : le gestionnaire plus bas ne fait
            -- rien de cette entree.
            id = "escouade_ping",
            name = "Ping d'escouade (marquer un point)",
            default = "mouse3",
        },
        {
            id = "keybindings_menu",
            name = "Ouvrir le menu des touches",
            default = "n",
            bypass_focus = true,
            func = OpenKeybindingsMenu
        },
        {
        id = "missive_menu",
        name = "Ouvrir/Fermer le menu des missives",
        default = "j",
        bypass_focus = true,
        cmd = "ark_open_missive"
        },
        {
        id = "blocnotes",
        name = "Bloc-notes (ouvrir, épingler, reprendre)",
        default = "",
        bypass_focus = true,
        cmd = "ark_blocnotes"
        },
        -- Le cahier ninja (ark_cahier) : montré aux seuls joueurs à qui il est ouvert. Pas de touche par défaut.
        {
        id = "cahier_ninja",
        name = "Cahier ninja (ouvrir, fermer)",
        default = "",
        bypass_focus = true,
        visible = function() return ARK_CAHIER ~= nil and ARK_CAHIER.OuvertA ~= nil and ARK_CAHIER.OuvertA(LocalPlayer()) end,
        func = function() if ARK_CAHIER and ARK_CAHIER.Basculer then ARK_CAHIER.Basculer() end end
        },
        {
        id = "se_presenter",
        name = "Se présenter",
        default = "o",
        cmd = "ark_presenter"
        },
        -- Outil de tournage (ark_tournage, 15/11/2026) : montree aux seuls groupes autorises
        -- (ArkCam.Groupes). Le serveur reverifie le groupe a chaque message.
        {
            id = "arkcam_menu",
            name = "Outil de tournage",
            default = "f10",
            cmd = "arkcam_menu",
            visible = function() return ArkCam ~= nil and ArkCam.Permis ~= nil and ArkCam.Permis() end
        },
        -- Parade parfaite du combat ark_toshi (une lame, Kenjutsu Expert, taijutsu expert, poings), 16/11/2026 ;
        -- 22/11/2026 : F = une parade parfaite a l'appui (plus de garde tenue). Lue par ark_toshi
        -- (cl_ark_toshi_combat.lua), pas de func ici. F par defaut : en combat, la lampe est bloquee, et les
        -- autres F (marque Aburame, Faucheuse, scorpion monte) passent avant la parade le temps ou ils sont actifs.
        {
            id = "toshi_garde",
            name = "Parade parfaite (combat)",
            default = "f",
            visible = function()
                return Ark_Toshi ~= nil and Ark_Toshi.GardeDisponible ~= nil and Ark_Toshi.GardeDisponible(LocalPlayer())
            end
        },
        {
            id = "toggle_combat_mode",
            name = "Activer/Désactiver le mode combat",
            default = "b",
            func = function()

                local now = CurTime()
                ARK_KEYBINDINGS._lastCombatToggle = ARK_KEYBINDINGS._lastCombatToggle or 0
                if (now - ARK_KEYBINDINGS._lastCombatToggle) < 0.3 then return end
                ARK_KEYBINDINGS._lastCombatToggle = now

                local lp = LocalPlayer()
                if IsValid(lp)
                    and not _G.ARK_COMBAT_MODE_ACTIVE
                    and lp:GetNWBool("Ark_InClosedTrainingZone", false) then
                    chat.AddText(Color(255, 150, 50),
                        "[Arkaïa] Le terrain d'entraînement est actuellement FERMÉ. Il rouvrira plus tard — profitez-en pour faire du RP !")
                    return
                end

                _G.ARK_COMBAT_MODE_ACTIVE = not _G.ARK_COMBAT_MODE_ACTIVE
                net.Start("ARK_ToggleCombatMode")
                    net.WriteBool(_G.ARK_COMBAT_MODE_ACTIVE == true)
                net.SendToServer()
            end
        },
        {
            id = "police_cuffs",
            name = "Keisatsu : sortir / ranger les menottes",
            default = "c",
            func = function()
                -- Sans effet pour un civil : le serveur revérifie le rang.
                if not (ARK_POLICE and ARK_POLICE.IsOfficer and ARK_POLICE.IsOfficer(LocalPlayer())) then return end
                net.Start("ArkPolice_ToggleCuffs")
                net.SendToServer()
            end
        },
        {
            id = "combat_switch_bar",
            name = "Changer de barre de combat",
            default = "a",
            -- Une seule barre tant que ark_barre2 vaut 0 (ark_combat, sh_combat_barre2.lua) : rien a changer.
            visible = function() return not ARK_BARRE2 or ARK_BARRE2.Active() end,
            func = function()
                if not LocalPlayer():GetNWBool("InCombatMode", false) then return end
                if ARK_COMBAT and ARK_COMBAT.SwitchBar then
                    ARK_COMBAT.SwitchBar()
                end
            end
        },
        -- 22/11/2026 : « Parade (melee) » (melee_parade, molette) retiree avec la parade de melee : la parade est
        -- celle d'ark_toshi sur toshi_garde (F).
        {
            id = "combat_slot_1",
            name = "Slot de combat 1",
            default = "1",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 1) end
        },
        {
            id = "combat_slot_2",
            name = "Slot de combat 2",
            default = "2",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 2) end
        },
        {
            id = "combat_slot_3",
            name = "Slot de combat 3",
            default = "3",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 3) end
        },
        {
            id = "combat_slot_4",
            name = "Slot de combat 4",
            default = "4",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 4) end
        },
        {
            id = "combat_slot_5",
            name = "Slot de combat 5",
            default = "5",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 5) end
        },
        {
            id = "combat_slot_6",
            name = "Slot de combat 6",
            default = "6",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 6) end
        },
        -- Les deux slots medicaux (personnel de l'hopital) : slots 13 et 14,
        -- quelle que soit la barre active (ark_combat, sh_combat_slots_medicaux).
        {
            id = "combat_slot_medical_1",
            name = "Slot médical 1 (hôpital)",
            default = "7",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 13) end
        },
        {
            id = "combat_slot_medical_2",
            name = "Slot médical 2 (hôpital)",
            default = "8",
            func = function() hook.Run("ArkCombat_SelectJutsuSlot", 14) end
        },
        {
            id = "chakra_charge",
            name = "Recharger Chakra",
            default = "r"
        },
        {
            id = "toggle_kenjutsu",
            name = "Activer/Désactiver Kenjutsu",
            default = "l",
            net = "ARK_ToggleKenjutsu"
        },
        -- PLUS D'AIDE DES TOUCHES SUR P : l'ancien panneau texte du coin
        -- (liste F1/F2/... figee dans ark_hudcorner) a ete retire avec sa
        -- touche. Le menu des touches (N) est la seule reference.
        {
            id = "sword_special",
            name = "Coup spécial (Kenjutsu)",
            default = "e",
            func = function()
                local lp = LocalPlayer()
                if not IsValid(lp) then return end
                if not lp:GetNWBool("InKenjutsu", false) then return end
                -- une technique qui attend cet appui passe en premier (sh_ark_touche_e.lua) ; le serveur refuse deja les autres
                if ARK_ToucheEPrise and ARK_ToucheEPrise(lp) then return end
                net.Start("ARK_SwordSpecial")
                net.SendToServer()
            end
        },
        -- Chastiefol (23/11/2026) : la lance passe sous les pieds et emporte son porteur dans les airs (comme dans
        -- 7DS) ; la touche a nouveau pour en descendre. F comme les autres montures (scorpion) : la parade parfaite
        -- lui laisse la main tant que la Chastiefol est en main (cl_ark_toshi_combat.lua, ClavierPris).
        {
            id = "chastiefol_monter",
            name = "Monter sur la Chastiefol / en descendre",
            default = "f",
            visible = function()
                local lp = LocalPlayer()
                local w = IsValid(lp) and lp:GetActiveWeapon()
                return IsValid(w) and w:GetClass() == "ark_swep_chastiefol"
            end,
            func = function()
                local lp = LocalPlayer()
                if not IsValid(lp) or not lp:GetNWBool("InKenjutsu", false) then return end
                local w = lp:GetActiveWeapon()
                if not IsValid(w) or w:GetClass() ~= "ark_swep_chastiefol" then return end
                net.Start("ArkChastiefol_Monter")
                net.SendToServer()
            end
        },
        -- Chastiefol (26/11/2026, demande de Polio) : s'allonger sur la lance couchee pres du sol, sans limite de temps
        -- (fonction RP) ; la touche a nouveau, un deplacement, un saut ou un clic le relevent (kenjutsu/chastiefol).
        -- P : libre (aucune autre touche du jeu, ni du menu ni codee en dur).
        {
            id = "chastiefol_repos",
            name = "Se reposer sur la Chastiefol (RP) / se relever",
            default = "p",
            visible = function()
                local lp = LocalPlayer()
                local w = IsValid(lp) and lp:GetActiveWeapon()
                return IsValid(w) and w:GetClass() == "ark_swep_chastiefol"
            end,
            func = function()
                local lp = LocalPlayer()
                if not IsValid(lp) or not lp:GetNWBool("InKenjutsu", false) then return end
                local w = lp:GetActiveWeapon()
                if not IsValid(w) or w:GetClass() ~= "ark_swep_chastiefol" then return end
                net.Start("ArkChastiefol_Repos")
                net.SendToServer()
            end
        },
        {
            id = "toggle_boutique",
            name = "Ouvrir la boutique de gemmes",
            default = "h",
            bypass_focus = true,
            cmd = "ark_boutique_open"
        },
        {
            id = "radio_mute_reception",
            name = "Couper/Activer réception radio",
            default = "-",
            func = function() if _G.ARK_ToggleRadioReception then _G.ARK_ToggleRadioReception() end end
        },
        {
            id = "radio_mute_emission",
            name = "Couper/Activer émission radio",
            default = "=",
            func = function() if _G.ARK_ToggleRadioEmission then _G.ARK_ToggleRadioEmission() end end
        },
        -- PAS D'ENTREE « anim_menu » : ELLE N'A JAMAIS RIEN OUVERT.
        --
        -- Elle etait liee a G et lancait `ark_animations`, une commande qu'aucun
        -- fichier du depot n'a jamais enregistree (l'historique git remonte au
        -- premier commit sans la trouver). Chaque appui crachait « Unknown
        -- command » et le joueur voyait une touche « menu d'animations » qui ne
        -- faisait rien, quelle que soit la touche choisie. Le seul menu
        -- d'animations du serveur est la roue d'emotes RP : c'est l'entree
        -- `emote_menu` ci-dessous, qui porte maintenant les deux noms.
        {
            id = "throw_kunai",
            name = "Lancer un kunai",
            default = "g",
            func = function()
                local lp = LocalPlayer()
                if not IsValid(lp) then return end
                if not lp:GetNWBool("InCombatMode", false) then return end
                if lp:GetNWBool("IsStunned", false) then return end
                -- G partage avec carry_drop : si on porte quelqu'un, G lache (pas de kunai).
                if lp.IsCarrying and lp:IsCarrying() then return end

                local now = CurTime()
                ARK_KEYBINDINGS._lastKunaiThrow = ARK_KEYBINDINGS._lastKunaiThrow or 0
                if (now - ARK_KEYBINDINGS._lastKunaiThrow) < 1 then return end
                ARK_KEYBINDINGS._lastKunaiThrow = now

                net.Start("ARK_KunaiLaunch")
                net.SendToServer()
            end
        },
        -- E par defaut, comme les autres actions de E (pupille, coup special,
        -- retour au clone) : elles sont exclusives par contexte. Ne fait rien
        -- hors de portee d'un de SES kunais Hiraishin vise.
        {
            id = "hiraishin_recuperer",
            name = "Récupérer son kunai Hiraishin",
            default = "e",
            func = function()
                if ARK_Hiraishin_Recuperer then ARK_Hiraishin_Recuperer() end
            end
        },
        {
            id = "anim_stop",
            name = "Arrêter l'animation",
            default = "x",
            cmd = "ark_stopanim"
        },
        {
            id = "emote_menu",
            name = "Ouvrir le menu d'animations (emotes RP)",
            default = "m",
            func = function()
                local lp = LocalPlayer()
                if not IsValid(lp) then return end
                -- Pas de roue d'animations par-dessus un combat.
                if lp:GetNWBool("InCombatMode", false) then return end
                RunConsoleCommand("ark_emote_menu_open")
            end
        },
        {
            -- Sans touche au départ : le joueur la choisit. Même action que « Changer de coupe » du menu des emotes.
            id = "coupe_changer",
            name = "Changer de coupe de cheveux",
            default = "",
            net = "ARK_Coupe_Changer"
        },
        {
            id = "emote_stop",
            name = "Arrêter l'emote RP en cours",
            default = ",",
            cmd = "ark_emote_stop"
        },
        -- PAS DE TOUCHE POUR LE MENU D'EQUILIBRAGE : IL N'EXISTE PAS.
        --
        -- Cette entree etait liee a F10 et lancait `ark_equilibrage` — une
        -- commande qu'aucun fichier du depot n'enregistre. `ARK_EQ` n'est que la
        -- couche de donnees (sh_equilibrage.lua) ; il n'y a pas d'ecran au bout.
        -- Chaque appui sur F10 crachait donc « Unknown command » dans la console.
        -- On remettra la touche le jour ou le panneau existera.
        {
            id = "carry_drop",
            name = "Lâcher la personne portée sur le dos",
            default = "g",
            net = "Ark_Carry_DropCarried"
        },
        {
            id = "pupille_special",
            name = "Action spéciale de la pupille (Sharingan, Byakugan, Soryugan...)",
            default = "e",
        },
        -- Le regard quitte le corps et traverse les murs (Byakugan, Tenseigan).
        -- Sans effet pupille fermee : T n'appartient a rien d'autre par defaut.
        {
            id = "hyuga_regard",
            name = "Projeter le regard (Byakugan, Tenseigan)",
            default = "t",
            func = function()
                if ARK_HyugaRegard_Basculer then ARK_HyugaRegard_Basculer() end
            end
        },
        -- Insecte espion (clan Aburame) : la mouche se pose sur la cible visee et la marque. Montree aux seuls
        -- membres du clan (visible) ; sans mouche en vol, la touche ne fait rien.
        {
            id = "aburame_marquer",
            name = "Insecte espion : se poser et marquer (Aburame)",
            default = "f",
            visible = function()
                local lp = LocalPlayer()
                return IsValid(lp) and lp:GetNWString("Ark_Clan", "") == "Aburame"
            end,
            func = function()
                if not (ARK_ABURAME_MOUCHARD_ACTIF and ARK_ABURAME_MOUCHARD_ACTIF()) then return end
                net.Start("ArkAburame_Marquer")
                net.SendToServer()
            end
        },
        -- Colonie parasite (clan Aburame) : enlever d'un coup les kikaichu poses sur soi (hors combat) ; chez un
        -- Aburame qui n'en porte pas, rappeler tous les siens. Montree aux infestes et aux Aburame. R par defaut
        -- (Slayn, 15/11/2026) : U ouvre le chat d'equipe de GMod, la touche ne partait pas.
        {
            id = "aburame_purger",
            name = "Kikaichu : enlever ceux sur soi, ou rappeler les siens (colonie parasite)",
            default = "r",
            visible = function()
                if ARK_ABURAME and ARK_ABURAME.ToucheKikaichu then return ARK_ABURAME.ToucheKikaichu() end
                return ARK_ABURAME ~= nil and ARK_ABURAME.Infeste ~= nil and ARK_ABURAME.Infeste()
            end,
            func = function()
                if ARK_ABURAME and ARK_ABURAME.DemanderPurge then ARK_ABURAME.DemanderPurge() end
            end
        },
        {
            id = "clone_return",
            name = "Revenir au clone (Multi Clonage)",
            default = "e",
            func = function()
                local lp = LocalPlayer()
                if not IsValid(lp) then return end
                if lp:GetNWFloat("Ark_MC_DistRatio", -1) < 0 then return end
                net.Start("Ark_MultiClonage_Return")
                net.SendToServer()
            end
        },

    }

    Ark_PlayerKeybinds = Ark_PlayerKeybinds or {}

    timer.Simple(0, function()
        sql.Query("CREATE TABLE IF NOT EXISTS ark_keybindings (id TEXT PRIMARY KEY, key TEXT)")

        local savedBinds = sql.Query("SELECT id, key FROM ark_keybindings")
        local repares = {}
        if savedBinds then
            for _, row in ipairs(savedBinds) do
                -- LE CLIC GAUCHE N'EST JAMAIS UN RACCOURCI. Lie a un menu, chaque
                -- clic l'ouvrait, et fermait au passage le menu des touches avant
                -- qu'on puisse le changer : le joueur restait coince (9 octobre
                -- 2026, « je mets F3, ca me remet S.1 »). L'action revient a sa
                -- touche par defaut.
                if string.lower(tostring(row.key or "")) == "mouse1" then
                    sql.Query("DELETE FROM ark_keybindings WHERE id = " .. sql.SQLStr(row.id))
                    repares[#repares + 1] = row.id
                else
                    Ark_PlayerKeybinds[row.id] = row.key
                end
            end
        end
        -- Les touches lues, le cache des codes doit les voir (il a pu etre
        -- construit avant, sur les touches par defaut).
        hook.Run("ARK_KeybindsChanged")
        if #repares > 0 then
            local noms = {}
            for _, id in ipairs(repares) do
                local nom = id
                for _, b in ipairs(ARK_KEYBINDINGS.Binds or {}) do if b.id == id then nom = b.name or id break end end
                noms[#noms + 1] = "« " .. nom .. " »"
            end
            chat.AddText(Color(255, 195, 0), "[Touches] ", Color(230, 230, 230),
                "Le clic gauche ne peut pas servir de raccourci : " .. table.concat(noms, ", ")
                .. (#noms > 1 and " sont revenues" or " est revenue") .. " à la touche par défaut.")
        end
    end)

    function Ark_GetKeyForAction(actionId)
        if Ark_PlayerKeybinds[actionId] then
            return Ark_PlayerKeybinds[actionId]
        end

        for _, bindInfo in ipairs(ARK_KEYBINDINGS.Binds) do
            if bindInfo.id == actionId then
                return bindInfo.default
            end
        end
        return nil
    end

    function Ark_SaveKeyForAction(actionId, key)
        Ark_PlayerKeybinds[actionId] = key

        timer.Simple(0, function()
            sql.Query("REPLACE INTO ark_keybindings (id, key) VALUES (" .. sql.SQLStr(actionId) .. ", " .. sql.SQLStr(key) .. ")")
        end)
    end

    ARK_KEYBINDINGS.KeyNameToID = {}
    for i = 1, 160 do
        local name = input.GetKeyName(i)
        if name then
            ARK_KEYBINDINGS.KeyNameToID[string.lower(name)] = i
        end
    end

    -- Reponse gardee par action : plusieurs techniques la demandent a chaque image. La touche choisie
    -- par le joueur est comparee a chaque appel, un changement est donc vu tout de suite. Une action
    -- pas encore declaree n'est jamais gardee. Vide aussi par RebuildKeyCache.
    local codeChoix, codeGarde = {}, {}

    function Ark_GetKeyCodeForAction(actionId)
        local choix = Ark_PlayerKeybinds[actionId] or false
        if codeChoix[actionId] == choix then return codeGarde[actionId] end

        local keyName = Ark_GetKeyForAction(actionId)
        if not keyName then return nil end
        local code = ARK_KEYBINDINGS.KeyNameToID[string.lower(keyName)]
        codeChoix[actionId], codeGarde[actionId] = choix, code
        return code
    end

    local menuActions={character_menu=true,combat_menu=true,perso_menu=true,inventory_toggle=true,
        hdv_toggle=true,ost_menu=true,squad_menu=true,keybindings_menu=true,missive_menu=true,
        staff_menu=true,toggle_boutique=true,emote_menu=true,cahier_ninja=true}
    local Pressed = {}

    local cachedKeyCodes = {}
    local cacheBuilt = false

    ARK_KEYBINDINGS.RebuildKeyCache = function()
        cachedKeyCodes = {}
        codeChoix, codeGarde = {}, {}
        for _, bindInfo in ipairs(ARK_KEYBINDINGS.Binds) do
            local keyName = Ark_GetKeyForAction(bindInfo.id)
            if keyName then
                local keyCode = ARK_KEYBINDINGS.KeyNameToID[string.lower(keyName)]
                if keyCode then
                    cachedKeyCodes[#cachedKeyCodes + 1] = {
                        code = keyCode, info = bindInfo,
                        clic = keyCode == MOUSE_LEFT or keyCode == MOUSE_RIGHT
                            or keyCode == MOUSE_WHEEL_UP or keyCode == MOUSE_WHEEL_DOWN,
                        souris = keyCode >= MOUSE_FIRST and keyCode <= MOUSE_LAST,
                    }
                end
            end
        end
        cacheBuilt = true
    end

    hook.Add("ARK_KeybindsChanged", "ARK_RebuildKeyCache", ARK_KEYBINDINGS.RebuildKeyCache)

    hook.Add("Think", "Ark_KeybindHandler_Modern", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        if not cacheBuilt then ARK_KEYBINDINGS.RebuildKeyCache() end

        -- UNE BOITE DE DIALOGUE DU COFFRE ATTEND UNE REPONSE.
        --
        --  Une modale prend la main sur tout le reste : tant qu'elle est la,
        --  aucune touche ne doit ouvrir un menu derriere elle. Le garde de
        --  frappe plus bas ne suffit pas — « Detruire l'objet ? » n'a pas de
        --  champ, donc personne n'a le focus, et H ouvrait la boutique
        --  par-dessus la question.
        if ArkChestUI and IsValid(ArkChestUI.Dialog) then
            for _,cached in ipairs(cachedKeyCodes) do Pressed[cached.info.id]=input.IsButtonDown(cached.code) end
            return
        end

        -- UN SYSTEME QUI PREND LE CLAVIER POUR LUI suspend les touches du serveur (08/11/2026).
        -- ARK_KEYBINDINGS_SUSPENSION[nom] = function(lp) -> vrai tant qu'il a la main. Assis aux
        -- echecs, R, T, N et E servent au jeu : sans pause, N ouvrait aussi ce menu-ci.
        if ARK_KEYBINDINGS_SUSPENSION and next(ARK_KEYBINDINGS_SUSPENSION) then
            for _, suspend in pairs(ARK_KEYBINDINGS_SUSPENSION) do
                if suspend(lp) then
                    for _,cached in ipairs(cachedKeyCodes) do Pressed[cached.info.id]=input.IsButtonDown(cached.code) end
                    return
                end
            end
        end

        if (IsKeybindMenuOpen() and ((ArkHUD and IsValid(ArkHUD.BindMenu) and ArkHUD.BindMenu.listening) or IsValid(KeybindMenu)))
        or lp:IsTyping()
        or gui.IsConsoleVisible()
        then
            for _,cached in ipairs(cachedKeyCodes) do Pressed[cached.info.id]=input.IsButtonDown(cached.code) end
            return
        end

        local focusedPanel = vgui.GetKeyboardFocus()
        local panelHasFocus = IsValid(focusedPanel)

        -- QUI TAPE, RECONNU PAR CE QU'IL SAIT FAIRE.
        --
        --  `GetClassName()` rend le nom de la classe C++, pas celui du controle
        --  derma, et GMod lui-meme ne s'y fie pas : pour retrouver l'ancetre
        --  editable d'un champ, il teste DEUX noms (lua/vgui/dtextentry.lua:431,
        --  « EditablePanel » et « LuaEditablePanel »). Un `DTextEntry` n'est
        --  donc pas garanti de repondre litteralement « TextEntry ».
        --
        --  Le nom reste teste en premier — c'est le chemin d'origine, il ne
        --  bouge pas. En second, une methode que SEUL un champ de saisie porte.
        --
        --  ET CE N'EST NI `IsEditing`, NI `DrawTextEntryText`. `IsEditing` :
        --  `DCheckBox`, `DSlider`, `DColorCombo` et `DNumberScratch` la
        --  definissent aussi (lua/vgui/dcheckbox.lua:19, dslider.lua:50, …).
        --  `DrawTextEntryText` : c'est une fonction C++ de la metatable `Panel`,
        --  donc TOUS les panneaux la portent, une DFrame comme un EditablePanel.
        --  Ce test-la disait « on tape » des qu'une fenetre avait le focus
        --  clavier : toutes les touches mouraient, bascules de menu comprises,
        --  et H ne refermait plus la boutique qu'il venait d'ouvrir.
        --  `SetUpdateOnType` est un accesseur Lua declare par dtextentry.lua
        --  et par lui seul : un vrai champ de saisie, et rien d'autre.
        --
        --  Sans ce filet, les bascules de menu a `bypass_focus` — H la
        --  boutique, I l'inventaire, J les missives, K l'escouade — s'ouvrent
        --  pendant qu'on ecrit.
        local isTypingInPanel = panelHasFocus
            and (focusedPanel:GetClassName() == "TextEntry"
                 or isfunction(focusedPanel.SetUpdateOnType))

        -- DES TOUCHES PRISES UNE PAR UNE (17/12/2026). ARK_KEYBINDINGS_PRISES[nom] = function(id) -> vrai tant que
        -- l'action `id` passe avant les autres : sa touche ne lance alors plus rien d'autre. Le jeu du soir s'en sert
        -- pour ses cartes (F1, F2, F3) le temps d'un choix ; les techniques, elles, gardent leurs touches.
        local prises
        if ARK_KEYBINDINGS_PRISES then
            for _, cached in ipairs(cachedKeyCodes) do
                for _, prise in pairs(ARK_KEYBINDINGS_PRISES) do
                    if prise(cached.info.id) then prises = prises or {} prises[cached.code] = cached.info.id end
                end
            end
        end

        -- L'etat des menus et du curseur est lu une fois par image, puis RELU apres chaque touche
        -- declenchee : elle a pu ouvrir ou fermer un menu. Les touches, elles, se lisent toutes a
        -- chaque image : un appui court tomberait entre deux lectures.
        local relire = true
        local menuOuvert, touchesOuvert, clicPris

        for _, cached in ipairs(cachedKeyCodes) do
            local keyCode = cached.code
            local bindInfo = cached.info

            if isTypingInPanel or (prises and prises[keyCode] and prises[keyCode] ~= bindInfo.id) then
                Pressed[bindInfo.id] = input.IsButtonDown(keyCode)
                continue
            end

            if bindInfo.superadmin and not lp:IsSuperAdmin() then continue end

            if relire then
                relire = false
                menuOuvert = ARK_MENU:IsAnyOpen()
                touchesOuvert = IsKeybindMenuOpen()
                clicPris = menuOuvert or touchesOuvert or vgui.CursorVisible()
            end

            if (panelHasFocus or menuOuvert) and not menuActions[bindInfo.id] then
                Pressed[bindInfo.id] = input.IsButtonDown(keyCode)
                continue
            end

            -- UN CLIC DANS UN MENU EST UN CLIC D'INTERFACE. Tant qu'un menu ou le
            -- curseur est a l'ecran, clic gauche, clic droit et molette ne
            -- declenchent aucun raccourci ; dans le menu des touches, aucun bouton
            -- de souris. Un menu lie a un clic s'ouvrait par-dessus le menu des
            -- touches, le fermait, et le reglage ne pouvait plus etre corrige.
            -- Les boutons lateraux (4, 5) gardent leur raccourci hors de ce menu :
            -- un menu qui s'y ouvre doit pouvoir s'y refermer.
            if (cached.clic and clicPris) or (cached.souris and touchesOuvert) then
                Pressed[bindInfo.id] = input.IsButtonDown(keyCode)
                continue
            end

            if input.IsButtonDown(keyCode) then
                if Pressed[bindInfo.id] then continue end
                Pressed[bindInfo.id] = true
                relire = true
                -- Ne pas fermer le menu courant si la requête suivante est encore cadencée.
                if bindInfo.net and not (IsValid(ARK_MENU.Current) and ARK_MENU.Current.ArkMenuAction==bindInfo.id) then
                    local last=ARK_KEYBINDINGS._lastNetSend and ARK_KEYBINDINGS._lastNetSend[bindInfo.net]
                    if last and CurTime()-last<0.3 then continue end
                end
                if menuActions[bindInfo.id] then
                    if ARK_MENU.Locked and IsValid(ARK_MENU.Current) then continue end
                    local current=ARK_MENU.Current
                    if IsValid(current) then
                        local same=current.ArkMenuAction==bindInfo.id
                        ARK_MENU:Close()
                        if ARK_MENU.Current==current then ARK_MENU.Current=nil end
                        if same then continue end
                    end
                    ARK_MENU.PendingAction=bindInfo.id
                end

                if bindInfo.net then
                    local now = CurTime()
                    ARK_KEYBINDINGS._lastNetSend = ARK_KEYBINDINGS._lastNetSend or {}
                    local last = ARK_KEYBINDINGS._lastNetSend[bindInfo.net] or 0
                    if (now - last) < 0.3 then continue end
                    ARK_KEYBINDINGS._lastNetSend[bindInfo.net] = now

                    net.Start(bindInfo.net)
                    net.SendToServer()
                elseif bindInfo.func then
                    bindInfo.func()
                elseif bindInfo.cmd then
                    RunConsoleCommand(bindInfo.cmd)
                end
            else
                Pressed[bindInfo.id] = false
            end
        end
    end)

    concommand.Add("ark_keybindings_menu", function()
        OpenKeybindingsMenu()
    end)

    net.Receive("ARK_STAFF_ResetKeybindsNotify", function()

        timer.Simple(0, function()
            sql.Query("DELETE FROM ark_keybindings")
        end)

        Ark_PlayerKeybinds = {}

        ARK_KEYBINDINGS.RebuildKeyCache()

        if IsValid(KeybindMenu) then
            KeybindMenu:Close()
        end

        notification.AddLegacy("Vos raccourcis ont été réinitialisés par le staff.", NOTIFY_GENERIC, 5)
        surface.PlaySound("buttons/button15.wav")
    end)

    net.Receive("ARK_ForceCloseKeybindMenu", function()
        if ArkHUD then ArkHUD.CloseBindMenu() end
        if IsValid(KeybindMenu) then
            KeybindMenu:Close()
        end
        if ARK_MENU.Current == KeybindMenu then
            ARK_MENU.Current = nil
            ARK_MENU.Locked = false
        end
    end)

