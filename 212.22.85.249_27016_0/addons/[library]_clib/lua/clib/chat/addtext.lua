-- oink.industries
-- lua source: addons/[library]_clib/lua/clib/chat/addtext.lua
--[[
Purpose:
    Adds `chat.AddText` serverside. Isn't that cool?

    Don't see reasons to spam `util.AddNetworkString` just to chat something.

Additions:
    - `chat.RemoteAddText(receivers, ...)`
    - `chat.RemoteAddTextBroadcast(...)`
    - `chat.RemoteAddTextOmit(omitReceivers, ...)`
    - `net.WriteRemoteChatAddText(...)`
    - `net.ReadRemoteChatAddText()`
]]

AddCSLuaFile()

---@alias CLib.RemoteAddTextArg string|Color|number|any

CLib.NET_CHATADDTEXT = "clib_chataddtext"

CLib.ADDTEXT_TYPE_COLOR = 0
CLib.ADDTEXT_TYPE_STRING = 1
CLib.ADDTEXT_TYPE_NUMBER = 2
CLib.ADDTEXT_TYPE_FLOAT = 3
CLib.ADDTEXT_TYPE_ANY = 4
CLib.ADDTEXT_TYPE__BITS = 3
CLib.ADDTEXT_TYPE__ARGC = 8 -- net.WriteUInt(count, <bits>)

AddCSLuaFile("_addtext/cl_init.lua")

if CLIENT then
    include("_addtext/cl_init.lua")
else -- SERVER
    include("_addtext/sv_init.lua")
end

