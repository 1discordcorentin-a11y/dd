-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_eclaireur_frappe_eclair.lua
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

if SERVER then return end

net.Receive("ARK_Class_FrappeEclairActivate", function()
    local ply = net.ReadEntity()
    local startPos = net.ReadVector()
    local endPos = net.ReadVector()

    if not IsValid(ply) then return end

    ParticleEffect("arkaia_20_forward_dash_main", startPos, Angle(0, 0, 0))

    timer.Simple(0.05, function()
        if IsValid(ply) then
            ParticleEffect("arkaia_20_forward_dash_main", endPos, Angle(0, 0, 0))
        end
    end)

    local direction = (endPos - startPos):GetNormalized()
    local distance = startPos:Distance(endPos)
    local steps = math.min(10, math.floor(distance / 50))

    for i = 1, steps do
        local t = i / steps
        local pos = LerpVector(t, startPos, endPos)

        timer.Simple(t * 0.1, function()
            local ed = EffectData()
            ed:SetOrigin(pos)
            ed:SetScale(0.5)
            util.Effect("ManhackSparks", ed)
        end)
    end

    sound.Play("weapons/physcannon/energy_sing_flyby2.wav", startPos, 80, 150)
    sound.Play("weapons/physcannon/energy_sing_flyby2.wav", endPos, 80, 150)

    if ply == LocalPlayer() then
        local tab = {
            ["$pp_colour_addr"] = 0.3,
            ["$pp_colour_addg"] = 0.3,
            ["$pp_colour_addb"] = 0.3,
            ["$pp_colour_brightness"] = 0.2,
            ["$pp_colour_contrast"] = 1.2,
            ["$pp_colour_colour"] = 1,
            ["$pp_colour_mulr"] = 0,
            ["$pp_colour_mulg"] = 0,
            ["$pp_colour_mulb"] = 0
        }

        hook.Add("RenderScreenspaceEffects", "ARK_FrappeEclair_Flash", function()
            DrawColorModify(tab)
        end)

        timer.Simple(0.15, function()
            hook.Remove("RenderScreenspaceEffects", "ARK_FrappeEclair_Flash")
        end)
    end
end)

