-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/listening_outpost.lua
local listeningOutpost = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.ListeningOutpost
)

listeningOutpost.DisplayName = "Listening Outpost"
listeningOutpost.Description = [[
  Self-assembling Outpost with Radar capabilities. Can be interacted with to self-destruct and leave a 
  small Outpost.

  — Machine is credit to team!
]]

listeningOutpost.Flags = {
  MelonCommander.UnitFlags.Ground
}

listeningOutpost.Category = MelonCommander.UnitCategory.Units

listeningOutpost.Healable = false
listeningOutpost.CanBeTurret = false

listeningOutpost.Buildable = true
listeningOutpost.BuildCost = 2500
listeningOutpost.BuildTime = 40.0

listeningOutpost.SpawnOffset = Vector(0, 0, 0)

listeningOutpost.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

local function onListeningOutpostInteract(ent, data)
  local deployedIdentifier = MelonCommander.Expansions.Base.Unit.ListeningOutpostDeployed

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

listeningOutpost.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/gears/spur36.mdl",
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
    OnInteract = onListeningOutpostInteract,
    InteractSound = "ambient/machines/hydraulic_1.wav"
  })
}

