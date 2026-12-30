-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_katana_staff_editor.lua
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

local StaffKatanaEditing = nil
local StaffKatanaEditorFrame = nil
local StaffKatanaPreviewCSM = nil

local camYaw = 180
local camPitch = 15
local camDist = 150
local orbiting = false
local lastMX, lastMY = 0, 0

local COL_BG       = Color(22, 22, 30)
local COL_HEADER   = Color(30, 30, 42)
local COL_ACCENT   = Color(230, 126, 34)
local COL_ACCENT_H = Color(255, 152, 56)
local COL_TEXT     = Color(220, 220, 230)
local COL_TEXT_DIM = Color(140, 140, 160)
local COL_INPUT    = Color(35, 35, 48)
local COL_BORDER   = Color(50, 50, 65)
local COL_GREEN    = Color(46, 204, 113)
local COL_RED      = Color(231, 76, 60)

ARK_BIGNET.Receive("ARK_KatanaGlobal_Sync", function(tbl)
    if not istable(tbl) or not ArkKatanaSkins then return end
    -- Anti-clobber : une snapshot vide ne remplace pas un etat peuple (cf sword).
    if next(tbl) == nil and ArkKatanaSkins.GlobalOffsets and next(ArkKatanaSkins.GlobalOffsets) ~= nil then
        return
    end
    ArkKatanaSkins.GlobalOffsets = tbl
end)

net.Receive("ARK_KatanaGlobal_Update", function()
    local boutiqueId = net.ReadString()
    local len = net.ReadUInt(17)
    local raw = net.ReadData(len)
    local data = util.JSONToTable(raw)
    if boutiqueId and data and ArkKatanaSkins then
        ArkKatanaSkins.GlobalOffsets[boutiqueId] = data
    end
end)

local function CleanupPreview()
    if IsValid(StaffKatanaPreviewCSM) then
        StaffKatanaPreviewCSM:Remove()
    end
    StaffKatanaPreviewCSM = nil
end

local function EnsurePreviewModel(modelPath)
    if IsValid(StaffKatanaPreviewCSM) and StaffKatanaPreviewCSM._path == modelPath then
        return
    end
    CleanupPreview()
    StaffKatanaPreviewCSM = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
    if IsValid(StaffKatanaPreviewCSM) then
        StaffKatanaPreviewCSM:SetNoDraw(true)
        StaffKatanaPreviewCSM._path = modelPath
    end
end

hook.Add("PostPlayerDraw", "ARK_KatanaStaffEditor_Preview", function(ply)
    if not StaffKatanaEditing then return end
    if ply ~= LocalPlayer() then return end
    if not IsValid(StaffKatanaPreviewCSM) then return end

    local mode = StaffKatanaEditing.previewMode or "back"
    local data = StaffKatanaEditing[mode]
    if not data then return end

    local boneName, fallbackBone
    if mode == "hand" then
        boneName = "ValveBiped.Bip01_R_Hand"
    else
        boneName = "ValveBiped.Bip01_Spine2"
        fallbackBone = "ValveBiped.Bip01_Spine"
    end

    local bone = ply:LookupBone(boneName)
    if not bone and fallbackBone then
        bone = ply:LookupBone(fallbackBone)
    end
    if not bone then return end

    local bonePos, boneAng
    if mode == "hand" then
        local matrix = ply:GetBoneMatrix(bone)
        if not matrix then return end
        bonePos = matrix:GetTranslation()
        boneAng = matrix:GetAngles()
    else
        bonePos, boneAng = ply:GetBonePosition(bone)
    end
    if not bonePos or not boneAng then return end

    local mdlPos = Vector(data.x or 0, data.y or 0, data.z or 0)
    local mdlAng = Angle(data.p or 0, data.w or 0, data.r or 0)

    if mode == "hand" then
        local finalPos, finalAng = LocalToWorld(mdlPos, mdlAng, bonePos, boneAng)
        StaffKatanaPreviewCSM:SetPos(finalPos)
        StaffKatanaPreviewCSM:SetAngles(finalAng)
    else
        local drawAng = Angle(boneAng.p, boneAng.y, boneAng.r)
        local offsetPos = bonePos
            + drawAng:Forward() * mdlPos.x
            + drawAng:Right()   * mdlPos.y
            + drawAng:Up()      * mdlPos.z

        drawAng:RotateAroundAxis(drawAng:Up(),      mdlAng.y)
        drawAng:RotateAroundAxis(drawAng:Right(),    mdlAng.p)
        drawAng:RotateAroundAxis(drawAng:Forward(),  mdlAng.r)

        StaffKatanaPreviewCSM:SetPos(offsetPos)
        StaffKatanaPreviewCSM:SetAngles(drawAng)
    end

    local taille = tonumber(data.s) or 1
    if StaffKatanaPreviewCSM._taille ~= taille then
        StaffKatanaPreviewCSM:SetModelScale(taille, 0)
        StaffKatanaPreviewCSM._taille = taille
    end
    StaffKatanaPreviewCSM:SetupBones()
    ArkKatanaSkins:DessinerPlace(StaffKatanaPreviewCSM, StaffKatanaEditing.skinData, mode, nil, data)
end)

local function OpenStaffKatanaEditor()
    if IsValid(StaffKatanaEditorFrame) then StaffKatanaEditorFrame:Remove() end
    StaffKatanaEditing = nil
    CleanupPreview()

    if not ArkKatanaSkins or not ArkKatanaSkins.List then
        chat.AddText(Color(255, 80, 80), "[Katana] Systeme de skins non charge.")
        return
    end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local eyeAng = ply:EyeAngles()
    camYaw = eyeAng.y + 180
    camPitch = 15
    camDist = 150

    local W, H = 420, 640
    local frame = vgui.Create("DFrame")
    frame:SetSize(W, H)
    frame:SetPos(ScrW() - W - 20, ScrH() / 2 - H / 2)
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:SetKeyboardInputEnabled(false)
    frame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, COL_BG)
        draw.RoundedBoxEx(8, 0, 0, w, 36, COL_HEADER, true, true, false, false)
        draw.SimpleText("Editeur Global Katana Skins", "DermaDefaultBold", 12, 18, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("STAFF", "DermaDefaultBold", w - 12, 18, COL_ACCENT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawLine(0, 36, w, 36)
    end
    StaffKatanaEditorFrame = frame

    frame.btnClose:SetText("")
    frame.btnClose.Paint = function(self, w, h)
        local col = self:IsHovered() and COL_RED or COL_TEXT_DIM
        draw.SimpleText("X", "DermaDefaultBold", w / 2, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    frame.btnMaxim:SetVisible(false)
    frame.btnMinim:SetVisible(false)

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:Dock(FILL)
    scroll:DockMargin(8, 42, 8, 8)
    local sb = scroll:GetVBar()
    sb:SetWide(4)
    sb.Paint = function() end
    sb.btnUp:SetTall(0)
    sb.btnDown:SetTall(0)
    sb.btnGrip.Paint = function(_, w, h)
        draw.RoundedBox(2, 0, 0, w, h, COL_ACCENT)
    end

    local lblSkin = vgui.Create("DLabel", scroll)
    lblSkin:Dock(TOP)
    lblSkin:DockMargin(4, 4, 4, 2)
    lblSkin:SetTall(20)
    lblSkin:SetText("Selectionner un Skin :")
    lblSkin:SetTextColor(COL_TEXT)

    local combo = vgui.Create("DComboBox", scroll)
    combo:Dock(TOP)
    combo:DockMargin(4, 0, 4, 8)
    combo:SetTall(30)
    combo:SetValue("-- Choisir un skin --")
    combo:SetTextColor(COL_TEXT)
    combo.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, COL_INPUT)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    for i, skin in ipairs(ArkKatanaSkins.List) do
        if skin.boutique_id then
            combo:AddChoice(skin.name .. " (" .. skin.boutique_id .. ")", skin.boutique_id)
        end
    end

    local sliderContainer = vgui.Create("DPanel", scroll)
    sliderContainer:Dock(TOP)
    sliderContainer:DockMargin(0, 0, 0, 0)
    sliderContainer:SetTall(0)
    sliderContainer:SetVisible(false)
    sliderContainer.Paint = function() end

    local activeTab = "back"
    local tabBtns = {}
    local sliderPanels = {}
    local allControls = { hand = {}, back = {} }

    local tabRow = vgui.Create("DPanel", sliderContainer)
    tabRow:Dock(TOP)
    tabRow:DockMargin(4, 0, 4, 6)
    tabRow:SetTall(32)
    tabRow.Paint = function() end

    local function SetActiveTab(mode)
        activeTab = mode
        if StaffKatanaEditing then
            StaffKatanaEditing.previewMode = mode
        end
        for k, btn in pairs(tabBtns) do btn._active = (k == mode) end
        for k, pnl in pairs(sliderPanels) do pnl:SetVisible(k == mode) end
    end

    for _, info in ipairs({ { key = "back", label = "Dos" }, { key = "hand", label = "Main" } }) do
        local btn = vgui.Create("DButton", tabRow)
        btn:Dock(LEFT)
        btn:SetWide(80)
        btn:DockMargin(0, 2, 6, 2)
        btn:SetText(info.label)
        btn:SetTextColor(COL_TEXT)
        btn._active = (info.key == activeTab)
        btn.Paint = function(self, w, h)
            local col = self._active and COL_ACCENT or COL_INPUT
            if self:IsHovered() and not self._active then col = COL_BORDER end
            draw.RoundedBox(4, 0, 0, w, h, col)
        end
        btn.DoClick = function() SetActiveTab(info.key) end
        tabBtns[info.key] = btn
    end

    local STEP = 0.05
    local ABS_MAX = 500
    local SLIDER_HALF = 25

    local function CreateSliderRow(parent, label, dataKey, field, startVal)
        local row = vgui.Create("DPanel", parent)
        row:Dock(TOP)
        row:DockMargin(4, 3, 4, 0)
        row:SetTall(36)
        row.Paint = function() end

        local lbl = vgui.Create("DLabel", row)
        lbl:Dock(LEFT)
        lbl:SetWide(75)
        lbl:SetText(label)
        lbl:SetTextColor(COL_TEXT_DIM)
        lbl:SetFont("DermaDefault")
        lbl:SetContentAlignment(4)

        local entry = vgui.Create("DTextEntry", row)
        entry:Dock(RIGHT)
        entry:SetWide(62)
        entry:DockMargin(4, 2, 0, 2)
        entry:SetText(string.format("%.2f", startVal))
        entry:SetTextColor(COL_TEXT)
        entry:SetFont("DermaDefault")
        entry:SetNumeric(true)
        entry.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, self:HasFocus() and Color(45, 48, 62) or COL_INPUT)
            surface.SetDrawColor(self:HasFocus() and COL_ACCENT or COL_BORDER)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(COL_TEXT, COL_ACCENT, COL_TEXT)
        end

        local plusBtn = vgui.Create("DButton", row)
        plusBtn:Dock(RIGHT)
        plusBtn:SetWide(22)
        plusBtn:DockMargin(2, 2, 2, 2)
        plusBtn:SetText("+")
        plusBtn:SetTextColor(COL_TEXT)
        plusBtn:SetFont("DermaDefault")
        plusBtn.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, self:IsHovered() and COL_GREEN or COL_INPUT)
        end

        local minusBtn = vgui.Create("DButton", row)
        minusBtn:Dock(RIGHT)
        minusBtn:SetWide(22)
        minusBtn:DockMargin(2, 2, 0, 2)
        minusBtn:SetText("-")
        minusBtn:SetTextColor(COL_TEXT)
        minusBtn:SetFont("DermaDefault")
        minusBtn.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, self:IsHovered() and COL_RED or COL_INPUT)
        end

        local slider = vgui.Create("DNumSlider", row)
        slider:Dock(FILL)
        slider:DockMargin(4, 0, 4, 0)
        slider:SetText("")
        slider:SetDecimals(2)
        if IsValid(slider.TextArea) then
            slider.TextArea:SetVisible(false)
            slider.TextArea:SetMouseInputEnabled(false)
            slider.TextArea:SetKeyboardInputEnabled(false)
        end

        local function ApplyValue(val)
            val = math.Clamp(tonumber(val) or 0, -ABS_MAX, ABS_MAX)
            if StaffKatanaEditing and StaffKatanaEditing[dataKey] then
                StaffKatanaEditing[dataKey][field] = val
            end
            return val
        end

        local function SetSliderWindow(val)
            val = math.Clamp(tonumber(val) or 0, -ABS_MAX, ABS_MAX)
            local lo = math.max(-ABS_MAX, val - SLIDER_HALF)
            local hi = math.min(ABS_MAX, val + SLIDER_HALF)
            slider._windowLock = true
            slider:SetMin(lo)
            slider:SetMax(hi)
            slider:SetValue(val)
            timer.Simple(0, function()
                if IsValid(slider) then slider._windowLock = false end
            end)
        end

        local function SyncValue(val)
            val = math.Round(ApplyValue(val), 2)
            SetSliderWindow(val)
            if not entry:IsEditing() then
                entry:SetText(string.format("%.2f", val))
            end
        end

        SetSliderWindow(startVal)

        slider.OnValueChanged = function(_, val)
            if slider._windowLock then return end
            val = math.Round(val, 2)
            val = ApplyValue(val)
            if not entry:IsEditing() then
                entry:SetText(string.format("%.2f", val))
            end
            local span = slider:GetMax() - slider:GetMin()
            if span > 0 then
                local t = (val - slider:GetMin()) / span
                if t <= 0.08 or t >= 0.92 then
                    SetSliderWindow(val)
                end
            end
        end

        local function ApplyEntryText()
            local val = math.Round(tonumber(entry:GetText()) or 0, 2)
            SyncValue(val)
            entry:SetText(string.format("%.2f", val))
        end

        entry.OnEnter = function(self)
            self._fromEnter = true
            ApplyEntryText()
            self:KillFocus()
            self._fromEnter = false
        end

        entry.OnGetFocus = function()
            frame:SetKeyboardInputEnabled(true)
        end

        entry.OnLoseFocus = function(self)
            frame:SetKeyboardInputEnabled(false)
            if self._fromEnter then return end
            ApplyEntryText()
        end

        plusBtn.DoClick = function()
            local val = math.Round((tonumber(entry:GetText()) or 0) + STEP, 2)
            SyncValue(val)
            entry:SetText(string.format("%.2f", val))
        end

        minusBtn.DoClick = function()
            local val = math.Round((tonumber(entry:GetText()) or 0) - STEP, 2)
            SyncValue(val)
            entry:SetText(string.format("%.2f", val))
        end

        return { slider = slider, entry = entry, syncValue = SyncValue }
    end

    local fields = {
        { label = "Position X", key = "x" },
        { label = "Position Y", key = "y" },
        { label = "Position Z", key = "z" },
        { label = "Pitch",      key = "p" },
        { label = "Yaw",        key = "w" },
        { label = "Roll",       key = "r" },
    }

    for _, mode in ipairs({ "back", "hand" }) do
        local panel = vgui.Create("DPanel", sliderContainer)
        panel:Dock(TOP)
        panel:DockMargin(0, 0, 0, 0)
        panel.Paint = function() end
        sliderPanels[mode] = panel

        local hdr = vgui.Create("DLabel", panel)
        hdr:Dock(TOP)
        hdr:DockMargin(6, 4, 6, 2)
        hdr:SetTall(18)
        hdr:SetText(mode == "hand" and "POSITION EN MAIN" or "POSITION SUR LE DOS")
        hdr:SetTextColor(COL_ACCENT)
        hdr:SetFont("DermaDefaultBold")

        for _, f in ipairs(fields) do
            allControls[mode][f.key] = CreateSliderRow(panel, f.label, mode, f.key, 0)
        end

        panel:SetTall(18 + #fields * 39 + 8)
        if mode ~= activeTab then panel:SetVisible(false) end
    end

    local btnRow = vgui.Create("DPanel", sliderContainer)
    btnRow:Dock(TOP)
    btnRow:DockMargin(4, 8, 4, 4)
    btnRow:SetTall(36)
    btnRow.Paint = function() end

    local resetBtn = vgui.Create("DButton", btnRow)
    resetBtn:Dock(LEFT)
    resetBtn:SetWide(120)
    resetBtn:DockMargin(0, 0, 8, 0)
    resetBtn:SetText("Reinitialiser")
    resetBtn:SetTextColor(COL_TEXT)
    resetBtn.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and Color(180, 60, 50) or COL_RED)
    end
    resetBtn.DoClick = function()
        if not StaffKatanaEditing then return end

        local defHandPos = ArkKatanaSkins.DefaultHandPos
        local defHandAng = ArkKatanaSkins.DefaultHandAng
        local defBackPos = ArkKatanaSkins.DefaultBackPos
        local defBackAng = ArkKatanaSkins.DefaultBackAng

        StaffKatanaEditing.hand = {
            x = defHandPos.x, y = defHandPos.y, z = defHandPos.z,
            p = defHandAng.p, w = defHandAng.y, r = defHandAng.r
        }
        StaffKatanaEditing.back = {
            x = defBackPos.x, y = defBackPos.y, z = defBackPos.z,
            p = defBackAng.p, w = defBackAng.y, r = defBackAng.r
        }

        local skinData = StaffKatanaEditing.skinData
        for _, mode in ipairs({"hand", "back"}) do
            if skinData and ArkBladeUnitGeometry and ArkBladeUnitGeometry[skinData.model] then
                local ref = ArkKatanaSkins:Reference(skinData, mode)
                StaffKatanaEditing[mode].unitaire = ref and ref.unitaire or nil
                StaffKatanaEditing[mode].s = ArkKatanaSkins:GetReferenceScale(skinData, mode)
            end
        end
        for k, v in pairs(StaffKatanaEditing.hand) do
            if allControls.hand[k] then
                allControls.hand[k].syncValue(v)
                allControls.hand[k].entry:SetText(string.format("%.2f", v))
            end
        end
        for k, v in pairs(StaffKatanaEditing.back) do
            if allControls.back[k] then
                allControls.back[k].syncValue(v)
                allControls.back[k].entry:SetText(string.format("%.2f", v))
            end
        end
    end

    local saveBtn = vgui.Create("DButton", btnRow)
    saveBtn:Dock(FILL)
    saveBtn:SetText("Sauvegarder pour tous")
    saveBtn:SetTextColor(Color(255, 255, 255))
    saveBtn.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and COL_ACCENT_H or COL_ACCENT)
    end
    saveBtn.DoClick = function()
        if not StaffKatanaEditing or not StaffKatanaEditing.boutiqueId then return end

        local data = {
            hand = table.Copy(StaffKatanaEditing.hand),
            back = table.Copy(StaffKatanaEditing.back),
        }

        net.Start("ARK_KatanaGlobal_Save")
            net.WriteString(StaffKatanaEditing.boutiqueId)
            net.WriteString(util.TableToJSON(data))
        net.SendToServer()

        ArkKatanaSkins.GlobalOffsets[StaffKatanaEditing.boutiqueId] = data
    end

    local singlePanelH = 18 + #fields * 39 + 8
    sliderContainer:SetTall(32 + 6 + singlePanelH + 36 + 16)

    combo.OnSelect = function(_, _, _, boutiqueId)
        local skinData = ArkKatanaSkins:GetByBoutiqueId(boutiqueId)
        if not skinData then return end

        local existing = ArkKatanaSkins.GlobalOffsets[boutiqueId]
        local handPos, handAng = ArkKatanaSkins:GetHandOffsets(skinData)
        local backPos, backAng = ArkKatanaSkins:GetBackOffsets(skinData)

        StaffKatanaEditing = {
            boutiqueId = boutiqueId,
            skinData = skinData,
            previewMode = activeTab,
            hand = existing and existing.hand and table.Copy(existing.hand) or {
                x = handPos.x, y = handPos.y, z = handPos.z,
                p = handAng.p, w = handAng.y, r = handAng.r
            },
            back = existing and existing.back and table.Copy(existing.back) or {
                x = backPos.x, y = backPos.y, z = backPos.z,
                p = backAng.p, w = backAng.y, r = backAng.r
            },
        }

        for k, v in pairs(StaffKatanaEditing.hand) do
            if allControls.hand[k] then
                allControls.hand[k].syncValue(v)
                allControls.hand[k].entry:SetText(string.format("%.2f", v))
            end
        end
        for k, v in pairs(StaffKatanaEditing.back) do
            if allControls.back[k] then
                allControls.back[k].syncValue(v)
                allControls.back[k].entry:SetText(string.format("%.2f", v))
            end
        end

        EnsurePreviewModel(skinData.model)
        sliderContainer:SetVisible(true)
    end

    local hintLbl = vgui.Create("DLabel", scroll)
    hintLbl:Dock(TOP)
    hintLbl:DockMargin(4, 6, 4, 0)
    hintLbl:SetTall(16)
    hintLbl:SetText("Clic droit = orbite camera  |  Molette = zoom")
    hintLbl:SetTextColor(COL_TEXT_DIM)
    hintLbl:SetFont("DermaDefault")
    hintLbl:SetContentAlignment(5)

    frame.OnClose = function()
        StaffKatanaEditing = nil
        StaffKatanaEditorFrame = nil
        CleanupPreview()
    end
end

hook.Add("Think", "ARK_KatanaStaffEditor_Orbit", function()
    if not StaffKatanaEditing then
        orbiting = false
        return
    end

    if input.IsMouseDown(MOUSE_RIGHT) then
        local mx, my = gui.MousePos()
        if not orbiting then
            orbiting = true
            lastMX, lastMY = mx, my
        else
            local dx = mx - lastMX
            local dy = my - lastMY
            camYaw = camYaw - dx * 0.3
            camPitch = math.Clamp(camPitch + dy * 0.3, -60, 89)
            lastMX, lastMY = mx, my
        end
    else
        orbiting = false
    end
end)

hook.Add("PlayerBindPress", "ARK_KatanaStaffEditor_Zoom", function(ply, bind, pressed)
    if not StaffKatanaEditing then return end
    if string.find(bind, "invnext") then
        camDist = math.Clamp(camDist + 10, 30, 400)
        return true
    elseif string.find(bind, "invprev") then
        camDist = math.Clamp(camDist - 10, 30, 400)
        return true
    end
end)

hook.Add("CalcView", "ARK_KatanaStaffEditor_Camera", function(ply, pos, angles, fov)
    if not StaffKatanaEditing then return end
    if not IsValid(ply) then return end

    local targetPos = ply:GetPos() + Vector(0, 0, 50)
    local ang = Angle(camPitch, camYaw, 0)
    local camPos = targetPos - ang:Forward() * camDist

    return {
        origin = camPos,
        angles = (targetPos - camPos):Angle(),
        fov = fov,
        drawviewer = true
    }
end)

concommand.Add("ark_katana_staff_editor", function()
    OpenStaffKatanaEditor()
end)

