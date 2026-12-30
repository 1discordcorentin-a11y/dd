-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_sakin_gradin.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : une piece de collision de la Pyramide du Roi (gradin ou escalier), ou la paume de la Main du Desert. Invisible : la
-- pierre est dessinee par cl_sakin_3_pyramide.lua.
-- Une boite fixe, posee une seule fois, des deux cotes (prediction de la marche). Jamais de
-- collision faite de sommets en cours de jeu : regle d'equipe.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sakin : gradin de la Pyramide"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.RenderGroup = RENDERGROUP_OTHER

function ENT:SetupDataTables()
    self:NetworkVar("Vector", 0, "Mini")
    self:NetworkVar("Vector", 1, "Maxi")
    self:NetworkVar("Bool", 0, "Dur")            -- la pierre a fini de monter : on marche dessus
end

function ENT:Initialize()
    self:DrawShadow(false)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
end

local function Durcir(self)
    if self.durcie then return end
    self.durcie = true
    local mi, ma = self:GetMini(), self:GetMaxi()
    self:PhysicsInitBox(mi, ma)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:EnableCustomCollisions(true)
    self:SetCollisionBounds(mi, ma)
    local p = self:GetPhysicsObject()
    if IsValid(p) then p:EnableMotion(false) p:Sleep() end
end

if SERVER then
    -- Pyramide : toujours transmise, elle se voit de loin et on ne doit jamais marcher dans une piece que son jeu
    -- ignore. Paume de la Main du Desert (`paume`, pose avant Spawn) : a qui peut la voir, elle designe deux joueurs.
    function ENT:UpdateTransmitState() return self.paume and TRANSMIT_PVS or TRANSMIT_ALWAYS end
    function ENT:Solidifier() self:SetDur(true) Durcir(self) end
    function ENT:OnTakeDamage() end
    function ENT:CanTool() return false end
    function ENT:CanProperty() return false end
else
    function ENT:Think()
        if self.durcie or not self:GetDur() then return end
        if self:GetMaxi() == vector_origin then return end
        Durcir(self)
    end
    function ENT:Draw() end
end

