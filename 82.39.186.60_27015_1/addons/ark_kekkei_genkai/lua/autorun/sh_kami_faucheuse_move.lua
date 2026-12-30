-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sh_kami_faucheuse_move.lua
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

local function kamiFaucheuseSpeed(ply)
    local s = ply:GetNWFloat("Ark_KamiFaucheuseFlySpeed", 0)
    if s <= 0 then s = 500 end
    return s
end

hook.Add("SetupMove", "ARK_KamiFaucheuse_SetupMove", function(ply, mv, cmd)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_KamiFaucheuseFly", false) then return end
    if ply:GetNWBool("Ark_KamiFaucheuseInCombo", false) then return end

    if SERVER and ply:GetMoveType() ~= MOVETYPE_FLY then
        ply:SetMoveType(MOVETYPE_FLY)
        ply:SetGroundEntity(NULL)
    end

    local speed = kamiFaucheuseSpeed(ply)
    if cmd and cmd:KeyDown(IN_SPEED) then
        speed = speed * 1.5
    end

    -- Pilotage des ailes Mugen : on avance a plat, Espace et Ctrl montent et
    -- descendent, depart progressif, et on glisse quand on lache tout. Viser vers
    -- le bas n'envoie plus la vitesse dans le sol : en MOVETYPE_FLY le moteur ne
    -- glisse pas dessus, et le joueur restait plante.
    local ft = engine.TickInterval()
    local cur = mv:GetVelocity()
    local hasHoriz = mv:KeyDown(IN_FORWARD) or mv:KeyDown(IN_BACK) or mv:KeyDown(IN_MOVELEFT) or mv:KeyDown(IN_MOVERIGHT)
    local hasVert = mv:KeyDown(IN_JUMP) or mv:KeyDown(IN_DUCK)

    if not hasHoriz and not hasVert then
        mv:SetVelocity(cur * math.max(0, 1 - 3.5 * ft))
    else
        local ang = mv:GetAngles()
        local fwd = ang:Forward()
        local right = ang:Right()

        local move2d = Vector(0, 0, 0)
        if mv:KeyDown(IN_FORWARD) then move2d:Add(fwd) end
        if mv:KeyDown(IN_BACK) then move2d:Sub(fwd) end
        if mv:KeyDown(IN_MOVERIGHT) then move2d:Add(right) end
        if mv:KeyDown(IN_MOVELEFT) then move2d:Sub(right) end
        move2d.z = 0
        if move2d:LengthSqr() > 0.0001 then
            move2d:Normalize()
            move2d:Mul(speed)
        end

        local zBoost = 0
        if mv:KeyDown(IN_JUMP) then zBoost = zBoost + speed * 0.58 end
        if mv:KeyDown(IN_DUCK) then zBoost = zBoost - speed * 0.58 end

        local wish = move2d + Vector(0, 0, zBoost)
        local wlen = wish:Length()
        if wlen > speed then wish:Mul(speed / wlen) end

        local newVel = cur + (wish - cur) * math.min(1, 20 * ft)
        local len = newVel:Length()
        if len > speed then newVel:Mul(speed / len) end

        -- LES AILES DECOLLENT D'ELLES-MEMES (07/11/2026, report « on reste bloque au
        -- sol si on ne double saute pas »). En MOVETYPE_FLY, le moteur recolle au sol
        -- un joueur qui frotte une pente ou une marche et lui coupe sa vitesse : il
        -- restait plante tant qu'il n'avait pas pris l'air. Au sol, avancer ou monter
        -- le soulevent ; Ctrl seul (descendre) le laisse pose.
        if ply:IsOnGround() and (hasHoriz or mv:KeyDown(IN_JUMP)) then
            ply:SetGroundEntity(NULL)
            if newVel.z < speed * 0.25 then newVel.z = speed * 0.25 end
        end
        mv:SetVelocity(newVel)
    end

    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetMaxSpeed(speed)
    mv:SetMaxClientSpeed(speed)
end)

if CLIENT then
    hook.Add("CreateMove", "ARK_KamiFaucheuse_CreateMove", function(cmd)
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply:GetNWBool("Ark_KamiFaucheuseFly", false) then return end

        cmd:SetForwardMove(0)
        cmd:SetSideMove(0)
        cmd:SetUpMove(0)
    end)
end

