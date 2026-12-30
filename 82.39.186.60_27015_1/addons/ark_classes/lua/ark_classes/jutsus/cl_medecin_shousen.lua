-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_medecin_shousen.lua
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

local activeHealingTargets = {}
-- [cible] = particule posee par la paume. La fin (envoyee a tous, report #35) n'arrete que celle-la.
local paumeSur = setmetatable({}, { __mode = "k" })
local PART_MAINS = "arkaia_heal_hand_start_add_3_2"

net.Receive("ARK_Class_SpawnHealParticle", function()
    local target = net.ReadEntity()
    local particleName = net.ReadString()

    if not IsValid(target) then return end
    paumeSur[target] = particleName

    timer.Simple(0.05, function()
        -- fin arrivee pendant ces 0,05 s : plus rien a poser
        if IsValid(target) and paumeSur[target] == particleName then
            ParticleEffectAttach(particleName, PATTACH_ABSORIGIN_FOLLOW, target, 0)
        end
    end)
end)

net.Receive("ARK_Class_SpawnHealerHandParticles", function()
    local healer = net.ReadEntity()

    if not IsValid(healer) then return end

    timer.Simple(0.05, function()
        if not IsValid(healer) then return end

        local leftHandID = healer:LookupAttachment("anim_attachment_LH")
        if leftHandID and leftHandID > 0 then
            ParticleEffectAttach(PART_MAINS, PATTACH_POINT_FOLLOW, healer, leftHandID)
        end

        local rightHandID = healer:LookupAttachment("anim_attachment_RH")
        if rightHandID and rightHandID > 0 then
            ParticleEffectAttach(PART_MAINS, PATTACH_POINT_FOLLOW, healer, rightHandID)
        end
    end)
end)

net.Receive("ARK_Class_HealingStart", function()
    local healer = net.ReadEntity()
    local target = net.ReadEntity()
    local duration = net.ReadFloat()

    if not IsValid(target) then return end

    activeHealingTargets[target] = {
        healer = healer,
        endTime = CurTime() + duration
    }

    -- Le son tire est memorise : la fin du canal doit couper CE chemin-la, pas
    -- un chemin fixe (ARK_PlayHealSound tire au hasard parmi trois variantes).
    if ARK_PlayHealSound then
        activeHealingTargets[target].snd = ARK_PlayHealSound(target, 80, nil, 1)
    end
end)

net.Receive("ARK_Class_HealingEnd", function()
    local target = net.ReadEntity()
    local soigneur = net.ReadEntity()

    if IsValid(target) then
        local data = activeHealingTargets[target]
        local healer = IsValid(soigneur) and soigneur or (data and data.healer)
        local snd = data and data.snd

        -- seulement la particule de la paume : les autres effets poses sur la cible et le soigneur restent
        target:StopParticlesNamed(paumeSur[target] or "arkaia_heal_v2_2")
        paumeSur[target] = nil

        if IsValid(healer) then
            healer:StopParticlesNamed(PART_MAINS)
        end

        activeHealingTargets[target] = nil

        if snd then
            target:StopSound(snd)
        end
    end
end)

hook.Add("HUDPaint", "ARK_Class_HealingIndicator", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    local healData = activeHealingTargets[ply]
    if healData and healData.endTime then
        local timeLeft = math.ceil(healData.endTime - CurTime())

        if timeLeft > 0 then

            local scrW, scrH = ScrW(), ScrH()
            local x, y = scrW / 2, scrH - 150

            draw.RoundedBox(8, x - 100, y - 30, 200, 50, Color(0, 0, 0, 150))

            draw.SimpleText("✚", "DermaLarge", x - 70, y, Color(100, 255, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText("Soin en cours...", "DermaDefault", x, y - 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(timeLeft .. "s", "DermaDefaultBold", x, y + 5, Color(100, 255, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else

            activeHealingTargets[ply] = nil
        end
    end

    if ply.Ark_IsHealing and IsValid(ply.Ark_HealingTarget) then
        local target = ply.Ark_HealingTarget
        local scrW, scrH = ScrW(), ScrH()
        local x, y = scrW / 2, scrH - 220

        draw.RoundedBox(8, x - 120, y - 30, 240, 50, Color(0, 100, 0, 150))

        draw.SimpleText("✚", "DermaLarge", x - 90, y, Color(150, 255, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText("Vous soignez:", "DermaDefault", x, y - 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(target:Nick(), "DermaDefaultBold", x, y + 5, Color(150, 255, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

concommand.Add("+ark_paume_mystique", function()
    net.Start("ARK_Class_UsePaumeMystique")
    net.SendToServer()
end)

concommand.Add("-ark_paume_mystique", function()

end)

