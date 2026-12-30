-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/ui/cl_jutsu_clan.lua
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

if not ArkInventory then ArkInventory = {} end

-- ATTENTION : ces polices ArkJutsu_* sont declarees a l'IDENTIQUE dans quatre
-- addons (ark_classes, ark_jutsu_clans, ark_jutsu_taijutsu, ark_naturechakra).
-- Le dernier charge gagne : si une definition diverge, elle s'impose partout
-- sans prevenir. Toute retouche se fait donc dans les QUATRE fichiers.
local function ArkJutsuClan_Fonts()
    local s = ScrH() / 1080
    local function T(v) return math.max(10, math.floor(v * s)) end
    surface.CreateFont("ArkJutsu_Title", { font = "Chinese Rocks Rg", size = T(28), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Stat",  { font = "Poppins", size = T(19), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Desc",  { font = "Poppins", size = T(17), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Small", { font = "Poppins", size = T(15), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Level", { font = "Chakra Petch", size = T(30), weight = 700, antialias = true, extended = true })
end

ArkJutsuClan_Fonts()
hook.Add("OnScreenSizeChanged", "ArkJutsuClan_Fonts", ArkJutsuClan_Fonts)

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

local function Ark_ClanPrereqLearned(prereqKey, clanLearned)
    if not prereqKey then return true end
    clanLearned = clanLearned or {}
    if (clanLearned[prereqKey] or 0) > 0 then return true end
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    local sub = ply.Ark_SubJutsus or {}
    return (sub[prereqKey] or 0) > 0
end

net.Receive("Ark_SendClanJutsuTree", function()
    local ok = net.ReadBool()
    if not ok then
        LocalPlayer().Ark_ClanJutsus = {}
        return
    end

    -- L'arbre n'est plus sur le fil : l'UI lit ARK_CLANS[clan].jutsu_tree
    -- directement (config partagee livree par AddCSLuaFile).
    LocalPlayer().Ark_ClanJutsus = net.ReadTable() or {}
    LocalPlayer():SetNWInt("CharacterSkillPoints", net.ReadInt(16) or 0)
    -- 15/12/2026 : copie locale du clan, envoyee avec le message (sv_jutsu_clan.lua). Le NW Ark_Clan du
    -- serveur n'arrivait pas chez une partie des joueurs (menu Personnage : « aucun clan »).
    LocalPlayer():SetNWString("Ark_Clan", net.ReadString() or "")

    hook.Run("OnClanJutsuUpdated")
end)

net.Receive("Ark_ClanUpdateSingle", function()
    local key = net.ReadString()
    local lvl = net.ReadUInt(8)
    local sp  = net.ReadUInt(16)

    LocalPlayer().Ark_ClanJutsus = LocalPlayer().Ark_ClanJutsus or {}
    LocalPlayer().Ark_ClanJutsus[key] = lvl
    LocalPlayer():SetNWInt("CharacterSkillPoints", sp)

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    ARK_COMBAT.LearnedJutsus[key] = lvl

    ArkInventory._clanJutsuState.upgrading = false

    hook.Run("OnClanJutsuUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

local function GetPlayerClanName()
    return LocalPlayer():GetNWString("CharacterClan", "") or ""
end

local function GetPlayerGrade()
    return LocalPlayer():GetNWString("CharacterGrade", "genin")
end

local function GetClanConfig()
    local clanName = GetPlayerClanName()
    if clanName == "" then return nil, "" end
    if not ARK_CLANS then return nil, clanName end
    return ARK_CLANS[clanName], clanName
end

local function GetGradeIndex(grade)
    if not ARK_GRADES_ORDERED then return nil end
    for i, g in ipairs(ARK_GRADES_ORDERED) do
        if g == grade then return i end
    end
    return nil
end

ArkInventory._clanJutsuState = {}

ArkInventory._clanJutsuIcons = {}

function ArkInventory.DrawClanJutsu(parent)
    local parentW, parentH = parent:GetSize()

    local clanCfg, clanName = GetClanConfig()
    if not clanCfg or clanName == "" then
        parent:Clear()
        local lbl = vgui.Create("DLabel", parent)
        lbl:SetFont("ArkNature_TitleFont")
        lbl:SetText("Vous ne faites partie d'aucun clan.")
        lbl:SizeToContents()
        lbl:SetColor(Color(255, 100, 100))
        lbl:SetPos((parentW - lbl:GetWide()) / 2, parentH / 2 - 20)
        return
    end

    local tree = clanCfg.jutsu_tree or {}
    if table.IsEmpty(tree) then
        parent:Clear()
        local lbl = vgui.Create("DLabel", parent)
        lbl:SetFont("ArkNature_TitleFont")
        lbl:SetText("Ce clan n'a aucun jutsu configuré.")
        lbl:SizeToContents()
        lbl:SetColor(Color(255, 200, 80))
        lbl:SetPos((parentW - lbl:GetWide()) / 2, parentH / 2 - 20)
        return
    end

    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local learnedJutsus = LocalPlayer().Ark_ClanJutsus or {}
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
    ArkInventory._clanOverlay = overlay

    local pointsLabel = vgui.Create("DLabel", overlay)
    local px, py = ArkInventoryUI.CalcPos({x = 1034, y = 230})
    pointsLabel:SetPos(px, py)
    pointsLabel:SetFont("ArkJutsu_Title")
    pointsLabel:SetText("Points de compétence : " .. skillPoints)
    pointsLabel:SetColor(Color(255, 200, 0))
    pointsLabel:SizeToContents()
    ArkInventory._clanPointsLabel = pointsLabel

    local selectMat = Material("ark_naturev2/ark_bouton_select.png", "smooth noclamp")
    local selW, selH = ArkInventoryUI.CalcSize({ w = 211, h = 46 })
    local RY = function(y) return y * (ArkInventoryUI.Scale or 1) end
    local startY = RY(260)

    local clanBtn = vgui.Create("DButton", parent)
    clanBtn:SetZPos(1000002)
    clanBtn:SetSize(selW, selH)
    clanBtn:SetPos(0, startY)
    clanBtn:SetText("")

    clanBtn.Paint = function(s, w, h)
        local hovered = s:IsHovered()
        local alpha = hovered and 255 or 200
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(selectMat)
        surface.DrawTexturedRect(0, 0, w, h)
        local name = string.upper(clanName)
        draw.SimpleText(name, "ArkJutsu_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local iconSizeW, iconSizeH = ArkInventoryUI.CalcSize({ w = 140, h = 140 })
    local iconSize = iconSizeW

    local rankOffsets = {
        E = { x = 302, y = 320 },
        D = { x = 347, y = 742 },
        C = { x = 629, y = 609 },
        B = { x = 947, y = 700 },
        S = { x = 982, y = 388 },
    }

    local sortedJutsus = {}
    for key, data in pairs(tree) do
        if data and data.hidden then continue end
        table.insert(sortedJutsus, { key = key, data = data })
    end

    -- UN RANG SANS ANCRE (le rang A : le fond ne dessine que cinq emplacements, E D C
    -- B S) tombait en (0,0), dans le coin de la fenetre. Il prend le premier
    -- emplacement que l'arbre de ce clan laisse libre (13/11/2026 : Invocation :
    -- Megalodons, rang A, dans l'arbre Hoshigaki, qui n'a pas de rang D). Un arbre
    -- sans emplacement libre garde l'ancien comportement.
    do
        local pris = {}
        for _, info in ipairs(sortedJutsus) do pris[info.data.rank or "E"] = true end
        for _, info in ipairs(sortedJutsus) do
            local r = info.data.rank or "E"
            if not rankOffsets[r] then
                for _, libre in ipairs({ "E", "D", "C", "B", "S" }) do
                    if not pris[libre] then
                        rankOffsets[r] = rankOffsets[libre]
                        pris[libre] = true
                        break
                    end
                end
            end
        end
    end

    local rankOrder = { E = 1, D = 2, C = 3, B = 4, A = 4.5, S = 5 }
    table.sort(sortedJutsus, function(a, b)
        local rankA = rankOrder[a.data.rank] or 99
        local rankB = rankOrder[b.data.rank] or 99
        return rankA < rankB
    end)

    ArkInventory._clanJutsuIcons = {}
    ArkInventory._clanJutsuState = ArkInventory._clanJutsuState or {}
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

        local playerGradeIndex = GetGradeIndex(playerGrade)
        local requiredGradeIndex = GetGradeIndex(data.prereq_grade)
        local hasRequiredGrade = not requiredGradeIndex or (playerGradeIndex and playerGradeIndex >= requiredGradeIndex)

        local learnedLevel = learnedJutsus[key] or 0
        local isUnlocked = learnedLevel > 0
        local prereqKey = data.prereq_jutsu
        local prereqLearned = Ark_ClanPrereqLearned(prereqKey, learnedJutsus)
        local canUnlock = prereqLearned and not isUnlocked and skillPoints >= (data.skill_point_cost or 1) and hasRequiredGrade

        local icon = vgui.Create("DImageButton", treePanel)
        icon:SetPos(x, y)
        icon:SetSize(iconSize, iconSize)
        icon:SetImage(ARK_JutsuIconPath(data.icon))

        ArkInventory._clanJutsuIcons[key] = {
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
            if ArkInventory._clanJutsuState.lastJutsuClick and CurTime() - ArkInventory._clanJutsuState.lastJutsuClick < 0.25 then return end
            ArkInventory._clanJutsuState.lastJutsuClick = CurTime()

            surface.PlaySound("ark_sound/ark_click.wav")

            local ply = LocalPlayer()
            local liveSkillPoints = ply:GetNWInt("CharacterSkillPoints", 0)
            local liveLearned = ply.Ark_ClanJutsus or {}
            local liveLevel = liveLearned[key] or 0
            local liveUnlocked = liveLevel > 0

            local livePrereqLearned = true
            if data.prereq_jutsu then
                livePrereqLearned = Ark_ClanPrereqLearned(data.prereq_jutsu, liveLearned)
            end

            local playerGradeLive = ply:GetNWString("CharacterGrade", "")
            local playerGradeIndex = GetGradeIndex(playerGradeLive)
            local requiredGradeIndex = GetGradeIndex(data.prereq_grade)
            local liveHasRequiredGrade = not requiredGradeIndex or (playerGradeIndex and playerGradeIndex >= requiredGradeIndex)

            local liveCanUnlock = livePrereqLearned and not liveUnlocked and liveSkillPoints >= (data.skill_point_cost or 1) and liveHasRequiredGrade

            ArkInventory.BuildClanJutsuInfoPanel(
                parent,
                key,
                data,
                liveLevel,
                liveSkillPoints,
                liveUnlocked,
                liveCanUnlock,
                liveHasRequiredGrade,
                livePrereqLearned
            )
            ArkInventory._clanJutsuState.selectedClanJutsu = key
        end

        if ArkInventory._clanJutsuState.selectedClanJutsu == key then
            icon.DoClick()
        end
    end

    if not ArkInventory._clanJutsuState.selectedClanJutsu and #sortedJutsus > 0 then
        local first = sortedJutsus[1]
        if first and ArkInventory._clanJutsuIcons[first.key] then
            ArkInventory._clanJutsuIcons[first.key].btn.DoClick()
        end
    end
end

local function ClanJutsu_CleanupInfoPanel()
    if ArkInventory and ArkInventory._clanJutsuState and IsValid(ArkInventory._clanJutsuState.infoPanel) then
        ArkInventory._clanJutsuState.infoPanel:Remove()
        ArkInventory._clanJutsuState.infoPanel = nil
    end
end

-- Cleanup uniquement a la transition ouvert -> ferme (plus de polling par frame menu ferme)
local clanMenuWasOpen = false
hook.Add("Think", "Ark_ClanJutsu_CloseInfoOnInventoryClose", function()
    local open = (ArkInventory and IsValid(ArkInventory.frame)) or false
    if clanMenuWasOpen and not open then
        ClanJutsu_CleanupInfoPanel()
    end
    clanMenuWasOpen = open
end)

-- Passe unique au chargement : purge d'eventuels orphelins pre-refresh (lua_refresh DEV)
ClanJutsu_CleanupInfoPanel()

function ArkInventory.BuildClanJutsuInfoPanel(parent, key, data, learnedLevel, skillPoints, isUnlocked, canUnlock, hasRequiredGrade, prereqLearned)
    if not IsValid(ArkInventory.frame) then return end -- jamais de panels orphelins frame fermee

    local S = ArkInventoryUI.Scale or 1
    local function RX(x) return x * S end
    local function RY(y) return y * S end

    if IsValid(ArkInventory._clanJutsuState.jutsuLogo) then ArkInventory._clanJutsuState.jutsuLogo:Remove() end
    if IsValid(ArkInventory._clanJutsuState.jutsuStats) then ArkInventory._clanJutsuState.jutsuStats:Remove() end
    if IsValid(ArkInventory._clanJutsuState.videoSlot) then ArkInventory._clanJutsuState.videoSlot:Remove() end
    if IsValid(ArkInventory._clanJutsuState.upgradeBtn) then ArkInventory._clanJutsuState.upgradeBtn:Remove() end
    if IsValid(ArkInventory._clanJutsuState.levelColumn) then ArkInventory._clanJutsuState.levelColumn:Remove() end

    local logo = vgui.Create("DImage", parent)
    ArkInventory._clanJutsuState.jutsuLogo = logo
    local lgSize = RX(160)
    local lgX, lgY = ArkInventoryUI.CalcPos({ x = 1550, y = 290 })
    logo:SetSize(lgSize, lgSize)
    logo:SetPos(lgX, lgY)
    logo:SetImage(ARK_JutsuIconPath(data.icon))
    logo:SetZPos(1001)

    local videoSlot = vgui.Create("DImage", parent)
    ArkInventory._clanJutsuState.videoSlot = videoSlot
    local vsW, vsH = ArkInventoryUI.CalcSize({ w = 535, h = 268 })
    local vsX, vsY = ArkInventoryUI.CalcPos({ x = 1362, y = 492 })
    videoSlot:SetSize(vsW, vsH)
    videoSlot:SetPos(vsX, vsY)
    videoSlot:SetImage("ark_naturev2/ark_videoslot.png")
    videoSlot:SetZPos(1001)

    local upgradeBtn = vgui.Create("DButton", parent)
    ArkInventory._clanJutsuState.upgradeBtn = upgradeBtn
    local ubW, ubH = ArkInventoryUI.CalcSize({ w = 293, h = 68 })
    local ubX, ubY = ArkInventoryUI.CalcPos({ x = 1492, y = 951 })
    upgradeBtn:SetSize(ubW, ubH)
    upgradeBtn:SetPos(ubX, ubY)
    upgradeBtn:SetZPos(1005)

    local maxLvl = data.max_level or 1
    if not isUnlocked then
        upgradeBtn:SetText("Débloquer (" .. (data.skill_point_cost or 1) .. " PC)")
        upgradeBtn:SetEnabled(canUnlock)
    elseif learnedLevel < maxLvl then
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
        local alpha = (ArkInventory._clanJutsuState.upgrading or not s:IsEnabled()) and 100 or (s:IsHovered() and 255 or 200)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(btnMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(s._txt, "ArkJutsu_Stat", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    upgradeBtn.DoClick = function()
        if ArkInventory._clanJutsuState.upgrading then return end
        surface.PlaySound(not isUnlocked and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")
        ArkInventory._clanJutsuState.upgrading = true
        net.Start("Ark_ClanUpgradeJutsu")
            net.WriteString(key)
        net.SendToServer()

        -- Filet raccourci : le serveur repond desormais sur TOUS ses chemins
        -- de refus, ce delai ne couvre plus que la perte de paquet. A 1 s, le
        -- bouton restait mort une pleine seconde apres chaque refus muet.
        timer.Simple(0.5, function()
            if not ArkInventory or not ArkInventory._clanJutsuState then return end
            if ArkInventory._clanJutsuState.upgrading then
                ArkInventory._clanJutsuState.upgrading = false
            end
        end)
    end

    local levelColumn = vgui.Create("DPanel", parent)
    ArkInventory._clanJutsuState.levelColumn = levelColumn
    local colW, colH = RX(40), RY(188)
    local colX, colY = ArkInventoryUI.CalcPos({ x = 1465, y = 277 })
    levelColumn:SetSize(colW, colH)
    levelColumn:SetPos(colX, colY)
    levelColumn:SetZPos(1001)
    levelColumn.Paint = function(s, w, h)
        draw.RoundedBox(12, 0, 0, w, h, Color(0, 0, 0, 180))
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
                    surface.SetDrawColor(0, 150, 255, 255)
                    surface.DrawRect(w*0.2, h-RY(6), w*0.6, RY(3))
                end
            end
        else
            lbl:SetTextColor(Color(80, 80, 80))
        end
    end

    local statsPanel = vgui.Create("DPanel", parent)
    ArkInventory._clanJutsuState.jutsuStats = statsPanel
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

    local lvlIdx  = (data.levels and data.levels[learnedLevel + 1]) and (learnedLevel + 1) or learnedLevel
    local lvlData = (data.levels and (data.levels[learnedLevel + 1] or data.levels[learnedLevel])) or {}

    -- Overrides du panel equilibrage : le serveur applique la valeur overridee
    -- mais le tree client garde l'original -> l'affichage divergeait du reel
    -- (ex cooldown "35 marque / 90 reel"). On prefere l'override synchronise.
    local function EQv(stat, fallback)
        local V = ARK_EQ and ARK_EQ.Values
        if V then
            local ov = V[tostring(key) .. "_" .. stat .. "_lv" .. tostring(lvlIdx)]
            if ov ~= nil then return ov end
        end
        return fallback
    end

    local function BuildMarkupDescription()
        local cGray = "<colour=200,200,200>"
        local cWhite = "<colour=255,255,255>"
        local str = "<font=ArkJutsu_Desc>" .. cGray .. "Ce jutsu de clan"

        local vChakra = EQv("chakra_cost", lvlData.chakra_cost)
        local vDamage = EQv("damage", lvlData.damage)
        local vRadius = EQv("radius", lvlData.radius)
        local vCd     = EQv("cooldown", lvlData.cooldown)

        if vChakra and vChakra ~= 0 then
            str = str .. " coûte <font=ArkJutsu_Stat><colour=120,180,255>" .. vChakra .. " chakra</colour></font>"
        end
        if vDamage and vDamage ~= 0 then
            str = str .. " et inflige <font=ArkJutsu_Stat><colour=255,90,90>" .. vDamage .. " dégâts</colour></font>"
        end
        if vRadius and vRadius ~= 0 then
            str = str .. " sur une zone de <font=ArkJutsu_Stat><colour=100,255,150>" .. vRadius .. "</colour></font>"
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

hook.Add("OnClanJutsuUpdated", "Ark_RedrawClanJutsuIfOpen", function()
    if not (IsValid(ArkInventory.frame)
        and ArkInventory.CurrentView == "clan_jutsu"
        and IsValid(ArkInventory.frame.Content)) then
        return
    end

    local ply = LocalPlayer()
    local skillPoints = ply:GetNWInt("CharacterSkillPoints", 0)
    local learned = ply.Ark_ClanJutsus or {}
    local clanCfg, clanName = GetClanConfig()

    if not clanCfg then return end
    local tree = clanCfg.jutsu_tree or {}

    if IsValid(ArkInventory._clanPointsLabel) then
        ArkInventory._clanPointsLabel:SetText("Points de compétence : " .. skillPoints)
        ArkInventory._clanPointsLabel:SizeToContents()
    end

    if ArkInventory._clanJutsuIcons then
        for key, ref in pairs(ArkInventory._clanJutsuIcons) do
            if IsValid(ref.btn) then
                local data = ref.data
                local lvl = learned[key] or 0
                local unlocked = lvl > 0
                local prereqKey = data.prereq_jutsu
                local prereqLearned = Ark_ClanPrereqLearned(prereqKey, learned)
                local playerGrade = ply:GetNWString("CharacterGrade", "")

                local function GetIdx(g)
                    if not ARK_GRADES_ORDERED then return nil end
                    for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
                    return nil
                end

                local pgIdx = GetIdx(playerGrade)
                local reqIdx = GetIdx(data.prereq_grade)
                local gradeOK = not reqIdx or (pgIdx and pgIdx >= reqIdx)
                local canUnlock = prereqLearned and not unlocked and skillPoints >= (data.skill_point_cost or 1) and gradeOK

                if unlocked or canUnlock then
                    ref.btn:SetColor(color_white)
                else
                    ref.btn:SetColor(Color(50, 50, 50, 255))
                end
            end
        end
    end

    if ArkInventory._clanJutsuState.selectedClanJutsu then
        local key = ArkInventory._clanJutsuState.selectedClanJutsu
        local data = tree[key]
        if data then
            local lvlNow = learned[key] or 0
            local prereqKey = data.prereq_jutsu
            local prereqLearned = Ark_ClanPrereqLearned(prereqKey, learned)
            local playerGrade = ply:GetNWString("CharacterGrade", "")

            local function GetIdx(g)
                if not ARK_GRADES_ORDERED then return nil end
                for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
                return nil
            end

            local pgIdx = GetIdx(playerGrade)
            local reqIdx = GetIdx(data.prereq_grade)
            local gradeOK = not reqIdx or (pgIdx and pgIdx >= reqIdx)
            local canUnlock = prereqLearned and (lvlNow == 0) and skillPoints >= (data.skill_point_cost or 1) and gradeOK

            ArkInventory.BuildClanJutsuInfoPanel(
                ArkInventory.frame.Content,
                key,
                data,
                lvlNow,
                skillPoints,
                lvlNow > 0,
                canUnlock,
                gradeOK,
                prereqLearned
            )
        end
    end
end)

