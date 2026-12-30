-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_susano_parfait_aura.lua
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

--
-- Auras du Susanoo Parfait — posées CÔTÉ CLIENT, et c'est tout l'intérêt.
--
-- Elles étaient des entités serveur parentées au colosse. Chaque entité
-- réseau interpole sa position de son côté : le colosse et ses auras
-- n'arrivaient donc jamais tout à fait au même endroit, et l'écart se voyait
-- dès qu'on volait ou qu'on virait — les effets sortaient du corps.
--
-- Une ancre clientside parentée suit la position de RENDU de son parent, la
-- même image, sans réseau ni interpolation. Plus de décalage possible, quelle
-- que soit la vitesse.

if not CLIENT then return end

local AURA_CORE = "arkaia_bone_pink_susano"        -- au cœur du corps
local AURA_BONE = "arkaia_susanoo_aura_blue_add2"  -- réparti sur l'ossature

local BODY_REF = 520   -- hauteur de référence à l'échelle 1

-- Hauteurs en FRACTION de la taille : elles restent justes si l'échelle
-- change. Bassin, torse, épaules pour l'ossature ; centre pour le cœur.
local POINTS = {
    { fx = AURA_CORE, h = 0.55 },
    { fx = AURA_BONE, h = 0.34 },
    { fx = AURA_BONE, h = 0.58 },
    { fx = AURA_BONE, h = 0.80 },
}

local ANCHOR_MDL = "models/error.mdl"

local live = {}   -- entité colosse -> liste d'ancres

local function Scale()
    local cv = GetConVar("ark_susano_parfait_scale")
    return cv and cv:GetFloat() or 1.6
end

local function Detach(ent)
    local anchors = live[ent]
    if not anchors then return end
    for _, a in ipairs(anchors) do
        if IsValid(a) then a:Remove() end
    end
    live[ent] = nil
end

local function Attach(ent)
    Detach(ent)
    if not IsValid(ent) then return end

    local h = BODY_REF * Scale()
    local anchors = {}

    for _, p in ipairs(POINTS) do
        local a = ClientsideModel(ANCHOR_MDL, RENDERGROUP_OPAQUE)
        if IsValid(a) then
            -- Rendu vide plutôt que SetNoDraw : l'ancre reste dans la liste
            -- de rendu, donc sa transformée suit le colosse image par image.
            -- Un NoDraw l'en sort et la particule se fige sur la pose de
            -- départ — exactement le défaut qu'on corrige ici.
            a.RenderOverride = function() end
            a:SetParent(ent)
            a:SetLocalPos(Vector(0, 0, p.h * h))
            a:SetLocalAngles(angle_zero)
            ParticleEffectAttach(p.fx, PATTACH_ABSORIGIN_FOLLOW, a, 0)
            anchors[#anchors + 1] = a
        end
    end

    live[ent] = anchors
end

-- Relevé à 5 Hz : un colosse apparaît ou disparaît, ce n'est pas une
-- information qu'il faut chercher à chaque image.
timer.Create("ArkSPAura_Scan", 0.2, 0, function()
    local seen = {}

    for _, e in ipairs(ents.FindByClass("ark_susano_parfait")) do
        if IsValid(e) then
            seen[e] = true
            if not live[e] then Attach(e) end
        end
    end

    for e in pairs(live) do
        if not seen[e] or not IsValid(e) then Detach(e) end
    end
end)

hook.Add("EntityRemoved", "ArkSPAura_Cleanup", function(ent)
    if live[ent] then Detach(ent) end
end)

