-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_eclaireur_fumigene.lua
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

if SERVER then return end

local SND_TELEPORT = "ark_sound/teleport.wav"

net.Receive("ARK_Class_FumigeneActivate", function()
    local oldPos = net.ReadVector()
    local newPos = net.ReadVector()

    local puffPos = oldPos + Vector(0, 0, 10)
    local ok = pcall(function()
        ParticleEffect("arkaia_smoke_jump_2", puffPos, Angle(0, 0, 0), nil)
    end)
    if not ok then
        local effect = EffectData()
        effect:SetOrigin(puffPos)
        util.Effect("GlassImpact", effect)
    end

    sound.Play(SND_TELEPORT, oldPos, 80, 100, 1)
    sound.Play(SND_TELEPORT, newPos, 80, 100, 1)
end)

