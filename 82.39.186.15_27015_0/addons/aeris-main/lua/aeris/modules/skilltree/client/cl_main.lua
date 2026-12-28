-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/skilltree/client/cl_main.lua
local MAX_SLOTS = 4

function Aeris.Skilltree:SendLoadout(tLoadout)
    net.Start("Aeris.Skilltree:SaveLoadout")
    for i = 1, MAX_SLOTS do
        net.WriteString(tLoadout[i] or "")
    end
    net.SendToServer()
end

net.Receive("Aeris.Skilltree:SyncLoadout", function()
    local tLoadout = {}
    for i = 1, MAX_SLOTS do
        tLoadout[i] = net.ReadString()
    end

    LocalPlayer().AerisSkilltreeLoadout = tLoadout
    hook.Run("Aeris.Skilltree:LoadoutSynced", tLoadout)
end)

