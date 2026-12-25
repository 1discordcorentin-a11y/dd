-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/engineer.lua
local engineer = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Engineer
)

engineer.DisplayName = "Engineer"
engineer.Description = [[
  Unit that can be interacted with to self-destruct and leave a small outpost behind itself.

  — Engineer is credit to team!
]]

engineer.Flags = {
  MelonCommander.UnitFlags.Ground
}

engineer.Category = MelonCommander.UnitCategory.Units

engineer.Healable = false
engineer.CanBeTurret = false

engineer.Buildable = true
engineer.BuildCost = 2500
engineer.BuildTime = 40.0

engineer.SpawnOffset = Vector(0, 0, 5)

engineer.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

local function onEngineerInteract(ent, data)
  local deployedIdentifier = MelonCommander.Expansions.Base.Unit.EngineerDeployed

  local deployedTemplate = MelonCommander.Units[deployedIdentifier]
  if deployedTemplate == nil then return false end

  local deployed = MelonCommander.PurchaseUnit(ent:GetUnitOwner(), deployedIdentifier, 0)
  if deployed == NULL then return end
  
  local mins = ent:WorldSpaceAABB()
  local spawnPos = ent:GetPos()
  spawnPos.z = mins.z

  local spawnAngle = ent:GetAngles()

  MelonCommander.AdjustPlacingUnit(deployed, deployedTemplate, spawnPos, spawnAngle, true)

  ent:Remove()
end

engineer.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/Mechanics/gears2/vert_24t1.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    Upright = true,
    AngularDamping = 10,
    PhysProp = {
      GravityToggle = true,
      Material = "ice"
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 150,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Interactable, {
    OnInteract = onEngineerInteract,
    InteractSound = "ambient/machines/hydraulic_1.wav"
  })
}

