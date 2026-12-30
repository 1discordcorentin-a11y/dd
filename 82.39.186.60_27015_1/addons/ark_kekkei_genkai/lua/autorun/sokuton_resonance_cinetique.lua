-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sokuton_resonance_cinetique.lua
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

local JUTSU_ID = "sokuton_5"
local KG_NAME = "Sokuton"

local BASE_DASH_CD = 10

local PUNCH_ANIM = "ark_sokuton_cinetic_release"
local PUNCH_IMPACT_T = 0.65
local PUNCH_CUT_T = 1.43
local PARTICLE_IMPACT_FRONT = "arkaia_1_foot_impact"
local PARTICLE_IMPACT_CASTER = {
    "arkaia_1_rockdome_around_impact_add_3_copy",
    "arkaia_explosion_wave_little_mokuton_2",
    "arkaia_explosion_wave_little_2",
}

local SOKUTON5_SND_ULTIMATE = "ark_sound/sokuton_ultimate.wav"
local SOKUTON5_SND_FINAL = "ark_sound/sokuton_finalpunch.wav"

local function sokuton5StopUltimate(ply)
    if IsValid(ply) then ply:StopSound(SOKUTON5_SND_ULTIMATE) end
end

local function distPointSegSqr(p, a, b)
    local ab = b - a
    local ap = p - a
    local abLen2 = ab:LengthSqr()
    if abLen2 < 1e-6 then return p:DistToSqr(a) end
    local t = math.Clamp(ap:Dot(ab) / abLen2, 0, 1)
    local closest = a + ab * t
    return p:DistToSqr(closest)
end

local function sameSquad(a, b)
    local find = _G.ARK_FindPlayerSquad
    if not find or not IsValid(a) or not IsValid(b) then return false end
    local sa, sb = find(a), find(b)
    if sa == nil or sb == nil then return false end
    if sa == false or sb == false then return false end
    if type(sa) == "number" and type(sb) == "number" and sa == 0 and sb == 0 then return false end
    return sa == sb
end

local function spawnImpactParticle(effectName, pos, ang)
    local fx = ents.Create("info_particle_system")
    if not IsValid(fx) then return end
    fx:SetKeyValue("effect_name", effectName)
    fx:SetKeyValue("start_active", "1")
    fx:SetPos(pos)
    fx:SetAngles(ang or angle_zero)
    fx:Spawn()
    fx:Activate()
    fx:Fire("Start")
    fx:Fire("Stop", "", 1.1)
    fx:Fire("Kill", "", 1.35)
end

if SERVER then include("ark_sv_blocs/autorun/sokuton_resonance_cinetique.lua")(sokuton5StopUltimate, JUTSU_ID, SOKUTON5_SND_FINAL, spawnImpactParticle, PARTICLE_IMPACT_FRONT, PARTICLE_IMPACT_CASTER, sameSquad, distPointSegSqr, PUNCH_ANIM, PUNCH_IMPACT_T, PUNCH_CUT_T, SOKUTON5_SND_ULTIMATE, KG_NAME, BASE_DASH_CD) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sokuton_resonance_cinetique.lua, plus envoyee aux joueurs

if CLIENT then
    local function RSX(v) return v * ScrW() / 1920 end
    local function RSY(v) return v * ScrH() / 1080 end

    surface.CreateFont("Ark_Sokuton_Cinetic_HUD", {
        font = "Roboto",
        size = 16,
        weight = 600,
    })

    local function chargeColor(ch)
        local t = math.Clamp(ch / 1000, 0, 1)
        if t < 0.35 then
            local u = t / 0.35
            return Color(
                Lerp(u, 255, 120),
                Lerp(u, 255, 190),
                Lerp(u, 255, 255),
                240
            )
        elseif t < 0.72 then
            local u = (t - 0.35) / 0.37
            return Color(
                Lerp(u, 120, 255),
                Lerp(u, 190, 140),
                Lerp(u, 255, 80),
                245
            )
        else
            local u = (t - 0.72) / 0.28
            return Color(
                Lerp(u, 255, 255),
                Lerp(u, 140, 40),
                Lerp(u, 80, 45),
                250
            )
        end
    end

    hook.Add("HUDPaint", "Ark_Sokuton_Cinetic_ChargeHUD", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        if not ply:GetNWBool("Ark_Sokuton_CineticActive", false) then return end
        if CurTime() > ply:GetNWFloat("Ark_Sokuton_CineticEnd", 0) then return end
        if not ply:GetNWBool("InCombatMode", false) then return end

        local SLOT_SIZE = 70
        local SLOT_SPACING = 15
        local MARGIN_BOT = 40
        local totalW = (SLOT_SIZE * 6) + (SLOT_SPACING * 5)
        local startX = (ScrW() - totalW) / 2
        local startY = ScrH() - SLOT_SIZE - MARGIN_BOT

        local barW = RSX(130)
        local barH = RSY(16)
        local bx = startX + totalW + RSX(18)
        local by = startY - RSY(52)

        local ch = ply:GetNWFloat("Ark_Sokuton_CineticCharge", 0)
        local frac = math.Clamp(ch / 1000, 0, 1)
        local col = chargeColor(ch)

        surface.SetDrawColor(20, 20, 30, 210)
        surface.DrawOutlinedRect(bx, by, barW, barH, 2)
        surface.SetDrawColor(col.r, col.g, col.b, 90)
        surface.DrawRect(bx + 2, by + 2, (barW - 4) * frac, barH - 4)

        local bonusPct = math.floor(ch)
        draw.SimpleText("Cinétique +" .. bonusPct .. "%", "Ark_Sokuton_Cinetic_HUD", bx + barW / 2, by - 4, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end)

    hook.Add("Think", "Ark_Sokuton_Cinetic_ClientSpark", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local on = lp:GetNWBool("Ark_Sokuton_CineticActive", false) and CurTime() < lp:GetNWFloat("Ark_Sokuton_CineticEnd", 0)
        if on and not lp.Ark_SokutonSparkOn then
            ParticleEffectAttach("arkaia_electrical_add_01", PATTACH_ABSORIGIN_FOLLOW, lp, 0)
            lp.Ark_SokutonSparkOn = true
        elseif not on and lp.Ark_SokutonSparkOn then
            -- 19/12 : seulement l'etincelle (avant, StopParticles() effacait chez soi toutes ses autres particules)
            lp:StopParticlesNamed("arkaia_electrical_add_01")
            lp.Ark_SokutonSparkOn = false
        end
    end)
end

