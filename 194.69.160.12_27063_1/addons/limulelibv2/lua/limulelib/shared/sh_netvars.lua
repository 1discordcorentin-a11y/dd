-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_netvars.lua
--[[ LimuleLib v2 — variables réseau (wrapper NW2).
     Une API uniforme pour synchroniser une valeur serveur -> clients, sans
     jongler avec SetNW2Int/Float/String/Bool/... et avec support des tables.

       -- serveur
       LimuleLib.Net.SetVar(ent, "materials", 500)
       LimuleLib.Net.SetGlobal("front_status", "ATTAQUE")
       -- partout
       local m = LimuleLib.Net.GetVar(ent, "materials", 0)
       -- client : réagir au changement
       LimuleLib.Net.OnVarChange(ent, "materials", function(e, old, new) ... end)
       LimuleLib.Net.OnGlobalChange("front_status", function(new) ... end)

     Passe par NW2String + JSON, donc late-join sync gratuit. Pour de gros
     volumes ou du haut-débit, préfère `net` brut. ]]

LimuleLib = LimuleLib or {}
LimuleLib.Net = LimuleLib.Net or {}

local PREFIX = "ll_" -- petit namespace pour ne pas heurter le NW2 brut d'autres addons

local encode = LimuleLib.JSON.EncodeValue
local decode = LimuleLib.JSON.DecodeValue

-- === Variables d'entité ====================================================

-- (serveur) Définit une variable réseau sur une entité, visible par tous les clients.
function LimuleLib.Net.SetVar(ent, key, value)
    if not IsValid(ent) then return end
    ent:SetNW2String(PREFIX .. key, encode(value))
end

function LimuleLib.Net.GetVar(ent, key, default)
    if not IsValid(ent) then return default end
    local v = decode(ent:GetNW2String(PREFIX .. key, ""))
    if v == nil then return default end
    return v
end

-- Callback au changement : fn(ent, old, new). 1 callback par (entité, clé).
function LimuleLib.Net.OnVarChange(ent, key, fn)
    if not IsValid(ent) then return end
    ent:SetNW2VarProxy(PREFIX .. key, function(e, _, old, new)
        fn(e, decode(old), decode(new))
    end)
end

-- === Variables globales ====================================================

function LimuleLib.Net.SetGlobal(key, value)
    SetGlobal2String(PREFIX .. key, encode(value))
end

function LimuleLib.Net.GetGlobal(key, default)
    local v = decode(GetGlobal2String(PREFIX .. key, ""))
    if v == nil then return default end
    return v
end

if CLIENT then
    local watched = {}

    -- Callback au changement d'une variable globale : fn(new). (Surveillé en Think.)
    function LimuleLib.Net.OnGlobalChange(key, fn)
        watched[key] = { fn = fn, last = GetGlobal2String(PREFIX .. key, "") }
    end

    hook.Add("Think", "LimuleLib.Net.GlobalWatch", function()
        for key, w in pairs(watched) do
            local raw = GetGlobal2String(PREFIX .. key, "")
            if raw ~= w.last then
                w.last = raw
                w.fn(decode(raw))
            end
        end
    end)
end

