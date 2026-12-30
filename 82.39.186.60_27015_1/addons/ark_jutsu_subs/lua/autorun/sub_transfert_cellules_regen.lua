-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_transfert_cellules_regen.lua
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

local JUTSU_ID   = "sub_transfert_cellules_regen"
local CAST_RANGE = 450

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- ─── SERVER ──────────────────────────────────────────────────────────────────

if SERVER then include("ark_sv_blocs/autorun/sub_transfert_cellules_regen.lua")(JUTSU_ID, CAST_RANGE) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_transfert_cellules_regen.lua, plus envoyee aux joueurs

-- ─── CLIENT ──────────────────────────────────────────────────────────────────

if SERVER then return end

net.Receive("Ark_TC_Effect", function()
    local caster = net.ReadEntity()
    local enable = net.ReadBool()
    if not IsValid(caster) then return end
    if enable then
        ParticleEffectAttach("arkaia_taijutsu_aura_ff_2", PATTACH_ABSORIGIN_FOLLOW, caster, 0)
    else
        -- 19/12 : seulement l'aura posee ci-dessus (un StopParticles() general effacait chez ce client toutes les
        -- auras du lanceur)
        caster:StopParticlesNamed("arkaia_taijutsu_aura_ff_2")
    end
end)

