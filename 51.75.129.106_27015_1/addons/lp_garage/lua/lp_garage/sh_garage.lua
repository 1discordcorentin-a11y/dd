-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/sh_garage.lua
--[[-------------------------------------------------------------------------
    lp_garage : fonctions partagées (catalogue indexé, plaques)
---------------------------------------------------------------------------]]
local G = LPGarage
local cfg = G.Config

-- index : G.ParClasse[classe] = { classe, nom, prix, cat, type, conc = id } ; G.ParConcession[id] = concession
-- Chaque concession est triée par type (ordre de Config.Types) puis par prix croissant.
G.ParClasse, G.ParConcession = {}, {}
local ordreType = {}
for i, t in ipairs(cfg.Types or {}) do ordreType[t.id] = i end
for _, c in ipairs(cfg.Concessions) do
    table.sort(c.vehicules, function(a, b)
        local ta, tb = ordreType[a[5] or "voiture"] or 99, ordreType[b[5] or "voiture"] or 99
        if ta ~= tb then return ta < tb end
        if a[3] ~= b[3] then return a[3] < b[3] end
        return a[1] < b[1]
    end)
    G.ParConcession[c.id] = c
    for _, v in ipairs(c.vehicules) do
        G.ParClasse[v[1]] = { classe = v[1], nom = v[2], prix = math.floor(v[3]), cat = v[4] or "berline", type = v[5] or "voiture", conc = c.id }
    end
end

function G.Vehicule(classe) return G.ParClasse[classe] end

-- 1.11.7 : nombre de véhicules qu'un joueur peut posséder (statut VIP de lp_personnages, lu comme dans lp_inventaire)
function G.EstVIP(ply) return IsValid(ply) and ply:GetNW2Bool("LP_VIP", false) == true end
function G.MaxPossedes(ply)
    local base = cfg.MaxPossedes
    if G.EstVIP(ply) then return math.max(base, tonumber(cfg.MaxPossedesVIP) or base) end
    return base
end
-- une seule concession : un PNJ posé avec un ancien id (populaire, prestige…) ouvre la première
function G.Concession(id) return G.ParConcession[id] or cfg.Concessions[1] end
function G.NomType(id)
    for _, t in ipairs(cfg.Types or {}) do if t.id == id then return t.nom end end
    return ""
end
-- nom affiché : celui de la config, sinon celui de l'addon du véhicule
local noms = {}
function G.NomVehicule(classe)
    local v = G.ParClasse[classe]
    if v and v.nom then return v.nom end
    if noms[classe] then return noms[classe] end
    local t = scripted_ents.Get(classe)
    local n = t and t.PrintName
    if not isstring(n) or n == "" then return tostring(classe) end
    if CLIENT and string.sub(n, 1, 1) == "#" and language then n = language.GetPhrase(string.sub(n, 2)) end
    noms[classe] = n
    return n
end
function G.PrixRevente(prix) return math.floor((tonumber(prix) or 0) * cfg.Revente) end

-- 1.9.7 : plafond des frais de fourrière pour un véhicule de ce prix (prix inconnu : plafond fixe)
function G.PlafondFourriere(prix)
    local max = cfg.FourriereMax or 2000
    prix = tonumber(prix) or 0
    if prix > 0 and cfg.FourrierePart then max = math.min(max, math.floor(prix * cfg.FourrierePart / 10 + 0.5) * 10) end
    return math.max(0, max)
end
-- frais réellement dus (les anciens montants trop élevés sont ramenés au plafond)
function G.DuFourriere(v)
    if not v then return 0 end
    return math.min(v.fourriere or 0, G.PlafondFourriere(v.prix))
end

-- Plaques au format SIV « AB-123-CD » (sans I, O, U ; ni « SS » ni « WW » en tête, comme les vraies)
local LETTRES = "ABCDEFGHJKLMNPQRSTVWXYZ"
local function lettre() local i = math.random(1, #LETTRES) return string.sub(LETTRES, i, i) end
function G.NouvellePlaque()
    local a
    repeat a = lettre() .. lettre() until a ~= "SS" and a ~= "WW"
    return string.format("%s-%03d-%s%s", a, math.random(1, 999), lettre(), lettre())
end
function G.PlaqueValide(p)
    return isstring(p) and string.match(p, "^[A-Z][A-Z]%-%d%d%d%-[A-Z][A-Z]$") ~= nil
end

---------------------------------------------------------------- 1.8.0 : le joueur est-il derrière le véhicule (au coffre) ?
-- Repère du véhicule Glide : X vers l'avant ; boîte de collision du véhicule (réseau : OBBMins / OBBMaxs).
-- marge : tolérance en plus (le serveur est un peu plus large que l'écran, à cause du décalage réseau)
function G.AuCoffre(ply, v, marge)
    if not IsValid(ply) or not IsValid(v) or ply:InVehicle() or not ply:Alive() then return false end
    marge = marge or 0
    local z = G.Config.CoffreArriere
    local mn, mx = v:OBBMins(), v:OBBMaxs()
    local l = v:WorldToLocal(ply:GetPos())
    if l.x > mn.x + z.Avance + marge or l.x < mn.x - z.Recul - marge then return false end
    if l.y < mn.y - z.Cote - marge or l.y > mx.y + z.Cote + marge then return false end
    return l.z > mn.z - 40 - marge and l.z < mx.z + marge
end

