-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/sh_anim.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Forces spéciales : posture à genoux à l'arrivée en formation (partagé : serveur et clients animent pareil).
local P = ARK_FS

-- première séquence trouvée sur le modèle du joueur
P.SequencesGenoux = P.SequencesGenoux or { "arkaia_wos_bs_shared_kneeling", "arkaia_samourai_idle_kneel",
    "toshi_arkaia_idle_kneel", "pose_ducking_01" }

local cache = {}
local function sequenceGenoux(ply)
    local m = ply:GetModel() or ""
    local s = cache[m]
    if s == nil then
        s = false
        for _, nom in ipairs(P.SequencesGenoux) do
            local x = ply:LookupSequence(nom)
            if x and x > 0 then s = x break end
        end
        cache[m] = s
    end
    return s or nil
end

hook.Add("CalcMainActivity", "ArkFS_Genoux", function(ply, vel)
    if ply:GetNW2Float("ArkFS_AGenoux", 0) <= CurTime() or vel:Length2DSqr() > 400 then return end
    local s = sequenceGenoux(ply)
    if s then return ACT_MP_STAND_IDLE, s end
end)

