-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_combattant_impact.lua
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

net.Receive("ARK_Class_ImpactActivate", function()
    local caster = net.ReadEntity()
    local pos = net.ReadVector()
    local radius = net.ReadFloat()

    if not IsValid(caster) then return end

    ParticleEffect("arkaia_aura_healsenju_add", pos, Angle(0,0,0))

    for i = 1, 3 do
        timer.Simple((i-1) * 0.1, function()
            ParticleEffect("arkaia_drg_cow_explosion_smoke_blue", pos, Angle(0,0,0))
        end)
    end

    local emitter = ParticleEmitter(pos)
    if emitter then
        for i = 1, 40 do
            local particle = emitter:Add("effects/fleck_cement" .. math.random(1, 2), pos)
            if particle then
                particle:SetVelocity(VectorRand() * radius * 1.5 + Vector(0, 0, 400))
                particle:SetLifeTime(0)
                particle:SetDieTime(math.Rand(1, 2))
                particle:SetStartAlpha(255)
                particle:SetEndAlpha(0)
                particle:SetStartSize(math.Rand(2, 5))
                particle:SetEndSize(0)
                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-5, 5))
                particle:SetColor(100, 100, 100)
                particle:SetGravity(Vector(0, 0, -800))
                particle:SetCollide(true)
                particle:SetBounce(0.3)
            end
        end
        emitter:Finish()
    end

    if pos:DistToSqr(LocalPlayer():GetPos()) < (radius * 4)^2 then
        util.ScreenShake(pos, 15, 5, 1, radius * 2)
    end
end)

concommand.Add("+ark_impact", function()
    net.Start("ARK_Class_UseImpact")
    net.SendToServer()
end)

concommand.Add("-ark_impact", function()

end)

