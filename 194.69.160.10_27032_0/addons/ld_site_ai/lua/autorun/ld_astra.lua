-- oink.industries
-- lua source: addons/ld_site_ai/lua/autorun/ld_astra.lua
if SERVER then AddCSLuaFile() end

local dockClass, coreClass = "ld_astra_dock", "ld_astra_core"
local interact, placeDock
-- Même règle métier pour le HUD et le serveur. SCP-073 est classé Scientifique.
-- Player -> booléen.
local function canHandleJob(ply)
    local id = ply:Team()
    local job = RPExtraTeams and RPExtraTeams[id]
    return job ~= nil and id ~= TEAM_IA and id ~= TEAM_SCP073 and job.category ~= "SCP"
end
local phases = {
    idle = { 2 }, park = { 1.5, "release" }, release = { 2.5, "raise" },
    raise = { 2, "ready" }, ready = { 2 }, lower = { 2, "seal" },
    seal = { 2.5, "restart" }, restart = { 1.5, "idle" }
}

-- Rejoue la phase reçue depuis son heure serveur (Entity, string -> fraction).
local function cycle(ent, name)
    local elapsed = CurTime() - ent:GetNWFloat("Astra.Start", 0)
    local fraction = elapsed / phases[name][1]
    if name == "idle" then return fraction % 1 end
    return math.Clamp(fraction, 0, 1)
end

-- Deux entités distinctes. Le rendu du socle ne contient jamais la cartouche.
local function register(class, title, model)
    ---@class LDAstraEntity : Entity
    local def = {
        Type = "anim", Base = "base_anim", PrintName = title, Category = "LockDown",
        Spawnable = class == dockClass, AdminOnly = true,
        DisableDuplicator = true, DoNotDuplicate = true, RenderGroup = RENDERGROUP_OPAQUE
    }
    if SERVER then
        resource.AddFile(model)
        function def:Initialize()
            self:SetModel(model)
            self:SetUseType(SIMPLE_USE)
            if class == dockClass then
                self:PhysicsInit(SOLID_VPHYSICS)
                self:SetMoveType(MOVETYPE_VPHYSICS)
                self:SetSolid(SOLID_VPHYSICS)
                local phys = self:GetPhysicsObject()
                if IsValid(phys) then phys:EnableMotion(false) end
            else
                self:SetMoveType(MOVETYPE_NONE)
                self:SetSolid(SOLID_BBOX)
                self:SetCollisionBounds(Vector(-8,-8,0), Vector(8,8,30))
            end
            self:SetPlaybackRate(0)
        end
        -- Le socle et le cœur partagent la validation de la visée serveur.
        function def:Use(activator)
            if interact then interact(activator, IN_USE, self) end
        end
        -- Seul le socle complet est proposé dans le menu des entités.
        function def:SpawnFunction(ply, tr)
            if class == dockClass and placeDock then return placeDock(ply, tr) end
        end
    else
        function def:Draw()
            if self:GetModel() ~= model then return end
            if class == dockClass then
                local name = self:GetNWString("Astra.Phase", "idle")
                local seq = self:LookupSequence(name)
                if seq >= 0 and phases[name] then
                    if self:GetSequence() ~= seq then self:ResetSequence(seq) end
                    self:SetPlaybackRate(0)
                    self:SetCycle(cycle(self, name))
                end
            end
            self:DrawModel()
        end
        if class == dockClass then
            -- La boucle redémarre localement à l'entrée dans la zone transmise.
            function def:Think()
                local active = not self:IsDormant() and self:GetNWString("Astra.Phase") == "idle"
                if active and not self.hum then
                    self.hum = CreateSound(self, "lockdown/astra/idle.wav")
                    if self.hum then
                        self.hum:SetSoundLevel(63)
                        self.hum:PlayEx(0.7, 100)
                    end
                elseif not active and self.hum then
                    self.hum:Stop()
                    self.hum = nil
                end
            end
            function def:OnRemove()
                if self.hum then self.hum:Stop() end
            end
        end
    end
    scripted_ents.Register(def, class)
end

register(dockClass, "ASTRA · Socle", "models/lockdown/astra/dock.mdl")
register(coreClass, "ASTRA · Cœur", "models/lockdown/astra/core.mdl")

if SERVER then
    resource.AddFile("sound/lockdown/astra/detach.wav")
    for name in pairs(phases) do
        if name ~= "ready" then resource.AddFile("sound/lockdown/astra/" .. name .. ".wav") end
    end
    for _, mat in ipairs({ "graphite", "alloy", "ceramic", "ice", "offline", "rubber", "brass", "amber", "glass" }) do
        local path = "materials/models/lockdown/astra/" .. mat
        resource.AddFile(path .. ".vmt")
        resource.AddFile(path .. ".vtf")
        if mat ~= "ice" and mat ~= "offline" and mat ~= "amber" then
            resource.AddFile(path .. "_normal.vtf")
            resource.AddFile(path .. "_exponent.vtf")
        end
    end
    interact, placeDock = include("ld_site_ai/sv_astra.lua")(phases, cycle, canHandleJob)
    return
end

local cyan, red = Color(135,212,219), Color(235,96,92)
local captions = {
    idle = "Maintenez E pour ouvrir", park = "Alignement", release = "Déverrouillage",
    raise = "Élévation", ready = "E pour récupérer le cœur", lower = "Insertion",
    seal = "Fermeture", restart = "Remise en service"
}
hook.Add("HUDPaint", "LD.Astra.Status", function()
    if not LDUI then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local carrying = ply:GetNWBool("Astra.Carry")
    local tr = ply:GetEyeTrace()
    local target = tr.Entity
    local near = IsValid(target) and tr.HitPos:DistToSqr(ply:EyePos()) <= 120*120
    local dock = near and target:GetClass() == dockClass
    local core = near and target:GetClass() == coreClass
    if not carrying and not dock and not core then return end
    local offline = carrying or target:GetNWBool("Astra.Red")
    local phase = not offline and target:GetNWString("Astra.Phase", "idle")
    if not carrying and phase == "idle" and GetGlobalFloat("079.Failure",0) > 0 then return end
    local text
    if carrying and not canHandleJob(ply) then
        text = "Transport interdit à votre métier"
    elseif carrying then
        text = dock and "E pour reconnecter" or "Visez le sol et appuyez sur E pour déposer"
    elseif core and IsValid(target:GetParent()) then
        text = "Cœur en transit"
    elseif core and offline then
        text = canHandleJob(ply) and "E pour transporter" or "Transport interdit à votre métier"
    elseif offline then
        text = "Berceau vide"
    elseif (phase == "idle" or phase == "ready") and not canHandleJob(ply) then
        text = phase == "idle" and "Ouverture interdite à votre métier" or "Retrait interdit à votre métier"
    else
        text = captions[phase]
    end
    local S, C = LDUI.S, LDUI.C
    local w, y = S(430), ScrH() * 0.55
    LDUI.PaintBevel((ScrW()-w)/2, y, w, S(64), S(8), C.void, C.muted)
    draw.SimpleText(offline and "ASTRA   /   DÉCONNECTÉ" or "ASTRA   /   CŒUR", "LD.Subhead", ScrW()/2, y+S(9), offline and red or cyan, TEXT_ALIGN_CENTER)
    draw.SimpleText(text or "", "LD.Body", ScrW()/2, y+S(35), C.text, TEXT_ALIGN_CENTER)
end)

