-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_bakuton_oiseau_grand/cl_init.lua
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
net.Receive("Bakuton_VolExplo", function()
    local pos = net.ReadVector()

    -- Par ARK_PARTICULES : les deux gerbes comptent dans le budget de
    -- particules du client (sh_particules_monde.lua). Emetteurs finis (1 s) :
    -- elles vont au bout, comme avant.
    if ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
        ARK_PARTICULES.PoserLocal("arkaia_ayatsuri_explo_01_2", pos, angle_zero, 1)
        ARK_PARTICULES.PoserLocal("arkaia_ayatsuri_explo_01_2", pos + Vector(0, 0, -30), angle_zero, 1)
    else
        ParticleEffect("arkaia_ayatsuri_explo_01_2", pos, Angle(0, 0, 0))
        ParticleEffect("arkaia_ayatsuri_explo_01_2", pos + Vector(0, 0, -30), Angle(0, 0, 0))
    end
end)

