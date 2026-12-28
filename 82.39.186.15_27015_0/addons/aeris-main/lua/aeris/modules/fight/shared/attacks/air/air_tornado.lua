-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/air/air_tornado.lua
local ATTACK = {}

ATTACK.ID = "air_tornado"
ATTACK.Name = "Tornade"
ATTACK.Description = "Une tornade qui aspire, soulève et blesse les ennemis proches"
ATTACK.Type = "air"
ATTACK.Icon = "aeris/attacks/air/air3.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 1
ATTACK.TickInterval = 0.1
ATTACK.PushForce = 40
ATTACK.PullForce = 220
ATTACK.LiftForce = 350
ATTACK.PullHeight = 200
ATTACK.Range = 800
ATTACK.Width = 150
ATTACK.Duration = 5
ATTACK.SlowMultiplier = 0.3
ATTACK.TornadoSpeed = 400
ATTACK.SteerRate = 220
ATTACK.LookRange = 2000

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.TornadoCast, true, 1, math.random(96, 104))

	local aLook = Angle(0, pPlayer:EyeAngles().y, 0)
	local spawnPos = pPlayer:GetPos() + aLook:Forward() * 100 + Vector(0, 0, 10)

	local ent = ents.Create("air_tornado")
	if not IsValid(ent) then return end
	ent.AerisAttackType = ATTACK.Type

	ent:SetPos(spawnPos)
	ent:SetAngles(aLook)
	ent:SetOwner(pPlayer)
	ent.Damage = ATTACK.Damage
	ent.TickInterval = ATTACK.TickInterval
	ent.Range = ATTACK.Width
	ent.BumpForce = ATTACK.PushForce
	ent.PullForce = ATTACK.PullForce
	ent.LiftForce = ATTACK.LiftForce
	ent.PullHeight = ATTACK.PullHeight
	ent.Duration = ATTACK.Duration
	ent.Speed = ATTACK.TornadoSpeed
	ent.SteerRate = ATTACK.SteerRate
	ent.LookRange = ATTACK.LookRange
	ent:Spawn()
	ent:Activate()
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

