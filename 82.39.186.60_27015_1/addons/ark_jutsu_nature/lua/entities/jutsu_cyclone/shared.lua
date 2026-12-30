-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_cyclone/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Futon Cyclone"
ENT.Author = "Arkaïa"

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.JutsuState = 1

ENT.DamagePerTick = 4
ENT.DamageRadius = 150
ENT.Duration = 6
ENT.OrbitRadius = 60
ENT.LaunchSpeed = 600
ENT.AttractForce = 150
ENT.RepelForce = 250
ENT.TornadoIndex = 1

function ENT:SetJutsuState(state)
    self.JutsuState = state
    self:SetNWInt("JutsuState", state)
end

function ENT:GetOrbitPosition()
    local owner = self:GetOwner()
    if not IsValid(owner) then return self:GetPos() end

    local orbitRadius = self:GetNWFloat("OrbitRadius", self.OrbitRadius or 100)
    local angle = CurTime() * 100

    local count = self:GetNWInt("TornadoCount", self.TornadoCount or 4)
    local degStep = 360 / count
    local index = self:GetNWInt("TornadoIndex", self.TornadoIndex or 1)
    local angleOffset = (index - 1) * degStep
    local realAngle = math.rad(angle + angleOffset)

    local orbitX = math.cos(realAngle) * orbitRadius
    local orbitY = math.sin(realAngle) * orbitRadius
    local offset = Vector(orbitX, orbitY, 0)

    local heightOffset = 30
    return owner:GetPos() + Vector(0, 0, heightOffset) + offset
end

