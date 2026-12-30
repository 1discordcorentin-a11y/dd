-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_chest_menu.lua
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
local _CP = { Color(9, 13, 18, 238) }

ArkChests = ArkChests or {}
ArkChests.CurrentChestEnt = nil
ArkChests.CurrentChestData = {}
ArkChests.CurrentChestRyos = 0

ArkChests.LeftSlots = {}
ArkChests.RightSlots = {}
ArkChests.LeftSlotCount = 0
ArkChests.RightSlotCount = 0
ArkChests.BagSearchText = ""
ArkChests.ChestSearchText = ""

-- Charte ARK_UI. RNDX directement : ark_ui se charge après cet addon, donc la
-- globale n'existe pas au moment où ce fichier est lu. Les polices, elles, sont
-- résolues au dessin.
local RNDX = include("rndx.lua")
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local F_TITRE = "ArkChest_Title"
local F_BTN   = "ArkChest_Button"
local F_TXT   = "ArkChest_Text"

local COL_TEXTE  = Color(232, 238, 246)
local COL_MUET   = Color(146, 160, 181)
local COL_DIM    = Color(97, 110, 131)
local COL_OR     = Color(232, 168, 72)
local COL_FOND   = Color(19, 24, 33)
local COL_CARTE  = Color(26, 33, 45)
local COL_CARTE2 = Color(34, 43, 58)
local COL_SAISIE = Color(13, 17, 24)
local COL_BORD   = Color(44, 55, 74)

-- couleurs de travail : aucun Paint n'alloue (OPTIMISATION.md)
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

local function StyleNavButton(button, isCurrent)
    button.CustomLabel = button:GetText()
    button:SetText("")
    button:SetFont(F_BTN)
    button._hov = 0
    button.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
        local col = isCurrent and COL_OR or Mix(sc1, COL_MUET, COL_TEXTE, self._hov)
        draw.SimpleText(self.CustomLabel, F_BTN, w / 2, h / 2, col,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        -- soulignement d'accent : le survol se voit sans encadrer le texte
        local u = (isCurrent and 1 or self._hov)
        if u > 0.02 then
            RNDX.Draw(S(999), w * 0.5 - (w * 0.32) * u, h - S(4), (w * 0.64) * u, S(2),
                Alpha(sc2, COL_OR, 220 * u))
        end
    end
end

local function StyleActionButton(btn, label)
    if ArkChestUI and ArkChestUI.StyleButton then
        ArkChestUI.StyleButton(btn, label, "button")
        return
    end
    btn:SetText("")
    btn._hov = 0
    btn.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
        RNDX.Draw(S(10), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, self._hov))
        RNDX.DrawOutlined(S(10), 0, 0, w, h, Mix(sc2, COL_BORD, COL_OR, self._hov), 1)
        draw.SimpleText(label, F_BTN, w / 2, h / 2, COL_TEXTE,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function ArkChests.OpenUI(ent, cType, cOwner, vID, content)
    if not ARK_CLIENT_CONTEXT or not ARK_CLIENT_CONTEXT.AllowUI() then return end
    if IsValid(ArkChests.Frame) then ArkChests.Frame:Remove() end

    ArkChests.CurrentChestEnt = ent
    ArkChests.CurrentChestData = content
    ArkChests.LeftSlots = {}
    ArkChests.RightSlots = {}
    ArkChests.LeftSlotCount = 0
    ArkChests.RightSlotCount = 0
    ArkChests.BagSearchText = ""
    ArkChests.ChestSearchText = ""

    local frame = vgui.Create("DFrame")
    ArkChests.Frame = frame

    local sw, sh = ScrW(), ScrH()
    local scale = math.min(sw / 1920, sh / 1080)

    frame:SetSize(1920 * scale, 1080 * scale)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:SetDeleteOnClose(true)
    frame:MakePopup()

    -- Les cases dessinent des vignettes cuites : c'est ici, hors de toute passe
    -- de rendu, qu'elles se cuisent, une a la fois. DFrame:Think est rappele.
    local penserBase = frame.Think
    frame.Think = function(self)
        if isfunction(penserBase) then penserBase(self) end
        if ARK_INV and ARK_INV.ChargerVignette then ARK_INV.ChargerVignette() end
    end

    -- ECHAP referme le coffre, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvrait le menu du serveur PAR-DESSUS un
    -- ecran plein cadre : le menu echap et la barre de menus interrogent
    -- `ARK_EscapeCapture` avant de s'ouvrir, et personne ne repondait pour
    -- celui-ci. Le seul moyen de sortir etait le bouton FERMER.
    --
    -- `frame:Remove()` est exactement ce que fait ce bouton, et il declenche le
    -- `OnRemove` qui previent le serveur.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(frame, function(p) p:Remove() end)
    end

    frame:SetPaintShadow(false)
    frame:SetPaintBorderEnabled(false)
    frame:SetPaintBackgroundEnabled(false)
    frame:DockPadding(0, 0, 0, 0)
    if IsValid(frame:GetChildren()[1]) then frame:GetChildren()[1]:SetVisible(false) end
    frame.Paint = function(self, w, h) end

    local bg = vgui.Create("DImage", frame)
    bg:Dock(FILL)
    bg:SetImage("ark_inventory/coffre/ark_inventaire.png")
    bg:SetKeepAspect(false)
    bg:SetMouseInputEnabled(false)
    bg:SetZPos(0)

    local contentPnl = vgui.Create("DPanel", frame)
    contentPnl:Dock(FILL)
    contentPnl:SetZPos(1)
    contentPnl.Paint = function() end
    ArkChests.Content = contentPnl

    local font_title = F_TITRE

    local titleY = 68 * scale
    local leftTitle = vgui.Create("DLabel", contentPnl)
    leftTitle:SetText("MON INVENTAIRE")
    leftTitle:SetFont(font_title)
    leftTitle:SetTextColor(COL_TEXTE)
    leftTitle:SetPos(120 * scale, titleY)
    leftTitle:SizeToContents()

    local rightTitle = vgui.Create("DLabel", contentPnl)
    local currentChestName = IsValid(ent) and ent:GetChestName() or "COFFRE"
    rightTitle:SetText(string.upper(currentChestName))
    rightTitle:SetFont(font_title)
    rightTitle:SetTextColor(COL_TEXTE)
    rightTitle:SetPos(1265 * scale, titleY)
    rightTitle:SizeToContents()
    ArkChests.RightTitle = rightTitle

    local bagCapacityLabel = vgui.Create("DLabel", contentPnl)
    bagCapacityLabel:SetFont(F_TXT)
    bagCapacityLabel:SetTextColor(COL_MUET)
    bagCapacityLabel:SetPos(120 * scale, titleY + 45 * scale)
    bagCapacityLabel:SetSize(300 * scale, 30 * scale)
    ArkChests.BagCapacityLabel = bagCapacityLabel

    local capacityLabel = vgui.Create("DLabel", contentPnl)
    capacityLabel:SetFont(F_TXT)
    capacityLabel:SetTextColor(COL_MUET)
    capacityLabel:SetPos(1265 * scale, titleY + 45 * scale)
    capacityLabel:SetSize(300 * scale, 30 * scale)
    ArkChests.CapacityLabel = capacityLabel

    -- Un compte de banque ne se renomme pas : le nom affiche est celui du
    -- guichet, commun a tous (le staff le change par coffrerenommer).
    if not ArkChests.CurrentChestBanque then
        local rename = vgui.Create("DButton", contentPnl)
        rename:SetText("RENOMMER")
        rename:SetSize(120 * scale, 30 * scale)
        rename:SetPos(1600 * scale, titleY + 42 * scale)
        StyleNavButton(rename, false)
        rename.DoClick = function()
            ArkChestUI.Prompt("Renommer le coffre", "Choisissez le nouveau nom du coffre.", currentChestName, function(text)
                if text and #text > 0 then
                    net.Start("ArkChest_Rename")
                        net.WriteString(text)
                    net.SendToServer()
                end
            end)
        end
    end

    local searchBarY = 156 * scale
    local function CreateSearch(x, placeholder, onChange)
        -- Le PNG d'origine porte une grande plage gris clair : sur le fond noir
        -- du coffre elle ressemblait a un aplat non fini. Le champ est donc
        -- dessine en Lua, comme le reste de la vitre, et seule la silhouette de
        -- la loupe est reconstruite. Le texte commence toujours apres l'icone.
        local shell = vgui.Create("DPanel", contentPnl)
        shell:SetPos(x * scale, searchBarY)
        shell:SetSize(535 * scale, 42 * scale)
        local entry
        shell.Paint = function(_, w, h)
            local focused = IsValid(entry) and entry:IsEditing()
            RNDX.Draw(S(7), 0, 0, w, h, _CP[1])
            RNDX.DrawOutlined(S(7), 0, 0, w, h,
                focused and Color(224, 184, 105, 180) or Color(80, 91, 104, 150), 1)

            local cx, cy, radius = S(24), math.floor(h / 2) - S(2), S(9)
            local icon = focused and Color(224, 184, 105, 235) or Color(199, 207, 216, 220)
            surface.DrawCircle(cx, cy, radius, icon)
            for n = -1, 1 do
                surface.SetDrawColor(icon)
                surface.DrawLine(cx + S(7), cy + S(7) + n, cx + S(15), cy + S(15) + n)
            end
        end

        entry = vgui.Create("DTextEntry", shell)
        entry:SetPos(58 * scale, 0)
        entry:SetSize(477 * scale, 42 * scale)
        entry:SetFont(F_TXT)
        entry:SetTextColor(COL_TEXTE)
        entry:SetCursorColor(COL_OR)
        entry:SetPaintBackground(false)
        entry.Paint = function(self, w, h)
            if self:GetText() == "" and not self:IsEditing() then
                draw.SimpleText(placeholder, F_TXT, 0, h / 2, COL_DIM,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            self:DrawTextEntryText(COL_TEXTE, Alpha(sc2, COL_OR, 120), COL_TEXTE)
        end
        entry.OnChange = function(self)
            onChange(self:GetValue())
            ArkChests.UpdateAllSlots()
        end
        return entry
    end

    CreateSearch(120, "Rechercher un objet…", function(value)
        ArkChests.BagSearchText = value
    end)
    CreateSearch(1265, "Rechercher dans le coffre…", function(value)
        ArkChests.ChestSearchText = value
    end)

    local btnY = 210 * scale
    local btnH = 38 * scale

    local sortBagBtn = vgui.Create("DButton", contentPnl)
    sortBagBtn:SetPos(120 * scale, btnY)
    sortBagBtn:SetSize(109 * scale, btnH)
    StyleActionButton(sortBagBtn, "Trier")
    sortBagBtn.DoClick = function()
        local sortMenu = DermaMenu()
        sortMenu:AddOption("Par rareté", function()
            net.Start("ArkChest_SortItems")
            net.WriteString("bag")
            net.WriteString("rarity")
            net.SendToServer()
        end):SetIcon("icon16/star.png")
        sortMenu:AddOption("Par nom", function()
            net.Start("ArkChest_SortItems")
            net.WriteString("bag")
            net.WriteString("name")
            net.SendToServer()
        end):SetIcon("icon16/text_align_left.png")
        sortMenu:AddOption("Par type", function()
            net.Start("ArkChest_SortItems")
            net.WriteString("bag")
            net.WriteString("type")
            net.SendToServer()
        end):SetIcon("icon16/bricks.png")
        sortMenu:Open()
    end

    local depositAllBtn = vgui.Create("DButton", contentPnl)
    depositAllBtn:SetPos(239 * scale, btnY)
    depositAllBtn:SetSize(204 * scale, btnH)
    ArkChestUI.StyleButton(depositAllBtn, "Tout déposer  →", "wide")
    depositAllBtn.DoClick = function()
        ArkChestUI.Confirm("Tout déposer", "Déposer tous les objets de l'inventaire dans le coffre ?", "Tout déposer", function()
            net.Start("ArkChest_DepositAll")
            net.SendToServer()
            ArkChestUI.Play("transfer")
        end)
    end

    -- Regroupement : le client ne dit QUE de quel côté. Chaîne d'objet vide =
    -- « tout », c'est-à-dire fusionner les piles identiques puis tasser les
    -- trous. Le serveur recalcule et renvoie l'état ; rien n'est anticipé ici,
    -- donc un refus ne peut pas laisser l'affichage raconter autre chose.
    local function SendMergeAll(side)
        net.Start("ArkChest_MergeStacks")
            net.WriteString(side)
            net.WriteString("")
        net.SendToServer()
        ArkChestUI.Play("transfer")
    end

    local mergeBagBtn = vgui.Create("DButton", contentPnl)
    mergeBagBtn:SetPos(453 * scale, btnY)
    mergeBagBtn:SetSize(202 * scale, btnH)
    StyleActionButton(mergeBagBtn, "Regrouper tout")
    mergeBagBtn.DoClick = function()
        SendMergeAll("bag")
    end

    local sortChestBtn = vgui.Create("DButton", contentPnl)
    sortChestBtn:SetPos(1265 * scale, btnY)
    sortChestBtn:SetSize(109 * scale, btnH)
    StyleActionButton(sortChestBtn, "Trier")
    sortChestBtn.DoClick = function()
        local sortMenu = DermaMenu()
        sortMenu:AddOption("Par rareté", function()
            net.Start("ArkChest_SortItems")
            net.WriteString("chest")
            net.WriteString("rarity")
            net.SendToServer()
        end):SetIcon("icon16/star.png")
        sortMenu:AddOption("Par nom", function()
            net.Start("ArkChest_SortItems")
            net.WriteString("chest")
            net.WriteString("name")
            net.SendToServer()
        end):SetIcon("icon16/text_align_left.png")
        sortMenu:AddOption("Par type", function()
            net.Start("ArkChest_SortItems")
            net.WriteString("chest")
            net.WriteString("type")
            net.SendToServer()
        end):SetIcon("icon16/bricks.png")
        sortMenu:Open()
    end

    local withdrawAllBtn = vgui.Create("DButton", contentPnl)
    withdrawAllBtn:SetPos(1384 * scale, btnY)
    withdrawAllBtn:SetSize(204 * scale, btnH)
    ArkChestUI.StyleButton(withdrawAllBtn, "←  Tout retirer", "wide")
    withdrawAllBtn.DoClick = function()
        ArkChestUI.Confirm("Tout retirer", "Retirer tous les objets du coffre ?", "Tout retirer", function()
            net.Start("ArkChest_WithdrawAll")
            net.SendToServer()
            ArkChestUI.Play("transfer")
        end)
    end

    local mergeChestBtn = vgui.Create("DButton", contentPnl)
    mergeChestBtn:SetPos(1598 * scale, btnY)
    mergeChestBtn:SetSize(202 * scale, btnH)
    StyleActionButton(mergeChestBtn, "Regrouper tout")
    mergeChestBtn.DoClick = function()
        SendMergeAll("chest")
    end

    local closeX, closeY = 872 * scale, 1010 * scale
    local close = vgui.Create("DButton", frame)
    close:SetText("FERMER")
    close:SetSize(176 * scale, 42 * scale)
    close:SetPos(closeX, closeY)
    close:SetZPos(2)
    ArkChestUI.StyleButton(close, "FERMER", "wide")
    close.DoClick = function()
        ArkChestUI.Play("close")
        frame:Remove()
    end

    frame.OnRemove = function()
        net.Start("ArkChest_Close")
        net.SendToServer()
        ArkChests.Frame = nil
        ArkChests.LeftSlots = {}
        ArkChests.RightSlots = {}
        ArkChests.LeftSlotCount = 0
        ArkChests.RightSlotCount = 0
    end

    ArkChests.BuildGrids(contentPnl, scale)
    ArkChests.UpdateAllSlots()
    ArkChests.BuildActivite(contentPnl, scale)

    ArkChests.PlayerMoneyPnl = ArkChests.DrawMoney(contentPnl, 120 * scale, 933 * scale, LocalPlayer():GetNWInt("CharacterMoney", 0), "bag")
    ArkChests.ChestMoneyPnl = ArkChests.DrawMoney(contentPnl, 1265 * scale, 933 * scale, ArkChests.CurrentChestRyos or 0, "chest")

    ArkChestUI.Play("open")

    -- ManageStatus arrive souvent AVANT l'Open (net brut vs chunk BIGNET draine) :
    -- appliquer le statut bufferise maintenant que la frame existe.
    if ArkChests.PendingManageStatus and ArkChests._BuildManageBtn then
        ArkChests._BuildManageBtn(ArkChests.PendingManageStatus)
        ArkChests.PendingManageStatus = nil
    end
end

function ArkChests.BuildGrids(parent, scale)
    local sizeW, sizeH = 555 * scale, 653 * scale
    local gridY = 260 * scale
    local colWidth, rowHeight = 107 * scale, 110 * scale

    local leftScroll = vgui.Create("DScrollPanel", parent)
    leftScroll:SetPos(120 * scale, gridY)
    leftScroll:SetSize(sizeW, sizeH)
    ArkChestUI.StyleScroll(leftScroll)
    ArkChests.LeftScroll = leftScroll

    local leftGrid = vgui.Create("DGrid", leftScroll)
    leftGrid:SetCols(5)
    leftGrid:SetColWide(colWidth)
    leftGrid:SetRowHeight(rowHeight)
    ArkChests.LeftGridPanel = leftGrid

    local rightScroll = vgui.Create("DScrollPanel", parent)
    rightScroll:SetPos(1265 * scale, gridY)
    rightScroll:SetSize(sizeW, sizeH)
    ArkChestUI.StyleScroll(rightScroll)
    ArkChests.RightScroll = rightScroll

    local rightGrid = vgui.Create("DGrid", rightScroll)
    rightGrid:SetCols(5)
    rightGrid:SetColWide(colWidth)
    rightGrid:SetRowHeight(rowHeight)
    ArkChests.RightGridPanel = rightGrid

    ArkChests.EnsureSlots("bag", 30, scale)
    ArkChests.EnsureSlots("chest", 30, scale)
end

function ArkChests.EnsureSlots(side, count, scale)
    if not scale then
        local sw, sh = ArkChests.Frame:GetSize()
        scale = math.min(sw / 1920, sh / 1080)
    end

    local grid = (side == "bag") and ArkChests.LeftGridPanel or ArkChests.RightGridPanel
    local slots = (side == "bag") and ArkChests.LeftSlots or ArkChests.RightSlots
    local currentCount = (side == "bag") and ArkChests.LeftSlotCount or ArkChests.RightSlotCount

    if not IsValid(grid) then return end

    for i = currentCount + 1, count do
        local slot = vgui.Create("ArkChestSlot", grid)
        slot:SetSize(99 * scale, 102 * scale)
        slot:SetSide(side)
        slot:SetSlotID(i)
        slot:SetItem(nil, 0)
        grid:AddItem(slot)
        slots[i] = slot
    end

    if side == "bag" then
        ArkChests.LeftSlotCount = math.max(currentCount, count)
    else
        ArkChests.RightSlotCount = math.max(currentCount, count)
    end

    local colWidth = 107 * scale
    local rowHeight = 110 * scale
    local sizeW = 535 * scale
    local totalSlots = (side == "bag") and ArkChests.LeftSlotCount or ArkChests.RightSlotCount
    grid:SetSize(sizeW, math.ceil(totalSlots / 5) * rowHeight)
end

function ArkChests.UpdateAllSlots()
    if not IsValid(ArkChests.Frame) then return end

    local bagSearchLower = string.lower(ArkChests.BagSearchText or "")
    local chestSearchLower = string.lower(ArkChests.ChestSearchText or "")
    local hasBagSearch = bagSearchLower ~= ""
    local hasChestSearch = chestSearchLower ~= ""

    local bagData = {}
    if ArkInventory and ArkInventory.GetClientInventory then
        local clientInv = ArkInventory.GetClientInventory()
        if clientInv then bagData = clientInv.bag or {} end
    end

    local maxBagSlot = 0
    for k, _ in pairs(bagData) do
        local n = tonumber(k)
        if n and n > maxBagSlot then maxBagSlot = n end
    end
    local neededBag = math.max(maxBagSlot + 10, 30)
    ArkChests.EnsureSlots("bag", neededBag)

    -- ── LE FILTRE MASQUE, IL NE DETRUIT PAS ─────────────────────────────
    --
    --  `DGrid:Clear()` ne vide pas une liste : il appelle `Remove()` sur chacun
    --  de ses enfants. Les cases etaient donc DETRUITES a la premiere lettre
    --  tapee, et `LeftSlots` ne gardait que des references mortes. La
    --  grille se vidait entierement, et effacer la recherche ne ramenait rien :
    --  `EnsureSlots` ne recree que les cases AU-DESSUS du compteur, et le
    --  compteur n'avait pas bouge.
    --
    --  On masque a la place. `DGrid:PerformLayout` saute deja les enfants
    --  invisibles et recalcule sa hauteur sur les seuls visibles : le tassement
    --  des cases filtrees est gratuit, et les panneaux survivent — donc le
    --  glisser-deposer aussi.
    for i = 1, ArkChests.LeftSlotCount do
        local slot = ArkChests.LeftSlots[i]
        if IsValid(slot) then
            local data = bagData[i]
            local id = data and data.item
            if id == "" then id = nil end
            if id then slot:SetItem(id, data.qty or 1) else slot:SetItem(nil, 0) end

            local montrer = true
            if hasBagSearch then
                if id then
                    local cfg = ArkItemConfig and ArkItemConfig[id]
                    local nom = (cfg and cfg.name) or id
                    montrer = string.find(string.lower(nom), bagSearchLower, 1, true) ~= nil
                else
                    -- Une case vide n'est pas un resultat de recherche.
                    montrer = false
                end
            end
            if slot:IsVisible() ~= montrer then slot:SetVisible(montrer) end
        end
    end
    if IsValid(ArkChests.LeftGridPanel) then ArkChests.LeftGridPanel:InvalidateLayout(true) end


    local chestData = ArkChests.CurrentChestData or {}
    local maxChestSlot = 0
    for k, _ in pairs(chestData) do
        local n = tonumber(k)
        if n and n > maxChestSlot then maxChestSlot = n end
    end
    -- Un compte de banque montre ses cases, ni plus ni moins — sauf des objets
    -- restes au-dela (cases reduites depuis au panel), qu'on doit pouvoir sortir.
    local casesCompte = ArkChests.CurrentChestCases
    local neededChest = casesCompte and math.max(casesCompte, maxChestSlot) or math.max(maxChestSlot + 10, 30)
    ArkChests.EnsureSlots("chest", neededChest)

    -- ── LE FILTRE MASQUE, IL NE DETRUIT PAS ─────────────────────────────
    --
    --  `DGrid:Clear()` ne vide pas une liste : il appelle `Remove()` sur chacun
    --  de ses enfants. Les cases etaient donc DETRUITES a la premiere lettre
    --  tapee, et `RightSlots` ne gardait que des references mortes. La
    --  grille se vidait entierement, et effacer la recherche ne ramenait rien :
    --  `EnsureSlots` ne recree que les cases AU-DESSUS du compteur, et le
    --  compteur n'avait pas bouge.
    --
    --  On masque a la place. `DGrid:PerformLayout` saute deja les enfants
    --  invisibles et recalcule sa hauteur sur les seuls visibles : le tassement
    --  des cases filtrees est gratuit, et les panneaux survivent — donc le
    --  glisser-deposer aussi.
    for i = 1, ArkChests.RightSlotCount do
        local slot = ArkChests.RightSlots[i]
        if IsValid(slot) then
            local data = chestData[i]
            local id = data and data.item
            if id == "" then id = nil end
            if id then slot:SetItem(id, data.qty or 1) else slot:SetItem(nil, 0) end

            local montrer = true
            if hasChestSearch then
                if id then
                    local cfg = ArkItemConfig and ArkItemConfig[id]
                    local nom = (cfg and cfg.name) or id
                    montrer = string.find(string.lower(nom), chestSearchLower, 1, true) ~= nil
                else
                    -- Une case vide n'est pas un resultat de recherche.
                    montrer = false
                end
            end
            if slot:IsVisible() ~= montrer then slot:SetVisible(montrer) end
        end
    end
    if IsValid(ArkChests.RightGridPanel) then ArkChests.RightGridPanel:InvalidateLayout(true) end


    if IsValid(ArkChests.CapacityLabel) then
        local usedSlots = 0
        for _, data in pairs(chestData) do
            if data and data.item and data.item ~= "" then
                usedSlots = usedSlots + 1
            end
        end
        ArkChests.CapacityLabel:SetText(usedSlots .. " / " .. (casesCompte or ArkChests.RightSlotCount) .. " emplacements")
        ArkChests.CapacityLabel:SizeToContents()
    end

    if IsValid(ArkChests.BagCapacityLabel) then
        local usedSlots = 0
        for _, data in pairs(bagData) do
            if data and data.item and data.item ~= "" then usedSlots = usedSlots + 1 end
        end
        ArkChests.BagCapacityLabel:SetText(usedSlots .. " / " .. ArkChests.LeftSlotCount .. " emplacements")
        ArkChests.BagCapacityLabel:SizeToContents()
    end
end

function ArkChests.RefreshUI()
    if not IsValid(ArkChests.Frame) then return end
    ArkChests.UpdateAllSlots()
    ArkChests.UpdateMoneyPanels()
end

function ArkChests.UpdateMoneyPanels()
    if not IsValid(ArkChests.Frame) or not IsValid(ArkChests.Content) then return end

    local sw, sh = ArkChests.Frame:GetSize()
    local scale = math.min(sw / 1920, sh / 1080)

    if IsValid(ArkChests.PlayerMoneyPnl) then ArkChests.PlayerMoneyPnl:Remove() end
    ArkChests.PlayerMoneyPnl = ArkChests.DrawMoney(ArkChests.Content, 120 * scale, 933 * scale, LocalPlayer():GetNWInt("CharacterMoney", 0), "bag")

    if IsValid(ArkChests.ChestMoneyPnl) then ArkChests.ChestMoneyPnl:Remove() end
    ArkChests.ChestMoneyPnl = ArkChests.DrawMoney(ArkChests.Content, 1265 * scale, 933 * scale, ArkChests.CurrentChestRyos or 0, "chest")
end

function ArkChests.DrawMoney(parent, x, y, amount, side)
    local sw, sh = ArkChests.Frame:GetSize()
    local scale = math.min(sw / 1920, sh / 1080)

    local panel = vgui.Create("DButton", parent)
    panel:SetPos(x, y)
    panel:SetSize(535 * scale, 50 * scale)
    panel:SetText("")

    local matMoney = ArkChestUI.Materials.money

    panel._hov = 0
    panel.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
        surface.SetDrawColor(45, 46, 44, 220)
        surface.DrawRect(0, 0, w, S(1))

        local iconSize = h * 0.72
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matMoney)
        surface.DrawTexturedRect(0, (h - iconSize) / 2, iconSize, iconSize)

        draw.SimpleText(string.Comma(amount) .. " Ryos", F_TXT, iconSize + S(10), h / 2,
            Mix(sc2, COL_TEXTE, COL_OR, self._hov), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local action = side == "bag" and "Déposer des Ryos  →" or "←  Retirer des Ryos"
        draw.SimpleText(action, "ArkChest_Small", w, h / 2,
            Mix(sc1, COL_DIM, COL_OR, self._hov), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    panel.DoClick = function()
        local title = (side == "bag") and "Déposer des Ryos" or "Retirer des Ryos"
        local max = (side == "bag") and LocalPlayer():GetNWInt("CharacterMoney", 0) or amount

        if max <= 0 then return end

        ArkChestUI.Prompt(title, "Montant à transférer — maximum : " .. string.Comma(max) .. " Ryos.", tostring(max), function(amt)
            net.Start("ArkChest_TransferMoney")
                net.WriteBool(side == "bag")
                net.WriteInt(amt, 32)
            net.SendToServer()
        end, max)
    end

    return panel
end

net.Receive("ArkChest_Rename", function()
    local name = net.ReadString()
    if IsValid(ArkChests.RightTitle) then
        ArkChests.RightTitle:SetText(string.upper(name))
        ArkChests.RightTitle:SizeToContents()
    end
end)

-- Construction du bouton GÉRER, appelee par le receiver OU en fin d'OpenUI si le
-- statut est arrive AVANT l'ouverture de la frame (ManageStatus part en net brut
-- la meme frame que l'Open, qui lui est draine par ARK_BIGNET au tick suivant —
-- sans buffer, le bouton gestion serait silencieusement perdu).
ArkChests._BuildManageBtn = function(dbId)
    if not IsValid(ArkChests.Frame) or not IsValid(ArkChests.Content) then return end

    local sw, sh = ScrW(), ScrH()
    local scale = math.min(sw / 1920, sh / 1080)
    local titleY = 68 * scale

    if IsValid(ArkChests._ManageBtn) then ArkChests._ManageBtn:Remove() end

    local manageBtn = vgui.Create("DButton", ArkChests.Content)
    ArkChests._ManageBtn = manageBtn
    manageBtn:SetText("GÉRER")
    manageBtn:SetSize(90 * scale, 30 * scale)
    manageBtn:SetPos(1745 * scale, titleY + 42 * scale)
    StyleNavButton(manageBtn, false)

    manageBtn.DoClick = function()
        if not ArkChestsV2 or not ArkChestsV2.BuildInlineManagement then return end
        if IsValid(ArkChests._V2Frame) then ArkChests._V2Frame:Remove() end

        local f = vgui.Create("DFrame")
        ArkChests._V2Frame = f
        f:SetSize(1020 * scale, 720 * scale)
        f:Center()
        f:SetTitle("")
        f:ShowCloseButton(false)
        f:SetDraggable(true)
        f:MakePopup()
        f.Paint = function(self, w, h)
            ArkChestUI.DrawMaterial(ArkChestUI.Materials.popup, 0, 0, w, h, 255)
            surface.SetDrawColor(8, 11, 13, 247)
            surface.DrawRect(S(8), S(8), w - S(16), h - S(16))
            surface.SetDrawColor(COL_OR)
            surface.DrawRect(S(20), 0, S(64), S(3))
            draw.SimpleText("Gestion du coffre", F_TITRE, S(20), S(32), COL_TEXTE, TEXT_ALIGN_LEFT)
        end

        local closeBtn = vgui.Create("DButton", f)
        closeBtn:SetText("")
        closeBtn:SetSize(S(30), S(30))
        closeBtn:SetPos(f:GetWide() - S(40), S(14))
        closeBtn._hov = 0
        closeBtn.Paint = function(self, w, h)
            self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
            ArkChestUI.DrawMaterial(ArkChestUI.Materials.exit, 0, 0, w, h, 190 + 65 * self._hov)
        end
        closeBtn.DoClick = function() ArkChestUI.Play("close") f:Remove() end

        local inner = vgui.Create("DPanel", f)
        inner:Dock(FILL)
        inner:DockMargin(S(6), S(56), S(6), S(6))
        inner.Paint = function() end

        ArkChestsV2.BuildInlineManagement(inner, dbId, "Coffre")
    end
end

net.Receive("ArkChestV2_ManageStatus", function()
    local dbId   = net.ReadUInt(32)
    local canMng = net.ReadBool()
    if not canMng then return end

    if not IsValid(ArkChests.Frame) or not IsValid(ArkChests.Content) then
        -- Frame pas encore ouverte (Open BIGNET draine au tick suivant) :
        -- bufferiser, OpenUI l'appliquera.
        ArkChests.PendingManageStatus = dbId
        return
    end

    ArkChests._BuildManageBtn(dbId)
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- PLUSIEURS JOUEURS DANS LE MEME COFFRE : qui est la, qui bouge quoi
-- ═══════════════════════════════════════════════════════════════════════════
--
-- La colonne centrale (reservee a la fiche d'objet au survol) porte, en bas,
-- la liste des autres joueurs qui ont ce coffre ouvert et les derniers gestes
-- faits par eux. Chaque joueur a sa couleur ; les cases qu'il vient de toucher
-- s'eclairent de cette couleur. Tout est prepare a l'arrivee du message : le
-- Paint ne fait que dessiner (OPTIMISATION.md, zero allocation par image).

local FIL_MAX     = 5      -- lignes gardees
local FIL_VIE     = 14     -- secondes avant disparition
local FIL_FONDU   = 4      -- dernieres secondes en fondu
local COL_DANGER  = Color(226, 84, 84)
local PALETTE = {
    Color(86, 152, 230), Color(76, 189, 118), Color(232, 168, 72),
    Color(150, 120, 235), Color(226, 120, 160), Color(80, 200, 200),
}

local function CouleurDe(idx)
    return PALETTE[(math.floor(tonumber(idx) or 0) % #PALETTE) + 1]
end

-- Le nom que CE client connait du joueur. Jamais le pseudo Steam : a defaut
-- de nom de personnage, « Quelqu'un ».
local function NomDe(idx)
    local p = Entity(math.floor(tonumber(idx) or 0))
    if IsValid(p) and p:IsPlayer() then
        if p == LocalPlayer() then return "Vous" end
        local n = p:GetNWString("CharacterName", "")
        if n ~= "" then return n end
    end
    return "Quelqu'un"
end

local function NomObjet(id)
    local cfg = ArkItemConfig and ArkItemConfig[id]
    return (cfg and cfg.name) or id
end

local function Couper(texte, police, largeur)
    surface.SetFont(police)
    if surface.GetTextSize(texte) <= largeur then return texte end
    local out = texte
    while #out > 1 do
        out = string.sub(out, 1, #out - 1)
        if surface.GetTextSize(out .. "...") <= largeur then return out .. "..." end
    end
    return texte
end

local function Largeur()
    local p = ArkChests.ActivitePnl
    return IsValid(p) and (p:GetWide() - S(28)) or S(400)
end

function ArkChests.AjouterFil(texte, col)
    ArkChests.Fil = ArkChests.Fil or {}
    table.insert(ArkChests.Fil, 1, {
        texte = Couper(texte, "ArkChest_Small", Largeur()),
        col = col or COL_MUET,
        t = CurTime(),
    })
    for i = #ArkChests.Fil, FIL_MAX + 1, -1 do ArkChests.Fil[i] = nil end
end

function ArkChests.MajPresence()
    local autres, moi = {}, LocalPlayer():EntIndex()
    for _, idx in ipairs(ArkChests.Presents or {}) do
        if tonumber(idx) ~= moi then autres[#autres + 1] = tonumber(idx) end
    end
    ArkChests._Autres = autres

    if #autres == 0 then
        ArkChests._PresenceTexte = nil
        return
    end
    local noms = {}
    for i, idx in ipairs(autres) do noms[i] = NomDe(idx) end
    ArkChests._PresenceTexte = Couper(table.concat(noms, ", "), "ArkChest_Text", Largeur() - S(24))
    ArkChests._PresenceCol = CouleurDe(autres[1])
end

--- Un autre joueur (ou un systeme : drapeaux, amende...) vient de changer le
--- coffre. `a` = { qui, sys, cases, objets = {{id, d}}, ryos }.
function ArkChests.Activite(a)
    local col = a.qui ~= 0 and CouleurDe(a.qui) or COL_OR
    local qui = a.qui ~= 0 and NomDe(a.qui) or ((a.sys ~= "" and a.sys) or "Le coffre")

    -- Les cases touchees s'eclairent de la couleur de celui qui a agi.
    for _, s in ipairs(a.cases or {}) do
        local slot = ArkChests.RightSlots and ArkChests.RightSlots[s]
        if IsValid(slot) and slot.Flasher then slot:Flasher(col) end
    end

    local pris, poses = 0, 0
    for _, o in ipairs(a.objets or {}) do
        if o.d < 0 then pris = pris + 1 else poses = poses + 1 end
    end

    local quoi
    local o1 = a.objets and a.objets[1]
    local reste = math.max(0, #(a.objets or {}) - 1)
    local suite = reste > 0 and (" et " .. reste .. " autre(s)") or ""
    if o1 and poses == 0 then
        quoi = "a pris " .. NomObjet(o1.id) .. " x" .. math.abs(o1.d) .. suite
    elseif o1 and pris == 0 then
        quoi = "a déposé " .. NomObjet(o1.id) .. " x" .. o1.d .. suite
    elseif o1 then
        quoi = "a modifié le coffre"
    elseif #(a.cases or {}) > 0 then
        quoi = "a réorganisé le coffre"
    end

    local ryos = tonumber(a.ryos) or 0
    if ryos ~= 0 then
        local r = string.Comma(math.abs(ryos)) .. " Ryos"
        if quoi then
            quoi = quoi .. " · " .. (ryos > 0 and "+" or "-") .. r
        else
            quoi = (ryos > 0 and "a déposé " or "a retiré ") .. r
        end
    end
    if not quoi then return end

    ArkChests.AjouterFil(qui .. " " .. quoi, col)
end

--- Un geste de CE joueur vient d'etre refuse : on dit pourquoi.
function ArkChests.Refus(code, qui, solde)
    if code == 1 then
        ArkChests.AjouterFil("Trop tard : " .. NomDe(qui) .. " vient de modifier cette case.", COL_DANGER)
    elseif code == 2 then
        ArkChests.AjouterFil("Il ne reste que " .. string.Comma(math.floor(solde or 0)) .. " Ryos dans le coffre.", COL_DANGER)
    end
    if ArkChestUI then ArkChestUI.Play("error") end
end

function ArkChests.BuildActivite(parent, scale)
    local pnl = vgui.Create("DPanel", parent)
    pnl:SetPos(735 * scale, 790 * scale)
    pnl:SetSize(450 * scale, 200 * scale)
    pnl:SetMouseInputEnabled(false)
    ArkChests.ActivitePnl = pnl

    pnl.Think = function()
        local fil = ArkChests.Fil
        if not fil then return end
        local maintenant = CurTime()
        for i = #fil, 1, -1 do
            if maintenant - fil[i].t > FIL_VIE then table.remove(fil, i) end
        end
    end

    pnl.Paint = function(_, w, h)
        local fil = ArkChests.Fil
        local presence = ArkChests._PresenceTexte
        if not fil or (not presence and #fil == 0) then return end

        local pad = S(14)
        local y = h - pad
        local ligne = S(24)
        local maintenant = CurTime()

        -- Le fil, du plus recent (en bas) au plus ancien (au-dessus).
        for i = 1, #fil do
            local e = fil[i]
            local age = maintenant - e.t
            local a = age > (FIL_VIE - FIL_FONDU) and math.Clamp((FIL_VIE - age) / FIL_FONDU, 0, 1) or 1
            RNDX.Draw(S(4), pad, y - ligne * 0.5 - S(4), S(8), S(8), Alpha(sc1, e.col, 255 * a))
            draw.SimpleText(e.texte, "ArkChest_Small", pad + S(16), y - ligne * 0.5,
                Alpha(sc2, COL_TEXTE, 235 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            y = y - ligne
        end

        if presence then
            y = y - S(6)
            draw.SimpleText(presence, "ArkChest_Text", pad + S(16), y - ligne * 0.5,
                COL_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            RNDX.Draw(S(5), pad, y - ligne * 0.5 - S(5), S(10), S(10), ArkChests._PresenceCol or COL_OR)
            y = y - ligne
            draw.SimpleText("AUSSI DANS CE COFFRE", "ArkChest_Small", pad, y - ligne * 0.4,
                COL_MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    ArkChests.MajPresence()
end
-- ---------------------------------------------------------------
-- Panneau staff "Gestion Coffres" RETIRE (contrat ArkVault 7.2, dernier point).
--
-- POURQUOI : il etait deja mort en moteur legacy, celui qui tourne en
-- production. ARK_STAFF.Menu.Open() (ark_staff/lua/ark_menu/cl_staffmenu.lua:2477)
-- REPOSE ARK_STAFF.Menu.Categories["Gestion Coffres"] a CHAQUE ouverture du
-- menu staff et ne lit la table qu'ensuite (ligne 2860) : la version que ce
-- fichier enregistrait par InitPostEntity + timer.Simple(0) etait ecrasee
-- avant tout affichage. Le panneau reellement montre est
-- ARK_CHEST_STAFF.CreatePanel (ark_staff/lua/ark_menu/cl_chest_staff.lua).
-- Il portait en plus le bug keepContent latent (l'option de conservation lue
-- hors du message qui la porte), traite cote vault dans cl_vault_manage.lua.
--
-- Les recepteurs retires avec lui ne manquent a personne :
--   * ARK_BIGNET.Receive("ARK_STAFF_SendChestList", ..., "chest_menu") : BIGNET
--     range les handlers par id (!_ark_bignet.lua:260, handlers[msg][id]), donc
--     celui de cl_chest_staff.lua:746 ("chest_staff") vit dans un autre slot et
--     n'etait ni ecrase ni dependant de celui-ci.
--   * net.Receive ARK_STAFF_RelocateChestResponse / ARK_STAFF_DeleteChestResponse :
--     cl_chest_staff.lua:820-838 les re-enregistre a chaque ouverture de son
--     panneau (net.Receive n'a qu'un seul slot, la derniere pose gagne), et le
--     serveur ne les emet qu'en reponse a une requete du client (sv_chest_staff.lua
--     repond au demandeur, jamais en diffusion) : aucun chemin ne les atteignait.
--
-- Le fichier, lui, RESTE charge en moteur legacy (ark_inventory_init.lua, bloc
-- LegacyChestFiles) : ce qui precede est le menu coffre JOUEUR, en production.
-- Il n'est PAS dans VaultChestFiles : au passage en moteur vault il disparait
-- entierement, et ark_staff/lua/ark_menu/cl_chest_staff.lua:367-373 redevient le
-- seul appelant vivant de ArkChestsV2.BuildInlineManagement -- alias pose par
-- cl_vault_manage.lua:1887 sur ArkVault.BuildInlineManagement, meme signature
-- (parent, chestId, label) -> panel|nil, le Dock(FILL) du retour reste valide.
-- ---------------------------------------------------------------

