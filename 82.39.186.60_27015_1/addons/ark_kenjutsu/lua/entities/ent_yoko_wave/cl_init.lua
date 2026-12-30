-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ent_yoko_wave/cl_init.lua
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

local matWave = Material("sprites/heatwave")
local matGlow = Material("slayn/arkaia/arkaia_sprites/glow04_2")

function ENT:Initialize()
    self:SetRenderBounds(Vector(-150, -150, -50), Vector(150, 150, 80))
end

-- Volontairement vide : l'entite doit rester dans le leaf system pour etre
-- interpolee ; sous EF_NODRAW ce Draw ne tournait jamais, les sprites
-- n'ont donc jamais ete visibles en prod (seule la particule serveur l'est).
function ENT:Draw()
end

-- Ancien corps du Draw, jamais execute sous EF_NODRAW : conserve inactif
-- pour reference, ne pas rebrancher sans validation visuelle.
function ENT:_DrawDormant()
    render.SetMaterial(matWave)
    render.DrawSprite(self:GetPos() + Vector(0, 0, 10), 220, 220, Color(20, 0, 30, 220))

    render.SetMaterial(matGlow)
    render.DrawSprite(self:GetPos() + Vector(0, 0, 10), 320, 320, Color(80, 0, 120, 140))
end

