-- oink.industries
-- lua source: addons/weapon_holster/lua/sirtsilah/cl_editor.lua
local H = LDHolster
local Net = H.Net
local LDUI = _G.LDUI
local editor, pending, copiedPose
local requestID, nextSave = 0, 0
local accents = {
    ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["À"] = "a", ["Â"] = "a", ["Ä"] = "a",
    ["ç"] = "c", ["Ç"] = "c",
    ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Ë"] = "e",
    ["î"] = "i", ["ï"] = "i", ["Î"] = "i", ["Ï"] = "i",
    ["ô"] = "o", ["ö"] = "o", ["Ô"] = "o", ["Ö"] = "o", ["œ"] = "oe", ["Œ"] = "oe",
    ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["Ù"] = "u", ["Û"] = "u", ["Ü"] = "u"
}

-- Normalise le texte pour le tri et la recherche, en conservant les libelles d'origine.
-- @param text string @return string
local function FoldText(text)
    return string.lower((string.gsub(text, "[\194-\244][\128-\191]*", accents)))
end

-- Construit le catalogue des armes natives et des SWEPs disponibles.
-- @return table
local function GetCatalog()
    local entries, seen = {}, {}
    local registered = list.GetForEdit("Weapon", true) or {}
    local function AddEntry(class, name, category)
        if not isstring(class) or #class > H.MaxClassLength or not string.match(class, "^[%w_%.%-]+$")
            or seen[class] then return end
        seen[class] = true
        name = isstring(name) and name ~= "" and language.GetPhrase(name) or class
        category = isstring(category) and category ~= "" and language.GetPhrase(category) or "Autres armes"
        entries[#entries + 1] = {
            class = class, name = name, category = category,
            sortName = FoldText(name), sortCategory = FoldText(category)
        }
    end

    for _, swep in ipairs(weapons.GetList()) do
        local listed = registered[swep.ClassName] or {}
        AddEntry(swep.ClassName, listed.PrintName or swep.PrintName, listed.Category or swep.Category)
    end
    for class, item in pairs(registered) do
        AddEntry(class, item.PrintName, item.Category)
    end
    table.sort(entries, function(a, b)
        if a.sortCategory ~= b.sortCategory then return a.sortCategory < b.sortCategory end
        if a.category ~= b.category then return a.category < b.category end
        if a.sortName ~= b.sortName then return a.sortName < b.sortName end
        return a.class < b.class
    end)
    return entries
end

-- Charge le modele de la classe sans creer d'entite Weapon.
-- @param class string @return Entity|nil
local function CreateWeaponPreview(class)
    local swep = weapons.Get(class)
    if swep then
        local model = H.CreateModel(H.WeaponModel(swep))
        if IsValid(model) then return model end
    end

    local listed = (list.GetForEdit("Weapon", true) or {})[class]
    local listedModel = listed and (listed.WorldModel or listed.Model)
    if isstring(listedModel) then
        local model = H.CreateModel(listedModel)
        if IsValid(model) then return model end
    end

    local path = "scripts/weapons/" .. class .. ".txt"
    local content = file.Read(path, "GAME") or file.Read("scripts/" .. class .. ".txt", "GAME")
    local info = content and util.KeyValuesToTable(content)
    if not info then return end
    info = info.weapondata or info
    local model = info.playermodel or info.worldmodel
    if isstring(model) then return H.CreateModel(model) end
end

local legacy = {}
for class, old in pairs(util.JSONToTable(file.Read("holster_final_data_v15.json", "DATA") or "{}") or {}) do
    if not istable(old) or not istable(old.pos) or not istable(old.ang) then continue end
    legacy[class] = H.ValidatePose({
        x = old.pos.x, y = old.pos.y, z = old.pos.z,
        pitch = old.ang.p, yaw = old.ang.y, roll = old.ang.r, scale = old.scale,
        bone = old.bone == H.Bones[2] and 2 or 1
    })
end

-- Renvoie la pose en cours d'edition ou la pose applicable a la classe.
-- @param state table @param class string @return table
local function PreviewPose(state, class)
    return state.drafts[class] or H.Poses[class] or legacy[class] or H.DefaultPose
end

net.Receive(Net.save, function()
    local id, status = net.ReadUInt(16), net.ReadUInt(2)
    if not pending or pending.id ~= id then return end
    local state, class, draft = pending.state, pending.class, pending.draft
    pending = nil

    if status == 1 then
        if state.drafts[class] == draft then state.drafts[class] = nil end
        LDUI.Toast("Réglages enregistrés sur le serveur.", "ok")
    elseif status == 2 then
        LDUI.Toast("Le serveur n’a pas pu enregistrer la pose.", "err")
    else
        LDUI.Toast("Enregistrement refusé par le serveur.", "err")
    end
end)

-- Envoie la pose de la classe selectionnee avec acquittement du serveur.
-- @param state table
local function SavePose(state)
    local class = state.class
    if not H.Ready or not class or pending or RealTime() < nextSave or not H.CanSave(LocalPlayer()) then return end
    local pose = H.ValidatePose(PreviewPose(state, class))
    if not pose or #class > H.MaxClassLength then return end

    requestID = (requestID + 1) % 65536
    local id = requestID
    pending = {id = id, state = state, class = class, draft = state.drafts[class]}
    nextSave = RealTime() + 1.1
    net.Start(Net.save)
    net.WriteUInt(id, 16)
    net.WriteString(class)
    H.WritePose(pose)
    net.SendToServer()

    timer.Simple(5, function()
        if not pending or pending.id ~= id then return end
        pending = nil
        LDUI.Toast("Le serveur n’a pas confirmé l’enregistrement.", "err")
    end)
end

-- Ajoute un curseur numerique dimensionne avec les controles LockDown.
-- @param parent Panel @param field table @param value number @param onChange function
local function AddSlider(parent, field, value, onChange)
    local S, C = LDUI.S, LDUI.C
    local slider = vgui.Create("DNumSlider", parent)
    slider:Dock(TOP)
    slider:SetTall(S(40))
    slider:SetText(field[2])
    slider:SetMinMax(field[3], field[4])
    slider:SetDecimals(2)
    slider:SetValue(value)
    slider.Label:SetFont("LD.Body")
    slider.Label:SetTextColor(C.text)
    slider.TextArea:SetWide(S(60))
    slider.TextArea:SetFont("LD.Mono")
    slider.TextArea:SetCursorColor(C.text)
    slider.TextArea:SetHighlightColor(C.redSoft)
    slider.Slider:DockMargin(S(8), 0, S(10), 0)
    slider.Slider.Knob:SetSize(S(13), S(22))
    slider.Slider.Paint = function(_, w, h)
        draw.RoundedBox(S(2), 0, h * 0.5 - S(2), w, S(4), C.border)
    end
    slider.Slider.Knob.Paint = function(knob, w, h)
        draw.RoundedBox(S(4), 0, 0, w, h, knob:IsHovered() and C.text or C.muted)
    end
    slider.OnValueChanged = function(_, changed) onChange(field[1], changed) end
end

-- Ouvre l'editeur des poses et conserve le brouillon lors d'un redimensionnement.
-- @param state table|nil
local function OpenEditor(state)
    LDUI = _G.LDUI
    if not LDUI or not LDUI.Frame or not IsValid(LocalPlayer()) then return end
    if IsValid(editor) then
        editor:MakePopup()
        return
    end
    if not H.Ready then
        LDUI.Toast("Synchronisation des armes rangées en cours.", "info")
        return
    end

    state = state or {drafts = {}}
    local S, C = LDUI.S, LDUI.C
    local frame = LDUI.Frame({
        title = "Armes rangées", overline = "Éditeur de poses", accent = C.staffAccent,
        wFrac = 0.66, hFrac = 0.75, minW = math.min(880, (ScrW() - S(24)) * 1080 / ScrH()),
        maxW = 1240, minH = 520, maxH = 850, bevel = true, footerH = 0, noOpenAnim = true
    })
    editor = frame
    local content = frame._content
    local leftWidth = math.floor(frame:GetWide() * 0.23)

    local left = LDUI.Card(content)
    left:Dock(LEFT)
    left:SetWide(leftWidth)
    left:DockPadding(S(10), S(8), S(10), S(8))
    left:DockMargin(0, 0, S(12), 0)
    local search = LDUI.Input(left, "Rechercher une arme…")
    search:Dock(TOP)
    search:SetTall(S(34))
    search:DockMargin(0, 0, 0, S(8))
    search.Entry:SetText(state.search or "")
    search.Entry:SetUpdateOnType(true)
    local catalog = vgui.Create("DScrollPanel", left)
    catalog:Dock(FILL)
    LDUI.StyleScroll(catalog)

    local right = LDUI.Card(content)
    right:Dock(RIGHT)
    right:SetWide(math.floor(frame:GetWide() * 0.34))
    right:DockPadding(S(12), S(8), S(12), S(12))
    right:DockMargin(S(12), 0, 0, 0)
    local classLabel = vgui.Create("DLabel", right)
    classLabel:Dock(TOP)
    classLabel:SetTall(S(30))
    classLabel:SetFont("LD.Subhead")
    classLabel:SetTextColor(C.text)
    classLabel:SetText("")
    local modelStatus = vgui.Create("DLabel", right)
    modelStatus:Dock(TOP)
    modelStatus:SetTall(S(24))
    modelStatus:SetFont("LD.Caption")
    modelStatus:SetTextColor(C.muted)
    modelStatus:SetText("Aperçu 3D indisponible")
    modelStatus:SetVisible(false)
    local poseActions = vgui.Create("DPanel", right)
    poseActions:SetPaintBackground(false)
    poseActions:SetMouseInputEnabled(true)
    poseActions:Dock(TOP)
    poseActions:SetTall(S(34))
    poseActions:DockMargin(0, 0, 0, S(8))
    local save = LDUI.Button(right, "Enregistrer pour le serveur", "staff", function() SavePose(state) end)
    save:Dock(BOTTOM)
    save:SetTall(S(36))
    save:DockMargin(0, S(10), 0, 0)
    save:SetTooltip("Droit SAM requis · " .. H.SavePermission)
    local buttonThink = save.Think
    save.Think = function(self)
        local allowed = H.CanSave(LocalPlayer())
        self:SetEnabled(allowed and state.class ~= nil and not pending and RealTime() >= nextSave)
        self._label = not allowed and "Droit SAM requis"
            or pending and "Enregistrement…" or "Enregistrer pour le serveur"
        buttonThink(self)
    end
    local controls = vgui.Create("DScrollPanel", right)
    controls:Dock(FILL)
    LDUI.StyleScroll(controls)

    local previewCard = LDUI.Card(content)
    previewCard:Dock(FILL)
    local preview = vgui.Create("DModelPanel", previewCard)
    preview:Dock(FILL)
    preview:SetModel(LocalPlayer():GetModel())
    preview:SetFOV(42)
    preview:SetCamPos(Vector(105, 105, 49))
    preview:SetLookAt(Vector(0, 0, 38))
    preview.OnRemove = function(self)
        if IsValid(self.weaponModel) then self.weaponModel:Remove() end
        if IsValid(self.Entity) then self.Entity:Remove() end
    end
    preview.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        self.dragX = gui.MouseX()
        self:MouseCapture(true)
    end
    preview.OnMouseReleased = function(self)
        self.dragX = nil
        self:MouseCapture(false)
    end
    preview.LayoutEntity = function(self, ent)
        if self.dragX then
            local x = gui.MouseX()
            state.yaw = ((state.yaw or 0) + (x - self.dragX) * 0.5 / (ScrH() / 1080)) % 360
            self.dragX = x
        end
        ent:SetAngles(Angle(0, state.yaw or 0, 0))
    end
    preview.PostDrawModel = function(self, ent)
        if not state.class or not IsValid(self.weaponModel) then return end
        local pose = PreviewPose(state, state.class)
        if not pose.visible and not pose.previewPasted then return end
        H.DrawAttached(ent, self.weaponModel, pose, 0, 0)
    end

    local itemRows, selected = {}, nil

    -- Affiche le modele et les reglages de la classe choisie.
    -- @param class string
    local function SelectWeapon(class)
        if IsValid(selected) then selected._selected = false end
        selected = itemRows[class]
        selected._selected = true
        if class ~= state.class or not IsValid(preview.weaponModel) then
            if IsValid(preview.weaponModel) then preview.weaponModel:Remove() end
            preview.weaponModel = CreateWeaponPreview(class)
        end
        state.class = class
        modelStatus:SetVisible(not IsValid(preview.weaponModel))
        classLabel:SetText(LDUI.Truncate(class, "LD.Subhead", right:GetWide() - S(24)))
        classLabel:SetTooltip(class)
        controls:Clear()

        local pose = PreviewPose(state, class)
        local function SetField(key, value)
            local draft = table.Copy(PreviewPose(state, class))
            draft[key] = value
            if key == "visible" then draft.previewPasted = nil end
            state.drafts[class] = draft
        end
        local visibility = LDUI.Toggle(controls:GetCanvas(), "Afficher l’arme rangée", pose.visible, function(visible)
            SetField("visible", visible)
        end)
        visibility:Dock(TOP)
        visibility:SetTall(S(36))
        for _, field in ipairs(H.PoseFields) do
            AddSlider(controls:GetCanvas(), field, pose[field[1]], SetField)
        end
        local attachment = LDUI.Segmented(controls:GetCanvas(), {"Dos", "Taille"}, function(index)
            SetField("bone", index)
        end)
        attachment._active = pose.bone
        attachment:Dock(TOP)
        attachment:DockMargin(0, S(10), 0, 0)
        attachment:SetTall(S(36))
    end

    local entries = GetCatalog()
    local canvas = catalog:GetCanvas()
    local category, order = nil, 0
    local labelWidth = leftWidth - S(50)
    for _, entry in ipairs(entries) do
        if not category or entry.category ~= category.name then
            local label = vgui.Create("DLabel", canvas)
            label:Dock(TOP)
            label:DockMargin(S(8), S(6), 0, 0)
            label:SetTall(S(24))
            label:SetFont("LD.Subhead")
            label:SetTextColor(C.muted)
            label:SetText(LDUI.Truncate(entry.category, "LD.Subhead", labelWidth))
            label:SetTooltip(entry.category)
            order = order + 1
            label:SetZPos(order)
            category = {name = entry.category, label = label}
        end
        entry.group = category
        local class = entry.class
        local row = LDUI.ListRow(canvas, LDUI.Truncate(entry.name, "LD.Body", labelWidth),
            LDUI.Truncate(class, "LD.Caption", labelWidth), function() SelectWeapon(class) end)
        row:Dock(TOP)
        row:SetTall(S(42))
        row:SetTooltip(entry.name .. "\n" .. class)
        order = order + 1
        row:SetZPos(order)
        itemRows[class] = row
    end

    local empty = vgui.Create("DLabel", canvas)
    empty:Dock(TOP)
    empty:SetTall(S(28))
    empty:SetFont("LD.Body")
    empty:SetTextColor(C.muted)
    empty:SetText("Aucune arme trouvée")
    empty:SetZPos(order + 1)

    -- Filtre le catalogue sans reconstruire les lignes ou perdre les brouillons.
    -- @param text string
    local function FilterCatalog(text)
        state.search = text
        local query, activeGroup = FoldText(string.Trim(text)), nil
        local any = false
        for _, entry in ipairs(entries) do
            if entry.group ~= activeGroup then
                activeGroup = entry.group
                activeGroup.label:SetVisible(false)
            end
            local match = string.find(entry.sortName, query, 1, true)
                or string.find(entry.sortCategory, query, 1, true) or string.find(string.lower(entry.class), query, 1, true)
            itemRows[entry.class]:SetVisible(match ~= nil)
            if match then
                activeGroup.label:SetVisible(true)
                any = true
            end
        end
        empty:SetVisible(not any)
        catalog:GetVBar():SetScroll(0)
        canvas:InvalidateLayout()
    end
    search.Entry.OnValueChange = function(_, text) FilterCatalog(text) end
    FilterCatalog(state.search or "")

    if state.class and itemRows[state.class] then
        SelectWeapon(state.class)
    elseif entries[1] then
        SelectWeapon(entries[1].class)
    else
        state.class = nil
    end

    local paste
    local copy = LDUI.Button(poseActions, "Copier", "secondary", function()
        local pose = H.ValidatePose(PreviewPose(state, state.class))
        if not pose then
            LDUI.Toast("La position actuelle est invalide.", "err")
            return
        end
        copiedPose = pose
        paste:SetEnabled(true)
        LDUI.Toast("Position copiée.", "ok")
    end)
    copy:Dock(LEFT)
    copy:SetWide(math.floor((right:GetWide() - S(12) * 2 - S(8)) / 2))
    copy:DockMargin(0, 0, S(8), 0)
    copy:SetEnabled(state.class ~= nil)
    copy:SetTooltip("Copier la pose actuelle de l’arme sélectionnée")

    paste = LDUI.Button(poseActions, "Coller", "secondary", function()
        local class = state.class
        local draft = table.Copy(copiedPose)
        draft.visible = PreviewPose(state, class).visible
        draft.previewPasted = true
        state.drafts[class] = draft
        SelectWeapon(class)
        LDUI.Toast(draft.visible and "Position collée dans le brouillon."
            or "Position collée. Active l’affichage de l’arme rangée pour la voir en jeu.", "ok")
    end)
    paste:Dock(FILL)
    paste:SetEnabled(state.class ~= nil and copiedPose ~= nil)
    paste:SetTooltip("Appliquer la pose copiée à l’arme sélectionnée")

    hook.Add("LDHolster.PoseChanged", frame, function(_, class)
        if class == state.class and not state.drafts[class] and not frame._closing then
            SelectWeapon(class)
        end
    end)

    hook.Add("OnScreenSizeChanged", frame, function()
        if frame._closing then return end
        frame:Remove()
        timer.Simple(0, function() OpenEditor(state) end)
    end)
end

hook.Remove("AddToolMenuTabs", "HolsterTab_V15")
hook.Remove("PopulateToolMenu", "HolsterMenu_V15")
hook.Add("AddToolMenuCategories", "LDHolster.Editor", function()
    spawnmenu.AddToolCategory("Utilities", "LDHolster", "Armes rangées")
end)
hook.Add("PopulateToolMenu", "LDHolster.Editor", function()
    spawnmenu.AddToolMenuOption("Utilities", "LDHolster", "LDHolsterEditor", "Configuration", "", "", function(panel)
        LDUI = _G.LDUI
        if not LDUI or not LDUI.Button then return end
        panel:ClearControls()
        local button = LDUI.Button(panel, "Ouvrir l’éditeur", "secondary", function() OpenEditor() end)
        button:SetTall(LDUI.S(36))
        panel:AddItem(button)
    end)
end)

concommand.Add("ld_holster_editor", function() OpenEditor() end)

