-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/cl_emote_menu.lua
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

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(22, 27, 32, 245), Color(230, 230, 230), Color(255, 255, 255), Color(28, 33, 40, 200),
    Color(40, 46, 55, 230), Color(18, 22, 28, 220), Color(240, 240, 240), Color(170, 170, 170),
    Color(20, 24, 30, 248), Color(30, 38, 48, 255), Color(235, 235, 235), Color(16, 20, 26, 235),
    Color(34, 40, 49, 235), Color(130, 130, 130), Color(255, 205, 80), Color(120, 220, 140),
    Color(235, 200, 200) }

if not CLIENT then return end

ARK_EMOTE = ARK_EMOTE or {}

local NUM_SLOTS  = 8
local NUM_PAGES  = 5
local SAVE_FILE  = "ark_emote_wheel.json"
local WHEEL_RATIO = 1.30

local MAT_WHEEL_BASE
local MAT_SELECTOR
local MAT_EDIT_BUTTON
local MAT_EDIT_BG
local MAT_SECTORS
MAT_SECTORS = {}

local function ResolveMat(path)
    local m = Material(path, "smooth noclamp")
    return m
end

-- Interpolation de couleur pour des hovers/transitions lissés.
local function LerpCol(t, a, b)
    return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a, b.a))
end

-- Hover lissé réutilisable : met à jour s.hovLerp et retourne la couleur.
local function SmoothHoverBG(s, base, hovCol, speed)
    s.hovLerp = Lerp(FrameTime() * (speed or 14), s.hovLerp or 0, s:IsHovered() and 1 or 0)
    return LerpCol(s.hovLerp, base, hovCol)
end

-- 18/12 : seule l'image de fond de la roue est dessinee. Les 8 images de secteur (_01 a _08) n'existent pas dans
-- l'article 1 et etaient redemandees a chaque image tant que la roue est ouverte ; le selecteur et le bouton ne sont
-- jamais dessines. Le fond d'edition ne se charge que pour l'ecran d'edition.
local function EnsureMaterials(edition)
    if not MAT_WHEEL_BASE or MAT_WHEEL_BASE:IsError() then
        MAT_WHEEL_BASE = ResolveMat("ark_anim_menu/wheel_background_select_v2_09.png")
    end
    if edition and (not MAT_EDIT_BG or MAT_EDIT_BG:IsError()) then
        MAT_EDIT_BG = ResolveMat("ark_anim_menu/anim_edit_background_v3.png")
    end
end

timer.Simple(0, EnsureMaterials)
timer.Simple(2, EnsureMaterials)
timer.Simple(6, EnsureMaterials)
timer.Simple(15, EnsureMaterials)

ARK_EMOTE.WheelPages   = ARK_EMOTE.WheelPages   or {}
ARK_EMOTE.CurrentPage  = ARK_EMOTE.CurrentPage  or 1

local function EnsurePage(p)
    ARK_EMOTE.WheelPages[p] = ARK_EMOTE.WheelPages[p] or {}
end
for p = 1, NUM_PAGES do EnsurePage(p) end

function ARK_EMOTE:RefreshSlotsRef()
    self.WheelSlots = self.WheelPages[self.CurrentPage] or {}
end

function ARK_EMOTE:SaveWheel()
    local pages = {}
    for p = 1, NUM_PAGES do
        local slots = {}
        local src = self.WheelPages[p] or {}
        for i = 1, NUM_SLOTS do
            slots[i] = src[i] or false
        end
        pages[p] = slots
    end
    file.Write(SAVE_FILE, util.TableToJSON({ version = 2, currentPage = self.CurrentPage, pages = pages }))
end

function ARK_EMOTE:LoadWheel()
    if not file.Exists(SAVE_FILE, "DATA") then return end
    local raw = file.Read(SAVE_FILE, "DATA")
    local data = util.JSONToTable(raw) or {}

    if data.version == 2 and istable(data.pages) then
        for p = 1, NUM_PAGES do
            EnsurePage(p)
            local src = data.pages[p] or {}
            for i = 1, NUM_SLOTS do
                self.WheelPages[p][i] = (istable(src[i]) and src[i].cat) and src[i] or nil
            end
        end
        self.CurrentPage = math.Clamp(tonumber(data.currentPage) or 1, 1, NUM_PAGES)
    else

        EnsurePage(1)
        for i = 1, NUM_SLOTS do
            self.WheelPages[1][i] = (istable(data[i]) and data[i].cat) and data[i] or nil
        end
        self.CurrentPage = 1
    end

    self:RefreshSlotsRef()
end

ARK_EMOTE:LoadWheel()
ARK_EMOTE:RefreshSlotsRef()

-- ─── Favoris (persistés chez le joueur, fichier DATA) ─────────────
local FAV_FILE = "ark_emote_favorites.json"
ARK_EMOTE.Favorites = ARK_EMOTE.Favorites or {}

local function FavKey(catIdx, emoteIdx)
    return tostring(catIdx) .. ":" .. tostring(emoteIdx)
end

function ARK_EMOTE:LoadFavorites()
    self.Favorites = {}
    if not file.Exists(FAV_FILE, "DATA") then return end
    local data = util.JSONToTable(file.Read(FAV_FILE, "DATA") or "") or {}
    for _, k in ipairs(data.favorites or {}) do
        self.Favorites[k] = true
    end
end

function ARK_EMOTE:SaveFavorites()
    local list = {}
    for k in pairs(self.Favorites) do list[#list + 1] = k end
    file.Write(FAV_FILE, util.TableToJSON({ version = 1, favorites = list }))
end

function ARK_EMOTE:IsFavorite(catIdx, emoteIdx)
    return self.Favorites[FavKey(catIdx, emoteIdx)] == true
end

function ARK_EMOTE:ToggleFavorite(catIdx, emoteIdx)
    local k = FavKey(catIdx, emoteIdx)
    self.Favorites[k] = (not self.Favorites[k]) or nil
    self:SaveFavorites()
end

ARK_EMOTE:LoadFavorites()

function ARK_EMOTE:SwitchPage(delta)
    self.CurrentPage = ((self.CurrentPage - 1 + delta) % NUM_PAGES) + 1
    self:RefreshSlotsRef()
    self:SaveWheel()
    surface.PlaySound("ark_sound/ark_hover.wav")
end

function ARK_EMOTE:GetSlotEmote(slotIndex)
    local slot = self.WheelSlots and self.WheelSlots[slotIndex]
    if not slot or not self.Categories then return nil end
    local cat = self.Categories[slot.cat]
    if not cat then return nil end
    local emote = cat.emotes[slot.emote]
    if not emote then return nil end
    return emote, slot.cat, slot.emote
end

function ARK_EMOTE:GetSlotAnim(slotIndex)
    local emote = self:GetSlotEmote(slotIndex)
    if not emote then return nil end
    return emote.loop or emote.start or emote.anim
end

local previewBody, previewHead
local previewCurrentAnim = ""

local function CleanupPreview()
    if IsValid(previewBody) then previewBody:Remove() end
    if IsValid(previewHead) then previewHead:Remove() end
    previewBody = nil
    previewHead = nil
    previewCurrentAnim = ""
end

local function EnsurePreviewModel()
    if IsValid(previewBody) then return true end
    CleanupPreview()

    local ply = LocalPlayer()
    if not IsValid(ply) then return false end

    local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
    local bodyModel = (data and data.body and data.body ~= "") and data.body or ply:GetModel()
    local headModel = data and data.head or ""

    previewBody = ClientsideModel(bodyModel, RENDERGROUP_OPAQUE)
    if not IsValid(previewBody) then return false end
    previewBody:SetNoDraw(true)
    previewBody:SetSolid(SOLID_NONE)
    previewBody:SetMoveType(MOVETYPE_NONE)
    previewBody:SetPos(Vector(0, 0, 0))
    previewBody:SetAngles(Angle(0, 0, 0))
    previewBody:ResetSequence("walk_all")

    if headModel ~= "" then
        previewHead = ClientsideModel(headModel, RENDERGROUP_OPAQUE)
        if IsValid(previewHead) then previewHead:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if IsValid(previewHead) then
            previewHead:SetNoDraw(true)
            previewHead:SetSolid(SOLID_NONE)
            previewHead:SetMoveType(MOVETYPE_NONE)
            previewHead:SetParent(previewBody)
            previewHead:AddEffects(EF_BONEMERGE)
        end
    end

    if data then
        if IsValid(previewHead) and ARK_HabillerTete then
            -- Bandeau, cheveux, yeux, cicatrices, peau et flexes : tout passe
            -- par la porte commune, sinon cet apercu prend une nouveaute de
            -- retard a chaque fois qu'on en ajoute une a la creation.
            ARK_HabillerTete(previewHead, previewBody, {
                subMats  = data.subMats,
                skin     = data.skin,
                flexes   = data.flexes,
                hairBG   = data.hairBG,
                bodySkin = data.bodySkin,
                -- c'est l'apercu du joueur local, donc ses pupilles speciales
                owner    = ply,
            })
        else
            -- Sans tete, la porte commune ressort aussitot : le corps garderait
            -- sa coiffure et son skin d'origine, on les pose donc a la main.
            if data.hairBG then
                for g = 0, previewBody:GetNumBodyGroups() - 1 do
                    local bgName = previewBody:GetBodygroupName(g)
                    if bgName and bgName:lower():find("headgear") then
                        previewBody:SetBodygroup(g, ARK_BodygroupCraneNu(data.hairBG))
                        break
                    end
                end
            end

            if data.bodySkin then
                previewBody:SetSkin(data.bodySkin)
            end
        end
    end

    return true
end

local function SetPreviewAnimation(animName)
    if not IsValid(previewBody) or not animName then return end
    if animName == previewCurrentAnim then return end
    previewCurrentAnim = animName

    local seq = previewBody:LookupSequence(animName)
    if seq and seq >= 0 then
        previewBody:ResetSequence(seq)
        previewBody:SetCycle(0)
        previewBody:SetPlaybackRate(1)
    end
end

local function DrawPreview3D(screenX, screenY, screenW, screenH)
    if not IsValid(previewBody) then return end

    previewBody:FrameAdvance(FrameTime())

    local mins, maxs = previewBody:GetRenderBounds()
    local center = (mins + maxs) * 0.5
    local size   = maxs - mins
    local FOV    = 45
    local maxExtent = math.max(size.x, size.y, size.z)

    local distance = (maxExtent * 0.6) / math.tan(math.rad(FOV * 0.5)) * 1.2

    local lookAt = center
    local camPos = Vector(lookAt.x + distance * 0.7, lookAt.y + distance * 0.7, lookAt.z + size.z * 0.15)

    cam.Start3D(camPos, (lookAt - camPos):Angle(), FOV, screenX, screenY, screenW, screenH, 5, 4096)
        render.SuppressEngineLighting(true)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)

        render.SetAmbientLight(0.3, 0.3, 0.3)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
        render.SetModelLighting(BOX_RIGHT, 0.5, 0.5, 0.5)
        render.SetModelLighting(BOX_LEFT, 0.5, 0.5, 0.5)
        render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
        render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

        if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(previewBody, LocalPlayer()) end
        previewBody:DrawModel()

        if IsValid(previewHead) then
            if previewHead.ARK_Flexes then
                for fi = 0, previewHead:GetFlexNum() - 1 do
                    local fname = previewHead:GetFlexName(fi)
                    previewHead:SetFlexWeight(fi, previewHead.ARK_Flexes[fname] or 0)
                end
            end
            previewHead:DrawModel()
            if ARK_DessinerCheveux then ARK_DessinerCheveux(previewHead) end
        end

        render.SuppressEngineLighting(false)
    cam.End3D()
end

local function DrawSectorPoly(cx, cy, startAngleDeg, endAngleDeg, radius, col)
    surface.SetDrawColor(col)
    draw.NoTexture()
    local poly = { { x = cx, y = cy } }
    for a = startAngleDeg, endAngleDeg, 3 do
        table.insert(poly, { x = cx + math.cos(math.rad(a)) * radius, y = cy + math.sin(math.rad(a)) * radius })
    end
    table.insert(poly, { x = cx + math.cos(math.rad(endAngleDeg)) * radius, y = cy + math.sin(math.rad(endAngleDeg)) * radius })
    surface.DrawPoly(poly)
end

-- Polices de la charte, et mises a l'echelle : les tailles fixes se
-- retrouvaient minuscules dans une roue, elle, calee sur la hauteur d'ecran.
local function ArkWheel_Fonts()
    local sc = ScrH() / 1080
    local function T(v) return math.max(10, math.floor(v * sc)) end
    surface.CreateFont("ArkWheel_Title",  { font = "Chinese Rocks Rg", size = T(28), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkWheel_Slot",   { font = "Poppins",         size = T(18), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkWheel_Hint",   { font = "Poppins",         size = T(15), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkWheel_Big",    { font = "Chinese Rocks Rg", size = T(24), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkWheel_BtnLrg", { font = "Poppins",         size = T(18), weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkWheel_Arrow",  { font = "Poppins",         size = T(28), weight = 700, antialias = true, extended = true })
end

ArkWheel_Fonts()
hook.Add("OnScreenSizeChanged", "ArkWheel_Fonts", ArkWheel_Fonts)

ARK_EMOTE.MenuOpen = false
local wheelState = nil

-- Duo dont le modele du joueur n'a pas (encore) les animations : on ne le propose pas.
local function DuoAbsent(emote)
    return emote.duo ~= nil and not (ARK_DUO and ARK_DUO.Proposable(LocalPlayer(), emote.duo))
end

function ARK_EMOTE:OpenEditMenu()
    if IsValid(self.EditMenu) then self.EditMenu:Remove() end

    EnsureMaterials(true)

    if IsValid(self.WheelPanel) then
        self.WheelPanel:SetVisible(false)
    end

    local scrW, scrH = ScrW(), ScrH()
    local sc = scrH / 1080
    local fW = math.floor(820 * sc)
    local fH = math.floor(620 * sc)

    local frame = vgui.Create("DFrame")
    frame:SetSize(fW, fH)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.12, 0)
    self.EditMenu = frame

    frame.OnRemove = function()
        if IsValid(ARK_EMOTE.WheelPanel) then
            ARK_EMOTE.WheelPanel:SetVisible(true)
        end
    end

    frame.Paint = function(s, w, h)
        if MAT_EDIT_BG and not MAT_EDIT_BG:IsError() then
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(MAT_EDIT_BG)
            surface.DrawTexturedRect(0, 0, w, h)
        else
            draw.RoundedBox(12, 0, 0, w, h, _CP[1])
            surface.SetDrawColor(50, 55, 60, 255)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
        end
        draw.SimpleText("Configuration des animations", "ArkWheel_Title",
            w * 0.5, math.floor(20 * sc), _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(math.floor(28 * sc), math.floor(28 * sc))
    closeBtn:SetPos(fW - math.floor(28 * sc) - math.floor(18 * sc), math.floor(18 * sc))
    closeBtn:SetText("")
    closeBtn.Paint = function(s, w, h)
        local hover = s:IsHovered()
        draw.RoundedBox(6, 0, 0, w, h, Color(60, 30, 30, hover and 220 or 140))
        draw.SimpleText("X", "ArkWheel_Slot", w * 0.5, h * 0.5, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        frame:AlphaTo(0, 0.1, 0, function() if IsValid(frame) then frame:Remove() end end)
    end

    local headerY = math.floor(74 * sc)
    local btnW, btnH = math.floor(36 * sc), math.floor(28 * sc)

    local pageLabel = vgui.Create("DLabel", frame)
    pageLabel:SetFont("ArkWheel_Big")
    pageLabel:SetTextColor(Color(240, 240, 240))
    pageLabel:SetText(self.CurrentPage .. " / " .. NUM_PAGES)
    pageLabel:SizeToContents()
    pageLabel:SetPos(fW * 0.5 - pageLabel:GetWide() / 2, headerY)

    local function RefreshPageLabel()
        pageLabel:SetText(ARK_EMOTE.CurrentPage .. " / " .. NUM_PAGES)
        pageLabel:SizeToContents()
        pageLabel:SetPos(fW * 0.5 - pageLabel:GetWide() / 2, headerY)
    end

    local btnLeft = vgui.Create("DButton", frame)
    btnLeft:SetSize(btnW, btnH)
    btnLeft:SetText("")
    btnLeft.Paint = function(s, w, h)
        local hover = s:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, Color(43, 50, 62, hover and 220 or 160))
        draw.SimpleText("<", "ArkWheel_Arrow", w * 0.5, h * 0.5 - 2 * sc, _CP[3], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local btnRight = vgui.Create("DButton", frame)
    btnRight:SetSize(btnW, btnH)
    btnRight:SetText("")
    btnRight.Paint = function(s, w, h)
        local hover = s:IsHovered()
        draw.RoundedBox(8, 0, 0, w, h, Color(43, 50, 62, hover and 220 or 160))
        draw.SimpleText(">", "ArkWheel_Arrow", w * 0.5, h * 0.5 - 2 * sc, _CP[3], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local function RepositionHeader()
        local lblW = pageLabel:GetWide()
        local cx = fW * 0.5
        btnLeft:SetPos(math.floor(cx - lblW * 0.5 - 8 * sc - btnW), headerY)
        btnRight:SetPos(math.floor(cx + lblW * 0.5 + 8 * sc), headerY)
    end
    RepositionHeader()

    local listY = headerY + btnH + math.floor(20 * sc)
    local listX = math.floor(40 * sc)
    local listW = math.floor(420 * sc)
    local listH = fH - listY - math.floor(40 * sc)

    local list = vgui.Create("DPanel", frame)
    list:SetPos(listX, listY)
    list:SetSize(listW, listH)
    list.Paint = nil

    local slotControls = {}
    local rowH = math.floor(46 * sc)

    local function BuildEmoteOptions(combo)
        combo:Clear()
        combo:AddChoice("(Vide)", { cat = false, emote = false })
        if not ARK_EMOTE.Categories then return end
        for catIdx, category in ipairs(ARK_EMOTE.Categories) do
            for emoteIdx, emote in ipairs(category.emotes) do
                -- Masque les emotes VIP verrouillees (non VIP / non superadmin).
                local locked = ARK_EMOTE.IsVIPEmote and ARK_EMOTE:IsVIPEmote(emote)
                    and not (ARK_EMOTE.CanUseEmote and ARK_EMOTE:CanUseEmote(LocalPlayer(), emote))
                if not locked and not DuoAbsent(emote) then
                    local label = string.format("[%s] %s", category.name, emote.name)
                    combo:AddChoice(label, { cat = catIdx, emote = emoteIdx })
                end
            end
        end
    end

    local previewSlotIndex = nil
    local function SetEditPreviewFromSlot(slotIdx)
        previewSlotIndex = slotIdx
        EnsurePreviewModel()
        local emote = ARK_EMOTE:GetSlotEmote(slotIdx)
        if emote then
            local animName = emote.loop or emote.start or emote.anim
            if animName then SetPreviewAnimation(animName) end
        end
    end

    local function RefreshSlotControls()
        for i = 1, NUM_SLOTS do
            local cb = slotControls[i]
            if IsValid(cb) then
                local slot = ARK_EMOTE.WheelSlots and ARK_EMOTE.WheelSlots[i]
                if slot and slot.cat and ARK_EMOTE.Categories[slot.cat] then
                    local cat = ARK_EMOTE.Categories[slot.cat]
                    local em  = cat.emotes[slot.emote]
                    if em then
                        cb:SetValue(string.format("[%s] %s", cat.name, em.name))
                    else
                        cb:SetValue("(Vide)")
                    end
                else
                    cb:SetValue("(Vide)")
                end
            end
        end
    end

    for i = 1, NUM_SLOTS do
        local row = vgui.Create("DPanel", list)
        row:SetTall(rowH)
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, math.floor(8 * sc))
        row.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, _CP[4])
        end

        local label = vgui.Create("DLabel", row)
        label:SetFont("ArkWheel_Slot")
        label:SetTextColor(Color(220, 220, 220))
        label:SetText("Slot " .. i)
        label:SetWide(math.floor(70 * sc))
        label:Dock(LEFT)
        label:DockMargin(math.floor(14 * sc), 0, math.floor(8 * sc), 0)
        label:SetContentAlignment(4)

        local combo = vgui.Create("DComboBox", row)
        combo:Dock(FILL)
        combo:DockMargin(0, math.floor(8 * sc), math.floor(14 * sc), math.floor(8 * sc))
        combo:SetFont("ArkWheel_Slot")
        combo:SetSortItems(false)
        combo.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, _CP[5])
            if s:IsHovered() then
                surface.SetDrawColor(120, 140, 170, 80)
                surface.DrawRect(0, 0, w, h)
            end
        end
        BuildEmoteOptions(combo)

        combo.OnSelect = function(_, _, _, data)
            if not data then return end
            if not data.cat or not data.emote then
                ARK_EMOTE.WheelSlots[i] = nil
            else
                ARK_EMOTE.WheelSlots[i] = { cat = data.cat, emote = data.emote }
            end
            ARK_EMOTE:SaveWheel()
            SetEditPreviewFromSlot(i)
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")
        end

        row.OnCursorEntered = function()
            SetEditPreviewFromSlot(i)
        end

        slotControls[i] = combo
    end

    RefreshSlotControls()

    local prevX = listX + listW + math.floor(20 * sc)
    local prevY = listY
    local prevW = fW - prevX - math.floor(40 * sc)
    local prevH = listH

    local previewPanel = vgui.Create("DPanel", frame)
    previewPanel:SetPos(prevX, prevY)
    previewPanel:SetSize(prevW, prevH)
    previewPanel.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, _CP[6])
        surface.SetDrawColor(60, 70, 85, 220)
        surface.DrawOutlinedRect(0, 0, w, h, 2)

        if IsValid(previewBody) then
            local sx, sy = s:LocalToScreen(0, 0)
            DrawPreview3D(sx, sy, w, h)
        end

        if previewSlotIndex then
            local emote = ARK_EMOTE:GetSlotEmote(previewSlotIndex)
            if emote then
                draw.SimpleText(emote.name, "ArkWheel_Big", w * 0.5, h - math.floor(24 * sc),
                    _CP[7], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("Slot " .. previewSlotIndex .. " : vide", "ArkWheel_Slot",
                    w * 0.5, h - math.floor(24 * sc), _CP[8],
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        else
            draw.SimpleText("Survolez un slot pour previsualiser", "ArkWheel_Hint",
                w * 0.5, h * 0.5, _CP[8], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    btnLeft.DoClick = function()
        ARK_EMOTE:SwitchPage(-1)
        RefreshPageLabel()
        RepositionHeader()
        RefreshSlotControls()
    end
    btnRight.DoClick = function()
        ARK_EMOTE:SwitchPage(1)
        RefreshPageLabel()
        RepositionHeader()
        RefreshSlotControls()
    end

    EnsurePreviewModel()

    frame.OnRemove = function()
        ARK_EMOTE.EditMenu = nil
    end
end

local function CleanupSlotPreviews()
    if not wheelState or not wheelState.slotPanels then return end
    for i, pnl in pairs(wheelState.slotPanels) do
        if IsValid(pnl) then pnl:Remove() end
        wheelState.slotPanels[i] = nil
    end
end

local function AttachSlotHead(pnl, data)
    if not IsValid(pnl) or not IsValid(pnl.Entity) then return end
    if not data or not data.head or data.head == "" then return end

    local head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
    if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
    if not IsValid(head) then return end
    head:SetNoDraw(true)
    head:SetSolid(SOLID_NONE)
    head:SetMoveType(MOVETYPE_NONE)
    head:SetParent(pnl.Entity)
    head:AddEffects(EF_BONEMERGE)

    -- Une seule porte pour habiller une tete : ce bloc repeignait ses
    -- sous-materiaux dans son coin, donc il ignorait les cicatrices et l'iris
    -- que le reste du jeu affiche. Le corps du panneau part avec l'appel parce
    -- que la coiffure se pose sur les deux.
    -- Le skin du corps reste au dessus (SetSkin par l'appelant) : on ne le
    -- redonne pas ici pour ne rien changer a ce qui est deja pose.
    if ARK_HabillerTete then
        ARK_HabillerTete(head, pnl.Entity, {
            subMats = data.subMats,
            skin    = data.skin,
            flexes  = data.flexes,
            hairBG  = data.hairBG,
            -- ces apercus sont toujours ceux du joueur local : ses pupilles
            -- speciales doivent primer comme en jeu
            owner   = LocalPlayer(),
        })
    end

    pnl._head = head
end

local function UpdateWheelSlotModels()
    if not wheelState or not IsValid(wheelState.panel) then return end

    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end

    wheelState.slotPanels = wheelState.slotPanels or {}

    local cx, cy = wheelState.cx, wheelState.cy
    local radius = wheelState.previewRadius or (ScrH() * 0.19)
    local pW     = wheelState.previewW or math.floor(ScrH() * 0.08)
    local pH     = wheelState.previewH or math.floor(ScrH() * 0.13)

    local data       = _G.ArkPlayerModels and _G.ArkPlayerModels[pLocal:EntIndex()]
    local localModel = (data and data.body and data.body ~= "") and data.body or pLocal:GetModel()
    local localSkin  = (data and data.bodySkin) or pLocal:GetSkin()

    for i = 1, NUM_SLOTS do
        local emote   = ARK_EMOTE:GetSlotEmote(i)
        local seqName = ARK_EMOTE:GetSlotAnim(i)
        local pnl     = wheelState.slotPanels[i]

        if not emote or not seqName or seqName == "" then

            if IsValid(pnl) then pnl:SetVisible(false) end
        else

            if IsValid(pnl) and pnl._model ~= localModel then
                if IsValid(pnl._head) then pnl._head:Remove() end
                pnl:Remove()
                pnl = nil
                wheelState.slotPanels[i] = nil
            end

            if not IsValid(pnl) then
                pnl = vgui.Create("DModelPanel", wheelState.panel)
                pnl:SetSize(pW, pH)
                pnl:SetMouseInputEnabled(false)
                pnl:SetModel(localModel)
                pnl:SetFOV(60)
                pnl._model = localModel
                pnl._currentAnim = nil
                pnl._seqIdx = -1
                pnl._animStart = CurTime()

                if IsValid(pnl.Entity) then
                    pnl.Entity:SetSkin(localSkin)
                    for g = 0, pnl.Entity:GetNumBodyGroups() - 1 do
                        pnl.Entity:SetBodygroup(g, pLocal:GetBodygroup(g))
                    end
                end

                AttachSlotHead(pnl, data)

                -- Ce OnRemove remplace celui de DModelPanel, qui retirait le corps (self.Entity) : il le fait donc
                -- lui-meme. Sans ca, chaque fermeture de la roue laissait ses 8 corps en memoire chez le joueur
                -- (12/12 : 341 corps au bout de 3 h 30 chez un joueur, soirs de plantages en serie).
                pnl.OnRemove = function(self)
                    if IsValid(self._head) then self._head:Remove() end
                    if IsValid(self.Entity) then self.Entity:Remove() end
                end

                pnl.PostDrawModel = function(self, ent)
                    local head = self._head
                    if not IsValid(head) then return end
                    if head.ARK_Flexes then
                        for fi = 0, head:GetFlexNum() - 1 do
                            local fname = head:GetFlexName(fi)
                            head:SetFlexWeight(fi, head.ARK_Flexes[fname] or 0)
                        end
                    end
                    head:DrawModel()
                    if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end
                end

                pnl:SetCamPos(Vector(50, 50, 50))
                pnl:SetLookAt(Vector(0, 0, 50))

                pnl.LayoutEntity = function(self, ent)
                    ent:SetPos(Vector(0, 0, 0))
                    ent:SetAngles(Angle(0, 45, 0))

                    if self._seqIdx and self._seqIdx >= 0 then
                        local dur = ent:SequenceDuration(self._seqIdx)
                        if dur and dur > 0 then
                            local elapsed = CurTime() - (self._animStart or CurTime())
                            ent:SetCycle((elapsed / dur) % 1)
                        end
                    end
                end

                wheelState.slotPanels[i] = pnl
            end

            local rad  = math.rad((360 / NUM_SLOTS) * (i - 1)) + math.rad((360 / NUM_SLOTS) * 0.5)
            local sx   = cx + math.cos(rad) * radius
            local sy   = cy + math.sin(rad) * radius
            -- Centre + taille de base mémorisés pour le zoom au survol (panel.Think).
            pnl._cx, pnl._cy = sx, sy
            pnl._baseW, pnl._baseH = pW, pH
            pnl._hoverScale = pnl._hoverScale or 1
            pnl:SetPos(math.floor(sx - pW * 0.5), math.floor(sy - pH * 0.5))
            pnl:SetVisible(true)

            if pnl._currentAnim ~= seqName and IsValid(pnl.Entity) then
                local seqIdx = pnl.Entity:LookupSequence(seqName)
                if seqIdx and seqIdx >= 0 then
                    pnl.Entity:ResetSequence(seqIdx)
                    pnl.Entity:SetCycle(0)
                    pnl.Entity:SetPlaybackRate(1)
                    pnl._currentAnim = seqName
                    pnl._seqIdx      = seqIdx
                    pnl._animStart   = CurTime()
                end
            end
        end
    end
end

ARK_EMOTE._UpdateWheelSlotModels = UpdateWheelSlotModels

function ARK_EMOTE:OpenMenu()
    if IsValid(self.WheelPanel) then
        self:CloseMenu()
        return
    end

    if ARK_MENU and ARK_MENU.IsAnyOpen and ARK_MENU:IsAnyOpen() then return end

    EnsureMaterials()
    EnsurePreviewModel()

    self.MenuOpen = true
    surface.PlaySound("ark_ui/ark_nature/ark_intro.wav")

    local scrW, scrH = ScrW(), ScrH()
    local sc = scrH / 1080
    local baseCx, baseCy = scrW * 0.5, scrH * 0.5
    -- Centre VIVANT : glisse vers la gauche quand le picker de slot est ouvert
    -- (roue à gauche, choix d'animation à droite), recentré sinon.
    local cx, cy = baseCx, baseCy

    local wheelSize = math.floor(scrH * 0.55)
    local outerR    = wheelSize * 0.5
    local innerR    = outerR * 0.35

    local panel = vgui.Create("DPanel")
    panel:SetSize(scrW, scrH)
    panel:SetPos(0, 0)
    panel:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(panel, function(p) p:Remove() end)
    end
    panel:SetKeyboardInputEnabled(true)
    panel:SetMouseInputEnabled(true)
    self.WheelPanel = panel

    local openProgress = 0
    local hoveredSlot  = 0
    local prevHovered  = 0
    local hintAlpha    = {}
    for i = 1, NUM_SLOTS do hintAlpha[i] = 0 end

    -- On tient compte du WHEEL_RATIO (l'image de la roue est agrandie) pour
    -- que les modèles soient centrés dans leur secteur et non collés au centre.
    local labelRadius = (innerR + (outerR - innerR) * 0.55) * WHEEL_RATIO
    wheelState = {
        panel        = panel,
        hoveredSlot  = 0,
        cx           = cx,
        cy           = cy,
        previewRadius= labelRadius,
        previewW     = math.floor(scrH * 0.11),
        previewH     = math.floor(scrH * 0.18),
        slotPanels   = {},
    }

    UpdateWheelSlotModels()

    -- STYLES (cl_styles_menu.lua) : la page des animations de base (posture, marche, course...), sous la roue
    if ARK_STYLES and ARK_STYLES.Page and ARK_UI and ARK_UI.Button then
        local bStyles = ARK_UI.Button(panel, "STYLES", { w = 220, h = 44, onClick = function()
            self:CloseMenu()
            ARK_STYLES.Page.Ouvrir()
        end })
        -- Plus de bouton DUO a part (Slayn, 10/12) : les duos se choisissent dans « Choisir une animation », categorie
        -- Duo, se mettent dans un slot et se lancent de la roue ; le reglage « refuser les demandes » y est aussi.
        local bDuo
        bStyles.Think = function(s)
            local w, y = s:GetWide(), math.floor(cy + outerR * WHEEL_RATIO + 16 * sc)
            local libre = not ARK_EMOTE.PickerOpen
            s:SetPos(math.floor(cx - (bDuo and w + 6 * sc or w * 0.5)), y)
            -- transparent et non invisible : le Think d'un panneau invisible ne tourne plus, il ne reviendrait pas
            s:SetAlpha(libre and 255 or 0)
            s:SetMouseInputEnabled(libre)
            if IsValid(bDuo) then
                bDuo:SetPos(math.floor(cx + 6 * sc), y)
                bDuo:SetAlpha(libre and 255 or 0)
                bDuo:SetMouseInputEnabled(libre)
            end
        end
    end

    panel.Think = function(s)
        openProgress = Lerp(FrameTime() * 8, openProgress, 1)

        -- Glissement du centre : à gauche quand le picker est ouvert.
        local targetCx = ARK_EMOTE.PickerOpen and (scrW * 0.26) or baseCx
        cx = Lerp(FrameTime() * 9, cx, targetCx)
        cy = baseCy
        wheelState.cx, wheelState.cy = cx, cy

        local mx, my = gui.MousePos()
        local dx, dy = mx - cx, my - cy
        local dist = math.sqrt(dx * dx + dy * dy)

        local newHover = 0
        if dist > innerR and dist < outerR then

            local rad = math.atan2(cy - my, cx - mx) + math.pi
            newHover = math.floor(rad / (2 * math.pi / NUM_SLOTS)) + 1
            if newHover < 1 then newHover = 1 end
            if newHover > NUM_SLOTS then newHover = NUM_SLOTS end
        end
        hoveredSlot = newHover
        wheelState.hoveredSlot = newHover

        if hoveredSlot ~= prevHovered and hoveredSlot > 0 then
            surface.PlaySound("ark_sound/ark_hover.wav")
        end
        prevHovered = hoveredSlot

        for i = 1, NUM_SLOTS do
            local target = (i == hoveredSlot) and 1 or 0
            hintAlpha[i] = Lerp(FrameTime() * 12, hintAlpha[i], target)
        end

        -- Position (suit le centre vivant) + zoom léger du model survolé.
        if wheelState and wheelState.slotPanels then
            local radius = wheelState.previewRadius
            for i = 1, NUM_SLOTS do
                local sp = wheelState.slotPanels[i]
                if IsValid(sp) and sp._baseW then
                    local rad = math.rad((360 / NUM_SLOTS) * (i - 1)) + math.rad((360 / NUM_SLOTS) * 0.5)
                    local sx = cx + math.cos(rad) * radius
                    local sy = cy + math.sin(rad) * radius
                    local tgt = (i == hoveredSlot) and 1.18 or 1.0
                    sp._hoverScale = Lerp(FrameTime() * 12, sp._hoverScale or 1, tgt)
                    local w = sp._baseW * sp._hoverScale
                    local h = sp._baseH * sp._hoverScale
                    sp:SetSize(math.floor(w), math.floor(h))
                    sp:SetPos(math.floor(sx - w * 0.5), math.floor(sy - h * 0.5))
                end
            end
        end

        if hoveredSlot > 0 and not ARK_EMOTE.PickerOpen then
            local emote = ARK_EMOTE:GetSlotEmote(hoveredSlot)
            if emote then
                EnsurePreviewModel()
                local animName = emote.loop or emote.start or emote.anim
                if animName then SetPreviewAnimation(animName) end
            end
        end
    end

    panel.Paint = function(s, w, h)
        local p = openProgress
        if p < 0.01 then return end

        surface.SetDrawColor(0, 0, 0, 140 * p)
        surface.DrawRect(0, 0, w, h)

        EnsureMaterials()

        if MAT_WHEEL_BASE and not MAT_WHEEL_BASE:IsError() then
            local sz = wheelSize * p * WHEEL_RATIO
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(MAT_WHEEL_BASE)
            surface.DrawTexturedRectRotated(cx, cy, sz, sz, 0)
        else

            for i = 1, NUM_SLOTS do
                local sa = (360 / NUM_SLOTS) * (i - 1)
                local ea = (360 / NUM_SLOTS) * i
                local col = (i % 2 == 0) and Color(25, 30, 38, 220) or Color(32, 38, 48, 220)
                DrawSectorPoly(cx, cy, sa, ea, outerR * p, col)
            end

            for a = 0, 359 do
                local x1 = cx + math.cos(math.rad(a)) * outerR * p
                local y1 = cy + math.sin(math.rad(a)) * outerR * p
                local x2 = cx + math.cos(math.rad(a + 1)) * outerR * p
                local y2 = cy + math.sin(math.rad(a + 1)) * outerR * p
                surface.SetDrawColor(80, 90, 110, 200)
                surface.DrawLine(x1, y1, x2, y2)
            end

            for i = 1, NUM_SLOTS do
                local a = math.rad((360 / NUM_SLOTS) * (i - 1))
                surface.SetDrawColor(60, 70, 85, 180)
                surface.DrawLine(cx, cy, cx + math.cos(a) * outerR * p, cy + math.sin(a) * outerR * p)
            end
        end

        local hovEmote = hoveredSlot > 0 and ARK_EMOTE:GetSlotEmote(hoveredSlot) or nil
        if hovEmote then
            local pageStr = " (" .. ARK_EMOTE.CurrentPage .. "/" .. NUM_PAGES .. ")"
            draw.SimpleText(hovEmote.name .. pageStr, "ArkWheel_Title",
                cx, cy - outerR * WHEEL_RATIO * p - math.floor(40 * sc),
                Color(255, 255, 255, 240 * p), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        for i = 1, NUM_SLOTS do
            local emote = ARK_EMOTE:GetSlotEmote(i)
            if not emote then
                local rad = math.rad((360 / NUM_SLOTS) * (i - 1)) + math.rad((360 / NUM_SLOTS) * 0.5)
                local lx = cx + math.cos(rad) * labelRadius * p
                local ly = cy + math.sin(rad) * labelRadius * p
                draw.SimpleTextOutlined("Vide", "ArkWheel_Slot", lx, ly,
                    Color(150, 150, 150, 180 * p),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, math.floor(2 * sc),
                    Color(0, 0, 0, 200 * p))
            end
        end
    end

    panel.OnMouseWheeled = function(s, delta)
        if ARK_EMOTE.PickerOpen then return end
        if delta > 0 then
            self:SwitchPage(1)
        else
            self:SwitchPage(-1)
        end
        UpdateWheelSlotModels()
    end

    panel.OnMousePressed = function(s, code)
        -- Picker ouvert : cliquer un slot recible le picker sur ce slot,
        -- cliquer au centre/vide ferme le picker (pas de lecture d'emote).
        if ARK_EMOTE.PickerOpen then
            if hoveredSlot > 0 then
                self:OpenSlotContextMenu(hoveredSlot)
            elseif IsValid(ARK_EMOTE.SlotPicker) then
                if ARK_EMOTE.SlotPicker.DoCloseSmooth then
                    ARK_EMOTE.SlotPicker.DoCloseSmooth()
                else
                    ARK_EMOTE.SlotPicker:Remove()
                end
            end
            return
        end

        if code == MOUSE_LEFT then

            if hoveredSlot > 0 then
                local emote, catIdx, emoteIdx = self:GetSlotEmote(hoveredSlot)
                if emote and catIdx and emoteIdx then
                    -- Emote VIP verrouillee : refus (le serveur rejette aussi).
                    if ARK_EMOTE.CanUseEmote and not ARK_EMOTE:CanUseEmote(LocalPlayer(), emote) then
                        surface.PlaySound("buttons/button10.wav")
                        return
                    end
                    -- Duo : on ne le joue pas, on le propose a la personne devant soi (cl_duo.lua).
                    if emote.duo then
                        self:CloseMenu()
                        if ARK_DUO and ARK_DUO.Demander then ARK_DUO.Demander(emote.duo) end
                        return
                    end
                    surface.PlaySound("ark_sound/ark_click.wav")
                    net.Start("ARK_Emote_Play")
                        net.WriteUInt(catIdx, 8)
                        net.WriteUInt(emoteIdx, 8)
                    net.SendToServer()
                    self:CloseMenu()
                end
            else

                local hov = vgui.GetHoveredPanel()
                if hov == panel then
                    self:CloseMenu()
                end
            end
        elseif code == MOUSE_RIGHT then
            if hoveredSlot > 0 then
                self:OpenSlotContextMenu(hoveredSlot)
            end
        end
    end

    panel.OnKeyCodePressed = function(s, key)
        if key == KEY_ESCAPE then
            self:CloseMenu()
            return true
        end
    end

    panel.OnRemove = function()
        if IsValid(ARK_EMOTE.SlotPicker) then ARK_EMOTE.SlotPicker:Remove() end
        CleanupSlotPreviews()
        CleanupPreview()
        ARK_EMOTE.MenuOpen = false
        ARK_EMOTE.WheelPanel = nil
        wheelState = nil
    end
end

function ARK_EMOTE:CloseMenu()
    if IsValid(self.SlotPicker) then
        self.SlotPicker:Remove()
    end
    if IsValid(self.WheelPanel) then
        self.WheelPanel:Remove()
    end
    if IsValid(self.EditMenu) then
        self.EditMenu:Remove()
    end
    self.MenuOpen = false
end

function ARK_EMOTE:OpenSlotContextMenu(slotIndex)
    if not self.Categories then return end
    if IsValid(self.SlotPicker) then self.SlotPicker:Remove() end

    EnsurePreviewModel()
    self.PickerOpen = true

    local scrW, scrH = ScrW(), ScrH()
    local sc   = scrH / 1080
    local pad  = math.floor(14 * sc)
    local topY = math.floor(56 * sc)

    -- Panneau ancré à DROITE (la roue glisse à gauche, cf. OpenMenu).
    local fW = math.floor(scrW * 0.46)
    local fH = math.floor(scrH * 0.64)
    local fX = scrW - fW - math.floor(28 * sc)
    local fY = math.floor((scrH - fH) * 0.5)

    local catW  = math.floor(fW * 0.22)
    local prevW = math.floor(fW * 0.33)
    local colH  = fH - topY - pad
    local listW = fW - catW - prevW - pad * 4

    local slideOff = math.floor(60 * sc)

    local frame = vgui.Create("DFrame")
    frame:SetSize(fW, fH)
    frame:SetPos(fX + slideOff, fY)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()
    frame:SetAlpha(0)
    -- Intro : glisse depuis la droite + fade (ease).
    frame:MoveTo(fX, fY, 0.22, 0, 0.35)
    frame:AlphaTo(255, 0.18, 0)
    self.SlotPicker = frame

    local function CloseSmooth()
        if frame._closing then return end
        frame._closing = true
        frame:MoveTo(fX + slideOff, fY, 0.14, 0, 0.25)
        frame:AlphaTo(0, 0.14, 0, function() if IsValid(frame) then frame:Remove() end end)
    end
    frame.DoCloseSmooth = CloseSmooth

    frame.OnRemove = function()
        ARK_EMOTE.PickerOpen = false
        ARK_EMOTE.SlotPicker = nil
    end
    frame.OnKeyCodePressed = function(_, key)
        if key == KEY_ESCAPE then CloseSmooth() return true end
    end

    frame.Paint = function(_, w, h)
        draw.RoundedBox(12, 0, 0, w, h, _CP[9])
        surface.SetDrawColor(55, 65, 80, 255)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        draw.RoundedBoxEx(12, 0, 0, w, math.floor(46 * sc), _CP[10], true, true, false, false)
        draw.SimpleText("Slot " .. slotIndex .. " — Choisir une animation", "ArkWheel_Title",
            w * 0.5, math.floor(18 * sc), _CP[11], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetSize(math.floor(28 * sc), math.floor(28 * sc))
    closeBtn:SetPos(fW - math.floor(40 * sc), math.floor(14 * sc))
    closeBtn:SetText("")
    closeBtn.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, SmoothHoverBG(s, Color(60, 30, 30, 150), Color(120, 45, 45, 235)))
        draw.SimpleText("X", "ArkWheel_Slot", w * 0.5, h * 0.5, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = CloseSmooth

    local curSlot = self.WheelSlots and self.WheelSlots[slotIndex]
    local selectedCat = (curSlot and curSlot.cat) or 1
    local currentQuery = ""
    local previewEmoteName = nil

    -- Preview 3D (un seul clientside model reutilise = optimise).
    local previewPanel = vgui.Create("DPanel", frame)
    previewPanel:SetPos(fW - prevW - pad, topY)
    previewPanel:SetSize(prevW, colH)
    previewPanel.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, _CP[12])
        surface.SetDrawColor(55, 65, 80, 220)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        if IsValid(previewBody) then
            local px, py = s:LocalToScreen(0, 0)
            DrawPreview3D(px, py, w, h)
        end
        if previewEmoteName then
            draw.SimpleText(previewEmoteName, "ArkWheel_Big", w * 0.5, h - math.floor(22 * sc),
                _CP[7], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Survolez une animation", "ArkWheel_Hint", w * 0.5, h * 0.5,
                _CP[8], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Recherche + liste (milieu).
    local listX   = catW + pad * 2
    local searchH = math.floor(30 * sc)

    local searchEntry = vgui.Create("DTextEntry", frame)
    searchEntry:SetPos(listX, topY)
    searchEntry:SetSize(listW, searchH)
    searchEntry:SetFont("ArkWheel_Slot")
    searchEntry:SetUpdateOnType(true)
    searchEntry:SetDrawBorder(false)
    searchEntry:SetPaintBackground(false)
    searchEntry.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, _CP[13])
        surface.SetDrawColor(60, 70, 85, 200)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        s:DrawTextEntryText(Color(235, 235, 235), Color(90, 140, 200), Color(235, 235, 235))
        if s:GetText() == "" then
            draw.SimpleText("Rechercher...", "ArkWheel_Slot",
                math.floor(8 * sc), h * 0.5, _CP[14], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local listScroll = vgui.Create("DScrollPanel", frame)
    listScroll:SetPos(listX, topY + searchH + math.floor(8 * sc))
    listScroll:SetSize(listW, colH - searchH - math.floor(8 * sc))

    local RefreshList

    local function AddEmoteButton(catIdx, emoteIdx, emote, showCat)
        if DuoAbsent(emote) then return end
        local btn = listScroll:Add("DButton")
        btn:Dock(TOP)
        btn:DockMargin(0, 0, math.floor(4 * sc), math.floor(6 * sc))
        btn:SetTall(math.floor(34 * sc))
        btn:SetText("")
        local animName = emote.loop or emote.start or emote.anim
        local label = showCat and ("[" .. self.Categories[catIdx].name .. "] " .. emote.name) or emote.name
        local starW = math.floor(28 * sc)
        local locked = ARK_EMOTE.IsVIPEmote and ARK_EMOTE:IsVIPEmote(emote)
            and not (ARK_EMOTE.CanUseEmote and ARK_EMOTE:CanUseEmote(LocalPlayer(), emote))
        btn.Paint = function(s, w, h)
            local cur = self.WheelSlots[slotIndex]
            local sel = cur and cur.cat == catIdx and cur.emote == emoteIdx
            local bg = sel and Color(45, 90, 130, 235)
                or SmoothHoverBG(s, Color(34, 40, 49, 220), Color(52, 62, 76, 235))
            draw.RoundedBox(6, 0, 0, w, h, bg)
            draw.SimpleText(label, "ArkWheel_Slot", math.floor(12 * sc), h * 0.5,
                locked and Color(135, 135, 145) or Color(225, 225, 225), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if locked then
                local tag = (ARK_EMOTE.IsSuperAdminEmote and ARK_EMOTE:IsSuperAdminEmote(emote)) and "ADMIN" or "VIP"
                draw.SimpleText(tag, "ArkWheel_Slot", w - starW - math.floor(16 * sc), h * 0.5,
                    _CP[15], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif sel then
                draw.SimpleText("✓", "ArkWheel_Slot", w - starW - math.floor(16 * sc), h * 0.5,
                    _CP[16], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        btn.OnCursorEntered = function()
            EnsurePreviewModel()
            previewEmoteName = emote.name
            if animName then SetPreviewAnimation(animName) end
        end
        btn.DoClick = function()
            if locked then
                surface.PlaySound("buttons/button10.wav")
                return
            end
            self.WheelSlots[slotIndex] = { cat = catIdx, emote = emoteIdx }
            self:SaveWheel()
            surface.PlaySound("ark_ui/ark_inventaire/ark_equip_item.wav")
            if self._UpdateWheelSlotModels then self._UpdateWheelSlotModels() end
        end

        -- Étoile favori (clic = toggle ; le clic ne tombe pas sur l'assignation).
        local star = vgui.Create("DButton", btn)
        star:SetText("")
        star:SetSize(starW, math.floor(28 * sc))
        btn.PerformLayout = function(s, w, h)
            star:SetPos(w - starW - math.floor(6 * sc), math.floor((h - 28 * sc) * 0.5))
        end
        star.Paint = function(s, w, h)
            local fav = ARK_EMOTE:IsFavorite(catIdx, emoteIdx)
            draw.SimpleText(fav and "★" or "☆", "ArkWheel_Big", w * 0.5, h * 0.5,
                fav and Color(255, 205, 80) or Color(120, 125, 135), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        star.DoClick = function()
            ARK_EMOTE:ToggleFavorite(catIdx, emoteIdx)
            surface.PlaySound("ark_sound/ark_click.wav")
            if selectedCat == "fav" then RefreshList() end
        end
    end

    RefreshList = function()
        listScroll:Clear()
        local q = string.lower(string.Trim(currentQuery or ""))
        if q ~= "" then
            for catIdx, cat in ipairs(self.Categories) do
                for emoteIdx, emote in ipairs(cat.emotes) do
                    if string.find(string.lower(emote.name), q, 1, true) then
                        AddEmoteButton(catIdx, emoteIdx, emote, true)
                    end
                end
            end
        elseif selectedCat == "fav" then
            for catIdx, cat in ipairs(self.Categories) do
                for emoteIdx, emote in ipairs(cat.emotes) do
                    if ARK_EMOTE:IsFavorite(catIdx, emoteIdx) then
                        AddEmoteButton(catIdx, emoteIdx, emote, true)
                    end
                end
            end
        else
            local cat = self.Categories[selectedCat]
            if cat and cat.duo and ARK_DUO and ARK_DUO.Refuse and ARK_DUO.RefuserTout then
                -- le reglage des duos (avant sur la page DUO a part) : refuser toutes les demandes
                local t = listScroll:Add("DButton")
                t:Dock(TOP)
                t:DockMargin(0, 0, math.floor(4 * sc), math.floor(10 * sc))
                t:SetTall(math.floor(34 * sc))
                t:SetText("")
                t.Paint = function(s, w, h)
                    local non = ARK_DUO.Refuse()
                    draw.RoundedBox(6, 0, 0, w, h, SmoothHoverBG(s, Color(26, 31, 38, 220), Color(44, 52, 64, 235)))
                    draw.SimpleText("Refuser toutes les demandes de duo", "ArkWheel_Slot", math.floor(12 * sc), h * 0.5,
                        _CP[8], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(non and "OUI" or "NON", "ArkWheel_Slot", w - math.floor(16 * sc), h * 0.5,
                        non and _CP[15] or _CP[16], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                t.DoClick = function()
                    ARK_DUO.RefuserTout(not ARK_DUO.Refuse())
                    surface.PlaySound("ark_sound/ark_click.wav")
                end
            end
            if cat then
                for emoteIdx, emote in ipairs(cat.emotes) do
                    AddEmoteButton(selectedCat, emoteIdx, emote, false)
                end
            end
        end
    end

    searchEntry.OnValueChange = function(_, val)
        currentQuery = val or ""
        RefreshList()
    end

    -- Colonne categories (gauche) : Favoris en tete, puis les categories.
    local catScroll = vgui.Create("DScrollPanel", frame)
    catScroll:SetPos(pad, topY)
    catScroll:SetSize(catW, colH - math.floor(38 * sc))

    local function MakeCatButton(label, key, isFav)
        local cb = catScroll:Add("DButton")
        cb:Dock(TOP)
        cb:DockMargin(0, 0, math.floor(4 * sc), math.floor(6 * sc))
        cb:SetTall(math.floor(34 * sc))
        cb:SetText("")
        cb.Paint = function(s, w, h)
            local active = (selectedCat == key) and currentQuery == ""
            local bg = active and Color(45, 90, 130, 235)
                or SmoothHoverBG(s, Color(30, 36, 44, 220), Color(48, 56, 68, 235))
            draw.RoundedBox(6, 0, 0, w, h, bg)
            draw.SimpleText(label, "ArkWheel_Slot", math.floor(10 * sc), h * 0.5,
                isFav and Color(255, 205, 80) or Color(225, 225, 225), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        cb.DoClick = function()
            selectedCat = key
            currentQuery = ""
            if IsValid(searchEntry) then searchEntry:SetText("") end
            RefreshList()
        end
    end

    MakeCatButton("★ Favoris", "fav", true)
    for catIdx, cat in ipairs(self.Categories) do
        local vide = cat.duo
        if vide then
            for _, emote in ipairs(cat.emotes) do
                if not DuoAbsent(emote) then vide = false break end
            end
        end
        if not vide then MakeCatButton(cat.name, catIdx, false) end
    end

    -- "Vider le slot" sous la colonne categories.
    local clearBtn = vgui.Create("DButton", frame)
    clearBtn:SetSize(catW, math.floor(30 * sc))
    clearBtn:SetPos(pad, topY + colH - math.floor(30 * sc))
    clearBtn:SetText("")
    clearBtn.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, SmoothHoverBG(s, Color(60, 32, 32, 200), Color(95, 45, 45, 240)))
        draw.SimpleText("Vider le slot", "ArkWheel_Slot", w * 0.5, h * 0.5,
            _CP[17], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    clearBtn.DoClick = function()
        self.WheelSlots[slotIndex] = nil
        self:SaveWheel()
        surface.PlaySound("ark_sound/ark_click.wav")
        if self._UpdateWheelSlotModels then self._UpdateWheelSlotModels() end
    end

    RefreshList()
end

function ARK_EMOTE:StopCurrentEmote()
    net.Start("ARK_Emote_Stop")
    net.SendToServer()
end

concommand.Add("ark_emote_menu_open", function()
    if ARK_EMOTE.OpenMenu then
        ARK_EMOTE:OpenMenu()
    end
end)

concommand.Add("ark_emote_stop", function()
    if ARK_EMOTE.StopCurrentEmote then
        ARK_EMOTE:StopCurrentEmote()
    end
end)

