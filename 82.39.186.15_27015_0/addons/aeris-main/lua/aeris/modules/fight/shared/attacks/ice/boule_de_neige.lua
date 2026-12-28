-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/ice/boule_de_neige.lua
local ATTACK = {}

ATTACK.ID = "boule_de_neige"
ATTACK.Name = "Ball'Glace"
ATTACK.Description = "Une boule de neige projetée qui blesse et ralentit à l'impact"
ATTACK.Type = "ice"
ATTACK.Icon = "aeris/attacks/ice/ice1.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 40
ATTACK.SlowMultiplier = 0.5
ATTACK.SlowDuration = 2.5
ATTACK.PushForce = 150
ATTACK.Speed = 1500
ATTACK.LifeTime = 2
ATTACK.Entity = "ice_snow_ball"

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return end

    Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

    pPlayer:ViewPunch(1, 0.4)
    pPlayer:Velocity(Vector(0, 0, 250) - pPlayer:GetForward() * 200)
    Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.SnowballCast, true, 0.7, math.random(105, 115))

    local ent = ents.Create(ATTACK.Entity)
    if not IsValid(ent) then return end
    ent.AerisAttackType = ATTACK.Type

    local startPos = pPlayer:GetShootPos() + pPlayer:GetForward() * 30
    ent:SetOwner(pPlayer)
    ent:SetPos(startPos)
    ent:SetAngles(pPlayer:EyeAngles())
    ent.Damage = ATTACK.Damage
    ent.SlowMultiplier = ATTACK.SlowMultiplier
    ent.SlowDuration = ATTACK.SlowDuration
    ent.BumpForce = ATTACK.PushForce
    ent.Speed = ATTACK.Speed
    ent:Spawn()
    ent:Activate()

    timer.Simple(ATTACK.LifeTime, function()
        if IsValid(ent) then
            ent:Remove()
        end
    end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

