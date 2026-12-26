-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/shared/30_case.lua
-- shared/30_case.lua : carrés de la carte M (« H12 »), même formule que lbdh_capture/cl_carte.lua Carte.Case et
-- lbdh_map/cl_minimap.lua : 26 colonnes (lbdh_map GridColumns) sur la largeur Y du monde, lettre selon Y (Y
-- décroissant), chiffre selon X (X décroissant), côté de case = (maxs.y - mins.y) / colonnes.
-- Bornes du monde : client = GetRenderBounds (comme la carte M), serveur = GetModelBounds (seule dispo côté
-- serveur). L'égalité des deux est À VÉRIFIER sur le TEST : lbdh_entr_case_diag (serveur) et
-- lbdh_entr_case_diag_cl (client) affichent bornes et côté de case.
local E = LBDH_ENTR

local cache -- { map, mins, maxs, cols, cell, rows }

local function colonnes()
    return (LBDH_Map and LBDH_Map.Config and tonumber(LBDH_Map.Config.GridColumns)) or 26
end

-- Bornes du monde (mins, maxs), en cache pour la carte en cours.
function E.BornesCarte()
    local map = game.GetMap()
    if cache and cache.map == map then return cache.mins, cache.maxs end
    local monde = game.GetWorld()   -- IsValid(monde) vaut false pour le monde : on protège l'appel à la place
    if not monde then return nil end
    local ok, mins, maxs = pcall(function()
        if CLIENT then return monde:GetRenderBounds() end
        return monde:GetModelBounds()
    end)
    if not ok then return nil end
    if not mins or not maxs or maxs.y - mins.y <= 0 then return nil end -- monde pas encore prêt : pas de cache
    local cols = math.max(1, math.floor(colonnes()))
    local cell = math.max(maxs.y - mins.y, 1) / cols
    cache = { map = map, mins = mins, maxs = maxs, cols = cols, cell = cell,
              rows = math.ceil((maxs.x - mins.x) / cell) }
    return mins, maxs
end

-- Oublie le cache (tests, changement de colonnes).
function E._ReinitCase() cache = nil end

-- Côté d'une case, en unités.
function E.TailleCase()
    if not E.BornesCarte() then return nil end
    return cache.cell
end

-- 0 -> "A", 25 -> "Z", 26 -> "AA" (comme Colonne() de cl_carte.lua).
local function colonne(i)
    local out = ""
    i = i + 1
    while i > 0 do
        local rem = (i - 1) % 26
        out = string.char(65 + rem) .. out
        i = math.floor((i - 1) / 26)
    end
    return out
end

local function indexColonne(lettres)
    local n = 0
    for k = 1, #lettres do n = n * 26 + (string.byte(lettres, k) - 64) end
    return n - 1
end

-- Vector -> "H12", ou nil hors de la carte.
function E.Case(pos)
    if not pos or not E.BornesCarte() then return nil end
    local g = cache
    local c = math.floor((g.maxs.y - pos.y) / g.cell)
    local r = math.floor((g.maxs.x - pos.x) / g.cell)
    if c < 0 or r < 0 or c >= g.cols or r >= g.rows then return nil end
    return colonne(c) .. (r + 1)
end

--[[ "H12" -> Vector du CENTRE de la case, ou nil si le libellé est invalide ou hors carte.
     z = haut du monde moins 8 unités : tracer vers le bas pour trouver le sol. ]]--
function E.CaseCentre(label)
    if not isstring(label) or not E.BornesCarte() then return nil end
    local lettres, chiffres = string.match(string.upper(string.Trim(label)), "^(%u+)(%d+)$")
    if not lettres then return nil end
    local g = cache
    local c, r = indexColonne(lettres), tonumber(chiffres) - 1
    if c < 0 or r < 0 or c >= g.cols or r >= g.rows then return nil end
    return Vector(g.maxs.x - (r + 0.5) * g.cell, g.maxs.y - (c + 0.5) * g.cell, g.maxs.z - 8)
end

local function diag(ply)
    local mins, maxs = E.BornesCarte()
    local t
    if not mins then
        t = "[lbdh_entr] bornes du monde indisponibles"
    else
        t = string.format("[lbdh_entr] %s %s : mins (%.0f %.0f %.0f) maxs (%.0f %.0f %.0f), %d colonnes, case %.1f u, %d rangées",
            SERVER and "serveur (GetModelBounds)" or "client (GetRenderBounds)", game.GetMap(),
            mins.x, mins.y, mins.z, maxs.x, maxs.y, maxs.z, cache.cols, cache.cell, cache.rows)
        local p = IsValid(ply) and ply:GetPos()
        if p then t = t .. " ; ta case : " .. tostring(E.Case(p)) end
    end
    if SERVER and IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, t) else print(t) end
end

if SERVER then
    concommand.Add("lbdh_entr_case_diag", function(ply)
        if IsValid(ply) and not E.A.Perm.Has(ply, "placer") then return end
        diag(ply)
    end)
else
    concommand.Add("lbdh_entr_case_diag_cl", function() diag(LocalPlayer()) end)
end

