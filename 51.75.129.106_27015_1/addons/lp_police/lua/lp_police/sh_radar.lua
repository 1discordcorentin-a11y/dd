-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_radar.lua
--[[-------------------------------------------------------------------------
    lp_police : radar de vitesse — partie partagée (28/10)
    Mesure seulement (aucune limite) : jumelles laser (arme lp_radar, mesure faite par le serveur, sv_radar.lua)
    et radar embarqué dans les véhicules de police (client, cl_radar.lua). Réglages : Config.Radar.
---------------------------------------------------------------------------]]
local R = LPPolice.Radar or {}
LPPolice.Radar = R
local function cfg() return LPPolice.Config.Radar end

-- véhicule Glide visé : l'entité elle-même ou un de ses parents (roue, siège, accessoire)
function R.Vehicule(ent)
    for _ = 1, 4 do
        if not IsValid(ent) then return nil end
        if ent.IsGlideVehicle then return ent end
        ent = ent:GetParent()
    end
end

function R.Kmh(ent)
    return math.floor(ent:GetVelocity():Length() * cfg().Kmh + 0.5)
end

-- sens par rapport à l'observateur : 1 s'approche, 2 s'éloigne, 0 à l'arrêt / de travers
function R.Sens(ent, depuis)
    local v = ent:GetVelocity()
    if v:Length() * cfg().Kmh < 3 then return 0 end
    local vers = depuis - ent:GetPos()
    vers.z = 0
    local d = vers:GetNormalized():Dot(v:GetNormalized())
    if d > 0.35 then return 1 elseif d < -0.35 then return 2 end
    return 0
end
R.SensNom = { [0] = "à l'arrêt ou de travers", [1] = "s'approche", [2] = "s'éloigne" }

function R.Nom(ent)
    local c = ent:GetClass()
    if LPGarage and LPGarage.NomVehicule then return LPGarage.NomVehicule(c) end
    local t = scripted_ents.Get(c)
    return t and isstring(t.PrintName) and t.PrintName or c
end

-- véhicule équipé d'un radar embarqué (préfixes de classe : police, CRS, BAC, RAID)
function R.EstVehiculePolice(ent)
    if not IsValid(ent) then return false end
    local c = ent:GetClass()
    for _, p in ipairs(cfg().Embarque.Classes) do
        if string.sub(c, 1, #p) == p then return true end
    end
    return false
end

