-- oink.industries
-- lua source: addons/ark_accessories/lua/ark_accessories/cl_accessory_shop.lua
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

ArkAccessoryShop = ArkAccessoryShop or {}

net.Receive("ArkAccessoryShop_Open", function()
    local vendeurID = net.ReadString()

    if IsValid(ArkAccessoryShop.Frame) then
        ArkAccessoryShop.Frame:Remove()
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
    ArkAccessoryShop.Frame = frame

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

        surface.SetDrawColor(0, 0, 0, 120)
        surface.DrawRect(0, 0, w, h)
    end

    local S = ScrH() / 1080
    local bpW, bpH = math.Round(400 * S), math.Round(180 * S)
    local bottomPanel = vgui.Create("EditablePanel", frame)
    bottomPanel:SetSize(bpW, bpH)
    bottomPanel:SetPos((ScrW() - bpW) / 2, ScrH() - math.Round(200 * S))

    local ryosMat = Material("ark_ryos.png", "smooth")

    local selectedItemID, selectedItemCfg

    local pricePanel = vgui.Create("DPanel", bottomPanel)
    pricePanel:Dock(TOP)
    pricePanel:SetTall(50)

    pricePanel.Paint = function(self, w, h)
        if not selectedItemCfg then return end

        local priceText = tostring(selectedItemCfg.price or 0)
        surface.SetFont("DermaLarge")
        local tw, th = surface.GetTextSize(priceText)

        local iconSize = 32
        local spacing = 10
        local totalW = iconSize + spacing + tw

        local startX = (w - totalW) / 2
        local y = (h - iconSize) / 2

        surface.SetMaterial(ryosMat)
        surface.SetDrawColor(255, 255, 255)
        surface.DrawTexturedRect(startX, y, iconSize, iconSize)

        draw.SimpleText(priceText, "DermaLarge", startX + iconSize + spacing, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    pricePanel:SetVisible(false)

    local buyButton = vgui.Create("DButton", bottomPanel)
    buyButton:SetText("Acheter")
    buyButton:Dock(TOP)
    buyButton:SetTall(45)
    buyButton:DockMargin(40, 8, 40, 0)
    buyButton:SetEnabled(false)

    buyButton.Paint = function(self, w, h)
        local col = self:IsEnabled()
            and (self:IsHovered() and Color(70, 160, 90) or Color(60, 140, 80))
            or Color(80, 80, 80)

        draw.RoundedBox(8, 0, 0, w, h, col)
    end

    local closeButton = vgui.Create("DButton", bottomPanel)
    closeButton:SetText("Dire au revoir au vendeur")
    closeButton:Dock(TOP)
    closeButton:SetTall(40)
    closeButton:DockMargin(40, 8, 40, 0)
    closeButton:SetEnabled(true)

    closeButton.Paint = function(self, w, h)
        local col = self:IsHovered() and Color(120, 60, 60) or Color(100, 50, 50)
        draw.RoundedBox(8, 0, 0, w, h, col)
    end

    closeButton.DoClick = function()
        frame:Remove()
    end

    local sideWidth = ScrW() * 0.25

    local leftPanel = vgui.Create("DPanel", frame)
    leftPanel:SetSize(sideWidth, ScrH())
    leftPanel:SetPos(0, 0)
    leftPanel.Paint = function(self, w, h)
        for i = 0, w do
            local alpha = math.Clamp(255 - (i / w) * 255, 0, 255)
            surface.SetDrawColor(11, 18, 26, alpha)
            surface.DrawRect(i, 0, 1, h)
        end
    end

    local rightPanel = vgui.Create("DPanel", frame)
    rightPanel:SetSize(sideWidth, ScrH())
    rightPanel:SetPos(ScrW() - sideWidth, 0)
    rightPanel.Paint = function(self, w, h)
        for i = 0, w do
            local alpha = math.Clamp((i / w) * 255, 0, 255)
            surface.SetDrawColor(11, 18, 26, alpha)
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
    local accessoryEnt
    local accessoryBackEnt
    local ply = LocalPlayer()
    local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]

    -- L'habillage d'une tete passe par la porte commune : elle seule sait poser
    -- le bandeau, les cheveux, les pupilles speciales, l'iris regle, les
    -- cicatrices et la peau, et c'est elle qu'on enrichit quand une nouvelle
    -- piece arrive. Ne reste ici que ce qu'elle ne connait pas : les bodygroups
    -- libres de la fiche, propres a cet apercu de boutique.
    local function ApplyHeadVisuals(headEnt, data)
        if not IsValid(headEnt) or not data then return end

        ARK_HabillerTete(headEnt, body, {
            subMats  = data.subMats or {},
            skin     = data.skin,
            flexes   = data.flexes,
            hairBG   = tonumber(data.hairBG) or 0,
            bodySkin = data.bodySkin,
            -- L'apercu montre le personnage du joueur local : ses pupilles
            -- speciales doivent primer sur l'iris de sa fiche.
            owner    = ply,
        })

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

    if data and data.body and data.head then
        body:SetModel(data.body)

        head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
        if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        head:SetNoDraw(true)
        head:SetParent(body)
        head:AddEffects(EF_BONEMERGE)
        -- Coiffure et teinte de peau ne sont plus posees ici : l'appel a
        -- ApplyHeadVisuals juste en dessous les confie a la porte commune.
    else
        head = ClientsideModel("models/arkaia/slayn/2/naruto_head/head_01.mdl", RENDERGROUP_OPAQUE)
        if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        head:SetNoDraw(true)
        head:SetParent(body)
        head:AddEffects(EF_BONEMERGE)
    end

    ApplyHeadVisuals(head, data)

    local seq = body:LookupSequence("walk_all") or body:LookupSequence("idle_all_01")
    if seq and seq > 0 then
        body:ResetSequence(seq)
        body:SetCycle(0)
        body:SetPlaybackRate(1)
    end

    local camDist, camYaw, camPitch = 80, 180, 20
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

            body:DrawModel()
            if IsValid(head) then
                if head.ARK_Flexes then
                    for flexName, weight in pairs(head.ARK_Flexes) do
                        local id = head:GetFlexIDByName(flexName)
                        if id and id >= 0 then head:SetFlexWeight(id, weight) end
                    end
                end
                head:DrawModel()
                if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end
            end

            if IsValid(accessoryEnt) and IsValid(body) and selectedItemCfg then
                local eqType = selectedItemCfg.equipable

                if eqType == "chapeau" then

                    local bone = body:LookupBone("ValveBiped.Bip01_Head1")
                    if bone then
                        local bonePos, boneAng = body:GetBonePosition(bone)
                        if bonePos and boneAng then
                            local hatPos = selectedItemCfg.hatPos or Vector(5, 2, 0)
                            local hatAng = selectedItemCfg.hatAng or Angle(90, 0, 0)

                            local fwd = boneAng:Forward()
                            local right = boneAng:Right()
                            local up = boneAng:Up()

                            local pos = bonePos + fwd * hatPos.x + up * hatPos.y + right * hatPos.z
                            local ang = Angle(boneAng)
                            ang:RotateAroundAxis(fwd, hatAng.p)
                            ang:RotateAroundAxis(right, hatAng.y)
                            ang:RotateAroundAxis(up, hatAng.r)

                            accessoryEnt:SetPos(pos)
                            accessoryEnt:SetAngles(ang)
                            accessoryEnt:DrawModel()
                        end
                    end

                elseif eqType == "sac_a_dos" then

                    local bone = body:LookupBone("ValveBiped.Bip01_Spine2")
                    if bone then
                        local bonePos, boneAng = body:GetBonePosition(bone)
                        if bonePos and boneAng then
                            local bpPos = selectedItemCfg.backpackPos or Vector(-47, -1, 0)
                            local bpAng = selectedItemCfg.backpackAng or Angle(-90, -180, 0)
                            local scale = selectedItemCfg.scale or 1.0

                            local fwd = boneAng:Forward()
                            local right = boneAng:Right()
                            local up = boneAng:Up()

                            local pos = bonePos + fwd * bpPos.x + up * bpPos.y + right * bpPos.z
                            local ang = Angle(boneAng)
                            ang:RotateAroundAxis(fwd, bpAng.p)
                            ang:RotateAroundAxis(right, bpAng.y)
                            ang:RotateAroundAxis(up, bpAng.r)

                            local mat = Matrix()
                            mat:Scale(Vector(scale, scale, scale))
                            accessoryEnt:EnableMatrix("RenderMultiply", mat)

                            accessoryEnt:SetPos(pos)
                            accessoryEnt:SetAngles(ang)
                            accessoryEnt:DrawModel()
                        end
                    end

                elseif eqType == "animal" then

                    local pos = body:GetPos() + Angle(0, camYaw, 0):Right() * 20
                    accessoryEnt:SetPos(pos)
                    accessoryEnt:SetAngles(Angle(0, camYaw + 90, 0))
                    accessoryEnt:DrawModel()

                else

                    local offsetData = ArkAccessories and ArkAccessories.Config
                        and ArkAccessories.Config["tMaskOffsets"]
                        and ArkAccessories.Config["tMaskOffsets"][selectedItemCfg.model]

                    if offsetData then
                        local boneName = offsetData.sBoneId or "ValveBiped.Bip01_Head1"
                        local bone = body:LookupBone(boneName)
                        if bone then
                            local bonePos, boneAng = body:GetBonePosition(bone)
                            if bonePos and boneAng then
                                local oPos = offsetData.vecPos or Vector(0, 0, 0)
                                local oAng = offsetData.angAngle or Angle(0, 0, 0)
                                local oScale = offsetData.vecMatrix or Vector(1, 1, 1)

                                local fwd = boneAng:Forward()
                                local right = boneAng:Right()
                                local up = boneAng:Up()

                                local pos = bonePos + fwd * oPos.x + up * oPos.y + right * oPos.z

                                local ang = Angle(boneAng)
                                ang:RotateAroundAxis(right, oAng.p)
                                ang:RotateAroundAxis(up, oAng.y)
                                ang:RotateAroundAxis(fwd, oAng.r)

                                local mat = Matrix()
                                mat:Scale(oScale)
                                accessoryEnt:EnableMatrix("RenderMultiply", mat)

                                accessoryEnt:SetPos(pos)
                                accessoryEnt:SetAngles(ang)
                                accessoryEnt:DrawModel()
                            end
                        end
                    else

                        local pos = body:GetPos() + Angle(0, camYaw, 0):Forward() * 30
                        pos.z = pos.z + 30
                        accessoryEnt:SetPos(pos)
                        accessoryEnt:SetAngles(Angle(0, camYaw + 180, 0))
                        accessoryEnt:DrawModel()
                    end
                end

                if IsValid(accessoryBackEnt) and selectedItemCfg.backModel then
                    local bone = body:LookupBone("ValveBiped.Bip01_Spine2")
                    if bone then
                        local bonePos, boneAng = body:GetBonePosition(bone)
                        if bonePos and boneAng then
                            local bPos = selectedItemCfg.backPos or Vector(5, -5, 0)
                            local bAng = selectedItemCfg.backAng or Angle(0, 0, 90)

                            local fwd = boneAng:Forward()
                            local right = boneAng:Right()
                            local up = boneAng:Up()

                            local pos = bonePos + fwd * bPos.x + up * bPos.y + right * bPos.z
                            local ang = Angle(boneAng)
                            ang:RotateAroundAxis(fwd, bAng.p)
                            ang:RotateAroundAxis(right, bAng.y)
                            ang:RotateAroundAxis(up, bAng.r)

                            accessoryBackEnt:SetPos(pos)
                            accessoryBackEnt:SetAngles(ang)
                            accessoryBackEnt:DrawModel()
                        end
                    end
                end
            end

            render.SuppressEngineLighting(false)
        cam.End3D()
    end

    local scroll = vgui.Create("DScrollPanel", rightPanel)
    scroll:SetSize(rightPanel:GetWide() - math.Round(40 * S), ScrH() - math.Round(80 * S))
    scroll:SetPos(math.Round(20 * S), math.Round(40 * S))

    local shopItems = {}

    net.Receive("ArkAccessoryShop_SendItems", function()
        local itemCount = net.ReadUInt(16)
        shopItems = {}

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
            if not cfg then continue end

            local panel = scroll:Add("DPanel")
            panel:SetTall(64)
            panel:Dock(TOP)
            panel:DockMargin(6, 0, 6, 6)

            panel.Paint = function(self, w, h)
                if selectedItemID == itemID then
                    draw.RoundedBox(8, 0, 0, w, h, Color(60, 140, 80, 200))
                    return
                end

                if self:IsHovered() then
                    draw.RoundedBox(8, 0, 0, w, h, Color(35, 48, 64, 220))
                else
                    draw.RoundedBox(8, 0, 0, w, h, Color(23, 33, 44, 170))
                end
            end

            local nameLabel = vgui.Create("DLabel", panel)
            nameLabel:SetPos(10, 6)
            nameLabel:SetText(cfg.name or itemID)
            nameLabel:SetFont("DermaDefaultBold")
            nameLabel:SizeToContents()

            local desc = vgui.Create("DLabel", panel)
            desc:SetPos(10, 26)
            desc:SetText(cfg.description or "")
            desc:SetWide(380)
            desc:SetWrap(true)

            panel.OnMousePressed = function()
                selectedItemID = itemID
                selectedItemCfg = cfg

                if IsValid(accessoryEnt) then accessoryEnt:Remove() end
                if IsValid(accessoryBackEnt) then accessoryBackEnt:Remove() end

                if cfg.model then
                    accessoryEnt = ClientsideModel(cfg.model, RENDERGROUP_OPAQUE)
                    if IsValid(accessoryEnt) then
                        accessoryEnt:SetNoDraw(true)
                        if cfg.skin then
                            accessoryEnt:SetSkin(cfg.skin)
                        end
                    end

                    if cfg.backModel then
                        accessoryBackEnt = ClientsideModel(cfg.backModel, RENDERGROUP_OPAQUE)
                        if IsValid(accessoryBackEnt) then
                            accessoryBackEnt:SetNoDraw(true)
                        end
                    end
                end

                pricePanel:InvalidateLayout(true)
                pricePanel:InvalidateParent(true)
                pricePanel:InvalidateChildren(true)
                buyButton:SetEnabled(true)
                pricePanel:SetVisible(true)
                pricePanel:InvalidateLayout(true)
            end
        end

        if not selectedItemID then
            timer.Simple(0, function()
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
            "Voulez-vous vraiment acheter " .. (selectedItemCfg.name or "cet accessoire") .. " pour " .. (selectedItemCfg.price or 0) .. " Ryos ?",
            "Confirmation d'achat",
            "Acheter", function()
                net.Start("ArkAccessoryShop_Buy")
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
        if IsValid(accessoryEnt) then accessoryEnt:Remove() end
        if IsValid(accessoryBackEnt) then accessoryBackEnt:Remove() end
    end
end)

-- « ArkAccessoryShop_ItemUpdate » est retire le 18/12/2026 : seul l'ancien menu staff F12 l'envoyait (reglage des articles).


