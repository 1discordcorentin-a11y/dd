-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_sacrifice.lua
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

local JID = "sub_sacrifice"

if SERVER then
    util.AddNetworkString("ARK_Sacrifice_CastFX")
    util.AddNetworkString("ARK_Sacrifice_TransferFX")
end

-- ═══════════════════════════════════════════════════════════════════════════
-- SERVER
-- ═══════════════════════════════════════════════════════════════════════════
if SERVER then include("ark_sv_blocs/autorun/sub_sacrifice.lua")(JID) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_sacrifice.lua, plus envoyee aux joueurs

-- ═══════════════════════════════════════════════════════════════════════════
-- CLIENT
-- ═══════════════════════════════════════════════════════════════════════════
if CLIENT then

-- Particule au sol autour du lanceur pendant le cast
net.Receive("ARK_Sacrifice_CastFX", function()
    local caster = net.ReadEntity()
    timer.Simple(0.05, function()
        if not IsValid(caster) then return end
        ParticleEffect("arkaia_heal_01_copy_2", caster:GetPos(), Angle(0, 0, 0))
    end)
end)

-- Sang sur le lanceur + soin sur la cible au moment du transfert
net.Receive("ARK_Sacrifice_TransferFX", function()
    local caster = net.ReadEntity()
    local target = net.ReadEntity()
    timer.Simple(0.05, function()
        if IsValid(caster) then
            ParticleEffect("arkaia_hit_blood_add_new_2", caster:GetPos(), Angle(0, 0, 0))
        end
        if IsValid(target) then
            ParticleEffect("arkaia_heal_zone_kaku_2", target:GetPos(), Angle(0, 0, 0))
        end
    end)
end)

end -- CLIENT

