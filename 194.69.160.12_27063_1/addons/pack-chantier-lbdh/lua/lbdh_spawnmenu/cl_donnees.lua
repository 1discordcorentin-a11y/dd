-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/cl_donnees.lua
--[[ LBDH — Menu Q : données. Catalogue (LBDH_PACK.Cats de pack-chantier-lbdh), favoris et récents
     (data/lbdh_spawnmenu/), index de recherche, restrictions par poste, compteur et limite de props. ]]--

local SM = LBDH_SpawnMenu
SM.D = SM.D or {}
local D = SM.D

local DOSSIER = "lbdh_spawnmenu/"
file.CreateDir(DOSSIER)

-- ------------------------------------------------------------------ catalogue

local cat -- { root, tops, byid, enfants }

function D.Catalogue()
    if cat then return cat end
    local cats = LBDH_PACK and LBDH_PACK.Cats
    if not istable(cats) or #cats == 0 then return nil end

    local byid, enfants = {}, {}
    for _, c in ipairs(cats) do byid[c.id] = c end
    local root
    for _, c in ipairs(cats) do
        if not byid[c.pid] then root = root or c end
    end
    for _, c in ipairs(cats) do
        if c ~= root then
            local pid = byid[c.pid] and c.pid or (root and root.id)
            enfants[pid] = enfants[pid] or {}
            table.insert(enfants[pid], c)
        end
    end
    cat = { root = root, byid = byid, enfants = enfants, tops = root and (enfants[root.id] or {}) or {} }
    return cat
end

function D.Enfants(c)
    local k = D.Catalogue()
    return k and k.enfants[c.id] or {}
end

-- Modèles d'une catégorie, avec ceux de ses sous-catégories si rec (sans doublon).
function D.Modeles(c, rec)
    local out, vu = {}, {}
    local function ajouter(cc)
        for _, m in ipairs(cc.models or {}) do
            local k = string.lower(m)
            if not vu[k] then vu[k] = true out[#out + 1] = m end
        end
        if rec then
            for _, e in ipairs(D.Enfants(cc)) do ajouter(e) end
        end
    end
    ajouter(c)
    return out
end

local comptes = {}
function D.Compte(c)
    local n = comptes[c.id]
    if n then return n end
    n = #D.Modeles(c, true)
    comptes[c.id] = n
    return n
end

-- Catégorie (nom) de premier niveau qui contient le modèle, et la catégorie exacte.
local parModele
function D.CategorieDe(mdl)
    if not parModele then
        parModele = {}
        local k = D.Catalogue()
        if k then
            for _, c in ipairs(LBDH_PACK.Cats) do
                for _, m in ipairs(c.models or {}) do
                    local key = string.lower(m)
                    parModele[key] = parModele[key] or c
                end
            end
        end
    end
    return parModele[string.lower(mdl or "")]
end

-- ------------------------------------------------------------------ libellés

local PREFIXES = { "^menu_", "^ger_", "^usa_", "^uk_", "^aac_", "^par_", "^ndy_", "^dun_", "^hur_", "^lon_", "^wlf_", "^gib_",
    "^flak_tower_", "^alba_", "^ah_", "^r_", "^s_", "^sme_", "^cs_", "^de_", "^hts_" }

local function Majuscule(s)
    return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

local libelles = {}

-- Nom lisible d'un modèle : fichier sans dossier ni extension, préfixes d'atelier retirés, tirets en espaces.
function D.Nom(mdl)
    local n = libelles[mdl]
    if n then return n end
    local base = string.lower(string.match(mdl, "([^/\\]+)%.mdl$") or mdl)
    for _, p in ipairs(PREFIXES) do base = string.gsub(base, p, "") end
    base = string.gsub(base, "[_%-]+", " ")
    base = string.Trim(base)
    if base == "" then base = mdl end
    n = Majuscule(base)
    libelles[mdl] = n
    return n
end

-- ------------------------------------------------------------------ favoris et récents

D.Favoris = D.Favoris or {}   -- liste de modèles, ordre d'ajout
D.FavSet = D.FavSet or {}
D.Recents = D.Recents or {}   -- liste, le plus récent en premier

local function LireJSON(nom)
    local s = file.Read(DOSSIER .. nom, "DATA")
    if not s then return nil end
    local ok, t = pcall(util.JSONToTable, s)
    return ok and istable(t) and t or nil
end

local function EcrireJSON(nom, t)
    file.Write(DOSSIER .. nom, util.TableToJSON(t))
end

function D.ChargerPrefs()
    local f = LireJSON("favoris.json")
    D.Favoris, D.FavSet = {}, {}
    if istable(f) then
        for _, m in ipairs(f) do
            if isstring(m) and not D.FavSet[m] then D.FavSet[m] = true D.Favoris[#D.Favoris + 1] = m end
        end
    end
    local r = LireJSON("recents.json")
    D.Recents = {}
    if istable(r) then
        for _, m in ipairs(r) do
            if isstring(m) then D.Recents[#D.Recents + 1] = m end
        end
    end
end

function D.EstFavori(mdl) return D.FavSet[mdl] == true end

function D.BasculerFavori(mdl)
    if D.FavSet[mdl] then
        D.FavSet[mdl] = nil
        for i, m in ipairs(D.Favoris) do
            if m == mdl then table.remove(D.Favoris, i) break end
        end
        EcrireJSON("favoris.json", D.Favoris)
        return false
    end
    D.FavSet[mdl] = true
    D.Favoris[#D.Favoris + 1] = mdl
    EcrireJSON("favoris.json", D.Favoris)
    return true
end

function D.NoterRecent(mdl)
    for i, m in ipairs(D.Recents) do
        if m == mdl then table.remove(D.Recents, i) break end
    end
    table.insert(D.Recents, 1, mdl)
    while #D.Recents > (SM.Config.MaxRecents or 30) do table.remove(D.Recents) end
    EcrireJSON("recents.json", D.Recents)
end

D.ChargerPrefs()

-- ------------------------------------------------------------------ recherche

local ACCENTS = {
    ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["À"] = "a", ["Â"] = "a", ["Ä"] = "a",
    ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Ë"] = "e",
    ["î"] = "i", ["ï"] = "i", ["Î"] = "i", ["Ï"] = "i", ["ô"] = "o", ["ö"] = "o", ["Ô"] = "o", ["Ö"] = "o",
    ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["Ù"] = "u", ["Û"] = "u", ["Ü"] = "u", ["ç"] = "c", ["Ç"] = "c",
}

function D.Normaliser(texte)
    texte = tostring(texte or "")
    if not string.find(texte, "[\128-\255]") then return string.lower(texte) end
    for a, p in pairs(ACCENTS) do texte = string.gsub(texte, a, p) end
    return string.lower(texte)
end

local index

local function Index()
    if index then return index end
    index = {}
    local k = D.Catalogue()
    if not k then return index end
    local parMdl = {}
    for _, c in ipairs(LBDH_PACK.Cats) do
        local nomCat = D.Normaliser(c.name)
        for _, mdl in ipairs(c.models or {}) do
            local key = string.lower(mdl)
            local e = parMdl[key]
            if e then
                e.texte = e.texte .. " " .. nomCat
            else
                e = { mdl = mdl, texte = D.Normaliser(mdl) .. " " .. D.Normaliser(D.Nom(mdl)) .. " " .. nomCat }
                parMdl[key] = e
                index[#index + 1] = e
            end
        end
    end
    return index
end

-- Modèles du catalogue dont le chemin, le nom ou la catégorie contient la requête ; total trouvé en second.
function D.Chercher(requete)
    local q = D.Normaliser(string.Trim(requete or ""))
    local trouves, total = {}, 0
    if q == "" then return trouves, 0 end
    local max = SM.Config.MaxResultats or 300
    for _, e in ipairs(Index()) do
        if string.find(e.texte, q, 1, true) then
            total = total + 1
            if #trouves < max then trouves[#trouves + 1] = e.mdl end
        end
    end
    return trouves, total
end

-- ------------------------------------------------------------------ restrictions

function D.Verrou(nomCategorie)
    return SM.VerrouCategorie(LocalPlayer(), nomCategorie)
end

function D.VerrouModele(mdl)
    local c = D.CategorieDe(mdl)
    if not c then return nil end
    local v = D.Verrou(c.name)
    if v then return v end
    local k = D.Catalogue()
    local parent = k and k.byid[c.pid]
    return parent and D.Verrou(parent.name) or nil
end

-- ------------------------------------------------------------------ compteur et limite de props

D.Limite = D.Limite or nil
local derniereDemande = 0

function D.DemanderLimite()
    if RealTime() - derniereDemande < 3 then return end
    derniereDemande = RealTime()
    net.Start("lbdh_sm_limite")
    net.SendToServer()
end

net.Receive("lbdh_sm_limite", function()
    D.Limite = net.ReadInt(32)
end)

-- Props posés et limite (-1 = illimitée, nil = pas encore connue).
function D.Quota()
    local ply = LocalPlayer()
    local n = IsValid(ply) and ply.GetCount and ply:GetCount("props") or 0
    return n, D.Limite
end

