-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_slot_main.lua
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

-- La rarete porte du sens : on garde sa teinte — le gris, le bleu, le violet et
-- l'or des visuels d'origine — et on la pose sur le lisere, ou elle se lit d'un
-- coup d'oeil au lieu d'un halo au centre de la case.
local RARITY_COL = {
    commun     = Color(146, 160, 181),
    rare       = Color(86, 152, 230),
    epique     = Color(150, 120, 235),
    legendaire = Color(232, 168, 72),
}

-- Couleurs de travail : la grille aligne des dizaines de cases par frame, aucune
-- n'a le droit d'allouer quoi que ce soit en se dessinant (OPTIMISATION.md).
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

AccessorFunc(PANEL, "itemID", "ItemID", FORCE_STRING)

local function SetItemIcon(img, id)
    return ArkInventory_SetItemIcon(img, id)
end

local function FindEmptyBagSlot()
    local inv = ArkInventory and ArkInventory.GetClientInventory and ArkInventory.GetClientInventory() or nil
    local bag = inv and inv.bag or {}
    local used = {}
    local maxIndex = 0
    for k, v in pairs(bag) do
        if isnumber(k) then
            used[k] = true
            if k > maxIndex then maxIndex = k end
        end
    end
    for i = 1, math.max(maxIndex, 24) do
        if not used[i] then return i end
    end
    return maxIndex + 1
end

local RARITY_TO_SLOT = {
    commun     = "ark_inventairev2/ark_commun_slot.png",
    rare       = "ark_inventairev2/ark_rare_slot.png",
    epique     = "ark_inventairev2/ark_epic_slot.png",
    legendaire = "ark_inventairev2/ark_legend_slot.png"
}

function PANEL:Init()
    self._hov = 0
    self._rarity = nil

    self.Base = vgui.Create("DImage", self)
    self.Base:Dock(FILL)
    local slotMat = Material("ark_inventairev2/ark_slot_equipement.png", "smooth noclamp")
    self.Base:SetMaterial(slotMat)
    self.Base:SetMouseInputEnabled(false)
    self.Base:SetZPos(0)

    self.Overlay = vgui.Create("DImage", self)
    self.Overlay:Dock(FILL)
    self.Overlay:SetZPos(1)
    self.Overlay:SetMouseInputEnabled(false)
    self.Overlay:SetVisible(false)

    self.Icon = vgui.Create("DImage", self)
    local katMat = Material("ark_inventairev2/equip/ark_katana.png", "smooth noclamp")
    self.Icon:SetMaterial(katMat)
    self.Icon:SetImageColor(COL_ICONE)
    self.Icon:SetMouseInputEnabled(false)
    self.Icon:SetZPos(2)

    self.ItemIcon = vgui.Create("DImage", self)
    self.ItemIcon:SetVisible(false)
    self.ItemIcon:SetMouseInputEnabled(false)
    self.ItemIcon:SetZPos(3)

    self.ModelPanel = nil
    self.drag_pnl_visual = nil

    self:Droppable("ArkInventorySlot")
    self:Receiver("ArkInventorySlot", function(pnl, panels, dropped)
        if not dropped then return end
        if ArkInventory.IsLocked and ArkInventory.IsLocked() then return end
        local dragged = panels[1]
        if not IsValid(dragged) then return end
        if not dragged.GetItemID or dragged:GetItemID() == "" then return end

        local itemID = dragged:GetItemID()

        if dragged.GetSlotID then

            local cfg = ArkItemConfig and ArkItemConfig[itemID]
            local qty = dragged.GetQuantity and (dragged:GetQuantity() or 1) or 1

            if cfg and (cfg.isSword or cfg.isCanne) then

                net.Start("ArkInventory_MoveItem")
                    net.WriteString("bag")
                    net.WriteUInt(dragged:GetSlotID() or 0, 16)
                    net.WriteString("main")
                    net.WriteUInt(0, 16)
                    net.WriteString(itemID or "")
                    net.WriteUInt(qty, 16)
                net.SendToServer()
            elseif cfg and cfg.equipable and cfg.equipable ~= "" then

                net.Start("ArkInventory_MoveItem")
                    net.WriteString("bag")
                    net.WriteUInt(dragged:GetSlotID() or 0, 16)
                    net.WriteString("equip")
                    net.WriteString(cfg.equipable)
                    net.WriteString(itemID or "")
                    net.WriteUInt(qty, 16)
                net.SendToServer()
            else
                surface.PlaySound("buttons/button10.wav")
                return
            end
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")

        elseif dragged.GetSlotType then

            net.Start("ArkInventory_MoveItem")
                net.WriteString("equip")
                net.WriteString(dragged:GetSlotType() or "")
                net.WriteString("main")
                net.WriteUInt(0, 16)
                net.WriteString(itemID or "")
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
end

function PANEL:PerformLayout(w, h)
    if not IsValid(self.Icon) or not IsValid(self.ItemIcon) then return end
    local sw, sh = ArkInventoryUI.CalcSize({w = 78, h = 78})
    local iw, ih = sw, sh

    self.Icon:SetSize(iw, ih)
    self.Icon:SetPos((w - iw) * 0.5, (h - ih) * 0.5)

    self.ItemIcon:SetSize(iw, ih)
    self.ItemIcon:SetPos((w - iw) * 0.5, (h - ih) * 0.5)

    if IsValid(self.ModelPanel) then
        self.ModelPanel:SetSize(w, h)
    end
end

function PANEL:SetItem(itemID)
    self.itemID = itemID or ""

    if IsValid(self.Overlay) then self.Overlay:SetVisible(false) end
    if IsValid(self.ModelPanel) then self.ModelPanel:Remove() self.ModelPanel = nil end
    self.ItemIcon:SetVisible(false)
    self.Icon:SetVisible(true)

    if self.itemID == "" then
        self._rarity = nil
        return
    end

    local cfg = ArkItemConfig and ArkItemConfig[self.itemID] or nil

    -- Teinte lue par le lisere de la case (cf. PaintSlot).
    local rarity = cfg and cfg.rarity or nil
    self._rarity = rarity
    if rarity and RARITY_TO_SLOT[rarity] then
        if IsValid(self.Overlay) then
            local mat = Material(RARITY_TO_SLOT[rarity], "smooth noclamp")
            self.Overlay:SetMaterial(mat)
            self.Overlay:SetAlpha(160)
            self.Overlay:SetVisible(true)
        end
    end

    -- UNE ICONE DECLAREE PASSE DEVANT LE MODELE. Les cases du coffre et du sac
    -- rendent le modele 3D quand l'objet en a un ; une lame longue tenait mal
    -- dans un carre de quelques dizaines de pixels et se voyait a peine — les
    -- katanas de forge « n'apparaissaient nulle part », 18 septembre 2026. Un
    -- objet qui NOMME son icone l'a fait expres : on la montre, et le modele
    -- reste pour tous ceux qui n'en declarent pas.
    if cfg and cfg.model and not (isstring(cfg.icon) and cfg.icon ~= "") then

        self.ModelPanel = vgui.Create("DModelPanel", self)
        self.ModelPanel:Dock(FILL)

        local modelToUse = cfg.model

        if ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(self.itemID) then
            local ply = LocalPlayer()
            local skin = ply:GetNWString("Ark_KatanaSkinModel", "")
            if skin ~= "" then modelToUse = skin end
        end

        self.ModelPanel:SetModel(modelToUse)
        self.ModelPanel:SetMouseInputEnabled(false)
        self.ModelPanel:SetZPos(4)

        -- Cadrage de la case + correction propre a l'objet (ARK_ITEMRENDER).
        -- Sans correction enregistree, le rendu est celui d'avant, a l'identique.
        ARK_ITEMRENDER.Apply(self.ModelPanel, self.itemID,
            ARK_ITEMRENDER.ContextDef("main", cfg))
        self.Icon:SetVisible(false)
    else

        SetItemIcon(self.ItemIcon, self.itemID)
        self.ItemIcon:SetVisible(true)
        self.Icon:SetVisible(false)
    end

end

function PANEL:OnMousePressed(mc)
    if mc == MOUSE_LEFT then
        local id = self.itemID

        local drag_pnl = vgui.Create("ArkInventoryMainSlot")
        drag_pnl:SetSize(self:GetSize())
        drag_pnl:SetItem(id)

        if IsValid(drag_pnl.Base) then drag_pnl.Base:SetVisible(false) end
        if IsValid(drag_pnl.Overlay) then drag_pnl.Overlay:SetVisible(false) end
        if IsValid(drag_pnl.Icon) then drag_pnl.Icon:SetVisible(false) end

        self.drag_pnl_visual = drag_pnl

        self:MouseCapture(true)
        self:DragMousePress(mc, drag_pnl)

    elseif mc == MOUSE_RIGHT then
        if ArkInventory.IsLocked and ArkInventory.IsLocked() then return end
        if not self.itemID or self.itemID == "" then return end

        local itemID = self.itemID
        local menu = DermaMenu()

        if ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(itemID) then
            menu:AddOption("Changer de skin", function()
                RunConsoleCommand("ark_boutique_open_katana_skins")
            end)
            menu:AddOption("Modifier la position", function()
                if ArkKatana_OpenOffsetEditor then
                    ArkKatana_OpenOffsetEditor()
                end
            end)
        end

        local itemCfg = ArkItemConfig and ArkItemConfig[itemID]
        if itemCfg and itemCfg.isSword
           and not (ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(itemID)) then
            menu:AddOption("Modifier la position", function()
                if ArkSword_OpenOffsetEditor then
                    ArkSword_OpenOffsetEditor(itemID)
                end
            end)
        end

        -- Accessoires (accessoire/chapeau/sac_a_dos/animal) : éditeur de
        -- position en mode PERSO (par personnage, visible par tous).
        if itemCfg and itemCfg.model and itemCfg.equipable
            and ArkAccessories and ArkAccessories.IsAccessoryType
            and ArkAccessories.IsAccessoryType(itemCfg.equipable) then
            menu:AddOption("Modifier la position", function()
                if ArkAccessory_OpenOffsetEditor then
                    ArkAccessory_OpenOffsetEditor(itemCfg.model, "perso")
                elseif ARK_OffsetGlobalPanel_OpenForItem then
                    ARK_OffsetGlobalPanel_OpenForItem("perso", itemCfg.model)
                end
            end)
        end

        -- Masques (boutique / NPC) : éditeur gizmo dédié, PERSO (par perso)
        if itemCfg and itemCfg.model and itemCfg.equipable == "masque" then
            menu:AddOption("Modifier la position", function()
                if ArkMask_OpenOffsetEditor then
                    ArkMask_OpenOffsetEditor(itemCfg.model, "perso")
                end
            end)
        end

        menu:AddOption("Déséquiper", function()
            local freeSlot = FindEmptyBagSlot()
            if not freeSlot then
                LocalPlayer():ChatPrint("Inventaire plein !")
                return
            end
            net.Start("ArkInventory_MoveItem")
                net.WriteString("main")
                net.WriteUInt(0, 16)
                net.WriteString("bag")
                net.WriteUInt(freeSlot, 16)
                net.WriteString(itemID or "")
                net.WriteUInt(1, 16)
            net.SendToServer()
        end)

        ARK_ITEMRENDER.AddMenuOption(menu, itemID)

        menu:Open()
    end
end

function PANEL:OnMouseReleased(mc)
    if mc == MOUSE_LEFT then
        self:MouseCapture(false)
        self:DragMouseRelease(mc)

        if IsValid(self.drag_pnl_visual) then
            self.drag_pnl_visual:Remove()
            self.drag_pnl_visual = nil
        end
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

vgui.Register("ArkInventoryMainSlot", PANEL, "DPanel")

