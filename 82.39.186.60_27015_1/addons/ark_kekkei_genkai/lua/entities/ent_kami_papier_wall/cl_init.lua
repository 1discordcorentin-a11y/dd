-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_kami_papier_wall/cl_init.lua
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

-- Volontairement vide : le cube serveur ne doit pas se voir, mais l'entite doit
-- rester dans le leaf system pour etre interpolee (pas de SetNoDraw).
function ENT:Draw()
end

CreateClientConVar(
    "ark_kami_wall_hitbox_viz",
    "0",
    true,
    true,
    "1 = affiche en permanence la hitbox (rouge) de vos murs Kami tant qu'ils existent."
)

concommand.Add("ark_kami_wall_hitbox_toggle", function()
    local cv = GetConVar("ark_kami_wall_hitbox_viz")
    if not cv then return end
    RunConsoleCommand("ark_kami_wall_hitbox_viz", cv:GetBool() and "0" or "1")
end)

hook.Add("PostDrawOpaqueRenderables", "ArkKamiPapierWallHitboxViz", function()
    local cv = GetConVar("ark_kami_wall_hitbox_viz")
    if not cv or cv:GetInt() == 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    cam.IgnoreZ(true)
    for _, ent in ipairs(ents.FindByClass("ent_kami_papier_wall")) do
        if IsValid(ent) and ent:GetNWEntity("WallOwner") == lp then
            local mn, mx = ent:GetCollisionBounds()
            render.DrawWireframeBox(ent:GetPos(), ent:GetAngles(), mn, mx, Color(255, 40, 40, 220), true)
        end
    end
    cam.IgnoreZ(false)
end)

