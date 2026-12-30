-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/double_saut/sh_jump_shared.lua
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

NRP_JUMP = {}
NRP_JUMP.POWER = 400
NRP_JUMP.DAMPEN = 0.2
NRP_JUMP.DOUBLE_TAP_TIME = 0.3
NRP_JUMP.JUMP_COOLDOWN = 0
NRP_JUMP.DOUBLE_COOLDOWN = 3

NRP_JUMP.DOUBLE_JUMP_FLIP_SEQ = "arkaia_base_doublejump"

if SERVER then
    util.AddNetworkString("NRP_DoubleJumpEffect")
end

hook.Add("SetupMove", "ARK_Jump_Enforcer", function(ply, mv, cmd)
    if not IsValid(ply) or not ply:Alive() then return end

    local now = CurTime()
    -- (04/11/2026) Ark_NextJump n'est ecrit que si JUMP_COOLDOWN > 0 (il vaut 0) : la lecture reseau
    -- rendait toujours 0, pour chaque joueur a chaque tick.
    local nextJump = NRP_JUMP.JUMP_COOLDOWN > 0 and ply:GetNWFloat("Ark_NextJump", 0) or 0
    -- (09/12/2026) Lu une fois : rien entre les deux lectures ne change le contact au sol.
    local auSol = ply:IsOnGround()

    if auSol and mv:KeyDown(IN_DUCK) and mv:KeyDown(IN_JUMP) then
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
        return
    end

    -- pendant la charge du saut de chakra, et un court instant apres son elan : la touche
    -- Saut encore tenue ne doit pas declencher un saut normal tout droit (saut_chakra/)
    if ply.ChakraCharging or (ply.Ark_ChakraJumpLaunch and now < ply.Ark_ChakraJumpLaunch) then
        if mv:KeyDown(IN_JUMP) then
            mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
        end
        return
    end

    -- (09/12/2026) Sans recharge (JUMP_COOLDOWN = 0), nextJump vaut 0 et le bloc ne pouvait rien faire : saute.
    if auSol and NRP_JUMP.JUMP_COOLDOWN > 0 then

        if now < nextJump then
            if mv:KeyDown(IN_JUMP) then
                mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
            end
        else

            if mv:KeyPressed(IN_JUMP) then
                -- Cooldown 0 = now + 0 jamais bloquant : chaque saut flushait un
                -- timestamp inutile. On ne flush que si un vrai cooldown existe.
                if SERVER and NRP_JUMP.JUMP_COOLDOWN > 0 then
                    ply:SetNWFloat("Ark_NextJump", now + NRP_JUMP.JUMP_COOLDOWN)
                end
            end
        end
    end
end)

if SERVER then

    timer.Create("ARK_JumpPower_Enforcer", 0.5, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) or not ply:Alive() then continue end

            local now = CurTime()
            local nextJump = ply:GetNWFloat("Ark_NextJump", 0)

            if now < nextJump then
                if ply:GetJumpPower() > 0 then
                    ply.Ark_SavedJumpPower = ply:GetJumpPower()
                    ply:SetJumpPower(0)
                end
            elseif ply.Ark_SavedJumpPower and ply.Ark_SavedJumpPower > 0 then
                ply:SetJumpPower(ply.Ark_SavedJumpPower or 200)
                ply.Ark_SavedJumpPower = nil
            end
        end
    end)
end

