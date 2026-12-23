-- oink.industries
-- lua source: addons/ld_misc/lua/entities/ld_scp_selector/cl_init.lua
include("shared.lua")

local frame
local menuNet = "LD_Misc.SCPSelectorMenuV2"
local actionNet = "LD_Misc.SCPSelectorAction"

-- Dessine le modèle de la console.
function ENT:Draw()
    self:DrawModel()
end

-- Affiche le titre au-dessus du modèle, orienté vers la caméra.
function ENT:DrawTranslucent()
    if not LDUI or not LDUI.PaintBevel then return end
    local pos = self:LocalToWorld(Vector(0, 0, self:OBBMaxs().z + 11))
    if EyePos():DistToSqr(pos) > 400 * 400 then return end

    local C = LDUI.C
    cam.Start3D2D(pos, Angle(0, EyeAngles().y - 90, 90), 0.1)
        LDUI.PaintBevel(-89, -17, 178, 34, 6, C.surface, C.border)
        draw.SimpleText(self.PrintName, "LD.Headline", 0, 0, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

-- Envoie une action et bloque les reclics jusqu'à la réponse ou au délai.
local function request(panel, button, action, class, secondClass, newSecondClass)
    if panel.sending or not button:IsEnabled() or not IsValid(panel.console) then return end
    class = string.Trim(class)
    if #class == 0 or #class > 96 then
        panel.message:SetText("Saisissez un nom de classe de 1 à 96 caractères.")
        return
    end
    secondClass = string.Trim(secondClass)
    if newSecondClass then newSecondClass = string.Trim(newSecondClass) end
    if #secondClass > 96 or #(newSecondClass or "") > 96 then
        panel.message:SetText("La deuxième classe est limitée à 96 caractères.")
        return
    end

    local pending = {}
    panel.sending = pending
    button:SetEnabled(false)
    net.Start(actionNet)
    net.WriteUInt(action, 2)
    net.WriteString(class)
    net.WriteString(secondClass)
    if action == 3 then net.WriteString(newSecondClass) end
    net.SendToServer()

    timer.Simple(1.5, function()
        if not IsValid(panel) or panel.sending ~= pending then return end
        panel.sending = nil
        if IsValid(button) then button:SetEnabled(true) end
        panel.message:SetText("Aucune réponse. Approchez de la console et réessayez.")
    end)
end

-- Ajoute un libellé à la zone d'état du menu. Retourne Panel.
local function statusLabel(parent, color)
    local label = vgui.Create("DLabel", parent)
    label:Dock(TOP)
    label:SetTall(LDUI.S(29))
    label:SetFont("LD.Body")
    label:SetTextColor(color)
    return label
end

-- Charge une entrée existante dans le formulaire, ou revient à l'ajout.
local function setEditor(panel, class, secondClass)
    panel.editing = class
    panel.editingSecond = secondClass
    panel.classInput:SetValue(class or "")
    panel.classInput:SetEditable(class == nil)
    panel.secondInput:SetValue(secondClass or "")
    panel.add._label = class and "Enregistrer" or "Ajouter"
    panel.newEntry:SetVisible(class ~= nil)
end

-- Construit le menu de sélection et les commandes d'administration. Retourne Panel.
local function openMenu(console, admin)
    if IsValid(frame) then frame:Remove() end
    local S, C = LDUI.S, LDUI.C
    local panel = LDUI.Frame({
        title = "Sélection SCP", overline = "CONSOLE DE RECHERCHE",
        wFrac = 0.50, hFrac = 0.56, minW = 720, minH = 380, bevel = true
    })
    panel.console = console
    local root = panel._content
    root:DockPadding(S(16), S(10), S(16), S(12))
    panel.status = statusLabel(root, C.text)
    panel.points = statusLabel(root, C.text)
    panel.message = statusLabel(root, C.muted)

    if admin then
        local form = vgui.Create("DPanel", root)
        form:Dock(BOTTOM)
        form:DockMargin(0, S(8), 0, 0)
        form:SetTall(S(82))
        form:SetPaintBackground(false)

        local buttons = vgui.Create("DPanel", form)
        buttons:Dock(RIGHT)
        buttons:SetWide(S(126))
        buttons:SetPaintBackground(false)

        local add = LDUI.Button(buttons, "Ajouter", "staff", function(button)
            if panel.editing then
                request(panel, button, 3, panel.editing, panel.editingSecond, panel.secondInput:GetValue())
            else
                request(panel, button, 1, panel.classInput:GetValue(), panel.secondInput:GetValue())
            end
        end)
        add:Dock(TOP)
        add:SetTall(S(38))
        panel.add = add
        panel.newEntry = LDUI.Button(buttons, "Nouvelle entrée", "secondary", function()
            if not panel.sending then setEditor(panel) end
        end)
        panel.newEntry:Dock(BOTTOM)
        panel.newEntry:SetTall(S(38))
        panel.newEntry:SetVisible(false)

        local input = LDUI.Input(form, "Classe de l'entité principale")
        input:Dock(TOP)
        input:SetTall(S(38))
        input:DockMargin(0, 0, S(8), S(6))
        panel.classInput = input.Entry
        local second = LDUI.Input(form, "Classe de la deuxième entité (facultative)")
        second:Dock(FILL)
        second:DockMargin(0, 0, S(8), 0)
        panel.secondInput = second.Entry
        local function submit()
            add:DoClick()
        end
        input.Entry.OnEnter = submit
        second.Entry.OnEnter = submit
    end

    panel.catalog = vgui.Create("DScrollPanel", root)
    panel.catalog:Dock(FILL)
    LDUI.StyleScroll(panel.catalog)
    frame = panel
    return panel
end

-- Actualise le catalogue et l'état du SCP après une réponse du serveur.
net.Receive(menuNet, function()
    local console, opening = net.ReadEntity(), net.ReadBool()
    local admin, canDeploy, hasPoint, hasBis = net.ReadBool(), net.ReadBool(), net.ReadBool(), net.ReadBool()
    local active, activeSecond, message = net.ReadString(), net.ReadString(), net.ReadString()
    local count = net.ReadUInt(7)
    if not IsValid(console) or not LDUI or not LDUI.Frame then return end
    if not opening and (not IsValid(frame) or frame.console ~= console) then return end

    local panel = opening and openMenu(console, admin) or frame
    local S = LDUI.S
    panel.sending = nil
    if IsValid(panel.add) then
        panel.add:SetEnabled(admin)
        panel.newEntry:SetEnabled(admin)
        panel.classInput:SetEditable(admin and panel.editing == nil)
        panel.secondInput:SetEditable(admin)
    end
    panel.message:SetText(message)
    panel.points:SetText("Repère principal : " .. (hasPoint and "détecté" or "absent")
        .. "   ·   BIS : " .. (hasBis and "détecté" or "absent"))

    local scroll = panel.catalog
    local scrollPosition = scroll:GetVBar():GetScroll()
    scroll:Clear()
    local activeName = active
    local hasPairedEntry, editingFound = false, false
    for _ = 1, count do
        local class, name, secondClass, available = net.ReadString(), net.ReadString(), net.ReadString(), net.ReadBool()
        local needsBis = secondClass ~= ""
        hasPairedEntry = hasPairedEntry or needsBis
        editingFound = editingFound or (class == panel.editing and secondClass == panel.editingSecond)
        local selected = class == active and secondClass == activeSecond
        if selected then activeName = name end

        local row = scroll:Add("DPanel")
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(5))
        row:SetTall(S(50))
        row:SetPaintBackground(false)
        if admin and IsValid(panel.add) then
            local remove = LDUI.Button(row, "Retirer", "staff", function(button)
                request(panel, button, 2, class, secondClass)
            end)
            remove:Dock(RIGHT)
            remove:DockMargin(S(8), 0, 0, 0)
            remove:SetWide(S(80))
            local edit = LDUI.Button(row, "Modifier", "staff", function()
                if not panel.sending then
                    setEditor(panel, class, secondClass)
                    panel.secondInput:RequestFocus()
                end
            end)
            edit:Dock(RIGHT)
            edit:DockMargin(S(8), 0, 0, 0)
            edit:SetWide(S(80))
        end

        local subtitle = needsBis and class .. " + " .. secondClass or class
        if not available then subtitle = "Entité indisponible · " .. subtitle end
        local function deploy(button)
            request(panel, button, 0, class, secondClass)
        end
        local spawn = LDUI.Button(row, "Déployer", "ok", deploy)
        spawn:Dock(RIGHT)
        spawn:DockMargin(S(8), 0, 0, 0)
        spawn:SetWide(S(100))
        -- Le serveur vérifie les repères et les classes au moment du clic.
        spawn:SetEnabled(canDeploy)

        local selectRow = LDUI.ListRow(row, name, subtitle, deploy)
        selectRow:Dock(FILL)
        selectRow._selected = selected
        selectRow:SetEnabled(canDeploy)
        selectRow:SetTooltip(name .. "\n" .. subtitle)
        selectRow.OnSizeChanged = function(self, width)
            local maxWidth = math.max(0, width - S(28))
            self._title = LDUI.Truncate(name, "LD.Body", maxWidth)
            self._subtitle = LDUI.Truncate(subtitle, "LD.Caption", maxWidth)
        end
    end
    if admin and panel.editing and not editingFound then setEditor(panel) end
    scroll:InvalidateLayout(true)
    scroll:GetVBar():SetScroll(scrollPosition)

    if not hasPoint then
        panel.status:SetText("Aucun point d'apparition SCP placé.")
    elseif active ~= "" then
        if activeSecond ~= "" then activeName = activeName .. " + " .. activeSecond end
        panel.status:SetText("SCP actif : " .. activeName)
    else
        panel.status:SetText("Aucun SCP actif.")
    end
    if message == "" then
        if count == 0 then
            panel.message:SetText("Le catalogue SCP est vide.")
        elseif hasPairedEntry and not hasBis then
            panel.message:SetText("Repère BIS introuvable sur la carte.")
        end
    end
end)

