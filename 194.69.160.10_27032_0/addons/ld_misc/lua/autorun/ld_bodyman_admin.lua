-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_bodyman_admin.lua
-- Integration bodyGroupr : edition du modele porte par les administrateurs.
if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("LD.Bodyman.AdminAppearance")
    util.AddNetworkString("LD.Bodyman.ClosetOpen")

    -- Regroupe les sauvegardes du vestiaire et limite les rafales de requetes.
    -- Aucun parametre ni retour ; conserve les validations natives de BODYMAN.
    local function installBodymanNetworkLimits()
        local bodyman = BODYMAN
        if not bodyman or bodyman.LDNetworkLimitsInstalled then return end
        local receive = net.Receivers.bodygroups_change
        if not receive or not bodyman.SaveBuffer or not bodyman.RestoreLoadout then return end
        bodyman.LDNetworkLimitsInstalled = true

        local saveBuffer = bodyman.SaveBuffer
        local restoreLoadout = bodyman.RestoreLoadout
        local pending = false
        local generation = 0
        local function flush()
            if not pending then return end
            pending = false
            saveBuffer(bodyman)
        end

        bodyman.SaveBuffer = function()
            if pending then return end
            pending = true
            generation = generation + 1
            local scheduled = generation
            timer.Simple(1, function()
                if generation == scheduled then flush() end
            end)
        end
        bodyman.RestoreLoadout = function(self, ply)
            flush()
            return restoreLoadout(self, ply)
        end
        hook.Add("ShutDown", "LD.Bodyman.SaveBuffer", flush)
        hook.Add("PlayerDisconnected", "LD.Bodyman.SaveBuffer", flush)

        net.Receive("bodygroups_change", function(len, ply)
            if not IsValid(ply) then return end
            local now = CurTime()
            if (ply.LDBodymanWindowEnd or 0) <= now then
                ply.LDBodymanWindowEnd = now + 1
                ply.LDBodymanWindowCount = 0
            end
            if ply.LDBodymanWindowCount >= 16 then return end
            ply.LDBodymanWindowCount = ply.LDBodymanWindowCount + 1
            return receive(len, ply)
        end)
    end

    hook.Add("InitPostEntity", "LD.Bodyman.NetworkLimits", installBodymanNetworkLimits)
    timer.Simple(0, installBodymanNetworkLimits)

    -- Ouvre l'éditeur de l'armoire (ent : Entity, ply : Player).
    local function useCloset(ent, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end

        local useDisguise = false
        if deceive and deceive.OpenBodymanCloset then
            local ok, allowed = pcall(deceive.OpenBodymanCloset, ent, ply)
            useDisguise = ok and allowed == true
            if not ok then
                ply.Deceive_ClosetStatus = "L’ouverture de Deceive a échoué. Bodygroupr a été demandé."
            end
        end

        ent:EmitSound("doors/door1_move.wav", 100, math.random(75, 100))
        net.Start("LD.Bodyman.ClosetOpen")
            net.WriteBool(useDisguise)
            net.WriteUInt(ent:EntIndex(), 32)
        net.Send(ply)
    end

    hook.Add("PreRegisterSENT", "LD.Bodyman.ClosetOpen", function(definition, class)
        if class == "bodyman_closet" then definition.Use = useCloset end
    end)

    hook.Add("OnEntityCreated", "LD.Bodyman.ClosetOpen", function(ent)
        if ent:GetClass() ~= "bodyman_closet" then return end
        timer.Simple(0, function()
            if IsValid(ent) then ent.Use = useCloset end
        end)
    end)

    local closet = scripted_ents.GetStored("bodyman_closet")
    if closet then closet.t.Use = useCloset end
    for _, ent in ipairs(ents.FindByClass("bodyman_closet")) do
        ent.Use = useCloset
    end

    -- Applique une variante valide au modele actuel ; aucune selection de modele de job.
    -- len (number), ply (Player) ; aucun retour.
    net.Receive("LD.Bodyman.AdminAppearance", function(_, ply)
        if not IsValid(ply) then return end
        local now = CurTime()
        if (ply.LDBodymanNextEdit or 0) > now then return end
        ply.LDBodymanNextEdit = now + 0.1

        local model = net.ReadString()
        local skin = net.ReadBool()
        local id = net.ReadUInt(16)
        local value = net.ReadUInt(16)
        if not ply:IsAdmin() or not ply:Alive() then return end
        if model ~= ply:GetModel() then return end

        if skin then
            if value >= ply:SkinCount() then return end
            if value == ply:GetSkin() then return end
            ply:SetSkin(value)
        else
            if id >= ply:GetNumBodyGroups() or value >= ply:GetBodygroupCount(id) then return end
            if value == ply:GetBodygroup(id) then return end
            ply:SetBodygroup(id, value)
        end
    end)
    return
end

-- Ouvre le menu Bodygroupr avec les permissions du vestiaire déjà en place.
local function openBodymanCloset()
    RunConsoleCommand("bodyman_openmenu")
end

-- Signale l'échec du menu Deceive et ouvre le vestiaire habituel.
local function fallBackToBodyman(reason)
    chat.AddText("[Deceive] Le menu de déguisement n’a pas pu s’ouvrir.")
    local ply = LocalPlayer()
    if reason and IsValid(ply) and ply:IsAdmin() then chat.AddText("[Deceive] " .. tostring(reason)) end
    openBodymanCloset()
end

-- Charge le client Deceive à la demande si nécessaire, puis ouvre son menu.
local function openDisguiseCloset(index)
    if not deceive or not deceive.OpenInterface then
        if (not deceive or not deceive.Load) and file.Exists("deceive/sh_main.lua", "LUA") then
            include("deceive/sh_main.lua")
        end
        if deceive and deceive.Load and not deceive.OpenInterface then deceive.Load() end
    end
    if not deceive or not deceive.OpenInterface then
        error("Le menu Deceive n’est pas chargé.", 0)
    end
    deceive.OpenInterface(index, fallBackToBodyman)
end

net.Receive("LD.Bodyman.ClosetOpen", function()
    local useDisguise = net.ReadBool()
    local closetIndex = net.ReadUInt(32)
    if useDisguise then
        local ok, err = pcall(openDisguiseCloset, closetIndex)
        if not ok then fallBackToBodyman(err) end
        return
    end
    openBodymanCloset()
end)

local adminFrame

-- Ouvre l'editeur admin sur GetModel() ; aucun parametre ni retour.
local function OpenAdminAppearance()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsAdmin() or not ply:Alive() then return end
    if not LDUI or not LDUI.Frame then return end
    if IsValid(adminFrame) then adminFrame:Close() end

    local model = ply:GetModel()
    local frame = LDUI.Frame({
        title = "bodyGroupr · Modèle actuel",
        overline = "LOCKDOWN // ADMINISTRATION",
        accent = LDUI.C.staffAccent,
        wFrac = 0.62, hFrac = 0.76,
        minW = 700, maxW = 1250, minH = 480, maxH = 860,
        footerH = 0, bevel = true,
    })
    adminFrame = frame

    local scroll = vgui.Create("DScrollPanel", frame._content)
    scroll:Dock(RIGHT)
    scroll:SetWide(LDUI.S(320))
    scroll:DockMargin(LDUI.S(16), 0, 0, 0)
    LDUI.StyleScroll(scroll)
    local baseLayout = frame._content.PerformLayout
    frame._content.PerformLayout = function(panel, w, h)
        if baseLayout then baseLayout(panel, w, h) end
        scroll:SetWide(math.floor(w * 0.4))
    end

    local preview = vgui.Create("DModelPanel", frame._content)
    preview:Dock(FILL)
    preview:SetModel(model)
    if not IsValid(preview.Entity) then frame:Close() return end
    local mins, maxs = preview.Entity:GetRenderBounds()
    local center = (mins + maxs) * 0.5
    local radius = math.max((maxs - mins):Length() * 0.5, 16)
    preview:SetFOV(40)
    preview:SetLookAt(center)
    preview:SetCamPos(center + Vector(radius * 2.8, 0, radius * 0.3))
    preview.Entity.GetPlayerColor = function() return ply:GetPlayerColor() end
    -- Synchronise l'apercu avec les changements acceptes par le serveur.
    -- ent (Entity) ; aucun retour.
    preview.LayoutEntity = function(_, ent)
        if not IsValid(ply) then return end
        ent:SetSkin(ply:GetSkin())
        for _, group in ipairs(ply:GetBodyGroups()) do
            ent:SetBodygroup(group.id, ply:GetBodygroup(group.id))
        end
        if input.IsMouseDown(MOUSE_LEFT) and preview:IsHovered() then
            ent:SetAngles(ent:GetAngles() + Angle(0, FrameTime() * 100, 0))
        end
    end

    local nextSend = 0
    local pendingVariants = {}
    -- Envoie une variante du modele affiche ; skin (boolean), id/value (number).
    -- Aucun retour ; le serveur revalide modele, droits et bornes.
    local function Apply(skin, id, value)
        if not IsValid(ply) or ply:GetModel() ~= model then return end
        local now = RealTime()
        local key = skin and "skin" or id
        local current = skin and ply:GetSkin() or ply:GetBodygroup(id)
        local pending = pendingVariants[key]
        if pending and (pending.value == current or pending.expires <= now) then
            pendingVariants[key] = nil
            pending = nil
        end
        if value == (pending and pending.value or current) then return end
        if now < nextSend then return end
        nextSend = now + 0.15
        pendingVariants[key] = { value = value, expires = now + 0.5 }
        net.Start("LD.Bodyman.AdminAppearance")
        net.WriteString(model)
        net.WriteBool(skin)
        net.WriteUInt(id, 16)
        net.WriteUInt(value, 16)
        net.SendToServer()
    end

    -- Ajoute une section de variantes ; titre (string), count/id (number), skin (boolean).
    -- Aucun retour. Les IDs proviennent exclusivement du modele actuel.
    local function AddVariants(title, count, skin, id)
        local label = vgui.Create("DLabel", scroll)
        label:Dock(TOP)
        label:DockMargin(0, LDUI.S(12), 0, LDUI.S(8))
        label:SetFont("LD.Subhead")
        label:SetTextColor(LDUI.C.text)
        label:SetText(title)
        label:SetTall(LDUI.S(26))
        for value = 0, count - 1 do
            local button = LDUI.Button(scroll, tostring(value), "secondary", function()
                Apply(skin, id, value)
            end)
            button:Dock(TOP)
            button:DockMargin(0, 0, LDUI.S(10), LDUI.S(4))
            button:SetTall(LDUI.S(32))
            local baseThink = button.Think
            button.Think = function(self)
                if not IsValid(ply) then return end
                local current = skin and ply:GetSkin() or ply:GetBodygroup(id)
                self._variant = current == value and "staff" or "secondary"
                baseThink(self)
            end
        end
    end

    AddVariants("Skins", ply:SkinCount(), true, 0)
    for _, group in ipairs(ply:GetBodyGroups()) do
        if group.num > 1 then AddVariants(group.name, group.num, false, group.id) end
    end

    local baseThink = frame.Think
    frame.Think = function(self)
        if baseThink then baseThink(self) end
        if self._closing then return end
        if not IsValid(ply) or not ply:IsAdmin() or not ply:Alive() then self:Close() return end
        if ply:GetModel() ~= model then OpenAdminAppearance() end
    end
end

-- Branche l'editeur admin hors vestiaire apres le chargement des addons.
-- Aucun parametre ni retour ; le closet conserve les modeles du job et leur rechargement.
local function InstallAdminEditor()
    if not BODYMAN then return end
    BODYMAN.LDOriginalRefreshAppearanceMenu = BODYMAN.LDOriginalRefreshAppearanceMenu or BODYMAN.RefreshAppearanceMenu
    -- Ignore le second refresh (timer client) si le refresh serveur a deja applique
    -- le meme etat ; conserve le secours si la replication du modele etait en retard.
    -- self (BODYMAN) ; aucun retour.
    BODYMAN.RefreshAppearanceMenu = function(self)
        local ply = LocalPlayer()
        local list = self.cpanlist
        if not IsValid(ply) or not IsValid(list) or not self.MenuIsOpen then return end
        local parts = {ply:GetModel(), tostring(ply:Team()), tostring(ply:GetSkin()), tostring(self.CurrentLang)}
        for _, group in ipairs(ply:GetBodyGroups()) do
            parts[#parts + 1] = tostring(group.id) .. ":" .. tostring(ply:GetBodygroup(group.id))
        end
        local state = table.concat(parts, "|")
        local previous = self.LDModelRefresh
        if previous and previous.list == list and previous.state == state
            and RealTime() - previous.time < 1 then
            self.LDModelRefresh = nil
            list:SetMouseInputEnabled(true)
            return
        end
        self.LDModelRefresh = self._modelSending and {list = list, state = state, time = RealTime()} or nil
        return self.LDOriginalRefreshAppearanceMenu(self)
    end
    BODYMAN.LDOriginalOpenMenu = BODYMAN.LDOriginalOpenMenu or BODYMAN.OpenMenu
    BODYMAN.OpenMenu = function(self, ...)
        local ply = LocalPlayer()
        if IsValid(ply) and self:CloseEnoughCloset(ply) then
            if IsValid(adminFrame) then adminFrame:Close() end
            return self.LDOriginalOpenMenu(self, ...)
        end
        if IsValid(ply) and ply:IsAdmin() then
            return OpenAdminAppearance()
        end
        return self.LDOriginalOpenMenu(self, ...)
    end
    concommand.Add("bodyman_openmenu", function(ply, cmd)
        if IsValid(ply) and (ply:IsAdmin() or BODYMAN:CanAccessCommand(ply, cmd)) then
            BODYMAN:OpenMenu()
        end
    end)
end

hook.Add("InitPostEntity", "LD.Bodyman.AdminEditor", InstallAdminEditor)
timer.Simple(0, InstallAdminEditor)

