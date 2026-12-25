-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/crowbar.lua
local crowbar = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Crowbar
)

crowbar.Type = MelonCommander.WeaponType.HitScan
crowbar.MaxRange = 110.0
crowbar.Damage = 12
crowbar.FireDelay = 0.7
crowbar.ClipSize = MelonCommander.InfiniteClip
crowbar.FlipRotation = true

crowbar.FireSounds = {
  "physics/flesh/flesh_impact_bullet1.wav",
  "physics/flesh/flesh_impact_bullet2.wav",
  "physics/flesh/flesh_impact_bullet3.wav",
  "physics/flesh/flesh_impact_bullet4.wav",
  "physics/flesh/flesh_impact_bullet5.wav"
}

crowbar.Model = "models/weapons/w_crowbar.mdl"

