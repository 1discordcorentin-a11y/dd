-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_mode_foudre/cl_init.lua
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
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    self.Aura = CreateParticleSystem(self, "arkaia_8_hantengu_aura_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    if self.Aura then
        self.Aura:StartEmission()
    end

    self.Foot = CreateParticleSystem(owner, "arkaia_foot_add", PATTACH_ABSORIGIN_FOLLOW, 0)
    if self.Foot then
        self.Foot:StartEmission()
    end
end

function ENT:OnRemove()
    if IsValid(self.Aura) then
        self.Aura:StopEmission()
    end
    self.Aura = nil

    if IsValid(self.Foot) then
        self.Foot:StopEmission()
    end
    self.Foot = nil
end

function ENT:Draw()

end

net.Receive("ARK_Raiton_ElectricAura", function()
    local ply = net.ReadEntity()
    local dur = net.ReadFloat() or 0.5

    if not IsValid(ply) then return end

    if IsValid(ply.Ark_Raiton_ElectricAuraPFX) then
        ply.Ark_Raiton_ElectricAuraPFX:StopEmission()
    end
    ply.Ark_Raiton_ElectricAuraPFX = nil

    local p = CreateParticleSystem(ply, "arkaia_3_electric_aura", PATTACH_ABSORIGIN_FOLLOW, 0)
    if not p then return end

    p:StartEmission()
    ply.Ark_Raiton_ElectricAuraPFX = p

    ply:EmitSound("slayn/arkaia/arkaia_raiton/raiton1.wav", 75, 100)

    timer.Simple(dur, function()
        if IsValid(ply) and ply.Ark_Raiton_ElectricAuraPFX == p then
            if IsValid(p) then p:StopEmission() end
            ply.Ark_Raiton_ElectricAuraPFX = nil
        end
    end)
end)

-- FX de dash pilote par net-message (meme pattern que l'aura electrique ci-dessus),
-- remplace l'ancien scan NWBool par frame sur tous les joueurs
net.Receive("ARK_Raiton_DashFX", function()
    local ply = net.ReadEntity()
    local dur = net.ReadFloat() or 0.2

    if not IsValid(ply) then return end

    if IsValid(ply._RaitonDashPFX) then
        ply._RaitonDashPFX:StopEmission()
    end
    ply._RaitonDashPFX = nil

    local p = CreateParticleSystem(ply, "arkaia_14_lightning_dash", PATTACH_POINT_FOLLOW, 0)
    if not p then return end

    p:StartEmission()
    ply._RaitonDashPFX = p

    timer.Simple(dur, function()
        if IsValid(ply) and ply._RaitonDashPFX == p then
            if IsValid(p) then p:StopEmission() end
            ply._RaitonDashPFX = nil
        end
    end)
end)

