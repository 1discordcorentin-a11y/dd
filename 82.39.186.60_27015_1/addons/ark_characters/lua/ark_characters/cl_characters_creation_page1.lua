-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_creation_page1.lua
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

-- 09/12/2026 (FPS) : materiau d'un bouton resolu une fois par chemin au lieu de Material() a chaque
-- image. Un materiau en erreur est redemande a chaque image, comme avant.
local ARK_MATS_UI = {}
local cvMatUI   -- coupe-circuit serveur ark_hud_menus_materiaux (sh_ark_hud_reglages.lua) : 0 = Material() a chaque image
local function MatUI(path, flags)
    cvMatUI = cvMatUI or GetConVar("ark_hud_menus_materiaux")
    if cvMatUI and not cvMatUI:GetBool() then return Material(path, flags) end
    local parFlags = ARK_MATS_UI[flags]
    if not parFlags then parFlags = {} ARK_MATS_UI[flags] = parFlags end
    local m = parFlags[path]
    if m then return m end
    m = Material(path, flags)
    if m and not m:IsError() then parFlags[path] = m end
    return m
end

local creationPage1

function _G.ARK_PageTransitionFade(callback)
    local p = vgui.Create("DPanel")
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:SetZPos(32767)
    p:MoveToFront()
    p.Think = function(self) self:MoveToFront() end
    local startTime = CurTime()
    local DURATION  = 1.2
    local triggered = false
    p.Paint = function(self, w, h)
        local elapsed = CurTime() - startTime
        local t = math.Clamp(elapsed / DURATION, 0, 1)
        local alpha = math.floor(math.sin(t * math.pi) * 255)
        surface.SetDrawColor(0, 0, 0, alpha)
        surface.DrawRect(0, 0, w, h)
        if not triggered and t >= 0.5 then
            triggered = true
            if callback then callback() end
        end
        if t >= 1 then self:Remove() end
    end
end

local HAIR_COLOR_PATH    = "models/ark_characters/hair_color/"
local EYE_COLOR_PATH     = "models/ark_characters/ark_eyecolor/"
local SKIN_COLOR_PATH    = "models/ark_characters/ark_skincolor/"
local BANDEAU_COLOR_PATH = "models/ark_characters/ark_bandeau/"

local function GetColorOptions(path, whitelist, categoryName)

    local files = file.Find("materials/"..path.."ark_*.png", "GAME")
    local options = {}
    local seen = {}
    for _, f in ipairs(files) do
        local base = string.StripExtension(f)
        local vmtPath = path .. base

        if whitelist and not whitelist[vmtPath] then continue end
        if seen[base] then continue end

        table.insert(options, {
            iconPath = path .. f,
            vmtPath  = vmtPath
        })
        seen[base] = true
    end
    table.sort(options, function(a, b) return a.iconPath < b.iconPath end)
    print("[Ark Character Creator] Loaded " .. #options .. " options for " .. (categoryName or path))
    return options
end

local hairOptions    = GetColorOptions(HAIR_COLOR_PATH, ARK_CHAR_WHITELIST.HAIR_SUBMATS, "Hair")
local eyeOptions     = GetColorOptions(EYE_COLOR_PATH, ARK_CHAR_WHITELIST.EYE_SUBMATS, "Eyes")
local skinOptions    = GetColorOptions(SKIN_COLOR_PATH, ARK_CHAR_WHITELIST.SKIN_COLORS, "Skin")
local bandeauOptions = GetColorOptions(BANDEAU_COLOR_PATH, ARK_CHAR_WHITELIST.BANDEAU_SUBMATS, "Bandeau")

local function GetDraft()
    if not LocalPlayer().ActiveCreationDraft then
        LocalPlayer().ActiveCreationDraft = {
            name        = "",
            faction     = "konoha",
            gender      = "boy",
            submaterials= {},
            colors      = {},
            bodygroups  = {},
            flexs       = {},
            size        = 1,
            bodyModel   = "models/arkaia/slayn/1/naruto_bodies/man_shirt_07.mdl",
            headModel   = "models/arkaia/slayn/2/naruto_head/head_01.mdl"
        }
    end

    local d = LocalPlayer().ActiveCreationDraft
    d.submaterials = d.submaterials or {}
    d.flexs        = d.flexs        or {}
    d.bodygroups   = d.bodygroups   or {}

    if not d.submaterials.face_skin    then d.submaterials.face_skin    = "models/ark_characters/ark_skincolor/ark_skincolor_peau2" end
    if not d.submaterials.body_skin    then d.submaterials.body_skin    = "models/ark_characters/ark_skincolor/ark_skincolor_peau2" end
    if not d.submaterials.hair         then d.submaterials.hair         = "models/ark_characters/hair_color/ark_haircolor_noire1"   end
    if not d.submaterials.eyes         then d.submaterials.eyes         = "models/ark_characters/ark_eyecolor/ark_marron1"          end
    if not d.submaterials.bandeau_base then d.submaterials.bandeau_base = "models/ark_characters/ark_bandeau/ark_bandeau_1"         end

    return LocalPlayer().ActiveCreationDraft
end

local function SaveFlex(panel, cat, selIndex)
    local draft = GetDraft()
    draft.flexs = draft.flexs or {}
    if not panel or not panel.flexList or not panel.flexList[cat] then return end
    local list = panel.flexList[cat]
    for i, flexName in ipairs(list) do
        draft.flexs[flexName] = (i == selIndex) and 1 or 0
    end
end

local function SaveBodygroup(name, idx)
    local draft = GetDraft()
    draft.bodygroups = draft.bodygroups or {}
    draft.bodygroups[name] = idx
end

local function SaveSubmaterial(name, matPath)
    local draft = GetDraft()
    draft.submaterials = draft.submaterials or {}
    draft.submaterials[name] = matPath
end

local function SaveColor(name, vec)
    local draft = GetDraft()
    draft.colors = draft.colors or {}
    draft.colors[name] = vec
end

local function SaveName(name)
    local draft = GetDraft()
    draft.name = name
end

local function NormalizeMaterialPath(val)
    if not val then return "" end
    val = string.gsub(val, "^materials/", "")
    val = string.gsub(val, "^/", "")
    val = string.gsub(val, "%.vtf$", "")
    val = string.gsub(val, "%.vmt$", "")
    val = string.gsub(val, "materials/", "")
    return val
end

local function ucfirst(str)
    return (str and str ~= "") and (str:sub(1,1):upper() .. str:sub(2):lower()) or str
end

local function setBodygroupOnPanel(panel, bgIndex, value)
    if IsValid(panel.HeadEnt) then panel.HeadEnt:SetBodygroup(bgIndex, value) end
end

local function getBodygroupCount(panel, bgIndex)
    if IsValid(panel.HeadEnt) then return panel.HeadEnt:GetBodygroupCount(bgIndex) end
    return 0
end

local function getBodygroup(panel, bgIndex)
    if IsValid(panel.HeadEnt) then return panel.HeadEnt:GetBodygroup(bgIndex) end
    return 0
end

local function setFlexOnPanel(panel)
    if not panel.flexList or not panel.flexSelection then return end
    local ent = panel.HeadEnt
    if not IsValid(ent) then return end

    ent.ARK_Flexes = ent.ARK_Flexes or {}

    for flexName, _ in pairs(ent.ARK_Flexes) do
        ent.ARK_Flexes[flexName] = 0
    end

    for cat, selIndex in pairs(panel.flexSelection) do
        local selName = panel.flexList[cat] and panel.flexList[cat][selIndex]
        if selName then
            ent.ARK_Flexes[selName] = 1
        end
    end

    for i = 0, ent:GetFlexNum() - 1 do
        ent:SetFlexWeight(i, 0)
    end
    for flexName, weight in pairs(ent.ARK_Flexes) do
        local flexID = ent:GetFlexIDByName(flexName)
        if flexID and flexID >= 0 then
            ent:SetFlexWeight(flexID, weight)
        end
    end
end

local function ResolveRenderEntities(renderPanel)
    local body = renderPanel.BodyEnt or renderPanel.Body or (renderPanel.GetEntity and renderPanel:GetEntity()) or nil
    local head = renderPanel.HeadEnt or renderPanel.Head or renderPanel.HeadEnt
    if not IsValid(body) and renderPanel.GetEntity then
        local ent = renderPanel:GetEntity()
        if IsValid(ent) then body = ent end
    end
    return body, head
end

local ui = ARK_CHARACTER_CREATOR_PAGE1_UI
local isEditingMode = false
local currentStep = 1
local mat_blur = Material("pp/blurscreen", "noclamp smooth")

function OpenCharacterCreatorPage1()

    -- L'écran de création en cinq étapes (addon ark_creator) remplace ces deux
    -- pages. Le branchement est ici et pas dans le net.Receive : la sélection
    -- appelle cette fonction DIRECTEMENT quand on clique un emplacement vide,
    -- sans repasser par le serveur.
    --
    -- UNIQUEMENT POUR LA CRÉATION. Cette même fonction est aussi la porte de la
    -- chirurgie esthétique : le PNJ pose ARK_IS_EDITING_MODE, ouvre sa mise en
    -- scène et demande cet écran-ci pour MODIFIER un personnage existant. Le
    -- nouveau créateur, lui, ne sait que créer — il enverrait le joueur se
    -- fabriquer un troisième personnage à la place de sa coiffure, et un abandon
    -- laisserait la scène du chirurgien montée : caméra bloquée, joueur
    -- invisible, jusqu'à la reconnexion.
    --
    -- L'ancien chemin reste entier derrière : retirer l'addon suffit à le
    -- retrouver, il n'y a rien à défaire.
    -- L'ANIMATEUR AUSSI reste sur l'ancien parcours. Le sélecteur de faction
    -- le laisse déjà passer, mais ce n'est pas la dernière porte : après le
    -- choix du village il y a un aller-retour serveur qui repasse ICI. Sans ce
    -- drapeau, son personnage d'animation serait créé dans le pool NORMAL et
    -- lui mangerait un vrai emplacement de joueur.
    local enEdition = _G.ARK_IS_EDITING_MODE
        or _G.ARK_CreatingAnimationChar
        or (_G.ARK_CharCreator_InWorld and _G.ARK_CharCreator_InWorld.surgeonMode)

    if ArkCreator and ArkCreator.Open and not enEdition then
        if _G.ARK_EnsureLobbyMusic then _G.ARK_EnsureLobbyMusic() end
        if IsValid(_G.ARK_FactionMenu) then _G.ARK_FactionMenu:Remove() end
        ArkCreator.Open()
        return
    end

    local inWorld = _G.ARK_CharCreator_InWorld

    if _G.ARK_EnsureLobbyMusic then _G.ARK_EnsureLobbyMusic() end

    if IsValid(_G.ARK_CharacterCreator) then _G.ARK_CharacterCreator:Remove() end
    if IsValid(_G.ARK_FactionMenu) then _G.ARK_FactionMenu:Remove() end
    if not inWorld and IsValid(_G.ARK_CharacterSelectMenu) then
        _G.ARK_CharacterSelectMenu:Remove()
    end

    _G.ARK_CharacterCreator = vgui.Create("DFrame")
    local creationPage1 = _G.ARK_CharacterCreator
    creationPage1:SetSize(ScrW(), ScrH())
    creationPage1:Center()
    creationPage1:SetTitle("")
    creationPage1:ShowCloseButton(false)
    creationPage1:SetDraggable(false)
    creationPage1:SetDeleteOnClose(true)
    creationPage1:SetSizable(false)
    creationPage1:MakePopup()

    if ARK_MENU and ARK_MENU.Set then
        ARK_MENU:Set(creationPage1, true)
    end

    if IsValid(ARK_LoadingScreen) then
        ARK_LoadingScreen:Remove()
        ARK_LoadingScreen = nil
    end

    creationPage1:SetAlpha(255)
    creationPage1.Paint = function(self, w, h)

    end
    isEditingMode = _G.ARK_IS_EDITING_MODE or false
    currentStep = 1

    creationPage1.step1Content = vgui.Create("DPanel", creationPage1)
    creationPage1.step1Content:SetSize(ScrW(), ScrH())
    creationPage1.step1Content:SetPaintBackground(false)
    creationPage1.step1Content:SetVisible(true)
    creationPage1.step1Content:SetZPos(100)

    if not inWorld then
        LocalPlayer():SetNoDraw(true)
        if IsValid(LocalPlayer().ARKHead) then LocalPlayer().ARKHead:SetNoDraw(true) end
    end

    if not inWorld then
        hook.Add("CalcView", "ARK_CharacterCreator_BGCamera", function(ply, pos, ang, fov)
            if not IsValid(creationPage1) then return end

            local camData = ARK_COORDS and ARK_COORDS.CharacterCreationCamera and ARK_COORDS.CharacterCreationCamera[game.GetMap()]
            local view = {}
            view.origin = camData and camData.pos or Vector(3431.079590, 1865.004517, 12363.415039)
            view.angles = camData and camData.ang or Angle(-0.049878, 124.260223, 0.000000)
            view.fov = fov
            view.drawviewer = false
            return view
        end)
    end

    local originalAddChatMessage = ARK_AddChatMessage
    ARK_AddChatMessage = function(...)
        if IsValid(_G.ARK_CharacterCreator) or _G.ARK_IS_EDITING_MODE then return end
        if originalAddChatMessage then originalAddChatMessage(...) end
    end

    local function ToggleCustomHUD(show)
        if not show then
            if chat and chat.Close then chat.Close() end
        end

        local commonChatPanels = {"ChatBox", "BetterChat", "adv_chat"}
        for _, pnlName in ipairs(commonChatPanels) do
            local pnl = _G[pnlName]
            if IsValid(pnl) and pnl.SetVisible then
                pnl:SetVisible(show)
            end
        end

        for _, pnl in ipairs(vgui.GetWorldPanel():GetChildren()) do
            if IsValid(pnl) and (pnl.scroll or pnl.textEntry) then
                pnl:SetVisible(show)
                pnl:SetAlpha(show and 255 or 0)
            end
        end
    end

    creationPage1.OnRemove = function()

        hook.Remove("CalcView", "ARK_CharacterCreator_BGCamera")

        if originalAddChatMessage then
            ARK_AddChatMessage = originalAddChatMessage
        end

        if not inWorld and IsValid(LocalPlayer()) then
            LocalPlayer():SetNoDraw(false)
            if IsValid(LocalPlayer().ARKHead) and not LocalPlayer():GetNWBool("Ark_HideHead", false) then LocalPlayer().ARKHead:SetNoDraw(false) end
        end

        if not inWorld then
            if IsValid(creationPage1.BodyEnt) then creationPage1.BodyEnt:Remove() end
            if IsValid(creationPage1.HeadEnt) then creationPage1.HeadEnt:Remove() end
        end

        local wasInWorld = inWorld
        local wasSurgeon = inWorld and inWorld.surgeonMode

        if wasSurgeon and _G.ARK_CloseSurgeonInWorld then
            _G.ARK_CloseSurgeonInWorld()
        else
            _G.ARK_CharCreator_InWorld = nil
        end

        hook.Remove("HUDShouldDraw", "Ark_CharacterCreation_HideHUD")
        hook.Remove("StartChat", "Ark_CharacterCreation_BlockChat")
        hook.Remove("OnPlayerChat", "Ark_CharacterCreation_BlockChatMsg")

        ToggleCustomHUD(true)

        if wasInWorld and not wasSurgeon and _G.ARK_CharSelect_ExitCreation
            and IsValid(_G.ARK_CharacterSelectMenu)
            and not _G.ARK_CharacterSelectionCompleted then
            _G.ARK_CharSelect_ExitCreation()
        end
    end

    hook.Add("HUDShouldDraw", "Ark_CharacterCreation_HideHUD", function(name)
        if IsValid(creationPage1) then
            return false
        end
    end)

    hook.Add("StartChat", "Ark_CharacterCreation_BlockChat", function()
        if IsValid(creationPage1) then
            return true
        end
    end)

    hook.Add("OnPlayerChat", "Ark_CharacterCreation_BlockChatMsg", function()
        if IsValid(creationPage1) then
            return true
        end
    end)

    ToggleCustomHUD(false)

    local scale = math.min(ScrW() / 1920, ScrH() / 1080)
    local offsetX = (ScrW() - (1920 * scale)) / 2
    local offsetY = (ScrH() - (1080 * scale)) / 2

    local function Calc(x, y, w, h)
        return offsetX + (x * scale), offsetY + (y * scale), (w or 0) * scale, (h or 0) * scale
    end

    local renderPanel = vgui.Create("DPanel", creationPage1.step1Content)
    renderPanel:SetSize(ScrW(), ScrH())
    renderPanel:SetPos(0, 0)

    renderPanel:MoveToBack()

    renderPanel.Paint = function(self, w, h)
    end

    local camDist, camYaw, camPitch = 170, 180, 5
    local camTargetDist, camTargetPitch, camTargetHeight, camTargetShift = 170, 5, 65, 10
    local camCurrentHeight, camCurrentShift = 65, 10
    local camCurrentFOV, camTargetFOV = 45, 45

    local cameraPresets = {
        body = { dist = 170, pitch = 5,  height = 65, shift = 10, fov = 45 },
        face = { dist = 140, pitch = 5,  height = 65, shift = 10, fov = 35 },
        eyes = { dist = 135, pitch = 0,  height = 65, shift = 10, fov = 28 },
        hair = { dist = 145, pitch = 10, height = 65, shift = 10, fov = 38 },
    }

    _G.ARK_SetCameraPreset = function(name)
        local p = cameraPresets[name]
        if not p then return end
        camTargetDist   = p.dist
        camTargetPitch  = p.pitch
        camTargetHeight = p.height
        camTargetShift  = p.shift
        camTargetFOV    = p.fov or 45
    end
    renderPanel.OnMousePressed = function(_, code)
        renderPanel:MouseCapture(true)
        renderPanel.Dragging = code == MOUSE_LEFT
        renderPanel.LastX, renderPanel.LastY = gui.MousePos()
    end
    renderPanel.OnMouseReleased = function()
        renderPanel:MouseCapture(false)
        renderPanel.Dragging = false
    end

    renderPanel.PaintOver = function(self, w, h)

        if inWorld then return end

        local body, head = self.BodyEnt, self.HeadEnt
        if not IsValid(body) or not IsValid(head) then return end

        if self.Dragging then
            local mx, my = gui.MousePos()
            camYaw = camYaw + (mx - (self.LastX or mx)) * 0.5
            camPitch = math.Clamp(camPitch + (my - (self.LastY or my)) * 0.5, -30, 30)
            self.LastX, self.LastY = mx, my
        end

        local ft = FrameTime() * 5
        camDist          = Lerp(ft, camDist, camTargetDist)
        camPitch         = Lerp(ft, camPitch, camTargetPitch)
        camCurrentHeight = Lerp(ft, camCurrentHeight, camTargetHeight)
        camCurrentShift  = Lerp(ft, camCurrentShift, camTargetShift)
        camCurrentFOV    = Lerp(ft, camCurrentFOV, camTargetFOV)

        local characterPos = Vector(0, 0, camCurrentHeight)
        local zoomDistance = camDist

        local camOffset = Angle(0, camYaw, 0):Forward() * -zoomDistance
        camOffset.z = camOffset.z + camPitch

        local camPos = characterPos + camOffset

        local rightVec = Angle(0, camYaw, 0):Right()
        local shiftAmount = camCurrentShift

        camPos = camPos + rightVec * shiftAmount
        local targetPos = characterPos + rightVec * shiftAmount

        local x, y = self:LocalToScreen(0, 0)

        cam.Start3D(camPos, (targetPos - camPos):Angle(), camCurrentFOV, x, y, w, h, 5, 4096)
            render.SuppressEngineLighting(true)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            render.SetAmbientLight(0.4, 0.4, 0.4)
            render.SetModelLighting(BOX_TOP, 1, 1, 1)
            render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
            render.SetModelLighting(BOX_RIGHT, 0.6, 0.6, 0.6)
            render.SetModelLighting(BOX_LEFT, 0.6, 0.6, 0.6)
            render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
            render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

            body:FrameAdvance(FrameTime())

            if IsValid(head) and head.ARK_Flexes then
                for flexName, weight in pairs(head.ARK_Flexes) do
                    local flexID = head:GetFlexIDByName(flexName)
                    if flexID and flexID >= 0 then
                        head:SetFlexWeight(flexID, weight)
                    end
                end
            end

            ARK_PoserDetailApercu(body, head)
            ARK_MasquerCheveuxIntegres(head)
            body:DrawModel()
            head:DrawModel()
            if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end

            render.SuppressEngineLighting(false)
        cam.End3D()
    end

    local function InitializeModel()
         local draft = GetDraft()

         if inWorld then

             local body, head = nil, nil
             if inWorld.surgeonMode then

                 if _G.ARK_RespawnSurgeonModel then
                     body, head = _G.ARK_RespawnSurgeonModel(draft)
                 end
             else

                 if _G.ARK_RespawnInWorldSlot then
                     body, head = _G.ARK_RespawnInWorldSlot(inWorld.slotId, draft)
                 end
             end
             if IsValid(body) then inWorld.body = body end
             if IsValid(head) then inWorld.head = head end

             creationPage1.BodyEnt = inWorld.body
             creationPage1.HeadEnt = inWorld.head
             renderPanel.BodyEnt   = inWorld.body
             renderPanel.HeadEnt   = inWorld.head

             if _G.ApplyDraftToEntities and IsValid(inWorld.body) and IsValid(inWorld.head) then
                 _G.ApplyDraftToEntities(renderPanel, inWorld.body, inWorld.head, draft)

                 if inWorld.slotScale and inWorld.slotScale > 0 then
                     inWorld.body:SetModelScale(inWorld.slotScale, 0)
                 end
             end
             return
         end

         if IsValid(creationPage1.BodyEnt) then creationPage1.BodyEnt:Remove() end
         if IsValid(creationPage1.HeadEnt) then creationPage1.HeadEnt:Remove() end

         local draftFaction = draft.faction or "konoha"
         local capFaction = (draftFaction:sub(1,1):upper() .. draftFaction:sub(2):lower())
         local bodyMdl = draft.bodyModel or ARK_CHAR_FACTION_MODELS[capFaction] or ARK_CHAR_DEFAULT_MODEL
         local headMdl = draft.headModel or "models/arkaia/slayn/2/naruto_head/head_01.mdl"

         local body = ClientsideModel(bodyMdl, RENDERGROUP_OPAQUE)
         body:SetNoDraw(true)
         body:ResetSequence("walk_all")
         body:FrameAdvance(0)

         local head = ClientsideModel(headMdl, RENDERGROUP_OPAQUE)
         if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
         head:SetNoDraw(true)
         head:SetParent(body)
         head:AddEffects(EF_BONEMERGE)

         creationPage1.BodyEnt = body
         creationPage1.HeadEnt = head

         renderPanel.BodyEnt = body
         renderPanel.HeadEnt = head

         if _G.ApplyDraftToEntities then
             _G.ApplyDraftToEntities(renderPanel, body, head, draft)
         end
    end

    InitializeModel()

    -- Polices de la charte : c'est le premier ecran qu'un joueur voit
    surface.CreateFont("Ark_LabelFont", { font = "Poppins", size = 20 * scale, weight = 600, antialias = true, extended = true })
    surface.CreateFont("Ark_TitleFont", { font = "Chinese Rocks Rg", size = 36 * scale, weight = 500, antialias = true, extended = true })
    surface.CreateFont("Ark_NameEntryFont", { font = "Poppins", size = 24 * scale, weight = 500, antialias = true, extended = true })

    local PANEL_X, PANEL_Y = 1059, 8
    local PANEL_W, PANEL_H = 861, 1045

    local CONTENT_X, CONTENT_Y = 1270, 205
    local CONTENT_W, CONTENT_H = 510, 750

    local ICON_TAG_SIZE = 45
    local ICON_TAG_PATH = "materials/ark_characters_v2/creator1/ark_name_tag.png"
    local BUTTON_PATH   = "materials/ark_characters_v2/creator1/ark_validez.png"
    local BG_PATH       = "ark_characters_v2/creator1/ark_creator_back.png"

    local MAT_HOMME_SEL = Material("ark_characters_v2/creator1/Homme select.png", "smooth mips noclamp")
    local MAT_HOMME_UN  = Material("ark_characters_v2/creator1/Homme Unselect.png", "smooth mips noclamp")
    local MAT_FEMME_SEL = Material("ark_characters_v2/creator1/Femme select.png", "smooth mips noclamp")
    local MAT_FEMME_UN  = Material("ark_characters_v2/creator1/Femme Unselect.png", "smooth mips noclamp")

    local PALETTE_EYES = {
        Vector(0.2, 0.4, 0.8),
        Vector(0.1, 0.6, 0.2),
        Vector(0.4, 0.2, 0.1),
        Vector(0.1, 0.1, 0.1),
        Vector(0.7, 0.7, 0.1),
        Vector(0.6, 0.2, 0.2),
        Vector(0.8, 0.8, 0.8),
        Vector(0.5, 0.2, 0.6),
    }

    local PALETTE_SKIN = {
        Vector(1.0, 0.85, 0.67),
        Vector(0.92, 0.75, 0.60),
        Vector(0.81, 0.63, 0.48),
        Vector(0.69, 0.48, 0.33),
        Vector(0.46, 0.30, 0.18),
    }

    local function CalcP(x, y, w, h)
        return Calc(x, y, w, h)
    end

    local renderPanel = creationPage1

    local bgX, bgY, bgW, bgH = Calc(PANEL_X, PANEL_Y, PANEL_W, PANEL_H)
    local rightPanel = vgui.Create("DPanel", creationPage1.step1Content)
    rightPanel:SetPos(bgX, bgY)
    rightPanel:SetSize(bgW, bgH)
    rightPanel.Paint = function(self, w, h)
         surface.SetDrawColor(255, 255, 255, 255)
         surface.SetMaterial(MatUI(BG_PATH, "noclamp smooth"))
         surface.DrawTexturedRect(0, 0, w, h)
    end

    local function CreateContentRelative(parent)
        local pnl = vgui.Create("DPanel", parent)
        local cX, cY, cW, cH = Calc(CONTENT_X, CONTENT_Y, CONTENT_W, CONTENT_H)

        pnl:SetPos(cX - bgX, cY - bgY)
        pnl:SetSize(cW, cH)
        pnl.Paint = function() end
        return pnl
    end

    local contentPanel = CreateContentRelative(rightPanel)
    local contentW = CONTENT_W * scale

    creationPage1.pageStep = 1
    creationPage1.contentPanel = contentPanel

    local function PopulatePage1()
        if not IsValid(contentPanel) then return end
        contentPanel:Clear()
        creationPage1.pageStep = 1

        if ARK_SetCameraPreset then ARK_SetCameraPreset("body") end

    local titleText = isEditingMode and "Apparence" or "Identité"
    local iconSize = math.ceil(ICON_TAG_SIZE * scale)
    local iconX, iconY = 0, 0

    -- rafraîchit le statut ouvert/fermé pour les prochains affichages
    net.Start("ARK_RequestFactionStatus")
    net.SendToServer()

    -- les factions fermées par le staff n'affichent pas leur bouton
    local function isFactionClosed(id)
        return _G.ARK_ClientFactionStatus and _G.ARK_ClientFactionStatus[id] == false
    end

    local factionsList = {}
    for _, f in ipairs({
        { id = "kiri",   path = "ark_characters_v2/factions/ark_kiri.png" },
        { id = "konoha", path = "ark_characters_v2/factions/ark_konoha.png" },
    }) do
        if not isFactionClosed(f.id) then
            factionsList[#factionsList + 1] = f
        end
    end

    do
        local draft = GetDraft()
        if not isEditingMode and isFactionClosed(string.lower(draft.faction or "")) and factionsList[1] then
            draft.faction = factionsList[1].id
            InitializeModel()
        end
    end

    local factionBtnW   = 90 * scale
    local factionBtnH   = iconSize
    local factionGap    = 10 * scale
    local factionTotalW = #factionsList * factionBtnW + (#factionsList - 1) * factionGap
    local factionStartX = contentW - factionTotalW

    for i, f in ipairs(factionsList) do
        local mat = Material(f.path, "smooth mips noclamp")
        local btn = vgui.Create("DButton", contentPanel)
        btn:SetPos(factionStartX + (i - 1) * (factionBtnW + factionGap), iconY)
        btn:SetSize(factionBtnW, factionBtnH)
        btn:SetText("")
        btn.Paint = function(self, w, h)
            local draft = GetDraft()
            local sel = (string.lower(draft.faction or "") == f.id)
            if sel then
                surface.SetDrawColor(255, 215, 90, 230)
                surface.DrawOutlinedRect(-2, -2, w + 4, h + 4, 2)
            end
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(0, 0, w, h)
            if not sel then
                surface.SetDrawColor(0, 0, 0, 110)
                surface.DrawRect(0, 0, w, h)
            end
        end
        btn.OnCursorEntered = function()
            LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
        end
        btn.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
            local draft = GetDraft()
            if string.lower(draft.faction or "") == f.id then return end
            draft.faction = f.id
            InitializeModel()
        end
    end

    local icon = vgui.Create("DImage", contentPanel)
    icon:SetPos(iconX, iconY)
    icon:SetSize(iconSize, (43 / 45) * iconSize)
    icon:SetMaterial(Material(ICON_TAG_PATH, "smooth mips noclamp"))

    local lblTitle = vgui.Create("DLabel", contentPanel)
    lblTitle:SetPos(iconX + iconSize + (15 * scale), iconY)
    lblTitle:SetSize(300 * scale, iconSize)
    lblTitle:SetFont("Ark_TitleFont")
    lblTitle:SetText(titleText)
    lblTitle:SetTextColor(Color(255, 255, 255))
    lblTitle:SetContentAlignment(4)

    local startX = 0
    local fieldY = iconY + iconSize + (15 * scale)
    local fieldH = 40 * scale
    local fieldGap = 20 * scale
    local inputW = (contentW - fieldGap) / 2

    local function CreateInput(parent, x, y, w, h, label, updateFunc, getValue)
        local pnl = vgui.Create("DPanel", parent)
        pnl:SetPos(x, y)
        pnl:SetSize(w, h + (25 * scale))
        pnl.Paint = function() end

        local lbl = vgui.Create("DLabel", pnl)
        lbl:SetPos(0, 0)
        lbl:SetSize(w, 20 * scale)
        lbl:SetFont("Ark_LabelFont")
        lbl:SetText(label)
        lbl:SetTextColor(Color(255, 255, 255))

        local entry = vgui.Create("DTextEntry", pnl)
        entry:SetPos(0, 25 * scale)
        entry:SetSize(w, h)
        entry:SetFont("Ark_NameEntryFont")
        entry:SetTextColor(Color(255, 255, 255))
        entry:SetDrawBackground(false)
        entry:SetPlaceholderText("Entrez Votre " .. label)
        entry:SetText(getValue() or "")

        entry.Paint = function(self, ww, hh)
            draw.RoundedBox(8, 0, 0, ww, hh, Color(0, 0, 0, 100))
            self:DrawTextEntryText(Color(255, 255, 255), Color(200, 200, 200), Color(255, 255, 255))
        end

        entry:SetMaximumCharCount(24)

        entry.OnTextChanged = function(self)
            updateFunc(self:GetValue())
        end
        return pnl
    end

    if not isEditingMode then

        CreateInput(contentPanel, startX, fieldY, inputW, fieldH, "Prénom", function(val)
            local draft = GetDraft()
            draft.firstName = val
            SaveName((draft.firstName or "") .. " " .. (draft.lastName or ""))
        end, function() return GetDraft().firstName end)

        CreateInput(contentPanel, startX + inputW + fieldGap, fieldY, inputW, fieldH, "Nom", function(val)
            local draft = GetDraft()
            draft.lastName = val
            SaveName((draft.firstName or "") .. " " .. (draft.lastName or ""))
        end, function() return GetDraft().lastName end)
    end

    local colorY = isEditingMode and fieldY or (fieldY + fieldH + (30 * scale))
    local swatchW    = math.Round(81 * scale)
    local swatchH    = math.Round(71 * scale)
    local maxZoom    = 1.15
    local padding    = math.Round(10 * scale)
    local btnW       = math.Round(swatchW * maxZoom + padding)
    local btnH       = math.Round(swatchH * maxZoom + padding)
    local swatchGap  = math.Round(18 * scale)

    local function CreateSlidingRow(parent, x, y, label, populateFunc)

        local rowW = math.min(contentW, math.floor(ScrW() * 0.55))
        local rowX  = x + math.floor((contentW - rowW) / 2)

        local lbl = vgui.Create("DLabel", parent)
        lbl:SetPos(rowX, y)
        lbl:SetSize(rowW, math.Round(22 * scale))
        lbl:SetFont("Ark_LabelFont")
        lbl:SetText(label)
        lbl:SetTextColor(Color(255, 255, 255))

        local scroller = vgui.Create("DHorizontalScroller", parent)
        scroller:SetPos(rowX, y + math.Round(28 * scale))
        scroller:SetSize(rowW, btnH + math.Round(12 * scale))
        scroller:SetOverlap(0)

        for _, b in ipairs({ scroller.btnLeft, scroller.btnRight }) do
            b:SetVisible(false)
            b:SetMouseInputEnabled(false)
            b.Paint = function() end
        end

        populateFunc(scroller)

        local sliderY = y + math.Round(28 * scale) + btnH + math.Round(8 * scale)
        local sliderBase = vgui.Create("DButton", parent)
        sliderBase:SetPos(rowX, sliderY)
        sliderBase:SetSize(rowW, math.Round(15 * scale))
        sliderBase:SetText("")
        sliderBase.Paint = function(_, ww, hh)
            draw.RoundedBox(2, 0, hh/2 - 2, ww, 4, Color(255, 255, 255, 20))
        end

        local sliderKnob = vgui.Create("DPanel", sliderBase)
        sliderKnob:SetSize(math.Round(80 * scale), math.Round(4 * scale))
        sliderKnob:SetMouseInputEnabled(false)
        sliderKnob.Paint = function(_, ww, hh)
            draw.RoundedBox(hh/2, 0, 0, ww, hh, Color(150, 150, 150, 200))
        end

        sliderBase.Think = function(self)
            local canvas = scroller.pnlCanvas
            if not IsValid(canvas) then return end

            local maxScroll = canvas:GetWide() - scroller:GetWide()

            if self:IsDown() then
                local mx, my = self:CursorPos()
                local frac = math.Clamp(mx / self:GetWide(), 0, 1)
                if maxScroll > 0 then
                    scroller.OffsetX = frac * maxScroll
                    if IsValid(canvas) then canvas:SetPos(-scroller.OffsetX, 0) end
                end
            end

            if maxScroll <= 0 then
                sliderKnob:SetVisible(false)
            else
                sliderKnob:SetVisible(true)
                local fraction = math.Clamp(scroller.OffsetX / maxScroll, 0, 1)
                local xPos = fraction * (self:GetWide() - sliderKnob:GetWide())
                sliderKnob:SetPos(xPos, self:GetTall()/2 - 2)
            end
        end

        scroller.OnMouseWheeled = function(s, dlta)
            local canvas = s.pnlCanvas
            if not IsValid(canvas) then return end
            local maxScroll = canvas:GetWide() - s:GetWide()
            if maxScroll <= 0 then return end

            s.OffsetX = math.Clamp(s.OffsetX - (dlta * (btnW + swatchGap)), 0, maxScroll)
            canvas:SetPos(-s.OffsetX, 0)
        end

        return y + math.Round(28 * scale) + btnH + math.Round(22 * scale)
    end

    local function PaintColorButton(self, ww, hh, col, isSelected, isMaterial, mat)
        local targetZoom = (self:IsHovered() or isSelected) and 1.15 or 1.0
        self.SmoothZoom = Lerp(FrameTime() * 10, self.SmoothZoom or 1, targetZoom)

        local z = self.SmoothZoom
        local sw, sh = swatchW * z, swatchH * z

        local ox, oy = (ww - sw) / 2, (hh - sh) / 2

        if isMaterial and mat then
            surface.SetMaterial(mat)
            surface.SetDrawColor(255, 255, 255, 255)

            surface.DrawTexturedRect(math.floor(ox), math.floor(oy), sw, sh)
        else
            draw.RoundedBox(12 * scale, ox, oy, sw, sh, col)
        end

        if isSelected then
            local barW = sw * 0.6
            local barH = math.max(1, math.Round(3 * scale * z))
            draw.RoundedBox(barH/2, math.Round((ww - barW)/2), math.Round(oy + sh - 6*scale*z), math.Round(barW), barH, Color(255, 255, 255, 200))
        end
    end

    colorY = CreateSlidingRow(contentPanel, startX, colorY, "Couleur de Cheveux", function(scroller)

        for _, opt in ipairs(hairOptions) do
            local btn = vgui.Create("DButton", scroller)
            btn:SetSize(btnW, btnH)
            btn:SetText("")
            btn.IconMat = Material(opt.iconPath, "smooth mips noclamp")
            btn.VmtPath = opt.vmtPath

            btn.Paint = function(s, ww, hh)
                local draftMat = GetDraft().submaterials and GetDraft().submaterials["hair"]
                PaintColorButton(s, ww, hh, nil, draftMat == s.VmtPath, true, s.IconMat)
            end
            btn.OnCursorEntered = function()
                LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
            end
            btn.DoClick = function()
                LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                SaveSubmaterial("hair", opt.vmtPath)
                if IsValid(renderPanel) and IsValid(renderPanel.HeadEnt) then
                    renderPanel.HeadEnt:SetSubMaterial(3, opt.vmtPath)
                    renderPanel.HeadEnt:SetSubMaterial(5, opt.vmtPath)
                    local draft = GetDraft()
                    ARK_PoserCheveuxEntite(renderPanel.HeadEnt, renderPanel.BodyEnt,
                        draft.bodygroups and draft.bodygroups.hair, draft.submaterials)
                end
            end
            scroller:AddPanel(btn)
        end
    end)

    colorY = CreateSlidingRow(contentPanel, startX, colorY, "Couleur du Bandeau", function(scroller)
        scroller.btnLeft:SetVisible(false)
        scroller.btnRight:SetVisible(false)

        for _, opt in ipairs(bandeauOptions) do
            local btn = vgui.Create("DButton", scroller)
            btn:SetSize(btnW, btnH)
            btn:SetText("")
            btn.IconMat = Material(opt.iconPath, "smooth mips noclamp")
            btn.VmtPath = opt.vmtPath

            btn.Paint = function(s, ww, hh)
                local draftMat = GetDraft().submaterials and GetDraft().submaterials["bandeau_base"]
                PaintColorButton(s, ww, hh, nil, draftMat == s.VmtPath, true, s.IconMat)
            end
            btn.OnCursorEntered = function()
                LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
            end
            btn.DoClick = function()
                LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                SaveSubmaterial("bandeau_base", opt.vmtPath)
                if IsValid(renderPanel) and IsValid(renderPanel.HeadEnt) then
                    renderPanel.HeadEnt:SetSubMaterial(6, opt.vmtPath)
                end
            end
            scroller:AddPanel(btn)
        end
    end)

    colorY = CreateSlidingRow(contentPanel, startX, colorY, "Couleur de yeux", function(scroller)
        scroller.btnLeft:SetVisible(false)
        scroller.btnRight:SetVisible(false)

        for _, opt in ipairs(eyeOptions) do
            local btn = vgui.Create("DButton", scroller)
            btn:SetSize(btnW, btnH)
            btn:SetText("")
            btn.IconMat = Material(opt.iconPath, "smooth mips noclamp")
            btn.VmtPath = opt.vmtPath

            btn.Paint = function(s, ww, hh)
                local draftMat = GetDraft().submaterials and GetDraft().submaterials["eyes"]
                PaintColorButton(s, ww, hh, nil, draftMat == s.VmtPath, true, s.IconMat)
            end
            btn.OnCursorEntered = function()
                LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
            end
            btn.DoClick = function()
                LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                SaveSubmaterial("eyes", opt.vmtPath)
                if IsValid(renderPanel) then
                    local _, head = ResolveRenderEntities(renderPanel)
                    if IsValid(head) then
                        head:SetSubMaterial(0, opt.vmtPath)
                        head:SetSubMaterial(1, opt.vmtPath)
                    end
                end
            end
            scroller:AddPanel(btn)
        end
    end)

    colorY = CreateSlidingRow(contentPanel, startX, colorY, "Couleur de peau", function(scroller)
        scroller.btnLeft:SetVisible(false)
        scroller.btnRight:SetVisible(false)
        scroller.btnLeft.Paint = function() end
        scroller.btnRight.Paint = function() end

        for _, opt in ipairs(skinOptions) do
            local btn = vgui.Create("DButton", scroller)
            btn:SetSize(btnW, btnH)
            btn:SetText("")
            btn.IconMat = Material(opt.iconPath, "smooth mips noclamp")
            btn.VmtPath = opt.vmtPath

            btn.Paint = function(s, ww, hh)
                local draftMat = GetDraft().submaterials and GetDraft().submaterials["face_skin"]
                PaintColorButton(s, ww, hh, nil, draftMat == s.VmtPath, true, s.IconMat)
            end
            btn.OnCursorEntered = function()
                LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
            end
            btn.DoClick = function()
                LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
                SaveSubmaterial("face_skin", opt.vmtPath)
                SaveSubmaterial("body_skin", opt.vmtPath)
                if IsValid(renderPanel) then
                    local body, head = ResolveRenderEntities(renderPanel)
                    local col = ARK_ToVector(opt.vmtPath)
                    if IsValid(head) then
                        ARK_ApplyHeadSkinColor(head, col)
                    end
                    if IsValid(body) then
                        ARK_ApplyBodySkinColor(body, col)
                    end
                end
            end
            scroller:AddPanel(btn)
        end
    end)

    local btnW = 300 * scale
    local btnH = 60 * scale

    local btnX = (bgW - btnW) / 2 + (30 * scale)
    local btnY = bgH - btnH - (80 * scale)

    local btnValidate = vgui.Create("DButton", rightPanel)
    btnValidate:SetPos(btnX, btnY)
    btnValidate:SetSize(btnW, btnH)
    btnValidate:SetText("Suivant")
    btnValidate:SetFont("Ark_LabelFont")
    btnValidate:SetTextColor(Color(255, 255, 255))

    btnValidate.Paint = function(self, ww, hh)
        local col = self:IsHovered() and Color(60, 60, 60, 200) or Color(30, 30, 30, 200)
        draw.RoundedBox(ww/2, 0, 0, ww, hh, col)
    end

    btnValidate.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end
    btnValidate.DoClick = function()
         LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)

        local draft = GetDraft()
        if not isEditingMode then
            if not draft.firstName or draft.firstName == "" or not draft.lastName or draft.lastName == "" then
                 notification.AddLegacy("Veuillez entrer un prénom et un nom.", NOTIFY_ERROR, 4)
                 return
            end

            local fullName = draft.firstName .. " " .. draft.lastName
            if #fullName < 2 or #fullName > 48 then
                notification.AddLegacy("Le nom doit contenir entre 2 et 48 caractères.", NOTIFY_ERROR, 4)
                return
            end
            if not string.match(fullName, "^[A-Za-zÀ-ÿ%s%-']+$") then
                notification.AddLegacy("Le nom ne peut contenir que des lettres, espaces, tirets et apostrophes.", NOTIFY_ERROR, 4)
                return
            end
        end

        _G.ARK_PageTransitionFade(function()
            if not IsValid(creationPage1) then return end
            if IsValid(contentPanel) then contentPanel:Clear() end
            if IsValid(btnValidate) then btnValidate:SetVisible(false) end

            creationPage1.pageStep = 2

            if ARK_OpenCharacterCreatorPage2 then
                ARK_OpenCharacterCreatorPage2(creationPage1, contentPanel)
            else
                print("[ARK] Error: ARK_OpenCharacterCreatorPage2 not found!")
            end
        end)
    end
    end

    PopulatePage1()

    local btnBack = vgui.Create("DButton", creationPage1.step1Content)

    local bx, by = (ui.POSITIONS.BUTTON_BACK.x * scale), offsetY + (ui.POSITIONS.BUTTON_BACK.y * scale)
    local bw, bh = (ui.DIMENSIONS.BUTTON_BACK.w * scale), (ui.DIMENSIONS.BUTTON_BACK.h * scale)
    btnBack:SetPos(math.Round(bx), math.Round(by))
    btnBack:SetSize(math.Round(bw), math.Round(bh))
    btnBack:SetText("")
    btnBack.Paint = function(_, ww, hh)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(MatUI(ui.PATHS.BUTTON_BACK, "noclamp smooth"))
        surface.DrawTexturedRect(0, 0, ww, hh)
    end
    btnBack.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end
    btnBack.DoClick = function()
         if not IsValid(LocalPlayer()) then return end
         LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)

         if creationPage1.pageStep == 2 then

             _G.ARK_PageTransitionFade(function()
                 PopulatePage1()
                 if IsValid(btnValidate) then btnValidate:SetVisible(true) end
             end)
             return
         end

         if inWorld then
             -- Sortie du chirurgien : le drapeau d'edition doit retomber ici
             -- aussi, sinon il reste pose pour la session.
             _G.ARK_IS_EDITING_MODE = false
             if IsValid(creationPage1) then creationPage1:Remove() end
             return
         end

         if not isEditingMode then
             ARK_ShowMenuLoadingScreen()
         end

         LocalPlayer():SetNoDraw(false)
         if IsValid(LocalPlayer().ARKHead) and not LocalPlayer():GetNWBool("Ark_HideHead", false) then LocalPlayer().ARKHead:SetNoDraw(false) end

         if IsValid(creationPage1) then creationPage1:Remove() end

         if not isEditingMode then

             Ark_OpenFactionSelector()
         else
             _G.ARK_IS_EDITING_MODE = false
         end
    end

    if not isEditingMode then
        local dx, dy = (32 * scale), (23 * scale)
        local dw, dh = (ui.DIMENSIONS.BUTTON_DISCONNECT.w * scale), (ui.DIMENSIONS.BUTTON_DISCONNECT.h * scale)
        local btnDisc = vgui.Create("DButton", creationPage1.step1Content)
        btnDisc:SetPos(math.Round(dx), math.Round(dy))
        btnDisc:SetSize(math.Round(dw), math.Round(dh))
        btnDisc:SetText("")
        btnDisc.Paint = function(_, w, h)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(MatUI(ui.PATHS.BUTTON_DISCONNECT, "noclamp smooth"))
            surface.DrawTexturedRect(0, 0, w, h)
        end
        btnDisc.OnCursorEntered = function()
            LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
        end
        btnDisc.DoClick = function()
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
            RunConsoleCommand("disconnect")
        end
    end

end

net.Receive("Ark_OpenCharacterCreatorPage1", function()
    OpenCharacterCreatorPage1()
end)

-- refresh

-- refresh

-- refresh

-- refresh

