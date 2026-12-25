-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/model_draw.lua
local modelDraw = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.ModelDraw
)

modelDraw.BuildingMaterial = "models/wireframe"

modelDraw.SharedInitialize = function(ent, data)
  data.Scale = data.Scale or 1

  ent:SetModelScale(data.Scale)  
end

modelDraw.ServerInitialize = function(ent, data)
  data.Model = data.Model or "models/error.mdl"
  data.Material = data.Material or ""

  ent:SetModel(data.Model)

  local unitState = ent:GetUnitState()
  if unitState == nil then return end

  if unitState.buildTakesTime then
    ent:SetMaterial(modelDraw.BuildingMaterial)
  else
    ent:SetMaterial(data.Material)
  end
end

modelDraw.ServerThink = function(ent, data)
  if ent:IsFinishedBuilding() then
    if ent:GetMaterial() == modelDraw.BuildingMaterial then
      ent:SetMaterial(data.Material)
    end
  end
end

modelDraw.Draw = function(ent, data)
  ent:DrawModel()
end

