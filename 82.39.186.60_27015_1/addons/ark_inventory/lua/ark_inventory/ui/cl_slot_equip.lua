-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_slot_equip.lua
﻿-- ───────────────────────────────────────────────────────────────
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

-- Charte ARK_UI. RNDX en direct : ark_inventory se charge AVANT ark_ui, la
-- globale ARK_UI n'existe donc pas quand ce fichier est lu. Les polices, elles,
-- sont resolues au dessin, quand ark_ui les a creees.
local RNDX = include("rndx.lua")
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local COL_VIDE   = Color(13, 17, 24)
local COL_CARTE  = Color(26, 33, 45)
local COL_CARTE2 = Color(34, 43, 58)
local COL_BORD   = Color(44, 55, 74)
local COL_BORD_C = Color(60, 75, 99)
local COL_TEXTE  = Color(232, 238, 246)
local COL_ICONE  = Color(255, 255, 255, 100)

-- La rarete de la piece equipee teinte sa lueur, comme dans le sac.
local RARITY_COL = {
    commun     = Color(146, 160, 181),
    rare       = Color(86, 152, 230),
    epique     = Color(150, 120, 235),
    legendaire = Color(232, 168, 72),
}

-- Couleurs de travail : la planche d'equipement aligne ses cases par frame,
-- aucune n'alloue quoi que ce soit en se dessinant (OPTIMISATION.md).
local sc1, sc2 = Color(0, 0, 0), Color(0, 0, 0)
local function Alpha(sc, col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, math.Clamp(a, 0, 255)
    return sc
end
local function Mix(sc, a, b, t)
    -- Sous 14 fps, Lerp(FrameTime() * 14, ...) rend plus de 1 : sans borne les
    -- canaux passent au-dessus de 255 et la case vire au blanc.
    t = math.Clamp(t, 0, 1)
    sc.r = a.r + (b.r - a.r) * t
    sc.g = a.g + (b.g - a.g) * t
    sc.b = a.b + (b.b - a.b) * t
    sc.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc
end

-- LES IMAGES DE CHROME DESSINENT, ELLES. Le fond de case et le halo de rarete
-- sont l'identite de l'inventaire : les remplacer par des cartes pleines
-- changeait l'ecran au lieu de l'habiller. Ce qui suit se dessine DERRIERE elles
-- (un Paint passe avant ses enfants) et reste volontairement discret : un voile
-- a peine pose, et un souffle de rarete au survol.

-- Le fantome du glisser-deposer masque sa base : on relit ce meme signal pour ne
-- pas trainer une carte vide sous le curseur pendant tout le trajet.
local function PaintSlot(pnl, w, h, rarity)
    if not IsValid(pnl.Base) or not pnl.Base:IsVisible() then return end

    pnl._hov = Lerp(FrameTime() * 14, pnl._hov or 0, pnl:IsHovered() and 1 or 0)

    local r    = S(10)
    local hov  = math.Clamp(pnl._hov, 0, 1)
    local plei = (pnl.itemID or "") ~= ""

    -- UNE LUEUR, PAS UN FOND. Un aplat par-dessus le visuel de la case bouchait
    -- l'inventaire ; ici la couleur DEBORDE du cadre et laisse le chrome intact.
    -- DisableClipping : sans lui VGUI coupe la lueur au bord du panel, et il ne
    -- reste qu'un liseré.
    local teinte = (rarity and RARITY_COL[rarity]) or COL_BORD_C
    local force  = (plei and rarity and 55 or 0) + 85 * hov
    if force > 2 then
        surface.DisableClipping(true)
        -- Etalement large : une lueur courte se degrade en marches visibles,
        -- ce qui se lit comme des pixels sur un fond sombre.
        RNDX.DrawShadows(r, 0, 0, w, h, Alpha(sc1, teinte, force), S(24), S(36))
        surface.DisableClipping(false)
    end

    -- Case vide : un creux a peine marque, juste de quoi la lire comme un trou
    -- et non comme un morceau de fond d'ecran.
    if not plei then
        RNDX.Draw(r, 0, 0, w, h, Alpha(sc2, COL_VIDE, 45 + 25 * hov))
    end
end

local PANEL = {}

AccessorFunc(PANEL, "slotType", "SlotType", FORCE_STRING)
AccessorFunc(PANEL, "itemID", "ItemID", FORCE_STRING)

local SlotIcons = {

    katana   = "ark_inventairev2/equip/ark_katana.png",
    gants    = "ark_inventairev2/equip/ark_gants_icon.png",
    collier  = "ark_inventairev2/equip/ark_collier_icon.png",
    bague    = "ark_inventairev2/equip/ark_ring_icon.png",
    haut     = "ark_inventairev2/equip/ark_haut_icon.png",
    bas      = "ark_inventairev2/equip/ark_bas_icon.png",
    bottes   = "ark_inventairev2/equip/ark_bottes_icon.png",
    kunai    = "ark_inventairev2/equip/ark_katana.png",

    masque   = "ark_inventairev2/cosmetic/icons8-masque-100 1.png",
    vetement = "ark_inventairev2/cosmetic/ark_tenu_icon.png",
    pet      = "ark_inventairev2/cosmetic/ark_pet_icon.png",
    chapeau  = "ark_inventairev2/cosmetic/ark_chapeau.png",
    sac_a_dos = "ark_inventairev2/cosmetic/ark_bag.png",
    accessoire = "ark_inventairev2/cosmetic/icons8-masque-100 1.png",
    accessoire2 = "ark_inventairev2/cosmetic/icons8-masque-100 1.png"
}

local RARITY_TO_SLOT = {}

function PANEL:Init()
    self._hov = 0

    -- Le slot LUI-MEME doit capter la souris (sinon il n'est jamais le panel
    -- survole -> son recepteur de drop ne gagne pas et il faut lacher sur le
    -- joueur ; les clics passent au travers). Les enfants restent transparents.
    self:SetMouseInputEnabled(true)

    self.Base = vgui.Create("DImage", self)
    self.Base:Dock(FILL)
    local slotMat = Material("ark_inventairev2/ark_slot_equipement.png", "smooth noclamp")
    self.Base:SetMaterial(slotMat)
    self.Base:SetZPos(0)
    self.Base:SetMouseInputEnabled(false)

    self.Aura = vgui.Create("DImage", self)
    self.Aura:Dock(FILL)
    self.Aura:SetVisible(false)
    self.Aura:SetZPos(1)
    self.Aura:SetMouseInputEnabled(false)

    self.Icon = vgui.Create("DImage", self)
    self.Icon:SetZPos(2)
    self.Icon:SetMouseInputEnabled(false)

    -- Les enfants decoratifs ne doivent PAS capter la souris : sinon l'icone de
    -- l'item equipe recouvre la case et bloque le clic (seul un coin reste
    -- cliquable). Meme pattern que cl_slot_main / cl_chest_slot.
    self.ItemIcon = vgui.Create("DImage", self)
    self.ItemIcon:SetVisible(false)
    self.ItemIcon:SetZPos(3)
    self.ItemIcon:SetMouseInputEnabled(false)

    self.ModelPanel = nil

    self:Droppable("ArkInventorySlot")
    self:Receiver("ArkInventorySlot", function(pnl, panels, dropped)
        if not dropped then return end
        if ArkInventory.IsLocked and ArkInventory.IsLocked() then return end
        local dragged = panels[1]
        if not IsValid(dragged) or not dragged.GetItemID then return end

        local itemID = dragged:GetItemID()
        if not itemID or itemID == "" then return end

        local cfg = ArkItemConfig[itemID]
        if not cfg then return end

        if dragged.GetSlotID then
            local qty = 1
            if dragged.GetQuantity then
                qty = dragged:GetQuantity() or 1
            end

            local slotType = self:GetSlotType() or ""
            local isAccSlot = ARK_IS_ACCESSORY_SLOT and ARK_IS_ACCESSORY_SLOT[slotType]
            -- Un slot accessoireN accepte tout item de type "accessoire".
            local slotAccepts = (cfg.equipable == slotType) or (isAccSlot and cfg.equipable == "accessoire")

            local targetType = "equip"
            local targetSlot = slotType

            if not slotAccepts then
                if cfg.isSword or cfg.isCanne then
                    targetType = "main"
                    targetSlot = ""
                elseif cfg.equipable and cfg.equipable ~= "" then
                    targetSlot = cfg.equipable
                else
                    surface.PlaySound("buttons/button10.wav")
                    return
                end
            end

            net.Start("ArkInventory_MoveItem")
                net.WriteString("bag")
                net.WriteUInt(dragged:GetSlotID() or 0, 16)
                net.WriteString(targetType)
                if targetType == "main" then
                    net.WriteUInt(0, 16)
                else
                    net.WriteString(targetSlot)
                end
                net.WriteString(itemID)
                net.WriteUInt(qty, 16)
            net.SendToServer()
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")

            local equipSlot = (targetType == "equip") and targetSlot or nil
            if equipSlot == "vetement" and ArkInventory.ApplyClothing then
                ArkInventory.ApplyClothing(itemID)
            end

        elseif dragged.GetSlotType then

            if dragged:GetSlotType() == "vetement" and ArkInventory.ApplyDefaultBody then
                ArkInventory.ApplyDefaultBody()
            end

            net.Start("ArkInventory_MoveItem")
                net.WriteString("equip")
                net.WriteString(dragged:GetSlotType())
                net.WriteString("equip")
                net.WriteString(self:GetSlotType())
                net.WriteString(itemID)
                net.WriteUInt(1, 16)
            net.SendToServer()

            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")

        else
            net.Start("ArkInventory_MoveItem")
                net.WriteString("main")
                net.WriteUInt(0, 16)
                net.WriteString("equip")
                net.WriteString(self:GetSlotType())
                net.WriteString(itemID)
                net.WriteUInt(1, 16)
            net.SendToServer()

            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")
        end
    end)

    local sw, sh = ArkInventoryUI.CalcSize({w = 92, h = 92})
    self:SetSize(sw, sh)
end

function PANEL:Paint(w, h)
    PaintSlot(self, w, h, self._rarity)

    -- Le compteur de kunais : le libelle est prepare a l'equipement, on ne
    -- recolle pas une chaine a chaque frame.
    if self.bagQtyTxt then
        draw.SimpleText(self.bagQtyTxt, "ArkUI_Tiny", w - 4, h - 4, COL_TEXTE,
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
end

function PANEL:PerformLayout(w, h)
    if not IsValid(self.Icon) or not IsValid(self.ItemIcon) then return end
    local iconW, iconH = 78, 78
    if self:GetSlotType() == "sac_a_dos" then iconH = 74 end
    if self:GetSlotType() == "pet" then iconH = 70 end

    local sw, sh = ArkInventoryUI.CalcSize({w = iconW, h = iconH})
    local iw, ih = sw, sh
    local cx, cy = (w - iw) * 0.5, (h - ih) * 0.5
    self.Icon:SetSize(iw, ih)
    self.Icon:SetPos(cx, cy)
    self.ItemIcon:SetSize(iw, ih)
    self.ItemIcon:SetPos(cx, cy)
end

function PANEL:SetSlotType(slotType)
    self.slotType = slotType
    local path = SlotIcons[slotType]
    if path then
        local mat = Material(path, "smooth noclamp")
        self.Icon:SetMaterial(mat)
        self.Icon:SetImageColor(COL_ICONE)
    end
end

local function setItemMaterial(img, id)
    return ArkInventory_SetItemIcon(img, id)
end

function PANEL:SetItem(itemID)
    self.itemID = itemID
    self.bagQty = nil
    self.bagQtyTxt = nil

    local cfgRarete = ArkItemConfig and itemID and itemID ~= "" and ArkItemConfig[itemID]
    self._rarity = cfgRarete and cfgRarete.rarity or nil

    if self.slotType == "kunai" and itemID and itemID ~= "" then
        local inv = ArkInventory and ArkInventory.GetClientInventory and ArkInventory.GetClientInventory()
        if inv and inv.equipment then
            self.bagQty = inv.equipment.kunai_qty or 1
        end
    end

    if self.bagQty and self.bagQty > 0 then
        self.bagQtyTxt = "x" .. self.bagQty
    end

    if not itemID or itemID == "" then
        self.Aura:SetVisible(false)
        if IsValid(self.ModelPanel) then self.ModelPanel:Remove() end
        self.ModelPanel = nil
        self.ItemIcon:SetVisible(false)
        self.Icon:SetVisible(true)
        return
    end

    local data = ArkItemConfig[itemID]
    self.Aura:SetVisible(false)

    if IsValid(self.ModelPanel) then self.ModelPanel:Remove() end
    self.ModelPanel = nil
    self.ItemIcon:SetVisible(false)

    -- Une icone declaree passe devant le modele (voir cl_chest_slot.lua).
    if data and data.model and not (isstring(data.icon) and data.icon ~= "") then

        if ArkInventory.ForceLoadModel then
            ArkInventory.ForceLoadModel(data.model)
        else
            util.PrecacheModel(data.model)
        end

        self.ModelPanel = vgui.Create("DModelPanel", self)
        self.ModelPanel:Dock(FILL)
        self.ModelPanel:SetModel(data.model)

        self.ModelPanel:SetMouseInputEnabled(false)

        -- Cadrage de la case, repris a l'identique, puis correction propre a
        -- l'objet (ARK_ITEMRENDER).
        ARK_ITEMRENDER.Apply(self.ModelPanel, itemID,
            ARK_ITEMRENDER.ContextDef("equip", data))

        self.ModelPanel:SetZPos(3)
        self.Icon:SetVisible(false)

    else
        setItemMaterial(self.ItemIcon, itemID)
        self.ItemIcon:SetVisible(true)
        self.Icon:SetVisible(false)
    end
end

function PANEL:OnMousePressed(mc)
    if mc == MOUSE_LEFT then
        surface.PlaySound("ark_sound/ark_click.wav")

        local id = self.itemID
        if id ~= "" then


            local drag_pnl = vgui.Create("ArkInventoryEquipSlot")
            drag_pnl:SetSize(self:GetSize())
            drag_pnl:SetItem(id)

            if IsValid(drag_pnl.Base) then drag_pnl.Base:SetVisible(false) end
            if IsValid(drag_pnl.Aura) then drag_pnl.Aura:SetVisible(false) end
            if IsValid(drag_pnl.Icon) then drag_pnl.Icon:SetVisible(false) end

            self.drag_pnl_visual = drag_pnl

            self:MouseCapture(true)
            self:DragMousePress(mc, drag_pnl)
        end

    elseif mc == MOUSE_RIGHT then
        if ArkInventory.IsLocked and ArkInventory.IsLocked() then return end
        local itemID = self.itemID
        if not itemID or itemID == "" then return end

        local slotType = self:GetSlotType() or ""

        local function DoUnequip()
            net.Start("ArkInventory_MoveItem")
                net.WriteString("equip")
                net.WriteString(slotType)
                net.WriteString("bag")
                net.WriteUInt(0, 16)
                net.WriteString(itemID)
                net.WriteUInt(1, 16)
            net.SendToServer()
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")

            if slotType == "vetement" and ArkInventory.ApplyDefaultBody then
                ArkInventory.ApplyDefaultBody()
            end
        end

        -- Masques / accessoires : ouvrir un menu (éditer la position SANS
        -- déséquiper -> preview live sur le modèle porté). Le déséquipement
        -- reste accessible dans le menu. Autres items : déséquip direct.
        local cfg = ArkItemConfig and ArkItemConfig[itemID]
        local isMask = cfg and cfg.equipable == "masque"
        local isAccessory = cfg and cfg.equipable and ArkAccessories and ArkAccessories.IsAccessoryType
            and ArkAccessories.IsAccessoryType(cfg.equipable)

        if cfg and cfg.model and (isMask or isAccessory) then
            local menu = DermaMenu()
            menu:AddOption("Modifier la position", function()
                if isMask and ArkMask_OpenOffsetEditor then
                    ArkMask_OpenOffsetEditor(cfg.model, "perso")
                elseif ArkAccessory_OpenOffsetEditor then
                    ArkAccessory_OpenOffsetEditor(cfg.model, "perso")
                end
            end)

            -- Le MEME editeur, portee SERVEUR : position + echelle valent pour
            -- tous les porteurs de ce modele (offsets globaux, superadmin).
            -- Reservee aux ACCESSOIRES : le rendu des MASQUES ne lit que les
            -- offsets perso, jamais le global. Sur un masque, cette option
            -- ecrivait dans une couche morte et effacait en meme temps
            -- l'override perso de son auteur, en RAM et en base — le masque
            -- sautait a sa position d'origine, definitivement.
            if LocalPlayer():IsSuperAdmin() and not isMask then
                menu:AddOption("Modifier la position (TOUT LE MONDE)", function()
                    if ArkAccessory_OpenOffsetEditor then
                        ArkAccessory_OpenOffsetEditor(cfg.model, "global")
                    end
                end):SetIcon("icon16/world.png")
            end

            menu:AddOption("Déséquiper", DoUnequip)
            ARK_ITEMRENDER.AddMenuOption(menu, itemID)
            menu:Open()
            return
        end

        -- Hors masque/accessoire, le clic droit desequipe directement : c'est le
        -- geste attendu et on n'y touche pas. Sauf pour le compte qui regle les
        -- cadrages, a qui il faut un menu pour atteindre l'editeur depuis la
        -- case d'equipement — elle a son propre cadrage, different des autres.
        if cfg and cfg.model and ARK_ITEMRENDER.CanEdit() then
            local menu = DermaMenu()
            menu:AddOption("Déséquiper", DoUnequip)
            ARK_ITEMRENDER.AddMenuOption(menu, itemID)
            menu:Open()
            return
        end

        DoUnequip()
    end
end

function PANEL:OnMouseReleased(mc)
    if mc ~= MOUSE_LEFT then return end
    self:MouseCapture(false)
    self:DragMouseRelease(mc)

    if IsValid(self.drag_pnl_visual) then
        self.drag_pnl_visual:Remove()
        self.drag_pnl_visual = nil
    end
end

function PANEL:OnRemove()
    if IsValid(self.drag_pnl_visual) then
        self.drag_pnl_visual:Remove()
        self.drag_pnl_visual = nil
    end
    if IsValid(self.ModelPanel) then
        self.ModelPanel:Remove()
        self.ModelPanel = nil
    end
end

-- Fiche au survol : elle suit le curseur, comme dans les cases de coffre.
-- Le panneau fixe qui s'ouvrait au clic disait la meme chose au milieu de
-- l'ecran, loin de l'objet regarde — on lit une description la ou on pointe.
function PANEL:OnCursorEntered()
    local id = self:GetItemID()
    if not id or id == "" then return end

    local carte = ArkInventory and ArkInventory.ItemCard
    if not carte then return end

    -- Le panneau fantome du glisser-deposer est lui aussi une case : sans ce
    -- garde-fou il ouvrirait une fiche collee au curseur pendant tout le trajet.
    if dragndrop and dragndrop.IsDragging and dragndrop.IsDragging() then return end

    carte.Afficher(id, (self.GetQuantity and self:GetQuantity()) or 1, self)
end

function PANEL:OnCursorExited()
    local carte = ArkInventory and ArkInventory.ItemCard
    if carte then carte.Cacher(self) end
end

vgui.Register("ArkInventoryEquipSlot", PANEL, "DPanel")

