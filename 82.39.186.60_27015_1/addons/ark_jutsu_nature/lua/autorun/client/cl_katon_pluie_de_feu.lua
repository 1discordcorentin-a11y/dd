-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_katon_pluie_de_feu.lua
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

if not CLIENT then return end

net.Receive("ArkPluieFeu_StopCloudFx", function()
    local anchor = net.ReadVector()
    local ground = net.ReadVector()
    if not ParticleEffectStop then return end
    pcall(function()
        ParticleEffectStop("arkaia_0_shakuton_cloud", anchor)
        ParticleEffectStop("arkaia_0_shakuton_cloud", ground)
    end)
end)

