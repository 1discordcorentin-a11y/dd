-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/hoshigaki_prison_requin.lua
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

AddCSLuaFile()

if SERVER then include("ark_sv_blocs/autorun/hoshigaki_prison_requin.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/hoshigaki_prison_requin.lua, plus envoyee aux joueurs

if CLIENT then
    local matWaterWarp = Material("slayn/arkaia/arkaia_effects/water_warp01")
    local prisonParticles = {}

    net.Receive("Ark_HoshigakiPrison_Particle", function()
        local owner = net.ReadEntity()
        local active = net.ReadBool()

        if not active then

            for ply, particle in pairs(prisonParticles) do
                if IsValid(particle) then
                    particle:StopEmission()
                end
            end
            prisonParticles = {}
        end
    end)

    local prisonInZonePlayers = {}

    ARK_FxScan = ARK_FxScan or {}
    ARK_FxScan._pending = ARK_FxScan._pending or {}
    local function regBool(nw, set, onAdd, onRemove)
        if ARK_FxScan.RegisterBool then
            ARK_FxScan.RegisterBool(nw, set, onAdd, onRemove)
        else
            ARK_FxScan._pending[#ARK_FxScan._pending + 1] = { nw = nw, set = set, onAdd = onAdd, onRemove = onRemove }
        end
    end

    regBool("HoshigakiPrison_InZone", prisonInZonePlayers,
        function(ply)
            if prisonParticles[ply] then return end
            local clan = ply:GetNWString("CharacterClan", "")
            local particleName = (clan == "Hoshigaki") and "arkaia_water_bone_waterred" or "arkaia_water_bone_water"
            prisonParticles[ply] = CreateParticleSystem(ply, particleName, PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
        end,
        function(ply)
            local p = prisonParticles[ply]
            if p and IsValid(p) then p:StopEmission() end
            prisonParticles[ply] = nil
        end
    )

    -- table reutilisee (zero alloc par frame)
    local prisonHoshigakiColorTab = {
        ["$pp_colour_addr"] = 0,
        ["$pp_colour_addg"] = 0.01,
        ["$pp_colour_addb"] = 0.22,
        ["$pp_colour_brightness"] = -0.18,
        ["$pp_colour_contrast"] = 1.05,
        ["$pp_colour_inv"] = 0,
        ["$pp_colour_colour"] = 0.62,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0.01,
        ["$pp_colour_mulb"] = 0.22
    }

    -- table reutilisee (zero alloc par frame)
    local prisonVictimColorTab = {
        ["$pp_colour_addr"] = 0,
        ["$pp_colour_addg"] = 0.01,
        ["$pp_colour_addb"] = 0.22,
        ["$pp_colour_inv"] = 0,
        ["$pp_colour_brightness"] = -0.18,
        ["$pp_colour_contrast"] = 1.05,
        ["$pp_colour_colour"] = 0.62,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0.01,
        ["$pp_colour_mulb"] = 0.22
    }

    hook.Add("RenderScreenspaceEffects", "ARK_HoshigakiPrison_WaterEffect", function()
        if not LocalPlayer():GetNWBool("HoshigakiPrison_InZone", false) then return end

        local time = CurTime()
        local clan = LocalPlayer():GetNWString("CharacterClan", "")

        if clan == "Hoshigaki" then

            matWaterWarp:SetFloat("$refractamount", 0.04 + math.sin(time * 0.7) * 0.006)
            DrawMaterialOverlay("slayn/arkaia/arkaia_effects/water_warp01", 0.04)

            DrawColorModify(prisonHoshigakiColorTab)
            return
        end

        matWaterWarp:SetFloat("$refractamount", 0.10 + math.sin(time * 0.7) * 0.018)
        DrawMaterialOverlay("slayn/arkaia/arkaia_effects/water_warp01", 0.14)

        DrawColorModify(prisonVictimColorTab)

        render.UpdateScreenEffectTexture()
        DrawBloom(0.08, 0.55, 8, 8, 1, 1, 0.03, 0.09, 0.28)
    end)

    hook.Add("PlayerFootstep", "ARK_HoshigakiPrison_Footstep", function(ply)
        if not ply:IsPlayer() then return end
        if not ply:Alive() then return end
        if not ply:GetNWBool("HoshigakiPrison_InZone", false) then return end
        return true
    end)
end

