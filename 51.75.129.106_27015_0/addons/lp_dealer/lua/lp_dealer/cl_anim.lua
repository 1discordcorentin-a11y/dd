-- oink.industries
-- lua source: addons/lp_dealer/lua/lp_dealer/cl_anim.lua
--[[-------------------------------------------------------------------------
    lp_dealer : petites animations (client) — interpolations adoucies, jouées image par image pendant une séance.
    A.Jouer(duree, fn, fin, delai, courbe) : fn(k) reçoit k de 0 à 1 déjà adouci ; fin() à la fin.
---------------------------------------------------------------------------]]
local D = LPDealer
local A = {}
D.Anim = A

A.Courbes = {
    lisse  = function(k) return k * k * (3 - 2 * k) end,
    sortie = function(k) local u = 1 - k return 1 - u * u * u end,
    entree = function(k) return k * k end,
    rebond = function(k) local c = 1.70158 local u = k - 1 return 1 + (c + 1) * u * u * u + c * u * u end,
    droit  = function(k) return k end,
}

local liste = {}
function A.Jouer(duree, fn, fin, delai, courbe)
    local a = { t0 = RealTime() + (delai or 0), d = math.max(0.001, duree), fn = fn, fin = fin, c = A.Courbes[courbe or "lisse"] }
    liste[#liste + 1] = a
    return a
end
function A.Vider() liste = {} end
function A.Nombre() return #liste end

function A.Pas()
    local t = RealTime()
    for i = #liste, 1, -1 do
        local a = liste[i]
        if t >= a.t0 then
            local k = math.min(1, (t - a.t0) / a.d)
            local ok, err = pcall(a.fn, a.c(k), k)
            if not ok or k >= 1 then
                table.remove(liste, i)
                if not ok then ErrorNoHalt("[lp_dealer] animation : " .. tostring(err) .. "\n") end
                if ok and a.fin then pcall(a.fin) end
            end
        end
    end
end

-- point sur un arc entre a et b, de hauteur h (vers « haut »), à l'avancement k
function A.Arc(a, b, haut, h, k)
    return LerpVector(k, a, b) + haut * (h * 4 * k * (1 - k))
end
-- valeur qui se rapproche de sa cible sans à-coup (indépendant du nombre d'images par seconde)
function A.Suivre(valeur, cible, vitesse)
    return valeur + (cible - valeur) * math.min(1, FrameTime() * vitesse)
end

