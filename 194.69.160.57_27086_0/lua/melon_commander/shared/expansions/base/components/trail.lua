-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/trail.lua
local trail = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Trail
)

trail.ServerInitialize = function(ent, data)
  data.Trail = data.Trail or ""
  data.Color = data.Color or ent:GetColor()
  data.StartWidth = data.StartWidth or 1
  data.EndWidth = data.EndWidth or 1
  data.LifeTime = data.LifeTime or 1

  if data.Trail == "" then return end

  local textureRes = 1 / (data.StartWidth / data.EndWidth) * 0.5
  util.SpriteTrail(ent, 0, data.Color, false, data.StartWidth, data.EndWidth, data.LifeTime, textureRes, data.Trail)
end

