-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/rock/rock_wall.lua
local ATTACK = {}

ATTACK.ID = "rock_wall"
ATTACK.Name = "Mur de pierre"
ATTACK.Description = "Un mur de pierre qui bloque le passage et les projectiles"
ATTACK.Type = "rock"
ATTACK.Icon = "aeris/attacks/rock/rock4.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Range = 300
ATTACK.LifeTime = 5
ATTACK.Scale = 0.5
ATTACK.Entity = "doton_wall"

local PLAYER_MARGIN = Vector(4, 4, 4)

local function GetWallPos(pPlayer)
    if not IsValid(pPlayer) then return end

    local aAng = Angle(0, pPlayer:EyeAngles().y, 0)
    local vForward = aAng:Forward()
    local vOrigin = pPlayer:GetPos() + vForward * (ATTACK.Range or 140)

    local tDown = util.TraceLine({
        start = vOrigin + Vector(0, 0, 128),
        endpos = vOrigin - Vector(0, 0, 4096),
        filter = pPlayer,
        mask = MASK_SOLID_BRUSHONLY,
    })

    if tDown.Hit then
        return tDown.HitPos, aAng
    end

    return vOrigin, aAng
end

local function IsWallOnPlayer(eWall)
    local function IsWall(ent)
        return ent == eWall
    end

    for _, pTarget in player.Iterator() do
        if not pTarget:Alive() or pTarget:GetMoveType() == MOVETYPE_NOCLIP then continue end

        local vMins, vMaxs = pTarget:GetCollisionBounds()
        local tTrace = util.TraceHull({
            start = pTarget:GetPos(),
            endpos = pTarget:GetPos(),
            mins = vMins - PLAYER_MARGIN,
            maxs = vMaxs + PLAYER_MARGIN,
            filter = IsWall,
            ignoreworld = true,
        })
        if tTrace.Hit then return true end
    end

    return false
end

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    local vPos, aAng = GetWallPos(pPlayer)
    if not vPos then return end

    local ent = ents.Create(ATTACK.Entity)
    if not IsValid(ent) then return end

    ent.AerisAttackType = ATTACK.Type
    ent.LifeTime = ATTACK.LifeTime
    ent.Scale = ATTACK.Scale
    ent.AerisOwner = pPlayer
    ent:SetPos(vPos)
    ent:SetAngles(aAng)
    ent:Spawn()

    if IsWallOnPlayer(ent) then
        ent:Remove()
        pPlayer:Notification("Impossible : quelqu'un se trouve à l'emplacement du mur.", 1, 5)
        return false, true
    end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
    Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.RockWall, true, 0.7, math.random(96, 104))
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

