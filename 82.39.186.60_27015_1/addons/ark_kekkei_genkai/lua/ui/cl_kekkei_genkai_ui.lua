-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/ui/cl_kekkei_genkai_ui.lua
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
local _CP = { Color(0, 0, 0, 180) }

if SERVER then return end

-- Polices de la charte, mises a l'echelle de l'ecran (CLAUDE.md §26)
local function ArkKG_Fonts()
    local sc = ScrH() / 1080
    local function T(v) return math.max(10, math.floor(v * sc)) end
    surface.CreateFont("ArkKG_Title", { font = "Chinese Rocks Rg", size = T(28), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkKG_Stat", { font = "Poppins", size = T(19), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkKG_Desc", { font = "Poppins", size = T(17), weight = 500, antialias = true, extended = true })
end

ArkKG_Fonts()
hook.Add("OnScreenSizeChanged", "ArkKG_Fonts", ArkKG_Fonts)

ArkInventory._kgState = ArkInventory._kgState or {}
ArkInventory._kgIcons = ArkInventory._kgIcons or {}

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

hook.Add("OnKGUpdated", "Ark_RedrawKGIfOpen", function()
    if not (IsValid(ArkInventory.frame)
        and ArkInventory.CurrentView == "kekkei_genkai"
        and IsValid(ArkInventory.frame.Content)) then
        return
    end

    if ArkInventory._kgState.upgrading then return end

    local ply = LocalPlayer()
    local sp  = ply:GetNWInt("CharacterSkillPoints", 0)
    local learned = ply.Ark_KG_Jutsus or {}
    local kgName  = ply.Ark_Kekkeigenkai
    local tree = (ARK_KEKKEI_GENKAI_TREES and kgName and ARK_KEKKEI_GENKAI_TREES[kgName]) or {}

    if IsValid(ArkInventory._kgState.spLabel) then
        ArkInventory._kgState.spLabel:SetText("Points de compétence : " .. sp)
        ArkInventory._kgState.spLabel:SizeToContents()
    end

    if ArkInventory._kgIcons then
        for key, ref in pairs(ArkInventory._kgIcons) do
            if IsValid(ref.btn) then
                local data   = ref.data
                local lvl    = learned[key] or 0
                local unlocked = lvl > 0
                local prereqKey = data.prereq_jutsu
                local prereqLearned = not prereqKey or (learned[prereqKey] or 0) > 0
                local playerGrade = ply:GetNWString("CharacterGrade", "")
                local function GetIdx(g)
                    if not ARK_GRADES_ORDERED then return nil end
                    for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
                    return nil
                end
                local pgIdx  = GetIdx(playerGrade)
                local reqIdx = GetIdx(data.prereq_grade)
                local gradeOK  = not reqIdx or (pgIdx and pgIdx >= reqIdx)
                local canUnlock = prereqLearned and not unlocked and sp >= (data.skill_point_cost or 1) and gradeOK
                ref.btn:SetColor((unlocked or canUnlock) and color_white or Color(50, 50, 50, 255))
            end
        end
    end

    if ArkInventory._kgState.lastOpenKey then
        local key  = ArkInventory._kgState.lastOpenKey
        local data = tree[key]
        if data then
            local lvlNow = learned[key] or 0
            local prereqKey = data.prereq_jutsu
            local prereqLearned = not prereqKey or (learned[prereqKey] or 0) > 0
            local playerGrade = ply:GetNWString("CharacterGrade", "")
            local function GetIdx(g)
                if not ARK_GRADES_ORDERED then return nil end
                for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
                return nil
            end
            local pgIdx  = GetIdx(playerGrade)
            local reqIdx = GetIdx(data.prereq_grade)
            local gradeOK = not reqIdx or (pgIdx and pgIdx >= reqIdx)
            local canUnlock = prereqLearned and (lvlNow == 0) and sp >= (data.skill_point_cost or 1) and gradeOK
            ArkInventory.BuildKGInfoPanel(
                ArkInventory.frame.Content,
                key, data, lvlNow, sp,
                lvlNow > 0, canUnlock, gradeOK, prereqLearned
            )
        end
    end
end)

net.Receive("Ark_KG_UpdateSingleJutsu", function()
    timer.Remove("ArkKG_UpgradeTimeout")
    local key = net.ReadString()
    local lvl = net.ReadUInt(8)
    local sp  = net.ReadUInt(16)

    LocalPlayer().Ark_KG_Jutsus = LocalPlayer().Ark_KG_Jutsus or {}
    LocalPlayer().Ark_KG_Jutsus[key] = lvl
    LocalPlayer():SetNWInt("CharacterSkillPoints", sp)
    LocalPlayer().Ark_SkillPoints = sp

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    ARK_COMBAT.LearnedJutsus[key] = lvl

    local ref = ArkInventory._kgIcons and ArkInventory._kgIcons[key]
    if ref and IsValid(ref.btn) then
        ref.btn:SetColor(color_white)
        ref.btn:SizeTo(ref.btn:GetWide() + 10, ref.btn:GetTall() + 10, 0.1, 0, -1, function()
            if IsValid(ref.btn) then ref.btn:SizeTo(ref.btn:GetWide() - 10, ref.btn:GetTall() - 10, 0.1) end
        end)
    end

    ArkInventory._kgState.upgrading = false
    hook.Run("OnKGUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

function ArkInventory.DrawKekkeigenkai(parent)
    parent:Clear()
    ArkInventory._kgState = ArkInventory._kgState or {}
    ArkInventory._kgState.upgrading = false
    ArkInventory._kgIcons = {}

    local parentW, parentH = parent:GetSize()

    local kgName = LocalPlayer().Ark_Kekkeigenkai

    if not kgName then
        local lbl = vgui.Create("DLabel", parent)
        lbl:SetFont("ArkKG_Title")
        lbl:SetText("Vous ne possédez aucun Kekkei Genkai.")
        lbl:SizeToContents()
        lbl:SetColor(Color(255, 100, 100))
        lbl:SetPos((parentW - lbl:GetWide()) / 2, parentH / 2 - 20)
        return
    end

    if not ARK_KEKKEI_GENKAI_TREES or not ARK_KEKKEI_GENKAI_TREES[kgName] then
        local lbl = vgui.Create("DLabel", parent)
        lbl:SetFont("ArkKG_Title")
        lbl:SetText("Erreur: Configuration du Kekkei Genkai introuvable.")
        lbl:SizeToContents()
        lbl:SetColor(Color(255, 100, 100))
        lbl:SetPos((parentW - lbl:GetWide()) / 2, parentH / 2 - 20)
        return
    end

    local tree        = ARK_KEKKEI_GENKAI_TREES[kgName]
    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local learned     = LocalPlayer().Ark_KG_Jutsus or {}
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
    ArkInventory._kgOverlay = overlay

    local pointsLabel = vgui.Create("DLabel", overlay)
    local px, py = ArkInventoryUI.CalcPos({ x = 1034, y = 230 })
    pointsLabel:SetPos(px, py)
    pointsLabel:SetFont("ArkKG_Title")
    pointsLabel:SetText("Points de compétence : " .. skillPoints)
    pointsLabel:SetColor(Color(255, 200, 0))
    pointsLabel:SizeToContents()
    ArkInventory._kgState.spLabel = pointsLabel

    local selectMat = Material("ark_naturev2/ark_bouton_select.png", "smooth noclamp")
    local selW, selH = ArkInventoryUI.CalcSize({ w = 211, h = 46 })
    local startY = (ArkInventoryUI.Scale or 1) * 260

    local kgBtn = vgui.Create("DButton", parent)
    kgBtn:SetZPos(1000002)
    kgBtn:SetSize(selW, selH)
    kgBtn:SetPos(0, startY)
    kgBtn:SetText("")
    kgBtn.Paint = function(s, w, h)
        local alpha = s:IsHovered() and 255 or 200
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(selectMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(string.upper(kgName), "ArkKG_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local iconSizeW = ArkInventoryUI.CalcSize({ w = 140, h = 140 })
    local iconSize  = iconSizeW

    local rankOffsets = {
        E = { x = 302, y = 320 },
        D = { x = 347, y = 742 },
        C = { x = 629, y = 609 },
        B = { x = 947, y = 700 },
        A = { x = 960, y = 540 },
        S = { x = 982, y = 388 },
    }

    local sorted = {}
    for key, data in pairs(tree) do
        table.insert(sorted, { key = key, data = data })
    end
    local rankOrder = { E = 1, D = 2, C = 3, B = 4, A = 5, S = 6 }
    table.sort(sorted, function(a, b)
        return (rankOrder[a.data.rank] or 99) < (rankOrder[b.data.rank] or 99)
    end)

    local function GetGradeIndex(grade)
        if not ARK_GRADES_ORDERED then return nil end
        for i, g in ipairs(ARK_GRADES_ORDERED) do
            if g == grade then return i end
        end
        return nil
    end

    local rankCounts = {}

    for _, j in ipairs(sorted) do
        local key  = j.key
        local data = j.data
        local rank = data.rank or "E"
        local off  = rankOffsets[rank] or { x = 0, y = 0 }

        rankCounts[rank] = (rankCounts[rank] or 0) + 1
        local offsetIdx  = rankCounts[rank] - 1

        local x, y = ArkInventoryUI.CalcPos({
            x = off.x + (offsetIdx * 170),
            y = off.y
        })

        local pgIdx  = GetGradeIndex(playerGrade)
        local reqIdx = GetGradeIndex(data.prereq_grade)
        local hasGrade = not reqIdx or (pgIdx and pgIdx >= reqIdx)

        local learnedLevel = learned[key] or 0
        local isUnlocked   = learnedLevel > 0
        local prereqKey    = data.prereq_jutsu
        local prereqLearned = not prereqKey or (learned[prereqKey] or 0) > 0
        local canUnlock    = prereqLearned and not isUnlocked and skillPoints >= (data.skill_point_cost or 1) and hasGrade

        local icon = vgui.Create("DImageButton", treePanel)
        icon:SetPos(x, y)
        icon:SetSize(iconSize, iconSize)
        icon:SetImage(ARK_JutsuIconPath(data.icon))

        ArkInventory._kgIcons[key] = { btn = icon, data = data, pos = { x = x, y = y } }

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
            if ArkInventory._kgState.lastJutsuClick and CurTime() - ArkInventory._kgState.lastJutsuClick < 0.25 then return end
            ArkInventory._kgState.lastJutsuClick = CurTime()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkInventory._kgState.lastOpenKey = key
            ArkInventory.BuildKGInfoPanel(
                parent, key, data,
                learnedLevel, skillPoints,
                isUnlocked, canUnlock, hasGrade, prereqLearned
            )
        end

        if ArkInventory._kgState.lastOpenKey == key then
            icon.DoClick()
        end
    end

    if not ArkInventory._kgState.lastOpenKey and #sorted > 0 then
        local first = sorted[1]
        if first and ArkInventory._kgIcons[first.key] then
            ArkInventory._kgIcons[first.key].btn.DoClick()
        end
    end
end

local KG_INFO_KEYS = { "jutsuLogo", "jutsuStats", "videoSlot", "upgradeBtn", "levelColumn" }

local function KG_CleanupInfoPanels()
    if not ArkInventory or not ArkInventory._kgState then return end
    for _, k in ipairs(KG_INFO_KEYS) do
        if IsValid(ArkInventory._kgState[k]) then
            ArkInventory._kgState[k]:Remove()
            ArkInventory._kgState[k] = nil
        end
    end
end

-- Cleanup uniquement a la transition ouvert -> ferme (plus de polling par frame menu ferme)
local kgMenuWasOpen = false
hook.Add("Think", "Ark_KG_CloseInfoOnInventoryClose", function()
    local open = (ArkInventory and IsValid(ArkInventory.frame)) or false
    if kgMenuWasOpen and not open then
        KG_CleanupInfoPanels()
    end
    kgMenuWasOpen = open
end)

-- Passe unique au chargement : purge d'eventuels orphelins pre-refresh (lua_refresh DEV)
KG_CleanupInfoPanels()

function ArkInventory.BuildKGInfoPanel(parent, key, data, learnedLevel, skillPoints, isUnlocked, canUnlock, hasRequiredGrade, prereqLearned)
    if not IsValid(ArkInventory.frame) then return end -- jamais de panels orphelins frame fermee

    local S = ArkInventoryUI.Scale or 1
    local function RX(x) return x * S end
    local function RY(y) return y * S end

    for _, k in ipairs(KG_INFO_KEYS) do
        if IsValid(ArkInventory._kgState[k]) then ArkInventory._kgState[k]:Remove() end
    end

    local logo = vgui.Create("DImage", parent)
    ArkInventory._kgState.jutsuLogo = logo
    local lgSize = RX(160)
    local lgX, lgY = ArkInventoryUI.CalcPos({ x = 1550, y = 290 })
    logo:SetSize(lgSize, lgSize)
    logo:SetPos(lgX, lgY)
    logo:SetImage(ARK_JutsuIconPath(data.icon))
    logo:SetZPos(1001)

    local videoSlot = vgui.Create("DImage", parent)
    ArkInventory._kgState.videoSlot = videoSlot
    local vsW, vsH = ArkInventoryUI.CalcSize({ w = 535, h = 268 })
    local vsX, vsY = ArkInventoryUI.CalcPos({ x = 1362, y = 492 })
    videoSlot:SetSize(vsW, vsH)
    videoSlot:SetPos(vsX, vsY)
    videoSlot:SetImage("ark_naturev2/ark_videoslot.png")
    videoSlot:SetZPos(1001)

    local upgradeBtn = vgui.Create("DButton", parent)
    ArkInventory._kgState.upgradeBtn = upgradeBtn
    local ubW, ubH = ArkInventoryUI.CalcSize({ w = 293, h = 68 })
    local ubX, ubY = ArkInventoryUI.CalcPos({ x = 1492, y = 951 })
    upgradeBtn:SetSize(ubW, ubH)
    upgradeBtn:SetPos(ubX, ubY)
    upgradeBtn:SetZPos(1005)

    local maxLvl = data.max_level or 1

    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "genin")
    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
        return nil
    end
    local gradeIdx = GetIdx(playerGrade)
    local reqIdx   = GetIdx(data.prereq_grade)
    local gradeOK  = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
    local needKey  = data.prereq_jutsu
    local learnedTbl = LocalPlayer().Ark_KG_Jutsus or {}
    local prereqOK = not needKey or (learnedTbl[needKey] or 0) > 0

    local btnText, btnEnabled
    if learnedLevel >= maxLvl then
        btnText    = "Niveau Maximum"
        btnEnabled = false
    elseif not isUnlocked then
        if not gradeOK then
            btnText    = "Grade requis (" .. (data.prereq_grade or "?") .. ")"
            btnEnabled = false
        elseif not prereqOK then
            btnText    = "Technique précédente requise"
            btnEnabled = false
        elseif skillPoints < (data.skill_point_cost or 1) then
            btnText    = "Points insuffisants (" .. (data.skill_point_cost or 1) .. " PC)"
            btnEnabled = false
        else
            btnText    = "Débloquer (" .. (data.skill_point_cost or 1) .. " PC)"
            btnEnabled = true
        end
    else
        btnText    = "Améliorer (" .. (data.skill_point_cost or 1) .. " PC)"
        btnEnabled = skillPoints >= (data.skill_point_cost or 1) and learnedLevel < maxLvl
    end

    upgradeBtn:SetText("")
    upgradeBtn:SetEnabled(btnEnabled)
    upgradeBtn._txt = btnText

    local btnMat = Material("ark_naturev2/ark_bouton_ameliorer.png", "smooth noclamp")
    upgradeBtn.Paint = function(s, w, h)
        s:SetText("")
        local alpha = (ArkInventory._kgState.upgrading or not s:IsEnabled()) and 100 or (s:IsHovered() and 255 or 200)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(btnMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(s._txt, "ArkKG_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    upgradeBtn.DoClick = function()
        if ArkInventory._kgState.upgrading then return end

        local currentSP = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
        local cost = data.skill_point_cost or 0
        if currentSP < cost then return end

        local currentLevel = (LocalPlayer().Ark_KG_Jutsus or {})[key] or 0
        if currentLevel >= (data.max_level or 1) then return end

        surface.PlaySound(currentLevel == 0 and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")

        LocalPlayer().Ark_KG_Jutsus = LocalPlayer().Ark_KG_Jutsus or {}
        LocalPlayer().Ark_KG_Jutsus[key] = currentLevel + 1
        LocalPlayer():SetNWInt("CharacterSkillPoints", currentSP - cost)

        net.Start("Ark_KG_UpgradeJutsu")
        net.WriteString(key)
        net.SendToServer()

        -- Filet : le serveur repond sur TOUS ses chemins, donc pas de reponse
        -- = message perdu (anti-spam, paquet). L'ecriture optimiste ci-dessus
        -- est alors fausse — on redemande la verite au serveur.
        timer.Create("ArkKG_UpgradeTimeout", 3, 1, function()
            net.Start("Ark_KG_RequestSync")
            net.SendToServer()
        end)

        local newLvl = currentLevel + 1
        local newSP = currentSP - cost
        ArkInventory.BuildKGInfoPanel(
            parent, key, data,
            newLvl, newSP,
            true, false, hasRequiredGrade, prereqLearned
        )

        if IsValid(ArkInventory._kgState.spLabel) then
            ArkInventory._kgState.spLabel:SetText("Points de compétence : " .. newSP)
            ArkInventory._kgState.spLabel:SizeToContents()
        end

        local ref = ArkInventory._kgIcons and ArkInventory._kgIcons[key]
        if ref and IsValid(ref.btn) then
            ref.btn:SetColor(color_white)
        end
    end

    local levelColumn = vgui.Create("DPanel", parent)
    ArkInventory._kgState.levelColumn = levelColumn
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
        lbl:SetFont("ArkKG_Title")
        lbl:SetText(i)
        lbl:SetSize(colW, itemH)
        lbl:SetPos(0, (i - 1) * itemH)
        lbl:SetContentAlignment(5)
        if i <= learnedLevel then
            lbl:SetTextColor(Color(255, 255, 255))
            if i == learnedLevel then
                lbl.Paint = function(s, w, h)
                    surface.SetDrawColor(0, 150, 255, 255)
                    surface.DrawRect(w * 0.2, h - RY(6), w * 0.6, RY(3))
                end
            end
        else
            lbl:SetTextColor(Color(80, 80, 80))
        end
    end

    local statsPanel = vgui.Create("DPanel", parent)
    ArkInventory._kgState.jutsuStats = statsPanel
    local stW, _ = ArkInventoryUI.CalcSize({ w = 530, h = 0 })
    local stX, stY = ArkInventoryUI.CalcPos({ x = 1365, y = 765 })
    local _, limitY = ArkInventoryUI.CalcPos({ x = 0, y = 945 })
    statsPanel:SetPos(stX, stY)
    statsPanel:SetWide(stW)
    statsPanel:SetTall(limitY - stY)
    statsPanel:SetZPos(1001)
    statsPanel.Paint = function() end

    local titleLbl = vgui.Create("DLabel", statsPanel)
    titleLbl:SetFont("ArkKG_Title")
    titleLbl:SetTextColor(Color(255, 255, 255))
    titleLbl:SetText(data.name or key)
    titleLbl:Dock(TOP)
    titleLbl:DockMargin(RX(10), RY(5), 0, RY(5))
    titleLbl:SizeToContents()

    local lvlIdx  = (data.levels and data.levels[learnedLevel + 1]) and (learnedLevel + 1) or learnedLevel
    local lvlData = (data.levels and (data.levels[learnedLevel + 1] or data.levels[learnedLevel])) or {}

    local function EQv(stat, fallback)
        return (ARK_EQ and ARK_EQ.DisplayStat) and ARK_EQ.DisplayStat(key, stat, lvlIdx, fallback) or fallback
    end

    local function BuildMarkup()
        local cG  = "<colour=200,200,200>"
        local str = "<font=ArkKG_Desc>" .. cG .. "Ce kekkei genkai"
        local vChakra = EQv("chakra_cost", lvlData.chakra_cost)
        local vDamage = EQv("damage", lvlData.damage)
        local vRadius = EQv("radius", lvlData.radius)
        local vCd     = EQv("cooldown", lvlData.cooldown)
        if vChakra and vChakra ~= 0 then
            str = str .. " coûte <font=ArkKG_Stat><colour=120,180,255>" .. vChakra .. " chakra</colour></font>"
        end
        if vDamage and vDamage ~= 0 then
            str = str .. " et inflige <font=ArkKG_Stat><colour=255,90,90>" .. vDamage .. " dégâts</colour></font>"
        end
        if vRadius and vRadius ~= 0 then
            str = str .. " sur une zone de <font=ArkKG_Stat><colour=100,255,150>" .. vRadius .. "</colour></font>"
        end
        str = str .. "."
        if vCd and vCd ~= 0 then
            str = str .. " Cooldown : <font=ArkKG_Stat><colour=255,220,80>" .. vCd .. "s</colour></font>."
        end
        if lvlData.description and lvlData.description ~= "" then
            str = str .. "\n\n" .. cG .. lvlData.description .. "</colour>"
        end
        str = str .. "</colour></font>"
        return str
    end

    local descMarkup = markup.Parse(BuildMarkup(), statsPanel:GetWide() - RX(20))
    local descContainer = vgui.Create("DPanel", statsPanel)
    descContainer:Dock(FILL)
    descContainer.Paint = function(s, w, h)
        descMarkup:Draw(0, 0, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end

function ArkInventory.BuildKGInfo(info, key, data, lvlNow, skillPoints)
    if not IsValid(info) then return end
    local S = ArkInventoryUI.Scale or 1

    if IsValid(info.Content) then info.Content:Remove() end

    info.Content = vgui.Create("DPanel", info)
    info.Content:SetSize(info:GetWide(), info:GetTall())
    local pnl = info.Content

    info.Paint = function(p, w, h)
        local a = p:GetAlpha()

        draw.RoundedBox(12, 4, 4, w-4, h-4, Color(0, 0, 0, 100 * (a/255)))

        draw.RoundedBox(12, 0, 0, w, h, Color(16, 20, 26, 252 * (a/255)))

        surface.SetDrawColor(25, 32, 42, 255 * (a/255))
        draw.RoundedBoxEx(12, 0, 0, w, 50 * S, Color(25, 32, 42, 255 * (a/255)), true, true, false, false)

        surface.SetDrawColor(40, 50, 65, 255 * (a/255))
        surface.DrawLine(20 * S, 50 * S, w - 20 * S, 50 * S)

        surface.SetDrawColor(255, 255, 255, 15 * (a/255))
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        surface.DrawRect(0, 0, w, 1)
    end

    pnl.Paint = function() end

    local lvlMax = data.max_level or 1
    local nextLvlIdx = math.min(lvlNow + 1, lvlMax)
    local nextLvl = (data.levels and data.levels[nextLvlIdx]) or {}

    if lvlNow >= lvlMax then
        nextLvl = (data.levels and data.levels[lvlMax]) or {}
    end

    -- Affiche la valeur overridee (panel equilibrage) si presente, sinon l'original.
    local function EQv(statKey)
        return (ARK_EQ and ARK_EQ.DisplayStat) and ARK_EQ.DisplayStat(key, statKey, nextLvlIdx, nextLvl[statKey]) or nextLvl[statKey]
    end

    local yPos = 10 * S

    local titleLbl = vgui.Create("DLabel", pnl)
    titleLbl:SetFont("ArkKG_Title")
    titleLbl:SetText(data.name or key)
    titleLbl:SetColor(Color(255, 255, 255))
    titleLbl:SetContentAlignment(5)
    titleLbl:SetSize(info:GetWide() - 20 * S, 40 * S)
    titleLbl:SetPos(10 * S, 5 * S)

    yPos = 60 * S

    local lvlLbl = vgui.Create("DLabel", pnl)
    lvlLbl:SetFont("ArkKG_Stat")
    lvlLbl:SetText("Niveau : " .. lvlNow .. " / " .. lvlMax)
    lvlLbl:SetColor(Color(180, 185, 190))
    lvlLbl:SizeToContents()
    lvlLbl:SetPos(25 * S, yPos)
    yPos = yPos + lvlLbl:GetTall() + 15 * S

    local statsMapping = {
        { key = "chakra_cost", label = "Chakra", color = Color(100, 200, 255) },
        { key = "damage", label = "Dégâts", color = Color(255, 100, 100) },
        { key = "cooldown", label = "Recharge", unit = "s", color = Color(255, 220, 100) },
        { key = "range", label = "Portée", unit = "u", color = Color(220, 220, 220) },
        { key = "duration", label = "Durée", unit = "s", color = Color(255, 220, 100) },
        { key = "radius", label = "Rayon", unit = "u", color = Color(220, 220, 220) },

        { key = "damage_tick", label = "Dégâts/s", color = Color(255, 120, 100) },
        { key = "drain_tick", label = "Drain/s", color = Color(150, 100, 255) },
        { key = "lifesteal_tick", label = "Vol Vie/s", color = Color(100, 255, 100) },
        { key = "hand_damage", label = "Dégâts Main", color = Color(255, 120, 100) },
        { key = "resistance", label = "Résistance", unit = "%", mult = 100, color = Color(100, 255, 150) },
        { key = "slow_percent", label = "Slow", unit = "%", mult = 100, color = Color(200, 100, 255) },
        { key = "stun_duration", label = "Stun", unit = "s", color = Color(200, 100, 255) },
        { key = "guardian_hp", label = "PV Gardien", color = Color(100, 255, 100) },
    }

    local col1X = 25 * S
    local col2X = (info:GetWide() / 2) + 15 * S
    local activeStats = {}

    for _, stat in ipairs(statsMapping) do
        if EQv(stat.key) then table.insert(activeStats, stat) end
    end

    for i, stat in ipairs(activeStats) do
        local val = EQv(stat.key)
        if stat.mult then val = val * stat.mult end
        local txt = (stat.label) .. " :  " .. val .. (stat.unit or "")

        local l = vgui.Create("DLabel", pnl)
        l:SetFont("ArkKG_Stat")
        l:SetText(txt)
        l:SetColor(stat.color)
        l:SizeToContents()

        local isRight = (i % 2 == 0)
        local posX = isRight and col2X or col1X
        local row = math.ceil(i / 2) - 1
        l:SetPos(posX, yPos + (row * 30 * S))
    end

    local rows = math.ceil(#activeStats / 2)
    yPos = yPos + (rows * 30 * S) + 20 * S

    if nextLvl.description then
        local descPanel = vgui.Create("DPanel", pnl)
        descPanel:SetPos(15 * S, yPos)
        descPanel:SetWide(info:GetWide() - 30 * S)
        descPanel.Paint = function(s, w, h)
            local a = info:GetAlpha()
            draw.RoundedBox(10, 0, 0, w, h, Color(0, 0, 0, 60 * (a/255)))
            surface.SetDrawColor(255, 255, 255, 15 * (a/255))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local rich = vgui.Create("RichText", descPanel)
        rich:SetPos(10 * S, 12 * S)
        rich:SetWide(descPanel:GetWide() - 20 * S)
        rich:SetFontInternal("ArkKG_Desc")
        rich:InsertColorChange(240, 240, 240, 255)

        local descText = nextLvl.description
        if string.find(descText, "%[PvP%]") then
            local parts = string.Split(descText, "[PvP]")
            rich:AppendText(parts[1])
            rich:InsertColorChange(255, 80, 80, 255)
            rich:AppendText("\n[PvP]" .. (parts[2] or ""))
        else
            rich:AppendText(descText)
        end

        local charCount = string.len(descText)
        local estHeight = math.max(70, math.ceil(charCount / 45) * 25) * S

        rich:SetTall(estHeight)
        descPanel:SetTall(estHeight + 24 * S)

        yPos = yPos + descPanel:GetTall() + 20 * S
    end

    local btnHeight = 44 * S
    pnl:SetTall(yPos + btnHeight + 20 * S)
    info:SetTall(pnl:GetTall())

    local btn = vgui.Create("DButton", pnl)
    btn:SetPos(15 * S, info:GetTall() - btnHeight - 15 * S)
    btn:SetSize(info:GetWide() - 30 * S, btnHeight)

    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "genin")
    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end return nil
    end
    local gradeIdx = GetIdx(playerGrade)
    local reqIdx   = GetIdx(data.prereq_grade)
    local gradeOK  = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
    local needKey = data.prereq_jutsu
    local learned = LocalPlayer().Ark_KG_Jutsus or {}
    local prereqOK = not needKey or (learned[needKey] or 0) > 0
    local unlocked = lvlNow > 0

    local btnText = ""
    local btnEnabled = true

    if lvlNow >= lvlMax then
        btnText = "Niveau Maximum"
        btnEnabled = false
    elseif not unlocked then
        if not gradeOK then
            btnText = "Grade requis (" .. (data.prereq_grade or "?") .. ")"
            btnEnabled = false
        elseif not prereqOK then
            btnText = "Technique précédente requise"
            btnEnabled = false
        elseif skillPoints < (data.skill_point_cost or 1) then
            btnText = "Points insuffisants (" .. data.skill_point_cost .. " PC)"
            btnEnabled = false
        else
            btnText = "Débloquer (" .. data.skill_point_cost .. " PC)"
        end
    else
        btnText = "Améliorer (" .. data.skill_point_cost .. " PC)"
        btnEnabled = (skillPoints >= (data.skill_point_cost or 1))
    end

    btn:SetText("")
    btn:SetEnabled(btnEnabled)

    btn.Paint = function(s, w, h)
        local a = info:GetAlpha()
        local baseCol = s:IsEnabled() and Color(35, 45, 60, a) or Color(25, 25, 25, a)
        local hover = s:IsHovered() and s:IsEnabled()

        if hover then baseCol = Color(45, 60, 85, a) end
        if ArkInventory._kgState.upgrading then baseCol = Color(50, 50, 50, a) end

        draw.RoundedBox(8, 0, 0, w, h, baseCol)

        if s:IsEnabled() then
            surface.SetDrawColor(100, 160, 255, (hover and 180 or 40) * (a/255))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local txt = ArkInventory._kgState.upgrading and "Amélioration..." or btnText
        local tc = s:IsEnabled() and Color(255, 255, 255, a) or Color(120, 120, 120, a)
        draw.SimpleText(txt, "ArkKG_Stat", w/2, h/2, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btn.DoClick = function(s)
        if ArkInventory._kgState.upgrading then return end
        local cost = data.skill_point_cost or 0
        if skillPoints < cost then return end

        surface.PlaySound(not unlocked and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")

        ArkInventory._kgState.upgrading = true
        LocalPlayer().Ark_KG_Jutsus[key] = lvlNow + 1
        LocalPlayer():SetNWInt("CharacterSkillPoints", skillPoints - cost)

        ArkInventory.BuildKGInfo(info, key, data, lvlNow + 1, skillPoints - cost)

        if IsValid(ArkInventory._kgState.spLabel) then
            ArkInventory._kgState.spLabel:SetText("Points : " .. (skillPoints - cost))
            ArkInventory._kgState.spLabel:SizeToContents()
        end

        net.Start("Ark_KG_UpgradeJutsu")
        net.WriteString(key)
        net.SendToServer()
    end
end

print("[ARK KG] UI loaded")

