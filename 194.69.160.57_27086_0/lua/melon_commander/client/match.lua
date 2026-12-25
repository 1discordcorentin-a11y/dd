-- oink.industries
-- lua source: lua/melon_commander/client/match.lua
function MelonCommander.GetMatchPassedSeconds()
  return CurTime() - MelonCommander.Match.StartedAt
end

function MelonCommander.RequestMatchStart()
  net.Start(MelonCommander.Net.StartGameNetMessage)
  net.SendToServer()
end
