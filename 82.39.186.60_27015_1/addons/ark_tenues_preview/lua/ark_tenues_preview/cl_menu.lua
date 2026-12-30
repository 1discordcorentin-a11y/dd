-- oink.industries
-- lua source: addons/ark_tenues_preview/lua/ark_tenues_preview/cl_menu.lua
if not CLIENT then return end

ARK_TENUES_PREVIEW = ARK_TENUES_PREVIEW or {}
local Preview = ARK_TENUES_PREVIEW
if IsValid(Preview.Frame) then Preview.Frame:Remove() end

local ZERO = Angle(0, 0, 0)
local WHITE = Color(255, 255, 255)

function Preview.Open(category)
    if IsValid(Preview.Frame) then Preview.Frame:Remove() end
    if not ARK_UI and file.Exists("ark_tenues_preview/local_ui.lua", "LUA") then
        include("ark_tenues_preview/local_ui.lua")
    end
    local UI = ARK_UI
    if not UI then
        ErrorNoHalt("[Tenues] L'interface Arkaia n'est pas encore disponible.\n")
        return
    end

    local catalog = {}
    for _, entry in ipairs(Preview.Catalogue or {}) do
        if not category or entry.category == category then catalog[#catalog + 1] = entry end
    end
    local S = UI.S
    local gap = S(UI.SP.md)
    local f = UI.Frame({ title = "TENUES — APERÇU",
        sub = "Aperçu de test · " .. #catalog .. " modèles",
        w = math.min(1180, ScrW() * 1080 / ScrH() - 44), h = 800,
        accent = UI.GOLD })
    Preview.Frame = f
    f.Body:DockPadding(gap, gap, gap, gap)

    local side = vgui.Create("DPanel", f.Body)
    side:Dock(LEFT)
    side:SetWide(S(250))
    side:DockMargin(0, 0, gap, 0)
    side.Paint = nil
    local search = UI.Input(side, "Rechercher un nom ou numéro…", { host = f })
    search:Dock(TOP)
    search:DockMargin(0, 0, 0, gap)
    local list = vgui.Create("DListView", side)
    list:Dock(FILL)
    list:SetMultiSelect(false)
    list:AddColumn("Tenue")
    list:AddColumn("Fichier local"):SetFixedWidth(S(95))

    local area = vgui.Create("DPanel", f.Body)
    area:Dock(FILL)
    area.Paint = nil
    local actions = vgui.Create("DPanel", area)
    actions:Dock(BOTTOM)
    actions:SetTall(S(48))
    actions:DockMargin(0, gap, 0, 0)
    actions.Paint = nil
    local info = vgui.Create("DLabel", area)
    info:Dock(BOTTOM)
    info:SetTall(S(52))
    info:SetFont(UI.F("Small"))
    info:SetTextColor(UI.MUTED)
    info:SetWrap(true)
    info:SetText("Choisis un modèle. Glisse sur l’aperçu pour tourner, utilise la molette pour zoomer.")
    local title = vgui.Create("DLabel", area)
    title:Dock(TOP)
    title:SetTall(S(36))
    title:SetFont(UI.F("H2"))
    title:SetTextColor(UI.TEXT)
    title:SetText("")

    local model = vgui.Create("DModelPanel", area)
    model:Dock(FILL)
    model:SetFOV(35)
    model:SetAmbientLight(WHITE)
    model:SetDirectionalLight(BOX_TOP, WHITE)
    model:SetDirectionalLight(BOX_FRONT, WHITE)
    model:SetAnimated(false)
    model:SetMouseInputEnabled(true)
    model:SetKeyboardInputEnabled(false)
    local animationChoices, animationIndex = {}, 1
    model.LayoutEntity = function(self)
        if animationIndex > 1 then self:RunAnimation() end
    end

    local current, pending, loaded, skin, skinCount = nil, nil, nil, 0, 1
    local bodyVariant, bodyCount = 0, 1
    local yaw, pitch, zoom, radius = 35, 8, 1, 10
    local center, camera = Vector(), Vector()
    local function UpdateCamera()
        local y, p = math.rad(yaw), math.rad(pitch)
        local distance = math.max(radius + 6, radius * 3.6 * zoom)
        camera:SetUnpacked(center.x + math.cos(y) * math.cos(p) * distance,
            center.y + math.sin(y) * math.cos(p) * distance,
            center.z + math.sin(p) * distance)
        model:SetCamPos(camera)
        model:SetLookAt(center)
    end
    local function UpdateInfo()
        if loaded then
            info:SetText("Skin " .. (skin + 1) .. " / " .. skinCount
                .. " · Configuration " .. (bodyVariant + 1) .. " / " .. bodyCount
                .. " · " .. (animationChoices[animationIndex] and animationChoices[animationIndex].label or "Référence")
                .. "\nGlisser : tourner · Molette : zoomer · Aperçu sans équipement ni achat.")
        end
    end
    local function ClearModel()
        if IsValid(model.Entity) then model.Entity:Remove() end
        model.Entity = nil
        loaded = nil
    end
    local function Select(index)
        local entry = catalog[index]
        if not entry then return end
        current, pending = index, index
        title:SetText(entry.name .. " · " .. (entry.status or "À vérifier"))
        info:SetText("Chargement de l’aperçu…")
    end
    -- Une sélection remplace la précédente en attente ; jamais de galerie de modèles en mémoire.
    model.Think = function()
        if not pending then return end
        local index = pending
        pending = nil
        ClearModel()
        local entry = catalog[index]
        if not file.Exists(entry.model, "GAME") then
            info:SetText("Fichier absent de ce client. Installe le pack de contenu puis relance la partie.")
            return
        end
        model:SetModel(entry.model)
        local ent = model.Entity
        if not IsValid(ent) then
            info:SetText("Ce modèle n’a pas pu être chargé.")
            return
        end
        loaded, skin, skinCount = index, 0, math.max(1, ent:SkinCount())
        ent:SetAngles(ZERO)
        ent:SetSkin(0)
        bodyVariant, bodyCount = 0, 1
        for group = 0, ent:GetNumBodyGroups() - 1 do
            ent:SetBodygroup(group, 0)
            bodyCount = bodyCount * math.max(1, ent:GetBodygroupCount(group))
        end
        ent:SetPlaybackRate(0)
        -- La séquence de repos locale suffit pour voir la géométrie du masque.
        local sequence = ent:LookupSequence("reference")
        if sequence < 0 then sequence = ent:LookupSequence("idle") end
        ent:ResetSequence(math.max(0, sequence))
        ent:SetCycle(0)
        animationChoices = {{label="Référence", sequence=math.max(0, sequence)}}
        animationIndex = 1
        local presets = {
            {label="Repos", names={"idle_all_01", "idle_all", "idle"}},
            {label="Marche", names={"walk_all", "walk_all_moderate", "walk"}},
            {label="Course", names={"run_all_01", "run_all", "run"}},
        }
        for _, preset in ipairs(presets) do
            for _, name in ipairs(preset.names) do
                local found = ent:LookupSequence(name)
                if found >= 0 then
                    animationChoices[#animationChoices + 1] = {label=preset.label, sequence=found}
                    break
                end
            end
        end
        center:SetUnpacked((entry.mins.x + entry.maxs.x) * 0.5,
            (entry.mins.y + entry.maxs.y) * 0.5, (entry.mins.z + entry.maxs.z) * 0.5)
        radius = math.max(1, entry.maxs:Distance(entry.mins) * 0.5)
        yaw, pitch, zoom = 35, 8, 1
        UpdateCamera()
        UpdateInfo()
    end
    model.OnMousePressed = function(self, button)
        if button ~= MOUSE_LEFT then return end
        self.DragX, self.DragY = gui.MousePos()
        self:MouseCapture(true)
    end
    model.OnMouseReleased = function(self)
        self.DragX, self.DragY = nil, nil
        self:MouseCapture(false)
    end
    model.OnCursorMoved = function(self)
        if not self.DragX then return end
        local x, y = gui.MousePos()
        yaw = yaw - (x - self.DragX) * 0.5
        pitch = math.Clamp(pitch + (y - self.DragY) * 0.5, -85, 85)
        self.DragX, self.DragY = x, y
        UpdateCamera()
    end
    model.OnMouseWheeled = function(_, delta)
        zoom = math.Clamp(zoom * (delta > 0 and 0.9 or 1.1), 0.25, 4)
        UpdateCamera()
        return true
    end
    local function Button(text, callback)
        local b = UI.Button(actions, text, { onClick = callback, w = 110 })
        b:Dock(LEFT)
        b:DockMargin(0, 0, S(UI.SP.sm), 0)
        return b
    end
    local visible = {}
    local function Step(delta)
        if #visible == 0 then return end
        local at = 1
        for i, index in ipairs(visible) do if index == current then at = i break end end
        local nextIndex = ((at - 1 + delta) % #visible) + 1
        list:ClearSelection()
        list:SelectItem(list:GetLine(nextIndex))
    end
    Button("Précédent", function() Step(-1) end)
    Button("Suivant", function() Step(1) end)
    Button("Changer de skin", function()
        if not loaded or not IsValid(model.Entity) then return end
        skin = (skin + 1) % skinCount
        model.Entity:SetSkin(skin)
        UpdateInfo()
    end)
    Button("Configuration", function()
        if not loaded or not IsValid(model.Entity) then return end
        local ent = model.Entity
        bodyVariant = (bodyVariant + 1) % bodyCount
        local value = bodyVariant
        for group = 0, ent:GetNumBodyGroups() - 1 do
            local count = math.max(1, ent:GetBodygroupCount(group))
            ent:SetBodygroup(group, value % count)
            value = math.floor(value / count)
        end
        UpdateInfo()
    end)
    Button("Animation", function()
        if not loaded or not IsValid(model.Entity) then return end
        animationIndex = animationIndex % #animationChoices + 1
        model.Entity:ResetSequence(animationChoices[animationIndex].sequence)
        model.Entity:SetCycle(0)
        model.Entity:SetPlaybackRate(animationIndex == 1 and 0 or 1)
        UpdateInfo()
    end)
    Button("Copier le chemin", function()
        if current then SetClipboardText(catalog[current].model) end
    end)
    list.OnRowSelected = function(_, _, line) Select(line.MaskIndex) end
    local function Populate(query)
        list:Clear()
        visible = {}
        query = string.lower(query or "")
        for index, entry in ipairs(catalog) do
            if query == "" or string.find(string.lower(entry.name), query, 1, true) then
                local line = list:AddLine(entry.name, file.Exists(entry.model, "GAME") and "Présent" or "Absent")
                line.MaskIndex = index
                visible[#visible + 1] = index
            end
        end
        if #visible == 0 then
            pending, current = nil, nil
            ClearModel()
            title:SetText("Aucun résultat")
            info:SetText("Essaie un autre nom ou numéro.")
        end
    end
    search.OnValueChange = function(_, value) Populate(value) end
    f.OnRemove = function()
        pending = nil
        if IsValid(model) then ClearModel() end
        if Preview.Frame == f then Preview.Frame = nil end
    end
    Populate("")
    if #catalog > 0 then list:SelectFirstItem() end
end

concommand.Add("arkaia_tenues", function() Preview.Open() end)

