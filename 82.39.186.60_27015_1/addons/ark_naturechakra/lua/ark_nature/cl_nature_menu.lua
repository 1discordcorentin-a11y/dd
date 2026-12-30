-- oink.industries
-- lua source: addons/ark_naturechakra/lua/ark_nature/cl_nature_menu.lua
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

local ArkNatureUI = {
    PATHS = {
        AMELIORER  = "ark_naturev2/ark_bouton_ameliorer.png",
        RESET      = "ark_naturev2/ark_bouton_reset.png",
        SELECT     = "ark_naturev2/ark_bouton_select.png",
        ETOILE     = "ark_naturev2/ark_etoile.png",
        LEVEL      = "ark_naturev2/ark_level.png",
        MAIN       = "ark_naturev2/ark_main.png",
        MAINTOP    = "ark_naturev2/ark_maintop.png",
        TREE       = "ark_naturev2/ark_tree.png",
        VIDEOSLOT  = "ark_naturev2/ark_videoslot.png",
        BACKGROUND = "ark_naturev2/ark_naturebackground.png"
    }
}

-- Materiau hoiste hors du Paint (zero Material() par frame)
local matNatureMain = Material(ArkNatureUI.PATHS.MAIN, "smooth noclamp")

local function CreateNatureScaledFonts()
    local S = ArkInventoryUI and ArkInventoryUI.Scale or 1
    surface.CreateFont("ArkNature_TitleFont", { font = "Chinese Rocks Rg", size = math.Round(28 * S), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkNature_TextFont",  { font = "Poppins", size = math.Round(20 * S), weight = 500, antialias = true, extended = true })

    -- Les symboles restent en Arial : ce sont des kanji (火 風 雷 土 水), et ni
    -- Chinese Rocks ni Poppins ne portent le japonais — ils tomberaient sur une
    -- police de secours au rendu imprevisible.

    surface.CreateFont("ArkNature_SymbolFont_Normal", { font = "Arial", size = math.Round(80 * S), weight = 900, antialias = true })
    surface.CreateFont("ArkNature_SymbolFont_Hover",  { font = "Arial", size = math.Round(90 * S), weight = 900, antialias = true })

    surface.CreateFont("ArkNature_SelectionFont_Normal", { font = "Arial", size = math.Round(150 * S), weight = 900, antialias = true })
    surface.CreateFont("ArkNature_SelectionFont_Hover",  { font = "Arial", size = math.Round(160 * S), weight = 900, antialias = true })
end
CreateNatureScaledFonts()

local NATURE_ORDER_LABELS = {
    [1] = "première",
    [2] = "seconde",
    [3] = "troisième"
}

local natureSymbols = {
    Katon  = "火",
    Futon  = "風",
    Raiton = "雷",
    Doton  = "土",
    Suiton = "水"
}

local natureColors = {
    Katon  = Color(220, 50, 50),
    Futon  = Color(80, 200, 80),
    Raiton = Color(255, 220, 50),
    Doton  = Color(160, 82, 45),
    Suiton = Color(70, 130, 230)
}

local orderedNatures = { "Katon", "Futon", "Raiton", "Doton", "Suiton" }

net.Receive("Ark_SyncChakraFull", function()
    local len = net.ReadUInt(32)
    local data
    if len and len > 0 and len < 1048576 then
        local ok, result = pcall(function()
            local compressed = net.ReadData(len)
            local json = compressed and util.Decompress(compressed)
            return json and util.JSONToTable(json)
        end)
        if ok then data = result end
    end
    if not data then return end

    LocalPlayer().Ark_Jutsus = data.jutsus or {}
    LocalPlayer().Ark_Natures = data.natures or {}
    LocalPlayer().Ark_ClanJutsus = data.clan_jutsus or {}

    LocalPlayer().Ark_SubJutsus = data.sub_jutsus or {}
    LocalPlayer().Ark_TaiJutsus = data.taijutsus or {}
    LocalPlayer().Ark_KG_Jutsus = data.kg_jutsus or {}
    LocalPlayer().Ark_ClassJutsus = data.class_jutsus or {}

    LocalPlayer():SetNWInt("CharacterSkillPoints", data.skillpoints or 0)

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = {}

    local function MergeToCombat(tbl)
        for k, v in pairs(tbl or {}) do
            ARK_COMBAT.LearnedJutsus[k] = v
        end
    end

    MergeToCombat(LocalPlayer().Ark_Jutsus)
    MergeToCombat(LocalPlayer().Ark_ClanJutsus)
    MergeToCombat(LocalPlayer().Ark_SubJutsus)
    MergeToCombat(LocalPlayer().Ark_TaiJutsus)
    MergeToCombat(LocalPlayer().Ark_KG_Jutsus)
    MergeToCombat(LocalPlayer().Ark_ClassJutsus)

    ARK_COMBAT.SkillPoints = data.skillpoints or 0
    ARK_COMBAT.Natures = data.natures or {}

    if ArkInventory and ArkInventory._state and ArkInventory._state.upgrading then
        ArkInventory._state.upgrading = false
        timer.Remove("Ark_UpgradeTimeout")
    end

    if table.IsEmpty(LocalPlayer().Ark_Natures) then
        ARK_COMBAT.EquippedJutsus = {}

        if IsValid(ArkInventory.frame)
        and ArkInventory.CurrentView == "nature_chakra"
        and IsValid(ArkInventory.frame.Content) then

            local parent = ArkInventory.frame.Content
            parent:Clear()
            ArkInventory._state = {}
            ArkInventory._jutsuIcons = {}

            timer.Simple(0, function()
                if IsValid(parent) then
                    ArkInventory.DrawNatureChakra(parent, ArkInventory.GetClientInventory())
                end
            end)
        end
    end

    hook.Run("OnJutsusUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

local function CleanNatureList(list)
    local out, seen = {}, {}
    if not istable(list) then return out end

    for _, n in ipairs(list) do
        if n and n ~= "" and not seen[n] then
            seen[n] = true
            table.insert(out, n)
        end
    end

    return out
end

local function DrawChosenNatureView(parent, natures)
    parent:Clear()
    ArkInventory._state = ArkInventory._state or {}

    local parentW, parentH = parent:GetSize()

    local function RX(x) return x * (ArkInventoryUI.Scale or 1) end
    local function RY(y) return y * (ArkInventoryUI.Scale or 1) end

    local mainBG = vgui.Create("DPanel", parent)
    local mainW, mainH = ArkInventoryUI.CalcSize({ w = 576, h = 876 })
    local mainX, mainY = ArkInventoryUI.CalcPos({ x = 1345, y = 210 })
    mainBG:SetSize(mainW, mainH)
    mainBG:SetPos(mainX, mainY)
    mainBG.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matNatureMain)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local treePanel = vgui.Create("DPanel", parent)
    treePanel:SetSize(parentW, parentH)
    treePanel:SetPos(0, 0)
    treePanel.Paint = function() end
    treePanel:SetMouseInputEnabled(true)
    treePanel:SetKeyboardInputEnabled(false)

    local overlay = vgui.Create("DPanel", parent)
    overlay:SetSize(parentW, parentH)
    overlay:SetZPos(100)
    overlay.Paint = function() end
    overlay:SetMouseInputEnabled(false)
    ArkInventory._natureOverlay = overlay

    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local playerGems = LocalPlayer():GetNWInt("ark_gems", 0)
    local GEM_COST = ARK_GEMS.PRIX_RESET or 200

    local pointsLabel = vgui.Create("DLabel", overlay)
    local px, py = ArkInventoryUI.CalcPos({x = 1034, y = 230})
    pointsLabel:SetPos(px, py)
    pointsLabel:SetFont("ArkNature_TitleFont")
    pointsLabel:SetText("Points de compétence : " .. skillPoints)
    pointsLabel:SetColor(Color(255, 200, 0))
    pointsLabel:SizeToContents()
    ArkInventory._pointsLabel = pointsLabel

    local rerollCount = vgui.Create("DLabel", parent)
    rerollCount:SetFont("ArkNature_TextFont")
    rerollCount:SetText("Coût : " .. ARK_GEMS.Libelle(GEM_COST))
    rerollCount:SetTextColor(Color(255, 255, 255, 150))
    rerollCount:SizeToContents()
    local rcx, rcy = ArkInventoryUI.CalcPos({x = 108, y = 965})
    rerollCount:SetPos(rcx, rcy)
    ArkInventory._rerollCountLabel = rerollCount

    local resetCount = vgui.Create("DLabel", parent)
    resetCount:SetFont("ArkNature_TextFont")
    resetCount:SetText("Coût : " .. ARK_GEMS.Libelle(GEM_COST))
    resetCount:SetTextColor(Color(255, 255, 255, 150))
    resetCount:SizeToContents()
    local rccx, rccy = ArkInventoryUI.CalcPos({x = 351, y = 965})
    resetCount:SetPos(rccx, rccy)
    ArkInventory._resetCountLabel = resetCount

    local resetPointsBtn = vgui.Create("DButton", parent)
    resetPointsBtn:SetZPos(1000000)
    local rbW, rbH = ArkInventoryUI.CalcSize({ w = 209, h = 46 })
    resetPointsBtn:SetSize(rbW, rbH)
    local rx, ry = ArkInventoryUI.CalcPos({x = 351, y = 990})
    resetPointsBtn:SetPos(rx, ry)
    resetPointsBtn:SetText("Reset Points")
    resetPointsBtn:SetFont("ArkNature_TextFont")
    resetPointsBtn:SetTextColor(Color(255, 255, 255))

    local resetMat = Material(ArkNatureUI.PATHS.RESET, "smooth noclamp")
    resetPointsBtn.OnCursorEntered = function() surface.PlaySound("ark_sound/ark_hover.wav") end
    resetPointsBtn.DoClick = function()
        if not ARK_GEMS.PeutPayer(LocalPlayer(), GEM_COST) then
            surface.PlaySound("common/wpn_denyselect.wav")
            return
        end
        -- LE RESET DE L'ONGLET NATURE NE RESET QUE LA NATURE.
        --
        -- Ce bouton envoyait le mode « rest », qui efface la nature, le clan, le
        -- taijutsu, le kenjutsu ET le kekkei genkai d'un seul coup. Un joueur qui
        -- voulait juste repartir sur son arbre elementaire perdait cinq arbres
        -- pour 200 gemmes.
        --
        -- Le serveur sait resetter un seul arbre depuis toujours : cinq modes
        -- mono-arbre existent et aucun client ne les envoyait.
        ARK_GEMS.Demander{
            titre = "Réinitialiser la nature",
            texte = "Réinitialiser vos points de techniques de NATURE ?",
            prix = GEM_COST,
            onChoix = function(devise)
                net.Start("Ark_ResetSkillsTree")
                    net.WriteString("reset")
                    net.WriteString("nature")
                    ARK_GEMS.EcrireDevise(devise)
                net.SendToServer()
            end,
        }
    end
    resetPointsBtn.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 200)
        surface.SetMaterial(resetMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local rerollBtn = vgui.Create("DButton", parent)
    rerollBtn:SetZPos(1000001)
    local selW, selH = ArkInventoryUI.CalcSize({ w = 211, h = 46 })
    rerollBtn:SetSize(selW, selH)
    local sx, sy = ArkInventoryUI.CalcPos({x = 108, y = 990})
    rerollBtn:SetPos(sx, sy)
    rerollBtn:SetText("Changer Nature")
    rerollBtn:SetFont("ArkNature_TextFont")
    rerollBtn:SetTextColor(Color(255, 255, 255))

    rerollBtn.OnCursorEntered = function() surface.PlaySound("ark_sound/ark_hover.wav") end
    rerollBtn.DoClick = function()
        if not ARK_GEMS.PeutPayer(LocalPlayer(), GEM_COST) then
            surface.PlaySound("common/wpn_denyselect.wav")
            return
        end
        -- ON DIT LAQUELLE ON ABANDONNE.
        --
        -- Sans cible, le serveur retire TOUTES les natures : un jonin qui
        -- voulait echanger son Raiton perdait aussi son Katon et repartait au
        -- tirage au sort. Le meme bouton du nouvel ecran, au meme prix,
        -- n'echangeait que l'arbre affiche.
        local vise = ArkInventory._state and ArkInventory._state.selectedNature
        ARK_GEMS.Demander{
            titre = "Changer de nature",
            texte = "Abandonner " .. string.upper(tostring(vise or "votre nature")) .. " ?",
            prix = GEM_COST,
            onChoix = function(devise)
                net.Start("Ark_ResetSkillsTree")
                    net.WriteString("reroll")
                    net.WriteString(vise and ("nature:" .. vise) or "nature")
                    ARK_GEMS.EcrireDevise(devise)
                net.SendToServer()
            end,
        }
    end
    rerollBtn.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 200)
        surface.SetMaterial(resetMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local chosen = natures
    local count = #chosen
    if count <= 0 then return end

    local selected = ArkInventory._state.selectedNature
    local selectedIsValid = false
    for _, n in ipairs(chosen) do
        if n == selected then
            selectedIsValid = true
            break
        end
    end
    if not selectedIsValid then
        selected = chosen[1]
        ArkInventory._state.selectedNature = selected
    end

    local btnW, btnH = RX(80), RY(80)
    local btnSpacing = RX(20)
    local totalWidth = (count * btnW) + ((count - 1) * btnSpacing)

    local treeW = RX(870)
    local treeX = RX(292)
    local startX = treeX + (treeW - totalWidth) / 2
    local startY = RY(338)

    local function RedrawTree()
        if not IsValid(treePanel) then return end
        treePanel:Clear()

        if IsValid(ArkInventory._pointsLabel) then
            local sp = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
            ArkInventory._pointsLabel:SetText("Points de compétence : " .. sp)
            ArkInventory._pointsLabel:SizeToContents()
        end

        local currentSelected = ArkInventory._state.selectedNature
        local inv = ArkInventory.GetClientInventory() or {}
        inv.jutsus = LocalPlayer().Ark_Jutsus or {}

        ArkInventory.DrawJutsuSkillTree(treePanel, inv, currentSelected)

        local jutsuTree = JUTSU_SKILL_TREES[currentSelected]
        if jutsuTree then
            local sorted = {}
            for k, v in pairs(jutsuTree) do table.insert(sorted, {key = k, data = v}) end
            local rankOrder = { E = 1, D = 2, C = 3, B = 4, S = 5 }
            table.sort(sorted, function(a, b)
                return (rankOrder[a.data.rank] or 99) < (rankOrder[b.data.rank] or 99)
            end)

            local targetJutsu = nil
            local selectedKey = ArkInventory._state.selectedJutsu

            if selectedKey and jutsuTree[selectedKey] then
                targetJutsu = { key = selectedKey, data = jutsuTree[selectedKey] }
            elseif sorted[1] then
                targetJutsu = sorted[1]
            end

            if targetJutsu then
                local key, data = targetJutsu.key, targetJutsu.data
                local learnedLevel = (LocalPlayer().Ark_Jutsus or {})[key] or 0
                local spCurrent = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
                local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "")

                local function getGradeIdx(g)
                    if not ARK_GRADES_ORDERED then return nil end
                    for idx, v in ipairs(ARK_GRADES_ORDERED) do if v == g then return idx end end
                    return nil
                end
                local pgIdx = getGradeIdx(playerGrade)
                local reqGIdx = getGradeIdx(data.prereq_grade)
                local hasRequiredGrade = not reqGIdx or (pgIdx and pgIdx >= reqGIdx)

                local isUnlocked = learnedLevel > 0
                local prereqLearned = not data.prereq_jutsu or ((LocalPlayer().Ark_Jutsus or {})[data.prereq_jutsu] or 0) > 0
                local canUnlock = prereqLearned and not isUnlocked and spCurrent >= (data.skill_point_cost or 0) and hasRequiredGrade

                ArkInventory.BuildJutsuInfoPanel(nil, key, data, learnedLevel, spCurrent, isUnlocked, canUnlock, hasRequiredGrade, prereqLearned, currentSelected)
            end
        end
    end

    local selectMat = Material(ArkNatureUI.PATHS.SELECT, "smooth noclamp")
    local selW, selH = ArkInventoryUI.CalcSize({ w = 211, h = 46 })
    local startY_nature = RY(260)
    local spacing_nature = RY(20)

    for i, natureName in ipairs(chosen) do
        local btn = vgui.Create("DButton", parent)
        btn:SetZPos(1000002 + i)
        btn:SetSize(selW, selH)
        btn._curX = (natureName == ArkInventory._state.selectedNature) and 0 or RX(-30)
        btn:SetPos(btn._curX, startY_nature + (i - 1) * (selH + spacing_nature))
        btn:SetText("")
        btn:SetMouseInputEnabled(true)

        btn.Think = function(s)
            local isSelected = (natureName == ArkInventory._state.selectedNature)
            local targetX = isSelected and 0 or RX(-30)
            s._curX = Lerp(FrameTime() * 10, s._curX or targetX, targetX)
            s:SetPos(s._curX, startY_nature + (i - 1) * (selH + spacing_nature))
        end

        btn.OnCursorEntered = function()
            surface.PlaySound("ark_sound/ark_hover.wav")
        end

        btn.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkInventory._state.selectedNature = natureName
            ArkInventory._state.selectedJutsu = nil
            RedrawTree()
        end

        btn.Paint = function(self, w, h)
            local hovered = self:IsHovered()
            local isSelected = (natureName == ArkInventory._state.selectedNature)
            local alpha = isSelected and 255 or (hovered and 220 or 150)

            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(selectMat)
            surface.DrawTexturedRect(0, 0, w, h)

            local name = string.upper(natureName)
            draw.SimpleText(name, "ArkNature_TextFont", w / 2, h / 2,
                color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    RedrawTree()
end

-- UN SEUL PROPRIETAIRE PAR MESSAGE, ET CE N'EST PLUS CET ECRAN.
--
-- net.Receive ecrit dans une table indexee par nom : le dernier fichier charge
-- ecrase le precedent, en silence. Le proprietaire est desormais l'ecran
-- Personnage (ark_personnage), qui rediffuse par le hook Ark_NatureResult.
--
-- LE FIL A CHANGE DE MAIN POUR UNE RAISON PRECISE : cet onglet du F4 doit
-- disparaitre, ses arbres etant refaits ailleurs. Tant qu'il portait le
-- receveur, le supprimer aurait rendu l'acquisition de nature muette dans le
-- nouvel ecran, sans la moindre erreur pour le dire.
hook.Add("Ark_NatureResult", "ArkInvNature_Resultat", function(nature, index, tirage)
    nature = tostring(nature or "")
    index  = tonumber(index) or 0

    timer.Remove("Ark_NatureSpinTimeout")

    -- REFUS DU SERVEUR : chaine vide. On redessine, ce qui re-arme le bouton, et
    -- on n'ecrit aucune nature.
    if nature == "" or index <= 0 then
        if IsValid(ArkInventory.frame) then ArkInventory.RefreshUI() end
        return
    end

    local ply = LocalPlayer()
    if not istable(ply.Ark_Natures) then ply.Ark_Natures = {} end
    ply.Ark_Natures[index] = nature

    -- LA VARIABLE RESEAU APPARTIENT AU SERVEUR : on ne l'ecrit pas ici. Le faire
    -- cote client ne trompe que soi-meme, et laisse croire a une autorite qu'on
    -- n'a pas.
    ply.Ark_CharacterData = ply.Ark_CharacterData or {}
    ply.Ark_CharacterData.ark_natures = ply.Ark_CharacterData.ark_natures or {}
    ply.Ark_CharacterData.ark_natures[index] = nature

    -- LE TIRAGE A SA ROULETTE, LE CHOIX A SON SON. Deux messages, deux gestes :
    -- le tirage rend la main a l'animation en cours, le choix direct annonce
    -- l'acquisition et redessine l'arbre une fois le son passe.
    if tirage then
        local pnl = ArkInventory._state and ArkInventory._state.NatureSelectionPanel
        if IsValid(pnl) and pnl.StartStopSequence then
            pnl:StartStopSequence(nature)
        elseif IsValid(ArkInventory.frame) then
            ArkInventory.RefreshUI()
        end
        return
    end

    surface.PlaySound("ark_ui/ark_nature/ark_" .. string.lower(nature) .. "_unlock.wav")
    timer.Simple(1.5, function()
        if IsValid(ArkInventory.frame) then
            local p = ArkInventory.frame.Content
            p:Clear()
            ArkInventory.DrawNatureChakra(p, ArkInventory.GetClientInventory())
        end
    end)
end)

local function DrawNatureSelection(parent, currentNatures, maxNatures)
    parent:Clear()
    ArkInventory._state = ArkInventory._state or {}
    ArkInventory._state.NatureSelectionPanel = parent

    local parentW, parentH = parent:GetSize()
    local count = #currentNatures
    local nextIndex = math.min(count + 1, maxNatures)
    local S = ArkInventoryUI.Scale or 1

    if count == 0 and not parent._playedIntro then
        surface.PlaySound("ark_ui/ark_nature/ark_intro.wav")
        parent._playedIntro = true
    end

    local isChoiceMode = (nextIndex == 2 or nextIndex == 3)

    local ordLabel = NATURE_ORDER_LABELS[nextIndex] or tostring(nextIndex)
    local titleText = isChoiceMode
        and ("Choisissez votre " .. ordLabel .. " nature de chakra")
        or ("Découvrez votre " .. ordLabel .. " nature de chakra")
    local title = vgui.Create("DLabel", parent)
    title:SetFont("ArkNature_TitleFont")
    title:SetText(titleText)
    title:SetTextColor(Color(255, 255, 255))
    title:SizeToContents()
    local titleX, titleY = ArkInventoryUI.CalcPos({x = (1920 - title:GetWide()/ S) / 2, y = 160})
    title:SetPos(titleX, titleY)

    if count > 0 then
        local chosenPanel = vgui.Create("DPanel", parent)
        local _, panelH = ArkInventoryUI.CalcSize({w = 0, h = 60})
        chosenPanel:SetTall(panelH)
        chosenPanel:SetWide(parentW)
        local _, panelY = ArkInventoryUI.CalcPos({x = 0, y = 120})
        chosenPanel:SetPos(0, panelY)
        chosenPanel.Paint = function() end

        local cSize, _ = ArkInventoryUI.CalcSize({w = 40, h = 0})
        local cSpacing, _ = ArkInventoryUI.CalcSize({w = 20, h = 0})
        local cTotal = (count * cSize) + ((count - 1) * cSpacing)
        local cStartX = (parentW - cTotal) / 2
        local cY = 10

        for i, natureName in ipairs(currentNatures) do
            local symbol = natureSymbols[natureName]
            local baseColor = natureColors[natureName] or Color(200, 200, 200)

            local lbl = vgui.Create("DLabel", chosenPanel)
            lbl:SetFont("ArkNature_TextFont")
            lbl:SetText(symbol or "?")
            lbl:SetTextColor(baseColor)
            lbl:SizeToContents()
            lbl:SetPos(cStartX + (i - 1) * (cSize + cSpacing), cY)
        end
    end

    local btnW, btnH = ArkInventoryUI.CalcSize({w = 170, h = 170})
    local btnSpacing, _ = ArkInventoryUI.CalcSize({w = 40, h = 0})
    local totalWidth = (#orderedNatures * btnW) + ((#orderedNatures - 1) * btnSpacing)
    local startX = (parentW - totalWidth) / 2
    local startY = parentH / 2 - btnH / 2

    local buttons = {}
    local taken = {}
    for _, n in ipairs(currentNatures) do taken[n] = true end

    local selectedChoice = nil

    for i, natureName in ipairs(orderedNatures) do
        local symbol = natureSymbols[natureName]
        local baseColor = natureColors[natureName]

        if symbol and baseColor and JUTSU_SKILL_TREES[natureName] then
            local isTaken = taken[natureName] == true

            if isChoiceMode and not isTaken then
                local btn = vgui.Create("DButton", parent)
                btn:SetPos(startX + (i - 1) * (btnW + btnSpacing), startY)
                btn:SetSize(btnW, btnH)
                btn:SetText("")

                btn.origW, btn.origH = btnW, btnH
                btn.origX, btn.origY = btn:GetPos()
                btn.natureName = natureName
                btn.isTaken = false
                btn.Highlight = false

                btn.Paint = function(self, w, h)
                    local alpha = 180
                    local col = Color(baseColor.r, baseColor.g, baseColor.b, alpha)
                    local font = "ArkNature_SelectionFont_Normal"

                    if self.Highlight or selectedChoice == natureName then
                        alpha = 255
                        font = "ArkNature_SelectionFont_Hover"
                        draw.RoundedBox(8, 0, 0, w, h, Color(col.r, col.g, col.b, 50))
                    end

                    if self:IsHovered() and selectedChoice ~= natureName then
                        draw.RoundedBox(8, 0, 0, w, h, Color(col.r, col.g, col.b, 25))
                    end

                    draw.SimpleText(symbol, font, w/2, h/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                    draw.SimpleText(string.upper(natureName), "ArkNature_TextFont", w/2, h - 20, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end

                btn.DoClick = function()
                    selectedChoice = natureName
                    surface.PlaySound("ark_sound/ark_click.wav")

                    for _, b in ipairs(buttons) do
                        if IsValid(b) then
                            b.Highlight = (b.natureName == natureName)
                        end
                    end
                end

                table.insert(buttons, btn)
            else

                local btn = vgui.Create("DPanel", parent)
                btn:SetPos(startX + (i - 1) * (btnW + btnSpacing), startY)
                btn:SetSize(btnW, btnH)

                btn.origW, btn.origH = btnW, btnH
                btn.origX, btn.origY = btn:GetPos()
                btn.natureName = natureName
                btn.isTaken = isTaken
                btn.Highlight = false

                btn.Paint = function(self, w, h)
                    local alpha = 180
                    local col = Color(baseColor.r, baseColor.g, baseColor.b, alpha)
                    local font = "ArkNature_SelectionFont_Normal"

                    if self.Highlight then
                        alpha = 255
                        font = "ArkNature_SelectionFont_Hover"
                        draw.RoundedBox(8, 0, 0, w, h, Color(col.r, col.g, col.b, 50))
                    elseif self.isTaken then
                        col = Color(100, 100, 100, 100)
                    end

                    draw.SimpleText(symbol, font, w/2, h/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end

                table.insert(buttons, btn)
            end
        end
    end

    if isChoiceMode then

        local btnConfirm = vgui.Create("DButton", parent)
        local baW, baH = ArkInventoryUI.CalcSize({w = 300, h = 50})
        btnConfirm:SetSize(baW, baH)
        btnConfirm:SetText("Confirmer votre choix")
        btnConfirm:SetFont("ArkNature_TitleFont")
        btnConfirm:SetTextColor(color_white)
        local bx, by = ArkInventoryUI.CalcPos({x = (1920 - 300) / 2, y = 750})
        btnConfirm:SetPos(bx, by)

        btnConfirm.Paint = function(s, w, h)
            local col
            if not selectedChoice then
                col = Color(60, 60, 60)
            elseif s:IsHovered() then
                col = Color(60, 160, 60)
            else
                col = Color(40, 120, 40)
            end
            draw.RoundedBox(8, 0, 0, w, h, col)
        end

        btnConfirm.DoClick = function()
            if not selectedChoice then
                surface.PlaySound("ark_sound/ark_error.wav")
                return
            end

            net.Start("Ark_RequestChosenNature")
                net.WriteUInt(nextIndex, 8)
                net.WriteString(selectedChoice)
            net.SendToServer()

            btnConfirm:SetText("Attribution en cours...")
            btnConfirm:SetEnabled(false)
        end
    else

        local currentIdx = 0
        local isSpinning = false
        local spinTimer = "ArkNatureGridSpin_" .. CurTime()
        local targetNature = nil

        local function UpdateHighlights(idx)
            if not IsValid(parent) then return end
            for _, btn in ipairs(buttons) do
                if IsValid(btn) then
                    btn.Highlight = false
                    btn:SetSize(btn.origW, btn.origH)
                    btn:SetPos(btn.origX, btn.origY)
                end
            end

            local activeBtn = buttons[idx]
            if IsValid(activeBtn) then
                activeBtn.Highlight = true
                local scale = 1.2
                local newW, newH = activeBtn.origW * scale, activeBtn.origH * scale
                local diffW, diffH = (newW - activeBtn.origW)/2, (newH - activeBtn.origH)/2
                activeBtn:SetSize(newW, newH)
                activeBtn:SetPos(activeBtn.origX - diffW, activeBtn.origY - diffH)
                activeBtn:MoveToFront()
            end
        end

        function parent:StartSpin()
            isSpinning = true
            local delay = 0.1

            timer.Create(spinTimer, delay, 0, function()
                if not IsValid(parent) then
                    timer.Remove(spinTimer)
                    return
                end

                currentIdx = currentIdx + 1
                if currentIdx > #buttons then currentIdx = 1 end

                UpdateHighlights(currentIdx)
                surface.PlaySound("ark_sound/ark_hover.wav")
            end)
        end

        function parent:StartStopSequence(winnerNature)
            targetNature = winnerNature
            timer.Remove(spinTimer)

            local cycles = 0
            local currentDelay = 0.1

            local function DoSlowTick()
                if not IsValid(parent) then return end

                currentIdx = currentIdx + 1
                if currentIdx > #buttons then currentIdx = 1 end

                local btn = buttons[currentIdx]

                if cycles > 8 and IsValid(btn) and btn.natureName == targetNature then
                    UpdateHighlights(currentIdx)
                    surface.PlaySound("ark_ui/ark_nature/ark_" .. string.lower(targetNature) .. "_unlock.wav")

                    local flash = vgui.Create("DPanel", parent)
                    flash:SetSize(parent:GetSize())
                    flash.Paint = function(s, w, h) surface.SetDrawColor(255, 255, 255, s:GetAlpha()) surface.DrawRect(0, 0, w, h) end
                    flash:SetAlpha(0)
                    flash:AlphaTo(150, 0.1, 0, function()
                        flash:AlphaTo(0, 0.5, 0, function() flash:Remove() end)
                    end)

                    timer.Simple(2, function()
                         if IsValid(ArkInventory.frame) then
                            local p = ArkInventory.frame.Content
                            p:Clear()
                            ArkInventory.DrawNatureChakra(p, ArkInventory.GetClientInventory())
                         end
                    end)
                    return
                end

                UpdateHighlights(currentIdx)
                surface.PlaySound("ark_sound/ark_hover.wav")

                cycles = cycles + 1
                currentDelay = currentDelay * 1.12
                timer.Simple(currentDelay, DoSlowTick)
            end
            DoSlowTick()
        end

        local btnAction = vgui.Create("DButton", parent)
        local baW, baH = ArkInventoryUI.CalcSize({w = 250, h = 50})
        btnAction:SetSize(baW, baH)
        btnAction:SetText("Faire le test de la feuille")
        btnAction:SetFont("ArkNature_TitleFont")
        btnAction:SetTextColor(color_white)
        local bx, by = ArkInventoryUI.CalcPos({x = (1920 - 250) / 2, y = 750})
        btnAction:SetPos(bx, by)

        btnAction.Paint = function(s, w, h)
            local col = s:IsHovered() and Color(60, 160, 60) or Color(40, 120, 40)
            if isSpinning then col = Color(60, 60, 60) end
            draw.RoundedBox(8, 0, 0, w, h, col)
        end

        btnAction.DoClick = function()
            if isSpinning then return end

            parent:StartSpin()

            net.Start("Ark_RequestRandomNature")
                net.WriteUInt(nextIndex, 8)
            net.SendToServer()

            btnAction:SetText("Concentration...")
            btnAction:SetEnabled(false)

            -- Filet : reponse perdue (anti-spam, paquet) = la roulette
            -- s'arrete quand meme au lieu de tourner pour toujours.
            timer.Create("Ark_NatureSpinTimeout", 8, 1, function()
                if ArkInventory and IsValid(ArkInventory.frame) then
                    ArkInventory.RefreshUI()
                end
            end)
        end
    end
end

function ArkInventory.DrawNatureChakra(parent, inv)
    CreateNatureScaledFonts()

    local bgMatDefault = Material("ark_inventairev2/ark_background.png", "smooth noclamp")
    local bgMatTree    = Material(ArkNatureUI.PATHS.BACKGROUND, "smooth noclamp")

    parent.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(bgMatDefault)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local grade = LocalPlayer():GetNWString("CharacterGrade", "genin") or "genin"
    local maxNatures = 1

    if ARK_GetMaxNaturesForGrade then
        maxNatures = ARK_GetMaxNaturesForGrade(grade) or 1
    end
    if maxNatures < 1 then maxNatures = 1 end

    local natures = LocalPlayer().Ark_Natures
    if not istable(natures) then
        natures = {}
        local oldNature = LocalPlayer():GetNWString("CharacterChakraNature", "")
        if oldNature ~= "" then
            table.insert(natures, oldNature)
        end
        LocalPlayer().Ark_Natures = natures
    end

    natures = CleanNatureList(natures)
    LocalPlayer().Ark_Natures = natures

    if (#natures > 0) and (LocalPlayer().Ark_Jutsus == nil) then
        net.Start("Ark_RequestFullChakraSync")
        net.SendToServer()

        parent:Clear()
        local lbl = vgui.Create("DLabel", parent)
        lbl:SetText("Synchronisation...")
        lbl:SetFont("ArkNature_TitleFont")
        lbl:SetColor(Color(200, 200, 200))
        lbl:SizeToContents()
        lbl:Center()
        return
    end

    -- AVOIR UNE NATURE SUFFIT POUR VOIR SON ARBRE.
    --
    -- La condition exigeait d'avoir atteint le PLAFOND de son grade. Un jonin a
    -- une seule nature (plafond 2) tombait donc en boucle sur l'ecran « choisis
    -- ta seconde nature » et ne pouvait plus depenser un point dans son arbre —
    -- monter en grade lui FERMAIT l'acces a ce qu'il avait deja.
    --
    -- L'acquisition d'une nature supplementaire se fait sur le nouvel ecran (F5),
    -- qui laisse les cartes cliquables tant que le plafond n'est pas atteint.
    if #natures > 0 then

        parent.Paint = function(s, w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(bgMatTree)
            surface.DrawTexturedRect(0, 0, w, h)
        end
        DrawChosenNatureView(parent, natures)
        return
    end

    DrawNatureSelection(parent, natures, maxNatures)
end

hook.Add("OnJutsusUpdated", "ArkNatureMenu_ForceRefresh", function()
    if not (IsValid(ArkInventory.frame)
        and ArkInventory.CurrentView == "nature_chakra"
        and IsValid(ArkInventory.frame.Content)) then
        return
    end

    ArkInventory._state = ArkInventory._state or {}
    local ply = LocalPlayer()
    local natureList = ply.Ark_Natures or {}

    if #natureList == 0 then
        ArkInventory._state.selectedNature = nil
        local parent = ArkInventory.frame.Content
        parent:Clear()
        ArkInventory.DrawNatureChakra(parent, ArkInventory.GetClientInventory())
        return
    end

    local updated = false
    local skillPoints = ply:GetNWInt("CharacterSkillPoints", 0)
    local parent = ArkInventory.frame.Content

    for _, child in ipairs(parent:GetChildren()) do
        if child:GetZPos() == 999999 then
            for _, sub in ipairs(child:GetChildren()) do
                if sub.ClassName == "DLabel" and string.StartWith(sub:GetText() or "", "Points de compétence") then
                    sub:SetText("Points de compétence : " .. skillPoints)
                    sub:SizeToContents()
                    updated = true
                end
            end
        end
    end

    -- Le cout se lit dans les deux devises, comme a la creation du bouton et
    -- sur l'ecran de paiement (ARK_GEMS.Demander).
    local libelleCout = "Coût : " .. (ARK_GEMS and ARK_GEMS.Libelle(ARK_GEMS.PRIX_RESET or 200) or "200 gemmes")
    if IsValid(ArkInventory._rerollCountLabel) then
        ArkInventory._rerollCountLabel:SetText(libelleCout)
        ArkInventory._rerollCountLabel:SizeToContents()
    end
    if IsValid(ArkInventory._resetCountLabel) then
        ArkInventory._resetCountLabel:SetText(libelleCout)
        ArkInventory._resetCountLabel:SizeToContents()
    end

    local learned = ply.Ark_Jutsus or {}
    local playerGrade = ply:GetNWString("CharacterGrade", "")

    local function getGradeIndex(gName)
        if not ARK_GRADES_ORDERED then return nil end
        for idx, g in ipairs(ARK_GRADES_ORDERED) do
            if g == gName then return idx end
        end
        return nil
    end

    if ArkInventory._jutsuIcons then
        local pgIdx = getGradeIndex(playerGrade)
        for key, ref in pairs(ArkInventory._jutsuIcons) do
            if IsValid(ref.btn) then
                local data = ref.data
                local lvl = learned[key] or 0
                local isUnlocked = (lvl > 0)

                local reqGIdx = getGradeIndex(data.prereq_grade)
                local hasRequiredGrade = (not reqGIdx) or (pgIdx and pgIdx >= reqGIdx)

                local pJut = data.prereq_jutsu
                local prereqLearned = (not pJut) or ((learned[pJut] or 0) > 0)

                local spCost = data.skill_point_cost or 1
                local canUnlock = prereqLearned and (not isUnlocked) and (skillPoints >= spCost) and hasRequiredGrade

                if isUnlocked or canUnlock then
                    ref.btn:SetColor(Color(255, 255, 255, 255))
                else
                    ref.btn:SetColor(Color(50, 50, 50, 255))
                end
            end
        end
    end

    local cachedCount = ArkInventory._state.cachedNatureCount or 0
    if not updated or #natureList > cachedCount then
         ArkInventory._state.cachedNatureCount = #natureList
         parent:Clear()
         ArkInventory.DrawNatureChakra(parent, ArkInventory.GetClientInventory())
    end
end)

