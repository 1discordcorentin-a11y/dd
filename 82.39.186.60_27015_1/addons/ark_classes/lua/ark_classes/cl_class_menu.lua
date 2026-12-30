-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/cl_class_menu.lua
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

-- Polices de la charte (CLAUDE.md §26) : Chinese Rocks pour les titres, Poppins
-- pour le texte. Elles suivent aussi la résolution — les tailles fixes de
-- Trebuchet devenaient minuscules dans des cadres, eux, mis à l'échelle.
--
-- ATTENTION : ces polices ArkJutsu_* sont declarees a l'IDENTIQUE dans quatre
-- addons (ark_classes, ark_jutsu_clans, ark_jutsu_taijutsu, ark_naturechakra).
-- Le dernier charge gagne : si une definition diverge, elle s'impose partout
-- sans prevenir. Toute retouche se fait donc dans les QUATRE fichiers.
-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(0, 0, 0, 180) }

local function ArkClass_Fonts()
    local s = ScrH() / 1080
    local function T(v) return math.max(10, math.floor(v * s)) end

    surface.CreateFont("ArkClass_NameFont", {
        font = "Chinese Rocks Rg", size = T(24), weight = 500, antialias = true, extended = true,
    })
    surface.CreateFont("ArkJutsu_Title", {
        font = "Chinese Rocks Rg", size = T(28), weight = 500, antialias = true, extended = true,
    })
    surface.CreateFont("ArkJutsu_Stat", {
        font = "Poppins", size = T(19), weight = 600, antialias = true, extended = true,
    })
    surface.CreateFont("ArkJutsu_Desc", {
        font = "Poppins", size = T(17), weight = 500, antialias = true, extended = true,
    })
    surface.CreateFont("ArkJutsu_Small", {
        font = "Poppins", size = T(15), weight = 500, antialias = true, extended = true,
    })
    surface.CreateFont("ArkJutsu_Level", {
        font = "Chakra Petch", size = T(30), weight = 700, antialias = true, extended = true,
    })
end

ArkClass_Fonts()
hook.Add("OnScreenSizeChanged", "ArkClass_Fonts", ArkClass_Fonts)

-- Materiaux hoistes hors des Paint (zero Material() par frame)
local matMainBG = Material("ark_naturev2/ark_main.png", "smooth noclamp")
local matCache = {}
local function GetMatCached(path)
    local m = matCache[path]
    if m == nil then
        m = Material(path)
        matCache[path] = m
    end
    return m
end

local function RX(x) return x * (ArkInventoryUI.Scale or 1) end
local function RY(y) return y * (ArkInventoryUI.Scale or 1) end

ARK_CLASS_CLIENT = ARK_CLASS_CLIENT or {}

if ARK_CLASS_CLIENT.PlayerClass == nil and LocalPlayer and IsValid(LocalPlayer()) then
    local nwClass = LocalPlayer():GetNWString("Ark_PlayerClass", "")
    if nwClass ~= "" then
        ARK_CLASS_CLIENT.PlayerClass = nwClass
    end
end
ARK_CLASS_CLIENT.JutsuLevels = ARK_CLASS_CLIENT.JutsuLevels or {}

net.Receive("ARK_Class_SyncData", function()
    local class_id = net.ReadString()
    local jutsu_levels = net.ReadTable()
    local skillPoints = net.ReadUInt(16) or 0

    ARK_CLASS_CLIENT.PlayerClass = (class_id ~= "") and class_id or nil
    ARK_CLASS_CLIENT.JutsuLevels = jutsu_levels

    local ply = LocalPlayer()
    if IsValid(ply) then
        ply:SetNWInt("CharacterSkillPoints", skillPoints)

        ply:SetNWString("Ark_PlayerClass", class_id)
    end

    if IsValid(ply) then
        ply.Ark_ClassJutsus = jutsu_levels
    end

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    for k, v in pairs(jutsu_levels) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end

    hook.Run("Ark_JutsusUpdated")

    hook.Run("OnClassUpdated")

    if ArkInventory._state and ArkInventory._state.ClassSelectionPanel then
        local pnl = ArkInventory._state.ClassSelectionPanel
        if IsValid(pnl) and pnl.AbortSpin then
            pnl:AbortSpin()
        end
    end

    if not ARK_CLASS_CLIENT.PlayerClass then
        timer.Simple(0.1, function()
            if IsValid(ArkInventory.frame) and ArkInventory.CurrentView == "classes" then
                local parent = ArkInventory.frame.Content
                if IsValid(parent) then
                    parent:Clear()
                    ArkInventory.DrawClasses(parent)
                end
            end
        end)
    end
end)

net.Receive("ARK_Class_UpdateSingleJutsu", function()
    local jutsuKey = net.ReadString()
    local newLevel = net.ReadUInt(8)
    local newSkillPoints = net.ReadUInt(16)

    ArkInventory._state = ArkInventory._state or {}
    ArkInventory._state.upgrading = false
    ArkInventory._classState = ArkInventory._classState or {}
    ArkInventory._classState.upgrading = false
    timer.Remove("ArkClass_UpgradeTimeout")

    ARK_CLASS_CLIENT.JutsuLevels = ARK_CLASS_CLIENT.JutsuLevels or {}
    -- Un accuse de REFUS porte un niveau 0 : ne pas l'ecrire comme un
    -- apprentissage (une entree a 0 est "truthy" pour les tests if t[key]).
    if jutsuKey ~= "" then
        ARK_CLASS_CLIENT.JutsuLevels[jutsuKey] = (newLevel > 0) and newLevel or nil
    end
    LocalPlayer():SetNWInt("CharacterSkillPoints", newSkillPoints)

    LocalPlayer().Ark_ClassJutsus = LocalPlayer().Ark_ClassJutsus or {}
    LocalPlayer().Ark_ClassJutsus[jutsuKey] = newLevel

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    ARK_COMBAT.LearnedJutsus[jutsuKey] = newLevel

    -- La file du menu F4 attend cet accuse pour envoyer l'achat suivant.
    hook.Run("Ark_ArbreAccuse", "classe", jutsuKey)
    hook.Run("Ark_JutsusUpdated")
    hook.Run("OnClassUpdated")

    if IsValid(ArkInventory.frame) and ArkInventory.CurrentView == "classes" then
        local parent = ArkInventory.frame.Content
        if IsValid(parent) then

            for _, child in ipairs(parent:GetChildren()) do
                if child.ClassName == "DPanel" then
                    for _, label in ipairs(child:GetChildren()) do
                        if label.ClassName == "DLabel" and string.find(label:GetText() or "", "Points de compétence") then
                            label:SetText("Points de compétence : " .. newSkillPoints)
                            label:SizeToContents()
                        end
                    end
                end
            end
        end
    end

    if ArkInventory._classJutsuIcons and ArkInventory._classJutsuIcons[jutsuKey] then
        local iconData = ArkInventory._classJutsuIcons[jutsuKey]
        if IsValid(iconData.btn) then
            iconData.btn:SetColor(color_white)

            local originalW, originalH = iconData.btn:GetSize()
            iconData.btn:SizeTo(originalW + 4, originalH + 4, 0.06, 0, -1, function()
                if IsValid(iconData.btn) then
                    iconData.btn:SizeTo(originalW, originalH, 0.06)
                end
            end)
        end
    end

    if IsValid(ArkInventory._state.infoPanel) and ArkInventory._state.infoPanel.jutsuKey == jutsuKey then
        local pnl = ArkInventory._state.infoPanel
        local data = ArkInventory._classJutsuIcons and ArkInventory._classJutsuIcons[jutsuKey] and ArkInventory._classJutsuIcons[jutsuKey].data

        if data then
            local class_id = ARK_CLASS_CLIENT.PlayerClass
            if class_id and CLASS_SKILL_TREES[class_id] then
                local classData = CLASS_SKILL_TREES[class_id]
                local jutsu_levels = ARK_CLASS_CLIENT.JutsuLevels or {}
                local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "")

                local learnedLevel = newLevel
                local isUnlocked = learnedLevel > 0
                local prereqKey = data.prereq_jutsu
                local prereqLearned = not prereqKey or (jutsu_levels[prereqKey] or 0) > 0

                local function getGradeIndex(grade)
                    if not ARK_GRADES_ORDERED then return nil end
                    for i, g in ipairs(ARK_GRADES_ORDERED) do
                        if g == grade then return i end
                    end
                    return nil
                end

                local playerGradeIndex = getGradeIndex(playerGrade)
                local requiredGradeIndex = getGradeIndex(data.prereq_grade)
                local hasRequiredGrade = not requiredGradeIndex or (playerGradeIndex and playerGradeIndex >= requiredGradeIndex)
                local canUnlock = prereqLearned and not isUnlocked and newSkillPoints >= data.skill_point_cost and hasRequiredGrade

                ArkInventory.BuildClassJutsuInfoPanel(
                    pnl,
                    jutsuKey,
                    data,
                    learnedLevel,
                    newSkillPoints,
                    isUnlocked,
                    canUnlock,
                    hasRequiredGrade,
                    prereqLearned,
                    class_id
                )
            end
        end
    end
end)

hook.Add("OnClassUpdated", "Ark_RefreshClassTreeRef", function()
    if not (IsValid(ArkInventory.frame)
        and ArkInventory.CurrentView == "classes"
        and IsValid(ArkInventory.frame.Content)) then
        return
    end

    local class_id = ARK_CLASS_CLIENT.PlayerClass
    if not class_id or not CLASS_SKILL_TREES[class_id] then return end

    local learned = ARK_CLASS_CLIENT.JutsuLevels or {}
    local sp = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "")

    local function getGradeIndex(grade)
        if not ARK_GRADES_ORDERED then return nil end
        for i, g in ipairs(ARK_GRADES_ORDERED) do
            if g == grade then return i end
        end
        return nil
    end

    if ArkInventory._classJutsuIcons then
        for key, ref in pairs(ArkInventory._classJutsuIcons) do
            if IsValid(ref.btn) then
                local data = ref.data
                local lvl = learned[key] or 0
                local isUnlocked = lvl > 0
                local prereqKey = data.prereq_jutsu
                local prereqLearned = not prereqKey or (learned[prereqKey] or 0) > 0

                local playerGradeIndex = getGradeIndex(playerGrade)
                local requiredGradeIndex = getGradeIndex(data.prereq_grade)
                local hasRequiredGrade = not requiredGradeIndex or (playerGradeIndex and playerGradeIndex >= requiredGradeIndex)

                local canUnlock = prereqLearned and not isUnlocked and sp >= (data.skill_point_cost or 1) and hasRequiredGrade

                if isUnlocked or canUnlock then
                    ref.btn:SetColor(color_white)
                else
                    ref.btn:SetColor(Color(50, 50, 50))
                end
            end
        end
    end
end)

hook.Add("InitPostEntity", "ARK_Class_RequestData", function()
    timer.Simple(2, function()
        net.Start("ARK_Class_RequestData")
        net.SendToServer()
    end)
end)

local function RedrawClassTree()
    if not IsValid(ArkInventory.frame) or ArkInventory.CurrentView ~= "classes" then return end
    local parent = ArkInventory.frame.Content
    if not IsValid(parent) then return end

    parent:Clear()
    ArkInventory.DrawClasses(parent)
end

function ArkInventory.DrawClasses(parent)
    if not CLASS_SKILL_TREES then return end

    local fw, fh = parent:GetSize()

    if not ARK_CLASS_CLIENT.PlayerClass and IsValid(LocalPlayer()) then
        local nwClass = LocalPlayer():GetNWString("Ark_PlayerClass", "")
        if nwClass ~= "" then
            ARK_CLASS_CLIENT.PlayerClass = nwClass
        end
    end

    if ARK_CLASS_CLIENT.PlayerClass then

        ArkInventory.DrawClassSkillTree(parent)
    else

        ArkInventory.DrawClassSelection(parent)
    end
end

net.Receive("ARK_Class_RandomResult", function()
    local winnerID = net.ReadString()

    local pnl = ArkInventory._state.ClassSelectionPanel
    if IsValid(pnl) and pnl.StartStopSequence then
        pnl:StartStopSequence(winnerID)
    else
        if IsValid(ArkInventory.frame) then
             ArkInventory.RefreshUI()
        end
    end
end)

function ArkInventory.DrawClassSelection(parent)
    local fw, fh = parent:GetSize()

    local title = vgui.Create("DLabel", parent)
    title:SetText("Choisissez votre Classe")
    title:SetFont("ArkNature_TitleFont")
    title:SetTextColor(Color(255, 255, 255))
    title:SizeToContents()
    local titleX, titleY = ArkInventoryUI.CalcPos({x = (1920 - title:GetWide() / (ArkInventoryUI.Scale or 1)) / 2, y = 160})
    title:SetPos(titleX, titleY)

    local subtitle = vgui.Create("DLabel", parent)
    subtitle:SetText("Cliquez sur la classe que vous souhaitez rejoindre")
    subtitle:SetFont("ArkJutsu_Title")
    subtitle:SetTextColor(Color(200, 200, 200))
    subtitle:SizeToContents()
    local subX, subY = ArkInventoryUI.CalcPos({x = (1920 - subtitle:GetWide() / (ArkInventoryUI.Scale or 1)) / 2, y = 210})
    subtitle:SetPos(subX, subY)

    local classes = {
        {id = "medecin", name = "Médecin", image = "materials/ark_class/ark_medecin.png"},
        {id = "combattant", name = "Combattant", image = "materials/ark_class/ark_combatant.png"},
        {id = "eclaireur", name = "Éclaireur", image = "materials/ark_class/ark_eclaireur.png"},
        {id = "defenseur", name = "Cuirassé", image = "materials/ark_class/ark_cuirasse.png"},
        {id = "maitre_chakra", name = "Maître du Chakra", image = "materials/ark_class/ark_chakra.png"}
    }

    for _, c in ipairs(classes) do c.mat = Material(c.image) end

    local btnW, btnH = ArkInventoryUI.CalcSize({w = 358, h = 358})
    local btnSpacing, _ = ArkInventoryUI.CalcSize({w = 40, h = 0})
    local totalWidth = (#classes * btnW) + ((#classes - 1) * btnSpacing)
    local startX = (fw - totalWidth) / 2
    local startY = fh / 2 - btnH / 2

    local selecting = false

    local textMargin = ArkInventoryUI and ArkInventoryUI.CalcSize and select(2, ArkInventoryUI.CalcSize({w = 0, h = 40})) or 40

    for i, class in ipairs(classes) do
        local btn = vgui.Create("DButton", parent)
        btn:SetPos(startX + (i - 1) * (btnW + btnSpacing), startY)
        btn:SetSize(btnW, btnH + textMargin)
        btn:SetText("")
        btn.lerp = 0

        btn.Paint = function(self, w, h)
            local imgH = h - textMargin
            local hovered = self:IsHovered() and not selecting
            self.lerp = Lerp(FrameTime() * 8, self.lerp, hovered and 1 or 0)

            local alpha = 120 + 135 * self.lerp
            local sc = 1 + 0.08 * self.lerp
            local drawW, drawH = w * sc, imgH * sc
            local offX, offY = (w - drawW) / 2, (imgH - drawH) / 2

            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(class.mat)
            surface.DrawTexturedRect(offX, offY, drawW, drawH)

            draw.SimpleText(class.name, "ArkClass_NameFont", w / 2, imgH + 10,
                Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        btn.DoClick = function()
            if selecting then return end
            selecting = true

            surface.PlaySound("ark_ui/ark_nature/ark_intro.wav")

            net.Start("ARK_Class_SelectClass")
                net.WriteString(class.id)
            net.SendToServer()
        end
    end
end

function ArkInventory.DrawClassSkillTree(parent)
    parent:Clear()
    local parentW, parentH = parent:GetSize()

    local class_id = ARK_CLASS_CLIENT.PlayerClass
    if not class_id or not CLASS_SKILL_TREES[class_id] then return end

    local classData = CLASS_SKILL_TREES[class_id]
    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local learnedJutsus = ARK_CLASS_CLIENT.JutsuLevels or {}
    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "")

    local bgMat = Material("ark_naturev2/ark_naturebackground.png", "smooth noclamp")
    parent.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(bgMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local mainBG = vgui.Create("DPanel", parent)
    local mainW, mainH = ArkInventoryUI.CalcSize({ w = 576, h = 876 })
    local mainX, mainY = ArkInventoryUI.CalcPos({ x = 1345, y = 210 })
    mainBG:SetSize(mainW, mainH)
    mainBG:SetPos(mainX, mainY)
    mainBG.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matMainBG)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local treePanel = vgui.Create("DPanel", parent)
    treePanel:SetSize(parentW, parentH)
    treePanel:SetPos(0, 0)
    treePanel.Paint = function() end
    treePanel:SetMouseInputEnabled(true)

    local overlay = vgui.Create("DPanel", parent)
    overlay:SetSize(parentW, parentH)
    overlay:SetZPos(100)
    overlay.Paint = function() end
    overlay:SetMouseInputEnabled(false)
    ArkInventory._classOverlay = overlay

    local pointsLabel = vgui.Create("DLabel", overlay)
    local px, py = ArkInventoryUI.CalcPos({x = 1034, y = 230})
    pointsLabel:SetPos(px, py)
    pointsLabel:SetFont("ArkJutsu_Title")
    pointsLabel:SetText("Points de compétence : " .. skillPoints)
    pointsLabel:SetColor(Color(232, 168, 72))
    pointsLabel:SizeToContents()
    ArkInventory._classPointsLabel = pointsLabel

    local GEM_COST = ARK_GEMS.PRIX_RESET or 200

    local resetBtn = vgui.Create("DButton", parent)
    resetBtn:SetZPos(1000000)
    local rbW, rbH = ArkInventoryUI.CalcSize({ w = 209, h = 46 })
    local rx, ry = ArkInventoryUI.CalcPos({x = 351, y = 990})
    resetBtn:SetSize(rbW, rbH)
    resetBtn:SetPos(rx, ry)
    resetBtn:SetText("Reset Points")
    resetBtn:SetFont("ArkJutsu_Stat")
    resetBtn:SetTextColor(Color(255, 255, 255))

    local resetCountLabel = vgui.Create("DLabel", parent)
    resetCountLabel:SetFont("ArkJutsu_Small")
    resetCountLabel:SetZPos(1000000)
    resetCountLabel:SetText("Coût : " .. ARK_GEMS.Libelle(GEM_COST))
    resetCountLabel:SetTextColor(Color(255, 255, 255, 150))
    resetCountLabel:SizeToContents()
    local rccx, rccy = ArkInventoryUI.CalcPos({x = 351, y = 965})
    resetCountLabel:SetPos(rccx, rccy)
    ArkInventory._resetCountLabelClass = resetCountLabel

    local resetMat = Material("ark_naturev2/ark_bouton_reset.png", "smooth noclamp")
    resetBtn.OnCursorEntered = function() surface.PlaySound("ark_sound/ark_hover.wav") end
    resetBtn.DoClick = function()
        if not ARK_GEMS.PeutPayer(LocalPlayer(), GEM_COST) then
            surface.PlaySound("common/wpn_denyselect.wav")
            return
        end
        -- Le joueur choisit ses gemmes : bleues au prix, ou jaunes au double.
        ARK_GEMS.Demander{
            titre = "Réinitialiser la classe",
            texte = "Voulez-vous réinitialiser vos jutsus de classe ?",
            prix = GEM_COST,
            onChoix = function(devise)
                net.Start("Ark_ResetSkillsTree")
                    net.WriteString("reset")
                    net.WriteString("class")
                    ARK_GEMS.EcrireDevise(devise)
                net.SendToServer()
            end,
        }
    end
    resetBtn.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, s:IsHovered() and 255 or 200)
        surface.SetMaterial(resetMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local rerollBtn = vgui.Create("DButton", parent)
    rerollBtn:SetZPos(1000001)
    local rrW, rrH = ArkInventoryUI.CalcSize({ w = 209, h = 46 })
    local rrx, rry = ArkInventoryUI.CalcPos({x = 108, y = 990})
    rerollBtn:SetSize(rrW, rrH)
    rerollBtn:SetPos(rrx, rry)
    rerollBtn:SetText("Changer Classe")
    rerollBtn:SetFont("ArkJutsu_Stat")
    rerollBtn:SetTextColor(Color(255, 255, 255))

    local rerollCountLabel = vgui.Create("DLabel", parent)
    rerollCountLabel:SetFont("ArkJutsu_Small")
    rerollCountLabel:SetZPos(1000001)
    rerollCountLabel:SetText("Coût : " .. ARK_GEMS.Libelle(GEM_COST))
    rerollCountLabel:SetTextColor(Color(255, 255, 255, 150))
    rerollCountLabel:SizeToContents()
    local rrlx, rrly = ArkInventoryUI.CalcPos({x = 108, y = 965})
    rerollCountLabel:SetPos(rrlx, rrly)
    ArkInventory._rerollCountLabelClass = rerollCountLabel

    rerollBtn.OnCursorEntered = function() surface.PlaySound("ark_sound/ark_hover.wav") end
    rerollBtn.DoClick = function()
        if not ARK_GEMS.PeutPayer(LocalPlayer(), GEM_COST) then
            surface.PlaySound("common/wpn_denyselect.wav")
            return
        end
        ARK_GEMS.Demander{
            titre = "Changer de classe",
            texte = "Voulez-vous changer de classe ? Cela réinitialisera TOUS vos jutsus de classe.",
            prix = GEM_COST,
            onChoix = function(devise)
                net.Start("Ark_ResetSkillsTree")
                    net.WriteString("reroll")
                    net.WriteString("class")
                    ARK_GEMS.EcrireDevise(devise)
                net.SendToServer()
            end,
        }
    end
    rerollBtn.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, s:IsHovered() and 255 or 200)
        surface.SetMaterial(resetMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local selectMat = Material("ark_naturev2/ark_bouton_select.png", "smooth noclamp")
    local selW, selH = ArkInventoryUI.CalcSize({ w = 211, h = 46 })
    local startY = RY(260)

    local classBtn = vgui.Create("DButton", parent)
    classBtn:SetZPos(1000002)
    classBtn:SetSize(selW, selH)
    classBtn:SetPos(0, startY)
    classBtn:SetText("")

    classBtn.Paint = function(s, w, h)
        local hovered = s:IsHovered()
        local alpha = hovered and 255 or 200

        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(selectMat)
        surface.DrawTexturedRect(0, 0, w, h)

        local name = string.upper(classData.name or class_id)
        draw.SimpleText(name, "ArkJutsu_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local S = ArkInventoryUI.Scale
    local iconSizeW, iconSizeH = ArkInventoryUI.CalcSize({ w = 140, h = 140 })
    local iconSize = iconSizeW
    local spacingX, _ = ArkInventoryUI.CalcSize({ w = 150, h = 0 })

    local rankOffsets = {
        E = { x = 302, y = 320 },
        D = { x = 347, y = 742 },
        C = { x = 629, y = 609 },
        B = { x = 947, y = 700 },
        S = { x = 982, y = 388 },
    }

    local sortedJutsus = {}
    for key, data in pairs(classData.jutsus or {}) do
        table.insert(sortedJutsus, { key = key, data = data })
    end

    local rankOrder = { E = 1, D = 2, C = 3, B = 4, S = 5 }
    table.sort(sortedJutsus, function(a, b)
        local rankA = rankOrder[a.data.rank] or 99
        local rankB = rankOrder[b.data.rank] or 99
        return rankA < rankB
    end)

    local function getGradeIndex(grade)
        if not ARK_GRADES_ORDERED then return nil end
        for i, g in ipairs(ARK_GRADES_ORDERED) do
            if g == grade then return i end
        end
        return nil
    end

    ArkInventory._classJutsuIcons = {}
    ArkInventory._state = ArkInventory._state or {}
    local rankCounts = {}

    for i, jutsuInfo in ipairs(sortedJutsus) do
        local key = jutsuInfo.key
        local data = jutsuInfo.data
        local rank = data.rank or "E"
        local rankOffset = rankOffsets[rank] or { x = 0, y = 0 }

        rankCounts[rank] = (rankCounts[rank] or 0) + 1
        local offsetIdx = rankCounts[rank] - 1

        local x, y = ArkInventoryUI.CalcPos({
            x = rankOffset.x + (offsetIdx * 170),
            y = rankOffset.y
        })

        local playerGradeIndex = getGradeIndex(playerGrade)
        local requiredGradeIndex = getGradeIndex(data.prereq_grade)
        local hasRequiredGrade = not requiredGradeIndex or (playerGradeIndex and playerGradeIndex >= requiredGradeIndex)

        local learnedLevel = learnedJutsus[key] or 0
        local isUnlocked = learnedLevel > 0
        local prereqKey = data.prereq_jutsu
        local prereqLearned = not prereqKey or (learnedJutsus[prereqKey] or 0) > 0
        local canUnlock = prereqLearned and not isUnlocked and skillPoints >= data.skill_point_cost and hasRequiredGrade

        local icon = vgui.Create("DImageButton", treePanel)
        icon:SetPos(x, y)
        icon:SetSize(iconSize, iconSize)
        icon:SetImage(ARK_JutsuIconPath(data.icon))

        ArkInventory._classJutsuIcons[key] = {
            btn = icon,
            data = data,
            pos = { x = x, y = y },
        }

        if isUnlocked or canUnlock then
            icon:SetColor(color_white)
        else
            icon:SetColor(Color(50, 50, 50, 255))
        end

        icon.Paint = function(self, w, h)
            local img = self:GetImage()
            if not img then return end
            surface.SetDrawColor(self:GetColor())
            surface.SetMaterial(GetMatCached(img))
            surface.DrawTexturedRect(0, 0, w, h)
        end

        icon.DoClick = function()
            ArkInventory._state = ArkInventory._state or {}
            if ArkInventory._state.lastJutsuClick and CurTime() - ArkInventory._state.lastJutsuClick < 0.25 then return end
            ArkInventory._state.lastJutsuClick = CurTime()

            surface.PlaySound("ark_sound/ark_click.wav")

            local freshLearned  = ARK_CLASS_CLIENT.JutsuLevels or {}
            local freshSP       = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
            local freshLevel    = freshLearned[key] or 0
            local freshUnlocked = freshLevel > 0
            local freshPrereq   = not prereqKey or (freshLearned[prereqKey] or 0) > 0
            local freshCanUnlock = freshPrereq and not freshUnlocked
                                   and freshSP >= (data.skill_point_cost or 1)
                                   and hasRequiredGrade

            ArkInventory.BuildClassJutsuInfoPanel(
                parent,
                key,
                data,
                freshLevel,
                freshSP,
                freshUnlocked,
                freshCanUnlock,
                hasRequiredGrade,
                freshPrereq,
                class_id
            )
            ArkInventory._state.selectedClassJutsu = key
        end

        if ArkInventory._state.selectedClassJutsu == key then
            icon.DoClick()
        end
    end

    if not ArkInventory._state.selectedClassJutsu and #sortedJutsus > 0 then
        local first = sortedJutsus[1]
        if first and ArkInventory._classJutsuIcons[first.key] then
            ArkInventory._classJutsuIcons[first.key].btn.DoClick()
        end
    end
end

function ArkInventory.BuildClassJutsuInfoPanel(parent, key, data, learnedLevel, skillPoints, isUnlocked, canUnlock, hasRequiredGrade, prereqLearned, class_id)
    local S = ArkInventoryUI.Scale or 1
    local function RX(x) return x * S end
    local function RY(y) return y * S end

    if IsValid(ArkInventory._state.jutsuLogo) then ArkInventory._state.jutsuLogo:Remove() end
    if IsValid(ArkInventory._state.jutsuStats) then ArkInventory._state.jutsuStats:Remove() end
    if IsValid(ArkInventory._state.videoSlot) then ArkInventory._state.videoSlot:Remove() end
    if IsValid(ArkInventory._state.upgradeBtn) then ArkInventory._state.upgradeBtn:Remove() end
    if IsValid(ArkInventory._state.levelColumn) then ArkInventory._state.levelColumn:Remove() end

    local logo = vgui.Create("DImage", parent)
    ArkInventory._state.jutsuLogo = logo
    local lgSize = RX(160)
    local lgX, lgY = ArkInventoryUI.CalcPos({ x = 1550, y = 290 })
    logo:SetSize(lgSize, lgSize)
    logo:SetPos(lgX, lgY)
    logo:SetImage(ARK_JutsuIconPath(data.icon))
    logo:SetZPos(1001)

    local videoSlot = vgui.Create("DImage", parent)
    ArkInventory._state.videoSlot = videoSlot
    local vsW, vsH = ArkInventoryUI.CalcSize({ w = 535, h = 268 })
    local vsX, vsY = ArkInventoryUI.CalcPos({ x = 1362, y = 492 })
    videoSlot:SetSize(vsW, vsH)
    videoSlot:SetPos(vsX, vsY)
    videoSlot:SetImage("ark_naturev2/ark_videoslot.png")
    videoSlot:SetZPos(1001)

    local upgradeBtn = vgui.Create("DButton", parent)
    ArkInventory._state.upgradeBtn = upgradeBtn
    local ubW, ubH = ArkInventoryUI.CalcSize({ w = 293, h = 68 })
    local ubX, ubY = ArkInventoryUI.CalcPos({ x = 1492, y = 951 })
    upgradeBtn:SetSize(ubW, ubH)
    upgradeBtn:SetPos(ubX, ubY)
    upgradeBtn:SetZPos(1005)

    if not isUnlocked then
        upgradeBtn:SetText("Débloquer (" .. (data.skill_point_cost or 1) .. " PC)")
        upgradeBtn:SetEnabled(canUnlock)
    elseif learnedLevel < (data.max_level or 1) then
        upgradeBtn:SetText("Améliorer (" .. (data.skill_point_cost or 1) .. " PC)")
        upgradeBtn:SetEnabled(skillPoints >= (data.skill_point_cost or 1))
    else
        upgradeBtn:SetText("Niveau Maximum")
        upgradeBtn:SetEnabled(false)
    end

    upgradeBtn._txt = upgradeBtn:GetText()
    local btnMat = Material("ark_naturev2/ark_bouton_ameliorer.png", "smooth noclamp")
    upgradeBtn.Paint = function(s, w, h)
        s:SetText("")
        local alpha = ((ArkInventory._classState and ArkInventory._classState.upgrading) or not s:IsEnabled()) and 100 or (s:IsHovered() and 255 or 200)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(btnMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(s._txt, "ArkJutsu_Stat", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    upgradeBtn.DoClick = function()
        -- Verrou PROPRE aux classes : _state.upgrading est partage avec
        -- l'arbre de nature — un refus de classe gelait les deux boutons a la
        -- fois, et rien ne les liberait plus de toute la session.
        if ArkInventory._classState and ArkInventory._classState.upgrading then return end
        ArkInventory._classState = ArkInventory._classState or {}
        surface.PlaySound(not isUnlocked and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")
        ArkInventory._classState.upgrading = true
        net.Start("ARK_Class_UpgradeJutsu")
            net.WriteString(key)
        net.SendToServer()

        -- Filet inconditionnel : reponse perdue = bouton re-arme quand meme.
        timer.Create("ArkClass_UpgradeTimeout", 3, 1, function()
            if ArkInventory._classState then
                ArkInventory._classState.upgrading = false
            end
        end)
    end

    local maxLvl = data.max_level or 1
    local levelColumn = vgui.Create("DPanel", parent)
    ArkInventory._state.levelColumn = levelColumn
    local colW, colH = RX(40), RY(188)
    local colX, colY = ArkInventoryUI.CalcPos({ x = 1465, y = 277 })
    levelColumn:SetSize(colW, colH)
    levelColumn:SetPos(colX, colY)
    levelColumn:SetZPos(1001)
    levelColumn.Paint = function(s, w, h)
        draw.RoundedBox(12, 0, 0, w, h, _CP[1])
    end

    local itemH = colH / maxLvl
    for i = 1, maxLvl do
        local lbl = vgui.Create("DLabel", levelColumn)
        lbl:SetFont("ArkJutsu_Level")
        lbl:SetText(i)
        lbl:SetSize(colW, itemH)
        lbl:SetPos(0, (i-1) * itemH)
        lbl:SetContentAlignment(5)

        if i <= learnedLevel then
            lbl:SetTextColor(Color(255, 255, 255))
            if i == learnedLevel then
                lbl.Paint = function(s, w, h)
                    surface.SetDrawColor(232, 168, 72, 255)
                    surface.DrawRect(w*0.2, h-RY(6), w*0.6, RY(3))
                end
            end
        else
            lbl:SetTextColor(Color(97, 110, 131))
        end
    end

    local statsPanel = vgui.Create("DPanel", parent)
    ArkInventory._state.jutsuStats = statsPanel
    local stW, _ = ArkInventoryUI.CalcSize({ w = 530, h = 0 })
    local stX, stY = ArkInventoryUI.CalcPos({ x = 1365, y = 765 })
    local _, limitY = ArkInventoryUI.CalcPos({ x = 0, y = 945 })
    statsPanel:SetPos(stX, stY)
    statsPanel:SetWide(stW)
    statsPanel:SetTall(limitY - stY)
    statsPanel:SetZPos(1001)
    statsPanel.Paint = function() end

    local titleLbl = vgui.Create("DLabel", statsPanel)
    titleLbl:SetFont("ArkJutsu_Title")
    titleLbl:SetTextColor(Color(255, 255, 255))
    titleLbl:SetText(data.name or key)
    titleLbl:Dock(TOP)
    titleLbl:DockMargin(RX(10), RY(5), 0, RY(5))
    titleLbl:SizeToContents()

    local lvlIdx  = (data.levels[learnedLevel + 1]) and (learnedLevel + 1) or learnedLevel
    local lvlData = (data.levels[learnedLevel + 1] or data.levels[learnedLevel]) or {}

    local function EQv(stat, fallback)
        return (ARK_EQ and ARK_EQ.DisplayStat) and ARK_EQ.DisplayStat(key, stat, lvlIdx, fallback) or fallback
    end

    local function BuildMarkupDescription()
        local cGray = "<colour=200,200,200>"
        local cWhite = "<colour=255,255,255>"
        local str = "<font=ArkJutsu_Desc>" .. cGray .. "Ce jutsu"

        local vChakra = EQv("chakra_cost", lvlData.chakra_cost)
        local vDamage = EQv("damage", lvlData.damage)
        local vDps    = EQv("damage_per_second", lvlData.damage_per_second)
        local vRadius = EQv("radius", lvlData.radius)
        local vProj   = EQv("ProjectileCount", lvlData.ProjectileCount)
        local vCd     = EQv("cooldown", lvlData.cooldown)

        if vChakra and vChakra ~= 0 then
            str = str .. " coûte <font=ArkJutsu_Stat><colour=120,180,255>" .. vChakra .. " chakra</colour></font>"
        end
        if vDamage and vDamage ~= 0 then
            str = str .. " et inflige <font=ArkJutsu_Stat><colour=255,90,90>" .. vDamage .. " dégâts</colour></font>"
        elseif vDps and vDps ~= 0 then
            str = str .. " et inflige <font=ArkJutsu_Stat><colour=255,90,90>" .. vDps .. " DPS</colour></font>"
        end
        if vRadius and vRadius ~= 0 then
            str = str .. " sur une zone de <font=ArkJutsu_Stat><colour=100,255,150>" .. vRadius .. "</colour></font>"
        end
        if vProj and vProj ~= 0 then
            str = str .. " en lançant <font=ArkJutsu_Stat>" .. cWhite .. vProj .. " projectiles</colour></font>"
        end
        str = str .. "."
        if vCd and vCd ~= 0 then
            str = str .. " Cooldown : <font=ArkJutsu_Stat><colour=255,220,80>" .. vCd .. "s</colour></font>."
        end
        if lvlData.description and lvlData.description ~= "" then
            str = str .. "\n\n" .. cGray .. lvlData.description .. "</colour>"
        end
        str = str .. "</colour></font>"
        return str
    end

    local descMarkup = markup.Parse(BuildMarkupDescription(), statsPanel:GetWide() - RX(20))
    local descContainer = vgui.Create("DPanel", statsPanel)
    descContainer:Dock(FILL)
    descContainer.Paint = function(s, w, h)
        descMarkup:Draw(0, 0, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end

hook.Add("OnClassUpdated", "Ark_Class_DynamicUpdate", function()
    if not IsValid(ArkInventory.frame) or ArkInventory.CurrentView ~= "classes" then return end

    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local learned = ARK_CLASS_CLIENT.JutsuLevels or {}
    local class_id = ARK_CLASS_CLIENT.PlayerClass

    if not class_id or not CLASS_SKILL_TREES or not CLASS_SKILL_TREES[class_id] then
        ArkInventory.RefreshUI()
        return
    end

    local classData = CLASS_SKILL_TREES[class_id]
    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "")

    local function getGradeIndex(grade)
        if not ARK_GRADES_ORDERED then return nil end
        for i, g in ipairs(ARK_GRADES_ORDERED) do
            if g == grade then return i end
        end
        return nil
    end

    local parent = ArkInventory.frame.Content

    local updatedLabel = false

    if IsValid(ArkInventory._classPointsLabel) then
        ArkInventory._classPointsLabel:SetText("Points de compétence : " .. skillPoints)
        ArkInventory._classPointsLabel:SizeToContents()
        updatedLabel = true
    end

    -- Le cout se lit dans les deux devises, comme a la creation du bouton et
    -- sur l'ecran de paiement (ARK_GEMS.Demander).
    local libelleCout = "Coût : " .. (ARK_GEMS and ARK_GEMS.Libelle(ARK_GEMS.PRIX_RESET or 200) or "200 gemmes")
    if IsValid(ArkInventory._rerollCountLabelClass) then
        ArkInventory._rerollCountLabelClass:SetText(libelleCout)
        ArkInventory._rerollCountLabelClass:SizeToContents()
    end
    if IsValid(ArkInventory._resetCountLabelClass) then
        ArkInventory._resetCountLabelClass:SetText(libelleCout)
        ArkInventory._resetCountLabelClass:SizeToContents()
    end

    if not updatedLabel then
        ArkInventory.RefreshUI()
        return
    end

    if IsValid(ArkInventory._classPointsLabel) then
        ArkInventory._classPointsLabel:SetText("Points de compétence : " .. skillPoints)
        ArkInventory._classPointsLabel:SizeToContents()
    end

    if IsValid(ArkInventory._rerollCountLabelClass) then
        ArkInventory._rerollCountLabelClass:SetText(libelleCout)
        ArkInventory._rerollCountLabelClass:SizeToContents()
    end
    if IsValid(ArkInventory._resetCountLabelClass) then
        ArkInventory._resetCountLabelClass:SetText(libelleCout)
        ArkInventory._resetCountLabelClass:SizeToContents()
    end

    if ArkInventory._classJutsuIcons then
        for key, ref in pairs(ArkInventory._classJutsuIcons) do
            if IsValid(ref.btn) then
                local data = ref.data
                local lvl = learned[key] or 0
                local unlocked = lvl > 0

                local prereqKey = data.prereq_jutsu
                local prereqLearned = not prereqKey or (learned[prereqKey] or 0) > 0

                local pIdx = getGradeIndex(playerGrade)
                local rIdx = getGradeIndex(data.prereq_grade)
                local hasGrade = not rIdx or (pIdx and pIdx >= rIdx)

                local canUnlock = prereqLearned and not unlocked and skillPoints >= data.skill_point_cost and hasGrade

                if unlocked or canUnlock then
                    ref.btn:SetColor(color_white)
                else
                    ref.btn:SetColor(Color(50, 50, 50, 255))
                end
            end
        end
    end

    if ArkInventory._state.selectedClassJutsu then
        local key = ArkInventory._state.selectedClassJutsu
        if key and classData.jutsus[key] then
            local lvlNow = learned[key] or 0
            local data = classData.jutsus[key]

            local isUnlocked = lvlNow > 0
            local prereqKey = data.prereq_jutsu
            local prereqLearned = not prereqKey or (learned[prereqKey] or 0) > 0

            local pIdx = getGradeIndex(playerGrade)
            local rIdx = getGradeIndex(data.prereq_grade)
            local hasGrade = not rIdx or (pIdx and pIdx >= rIdx)

            local canUnlock = prereqLearned and not isUnlocked and skillPoints >= data.skill_point_cost and hasGrade

            ArkInventory.BuildClassJutsuInfoPanel(
                parent,
                key,
                data,
                lvlNow,
                skillPoints,
                isUnlocked,
                canUnlock,
                hasGrade,
                prereqLearned,
                class_id
            )
        end
    end
end)

print("[ARK CLASSES] Client menu integration loaded")

