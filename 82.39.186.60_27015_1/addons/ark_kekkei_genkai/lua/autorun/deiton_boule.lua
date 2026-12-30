-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/deiton_boule.lua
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

local JUTSU_ID = "deiton_boule"
local KG_NAME  = "Deiton"

if SERVER then

    util.AddNetworkString("Ark.Deiton.Crachat.Splash")

    ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
    ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
        if not IsValid(ply) then return end

        local lvl = ARK_GetJutsuLevel(ply, JUTSU_ID) or 1
        local cfg = ARK_KG_SV.GetJutsuConfig(KG_NAME, JUTSU_ID, lvl)
        if not cfg then return end

        if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JUTSU_ID) then
            return
        end

        if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
        if ARK_SetJutsuCooldown then ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown) end

        ply:SetNWBool("IsMudrasActive", true)
        ply.Ark_CombatFrozen = true
        local mudraDur = 1.8
        if ARK_ANIM and ARK_ANIM.Play then
            mudraDur = ARK_ANIM:Play(ply, "ark_jutsus_mudras") or 1.8
        end
        ply:EmitSound("ark_sound/ark_fast_mudras.wav", 75, 100, 1, CHAN_AUTO)

        timer.Simple(mudraDur, function()
            if not IsValid(ply) then return end
            ply:SetNWBool("IsMudrasActive", false)
            ply.Ark_CombatFrozen = false
            if ARK_MudrasCoupees and ARK_MudrasCoupees(ply) then return end

            if ARK_ANIM and ARK_ANIM.Play then
                ARK_ANIM:Play(ply, "ark_deiton_crachat")
            end

            ply:EmitSound("slayn/arkaia/arkaia_deiton_spell01/deiton_start.wav", 80, 100, 1, CHAN_AUTO)

            local ent = ents.Create("ent_deiton_boule")
            if IsValid(ent) then
                ent:SetPos(ply:GetShootPos() + ply:GetAimVector() * 50)
                ent:SetAngles(ply:GetAimVector():Angle())
                ent:SetOwner(ply)
                ent.Damage       = cfg.damage       or 113
                ent.Radius       = cfg.radius       or 200
                ent.Slow         = cfg.slow         or 0.9
                ent.SlowDuration = cfg.slow_duration or 3
                ent.TimeBoue     = cfg.time_boue    or 5
                ent:Spawn()
                ent:Activate()
            end
        end)
    end

end

if CLIENT then

    local iLerp = 0
    local iCooldownSplash = 0
    local iStartTime = 0

    net.Receive("Ark.Deiton.Crachat.Splash", function()
        iLerp = 0
        iCooldownSplash = CurTime() + net.ReadUInt(5)
        iStartTime = CurTime()
    end)

    local matSplash = Material("splash_deiton.png", "smooth")

    hook.Add("HUDPaint", "Ark.Deiton.Crachat.Splash", function()
        -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
        if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
        local iCurTime = CurTime()
        local iLet = iCurTime - iStartTime

        iLerp = Lerp(FrameTime() * 5, iLerp, ((iCooldownSplash - iCurTime) > 0) and 1 or 0)

        if iLerp < 0.01 then return end

        local w = ScrW() * 0.7
        local h = ScrH() * 0.7

        surface.SetDrawColor(255, 255, 255, 255 * iLerp)
        surface.SetMaterial(matSplash)
        surface.DrawTexturedRectRotated(ScrW() / 2, ScrH() / 2 + iLet * 100, w * iLerp, h * iLerp, 0)
    end)

end

