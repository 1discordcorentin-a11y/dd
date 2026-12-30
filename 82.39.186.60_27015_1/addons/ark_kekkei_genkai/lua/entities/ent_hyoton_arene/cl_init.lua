-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_hyoton_arene/cl_init.lua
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

end

function ENT:Draw()
    self:DrawModel()
end

net.Receive("Hyoton_AreneFinalFX", function()
    local pos = net.ReadVector()
    ParticleEffect("arkaia_4_ice_judgmentcut_sphere_add_2", pos, Angle(0, 0, 0))
end)

