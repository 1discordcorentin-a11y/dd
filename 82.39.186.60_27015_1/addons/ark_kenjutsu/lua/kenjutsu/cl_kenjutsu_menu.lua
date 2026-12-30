-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/cl_kenjutsu_menu.lua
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

if not CLIENT then return end
if not ArkInventory then ArkInventory = {} end

ArkInventory._kenjutsuState = ArkInventory._kenjutsuState or {}
ArkInventory._kenjutsuIcons = ArkInventory._kenjutsuIcons or {}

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

net.Receive("Ark_KenJutsuUpdateSingle", function()
    local key = net.ReadString()
    local lvl = net.ReadUInt(8)
    local sp  = net.ReadUInt(16)

    -- Un accuse de REFUS porte un niveau 0 : ne pas l'ecrire comme un
    -- apprentissage (une entree a 0 est "truthy" pour les tests if t[key]).
    LocalPlayer().Ark_KenJutsus = LocalPlayer().Ark_KenJutsus or {}
    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    if key ~= "" then
        LocalPlayer().Ark_KenJutsus[key] = (lvl > 0) and lvl or nil
        ARK_COMBAT.LearnedJutsus[key] = (lvl > 0) and lvl or nil
    end
    LocalPlayer():SetNWInt("CharacterSkillPoints", sp)

    local ref = lvl > 0 and ArkInventory._kenjutsuIcons and ArkInventory._kenjutsuIcons[key]
    if ref and IsValid(ref.btn) then
        ref.btn:SetColor(color_white)
        ref.btn:SizeTo(ref.btn:GetWide() + 10, ref.btn:GetTall() + 10, 0.1, 0, -1, function()
            if IsValid(ref.btn) then ref.btn:SizeTo(ref.btn:GetWide() - 10, ref.btn:GetTall() - 10, 0.1) end
        end)
    end

    ArkInventory._kenjutsuState.upgrading = false
    timer.Remove("ArkKen_UpgradeTimeout")
    hook.Run("OnKenJutsuUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

-- Full-replace de la table kenjutsu (gere le RESET : table vide -> le client se
-- vide vraiment). ARK_COMBAT.LearnedJutsus est partage entre tous les types, donc
-- on retire d'abord les anciennes cles kenjutsu avant de poser les nouvelles.
net.Receive("Ark_KenJutsuFullSync", function()
    local tbl = net.ReadTable() or {}
    local sp  = net.ReadUInt(16)
    local lp  = LocalPlayer()
    if not IsValid(lp) then return end

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}

    local old = lp.Ark_KenJutsus or {}
    for key in pairs(old) do
        if tbl[key] == nil then ARK_COMBAT.LearnedJutsus[key] = nil end
    end

    lp.Ark_KenJutsus = tbl
    for key, lvl in pairs(tbl) do
        ARK_COMBAT.LearnedJutsus[key] = lvl
    end

    lp:SetNWInt("CharacterSkillPoints", sp)

    ArkInventory._kenjutsuState = ArkInventory._kenjutsuState or {}
    ArkInventory._kenjutsuState.upgrading = false
    hook.Run("OnKenJutsuUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

function ArkInventory.DrawKenJutsu(parent)
    parent:Clear()
    ArkInventory._kenjutsuState = ArkInventory._kenjutsuState or {}
    ArkInventory._kenjutsuIcons = {}

    local parentW, parentH = parent:GetSize()
    local tree = KENJUTSU_TREE or {}
    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "genin")
    local learned = LocalPlayer().Ark_KenJutsus or {}

    local bgMat = Material("ark_taijutsu/ark_backgroundtaij.png", "smooth noclamp")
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

    local spLabel = vgui.Create("DLabel", overlay)
    local px, py = ArkInventoryUI.CalcPos({ x = 1034, y = 230 })
    spLabel:SetPos(px, py)
    spLabel:SetFont("ArkJutsu_Title")
    spLabel:SetText("Points de compétence : " .. skillPoints)
    spLabel:SetColor(Color(255, 200, 0))
    spLabel:SizeToContents()
    ArkInventory._kenjutsuState.spLabel = spLabel

    local selectMat = Material("ark_naturev2/ark_bouton_select.png", "smooth noclamp")
    local selW, selH = ArkInventoryUI.CalcSize({ w = 211, h = 46 })
    local startY = (ArkInventoryUI.Scale or 1) * 260

    local taiBtn = vgui.Create("DButton", parent)
    taiBtn:SetZPos(1000002)
    taiBtn:SetSize(selW, selH)
    taiBtn:SetPos(0, startY)
    taiBtn:SetText("")
    taiBtn.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, s:IsHovered() and 255 or 200)
        surface.SetMaterial(selectMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText("TAIJUTSU", "ArkJutsu_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    taiBtn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        ArkInventory.CurrentView = "taijutsu"
        ArkInventory.RefreshUI()
    end

    local kenBtn = vgui.Create("DButton", parent)
    kenBtn:SetZPos(1000002)
    kenBtn:SetSize(selW, selH)
    kenBtn:SetPos(0, startY + selH + 5)
    kenBtn:SetText("")
    kenBtn.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, s:IsHovered() and 255 or 200)
        surface.SetMaterial(selectMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText("KENJUTSU", "ArkJutsu_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    kenBtn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        ArkInventory.CurrentView = "kenjutsu"
        ArkInventory.RefreshUI()
    end

    local rankOffsets = {
        E = { x = 268, y = 418 },
        D = { x = 463, y = 313 },
        C = { x = 637, y = 409 },
        B = { x = 836, y = 451 },
        S = { x = 986, y = 295 },
    }

    local iconSize = ArkInventoryUI.CalcSize({ w = 140, h = 140 })

    local sorted = {}
    for key, data in pairs(tree) do
        if not data.hide_from_inventory then
            table.insert(sorted, { key = key, data = data })
        end
    end
    table.sort(sorted, function(a, b)
        if a.data.classic_branch ~= b.data.classic_branch then return not a.data.classic_branch end
        local ra = ARK_KenjutsuRankSortIndex(a.data.rank)
        local rb = ARK_KenjutsuRankSortIndex(b.data.rank)
        if ra ~= rb then return ra < rb end
        return (a.data.name or "") < (b.data.name or "")
    end)

    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
        return nil
    end

    local rankCounts = {}
    for _, j in ipairs(sorted) do
        local key = j.key
        local data = j.data
        local rank = data.rank or "E"
        local off = rankOffsets[rank] or { x = 0, y = 0 }
        local rowKey = rank .. (data.classic_branch and "_classic" or "_original")
        rankCounts[rowKey] = (rankCounts[rowKey] or 0) + 1
        local offsetIdx = rankCounts[rowKey] - 1
        local x, y = ArkInventoryUI.CalcPos({ x = off.x + (offsetIdx * 170), y = off.y + (data.classic_branch and 270 or 0) })

        local lvl = learned[key] or 0
        local unlocked = lvl > 0
        local prereqOK = not data.prereq_jutsu or (learned[data.prereq_jutsu] or 0) > 0
        local gradeIdx = GetIdx(playerGrade)
        local reqIdx = GetIdx(data.prereq_grade)
        local gradeOK = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
        local canUnlock = prereqOK and gradeOK and not unlocked and skillPoints >= (data.skill_point_cost or 1)

        local icon = vgui.Create("DImageButton", treePanel)
        icon:SetPos(x, y)
        icon:SetSize(iconSize, iconSize)
        icon:SetImage(ARK_JutsuIconPath(data.icon))
        icon:SetColor((unlocked or canUnlock) and color_white or Color(50, 50, 50, 255))

        icon.Paint = function(self, w, h)
            local img = self:GetImage()
            if not img then return end
            surface.SetDrawColor(self:GetColor())
            surface.SetMaterial(GetMatCached(img))
            surface.DrawTexturedRect(0, 0, w, h)
        end

        icon.DoClick = function()
            if ArkInventory._kenjutsuState.lastClick and CurTime() - ArkInventory._kenjutsuState.lastClick < 0.25 then return end
            ArkInventory._kenjutsuState.lastClick = CurTime()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkInventory._kenjutsuState.lastOpenKey = key
            ArkInventory.BuildKenJutsuInfoPanel(parent, key, data, lvl, skillPoints, unlocked, canUnlock, gradeOK, prereqOK)
        end

        ArkInventory._kenjutsuIcons[key] = { btn = icon, data = data }
        if ArkInventory._kenjutsuState.lastOpenKey == key then icon.DoClick() end
    end

    if not ArkInventory._kenjutsuState.lastOpenKey and #sorted > 0 then
        ArkInventory._kenjutsuState.lastOpenKey = sorted[1].key
        ArkInventory._kenjutsuIcons[sorted[1].key].btn.DoClick()
    end
end

function ArkInventory.BuildKenJutsuInfoPanel(parent, key, data, learnedLevel, skillPoints, isUnlocked, canUnlock, hasRequiredGrade, prereqLearned)
    local S = ArkInventoryUI.Scale or 1
    for _, k in ipairs({ "jutsuLogo", "jutsuStats", "videoSlot", "upgradeBtn", "levelColumn" }) do
        if IsValid(ArkInventory._kenjutsuState[k]) then ArkInventory._kenjutsuState[k]:Remove() end
    end

    local logo = vgui.Create("DImage", parent)
    ArkInventory._kenjutsuState.jutsuLogo = logo
    local lgSize = 160 * S
    local lgX, lgY = ArkInventoryUI.CalcPos({ x = 1550, y = 290 })
    logo:SetSize(lgSize, lgSize)
    logo:SetPos(lgX, lgY)
    logo:SetImage(ARK_JutsuIconPath(data.icon))
    logo:SetZPos(1001)

    local videoSlot = vgui.Create("DImage", parent)
    ArkInventory._kenjutsuState.videoSlot = videoSlot
    local vsW, vsH = ArkInventoryUI.CalcSize({ w = 535, h = 268 })
    local vsX, vsY = ArkInventoryUI.CalcPos({ x = 1362, y = 492 })
    videoSlot:SetSize(vsW, vsH)
    videoSlot:SetPos(vsX, vsY)
    videoSlot:SetImage("ark_naturev2/ark_videoslot.png")
    videoSlot:SetZPos(1001)

    local upgradeBtn = vgui.Create("DButton", parent)
    ArkInventory._kenjutsuState.upgradeBtn = upgradeBtn
    local ubW, ubH = ArkInventoryUI.CalcSize({ w = 293, h = 68 })
    local ubX, ubY = ArkInventoryUI.CalcPos({ x = 1492, y = 951 })
    upgradeBtn:SetSize(ubW, ubH)
    upgradeBtn:SetPos(ubX, ubY)
    upgradeBtn:SetZPos(1005)

    local maxLvl = data.max_level or 1
    local btnText, btnEnabled
    if learnedLevel >= maxLvl then
        btnText = "Niveau Maximum"
        btnEnabled = false
    elseif not isUnlocked then
        if not hasRequiredGrade then btnText = "Grade requis"; btnEnabled = false
        elseif not prereqLearned then btnText = "Prérequis requis"; btnEnabled = false
        elseif skillPoints < (data.skill_point_cost or 1) then btnText = "Points insuffisants"; btnEnabled = false
        else btnText = "Débloquer (" .. (data.skill_point_cost or 1) .. " PC)"; btnEnabled = true end
    else
        btnText = "Améliorer (" .. (data.skill_point_cost or 1) .. " PC)"
        btnEnabled = skillPoints >= (data.skill_point_cost or 1)
    end

    local btnMat = Material("ark_naturev2/ark_bouton_ameliorer.png", "smooth noclamp")
    upgradeBtn._txt = btnText
    upgradeBtn:SetEnabled(btnEnabled)
    upgradeBtn.Paint = function(s, w, h)
        local alpha = (ArkInventory._kenjutsuState.upgrading or not s:IsEnabled()) and 100 or (s:IsHovered() and 255 or 200)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(btnMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(s._txt, "ArkJutsu_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    upgradeBtn.DoClick = function()
        if ArkInventory._kenjutsuState.upgrading then return end
        surface.PlaySound(not isUnlocked and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")
        ArkInventory._kenjutsuState.upgrading = true
        net.Start("Ark_KenJutsuUpgrade")
        net.WriteString(key)
        net.SendToServer()

        -- Filet inconditionnel : si la reponse n'arrive pas (message jete par
        -- l'anti-spam, paquet perdu), le bouton se re-arme seul. Sans ca, un
        -- refus muet laissait le verrou pose jusqu'a reouverture du menu.
        timer.Create("ArkKen_UpgradeTimeout", 3, 1, function()
            if ArkInventory._kenjutsuState then
                ArkInventory._kenjutsuState.upgrading = false
            end
        end)
    end

    local levelColumn = vgui.Create("DPanel", parent)
    ArkInventory._kenjutsuState.levelColumn = levelColumn
    local colW, colH = 40 * S, 188 * S
    local colX, colY = ArkInventoryUI.CalcPos({ x = 1465, y = 277 })
    levelColumn:SetSize(colW, colH)
    levelColumn:SetPos(colX, colY)
    levelColumn:SetZPos(1001)
    levelColumn.Paint = function(s, w, h) draw.RoundedBox(12, 0, 0, w, h, _CP[1]) end

    local itemH = colH / maxLvl
    for i = 1, maxLvl do
        local lbl = vgui.Create("DLabel", levelColumn)
        lbl:SetFont("ArkJutsu_Title")
        lbl:SetText(i)
        lbl:SetSize(colW, itemH)
        lbl:SetPos(0, (i - 1) * itemH)
        lbl:SetContentAlignment(5)
        lbl:SetTextColor(i <= learnedLevel and color_white or Color(80, 80, 80))
    end

    local statsPanel = vgui.Create("DPanel", parent)
    ArkInventory._kenjutsuState.jutsuStats = statsPanel
    local stW = 530 * S
    local stX, stY = ArkInventoryUI.CalcPos({ x = 1365, y = 765 })
    local _, limitY = ArkInventoryUI.CalcPos({ x = 0, y = 945 })
    statsPanel:SetPos(stX, stY)
    statsPanel:SetSize(stW, limitY - stY)
    statsPanel:SetZPos(1001)
    statsPanel.Paint = function() end

    local titleLbl = vgui.Create("DLabel", statsPanel)
    titleLbl:SetFont("ArkJutsu_Title")
    titleLbl:SetText(data.name or key)
    titleLbl:Dock(TOP)
    titleLbl:DockMargin(10 * S, 5 * S, 0, 5 * S)
    titleLbl:SizeToContents()

    local lvlData = (data.levels and (data.levels[learnedLevel + 1] or data.levels[learnedLevel])) or {}
    local function BuildMarkup()
        local cG = "<colour=200,200,200>"
        local str = "<font=ArkJutsu_Desc>" .. cG .. "Ce kenjutsu"
        if lvlData.stamina_cost then str = str .. " coûte <font=ArkJutsu_Stat><colour=120,255,180>" .. lvlData.stamina_cost .. " endurance</colour></font>" end
        if lvlData.damage then str = str .. " inflige <font=ArkJutsu_Stat><colour=255,90,90>" .. lvlData.damage .. " dégâts</colour></font>" end
        str = str .. "."
        if lvlData.cooldown then str = str .. " Cooldown : <font=ArkJutsu_Stat><colour=255,220,80>" .. lvlData.cooldown .. "s</colour></font>." end
        if lvlData.description then str = str .. "\n\n" .. cG .. lvlData.description .. "</colour>" end
        str = str .. "</colour></font>"
        -- Meme bloc de prerequis que le taijutsu, ecrit une seule fois dans
        -- cl_taijutsu_menu.lua. Si l'autre addon n'est pas charge, on affiche la
        -- fiche sans le bloc plutot que de lever une erreur qui masquerait tout.
        if isfunction(ARK_JUTSU_BuildPrereqMarkup) then
            str = str .. ARK_JUTSU_BuildPrereqMarkup(data, KENJUTSU_TREE or {},
                LocalPlayer().Ark_KenJutsus or {}, learnedLevel)
        end
        return str
    end
    local descMarkup = markup.Parse(BuildMarkup(), statsPanel:GetWide() - 20 * S)
    local descContainer = vgui.Create("DPanel", statsPanel)
    descContainer:Dock(FILL)
    descContainer.Paint = function(s, w, h) descMarkup:Draw(0, 0, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
end

hook.Add("OnKenJutsuUpdated", "Ark_RedrawKenJutsuRef", function()
    if not ArkInventory then return end
    -- Les deux arbres d'art de combat vivent dans la vue "taijutsu" depuis la
    -- fusion ; l'ancienne garde sur "kenjutsu" seul ne matchait plus jamais et
    -- le panneau restait fige apres chaque deblocage — d'ou les surclics puis
    -- le verrou permanent une fois le niveau max atteint.
    if not (IsValid(ArkInventory.frame)
        and (ArkInventory.CurrentView == "taijutsu" or ArkInventory.CurrentView == "kenjutsu")
        and IsValid(ArkInventory.frame.Content)) then
        return
    end

    local ply = LocalPlayer()
    local sp  = ply:GetNWInt("CharacterSkillPoints", 0)
    local learned = ply.Ark_KenJutsus or {}
    local playerGrade = ply:GetNWString("CharacterGrade", "genin")

    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
        return nil
    end

    -- Les DEUX labels de points : celui de la vue fusionnee (taijutsu, la
    -- seule atteignable) et celui de l'ancienne vue dediee, par surete.
    if IsValid(ArkInventory._kenjutsuState.spLabel) then
        ArkInventory._kenjutsuState.spLabel:SetText("Points de compétence : " .. sp)
        ArkInventory._kenjutsuState.spLabel:SizeToContents()
    end
    if ArkInventory._taijutsuState and IsValid(ArkInventory._taijutsuState.spLabel) then
        ArkInventory._taijutsuState.spLabel:SetText("Points de compétence : " .. sp)
        ArkInventory._taijutsuState.spLabel:SizeToContents()
    end

    if ArkInventory._kenjutsuIcons then
        for key, ref in pairs(ArkInventory._kenjutsuIcons) do
            if IsValid(ref.btn) and ref.data then
                local data = ref.data
                local lvl = learned[key] or 0
                local unlocked = lvl > 0
                local prereqOK = not data.prereq_jutsu or (learned[data.prereq_jutsu] or 0) > 0
                local gradeIdx, reqIdx = GetIdx(playerGrade), GetIdx(data.prereq_grade)
                local gradeOK  = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
                local canUnlock = prereqOK and gradeOK and not unlocked and sp >= (data.skill_point_cost or 1)
                ref.btn:SetColor((unlocked or canUnlock) and color_white or Color(50, 50, 50, 255))
            end
        end
    end

    -- La fiche ouverte : dans la vue fusionnee, le clic sur une icone
    -- kenjutsu stocke sa cle dans _taijutsuState (lastOpenArt = "kenjutsu"),
    -- pas dans _kenjutsuState — lire ce dernier seul laissait la fiche figee
    -- et le joueur surclique un bouton qui vend les niveaux en silence.
    local key
    local tai = ArkInventory._taijutsuState
    if tai and tai.lastOpenArt == "kenjutsu" and tai.lastOpenKey then
        key = tai.lastOpenKey
    else
        key = ArkInventory._kenjutsuState.lastOpenKey
    end
    if key then
        local data = (ARK_KenjutsuGetTreeEntry and ARK_KenjutsuGetTreeEntry(key))
            or (KENJUTSU_TREE and KENJUTSU_TREE[key])
        if data then
            local lvlNow = learned[key] or 0
            local prereqOK = not data.prereq_jutsu or (learned[data.prereq_jutsu] or 0) > 0
            local gradeIdx, reqIdx = GetIdx(playerGrade), GetIdx(data.prereq_grade)
            local gradeOK = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
            local canUnlock = prereqOK and gradeOK and lvlNow < (data.max_level or 5)
                and sp >= (data.skill_point_cost or 1)
            ArkInventory.BuildKenJutsuInfoPanel(
                ArkInventory.frame.Content,
                key, data, lvlNow, sp,
                lvlNow > 0, canUnlock, gradeOK, prereqOK
            )
        end
    end
end)

