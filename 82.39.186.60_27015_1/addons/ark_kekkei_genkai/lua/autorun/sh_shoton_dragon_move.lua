-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sh_shoton_dragon_move.lua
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

local SHOTON_DRAGON_SPEED = 1500

local MOVE_BITS = bit.bor(
    IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT,
    IN_JUMP, IN_DUCK, IN_SPEED, IN_WALK
)

local function shotonDragonViewForward(ply, mv, cmd)
    if cmd and cmd.ViewAngles then
        local a = cmd:ViewAngles()
        a.r = 0
        return a:Forward()
    end
    if mv and mv.GetAngles then
        local a = mv:GetAngles()
        a.r = 0
        return a:Forward()
    end
    local a = ply:EyeAngles()
    a.r = 0
    return a:Forward()
end

hook.Add("SetupMove", "ShotonDragon_SetupMove", function(ply, mv, cmd)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_ShotonDragonRide", false) then return end

    if cmd then
        cmd:SetForwardMove(0)
        cmd:SetSideMove(0)
        cmd:SetUpMove(0)
    end

    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(MOVE_BITS)))
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)

    mv:SetVelocity(shotonDragonViewForward(ply, mv, cmd) * SHOTON_DRAGON_SPEED)
end)

hook.Add("FinishMove", "ShotonDragon_FinishMove", function(ply, mv)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_ShotonDragonRide", false) then return end

    local ang = ply:EyeAngles()
    ang.r = 0
    mv:SetVelocity(ang:Forward() * SHOTON_DRAGON_SPEED)
end)

if CLIENT then
    hook.Add("CreateMove", "ShotonDragon_CreateMove", function(cmd)
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply:GetNWBool("Ark_ShotonDragonRide", false) then return end

        cmd:SetForwardMove(0)
        cmd:SetSideMove(0)
        cmd:SetUpMove(0)
    end)
end

