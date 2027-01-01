-- oink.industries
-- lua source: addons/lp_tirs/lua/lp_tirs/sh_tirs.lua
--[[-------------------------------------------------------------------------
    lp_tirs : partagé — types de sons et reconnaissance des armes (serveur pour les tirs des autres,
    client pour ses propres tirs)
---------------------------------------------------------------------------]]
local T = LPTirs
local cfg = T.Config

T.Noms = { "pistol", "smg1", "ar2", "buckshot", "357", "other", "explosions" }   -- 7 au plus (3 bits sur le réseau)
T.Indice = {}
for i, n in ipairs(T.Noms) do T.Indice[n] = i end

---------------------------------------------------------------- type de son d'une arme (mis en cache par classe)
local cacheType = {}
function T.TypeArme(wep, munition)
    local classe = IsValid(wep) and wep:GetClass() or ""
    if cfg.Forcer[classe] then return T.Indice[cfg.Forcer[classe]] or T.Indice.other end
    local c = cacheType[classe]
    if c then return c end
    local nom
    -- 1) type déclaré par l'arme (TFA : SWEP.Type « Pistol », « Submachine Gun », « Rifle », « Shotgun », « Sniper Rifle »…)
    local typ = IsValid(wep) and isstring(wep.Type) and string.lower(wep.Type) or ""
    if typ ~= "" then
        if string.find(typ, "revolver", 1, true) or string.find(typ, "sniper", 1, true) or string.find(typ, "designated", 1, true) then nom = "357"
        elseif string.find(typ, "shotgun", 1, true) then nom = "buckshot"
        elseif string.find(typ, "pistol", 1, true) then nom = "pistol"
        elseif string.find(typ, "submachine", 1, true) or string.find(typ, "smg", 1, true) or string.find(typ, "pdw", 1, true) then nom = "smg1"
        elseif string.find(typ, "rifle", 1, true) or string.find(typ, "machine", 1, true) or string.find(typ, "carbine", 1, true) then nom = "ar2" end
    end
    -- 2) munition
    if not nom then
        local m = string.lower(munition or "")
        if m == "" and IsValid(wep) and wep.Primary and isstring(wep.Primary.Ammo) then m = string.lower(wep.Primary.Ammo) end
        m = string.gsub(m, "[^%w]", "")                -- « 5.56x45mm » → « 556x45mm »
        if T.Indice[m] then nom = m
        elseif string.find(m, "buck") or string.find(m, "gauge") or string.find(m, "12g") or string.find(m, "shotgun") then nom = "buckshot"
        elseif string.find(m, "357") or string.find(m, "sniper") or string.find(m, "magnum") or string.find(m, "50") or string.find(m, "338") or string.find(m, "308") then nom = "357"
        elseif string.find(m, "556") or string.find(m, "545") or string.find(m, "762") or string.find(m, "ar2") or string.find(m, "rifle") then nom = "ar2"
        elseif string.find(m, "smg") or string.find(m, "9x19") or string.find(m, "45") or string.find(m, "46x30") or string.find(m, "57x28") then nom = "smg1"
        elseif string.find(m, "pistol") or string.find(m, "9mm") or string.find(m, "380") then nom = "pistol" end
    end
    c = T.Indice[nom or "other"]
    if classe ~= "" then cacheType[classe] = c end
    return c
end

function T.Silencieux(wep)
    if not IsValid(wep) then return false end
    if isfunction(wep.GetSilenced) then
        local ok, r = pcall(wep.GetSilenced, wep)
        if ok and r then return true end
    end
    if isfunction(wep.GetBuff_Override) then           -- ArcCW
        local ok, r = pcall(wep.GetBuff_Override, wep, "Silencer")
        if ok and r then return true end
    end
    return false
end


