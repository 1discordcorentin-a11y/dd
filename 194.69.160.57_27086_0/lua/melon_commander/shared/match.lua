-- oink.industries
-- lua source: lua/melon_commander/shared/match.lua
-- Match holds the match state.
MelonCommander.Match = MelonCommander.Match or {
  IsActive = false,
  IsPaused = false,

  -- Time in seconds at which this match has begun
  StartedAt = 0,

  -- Current time, for game logic
  CurTime = 0
}

function MelonCommander.IsPlaying()
  return MelonCommander.Match.IsActive and not MelonCommander.Match.IsPaused
end

function MelonCommander.IncrementCurTime()
  MelonCommander.Match.CurTime = MelonCommander.Match.CurTime + FrameTime()
end

function MelonCommander.GetStartingPositions()
  local positionEnts = ents.FindByClass("ent_melon_commander_starting_position")
  local result = {}

  for k, v in ipairs(positionEnts) do
    table.insert(result, v:GetStartingPositionName())
  end

  return result
end
