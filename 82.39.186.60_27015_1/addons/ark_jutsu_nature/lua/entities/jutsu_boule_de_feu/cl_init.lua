-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_boule_de_feu/cl_init.lua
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
    local fx = self:GetNWString("Ark_KatonFB_FX", "")
    if fx == "" then
        fx = "arkaia_0_katon_fireball_big"
    end
    ParticleEffectAttach(fx, PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Draw()

end

