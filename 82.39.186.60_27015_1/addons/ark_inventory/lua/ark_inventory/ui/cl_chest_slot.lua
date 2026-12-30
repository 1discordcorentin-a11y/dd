-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_chest_slot.lua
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

-- La rarete porte du sens : on garde sa teinte — le gris, le bleu, le violet et
-- l'or des visuels d'origine — et on la pose sur le lisere, ou elle se lit d'un
-- coup d'oeil au lieu d'un halo au centre de la case.
local RARITY_COL = {
    commun     = Color(146, 160, 181),
    rare       = Color(86, 152, 230),
    epique     = Color(150, 120, 235),
    legendaire = Color(232, 168, 72),
}

-- Couleurs de travail : un coffre aligne soixante cases par frame, aucune n'a le
-- droit d'allouer quoi que ce soit en se dessinant (OPTIMISATION.md).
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

-- L'image de fond reste en place : le fantome du glisser-deposer et le reste du
-- fichier s'appuient dessus. Elle ne dessine simplement plus rien, le fond et le
-- lisere sont peints a la charte.

local FLASH_DUREE = 1.6   -- secondes d'eclairage d'une case touchee par un autre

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

    -- Case que VIENT de toucher un autre joueur dans le meme coffre : elle
    -- s'eclaire de sa couleur, puis s'eteint (voir PANEL:Flasher).
    if pnl._flashT then
        local age = CurTime() - pnl._flashT
        if age >= FLASH_DUREE then
            pnl._flashT = nil
        else
            local a = 1 - age / FLASH_DUREE
            surface.DisableClipping(true)
            RNDX.DrawShadows(r, 0, 0, w, h, Alpha(sc1, pnl._flashCol, 150 * a), S(20), S(30))
            surface.DisableClipping(false)
            RNDX.DrawOutlined(r, 0, 0, w, h, Alpha(sc2, pnl._flashCol, 255 * a), S(2))
        end
    end
end

local PANEL = {}

AccessorFunc(PANEL, "itemID", "ItemID", FORCE_STRING)
AccessorFunc(PANEL, "quantity", "Quantity", FORCE_NUMBER)
AccessorFunc(PANEL, "slotID", "SlotID", FORCE_NUMBER)
AccessorFunc(PANEL, "side", "Side", FORCE_STRING)

local RARITY_TO_SLOT = {
    commun     = "ark_inventory/coffre/slot_inv.png",
    rare       = "ark_inventory/coffre/slot_inv.png",
    epique     = "ark_inventory/coffre/slot_inv.png",
    legendaire = "ark_inventory/coffre/slot_inv.png"
}

function PANEL:Init()
    self:SetSize(91, 91)
    self._lastItemID = nil
    self._hov = 0
    self._rarity = nil

    self.Base = vgui.Create("DImage", self)
    self.Base:Dock(FILL)
    self.Base:SetImage("ark_inventory/coffre/slot_inv.png")
    self.Base:SetMouseInputEnabled(false)
    self.Base:SetZPos(0)

    self.Icon = vgui.Create("DImage", self)
    self.Icon:SetVisible(false)
    self.Icon:SetMouseInputEnabled(false)

    self.QtyLabel = vgui.Create("DLabel", self)
    self.QtyLabel:SetZPos(2)   -- au-dessus de la vignette de l'objet
    self.QtyLabel:SetFont("ArkChest_Qty")
    self.QtyLabel:SetTextColor(COL_TEXTE)
    self.QtyLabel:SetContentAlignment(6)
    self.QtyLabel:SetVisible(false)

    self:Droppable("ArkChestSlot")
    self:Receiver("ArkChestSlot", function(pnl, panels, dropped)
        if not dropped then return end
        local dragged = panels[1]
        if not IsValid(dragged) or dragged == pnl then return end
        if not dragged.GetItemID or dragged:GetItemID() == "" then return end

        local itemID = dragged:GetItemID()
        -- Une case affichee sans compteur vaut UN objet (convention du moteur :
        -- la quantite absente est lue comme 1 partout cote serveur). Envoyer le
        -- zero de l'affichage rendait cette case impossible a deplacer, le
        -- serveur refusant desormais les mouvements de quantite nulle.
        local maxQty = math.max(1, dragged:GetQuantity() or 1)
        local fromSide = dragged:GetSide()
        local toSide = pnl:GetSide()

        local function SendMove(amount)
            if not IsValid(dragged) or not IsValid(pnl) then return end
            if not dragged.GetSlotID or not pnl.GetSlotID then return end

            local slotFrom = dragged:GetSlotID()
            local slotTo = pnl:GetSlotID()

            if ArkChests.CurrentChestData then
                local clientInv = ArkInventory and ArkInventory.GetClientInventory() and ArkInventory.GetClientInventory().bag

                local function UpdateLocalSlot(side, sID, newItem, newQty)
                    if side == "chest" then
                        ArkChests.CurrentChestData[sID] = {item = newItem, qty = newQty}
                    elseif side == "bag" and clientInv then
                        clientInv[sID] = {item = newItem, qty = newQty}
                    end
                end

                local function GetSlotData(side, sID)
                    if side == "chest" then
                        return ArkChests.CurrentChestData[sID] or {}
                    elseif side == "bag" and clientInv then
                        return clientInv[sID] or {}
                    end
                    return {}
                end

                local sourceSlotData = GetSlotData(fromSide, slotFrom)
                local targetSlotData = GetSlotData(toSide, slotTo)

                if sourceSlotData and sourceSlotData.item == itemID then

                    if targetSlotData and targetSlotData.item == itemID and ArkInventoryUtils.IsStackable(itemID) then
                         UpdateLocalSlot(toSide, slotTo, itemID, (targetSlotData.qty or 1) + amount)

                         local rem = (sourceSlotData.qty or 1) - amount
                         if rem <= 0 then
                             UpdateLocalSlot(fromSide, slotFrom, "", 0)
                         else
                             UpdateLocalSlot(fromSide, slotFrom, itemID, rem)
                         end

                    elseif not targetSlotData or not targetSlotData.item or targetSlotData.item == "" then
                        UpdateLocalSlot(toSide, slotTo, itemID, amount)

                        local rem = (sourceSlotData.qty or 1) - amount
                        if rem <= 0 then
                            UpdateLocalSlot(fromSide, slotFrom, "", 0)
                        else
                            UpdateLocalSlot(fromSide, slotFrom, itemID, rem)
                        end

                    elseif amount == (sourceSlotData.qty or 1) then
                        UpdateLocalSlot(toSide, slotTo, sourceSlotData.item, sourceSlotData.qty)
                        UpdateLocalSlot(fromSide, slotFrom, targetSlotData.item, targetSlotData.qty)
                    end

                    if IsValid(ArkChests.Frame) then
                        ArkChests.RefreshUI()
                    end
                end
            end

            net.Start("ArkChest_MoveItem")
                net.WriteString(fromSide)
                net.WriteString(toSide)
                net.WriteUInt(slotFrom, 16)
                net.WriteUInt(slotTo, 16)
                net.WriteString(itemID)
                net.WriteUInt(amount, 16)
            net.SendToServer()
            if ArkChestUI then ArkChestUI.Play("transfer") end
        end

        local targetItemID = pnl:GetItemID()
        local isStackingOnSameItem = (targetItemID and targetItemID ~= "" and targetItemID == itemID and ArkInventoryUtils.IsStackable(itemID))

        local shouldAskQuantity = (fromSide ~= toSide) and (maxQty > 1) and (not isStackingOnSameItem)

        if shouldAskQuantity then
            ArkChestUI.Prompt("Quantité à transférer",
                "Combien d'objets voulez-vous déplacer ? Maximum : " .. maxQty .. ".",
                tostring(maxQty), SendMove, maxQty)
        else

            SendMove(maxQty)
        end
    end)
end

function PANEL:Paint(w, h)
    PaintSlot(self, w, h, self._rarity)
end
-- Par-dessus l'icone : d'autres systemes marquent la case, comme dans le sac (15/11/2026 : peremption des poissons et
-- des plats, ark_peche, point d'accroche ArkInv_DessinerCase).
function PANEL:PaintOver(w, h)
    local id = self:GetItemID()
    if id and id ~= "" then hook.Run("ArkInv_DessinerCase", id, 0, 0, w, h) end
end

--- Eclaire la case de la couleur du joueur qui vient de la changer.
function PANEL:Flasher(col)
    self._flashT = CurTime()
    self._flashCol = col
end

function PANEL:OnMousePressed(mc)
    -- La fiche est dessinee apres toutes les fenetres : laissee ouverte, elle
    -- recouvrirait le menu clic droit et suivrait l'objet en cours de glissement.
    local carte = ArkInventory and ArkInventory.ItemCard
    if carte then carte.Cacher() end

    if mc == MOUSE_LEFT then
        local id = self:GetItemID()
        if not id or id == "" then return end

        local drag_pnl = vgui.Create("ArkChestSlot")
        drag_pnl:SetSize(self:GetSize())
        drag_pnl:SetItem(id, self:GetQuantity())
        drag_pnl:SetSide(self:GetSide())
        drag_pnl:SetSlotID(self:GetSlotID())

        if IsValid(drag_pnl.Base) then drag_pnl.Base:SetVisible(false) end
        if IsValid(drag_pnl.QtyLabel) then drag_pnl.QtyLabel:SetVisible(false) end

        self.drag_pnl_visual = drag_pnl
        self:DragMousePress(mc, drag_pnl)

    elseif mc == MOUSE_RIGHT then
        local id = self:GetItemID()
        if not id or id == "" then return end

        local side = self:GetSide()
        local menu = DermaMenu()
        self._menu = menu   -- referme avec la case (OnRemove)

        -- Le coffre peut se fermer, ou la case changer d'objet, pendant que le menu ou sa boite de dialogue est ouvert :
        -- sans ce controle, erreur Lua dans le premier cas, mauvais objet jete ou detruit dans le second.
        local function CaseInchangee()
            return IsValid(self) and self:GetItemID() == id
        end

        local cfg = ArkItemConfig and ArkItemConfig[id]
        local itemName = (cfg and cfg.name) or id
        -- Meme question que le serveur, posee au meme endroit. Relire
        -- `cfg.boutique` ici laissait le menu proposer « deposer dans le coffre »
        -- sur un animal de compagnie, que le serveur refuse : le joueur voyait
        -- une porte ouverte qui ne l'etait pas.
        local isBoutique = ArkInventoryUtils and ArkInventoryUtils.IsBoutiqueItemBase
            and ArkInventoryUtils.IsBoutiqueItemBase(id) or false
        -- Depuis le sac, la reserve du personnage compte aussi : un exemplaire
        -- lie (achat boutique) sans copie libre a cote ne se depose pas. Cote
        -- coffre, seul l'objet compte : ce qui y est deja n'est plus au personnage.
        local isLie = isBoutique or (ArkInventoryUtils and ArkInventoryUtils.EstLieLocal
            and ArkInventoryUtils.EstLieLocal(id, 1)) or false

        -- Rouleau de technique : objet UNIQUE, insupprimable. Il reste déplaçable
        -- (sac ↔ coffre) mais ne peut être ni jeté ni détruit — cf. sh_scroll_config.lua.
        local isScroll = (ARK_IsScrollItem and ARK_IsScrollItem(id)) or (cfg and cfg.scroll == true) or false

        -- ─── Déplacements en masse ──────────────────────────────────────────
        --
        -- Le serveur choisit la case d'arrivée : le client ne sait pas où ça
        -- tient, et pour « toutes les piles » il n'y a de toute façon pas UNE
        -- case d'arrivée. On n'anticipe donc rien à l'écran — l'affichage bouge
        -- quand le serveur renvoie l'état réel, et jamais avant.
        local function AddMoveOptions()
            local QM = ARK_CHEST_QUICKMOVE
            if not QM then return end   -- sh_chest_net absent : on n'affiche pas un geste mort

            local slotID = self:GetSlotID()
            local qty = self:GetQuantity() or 1
            local towardChest = (side == "bag")
            local dest = towardChest and "le coffre" or "le sac"
            local arrow = towardChest and "icon16/arrow_right.png" or "icon16/arrow_left.png"

            local function Send(mode, amount)
                net.Start("ArkChest_QuickMove")
                    net.WriteString(side)
                    net.WriteUInt(slotID, 16)
                    net.WriteString(id)
                    net.WriteUInt(mode, 8)
                    net.WriteUInt(amount or 0, 16)
                net.SendToServer()
                if ArkChestUI then ArkChestUI.Play("transfer") end
            end

            menu:AddOption("Tout déplacer vers " .. dest, function()
                Send(QM.ALL)
            end):SetIcon(arrow)

            if qty > 1 then
                menu:AddOption("Déplacer la moitié (x" .. math.max(1, math.floor(qty / 2)) .. ")", function()
                    Send(QM.HALF)
                end):SetIcon("icon16/arrow_divide.png")

                menu:AddOption("Déplacer une quantité…", function()
                    ArkChestUI.Prompt("Quantité à transférer",
                        "Combien d'objets voulez-vous déplacer ? Maximum : " .. qty .. ".",
                        tostring(qty), function(amount)
                            -- Borne de confort : le serveur reclampe de toute
                            -- façon sur la pile réellement possédée.
                            Send(QM.AMOUNT, amount)
                        end, qty)
                end):SetIcon("icon16/calculator.png")
            end

            menu:AddOption("Déplacer TOUS les « " .. itemName .. " » vers " .. dest, function()
                Send(QM.ALLSAME)
            end):SetIcon("icon16/bricks.png")

            menu:AddSpacer()
        end

        -- Un objet de boutique n'entre pas dans un coffre : le serveur le refuse
        -- de toute façon. Proposer le geste ne ferait que promettre une action
        -- qui n'aura pas lieu — on dit pourquoi à la place.
        if side == "bag" and isLie then
            menu:AddOption(isBoutique and "Objet boutique (ne se dépose pas)"
                or "Lié à ce personnage (achat boutique)", function() end):SetIcon("icon16/lock.png")
            menu:AddSpacer()
        else
            AddMoveOptions()
        end

        -- ─── Regroupement des piles ─────────────────────────────────────────
        --
        -- Proposé seulement quand il y a réellement de quoi fusionner : au moins
        -- deux piles de cet objet, de ce côté-ci. Ce comptage est du CONFORT
        -- d'affichage — le serveur refait la totalité du calcul sur son propre
        -- état, il ne croit pas un mot de ce qui est compté ici.
        local function AddMergeOption()
            if not ArkInventoryUtils or not ArkInventoryUtils.IsStackable(id) then return end

            local source
            if side == "chest" then
                source = ArkChests.CurrentChestData
            elseif ArkInventory and ArkInventory.GetClientInventory then
                local inv = ArkInventory.GetClientInventory()
                source = inv and inv.bag
            end
            if not source then return end

            local piles = 0
            for _, entry in pairs(source) do
                if entry and entry.item == id then piles = piles + 1 end
            end
            if piles < 2 then return end

            menu:AddOption("Regrouper les « " .. itemName .. " » (" .. piles .. " piles)", function()
                net.Start("ArkChest_MergeStacks")
                    net.WriteString(side)
                    net.WriteString(id)
                net.SendToServer()
                if ArkChestUI then ArkChestUI.Play("transfer") end
            end):SetIcon("icon16/arrow_join.png")

            menu:AddSpacer()
        end

        AddMergeOption()

        if isScroll then
            -- La protection du rouleau porte sur la DESTRUCTION, pas sur le
            -- déplacement : il se glisse déjà librement d'un côté à l'autre. Lui
            -- refuser les gestes ci-dessus n'aurait protégé personne, ça n'aurait
            -- fait qu'obliger le joueur à le traîner à la souris.
            menu:AddOption("Rouleau protégé (ni jeté, ni détruit)", function() end):SetIcon("icon16/lock.png")
            ARK_ITEMRENDER.AddMenuOption(menu, id)
            menu:Open()
            return
        end

        -- Jeter et detruire sont des sorties comme le depot : un objet qui ne
        -- peut pas quitter le personnage n'en propose aucune (le verrou est
        -- deja annonce plus haut).
        if side == "bag" and not isLie then

            menu:AddOption("Jeter l'objet", function()
                if not CaseInchangee() then return end
                local maxQty = self:GetQuantity()
                if maxQty > 1 then
                    ArkChestUI.Prompt("Jeter l'objet", "Quantité à jeter — maximum : " .. maxQty .. ".",
                        tostring(maxQty), function(amt)
                            if not CaseInchangee() then return end
                            net.Start("ArkInventory_DropItem")
                            net.WriteUInt(self:GetSlotID(), 16)
                            net.WriteUInt(amt, 16)
                            net.SendToServer()
                        end, maxQty)
                else
                    net.Start("ArkInventory_DropItem")
                    net.WriteUInt(self:GetSlotID(), 16)
                    net.WriteUInt(1, 16)
                    net.SendToServer()
                end
            end):SetIcon("icon16/arrow_down.png")

            menu:AddOption("Détruire l'objet", function()
                ArkChestUI.Confirm("Détruire l'objet", "Voulez-vous vraiment détruire cet objet ?", "Détruire", function()
                    if not CaseInchangee() then return end
                    net.Start("ArkInventory_DestroyItem")
                    net.WriteUInt(self:GetSlotID(), 16)
                    net.SendToServer()
                end)
            end):SetIcon("icon16/cancel.png")

        elseif side == "chest" then

            if not isBoutique then
                menu:AddOption("Détruire l'objet", function()
                    ArkChestUI.Confirm("Détruire l'objet",
                        "Voulez-vous vraiment détruire cet objet du coffre ?\nCette action est irréversible.",
                        "Détruire", function()
                            if not CaseInchangee() then return end
                            net.Start("ArkChest_DestroyItem")
                            net.WriteUInt(self:GetSlotID(), 16)
                            net.WriteString(id)
                            net.SendToServer()
                        end)
                end):SetIcon("icon16/cancel.png")
            else
                menu:AddOption("Objet boutique (non destructible)", function() end):SetIcon("icon16/lock.png")
            end
        end

        ARK_ITEMRENDER.AddMenuOption(menu, id)

        menu:Open()
    end
end

-- Fiche d'objet au survol — sac ET coffre, c'est le meme panneau de case des
-- deux cotes. L'infobulle Derma d'origine ne pouvait porter que du texte brut :
-- au-dela de trois lignes elle devenait illisible, et dix statistiques n'y
-- tiennent pas. Le rendu vit dans cl_inventory_itemdetails.lua, partage avec le
-- panneau de detail de l'inventaire.
function PANEL:OnCursorEntered()
    local id = self:GetItemID()
    if not id or id == "" then return end

    local carte = ArkInventory and ArkInventory.ItemCard
    if not carte then return end

    -- Le panneau fantome du glisser-deposer est lui aussi une case : sans ce
    -- garde-fou il ouvrirait une fiche collee au curseur pendant tout le trajet.
    if dragndrop and dragndrop.IsDragging and dragndrop.IsDragging() then return end

    -- Dans l'ecran de coffre, la grande colonne centrale est reservee a la
    -- lecture de l'objet. La fiche n'a donc pas a suivre la souris ni a cacher
    -- les cases voisines.
    carte.Afficher(id, self:GetQuantity() or 1, self, nil, "centre_coffre")
end

function PANEL:OnCursorExited()
    local carte = ArkInventory and ArkInventory.ItemCard
    if carte then carte.Cacher(self) end
end

function PANEL:PerformLayout(w, h)
    local iw, ih = w * 0.8, h * 0.8
    if IsValid(self.Icon) then
        self.Icon:SetSize(iw, ih)
        self.Icon:SetPos((w - iw) * 0.5, (h - ih) * 0.5)
    end
    if IsValid(self.ModelPanel) then
        self.ModelPanel:SetSize(w, h)
    end
    -- La boite suit la meme echelle que sa police (ArkUI_Tiny grandit avec la
    -- hauteur d'ecran) : figee a 34x18, elle rognait la quantite au-dela de 1080p.
    -- Bornee par la case elle-meme, qui est dimensionnee par le menu du coffre
    -- sur min(largeur/1920, hauteur/1080) : hors 16:9 ce facteur est plus petit
    -- que le notre, et une boite plus large que sa case deborderait.
    local qw, qh = math.min(S(34), w * 0.55), math.min(S(18), h * 0.34)
    self.QtyLabel:SetSize(qw, qh)
    self.QtyLabel:SetPos(w - qw, h - qh)
end

local function SetItemIcon(img, itemID)
    return ArkInventory_SetItemIcon(img, itemID)
end

function PANEL:SetItem(itemID, quantity)
    self:SetItemID(itemID or "")
    self:SetQuantity(tonumber(quantity) or 0)

    if not itemID or itemID == "" then
        self._lastItemID = nil
        self._rarity = nil
        self.Base:SetImage("ark_inventory/coffre/slot_inv.png")
        if IsValid(self.ModelPanel) then self.ModelPanel:Remove() self.ModelPanel = nil end
        self.Icon:SetVisible(false)
        self.QtyLabel:SetVisible(false)
        return
    end

    if self._lastItemID == itemID then
        if (quantity or 0) > 1 then
            self.QtyLabel:SetText("x" .. quantity)
            self.QtyLabel:SetVisible(true)
        else
            self.QtyLabel:SetVisible(false)
        end
        return
    end
    self._lastItemID = itemID

    local data = ArkItemConfig and ArkItemConfig[itemID] or nil

    -- Feuille medicale nee en jeu : sa fiche n'est pas livree avec l'addon, on
    -- la reclame au serveur. La case se redessinera a la reponse.
    --
    -- Cet appel existait deja dans la case du SAC mais pas ici : un document
    -- depose dans un coffre ne demandait donc jamais sa fiche et restait un
    -- carre vide a vie. Le coffre de l'hopital de Konoha annonçait sept objets
    -- et n'en montrait aucun.
    if not data and ARK_MED_DOCS and ARK_MED_DOCS.Reclamer then
        ARK_MED_DOCS.Reclamer(itemID)
    end

    -- Teinte lue par le lisere de la case (cf. PaintSlot).
    local rarity = data and data.rarity or nil
    self._rarity = rarity
    local slotBg = rarity and RARITY_TO_SLOT[rarity] or "ark_inventory/coffre/slot_inv.png"
    self.Base:SetImage(slotBg)

    if IsValid(self.ModelPanel) then self.ModelPanel:Remove() self.ModelPanel = nil end
    self.Icon:SetVisible(false)

    -- UNE ICONE DECLAREE PASSE DEVANT LE MODELE. Les cases du coffre et du sac
    -- rendent le modele 3D quand l'objet en a un ; une lame longue tenait mal
    -- dans un carre de quelques dizaines de pixels et se voyait a peine — les
    -- katanas de forge « n'apparaissaient nulle part », 18 septembre 2026. Un
    -- objet qui NOMME son icone l'a fait expres : on la montre, et le modele
    -- reste pour tous ceux qui n'en declarent pas.
    if data and data.model and not (isstring(data.icon) and data.icon ~= "")
        and ArkInventory_VignettesDisponibles and ArkInventory_VignettesDisponibles() then
        -- La vignette cuite (cl_item_icon.lua) : plus d'entite ni de passe 3D
        -- par case, plus de modele charge d'un coup a l'ouverture.
        self.ModelPanel = ArkInventory_CreerVignette(self, itemID, data)
        self.ModelPanel:SetZPos(1)
    elseif data and data.model and not (isstring(data.icon) and data.icon ~= "") then
        self.ModelPanel = vgui.Create("DModelPanel", self)
        self.ModelPanel:Dock(FILL)
        self.ModelPanel:SetModel(data.model)
        self.ModelPanel:SetMouseInputEnabled(false)

        -- Cadrage de la case + correction propre a l'objet (ARK_ITEMRENDER).
        -- spin : la case de coffre fait tourner le modele en continu, la
        -- correction d'angle se contente de le decaler sur cette rotation.
        ARK_ITEMRENDER.Apply(self.ModelPanel, itemID,
            ARK_ITEMRENDER.ContextDef("chest", data))
    else
        SetItemIcon(self.Icon, itemID)
        self.Icon:SetVisible(true)
    end

    if (quantity or 0) > 1 then
        self.QtyLabel:SetText("x" .. quantity)
        self.QtyLabel:SetVisible(true)
    else
        self.QtyLabel:SetVisible(false)
    end
end

function PANEL:OnMouseReleased(mc)
    if mc == MOUSE_LEFT then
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
    if IsValid(self._menu) then self._menu:Remove() end
    self._menu = nil

    -- La grille se reconstruit sous le curseur a chaque synchronisation : sans
    -- ca, la fiche d'une case detruite resterait a l'ecran.
    local carte = ArkInventory and ArkInventory.ItemCard
    if carte then carte.Cacher(self) end
end

vgui.Register("ArkChestSlot", PANEL, "DPanel")

