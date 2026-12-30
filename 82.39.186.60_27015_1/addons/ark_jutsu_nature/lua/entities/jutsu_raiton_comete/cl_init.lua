-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_raiton_comete/cl_init.lua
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

hook.Add("InitPostEntity", "JutsuRaitonComete_CLPrecache", function()
    if not game.PrecacheParticleSystem then return end
    for _, name in ipairs(ARK_JUTSU_RAITON_COMETE_PFX or {}) do
        game.PrecacheParticleSystem(name)
    end
    game.PrecacheParticleSystem("arkaia_electricite_sol2_2")
    game.PrecacheParticleSystem("arkaia_electricite_cercle_2")
end)

function ENT:Initialize()
    for _, name in ipairs(ARK_JUTSU_RAITON_COMETE_PFX or {}) do
        ParticleEffectAttach(name, PATTACH_ABSORIGIN_FOLLOW, self, 0)
    end
end

function ENT:OnRemove()
    if not ParticleEffectStop then return end
    for _, name in ipairs(ARK_JUTSU_RAITON_COMETE_PFX or {}) do
        pcall(function()
            ParticleEffectStop(name, self)
        end)
    end
end

function ENT:Draw()

end

