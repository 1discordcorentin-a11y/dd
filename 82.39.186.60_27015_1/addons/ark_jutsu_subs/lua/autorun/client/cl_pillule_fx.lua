-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_pillule_fx.lua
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

-- Aura visuelle continue pendant l'effet de la Pillule.
-- Active Set 5Hz : NWBool change rarement, EntityNetworkedVarChanged
-- ne fire pas pour SetNW 1.x donc polling.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local AURA          = "arkaia_aura_buff_ramen_2"
local NW_FLAG       = "Ark_PillActive"
local POLL_INTERVAL = 0.2

local activeFX = {}

local function RemoveFX(eidx)
    local fx = activeFX[eidx]
    activeFX[eidx] = nil
    -- L'effet peut devenir NULL (parent retire, respawn...) : IsValid avant destruction
    if IsValid(fx) then
        fx:StopEmissionAndDestroyImmediately()
    end
end

local function CreateFX(ply)
    local eidx = ply:EntIndex()
    if activeFX[eidx] then return end

    local fx = CreateParticleSystem(ply, AURA, PATTACH_ABSORIGIN_FOLLOW, 0)
    if fx then activeFX[eidx] = fx end
end

timer.Create("Ark_Pill_FX_Sweep", POLL_INTERVAL, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then continue end
        local eidx   = ply:EntIndex()
        local active = ply:Alive() and ply:GetNWBool(NW_FLAG, false)

        if active and not activeFX[eidx] then
            CreateFX(ply)
        elseif not active and activeFX[eidx] then
            RemoveFX(eidx)
        end
    end

    for eidx in pairs(activeFX) do
        local ent = Entity(eidx)
        if not IsValid(ent) or not ent:IsPlayer() then
            RemoveFX(eidx)
        end
    end
end)

hook.Add("EntityRemoved", "Ark_Pill_FX_EntityRemoved", function(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    RemoveFX(ent:EntIndex())
end)

