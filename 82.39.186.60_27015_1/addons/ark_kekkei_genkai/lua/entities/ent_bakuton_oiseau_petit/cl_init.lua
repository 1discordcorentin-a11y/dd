-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_bakuton_oiseau_petit/cl_init.lua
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
function ENT:Draw() self:DrawModel() end
net.Receive("Bakuton_OiseauExplo", function()
    local pos = net.ReadVector()
    ParticleEffect("arkaia_a_explo_dragon", pos, Angle(0, 0, 0))
end)

