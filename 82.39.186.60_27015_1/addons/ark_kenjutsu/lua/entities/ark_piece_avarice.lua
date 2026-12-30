-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ark_piece_avarice.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
-- UNE PIECE D'AVARICE JETEE (clic droit de la piece, kenjutsu/piece/sv_piece.lua) : elle vole, rebondit en tintant,
-- reste au sol `jete_duree` secondes. La cible visee l'attrape au vol ; n'importe qui la ramasse avec E. Ne traverse
-- pas les joueurs mais ne les bloque pas (groupe des armes au sol). Purement RP.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pièce d'Avarice"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.ArkNonInterceptable = true          -- une piece lancee n'est pas une attaque : aucune parade ne l'arrete

local function P() return ARK_PIECE end

if SERVER then
    function ENT:Initialize()
        local p = P()
        self:SetModel(p and p.MODELE or "models/slayn/arkaia/arkaia_piece_avarice/arkaia_piece_avarice.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetMaterial("metal")
            phys:Wake()
        end
        self.ArkNe = CurTime()
        self.ArkFin = CurTime() + (p and p.Num("jete_duree") or 90)
        self:NextThink(CurTime())
    end

    function ENT:PhysicsCollide(data)
        local p = P()
        if not p or data.Speed < 30 or CurTime() < (self.ArkSonT or 0) then return end
        self.ArkSonT = CurTime() + 0.07
        local s = p.SONS.rebond
        self:EmitSound(s[math.random(#s)], 62, math.random(150, 190), math.Clamp(data.Speed / 320, 0.15, 0.8))
    end

    function ENT:Think()
        local now = CurTime()
        if now > (self.ArkFin or 0) then
            self:Remove()
            return
        end
        -- la cible visee l'attrape au vol (les deux premieres secondes)
        local c, p = self.ArkCible, P()
        if p and IsValid(c) and now < (self.ArkNe or 0) + 2 then
            if c:Alive() then
                local r = p.Num("attrape_rayon")
                if c:WorldSpaceCenter():DistToSqr(self:GetPos()) < r * r then
                    p.Empocher(c, self, true)
                    return
                end
            end
            self:NextThink(now)
            return true
        end
        self:NextThink(now + 0.5)
        return true
    end

    function ENT:Use(act)
        local p = P()
        if not p or not IsValid(act) or not act:IsPlayer() or not act:Alive() then return end
        local r = p.Num("ramasser_portee")
        if act:EyePos():DistToSqr(self:GetPos()) > r * r then return end
        p.Empocher(act, self, false)
    end
else
    function ENT:Draw()
        self:DrawModel()
    end
end

