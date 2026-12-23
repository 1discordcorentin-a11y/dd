-- oink.industries
-- lua source: addons/ld_cityworker_tools/lua/weapons/weapon_ld_cityworker_config.lua
if SERVER then AddCSLuaFile() end

SWEP.PrintName = "Configurateur City Worker"
SWEP.Base = "weapon_base"
SWEP.Category = "LockDown"
SWEP.IconOverride = "ld_content/icons/setting.png"
SWEP.ScriptedEntityType = "ld_cityworker_editor"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.DisableDuplicator = true
SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Primary = { Automatic = false, ClipSize = -1, DefaultClip = -1, Ammo = "none" }
SWEP.Secondary = { Automatic = false, ClipSize = -1, DefaultClip = -1, Ammo = "none" }

local editMessage = "LDCityWorkerTools.EditPoint"
local markersMessage = "LDCityWorkerTools.Markers"

-- Prépare la posture du configurateur.
function SWEP:Initialize()
    self:SetHoldType("pistol")
end

if SERVER then
    local equipMessage = "LDCityWorkerTools.EquipEditor"
    util.AddNetworkString(equipMessage)
    util.AddNetworkString(editMessage)
    util.AddNetworkString(markersMessage)

    -- Synchronise uniquement les marqueurs proches du configurateur actif.
    local function sendMarkers(ply)
        local config = LDCityWorkerTools
        if not config or not config.GetNearbyPoints then return end
        local points = config.GetNearbyPoints(ply)
        local count = math.min(#points, 64)
        net.Start(markersMessage)
        net.WriteUInt(count, 7)
        for i = 1, count do
            net.WriteUInt(points[i].id, 32)
            net.WriteVector(points[i].pos)
        end
        net.Send(ply)
    end

    -- Place ou retire le point sous la visée serveur, une fois par clic.
    local function performEdit(ply, remove)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not ply:Alive() then return "Réapparaissez pour modifier les postes." end
        local now = CurTime()
        if (ply.LDCityWorkerNextEdit or 0) > now then return end
        ply.LDCityWorkerNextEdit = now + 1

        local config = LDCityWorkerTools
        if not config then return "Le module City Worker n’est pas chargé sur le serveur." end
        if not config.CanConfigure(ply) then return "Le serveur refuse l’accès au configurateur." end
        local weapon = ply:GetActiveWeapon()
        if not IsValid(weapon) or weapon:GetClass() ~= config.EditorClass then
            return "Le serveur ne reconnaît pas le configurateur comme arme active."
        end

        if not config.PlacePoint and config.EnsureTasks then config.EnsureTasks() end
        local status
        if not config.PlacePoint then
            status = "Le service de placement City Worker est indisponible."
            ply:ChatPrint(status)
        else
            local kind = weapon:GetNWString("LDCWSelectedKind", "capot")
            if remove then
                local id = config.FindAimedPoint(ply, kind)
                if id then
                    status = config.RemovePoint(ply, id)
                else
                    status = "Aucun poste City Worker visé."
                    ply:ChatPrint(status)
                end
            else
                status = config.PlacePoint(ply, kind)
            end
        end

        if status then
            weapon:SetNWString("LDCWEditStatus", status)
            weapon:SetNWFloat("LDCWEditStatusUntil", now + 5)
        end
        sendMarkers(ply)
        return status
    end

    -- Accepte le clic capté côté client, avec le même délai que les attaques natives.
    net.Receive(editMessage, function(length, ply)
        if length < 1 or length > 8 or not IsValid(ply) then return end
        local status = performEdit(ply, net.ReadBool())
        net.Start(editMessage)
        net.WriteString(status or "")
        net.Send(ply)
    end)

    function SWEP:PrimaryAttack()
        self:SetNextPrimaryFire(CurTime() + 1)
        performEdit(self:GetOwner(), false)
    end

    function SWEP:SecondaryAttack()
        self:SetNextSecondaryFire(CurTime() + 1)
        performEdit(self:GetOwner(), true)
    end

    -- Lit les boutons serveur même si le moteur ne déclenche pas l’attaque du SWEP.
    hook.Add("StartCommand", "LDCityWorkerTools.EditButtons", function(ply, cmd)
        local config = LDCityWorkerTools
        if not config then return end
        local weapon = ply:GetActiveWeapon()
        if not IsValid(weapon) or weapon:GetClass() ~= config.EditorClass or not ply:Alive() then return end
        local primary = cmd:KeyDown(IN_ATTACK)
        local secondary = cmd:KeyDown(IN_ATTACK2)
        if primary and not weapon.LDCWPrimaryDown then
            performEdit(ply, false)
        elseif secondary and not weapon.LDCWSecondaryDown then
            performEdit(ply, true)
        end
        weapon.LDCWPrimaryDown = primary
        weapon.LDCWSecondaryDown = secondary
    end)

    -- Équipe le SWEP après validation serveur du joueur et de sa demande.
    local function equipEditor(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local now = CurTime()
        if (ply.LDCityWorkerNextEquip or 0) > now then return end
        ply.LDCityWorkerNextEquip = now + 1
        local config = LDCityWorkerTools
        if not config then
            ply:ChatPrint("Le serveur n’a pas initialisé City Worker.")
            return
        end
        if not config.CanConfigure(ply) then return end
        if not ply:Alive() then
            ply:ChatPrint("Réapparaissez pour équiper le configurateur City Worker.")
            return
        end

        local class = config.EditorClass
        if not ply:HasWeapon(class) then
            ply:Give(class, true)
            if not ply:HasWeapon(class) then
                ply:ChatPrint("Impossible d’équiper le configurateur City Worker.")
                return
            end
        end
        ply:SelectWeapon(class)
    end

    concommand.Add("ld_cw_config", equipEditor)
    net.Receive(equipMessage, function(length, ply)
        if length == 0 then equipEditor(ply) end
    end)

    -- Applique le type choisi uniquement au configurateur actif d’un administrateur.
    concommand.Add("ld_cw_selectionner", function(ply, _, args)
        local config = LDCityWorkerTools
        if not config or not config.CanConfigure(ply) or not ply:Alive() then return end
        local now = CurTime()
        if (ply.LDCityWorkerNextSelection or 0) > now then return end
        ply.LDCityWorkerNextSelection = now + 0.25

        local weapon = ply:GetActiveWeapon()
        local kind = args[1]
        if not IsValid(weapon) or weapon:GetClass() ~= config.EditorClass or not config.Catalog[kind] then return end
        weapon:SetNWString("LDCWSelectedKind", kind)
    end)

    -- Retire l’outil si un joueur sans accès le récupère au sol.
    function SWEP:Equip(owner)
        local config = LDCityWorkerTools
        if config and config.CanConfigure(owner) then return end
        timer.Simple(0, function()
            if IsValid(self) and self:GetOwner() == owner then self:Remove() end
        end)
    end

    -- Actualise l'identifiant du poste que l’administrateur regarde.
    function SWEP:Think()
        local config = LDCityWorkerTools
        if not config or not config.FindAimedPoint or (self.NextPreview or 0) > CurTime() then return end
        self.NextPreview = CurTime() + 0.2
        local id, kind = config.FindAimedPoint(self:GetOwner(), self:GetNWString("LDCWSelectedKind", "capot"))
        self:SetNWInt("LDCWAimedID", id or 0)
        self:SetNWString("LDCWAimedKind", kind or "")
        local owner = self:GetOwner()
        if config.CanConfigure(owner) and owner:GetActiveWeapon() == self and (self.NextMarkers or 0) <= CurTime() then
            self.NextMarkers = CurTime() + 1
            sendMarkers(owner)
        end
    end

    return
end

local editor
local markers = {}
local editPendingUntil = 0
local editResponse, editResponseUntil = "", 0
local primaryDown, secondaryDown = false, false

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
end

net.Receive(markersMessage, function()
    markers = {}
    local count = net.ReadUInt(7)
    for i = 1, count do
        markers[i] = { id = net.ReadUInt(32), pos = net.ReadVector() }
    end
end)

net.Receive(editMessage, function(length)
    editPendingUntil = 0
    editResponse = length > 0 and net.ReadString() or ""
    editResponseUntil = CurTime() + 5
end)

-- Renvoie l’état de la touche réellement liée à l’action d’attaque.
local function boundButtonDown(action)
    local binding = input.LookupBinding(action)
    local key = binding and input.GetKeyCode(binding)
    return key ~= nil and key >= 0 and input.IsButtonDown(key)
end

-- Permet les clics même si une extension intercepte PlayerBindPress.
hook.Add("Think", "LDCityWorkerTools.EditorClick", function()
    local primary = boundButtonDown("+attack")
    local secondary = boundButtonDown("+attack2")
    local place = primary and not primaryDown
    local remove = secondary and not secondaryDown
    primaryDown, secondaryDown = primary, secondary

    if editPendingUntil > 0 and CurTime() >= editPendingUntil then
        editPendingUntil = 0
        chat.AddText("City Worker : le serveur n’a pas confirmé le clic.")
    end
    if not place and not remove then return end
    local ply = LocalPlayer()
    local config = LDCityWorkerTools
    if not config or not config.CanConfigure(ply) or not ply:Alive() or ply:IsTyping() then return end
    if IsValid(editor) or gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.CursorVisible() then return end
    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or weapon:GetClass() ~= config.EditorClass then return end
    local selector = _G.LD_WepSelect
    if selector and selector.PreventAttack and selector.PreventAttack() then return end
    if editPendingUntil > CurTime() then return end

    local networkID = util.NetworkStringToID(editMessage)
    if not networkID or networkID == 0 then
        chat.AddText("City Worker : le serveur n’a pas chargé les clics du configurateur.")
        return
    end
    editPendingUntil = CurTime() + 1.5
    editResponse = ""
    net.Start(editMessage)
    net.WriteBool(remove and not place)
    net.SendToServer()
end)

-- Ouvre le catalogue local pour l’administrateur qui tient le configurateur.
local function openEditor(ply)
    local config = LDCityWorkerTools
    if not config or not config.CanConfigure(ply) or not ply:Alive() then return end
    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or weapon:GetClass() ~= config.EditorClass then return end
    if IsValid(editor) then return true end

    local ui = _G.LDUI
    if not ui or not ui.Frame or not ui.Button or not ui.StyleScroll then
        chat.AddText("L’interface du configurateur City Worker est indisponible.")
        return true
    end

    editor = ui.Frame({
        title = "Types d’intervention",
        overline = "City Worker",
        minW = 430,
        maxW = 600,
        footerH = 0,
        menuIdle = false,
    })
    local frame = editor
    local scroll = vgui.Create("DScrollPanel", frame._content)
    scroll:Dock(FILL)
    ui.StyleScroll(scroll)

    for kind, task in SortedPairs(config.Catalog) do
        local job = task.concierge and "Concierge" or "Technicien"
        local button = ui.Button(scroll:GetCanvas(), task.label .. " · " .. job, "secondary", function()
            RunConsoleCommand("ld_cw_selectionner", kind)
            frame:Close()
        end)
        button:Dock(TOP)
        button:SetTall(ui.S(34))
        button:DockMargin(0, 0, ui.S(4), ui.S(5))
    end
    return true
end

hook.Add("PlayerBindPress", "LDCityWorkerTools.OpenEditor", function(ply, bind, pressed)
    if pressed and bind == "+reload" and not ply:IsTyping() then return openEditor(ply) end
end)

-- Affiche le type sélectionné et le poste éventuellement visé.
function SWEP:DrawHUD()
    local ui = _G.LDUI
    local config = LDCityWorkerTools
    if not ui or not config or not config.CanConfigure(LocalPlayer()) then return end

    local scale, colors = ui.S, ui.C
    local aimedID = self:GetNWInt("LDCWAimedID")
    for _, point in ipairs(markers) do
        local screen = point.pos:ToScreen()
        if screen.visible and screen.x > 0 and screen.x < ScrW() and screen.y > 0 and screen.y < ScrH() then
            local size = scale(10)
            ui.PaintBevel(screen.x - size / 2, screen.y - size / 2, size, size, scale(2), colors.text)
            if aimedID == point.id then
                draw.SimpleText("#" .. point.id, "LD.Small", screen.x, screen.y + size, colors.text, TEXT_ALIGN_CENTER)
            end
        end
    end
    local width, height = scale(390), scale(79)
    local x, y = (ScrW() - width) / 2, ScrH() * 0.77
    local selection = config.Catalog[self:GetNWString("LDCWSelectedKind", "capot")]
    local target = config.Catalog[self:GetNWString("LDCWAimedKind")]
    local pad = scale(12)
    ui.PaintBevel(x, y, width, height, scale(7), colors.surface, colors.border)
    if selection then
        draw.SimpleText(selection.label .. " · " .. selection.toolName, "LD.Body", x + pad, y + scale(9), colors.text)
    end
    local reloadKey = input.LookupBinding("+reload")
    local selectHint = reloadKey and reloadKey:upper() .. " : choisir le type" or "Assigner la touche Recharger"
    draw.SimpleText("Clic gauche : placer  ·  " .. selectHint, "LD.Small", x + pad, y + scale(30), colors.text)
    if target then
        local label = "#" .. self:GetNWInt("LDCWAimedID") .. " · " .. target.label
        draw.SimpleText("Clic droit : supprimer " .. label, "LD.Small", x + pad, y + scale(52), colors.text)
    else
        draw.SimpleText("Clic droit : supprimer le poste visé", "LD.Small", x + pad, y + scale(52), colors.muted)
    end
    local responseVisible = editResponse ~= "" and editResponseUntil > CurTime()
    if editPendingUntil > CurTime() or responseVisible or self:GetNWFloat("LDCWEditStatusUntil") > CurTime() then
        local status = self:GetNWString("LDCWEditStatus")
        if responseVisible then status = editResponse end
        if editPendingUntil > CurTime() then status = "Clic envoyé au serveur…" end
        local font = "LD.Body"
        surface.SetFont(font)
        local textWidth = surface.GetTextSize(status)
        local statusWidth = math.min(ScrW() - scale(24), textWidth + scale(24))
        local statusX = (ScrW() - statusWidth) / 2
        local statusY = y - scale(42)
        ui.PaintBevel(statusX, statusY, statusWidth, scale(32), scale(5), colors.surface, colors.border)
        draw.SimpleText(ui.Truncate(status, font, statusWidth - scale(16)), font,
            ScrW() / 2, statusY + scale(16), colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

