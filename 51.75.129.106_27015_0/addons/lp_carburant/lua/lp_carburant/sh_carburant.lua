-- oink.industries
-- lua source: addons/lp_carburant/lua/lp_carburant/sh_carburant.lua
--[[-------------------------------------------------------------------------
    lp_carburant : fonctions partagées
    Sur un véhicule géré (NW2, écrits par le serveur) : « LPCarb_L » litres, « LPCarb_M » réservoir, « LPCarb_T » carburant.
---------------------------------------------------------------------------]]
local C = LPCarburant
local cfg = C.Config

-- voitures et motos Glide (pas les avions, bateaux, chars)
function C.Gere(e)
    if not IsValid(e) or not e.IsGlideVehicle then return false end
    local o = cfg.Vehicules[e:GetClass()]
    if o and o.aucun then return false end   -- vélo, électrique (bornes à venir)
    if not Glide or not Glide.VEHICLE_TYPE then return true end
    return e.VehicleType == Glide.VEHICLE_TYPE.CAR or e.VehicleType == Glide.VEHICLE_TYPE.MOTORCYCLE
end

-- véhicule Glide d'une entité visée (roue, siège → parent)
function C.VehiculeDe(e)
    if not IsValid(e) then return nil end
    if e.IsGlideVehicle then return e end
    local p = e:GetParent()
    if IsValid(p) and p.IsGlideVehicle then return p end
    return nil
end

-- catégorie (lp_garage : concession, garages de service), sinon moto si c'en est une
local catService
local function categorie(classe, ent)
    local G = LPGarage
    if G and G.ParClasse and G.ParClasse[classe] then return G.ParClasse[classe].cat end
    if G and G.Config and G.Config.Services then
        if not catService then
            catService = {}
            for _, s in ipairs(G.Config.Services) do
                for _, v in ipairs(s.vehicules or {}) do catService[v[1]] = v[4] end
            end
        end
        if catService[classe] then return catService[classe] end
    end
    if IsValid(ent) and Glide and Glide.VEHICLE_TYPE and ent.VehicleType == Glide.VEHICLE_TYPE.MOTORCYCLE then return "moto" end
    return nil
end

-- profil d'un modèle : { carburant, reservoir, autonomie (min), conso (L/min en roulant), ch }
function C.Profil(classe, ent)
    local base = cfg.Categories[categorie(classe, ent) or ""] or cfg.Defaut
    local o = cfg.Vehicules[classe] or {}
    local p = {
        carburant = o.carburant or base.carburant,
        reservoir = o.reservoir or base.reservoir,
        ch = o.ch or base.ch or 140,
    }
    if not cfg.Carburants[p.carburant] then p.carburant = "sp95" end
    local typ = o.type or base.type
    if not typ and IsValid(ent) and Glide and Glide.VEHICLE_TYPE and ent.VehicleType == Glide.VEHICLE_TYPE.MOTORCYCLE then typ = "moto" end
    local coef = (cfg.CoefType or {})[typ or ""] or 1
    p.conso = (cfg.Conso or 0.9) * (p.ch / 100) ^ (cfg.Exposant or 0.75) * coef * (o.prestige or 1)
    local auto = o.autonomie or base.autonomie or (p.reservoir / math.max(0.01, p.conso))
    auto = math.Clamp(auto, cfg.AutonomieMin or 1, cfg.AutonomieMax or 999) / math.max(0.1, cfg.Multiplicateur or 1)
    p.autonomie = math.max(1, math.floor(auto + 0.5))
    p.conso = p.reservoir / p.autonomie
    return p
end

function C.Litres(v) return v:GetNW2Float("LPCarb_L", -1) end
function C.Reservoir(v) return v:GetNW2Float("LPCarb_M", 0) end
function C.Type(v) return v:GetNW2String("LPCarb_T", "") end

-- « 23,45 € », « 1,850 € »
function C.Euros(n, dec)
    return (string.format("%." .. (dec or 2) .. "f", n or 0):gsub("%.", ",")) .. " €"
end
function C.L(n) return (string.format("%.2f", n or 0):gsub("%.", ",")) end

-- prix au litre actuel (prix de base × facteur du marché, tenu par le serveur : sv_prix.lua)
function C.Facteur() return GetGlobal2Float("LPCarb_Facteur", 1) end
function C.Prix(typ)
    local c = cfg.Carburants[typ]
    if not c then return 0 end
    return math.floor(c.prix * C.Facteur() * 1000 + 0.5) / 1000
end

---------------------------------------------------------------- jerrican : état rangé dans le « chargeur » de l'arme (Clip1)
-- Clip1 = type × 1000 + décilitres (type 0 = vide, 1 = sp95, 2 = gazole) : lp_inventaire garde le chargeur quand l'arme va
-- dans le sac, à la mort, au /drop DarkRP → le contenu suit le bidon sans rien toucher à l'inventaire.
local TYPES = { "sp95", "gazole" }
local INDEX = { sp95 = 1, gazole = 2 }
function C.JerricanEtat(w)
    local code = IsValid(w) and math.max(0, w:Clip1()) or 0
    local i, dl = math.floor(code / 1000), code % 1000
    local typ = TYPES[i]
    local l = math.min(dl / 10, cfg.Jerrican.Capacite)
    if not typ or l <= 0 then return nil, 0 end
    return typ, l
end
function C.JerricanCode(typ, litres)
    local dl = math.Clamp(math.floor(litres * 10 + 0.5), 0, cfg.Jerrican.Capacite * 10)
    if dl <= 0 or not INDEX[typ] then return 0 end
    return INDEX[typ] * 1000 + dl
end

