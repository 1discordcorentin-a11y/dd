-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sub_invisibilite.lua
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

if not CLIENT then return end

local function isInvis(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNWBool("Ark_Invisible", false)
end

hook.Add("PlayerFootstep", "Ark_SubInvis_Silent", function(ply)
    if isInvis(ply) then return true end
end)

hook.Add("EntityEmitSound", "Ark_SubInvis_MuteAll", function(data)
    if not isInvis(data.Entity) then return end
    return false
end)

local fxWindow = {}
timer.Create("Ark_SubInvis_Particles", 0.25, 0, function()
    local now = CurTime()
    for _, ply in ipairs(player.GetAll()) do
        if isInvis(ply) and (not fxWindow[ply] or now > fxWindow[ply]) then
            ply:StopParticles()
        end
    end
end)

net.Receive("Ark_SubInvis_FX", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end
    fxWindow[ply] = CurTime() + 2.5
    ParticleEffect("arkaia_0_mugen_pupils_add_2", ply:GetPos() + Vector(0, 0, 40), Angle(0, 0, 0))
end)

hook.Add("PrePlayerDraw", "Ark_Invisibility_Render", function(ply)
    if isInvis(ply) then return true end
end)

-- (Un PostPlayerDraw « masqueur de tete » vivait ici. Il ne tournait JAMAIS
-- dans son cas : le PrePlayerDraw ci-dessus renvoie true, le moteur ne dessine
-- pas le joueur et n'appelle pas PostPlayerDraw. Il ne coutait que pour tous
-- les autres joueurs, a chaque passage de dessin. Retire le 27/09/2026 ; le
-- hook.Remove nettoie aussi un rechargement a chaud.)
hook.Remove("PostPlayerDraw", "Ark_Invisibility_Head")

