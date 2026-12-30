-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_bakuton_bird/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bakuton Bird"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

-- Vitesse d'approche de la vitesse voulue, par seconde. Plus haut = plus sec.
local BIRD_ACCEL = 7

hook.Add("SetupMove", "Bakuton_Bird_SetupMove", function(ply, mv, cmd)
    if not ply:GetNWBool("Ark_Bakuton_OnBird", false) then return end

    local speed = ply:GetNWFloat("Ark_Bakuton_FlightSpeed", 0)
    if speed <= 0 then
        local bird = ply:GetNWEntity("MountEnt")
        if IsValid(bird) then
            speed = bird:GetNWFloat("BirdSpeed", 600)
        else
            speed = 600
        end
    end

    local eye = ply:EyeAngles()
    local fwd = eye:Forward()
    local right = eye:Right()

    local wish = Vector(0, 0, 0)
    if mv:KeyDown(IN_FORWARD) then wish = wish + fwd end
    if mv:KeyDown(IN_BACK) then wish = wish - fwd end
    if mv:KeyDown(IN_MOVERIGHT) then wish = wish + right end
    if mv:KeyDown(IN_MOVELEFT) then wish = wish - right end
    if mv:KeyDown(IN_JUMP) then wish = wish + Vector(0, 0, 1) end
    if mv:KeyDown(IN_DUCK) then wish = wish - Vector(0, 0, 1) end

    -- INERTIE. Avant : la velocite etait posee d'un coup (plein regime au
    -- premier tick, arret net des qu'on relache) — l'oiseau se deplacait par
    -- a-coups. On approche maintenant la vitesse voulue, ce qui donne une
    -- montee en vitesse et un plane a la relache. Calcul pur a partir de la
    -- velocite courante et des touches : les deux cotes tombent sur la meme
    -- valeur, la prediction client reste exacte.
    if wish:LengthSqr() > 0 then
        wish:Normalize()
        wish:Mul(speed)
    end

    local cur = mv:GetVelocity()
    local t   = math.min(FrameTime() * BIRD_ACCEL, 1)
    cur.x = cur.x + (wish.x - cur.x) * t
    cur.y = cur.y + (wish.y - cur.y) * t
    cur.z = cur.z + (wish.z - cur.z) * t
    mv:SetVelocity(cur)

    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetMaxClientSpeed(speed)
end)

