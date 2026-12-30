-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_creation_page2.lua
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

if not CLIENT then return end

local function GetDraft()
    return LocalPlayer().ActiveCreationDraft
end

local function SaveSubmaterial(name, matPath)
    local draft = GetDraft()
    if not draft then return end
    draft.submaterials = draft.submaterials or {}
    draft.submaterials[name] = matPath
end

local function SaveFlex(name, value)
    local draft = GetDraft()
    if not draft then return end
    draft.flexs = draft.flexs or {}
    draft.flexs[name] = value
end

local function ucfirst(str)
    return (str and str ~= "") and (str:sub(1,1):upper() .. str:sub(2):lower()) or str
end

function ARK_OpenCharacterCreatorPage2(baseFrame, contentPanel)
    if not IsValid(baseFrame) or not IsValid(contentPanel) then return end

    if ApplyDraftToEntities then
        ApplyDraftToEntities(nil, baseFrame.BodyEnt, baseFrame.HeadEnt, GetDraft())
    end
    if ARK_SetCameraPreset then ARK_SetCameraPreset("body") end

    local scale = math.min(ScrW() / 1920, ScrH() / 1080)
    local contentW = contentPanel:GetWide()
    local contentH = contentPanel:GetTall()

    local ICON_TAG_PATH = "materials/ark_characters_v2/creator1/ark_name_tag.png"
    local VALIDEZ_PATH  = "materials/ark_characters_v2/creator1/ark_validez.png"

    local iconSize = math.ceil(45 * scale)
    local headerIcon = vgui.Create("DImage", contentPanel)
    headerIcon:SetSize(iconSize, (43 / 45) * iconSize)
    headerIcon:SetPos(0, 0)
    headerIcon:SetMaterial(Material(ICON_TAG_PATH, "smooth mips noclamp"))

    local lblTitle = vgui.Create("DLabel", contentPanel)
    lblTitle:SetPos(iconSize + (15 * scale), 0)
    lblTitle:SetSize(300 * scale, iconSize)
    lblTitle:SetFont("Ark_TitleFont")
    lblTitle:SetText("Visage")
    lblTitle:SetTextColor(Color(255, 255, 255))
    lblTitle:SetContentAlignment(4)

    local lblHair = vgui.Create("DLabel", contentPanel)
    lblHair:SetPos(0, iconSize + (20 * scale))
    lblHair:SetSize(contentW, 20 * scale)
    lblHair:SetFont("Ark_LabelFont")
    lblHair:SetText("cheveux")
    lblHair:SetTextColor(Color(255, 255, 255))

    local gridScroll = vgui.Create("DScrollPanel", contentPanel)
    gridScroll:SetPos(0, iconSize + (50 * scale))
    gridScroll:SetSize(contentW, 200 * scale)

    gridScroll:GetVBar():SetWide(0)

    local hairGrid = vgui.Create("DGrid", gridScroll)
    hairGrid:SetPos(0, 0)
    hairGrid:SetCols(4)
    hairGrid:SetColWide(contentW / 4)
    hairGrid:SetRowHeight(100 * scale)

    local DEFAULT_HEAD = (ARK_HEAD_MODELS and ARK_HEAD_MODELS[1]) or "models/arkaia/slayn/2/naruto_head/head_01.mdl"

    local tempEnt = ClientsideModel(DEFAULT_HEAD, RENDERGROUP_OPAQUE)
    tempEnt:SetNoDraw(true)
    local hairBGIndex = -1
    for i = 0, tempEnt:GetNumBodyGroups() - 1 do
        local bgName = tempEnt:GetBodygroupName(i)
        if bgName and string.find(bgName:lower(), "headgear") then
            hairBGIndex = i
            break
        end
    end
    tempEnt:Remove()

    local TOTAL_HAIRS  = ARK_HAIR_BG_TOTAL or 184
    local skipHairH1   = { [9] = true, [20] = true, [23] = true, [48] = true, [74] = true }
    local skipHairH2   = { [25] = true }

    for globalIdx = 0, TOTAL_HAIRS - 1 do
        local thisHeadMdl, realBg = ARK_ResolveHeadByHairBodygroup(globalIdx)

        if thisHeadMdl == DEFAULT_HEAD and skipHairH1[realBg] then continue end
        if thisHeadMdl ~= DEFAULT_HEAD and skipHairH2[realBg] then continue end

        local itemPnl = vgui.Create("DPanel")
        itemPnl:SetSize(90 * scale, 90 * scale)
        itemPnl.Paint = function(s, w, h)
            local d = GetDraft()
            local isSelected = ((d.headModel or DEFAULT_HEAD) == thisHeadMdl)
                and (d.bodygroups.hair == realBg)
            draw.RoundedBox(12, 0, 0, w, h, Color(20, 20, 20, 150))
            if isSelected then
                surface.SetDrawColor(100, 200, 255, 150)
                surface.DrawOutlinedRect(0, 0, w, h, 2)
            end
        end

        local hairPnl = vgui.Create("DModelPanel", itemPnl)
        hairPnl:Dock(FILL)
        hairPnl:SetModel(thisHeadMdl)
        hairPnl:SetCamPos(Vector(35, 0, 74))
        hairPnl:SetLookAt(Vector(0, 0, 74))
        hairPnl:SetFOV(24)

        function hairPnl:LayoutEntity(ent)
            ARK_PoserDetailApercu(nil, ent)
            ARK_MasquerCheveuxIntegres(ent)
        end

        -- Au-dela de la 184e, la coiffure est une SECONDE entite que le panneau
        -- ignore : les 131 dernieres vignettes montraient toutes le meme crane.
        function hairPnl:PostDrawModel(ent)
            if ARK_DessinerCheveux then ARK_DessinerCheveux(ent) end
        end

        local ent = hairPnl:GetEntity()
        if IsValid(ent) then
             if hairBGIndex != -1 then
                 ent:SetBodygroup(hairBGIndex, ARK_BodygroupCraneNu
                     and ARK_BodygroupCraneNu(realBg) or realBg)
             end
             local d = GetDraft()
              if d.submaterials then
                  local hairMat = d.submaterials.hair or "models/ark_characters/hair_color/ark_haircolor_noire1"
                  local eyeMat  = d.submaterials.eyes or "models/ark_characters/ark_eyecolor/ark_marron1"
                  local skinMat = d.submaterials.face_skin or "models/ark_characters/ark_skincolor/ark_skincolor_peau2"
                  local bandeau = d.submaterials.bandeau_base or "models/ark_characters/ark_bandeau/ark_bandeau_1"

                  -- la porte commune : la valeur peut etre une couleur libre, ou deux couleurs
                  ARK_PoserPilosite(ent, 3, hairMat)
                  ARK_PoserPilosite(ent, 5, hairMat)
                  ent:SetSubMaterial(0, eyeMat)
                  ent:SetSubMaterial(1, eyeMat)
                  ARK_ApplyHeadSkinColor(ent, ARK_ToVector(skinMat))
                  ent:SetSubMaterial(6, bandeau)
              end
              -- APRES les sous-materiaux : le poseur de cheveux doit avoir le
              -- dernier mot sur le 5 pour l'effacer quand la coupe est a part.
              if ARK_PoserCheveuxEntite then
                  ARK_PoserCheveuxEntite(ent, nil, realBg, d.submaterials)
              end
        end

        local btn = vgui.Create("DButton", itemPnl)
        btn:Dock(FILL)
        btn:SetText("")
        btn:SetPaintBackground(false)

        itemPnl.DoClick = function()
            if ARK_SetCameraPreset then ARK_SetCameraPreset("hair") end
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
            local d = GetDraft()
            d.headModel = thisHeadMdl
            d.bodygroups = d.bodygroups or {}
            d.bodygroups.hair = realBg

            if IsValid(baseFrame.HeadEnt) then
                if baseFrame.HeadEnt:GetModel() ~= thisHeadMdl then
                    baseFrame.HeadEnt:SetModel(thisHeadMdl)
                    baseFrame.HeadEnt:AddEffects(EF_BONEMERGE)
                    if _G.ApplyDraftToEntities then
                        _G.ApplyDraftToEntities(baseFrame, baseFrame.BodyEnt, baseFrame.HeadEnt, d)
                    end
                end
                if hairBGIndex != -1 then
                    baseFrame.HeadEnt:SetBodygroup(hairBGIndex, ARK_BodygroupCraneNu
                        and ARK_BodygroupCraneNu(realBg) or realBg)
                end
                -- HORS du test « le modele de tete a change » qui precede : au-dela
                -- de la 184e c'est toujours head_01, donc ce test ne passe jamais
                -- et le mannequin ne recevait aucune chevelure.
                if ARK_PoserCheveuxEntite then
                    ARK_PoserCheveuxEntite(baseFrame.HeadEnt, baseFrame.BodyEnt,
                        realBg, d.submaterials)
                end
            end
        end

        btn.OnCursorEntered = function()
            LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
        end
        btn.DoClick = function()
            itemPnl.DoClick()
        end

        hairGrid:AddItem(itemPnl)
    end

    local sliderY = iconSize + (270 * scale)
    local sliderH = 40 * scale
    local sliderGap = 35 * scale

    local flexCategories = {
        { label = "Sourcils", prefix = "eyebrows", preset = "hair" },
        { label = "Yeux",     prefix = "eyes",     preset = "eyes" },
        { label = "Nez",      prefix = "nose",     preset = "face" },
        { label = "Machoire", prefix = "mouth",    preset = "face" },
    }

    local headEnt = baseFrame.HeadEnt
    local categoryLists = { eyebrows = {}, eyes = {}, nose = {}, mouth = {} }

    if IsValid(headEnt) then
        for i = 0, headEnt:GetFlexNum() - 1 do
            local fname = headEnt:GetFlexName(i)
            if fname then
                local lname = fname:lower()
                for cat, _ in pairs(categoryLists) do
                    if string.StartWith(lname, cat .. "_") then

                        if not string.find(lname, "original01") and not (cat == "nose" and string.find(lname, "eyebrow")) then
                            table.insert(categoryLists[cat], fname)
                        end
                    end
                end
            end
        end
    end

    local function SetCategoryFlex(catName, index)
        local list = categoryLists[catName]
        if not list or #list == 0 then return end

        index = math.Clamp(index, 1, #list)
        local draft = GetDraft()
        if not draft then return end

        if IsValid(headEnt) then
            headEnt.ARK_Flexes = headEnt.ARK_Flexes or {}

            for i, flexName in ipairs(list) do
                local weight = (i == index) and 1 or 0
                draft.flexs[flexName] = weight
                headEnt.ARK_Flexes[flexName] = weight

                local fid = headEnt:GetFlexIDByName(flexName)
                if fid and fid != -1 then
                    headEnt:SetFlexWeight(fid, weight)
                end
            end
        end
    end

    local function CreateFlexSlider(parent, y, label, catName, preset)
        local list = categoryLists[catName]
        local count = (list and #list > 0) and #list or 1

        local lbl = vgui.Create("DLabel", parent)
        lbl:SetPos(0, y)
        lbl:SetSize(contentW / 2, 20 * scale)
        lbl:SetFont("Ark_LabelFont")
        lbl:SetText(label)
        lbl:SetTextColor(Color(255, 255, 255))

        local valLbl = vgui.Create("DLabel", parent)
        valLbl:SetPos(contentW - (60 * scale), y)
        valLbl:SetSize(60 * scale, 20 * scale)
        valLbl:SetFont("Ark_LabelFont")

        local currentIdx = 1
        local draft = GetDraft()
        if draft and draft.flexs and list then
            local found = false
            for i, flexName in ipairs(list) do
                if draft.flexs[flexName] and draft.flexs[flexName] > 0 then
                    currentIdx = i
                    found = true
                    break
                end
            end
            if not found and #list > 0 then
                SetCategoryFlex(catName, 1)
            end
        elseif list and #list > 0 then
            SetCategoryFlex(catName, 1)
        end
        valLbl:SetText(string.format("%02d/%02d", currentIdx, count))
        valLbl:SetTextColor(Color(255, 255, 255))
        valLbl:SetContentAlignment(6)

        local slider = vgui.Create("DSlider", parent)
        slider:SetPos(0, y + (25 * scale))
        slider:SetSize(contentW, 10 * scale)
        slider:SetTrapInside(true)

        local startVal = (count > 1) and ((currentIdx - 1) / (count - 1)) or 0
        slider:SetSlideX(startVal)

        slider.Paint = function(s, w, h)
            draw.RoundedBox(h/2, 0, h/2 - 2, w, 4, Color(255, 255, 255, 20))
        end

        slider.Knob.Paint = function(s, w, h)
            draw.RoundedBox(h/2, 0, 0, w, h, Color(150, 150, 150, 255))
        end

        slider.OnValueChanged = function(s, val)
            if ARK_SetCameraPreset then ARK_SetCameraPreset(preset) end

            local idx = (count > 1) and (math.Round(val * (count - 1)) + 1) or 1
            valLbl:SetText(string.format("%02d/%02d", idx, count))

            SetCategoryFlex(catName, idx)
        end

        return y + sliderH + sliderGap
    end

    local currentY = sliderY
    for _, f in ipairs(flexCategories) do
        currentY = CreateFlexSlider(contentPanel, currentY, f.label, f.prefix, f.preset)
    end

    local selectedKGInventoryId = nil
    local hasFreeKGs = false
    local hasChosenKG = false
    local isEditingMode = _G.ARK_IS_EDITING_MODE or false

    if not isEditingMode then
        net.Start("Ark_KG_RequestFreeKGs")
        net.SendToServer()

        local kgSectionY = currentY + (10 * scale)

        local lblKG = vgui.Create("DLabel", contentPanel)
        lblKG:SetPos(0, kgSectionY)
        lblKG:SetSize(contentW, 20 * scale)
        lblKG:SetFont("Ark_LabelFont")
        lblKG:SetText("Kekkei Genkai")
        lblKG:SetTextColor(Color(255, 255, 255))

        local kgCombo = vgui.Create("DComboBox", contentPanel)
        kgCombo:SetPos(0, kgSectionY + (25 * scale))
        kgCombo:SetSize(contentW, 30 * scale)
        kgCombo:SetFont("Ark_LabelFont")
        kgCombo:SetTextColor(Color(255, 255, 255))
        kgCombo:SetValue("Aucun (pas de KG disponible)")
        kgCombo.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(30, 30, 30, 200))
            if s:IsMenuOpen() then
                surface.SetDrawColor(100, 200, 255, 150)
                surface.DrawOutlinedRect(0, 0, w, h, 2)
            end
        end

        net.Receive("Ark_KG_SyncFreeKGs", function()
            local freeKGs = net.ReadTable()
            if not IsValid(kgCombo) then return end

            kgCombo:Clear()
            kgCombo:AddChoice("Aucun", 0)

            if freeKGs and #freeKGs > 0 then
                for _, kg in ipairs(freeKGs) do
                    kgCombo:AddChoice(kg.kg_name, kg.id)
                end
                hasFreeKGs = true
                hasChosenKG = false
                kgCombo:SetValue("Choisir un Kekkei Genkai...")
            else
                hasFreeKGs = false
                hasChosenKG = true
                kgCombo:SetValue("Aucun KG disponible")
            end
        end)

        kgCombo.OnSelect = function(self, index, value, data)
            selectedKGInventoryId = (data and data > 0) and data or nil
            hasChosenKG = true
        end
    end

    local btnW, btnH = 300 * scale, 60 * scale
    local btnX = (contentW - btnW) / 2
    local btnY = contentH - btnH

    local btnFinal = vgui.Create("DButton", contentPanel)
    btnFinal:SetPos(btnX, btnY)
    btnFinal:SetSize(btnW, btnH)
    btnFinal:SetText("Validez")
    btnFinal:SetFont("Ark_LabelFont")
    btnFinal:SetTextColor(Color(255, 255, 255))

    local canClickAt = RealTime() + 0.5

    btnFinal.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end
    btnFinal.Paint = function(self, w, h)
        local col = self:IsHovered() and Color(60, 60, 60, 200) or Color(30, 30, 30, 200)
        draw.RoundedBox(h/2, 0, 0, w, h, col)
    end

    btnFinal.DoClick = function()
        if RealTime() < canClickAt then return end

        local draft = GetDraft()
        if not draft then return end

        local fullName = (draft.firstName or "Unknown") .. " " .. (draft.lastName or "")
        local isEditingMode = _G.ARK_IS_EDITING_MODE or false

        if not isEditingMode then
            if #fullName < 2 or #fullName > 48 then
                notification.AddLegacy("Le nom doit contenir entre 2 et 48 caractères.", NOTIFY_ERROR, 4)
                return
            end
            if not string.match(fullName, "^[A-Za-zÀ-ÿ%s%-']+$") then
                notification.AddLegacy("Le nom ne peut contenir que des lettres, espaces, tirets et apostrophes.", NOTIFY_ERROR, 4)
                return
            end

            if hasFreeKGs and not hasChosenKG then
                notification.AddLegacy("Choisissez un Kekkei Genkai dans la liste (ou \"Aucun\").", NOTIFY_ERROR, 4)
                return
            end
        end

        LocalPlayer():EmitSound("ark_sound/ark_narutovspain.wav", 80, 100)

        if not isEditingMode and not _G.ARK_CharCreator_InWorld then
             ARK_ShowMenuLoadingScreen()
        end

        local faction = ucfirst(draft.faction or "konoha")
        local bodyModel = draft.bodyModel or ARK_CHAR_FACTION_MODELS[faction] or ARK_CHAR_DEFAULT_MODEL
        local headModel = draft.headModel or "models/arkaia/slayn/2/naruto_head/head_01.mdl"

        local payload = {
            firstName = fullName,
            faction = faction,
            sex = (draft.gender == "girl") and "Femme" or "Homme",
            hairBodygroup = tonumber(draft.bodygroups and draft.bodygroups.hair) or 0,
            hairSubmat = (draft.submaterials and draft.submaterials.hair) or "",
            bandeauSubmat = (draft.submaterials and draft.submaterials.bandeau_base) or "",
            eyeSubmatLeft = (draft.submaterials and draft.submaterials.eyes) or "",
            eyeSubmatRight = (draft.submaterials and draft.submaterials.eyes) or "",
            skinColor = (draft.submaterials and (draft.submaterials.face_skin or draft.submaterials.body_skin)) or "models/ark_characters/ark_skincolor/ark_skincolor_peau2",
            flex = draft.flexs or {},
            scale = tonumber(draft.size) or 0.804619,
            bodyModel = bodyModel,
            headModel = headModel,
            isAnimationChar = draft.isAnimationChar or ARK_CreatingAnimationChar or false,
            kgInventoryId = selectedKGInventoryId or 0
        }

        if isEditingMode then
            net.Start("ark_update_character_appearance")
            net.WriteTable(payload)
            net.SendToServer()
            _G.ARK_IS_EDITING_MODE = false
            if IsValid(baseFrame) then baseFrame:Remove() end
            return
        end

        if _G.ARK_CharCreator_InWorld and _G.ARK_CharSelect_StartCreationFade then
            ARK_CreatingAnimationChar = false
            draft.isAnimationChar = false
            _G.ARK_CharSelect_StartCreationFade(function()
                net.Start("ark_create_character")
                net.WriteTable(payload)
                net.SendToServer()
            end)
            return
        end

        net.Start("ark_create_character")
        net.WriteTable(payload)
        net.SendToServer()
        ARK_CreatingAnimationChar = false
        draft.isAnimationChar = false

        if IsValid(baseFrame) then baseFrame:Remove() end
    end
end

-- refresh

-- refresh

-- refresh

-- refresh

