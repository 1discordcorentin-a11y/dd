-- oink.industries
-- lua source: addons/limule/lua/limule/perm/sh_groups.lua
--[[ Rangs du serveur, des deux côtés : ceux de l'admin mod (SAM, ULX, sAdmin, ServerGuard, xAdmin, FAdmin) et de CAMI,
     plus user / admin / superadmin. Sert au champ de config « rank » et aux pages d'admin.
       Limule.Perm.Groups()          -> { "admin", "superadmin", "user", "vip", ... } (triés)
       Limule.Perm.IsGroupName(s)    -> true si s peut être un nom de rang (lettres, chiffres, _ - . espace, 64 max) ]]--

Limule.Perm = Limule.Perm or {}
local P = Limule.Perm

local BASE = { "user", "admin", "superadmin" }

local function addKeys(out, t)
    if not istable(t) then return end
    for k, v in pairs(t) do
        if isstring(k) then out[k] = true
        elseif isstring(v) then out[v] = true
        elseif istable(v) and isstring(v.name) then out[v.name] = true end
    end
end

-- Chaque source dans un pcall : un admin mod à moitié chargé ne doit pas casser la liste.
local SOURCES = {
    function(out) if CAMI and CAMI.GetUsergroups then addKeys(out, CAMI.GetUsergroups()) end end,
    function(out) if ULib and ULib.ucl then addKeys(out, ULib.ucl.groups) end end,
    function(out) if sam and sam.ranks and sam.ranks.get_ranks then addKeys(out, sam.ranks.get_ranks()) end end,
    function(out) if sAdmin then addKeys(out, sAdmin.usergroups) end end,
    function(out) if serverguard and serverguard.ranks then addKeys(out, serverguard.ranks.stored or serverguard.ranks) end end,
    function(out) if xAdmin and xAdmin.Groups then addKeys(out, xAdmin.Groups) end end,
    function(out) if FAdmin and FAdmin.Access then addKeys(out, FAdmin.Access.Groups) end end,
}

function P.IsGroupName(s)
    return isstring(s) and s ~= "" and #s <= 64 and string.match(s, "^[%w_%-%. ]+$") ~= nil
end

function P.Groups()
    local set = {}
    for _, g in ipairs(BASE) do set[g] = true end
    for _, src in ipairs(SOURCES) do pcall(src, set) end
    local out = {}
    for g in pairs(set) do
        if P.IsGroupName(g) then out[#out + 1] = g end
    end
    table.sort(out)
    return out
end

