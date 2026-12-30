-- oink.industries
-- lua source: addons/ark_bdm/lua/ark_bdm/cl_interface.lua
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
local _CP = { Color(13, 17, 24, 180), Color(146, 160, 181), Color(232, 238, 246, 150), Color(255, 255, 255),
    Color(232, 238, 246), Color(26, 33, 45, 220), Color(26, 33, 45, 170), Color(0, 0, 0, 100),
    Color(19, 24, 33, 140), Color(44, 55, 74), Color(97, 110, 131), Color(245, 245, 245, 200),
    Color(255, 255, 255, 220), Color(250, 250, 250), Color(255, 255, 255, 240), Color(22, 22, 22),
    Color(255, 255, 255, 200), Color(64, 64, 64), Color(250, 250, 250, 180), Color(36, 36, 36, 240),
    Color(196, 206, 222) }

local pBDMMenu = nil
local tRegistrations = {}
local tTeams = {}
local tPlayerStats = {}
local sCurrentPanel = "registrations"

-- Palette de la charte ARK_UI (CLAUDE.md §26)
local colorPrimary = Color(232, 168, 72)
local colorSecondary = Color(244, 190, 112)
local colorSuccess = Color(76, 189, 118)
local colorDanger = Color(226, 84, 84)
local colorWarning = Color(236, 176, 70)
local colorText = Color(232, 238, 246)
local colorBackground = Color(19, 24, 33, 250)
local colorDarkPanel = Color(26, 33, 45)
local colorLightPanel = Color(34, 43, 58, 140)

local function RX(x) return x * (ScrW() / 1920) end
local function RY(y) return y * (ScrH() / 1080) end

local tFontCache = {}
local function ArkBDMFont(iSize, iWeight)
    iWeight = iWeight or 2
    local tWeightMap = {[1] = 400, [2] = 500, [3] = 600, [4] = 700}
    local iRealWeight = tWeightMap[iWeight] or 500
    local iScaledSize = math.Round(iSize * math.min(ScrW() / 1920, ScrH() / 1080))
    local sKey = "ArkBDM_" .. iScaledSize .. "_" .. iRealWeight

    if not tFontCache[sKey] then
        surface.CreateFont(sKey, {
            font = "Poppins",
            size = iScaledSize,
            weight = iRealWeight,
            antialias = true,
        })
        tFontCache[sKey] = true
    end

    return sKey
end

local function PaintArkButton(self, w, h)
    local bHovered = self:IsHovered()
    draw.RoundedBox(6, 0, 0, w, h, bHovered and Color(44, 55, 74) or Color(34, 43, 58))
    draw.RoundedBox(4, 1, 1, w - 2, h - 2, bHovered and Color(50, 50, 50) or Color(26, 33, 45))
end

net.Receive("Ark.BDM:GetNearbyRegisteredPlayers", function()
    local tPlayers = net.ReadTable()

    if Ark.BDM.OnReceiveMissionRewardPlayersCallback then
        Ark.BDM.OnReceiveMissionRewardPlayersCallback(tPlayers)
    end
    if Ark.BDM.OnReceiveNearbyRegisteredCallback then
        Ark.BDM.OnReceiveNearbyRegisteredCallback(tPlayers)
    end
    if Ark.BDM.OnReceiveDeleteDialogCallback then
        Ark.BDM.OnReceiveDeleteDialogCallback(tPlayers)
    end
end)

function Ark.BDM:CreateMainMenu(bLoad)
    if IsValid(pBDMMenu) then
        pBDMMenu:Remove()
    end

    local iStartTime = SysTime()

    pBDMMenu = vgui.Create("EditablePanel")
    pBDMMenu:SetSize(RX(1200), RY(800))
    pBDMMenu:Center()
    pBDMMenu:MakePopup()
    pBDMMenu:SetAlpha(0)
    pBDMMenu:AlphaTo(255, 0.3)

    function pBDMMenu:Paint(w, h)
        Derma_DrawBackgroundBlur(pBDMMenu, iStartTime)
        draw.RoundedBox(8, 0, 0, w, h, colorBackground)
    end

    function pBDMMenu:PaintOver(w, h)
        if bLoad then
            self:DrawLoadingState(w, h)
        end
    end

    function pBDMMenu:DrawLoadingState(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0, 0, 0, 180))

        draw.SimpleText("CHARGEMENT DES DONNEES...", ArkBDMFont(40, 4), w / 2, h / 2 - RY(40), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Veuillez patienter pendant la synchronisation", ArkBDMFont(25, 2), w / 2, h / 2, Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local fTime = SysTime() * 2
        local iRadius = RY(20)
        local iCenterX = w / 2
        local iCenterY = h / 2 + RY(60)

        for i = 0, 7 do
            local fAngle = (i / 8) * math.pi * 2 + fTime
            local fAlpha = ((math.sin(fTime * 2 + (i / 8) * math.pi * 2) + 1) / 2) * 255
            local iX = iCenterX + math.cos(fAngle) * iRadius
            local iY = iCenterY + math.sin(fAngle) * iRadius

            draw.RoundedBox(0, iX - RX(3), iY - RY(3), RX(6), RY(6), Color(255, 255, 255, fAlpha))
        end
    end

    if bLoad then
        return
    end

    local pNavbar = vgui.Create("DPanel", pBDMMenu)
    pNavbar:Dock(TOP)
    pNavbar:SetTall(RY(90))
    function pNavbar:Paint(w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, _CP[1], true, true, false, false)

        local sPlayerVillage = LocalPlayer():GetNetworkVar("sVillage", "Konoha")
        local sTitle = "BUREAU DES MISSIONS - " .. string.upper(sPlayerVillage)

        draw.SimpleText(sTitle, ArkBDMFont(40, 4), RX(40), h / 2 - RY(27), color_white)
        draw.SimpleText("Menu de gestion BDM", ArkBDMFont(25, 2), RX(40), h / 2 + RY(2), color_white)
    end

    local pClose = vgui.Create("DButton", pNavbar)
    pClose:SetSize(RY(32), RY(32))
    pClose:SetY(pNavbar:GetTall() / 2 - pClose:GetTall() / 2)
    pClose:SetX(pBDMMenu:GetWide() - pClose:GetWide() - RX(25))
    pClose:SetText("")
    function pClose:Paint(w, h)
        local color = self:IsHovered() and Color(240, 122, 122) or Color(146, 160, 181)
        draw.SimpleText("X", ArkBDMFont(20, 4), w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function pClose:DoClick()
        pBDMMenu:AlphaTo(0, 0.3, 0, function()
            if IsValid(pBDMMenu) then pBDMMenu:Remove() end
        end)
    end

    local pContent = vgui.Create("DPanel", pBDMMenu)
    pContent:Dock(FILL)
    pContent:DockMargin(RX(25), RY(25), RX(25), RY(25))
    pContent.Paint = nil

    local pSidebar = vgui.Create("DPanel", pContent)
    pSidebar:Dock(LEFT)
    pSidebar:SetWide(RX(280))
    function pSidebar:Paint(w, h)
        draw.RoundedBox(10, 0, 0, w, h, colorLightPanel)
        draw.RoundedBox(8, RX(2), RY(2), w - RX(4), h - RY(4), colorDarkPanel)
    end

    local pMainContent = vgui.Create("DPanel", pContent)
    pMainContent:Dock(FILL)
    pMainContent:DockMargin(RX(15), 0, 0, 0)
    function pMainContent:Paint(w, h)
        draw.RoundedBox(10, 0, 0, w, h, colorLightPanel)
        draw.RoundedBox(8, RX(2), RY(2), w - RX(4), h - RY(4), colorDarkPanel)
    end

    local tMenuButtons = {
        {text = "INSCRIPTIONS", func = function() sCurrentPanel = "registrations" self:ShowRegistrationsPanel(pMainContent) end},
        {text = "EQUIPES", func = function() sCurrentPanel = "teams" self:ShowTeamsPanel(pMainContent) end},
        {text = "MISSIONS", func = function() sCurrentPanel = "missions" self:ShowMissionsPanel(pMainContent) end},
        {text = "STATISTIQUES", func = function() sCurrentPanel = "stats" self:ShowStatsPanel(pMainContent) end}
    }

    local pSidebarContainer = vgui.Create("DPanel", pSidebar)
    pSidebarContainer:Dock(FILL)
    pSidebarContainer:DockMargin(RX(15), RY(15), RX(15), RY(15))
    pSidebarContainer.Paint = nil

    for i, tButton in ipairs(tMenuButtons) do
        local pButton = vgui.Create("DButton", pSidebarContainer)
        pButton:Dock(TOP)
        pButton:DockMargin(0, 0, 0, RY(10))
        pButton:SetTall(RY(50))
        pButton:SetText("")
        pButton.iHoverLerp = 0

        function pButton:Paint(w, h)
            PaintArkButton(self, w, h)
            local textColor = self:IsHovered() and color_white or Color(146, 160, 181)
            draw.SimpleText(tButton.text, ArkBDMFont(35, 4), RX(20), h / 2, textColor, 0, 1)
        end

        pButton.DoClick = tButton.func
    end

    self:ShowRegistrationsPanel(pMainContent)
end

function Ark.BDM:ShowRegistrationsPanel(pParent)
    pParent:Clear()

    local pContainer = vgui.Create("DPanel", pParent)
    pContainer:Dock(FILL)
    pContainer:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pContainer.Paint = nil

    local pTitle = vgui.Create("DPanel", pContainer)
    pTitle:Dock(TOP)
    pTitle:SetTall(RY(60))
    pTitle:DockMargin(0, 0, 0, RY(10))
    function pTitle:Paint(w, h)
        draw.SimpleText("GESTION DES INSCRIPTIONS", ArkBDMFont(35, 4), 0, RY(10), color_white)
        draw.SimpleText("Gerer les inscriptions au Bureau des Missions", ArkBDMFont(22, 2), 0, RY(40), _CP[2])
    end

    local pButtonsPanel = vgui.Create("DPanel", pContainer)
    pButtonsPanel:Dock(TOP)
    pButtonsPanel:SetTall(RY(60))
    pButtonsPanel:DockMargin(0, 0, 0, RY(15))
    pButtonsPanel.Paint = nil

    local pCreateBtn = vgui.Create("DButton", pButtonsPanel)
    pCreateBtn:Dock(LEFT)
    pCreateBtn:SetWide(RX(180))
    pCreateBtn:DockMargin(0, RY(10), RX(10), RY(10))
    pCreateBtn:SetText("")
    function pCreateBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("NOUVELLE INSCRIPTION", ArkBDMFont(22, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCreateBtn.DoClick = function()
        self:ShowCreateRegistrationDialog()
    end

    local pDeleteBtn = vgui.Create("DButton", pButtonsPanel)
    pDeleteBtn:Dock(LEFT)
    pDeleteBtn:SetWide(RX(180))
    pDeleteBtn:DockMargin(0, RY(10), RX(10), RY(10))
    pDeleteBtn:SetText("")
    function pDeleteBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("SUPPRIMER INSCRIPTION", ArkBDMFont(22, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pDeleteBtn.DoClick = function()
        self:ShowDeleteRegistrationDialog()
    end

    local pUpdateRankBtn = vgui.Create("DButton", pButtonsPanel)
    pUpdateRankBtn:Dock(LEFT)
    pUpdateRankBtn:SetWide(RX(180))
    pUpdateRankBtn:DockMargin(0, RY(10), RX(10), RY(10))
    pUpdateRankBtn:SetText("")
    function pUpdateRankBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("METTRE A JOUR RANG/CARTE", ArkBDMFont(22, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pUpdateRankBtn.DoClick = function()
        self:ShowUpdateRankDialog()
    end

    local pListContainer = vgui.Create("DPanel", pContainer)
    pListContainer:Dock(FILL)
    function pListContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[3])
        draw.RoundedBox(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[4])
    end

    local pList = vgui.Create("DListView", pListContainer)
    pList:Dock(FILL)
    pList:DockMargin(RX(8), RY(8), RX(8), RY(8))
    pList:AddColumn("ID Personnage")
    pList:AddColumn("Nom")
    pList:AddColumn("Village")
    pList:AddColumn("Rang")
    pList:AddColumn("Type Carte")
    pList:AddColumn("Equipe")
    pList:AddColumn("Date Inscription")

    function pList:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[5])
    end

    for iCharId, tRegistration in pairs(tRegistrations) do
        local sTeamName = "Aucune"
        if tRegistration.iTeam and tTeams[tRegistration.iTeam] then
            sTeamName = tTeams[tRegistration.iTeam].sName
        end

        local sCardType = tRegistration.sCardType or "Bronze"
        local sDate = os.date("%d/%m/%Y", tRegistration.iTimestamp)
        pList:AddLine(iCharId, tRegistration.sName, tRegistration.sVillage, tRegistration.sNinjaRank, sCardType, sTeamName, sDate)
    end
end

function Ark.BDM:ShowCreateRegistrationDialog()
    local iStartTime = SysTime()

    local pDialog = vgui.Create("EditablePanel")
    pDialog:SetSize(RX(500), RY(400))
    pDialog:Center()
    pDialog:MakePopup()
    pDialog:SetAlpha(0)
    pDialog:AlphaTo(255, 0.3)

    function pDialog:Paint(w, h)
        Derma_DrawBackgroundBlur(pDialog, iStartTime)
        draw.RoundedBox(8, 0, 0, w, h, colorBackground)
    end

    local pTitleBar = vgui.Create("DPanel", pDialog)
    pTitleBar:Dock(TOP)
    pTitleBar:SetTall(RY(50))
    function pTitleBar:Paint(w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, _CP[1], true, true, false, false)
        draw.SimpleText("NOUVELLE INSCRIPTION BDM", ArkBDMFont(25, 4), RX(20), h / 2, color_white, 0, 1)
    end

    local pClose = vgui.Create("DButton", pTitleBar)
    pClose:SetSize(RY(30), RY(30))
    pClose:SetPos(pDialog:GetWide() - RY(40), RY(10))
    pClose:SetText("")
    function pClose:Paint(w, h)
        local color = self:IsHovered() and Color(240, 122, 122) or Color(146, 160, 181)
        draw.SimpleText("X", ArkBDMFont(16, 4), w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function pClose:DoClick()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pPanel = vgui.Create("DPanel", pDialog)
    pPanel:Dock(FILL)
    pPanel:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pPanel.Paint = nil

    local pInfoPanel = vgui.Create("DPanel", pPanel)
    pInfoPanel:Dock(TOP)
    pInfoPanel:SetTall(RY(60))
    pInfoPanel:DockMargin(0, 0, 0, RY(15))
    function pInfoPanel:Paint(w, h)
        draw.SimpleText("Selectionnez un joueur non-inscrit dans un rayon de 300 unites.", ArkBDMFont(20, 2), 0, 0, _CP[2])
        draw.SimpleText("Ses informations seront recuperees automatiquement.", ArkBDMFont(20, 2), 0, RY(25), _CP[2])
    end

    local pPlayerLabel = vgui.Create("DPanel", pPanel)
    pPlayerLabel:Dock(TOP)
    pPlayerLabel:SetTall(RY(25))
    pPlayerLabel:DockMargin(0, 0, 0, RY(5))
    function pPlayerLabel:Paint(w, h)
        draw.SimpleText("JOUEUR A PROXIMITE:", ArkBDMFont(22, 3), 0, 0, color_white)
    end

    local pPlayerPanel = vgui.Create("DPanel", pPanel)
    pPlayerPanel:Dock(TOP)
    pPlayerPanel:SetTall(RY(35))
    pPlayerPanel:DockMargin(0, 0, 0, RY(15))
    pPlayerPanel.Paint = nil

    local pPlayerCombo = vgui.Create("DComboBox", pPlayerPanel)
    pPlayerCombo:Dock(LEFT)
    pPlayerCombo:SetWide(RX(300))
    pPlayerCombo:SetText("Selectionner un joueur...")
    pPlayerCombo:SetFont(ArkBDMFont(18))
    pPlayerCombo:SetTextColor(color_white)
    function pPlayerCombo:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[6])
    end
    function pPlayerCombo:PaintMenu(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(26, 33, 45, 220))
    end
    function pPlayerCombo:OnMenuOpened(vMenu)
        if not IsValid(vMenu) then return end
        vMenu.Paint = self.PaintMenu
        for i = 1, math.huge do
            local vSubOption = vMenu:GetChild(i)
            if not IsValid(vSubOption) then break end
            vSubOption:SetTextColor(color_white)
            vSubOption:SetFont(ArkBDMFont(18))
        end
    end

    local pRefreshBtn = vgui.Create("DButton", pPlayerPanel)
    pRefreshBtn:Dock(RIGHT)
    pRefreshBtn:SetWide(RX(120))
    pRefreshBtn:SetText("")
    pRefreshBtn:DockMargin(RX(10), 0, 0, 0)
    function pRefreshBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ACTUALISER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local iSelectedCharId = 0

    local function RefreshNearbyPlayers()
        pPlayerCombo:Clear()
        pPlayerCombo:AddChoice("Chargement...", 0)
        iSelectedCharId = 0

        net.Start("Ark.BDM:GetNearbyUnregisteredPlayers")
        net.SendToServer()
    end

    if not Ark.BDM.bNearbyUnregisteredReceiverSet then
        Ark.BDM.bNearbyUnregisteredReceiverSet = true
        net.Receive("Ark.BDM:GetNearbyUnregisteredPlayers", function()
            local tNearbyPlayers = net.ReadTable()
            if Ark.BDM.OnReceiveNearbyUnregisteredCallback then
                Ark.BDM.OnReceiveNearbyUnregisteredCallback(tNearbyPlayers)
            end
        end)
    end

    Ark.BDM.OnReceiveNearbyUnregisteredCallback = function(tNearbyPlayers)
        if not IsValid(pPlayerCombo) then return end

        pPlayerCombo:Clear()
        iSelectedCharId = 0

        if #tNearbyPlayers == 0 then
            pPlayerCombo:AddChoice("Aucun joueur non-inscrit a proximite", 0)
        else
            for _, tPlayerData in ipairs(tNearbyPlayers) do
                local sDisplayName = tPlayerData.sPlayerName .. " (ID: " .. tPlayerData.iCharId .. ") [" .. tPlayerData.fDistance .. "m]"
                pPlayerCombo:AddChoice(sDisplayName, tPlayerData.iCharId)
            end
        end
    end

    pPlayerCombo.OnSelect = function(self, index, value, data)
        iSelectedCharId = data or 0
    end

    pRefreshBtn.DoClick = function()
        RefreshNearbyPlayers()
    end

    local pCardTypeLabel = vgui.Create("DPanel", pPanel)
    pCardTypeLabel:Dock(TOP)
    pCardTypeLabel:SetTall(RY(25))
    pCardTypeLabel:DockMargin(0, 0, 0, RY(5))
    function pCardTypeLabel:Paint(w, h)
        draw.SimpleText("TYPE DE CARTE:", ArkBDMFont(22, 3), 0, 0, color_white)
    end

    local pCardTypePanel = vgui.Create("DPanel", pPanel)
    pCardTypePanel:Dock(TOP)
    pCardTypePanel:SetTall(RY(35))
    pCardTypePanel:DockMargin(0, 0, 0, RY(15))
    pCardTypePanel.Paint = nil

    local pCardTypeCombo = vgui.Create("DComboBox", pCardTypePanel)
    pCardTypeCombo:Dock(LEFT)
    pCardTypeCombo:SetWide(RX(300))
    pCardTypeCombo:SetText("Selectionner un type de carte...")
    pCardTypeCombo:SetFont(ArkBDMFont(18))
    pCardTypeCombo:SetTextColor(color_white)
    function pCardTypeCombo:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[6])
    end
    function pCardTypeCombo:PaintMenu(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(26, 33, 45, 220))
    end
    function pCardTypeCombo:OnMenuOpened(vMenu)
        if not IsValid(vMenu) then return end
        vMenu.Paint = self.PaintMenu
        for i = 1, math.huge do
            local vSubOption = vMenu:GetChild(i)
            if not IsValid(vSubOption) then break end
            vSubOption:SetTextColor(color_white)
            vSubOption:SetFont(ArkBDMFont(18))
        end
    end

    pCardTypeCombo:AddChoice("Bronze", "Bronze")
    pCardTypeCombo:AddChoice("Argent", "Argent")
    pCardTypeCombo:AddChoice("Or", "Or")
    pCardTypeCombo:AddChoice("VIP", "VIP")

    local sSelectedCardType = "Bronze"
    pCardTypeCombo.OnSelect = function(self, index, value, data)
        sSelectedCardType = data
    end

    RefreshNearbyPlayers()

    local pButtonsPanel = vgui.Create("DPanel", pPanel)
    pButtonsPanel:Dock(BOTTOM)
    pButtonsPanel:SetTall(RY(50))
    pButtonsPanel:DockMargin(0, RY(20), 0, 0)
    pButtonsPanel.Paint = nil

    local pCreateBtn = vgui.Create("DButton", pButtonsPanel)
    pCreateBtn:Dock(LEFT)
    pCreateBtn:SetWide(RX(180))
    pCreateBtn:SetText("")
    pCreateBtn:DockMargin(0, RY(10), RX(10), RY(10))
    function pCreateBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("INSCRIRE AU BDM", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCreateBtn.DoClick = function()
        if not iSelectedCharId or iSelectedCharId == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner un joueur.")
            return
        end

        net.Start("Ark.BDM:CreateRegistrationWithCardType")
            net.WriteUInt(iSelectedCharId, 32)
            net.WriteString(sSelectedCardType)
        net.SendToServer()

        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)

        timer.Simple(0.5, function()
            if IsValid(pBDMMenu) then
                self:RefreshMainMenu()
            end
        end)
    end

    local pCancelBtn = vgui.Create("DButton", pButtonsPanel)
    pCancelBtn:Dock(RIGHT)
    pCancelBtn:SetWide(RX(120))
    pCancelBtn:SetText("")
    pCancelBtn:DockMargin(RX(10), RY(10), 0, RY(10))
    function pCancelBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ANNULER", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCancelBtn.DoClick = function()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end
end

function Ark.BDM:ShowTeamsPanel(pParent)
    pParent:Clear()

    local pContainer = vgui.Create("DPanel", pParent)
    pContainer:Dock(FILL)
    pContainer:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pContainer.Paint = nil

    local pTitle = vgui.Create("DPanel", pContainer)
    pTitle:Dock(TOP)
    pTitle:SetTall(RY(60))
    pTitle:DockMargin(0, 0, 0, RY(10))
    function pTitle:Paint(w, h)
        draw.SimpleText("GESTION DES EQUIPES", ArkBDMFont(35, 4), 0, RY(10), color_white)
        draw.SimpleText("Creer et gerer les equipes ninja", ArkBDMFont(22, 2), 0, RY(40), _CP[2])
    end

    local pButtonsPanel = vgui.Create("DPanel", pContainer)
    pButtonsPanel:Dock(TOP)
    pButtonsPanel:SetTall(RY(60))
    pButtonsPanel:DockMargin(0, 0, 0, RY(15))
    pButtonsPanel.Paint = nil

    local pListContainer = vgui.Create("DPanel", pContainer)
    pListContainer:Dock(FILL)
    function pListContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[3])
        draw.RoundedBox(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[4])
    end

    local pList = vgui.Create("DListView", pListContainer)
    pList:Dock(FILL)
    pList:DockMargin(RX(8), RY(8), RX(8), RY(8))
    pList:AddColumn("ID Equipe")
    pList:AddColumn("Nom")
    pList:AddColumn("Membres")
    pList:AddColumn("Points de Merite")
    pList:AddColumn("Date Creation")

    function pList:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[5])
    end

    local pCreateBtn = vgui.Create("DButton", pButtonsPanel)
    pCreateBtn:Dock(LEFT)
    pCreateBtn:SetWide(RX(140))
    pCreateBtn:SetText("")
    pCreateBtn:DockMargin(0, RY(10), RX(10), RY(10))
    function pCreateBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("CREER EQUIPE", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCreateBtn.DoClick = function()
        self:ShowCreateTeamDialog()
    end

    local pDeleteBtn = vgui.Create("DButton", pButtonsPanel)
    pDeleteBtn:Dock(LEFT)
    pDeleteBtn:SetWide(RX(160))
    pDeleteBtn:SetText("")
    pDeleteBtn:DockMargin(0, RY(10), RX(10), RY(10))
    function pDeleteBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("DISSOUDRE EQUIPE", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pDeleteBtn.DoClick = function()
        local tSelectedLines = pList:GetSelected()
        if #tSelectedLines == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner une equipe.")
            return
        end

        local iTeamId = tSelectedLines[1]:GetValue(1)
        local sTeamName = tSelectedLines[1]:GetValue(2)

        Derma_Query("Etes-vous sur de vouloir dissoudre l'equipe '" .. sTeamName .. "' ?",
                    "Confirmer la dissolution",
                    "Oui", function()
                        net.Start("Ark.BDM:DeleteTeam")
                            net.WriteUInt(iTeamId, 32)
                        net.SendToServer()

                        timer.Simple(0.5, function()
                            if IsValid(pBDMMenu) then
                                self:RefreshMainMenu()
                            end
                        end)
                    end,
                    "Non")
    end

    local pManageBtn = vgui.Create("DButton", pButtonsPanel)
    pManageBtn:Dock(LEFT)
    pManageBtn:SetWide(RX(160))
    pManageBtn:SetText("")
    pManageBtn:DockMargin(0, RY(10), RX(10), RY(10))
    function pManageBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("GERER MEMBRES", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pManageBtn.DoClick = function()
        local tSelectedLines = pList:GetSelected()
        if #tSelectedLines == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner une equipe.")
            return
        end

        local iTeamId = tSelectedLines[1]:GetValue(1)
        local sTeamName = tSelectedLines[1]:GetValue(2)
        self:ShowTeamMemberManagementDialog(iTeamId, sTeamName)
    end

    for iTeamId, tTeam in pairs(tTeams) do
        local iMemberCount = table.Count(tTeam.tMembers)
        local sDate = os.date("%d/%m/%Y", tTeam.iCreationTime or 0)

        pList:AddLine(iTeamId, tTeam.sName, iMemberCount .. "/5", tTeam.iTotalPM or 0, sDate)
    end
end

function Ark.BDM:ShowMissionsPanel(pParent)
    pParent:Clear()

    local pContainer = vgui.Create("DPanel", pParent)
    pContainer:Dock(FILL)
    pContainer:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pContainer.Paint = nil

    local pTitle = vgui.Create("DPanel", pContainer)
    pTitle:Dock(TOP)
    pTitle:SetTall(RY(60))
    pTitle:DockMargin(0, 0, 0, RY(10))
    function pTitle:Paint(w, h)
        draw.SimpleText("VALIDATION DES MISSIONS", ArkBDMFont(35, 4), 0, RY(10), color_white)
        draw.SimpleText("Valider les missions accomplies par les ninjas", ArkBDMFont(22, 2), 0, RY(40), _CP[2])
    end

    local pPredefinedPanel = vgui.Create("DPanel", pContainer)
    pPredefinedPanel:Dock(FILL)
    pPredefinedPanel:DockMargin(0, 0, 0, 0)
    function pPredefinedPanel:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[7])
    end

    local pPredefinedTitle = vgui.Create("DPanel", pPredefinedPanel)
    pPredefinedTitle:Dock(TOP)
    pPredefinedTitle:SetTall(RY(40))
    pPredefinedTitle:DockMargin(RX(15), RY(15), RX(15), RY(10))
    function pPredefinedTitle:Paint(w, h)
        draw.SimpleText("MISSIONS STANDARDS", ArkBDMFont(28, 4), 0, 0, color_white)
    end

    local tMissionRanks = {"D", "C", "B", "A", "S"}
    local tMissionColors = {
        D = Color(146, 160, 181),
        C = Color(86, 152, 230),
        B = Color(76, 189, 118),
        A = Color(236, 176, 70),
        S = Color(226, 84, 84)
    }

    local pMissionsContainer = vgui.Create("DPanel", pPredefinedPanel)
    pMissionsContainer:Dock(FILL)
    pMissionsContainer:DockMargin(RX(15), 0, RX(15), RY(15))
    pMissionsContainer.Paint = nil

    local iButtonsPerRow = 3
    local iRows = math.ceil(#tMissionRanks / iButtonsPerRow)

    for iRow = 1, iRows do
        local pRowPanel = vgui.Create("DPanel", pMissionsContainer)
        pRowPanel:Dock(TOP)
        pRowPanel:SetTall(RY(120))
        pRowPanel:DockMargin(0, 0, 0, RY(10))
        pRowPanel.Paint = nil

        local iStartIndex = (iRow - 1) * iButtonsPerRow + 1
        local iEndIndex = math.min(iStartIndex + iButtonsPerRow - 1, #tMissionRanks)
        local iButtonsInRow = iEndIndex - iStartIndex + 1

        for iButtonIndex = iStartIndex, iEndIndex do
            local sRank = tMissionRanks[iButtonIndex]
            local tReward = Ark.BDM.Config["tMissionRewards"][sRank]
            local tColor = tMissionColors[sRank]

            local pMissionBtn = vgui.Create("DButton", pRowPanel)
            pMissionBtn:Dock(LEFT)

            local iButtonWidth = math.max(RX(200), (pRowPanel:GetWide() - RX(10) * (iButtonsInRow - 1)) / iButtonsInRow)
            pMissionBtn:SetWide(iButtonWidth)
            if iButtonIndex < iEndIndex then
                pMissionBtn:DockMargin(0, 0, RX(10), 0)
            end
            pMissionBtn:SetText("")
            pMissionBtn.iHoverLerp = 0

            function pMissionBtn:Paint(w, h)
                self.iHoverLerp = Lerp(FrameTime() * 8, self.iHoverLerp, self:IsHovered() and 1 or 0)

                local color = ColorAlpha(tColor, 200 + self.iHoverLerp * 55)
                draw.RoundedBox(8, 0, 0, w, h, color)

                draw.RoundedBoxEx(8, 0, 0, w, RY(30), _CP[8], true, true, false, false)
                draw.SimpleText("MISSION " .. sRank, ArkBDMFont(24, 4), w/2, RY(15), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                draw.SimpleText(tReward.ryos .. " Ryos", ArkBDMFont(18, 2), w/2, RY(50), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(tReward.pm_ninja .. " PM Ninja", ArkBDMFont(16, 2), w/2, RY(75), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(tReward.pm_team .. " PM Equipe", ArkBDMFont(16, 2), w/2, RY(95), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            pMissionBtn.DoClick = function()
                self:ShowMissionRewardDialog(sRank)
            end
        end
    end
end

function Ark.BDM:ShowMissionRewardDialog(sMissionRank)
    local iStartTime = SysTime()

    local pDialog = vgui.Create("EditablePanel")
    pDialog:SetSize(RX(550), RY(450))
    pDialog:Center()
    pDialog:MakePopup()
    pDialog:SetAlpha(0)
    pDialog:AlphaTo(255, 0.3)

    function pDialog:Paint(w, h)
        Derma_DrawBackgroundBlur(pDialog, iStartTime)
        draw.RoundedBox(8, 0, 0, w, h, colorBackground)
    end

    local pTitleBar = vgui.Create("DPanel", pDialog)
    pTitleBar:Dock(TOP)
    pTitleBar:SetTall(RY(50))
    function pTitleBar:Paint(w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, _CP[1], true, true, false, false)
        draw.SimpleText("VALIDER MISSION " .. sMissionRank, ArkBDMFont(25, 4), RX(20), h / 2, color_white, 0, 1)
    end

    local pClose = vgui.Create("DButton", pTitleBar)
    pClose:SetSize(RY(30), RY(30))
    pClose:SetPos(pDialog:GetWide() - RY(40), RY(10))
    pClose:SetText("")
    function pClose:Paint(w, h)
        local color = self:IsHovered() and Color(240, 122, 122) or Color(146, 160, 181)
        draw.SimpleText("X", ArkBDMFont(16, 4), w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function pClose:DoClick()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pPanel = vgui.Create("DPanel", pDialog)
    pPanel:Dock(FILL)
    pPanel:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pPanel.Paint = nil

    local pLabel = vgui.Create("DPanel", pPanel)
    pLabel:Dock(TOP)
    pLabel:SetTall(RY(50))
    pLabel:DockMargin(0, 0, 0, RY(10))
    function pLabel:Paint(w, h)
        draw.SimpleText("SELECTIONNEZ LES JOUEURS QUI ONT PARTICIPE A LA MISSION:", ArkBDMFont(20, 3), 0, 0, color_white)
        draw.SimpleText("Joueurs inscrits dans un rayon de 300 unites", ArkBDMFont(16, 2), 0, RY(25), _CP[2])
    end

    local pRefreshPanel = vgui.Create("DPanel", pPanel)
    pRefreshPanel:Dock(TOP)
    pRefreshPanel:SetTall(RY(40))
    pRefreshPanel:DockMargin(0, 0, 0, RY(10))
    pRefreshPanel.Paint = nil

    local pRefreshBtn = vgui.Create("DButton", pRefreshPanel)
    pRefreshBtn:Dock(RIGHT)
    pRefreshBtn:SetWide(RX(120))
    pRefreshBtn:SetText("")
    pRefreshBtn:DockMargin(0, RY(5), 0, RY(5))
    function pRefreshBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ACTUALISER", ArkBDMFont(16, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local pListContainer = vgui.Create("DPanel", pPanel)
    pListContainer:Dock(FILL)
    pListContainer:DockMargin(0, 0, 0, RY(10))
    function pListContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[7])
    end

    local pScrollPanel = vgui.Create("DScrollPanel", pListContainer)
    pScrollPanel:Dock(FILL)
    pScrollPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))

    local vbar = pScrollPanel:GetVBar()
    function vbar:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[9])
    end
    function vbar.btnUp:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[10])
    end
    function vbar.btnDown:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[10])
    end
    function vbar.btnGrip:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[11])
    end

    local tSelectedPlayers = {}
    local tNearbyPlayers = {}

    local function RefreshNearbyRegisteredPlayers()
        pScrollPanel:Clear()
        tSelectedPlayers = {}
        tNearbyPlayers = {}

        local pLoadingLabel = vgui.Create("DLabel", pScrollPanel)
        pLoadingLabel:Dock(TOP)
        pLoadingLabel:SetTall(RY(40))
        pLoadingLabel:SetText("Chargement des joueurs a proximite...")
        pLoadingLabel:SetFont(ArkBDMFont(18, 2))
        pLoadingLabel:SetTextColor(Color(146, 160, 181))
        pLoadingLabel:SetContentAlignment(5)

        net.Start("Ark.BDM:GetNearbyRegisteredPlayers")
        net.SendToServer()
    end

    local function CreatePlayerList(tPlayers)
        if not IsValid(pScrollPanel) then return end

        pScrollPanel:Clear()
        tSelectedPlayers = {}

        if #tPlayers == 0 then
            local pNoPlayersLabel = vgui.Create("DLabel", pScrollPanel)
            pNoPlayersLabel:Dock(TOP)
            pNoPlayersLabel:SetTall(RY(40))
            pNoPlayersLabel:SetText("Aucun joueur inscrit a proximite")
            pNoPlayersLabel:SetFont(ArkBDMFont(18, 2))
            pNoPlayersLabel:SetTextColor(Color(146, 160, 181))
            pNoPlayersLabel:SetContentAlignment(5)
            return
        end

        for _, tPlayerData in ipairs(tPlayers) do
            local pPlayerPanel = vgui.Create("DButton", pScrollPanel)
            pPlayerPanel:Dock(TOP)
            pPlayerPanel:SetTall(RY(50))
            pPlayerPanel:DockMargin(0, 0, 0, RY(5))
            pPlayerPanel:SetText("")
            pPlayerPanel.bSelected = false
            pPlayerPanel.iCharId = tPlayerData.iCharId

            function pPlayerPanel:Paint(w, h)
                local baseColor = Color(26, 33, 45)
                local selectedColor = Color(86, 152, 230, 150)
                local hoverColor = Color(34, 43, 58)

                local bgColor = baseColor
                if self.bSelected then
                    bgColor = selectedColor
                elseif self:IsHovered() then
                    bgColor = hoverColor
                end

                draw.RoundedBox(6, 0, 0, w, h, bgColor)

                draw.SimpleText(tPlayerData.sName, ArkBDMFont(20, 3), RX(15), RY(8), color_white)
                draw.SimpleText("ID: " .. tPlayerData.iCharId .. " | " .. tPlayerData.sVillage .. " | " .. tPlayerData.sNinjaRank,
                               ArkBDMFont(16, 2), RX(15), RY(28), _CP[2])

                local sDistance = string.format("%.1fm", tPlayerData.fDistance)
                draw.SimpleText(sDistance, ArkBDMFont(16, 2), w - RX(15), h / 2, _CP[2], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            function pPlayerPanel:DoClick()
                self.bSelected = not self.bSelected

                if self.bSelected then
                    tSelectedPlayers[self.iCharId] = true
                else
                    tSelectedPlayers[self.iCharId] = nil
                end
            end
        end
    end

    Ark.BDM.OnReceiveMissionRewardPlayersCallback = function(tPlayers)
        tNearbyPlayers = tPlayers
        CreatePlayerList(tPlayers)
    end

    pRefreshBtn.DoClick = function()
        RefreshNearbyRegisteredPlayers()
    end

    RefreshNearbyRegisteredPlayers()

    local pButtonsPanel = vgui.Create("DPanel", pPanel)
    pButtonsPanel:Dock(BOTTOM)
    pButtonsPanel:SetTall(RY(50))
    pButtonsPanel.Paint = nil

    local pValidateBtn = vgui.Create("DButton", pButtonsPanel)
    pValidateBtn:Dock(LEFT)
    pValidateBtn:SetWide(RX(150))
    pValidateBtn:SetText("")
    pValidateBtn:DockMargin(0, RY(10), RX(10), RY(10))
    function pValidateBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("VALIDER MISSION", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pValidateBtn.DoClick = function()
        local tCharIds = {}
        for iCharId, _ in pairs(tSelectedPlayers) do
            table.insert(tCharIds, iCharId)
        end

        if #tCharIds == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner au moins un joueur.")
            return
        end

        net.Start("Ark.BDM:GiveMissionReward")
            net.WriteString(sMissionRank)
            net.WriteUInt(#tCharIds, 8)
            for _, iCharId in ipairs(tCharIds) do
                net.WriteUInt(iCharId, 32)
            end
        net.SendToServer()

        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pCancelBtn = vgui.Create("DButton", pButtonsPanel)
    pCancelBtn:Dock(RIGHT)
    pCancelBtn:SetWide(RX(100))
    pCancelBtn:SetText("")
    pCancelBtn:DockMargin(RX(10), RY(10), 0, RY(10))
    function pCancelBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ANNULER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCancelBtn.DoClick = function()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end
end

function Ark.BDM:ShowStatsPanel(pParent)
    pParent:Clear()

    local pContainer = vgui.Create("DPanel", pParent)
    pContainer:Dock(FILL)
    pContainer:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pContainer.Paint = nil

    local pTitle = vgui.Create("DPanel", pContainer)
    pTitle:Dock(TOP)
    pTitle:SetTall(RY(60))
    pTitle:DockMargin(0, 0, 0, RY(10))
    function pTitle:Paint(w, h)
        draw.SimpleText("STATISTIQUES DES JOUEURS ET EQUIPE", ArkBDMFont(35, 4), 0, RY(10), color_white)
        draw.SimpleText("Consulter les statistiques des joueurs et equipes", ArkBDMFont(22, 2), 0, RY(40), _CP[2])
    end

    local pTabs = vgui.Create("DPropertySheet", pContainer)
    pTabs:Dock(FILL)
    pTabs:DockMargin(0, 0, 0, 0)

    function pTabs:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[12])
        draw.RoundedBox(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[13])
    end

    local pPlayersPanel = vgui.Create("DPanel")
    function pPlayersPanel:Paint(w, h)
        draw.RoundedBox(6, 0, 0, w, h, _CP[14])
    end

    local pPlayersContainer = vgui.Create("DPanel", pPlayersPanel)
    pPlayersContainer:Dock(FILL)
    pPlayersContainer:DockMargin(RX(2), RY(2), RX(2), RY(2))
    function pPlayersContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[3])
        draw.RoundedBox(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[4])
    end

    local pPlayersList = vgui.Create("DListView", pPlayersContainer)
    pPlayersList:Dock(FILL)
    pPlayersList:DockMargin(RX(8), RY(8), RX(8), RY(8))
    pPlayersList:AddColumn("ID")
    pPlayersList:AddColumn("Nom")
    pPlayersList:AddColumn("Village")
    pPlayersList:AddColumn("PM Personnel")
    pPlayersList:AddColumn("PM Equipe")
    pPlayersList:AddColumn("Total PM")

    function pPlayersList:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[5])
    end

    for iCharId, tStats in pairs(tPlayerStats) do
        local tRegistration = tRegistrations[iCharId]
        if tRegistration then
            local sName = tRegistration.sName
            local iTotalPM = (tStats.iPersonalPM or 0) + (tStats.iTeamPM or 0)

            pPlayersList:AddLine(iCharId, sName, tRegistration.sVillage, tStats.iPersonalPM or 0, tStats.iTeamPM or 0, iTotalPM)
        end
    end

    pTabs:AddSheet("      Joueurs      .", pPlayersPanel)

    local pTeamsPanel = vgui.Create("DPanel")
    function pTeamsPanel:Paint(w, h)
        draw.RoundedBox(6, 0, 0, w, h, _CP[14])
    end

    local pTeamsContainer = vgui.Create("DPanel", pTeamsPanel)
    pTeamsContainer:Dock(FILL)
    pTeamsContainer:DockMargin(RX(2), RY(2), RX(2), RY(2))
    function pTeamsContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[3])
        draw.RoundedBox(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[4])
    end

    local pTeamsList = vgui.Create("DListView", pTeamsContainer)
    pTeamsList:Dock(FILL)
    pTeamsList:DockMargin(RX(8), RY(8), RX(8), RY(8))
    pTeamsList:AddColumn("Nom Equipe")
    pTeamsList:AddColumn("Membres")
    pTeamsList:AddColumn("Points de Merite")
    pTeamsList:AddColumn("Moyenne par Membre")

    function pTeamsList:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, _CP[5])
    end

    for iTeamId, tTeam in pairs(tTeams) do
        local iMemberCount = table.Count(tTeam.tMembers)
        local iAverage = iMemberCount > 0 and math.Round(tTeam.iTotalPM / iMemberCount, 1) or 0

        pTeamsList:AddLine(tTeam.sName, iMemberCount, tTeam.iTotalPM, iAverage)
    end

    pTabs:AddSheet("      Equipes      .", pTeamsPanel)

    timer.Simple(0.01, function()
        if not IsValid(pTabs) then return end

        local pTabScroller = nil
        for _, child in pairs(pTabs:GetChildren()) do
            if child.ClassName == "DHorizontalScroller" then
                pTabScroller = child
                break
            end
        end

        if not IsValid(pTabScroller) then return end

        for _, pTab in pairs(pTabScroller:GetCanvas():GetChildren()) do
            if IsValid(pTab) and pTab.ClassName == "DTab" then
                function pTab:Paint(w, h)
                    local bActive = self:GetPropertySheet():GetActiveTab() == self
                    local bHovered = self:IsHovered()

                    local baseColor = Color(26, 33, 45, 170)
                    local activeColor = Color(44, 55, 74)
                    local hoverColor = Color(97, 110, 131)

                    if bActive then
                        draw.RoundedBoxEx(8, 0, 0, w, h, activeColor, true, true, false, false)
                        draw.RoundedBoxEx(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[15], true, true, false, false)
                        draw.SimpleText(self:GetText(), ArkBDMFont(20, 4), w / 2, h / 2, _CP[16], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    elseif bHovered then
                        draw.RoundedBoxEx(8, 0, 0, w, h, hoverColor, true, true, false, false)
                        draw.RoundedBoxEx(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[17], true, true, false, false)
                        draw.SimpleText(self:GetText(), ArkBDMFont(20, 4), w / 2, h / 2, _CP[18], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    else
                        draw.RoundedBoxEx(8, 0, 0, w, h, baseColor, true, true, false, false)
                        draw.RoundedBoxEx(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[19], true, true, false, false)
                        draw.SimpleText(self:GetText(), ArkBDMFont(20, 4), w / 2, h / 2, _CP[10], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end

                    return true
                end
            end
        end
    end)
end

net.Receive("Ark.BDM:OpenMenu", function()
    Ark.BDM:CreateMainMenu(true)

    timer.Simple(0.1, function()
        net.Start("Ark.BDM:RequestDataSync")
        net.SendToServer()
    end)
end)

net.Receive("Ark.BDM:SyncData", function()
    tRegistrations = net.ReadTable()
    tTeams = net.ReadTable()
    tPlayerStats = net.ReadTable()

    timer.Simple(0.2, function()
        if IsValid(pBDMMenu) then
            Ark.BDM:CreateMainMenu(false)
        end
    end)
end)

function Ark.BDM:ShowCreateTeamDialog()
    local iStartTime = SysTime()

    local pDialog = vgui.Create("EditablePanel")
    pDialog:SetSize(RX(350), RY(200))
    pDialog:Center()
    pDialog:MakePopup()
    pDialog:SetAlpha(0)
    pDialog:AlphaTo(255, 0.3)

    function pDialog:Paint(w, h)
        Derma_DrawBackgroundBlur(pDialog, iStartTime)
        draw.RoundedBox(8, 0, 0, w, h, colorBackground)
    end

    local pTitleBar = vgui.Create("DPanel", pDialog)
    pTitleBar:Dock(TOP)
    pTitleBar:SetTall(RY(50))
    function pTitleBar:Paint(w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, _CP[1], true, true, false, false)
        draw.SimpleText("CREER UNE EQUIPE", ArkBDMFont(25, 4), RX(20), h / 2, color_white, 0, 1)
    end

    local pClose = vgui.Create("DButton", pTitleBar)
    pClose:SetSize(RY(30), RY(30))
    pClose:SetPos(pDialog:GetWide() - RY(40), RY(10))
    pClose:SetText("")
    function pClose:Paint(w, h)
        local color = self:IsHovered() and Color(240, 122, 122) or Color(146, 160, 181)
        draw.SimpleText("X", ArkBDMFont(16, 4), w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function pClose:DoClick()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pPanel = vgui.Create("DPanel", pDialog)
    pPanel:Dock(FILL)
    pPanel:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pPanel.Paint = nil

    local pLabel = vgui.Create("DPanel", pPanel)
    pLabel:Dock(TOP)
    pLabel:SetTall(RY(25))
    pLabel:DockMargin(0, 0, 0, RY(5))
    function pLabel:Paint(w, h)
        draw.SimpleText("NOM DE L'EQUIPE:", ArkBDMFont(20, 3), 0, 0, color_white)
    end

    local pTextEntry = vgui.Create("DTextEntry", pPanel)
    pTextEntry:Dock(TOP)
    pTextEntry:SetTall(RY(30))
    pTextEntry:DockMargin(0, 0, 0, RY(15))
    pTextEntry:SetFont(ArkBDMFont(18))
    function pTextEntry:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[6])
        self:DrawTextEntryText(color_white, Color(26, 33, 45), color_white)
    end

    local pButtonsPanel = vgui.Create("DPanel", pPanel)
    pButtonsPanel:Dock(BOTTOM)
    pButtonsPanel:SetTall(RY(40))
    pButtonsPanel.Paint = nil

    local pCreateBtn = vgui.Create("DButton", pButtonsPanel)
    pCreateBtn:Dock(LEFT)
    pCreateBtn:SetWide(RX(100))
    pCreateBtn:SetText("")
    pCreateBtn:DockMargin(0, RY(5), RX(10), RY(5))
    function pCreateBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("CREER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCreateBtn.DoClick = function()
        local sTeamName = pTextEntry:GetValue()
        if sTeamName == "" then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez entrer un nom d'equipe.")
            return
        end

        net.Start("Ark.BDM:CreateTeam")
            net.WriteString(sTeamName)
        net.SendToServer()

        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)

        timer.Simple(0.5, function()
            if IsValid(pBDMMenu) then
                self:RefreshMainMenu()
            end
        end)
    end

    local pCancelBtn = vgui.Create("DButton", pButtonsPanel)
    pCancelBtn:Dock(RIGHT)
    pCancelBtn:SetWide(RX(100))
    pCancelBtn:SetText("")
    pCancelBtn:DockMargin(RX(10), RY(5), 0, RY(5))
    function pCancelBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ANNULER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCancelBtn.DoClick = function()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end
end

function Ark.BDM:ShowDeleteRegistrationDialog()
    local iStartTime = SysTime()

    local pDialog = vgui.Create("EditablePanel")
    pDialog:SetSize(RX(550), RY(400))
    pDialog:Center()
    pDialog:MakePopup()
    pDialog:SetAlpha(0)
    pDialog:AlphaTo(255, 0.3)

    function pDialog:Paint(w, h)
        Derma_DrawBackgroundBlur(pDialog, iStartTime)
        draw.RoundedBox(8, 0, 0, w, h, colorBackground)
    end

    local pTitleBar = vgui.Create("DPanel", pDialog)
    pTitleBar:Dock(TOP)
    pTitleBar:SetTall(RY(50))
    function pTitleBar:Paint(w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, _CP[1], true, true, false, false)
        draw.SimpleText("SUPPRIMER UNE INSCRIPTION", ArkBDMFont(25, 4), RX(20), h / 2, color_white, 0, 1)
    end

    local pClose = vgui.Create("DButton", pTitleBar)
    pClose:SetSize(RY(30), RY(30))
    pClose:SetPos(pDialog:GetWide() - RY(40), RY(10))
    pClose:SetText("")
    function pClose:Paint(w, h)
        local color = self:IsHovered() and Color(240, 122, 122) or Color(146, 160, 181)
        draw.SimpleText("X", ArkBDMFont(16, 4), w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function pClose:DoClick()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pPanel = vgui.Create("DPanel", pDialog)
    pPanel:Dock(FILL)
    pPanel:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pPanel.Paint = nil

    local pInfoPanel = vgui.Create("DPanel", pPanel)
    pInfoPanel:Dock(TOP)
    pInfoPanel:SetTall(RY(60))
    pInfoPanel:DockMargin(0, 0, 0, RY(15))
    function pInfoPanel:Paint(w, h)
        draw.SimpleText("Selectionnez un joueur inscrit dans un rayon de 300 unites", ArkBDMFont(20, 2), 0, 0, _CP[2])
        draw.SimpleText("ou saisissez manuellement l'ID du personnage a supprimer.", ArkBDMFont(20, 2), 0, RY(25), _CP[2])
    end

    local pPlayerLabel = vgui.Create("DPanel", pPanel)
    pPlayerLabel:Dock(TOP)
    pPlayerLabel:SetTall(RY(25))
    pPlayerLabel:DockMargin(0, 0, 0, RY(5))
    function pPlayerLabel:Paint(w, h)
        draw.SimpleText("JOUEUR INSCRIT A PROXIMITE:", ArkBDMFont(22, 3), 0, 0, color_white)
    end

    local pPlayerPanel = vgui.Create("DPanel", pPanel)
    pPlayerPanel:Dock(TOP)
    pPlayerPanel:SetTall(RY(35))
    pPlayerPanel:DockMargin(0, 0, 0, RY(15))
    pPlayerPanel.Paint = nil

    local pPlayerCombo = vgui.Create("DComboBox", pPlayerPanel)
    pPlayerCombo:Dock(LEFT)
    pPlayerCombo:SetWide(RX(300))
    pPlayerCombo:SetText("Selectionner un joueur...")
    pPlayerCombo:SetFont(ArkBDMFont(18))
    pPlayerCombo:SetTextColor(color_white)
    function pPlayerCombo:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[6])
    end
    function pPlayerCombo:PaintMenu(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(26, 33, 45, 220))
    end
    function pPlayerCombo:OnMenuOpened(vMenu)
        if not IsValid(vMenu) then return end
        vMenu.Paint = self.PaintMenu
        for i = 1, math.huge do
            local vSubOption = vMenu:GetChild(i)
            if not IsValid(vSubOption) then break end
            vSubOption:SetTextColor(color_white)
            vSubOption:SetFont(ArkBDMFont(18))
        end
    end

    local pRefreshBtn = vgui.Create("DButton", pPlayerPanel)
    pRefreshBtn:Dock(RIGHT)
    pRefreshBtn:SetWide(RX(120))
    pRefreshBtn:SetText("")
    pRefreshBtn:DockMargin(RX(10), 0, 0, 0)
    function pRefreshBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ACTUALISER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local iSelectedCharId = 0

    local pManualLabel = vgui.Create("DPanel", pPanel)
    pManualLabel:Dock(TOP)
    pManualLabel:SetTall(RY(25))
    pManualLabel:DockMargin(0, 0, 0, RY(5))
    function pManualLabel:Paint(w, h)
        draw.SimpleText("OU ID DU PERSONNAGE:", ArkBDMFont(22, 3), 0, 0, color_white)
    end

    local pTextEntry = vgui.Create("DTextEntry", pPanel)
    pTextEntry:Dock(TOP)
    pTextEntry:SetTall(RY(30))
    pTextEntry:DockMargin(0, 0, 0, RY(15))
    pTextEntry:SetFont(ArkBDMFont(18))
    pTextEntry:SetPlaceholderText("ID du personnage (optionnel)")
    function pTextEntry:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[6])
        self:DrawTextEntryText(color_white, Color(26, 33, 45), color_white)
    end

    local function RefreshRegisteredPlayers()
        pPlayerCombo:Clear()
        pPlayerCombo:AddChoice("Chargement...", 0)
        iSelectedCharId = 0

        net.Start("Ark.BDM:GetNearbyRegisteredPlayers")
        net.SendToServer()
    end

    local sSelectedPlayerName = ""

    local function OnReceiveDeletePlayersData(tNearbyPlayers)
        if not IsValid(pPlayerCombo) then return end

        pPlayerCombo:Clear()
        iSelectedCharId = 0
        sSelectedPlayerName = ""

        if #tNearbyPlayers == 0 then
            pPlayerCombo:AddChoice("Aucun joueur inscrit a proximite", 0)
        else
            for _, tPlayerData in ipairs(tNearbyPlayers) do
                local sDisplayName = tPlayerData.sName .. " (ID: " .. tPlayerData.iCharId .. ") [" .. tPlayerData.sNinjaRank .. "] " .. tPlayerData.fDistance .. "m"
                pPlayerCombo:AddChoice(sDisplayName, tPlayerData.iCharId)
            end
        end
    end

    Ark.BDM.OnReceiveDeleteDialogCallback = OnReceiveDeletePlayersData

    local originalClose = pDialog.Remove
    function pDialog:Remove()
        Ark.BDM.OnReceiveDeleteDialogCallback = nil
        originalClose(self)
    end

    pPlayerCombo.OnSelect = function(self, index, value, data)
        iSelectedCharId = data or 0
        if iSelectedCharId > 0 then
            pTextEntry:SetText("")
            local sOption = self:GetOptionText(index)
            if sOption then
                sSelectedPlayerName = sOption:match("^(.+) %(ID:")
                if not sSelectedPlayerName then
                    sSelectedPlayerName = sOption
                end
            end
        else
            sSelectedPlayerName = ""
        end
    end

    pRefreshBtn.DoClick = function()
        RefreshRegisteredPlayers()
    end

    function pTextEntry:OnChange()
        if self:GetText() ~= "" then
            pPlayerCombo:ChooseOption("Selectionner un joueur...", 0)
            iSelectedCharId = 0
            sSelectedPlayerName = ""
        end
    end

    RefreshRegisteredPlayers()

    local pButtonsPanel = vgui.Create("DPanel", pPanel)
    pButtonsPanel:Dock(BOTTOM)
    pButtonsPanel:SetTall(RY(40))
    pButtonsPanel.Paint = nil

    local pDeleteBtn = vgui.Create("DButton", pButtonsPanel)
    pDeleteBtn:Dock(LEFT)
    pDeleteBtn:SetWide(RX(120))
    pDeleteBtn:SetText("")
    pDeleteBtn:DockMargin(0, RY(5), RX(10), RY(5))
    function pDeleteBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("SUPPRIMER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pDeleteBtn.DoClick = function()
        local iCharId = iSelectedCharId

        if iCharId == 0 then
            iCharId = tonumber(pTextEntry:GetValue())
        end

        if not iCharId or iCharId == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner un joueur ou entrer un ID valide.")
            return
        end

        local sPlayerName = "ID " .. iCharId
        if iSelectedCharId > 0 and sSelectedPlayerName ~= "" then
            sPlayerName = sSelectedPlayerName
        end

        Derma_Query("Etes-vous sur de vouloir supprimer l'inscription de '" .. sPlayerName .. "' ?",
                    "Confirmer la suppression",
                    "Oui", function()
                        net.Start("Ark.BDM:DeleteRegistration")
                            net.WriteUInt(iCharId, 32)
                        net.SendToServer()

                        pDialog:AlphaTo(0, 0.3, 0, function()
                            if IsValid(pDialog) then pDialog:Remove() end
                        end)

                        timer.Simple(0.5, function()
                            if IsValid(pBDMMenu) then
                                self:RefreshMainMenu()
                            end
                        end)
                    end,
                    "Non")
    end

    local pCancelBtn = vgui.Create("DButton", pButtonsPanel)
    pCancelBtn:Dock(RIGHT)
    pCancelBtn:SetWide(RX(100))
    pCancelBtn:SetText("")
    pCancelBtn:DockMargin(RX(10), RY(5), 0, RY(5))
    function pCancelBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ANNULER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCancelBtn.DoClick = function()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end
end

function Ark.BDM:ShowUpdateRankDialog()
    local iStartTime = SysTime()

    local pDialog = vgui.Create("EditablePanel")
    pDialog:SetSize(RX(550), RY(400))
    pDialog:Center()
    pDialog:MakePopup()
    pDialog:SetAlpha(0)
    pDialog:AlphaTo(255, 0.3)

    function pDialog:Paint(w, h)
        Derma_DrawBackgroundBlur(pDialog, iStartTime)
        draw.RoundedBox(8, 0, 0, w, h, colorBackground)
    end

    local pTitleBar = vgui.Create("DPanel", pDialog)
    pTitleBar:Dock(TOP)
    pTitleBar:SetTall(RY(50))
    function pTitleBar:Paint(w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, _CP[1], true, true, false, false)
        draw.SimpleText("METTRE A JOUR LE RANG", ArkBDMFont(25, 4), RX(20), h / 2, color_white, 0, 1)
    end

    local pClose = vgui.Create("DButton", pTitleBar)
    pClose:SetSize(RY(30), RY(30))
    pClose:SetPos(pDialog:GetWide() - RY(40), RY(10))
    pClose:SetText("")
    function pClose:Paint(w, h)
        local color = self:IsHovered() and Color(240, 122, 122) or Color(146, 160, 181)
        draw.SimpleText("X", ArkBDMFont(16, 4), w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function pClose:DoClick()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pPanel = vgui.Create("DPanel", pDialog)
    pPanel:Dock(FILL)
    pPanel:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pPanel.Paint = nil

    local pInfoPanel = vgui.Create("DPanel", pPanel)
    pInfoPanel:Dock(TOP)
    pInfoPanel:SetTall(RY(60))
    pInfoPanel:DockMargin(0, 0, 0, RY(15))
    function pInfoPanel:Paint(w, h)
        draw.SimpleText("Selectionnez un joueur inscrit dans un rayon de 300 unites.", ArkBDMFont(20, 2), 0, 0, _CP[2])
        draw.SimpleText("Son rang sera automatiquement mis a jour et vous pourrez modifier son type de carte.", ArkBDMFont(20, 2), 0, RY(25), _CP[2])
    end

    local pPlayerLabel = vgui.Create("DPanel", pPanel)
    pPlayerLabel:Dock(TOP)
    pPlayerLabel:SetTall(RY(25))
    pPlayerLabel:DockMargin(0, 0, 0, RY(5))
    function pPlayerLabel:Paint(w, h)
        draw.SimpleText("JOUEUR INSCRIT A PROXIMITE:", ArkBDMFont(22, 3), 0, 0, color_white)
    end

    local pPlayerPanel = vgui.Create("DPanel", pPanel)
    pPlayerPanel:Dock(TOP)
    pPlayerPanel:SetTall(RY(35))
    pPlayerPanel:DockMargin(0, 0, 0, RY(15))
    pPlayerPanel.Paint = nil

    local pPlayerCombo = vgui.Create("DComboBox", pPlayerPanel)
    pPlayerCombo:Dock(LEFT)
    pPlayerCombo:SetWide(RX(300))
    pPlayerCombo:SetText("Selectionner un joueur...")
    pPlayerCombo:SetFont(ArkBDMFont(18))
    pPlayerCombo:SetTextColor(color_white)
    function pPlayerCombo:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[6])
    end
    function pPlayerCombo:PaintMenu(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(26, 33, 45, 220))
    end
    function pPlayerCombo:OnMenuOpened(vMenu)
        if not IsValid(vMenu) then return end
        vMenu.Paint = self.PaintMenu
        for i = 1, math.huge do
            local vSubOption = vMenu:GetChild(i)
            if not IsValid(vSubOption) then break end
            vSubOption:SetTextColor(color_white)
            vSubOption:SetFont(ArkBDMFont(18))
        end
    end

    local pRefreshBtn = vgui.Create("DButton", pPlayerPanel)
    pRefreshBtn:Dock(RIGHT)
    pRefreshBtn:SetWide(RX(120))
    pRefreshBtn:SetText("")
    pRefreshBtn:DockMargin(RX(10), 0, 0, 0)
    function pRefreshBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ACTUALISER", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local iSelectedCharId = 0

    local pCardTypeLabel = vgui.Create("DPanel", pPanel)
    pCardTypeLabel:Dock(TOP)
    pCardTypeLabel:SetTall(RY(25))
    pCardTypeLabel:DockMargin(0, 0, 0, RY(5))
    function pCardTypeLabel:Paint(w, h)
        draw.SimpleText("TYPE DE CARTE (optionnel):", ArkBDMFont(22, 3), 0, 0, color_white)
    end

    local pCardTypePanel = vgui.Create("DPanel", pPanel)
    pCardTypePanel:Dock(TOP)
    pCardTypePanel:SetTall(RY(35))
    pCardTypePanel:DockMargin(0, 0, 0, RY(15))
    pCardTypePanel.Paint = nil

    local pCardTypeCombo = vgui.Create("DComboBox", pCardTypePanel)
    pCardTypeCombo:Dock(LEFT)
    pCardTypeCombo:SetWide(RX(300))
    pCardTypeCombo:SetText("Laisser inchange (mise a jour rang uniquement)")
    pCardTypeCombo:SetFont(ArkBDMFont(18))
    pCardTypeCombo:SetTextColor(color_white)
    function pCardTypeCombo:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[6])
    end
    function pCardTypeCombo:PaintMenu(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(26, 33, 45, 220))
    end
    function pCardTypeCombo:OnMenuOpened(vMenu)
        if not IsValid(vMenu) then return end
        vMenu.Paint = self.PaintMenu
        for i = 1, math.huge do
            local vSubOption = vMenu:GetChild(i)
            if not IsValid(vSubOption) then break end
            vSubOption:SetTextColor(color_white)
            vSubOption:SetFont(ArkBDMFont(18))
        end
    end

    pCardTypeCombo:AddChoice("Laisser inchange (mise a jour rang uniquement)", "unchanged")
    pCardTypeCombo:AddChoice("Bronze", "Bronze")
    pCardTypeCombo:AddChoice("Argent", "Argent")
    pCardTypeCombo:AddChoice("Or", "Or")
    pCardTypeCombo:AddChoice("VIP", "VIP")

    local sSelectedCardType = "unchanged"
    pCardTypeCombo.OnSelect = function(self, index, value, data)
        sSelectedCardType = data
    end

    local function RefreshRegisteredPlayers()
        pPlayerCombo:Clear()
        pPlayerCombo:AddChoice("Chargement...", 0)
        iSelectedCharId = 0

        net.Start("Ark.BDM:GetNearbyRegisteredPlayers")
        net.SendToServer()
    end

    Ark.BDM.OnReceiveNearbyRegisteredCallback = function(tNearbyPlayers)
        if not IsValid(pPlayerCombo) then return end

        pPlayerCombo:Clear()
        iSelectedCharId = 0

        if #tNearbyPlayers == 0 then
            pPlayerCombo:AddChoice("Aucun joueur inscrit a proximite", 0)
        else
            for _, tPlayerData in ipairs(tNearbyPlayers) do
                local sDisplayName = tPlayerData.sName .. " (ID: " .. tPlayerData.iCharId .. ") [" .. tPlayerData.sNinjaRank .. "] " .. tPlayerData.fDistance .. "m"
                pPlayerCombo:AddChoice(sDisplayName, tPlayerData.iCharId)
            end
        end
    end

    pPlayerCombo.OnSelect = function(self, index, value, data)
        iSelectedCharId = data or 0
    end

    pRefreshBtn.DoClick = function()
        RefreshRegisteredPlayers()
    end

    RefreshRegisteredPlayers()

    local pButtonsPanel = vgui.Create("DPanel", pPanel)
    pButtonsPanel:Dock(BOTTOM)
    pButtonsPanel:SetTall(RY(50))
    pButtonsPanel:DockMargin(0, RY(15), 0, 0)
    pButtonsPanel.Paint = nil

    local pUpdateBtn = vgui.Create("DButton", pButtonsPanel)
    pUpdateBtn:Dock(LEFT)
    pUpdateBtn:SetWide(RX(180))
    pUpdateBtn:SetText("")
    pUpdateBtn:DockMargin(0, RY(10), RX(10), RY(10))
    function pUpdateBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("METTRE A JOUR", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pUpdateBtn.DoClick = function()
        if not iSelectedCharId or iSelectedCharId == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner un joueur.")
            return
        end

        net.Start("Ark.BDM:UpdatePlayerRank")
            net.WriteUInt(iSelectedCharId, 32)
        net.SendToServer()

        if sSelectedCardType ~= "unchanged" then
            timer.Simple(0.1, function()
                net.Start("Ark.BDM:UpdateCardType")
                    net.WriteUInt(iSelectedCharId, 32)
                    net.WriteString(sSelectedCardType)
                net.SendToServer()
            end)
        end

        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pCancelBtn = vgui.Create("DButton", pButtonsPanel)
    pCancelBtn:Dock(RIGHT)
    pCancelBtn:SetWide(RX(120))
    pCancelBtn:SetText("")
    pCancelBtn:DockMargin(RX(10), RY(10), 0, RY(10))
    function pCancelBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ANNULER", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pCancelBtn.DoClick = function()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end
end

function Ark.BDM:ShowTeamMemberManagementDialog(iTeamId, sTeamName)
    local iStartTime = SysTime()

    local pDialog = vgui.Create("EditablePanel")
    pDialog:SetSize(RX(700), RY(600))
    pDialog:Center()
    pDialog:MakePopup()
    pDialog:SetAlpha(0)
    pDialog:AlphaTo(255, 0.3)

    function pDialog:Paint(w, h)
        Derma_DrawBackgroundBlur(pDialog, iStartTime)
        draw.RoundedBox(8, 0, 0, w, h, colorBackground)
    end

    local pTitleBar = vgui.Create("DPanel", pDialog)
    pTitleBar:Dock(TOP)
    pTitleBar:SetTall(RY(50))
    function pTitleBar:Paint(w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, _CP[1], true, true, false, false)
        draw.SimpleText("GESTION DES MEMBRES - " .. string.upper(sTeamName), ArkBDMFont(25, 4), RX(20), h / 2, color_white, 0, 1)
    end

    local pClose = vgui.Create("DButton", pTitleBar)
    pClose:SetSize(RY(30), RY(30))
    pClose:SetPos(pDialog:GetWide() - RY(40), RY(10))
    pClose:SetText("")
    function pClose:Paint(w, h)
        local color = self:IsHovered() and Color(240, 122, 122) or Color(146, 160, 181)
        draw.SimpleText("X", ArkBDMFont(16, 4), w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    function pClose:DoClick()
        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)
    end

    local pPanel = vgui.Create("DPanel", pDialog)
    pPanel:Dock(FILL)
    pPanel:DockMargin(RX(20), RY(20), RX(20), RY(20))
    pPanel.Paint = nil

    local pTabs = vgui.Create("DPropertySheet", pPanel)
    pTabs:Dock(FILL)

    function pTabs:Paint(w, h)
        draw.RoundedBox(10, 0, 0, w, h, colorLightPanel)
        draw.RoundedBox(8, RX(2), RY(2), w - RX(4), h - RY(4), colorDarkPanel)
    end

    local pAddPanel = vgui.Create("DPanel")
    pAddPanel.Paint = nil

    local pAddTitle = vgui.Create("DPanel", pAddPanel)
    pAddTitle:Dock(TOP)
    pAddTitle:SetTall(RY(80))
    pAddTitle:DockMargin(RX(15), RY(15), RX(15), RY(10))
    function pAddTitle:Paint(w, h)
        draw.SimpleText("AJOUTER UN MEMBRE", ArkBDMFont(28, 4), 0, 0, color_white)
        draw.SimpleText("Joueurs a proximite sans equipe", ArkBDMFont(20, 2), 0, RY(35), _CP[2])
        draw.SimpleText("Seuls les joueurs inscrits sans equipe dans un rayon de 300 unites sont affiches.", ArkBDMFont(16, 2), 0, RY(55), _CP[2])
    end

    local pRefreshPanel = vgui.Create("DPanel", pAddPanel)
    pRefreshPanel:Dock(TOP)
    pRefreshPanel:SetTall(RY(50))
    pRefreshPanel:DockMargin(RX(15), 0, RX(15), RY(10))
    pRefreshPanel.Paint = nil

    local pRefreshBtn = vgui.Create("DButton", pRefreshPanel)
    pRefreshBtn:Dock(RIGHT)
    pRefreshBtn:SetWide(RX(160))
    pRefreshBtn:SetText("")
    pRefreshBtn:DockMargin(0, RY(10), 0, RY(10))
    function pRefreshBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("ACTUALISER LISTE", ArkBDMFont(18, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local pAddListContainer = vgui.Create("DPanel", pAddPanel)
    pAddListContainer:Dock(FILL)
    pAddListContainer:DockMargin(RX(15), 0, RX(15), RY(10))
    function pAddListContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[7])
    end

    local pAddScrollPanel = vgui.Create("DScrollPanel", pAddListContainer)
    pAddScrollPanel:Dock(FILL)
    pAddScrollPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))

    local vbar = pAddScrollPanel:GetVBar()
    function vbar:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[9]) end
    function vbar.btnUp:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[10]) end
    function vbar.btnDown:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[10]) end
    function vbar.btnGrip:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[11]) end

    local iSelectedCharId = 0
    local tNearbyTeamlessPlayers = {}

    local function RefreshNearbyTeamlessPlayers()
        pAddScrollPanel:Clear()
        iSelectedCharId = 0
        tNearbyTeamlessPlayers = {}

        local pLoadingLabel = vgui.Create("DLabel", pAddScrollPanel)
        pLoadingLabel:Dock(TOP)
        pLoadingLabel:SetTall(RY(40))
        pLoadingLabel:SetText("Chargement des joueurs a proximite...")
        pLoadingLabel:SetFont(ArkBDMFont(18, 2))
        pLoadingLabel:SetTextColor(Color(146, 160, 181))
        pLoadingLabel:SetContentAlignment(5)

        net.Start("Ark.BDM:GetNearbyTeamlessPlayers")
        net.SendToServer()
    end

    local function CreateAddPlayerList(tPlayers)
        if not IsValid(pAddScrollPanel) then return end

        pAddScrollPanel:Clear()
        iSelectedCharId = 0

        if #tPlayers == 0 then
            local pNoPlayersLabel = vgui.Create("DLabel", pAddScrollPanel)
            pNoPlayersLabel:Dock(TOP)
            pNoPlayersLabel:SetTall(RY(70))
            pNoPlayersLabel:SetText("Aucun joueur sans equipe a proximite")
            pNoPlayersLabel:SetFont(ArkBDMFont(18, 2))
            pNoPlayersLabel:SetTextColor(Color(146, 160, 181))
            pNoPlayersLabel:SetContentAlignment(5)
            return
        end

        for _, tPlayerData in ipairs(tPlayers) do
            local pPlayerPanel = vgui.Create("DButton", pAddScrollPanel)
            pPlayerPanel:Dock(TOP)
            pPlayerPanel:SetTall(RY(50))
            pPlayerPanel:DockMargin(0, 0, 0, RY(5))
            pPlayerPanel:SetText("")
            pPlayerPanel.bSelected = false
            pPlayerPanel.iCharId = tPlayerData.iCharId

            function pPlayerPanel:Paint(w, h)
                local baseColor = Color(26, 33, 45)
                local selectedColor = Color(86, 152, 230, 150)
                local hoverColor = Color(34, 43, 58)

                local bgColor = baseColor
                if self.bSelected then bgColor = selectedColor
                elseif self:IsHovered() then bgColor = hoverColor end

                draw.RoundedBox(6, 0, 0, w, h, bgColor)
                draw.SimpleText(tPlayerData.sPlayerName, ArkBDMFont(20, 3), RX(15), RY(8), color_white)
                draw.SimpleText("ID: " .. tPlayerData.iCharId .. " | " .. (tPlayerData.sVillage or "") .. " | " .. (tPlayerData.sNinjaRank or ""),
                               ArkBDMFont(16, 2), RX(15), RY(28), _CP[2])
                local sDistance = string.format("%.1fm", tPlayerData.fDistance)
                draw.SimpleText(sDistance, ArkBDMFont(16, 2), w - RX(15), h / 2, _CP[2], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            function pPlayerPanel:DoClick()
                for _, pChild in pairs(pAddScrollPanel:GetCanvas():GetChildren()) do
                    if IsValid(pChild) and pChild ~= self and pChild.bSelected then
                        pChild.bSelected = false
                    end
                end
                self.bSelected = not self.bSelected
                iSelectedCharId = self.bSelected and self.iCharId or 0
            end
        end
    end

    if not Ark.BDM.bNearbyTeamlessReceiverSet then
        Ark.BDM.bNearbyTeamlessReceiverSet = true
        net.Receive("Ark.BDM:GetNearbyTeamlessPlayers", function()
            local tNearbyPlayers = net.ReadTable()
            if Ark.BDM.OnReceiveNearbyTeamlessCallback then
                Ark.BDM.OnReceiveNearbyTeamlessCallback(tNearbyPlayers)
            end
        end)
    end

    Ark.BDM.OnReceiveNearbyTeamlessCallback = function(tNearbyPlayers)
        tNearbyTeamlessPlayers = tNearbyPlayers
        CreateAddPlayerList(tNearbyPlayers)
    end

    pRefreshBtn.DoClick = function()
        RefreshNearbyTeamlessPlayers()
    end

    RefreshNearbyTeamlessPlayers()

    local pAddBtn = vgui.Create("DButton", pAddPanel)
    pAddBtn:Dock(BOTTOM)
    pAddBtn:SetTall(RY(50))
    pAddBtn:SetText("")
    pAddBtn:DockMargin(RX(15), RY(10), RX(15), RY(15))
    function pAddBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("AJOUTER A L'EQUIPE", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pAddBtn.DoClick = function()
        if not iSelectedCharId or iSelectedCharId == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner un joueur.")
            return
        end

        net.Start("Ark.BDM:AddToTeam")
            net.WriteUInt(iSelectedCharId, 32)
            net.WriteUInt(iTeamId, 32)
        net.SendToServer()

        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)

        timer.Simple(0.5, function()
            if IsValid(pBDMMenu) then
                self:RefreshMainMenu()
            end
        end)
    end

    local pRemovePanel = vgui.Create("DPanel")
    pRemovePanel.Paint = nil

    local pRemoveTitle = vgui.Create("DPanel", pRemovePanel)
    pRemoveTitle:Dock(TOP)
    pRemoveTitle:SetTall(RY(60))
    pRemoveTitle:DockMargin(RX(15), RY(15), RX(15), RY(10))
    function pRemoveTitle:Paint(w, h)
        draw.SimpleText("RETIRER UN MEMBRE", ArkBDMFont(28, 4), 0, 0, color_white)
        draw.SimpleText("Membres actuels de l'equipe", ArkBDMFont(20, 2), 0, RY(35), _CP[2])
    end

    local pRemoveListContainer = vgui.Create("DPanel", pRemovePanel)
    pRemoveListContainer:Dock(FILL)
    pRemoveListContainer:DockMargin(RX(15), 0, RX(15), RY(10))
    function pRemoveListContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, _CP[7])
    end

    local pRemoveScrollPanel = vgui.Create("DScrollPanel", pRemoveListContainer)
    pRemoveScrollPanel:Dock(FILL)
    pRemoveScrollPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))

    local vbarRemove = pRemoveScrollPanel:GetVBar()
    function vbarRemove:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[9]) end
    function vbarRemove.btnUp:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[10]) end
    function vbarRemove.btnDown:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[10]) end
    function vbarRemove.btnGrip:Paint(w, h) draw.RoundedBox(4, 0, 0, w, h, _CP[11]) end

    local iSelectedRemoveCharId = 0

    local function CreateRemovePlayerList()
        if not IsValid(pRemoveScrollPanel) then return end

        pRemoveScrollPanel:Clear()
        iSelectedRemoveCharId = 0

        local tTeam = tTeams[iTeamId]
        if not tTeam or not tTeam.tMembers or table.Count(tTeam.tMembers) == 0 then
            local pNoMembersLabel = vgui.Create("DLabel", pRemoveScrollPanel)
            pNoMembersLabel:Dock(TOP)
            pNoMembersLabel:SetTall(RY(40))
            pNoMembersLabel:SetText("Aucun membre dans cette equipe")
            pNoMembersLabel:SetFont(ArkBDMFont(18, 2))
            pNoMembersLabel:SetTextColor(Color(146, 160, 181))
            pNoMembersLabel:SetContentAlignment(5)
            return
        end

        for iCharId, _ in pairs(tTeam.tMembers) do
            local tRegistration = tRegistrations[iCharId]
            if tRegistration then
                local pPlayerPanel = vgui.Create("DButton", pRemoveScrollPanel)
                pPlayerPanel:Dock(TOP)
                pPlayerPanel:SetTall(RY(50))
                pPlayerPanel:DockMargin(0, 0, 0, RY(5))
                pPlayerPanel:SetText("")
                pPlayerPanel.bSelected = false
                pPlayerPanel.iCharId = iCharId

                function pPlayerPanel:Paint(w, h)
                    local baseColor = Color(26, 33, 45)
                    local selectedColor = Color(231, 76, 60, 150)
                    local hoverColor = Color(34, 43, 58)

                    local bgColor = baseColor
                    if self.bSelected then bgColor = selectedColor
                    elseif self:IsHovered() then bgColor = hoverColor end

                    draw.RoundedBox(6, 0, 0, w, h, bgColor)
                    draw.SimpleText(tRegistration.sName, ArkBDMFont(20, 3), RX(15), RY(8), color_white)
                    draw.SimpleText("ID: " .. iCharId .. " | " .. tRegistration.sVillage .. " | " .. tRegistration.sNinjaRank,
                                   ArkBDMFont(16, 2), RX(15), RY(28), _CP[2])
                    if self.bSelected then
                        draw.SimpleText("SELECTIONNE", ArkBDMFont(14, 3), w - RX(15), h / 2, _CP[4], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end

                function pPlayerPanel:DoClick()
                    for _, pChild in pairs(pRemoveScrollPanel:GetCanvas():GetChildren()) do
                        if IsValid(pChild) and pChild ~= self and pChild.bSelected then
                            pChild.bSelected = false
                        end
                    end
                    self.bSelected = not self.bSelected
                    iSelectedRemoveCharId = self.bSelected and self.iCharId or 0
                end
            end
        end
    end

    CreateRemovePlayerList()

    local pRemoveBtn = vgui.Create("DButton", pRemovePanel)
    pRemoveBtn:Dock(BOTTOM)
    pRemoveBtn:SetTall(RY(50))
    pRemoveBtn:SetText("")
    pRemoveBtn:DockMargin(RX(15), RY(10), RX(15), RY(15))
    function pRemoveBtn:Paint(w, h)
        PaintArkButton(self, w, h)
        draw.SimpleText("RETIRER DE L'EQUIPE", ArkBDMFont(20, 3), w / 2, h / 2, self:IsHovered() and color_white or Color(146, 160, 181), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pRemoveBtn.DoClick = function()
        if not iSelectedRemoveCharId or iSelectedRemoveCharId == 0 then
            chat.AddText(Color(226, 84, 84), "[BDM] Veuillez selectionner un membre.")
            return
        end

        net.Start("Ark.BDM:RemoveFromTeam")
            net.WriteUInt(iSelectedRemoveCharId, 32)
            net.WriteUInt(iTeamId, 32)
        net.SendToServer()

        pDialog:AlphaTo(0, 0.3, 0, function()
            if IsValid(pDialog) then pDialog:Remove() end
        end)

        timer.Simple(0.5, function()
            if IsValid(pBDMMenu) then
                self:RefreshMainMenu()
            end
        end)
    end

    pTabs:AddSheet("      Ajouter      .", pAddPanel)
    pTabs:AddSheet("      Retirer      .", pRemovePanel)

    timer.Simple(0.01, function()
        if not IsValid(pTabs) then return end

        local pTabScroller = nil
        for _, child in pairs(pTabs:GetChildren()) do
            if child.ClassName == "DHorizontalScroller" then
                pTabScroller = child
                break
            end
        end

        if not IsValid(pTabScroller) then return end

        for _, pTab in pairs(pTabScroller:GetCanvas():GetChildren()) do
            if IsValid(pTab) and pTab.ClassName == "DTab" then
                function pTab:Paint(w, h)
                    local bActive = self:GetPropertySheet():GetActiveTab() == self
                    local bHovered = self:IsHovered()

                    local baseColor = Color(26, 33, 45, 170)
                    local activeColor = Color(50, 50, 50)
                    local hoverColor = Color(21, 21, 21)

                    if bActive then
                        draw.RoundedBoxEx(8, 0, 0, w, h, activeColor, true, true, false, false)
                        draw.RoundedBoxEx(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[20], true, true, false, false)
                        draw.SimpleText(self:GetText(), ArkBDMFont(20, 4), w / 2, h / 2, _CP[21], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    elseif bHovered then
                        draw.RoundedBoxEx(8, 0, 0, w, h, hoverColor, true, true, false, false)
                        draw.RoundedBoxEx(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[1], true, true, false, false)
                        draw.SimpleText(self:GetText(), ArkBDMFont(20, 4), w / 2, h / 2, _CP[21], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    else
                        draw.RoundedBoxEx(8, 0, 0, w, h, baseColor, true, true, false, false)
                        draw.RoundedBoxEx(6, RX(2), RY(2), w - RX(4), h - RY(4), _CP[1], true, true, false, false)
                        draw.SimpleText(self:GetText(), ArkBDMFont(20, 4), w / 2, h / 2, _CP[21], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end

                    return true
                end
            end
        end
    end)
end

function Ark.BDM:RefreshMainMenu()
    if not IsValid(pBDMMenu) then return end

    net.Start("Ark.BDM:RequestDataSync")
    net.SendToServer()

    timer.Simple(0.2, function()
        if IsValid(pBDMMenu) then
            local pMainContent = pBDMMenu:GetChild(0):GetChild(1)
            if IsValid(pMainContent) then
                if sCurrentPanel == "registrations" then
                    self:ShowRegistrationsPanel(pMainContent)
                elseif sCurrentPanel == "teams" then
                    self:ShowTeamsPanel(pMainContent)
                elseif sCurrentPanel == "missions" then
                    self:ShowMissionsPanel(pMainContent)
                elseif sCurrentPanel == "stats" then
                    self:ShowStatsPanel(pMainContent)
                end
            end
        end
    end)
end

print("[Ark.BDM] Interface client chargee avec succes !")

