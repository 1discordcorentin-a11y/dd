-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/sh_secteurs.lua
--[[ LBDH Capture - secteurs et ordre de capture (partagé).

     Chaque point porte son secteur (réglé à l'outil). Les camps sont lus dans
     une table `owners[cle du point] = "Alliés" | "Axe" | false` fournie par le
     realm (serveur : moteur ; client : état reçu). ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local ACCENTS = {
    ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["á"] = "a", ["ã"] = "a",
    ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
    ["î"] = "i", ["ï"] = "i", ["í"] = "i",
    ["ô"] = "o", ["ö"] = "o", ["ó"] = "o", ["õ"] = "o",
    ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ú"] = "u",
    ["ç"] = "c", ["ñ"] = "n", ["œ"] = "oe", ["æ"] = "ae",
    ["’"] = "'", ["‘"] = "'",
}

function C.Normaliser(s)
    s = string.lower(tostring(s or ""))
    for a, b in pairs(ACCENTS) do
        s = string.gsub(s, a, b)
    end
    s = string.gsub(s, "[%s%-_]+", " ")
    return string.Trim(s)
end

-- string.upper ne touche pas aux lettres accentuées (« TRANCHéE ») : on les
-- remplace à la main.
local MAJ = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["á"] = "Á", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü",
    ["ç"] = "Ç", ["œ"] = "Œ", ["æ"] = "Æ", ["ÿ"] = "Ÿ", ["ñ"] = "Ñ",
}

function C.Majuscules(s)
    s = string.upper(tostring(s or ""))
    for a, b in pairs(MAJ) do
        s = string.gsub(s, a, b)
    end
    return s
end

function C.Lettre(i)
    return string.char(64 + math.Clamp(i or 1, 1, 26))
end

-- Codes réseau des camps : 0 neutre, 1 Alliés, 2 Axe.
local CODES = { ["Alliés"] = 1, ["Axe"] = 2 }
local NOMS  = { [1] = "Alliés", [2] = "Axe" }

function C.CodeFaction(f)
    return CODES[f] or 0
end

function C.FactionCode(code)
    return NOMS[code]
end

function C.Faction(f)
    return f and C.Config.Factions[f] or nil
end

function C.CouleurFaction(f, claire)
    local d = C.Faction(f)
    if not d then return claire and C.Config.Neutre.claire or C.Config.Neutre.couleur end
    return claire and d.claire or d.couleur
end

function C.LabelFaction(f)
    local d = C.Faction(f)
    return d and d.label or C.Config.Neutre.label
end

-- Camp d'un joueur : champ `side` de son job (« US » / « ALL »), comme le reste
-- du serveur (lbdh_accueil, lbdh_activite). Plus de liste de jobs à tenir.
local SIDES = { US = "Alliés", ALL = "Axe" }

function C.FactionDe(ply)
    if not IsValid(ply) then return nil end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job and SIDES[job.side] or nil
end

function C.AutreFaction(f)
    if f == "Alliés" then return "Axe" end
    if f == "Axe" then return "Alliés" end
    return nil
end

--[[ Réglages de la map courante : titre, ordre, camp de départ, bases et noms
     des secteurs. Serveur : fichier des points (sv_points.lua) ; client :
     reçus avec le snapshot. nil tant que rien n'est chargé ou reçu. ]]
function C.GetMapConfig()
    return C.ConfigMap
end

function C.Ordonne()
    -- Coupé pour un event (lbdh_capture_ordre 0) : capture libre partout.
    if C.OrdreCoupe then return false end
    local cfg = C.GetMapConfig()
    return cfg ~= nil and cfg.ordre == true and #(cfg.secteurs or {}) > 0
end

function C.NbSecteurs()
    local cfg = C.GetMapConfig()
    return cfg and #(cfg.secteurs or {}) or 0
end

function C.NomSecteur(i)
    local cfg = C.GetMapConfig()
    local s = cfg and cfg.secteurs and cfg.secteurs[i]
    return s and s.nom or ("Secteur " .. tostring(i))
end

-- Points d'un secteur, toujours dans le même ordre (nom, puis identifiant).
function C.ZonesDuSecteur(i)
    local out = {}
    for _, z in pairs(C.Zones or {}) do
        if z.secteur == i then out[#out + 1] = z end
    end
    table.sort(out, function(a, b)
        if a.nom ~= b.nom then return tostring(a.nom) < tostring(b.nom) end
        return a.id < b.id
    end)
    return out
end

function C.SecteurVide(i)
    for _, z in pairs(C.Zones or {}) do
        if z.secteur == i then return false end
    end
    return true
end

--[[ Propriétaire d'un secteur : le camp qui tient TOUTES ses zones.
     Retourne (faction | nil, mixte, nbAllies, nbAxe, nbTotal). ]]
function C.ProprietaireSecteur(i, owners)
    local nAl, nAx, n = 0, 0, 0
    for _, z in pairs(C.Zones or {}) do
        if z.secteur == i then
            n = n + 1
            local o = owners[z.nomN]
            if o == "Alliés" then nAl = nAl + 1 elseif o == "Axe" then nAx = nAx + 1 end
        end
    end
    if n == 0 then return nil, false, 0, 0, 0 end

    if nAl == n then return "Alliés", false, nAl, nAx, n end
    if nAx == n then return "Axe", false, nAl, nAx, n end
    return nil, (nAl + nAx) > 0, nAl, nAx, n
end

-- Côté d'un camp : 1 = il attaque depuis le secteur 1, -1 = depuis le dernier.
function C.CoteDe(faction)
    local cfg = C.GetMapConfig()
    local depart = cfg and cfg.depart or "Axe"
    if faction == depart then return 1 end
    return -1
end

--[[ Un camp peut attaquer le secteur i si ce n'est pas encore le sien et si le
     secteur voisin de son côté lui appartient entièrement (ou s'il n'y a pas
     de voisin : le secteur touche sa base). ]]
function C.SecteurAttaquable(i, faction, owners)
    if not C.Ordonne() or not faction then return true end
    local n = C.NbSecteurs()
    if i < 1 or i > n then return true end

    local proprio = C.ProprietaireSecteur(i, owners)
    if proprio == faction then return false end

    local cote = C.CoteDe(faction)
    local voisin = i - cote
    -- Un secteur sans point (créé à l'outil, pas encore rempli) ne bloque rien.
    while voisin >= 1 and voisin <= n and C.SecteurVide(voisin) do voisin = voisin - cote end
    if voisin < 1 or voisin > n then return true end

    return C.ProprietaireSecteur(voisin, owners) == faction
end

-- Premier secteur attaquable d'un camp (l'objectif courant), ou nil.
function C.ObjectifDe(faction, owners)
    if not C.Ordonne() or not faction then return nil end
    local n = C.NbSecteurs()
    local cote = C.CoteDe(faction)
    local debut, fin = 1, n
    if cote < 0 then debut, fin = n, 1 end
    for i = debut, fin, cote do
        if not C.SecteurVide(i) and C.SecteurAttaquable(i, faction, owners) then return i end
    end
    return nil
end

-- Score : nombre de secteurs entièrement tenus par chaque camp.
function C.ScoreSecteurs(owners)
    local nAl, nAx = 0, 0
    for i = 1, C.NbSecteurs() do
        local p = C.ProprietaireSecteur(i, owners)
        if p == "Alliés" then nAl = nAl + 1 elseif p == "Axe" then nAx = nAx + 1 end
    end
    return nAl, nAx
end

