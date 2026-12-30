-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/faim/cl_faim.lua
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

if CLIENT then
    local hunger = 100
    local hungerTimer = "Ark_HungerLowSound"
    local lowHungerSoundPath = "ark_faim.mp3"

    net.Receive("Ark_UpdateHunger", function()
        hunger = net.ReadInt(10)

        if hunger <= 15 then
            if not timer.Exists(hungerTimer) then
                timer.Create(hungerTimer, 8, 0, function()
                    if not Ark_MedicalDependent or not Ark_MedicalDependent() then surface.PlaySound(lowHungerSoundPath) end
                end)
            end
        else
            if timer.Exists(hungerTimer) then
                timer.Remove(hungerTimer)
            end
        end
    end)

    function Ark_GetHunger()
        local reserve=Ark_MedicalReserve and Ark_MedicalReserve()
        return reserve or hunger
    end

    hook.Add("PlayerDisconnected", "Ark_StopHungerSoundOnDisconnect", function()
        if timer.Exists(hungerTimer) then timer.Remove(hungerTimer) end
    end)
end

