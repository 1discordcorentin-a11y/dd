-- oink.industries
-- lua source: addons/ark_combat/lua/ark_melee/cl_melee.lua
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

local nextMeleeAttack = 0
local nextM3Attack = 0

net.Receive("ARK_MaitreChakra_M1_RegenFX", function()
    local ply = net.ReadEntity()
    local dur = net.ReadFloat()
    if not IsValid(ply) or not ply:IsPlayer() then return end
    dur = math.Clamp(dur > 0 and dur or 1, 0.2, 5)
    ParticleEffectAttach("arkaia_1_chakra", PATTACH_POINT_FOLLOW, ply, 0)
    local eid = ply:EntIndex()
    timer.Remove("ARK_MaitreChakra_M1_RegenFXStop_" .. eid)
    local pcf = "arkaia_1_chakra"
    timer.Create("ARK_MaitreChakra_M1_RegenFXStop_" .. eid, dur, 1, function()
        if IsValid(ply) then
            if ply.StopParticlesNamed then
                ply:StopParticlesNamed(pcf)
            else
                ply:StopParticles()
            end
        end
    end)
end)

hook.Add("PlayerBindPress", "ARK_MeleeAttack", function(ply, bind, pressed)
    if not pressed then return end
    -- corps laisse en transe : le clic appartient a la technique (il part dans la commande), pas de M1
    if (ply.Ark_CorpsInerte or 0) > CurTime() then return end
    -- sur le trone de la Pyramide du Roi, les clics sont ses ordres (cl_sakin_9_roi.lua)
    if ply:GetNWBool("Ark_SakinTrone", false) then return end

    bind = string.lower(bind)
    -- Une roue de selection est ouverte : on laisse la chaine de hooks
    -- continuer (return nil) pour que le hook de la roue puisse confirmer.
    -- Sans ca, l'ordre d'iteration des hooks decidait qui gagne le clic.
    if (ARK_POLICE_WHEEL and ARK_POLICE_WHEEL.IsOpen and ARK_POLICE_WHEEL.IsOpen())
        or (ARK_STAFF_MODEWHEEL and ARK_STAFF_MODEWHEEL.IsOpen and ARK_STAFF_MODEWHEEL.IsOpen()) then
        return
    end

    -- en phenix, le clic pique (StartCommand de sh_komyoton_vol.lua) : on laisse
    -- passer la touche (return nil) mais aucun M1/M3 n'est envoye
    local vol = ARK_KOMYO_VOL and ARK_KOMYO_VOL[ply]
    if vol and vol.genre == 2 then return end

    if ply:GetNWBool("IsStunned", false) then
        if bind:find("attack") then return true end
        return
    end

    if ply:GetNWBool("InKenjutsu", false) then
        if bind:find("attack") then
            if bind:find("attack2") and ARK_COMBAT and (ARK_COMBAT.SelectedSlot or 0) > 0 then
                return true
            end
            return false
        end
        return
    end

    if not _G.ARK_COMBAT_MODE_ACTIVE then return end

    if ARK_COMBAT and ARK_COMBAT.SelectedSlot and ARK_COMBAT.SelectedSlot > 0
        and not ply:GetNW2Bool("ArkInv_On", false) then   -- monture : le clic droit est son coup special
        if bind:find("attack2") then
            return true
        end
    end

    local susanooBypassCL = ply:GetNWBool("SusanooCompletActive", false)
        or ply:GetNWBool("SusanooParfaitActive", false)
    if not susanooBypassCL then
        if ply:GetNWBool("IsMudrasActive", false) or ply:GetNWBool("IsChargingChakra", false) then return end
    end
    if ply:GetNWBool("Hozuki_Liquefaction_Active", false) then return end
    if ply:GetNWBool("Ark_IsChinoikeGolem", false) then return end
    -- mode eveil de la trame : le clic va a l'arme du mode (son combo), aucun M1/M3 de classe n'est envoye.
    -- return nil (pas true) : le clic doit continuer jusqu'a l'arme.
    if ARK_MATATABI and ARK_MATATABI.EVEIL and ARK_MATATABI.EVEIL.Actif and ARK_MATATABI.EVEIL.Actif(ply) then return end
    -- taijutsu expert (ark_toshi) : meme regle, le clic va a son arme (weapon_ark_toshi), pas de M1/M3 de classe.
    -- Juken parfait (Hyuga) : son M1 passe comme un coup de poing ; le clic droit reste le brise-garde du style.
    if Ark_Toshi and Ark_Toshi.TaijutsuExpert and Ark_Toshi.TaijutsuExpert(ply)
        and (bind:find("attack2") or not (Ark_Toshi.JukenExpert and Ark_Toshi.JukenExpert(ply))) then return end

    if bind:find("attack") then
        local attackType = bind:find("attack2") and "right" or "left"

        if attackType == "right" then
            if CurTime() < nextM3Attack then return true end
            nextM3Attack = CurTime() + 1.0
        else

            if CurTime() < nextMeleeAttack then return true end
            nextMeleeAttack = CurTime() + 0.08
        end

        net.Start("ARK_MeleeAttack")
        net.WriteString(attackType)
        net.SendToServer()

        return false
    end
end)

local comboStep = 0
local comboTime = 0
local COMBO_DISPLAY_TIME = 2.5

net.Receive("ARK_Combo_Update", function()
    comboStep = net.ReadUInt(3)
    comboTime = CurTime()
end)

local COMBO_COLORS = {
    [1] = Color(255, 255, 255, 200),
    [2] = Color(255, 200, 50, 220),
    [3] = Color(255, 80, 30, 255),
}

hook.Add("HUDPaint", "ARK_Combo_HUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("InCombatMode", false) then return end

    if comboStep <= 0 then return end
    if CurTime() - comboTime > COMBO_DISPLAY_TIME then
        comboStep = 0
        return
    end

    local w, h = ScrW(), ScrH()
    local alpha = math.Clamp(1 - (CurTime() - comboTime) / COMBO_DISPLAY_TIME, 0, 1) * 255

    local dotSize = 10
    local spacing = 20
    local totalW = COMBO_DISPLAY_TIME * spacing
    local startX = w / 2 - (3 * spacing) / 2

    for i = 1, 3 do
        local x = startX + (i - 1) * spacing + spacing / 2
        local y = h / 2 + 60

        if i <= comboStep then
            local col = COMBO_COLORS[comboStep] or COMBO_COLORS[1]
            draw.RoundedBox(dotSize, x - dotSize / 2, y - dotSize / 2, dotSize, dotSize,
                Color(col.r, col.g, col.b, alpha))
        else
            draw.RoundedBox(dotSize, x - dotSize / 2, y - dotSize / 2, dotSize, dotSize,
                Color(100, 100, 100, alpha * 0.5))
        end
    end

    if comboStep == 3 then
        local scale = 1 + math.sin((CurTime() - comboTime) * 10) * 0.1
        draw.SimpleText(
            "COMBO!",
            "DermaLarge",
            w / 2, h / 2 + 85,
            Color(255, 80, 30, alpha),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )
    end
end)

CreateClientConVar("ark_melee_debug_auto_square", "0", true, false, "Affiche la zone de dégâts M1 auto (Combattant)")

concommand.Add("ark_debug_m1_auto_hitbox", function()
    local cv = GetConVar("ark_melee_debug_auto_square")
    if not cv then return end
    local on = not cv:GetBool()
    RunConsoleCommand("ark_melee_debug_auto_square", on and "1" or "0")
    chat.AddText(
        Color(0, 175, 255),
        "[ARK] ",
        color_white,
        on and "Zone M1 auto (2m) : visible (toggle : ark_debug_m1_auto_hitbox)" or "Zone M1 auto : masquée."
    )
end)

hook.Add("PostDrawTranslucentRenderables", "ARK_Melee_DebugAutoSquare", function()
    local cv = GetConVar("ark_melee_debug_auto_square")
    if not cv or not cv:GetBool() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not ARK_MELEE_AUTO or not ARK_MELEE_AUTO.GetOBB then return end
    local o, a, mn, mx = ARK_MELEE_AUTO.GetOBB(ply)
    if not o then return end
    cam.IgnoreZ(true)
    render.DrawWireframeBox(o, a, mn, mx, Color(0, 255, 140, 220), true)
    cam.IgnoreZ(false)
end)

