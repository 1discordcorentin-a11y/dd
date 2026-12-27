-- oink.industries
-- lua source: @paradox/gamemode/librairies/types/sh_init.lua
Paradox.Types = Paradox.Types or {}

local types = Paradox.Types

types.BOOL = {
luaType = TYPE_BOOL,
sqlType = "BOOLEAN",
fromSQL = tobool,
write = net.WriteBool,
read = net.ReadBool,
}

types.SHORT = {
luaType = TYPE_NUMBER,
sqlType = "SMALLINT",
fromSQL = tonumber,
write = function(value) net.WriteInt(value, 16) end,
read = function() return net.ReadInt(16) end,
}

types.INT = {
luaType = TYPE_NUMBER,
sqlType = "INT",
fromSQL = tonumber,
write = function(value) net.WriteInt(value, 32) end,
read = function() return net.ReadInt(32) end,
}

types.FLOAT = {
luaType = TYPE_NUMBER,
sqlType = "FLOAT",
fromSQL = tonumber,
write = net.WriteFloat,
read = net.ReadFloat,
}

types.DOUBLE = {
luaType = TYPE_NUMBER,
sqlType = "DOUBLE",
fromSQL = tonumber,
write = net.WriteDouble,
read = net.ReadDouble,
}

types.STRING = {
luaType = TYPE_STRING,
sqlType = "TEXT",
fromSQL = tostring,
write = net.WriteString,
read = net.ReadString,
}

types.TABLE = {
luaType = TYPE_TABLE,
sqlType = "TEXT",
write = net.WriteTable,
read = net.ReadTable,
}

types.BIGINT = {
luaType = TYPE_STRING,
sqlType = "BIGINT",
fromSQL = tostring,
write = net.WriteString,
read = net.ReadString,
}

types.DECIMAL = {
luaType = TYPE_STRING,
sqlType = "DECIMAL",
fromSQL = tostring,
write = net.WriteString,
read = net.ReadString,
}

