-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_sword_staff_editor.lua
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

local StaffSwordEditing = nil
local StaffSwordEditorFrame = nil
local StaffSwordPreviewCSM = nil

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

local SWORD_MODEL_OVERRIDES = {

}

local function GetSwordPreviewModel(swepClass)
    if not swepClass or swepClass == "" then return nil end
    local override = SWORD_MODEL_OVERRIDES[swepClass]
    if override then return override end

    for _, cfg in pairs(ArkItemConfig or {}) do
        if cfg.swordSWEP == swepClass then
            if cfg.backModel and cfg.backModel ~= "" then return cfg.backModel end
            if cfg.model and cfg.model ~= "" then return cfg.model end
            break
        end
    end

    local swep = weapons.Get(swepClass)
    if swep and swep.WorldModel and swep.WorldModel ~= "" then
        return swep.WorldModel
    end
    return nil
end

ARK_BIGNET.Receive("ARK_SwordGlobal_Sync", function(tbl)
    if not istable(tbl) or not ArkSwordOffsets then return end
    -- Anti-clobber : une snapshot VIDE ne doit jamais ecraser un etat deja peuple.
    -- Sous forte charge (war/respawns massifs) une sync vide/partielle desynchronisait
    -- TOUT le monde jusqu'au reboot (offsets perdus + modif impossible). On garde alors
    -- l'etat courant.
    if next(tbl) == nil and ArkSwordOffsets.GlobalOffsets and next(ArkSwordOffsets.GlobalOffsets) ~= nil then
        return
    end
    ArkSwordOffsets.GlobalOffsets = tbl
end)

net.Receive("ARK_SwordGlobal_Update", function()
    local swepClass = net.ReadString()
    local len = net.ReadUInt(17)
    local raw = net.ReadData(len)
    local tbl = util.JSONToTable(raw)
    if swepClass and tbl and ArkSwordOffsets then
        ArkSwordOffsets.GlobalOffsets = ArkSwordOffsets.GlobalOffsets or {}
        ArkSwordOffsets.GlobalOffsets[swepClass] = tbl
    end
end)

local function CleanupPreview()
    if IsValid(StaffSwordPreviewCSM) then
        StaffSwordPreviewCSM:Remove()
    end
    StaffSwordPreviewCSM = nil
end

local function EnsurePreviewModel(modelPath)
    if IsValid(StaffSwordPreviewCSM) and StaffSwordPreviewCSM._path == modelPath then
        return
    end
    CleanupPreview()
    StaffSwordPreviewCSM = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
    if IsValid(StaffSwordPreviewCSM) then
        StaffSwordPreviewCSM:SetNoDraw(true)
        StaffSwordPreviewCSM._path = modelPath
    end
end

hook.Add("PostPlayerDraw", "ARK_SwordStaffEditor_Preview", function(ply)
    if not StaffSwordEditing then return end
    if ply ~= LocalPlayer() then return end
    if not IsValid(StaffSwordPreviewCSM) then return end

    local mode = StaffSwordEditing.previewMode or "back"
    local data = StaffSwordEditing[mode]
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
        StaffSwordPreviewCSM:SetPos(finalPos)
        StaffSwordPreviewCSM:SetAngles(finalAng)
    else
        local drawAng = Angle(boneAng.p, boneAng.y, boneAng.r)
        local offsetPos = bonePos
            + drawAng:Forward() * mdlPos.x
            + drawAng:Right()   * mdlPos.y
            + drawAng:Up()      * mdlPos.z

        drawAng:RotateAroundAxis(drawAng:Up(),      mdlAng.y)
        drawAng:RotateAroundAxis(drawAng:Right(),    mdlAng.p)
        drawAng:RotateAroundAxis(drawAng:Forward(),  mdlAng.r)

        StaffSwordPreviewCSM:SetPos(offsetPos)
        StaffSwordPreviewCSM:SetAngles(drawAng)
    end

    StaffSwordPreviewCSM:SetupBones()
    StaffSwordPreviewCSM:DrawModel()
end)

local function OpenStaffSwordEditor()
    if IsValid(StaffSwordEditorFrame) then StaffSwordEditorFrame:Remove() end
    StaffSwordEditing = nil
    CleanupPreview()

    if not ARK_SWORD_CONFIG or not ARK_SWORD_CONFIG.Swords then
        chat.AddText(Color(255, 80, 80), "[Epee] Configuration des epees non chargee.")
        return
    end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local eyeAng = ply:EyeAngles()
    camYaw = eyeAng.y + 180
    camPitch = 15
    camDist = 150

    local defHandPos = ArkSwordOffsets and ArkSwordOffsets.DefaultHandPos or Vector(3, 1, 0)
    local defHandAng = ArkSwordOffsets and ArkSwordOffsets.DefaultHandAng or Angle(0, 0, 0)
    local defBackPos = Vector(-7, 38, -30)
    local defBackAng = Angle(20, 170, 20)

    local W, H = 420, 640
    local frame = vgui.Create("DFrame")
    frame:SetSize(W, H)
    frame:SetPos(ScrW() - W - 20, ScrH() / 2 - H / 2)
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:SetKeyboardInputEnabled(true)
    frame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, COL_BG)
        draw.RoundedBoxEx(8, 0, 0, w, 36, COL_HEADER, true, true, false, false)
        draw.SimpleText("Editeur Global Epees", "DermaDefaultBold", 12, 18, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("STAFF", "DermaDefaultBold", w - 12, 18, COL_ACCENT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawLine(0, 36, w, 36)
    end
    StaffSwordEditorFrame = frame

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

    local lblSword = vgui.Create("DLabel", scroll)
    lblSword:Dock(TOP)
    lblSword:DockMargin(4, 4, 4, 2)
    lblSword:SetTall(20)
    lblSword:SetText("Selectionner une Epee :")
    lblSword:SetTextColor(COL_TEXT)

    local combo = vgui.Create("DComboBox", scroll)
    combo:Dock(TOP)
    combo:DockMargin(4, 0, 4, 8)
    combo:SetTall(30)
    combo:SetValue("-- Choisir une epee --")
    combo:SetTextColor(COL_TEXT)
    combo.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, COL_INPUT)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    local sortedSwords = {}
    for swepClass, cfg in pairs(ARK_SWORD_CONFIG.Swords) do

        -- Un coup special seul (Perceuse) n'a pas de modele a placer.
        if swepClass ~= "ark_swep_katana" and not cfg.coupSpecialSeul then
            table.insert(sortedSwords, { class = swepClass, name = cfg.name or swepClass })
        end
    end
    table.sort(sortedSwords, function(a, b) return a.name < b.name end)

    for _, info in ipairs(sortedSwords) do
        combo:AddChoice(info.name, info.class)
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
        if StaffSwordEditing then
            StaffSwordEditing.previewMode = mode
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

    local STEP = 1
    local ABS_MAX = 500
    local SLIDER_HALF = 35

    local function FormatVal(v)
        return string.format("%.2f", v)
    end

    local function StrTrim(s)
        if not s then return "" end
        if string.Trim then return string.Trim(s) end
        return (s:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function ParseEntryText(txt)
        if not txt or txt == "" then return 0 end
        txt = StrTrim(string.gsub(txt, ",", "."))
        return tonumber(txt) or 0
    end

    local function CreateSliderRow(parent, label, dataKey, field, startVal)
        local row = vgui.Create("DPanel", parent)
        row:Dock(TOP)
        row:DockMargin(4, 3, 4, 0)
        row:SetTall(36)
        row:SetMouseInputEnabled(true)
        row.Paint = function() end

        local lbl = vgui.Create("DLabel", row)
        lbl:Dock(LEFT)
        lbl:SetWide(75)
        lbl:SetText(label)
        lbl:SetTextColor(COL_TEXT_DIM)
        lbl:SetFont("DermaDefault")
        lbl:SetContentAlignment(4)
        lbl:SetZPos(0)

        local slider = vgui.Create("DNumSlider", row)
        slider:Dock(FILL)
        slider:DockMargin(4, 0, 4, 0)
        slider:SetText("")
        slider:SetDecimals(2)
        slider:SetZPos(1)
        if IsValid(slider.Label) then
            slider.Label:SetVisible(false)
        end
        if IsValid(slider.TextArea) then
            slider.TextArea:SetVisible(false)
            slider.TextArea:SetMouseInputEnabled(false)
            slider.TextArea:SetKeyboardInputEnabled(false)
        end

        local entry = vgui.Create("DTextEntry", row)
        entry:Dock(RIGHT)
        entry:SetWide(82)
        entry:DockMargin(4, 2, 0, 2)
        entry:SetText(FormatVal(startVal))
        entry:SetTextColor(COL_TEXT)
        entry:SetFont("DermaDefault")
        entry:SetMultiline(false)
        entry:SetEditable(true)
        entry:SetEnabled(true)
        entry:SetKeyboardInputEnabled(true)
        entry:SetMouseInputEnabled(true)
        entry:SetZPos(10)
        if entry.SetPlaceholderText then
            entry:SetPlaceholderText("Saisie + Entrée")
        end
        entry:SetUpdateOnType(false)
        entry:SetPaintBackground(false)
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
        plusBtn:SetZPos(3)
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
        minusBtn:SetZPos(2)
        minusBtn.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, self:IsHovered() and COL_RED or COL_INPUT)
        end

        local function ApplyValue(val)
            val = math.Clamp(tonumber(val) or 0, -ABS_MAX, ABS_MAX)
            if StaffSwordEditing and StaffSwordEditing[dataKey] then
                StaffSwordEditing[dataKey][field] = val
            end
            return val
        end

        local function SetSliderWindowAround(val)
            val = math.Clamp(tonumber(val) or 0, -ABS_MAX, ABS_MAX)
            local lo = math.max(-ABS_MAX, val - SLIDER_HALF)
            local hi = math.min(ABS_MAX, val + SLIDER_HALF)
            if hi <= lo then
                lo, hi = val - 0.01, val + 0.01
            end
            slider._windowLock = true
            slider:SetMin(lo)
            slider:SetMax(hi)
            slider:SetValue(val)
            timer.Simple(0, function()
                if IsValid(slider) then
                    slider._windowLock = false
                end
            end)
        end

        local function SyncFromValue(val, updateWindow)
            val = ApplyValue(val)
            val = math.Round(val, 2)
            if updateWindow then
                SetSliderWindowAround(val)
            else
                slider._windowLock = true
                slider:SetValue(val)
                timer.Simple(0, function()
                    if IsValid(slider) then
                        slider._windowLock = false
                    end
                end)
            end
            if not entry:IsEditing() then
                entry:SetText(FormatVal(val))
            end
            return val
        end

        SetSliderWindowAround(startVal)

        slider.OnValueChanged = function(_, val)
            if slider._windowLock then return end
            val = math.Round(val, 2)
            val = ApplyValue(val)
            if not entry:IsEditing() then
                entry:SetText(FormatVal(val))
            end
            local span = slider:GetMax() - slider:GetMin()
            if span > 0 then
                local t = (val - slider:GetMin()) / span
                if t <= 0.08 or t >= 0.92 then
                    SetSliderWindowAround(val)
                end
            end
        end

        local function ApplyEntryText()
            local val = math.Round(ParseEntryText(entry:GetText()), 2)
            val = SyncFromValue(val, true)
            entry:SetText(FormatVal(val))
        end

        entry.OnEnter = function(self)
            self._fromEnter = true
            ApplyEntryText()
            self:KillFocus()
            self._fromEnter = false
        end

        entry.OnLoseFocus = function(self)
            if self._fromEnter then return end
            ApplyEntryText()
        end

        plusBtn.DoClick = function()
            local val = math.Round(ParseEntryText(entry:GetText()) + STEP, 2)
            val = SyncFromValue(val, true)
            entry:SetText(FormatVal(val))
        end

        minusBtn.DoClick = function()
            local val = math.Round(ParseEntryText(entry:GetText()) - STEP, 2)
            val = SyncFromValue(val, true)
            entry:SetText(FormatVal(val))
        end

        return { slider = slider, entry = entry, syncFromValue = SyncFromValue, setSliderWindow = SetSliderWindowAround }
    end

    local fields = {
        { label = "Position X", key = "x" },
        { label = "Position Y", key = "y" },
        { label = "Position Z", key = "z" },
        { label = "Pitch",      key = "p" },
        { label = "Yaw",        key = "w" },
        { label = "Roll",       key = "r" },
        { label = "Taille",     key = "s" },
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
        if not StaffSwordEditing then return end

        -- Defaut propre a la lame (GetDefaultHand, sh_sword_offsets.lua) : une
        -- lame qui se dessine elle-meme revient a son vrai placement.
        local dhp, dha = defHandPos, defHandAng
        if ArkSwordOffsets and ArkSwordOffsets.GetDefaultHand then
            dhp, dha = ArkSwordOffsets:GetDefaultHand(StaffSwordEditing.swepClass)
        end
        StaffSwordEditing.hand = {
            x = dhp.x, y = dhp.y, z = dhp.z,
            p = dha.p, w = dha.y, r = dha.r, s = 1
        }
        StaffSwordEditing.back = {
            x = defBackPos.x, y = defBackPos.y, z = defBackPos.z,
            p = defBackAng.p, w = defBackAng.y, r = defBackAng.r, s = 1
        }

        for k, v in pairs(StaffSwordEditing.hand) do
            if allControls.hand[k] and allControls.hand[k].syncFromValue then
                allControls.hand[k].syncFromValue(v, true)
            end
        end
        for k, v in pairs(StaffSwordEditing.back) do
            if allControls.back[k] and allControls.back[k].syncFromValue then
                allControls.back[k].syncFromValue(v, true)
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
        if not StaffSwordEditing or not StaffSwordEditing.swepClass then return end

        local data = {
            hand = table.Copy(StaffSwordEditing.hand),
            back = table.Copy(StaffSwordEditing.back),
        }

        net.Start("ARK_SwordGlobal_Save")
            net.WriteString(StaffSwordEditing.swepClass)
            net.WriteString(util.TableToJSON(data))
        net.SendToServer()

        if ArkSwordOffsets then
            ArkSwordOffsets.GlobalOffsets = ArkSwordOffsets.GlobalOffsets or {}
            ArkSwordOffsets.GlobalOffsets[StaffSwordEditing.swepClass] = data
        end
    end

    local singlePanelH = 18 + #fields * 39 + 8
    sliderContainer:SetTall(32 + 6 + singlePanelH + 36 + 16)

    combo.OnSelect = function(_, _, _, swepClass)
        local swordCfg = ARK_SWORD_CONFIG.Swords[swepClass]
        if not swordCfg then return end

        local existing = ArkSwordOffsets and ArkSwordOffsets.GlobalOffsets and ArkSwordOffsets.GlobalOffsets[swepClass]

        -- Main : le reglage que la lame applique vraiment, sinon SON defaut.
        -- Une lame qui se dessine elle-meme n'a jamais lu les anciens reglages
        -- de main (souvent le pre-remplissage commun, sauvegarde avec le dos) :
        -- les rouvrir puis les reenregistrer la mettrait de travers pour tous.
        local existingHand = existing and existing.hand
        local dhp, dha = defHandPos, defHandAng
        if ArkSwordOffsets and ArkSwordOffsets.GetDefaultHand then
            existingHand = ArkSwordOffsets:HandAppliquee(swepClass, existingHand)
            dhp, dha = ArkSwordOffsets:GetDefaultHand(swepClass)
        end

        StaffSwordEditing = {
            swepClass = swepClass,
            previewMode = activeTab,
            hand = existingHand and table.Copy(existingHand) or {
                x = dhp.x, y = dhp.y, z = dhp.z,
                p = dha.p, w = dha.y, r = dha.r, s = 1
            },
            back = existing and existing.back and table.Copy(existing.back) or {
                x = defBackPos.x, y = defBackPos.y, z = defBackPos.z,
                p = defBackAng.p, w = defBackAng.y, r = defBackAng.r, s = 1
            },
        }
        -- Sauvegardes anterieures a l'ajout de la taille : completer a 1.
        StaffSwordEditing.hand.s = tonumber(StaffSwordEditing.hand.s) or 1
        StaffSwordEditing.back.s = tonumber(StaffSwordEditing.back.s) or 1

        for k, v in pairs(StaffSwordEditing.hand) do
            if allControls.hand[k] and allControls.hand[k].syncFromValue then
                allControls.hand[k].syncFromValue(v, true)
            end
        end
        for k, v in pairs(StaffSwordEditing.back) do
            if allControls.back[k] and allControls.back[k].syncFromValue then
                allControls.back[k].syncFromValue(v, true)
            end
        end

        local modelPath = GetSwordPreviewModel(swepClass)
        if modelPath then
            EnsurePreviewModel(modelPath)
        else
            CleanupPreview()
        end

        sliderContainer:SetVisible(true)
    end

    local hintLbl = vgui.Create("DLabel", scroll)
    hintLbl:Dock(TOP)
    hintLbl:DockMargin(4, 6, 4, 0)
    hintLbl:SetTall(16)
    hintLbl:SetText("Clic droit = orbite  |  Molette = zoom  |  Champ valeur : Entrée ou clic hors = appliquer")
    hintLbl:SetTextColor(COL_TEXT_DIM)
    hintLbl:SetFont("DermaDefault")
    hintLbl:SetContentAlignment(5)

    frame.OnClose = function()
        StaffSwordEditing = nil
        StaffSwordEditorFrame = nil
        CleanupPreview()
    end
end

hook.Add("Think", "ARK_SwordStaffEditor_Orbit", function()
    if not StaffSwordEditing then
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

hook.Add("PlayerBindPress", "ARK_SwordStaffEditor_Zoom", function(ply, bind, pressed)
    if not StaffSwordEditing then return end
    if string.find(bind, "invnext") then
        camDist = math.Clamp(camDist + 10, 30, 400)
        return true
    elseif string.find(bind, "invprev") then
        camDist = math.Clamp(camDist - 10, 30, 400)
        return true
    end
end)

hook.Add("CalcView", "ARK_SwordStaffEditor_Camera", function(ply, pos, angles, fov)
    if not StaffSwordEditing then return end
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

concommand.Add("ark_sword_staff_editor", function()
    OpenStaffSwordEditor()
end)

