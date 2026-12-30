-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/jutsu_yoton_boule/cl_init.lua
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

local function KillYotonTrail(ent)
    if not IsValid(ent) then return end
    local p = ent.ArkYotonTrail
    if IsValid(p) then
        if p.StopEmissionAndDestroyImmediately then
            p:StopEmissionAndDestroyImmediately()
        elseif p.StopEmission then
            p:StopEmission(true, true)
        end
        ent.ArkYotonTrail = nil
    end
    if ent.StopParticles then ent:StopParticles() end
end

function ENT:ArkYoton_KillTrail()
    KillYotonTrail(self)
end

net.Receive("Ark_YotonBoule_StopFX", function()
    local id = net.ReadUInt(16)
    timer.Simple(0, function()
        local e = Entity(id)
        if IsValid(e) and e:GetClass() == "jutsu_yoton_boule" then
            KillYotonTrail(e)
        end
    end)
end)

function ENT:Initialize()
    PrecacheParticleSystem("arkaia_explosion_shockwave_3_2")
    timer.Simple(0.05, function()
        if not IsValid(self) then return end
        KillYotonTrail(self)
        self.ArkYotonTrail = CreateParticleSystem(self, "arkaia_explosion_shockwave_3_2", PATTACH_ABSORIGIN_FOLLOW, 0)
    end)
    timer.Simple(4, function()
        if IsValid(self) then KillYotonTrail(self) end
    end)
end

function ENT:Draw()

end

function ENT:OnRemove()
    KillYotonTrail(self)
end

