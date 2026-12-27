-- oink.industries
-- lua source: @paradox/gamemode/librairies/types/sh_accessors.lua
function Paradox._internalState.RegisterVar(meta, variables, storageKey, name, dataType, options, baseMeta)
assert(isstring(name) and #name <= 64 and name:match("^[a-zA-Z_][a-zA-Z0-9_]*$"),
"Variable name must be a Lua identifier (max 64 characters)")
assert(istable(dataType) and isnumber(dataType.luaType)
and isfunction(dataType.write) and isfunction(dataType.read), "Invalid variable type")
options = options or {}
assert(istable(options), "Variable options must be a table")
assert(isbool(options.nullable), "nullable must be a boolean for variable " .. name)
assert(options.nullable == (options.defaultValue == nil),
"Nullable variables default to nil; non-nullable variables require a default: " .. name)
assert(options.defaultValue == nil or TypeID(options.defaultValue) == dataType.luaType,
"Invalid default value for variable " .. name)

if options.saveSQL == nil then options.saveSQL = false end
if options.saveSQL ~= false then
local sql = options.saveSQL
assert(istable(sql), "saveSQL must be false or a table for variable " .. name)
sql.type = sql.type or dataType.sqlType
assert(isstring(sql.type) and sql.type:find("%S"), "Missing SQL type for variable " .. name)
assert(isstring(sql.date) and sql.date:match("^%d%d%d%d%d%d%d%d$") and sql.date ~= "00000000",
"saveSQL.date must use a new YYYYMMDD migration date for variable " .. name)
if sql.decode == nil then sql.decode = dataType.fromSQL end
assert((sql.encode == nil or isfunction(sql.encode)) and (sql.decode == nil or isfunction(sql.decode)),
"SQL encode/decode must be functions for variable " .. name)
end

local suffix = name:sub(1, 1):upper() .. name:sub(2)
local getter, setter = "Get" .. suffix, "Set" .. suffix
assert(variables[name] or (meta[getter] == nil and meta[setter] == nil
and (not baseMeta or (baseMeta[getter] == nil and baseMeta[setter] == nil))),
"Variable accessor already exists: " .. suffix)

assert(options.onChanged == nil or isfunction(options.onChanged), "Invalid variable callback")
options.name = name
options.type = dataType
options.getter = getter
variables[name] = options

meta[getter] = function(self)
self[storageKey] = self[storageKey] or {}
local value = self[storageKey][name]
if value == nil then
local default = options.defaultValue
value = istable(default) and table.Copy(default) or default
self[storageKey][name] = value
end
return value
end

meta[setter] = function(self, value)
assert((value == nil and options.nullable) or (value ~= nil and TypeID(value) == dataType.luaType),
"Invalid value for variable " .. name)
local oldValue = meta[getter](self)
self[storageKey][name] = value
value = meta[getter](self)
if not SERVER or (value == oldValue and not istable(value)) then return end
if options.onChanged then options.onChanged(self, value, oldValue) end
self:_syncVar(name, value)
if options.saveSQL then self:_saveVar(name, value) end
end

return options
end

