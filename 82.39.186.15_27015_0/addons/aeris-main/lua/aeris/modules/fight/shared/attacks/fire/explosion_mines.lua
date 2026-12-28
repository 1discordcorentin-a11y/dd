-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fire/explosion_mines.lua
local ATTACK = {}

ATTACK.ID = "explosion_mines"
ATTACK.Name = "Carapiège"
ATTACK.Description = "Des mines explosives placées au sol qui detonent au contact"
ATTACK.Type = "fire"
ATTACK.Icon = "aeris/attacks/fire/fire3.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 0.35

ATTACK.Damage = 29
ATTACK.Radius = 90
ATTACK.LifeTime = 20
ATTACK.Charges = 3
ATTACK.PlaceRadius = 250

ATTACK.ShowEyePos = true
ATTACK.Entity = "fire_mine"
ATTACK.AimCircleSize = 80

local function GetMinePos(pPlayer)
    if not IsValid(pPlayer) then return end

    local tEyeTrace = pPlayer:GetEyeTrace()
    local vTarget = tEyeTrace.HitPos
    local vPlayer = pPlayer:GetPos()
    local nMaxRadius = ATTACK.PlaceRadius or 600

    if vTarget:Distance(vPlayer) > nMaxRadius then
        vTarget = vPlayer + (vTarget - vPlayer):GetNormalized() * nMaxRadius
    end

    local tDown = util.TraceLine({
        start = vTarget + Vector(0, 0, 100),
        endpos = vTarget - Vector(0, 0, 500),
        filter = pPlayer,
        mask = MASK_SOLID_BRUSHONLY,
    })

    if tDown.Hit then
        return tDown.HitPos, tDown.HitNormal
    end

    return vTarget, vector_up
end

local function PruneMines(pPlayer)
    pPlayer.AerisFireMines = pPlayer.AerisFireMines or {}

    for i = #pPlayer.AerisFireMines, 1, -1 do
        if not IsValid(pPlayer.AerisFireMines[i]) then
            table.remove(pPlayer.AerisFireMines, i)
        end
    end
end

local function RegisterMine(pPlayer, ent)
    PruneMines(pPlayer)
    pPlayer.AerisFireMines[#pPlayer.AerisFireMines + 1] = ent
end

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return false end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return false end

    local vPos = GetMinePos(pPlayer)
    if not vPos then return false end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

    local ent = ents.Create(ATTACK.Entity)
    if not IsValid(ent) then return false end

    ent.AerisAttackType = ATTACK.Type
    ent:SetOwner(pPlayer)
    ent:SetPos(vPos + Vector(0, 0, 2))
    ent:SetAngles(Angle(0, pPlayer:EyeAngles().y, 0))
    ent.Radius = ATTACK.Radius
    ent.Damage = ATTACK.Damage
    ent.LifeTime = ATTACK.LifeTime
    ent:Spawn()
    Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.MinePlace, true, 0.9, math.random(96, 104))

    RegisterMine(pPlayer, ent)

    if Aeris.Fight:ConsumeAttackCharge(pPlayer, ATTACK.ID) then
        return false
    end
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

if CLIENT then
    local mCircleZone = Material("aeris/fight/circle_zone.png", "smooth noclamp vertexalpha nocull")

    hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:ExplosionMinesAim", function(bDepth, bSkybox)
        if bDepth or bSkybox then return end

        local pLocal = LocalPlayer()
        if not IsValid(pLocal) or not pLocal:Alive() then return end

        local eWep = pLocal:GetActiveWeapon()
        if not IsValid(eWep) or eWep:GetClass() ~= "aeris_fight_base" then return end
        if pLocal:GetFightSelectedAttack() ~= ATTACK.ID then return end

        local vPos, vNormal = GetMinePos(pLocal)
        if not vPos then return end

        if vNormal.z < 0.35 then
            vNormal = vector_up
        end

        render.SetMaterial(mCircleZone)
        render.DrawQuadEasy(vPos + vNormal * 2, vNormal, ATTACK.AimCircleSize, ATTACK.AimCircleSize, color_white)
    end)
end

