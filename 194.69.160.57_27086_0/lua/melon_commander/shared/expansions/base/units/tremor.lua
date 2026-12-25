-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/tremor.lua
local tremor = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Tremor
)

tremor.DisplayName = "Tremor"
tremor.Description = [[
  A superweapon that fires a devastating artillery barrage that causes the earth to tremble at the targeted location, dealing heavy damage to enemy buildings and pushing enemy units in random directions.
]]

tremor.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
}

tremor.Category = MelonCommander.UnitCategory.Buildings

tremor.Buildable = true

tremor.BuildCost = 6500
tremor.BuildTime = 100.0

tremor.Healable = false
tremor.Selectable = true
tremor.Sellable = true
tremor.CanBeTurret = false

tremor.SpaceRequired = 100
tremor.SpawnOffset = Vector(0, 0, 0)

tremor.TremorShellAmount = 14
tremor.TremorShellSpread = 500.0
tremor.TremorShellDamage = 35.0

local function canFireTremor(ent, enginePlayer, firePoint, fireTarget)
  return true
end

local function fireTremor(ent, enginePlayer, firePoint, fireTarget)
  local shellSpawnOffset = Vector(0, 0, 225)

  timer.Simple(7.0, function()
    if not IsValid(ent) then return end

    for i = 0, tremor.TremorShellAmount do
      local iDelayOffset = math.random(0.05, 0.1)
      local iDelay = (i * 0.5) + iDelayOffset

      timer.Simple(iDelay, function()
        if not IsValid(ent) then return end

        local xOffset = math.random(-tremor.TremorShellSpread, tremor.TremorShellSpread)
        local yOffset = math.random(-tremor.TremorShellSpread, tremor.TremorShellSpread)
        local shellFirePoint = firePoint + Vector(xOffset, yOffset, 0)

        local shell = ents.Create("ent_melon_commander_tremor_shell")

        shell:SetPos(ent:GetPos() + shellSpawnOffset)
        shell:SetAngles(Angle(-90, 0, 0))
        shell.targetPos = shellFirePoint
        shell.baseDamage = tremor.TremorShellDamage

        shell:SetOwner(ent)
        shell:Spawn()

        local shellPhysObj = shell:GetPhysicsObject()
        if not IsValid(shellPhysObj) then
          shell:Remove()
          return
        end

        local direction = shellFirePoint - ent:GetPos()
        direction:Normalize()

        ent:LobProjectile(shellFirePoint, direction, 0, 4000.0, shellPhysObj)

        MelonCommander.SystemNotification(nil, "npc/env_headcrabcanister/launch.wav")
      end)
    end
  end)
end

tremor.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_wasteland/lighthouse_fresnel_light_base.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 1500,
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.SuperWeapon, {
    ArmDelay = (60*4)+45,
    LaunchSound = "npc/overwatch/cityvoice/f_protectionresponse_5_spkr.wav",
    
    CanFire = canFireTremor,
    Fire = fireTremor,

    HintMaterial = Material("melon_commander/ui/earthquake_sw_ring.vmt"),
    HintRadius = tremor.TremorShellSpread
  })
}

