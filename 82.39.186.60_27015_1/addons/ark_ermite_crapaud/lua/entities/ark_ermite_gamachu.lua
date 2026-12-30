-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/entities/ark_ermite_gamachu.lua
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
ENT.PrintName = "Gamachu"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.ArkDamageableSummon = true

local MODELE = "models/slayn/arkaia/arkaia_ermite_01/kuchiyose/gamachu.mdl"

if CLIENT then
    function ENT:Draw() self:DrawModel() end
    return
end

function ENT:Initialize()
    self:SetModel(MODELE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)
    self:SetCollisionBounds(Vector(-55, -55, 0), Vector(55, 55, 110))
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    self:SetUseType(SIMPLE_USE)
    local cfg = self.Cfg or {}
    self:SetMaxHealth(cfg.health or 1000)
    self:SetHealth(cfg.health or 1000)
    self:Jouer("idle", true)

    self:SetNoDraw(true)
    timer.Simple(cfg.cache or 0.2, function() if IsValid(self) then self:SetNoDraw(false) end end)
    self.ProchainTir = CurTime() + (cfg.premier_tir or 1.2)
    self:NextThink(CurTime())
end

function ENT:Jouer(nom, boucle)
    local seq = self:LookupSequence(nom)
    if seq and seq >= 0 then
        self:ResetSequence(seq)
        self:SetCycle(0)
        self:SetPlaybackRate(1)
        self.SeqBoucle = boucle
        self.FinSeq = not boucle and (CurTime() + self:SequenceDuration(seq)) or nil
    end
end

function ENT:PosTir()
    local cfg = self.Cfg or {}
    local s = self:GetModelScale() or 1
    return self:GetPos() + self:GetForward() * (cfg.bouche_avant or 139) * s + Vector(0, 0, (cfg.bouche_haut or 71) * s)
end

function ENT:Cible()
    local ctx = self.Ctx
    if not ctx then return nil end
    local cfg = self.Cfg or {}
    local best, bestD
    for _, e in ipairs(ctx:Cibles(self:PosTir(), cfg.portee_cible or 1500)) do
        local d = e:GetPos():DistToSqr(self:GetPos())
        if not bestD or d < bestD then best, bestD = e, d end
    end
    return best
end

-- Invocation frappable (ArkDamageableSummon) : le core et d'autres techniques appellent :Alive() sur
-- toute cible de ce type (sub_crocs_dores, ARK_FindSummonInFront). Sans elle : erreur Lua.
function ENT:Alive() return not self.Mort and self:Health() > 0 end

function ENT:OnTakeDamage(dmg)
    if self.Mort then return end
    local att = dmg:GetAttacker()
    if IsValid(self.Ctx and self.Ctx.ply) and att == self.Ctx.ply then return end
    self:SetHealth(self:Health() - dmg:GetDamage())
    if self:Health() <= 0 then
        self.Mort = true
        if self.SurMort then self.SurMort(self) end
        return
    end
    if not self.FinSeq then self:Jouer("coup_face", false) end
end

function ENT:Think()
    local cfg, ctx = self.Cfg or {}, self.Ctx
    if self.Mort or not ctx then self:NextThink(CurTime() + 0.1) return true end

    if self.FinSeq and CurTime() >= self.FinSeq then
        self.FinSeq = nil
        self:Jouer("idle", true)
    end

    local cible = self:Cible()
    if IsValid(cible) then

        local voulu = (cible:GetPos() - self:GetPos()):Angle().y
        local a = self:GetAngles()
        a.y = math.ApproachAngle(a.y, voulu, 360 * 0.1)
        self:SetAngles(Angle(0, a.y, 0))
        if CurTime() >= self.ProchainTir then
            self.ProchainTir = CurTime() + (cfg.tir_interval or 2.1)
            self:Jouer("attaque", false)
            if self.SurTir then self.SurTir(self, cible) end
        end
    end
    self:NextThink(CurTime() + 0.1)
    return true
end

