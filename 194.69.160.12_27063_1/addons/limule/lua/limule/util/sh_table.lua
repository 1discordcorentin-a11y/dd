-- oink.industries
-- lua source: addons/limule/lua/limule/util/sh_table.lua
-- Petits outils de tables que GMod n'a pas (table.Copy, table.Merge, table.Count existent déjà).

Limule.Table = Limule.Table or {}
local T = Limule.Table

-- Clés triées (nombres avant chaînes), pour parcourir dans un ordre stable.
function T.SortedKeys(t)
    local keys = table.GetKeys(t)
    table.sort(keys, function(a, b)
        local ta, tb = type(a), type(b)
        if ta ~= tb then return ta < tb end
        if ta == "number" or ta == "string" then return a < b end
        return tostring(a) < tostring(b)
    end)
    return keys
end

-- { a = { b = "x" } } -> { ["a.b"] = "x" }
function T.Flatten(t, sep, prefix, out)
    sep, out = sep or ".", out or {}
    for k, v in pairs(t) do
        local key = prefix and (prefix .. sep .. tostring(k)) or tostring(k)
        if istable(v) and not IsColor(v) then
            T.Flatten(v, sep, key, out)
        else
            out[key] = v
        end
    end
    return out
end

-- Égalité en profondeur (sans suivre les métatables).
function T.DeepEqual(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end

    for k, v in pairs(a) do
        if not T.DeepEqual(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

