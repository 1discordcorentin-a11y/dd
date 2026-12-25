-- oink.industries
-- lua source: lua/melon_commander/shared/weapon.lua
-- Weapon registry.
MelonCommander.Weapons = MelonCommander.Weapons or {}

MelonCommander.InfiniteClip = -1

MelonCommander.WeaponType = {
  -- Bullets
  HitScan = 0,

  -- Rockets, bombs, mortars, etc.
  Projectile = 1
}

-- Weapon template class. Holds weapon stats.
MelonCommander.WeaponTemplateClass = {
  -- Type is the type of the weapon. See MelonCommander.WeaponType.
  Type = MelonCommander.WeaponType.HitScan,

  -- Damage is how much damage this weapon deals to its target in a single shot.
  Damage = 1,

  -- MaxRange is the maximum distance at which this weapon can be fired.
  MaxRange = 200.0,

  -- NeedsLineOfSight tells if this weapon needs an unobstructed line of sight to fire.
  NeedsLineOfSight = true,

  -- FireDelay defines how often a unit can shoot. It's the amount of seconds the unit will wait before every shot.
  FireDelay = 1.0,

  -- ClipSize defines how many bullets does a unit have in a single clip. -1 is infinite clip.
  ClipSize = MelonCommander.InfiniteClip,

  -- ClipReloadTime is the time it takes for a unit to reload this weapon's clip. Doesn't do anything for infinite clips.
  ClipReloadTime = 0,

  -- ClipReloadSound is the sound that will play each time the unit reloads its weapon.
  ClipReloadSound = "",
  
  -- ReloadOnlyWithinOutpost defines whether or not this weapon can be reloaded only near owned outposts.
  ReloadOnlyWithinOutpost = false,

  -- TracerEffect is the tracer effect that shoots out of the weapon when the unit attacks. See https://wiki.facepunch.com/gmod/Default_Effects.
  TracerEffect = "",

  -- ShootEffect is the effect that will be played at the position of the unit when it attacks.
  ShootEffect = "",

  -- RotateTowardsTarget tells whether or not to rotate the unit towards the tagret its currently shooting with this weapon.
  RotateTowardsTarget = false,

  -- This weapon will be able to target units only that have at least one of these flags.
  TargetFlags = {
    MelonCommander.UnitFlags.Ground
  },

  -- FireSounds is the list of sounds that will be played in random order from the unit's position when this weapon fires.
  FireSounds = {},

  -- Model is the world model of this weapon. Some Draw components may render this model alongside the unit.
  Model = "",

  -- Radius is the radius in which the target units will take damage. Works for hitscan weapons as well.
  Radius = 0,

  -- IsSuicide defines whether or not to destroy the unit that shoots this weapon.
  IsSuicide = false,

  -- Homing defines whether or not the projectile will follow its target.
  Homing = false,

  -- Which model will the projectile be rendered with
  ProjectileModel = "",

  -- Scale of the projectile model
  ProjectileScale = 1.0,

  -- If not empty, the projectile will have a trail with this texture.
  ProjectileTrail = "",

  -- LaunchForce defines the speed the projectile will be launched with.
  LaunchForce = 1.0,
  
  -- HomingDelay is the delay in seconds after the projectile has been shot and before it starts following the target. Only works with Homing = true.
  HomingDelay = 0.0,

  -- How fast should the projectile move towards the target?
  ProjectileSpeed = 0.0,

  -- Should the projectile be lobbed (launched as high as possible) at the target?
  DoLob = false,

  -- How much should the explosion damage fall of based on distance from center of impact?
  RadiusFalloffFactor = 1.0,

  -- Should the projectile collide with anything for the first 0.5 seconds?
  QuickNoCollide = false,

  -- Effect that will appear when the projectile explodes.
  ImpactEffect = nil,

  -- FlipRotation tells whether or not the weapon's angle should be flipped when its drawn. Models have different yaw anchors
  FlipRotation = false,

  -- This is identifier of the entity that should get created at projectile impact.
  CreateEntityAtImpact = nil,

  -- Should the unit move aggressively to the target with this weapon?
  AggressiveMove = false
}

function MelonCommander.RegisterWeaponTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  local entry = MelonCommander.Weapons[identifier]
  if entry ~= nil then return entry end

  entry = MelonCommander.Utility.Table.Copy(MelonCommander.WeaponTemplateClass)

  local shouldNotRegister = hook.Call(MelonCommander.Hook.PreRegisterWeaponTemplate, nil, entry, identifier)
  if shouldNotRegister then return entry end

  MelonCommander.Weapons[identifier] = entry

  hook.Call(MelonCommander.Hook.PostRegisterWeaponTemplate, nil, entry, identifier)

  return entry
end

function MelonCommander.UnregisterWeaponTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  MelonCommander.Weapons[identifier] = nil
end
