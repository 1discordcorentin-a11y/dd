-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/v2/cl_chest_v2_management.lua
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

ArkChestsV2 = ArkChestsV2 or {}
ArkChestsV2._InlinePanels = ArkChestsV2._InlinePanels or {}

-- Charte ARK_UI. On passe par RNDX directement (vrais angles arrondis) : cet
-- addon se charge AVANT ark_ui, donc la globale ARK_UI n'existe pas encore ici.
-- Les couleurs sont recopiées à l'identique, les polices sont résolues au
-- dessin, quand ark_ui les a créées.
local RNDX = include("rndx.lua")
local SC   = ScrH() / 1080
local function S(v) return math.max(1, math.floor(v * SC)) end
-- Small (Poppins 17) remplace la police du menu staff, à un poil près : les
-- lignes de liste sont calées au pixel, une police plus grosse déborderait.
local F_TXT, F_TITRE, F_SAISIE = "ArkUI_Small", "ArkUI_H2", "ArkUI_Body"

local BG        = Color(19, 24, 33)
local CARD      = Color(26, 33, 45)
local CARD2     = Color(34, 43, 58)
local HOVER     = Color(34, 43, 58)
local ACCENT    = Color(232, 168, 72)
local ACCENT2   = Color(232, 168, 72, 80)
local WHITE     = Color(232, 238, 246)
local GRAY      = Color(146, 160, 181)
local DIM       = Color(97, 110, 131)
local BORDER    = Color(44, 55, 74)
local SUCCESS   = Color(76, 189, 118)
local DANGER    = Color(226, 84, 84)
local WARNING   = Color(236, 176, 70)
local INFO      = Color(86, 152, 230)
local PURPLE    = Color(150, 120, 235)
local SEARCH_BG = Color(13, 17, 24)

-- Teintes de boutons : des fonds sombres teintés, pas des aplats saturés.
-- Le sens vient de la teinte, la lisibilité du texte clair par-dessus.
local BTN_INFO   = Color(30, 48, 74)
local BTN_OK     = Color(28, 62, 45)
local BTN_DANGER = Color(74, 31, 35)
local BTN_WARN   = Color(74, 56, 26)

-- couleurs de travail : les Paint ne doivent rien allouer (OPTIMISATION.md)
local sc1, sc2 = Color(0, 0, 0), Color(0, 0, 0)
local function Mix(sc, a, b, t)
    sc.r = a.r + (b.r - a.r) * t
    sc.g = a.g + (b.g - a.g) * t
    sc.b = a.b + (b.b - a.b) * t
    sc.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc
end
local function Alpha(sc, col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, a
    return sc
end

local P          = ArkChestsV2.Perms
local PermLabels = ArkChestsV2.PermLabels

local function CurId() return ArkChestsV2.MgmtCurrentDbId end

local LOG_ACTIONS = {
    ["open"]          = { label = "Ouverture",             color = Color(100, 190, 100) },
    ["close"]         = { label = "Fermeture",             color = GRAY                 },
    ["take"]          = { label = "Retrait d'objets",      color = WARNING              },
    ["deposit"]       = { label = "Depot d'objets",        color = SUCCESS              },
    ["destroy"]       = { label = "Objet detruit",         color = DANGER               },
    ["ryos_deposit"]  = { label = "Depot de Ryos",         color = INFO                 },
    ["ryos_withdraw"] = { label = "Retrait de Ryos",       color = Color(255, 160, 40)  },
    ["member_set"]    = { label = "Droits modifies",       color = INFO                 },
    ["member_clear"]  = { label = "Droits retires",        color = GRAY                 },
    ["blacklist"]     = { label = "Acces interdit",        color = DANGER               },
    ["unblacklist"]   = { label = "Interdiction levee",    color = SUCCESS              },
    ["rename"]        = { label = "Coffre renomme",        color = ACCENT               },
    ["snapshot"]      = { label = "Sauvegarde creee",      color = PURPLE               },
    ["rollback"]      = { label = "Contenu restaure",      color = DANGER               },
    ["pin_set"]       = { label = "PIN defini",            color = PURPLE               },
    ["pin_remove"]    = { label = "PIN retire",            color = PURPLE               },
    ["pin_fail"]      = { label = "Tentative PIN echouee", color = DANGER               },
    ["denied_open"]   = { label = "Acces refuse",          color = DANGER               },
}

local function MkScrollBar(scroll)
    local vb = scroll:GetVBar()
    vb:SetWide(S(6))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnUp.Paint = function() end
    vb.btnDown.Paint = function() end
    vb.btnGrip.Paint = function(s, w, h)
        RNDX.Draw(S(999), 0, 0, w, h,
            Alpha(sc1, ACCENT, s.Depressed and 220 or (s:IsHovered() and 190 or 120)))
    end
end

local function MkBtn(parent, label, col, h)
    local btn = vgui.Create("DButton", parent)
    btn:SetTall(h or S(38))
    btn:SetText("")
    btn._lbg   = 0
    btn._label = label
    btn._col   = col or HOVER
    btn.Paint  = function(self, w, ht)
        local on = self:IsHovered() and self:IsEnabled()
        self._lbg = Lerp(FrameTime() * 14, self._lbg, on and 1 or 0)
        local base = self:IsEnabled() and self._col or Alpha(sc2, self._col, 90)
        RNDX.Draw(S(10), 0, 0, w, ht, Mix(sc1, base, CARD2, self._lbg * 0.55))
        if self._lbg > 0.02 then
            RNDX.DrawOutlined(S(10), 0, 0, w, ht,
                Mix(sc2, BORDER, ACCENT, self._lbg), 1)
        end
        draw.SimpleText(self._label, F_TITRE, w / 2, ht / 2,
            self:IsEnabled() and WHITE or DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return btn
end

local function MkEntry(parent, placeholder, isPass)
    local e = vgui.Create("DTextEntry", parent)
    e:SetTextColor(isPass and Color(0, 0, 0, 0) or WHITE)
    e:SetCursorColor(WHITE)
    e:SetDrawBackground(false)
    e:SetPlaceholderText(placeholder or "")
    e:SetPlaceholderColor(DIM)
    e:SetFont(F_SAISIE)
    e._foc = 0
    e.Paint = function(self, w, h)
        self._foc = Lerp(FrameTime() * 14, self._foc, self:IsEditing() and 1 or 0)
        RNDX.Draw(S(10), 0, 0, w, h, SEARCH_BG)
        RNDX.DrawOutlined(S(10), 0, 0, w, h, Mix(sc1, BORDER, ACCENT, self._foc), 1)
        if isPass then
            local masked = string.rep("●", #self:GetValue())
            draw.SimpleText(masked, F_SAISIE, S(12), h / 2, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            self:DrawTextEntryText(WHITE, Alpha(sc2, ACCENT, 120), WHITE)
        end
    end
    return e
end

local function FlashSave(btn, label)
    if not IsValid(btn) then return end
    btn._label = "OK !"
    btn._col   = SUCCESS
    timer.Create("ArkV2_Flash_" .. tostring(btn), 1.4, 1, function()
        if not IsValid(btn) then return end
        btn._label = label
        btn._col   = HOVER
    end)
end

local function BuildConfigTab(parent, info)
    parent.Paint = function(s, w, h) RNDX.Draw(S(9), 0, 0, w, h, BG) end

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    scroll:DockMargin(18, 18, 18, 18)
    MkScrollBar(scroll)

    local function FieldCard(labelTxt, defaultVal, onSave, tall)
        tall = tall or 100
        local card = vgui.Create("DPanel", scroll)
        card:Dock(TOP)
        card:SetTall(tall)
        card:DockMargin(0, 0, 0, 14)
        card.Paint = function(self, w, h)
            RNDX.Draw(S(10), 0, 0, w, h, CARD)
            RNDX.DrawOutlined(S(10), 0, 0, w, h, BORDER, 1)
            RNDX.Draw(S(6), 0, 0, S(3), h, Alpha(sc1, ACCENT, 190))
            draw.SimpleText(labelTxt, F_TXT, 16, 10, GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local entry = MkEntry(card)
        entry:SetText(defaultVal or "")
        entry:SetPos(14, 34)

        local btn = MkBtn(card, "OK", HOVER, 38)
        btn.DoClick = function()
            if not CurId() then return end
            onSave(entry:GetValue())
            FlashSave(btn, "OK")
        end

        card.PerformLayout = function(self, w, h)
            entry:SetSize(w - 110, h - 44)
            btn:SetPos(w - 94, 34)
            btn:SetSize(80, h - 44)
        end
        return card, entry
    end

    FieldCard("Nom du coffre", info.name, function(v)
        net.Start("ArkChestV2_SetMeta")
            net.WriteUInt(CurId(), 32) net.WriteString("name") net.WriteString(v)
        net.SendToServer()
    end)

    FieldCard("Description", info.description, function(v)
        net.Start("ArkChestV2_SetMeta")
            net.WriteUInt(CurId(), 32) net.WriteString("description") net.WriteString(v)
        net.SendToServer()
    end, 130)

    local pinCard = vgui.Create("DPanel", scroll)
    pinCard:Dock(TOP)
    pinCard:SetTall(120)
    pinCard:DockMargin(0, 0, 0, 14)
    pinCard.Paint = function(self, w, h)
        RNDX.Draw(S(10), 0, 0, w, h, CARD)
        RNDX.DrawOutlined(S(10), 0, 0, w, h, BORDER, 1)
        RNDX.Draw(S(6), 0, 0, S(3), h, Alpha(sc1, INFO, 190))
        draw.SimpleText("PIN de securite  (4-8 chiffres)", F_TXT, 16, 10, GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local hasPinNow = info.has_pin

    local pinStatus = vgui.Create("DLabel", pinCard)
    pinStatus:SetPos(14, 34)
    pinStatus:SetSize(260, 22)
    pinStatus:SetFont(F_TXT)
    local function updatePinStatus()
        pinStatus:SetText(hasPinNow and "  PIN actif" or "  Aucun PIN configure")
        pinStatus:SetTextColor(hasPinNow and SUCCESS or DIM)
    end
    updatePinStatus()

    local pinEntry  = MkEntry(pinCard, "Nouveau PIN...", true)
    local btnSetPin = MkBtn(pinCard, "Definir", BTN_INFO, 38)
    local btnRemPin = MkBtn(pinCard, "Retirer", BTN_DANGER, 38)
    btnRemPin:SetEnabled(hasPinNow)

    btnSetPin.DoClick = function()
        if not CurId() then return end
        net.Start("ArkChestV2_SetMeta")
            net.WriteUInt(CurId(), 32) net.WriteString("pin_set") net.WriteString(pinEntry:GetValue())
        net.SendToServer()
        FlashSave(btnSetPin, "Definir")
        hasPinNow = true
        updatePinStatus()
        btnRemPin:SetEnabled(true)
        pinEntry:SetText("")
    end

    btnRemPin.DoClick = function()
        if not CurId() or not hasPinNow then return end
        net.Start("ArkChestV2_SetMeta")
            net.WriteUInt(CurId(), 32) net.WriteString("pin_remove")
        net.SendToServer()
        hasPinNow = false
        updatePinStatus()
        btnRemPin:SetEnabled(false)
    end

    pinCard.PerformLayout = function(self, w, h)
        local bw = 96
        pinEntry:SetPos(14, 62)
        pinEntry:SetSize(w - 2 * bw - 50, 38)
        btnSetPin:SetPos(w - 2 * bw - 22, 62)
        btnSetPin:SetSize(bw, 38)
        btnRemPin:SetPos(w - bw - 10, 62)
        btnRemPin:SetSize(bw, 38)
    end
end

local function BuildMembersTab(parent, dbId)
    parent.Paint = function(s, w, h) RNDX.Draw(S(9), 0, 0, w, h, BG) end

    local notePanel = vgui.Create("DPanel", parent)
    notePanel:Dock(TOP)
    notePanel:SetTall(62)
    notePanel:DockMargin(10, 10, 10, 6)
    notePanel.Paint = function(self, w, h)
        RNDX.Draw(S(10), 0, 0, w, h, CARD)
        RNDX.Draw(S(6), 0, 0, S(3), h, Alpha(sc1, INFO, 190))
        draw.DrawText(
            "Par defaut, tous les joueurs autorises peuvent acceder au coffre librement.\nTu peux ajouter des joueurs ici pour leur donner des droits specifiques ou leur interdire l'acces.",
            F_TXT, 14, 8, GRAY, TEXT_ALIGN_LEFT
        )
    end

    local searchCard = vgui.Create("DPanel", parent)
    searchCard:Dock(TOP)
    searchCard:SetTall(50)
    searchCard:DockMargin(10, 4, 10, 2)
    searchCard.Paint = function() end

    local searchEntry = MkEntry(searchCard, "Rechercher un personnage (live, min 2 caracteres)...")
    searchEntry:Dock(FILL)
    searchEntry:DockMargin(0, 6, 0, 6)
    searchEntry:SetUpdateOnType(true)

    local dropCard = vgui.Create("DPanel", parent)
    dropCard:Dock(TOP)
    dropCard:SetTall(0)
    dropCard:DockMargin(10, 0, 10, 2)
    dropCard:SetVisible(false)
    dropCard.Paint = function(self, w, h)
        RNDX.Draw(S(8), 0, 0, w, h, CARD2)
        RNDX.DrawOutlined(S(8), 0, 0, w, h, BORDER, 1)
    end
    parent._ResultsCard = dropCard

    local listCard = vgui.Create("DPanel", parent)
    listCard:Dock(FILL)
    listCard:DockMargin(10, 4, 10, 10)
    listCard.Paint = function(self, w, h)
        RNDX.Draw(S(10), 0, 0, w, h, CARD)
        draw.SimpleText("Membres configures", F_TXT, 12, 8, ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local memberScroll = vgui.Create("DScrollPanel", listCard)
    memberScroll:Dock(FILL)
    memberScroll:DockMargin(8, 32, 8, 8)
    MkScrollBar(memberScroll)
    parent._MemberScroll = memberScroll

    local function openEditDialog(charId, charName, curPerms, curNote)
        local dlg = vgui.Create("DFrame")
        dlg:SetSize(560, 460)
        dlg:Center()
        dlg:SetTitle("")
        dlg:MakePopup()
        dlg:SetDraggable(true)
        dlg.Paint = function(self, w, h)
            RNDX.Draw(S(11), 0, 0, w, h, BG)
            RNDX.DrawOutlined(S(11), 0, 0, w, h, BORDER, 1)
            draw.SimpleText("Permissions — " .. (charName or ("#" .. charId)), F_TITRE, w / 2, 16, WHITE, TEXT_ALIGN_CENTER)
        end

        local cbVal = curPerms or 0
        local cbs   = {}
        local cy    = 52

        for i, pl in ipairs(PermLabels) do
            local cb = vgui.Create("DCheckBoxLabel", dlg)
            cb:SetText(pl.label)
            cb:SetPos(24 + ((i - 1) % 2) * 256, cy + math.floor((i - 1) / 2) * 34)
            cb:SetTextColor(WHITE)
            cb:SetFont(F_TXT)
            cb:SetValue(bit.band(cbVal, pl.flag) == pl.flag and 1 or 0)
            cb.OnChange = function(_, v)
                if v then cbVal = bit.bor(cbVal, pl.flag)
                else cbVal = bit.band(cbVal, bit.bnot(pl.flag)) end
            end
            cbs[i] = cb
        end

        local noteLbl = vgui.Create("DLabel", dlg)
        noteLbl:SetPos(24, cy + 140)
        noteLbl:SetSize(512, 22)
        noteLbl:SetText("Note optionnelle :")
        noteLbl:SetFont(F_TXT)
        noteLbl:SetTextColor(GRAY)

        local noteE = MkEntry(dlg)
        noteE:SetPos(24, cy + 164)
        noteE:SetSize(512, 36)
        noteE:SetText(curNote or "")

        local sep = vgui.Create("DPanel", dlg)
        sep:SetPos(24, cy + 212)
        sep:SetSize(512, 1)
        sep.Paint = function(self, w, h) surface.SetDrawColor(BORDER) surface.DrawRect(0, 0, w, h) end

        local presetChef = MkBtn(dlg, "Nommer Chef du coffre", BTN_WARN, 36)
        presetChef:SetPos(24, cy + 220)
        presetChef:SetSize(260, 36)
        presetChef:SetTooltip("Donne acces complet + possibilite de gerer les membres du coffre")
        presetChef.DoClick = function()
            cbVal = 63
            for i, pl in ipairs(PermLabels) do cbs[i]:SetValue(bit.band(cbVal, pl.flag) == pl.flag and 1 or 0) end
        end

        local presetBlack = MkBtn(dlg, "Interdire l'acces", BTN_DANGER, 36)
        presetBlack:SetPos(292, cy + 220)
        presetBlack:SetSize(116, 36)
        presetBlack.DoClick = function()
            cbVal = 0
            for i in ipairs(PermLabels) do cbs[i]:SetValue(0) end
        end

        local presetClear = MkBtn(dlg, "Tout decocher", DIM, 36)
        presetClear:SetPos(416, cy + 220)
        presetClear:SetSize(120, 36)
        presetClear.DoClick = function()
            cbVal = 0
            for i in ipairs(PermLabels) do cbs[i]:SetValue(0) end
        end

        local function doSave(p)
            if not CurId() then return end
            net.Start("ArkChestV2_SetMember")
                net.WriteUInt(CurId(), 32) net.WriteUInt(charId, 32)
                net.WriteUInt(p, 16) net.WriteString(noteE:GetValue())
            net.SendToServer()
            dlg:Close()
            timer.Simple(0.3, function()
                if not CurId() then return end
                net.Start("ArkChestV2_RequestMembers") net.WriteUInt(CurId(), 32) net.SendToServer()
            end)
        end

        local btnSave = MkBtn(dlg, "Enregistrer", BTN_OK, 38)
        btnSave:SetPos(24, cy + 268)
        btnSave:SetSize(160, 38)
        btnSave.DoClick = function() doSave(cbVal) end

        local btnRem = MkBtn(dlg, "Retirer ses droits", BTN_WARN, 38)
        btnRem:SetPos(192, cy + 268)
        btnRem:SetSize(186, 38)
        btnRem.DoClick = function()
            if not CurId() then return end
            net.Start("ArkChestV2_RemoveMember")
                net.WriteUInt(CurId(), 32) net.WriteUInt(charId, 32)
            net.SendToServer()
            dlg:Close()
            timer.Simple(0.3, function()
                if not CurId() then return end
                net.Start("ArkChestV2_RequestMembers") net.WriteUInt(CurId(), 32) net.SendToServer()
            end)
        end

        local btnCancel = MkBtn(dlg, "Annuler", DIM, 38)
        btnCancel:SetPos(386, cy + 268)
        btnCancel:SetSize(150, 38)
        btnCancel.DoClick = function() dlg:Close() end
    end

    parent._OpenEditDialog = openEditDialog

    local lastQ, pendingT = "", nil
    searchEntry.OnChange = function(self)
        local q = self:GetValue()
        if q == lastQ then return end
        lastQ = q
        if pendingT and timer.Exists(pendingT) then timer.Remove(pendingT) end
        if #q < 2 then dropCard:SetTall(0) dropCard:SetVisible(false) return end
        pendingT = "ArkV2_Srch_" .. tostring(SysTime())
        timer.Create(pendingT, 0.3, 1, function()
            net.Start("ArkChestV2_SearchChar")
                net.WriteUInt(dbId, 32) net.WriteString(q)
            net.SendToServer()
        end)
    end

    net.Start("ArkChestV2_RequestMembers") net.WriteUInt(dbId, 32) net.SendToServer()
end

local function BuildLogsTab(parent)
    parent.Paint = function(s, w, h) RNDX.Draw(S(9), 0, 0, w, h, BG) end

    local card = vgui.Create("DPanel", parent)
    card:Dock(FILL)
    card:DockMargin(10, 10, 10, 6)
    card.Paint = function(self, w, h)
        RNDX.Draw(S(10), 0, 0, w, h, CARD)
        draw.SimpleText("Historique des actions", F_TXT, 12, 8, ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Barre de filtres : le serveur savait deja filtrer, personne ne pouvait le
    -- lui demander. Sans elle, retrouver "qui a pris cet objet" revenait a lire
    -- 50 lignes melangees a du bruit d'ouverture.
    local filters = vgui.Create("DPanel", card)
    filters:Dock(TOP)
    filters:SetTall(34)
    filters:DockMargin(8, 30, 8, 4)
    filters.Paint = function() end

    local fAction = "" -- "" = tout
    local actionBtn = MkBtn(filters, "Action : tout", BTN_INFO, 30)
    actionBtn:Dock(LEFT)
    actionBtn:SetWide(200)

    local fDays = 0    -- 0 = sans limite de date
    local daysBtn = MkBtn(filters, "Periode : tout", BTN_INFO, 30)
    daysBtn:Dock(LEFT)
    daysBtn:DockMargin(6, 0, 0, 0)
    daysBtn:SetWide(170)

    local charEntry = vgui.Create("DTextEntry", filters)
    charEntry:Dock(LEFT)
    charEntry:DockMargin(6, 0, 0, 0)
    charEntry:SetWide(150)
    charEntry:SetPlaceholderText("ID personnage")
    charEntry:SetNumeric(true)

    local logScroll = vgui.Create("DScrollPanel", card)
    logScroll:Dock(FILL)
    logScroll:DockMargin(8, 4, 8, 8)
    MkScrollBar(logScroll)
    parent._LogScroll = logScroll

    local refresh = MkBtn(parent, "Rafraichir", BTN_INFO, 38)
    refresh:Dock(BOTTOM)
    refresh:DockMargin(10, 0, 10, 10)
    refresh.DoClick = function()
        if not CurId() then return end
        net.Start("ArkChestV2_RequestLogs")
            -- 50 lignes (au lieu de 150) : ~2-3KB au lieu de 7-10KB fragmentes.
            net.WriteUInt(CurId(), 32) net.WriteUInt(50, 16)
            net.WriteString(fAction)
            net.WriteUInt(math.Clamp(tonumber(charEntry:GetValue()) or 0, 0, 4294967295), 32)
            net.WriteUInt(fDays, 16)
        net.SendToServer()
    end

    -- Regroupe par intention plutot que d'aligner les 20 constantes brutes.
    local ACTION_CHOICES = {
        { "", "tout" },
        { "TAKE", "retraits" },
        { "DEPOSIT", "depots" },
        { "RYOS_WITHDRAW", "ryos retires" },
        { "RYOS_DEPOSIT", "ryos deposes" },
        { "OPEN", "ouvertures" },
        { "DENIED_OPEN", "acces refuses" },
        { "MEMBER_SET", "acces accordes" },
        { "RENAME", "renommages" },
        { "DELETE", "suppression" },
    }
    actionBtn.DoClick = function()
        local m = DermaMenu()
        for _, c in ipairs(ACTION_CHOICES) do
            m:AddOption(c[2], function()
                fAction = c[1]
                actionBtn._label = "Action : " .. c[2]
                refresh:DoClick()
            end)
        end
        m:Open()
    end

    local DAY_CHOICES = { { 0, "tout" }, { 1, "24 h" }, { 7, "7 jours" }, { 30, "30 jours" } }
    daysBtn.DoClick = function()
        local m = DermaMenu()
        for _, c in ipairs(DAY_CHOICES) do
            m:AddOption(c[2], function()
                fDays = c[1]
                daysBtn._label = "Periode : " .. c[2]
                refresh:DoClick()
            end)
        end
        m:Open()
    end

    charEntry.OnEnter = function() refresh:DoClick() end

    refresh:DoClick()
end

local function BuildSnapsTab(parent)
    parent.Paint = function(s, w, h) RNDX.Draw(S(9), 0, 0, w, h, BG) end

    local card = vgui.Create("DPanel", parent)
    card:Dock(FILL)
    card:DockMargin(10, 10, 10, 6)
    card.Paint = function(self, w, h)
        RNDX.Draw(S(10), 0, 0, w, h, CARD)
        draw.SimpleText("Sauvegardes du contenu", F_TXT, 12, 8, ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local snapScroll = vgui.Create("DScrollPanel", card)
    snapScroll:Dock(FILL)
    snapScroll:DockMargin(8, 32, 8, 8)
    MkScrollBar(snapScroll)
    parent._SnapScroll = snapScroll

    local btnRow = vgui.Create("DPanel", parent)
    btnRow:Dock(BOTTOM)
    btnRow:DockMargin(10, 0, 10, 10)
    btnRow:SetTall(38)
    btnRow.Paint = function() end

    local snapBtn = MkBtn(btnRow, "Prendre une sauvegarde", SUCCESS, 38)
    snapBtn:Dock(LEFT)
    snapBtn:SetWide(220)
    snapBtn.DoClick = function()
        if not CurId() then return end
        net.Start("ArkChestV2_TriggerSnap") net.WriteUInt(CurId(), 32) net.SendToServer()
        FlashSave(snapBtn, "Prendre une sauvegarde")
        timer.Simple(0.8, function()
            if not CurId() then return end
            net.Start("ArkChestV2_RequestSnaps") net.WriteUInt(CurId(), 32) net.SendToServer()
        end)
    end

    local refresh = MkBtn(btnRow, "Rafraichir", BTN_INFO, 38)
    refresh:Dock(RIGHT)
    refresh:SetWide(130)
    refresh.DoClick = function()
        if not CurId() then return end
        net.Start("ArkChestV2_RequestSnaps") net.WriteUInt(CurId(), 32) net.SendToServer()
    end
    refresh:DoClick()

    parent._SnapBtnRow = btnRow
end

function ArkChestsV2.BuildInlineManagement(parent, chestDbId, displayLabel)
    if not IsValid(parent) or not chestDbId or chestDbId == 0 then return nil end

    ArkChestsV2.MgmtCurrentDbId = chestDbId

    local container = vgui.Create("DPanel", parent)
    container:Dock(FILL)
    container.Paint = function() end

    local tabs = vgui.Create("DPropertySheet", container)
    tabs:Dock(FILL)
    tabs.Paint = function() end

    container._Tabs = tabs
    container._DbId = chestDbId
    ArkChestsV2._InlinePanels[chestDbId] = container

    net.Start("ArkChestV2_RequestInfo") net.WriteUInt(chestDbId, 32) net.SendToServer()

    container.OnRemove = function()
        if ArkChestsV2._InlinePanels[chestDbId] == container then
            ArkChestsV2._InlinePanels[chestDbId] = nil
        end
        if ArkChestsV2.MgmtCurrentDbId == chestDbId then
            ArkChestsV2.MgmtCurrentDbId = nil
        end
    end

    return container
end

local function getActiveContainer(dbId)
    local p = ArkChestsV2._InlinePanels and ArkChestsV2._InlinePanels[dbId]
    if IsValid(p) and IsValid(p._Tabs) then return p, p._Tabs end
    return nil, nil
end

net.Receive("ArkChestV2_SyncInfo", function()
    local dbId = net.ReadUInt(32)
    local info = {
        name         = net.ReadString(),
        description  = net.ReadString(),
        has_pin      = net.ReadBool(),
        member_count = net.ReadUInt(8),
    }

    local container, tabs = getActiveContainer(dbId)
    if not container or not IsValid(tabs) then return end

    for _, t in pairs(tabs.Items or {}) do
        if IsValid(t.Tab)   then t.Tab:Remove() end
        if IsValid(t.Panel) then t.Panel:Remove() end
    end
    tabs.Items = {}

    local pConf = vgui.Create("DPanel")
    BuildConfigTab(pConf, info)
    tabs:AddSheet("Configuration", pConf, "icon16/cog.png")

    local pMem = vgui.Create("DPanel")
    BuildMembersTab(pMem, dbId)
    tabs:AddSheet("Membres (" .. info.member_count .. ")", pMem, "icon16/group.png")

    local pLogs = vgui.Create("DPanel")
    BuildLogsTab(pLogs)
    tabs:AddSheet("Logs", pLogs, "icon16/book.png")

    local pSnaps = vgui.Create("DPanel")
    BuildSnapsTab(pSnaps)
    tabs:AddSheet("Sauvegardes", pSnaps, "icon16/disk.png")

    container._MemPanel  = pMem
    container._LogPanel  = pLogs
    container._SnapPanel = pSnaps
end)

net.Receive("ArkChestV2_SyncMembers", function()
    local dbId = net.ReadUInt(32)
    local container = getActiveContainer(dbId)
    if not IsValid(container) then return end
    local memPanel = container._MemPanel
    if not IsValid(memPanel) then return end
    local scroll = memPanel._MemberScroll
    if not IsValid(scroll) then return end
    scroll:Clear()

    local n = net.ReadUInt(16)
    local members = {}
    for i = 1, n do
        table.insert(members, {
            cid   = net.ReadUInt(32),
            cname = net.ReadString(),
            perms = net.ReadUInt(16),
            note  = net.ReadString(),
            ts    = net.ReadUInt(32),
        })
    end

    if n == 0 then
        local empty = vgui.Create("DLabel", scroll)
        empty:Dock(TOP) empty:SetTall(60)
        empty:SetText("Personne n'est configure — tout le monde eligible peut acceder au coffre normalement.")
        empty:SetFont(F_TXT)
        empty:SetTextColor(DIM) empty:SetContentAlignment(5)
        return
    end

    for _, m in ipairs(members) do
        local isChef  = bit.band(m.perms, 32) == 32
        local isBlack = m.perms == 0

        local roleLabel, roleColor, borderColor
        if isBlack then
            roleLabel = "Acces interdit"
            roleColor = DANGER ; borderColor = DANGER
        elseif isChef then
            roleLabel = "Chef du coffre — acces complet"
            roleColor = WARNING ; borderColor = WARNING
        else
            local parts = {}
            for _, pl in ipairs(PermLabels) do
                if bit.band(m.perms, pl.flag) == pl.flag then table.insert(parts, pl.label) end
            end
            roleLabel = #parts > 0 and table.concat(parts, "  /  ") or "Aucune perm"
            roleColor = INFO ; borderColor = INFO
        end

        local dateStr = m.ts > 0 and os.date("%d/%m/%y %H:%M", m.ts) or ""

        local row = vgui.Create("DButton", scroll)
        row:Dock(TOP) row:SetTall(66) row:DockMargin(0, 0, 0, 4) row:SetText("") row._lbg = 0

        row.Paint = function(self, w, h)
            local t = self:IsHovered() and 1 or 0
            self._lbg = Lerp(FrameTime() * 14, self._lbg, t)
            RNDX.Draw(S(8), 0, 0, w, h, Mix(sc2, CARD, CARD2, self._lbg))
            RNDX.Draw(S(6), 0, 0, S(3), h, Alpha(sc1, borderColor, 220))

            draw.SimpleText(m.cname, F_TITRE, 16, 20, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            surface.SetFont(F_TXT)
            local tw = select(1, surface.GetTextSize(roleLabel))
            local bw = math.min(tw + 18, w - 160)
            RNDX.Draw(S(999), 14, 36, bw, 20, Alpha(sc2, borderColor, 42))
            draw.SimpleText(roleLabel, F_TXT, 22, 46, roleColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if m.note and m.note ~= "" then
                draw.SimpleText('"' .. m.note .. '"', F_TXT, w / 2, h / 2, GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            draw.SimpleText(dateStr, F_TXT, w - 10, h / 2, DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        row.DoClick = function()
            if memPanel._OpenEditDialog then
                memPanel._OpenEditDialog(m.cid, m.cname, m.perms, m.note or "")
            end
        end
    end
end)

net.Receive("ArkChestV2_SearchResults", function()
    local dbId = net.ReadUInt(32)
    local container = getActiveContainer(dbId)
    if not IsValid(container) then return end
    local memPanel = container._MemPanel
    if not IsValid(memPanel) or not memPanel._OpenEditDialog then return end
    local dropCard = memPanel._ResultsCard
    if not IsValid(dropCard) then return end

    local n = net.ReadUInt(8)
    local results = {}
    for i = 1, n do
        table.insert(results, {
            id      = net.ReadUInt(32),
            name    = net.ReadString(),
            faction = net.ReadString(),
            clan    = net.ReadString(),
            grade   = net.ReadString(),
        })
    end

    dropCard:Clear()

    if n == 0 then
        dropCard:SetTall(38) dropCard:SetVisible(true)
        local empty = vgui.Create("DLabel", dropCard)
        empty:Dock(FILL) empty:SetText("  Aucun personnage trouve")
        empty:SetTextColor(DIM) empty:SetFont(F_TXT)
        return
    end

    local rowH = 42
    dropCard:SetTall(rowH * math.min(n, 5) + 4) dropCard:SetVisible(true)

    local scroll = vgui.Create("DScrollPanel", dropCard)
    scroll:Dock(FILL) scroll:DockMargin(2, 2, 2, 2)
    MkScrollBar(scroll)

    for _, r in ipairs(results) do
        local row = vgui.Create("DButton", scroll)
        row:Dock(TOP) row:SetTall(rowH) row:DockMargin(0, 0, 0, 1)
        row:SetText("") row._lbg = 0
        row.Paint = function(self, w, h)
            local t = self:IsHovered() and 1 or 0
            self._lbg = Lerp(FrameTime() * 12, self._lbg, t)
            RNDX.Draw(S(7), 0, 0, w, h, Mix(sc1, CARD, CARD2, self._lbg))
            draw.SimpleText(r.name, F_TXT, 12, h / 2, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local subParts = {}
            if r.faction ~= "" then table.insert(subParts, r.faction) end
            if r.clan    ~= "" then table.insert(subParts, r.clan)    end
            if r.grade   ~= "" then table.insert(subParts, r.grade)   end
            draw.SimpleText(table.concat(subParts, " · "), F_TXT, w - 12, h / 2, GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function()
            dropCard:SetTall(0) dropCard:SetVisible(false)
            memPanel._OpenEditDialog(r.id, r.name, 0, "")
        end
    end
end)

net.Receive("ArkChestV2_SyncLogs", function()
    local dbId = net.ReadUInt(32)
    local container = getActiveContainer(dbId)
    if not IsValid(container) then return end
    local logPanel = container._LogPanel
    if not IsValid(logPanel) then return end
    local scroll = logPanel._LogScroll
    if not IsValid(scroll) then return end
    scroll:Clear()

    local n = net.ReadUInt(16)
    local logs = {}
    for i = 1, n do
        table.insert(logs, {
            action   = net.ReadString(),
            charName = net.ReadString(),
            _cid     = net.ReadUInt(32),
            itemID   = net.ReadString(),
            qty      = net.ReadInt(32),
            ryos     = net.ReadInt(32),
            ts       = net.ReadUInt(32),
        })
    end

    if n == 0 then
        local empty = vgui.Create("DLabel", scroll)
        empty:Dock(TOP) empty:SetTall(60)
        empty:SetText("Aucun log disponible.")
        empty:SetFont(F_TXT)
        empty:SetTextColor(DIM) empty:SetContentAlignment(5)
        return
    end

    for _, l in ipairs(logs) do
        local key = string.lower(l.action or "")
        local actionData = LOG_ACTIONS[key] or { label = l.action or "?", color = GRAY }
        local actionColor = actionData.color
        local actionLabel = actionData.label
        local dateStr = l.ts > 0 and os.date("%d/%m %H:%M:%S", l.ts) or ""

        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP) row:SetTall(54) row:DockMargin(0, 0, 0, 3)
        row.Paint = function(self, w, h)
            RNDX.Draw(S(8), 0, 0, w, h, CARD2)
            RNDX.Draw(S(6), 0, 0, S(3), h, Alpha(sc1, actionColor, 200))

            draw.SimpleText(dateStr, F_TXT, 14, 16, DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(l.charName or "?", F_TXT, 14, 38, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            surface.SetFont(F_TXT)
            local tw = select(1, surface.GetTextSize(actionLabel))
            local bw = tw + 20
            RNDX.Draw(S(7), 160, 17, bw, 22, Color(actionColor.r, actionColor.g, actionColor.b, 50))
            draw.SimpleText(actionLabel, F_TXT, 168, 28, actionColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if l.itemID and l.itemID ~= "" then
                local itemTxt = l.itemID .. (l.qty ~= 0 and (" x" .. l.qty) or "")
                draw.SimpleText(itemTxt, F_TXT, 160 + bw + 14, 28, GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            if l.ryos ~= 0 then
                local ryosTxt = (l.ryos > 0 and "+" or "") .. l.ryos .. " Ryos"
                draw.SimpleText(ryosTxt, F_TXT, w - 12, h / 2, l.ryos > 0 and SUCCESS or DANGER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end
end)

net.Receive("ArkChestV2_SyncSnaps", function()
    local dbId = net.ReadUInt(32)
    local container = getActiveContainer(dbId)
    if not IsValid(container) then return end
    local snapPanel = container._SnapPanel
    if not IsValid(snapPanel) then return end
    local scroll = snapPanel._SnapScroll
    if not IsValid(scroll) then return end
    scroll:Clear()

    local n = net.ReadUInt(8)
    local snaps = {}
    for i = 1, n do
        table.insert(snaps, {
            id    = net.ReadUInt(32),
            ryos  = net.ReadInt(32),
            sType = net.ReadString(),
            ts    = net.ReadUInt(32),
        })
    end

    if n == 0 then
        local empty = vgui.Create("DLabel", scroll)
        empty:Dock(TOP) empty:SetTall(60)
        empty:SetText("Aucune sauvegarde.")
        empty:SetFont(F_TXT)
        empty:SetTextColor(DIM) empty:SetContentAlignment(5)
        return
    end

    local isAdmin = LocalPlayer():IsSuperAdmin()

    for _, s in ipairs(snaps) do
        local dateStr = s.ts > 0 and os.date("%d/%m/%Y %H:%M:%S", s.ts) or ""
        local typeColor = s.sType == "manual" and SUCCESS or (s.sType == "rollback" and DANGER or PURPLE)

        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(isAdmin and 66 or 54)
        row:DockMargin(0, 0, 0, 4)
        row._sid = s.id

        row.Paint = function(self, w, h)
            RNDX.Draw(S(8), 0, 0, w, h, CARD2)
            RNDX.Draw(S(6), 0, 0, S(3), h, Alpha(sc1, typeColor, 200))

            draw.SimpleText(dateStr, F_TXT, 14, 16, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            surface.SetFont(F_TXT)
            local typeTxt = string.upper(s.sType or "auto")
            local tw = select(1, surface.GetTextSize(typeTxt))
            RNDX.Draw(S(7), 14, 32, tw + 18, 22, Color(typeColor.r, typeColor.g, typeColor.b, 50))
            draw.SimpleText(typeTxt, F_TXT, 22, 43, typeColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if s.ryos ~= 0 then
                draw.SimpleText(s.ryos .. " Ryos", F_TXT, w - 12, 16, GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            draw.SimpleText("#" .. s.id, F_TXT, w - 12, h - 16, DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end

        if isAdmin then
            local rollBtn = MkBtn(row, "Restaurer ce contenu", DANGER, 26)
            rollBtn:SetPos(14, 36)
            rollBtn:SetSize(200, 26)
            rollBtn.DoClick = function()
                if not CurId() then return end
                ArkChestUI.Confirm("Restaurer une sauvegarde",
                    "Remettre dans le coffre ce qui lui manque par rapport à cette sauvegarde ?\nRefusé si des objets ou des ryos en sont sortis depuis.",
                    "Restaurer", function()
                        net.Start("ArkChestV2_TriggerRollback")
                            net.WriteUInt(CurId(), 32) net.WriteUInt(s.id, 32)
                        net.SendToServer()
                    end)
            end
        end
    end
end)

