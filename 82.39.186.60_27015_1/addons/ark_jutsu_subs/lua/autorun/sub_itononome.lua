-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_itononome.lua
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

local JUTSU_ID  = "sub_itononome"
local COFFIN_HP = 1000  -- HP du cercueil (variable d'équilibrage)
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if SERVER then
    util.AddNetworkString("ARK_Itononome_BaroudFX")
end
-- Précache géré globalement par ark_particules/particles_init.lua

-- ═══════════════════════════════════════════════════════════════════════════
-- SERVER
-- ═══════════════════════════════════════════════════════════════════════════
if SERVER then include("ark_sv_blocs/autorun/sub_itononome.lua")(JUTSU_ID, COFFIN_HP) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_itononome.lua, plus envoyee aux joueurs

-- ═══════════════════════════════════════════════════════════════════════════
-- CLIENT
-- ═══════════════════════════════════════════════════════════════════════════
if CLIENT then

-- Baroud d'Honneur : aura izox sur le joueur pendant les 90s
net.Receive("ARK_Itononome_BaroudFX", function()
    local ply = net.ReadEntity()
    timer.Simple(0.1, function()
        if IsValid(ply) then
            ParticleEffectAttach("arkaia_taijutsu_aura_saiyan_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)
        end
    end)
end)

end -- CLIENT

