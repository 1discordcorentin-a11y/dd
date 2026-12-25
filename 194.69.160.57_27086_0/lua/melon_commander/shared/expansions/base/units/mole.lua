-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/mole.lua
local mole = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Mole
)

mole.DisplayName = "Mole"
mole.Description = [[
  An unarmed unit that an be interacted with to self-destruct and leave a Tunnel Network Entrance after itself.
  Tunnel Networks allow you to transport your units to other Entrances on the battlefield in an instant.
  
  Engineer that was heavily genetically modified to mine dirt.
]]

mole.Flags = {
  MelonCommander.UnitFlags.Ground
}

mole.Category = MelonCommander.UnitCategory.Units

mole.Healable = false
mole.CanBeTurret = false

mole.Buildable = true
mole.BuildCost = 500
mole.BuildTime = 20.0

mole.ShouldFaceMoveTarget = true

mole.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

local function onMoleInteract(ent, data)
  local tunnelNetworkIdentifier = MelonCommander.Expansions.Base.Unit.TunnelNetwork

  local tunnelNetworkTemplate = MelonCommander.Units[tunnelNetworkIdentifier]
  if tunnelNetworkTemplate == nil then return false end

  local tunnelNetwork = MelonCommander.PurchaseUnit(ent:GetUnitOwner(), tunnelNetworkIdentifier, 0)
  if tunnelNetwork == NULL then return end
  
  local mins = ent:WorldSpaceAABB()
  local spawnPos = ent:GetPos()
  spawnPos.z = mins.z

  local spawnAngle = ent:GetAngles()

  MelonCommander.AdjustPlacingUnit(tunnelNetwork, tunnelNetworkTemplate, spawnPos, spawnAngle, true)

  ent:Remove()
end

mole.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/Shovel01a.mdl",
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
    MaxHealth = 20,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Interactable, {
    OnInteract = onMoleInteract,
    InteractSound = "npc/footsteps/softshoe_generic6.wav"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Stealth, {
    StealthDelay = 5.0
  })
}

