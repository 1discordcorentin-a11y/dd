-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/bakuton_argile.lua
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

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("Bakuton_ArgileExplo")
end

local JUTSU_ID = "bakuton_argile"
local KG_NAME  = "Bakuton"

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if SERVER then include("ark_sv_blocs/autorun/bakuton_argile.lua")(JUTSU_ID, KG_NAME) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/bakuton_argile.lua, plus envoyee aux joueurs

if CLIENT then
    local fxIntensity = 0
    local fxActive = false

    net.Receive("Bakuton_ArgileExplo", function()
        local pos   = net.ReadVector()
        local count = net.ReadInt(8)
        local radius = math.max(0, net.ReadFloat() or 0)

        for i = 1, count do
            local offset = Vector(
                math.random(-300, 300),
                math.random(-300, 300),
                0
            )
            local partPos = pos + offset

            -- Pilier pose par ARK_PARTICULES : il compte dans le budget de
            -- particules du client (800/s sans fin, sprites x40 : ~600 vivantes
            -- chacun, jusqu'a 10 piliers). 5 s puis destruction immediate
            -- (traine 0), comme l'ancien porteur qu'on retirait a 5 s.
            if ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
                ARK_PARTICULES.PoserLocal("arkaia_explo_pillier_2", partPos, angle_zero, 5, { traine = 0 })
            end
        end

        local fxRange = (radius > 0) and (radius * 3) or 4000
        if LocalPlayer():GetPos():Distance(pos) <= fxRange then
            fxIntensity = 1.0
            fxActive = true

            if ArkEA_TriggerBwImpactFrame then
                local frames = tonumber(ARK_EA_TIMECODE_BW_FRAMES) or 12
                ArkEA_TriggerBwImpactFrame(frames)
            end
        end
    end)

    -- table reutilisee (zero alloc par frame)
    local argileColorTab = {
        [ "$pp_colour_addr" ] = 0,
        [ "$pp_colour_addg" ] = 0,
        [ "$pp_colour_addb" ] = 0,
        [ "$pp_colour_brightness" ] = 0,
        [ "$pp_colour_contrast" ] = 1,
        [ "$pp_colour_colour" ] = 1,
        [ "$pp_colour_mulr" ] = 0,
        [ "$pp_colour_mulg" ] = 0,
        [ "$pp_colour_mulb" ] = 0
    }

    hook.Add("RenderScreenspaceEffects", "BakutonArgileSobel", function()
        if fxActive then
            if fxIntensity > 0 then

                argileColorTab[ "$pp_colour_brightness" ] = -0.05 * fxIntensity
                argileColorTab[ "$pp_colour_contrast" ] = 1 + (0.8 * fxIntensity)
                argileColorTab[ "$pp_colour_colour" ] = math.Clamp(1 - fxIntensity, 0, 1)
                DrawColorModify(argileColorTab)

                local sobelThresh = Lerp(fxIntensity, 1.2, 0.2)
                DrawSobel(sobelThresh)

                fxIntensity = fxIntensity - FrameTime() * 0.3
            else
                fxIntensity = 0
                fxActive = false
            end
        end
    end)
end

