-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_pluie_de_feu/cl_init.lua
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

if CLIENT then
    local CV_DEBUG = CreateClientConVar("ark_pluie_feu_debug", "0", true, false, "1 = sphère wireframe rayon dégâts Pluie de Feu")

    hook.Add("PostDrawTranslucentRenderables", "ArkPluieFeu_DebugSphere", function()
        local cv = CV_DEBUG   -- 19/12/2026 : l'objet garde, plus cherche par son nom a chaque passage
        if not cv or cv:GetInt() < 1 then return end

        for _, e in ipairs(ents.FindByClass("jutsu_pluie_de_feu")) do
            if not IsValid(e) then continue end
            local r = e:GetNW2Float("ArkPluieFeu_Radius", 0)
            if r < 1 then continue end
            local c = e:GetPos()
            render.DrawWireframeSphere(c, r, 28, 28, Color(255, 120, 40, 200), true)
        end
    end)
end

hook.Add("InitPostEntity", "ArkPluieFeu_PrecacheSmokeSound", function()
    if util and util.PrecacheSound then
        util.PrecacheSound("ark_sound/katon/katon_pluie_feu_smoke.wav")
    end
end)

function ENT:Draw()
    return false
end

function ENT:OnRemove()
    if not ParticleEffectStop then return end
    local anchor = self:GetPos() + Vector(0, 0, 600)
    pcall(function()
        ParticleEffectStop("arkaia_0_shakuton_cloud", anchor)
        ParticleEffectStop("arkaia_0_shakuton_cloud", self:GetPos())
        ParticleEffectStop("arkaia_katon_c_pluie", self)
        ParticleEffectStop("arkaia_katon_c_pluie", anchor)
    end)
end

