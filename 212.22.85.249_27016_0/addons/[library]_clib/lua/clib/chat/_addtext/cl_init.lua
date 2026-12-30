-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/chat/_addtext/cl_init.lua
---@type { [integer]?: fun(): any }
local netTypeReaders = {
    [CLib.ADDTEXT_TYPE_COLOR] = function()
        return net.ReadColor(false)
    end,
    [CLib.ADDTEXT_TYPE_STRING] = net.ReadString,
    [CLib.ADDTEXT_TYPE_NUMBER] = function()
        return net.ReadUInt(32)
    end,
    [CLib.ADDTEXT_TYPE_FLOAT] = net.ReadFloat,
    [CLib.ADDTEXT_TYPE_ANY] = net.ReadType,
}

--- [Module: "chat/addtext"]
---@return CLib.RemoteAddTextArg[]
function net.ReadRemoteChatAddText()
    local cnt = net.ReadUInt(CLib.ADDTEXT_TYPE__ARGC)
    local out = {}

    for i = 1, cnt do
        local t = net.ReadUInt(CLib.ADDTEXT_TYPE__BITS) --[[@as integer]]

        local reader = netTypeReaders[t]

        if not reader then
            error("Got unknown type " .. t .. " while reading")
        end

        out[i] = reader()
    end

    return out
end

net.Receive(CLib.NET_CHATADDTEXT, function()
    chat.AddText(unpack(net.ReadRemoteChatAddText()))
end)

