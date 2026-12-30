-- oink.industries
-- lua source: addons/ark_accessories/lua/autorun/client/cl_ark_offset_global_panel.lua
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

-- Panel staff global unifié : sélectionner un item dans la liste
-- (katana / sword / accessoire) et configurer ses offsets pour tout
-- le serveur SANS avoir besoin de l'équiper.
--
-- Live preview : un ClientsideModel suit le staff au bone configuré,
-- mis à jour à chaque tick de slider. Save broadcast aux autres clients.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local PANEL_W = 920
local PANEL_H = 640

local COL_BG       = Color(22, 22, 30)
local COL_HEADER   = Color(30, 30, 42)
local COL_ITEM     = Color(35, 35, 48)
local COL_ITEM_H   = Color(50, 50, 65)
local COL_SEL      = Color(220, 150, 60)
local COL_TEXT     = Color(220, 220, 230)
local COL_TEXT_DIM = Color(140, 140, 160)
local COL_ACCENT   = Color(70, 170, 250)
local COL_GREEN    = Color(46, 204, 113)

local BONES = {
    "ValveBiped.Bip01_Head1",
    "ValveBiped.Bip01_Neck1",
    "ValveBiped.Bip01_Spine",
    "ValveBiped.Bip01_Spine2",
    "ValveBiped.Bip01_Spine4",
    "ValveBiped.Bip01_Pelvis",
    "ValveBiped.Bip01_R_Hand",
    "ValveBiped.Bip01_L_Hand",
    "ValveBiped.Bip01_R_Clavicle",
    "ValveBiped.Bip01_L_Clavicle",
    "ValveBiped.Bip01_R_UpperArm",
    "ValveBiped.Bip01_L_UpperArm",
}

-- ───────────── Listing des items éditables ─────────────

local function BuildItemList()
    local list = {}

    -- Katanas
    if ArkKatanaSkins and ArkKatanaSkins.List then
        for _, s in ipairs(ArkKatanaSkins.List) do
            if s.boutique_id then
                list[#list + 1] = {
                    type = "katana",
                    id   = s.boutique_id,
                    name = s.name or s.boutique_id,
                    model = s.model,
                }
            end
        end
    end

    -- Swords (épée brume, etc.) — items avec swordSWEP
    if ArkItemConfig then
        local seenSwep = {}
        for itemID, cfg in pairs(ArkItemConfig) do
            if cfg.swordSWEP and cfg.swordSWEP ~= "" and not seenSwep[cfg.swordSWEP] then
                seenSwep[cfg.swordSWEP] = true
                list[#list + 1] = {
                    type = "sword",
                    id   = cfg.swordSWEP,
                    name = cfg.name or cfg.swordSWEP,
                    model = cfg.backModel or cfg.model,
                    itemID = itemID,
                }
            end
        end
    end

    -- Accessoires
    if ArkAccessories and ArkAccessories.Config and ArkAccessories.Config["tMaskOffsets"] then
        for modelPath in pairs(ArkAccessories.Config["tMaskOffsets"]) do
            list[#list + 1] = {
                type = "accessoire",
                id   = modelPath,
                name = modelPath:match("([^/]+)%.mdl$") or modelPath,
                model = modelPath,
            }
        end
    end

    table.sort(list, function(a, b)
        if a.type ~= b.type then return a.type < b.type end
        return a.name < b.name
    end)

    return list
end

-- ───────────── Lecture des offsets actuels ─────────────

-- Declare AVANT les trois fonctions de lecture ci-dessous. Il etait declare
-- 190 lignes plus bas : ReadKatana/ReadSword/ReadAccessoire resolvaient donc
-- le GLOBAL `Mode` (toujours nil), leur test `Mode == "perso"` etait mort, et
-- le panneau en mode perso pre-remplissait avec les valeurs GLOBALES — puis
-- une sauvegarde perso ecrasait le reglage du joueur avec.
local Mode = "global"  -- "global" (staff) ou "perso"

-- s (taille) recopie tel quel, sans valeur de repli : le serveur ecrit la
-- table renvoyee en REMPLACEMENT INTEGRAL, donc l'oublier ici effacait la
-- taille de l'arme a chaque sauvegarde depuis ce panneau. Laisser la cle
-- absente quand la source n'en a pas est volontaire (le rendu retombe sur 1).
local function CopyHandBack(src)
    return src and {
        x = src.x or 0, y = src.y or 0, z = src.z or 0,
        p = src.p or 0, w = src.w or 0, r = src.r or 0,
        s = src.s,
    } or nil
end

local function ReadKatana(boutiqueId)
    -- Perso : ArkKatanaSkins.PlayerOffsets[localSid][modelKey] (par modèle)
    -- Global : ArkKatanaSkins.GlobalOffsets[boutiqueId] (per-skin)
    local source = nil
    if Mode == "perso" and ArkKatanaSkins and ArkKatanaSkins.PlayerOffsets then
        local po = ArkKatanaSkins.PlayerOffsets[LocalPlayer():SteamID64()]
        if po then
            local skin = ArkKatanaSkins.GetByBoutiqueId and ArkKatanaSkins:GetByBoutiqueId(boutiqueId)
            local modelKey = (skin and skin.model) or ArkKatanaSkins.DEFAULT_MODEL
            source = po[modelKey] or po._legacy
        end
    end
    source = source or (ArkKatanaSkins and ArkKatanaSkins.GlobalOffsets and ArkKatanaSkins.GlobalOffsets[boutiqueId]) or {}
    return {
        hand = CopyHandBack(source.hand) or { x = 3, y = 1, z = 0, p = 0, w = 0, r = 0 },
        back = CopyHandBack(source.back) or { x = 15, y = -30, z = -5, p = 30, w = 260, r = 55 },
    }
end

local function ReadSword(swepClass, itemID)
    local source = nil
    if Mode == "perso" and ArkSwordOffsets and ArkSwordOffsets.PlayerOffsets then
        local po = ArkSwordOffsets.PlayerOffsets[LocalPlayer():SteamID64()]
        if po and itemID then source = po[itemID] end
    end
    source = source or (ArkSwordOffsets and ArkSwordOffsets.GlobalOffsets and ArkSwordOffsets.GlobalOffsets[swepClass]) or {}

    -- Main : le reglage que la lame applique vraiment, sinon SON placement par
    -- defaut. Une lame qui se dessine elle-meme (double lame, eventail,
    -- flute...) ignore les reglages d'avant sa marque, et son defaut n'est pas
    -- le defaut commun : pre-remplir avec celui-ci puis sauvegarder la mettait
    -- de travers.
    local hand = source.hand
    local defHand = { x = 3, y = 1, z = 0, p = 0, w = 0, r = 0 }
    if ArkSwordOffsets and ArkSwordOffsets.GetDefaultHand then
        hand = ArkSwordOffsets:HandAppliquee(swepClass, hand)
        local p, a = ArkSwordOffsets:GetDefaultHand(swepClass)
        defHand = { x = p.x, y = p.y, z = p.z, p = a.p, w = a.y, r = a.r }
    end
    return {
        hand = CopyHandBack(hand) or defHand,
        back = CopyHandBack(source.back) or { x = 15, y = -30, z = -5, p = 30, w = 260, r = 55 },
    }
end

local function ReadAccessoire(modelPath)
    if Mode == "perso" and ArkAccessoryOffsets and ArkAccessoryOffsets.PlayerOffsets then
        local po = ArkAccessoryOffsets.PlayerOffsets[LocalPlayer():SteamID64()]
        if po and po[modelPath] then
            local p = po[modelPath]
            return {
                pos   = { x = p.pos.x or 0, y = p.pos.y or 0, z = p.pos.z or 0 },
                ang   = { p = p.ang.p or 0, w = p.ang.w or 0, r = p.ang.r or 0 },
                scale = { x = p.scale and p.scale.x or 1, y = p.scale and p.scale.y or 1, z = p.scale and p.scale.z or 1 },
                bone  = p.bone or "ValveBiped.Bip01_Head1",
            }
        end
    end
    local go = ArkAccessoryOffsets and ArkAccessoryOffsets.GlobalOffsets and ArkAccessoryOffsets.GlobalOffsets[modelPath]
    if go then
        return {
            pos   = { x = go.pos.x or 0, y = go.pos.y or 0, z = go.pos.z or 0 },
            ang   = { p = go.ang.p or 0, w = go.ang.w or 0, r = go.ang.r or 0 },
            scale = { x = go.scale and go.scale.x or 1, y = go.scale and go.scale.y or 1, z = go.scale and go.scale.z or 1 },
            bone  = go.bone or "ValveBiped.Bip01_Head1",
        }
    end
    local h = ArkAccessories and ArkAccessories.Config["tMaskOffsets"][modelPath]
    if h then
        return {
            pos   = { x = h.vecPos and h.vecPos.x or 0, y = h.vecPos and h.vecPos.y or 0, z = h.vecPos and h.vecPos.z or 0 },
            ang   = { p = h.angAngle and h.angAngle.p or 0, w = h.angAngle and h.angAngle.y or 0, r = h.angAngle and h.angAngle.r or 0 },
            scale = { x = h.vecMatrix and h.vecMatrix.x or 1, y = h.vecMatrix and h.vecMatrix.y or 1, z = h.vecMatrix and h.vecMatrix.z or 1 },
            bone  = h.sBoneId or "ValveBiped.Bip01_Head1",
        }
    end
    return {
        pos = { x = 0, y = 0, z = 0 },
        ang = { p = 0, w = 0, r = 0 },
        scale = { x = 1, y = 1, z = 1 },
        bone = "ValveBiped.Bip01_Head1",
    }
end

-- ───────────── Preview ClientsideModel sur le staff ─────────────

local PreviewModels = {}  -- key = role ("hand"/"back"/"accessoire"), value = ClientsideModel

-- Le dessin de l'apercu n'est branche que lorsqu'il existe un modele a montrer (17/12/2026, FPS) : ce crochet
-- tournait sinon pour chaque joueur affiche, chez tout le monde, pour un panneau reserve au staff.
local DessinerApercus
local function Brancher()
    hook.Add("PostPlayerDraw", "ARK_OffsetGlobalPanel_Preview", DessinerApercus)
end

local function ClearPreviews()
    hook.Remove("PostPlayerDraw", "ARK_OffsetGlobalPanel_Preview")
    for _, m in pairs(PreviewModels) do
        if IsValid(m) then m:Remove() end
    end
    PreviewModels = {}
end

local function UpdatePreviewHandOrBack(role, modelPath, offsets)
    if not modelPath or modelPath == "" then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if not IsValid(PreviewModels[role]) or PreviewModels[role]:GetModel() ~= modelPath then
        if IsValid(PreviewModels[role]) then PreviewModels[role]:Remove() end
        PreviewModels[role] = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
        if not IsValid(PreviewModels[role]) then return end
        Brancher()
        PreviewModels[role]:SetNoDraw(false)
    end

    local m = PreviewModels[role]
    m._role = role
    m._offsets = offsets
    -- Pour le dos, cl_kenjutsu_back fait Spine2 puis fallback Spine
    m._bone = (role == "hand") and "ValveBiped.Bip01_R_Hand" or "ValveBiped.Bip01_Spine2"
    m._boneFallback = (role == "back") and "ValveBiped.Bip01_Spine" or nil
end

local function UpdatePreviewAccessory(modelPath, offsets, bone)
    if not modelPath or modelPath == "" then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if not IsValid(PreviewModels.accessoire) or PreviewModels.accessoire:GetModel() ~= modelPath then
        if IsValid(PreviewModels.accessoire) then PreviewModels.accessoire:Remove() end
        PreviewModels.accessoire = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
        if not IsValid(PreviewModels.accessoire) then return end
        Brancher()
        PreviewModels.accessoire:SetNoDraw(false)
    end

    local m = PreviewModels.accessoire
    m._role = "accessoire"
    m._offsets = offsets
    m._bone = bone
end

function DessinerApercus(ply)
    if ply ~= LocalPlayer() then return end

    -- Matche les transformations utilisées par le vrai rendu :
    -- - accessoire : cl_accessories.lua applique iSizeRatio = ModelScale/0.85
    --   sur la position ET le scale ; transform via LocalToWorld
    -- - katana/sword (main) : ark_swep_katana / base_kenjutsu utilisent
    --   LocalToWorld(handOff, handAng, bonePos, boneAng) sans scale ratio
    -- - katana/sword (dos)  : cl_kenjutsu_back utilise bone-frame decompo
    --   drawAng:Forward()*x + Right()*y + Up()*z, rotations dans le repère bone
    local iSizeRatio = ply:GetModelScale() / 0.85

    for _, m in pairs(PreviewModels) do
        if not IsValid(m) then continue end
        local boneIdx = ply:LookupBone(m._bone or "ValveBiped.Bip01_R_Hand")
        if not boneIdx and m._boneFallback then
            boneIdx = ply:LookupBone(m._boneFallback)
        end
        if not boneIdx then continue end
        local bp, ba = ply:GetBonePosition(boneIdx)
        if not bp or not ba then continue end
        local o = m._offsets
        if not o then continue end

        local posOff = Vector(o.x or (o.pos and o.pos.x) or 0,
                              o.y or (o.pos and o.pos.y) or 0,
                              o.z or (o.pos and o.pos.z) or 0)
        local angOff = Angle(o.p or (o.ang and o.ang.p) or 0,
                             o.w or (o.ang and o.ang.w) or 0,
                             o.r or (o.ang and o.ang.r) or 0)
        local scale = o.scale and Vector(o.scale.x or 1, o.scale.y or 1, o.scale.z or 1) or Vector(1, 1, 1)

        -- Les armes portent leur taille dans un scalaire plat "s", pas dans la
        -- table `scale` des accessoires : sans ca, le slider Taille ne faisait
        -- rien bouger dans l'apercu.
        if o.s then scale = Vector(1, 1, 1) * (tonumber(o.s) or 1) end

        local finalPos, finalAng

        if m._role == "accessoire" then
            -- Mirror exact de cl_accessories.lua : pos * iSizeRatio + scale * iSizeRatio
            local scaledPos = posOff * iSizeRatio
            finalPos, finalAng = LocalToWorld(scaledPos, angOff, bp, ba)
            scale = scale * iSizeRatio
        elseif m._role == "back" then
            -- Mirror de cl_kenjutsu_back.lua : décomposition bone-frame
            local drawAng = Angle(ba.p, ba.y, ba.r)
            finalPos = bp
                + drawAng:Forward() * posOff.x
                + drawAng:Right()   * posOff.y
                + drawAng:Up()      * posOff.z
            drawAng:RotateAroundAxis(drawAng:Up(),      angOff.y)
            drawAng:RotateAroundAxis(drawAng:Right(),   angOff.p)
            drawAng:RotateAroundAxis(drawAng:Forward(), angOff.r)
            finalAng = drawAng
        else
            -- main katana/sword : LocalToWorld direct, pas de scale ratio
            finalPos, finalAng = LocalToWorld(posOff, angOff, bp, ba)
        end

        m:SetPos(finalPos)
        m:SetAngles(finalAng)
        local mat = Matrix()
        mat:Scale(scale)
        m:EnableMatrix("RenderMultiply", mat)
        m:SetupBones()
        m:DrawModel()
    end
end

-- ───────────── UI ─────────────

local CurrentItem = nil
local CurrentData = nil
local Frame = nil

-- Row pos/ang/scale avec slider + boutons -/+ pour micro-ajustements +
-- input text précis. Le step de base dépend du nombre de décimales.
-- Modifiers : Shift = step × 10 (gros), Ctrl = step / 10 (fin)
local function MakeSlider(parent, label, min, max, decimals, getter, setter)
    local baseStep = 10 ^ (-(decimals - 1))   -- d=2 -> 0.1, d=1 -> 1, d=3 -> 0.01
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP); row:DockMargin(8, 2, 8, 2); row:SetTall(24)
    row.Paint = function() end

    local lbl = vgui.Create("DLabel", row)
    lbl:Dock(LEFT); lbl:SetWide(80)
    lbl:SetText(label)
    lbl:SetTextColor(COL_TEXT)

    local input = vgui.Create("DTextEntry", row)
    input:Dock(RIGHT); input:SetWide(70)
    input:SetNumeric(true)
    input:SetUpdateOnType(false)
    input:SetText(string.format("%." .. decimals .. "f", getter() or 0))

    local plus = vgui.Create("DButton", row)
    plus:Dock(RIGHT); plus:SetWide(22); plus:DockMargin(2, 0, 2, 0)
    plus:SetText("+")

    local minus = vgui.Create("DButton", row)
    minus:Dock(RIGHT); minus:SetWide(22); minus:DockMargin(2, 0, 2, 0)
    minus:SetText("-")

    local s = vgui.Create("DSlider", row)
    s:Dock(FILL); s:DockMargin(4, 4, 4, 4)
    s:SetLockY(0.5)

    local syncing = false

    local function ClampVal(v)
        return math.Clamp(tonumber(v) or 0, min, max)
    end

    local function Apply(v)
        v = ClampVal(v)
        setter(v)
        if not syncing then
            syncing = true
            input:SetText(string.format("%." .. decimals .. "f", v))
            local ratio = (v - min) / (max - min)
            if ratio ~= ratio or ratio == math.huge then ratio = 0.5 end
            s:SetSlideX(ratio)
            syncing = false
        end
    end

    function s:TranslateValues(x, y)
        if not syncing then
            local v = min + (max - min) * x
            Apply(v)
        end
        return x, 0.5
    end

    -- Init slider position
    do
        local v = ClampVal(getter() or 0)
        local ratio = (v - min) / (max - min)
        if ratio ~= ratio then ratio = 0.5 end
        s:SetSlideX(ratio)
    end

    input.OnEnter = function(self) Apply(self:GetText()) end
    input.OnFocusChanged = function(self, gained)
        if not gained then Apply(self:GetText()) end
    end

    -- Step de base (= 10^-(decimals-1) : d=1 ang→1, d=2 pos→0.1, d=3 scale→0.01)
    -- Modifier Shift = step ×10 (gros pas), Ctrl = step /10 (précision max)
    local function ResolveStep()
        if input:IsKeyDown(KEY_LSHIFT) or input:IsKeyDown(KEY_RSHIFT) then return baseStep * 10 end
        if input:IsKeyDown(KEY_LCONTROL) or input:IsKeyDown(KEY_RCONTROL) then return baseStep / 10 end
        return baseStep
    end

    local function Step(dir)
        local cur = tonumber(input:GetText()) or 0
        Apply(cur + dir * ResolveStep())
    end

    plus.DoClick  = function() Step( 1) end
    minus.DoClick = function() Step(-1) end

    return row
end

local function BuildKatanaSwordSliders(parent, side)
    local hdr = vgui.Create("DLabel", parent)
    hdr:Dock(TOP); hdr:DockMargin(8, 8, 8, 4); hdr:SetTall(22)
    hdr:SetText(side == "hand" and "MAIN (en combat)" or "DOS (rangée)")
    hdr:SetFont("DermaDefaultBold")
    hdr:SetColor(COL_ACCENT)

    local seg = CurrentData[side]
    MakeSlider(parent, "Pos X", -100, 100, 2, function() return seg.x end,
        function(v) seg.x = v; UpdatePreviewHandOrBack(side, CurrentItem.model, seg) end)
    MakeSlider(parent, "Pos Y", -100, 100, 2, function() return seg.y end,
        function(v) seg.y = v; UpdatePreviewHandOrBack(side, CurrentItem.model, seg) end)
    MakeSlider(parent, "Pos Z", -100, 100, 2, function() return seg.z end,
        function(v) seg.z = v; UpdatePreviewHandOrBack(side, CurrentItem.model, seg) end)
    MakeSlider(parent, "Pitch", -360, 360, 1, function() return seg.p end,
        function(v) seg.p = v; UpdatePreviewHandOrBack(side, CurrentItem.model, seg) end)
    MakeSlider(parent, "Yaw",   -360, 360, 1, function() return seg.w end,
        function(v) seg.w = v; UpdatePreviewHandOrBack(side, CurrentItem.model, seg) end)
    MakeSlider(parent, "Roll",  -360, 360, 1, function() return seg.r end,
        function(v) seg.r = v; UpdatePreviewHandOrBack(side, CurrentItem.model, seg) end)
    -- Taille : memes bornes que le clamp serveur et que le gizmo (0.05-10).
    -- Absente jusqu'ici alors que la cle etait deja persistee et rendue.
    MakeSlider(parent, "Taille", 0.05, 10, 2, function() return seg.s or 1 end,
        function(v) seg.s = v; UpdatePreviewHandOrBack(side, CurrentItem.model, seg) end)
end

local function BuildAccessoireSliders(parent)
    local hdr = vgui.Create("DLabel", parent)
    hdr:Dock(TOP); hdr:DockMargin(8, 8, 8, 4); hdr:SetTall(22)
    hdr:SetText("ACCESSOIRE")
    hdr:SetFont("DermaDefaultBold")
    hdr:SetColor(COL_ACCENT)

    MakeSlider(parent, "Pos X", -100, 100, 2, function() return CurrentData.pos.x end,
        function(v) CurrentData.pos.x = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Pos Y", -100, 100, 2, function() return CurrentData.pos.y end,
        function(v) CurrentData.pos.y = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Pos Z", -100, 100, 2, function() return CurrentData.pos.z end,
        function(v) CurrentData.pos.z = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Pitch", -180, 180, 1, function() return CurrentData.ang.p end,
        function(v) CurrentData.ang.p = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Yaw",   -180, 180, 1, function() return CurrentData.ang.w end,
        function(v) CurrentData.ang.w = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Roll",  -180, 180, 1, function() return CurrentData.ang.r end,
        function(v) CurrentData.ang.r = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Scale X", 0.05, 10, 3, function() return CurrentData.scale.x end,
        function(v) CurrentData.scale.x = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Scale Y", 0.05, 10, 3, function() return CurrentData.scale.y end,
        function(v) CurrentData.scale.y = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)
    MakeSlider(parent, "Scale Z", 0.05, 10, 3, function() return CurrentData.scale.z end,
        function(v) CurrentData.scale.z = v; UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone) end)

    local uniform = vgui.Create("DButton", parent)
    uniform:Dock(TOP); uniform:DockMargin(8, 2, 8, 2); uniform:SetTall(22)
    uniform:SetText("Scale uniforme = X")
    uniform.DoClick = function()
        CurrentData.scale.y = CurrentData.scale.x
        CurrentData.scale.z = CurrentData.scale.x
        UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone)
        chat.AddText(COL_GREEN, "[Editor] Scale uniformisé sur X = " .. tostring(CurrentData.scale.x))
    end

    -- Auto-Z pour les accessoires sur la tête : utilise OBBMaxs du head model
    -- pour calculer la hauteur du crâne et bumper X (forward = up sur Head1)
    local autoZ = vgui.Create("DButton", parent)
    autoZ:Dock(TOP); autoZ:DockMargin(8, 2, 8, 2); autoZ:SetTall(22)
    autoZ:SetText("Snap au sommet du crâne (head mesh)")
    autoZ.DoClick = function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local headEnt = ply.ARKHead
        if not IsValid(headEnt) then
            chat.AddText(Color(220, 100, 100), "[Editor] Pas de head model détecté sur ton perso.")
            return
        end
        local maxs = headEnt:OBBMaxs()
        local mins = headEnt:OBBMins()
        local height = math.max(maxs.z or 0, math.abs(mins.z or 0))
        if height < 4 then height = 8 end
        CurrentData.pos.x = height  -- Head1 forward = up dans le repère bone
        CurrentData.pos.y = 0
        CurrentData.pos.z = 0
        CurrentData.bone = "ValveBiped.Bip01_Head1"
        UpdatePreviewAccessory(CurrentItem.model, CurrentData, CurrentData.bone)
        chat.AddText(COL_GREEN, "[Editor] Snap appliqué : pos.X = " .. string.format("%.1f", height) .. " (sommet du crâne).")
    end

    local boneLbl = vgui.Create("DLabel", parent)
    boneLbl:Dock(TOP); boneLbl:DockMargin(8, 6, 8, 2); boneLbl:SetTall(18)
    boneLbl:SetText("Bone d'attache :")
    boneLbl:SetColor(COL_TEXT)

    local boneCombo = vgui.Create("DComboBox", parent)
    boneCombo:Dock(TOP); boneCombo:DockMargin(8, 2, 8, 4); boneCombo:SetTall(22)
    for _, b in ipairs(BONES) do
        boneCombo:AddChoice(b, b, b == CurrentData.bone)
    end
    boneCombo.OnSelect = function(_, _, _, data)
        CurrentData.bone = data
        UpdatePreviewAccessory(CurrentItem.model, CurrentData, data)
    end
end

local function SelectItem(item)
    CurrentItem = item
    ClearPreviews()

    if item.type == "katana" then
        CurrentData = ReadKatana(item.id)
        UpdatePreviewHandOrBack("hand", item.model, CurrentData.hand)
        UpdatePreviewHandOrBack("back", item.model, CurrentData.back)
    elseif item.type == "sword" then
        CurrentData = ReadSword(item.id, item.itemID)
        UpdatePreviewHandOrBack("hand", item.model, CurrentData.hand)
        UpdatePreviewHandOrBack("back", item.model, CurrentData.back)
    elseif item.type == "accessoire" then
        CurrentData = ReadAccessoire(item.id)
        UpdatePreviewAccessory(item.model, CurrentData, CurrentData.bone)
    end

    if IsValid(Frame) and IsValid(Frame.RightContent) then
        Frame.RightContent:Clear()
        local title = vgui.Create("DLabel", Frame.RightContent)
        title:Dock(TOP); title:DockMargin(8, 4, 8, 4); title:SetTall(24)
        title:SetText("[" .. item.type:upper() .. "] " .. item.name)
        title:SetFont("DermaLarge")
        title:SetColor(COL_TEXT)

        local id = vgui.Create("DLabel", Frame.RightContent)
        id:Dock(TOP); id:DockMargin(8, 0, 8, 4); id:SetTall(16)
        id:SetText("ID : " .. item.id)
        id:SetColor(COL_TEXT_DIM)

        if item.type == "katana" or item.type == "sword" then
            BuildKatanaSwordSliders(Frame.RightContent, "hand")
            BuildKatanaSwordSliders(Frame.RightContent, "back")
        else
            BuildAccessoireSliders(Frame.RightContent)
        end

        local saveBtn = vgui.Create("DButton", Frame.RightContent)
        saveBtn:Dock(TOP); saveBtn:DockMargin(8, 8, 8, 4); saveBtn:SetTall(32)
        if Mode == "perso" then
            saveBtn:SetText("SAUVEGARDER POUR MOI (perso)")
        else
            saveBtn:SetText("SAUVEGARDER POUR TOUT LE SERVEUR")
        end
        saveBtn.DoClick = function()
            local msgName, payload, idArg

            if item.type == "katana" then
                payload = util.TableToJSON({ hand = CurrentData.hand, back = CurrentData.back })
                if Mode == "perso" then
                    -- ARK_Katana_SaveOffsets attend modelKey + payload (perso par modèle)
                    msgName = "ARK_Katana_SaveOffsets"
                    idArg = item.model or (ArkKatanaSkins and ArkKatanaSkins.DEFAULT_MODEL)
                else
                    msgName = "ARK_KatanaGlobal_Save"
                    idArg = item.id
                end
            elseif item.type == "sword" then
                payload = util.TableToJSON({ hand = CurrentData.hand, back = CurrentData.back })
                if Mode == "perso" then
                    msgName = "ARK_Sword_SaveOffsets"
                    idArg = item.itemID or item.id
                else
                    msgName = "ARK_SwordGlobal_Save"
                    idArg = item.id
                end
            else
                payload = util.TableToJSON({
                    pos = CurrentData.pos, ang = CurrentData.ang,
                    scale = CurrentData.scale, bone = CurrentData.bone,
                })
                msgName = (Mode == "perso") and "ARK_AccessoryOffsets_PersoSave" or "ARK_AccessoryOffsets_GlobalSave"
                idArg = item.id
            end

            net.Start(msgName)
                if idArg then net.WriteString(idArg) end
                net.WriteString(payload)
            net.SendToServer()
            local scopeStr = (Mode == "perso") and "perso" or "global"
            chat.AddText(COL_GREEN, "[Offset " .. scopeStr .. "] Sauvegardé pour " .. item.name)
        end

        if Mode == "perso" and item.type == "accessoire" then
            local resetBtn = vgui.Create("DButton", Frame.RightContent)
            resetBtn:Dock(TOP); resetBtn:DockMargin(8, 4, 8, 4); resetBtn:SetTall(26)
            resetBtn:SetText("Reset perso (utiliser global / défaut)")
            resetBtn.DoClick = function()
                net.Start("ARK_AccessoryOffsets_PersoReset")
                    net.WriteString(item.id)
                net.SendToServer()
                chat.AddText(Color(200, 180, 100), "[Editor] Offset perso réinitialisé.")
            end
        end
    end
end

local function BuildItemRow(parent, item, onClick)
    local row = vgui.Create("DButton", parent)
    row:Dock(TOP); row:DockMargin(2, 2, 2, 0); row:SetTall(28)
    row:SetText("")
    row.Paint = function(self, w, h)
        local hovered = self:IsHovered()
        local sel = (CurrentItem and CurrentItem.id == item.id and CurrentItem.type == item.type)
        local c = sel and COL_SEL or (hovered and COL_ITEM_H or COL_ITEM)
        draw.RoundedBox(4, 0, 0, w, h, c)
        local tagColor = item.type == "katana" and Color(220, 100, 100)
                       or item.type == "sword" and Color(100, 180, 220)
                       or Color(160, 220, 120)
        draw.RoundedBox(2, 4, 4, 60, h - 8, tagColor)
        draw.SimpleText(item.type:upper():sub(1, 6), "DermaDefaultBold", 34, h / 2, COL_BG, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(item.name, "DermaDefault", 72, h / 2, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    row.DoClick = function() onClick(item) end
    return row
end

local function OpenPanel(mode)
    Mode = (mode == "perso") and "perso" or "global"

    if IsValid(Frame) then Frame:Remove() end
    ClearPreviews()
    CurrentItem = nil
    CurrentData = nil

    Frame = vgui.Create("DFrame")
    Frame:SetSize(PANEL_W, PANEL_H)
    Frame:Center()
    Frame:SetTitle("ARK Offset Editor — " .. ((Mode == "perso") and "PERSO" or "GLOBAL (Staff)"))
    Frame:MakePopup()
    Frame.OnClose = function()
        ClearPreviews()
        CurrentItem = nil
        CurrentData = nil
    end
    Frame.Paint = function(_, w, h) draw.RoundedBox(8, 0, 0, w, h, COL_BG) end

    local left = vgui.Create("DPanel", Frame)
    left:Dock(LEFT); left:SetWide(360)
    left:DockMargin(4, 28, 4, 4)
    left.Paint = function(_, w, h) draw.RoundedBox(6, 0, 0, w, h, COL_HEADER) end

    local search = vgui.Create("DTextEntry", left)
    search:Dock(TOP); search:DockMargin(6, 6, 6, 4); search:SetTall(24)
    search:SetPlaceholderText("Rechercher…")

    local scroll = vgui.Create("DScrollPanel", left)
    scroll:Dock(FILL); scroll:DockMargin(4, 0, 4, 4)

    local right = vgui.Create("DScrollPanel", Frame)
    right:Dock(FILL); right:DockMargin(0, 28, 4, 4)
    Frame.RightContent = right

    local placeholder = vgui.Create("DLabel", right)
    placeholder:Dock(TOP); placeholder:DockMargin(12, 12, 12, 0); placeholder:SetTall(40)
    placeholder:SetText("← Sélectionne un item dans la liste à gauche")
    placeholder:SetColor(COL_TEXT_DIM)

    local allItems = BuildItemList()
    local rows = {}

    local function Rebuild(query)
        scroll:Clear()
        table.Empty(rows)
        local q = (query or ""):lower()
        local count = 0
        for _, item in ipairs(allItems) do
            if q == "" or item.name:lower():find(q, 1, true) or item.id:lower():find(q, 1, true) or item.type:find(q, 1, true) then
                rows[#rows + 1] = BuildItemRow(scroll, item, SelectItem)
                count = count + 1
                if count > 500 then break end
            end
        end
    end

    Rebuild("")
    search.OnChange = function(self) Rebuild(self:GetValue()) end
end

ARK_OffsetGlobalPanel_Open = function(mode) OpenPanel(mode) end

-- Ouvre le panel et sélectionne directement un item par son modelPath
-- (ou son swepClass / boutique_id). Utile pour les actions inventaire.
ARK_OffsetGlobalPanel_OpenForItem = function(mode, itemKey)
    OpenPanel(mode)
    timer.Simple(0.05, function()
        if not IsValid(Frame) then return end
        local allItems = BuildItemList()
        for _, item in ipairs(allItems) do
            if item.id == itemKey or item.model == itemKey then
                SelectItem(item)
                return
            end
        end
    end)
end

concommand.Add("ark_offset_editor_global", function() OpenPanel("global") end)
concommand.Add("ark_offset_editor_perso", function() OpenPanel("perso") end)

