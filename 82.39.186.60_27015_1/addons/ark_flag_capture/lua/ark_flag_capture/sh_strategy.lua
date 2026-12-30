-- oink.industries
-- lua source: addons/ark_flag_capture/lua/ark_flag_capture/sh_strategy.lua
ARK_STRATEGY = ARK_STRATEGY or {}
local M = ARK_STRATEGY

-- Fond orthographique de la map du serveur (arkaia_v1_1, et rp_arkaia_actuelle
-- qui en est la copie renommée, mêmes coordonnées) : +X à droite, +Y en haut.
-- La tranche Z exclut Konoha, les arènes intermédiaires et le pays de l'eau.
-- rp_arkaia_v2 (14/11/2026) : meme pays neutre, seul Kiri change (hors de la tranche Z).
M.Maps = { arkaia_v1_1 = true, rp_arkaia_actuelle = true, rp_arkaia_v2 = true }
M.Map = "arkaia_v1_1"
M.Bounds = {minX = -16384, maxX = 16384, minY = -16384, maxY = 16384, minZ = -5900, maxZ = 2100}
M.Material = "ark_strategy/pays_neutre_foret.png"
M.BackgroundMaterial = "ark_strategy/foret_horizon.png"
M.MaxZoom = 2.5 -- Le fond est une image : éviter de grossir les pixels à 600 %.
M.Factions = {[0] = "Neutral", [1] = "Konoha", [2] = "Kiri", [3] = "Suna"}
M.FactionIDs = {Neutral = 0, Konoha = 1, Kiri = 2, Suna = 3}
M.Actions = {[1] = "Ralliement", [2] = "Attaquer", [3] = "Défendre"}

function M.MatchesOwner(flag, owner)
    return owner == nil or flag.owner == owner
end

-- Les variations de pourcentage ne doivent pas déclencher une rafale d'alertes.
function M.TrackingChange(before, after)
    if not before or not after then return end
    if before.owner ~= after.owner then return "owner" end
    if before.phase ~= after.phase then return "phase" end
end

function M.InCountry(pos)
    local b = M.Bounds
    return pos and pos.x >= b.minX and pos.x <= b.maxX and pos.y >= b.minY
        and pos.y <= b.maxY and pos.z >= b.minZ and pos.z <= b.maxZ
end

function M.ToUV(pos)
    local b = M.Bounds
    return (pos.x - b.minX) / (b.maxX - b.minX), (b.maxY - pos.y) / (b.maxY - b.minY)
end

-- Le zoom garde le point sous la souris fixe ; pas de latence réseau au déplacement.
function M.ZoomAt(view, factor, x, y)
    local nextScale = math.Clamp(view.scale * factor, view.fit, view.fit * M.MaxZoom)
    local ratio = nextScale / view.scale
    view.x = x - (x - view.x) * ratio
    view.y = y - (y - view.y) * ratio
    view.scale = nextScale
end

function M.ClampView(view, w, h)
    -- Marge de navigation pour centrer même une île située au bord du pays.
    if view.padding then
        local px, py = w * view.padding, h * view.padding
        view.x = math.Clamp(view.x, math.min(w - view.scale - px, px), px)
        view.y = math.Clamp(view.y, math.min(h - view.scale - py, py), py)
        return
    end
    view.x = view.scale <= w and (w - view.scale) / 2 or math.Clamp(view.x, w - view.scale, 0)
    view.y = view.scale <= h and (h - view.scale) / 2 or math.Clamp(view.y, h - view.scale, 0)
end

