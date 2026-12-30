-- oink.industries
-- lua source: addons/ark_shop/lua/ark_vetements/cl_shop.lua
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

ArkShop = ArkShop or {}

-- Charte ARK_UI. RNDX directement : ark_ui se charge APRÈS cet addon, donc la
-- globale ARK_UI n'existe pas quand ce fichier est lu. Les polices, elles, sont
-- de simples chaînes résolues au moment du dessin, quand ark_ui les a créées.
local RNDX = include("rndx.lua")
-- Cet écran est dessiné pour 1080p et suit la hauteur d'écran, exactement comme
-- les polices ArkUI_* : rayons, hauteurs de ligne, marges et positions de texte
-- passent TOUS par SR. Un seul facteur pour la mise en page ET la typo, sinon le
-- texte grossit dans des boîtes qui ne bougent pas. `S` plus bas est la même
-- formule, non arrondie, pour les tailles déjà en place.
local function SR(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local F_BTN  = "ArkUI_H2"      -- Chinese Rocks : boutons
local F_NUM  = "ArkUI_Num"     -- Chakra Petch : le prix
local F_NOM  = "ArkUI_Small"   -- Poppins : nom de l'article
local F_DESC = "ArkUI_Tiny"    -- Poppins : description

local COL_FOND   = Color(19, 24, 33)
local COL_CARTE  = Color(26, 33, 45)
local COL_CARTE2 = Color(34, 43, 58)
local COL_BORD   = Color(44, 55, 74)
local COL_BORD2  = Color(60, 75, 99)
local COL_TEXTE  = Color(232, 238, 246)
local COL_MUET   = Color(146, 160, 181)
local COL_DIM    = Color(97, 110, 131)
local COL_OR     = Color(232, 168, 72)
local COL_SUCCES = Color(76, 189, 118)
local COL_DANGER = Color(226, 84, 84)

-- Fonds de boutons : des teintes sombres, pas des aplats saturés (mêmes valeurs
-- que le panneau des coffres v2). Le sens vient de la teinte, la lisibilité du
-- texte clair par-dessus.
local BTN_OK     = Color(28, 62, 45)
local BTN_DANGER = Color(74, 31, 35)

-- couleurs de travail : aucun Paint n'alloue (OPTIMISATION.md)
local sc1, sc2, sc3 = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local function Mix(sc, a, b, t)
    -- borne obligatoire : Lerp(FrameTime() * 14, ...) dépasse 1 sous 14 fps et
    -- les canaux partiraient au-dessus de 255.
    t = math.Clamp(t, 0, 1)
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

net.Receive("ArkShop_Open", function()
    local vendeurID = net.ReadString()

    if IsValid(ArkShop.Frame) then
        ArkShop.Frame:Remove()
    end

    local frame = vgui.Create("DFrame")
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(frame, function(p) p:Remove() end)
    end
    ArkShop.Frame = frame

    local blur = Material("pp/blurscreen")
    frame.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(blur)

        for i = 1, 6 do
            blur:SetFloat("$blur", i * 2)
            blur:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, w, h)
        end

        surface.SetDrawColor(COL_FOND.r, COL_FOND.g, COL_FOND.b, 170)
        surface.DrawRect(0, 0, w, h)
    end

    local S = ScrH() / 1080

    -- Hauteurs des enfants de la carte du bas. La carte se dimensionne dessus :
    -- une hauteur fixe laissait un fond vide sous le dernier bouton, d'autant
    -- plus grand que l'écran est haut.
    local prixH, achatH, sortieH = SR(50), SR(45), SR(40)
    local ecart, margeH = SR(8), SR(40)

    local bpW = math.Round(400 * S)
    -- Le prix est masqué tant qu'aucun article n'est choisi, et un enfant docké
    -- invisible ne prend pas de place : sans ça la carte gardait une bande vide
    -- en bas, d'autant plus visible depuis qu'elle a un fond.
    local bpH = achatH + ecart + sortieH + ecart
    local bottomPanel = vgui.Create("EditablePanel", frame)
    bottomPanel:SetSize(bpW, bpH)
    bottomPanel:SetPos((ScrW() - bpW) / 2, ScrH() - math.Round(200 * S))

    local ryosMat = Material("ark_ryos.png", "smooth")

    -- Le bloc du bas devient une carte : le prix et les deux boutons se lisent
    -- comme un ensemble posé sur le flou, plus comme trois éléments flottants.
    bottomPanel.Paint = function(self, w, h)
        RNDX.DrawShadows(SR(16), 0, 0, w, h, Alpha(sc1, color_black, 190), SR(22), SR(30))
        RNDX.Draw(SR(16), 0, 0, w, h, COL_FOND)
        RNDX.DrawOutlined(SR(16), 0, 0, w, h, COL_BORD, 1)
    end

    local selectedItemID, selectedItemCfg

    local pricePanel = vgui.Create("DPanel", bottomPanel)
    pricePanel:Dock(TOP)
    pricePanel:SetTall(prixH)

    pricePanel.Paint = function(self, w, h)
        if not selectedItemCfg then return end

        local priceText = tostring(selectedItemCfg.price or 0)
        surface.SetFont(F_NUM)
        local tw, th = surface.GetTextSize(priceText)

        local iconSize = SR(32)
        local spacing = SR(10)
        local totalW = iconSize + spacing + tw

        local startX = (w - totalW) / 2
        local y = (h - iconSize) / 2

        surface.SetMaterial(ryosMat)
        surface.SetDrawColor(255, 255, 255)
        surface.DrawTexturedRect(startX, y, iconSize, iconSize)

        draw.SimpleText(priceText, F_NUM, startX + iconSize + spacing, h / 2, COL_OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    pricePanel:SetVisible(false)

    local buyButton = vgui.Create("DButton", bottomPanel)
    buyButton:SetText("Acheter")
    buyButton:Dock(TOP)
    buyButton:SetTall(achatH)
    buyButton:DockMargin(margeH, ecart, margeH, 0)
    buyButton:SetEnabled(false)

    buyButton.ArkLabel = buyButton:GetText()
    buyButton:SetText("")
    buyButton._hov = 0
    buyButton.Paint = function(self, w, h)
        -- Le bouton reflète une permission serveur : désactivé, il reste éteint
        -- et ne réagit pas au survol, sinon le joueur clique dans le vide.
        local on = self:IsEnabled()
        self._hov = Lerp(FrameTime() * 14, self._hov, (on and self:IsHovered()) and 1 or 0)

        local fond = on and Mix(sc1, BTN_OK, COL_SUCCES, self._hov * 0.35) or COL_CARTE
        if on and self:IsDown() then fond = Mix(sc1, fond, COL_FOND, 0.45) end

        RNDX.Draw(SR(10), 0, 0, w, h, fond)
        RNDX.DrawOutlined(SR(10), 0, 0, w, h,
            on and Mix(sc2, COL_SUCCES, COL_TEXTE, self._hov * 0.45) or COL_BORD, 1)
        draw.SimpleText(self.ArkLabel, F_BTN, w / 2, h / 2, on and COL_TEXTE or COL_DIM,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local closeButton = vgui.Create("DButton", bottomPanel)
    closeButton:SetText("Dire au revoir au vendeur")
    closeButton:Dock(TOP)
    closeButton:SetTall(sortieH)
    closeButton:DockMargin(margeH, ecart, margeH, 0)

    closeButton:SetEnabled(true)

    closeButton.ArkLabel = closeButton:GetText()
    closeButton:SetText("")
    closeButton._hov = 0
    closeButton.Paint = function(self, w, h)
        self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)

        local fond = Mix(sc1, BTN_DANGER, COL_DANGER, self._hov * 0.3)
        if self:IsDown() then fond = Mix(sc1, fond, COL_FOND, 0.45) end

        RNDX.Draw(SR(10), 0, 0, w, h, fond)
        RNDX.DrawOutlined(SR(10), 0, 0, w, h, Mix(sc2, COL_BORD, COL_DANGER, self._hov), 1)
        draw.SimpleText(self.ArkLabel, F_BTN, w / 2, h / 2, Mix(sc3, COL_MUET, COL_TEXTE, self._hov),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    closeButton.DoClick = function()
        frame:Remove()
    end

    local sideColor = COL_FOND
    local listColor = COL_CARTE
    local sideWidth = ScrW() * 0.25

    local leftPanel = vgui.Create("DPanel", frame)
    leftPanel:SetSize(sideWidth, ScrH())
    leftPanel:SetPos(0, 0)

    leftPanel.Paint = function(self, w, h)
        for i = 0, w do
            local alpha = math.Clamp(255 - (i / w) * 255, 0, 255)
            surface.SetDrawColor(COL_FOND.r, COL_FOND.g, COL_FOND.b, alpha)
            surface.DrawRect(i, 0, 1, h)
        end
    end

    local rightPanel = vgui.Create("DPanel", frame)
    rightPanel:SetSize(sideWidth, ScrH())
    rightPanel:SetPos(ScrW() - sideWidth, 0)
    rightPanel.Paint = function(self, w, h)
        for i = 0, w do
            local alpha = math.Clamp((i / w) * 255, 0, 255)
            surface.SetDrawColor(COL_FOND.r, COL_FOND.g, COL_FOND.b, alpha)
            surface.DrawRect(i, 0, 1, h)
        end
    end

    local renderPanel = vgui.Create("EditablePanel", leftPanel)
    renderPanel:SetSize(leftPanel:GetWide(), ScrH())
    renderPanel:SetPos(0, 0)
    renderPanel:SetMouseInputEnabled(true)

    local body = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
    body:SetNoDraw(true)

    local head
    local ply = LocalPlayer()
    local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]

    if data and data.body and data.head then
        body:SetModel(data.body)

        head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
        if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        head:SetNoDraw(true)
        head:SetParent(body)
        head:AddEffects(EF_BONEMERGE)

        -- La porte unique pose la coiffure sur la tete ET sur le corps, puis la
        -- teinte de peau des deux : ce sont les deux seules choses que ce bloc
        -- faisait. `owner` est rempli parce que l'apercu montre le personnage du
        -- joueur local : ses pupilles speciales priment alors sur l'iris de la
        -- fiche, comme en jeu.
        ARK_HabillerTete(head, body, {
            hairBG = tonumber(data.hairBG) or 0,
            skin   = data.skin,
            owner  = ply,
        })
    else
        head = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
        head:SetNoDraw(true)
        head:SetParent(body)
        head:AddEffects(EF_BONEMERGE)
    end

    local function ApplyHeadVisuals(headEnt, data)
        if not IsValid(headEnt) or not data then return end

        local subMats = data.subMats or {}

        -- Tout l'habillage passe par la porte unique : bandeau, cheveux, yeux
        -- (pupilles speciales du porteur puis iris regle), cicatrices, teinte de
        -- peau de la tete et du corps, flexes. Les repeindre ici obligeait a
        -- reporter chaque nouveaute a la main, et l'apercu restait en retard sur
        -- le rendu en jeu.
        --
        -- `owner` = le joueur local : les deux appels de cette fonction lui
        -- passent SA propre fiche (_G.ArkPlayerModels[ply:EntIndex()]).
        --
        -- Ni `hairBG` ni `bodySkin` : la coiffure est deja posee a l'ouverture,
        -- et le skin du corps appartient ici a l'article essaye, pas a la fiche.
        ARK_HabillerTete(headEnt, body, {
            subMats = subMats,
            skin    = data.skin,
            flexes  = data.flexes,
            owner   = ply,
        })

        -- Garde autour de l'appel : les bodygroups libres de la fiche. La porte
        -- unique ne connait que celui de la coiffure.
        if data.bodygroups then
            for k, v in pairs(data.bodygroups) do
                if isnumber(k) then
                    headEnt:SetBodygroup(k, v)
                elseif isstring(k) then
                    local id = headEnt:FindBodygroupByName(k)
                    if id and id >= 0 then
                        headEnt:SetBodygroup(id, v)
                    end
                end
            end
        end
    end

    ApplyHeadVisuals(head, data)

    local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
    if seq and seq > 0 then
        body:ResetSequence(seq)
        body:SetCycle(0)
        body:SetPlaybackRate(1)
    end

    local camDist, camYaw, camPitch = 50, 180, 9
    local dragging, lastX = false, 0

    function renderPanel:OnMousePressed(mc)
        if mc == MOUSE_LEFT then
            dragging = true
            lastX = gui.MouseX()
            self:MouseCapture(true)
        end
    end

    function renderPanel:OnMouseReleased(mc)
        dragging = false
        self:MouseCapture(false)
    end

    function renderPanel:Think()
        if not IsValid(body) then return end

        if dragging then
            local mx = gui.MouseX()
            camYaw = camYaw - (mx - lastX) * 0.5
            lastX = mx
        else

        end

        body:FrameAdvance(FrameTime())
    end

    function renderPanel:Paint(w, h)
        if not IsValid(body) then return end

        local targetPos = Vector(0, 0, 40)
        local forward = Angle(0, camYaw, 0):Forward()
        local camPos = targetPos - forward * camDist
        camPos.z = camPos.z + camPitch

        local x, y = self:LocalToScreen(0, 0)

            cam.Start3D(camPos, (targetPos - camPos):Angle(), 45, x, y, w, h, 5, 4096)
                render.SuppressEngineLighting(true)
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)

                render.SetAmbientLight(0.3, 0.3, 0.3)
                render.SetModelLighting(BOX_TOP, 1, 1, 1)
                render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
                render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
                render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
                render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

            if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(body, LocalPlayer()) end
            body:DrawModel()
            if IsValid(head) then

                if head.ARK_Flexes then
                    for flexName, weight in pairs(head.ARK_Flexes) do
                        local id = head:GetFlexIDByName(flexName)
                        if id and id >= 0 then
                            head:SetFlexWeight(id, weight)
                        end
                    end
                end
                head:DrawModel() if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end end

            render.SuppressEngineLighting(false)
        cam.End3D()
    end

    local scroll = vgui.Create("DScrollPanel", rightPanel)
    scroll:SetSize(rightPanel:GetWide() - math.Round(40 * S), ScrH() - math.Round(80 * S))
    scroll:SetPos(math.Round(20 * S), math.Round(40 * S))

    -- Ligne d'article. Le nom est en Poppins 17 et la description en Poppins 15,
    -- toutes deux mises à l'échelle : la hauteur de ligne et les deux ordonnées
    -- suivent le même facteur, sinon le nom recouvre la description (les valeurs
    -- d'origine, 64/6/26, étaient taillées pour du Tahoma 13 fixe).
    local ligneH, ligneX = SR(78), SR(10)
    local ligneMarge     = SR(6)
    local nomY, descY    = SR(7), SR(35)
    -- La largeur du repli vient de la colonne (basee sur ScrW), pas de la
    -- hauteur d'ecran : hors 16:9 un SR(380) se replie plus large que la ligne.
    local descW          = math.max(SR(180), sideWidth - ligneX * 2 - SR(14))

    local shopItems = {}

    net.Receive("ArkShop_SendItems", function()
        local itemCount = net.ReadUInt(16)
        shopItems = {}

        print("[ARK_SHOP CLIENT] Réception de", itemCount, "items du serveur")

        for i = 1, itemCount do
            local itemID = net.ReadString()
            local price = net.ReadUInt(32)

            local hasName = net.ReadBool()
            local name = hasName and net.ReadString() or nil

            if ArkItemConfig and ArkItemConfig[itemID] then
                ArkItemConfig[itemID].price = price
                if name then
                    ArkItemConfig[itemID].name = name
                end
            end

            table.insert(shopItems, itemID)
        end

        scroll:Clear()

        for _, itemID in ipairs(shopItems) do
            local cfg = ArkItemConfig[itemID]
            if not cfg then
                print("[ARK_SHOP CLIENT] ERREUR: Item", itemID, "n'existe pas dans ArkItemConfig!")
                continue
            end

            local panel = scroll:Add("DPanel")
            panel:SetTall(ligneH)
            panel:Dock(TOP)
            panel:DockMargin(ligneMarge, 0, ligneMarge, ligneMarge)

            panel._hov = 0
            panel.Paint = function(self, w, h)
                self._hov = Lerp(FrameTime() * 14, self._hov, self:IsHovered() and 1 or 0)
                local sel = selectedItemID == itemID

                -- La sélection se marque à l'or (liseré + rail), pas par un aplat :
                -- le nom et la description restent clairs et lisibles.
                RNDX.Draw(SR(10), 0, 0, w, h, Mix(sc1, COL_CARTE, COL_CARTE2, sel and 1 or self._hov))
                RNDX.DrawOutlined(SR(10), 0, 0, w, h,
                    sel and COL_OR or Mix(sc2, COL_BORD, COL_BORD2, self._hov), 1)

                if sel then
                    RNDX.Draw(SR(999), SR(5), h * 0.22, SR(3), h * 0.56, COL_OR)
                end
            end

            local name = vgui.Create("DLabel", panel)
            name:SetPos(ligneX, nomY)
            name:SetText(cfg.name or itemID)
            name:SetFont(F_NOM)
            name:SetTextColor(COL_TEXTE)
            name:SizeToContents()

            local desc = vgui.Create("DLabel", panel)
            desc:SetPos(ligneX, descY)
            desc:SetText(cfg.description or "")
            desc:SetFont(F_DESC)
            desc:SetTextColor(COL_MUET)
            desc:SetSize(descW, ligneH - descY - SR(6))
            desc:SetWrap(true)

            panel.OnMousePressed = function()

                selectedItemID = itemID
                selectedItemCfg = cfg

                if selectedItemCfg.model and IsValid(body) then
                    for i = 0, 7 do body:SetSubMaterial(i, "") end
                    body:SetModel(cfg.model)
                    body:SetSkin(cfg.skin or 0)

                    if IsValid(head) then
                        head:SetParent(body)
                        head:AddEffects(EF_BONEMERGE)
                        ApplyHeadVisuals(head, _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()])

                        -- Couleur de PEAU = celle du PERSO (data.skin). JAMAIS cfg.skin :
                        -- c'est un INDEX SetSkin (nombre), pas une couleur. ARK_ToVector(number)
                        -- renverrait Vector(1,1,1) -> peau blanche/delavee. Et `cfg.skin or ...`
                        -- court-circuitait toujours data.skin (0 est truthy en Lua).
                        local col = ARK_ToVector(data and data.skin)
                        ARK_ApplyBodySkinColor(body, col)
                    end

                    local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
                    if seq and seq > 0 then
                        body:ResetSequence(seq)
                        body:SetCycle(0)
                    end
                end

                pricePanel:InvalidateLayout(true)
                pricePanel:InvalidateParent(true)
                pricePanel:InvalidateChildren(true)
                buyButton:SetEnabled(true)

                pricePanel:SetVisible(true)
                if not bottomPanel._avecPrix then
                    bottomPanel._avecPrix = true
                    bottomPanel:SetTall(bpH + prixH + ecart)
                    bottomPanel:SetPos((ScrW() - bpW) / 2, ScrH() - math.Round(200 * S))
                end
                pricePanel:InvalidateLayout(true)
            end
        end

        if not selectedItemID then
            timer.Simple(0, function()
                if not IsValid(scroll) then return end
                local first = scroll:GetChildren()[1]
                if IsValid(first) and first.OnMousePressed then
                    first:OnMousePressed()
                end
            end)
        end
    end)

    buyButton.DoClick = function()
        if not selectedItemID or not selectedItemCfg then return end

        Derma_Query(
            "Voulez-vous vraiment acheter " .. (selectedItemCfg.name or "cet objet") .. " pour " .. (selectedItemCfg.price or 0) .. " Ryos ?",
            "Confirmation d'achat",
            "Acheter", function()
                net.Start("ArkShop_Buy")
                    net.WriteString(vendeurID)
                    net.WriteString(selectedItemID)
                net.SendToServer()

                if IsValid(frame) then frame:Remove() end
            end,
            "Annuler"
        )
    end

    frame.OnRemove = function()
        if IsValid(body) then body:Remove() end
        if IsValid(head) then head:Remove() end
    end
end)

-- « ArkShop_ItemUpdate » est retire le 18/12/2026 : seul l'ancien menu staff F12 l'envoyait (reglage des articles).

ARK_BIGNET.Receive("ArkShop_SyncSkinVariants", function(items)
    local generated = 0
    for _, entry in ipairs(items or {}) do
        local id = entry.id
        local skinCount = tonumber(entry.skinCount) or 0
        local name = entry.name

        if ArkItemConfig and ArkItemConfig[id] and skinCount > 1 then
            local base = ArkItemConfig[id]
            for skinIdx = 1, skinCount - 1 do
                local newId = id .. "_s" .. skinIdx
                if not ArkItemConfig[newId] then
                    ArkItemConfig[newId] = {
                        name        = (name or base.name or id) .. " - Variante " .. skinIdx,
                        description = base.description or "",
                        weight      = base.weight or 1.0,
                        rarity      = base.rarity or "commun",
                        equipable   = base.equipable,
                        stackable   = base.stackable,
                        consommable = base.consommable,
                        model       = base.model,
                        skin        = skinIdx,
                        boutique    = false,
                        stats       = base.stats or {},
                        isV3        = base.isV3,
                        _skinVariant = true,
                    }
                    generated = generated + 1
                end
            end
        end
    end
    if generated > 0 then
        print("[ArkShop] " .. generated .. " variantes de skin générées (sync connexion)")
    end
end)

