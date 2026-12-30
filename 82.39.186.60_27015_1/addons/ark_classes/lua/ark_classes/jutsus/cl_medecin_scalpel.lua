-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_medecin_scalpel.lua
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

-- Les deux particules des mains, par joueur : la fin du scalpel n'eteint
-- qu'elles. Un StopParticles() eteignait tout ce que portait le joueur, dont
-- l'aura d'un mode ermite actif (report du 16 octobre 2026).
local mainsFx = setmetatable({}, { __mode = "k" })

local function EteindreMains(ply)
    for _, fx in ipairs(mainsFx[ply] or {}) do
        if fx:IsValid() then fx:StopEmission(false, true) end
    end
    mainsFx[ply] = nil
end

net.Receive("ARK_Class_ScalpelActivate", function()
    local ply = net.ReadEntity()
    local duration = net.ReadFloat()

    if not IsValid(ply) then return end

    timer.Simple(0.05, function()
        if not IsValid(ply) then return end
        EteindreMains(ply)
        local fxs = {}
        mainsFx[ply] = fxs

        local leftHandID = ply:LookupAttachment("anim_attachment_LH")
        if leftHandID and leftHandID > 0 then
            fxs[#fxs + 1] = CreateParticleSystem(ply, "arkaia_healshot_trail_blue", PATTACH_POINT_FOLLOW, leftHandID)
        end

        local rightHandID = ply:LookupAttachment("anim_attachment_RH")
        if rightHandID and rightHandID > 0 then
            fxs[#fxs + 1] = CreateParticleSystem(ply, "arkaia_healshot_trail_blue", PATTACH_POINT_FOLLOW, rightHandID)
        end
    end)

    if IsValid(ply) then
        ply:EmitSound("ambient/energy/zap5.wav", 75, 120, 0.7)
    end
end)

net.Receive("ARK_Class_ScalpelEnd", function()
    local ply = net.ReadEntity()

    if IsValid(ply) then

        EteindreMains(ply)

        ply:EmitSound("ambient/energy/zap3.wav", 75, 80, 0.5)
    end
end)

concommand.Add("+ark_scalpel_chakra", function()
    net.Start("ARK_Class_UseScalpelChakra")
    net.SendToServer()
end)

concommand.Add("-ark_scalpel_chakra", function()

end)

