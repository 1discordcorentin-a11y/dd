-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_lieux.lua
--[[-------------------------------------------------------------------------
    LP HUD 3.2 : marqueurs des lieux, repères personnels, option « minimap affichée ».
    Partagé par la minimap (cl_minimap.lua) et la grande carte (cl_carte.lua).

    Marqueurs : un PNG par type de lieu (pastille + pictogramme), livré en base64 dans
    cl_marqueurs_donnees*.lua et écrit dans data/lp_hud/marqueurs/ au premier affichage
    (ou pris dans materials/lp_hud/marqueurs/<type>.png s'il existe).

    Repères : posés par le joueur sur la grande carte (clic molette), gardés sur SON
    ordinateur (data/lp_hud/reperes_<map>.json). Rien n'est envoyé au serveur ni aux autres joueurs.
    Le fichier est relu avec méfiance : nombres bornés, noms courts, nombre limité.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local CC  = cfg.Carte or {}
local floor, max, min = math.floor, math.max, math.min

if (cfg.Capsule.Style or "capsule") ~= "minimap" then return end

---------------------------------------------------------------- marqueurs
local mats = {}          -- type → IMaterial | false

function H.Marqueur(typ)
    local m = mats[typ]
    if m ~= nil then return m end
    mats[typ] = false
    if not isstring(typ) or not string.match(typ, "^[%l%d_]+$") or #typ > 24 then return false end   -- sert de nom de fichier
    m = Material("lp_hud/marqueurs/" .. typ .. ".png", "smooth mips")
    if m and not m:IsError() then mats[typ] = m return m end
    local b64 = H.MarqueursDonnees and H.MarqueursDonnees[typ]
    if not b64 then return false end
    local brut = util.Base64Decode(b64)
    if not brut or #brut < 64 then return false end
    local chemin = "lp_hud/marqueurs/" .. typ .. ".png"
    if not file.Exists(chemin, "DATA") or file.Size(chemin, "DATA") ~= #brut then
        file.CreateDir("lp_hud/marqueurs")
        file.Write(chemin, brut)
    end
    m = Material("../data/" .. chemin, "smooth mips")
    if m:IsError() then m = Material("data/" .. chemin, "smooth mips") end
    if m:IsError() then return false end
    mats[typ] = m
    return m
end

-- lieu : { type, couleur, icone }. Le disque visible fait 80 % de `taille` (le reste : ombre portée).
local IVOIRE, ENCRE = { 243, 239, 227 }, { 11, 20, 40 }
function H.DessinerMarqueur(lieu, sx, sy, taille, a255)
    local m = H.Marqueur(lieu.type or "lieu")
    if m then
        local t = floor(taille + 0.5)
        surface.SetDrawColor(255, 255, 255, a255)
        surface.SetMaterial(m)
        surface.DrawTexturedRect(floor(sx - t / 2 + 0.5), floor(sy - t / 2 + 0.5), t, t)
        return
    end
    -- secours sans image : pastille de couleur et glyphe de la police d'icônes
    local r = taille * 0.4
    H.Rond(sx, sy, r, ENCRE, a255)
    H.Rond(sx, sy, r - max(1, taille * 0.05), lieu.couleur or IVOIRE, a255)
    if lieu.icone and H.AIcone(lieu.icone) then H.Icone(lieu.icone, sx, sy, taille * 0.5, IVOIRE, a255) end
end

---------------------------------------------------------------- option : minimap affichée (barres seules sinon)
local cvMinimap = CreateClientConVar("lp_hud_minimap", "1", true, false, "LP HUD : 1 = minimap affichée, 0 = barres seules")
function H.MinimapAffichee() return cvMinimap:GetBool() end
function H.MinimapBasculer() RunConsoleCommand("lp_hud_minimap", cvMinimap:GetBool() and "0" or "1") end

---------------------------------------------------------------- repères personnels
H.Reperes = H.Reperes or {}
local reperes = H.Reperes
local LIMITE = 16384 * 2
local carteNom = string.lower(game.GetMap())
local FICHIER = "lp_hud/reperes_" .. string.gsub(carteNom, "[^%l%d_]", "_") .. ".json"

local function repereMax() return math.Clamp(floor(tonumber(CC.ReperesMax) or 20), 0, 50) end

local function nombre(v)
    v = tonumber(v)
    if not v or v ~= v or v < -LIMITE or v > LIMITE then return nil end
    return floor(v + 0.5)
end

local function creer(x, y, nom)
    return { x = x, y = y, nom = nom, type = "repere", repere = true, pos = { x = x, y = y } }
end

local function sauver()
    local liste = {}
    for i, r in ipairs(reperes) do liste[i] = { x = r.x, y = r.y, nom = r.nom } end
    file.CreateDir("lp_hud")
    file.Write(FICHIER, util.TableToJSON(liste))
end

local function charger()
    for i = #reperes, 1, -1 do reperes[i] = nil end
    local brut = file.Read(FICHIER, "DATA")
    if not brut or #brut > 8192 then return end
    local t = util.JSONToTable(brut)
    if not istable(t) then return end
    local nb = repereMax()
    for i = 1, min(#t, nb) do
        local e = t[i]
        if istable(e) then
            local x, y = nombre(e.x), nombre(e.y)
            local nom = isstring(e.nom) and string.sub(string.gsub(e.nom, "%c", " "), 1, 32) or nil
            if x and y and nom and nom ~= "" then reperes[#reperes + 1] = creer(x, y, nom) end
        end
    end
end
charger()

local function nomLibre()
    for n = 1, 99 do
        local nom, pris = "Repère " .. n, false
        for _, r in ipairs(reperes) do if r.nom == nom then pris = true break end end
        if not pris then return nom end
    end
    return "Repère"
end

-- renvoie le repère créé, ou nil et la raison
function H.RepereAjouter(x, y)
    x, y = nombre(x), nombre(y)
    if not x or not y then return nil, "Position invalide." end
    if #reperes >= repereMax() then return nil, "Nombre maximum de repères atteint (" .. repereMax() .. ")." end
    local r = creer(x, y, nomLibre())
    reperes[#reperes + 1] = r
    sauver()
    return r
end

function H.RepereRetirer(rep)
    for i, r in ipairs(reperes) do
        if r == rep then
            table.remove(reperes, i)
            sauver()
            -- le guidage vers ce repère s'arrête avec lui
            local gps = H.GPS
            if gps and gps.Dest and gps.Dest.x == r.x and gps.Dest.y == r.y then gps.Effacer(true) end
            return true
        end
    end
    return false
end

concommand.Add("lp_reperes_effacer", function()
    for i = #reperes, 1, -1 do reperes[i] = nil end
    sauver()
    print("[LP HUD] Repères effacés pour " .. carteNom .. ".")
end)

