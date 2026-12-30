-- oink.industries
-- lua source: addons/ark_boss/lua/entities/ark_boss_bear/cl_init.lua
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
    -- Le HUD (cl_boss_hud.lua) recommence a chercher le boss.
    if ARK_BOSS then ARK_BOSS.PeutExister = true end
    -- Rien à faire ici : c'est un NPC, le moteur avance ses animations des deux
    -- côtés. Les forcer à la main les jouait à double vitesse.
    self.RenderBoundsSet = false
end

function ENT:Draw()
    -- Bornes élargies une fois : le boss est grand et se déplace par SetPos,
    -- sans ça il disparaît au bord de l'écran quand la caméra bouge.
    if not self.RenderBoundsSet then
        local sc = ARK_BOSS.CONFIG.Scale or 1
        self:SetRenderBounds(Vector(-70 * sc, -70 * sc, -20), Vector(70 * sc, 70 * sc, 130 * sc))
        self.RenderBoundsSet = true
    end

    -- Éclairage propre : l'ours est un ents.Create posé après le compile de la
    -- map, donc il échantillonne la lightmap à son origine — en forêt, sous les
    -- arbres, ça donne une silhouette noire. On coupe l'éclairage moteur et on
    -- l'éclaire nous-mêmes, uniformément : il reste lisible partout, de jour
    -- comme de nuit, et il ne mange plus l'ombre du décor.
    render.SuppressEngineLighting(true)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)

    local amb = ARK_BOSS.CONFIG.Render.Ambient
    render.SetModelLighting(BOX_TOP,    amb.top[1],  amb.top[2],  amb.top[3])
    render.SetModelLighting(BOX_BOTTOM, amb.bot[1],  amb.bot[2],  amb.bot[3])
    render.SetModelLighting(BOX_FRONT,  amb.side[1], amb.side[2], amb.side[3])
    render.SetModelLighting(BOX_BACK,   amb.side[1], amb.side[2], amb.side[3])
    render.SetModelLighting(BOX_LEFT,   amb.side[1], amb.side[2], amb.side[3])
    render.SetModelLighting(BOX_RIGHT,  amb.side[1], amb.side[2], amb.side[3])

    self:DrawModel()

    render.SuppressEngineLighting(false)
end

