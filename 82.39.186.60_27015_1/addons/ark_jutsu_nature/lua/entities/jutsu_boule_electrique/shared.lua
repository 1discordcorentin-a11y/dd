-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_boule_electrique/shared.lua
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
ENT.PrintName = "Boule électrique"
ENT.Author = "Arkaïa"

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.HitboxScale = 15
ENT.MaxDistance = 8000
ENT.Lifetime = 10
ENT.Damage = 25
ENT.ProjectileSpeed = 1200
ENT.StunDuration = 0.5

ENT.OrbitRadius = 250
ENT.OrbitHeight = 44
ENT.OrbitAngularSpeed = 3

local ORB_V = Vector()

function ENT:ComputeOrbitPos(host, timeNow)
    if not IsValid(host) then return self:GetPos() end

    local n, idx, rad, h, spd
    if SERVER then
        n = self.OrbitCount
        idx = self.OrbitIndex
        rad = self.OrbitRadius
        h = self.OrbitHeight
        spd = self.OrbitAngularSpeed
    else
        -- Le serveur ecrit toujours un compte >= 1 : tant qu'on lit 0, les valeurs
        -- reseau ne sont pas encore arrivees. Avant, le premier Think figeait les
        -- valeurs par defaut (rayon 250, une seule boule en phase 0) pour toute la
        -- vie de l'entite -- selon la frame ou l'entite naissait.
        if not self._orbCached then
            local netN = self:GetNW2Int("ark_boule_orbit_n", 0)
            if netN > 0 then
                self._orbN   = netN
                self._orbIdx = self:GetNW2Int("ark_boule_orbit_i", 1)
                self._orbR   = self:GetNW2Float("ark_boule_orbit_r", 250)
                self._orbH   = self:GetNW2Float("ark_boule_orbit_h", 44)
                self._orbS   = self:GetNW2Float("ark_boule_orbit_s", 3)
                self._orbCached = true
            end
        end
        n   = self._orbN or 1
        idx = self._orbIdx or 1
        rad = self._orbR or 250
        h   = self._orbH or 44
        spd = self._orbS or 3
    end

    n = math.max(1, n)
    idx = math.Clamp(idx, 1, n)
    local phase = ((idx - 1) / n) * math.pi * 2
    local ang = timeNow * spd + phase
    -- 19/12/2026 : un Vector neuf par appel au lieu de cinq (memes sommes en float32)
    local base = host:GetPos()
    ORB_V:SetUnpacked(0, 0, h)
    base:Add(ORB_V)
    ORB_V:SetUnpacked(math.cos(ang) * rad, math.sin(ang) * rad, 0)
    base:Add(ORB_V)
    return base
end

