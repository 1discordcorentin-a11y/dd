-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_combattant_renforcement.lua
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

net.Receive("ARK_Class_RenforcementActivate", function()
    local caster = net.ReadEntity()
    local startPos = net.ReadVector()
    local endPos = net.ReadVector()

    if not IsValid(caster) then return end

    local dir = (endPos - startPos):GetNormalized()
    local dist = startPos:Distance(endPos)

    for i = 0, dist, 40 do
        local pos = startPos + dir * i + Vector(0, 0, 30)
        local particle = ents.CreateClientProp()
        if IsValid(particle) then
            particle:SetPos(pos)
            particle:SetModel("models/error.mdl")
            particle:SetNoDraw(true)
            ParticleEffect("arkaia_swordhit_blood_2", pos, Angle(0, 0, 0))
            timer.Simple(0.5, function()
                if IsValid(particle) then particle:Remove() end
            end)
        end
    end

    caster:EmitSound("ambient/energy/weld2.wav", 75, 130, 0.5)

    if LocalPlayer():GetPos():Distance(endPos) < 500 then
        util.ScreenShake(endPos, 5, 5, 0.3, 300)
    end
end)

net.Receive("ARK_Class_RenforcementEnd", function()

end)

concommand.Add("+ark_renforcement", function()
    net.Start("ARK_Class_UseRenforcement")
    net.SendToServer()
end)

concommand.Add("-ark_renforcement", function() end)

