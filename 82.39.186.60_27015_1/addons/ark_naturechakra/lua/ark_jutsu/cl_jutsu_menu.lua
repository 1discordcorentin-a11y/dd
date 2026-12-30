-- oink.industries
-- lua source: addons/ark_naturechakra/lua/ark_jutsu/cl_jutsu_menu.lua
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

local ARK_JUTSU_DEFAULT_ICON = "ark_kenjutsu/soon.png"
-- 09/12/2026 (FPS) : materiau de chaque icone resolu une fois par chemin (Material() etait refait a chaque
-- image et pour chaque icone, menu ouvert). Un materiau en erreur est redemande a chaque image, comme avant.
local ICONES_MAT = {}
local cvMatUI   -- coupe-circuit serveur ark_hud_menus_materiaux (sh_ark_hud_reglages.lua) : 0 = Material() a chaque image
local function MatIcone(chemin)
    cvMatUI = cvMatUI or GetConVar("ark_hud_menus_materiaux")
    if cvMatUI and not cvMatUI:GetBool() then return Material(chemin) end
    local m = ICONES_MAT[chemin]
    if m then return m end
    m = Material(chemin)
    if m and not m:IsError() then ICONES_MAT[chemin] = m end
    return m
end

local ArkJutsu_Config = {
    LogoX = 1550,
    LogoY = 290,
    LogoSize = 160,
}

-- ATTENTION : ces polices ArkJutsu_* sont declarees a l'IDENTIQUE dans quatre
-- addons (ark_classes, ark_jutsu_clans, ark_jutsu_taijutsu, ark_naturechakra).
-- Le dernier charge gagne : si une definition diverge, elle s'impose partout
-- sans prevenir. Toute retouche se fait donc dans les QUATRE fichiers.
local function CreateJutsuScaledFonts()
    local s = ScrH() / 1080
    local function T(v) return math.max(10, math.floor(v * s)) end
    surface.CreateFont("ArkJutsu_Title", { font = "Chinese Rocks Rg", size = T(28), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Stat",  { font = "Poppins", size = T(19), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Desc",  { font = "Poppins", size = T(17), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Small", { font = "Poppins", size = T(15), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Level", { font = "Chakra Petch", size = T(30), weight = 700, antialias = true, extended = true })
end
CreateJutsuScaledFonts()

net.Receive("Ark_UpdateSingleJutsu", function()
    local key  = net.ReadString()
    local lvl  = net.ReadUInt(8)
    local sp   = net.ReadUInt(16)

    -- Verrou libere EN PREMIER : tout ce qui suit n'est que du repaint, et une
    -- erreur Lua dans le repaint laissait sinon le bouton grise jusqu'au filet.
    ArkInventory._state = ArkInventory._state or {}
    ArkInventory._state.upgrading = false
    timer.Remove("Ark_UpgradeTimeout")

    -- Un accuse de REFUS porte un niveau 0 : ne pas l'ecrire comme un
    -- apprentissage (une entree a 0 est "truthy" pour les tests if t[key]).
    LocalPlayer().Ark_Jutsus = LocalPlayer().Ark_Jutsus or {}
    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    if key ~= "" then
        LocalPlayer().Ark_Jutsus[key] = (lvl > 0) and lvl or nil
        ARK_COMBAT.LearnedJutsus[key] = (lvl > 0) and lvl or nil
    end
    LocalPlayer():SetNWInt("CharacterSkillPoints", sp)
    -- La file du menu F4 attend cet accuse pour envoyer l'achat suivant de
    -- l'arbre (ark_personnage, cl_perso_reseau). Avant tout repaint.
    hook.Run("Ark_ArbreAccuse", "nature", key)

    local ref = lvl > 0 and ArkInventory._jutsuIcons and ArkInventory._jutsuIcons[key]
    if ref and IsValid(ref.btn) then
        ref.btn:SetColor(color_white)
        ref.btn:SizeTo(ref.btn:GetWide()+10, ref.btn:GetTall()+10, 0.1, 0, -1, function()
            if IsValid(ref.btn) then ref.btn:SizeTo(ref.btn:GetWide()-10, ref.btn:GetTall()-10, 0.1) end
        end)
    end

    -- frame.Content est PARTAGE entre toutes les vues : sans le test de vue,
    -- un accuse nature recu apres un changement d'onglet redessinait la fiche
    -- nature PAR-DESSUS l'arbre affiche.
    if ArkInventory.CurrentView == "nature_chakra"
        and IsValid(ArkInventory._state.infoPanel) and ArkInventory._state.infoPanel.jutsuKey == key then
        local pnl = ArkInventory._state.infoPanel
        local data = ref and ref.data
        if data then
            local learnedLevel = lvl
            local skillPoints = sp
            local isUnlocked = learnedLevel > 0

            local prereqKey = data.prereq_jutsu
            local prereqLearned = not prereqKey or (LocalPlayer().Ark_Jutsus[prereqKey] or 0) > 0

            local function getGradeIndex(grade)
                if not ARK_GRADES_ORDERED then return nil end
                for i, g in ipairs(ARK_GRADES_ORDERED) do
                    if g == grade then return i end
                end
                return nil
            end
            local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "")
            local playerGradeIndex = getGradeIndex(playerGrade)
            local requiredGradeIndex = getGradeIndex(data.prereq_grade)
            local hasRequiredGrade = not requiredGradeIndex or (playerGradeIndex and playerGradeIndex >= requiredGradeIndex)

            local canUnlock = prereqLearned and not isUnlocked and skillPoints >= data.skill_point_cost and hasRequiredGrade
                and not (ARK_NV2 and ARK_NV2.HidenManque and ARK_NV2.HidenManque(LocalPlayer(), key))
            local playerNature = pnl.playerNature or (LocalPlayer().Ark_Natures and LocalPlayer().Ark_Natures[1]) or ""

            ArkInventory.BuildJutsuInfoPanel(
                pnl,
                key,
                data,
                learnedLevel,
                skillPoints,
                isUnlocked,
                canUnlock,
                hasRequiredGrade,
                prereqLearned,
                playerNature
            )
        end
    end

    hook.Run("OnJutsusUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

local function Jutsu_CleanupInfoPanel()
    if ArkInventory and ArkInventory._state and IsValid(ArkInventory._state.infoPanel) then
        ArkInventory._state.infoPanel:Remove()
        ArkInventory._state.infoPanel = nil
    end
end

-- Cleanup uniquement a la transition ouvert -> ferme (plus de polling par frame menu ferme)
local jutsuMenuWasOpen = false
hook.Add("Think", "Ark_Jutsu_CloseInfoOnInventoryClose", function()
    local open = (ArkInventory and IsValid(ArkInventory.frame)) or false
    if jutsuMenuWasOpen and not open then
        Jutsu_CleanupInfoPanel()
    end
    jutsuMenuWasOpen = open
end)

-- Passe unique au chargement : purge d'eventuels orphelins pre-refresh (lua_refresh DEV)
Jutsu_CleanupInfoPanel()

function ArkInventory.BuildJutsuInfoPanel(container, key, data, learnedLevel, skillPoints, isUnlocked, canUnlock, hasRequiredGrade, prereqLearned, playerNature)
    if not IsValid(ArkInventory.frame) then return end -- jamais de panels orphelins frame fermee

    CreateJutsuScaledFonts()
    local S = ArkInventoryUI.Scale or 1
    local function RX(x) return x * S end
    local function RY(y) return y * S end
    local parent = container
    if not IsValid(parent) then
        parent = (IsValid(ArkInventory.frame) and IsValid(ArkInventory.frame.Content)) and ArkInventory.frame.Content or ArkInventory.frame
    end

    -- Le panneau s'enregistre ICI, une fois le parent resolu : la moitie des
    -- appelants passaient container=nil, _state.infoPanel restait donc nil et
    -- le repaint pilote par le serveur ne s'executait jamais.
    ArkInventory._state.infoPanel = parent
    parent.jutsuKey = key

    if IsValid(ArkInventory._state.jutsuLogo) then ArkInventory._state.jutsuLogo:Remove() end
    if IsValid(ArkInventory._state.jutsuStats) then ArkInventory._state.jutsuStats:Remove() end
    if IsValid(ArkInventory._state.videoSlot) then ArkInventory._state.videoSlot:Remove() end
    if IsValid(ArkInventory._state.upgradeBtn) then ArkInventory._state.upgradeBtn:Remove() end
    if IsValid(ArkInventory._state.levelColumn) then ArkInventory._state.levelColumn:Remove() end

    local logo = vgui.Create("DImage", parent)
    ArkInventory._state.jutsuLogo = logo
    local lgSize = RX(ArkJutsu_Config.LogoSize)
    local lgX, lgY = ArkInventoryUI.CalcPos({ x = ArkJutsu_Config.LogoX, y = ArkJutsu_Config.LogoY })
    logo:SetSize(lgSize, lgSize)
    logo:SetPos(lgX, lgY)
    local logoPath = data.icon and ARK_JutsuIconPath(data.icon) or ARK_JUTSU_DEFAULT_ICON
    local logoMat = Material(logoPath)
    if not logoMat or logoMat:IsError() then
        logoPath = ARK_JUTSU_DEFAULT_ICON
    end
    logo:SetImage(logoPath)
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

    local maxLvl = data.max_level or 1
    local levelColumn = vgui.Create("DPanel", parent)
    ArkInventory._state.levelColumn = levelColumn
    local colW, colH = RX(40), RY(188)
    local colX, colY = ArkInventoryUI.CalcPos({ x = 1465, y = 277 })
    levelColumn:SetSize(colW, colH)
    levelColumn:SetPos(colX, colY)
    levelColumn:SetZPos(1002)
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
                    surface.SetDrawColor(0, 150, 255, 255)
                    surface.DrawRect(w*0.2, h-RY(6), w*0.6, RY(3))
                end
            end
        else
            lbl:SetTextColor(Color(80, 80, 80))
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

    local currentLevelData = data.levels[learnedLevel] or {}
    local nextLevelData = data.levels[learnedLevel + 1]
    local lvlIdx  = nextLevelData and (learnedLevel + 1) or learnedLevel
    local lvlData = nextLevelData or currentLevelData

    -- Affiche la valeur overridee (panel equilibrage) si presente, sinon l'original.
    local function EQv(stat, fallback)
        return (ARK_EQ and ARK_EQ.DisplayStat) and ARK_EQ.DisplayStat(key, stat, lvlIdx, fallback) or fallback
    end

    local function addLabel(text, col, font)
        local lbl = vgui.Create("DLabel", statsPanel)
        lbl:SetFont(font or "ArkJutsu_Stat")
        lbl:SetTextColor(col or Color(220, 220, 220))
        lbl:SetText(text)
        lbl:SizeToContents()
        return lbl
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
            str = str .. " Il possède un cooldown de <font=ArkJutsu_Stat><colour=255,220,80>" .. vCd .. "s</colour></font>."
        end

        if lvlData.description and lvlData.description ~= "" then
            str = str .. "\n\n" .. cGray .. lvlData.description .. "</colour>"
        end

        str = str .. "</colour></font>"
        return str
    end

    local titleLbl = addLabel(data.name or key, Color(255, 255, 255), "ArkJutsu_Title")
    titleLbl:Dock(TOP)
    titleLbl:DockMargin(10*S, 5*S, 0, 5*S)

    local levelLbl = addLabel("Niveau : " .. learnedLevel .. "/" .. (data.max_level or 5), Color(255, 200, 80))
    levelLbl:Dock(TOP)
    levelLbl:DockMargin(10*S, 0, 0, 10*S)

    -- HIDEN (08/12/2026) : maitre du passif de sa nature (ark_nv2/sh_hiden_maitre.lua).
    local hidenManque = ARK_NV2 and ARK_NV2.HidenManque and ARK_NV2.HidenManque(LocalPlayer(), key)
    if hidenManque then
        local hidenLbl = addLabel(ARK_NV2.HidenTexte(hidenManque), Color(230, 95, 80))
        hidenLbl:Dock(TOP)
        hidenLbl:DockMargin(10*S, 0, 0, 10*S)
    end

    local descMarkup = markup.Parse(BuildMarkupDescription(), statsPanel:GetWide() - 20*S)
    local descContainer = vgui.Create("DPanel", statsPanel)
    descContainer:Dock(TOP)
    descContainer:DockMargin(10*S, 5*S, 10*S, 0)
    descContainer:SetTall(descMarkup:GetHeight())
    descContainer.Paint = function(s, w, h)
        descMarkup:Draw(0, 0, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    if not isUnlocked then
        upgradeBtn:SetText("Débloquer (" .. (data.skill_point_cost or 1) .. " PC)")
        upgradeBtn:SetEnabled(canUnlock)
        if not hasRequiredGrade then
            upgradeBtn:SetText("Grade requis")
            upgradeBtn:SetEnabled(false)
        elseif not prereqLearned then
            upgradeBtn:SetText("Prérequis requis")
            upgradeBtn:SetEnabled(false)
        end
        if hidenManque then
            upgradeBtn:SetText("Maître requis")
            upgradeBtn:SetEnabled(false)
        end
    elseif learnedLevel < (data.max_level or 5) then
        upgradeBtn:SetText("Améliorer (" .. (data.skill_point_cost or 1) .. " PC)")
        upgradeBtn:SetEnabled(skillPoints >= (data.skill_point_cost or 1))
        if hidenManque then
            upgradeBtn:SetText("Maître requis")
            upgradeBtn:SetEnabled(false)
        end
    else
        upgradeBtn:SetText("Niveau Maximum")
        upgradeBtn:SetEnabled(false)
    end

    upgradeBtn._txt = upgradeBtn:GetText()
    local amelMat = Material("ark_naturev2/ark_bouton_ameliorer.png", "smooth noclamp")
    upgradeBtn.Paint = function(s, w, h)
        s:SetText("")
        local alpha = (ArkInventory._state.upgrading or not s:IsEnabled()) and 100 or (s:IsHovered() and 255 or 200)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(amelMat)
        surface.DrawTexturedRect(0, 0, w, h)

        draw.SimpleText(ArkInventory._state.upgrading and "Amélioration..." or s._txt, "ArkJutsu_Stat", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    upgradeBtn.DoClick = function(s)
        if ArkInventory._state.upgrading then return end
        local cost = data.skill_point_cost or 0
        if skillPoints < cost then return end

        surface.PlaySound(not isUnlocked and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")
        ArkInventory._state.upgrading = true
        LocalPlayer().Ark_Jutsus[key] = learnedLevel + 1
        LocalPlayer():SetNWInt("CharacterSkillPoints", skillPoints - cost)

        ArkInventory.BuildJutsuInfoPanel(container, key, data, learnedLevel + 1, skillPoints - cost, true, (learnedLevel + 1 < data.max_level) and (skillPoints - cost >= cost), hasRequiredGrade, prereqLearned, playerNature)

        ArkInventory._state.infoPanel = container
        if IsValid(container) then container.jutsuKey = key end

        net.Start("Ark_UpgradeJutsu")
        net.WriteString(key)
        net.SendToServer()

        timer.Create("Ark_UpgradeTimeout", 5, 1, function()
            if ArkInventory and ArkInventory._state and ArkInventory._state.upgrading then
                ArkInventory._state.upgrading = false
            end
        end)
    end
end

function ArkInventory.DrawJutsuSkillTree(parent, inv, selectedNature)
    CreateJutsuScaledFonts()
    parent:Clear()

    local playerNature = selectedNature or (LocalPlayer().Ark_Natures and LocalPlayer().Ark_Natures[1]) or ""
    if playerNature == "" or not JUTSU_SKILL_TREES[playerNature] then return end

    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local learnedJutsus = LocalPlayer().Ark_Jutsus or {}
    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "")

    local S = ArkInventoryUI.Scale
    local jutsuTree = JUTSU_SKILL_TREES[playerNature]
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

    local stepX, _ = ArkInventoryUI.CalcSize({ w = 170, h = 0 })

    local rankCounts = {}

    local sortedJutsus = {}
    for key, data in pairs(jutsuTree) do
        -- `hide_from_inventory` : technique retiree du jeu (la V1 des natures en
        -- mode classique des natures V2, ark_natures_v2). Le nouveau menu la cachait
        -- deja ; celui-ci ne regardait que `dev`.
        if not data.dev and not data.hide_from_inventory then
            table.insert(sortedJutsus, { key = key, data = data })
        end
    end

    local rankOrder = { E = 1, D = 2, C = 3, B = 4, S = 5 }
    table.sort(sortedJutsus, function(a, b)
        local rankA = rankOrder[a.data.rank] or 99
        local rankB = rankOrder[b.data.rank] or 99
        return rankA < rankB
    end)

    ArkInventory._jutsuIcons = {}
    local function getGradeIndex(grade)
        if not ARK_GRADES_ORDERED then return nil end
        for idx, g in ipairs(ARK_GRADES_ORDERED) do
            if g == grade then return idx end
        end
        return nil
    end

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
            and not (ARK_NV2 and ARK_NV2.HidenManque and ARK_NV2.HidenManque(LocalPlayer(), key))

        local icon = vgui.Create("DImageButton", parent)
        icon:SetPos(x, y)
        icon:SetSize(iconSize, iconSize)
        local iconPath = data.icon and ARK_JutsuIconPath(data.icon) or ARK_JUTSU_DEFAULT_ICON
        local iconMat = Material(iconPath)
        if not iconMat or iconMat:IsError() then
            iconPath = ARK_JUTSU_DEFAULT_ICON
        end
        icon:SetImage(iconPath)

        ArkInventory._jutsuIcons[key] = {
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
            local mat = MatIcone(img)
            if not mat or mat:IsError() then
                mat = MatIcone(ARK_JUTSU_DEFAULT_ICON)
            end
            surface.SetDrawColor(self:GetColor())
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(0, 0, w, h)
        end

        icon.DoClick = function()
            ArkInventory._state = ArkInventory._state or {}
            if ArkInventory._state.lastJutsuClick and CurTime() - ArkInventory._state.lastJutsuClick < 0.25 then return end
            ArkInventory._state.lastJutsuClick = CurTime()

            surface.PlaySound("ark_sound/ark_click.wav")

            ArkInventory.BuildJutsuInfoPanel(
                nil,
                key,
                data,
                learnedLevel,
                skillPoints,
                isUnlocked,
                canUnlock,
                hasRequiredGrade,
                prereqLearned,
                playerNature
            )
            ArkInventory._state.selectedJutsu = key
        end
    end
end

