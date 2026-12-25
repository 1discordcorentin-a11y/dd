-- oink.industries
-- lua source: lua/melon_commander/client/ai.lua
function MelonCommander.RequestBotAdd()
  net.Start(MelonCommander.Net.RequestBotAdd)
  net.SendToServer()
end

function MelonCommander.RequestBotRemove(botPlyIdentifier)
  net.Start(MelonCommander.Net.RequestBotRemove)
  net.WriteString(botPlyIdentifier)
  net.SendToServer()
end

