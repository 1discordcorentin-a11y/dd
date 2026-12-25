-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/factory.lua
function MelonCommander.RegisterFactory(
  identifier, 
  producedUnitIdentifier, 
  maxUnits, 
  name, 
  model, 
  health, 
  produceOffset, 
  autoRallyDistance
)
  local producedUnitTemplate = MelonCommander.Units[producedUnitIdentifier]
  if producedUnitTemplate == nil then return nil end

  local factory = MelonCommander.RegisterUnitTemplate(identifier)

  factory.DisplayName = name
  factory.Description = "This building will produce up to "..maxUnits.." alive "..producedUnitTemplate.DisplayName.." once every "..producedUnitTemplate.BuildTime.." seconds for half the price."

  factory.Category = MelonCommander.UnitCategory.Buildings

  factory.Flags = {
    MelonCommander.UnitFlags.Ground,
    MelonCommander.UnitFlags.Building
  }

  local cost = math.floor((maxUnits * producedUnitTemplate.BuildCost) * 1.5)
  local time = math.floor((maxUnits * producedUnitTemplate.BuildTime) * 0.85)

  factory.Buildable = true
  factory.BuildCost = cost
  factory.BuildTime = time
  factory.CanBeTurret = false

  factory.SpaceRequired = 25.0
  factory.SpawnOffset = Vector(0, 0, 0)

  factory.Healable = false
  factory.Selectable = true

  factory.CanSetRallyPoint = true

  factory.Components = {
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
      Model = model,
      Material = "models/debug/debugwhite"
    }),
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
      MoveType = MOVETYPE_NONE,
      DisableCollisions = true
    }),
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
      MaxHealth = health,
      DeathFX = {
        Sounds = {
          "ambient/explosions/explode_1.wav",
          "ambient/explosions/explode_2.wav",
          "ambient/explosions/explode_3.wav",
          "ambient/explosions/explode_4.wav",
          "ambient/explosions/explode_5.wav",
          "ambient/explosions/explode_7.wav",
          "ambient/explosions/explode_8.wav",
          "ambient/explosions/explode_9.wav"
        },
        Effect = MelonCommander.Utility.String.Decorate("destroy_building")
      }
    }),
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Factory, {
      ProducedUnitIdentifier = producedUnitIdentifier,
      MaxUnits = maxUnits,
      ProduceOffset = produceOffset,
      AutoRallyDistance = autoRallyDistance
    }),
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Toggleable)
  }

  return factory
end

local scoutFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.ScoutFactory,
  MelonCommander.Expansions.Base.Unit.Scout,
  6,
  "Scout Factory",
  "models/props_junk/TrashBin01a.mdl",
  250
)

scoutFactory.SpawnOffset = nil

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.JetpackFactory,
  MelonCommander.Expansions.Base.Unit.Jetpack,
  5,
  "Jetpack Factory",
  "models/hunter/tubes/tube1x1x2.mdl",
  300.0
)

local marineFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.MarineFactory,
  MelonCommander.Expansions.Base.Unit.Marine,
  4,
  "Marine Factory",
  "models/props_c17/FurnitureWashingmachine001a.mdl",
  450.0,
  nil,
  100.0
)

marineFactory.SpawnOffset = nil

local medicFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.MedicFactory,
  MelonCommander.Expansions.Base.Unit.Medic,
  2,
  "Medic Factory",
  "models/props_combine/health_charger001.mdl",
  250.0
)

medicFactory.SpawnOffset = nil

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.BombFactory,
  MelonCommander.Expansions.Base.Unit.Bomb,
  3,
  "Bomb Factory",
  "models/props_wasteland/gaspump001a.mdl",
  300.0,
  nil,
  80.0
)

local gunnerFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.GunnerFactory,
  MelonCommander.Expansions.Base.Unit.Gunner,
  3,
  "Gunner Factory",
  "models/props_wasteland/controlroom_storagecloset001a.mdl",
  500.0,
  Vector(0.0, 0, 10.0),
  100.0
)

gunnerFactory.SpawnOffset = nil

local laserScoutFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.LaserScoutFactory,
  MelonCommander.Expansions.Base.Unit.LaserScout,
  6,
  "Laser Scout Factory",
  "models/props_junk/TrashBin01a.mdl",
  250
)

laserScoutFactory.SpawnOffset = nil

local rangerFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.RangerFactory,
  MelonCommander.Expansions.Base.Unit.Ranger,
  4,
  "Ranger Factory",
  "models/props_wasteland/controlroom_storagecloset001a.mdl",
  500.0,
  Vector(0.0, 0, 10.0),
  100.0
)

rangerFactory.SpawnOffset = nil

local sniperFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.SniperFactory,
  MelonCommander.Expansions.Base.Unit.Sniper,
  2,
  "Sniper Factory",
  "models/props_wasteland/controlroom_filecabinet002a.mdl",
  450.0,
  nil,
  70.0
)

sniperFactory.SpawnOffset = nil

local laserSniperFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.LaserSniperFactory,
  MelonCommander.Expansions.Base.Unit.LaserSniper,
  2,
  "Laser Sniper Factory",
  "models/props_wasteland/controlroom_filecabinet002a.mdl",
  450.0,
  nil,
  70.0
)

laserSniperFactory.SpawnOffset = nil

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.MissileFactory,
  MelonCommander.Expansions.Base.Unit.Missile,
  3,
  "Missile Factory",
  "models/props_wasteland/kitchen_fridge001a.mdl",
  600.0,
  nil,
  150.0
)

local shotgunnerFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.ShotgunnerFactory,
  MelonCommander.Expansions.Base.Unit.Shotgunner,
  4,
  "Shotgunner Factory",
  "models/props_wasteland/laundry_dryer002.mdl",
  550.0,
  Vector(0.0, 0, 10.0),
  80.0
)

shotgunnerFactory.SpawnOffset = nil

local mortarFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.MortarFactory,
  MelonCommander.Expansions.Base.Unit.Mortar,
  2,
  "Mortar Factory",
  "models/props_wasteland/laundry_dryer001.mdl",
  600.0,
  Vector(0.0, 0, 10.0),
  125.0
)

mortarFactory.SpawnOffset = nil

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.FlakFactory,
  MelonCommander.Expansions.Base.Unit.Flak,
  2,
  "Flak Factory",
  "models/props_forest/furnace01.mdl",
  450.0,
  nil,
  100.0
)

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.BomberFactory,
  MelonCommander.Expansions.Base.Unit.Bomber,
  2,
  "Bomber Factory",
  "models/phxtended/trieq2x2x2solid.mdl",
  700.0
)

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.FighterFactory,
  MelonCommander.Expansions.Base.Unit.Fighter,
  3,
  "Fighter Factory",
  "models/phxtended/trieq1x1x1solid.mdl",
  500.0
)

local assaultJetpackFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.AssaultJetpackFactory,
  MelonCommander.Expansions.Base.Unit.AssaultJetpack,
  5,
  "Assault Jetpack Factory",
  "models/hunter/tubes/tube2x2x+.mdl",
  700.0
)

assaultJetpackFactory.SpawnOffset = nil

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.MothershipFactory,
  MelonCommander.Expansions.Base.Unit.Mothership,
  2,
  "Mothership Factory",
  "models/props_phx/construct/metal_wire2x2x2b.mdl",
  1000.0
)

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.KingFighterFactory,
  MelonCommander.Expansions.Base.Unit.KingFighter,
  4,
  "King Fighter Factory",
  "models/phxtended/trieq1x1x1solid.mdl",
  600.0
)

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.SupersonicBomberFactory,
  MelonCommander.Expansions.Base.Unit.SupersonicBomber,
  2,
  "Supersonic Bomber Factory",
  "models/phxtended/tri2x1x2.mdl",
  800.0
)

local stealthScoutFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.StealthScoutFactory,
  MelonCommander.Expansions.Base.Unit.StealthScout,
  6,
  "Stealth Scout Factory",
  "models/props_junk/TrashBin01a.mdl",
  250
)

stealthScoutFactory.SpawnOffset = nil

local voidChargeFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.VoidChargeFactory,
  MelonCommander.Expansions.Base.Unit.VoidCharge,
  6,
  "Void Charge Factory",
  "models/props_combine/tprotato2.mdl",
  200.0
)

voidChargeFactory.SpawnOffset = nil

local battleMedicFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.BattleMedicFactory,
  MelonCommander.Expansions.Base.Unit.BattleMedic,
  3,
  "Battle Medic Factory",
  "models/props_combine/health_charger001.mdl",
  220.0
)

battleMedicFactory.SpawnOffset = nil

local combatShotgunnerFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.CombatShotgunnerFactory,
  MelonCommander.Expansions.Base.Unit.CombatShotgunner,
  4,
  "Combat Shotgunner Factory",
  "models/props_wasteland/laundry_dryer002.mdl",
  600.0,
  Vector(50.0, 0, 10.0)
)

combatShotgunnerFactory.SpawnOffset = nil

local gasMortarFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.GasMortarFactory,
  MelonCommander.Expansions.Base.Unit.GasMortar,
  2,
  "Gas Mortar Factory",
  "models/props_wasteland/laundry_dryer001.mdl",
  500.0,
  Vector(0.0, 0, 10.0),
  125.0
)

gasMortarFactory.SpawnOffset = nil

local mammothFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.MammothFactory,
  MelonCommander.Expansions.Base.Unit.Mammoth,
  3,
  "Mammoth Factory",
  "models/props_wasteland/controlroom_storagecloset001a.mdl",
  600.0,
  Vector(50.0, 0, 10.0)
)

mammothFactory.SpawnOffset = nil

local guardianFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.GuardianFactory,
  MelonCommander.Expansions.Base.Unit.Guardian,
  4,
  "Guardian Factory",
  "models/props_wasteland/controlroom_storagecloset001a.mdl",
  550.0,
  Vector(0.0, 0, 10.0),
  100.0
)

guardianFactory.SpawnOffset = nil

local heavyMortarFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.HeavyMortarFactory,
  MelonCommander.Expansions.Base.Unit.HeavyMortar,
  3,
  "Heavy Mortar Factory",
  "models/props_wasteland/laundry_dryer001.mdl",
  700.0,
  Vector(0.0, 0, 10.0),
  150.0
)

heavyMortarFactory.SpawnOffset = nil

local earthshakerFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.EarthshakerFactory,
  MelonCommander.Expansions.Base.Unit.Earthshaker,
  2,
  "Earthshaker Factory",
  "models/props_wasteland/laundry_dryer001.mdl",
  1000.0,
  Vector(0.0, 0, 10.0),
  150.0
)

earthshakerFactory.SpawnOffset = nil

local lightMortarFactory = MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.LightMortarFactory,
  MelonCommander.Expansions.Base.Unit.LightMortar,
  3,
  "Light Mortar Factory",
  "models/props_interiors/VendingMachineSoda01a.mdl",
  500.0,
  Vector(0.0, 0, 10.0),
  100.0
)

lightMortarFactory.SpawnOffset = nil

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.AdvancedFlakFactory,
  MelonCommander.Expansions.Base.Unit.AdvancedFlak,
  3,
  "Advanced Flak Factory",
  "models/props_forest/furnace01.mdl",
  525.0,
  nil,
  100.0
)

MelonCommander.RegisterFactory(
  MelonCommander.Expansions.Base.Unit.HighExplosiveBombFactory,
  MelonCommander.Expansions.Base.Unit.HighExplosiveBomb,
  3,
  "High Explosive Bomb Factory",
  "models/props_wasteland/gaspump001a.mdl",
  500.0
)
