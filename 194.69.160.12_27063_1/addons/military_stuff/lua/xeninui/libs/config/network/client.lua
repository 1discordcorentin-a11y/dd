-- oink.industries
-- lua source: addons/military_stuff/lua/xeninui/libs/config/network/client.lua
net.Receive("Xenin.RequestConfig", function(len, ply)
  local selector = net.ReadString()
  local len = net.ReadUInt(32)
  local tbl = von.deserialize(net.ReadData(len))

  XeninUI.Config:set(selector, tbl)
end)

