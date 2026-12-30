-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_repulsion_du_ciel/cl_init.lua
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

include("entities/jutsu_repulsion_du_ciel/shared.lua")

local effectDuration = 1.5
local SOUND_RADIUS = 1200

function ENT:Initialize()
    local lp = LocalPlayer()

    timer.Simple(0.1, function()
        if not IsValid(self) then return end
        local caster = self:GetNWEntity("Caster")
        local dist = lp:GetPos():Distance(self:GetPos())

        if lp == caster or dist < SOUND_RADIUS then
            self:EmitSound("slayn/arkaia/arkaia_hamza/pain_shinra.wav", 100, 100, 1, CHAN_AUTO)
        end
    end)

    timer.Simple(1.5, function()
        if not IsValid(self) then return end

        local caster = self:GetNWEntity("Caster")
        local dist = lp:GetPos():Distance(self:GetPos())

        if lp == caster or dist < SOUND_RADIUS then
            self:EmitSound("slayn/arkaia/arkaia_hamza/explosion_shinra.wav", 140, 100, 1, CHAN_AUTO)
        end

        self.EffectEndTime = CurTime() + effectDuration
    end)
end

hook.Remove( "PostDrawTranslucentRenderables", "Ark_Repulsion_SoundZone" )

local color_tab = {
    ["$pp_colour_inv"] = 0,
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1.1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0,
}

-- Gate timestamp : le FindByClass (table neuve par frame) ne tourne que
-- pendant qu'un effet est potentiellement actif (fenetre posee a la
-- reception reseau / au spawn de l'entite via EffectEndTime).
local _bwNextScan = 0
local _bwActiveEnt = NULL

-- 21/11 (FPS du convoi) : registre des repulsions au lieu de FindByClass 10 fois par seconde, qui parcourait les
-- ~4 000 entites du client chez tous les joueurs, technique ou pas (0,27 ms par image). Meme recherche, memes entites.
local _repulsions = {}
hook.Add("OnEntityCreated", "Ark_Jutsu_BW_FX_Registre", function(ent)
    if IsValid(ent) and ent:GetClass() == "jutsu_repulsion_du_ciel" then _repulsions[ent] = true end
end)
hook.Add("EntityRemoved", "Ark_Jutsu_BW_FX_Registre", function(ent) _repulsions[ent] = nil end)
for _, ent in ipairs(ents.FindByClass("jutsu_repulsion_du_ciel")) do _repulsions[ent] = true end

hook.Add("RenderScreenspaceEffects", "Ark_Jutsu_BW_FX", function()
    if not next(_repulsions) then return end
    local lp = LocalPlayer()

    local activeEnt = _bwActiveEnt
    if not (IsValid(activeEnt) and activeEnt.EffectEndTime and CurTime() < activeEnt.EffectEndTime) then
        activeEnt = nil
        if CurTime() >= _bwNextScan then
            _bwNextScan = CurTime() + 0.1
            for ent in pairs(_repulsions) do
                if ent.EffectEndTime and CurTime() < ent.EffectEndTime then
                    activeEnt = ent
                    break
                end
            end
            _bwActiveEnt = activeEnt or NULL
        end
    end

    if not IsValid(activeEnt) then return end

    local caster = activeEnt:GetNWEntity("Caster")
    local dist = lp:GetPos():Distance(activeEnt:GetPos())

    if lp ~= caster and dist > SOUND_RADIUS then return end

    local timeLeft = activeEnt.EffectEndTime - CurTime()
    local factor = math.Clamp(timeLeft / effectDuration, 0, 1)

    local colorFactor = 1
    if factor < 0.3 then
        colorFactor = 1 - (factor / 0.3)
    else
        colorFactor = 0
    end

    color_tab["$pp_colour_colour"] = colorFactor
    color_tab["$pp_colour_contrast"] = 1 + (0.2 * factor)

    DrawColorModify(color_tab)

    if factor > 0.5 then
        DrawBloom(
            0.5 * factor,
            1.5 * factor,
            8 * factor,
            8 * factor,
            2,
            1 * factor,
            1,
            1,
            1
        )
    end
end)

function ENT:Draw()
end

