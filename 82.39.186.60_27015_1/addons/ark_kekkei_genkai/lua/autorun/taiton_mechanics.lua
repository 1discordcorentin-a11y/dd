-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/taiton_mechanics.lua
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

TAITON_KG = "Taiton"
TAITON_COUPURE_MAX = 5

if SERVER then include("ark_sv_blocs/autorun/taiton_mechanics.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/taiton_mechanics.lua, plus envoyee aux joueurs

if SERVER then
    local function bleedDmgForStacks(h)
        if h <= 0 then return 0 end
        return math.max(1, math.floor(2 + h * 2.85 + (h * h) * 0.065))
    end

    hook.Add("Think", "Ark_TaitonBleedDoT", function()
        if CurTime() < (Ark_TaitonBleedNext or 0) then return end
        Ark_TaitonBleedNext = CurTime() + 1
        -- Joueurs, puis mannequins d'entrainement.
        for _, vic in ipairs(ARK_CiblesCombat()) do
            if IsValid(vic) and vic:Alive() then
                local h = vic:GetNWInt("Ark_TaitonHemo", 0)
                if h > 0 then
                    local d = bleedDmgForStacks(h)
                    local att = vic.Ark_TaitonHemoAttacker
                    if CombatDamage and CombatDamage.ApplyJutsu and IsValid(att) and att:IsPlayer() and att:Alive() then
                        CombatDamage:ApplyJutsu(att, vic, d)
                    else
                        local inf = (IsValid(att) and att:IsPlayer()) and att or game.GetWorld()
                        vic:TakeDamage(d, inf, inf)
                    end
                    ParticleEffect("arkaia_swordhit_blood_2", vic:WorldSpaceCenter(), angle_zero, vic)
                    local nh = math.max(0, h - 1)
                    vic:SetNWInt("Ark_TaitonHemo", nh)
                    if nh <= 0 then
                        vic.Ark_TaitonHemoAttacker = nil
                        vic:SetNWEntity("Ark_TaitonHemoMarkOwner", NULL)
                    end
                end
            end
        end
    end)
end

if CLIENT then

    net.Receive("Ark_Taiton_HemoFx", function()
        local e = Entity(net.ReadUInt(16))
        if not IsValid(e) then return end
        ParticleEffect("arkaia_futon_a_explo", e:WorldSpaceCenter(), Angle(0, 0, 0))
    end)
end

