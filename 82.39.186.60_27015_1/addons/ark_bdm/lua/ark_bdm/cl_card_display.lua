-- oink.industries
-- lua source: addons/ark_bdm/lua/ark_bdm/cl_card_display.lua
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
local _CP = { Color(0, 0, 0, 150), Color(255, 255, 255) }

local pCardFrame = nil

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

local tCardMaterials = {
    ["Bronze"] = Material("bdm/cards/bronzcard.png"),
    ["Argent"] = Material("bdm/cards/argentcard.png"),
    ["Or"] = Material("bdm/cards/goldcard.png"),
    ["VIP"] = Material("bdm/cards/vipcard.png")
}

local rankToLetter = {
    ["genin"] = "C",
    ["confirmed_genin"] = "C",
    ["tokubetsu_chunin"] = "C",
    ["chunin"] = "B",
    ["confirmed_chunin"] = "B",
    ["tokubetsu_jonin"] = "A",
    ["jonin"] = "S",
    ["commander_jonin"] = "S",
    ["sanin"] = "X",
    ["kage"] = "X"
}

local rankToRank = {
    ["genin"] = "Genin",
    ["confirmed_genin"] = "Genin Confirme",
    ["tokubetsu_chunin"] = "Tokubetsu Chunin",
    ["chunin"] = "Chunin",
    ["confirmed_chunin"] = "Chunin Confirme",
    ["tokubetsu_jonin"] = "Tokubetsu Jonin",
    ["jonin"] = "Jonin",
    ["commander_jonin"] = "Commandant Jonin",
    ["sanin"] = "Sanin",
    ["kage"] = "Kage"
}

local tTextColors = {
    ["Bronze"] = Color(205, 127, 50),
    ["Argent"] = Color(192, 192, 192),
    ["Or"] = Color(255, 215, 0),
    ["VIP"] = Color(128, 0, 128)
}

local tVillageIcons = {}
local tPlayerFaces = {}

function Ark.BDM:ShowCard(pPlayer)
    if not IsValid(pPlayer) then
        chat.AddText(Color(226, 84, 84), "[BDM] Joueur invalide.")
        return
    end

    net.Start("Ark.BDM:RequestCardData")
        net.WriteEntity(pPlayer)
    net.SendToServer()
end

function Ark.BDM:CreateCharacterFace(pPlayer, pParent, x, y, width, height)
    if not IsValid(pPlayer) then return end

    local playerId = pPlayer:SteamID()

    if tPlayerFaces[playerId] and IsValid(tPlayerFaces[playerId].vCharacterPanel) then
        tPlayerFaces[playerId].vCharacterPanel:Remove()
        if tPlayerFaces[playerId].eHead then
            tPlayerFaces[playerId].eHead:Remove()
        end
    end

    tPlayerFaces[playerId] = {}
    local tModelPanel = tPlayerFaces[playerId]

    tModelPanel.vCharacterPanel = vgui.Create("DPanel", pParent)
    tModelPanel.vCharacterPanel:SetPos(x, y)
    tModelPanel.vCharacterPanel:SetSize(width, height)
    tModelPanel.vCharacterPanel.Paint = nil

    tModelPanel.vModelPanel = vgui.Create("DModelPanel", tModelPanel.vCharacterPanel)
    tModelPanel.vModelPanel:Dock(FILL)
    tModelPanel.vModelPanel:SetModel(pPlayer:GetModel())
    tModelPanel.vModelPanel:SetFOV(15)

    tModelPanel.vModelPanel.LayoutEntity = function(self, eEntity)
        eEntity:SetPos(Vector(0, 0, -26))
        eEntity:SetAngles(Angle(0, 45, 0))
    end

    if IsValid(tModelPanel.vModelPanel.Entity) then
        tModelPanel.vModelPanel.Entity:SetSkin(pPlayer:GetSkin())
    end

    return tModelPanel
end

function Ark.BDM:DisplayCard(tCardData)
    if IsValid(pCardFrame) then
        pCardFrame:Remove()

        for playerId, tFace in pairs(tPlayerFaces) do
            if IsValid(tFace.vCharacterPanel) then
                tFace.vCharacterPanel:Remove()
            end
            if tFace.eHead then
                tFace.eHead:Remove()
            end
        end
        tPlayerFaces = {}
    end

    local cardWidth = RX(math.ceil(500 * 1.25))
    local cardHeight = RY(math.ceil(325 * 1.25))

    local scrW, scrH = ScrW(), ScrH()

    pCardFrame = vgui.Create("DFrame")
    pCardFrame:SetSize(cardWidth, cardHeight)
    pCardFrame:SetPos(scrW - cardWidth - 20, scrH - cardHeight - 20)
    pCardFrame:SetTitle("")
    pCardFrame:SetDraggable(true)
    pCardFrame:ShowCloseButton(false)
    pCardFrame.iOpenTime = CurTime()
    pCardFrame.Paint = function(self, w, h) end

    local pCardPanel = vgui.Create("DButton", pCardFrame)
    pCardPanel:Dock(FILL)
    pCardPanel:DockMargin(0, 0, 0, 0)
    pCardPanel:SetText("")

    local cardMaterial = tCardMaterials[tCardData.sCardType] or tCardMaterials["Bronze"]
    local textColor = tTextColors[tCardData.sCardType] or Color(255, 255, 255)

    pCardPanel.DoClick = function()
        Ark.BDM:CloseCard()
    end

    local pTargetPlayer = nil
    if tCardData.sSteamID then
        for _, pPlayer in player.Iterator() do
            if IsValid(pPlayer) and pPlayer:SteamID() == tCardData.sSteamID then
                pTargetPlayer = pPlayer
                break
            end
        end
    end

    local characterFaceWidth = RX(110)
    local characterFaceHeight = RY(200)
    local characterFaceX = RX(15)
    local characterFaceY = RY(148)

    if IsValid(pTargetPlayer) then
        self:CreateCharacterFace(pTargetPlayer, pCardPanel, characterFaceX, characterFaceY, characterFaceWidth, characterFaceHeight)
    end

    pCardPanel.Paint = function(self, w, h)
        surface.SetMaterial(cardMaterial)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, w, h)

        draw.SimpleText(string.upper(tCardData.sVillage or "KONOHA"), ArkBDMFont(65, 4), w/2 + 2, RY(47), _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.upper(tCardData.sVillage or "KONOHA"), ArkBDMFont(65, 4), w/2, RY(45), _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText("Carte de ninja | " .. string.upper(tCardData.sCardType), ArkBDMFont(45, 2), w/2, RY(85), _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local sVillage = string.lower(tCardData.sVillage or "konoha")
        if not tVillageIcons[sVillage] then
            local sPath = "solve_naruto_base/v4/hud/icon_" .. sVillage .. ".png"
            tVillageIcons[sVillage] = Material(sPath, "smooth")
        end

        local matVillage = tVillageIcons[sVillage]
        if matVillage then
            local iVillageSize = 80
            local iVillageW, iVillageH = matVillage:Width(), matVillage:Height()
            local iScale = iVillageSize / math.max(iVillageW, iVillageH)
            local iScaledW, iScaledH = iVillageW * iScale, iVillageH * iScale

            local iPosX = w - RX(60) - iScaledW/2
            local iPosY = RY(65) - iScaledH/2

            surface.SetDrawColor(0, 0, 0, 180)
            surface.SetMaterial(matVillage)
            surface.DrawTexturedRect(iPosX + RX(2), iPosY + RY(2), iScaledW, iScaledH)

            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(matVillage)
            surface.DrawTexturedRect(iPosX, iPosY, iScaledW, iScaledH)
        end

        draw.SimpleText(tCardData.sCardNumber or "00000", ArkBDMFont(45, 1), w - RX(22), RY(122), _CP[1], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(tCardData.sCardNumber or "00000", ArkBDMFont(45, 1), w - RX(20), RY(120), _CP[2], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        draw.SimpleText(tCardData.sName or "Nom Ninja", ArkBDMFont(65, 4), w/2 + RX(2), RY(172), _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(tCardData.sName or "Nom Ninja", ArkBDMFont(65, 4), w/2, RY(170), _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local textWidth = surface.GetTextSize(tCardData.sName or "Nom Ninja", ArkBDMFont(65, 4))
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawRect(w/2 - textWidth/2, RY(185), textWidth, RY(3))

        draw.SimpleText("Equipe: " .. (tCardData.sTeam or "Aucune"), ArkBDMFont(35, 2), RX(155), RY(220), _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        draw.SimpleText("Rang ninja: " .. (rankToRank[tCardData.sNinjaRank] or "Genin"), ArkBDMFont(35, 2), RX(155), RY(255), _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local sPersonalPM = tostring(tCardData.iPersonalPM or 0) .. " pts"
        local sTeamPM = tostring(tCardData.iTeamPM or 0) .. " pts"
        draw.SimpleText("Points Personnels: " .. sPersonalPM, ArkBDMFont(35, 2), RX(155), RY(295), _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Points d'Equipe: " .. sTeamPM, ArkBDMFont(35, 2), RX(155), RY(325), _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local sGrade = rankToLetter[tCardData.sNinjaRank] or "C"
        draw.SimpleText(sGrade, ArkBDMFont(150, 4), w - RX(83), RY(265), _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

net.Receive("Ark.BDM:ServerShowCard", function()
    local tCardData = net.ReadTable()
    Ark.BDM:DisplayCard(tCardData)
end)

net.Receive("Ark.BDM:ShowCard", function()
    local pPlayer = net.ReadEntity()
    Ark.BDM:ShowCard(pPlayer)
end)

net.Receive("Ark.BDM:RequestCardData", function()
    local bHasData = net.ReadBool()
    if bHasData then
        local tCardData = net.ReadTable()
        Ark.BDM:DisplayCard(tCardData)
    else
        chat.AddText(Color(226, 84, 84), "[BDM] Ce joueur n'a pas de carte BDM.")
    end
end)

function Ark.BDM:CloseCard()
    if IsValid(pCardFrame) then
        pCardFrame:Remove()
        pCardFrame = nil
    end

    for playerId, tFace in pairs(tPlayerFaces) do
        if IsValid(tFace.vCharacterPanel) then
            tFace.vCharacterPanel:Remove()
        end
        if tFace.eHead then
            tFace.eHead:Remove()
        end
    end
    tPlayerFaces = {}
end

hook.Add("Think", "Ark.BDM:AutoCloseCard", function()
    if IsValid(pCardFrame) and pCardFrame.iOpenTime then
        if CurTime() - pCardFrame.iOpenTime > 5 then
            Ark.BDM:CloseCard()
        end
    end
end)

