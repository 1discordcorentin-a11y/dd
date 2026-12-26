-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/shared/40_escouades.lua
--[[ LBDH : véhicules réservés aux escouades (11/11, sa demande).

     Un véhicule du parc peut être réservé à un ou plusieurs types d'escouade (ww2_squads : Reco, Pionniers,
     Panzerbesatzung…). Réglé dans l'outil du staff (!parc, fiche du véhicule), rangé dans ses options
     (options.escouades = "recon,ss_spaeh", texte : passe tel quel par le JSON du RCD et par ses écritures typées).

     Ses décisions du 11/11 :
       - l'escouade remplace le poste : tout membre d'une escouade du bon type peut le sortir, quel que soit son
         poste ; sans escouade du bon type, personne (même avec un poste de la liste) ;
       - tout membre, pas seulement le chef ;
       - un seul exemplaire de ce véhicule à la fois par escouade (plafond affiché « En jeu 1 / 1 »).
     Un véhicule sans réglage d'escouade suit la règle du poste, comme avant.
     Lu par PLAYER:RCDCanAccessVehicle (realistic_cardealer/shared/sh_functions.lua) des deux côtés. ]]

RCD = RCD or {}

-- Types d'escouade connus : typeId -> { label, sous, regiment, camp } (ww2_squads, shared/00_config.lua)
function RCD.LBDH_TypesEscouade()
    local out = {}
    local W = WW2Squads
    if not (W and istable(W.SquadTypes)) then return out end
    for regiment, types in pairs(W.SquadTypes) do
        local r = istable(W.Regiments) and W.Regiments[regiment] or {}
        for _, t in ipairs(istable(types) and types or {}) do
            if isstring(t.id) and not out[t.id] then
                out[t.id] = { id = t.id, label = t.label or t.id, sous = t.sublabel, regiment = regiment,
                    camp = r.faction, ordre = r.ordre or 99 }
            end
        end
    end
    return out
end

-- Nom court d'un type, pour les textes : « Reco (Spähtrupp) »
function RCD.LBDH_NomEscouade(id, types)
    local t = (types or RCD.LBDH_TypesEscouade())[id]
    if not t then return id end
    if t.sous and t.sous ~= "" and t.sous ~= t.label then return t.label .. " (" .. t.sous .. ")" end
    return t.label
end

-- Types d'escouade d'un véhicule (table des options, ou fiche entière) : ensemble { typeId = true } ou nil
function RCD.LBDH_EscouadesDe(vehicule)
    if not istable(vehicule) then return nil end
    local o = istable(vehicule.options) and vehicule.options or vehicule
    local s = o.escouades
    if not isstring(s) or s == "" then return nil end
    local out, n = {}, 0
    for id in string.gmatch(s, "[^,]+") do
        id = string.Trim(id)
        if id ~= "" and #id <= 32 then out[id] = true n = n + 1 end
    end
    return n > 0 and out or nil
end

-- Liste triée (pour l'écran et l'enregistrement)
function RCD.LBDH_EscouadesListe(ens)
    local l = {}
    for id in pairs(ens or {}) do l[#l + 1] = id end
    table.sort(l)
    return l
end

-- Escouade du joueur : id, table (serveur : WW2Squads.Squads ; client : la sienne seulement, WW2Squads.ClientSquad)
function RCD.LBDH_EscouadeJoueur(ply)
    local W = WW2Squads
    if not (W and IsValid(ply)) then return nil end
    if SERVER then
        if not W.GetSquadByPlayer then return nil end
        return W.GetSquadByPlayer(ply)
    end
    if ply ~= LocalPlayer() then return nil end
    local sq = W.ClientSquad
    if istable(sq) and sq.id then return sq.id, sq end
    return nil
end

-- Droit d'un joueur sur un véhicule réservé : true, ou false et la raison (texte joueur)
function RCD.LBDH_AccesEscouade(ply, vehicule, ens)
    ens = ens or RCD.LBDH_EscouadesDe(vehicule)
    if not ens then return true end
    local _, sq = RCD.LBDH_EscouadeJoueur(ply)
    if istable(sq) and isstring(sq.typeId) and ens[sq.typeId] then return true end
    local types = RCD.LBDH_TypesEscouade()
    local noms = {}
    for _, id in ipairs(RCD.LBDH_EscouadesListe(ens)) do noms[#noms + 1] = RCD.LBDH_NomEscouade(id, types) end
    return false, "Réservé aux escouades : " .. table.concat(noms, ", ")
end

