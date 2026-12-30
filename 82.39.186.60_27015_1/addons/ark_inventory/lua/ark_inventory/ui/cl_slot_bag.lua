-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_slot_bag.lua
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
local COL_DANGER = Color(226, 84, 84)

-- La rarete porte du sens : on garde sa teinte — le gris, le bleu, le violet et
-- l'or des visuels d'origine — et on la pose sur le lisere, ou elle se lit d'un
-- coup d'oeil au lieu d'un halo au centre de la case.
local RARITY_COL = {
    commun     = Color(146, 160, 181),
    rare       = Color(86, 152, 230),
    epique     = Color(150, 120, 235),
    legendaire = Color(232, 168, 72),
}

-- Couleurs de travail : le sac aligne des dizaines de cases par frame, aucune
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

-- ── Poser un parchemin au sol : motif + controle du ticket RMJ ─────────────────
-- Demande de Slayn (01/08/2026). Un rouleau porte l acces a une technique : on veut
-- savoir POURQUOI il change de mains, et refuser tout echange/vente qui n a pas ete
-- valide par un Responsable MJ. Le serveur revalide tout (cf. sv_inventory_net.lua).
function ARK_Scroll_OpenDropDialog(slotID, itemID)
    local UI=ARK_PAPIER
    if not UI then return end
    local cid=LocalPlayer():GetNWInt("CharacterId",0)
    local root,b=UI.Frame("Poser un parchemin",620,440)
    local s=UI.S
    UI.Label(b,"Indique le motif du dépôt. Il sera consultable par le staff.",s(28),s(68),b:GetWide()-s(56),s(55))
    local motif=UI.Input(b,"",s(28),s(129),b:GetWide()-s(56),s(42))
    motif:SetPlaceholderText("Motif : 10 caractères minimum")
    local trade,ticket=false,false
    UI.Button(b,function() return trade and "Échange / vente : oui" or "Échange / vente : non" end,s(28),s(192),b:GetWide()-s(56),s(42),function() trade=not trade end)
    local ticketButton=UI.Button(b,function() return ticket and "Ticket validé par un RMJ : oui" or "Ticket validé par un RMJ : non" end,s(28),s(244),b:GetWide()-s(56),s(42),function() ticket=not ticket end)
    ticketButton.Think=function(self) self:SetVisible(trade) end
    ticketButton:SetVisible(false)
    local message=UI.Label(b,"",s(28),s(297),b:GetWide()-s(56),s(46))
    message:SetTextColor(Color(135,35,25))
    UI.Button(b,"Poser au sol",s(28),s(360),b:GetWide()-s(56),s(42),function()
        local inv=ArkInventory and ArkInventory.ClientData
        local pile=inv and inv.bag and inv.bag[slotID]
        if LocalPlayer():GetNWInt("CharacterId",0)~=cid or not pile or pile.item~=itemID then message:SetText("Le parchemin a changé de case ou de personnage.") return end
        local text=string.Trim(motif:GetValue() or "")
        if #text<10 or #text>500 then message:SetText("Le motif doit contenir entre 10 et 500 caractères.") return end
        if trade and not ticket then message:SetText("Un échange ou une vente exige un ticket validé par un RMJ.") return end
        net.Start("ArkScroll_DropWithReason")
        net.WriteUInt(slotID,16) net.WriteString(text) net.WriteBool(trade) net.WriteBool(ticket)
        net.SendToServer()
        root:Remove()
    end)
end
INVENTORY_WEAPON_ANGLE = Angle(0, 90, 0)
INVENTORY_WEAPON_POS   = Vector(0, 0, 30)

local PANEL = {}

AccessorFunc(PANEL, "itemID", "ItemID", FORCE_STRING)
AccessorFunc(PANEL, "quantity", "Quantity", FORCE_NUMBER)
AccessorFunc(PANEL, "slotID", "SlotID", FORCE_NUMBER)

local RARITY_TO_SLOT = {
    commun     = "ark_inventairev2/ark_commun_slot.png",
    rare       = "ark_inventairev2/ark_rare_slot.png",
    epique     = "ark_inventairev2/ark_epic_slot.png",
    legendaire = "ark_inventairev2/ark_legend_slot.png"
}

function PANEL:Init()
    local s = ArkInventoryUI and ArkInventoryUI.Scale or 1
    self:SetSize(91 * s, 91 * s)
    self._hov = 0
    self._rarity = nil

    self.drag_pnl_visual = nil

    self.Base = vgui.Create("DImage", self)
    self.Base:Dock(FILL)
    self.Base:SetImage("ark_inventairev2/ark_bagemptyslot.png")
    self.Base:SetMouseInputEnabled(false)
    self.Base:SetZPos(0)

    self.Icon = vgui.Create("DImage", self)
    self.Icon:SetVisible(false)
    self.Icon:SetMouseInputEnabled(false)
    self.Icon:SetZPos(1)

    self.ModelPanel = nil

    self.QtyLabel = vgui.Create("DLabel", self)
    self.QtyLabel:SetFont("ArkUI_Small")
    self.QtyLabel:SetTextColor(COL_TEXTE)
    self.QtyLabel:SetContentAlignment(6)
    self.QtyLabel:SetVisible(false)
    self.QtyLabel:SetZPos(2)

    self:Droppable("ArkInventorySlot")
    self:Receiver("ArkInventorySlot", function(pnl, panels, dropped)
        if not dropped then return end
        if ArkInventory.IsLocked and ArkInventory.IsLocked() then return end
        local dragged = panels[1]
        if not IsValid(dragged) or dragged == pnl then return end
        if not dragged.GetItemID or dragged:GetItemID() == "" then return end

        local itemID = dragged:GetItemID()

        if dragged.GetSlotID then
            net.Start("ArkInventory_MoveItem")
                net.WriteString("bag")
                net.WriteUInt(dragged:GetSlotID() or 0, 16)
                net.WriteString("bag")
                net.WriteUInt(pnl:GetSlotID() or 0, 16)
                net.WriteString(itemID or "")
                net.WriteUInt(dragged.GetQuantity and (dragged:GetQuantity() or 1) or 1, 16)
            net.SendToServer()

        elseif dragged.GetSlotType then
            net.Start("ArkInventory_MoveItem")
                net.WriteString("equip")
                net.WriteString(dragged:GetSlotType() or "")
                net.WriteString("bag")
                net.WriteUInt(pnl:GetSlotID() or 0, 16)
                net.WriteString(itemID or "")
                net.WriteUInt(1, 16)
            net.SendToServer()
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")

            if dragged:GetSlotType() == "vetement" and ArkInventory.ApplyDefaultBody then
                ArkInventory.ApplyDefaultBody()
            end

        else
            net.Start("ArkInventory_MoveItem")
                net.WriteString("main")
                net.WriteUInt(0, 16)
                net.WriteString("bag")
                net.WriteUInt(pnl:GetSlotID() or 0, 16)
                net.WriteString(itemID or "")
                net.WriteUInt(1, 16)
            net.SendToServer()
        end
    end)
end

function PANEL:Paint(w, h)
    PaintSlot(self, w, h, self._rarity)
end

function PANEL:PerformLayout(w, h)
    local s = ArkInventoryUI and ArkInventoryUI.Scale or 1
    local iw, ih = 71 * s, 76 * s
    if IsValid(self.Icon) then
        self.Icon:SetSize(iw, ih)
        self.Icon:SetPos((w - iw) * 0.5, (h - ih) * 0.5)
    end
    if IsValid(self.ModelPanel) then
        self.ModelPanel:SetSize(w, h)
    end
    self.QtyLabel:SetSize(34 * s, 18 * s)
    self.QtyLabel:SetPos(w - 34 * s, h - 18 * s)
end

local function SetItemIcon(img, itemID)
    return ArkInventory_SetItemIcon(img, itemID)
end

function PANEL:SetItem(itemID, quantity)
    self:SetItemID(itemID or "")
    self:SetQuantity(tonumber(quantity) or 0)

    if not itemID or itemID == "" then
        self._rarity = nil
        self.Base:SetImage("ark_inventairev2/ark_bagemptyslot.png")
        if IsValid(self.Overlay) then self.Overlay:SetVisible(false) end
        if IsValid(self.ModelPanel) then self.ModelPanel:Remove() self.ModelPanel = nil end
        self.Icon:SetVisible(false)
        self.QtyLabel:SetVisible(false)
        return
    end

    local data = ArkItemConfig and ArkItemConfig[itemID] or nil

    -- Feuille medicale nee en jeu : sa fiche n'est pas livree avec l'addon, on
    -- la reclame au serveur. La case se redessinera a la reponse.
    if not data and ARK_MED_DOCS and ARK_MED_DOCS.Reclamer then
        ARK_MED_DOCS.Reclamer(itemID)
    end

    -- Teinte lue par le lisere de la case (cf. PaintSlot).
    local rarity = data and data.rarity or nil
    self._rarity = rarity

    self.Base:SetImage("ark_inventairev2/ark_bagequipslot.png")

    if rarity and RARITY_TO_SLOT[rarity] then
        if not IsValid(self.Overlay) then
            self.Overlay = vgui.Create("DImage", self)
            self.Overlay:Dock(FILL)
            self.Overlay:SetZPos(0.5)
            self.Overlay:SetMouseInputEnabled(false)
        end

        local mat = Material(RARITY_TO_SLOT[rarity], "smooth noclamp")
        self.Overlay:SetMaterial(mat)
        self.Overlay:SetAlpha(160)
        self.Overlay:SetVisible(true)
    else
        if IsValid(self.Overlay) then self.Overlay:SetVisible(false) end
    end

    if IsValid(self.ModelPanel) then self.ModelPanel:Remove() self.ModelPanel = nil end
    self.Icon:SetVisible(false)

    -- Une icone declaree passe devant le modele (voir cl_chest_slot.lua).
    if data and data.model and not (isstring(data.icon) and data.icon ~= "") then

        self.ModelPanel = vgui.Create("DModelPanel", self)
        self.ModelPanel:Dock(FILL)

        local modelToUse = data.model

        if ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(itemID) then
            local ply = LocalPlayer()
            local skin = ply:GetNWString("Ark_KatanaSkinModel", "")
            if skin ~= "" then modelToUse = skin end
        end

        if ArkInventory.ForceLoadModel then
            ArkInventory.ForceLoadModel(modelToUse)
        else
            util.PrecacheModel(modelToUse)
        end

        self.ModelPanel:SetModel(modelToUse)
        self.ModelPanel:SetMouseInputEnabled(false)

        -- Cadrage de la case, repris a l'identique de ce qui etait ecrit ici,
        -- puis correction propre a l'objet (ARK_ITEMRENDER). Sans correction
        -- enregistree le rendu ne change pas d'un pixel.
        ARK_ITEMRENDER.Apply(self.ModelPanel, itemID,
            ARK_ITEMRENDER.ContextDef("bag", data))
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

function PANEL:OnMousePressed(mc)
    if mc == MOUSE_LEFT then
        surface.PlaySound("ark_sound/ark_click.wav")

        local id = self:GetItemID()
        if not id or id == "" then return end


        self:MouseCapture(true)

        local drag_pnl = vgui.Create("ArkInventoryBagSlot")
        drag_pnl:SetSize(self:GetSize())

        drag_pnl:SetItem(id, self:GetQuantity())

        if IsValid(drag_pnl.Base) then drag_pnl.Base:SetVisible(false) end
        if IsValid(drag_pnl.QtyLabel) then drag_pnl.QtyLabel:SetVisible(false) end

        self.drag_pnl_visual = drag_pnl

        self:DragMousePress(mc, drag_pnl)

    elseif mc == MOUSE_RIGHT then
        if ArkInventory.ViewMode then
            if not ArkInventory.ViewCanEdit then return end
            local itemID = self:GetItemID()
            if not itemID or itemID == "" then return end
            local slotID = self:GetSlotID()
            local cfg = ArkItemConfig and ArkItemConfig[itemID]
            local itemName = (cfg and cfg.name) or itemID

            local menu = DermaMenu()
            menu:AddOption("Supprimer cet objet", function()
                Derma_Query(
                    "Supprimer définitivement « " .. itemName .. " » de l'inventaire de ce personnage ?",
                    "Confirmation",
                    "Supprimer", function()
                        local info = ArkInventory.ViewInfo or {}
                        net.Start("ARK_InvView_DeleteItem")
                            net.WriteUInt(info.charId or 0, 32)
                            net.WriteUInt(slotID or 0, 16)
                        net.SendToServer()
                        surface.PlaySound("ark_sound/ark_click.wav")
                    end,
                    "Annuler")
            end):SetIcon("icon16/cross.png")
            menu:Open()
            return
        end

        if ArkInventory.IsLocked and ArkInventory.IsLocked() then return end
        local itemID = self:GetItemID()
        if not itemID or itemID == "" then return end

        local slotID = self:GetSlotID()
        local maxQty = self:GetQuantity()
        local itemCfg = ArkItemConfig[itemID]

        -- Rouleau de technique : objet UNIQUE, insupprimable. Les options destructrices
        -- (Jeter / Détruire / Vendre) sont retirées du menu ; le serveur les refuse aussi.
        local isScroll = (ARK_IsScrollItem and ARK_IsScrollItem(itemID)) or (itemCfg and itemCfg.scroll == true) or false

        local menu = DermaMenu()

        if itemCfg and itemCfg.consommable then
            menu:AddOption("Consommer", function()
                net.Start("ArkInventory_ConsumeItem")
                net.WriteUInt(slotID, 16)
                net.SendToServer()
            end)
        end

        -- ── UNE ACTION PROPRE A L'OBJET ────────────────────────────────────
        --
        --  Certains objets ne se « consomment » pas : ils s'appliquent a autre
        --  chose. Une fiole de poison s'enduit sur la lame equipee, et le
        --  libelle doit le dire — « Consommer » laisserait croire qu'on la boit.
        --
        --  LE LIBELLE ET LE MESSAGE VIENNENT DE LA FICHE, pas d'ici. L'inventaire
        --  n'a pas a connaitre la fiole, ni le katana, ni l'alchimie : il pose
        --  l'option que l'objet declare et envoie le message que l'objet nomme.
        --  Le prochain objet de ce genre n'aura pas une ligne a ajouter ici.
        --
        --  MEME ERGONOMIE QUE « Consommer » : meme menu, meme clic droit, meme
        --  envoi d'un simple numero de case. Le serveur decide de tout le reste.
        if itemCfg and istable(itemCfg.action)
           and isstring(itemCfg.action.libelle) and isstring(itemCfg.action.message) then
            menu:AddOption(itemCfg.action.libelle, function()
                -- ETAPE 1 : le clic est parti. Muet sauf si on le demande.
                local cv = GetConVar("ark_craft_enduit_debug_cl")
                if cv and cv:GetBool() then
                    print(string.format("[enduit:1] clic « %s » sur %s, case %d",
                        itemCfg.action.libelle, tostring(itemID), slotID))
                end
                net.Start(itemCfg.action.message)
                net.WriteUInt(slotID, 16)
                net.SendToServer()
            end)
        end

        -- Feuille medicale (ordonnance, facture) : elle se LIT. Le drapeau vient
        -- du catalogue, que ark_medical remplit a la volee pour ces objets nes
        -- en jeu.
        -- Feuille medicale : elle se LIT, et c'est tout ce qu'un sac permet.
        --
        -- Le sang, lui, n'a rien a faire ici : un tube s'analyse SUR LA MACHINE
        -- du laboratoire, une poche s'observe au meme endroit, et une
        -- transfusion se pose AU CHEVET depuis le dossier du patient. Les
        -- coller dans un clic droit d'inventaire faisait faire de la medecine
        -- depuis son sac, n'importe ou.
        if itemCfg and itemCfg.document
            and itemCfg.document ~= "ech" and itemCfg.document ~= "san" then
            local libelle = "Lire l'ordonnance"
            if itemCfg.document == "fac" then libelle = "Lire la facture"
            elseif itemCfg.document == "ana" then libelle = "Lire l'analyse"
            end
            menu:AddOption(libelle, function()
                if ARK_MED_DOCS and ARK_MED_DOCS.Lire then
                    ARK_MED_DOCS.Lire(slotID)
                end
            end):SetIcon("icon16/page_white_text.png")
        end

        if itemCfg and itemCfg.scroll then
            menu:AddOption("Ouvrir le Rouleau", function()
                net.Start("ARK_Scroll_RequestOpen")
                net.WriteUInt(slotID, 16)
                net.SendToServer()
            end)
        end

        -- Point d'extension : un addon peut ajouter ses propres actions de case
        -- (le cahier de l'academie s'y branche) sans que ce fichier ait a
        -- connaitre chaque systeme. Le serveur revalide toute action recue.
        hook.Run("ARK_InventorySlotMenu", menu, slotID, itemID)

        if maxQty > 1 then
            menu:AddOption("Diviser", function()
                Derma_StringRequest(
                    "Diviser le paquet",
                    "Combien d'objets voulez-vous séparer ? (Max: " .. (maxQty - 1) .. ")",
                    "1",
                    function(text)
                        local val = tonumber(text)
                        if not val then return end
                        val = math.floor(val)
                        if val <= 0 or val >= maxQty then
                            LocalPlayer():ChatPrint("Quantité invalide.")
                            return
                        end

                        net.Start("ArkInventory_SplitItem")
                        net.WriteUInt(slotID, 16)
                        net.WriteUInt(val, 16)
                        net.SendToServer()
                    end
                )
            end)
        end

        if ArkHDV and ArkHDV.ShowSellPopup and not isScroll then
            -- ArkInventory.IsBoutiqueItem vit dans un fichier `sv_` : cote client
            -- elle est nil, et ce test rendait donc TOUJOURS faux. « Vendre a
            -- l'HDV » s'affichait sur les objets de boutique, que sv_hdv_core
            -- refuse. La moitie partagee du verrou, elle, existe des deux cotes.
            -- EstLieLocal ajoute la reserve du personnage : un exemplaire achete
            -- en boutique et lie a lui ne se vend pas plus que l'objet verrouille.
            local isBoutique = ArkInventoryUtils and ArkInventoryUtils.EstLieLocal
                and ArkInventoryUtils.EstLieLocal(itemID, 1)
            if not isBoutique then
                menu:AddOption("Vendre à l'HDV", function()
                    surface.PlaySound("ark_sound/ark_click.wav")
                    ArkHDV.ShowSellPopup(slotID, itemID, maxQty)
                end)
            end
        end

        if isScroll then
            -- Poser un parchemin au sol reste POSSIBLE (echange en main propre, scene RP)
            -- mais jamais en silence : motif obligatoire + declaration du ticket RMJ.
            menu:AddOption("📜 Poser au sol (motif obligatoire)", function()
                ARK_Scroll_OpenDropDialog(slotID, itemID)
            end):SetIcon("icon16/page_go.png")
            menu:AddOption("Rouleau protégé : ni détruit, ni vendu", function() end):SetIcon("icon16/lock.png")
            ARK_ITEMRENDER.AddMenuOption(menu, itemID)
            menu:Open()
            return
        end

        menu:AddOption("Jeter", function()
            if itemCfg and itemCfg.stackable and maxQty > 1 then
                Derma_StringRequest(
                    "Jeter l'objet",
                    "Quantité à jeter (1 - " .. maxQty .. ")",
                    "1",
                    function(text)
                        local val = tonumber(text)
                        if not val then return end

                        val = math.Clamp(math.floor(val), 1, maxQty)

                        net.Start("ArkInventory_DropItem")
                        net.WriteUInt(slotID, 16)
                        net.WriteUInt(val, 16)
                        net.SendToServer()
                    end
                )
            else
                net.Start("ArkInventory_DropItem")
                net.WriteUInt(slotID, 16)
                net.WriteUInt(1, 16)
                net.SendToServer()
            end
        end)

        menu:AddOption("Détruire", function()
            Derma_Query("Voulez-vous vraiment détruire cet objet ? Cette action est irréversible.", "Confirmation", "Détruire", function()
                net.Start("ArkInventory_DestroyItem")
                net.WriteUInt(slotID, 16)
                net.SendToServer()
            end, "Annuler")
        end)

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

            -- Le MEME editeur, portee SERVEUR : position + echelle valent pour
            -- tous les porteurs de ce modele. La couche globale existait cote
            -- serveur (offsets par modele, superadmin) mais aucun menu ne
            -- l'ouvrait — le staff placait un accessoire pour lui seul en
            -- croyant le placer pour tout le monde.
            if LocalPlayer():IsSuperAdmin() then
                menu:AddOption("Modifier la position (TOUT LE MONDE)", function()
                    if ArkAccessory_OpenOffsetEditor then
                        ArkAccessory_OpenOffsetEditor(itemCfg.model, "global")
                    end
                end):SetIcon("icon16/world.png")
            end
        end

        -- Masques (boutique / NPC) : éditeur gizmo dédié, PERSO (par perso)
        if itemCfg and itemCfg.model and itemCfg.equipable == "masque" then
            menu:AddOption("Modifier la position", function()
                if ArkMask_OpenOffsetEditor then
                    ArkMask_OpenOffsetEditor(itemCfg.model, "perso")
                end
            end)

            -- PAS d'option « TOUT LE MONDE » sur un MASQUE.
            --
            -- Le rendu des masques ne lit QUE les offsets perso : il n'appelle
            -- jamais la resolution qui consulte le global. Sauvegarder en
            -- portee globale ecrivait donc dans une couche que personne ne lit
            -- — et, pire, cette sauvegarde efface au passage l'override PERSO
            -- de son auteur, en RAM ET en base. Le staff voyait son masque
            -- bouger pendant l'edition, lisait « Sauvegarde pour tout le
            -- monde », puis le masque sautait a sa place d'origine chez lui
            -- comme chez les autres, definitivement.
            --
            -- L'option reste disponible sur les ACCESSOIRES, dont le rendu lit
            -- bien le global.
        end

        ARK_ITEMRENDER.AddMenuOption(menu, itemID)

        menu:Open()
    end
end

function PANEL:OnMouseReleased(mc)
    if mc == MOUSE_LEFT then
        self:MouseCapture(false)
        local dropped_ok = self:DragMouseRelease(mc)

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

vgui.Register("ArkInventoryBagSlot", PANEL, "DPanel")

