-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_mokuton_golem_transform/shared.lua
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

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mokuton Golem Entity"

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "OwnerPlayer")
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/arkaia/slayn/83/golemmoku.mdl")
        self:SetSolid(SOLID_NONE)
        self:SetMoveType(MOVETYPE_NONE)
        self:DrawShadow(false)
        self:SetAutomaticFrameAdvance(true)
    end

    function ENT:Think()
        local owner = self:GetOwnerPlayer()
        if not IsValid(owner) or not owner:Alive() or not owner:GetNWBool("Ark_IsGolem") then
            self:Remove()
            return
        end

        self:SetPos(owner:GetPos())
        self:SetAngles(Angle(0, owner:EyeAngles().y, 0))

        local velocity = owner:GetVelocity()
        local speed = velocity:Length2D()
        local onGround = owner:IsOnGround()

        local seq = "3hsvawsnut0"
        local rate = 1.0

        if not onGround then
            seq = "3hsvawsjmp0"
        elseif speed > 10 then
            seq = "3hsvawsrun1"
            rate = math.Clamp(speed / 180, 0.5, 1.5)
        end

        if owner.Ark_Golem_AttackSeq and CurTime() < owner.Ark_Golem_AttackEnd then
            seq = owner.Ark_Golem_AttackSeq
            rate = 1.0
        end

        local seqId = self:LookupSequence(seq)
        if seqId >= 0 and self:GetSequence() ~= seqId then
            self:ResetSequence(seqId)
            self:SetCycle(0)
        end

        self:SetPlaybackRate(rate)
        self:NextThink(CurTime())
        return true
    end
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
    end

    function ENT:Think()
        self:FrameAdvance()
    end
end

