-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/autorun/client/cl_tai_movement_lock.lua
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

if not CLIENT then return end

hook.Add("StartCommand", "ARK_Taijutsu_BlockMovement", function(ply, cmd)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end

    if ply:GetNWBool("Ark_TaijutsuLocked", false) then

        cmd:ClearMovement()

        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)

        cmd:RemoveKey(IN_JUMP)
    end
end)

