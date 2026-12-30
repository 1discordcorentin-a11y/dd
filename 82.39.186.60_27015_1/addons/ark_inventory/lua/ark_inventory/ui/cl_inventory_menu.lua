-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_inventory_menu.lua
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

-- Charte ARK_UI. RNDX directement : ark_ui se charge après cet addon, donc la
-- globale n'existe pas au moment où ce fichier est lu.
-- Les polices, elles, ne sont PAS celles d'ark_ui : cet écran garde ses
-- ArkInventory_*, que l'hôtel de vente et les cases du sac citent partout, et
-- les crée à sa propre échelle (CreateScaledFonts, sur ArkInventoryUI.Scale
-- comme toute sa géométrie). Seules leurs familles et leurs tailles passent à
-- la charte.
-- Le décor de cet écran est fait d'images (fond, boutons, cadre du personnage) :
-- c'est son identité, on n'y touche pas. Seuls les textes et les encadrés
-- dessinés à la main passent à la charte.
local RNDX = include("rndx.lua")
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local COL_TEXTE  = Color(232, 238, 246)
local COL_MUET   = Color(146, 160, 181)
local COL_DIM    = Color(97, 110, 131)
local COL_OR     = Color(232, 168, 72)
local COL_SUCCES = Color(76, 189, 118)
local COL_FOND   = Color(19, 24, 33)
local COL_CARTE  = Color(26, 33, 45)
local COL_CARTE2 = Color(34, 43, 58)
local COL_BORD_C = Color(60, 75, 99)

-- couleurs de travail : aucun Paint n'alloue (OPTIMISATION.md)
local sc1, sc2 = Color(0, 0, 0), Color(0, 0, 0)
-- t est borné : Lerp(FrameTime() * 14, ...) dépasse 1 sous 14 fps, et les
-- canaux partiraient au-dessus de 255.
local function Mix(sc, a, b, t)
    t = math.Clamp(t, 0, 1)
    sc.r = a.r + (b.r - a.r) * t
    sc.g = a.g + (b.g - a.g) * t
    sc.b = a.b + (b.b - a.b) * t
    sc.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc
end
local function Alpha(sc, col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, math.Clamp(a, 0, 255)
    return sc
end

-- Coupe au caractère, pas à l'octet : « Pénétration » compte 11 caractères pour
-- 12 octets, et une coupe brute laisserait un demi-accent illisible.
local function TronquerTexte(texte, font, largeurMax)
    surface.SetFont(font)
    if surface.GetTextSize(texte) <= largeurMax then return texte end

    local chars = {}
    for c in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
        chars[#chars + 1] = c
    end

    for n = #chars - 1, 1, -1 do
        local essai = table.concat(chars, "", 1, n) .. "…"
        if surface.GetTextSize(essai) <= largeurMax then return essai end
    end

    return texte
end

local frame
ArkInventory.LastSelectedItem = nil
ArkInventory.AutoSelectedOnce = false
ArkInventory.CurrentView = "inventory"
ArkInventory.SearchText = ""
ArkInventory.SelectedCategory = "all"
ArkInventory.BagScrollPos = 0
ArkInventory.EquipmentView = "equipement"

ArkInventory.ShowEquipStatsOverlay = false

ArkInventoryUI = {}
ArkInventoryUI.Scale = 1
ArkInventoryUI.DIMENSIONS = {
    BACKGROUND = { w = 1920, h = 1080 }
}

local ARK_INV_CHAR_FRAME = { x = 1179, y = 293, w = 350, h = 650 }

ArkInventoryUI.PATHS = {
    BACKGROUND = "ark_inventairev2/ark_background.png",
    INVENTAIRE = "ark_inventairev2/ark_inventaire.png",
    NATURE_CHAKRA = "ark_inventairev2/ark_naturechakra.png",
    CLASSES = "ark_inventairev2/ark_classes.png",
    JUTSU_CLAN = "ark_inventairev2/ark_jutsuclan.png",
    ART_DE_COMBAT = "ark_inventairev2/ark_artdecombat.png",
    KG = "ark_inventairev2/ark_kg.png",
    ETOILE = "ark_inventairev2/ark_etoile.png",
    PERSONNAGE = "ark_inventairev2/ark_personnage.png"
}

function ArkInventoryUI.CalcPos(pos)
    local sx = ScrW() / 1920
    local sy = ScrH() / 1080
    return pos.x * sx, pos.y * sy
end

function ArkInventoryUI.CalcSize(size)
    local sx = ScrW() / 1920
    local sy = ScrH() / 1080
    return size.w * sx, size.h * sy
end

function ArkInventory.CanAccessClassesTab()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    local g = ply:GetNWString("CharacterGrade", "genin")
    if g == "" then g = "genin" end
    return g ~= "genin"
end

local function FindFirstBagItem(inv)
    local firstIdx, firstItem
    for k, v in pairs(inv.bag or {}) do
        if isnumber(k) and v and v.item then
            if not firstIdx or k < firstIdx then
                firstIdx, firstItem = k, v.item
            end
        end
    end
    return firstItem
end

local STAT_LABEL_FR = {
    COOLDOWN_REDUCTION     = "Réduction de cooldown",
    CRIT_DAMAGE_PERCENT    = "Dégâts critiques",
    CRIT_CHANCE            = "Chance de critique",
    VITALITY               = "Vitalité",
    CHAKRA                 = "Chakra max",
    SPEED                  = "Vitesse",
    CHAKRA_POWER           = "Résistance aux jutsu",
    ARMOR                  = "Armure",
    TENACITY               = "Ténacité",
    LIFESTEAL              = "Vol de vie (phys. & jutsu)",
    ALLY_HEALING           = "Soins prodigués (alliés)",
    ARMOR_PENETRATION      = "Pénétration armure / résist. physique",
    JUTSU_PENETRATION      = "Pénétration résistance jutsu",
    DODGE_CHANCE           = "Esquive (CombatDamage)",
    DODGE_PRECISION        = "Précision (contre l’esquive adverse)",
    EXECUTION_DAMAGE       = "Exécution (cible ≤ 25 % PV max)",
    PASSIVE_HP_REGEN       = "Régén. PV passive (% max / 5 s)",
    PASSIVE_CHAKRA_REGEN   = "Régén. chakra passive (% max / 5 s)",
    CRIT_SUPPRESS          = "Résistance aux critiques reçus",
    COOLDOWN_RESET_CHANCE  = "Chance reset cooldown (jutsu)",
    CAST_SPEED             = "Vitesse d’incantation (mudras)",
    SLOW_RESIST            = "Résistance au ralentissement",
    CHAKRA_EFFICIENCY      = "Efficacité de chakra (coût réduit)",
    DAMAGE_AMP             = "Dégâts offensifs (phys. & jutsu)",
    BLEED_AMP              = "Puissance du saignement",
    SWORD_DAMAGE           = "Dégâts de lame",

    NATURE_DMG_KATON       = "Dégâts Katon",
    NATURE_DMG_SUITON      = "Dégâts Suiton",
    NATURE_DMG_DOTON       = "Dégâts Doton",
    NATURE_DMG_RAITON      = "Dégâts Raiton",
    NATURE_DMG_FUTON       = "Dégâts Futon",
    NATURE_RES_KATON       = "Résistance Katon",
    NATURE_RES_SUITON      = "Résistance Suiton",
    NATURE_RES_DOTON       = "Résistance Doton",
    NATURE_RES_RAITON      = "Résistance Raiton",
    NATURE_RES_FUTON       = "Résistance Futon",

    -- Portées par des objets mais absentes de la feuille de personnage : sans
    -- libellé, la fiche d'objet retomberait sur la clé brute (« MAX_WEIGHT »).
    MAX_WEIGHT             = "Charge maximale",
    CRIT_DAMAGE            = "Dégâts critiques (plat)",
    CC_IMMUNITY            = "Immunité aux contrôles",
}

local STAT_SORT_ORDER = {
    COOLDOWN_REDUCTION     = 1,
    CRIT_DAMAGE_PERCENT    = 2,
    CRIT_CHANCE            = 3,
    LIFESTEAL              = 4,
    ALLY_HEALING           = 5,
    ARMOR_PENETRATION      = 6,
    JUTSU_PENETRATION      = 7,
    DODGE_CHANCE           = 8,
    DODGE_PRECISION        = 9,
    EXECUTION_DAMAGE       = 10,
    PASSIVE_HP_REGEN       = 11,
    PASSIVE_CHAKRA_REGEN   = 12,
    CRIT_SUPPRESS          = 13,
    COOLDOWN_RESET_CHANCE  = 14,
    CAST_SPEED             = 15,
    SLOW_RESIST            = 16,
    CHAKRA_EFFICIENCY      = 17,
    DAMAGE_AMP             = 18,
    BLEED_AMP              = 19,
    -- Colle au DAMAGE_AMP : les deux repondent a « je tape plus fort », et la
    -- fiche doit les montrer cote a cote pour qu'on voie ce qui les separe.
    SWORD_DAMAGE           = 19.5,
    VITALITY               = 20,
    CHAKRA                 = 21,
    SPEED                  = 22,
    CHAKRA_POWER           = 23,
    ARMOR                  = 24,
    TENACITY               = 25,

    NATURE_DMG_KATON       = 26,
    NATURE_DMG_SUITON      = 27,
    NATURE_DMG_DOTON       = 28,
    NATURE_DMG_RAITON      = 29,
    NATURE_DMG_FUTON       = 30,
    NATURE_RES_KATON       = 31,
    NATURE_RES_SUITON      = 32,
    NATURE_RES_DOTON       = 33,
    NATURE_RES_RAITON      = 34,
    NATURE_RES_FUTON       = 35,
}

local function ArkInv_GetEquipStatValue(itemID, stat, baseVal)
    if ARK_EQ and ARK_EQ.Values then
        local k = "equip_" .. itemID .. "_" .. stat .. "_lv1"
        local o = ARK_EQ.Values[k]
        if o ~= nil then return tonumber(o) or baseVal end
    end
    return baseVal
end

function ArkInventory.AggregateEquippedItemStats(inv)
    local totals = {}

    local function addItem(itemID)
        if not itemID or itemID == "" then return end
        local cfg = ArkItemConfig and ArkItemConfig[itemID]
        if not cfg or not cfg.stats then return end

        for stat, value in pairs(cfg.stats) do
            if stat == "CC_IMMUNITY" then continue end
            if type(value) ~= "number" then continue end

            local v = ArkInv_GetEquipStatValue(itemID, stat, value)
            if stat == "CRIT_DAMAGE_PERCENT" then
                totals[stat] = (totals[stat] or 0) + v
            else
                totals[stat] = (totals[stat] or 0) + v
            end
        end
    end

    if inv.main and inv.main ~= "" then
        addItem(inv.main)
    end

    if inv.equipment then
        for _, itemID in pairs(inv.equipment) do
            if type(itemID) == "string" and itemID ~= "" then
                addItem(itemID)
            end
        end
    end

    return totals
end

-- Format signé (%+d) : une gemme de nature donne un malus sur la nature opposée,
-- et le panneau d'équilibrage autorise des overrides négatifs sur n'importe
-- quelle stat. Pour une valeur positive le rendu est inchangé ("+15").
local function ArkInv_FormatStatValue(stat, val)
    if stat == "PASSIVE_HP_REGEN" or stat == "PASSIVE_CHAKRA_REGEN" or stat == "COOLDOWN_RESET_CHANCE" then
        return string.format("%+.2f%%", tonumber(val) or 0)
    end
    if string.sub(stat, 1, 7) == "NATURE_" then
        return string.format("%+d%%", math.floor(val + 0.5))
    end
    if stat == "CRIT_DAMAGE_PERCENT" or stat == "COOLDOWN_REDUCTION" or stat == "TENACITY"
        or stat == "LIFESTEAL" or stat == "ALLY_HEALING"
        or stat == "ARMOR_PENETRATION" or stat == "JUTSU_PENETRATION"
        or stat == "DODGE_CHANCE" or stat == "DODGE_PRECISION"
        or stat == "EXECUTION_DAMAGE" or stat == "CRIT_SUPPRESS"
        or stat == "CAST_SPEED" or stat == "SLOW_RESIST" or stat == "CHAKRA_EFFICIENCY"
        or stat == "DAMAGE_AMP" or stat == "BLEED_AMP" then
        return string.format("%+d%%", math.floor(val + 0.5))
    end
    if stat == "CRIT_CHANCE" then
        return string.format("%+d%%", math.floor(val + 0.5))
    end
    return string.format("%+d", math.floor(val + 0.5))
end

-- Publication du vocabulaire des statistiques.
-- La fiche d'objet (cl_inventory_itemdetails.lua) lit ces quatre entrées au
-- lieu de recopier ses propres libellés : un objet survolé annonce donc
-- exactement les chiffres que la feuille de personnage additionnera, y compris
-- la surcharge d'équilibrage. Deux dictionnaires auraient fini par diverger.
ArkInventory.StatLabelFR       = STAT_LABEL_FR
ArkInventory.StatSortOrder     = STAT_SORT_ORDER
ArkInventory.GetEquipStatValue = ArkInv_GetEquipStatValue
ArkInventory.FormatStatValue   = ArkInv_FormatStatValue

-- Les noms de police restent : l'hôtel de vente, les cases du sac et cet écran
-- les citent partout. Seule leur définition passe aux familles de la charte
-- (Poppins pour le texte, Chinese Rocks pour les titres), aux tailles ArkUI_*.
local function CreateScaledFonts()
    local s = ArkInventoryUI.Scale
    surface.CreateFont("ArkInventory_Trebuchet24", {   -- texte courant
        font = "Poppins",
        size = math.max(1, math.floor(24 * s)),
        weight = 500,
        antialias = true,
        extended = true
    })
    surface.CreateFont("ArkInventory_Trebuchet18", {   -- legendes, listes
        font = "Poppins",
        size = math.max(1, math.floor(19 * s)),
        weight = 500,
        antialias = true,
        extended = true
    })
    surface.CreateFont("ArkInventory_Stats15", {       -- libelles de stats
        font = "Poppins",
        size = math.max(1, math.floor(16 * s)),
        weight = 500,
        antialias = true,
        extended = true
    })
    surface.CreateFont("ArkInventory_StatsTitle", {    -- = ArkUI_H2
        font = "Chinese Rocks Rg",
        size = math.max(1, math.floor(22 * s)),
        weight = 700,
        antialias = true,
        extended = true
    })
    surface.CreateFont("ArkInventory_StatsValue", {    -- chiffres de stats
        font = "Poppins",
        size = math.max(1, math.floor(16 * s)),
        weight = 700,
        antialias = true,
        extended = true
    })
    -- Libelles au-dessus des cases d'equipement : ils annoncent une piece
    -- d'armure, pas une legende de tableau. Chinese Rocks en capitales, comme le
    -- titre de l'ecran, au lieu d'un Poppins minuscule perdu sur le fond noir.
    surface.CreateFont("ArkInventory_SlotLabel", {
        font = "Chinese Rocks Rg",
        size = math.max(1, math.floor(26 * s)),
        weight = 500,
        antialias = true,
        extended = true
    })
    surface.CreateFont("ArkHDV_ChineseTitle", {        -- titre d'ecran
        font = "Chinese Rocks Rg",
        size = math.max(1, math.floor(38 * s)),
        weight = 500,
        antialias = true,
        extended = true
    })
end

function ArkInventory.OpenMenu()
    if not ARK_CLIENT_CONTEXT or not ARK_CLIENT_CONTEXT.AllowUI() then return end
    -- Ecran de production : les anciennes preferences de test ne le desactivent plus.
    if not ArkInventory.ViewMode and ARK_INV and ARK_INV.Ouvrir then
        ARK_INV.Ouvrir()
        return
    end

    if ARK_MENU and ARK_MENU:IsAnyOpen() then return end
    if IsValid(ArkInventory.frame) then return end

    surface.PlaySound("ark_ui/ark_nature/ark_intro.wav")

    ArkInventory.AutoSelectedOnce = false
    ArkInventory.ShowEquipStatsOverlay = false
    ArkInventory.LastSelectedItem = nil
    ArkInventory.CurrentView = "inventory"

    local sw, sh = ScrW(), ScrH()

    ArkInventoryUI.Scale = sh / 1080
    CreateScaledFonts()

    ArkInventory.frame = vgui.Create("DFrame")
    ArkInventory.frame:SetSize(sw, sh)
    ArkInventory.frame:Center()

    ArkInventory.frame:SetPaintShadow(false)
    ArkInventory.frame:SetPaintBorderEnabled(false)
    ArkInventory.frame:SetPaintBackgroundEnabled(false)
    if IsValid(ArkInventory.frame:GetChildren()[1]) then ArkInventory.frame:GetChildren()[1]:SetVisible(false) end

    ArkInventory.frame:SetTitle("")
    ArkInventory.frame:ShowCloseButton(false)
    ArkInventory.frame:SetDraggable(false)
    ArkInventory.frame:SetDeleteOnClose(true)
    ArkInventory.frame:MakePopup()
    ArkInventory.frame.Paint = function(self, w, h) end

    ArkInventory.frame.Think = function(self)
        if ArkInventory.CurrentView == "classes" and not ArkInventory.CanAccessClassesTab() then
            ArkInventory.CurrentView = "inventory"
            ArkInventory.RefreshUI()
        end
    end

    if ARK_MENU then
        if not ARK_MENU:Set(ArkInventory.frame) then
            if IsValid(ArkInventory.frame) then ArkInventory.frame:Remove() end
            ArkInventory.frame = nil
            return
        end
    end

    local bgMat = Material(ArkInventoryUI.PATHS.BACKGROUND, "smooth noclamp")
    ArkInventory.frame.BG = vgui.Create("DPanel", ArkInventory.frame)
    ArkInventory.frame.BG:Dock(FILL)
    ArkInventory.frame.BG:SetZPos(-10)
    ArkInventory.frame.BG.Paint = function(self, w, h)

        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, h)

        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(bgMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local etoileMat = Material(ArkInventoryUI.PATHS.ETOILE, "smooth noclamp")
    local etoileW, etoileH = ArkInventoryUI.CalcSize({ w = 277, h = 350 })
    local etoileX, etoileY = ArkInventoryUI.CalcPos({ x = 1633, y = -0.2 })

    local etoilePanel = vgui.Create("DPanel", ArkInventory.frame)
    etoilePanel:SetPos(etoileX, etoileY)
    etoilePanel:SetSize(etoileW, etoileH)
    etoilePanel:SetZPos(1000)
    etoilePanel:SetMouseInputEnabled(false)
    etoilePanel.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(etoileMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    ArkInventory.frame:DockPadding(0, 0, 0, 0)

    ArkInventory.frame.Content = vgui.Create("DPanel", ArkInventory.frame)
    ArkInventory.frame.Content:Dock(FILL)
    ArkInventory.frame.Content:SetZPos(0)
    ArkInventory.frame.Content.Paint = function() end

    -- LA BARRE DE NAVIGATION EST PARTIE AVEC LES ARBRES.
    --
    -- Elle servait a passer d'un onglet a l'autre : inventaire, nature, classe,
    -- clan, art de combat, kekkei genkai. Les six arbres ont leur propre ecran
    -- desormais, et il ne restait qu'un seul bouton — celui de l'inventaire, qui
    -- menait a l'ecran ou l'on se trouvait deja.
    --
    -- CE QUI RESTE CHARGE, ET POURQUOI : les fichiers de ces addons portent les
    -- receveurs reseau dont le menu Personnage vit, a commencer par
    -- Ark_SyncChakraFull, le plein-sync de tout le jeu. Retirer la barre ne
    -- retire donc rien d'autre que des boutons.
    --
    -- CurrentView reste a « inventory » : plus rien ne la change, et les gardes
    -- qui la comparent ailleurs sont simplement fausses.

    local hdvBtnW, hdvBtnH = ArkInventoryUI.CalcSize({ w = 280, h = 35 })
    local hdvBtnX, hdvBtnY = ArkInventoryUI.CalcPos({ x = 149, y = 288 })

    local hdvBtn = vgui.Create("DButton", ArkInventory.frame)
    hdvBtn:SetPos(hdvBtnX, hdvBtnY)
    hdvBtn:SetSize(hdvBtnW, hdvBtnH)
    hdvBtn:SetText("")
    hdvBtn:SetZPos(15)
    hdvBtn:SetCursor("hand")
    ArkInventory.hdvBtn = hdvBtn

    hdvBtn.hoverLerp = 0
    hdvBtn.Paint = function(self, w, h)
        self.hoverLerp = Lerp(FrameTime() * 14, self.hoverLerp, self:IsHovered() and 1 or 0)

        draw.SimpleText("Hôtel de vente", "ArkHDV_ChineseTitle", 0, h / 2,
            Mix(sc1, COL_TEXTE, COL_OR, self.hoverLerp), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    hdvBtn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        ArkInventory.CurrentView = "hdv"
        ArkInventory.RefreshUI()
    end

    if ArkInventory.ViewMode then
        ArkInventory.CurrentView = "inventory"
        -- La barre de navigation n'existe plus : il n'y a plus rien a masquer.
        hdvBtn:SetVisible(false)

        local info = ArkInventory.ViewInfo or {}
        local labelTxt = "Inventaire de " .. (info.name or "Inconnu")
        if info.charId and info.charId > 0 then
            labelTxt = labelTxt .. "  (Perso #" .. info.charId .. ")"
        end

        local canEdit = ArkInventory.ViewCanEdit == true

        -- L'ancienne place de la barre de navigation, retiree le 05/09 avec ses mesures.
        local titlePanel = vgui.Create("DPanel", ArkInventory.frame)
        titlePanel:SetPos(ArkInventoryUI.CalcPos({ x = 97, y = 85 }))
        titlePanel:SetSize(ArkInventoryUI.CalcSize({ w = 900, h = 66 }))
        titlePanel:SetZPos(3)
        titlePanel:SetMouseInputEnabled(false)
        titlePanel.Paint = function(self, w, h)
            draw.SimpleText(labelTxt, "ArkHDV_ChineseTitle", 0, h / 2,
                COL_OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(canEdit and "Édition staff (superadmin)" or "Lecture seule",
                "ArkInventory_Trebuchet18", 0, h - 2,
                COL_MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end

        if canEdit then
            local gbW, gbH = ArkInventoryUI.CalcSize({ w = 230, h = 42 })
            local gbX, gbY = ArkInventoryUI.CalcPos({ x = 97, y = 160 })

            local giveBtn = vgui.Create("DButton", ArkInventory.frame)
            giveBtn:SetPos(gbX, gbY)
            giveBtn:SetSize(gbW, gbH)
            giveBtn:SetText("")
            giveBtn:SetZPos(20)
            giveBtn:SetCursor("hand")
            giveBtn.hov = 0
            giveBtn.Paint = function(self, w, h)
                self.hov = Lerp(FrameTime() * 14, self.hov, self:IsHovered() and 1 or 0)
                RNDX.Draw(S(10), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, self.hov))
                -- le liseré vert reste au repos : c'est l'action « donner », le
                -- survol ne fait que le rallumer.
                RNDX.DrawOutlined(S(10), 0, 0, w, h,
                    Alpha(sc2, COL_SUCCES, 110 + 110 * self.hov), 1)
                draw.SimpleText("＋  Donner un item", "ArkInventory_Trebuchet24", w / 2, h / 2,
                    COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            giveBtn.DoClick = function()
                surface.PlaySound("ark_sound/ark_click.wav")
                if ArkInventory.OpenGiveItemPicker then
                    ArkInventory.OpenGiveItemPicker((ArkInventory.ViewInfo or {}).charId)
                end
            end
        end
    end

    ArkInventory.RefreshUI()

    ArkInventory.frame.OnKeyCodePressed = function(self, key)

        if key == KEY_ESCAPE then
            if ARK_MENU and ARK_MENU.Current == self then
                ARK_MENU.Current = nil
            end
            self:Remove()
        end
    end

    ArkInventory.frame.OnRemove = function()
        if ARK_MENU and ARK_MENU.Current == ArkInventory.frame then
            ARK_MENU.Current = nil
        end

        dragndrop.Clear()

        local wasViewMode = ArkInventory.ViewMode

        ArkInventory.frame = nil
        ArkInventory.LastSelectedItem = nil
        ArkInventory.AutoSelectedOnce = false
        ArkInventory.CurrentView = "inventory"

        if wasViewMode then
            if ArkInventory.ExitViewMode then ArkInventory.ExitViewMode() end
            return
        end

        timer.Simple(0, function()
            net.Start("ArkInventory_Close")
            net.SendToServer()
        end)
    end
end

hook.Add("OnPlayerVarChanged", "ArkInventory_RefreshOnVarChange", function(ply, var, old, new)
    if ply ~= LocalPlayer() then return end

    if var == "CharacterChakraNature" then

        if IsValid(ArkInventory.frame) and ArkInventory.CurrentView == "nature_chakra" then
            timer.Simple(0, function()
                if IsValid(ArkInventory.frame) then ArkInventory.RefreshUI() end
            end)
        end
        return
    end

    if var == "CharacterGrade" then
        timer.Simple(0, function()
            if not IsValid(ArkInventory.frame) then return end
            if ArkInventory.CurrentView == "classes" and not ArkInventory.CanAccessClassesTab() then
                ArkInventory.CurrentView = "inventory"
            end
            ArkInventory.RefreshUI()
        end)
    end
end)

function ArkInventory.CloseMenu()
    -- Le nouvel ecran se ferme par le meme chemin : tout ce qui fermait
    -- l'inventaire (mort, K.O., garde a vue, changement de personnage) continue
    -- de le fermer sans qu'aucun de ces appelants n'ait a le savoir.
    if ARK_INV and ARK_INV.Fermer then ARK_INV.Fermer() end

    if IsValid(ArkInventory.frame) then
        ArkInventory.frame:Remove()
        ArkInventory.frame = nil
        ArkInventory.LastSelectedItem = nil
        ArkInventory.CurrentView = "inventory"
        ArkInventory.AutoSelectedOnce = false
    end

    if ArkHDV then
        if IsValid(ArkHDV.SellPopup) then ArkHDV.SellPopup:Remove() ArkHDV.SellPopup = nil end
        if IsValid(ArkHDV.ConfirmPopup) then ArkHDV.ConfirmPopup:Remove() ArkHDV.ConfirmPopup = nil end
        if ArkHDV.HideTooltip then ArkHDV.HideTooltip() end
    end
end

function ArkInventory.RefreshUI()
    if not IsValid(ArkInventory.frame) then return end
    if not IsValid(ArkInventory.frame.Content) then return end

    if ArkInventory.CurrentView == "classes" and not ArkInventory.CanAccessClassesTab() then
        ArkInventory.CurrentView = "inventory"
    end

    if ArkInventory.CurrentView == "inventory" and IsValid(ArkInventory.BagScrollPanel) then
        ArkInventory.BagScrollPos = ArkInventory.BagScrollPanel:GetVBar():GetScroll()
    else
        ArkInventory.BagScrollPos = 0
    end

    local content = ArkInventory.frame.Content
    content:Clear()
    content.Paint = function() end

    local inv = ArkInventory.GetClientInventory()

    if IsValid(ArkInventory.FilterPanel) then
        ArkInventory.FilterPanel:SetVisible(ArkInventory.CurrentView == "inventory")
    end

    if IsValid(ArkInventory.hdvBtn) then
        ArkInventory.hdvBtn:SetVisible(ArkInventory.CurrentView == "inventory" and not ArkInventory.ViewMode)
    end

    if ArkInventory.CurrentView == "inventory" then

        if ArkRender and ArkRender.DrawInventoryModel then
            local pX, pY = ArkInventoryUI.CalcPos({ x = ARK_INV_CHAR_FRAME.x, y = ARK_INV_CHAR_FRAME.y })
            local pW, pH = ArkInventoryUI.CalcSize({ w = ARK_INV_CHAR_FRAME.w, h = ARK_INV_CHAR_FRAME.h })

            local charPanel = vgui.Create("DPanel", content)
            charPanel:SetPos(pX, pY)
            charPanel:SetSize(pW, pH)
            charPanel:SetZPos(1)

            local charBG = Material(ArkInventoryUI.PATHS.PERSONNAGE, "smooth noclamp")
            charPanel.Paint = function(self, w, h)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(charBG)
                surface.DrawTexturedRect(0, 0, w, h)

                ArkRender.DrawInventoryModel(self)
            end

            local statsOverlay = vgui.Create("DPanel", charPanel)
            statsOverlay:SetPos(0, 0)
            statsOverlay:SetSize(pW, pH)
            statsOverlay:SetZPos(50)
            statsOverlay:SetVisible(ArkInventory.ShowEquipStatsOverlay == true)
            statsOverlay.Paint = function(self, ow, oh)
                -- Pas d'arrondi ici : le voile couvre pile le cadre du
                -- personnage, et des coins ronds laisseraient réapparaître le
                -- modèle 3D dessiné dessous, aux quatre angles.
                surface.SetDrawColor(COL_FOND.r, COL_FOND.g, COL_FOND.b, 248)
                surface.DrawRect(0, 0, ow, oh)
                surface.SetDrawColor(COL_OR.r, COL_OR.g, COL_OR.b, 70)
                surface.DrawOutlinedRect(0, 0, ow, oh, 1)
            end

            local scroll = vgui.Create("DScrollPanel", statsOverlay)
            scroll:Dock(FILL)
            scroll:DockMargin(14, 14, 14, 14)
            local vbar = scroll:GetVBar()
            vbar:SetWide(math.max(4, 6 * ArkInventoryUI.Scale))
            function vbar:Paint() end
            function vbar.btnGrip:Paint(wx, hx)
                RNDX.Draw(S(999), 0, 0, wx, hx, COL_BORD_C)
            end

            local st = ArkInventoryUI.Scale
            local rowH = math.floor(30 * st)
            local rowGap = math.max(4, math.floor(5 * st))
            local padX = math.floor(10 * st)

            local totals = ArkInventory.AggregateEquippedItemStats(inv)
            local rows = {}
            for stat, val in pairs(totals) do
                if val and val ~= 0 then
                    table.insert(rows, {
                        stat = stat,
                        val = val,
                        order = STAT_SORT_ORDER[stat] or 50,
                    })
                end
            end
            table.sort(rows, function(a, b)
                if a.order ~= b.order then return a.order < b.order end
                return (STAT_LABEL_FR[a.stat] or a.stat) < (STAT_LABEL_FR[b.stat] or b.stat)
            end)

            local titleBar = vgui.Create("DPanel", scroll)
            titleBar:SetTall(math.floor(38 * st))
            titleBar:Dock(TOP)
            titleBar:DockMargin(0, 0, 0, math.floor(10 * st))
            titleBar.Paint = function(self, tw, th)
                draw.SimpleText("Bonus d'équipement", "ArkInventory_StatsTitle", 0, 2, COL_OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                RNDX.Draw(S(999), 0, th - 2, tw, 2, Alpha(sc1, COL_BORD_C, 200))
            end

            if #rows == 0 then
                local empty = vgui.Create("DPanel", scroll)
                empty:SetTall(math.floor(56 * st))
                empty:Dock(TOP)
                empty:DockMargin(0, 4, 0, 0)
                empty.Paint = function(self, ew, eh)
                    RNDX.Draw(S(6), 0, 0, ew, eh, COL_CARTE)
                    -- la barre d'accent épouse l'arrondi de la carte : carrée,
                    -- elle dépasserait en ergot aux deux coins de gauche.
                    RNDX.Draw(S(6), 0, 0, 3, eh, Alpha(sc1, COL_OR, 55), RNDX.NO_TR + RNDX.NO_BR)
                    draw.SimpleText("Aucun bonus cumulé.", "ArkInventory_Stats15", ew / 2, eh / 2 - 9, COL_MUET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    draw.SimpleText("Équipe des pièces avec des stats.", "ArkInventory_Stats15", ew / 2, eh / 2 + 9, COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            else
                for _, row in ipairs(rows) do
                    local statKey = row.stat
                    local label = STAT_LABEL_FR[statKey] or statKey
                    local valStr = ArkInv_FormatStatValue(statKey, row.val)
                    local line = vgui.Create("DPanel", scroll)
                    line:SetTall(rowH)
                    line:Dock(TOP)
                    line:DockMargin(0, 0, 0, rowGap)
                    line.Paint = function(self, rw, rh)
                        RNDX.Draw(S(6), 0, 1, rw, rh - 2, COL_CARTE)
                        -- la barre d'accent épouse l'arrondi de la ligne : carrée,
                        -- elle dépasserait en ergot aux deux coins de gauche.
                        RNDX.Draw(S(6), 0, 1, 3, rh - 2, Alpha(sc1, COL_OR, 65), RNDX.NO_TR + RNDX.NO_BR)

                        -- Poppins est plus large que l'ancienne police : « Pénétration
                        -- armure / résist. physique » déborde sur la valeur dans une
                        -- colonne de 316 px. Raccourci une fois par largeur de ligne,
                        -- jamais par frame.
                        if self.clipW ~= rw then
                            self.clipW = rw
                            surface.SetFont("ArkInventory_StatsValue")
                            local valW = surface.GetTextSize(valStr)
                            self.clipLabel = TronquerTexte(label, "ArkInventory_Stats15",
                                math.max(0, rw - padX * 3 - valW))
                        end

                        draw.SimpleText(self.clipLabel, "ArkInventory_Stats15", padX, rh / 2, COL_MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(valStr, "ArkInventory_StatsValue", rw - padX, rh / 2, COL_OR, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end
            end
        end

        ArkInventory.DrawBag(content, inv)
        ArkInventory.DrawEquipment(content, inv)
        ArkInventory.DrawWeight(content, inv)

        -- Plus de sélection automatique du premier objet du sac.
        --
        -- Elle datait du temps où la description vivait dans un panneau fixe
        -- ouvert au clic : montrer d'emblée un objet évitait un grand vide à
        -- l'ouverture. Depuis que la fiche suit le curseur, cette sélection ne
        -- fait plus qu'une chose — planter la description du premier objet au
        -- milieu de l'écran, sans que personne l'ait demandée et sans moyen de
        -- la faire partir.
        ArkInventory.AutoSelectedOnce = true
    -- Les six vues d'arbres ont ete retirees : elles sont en F5. Les fonctions
    -- de dessin existent toujours dans leurs addons, plus personne ne les appelle.
    elseif ArkInventory.CurrentView == "hdv" then
        if ArkHDV and ArkHDV.DrawHDVPanel then
            ArkHDV.DrawHDVPanel(content)
        end
        ArkInventory.ShowItemDetails(nil)
    end
end

function ArkInventory.ShowItemDetails(itemID)
    if not IsValid(ArkInventory.frame) then return end

    if IsValid(ArkInventory.frame.ItemDetails) then
        ArkInventory.frame.ItemDetails:Remove()
        ArkInventory.frame.ItemDetails = nil
    end
    if not itemID or itemID == "" then return end

    local pX, pY = ArkInventoryUI.CalcPos({ x = 750, y = 648 })
    local panel = vgui.Create("ArkInventoryItemDetails", ArkInventory.frame)
    panel:SetPos(pX, pY)
    panel:SetZPos(2)
    panel:SetItem(itemID)

    ArkInventory.frame.ItemDetails = panel
    ArkInventory.LastSelectedItem = itemID
end

function ArkInventory.DrawBag(parent, inv)
    local posX, posY = ArkInventoryUI.CalcPos({ x = 149, y = 330 })
    local sizeW, sizeH = ArkInventoryUI.CalcSize({ w = 610, h = 580 })

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:SetPos(posX, posY)
    scroll:SetSize(sizeW, sizeH)
    scroll:SetZPos(10)
    ArkInventory.BagScrollPanel = scroll

    local vbar = scroll:GetVBar()
    function vbar:Paint(w, h) end
    function vbar.btnUp:Paint(w, h) end
    function vbar.btnDown:Paint(w, h) end
    function vbar.btnGrip:Paint(w, h) end
    vbar:SetWide(0)

    local colWidth = sizeW / 5
    local rowHeight = sizeH / 5
    local cols = 5

    local bagGrid = vgui.Create("DGrid", scroll)
    bagGrid:SetCols(cols)
    bagGrid:SetColWide(colWidth)
    bagGrid:SetRowHeight(rowHeight)

    local bagData = inv.bag or {}

    local isFiltering = (ArkInventory.SearchText ~= "") or (ArkInventory.SelectedCategory ~= "all")
    local slotsToShow = {}

    if isFiltering then
        for slotID, slotData in pairs(bagData) do
            if not slotData or not slotData.item then continue end
            local itemID = slotData.item
            local cfg = ArkItemConfig[itemID]
            if not cfg then continue end

            if ArkInventory.SearchText ~= "" then
                local name = cfg.name or itemID
                if not string.find(string.lower(name), string.lower(ArkInventory.SearchText), 1, true) then
                    continue
                end
            end

            local cat = ArkInventory.SelectedCategory
            if cat ~= "all" then
                if cat == "arme" and (cfg.equipable ~= "arme" and not cfg.isSword and not cfg.isCanne) then continue end
                if cat == "tenue" and not (cfg.equipable and cfg.equipable ~= "arme") then continue end
                if cat == "conso" and not cfg.consommable then continue end
                if cat == "resource" and (cfg.equipable or cfg.consommable) then continue end
            end

            table.insert(slotsToShow, {id=slotID, data=slotData})
        end
        table.SortByMember(slotsToShow, "id", true)
    else

        local maxSlot = 25
        local occupied = 0
        for k,_ in pairs(bagData) do
            if k > maxSlot then maxSlot = k end
            occupied = occupied + 1
        end

        maxSlot = math.max(maxSlot, occupied + 6)
        maxSlot = math.max(25, math.ceil(maxSlot / 5) * 5)

        for i = 1, maxSlot do
            table.insert(slotsToShow, {id = i, data = bagData[i]})
        end
    end

    for _, v in ipairs(slotsToShow) do
        local slot = vgui.Create("ArkInventoryBagSlot", bagGrid)
        local sw, sh = ArkInventoryUI.CalcSize({ w = 91, h = 91 })
        slot:SetSize(sw, sh)

        local slotData = v.data
        if slotData and slotData.item then
            slot:SetItem(slotData.item, slotData.qty or 1)
            slot:SetSlotID(v.id)
        else
            slot:SetItem(nil, 0)
            slot:SetSlotID(v.id)
        end

        bagGrid:AddItem(slot)
    end

    local rows = math.ceil(#slotsToShow / cols)
    bagGrid:SetSize(sizeW, rows * rowHeight)

    if ArkInventory.BagScrollPos and ArkInventory.BagScrollPos > 0 then

        scroll:GetVBar():AnimateTo(ArkInventory.BagScrollPos, 0, 0, 0.5)
    end
end

local function DrawSlotLabel(parent, text, x, y, slotW)
    local l = vgui.Create("DLabel", parent)
    l:SetFont("ArkInventory_SlotLabel")
    l:SetText(string.upper(text))
    l:SetTextColor(COL_TEXTE)
    l:SizeToContents()

    l:SetPos(x + (slotW - l:GetWide()) / 2, y - l:GetTall() - 5)
    return l
end

function ArkInventory.DrawEquipment(parent, inv)

    if ArkInventory.EquipPanels then
        for _, p in ipairs(ArkInventory.EquipPanels) do if IsValid(p) then p:Remove() end end
    end
    ArkInventory.EquipPanels = {}

    local function Track(pnl)
        table.insert(ArkInventory.EquipPanels, pnl)
        return pnl
    end

    local currentView = ArkInventory.EquipmentView
    if currentView ~= "equipement" then
        ArkInventory.ShowEquipStatsOverlay = false
    end

    local spacingY = 135
    local startY = 180
    local leftX = 1000
    local rightX = 1710
    local slotSizeW, slotSizeH = ArkInventoryUI.CalcSize({ w = 92, h = 92 })

    local slots = {}

    if currentView == "equipement" then

        table.insert(slots, { type = "main", label = "Epée", x = 1047, y = 446 })
        table.insert(slots, { type = "equip", name = "gants", label = "Gant", x = 1047, y = 582 })
        table.insert(slots, { type = "equip", name = "collier", label = "Collier", x = 1047, y = 718 })
        table.insert(slots, { type = "equip", name = "bague", label = "Bague", x = 1047, y = 854 })

        table.insert(slots, { type = "equip", name = "kunai", label = "Kunai", x = 1570, y = 444 })
        table.insert(slots, { type = "equip", name = "haut", label = "Tee - Shirt", x = 1570, y = 580 })
        table.insert(slots, { type = "equip", name = "bas", label = "Pantalon", x = 1570, y = 716 })
        table.insert(slots, { type = "equip", name = "bottes", label = "Botte", x = 1570, y = 852 })
    else

        table.insert(slots, { type = "equip", name = "masque", label = "Masque", x = 1028, y = 441 })
        table.insert(slots, { type = "equip", name = "vetement", label = "Tenue", x = 1028, y = 577 })
        table.insert(slots, { type = "equip", name = "pet", label = "Pets", x = 1028, y = 713 })
        table.insert(slots, { type = "equip", name = "accessoire", label = "Accessoire", x = 1028, y = 849 })

        table.insert(slots, { type = "equip", name = "chapeau", label = "Chapeau", x = 1551, y = 439 })
        table.insert(slots, { type = "equip", name = "sac_a_dos", label = "Sac", x = 1551, y = 575 })
        table.insert(slots, { type = "equip", name = "animal", label = "Animal", x = 1551, y = 711 })
        table.insert(slots, { type = "equip", name = "accessoire2", label = "Accessoire 2", x = 1551, y = 847 })
    end

    for _, s in ipairs(slots) do
        local pX, pY = ArkInventoryUI.CalcPos({ x = s.x, y = s.y })
        local panel
        if s.type == "main" then
            panel = Track(vgui.Create("ArkInventoryMainSlot", parent))
            if inv.main and inv.main ~= "" then panel:SetItem(inv.main) end
        else
            panel = Track(vgui.Create("ArkInventoryEquipSlot", parent))
            panel:SetSlotType(s.name)
            if inv.equipment and inv.equipment[s.name] then
                panel:SetItem(inv.equipment[s.name])
            end
        end
        panel:SetPos(pX, pY)
        panel:SetSize(slotSizeW, slotSizeH)
        panel:SetZPos(10)

        Track(DrawSlotLabel(parent, s.label, pX, pY, panel:GetWide()))
    end

    local function AutoEquipCallback(pnl, panels, dropped)
        if not dropped then return end
        if ArkInventory.IsLocked and ArkInventory.IsLocked() then return end
        local dragged = panels[1]
        if not IsValid(dragged) or not dragged.GetItemID then return end
        if not dragged.GetSlotID then return end

        local itemID = dragged:GetItemID()
        if not itemID or itemID == "" then return end

        local cfg = ArkItemConfig and ArkItemConfig[itemID]
        if not cfg then return end

        local targetSlot = cfg.equipable
        -- Accessoires multi-slot : router vers le premier slot accessoire LIBRE
        -- (sinon on ecraserait toujours le slot 1).
        if cfg.equipable == "accessoire" and ARK_ACCESSORY_SLOTS then
            for _, s in ipairs(ARK_ACCESSORY_SLOTS) do
                if not (inv.equipment and inv.equipment[s]) then targetSlot = s break end
            end
        end
        local isMain = cfg.isSword or cfg.isCanne

        if isMain then
            local qty = dragged.GetQuantity and dragged:GetQuantity() or 1
            net.Start("ArkInventory_MoveItem")
                net.WriteString("bag")
                net.WriteUInt(dragged:GetSlotID() or 0, 16)
                net.WriteString("main")
                net.WriteUInt(0, 16)
                net.WriteString(itemID)
                net.WriteUInt(qty, 16)
            net.SendToServer()
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")
        elseif targetSlot and targetSlot ~= "" then
            local qty = dragged.GetQuantity and dragged:GetQuantity() or 1
            net.Start("ArkInventory_MoveItem")
                net.WriteString("bag")
                net.WriteUInt(dragged:GetSlotID() or 0, 16)
                net.WriteString("equip")
                net.WriteString(targetSlot)
                net.WriteString(itemID)
                net.WriteUInt(qty, 16)
            net.SendToServer()
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")

            if targetSlot == "vetement" and ArkInventory.ApplyClothing then
                ArkInventory.ApplyClothing(itemID)
            end
        else
            surface.PlaySound("buttons/button10.wav")
        end
    end

    parent:Receiver("ArkInventorySlot", AutoEquipCallback)

    -- Zone d'auto-equip centrale (sur le perso) UNIQUEMENT : ne doit PAS couvrir
    -- les colonnes de slots (x~1028..1120 gauche, ~1551..1643 droite), sinon elle
    -- capte les drops a leur place (il fallait lacher sur le joueur). Le parent
    -- reste recepteur pour l'auto-equip hors slots.
    local dzX, dzY = ArkInventoryUI.CalcPos({ x = 1130, y = 350 })
    local dzW, dzH = ArkInventoryUI.CalcSize({ w = 410, h = 620 })
    local dropZone = Track(vgui.Create("DPanel", parent))
    dropZone:SetPos(dzX, dzY)
    dropZone:SetSize(dzW, dzH)
    dropZone:SetZPos(1)
    dropZone.Paint = function() end
    dropZone:Receiver("ArkInventorySlot", AutoEquipCallback)

    local btnW, btnH = ArkInventoryUI.CalcSize({ w = 170, h = 44 })
    local gapBtn = ArkInventoryUI.CalcSize({ w = 14, h = 0 })
    local frameCX = ARK_INV_CHAR_FRAME.x + ARK_INV_CHAR_FRAME.w / 2
    local groupWDesign = 170 + 14 + 170
    local statsXD = frameCX - groupWDesign / 2
    local switchXD = statsXD + 170 + 14
    local statsX, statsY = ArkInventoryUI.CalcPos({ x = statsXD, y = 950 })
    local switchX, switchY = ArkInventoryUI.CalcPos({ x = switchXD, y = 950 })

    local btnMat = Material("ark_inventairev2/ark_button.png", "smooth noclamp")

    local statsBtn = Track(vgui.Create("DButton", parent))
    statsBtn:SetSize(btnW, btnH)
    statsBtn:SetPos(statsX, statsY)
    statsBtn:SetText("")
    statsBtn:SetZPos(100)
    statsBtn:SetVisible(currentView == "equipement")
    statsBtn.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(btnMat)
        surface.DrawTexturedRect(0, 0, w, h)
        if ArkInventory.ShowEquipStatsOverlay then
            RNDX.DrawOutlined(S(9), 3, 3, w - 6, h - 6, Alpha(sc1, COL_OR, 150), 2)
        end
        draw.SimpleText("STATS", "ArkInventory_SlotLabel", w / 2, h / 2,
            ArkInventory.ShowEquipStatsOverlay and COL_OR or COL_TEXTE,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    statsBtn.DoClick = function()
        if ArkInventory.EquipmentView ~= "equipement" then return end
        surface.PlaySound("ark_sound/ark_click.wav")
        ArkInventory.ShowEquipStatsOverlay = not ArkInventory.ShowEquipStatsOverlay
        ArkInventory.RefreshUI()
    end

    local switchBtn = Track(vgui.Create("DButton", parent))
    switchBtn:SetSize(btnW, btnH)
    switchBtn:SetPos(switchX, switchY)
    switchBtn:SetText("")
    switchBtn:SetZPos(100)

    switchBtn.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(btnMat)
        surface.DrawTexturedRect(0, 0, w, h)

        local txt = (currentView == "equipement") and "COSMÉTIQUE" or "ÉQUIPEMENT"
        draw.SimpleText(txt, "ArkInventory_SlotLabel", w/2, h/2, COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    switchBtn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        ArkInventory.ShowEquipStatsOverlay = false
        ArkInventory.EquipmentView = (ArkInventory.EquipmentView == "equipement") and "cosmétique" or "equipement"
        ArkInventory.DrawEquipment(parent, inv)
    end
end

function ArkInventory.DrawWeight(parent, inv)
    local weightX, weightY = ArkInventoryUI.CalcPos({ x = 152, y = 927 })
    local ryoX, ryoY = ArkInventoryUI.CalcPos({ x = 315, y = 927 })

    local font = "ArkInventory_Trebuchet24"
    local textColor = COL_TEXTE
    -- "smooth mips" : sans drapeau, GMod echantillonne la texture au point et la
    -- piece de monnaie sort en escalier des qu'elle n'est pas a sa taille native.
    local matMoney = Material("ark_ryos.png", "smooth mips noclamp")

    local totalWeight = 0
    for _, slot in pairs(inv.bag or {}) do
        if slot and slot.item then
            local cfg = ArkItemConfig[slot.item]
            if cfg and cfg.weight and not cfg.boutique and cfg.equipable ~= "animal" then
                totalWeight = totalWeight + (cfg.weight * (slot.qty or 1))
            end
        end
    end
    local maxWeight = inv.maxWeight or 50
    local weightText = "Poids : " .. totalWeight .. " / " .. maxWeight

    local moneyVal = (ArkInventory.ViewMode and inv and inv.money)
        and inv.money or LocalPlayer():GetNWInt("CharacterMoney", 0)
    local moneyText = string.Comma(moneyVal)

    local weightPanel = vgui.Create("DPanel", parent)
    weightPanel:SetPos(weightX, weightY)
    local wW, wH = ArkInventoryUI.CalcSize({ w = 200, h = 40 })
    weightPanel:SetSize(wW, wH)
    weightPanel:SetZPos(5)
    weightPanel.Paint = function(self, w, h)
        draw.SimpleText(weightText, font, 0, h / 2, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- La bourse est CLIQUABLE : c'est de la qu'on pose de l'argent au sol. Les
    -- joueurs tapaient /dropmoney <somme> ; la commande les renvoie desormais ici
    -- et fait battre cette zone (cf. ARK_MONEY_DROP cote serveur).
    local ryoPanel = vgui.Create("DButton", parent)
    ryoPanel:SetText("")
    ryoPanel:SetPos(ryoX, ryoY)
    local rW, rH = ArkInventoryUI.CalcSize({ w = 300, h = 40 })
    ryoPanel:SetSize(rW, rH)
    ryoPanel:SetZPos(5)
    ryoPanel:SetCursor("hand")
    ryoPanel._hov = 0
    ryoPanel.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 12, self._hov, self:IsHovered() and 1 or 0)

        -- Battement d'apprentissage : arme par /dropmoney, il s'eteint tout seul.
        local guide = 0
        if (ArkInventory.RyosHintUntil or 0) > CurTime() then
            guide = 0.5 + 0.5 * math.sin(CurTime() * 6)
        end

        local eclat = math.max(self._hov, guide)
        if eclat > 0.02 then
            -- Rayon en capsule et etalement large : un petit rayon avec un
            -- etalement court donne un degrade en marches, c'est ce qui se lisait
            -- comme des pixels. La lueur deborde, donc DisableClipping.
            surface.DisableClipping(true)
            RNDX.DrawShadows(h * 0.5, -S(10), -S(6), w + S(20), h + S(12),
                Alpha(sc1, COL_OR, 90 * eclat), S(30), S(46))
            surface.DisableClipping(false)
        end

        local iconSize = h * 0.8
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matMoney)
        surface.DrawTexturedRect(0, (h - iconSize) / 2, iconSize, iconSize)
        draw.SimpleText(moneyText, font, iconSize + 10, h / 2,
            Mix(sc2, textColor, COL_OR, eclat), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if eclat > 0.02 then
            surface.SetFont(font)
            local largeur = surface.GetTextSize(moneyText)
            draw.SimpleText("poser au sol", "ArkInventory_Stats15",
                iconSize + 10 + largeur + S(14), h / 2,
                Alpha(sc1, COL_OR, 235 * eclat), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    ryoPanel.DoClick = function()
        ArkInventory.RyosHintUntil = 0
        ArkInventory.OuvrirPoseDeRyos()
    end
end

-- Combien poser ? La saisie passe par la charte, et le serveur revalide tout
-- (somme entiere, avoir reel, delai entre deux poses, place devant soi).
function ArkInventory.OuvrirPoseDeRyos()
    local ply = LocalPlayer()
    local cid = ply:GetNWInt("CharacterId", 0)
    local avoir = ply:GetNWInt("CharacterMoney", 0)
    ARK_PAPIER.Prompt{title="Poser des ryos", text="Somme à laisser au sol. Disponible : " .. string.Comma(avoir) .. " ryos.",
        numeric=true, confirm="Poser", onConfirm=function(txt)
            if not IsValid(ply) or ply:GetNWInt("CharacterId", 0) ~= cid then return end
            local somme=tonumber(txt)
            if not somme or somme~=somme or somme==math.huge or somme<1 then return end
            somme=math.floor(somme)
            if somme>ply:GetNWInt("CharacterMoney",0) then return end
            net.Start("ARK_DropMoney") net.WriteUInt(somme,32) net.SendToServer()
        end}
end
-- Le serveur repond a /dropmoney par ce message : la fenetre est deja ouverte de
-- son cote, il ne reste qu'a faire battre la bourse pour montrer OU cliquer.
net.Receive("ARK_DropMoney_Hint", function()
    ArkInventory.RyosHintUntil = CurTime() + 10

    if not IsValid(ArkInventory.frame) and ArkInventory.OpenMenu then
        ArkInventory.OpenMenu()
    end
end)

net.Receive("ArkInventory_Open", function()
    ArkInventory.OpenMenu()
end)

net.Receive("ArkInventory_Close", function()
    ArkInventory.CloseMenu()
end)

function ArkInventory.GetClientInventory()
    if ArkInventory.ViewMode and ArkInventory.ViewData then
        return ArkInventory.ViewData
    end
    return ArkInventory.ClientData
end

