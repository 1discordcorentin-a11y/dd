-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_doton_bullet/cl_init.lua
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

include("shared.lua")

function ENT:Initialize()

    self.Model = ClientsideModel("models/arkaia/slayn/975/doton_bullet_01.mdl", RENDERMODE_TRANSALPHA)
    if IsValid(self.Model) then
        self.Model:SetNoDraw(true)
        self.Model:SetModelScale(self.HitboxScale or 1.0)
    end

    self.ParticleEmitter = ParticleEmitter(self:GetPos())
end

function ENT:Draw()

end

function ENT:Think()

    if IsValid(self.Model) then
        self.Model:SetPos(self:GetPos())
        self.Model:SetAngles(self:GetAngles())
    end
end

function ENT:OnRemove()

    if IsValid(self.Model) then
        self.Model:Remove()
    end

    if self.ParticleEmitter then
        self.ParticleEmitter:Finish()
    end
end

-- Registre par creation/suppression (zero latence pour un projectile
-- rapide, zero FindByClass) : le hook tournait chaque frame meme sans
-- aucune balle en vol.
local _bullets = {}

hook.Add("OnEntityCreated", "DotonBullet_Track", function(ent)
    if ent:GetClass() == "jutsu_doton_bullet" then
        _bullets[ent] = true
    end
end)

hook.Add("EntityRemoved", "DotonBullet_Untrack", function(ent)
    _bullets[ent] = nil
end)

hook.Add("PostDrawOpaqueRenderables", "DotonBullet_DrawModel", function()
    if next(_bullets) == nil then return end
    for ent in pairs(_bullets) do
        if IsValid(ent) and IsValid(ent.Model) then
            ent.Model:DrawModel()
        end
    end
end)

