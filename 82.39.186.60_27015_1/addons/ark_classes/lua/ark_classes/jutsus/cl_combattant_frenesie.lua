-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_combattant_frenesie.lua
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

net.Receive("ARK_Class_FrenesieActivate", function()
    local target = net.ReadEntity()
    local duration = net.ReadFloat()
    local meleeDamageBoost = net.ReadFloat()
    local attackSpeedBoost = net.ReadFloat()
    local moveSpeedBoost = net.ReadFloat()
    local damageTakenIncrease = net.ReadFloat()

    if not IsValid(target) then return end
    -- 18/12 : fin prevue, cote client (Ark_FrenesieActive n'existe qu'au serveur : la vignette s'effacait a sa premiere image)
    target.Ark_FrenesieVignetteFin = CurTime() + duration

    timer.Simple(0.05, function()
        if not IsValid(target) then return end

        ParticleEffectAttach("arkaia_aura_buff_monkey_2", PATTACH_ABSORIGIN_FOLLOW, target, 0)

        local leftHandID = target:LookupAttachment("anim_attachment_LH")
        if leftHandID and leftHandID > 0 then
            ParticleEffectAttach("arkaia_1_rengoku_effet", PATTACH_POINT_FOLLOW, target, leftHandID)
        end

        local rightHandID = target:LookupAttachment("anim_attachment_RH")
        if rightHandID and rightHandID > 0 then
            ParticleEffectAttach("arkaia_1_rengoku_effet", PATTACH_POINT_FOLLOW, target, rightHandID)
        end
    end)

    if IsValid(target) then
        target:EmitSound("npc/antlion_guard/angry1.wav", 75, 90, 0.7)

        timer.Simple(0.2, function()
            if IsValid(target) then
                target:EmitSound("player/heartbeat1.wav", 60, 100, 0.5)
            end
        end)

        -- Backstop : heartbeat (loop) + auras stoppes a la fin de la duree meme
        -- si le net End (PVS) n'arrive jamais (joueur hors PVS au moment de fin).
        timer.Create("ARK_Frenesie_CL_Stop_" .. target:EntIndex(), duration, 1, function()
            if IsValid(target) then
                target:StopSound("player/heartbeat1.wav")
                target:StopParticlesNamed("arkaia_aura_buff_monkey_2")
                target:StopParticlesNamed("arkaia_1_rengoku_effet")
            end
        end)
    end

    if target == LocalPlayer() then
        local flash = vgui.Create("DPanel")
        flash:SetSize(ScrW(), ScrH())
        flash:SetPos(0, 0)
        flash.Paint = function(self, w, h)
            local alpha = math.max(0, 180 - (CurTime() - self.StartTime) * 360)
            draw.RoundedBox(0, 0, 0, w, h, Color(200, 0, 0, alpha))
        end
        flash.StartTime = CurTime()

        timer.Simple(0.5, function()
            if IsValid(flash) then
                flash:Remove()
            end
        end)

        local vignette = vgui.Create("DPanel")
        vignette:SetSize(ScrW(), ScrH())
        vignette:SetPos(0, 0)
        vignette.Paint = function(self, w, h)
            if not IsValid(target) or not target.Ark_FrenesieVignetteFin or CurTime() > target.Ark_FrenesieVignetteFin then
                if IsValid(self) then
                    self:Remove()
                end
                return
            end

            local pulse = math.sin(CurTime() * 3) * 0.3 + 0.5
            local alpha = 30 + (pulse * 20)

            surface.SetDrawColor(150, 0, 0, alpha)

            surface.DrawRect(0, 0, w, h * 0.15)

            surface.DrawRect(0, h * 0.85, w, h * 0.15)

            surface.DrawRect(0, 0, w * 0.1, h)

            surface.DrawRect(w * 0.9, 0, w * 0.1, h)
        end

        timer.Simple(duration, function()
            if IsValid(vignette) then
                vignette:Remove()
            end
        end)
    end
end)

net.Receive("ARK_Class_FrenesieEnd", function()
    local target = net.ReadEntity()

    if IsValid(target) then

        timer.Remove("ARK_Frenesie_CL_Stop_" .. target:EntIndex())
        target.Ark_FrenesieVignetteFin = nil

        target:StopParticlesNamed("arkaia_aura_buff_monkey_2")
        target:StopParticlesNamed("arkaia_1_rengoku_effet")

        target:EmitSound("player/pl_pain7.wav", 70, 80, 0.4)

        target:StopSound("player/heartbeat1.wav")
    end
end)

concommand.Add("+ark_frenesie", function()
    net.Start("ARK_Class_UseFrenesie")
    net.SendToServer()
end)

concommand.Add("-ark_frenesie", function()

end)

