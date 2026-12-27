-- oink.industries
-- lua source: @militaryrp/gamemode/modules/chat/sh_chat.lua
ParadoxMRP.Chat = ParadoxMRP.Chat or {}

local Chat = ParadoxMRP.Chat

Chat.Channels = {
ic = {id = "ic", label = "RP", tag = "RP", tab = "rp", color = Color(241, 240, 234), range = 250},
whisper = {
id = "whisper", label = "Chuchoter", tag = "CHUCHOTER", tab = "rp",
color = Color(185, 200, 214), range = 90, delay = 1.5,
},
yell = {
id = "yell", label = "Crier", tag = "CRI", tab = "rp",
color = Color(237, 176, 130), range = 550, delay = 1.5,
},
me = {
id = "me", label = "Action", tag = "ACTION", tab = "rp",
color = Color(222, 197, 139), range = 250, delay = 1.5,
},
["do"] = {
id = "do", label = "Situation", tag = "SITUATION", tab = "rp",
color = Color(165, 197, 172), range = 250,
},
radio = {id = "radio", label = "Radio", tag = "RADIO", tab = "radio", color = Color(138, 196, 236)},
ooc = {id = "ooc", label = "OOC", tag = "OOC", tab = "ooc", color = Color(179, 181, 182), delay = 1.5},
looc = {id = "looc", label = "LOOC", tag = "LOOC", tab = "ooc", color = Color(155, 181, 204), range = 250},
advert = {
id = "advert", label = "Annonce", tag = "ANNONCE", tab = "rp",
color = Color(231, 197, 114), delay = 1.5,
},
pm = {id = "pm", label = "MP", tag = "MP", tab = "ooc", color = Color(214, 178, 224), delay = 1.5},
staff = {id = "staff", label = "Staff", tag = "STAFF", tab = "staff", color = Color(237, 143, 131)},
system = {id = "system", label = "Système", tag = "SYSTÈME", tab = "all", color = Color(231, 197, 114)},
}

Chat.ChannelCommands = {
["/ooc"] = "ooc", ["//"] = "ooc", ["/a"] = "ooc", ["/hrp"] = "ooc",
["/looc"] = "looc", [".//"] = "looc",
["/staff"] = "staff", ["@"] = "staff", ["/pm"] = "pm",
["/me"] = "me", ["/do"] = "do", ["/w"] = "whisper", ["/y"] = "yell",
["/radio"] = "radio", ["/r"] = "radio", ["/advert"] = "advert",
}

Chat.Emojis = {
[":salut:"] = "o7",
[":check:"] = "✓",
[":cross:"] = "✕",
[":star:"] = "★",
[":warn:"] = "⚠",
[":radio:"] = "(( ))",
}

Chat.Commands = {
"/me", "/do", "/w", "/y", "/ooc", "//", "/a", "/hrp", "/looc", ".//",
"/radio", "/r", "/advert", "/pm", "/mrbs", "/promote", "/demote",
"/niveau", "/xp", "/minimap", "/logistique", "/tenue", "/pb", "/warns",
"/surrender", "/ticket", "/tickets", "/logs", "/supervision", "/karma",
}

function Chat.ApplyEmojis(text)
if not isstring(text) then return "" end
local out = text
for token, glyph in pairs(Chat.Emojis) do
out = string.Replace(out, token, glyph)
end
return out
end

