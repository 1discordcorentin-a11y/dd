-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ark_karatachi_monture/shared.lua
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

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Basilic de monte"
ENT.Category  = "Arkaïa | Karatachi"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("Int",   0, "BasilicHP")
    self:NetworkVar("Int",   1, "BasilicMaxHP")
    self:NetworkVar("Entity", 0, "Rider")
end

-- Vitesse d'approche de la vitesse voulue, par seconde.
local RIDE_ACCEL = 8

-- Le deplacement vit dans SetupMove : predit cote client, donc fluide, la ou
-- un Think serveur + SetPos donne un rendu qui saute (lecon du dragon d'encre).
hook.Add("SetupMove", "ARK_Karatachi_Monture_Move", function(ply, mv, cmd)
    if not ply:GetNWBool("Ark_KaraOnBasilic", false) then return end

    local speed = ply:GetNWFloat("Ark_KaraBasilicSpeed", 0)
    if speed <= 0 then speed = 500 end

    local eye   = ply:EyeAngles()
    eye.p = 0                      -- le basilic RAMPE : il ne pique pas du nez
    local fwd   = eye:Forward()
    local right = eye:Right()

    local wish = Vector(0, 0, 0)
    if mv:KeyDown(IN_FORWARD)   then wish = wish + fwd   end
    if mv:KeyDown(IN_BACK)      then wish = wish - fwd   end
    if mv:KeyDown(IN_MOVERIGHT) then wish = wish + right end
    if mv:KeyDown(IN_MOVELEFT)  then wish = wish - right end

    if wish:LengthSqr() > 0 then
        wish:Normalize()
        wish:Mul(speed)
    end

    -- Inertie : on approche la vitesse voulue au lieu de la claquer.
    local cur = mv:GetVelocity()
    local t   = math.min(FrameTime() * RIDE_ACCEL, 1)
    cur.x = cur.x + (wish.x - cur.x) * t
    cur.y = cur.y + (wish.y - cur.y) * t
    mv:SetVelocity(cur)

    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetMaxClientSpeed(speed)
end)

