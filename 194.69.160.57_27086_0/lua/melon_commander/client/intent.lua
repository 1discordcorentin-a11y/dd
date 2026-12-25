-- oink.industries
-- lua source: lua/melon_commander/client/intent.lua
-- What does the player want to do right now?
MelonCommander.LocalPlayerIntent = MelonCommander.LocalPlayerIntent or MelonCommander.CreatePlayerIntent()

-- Ghost entity for placing units
MelonCommander.GhostUnit = NULL

local sellTextColor = Color(50, 255, 50)
local repairTextColor = Color(240, 200, 50)

-- Clientside logic for players intents
MelonCommander.PlayerIntentImplementation = {
  [MelonCommander.PlayerIntentKind.PlaceUnitAtCrosshair] = {
    ClientThink = function(intent) end,

    DrawHUD = function(intent)
      local unitTemplate = MelonCommander.Units[intent.Parameters.UnitIdentifier]
      if unitTemplate == nil then return end

      local unitName = unitTemplate.DisplayName
      local unitPrice = unitTemplate.BuildCost
      local asTurret = MelonCommander.GetClientConVar("TurretMode"):GetBool() and unitTemplate.CanBeTurret
      local asTurretText = asTurret and " as turret " or " "
      local color = asTurret and Color(255, 200, 0) or color_white

      if asTurret then unitPrice = math.floor(unitPrice * 0.75) end

      local text = "Placing: "..unitName..asTurretText.."(-"..tostring(unitPrice)..")"
      MelonCommander.DrawTextUnderCrosshair(text, color)

      return true
    end
  },
  [MelonCommander.PlayerIntentKind.IssueUnitOrder] = {
    ClientThink = function(intent)
      -- Waypoint mode

      local shiftDown = input.IsKeyDown(KEY_LSHIFT)
      local shouldReplicate = false
      
      if shiftDown and intent.Parameters.ClearRallyPoints then
        intent.Parameters.ClearRallyPoints = false
        shouldReplicate = true
      elseif not shiftDown and not intent.Parameters.ClearRallyPoints then
        intent.Parameters.ClearRallyPoints = true
        shouldReplicate = true
      end
      
      -- Maintain formation

      local altDown = input.IsKeyDown(KEY_LALT)
      
      if altDown and not intent.Parameters.MaintainFormation then
        intent.Parameters.MaintainFormation = true
        shouldReplicate = true
      elseif not altDown and intent.Parameters.MaintainFormation then
        intent.Parameters.MaintainFormation = false
        shouldReplicate = true
      end


      -- Direct move

      local ctrlDown = input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)

      if ctrlDown and not intent.Parameters.ForceDirectMove then
        intent.Parameters.ForceDirectMove = true
        shouldReplicate = true
      elseif not ctrlDown and intent.Parameters.ForceDirectMove then
        intent.Parameters.ForceDirectMove = false
        shouldReplicate = true
      end

      if shouldReplicate then
        MelonCommander.ReplicateLocalPlayerIntent()
      end
    end,

    DrawHUD = function(intent)
      local modes = {}
      
      if not intent.Parameters.ClearRallyPoints then
        table.insert(modes, "Waypoint mode")
      end
      
      if intent.Parameters.MaintainFormation then
        table.insert(modes, "Maintain formation")
      end

      if intent.Parameters.ForceDirectMove then
        table.insert(modes, "Direct move")
      end

      if #modes == 0 then return end

      local text = table.concat(modes, " + ")
      MelonCommander.DrawTextUnderCrosshair(text, color_white)

      return true
    end
  },
  [MelonCommander.PlayerIntentKind.FireSuperWeapon] = {
    ClientThink = function(intent) end,

    DrawHUD = function(intent)
      if not MelonCommander.IsEntityUnit(intent.Parameters.Entity) then
        MelonCommander.ClearIntent()
        return false
      end

      local unitTemplate = intent.Parameters.Entity:GetUnitTemplate()
      if unitTemplate == nil then return end

      local unitName = unitTemplate.DisplayName

      local text = "Firing: "..unitName
      MelonCommander.DrawTextUnderCrosshair(text, color_white)

      local eyeTrace = LocalPlayer():GetEyeTrace()
      local hitPos = eyeTrace.HitPos
      local hitEntity = eyeTrace.HitEntity

      intent.Parameters.Entity:CallComponents("DrawSuperWeaponHUD", {
        hitEntity,
        hitPos
      })

      return true
    end
  },
  [MelonCommander.PlayerIntentKind.SellUnit] = {
    ClientThink = function(intent) end,

    DrawHUD = function(intent) 
      MelonCommander.DrawTextUnderCrosshair("Selling", sellTextColor)
      return true
    end
  },
  [MelonCommander.PlayerIntentKind.RepairBuilding] = {
    ClientThink = function(intent) end,
    
    DrawHUD = function(intent) 
      MelonCommander.DrawTextUnderCrosshair("Repairing", repairTextColor)
      return true
    end
  },
}

function MelonCommander.ReplicateLocalPlayerIntent()
  if not MelonCommander.IsPlaying() then return end

  net.Start(MelonCommander.Net.UpdateIntentNetMessage)
  net.WriteTable(MelonCommander.LocalPlayerIntent)
  net.SendToServer()
end

function MelonCommander.ClearIntent()
  MelonCommander.RemoveGhostUnit()
  MelonCommander.LocalPlayerIntent = MelonCommander.CreatePlayerIntent()
end

function MelonCommander.CreateGhostUnit()
  local ent = ClientsideModel("models/error.mdl")
  ent:Spawn()
  
  MelonCommander.GhostUnit = ent
  return MelonCommander.GhostUnit
end

function MelonCommander.RemoveGhostUnit()
  if not IsValid(MelonCommander.GhostUnit) then return end

  MelonCommander.GhostUnit:Remove()
  MelonCommander.GhostUnit = NULL
end

function MelonCommander.UpdateGhostUnit()
  if not IsValid(MelonCommander.GhostUnit) then return end

  local ply = MelonCommander.GetLocalPlayer()

  if not MelonCommander.IsPlayerActive(ply) then
    MelonCommander.RemoveGhostUnit()
    return
  end

  local ghostUnit = MelonCommander.GhostUnit
  local enginePlayer = LocalPlayer()

  local unitIdentifier = ghostUnit.unitIdentifier
  if unitIdentifier == nil then return end

  local unitTemplate = MelonCommander.Units[unitIdentifier]
  if unitTemplate == nil then return end

  local eyeTrace = enginePlayer:GetEyeTrace()
  local spawnPos = eyeTrace.HitPos
  local spawnAngle = enginePlayer:EyeAngles()

  MelonCommander.AdjustPlacingUnit(ghostUnit, unitTemplate, spawnPos, spawnAngle, false)
end

function MelonCommander.BeginPlacingUnit(unitIdentifier)
  if not MelonCommander.IsPlaying() then return end
  
  if not MelonCommander.DoesUnitExist(unitIdentifier) then return end

  MelonCommander.LocalPlayerIntent = MelonCommander.CreatePlayerIntent(
    MelonCommander.PlayerIntentKind.PlaceUnitAtCrosshair,
    MelonCommander.CreatePlayerIntentParameters(
      MelonCommander.PlayerIntentKind.PlaceUnitAtCrosshair
    )
  )

  MelonCommander.LocalPlayerIntent.Parameters.UnitIdentifier = unitIdentifier

  local modelDraw = MelonCommander.GetUnitTemplateComponent(unitIdentifier, MelonCommander.Expansions.Base.Component.ModelDraw)
  if modelDraw == nil then return end

  local ply = MelonCommander.GetLocalPlayer()
  if ply == nil then return end

  local col = ply.Color:Copy()
  col.a = col.a / 2.0

  local scale = modelDraw.Parameters.Scale or 1.0
  local model = modelDraw.Parameters.Model or "models/error.mdl"

  local ghostUnit = MelonCommander.CreateGhostUnit()
  ghostUnit:SetModel(model)
  ghostUnit:SetMaterial("models/wireframe")
  ghostUnit:SetColor(col)
  ghostUnit:SetModelScale(scale)

  ghostUnit.unitIdentifier = unitIdentifier
end

function MelonCommander.BeginIssuingOrders(clearRallyPoints)
  if not MelonCommander.IsPlaying() then return end
  
  MelonCommander.LocalPlayerIntent = MelonCommander.CreatePlayerIntent(
    MelonCommander.PlayerIntentKind.IssueUnitOrder,
    MelonCommander.CreatePlayerIntentParameters(
      MelonCommander.PlayerIntentKind.IssueUnitOrder
    )
  )

  MelonCommander.LocalPlayerIntent.Parameters.ClearRallyPoints = clearRallyPoints
end

function MelonCommander.BeginSelling()
  if not MelonCommander.IsPlaying() then return end
  
  MelonCommander.LocalPlayerIntent = MelonCommander.CreatePlayerIntent(
    MelonCommander.PlayerIntentKind.SellUnit,
    MelonCommander.CreatePlayerIntentParameters(
      MelonCommander.PlayerIntentKind.SellUnit
    )
  )
end

function MelonCommander.BeginRepairing()
  if not MelonCommander.IsPlaying() then return end
  
  MelonCommander.LocalPlayerIntent = MelonCommander.CreatePlayerIntent(
    MelonCommander.PlayerIntentKind.RepairBuilding,
    MelonCommander.CreatePlayerIntentParameters(
      MelonCommander.PlayerIntentKind.RepairBuilding
    )
  )
end

