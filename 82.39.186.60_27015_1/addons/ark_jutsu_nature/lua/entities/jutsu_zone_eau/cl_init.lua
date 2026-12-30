-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_zone_eau/cl_init.lua
﻿-- ───────────────────────────────────────────────────────────────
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
    self:SetRenderBounds(Vector(-2000,-2000,-2000), Vector(2000,2000,2000))
end

function ENT:DrawTranslucent()
    self:DrawModel()
end

function ENT:Draw() end

-- Ce hook est GLOBAL : les fichiers lua/entities/*/cl_init.lua sont charges au
-- demarrage sur tous les clients, donc il tourne en permanence, meme sans zone
-- d'eau spawnee, pour chaque joueur du PVS a chaque frame.
--
-- Il verrouille la sequence tant que le flag reseau est vrai. C'est le dernier
-- rempart : si le flag reste collé a true chez CE client (et lui seul), le
-- joueur observe reste fige dans l'anim de nage indefiniment. On ne fait donc
-- plus confiance au seul flag — les gardes locaux ci-dessous n'ont besoin
-- d'aucun reseau pour relacher.
local swimSeqByModel = {}

hook.Add("UpdateAnimation", "WaterZone_SwimAnim", function(ply)
    if not ply:GetNWBool("ARK_IsSwimming", false) then return end

    -- Preuve locale, sans reseau : un mort ne nage pas. Couvre le cas ou le
    -- serveur a rate l'envoi du false a la mort, et rend le blocage impossible
    -- a rendre permanent (le joueur respawn tot ou tard).
    if not ply:Alive() then return end

    -- Cache par modele : LookupSequence(string) etait fait par joueur en nage et
    -- par frame. Clef = modele, donc une metamorphose recalcule.
    --
    -- Cache par modele (le LookupSequence(string) etait refait par joueur en
    -- nage et par frame), avec les DEUX moities du pattern de sh_movement_anims :
    -- ecriture verifiee par GetSequenceName — pendant le chargement d'un modele
    -- LookupSequence peut renvoyer un ID positif mais FAUX — et echecs mis en
    -- cache avec une expiration, jamais en dur.
    local mdl = ply:GetModel()
    local seq = swimSeqByModel[mdl]

    -- Un ECHEC se cache avec une date d'expiration, jamais en dur : pendant la
    -- fenetre de chargement d'un modele, LookupSequence peut echouer alors que
    -- la sequence existe. Un -1 definitif blacklisterait le modele pour toute la
    -- session de ce client — soit exactement le symptome qu'on corrige.
    if istable(seq) then
        if CurTime() >= seq.t then seq = nil else seq = -1 end
    end

    if seq == nil then
        seq = ply:LookupSequence("swimming_all") or -1
        if seq >= 0 and string.lower(ply:GetSequenceName(seq) or "") == "swimming_all" then
            swimSeqByModel[mdl] = seq
        else
            swimSeqByModel[mdl] = { t = CurTime() + 5 }
            seq = -1
        end
    end
    if seq >= 0 then
        ply:SetSequence(seq)
    end
end)

local WATER_ZONES = {}

local function IsLocalInside(ent)
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local effRadius = ent:OBBMaxs().x * 0.93
    local center    = lp:GetPos() + Vector(0, 0, 36)
    return center:DistToSqr(ent:GetPos()) <= effRadius * effRadius
end

-- table reutilisee (zero alloc par frame)
local waterZoneColorTab = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0.07,
    ["$pp_colour_brightness"] = -0.04,
    ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 0.65,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0,
}

hook.Add("RenderScreenspaceEffects", "WaterZone_Underwater", function()
    for ent, _ in pairs(WATER_ZONES) do
        if not IsValid(ent) then
            WATER_ZONES[ent] = nil
            continue
        end
        if IsLocalInside(ent) then
            DrawColorModify(waterZoneColorTab)
            return
        end
    end
end)

function ENT:OnRemove()
    WATER_ZONES[self] = nil
end

local _init = ENT.Initialize
function ENT:Initialize()
    _init(self)
    WATER_ZONES[self] = true
end

